#!/usr/bin/env bash
# 生成 default.md 缺口功能对应的后端骨架（实体/Mapper/Service/Controller）
set -eu
ROOT=/home/hhhry/projects/neusoft-elderly-care-system-main/backend
COMMON=$ROOT/elderlycare-common/src/main/java/com/neusoft/elderlycare
ENT=$COMMON/entity
MAP=$COMMON/mapper
SVCI=$COMMON/service/impl
CUST=$ROOT/elderlycare-customer/src/main/java/com/neusoft/elderlycare/customer/controller
NURS=$ROOT/elderlycare-nursing/src/main/java/com/neusoft/elderlycare/nursing/controller
FEESVC=$ROOT/elderlycare-service/src/main/java/com/neusoft/elderlycare/servicemodule/controller
mkdir -p "$ENT" "$MAP" "$SVCI" "$CUST" "$NURS" "$FEESVC"

# ---------- 实体 ----------
ent() {
  local cls="$1" tbl="$2" desc="$3"; shift 3
  {
    echo "package com.neusoft.elderlycare.entity;"
    echo ""
    echo "import com.baomidou.mybatisplus.annotation.TableName;"
    echo "import io.swagger.v3.oas.annotations.media.Schema;"
    echo "import lombok.Data;"
    echo "import lombok.EqualsAndHashCode;"
    echo ""
    echo "import java.math.BigDecimal;"
    echo "import java.time.LocalDate;"
    echo "import java.time.LocalDateTime;"
    echo ""
    echo "@Data"
    echo "@EqualsAndHashCode(callSuper = true)"
    echo "@TableName(\"$tbl\")"
    echo "@Schema(description = \"$desc\")"
    echo "public class $cls extends BaseEntity {"
    for f in "$@"; do
      IFS=';' read -r jtype name comment av <<< "$f"
      if [ -n "${av:-}" ]; then
        echo "    @Schema(description = \"$comment\", allowableValues = { $av })"
      else
        echo "    @Schema(description = \"$comment\")"
      fi
      echo "    private $jtype $name;"
    done
    echo "}"
  } > "$ENT/$cls.java"
  echo "ent  $cls -> $tbl"
}

mapper() {  # $1=Class
  {
    echo "package com.neusoft.elderlycare.mapper;"
    echo ""
    echo "import com.baomidou.mybatisplus.core.mapper.BaseMapper;"
    echo "import com.neusoft.elderlycare.entity.$1;"
    echo ""
    echo "public interface $1Mapper extends BaseMapper<$1> {"
    echo "}"
  } > "$MAP/$1Mapper.java"
  echo "map  $1"
}

svc() {  # $1=Class
  {
    echo "package com.neusoft.elderlycare.service.impl;"
    echo ""
    echo "import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;"
    echo "import com.neusoft.elderlycare.entity.$1;"
    echo "import com.neusoft.elderlycare.mapper.$1Mapper;"
    echo "import org.springframework.stereotype.Service;"
    echo ""
    echo "@Service"
    echo "public class $1ServiceImpl extends ServiceImpl<$1Mapper, $1> {"
    echo "}"
  } > "$SVCI/$1ServiceImpl.java"
  echo "svc  $1"
}

ctrl() {  # $1=Class $2=base-path $3=tag $4=target-dir $5=controller-package
  local cls="$1" path="$2" tag="$3" dir="$4" pkg="$5"
  local lc
  lc=$(echo "${cls:0:1}" | tr 'A-Z' 'a-z')${cls:1}
  cat > "$dir/${cls}Controller.java" <<EOF
package $pkg;

import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.$cls;
import com.neusoft.elderlycare.service.impl.${cls}ServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("$path")
@RequiredArgsConstructor
@Tag(name = "$tag", description = "$tag CRUD")
public class ${cls}Controller extends BaseCrudController<$cls> {
    private final ${cls}ServiceImpl ${lc}Service;

    @Override
    protected IService<$cls> service() {
        return ${lc}Service;
    }
}
EOF
  echo "ctrl $cls ($path)"
}

# ================= 实体定义 =================
ent Incident incident "异常事件" \
  "Long;elderId;涉及老人 customer.id;" \
  "String;incidentType;事件类型;" \
  "LocalDateTime;happenTime;发生时间;" \
  "String;level;事件等级;'一般','较重','严重','重大'" \
  "String;description;事件经过与现场情况;" \
  "String;handleResult;处置结果;" \
  "Integer;notifyFlag;是否通知家属 0/1;" \
  "Long;reporterId;上报人 staff.id;" \
  "Long;handlerId;处置人 staff.id;" \
  "String;status;状态;'待处置','处置中','已结案'"

