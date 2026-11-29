package com.neusoft.elderlycare.security;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.neusoft.elderlycare.entity.SysRole;
import com.neusoft.elderlycare.entity.SysUser;
import com.neusoft.elderlycare.mapper.SysUserMapper;
import com.neusoft.elderlycare.service.RbacService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.DisabledException;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class UserDetailsServiceImpl implements UserDetailsService {
    private final SysUserMapper userMapper;
    private final RbacService rbacService;

    @Override
    public UserDetails loadUserByUsername(String phone) throws UsernameNotFoundException {
        SysUser user = userMapper.selectOne(new LambdaQueryWrapper<SysUser>().eq(SysUser::getPhone, phone));
        if (user == null) {
            throw new UsernameNotFoundException("用户不存在");
        }
        if (user.getEnabled() != null && user.getEnabled() == 0) {
            throw new DisabledException("账号已禁用");
        }

        List<SimpleGrantedAuthority> authorities = new ArrayList<>();
        List<SysRole> roles = rbacService.roles(user.getId());
        if (roles.isEmpty()) {
            String legacy = user.getRole();
            if (legacy != null && !legacy.startsWith("ROLE_")) {
                legacy = "ROLE_" + legacy;
            }
            if (legacy != null) {
                authorities.add(new SimpleGrantedAuthority(legacy));
            }
        } else {
            String legacy = rbacService.legacyRole(user.getId(), user.getRole());
            if (legacy != null && !legacy.startsWith("ROLE_")) {
                legacy = "ROLE_" + legacy;
            }
            if (legacy != null) {
                authorities.add(new SimpleGrantedAuthority(legacy));
            }
            roles.forEach(r -> authorities.add(new SimpleGrantedAuthority(r.getRoleCode())));
        }

        return new org.springframework.security.core.userdetails.User(
                user.getPhone(),
                user.getPassword(),
                authorities);
    }
}