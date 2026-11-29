package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("shift")
@Schema(description = "班次定义")
public class Shift extends BaseEntity {
    @Schema(description = "班次名称：早/中/晚")
    private String shiftName;
    @Schema(description = "班次开始时刻")
    private LocalTime startTime;
    @Schema(description = "班次结束时刻")
    private LocalTime endTime;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "当班人数（列表展示，非数据库字段）")
    @TableField(exist = false)
    private Integer assignmentCount;
}
