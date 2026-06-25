<template>
  <el-container class="layout">
    <el-aside width="240px" class="aside">
      <div class="logo">
        <el-icon :size="22"><DataAnalysis /></el-icon>
        <span>考核评估系统</span>
      </div>
      <el-menu
        :default-active="activeMenu"
        router
        background-color="#1c71d8"
        text-color="#e8f4ff"
        active-text-color="#ffffff"
      >
        <template v-for="item in navMenus" :key="item.id || item.permCode">
          <el-sub-menu v-if="item.permType === 'DIR'" :index="item.permCode">
            <template #title>
              <el-icon v-if="iconOf(item.permCode)"><component :is="iconOf(item.permCode)" /></el-icon>
              <span>{{ item.permName }}</span>
            </template>
            <el-menu-item
              v-for="child in item.children || []"
              :key="child.id"
              :index="child.path"
            >
              {{ child.permName }}
            </el-menu-item>
          </el-sub-menu>
          <el-menu-item v-else :index="item.path">
            <el-icon v-if="iconOf(item.permCode)"><component :is="iconOf(item.permCode)" /></el-icon>
            <span>{{ item.permName }}</span>
          </el-menu-item>
        </template>
      </el-menu>
    </el-aside>

    <el-container>
      <el-header class="header">
        <span class="page-title">{{ currentTitle }}</span>
        <div class="header-right">
          <UserAccountMenu />
        </div>
      </el-header>

      <div v-if="tabs.length > 1" class="tabs-bar">
        <el-tabs
          v-model="activeTab"
          type="card"
          @tab-click="onTabClick"
          @tab-remove="closeTab"
        >
          <el-tab-pane
            v-for="tab in tabs"
            :key="tab.path"
            :label="tab.title"
            :name="tab.path"
            :closable="tab.closable"
          />
        </el-tabs>
      </div>

      <el-main class="main">
        <router-view v-slot="{ Component, route: r }">
          <keep-alive>
            <component :is="Component" :key="r.fullPath" />
          </keep-alive>
        </router-view>
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import {
  DataAnalysis, Odometer, Setting, Bell, UserFilled,
  EditPen, CircleCheck
} from '@element-plus/icons-vue'
import UserAccountMenu from '@/components/UserAccountMenu.vue'
import { usePageTabs } from '@/composables/usePageTabs'
import { menuApi } from '@/api'

const route = useRoute()
const { tabs, activeTab, closeTab, switchTab } = usePageTabs()
const navMenus = ref([])

const ICON_MAP = {
  dashboard: Odometer,
  notices: Bell,
  'assess-mgmt': Setting,
  fill: EditPen,
  audit: CircleCheck,
  'assess:result': DataAnalysis,
  system: UserFilled
}

function iconOf(code) {
  return ICON_MAP[code] || null
}

async function loadNavMenus() {
  const res = await menuApi.nav()
  navMenus.value = res.data || []
}

const activeMenu = computed(() => {
  if (route.path.startsWith('/notices/')) return '/notices'
  return route.path
})

const currentTitle = computed(() => route.meta.title || '首页')

function onTabClick(pane) {
  switchTab(pane.paneName)
}

onMounted(loadNavMenus)
</script>

<style scoped>
.layout { height: 100vh; }
.aside { background: #1c71d8; }
.logo {
  height: 56px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  color: #fff;
  font-weight: 600;
  font-size: 15px;
  border-bottom: 1px solid rgba(255,255,255,.15);
}
.el-menu { border-right: none; }
.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: #fff;
  border-bottom: 1px solid #eee;
  box-shadow: 0 1px 4px rgba(0,0,0,.04);
  height: 56px;
}
.page-title { font-size: 16px; font-weight: 600; color: #333; }
.header-right { display: flex; align-items: center; gap: 12px; }
.tabs-bar {
  background: #fff;
  padding: 0 12px;
  border-bottom: 1px solid #eee;
}
.tabs-bar :deep(.el-tabs__header) { margin: 0; }
.main { background: #f5f7fa; padding: 16px; overflow: auto; }
</style>
