package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.dto.LoginDTO;
import com.neusoft.elderlycare.dto.PasswordDTO;
import com.neusoft.elderlycare.dto.RegisterDTO;
import com.neusoft.elderlycare.entity.AuditLog;
import com.neusoft.elderlycare.entity.SysUser;
import com.neusoft.elderlycare.entity.SysRole;
import com.neusoft.elderlycare.entity.UserRole;
import com.neusoft.elderlycare.mapper.SysRoleMapper;
import com.neusoft.elderlycare.mapper.SysUserMapper;
import com.neusoft.elderlycare.mapper.UserRoleMapper;
import com.neusoft.elderlycare.security.JwtTokenProvider;
import com.neusoft.elderlycare.service.RbacService;
import com.neusoft.elderlycare.service.SysUserService;
import com.neusoft.elderlycare.vo.LoginVO;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.regex.Pattern;

@Service
@RequiredArgsConstructor
@Slf4j
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements SysUserService {
    /** §8.3 密码强度：至少 8 位且同时包含字母和数字 */
    private static final Pattern PASSWORD_STRENGTH = Pattern.compile("^(?=.*[A-Za-z])(?=.*\\d).{8,}$");
    /** §8.3 账号锁定：连续失败 5 次锁定 30 分钟 */
    private static final int MAX_FAIL_COUNT = 5;
    private static final int LOCK_MINUTES = 30;
    private static final String AUDIT_MODULE = "账号安全";

    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider tokenProvider;
    private final UserDetailsService userDetailsService;
    private final RbacService rbacService;
    private final SysRoleMapper roleMapper;
    private final UserRoleMapper userRoleMapper;
    private final AuditLogServiceImpl auditLogService;

    @Override
    public LoginVO login(LoginDTO dto) {
        SysUser user = getOne(new LambdaQueryWrapper<SysUser>().eq(SysUser::getPhone, dto.getPhone()));
        if (user == null) {
            throw new BadCredentialsException("用户名或密码错误");
        }

        // ① 锁定校验：锁定期内直接拒绝（含第 6 次及以后的尝试）
        LocalDateTime now = LocalDateTime.now();
        if (user.getLockUntil() != null && user.getLockUntil().isAfter(now)) {
            audit(user.getId(), user.getName(), "锁定期间登录尝试", "账号锁定至 " + user.getLockUntil());
            throw new BusinessException("账号已锁定,请于 "
                    + user.getLockUntil().format(DateTimeFormatter.ofPattern("HH:mm")) + " 后重试,或联系管理员解锁");
        }

        UserDetails userDetails = userDetailsService.loadUserByUsername(dto.getPhone());
        if (!passwordEncoder.matches(dto.getPassword(), userDetails.getPassword())) {
            recordLoginFail(user);
            throw new BadCredentialsException("用户名或密码错误");
        }

        // ② 登录成功：清零失败计数并解除锁定
        if ((user.getFailCount() != null && user.getFailCount() > 0) || user.getLockUntil() != null) {
            user.setFailCount(0);
            user.setLockUntil(null);
            updateById(user);
        }
        auditLoginSuccess(user);

        user.setPassword(null);

        List<String> roleCodes = rbacService.roleCodes(user.getId());
        String dataScope = rbacService.dataScope(user.getId());
        String legacyRole = rbacService.legacyRole(user.getId(), user.getRole());
        String token = tokenProvider.generateToken(user.getPhone(), legacyRole, user.getId(), roleCodes, dataScope,
                user.getUnitId());

        return new LoginVO(token, user, roleCodes, dataScope,
                rbacService.menus(user.getId()), rbacService.permissions(user.getId()));
    }

    /** 登录失败：计数 +1，满 5 次锁定 30 分钟并写审计 */
    private void recordLoginFail(SysUser user) {
        int fails = (user.getFailCount() == null ? 0 : user.getFailCount()) + 1;
        user.setFailCount(fails);
        if (fails >= MAX_FAIL_COUNT) {
            user.setLockUntil(LocalDateTime.now().plusMinutes(LOCK_MINUTES));
            user.setFailCount(0);
            updateById(user);
            audit(user.getId(), user.getName(), "账号锁定",
                    "密码连续错误 " + MAX_FAIL_COUNT + " 次,锁定 " + LOCK_MINUTES + " 分钟(至 " + user.getLockUntil() + ")");
            log.warn("[P0-6] 账号锁定: phone={}, unlockAt={}", user.getPhone(), user.getLockUntil());
            throw new BusinessException("密码连续错误 " + MAX_FAIL_COUNT + " 次,账号已锁定 " + LOCK_MINUTES + " 分钟");
        }
        updateById(user);
        audit(user.getId(), user.getName(), "登录失败", "密码错误,已连续失败 " + fails + " 次");
    }

    /** 登录成功审计；IP 与上次成功登录差异大时在明细中标注（登录异常提醒，提醒渠道可后置） */
    private void auditLoginSuccess(SysUser user) {
        String ip = currentIp();
        String detail = "登录成功,IP=" + (ip == null ? "未知" : ip);
        try {
            AuditLog last = auditLogService.lambdaQuery()
                    .eq(AuditLog::getModule, AUDIT_MODULE)
                    .eq(AuditLog::getAction, "登录成功")
                    .eq(AuditLog::getOperatorId, user.getId())
                    .orderByDesc(AuditLog::getId)
                    .last("LIMIT 1")
                    .one();
            if (last != null && last.getIp() != null && ip != null && !last.getIp().equals(ip)) {
                detail += ",与上次登录 IP(" + last.getIp() + ")不一致,请留意账号安全";
            }
        } catch (Exception ignored) {
            // 历史查询失败不影响登录
        }
        audit(user.getId(), user.getName(), "登录成功", detail);
    }

    @Override
    @Transactional
    public SysUser register(RegisterDTO dto) {
        long exists = count(new LambdaQueryWrapper<SysUser>().eq(SysUser::getPhone, dto.getPhone()));
        if (exists > 0) {
            throw new BusinessException("手机号已注册");
        }
        assertPasswordStrength(dto.getPassword());
        SysUser user = new SysUser();
        user.setPhone(dto.getPhone());
        user.setPassword(passwordEncoder.encode(dto.getPassword()));
        user.setName(dto.getName());
        user.setAge(dto.getAge());
        user.setGender(dto.getGender());
        user.setRole("ROLE_USER");
        user.setEnabled(1);
        save(user);
        user.setPassword(null);
        return user;
    }

    @Override
    public SysUser currentUser() {
        String phone = SecurityContextHolder.getContext().getAuthentication().getName();
        SysUser user = getOne(new LambdaQueryWrapper<SysUser>().eq(SysUser::getPhone, phone));
        if (user == null) {
            throw new BusinessException("用户不存在或已被删除");
        }
        user.setPassword(null);
        return user;
    }

    @Override
    public void changePassword(PasswordDTO dto) {
        String phone = SecurityContextHolder.getContext().getAuthentication().getName();
        SysUser user = getOne(new LambdaQueryWrapper<SysUser>().eq(SysUser::getPhone, phone));
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        assertPasswordStrength(dto.getPassword());
        user.setPassword(passwordEncoder.encode(dto.getPassword()));
        updateById(user);
        audit(user.getId(), user.getName(), "修改密码", "密码修改成功");
    }

    /** §8.3 密码强度校验：≥8 位且含字母+数字 */
    private void assertPasswordStrength(String password) {
        if (password == null || !PASSWORD_STRENGTH.matcher(password).matches()) {
            throw new BusinessException("密码强度不足:至少 8 位,且须同时包含字母和数字");
        }
    }

    /** 账号安全审计（锁定/解锁/登录成败）；审计失败不阻断主流程 */
    private void audit(Long operatorId, String operatorName, String action, String detail) {
        try {
            AuditLog entry = new AuditLog();
            entry.setModule(AUDIT_MODULE);
            entry.setAction(action);
            entry.setBizType("sys_user");
            entry.setBizId(operatorId);
            entry.setOperatorId(operatorId);
            entry.setOperatorName(operatorName);
            entry.setDetail(detail);
            entry.setIp(currentIp());
            auditLogService.save(entry);
        } catch (Exception e) {
            log.warn("[P0-6] 账号安全审计写入失败: action={}, error={}", action, e.getMessage());
        }
    }

    private String currentIp() {
        if (RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attrs) {
            HttpServletRequest request = attrs.getRequest();
            String forwarded = request.getHeader("X-Forwarded-For");
            if (forwarded != null && !forwarded.isBlank()) {
                return forwarded.split(",")[0].trim();
            }
            return request.getRemoteAddr();
        }
        return null;
    }

    @Override
    @Transactional
    public boolean save(SysUser entity) {
        boolean saved = super.save(entity);
        if (saved) {
            syncRoles(entity);
        }
        return saved;
    }

    @Override
    @Transactional
    public boolean updateById(SysUser entity) {
        boolean updated = super.updateById(entity);
        if (updated && entity.getRole() != null) {
            syncRoles(entity);
        }
        return updated;
    }

    private void syncRoles(SysUser user) {
        if (user.getId() == null || user.getRole() == null) {
            return;
        }
        String roleCode = legacyToRoleCode(user.getRole());
        if (roleCode == null) {
            return;
        }
        userRoleMapper.delete(new LambdaQueryWrapper<UserRole>().eq(UserRole::getUserId, user.getId()));
        bindRole(user.getId(), roleCode);
    }

    private void bindRole(Long userId, String roleCode) {
        SysRole role = roleMapper.selectOne(new LambdaQueryWrapper<SysRole>()
                .eq(SysRole::getRoleCode, roleCode));
        if (role == null) {
            return;
        }
        UserRole userRole = new UserRole();
        userRole.setUserId(userId);
        userRole.setRoleId(role.getId());
        userRoleMapper.insert(userRole);
    }

    private String legacyToRoleCode(String legacy) {
        String value = legacy.startsWith("ROLE_") ? legacy.substring(5) : legacy;
        return switch (value) {
            case "ADMIN" -> "R_ADMIN";
            case "SUPERVISOR" -> "R_SUPERVISOR";
            case "MANAGER" -> "R_NURSE_MANAGER";
            case "NURSE" -> "R_CAREGIVER";
            case "SOCIAL_WORKER" -> "R_SOCIAL_WORKER";
            case "FINANCE" -> "R_FINANCE";
            case "USER" -> "R_FAMILY";
            default -> null;
        };
    }
}