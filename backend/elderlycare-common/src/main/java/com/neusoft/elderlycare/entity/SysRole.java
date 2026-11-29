package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("sys_role")
@Schema(description = "系统角色")
public class SysRole extends BaseEntity {
    @Schema(description = "角色编码", example = "R_NURSE_MANAGER")
    private String roleCode;
    @Schema(description = "角色名称", example = "护理主管")
    private String roleName;
    @Schema(description = "数据范围", example = "UNIT", allowableValues = { "ALL", "ORG", "UNIT", "SELF" })
    private String dataScope;
    @Schema(description = "备注")
    private String remark;
}