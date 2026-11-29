package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("fee_bill_detail")
@Schema(description = "账单明细")
public class FeeBillDetail extends BaseEntity {
    @Schema(description = "账单ID")
    private Long billId;
    @Schema(description = "收费项目ID")
    private Long feeItemId;
    @Schema(description = "数量")
    private BigDecimal qty;
    @Schema(description = "单价")
    private BigDecimal unitPrice;
    @Schema(description = "金额")
    private BigDecimal amount;
    @Schema(description = "业务来源说明")
    private String sourceDesc;
}