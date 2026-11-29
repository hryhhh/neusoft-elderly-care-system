package com.neusoft.elderlycare.ai.insight;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.neusoft.elderlycare.ai.mapper.AiBedMapper;
import com.neusoft.elderlycare.ai.mapper.AiCustomerMapper;
import com.neusoft.elderlycare.ai.service.LlmService;
import com.neusoft.elderlycare.entity.*;
import com.neusoft.elderlycare.mapper.ActivityMapper;
import com.neusoft.elderlycare.mapper.FeeBillMapper;
import com.neusoft.elderlycare.mapper.IncidentMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.YearMonth;
import java.util.*;

/**
 * 养老运营问答（F7-05 / A-01）。
 *
 * 流程：解析问题关键词 → 计算运营指标（含口径说明）→ 回显查询条件与指标卡
 * → LLM 生成解读 → ai_result_log 留痕（A-01）。
 * LLM 不可用时降级为指标卡片 + 固定口径说明，保证功能可用。
 * P0-1：按数据范围过滤——ALL/ORG 全院口径；UNIT 本单元口径；SELF 越权拒绝并留痕（AiAccessGuard）。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class OpsQueryService {

    private final AiCustomerMapper aiCustomerMapper;
    private final AiBedMapper aiBedMapper;
    private final FeeBillMapper feeBillMapper;
    private final IncidentMapper incidentMapper;
    private final ActivityMapper activityMapper;
    private final LlmService llmService;
    private final AiAuditSupport auditSupport;
    private final AiAccessGuard accessGuard;
    private final ObjectMapper objectMapper;

    public Map<String, Object> query(String question) {
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("question", question);

        // 0. 数据范围（P0-1）：全院/本单元；家属与护理员被拒绝并写越权审计
        Long unitId = accessGuard.checkOpsQueryAllowed(question);
        boolean unitScoped = unitId != null;
        List<Long> unitElderIds = unitScoped ? aiCustomerMapper.selectList(new LambdaQueryWrapper<Customer>()
                .eq(Customer::getDeleted, 0).eq(Customer::getUnitId, unitId))
                .stream().map(Customer::getId).toList() : List.of();
        String scopeLabel = unitScoped ? "本护理单元(unit=" + unitId + ")" : "全院";

        // 1. 查询条件回显（关键词命中即视为该维度被询问；全量指标兜底）
        List<String> dimensions = new ArrayList<>();
        if (containsAny(question, "入住", "老人", "客户", "在住")) dimensions.add("入住与老人");
        if (containsAny(question, "床位", "房间", "空闲")) dimensions.add("床位");
        if (containsAny(question, "欠费", "缴费", "账单", "费用")) dimensions.add("欠费");
        if (containsAny(question, "事件", "跌倒", "异常")) dimensions.add("异常事件");
        if (containsAny(question, "活动")) dimensions.add("活动");
        if (dimensions.isEmpty()) dimensions.add("全部指标");
        result.put("conditions", Map.of("dimensions", dimensions, "scope", scopeLabel, "time", "实时统计"));

        // 2. 指标计算（含口径；UNIT 范围按单元过滤）
        List<Map<String, Object>> metrics = new ArrayList<>();
        LambdaQueryWrapper<Customer> elderWrapper = new LambdaQueryWrapper<Customer>().eq(Customer::getDeleted, 0);
        if (unitScoped) {
            elderWrapper.eq(Customer::getUnitId, unitId);
        }
        long totalElders = aiCustomerMapper.selectCount(elderWrapper);
        LambdaQueryWrapper<Customer> checkedInWrapper = new LambdaQueryWrapper<Customer>()
                .eq(Customer::getDeleted, 0).eq(Customer::getCheckedIn, 1);
        if (unitScoped) {
            checkedInWrapper.eq(Customer::getUnitId, unitId);
        }
        long checkedIn = aiCustomerMapper.selectCount(checkedInWrapper);
        metrics.add(metric("在住老人数", checkedIn, "人", "customer.checked_in=1" + (unitScoped ? " 且 unit_id=" + unitId : "")));
        metrics.add(metric("档案老人总数", totalElders, "人", "customer 全量（含退住/转介）" + (unitScoped ? ",限本单元" : "")));

        List<Bed> beds = aiBedMapper.selectList(new LambdaQueryWrapper<Bed>().eq(Bed::getDeleted, 0));
        long occupied;
        long freeBeds;
        if (unitScoped) {
            // 单元口径：占用床位=本单元老人占用的床位；空闲床位不跨单元统计
            occupied = beds.stream()
                    .filter(b -> "占用".equals(b.getStatus()) && b.getCustomerId() != null
                            && unitElderIds.contains(b.getCustomerId()))
                    .count();
            freeBeds = 0;
            metrics.add(metric("占用床位(本单元)", occupied, "张", "bed.status=占用 且 客户属于本单元"));
        } else {
            long totalBeds = beds.size();
            occupied = beds.stream().filter(b -> "占用".equals(b.getStatus())).count();
            freeBeds = beds.stream().filter(b -> "空闲".equals(b.getStatus())).count();
            double occupancyRate = totalBeds == 0 ? 0.0 : Math.round(occupied * 10000.0 / totalBeds) / 100.0;
            metrics.add(metric("床位总数", totalBeds, "张", "bed 全量"));
            metrics.add(metric("占用床位", occupied, "张", "bed.status=占用"));
            metrics.add(metric("空闲床位", freeBeds, "张", "bed.status=空闲"));
            metrics.add(metric("入住率", occupancyRate, "%", "占用床位 / 床位总数"));
        }

        List<FeeBill> unpaid = feeBillMapper.selectList(new LambdaQueryWrapper<FeeBill>()
                .eq(FeeBill::getDeleted, 0)
                .in(FeeBill::getStatus, "待支付", "部分支付")
                .gt(FeeBill::getUnpaidAmount, java.math.BigDecimal.ZERO));
        if (unitScoped) {
            unpaid = unpaid.stream().filter(b -> unitElderIds.contains(b.getElderId())).toList();
        }
        double unpaidTotal = unpaid.stream()
                .mapToDouble(b -> b.getUnpaidAmount() == null ? 0 : b.getUnpaidAmount().doubleValue()).sum();
        metrics.add(metric("未结清账单数", unpaid.size(), "笔", "状态=待支付/部分支付 且 未缴金额>0" + (unitScoped ? ",限本单元老人" : "")));
        metrics.add(metric("欠费总额", unpaidTotal, "元", "上述账单未缴金额合计"));

        LambdaQueryWrapper<Incident> incidentWrapper = new LambdaQueryWrapper<Incident>()
                .eq(Incident::getDeleted, 0)
                .in(Incident::getStatus, "待处置", "处置中");
        if (unitScoped) {
            incidentWrapper.in(Incident::getElderId, unitElderIds.isEmpty() ? List.of(-1L) : unitElderIds);
        }
        long openIncidents = incidentMapper.selectCount(incidentWrapper);
        metrics.add(metric("未结案异常事件", openIncidents, "起", "状态=待处置/处置中" + (unitScoped ? ",限本单元老人" : "")));

        String month = YearMonth.now().toString();
        long monthActivities = activityMapper.selectCount(new LambdaQueryWrapper<Activity>()
                .eq(Activity::getDeleted, 0)
                .apply("DATE_FORMAT(start_time, '%Y-%m') = {0}", month));
        metrics.add(metric("本月活动数", monthActivities, "场", "activity.start_time 在本月(全院口径)"));

        result.put("metrics", metrics);

        // 3. LLM 解读（失败降级）
        String answer;
        try {
            StringBuilder userMsg = new StringBuilder("以下是养老机构实时运营指标（JSON），请用简洁中文回答用户问题，先直接给结论再给数据支撑，不超过200字。\n指标：")
                    .append(objectMapper.writeValueAsString(metrics)).append("\n用户问题：").append(question);
            answer = llmService.chat("你是养老机构运营数据助手，只依据给定指标回答，不编造数据。", userMsg.toString());
        } catch (Exception e) {
            log.warn("[A-01] LLM 降级: {}", e.getMessage());
            if (unitScoped) {
                answer = String.format("已为您统计%s(%s)：在住老人 %d 人，本单元占用床位 %d 张，欠费 %s 元（%d 笔），未结案事件 %d 起，本月活动 %d 场。以上为实时口径统计。",
                        String.join("、", dimensions), scopeLabel, checkedIn, occupied,
                        java.math.BigDecimal.valueOf(unpaidTotal).stripTrailingZeros().toPlainString(), unpaid.size(),
                        openIncidents, monthActivities);
            } else {
                long totalBeds = beds.size();
                double occupancyRate = totalBeds == 0 ? 0.0 : Math.round(occupied * 10000.0 / totalBeds) / 100.0;
                answer = String.format("已为您统计：%s。在住老人 %d 人，入住率 %.1f%%，空闲床位 %d 张，欠费 %s 元（%d 笔），未结案事件 %d 起，本月活动 %d 场。以上为实时口径统计。",
                        String.join("、", dimensions), checkedIn, occupancyRate, freeBeds,
                        java.math.BigDecimal.valueOf(unpaidTotal).stripTrailingZeros().toPlainString(), unpaid.size(),
                        openIncidents, monthActivities);
            }
        }
        result.put("answer", answer);

        // 4. 留痕
        AiResultLog logEntry = auditSupport.log("A-01", "ops_query", null,
                question, answer, toJson(metrics), "ops-v1");
        result.put("logId", logEntry.getId());
        result.put("caliberNote", "指标均为系统实时统计口径(" + scopeLabel + ")；AI 解读仅供参考，不作为运营决策唯一依据。");
        return result;
    }

    private Map<String, Object> metric(String name, Object value, String unit, String caliber) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("name", name);
        m.put("value", value);
        m.put("unit", unit);
        m.put("caliber", caliber);
        return m;
    }

    private String toJson(Object value) {
        try {
            return objectMapper.writeValueAsString(value);
        } catch (Exception e) {
            return String.valueOf(value);
        }
    }

    private boolean containsAny(String text, String... keys) {
        if (text == null) {
            return false;
        }
        for (String key : keys) {
            if (text.contains(key)) {
                return true;
            }
        }
        return false;
    }
}
