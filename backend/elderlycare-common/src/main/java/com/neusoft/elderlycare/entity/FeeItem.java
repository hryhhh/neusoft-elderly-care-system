package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("fee_item")
@Schema(description = "收费项目")
public class FeeItem extends BaseEntity {
    @Schema(description = "收费项目名称")
    private String itemName;
    @Schema(description = "费用类型", allowableValues = { "床位费", "护理费", "餐费", "代办费", "押金" })
    private String feeType;
    @Schema(description = "计价单位")
    private String billingUnit;
    @Schema(description = "是否启用", allowableValues = { "0", "1" })
    private Integer enabled;
}