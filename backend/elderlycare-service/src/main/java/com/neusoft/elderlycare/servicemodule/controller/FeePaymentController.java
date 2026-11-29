package com.neusoft.elderlycare.servicemodule.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.FeePayment;
import com.neusoft.elderlycare.service.impl.FeePaymentServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/fee-payments")
@RequiredArgsConstructor
@Tag(name = "缴费记录", description = "缴费记录 CRUD 与幂等入账")
@PreAuthorize("hasAnyRole('ADMIN','SUPERVISOR','FINANCE')")
public class FeePaymentController extends BaseCrudController<FeePayment> {
    private final FeePaymentServiceImpl feePaymentService;

    @Override
    protected IService<FeePayment> service() {
        return feePaymentService;
    }

    @Operation(summary = "缴费入账", description = "以 txn_no 幂等入账并回写账单金额")
    @PostMapping("/pay")
    public ApiResponse<FeePayment> pay(@RequestBody FeePayment payment) {
        return ApiResponse.success(feePaymentService.pay(payment));
    }
}