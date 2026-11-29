package com.neusoft.elderlycare.meal.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.neusoft.elderlycare.annotation.Audit;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.Activity;
import com.neusoft.elderlycare.service.impl.ActivityServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/activities")
@RequiredArgsConstructor
@Tag(name = "活动计划", description = "活动发布、取消与结束（F4-03）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE','SOCIAL_WORKER')")
public class ActivityController extends BaseCrudController<Activity> {
    private final ActivityServiceImpl activityService;

    @Override
    protected IService<Activity> service() {
        return activityService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<Activity>> page(PageQuery query) {
        return ApiResponse.success(activityService.pageWithOrganizer(query));
    }

    @Operation(summary = "发布活动", description = "待报名 → 报名中")
    @PostMapping("/{id}/publish")
    @Audit(module = "餐饮活动", action = "发布活动", bizType = "activity")
    public ApiResponse<Activity> publish(
            @Parameter(description = "活动ID", required = true) @PathVariable Long id) {
        Activity activity = activityService.getById(id);
        if (activity == null) {
            throw new BusinessException("活动不存在");
        }
        if (!"待报名".equals(activity.getStatus())) {
            throw new BusinessException("仅待报名活动可发布");
        }
        activity.setStatus("报名中");
        return ApiResponse.success(activityService.updateById(activity) ? activity : null);
    }

    @Operation(summary = "开始活动", description = "报名中 → 进行中")
    @PostMapping("/{id}/start")
    @Audit(module = "餐饮活动", action = "开始活动", bizType = "activity")
    public ApiResponse<Activity> start(
            @Parameter(description = "活动ID", required = true) @PathVariable Long id) {
        Activity activity = activityService.getById(id);
        if (activity == null) {
            throw new BusinessException("活动不存在");
        }
        if (!"报名中".equals(activity.getStatus())) {
            throw new BusinessException("仅报名中活动可开始");
        }
        activity.setStatus("进行中");
        return ApiResponse.success(activityService.updateById(activity) ? activity : null);
    }

    @Operation(summary = "结束活动", description = "进行中/报名中 → 已结束")
    @PostMapping("/{id}/finish")
    @Audit(module = "餐饮活动", action = "结束活动", bizType = "activity")
    public ApiResponse<Activity> finish(
            @Parameter(description = "活动ID", required = true) @PathVariable Long id) {
        Activity activity = activityService.getById(id);
        if (activity == null) {
            throw new BusinessException("活动不存在");
        }
        if ("已结束".equals(activity.getStatus()) || "已取消".equals(activity.getStatus())) {
            throw new BusinessException("活动已结束或已取消");
        }
        activity.setStatus("已结束");
        return ApiResponse.success(activityService.updateById(activity) ? activity : null);
    }

    @Operation(summary = "取消活动", description = "待报名/报名中 → 已取消")
    @PostMapping("/{id}/cancel")
    @Audit(module = "餐饮活动", action = "取消活动", bizType = "activity")
    public ApiResponse<Activity> cancel(
            @Parameter(description = "活动ID", required = true) @PathVariable Long id) {
        Activity activity = activityService.getById(id);
        if (activity == null) {
            throw new BusinessException("活动不存在");
        }
        if (!"待报名".equals(activity.getStatus()) && !"报名中".equals(activity.getStatus())) {
            throw new BusinessException("仅未开始活动可取消");
        }
        activity.setStatus("已取消");
        return ApiResponse.success(activityService.updateById(activity) ? activity : null);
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
    public com.neusoft.elderlycare.common.ApiResponse<Activity> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody Activity body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.PutMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody Activity body) {
        return super.update(id, body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
