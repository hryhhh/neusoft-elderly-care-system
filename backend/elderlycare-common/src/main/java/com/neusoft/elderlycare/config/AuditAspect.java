package com.neusoft.elderlycare.config;

import com.neusoft.elderlycare.annotation.Audit;
import com.neusoft.elderlycare.entity.AuditLog;
import com.neusoft.elderlycare.entity.SysUser;
import com.neusoft.elderlycare.mapper.SysUserMapper;
import com.neusoft.elderlycare.security.DataScopeContext;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.annotation.AfterReturning;
import org.aspectj.lang.annotation.Aspect;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.util.Arrays;

/**
 * 审计切面（P0-4）：拦截 @Audit 标注的关键操作，成功后写 audit_log。
 *
 * 覆盖 PRD §7.8「数据新增、修改、删除、导出等操作记录操作人、时间、内容摘要」
 * 与规则(5)「审批记录留存」；审计失败只记 warn，不阻断业务。
 */
@Aspect
@Component
@RequiredArgsConstructor
@Slf4j
public class AuditAspect {

    private final com.neusoft.elderlycare.service.impl.AuditLogServiceImpl auditLogService;
    private final SysUserMapper sysUserMapper;

    @AfterReturning(pointcut = "@annotation(audit)", returning = "result")
    public void record(JoinPoint joinPoint, Audit audit, Object result) {
        try {
            DataScopeContext.Scope scope = DataScopeContext.current();
            HttpServletRequest request = currentRequest();
            String uri = request == null ? "" : request.getRequestURI();

            AuditLog entry = new AuditLog();
            entry.setModule(audit.module().isBlank() ? "系统资源" : audit.module());
            entry.setAction(audit.action());
            entry.setBizType(resolveBizType(audit.bizType(), uri));
            entry.setBizId(resolveBizId(joinPoint, result));
            entry.setOperatorId(scope == null ? null : scope.userId());
            entry.setOperatorName(resolveOperatorName(scope));
            entry.setDetail(buildDetail(joinPoint, audit.action()));
            entry.setIp(resolveIp(request));
            auditLogService.save(entry);
        } catch (Exception e) {
            log.warn("[Audit] 审计写入失败(不阻断业务): action={}, error={}", audit.action(), e.getMessage());
        }
    }

    /** /api/fee-bills/3/publish → fee-bills（无显式 bizType 时兜底） */
    private String resolveBizType(String bizType, String uri) {
        if (!bizType.isBlank()) {
            return bizType;
        }
        String[] parts = uri.split("/");
        for (int i = parts.length - 1; i >= 0; i--) {
            String p = parts[i];
            if (p.matches("[a-z][a-z0-9-]{2,}")) {
                return p;
            }
        }
        return "unknown";
    }

    /** 取第一个 Long 参数作为业务 ID（路径变量 {id} 的常规形态）；兜底从返回实体反射取 id */
    private Long resolveBizId(JoinPoint joinPoint, Object result) {
        for (Object arg : joinPoint.getArgs()) {
            if (arg instanceof Long id) {
                return id;
            }
        }
        Object payload = result;
        if (payload != null && payload.getClass().getSimpleName().startsWith("ApiResponse")) {
            try {
                payload = payload.getClass().getMethod("getData").invoke(payload);
            } catch (Exception ignored) {
                // 非 ApiResponse 泛型结构，保持原值
            }
        }
        if (payload != null) {
            try {
                Object id = payload.getClass().getMethod("getId").invoke(payload);
                if (id instanceof Long longId) {
                    return longId;
                }
            } catch (Exception ignored) {
                // 返回值无 getId，跳过
            }
        }
        return null;
    }

    private String buildDetail(JoinPoint joinPoint, String action) {
        StringBuilder sb = new StringBuilder(action);
        Object[] args = joinPoint.getArgs();
        if (args != null && args.length > 0) {
            String summary = Arrays.stream(args)
                    .filter(a -> !(a instanceof HttpServletRequest)
                            && !(a instanceof jakarta.servlet.http.HttpServletResponse))
                    .map(a -> {
                        if (a == null) {
                            return "null";
                        }
                        String s = String.valueOf(a);
                        return s.length() > 120 ? s.substring(0, 120) + "…" : s;
                    })
                    .reduce((x, y) -> x + ", " + y)
                    .orElse("");
            if (!summary.isBlank()) {
                sb.append(": ").append(summary);
            }
        }
        return sb.toString();
    }

    private String resolveOperatorName(DataScopeContext.Scope scope) {
        try {
            if (scope != null && scope.userId() != null) {
                SysUser user = sysUserMapper.selectById(scope.userId());
                return user == null ? null : user.getName();
            }
        } catch (Exception ignored) {
            // 名称获取失败不影响审计主记录
        }
        return null;
    }

    private String resolveIp(HttpServletRequest request) {
        if (request == null) {
            return null;
        }
        String forwarded = request.getHeader("X-Forwarded-For");
        if (forwarded != null && !forwarded.isBlank()) {
            return forwarded.split(",")[0].trim();
        }
        return request.getRemoteAddr();
    }

    private HttpServletRequest currentRequest() {
        if (RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attrs) {
            return attrs.getRequest();
        }
        return null;
    }
}
