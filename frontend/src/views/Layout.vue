<template>
  <el-container class="layout">
    <el-aside width="252px" class="aside">
      <div class="logo">
        <div class="mark">
          <svg viewBox="0 0 128 128" xmlns="http://www.w3.org/2000/svg">
            <defs>
              <linearGradient id="aside-bg" x1="0%" y1="0%" x2="100%" y2="100%">
                <stop offset="0%" style="stop-color:#2f6f62" />
                <stop offset="100%" style="stop-color:#1a4a3e" />
              </linearGradient>
            </defs>
            <rect width="128" height="128" rx="28" fill="url(#aside-bg)" />
            <path
              d="M64 95 C40 72, 28 58, 28 46 C28 35, 37 28, 46 28 C52 28, 58 32, 64 38 C70 32, 76 28, 82 28 C91 28, 100 35, 100 46 C100 58, 88 72, 64 95Z"
              fill="white" opacity="0.95" />
            <rect x="58" y="50" width="12" height="28" rx="3" fill="#2f6f62" />
            <rect x="50" y="58" width="28" height="12" rx="3" fill="#2f6f62" />
          </svg>
        </div>
        <div>
          <strong>安养智联</strong>
          <span>NexusCare</span>
        </div>
      </div>

      <div class="menu-wrap">
        <el-menu router :default-active="$route.path" background-color="transparent" text-color="#dce8e0"
          active-text-color="#f2c96d" :unique-opened="false">

          <template v-for="group in filteredMenuGroups" :key="group.groupName || 'default-group'">
            <template v-if="!group.groupName">
              <el-menu-item v-for="item in group.children" :key="item.path" :index="`/${item.path}`">
                <el-icon>
                  <component :is="item.icon" />
                </el-icon>
                <span>{{ item.title }}</span>
              </el-menu-item>
            </template>

            <el-sub-menu v-else :index="group.groupName">
              <template #title>
                <el-icon>
                  <component :is="group.icon" />
                </el-icon>
                <span>{{ group.groupName }}</span>
              </template>
              <el-menu-item v-for="item in group.children" :key="item.path" :index="`/${item.path}`">
                <el-icon>
                  <component :is="item.icon" />
                </el-icon>
                <span>{{ item.title }}</span>
              </el-menu-item>
            </el-sub-menu>
          </template>

          <div class="menu-divider"></div>

          <el-menu-item index="/profile">
            <el-icon>
              <UserFilled />
            </el-icon>
            <span>个人信息</span>
          </el-menu-item>
        </el-menu>
      </div>

      <div class="aside-footer">
        <span>NexusCare &copy; 2026</span>
      </div>
    </el-aside>

    <el-container class="right-wrap">
      <el-header class="header">
        <div class="header-left">
          <h2>{{ $route.meta.title || '安养智联 · 智慧养老综合管理平台' }}</h2>
          <p>今天也把复杂的照护工作梳理得稳稳当当。</p>
        </div>
        <div class="header-right">
          <!-- P0-5 我的站内通知（未读红点） -->
          <el-badge :value="unreadCount" :hidden="!unreadCount" :max="99" class="notice-badge">
            <el-button circle text class="notice-btn" @click="openNotifications">
              <el-icon :size="20">
                <Bell />
              </el-icon>
            </el-button>
          </el-badge>
          <el-dropdown trigger="click">
            <div class="user">
              <el-avatar :size="36" class="user-avatar">
                {{ userStore.user?.name?.slice(0, 1) }}
              </el-avatar>
              <div class="user-meta">
                <span class="user-name">{{ userStore.user?.name }}</span>
                <span class="user-role">{{ roleName }}<template v-if="userStore.dataScope"> · {{ scopeName }}</template></span>
              </div>
            </div>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item @click="$router.push('/profile')">
                  <el-icon>
                    <User />
                  </el-icon>个人信息
                </el-dropdown-item>
                <el-dropdown-item divided @click="logout">
                  <el-icon>
                    <SwitchButton />
                  </el-icon>退出登录
                </el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </el-header>

      <el-main class="main">
        <router-view v-slot="{ Component, route }">
          <transition name="page-fade">
            <component :is="Component" :key="route.path" />
          </transition>
        </router-view>
      </el-main>
    </el-container>

    <!-- P0-5 我的通知抽屉 -->
    <el-drawer v-model="noticeVisible" title="我的通知" size="420px">
      <div class="notice-toolbar">
        <el-button size="small" text type="primary" :disabled="!unreadCount" @click="markAllRead">
          全部已读
        </el-button>
        <el-button size="small" text @click="loadNotifications">刷新</el-button>
      </div>
      <el-empty v-if="!notifications.length && !noticeLoading" description="暂无通知" />
      <div v-for="item in notifications" :key="item.id" class="notice-item"
        :class="{ unread: !item.readFlag, [`lv-${item.level}`]: true }" @click="onNoticeClick(item)">
        <div class="notice-item-head">
          <el-tag v-if="item.level" :type="levelTagType(item.level)" size="small" effect="light">{{ item.level }}</el-tag>
          <span class="notice-title">{{ item.title }}</span>
        </div>
        <div class="notice-content">{{ item.content }}</div>
        <div class="notice-foot">
          <span>{{ formatTime(item.createTime) }}</span>
          <el-button v-if="!item.readFlag" link type="primary" size="small"
            @click.stop="markRead(item)">标记已读</el-button>
          <span v-else class="notice-read-label">已读</span>
        </div>
      </div>
    </el-drawer>
  </el-container>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { menuGroups } from '../router'
