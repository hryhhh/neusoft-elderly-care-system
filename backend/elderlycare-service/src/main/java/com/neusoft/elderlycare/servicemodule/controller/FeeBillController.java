package com.neusoft.elderlycare.servicemodule.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.annotation.Audit;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.AuditLog;
import com.neusoft.elderlycare.entity.FeeBill;
import com.neusoft.elderlycare.security.DashboardAccess;
import com.neusoft.elderlycare.feign.CustomerFeignClient;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.AuditLogServiceImpl;
import com.neusoft.elderlycare.service.impl.FeeBillServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.YearMonth;
import java.util.Map;

@RestController
@RequestMapping("/fee-bills")
@RequiredArgsConstructor
@Tag(name = "月度账单", description = "月度账单生成/发布与欠费统计（金额修改仅走业务流程）")
@PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','USER','FINANCE')")
public class FeeBillController extends BaseCrudController<FeeBill> {
    private final FeeBillServiceImpl feeBillService;
    private final CustomerFeignClient customerFeignClient;
    private final AuditLogServiceImpl auditLogService;

    @Override
    protected IService<FeeBill> service() {
        return feeBillService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<FeeBill>> page(PageQuery query) {
        return ApiResponse.success(feeBillService.pageWithElder(query));
    }

    /**
     * P0-3 关键业务规则(5)：账单金额/状态调整须经院长审批，禁止 CRUD 直改。
     * 合法路径：生成(系统算价) → 发布 → 缴费登记 → 减免审批。
     */
    @Override
    @Operation(summary = "修改(已封禁)", description = "账单金额/状态不允许直接修改,请走缴费登记/减免审批/发布流程")
    @PutMapping("/{id}")
    public ApiResponse<Boolean> update(@PathVariable Long id, @RequestBody FeeBill body) {
        recordBlockedAttempt(id);
        return new ApiResponse<>(403, "账单金额/状态不允许直接修改:请走缴费登记、减免审批或发布流程(P0-3 审批封禁)", false);
    }

    private void recordBlockedAttempt(Long id) {
        try {
            DataScopeContext.Scope scope = DataScopeContext.current();
            AuditLog log = new AuditLog();
            log.setModule("费用管理");
            log.setAction("直改拦截");
            log.setBizType("fee_bill");
            log.setBizId(id);
            log.setOperatorId(scope == null ? null : scope.userId());
            log.setDetail("试图 PUT /fee-bills/" + id + " 直接修改账单,已按规则(5)拦截");
            auditLogService.save(log);
        } catch (Exception ignored) {
            // 审计失败不改变拦截结果
        }
    }

    @Operation(summary = "幂等生成月度账单", description = "按 (老人, 账期) 唯一键幂等生成；金额按入住天数/照护等级/实际消费计算(P0-2)")
    @PostMapping("/generate")
    public ApiResponse<FeeBill> generate(
            @Parameter(description = "老人ID", required = true) @RequestParam Long elderId,
            @Parameter(description = "账期 yyyy-MM", required = true) @RequestParam String billMonth) {
        FeeBill bill = feeBillService.generateMonthlyBill(elderId, billMonth);
        if (bill == null) {
            return new ApiResponse<>(400, "该老人账期内无有效入住,未生成账单", null);
        }
        return ApiResponse.success(bill);
    }

    @Operation(summary = "批量补跑月度账单", description = "对全体客户幂等补跑指定账期(默认上月),返回生成统计(P0-2 手工补跑)")
    @PostMapping("/generate-batch")
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
    public ApiResponse<Map<String, Object>> generateBatch(
            @Parameter(description = "账期 yyyy-MM,默认上月") @RequestParam(required = false) String billMonth) {
        String month = billMonth == null || billMonth.isBlank()
                ? YearMonth.from(java.time.LocalDate.now()).minusMonths(1).toString()
                : billMonth;
        var resp = customerFeignClient.ids(null);
        var elderIds = resp == null || resp.getData() == null ? java.util.List.<Long>of() : resp.getData();
        return ApiResponse.success(feeBillService.generateBatch(elderIds, month));
    }

    @Operation(summary = "发布账单", description = "待生成/待发布 → 待支付（关键操作留痕）")
    @PostMapping("/{id}/publish")
    @Audit(module = "费用管理", action = "发布账单", bizType = "fee_bill")
    @PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','FINANCE')")
    public ApiResponse<FeeBill> publish(
            @Parameter(description = "账单ID", required = true) @PathVariable Long id) {
        DataScopeContext.Scope scope = DataScopeContext.current();
        return ApiResponse.success(feeBillService.publish(id, scope == null ? null : scope.userId()));
    }

    @Operation(summary = "欠费汇总", description = "未结清账单数/欠费总额/涉及老人数（仪表盘 F7-04 口径）")
    @PreAuthorize(DashboardAccess.RULE)
    @GetMapping("/arrears")
    public ApiResponse<Map<String, Object>> arrears() {
        return ApiResponse.success(feeBillService.arrearsStats());
    }

    @Operation(summary = "老人未结清摘要", description = "指定老人未结清账单数与金额（退住结清联动 F2-05）")
    @GetMapping("/unpaid/summary")
    public ApiResponse<Map<String, Object>> unpaidSummary(
            @Parameter(description = "老人ID", required = true) @RequestParam Long elderId) {
        return ApiResponse.success(feeBillService.unpaidSummary(elderId));
    }

    // ===== 显式覆写继承的 CRUD 端点：Spring Security 仅在方法声明类上查找 @PreAuthorize，
    //    不覆写时类级注解对继承方法不生效（见 default.md 权限矩阵对齐） =====
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/export")
    public void export(com.neusoft.elderlycare.common.PageQuery query, jakarta.servlet.http.HttpServletResponse response,
            jakarta.servlet.http.HttpServletRequest request) throws Exception {
        super.export(query, response, request);
    }
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/<built-in function id>")
    public com.neusoft.elderlycare.common.ApiResponse<FeeBill> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody FeeBill body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
