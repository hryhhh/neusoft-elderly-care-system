package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("activity")
@Schema(description = "活动计划")
public class Activity extends BaseEntity {
    @Schema(description = "活动主题")
    private String title;
    @Schema(description = "活动类型", allowableValues = { "文体活动", "健康教育", "心理慰藉", "节日庆祝", "其他" })
    private String activityType;
    @Schema(description = "开始时间")
    private LocalDateTime startTime;
    @Schema(description = "结束时间")
    private LocalDateTime endTime;
    @Schema(description = "活动地点")
    private String location;
    @Schema(description = "人数上限")
    private Integer capacity;
    @Schema(description = "发布人 staff.id")
    private Long organizerId;
    @Schema(description = "状态", allowableValues = { "待报名", "报名中", "进行中", "已结束", "已取消" })
    private String status;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "发布人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String organizerName;
    @Schema(description = "已报名人数（列表展示，非数据库字段）")
    @TableField(exist = false)
    private Integer signupCount;
}
