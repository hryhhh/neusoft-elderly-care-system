package com.neusoft.elderlycare.ai.controller;

import com.neusoft.elderlycare.ai.insight.AdmissionRiskAiService;
import com.neusoft.elderlycare.ai.insight.AiAccessGuard;
import com.neusoft.elderlycare.ai.insight.CareSummaryAiService;
import com.neusoft.elderlycare.ai.insight.FamilyCommSummaryService;
import com.neusoft.elderlycare.ai.insight.NursingQualityCheckService;
import com.neusoft.elderlycare.ai.insight.OpsQueryService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.entity.AdmissionRisk;
import com.neusoft.elderlycare.entity.CareSummary;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 五项 AI 业务能力专用入口（default.md §AI 能力 A-01~A-05）。
 * 全部走 ai_result_log 审计留痕，输出需人工确认后生效。
 * P0-1：登录后方可访问（SecurityConfig）；按老人的查询另经 AiAccessGuard 数据范围校验。
 */
@RestController
@RequestMapping("/ai")
@RequiredArgsConstructor
@Tag(name = "AI 业务能力", description = "运营问答 A-01 / 记录质检 A-02 / 入住风险 A-03 / 关怀摘要 A-04 / 沟通摘要 A-05")
public class AiInsightController {

    private final OpsQueryService opsQueryService;
    private final NursingQualityCheckService nursingQualityCheckService;
    private final AdmissionRiskAiService admissionRiskAiService;
    private final CareSummaryAiService careSummaryAiService;
    private final FamilyCommSummaryService familyCommSummaryService;
    private final AiAccessGuard accessGuard;

    @Operation(summary = "养老运营问答 A-01", description = "自然语言查询运营指标，回显条件与口径（按数据范围过滤）")
    @PostMapping("/ops/query")
    public ApiResponse<Map<String, Object>> opsQuery(
            @Parameter(description = "问题", required = true) @RequestParam String question) {
        return ApiResponse.success(opsQueryService.query(question));
    }

    @Operation(summary = "护理记录质检 A-02", description = "扫描缺项/过简/雷同问题并归纳点评")
    @PostMapping("/nursing-quality/check")
    public ApiResponse<Map<String, Object>> nursingQualityCheck(
            @Parameter(description = "老人ID（可选）") @RequestParam(required = false) Long elderId,
            @Parameter(description = "回溯天数") @RequestParam(defaultValue = "7") int days) {
        if (elderId != null) {
            accessGuard.checkElderAccessible("A-02", elderId);
        }
        return ApiResponse.success(nursingQualityCheckService.check(elderId, days));
    }

    @Operation(summary = "入住风险 AI 评估 A-03", description = "生成风险评估（待人工确认），写入 admission_risk")
    @PostMapping("/admission-risk/generate")
    public ApiResponse<AdmissionRisk> admissionRiskGenerate(
            @Parameter(description = "老人ID", required = true) @RequestParam Long elderId) {
        accessGuard.checkElderAccessible("A-03", elderId);
        return ApiResponse.success(admissionRiskAiService.generate(elderId));
    }

    @Operation(summary = "入住风险人工确认 A-03", description = "护理主管/医生确认后生效并回写审计（关键操作留痕）")
    @PostMapping("/admission-risk/{riskId}/confirm")
    public ApiResponse<AdmissionRisk> admissionRiskConfirm(
            @Parameter(description = "风险记录ID", required = true) @PathVariable Long riskId) {
        return ApiResponse.success(admissionRiskAiService.confirm(riskId));
    }

    @Operation(summary = "关怀摘要生成 A-04", description = "按月生成关怀摘要与活动建议（待社工资确认）")
    @PostMapping("/care-summary/generate")
    public ApiResponse<CareSummary> careSummaryGenerate(
            @Parameter(description = "老人ID", required = true) @RequestParam Long elderId,
            @Parameter(description = "周期 yyyy-MM（默认当月）") @RequestParam(required = false) String period) {
        accessGuard.checkElderAccessible("A-04", elderId);
        return ApiResponse.success(careSummaryAiService.generate(elderId, period));
    }

    @Operation(summary = "家属沟通摘要 A-05", description = "近30天沟通要点卡 + 沟通记录草稿（家属仅限授权老人）")
    @PostMapping("/family-comm/summary")
    public ApiResponse<Map<String, Object>> familyCommSummary(
            @Parameter(description = "老人ID", required = true) @RequestParam Long elderId) {
        accessGuard.checkElderAccessible("A-05", elderId);
        return ApiResponse.success(familyCommSummaryService.summarize(elderId));
    }
}
