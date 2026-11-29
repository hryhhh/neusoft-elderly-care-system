export const fieldMap = {
  users: [
    ['phone', '手机号', 'text', true],
    ['password', '密码', 'password', false],
    ['name', '姓名', 'text', true],
    ['age', '年龄', 'number', true],
    ['gender', '性别', 'select', true, ['男', '女'], '男'],
    ['role', '角色', 'select', true, [
      { label: '系统管理员', value: 'ROLE_ADMIN' },
      { label: '院长', value: 'ROLE_SUPERVISOR' },
      { label: '护理主管', value: 'ROLE_MANAGER' },
      { label: '护理员', value: 'ROLE_NURSE' },
      { label: '社工', value: 'ROLE_SOCIAL_WORKER' },
      { label: '财务', value: 'ROLE_FINANCE' },
      { label: '家属', value: 'ROLE_USER' }
    ], 'ROLE_USER'],
    ['enabled', '状态', 'select', true, [
      { label: '正常', value: 1 },
      { label: '禁用', value: 0 }
    ], 1]
  ],
  customers: [
    ['name', '姓名', 'text', true],
    ['gender', '性别', 'select', true, ['男', '女'], '男'],
    ['age', '年龄', 'number', true],
    ['phone', '联系电话', 'text'],
    ['emergencyContact', '紧急联系人', 'text'],
    ['checkInDate', '入住日期', 'date'],
    ['healthStatus', '健康状态', 'text'],
    ['remark', '备注', 'textarea'],
    ['checkedIn', '是否入住', 'select', false, [
      { label: '已入住', value: 1 },
      { label: '未入住', value: 0 }
    ], 0]
  ],
  beds: [
    ['roomNo', '房间编号', 'text', true],
    ['bedNo', '床位编号', 'text', true],
    ['status', '状态', 'select', true, ['空闲', '占用', '预留', '维修'], '空闲'],
    ['bedType', '床位类型', 'select', false, ['普通床', '护理床'], '普通床']
  ],
  'check-ins': [
    ['customerId', '客户姓名', 'select', true],
    ['bedId', '床位', 'select', true],
    ['checkInDate', '入住日期', 'date', true],
    ['contractMonths', '合同期限(月)', 'number'],
    ['deposit', '押金', 'number'],
    ['operator', '经办人', 'select', false]
  ],
  'check-outs': [
    ['customerId', '客户姓名', 'select', true],
    ['checkoutDate', '退住日期', 'date', true],
    ['reason', '原因', 'textarea'],
    ['operator', '经办人', 'select', false]
  ],
  outings: [
    ['customerId', '客户姓名', 'select', true],
    ['outTime', '外出时间', 'datetime', true],
    ['expectedReturnTime', '预计返回时间', 'datetime'],
    ['remark', '备注', 'textarea'],
    ['status', '状态', 'select', false, ['外出中', '已返回'], '外出中']
  ],
  meals: [
    ['customerId', '客户姓名', 'select', true],
    ['breakfast', '早餐', 'text'],
    ['lunch', '午餐', 'text'],
    ['dinner', '晚餐', 'text'],
    ['specialNeed', '特殊需求', 'textarea'],
    ['mealDate', '日期', 'date', true],
    ['mealImg', '膳食图片', 'image', false]
  ],
  'service-relations': [
    ['customerId', '客户姓名', 'select', true],
    ['managerId', '健康管家', 'select', true]
  ],
  'care-services': [
    ['serviceName', '服务名称', 'text', true],
    ['price', '价格', 'number', true],
    ['content', '内容', 'textarea'],
    ['period', '周期', 'text']
  ],
  'service-purchases': [
    ['customerId', '客户姓名', 'select', true],
    ['serviceId', '服务名称', 'select', true],
    ['purchaseDate', '购买日期', 'date', true],
    ['status', '状态', 'select', false, ['有效', '已结束'], '有效']
  ],
  'nursing-levels': [
    ['levelName', '级别名称', 'text', true],
    ['description', '说明', 'textarea'],
    ['fee', '收费标准', 'number', true]
  ],
  'nursing-items': [
    ['itemName', '护理项目名称', 'text', true],
    ['description', '说明', 'textarea'],
    ['levelId', '护理级别', 'select', true],
    ['frequency', '执行频率', 'select', false, ['每日1次', '每2小时1次', '每周1次', '隔日一次', '每月1次'], '每日1次']
  ],
  'nursing-records': [
    ['customerId', '客户姓名', 'select', true],
    ['itemId', '护理项目', 'select', true],
    ['nurseName', '护理人员', 'select', true],
    ['nursingTime', '护理时间', 'datetime', true],
    ['result', '结果', 'select', false, ['正常', '异常', '已完成'], '正常'],
    ['remark', '备注', 'textarea']
  ],
  'nurse-areas': [
    ['areaName', '区域名称', 'text', true],
    ['unitNo', '单元编号', 'text'],
    ['floorNo', '楼层', 'number'],
    ['status', '状态', 'select', false, ['启用', '停用'], '启用'],
    ['remark', '备注', 'textarea']
  ],
  // ===================== 老人档案扩展 =====================
  assessments: [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['assessmentType', '评估类型', 'select', true, ['入院评估', '定期评估', '变更评估'], '入院评估'],
    ['assessTime', '评估时间', 'datetime'],
    ['assessorId', '评估人', 'select', false],
    ['adlScore', 'ADL得分', 'number'],
    ['cogScore', '认知得分', 'number'],
    ['emoScore', '情绪得分', 'number'],
    ['totalScore', '综合得分', 'number'],
    ['suggestedLevel', '建议照护等级', 'select', false, ['自理', '介助一级', '介助二级', '介护一级', '介护二级']],
    ['auditStatus', '审核状态', 'select', false, ['草稿', '已提交', '已生效'], '草稿'],
    ['remark', '备注', 'textarea']
  ],
  'care-level-changes': [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['fromLevel', '原照护等级', 'select', false, ['自理', '介助一级', '介助二级', '介护一级', '介护二级']],
    ['toLevel', '目标照护等级', 'select', true, ['自理', '介助一级', '介助二级', '介护一级', '介护二级']],
    ['evidenceId', '依据评估', 'select', false],
    ['reason', '变更原因', 'textarea'],
    ['status', '状态', 'select', false, ['待审核', '已生效', '已驳回'], '待审核'],
    ['remark', '备注', 'textarea']
  ],
  'family-contacts': [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['userId', '家属账号', 'select', false],
    ['contactName', '家属姓名', 'text', true],
    ['relation', '关系', 'text'],
    ['phone', '联系电话', 'text'],
    ['isPrimary', '主要联系人', 'select', false, [
      { label: '是', value: 1 },
      { label: '否', value: 0 }
    ], 0],
    ['authScope', '授权范围', 'select', true, ['档案基本', '含护理记录', '含费用', '全部'], '档案基本'],
    ['authStatus', '授权状态', 'select', false, ['待生效', '有效', '已撤销', '已过期'], '待生效'],
    ['effectiveTime', '生效时间', 'datetime'],
    ['expireTime', '失效时间', 'datetime'],
    ['remark', '备注', 'textarea']
  ],
  medications: [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['drugName', '药品名称', 'text', true],
    ['dosage', '剂量', 'text'],
    ['usageDesc', '用法用量', 'text'],
    ['frequency', '频次', 'text'],
    ['source', '来源', 'select', false, ['医生处嘱', '家属告知', '自备药'], '医生处嘱'],
    ['startDate', '开始日期', 'date'],
    ['stopDate', '停止日期', 'date'],
    ['status', '状态', 'select', false, ['使用中', '已停'], '使用中'],
    ['remark', '备注', 'textarea']
  ],
  // ===================== 入住床位扩展 =====================
  rooms: [
    ['roomNo', '房号', 'text', true],
    ['floorNo', '楼层', 'number', true],
    ['roomType', '房间类型', 'select', true, ['单人间', '双人间', '多人间'], '多人间'],
    ['bedCount', '床位数', 'number', true],
    ['orientation', '朝向', 'text'],
    ['status', '状态', 'select', false, ['可用', '维修', '停用'], '可用']
  ],
  'bed-changes': [
    ['bedId', '涉及床位', 'select', false],
    ['elderId', '老人', 'select', false],
    ['changeType', '变更类型', 'select', true, ['入住占用', '调床', '退住释放', '转介'], '入住占用'],
    ['fromBedId', '原床位', 'select', false],
    ['toBedId', '目标床位', 'select', false],
    ['reason', '变更原因', 'textarea'],
    ['operatorId', '操作人', 'select', false]
  ],
  'admission-risks': [
    ['elderId', '老人', 'select', true],
    ['riskLevel', '风险等级', 'select', false, ['低', '中', '高']],
    ['riskReasons', '风险原因', 'textarea'],
    ['carePoints', '照护要点', 'textarea'],
    ['missingInfo', '信息缺口', 'textarea'],
    ['aiModelVersion', 'AI模型版本', 'text'],
    ['confirmBy', '确认人', 'select', false],
    ['confirmAt', '确认时间', 'datetime'],
    ['reviewAt', '复评时间', 'datetime'],
    ['remark', '备注', 'textarea']
  ],
  'bed-migration-conflicts': [
    ['bedId', '涉及床位', 'select', false],
    ['customerId', '涉及客户', 'select', false],
    ['conflictType', '冲突类型', 'text'],
    ['dbValue', '库内值', 'text'],
    ['computedValue', '重算值', 'text'],
    ['suggestion', '处置建议', 'textarea'],
    ['resolved', '是否已处置', 'select', false, [
      { label: '待确认', value: 0 },
      { label: '已处置', value: 1 }
    ], 0],
    ['resolvedBy', '处置人', 'text']
  ],
  // ===================== 费用管理 =====================
  'fee-items': [
    ['itemName', '收费项目', 'text', true],
    ['feeType', '费用类型', 'select', true, ['床位费', '护理费', '餐费', '代办费', '押金'], '床位费'],
    ['billingUnit', '计价单位', 'text'],
    ['enabled', '是否启用', 'select', false, [
      { label: '启用', value: 1 },
      { label: '停用', value: 0 }
    ], 1]
  ],
  'fee-rules': [
    ['feeItemId', '收费项目', 'select', true],
    ['price', '单价', 'number', true],
    ['billingMode', '计费方式', 'select', true, ['月', '天', '次'], '月'],
    ['effectiveDate', '生效日期', 'date'],
    ['expireDate', '失效日期', 'date'],
    ['version', '版本号', 'number']
  ],
  'fee-bills': [
    ['billNo', '账单编号', 'text', false],
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['billMonth', '账期(yyyy-MM)', 'text', true],
    ['totalAmount', '应收总额', 'number'],
    ['paidAmount', '已缴金额', 'number'],
    ['unpaidAmount', '未缴金额', 'number'],
    ['status', '状态', 'select', false, ['待生成', '待发布', '待支付', '部分支付', '已支付', '已关闭'], '待发布']
  ],
  'fee-payments': [
    ['billId', '账单', 'select', true],
    ['amount', '缴费金额', 'number', true],
    ['payTime', '缴费时间', 'datetime'],
    ['payMethod', '缴费方式', 'select', false, ['现金', '银行卡', '微信', '支付宝', '转账'], '现金'],
    ['txnNo', '交易流水号', 'text', true],
    ['voucherNo', '凭证号', 'text']
  ],
  'fee-reductions': [
    ['billId', '账单', 'select', true],
    ['applicant', '申请人', 'text'],
    ['reason', '减免原因', 'textarea'],
    ['amount', '减免金额', 'number', true],
    ['status', '状态', 'select', false, ['待审批', '已批准', '已驳回'], '待审批'],
    ['beforeAmount', '变更前金额', 'number'],
    ['afterAmount', '变更后金额', 'number']
  ],
  // ===================== 系统管理扩展 =====================
  staffs: [
    ['staffNo', '员工编号', 'text', true],
    ['name', '姓名', 'text', true],
    ['gender', '性别', 'select', false, ['男', '女'], '男'],
    ['roleType', '岗位类型', 'select', true, ['护理员', '护士', '社工', '管理'], '护理员'],
    ['certLevel', '资质等级', 'text'],
    ['phone', '联系电话', 'text'],
    ['unitId', '所属护理单元', 'select', false],
    ['loginUserId', '关联账号', 'select', false],
    ['status', '状态', 'select', false, ['在职', '离职'], '在职']
  ],
  roles: [
    ['roleCode', '角色编码', 'text', true],
    ['roleName', '角色名称', 'text', true],
    ['dataScope', '数据范围', 'select', true, ['ALL', 'ORG', 'UNIT', 'SELF'], 'SELF'],
    ['remark', '备注', 'textarea']
  ],
  menus: [
    ['parentId', '父菜单ID', 'number'],
    ['menuName', '菜单名称', 'text', true],
    ['path', '前端路由', 'text'],
    ['permission', '权限标识', 'text'],
    ['sort', '排序', 'number']
  ],
  'audit-logs': [
    ['module', '业务模块', 'text'],
    ['action', '动作', 'text'],
    ['bizType', '业务类型', 'text'],
    ['bizId', '业务ID', 'number'],
    ['operatorName', '操作人', 'text'],
    ['detail', '操作明细', 'textarea'],
    ['ip', '来源IP', 'text']
  ],
  // ===================== AI 审计 =====================
  'ai-logs': [
    ['featureCode', '功能编码', 'text', true],
    ['bizType', '业务类型', 'text'],
    ['bizId', '业务ID', 'number'],
    ['output', 'AI输出', 'textarea'],
    ['evidence', '引用依据', 'textarea'],
    ['modelVersion', '模型版本', 'text'],
    ['confirmStatus', '确认状态', 'select', false, ['待确认', '已确认', '已驳回'], '待确认'],
    ['confirmAt', '确认时间', 'datetime']
  ],
  'ai-feedbacks': [
    ['aiResultLogId', 'AI结果ID', 'number', true],
    ['feedbackType', '反馈类型', 'select', true, ['有用', '不准确', '不适用'], '有用'],
    ['comment', '反馈说明', 'textarea'],
    ['month', '汇总月份(yyyy-MM)', 'text']
  ],
  // ===================== 质量检查（F7） =====================
  incidents: [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['incidentType', '事件类型', 'select', true, ['跌倒', '噎食', '走失', '压疮', '其他'], '跌倒'],
    ['happenTime', '发生时间', 'datetime', true],
    ['level', '事件等级', 'select', true, ['一般', '较重', '严重', '重大'], '一般'],
    ['description', '事件经过', 'textarea'],
    ['handleResult', '处置措施', 'textarea'],
    ['notifyFlag', '家属已通知', 'select', false, [
      { label: '是', value: 1 },
      { label: '否', value: 0 }
    ], 0],
    ['reporterId', '上报人', 'select', false],
    ['handlerId', '处置人', 'select', false],
    ['status', '状态', 'select', false, ['待处置', '处置中', '已结案'], '待处置']
  ],
  'inspection-plans': [
    ['planNo', '计划编号', 'text', true],
    ['title', '检查主题', 'text', true],
    ['checkType', '检查类型', 'select', true, ['日常巡查', '专项检查'], '日常巡查'],
    ['planDate', '计划日期', 'date', true],
    ['scope', '检查范围', 'text'],
    ['checkerId', '检查人', 'select', false],
    ['score', '综合得分', 'number'],
    ['status', '状态', 'select', false, ['待执行', '执行中', '已完成', '已复核'], '待执行'],
    ['remark', '备注', 'textarea']
  ],
  'inspection-issues': [
    ['planId', '检查计划', 'select', true],
    ['planTitle', '检查主题', 'text', false],
    ['issueDesc', '发现问题', 'textarea', true],
    ['riskLevel', '风险等级', 'select', false, ['一般', '较大', '重大'], '一般'],
    ['ownerId', '整改责任人', 'select', false],
    ['deadline', '整改期限', 'datetime'],
    ['handleResult', '整改结果', 'textarea'],
    ['reviewerId', '复核人', 'select', false],
    ['reviewTime', '复核时间', 'datetime'],
    ['status', '状态', 'select', false, ['待整改', '整改中', '已复核', '已关闭'], '待整改']
  ],
  // ===================== 护理闭环（F3） =====================
  'care-plans': [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['planNo', '计划编号', 'text', true],
    ['planName', '计划名称', 'text', true],
    ['careLevel', '照护等级', 'select', true, ['自理', '介助一级', '介助二级', '介护一级', '介护二级'], '介护一级'],
    ['startDate', '生效日期', 'date', true],
    ['endDate', '失效日期', 'date'],
    ['content', '服务项目/频次/注意事项', 'textarea'],
    ['status', '状态', 'select', false, ['草稿', '待审核', '执行中', '已结束'], '草稿']
  ],
  handovers: [
    ['handoverDate', '交班日期', 'date', true],
    ['shiftType', '班次', 'select', true, ['白班', '夜班'], '白班'],
    ['outgoingStaffId', '交班人', 'select', true],
    ['incomingStaffId', '接班人', 'select', false],
    ['summary', '交接汇总', 'textarea'],
    ['confirmed', '已确认', 'select', false, [
      { label: '是', value: 1 },
      { label: '否', value: 0 }
    ], 0]
  ],
  'handover-items': [
    ['handoverId', '交接班', 'select', true],
    ['elderId', '老人', 'select', false],
    ['elderName', '老人姓名', 'text', false],
    ['itemType', '事项类型', 'select', true, ['未完成事项', '异常老人', '重点关注'], '未完成事项'],
    ['content', '事项内容', 'textarea', true],
    ['confirmed', '已确认', 'select', false, [
      { label: '是', value: 1 },
      { label: '否', value: 0 }
    ], 0]
  ],
  // ===================== 餐饮活动（F4） =====================
  activities: [
    ['title', '活动主题', 'text', true],
    ['activityType', '活动类型', 'select', true, ['文体活动', '健康教育', '心理慰藉', '节日庆祝', '其他'], '文体活动'],
    ['startTime', '开始时间', 'datetime', true],
    ['endTime', '结束时间', 'datetime'],
    ['location', '活动地点', 'text'],
    ['capacity', '人数上限', 'number'],
    ['organizerId', '发布人', 'select', false],
    ['status', '状态', 'select', false, ['待报名', '报名中', '进行中', '已结束', '已取消'], '待报名'],
    ['remark', '备注', 'textarea']
  ],
  'activity-participations': [
    ['activityId', '活动', 'select', true],
    ['activityTitle', '活动主题', 'text', false],
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['intent', '意向', 'select', true, ['报名', '意向', '放弃'], '报名'],
    ['actualStatus', '实际参与', 'select', false, ['已参与', '缺席', '提前离开']],
    ['mood', '情绪表现', 'text'],
    ['remark', '备注', 'textarea']
  ],
  'care-summaries': [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['period', '汇总周期(yyyy-MM)', 'text', true],
    ['summary', '关怀摘要', 'textarea'],
    ['activitySuggestions', '活动建议', 'textarea'],
    ['sourceRefs', '记录来源', 'text'],
    ['pushStatus', '推送状态', 'select', false, ['待推送', '已推送', '已阅读'], '待推送']
  ],
  // ===================== 家属服务（F5） =====================
  'family-visits': [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['visitorName', '探视家属', 'text', true],
    ['relation', '与老人关系', 'text'],
    ['visitTime', '到院时间', 'datetime', true],
    ['headcount', '人数', 'number'],
    ['items', '携带物品', 'text'],
    ['notice', '注意事项提示', 'textarea'],
    ['pendingCommunication', '待沟通事项', 'textarea'],
    ['recordBy', '登记人', 'select', false]
  ],
  'family-communications': [
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['channel', '沟通渠道', 'select', true, ['电话', '探视', '线上'], '电话'],
    ['contactName', '沟通家属', 'text', true],
    ['commTime', '沟通时间', 'datetime', true],
    ['content', '沟通内容', 'textarea'],
    ['conclusion', '结论/处理结果', 'textarea'],
    ['handlerId', '记录人', 'select', false]
  ],
  'family-feedbacks': [
    ['elderId', '老人', 'select', false],
    ['elderName', '老人姓名', 'text', false],
    ['feedbackType', '类型', 'select', true, ['意见', '投诉', '建议'], '意见'],
    ['content', '内容', 'textarea', true],
    ['source', '来源', 'select', false, ['家属端', '沟通记录', '探视'], '家属端'],
    ['assigneeId', '处理人', 'select', false],
    ['deadline', '办结期限', 'datetime'],
    ['result', '处理结果', 'textarea'],
    ['status', '状态', 'select', false, ['待处理', '处理中', '已办结', '已反馈'], '待处理']
  ],
  // ===================== 欠费催缴（F6-04） =====================
  'fee-reminders': [
    ['billId', '账单', 'select', true],
    ['billNo', '账单编号', 'text', false],
    ['elderId', '老人', 'select', true],
    ['elderName', '老人姓名', 'text', false],
    ['agingDays', '账龄(天)', 'number'],
    ['unpaidAmount', '未缴金额', 'number'],
    ['reminderType', '提醒类型', 'select', false, ['即将到期', '逾期', '严重逾期'], '即将到期'],
    ['status', '状态', 'select', false, ['待确认', '已推送', '已忽略'], '待确认'],
    ['pushTime', '推送时间', 'datetime']
  ],
  // ===================== 阶段2：任务与排班（F3-02） =====================
  shifts: [
    ['shiftName', '班次名称', 'select', true, ['早', '中', '晚'], '早'],
    ['startTime', '开始时刻(HH:mm)', 'text', true],
    ['endTime', '结束时刻(HH:mm)', 'text', true],
    ['remark', '备注', 'textarea']
  ],
  'shift-assignments': [
    ['shiftId', '班次', 'select', true],
    ['shiftName', '班次名称', 'text', false],
    ['assignDate', '排班日期', 'date', true],
    ['staffId', '当班员工', 'select', true],
    ['staffName', '员工姓名', 'text', false],
    ['status', '状态', 'select', false, ['已排班', '已出勤', '已调班'], '已排班']
  ],
  'care-plan-items': [
    ['carePlanId', '护理计划', 'select', true],
    ['carePlanName', '计划名称', 'text', false],
    ['nursingItemId', '护理项目', 'select', true],
    ['nursingItemName', '项目名称', 'text', false],
    ['frequency', '频次', 'select', true, ['每日1次', '每2小时1次', '每周1次', '隔日一次', '每月1次'], '每日1次'],
    ['executionTime', '执行时刻(HH:mm)', 'text'],
    ['requirements', '执行要求', 'textarea'],
    ['remark', '备注', 'textarea']
  ],
  'care-tasks': [
    ['carePlanId', '护理计划', 'select', false],
    ['elderId', '老人', 'select', false],
    ['elderName', '老人姓名', 'text', false],
    ['nursingItemId', '护理项目', 'select', false],
    ['nursingItemName', '项目名称', 'text', false],
    ['staffId', '执行人', 'select', false],
    ['scheduledTime', '计划时间', 'datetime', true],
    ['status', '状态', 'select', false, ['PENDING', 'ASSIGNED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED', 'OVERDUE', 'ABNORMAL'], 'PENDING']
  ]
}

