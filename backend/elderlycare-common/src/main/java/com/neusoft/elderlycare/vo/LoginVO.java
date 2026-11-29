package com.neusoft.elderlycare.vo;

import com.neusoft.elderlycare.entity.SysMenu;
import com.neusoft.elderlycare.entity.SysUser;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Schema(description = "登录响应")
public class LoginVO {
    @Schema(description = "JWT Token")
    private String token;
    @Schema(description = "用户信息")
    private SysUser user;
    @Schema(description = "角色编码集合", example = "[\"R_NURSE_MANAGER\"]")
    private List<String> roleCodes;
    @Schema(description = "数据范围", example = "UNIT", allowableValues = { "ALL", "ORG", "UNIT", "SELF" })
    private String dataScope;
    @Schema(description = "可见菜单")
    private List<SysMenu> menus;
    @Schema(description = "权限标识集合")
    private List<String> permissions;
}