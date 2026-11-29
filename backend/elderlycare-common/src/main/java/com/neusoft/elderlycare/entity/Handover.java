package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("handover")
@Schema(description = "交接班")
public class Handover extends BaseEntity {
    @Schema(description = "交班日期")
    private LocalDate handoverDate;
    @Schema(description = "班次", allowableValues = { "白班", "夜班" })
    private String shiftType;
    @Schema(description = "交班护理员 staff.id")
    private Long outgoingStaffId;
    @Schema(description = "接班护理员 staff.id")
    private Long incomingStaffId;
    @Schema(description = "交接汇总（未完成事项/异常老人/重点对象）")
    private String summary;
    @Schema(description = "是否已确认交接 0/1")
    private Integer confirmed;
    @Schema(description = "确认人（护理主管）")
    private Long confirmedBy;
    @Schema(description = "确认时间")
    private LocalDateTime confirmedAt;
    @Schema(description = "交班人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String outgoingName;
    @Schema(description = "接班人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String incomingName;
}
