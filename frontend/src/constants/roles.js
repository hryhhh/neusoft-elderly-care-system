/**
 * 新版 RBAC 角色明细（与后端 sys_role 表一致）
 *
 * - code:      新版角色码（sys_role.role_code，JWT role_codes / 登录响应 roleCodes）
 * - legacy:    旧版角色码（sys_user.role 列，后端 @PreAuthorize 与用户管理仍使用）
 * - name:      角色显示名
 * - dataScope: 数据范围（ALL 全院 / ORG 全机构 / UNIT 本护理单元 / SELF 本人）
 * - desc:      角色职责说明
 */
export const ROLES = [
  { code: 'R_ADMIN',         legacy: 'ROLE_ADMIN',         name: '系统管理员', dataScope: 'ALL',  desc: '系统配置与账号管理' },
  { code: 'R_SUPERVISOR',    legacy: 'ROLE_SUPERVISOR',    name: '院长',       dataScope: 'ORG',  desc: '全模块查看与审核（照护等级/护理计划/减免）' },
  { code: 'R_NURSE_MANAGER', legacy: 'ROLE_MANAGER',       name: '护理主管',   dataScope: 'UNIT', desc: '本护理单元业务管理' },
  { code: 'R_CAREGIVER',     legacy: 'ROLE_NURSE',         name: '护理员',     dataScope: 'SELF', desc: '本人护理任务与记录' },
  { code: 'R_SOCIAL_WORKER', legacy: 'ROLE_SOCIAL_WORKER', name: '社工',       dataScope: 'ORG',  desc: '活动与家属服务' },
  { code: 'R_FAMILY',        legacy: 'ROLE_USER',          name: '家属',       dataScope: 'SELF', desc: '仅授权老人范围内只读' },
  { code: 'R_FINANCE',       legacy: 'ROLE_FINANCE',       name: '财务',       dataScope: 'ORG',  desc: '账单与收缴' }
]

/** 数据范围显示名 */
export const DATA_SCOPES = { ALL: '全院', ORG: '全机构', UNIT: '本护理单元', SELF: '本人' }

/** 按新版码或旧版码查角色明细 */
export const roleDetail = (codeOrLegacy) => ROLES.find(r => r.code === codeOrLegacy || r.legacy === codeOrLegacy)

/** 任意码 → 新版角色码（未匹配时原样返回） */
export const toRoleCode = (codeOrLegacy) => roleDetail(codeOrLegacy)?.code || codeOrLegacy

/** 任意码 → 旧版角色码（未匹配时原样返回） */
export const toLegacyRole = (codeOrLegacy) => roleDetail(codeOrLegacy)?.legacy || codeOrLegacy

/** 任意码 → 角色显示名（未匹配时原样返回） */
export const roleName = (codeOrLegacy) => roleDetail(codeOrLegacy)?.name || codeOrLegacy

/** 任意码 → 数据范围显示名 */
export const dataScopeName = (scope) => DATA_SCOPES[scope] || scope || '-'
