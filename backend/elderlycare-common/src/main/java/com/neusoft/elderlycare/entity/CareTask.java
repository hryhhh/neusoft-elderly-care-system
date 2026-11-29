package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("care_task")
@Schema(description = "护理任务")
public class CareTask extends BaseEntity {
    @Schema(description = "护理计划 care_plan.id")
    private Long carePlanId;
    @Schema(description = "计划项目 care_plan_item.id")
    private Long carePlanItemId;
    @Schema(description = "老人 customer.id")
    private Long elderId;
    @Schema(description = "护理项目 nursing_item.id")
    private Long nursingItemId;
    @Schema(description = "执行人 staff.id")
    private Long staffId;
    @Schema(description = "计划执行时间")
    private LocalDateTime scheduledTime;
    @Schema(description = "完成期限")
    private LocalDateTime deadline;
    @Schema(description = "状态", allowableValues = { "PENDING", "ASSIGNED", "IN_PROGRESS", "COMPLETED", "CANCELLED", "OVERDUE", "ABNORMAL" })
    private String status;
    @Schema(description = "回填护理记录 nursing_record.id")
    private Long nursingRecordId;
    @Schema(description = "生成批次号（仅追踪）")
    private String genBatchNo;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
    @Schema(description = "护理计划名称（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String carePlanName;
    @Schema(description = "护理项目名称（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String nursingItemName;
    @Schema(description = "执行人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String staffName;
}
