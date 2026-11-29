package com.neusoft.elderlycare.security;

import com.baomidou.mybatisplus.extension.plugins.handler.MultiDataPermissionHandler;
import net.sf.jsqlparser.expression.Expression;
import net.sf.jsqlparser.parser.CCJSqlParserUtil;
import net.sf.jsqlparser.schema.Table;
import org.springframework.stereotype.Component;

import java.util.Locale;
import java.util.Map;

@Component
public class DataScopeHandler implements MultiDataPermissionHandler {

    private static final String FAMILY_ELDER_SUB = "SELECT elder_id FROM family_contact WHERE user_id = %d AND deleted = 0 AND auth_status = '有效'";

    private enum Ref {
        SELF_ID,
        CUSTOMER_ID,
        ELDER_ID,
        BILL_ID,
        UNIT_ID
    }

    private static final Map<String, Ref> TABLE_REFS = Map.ofEntries(
            Map.entry("customer", Ref.SELF_ID),
            Map.entry("check_in", Ref.CUSTOMER_ID),
            Map.entry("check_out", Ref.CUSTOMER_ID),
            Map.entry("outing", Ref.CUSTOMER_ID),
            Map.entry("meal", Ref.CUSTOMER_ID),
            Map.entry("nursing_record", Ref.CUSTOMER_ID),
            Map.entry("service_purchase", Ref.CUSTOMER_ID),
            Map.entry("service_relation", Ref.CUSTOMER_ID),
            Map.entry("medication", Ref.ELDER_ID),
            Map.entry("ability_assessment", Ref.ELDER_ID),
            Map.entry("care_level_change", Ref.ELDER_ID),
            Map.entry("family_contact", Ref.ELDER_ID),
            Map.entry("family_visit", Ref.ELDER_ID),
            Map.entry("family_communication", Ref.ELDER_ID),
            Map.entry("family_feedback", Ref.ELDER_ID),
            Map.entry("admission_risk", Ref.ELDER_ID),
            Map.entry("bed_change_record", Ref.ELDER_ID),
            Map.entry("fee_bill", Ref.ELDER_ID),
            Map.entry("fee_payment", Ref.BILL_ID),
            Map.entry("fee_reduction", Ref.BILL_ID),
            Map.entry("staff", Ref.UNIT_ID),
            Map.entry("nurse_area", Ref.UNIT_ID));

    @Override
    public Expression getSqlSegment(Table table, Expression where, String mappedStatementId) {
        DataScopeContext.Scope scope = DataScopeContext.current();
        if (scope == null || scope.dataScope() == null) {
            return null;
        }
        String dataScope = scope.dataScope();
        if (DataScopeContext.ALL.equals(dataScope) || DataScopeContext.ORG.equals(dataScope)) {
            return null;
        }
        Ref ref = TABLE_REFS.get(normalize(table.getName()));
        if (ref == null) {
            return null;
        }
        String qualifier = table.getAlias() != null ? table.getAlias().getName() : table.getName();
        String sql = DataScopeContext.UNIT.equals(dataScope)
                ? unitCondition(ref, qualifier, scope)
                : selfCondition(ref, qualifier, scope);
        if (sql == null) {
            return null;
        }
        try {
            return CCJSqlParserUtil.parseCondExpression(sql);
        } catch (Exception e) {
            return null;
        }
    }

    private String unitCondition(Ref ref, String qualifier, DataScopeContext.Scope scope) {
        Long unitId = scope.unitId();
        if (unitId == null) {
            return null;
        }
        String unitOwnerSub = String.format(
                "SELECT id FROM customer WHERE unit_id = %d AND deleted = 0", unitId);
        return switch (ref) {
            case UNIT_ID -> qualifier + ".unit_id = " + unitId;
            case SELF_ID -> qualifier + ".unit_id = " + unitId;
            case CUSTOMER_ID -> qualifier + ".customer_id IN (" + unitOwnerSub + ")";
            case ELDER_ID -> qualifier + ".elder_id IN (" + unitOwnerSub + ")";
            case BILL_ID -> qualifier + ".bill_id IN (SELECT id FROM fee_bill WHERE elder_id IN ("
                    + unitOwnerSub + "))";
        };
    }

    private String selfCondition(Ref ref, String qualifier, DataScopeContext.Scope scope) {
        if (!scope.isFamily() || scope.userId() == null) {
            return null;
        }
        String elderSub = String.format(FAMILY_ELDER_SUB, scope.userId());
        return switch (ref) {
            case SELF_ID -> qualifier + ".id IN (" + elderSub + ")";
            case CUSTOMER_ID -> qualifier + ".customer_id IN (" + elderSub + ")";
            case ELDER_ID -> qualifier + ".elder_id IN (" + elderSub + ")";
            case BILL_ID -> qualifier + ".bill_id IN (SELECT id FROM fee_bill WHERE elder_id IN ("
                    + elderSub + "))";
            case UNIT_ID -> null;
        };
    }

    private String normalize(String tableName) {
        if (tableName == null) {
            return "";
        }
        String name = tableName.toLowerCase(Locale.ROOT);
        int dot = name.lastIndexOf('.');
        return dot >= 0 ? name.substring(dot + 1) : name;
    }
}