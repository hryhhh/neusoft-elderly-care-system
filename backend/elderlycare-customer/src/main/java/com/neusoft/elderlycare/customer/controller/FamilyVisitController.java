package com.neusoft.elderlycare.customer.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FamilyVisit;
import com.neusoft.elderlycare.service.impl.FamilyVisitServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/family-visits")
@RequiredArgsConstructor
@Tag(name = "家属探视登记", description = "探视登记与注意事项提示（F5-01）")
@PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','SOCIAL_WORKER','USER')")
public class FamilyVisitController extends BaseCrudController<FamilyVisit> {
    private final FamilyVisitServiceImpl familyVisitService;

    @Override
    protected IService<FamilyVisit> service() {
        return familyVisitService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<FamilyVisit>> page(PageQuery query) {
        return ApiResponse.success(familyVisitService.pageWithElder(query));
    }
}
