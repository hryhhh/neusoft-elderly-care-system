package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.Handover;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.HandoverServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/handovers")
@RequiredArgsConstructor
@Tag(name = "交接班", description = "交接班登记与逐项确认（F3-05）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE')")
public class HandoverController extends BaseCrudController<Handover> {
    private final HandoverServiceImpl handoverService;

    @Override
    protected IService<Handover> service() {
        return handoverService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<Handover>> page(PageQuery query) {
        return ApiResponse.success(handoverService.pageWithStaff(query));
    }

    @Operation(summary = "确认交接", description = "接班人逐项确认后完成交接")
    @PostMapping("/{id}/confirm")
    public ApiResponse<Handover> confirm(
            @Parameter(description = "交接班ID", required = true) @PathVariable Long id) {
        Handover handover = handoverService.getById(id);
        if (handover == null) {
            throw new BusinessException("交接班记录不存在");
        }
        if (handover.getConfirmed() != null && handover.getConfirmed() == 1) {
            throw new BusinessException("该班次已完成交接确认");
        }
        DataScopeContext.Scope scope = DataScopeContext.current();
        handover.setConfirmed(1);
        handover.setConfirmedBy(scope == null ? null : scope.userId());
        handover.setConfirmedAt(LocalDateTime.now());
        return ApiResponse.success(handoverService.updateById(handover) ? handover : null);
    }
}
