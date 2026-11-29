package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("care_plan_item")
@Schema(description = "护理计划项目")
public class CarePlanItem extends BaseEntity {
    @Schema(description = "护理计划 care_plan.id")
    private Long carePlanId;
    @Schema(description = "护理项目 nursing_item.id")
    private Long nursingItemId;
    @Schema(description = "频次", allowableValues = { "每日1次", "每2小时1次", "每周1次", "隔日一次", "每月1次" })
    private String frequency;
    @Schema(description = "计划执行时刻 HH:mm")
    private String executionTime;
    @Schema(description = "执行要求")
    private String requirements;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "护理项目名称（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String nursingItemName;
    @Schema(description = "计划名称（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String carePlanName;
}
