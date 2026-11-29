package com.neusoft.elderlycare.ai.insight;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.neusoft.elderlycare.ai.mapper.AiCustomerMapper;
import com.neusoft.elderlycare.ai.mapper.AiMealMapper;
import com.neusoft.elderlycare.ai.mapper.AiNursingRecordMapper;
import com.neusoft.elderlycare.ai.service.LlmService;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.entity.*;
import com.neusoft.elderlycare.mapper.ActivityMapper;
import com.neusoft.elderlycare.mapper.ActivityParticipationMapper;
import com.neusoft.elderlycare.mapper.CareSummaryMapper;
import com.neusoft.elderlycare.mapper.IncidentMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 关怀摘要与活动建议（F4-05 / A-04）。
 *
 * 汇总老人当月膳食（特殊饮食）、活动参与与情绪表现、护理记录、异常事件，
 * 生成约200字关怀摘要与活动建议 → 写入 care_summary（待推送，需社工资确认），
 * ai_result_log 留痕（A-04）。幂等：同 (elder, period) 已存在则更新原文。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class CareSummaryAiService {

    private final AiCustomerMapper aiCustomerMapper;
    private final AiMealMapper aiMealMapper;
    private final AiNursingRecordMapper aiNursingRecordMapper;
    private final ActivityMapper activityMapper;
    private final ActivityParticipationMapper activityParticipationMapper;
    private final IncidentMapper incidentMapper;
    private final CareSummaryMapper careSummaryMapper;
    private final LlmService llmService;
    private final AiAuditSupport auditSupport;

    @Transactional
    public CareSummary generate(Long elderId, String period) {
        String targetPeriod = (period == null || period.isBlank()) ? YearMonth.now().toString() : period;
        YearMonth ym = YearMonth.parse(targetPeriod);
        LocalDate start = ym.atDay(1);
        LocalDate end = ym.atEndOfMonth();

        Customer elder = aiCustomerMapper.selectById(elderId);
        if (elder == null) {
            throw new BusinessException("老人不存在");
        }

        // 1. 汇总当月素材
        List<Meal> meals = aiMealMapper.selectList(new LambdaQueryWrapper<Meal>()
                .eq(Meal::getDeleted, 0)
                .eq(Meal::getCustomerId, elderId)
                .between(Meal::getMealDate, start, end));
        String dietNote = meals.isEmpty() ? "本月无膳食记录"
                : ("记录 " + meals.size() + " 天"
                + (meals.stream().anyMatch(m -> m.getSpecialNeed() != null && !m.getSpecialNeed().isBlank())
                ? "，存在特殊饮食要求" : "，饮食正常"));

        List<ActivityParticipation> participations = activityParticipationMapper.selectList(
                new LambdaQueryWrapper<ActivityParticipation>()
                        .eq(ActivityParticipation::getDeleted, 0)
                        .eq(ActivityParticipation::getElderId, elderId));
        Map<Long, Activity> activityMap = participations.isEmpty() ? Map.of()
                : activityMapper.selectList(new LambdaQueryWrapper<Activity>()
                .eq(Activity::getDeleted, 0)
                .in(Activity::getId, participations.stream().map(ActivityParticipation::getActivityId).distinct().toList())
                .between(Activity::getStartTime, start.atStartOfDay(), end.atTime(23, 59, 59)))
                .stream().collect(Collectors.toMap(Activity::getId, a -> a));
        String activityNote = participations.isEmpty() ? "本月无活动参与"
                : participations.stream()
                .map(p -> {
                    Activity a = activityMap.get(p.getActivityId());
                    String title = a == null ? "活动" : a.getTitle();
                    String mood = p.getMood() == null || p.getMood().isBlank() ? "" : "（" + p.getMood() + "）";
                    return title + mood;
                })
                .collect(Collectors.joining("、"));

        long nursingCount = aiNursingRecordMapper.selectCount(new LambdaQueryWrapper<NursingRecord>()
                .eq(NursingRecord::getDeleted, 0)
                .eq(NursingRecord::getCustomerId, elderId)
                .between(NursingRecord::getNursingTime, start.atStartOfDay(), end.atTime(23, 59, 59)));
        long incidentCount = incidentMapper.selectCount(new LambdaQueryWrapper<Incident>()
                .eq(Incident::getDeleted, 0)
                .eq(Incident::getElderId, elderId)
                .between(Incident::getHappenTime, start.atStartOfDay(), end.atTime(23, 59, 59)));

        StringBuilder refs = new StringBuilder();
        refs.append("meal:").append(meals.size()).append("条;")
                .append("activity:").append(participations.size()).append("条;")
                .append("nursing:").append(nursingCount).append("条;")
                .append("incident:").append(incidentCount).append("条");

        // 2. LLM 生成摘要 + 建议（失败降级模板）
        String inputContext = String.format(
                "老人：%s（%s/%s岁，照护等级 %s）。%s；活动参与：%s；护理记录 %d 条；异常事件 %d 起。",
                elder.getName(), elder.getGender(), elder.getAge(), nullSafe(elder.getCareLevel()),
                dietNote, activityNote, nursingCount, incidentCount);
        String summaryText;
        String suggestions;
        try {
            String raw = llmService.chat(
                    "你是养老机构社工资助手。根据给定月度素材输出 JSON：{\"summary\":\"约200字关怀摘要（饮食/活动/情绪/照护）\",\"suggestions\":[\"活动建议1\",\"活动建议2\",\"活动建议3\"]}，只输出 JSON。",
                    inputContext);
            Map<String, Object> parsed = parseJsonLeniently(raw);
            summaryText = String.valueOf(parsed.getOrDefault("summary", ""));
            Object sug = parsed.get("suggestions");
            suggestions = sug instanceof List<?> list
                    ? list.stream().map(String::valueOf).collect(Collectors.joining("；"))
                    : String.valueOf(sug);
            if (summaryText.isBlank()) {
                throw new IllegalStateException("空摘要");
            }
        } catch (Exception e) {
            log.warn("[A-04] LLM 降级: {}", e.getMessage());
            summaryText = String.format("%s本月%s；参与活动：%s；护理记录 %d 条，异常事件 %d 起。整体状态平稳，请持续关注饮食与情绪变化。",
                    elder.getName(), dietNote, activityNote, nursingCount, incidentCount);
            suggestions = "书法/手工兴趣活动；每日上午散步；认知训练小游戏";
        }

        // 3. 幂等 upsert care_summary（待推送，社工资确认后可推送）
        CareSummary existing = careSummaryMapper.selectOne(new LambdaQueryWrapper<CareSummary>()
                .eq(CareSummary::getElderId, elderId)
                .eq(CareSummary::getPeriod, targetPeriod)
                .eq(CareSummary::getDeleted, 0)
                .last("LIMIT 1"), false);
        CareSummary summary = existing != null ? existing : new CareSummary();
        summary.setElderId(elderId);
        summary.setPeriod(targetPeriod);
        summary.setSummary(summaryText);
        summary.setActivitySuggestions(suggestions);
        summary.setSourceRefs(refs.toString());
        summary.setPushStatus(existing != null && existing.getPushStatus() != null
                ? existing.getPushStatus() : "待推送");
        summary.setConfirmAt(null);
        summary.setConfirmBy(null);
        if (existing == null) {
            careSummaryMapper.insert(summary);
        } else {
            careSummaryMapper.updateById(summary);
        }

        auditSupport.log("A-04", "care_summary", summary.getId(),
                inputContext, summaryText + "｜建议：" + suggestions, refs.toString(), "care-summary-v1");
        return summary;
    }

    private Map<String, Object> parseJsonLeniently(String raw) throws Exception {
        String json = raw == null ? "" : raw.trim();
        int start = json.indexOf('{');
        int end = json.lastIndexOf('}');
        if (start >= 0 && end > start) {
            json = json.substring(start, end + 1);
        }
        return new com.fasterxml.jackson.databind.ObjectMapper().readValue(json, Map.class);
    }

    private String nullSafe(String v) {
        return v == null || v.isBlank() ? "未评估" : v;
    }
}