import { roleName as roleNameOf, dataScopeName } from '../constants/roles'
import { useUserStore } from '../stores/user'
import request from '../utils/request'
import {
  DataAnalysis, UserFilled, Avatar, House, CirclePlus, Remove, Van,
  Food, Calendar, Connection, Star, ShoppingCart, Medal, FirstAidKit,
  DocumentChecked, User, Document, SwitchButton, Bell,
  OfficeBuilding, Switch, Warning, CopyDocument, TrendCharts, Location,
  Wallet, Tickets, SetUp, Money, Discount, Setting, Key, Menu, Cpu,
  ChatLineSquare, ChatDotRound, Search, Collection, Memo
} from '@element-plus/icons-vue'

const router = useRouter()
const userStore = useUserStore()

// ===================== P0-5 站内通知 =====================
const unreadCount = ref(0)
const noticeVisible = ref(false)
const noticeLoading = ref(false)
const notifications = ref([])
let noticeTimer = null

const refreshUnread = async () => {
  try {
    unreadCount.value = await request.get('/notifications/unread-count')
  } catch (e) {
    // 静默：轮询失败不打扰用户
  }
}

const loadNotifications = async () => {
  noticeLoading.value = true
  try {
    const page = await request.get('/notifications/my', { params: { current: 1, size: 50 } })
    notifications.value = page?.records || []
    await refreshUnread()
  } finally {
    noticeLoading.value = false
  }
}

const openNotifications = () => {
  noticeVisible.value = true
  loadNotifications()
}

const markRead = async (item) => {
  await request.put(`/notifications/${item.id}/read`)
  item.readFlag = 1
  await refreshUnread()
}

const markAllRead = async () => {
  await request.put('/notifications/read-all')
  notifications.value.forEach(n => { n.readFlag = 1 })
  await refreshUnread()
}

const onNoticeClick = (item) => {
  if (!item.readFlag) {
    markRead(item)
  }
  if (item.bizType === 'incident' && item.bizId) {
    noticeVisible.value = false
    router.push('/incidents')
  }
}

const levelTagType = (level) => ({
  较重: 'warning',
  严重: 'danger',
  重大: 'danger'
}[level] || 'info')

const formatTime = (t) => (t ? String(t).replace('T', ' ').slice(0, 16) : '')

onMounted(() => {
  refreshUnread()
  noticeTimer = setInterval(refreshUnread, 30000)
})
onBeforeUnmount(() => {
  if (noticeTimer) clearInterval(noticeTimer)
})

// 新版角色明细显示名（兼容新旧两套角色码），并在角标展示数据范围
const roleName = computed(() => roleNameOf(userStore.role) || '未知')
const scopeName = computed(() => dataScopeName(userStore.dataScope))

const filteredMenuGroups = computed(() =>
  menuGroups
    .map(group => ({
      ...group,
      children: group.children.filter(item => userStore.hasRole(item.roles))
    }))
    .filter(group => group.children.length > 0)
)

const logout = () => {
  userStore.logout()
  router.push('/login')
}
</script>

<style scoped>
.layout {
  height: 100vh;
  overflow: hidden;
}

.aside {
  height: 100%;
  padding: 24px 14px 12px;
  background:
    radial-gradient(circle at 20% 10%, rgba(242, 201, 109, 0.26), transparent 10rem),
    linear-gradient(180deg, #244b42, #142d28);
  display: flex;
  flex-direction: column;
}

.menu-wrap {
  flex: 1;
  overflow-y: auto;
  padding-right: 6px;
}

.menu-wrap::-webkit-scrollbar {
  width: 4px;
}

.menu-wrap::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.2);
  border-radius: 4px;
}

.logo {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 8px 10px 24px;
  color: #fff;
  flex-shrink: 0;
}

