package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("inspection_plan")
@Schema(description = "质量检查计划")
public class InspectionPlan extends BaseEntity {
    @Schema(description = "计划编号", example = "Q2026-11")
    private String planNo;
    @Schema(description = "检查主题")
    private String title;
    @Schema(description = "检查类型", allowableValues = { "日常巡查", "专项检查" })
    private String checkType;
    @Schema(description = "计划日期")
    private LocalDate planDate;
    @Schema(description = "范围：全院/某楼层/某护理单元")
    private String scope;
    @Schema(description = "检查人 staff.id")
    private Long checkerId;
    @Schema(description = "综合得分")
    private BigDecimal score;
    @Schema(description = "状态", allowableValues = { "待执行", "执行中", "已完成", "已复核" })
    private String status;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "检查人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String checkerName;
    @Schema(description = "问题数（列表展示，非数据库字段）")
    @TableField(exist = false)
    private Integer issueCount;
}
