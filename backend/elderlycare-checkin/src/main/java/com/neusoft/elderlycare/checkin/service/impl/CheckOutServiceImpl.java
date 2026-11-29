package com.neusoft.elderlycare.checkin.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;

import java.io.Serializable;
import java.util.Map;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.CheckIn;
import com.neusoft.elderlycare.entity.CheckOut;
import com.neusoft.elderlycare.entity.Customer;
import com.neusoft.elderlycare.feign.CustomerFeignClient;
import com.neusoft.elderlycare.feign.FeeFeignClient;
import com.neusoft.elderlycare.checkin.mapper.CheckOutMapper;
import com.neusoft.elderlycare.checkin.service.CheckInService;
import com.neusoft.elderlycare.checkin.service.CheckOutService;
import com.neusoft.elderlycare.service.StateSyncService;
import com.neusoft.elderlycare.util.NumberGenerator;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Slf4j
public class CheckOutServiceImpl extends ServiceImpl<CheckOutMapper, CheckOut> implements CheckOutService {
    private final CustomerFeignClient customerFeignClient;
    private final FeeFeignClient feeFeignClient;
    private final CheckInService checkInService;
    private final CheckOutMapper checkOutMapper;
    private final StateSyncService stateSyncService;

    @Override
    public boolean save(CheckOut entity) {
        entity.setCheckoutNo(NumberGenerator.next("CO", prefix -> baseMapper.selectMaxByPrefix(prefix)));
        return super.save(entity);
    }

    @Override
    public boolean checkout(CheckOut entity) {
        if (entity.getCustomerId() == null) {
            throw new BusinessException("客户ID不能为空");
        }

        // 1. Feign 校验（事务外）
        Customer c = customerFeignClient.getById(entity.getCustomerId()).getData();
        if (c == null) throw new BusinessException("客户不存在");

        if (c.getCheckedIn() == null || c.getCheckedIn() == 0) {
            throw new BusinessException("该客户未入住，不能办理退住");
        }

        // 1.1 费用结清校验（F2-05 退住与账单联动）：存在未结清账单时阻断退住，
        // 前端可携带 forceSettle=true 在知情前提下强制退住（转介场景），欠费转入催缴流程。
        try {
            Map<String, Object> unpaid = feeFeignClient.unpaidSummary(entity.getCustomerId()).getData();
            if (unpaid != null && unpaid.get("unpaidCount") != null) {
                int count = ((Number) unpaid.get("unpaidCount")).intValue();
                if (count > 0 && !Boolean.TRUE.equals(entity.getForceSettle())) {
                    throw new BusinessException(String.format(
                            "该老人存在 %d 笔未结清账单（合计 %s 元），请先完成费用结清；确需强制退住请勾选“强制退住”",
                            count, unpaid.get("unpaidAmount")));
                }
                if (count > 0) {
                    String note = String.format("强制退住：%d 笔未结清账单（合计 %s 元）转入欠费催缴流程",
                            count, unpaid.get("unpaidAmount"));
                    entity.setDischargeSummary(entity.getDischargeSummary() == null
                            ? note : entity.getDischargeSummary() + "；" + note);
                    log.info("[退住] 强制退住携带未结清费用: customer={}, unpaid={}", c.getId(), unpaid);
                }
            }
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            // 费用服务不可用时降级放行并记录，避免阻塞核心退住流程
            log.warn("[退住] 费用结清校验暂不可用，降级放行: {}", e.getMessage());
        }

        // 找到当前活跃的入住记录
        var activeCheckIn = checkInService.list(new LambdaQueryWrapper<CheckIn>()
                .eq(CheckIn::getCustomerId, entity.getCustomerId())
                .orderByDesc(CheckIn::getId))
                .stream().findFirst().orElse(null);

        if (activeCheckIn == null) {
            // 修复残留状态
            stateSyncService.fixCustomerResidualState(c.getId());
            throw new BusinessException("该客户未入住，不能办理退住");
        }

        // 2. 本地事务：保存退住记录
        entity.setCheckoutNo(NumberGenerator.next("CO", prefix -> baseMapper.selectMaxByPrefix(prefix)));
        boolean saved = doSave(entity);

        // 3. 删除对应的入住记录（触发器会自动释放客户状态和床位）
        if (saved) {
            checkInService.removeById(activeCheckIn.getId());
            log.info("[退住] 已删除入住记录: checkInId={}, customer={}", activeCheckIn.getId(), c.getName());
        }
        return saved;
    }

    @Transactional
    public boolean doSave(CheckOut entity) {
        return super.save(entity);
    }

    @Override
    public IPage<CheckOut> pageWithCustomer(PageQuery query) {
        Page<CheckOut> page = new Page<>(query.getCurrent(), query.getSize());
        return checkOutMapper.selectCheckOutPage(page, query.getKeyword());
    }

    @Override
    public boolean removeById(Serializable id) {
        CheckOut checkOut = getById(id);
        boolean removed = doRemove(id);
        if (removed && checkOut != null && checkOut.getCustomerId() != null) {
            try {
                boolean hasActiveCheckIn = checkInService.count(new LambdaQueryWrapper<CheckIn>()
                        .eq(CheckIn::getCustomerId, checkOut.getCustomerId())) > 0;
                if (hasActiveCheckIn) {
                    stateSyncService.markCustomerCheckedIn(checkOut.getCustomerId(), null);
                }
            } catch (Exception e) {
                log.error("恢复客户入住状态失败: {}", e.getMessage());
            }
        }
        return removed;
    }

    @Transactional
    public boolean doRemove(Serializable id) {
        return super.removeById(id);
    }
}
