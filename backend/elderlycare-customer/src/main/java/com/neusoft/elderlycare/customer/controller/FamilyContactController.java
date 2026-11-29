package com.neusoft.elderlycare.customer.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FamilyContact;
import com.neusoft.elderlycare.service.impl.FamilyContactServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/family-contacts")
@RequiredArgsConstructor
@Tag(name = "家属授权", description = "家属授权 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','SOCIAL_WORKER','USER','FINANCE')")
public class FamilyContactController extends BaseCrudController<FamilyContact> {
    private final FamilyContactServiceImpl familyContactService;

    @Override
    protected IService<FamilyContact> service() {
        return familyContactService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<FamilyContact>> page(PageQuery query) {
        return ApiResponse.success(familyContactService.pageWithElder(query));
    }
}
