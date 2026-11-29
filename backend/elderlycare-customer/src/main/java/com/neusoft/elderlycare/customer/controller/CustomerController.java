package com.neusoft.elderlycare.customer.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.IService;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.AuditLog;
import com.neusoft.elderlycare.entity.Customer;
import com.neusoft.elderlycare.customer.service.CustomerService;
import com.neusoft.elderlycare.security.DashboardAccess;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.AuditLogServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.annotation.GetMapping;

@RestController
@RequestMapping("/customers")
@RequiredArgsConstructor
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','SOCIAL_WORKER','USER','FINANCE')")
@Tag(name = "客户管理", description = "入住客户信息管理")
public class CustomerController extends BaseCrudController<Customer> {
    private final CustomerService customerService;
    private final AuditLogServiceImpl auditLogService;

    @Override
    protected IService<Customer> service() {
        return customerService;
    }

    @Override
    protected QueryWrapper<Customer> wrapper(PageQuery query) {
        QueryWrapper<Customer> w = new QueryWrapper<>();
        if (StringUtils.hasText(query.getKeyword())) {
            w.and(wrapper -> wrapper.like("name", query.getKeyword())
                    .or()
                    .like("customer_no", query.getKeyword())
                    .or()
                    .like("phone", query.getKeyword()));
        }
        return w.orderByDesc("id");
    }

    @Operation(summary = "统计客户数量", description = "根据入住状态统计客户数量")
    @PreAuthorize(DashboardAccess.RULE)
    @GetMapping("/count")
    public ApiResponse<Long> count(@RequestParam(required = false) Integer checkedIn) {
        if (checkedIn != null) {
            return ApiResponse.success(customerService.count(
                    new LambdaQueryWrapper<Customer>().eq(Customer::getCheckedIn, checkedIn)));
        }
        return ApiResponse.success(customerService.count());
    }

    @Override
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
    public ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody Customer body) {
        return super.create(body);
    }

    @Override
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
    public ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody Customer body) {
        return super.update(id, body);
    }

    @Override
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
    public ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }

    @Operation(summary = "查询在住客户ID列表", description = "供定时任务/费用模块批量处理使用")
    @GetMapping("/ids")
    public ApiResponse<java.util.List<Long>> ids(@RequestParam(required = false) Integer checkedIn) {
        LambdaQueryWrapper<Customer> w = new LambdaQueryWrapper<>();
        if (checkedIn != null) {
            w.eq(Customer::getCheckedIn, checkedIn);
        }
        return ApiResponse.success(customerService.list(w).stream().map(Customer::getId).toList());
    }

    // ===================== 档案归档调阅（F1-05） =====================

    @Operation(summary = "归档档案检索", description = "按权限分页调阅退住/转介历史档案（管理端）")
    @GetMapping("/archive")
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','SOCIAL_WORKER','FINANCE')")
    public ApiResponse<com.baomidou.mybatisplus.core.metadata.IPage<Customer>> archive(PageQuery query) {
        LambdaQueryWrapper<Customer> w = new LambdaQueryWrapper<>();
        w.in(Customer::getStatus, "退住", "转介");
        if (StringUtils.hasText(query.getKeyword())) {
            w.and(wrapper -> wrapper.like(Customer::getName, query.getKeyword())
                    .or().like(Customer::getCustomerNo, query.getKeyword())
                    .or().like(Customer::getPhone, query.getKeyword()));
        }
        w.orderByDesc(Customer::getUpdateTime);
        return ApiResponse.success(customerService.page(
                new com.baomidou.mybatisplus.extension.plugins.pagination.Page<>(query.getCurrent(), query.getSize()), w));
    }

    @Operation(summary = "归档档案调阅", description = "查看归档档案详情并写入调阅审计留痕")
    @GetMapping("/archive/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR','SOCIAL_WORKER','FINANCE')")
    public ApiResponse<Customer> archiveDetail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        Customer customer = customerService.getById(id);
        if (customer == null) {
            return new ApiResponse<>(404, "档案不存在", null);
        }
        try {
            DataScopeContext.Scope scope = DataScopeContext.current();
            AuditLog log = new AuditLog();
            log.setModule("老人档案");
            log.setAction("归档调阅");
            log.setBizType("customer");
            log.setBizId(id);
            log.setOperatorId(scope == null ? null : scope.userId());
            log.setDetail("调阅归档档案: " + customer.getName());
            auditLogService.save(log);
        } catch (Exception ignored) {
            // 审计失败不阻断调阅
        }
        return ApiResponse.success(customer);
    }

    // ===== 显式覆写继承的 CRUD 端点：Spring Security 仅在方法声明类上查找 @PreAuthorize，
    //    不覆写时类级注解对继承方法不生效（见 default.md 权限矩阵对齐） =====
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/page")
    public com.neusoft.elderlycare.common.ApiResponse<com.baomidou.mybatisplus.core.metadata.IPage<Customer>> page(com.neusoft.elderlycare.common.PageQuery query) {
        return super.page(query);
    }
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/export")
    public void export(com.neusoft.elderlycare.common.PageQuery query, jakarta.servlet.http.HttpServletResponse response,
            jakarta.servlet.http.HttpServletRequest request) throws Exception {
        super.export(query, response, request);
    }
    @Override
    @org.springframework.web.bind.annotation.GetMapping("/<built-in function id>")
    public com.neusoft.elderlycare.common.ApiResponse<Customer> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
}