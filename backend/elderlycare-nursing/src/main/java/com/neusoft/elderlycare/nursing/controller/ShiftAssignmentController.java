package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.ShiftAssignment;
import com.neusoft.elderlycare.service.impl.ShiftAssignmentServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/shift-assignments")
@RequiredArgsConstructor
@Tag(name = "排班", description = "天×班次×人 排班维护（F3-02 当班派发依据）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class ShiftAssignmentController extends BaseCrudController<ShiftAssignment> {
    private final ShiftAssignmentServiceImpl shiftAssignmentService;

    @Override
    protected IService<ShiftAssignment> service() {
        return shiftAssignmentService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<ShiftAssignment>> page(PageQuery query) {
        return ApiResponse.success(shiftAssignmentService.pageWithStaff(query));
    }

    @Operation(summary = "出勤签到", description = "已排班 → 已出勤")
    @PostMapping("/{id}/attend")
    public ApiResponse<ShiftAssignment> attend(
            @Parameter(description = "排班ID", required = true) @PathVariable Long id) {
        ShiftAssignment assignment = shiftAssignmentService.getById(id);
        if (assignment == null) {
            return new ApiResponse<>(404, "排班记录不存在", null);
        }
        assignment.setStatus("已出勤");
        return ApiResponse.success(shiftAssignmentService.updateById(assignment) ? assignment : null);
    }
}
