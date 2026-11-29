package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("care_level_change")
@Schema(description = "照护等级变更申请")
public class CareLevelChange extends BaseEntity {
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "原照护等级")
    private String fromLevel;
    @Schema(description = "目标照护等级")
    private String toLevel;
    @Schema(description = "变更原因")
    private String reason;
    @Schema(description = "依据评估ID")
    private Long evidenceId;
    @Schema(description = "申请人")
    private Long applyBy;
    @Schema(description = "申请时间")
    private LocalDateTime applyTime;
    @Schema(description = "状态", allowableValues = { "待审核", "已生效", "已驳回" })
    private String status;
    @Schema(description = "审核人（院长）")
    private Long reviewBy;
    @Schema(description = "审核时间")
    private LocalDateTime reviewAt;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}