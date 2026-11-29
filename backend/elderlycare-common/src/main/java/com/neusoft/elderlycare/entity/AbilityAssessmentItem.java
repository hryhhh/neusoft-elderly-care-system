package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ability_assessment_item")
@Schema(description = "能力评估明细")
public class AbilityAssessmentItem extends BaseEntity {
    @Schema(description = "评估ID")
    private Long assessmentId;
    @Schema(description = "维度", allowableValues = { "ADL", "认知", "情绪" })
    private String dimension;
    @Schema(description = "评估项名称")
    private String itemName;
    @Schema(description = "得分")
    private BigDecimal score;
    @Schema(description = "满分")
    private BigDecimal maxScore;
    @Schema(description = "备注")
    private String remark;
}