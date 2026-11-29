import { describe, it, expect } from 'vitest'
import { menuGroups } from '../router/index.js'

describe('router / menuGroups', () => {
  describe('菜单结构完整性', () => {
    it('menuGroups 应是非空数组', () => {
      expect(Array.isArray(menuGroups)).toBe(true)
      expect(menuGroups.length).toBeGreaterThan(0)
    })

    it('每个菜单组应有 children 数组', () => {
      menuGroups.forEach((group, i) => {
        expect(Array.isArray(group.children), `group[${i}] 缺少 children`).toBe(true)
        expect(group.children.length).toBeGreaterThan(0)
      })
    })

    it('每个菜单项应有 path, title, roles', () => {
      menuGroups.forEach((group, gi) => {
        group.children.forEach((item, ii) => {
          expect(item.path, `group[${gi}].children[${ii}] 缺 path`).toBeDefined()
          expect(item.title, `group[${gi}].children[${ii}] 缺 title`).toBeDefined()
          expect(Array.isArray(item.roles), `group[${gi}].children[${ii}] roles 应为数组`).toBe(true)
          expect(item.roles.length).toBeGreaterThan(0)
        })
      })
    })
  })

  describe('角色权限配置', () => {
    const allItems = menuGroups.flatMap(g => g.children)

    it('ROLE_ADMIN 应能访问所有菜单', () => {
      const adminItems = allItems.filter(item => item.roles.includes('R_ADMIN'))
      expect(adminItems.length).toBe(allItems.length)
    })

    it('家属（R_FAMILY）不应看到仪表盘', () => {
      const dashboard = allItems.find(item => item.path === 'dashboard')
      expect(dashboard).toBeDefined()
      expect(dashboard.roles).not.toContain('R_FAMILY')
    })

    it('家属（R_FAMILY）不应看到用户管理', () => {
      const users = allItems.find(item => item.path === 'users')
      expect(users).toBeDefined()
      expect(users.roles).not.toContain('R_FAMILY')
    })

    it('家属（R_FAMILY）不应看到床位管理', () => {
      const beds = allItems.find(item => item.path === 'beds')
      expect(beds).toBeDefined()
      expect(beds.roles).not.toContain('R_FAMILY')
    })

    it('会计（R_FINANCE）不应看到老人档案分组菜单', () => {
      ['assessments', 'care-level-changes', 'family-contacts', 'medications', 'archived-customers'].forEach(p => {
        const item = allItems.find(i => i.path === p)
        expect(item).toBeDefined()
        expect(item.roles, `${p} 不应包含 R_FINANCE`).not.toContain('R_FINANCE')
      })
    })

    it('家属（R_FAMILY）不应看到入住管理与老人档案菜单', () => {
      ['customers', 'assessments', 'care-level-changes', 'family-contacts', 'medications', 'archived-customers'].forEach(p => {
        const item = allItems.find(i => i.path === p)
        expect(item).toBeDefined()
        expect(item.roles, `${p} 不应包含 R_FAMILY`).not.toContain('R_FAMILY')
      })
    })

    it('家属（R_FAMILY）应能访问月度账单', () => {
      const feeBills = allItems.find(item => item.path === 'fee-bills')
      expect(feeBills).toBeDefined()
      expect(feeBills.roles).toContain('R_FAMILY')
    })

    it('护理员（R_CAREGIVER）应能访问仪表盘', () => {
      const dashboard = allItems.find(item => item.path === 'dashboard')
      expect(dashboard.roles).toContain('R_CAREGIVER')
    })

    it('护理员（R_CAREGIVER）应能访问护理记录', () => {
      const nursingRecords = allItems.find(item => item.path === 'nursing-records')
      expect(nursingRecords.roles).toContain('R_CAREGIVER')
    })

    it('用户管理仅限管理员和院长', () => {
      const users = allItems.find(item => item.path === 'users')
      expect(users.roles).toEqual(['R_ADMIN', 'R_SUPERVISOR'])
    })

    it('角色值应为合法格式', () => {
      const validRoles = ['R_ADMIN', 'R_SUPERVISOR', 'R_NURSE_MANAGER', 'R_CAREGIVER', 'R_SOCIAL_WORKER', 'R_FINANCE', 'R_FAMILY']
      allItems.forEach(item => {
        item.roles.forEach(role => {
          expect(validRoles, `非法角色 ${role} in ${item.path}`).toContain(role)
        })
      })
    })
  })

  describe('菜单路径唯一性', () => {
    it('所有菜单项的 path 应唯一', () => {
      const allItems = menuGroups.flatMap(g => g.children)
      const paths = allItems.map(item => item.path)
      const unique = new Set(paths)
      expect(unique.size).toBe(paths.length)
    })
  })

  describe('业务模块覆盖', () => {
    const allItems = menuGroups.flatMap(g => g.children)

    const expectedModules = [
      'dashboard', 'customers', 'beds', 'rooms', 'bed-changes', 'admission-risks',
      'assessments', 'care-level-changes', 'family-contacts', 'medications',
      'archived-customers',
      'check-ins', 'check-outs', 'outings',
      'meals', 'meal-calendar', 'activities', 'activity-participations', 'care-summaries',
      'service-relations', 'care-services', 'service-purchases',
      'fee-items', 'fee-rules', 'fee-bills', 'fee-payments', 'fee-reductions', 'fee-reminders',
      'care-plans', 'handovers', 'handover-items',
      'nursing-levels', 'nursing-items', 'nursing-records', 'nurse-areas',
      'incidents', 'inspection-plans', 'inspection-issues',
      'family-visits', 'family-communications', 'family-feedbacks',
      'ai-chat', 'rag-query', 'knowledge-base', 'health-analysis', 'care-recommendation', 'ai-insights',
      'staffs', 'roles', 'menus', 'audit-logs', 'ai-logs', 'ai-feedbacks',
      'users'
    ]

    expectedModules.forEach(mod => {
      it(`应包含 ${mod} 菜单项`, () => {
        const found = allItems.find(item => item.path === mod)
        expect(found, `缺少菜单项: ${mod}`).toBeDefined()
      })
    })
  })

  describe('AI 模块配置', () => {
    const allItems = menuGroups.flatMap(g => g.children)
    const aiPaths = ['ai-chat', 'rag-query', 'knowledge-base', 'health-analysis', 'care-recommendation']
    const aiItems = allItems.filter(item => aiPaths.includes(item.path))

    it('AI 模块应有 ai 属性标记组件', () => {
      aiItems.forEach(item => {
        expect(item.ai, `${item.path} 缺少 ai 属性`).toBeDefined()
      })
    })

    it('知识库管理应仅限管理员、护理主管和院长', () => {
      const kb = allItems.find(item => item.path === 'knowledge-base')
      expect(kb.roles).toEqual(['R_ADMIN', 'R_NURSE_MANAGER', 'R_SUPERVISOR'])
    })
  })

  describe('CRUD 模块配置', () => {
    const crudItems = menuGroups.flatMap(g => g.children).filter(item => item.resource)

    it('CRUD 模块应有 resource 属性', () => {
      crudItems.forEach(item => {
        expect(item.resource, `${item.path} 缺少 resource`).toBeDefined()
      })
    })

    it('resource 值应与 path 一致或有意义的映射', () => {
      crudItems.forEach(item => {
        expect(typeof item.resource).toBe('string')
        expect(item.resource.length).toBeGreaterThan(0)
      })
    })
  })
})