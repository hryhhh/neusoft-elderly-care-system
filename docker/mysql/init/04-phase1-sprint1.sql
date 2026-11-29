-- ============================================================
-- 阶段 1 / Sprint 1 数据库变更（幂等，可重复执行）
--
-- 依据：phase0-design.md §2/§3/§4、phase0-migration/MIGRATION.md、upgrade-plan.md §8
--
-- 内容：
--   1. 老人档案扩展 + 能力评估 + 照护等级变更 + 家属授权 + 用药档案
--   2. 房间/床位扩展 + 员工主数据 + 床位变更历史 + 入住风险评估 + 床位存量迁移
--   3. 费用基础（收费项目/计费规则/月度账单/账单明细/缴费/减免）
--   4. RBAC（sys_role/sys_menu/user_role/role_menu）+ 角色与菜单种子 + 账号角色回填
--   5. AI 审计与反馈基建 + 关键业务操作审计日志
--
-- 执行方式（已有库）：
--   docker exec -i elderlycare-mysql mysql -uroot -p123456 neusoft_elderly_care < 04-phase1-sprint1.sql
-- 全新环境：随 docker-entrypoint-initdb.d 自动执行
-- ============================================================
USE `neusoft_elderly_care`;
SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 幂等辅助过程（MySQL 8 不支持 ADD COLUMN IF NOT EXISTS）
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS `p_add_column`;
DROP PROCEDURE IF EXISTS `p_add_index`;
DELIMITER $$
CREATE PROCEDURE `p_add_column`(IN p_table VARCHAR(64), IN p_column VARCHAR(64), IN p_def TEXT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = p_table AND COLUMN_NAME = p_column) THEN
    SET @ddl = CONCAT('ALTER TABLE `', p_table, '` ADD COLUMN `', p_column, '` ', p_def);
    PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
  END IF;
END $$
CREATE PROCEDURE `p_add_index`(IN p_table VARCHAR(64), IN p_index VARCHAR(64), IN p_def TEXT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS
                 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = p_table AND INDEX_NAME = p_index) THEN
    SET @ddl = CONCAT('ALTER TABLE `', p_table, '` ADD ', p_def);
    PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
  END IF;
END $$
DELIMITER ;

-- ============================================================
-- 一、老人档案（F1-01/02/03/04）
-- ============================================================

-- 1.1 customer 扩展（care_level 为能力评估结论，与 nursing_level 收费档语义分离）
CALL p_add_column('customer', 'care_level', "varchar(10) NULL DEFAULT NULL COMMENT '照护等级：自理/介助一级/介助二级/介护一级/介护二级'");
CALL p_add_column('customer', 'birthday', "date NULL DEFAULT NULL COMMENT '出生日期（age 保留）'");
CALL p_add_column('customer', 'habit_note', "varchar(128) NULL DEFAULT NULL COMMENT '起居习惯（饮食/作息/喜好）'");
CALL p_add_column('customer', 'status', "varchar(10) NOT NULL DEFAULT '在住' COMMENT '在住/退住/转介'");
CALL p_add_column('customer', 'unit_id', "bigint NULL DEFAULT NULL COMMENT '所属护理单元 nurse_area.id'");
CALL p_add_index('customer', 'idx_customer_unit', 'INDEX `idx_customer_unit` (`unit_id`)');
CALL p_add_index('customer', 'idx_customer_care_level', 'INDEX `idx_customer_care_level` (`care_level`)');

-- 1.2 护理单元主数据化（nurse_area 扩展）
CALL p_add_column('nurse_area', 'unit_no', "varchar(20) NULL DEFAULT NULL COMMENT '护理单元编号'");
CALL p_add_column('nurse_area', 'floor_no', "int NULL DEFAULT NULL COMMENT '楼层'");
CALL p_add_column('nurse_area', 'status', "varchar(10) NOT NULL DEFAULT '启用' COMMENT '启用/停用'");
CALL p_add_index('nurse_area', 'idx_nurse_area_floor', 'INDEX `idx_nurse_area_floor` (`floor_no`)');

-- 1.2.1 账号归属护理单元（UNIT 级数据权限依赖）
CALL p_add_column('sys_user', 'unit_id', "bigint NULL DEFAULT NULL COMMENT '所属护理单元 nurse_area.id'");
CALL p_add_index('sys_user', 'idx_sys_user_unit', 'INDEX `idx_sys_user_unit` (`unit_id`)');

