package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("shift_assignment")
@Schema(description = "排班（天×班次×人）")
public class ShiftAssignment extends BaseEntity {
    @Schema(description = "班次 shift.id")
    private Long shiftId;
    @Schema(description = "排班日期")
    private LocalDate assignDate;
    @Schema(description = "当班员工 staff.id")
    private Long staffId;
    @Schema(description = "状态", allowableValues = { "已排班", "已出勤", "已调班" })
    private String status;
    @Schema(description = "班次名称（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String shiftName;
    @Schema(description = "员工姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String staffName;
}
