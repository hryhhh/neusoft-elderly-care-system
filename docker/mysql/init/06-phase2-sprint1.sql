-- ============================================================
-- 阶段 2 / Sprint 1 数据库变更（幂等，可重复执行）
--
-- 依据：phase0-design.md §3.3/§7.A-7（排班粒度 = 天×班次×人）、决策 ⑤B
--
-- 内容：
--   1. 班次 shift + 排班 shift_assignment（F3-02 派发"当班"依据）
--   2. 护理计划项目 care_plan_item（护理计划的服务项目/频次明细）
--   3. 护理任务 care_task（每日自动生成 + 当班派发 + 执行回填）
--
-- 执行方式（已有库）：
--   docker exec -i elderlycare-mysql mysql -uroot -p123456 neusoft_elderly_care < 06-phase2-sprint1.sql
-- 全新环境：随 docker-entrypoint-initdb.d 自动执行
-- ============================================================
USE `neusoft_elderly_care`;
SET NAMES utf8mb4;

-- ============================================================
-- 一、班次与排班（F3-02 前置，§7.A-7 定案粒度）
-- ============================================================
CREATE TABLE IF NOT EXISTS `shift` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `shift_name` varchar(20) NOT NULL COMMENT '班次名称：早/中/晚（可扩展白班/夜班语义）',
  `start_time` time NOT NULL COMMENT '班次开始时刻',
  `end_time` time NOT NULL COMMENT '班次结束时刻',
  `remark` varchar(255) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_shift_name` (`shift_name`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='班次定义表';

CREATE TABLE IF NOT EXISTS `shift_assignment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `shift_id` bigint NOT NULL COMMENT '班次 shift.id',
  `assign_date` date NOT NULL COMMENT '排班日期',
  `staff_id` bigint NOT NULL COMMENT '当班员工 staff.id',
  `status` varchar(10) NOT NULL DEFAULT '已排班' COMMENT '已排班/已出勤/已调班',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_shift_assign` (`shift_id`, `assign_date`, `staff_id`, `deleted`),
  INDEX `idx_shift_assign_date` (`assign_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='排班表（天×班次×人）';

