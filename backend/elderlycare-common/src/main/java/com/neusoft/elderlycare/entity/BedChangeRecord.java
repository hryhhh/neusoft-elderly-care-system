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
@TableName("bed_change_record")
@Schema(description = "床位变更记录")
public class BedChangeRecord extends BaseEntity {
    @Schema(description = "涉及床位")
    private Long bedId;
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "变更类型", allowableValues = { "入住占用", "调床", "退住释放", "转介" })
    private String changeType;
    @Schema(description = "原床位")
    private Long fromBedId;
    @Schema(description = "目标床位")
    private Long toBedId;
    @Schema(description = "变更原因")
    private String reason;
    @Schema(description = "操作人 sys_user.id")
    private Long operatorId;
    @Schema(description = "变更时间")
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime changeTime;
}