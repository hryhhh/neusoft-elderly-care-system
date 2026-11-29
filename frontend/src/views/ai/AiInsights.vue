<template>
  <div class="insights-container ai-page">
    <!-- 页头 -->
    <div class="page-header fade-up">
      <div class="header-icon">
        <el-icon :size="24" color="#fff"><MagicStick /></el-icon>
      </div>
      <div class="header-text">
        <h2>AI 业务能力</h2>
        <p>五项智能辅助能力 · 所有输出仅供参考，须经具备权限的人员确认后生效</p>
      </div>
    </div>

    <!-- 能力菜单 -->
    <div class="cap-menu fade-up" style="animation-delay:0.08s">
      <button v-for="cap in capabilities" :key="cap.key" type="button"
        :class="['cap-card', { active: activeTab === cap.key }]" @click="activeTab = cap.key">
        <span class="cap-icon">
          <el-icon :size="20" color="#fff"><component :is="cap.icon" /></el-icon>
        </span>
        <span class="cap-body">
          <span class="cap-title-row">
            <span class="cap-name">{{ cap.name }}</span>
            <span class="cap-code">{{ cap.code }}</span>
          </span>
          <span class="cap-desc">{{ cap.desc }}</span>
        </span>
        <span class="cap-check">
          <el-icon :size="12"><Check /></el-icon>
        </span>
      </button>
    </div>

    <!-- 能力面板 -->
    <div class="panel-area fade-up" style="animation-delay:0.16s">
      <!-- A-01 养老运营问答 -->
      <section v-show="activeTab === 'ops'">
        <div class="insight-row">
          <el-input v-model="opsQuestion" placeholder="例如：目前入住率多少？欠费情况如何？" style="width: 520px"
            @keyup.enter="runOpsQuery" clearable />
          <el-button type="primary" :loading="opsLoading" @click="runOpsQuery">查询</el-button>
        </div>
        <el-alert v-if="opsResult" type="info" :closable="false" class="insight-alert"
          :title="`查询条件：${(opsResult.conditions?.dimensions || []).join('、')}｜范围：${opsResult.conditions?.scope || '-'}（实时统计）`" />
        <div v-if="opsResult" class="metric-cards">
          <div v-for="m in opsResult.metrics" :key="m.name" class="metric-card">
            <div class="metric-name">{{ m.name }}</div>
            <div class="metric-value">{{ m.value }}<span class="metric-unit">{{ m.unit }}</span></div>
            <div class="metric-caliber" :title="m.caliber">口径：{{ m.caliber }}</div>
          </div>
        </div>
        <el-alert v-if="opsResult" type="success" :closable="false" class="insight-alert"
          :title="`AI 解读（审计ID ${opsResult.logId}）`" :description="opsResult.answer" show-icon />
      </section>

      <!-- A-02 护理记录质检 -->
      <section v-show="activeTab === 'quality'">
        <div class="insight-row">
          <span>回溯天数：</span>
          <el-input-number v-model="qualityDays" :min="1" :max="90" />
          <el-button type="primary" :loading="qualityLoading" @click="runQualityCheck">开始质检</el-button>
        </div>
        <el-alert v-if="qualityResult" type="warning" :closable="false" class="insight-alert" show-icon
          :title="`抽查 ${qualityResult.checkedCount} 条记录，发现问题 ${qualityResult.issueCount} 条（近 ${qualityResult.lookbackDays} 天）`"
          :description="qualityResult.summary" />
        <el-table v-if="qualityResult" :data="qualityResult.issues" stripe border size="small" class="insight-table">
          <el-table-column prop="recordNo" label="记录编号" width="140" />
          <el-table-column prop="type" label="问题类型" width="90">
            <template #default="{ row }">
              <el-tag :type="row.type === '缺项' ? 'danger' : (row.type === '雷同' ? 'warning' : 'info')" size="small">{{ row.type }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="detail" label="问题说明" min-width="240" />
          <el-table-column prop="nursingTime" label="护理时间" width="170" />
        </el-table>
      </section>

      <!-- A-03 入住风险评估 -->
      <section v-show="activeTab === 'risk'">
        <div class="insight-row">
          <span>老人ID：</span>
          <el-input-number v-model="riskElderId" :min="1" controls-position="right" />
          <el-button type="primary" :loading="riskLoading" @click="runRiskGenerate">AI 生成评估</el-button>
          <el-button v-if="riskResult && !riskResult.confirmAt" type="success" :loading="riskLoading"
            @click="runRiskConfirm">人工确认生效</el-button>
        </div>
        <el-descriptions v-if="riskResult" :column="1" border class="insight-desc">
          <el-descriptions-item label="风险等级">
            <el-tag :type="riskResult.riskLevel === '高' ? 'danger' : (riskResult.riskLevel === '中' ? 'warning' : 'success')">
              {{ riskResult.riskLevel || '待评估' }}
            </el-tag>
            <el-tag v-if="riskResult.confirmAt" type="success" size="small" style="margin-left: 8px">已人工确认</el-tag>
            <el-tag v-else type="info" size="small" style="margin-left: 8px">待人工确认</el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="风险原因">{{ riskResult.riskReasons || '-' }}</el-descriptions-item>
          <el-descriptions-item label="照护要点">{{ riskResult.carePoints || '-' }}</el-descriptions-item>
          <el-descriptions-item label="信息缺口">{{ riskResult.missingInfo || '-' }}</el-descriptions-item>
          <el-descriptions-item label="生成方式">{{ riskResult.aiModelVersion }}</el-descriptions-item>
        </el-descriptions>
        <el-alert type="info" :closable="false" class="insight-alert"
          title="AI 结果仅供参考，须经护理主管/医生人工确认后方可用于照护决策。" />
      </section>

      <!-- A-04 关怀摘要 -->
      <section v-show="activeTab === 'summary'">
        <div class="insight-row">
          <span>老人ID：</span>
          <el-input-number v-model="summaryElderId" :min="1" controls-position="right" />
          <span style="margin-left: 12px">周期：</span>
          <el-input v-model="summaryPeriod" placeholder="yyyy-MM（留空=当月）" style="width: 180px" />
          <el-button type="primary" :loading="summaryLoading" @click="runSummaryGenerate">生成摘要</el-button>
        </div>
        <el-descriptions v-if="summaryResult" :column="1" border class="insight-desc">
          <el-descriptions-item label="关怀摘要">{{ summaryResult.summary || '-' }}</el-descriptions-item>
          <el-descriptions-item label="活动建议">{{ summaryResult.activitySuggestions || '-' }}</el-descriptions-item>
          <el-descriptions-item label="素材来源">{{ summaryResult.sourceRefs || '-' }}</el-descriptions-item>
          <el-descriptions-item label="确认状态">
            <el-tag :type="summaryResult.confirmAt ? 'success' : 'info'" size="small">
              {{ summaryResult.confirmAt ? '社工已确认' : '待社工确认' }}
            </el-tag>
            <el-tag class="ml8" :type="summaryResult.pushStatus === '已推送' ? 'success' : 'info'" size="small">
              {{ summaryResult.pushStatus }}
            </el-tag>
          </el-descriptions-item>
        </el-descriptions>
        <el-alert type="info" :closable="false" class="insight-alert" title="摘要写入关怀摘要台账，经社工确认后可在“关怀摘要”页面推送。" />
      </section>

      <!-- A-05 家属沟通摘要 -->
      <section v-show="activeTab === 'comm'">
        <div class="insight-row">
          <span>老人ID：</span>
          <el-input-number v-model="commElderId" :min="1" controls-position="right" />
          <el-button type="primary" :loading="commLoading" @click="runCommSummary">生成要点与草稿</el-button>
        </div>
        <el-descriptions v-if="commResult" :column="1" border class="insight-desc">
          <el-descriptions-item label="老人">{{ commResult.elderName }}（近30天沟通 {{ commResult.recordCount }} 次）</el-descriptions-item>
          <el-descriptions-item label="要点卡">
            <div style="white-space: pre-line">{{ commResult.points }}</div>
          </el-descriptions-item>
          <el-descriptions-item label="沟通草稿">
            <div style="white-space: pre-line">{{ commResult.draft }}</div>
          </el-descriptions-item>
        </el-descriptions>
        <el-alert v-if="commResult" type="info" :closable="false" class="insight-alert" :title="commResult.note" />
      </section>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { ElMessage } from 'element-plus'
import { MagicStick, DataAnalysis, DocumentChecked, Warning, Phone, Check } from '@element-plus/icons-vue'
import {
  opsQuery, nursingQualityCheck, admissionRiskGenerate, admissionRiskConfirm,
  careSummaryGenerate, familyCommSummary
} from '../../api/ai'

// 能力菜单定义
const capabilities = [
  { key: 'ops', code: 'A-01', name: '运营问答', desc: '自然语言查询床位、欠费等运营指标', icon: DataAnalysis },
  { key: 'quality', code: 'A-02', name: '记录质检', desc: '护理记录缺项、雷同与过简抽查', icon: DocumentChecked },
  { key: 'risk', code: 'A-03', name: '入住风险', desc: 'AI 风险分级评估 + 人工确认', icon: Warning },
  { key: 'summary', code: 'A-04', name: '关怀摘要', desc: '周期内饮食、活动与情绪回顾', icon: MagicStick },
  { key: 'comm', code: 'A-05', name: '沟通摘要', desc: '家属来电要点卡与回复草稿', icon: Phone }
]

const activeTab = ref('ops')

// A-01
const opsQuestion = ref('')
const opsLoading = ref(false)
const opsResult = ref(null)
async function runOpsQuery() {
  if (!opsQuestion.value.trim()) { ElMessage.warning('请输入问题'); return }
  opsLoading.value = true
  try {
    const res = await opsQuery(opsQuestion.value.trim())
    opsResult.value = res.data ?? res
  } catch (err) {
    ElMessage.error(err?.response?.data?.message || '查询失败')
  } finally { opsLoading.value = false }
}

// A-02
const qualityDays = ref(7)
const qualityLoading = ref(false)
const qualityResult = ref(null)
async function runQualityCheck() {
  qualityLoading.value = true
  try {
    const res = await nursingQualityCheck(null, qualityDays.value)
    qualityResult.value = res.data ?? res
  } catch (err) {
    ElMessage.error(err?.response?.data?.message || '质检失败')
  } finally { qualityLoading.value = false }
}

// A-03
const riskElderId = ref(1)
const riskLoading = ref(false)
const riskResult = ref(null)
async function runRiskGenerate() {
  riskLoading.value = true
  try {
    const res = await admissionRiskGenerate(riskElderId.value)
    riskResult.value = res.data ?? res
    ElMessage.success('已生成，待人工确认')
  } catch (err) {
    ElMessage.error(err?.response?.data?.message || '生成失败')
  } finally { riskLoading.value = false }
}
async function runRiskConfirm() {
  riskLoading.value = true
  try {
    const res = await admissionRiskConfirm(riskResult.value.id)
    riskResult.value = res.data ?? res
    ElMessage.success('已确认生效')
  } catch (err) {
    ElMessage.error(err?.response?.data?.message || '确认失败')
  } finally { riskLoading.value = false }
}

// A-04
const summaryElderId = ref(1)
const summaryPeriod = ref('')
const summaryLoading = ref(false)
const summaryResult = ref(null)
async function runSummaryGenerate() {
  summaryLoading.value = true
  try {
    const res = await careSummaryGenerate(summaryElderId.value, summaryPeriod.value || undefined)
    summaryResult.value = res.data ?? res
    ElMessage.success('摘要已生成/更新')
  } catch (err) {
    ElMessage.error(err?.response?.data?.message || '生成失败')
  } finally { summaryLoading.value = false }
}

// A-05
const commElderId = ref(1)
const commLoading = ref(false)
const commResult = ref(null)
async function runCommSummary() {
  commLoading.value = true
  try {
    const res = await familyCommSummary(commElderId.value)
    commResult.value = res.data ?? res
  } catch (err) {
    ElMessage.error(err?.response?.data?.message || '生成失败')
  } finally { commLoading.value = false }
}
</script>

<style scoped>
/* ===== 页头（与 AI 对话页一致的风格） ===== */
.insights-container { padding: 4px; }
.page-header { display: flex; align-items: center; gap: 14px; margin-bottom: 18px; }
.header-icon {
  width: 48px; height: 48px; border-radius: 14px; flex-shrink: 0;
  background: linear-gradient(135deg, #2f6f62, #5d9c8c);
  display: flex; align-items: center; justify-content: center;
  box-shadow: 0 10px 22px rgba(47, 111, 98, 0.28);
}
.header-text h2 { margin: 0; font-size: 20px; color: #244b42; letter-spacing: 0.5px; }
.header-text p { margin: 3px 0 0; font-size: 13px; color: var(--care-muted, #6b7a75); }

/* ===== 能力菜单 ===== */
.cap-menu { display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 12px; margin-bottom: 16px; }
.cap-card {
  position: relative; display: flex; align-items: flex-start; gap: 10px;
  padding: 14px 15px; text-align: left; font: inherit;
  background: #fff; border: 1.5px solid #e0eae6; border-radius: 14px;
  cursor: pointer; transition: all 0.2s ease;
}
.cap-card:hover { transform: translateY(-2px); border-color: #8abfb0; box-shadow: 0 8px 18px rgba(47, 111, 98, 0.12); }
.cap-card.active {
  border-color: #2f6f62;
  background: linear-gradient(180deg, #f2f8f5, #fff);
  box-shadow: 0 10px 24px rgba(47, 111, 98, 0.16);
}
.cap-icon {
  width: 38px; height: 38px; border-radius: 11px; flex-shrink: 0;
  background: linear-gradient(135deg, #97b7b1, #b7cdc8);
  display: flex; align-items: center; justify-content: center;
  transition: all 0.2s ease;
}
.cap-card.active .cap-icon, .cap-card:hover .cap-icon {
  background: linear-gradient(135deg, #2f6f62, #5d9c8c);
  box-shadow: 0 6px 14px rgba(47, 111, 98, 0.3);
}
.cap-body { display: flex; flex-direction: column; gap: 4px; min-width: 0; }
.cap-title-row { display: flex; align-items: center; gap: 6px; }
.cap-name { font-size: 14px; font-weight: 600; color: #1e2a27; }
.cap-code {
  font-size: 10px; font-weight: 600; color: #2f6f62;
  background: #dfeadf; border-radius: 6px; padding: 1px 6px; letter-spacing: 0.5px;
}
.cap-card.active .cap-code { background: #2f6f62; color: #fff; }
.cap-desc { font-size: 12px; color: #8a978f; line-height: 1.4; }
.cap-check {
  position: absolute; top: 10px; right: 10px;
  width: 18px; height: 18px; border-radius: 50%;
  background: #2f6f62; color: #fff;
  display: flex; align-items: center; justify-content: center;
  opacity: 0; transform: scale(0.5); transition: all 0.2s ease;
}
.cap-card.active .cap-check { opacity: 1; transform: scale(1); }

/* ===== 能力面板 ===== */
.panel-area {
  background: #fff; border-radius: 18px; padding: 20px 22px;
  box-shadow: 0 14px 34px rgba(55, 82, 72, 0.08);
  border: 1px solid rgba(255, 255, 255, 0.6);
}

/* ===== 面板内部（沿用原有样式） ===== */
.insight-row { display: flex; align-items: center; gap: 8px; margin-bottom: 16px; flex-wrap: wrap; }
.insight-alert { margin-bottom: 12px; }
.metric-cards { display: flex; flex-wrap: wrap; gap: 12px; margin-bottom: 12px; }
.metric-card { border: 1px solid #e4e7ed; border-radius: 8px; padding: 12px 18px; min-width: 150px; background: #fafcfb; }
.metric-name { font-size: 13px; color: #6b7c74; }
.metric-value { font-size: 24px; font-weight: 700; color: #1f6f54; margin: 4px 0; }
.metric-unit { font-size: 12px; font-weight: 400; margin-left: 4px; color: #90a19a; }
.metric-caliber { font-size: 11px; color: #9aa8a2; max-width: 170px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.insight-table { margin-bottom: 12px; }
.insight-desc { margin-bottom: 12px; }
.ml8 { margin-left: 8px; }
</style>
