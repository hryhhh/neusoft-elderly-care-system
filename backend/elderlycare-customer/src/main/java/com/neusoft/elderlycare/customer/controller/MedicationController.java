package com.neusoft.elderlycare.customer.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.Medication;
import com.neusoft.elderlycare.service.impl.MedicationServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/medications")
@RequiredArgsConstructor
@Tag(name = "用药档案", description = "用药档案 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','SOCIAL_WORKER','USER','FINANCE')")
public class MedicationController extends BaseCrudController<Medication> {
    private final MedicationServiceImpl medicationService;

    @Override
    protected IService<Medication> service() {
        return medicationService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<Medication>> page(PageQuery query) {
        return ApiResponse.success(medicationService.pageWithElder(query));
    }
}
