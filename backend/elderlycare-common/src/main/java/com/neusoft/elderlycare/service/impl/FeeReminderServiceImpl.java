package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.FeeBill;
import com.neusoft.elderlycare.entity.FeeReminder;
import com.neusoft.elderlycare.mapper.FeeReminderMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

/**
 * 欠费催缴提醒（F6-04）。
 *
 * 账龄口径：以账单发布时间（published_at）为起点，未缴金额 > 0 且状态为
 * 待支付/部分支付 的账单计入；即将到期 <7 天，逾期 7~30 天，严重逾期 >30 天。
 * 幂等：同一账单仅保留一条未推送/已推送提醒（已忽略的可重新生成）。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FeeReminderServiceImpl extends ServiceImpl<FeeReminderMapper, FeeReminder> {

    public static final String TYPE_DUE_SOON = "即将到期";
    public static final String TYPE_OVERDUE = "逾期";
    public static final String TYPE_SEVERE = "严重逾期";

    private final FeeBillServiceImpl feeBillService;

    public IPage<FeeReminder> pageWithBill(PageQuery query) {
        Page<FeeReminder> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectFeeReminderPage(page, query.getKeyword());
    }

    /**
     * 生成结果：scanned=扫描到的未结清账单数，existing=已存在提醒（幂等跳过）数，created=本次新建数
     */
    public record GenerateResult(int scanned, int existing, int created) {}

    /**
     * 扫描未结清账单生成催缴名单（幂等，可重复执行/定时触发）。
     * @return scanned/existing/created 计数
     */
    @Transactional
    public GenerateResult generateReminders() {
        List<FeeBill> unpaidBills = feeBillService.list(new LambdaQueryWrapper<FeeBill>()
                .in(FeeBill::getStatus, FeeBillServiceImpl.STATUS_PENDING_PAY, FeeBillServiceImpl.STATUS_PARTIAL)
                .gt(FeeBill::getUnpaidAmount, BigDecimal.ZERO));
        int existing = 0;
        int created = 0;
        LocalDateTime now = LocalDateTime.now();
        for (FeeBill bill : unpaidBills) {
            boolean exists = lambdaQuery()
                    .eq(FeeReminder::getBillId, bill.getId())
                    .in(FeeReminder::getStatus, "待确认", "已推送")
                    .count() > 0;
            if (exists) {
                existing++;
                continue;
            }
            LocalDateTime base = bill.getPublishedAt() != null ? bill.getPublishedAt() : bill.getCreateTime();
            long agingDays = base == null ? 0 : Math.max(0, ChronoUnit.DAYS.between(base, now));
            FeeReminder reminder = new FeeReminder();
            reminder.setBillId(bill.getId());
            reminder.setElderId(bill.getElderId());
            reminder.setAgingDays((int) agingDays);
            reminder.setUnpaidAmount(bill.getUnpaidAmount());
            reminder.setReminderType(reminderTypeOf(agingDays));
            reminder.setStatus("待确认");
            save(reminder);
            created++;
        }
        log.info("[FeeReminder] 欠费催缴扫描完成: unpaidBills={}, existing={}, created={}", unpaidBills.size(), existing, created);
        return new GenerateResult(unpaidBills.size(), existing, created);
    }

    private String reminderTypeOf(long agingDays) {
        if (agingDays > 30) {
            return TYPE_SEVERE;
        }
        if (agingDays >= 7) {
            return TYPE_OVERDUE;
        }
        return TYPE_DUE_SOON;
    }
}
