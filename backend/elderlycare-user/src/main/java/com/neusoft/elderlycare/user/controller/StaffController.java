package com.neusoft.elderlycare.user.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.Staff;
import com.neusoft.elderlycare.service.impl.StaffServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/staffs")
@RequiredArgsConstructor
@Tag(name = "员工管理", description = "员工管理 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
public class StaffController extends BaseCrudController<Staff> {
    private final StaffServiceImpl staffService;

    @Override
    protected IService<Staff> service() {
        return staffService;
    }
}
