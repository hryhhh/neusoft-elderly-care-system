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
@TableName("fee_reminder")
@Schema(description = "欠费催缴提醒")
public class FeeReminder extends BaseEntity {
    @Schema(description = "账单 fee_bill.id")
    private Long billId;
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "账龄天数")
    private Integer agingDays;
    @Schema(description = "未缴金额")
    private BigDecimal unpaidAmount;
    @Schema(description = "提醒类型", allowableValues = { "即将到期", "逾期", "严重逾期" })
    private String reminderType;
    @Schema(description = "状态", allowableValues = { "待确认", "已推送", "已忽略" })
    private String status;
    @Schema(description = "推送时间")
    private LocalDateTime pushTime;
    @Schema(description = "账单编号（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String billNo;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}
