package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("room")
@Schema(description = "房间信息")
public class Room extends BaseEntity {
    @Schema(description = "房号", example = "101")
    private String roomNo;
    @Schema(description = "楼层", example = "1")
    private Integer floorNo;
    @Schema(description = "房间类型", allowableValues = { "单人间", "双人间", "多人间" })
    private String roomType;
    @Schema(description = "床位数", example = "2")
    private Integer bedCount;
    @Schema(description = "朝向")
    private String orientation;
    @Schema(description = "状态", allowableValues = { "可用", "维修", "停用" })
    private String status;
}