package com.neusoft.elderlycare.customer.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.neusoft.elderlycare.annotation.Audit;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.CareLevelChange;
import com.neusoft.elderlycare.service.impl.CareLevelChangeServiceImpl;
import com.neusoft.elderlycare.customer.service.CareLevelChangeReviewService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/care-level-changes")
@RequiredArgsConstructor
@Tag(name = "照护等级变更", description = "照护等级变更 CRUD 与审核")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','SOCIAL_WORKER','USER','FINANCE')")
public class CareLevelChangeController extends BaseCrudController<CareLevelChange> {
    private final CareLevelChangeServiceImpl careLevelChangeService;
    private final CareLevelChangeReviewService careLevelChangeReviewService;

    @Override
    protected IService<CareLevelChange> service() {
        return careLevelChangeService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<CareLevelChange>> page(PageQuery query) {
        return ApiResponse.success(careLevelChangeService.pageWithElder(query));
    }

    @Operation(summary = "审核通过", description = "院长审核通过并写回老人照护等级")
    @PostMapping("/{id}/approve")
    @Audit(module = "老人档案", action = "等级变更审批通过", bizType = "care_level_change")
    @PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR')")
    public ApiResponse<CareLevelChange> approve(
            @Parameter(description = "变更申请ID", required = true) @PathVariable Long id) {
        return ApiResponse.success(careLevelChangeReviewService.approve(id,
                careLevelChangeReviewService.currentOperator()));
    }

    @Operation(summary = "审核驳回", description = "院长审核驳回")
    @PostMapping("/{id}/reject")
    @Audit(module = "老人档案", action = "等级变更审批驳回", bizType = "care_level_change")
    @PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR')")
    public ApiResponse<CareLevelChange> reject(
            @Parameter(description = "变更申请ID", required = true) @PathVariable Long id,
            @Parameter(description = "驳回备注") @RequestParam(required = false) String remark) {
        return ApiResponse.success(careLevelChangeReviewService.reject(id,
                careLevelChangeReviewService.currentOperator(), remark));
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
    public com.neusoft.elderlycare.common.ApiResponse<CareLevelChange> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody CareLevelChange body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.PutMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody CareLevelChange body) {
        return super.update(id, body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}