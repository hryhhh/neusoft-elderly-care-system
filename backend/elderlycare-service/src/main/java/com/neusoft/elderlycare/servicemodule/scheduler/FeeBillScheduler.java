package com.neusoft.elderlycare.servicemodule.scheduler;

import com.neusoft.elderlycare.common.ApiResponse;
import com.neusoft.elderlycare.feign.CustomerFeignClient;
import com.neusoft.elderlycare.service.impl.FeeBillServiceImpl;
import com.neusoft.elderlycare.service.impl.SysLockServiceImpl;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.YearMonth;
import java.util.List;

/**
 * 月度账单自动生成定时任务（P0-2，PRD F6-02「每月初系统按入住天数、照护等级和实际消费生成账单」）。
 *
 * 调度：每月 1 日 00:30 结算刚刚结束的账期（上月），此时入住天数与实际消费已完整。
 * 范围：全体客户（含月中退住者，当月有入住区间即出账；无入住区间的自动跳过）。
 * 幂等：fee_bill UNIQUE(elder_id, bill_month) 保证重跑安全。
 * 互斥：sys_lock 表 CAS 抢锁，抢不到则跳过本次执行。
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class FeeBillScheduler {

    private static final String LOCK_KEY = "job:monthly-bill-generate";
    private static final String LOCK_HOLDER = "fee-bill-scheduler";

    private final SysLockServiceImpl sysLockService;
    private final FeeBillServiceImpl feeBillService;
    private final CustomerFeignClient customerFeignClient;

    @Scheduled(cron = "0 30 0 1 * *")
    public void generateMonthlyBills() {
        YearMonth lastMonth = YearMonth.from(java.time.LocalDate.now()).minusMonths(1);
        String billMonth = lastMonth.toString();
        if (!sysLockService.tryAcquire(LOCK_KEY, LOCK_HOLDER, 3600)) {
            log.info("[FeeBillScheduler] 未抢到锁，跳过本次月度账单生成: billMonth={}", billMonth);
            return;
        }
        try {
            // 全量客户（非仅当前在住）——月中退住老人的上月账单同样需要结算
            ApiResponse<List<Long>> resp = customerFeignClient.ids(null);
            List<Long> elderIds = resp == null ? List.of() : resp.getData();
            if (elderIds == null || elderIds.isEmpty()) {
                log.info("[FeeBillScheduler] 无客户档案，跳过账单生成: billMonth={}", billMonth);
                return;
            }
            var result = feeBillService.generateBatch(elderIds, billMonth);
            log.info("[FeeBillScheduler] 月度账单生成完成: {}", result);
        } finally {
            sysLockService.release(LOCK_KEY, LOCK_HOLDER);
        }
    }
}
