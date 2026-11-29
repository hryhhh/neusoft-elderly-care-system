package com.neusoft.elderlycare.nursing.scheduler;

import com.neusoft.elderlycare.service.impl.CareTaskServiceImpl;
import com.neusoft.elderlycare.service.impl.SysLockServiceImpl;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.LocalDate;

/**
 * 护理任务每日自动生成（F3-02，决策 ⑤B：@Scheduled + sys_lock 幂等互斥）。
 *
 * 每日 05:30 按执行中护理计划生成当日任务，并按天×班次×人排班派发到当班护理员。
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class CareTaskGenerateScheduler {

    private static final String LOCK_KEY = "job:care-task-daily-generate";
    private static final String LOCK_HOLDER = "care-task-scheduler";

    private final SysLockServiceImpl sysLockService;
    private final CareTaskServiceImpl careTaskService;

    @Scheduled(cron = "0 30 5 * * *")
    public void generateDaily() {
        if (!sysLockService.tryAcquire(LOCK_KEY, LOCK_HOLDER, 3600)) {
            log.info("[CareTaskScheduler] 未抢到锁，跳过本次生成");
            return;
        }
        try {
            int created = careTaskService.generateDailyTasks(LocalDate.now());
            log.info("[CareTaskScheduler] 每日任务生成完成: created={}", created);
        } finally {
            sysLockService.release(LOCK_KEY, LOCK_HOLDER);
        }
    }
}
