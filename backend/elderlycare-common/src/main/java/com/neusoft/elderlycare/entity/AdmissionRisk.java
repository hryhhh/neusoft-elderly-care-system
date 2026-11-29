package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("admission_risk")
@Schema(description = "入住风险评估")
public class AdmissionRisk extends BaseEntity {
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "风险等级")
    private String riskLevel;
    @Schema(description = "风险原因")
    private String riskReasons;
    @Schema(description = "照护要点")
    private String carePoints;
    @Schema(description = "信息缺口")
    private String missingInfo;
    @Schema(description = "AI 模型版本")
    private String aiModelVersion;
    @Schema(description = "确认人")
    private Long confirmBy;
    @Schema(description = "确认时间")
    private LocalDateTime confirmAt;
    @Schema(description = "复评时间")
    private LocalDateTime reviewAt;
    @Schema(description = "备注")
    private String remark;
}