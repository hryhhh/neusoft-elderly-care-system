package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ability_assessment")
@Schema(description = "能力评估")
public class AbilityAssessment extends BaseEntity {
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "评估类型", allowableValues = { "入院评估", "定期评估", "变更评估" })
    private String assessmentType;
    @Schema(description = "评估时间")
    private LocalDateTime assessTime;
    @Schema(description = "评估人 staff.id")
    private Long assessorId;
    @Schema(description = "ADL 得分")
    private BigDecimal adlScore;
    @Schema(description = "认知得分")
    private BigDecimal cogScore;
    @Schema(description = "情绪得分")
    private BigDecimal emoScore;
    @Schema(description = "综合得分")
    private BigDecimal totalScore;
    @Schema(description = "建议照护等级")
    private String suggestedLevel;
    @Schema(description = "审核状态", allowableValues = { "草稿", "已提交", "已生效" })
    private String auditStatus;
    @Schema(description = "审核人")
    private Long auditBy;
    @Schema(description = "审核时间")
    private LocalDateTime auditAt;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}