ent Activity activity "活动计划" \
  "String;title;活动主题;" \
  "String;activityType;活动类型;'文体活动','健康教育','心理慰藉','节日庆祝','其他'" \
  "LocalDateTime;startTime;开始时间;" \
  "LocalDateTime;endTime;结束时间;" \
  "String;location;活动地点;" \
  "Integer;capacity;人数上限;" \
  "Long;organizerId;发布人 staff.id;" \
  "String;status;状态;'待报名','报名中','进行中','已结束','已取消'" \
  "String;remark;备注;"

ent ActivityParticipation activity_participation "活动参与记录" \
  "Long;activityId;活动 activity.id;" \
  "Long;elderId;老人 customer.id;" \
  "String;intent;意向;'报名','意向','放弃'" \
  "String;actualStatus;实际参与状态;'已参与','缺席','提前离开'" \
  "String;mood;情绪表现;" \
  "String;remark;备注;"

ent FamilyVisit family_visit "家属探视登记" \
  "Long;elderId;老人 customer.id;" \
  "String;visitorName;探视家属姓名;" \
  "String;relation;与老人关系;" \
  "LocalDateTime;visitTime;到院时间;" \
  "Integer;headcount;人数;" \
  "String;items;携带物品;" \
  "String;notice;近期注意事项;" \
  "String;pendingCommunication;待沟通事项;" \
  "Long;recordBy;登记人;"

ent FamilyCommunication family_communication "家属沟通记录" \
  "Long;elderId;老人 customer.id;" \
  "String;channel;渠道;'电话','探视','线上'" \
  "String;contactName;沟通家属姓名;" \
  "LocalDateTime;commTime;沟通时间;" \
  "String;content;沟通内容;" \
  "String;conclusion;结论/处理结果;" \
  "Long;handlerId;记录人;"

ent FamilyFeedback family_feedback "意见与投诉处理" \
  "Long;elderId;关联老人（可空）;" \
  "String;feedbackType;类型;'意见','投诉','建议'" \
  "String;content;内容;" \
  "String;source;来源;" \
  "Long;assigneeId;处理人 staff.id;" \
  "LocalDateTime;deadline;办结期限;" \
  "String;status;状态;'待处理','处理中','已办结','已反馈'" \
  "String;result;处理结果与反馈;" \
  "LocalDateTime;archiveTime;归档时间;"

ent InspectionPlan inspection_plan "质量检查计划" \
  "String;planNo;计划编号;" \
  "String;title;检查主题;" \
  "String;checkType;检查类型;'日常巡查','专项检查'" \
  "LocalDate;planDate;计划日期;" \
  "String;scope;范围;" \
  "Long;checkerId;检查人 staff.id;" \
  "BigDecimal;score;综合得分;" \
  "String;status;状态;'待执行','执行中','已完成','已复核'" \
  "String;remark;备注;"

ent InspectionIssue inspection_issue "检查问题与整改" \
  "Long;planId;检查计划 inspection_plan.id;" \
  "String;issueDesc;发现问题;" \
  "String;riskLevel;风险等级;" \
  "Long;ownerId;整改责任人 staff.id;" \
  "LocalDateTime;deadline;整改期限;" \
  "String;status;状态;'待整改','整改中','已复核','已关闭'" \
  "String;handleResult;整改结果;" \
  "Long;reviewerId;复核人;" \
  "LocalDateTime;reviewTime;复核时间;"

ent CarePlan care_plan "护理计划" \
  "Long;elderId;老人 customer.id;" \
  "String;planNo;计划编号;" \
  "String;planName;计划名称;" \
  "String;careLevel;照护等级;" \
  "LocalDate;startDate;生效日期;" \
  "LocalDate;endDate;失效日期;" \
  "String;content;护理内容（服务项目/频次/注意事项）;" \
  "String;status;状态;'草稿','待审核','执行中','已结束'" \
  "Long;reviewBy;审核人;" \
  "LocalDateTime;reviewAt;审核时间;"

ent Handover handover "交接班" \
  "LocalDate;handoverDate;交班日期;" \
  "String;shiftType;班次;'白班','夜班'" \
  "Long;outgoingStaffId;交班护理员 staff.id;" \
  "Long;incomingStaffId;接班护理员 staff.id;" \
  "String;summary;交接汇总;" \
  "Integer;confirmed;是否已确认 0/1;" \
  "Long;confirmedBy;确认人;" \
  "LocalDateTime;confirmedAt;确认时间;"

