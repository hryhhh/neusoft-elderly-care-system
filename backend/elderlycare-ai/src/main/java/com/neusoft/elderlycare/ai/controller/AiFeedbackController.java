package com.neusoft.elderlycare.ai.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.AiFeedback;
import com.neusoft.elderlycare.service.impl.AiFeedbackServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/ai-feedbacks")
@RequiredArgsConstructor
@Tag(name = "AI 反馈", description = "AI 反馈 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class AiFeedbackController extends BaseCrudController<AiFeedback> {
    private final AiFeedbackServiceImpl aiFeedbackService;

    @Override
    protected IService<AiFeedback> service() {
        return aiFeedbackService;
    }
}
