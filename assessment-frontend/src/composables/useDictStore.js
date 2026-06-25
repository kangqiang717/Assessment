import * as staticDict from '@/utils/dict'
import { dictApi } from '@/api'

const TYPE_TO_MAP = {
  notice_type: 'noticeTypeMap',
  org_type: 'orgTypeMap',
  period_type: 'periodTypeMap',
  assess_category: 'subjectTypeMap',
  data_source: 'dataSourceMap',
  send_status: 'sendStatusMap',
  target_type: 'targetTypeMap',
  perm_type: 'permTypeMap'
}

let loaded = false

export async function loadDictFromServer(force = false) {
  if (loaded && !force) return
  try {
    const res = await dictApi.all()
    const data = res.data || {}
    Object.entries(data).forEach(([type, map]) => {
      const key = TYPE_TO_MAP[type]
      if (key && staticDict[key]) {
        Object.keys(staticDict[key]).forEach(k => delete staticDict[key][k])
        Object.assign(staticDict[key], map)
      }
    })
    loaded = true
  } catch {
    // 使用本地 dict.js 默认值
  }
}

export function getDictMap(typeKey) {
  return staticDict[typeKey] || {}
}

export { labelOf } from '@/utils/dict'
