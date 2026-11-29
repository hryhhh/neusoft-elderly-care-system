-- ============================================================
-- P0 上线门禁修复（REMEDIATION 批次 1：P0-1 ~ P0-7）数据库变更
-- 幂等，可重复执行。
--
-- 内容：
--   1. P0-5 站内通知表 sys_notification（异常事件按等级通知）
--   2. P0-6 sys_user 登录锁定字段（fail_count / lock_until）
--   3. P0-4 全表补齐 created_by / updated_by 审计列
--      （BaseEntity 已映射操作人字段，缺列会导致 INSERT/SELECT 报错）
--
-- 执行方式（已有库）：
--   docker exec -i elderlycare-mysql mysql -uroot -p123456 neusoft_elderly_care < 08-p0-remediation.sql
-- 全新环境：随 docker-entrypoint-initdb.d 自动执行
-- ============================================================
USE `neusoft_elderly_care`;
SET NAMES utf8mb4;

-- ============================================================
-- 一、P0-5 站内通知
-- ============================================================
CREATE TABLE IF NOT EXISTS `sys_notification` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `receiver_id` bigint NOT NULL COMMENT '接收人 sys_user.id',
  `title` varchar(200) NOT NULL COMMENT '标题',
  `content` varchar(1000) NULL DEFAULT NULL COMMENT '内容',
  `biz_type` varchar(30) NULL DEFAULT NULL COMMENT '业务类型 incident/fee_bill…',
  `biz_id` bigint NULL DEFAULT NULL COMMENT '业务ID',
  `level` varchar(10) NULL DEFAULT NULL COMMENT '事件等级 一般/较重/严重/重大',
  `read_flag` tinyint NULL DEFAULT 0 COMMENT '是否已读 0/1',
  `created_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `updated_by` bigint NULL DEFAULT NULL COMMENT '修改人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `idx_notification_receiver` (`receiver_id`, `read_flag`),
  INDEX `idx_notification_biz` (`biz_type`, `biz_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='站内通知表（P0-5）';

-- ============================================================
-- 二、P0-6 登录锁定字段
-- ============================================================
SET @ddl = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND COLUMN_NAME = 'fail_count') = 0,
  'ALTER TABLE `sys_user` ADD COLUMN `fail_count` int NULL DEFAULT 0 COMMENT ''连续登录失败次数(P0-6,≥5锁定)'' AFTER `unit_id`',
  'SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND COLUMN_NAME = 'lock_until') = 0,
  'ALTER TABLE `sys_user` ADD COLUMN `lock_until` datetime NULL DEFAULT NULL COMMENT ''锁定截止时间(P0-6,失败5次锁30分钟)'' AFTER `fail_count`',
  'SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ============================================================
-- 三、P0-4 全表补齐 created_by / updated_by
--     （存储过程遍历所有基表，缺列才 ALTER，幂等）
-- ============================================================
DROP PROCEDURE IF EXISTS p0_add_audit_columns;

DELIMITER $$
CREATE PROCEDURE p0_add_audit_columns()
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE tName VARCHAR(64);
  DECLARE cur CURSOR FOR
    SELECT TABLE_NAME FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE';
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO tName;
    IF done = 1 THEN LEAVE read_loop; END IF;

    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = tName AND COLUMN_NAME = 'created_by') THEN
      SET @ddl = CONCAT('ALTER TABLE `', tName, '` ADD COLUMN `created_by` bigint NULL DEFAULT NULL COMMENT ''创建人 sys_user.id(P0-4)''');
      PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = tName AND COLUMN_NAME = 'updated_by') THEN
      SET @ddl = CONCAT('ALTER TABLE `', tName, '` ADD COLUMN `updated_by` bigint NULL DEFAULT NULL COMMENT ''修改人 sys_user.id(P0-4)''');
      PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
    END IF;
  END LOOP;
  CLOSE cur;
END$$
DELIMITER ;

CALL p0_add_audit_columns();
DROP PROCEDURE IF EXISTS p0_add_audit_columns;


-- ============================================================
-- 四、权限矩阵修复（default.md 表 2-1/2-2）：院长/社工/财务演示账号
--     密码与既有演示账号一致；R_SUPERVISOR=院长(ORG) R_SOCIAL_WORKER=社工 R_FINANCE=财务
-- ============================================================
INSERT INTO `sys_user` (`phone`, `password`, `name`, `age`, `gender`, `role`, `enabled`, `deleted`)
SELECT '13900000020', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '王院长', 45, '男', 'ROLE_SUPERVISOR', 1, 0
WHERE NOT EXISTS (SELECT 1 FROM `sys_user` WHERE `phone` = '13900000020' AND `deleted` = 0);

INSERT INTO `sys_user` (`phone`, `password`, `name`, `age`, `gender`, `role`, `enabled`, `deleted`)
SELECT '13900000021', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '钱社工', 30, '女', 'ROLE_SOCIAL_WORKER', 1, 0
WHERE NOT EXISTS (SELECT 1 FROM `sys_user` WHERE `phone` = '13900000021' AND `deleted` = 0);

INSERT INTO `sys_user` (`phone`, `password`, `name`, `age`, `gender`, `role`, `enabled`, `deleted`)
SELECT '13900000022', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '赵会计', 35, '女', 'ROLE_FINANCE', 1, 0
WHERE NOT EXISTS (SELECT 1 FROM `sys_user` WHERE `phone` = '13900000022' AND `deleted` = 0);

-- 新 legacy 角色 → 角色码绑定（含存量账号兜底）
INSERT IGNORE INTO `user_role` (`user_id`, `role_id`, `create_time`, `update_time`, `deleted`)
SELECT u.`id`, r.`id`, NOW(), NOW(), 0
FROM `sys_user` u
JOIN `sys_role` r ON r.`role_code` = CASE u.`role`
    WHEN 'ROLE_SUPERVISOR'    THEN 'R_SUPERVISOR'
    WHEN 'ROLE_SOCIAL_WORKER' THEN 'R_SOCIAL_WORKER'
    WHEN 'ROLE_FINANCE'       THEN 'R_FINANCE'
    ELSE NULL END
WHERE u.`deleted` = 0 AND u.`role` IN ('ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER', 'ROLE_FINANCE');

-- 核对输出
SELECT '新角色账号数(应为3)' AS check_item, COUNT(*) AS cnt FROM `sys_user`
  WHERE `role` IN ('ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER', 'ROLE_FINANCE') AND `deleted` = 0;
SELECT '新角色绑定数(应为3)' AS check_item, COUNT(*) AS cnt FROM `user_role` ur
  JOIN `sys_role` r ON r.`id` = ur.`role_id`
  WHERE r.`role_code` IN ('R_SUPERVISOR', 'R_SOCIAL_WORKER', 'R_FINANCE') AND ur.`deleted` = 0;

-- ============================================================
-- 核对输出
-- ============================================================
SELECT 'sys_notification 表' AS check_item, COUNT(*) AS cnt FROM information_schema.TABLES
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_notification';
SELECT '缺 created_by 的表数(应为0)' AS check_item, COUNT(*) AS cnt FROM information_schema.TABLES t
  WHERE t.TABLE_SCHEMA = DATABASE() AND t.TABLE_TYPE = 'BASE TABLE'
  AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS c
    WHERE c.TABLE_SCHEMA = t.TABLE_SCHEMA AND c.TABLE_NAME = t.TABLE_NAME AND c.COLUMN_NAME = 'created_by');
SELECT 'sys_user 锁定字段' AS check_item, COUNT(*) AS cnt FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND COLUMN_NAME IN ('fail_count', 'lock_until');
