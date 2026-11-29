package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.HandoverItem;
import com.neusoft.elderlycare.service.impl.HandoverItemServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/handover-items")
@RequiredArgsConstructor
@Tag(name = "交接班明细", description = "交接事项逐项登记与确认（F3-05）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE')")
public class HandoverItemController extends BaseCrudController<HandoverItem> {
    private final HandoverItemServiceImpl handoverItemService;

    @Override
    protected IService<HandoverItem> service() {
        return handoverItemService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<HandoverItem>> page(PageQuery query) {
        return ApiResponse.success(handoverItemService.pageWithElder(query));
    }

    @Operation(summary = "确认事项", description = "接班人逐项确认")
    @PostMapping("/{id}/confirm")
    public ApiResponse<HandoverItem> confirm(
            @Parameter(description = "事项ID", required = true) @PathVariable Long id) {
        HandoverItem item = handoverItemService.getById(id);
        if (item == null) {
            throw new BusinessException("交接事项不存在");
        }
        item.setConfirmed(1);
        return ApiResponse.success(handoverItemService.updateById(item) ? item : null);
    }
}
