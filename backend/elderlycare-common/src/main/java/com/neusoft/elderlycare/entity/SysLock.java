package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("sys_lock")
@Schema(description = "定时任务互斥锁")
public class SysLock extends BaseEntity {
    @Schema(description = "锁键")
    private String lockKey;
    @Schema(description = "持有者")
    private String lockedBy;
    @Schema(description = "加锁时间")
    private LocalDateTime lockedAt;
    @Schema(description = "过期时间")
    private LocalDateTime expireAt;
}