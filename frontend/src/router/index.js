import { createRouter, createWebHistory } from 'vue-router'
import { useUserStore } from '../stores/user'

// 登录/注册/布局 — 首屏必需，同步导入
import Login from '../views/Login.vue'
import Register from '../views/Register.vue'
import Layout from '../views/Layout.vue'

// 业务页面 — 懒加载
const Dashboard = () => import('../views/Dashboard.vue')
const CrudPage = () => import('../views/CrudPage.vue')
const MealCalendar = () => import('../views/MealCalendar.vue')
const Profile = () => import('../views/Profile.vue')
const AiChat = () => import('../views/ai/AiChat.vue')
const RagQuery = () => import('../views/ai/RagQuery.vue')
const KnowledgeBase = () => import('../views/ai/KnowledgeBase.vue')
const HealthAnalysis = () => import('../views/ai/HealthAnalysis.vue')
const CareRecommendation = () => import('../views/ai/CareRecommendation.vue')
const AiInsights = () => import('../views/ai/AiInsights.vue')
const ArchiveCustomers = () => import('../views/ArchiveCustomers.vue')

// ==========【最终菜单：用户管理 独立显示，无嵌套子项】==========
export const menuGroups = [
  // 首页
  {
    groupName: '',
    children: [
      { path: 'dashboard', title: '运营仪表盘', icon: 'DataAnalysis', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER', 'R_SOCIAL_WORKER', 'R_FINANCE'], type: 'dashboard' },
    ]
  },
  // 分组1：入住管理
  {
    groupName: '入住管理',
    icon: 'House',
    children: [
      { path: 'customers', title: '客户管理', resource: 'customers', icon: 'Avatar', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_SOCIAL_WORKER', 'R_FINANCE'] },
      { path: 'beds', title: '床位管理', resource: 'beds', icon: 'House', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'rooms', title: '房间管理', resource: 'rooms', icon: 'OfficeBuilding', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'bed-changes', title: '床位变更记录', resource: 'bed-changes', icon: 'Switch', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'admission-risks', title: '入住风险评估', resource: 'admission-risks', icon: 'Warning', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
    ]
  },
  // 分组1-1：老人档案
  {
    groupName: '老人档案',
    icon: 'Document',
    children: [
      { path: 'assessments', title: '能力评估', resource: 'assessments', icon: 'CopyDocument', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_SOCIAL_WORKER'] },
      { path: 'care-level-changes', title: '照护等级变更', resource: 'care-level-changes', icon: 'TrendCharts', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_SOCIAL_WORKER'] },
      { path: 'family-contacts', title: '家属授权', resource: 'family-contacts', icon: 'User', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_SOCIAL_WORKER'] },
      { path: 'medications', title: '用药档案', resource: 'medications', icon: 'FirstAidKit', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_SOCIAL_WORKER'] },
      { path: 'archived-customers', title: '档案归档调阅', icon: 'FolderOpened', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_SOCIAL_WORKER'], archive: true },
    ]
  },
  // 分组2：出入登记
  {
    groupName: '出入登记',
    icon: 'Document',
    children: [
      { path: 'check-ins', title: '入住登记', resource: 'check-ins', icon: 'CirclePlus', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'check-outs', title: '退住登记', resource: 'check-outs', icon: 'Remove', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'outings', title: '外出登记', resource: 'outings', icon: 'Van', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
    ]
  },

  // 分组4：服务管理
  {
    groupName: '服务管理',
    icon: 'Star',
    children: [
      { path: 'service-relations', title: '服务对象', resource: 'service-relations', icon: 'Connection', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'care-services', title: '服务关注', resource: 'care-services', icon: 'Star', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'service-purchases', title: '服务购买', resource: 'service-purchases', icon: 'ShoppingCart', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
    ]
  },
  // 分组4-1：费用管理
  {
    groupName: '费用管理',
    icon: 'Wallet',
    children: [
      { path: 'fee-items', title: '收费项目', resource: 'fee-items', icon: 'Tickets', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_FINANCE'] },
      { path: 'fee-rules', title: '计费规则', resource: 'fee-rules', icon: 'SetUp', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_FINANCE'] },
      { path: 'fee-bills', title: '月度账单', resource: 'fee-bills', icon: 'Document', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_FAMILY', 'R_FINANCE'] },
      { path: 'fee-payments', title: '缴费记录', resource: 'fee-payments', icon: 'Money', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_FINANCE'] },
      { path: 'fee-reductions', title: '费用减免', resource: 'fee-reductions', icon: 'Discount', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_FINANCE'] },
      { path: 'fee-reminders', title: '欠费提醒', resource: 'fee-reminders', icon: 'Bell', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_FINANCE'] },
    ]
  },
  // 分组3：餐饮活动
  {
    groupName: '餐饮活动',
    icon: 'Food',
    children: [
      { path: 'meals', title: '膳食管理', resource: 'meals', icon: 'Food', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER', 'R_SOCIAL_WORKER'] },
      { path: 'meal-calendar', title: '膳食日历', resource: 'meals', icon: 'Calendar', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER', 'R_SOCIAL_WORKER'], calendar: true },
      { path: 'activities', title: '活动计划', resource: 'activities', icon: 'Flag', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER', 'R_SOCIAL_WORKER'] },
      { path: 'activity-participations', title: '活动参与记录', resource: 'activity-participations', icon: 'Finished', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER', 'R_SOCIAL_WORKER'] },
      { path: 'care-summaries', title: '关怀摘要', resource: 'care-summaries', icon: 'Sunny', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER', 'R_SOCIAL_WORKER'] },
    ]
  },
  // 分组5：护理模块
  {
    groupName: '护理管理',
    icon: 'Medal',
    children: [
      { path: 'care-plans', title: '护理计划', resource: 'care-plans', icon: 'Notebook', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'care-plan-items', title: '计划项目', resource: 'care-plan-items', icon: 'Tickets', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'care-tasks', title: '护理任务', resource: 'care-tasks', icon: 'AlarmClock', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'nursing-levels', title: '护理级别', resource: 'nursing-levels', icon: 'Medal', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'nursing-items', title: '护理内容', resource: 'nursing-items', icon: 'FirstAidKit', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'nursing-records', title: '护理记录', resource: 'nursing-records', icon: 'DocumentChecked', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'shifts', title: '班次定义', resource: 'shifts', icon: 'Timer', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'shift-assignments', title: '排班', resource: 'shift-assignments', icon: 'Calendar', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'handovers', title: '交接班', resource: 'handovers', icon: 'RefreshLeft', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'handover-items', title: '交接明细', resource: 'handover-items', icon: 'List', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'nurse-areas', title: '负责区域', resource: 'nurse-areas', icon: 'Location', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
    ]
  },
  // 分组5-1：质量管理
  {
    groupName: '质量管理',
    icon: 'CircleCheck',
    children: [
      { path: 'incidents', title: '异常事件', resource: 'incidents', icon: 'WarningFilled', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER'] },
      { path: 'inspection-plans', title: '检查计划', resource: 'inspection-plans', icon: 'Search', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
      { path: 'inspection-issues', title: '整改跟踪', resource: 'inspection-issues', icon: 'Tools', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'] },
    ]
  },
  // 分组5-2：家属服务
  {
    groupName: '家属服务',
    icon: 'Phone',
    children: [
      { path: 'family-visits', title: '探视登记', resource: 'family-visits', icon: 'Postcard', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_SOCIAL_WORKER', 'R_FAMILY'] },
      { path: 'family-communications', title: '沟通记录', resource: 'family-communications', icon: 'ChatLineRound', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_SOCIAL_WORKER', 'R_FAMILY'] },
      { path: 'family-feedbacks', title: '意见投诉', resource: 'family-feedbacks', icon: 'ChatDotSquare', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_SOCIAL_WORKER', 'R_FAMILY'] },
    ]
  },
  // 分组6：AI智能服务
  {
    groupName: 'AI智能服务',
    icon: 'ChatDotRound',
    children: [
      { path: 'ai-chat', title: 'AI对话', icon: 'ChatDotRound', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER', 'R_FAMILY'], ai: 'AiChat' },
      { path: 'rag-query', title: 'RAG检索问答', icon: 'Search', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_FAMILY'], ai: 'RagQuery' },
      { path: 'knowledge-base', title: '知识库管理', icon: 'Collection', roles: ['R_ADMIN', 'R_NURSE_MANAGER', 'R_SUPERVISOR'], ai: 'KnowledgeBase' },
      { path: 'health-analysis', title: '健康评估', icon: 'FirstAidKit', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'], ai: 'HealthAnalysis' },
      { path: 'care-recommendation', title: '护理方案推荐', icon: 'Memo', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'], ai: 'CareRecommendation' },
      { path: 'ai-insights', title: 'AI 业务能力', icon: 'MagicStick', roles: ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER'], ai: 'AiInsights' },
    ]
  },
  // ✅ 独立菜单项：系统管理（员工/角色/菜单/审计）
  {
    groupName: '系统管理',
    icon: 'Setting',
    children: [
      { path: 'staffs', title: '员工管理', resource: 'staffs', icon: 'UserFilled', roles: ['R_ADMIN', 'R_NURSE_MANAGER'] },
      { path: 'roles', title: '角色权限', resource: 'roles', icon: 'Key', roles: ['R_ADMIN'] },
      { path: 'menus', title: '菜单权限', resource: 'menus', icon: 'Menu', roles: ['R_ADMIN'] },
      { path: 'audit-logs', title: '操作审计', resource: 'audit-logs', icon: 'Tickets', roles: ['R_ADMIN'] },
      { path: 'ai-logs', title: 'AI 结果审计', resource: 'ai-logs', icon: 'Cpu', roles: ['R_ADMIN', 'R_NURSE_MANAGER', 'R_SUPERVISOR'] },
      { path: 'ai-feedbacks', title: 'AI 反馈复盘', resource: 'ai-feedbacks', icon: 'ChatLineSquare', roles: ['R_ADMIN', 'R_NURSE_MANAGER', 'R_SUPERVISOR'] },
    ]
  },
  // ✅ 独立菜单项：用户管理（无分组、无子节点，直接显示）
  {
    groupName: '',
    children: [
      { path: 'users', title: '用户管理', resource: 'users', icon: 'UserFilled', roles: ['R_ADMIN', 'R_SUPERVISOR'] }
    ]
  }
]

const allModules = menuGroups.flatMap(group => group.children)

const aiComponentMap = { AiChat, RagQuery, KnowledgeBase, HealthAnalysis, CareRecommendation, AiInsights }

const routes = [
  { path: '/login', component: Login },
  { path: '/register', component: Register },
  {
    path: '/',
    component: Layout,
    redirect: () => {
      const userStore = useUserStore()
      if (!userStore.token) return '/login'
      // 家属无老人档案/入住管理权限，落地到自己的月度账单页
      return userStore.hasRole(['R_FAMILY']) ? '/fee-bills' : '/dashboard'
    },
    children: [
      { path: 'profile', component: Profile, meta: { title: '个人信息' } },
      ...allModules.map((item) => ({
        path: item.path,
        component: item.ai ? aiComponentMap[item.ai]
          : (item.archive ? ArchiveCustomers
            : (item.type === 'dashboard' ? Dashboard : (item.calendar ? MealCalendar : CrudPage))),
        props: { module: item },
        meta: { title: item.title, roles: item.roles }
      }))
    ]
  },
  // 未匹配路径兜底，避免白屏
  { path: '/:pathMatch(.*)*', redirect: '/login' }
]

const router = createRouter({ history: createWebHistory(), routes })

router.beforeEach((to) => {
  const userStore = useUserStore()
  const isAuthPage = ['/login', '/register'].includes(to.path)
  if (!isAuthPage && !userStore.token) return '/login'

  // token 存在但用户信息缺失（localStorage 脏数据）：清理后回登录页
  if (userStore.token && !userStore.role) {
    userStore.logout()
    return '/login'
  }

  // hasRole 兼容新版 R_* 与旧版 ROLE_* 两套角色码
  const roles = to.meta.roles
  if (roles?.length && !userStore.hasRole(roles)) {
    // 回退到当前角色可访问的第一个菜单；固定回退到被拦截路径本身会造成跳转死循环
    const firstAllowed = allModules.find(item => item.roles?.length && userStore.hasRole(item.roles))
    const fallback = userStore.hasRole(['R_FAMILY'])
      ? '/fee-bills'
      : (firstAllowed ? `/${firstAllowed.path}` : '/dashboard')
    return to.path === fallback ? false : fallback
  }
})

export default router