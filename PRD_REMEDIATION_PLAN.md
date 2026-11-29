# PRD 验收问题与修复计划(REMEDIATION PLAN)

> **依据文档**:`default.md`(HD-MED-2026-001 V1.0,智慧养老院综合管理平台需求规格说明书)
> **生成日期**:2026-11-29
> **生成方式**:基于 default.md 全文(1278 行)逐句对照当前代码实现的只读验收分析,本文档沉淀全部待修复问题、待补功能与待确认事项。
> **与 `ACCEPTANCE_REPORT.md` 的关系**:验收报告按"功能主体是否落地"判定(35/35);本文档按 **PRD 原文逐句口径**重新评级,是后续修复工作的唯一任务清单。
> **状态标记**:☐ 待处理 / ◐ 进行中 / ☑ 已完成 / ❓ 待业务确认

---

## 一、验收结论摘要

| 维度 | 结果 |
|---|---|
| 功能主体 | 35 项功能全部有代码载体,无整项缺失 |
| PRD 逐句口径 | ✅ 完全实现 12 项 / ⚠️ 部分实现 20 项 / ❌ 隐藏需求级缺失 3 处 / ❓ 需确认 3 项 |
| 最高风险 | AI 服务无鉴权、账单/床位可绕过审批直改、账单金额不按入住天数/等级计算 |
| 上线判定 | **不具备上线条件**,须先完成 §三 全部 P0 项 |

---

## 二、需求覆盖明细(35 功能 + 5 AI)

评级:✅ 完全实现 / ⚠️ 部分实现 / ❌ 未实现(整项主体仍标主体状态,差距写入问题清单)

### 模块 1 老人档案

| 编号 | 功能 | 评级 | 差距摘要(详见问题清单编号) |
|---|---|---|---|
| F1-01 | 老人基本信息 | ✅ | 编号自动生成+唯一约束;查重靠生成器唯一性 |
| F1-02 | 能力评估记录 | ⚠️ | "系统计算照护等级"无自动换算;评估生效不写回 customer.care_level【G-12】 |
| F1-03 | 照护等级变更 | ✅ | — |
| F1-04 | 家属关系维护 | ⚠️ | 新增 17 表未纳入数据范围过滤【G-11】;家属前端视角缺失【G-19】 |
| F1-05 | 档案归档调阅 | ✅ | — |

### 模块 2 入住与床位

| 编号 | 功能 | 评级 | 差距摘要 |
|---|---|---|---|
| F2-01 | 房间床位维护 | ⚠️ | "按房型生成床位"未实现【G-13】 |
| F2-02 | 入住办理 | ⚠️ | 押金未缴可确认入住【P0-7】;入住后不自动生成计划草稿+风险待办【G-14】 |
| F2-03 | 床位分配与调床 | ⚠️ | "按照护等级筛选空床"无筛选维度【G-15】 |
| F2-04 | 入住风险评估 | ⚠️ | 确认后不写入护理计划/交接班提示;复评时间只存不提醒【G-16】 |
| F2-05 | 退住与转介 | ✅ | 结清校验/强制退住留痕/释放床位/离院小结/归档齐 |

### 模块 3 护理服务

| 编号 | 功能 | 评级 | 差距摘要 |
|---|---|---|---|
| F3-01 | 护理计划制定 | ✅ | — |
| F3-02 | 照护任务派发 | ⚠️ | OVERDUE 死状态无自动标记;逾期无提醒【G-10】 |
| F3-03 | 护理记录填写 | ⚠️ | 后端无必填项/当班时间实时校验【G-6】 |
| F3-04 | 护理记录质检 | ⚠️ | 无计划覆盖比对/逐条确认/误报标注/整改任务/质量得分【P1-2】 |
| F3-05 | 交接班管理 | ⚠️ | 未自动汇总未完成事项与异常老人【P1-3】 |

### 模块 4 餐饮与活动

| 编号 | 功能 | 评级 | 差距摘要 |
|---|---|---|---|
| F4-01 | 食谱与订餐 | ⚠️ | 无周食谱;无结合禁忌的个人订餐清单【G-17】 |
| F4-02 | 特殊饮食管理 | ⚠️ | 订餐/配餐环节无主动提示机制【G-17】 |
| F4-03 | 活动计划发布 | ✅ | 轻微:报名不校验 capacity 上限【G-18】 |
| F4-04 | 活动参与记录 | ✅ | — |
| F4-05 | 关怀摘要与活动建议 | ⚠️ | PRD"一周"口径实现为按月❓【C-1】;非按行动能力推荐;无阅读/留言跟踪【P1-5】 |

### 模块 5 家属服务