-- 1.3 能力评估主表
CREATE TABLE IF NOT EXISTS `ability_assessment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人ID customer.id',
  `assessment_type` varchar(20) NULL DEFAULT '入院评估' COMMENT '入院评估/定期评估/变更评估',
  `assess_time` datetime NULL DEFAULT NULL COMMENT '评估时间',
  `assessor_id` bigint NULL DEFAULT NULL COMMENT '评估人 staff.id',
  `adl_score` decimal(5,1) NULL DEFAULT NULL COMMENT 'ADL 得分',
  `cog_score` decimal(5,1) NULL DEFAULT NULL COMMENT '认知得分',
  `emo_score` decimal(5,1) NULL DEFAULT NULL COMMENT '情绪得分',
  `total_score` decimal(5,1) NULL DEFAULT NULL COMMENT '综合得分',
  `suggested_level` varchar(10) NULL DEFAULT NULL COMMENT '建议照护等级',
  `audit_status` varchar(10) NOT NULL DEFAULT '草稿' COMMENT '草稿/已提交/已生效',
  `audit_by` bigint NULL DEFAULT NULL COMMENT '审核人',
  `audit_at` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `remark` varchar(500) NULL DEFAULT NULL COMMENT '备注',
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_assessment_elder` (`elder_id`),
  INDEX `idx_assessment_status` (`audit_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='能力评估主表';

-- 1.4 能力评估明细
CREATE TABLE IF NOT EXISTS `ability_assessment_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `assessment_id` bigint NOT NULL COMMENT '评估ID ability_assessment.id',
  `dimension` varchar(20) NOT NULL COMMENT '维度：ADL/认知/情绪',
  `item_name` varchar(50) NOT NULL COMMENT '评估项名称',
  `score` decimal(5,1) NULL DEFAULT NULL COMMENT '得分',
  `max_score` decimal(5,1) NULL DEFAULT NULL COMMENT '满分',
  `remark` varchar(255) NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_assessment_item_aid` (`assessment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='能力评估明细表';

-- 1.5 照护等级变更（院长审核留痕）
CREATE TABLE IF NOT EXISTS `care_level_change` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人ID',
  `from_level` varchar(10) NULL DEFAULT NULL COMMENT '原照护等级',
  `to_level` varchar(10) NOT NULL COMMENT '目标照护等级',
  `reason` varchar(500) NULL DEFAULT NULL COMMENT '变更原因',
  `evidence_id` bigint NULL DEFAULT NULL COMMENT '依据评估ID ability_assessment.id',
  `apply_by` bigint NULL DEFAULT NULL COMMENT '申请人',
  `apply_time` datetime NULL DEFAULT NULL COMMENT '申请时间',
  `status` varchar(10) NOT NULL DEFAULT '待审核' COMMENT '待审核/已生效/已驳回',
  `review_by` bigint NULL DEFAULT NULL COMMENT '审核人（院长）',
  `review_at` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `remark` varchar(500) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_level_change_elder` (`elder_id`),
  INDEX `idx_level_change_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='照护等级变更申请表';

-- 1.6 家属关系与授权
CREATE TABLE IF NOT EXISTS `family_contact` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人ID',
  `user_id` bigint NULL DEFAULT NULL COMMENT '家属账号 sys_user.id（可空=未开通）',
  `contact_name` varchar(50) NOT NULL COMMENT '家属姓名',
  `relation` varchar(20) NULL DEFAULT NULL COMMENT '关系',
  `phone` varchar(20) NULL DEFAULT NULL COMMENT '联系电话',
  `is_primary` tinyint NOT NULL DEFAULT 0 COMMENT '是否主要联系人',
  `auth_scope` varchar(20) NOT NULL DEFAULT '档案基本' COMMENT '档案基本/含护理记录/含费用/全部',
  `auth_status` varchar(20) NOT NULL DEFAULT '待生效' COMMENT '待生效/有效/已撤销/已过期',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '授权生效时间',
  `expire_time` datetime NULL DEFAULT NULL COMMENT '授权失效时间',
  `remark` varchar(255) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_family_elder` (`elder_id`),
  INDEX `idx_family_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='家属关系与授权表';

-- 1.7 用药档案（A-03/A-05 输入来源，非处方模块）
CREATE TABLE IF NOT EXISTS `medication` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人ID',
  `drug_name` varchar(100) NOT NULL COMMENT '药品名称',
  `dosage` varchar(50) NULL DEFAULT NULL COMMENT '剂量',
  `usage_desc` varchar(100) NULL DEFAULT NULL COMMENT '用法用量',
  `frequency` varchar(50) NULL DEFAULT NULL COMMENT '频次',
  `source` varchar(20) NULL DEFAULT NULL COMMENT '医生处嘱/家属告知/自备药',
  `start_date` date NULL DEFAULT NULL COMMENT '开始日期',
  `stop_date` date NULL DEFAULT NULL COMMENT '停止日期',
  `status` varchar(10) NOT NULL DEFAULT '使用中' COMMENT '使用中/已停',
  `record_by` bigint NULL DEFAULT NULL COMMENT '登记人',
  `remark` varchar(255) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_medication_elder` (`elder_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用药档案表';

-- ============================================================
-- 二、入住床位（F2-01/02/03/04）
-- ============================================================

-- 2.1 房间表（迁移 §2）
CREATE TABLE IF NOT EXISTS `room` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `room_no` varchar(20) NOT NULL COMMENT '归一后房号（LPAD 3 位）',
  `floor_no` int NOT NULL COMMENT '楼层',
  `room_type` varchar(20) NOT NULL DEFAULT '多人间' COMMENT '单人间/双人间/多人间',
  `bed_count` int NOT NULL DEFAULT 0 COMMENT '床位数',
  `orientation` varchar(20) NULL DEFAULT NULL COMMENT '朝向',
  `status` varchar(10) NOT NULL DEFAULT '可用' COMMENT '可用/维修/停用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_room_no` (`room_no`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='房间信息表';

-- 2.2 员工主数据（供任务派发、评估人/审核人引用）
CREATE TABLE IF NOT EXISTS `staff` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `staff_no` varchar(32) NOT NULL COMMENT '员工编号',
  `name` varchar(50) NOT NULL COMMENT '姓名',
  `gender` varchar(10) NULL DEFAULT NULL COMMENT '性别',
  `role_type` varchar(20) NULL DEFAULT NULL COMMENT '护理员/护士/社工/管理',
  `cert_level` varchar(50) NULL DEFAULT NULL COMMENT '资质等级',
  `phone` varchar(20) NULL DEFAULT NULL COMMENT '联系电话',
  `unit_id` bigint NULL DEFAULT NULL COMMENT '所属护理单元 nurse_area.id',
  `login_user_id` bigint NULL DEFAULT NULL COMMENT '关联账号 sys_user.id',
  `status` varchar(10) NOT NULL DEFAULT '在职' COMMENT '在职/离职',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_staff_no` (`staff_no`, `deleted`),
  INDEX `idx_staff_unit` (`unit_id`),
  INDEX `idx_staff_user` (`login_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='员工主数据表';

-- 2.3 床位扩展（room_id/bed_type）
CALL p_add_column('bed', 'room_id', "bigint NULL DEFAULT NULL COMMENT '房间ID room.id'");
CALL p_add_column('bed', 'bed_type', "varchar(20) NULL DEFAULT '普通床' COMMENT '普通床/护理床'");
CALL p_add_index('bed', 'fk_bed_room', 'INDEX `fk_bed_room` (`room_id`)');

-- 2.4 入住/退住扩展
CALL p_add_column('check_in', 'checkin_type', "varchar(10) NULL DEFAULT '长期' COMMENT '长期/短期/试住'");
CALL p_add_column('check_in', 'care_level', "varchar(10) NULL DEFAULT NULL COMMENT '入住时照护等级'");
CALL p_add_column('check_out', 'transfer_target', "varchar(50) NULL DEFAULT NULL COMMENT '转介去向'");
CALL p_add_column('check_out', 'discharge_summary', "varchar(500) NULL DEFAULT NULL COMMENT '离院小结'");

-- 2.5 床位变更历史（床位状态唯一写入口）
CREATE TABLE IF NOT EXISTS `bed_change_record` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `bed_id` bigint NULL DEFAULT NULL COMMENT '涉及床位 bed.id',
  `elder_id` bigint NULL DEFAULT NULL COMMENT '老人ID',
  `change_type` varchar(20) NOT NULL COMMENT '入住占用/调床/退住释放/转介',
  `from_bed_id` bigint NULL DEFAULT NULL COMMENT '原床位',
  `to_bed_id` bigint NULL DEFAULT NULL COMMENT '目标床位',
  `reason` varchar(255) NULL DEFAULT NULL COMMENT '变更原因',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人 sys_user.id',
  `change_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '变更时间',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_bed_change_bed` (`bed_id`),
  INDEX `idx_bed_change_elder` (`elder_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='床位变更记录表';

-- 2.6 入住风险评估（AI 结果 + 人工确认）
CREATE TABLE IF NOT EXISTS `admission_risk` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `elder_id` bigint NOT NULL COMMENT '老人ID',
  `risk_level` varchar(10) NULL DEFAULT NULL COMMENT '风险等级',
  `risk_reasons` text NULL COMMENT '风险原因',
  `care_points` text NULL COMMENT '照护要点',
  `missing_info` text NULL COMMENT '信息缺口',
  `ai_model_version` varchar(50) NULL DEFAULT NULL COMMENT 'AI 模型版本',
  `confirm_by` bigint NULL DEFAULT NULL COMMENT '确认人（护理主管/医生）',
  `confirm_at` datetime NULL DEFAULT NULL COMMENT '确认时间',
  `review_at` datetime NULL DEFAULT NULL COMMENT '复评时间',
  `remark` varchar(500) NULL DEFAULT NULL,
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_admission_risk_elder` (`elder_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='入住风险评估表';

-- 2.7 床位迁移冲突登记表（MIGRATION §1）
CREATE TABLE IF NOT EXISTS `bed_migration_conflict` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `bed_id` bigint NULL DEFAULT NULL COMMENT '涉及床位',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '涉及客户',
  `conflict_type` varchar(40) NOT NULL COMMENT '占用无入住/入住无占用/脏cid/枚举/room_no漂移',
  `db_value` varchar(255) NULL DEFAULT NULL COMMENT '迁移前库内值',
  `computed_value` varchar(255) NULL DEFAULT NULL COMMENT '按事实源重算值',
  `suggestion` varchar(255) NULL DEFAULT NULL COMMENT '脚本建议处置',
  `resolved` tinyint NOT NULL DEFAULT 0 COMMENT '0 待人工确认 1 已处置',
  `resolved_by` varchar(50) NULL DEFAULT NULL,
  `resolved_at` datetime NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_conflict_resolved` (`resolved`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='床位迁移冲突登记表';

-- 2.8 由存量 bed 去重生成 room（仅补缺失房号，不覆盖人工维护结果）
INSERT INTO `room` (`room_no`, `floor_no`, `room_type`, `bed_count`, `status`, `create_time`, `update_time`, `deleted`)
SELECT t.`room_no`,
       CASE WHEN LEFT(t.`room_no`, 1) = '0'
            THEN 1 ELSE CAST(LEFT(t.`room_no`, 1) AS UNSIGNED) END AS floor_no,
       CASE t.`bed_cnt` WHEN 1 THEN '单人间' WHEN 2 THEN '双人间' ELSE '多人间' END AS room_type,
       t.`bed_cnt` AS bed_count,
       CASE WHEN t.`max_status` IN ('维修中', '维修') THEN '维修' ELSE '可用' END AS status,
       NOW(), NOW(), 0
FROM (
  SELECT LPAD(b.`room_no`, 3, '0') AS room_no,
         COUNT(*) AS bed_cnt,
         MAX(b.`status`) AS max_status
  FROM `bed` b
  WHERE b.`deleted` = 0 AND b.`room_no` REGEXP '^[0-9]+$'
  GROUP BY LPAD(b.`room_no`, 3, '0')
) t
WHERE NOT EXISTS (SELECT 1 FROM `room` r
                  WHERE r.`room_no` = t.`room_no` AND r.`deleted` = 0);

-- 2.9 bed.room_id 回填
UPDATE `bed` b
JOIN `room` r ON r.`room_no` = LPAD(b.`room_no`, 3, '0') AND r.`deleted` = 0
SET b.`room_id` = r.`id`
WHERE b.`deleted` = 0 AND b.`room_id` IS NULL;

-- 2.10 bed.status 枚举归一（先扩后收窄，避免写入失败）
ALTER TABLE `bed` MODIFY COLUMN `status` ENUM('空闲','已入住','维修中','占用','预留','维修')
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '空闲' COMMENT '状态';
UPDATE `bed` SET `status` = '占用' WHERE `status` = '已入住';
UPDATE `bed` SET `status` = '维修' WHERE `status` = '维修中';
ALTER TABLE `bed` MODIFY COLUMN `status` ENUM('空闲','占用','预留','维修')
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '空闲' COMMENT '状态：空闲/占用/预留/维修';

-- 2.11 事实源视图（在住占用 = 有效 check_in 且无更晚有效 check_out）
CREATE OR REPLACE VIEW `v_open_occupancy` AS
SELECT c.`customer_id`, c.`bed_id`
FROM `check_in` c
WHERE c.`deleted` = 0
  AND NOT EXISTS (
    SELECT 1 FROM `check_out` o
    WHERE o.`deleted` = 0
      AND o.`customer_id` = c.`customer_id`
      AND o.`checkout_date` >= c.`check_in_date`
  );

-- 2.12 差异登记（只登记，不自动改写 bed 占用列，按 MIGRATION §5 人工处置）
INSERT INTO `bed_migration_conflict`
  (`bed_id`, `customer_id`, `conflict_type`, `db_value`, `computed_value`, `suggestion`)
SELECT b.`id`,
       b.`customer_id`,
       CASE WHEN b.`status` = '占用' AND oc.`customer_id` IS NULL THEN '占用无入住'
            WHEN b.`status` <> '占用' AND oc.`customer_id` IS NOT NULL THEN '入住无占用'
            WHEN b.`customer_id` IS NOT NULL AND b.`customer_id` <> oc.`customer_id` THEN '脏cid'
            ELSE '枚举/room_no' END,
       CONCAT(b.`status`, '/cid=', IFNULL(b.`customer_id`, 'NULL')),
       CONCAT(IF(oc.`customer_id` IS NULL, '空闲', '占用'), '/cid=', IFNULL(oc.`customer_id`, 'NULL')),
       '按事实源人工处置'
FROM `bed` b
LEFT JOIN (SELECT `bed_id`, MAX(`customer_id`) AS `customer_id` FROM `v_open_occupancy` GROUP BY `bed_id`) oc
       ON oc.`bed_id` = b.`id`
WHERE b.`deleted` = 0
  AND (b.`status` = '占用' AND oc.`customer_id` IS NULL
    OR b.`status` <> '占用' AND oc.`customer_id` IS NOT NULL
    OR b.`customer_id` IS NOT NULL AND b.`customer_id` <> oc.`customer_id`)
  AND NOT EXISTS (
    SELECT 1 FROM `bed_migration_conflict` c
    WHERE c.`bed_id` = b.`id` AND c.`resolved` = 0
  );

-- 2.13 事实源对账（幂等）：以有效 check_in 为准重算床位占用与客户在住标记
-- 口径：同一老人存在多条有效入住时，取最近一条为当前占用床位
DROP TEMPORARY TABLE IF EXISTS `tmp_occ`;
CREATE TEMPORARY TABLE `tmp_occ` AS
SELECT t.`bed_id`, t.`customer_id`
FROM (
  SELECT c.`bed_id`, c.`customer_id`,
         ROW_NUMBER() OVER (PARTITION BY c.`customer_id` ORDER BY c.`check_in_date` DESC, c.`id` DESC) AS rn
  FROM `check_in` c
  WHERE c.`deleted` = 0
    AND NOT EXISTS (
      SELECT 1 FROM `check_out` o
      WHERE o.`deleted` = 0
        AND o.`customer_id` = c.`customer_id`
        AND o.`checkout_date` >= c.`check_in_date`
    )
) t
WHERE t.rn = 1;

-- 待处置差异快照（仅取维修以外、需要改写的床位）
DROP TEMPORARY TABLE IF EXISTS `tmp_bed_fix`;
CREATE TEMPORARY TABLE `tmp_bed_fix` AS
SELECT b.`id` AS `bed_id`, b.`customer_id` AS `old_cid`, b.`status` AS `old_status`, t.`customer_id` AS `new_cid`
FROM `bed` b
LEFT JOIN `tmp_occ` t ON t.`bed_id` = b.`id`
WHERE b.`deleted` = 0
  AND b.`status` <> '维修'
  AND (
    (b.`status` = '占用' AND t.`customer_id` IS NULL)
    OR (t.`customer_id` IS NOT NULL AND b.`status` <> '占用')
    OR (t.`customer_id` IS NOT NULL AND b.`customer_id` <> t.`customer_id`)
  );

-- 变更留痕
INSERT INTO `bed_change_record` (`bed_id`, `elder_id`, `change_type`, `reason`, `operator_id`, `change_time`)
SELECT f.`bed_id`,
       COALESCE(f.`new_cid`, f.`old_cid`),
       CASE WHEN f.`new_cid` IS NULL THEN '退住释放' ELSE '入住占用' END,
       CONCAT('阶段1事实源对账：', f.`old_status`, '/cid=', IFNULL(f.`old_cid`, 'NULL'),
              ' -> ', IF(f.`new_cid` IS NULL, '空闲', '占用'), '/cid=', IFNULL(f.`new_cid`, 'NULL')),
       NULL, NOW()
FROM `tmp_bed_fix` f
WHERE NOT EXISTS (
  SELECT 1 FROM `bed_change_record` r
  WHERE r.`bed_id` = f.`bed_id` AND r.`change_type` = CASE WHEN f.`new_cid` IS NULL THEN '退住释放' ELSE '入住占用' END
    AND r.`change_time` >= NOW() - INTERVAL 1 MINUTE
);

-- 释放无有效入住的占用床位
UPDATE `bed` b
SET b.`status` = '空闲', b.`customer_id` = NULL
WHERE b.`deleted` = 0 AND b.`status` = '占用'
  AND NOT EXISTS (SELECT 1 FROM `tmp_occ` t WHERE t.`bed_id` = b.`id`);

-- 写入有效入住对应的占用床位
UPDATE `bed` b
JOIN `tmp_occ` t ON t.`bed_id` = b.`id`
SET b.`status` = '占用', b.`customer_id` = t.`customer_id`
WHERE b.`deleted` = 0 AND b.`status` <> '维修';

-- 客户在住标记与状态同步
UPDATE `customer` c
SET c.`checked_in` = CASE WHEN EXISTS (SELECT 1 FROM `tmp_occ` t WHERE t.`customer_id` = c.`id`) THEN 1 ELSE 0 END
WHERE c.`deleted` = 0;

UPDATE `customer` c
SET c.`status` = '退住'
WHERE c.`deleted` = 0 AND c.`checked_in` = 0 AND c.`status` = '在住';

UPDATE `customer` c
SET c.`status` = '在住'
WHERE c.`deleted` = 0 AND c.`checked_in` = 1 AND c.`status` = '退住';

-- 已处置的差异登记为已解决（保留原始记录供追溯）
UPDATE `bed_migration_conflict` cf
SET cf.`resolved` = 1,
    cf.`resolved_by` = 'system:fact-source',
    cf.`resolved_at` = NOW(),
    cf.`suggestion` = CONCAT(IFNULL(cf.`suggestion`, ''), ' | 已按事实源自动对账')
WHERE cf.`resolved` = 0
  AND cf.`bed_id` IN (SELECT f.`bed_id` FROM `tmp_bed_fix` f);

DROP TEMPORARY TABLE IF EXISTS `tmp_bed_fix`;
DROP TEMPORARY TABLE IF EXISTS `tmp_occ`;

-- ============================================================
-- 三、费用基础（F6-01/02/03）
-- ============================================================
CREATE TABLE IF NOT EXISTS `fee_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `item_name` varchar(50) NOT NULL COMMENT '收费项目名称',
  `fee_type` varchar(20) NOT NULL COMMENT '床位费/护理费/餐费/代办费/押金',
  `billing_unit` varchar(20) NULL DEFAULT NULL COMMENT '计价单位',
  `enabled` tinyint NOT NULL DEFAULT 1 COMMENT '是否启用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_fee_item_type` (`fee_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='收费项目表';

CREATE TABLE IF NOT EXISTS `fee_rule` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `fee_item_id` bigint NOT NULL COMMENT '收费项目 fee_item.id',
  `price` decimal(10,2) NOT NULL COMMENT '单价',
  `billing_mode` varchar(10) NOT NULL DEFAULT '月' COMMENT '月/天/次',
  `effective_date` date NULL DEFAULT NULL COMMENT '生效日期',
  `expire_date` date NULL DEFAULT NULL COMMENT '失效日期',
  `version` int NOT NULL DEFAULT 1 COMMENT '版本号（保留历史）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_fee_rule_item` (`fee_item_id`),
  INDEX `idx_fee_rule_effective` (`effective_date`, `expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='计费规则表';

CREATE TABLE IF NOT EXISTS `fee_bill` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `bill_no` varchar(32) NOT NULL COMMENT '账单编号',
  `elder_id` bigint NOT NULL COMMENT '老人ID',
  `bill_month` char(7) NOT NULL COMMENT '账期 yyyy-MM',
  `total_amount` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT '应收总额',
  `paid_amount` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT '已缴金额',
  `unpaid_amount` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT '未缴金额',
  `status` varchar(20) NOT NULL DEFAULT '待发布' COMMENT '待生成/待发布/待支付/部分支付/已支付/已关闭',
  `published_at` datetime NULL DEFAULT NULL COMMENT '发布时间',
  `publish_by` bigint NULL DEFAULT NULL COMMENT '发布人',
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_fee_bill_no` (`bill_no`, `deleted`),
  UNIQUE INDEX `uk_fee_bill_elder_month` (`elder_id`, `bill_month`, `deleted`),
  INDEX `idx_fee_bill_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='月度账单表';

CREATE TABLE IF NOT EXISTS `fee_bill_detail` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `bill_id` bigint NOT NULL COMMENT '账单ID fee_bill.id',
  `fee_item_id` bigint NULL DEFAULT NULL COMMENT '收费项目ID',
  `qty` decimal(10,2) NOT NULL DEFAULT 1.00 COMMENT '数量',
  `unit_price` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT '单价',
  `amount` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT '金额',
  `source_desc` varchar(255) NULL DEFAULT NULL COMMENT '业务来源说明',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_fee_detail_bill` (`bill_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='账单明细表';

CREATE TABLE IF NOT EXISTS `fee_payment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `bill_id` bigint NOT NULL COMMENT '账单ID',
  `amount` decimal(10,2) NOT NULL COMMENT '缴费金额',
  `pay_time` datetime NULL DEFAULT NULL COMMENT '缴费时间',
  `pay_method` varchar(20) NULL DEFAULT NULL COMMENT '现金/银行卡/微信/支付宝/转账',
  `txn_no` varchar(64) NOT NULL COMMENT '交易流水号（幂等键）',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '经办人',
  `voucher_no` varchar(32) NULL DEFAULT NULL COMMENT '凭证号',
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_fee_payment_txn` (`txn_no`),
  INDEX `idx_fee_payment_bill` (`bill_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='缴费记录表';

CREATE TABLE IF NOT EXISTS `fee_reduction` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `bill_id` bigint NOT NULL COMMENT '账单ID',
  `applicant` varchar(50) NULL DEFAULT NULL COMMENT '申请人（家属/财务）',
  `reason` varchar(500) NULL DEFAULT NULL COMMENT '减免/分期原因',
  `amount` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT '减免金额',
  `status` varchar(10) NOT NULL DEFAULT '待审批' COMMENT '待审批/已批准/已驳回',
  `review_by` bigint NULL DEFAULT NULL COMMENT '审批人（院长）',
  `review_at` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `before_amount` decimal(10,2) NULL DEFAULT NULL COMMENT '变更前金额',
  `after_amount` decimal(10,2) NULL DEFAULT NULL COMMENT '变更后金额',
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_fee_reduction_bill` (`bill_id`),
  INDEX `idx_fee_reduction_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='费用减免申请表';

-- ============================================================
-- 四、RBAC（决策 ④A）
-- ============================================================
CREATE TABLE IF NOT EXISTS `sys_role` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `role_code` varchar(30) NOT NULL COMMENT '角色编码 R_ADMIN/R_SUPERVISOR/R_NURSE_MANAGER/R_CAREGIVER/R_SOCIAL_WORKER/R_FAMILY/R_FINANCE',
  `role_name` varchar(50) NOT NULL COMMENT '角色名称',
  `data_scope` varchar(10) NOT NULL DEFAULT 'SELF' COMMENT 'ALL/ORG/UNIT/SELF',
  `remark` varchar(255) NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_role_code` (`role_code`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色表';

CREATE TABLE IF NOT EXISTS `sys_menu` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `parent_id` bigint NOT NULL DEFAULT 0 COMMENT '父菜单ID',
  `menu_name` varchar(50) NOT NULL COMMENT '菜单名称',
  `path` varchar(100) NULL DEFAULT NULL COMMENT '前端路由路径',
  `permission` varchar(100) NULL DEFAULT NULL COMMENT '权限标识',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_menu_parent` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='菜单权限表';

CREATE TABLE IF NOT EXISTS `user_role` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '账号 sys_user.id',
  `role_id` bigint NOT NULL COMMENT '角色 sys_role.id',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_user_role` (`user_id`, `role_id`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户角色关联表';

CREATE TABLE IF NOT EXISTS `role_menu` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `role_id` bigint NOT NULL COMMENT '角色 sys_role.id',
  `menu_id` bigint NOT NULL COMMENT '菜单 sys_menu.id',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_role_menu` (`role_id`, `menu_id`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色菜单关联表';

-- 4.1 角色种子
INSERT INTO `sys_role` (`id`, `role_code`, `role_name`, `data_scope`, `remark`) VALUES
  (1, 'R_ADMIN', '系统管理员', 'ALL', '系统配置与账号管理'),
  (2, 'R_SUPERVISOR', '院长', 'ORG', '全模块查看与审核（照护等级/护理计划/减免）'),
  (3, 'R_NURSE_MANAGER', '护理主管', 'UNIT', '本护理单元业务管理'),
  (4, 'R_CAREGIVER', '护理员', 'SELF', '本人护理任务与记录'),
  (5, 'R_SOCIAL_WORKER', '社工', 'ORG', '活动与家属服务'),
  (6, 'R_FAMILY', '家属', 'SELF', '仅授权老人范围内只读'),
  (7, 'R_FINANCE', '财务', 'ORG', '账单与收缴')
ON DUPLICATE KEY UPDATE `role_name` = VALUES(`role_name`), `data_scope` = VALUES(`data_scope`);

-- 4.2 菜单种子
INSERT INTO `sys_menu` (`id`, `parent_id`, `menu_name`, `path`, `permission`, `sort`) VALUES
  (1,  0,  '仪表盘',       '/dashboard',          'dashboard:view',      5),
  (10, 0,  '老人档案',     '/customers',          'customer:view',       10),
  (11, 10, '能力评估',     '/assessments',        'assessment:view',     11),
  (12, 10, '照护等级变更', '/care-level-changes', 'care-level:review',   12),
  (13, 10, '家属授权',     '/family-contacts',    'family:manage',       13),
  (14, 10, '用药档案',     '/medications',        'medication:view',     14),
  (20, 0,  '入住床位',     '/beds',               'bed:view',            20),
  (21, 20, '房间管理',     '/rooms',              'room:manage',         21),
  (22, 20, '入住风险评估', '/admission-risks',    'admission-risk:view', 22),
  (23, 20, '床位变更记录', '/bed-changes',        'bed:change',          23),
  (30, 0,  '护理服务',     '/nursing-records',    'nursing:view',        30),
  (40, 0,  '膳食管理',     '/meals',              'meal:view',           40),
  (50, 0,  '费用管理',     '/fee-items',          'fee:view',            50),
  (51, 50, '计费规则',     '/fee-rules',          'fee-rule:manage',     51),
  (52, 50, '月度账单',     '/fee-bills',          'fee-bill:manage',     52),
  (53, 50, '缴费记录',     '/fee-payments',       'fee-payment:manage',  53),
  (54, 50, '费用减免',     '/fee-reductions',     'fee-reduction:review',54),
  (60, 0,  '系统管理',     '/users',              'user:view',           90),
  (61, 60, '员工管理',     '/staffs',             'staff:manage',        91),
  (62, 60, '角色权限',     '/roles',              'role:manage',         92)
ON DUPLICATE KEY UPDATE `menu_name` = VALUES(`menu_name`), `path` = VALUES(`path`),
  `permission` = VALUES(`permission`), `sort` = VALUES(`sort`);

-- 4.3 角色 ↔ 菜单
INSERT IGNORE INTO `role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id` FROM `sys_role` r CROSS JOIN `sys_menu` m
WHERE r.`role_code` = 'R_ADMIN';

INSERT IGNORE INTO `role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id` FROM `sys_role` r CROSS JOIN `sys_menu` m
WHERE r.`role_code` = 'R_SUPERVISOR'
  AND m.`id` IN (1,10,11,12,13,14,20,21,22,23,30,40,50,51,52,53,54,60,61,62);

INSERT IGNORE INTO `role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id` FROM `sys_role` r CROSS JOIN `sys_menu` m
WHERE r.`role_code` = 'R_NURSE_MANAGER'
  AND m.`id` IN (1,10,11,12,13,14,20,21,22,23,30,40);

INSERT IGNORE INTO `role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id` FROM `sys_role` r CROSS JOIN `sys_menu` m
WHERE r.`role_code` = 'R_CAREGIVER'
  AND m.`id` IN (1,30,40);

INSERT IGNORE INTO `role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id` FROM `sys_role` r CROSS JOIN `sys_menu` m
WHERE r.`role_code` = 'R_SOCIAL_WORKER'
  AND m.`id` IN (1,10,13,40);

INSERT IGNORE INTO `role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id` FROM `sys_role` r CROSS JOIN `sys_menu` m
WHERE r.`role_code` = 'R_FAMILY'
  AND m.`id` IN (1,10,50,52);

INSERT IGNORE INTO `role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id` FROM `sys_role` r CROSS JOIN `sys_menu` m
WHERE r.`role_code` = 'R_FINANCE'
  AND m.`id` IN (1,10,50,51,52,53,54);

-- 4.4 存量账号回填 user_role（sys_user.role 保留为主角色缓存）
INSERT IGNORE INTO `user_role` (`user_id`, `role_id`, `create_time`, `update_time`, `deleted`)
SELECT u.`id`, r.`id`, NOW(), NOW(), 0
FROM `sys_user` u
JOIN `sys_role` r ON r.`role_code` = CASE u.`role`
    WHEN 'ROLE_ADMIN'   THEN 'R_ADMIN'
    WHEN 'ROLE_MANAGER' THEN 'R_NURSE_MANAGER'
    WHEN 'ROLE_NURSE'   THEN 'R_CAREGIVER'
    ELSE 'R_FAMILY' END
WHERE u.`deleted` = 0;

-- 4.5 员工主数据回填（护理/管理类账号建立 staff 档案）
INSERT INTO `staff` (`staff_no`, `name`, `gender`, `role_type`, `phone`, `status`, `login_user_id`, `create_time`, `update_time`, `deleted`)
SELECT CONCAT('S', LPAD(u.`id`, 4, '0')), u.`name`, u.`gender`,
       CASE u.`role` WHEN 'ROLE_NURSE' THEN '护理员' WHEN 'ROLE_MANAGER' THEN '护士' ELSE '管理' END,
       u.`phone`, '在职', u.`id`, NOW(), NOW(), 0
FROM `sys_user` u
WHERE u.`deleted` = 0
  AND u.`role` IN ('ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE')
  AND NOT EXISTS (SELECT 1 FROM `staff` s WHERE s.`login_user_id` = u.`id` AND s.`deleted` = 0);

-- ============================================================
-- 4.5 老人档案 / 费用管理 演示种子数据（关联现有 customer 老人）
-- 说明：新建库首次初始化时灌入，便于各功能页有可展示的演示数据。
-- 依赖：customer(老人)、staff、sys_user 已由 03 脚本或上方 staff 段创建。
-- ============================================================

-- ---- 能力评估（主表 + 明细）----
INSERT INTO `ability_assessment`
  (`elder_id`, `assessment_type`, `assess_time`, `assessor_id`, `adl_score`, `cog_score`, `emo_score`,
   `total_score`, `suggested_level`, `audit_status`, `audit_by`, `audit_at`, `remark`, `deleted`)
SELECT 1, '入院评估', '2026-06-10 09:30:00', 3, 30.0, 12.0, 8.0, 50.0, '介护一级', '已生效', 2, '2026-06-10 15:00:00', '入院初期综合评估，建议介护一级照护', 0
WHERE NOT EXISTS (SELECT 1 FROM `ability_assessment` a WHERE a.elder_id = 1 AND a.deleted = 0);
INSERT INTO `ability_assessment`
  (`elder_id`, `assessment_type`, `assess_time`, `assessor_id`, `adl_score`, `cog_score`, `emo_score`,
   `total_score`, `suggested_level`, `audit_status`, `remark`, `deleted`)
SELECT 3, '定期评估', '2026-09-05 10:00:00', 4, 40.0, 15.0, 6.0, 61.0, '介助二级', '已生效', '季度定期评估，状态稳定', 0
WHERE NOT EXISTS (SELECT 1 FROM `ability_assessment` a WHERE a.elder_id = 3 AND a.deleted = 0);
INSERT INTO `ability_assessment`
  (`elder_id`, `assessment_type`, `assess_time`, `assessor_id`, `adl_score`, `cog_score`, `emo_score`,
   `total_score`, `suggested_level`, `audit_status`, `remark`, `deleted`)
SELECT 5, '变更评估', '2026-11-15 14:20:00', 5, 20.0, 10.0, 5.0, 35.0, '介护二级', '待审核', '近月跌倒两次，建议上调照护等级', 0
WHERE NOT EXISTS (SELECT 1 FROM `ability_assessment` a WHERE a.elder_id = 5 AND a.deleted = 0);

INSERT INTO `ability_assessment_item` (`assessment_id`, `dimension`, `item_name`, `score`, `max_score`, `remark`, `deleted`)
SELECT a.id, 'ADL', '进食', 5.0, 5.0, NULL, 0
FROM `ability_assessment` a WHERE a.elder_id = 1 AND a.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `ability_assessment_item` i WHERE i.assessment_id = a.id AND i.deleted = 0);
INSERT INTO `ability_assessment_item` (`assessment_id`, `dimension`, `item_name`, `score`, `max_score`, `remark`, `deleted`)
SELECT a.id, 'ADL', '洗澡', 2.0, 4.0, '需协助', 0
FROM `ability_assessment` a WHERE a.elder_id = 1 AND a.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `ability_assessment_item` i WHERE i.assessment_id = a.id AND i.item_name = '洗澡' AND i.deleted = 0);
INSERT INTO `ability_assessment_item` (`assessment_id`, `dimension`, `item_name`, `score`, `max_score`, `remark`, `deleted`)
SELECT a.id, '认知', '定向力', 12.0, 15.0, NULL, 0
FROM `ability_assessment` a WHERE a.elder_id = 1 AND a.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `ability_assessment_item` i WHERE i.assessment_id = a.id AND i.item_name = '定向力' AND i.deleted = 0);
INSERT INTO `ability_assessment_item` (`assessment_id`, `dimension`, `item_name`, `score`, `max_score`, `remark`, `deleted`)
SELECT a.id, '情绪', '焦虑量表', 8.0, 10.0, NULL, 0
FROM `ability_assessment` a WHERE a.elder_id = 1 AND a.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `ability_assessment_item` i WHERE i.assessment_id = a.id AND i.item_name = '焦虑量表' AND i.deleted = 0);

-- ---- 照护等级变更（依据评估3）----
INSERT INTO `care_level_change`
  (`elder_id`, `from_level`, `to_level`, `reason`, `evidence_id`, `apply_by`, `apply_time`, `status`, `review_by`, `review_at`, `remark`, `deleted`)
SELECT 3, '介助二级', '介护一级', '日常活动能力下降，需加强看护', a.id, 4, '2026-11-16 09:00:00', '已生效', 2, '2026-11-18 11:00:00', '院长已审核同意', 0
FROM `ability_assessment` a
WHERE a.elder_id = 5 AND a.assessment_type = '变更评估' AND a.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `care_level_change` l WHERE l.elder_id = 3 AND l.deleted = 0);
INSERT INTO `care_level_change`
  (`elder_id`, `from_level`, `to_level`, `reason`, `evidence_id`, `apply_by`, `apply_time`, `status`, `remark`, `deleted`)
SELECT 5, '自理', '介护二级', '近月跌倒两次', a.id, 5, '2026-11-15 15:00:00', '待审核', '待院长审核', 0
FROM `ability_assessment` a
WHERE a.elder_id = 5 AND a.assessment_type = '变更评估' AND a.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `care_level_change` l WHERE l.elder_id = 5 AND l.deleted = 0);

-- ---- 家属授权 ----
INSERT INTO `family_contact`
  (`elder_id`, `user_id`, `contact_name`, `relation`, `phone`, `is_primary`, `auth_scope`, `auth_status`, `effective_time`, `expire_time`, `remark`, `deleted`)
SELECT 1, 1, '张明', '儿子', '13700001111', 1, '全部', '有效', '2026-06-10 00:00:00', '2027-06-10 00:00:00', '主要联系人，可查看全部档案', 0
WHERE NOT EXISTS (SELECT 1 FROM `family_contact` f WHERE f.elder_id = 1 AND f.deleted = 0);
INSERT INTO `family_contact`
  (`elder_id`, `user_id`, `contact_name`, `relation`, `phone`, `is_primary`, `auth_scope`, `auth_status`, `effective_time`, `expire_time`, `remark`, `deleted`)
SELECT 3, 3, '王芳', '女儿', '13700002222', 1, '含护理记录', '有效', '2026-09-05 00:00:00', '2027-09-05 00:00:00', NULL, 0
WHERE NOT EXISTS (SELECT 1 FROM `family_contact` f WHERE f.elder_id = 3 AND f.deleted = 0);
INSERT INTO `family_contact`
  (`elder_id`, `user_id`, `contact_name`, `relation`, `phone`, `is_primary`, `auth_scope`, `auth_status`, `remark`, `deleted`)
SELECT 5, NULL, '孙涛', '儿子', '13700003333', 0, '档案基本', '待生效', '家属账号未开通', 0
WHERE NOT EXISTS (SELECT 1 FROM `family_contact` f WHERE f.elder_id = 5 AND f.deleted = 0);

-- ---- 用药档案 ----
INSERT INTO `medication` (`elder_id`, `drug_name`, `dosage`, `usage_desc`, `frequency`, `source`, `start_date`, `stop_date`, `status`, `record_by`, `remark`, `deleted`)
SELECT 1, '氨氯地平', '5mg', '口服', '每日1次', '医生处嘱', '2026-06-10', NULL, '使用中', 3, '降压', 0
WHERE NOT EXISTS (SELECT 1 FROM `medication` m WHERE m.elder_id = 1 AND m.drug_name = '氨氯地平' AND m.deleted = 0);
INSERT INTO `medication` (`elder_id`, `drug_name`, `dosage`, `usage_desc`, `frequency`, `source`, `start_date`, `stop_date`, `status`, `record_by`, `remark`, `deleted`)
SELECT 1, '阿托伐他汀', '20mg', '口服', '每日1次', '医生处嘱', '2026-06-10', NULL, '使用中', 3, '调脂', 0
WHERE NOT EXISTS (SELECT 1 FROM `medication` m WHERE m.elder_id = 1 AND m.drug_name = '阿托伐他汀' AND m.deleted = 0);
INSERT INTO `medication` (`elder_id`, `drug_name`, `dosage`, `usage_desc`, `frequency`, `source`, `start_date`, `stop_date`, `status`, `record_by`, `remark`, `deleted`)
SELECT 3, '奥司他韦', '75mg', '口服', '隔日1次', '医生处嘱', '2026-11-01', '2026-11-15', '已停', 4, '抗流感', 0
WHERE NOT EXISTS (SELECT 1 FROM `medication` m WHERE m.elder_id = 3 AND m.drug_name = '奥司他韦' AND m.deleted = 0);
INSERT INTO `medication` (`elder_id`, `drug_name`, `dosage`, `usage_desc`, `frequency`, `source`, `start_date`, `stop_date`, `status`, `record_by`, `remark`, `deleted`)
SELECT 5, '维生素D', '400IU', '口服', '每日1次', '自备药', '2026-10-01', NULL, '使用中', 5, '骨质疏松预防', 0
WHERE NOT EXISTS (SELECT 1 FROM `medication` m WHERE m.elder_id = 5 AND m.drug_name = '维生素D' AND m.deleted = 0);

-- ---- 费用：收费项目 ----
INSERT INTO `fee_item` (`item_name`, `fee_type`, `billing_unit`, `enabled`, `deleted`)
SELECT '标准单间床位费', '床位费', '元/月', 1, 0 WHERE NOT EXISTS (SELECT 1 FROM `fee_item` i WHERE i.item_name = '标准单间床位费' AND i.deleted = 0);
INSERT INTO `fee_item` (`item_name`, `fee_type`, `billing_unit`, `enabled`, `deleted`)
SELECT '护理服务费(介护一级)', '护理费', '元/月', 1, 0 WHERE NOT EXISTS (SELECT 1 FROM `fee_item` i WHERE i.item_name = '护理服务费(介护一级)' AND i.deleted = 0);
INSERT INTO `fee_item` (`item_name`, `fee_type`, `billing_unit`, `enabled`, `deleted`)
SELECT '营养餐费', '餐费', '元/月', 1, 0 WHERE NOT EXISTS (SELECT 1 FROM `fee_item` i WHERE i.item_name = '营养餐费' AND i.deleted = 0);
INSERT INTO `fee_item` (`item_name`, `fee_type`, `billing_unit`, `enabled`, `deleted`)
SELECT '代办服务(代购代办)', '代办费', '元/月', 1, 0 WHERE NOT EXISTS (SELECT 1 FROM `fee_item` i WHERE i.item_name = '代办服务(代购代办)' AND i.deleted = 0);
INSERT INTO `fee_item` (`item_name`, `fee_type`, `billing_unit`, `enabled`, `deleted`)
SELECT '入住押金', '押金', '元/次', 0, 0 WHERE NOT EXISTS (SELECT 1 FROM `fee_item` i WHERE i.item_name = '入住押金' AND i.deleted = 0);

-- ---- 费用：计费规则（2026-11 生效）----
INSERT INTO `fee_rule` (`fee_item_id`, `price`, `billing_mode`, `effective_date`, `expire_date`, `version`, `deleted`)
SELECT i.id, 2800.00, '月', '2026-11-01', '2026-11-30', 1, 0 FROM `fee_item` i WHERE i.item_name = '标准单间床位费' AND i.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `fee_rule` r WHERE r.fee_item_id = i.id AND r.deleted = 0);
INSERT INTO `fee_rule` (`fee_item_id`, `price`, `billing_mode`, `effective_date`, `expire_date`, `version`, `deleted`)
SELECT i.id, 1500.00, '月', '2026-11-01', '2026-11-30', 1, 0 FROM `fee_item` i WHERE i.item_name = '护理服务费(介护一级)' AND i.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `fee_rule` r WHERE r.fee_item_id = i.id AND r.deleted = 0);
INSERT INTO `fee_rule` (`fee_item_id`, `price`, `billing_mode`, `effective_date`, `expire_date`, `version`, `deleted`)
SELECT i.id, 600.00, '月', '2026-11-01', '2026-11-30', 1, 0 FROM `fee_item` i WHERE i.item_name = '营养餐费' AND i.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `fee_rule` r WHERE r.fee_item_id = i.id AND r.deleted = 0);
INSERT INTO `fee_rule` (`fee_item_id`, `price`, `billing_mode`, `effective_date`, `expire_date`, `version`, `deleted`)
SELECT i.id, 300.00, '月', '2026-11-01', '2026-11-30', 1, 0 FROM `fee_item` i WHERE i.item_name = '代办服务(代购代办)' AND i.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `fee_rule` r WHERE r.fee_item_id = i.id AND r.deleted = 0);

