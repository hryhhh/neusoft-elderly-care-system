package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("incident")
@Schema(description = "异常事件")
public class Incident extends BaseEntity {
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "事件类型", allowableValues = { "跌倒", "噎食", "走失", "压疮", "其他" })
    private String incidentType;
    @Schema(description = "发生时间")
    private LocalDateTime happenTime;
    @Schema(description = "事件等级", allowableValues = { "一般", "较重", "严重", "重大" })
    private String level;
    @Schema(description = "事件经过与现场情况")
    private String description;
    @Schema(description = "处置措施与转归")
    private String handleResult;
    @Schema(description = "是否已通知家属 0/1")
    private Integer notifyFlag;
    @Schema(description = "上报人 staff.id")
    private Long reporterId;
    @Schema(description = "处置人 staff.id")
    private Long handlerId;
    @Schema(description = "状态", allowableValues = { "待处置", "处置中", "已结案" })
    private String status;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
    @Schema(description = "上报人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String reporterName;
}
