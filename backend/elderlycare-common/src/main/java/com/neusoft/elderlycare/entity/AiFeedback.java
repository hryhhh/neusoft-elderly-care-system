package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ai_feedback")
@Schema(description = "AI 反馈")
public class AiFeedback extends BaseEntity {
    @Schema(description = "AI 结果 ai_result_log.id")
    private Long aiResultLogId;
    @Schema(description = "反馈类型", allowableValues = { "有用", "不准确", "不适用" })
    private String feedbackType;
    @Schema(description = "反馈说明")
    private String comment;
    @Schema(description = "反馈人")
    private Long feedbackBy;
    @Schema(description = "反馈时间")
    private LocalDateTime feedbackAt;
    @Schema(description = "汇总月份 yyyy-MM")
    private String month;
}