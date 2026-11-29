-- ============================================================
-- 阶段 1 / Sprint 2 数据库变更（幂等，可重复执行）
--
-- 依据：default.md（HD-MED-2026-001）缺口功能验收
-- 承接 04-phase1-sprint1.sql（已建 档案/费用/RBAC/AI 审计）
--
-- 内容（补齐验收报告 P0/P1 缺失表）：
--   1. 异常事件 incident（F7-03）
--   2. 活动与参与记录 activity / activity_participation（F4-03/04）
--   3. 家属服务 family_visit / family_communication / family_feedback（F5-01/02/05）
--   4. 质量检查 inspection_plan / inspection_issue（F7-01/02）
--   5. 护理计划 care_plan（F3-01；care_record 复用 nursing_record）
--   6. 交接班 handover / handover_item（F3-05）
--   7. 欠费提醒 fee_reminder（F6-04）
--   8. 关怀摘要 care_summary（F4-05 / A-04）
--
-- 执行方式（已有库）：
--   docker exec -i elderlycare-mysql mysql -uroot -p123456 neusoft_elderly_care < 05-phase1-sprint2.sql
-- 全新环境：随 docker-entrypoint-initdb.d 自动执行
-- ============================================================
USE `neusoft_elderly_care`;
SET NAMES utf8mb4;

