package com.neusoft.elderlycare.servicemodule.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FeeRule;
import com.neusoft.elderlycare.service.impl.FeeRuleServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/fee-rules")
@RequiredArgsConstructor
@Tag(name = "计费规则", description = "计费规则 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','FINANCE')")
public class FeeRuleController extends BaseCrudController<FeeRule> {
    private final FeeRuleServiceImpl feeRuleService;

    @Override
    protected IService<FeeRule> service() {
        return feeRuleService;
    }
}