-- ---- 费用：月度账单（老人 1/3/5，2026-11）----
INSERT INTO `fee_bill`
  (`bill_no`, `elder_id`, `bill_month`, `total_amount`, `paid_amount`, `unpaid_amount`, `status`, `published_at`, `publish_by`, `deleted`)
SELECT 'B202611-ELDER01', 1, '2026-11', 4900.00, 4900.00, 0.00, '已支付', '2026-11-05 09:00:00', 3, 0
WHERE NOT EXISTS (SELECT 1 FROM `fee_bill` b WHERE b.elder_id = 1 AND b.bill_month = '2026-11' AND b.deleted = 0);
INSERT INTO `fee_bill`
  (`bill_no`, `elder_id`, `bill_month`, `total_amount`, `paid_amount`, `unpaid_amount`, `status`, `published_at`, `publish_by`, `deleted`)
SELECT 'B202611-ELDER03', 3, '2026-11', 4900.00, 2000.00, 2900.00, '部分支付', '2026-11-05 09:10:00', 3, 0
WHERE NOT EXISTS (SELECT 1 FROM `fee_bill` b WHERE b.elder_id = 3 AND b.bill_month = '2026-11' AND b.deleted = 0);
INSERT INTO `fee_bill`
  (`bill_no`, `elder_id`, `bill_month`, `total_amount`, `paid_amount`, `unpaid_amount`, `status`, `published_at`, `publish_by`, `deleted`)
