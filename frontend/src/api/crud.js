import request from '../utils/request'

export const pageApi = (resource, params, config = {}) => request.get(`/${resource}/page`, { params, ...config })
export const listApi = (resource) => request.get(`/${resource}`)
export const detailApi = (resource, id) => request.get(`/${resource}/${id}`)
export const createApi = (resource, data) => request.post(`/${resource}`, data)
export const updateApi = (resource, id, data) => request.put(`/${resource}/${id}`, data)
export const deleteApi = (resource, id) => request.delete(`/${resource}/${id}`)
export const outingReturnApi = (id) => request.post(`/outings/${id}/return`)
export const nursingConfirmApi = (id, result) => request.post(`/nursing-records/${id}/confirm`, null, { params: { result } })
export const actionApi = (resource, id, action, params) =>
  request.post(`/${resource}/${id}/${action}`, null, { params })
export const archiveListApi = (params) => request.get('/customers/archive', { params })
export const archiveDetailApi = (id) => request.get(`/customers/archive/${id}`)
export const feeReminderGenerateApi = () => request.post('/fee-reminders/generate')
export const careTaskGenerateApi = (date) => request.post('/care-tasks/generate', null, { params: { date } })
export const exportApi = (resource, params) => request.get(`/${resource}/export`, { params, responseType: 'blob' })
