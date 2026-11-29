package com.neusoft.elderlycare.servicemodule.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FeeReminder;
import com.neusoft.elderlycare.service.impl.FeeReminderServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.Map;

@RestController
@RequestMapping("/fee-reminders")
@RequiredArgsConstructor
@Tag(name = "欠费催缴", description = "账龄名单生成与催缴推送（F6-04）")
@PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','FINANCE')")
public class FeeReminderController extends BaseCrudController<FeeReminder> {
    private final FeeReminderServiceImpl feeReminderService;

    @Override
    protected IService<FeeReminder> service() {
        return feeReminderService;
    }

    @Override
    @GetMapping("/page")
    public ApiResponse<IPage<FeeReminder>> page(PageQuery query) {
        return ApiResponse.success(feeReminderService.pageWithBill(query));
    }

    @Operation(summary = "生成催缴名单", description = "扫描未结清账单按账龄幂等生成提醒（可定时触发）")
    @PostMapping("/generate")
    public ApiResponse<Map<String, Object>> generate() {
        int created = feeReminderService.generateReminders();
        return ApiResponse.success(Map.of("created", created));
    }

    @Operation(summary = "推送催缴", description = "待确认 → 已推送并记录推送时间")
    @PostMapping("/{id}/push")
    public ApiResponse<FeeReminder> push(
            @Parameter(description = "提醒ID", required = true) @PathVariable Long id) {
        FeeReminder reminder = feeReminderService.getById(id);
        if (reminder == null) {
            throw new BusinessException("提醒记录不存在");
        }
        if (!"待确认".equals(reminder.getStatus())) {
            throw new BusinessException("仅待确认提醒可推送");
        }
        reminder.setStatus("已推送");
        reminder.setPushTime(LocalDateTime.now());
        return ApiResponse.success(feeReminderService.updateById(reminder) ? reminder : null);
    }

    @Operation(summary = "忽略催缴", description = "待确认 → 已忽略")
    @PostMapping("/{id}/ignore")
    public ApiResponse<FeeReminder> ignore(
            @Parameter(description = "提醒ID", required = true) @PathVariable Long id) {
        FeeReminder reminder = feeReminderService.getById(id);
        if (reminder == null) {
            throw new BusinessException("提醒记录不存在");
        }
        reminder.setStatus("已忽略");
        return ApiResponse.success(feeReminderService.updateById(reminder) ? reminder : null);
    }
}
