package com.neusoft.elderlycare.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("family_contact")
@Schema(description = "家属关系与授权")
public class FamilyContact extends BaseEntity {
    @Schema(description = "老人ID")
    private Long elderId;
    @Schema(description = "家属账号 sys_user.id")
    private Long userId;
    @Schema(description = "家属姓名")
    private String contactName;
    @Schema(description = "关系")
    private String relation;
    @Schema(description = "联系电话")
    private String phone;
    @Schema(description = "是否主要联系人", allowableValues = { "0", "1" })
    private Integer isPrimary;
    @Schema(description = "授权范围", allowableValues = { "档案基本", "含护理记录", "含费用", "全部" })
    private String authScope;
    @Schema(description = "授权状态", allowableValues = { "待生效", "有效", "已撤销", "已过期" })
    private String authStatus;
    @Schema(description = "授权生效时间")
    private LocalDateTime effectiveTime;
    @Schema(description = "授权失效时间")
    private LocalDateTime expireTime;
    @Schema(description = "备注")
    private String remark;
    @Schema(description = "老人姓名（列表展示，非数据库字段）")
    @TableField(exist = false)
    private String elderName;
}