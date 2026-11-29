package com.neusoft.elderlycare.ai.insight;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.entity.AuditLog;
import com.neusoft.elderlycare.entity.FamilyContact;
import com.neusoft.elderlycare.mapper.FamilyContactMapper;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.AuditLogServiceImpl;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

/**
 * AI 数据范围访问守卫（P0-1）。
 *
 * 依据 §4.2 A-01「按用户权限校验可查询的机构和楼层范围」与 UC-D03 异常流程 3
 * 「越权查询时提示无权限并记录日志」：
 * - A-01 运营问答：ALL/ORG 全院口径；UNIT 本单元口径；SELF（家属/护理员）无运营查询权，
 *   拒绝并写 audit_log 越权记录。
 * - A-05 家属沟通摘要：家属角色仅可查询 family_contact 授权且在有效期的老人。
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class AiAccessGuard {

    private final AuditLogServiceImpl auditLogService;
    private final FamilyContactMapper familyContactMapper;

    /** A-01 运营问答范围；UNIT 返回单元 ID，全院返回 null。越权抛 BusinessException 并留痕。 */
    public Long checkOpsQueryAllowed(String question) {
        DataScopeContext.Scope scope = requireScope();
        switch (scope.dataScope()) {
            case DataScopeContext.ALL, DataScopeContext.ORG -> {
                return null;
            }
            case DataScopeContext.UNIT -> {
                return scope.unitId();
            }
            default -> {
                auditUnauthorized(scope, "A-01", question);
                throw new BusinessException("当前角色无权查询全院运营指标(仅管理员/院长/护理主管可查)");
            }
        }
    }

    /** A-05 等按老人维度查询：家属须有 family_contact 有效授权，其余登录角色放行。 */
    public void checkElderAccessible(String featureCode, Long elderId) {
        DataScopeContext.Scope scope = requireScope();
        if (!scope.isFamily()) {
            return;
        }
        boolean authorized = false;
        if (scope.userId() != null && elderId != null) {
            Long count = familyContactMapper.selectCount(new LambdaQueryWrapper<FamilyContact>()
                    .eq(FamilyContact::getUserId, scope.userId())
                    .eq(FamilyContact::getElderId, elderId)
                    .eq(FamilyContact::getAuthStatus, "有效"));
            authorized = count != null && count > 0;
        }
        if (!authorized) {
            auditUnauthorized(scope, featureCode, "elderId=" + elderId);
            throw new BusinessException("无权查看该老人的数据(家属仅可查看已授权老人)");
        }
    }

    private DataScopeContext.Scope requireScope() {
        DataScopeContext.Scope scope = DataScopeContext.current();
        if (scope == null || scope.dataScope() == null) {
            throw new BusinessException("未登录或登录已过期");
        }
        return scope;
    }

    /** UC-D03 异常流程 3：越权查询写 audit_log */
    private void auditUnauthorized(DataScopeContext.Scope scope, String featureCode, String input) {
        try {
            AuditLog entry = new AuditLog();
            entry.setModule("AI服务");
            entry.setAction("越权拦截");
            entry.setBizType(featureCode);
            entry.setOperatorId(scope.userId());
            entry.setDetail(String.format("越权查询拦截: dataScope=%s, roles=%s, input=%s",
                    scope.dataScope(), scope.roleCodes(), input));
            auditLogService.save(entry);
        } catch (Exception e) {
            log.warn("[P0-1] 越权审计写入失败: {}", e.getMessage());
        }
    }
}
