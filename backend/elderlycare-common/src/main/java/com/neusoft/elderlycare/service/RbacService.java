package com.neusoft.elderlycare.service;

import com.neusoft.elderlycare.entity.SysMenu;
import com.neusoft.elderlycare.entity.SysRole;
import com.neusoft.elderlycare.mapper.SysMenuMapper;
import com.neusoft.elderlycare.mapper.SysRoleMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class RbacService {

    private static final String SCOPE_ALL = "ALL";
    private static final String SCOPE_ORG = "ORG";
    private static final String SCOPE_UNIT = "UNIT";
    private static final String SCOPE_SELF = "SELF";

    /**
     * 角色码 → legacy 角色（Spring Security authority）。
     * 院长/护理主管/社工/财务各自独立 legacy 角色，接口层 @PreAuthorize 才能表达
     * PRD 表 2-2 权限矩阵（此前四者塌缩为 ROLE_MANAGER，审批权无法单独授予院长）。
     */
    private static final Map<String, String> ROLE_CODE_TO_LEGACY = Map.ofEntries(
            Map.entry("R_ADMIN", "ROLE_ADMIN"),
            Map.entry("R_SUPERVISOR", "ROLE_SUPERVISOR"),
            Map.entry("R_NURSE_MANAGER", "ROLE_MANAGER"),
            Map.entry("R_CAREGIVER", "ROLE_NURSE"),
            Map.entry("R_SOCIAL_WORKER", "ROLE_SOCIAL_WORKER"),
            Map.entry("R_FINANCE", "ROLE_FINANCE"),
            Map.entry("R_FAMILY", "ROLE_USER"));

    private static final Map<String, Integer> SCOPE_RANK = Map.of(
            SCOPE_SELF, 1,
            SCOPE_UNIT, 2,
            SCOPE_ORG, 3,
            SCOPE_ALL, 4);

    private final SysRoleMapper roleMapper;
    private final SysMenuMapper menuMapper;

    public List<SysRole> roles(Long userId) {
        if (userId == null) {
            return List.of();
        }
        return roleMapper.selectByUserId(userId);
    }

    public List<String> roleCodes(Long userId) {
        return roles(userId).stream().map(SysRole::getRoleCode).toList();
    }

    public String legacyRole(Long userId, String fallback) {
        List<SysRole> roles = roles(userId);
        if (roles.isEmpty()) {
            return fallback;
        }
        return ROLE_CODE_TO_LEGACY.getOrDefault(roles.get(0).getRoleCode(), fallback);
    }

    public String dataScope(Long userId) {
        return roles(userId).stream()
                .map(SysRole::getDataScope)
                .filter(SCOPE_RANK::containsKey)
                .max((a, b) -> Integer.compare(SCOPE_RANK.get(a), SCOPE_RANK.get(b)))
                .orElse(SCOPE_SELF);
    }

    public List<SysMenu> menus(Long userId) {
        if (userId == null) {
            return List.of();
        }
        return menuMapper.selectByUserId(userId);
    }

    public List<String> permissions(Long userId) {
        return menus(userId).stream()
                .map(SysMenu::getPermission)
                .filter(p -> p != null && !p.isBlank())
                .distinct()
                .toList();
    }

    public Map<String, Object> profile(Long userId) {
        Map<String, Object> data = new LinkedHashMap<>();
        List<SysRole> roles = roles(userId);
        data.put("roleCodes", roles.stream().map(SysRole::getRoleCode).toList());
        data.put("roleNames", roles.stream().map(SysRole::getRoleName).toList());
        data.put("dataScope", dataScope(userId));
        data.put("menus", menus(userId));
        data.put("permissions", permissions(userId));
        return data;
    }
}