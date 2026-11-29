package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("activity_participation")
@Schema(description = "活动参与记录")
public class ActivityParticipation extends BaseEntity {
    @Schema(description = "活动 activity.id")
    private Long activityId;
    @Schema(description = "老人 customer.id")
    private Long elderId;
    @Schema(description = "报名/意向/放弃")
    private String intent;
    @Schema(description = "实际参与状态：已参与/缺席/提前离开")
    private String actualStatus;
    @Schema(description = "情绪表现（关怀摘要素材）")
    private String mood;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
    @Schema(description = "活动主题（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String activityTitle;
}
