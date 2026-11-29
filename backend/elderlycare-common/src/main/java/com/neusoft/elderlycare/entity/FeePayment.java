package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("fee_payment")
@Schema(description = "缴费记录")
public class FeePayment extends BaseEntity {
    @Schema(description = "账单ID")
    private Long billId;
    @Schema(description = "缴费金额")
    private BigDecimal amount;
    @Schema(description = "缴费时间")
    private LocalDateTime payTime;
    @Schema(description = "缴费方式", allowableValues = { "现金", "银行卡", "微信", "支付宝", "转账" })
    private String payMethod;
    @Schema(description = "交易流水号（幂等键）")
    private String txnNo;
    @Schema(description = "经办人")
    private Long operatorId;
    @Schema(description = "凭证号")
    private String voucherNo;
}