package com.neusoft.elderlycare.nursing.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.NursingLevel;
import com.neusoft.elderlycare.nursing.service.NursingLevelService;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/nursing-levels")
@RequiredArgsConstructor
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE')")
@Tag(name = "护理级别", description = "护理级别与收费标准")
public class NursingLevelController extends BaseCrudController<NursingLevel> {
    private final NursingLevelService levelService;

    @Override
    protected IService<NursingLevel> service() {
        return levelService;
    }

    @Override
    protected QueryWrapper<NursingLevel> wrapper(PageQuery query) {
        QueryWrapper<NursingLevel> w = new QueryWrapper<>();
        if (StringUtils.hasText(query.getKeyword())) {
            w.like("level_name", query.getKeyword());
        }
        return w.orderByDesc("id");
    }

    @Override
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody NursingLevel body) {
        return super.create(body);
    }

    @Override
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
                                                                       @org.springframework.web.bind.annotation.RequestBody NursingLevel body) {
        return super.update(id, body);
    }

    @Override
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }

    // ===== 显式覆写继承的 CRUD 端点：Spring Security 仅在方法声明类上查找 @PreAuthorize，
    //    不覆写时类级注解对继承方法不生效（见 default.md 权限矩阵对齐） =====
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/page")
    public com.neusoft.elderlycare.common.ApiResponse<com.baomidou.mybatisplus.core.metadata.IPage<NursingLevel>> page(com.neusoft.elderlycare.common.PageQuery query) {
        return super.page(query);
    }
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/export")
    public void export(com.neusoft.elderlycare.common.PageQuery query, jakarta.servlet.http.HttpServletResponse response,
            jakarta.servlet.http.HttpServletRequest request) throws Exception {
        super.export(query, response, request);
    }
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/<built-in function id>")
    public com.neusoft.elderlycare.common.ApiResponse<NursingLevel> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
}
