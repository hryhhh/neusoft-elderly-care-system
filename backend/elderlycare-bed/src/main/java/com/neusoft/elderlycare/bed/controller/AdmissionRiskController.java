package com.neusoft.elderlycare.bed.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.AdmissionRisk;
import com.neusoft.elderlycare.service.impl.AdmissionRiskServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/admission-risks")
@RequiredArgsConstructor
@Tag(name = "入住风险评估", description = "入住风险评估 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class AdmissionRiskController extends BaseCrudController<AdmissionRisk> {
    private final AdmissionRiskServiceImpl admissionRiskService;

    @Override
    protected IService<AdmissionRisk> service() {
        return admissionRiskService;
    }
}
