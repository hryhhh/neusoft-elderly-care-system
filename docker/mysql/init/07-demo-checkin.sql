-- ============================================================
-- 演示数据补充（幂等，可重复执行）
--
-- 背景：阶段 1 事实源对账（04 §2.13）后，历史演示 check_in 大多已退住，
--       在住老人仅剩 1 人、入住率 4.35%，演示观感差。
-- 内容：为无有效入住的在住候选客户补 5 条有效 check_in 并同步床位占用，
--       使仪表盘入住率/趋势有合理演示数据。
--
-- 执行方式（已有库）：
--   docker exec -i elderlycare-mysql mysql -uroot -p123456 neusoft_elderly_care < 07-demo-checkin.sql
-- 全新环境：随 docker-entrypoint-initdb.d 自动执行
-- ============================================================
USE `neusoft_elderly_care`;
SET NAMES utf8mb4;

-- 为前 5 个「未入住、状态在住候选」的老人各占一张空闲床位
-- 幂等：全库 CIDEMO 行数 <5 才插入（避免候选集漂移导致重复补入）
INSERT INTO `check_in` (`register_no`, `customer_id`, `bed_id`, `check_in_date`, `contract_months`, `deposit`, `operator`, `create_time`, `update_time`, `deleted`)
SELECT CONCAT('CIDEMO', LPAD(c.`id`, 4, '0')),
       c.`id`,
       (SELECT b.`id` FROM `bed` b
         WHERE b.`deleted` = 0 AND b.`status` = '空闲'
           AND NOT EXISTS (SELECT 1 FROM `check_in` ci2
                            WHERE ci2.`bed_id` = b.`id` AND ci2.`deleted` = 0
                              AND NOT EXISTS (SELECT 1 FROM `check_out` co2
                                               WHERE co2.`deleted` = 0 AND co2.`customer_id` = ci2.`customer_id`
                                                 AND co2.`checkout_date` >= ci2.`check_in_date`))
         LIMIT 1),
       '2026-11-01', 12, 5000.00, '演示数据', NOW(), NOW(), 0
FROM `customer` c
WHERE c.`deleted` = 0
  AND (SELECT COUNT(*) FROM `check_in` ci0
        WHERE ci0.`register_no` LIKE 'CIDEMO%' AND ci0.`deleted` = 0) < 5
  AND NOT EXISTS (SELECT 1 FROM `check_in` ci
                   WHERE ci.`customer_id` = c.`id` AND ci.`deleted` = 0
                     AND NOT EXISTS (SELECT 1 FROM `check_out` co
                                      WHERE co.`deleted` = 0 AND co.`customer_id` = c.`id`
                                        AND co.`checkout_date` >= ci.`check_in_date`))
  AND NOT EXISTS (SELECT 1 FROM `check_in` ci4 WHERE ci4.`register_no` = CONCAT('CIDEMO', LPAD(c.`id`, 4, '0')) AND ci4.`deleted` = 0)
ORDER BY c.`id` ASC
LIMIT 5;

-- 同步床位占用与客户在住标记（仅针对本次演示入住，幂等可重跑）
UPDATE `bed` b
JOIN `check_in` ci ON ci.`bed_id` = b.`id` AND ci.`deleted` = 0 AND ci.`register_no` LIKE 'CIDEMO%'
SET b.`status` = '占用', b.`customer_id` = ci.`customer_id`
WHERE b.`deleted` = 0;

UPDATE `customer` c
JOIN `check_in` ci ON ci.`customer_id` = c.`id` AND ci.`deleted` = 0 AND ci.`register_no` LIKE 'CIDEMO%'
SET c.`checked_in` = 1, c.`status` = '在住'
WHERE c.`deleted` = 0;

-- 核对输出（应 ≥ 6 张占用床位）
SELECT '占用床位数' AS check_item, COUNT(*) AS cnt FROM `bed` WHERE `deleted` = 0 AND `status` = '占用';
