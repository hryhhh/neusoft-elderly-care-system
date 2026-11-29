package com.neusoft.elderlycare.nursing.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.neusoft.elderlycare.annotation.Audit;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.InspectionIssue;
import com.neusoft.elderlycare.security.DataScopeContext;
import com.neusoft.elderlycare.service.impl.InspectionIssueServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/inspection-issues")
@RequiredArgsConstructor
@Tag(name = "检查问题整改", description = "问题整改提交与复核闭环（F7-02）")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class InspectionIssueController extends BaseCrudController<InspectionIssue> {
    private final InspectionIssueServiceImpl inspectionIssueService;

    @Override
    protected IService<InspectionIssue> service() {
        return inspectionIssueService;
    }

    @Override
    protected QueryWrapper<InspectionIssue> wrapper(PageQuery query) {
        QueryWrapper<InspectionIssue> w = new QueryWrapper<>();
        if (StringUtils.hasText(query.getKeyword())) {
            w.and(q -> q.like("issue_desc", query.getKeyword())
                    .or().like("risk_level", query.getKeyword()));
        }
        return w.orderByAsc("deadline");
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<InspectionIssue>> page(PageQuery query) {
        return ApiResponse.success(inspectionIssueService.pageWithOwner(query));
    }

    @Operation(summary = "提交整改", description = "待整改/整改中 → 提交整改结果待复核")
    @PostMapping("/{id}/rectify")
    @Audit(module = "质量管理", action = "提交整改", bizType = "inspection_issue")
    public ApiResponse<InspectionIssue> rectify(
            @Parameter(description = "问题ID", required = true) @PathVariable Long id,
            @Parameter(description = "整改结果", required = true) @RequestParam String handleResult) {
        InspectionIssue issue = inspectionIssueService.getById(id);
        if (issue == null) {
            throw new BusinessException("问题记录不存在");
        }
        if ("已复核".equals(issue.getStatus()) || "已关闭".equals(issue.getStatus())) {
            throw new BusinessException("该问题已完成整改复核");
        }
        issue.setHandleResult(handleResult);
        issue.setStatus("整改中");
        return ApiResponse.success(inspectionIssueService.updateById(issue) ? issue : null);
    }

    @Operation(summary = "复核关闭", description = "整改中 → 已复核 → 已关闭（复核通过自动关闭）")
    @PostMapping("/{id}/review")
    @Audit(module = "质量管理", action = "复核关闭", bizType = "inspection_issue")
    public ApiResponse<InspectionIssue> review(
            @Parameter(description = "问题ID", required = true) @PathVariable Long id,
            @Parameter(description = "复核是否通过", required = true) @RequestParam boolean passed) {
        InspectionIssue issue = inspectionIssueService.getById(id);
        if (issue == null) {
            throw new BusinessException("问题记录不存在");
        }
        if (!"整改中".equals(issue.getStatus())) {
            throw new BusinessException("仅整改中的问题可复核");
        }
        DataScopeContext.Scope scope = DataScopeContext.current();
        issue.setReviewerId(scope == null ? null : scope.userId());
        issue.setReviewTime(LocalDateTime.now());
        issue.setStatus(passed ? "已关闭" : "整改中");
        if (!passed && !StringUtils.hasText(issue.getHandleResult())) {
            throw new BusinessException("复核不通过需保留整改结果供继续整改");
        }
        return ApiResponse.success(inspectionIssueService.updateById(issue) ? issue : null);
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
    public com.neusoft.elderlycare.common.ApiResponse<InspectionIssue> detail(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.detail(id);
    }
    @Override
    @org.springframework.web.bind.annotation.PostMapping
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> create(@org.springframework.web.bind.annotation.RequestBody InspectionIssue body) {
        return super.create(body);
    }
    @Override
    @org.springframework.web.bind.annotation.PutMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> update(@org.springframework.web.bind.annotation.PathVariable Long id,
            @org.springframework.web.bind.annotation.RequestBody InspectionIssue body) {
        return super.update(id, body);
    }
    @Override
    @org.springframework.web.bind.annotation.DeleteMapping("/{id}")
    public com.neusoft.elderlycare.common.ApiResponse<Boolean> delete(@org.springframework.web.bind.annotation.PathVariable Long id) {
        return super.delete(id);
    }
}
