export const fillRoutes = [
  {
    path: 'fill/pending',
    name: 'FillPending',
    component: () => import('@/views/assess/FillListPage.vue'),
    props: { mode: 'fill', listTab: 'pending' },
    meta: { title: '待填报' }
  },
  {
    path: 'fill/done',
    name: 'FillDone',
    component: () => import('@/views/assess/FillListPage.vue'),
    props: { mode: 'fill', listTab: 'done' },
    meta: { title: '已填报' }
  }
]

export const auditRoutes = [
  {
    path: 'audit/pending',
    name: 'AuditPending',
    component: () => import('@/views/assess/FillListPage.vue'),
    props: { mode: 'audit', listTab: 'pending' },
    meta: { title: '待审核' }
  },
  {
    path: 'audit/done',
    name: 'AuditDone',
    component: () => import('@/views/assess/FillListPage.vue'),
    props: { mode: 'audit', listTab: 'done' },
    meta: { title: '已审核' }
  }
]

export const resultOverviewRoutes = [
  {
    path: 'assessment-results',
    name: 'AssessmentResults',
    component: () => import('@/views/assess/AssessResultOverview.vue'),
    meta: { title: '考核结果' }
  }
]
