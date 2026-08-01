import request from '@/utils/request'
import { downloadFile } from '@/utils/download'

export const authApi = {
  login: data => request.post('/auth/login', data),
  config: () => request.get('/auth/config'),
  me: () => request.get('/auth/me'),
  updateProfile: data => request.put('/auth/profile', data),
  changePassword: data => request.put('/auth/password', data)
}

export const healthApi = {
  check: () => request.get('/health')
}

export const dashboardApi = {
  stats: () => request.get('/dashboard/stats')
}

export const fileApi = {
  upload: file => {
    const fd = new FormData()
    fd.append('file', file)
    return request.post('/files/upload', fd, { headers: { 'Content-Type': 'multipart/form-data' } })
  }
}

export const targetApi = {
  tree: params => request.get('/admin/targets/tree', { params }),
  options: () => request.get('/admin/targets/options'),
  get: id => request.get(`/admin/targets/${id}`),
  create: data => request.post('/admin/targets', data),
  update: (id, data) => request.put(`/admin/targets/${id}`, data),
  remove: id => request.delete(`/admin/targets/${id}`)
}

export const subjectApi = {
  page: params => request.get('/admin/subjects', { params }),
  get: id => request.get(`/admin/subjects/${id}`),
  create: data => request.post('/admin/subjects', data),
  update: (id, data) => request.put(`/admin/subjects/${id}`, data),
  remove: id => request.delete(`/admin/subjects/${id}`)
}

export const indicatorApi = {
  page: params => request.get('/admin/indicators', { params }),
  get: id => request.get(`/admin/indicators/${id}`),
  create: data => request.post('/admin/indicators', data),
  update: (id, data) => request.put(`/admin/indicators/${id}`, data),
  remove: id => request.delete(`/admin/indicators/${id}`),
  sqlPreview: data => request.post('/admin/indicators/sql-preview', data)
}

export const indicatorL1Api = {
  page: params => request.get('/admin/indicator-l1', { params }),
  options: params => request.get('/admin/indicator-l1/options', { params }),
  get: id => request.get(`/admin/indicator-l1/${id}`),
  create: data => request.post('/admin/indicator-l1', data),
  update: (id, data) => request.put(`/admin/indicator-l1/${id}`, data),
  remove: id => request.delete(`/admin/indicator-l1/${id}`),
  exportExcel: params => downloadFile('/admin/indicator-l1/export', params, '一级指标.xlsx')
}

export const indicatorL2Api = {
  page: params => request.get('/admin/indicator-l2', { params }),
  get: id => request.get(`/admin/indicator-l2/${id}`),
  create: data => request.post('/admin/indicator-l2', data),
  update: (id, data) => request.put(`/admin/indicator-l2/${id}`, data),
  remove: id => request.delete(`/admin/indicator-l2/${id}`),
  exportExcel: params => downloadFile('/admin/indicator-l2/export', params, '二级指标.xlsx'),
  listRules: l2Id => request.get(`/admin/indicator-l2/${l2Id}/rules`),
  createRule: (l2Id, data) => request.post(`/admin/indicator-l2/${l2Id}/rules`, data),
  updateRule: (l2Id, ruleId, data) => request.put(`/admin/indicator-l2/${l2Id}/rules/${ruleId}`, data),
  removeRule: (l2Id, ruleId) => request.delete(`/admin/indicator-l2/${l2Id}/rules/${ruleId}`)
}

export const periodApi = {
  page: params => request.get('/admin/periods', { params }),
  options: () => request.get('/admin/periods/options'),
  get: id => request.get(`/admin/periods/${id}`),
  create: data => request.post('/admin/periods', data),
  update: (id, data) => request.put(`/admin/periods/${id}`, data),
  remove: id => request.delete(`/admin/periods/${id}`)
}

export const taskApi = {
  page: params => request.get('/tasks', { params }),
  get: id => request.get(`/tasks/${id}`),
  create: data => request.post('/tasks', data),
  update: (id, data) => request.put(`/tasks/${id}`, data),
  remove: id => request.delete(`/tasks/${id}`),
  exportExcel: params => downloadFile('/tasks/export', params, '考核任务.xlsx'),
  dispatch: periodId => request.post(`/tasks/${periodId}/dispatch`),
  periodTemplates: () => request.get('/tasks/period-templates'),
  indicatorTree: () => request.get('/tasks/indicator-tree'),
  uploadAttachment: (id, file) => {
    const fd = new FormData()
    fd.append('file', file)
    return request.post(`/tasks/${id}/attachments`, fd, {
      headers: { 'Content-Type': 'multipart/form-data' }
    })
  },
  deleteAttachment: (id, attId) => request.delete(`/tasks/${id}/attachments/${attId}`),
  getScope: id => request.get(`/tasks/${id}/scope`),
  saveScope: (id, data) => request.put(`/tasks/${id}/scope`, data),
  pause: id => request.post(`/tasks/${id}/pause`),
  resume: id => request.post(`/tasks/${id}/resume`),
  start: id => request.post(`/tasks/${id}/start`),
  batchStart: ids => request.post('/tasks/batch/start', { ids }),
  batchPause: ids => request.post('/tasks/batch/pause', { ids }),
  batchDelete: ids => request.post('/tasks/batch/delete', { ids })
}

export const fillApi = {
  page: params => request.get('/fills', { params }),
  pendingTasks: params => request.get('/fills/pending-tasks', { params }),
  get: id => request.get(`/fills/${id}`),
  createFromTask: taskId => request.post(`/fills/from-task/${taskId}`),
  save: (id, data, audit = false) => request.put(`/fills/${id}`, data, { params: { audit } }),
  uploadAttachment: (fillId, detailId, file) => {
    const fd = new FormData()
    fd.append('file', file)
    return request.post(`/fills/${fillId}/details/${detailId}/attachments`, fd, {
      headers: { 'Content-Type': 'multipart/form-data' }
    })
  },
  deleteAttachment: (fillId, attId) => request.delete(`/fills/${fillId}/attachments/${attId}`),
  submit: id => request.post(`/fills/${id}/submit`),
  audit: (id, data) => request.post(`/fills/${id}/audit`, data)
}

