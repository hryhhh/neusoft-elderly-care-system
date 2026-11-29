package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("staff")
@Schema(description = "员工主数据")
public class Staff extends BaseEntity {
    @Schema(description = "员工编号")
    private String staffNo;
    @Schema(description = "姓名")
    private String name;
    @Schema(description = "性别")
    private String gender;
    @Schema(description = "岗位类型", allowableValues = { "护理员", "护士", "社工", "管理" })
    private String roleType;
    @Schema(description = "资质等级")
    private String certLevel;
    @Schema(description = "联系电话")
    private String phone;
    @Schema(description = "所属护理单元")
    private Long unitId;
    @Schema(description = "关联账号 sys_user.id")
    private Long loginUserId;
    @Schema(description = "状态", allowableValues = { "在职", "离职" })
    private String status;
}