// ===================== 额外表格展示列（后端自动生成，不在表单里） =====================
export const getExtraColumns = (resource) => {
  const config = {
    customers: [['customerNo', '客户编号']],
    beds: [['customerName', '入住客户']],
    'check-ins': [['registerNo', '登记编号']],
    'check-outs': [['checkoutNo', '退住编号']],
    outings: [['outingNo', '外出编号']],
    meals: [['mealNo', '餐食编号']] 
  }
  return (config[resource] || []).map(([prop, label]) => ({ prop, label }))
}

// ===================== 下拉框数据源 =====================
export const dropdownSources = {
  'check-ins': [
    { prop: 'customerId', resource: 'customers', label: 'name', value: 'id', params: { checkedIn: 0 }, filterField: 'checkedIn', filterValue: 0, filterLabel: '已入住' },
    { prop: 'bedId', resource: 'beds', label: 'bedNo', value: 'id', params: { status: '空闲' }, filterField: 'status', filterValue: '占用', filterLabel: '已占用' },
    { prop: 'operator', resource: 'users', label: 'name', value: 'name' }
  ],
  'check-outs': [
    { prop: 'customerId', resource: 'customers', label: 'name', value: 'id', params: { checkedIn: 1 }, filterField: 'checkedIn', filterValue: 0, filterLabel: '未入住' },
    { prop: 'operator', resource: 'users', label: 'name', value: 'name' }
  ],
  outings: [
    { prop: 'customerId', resource: 'customers', label: 'name', value: 'id', params: { checkedIn: 1 }, filterField: 'checkedIn', filterValue: 0, filterLabel: '未入住' }
  ],
  meals: [
    { prop: 'customerId', resource: 'customers', label: 'name', value: 'id' }
  ],
  'service-relations': [
    { prop: 'customerId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'managerId', resource: 'users', label: 'name', value: 'id', params: { role: 'ROLE_MANAGER' } }
  ],
  'service-purchases': [
    { prop: 'customerId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'serviceId', resource: 'care-services', label: 'serviceName', value: 'id' }
  ],
  'nursing-items': [
    { prop: 'levelId', resource: 'nursing-levels', label: 'levelName', value: 'id' }
  ],
  'nursing-records': [
    { prop: 'customerId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'itemId', resource: 'nursing-items', label: 'itemName', value: 'id' },
    { prop: 'nurseName', resource: 'users', label: 'name', value: 'name', params: { role: 'ROLE_NURSE' } }
  ],
  assessments: [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'assessorId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'care-level-changes': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'evidenceId', resource: 'assessments', label: 'assessmentType', value: 'id' }
  ],
  'family-contacts': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'userId', resource: 'users', label: 'name', value: 'id' }
  ],
  medications: [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' }
  ],
  'bed-changes': [
    { prop: 'bedId', resource: 'beds', label: 'bedNo', value: 'id' },
    { prop: 'fromBedId', resource: 'beds', label: 'bedNo', value: 'id' },
    { prop: 'toBedId', resource: 'beds', label: 'bedNo', value: 'id' },
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'operatorId', resource: 'users', label: 'name', value: 'id' }
  ],
  'admission-risks': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'confirmBy', resource: 'users', label: 'name', value: 'id' }
  ],
  'bed-migration-conflicts': [
    { prop: 'bedId', resource: 'beds', label: 'bedNo', value: 'id' },
    { prop: 'customerId', resource: 'customers', label: 'name', value: 'id' }
  ],
  'fee-rules': [
    { prop: 'feeItemId', resource: 'fee-items', label: 'itemName', value: 'id' }
  ],
  'fee-bills': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' }
  ],
  'fee-payments': [
    { prop: 'billId', resource: 'fee-bills', label: 'billNo', value: 'id' }
  ],
  'fee-reductions': [
    { prop: 'billId', resource: 'fee-bills', label: 'billNo', value: 'id' }
  ],
  staffs: [
    { prop: 'unitId', resource: 'nurse-areas', label: 'areaName', value: 'id' },
    { prop: 'loginUserId', resource: 'users', label: 'name', value: 'id' }
  ],
  incidents: [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'reporterId', resource: 'staffs', label: 'name', value: 'id' },
    { prop: 'handlerId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'inspection-plans': [
    { prop: 'checkerId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'inspection-issues': [
    { prop: 'planId', resource: 'inspection-plans', label: 'title', value: 'id' },
    { prop: 'ownerId', resource: 'staffs', label: 'name', value: 'id' },
    { prop: 'reviewerId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'care-plans': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' }
  ],
  handovers: [
    { prop: 'outgoingStaffId', resource: 'staffs', label: 'name', value: 'id' },
    { prop: 'incomingStaffId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'handover-items': [
    { prop: 'handoverId', resource: 'handovers', label: 'shiftType', value: 'id' },
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' }
  ],
  activities: [
    { prop: 'organizerId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'activity-participations': [
    { prop: 'activityId', resource: 'activities', label: 'title', value: 'id' },
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' }
  ],
  'care-summaries': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' }
  ],
  'family-visits': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'recordBy', resource: 'users', label: 'name', value: 'name' }
  ],
  'family-communications': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'handlerId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'family-feedbacks': [
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' },
    { prop: 'assigneeId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'fee-reminders': [
    { prop: 'billId', resource: 'fee-bills', label: 'billNo', value: 'id' },
    { prop: 'elderId', resource: 'customers', label: 'name', value: 'id' }
  ],
  'shift-assignments': [
    { prop: 'shiftId', resource: 'shifts', label: 'shiftName', value: 'id' },
    { prop: 'staffId', resource: 'staffs', label: 'name', value: 'id' }
  ],
  'care-plan-items': [
    { prop: 'carePlanId', resource: 'care-plans', label: 'planName', value: 'id' },
    { prop: 'nursingItemId', resource: 'nursing-items', label: 'itemName', value: 'id' }
  ],
  'care-tasks': [
    { prop: 'staffId', resource: 'staffs', label: 'name', value: 'id' },
    { prop: 'nursingItemId', resource: 'nursing-items', label: 'itemName', value: 'id' }
  ]
}

