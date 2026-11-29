package com.neusoft.elderlycare.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.neusoft.elderlycare.common.BusinessException;
import com.neusoft.elderlycare.common.PageQuery;
import com.neusoft.elderlycare.entity.CarePlan;
import com.neusoft.elderlycare.entity.CarePlanItem;
import com.neusoft.elderlycare.entity.CareTask;
import com.neusoft.elderlycare.entity.Shift;
import com.neusoft.elderlycare.entity.ShiftAssignment;
import com.neusoft.elderlycare.mapper.CarePlanItemMapper;
import com.neusoft.elderlycare.mapper.CareTaskMapper;
import com.neusoft.elderlycare.mapper.ShiftAssignmentMapper;
import com.neusoft.elderlycare.mapper.ShiftMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.UUID;

/**
 * 护理任务生成与派发（F3-02，决策 ⑤B + phase0-design §7.A-7）。
 *
 * 生成：每日按执行中护理计划的项目（频次 + 执行时刻）生成当日任务；
 *       幂等键 (care_plan_item_id, scheduled_time) 保证重跑安全。
 * 派发：任务 scheduled_time 落入某班次时段且该班次当日有排班 → 派给当班 staff（ASSIGNED）；
 *       无当班人员保持 PENDING，由主管手工指派。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class CareTaskServiceImpl extends ServiceImpl<CareTaskMapper, CareTask> {

    private final CarePlanServiceImpl carePlanService;
    private final CarePlanItemMapper carePlanItemMapper;
    private final ShiftMapper shiftMapper;
    private final ShiftAssignmentMapper shiftAssignmentMapper;

    public IPage<CareTask> pageWithNames(PageQuery query) {
        Page<CareTask> page = new Page<>(query.getCurrent(), query.getSize());
        return getBaseMapper().selectCareTaskPage(page, query.getKeyword());
    }

    /**
     * 生成指定日期的护理任务并按当班排班派发（幂等，可重复执行/定时触发）。
     * @return created 新生成条数
     */
    @Transactional
    public int generateDailyTasks(LocalDate date) {
        String batchNo = "GEN-" + date + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        List<CarePlan> activePlans = carePlanService.list(new LambdaQueryWrapper<CarePlan>()
                .eq(CarePlan::getDeleted, 0)
                .eq(CarePlan::getStatus, "执行中"));
        List<Shift> shifts = shiftMapper.selectList(new LambdaQueryWrapper<Shift>()
                .eq(Shift::getDeleted, 0));

        int created = 0;
        for (CarePlan plan : activePlans) {
            List<CarePlanItem> items = carePlanItemMapper.selectList(new LambdaQueryWrapper<CarePlanItem>()
                    .eq(CarePlanItem::getDeleted, 0)
                    .eq(CarePlanItem::getCarePlanId, plan.getId()));
            for (CarePlanItem item : items) {
                for (LocalDateTime slot : slotsFor(item, date)) {
                    boolean exists = lambdaQuery()
                            .eq(CareTask::getCarePlanItemId, item.getId())
                            .eq(CareTask::getScheduledTime, slot)
                            .count() > 0;
                    if (exists) {
                        continue;
                    }
                    CareTask task = new CareTask();
                    task.setCarePlanId(plan.getId());
                    task.setCarePlanItemId(item.getId());
                    task.setElderId(plan.getElderId());
                    task.setNursingItemId(item.getNursingItemId());
                    task.setScheduledTime(slot);
                    task.setDeadline(slot.plusHours(2));
                    task.setStatus("PENDING");
                    task.setGenBatchNo(batchNo);
                    Long staffId = dispatchOnDuty(slot, shifts, date);
                    if (staffId != null) {
                        task.setStaffId(staffId);
                        task.setStatus("ASSIGNED");
                    }
                    save(task);
                    created++;
                }
            }
        }
        log.info("[CareTask] {} 任务生成完成: batch={}, activePlans={}, created={}", date, batchNo, activePlans.size(), created);
        return created;
    }

    /** 频次 → 当日任务时刻表 */
    private List<LocalDateTime> slotsFor(CarePlanItem item, LocalDate date) {
        LocalTime execTime = parseTime(item.getExecutionTime());
        switch (item.getFrequency() == null ? "每日1次" : item.getFrequency()) {
            case "每2小时1次":
                // 早班起点起每 2 小时共 8 次（06:00~22:00 覆盖白天照护）
                LocalDateTime base = date.atTime(execTime);
                List<LocalDateTime> slots = new java.util.ArrayList<>();
                for (int i = 0; i < 8; i++) {
                    slots.add(base.plusHours(2L * i));
                }
                return slots;
            case "每周1次":
                return date.getDayOfWeek().getValue() == 1 ? List.of(date.atTime(execTime)) : List.of();
            case "隔日一次":
                return date.getDayOfYear() % 2 == 0 ? List.of(date.atTime(execTime)) : List.of();
            case "每月1次":
                return date.getDayOfMonth() == 1 ? List.of(date.atTime(execTime)) : List.of();
            case "每日1次":
            default:
                return List.of(date.atTime(execTime));
        }
    }

    /** scheduled_time 落入的班次当日排班 staff（跨零点夜班按时间环处理） */
    private Long dispatchOnDuty(LocalDateTime slot, List<Shift> shifts, LocalDate date) {
        LocalTime t = slot.toLocalTime();
        for (Shift shift : shifts) {
            LocalTime start = shift.getStartTime();
            LocalTime end = shift.getEndTime();
            boolean inShift = start.isBefore(end)
                    ? (!t.isBefore(start) && t.isBefore(end))
                    : (!t.isBefore(start) || t.isBefore(end)); // 夜班跨零点
            if (!inShift) {
                continue;
            }
            LocalDate assignDate = start.isBefore(end) ? date
                    : (t.isBefore(end) ? date.plusDays(1) : date);
            List<ShiftAssignment> assignments = shiftAssignmentMapper.selectList(
                    new LambdaQueryWrapper<ShiftAssignment>()
                            .eq(ShiftAssignment::getDeleted, 0)
                            .eq(ShiftAssignment::getShiftId, shift.getId())
                            .eq(ShiftAssignment::getAssignDate, assignDate)
                            .eq(ShiftAssignment::getStatus, "已排班"));
            if (!assignments.isEmpty()) {
                return assignments.get(0).getStaffId();
            }
        }
        return null;
    }

    private LocalTime parseTime(String executionTime) {
        try {
            if (executionTime != null && executionTime.matches("\\d{1,2}:\\d{2}")) {
                String[] parts = executionTime.split(":");
                return LocalTime.of(Integer.parseInt(parts[0]), Integer.parseInt(parts[1]));
            }
        } catch (Exception ignored) {
        }
        return LocalTime.of(8, 0);
    }

    /** 手工派发/改派 */
    @Transactional
    public CareTask assign(Long taskId, Long staffId) {
        CareTask task = getById(taskId);
        if (task == null) {
            throw new BusinessException("任务不存在");
        }
        if ("COMPLETED".equals(task.getStatus()) || "CANCELLED".equals(task.getStatus())) {
            throw new BusinessException("已完成/已取消任务不可派发");
        }
        task.setStaffId(staffId);
        task.setStatus("ASSIGNED");
        updateById(task);
        return task;
    }

    /** 任务状态流转 */
    @Transactional
    public CareTask transition(Long taskId, String target, Long nursingRecordId) {
        CareTask task = getById(taskId);
        if (task == null) {
            throw new BusinessException("任务不存在");
        }
        switch (target) {
            case "IN_PROGRESS" -> {
                if (!"ASSIGNED".equals(task.getStatus()) && !"PENDING".equals(task.getStatus())) {
                    throw new BusinessException("仅待执行/已派发任务可开始");
                }
                task.setStatus("IN_PROGRESS");
            }
            case "COMPLETED" -> {
                if (!"IN_PROGRESS".equals(task.getStatus()) && !"ASSIGNED".equals(task.getStatus())) {
                    throw new BusinessException("仅执行中/已派发任务可完成");
                }
                task.setStatus("COMPLETED");
                if (nursingRecordId != null) {
                    task.setNursingRecordId(nursingRecordId);
                }
            }
            case "ABNORMAL" -> {
                if ("COMPLETED".equals(task.getStatus())) {
                    throw new BusinessException("已完成任务不可标记异常");
                }
                task.setStatus("ABNORMAL");
            }
            case "CANCELLED" -> task.setStatus("CANCELLED");
            default -> throw new BusinessException("不支持的流转状态: " + target);
        }
        updateById(task);
        return task;
    }
}
