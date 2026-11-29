package com.neusoft.elderlycare.ai.insight;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.neusoft.elderlycare.ai.mapper.AiCustomerMapper;
import com.neusoft.elderlycare.ai.service.LlmService;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.entity.AiResultLog;
import com.neusoft.elderlycare.entity.Customer;
import com.neusoft.elderlycare.entity.FamilyCommunication;
import com.neusoft.elderlycare.mapper.FamilyCommunicationMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 家属沟通摘要（F5-03 / A-05）。
 *
 * 汇总老人近30天家属沟通记录，生成要点卡 + 下次沟通记录草稿，
 * 供护理主管快速回顾与续写；结果经 ai_result_log 留痕（A-05），
 * 草稿必须经人工确认修改后才能作为正式记录。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FamilyCommSummaryService {

    private final AiCustomerMapper aiCustomerMapper;
    private final FamilyCommunicationMapper familyCommunicationMapper;
    private final LlmService llmService;
    private final AiAuditSupport auditSupport;

    public Map<String, Object> summarize(Long elderId) {
        Customer elder = aiCustomerMapper.selectById(elderId);
        if (elder == null) {
            throw new BusinessException("老人不存在");
        }
        LocalDateTime since = LocalDateTime.now().minusDays(30);
        List<FamilyCommunication> records = familyCommunicationMapper.selectList(
                new LambdaQueryWrapper<FamilyCommunication>()
                        .eq(FamilyCommunication::getDeleted, 0)
                        .eq(FamilyCommunication::getElderId, elderId)
                        .ge(FamilyCommunication::getCommTime, since)
                        .orderByDesc(FamilyCommunication::getCommTime));

        String digest = records.isEmpty() ? "近30天无沟通记录"
                : records.stream()
                .map(r -> String.format("%s %s（%s）：%s",
                        r.getCommTime() == null ? "" : r.getCommTime().toLocalDate(),
                        nullSafe(r.getContactName()), nullSafe(r.getChannel()),
                        abbreviate(r.getContent())))
                .collect(Collectors.joining("\n"));

        // LLM 生成要点卡与草稿（降级为模板拼装）
        String points;
        String draft;
        try {
            String raw = llmService.chat(
                    "你是养老机构家属沟通助手。基于近30天沟通记录输出 JSON：{\"points\":[\"要点1\",\"要点2\",...],\"draft\":\"下次沟通记录草稿（100字内，口语化）\"}，只输出 JSON。",
                    "老人：" + elder.getName() + "。近30天沟通记录：\n" + digest);
            Map<String, Object> parsed = parseJsonLeniently(raw);
            Object p = parsed.get("points");
            points = p instanceof List<?> list
                    ? list.stream().map(String::valueOf).collect(Collectors.joining("\n"))
                    : String.valueOf(p);
            draft = String.valueOf(parsed.getOrDefault("draft", ""));
            if (points.isBlank()) {
                throw new IllegalStateException("空要点");
            }
        } catch (Exception e) {
            log.warn("[A-05] LLM 降级: {}", e.getMessage());
            points = records.isEmpty() ? "近30天无家属沟通，建议主动联系"
                    : records.stream().limit(5)
                    .map(r -> abbreviate(r.getContent()))
                    .collect(Collectors.joining("\n"));
            draft = String.format("您好，%s近期在院状态平稳，饮食与作息正常。想向您同步近况并了解老人居家习惯，方便时请回复。",
                    elder.getName());
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("elderId", elderId);
        result.put("elderName", elder.getName());
        result.put("recordCount", records.size());
        result.put("points", points);
        result.put("draft", draft);
        result.put("period", "近30天");

        AiResultLog logEntry = auditSupport.log("A-05", "family_communication", elderId,
                digest, points + "\n---草稿---\n" + draft,
                "family_communication 近30天 " + records.size() + " 条", "family-comm-v1");
        result.put("logId", logEntry.getId());
        result.put("note", "草稿仅为建议，正式沟通记录需经人工确认修改后录入。");
        return result;
    }

    private String abbreviate(String text) {
        if (text == null || text.isBlank()) {
            return "（未记录内容）";
        }
        return text.length() <= 80 ? text : text.substring(0, 80) + "…";
    }

    private String nullSafe(String v) {
        return v == null || v.isBlank() ? "-" : v;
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
}
