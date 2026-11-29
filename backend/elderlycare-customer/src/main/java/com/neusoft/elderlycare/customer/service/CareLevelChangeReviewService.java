package com.neusoft.elderlycare.customer.service;

import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.entity.CareLevelChange;
import com.neusoft.elderlycare.entity.Customer;
import com.neusoft.elderlycare.service.impl.CareLevelChangeServiceImpl;
import com.neusoft.elderlycare.security.DataScopeContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * 照护等级变更审核闭环：申请 → 院长审核 → 写回 customer.care_level。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class CareLevelChangeReviewService {

    public static final String STATUS_PENDING = "待审核";
    public static final String STATUS_EFFECTIVE = "已生效";
    public static final String STATUS_REJECTED = "已驳回";

    private final CareLevelChangeServiceImpl careLevelChangeService;
    private final CustomerService customerService;

    @Transactional
    public CareLevelChange approve(Long changeId, Long reviewerId) {
        CareLevelChange change = careLevelChangeService.getById(changeId);
        if (change == null) {
            throw new BusinessException("变更申请不存在");
        }
        if (!STATUS_PENDING.equals(change.getStatus())) {
            throw new BusinessException("仅待审核申请可审批");
        }
        Customer customer = customerService.getById(change.getElderId());
        if (customer == null) {
            throw new BusinessException("老人档案不存在");
        }

        change.setStatus(STATUS_EFFECTIVE);
        change.setReviewBy(reviewerId);
        change.setReviewAt(LocalDateTime.now());
        careLevelChangeService.updateById(change);

        customer.setCareLevel(change.getToLevel());
        customerService.updateById(customer);
        log.info("[CareLevelChange] 等级变更生效: elderId={}, {} -> {}, changeId={}",
                change.getElderId(), change.getFromLevel(), change.getToLevel(), changeId);
        return change;
    }

    @Transactional
    public CareLevelChange reject(Long changeId, Long reviewerId, String remark) {
        CareLevelChange change = careLevelChangeService.getById(changeId);
        if (change == null) {
            throw new BusinessException("变更申请不存在");
        }
        if (!STATUS_PENDING.equals(change.getStatus())) {
            throw new BusinessException("仅待审核申请可驳回");
        }
        change.setStatus(STATUS_REJECTED);
        change.setReviewBy(reviewerId);
        change.setReviewAt(LocalDateTime.now());
        change.setRemark(remark);
        careLevelChangeService.updateById(change);
        return change;
    }

    public Long currentOperator() {
        DataScopeContext.Scope scope = DataScopeContext.current();
        return scope == null ? null : scope.userId();
    }
}