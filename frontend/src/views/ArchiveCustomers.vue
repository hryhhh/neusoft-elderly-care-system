<template>
  <el-card class="page-card fade-up">
    <div class="toolbar">
      <div class="toolbar-left">
        <el-input v-model="query.keyword" clearable placeholder="搜索姓名、编号或手机号" style="width: 260px"
          @keyup.enter="load" :prefix-icon="Search" />
        <el-button type="primary" @click="load" :loading="loading" :disabled="loading">搜索</el-button>
      </div>
      <div class="toolbar-right">
        <el-tag type="info">仅含 退住 / 转介 状态档案；每次调阅均写入操作审计</el-tag>
      </div>
    </div>

    <el-skeleton v-if="loading" :rows="6" animated class="table-skeleton" />

    <div class="table-scroll-wrap" v-else>
      <el-table :data="rows" stripe border :cell-style="{ padding: '10px 6px', textAlign: 'center' }"
        :header-cell-style="{ background: '#f5faf8', color: '#244b42', fontWeight: 600, textAlign: 'center' }"
        class="data-table" @row-click="openDetail">
        <el-table-column label="序号" width="70" align="center">
          <template #default="{ $index }">{{ (query.current - 1) * query.size + $index + 1 }}</template>
        </el-table-column>
        <el-table-column prop="customerNo" label="客户编号" min-width="110" align="center" />
        <el-table-column prop="name" label="姓名" min-width="100" align="center" />
        <el-table-column prop="gender" label="性别" width="70" align="center" />
        <el-table-column prop="age" label="年龄" width="70" align="center" />
        <el-table-column prop="phone" label="联系电话" min-width="120" align="center" />
        <el-table-column prop="careLevel" label="照护等级" width="100" align="center" />
        <el-table-column prop="status" label="档案状态" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="row.status === '退住' ? 'info' : 'warning'" size="small">{{ row.status }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="updateTime" label="最后更新" min-width="160" align="center" />
        <el-table-column label="操作" width="110" fixed="right" align="center">
          <template #default="{ row }">
            <el-button size="small" @click.stop="openDetail(row)">调阅</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>

    <el-pagination v-model:current-page="query.current" v-model:page-size="query.size" background
      layout="total, sizes, prev, pager, next, jumper" :total="total" class="pagination custom-pagination"
      @current-change="load" :page-sizes="[10, 20, 50]" @size-change="onSizeChange" />
  </el-card>

  <el-drawer v-model="detailVisible" title="归档档案调阅" size="520px" :close-on-click-modal="false">
    <el-descriptions :column="1" border :label-style="{ width: '130px', fontWeight: 600 }">
      <el-descriptions-item label="客户编号">{{ detail.customerNo || '-' }}</el-descriptions-item>
      <el-descriptions-item label="姓名">{{ detail.name || '-' }}</el-descriptions-item>
      <el-descriptions-item label="性别/年龄">{{ detail.gender || '-' }} / {{ detail.age ?? '-' }}</el-descriptions-item>
      <el-descriptions-item label="联系电话">{{ detail.phone || '-' }}</el-descriptions-item>
      <el-descriptions-item label="紧急联系人">{{ detail.emergencyContact || '-' }}</el-descriptions-item>
      <el-descriptions-item label="入住日期">{{ detail.checkInDate || '-' }}</el-descriptions-item>
      <el-descriptions-item label="健康状态">{{ detail.healthStatus || '-' }}</el-descriptions-item>
      <el-descriptions-item label="照护等级">{{ detail.careLevel || '-' }}</el-descriptions-item>
      <el-descriptions-item label="档案状态">{{ detail.status || '-' }}</el-descriptions-item>
      <el-descriptions-item label="备注">{{ detail.remark || '-' }}</el-descriptions-item>
    </el-descriptions>
    <el-alert v-if="detailVisible" type="success" :closable="false" style="margin-top: 12px"
      title="本次调阅已写入操作审计（audit_log），可在【系统管理 → 操作审计】中追溯。" />
  </el-drawer>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { Search } from '@element-plus/icons-vue'
import { archiveListApi, archiveDetailApi } from '../api/crud'

const query = reactive({ current: 1, size: 10, keyword: '' })
const rows = ref([])
const total = ref(0)
const loading = ref(false)
const detailVisible = ref(false)
const detail = ref({})

async function load() {
  loading.value = true
  try {
    const res = await archiveListApi({ current: query.current, size: query.size, keyword: query.keyword })
    const data = res.data ?? res
    rows.value = data?.records || []
    total.value = data?.total || 0
  } catch (err) {
    ElMessage.error(err?.response?.data?.message || '加载失败')
  } finally {
    loading.value = false
  }
}

async function openDetail(row) {
  try {
    const res = await archiveDetailApi(row.id)
    detail.value = res.data ?? res
    detailVisible.value = true
    ElMessage.success('调阅成功，已留痕审计')
  } catch (err) {
    ElMessage.error(err?.response?.data?.message || '调阅失败')
  }
}

function onSizeChange() {
  query.current = 1
  load()
}

onMounted(load)
</script>
