package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("family_feedback")
@Schema(description = "家属意见与投诉")
public class FamilyFeedback extends BaseEntity {
    @Schema(description = "关联老人（可空=机构层面）")
    private Long elderId;
    @Schema(description = "类型", allowableValues = { "意见", "投诉", "建议" })
    private String feedbackType;
    @Schema(description = "内容")
    private String content;
    @Schema(description = "来源：家属端/沟通记录/探视")
    private String source;
    @Schema(description = "处理人 staff.id")
    private Long assigneeId;
    @Schema(description = "办结期限")
    private LocalDateTime deadline;
    @Schema(description = "状态", allowableValues = { "待处理", "处理中", "已办结", "已反馈" })
    private String status;
    @Schema(description = "处理结果与反馈")
    private String result;
    @Schema(description = "归档时间")
    private LocalDateTime archiveTime;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}
