package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("family_communication")
@Schema(description = "家属沟通记录")
public class FamilyCommunication extends BaseEntity {
    @Schema(description = "老人 customer.id")
    private Long elderId;
    @Schema(description = "沟通渠道", allowableValues = { "电话", "探视", "线上" })
    private String channel;
    @Schema(description = "沟通家属姓名")
    private String contactName;
    @Schema(description = "沟通时间")
    private LocalDateTime commTime;
    @Schema(description = "沟通内容")
    private String content;
    @Schema(description = "结论/处理结果")
    private String conclusion;
    @Schema(description = "记录人（护理主管）")
    private Long handlerId;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}
