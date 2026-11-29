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
      { path: 'dashboard', title: '运营仪表盘', icon: 'DataAnalysis', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR'], type: 'dashboard' },
    ]
  },
  // 分组1：入住管理
  {
    groupName: '入住管理',
    icon: 'House',
    children: [
      { path: 'customers', title: '客户管理', resource: 'customers', icon: 'Avatar', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_USER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER', 'ROLE_FINANCE'] },
      { path: 'beds', title: '床位管理', resource: 'beds', icon: 'House', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'rooms', title: '房间管理', resource: 'rooms', icon: 'OfficeBuilding', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'bed-changes', title: '床位变更记录', resource: 'bed-changes', icon: 'Switch', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'admission-risks', title: '入住风险评估', resource: 'admission-risks', icon: 'Warning', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR'] },
    ]
  },
  // 分组1-1：老人档案
  {
    groupName: '老人档案',
    icon: 'Document',
    children: [
      { path: 'assessments', title: '能力评估', resource: 'assessments', icon: 'CopyDocument', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER', 'ROLE_FINANCE'] },
      { path: 'care-level-changes', title: '照护等级变更', resource: 'care-level-changes', icon: 'TrendCharts', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER', 'ROLE_FINANCE'] },
      { path: 'family-contacts', title: '家属授权', resource: 'family-contacts', icon: 'User', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER', 'ROLE_FINANCE'] },
      { path: 'medications', title: '用药档案', resource: 'medications', icon: 'FirstAidKit', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER', 'ROLE_FINANCE'] },
      { path: 'archived-customers', title: '档案归档调阅', icon: 'FolderOpened', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER', 'ROLE_FINANCE'], archive: true },
    ]
  },
  // 分组2：出入登记
  {
    groupName: '出入登记',
    icon: 'Document',
    children: [
      { path: 'check-ins', title: '入住登记', resource: 'check-ins', icon: 'CirclePlus', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'check-outs', title: '退住登记', resource: 'check-outs', icon: 'Remove', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'outings', title: '外出登记', resource: 'outings', icon: 'Van', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_USER', 'ROLE_SUPERVISOR'] },
    ]
  },

  // 分组4：服务管理
  {
    groupName: '服务管理',
    icon: 'Star',
    children: [
      { path: 'service-relations', title: '服务对象', resource: 'service-relations', icon: 'Connection', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'care-services', title: '服务关注', resource: 'care-services', icon: 'Star', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_USER', 'ROLE_SUPERVISOR'] },
      { path: 'service-purchases', title: '服务购买', resource: 'service-purchases', icon: 'ShoppingCart', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_USER', 'ROLE_SUPERVISOR'] },
    ]
  },
  // 分组4-1：费用管理
  {
    groupName: '费用管理',
    icon: 'Wallet',
    children: [
      { path: 'fee-items', title: '收费项目', resource: 'fee-items', icon: 'Tickets', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_FINANCE'] },
      { path: 'fee-rules', title: '计费规则', resource: 'fee-rules', icon: 'SetUp', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_FINANCE'] },
      { path: 'fee-bills', title: '月度账单', resource: 'fee-bills', icon: 'Document', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_FINANCE'] },
      { path: 'fee-payments', title: '缴费记录', resource: 'fee-payments', icon: 'Money', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_FINANCE'] },
      { path: 'fee-reductions', title: '费用减免', resource: 'fee-reductions', icon: 'Discount', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_FINANCE'] },
      { path: 'fee-reminders', title: '欠费提醒', resource: 'fee-reminders', icon: 'Bell', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_FINANCE'] },
    ]
  },
  // 分组3：餐饮活动
  {
    groupName: '餐饮活动',
    icon: 'Food',
    children: [
      { path: 'meals', title: '膳食管理', resource: 'meals', icon: 'Food', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_USER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER'] },
      { path: 'meal-calendar', title: '膳食日历', resource: 'meals', icon: 'Calendar', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_USER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER'], calendar: true },
      { path: 'activities', title: '活动计划', resource: 'activities', icon: 'Flag', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER'] },
      { path: 'activity-participations', title: '活动参与记录', resource: 'activity-participations', icon: 'Finished', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER'] },
      { path: 'care-summaries', title: '关怀摘要', resource: 'care-summaries', icon: 'Sunny', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER'] },
    ]
  },
  // 分组5：护理模块
  {
    groupName: '护理管理',
    icon: 'Medal',
    children: [
      { path: 'care-plans', title: '护理计划', resource: 'care-plans', icon: 'Notebook', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR'] },
      { path: 'care-plan-items', title: '计划项目', resource: 'care-plan-items', icon: 'Tickets', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR'] },
      { path: 'care-tasks', title: '护理任务', resource: 'care-tasks', icon: 'AlarmClock', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR'] },
      { path: 'nursing-levels', title: '护理级别', resource: 'nursing-levels', icon: 'Medal', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_USER', 'ROLE_SUPERVISOR'] },
      { path: 'nursing-items', title: '护理内容', resource: 'nursing-items', icon: 'FirstAidKit', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_USER', 'ROLE_SUPERVISOR'] },
      { path: 'nursing-records', title: '护理记录', resource: 'nursing-records', icon: 'DocumentChecked', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_USER', 'ROLE_SUPERVISOR'] },
      { path: 'shifts', title: '班次定义', resource: 'shifts', icon: 'Timer', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'shift-assignments', title: '排班', resource: 'shift-assignments', icon: 'Calendar', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'handovers', title: '交接班', resource: 'handovers', icon: 'RefreshLeft', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR'] },
      { path: 'handover-items', title: '交接明细', resource: 'handover-items', icon: 'List', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR'] },
      { path: 'nurse-areas', title: '负责区域', resource: 'nurse-areas', icon: 'Location', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
    ]
  },
  // 分组5-1：质量管理
  {
    groupName: '质量管理',
    icon: 'CircleCheck',
    children: [
      { path: 'incidents', title: '异常事件', resource: 'incidents', icon: 'WarningFilled', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR'] },
      { path: 'inspection-plans', title: '检查计划', resource: 'inspection-plans', icon: 'Search', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'inspection-issues', title: '整改跟踪', resource: 'inspection-issues', icon: 'Tools', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
    ]
  },
  // 分组5-2：家属服务
  {
    groupName: '家属服务',
    icon: 'Phone',
    children: [
      { path: 'family-visits', title: '探视登记', resource: 'family-visits', icon: 'Postcard', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER'] },
      { path: 'family-communications', title: '沟通记录', resource: 'family-communications', icon: 'ChatLineRound', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER'] },
      { path: 'family-feedbacks', title: '意见投诉', resource: 'family-feedbacks', icon: 'ChatDotSquare', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR', 'ROLE_SOCIAL_WORKER'] },
    ]
  },
  // 分组6：AI智能服务
  {
    groupName: 'AI智能服务',
    icon: 'ChatDotRound',
    children: [
      { path: 'ai-chat', title: 'AI对话', icon: 'ChatDotRound', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_NURSE', 'ROLE_USER', 'ROLE_SUPERVISOR'], ai: 'AiChat' },
      { path: 'rag-query', title: 'RAG检索问答', icon: 'Search', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_USER', 'ROLE_SUPERVISOR'], ai: 'RagQuery' },
      { path: 'knowledge-base', title: '知识库管理', icon: 'Collection', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'], ai: 'KnowledgeBase' },
      { path: 'health-analysis', title: '健康评估', icon: 'FirstAidKit', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'], ai: 'HealthAnalysis' },
      { path: 'care-recommendation', title: '护理方案推荐', icon: 'Memo', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'], ai: 'CareRecommendation' },
      { path: 'ai-insights', title: 'AI 业务能力', icon: 'MagicStick', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'], ai: 'AiInsights' },
    ]
  },
  // ✅ 独立菜单项：系统管理（员工/角色/菜单/审计）
  {
    groupName: '系统管理',
    icon: 'Setting',
    children: [
      { path: 'staffs', title: '员工管理', resource: 'staffs', icon: 'UserFilled', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'roles', title: '角色权限', resource: 'roles', icon: 'Key', roles: ['ROLE_ADMIN', 'ROLE_SUPERVISOR'] },
      { path: 'menus', title: '菜单权限', resource: 'menus', icon: 'Menu', roles: ['ROLE_ADMIN', 'ROLE_SUPERVISOR'] },
      { path: 'audit-logs', title: '操作审计', resource: 'audit-logs', icon: 'Tickets', roles: ['ROLE_ADMIN', 'ROLE_SUPERVISOR'] },
      { path: 'ai-logs', title: 'AI 结果审计', resource: 'ai-logs', icon: 'Cpu', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
      { path: 'ai-feedbacks', title: 'AI 反馈复盘', resource: 'ai-feedbacks', icon: 'ChatLineSquare', roles: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SUPERVISOR'] },
    ]
  },
  // ✅ 独立菜单项：用户管理（无分组、无子节点，直接显示）
  {
    groupName: '',
    children: [
      { path: 'users', title: '用户管理', resource: 'users', icon: 'UserFilled', roles: ['ROLE_ADMIN', 'ROLE_SUPERVISOR'] }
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
      return userStore.role === 'ROLE_USER' ? '/customers' : '/dashboard'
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

  const roles = to.meta.roles
  if (roles?.length && !roles.includes(userStore.role)) {
    const fallback = userStore.role === 'ROLE_USER' ? '/customers' : '/dashboard'
    return to.path === fallback ? false : fallback
  }
})

export default router