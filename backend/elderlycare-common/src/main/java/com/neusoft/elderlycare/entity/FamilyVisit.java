package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("family_visit")
@Schema(description = "家属探视登记")
public class FamilyVisit extends BaseEntity {
    @Schema(description = "老人 customer.id")
    private Long elderId;
    @Schema(description = "探视家属姓名")
    private String visitorName;
    @Schema(description = "与老人关系")
    private String relation;
    @Schema(description = "到院时间")
    private LocalDateTime visitTime;
    @Schema(description = "人数")
    private Integer headcount;
    @Schema(description = "携带物品")
    private String items;
    @Schema(description = "近期注意事项提示")
    private String notice;
    @Schema(description = "待沟通事项")
    private String pendingCommunication;
    @Schema(description = "登记人")
    private Long recordBy;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}
