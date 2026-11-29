package com.neusoft.elderlycare.servicemodule.scheduler;

import com.neusoft.elderlycare.service.impl.FeeReminderServiceImpl;
import com.neusoft.elderlycare.service.impl.SysLockServiceImpl;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * 欠费催缴每日扫描（F6-04，决策 ⑤B：@Scheduled + sys_lock 幂等互斥）。
 *
 * 每日 08:30 扫描未结清账单生成账龄催缴名单；多实例部署时靠 sys_lock CAS 抢锁防重。
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class FeeReminderScheduler {

    private static final String LOCK_KEY = "job:fee-reminder-daily";
    private static final String LOCK_HOLDER = "fee-reminder-scheduler";

    private final SysLockServiceImpl sysLockService;
    private final FeeReminderServiceImpl feeReminderService;

    @Scheduled(cron = "0 30 8 * * *")
    public void generateDaily() {
        if (!sysLockService.tryAcquire(LOCK_KEY, LOCK_HOLDER, 3600)) {
            log.info("[FeeReminderScheduler] 未抢到锁，跳过本次扫描");
            return;
        }
        try {
            FeeReminderServiceImpl.GenerateResult result = feeReminderService.generateReminders();
            log.info("[FeeReminderScheduler] 每日欠费扫描完成: scanned={}, existing={}, created={}",
                    result.scanned(), result.existing(), result.created());
        } finally {
            sysLockService.release(LOCK_KEY, LOCK_HOLDER);
        }
    }
}
