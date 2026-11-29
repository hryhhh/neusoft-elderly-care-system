package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.annotation.Audit;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.Incident;
import com.neusoft.elderlycare.security.DashboardAccess;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.IncidentServiceImpl;
import com.neusoft.elderlycare.service.impl.NotificationServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/incidents")
@RequiredArgsConstructor
@Slf4j
@Tag(name = "异常事件", description = "异常事件上报、处置与结案（F7-03），按等级通知主管/院长（P0-5）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','NURSE')")
public class IncidentController extends BaseCrudController<Incident> {
    private final IncidentServiceImpl incidentService;
    private final NotificationServiceImpl notificationService;

    @Override
    protected IService<Incident> service() {
        return incidentService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<Incident>> page(PageQuery query) {
        return ApiResponse.success(incidentService.pageWithElder(query));
    }

    /** F7-03（P0-5）：事件上报即按等级通知护理主管/院长 */
    @Override
    @Operation(summary = "上报异常事件", description = "新增事件;等级≥较重时自动通知护理主管,严重/重大追加通知院长")
    @PostMapping
    public ApiResponse<Boolean> create(@RequestBody Incident body) {
        ApiResponse<Boolean> result = super.create(body);
        if (Boolean.TRUE.equals(result.getData()) && body.getId() != null) {
            notifyByLevel(body.getId());
        }
        return result;
    }

    /** F7-03（P0-5）：等级上调时重新按等级通知 */
    @Override
    @Operation(summary = "修改事件", description = "等级变更(上调)时自动按新等级通知")
    @PutMapping("/{id}")
    public ApiResponse<Boolean> update(@PathVariable Long id, @RequestBody Incident body) {
        Incident before = incidentService.getById(id);
        ApiResponse<Boolean> result = super.update(id, body);
        if (Boolean.TRUE.equals(result.getData()) && before != null
                && body.getLevel() != null && !body.getLevel().equals(before.getLevel())) {
            notifyByLevel(id);
        }
        return result;
    }

    private void notifyByLevel(Long incidentId) {
        try {
            Incident incident = incidentService.getById(incidentId);
            if (incident != null) {
                notificationService.notifyIncident(incident);
            }
        } catch (Exception e) {
            log.warn("[P0-5] 事件通知发送失败(不影响事件保存): incidentId={}, error={}", incidentId, e.getMessage());
        }
    }

    @Operation(summary = "开始处置", description = "待处置 → 处置中，记录处置措施（关键操作留痕）")
    @PostMapping("/{id}/handle")
    @Audit(module = "质量管理", action = "事件处置", bizType = "incident")
    public ApiResponse<Incident> handle(
            @Parameter(description = "事件ID", required = true) @PathVariable Long id,
            @Parameter(description = "处置措施") @RequestParam(required = false) String handleResult) {
        Incident incident = incidentService.getById(id);
        if (incident == null) {
            throw new BusinessException("异常事件不存在");
        }
        if ("已结案".equals(incident.getStatus())) {
            throw new BusinessException("已结案事件不可再处置");
        }
        incident.setStatus("处置中");
        if (handleResult != null && !handleResult.isBlank()) {
            incident.setHandleResult(handleResult);
        }
        DataScopeContext.Scope scope = DataScopeContext.current();
        if (scope != null && incident.getHandlerId() == null) {
            incident.setHandlerId(scope.userId());
        }
        return ApiResponse.success(incidentService.updateById(incident) ? incident : null);
    }

    @Operation(summary = "结案", description = "处置中/待处置 → 已结案，可标记家属已通知（关键操作留痕）")
    @PostMapping("/{id}/close")
    @Audit(module = "质量管理", action = "事件结案", bizType = "incident")
    public ApiResponse<Incident> close(
            @Parameter(description = "事件ID", required = true) @PathVariable Long id,
            @Parameter(description = "处置措施与转归") @RequestParam(required = false) String handleResult,
            @Parameter(description = "是否已通知家属") @RequestParam(defaultValue = "false") boolean notified) {
        Incident incident = incidentService.getById(id);
        if (incident == null) {
            throw new BusinessException("异常事件不存在");
        }
        if (handleResult == null || handleResult.isBlank()) {
            throw new BusinessException("结案必须填写处置措施与转归");
        }
        incident.setHandleResult(handleResult);
        incident.setStatus("已结案");
        incident.setNotifyFlag(notified ? 1 : 0);
        return ApiResponse.success(incidentService.updateById(incident) ? incident : null);
    }

    @Operation(summary = "开放事件数", description = "待处置+处置中的事件总数（仪表盘 F7-04 口径）")
    @PreAuthorize(DashboardAccess.RULE)
    @GetMapping("/open-count")
    public ApiResponse<Long> openCount() {
        return ApiResponse.success(incidentService.lambdaQuery()
                .in(Incident::getStatus, "待处置", "处置中").count());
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
    public com.neusoft.elderlycare.common.ApiResponse<Incident> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
