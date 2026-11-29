package com.neusoft.elderlycare.ai.insight;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.neusoft.elderlycare.ai.config.AiConfig;
import com.neusoft.elderlycare.ai.mapper.AiCustomerMapper;
import com.neusoft.elderlycare.ai.mapper.AiNursingRecordMapper;
import com.neusoft.elderlycare.ai.service.LlmService;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.entity.*;
import com.neusoft.elderlycare.mapper.AbilityAssessmentMapper;
import com.neusoft.elderlycare.mapper.AdmissionRiskMapper;
import com.neusoft.elderlycare.mapper.IncidentMapper;
import com.neusoft.elderlycare.mapper.MedicationMapper;
import com.neusoft.elderlycare.security.DataScopeContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 入住风险评估 AI 生成（F2-04 / A-03）。
 *
 * 输入：老人档案 + 最新能力评估 + 在用药物 + 近90天异常事件；
 * 输出：风险等级/原因/照护要点/信息缺口 → 写入 admission_risk（未确认），
 * 经护理主管/医生人工确认（confirm）后生效，全程 ai_result_log 留痕。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class AdmissionRiskAiService {

    private final AiCustomerMapper aiCustomerMapper;
    private final AiNursingRecordMapper aiNursingRecordMapper;
    private final AbilityAssessmentMapper abilityAssessmentMapper;
    private final MedicationMapper medicationMapper;
    private final IncidentMapper incidentMapper;
    private final AdmissionRiskMapper admissionRiskMapper;
    private final LlmService llmService;
    private final AiAuditSupport auditSupport;
    private final AiConfig aiConfig;

    @Transactional
    public AdmissionRisk generate(Long elderId) {
        Customer elder = aiCustomerMapper.selectById(elderId);
        if (elder == null) {
            throw new BusinessException("老人不存在");
        }

        // 1. 汇集输入
        AbilityAssessment latestAssessment = abilityAssessmentMapper.selectList(
                        new LambdaQueryWrapper<AbilityAssessment>()
                                .eq(AbilityAssessment::getDeleted, 0)
                                .eq(AbilityAssessment::getElderId, elderId)
                                .orderByDesc(AbilityAssessment::getAssessTime))
                .stream().findFirst().orElse(null);
        List<Medication> medications = medicationMapper.selectList(new LambdaQueryWrapper<Medication>()
                .eq(Medication::getDeleted, 0)
                .eq(Medication::getElderId, elderId)
                .eq(Medication::getStatus, "使用中"));
        List<Incident> incidents = incidentMapper.selectList(new LambdaQueryWrapper<Incident>()
                .eq(Incident::getDeleted, 0)
                .eq(Incident::getElderId, elderId)
                .ge(Incident::getHappenTime, LocalDateTime.now().minusDays(90)));

        String inputContext = buildInputContext(elder, latestAssessment, medications, incidents);

        // 2. LLM 生成（失败降级为规则评估）
        String riskLevel;
        String riskReasons;
        String carePoints;
        String missingInfo;
        boolean llmOk = false;
        try {
            String system = "你是养老机构入住风险评估助手。输出 JSON：{\"riskLevel\":\"低|中|高\",\"riskReasons\":[...],\"carePoints\":[...],\"missingInfo\":[...]}，只输出 JSON。";
            String raw = llmService.chat(system, inputContext + "\n请评估该老人入住风险并输出 JSON。");
            Map<String, Object> parsed = parseJsonLeniently(raw);
            riskLevel = String.valueOf(parsed.getOrDefault("riskLevel", "中"));
            riskReasons = joinList(parsed.get("riskReasons"));
            carePoints = joinList(parsed.get("carePoints"));
            missingInfo = joinList(parsed.get("missingInfo"));
            llmOk = true;
        } catch (Exception e) {
            log.warn("[A-03] LLM 降级为规则评估: {}", e.getMessage());
            RuleResult rule = ruleBased(elder, latestAssessment, incidents);
            riskLevel = rule.level;
            riskReasons = rule.reasons;
            carePoints = rule.carePoints;
            missingInfo = rule.missingInfo;
        }

        // 3. 落库（未确认态）
        AdmissionRisk risk = new AdmissionRisk();
        risk.setElderId(elderId);
        risk.setRiskLevel(riskLevel);
        risk.setRiskReasons(riskReasons);
        risk.setCarePoints(carePoints);
        risk.setMissingInfo(missingInfo);
        risk.setAiModelVersion(llmOk ? aiConfig.getModel() : "rule-fallback");
        risk.setRemark("AI 生成待人工确认");
        admissionRiskMapper.insert(risk);

        String evidence = String.format("评估：%s；在用药物 %d 种；近90天事件 %d 起",
                latestAssessment == null ? "无" : latestAssessment.getAssessmentType() + "/"
                        + latestAssessment.getTotalScore(),
                medications.size(), incidents.size());
        auditSupport.log("A-03", "admission_risk", risk.getId(),
                inputContext, riskReasons + "｜要点：" + carePoints, evidence,
                llmOk ? "llm" : "rule-v1");
        return risk;
    }

    /** 人工确认（护理主管/医生），同时回写 A-03 审计确认状态 */
    @Transactional
    public AdmissionRisk confirm(Long riskId) {
        AdmissionRisk risk = admissionRiskMapper.selectById(riskId);
        if (risk == null) {
            throw new BusinessException("风险评估记录不存在");
        }
        DataScopeContext.Scope scope = DataScopeContext.current();
        risk.setConfirmBy(scope == null ? null : scope.userId());
        risk.setConfirmAt(LocalDateTime.now());
        admissionRiskMapper.updateById(risk);
        auditSupport.markConfirmed("A-03", risk.getId(), scope == null ? null : scope.userId());
        return risk;
    }

    private String buildInputContext(Customer elder, AbilityAssessment assessment,
                                     List<Medication> medications, List<Incident> incidents) {
        StringBuilder sb = new StringBuilder();
        sb.append("老人：").append(elder.getName())
                .append("，").append(elder.getGender()).append("/")
                .append(elder.getAge()).append("岁")
                .append("，健康状态：").append(nullSafe(elder.getHealthStatus()))
                .append("，照护等级：").append(nullSafe(elder.getCareLevel()))
                .append("，既往史/习惯：").append(nullSafe(elder.getHabitNote())).append("；\n");
        if (assessment != null) {
            sb.append("最新能力评估：ADL=").append(assessment.getAdlScore())
                    .append("，认知=").append(assessment.getCogScore())
                    .append("，情绪=").append(assessment.getEmoScore())
                    .append("，综合=").append(assessment.getTotalScore())
                    .append("，建议等级=").append(nullSafe(assessment.getSuggestedLevel())).append("；\n");
        }
        sb.append("在用药物：").append(medications.stream()
                .map(m -> m.getDrugName() + "(" + nullSafe(m.getDosage()) + ")")
                .collect(Collectors.joining("、"))).append("；\n");
        sb.append("近90天异常事件：").append(incidents.isEmpty() ? "无" : incidents.stream()
                .map(i -> i.getIncidentType() + "/" + i.getLevel())
                .collect(Collectors.joining("、"))).append("。");
        return sb.toString();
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

    @SuppressWarnings("unchecked")
    private String joinList(Object value) {
        if (value instanceof List<?> list) {
            return list.stream().map(String::valueOf).collect(Collectors.joining("；"));
        }
        return value == null ? "" : String.valueOf(value);
    }

    private String nullSafe(String v) {
        return v == null || v.isBlank() ? "未填写" : v;
    }

    private RuleResult ruleBased(Customer elder, AbilityAssessment assessment, List<Incident> incidents) {
        int score = 100;
        List<String> reasons = new java.util.ArrayList<>();
        if (assessment != null && assessment.getTotalScore() != null) {
            double total = assessment.getTotalScore().doubleValue();
            if (total < 40) {
                score -= 40;
                reasons.add("能力评估综合得分仅 " + total + "，重度依赖");
            } else if (total < 60) {
                score -= 25;
                reasons.add("能力评估综合得分 " + total + "，中度依赖");
            } else {
                reasons.add("能力评估综合得分 " + total + "，功能状况尚可");
            }
        } else {
            score -= 10;
            reasons.add("缺少能力评估数据");
        }
        if (!incidents.isEmpty()) {
            score -= Math.min(30, incidents.size() * 10);
            reasons.add("近90天发生异常事件 " + incidents.size() + " 起");
        }
        if (elder.getHealthStatus() != null && (elder.getHealthStatus().contains("差") || elder.getHealthStatus().contains("病"))) {
            score -= 15;
            reasons.add("健康状态欠佳：" + elder.getHealthStatus());
        }
        RuleResult r = new RuleResult();
        r.level = score < 60 ? "高" : (score < 80 ? "中" : "低");
        r.reasons = String.join("；", reasons);
        r.carePoints = "防跌倒巡查；按评估等级安排照护频次；重点观察用药反应与情绪变化";
        r.missingInfo = assessment == null ? "缺少能力评估" : "既往病史与家属沟通记录待补充";
        return r;
    }

    private static class RuleResult {
        String level;
        String reasons;
        String carePoints;
        String missingInfo;
    }
}
