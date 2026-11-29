package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ai_result_log")
@Schema(description = "AI 结果审计")
public class AiResultLog extends BaseEntity {
    @Schema(description = "功能编码 A-01~A-05")
    private String featureCode;
    @Schema(description = "业务类型")
    private String bizType;
    @Schema(description = "业务ID")
    private Long bizId;
    @Schema(description = "输入快照")
    private String inputSnapshot;
    @Schema(description = "AI 输出")
    @TableField("`output`")
    private String output;
    @Schema(description = "引用依据")
    private String evidence;
    @Schema(description = "模型版本")
    private String modelVersion;
    @Schema(description = "规则版本")
    private String ruleVersion;
    @Schema(description = "确认人")
    private Long operatorId;
    @Schema(description = "确认状态")
    private String confirmStatus;
    @Schema(description = "确认时间")
    private LocalDateTime confirmAt;
}