package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("role_menu")
@Schema(description = "角色菜单关联")
public class RoleMenu extends BaseEntity {
    @Schema(description = "角色ID")
    private Long roleId;
    @Schema(description = "菜单ID")
    private Long menuId;
}