    package com.neusoft.elderlycare.bed.controller;

    import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
    import com.baomidou.mybatisplus.core.metadata.IPage;
    import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
    import com.baomidou.mybatisplus.extension.service.IService;
    import com.neusoft.elderlycare.common.ApiResponse;
    import com.neusoft.elderlycare.common.PageQuery;
    import com.neusoft.elderlycare.controller.BaseCrudController;
    import com.neusoft.elderlycare.entity.AuditLog;
    import com.neusoft.elderlycare.entity.Bed;
    import com.neusoft.elderlycare.bed.service.BedService;
    import com.neusoft.elderlycare.security.DataScopeContext;
    import com.neusoft.elderlycare.security.DashboardAccess;
    import com.neusoft.elderlycare.service.impl.AuditLogServiceImpl;
    import io.swagger.v3.oas.annotations.Operation;
    import io.swagger.v3.oas.annotations.Parameter;
    import io.swagger.v3.oas.annotations.tags.Tag;
    import lombok.RequiredArgsConstructor;
    import org.springframework.security.access.prepost.PreAuthorize;
    import org.springframework.util.StringUtils;
    import org.springframework.web.bind.annotation.*;

    import java.util.Map;

    @RestController
    @RequestMapping("/beds")
    @RequiredArgsConstructor
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
    @Tag(name = "床位管理", description = "床位查询、分配、释放（状态由入住/退住/调床流程写入）")
    public class BedController extends BaseCrudController<Bed> {
        private final BedService bedService;
        private final AuditLogServiceImpl auditLogService;

        @Override
        protected IService<Bed> service() {
            return bedService;
        }

        @Override
        protected QueryWrapper<Bed> wrapper(PageQuery query) {
            QueryWrapper<Bed> wrapper = new QueryWrapper<>();
            if (StringUtils.hasText(query.getKeyword())) {
                wrapper.like("room_no", query.getKeyword()).or().like("bed_no", query.getKeyword()).or().like("status", query.getKeyword());
            }
            return wrapper.orderByDesc("id");
        }
        @Override
        @Operation(summary = "分页查询床位", description = "分页查询床位列表，含客户信息")
        @GetMapping("/page")
        public ApiResponse<IPage<Bed>> page(PageQuery query) {
            return ApiResponse.success(bedService.pageWithCustomer(query));
        }

        /**
         * P0-3 关键业务规则(2)：「不允许直接修改床位状态掩盖占用关系」。
         * 床位状态仅由 CheckIn/CheckOut/调床(BedChangeRecord) 服务写入；
         * 迁移对账脚本按事实源纠正，不走本接口。
         */
        @Override
        @Operation(summary = "修改(已封禁)", description = "床位状态不允许直接修改,请走入住/退住/调床流程")
        @PutMapping("/{id}")
        public ApiResponse<Boolean> update(@PathVariable Long id, @RequestBody Bed body) {
            try {
                DataScopeContext.Scope scope = DataScopeContext.current();
                AuditLog log = new AuditLog();
                log.setModule("床位管理");
                log.setAction("直改拦截");
                log.setBizType("bed");
                log.setBizId(id);
                log.setOperatorId(scope == null ? null : scope.userId());
                log.setDetail("试图 PUT /beds/" + id + " 直接修改床位状态(目标:" + body.getStatus() + "),已按规则(2)拦截");
                auditLogService.save(log);
            } catch (Exception ignored) {
                // 审计失败不改变拦截结果
            }
            return new ApiResponse<>(403, "床位状态不允许直接修改:请走入住办理、退住或调床流程(P0-3 审批封禁)", false);
        }

        @Operation(summary = "分配床位", description = "将床位分配给指定客户")
        @PostMapping("/{id}/assign/{customerId}")
        public ApiResponse<Void> assign(@Parameter(description = "床位ID", required = true, example = "1") @PathVariable Long id, @Parameter(description = "客户ID", required = true, example = "1") @PathVariable Long customerId) {
            bedService.assign(id, customerId);
            return ApiResponse.success();
        }

        @Operation(summary = "释放床位", description = "释放指定床位")
        @PostMapping("/{id}/release")
        public ApiResponse<Void> release(@Parameter(description = "床位ID", required = true, example = "1") @PathVariable Long id) {
            bedService.release(id);
            return ApiResponse.success();
        }

        @Operation(summary = "床位状态统计", description = "统计各状态床位数量")
        @PreAuthorize(DashboardAccess.RULE)
        @GetMapping("/stats")
        public ApiResponse<Map<String, Long>> stats() {
            return ApiResponse.success(bedService.statusStats());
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
    public com.neusoft.elderlycare.common.ApiResponse<Bed> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody Bed body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
