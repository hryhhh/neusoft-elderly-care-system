<template>
  <el-card class="page-card fade-up">
    <el-tabs v-model="activeTab">
      <!-- A-01 养老运营问答 -->
      <el-tab-pane label="运营问答 (A-01)" name="ops">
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
      </el-tab-pane>

      <!-- A-02 护理记录质检 -->
      <el-tab-pane label="记录质检 (A-02)" name="quality">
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
      </el-tab-pane>

      <!-- A-03 入住风险评估 -->
      <el-tab-pane label="入住风险 (A-03)" name="risk">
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
        <el-alert type="info" :closable="false" class="insight-alert
" title="AI 结果仅供参考，须经护理主管/医生人工确认后方可用于照护决策。" />
      </el-tab-pane>

      <!-- A-04 关怀摘要 -->
      <el-tab-pane label="关怀摘要 (A-04)" name="summary">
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
              {{ summaryResult.confirmAt ? '社工资已确认' : '待社工资确认' }}
            </el-tag>
            <el-tag class="ml8" :type="summaryResult.pushStatus === '已推送' ? 'success' : 'info'" size="small">
              {{ summaryResult.pushStatus }}
            </el-tag>
          </el-descriptions-item>
        </el-descriptions>
        <el-alert type="info" :closable="false" class="insight-alert" title="摘要写入关怀摘要台账，经社工资确认后可在“关怀摘要”页面推送。" />
      </el-tab-pane>

      <!-- A-05 家属沟通摘要 -->
      <el-tab-pane label="沟通摘要 (A-05)" name="comm">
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
      </el-tab-pane>
    </el-tabs>
  </el-card>
</template>

<script setup>
import { ref } from 'vue'
import { ElMessage } from 'element-plus'
import {
  opsQuery, nursingQualityCheck, admissionRiskGenerate, admissionRiskConfirm,
  careSummaryGenerate, familyCommSummary
} from '../../api/ai'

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