| 编号 | 功能 | 评级 | 差距摘要 |
|---|---|---|---|
| F5-01 | 探视登记 | ✅ | — |
| F5-02 | 家属沟通记录 | ✅ | — |
| F5-03 | 家属沟通摘要 | ⚠️ | 输入面缺护理/事件/费用/探视;无四类归纳/来源标注/口径提示【P1-1】 |
| F5-04 | 关怀信息推送 | ⚠️ | 无按周自动推送;家属留言→待办未实现【P1-10】 |
| F5-05 | 意见与投诉处理 | ⚠️ | 限时办结无到期提醒/超期升级【G-8】 |

### 模块 6 费用管理

| 编号 | 功能 | 评级 | 差距摘要 |
|---|---|---|---|
| F6-01 | 费用项目设置 | ✅ | — |
| F6-02 | 月度账单生成 | ⚠️ | 不按入住天数/等级/实际消费计算;无每月初自动调度【P0-2】 |
| F6-03 | 费用收缴登记 | ⚠️ | 无可打印缴费凭证【P1-9】 |
| F6-04 | 欠费提醒 | ✅ | 家属触达为系统内留痕(一期口径) |
| F6-05 | 费用减免审批 | ⚠️ | "分期"未支持【P1-9】 |

### 模块 7 质量检查

| 编号 | 功能 | 评级 | 差距摘要 |
|---|---|---|---|
| F7-01 | 检查计划与执行 | ⚠️ | 无检查项明细结构;无按周周期化【G-9】 |
| F7-02 | 问题整改跟踪 | ✅ | — |
| F7-03 | 异常事件上报 | ⚠️ | 不按等级通知护理主管和院长【P0-5】 |
| F7-04 | 运营指标看板 | ⚠️ | 无楼层/护理单元维度【P1-8】 |
| F7-05 | 养老运营问答 | ⚠️ | AI 无权限校验【P0-1】;无常用问法/追问入口【G-4】 |

### AI 能力

| 编号 | 功能 | 评级 | 差距摘要 |
|---|---|---|---|
| A-01 | 养老运营问答 | ⚠️ | 同 F7-05 + 无鉴权【P0-1】【G-4】 |
| A-02 | 护理记录质检 | ⚠️ | 同 F3-04;"待人工复核"分类缺失【P1-2】 |
| A-03 | 入住风险评估 | ⚠️ | 信息缺失仍定级;不写回计划/交接班;无复评提醒;无医生分歧记录【G-16】 |
| A-04 | 关怀摘要与活动建议 | ⚠️ | 未剔除未经确认描述;推送范围未按授权校验【P1-5】 |
| A-05 | 家属沟通摘要 | ⚠️ | 同 F5-03;无"病情转医生/争议转院长"兜底【P1-1】 |
| AI 通用 | 边界/留痕/反馈/标注 | ⚠️ | ai_result_log 操作人从未填充【P0-4】;"智能生成仅供参考"标注仅 1/5 页有【G-3】;脱敏未实现【G-2】 |

### 关键业务规则(§3.4)与安全专项(§8.3)

| 规则 | 评级 | 说明 |
|---|---|---|
| 规则(1) 当班填写+逾期提醒+质控扣分 | ⚠️ | 三项机制均缺【G-6】【G-10】 |
| 规则(2) 不允许直接修改床位状态 | ❌ | BedController PUT 可任意改 status【P0-3】 |
| 规则(3) 智能输出须确认 | ✅ | — |
| 规则(4) 家属授权查看+脱敏 | ⚠️ | 后端家属数据范围已接;家属视角与脱敏缺失【G-2】【P1-10】 |
| 规则(5) 减免/押金退还/账单调整须院长审批 | ⚠️ | 账单可经 CRUD 直改金额【P0-3】;押金退还无流程【G-7】 |
| 账号锁定/密码强度/登录异常提醒 | ❌ | 【P0-6】 |
| 关键操作(审批/发布/导出/删除)审计 | ⚠️ | 仅档案调阅与 AI 确认留痕【P0-4】 |
| 敏感字段脱敏展示 | ❌ | 【G-2】 |
| 导出审批并记录 | ❌ | 【P0-4】 |

### 需实测的验收标准(代码评审无法判定)

| 编号 | 指标 | 状态 |
|---|---|---|
| AC-03 | 缺项识别准确率 ≥85%(抽 100 条) | ❓ 待 P1-2 完成后实测 |
| AC-04 | 高风险识别覆盖率 100%(抽 30 人)且均有人工确认 | ❓ 待实测(确认链路已在) |
| AC-08 | 50 个典型问题识别准确率 ≥90% | ❓ 待实测 |
| AC-10 | 性能/并发/可用性(95% 请求 ≤2s、300 并发、年可用 99.5%) | ❓ 待试运行验证 |

---

## 三、问题清单(P0 = 上线前必须修复)

### P0-1 ☐ AI 服务无鉴权(安全硬伤,AC-09 直接不通过)

