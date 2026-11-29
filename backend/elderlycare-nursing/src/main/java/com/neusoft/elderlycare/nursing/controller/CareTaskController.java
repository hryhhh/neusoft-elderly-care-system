package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.CareTask;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.CareTaskServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.Map;

@RestController
@RequestMapping("/care-tasks")
@RequiredArgsConstructor
@Tag(name = "护理任务", description = "每日任务生成/当班派发/执行流转（F3-02）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE')")
public class CareTaskController extends BaseCrudController<CareTask> {
    private final CareTaskServiceImpl careTaskService;

    @Override
    protected IService<CareTask> service() {
        return careTaskService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<CareTask>> page(PageQuery query) {
        return ApiResponse.success(careTaskService.pageWithNames(query));
    }

    @Operation(summary = "生成当日任务", description = "按执行中计划的项目频次生成任务并按排班派发（幂等）")
    @PostMapping("/generate")
    public ApiResponse<Map<String, Object>> generate(
            @Parameter(description = "生成日期（默认今天）") @RequestParam(required = false)
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        int created = careTaskService.generateDailyTasks(date == null ? LocalDate.now() : date);
        return ApiResponse.success(Map.of("created", created));
    }

    @Operation(summary = "手工派发/改派", description = "指定执行人，PENDING → ASSIGNED")
    @PostMapping("/{id}/assign")
    public ApiResponse<CareTask> assign(
            @Parameter(description = "任务ID", required = true) @PathVariable Long id,
            @Parameter(description = "执行人 staff.id", required = true) @RequestParam Long staffId) {
        return ApiResponse.success(careTaskService.assign(id, staffId));
    }

    @Operation(summary = "开始执行", description = "ASSIGNED/PENDING → IN_PROGRESS")
    @PostMapping("/{id}/start")
    public ApiResponse<CareTask> start(
            @Parameter(description = "任务ID", required = true) @PathVariable Long id) {
        return ApiResponse.success(careTaskService.transition(id, "IN_PROGRESS", null));
    }

    @Operation(summary = "完成任务", description = "可回填护理记录ID")
    @PostMapping("/{id}/complete")
    public ApiResponse<CareTask> complete(
            @Parameter(description = "任务ID", required = true) @PathVariable Long id,
            @Parameter(description = "护理记录ID") @RequestParam(required = false) Long nursingRecordId) {
        return ApiResponse.success(careTaskService.transition(id, "COMPLETED", nursingRecordId));
    }

    @Operation(summary = "标记异常", description = "执行异常 → ABNORMAL（质检/整改入口）")
    @PostMapping("/{id}/abnormal")
    public ApiResponse<CareTask> abnormal(
            @Parameter(description = "任务ID", required = true) @PathVariable Long id) {
        return ApiResponse.success(careTaskService.transition(id, "ABNORMAL", null));
    }

    @Operation(summary = "取消任务", description = "计划变更等场景取消")
    @PostMapping("/{id}/cancel")
    public ApiResponse<CareTask> cancel(
            @Parameter(description = "任务ID", required = true) @PathVariable Long id) {
        DataScopeContext.Scope scope = DataScopeContext.current();
        return ApiResponse.success(careTaskService.transition(id, "CANCELLED", null));
    }

    // ===== 显式覆写继承的 CRUD 端点：Spring Security 仅在方法声明类上查找 @PreAuthorize，
    //    不覆写时类级注解对继承方法不生效（见 default.md 权限矩阵对齐） =====
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/export")
    public void export(com.neusoft.elderlycare.common.PageQuery query, jakarta.servlet.http.HttpServletResponse response,
            jakarta.servlet.http.HttpServletRequest request) throws Exception {
        super.export(query, response, request);
    }
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/<built-in function id>")
    public com.neusoft.elderlycare.common.ApiResponse<CareTask> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody CareTask body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.PutMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody CareTask body) {
        return super.update(id, body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
