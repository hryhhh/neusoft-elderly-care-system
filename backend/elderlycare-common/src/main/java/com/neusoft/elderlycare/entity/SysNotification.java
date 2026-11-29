package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("sys_notification")
@Schema(description = "站内通知（P0-5 异常事件按等级通知等）")
public class SysNotification extends BaseEntity {
    @Schema(description = "接收人 sys_user.id")
    private Long receiverId;
    @Schema(description = "标题")
    private String title;
    @Schema(description = "内容")
    private String content;
    @Schema(description = "业务类型，如 incident/fee_bill")
    private String bizType;
    @Schema(description = "业务ID")
    private Long bizId;
    @Schema(description = "事件等级（用于前端着色）", allowableValues = { "一般", "较重", "严重", "重大" })
    private String level;
    @Schema(description = "是否已读 0/1")
    private Integer readFlag;
}