- **需求依据**:§4.2 A-01 处理过程 2"按用户权限校验可查询的机构和楼层范围";UC-D03 异常流程 3"越权查询其他机构明细时提示无权限并记录日志";§8.2 安全"统一登录、按机构与护理单元授权"。
- **现状**:`AiApplication` 排除了 `SecurityAutoConfiguration`,网关亦无全局鉴权过滤器,**全部 `/api/ai/**` 接口无需登录即可访问**(含对话、RAG、运营问答、风险确认)。
- **缺失**:认证 + 角色校验 + AI 结果按数据范围过滤 + 越权查询日志。
- **修复建议**:① 移除 `exclude SecurityAutoConfiguration`,统一走 common 的 `JwtAuthenticationFilter`/`SecurityConfig`(放行 `/ai/**` 仅限登录用户,A-01/A-05 另按 dataScope 限定查询输入);② 网关增加 GlobalFilter 校验除 `/api/auth/**` 外所有请求的 JWT;③ 越权查询写 audit_log。
- **涉及文件**:`backend/elderlycare-ai/src/main/java/com/neusoft/elderlycare/ai/AiApplication.java`、`elderlycare-gateway`(新增 GlobalFilter)、`OpsQueryService.java`(范围过滤)。
- **完成判据**:未带 token 请求 `/api/ai/**` 返回 401;家属角色无法查全院指标。

### P0-2 ☐ 月度账单金额不按入住天数/照护等级/实际消费计算(AC-06 金额准确率 100% 必然不达标)

- **需求依据**:F6-02"每月初系统按**入住天数、照护等级和实际消费**生成账单,财务核对后发布";§1.2 目标 4"月度账单差错率低于 0.5%"。
- **现状**:`FeeBillServiceImpl.generateMonthlyBill` 对每条启用中的 fee_rule 固定数量 1;无每月初批量生成调度(仅手工逐老人调用)。
- **缺失**:① 入住天数折算(月中入住/退住按天计);② 按老人 care_level 匹配对应护理费档;③ 挂接实际消费(服务购买/特殊项目);④ 每月初自动批量生成(全体在住老人,sys_lock 幂等)。
- **修复建议**:生成时查 `v_open_occupancy`/check_in 得当月有效天数,按 fee_rule.billing_mode='月' 全月、'天' 按天折算;护理费按 customer.care_level 选择对应 fee_item;新增 `FeeBillGenerateScheduler`(每月 1 日 00:30,@Scheduled + sys_lock),保留手工补跑接口。
- **涉及文件**:`backend/elderlycare-common/src/main/java/com/neusoft/elderlycare/service/impl/FeeBillServiceImpl.java`、`elderlycare-service`(新增 scheduler)。
- **完成判据**:构造月中入住老人,账单金额 = 单价×实际天数;每月 1 日自动生成全体在住账单,重复执行不重复生成。

### P0-3 ☐ 账单与床位可绕过审批直接修改(违反关键业务规则 2/5)

- **需求依据**:规则(2)"不允许直接修改床位状态掩盖占用关系";规则(5)"账单调整须经院长审批";§8.3"关键操作必须二次确认并记录审计日志"。
- **现状**:`FeeBillController`、`BedController` 均继承 `BaseCrudController`,PUT `/fee-bills/{id}` 可直改金额/状态,PUT `/beds/{id}` 可直改 status(仅迁移对账脚本按事实源纠正)。
- **修复建议**:两控制器覆写 `update()` 返回 403(状态/金额变更只允许走:入住/调床/退住/缴费回写/减免审批流);Bed 状态仅由 CheckIn/CheckOut/BedChangeRecord 服务写入。
- **涉及文件**:`elderlycare-service/.../FeeBillController.java`、`elderlycare-bed/.../BedController.java`。
- **完成判据**:PUT 直接修改金额/床位状态被拒绝并有审计记录;正常业务流不受影响。

### P0-4 ☐ 关键操作无审计、AI 留痕无操作人(AC-09"关键操作与查阅记录完整可查")

- **需求依据**:§7.8"数据新增、修改、删除、导出等操作记录操作人、时间、内容摘要";§4.4(4)"每条 AI 结果保留输入、输出、引用依据、操作人和时间";规则(5)"审批记录留存"。
- **现状**:`MetaObjectHandler` 只填 createTime/updateTime/deleted;各表 `created_by/updated_by` 列存在但实体未映射、永远为 NULL;审批(approve/publish/review)、导出(export)、删除均不写 audit_log(仅档案调阅与 AI 确认写)。
- **修复建议**:① `BaseEntity` 增加 createdBy/updatedBy 字段(@TableField(fill=INSERT/INSERT_UPDATE)),`MyBatisPlusConfig` 从 `DataScopeContext.current().userId()` 填充;② 新增 `@Audit` 注解 + AOP(或人工调用 AuditLogService)覆盖:各 approve/reject/publish/resolve/close/export/delete 入口;③ 导出记录"谁在何时导出了什么资源多少条"。
- **涉及文件**:`elderlycare-common/.../entity/BaseEntity.java`、`config/MyBatisPlusConfig.java`、`service/impl/AuditLogServiceImpl.java`、各业务 Controller。
- **完成判据**:任意审批/导出/删除操作后 audit_log 可查到操作人+动作+业务 ID;ai_result_log.operator_id 在生成时即有值。

