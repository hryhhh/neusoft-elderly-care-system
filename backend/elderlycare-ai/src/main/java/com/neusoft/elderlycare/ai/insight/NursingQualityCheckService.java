package com.neusoft.elderlycare.ai.insight;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.neusoft.elderlycare.ai.mapper.AiNursingRecordMapper;
import com.neusoft.elderlycare.ai.service.LlmService;
import com.neusoft.elderlycare.entity.AiResultLog;
import com.neusoft.elderlycare.entity.NursingRecord;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 护理记录质检（F3-04 / A-02）。
 *
 * 规则层（rule-v1）：扫描近 N 天护理记录，标记 缺项 / 过简 / 雷同 三类问题；
 * LLM 层对问题记录做归纳点评（可选降级）。结果写入 ai_result_log（A-02）。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class NursingQualityCheckService {

    private final AiNursingRecordMapper aiNursingRecordMapper;
    private final LlmService llmService;
    private final AiAuditSupport auditSupport;

    public Map<String, Object> check(Long elderId, int days) {
        int lookbackDays = Math.max(1, Math.min(days, 90));
        LocalDateTime since = LocalDateTime.now().minusDays(lookbackDays);

        LambdaQueryWrapper<NursingRecord> w = new LambdaQueryWrapper<>();
        w.eq(NursingRecord::getDeleted, 0)
                .ge(NursingRecord::getNursingTime, since)
                .orderByDesc(NursingRecord::getNursingTime);
        if (elderId != null) {
            w.eq(NursingRecord::getCustomerId, elderId);
        }
        List<NursingRecord> records = aiNursingRecordMapper.selectList(w);

        // ---- 规则质检 ----
        List<Map<String, Object>> issues = new ArrayList<>();
        for (NursingRecord record : records) {
            boolean resultMissing = record.getResult() == null || record.getResult().isBlank();
            boolean remarkMissing = record.getRemark() == null || record.getRemark().isBlank();
            if (resultMissing && remarkMissing) {
                issues.add(issue(record, "缺项", "结果与备注均为空"));
                continue;
            }
            String text = Optional.ofNullable(record.getRemark()).orElse("");
            if (!resultMissing && remarkMissing) {
                issues.add(issue(record, "缺项", "备注未填写"));
            } else if (text.length() < 10) {
                issues.add(issue(record, "过简", "备注内容不足10字：" + text));
            }
        }
        // 雷同：同一备注文案在多条记录重复出现
        Map<String, Long> dup = records.stream()
                .filter(r -> r.getRemark() != null && !r.getRemark().isBlank())
                .collect(Collectors.groupingBy(NursingRecord::getRemark, Collectors.counting()));
        dup.entrySet().stream().filter(e -> e.getValue() > 1).limit(20).forEach(e -> {
            List<NursingRecord> hits = records.stream()
                    .filter(r -> e.getKey().equals(r.getRemark())).toList();
            issues.add(issue(hits.get(0), "雷同",
                    String.format("相同备注在 %d 条记录中重复出现，例如记录ID=%d", e.getValue(), hits.get(0).getId())));
        });

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("checkedCount", records.size());
        result.put("lookbackDays", lookbackDays);
        result.put("issueCount", issues.size());
        result.put("issues", issues);

        // ---- LLM 归纳（降级为规则统计描述）----
        String summary;
        try {
            String userMsg = String.format(
                    "近%d天共抽查护理记录%d条，规则质检发现问题%d条（类型分布：%s）。请用不超过120字中文点评整体记录质量并给出1-2条改进建议。",
                    lookbackDays, records.size(), issues.size(), typeDistribution(issues));
            summary = llmService.chat("你是养老机构护理质控助手，语气专业克制。", userMsg);
        } catch (Exception e) {
            log.warn("[A-02] LLM 降级: {}", e.getMessage());
            summary = String.format("抽查 %d 条记录，发现问题 %d 条（%s）。建议：督促当班护理员实时填写，杜绝补记与雷同文案。",
                    records.size(), issues.size(), typeDistribution(issues));
        }
        result.put("summary", summary);
        result.put("ruleVersion", "nursing-quality-v1");

        AiResultLog logEntry = auditSupport.log("A-02", "nursing_record", elderId,
                String.format("elderId=%s, days=%d", elderId, lookbackDays),
                summary, String.valueOf(issues), "nursing-quality-v1");
        result.put("logId", logEntry.getId());
        return result;
    }

    private Map<String, Object> issue(NursingRecord record, String type, String detail) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("recordId", record.getId());
        m.put("recordNo", record.getRecordNo());
        m.put("elderId", record.getCustomerId());
        m.put("nursingTime", record.getNursingTime());
        m.put("type", type);
        m.put("detail", detail);
        return m;
    }

    private String typeDistribution(List<Map<String, Object>> issues) {
        Map<String, Long> counts = issues.stream()
                .collect(Collectors.groupingBy(i -> String.valueOf(i.get("type")), Collectors.counting()));
        return counts.isEmpty() ? "无" : counts.toString();
    }
}