SELECT 'B202611-ELDER05', 5, '2026-11', 4900.00, 0.00, 4900.00, '待支付', '2026-11-05 09:20:00', 3, 0
WHERE NOT EXISTS (SELECT 1 FROM `fee_bill` b WHERE b.elder_id = 5 AND b.bill_month = '2026-11' AND b.deleted = 0);

-- ---- 费用：账单明细（按 bill_no 关联）----
INSERT INTO `fee_bill_detail` (`bill_id`, `fee_item_id`, `qty`, `unit_price`, `amount`, `source_desc`, `deleted`)
SELECT b.id, i.id, 1, 2800.00, 2800.00, '标准单间床位费（月）', 0
FROM `fee_bill` b JOIN `fee_item` i ON i.item_name = '标准单间床位费'
WHERE b.bill_no = 'B202611-ELDER01'
  AND NOT EXISTS (SELECT 1 FROM `fee_bill_detail` d WHERE d.bill_id = b.id AND d.fee_item_id = i.id AND d.deleted = 0);
INSERT INTO `fee_bill_detail` (`bill_id`, `fee_item_id`, `qty`, `unit_price`, `amount`, `source_desc`, `deleted`)
SELECT b.id, i.id, 1, 1500.00, 1500.00, '护理服务费(介护一级)（月）', 0
FROM `fee_bill` b JOIN `fee_item` i ON i.item_name = '护理服务费(介护一级)'
WHERE b.bill_no = 'B202611-ELDER01'
  AND NOT EXISTS (SELECT 1 FROM `fee_bill_detail` d WHERE d.bill_id = b.id AND d.fee_item_id = i.id AND d.deleted = 0);
