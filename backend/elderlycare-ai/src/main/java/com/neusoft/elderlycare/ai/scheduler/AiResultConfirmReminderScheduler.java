package com.neusoft.elderlycare.ai.scheduler;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.neusoft.elderlycare.entity.AiResultLog;
import com.neusoft.elderlycare.service.impl.AiResultLogServiceImpl;
import com.neusoft.elderlycare.service.impl.SysLockServiceImpl;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * AI 结果待确认提醒定时任务（决策 ⑤B）。
 *
 * 扫描 ai_result_log 中仍待确认的记录，输出结构化提醒日志。
 * 互斥：sys_lock 表 CAS 抢锁，抢不到则跳过本次执行。
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class AiResultConfirmReminderScheduler {

    private static final String LOCK_KEY = "job:ai-result-confirm-reminder";
    private static final String LOCK_HOLDER = "ai-result-confirm-reminder";

    private final SysLockServiceImpl sysLockService;
    private final AiResultLogServiceImpl aiResultLogService;

    @Scheduled(cron = "0 0 9 * * *")
    public void remind() {
        if (!sysLockService.tryAcquire(LOCK_KEY, LOCK_HOLDER, 3600)) {
            log.info("[AiResultConfirmReminder] 未抢到锁，跳过本次提醒");
            return;
        }
        try {
            LambdaQueryWrapper<AiResultLog> w = new LambdaQueryWrapper<>();
            w.and(q -> q.isNull(AiResultLog::getConfirmStatus)
                    .or().eq(AiResultLog::getConfirmStatus, "")
                    .or().eq(AiResultLog::getConfirmStatus, "待确认"));
            long pending = aiResultLogService.count(w);
            log.info("[AiResultConfirmReminder] AI 结果待确认提醒: pending={}", pending);
        } finally {
            sysLockService.release(LOCK_KEY, LOCK_HOLDER);
        }
    }
}