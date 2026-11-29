package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.neusoft.elderlycare.annotation.Audit;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.CarePlan;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.CarePlanServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/care-plans")
@RequiredArgsConstructor
@Tag(name = "护理计划", description = "护理计划 CRUD 与提交/院长审核（F3-01）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE')")
public class CarePlanController extends BaseCrudController<CarePlan> {
    private final CarePlanServiceImpl carePlanService;

    @Override
    protected IService<CarePlan> service() {
        return carePlanService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<CarePlan>> page(PageQuery query) {
        return ApiResponse.success(carePlanService.pageWithElder(query));
    }

    @Operation(summary = "提交审核", description = "草稿 → 待审核")
    @PostMapping("/{id}/submit")
    @Audit(module = "护理计划", action = "提交护理计划审核", bizType = "care_plan")
    public ApiResponse<CarePlan> submit(
            @Parameter(description = "计划ID", required = true) @PathVariable Long id) {
        CarePlan plan = carePlanService.getById(id);
        if (plan == null) {
            throw new BusinessException("护理计划不存在");
        }
        if (!"草稿".equals(plan.getStatus()) && !"已结束".equals(plan.getStatus())) {
            throw new BusinessException("仅草稿计划可提交审核");
        }
        plan.setStatus("待审核");
        return ApiResponse.success(carePlanService.updateById(plan) ? plan : null);
    }

    @Operation(summary = "审核通过", description = "待审核 → 执行中（院长）")
    @PostMapping("/{id}/approve")
    @Audit(module = "护理计划", action = "护理计划审批通过", bizType = "care_plan")
    @PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR')")
    public ApiResponse<CarePlan> approve(
            @Parameter(description = "计划ID", required = true) @PathVariable Long id) {
        CarePlan plan = carePlanService.getById(id);
        if (plan == null) {
            throw new BusinessException("护理计划不存在");
        }
        if (!"待审核".equals(plan.getStatus())) {
            throw new BusinessException("仅待审核计划可审批");
        }
        DataScopeContext.Scope scope = DataScopeContext.current();
        plan.setStatus("执行中");
        plan.setReviewBy(scope == null ? null : scope.userId());
        plan.setReviewAt(LocalDateTime.now());
        return ApiResponse.success(carePlanService.updateById(plan) ? plan : null);
    }

    @Operation(summary = "审核驳回", description = "待审核 → 草稿（院长驳回）")
    @PostMapping("/{id}/reject")
    @Audit(module = "护理计划", action = "护理计划审批驳回", bizType = "care_plan")
    @PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR')")
    public ApiResponse<CarePlan> reject(
            @Parameter(description = "计划ID", required = true) @PathVariable Long id) {
        CarePlan plan = carePlanService.getById(id);
        if (plan == null) {
            throw new BusinessException("护理计划不存在");
        }
        if (!"待审核".equals(plan.getStatus())) {
            throw new BusinessException("仅待审核计划可驳回");
        }
        plan.setStatus("草稿");
        return ApiResponse.success(carePlanService.updateById(plan) ? plan : null);
    }

    @Operation(summary = "结束计划", description = "执行中 → 已结束")
    @PostMapping("/{id}/finish")
    @Audit(module = "护理计划", action = "结束护理计划", bizType = "care_plan")
    public ApiResponse<CarePlan> finish(
            @Parameter(description = "计划ID", required = true) @PathVariable Long id) {
        CarePlan plan = carePlanService.getById(id);
        if (plan == null) {
            throw new BusinessException("护理计划不存在");
        }
        if (!"执行中".equals(plan.getStatus())) {
            throw new BusinessException("仅执行中计划可结束");
        }
        plan.setStatus("已结束");
        return ApiResponse.success(carePlanService.updateById(plan) ? plan : null);
    }
}