.mark {
  width: 44px;
  height: 44px;
  border-radius: 16px;
  overflow: hidden;
  flex-shrink: 0;
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.2);
}

.mark svg {
  width: 100%;
  height: 100%;
  display: block;
}

.logo strong {
  font-size: 15px;
  letter-spacing: 0.02em;
}

.logo span {
  display: block;
  margin-top: 4px;
  color: #b8ccc4;
  font-size: 12px;
}

.menu-divider {
  height: 1px;
  background: rgba(255, 255, 255, 0.08);
  margin: 8px 16px;
}

.aside-footer {
  padding: 12px 10px 0;
  flex-shrink: 0;
}

.aside-footer span {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.2);
  letter-spacing: 0.05em;
}

.el-menu {
  border: 0;
}

:deep(.el-menu-item) {
  border-radius: 10px;
  margin-bottom: 2px;
  transition: all 0.2s ease;
}

:deep(.el-menu-item:hover) {
  background: rgba(255, 255, 255, 0.08) !important;
}

:deep(.el-menu-item.is-active) {
  background: rgba(242, 201, 109, 0.12) !important;
}

:deep(.el-sub-menu__title) {
  padding-left: 20px !important;
  border-radius: 10px;
  transition: all 0.2s ease;
}

:deep(.el-sub-menu__title:hover) {
  background: rgba(255, 255, 255, 0.08) !important;
}

:deep(.el-sub-menu .el-menu-item) {
  padding-left: 54px !important;
  min-width: auto;
}

:deep(.el-sub-menu__icon-arrow) {
  color: #dce8e0 !important;
}

.right-wrap {
  height: 100%;
  display: flex;
  flex-direction: column;
  background: #f5f8f7;
}

.header {
  height: 82px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 28px;
  background: rgba(255, 255, 255, 0.8);
  backdrop-filter: blur(12px);
  border-bottom: 1px solid #e8f0ed;
  flex-shrink: 0;
}

.header-left h2 {
  margin: 0 0 4px;
  font-size: 20px;
  color: #244b42;
}

.header-left p {
  margin: 0;
  color: #8aaa9e;
  font-size: 13px;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 16px;
}

.notice-btn {
  color: #244b42;
}

.notice-badge {
  display: flex;
  align-items: center;
}

.notice-toolbar {
  display: flex;
  justify-content: flex-end;
  gap: 4px;
  margin-bottom: 8px;
}

.notice-item {
  padding: 12px 14px;
  border: 1px solid #e8f0ed;
  border-radius: 12px;
  margin-bottom: 10px;
  cursor: pointer;
  transition: box-shadow 0.2s ease;
  background: #fff;
}

.notice-item:hover {
  box-shadow: 0 4px 14px rgba(36, 75, 66, 0.1);
}

.notice-item.unread {
  border-left: 4px solid #2f6f62;
  background: #f4faf8;
}

.notice-item.lv-严重.unread,
.notice-item.lv-重大.unread {
  border-left-color: #d9534f;
}

.notice-item.lv-较重.unread {
  border-left-color: #e6a23c;
}

.notice-item-head {
  display: flex;
  align-items: center;
  gap: 8px;
}

.notice-title {
  font-weight: 600;
  color: #244b42;
  font-size: 14px;
}

.notice-content {
  margin-top: 6px;
  color: #5f7d73;
  font-size: 13px;
  line-height: 1.5;
}

.notice-foot {
  margin-top: 8px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  color: #9fb8af;
  font-size: 12px;
}

.notice-read-label {
  color: #b8ccc4;
}

.user {
  display: flex;
  align-items: center;
  gap: 12px;
  cursor: pointer;
  padding: 6px 12px;
  border-radius: 12px;
  transition: background 0.2s ease;
}

.user:hover {
  background: #f0f7f5;
}

.user-avatar {
  background: linear-gradient(135deg, #2f6f62, #4a9e8f);
  color: #fff;
  font-weight: 700;
}

.user-meta {
  display: flex;
  flex-direction: column;
  line-height: 1.3;
}

.user-name {
  font-weight: 600;
  color: #244b42;
  font-size: 14px;
}

.user-role {
  font-size: 12px;
  color: #8aaa9e;
}

.main {
  padding: 26px;
  flex: 1;
  overflow-y: auto;
  position: relative;
}

.page-fade-enter-active,
.page-fade-leave-active {
  transition: opacity 0.15s ease, transform 0.15s ease;
}

.page-fade-enter-active {
  z-index: 1;
}

.page-fade-leave-active {
  position: absolute;
  width: 100%;
  z-index: 0;
}

.page-fade-enter-from {
  opacity: 0;
  transform: translateY(8px);
}

.page-fade-leave-to {
  opacity: 0;
  transform: translateY(-4px);
}
</style>