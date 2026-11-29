package com.neusoft.elderlycare.customer.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FamilyCommunication;
import com.neusoft.elderlycare.service.impl.FamilyCommunicationServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/family-communications")
@RequiredArgsConstructor
@Tag(name = "家属沟通记录", description = "沟通台账与摘要输入来源（F5-02 / A-05）")
@PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','SOCIAL_WORKER','USER')")
public class FamilyCommunicationController extends BaseCrudController<FamilyCommunication> {
    private final FamilyCommunicationServiceImpl familyCommunicationService;

    @Override
    protected IService<FamilyCommunication> service() {
        return familyCommunicationService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<FamilyCommunication>> page(PageQuery query) {
        return ApiResponse.success(familyCommunicationService.pageWithElder(query));
    }
}
