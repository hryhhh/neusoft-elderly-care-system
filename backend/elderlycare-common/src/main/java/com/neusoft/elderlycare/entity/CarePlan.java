package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("care_plan")
@Schema(description = "护理计划")
public class CarePlan extends BaseEntity {
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "计划编号", example = "CP-ELDER01-001")
    private String planNo;
    @Schema(description = "计划名称")
    private String planName;
    @Schema(description = "对应照护等级", allowableValues = { "自理", "介助一级", "介助二级", "介护一级", "介护二级" })
    private String careLevel;
    @Schema(description = "生效日期")
    private LocalDate startDate;
    @Schema(description = "失效日期")
    private LocalDate endDate;
    @Schema(description = "服务项目/频次/注意事项")
    private String content;
    @Schema(description = "状态", allowableValues = { "草稿", "待审核", "执行中", "已结束" })
    private String status;
    @Schema(description = "院长审核人")
    private Long reviewBy;
    @Schema(description = "审核时间")
    private LocalDateTime reviewAt;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}