// ===================== 搜索提示 =====================
export const searchHints = {
  users: '搜索姓名或手机号',
  customers: '搜索姓名、编号或手机号',
  beds: '搜索房间号或床位号',
  'check-ins': '搜索登记编号或经办人',
  'check-outs': '搜索退住编号或经办人',
  outings: '搜索外出登记编号',
  meals: '搜索餐食编号',
  'service-relations': '搜索关联记录',
  'care-services': '搜索服务名称或内容',
  'service-purchases': '搜索服务名称',
  'nursing-levels': '搜索级别名称',
  'nursing-items': '搜索项目名称',
  'nursing-records': '搜索记录编号',
  'nurse-areas': '搜索区域名称',
  assessments: '搜索老人或评估类型',
  'care-level-changes': '搜索老人或变更原因',
  'family-contacts': '搜索家属姓名或电话',
  medications: '搜索药品名称',
  rooms: '搜索房号或楼层',
  'bed-changes': '搜索变更类型或原因',
  'admission-risks': '搜索老人或风险等级',
  'bed-migration-conflicts': '搜索冲突类型',
  'fee-items': '搜索收费项目',
  'fee-rules': '搜索计费方式',
  'fee-bills': '搜索账单编号或账期',
  'fee-payments': '搜索交易流水号',
  'fee-reductions': '搜索申请人或减免原因',
  staffs: '搜索员工编号或姓名',
  roles: '搜索角色编码或名称',
  menus: '搜索菜单名称或权限标识',
  'audit-logs': '搜索业务模块或操作人',
  'ai-logs': '搜索功能编码或业务类型',
  'ai-feedbacks': '搜索反馈说明',
  incidents: '搜索事件类型、等级或老人',
  'inspection-plans': '搜索计划编号或主题',
  'inspection-issues': '搜索问题或风险等级',
  'care-plans': '搜索计划编号、名称或老人',
  handovers: '搜索班次、汇总或交班人',
  'handover-items': '搜索事项类型或内容',
  activities: '搜索活动主题、地点或类型',
  'activity-participations': '搜索老人或活动主题',
  'care-summaries': '搜索老人或周期',
  'family-visits': '搜索家属姓名或老人',
  'family-communications': '搜索家属姓名或内容',
  'family-feedbacks': '搜索内容或类型',
  'fee-reminders': '搜索账单编号或老人',
  shifts: '搜索班次名称',
  'shift-assignments': '搜索班次、员工或状态',
  'care-plan-items': '搜索项目名称或频次',
  'care-tasks': '搜索老人、项目、执行人或状态'
}

