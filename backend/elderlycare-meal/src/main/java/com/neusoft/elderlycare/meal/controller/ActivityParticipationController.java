package com.neusoft.elderlycare.meal.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.Activity;
import com.neusoft.elderlycare.entity.ActivityParticipation;
import com.neusoft.elderlycare.service.impl.ActivityParticipationServiceImpl;
import com.neusoft.elderlycare.service.impl.ActivityServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/activity-participations")
@RequiredArgsConstructor
@Tag(name = "活动参与记录", description = "报名登记与到场签到（F4-04）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE','SOCIAL_WORKER')")
public class ActivityParticipationController extends BaseCrudController<ActivityParticipation> {
    private final ActivityParticipationServiceImpl participationService;
    private final ActivityServiceImpl activityService;

    @Override
    protected IService<ActivityParticipation> service() {
        return participationService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<ActivityParticipation>> page(PageQuery query) {
        return ApiResponse.success(participationService.pageWithElder(query));
    }

    @Operation(summary = "到场签到", description = "登记实际参与状态与情绪表现（关怀摘要素材）")
    @PostMapping("/{id}/checkin")
    public ApiResponse<ActivityParticipation> checkin(
            @Parameter(description = "参与记录ID", required = true) @PathVariable Long id,
            @Parameter(description = "实际参与状态，默认已参与") @RequestParam(defaultValue = "已参与") String actualStatus,
            @Parameter(description = "情绪表现") @RequestParam(required = false) String mood) {
        ActivityParticipation participation = participationService.getById(id);
        if (participation == null) {
            throw new BusinessException("参与记录不存在");
        }
        participation.setActualStatus(actualStatus);
        if (mood != null && !mood.isBlank()) {
            participation.setMood(mood);
        }
        return ApiResponse.success(participationService.updateById(participation) ? participation : null);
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
    public com.neusoft.elderlycare.common.ApiResponse<ActivityParticipation> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody ActivityParticipation body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.PutMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody ActivityParticipation body) {
        return super.update(id, body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
