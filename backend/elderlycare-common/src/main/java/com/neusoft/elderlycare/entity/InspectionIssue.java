package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("inspection_issue")
@Schema(description = "质量检查问题与整改")
public class InspectionIssue extends BaseEntity {
    @Schema(description = "检查计划 inspection_plan.id")
    private Long planId;
    @Schema(description = "发现问题")
    private String issueDesc;
    @Schema(description = "风险等级", allowableValues = { "一般", "较大", "重大" })
    private String riskLevel;
    @Schema(description = "整改责任人 staff.id")
    private Long ownerId;
    @Schema(description = "整改期限")
    private LocalDateTime deadline;
    @Schema(description = "状态", allowableValues = { "待整改", "整改中", "已复核", "已关闭" })
    private String status;
    @Schema(description = "整改结果")
    private String handleResult;
    @Schema(description = "复核人")
    private Long reviewerId;
    @Schema(description = "复核时间")
    private LocalDateTime reviewTime;
    @Schema(description = "整改责任人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String ownerName;
    @Schema(description = "检查主题（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String planTitle;
}
