package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.neusoft.elderlycare.annotation.Audit;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.InspectionPlan;
import com.neusoft.elderlycare.service.impl.InspectionPlanServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;

@RestController
@RequestMapping("/inspection-plans")
@RequiredArgsConstructor
@Tag(name = "质量检查计划", description = "检查计划 CRUD 与执行/完成（F7-01）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class InspectionPlanController extends BaseCrudController<InspectionPlan> {
    private final InspectionPlanServiceImpl inspectionPlanService;

    @Override
    protected IService<InspectionPlan> service() {
        return inspectionPlanService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<InspectionPlan>> page(PageQuery query) {
        return ApiResponse.success(inspectionPlanService.pageWithChecker(query));
    }

    @Operation(summary = "开始执行", description = "待执行 → 执行中")
    @PostMapping("/{id}/start")
    @Audit(module = "质量管理", action = "开始检查执行", bizType = "inspection_plan")
    public ApiResponse<InspectionPlan> start(
            @Parameter(description = "计划ID", required = true) @PathVariable Long id) {
        InspectionPlan plan = inspectionPlanService.getById(id);
        if (plan == null) {
            throw new BusinessException("检查计划不存在");
        }
        if (!"待执行".equals(plan.getStatus())) {
            throw new BusinessException("仅待执行计划可开始");
        }
        plan.setStatus("执行中");
        return ApiResponse.success(inspectionPlanService.updateById(plan) ? plan : null);
    }

    @Operation(summary = "完成检查", description = "执行中 → 已完成，登记综合得分")
    @PostMapping("/{id}/finish")
    @Audit(module = "质量管理", action = "完成检查", bizType = "inspection_plan")
    public ApiResponse<InspectionPlan> finish(
            @Parameter(description = "计划ID", required = true) @PathVariable Long id,
            @Parameter(description = "综合得分", required = true) @RequestParam BigDecimal score) {
        InspectionPlan plan = inspectionPlanService.getById(id);
        if (plan == null) {
            throw new BusinessException("检查计划不存在");
        }
        if (!"执行中".equals(plan.getStatus())) {
            throw new BusinessException("仅执行中计划可完成");
        }
        plan.setScore(score);
        plan.setStatus("已完成");
        return ApiResponse.success(inspectionPlanService.updateById(plan) ? plan : null);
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
    public com.neusoft.elderlycare.common.ApiResponse<InspectionPlan> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody InspectionPlan body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.PutMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody InspectionPlan body) {
        return super.update(id, body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
