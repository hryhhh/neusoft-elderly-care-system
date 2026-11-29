/*
 Navicat Premium Dump SQL

 Source Server         : MySql
 Source Server Type    : MySQL
 Source Server Version : 80011 (8.0.11)
 Source Host           : localhost:3306
 Source Schema         : neusoft_elderly_care

 Target Server Type    : MySQL
 Target Server Version : 80011 (8.0.11)
 File Encoding         : 65001

 Date: 08/07/2026 09:49:53
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for bed
-- ----------------------------
DROP TABLE IF EXISTS `bed`;
CREATE TABLE `bed`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `room_no` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '房间号',
  `bed_no` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '床位号',
  `status` enum('空闲','已入住','维修中') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '空闲' COMMENT '状态',
  `customer_id` bigint(20) NULL DEFAULT NULL COMMENT '客户ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_room_bed`(`room_no` ASC, `bed_no` ASC, `deleted` ASC) USING BTREE,
  INDEX `fk_bed_customer`(`customer_id` ASC) USING BTREE,
  CONSTRAINT `fk_bed_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 35 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '床位管理表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of bed
-- ----------------------------
INSERT INTO `bed` VALUES (1, '101', '101-1', '已入住', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (2, '101', '101-2', '已入住', 2, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (3, '102', '102-1', '已入住', 3, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (4, '102', '102-2', '已入住', 4, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (5, '103', '103-1', '已入住', 5, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (6, '103', '103-2', '已入住', 6, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (7, '201', '201-1', '已入住', 7, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (8, '201', '201-2', '已入住', 8, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (9, '202', '202-1', '已入住', 9, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (10, '202', '202-2', '已入住', 10, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (11, '203', '203-1', '已入住', 11, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (12, '203', '203-2', '已入住', 12, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (13, '301', '301-1', '已入住', 13, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (14, '301', '301-2', '已入住', 14, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (15, '302', '302-1', '已入住', 15, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (16, '302', '302-2', '已入住', 16, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (17, '303', '303-1', '已入住', 17, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (18, '303', '303-2', '已入住', 18, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (19, '401', '401-1', '已入住', 20, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (20, '401', '401-2', '维修中', NULL, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `bed` VALUES (30, '1', '1', '已入住', 20, '2026-06-05 15:11:49', '2026-06-08 10:52:53', 1);
INSERT INTO `bed` VALUES (31, '501', '1', '已入住', 3, '2026-06-08 15:37:57', '2026-06-08 15:37:57', 0);
INSERT INTO `bed` VALUES (32, '501', '2', '空闲', NULL, '2026-06-08 15:38:06', '2026-07-07 20:20:06', 0);
INSERT INTO `bed` VALUES (34, '001', '001', '已入住', 33, '2026-07-07 21:26:13', '2026-07-07 21:38:07', 0);

-- ----------------------------
-- Table structure for care_service
-- ----------------------------
DROP TABLE IF EXISTS `care_service`;
CREATE TABLE `care_service`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `service_name` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '服务名称',
  `price` decimal(10, 2) NOT NULL COMMENT '价格',
  `content` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '服务内容',
  `period` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '周期',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_service_name`(`service_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 25 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '服务关注表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of care_service
-- ----------------------------
INSERT INTO `care_service` VALUES (1, '每日送餐服务', 300.00, '三餐营养配送', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (2, '专业助浴服务', 200.00, '每周2次安全助浴', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (3, '康复训练服务', 500.00, '每日1次肢体康复', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (4, '慢病监测服务', 400.00, '每日血压血糖监测', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (5, '心理疏导服务', 350.00, '一对一心理疏导', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (6, '理发修剪服务', 100.00, '每月1次专业理发', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (7, '衣物清洗服务', 150.00, '每日衣物清洗晾晒', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (8, '生活用品代购', 200.00, '按需代买生活用品', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (9, '月度体检服务', 800.00, '每月基础体检', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (10, '静脉输液护理', 600.00, '专业护士输液操作', '次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (11, '气道吸痰护理', 400.00, '重症老人吸痰护理', '次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (12, '留置导尿护理', 300.00, '每日导尿护理', '天', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (13, '鼻饲喂食护理', 350.00, '营养鼻饲喂食', '天', '2026-04-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (14, '压疮预防护理', 450.00, '定时翻身防压疮', '天', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (15, '口腔清洁护理', 150.00, '每日口腔清洁', '天', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (16, '营养配餐服务', 500.00, '个性化定制膳食', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (17, '24小时专人陪护', 1000.00, '全天候贴身看护', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (18, '外出就医陪护', 300.00, '陪同就诊检查', '次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (19, '中医理疗服务', 400.00, '按摩针灸理疗', '月', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `care_service` VALUES (20, '健康档案管理', 200.00, '建立电子健康档案', '月', '2026-06-04 14:50:39', '2026-07-07 22:58:54', 0);
INSERT INTO `care_service` VALUES (24, '1', 10.00, '1', '1', '2026-06-17 14:27:37', '2026-06-17 14:27:40', 1);

-- ----------------------------
-- Table structure for check_in
-- ----------------------------
DROP TABLE IF EXISTS `check_in`;
CREATE TABLE `check_in`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `register_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '登记编号',
  `customer_id` bigint(20) NOT NULL COMMENT '客户ID',
  `bed_id` bigint(20) NOT NULL COMMENT '床位ID',
  `check_in_date` date NOT NULL COMMENT '入住日期',
  `contract_months` int(11) NULL DEFAULT NULL COMMENT '合同月数',
  `deposit` decimal(10, 2) NULL DEFAULT NULL COMMENT '押金',
  `operator` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '经办人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_register_no`(`register_no` ASC, `deleted` ASC) USING BTREE,
  INDEX `fk_checkin_customer`(`customer_id` ASC) USING BTREE,
  INDEX `fk_checkin_bed`(`bed_id` ASC) USING BTREE,
  CONSTRAINT `fk_checkin_bed` FOREIGN KEY (`bed_id`) REFERENCES `bed` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_checkin_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 35 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '入住登记表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of check_in
-- ----------------------------
INSERT INTO `check_in` VALUES (1, 'IN2025001', 1, 1, '2025-01-01', 12, 6000.00, '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (2, 'IN2025002', 2, 2, '2025-01-05', 6, 3000.00, '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (3, 'IN2025003', 3, 3, '2025-01-10', 12, 6000.00, '王管家', '2026-06-04 15:00:12', '2026-06-08 15:38:46', 1);
INSERT INTO `check_in` VALUES (4, 'IN2025004', 4, 4, '2025-01-15', 24, 12000.00, '王管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (5, 'IN2025005', 5, 5, '2025-01-20', 6, 3000.00, '刘管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (6, 'IN2025006', 6, 6, '2025-02-01', 12, 6000.00, '刘管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (7, 'IN2025007', 7, 7, '2025-02-05', 12, 6000.00, '陈管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (8, 'IN2025008', 8, 8, '2025-02-10', 6, 3000.00, '陈管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (9, 'IN2025009', 9, 9, '2025-02-15', 12, 6000.00, '赵管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (10, 'IN2025010', 10, 10, '2025-02-20', 6, 3000.00, '赵管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (11, 'IN2025011', 11, 11, '2025-03-01', 12, 6000.00, '黄管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (12, 'IN2025012', 12, 12, '2025-03-05', 24, 12000.00, '黄管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (13, 'IN2025013', 13, 13, '2025-03-10', 12, 6000.00, '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (14, 'IN2025014', 14, 14, '2025-03-15', 6, 3000.00, '王管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (15, 'IN2025015', 15, 15, '2025-03-20', 12, 6000.00, '刘管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (16, 'IN2025016', 16, 16, '2025-03-25', 6, 3000.00, '陈管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (17, 'IN2025017', 17, 17, '2025-04-01', 12, 6000.00, '赵管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (18, 'IN2025018', 18, 18, '2025-04-05', 12, 6000.00, '黄管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (19, 'IN2025019', 19, 19, '2025-04-10', 3, 1500.00, '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (20, 'IN2025020', 20, 20, '2025-04-15', 12, 6000.00, '王管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_in` VALUES (30, 'CI20260605-001', 20, 30, '2026-06-15', 10, 10.00, '傅护士', '2026-06-05 15:12:02', '2026-06-05 15:12:04', 1);
INSERT INTO `check_in` VALUES (31, 'CI20260608-001', 3, 31, '2026-06-10', 10, 10.00, '健康管家', '2026-06-08 16:01:36', '2026-07-07 20:20:13', 0);
INSERT INTO `check_in` VALUES (32, 'CI20260707-001', 33, 34, '2026-07-07', 6, 12000.00, '周建宏', '2026-07-07 21:26:45', '2026-07-07 21:39:17', 1);
INSERT INTO `check_in` VALUES (34, 'CI20260707-002', 33, 34, '2026-07-07', 6, 12000.00, '周建宏', '2026-07-07 21:39:37', '2026-07-07 21:39:37', 0);

-- ----------------------------
-- Table structure for check_out
-- ----------------------------
DROP TABLE IF EXISTS `check_out`;
CREATE TABLE `check_out`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `checkout_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '退住编号',
  `customer_id` bigint(20) NOT NULL COMMENT '客户ID',
  `checkout_date` date NOT NULL COMMENT '退住日期',
  `reason` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '原因',
  `operator` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '经办人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_checkout_no`(`checkout_no` ASC, `deleted` ASC) USING BTREE,
  INDEX `fk_checkout_customer`(`customer_id` ASC) USING BTREE,
  CONSTRAINT `fk_checkout_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 37 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '退住登记表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of check_out
-- ----------------------------
INSERT INTO `check_out` VALUES (1, 'CO2025001', 19, '2025-07-10', '家属接回家专人照料', '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (2, 'CO2025002', 18, '2025-08-05', '身体康复回家养老', '黄管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (3, 'CO2025003', 17, '2025-09-01', '转专科医院治疗', '赵管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (4, 'CO2025004', 16, '2025-09-15', '养老合同到期', '陈管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (5, 'CO2025005', 15, '2025-10-01', '随子女生活退住', '刘管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (6, 'CO2025006', 14, '2025-10-10', '身体痊愈回家', '王管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (7, 'CO2025007', 13, '2025-11-01', '家属返乡一同生活', '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (8, 'CO2025008', 12, '2025-11-15', '透析治疗结束', '黄管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (9, 'CO2025009', 11, '2025-12-01', '痛风症状康复', '黄管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (10, 'CO2025010', 10, '2025-12-10', '眼部治疗完成', '赵管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (11, 'CO2025011', 9, '2026-01-01', '血脂指标正常', '赵管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (12, 'CO2025012', 8, '2026-01-15', '骨质疏松好转', '陈管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (13, 'CO2025013', 7, '2026-02-01', '肺部病情稳定', '陈管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (14, 'CO2025014', 6, '2026-02-10', '帕金森护理结束', '刘管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (15, 'CO2025015', 5, '2026-03-01', '身体硬朗自主生活', '刘管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (16, 'CO2025016', 4, '2026-03-10', '护理方案调整', '王管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (17, 'CO2025017', 3, '2026-04-01', '脑梗康复完成', '王管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (18, 'CO2025018', 2, '2026-04-15', '糖尿病控制稳定', '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (19, 'CO2025019', 1, '2026-05-01', '高血压病情稳定', '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (20, 'CO2025020', 20, '2026-05-10', '合同到期续费', '王管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (21, 'CO2025021', 11, '2026-06-01', '短期照料结束', '黄管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (22, 'CO2025022', 12, '2026-06-10', '转院继续治疗', '黄管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (23, 'CO2025023', 13, '2026-07-01', '回老家养老', '张管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (24, 'CO2025024', 14, '2026-07-15', '身体康复无需照料', '王管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (25, 'CO2025025', 15, '2026-08-01', '自愿申请退住', '刘管家', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `check_out` VALUES (31, 'CO20260605-001', 19, '2026-06-20', '1', '袁护士', '2026-06-05 15:12:11', '2026-06-05 15:12:16', 1);
INSERT INTO `check_out` VALUES (32, 'CO20260608-001', 19, '2026-06-11', '1', '普通客户', '2026-06-08 10:58:04', '2026-06-08 10:58:06', 1);
INSERT INTO `check_out` VALUES (33, 'CO20260608-002', 19, '2026-06-09', '1', '普通客户', '2026-06-08 10:58:14', '2026-06-08 10:58:17', 1);
INSERT INTO `check_out` VALUES (34, 'CO20260608-003', 19, '2026-05-31', '1', '劳动法', '2026-06-08 10:58:26', '2026-06-08 10:58:28', 1);
INSERT INTO `check_out` VALUES (35, 'CO20260707-001', 33, '2026-09-07', '康复了', '周建宏', '2026-07-07 21:40:18', '2026-07-07 21:45:53', 0);
INSERT INTO `check_out` VALUES (36, 'CO20260707-002', 33, '2026-07-07', '1221', '周六', '2026-07-07 21:46:01', '2026-07-07 21:46:01', 0);

-- ----------------------------
-- Table structure for customer
-- ----------------------------
DROP TABLE IF EXISTS `customer`;
CREATE TABLE `customer`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `customer_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '客户编号',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '客户姓名',
  `gender` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '性别',
  `age` int(11) NULL DEFAULT NULL COMMENT '年龄',
  `id_card` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '身份证号',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '联系电话',
  `emergency_contact` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '紧急联系人',
  `check_in_date` date NULL DEFAULT NULL COMMENT '入住日期',
  `health_status` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '健康状况',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `checked_in` tinyint(4) NULL DEFAULT 0 COMMENT '是否入住 0-未入住 1-已入住',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除 0-未删除 1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_id_card`(`id_card` ASC) USING BTREE,
  UNIQUE INDEX `uk_customer_no`(`customer_no` ASC, `deleted` ASC) USING BTREE,
  INDEX `idx_customer_name`(`name` ASC) USING BTREE,
  INDEX `idx_customer_phone`(`phone` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 34 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户管理表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of customer
-- ----------------------------
INSERT INTO `customer` VALUES (1, 'CUST001', '张福顺', '男', 78, '110105194601121234', '13800010001', '张子豪', '2025-01-01', '高血压', '病情稳定', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (2, 'CUST002', '李桂兰', '女', 82, '110105194202221235', '13800010002', '李丽', '2025-01-05', '糖尿病', '下肢行动不便', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (3, 'CUST003', '王建国', '男', 75, '110105194903131236', '13800010003', '王强', '2025-01-10', '脑梗', '术后康复中', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (4, 'CUST004', '赵秀英', '女', 80, '110105194404241237', '13800010004', '赵敏', '2025-01-15', '老年痴呆', '24小时看护', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (5, 'CUST005', '孙永福', '男', 72, '110105195205151238', '13800010005', '孙浩', '2025-01-20', '身体健康', '完全自理', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (6, 'CUST006', '周玉珍', '女', 85, '110105193906261239', '13800010006', '周倩', '2025-02-01', '帕金森', '特级护理', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (7, 'CUST007', '吴明远', '男', 76, '110105194707171240', '13800010007', '吴杰', '2025-02-05', '慢阻肺', '需持续吸氧', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (8, 'CUST008', '郑淑琴', '女', 79, '110105194508281241', '13800010008', '郑燕', '2025-02-10', '骨质疏松', '防跌倒护理', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (9, 'CUST009', '马长海', '男', 73, '110105195009191242', '13800010009', '马涛', '2025-02-15', '高血脂', '低盐饮食', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (10, 'CUST010', '朱秀莲', '女', 81, '110105194310301243', '13800010010', '朱琳', '2025-02-20', '白内障', '视力障碍', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (11, 'CUST011', '林德才', '男', 77, '110105194611111244', '13800010011', '林宇', '2025-03-01', '痛风', '定期理疗', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (12, 'CUST012', '高凤兰', '女', 83, '110105194012221245', '13800010012', '高静', '2025-03-05', '肾衰竭', '每周透析', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (13, 'CUST013', '罗振江', '男', 74, '110105194901131246', '13800010013', '罗凯', '2025-03-10', '慢性胃炎', '易消化饮食', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (14, 'CUST014', '韩桂英', '女', 84, '110105193802241247', '13800010014', '韩雪', '2025-03-15', '冠心病', '常备急救药', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (15, 'CUST015', '谢洪斌', '男', 71, '110105195303151248', '13800010015', '谢明', '2025-03-20', '身体健康', '自主活动', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (16, 'CUST016', '宋桂兰', '女', 78, '110105194604261249', '13800010016', '宋佳', '2025-03-25', '类风湿', '关节活动受限', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (17, 'CUST017', '唐守义', '男', 80, '110105194405171250', '13800010017', '唐鑫', '2025-04-01', '脑梗恢复期', '康复训练', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (18, 'CUST018', '曹玉梅', '女', 76, '110105194806281251', '13800010018', '曹颖', '2025-04-05', '高血压', '血压波动大', 1, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (19, 'CUST019', '曾庆山', '男', 82, '110105194107191252', '13800010019', '曾辉', '2026-06-11', '2型糖尿病', '胰岛素治疗', 0, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `customer` VALUES (20, 'CUST020', '袁秀琴', '女', 75, '110105194908301253', '13800010020', '袁梦', '2026-06-07', '身体健康', '生活自理', 1, '2026-06-04 14:50:39', '2026-07-07 21:24:24', 0);
INSERT INTO `customer` VALUES (28, '1', '1', '男', 10, NULL, '1', '1', '2026-06-23', '1', '1', 0, '2026-06-05 14:50:38', '2026-06-05 14:50:43', 1);
INSERT INTO `customer` VALUES (30, 'C20260605-001', '1', '男', 10, NULL, '1', '1', '2026-06-08', '1', '1', 0, '2026-06-05 15:11:22', '2026-06-05 15:11:24', 1);
INSERT INTO `customer` VALUES (31, 'C20260605-002', '1', '男', 10, NULL, '1', '1', '2026-06-22', '1', '1', 0, '2026-06-05 15:11:32', '2026-06-05 15:11:44', 1);
INSERT INTO `customer` VALUES (32, 'C20260707-001', '122', '男', 12, NULL, '21', '12', '2026-07-27', '1221', '12', 0, '2026-07-07 20:19:52', '2026-07-07 20:19:56', 1);
INSERT INTO `customer` VALUES (33, 'C20260707-002', '李小二', '男', 78, NULL, '132139900223', '123333344432', '2026-07-01', '健康', '有心脏病隐患', 0, '2026-07-07 21:25:37', '2026-07-07 21:39:00', 0);

-- ----------------------------
-- Table structure for meal
-- ----------------------------
DROP TABLE IF EXISTS `meal`;
CREATE TABLE `meal`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `meal_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '餐食编号',
  `customer_id` bigint(20) NOT NULL COMMENT '客户ID',
  `breakfast` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '早餐',
  `lunch` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '午餐',
  `dinner` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '晚餐',
  `special_need` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '特殊需求',
  `meal_date` date NOT NULL COMMENT '日期',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  `meal_img` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '膳食图片地址',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_meal_no`(`meal_no` ASC, `deleted` ASC) USING BTREE,
  INDEX `fk_meal_customer`(`customer_id` ASC) USING BTREE,
  CONSTRAINT `fk_meal_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 83 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '膳食管理表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of meal
-- ----------------------------
INSERT INTO `meal` VALUES (1, 'MEAL2025001', 1, '小米粥+水煮蛋', '杂粮饭+清蒸鱼+青菜', '南瓜粥+馒头', '低盐高血压餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (2, 'MEAL2025002', 2, '燕麦粥+包子', '荞麦饭+瘦肉+菠菜', '山药粥', '低糖糖尿病餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (3, 'MEAL2025003', 3, '豆浆+花卷', '软米饭+炖鸡+白菜', '小米粥', '脑梗术后软食', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (4, 'MEAL2025004', 4, '牛奶+面包', '软烂面条+鸡蛋羹', '米糊', '痴呆老人流质餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (5, 'MEAL2025005', 5, '玉米粥+茶叶蛋', '米饭+炒时蔬+豆腐', '紫薯粥', '常规老年健康餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (6, 'MEAL2025006', 6, '杂粮粥+包子', '米饭+清蒸蛋+西兰花', '百合粥', '帕金森高蛋白餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (7, 'MEAL2025007', 7, '粥品+蒸蛋', '软饭+鱼汤+青菜', '萝卜粥', '肺病清淡饮食', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (8, 'MEAL2025008', 8, '小米粥+馒头', '米饭+炖排骨+青菜', '南瓜粥', '骨质疏松高钙餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (9, 'MEAL2025009', 9, '燕麦粥+鸡蛋', '杂粮饭+凉拌菜+瘦肉', '绿豆粥', '高血脂低脂餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (10, 'MEAL2025010', 10, '粥+面包', '软饭+蒸蛋+青菜', '山药粥', '易消化护眼餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (11, 'MEAL2025011', 11, '红豆粥+包子', '米饭+炖肉+菠菜', '小米粥', '痛风低嘌呤餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (12, 'MEAL2025012', 12, '豆浆+花卷', '软饭+鸡蛋+青菜', '南瓜粥', '肾病优质蛋白餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (13, 'MEAL2025013', 13, '玉米粥+鸡蛋', '米饭+炒青菜+豆腐', '紫薯粥', '胃炎温和饮食', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (14, 'MEAL2025014', 14, '牛奶+馒头', '软饭+清蒸鱼+白菜', '小米粥', '心脏病低盐餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (15, 'MEAL2025015', 15, '杂粮粥+包子', '米饭+时蔬+瘦肉', '百合粥', '老年常规餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (16, 'MEAL2025016', 16, '小米粥+蒸蛋', '软饭+炖鸡+西兰花', '萝卜粥', '关节炎养护餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (17, 'MEAL2025017', 17, '燕麦粥+花卷', '杂粮饭+青菜+鸡蛋', '山药粥', '康复期营养餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (18, 'MEAL2025018', 18, '粥+鸡蛋', '软饭+清蒸鱼+菠菜', '南瓜粥', '高血压控压餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (19, 'MEAL2025019', 19, '豆浆+包子', '米饭+豆腐+青菜', '小米粥', '糖尿病低糖餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (20, 'MEAL2025020', 20, '玉米粥+面包', '米饭+炒时蔬+瘦肉', '紫薯粥', '通用老年健康餐', '2025-05-01', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (21, 'MEAL2025021', 1, '小米粥+鸡蛋', '软饭+青菜+鱼', '山药粥', '高血压低盐餐', '2025-05-02', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (22, 'MEAL2025022', 2, '燕麦粥+馒头', '杂粮饭+瘦肉+菠菜', '南瓜粥', '糖尿病低糖餐', '2025-05-02', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (23, 'MEAL2025023', 3, '豆浆+花卷', '软烂面条+蛋羹', '米糊', '术后软食餐', '2025-05-02', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (24, 'MEAL2025024', 4, '牛奶+面包', '软饭+蒸蛋+白菜', '小米粥', '痴呆流质餐', '2025-05-02', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (25, 'MEAL2025025', 5, '红豆粥+鸡蛋', '米饭+时蔬+豆腐', '紫薯粥', '常规健康餐', '2025-05-02', '2026-06-04 15:00:13', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (26, 'MEAL2026052001', 1, '小米粥+水煮蛋+小咸菜', '软米饭+清蒸鲈鱼+油麦菜', '南瓜粥+白面馒头', '高血压低盐餐', '2026-05-20', '2026-06-04 17:52:59', '2026-06-08 11:05:56', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1810d8c2-252d-4ce5-afa8-be1ed0619c58.png');
INSERT INTO `meal` VALUES (27, 'MEAL2026052002', 2, '无糖燕麦粥+菜包', '杂粮饭+瘦猪肉+娃娃菜', '山药小米粥', '糖尿病低糖餐', '2026-05-20', '2026-06-04 17:52:59', '2026-06-08 11:06:04', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/ff0298d6-c940-4b08-a906-91defad0ad7a.png');
INSERT INTO `meal` VALUES (28, 'MEAL2026052003', 3, '豆浆+小花卷', '软烂面片+鸡蛋羹', '米糊', '术后流食餐', '2026-05-20', '2026-06-04 17:52:59', '2026-07-05 18:35:31', 1, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/5f1615c1-a627-4337-9e07-9765d4fec0af.png');
INSERT INTO `meal` VALUES (29, 'MEAL2026052101', 4, '牛奶+蒸馒头', '软饭+豆腐+生菜', '紫薯粥', '常规老年餐', '2026-05-21', '2026-06-04 17:52:59', '2026-06-08 11:06:25', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/db392b59-e295-4d45-9bcc-6db3f41973cb.png');
INSERT INTO `meal` VALUES (30, 'MEAL2026052102', 5, '红豆粥+鸡蛋', '米饭+冬瓜丸子+青菜', '百合粥', '痛风低嘌呤餐', '2026-05-21', '2026-06-04 17:52:59', '2026-06-08 11:06:46', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/0fc7b2a7-89f2-45c3-9de2-803941ed2a61.png');
INSERT INTO `meal` VALUES (31, 'MEAL2026052103', 6, '玉米粥+豆沙包', '软饭+炖鸡胸+西兰花', '萝卜粥', '养胃易消化餐', '2026-05-21', '2026-06-04 17:52:59', '2026-06-08 11:06:52', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/aa12f056-61e1-422c-abda-23ce149108bd.png');
INSERT INTO `meal` VALUES (32, 'MEAL2026052201', 7, '杂粮粥+鸡蛋', '软烂米饭+清蒸鳕鱼+菠菜', '小米粥', '高蛋白帕金森餐', '2026-05-22', '2026-06-04 17:52:59', '2026-07-05 18:35:34', 1, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/deefd1a1-339a-49ef-a37b-3faa75172d5c.png');
INSERT INTO `meal` VALUES (33, 'MEAL2026052202', 8, '粥品+蒸蛋', '软饭+鱼汤+青菜', '萝卜粥', '肺病清淡饮食', '2026-05-22', '2026-06-04 17:52:59', '2026-06-08 11:07:04', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/ac5fb471-f580-4720-848f-5a6653831c33.png');
INSERT INTO `meal` VALUES (34, 'MEAL2026052203', 9, '小米粥+馒头', '米饭+炖排骨+青菜', '南瓜粥', '骨质疏松高钙餐', '2026-05-22', '2026-06-04 17:52:59', '2026-06-08 11:07:10', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (35, 'MEAL2026052301', 10, '燕麦粥+鸡蛋', '杂粮饭+凉拌菜+瘦肉', '绿豆粥', '高血脂低脂餐', '2026-05-23', '2026-06-04 17:52:59', '2026-06-08 11:07:15', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/3473a309-f465-4882-9b44-de20322ac86c.png');
INSERT INTO `meal` VALUES (36, 'MEAL2026052302', 11, '粥+面包', '软饭+蒸蛋+青菜', '山药粥', '易消化护眼餐', '2026-05-23', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (37, 'MEAL2026052303', 12, '红豆粥+包子', '米饭+炖肉+菠菜', '小米粥', '痛风低嘌呤餐', '2026-05-23', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (38, 'MEAL2026052401', 13, '豆浆+花卷', '软饭+鸡蛋+青菜', '南瓜粥', '肾病优质蛋白餐', '2026-05-24', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (39, 'MEAL2026052402', 14, '玉米粥+鸡蛋', '米饭+炒青菜+豆腐', '紫薯粥', '胃炎温和饮食', '2026-05-24', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (40, 'MEAL2026052403', 15, '牛奶+馒头', '软饭+清蒸鱼+白菜', '小米粥', '心脏病低盐餐', '2026-05-24', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (41, 'MEAL2026052501', 16, '杂粮粥+包子', '米饭+时蔬+瘦肉', '百合粥', '老年常规餐', '2026-05-25', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (42, 'MEAL2026052502', 17, '小米粥+蒸蛋', '软饭+炖鸡+西兰花', '萝卜粥', '关节炎养护餐', '2026-05-25', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (43, 'MEAL2026052503', 18, '燕麦粥+花卷', '杂粮饭+青菜+鸡蛋', '山药粥', '康复期营养餐', '2026-05-25', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (44, 'MEAL2026052601', 19, '粥+鸡蛋', '软饭+清蒸鱼+菠菜', '南瓜粥', '高血压控压餐', '2026-05-26', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (45, 'MEAL2026052602', 20, '豆浆+包子', '米饭+豆腐+青菜', '小米粥', '糖尿病低糖餐', '2026-05-26', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (46, 'MEAL2026052603', 1, '小米粥+水煮蛋', '软米饭+青菜+鱼', '山药粥', '高血压低盐餐', '2026-05-26', '2026-06-04 17:52:59', '2026-07-05 16:28:56', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (47, 'MEAL2026052701', 2, '燕麦粥+馒头', '杂粮饭+瘦肉+菠菜', '南瓜粥', '糖尿病低糖餐', '2026-05-27', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (48, 'MEAL2026052702', 3, '豆浆+花卷', '软烂面条+蛋羹', '米糊', '术后软食餐', '2026-05-27', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (49, 'MEAL2026052703', 4, '牛奶+面包', '软饭+蒸蛋+白菜', '小米粥', '痴呆流质餐', '2026-05-27', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (50, 'MEAL2026052801', 5, '红豆粥+鸡蛋', '米饭+时蔬+豆腐', '紫薯粥', '常规健康餐', '2026-05-28', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (51, 'MEAL2026052802', 6, '杂粮粥+包子', '米饭+清蒸蛋+西兰花', '百合粥', '帕金森高蛋白餐', '2026-05-28', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (52, 'MEAL2026052803', 7, '粥品+蒸蛋', '软饭+鱼汤+青菜', '萝卜粥', '肺病清淡饮食', '2026-05-28', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (53, 'MEAL2026052901', 8, '小米粥+馒头', '米饭+炖排骨+青菜', '南瓜粥', '骨质疏松高钙餐', '2026-05-29', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (54, 'MEAL2026052902', 9, '燕麦粥+鸡蛋', '杂粮饭+凉拌菜+瘦肉', '绿豆粥', '高血脂低脂餐', '2026-05-29', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (55, 'MEAL2026052903', 10, '粥+面包', '软饭+蒸蛋+青菜', '山药粥', '易消化护眼餐', '2026-05-29', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (56, 'MEAL2026053001', 11, '红豆粥+包子', '米饭+炖肉+菠菜', '小米粥', '痛风低嘌呤餐', '2026-05-30', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (57, 'MEAL2026053002', 12, '豆浆+花卷', '软饭+鸡蛋+青菜', '南瓜粥', '肾病优质蛋白餐', '2026-05-30', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (58, 'MEAL2026053003', 13, '玉米粥+鸡蛋', '米饭+炒青菜+豆腐', '紫薯粥', '胃炎温和饮食', '2026-05-30', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (59, 'MEAL2026053101', 14, '牛奶+馒头', '软饭+清蒸鱼+白菜', '小米粥', '心脏病低盐餐', '2026-05-31', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (60, 'MEAL2026053102', 15, '杂粮粥+包子', '米饭+时蔬+瘦肉', '百合粥', '老年常规餐', '2026-05-31', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (61, 'MEAL2026053103', 16, '小米粥+蒸蛋', '软饭+炖鸡+西兰花', '萝卜粥', '关节炎养护餐', '2026-05-31', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (62, 'MEAL2026060101', 17, '燕麦粥+花卷', '杂粮饭+青菜+鸡蛋', '山药粥', '康复期营养餐', '2026-06-01', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (63, 'MEAL2026060102', 18, '粥+鸡蛋', '软饭+清蒸鱼+菠菜', '南瓜粥', '高血压控压餐', '2026-06-01', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (64, 'MEAL2026060103', 19, '豆浆+包子', '米饭+豆腐+青菜', '小米粥', '糖尿病低糖餐', '2026-06-01', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (65, 'MEAL2026060201', 20, '小米粥+水煮蛋', '软米饭+青菜+鱼', '山药粥', '高血压低盐餐', '2026-06-02', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (66, 'MEAL2026060202', 1, '燕麦粥+馒头', '杂粮饭+瘦肉+菠菜', '南瓜粥', '糖尿病低糖餐', '2026-06-02', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (67, 'MEAL2026060203', 2, '豆浆+花卷', '软烂面条+蛋羹', '米糊', '术后软食餐', '2026-06-02', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (68, 'MEAL2026060301', 3, '牛奶+面包', '软饭+蒸蛋+白菜', '小米粥', '痴呆流质餐', '2026-06-03', '2026-06-04 17:52:59', '2026-06-08 11:09:51', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/1fcfe218-2537-476e-8d52-597eea51f8c2.png');
INSERT INTO `meal` VALUES (69, 'MEAL2026060302', 4, '红豆粥+鸡蛋', '米饭+时蔬+豆腐', '紫薯粥', '常规健康餐', '2026-06-03', '2026-06-04 17:52:59', '2026-06-05 10:08:06', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/d60dcc11-e526-4594-87f8-bb2d56b89806.png');
INSERT INTO `meal` VALUES (70, 'MEAL2026060303', 5, '杂粮粥+包子', '米饭+清蒸蛋+西兰花', '百合粥', '帕金森高蛋白餐', '2026-06-03', '2026-06-04 17:52:59', '2026-06-05 10:07:52', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/51e73f83-287a-4017-ae67-b735d412d30c.png');
INSERT INTO `meal` VALUES (71, 'MEAL2026060401', 6, '粥品+蒸蛋', '软饭+鱼汤+青菜', '萝卜粥', '肺病清淡饮食', '2026-06-04', '2026-06-04 17:52:59', '2026-06-05 10:07:25', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/7bcbd36a-7ec5-4d0a-8210-58ce0b5a1ddc.png');
INSERT INTO `meal` VALUES (72, 'MEAL2026060402', 7, '小米粥+馒头', '米饭+炖排骨+青菜', '南瓜粥', '骨质疏松高钙餐', '2026-06-04', '2026-06-04 17:52:59', '2026-06-05 10:07:31', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/83811286-d125-42d2-8c7b-e35aeaa5aacd.png');
INSERT INTO `meal` VALUES (73, 'MEAL2026060403', 8, '燕麦粥+鸡蛋', '杂粮饭+凉拌菜+瘦肉', '绿豆粥', '高血脂低脂餐', '2026-06-04', '2026-06-04 17:52:59', '2026-06-05 10:07:37', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/2925e32c-4377-4739-9983-9e99c8682b85.png');
INSERT INTO `meal` VALUES (74, 'MEAL2026060501', 9, '粥+面包', '软饭+蒸蛋+青菜', '山药粥', '易消化护眼餐', '2026-06-05', '2026-06-04 17:52:59', '2026-06-05 10:12:17', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/08134499-7b67-44f7-8966-8b38f291c5a5.png');
INSERT INTO `meal` VALUES (75, 'MEAL2026060502', 10, '红豆粥+包子', '米饭+炖肉+菠菜', '小米粥', '痛风低嘌呤餐', '2026-06-05', '2026-06-04 17:52:59', '2026-06-05 10:07:13', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/54880734-c7b9-49c6-a520-7877a35423a3.png');
INSERT INTO `meal` VALUES (76, 'MEAL2026060503', 11, '豆浆+花卷', '软饭+鸡蛋+青菜', '南瓜粥', '肾病优质蛋白餐', '2026-06-05', '2026-06-04 17:52:59', '2026-06-05 10:07:18', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/a143fda8-971a-4579-868a-64ab252b3c9b.png');
INSERT INTO `meal` VALUES (80, 'M20260618-001', 18, '1', '1', '1', '11', '2026-06-17', '2026-06-18 11:09:06', '2026-06-18 11:09:09', 1, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/76137be9-6376-4ded-974c-0c04dc636da9.jpg');
INSERT INTO `meal` VALUES (81, 'M20260705-001', 19, '12', '321', '231', '321', '2026-07-09', '2026-07-05 17:06:26', '2026-07-05 18:35:20', 1, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/fdd146b0-0d3d-47a2-b4a0-59990620dd5c.jpg');
INSERT INTO `meal` VALUES (82, 'M20260707-001', 33, '馒头加咸菜', '馒头加咸菜', '馒头加咸菜', '多来点水', '2026-07-07', '2026-07-07 23:01:07', '2026-07-07 23:01:07', 0, 'https://lishaohan-oss.oss-cn-beijing.aliyuncs.com/0659c9fe-6bc1-4338-b770-f6682301eb37.jpg');

-- ----------------------------
-- Table structure for nurse_area
-- ----------------------------
DROP TABLE IF EXISTS `nurse_area`;
CREATE TABLE `nurse_area`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `area_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '区域名称',
  `remark` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_area_name`(`area_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '护理区域表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of nurse_area
-- ----------------------------
INSERT INTO `nurse_area` VALUES (1, '一楼普通区', '自理老人护理区', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nurse_area` VALUES (2, '二楼特护区', '失能老人专护区', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nurse_area` VALUES (3, '三楼康复区', '术后康复护理区', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nurse_area` VALUES (4, '四楼认知区', '阿尔茨海默症专区', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nurse_area` VALUES (5, '五楼安宁区', '临终关怀护理区', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nurse_area` VALUES (6, '六楼日间区', '日间托养护理区', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nurse_area` VALUES (11, '河北工程大学22号G楼', '护理服务', '2026-07-05 16:32:21', '2026-07-05 16:32:25', 1);
INSERT INTO `nurse_area` VALUES (12, '河北工程大学2c107', '生活愉快', '2026-07-05 17:10:00', '2026-07-05 17:10:17', 0);

-- ----------------------------
-- Table structure for nursing_item
-- ----------------------------
DROP TABLE IF EXISTS `nursing_item`;
CREATE TABLE `nursing_item`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `item_name` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '项目名称',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '描述',
  `level_id` bigint(20) NOT NULL COMMENT '级别ID',
  `frequency` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '频率',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_item_level`(`level_id` ASC) USING BTREE,
  CONSTRAINT `fk_item_level` FOREIGN KEY (`level_id`) REFERENCES `nursing_level` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 43 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '护理项目表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of nursing_item
-- ----------------------------
INSERT INTO `nursing_item` VALUES (1, '晨间基础护理', '洗脸、刷牙、整理仪容', 1, '每日1次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (2, '晚间舒适护理', '洗脚、擦身、睡前照料', 1, '每日1次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (3, '饮食协助照料', '喂食、喂水、餐具清洁', 1, '每日3次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (4, '排泄护理服务', '大小便清洁、更换纸尿裤', 1, '按需服务', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (5, '皮肤压疮护理', '翻身、按摩、皮肤清洁', 1, '每日2次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (6, '肢体康复训练', '关节活动、肌力训练', 2, '每日1次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (7, '生命体征监测', '体温、脉搏、呼吸测量', 2, '每日2次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (8, '血糖监测护理', '空腹血糖、餐后血糖测量', 2, '每日1次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (9, '心理情绪疏导', '聊天、安抚、精神慰藉', 3, '每周2次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (10, '仪容修剪服务', '理发、剪指甲、剃须', 3, '每月1次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (11, '安全助浴服务', '洗澡、搓背、防跌倒护理', 3, '每周2次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (12, '静脉输液操作', '专业输液、穿刺护理', 4, '按需服务', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (13, '重症吸痰护理', '气道清洁、吸痰操作', 4, '按需服务', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (14, '导尿更换护理', '尿管更换、会阴清洁', 4, '每日1次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (15, '鼻饲营养喂养', '胃管喂食、营养支持', 4, '每日3次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (16, '个性化配餐', '根据病情定制饮食', 5, '每日3次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (17, '中医推拿理疗', '按摩、放松肌肉', 5, '每日1次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (18, '口腔清洁护理', '漱口、口腔护理防感染', 6, '每日2次', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (19, '临终舒缓护理', '疼痛缓解、临终关怀', 6, '24小时', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (20, '外出陪同护理', '就医、活动全程陪同', 7, '按需服务', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_item` VALUES (21, '晨间护理', '洗脸刷牙、整理床铺', 5, '每2小时1次', '2026-06-04 14:50:40', '2026-07-05 16:31:08', 0);
INSERT INTO `nursing_item` VALUES (22, '晚间护理', '洗脚擦身、更换衣物', 1, '每日1次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (23, '饮食照料', '喂食助餐、营养配餐', 1, '每日3次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (24, '排泄护理', '更换尿布、协助排便', 1, '按需', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (25, '皮肤护理', '翻身按摩、防压疮', 1, '每2小时1次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (26, '口腔护理', '清洁口腔、预防感染', 1, '每日2次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (27, '头发护理', '洗头理发、保持整洁', 2, '每周2次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (28, '指甲护理', '修剪指甲、清洁甲沟', 2, '每周1次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (29, '助浴服务', '温水沐浴、身体清洁', 2, '每周2次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (30, '康复训练', '肢体活动、功能恢复', 3, '每日2次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (31, '血压监测', '测量血压、记录数据', 3, '每日2次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (32, '血糖监测', '测量血糖、调整饮食', 3, '每日3次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (33, '输液护理', '静脉滴注、观察反应', 4, '按需', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (34, '吸痰护理', '呼吸道清理、保持通畅', 4, '按需', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (35, '导尿护理', '尿路通畅、预防感染', 4, '每日1次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (36, '鼻饲护理', '营养供给、管路护理', 4, '每日4次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (37, '心理疏导', '情绪安抚、精神慰藉', 5, '每周3次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (38, '理疗服务', '红外线照射、超声波', 5, '每日1次', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (39, '临终护理', '舒适关怀、减轻痛苦', 6, '24小时', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (40, '外出陪护', '就医陪同、安全接送', 2, '按需', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_item` VALUES (42, '1', '1231', 16, '每日1次', '2026-07-05 17:08:38', '2026-07-05 17:08:41', 1);

-- ----------------------------
-- Table structure for nursing_level
-- ----------------------------
DROP TABLE IF EXISTS `nursing_level`;
CREATE TABLE `nursing_level`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `level_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '护理级别名称',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '描述',
  `fee` decimal(10, 2) NOT NULL COMMENT '费用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_level_name`(`level_name` ASC, `deleted` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '护理级别表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of nursing_level
-- ----------------------------
INSERT INTO `nursing_level` VALUES (1, '一级全护', '24小时全方位照料', 3200.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (2, '二级半护', '半自理老人辅助照料', 2200.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (3, '三级自护', '自理老人基础服务', 1000.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (4, '特级特护', '重症老人专项护理', 5500.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (5, '康复护理', '术后/慢病康复训练', 2600.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (6, '安宁疗护', '临终老人舒缓护理', 3600.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (7, '认知照护', '痴呆老人专属护理', 2300.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (8, '慢病管理', '三高老人健康管理', 1800.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (9, '高端护理', 'VIP老人尊享服务', 4200.00, '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `nursing_level` VALUES (16, '温柔服务', '温柔体贴的关心', 1000.00, '2026-07-05 17:08:08', '2026-07-07 23:01:53', 0);

-- ----------------------------
-- Table structure for nursing_record
-- ----------------------------
DROP TABLE IF EXISTS `nursing_record`;
CREATE TABLE `nursing_record`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `record_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '记录编号',
  `customer_id` bigint(20) NOT NULL COMMENT '客户ID',
  `item_id` bigint(20) NOT NULL COMMENT '项目ID',
  `nurse_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '护理人',
  `nursing_time` datetime NOT NULL COMMENT '护理时间',
  `result` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '结果',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_record_no`(`record_no` ASC, `deleted` ASC) USING BTREE,
  INDEX `fk_record_customer`(`customer_id` ASC) USING BTREE,
  INDEX `fk_record_item`(`item_id` ASC) USING BTREE,
  CONSTRAINT `fk_record_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_record_item` FOREIGN KEY (`item_id`) REFERENCES `nursing_item` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 26 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '护理记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of nursing_record
-- ----------------------------
INSERT INTO `nursing_record` VALUES (1, '1', 1, 1, '林护士', '2025-05-01 07:00:00', '已完成', '晨间护理：洗脸刷牙', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (2, '2', 2, 2, '何护士', '2025-05-01 19:00:00', '已完成', '晚间护理：洗脚擦身', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (3, '3', 3, 1, '高护士', '2025-05-01 10:00:00', '已完成', '皮肤护理：翻身按摩', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (4, '4', 4, 2, '罗护士', '2025-05-01 15:00:00', '已完成', '心理疏导：情绪安抚', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (5, '5', 5, 1, '郑护士', '2025-05-01 12:00:00', '已完成', '饮食照料：喂食助餐', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (6, '6', 6, 2, '韩护士', '2025-05-01 08:00:00', '已完成', '排泄护理：更换尿布', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (7, '7', 7, 1, '曹护士', '2025-05-01 09:00:00', '已完成', '康复训练：肢体活动', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (8, '8', 8, 2, '曾护士', '2025-05-01 08:00:00', '已完成', '血压监测：135/85mmHg', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (9, '9', 9, 1, '袁护士', '2025-05-01 07:30:00', '已完成', '血糖监测：6.2mmol/L', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (10, '10', 10, 2, '邓护士', '2025-05-01 14:00:00', '已完成', '理发服务：修剪整齐', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (11, '11', 11, 1, '许护士', '2025-05-01 16:00:00', '已完成', '助浴服务：温水清洁', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (12, '12', 12, 2, '傅护士', '2025-05-01 11:00:00', '已完成', '输液护理：静脉滴注', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (13, '13', 13, 1, '林护士', '2025-05-01 13:00:00', '已完成', '吸痰护理：呼吸道清理', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (14, '14', 14, 2, '何护士', '2025-05-01 10:00:00', '已完成', '导尿护理：尿路通畅', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (15, '15', 15, 1, '高护士', '2025-05-01 12:30:00', '已完成', '鼻饲护理：营养供给', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (16, '16', 16, 2, '罗护士', '2025-05-01 18:00:00', '已完成', '营养配餐：糖尿病餐', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (17, '17', 17, 1, '郑护士', '2025-05-01 15:30:00', '已完成', '理疗服务：红外线照射', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (18, '18', 18, 2, '韩护士', '2025-05-01 07:30:00', '已完成', '口腔护理：清洁杀菌', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (19, '19', 19, 1, '曹护士', '2025-05-01 20:00:00', '已完成', '临终护理：舒适关怀', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (20, '20', 20, 2, '曾护士', '2025-05-01 09:30:00', '已完成', '外出陪护：安全接送', '2026-06-04 14:50:40', '2026-06-04 14:50:40', 0);
INSERT INTO `nursing_record` VALUES (23, 'R20260705-001', 19, 35, '许护士', '2026-07-21 00:00:00', '正常', '很好', '2026-07-05 16:31:47', '2026-07-05 17:09:16', 1);
INSERT INTO `nursing_record` VALUES (24, 'R20260705-002', 20, 21, '傅护士', '2026-06-29 00:00:00', '已完成', '好好生活', '2026-07-05 17:09:32', '2026-07-05 17:09:35', 1);
INSERT INTO `nursing_record` VALUES (25, 'R20260707-001', 20, 21, '傅护士', '2026-07-07 00:00:00', '已完成', '恨', '2026-07-07 23:02:46', '2026-07-07 23:02:46', 0);

-- ----------------------------
-- Table structure for outing
-- ----------------------------
DROP TABLE IF EXISTS `outing`;
CREATE TABLE `outing`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `outing_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '外出编号',
  `customer_id` bigint(20) NOT NULL COMMENT '客户ID',
  `out_time` datetime NOT NULL COMMENT '外出时间',
  `expected_return_time` datetime NULL DEFAULT NULL COMMENT '预计返回',
  `actual_return_time` datetime NULL DEFAULT NULL COMMENT '实际返回',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '外出中' COMMENT '状态',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_outing_no`(`outing_no` ASC, `deleted` ASC) USING BTREE,
  INDEX `fk_outing_customer`(`customer_id` ASC) USING BTREE,
  CONSTRAINT `fk_outing_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 34 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '外出登记表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of outing
-- ----------------------------
INSERT INTO `outing` VALUES (1, 'OUT2025001', 1, '2025-05-02 08:30:00', '2025-05-02 12:00:00', '2025-05-02 11:30:00', '社区医院体检', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (2, 'OUT2025002', 2, '2025-05-03 09:00:00', '2025-05-03 17:00:00', '2025-05-03 16:30:00', '探望子女', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (3, 'OUT2025003', 3, '2025-05-04 08:00:00', '2025-05-04 12:30:00', '2025-05-04 12:00:00', '医院复查', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (4, 'OUT2025004', 4, '2025-05-05 10:00:00', '2025-05-05 16:00:00', NULL, '家属陪同散步', '外出中', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (5, 'OUT2025005', 5, '2025-05-06 08:30:00', '2025-05-06 11:00:00', '2025-05-06 10:30:00', '药店购药', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (6, 'OUT2025006', 6, '2025-05-07 09:30:00', '2025-05-07 15:00:00', '2025-05-07 14:30:00', '康复理疗', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (7, 'OUT2025007', 7, '2025-05-08 08:00:00', '2025-05-08 13:00:00', '2025-05-08 12:30:00', '吸氧治疗', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (8, 'OUT2025008', 8, '2025-05-09 14:00:00', '2025-05-09 17:00:00', '2025-05-09 16:30:00', '公园散步', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (9, 'OUT2025009', 9, '2025-05-10 08:30:00', '2025-05-10 12:00:00', '2025-05-10 11:30:00', '血脂检查', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (10, 'OUT2025010', 10, '2025-05-11 09:00:00', '2025-05-11 11:30:00', '2025-05-11 11:00:00', '眼科检查', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (11, 'OUT2025011', 11, '2025-05-12 08:00:00', '2025-05-12 14:00:00', '2025-05-12 13:30:00', '痛风理疗', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (12, 'OUT2025012', 12, '2025-05-13 07:30:00', '2025-05-13 12:00:00', '2025-05-13 11:30:00', '医院透析', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (13, 'OUT2025013', 13, '2025-05-14 10:00:00', '2025-05-14 16:00:00', NULL, '回老家探亲', '外出中', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (14, 'OUT2025014', 14, '2025-05-15 08:30:00', '2025-05-15 12:30:00', '2025-05-15 12:00:00', '心脏检查', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (15, 'OUT2025015', 15, '2025-05-16 09:30:00', '2025-05-16 11:00:00', '2025-05-16 10:30:00', '社区活动', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (16, 'OUT2025016', 16, '2025-05-17 08:00:00', '2025-05-17 13:00:00', '2025-05-17 12:30:00', '关节理疗', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (17, 'OUT2025017', 17, '2025-05-18 09:00:00', '2025-05-18 15:00:00', '2025-05-18 14:30:00', '康复训练', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (18, 'OUT2025018', 18, '2025-05-19 08:30:00', '2025-05-19 12:00:00', '2025-05-19 11:30:00', '血压检查', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (19, 'OUT2025019', 19, '2025-05-20 10:00:00', '2025-05-20 16:00:00', '2025-05-20 15:30:00', '家属陪同外出', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (20, 'OUT2025020', 20, '2025-05-21 09:30:00', '2025-05-21 11:30:00', '2025-05-21 11:00:00', '超市购物', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (21, 'OUT2025021', 1, '2025-06-01 08:30:00', '2025-06-01 12:00:00', NULL, '医院复诊', '外出中', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (22, 'OUT2025022', 2, '2025-06-02 09:00:00', '2025-06-02 17:00:00', '2025-06-02 16:30:00', '家庭聚会', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (23, 'OUT2025023', 3, '2025-06-03 08:00:00', '2025-06-03 12:30:00', '2025-06-03 12:00:00', '康复检查', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (24, 'OUT2025024', 4, '2025-06-04 10:00:00', '2025-06-04 16:00:00', NULL, '户外散心', '外出中', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (25, 'OUT2025025', 5, '2025-06-05 08:30:00', '2025-06-05 11:00:00', '2025-06-05 10:30:00', '疫苗接种', '已返回', '2026-06-04 15:00:12', '2026-06-04 15:00:12', 0);
INSERT INTO `outing` VALUES (31, 'O20260605-001', 20, '2026-06-11 00:00:00', '2026-06-16 00:00:00', '2026-07-07 22:28:13', '1', '已返回', '2026-06-05 15:12:26', '2026-07-07 22:28:41', 1);
INSERT INTO `outing` VALUES (32, 'O20260707-001', 33, '2026-07-07 00:00:00', '2026-07-07 00:00:00', '2026-07-07 22:16:23', '12', '已返回', '2026-07-07 22:04:31', '2026-07-07 22:18:09', 1);
INSERT INTO `outing` VALUES (33, 'O20260707-002', 20, '2026-07-07 00:00:00', '2026-07-09 00:00:00', '2026-07-07 22:28:37', '回家', '已返回', '2026-07-07 22:28:34', '2026-07-07 22:28:34', 0);

-- ----------------------------
-- Table structure for service_purchase
-- ----------------------------
DROP TABLE IF EXISTS `service_purchase`;
CREATE TABLE `service_purchase`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `customer_id` bigint(20) NOT NULL COMMENT '客户ID',
  `service_id` bigint(20) NOT NULL COMMENT '服务ID',
  `purchase_date` date NOT NULL COMMENT '购买日期',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '有效' COMMENT '状态',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_purchase_customer`(`customer_id` ASC) USING BTREE,
  INDEX `fk_purchase_service`(`service_id` ASC) USING BTREE,
  CONSTRAINT `fk_purchase_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_purchase_service` FOREIGN KEY (`service_id`) REFERENCES `care_service` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 24 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '服务购买表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of service_purchase
-- ----------------------------
INSERT INTO `service_purchase` VALUES (1, 1, 1, '2025-01-01', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (2, 2, 2, '2025-01-05', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (3, 3, 3, '2025-01-10', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (4, 4, 4, '2025-01-15', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (5, 5, 5, '2025-01-20', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (6, 6, 6, '2025-02-01', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (7, 7, 7, '2025-02-05', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (8, 8, 8, '2025-02-10', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (9, 9, 9, '2025-02-15', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (10, 10, 10, '2025-02-20', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (11, 11, 11, '2025-03-01', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (12, 12, 12, '2025-03-05', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (13, 13, 13, '2025-03-10', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (14, 14, 14, '2025-03-15', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (15, 15, 15, '2025-03-20', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (16, 16, 16, '2025-03-25', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (17, 17, 17, '2025-04-01', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (18, 18, 18, '2025-04-05', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (19, 19, 19, '2025-04-10', '已失效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (20, 20, 20, '2025-04-15', '有效', '2026-06-04 14:50:39', '2026-06-04 14:50:39', 0);
INSERT INTO `service_purchase` VALUES (21, 20, 19, '2026-06-10', '有效', '2026-06-05 12:00:13', '2026-06-05 12:00:16', 1);
INSERT INTO `service_purchase` VALUES (22, 19, 19, '2026-06-16', '有效', '2026-06-05 15:12:52', '2026-06-05 15:12:55', 1);
INSERT INTO `service_purchase` VALUES (23, 33, 9, '2026-07-08', '已结束', '2026-07-07 22:59:05', '2026-07-07 22:59:13', 0);

-- ----------------------------
-- Table structure for service_relation
-- ----------------------------
DROP TABLE IF EXISTS `service_relation`;
CREATE TABLE `service_relation`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `customer_id` bigint(20) NOT NULL COMMENT '客户ID',
  `manager_id` bigint(20) NOT NULL COMMENT '管家ID',
  `remark` varchar(70) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_customer_manager`(`customer_id` ASC, `manager_id` ASC) USING BTREE,
  INDEX `fk_relation_manager`(`manager_id` ASC) USING BTREE,
  CONSTRAINT `fk_relation_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_relation_manager` FOREIGN KEY (`manager_id`) REFERENCES `sys_user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '服务关系表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of service_relation
-- ----------------------------
INSERT INTO `service_relation` VALUES (1, 1, 3, '张管家负责张福顺日常服务', '2025-01-01 08:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (2, 2, 3, '张管家负责李桂兰日常服务', '2025-01-05 09:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (3, 3, 4, '王管家负责王建国康复服务', '2025-01-10 10:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (4, 4, 4, '王管家负责赵秀英看护服务', '2025-01-15 11:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (5, 5, 5, '刘管家负责孙永福基础服务', '2025-01-20 14:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (6, 6, 5, '刘管家负责周玉珍特级服务', '2025-02-01 15:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (7, 7, 6, '陈管家负责吴明远吸氧护理', '2025-02-05 16:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (8, 8, 6, '陈管家负责郑淑琴防跌倒服务', '2025-02-10 17:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (9, 9, 7, '赵管家负责马长海饮食管理', '2025-02-15 08:30:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (10, 10, 7, '赵管家负责朱秀莲视力辅助', '2025-02-20 09:30:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (11, 11, 8, '黄管家负责林德才理疗服务', '2025-03-01 10:30:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (12, 12, 8, '黄管家负责高凤兰透析陪同', '2025-03-05 11:30:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (13, 13, 3, '张管家负责罗振江饮食护理', '2025-03-10 14:30:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (14, 14, 4, '王管家负责韩桂英急救管理', '2025-03-15 15:30:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (15, 15, 5, '刘管家负责谢洪斌日常服务', '2025-03-20 16:30:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (16, 16, 6, '陈管家负责宋桂兰关节护理', '2025-03-25 17:30:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (17, 17, 7, '赵管家负责唐守义康复训练', '2025-04-01 08:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (18, 18, 8, '黄管家负责曹玉梅血压监测', '2025-04-05 09:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (19, 19, 3, '张管家负责曾庆山胰岛素护理', '2025-04-10 10:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (20, 20, 4, '王管家负责袁秀琴日常服务', '2025-04-15 11:00:00', '2026-06-04 14:50:40', 0);
INSERT INTO `service_relation` VALUES (27, 19, 8, NULL, '2026-06-05 15:18:07', '2026-06-05 15:18:17', 1);
INSERT INTO `service_relation` VALUES (28, 19, 22, NULL, '2026-06-08 10:57:50', '2026-06-08 10:57:53', 1);
INSERT INTO `service_relation` VALUES (29, 33, 22, NULL, '2026-07-07 22:58:34', '2026-07-07 22:58:34', 0);

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '手机号',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '密码',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '姓名',
  `age` int(11) NULL DEFAULT NULL COMMENT '年龄',
  `gender` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '性别',
  `role` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色',
  `enabled` tinyint(4) NULL DEFAULT 1 COMMENT '状态 1-正常 0-禁用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint(4) NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_phone`(`phone` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 41 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '系统用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES (1, '13900000001', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '系统管理员', 38, '男', 'ROLE_ADMIN', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (2, '13900000002', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '李主管', 36, '女', 'ROLE_ADMIN', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (3, '13900000010', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '张管家', 32, '女', 'ROLE_MANAGER', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (4, '13900000011', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '王管家', 30, '男', 'ROLE_MANAGER', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (5, '13900000012', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '刘管家', 29, '女', 'ROLE_MANAGER', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (6, '13900000013', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '陈管家', 33, '男', 'ROLE_MANAGER', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (7, '13900000014', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '赵管家', 28, '女', 'ROLE_MANAGER', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (8, '13900000015', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '黄管家', 31, '男', 'ROLE_MANAGER', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (9, '13900000100', '$2a$10$3aG97FhYi6ebvaJoI4Uc9uY.xouCli2z276pVdIFNOhaoz/2nk74i', '林护士', 24, '女', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-07-07 20:34:27', 0);
INSERT INTO `sys_user` VALUES (10, '13900000101', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '何护士', 25, '女', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (11, '13900000102', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '高护士', 26, '男', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (12, '13900000103', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '罗护士', 23, '女', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (13, '13900000104', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '郑护士', 27, '女', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (14, '13900000105', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '韩护士', 25, '男', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (15, '13900000106', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '曹护士', 24, '女', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (16, '13900000107', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '曾护士', 26, '女', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (17, '13900000108', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '袁护士', 28, '男', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (18, '13900000109', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '邓护士', 22, '女', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (19, '13900000110', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '许护士', 25, '女', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (20, '13900000111', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '傅护士', 27, '男', 'ROLE_NURSE', 1, '2026-06-04 14:50:39', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (21, '13800000000', '$2a$10$3aG97FhYi6ebvaJoI4Uc9uY.xouCli2z276pVdIFNOhaoz/2nk74i', '系统管理员', 42, '男', 'ROLE_ADMIN', 1, '2026-06-04 14:51:40', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (22, '13800000001', '$2a$10$LE0ZeR1zJuQ4iqum2ljFhurkwcKDw8GWH.z5vJH6fQJe8R93y8/ku', '健康管家', 35, '女', 'ROLE_MANAGER', 1, '2026-06-04 14:51:40', '2026-06-08 14:35:00', 0);
INSERT INTO `sys_user` VALUES (23, '13800000002', '$2a$10$atbXthsSqf3YvOMzaRYFk.XED35oSixl6EI5W2Z75Nozx78J1QMAG', '普通客户', 68, '男', 'ROLE_USER', 1, '2026-06-04 14:51:40', '2026-06-04 21:00:42', 0);
INSERT INTO `sys_user` VALUES (29, '13460772822', '$2a$10$lD9W1DlgGtRo9PHI5QLoNOXKNxbu3YLHpYLuu2I7qZdT9ctpfToQ', '劳动法', 60, '男', 'ROLE_USER', 1, '2026-06-08 10:43:43', '2026-07-05 17:15:22', 1);
INSERT INTO `sys_user` VALUES (30, '132132132', '', '2131', 21, '男', 'ROLE_USER', 1, '2026-07-05 17:15:34', '2026-07-05 17:15:36', 1);
INSERT INTO `sys_user` VALUES (31, '138787979822', '1234546', '刘伍', 67, '男', 'ROLE_USER', 1, '2026-07-06 22:04:14', '2026-07-06 22:04:14', 0);
INSERT INTO `sys_user` VALUES (32, '13000000004', '$2a$10$og964kNvBbPUz9b4zpSJOOaMud6Ivr3bVhZzVmP7fRr5rm9k60Mw2', '李八', 60, '男', 'ROLE_USER', 1, '2026-07-06 22:17:20', '2026-07-06 22:17:20', 0);
INSERT INTO `sys_user` VALUES (33, '13530002379', '$2a$10$Fs5QJ/iyXikKnOlVNV8bFeCY.13FiryMy6PiH2ef6BbC3/9R9cNoS', '周建宏', 60, '女', 'ROLE_USER', 1, '2026-07-06 22:30:18', '2026-07-06 22:30:18', 0);
INSERT INTO `sys_user` VALUES (34, '13020002908', '$2a$10$qqmJBUXzAxykCQHQCXneFuWl3WSiWAOkSLmCK2mLv9Qqo4u7ddfwK', '王五', 60, '男', 'ROLE_USER', 1, '2026-07-06 22:39:17', '2026-07-06 22:39:17', 0);
INSERT INTO `sys_user` VALUES (35, '13413454554', '$2a$10$nnZmt/1dJL8L8cFOhUNQqujg.IOCROVfAcNQPtfNU.EjtaDIurINa', '周六', 60, '男', 'ROLE_USER', 1, '2026-07-06 22:40:18', '2026-07-06 22:40:18', 0);
INSERT INTO `sys_user` VALUES (36, '18903420403', '$2a$10$CGsPsjUMCojYKl61IwDoxOC6s77lQx.T2DYv8DPGRhZ7lolLHueLe', '刘久', 63, '男', 'ROLE_NURSE', 1, '2026-07-06 22:40:48', '2026-07-07 20:34:25', 0);
INSERT INTO `sys_user` VALUES (40, '13460089092', '123456', '张海涛', 22, '女', 'ROLE_NURSE', 1, '2026-07-07 23:07:30', '2026-07-08 01:47:55', 0);

-- ============================================================
-- 阶段 1 / Sprint 1 迁移（与 docker/mysql/init/04-phase1-sprint1.sql 同源）
-- ============================================================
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

-- 演示数据：入住风险评估（关联 customer 老人与 sys_user 确认人）
INSERT INTO `admission_risk`
  (`elder_id`, `risk_level`, `risk_reasons`, `care_points`, `missing_info`, `ai_model_version`, `confirm_by`, `confirm_at`, `review_at`, `remark`, `created_by`, `updated_by`, `create_time`, `update_time`, `deleted`)
VALUES
(1, '中',
 '78岁，高血压病史十余年，近两周血压波动在 150/95mmHg 左右；夜间如厕次数增多，存在跌倒风险。',
 '每日早晚监测血压并记录；起床遵循"三个半分钟"原则；卫生间铺设防滑垫并加装扶手。',
 '近一个月居家血压自测记录不完整，需补测一周基线数据。',
 'glm-5.3', 2, '2026-11-21 10:15:00', '2026-12-21 00:00:00',
 '入住满一年年度复评：AI 评估结果经护理主管确认。', 2, 2, '2026-11-21 09:40:00', '2026-11-21 10:15:00', 0),
(2, '高',
 '82岁，2型糖尿病，下肢行动不便；本周两次餐前血糖低于 4.5mmol/L，低血糖风险高；足部皮肤干燥伴皲裂。',
 '三餐前及睡前监测血糖并登记；足部每日检查、温水泡脚后保湿；离床活动全程陪同，夜间加床挡。',
 '近三个月糖化血红蛋白结果未归档，暂无法评估长期控糖效果。',
 'glm-5.3', 2, '2026-11-22 14:30:00', '2026-12-22 00:00:00',
 'AI 评估结果经护理主管确认，低血糖处置流程已同步当班护理员。', 2, 2, '2026-11-22 14:05:00', '2026-11-22 14:30:00', 0),
(3, '高',
 '75岁，脑梗术后三个月，右侧肢体偏瘫，肌力Ⅲ级；长期卧床，压疮风险评估为高危；吞咽功能减弱。',
 '每2小时翻身一次并检查受压部位；进食取半卧位、食物糊化处理；每日康复训练不少于40分钟。',
 '出院小结中康复方案记录不完整，需联系家属补充出院评估报告。',
 'glm-5.3', 2, '2026-11-23 09:00:00', '2026-12-08 00:00:00',
 '近期术后转入：AI 评估结果经护理主管确认，两周内完成首次正式复评。', 2, 2, '2026-11-23 08:30:00', '2026-11-23 09:00:00', 0),
(4, '高',
 '80岁，中度认知障碍，有走失史一次；偶有拒绝服药情况；夜间偶发躁动。',
 '佩戴定位手环；服药由护理员看服到口并双人核对；夜间每小时巡房，躁动时按照护计划安抚处置。',
 '家属尚未提供近半年认知量表随访评分。',
 'glm-5.3', 3, '2026-11-24 16:00:00', '2026-12-24 00:00:00',
 'AI 评估结果经健康管家确认，走失应急预案已演练告知。', 3, 3, '2026-11-24 15:30:00', '2026-11-24 16:00:00', 0),
(5, '低',
 '72岁，身体状况良好，生活完全自理；仅存在与年龄相关的一般性跌倒风险。',
 '按自理老人常规巡查频次执行；鼓励参加每日晨间活动；按季度组织健康体检。',
 '暂无重大信息缺口。',
 'glm-5.3', 3, '2026-11-25 11:00:00', '2027-02-25 00:00:00',
 '低风险老人，按季度复评即可：AI 评估结果经健康管家确认。', 3, 3, '2026-11-25 10:45:00', '2026-11-25 11:00:00', 0),
(6, '高',
 '85岁，帕金森病中期，吞咽困难伴呛咳；近一个月体重下降 1.5kg；步态冻结明显，跌倒风险极高。',
 '饮食全部改为糊状并分小口喂食；进食时保持坐位30度以上；床挡常备，离床全程搀扶。',
 '神经内科复诊后用药刚调整，药物反应观察记录待补充。',
 'glm-5.3', NULL, NULL, '2026-12-10 00:00:00',
 'AI 评估完成，待护理主管确认后生效。', 3, 3, '2026-11-27 09:10:00', '2026-11-27 09:10:00', 0),
(7, '中',
 '76岁，慢性阻塞性肺病，需持续低流量吸氧；夜间血氧饱和度偶低于 90%。',
 '持续低流量吸氧并每日校对流量；夜间每2小时巡测血氧；病房每日通风两次、注意保暖。',
 '近半年肺功能检查报告缺失，已提醒家属携带既往资料。',
 'glm-5.3', 2, '2026-11-26 15:20:00', '2026-12-26 00:00:00',
 'AI 评估结果经护理主管确认，夜间巡测要求已排入当班任务。', 2, 2, '2026-11-26 14:50:00', '2026-11-26 15:20:00', 0),
(8, '中',
 '79岁，重度骨质疏松（骨密度T值 -3.2），使用助行器活动，骨折风险较高。',
 '活动区域保持地面干燥无障碍；外出检查使用轮椅转运；遵医嘱补充钙剂与维生素D，增加日晒。',
 '本年度骨密度复查尚未预约。',
 'glm-5.3', NULL, NULL, '2026-12-15 00:00:00',
 'AI 评估完成，待护理主管确认后生效。', 3, 3, '2026-11-28 10:00:00', '2026-11-28 10:00:00', 0);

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
-- ============================================================
-- 阶段 1 / Sprint 2 迁移（与 docker/mysql/init/05-phase1-sprint2.sql 同源，含审计列）
-- ============================================================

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

-- 家属服务补充数据：覆盖演示家属账号 13800000002（张晓兰）授权的老人 1/6，
-- 保证家属端「探视登记/沟通记录/意见投诉」三页均有可见数据
INSERT INTO `family_visit` (`elder_id`,`visitor_name`,`relation`,`visit_time`,`headcount`,`items`,`record_by`,`deleted`)
SELECT 1,'张晓兰','女儿','2026-11-08 09:30:00',1,'月饼/换洗衣物',4,0
WHERE NOT EXISTS (SELECT 1 FROM `family_visit` v WHERE v.elder_id=1 AND v.visit_time='2026-11-08 09:30:00' AND v.deleted=0);
INSERT INTO `family_visit` (`elder_id`,`visitor_name`,`relation`,`visit_time`,`headcount`,`items`,`record_by`,`deleted`)
SELECT 6,'张晓兰','侄女','2026-11-25 14:00:00',2,'水果/保暖用品',6,0
WHERE NOT EXISTS (SELECT 1 FROM `family_visit` v WHERE v.elder_id=6 AND v.visit_time='2026-11-25 14:00:00' AND v.deleted=0);
INSERT INTO `family_communication` (`elder_id`,`channel`,`contact_name`,`comm_time`,`content`,`conclusion`,`handler_id`,`deleted`)
SELECT 1,'电话','张晓兰','2026-11-26 16:30:00','询问父亲近期血压与睡眠情况','已说明血压波动已加强监测，睡眠正常',4,0
WHERE NOT EXISTS (SELECT 1 FROM `family_communication` c WHERE c.elder_id=1 AND c.comm_time='2026-11-26 16:30:00' AND c.deleted=0);
INSERT INTO `family_communication` (`elder_id`,`channel`,`contact_name`,`comm_time`,`content`,`conclusion`,`handler_id`,`deleted`)
SELECT 6,'微信','张晓兰','2026-11-21 11:00:00','反映姑姑念家，希望多安排文娱活动','已登记需求，纳入下周活动计划',6,0
WHERE NOT EXISTS (SELECT 1 FROM `family_communication` c WHERE c.elder_id=6 AND c.comm_time='2026-11-21 11:00:00' AND c.deleted=0);
INSERT INTO `family_feedback` (`elder_id`,`feedback_type`,`content`,`assignee_id`,`deadline`,`status`,`result`,`deleted`)
SELECT 1,'意见','建议康复活动增加太极拳课程','4','2026-12-15 00:00:00','已办结','已排入12月活动计划，邀请家属观摩',0
WHERE NOT EXISTS (SELECT 1 FROM `family_feedback` f WHERE f.elder_id=1 AND f.content LIKE '%太极拳%' AND f.deleted=0);
INSERT INTO `family_feedback` (`elder_id`,`feedback_type`,`content`,`assignee_id`,`deadline`,`status`,`result`,`deleted`)
SELECT 6,'投诉','反映房间暖气不足','6','2026-12-05 00:00:00','处理中','已报修，预计本周内完成检修',0
WHERE NOT EXISTS (SELECT 1 FROM `family_feedback` f WHERE f.elder_id=6 AND f.content LIKE '%暖气%' AND f.deleted=0);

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

-- ============================================================
-- 阶段 2 / Sprint 1 迁移（与 docker/mysql/init/06-phase2-sprint1.sql 同源，含审计列）
-- ============================================================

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

-- ============================================================
-- 演示数据补充（与 docker/mysql/init/07-demo-checkin.sql 同源，幂等）
-- ============================================================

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

-- ============================================================
-- 批次:P0 上线门禁(P0-1~P0-7)数据库变更
-- ============================================================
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

SET FOREIGN_KEY_CHECKS = 1;



-- ============================================================
-- 演示数据补充：餐饮活动 / 护理服务 / 负责区域（与 docker/mysql/init/10 同步）
-- ============================================================

-- ============================================================
-- 演示数据补充：餐饮活动 / 护理服务 / 负责区域
-- 关联 03-neusoft-schema.sql 的 customer、sys_user、nursing_item、nurse_area
--   staff.id 与 sys_user.id 平行（04 脚本按用户顺序回填）：
--   2 李主管 / 3 张管家 / 4 王管家 / 5 刘管家 / 6 陈管家 / 9-20 护士
-- 全部语句幂等（WHERE NOT EXISTS / 定值 UPDATE），可重复执行
-- ============================================================


-- ------------------------------------------------------------
-- 0. 负责区域：补充单元编号与楼层（列由 04 脚本添加，种子行当时为 NULL）
-- ------------------------------------------------------------
UPDATE `nurse_area` SET `unit_no` = 'NCU-01', `floor_no` = 1 WHERE `area_name` = '一楼普通区' AND `deleted` = 0;
UPDATE `nurse_area` SET `unit_no` = 'NCU-02', `floor_no` = 2 WHERE `area_name` = '二楼特护区' AND `deleted` = 0;
UPDATE `nurse_area` SET `unit_no` = 'NCU-03', `floor_no` = 3 WHERE `area_name` = '三楼康复区' AND `deleted` = 0;
UPDATE `nurse_area` SET `unit_no` = 'NCU-04', `floor_no` = 4 WHERE `area_name` = '四楼认知区' AND `deleted` = 0;
UPDATE `nurse_area` SET `unit_no` = 'NCU-05', `floor_no` = 5 WHERE `area_name` = '五楼安宁区' AND `deleted` = 0;
UPDATE `nurse_area` SET `unit_no` = 'NCU-06', `floor_no` = 6 WHERE `area_name` = '六楼日间区' AND `deleted` = 0;
-- 软删除 GUI 测试期误建的无效区域行（与种子中已删除的行 11 同样处理）
UPDATE `nurse_area` SET `deleted` = 1 WHERE `area_name` = '河北工程大学2c107' AND `deleted` = 0;

-- ------------------------------------------------------------
-- 1. 活动计划（activity）
-- ------------------------------------------------------------
INSERT INTO `activity` (`title`,`activity_type`,`start_time`,`end_time`,`location`,`capacity`,`organizer_id`,`status`,`remark`,`deleted`)
SELECT '棋类友谊赛','文体活动','2026-11-15 09:00:00','2026-11-15 11:30:00','文娱室',16,4,'已结束','象棋、跳棋分组循环赛',0
WHERE NOT EXISTS (SELECT 1 FROM `activity` a WHERE a.`title`='棋类友谊赛' AND a.`deleted`=0);

INSERT INTO `activity` (`title`,`activity_type`,`start_time`,`end_time`,`location`,`capacity`,`organizer_id`,`status`,`remark`,`deleted`)
SELECT '怀旧老歌会','心理慰藉','2026-11-26 15:00:00','2026-11-26 16:30:00','活动大厅',25,5,'已结束','演唱六七十年代经典歌曲，唤起美好回忆',0
WHERE NOT EXISTS (SELECT 1 FROM `activity` a WHERE a.`title`='怀旧老歌会' AND a.`deleted`=0);

INSERT INTO `activity` (`title`,`activity_type`,`start_time`,`end_time`,`location`,`capacity`,`organizer_id`,`status`,`remark`,`deleted`)
SELECT '太极晨练小组','文体活动','2026-12-01 07:30:00','2026-12-01 08:30:00','中心花园',20,3,'进行中','每日晨间八段锦与简化太极拳练习',0
WHERE NOT EXISTS (SELECT 1 FROM `activity` a WHERE a.`title`='太极晨练小组' AND a.`deleted`=0);

INSERT INTO `activity` (`title`,`activity_type`,`start_time`,`end_time`,`location`,`capacity`,`organizer_id`,`status`,`remark`,`deleted`)
SELECT '冬季防跌倒健康讲座','健康教育','2026-12-08 09:30:00','2026-12-08 11:00:00','多功能厅',40,3,'报名中','联合社区医院康复师讲解冬季防跌倒要点',0
WHERE NOT EXISTS (SELECT 1 FROM `activity` a WHERE a.`title`='冬季防跌倒健康讲座' AND a.`deleted`=0);

INSERT INTO `activity` (`title`,`activity_type`,`start_time`,`end_time`,`location`,`capacity`,`organizer_id`,`status`,`remark`,`deleted`)
SELECT '手工剪纸工作坊','文体活动','2026-12-10 14:30:00','2026-12-10 16:00:00','手工室',15,6,'待报名','窗花剪纸制作，成品布置各楼层公共区域',0
WHERE NOT EXISTS (SELECT 1 FROM `activity` a WHERE a.`title`='手工剪纸工作坊' AND a.`deleted`=0);

INSERT INTO `activity` (`title`,`activity_type`,`start_time`,`end_time`,`location`,`capacity`,`organizer_id`,`status`,`remark`,`deleted`)
SELECT '圣诞联欢会','节日庆祝','2026-12-24 14:00:00','2026-12-24 16:30:00','活动大厅',60,4,'报名中','合唱、小游戏与茶点，欢迎家属共同参加',0
WHERE NOT EXISTS (SELECT 1 FROM `activity` a WHERE a.`title`='圣诞联欢会' AND a.`deleted`=0);

-- ------------------------------------------------------------
-- 2. 活动参与记录（activity_participation）
-- ------------------------------------------------------------
-- 重阳节敬老茶话会（已结束）
INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,1,'报名','已参与','情绪积极，主动表演了一段京剧','精神状态良好',0
FROM `activity` a WHERE a.`title`='重阳节敬老茶话会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=1 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,2,'报名','已参与','情绪平稳，全程微笑','与儿子视频分享了活动照片',0
FROM `activity` a WHERE a.`title`='重阳节敬老茶话会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=2 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,3,'报名','已参与','情绪积极，专注度高','茶话会上讲述年轻时工作经历',0
FROM `activity` a WHERE a.`title`='重阳节敬老茶话会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=3 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,4,'报名','缺席','情绪低落','当天血压偏高，在房间休息未参加',0
FROM `activity` a WHERE a.`title`='重阳节敬老茶话会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=4 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,5,'报名','已参与','情绪积极，主动协助布置会场','表现活跃',0
FROM `activity` a WHERE a.`title`='重阳节敬老茶话会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=5 AND p.`deleted`=0);

-- 棋类友谊赛（已结束）
INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,5,'报名','已参与','情绪积极，胜负欲强','象棋组获得第二名',0
FROM `activity` a WHERE a.`title`='棋类友谊赛' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=5 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,7,'报名','已参与','情绪积极','跳棋组进入决赛',0
FROM `activity` a WHERE a.`title`='棋类友谊赛' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=7 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,9,'报名','已参与','情绪平稳','围棋组观战为主',0
FROM `activity` a WHERE a.`title`='棋类友谊赛' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=9 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,10,'报名','提前离开','情绪平稳','中途视力疲劳，由护理员陪同回房休息',0
FROM `activity` a WHERE a.`title`='棋类友谊赛' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=10 AND p.`deleted`=0);

-- 怀旧老歌会（已结束）
INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,6,'报名','已参与','情绪积极，全程跟唱','《甜蜜蜜》引起全场合唱',0
FROM `activity` a WHERE a.`title`='怀旧老歌会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=6 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,8,'意向','已参与','情绪安定','护理员鼓励后参加，状态好于预期',0
FROM `activity` a WHERE a.`title`='怀旧老歌会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=8 AND p.`deleted`=0);

-- 秋季书法兴趣班（报名中）
INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,1,'报名',NULL,NULL,'已有毛笔字基础，期待开课',0
FROM `activity` a WHERE a.`title`='秋季书法兴趣班' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=1 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,9,'报名',NULL,NULL,'希望练习隶书',0
FROM `activity` a WHERE a.`title`='秋季书法兴趣班' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=9 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,10,'意向',NULL,NULL,'视力障碍需大字帖，家属已同意陪同',0
FROM `activity` a WHERE a.`title`='秋季书法兴趣班' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=10 AND p.`deleted`=0);

-- 圣诞联欢会（报名中）
INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,3,'报名',NULL,NULL,'家属表示当日到院陪同参加',0
FROM `activity` a WHERE a.`title`='圣诞联欢会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=3 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,5,'报名',NULL,NULL,'主动报名担任游戏环节裁判',0
FROM `activity` a WHERE a.`title`='圣诞联欢会' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=5 AND p.`deleted`=0);

-- 冬季防跌倒健康讲座（报名中）
INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,2,'报名',NULL,NULL,'重点关注防跌倒内容',0
FROM `activity` a WHERE a.`title`='冬季防跌倒健康讲座' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=2 AND p.`deleted`=0);

INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,8,'报名',NULL,NULL,'骨质疏松老人重点听课对象',0
FROM `activity` a WHERE a.`title`='冬季防跌倒健康讲座' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=8 AND p.`deleted`=0);

-- 手工剪纸工作坊（待报名）：示范"放弃"意向
INSERT INTO `activity_participation` (`activity_id`,`elder_id`,`intent`,`actual_status`,`mood`,`remark`,`deleted`)
SELECT a.id,10,'放弃',NULL,NULL,'视力障碍不便参加剪纸，改报健康讲座',0
FROM `activity` a WHERE a.`title`='手工剪纸工作坊' AND a.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `activity_participation` p WHERE p.`activity_id`=a.id AND p.`elder_id`=10 AND p.`deleted`=0);

-- ------------------------------------------------------------
-- 3. 关怀摘要（care_summary）— 2026-11 周期
-- ------------------------------------------------------------
INSERT INTO `care_summary` (`elder_id`,`period`,`summary`,`activity_suggestions`,`source_refs`,`confirm_by`,`confirm_at`,`push_status`,`deleted`)
SELECT 2,'2026-11','本月饮食按糖尿病餐执行，血糖总体平稳，两周出现两次餐前低血糖已调整加餐方案；参加重阳节茶话会与怀旧老歌会情绪积极；夜间如厕需搀扶，未发生跌倒。','建议继续参加怀旧主题活动；鼓励报名太极晨练小组（坐式八段锦）；冬季防跌倒讲座务必参加。','meal:本月;activity:重阳节/老歌会;record:夜间巡房',2,'2026-11-29 16:00:00','已阅读',0
WHERE NOT EXISTS (SELECT 1 FROM `care_summary` s WHERE s.`elder_id`=2 AND s.`period`='2026-11' AND s.`deleted`=0);

INSERT INTO `care_summary` (`elder_id`,`period`,`summary`,`activity_suggestions`,`source_refs`,`confirm_by`,`confirm_at`,`push_status`,`deleted`)
SELECT 3,'2026-11','脑梗术后康复训练坚持良好，右侧肢体肌力较上月改善；翻身按计划执行无压疮；棋类友谊赛观战情绪愉悦；吞咽功能仍弱，进食需糊化处理。','建议增加上肢精细动作训练；安排家属视频通话每周不少于两次；继续棋类观战类社交活动。','record:康复训练/翻身;activity:棋类赛;assessment:肌力复评',2,'2026-11-29 10:30:00','已推送',0
WHERE NOT EXISTS (SELECT 1 FROM `care_summary` s WHERE s.`elder_id`=3 AND s.`period`='2026-11' AND s.`deleted`=0);

INSERT INTO `care_summary` (`elder_id`,`period`,`summary`,`activity_suggestions`,`source_refs`,`confirm_by`,`confirm_at`,`push_status`,`deleted`)
SELECT 4,'2026-11','认知障碍进展平稳，定向力无明显下降；重阳节当日因血压偏高缺席活动，其余时间情绪安定；夜间躁动两次，安抚后缓解；服药依从性良好。','建议维持每日认知训练卡片；怀旧疗法类活动继续参加；建议家属本月到院探视不少于一次。','record:认知训练/夜间巡房;incident:血压偏高观察',3,'2026-11-28 15:00:00','已推送',0
WHERE NOT EXISTS (SELECT 1 FROM `care_summary` s WHERE s.`elder_id`=4 AND s.`period`='2026-11' AND s.`deleted`=0);

INSERT INTO `care_summary` (`elder_id`,`period`,`summary`,`activity_suggestions`,`source_refs`,`confirm_by`,`confirm_at`,`push_status`,`deleted`)
SELECT 5,'2026-11','本月完全自理，各项生命体征正常；参加重阳节茶话会、棋类友谊赛（获象棋组第二名）表现活跃，多次主动协助活动组织。','推荐担任圣诞联欢会游戏环节裁判；参加手工剪纸工作坊；保持每日太极晨练。','activity:茶话会/棋类赛;record:常规巡查',3,'2026-11-27 11:00:00','已阅读',0
WHERE NOT EXISTS (SELECT 1 FROM `care_summary` s WHERE s.`elder_id`=5 AND s.`period`='2026-11' AND s.`deleted`=0);

INSERT INTO `care_summary` (`elder_id`,`period`,`summary`,`activity_suggestions`,`source_refs`,`confirm_by`,`confirm_at`,`push_status`,`deleted`)
SELECT 6,'2026-11','帕金森症状进入中期，吞咽困难加重，本月体重下降 1.5kg 已启动糊状饮食；步态冻结偶发，未发生跌倒；怀旧老歌会全程跟唱情绪积极。','建议音乐疗法每周两次；参与坐式太极晨练；建议家属每周视频关怀并录制熟悉老歌播放。','meal:糊状饮食执行;record:体重监测;activity:老歌会',NULL,NULL,'待推送',0
WHERE NOT EXISTS (SELECT 1 FROM `care_summary` s WHERE s.`elder_id`=6 AND s.`period`='2026-11' AND s.`deleted`=0);

-- ------------------------------------------------------------
-- 4. 护理计划（care_plan）
-- ------------------------------------------------------------
INSERT INTO `care_plan` (`elder_id`,`plan_no`,`plan_name`,`care_level`,`start_date`,`end_date`,`content`,`status`,`review_by`,`review_at`,`deleted`)
SELECT 2,'CP-ELDER02-001','糖尿病照护一级计划','介护一级','2026-11-01','2027-04-30','三餐前后监测血糖并登记，低血糖应急处置；饮食按糖尿病餐执行，足部每日检查；离床活动全程陪同。','执行中',2,'2026-11-01 09:00:00',0
WHERE NOT EXISTS (SELECT 1 FROM `care_plan` c WHERE c.`plan_no`='CP-ELDER02-001' AND c.`deleted`=0);

INSERT INTO `care_plan` (`elder_id`,`plan_no`,`plan_name`,`care_level`,`start_date`,`end_date`,`content`,`status`,`review_by`,`review_at`,`deleted`)
SELECT 3,'CP-ELDER03-001','脑梗术后康复计划','介护二级','2026-11-15','2027-05-14','每2小时翻身防压疮；右侧肢体康复训练每日一次；进食半卧位糊状饮食；吞咽功能每周评估。','执行中',2,'2026-11-15 14:00:00',0
WHERE NOT EXISTS (SELECT 1 FROM `care_plan` c WHERE c.`plan_no`='CP-ELDER03-001' AND c.`deleted`=0);

INSERT INTO `care_plan` (`elder_id`,`plan_no`,`plan_name`,`care_level`,`start_date`,`end_date`,`content`,`status`,`review_by`,`review_at`,`deleted`)
SELECT 4,'CP-ELDER04-001','认知障碍专护计划','介护二级','2026-11-01','2027-04-30','24小时专人看护，佩戴定位手环防走失；每日认知训练；服药看服到口；夜间每小时巡房。','执行中',3,'2026-11-01 15:30:00',0
WHERE NOT EXISTS (SELECT 1 FROM `care_plan` c WHERE c.`plan_no`='CP-ELDER04-001' AND c.`deleted`=0);

INSERT INTO `care_plan` (`elder_id`,`plan_no`,`plan_name`,`care_level`,`start_date`,`end_date`,`content`,`status`,`review_by`,`review_at`,`deleted`)
SELECT 5,'CP-ELDER05-001','自理老人常规照护计划','自理','2026-12-01','2027-05-31','每日晨间基础护理；生命体征每月监测；鼓励参加集体活动；季度健康体检。','待审核',NULL,NULL,0
WHERE NOT EXISTS (SELECT 1 FROM `care_plan` c WHERE c.`plan_no`='CP-ELDER05-001' AND c.`deleted`=0);

INSERT INTO `care_plan` (`elder_id`,`plan_no`,`plan_name`,`care_level`,`start_date`,`end_date`,`content`,`status`,`review_by`,`review_at`,`deleted`)
SELECT 6,'CP-ELDER06-001','帕金森特级照护计划','介护一级','2026-11-10','2027-05-09','饮食全部糊化并小口喂食；每2小时翻身；床挡常备防跌倒；用药反应每日观察记录。','执行中',2,'2026-11-10 10:00:00',0
WHERE NOT EXISTS (SELECT 1 FROM `care_plan` c WHERE c.`plan_no`='CP-ELDER06-001' AND c.`deleted`=0);

-- ------------------------------------------------------------
-- 5. 计划项目（care_plan_item）— nursing_item：1 晨间基础护理 / 2 晚间舒适护理
--    3 饮食协助照料 / 5 皮肤压疮护理 / 6 肢体康复训练 / 7 生命体征监测 / 8 血糖监测护理
-- ------------------------------------------------------------
-- 李桂兰：血糖监测 + 饮食协助 + 晚间舒适
INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,8,'每日1次','08:00','餐前血糖测量并登记，低于 4.5mmol/L 立即报告',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER02-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=8 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,3,'每日1次','11:30','糖尿病餐分餐核对，进食速度不宜过快',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER02-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=3 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,2,'每日1次','20:00','睡前足部检查与保湿，协助泡脚水温不超过 40℃',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER02-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=2 AND pi.`deleted`=0);

-- 王建国：压疮翻身 + 康复训练 + 饮食协助
INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,5,'每2小时1次','08:00','左侧卧与仰卧交替，检查骶尾部皮肤并记录',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER03-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=5 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,6,'每日1次','10:00','右上肢抓握与下肢踏车训练各20分钟，记录肌力变化',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER03-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=6 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,3,'每日1次','11:30','半卧位进食，食物糊化，小口慢喂防呛咳',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER03-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=3 AND pi.`deleted`=0);

-- 赵秀英：晨间护理 + 生命体征 + 晚间护理
INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,1,'每日1次','07:00','协助洗漱更衣，全程一对一陪同防走失',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER04-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=1 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,7,'每日1次','08:30','晨间血压体温测量，异常立即报告主管',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER04-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=7 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,2,'每日1次','20:00','睡前安抚，躁动时按照护计划处置并记录',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER04-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=2 AND pi.`deleted`=0);

-- 孙永福：晨间护理 + 生命体征（待审核计划）
INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,1,'每日1次','07:00','自理老人晨间巡查提醒',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER05-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=1 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,7,'每月1次','09:00','月度健康监测并更新健康档案',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER05-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=7 AND pi.`deleted`=0);

-- 周玉珍：压疮翻身 + 饮食协助 + 生命体征
INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,5,'每2小时1次','08:00','翻身时注意步态冻结时段防护，检查全身受压部位',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER06-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=5 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,3,'每日1次','11:30','糊状饮食小口喂食，进食中观察吞咽情况',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER06-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=3 AND pi.`deleted`=0);

INSERT INTO `care_plan_item` (`care_plan_id`,`nursing_item_id`,`frequency`,`execution_time`,`requirements`,`deleted`)
SELECT cp.id,7,'每日1次','16:00','午后血压与血氧监测，关注体位性低血压',0
FROM `care_plan` cp WHERE cp.`plan_no`='CP-ELDER06-001' AND cp.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_plan_item` pi WHERE pi.`care_plan_id`=cp.id AND pi.`nursing_item_id`=7 AND pi.`deleted`=0);

-- ------------------------------------------------------------
-- 6. 照护任务（care_task）— 以 2026-11-30 当班为例
--    staff：9 林护士 / 10 何护士 / 11 高护士 / 12 罗护士 / 13 郑护士 /
--           14 韩护士 / 15 曹护士 / 16 曾护士
-- ------------------------------------------------------------
-- 张福顺（elder 1，既有计划 CP-ELDER01-001）
INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 1, pi.nursing_item_id, 10, '2026-11-30 08:00:00','2026-11-30 09:00:00','COMPLETED',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER01-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=1 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 08:00:00' AND t.`deleted`=0);

INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 1, pi.nursing_item_id, 11, '2026-11-30 14:00:00','2026-11-30 15:00:00','IN_PROGRESS',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER01-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=2 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 14:00:00' AND t.`deleted`=0);

-- 李桂兰（elder 2）
INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 2, pi.nursing_item_id, 9, '2026-11-30 08:00:00','2026-11-30 08:30:00','COMPLETED',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER02-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=8 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 08:00:00' AND t.`deleted`=0);

INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 2, pi.nursing_item_id, 10, '2026-11-30 11:30:00','2026-11-30 12:30:00','ASSIGNED',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER02-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=3 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 11:30:00' AND t.`deleted`=0);

-- 王建国（elder 3）
INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 3, pi.nursing_item_id, 12, '2026-11-30 08:00:00','2026-11-30 08:30:00','COMPLETED',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER03-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=5 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 08:00:00' AND t.`deleted`=0);

INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 3, pi.nursing_item_id, 12, '2026-11-30 10:00:00','2026-11-30 11:00:00','COMPLETED',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER03-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=6 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 10:00:00' AND t.`deleted`=0);

INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 3, pi.nursing_item_id, 13, '2026-11-30 11:30:00','2026-11-30 12:30:00','IN_PROGRESS',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER03-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=3 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 11:30:00' AND t.`deleted`=0);

-- 赵秀英（elder 4）
INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 4, pi.nursing_item_id, 14, '2026-11-30 07:00:00','2026-11-30 08:00:00','COMPLETED',3,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER04-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=1 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 07:00:00' AND t.`deleted`=0);

INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 4, pi.nursing_item_id, 14, '2026-11-30 08:30:00','2026-11-30 09:00:00','COMPLETED',3,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER04-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=7 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 08:30:00' AND t.`deleted`=0);

INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 4, pi.nursing_item_id, 15, '2026-11-30 20:00:00','2026-11-30 21:00:00','PENDING',3,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER04-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=2 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 20:00:00' AND t.`deleted`=0);

-- 周玉珍（elder 6）：含一条 OVERDUE 逾期任务，演示逾期提醒
INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 6, pi.nursing_item_id, 16, '2026-11-30 08:00:00','2026-11-30 08:30:00','OVERDUE',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER06-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=5 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 08:00:00' AND t.`deleted`=0);

INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 6, pi.nursing_item_id, 16, '2026-11-30 11:30:00','2026-11-30 12:30:00','ASSIGNED',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER06-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=3 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 11:30:00' AND t.`deleted`=0);

INSERT INTO `care_task` (`care_plan_id`,`care_plan_item_id`,`elder_id`,`nursing_item_id`,`staff_id`,`scheduled_time`,`deadline`,`status`,`created_by`,`deleted`)
SELECT pi.care_plan_id, pi.id, 6, pi.nursing_item_id, 9, '2026-11-30 16:00:00','2026-11-30 16:30:00','PENDING',2,0
FROM `care_plan_item` pi JOIN `care_plan` cp ON cp.id = pi.`care_plan_id`
WHERE cp.`plan_no`='CP-ELDER06-001' AND cp.`deleted`=0 AND pi.`nursing_item_id`=7 AND pi.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `care_task` t WHERE t.`care_plan_item_id`=pi.id AND t.`scheduled_time`='2026-11-30 16:00:00' AND t.`deleted`=0);

-- ============================================================
-- 演示数据补充：AI 结果审计 / AI 反馈复盘（与 docker/mysql/init/11 同步）
-- ============================================================

-- ============================================================
-- 演示数据：AI 结果审计（ai_result_log）+ AI 反馈复盘（ai_feedback）
-- feature_code：A-01 运营问答 / A-02 护理记录质检 / A-03 入住风险评估
--               A-04 关怀摘要 / A-05 家属沟通摘要
-- biz_type 保持后端原编码（ops_query 等），前端展示层做中文映射
-- biz_id 关联 09/10 号脚本写入的 admission_risk / care_summary 记录
-- 全部语句幂等（WHERE NOT EXISTS），可重复执行
-- ============================================================


-- ------------------------------------------------------------
-- 1. AI 结果审计（ai_result_log）
-- ------------------------------------------------------------
-- A-01 运营问答 ×2
INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-01','ops_query',NULL,'本月床位使用率和欠费金额是多少',
 '本月床位使用率 86.7%（325/375）；当前欠费账单 12 张，欠费金额合计 18,600 元，最长账龄 45 天。建议财务对账龄 30 天以上账单启动催缴。','bed:床位占用统计;fee_bill:欠费账单汇总','glm-5.3','ops-v1',2,'已确认','2026-11-25 08:35:00',2,2,'2026-11-25 08:30:00','2026-11-25 08:35:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-01' AND l.`input_snapshot`='本月床位使用率和欠费金额是多少' AND l.`deleted`=0);

INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-01','ops_query',NULL,'近 7 日护理记录完成率',
 '近 7 日应完成护理记录 1,842 条，实际完成 1,795 条，完成率 97.4%；缺口集中在夜间班次（47 条），建议交接班前增加提醒。','care_record:近7日完成统计;care_task:夜间任务统计','glm-5.3','ops-v1',3,'待确认',NULL,3,3,'2026-11-26 09:05:00','2026-11-26 09:05:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-01' AND l.`input_snapshot`='近 7 日护理记录完成率' AND l.`deleted`=0);

-- A-02 护理记录质检 ×2
INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-02','nursing_record',1,'抽查老人1近7天护理记录质量',
 '共抽查 12 条记录，发现 2 条问题：1 条缺项（未记录老人反应）、1 条描述过简（不足 15 字）。建议对照护理计划逐项填写。','care_record:老人1近7天记录;care_plan:对应计划项','glm-5.3','nursing-quality-v1',2,'已确认','2026-11-26 10:20:00',2,2,'2026-11-26 10:15:00','2026-11-26 10:20:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-02' AND l.`input_snapshot`='抽查老人1近7天护理记录质量' AND l.`deleted`=0);

INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-02','nursing_record',6,'抽查老人6近7天护理记录质量',
 '共抽查 15 条记录，发现 3 条问题：2 条集中补记（填写时间与计划执行时间偏差超过 4 小时）、1 条雷同（连续两日描述完全一致）。','care_record:老人6近7天记录;care_plan:对应计划项','glm-5.3','nursing-quality-v1',2,'待确认',NULL,2,2,'2026-11-27 09:30:00','2026-11-27 09:30:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-02' AND l.`input_snapshot`='抽查老人6近7天护理记录质量' AND l.`deleted`=0);

-- A-03 入住风险评估 ×2（biz_id 对应 09 号脚本的 admission_risk 记录）
INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-03','admission_risk',1,'评估老人1入住风险',
 '综合评估：中风险。高血压病史伴夜间如厕频繁，存在跌倒风险；建议每日血压监测与卫生间防滑改造。结果待人工确认后生效。','assessment:能力评估;incident:历史异常事件','glm-5.3','admission-risk-v1',2,'已确认','2026-11-21 10:15:00',2,2,'2026-11-21 09:40:00','2026-11-21 10:15:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-03' AND l.`biz_id`=1 AND l.`rule_version`='admission-risk-v1' AND l.`deleted`=0);

INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-03','admission_risk',6,'评估老人6入住风险',
 '综合评估：高风险。帕金森中期吞咽困难伴呛咳、步态冻结明显，跌倒与营养不良风险极高；建议糊状饮食、离床全程搀扶。结果待人工确认后生效。','assessment:能力评估;record:体重监测','glm-5.3','admission-risk-v1',3,'待确认',NULL,3,3,'2026-11-27 09:10:00','2026-11-27 09:10:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-03' AND l.`biz_id`=6 AND l.`rule_version`='admission-risk-v1' AND l.`deleted`=0);

-- A-04 关怀摘要 ×2（biz_id 对应 10 号脚本的 care_summary 记录）
INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-04','care_summary',2,'生成老人2 2026-11 关怀摘要',
 '本月饮食按糖尿病餐执行，血糖总体平稳，两次餐前低血糖已调整加餐方案；参加重阳节茶话会与怀旧老歌会情绪积极；夜间如厕需搀扶，未发生跌倒。','meal:本月;activity:重阳节/老歌会;record:夜间巡房','glm-5.3','care-summary-v1',2,'已确认','2026-11-29 16:00:00',2,2,'2026-11-29 15:50:00','2026-11-29 16:00:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-04' AND l.`biz_id`=2 AND l.`rule_version`='care-summary-v1' AND l.`deleted`=0);

INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-04','care_summary',6,'生成老人6 2026-11 关怀摘要',
 '帕金森症状进入中期，吞咽困难加重已启动糊状饮食，本月体重下降 1.5kg；怀旧老歌会全程跟唱情绪积极；建议音乐疗法每周两次并加强家属视频关怀。','meal:糊状饮食执行;record:体重监测;activity:老歌会','glm-5.3','care-summary-v1',3,'待确认',NULL,3,3,'2026-11-27 09:15:00','2026-11-27 09:15:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-04' AND l.`biz_id`=6 AND l.`rule_version`='care-summary-v1' AND l.`deleted`=0);

-- A-05 家属沟通摘要 ×1
INSERT INTO `ai_result_log`
  (`feature_code`,`biz_type`,`biz_id`,`input_snapshot`,`output`,`evidence`,`model_version`,`rule_version`,`operator_id`,`confirm_status`,`confirm_at`,`created_by`,`updated_by`,`create_time`,`update_time`,`deleted`)
SELECT 'A-05','family_communication',1,'生成老人1家属沟通要点',
 '要点卡：①血压波动，已安排每日两次监测；②重阳节活动表现积极，情绪好；③本月费用已缴清。草稿：您好，张大爷本月整体状态稳定，血压有波动已在重点关注，饮食睡眠正常，欢迎随时来电了解详情。','family_communication:近30天沟通记录;checkin:在住状态','glm-5.3','family-comm-v1',NULL,'待确认',NULL,3,3,'2026-11-29 15:30:00','2026-11-29 15:30:00',0
WHERE NOT EXISTS (SELECT 1 FROM `ai_result_log` l WHERE l.`feature_code`='A-05' AND l.`input_snapshot`='生成老人1家属沟通要点' AND l.`deleted`=0);

-- ------------------------------------------------------------
-- 2. AI 反馈复盘（ai_feedback）— 通过输入快照关联上面写入的审计记录
-- ------------------------------------------------------------
INSERT INTO `ai_feedback` (`ai_result_log_id`,`feedback_type`,`comment`,`feedback_by`,`feedback_at`,`month`,`deleted`)
SELECT l.id,'有用','晨会前直接拿到床位与欠费概况，省去了逐表查询的时间',2,'2026-11-25 09:00:00','2026-11',0
FROM `ai_result_log` l
WHERE l.`feature_code`='A-01' AND l.`input_snapshot`='本月床位使用率和欠费金额是多少' AND l.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `ai_feedback` f WHERE f.`ai_result_log_id`=l.id AND f.`feedback_by`=2 AND f.`deleted`=0);

INSERT INTO `ai_feedback` (`ai_result_log_id`,`feedback_type`,`comment`,`feedback_by`,`feedback_at`,`month`,`deleted`)
SELECT l.id,'不准确','夜间班次缺口数与手工台账相差 5 条，建议核对任务生成时间的统计口径',3,'2026-11-26 09:10:00','2026-11',0
FROM `ai_result_log` l
WHERE l.`feature_code`='A-01' AND l.`input_snapshot`='近 7 日护理记录完成率' AND l.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `ai_feedback` f WHERE f.`ai_result_log_id`=l.id AND f.`feedback_by`=3 AND f.`deleted`=0);

INSERT INTO `ai_feedback` (`ai_result_log_id`,`feedback_type`,`comment`,`feedback_by`,`feedback_at`,`month`,`deleted`)
SELECT l.id,'有用','问题定位准确，缺项记录已安排护理员当日补记',2,'2026-11-26 11:00:00','2026-11',0
FROM `ai_result_log` l
WHERE l.`feature_code`='A-02' AND l.`input_snapshot`='抽查老人1近7天护理记录质量' AND l.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `ai_feedback` f WHERE f.`ai_result_log_id`=l.id AND f.`feedback_by`=2 AND f.`deleted`=0);

INSERT INTO `ai_feedback` (`ai_result_log_id`,`feedback_type`,`comment`,`feedback_by`,`feedback_at`,`month`,`deleted`)
SELECT l.id,'不准确','雷同判断偏严，周末作息一致导致记录相似属正常情况',2,'2026-11-27 14:30:00','2026-11',0
FROM `ai_result_log` l
WHERE l.`feature_code`='A-02' AND l.`input_snapshot`='抽查老人6近7天护理记录质量' AND l.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `ai_feedback` f WHERE f.`ai_result_log_id`=l.id AND f.`feedback_by`=2 AND f.`deleted`=0);

INSERT INTO `ai_feedback` (`ai_result_log_id`,`feedback_type`,`comment`,`feedback_by`,`feedback_at`,`month`,`deleted`)
SELECT l.id,'有用','风险点与护理计划一致，已同步当班护理员重点关注',3,'2026-11-28 09:40:00','2026-11',0
FROM `ai_result_log` l
WHERE l.`feature_code`='A-03' AND l.`input_snapshot`='评估老人6入住风险' AND l.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `ai_feedback` f WHERE f.`ai_result_log_id`=l.id AND f.`feedback_by`=3 AND f.`deleted`=0);

INSERT INTO `ai_feedback` (`ai_result_log_id`,`feedback_type`,`comment`,`feedback_by`,`feedback_at`,`month`,`deleted`)
SELECT l.id,'不适用','该老人家属本月未来电，暂无沟通场景',22,'2026-11-29 15:00:00','2026-11',0
FROM `ai_result_log` l
WHERE l.`feature_code`='A-05' AND l.`input_snapshot`='生成老人1家属沟通要点' AND l.`deleted`=0
  AND NOT EXISTS (SELECT 1 FROM `ai_feedback` f WHERE f.`ai_result_log_id`=l.id AND f.`feedback_by`=22 AND f.`deleted`=0);
