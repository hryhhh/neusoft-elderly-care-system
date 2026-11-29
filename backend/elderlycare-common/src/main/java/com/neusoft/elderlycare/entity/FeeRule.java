package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("fee_rule")
@Schema(description = "计费规则")
public class FeeRule extends BaseEntity {
    @Schema(description = "收费项目 fee_item.id")
    private Long feeItemId;
    @Schema(description = "单价")
    private BigDecimal price;
    @Schema(description = "计费方式", allowableValues = { "月", "天", "次" })
    private String billingMode;
    @Schema(description = "生效日期")
    private LocalDate effectiveDate;
    @Schema(description = "失效日期")
    private LocalDate expireDate;
    @Schema(description = "版本号")
    private Integer version;
}