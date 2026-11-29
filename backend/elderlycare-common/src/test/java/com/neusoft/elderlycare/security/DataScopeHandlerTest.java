package com.neusoft.elderlycare.security;

import net.sf.jsqlparser.expression.Expression;
import net.sf.jsqlparser.schema.Table;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@DisplayName("DataScopeHandler 数据权限 SQL 生成测试")
class DataScopeHandlerTest {

    private final DataScopeHandler handler = new DataScopeHandler();

    @AfterEach
    void tearDown() {
        DataScopeContext.clear();
    }

    private Expression segment(String tableName) {
        return handler.getSqlSegment(new Table(tableName), null, "any");
    }

    @Test
    @DisplayName("无上下文时不应拼接条件")
    void noContext_noCondition() {
        assertNull(segment("customer"));
    }

    @Test
    @DisplayName("ALL 范围不应拼接条件")
    void allScope_noCondition() {
        DataScopeContext.set(1L, DataScopeContext.ALL, null, List.of("R_ADMIN"));
        assertNull(segment("customer"));
        assertNull(segment("fee_bill"));
    }

    @Test
    @DisplayName("ORG 范围视为组织内全量，不应拼接条件")
    void orgScope_noCondition() {
        DataScopeContext.set(2L, DataScopeContext.ORG, 1L, List.of("R_SUPERVISOR"));
        assertNull(segment("customer"));
    }

    @Test
    @DisplayName("UNIT 范围应按所属护理单元过滤客户表")
    void unitScope_customerByUnit() {
        DataScopeContext.set(3L, DataScopeContext.UNIT, 5L, List.of("R_NURSE_MANAGER"));
        Expression exp = segment("customer");
        assertNotNull(exp);
        assertEquals("customer.unit_id = 5", exp.toString());
    }

    @Test
    @DisplayName("UNIT 范围应按所属护理单元过滤关联表")
    void unitScope_relatedTableByCustomerUnit() {
        DataScopeContext.set(3L, DataScopeContext.UNIT, 5L, List.of("R_NURSE_MANAGER"));
        Expression exp = segment("check_in");
        assertNotNull(exp);
        assertTrue(exp.toString().contains("check_in.customer_id IN (SELECT id FROM customer WHERE unit_id = 5"));
    }

    @Test
    @DisplayName("UNIT 范围缺少 unitId 时不应拼接条件")
    void unitScopeWithoutUnitId_noCondition() {
        DataScopeContext.set(3L, DataScopeContext.UNIT, null, List.of("R_NURSE_MANAGER"));
        assertNull(segment("customer"));
    }

    @Test
    @DisplayName("SELF 范围家属账号应仅看到授权老人")
    void selfScope_familyElderFilter() {
        DataScopeContext.set(9L, DataScopeContext.SELF, null, List.of("R_FAMILY"));
        Expression exp = segment("medication");
        assertNotNull(exp);
        assertTrue(exp.toString()
                .contains("medication.elder_id IN (SELECT elder_id FROM family_contact WHERE user_id = 9"));
    }

    @Test
    @DisplayName("SELF 范围家属账号查客户表应按客户ID过滤")
    void selfScope_familyCustomerFilter() {
        DataScopeContext.set(9L, DataScopeContext.SELF, null, List.of("R_FAMILY"));
        Expression exp = segment("customer");
        assertNotNull(exp);
        assertTrue(exp.toString().contains("customer.id IN (SELECT elder_id FROM family_contact WHERE user_id = 9"));
    }

    @Test
    @DisplayName("SELF 范围护理员账号不按家属授权过滤")
    void selfScope_staffNoFamilyFilter() {
        DataScopeContext.set(8L, DataScopeContext.SELF, 3L, List.of("R_CAREGIVER"));
        assertNull(segment("nursing_record"));
    }

    @Test
    @DisplayName("账单表按费用ID层级过滤")
    void selfScope_paymentByBill() {
        DataScopeContext.set(9L, DataScopeContext.SELF, null, List.of("R_FAMILY"));
        Expression exp = segment("fee_payment");
        assertNotNull(exp);
        assertTrue(exp.toString().contains("fee_payment.bill_id IN (SELECT id FROM fee_bill WHERE elder_id IN"));
    }

    @Test
    @DisplayName("未配置的表不应拼接条件")
    void unmappedTable_noCondition() {
        DataScopeContext.set(9L, DataScopeContext.SELF, null, List.of("R_FAMILY"));
        assertNull(segment("sys_user"));
        assertNull(segment("fee_item"));
    }
}