export const resultApi = {
  page: params => request.get('/results', { params }),
  get: id => request.get(`/results/${id}`)
}

export const assessmentResultApi = {
  list: params => request.get('/assessment-results/list', { params }),
  byTask: (periodId, params = {}) => request.get('/assessment-results/by-task', {
    params: { ...(periodId != null ? { periodId } : {}), ...params }
  }),
  byTarget: params => request.get('/assessment-results/by-target', { params }),
  byCategory: (assessCategory, params = {}) => request.get('/assessment-results/by-category', {
    params: { ...(assessCategory ? { assessCategory } : {}), ...params }
  }),
  taskOptions: () => request.get('/assessment-results/task-options'),
  targetOptions: () => request.get('/assessment-results/target-options')
}

export const noticeApi = {
  published: params => request.get('/notices/published', { params }),
  page: params => request.get('/notices', { params }),
  get: id => request.get(`/notices/${id}`),
  create: data => request.post('/notices', data),
  update: (id, data) => request.put(`/notices/${id}`, data),
  remove: id => request.delete(`/notices/${id}`),
  publish: id => request.post(`/notices/${id}/publish`)
}

export const orgApi = {
  tree: () => request.get('/system/orgs/tree'),
  page: params => request.get('/system/orgs', { params }),
  get: id => request.get(`/system/orgs/${id}`),
  create: data => request.post('/system/orgs', data),
  update: (id, data) => request.put(`/system/orgs/${id}`, data),
  remove: id => request.delete(`/system/orgs/${id}`),
  import: file => {
    const fd = new FormData()
    fd.append('file', file)
    return request.post('/system/orgs/import', fd, { headers: { 'Content-Type': 'multipart/form-data' } })
  },
  exportExcel: () => downloadFile('/system/orgs/export', {}, '组织机构.xlsx')
}

export const userApi = {
  page: params => request.get('/system/users', { params }),
  get: id => request.get(`/system/users/${id}`),
  create: data => request.post('/system/users', data),
  update: (id, data) => request.put(`/system/users/${id}`, data),
  remove: id => request.delete(`/system/users/${id}`),
  updateStatus: (id, status) => request.put(`/system/users/${id}/status`, null, { params: { status } }),
  resetPassword: id => request.post(`/system/users/${id}/reset-password`),
  assignRoles: (id, ids) => request.put(`/system/users/${id}/roles`, { ids }),
  import: file => {
    const fd = new FormData()
    fd.append('file', file)
    return request.post('/system/users/import', fd, { headers: { 'Content-Type': 'multipart/form-data' } })
  },
  exportExcel: params => downloadFile('/system/users/export', params, '用户列表.xlsx')
}

export const menuApi = {
  nav: () => request.get('/system/menus/nav'),
  tree: params => request.get('/system/menus/tree', { params }),
  get: id => request.get(`/system/menus/${id}`),
  create: data => request.post('/system/menus', data),
  update: (id, data) => request.put(`/system/menus/${id}`, data),
  remove: id => request.delete(`/system/menus/${id}`),
  syncFromLayout: () => request.post('/system/menus/sync')
}

export const dictApi = {
  page: params => request.get('/system/dicts', { params }),
  types: () => request.get('/system/dicts/types'),
  all: () => request.get('/system/dicts/all'),
  get: id => request.get(`/system/dicts/${id}`),
  create: data => request.post('/system/dicts', data),
  update: (id, data) => request.put(`/system/dicts/${id}`, data),
  remove: id => request.delete(`/system/dicts/${id}`)
}

export const scheduledTaskApi = {
  list: () => request.get('/system/scheduled-tasks'),
  get: id => request.get(`/system/scheduled-tasks/${id}`),
  update: (id, data) => request.put(`/system/scheduled-tasks/${id}`, data),
  enable: id => request.post(`/system/scheduled-tasks/${id}/enable`),
  disable: id => request.post(`/system/scheduled-tasks/${id}/disable`),
  run: id => request.post(`/system/scheduled-tasks/${id}/run`),
  reload: () => request.post('/system/scheduled-tasks/reload')
}

export const datasourceApi = {
  types: () => request.get('/system/datasources/types'),
  page: params => request.get('/system/datasources', { params }),
  get: id => request.get(`/system/datasources/${id}`),
  create: data => request.post('/system/datasources', data),
  update: (id, data) => request.put(`/system/datasources/${id}`, data),
  remove: id => request.delete(`/system/datasources/${id}`),
  test: data => request.post('/system/datasources/test', data),
  testById: id => request.post(`/system/datasources/${id}/test`),
  metadata: (id, params) => request.get(`/system/datasources/${id}/metadata`, { params })
}

export const roleApi = {
  all: () => request.get('/system/roles/all'),
  page: params => request.get('/system/roles', { params }),
  get: id => request.get(`/system/roles/${id}`),
  create: data => request.post('/system/roles', data),
  update: (id, data) => request.put(`/system/roles/${id}`, data),
  remove: id => request.delete(`/system/roles/${id}`),
  permissionIds: id => request.get(`/system/roles/${id}/permissions`),
  assignPermissions: (id, ids) => request.put(`/system/roles/${id}/permissions`, { ids }),
  userIds: id => request.get(`/system/roles/${id}/users`),
  assignUsers: (id, ids) => request.put(`/system/roles/${id}/users`, { ids })
}
