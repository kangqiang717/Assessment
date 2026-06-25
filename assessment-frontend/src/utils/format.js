/** 统一时间展示：2026-05-28 10:02:33 */
export function formatDateTime(value) {
  if (value == null || value === '') return '-'
  if (typeof value === 'string') {
    return value.replace('T', ' ').substring(0, 19)
  }
  const d = value instanceof Date ? value : new Date(value)
  if (Number.isNaN(d.getTime())) return String(value)
  const pad = n => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`
}
