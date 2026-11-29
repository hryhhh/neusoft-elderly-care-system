-- ============================================================
-- 演示数据补充：餐饮活动 / 护理服务 / 负责区域
-- 关联 03-neusoft-schema.sql 的 customer、sys_user、nursing_item、nurse_area
--   staff.id 与 sys_user.id 平行（04 脚本按用户顺序回填）：
--   2 李主管 / 3 张管家 / 4 王管家 / 5 刘管家 / 6 陈管家 / 9-20 护士
-- 全部语句幂等（WHERE NOT EXISTS / 定值 UPDATE），可重复执行
-- ============================================================

USE `neusoft_elderly_care`;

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
