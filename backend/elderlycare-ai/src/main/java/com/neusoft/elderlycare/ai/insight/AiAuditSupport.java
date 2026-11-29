package com.neusoft.elderlycare.ai.insight;

import com.neusoft.elderlycare.ai.config.AiConfig;
import com.neusoft.elderlycare.entity.AiResultLog;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.AiResultLogServiceImpl;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/**
 * AI 结果审计留痕（default.md §4.4/§4.5：AI 输出必须留痕并经人工确认）。
 * P0-4：生成时即填充操作人（§4.4(4)「每条 AI 结果保留输入、输出、引用依据、操作人和时间」）。
 */
@Component
@RequiredArgsConstructor
public class AiAuditSupport {

    private final AiResultLogServiceImpl aiResultLogService;
    private final AiConfig aiConfig;

    public AiResultLog log(String featureCode, String bizType, Long bizId,
                           String input, String output, String evidence, String ruleVersion) {
        AiResultLog entry = new AiResultLog();
        entry.setFeatureCode(featureCode);
        entry.setBizType(bizType);
        entry.setBizId(bizId);
        entry.setInputSnapshot(truncate(input));
        entry.setOutput(truncate(output));
        entry.setEvidence(truncate(evidence));
        entry.setModelVersion(aiConfig.getModel());
        entry.setRuleVersion(ruleVersion);
        entry.setConfirmStatus("待确认");
        DataScopeContext.Scope scope = DataScopeContext.current();
        if (scope != null) {
            entry.setOperatorId(scope.userId());
        }
        aiResultLogService.save(entry);
        return entry;
    }

    /** 标记某功能某业务最新一条待确认审计为已确认（人工确认回写） */
    public void markConfirmed(String featureCode, Long bizId, Long operatorId) {
        com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<AiResultLog> w =
                new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<>();
        w.eq(AiResultLog::getFeatureCode, featureCode)
                .eq(AiResultLog::getBizId, bizId)
                .and(q -> q.isNull(AiResultLog::getConfirmStatus)
                        .or().eq(AiResultLog::getConfirmStatus, "")
                        .or().eq(AiResultLog::getConfirmStatus, "待确认"))
                .orderByDesc(AiResultLog::getId)
                .last("LIMIT 1");
        AiResultLog latest = aiResultLogService.getOne(w, false);
        if (latest != null) {
            latest.setConfirmStatus("已确认");
            latest.setOperatorId(operatorId);
            latest.setConfirmAt(java.time.LocalDateTime.now());
            aiResultLogService.updateById(latest);
        }
    }

    /** 落库字段为 text，超长截断保护 */
    private String truncate(String text) {
        if (text == null) {
            return null;
        }
        return text.length() <= 60000 ? text : text.substring(0, 60000);
    }
}
