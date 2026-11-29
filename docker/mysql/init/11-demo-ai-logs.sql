-- ============================================================
-- 演示数据：AI 结果审计（ai_result_log）+ AI 反馈复盘（ai_feedback）
-- feature_code：A-01 运营问答 / A-02 护理记录质检 / A-03 入住风险评估
--               A-04 关怀摘要 / A-05 家属沟通摘要
-- biz_type 保持后端原编码（ops_query 等），前端展示层做中文映射
-- biz_id 关联 09/10 号脚本写入的 admission_risk / care_summary 记录
-- 全部语句幂等（WHERE NOT EXISTS），可重复执行
-- ============================================================

USE `neusoft_elderly_care`;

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