INSERT INTO `fee_bill_detail` (`bill_id`, `fee_item_id`, `qty`, `unit_price`, `amount`, `source_desc`, `deleted`)
SELECT b.id, i.id, 1, 600.00, 600.00, '营养餐费（月）', 0
FROM `fee_bill` b JOIN `fee_item` i ON i.item_name = '营养餐费'
WHERE b.bill_no IN ('B202611-ELDER01', 'B202611-ELDER03')
  AND NOT EXISTS (SELECT 1 FROM `fee_bill_detail` d WHERE d.bill_id = b.id AND d.fee_item_id = i.id AND d.deleted = 0);

-- ---- 费用：缴费记录 ----
INSERT INTO `fee_payment` (`bill_id`, `amount`, `pay_time`, `pay_method`, `txn_no`, `operator_id`, `voucher_no`, `deleted`)
SELECT b.id, 4900.00, '2026-11-08 10:00:00', '微信', 'TXN202611080001', 3, 'V001', 0
FROM `fee_bill` b WHERE b.bill_no = 'B202611-ELDER01'
  AND NOT EXISTS (SELECT 1 FROM `fee_payment` p WHERE p.bill_id = b.id AND p.txn_no = 'TXN202611080001' AND p.deleted = 0);
INSERT INTO `fee_payment` (`bill_id`, `amount`, `pay_time`, `pay_method`, `txn_no`, `operator_id`, `voucher_no`, `deleted`)
SELECT b.id, 2000.00, '2026-11-08 14:00:00', '银行卡', 'TXN202611080003', 4, 'V003', 0
FROM `fee_bill` b WHERE b.bill_no = 'B202611-ELDER03'
  AND NOT EXISTS (SELECT 1 FROM `fee_payment` p WHERE p.bill_id = b.id AND p.txn_no = 'TXN202611080003' AND p.deleted = 0);