-- ============================================================
-- 二、护理计划项目（care_plan 的服务项目明细）
-- ============================================================
CREATE TABLE IF NOT EXISTS `care_plan_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `care_plan_id` bigint NOT NULL COMMENT '护理计划 care_plan.id',
  `nursing_item_id` bigint NOT NULL COMMENT '护理项目 nursing_item.id',
  `frequency` varchar(20) NOT NULL DEFAULT '每日1次' COMMENT '每日1次/每2小时1次/每周1次/隔日一次/每月1次',
  `execution_time` varchar(10) NULL DEFAULT NULL COMMENT '计划执行时刻 HH:mm（生成任务用）',
  `requirements` varchar(255) NULL DEFAULT NULL COMMENT '执行要求',
  `remark` varchar(255) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_plan_item_plan` (`care_plan_id`),
  INDEX `idx_plan_item_ni` (`nursing_item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='护理计划项目表';

-- ============================================================
-- 三、护理任务（每日生成 + 当班派发，F3-02）
-- 幂等：uk_task_slot (care_plan_item_id, scheduled_time, deleted)
-- gen_batch_no 仅作追踪字段，不进入幂等唯一键（§3.3 定案）
-- ============================================================
CREATE TABLE IF NOT EXISTS `care_task` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `care_plan_id` bigint NOT NULL COMMENT '护理计划 care_plan.id',
  `care_plan_item_id` bigint NOT NULL COMMENT '计划项目 care_plan_item.id',
  `elder_id` bigint NOT NULL COMMENT '老人 customer.id',
  `nursing_item_id` bigint NOT NULL COMMENT '护理项目 nursing_item.id',
  `staff_id` bigint NULL DEFAULT NULL COMMENT '执行人（当班派发或手工指派）',
  `scheduled_time` datetime NOT NULL COMMENT '计划执行时间',
  `deadline` datetime NULL DEFAULT NULL COMMENT '完成期限',
  `status` varchar(20) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/ASSIGNED/IN_PROGRESS/COMPLETED/CANCELLED/OVERDUE/ABNORMAL',
  `nursing_record_id` bigint NULL DEFAULT NULL COMMENT '回填护理记录 nursing_record.id',
  `gen_batch_no` varchar(40) NULL DEFAULT NULL COMMENT '生成批次号（仅追踪）',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_task_slot` (`care_plan_item_id`, `scheduled_time`, `deleted`),
  INDEX `idx_task_staff_time` (`staff_id`, `scheduled_time`),
  INDEX `idx_task_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='护理任务表';

-- ============================================================
-- 演示种子（新库初始化灌入，已有数据靠幂等键跳过）
-- ============================================================
INSERT INTO `shift` (`shift_name`, `start_time`, `end_time`, `remark`, `deleted`)
SELECT '早', '06:00:00', '14:00:00', '早班（含晨间照护高峰）', 0
WHERE NOT EXISTS (SELECT 1 FROM `shift` s WHERE s.shift_name = '早' AND s.deleted = 0);
INSERT INTO `shift` (`shift_name`, `start_time`, `end_time`, `remark`, `deleted`)
SELECT '中', '14:00:00', '22:00:00', '中班', 0
WHERE NOT EXISTS (SELECT 1 FROM `shift` s WHERE s.shift_name = '中' AND s.deleted = 0);
INSERT INTO `shift` (`shift_name`, `start_time`, `end_time`, `remark`, `deleted`)
SELECT '晚', '22:00:00', '06:00:00', '夜班（跨零点）', 0
WHERE NOT EXISTS (SELECT 1 FROM `shift` s WHERE s.shift_name = '晚' AND s.deleted = 0);

-- 当日演示排班：各班次各安排一名员工（staff.id 3/4 由 Sprint1 种子创建）
INSERT INTO `shift_assignment` (`shift_id`, `assign_date`, `staff_id`, `status`, `deleted`)
SELECT s.id, CURDATE(), 3, '已排班', 0
FROM `shift` s WHERE s.shift_name = '早' AND s.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `shift_assignment` a
                   WHERE a.shift_id = s.id AND a.assign_date = CURDATE() AND a.staff_id = 3 AND a.deleted = 0);
INSERT INTO `shift_assignment` (`shift_id`, `assign_date`, `staff_id`, `status`, `deleted`)
SELECT s.id, CURDATE(), 4, '已排班', 0
FROM `shift` s WHERE s.shift_name = '中' AND s.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `shift_assignment` a
                   WHERE a.shift_id = s.id AND a.assign_date = CURDATE() AND a.staff_id = 4 AND a.deleted = 0);

-- 护理计划项目：老人1的执行中计划挂两个项目
INSERT INTO `care_plan_item` (`care_plan_id`, `nursing_item_id`, `frequency`, `execution_time`, `requirements`, `deleted`)
SELECT cp.id, 1, '每日1次', '08:00', '翻身时检查皮肤并记录', 0
FROM `care_plan` cp
WHERE cp.elder_id = 1 AND cp.status = '执行中' AND cp.deleted = 0
  AND EXISTS (SELECT 1 FROM `nursing_item` ni WHERE ni.id = 1 AND ni.deleted = 0)
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi
                   WHERE pi.care_plan_id = cp.id AND pi.nursing_item_id = 1 AND pi.deleted = 0);
INSERT INTO `care_plan_item` (`care_plan_id`, `nursing_item_id`, `frequency`, `execution_time`, `requirements`, `deleted`)
SELECT cp.id, 2, '每日1次', '14:00', '餐后协助步行15分钟', 0
FROM `care_plan` cp
WHERE cp.elder_id = 1 AND cp.status = '执行中' AND cp.deleted = 0
  AND EXISTS (SELECT 1 FROM `nursing_item` ni WHERE ni.id = 2 AND ni.deleted = 0)
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi
                   WHERE pi.care_plan_id = cp.id AND pi.nursing_item_id = 2 AND pi.deleted = 0);
