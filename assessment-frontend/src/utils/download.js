import axios from 'axios'
import { ElMessage } from 'element-plus'

const baseURL = import.meta.env.VITE_API_BASE_URL || '/api'

/**
 * 下载 Excel 等二进制文件（不走 JSON 拦截器）
 */
export async function downloadFile(path, params = {}, filename = 'export.xlsx') {
  try {
    const res = await axios.get(`${baseURL}${path}`, {
      params,
      responseType: 'blob',
      timeout: 120000
    })
    const type = res.headers['content-type'] || ''
    if (type.includes('application/json')) {
      const text = await res.data.text()
      const json = JSON.parse(text)
      ElMessage.error(json.message || '导出失败')
      return
    }
    const blob = new Blob([res.data], { type: type || 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = filename
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
    URL.revokeObjectURL(url)
  } catch (e) {
    ElMessage.error(e.response?.data?.message || e.message || '导出失败')
  }
}