### P0-5 ☐ 异常事件不按等级通知护理主管和院长

- **需求依据**:F7-03"系统**按等级通知护理主管和院长**";§1.1 痛点 1(异常发现滞后)。
- **现状**:Incident 仅有 notify_flag(家属通知标记)与状态流转,无任何站内通知机制。
- **修复建议**:新增轻量 `sys_notification` 表(接收人/标题/内容/biz_type/biz_id/已读标记);事件创建与等级变更时:较重→通知当班护理主管(unit 内 R_NURSE_MANAGER),严重/重大→追加通知院长(R_SUPERVISOR/R_ADMIN);Layout 前端加未读红点 + 我的通知页。
- **涉及文件**:`elderlycare-common`(实体/Mapper/ServiceImpl)、`elderlycare-nursing/.../IncidentController.java`、`frontend/src/views/Layout.vue`。
- **完成判据**:上报"严重"事件后,院长账号可见未读通知。

### P0-6 ☐ 登录无账号锁定/密码强度校验/登录异常提醒(§8.3 安全专项)

- **需求依据**:§8.3"统一身份认证,支持**账号锁定、密码强度校验**和登录异常提醒"。
- **现状**:`AuthController` 只校验 BCrypt 密码,失败无次数限制(可无限撞库)。
- **修复建议**:① Redis/DB 计数:同账号失败 5 次锁定 30 分钟(复用 sys_lock 或新增 login_fail 字段);② 注册/改密校验密码 ≥8 位且含字母+数字;③ 锁定与解锁事件写 audit_log;④ 登录成功但 IP 与近期常用差异大时记审计(提醒可后置)。
- **涉及文件**:`elderlycare-auth/.../controller/AuthController.java`、`elderlycare-common/.../service/impl/SysUserServiceImpl.java`。
- **完成判据**:连续错 5 次后第 6 次返回"账号已锁定";弱密码注册被拒绝。

### P0-7 ☐ 押金未缴可确认入住(UC-D02 异常流程)

- **需求依据**:UC-D02 异常流程 3"**押金未缴时不允许确认入住,可保存为待办**"。
- **现状**:`CheckInServiceImpl.checkin()` 不校验 deposit。
- **修复建议**:checkin 时 deposit 为空或 ≤0 抛 BusinessException("押金未缴,不允许确认入住;可先保存待办");如需"待办入住"模式,CheckIn 增加 pending 状态由前端开关显式选择。
- **涉及文件**:`elderlycare-checkin/.../service/impl/CheckInServiceImpl.java`。
- **完成判据**:无押金提交入住被拦截;填押金正常通过。

---

## 四、问题清单(P1 = 上线后 1 个月内完成)

### P1-1 ☐ A-05/F5-03 家属沟通摘要按 PRD 重做

- **需求依据**:F5-03"生成近 30 天**健康、生活、费用和待办**要点";A-05 输入"护理记录、异常事件、费用状态、探视记录和未办事项";处理过程 3"标注**每条的记录来源**"+"**三句口径提示**";人工兜底"争议转院长/病情问题提示医生答复"。
- **现状**:`FamilyCommSummaryService` 仅汇总 family_communication 自身,无四类归纳、无来源标注、无口径提示、无兜底提示。
- **修复建议**:输入面接入 nursing_record/incident/fee_bill/family_visit/care_task(PENDING);LLM 提示词强制输出 `{category: 健康|生活|费用|待办, point, source(表:ID)}` 数组;响应加三条口径提示与兜底文案。
- **涉及文件**:`backend/elderlycare-ai/.../insight/FamilyCommSummaryService.java`、`frontend/src/views/ai/AiInsights.vue`。
- **完成判据**:要点卡按四类分组且每条带来源定位;输入含"血压异常"类记录时提示由医生答复。

### P1-2 ☐ A-02/F3-04 护理记录质检闭环(UC-D01)

- **需求依据**:F3-04"逐条比对记录与计划要求…主管确认后整改";A-02 处理过程 1/4/5;UC-D01 全流程(逐条确认/误报/整改任务/通知护理员/限时补记/复核/质量得分)。
- **现状**:质检为一次性批量输出,无计划覆盖比对、无确认/误报、不生成整改任务、无得分。
- **修复建议**:① 比对 care_plan_item 的应做项目与时隙,记录未覆盖即"缺项";② 问题落表 `quality_issue`(或复用 inspection_issue 扩展 source),状态含"待人工复核";③ 主管确认后自动生成整改任务并通知护理员(sys_notification),补记后复核;④ 按护理单元日汇总得分(缓存于汇总表或实时计算)。
- **涉及文件**:`elderlycare-ai/.../insight/NursingQualityCheckService.java`、`elderlycare-nursing`(整改任务)、前端 AI 页与整改页。
- **完成判据**:完成 UC-D01 基本流程与异常流程 1-3 的手工走查。

