package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.entity.FeeBill;
import com.neusoft.elderlycare.entity.FeePayment;
import com.neusoft.elderlycare.mapper.FeePaymentMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
@Slf4j
public class FeePaymentServiceImpl extends ServiceImpl<FeePaymentMapper, FeePayment> {

    private final FeePaymentMapper feePaymentMapper;
    private final FeeBillServiceImpl feeBillService;

    /**
     * 缴费幂等入账：以 txn_no 唯一键防重复入账。
     * 入账成功后回写账单已缴/未缴金额，并推进账单状态机。
     */
    @Transactional
    public FeePayment pay(FeePayment payment) {
        if (payment.getTxnNo() == null || payment.getTxnNo().isBlank()) {
            throw new BusinessException("交易流水号不能为空");
        }
        FeePayment existing = getOne(new LambdaQueryWrapper<FeePayment>()
                .eq(FeePayment::getTxnNo, payment.getTxnNo()), false);
        if (existing != null) {
            log.info("[FeePayment] 交易已入账，幂等跳过: txnNo={}, paymentId={}",
                    payment.getTxnNo(), existing.getId());
            return existing;
        }

        FeeBill bill = feeBillService.getById(payment.getBillId());
        if (bill == null) {
            throw new BusinessException("账单不存在");
        }
        if (FeeBillServiceImpl.STATUS_CLOSED.equals(bill.getStatus())) {
            throw new BusinessException("账单已关闭，不可缴费");
        }

        if (payment.getPayTime() == null) {
            payment.setPayTime(LocalDateTime.now());
        }
        payment.setOperatorId(currentOperator(payment.getOperatorId()));
        feePaymentMapper.insert(payment);

        BigDecimal paid = bill.getPaidAmount() == null ? BigDecimal.ZERO : bill.getPaidAmount();
        BigDecimal newPaid = paid.add(payment.getAmount() == null ? BigDecimal.ZERO : payment.getAmount());
        BigDecimal unpaid = bill.getTotalAmount() == null ? BigDecimal.ZERO : bill.getTotalAmount();
        unpaid = unpaid.subtract(newPaid).max(BigDecimal.ZERO);
        bill.setPaidAmount(newPaid);
        bill.setUnpaidAmount(unpaid);
        if (unpaid.compareTo(BigDecimal.ZERO) <= 0) {
            bill.setStatus(FeeBillServiceImpl.STATUS_PAID);
        } else if (newPaid.compareTo(BigDecimal.ZERO) > 0) {
            bill.setStatus(FeeBillServiceImpl.STATUS_PARTIAL);
        }
        feeBillService.updateById(bill);
        log.info("[FeePayment] 缴费入账成功: txnNo={}, billId={}, amount={}",
                payment.getTxnNo(), payment.getBillId(), payment.getAmount());
        return payment;
    }

    private Long currentOperator(Long operatorId) {
        if (operatorId != null) {
            return operatorId;
        }
        com.neusoft.elderlycare.security.DataScopeContext.Scope scope = com.neusoft.elderlycare.security.DataScopeContext
                .current();
        return scope == null ? null : scope.userId();
    }
}