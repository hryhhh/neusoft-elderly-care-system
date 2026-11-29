package com.neusoft.elderlycare.user.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.SysRole;
import com.neusoft.elderlycare.service.impl.SysRoleServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/roles")
@RequiredArgsConstructor
@Tag(name = "角色权限", description = "角色权限 CRUD")
@PreAuthorize("hasRole('ADMIN')")
public class SysRoleController extends BaseCrudController<SysRole> {
    private final SysRoleServiceImpl sysRoleService;

    @Override
    protected IService<SysRole> service() {
        return sysRoleService;
    }
}