### P1-3 ☐ F3-05 交接班自动汇总

- **需求依据**:§2.3 场景 2"交班时**系统自动汇总**未完成事项和异常老人"。
- **现状**:handover/handover_item 全手工录入。
- **修复建议**:创建交接班时自动带出:当日 care_task 状态 ∈ {PENDING, ASSIGNED, IN_PROGRESS, OVERDUE} 的任务、当日 incident 状态 ≠ 已结案 的事件、ABNORMAL 任务,预填 handover_item(类型对应)。
- **涉及文件**:`elderlycare-common/.../service/impl/` 新增 HandoverAssemblyService、`elderlycare-nursing/.../HandoverController.java`。
- **完成判据**:新建交接班时明细自动包含当日未完成任务清单。

### P1-4 ☐ F3-03 护理记录后端实时校验 + 规则(1) 逾期提醒

- **需求依据**:F3-03"系统**实时校验必填项和填写时间**";规则(1)"须当班内填写…逾期由护理主管提醒并纳入质控扣分"。
- **修复建议**:① NursingRecord create 校验:nursingTime 必填且不得晚于当前时间、早于当日 00:00 报警(跨班补记提示);② 新增每日调度扫描"应填未填"(care_task COMPLETED 但无回填记录、或任务超 deadline 未完成)生成主管提醒通知。
- **涉及文件**:`elderlycare-nursing/.../NursingRecordController.java`、新增 scheduler。
- **完成判据**:伪造未来时间/缺必填被拒;超期任务在通知列表可见。

### P1-5 ☐ F4-05/F5-04 关怀摘要周期与推送链路(❓C-1 确认后执行)

- **需求依据**:F4-05"汇总**一周**…生成关怀摘要…**按行动能力**推荐活动";F5-04"**按周**向家属推送…家属可留言,留言自动进入待办";A-04"剔除未经确认的描述";AC-05"推送范围与授权一致"。
- **现状**:period=yyyy-MM(月);建议为通用文案;推送无接收人/授权校验;无留言回路。
- **修复建议**:① 就 C-1(周/月)取得确认——若按周,period 改 yyyy-ww 并调整唯一键;② 推荐活动参考老人 care_level(行动能力映射);③ 推送时按 family_contact(有效授权)确定接收人并记录;④ 家属留言复用 family_feedback(source=家属端),进入待处理列表。
- **涉及文件**:`elderlycare-common/.../CareSummaryServiceImpl`、`elderlycare-ai/.../CareSummaryAiService.java`、`elderlycare-meal/.../CareSummaryController.java`、前端。
- **完成判据**:推送记录可查接收家属;家属账号留言后 feedback 待处理+1。

### P1-6 ☐ care_task OVERDUE 自动标记与逾期提醒

- **需求依据**:F3-02"显示完成时限";phase0-design care_task 状态含 OVERDUE。
- **现状**:OVERDUE 为死状态,无任何代码路径写入。
- **修复建议**:每 30 分钟调度:status ∈ (PENDING,ASSIGNED,IN_PROGRESS) 且 deadline < now → OVERDUE 并通知当班主管。
- **涉及文件**:`elderlycare-nursing/scheduler`(新增)、`CareTaskServiceImpl`。
- **完成判据**:过期任务 30 分钟内状态变 OVERDUE。

### P1-7 ☐ 数据范围过滤补齐新增表

- **需求依据**:表 2-2"具体的数据范围(本院系/本班级/本人)在权限配置中进一步限定";§8.3 三层授权。
- **现状**:`DataScopeHandler.TABLE_REFS` 缺 2026-11 新增的 17 张表(incident/activity/activity_participation/care_summary/family_visit/family_communication/family_feedback/inspection_plan/inspection_issue/care_plan/care_plan_item/care_task/handover/handover_item/fee_reminder/shift/shift_assignment),UNIT/SELF 角色查这些表不过滤。
- **修复建议**:按列归属补映射(elder_id 类→ELDER_ID;staff_id 类→UNIT_ID;bill_id→BILL_ID);family 只读表(incident/activity/handover 等)对 R_FAMILY 增加 ELDER_ID 家属子查询过滤。
- **涉及文件**:`elderlycare-common/.../security/DataScopeHandler.java`。
- **完成判据**:UNIT 护理主管查 incidents 仅见本单元老人事件;家属查 activities 仅见授权老人。

