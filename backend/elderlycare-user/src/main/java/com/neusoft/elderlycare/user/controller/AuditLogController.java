package com.neusoft.elderlycare.user.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.AuditLog;
import com.neusoft.elderlycare.service.impl.AuditLogServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/audit-logs")
@RequiredArgsConstructor
@Tag(name = "操作审计", description = "操作审计 CRUD")
@PreAuthorize("hasRole('ADMIN')")
public class AuditLogController extends BaseCrudController<AuditLog> {
    private final AuditLogServiceImpl auditLogService;

    @Override
    protected IService<AuditLog> service() {
        return auditLogService;
    }
}
