import { ref, watch } from 'vue'
import router from '@/router'

const tabs = ref([
  { path: '/dashboard', title: '首页', closable: false }
])
const activeTab = ref('/dashboard')

function normalizePath(path) {
  if (!path) return '/dashboard'
  // 去掉 query/hash，避免同一页产生多余标签
  const bare = String(path).split('?')[0].split('#')[0]
  return bare.startsWith('/') ? bare : `/${bare}`
}

function findTab(path) {
  const p = normalizePath(path)
  return tabs.value.find(t => t.path === p)
}

function openTab(routeLike) {
  const path = normalizePath(routeLike.path || routeLike.fullPath)
  // 布局根路径或无页面标题时不创建「页面」标签
  if (path === '/' || path === '') {
    activeTab.value = '/dashboard'
    return
  }
  const title = routeLike.meta?.title || routeLike.title
  if (!title) {
    return
  }
  const existing = findTab(path)
  if (!existing) {
    tabs.value.push({ path, title, closable: path !== '/dashboard' })
  } else {
    existing.title = title
  }
  activeTab.value = path
}

function closeTab(path) {
  const p = normalizePath(path)
  const idx = tabs.value.findIndex(t => t.path === p)
  if (idx < 0 || !tabs.value[idx].closable) return
  tabs.value.splice(idx, 1)
  if (activeTab.value === p) {
    const next = tabs.value[idx] || tabs.value[idx - 1] || tabs.value[0]
    activeTab.value = next.path
    router.push(next.path)
  }
}

function switchTab(path) {
  const p = normalizePath(path)
  activeTab.value = p
  if (router.currentRoute.value.path !== p) {
    router.push(p)
  }
}

watch(
  () => router.currentRoute.value,
  route => {
    if (route.meta?.public || route.path === '/login') return
    openTab(route)
  },
  { immediate: true }
)

export function usePageTabs() {
  return { tabs, activeTab, openTab, closeTab, switchTab }
}
