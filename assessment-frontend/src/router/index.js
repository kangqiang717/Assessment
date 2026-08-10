import { createRouter, createWebHashHistory } from 'vue-router'
import { fillRoutes, auditRoutes, resultOverviewRoutes } from './assessRoutes'
import { useUserStore } from '@/stores/user'

const routes = [
  {
    path: '/admin-login',
    name: 'AdminLogin',
    component: () => import('@/views/Login.vue'),
    meta: { title: '管理员登录', public: true }
  },
  {
    path: '/',
    component: () => import('@/layout/MainLayout.vue'),
    redirect: '/dashboard',
    children: [
      { path: 'dashboard', name: 'Dashboard', component: () => import('@/views/Dashboard.vue'), meta: { title: '首页' } },
      { path: 'indicators', name: 'Indicators', component: () => import('@/views/admin/IndicatorManage.vue'), meta: { title: '评价指标' } },
      { path: 'periods', name: 'Periods', component: () => import('@/views/admin/PeriodList.vue'), meta: { title: '评价周期' } },
      { path: 'tasks', name: 'Tasks', component: () => import('@/views/assess/TaskList.vue'), meta: { title: '考核任务' } },
      ...fillRoutes,
      ...auditRoutes,
      ...resultOverviewRoutes,
      { path: 'fills', redirect: '/fill/pending' },
      { path: 'notices', name: 'Notices', component: () => import('@/views/publish/NoticeBoard.vue'), meta: { title: '通知公告' } },
      { path: 'notices/:id', name: 'NoticeDetail', component: () => import('@/views/publish/NoticeDetail.vue'), meta: { title: '通知详情' } },
      { path: 'system/org', name: 'SystemOrg', component: () => import('@/views/system/OrgManage.vue'), meta: { title: '组织机构' } },
      { path: 'system/users', name: 'SystemUsers', component: () => import('@/views/system/UserList.vue'), meta: { title: '用户管理' } },
      { path: 'system/roles', name: 'SystemRoles', component: () => import('@/views/system/RoleList.vue'), meta: { title: '角色管理' } },
      { path: 'system/menus', name: 'SystemMenus', component: () => import('@/views/system/MenuManage.vue'), meta: { title: '菜单管理' } },
      { path: 'system/dicts', name: 'SystemDicts', component: () => import('@/views/system/DictManage.vue'), meta: { title: '字典管理' } },
      { path: 'system/scheduled-tasks', name: 'SystemScheduledTasks', component: () => import('@/views/system/ScheduledTaskManage.vue'), meta: { title: '任务管理' } },
      { path: 'system/datasources', name: 'SystemDatasources', component: () => import('@/views/system/DataSourceList.vue'), meta: { title: '数据源' } },
      { path: 'system/notices', name: 'SystemNotices', component: () => import('@/views/system/NoticeManage.vue'), meta: { title: '通知公告管理' } }
    ]
  }
]

const router = createRouter({
  history: createWebHashHistory('/sxev/'),
  routes
})

router.beforeEach((to, from, next) => {
  const userStore = useUserStore()
  if (to.meta.public) {
    if (to.path === '/admin-login' && userStore.isLoggedIn) {
      next('/dashboard')
    } else {
      next()
    }
    return
  }
  if (!userStore.isLoggedIn) {
    // 未登录统一进登录页：可选手动点「统一身份认证」或账号密码登录
    next({ path: '/admin-login', query: { redirect: to.fullPath } })
  } else {
    next()
  }
})

export default router
