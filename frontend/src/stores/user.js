import { defineStore } from 'pinia'
import { login as loginApi, me, profile as profileApi } from '../api/auth'
import { toRoleCode } from '../constants/roles'

const readJson = (key) => {
  try { return JSON.parse(localStorage.getItem(key) || 'null') } catch { return null }
}

export const useUserStore = defineStore('user', {
  state: () => ({
    token: localStorage.getItem('token') || '',
    user: readJson('user'),
    // 新版 RBAC 角色明细（sys_role.role_code 列表与数据范围）
    roleCodes: readJson('roleCodes') || [],
    dataScope: localStorage.getItem('dataScope') || ''
  }),
  getters: {
    // 旧版单角色列（sys_user.role），兼容保留
    role: (state) => state.user?.role || '',
    // 归一化为新版角色码集合：roleCodes ∪ legacy→code 映射
    normalizedRoleCodes: (state) => {
      const codes = new Set((state.roleCodes || []).map(toRoleCode))
      if (state.user?.role) codes.add(toRoleCode(state.user.role))
      return [...codes]
    },
    isAdmin() {
      return this.normalizedRoleCodes.includes('R_ADMIN')
    },
    // 兼容两套角色码的判断：传入 ['R_ADMIN', ...]
    hasRole() {
      return (roles) => {
        if (!roles?.length) return true
        const mine = this.normalizedRoleCodes
        return roles.some(r => mine.includes(toRoleCode(r)))
      }
    }
  },
  actions: {
    async login(form) {
      const data = await loginApi(form)
      this.token = data.token
      this.user = data.user
      this.roleCodes = data.roleCodes || []
      this.dataScope = data.dataScope || ''
      localStorage.setItem('token', data.token)
      localStorage.setItem('user', JSON.stringify(data.user))
      localStorage.setItem('roleCodes', JSON.stringify(this.roleCodes))
      localStorage.setItem('dataScope', this.dataScope)
    },
    async fetchMe() {
      // 用户基础信息 + 新版角色明细（/auth/profile：roleCodes/dataScope，失败时保留原值兜底）
      const [data, prof] = await Promise.all([me(), profileApi().catch(() => null)])
      this.user = data
      if (prof) {
        if (prof.roleCodes) this.roleCodes = prof.roleCodes
        if (prof.dataScope) this.dataScope = prof.dataScope
        if (!data.role && prof.role) data.role = prof.role
      }
      localStorage.setItem('user', JSON.stringify(data))
      localStorage.setItem('roleCodes', JSON.stringify(this.roleCodes))
      localStorage.setItem('dataScope', this.dataScope)
    },
    logout() {
      this.token = ''
      this.user = null
      this.roleCodes = []
      this.dataScope = ''
      localStorage.removeItem('token')
      localStorage.removeItem('user')
      localStorage.removeItem('roleCodes')
      localStorage.removeItem('dataScope')
    }
  }
})
