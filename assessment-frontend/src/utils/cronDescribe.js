const WEEKDAY_NAMES = ['', '周日', '周一', '周二', '周三', '周四', '周五', '周六']

function parseField(field, min, max) {
  if (!field || field === '*' || field === '?') return null
  if (field.includes('/')) {
    const [start, step] = field.split('/')
    const from = start === '*' ? min : Number(start)
    return { type: 'step', from, step: Number(step) }
  }
  if (field.includes('-')) {
    const [a, b] = field.split('-').map(Number)
    return { type: 'range', from: a, to: b }
  }
  if (field.includes(',')) {
    return { type: 'list', values: field.split(',').map(Number) }
  }
  const n = Number(field)
  if (!Number.isNaN(n)) return { type: 'value', value: n }
  return null
}

/** 将 Quartz 6 位 Cron 表达式翻译为中文说明 */
export function describeCron(expression) {
  if (!expression || !String(expression).trim()) return ''
  const parts = String(expression).trim().split(/\s+/)
  if (parts.length < 5) return expression

  let second, minute, hour, day, month, weekday
  if (parts.length === 5) {
    ;[minute, hour, day, month, weekday] = parts
    second = '0'
  } else if (parts.length === 6) {
    ;[second, minute, hour, day, month, weekday] = parts
  } else {
    return expression
  }

  const h = parseField(hour, 0, 23)
  const m = parseField(minute, 0, 59)
  const s = parseField(second, 0, 59)
  const d = parseField(day, 1, 31)
  const mo = parseField(month, 1, 12)
  const w = parseField(weekday, 0, 7)

  const timeParts = []
  if (h?.type === 'value') timeParts.push(`${h.value}点`)
  else if (h?.type === 'step') timeParts.push(`每${h.step}小时`)
  else timeParts.push('每小时')

  if (m?.type === 'value') timeParts.push(`${m.value}分`)
  else if (m?.type === 'step') timeParts.push(`每${m.step}分钟`)
  else if (h?.type === 'value') timeParts.push('0分')

  if (s?.type === 'value' && s.value === 0 && m?.type === 'value') {
    // 整点/整分表达更自然
  } else if (s?.type === 'value') {
    timeParts.push(`${s.value}秒`)
  }

  let timeDesc = timeParts.join('')
  if (h?.type === 'value' && m?.type === 'value' && (!s || s.type === 'value' && s.value === 0)) {
    timeDesc = `凌晨${h.value}点${m.value === 0 ? '' : m.value + '分'}`.replace('凌晨0点', '凌晨12点')
    if (h.value >= 6 && h.value < 12) timeDesc = `上午${h.value}点${m.value === 0 ? '' : m.value + '分'}`
    if (h.value === 12) timeDesc = `中午12点${m.value === 0 ? '' : m.value + '分'}`
    if (h.value > 12 && h.value < 18) timeDesc = `下午${h.value - 12}点${m.value === 0 ? '' : m.value + '分'}`
    if (h.value >= 18) timeDesc = `晚上${h.value - 12}点${m.value === 0 ? '' : m.value + '分'}`
  }

  if (d?.type === 'value' && (!mo || mo === null) && (!w || w === null)) {
    return `每月的第${d.value}天的${timeDesc}执行`
  }
  if (d?.type === 'value' && mo?.type === 'value') {
    return `每年${mo.value}月${d.value}日的${timeDesc}执行`
  }
  if (w?.type === 'value') {
    const wd = w.value === 7 ? 0 : w.value
    return `每${WEEKDAY_NAMES[wd] || w.value}的${timeDesc}执行`
  }
  if (d?.type === 'step') {
    return `每${d.step}天的${timeDesc}执行`
  }
  if (minute === '*' && hour === '*' && day === '*' && month === '*') {
    return '每秒执行'
  }
  if (hour === '*' && day === '*' && month === '*') {
    return `每分钟的${timeDesc}执行`.replace('每小时0分', '每分钟')
  }
  if (day === '*' && month === '*') {
    return `每天的${timeDesc}执行`
  }
  if (month === '*' && d?.type === 'value') {
    return `每月${d.value}日的${timeDesc}执行`
  }

  return `${expression}（${timeDesc}）`
}

/** 默认 6 位 Cron：每秒 */
export const DEFAULT_CRON = '* * * * * ?'
