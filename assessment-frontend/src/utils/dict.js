export const subjectTypeMap = {
  REGION: '区域',
  DEPT: '部门',
  POST: '岗位'
}

export const evalTypeMap = {
  REGION: '业务系统评价',
  DEPT_SINGLE: '部门单一指标评价',
  DEPT_COMPOSITE: '部门综合指标评价',
  POST: '岗位评价'
}

export const periodTypeMap = {
  WEEK: '周评价',
  MONTH: '月度评价',
  QUARTER: '季度评价',
  HALF_YEAR: '半年评价',
  YEAR: '年度评价',
  DAY: '天评价',
  HOUR: '小时评价',
  HALF_MONTH: '半月评价',
  ONE_TIME: '一次性评价',
  CUSTOM: '自定义'
}

export const fillStatusMap = {
  DRAFT: '草稿',
  SUBMITTED: '已提交',
  APPROVED: '已通过',
  REJECTED: '已退回'
}

/** 考核结果页填报状态（含未填报） */
export const resultFillStatusMap = {
  NOT_FILLED: '未填报',
  ...fillStatusMap
}

export const taskStatusMap = {
  PENDING: '待处理',
  IN_PROGRESS: '进行中',
  COMPLETED: '已完成',
  CANCELLED: '已取消',
  PAUSED: '已暂停'
}

/** 考核任务阶段（周期实例） */
export const assessPhaseMap = {
  NOT_DISPATCHED: '未下发',
  NOT_STARTED: '已下发，未开始',
  IN_PROGRESS: '考核中',
  AUDITING: '审核中',
  FINISHED: '考核结束',
  PAUSED: '考核暂停'
}

export const publishStatusMap = {
  DRAFT: '草稿',
  PUBLISHED: '已发布',
  OFFLINE: '已下架',
  UNPUBLISHED: '未发布'
}

export const noticeTypeMap = {
  TODO: '待办提醒',
  RESULT: '结果通知',
  REMIND: '系统提醒',
  CUSTOM: '自定义'
}

export const sendStatusMap = {
  DRAFT: '草稿',
  SENT: '已发布'
}

export const periodStatusMap = {
  PENDING: '待开启',
  ACTIVE: '运行中',
  PAUSED: '暂停',
  CLOSED: '结束',
  DRAFT: '草稿'
}

export const targetTypeMap = {
  ALL: '全部用户',
  USER: '指定用户'
}

export const orgTypeMap = {
  GOV: '政府机关',
  DEPT: '部门',
  ENTERPRISE: '企事业单位',
  OTHER: '其他'
}

export const enableStatusMap = {
  1: '启用',
  0: '停用'
}

/** 考核对象状态 */
export const targetStatusMap = {
  1: '正常',
  0: '停用'
}

/** 二级指标填报模板 */
export const reportTemplateMap = {
  PERCENT_SCORE: '根据百分比打分',
  DATA_COUNT: '根据数据量打分',
  MANUAL: '人工打分'
}

/** 数据来源（二级指标） */
export const dataSourceMap = {
  SYSTEM: '系统',
  MANUAL: '人工'
}

/** 菜单类型 */
export const permTypeMap = {
  DIR: '目录',
  MENU: '菜单',
  BUTTON: '按钮',
  API: '接口'
}

/** 菜单可见性（status） */
export const menuVisibleMap = {
  1: '显示',
  0: '隐藏'
}

export const menuStatusMap = {
  1: '显示',
  0: '隐藏'
}

export function labelOf(map, key) {
  return map[key] || key || '-'
}