-- ---- 费用：减免申请 ----
INSERT INTO `fee_reduction`
  (`bill_id`, `applicant`, `reason`, `amount`, `status`, `review_by`, `review_at`, `before_amount`, `after_amount`, `deleted`)
SELECT b.id, '孙永福家属', '经济困难，申请减免当月餐费', 600.00, '待审批', NULL, NULL, 4900.00, 4300.00, 0
FROM `fee_bill` b WHERE b.bill_no = 'B202611-ELDER05'
  AND NOT EXISTS (SELECT 1 FROM `fee_reduction` x WHERE x.bill_id = b.id AND x.deleted = 0);

-- ============================================================
-- 五、AI 审计 / 反馈 / 操作审计
-- ============================================================
CREATE TABLE IF NOT EXISTS `ai_result_log` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `feature_code` varchar(10) NOT NULL COMMENT 'A-01~A-05',
  `biz_type` varchar(30) NULL DEFAULT NULL COMMENT '业务类型',
  `biz_id` bigint NULL DEFAULT NULL COMMENT '业务ID',
  `input_snapshot` text NULL COMMENT '输入快照',
  `output` text NULL COMMENT 'AI 输出',
  `evidence` text NULL COMMENT '引用依据',
  `model_version` varchar(50) NULL DEFAULT NULL COMMENT '模型版本',
  `rule_version` varchar(50) NULL DEFAULT NULL COMMENT '规则版本',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '确认人',
  `confirm_status` varchar(20) NULL DEFAULT NULL COMMENT '确认状态',
  `confirm_at` datetime NULL DEFAULT NULL COMMENT '确认时间',
  `created_by` bigint NULL DEFAULT NULL,
  `updated_by` bigint NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_ai_log_feature` (`feature_code`, `biz_type`, `biz_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='AI 结果审计表';

