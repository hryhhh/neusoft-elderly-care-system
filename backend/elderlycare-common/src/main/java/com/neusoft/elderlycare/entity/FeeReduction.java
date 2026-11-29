package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("fee_reduction")
@Schema(description = "费用减免申请")
public class FeeReduction extends BaseEntity {
    @Schema(description = "账单ID")
    private Long billId;
    @Schema(description = "申请人")
    private String applicant;
    @Schema(description = "减免/分期原因")
    private String reason;
    @Schema(description = "减免金额")
    private BigDecimal amount;
    @Schema(description = "状态", allowableValues = { "待审批", "已批准", "已驳回" })
    private String status;
    @Schema(description = "审批人（院长）")
    private Long reviewBy;
    @Schema(description = "审批时间")
    private LocalDateTime reviewAt;
    @Schema(description = "变更前金额")
    private BigDecimal beforeAmount;
    @Schema(description = "变更后金额")
    private BigDecimal afterAmount;
}