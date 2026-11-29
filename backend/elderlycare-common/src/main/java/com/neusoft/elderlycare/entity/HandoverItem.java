package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("handover_item")
@Schema(description = "交接班明细")
public class HandoverItem extends BaseEntity {
    @Schema(description = "交接班 handover.id")
    private Long handoverId;
    @Schema(description = "涉及老人")
    private Long elderId;
    @Schema(description = "事项类型", allowableValues = { "未完成事项", "异常老人", "重点关注" })
    private String itemType;
    @Schema(description = "事项内容")
    private String content;
    @Schema(description = "逐项确认 0/1")
    private Integer confirmed;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}
