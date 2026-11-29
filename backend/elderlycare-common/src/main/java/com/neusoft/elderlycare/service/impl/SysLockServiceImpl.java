package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.entity.SysLock;
import com.neusoft.elderlycare.mapper.SysLockMapper;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

/**
 * 定时任务互斥锁（DB CAS 兜底实现，Redis 不可用时使用）。
 *
 * 基于 sys_lock 表 uk_sys_lock_key 唯一约束实现抢占：
 * - tryAcquire：INSERT 抢占（唯一键冲突即失败），已过期则先清除再抢
 * - release：仅持有者可释放
 */
@Service
public class SysLockServiceImpl extends ServiceImpl<SysLockMapper, SysLock> {

    public boolean tryAcquire(String lockKey, String holder, int ttlSeconds) {
        LocalDateTime now = LocalDateTime.now();
        SysLock existing = getOne(new LambdaQueryWrapper<SysLock>().eq(SysLock::getLockKey, lockKey), false);
        if (existing != null) {
            if (existing.getExpireAt() != null && existing.getExpireAt().isAfter(now)) {
                return false;
            }
            removeById(existing.getId());
        }
        SysLock lock = new SysLock();
        lock.setLockKey(lockKey);
        lock.setLockedBy(holder);
        lock.setLockedAt(now);
        lock.setExpireAt(now.plusSeconds(ttlSeconds));
        try {
            return save(lock);
        } catch (Exception e) {
            return false;
        }
    }

    public boolean release(String lockKey, String holder) {
        return remove(new LambdaUpdateWrapper<SysLock>()
                .eq(SysLock::getLockKey, lockKey)
                .eq(SysLock::getLockedBy, holder));
    }
}