CREATE TABLE IF NOT EXISTS `ai_feedback` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `ai_result_log_id` bigint NOT NULL COMMENT 'AI 结果 ai_result_log.id',
  `feedback_type` varchar(20) NOT NULL COMMENT '有用/不准确/不适用',
  `comment` varchar(500) NULL DEFAULT NULL COMMENT '反馈说明',
  `feedback_by` bigint NULL DEFAULT NULL COMMENT '反馈人',
  `feedback_at` datetime NULL DEFAULT NULL COMMENT '反馈时间',
  `month` char(7) NULL DEFAULT NULL COMMENT '汇总月份 yyyy-MM',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_ai_feedback_log` (`ai_result_log_id`),
  INDEX `idx_ai_feedback_month` (`month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='AI 反馈表';

CREATE TABLE IF NOT EXISTS `audit_log` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `module` varchar(50) NULL DEFAULT NULL COMMENT '业务模块',
  `action` varchar(50) NULL DEFAULT NULL COMMENT '动作',
  `biz_type` varchar(30) NULL DEFAULT NULL COMMENT '业务类型',
  `biz_id` bigint NULL DEFAULT NULL COMMENT '业务ID',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人 sys_user.id',
  `operator_name` varchar(50) NULL DEFAULT NULL COMMENT '操作人姓名',
  `detail` text NULL COMMENT '操作明细',
  `ip` varchar(64) NULL DEFAULT NULL COMMENT '来源IP',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_audit_operator` (`operator_id`),
  INDEX `idx_audit_module` (`module`, `action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='关键业务操作审计日志';

