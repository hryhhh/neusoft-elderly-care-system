package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("audit_log")
@Schema(description = "关键业务操作审计日志")
public class AuditLog extends BaseEntity {
    @Schema(description = "业务模块")
    private String module;
    @Schema(description = "动作")
    private String action;
    @Schema(description = "业务类型")
    private String bizType;
    @Schema(description = "业务ID")
    private Long bizId;
    @Schema(description = "操作人 sys_user.id")
    private Long operatorId;
    @Schema(description = "操作人姓名")
    private String operatorName;
    @Schema(description = "操作明细")
    private String detail;
    @Schema(description = "来源IP")
    private String ip;
    @Schema(description = "操作时间")
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}