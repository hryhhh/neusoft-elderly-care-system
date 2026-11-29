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
@TableName("fee_bill")
@Schema(description = "月度账单")
public class FeeBill extends BaseEntity {
    @Schema(description = "账单编号")
    private String billNo;
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "账期 yyyy-MM", example = "2026-11")
    private String billMonth;
    @Schema(description = "应收总额")
    private BigDecimal totalAmount;
    @Schema(description = "已缴金额")
    private BigDecimal paidAmount;
    @Schema(description = "未缴金额")
    private BigDecimal unpaidAmount;
    @Schema(description = "状态", allowableValues = { "待生成", "待发布", "待支付", "部分支付", "已支付", "已关闭" })
    private String status;
    @Schema(description = "发布时间")
    private LocalDateTime publishedAt;
    @Schema(description = "发布人")
    private Long publishBy;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}