-- 4.5 / 5.1 定时任务互斥锁兜底表（Redis 不可用时使用）
CREATE TABLE IF NOT EXISTS `sys_lock` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `lock_key` varchar(64) NOT NULL COMMENT '锁键',
  `locked_by` varchar(64) NULL DEFAULT NULL COMMENT '持有者',
  `locked_at` datetime NULL DEFAULT NULL COMMENT '加锁时间',
  `expire_at` datetime NULL DEFAULT NULL COMMENT '过期时间',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_sys_lock_key` (`lock_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='定时任务互斥锁表';

-- ============================================================
-- 六、迁移核对（输出应全为 0；非 0 表示需按 MIGRATION §5 人工处置）
-- ============================================================
SELECT '床位数与房间床位数不一致' AS check_item, COUNT(*) AS cnt
FROM (
  SELECT b.`id`, b.`room_id`, r.`bed_count`,
         (SELECT COUNT(*) FROM `bed` x WHERE x.`room_id` = b.`room_id` AND x.`deleted` = 0) AS actual
  FROM `bed` b LEFT JOIN `room` r ON r.`id` = b.`room_id`
  WHERE b.`deleted` = 0
) t
WHERE t.`room_id` IS NULL OR t.`actual` <> t.`bed_count`
UNION ALL
SELECT '未归属房间的在用床位', COUNT(*) FROM `bed` WHERE `deleted` = 0 AND `room_id` IS NULL
UNION ALL
SELECT '未处置的迁移冲突', COUNT(*) FROM `bed_migration_conflict` WHERE `resolved` = 0;

-- 清理辅助过程
DROP PROCEDURE IF EXISTS `p_add_column`;
DROP PROCEDURE IF EXISTS `p_add_index`;