### P1-8 ☐ F7-04 看板补楼层/护理单元维度

- **需求依据**:F7-04"按**机构、楼层和护理单元**展示"。
- **修复建议**:opsIndicators 增加 byUnit/byFloor 分组(customer.unit_id、nurse_area.floor_no),前端 Dashboard 增加维度切换。
- **涉及文件**:`elderlycare-dashboard/.../DashboardServiceImpl.java`、`frontend/src/views/Dashboard.vue`。
- **完成判据**:看板可按护理单元查看入住率/欠费/事件数。

### P1-9 ☐ F6-03 缴费凭证打印 + F6-05 分期支持

- **需求依据**:F6-03"生成**可打印的缴费凭证**";F6-05"减免**或分期**"。
- **修复建议**:① 前端缴费记录加"打印凭证"按钮(凭据模板:机构名/老人/金额/方式/流水号/经办人,window.print 或导出 PDF);② fee_reduction 增加 type(减免/分期)与 installments(期数),审批通过按期拆分 unpaid_amount。
- **涉及文件**:`frontend/src/views/CrudPage.vue`(或独立凭证页)、`FeeReductionServiceImpl.java`。
- **完成判据**:可打印含完整要素的凭证;分期审批后账单按期显示。

### P1-10 ☐ 家属端最小可用闭环(规则 4 / F5-04 / UC-10)

- **需求依据**:表 2-2 家属可访问 老人档案/家属服务/费用管理;UC-10 家属查看授权信息;F5-04 家属留言。
- **现状**:R_FAMILY 角色后端已建,前端无家属菜单;留言入口缺失。
- **修复建议**:① router 为 R_FAMILY 映射的 legacy 角色(ROLE_USER)增加家属视角菜单(授权老人档案只读/关怀摘要/账单/留言);或新增 FAMILY 判断;② family-feedbacks 允许家属提交(source=家属端)进入待处理;③ 全部查询经 DataScope 家属过滤(依赖 P1-7)。
- **涉及文件**:`frontend/src/router/index.js`、`moduleConfig.js`、`FamilyFeedbackController.java`。
- **完成判据**:家属账号登录仅见授权老人的只读信息并可留言。

---

## 五、问题清单(P2 = 后续迭代)

| 编号 | ☐ | 问题 | 需求依据 | 建议 | 涉及文件 |
|---|---|---|---|---|---|
| G-2 | ☐ | 敏感字段脱敏展示(手机号/身份证/住址) | §8.2/§7.8 | 后端按角色序列化脱敏(注解+Jackson serializer),导出同步 | common util + 各 VO |
| G-3 | ☐ | 全站 AI 输出"智能生成,仅供参考"标注 | §4.5 | AiChat/RagQuery/HealthAnalysis/CareRecommendation 4 页加统一标注条 | `frontend/src/views/ai/*.vue` |
| G-4 | ☐ | A-01 常用问法保存/继续追问入口/识别失败给常用问法 | UC-D03 步骤 6、A-01 处理过程 1/5 | 新增 saved_query 表;问答页支持追问上下文与快捷问法 chips | `OpsQueryService.java`、`AiInsights.vue` |
| G-6 | ☐ | 规则(1) 质控扣分体系 | 规则(1) | 依赖 P1-2 得分;再接考核扣分配置 | 新增汇总表 |
| G-7 | ☐ | 押金退还流程 | 规则(5) | check_out 触发押金退还审批(院长)并留痕 | CheckOut/FeeBill 联动 |
| G-8 | ☐ | 投诉限时办结到期提醒/超期升级 | F5-05"限时办结" | 调度扫描 deadline 临期/超期通知处理人与院长 | 新增 scheduler |
| G-9 | ☐ | F7-01 检查项明细结构 + 按周周期化 | F7-01"按检查项逐项打分" | 新增 inspection_checkitem 表;计划支持 weekly 模板 | inspection 相关 |
| G-10 | ☐ | 护理任务完成时限展示强化(前端倒计时/超时红色) | F3-02 | CrudPage 任务页样式 | `CrudPage.vue` |
| G-12 | ☐ | F1-02 评估自动计算等级 + 生效写回 care_level | F1-02"系统计算照护等级" | 按 ADL/认知/情绪总分映射五级字典;audit 通过时 update customer | `AbilityAssessmentServiceImpl` |
| G-13 | ☐ | F2-01 按房型自动生成床位 | F2-01"系统按房型生成床位" | Room create 时按 bed_count 批量建床 | `RoomController/ServiceImpl` |
| G-14 | ☐ | UC-D02 步骤 4:入住后自动生成护理计划草稿 + 首次风险评估待办 | UC-D02 | checkin 事务内创建 care_plan(草稿)+通知评估待办 | `CheckInServiceImpl` |
| G-15 | ☐ | F2-03 按照护等级筛选空床 | F2-03 | 定义等级→房型/床位类型适配规则,选床接口带 careLevel 过滤 | `BedController` |
| G-16 | ☐ | A-03 缺失暂缓定级/写回计划交接班/复评提醒/医生分歧 | A-03 处理过程/兜底 | missing_info 非空时降级为"暂缓";确认后同步 handover_item;review_at 到期通知 | `AdmissionRiskAiService.java` |
| G-17 | ☐ | F4-01/02 周食谱 + 禁忌订餐清单 + 配餐提示 | F4-01/F4-02 | 新增 weekly_menu 结构;按禁忌过滤生成订餐清单;配餐页提示条 | meal 模块 |
| G-18 | ☐ | 活动报名校验人数上限 | F4-03"人数上限" | ActivityParticipation save 时校验 capacity | `ActivityParticipationServiceImpl.java` |
| G-19 | ☐ | 演示账号语义拆分(老人 vs 家属) | 表 2-2 | ❓C-2 确认后拆分 ROLE_USER 语义或停用老人演示账号 | 前端/种子数据 |
| G-20 | ☐ | 删除时间单独记录 | §7.1"删除标记与删除时间单独记录" | BaseEntity 增加 delete_time(@TableLogic delvalue 时填充) | `BaseEntity.java` |
| G-21 | ☐ | care_record(nursing_record)补 plan_id/staff_id 关联 | §7.2 ER | nursing_record 加 care_task_id 已有(阶段2任务回填),补 plan 关联口径说明或字段 | nursing_record |

