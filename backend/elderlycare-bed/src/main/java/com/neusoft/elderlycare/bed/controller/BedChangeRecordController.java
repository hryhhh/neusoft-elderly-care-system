package com.neusoft.elderlycare.bed.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.BedChangeRecord;
import com.neusoft.elderlycare.service.impl.BedChangeRecordServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/bed-changes")
@RequiredArgsConstructor
@Tag(name = "床位变更记录", description = "床位变更记录 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class BedChangeRecordController extends BaseCrudController<BedChangeRecord> {
    private final BedChangeRecordServiceImpl bedChangeRecordService;

    @Override
    protected IService<BedChangeRecord> service() {
        return bedChangeRecordService;
    }
}
