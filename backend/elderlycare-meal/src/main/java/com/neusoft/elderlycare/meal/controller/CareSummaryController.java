package com.neusoft.elderlycare.meal.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.neusoft.elderlycare.annotation.Audit;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.CareSummary;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.CareSummaryServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/care-summaries")
@RequiredArgsConstructor
@Tag(name = "关怀摘要", description = "周/月关怀摘要确认与推送（F4-05 / A-04 人工兜底）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE','SOCIAL_WORKER')")
public class CareSummaryController extends BaseCrudController<CareSummary> {
    private final CareSummaryServiceImpl careSummaryService;

    @Override
    protected IService<CareSummary> service() {
        return careSummaryService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<CareSummary>> page(PageQuery query) {
        return ApiResponse.success(careSummaryService.pageWithElder(query));
    }

    @Operation(summary = "社工资确认", description = "AI 生成摘要经社工资人工确认后生效")
    @PostMapping("/{id}/confirm")
    @Audit(module = "关怀摘要", action = "关怀摘要人工确认", bizType = "care_summary")
    public ApiResponse<CareSummary> confirm(
            @Parameter(description = "摘要ID", required = true) @PathVariable Long id) {
        CareSummary summary = careSummaryService.getById(id);
        if (summary == null) {
            throw new BusinessException("关怀摘要不存在");
        }
        DataScopeContext.Scope scope = DataScopeContext.current();
        summary.setConfirmBy(scope == null ? null : scope.userId());
        summary.setConfirmAt(LocalDateTime.now());
        return ApiResponse.success(careSummaryService.updateById(summary) ? summary : null);
    }

    @Operation(summary = "推送摘要", description = "确认后推送给家属/照护组")
    @PostMapping("/{id}/push")
    @Audit(module = "关怀摘要", action = "关怀摘要推送", bizType = "care_summary")
    public ApiResponse<CareSummary> push(
            @Parameter(description = "摘要ID", required = true) @PathVariable Long id) {
        CareSummary summary = careSummaryService.getById(id);
        if (summary == null) {
            throw new BusinessException("关怀摘要不存在");
        }
        if (summary.getConfirmAt() == null) {
            throw new BusinessException("摘要未经社工资确认，不可推送");
        }
        summary.setPushStatus("已推送");
        return ApiResponse.success(careSummaryService.updateById(summary) ? summary : null);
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
    public com.neusoft.elderlycare.common.ApiResponse<CareSummary> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody CareSummary body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.PutMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody CareSummary body) {
        return super.update(id, body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
