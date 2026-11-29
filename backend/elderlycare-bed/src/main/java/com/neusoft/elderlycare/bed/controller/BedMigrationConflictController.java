package com.neusoft.elderlycare.bed.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.BedMigrationConflict;
import com.neusoft.elderlycare.service.impl.BedMigrationConflictServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/bed-migration-conflicts")
@RequiredArgsConstructor
@Tag(name = "床位迁移冲突", description = "床位迁移冲突 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
public class BedMigrationConflictController extends BaseCrudController<BedMigrationConflict> {
    private final BedMigrationConflictServiceImpl bedMigrationConflictService;

    @Override
    protected IService<BedMigrationConflict> service() {
        return bedMigrationConflictService;
    }
}
