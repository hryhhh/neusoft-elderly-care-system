package com.neusoft.elderlycare.customer.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.AbilityAssessment;
import com.neusoft.elderlycare.service.impl.AbilityAssessmentServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/assessments")
@RequiredArgsConstructor
@Tag(name = "能力评估", description = "能力评估 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','SOCIAL_WORKER','USER','FINANCE')")
public class AbilityAssessmentController extends BaseCrudController<AbilityAssessment> {
    private final AbilityAssessmentServiceImpl abilityAssessmentService;

    @Override
    protected IService<AbilityAssessment> service() {
        return abilityAssessmentService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<AbilityAssessment>> page(PageQuery query) {
        return ApiResponse.success(abilityAssessmentService.pageWithElder(query));
    }
}