ent HandoverItem handover_item "交接班明细" \
  "Long;handoverId;交接班 handover.id;" \
  "Long;elderId;涉及老人;" \
  "String;itemType;事项类型;'未完成事项','异常老人','重点关注'" \
  "String;content;事项内容;" \
  "Integer;confirmed;逐项确认 0/1;"

ent FeeReminder fee_reminder "欠费催缴提醒" \
  "Long;billId;账单 fee_bill.id;" \
  "Long;elderId;老人ID;" \
  "Integer;agingDays;账龄天数;" \
  "BigDecimal;unpaidAmount;未缴金额;" \
  "String;reminderType;类型;'即将到期','逾期','严重逾期'" \
  "String;status;状态;'待确认','已推送','已忽略'" \
  "LocalDateTime;pushTime;推送时间;"

ent CareSummary care_summary "关怀摘要" \
  "Long;elderId;老人 customer.id;" \
  "String;period;汇总周期 yyyy-MM;" \
  "String;summary;关怀摘要;" \
  "String;activitySuggestions;活动建议;" \
  "String;sourceRefs;记录来源定位;" \
  "Long;confirmBy;确认人;" \
  "LocalDateTime;confirmAt;确认时间;" \
  "String;pushStatus;推送状态;'待推送','已推送','已阅读'"

# ================= 路由 / 包 / 模块目录 =================
declare -A RP=(
  [Incident]="/incidents" [Activity]="/activities" [ActivityParticipation]="/activity-participations"
  [FamilyVisit]="/family-visits" [FamilyCommunication]="/family-communications" [FamilyFeedback]="/family-feedbacks"
  [InspectionPlan]="/inspection-plans" [InspectionIssue]="/inspection-issues"
  [CarePlan]="/care-plans" [Handover]="/handovers" [HandoverItem]="/handover-items"
  [FeeReminder]="/fee-reminders" [CareSummary]="/care-summaries"
)
declare -A TAG=(
  [Incident]="异常事件" [Activity]="活动计划" [ActivityParticipation]="活动参与记录"
  [FamilyVisit]="探视登记" [FamilyCommunication]="家属沟通记录" [FamilyFeedback]="意见与投诉"
  [InspectionPlan]="检查计划" [InspectionIssue]="问题整改"
  [CarePlan]="护理计划" [Handover]="交接班" [HandoverItem]="交接明细"
  [FeeReminder]="欠费提醒" [CareSummary]="关怀摘要"
)
# 模块归属
declare -A MOD=(
  [Incident]=$CUST [Activity]=$CUST [ActivityParticipation]=$CUST
  [FamilyVisit]=$CUST [FamilyCommunication]=$CUST [FamilyFeedback]=$CUST
  [InspectionPlan]=$CUST [InspectionIssue]=$CUST [CareSummary]=$CUST
  [CarePlan]=$NURS [Handover]=$NURS [HandoverItem]=$NURS
  [FeeReminder]=$FEESVC
)
declare -A PKG=(
  [Incident]=com.neusoft.elderlycare.customer.controller
  [Activity]=com.neusoft.elderlycare.customer.controller
  [ActivityParticipation]=com.neusoft.elderlycare.customer.controller
  [FamilyVisit]=com.neusoft.elderlycare.customer.controller
  [FamilyCommunication]=com.neusoft.elderlycare.customer.controller
  [FamilyFeedback]=com.neusoft.elderlycare.customer.controller
  [InspectionPlan]=com.neusoft.elderlycare.customer.controller
  [InspectionIssue]=com.neusoft.elderlycare.customer.controller
  [CareSummary]=com.neusoft.elderlycare.customer.controller
  [CarePlan]=com.neusoft.elderlycare.nursing.controller
  [Handover]=com.neusoft.elderlycare.nursing.controller
  [HandoverItem]=com.neusoft.elderlycare.nursing.controller
  [FeeReminder]=com.neusoft.elderlycare.servicemodule.controller
)

for c in Incident Activity ActivityParticipation FamilyVisit FamilyCommunication FamilyFeedback \
         InspectionPlan InspectionIssue CarePlan Handover HandoverItem FeeReminder CareSummary; do
  mapper "$c"
  svc "$c"
  ctrl "$c" "${RP[$c]}" "${TAG[$c]}" "${MOD[$c]}" "${PKG[$c]}"
done

echo "=== DONE: 实体清单 ==="
ls "$ENT" | grep -E "Incident|Activity|Family|Inspection|CarePlan|Handover|FeeReminder|CareSummary" || true
