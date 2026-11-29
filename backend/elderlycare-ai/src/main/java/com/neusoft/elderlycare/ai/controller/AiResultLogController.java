package com.neusoft.elderlycare.ai.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.AiResultLog;
import com.neusoft.elderlycare.service.impl.AiResultLogServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/ai-logs")
@RequiredArgsConstructor
@Tag(name = "AI 结果审计", description = "AI 结果审计 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class AiResultLogController extends BaseCrudController<AiResultLog> {
    private final AiResultLogServiceImpl aiResultLogService;

    @Override
    protected IService<AiResultLog> service() {
        return aiResultLogService;
    }
}
