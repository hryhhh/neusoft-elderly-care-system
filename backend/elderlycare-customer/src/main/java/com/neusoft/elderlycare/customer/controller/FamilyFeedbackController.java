package com.neusoft.elderlycare.customer.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.neusoft.elderlycare.annotation.Audit;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FamilyFeedback;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.FamilyFeedbackServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/family-feedbacks")
@RequiredArgsConstructor
@Tag(name = "意见与投诉", description = "家属意见/投诉受理、办结与归档（F5-05）")
@PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','SOCIAL_WORKER','USER')")
public class FamilyFeedbackController extends BaseCrudController<FamilyFeedback> {
    private final FamilyFeedbackServiceImpl familyFeedbackService;

    @Override
    protected IService<FamilyFeedback> service() {
        return familyFeedbackService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<FamilyFeedback>> page(PageQuery query) {
        return ApiResponse.success(familyFeedbackService.pageWithElder(query));
    }

    @Operation(summary = "受理指派", description = "待处理 → 处理中，指派处理人与办结期限")
    @PostMapping("/{id}/assign")
    @Audit(module = "家属服务", action = "投诉受理指派", bizType = "family_feedback")
    public ApiResponse<FamilyFeedback> assign(
            @Parameter(description = "反馈ID", required = true) @PathVariable Long id,
            @Parameter(description = "处理人 staff.id", required = true) @RequestParam Long assigneeId,
            @Parameter(description = "办结期限") @RequestParam(required = false) LocalDateTime deadline) {
        FamilyFeedback feedback = familyFeedbackService.getById(id);
        if (feedback == null) {
            throw new BusinessException("反馈记录不存在");
        }
        if (!"待处理".equals(feedback.getStatus())) {
            throw new BusinessException("仅待处理反馈可受理");
        }
        feedback.setAssigneeId(assigneeId);
        feedback.setDeadline(deadline);
        feedback.setStatus("处理中");
        return ApiResponse.success(familyFeedbackService.updateById(feedback) ? feedback : null);
    }

    @Operation(summary = "办结", description = "处理中 → 已办结，登记处理结果")
    @PostMapping("/{id}/resolve")
    @Audit(module = "家属服务", action = "投诉办结", bizType = "family_feedback")
    public ApiResponse<FamilyFeedback> resolve(
            @Parameter(description = "反馈ID", required = true) @PathVariable Long id,
            @Parameter(description = "处理结果", required = true) @RequestParam String result) {
        FamilyFeedback feedback = familyFeedbackService.getById(id);
        if (feedback == null) {
            throw new BusinessException("反馈记录不存在");
        }
        if (!"处理中".equals(feedback.getStatus())) {
            throw new BusinessException("仅处理中反馈可办结");
        }
        feedback.setResult(result);
        feedback.setStatus("已办结");
        return ApiResponse.success(familyFeedbackService.updateById(feedback) ? feedback : null);
    }

    @Operation(summary = "归档", description = "已办结 → 已反馈并归档")
    @PostMapping("/{id}/archive")
    @Audit(module = "家属服务", action = "投诉归档", bizType = "family_feedback")
    public ApiResponse<FamilyFeedback> archive(
            @Parameter(description = "反馈ID", required = true) @PathVariable Long id) {
        FamilyFeedback feedback = familyFeedbackService.getById(id);
        if (feedback == null) {
            throw new BusinessException("反馈记录不存在");
        }
        if (!"已办结".equals(feedback.getStatus())) {
            throw new BusinessException("仅已办结反馈可归档");
        }
        feedback.setStatus("已反馈");
        feedback.setArchiveTime(LocalDateTime.now());
        return ApiResponse.success(familyFeedbackService.updateById(feedback) ? feedback : null);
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
    public com.neusoft.elderlycare.common.ApiResponse<FamilyFeedback> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody FamilyFeedback body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.PutMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody FamilyFeedback body) {
        return super.update(id, body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
