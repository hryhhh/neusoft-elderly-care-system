package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("sys_menu")
@Schema(description = "菜单权限")
public class SysMenu extends BaseEntity {
    @Schema(description = "父菜单ID")
    private Long parentId;
    @Schema(description = "菜单名称", example = "老人档案")
    private String menuName;
    @Schema(description = "前端路由路径", example = "/customers")
    private String path;
    @Schema(description = "权限标识", example = "customer:view")
    private String permission;
    @Schema(description = "排序")
    private Integer sort;
}