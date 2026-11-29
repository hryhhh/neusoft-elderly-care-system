package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.entity.FeeBill;
import com.neusoft.elderlycare.entity.FeeReduction;
import com.neusoft.elderlycare.mapper.FeeReductionMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
@Slf4j
public class FeeReductionServiceImpl extends ServiceImpl<FeeReductionMapper, FeeReduction> {

    public static final String STATUS_PENDING = "待审批";
    public static final String STATUS_APPROVED = "已批准";
    public static final String STATUS_REJECTED = "已驳回";

    private final FeeReductionMapper feeReductionMapper;
    private final FeeBillServiceImpl feeBillService;

    @Transactional
    public FeeReduction submit(FeeReduction reduction) {
        FeeBill bill = feeBillService.getById(reduction.getBillId());
        if (bill == null) {
            throw new BusinessException("账单不存在");
        }
        reduction.setStatus(STATUS_PENDING);
        reduction.setBeforeAmount(bill.getTotalAmount());
        feeReductionMapper.insert(reduction);
        return reduction;
    }

    /**
     * 院长审批通过：写回账单应收金额，留痕变更前后金额。
     */
    @Transactional
    public FeeReduction approve(Long reductionId, Long reviewerId) {
        FeeReduction reduction = getById(reductionId);
        if (reduction == null) {
            throw new BusinessException("减免申请不存在");
        }
        if (!STATUS_PENDING.equals(reduction.getStatus())) {
            throw new BusinessException("仅待审批申请可批准");
        }
        FeeBill bill = feeBillService.getById(reduction.getBillId());
        if (bill == null) {
            throw new BusinessException("账单不存在");
        }
        BigDecimal reduced = reduction.getAmount() == null ? BigDecimal.ZERO : reduction.getAmount();
        BigDecimal after = (bill.getTotalAmount() == null ? BigDecimal.ZERO : bill.getTotalAmount())
                .subtract(reduced).max(BigDecimal.ZERO);

        reduction.setStatus(STATUS_APPROVED);
        reduction.setReviewBy(reviewerId);
        reduction.setReviewAt(LocalDateTime.now());
        reduction.setBeforeAmount(bill.getTotalAmount());
        reduction.setAfterAmount(after);
        updateById(reduction);

        bill.setTotalAmount(after);
        bill.setUnpaidAmount(after.subtract(bill.getPaidAmount() == null ? BigDecimal.ZERO : bill.getPaidAmount())
                .max(BigDecimal.ZERO));
        feeBillService.updateById(bill);
        log.info("[FeeReduction] 减免批准: reductionId={}, billId={}, before={}, after={}",
                reductionId, reduction.getBillId(), reduction.getBeforeAmount(), after);
        return reduction;
    }

    @Transactional
    public FeeReduction reject(Long reductionId, Long reviewerId) {
        FeeReduction reduction = getById(reductionId);
        if (reduction == null) {
            throw new BusinessException("减免申请不存在");
        }
        if (!STATUS_PENDING.equals(reduction.getStatus())) {
            throw new BusinessException("仅待审批申请可驳回");
        }
        reduction.setStatus(STATUS_REJECTED);
        reduction.setReviewBy(reviewerId);
        reduction.setReviewAt(LocalDateTime.now());
        updateById(reduction);
        return reduction;
    }
}