---

## 六、需业务确认项(不确认则按默认建议执行)

| 编号 | ❓ | 事项 | PRD 原文 | 现实现 | 默认建议 |
|---|---|---|---|---|---|
| C-1 | ❓ | 关怀摘要周期 | F4-05"汇总**一周**";F5-04"**按周**推送" | 按月(period=yyyy-MM,phase0-design 自行定案) | **改回按周**(yyyy-ww),推送调度每周一 09:00;若建设方确认按月则维持现状并书面留痕 |
| C-2 | ❓ | 老人/家属账号语义 | 表 2-2 家属可看授权信息;现 ROLE_USER 演示账号=“入住老人”,可看客户管理页(与矩阵"护理员—老人档案"亦冲突) | 4 个 legacy 角色混用 | 家属走 R_FAMILY+family_contact 授权(见 P1-10);老人演示账号一期下线或仅保留外出/膳食只读 |
| C-3 | ❓ | 机构维度 | 背景=集团 6 机构;F7-04/A-01 含"机构"维度 | 单机构部署,全院口径 | 书面确认一期单机构;机构字段(org_id)预留不加表 |

## 七、重点检查结论(归档)

1. **隐藏需求遗漏**:按等级通知、押金校验、入住自动计划草稿+风险待办、按房型生成床位、周食谱/订餐清单、凭证打印、分期、检查项明细、留言→待办、复评提醒、常用问法、AI 标注、操作人留痕、脱敏、导出审批、账号锁定(已全部入清单)。
2. **异常处理薄弱**:AI 越权(P0-1);账单/床位直改(P0-3);活动超员(G-18);OVERDUE 死状态(P1-6);费用服务宕机降级✅(已有)。
3. **用户流程断点**:入住→计划/评估待办断链(G-14);质检→整改→得分断链(P1-2);交班汇总手工(P1-3);推送后无阅读/留言回路(P1-5/P1-10);凭证不可打印(P1-9)。
4. **交互逻辑不一致**:矩阵中 护理员—老人档案、家属三模块 与现状不符(C-2/P1-10);看板缺楼层/单元维度(P1-8)。
5. **开发期自行假设**:关怀摘要月度化(C-1)、院长/主管后端同权(RbacService legacy 映射,建议在 P0-4 审计落地时同步细化 R_SUPERVISOR 专属审批校验)、机构维度省略(C-3)。

## 八、修复批次建议与验证要求

| 批次 | 内容 | 出口验证 |
|---|---|---|
| 批次 1(上线门禁) | P0-1 ~ P0-7 | `mvn test` 全过 + 前端 vitest/build 过 + 手工安全走查(未带 token 401/直改 403/弱密码拒绝/锁定生效)+ audit_log 抽查 |
| 批次 2 | P1-1 ~ P1-10(其中 P1-5 先取 C-1 确认) | UC-D01/D03 手工走查 + 家属账号端到端演示 + DataScope 回归(UNIT/SELF/家属三视角) |
| 批次 3 | P2 按 G-xx 逐项 | 对应功能点演示 |
| 持续 | AC-03/04/08/10 按 §9.1 方案实测 | 录入验收实测报告(附于 ACCEPTANCE_REPORT) |

---

## 九、上线 Gate(全部勾选方可上线)

