package com.neusoft.elderlycare.user.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.SysMenu;
import com.neusoft.elderlycare.service.impl.SysMenuServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/menus")
@RequiredArgsConstructor
@Tag(name = "菜单权限", description = "菜单权限 CRUD")
@PreAuthorize("hasRole('ADMIN')")
public class SysMenuController extends BaseCrudController<SysMenu> {
    private final SysMenuServiceImpl sysMenuService;

    @Override
    protected IService<SysMenu> service() {
        return sysMenuService;
    }
}
