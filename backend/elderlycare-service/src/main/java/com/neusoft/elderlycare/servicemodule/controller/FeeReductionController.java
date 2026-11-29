package com.neusoft.elderlycare.servicemodule.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.neusoft.elderlycare.annotation.Audit;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FeeReduction;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.FeeReductionServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/fee-reductions")
@RequiredArgsConstructor
@Tag(name = "费用减免", description = "费用减免 CRUD 与审批")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','FINANCE')")
public class FeeReductionController extends BaseCrudController<FeeReduction> {
    private final FeeReductionServiceImpl feeReductionService;

    @Override
    protected IService<FeeReduction> service() {
        return feeReductionService;
    }

    @Operation(summary = "提交减免申请", description = "提交后进入待审批")
    @PostMapping("/submit")
    @Audit(module = "费用管理", action = "提交减免申请", bizType = "fee_reduction")
    public ApiResponse<FeeReduction> submit(@RequestBody FeeReduction reduction) {
        return ApiResponse.success(feeReductionService.submit(reduction));
    }

    @Operation(summary = "批准减免", description = "院长批准并写回账单应收金额")
    @PostMapping("/{id}/approve")
    @Audit(module = "费用管理", action = "批准减免", bizType = "fee_reduction")
    @PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR')")
    public ApiResponse<FeeReduction> approve(
            @Parameter(description = "减免申请ID", required = true) @PathVariable Long id) {
        DataScopeContext.Scope scope = DataScopeContext.current();
        return ApiResponse.success(feeReductionService.approve(id, scope == null ? null : scope.userId()));
    }

    @Operation(summary = "驳回减免", description = "院长驳回")
    @PostMapping("/{id}/reject")
    @Audit(module = "费用管理", action = "驳回减免", bizType = "fee_reduction")
    @PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR')")
    public ApiResponse<FeeReduction> reject(
            @Parameter(description = "减免申请ID", required = true) @PathVariable Long id) {
        DataScopeContext.Scope scope = DataScopeContext.current();
        return ApiResponse.success(feeReductionService.reject(id, scope == null ? null : scope.userId()));
    }
}