- [ ] P0-1 AI 鉴权 + 网关全局 JWT
- [ ] P0-2 账单金额规则与每月初自动生成
- [ ] P0-3 账单/床位直改封禁
- [ ] P0-4 审计留痕(操作人填充 + 审批/发布/导出/删除审计)
- [ ] P0-5 异常事件按等级通知
- [ ] P0-6 账号锁定 + 密码强度
- [ ] P0-7 押金校验
- [ ] C-1/C-2/C-3 建设方书面确认
- [ ] AC-03/04/08 效果指标实测报告
- [ ] AC-10 试运行稳定性记录

---

## 十、运行时浏览器实测补充问题(2026-11-29,headless Chromium 黑盒走查)

**测试方式**:重建后端镜像(新代码全量上线)+ 幂等迁移线上库(43→56 表)+ Vite dev + Playwright 无头浏览器。
**覆盖**:登录流 + 57 个页面逐一导航截图 + 控制台/HTTP 错误监听 + 4 条关键业务流(任务生成/催缴生成/检查计划复验/AI 运营问答)。
**总体**:0 控制台错误、0 HTTP 4xx/5xx、关键流 4/4 通过(F3-02 任务生成+当班派发 ASSIGNED 实证、幂等重跑 0 条正确、AI 降级路径 10 指标卡渲染)。
**证据**:gui-test-screenshots/(60+ 张截图)、gui-test-result.json、gui-test-flows.json。

| 编号 | ☐ | 级别 | 问题 | 根因 | 修复建议 | 状态 |
|---|---|---|---|---|---|---|
| R-1 | ☑ | 环境块 | compose 新增 elderlycare-redis 与宿机 6379 冲突(kb-redis 占用),up 中断致全部容器 Created | 宿主端口已占用 | 已加 docker-compose.override.yml 去掉 redis 宿主端口映射(容器网内部使用即可) | ✅已修 |
| R-2 | ☑ | 环境块 | 线上库仅 43 表,incident 等缺失(历史 04 脚本双 WHERE bug 致初始化中断) | 脚本 bug 遗留 | 已重跑 04/05/06 幂等迁移补齐 56 表 | ✅已修 |
| R-3 | ☑ | **P0** | 检查计划/整改跟踪页"数据加载失败"(Unknown column 'p.created_by') | **16 张新表 DDL 缺 created_by/updated_by 列**,而 Mapper XML SELECT 了它们 | ① 线上 ALTER 补列；② 05/06 DDL 已补 16 表审计列；③ database/ 主脚本重建并实测(56 表两遍无错)；④ 顺带发现并修复 05 段 USE 泄漏(05 头 21 行，提取行号错用 06 的 16) | ✅已修+实测 |
| R-4 | ☑ | P1 | 后端已返回 opsIndicators(入住率/护理完成率/欠费/事件数),前端 Dashboard 未渲染(F7-04 前端缺卡) | 只改了后端,Dashboard.vue 未加展示 | Dashboard 新增「运营指标」四卡(入住率/护理完成率/欠费/未结案事件，tooltip+副文本显示口径) | ✅已修 |
| R-5 | ☑ | P2 | CrudPage 显示映射缺口:care-tasks「护理计划」列显示 ID(carePlanId 无名称 join);「护理项目」「执行人」列显示原始 ID(模板缺 nursingItemId→nursingItemName、staffId→staffName 分支) | 通用显示分支不全 | CrudPage 表格+抽屉补 carePlanId/nursingItemId/staffId 三分支;CareTaskMapper.xml 补 care_plan join、实体加 carePlanName | ✅已修(后端随镜像重建生效) |
| R-6 | ☑ | P2 | 表格列宽挤压:customers「健康状态」列文字截断;care-tasks「状态」列需横滚 | 列宽策略 | CrudPage getWidth 扩充 30+ 列宽定义(长文本 160-200/时间 165/名称 100-160) | ✅已修 |
| R-7 | ☑ | P2 | 演示数据观感退化:事实源对账后在住老人仅 1 人、入住率 4.35%(逻辑正确,演示观感差) | 03 脚本历史 check_in 数据大多已有退住 | 新增 docker/mysql/init/07-demo-checkin.sql(幂等补 5 条在住入住+床位同步);已并入 database/ 主脚本;线上库清理误跑数据后干净重灌(CIDEMO=5,在住=6) | ✅已修+实测 |
| R-8 | ☐ | 提示 | AI 全链路走降级文案(AI_API_KEY 未配置) | 无 key | 符合设计;AC-08 验收前需配置真实 key 测 LLM 路径 | 待办 |

**实测通过项(证据留档)**:登录(JWT 含 role_codes/data_scope)、仪表盘渲染、客户管理 21 条、异常事件行内动作按状态显隐、护理任务生成+当班派发 ASSIGNED+幂等、欠费催缴幂等、检查计划补列后恢复、AI 运营问答条件回显+10 指标卡+审计留痕(审计ID 2)。
