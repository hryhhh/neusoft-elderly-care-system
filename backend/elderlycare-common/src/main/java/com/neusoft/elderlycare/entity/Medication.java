package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("medication")
@Schema(description = "用药档案")
public class Medication extends BaseEntity {
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "药品名称")
    private String drugName;
    @Schema(description = "剂量")
    private String dosage;
    @Schema(description = "用法用量")
    private String usageDesc;
    @Schema(description = "频次")
    private String frequency;
    @Schema(description = "来源", allowableValues = { "医生处嘱", "家属告知", "自备药" })
    private String source;
    @Schema(description = "开始日期")
    private LocalDate startDate;
    @Schema(description = "停止日期")
    private LocalDate stopDate;
    @Schema(description = "状态", allowableValues = { "使用中", "已停" })
    private String status;
    @Schema(description = "登记人")
    private Long recordBy;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}