package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("bed_migration_conflict")
@Schema(description = "床位迁移冲突登记")
public class BedMigrationConflict extends BaseEntity {
    @Schema(description = "涉及床位")
    private Long bedId;
    @Schema(description = "涉及客户")
    private Long customerId;
    @Schema(description = "冲突类型")
    private String conflictType;
    @Schema(description = "迁移前库内值")
    private String dbValue;
    @Schema(description = "按事实源重算值")
    private String computedValue;
    @Schema(description = "脚本建议处置")
    private String suggestion;
    @Schema(description = "是否已处置", allowableValues = { "0", "1" })
    private Integer resolved;
    @Schema(description = "处置人")
    private String resolvedBy;
    @Schema(description = "处置时间")
    private LocalDateTime resolvedAt;
}