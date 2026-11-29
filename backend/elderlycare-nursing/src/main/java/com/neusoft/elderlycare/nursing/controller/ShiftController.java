package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.Shift;
import com.neusoft.elderlycare.service.impl.ShiftServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/shifts")
@RequiredArgsConstructor
@Tag(name = "班次定义", description = "早/中/晚班次时段维护（F3-02 派发依据）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class ShiftController extends BaseCrudController<Shift> {
    private final ShiftServiceImpl shiftService;

    @Override
    protected IService<Shift> service() {
        return shiftService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<Shift>> page(PageQuery query) {
        return ApiResponse.success(shiftService.pageWithCount(query));
    }
}