// ===================== 辅助函数 =====================
export const toFields = (resource) =>
  (fieldMap[resource] || []).map(([prop, label, type = 'text', required = false, options = [], defaultValue = null]) => ({
    prop, label, type, required, options, default: defaultValue
  }))

export const roleFormatter = (role) => {
  // 新版角色明细（sys_role）优先，兼容旧版 sys_user.role 单角色列
  const map = {
    R_ADMIN: '系统管理员', ROLE_ADMIN: '系统管理员',
    R_SUPERVISOR: '院长', ROLE_SUPERVISOR: '院长',
    R_NURSE_MANAGER: '护理主管', ROLE_MANAGER: '护理主管',
    R_CAREGIVER: '护理员', ROLE_NURSE: '护理员',
    R_SOCIAL_WORKER: '社工', ROLE_SOCIAL_WORKER: '社工',
    R_FINANCE: '财务', ROLE_FINANCE: '财务',
    R_FAMILY: '家属', ROLE_USER: '家属'
  }
  return map[role] || role
}

export const enabledFormatter = (enabled) => enabled === 1 ? '正常' : '禁用'

export const checkedInFormatter = (checkedIn) => checkedIn === 1 ? '已入住' : '未入住'

// AI 结果审计：功能编码 / 业务类型 → 中文展示（库内保持后端原编码，仅展示层映射）
const AI_FEATURE_LABELS = {
  'A-01': '运营问答', 'A-02': '护理记录质检', 'A-03': '入住风险评估',
  'A-04': '关怀摘要', 'A-05': '家属沟通摘要'
}
export const featureCodeFormatter = (code) =>
  AI_FEATURE_LABELS[code] ? `${AI_FEATURE_LABELS[code]}（${code}）` : (code ?? '-')

const AI_BIZ_TYPE_LABELS = {
  ops_query: '运营问答', nursing_record: '护理记录', admission_risk: '入住风险评估',
  care_summary: '关怀摘要', family_communication: '家属沟通'
}
export const bizTypeFormatter = (type) => AI_BIZ_TYPE_LABELS[type] || (type ?? '-')