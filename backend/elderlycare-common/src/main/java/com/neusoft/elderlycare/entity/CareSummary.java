package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("care_summary")
@Schema(description = "关怀摘要")
public class CareSummary extends BaseEntity {
    @Schema(description = "老人 customer.id")
    private Long elderId;
    @Schema(description = "汇总周期 yyyy-MM", example = "2026-11")
    private String period;
    @Schema(description = "两百字左右关怀摘要（饮食/活动/情绪）")
    private String summary;
    @Schema(description = "活动建议清单")
    private String activitySuggestions;
    @Schema(description = "记录来源定位（记录ID/来源类型）")
    private String sourceRefs;
    @Schema(description = "社工资确认人")
    private Long confirmBy;
    @Schema(description = "确认时间")
    private LocalDateTime confirmAt;
    @Schema(description = "推送状态", allowableValues = { "待推送", "已推送", "已阅读" })
    private String pushStatus;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}
