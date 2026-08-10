import axios from 'axios'
import { ElMessage } from 'element-plus'

const request = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || '/api',
  timeout: 30000
})

function clearAuthAndRedirectToLogin() {
  localStorage.removeItem('token')
  localStorage.removeItem('user')
  if (window.location.hash.includes('admin-login')) {
    return
  }
  window.location.hash = '#/admin-login'
}

request.interceptors.request.use(config => {
  config.headers = config.headers || {}
  const token = localStorage.getItem('token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

request.interceptors.response.use(
  res => {
    const body = res.data
    if (body && body.code !== undefined && body.code !== 200) {
      // 仅未认证跳转登录；403 权限不足只提示，不踢出
      if (body.code === 401) {
        clearAuthAndRedirectToLogin()
      }
      ElMessage.error(body.message || '请求失败')
      return Promise.reject(new Error(body.message || '请求失败'))
    }
    return body
  },
  err => {
    const status = err.response?.status
    if (status === 401) {
      clearAuthAndRedirectToLogin()
    }
    ElMessage.error(err.response?.data?.message || err.message || '网络错误')
    return Promise.reject(err)
  }
)

export default request
