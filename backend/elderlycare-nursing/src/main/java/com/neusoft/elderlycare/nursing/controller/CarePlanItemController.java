package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.CarePlanItem;
import com.neusoft.elderlycare.service.impl.CarePlanItemServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/care-plan-items")
@RequiredArgsConstructor
@Tag(name = "护理计划项目", description = "计划内服务项目/频次/执行时刻（任务生成依据）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE')")
public class CarePlanItemController extends BaseCrudController<CarePlanItem> {
    private final CarePlanItemServiceImpl carePlanItemService;

    @Override
    protected IService<CarePlanItem> service() {
        return carePlanItemService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<CarePlanItem>> page(PageQuery query) {
        return ApiResponse.success(carePlanItemService.pageWithNames(query));
    }
}