-- ============================================================
-- 一、异常事件上报（F7-03，对应 default.md incident 表）
-- ============================================================
CREATE TABLE IF NOT EXISTS `incident` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '涉及老人 customer.id',
  `incident_type` varchar(20) NOT NULL COMMENT '跌倒/噎食/走失/压疮/其他',
  `happen_time` datetime NOT NULL COMMENT '发生时间',
  `level` varchar(10) NOT NULL DEFAULT '一般' COMMENT '一般/较重/严重/重大',
  `description` text NULL COMMENT '事件经过与现场情况',
  `handle_result` text NULL COMMENT '处置措施与转归',
  `notify_flag` tinyint NOT NULL DEFAULT 0 COMMENT '是否已通知家属 0/1',
  `reporter_id` bigint NULL DEFAULT NULL COMMENT '上报人 staff.id',
  `handler_id` bigint NULL DEFAULT NULL COMMENT '处置人 staff.id',
  `status` varchar(10) NOT NULL DEFAULT '待处置' COMMENT '待处置/处置中/已结案',
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_incident_elder` (`elder_id`),
  INDEX `idx_incident_status` (`status`),
  INDEX `idx_incident_level` (`level`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='异常事件表';

-- ============================================================
-- 二、活动计划与参与记录（F4-03/04）
-- ============================================================
CREATE TABLE IF NOT EXISTS `activity` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `title` varchar(100) NOT NULL COMMENT '活动主题',
  `activity_type` varchar(20) NOT NULL DEFAULT '文体活动' COMMENT '文体活动/健康教育/心理慰藉/节日庆祝/其他',
  `start_time` datetime NOT NULL COMMENT '开始时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `location` varchar(100) NULL DEFAULT NULL COMMENT '活动地点',
  `capacity` int NULL DEFAULT NULL COMMENT '人数上限',
  `organizer_id` bigint NULL DEFAULT NULL COMMENT '发布人社工/员工 staff.id',
  `status` varchar(10) NOT NULL DEFAULT '待报名' COMMENT '待报名/报名中/进行中/已结束/已取消',
  `remark` varchar(255) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_activity_status` (`status`),
  INDEX `idx_activity_time` (`start_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='活动计划表';

CREATE TABLE IF NOT EXISTS `activity_participation` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `activity_id` bigint NOT NULL COMMENT '活动 activity.id',
  `elder_id` bigint NOT NULL COMMENT '老人 customer.id',
  `intent` varchar(10) NOT NULL DEFAULT '报名' COMMENT '报名/意向/放弃',
  `actual_status` varchar(10) NULL DEFAULT NULL COMMENT '实际参与状态：已参与/缺席/提前离开',
  `mood` varchar(20) NULL DEFAULT NULL COMMENT '情绪表现（关怀摘要素材）',
  `remark` varchar(255) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_act_elder` (`activity_id`, `elder_id`, `deleted`),
  INDEX `idx_act_elder` (`elder_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='活动参与记录表';

-- ============================================================
-- 三、家属服务（F5-01 探视 / F5-02 沟通 / F5-05 意见投诉）
-- ============================================================
CREATE TABLE IF NOT EXISTS `family_visit` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人 customer.id',
  `visitor_name` varchar(50) NOT NULL COMMENT '探视家属姓名',
  `relation` varchar(20) NULL DEFAULT NULL COMMENT '与老人关系',
  `visit_time` datetime NOT NULL COMMENT '到院时间',
  `headcount` int NULL DEFAULT 1 COMMENT '人数',
  `items` varchar(255) NULL DEFAULT NULL COMMENT '携带物品',
  `notice` varchar(255) NULL DEFAULT NULL COMMENT '近期注意事项提示',
  `pending_communication` varchar(255) NULL DEFAULT NULL COMMENT '待沟通事项',
  `record_by` bigint NULL DEFAULT NULL COMMENT '登记人',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_visit_elder` (`elder_id`),
  INDEX `idx_visit_time` (`visit_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='家属探视登记表';

CREATE TABLE IF NOT EXISTS `family_communication` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人 customer.id',
  `channel` varchar(20) NOT NULL DEFAULT '电话' COMMENT '电话/探视/线上',
  `contact_name` varchar(50) NOT NULL COMMENT '沟通家属姓名',
  `comm_time` datetime NOT NULL COMMENT '沟通时间',
  `content` text NULL COMMENT '沟通内容',
  `conclusion` text NULL COMMENT '结论/处理结果',
  `handler_id` bigint NULL DEFAULT NULL COMMENT '记录人（护理主管）',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_comm_elder` (`elder_id`),
  INDEX `idx_comm_time` (`comm_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='家属沟通记录台账';

CREATE TABLE IF NOT EXISTS `family_feedback` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NULL DEFAULT NULL COMMENT '关联老人（可空=机构层面）',
  `feedback_type` varchar(20) NOT NULL DEFAULT '意见' COMMENT '意见/投诉/建议',
  `content` text NOT NULL COMMENT '内容',
  `source` varchar(20) NULL DEFAULT NULL COMMENT '来源：家属端/沟通记录/探视',
  `assignee_id` bigint NULL DEFAULT NULL COMMENT '处理人 staff.id',
  `deadline` datetime NULL DEFAULT NULL COMMENT '办结期限',
  `status` varchar(10) NOT NULL DEFAULT '待处理' COMMENT '待处理/处理中/已办结/已反馈',
  `result` text NULL COMMENT '处理结果与反馈',
  `archive_time` datetime NULL DEFAULT NULL COMMENT '归档时间',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_feedback_status` (`status`),
  INDEX `idx_feedback_type` (`feedback_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='家属意见与投诉处理表';

-- ============================================================
-- 四、质量检查（F7-01 检查计划 / F7-02 整改跟踪）
-- ============================================================
CREATE TABLE IF NOT EXISTS `inspection_plan` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `plan_no` varchar(32) NOT NULL COMMENT '计划编号',
  `title` varchar(100) NOT NULL COMMENT '检查主题',
  `check_type` varchar(20) NOT NULL DEFAULT '日常巡查' COMMENT '日常巡查/专项检查',
  `plan_date` date NOT NULL COMMENT '计划日期',
  `scope` varchar(50) NULL DEFAULT NULL COMMENT '范围：全院/某楼层/某护理单元',
  `checker_id` bigint NULL DEFAULT NULL COMMENT '检查人 staff.id',
  `score` decimal(5,1) NULL DEFAULT NULL COMMENT '综合得分',
  `status` varchar(10) NOT NULL DEFAULT '待执行' COMMENT '待执行/执行中/已完成/已复核',
  `remark` varchar(255) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_inspection_no` (`plan_no`, `deleted`),
  INDEX `idx_inspection_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='质量检查计划表';

CREATE TABLE IF NOT EXISTS `inspection_issue` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `plan_id` bigint NOT NULL COMMENT '检查计划 inspection_plan.id',
  `issue_desc` text NOT NULL COMMENT '发现问题',
  `risk_level` varchar(10) NULL DEFAULT NULL COMMENT '风险等级',
  `owner_id` bigint NULL DEFAULT NULL COMMENT '整改责任人 staff.id',
  `deadline` datetime NULL DEFAULT NULL COMMENT '整改期限',
  `status` varchar(10) NOT NULL DEFAULT '待整改' COMMENT '待整改/整改中/已复核/已关闭',
  `handle_result` text NULL COMMENT '整改结果',
  `reviewer_id` bigint NULL DEFAULT NULL COMMENT '复核人',
  `review_time` datetime NULL DEFAULT NULL COMMENT '复核时间',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_issue_plan` (`plan_id`),
  INDEX `idx_issue_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='质量检查问题与整改表';

-- ============================================================
-- 五、护理计划（F3-01；care_record 复用既有 nursing_record）
-- ============================================================
CREATE TABLE IF NOT EXISTS `care_plan` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人 customer.id',
  `plan_no` varchar(32) NOT NULL COMMENT '计划编号',
  `plan_name` varchar(64) NOT NULL COMMENT '计划名称',
  `care_level` varchar(10) NOT NULL COMMENT '对应照护等级',
  `start_date` date NOT NULL COMMENT '生效日期',
  `end_date` date NULL DEFAULT NULL COMMENT '失效日期',
  `content` text NULL COMMENT '服务项目/频次/注意事项',
  `status` varchar(10) NOT NULL DEFAULT '草稿' COMMENT '草稿/待审核/执行中/已结束',
  `review_by` bigint NULL DEFAULT NULL COMMENT '院长审核人',
  `review_at` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_care_plan_no` (`plan_no`, `deleted`),
  INDEX `idx_care_plan_elder` (`elder_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='护理计划表';

-- ============================================================
-- 六、交接班（F3-05）
-- ============================================================
CREATE TABLE IF NOT EXISTS `handover` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `handover_date` date NOT NULL COMMENT '交班日期',
  `shift_type` varchar(20) NOT NULL DEFAULT '白班' COMMENT '白班/夜班',
  `outgoing_staff_id` bigint NOT NULL COMMENT '交班护理员 staff.id',
  `incoming_staff_id` bigint NULL DEFAULT NULL COMMENT '接班护理员 staff.id',
  `summary` text NULL COMMENT '交接汇总（未完成事项/异常老人/重点对象）',
  `confirmed` tinyint NOT NULL DEFAULT 0 COMMENT '是否已确认交接 0/1',
  `confirmed_by` bigint NULL DEFAULT NULL COMMENT '确认人（护理主管）',
  `confirmed_at` datetime NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_handover_date` (`handover_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='交接班表';

CREATE TABLE IF NOT EXISTS `handover_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `handover_id` bigint NOT NULL COMMENT '交接班 handover.id',
  `elder_id` bigint NULL DEFAULT NULL COMMENT '涉及老人',
  `item_type` varchar(20) NOT NULL DEFAULT '未完成事项' COMMENT '未完成事项/异常老人/重点关注',
  `content` varchar(500) NOT NULL COMMENT '事项内容',
  `confirmed` tinyint NOT NULL DEFAULT 0 COMMENT '逐项确认 0/1',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_handover_item` (`handover_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='交接班明细表';

-- ============================================================
-- 七、欠费提醒（F6-04）
-- ============================================================
CREATE TABLE IF NOT EXISTS `fee_reminder` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `bill_id` bigint NOT NULL COMMENT '账单 fee_bill.id',
  `elder_id` bigint NOT NULL COMMENT '老人ID',
  `aging_days` int NOT NULL DEFAULT 0 COMMENT '账龄天数',
  `unpaid_amount` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT '未缴金额',
  `reminder_type` varchar(20) NOT NULL DEFAULT '逾期' COMMENT '即将到期/逾期/严重逾期',
  `status` varchar(10) NOT NULL DEFAULT '待确认' COMMENT '待确认/已推送/已忽略',
  `push_time` datetime NULL DEFAULT NULL COMMENT '推送时间',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_reminder_bill` (`bill_id`),
  INDEX `idx_reminder_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='欠费催缴提醒表';

-- ============================================================
-- 八、关怀摘要（F4-05 / A-04）
-- ============================================================
CREATE TABLE IF NOT EXISTS `care_summary` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人 customer.id',
  `period` char(7) NOT NULL COMMENT '汇总周期 yyyy-MM',
  `summary` text NULL COMMENT '两百字左右关怀摘要（饮食/活动/情绪）',
  `activity_suggestions` text NULL COMMENT '活动建议清单',
  `source_refs` varchar(500) NULL DEFAULT NULL COMMENT '记录来源定位（记录ID/来源类型）',
  `confirm_by` bigint NULL DEFAULT NULL COMMENT '社工资确认人',
  `confirm_at` datetime NULL DEFAULT NULL,
  `push_status` varchar(10) NOT NULL DEFAULT '待推送' COMMENT '待推送/已推送/已阅读',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_summary_elder_period` (`elder_id`, `period`, `deleted`),
  INDEX `idx_summary_status` (`push_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='关怀摘要表';

-- ============================================================
-- 演示种子数据（新库初始化灌入，已有数据靠 WHERE NOT EXISTS 跳过）
-- ============================================================

-- 异常事件
INSERT INTO `incident` (`elder_id`,`incident_type`,`happen_time`,`level`,`description`,`handle_result`,`notify_flag`,`reporter_id`,`handler_id`,`status`,`deleted`)
SELECT 1,'跌倒','2026-11-20 08:30:00','一般','晨间去卫生间时滑倒，无外伤','已扶起观察30分钟，无异常，加强防滑提醒',1,3,4,'已结案',0
WHERE NOT EXISTS (SELECT 1 FROM `incident` i WHERE i.elder_id=1 AND i.incident_type='跌倒' AND i.deleted=0);
INSERT INTO `incident` (`elder_id`,`incident_type`,`happen_time`,`level`,`description`,`handle_result`,`notify_flag`,`reporter_id`,`status`,`deleted`)
SELECT 5,'噎食','2026-11-25 12:10:00','较重','午餐进食不畅，出现呛咳','停食观察，已通知家属并记录',1,4,'处置中',0
WHERE NOT EXISTS (SELECT 1 FROM `incident` i WHERE i.elder_id=5 AND i.incident_type='噎食' AND i.deleted=0);

-- 活动
INSERT INTO `activity` (`title`,`activity_type`,`start_time`,`end_time`,`location`,`capacity`,`organizer_id`,`status`,`deleted`)
SELECT '重阳节敬老茶话会','节日庆祝','2026-10-28 14:00:00','2026-10-28 16:00:00','活动大厅',30,3,'已结束',0
WHERE NOT EXISTS (SELECT 1 FROM `activity` a WHERE a.title='重阳节敬老茶话会' AND a.deleted=0);
INSERT INTO `activity` (`title`,`activity_type`,`start_time`,`location`,`capacity`,`organizer_id`,`status`,`deleted`)
SELECT '秋季书法兴趣班','文体活动','2026-12-05 09:30:00','书画室',10,3,'报名中',0
WHERE NOT EXISTS (SELECT 1 FROM `activity` a WHERE a.title='秋季书法兴趣班' AND a.deleted=0);
INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`deleted`)
SELECT a.id,1,'报名','已参与','情绪积极，专注度高',0
FROM `activity` a WHERE a.title='重阳节敬老茶话会' AND a.deleted=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.activity_id=a.id AND p.elder_id=1 AND p.deleted=0);

-- 家属服务
INSERT INTO `family_visit` (`elder_id`,`visitor_name`,`relation`,`visit_time`,`headcount`,`items`,`record_by`,`deleted`)
SELECT 1,'张明','儿子','2026-11-18 15:00:00',2,'水果/旧物',4,0
WHERE NOT EXISTS (SELECT 1 FROM `family_visit` v WHERE v.elder_id=1 AND v.visit_time='2026-11-18 15:00:00' AND v.deleted=0);
INSERT INTO `family_communication` (`elder_id`,`channel`,`contact_name`,`comm_time`,`content`,`conclusion`,`handler_id`,`deleted`)
SELECT 3,'电话','王芳','2026-11-22 10:00:00','询问母亲近期睡眠与食欲情况','已说明近期状态平稳，建议增加晚间陪伴',4,0
WHERE NOT EXISTS (SELECT 1 FROM `family_communication` c WHERE c.elder_id=3 AND c.comm_time='2026-11-22 10:00:00' AND c.deleted=0);
INSERT INTO `family_feedback` (`elder_id`,`feedback_type`,`content`,`assignee_id`,`deadline`,`status`,`result`,`deleted`)
SELECT 5,'投诉','家属反映晚餐口味偏咸，希望改善','4','2026-12-10 00:00:00','处理中','已与膳食组沟通调整盐量，待家属确认',0
WHERE NOT EXISTS (SELECT 1 FROM `family_feedback` f WHERE f.elder_id=5 AND f.content LIKE '%晚餐口味偏咸%' AND f.deleted=0);

-- 质量检查
INSERT INTO `inspection_plan` (`plan_no`,`title`,`check_type`,`plan_date`,`scope`,`checker_id`,`score`,`status`,`deleted`)
SELECT 'Q2026-11','11月护理质量巡查','日常巡查','2026-11-26','全院',4,92.0,'已完成',0
WHERE NOT EXISTS (SELECT 1 FROM `inspection_plan` p WHERE p.plan_no='Q2026-11' AND p.deleted=0);
INSERT INTO `inspection_issue` (`plan_id`,`issue_desc`,`risk_level`,`owner_id`,`deadline`,`status`,`handle_result`,`deleted`)
SELECT p.id,'个别护理记录补记滞后于班次','一般','3','2026-11-30 18:00:00','已整改','已加强当班填写提醒，复查达标',0
FROM `inspection_plan` p WHERE p.plan_no='Q2026-11' AND p.deleted=0
  AND NOT EXISTS (SELECT 1 FROM `inspection_issue` i WHERE i.plan_id=p.id AND i.issue_desc LIKE '%护理记录补记%' AND i.deleted=0);

-- 护理计划
INSERT INTO `care_plan` (`elder_id`,`plan_no`,`plan_name`,`care_level`,`start_date`,`content`,`status`,`review_by`,`deleted`)
SELECT 1,'CP-ELDER01-001','介护一级日常照护计划','介护一级','2026-06-10','每日翻身2次防压疮，协助进食，每周关节活动训练','执行中',2,0
WHERE NOT EXISTS (SELECT 1 FROM `care_plan` cp WHERE cp.elder_id=1 AND cp.plan_no='CP-ELDER01-001' AND cp.deleted=0);

-- 交接班
INSERT INTO `handover` (`handover_date`,`shift_type`,`outgoing_staff_id`,`incoming_staff_id`,`summary`,`confirmed`,`confirmed_by`,`confirmed_at`,`deleted`)
SELECT '2026-11-28','白班',3,4,'老人5夜间翻身未完成，需重点观察；老人1血压偏高已告知','1',4,'2026-11-28 07:30:00',0
WHERE NOT EXISTS (SELECT 1 FROM `handover` h WHERE h.handover_date='2026-11-28' AND h.shift_type='白班' AND h.outgoing_staff_id=3 AND h.deleted=0);
INSERT INTO `handover_item` (`handover_id`,`elder_id`,`item_type`,`content`,`confirmed`,`deleted`)
SELECT h.id,5,'异常老人','夜间翻身未完成，晨间补做并记录','1',0
FROM `handover` h WHERE h.handover_date='2026-11-28' AND h.shift_type='白班' AND h.deleted=0
  AND NOT EXISTS (SELECT 1 FROM `handover_item` hi WHERE hi.handover_id=h.id AND hi.item_type='异常老人' AND hi.deleted=0);

-- 欠费提醒
INSERT INTO `fee_reminder` (`bill_id`,`elder_id`,`aging_days`,`unpaid_amount`,`reminder_type`,`status`,`deleted`)
SELECT b.id,3,14,2900.00,'逾期','待确认',0
FROM `fee_bill` b WHERE b.bill_no='B202611-ELDER03' AND b.deleted=0
  AND NOT EXISTS (SELECT 1 FROM `fee_reminder` r WHERE r.bill_id=b.id AND r.deleted=0);

-- 关怀摘要
INSERT INTO `care_summary` (`elder_id`,`period`,`summary`,`activity_suggestions`,`source_refs`,`confirm_by`,`push_status`,`deleted`)
SELECT 1,'2026-11','本周饮食规律，食欲良好；参与重阳节活动情绪积极；夜间翻身按计划执行，无压疮。','建议参加书法兴趣班、每日上午散步、认知训练卡片。','meal:本周;activity:重阳节;record:翻身','3','待推送',0
WHERE NOT EXISTS (SELECT 1 FROM `care_summary` s WHERE s.elder_id=1 AND s.period='2026-11' AND s.deleted=0);
