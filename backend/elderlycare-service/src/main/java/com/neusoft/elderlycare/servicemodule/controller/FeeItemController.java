package com.neusoft.elderlycare.servicemodule.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FeeItem;
import com.neusoft.elderlycare.service.impl.FeeItemServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/fee-items")
@RequiredArgsConstructor
@Tag(name = "收费项目", description = "收费项目 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','FINANCE')")
public class FeeItemController extends BaseCrudController<FeeItem> {
    private final FeeItemServiceImpl feeItemService;

    @Override
    protected IService<FeeItem> service() {
        return feeItemService;
    }
}
