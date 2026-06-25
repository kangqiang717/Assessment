<template>
  <div v-loading="loading" class="home-page">
    <el-card shadow="never" class="welcome-card">
      <div class="welcome-row">
        <div>
          <h2 class="welcome-title">{{ greeting }}，{{ stats?.welcomeName || '用户' }}</h2>
          <p class="welcome-sub">{{ roleLabel }} · 考核评估系统</p>
        </div>
      </div>
    </el-card>

    <!-- 平台管理员 -->
    <template v-if="stats?.roleType === 'PLATFORM'">
      <el-row :gutter="16" class="stat-row">
        <el-col :span="6">
          <el-card shadow="hover" class="metric-card" @click="$router.push('/tasks')">
            <div class="metric-value">{{ stats.taskTotal ?? 0 }}</div>
            <div class="metric-label">考核任务总数</div>
          </el-card>
        </el-col>
        <el-col :span="6">
          <el-card shadow="hover" class="metric-card clickable-warn" @click="$router.push('/audit/pending')">
            <div class="metric-value warn">{{ stats.pendingAuditCount ?? 0 }}</div>
            <div class="metric-label">待审核 <el-icon><ArrowRight /></el-icon></div>
          </el-card>
        </el-col>
        <el-col :span="6">
          <el-card shadow="hover" class="metric-card">
            <div class="metric-value success">{{ stats.approvedFillCount ?? 0 }}</div>
            <div class="metric-label">审核通过</div>
          </el-card>
        </el-col>
        <el-col :span="6">
          <el-card shadow="hover" class="metric-card" @click="$router.push('/notices')">
            <div class="metric-value">{{ stats.noticeCount ?? 0 }}</div>
            <div class="metric-label">通知公告</div>
          </el-card>
        </el-col>
      </el-row>

      <el-row :gutter="16">
        <el-col :span="12">
          <el-card shadow="never" class="panel-card">
            <template #header><span>考核任务进展</span></template>
            <div v-for="item in phaseItems" :key="item.key" class="phase-row">
              <span class="phase-name">{{ item.label }}</span>
              <el-progress
                :percentage="phasePercent(item.count)"
                :stroke-width="14"
                :color="item.color"
                :format="() => String(item.count)"
              />
            </div>
          </el-card>
        </el-col>
        <el-col :span="12">
          <el-card shadow="never" class="panel-card">
            <template #header><span>统计分析</span></template>
            <el-row :gutter="12" class="analysis-grid">
              <el-col :span="12">
                <div class="analysis-item">
                  <div class="analysis-num">{{ stats.submittedFillCount ?? 0 }}</div>
                  <div class="analysis-text">已提交填报</div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="analysis-item">
                  <div class="analysis-num success">{{ stats.approvedFillCount ?? 0 }}</div>
                  <div class="analysis-text">审核通过</div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="analysis-item">
                  <div class="analysis-num warn">{{ stats.pendingAuditCount ?? 0 }}</div>
                  <div class="analysis-text">待审核</div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="analysis-item">
                  <div class="analysis-num">{{ inProgressCount }}</div>
                  <div class="analysis-text">进行中任务</div>
                </div>
              </el-col>
            </el-row>
          </el-card>
        </el-col>
      </el-row>

      <el-card shadow="never" class="panel-card">
        <template #header>
          <div class="panel-head">
            <span>近期考核任务</span>
            <el-button type="primary" link @click="$router.push('/tasks')">查看全部</el-button>
          </div>
        </template>
        <ListTable :data="stats.recentTasks || []" border stripe size="small">
          <el-table-column prop="taskCode" label="考核代码" width="216" />
          <el-table-column prop="taskName" label="考核名称" min-width="160" show-overflow-tooltip />
          <el-table-column prop="assessPhaseName" label="阶段" width="100" />
          <el-table-column label="起止时间" width="220">
            <template #default="{ row }">{{ row.startDate }} ~ {{ row.endDate }}</template>
          </el-table-column>
        </ListTable>
      </el-card>
    </template>

    <!-- 部门管理员 -->
    <template v-else-if="stats?.roleType === 'DEPT'">
      <el-row :gutter="16" class="stat-row">
        <el-col :span="6">
          <el-card shadow="hover" class="metric-card clickable-warn" @click="$router.push('/fill/pending')">
            <div class="metric-value warn">{{ stats?.pendingFillTotal ?? 0 }}</div>
            <div class="metric-label">待办任务 <el-icon><ArrowRight /></el-icon></div>
          </el-card>
        </el-col>
        <el-col :span="6">
          <el-card shadow="hover" class="metric-card" @click="$router.push('/fill/pending')">
            <div class="metric-value">{{ stats?.draftFillCount ?? 0 }}</div>
            <div class="metric-label">未填报</div>
          </el-card>
        </el-col>
        <el-col :span="6">
          <el-card shadow="hover" class="metric-card" @click="$router.push('/fill/pending')">
            <div class="metric-value danger">{{ stats?.overdueFillCount ?? 0 }}</div>
            <div class="metric-label">超时未填报</div>
          </el-card>
        </el-col>
        <el-col :span="6">
          <el-card shadow="hover" class="metric-card" @click="$router.push('/fill/pending')">
            <div class="metric-value">{{ stats?.rejectedFillCount ?? 0 }}</div>
            <div class="metric-label">驳回待填报</div>
          </el-card>
        </el-col>
      </el-row>

      <el-row :gutter="16">
        <el-col :span="12">
          <el-card shadow="never" class="panel-card">
            <template #header><span>待办构成</span></template>
            <div v-for="item in deptBreakdown" :key="item.label" class="phase-row">
              <span class="phase-name">{{ item.label }}</span>
              <el-progress
                :percentage="deptPercent(item.count)"
                :stroke-width="14"
                :color="item.color"
                :format="() => String(item.count)"
              />
            </div>
          </el-card>
        </el-col>
        <el-col :span="12">
          <el-card shadow="never" class="panel-card">
            <template #header><span>填报统计</span></template>
            <el-row :gutter="12" class="analysis-grid">
              <el-col :span="12">
                <div class="analysis-item">
                  <div class="analysis-num warn">{{ stats?.pendingFillTotal ?? 0 }}</div>
                  <div class="analysis-text">待填报合计</div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="analysis-item">
                  <div class="analysis-num">{{ stats?.deptSubmittedCount ?? 0 }}</div>
                  <div class="analysis-text">已提交待审</div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="analysis-item">
                  <div class="analysis-num success">{{ stats?.deptApprovedCount ?? 0 }}</div>
                  <div class="analysis-text">审核通过</div>
                </div>
              </el-col>
              <el-col :span="12">
                <div class="analysis-item">
                  <div class="analysis-num danger">{{ stats?.overdueFillCount ?? 0 }}</div>
                  <div class="analysis-text">超时未填报</div>
                </div>
              </el-col>
            </el-row>
          </el-card>
        </el-col>
      </el-row>

      <el-card shadow="never" class="panel-card">
        <template #header>
          <div class="panel-head">
            <span>待办填报列表</span>
            <el-button type="primary" link @click="$router.push('/fill/pending')">去填报</el-button>
          </div>
        </template>
        <ListTable :data="stats?.recentPendingFills || []" border stripe size="small">
          <el-table-column prop="fillCode" label="填报单号" width="150" />
          <el-table-column prop="taskName" label="考核任务" min-width="160" show-overflow-tooltip />
          <el-table-column prop="fillStatusName" label="状态" width="120">
            <template #default="{ row }">
              <el-tag :type="statusTag(row.fillStatusName)" size="small">{{ row.fillStatusName }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="updatedAt" label="更新时间" width="170" />
        </ListTable>
        <el-empty v-if="!(stats?.recentPendingFills || []).length" description="暂无待办填报" />
      </el-card>
    </template>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ArrowRight } from '@element-plus/icons-vue'
import ListTable from '@/components/ListTable.vue'
import { dashboardApi } from '@/api'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()
const stats = ref(null)
const loading = ref(false)

const greeting = computed(() => {
  const h = new Date().getHours()
  if (h < 12) return '上午好'
  if (h < 18) return '下午好'
  return '晚上好'
})

const roleLabel = computed(() => {
  const roles = userStore.userInfo?.roles || []
  if (roles.includes('PLATFORM_ADMIN') || roles.includes('SYSTEM_ADMIN')) {
    return '平台管理员'
  }
  if (roles.includes('DEPT_ADMIN')) {
    return '部门管理员'
  }
  return '用户'
})

const phaseItems = computed(() => {
  const m = stats.value?.taskPhaseStats || {}
  return [
    { key: 'NOT_STARTED', label: '未开始', count: m.NOT_STARTED || 0, color: '#e6a23c' },
    { key: 'IN_PROGRESS', label: '考核中', count: m.IN_PROGRESS || 0, color: '#409eff' },
    { key: 'FINISHED', label: '已结束', count: m.FINISHED || 0, color: '#909399' }
  ]
})

const inProgressCount = computed(() => stats.value?.taskPhaseStats?.IN_PROGRESS || 0)

const deptBreakdown = computed(() => [
  { label: '未填报', count: stats.value?.draftFillCount || 0, color: '#409eff' },
  { label: '超时未填报', count: stats.value?.overdueFillCount || 0, color: '#f56c6c' },
  { label: '驳回待填报', count: stats.value?.rejectedFillCount || 0, color: '#e6a23c' }
])

function phasePercent(count) {
  const total = stats.value?.taskTotal || 0
  if (!total) return 0
  return Math.round((count / total) * 100)
}

function deptPercent(count) {
  const total = stats.value?.pendingFillTotal || 0
  if (!total) return 0
  return Math.round((count / total) * 100)
}

function statusTag(name) {
  if (name?.includes('超时')) return 'danger'
  if (name?.includes('驳回')) return 'warning'
  return 'info'
}

async function loadStats() {
  loading.value = true
  try {
    const res = await dashboardApi.stats()
    stats.value = res.data
  } finally {
    loading.value = false
  }
}

onMounted(loadStats)
</script>

<style scoped>
.home-page { display: flex; flex-direction: column; gap: 16px; }
.welcome-card { background: linear-gradient(135deg, #1c71d8 0%, #3584e4 100%); color: #fff; }
.welcome-card :deep(.el-card__body) { padding: 20px 24px; }
.welcome-row { display: flex; justify-content: space-between; align-items: center; gap: 16px; flex-wrap: wrap; }
.welcome-title { margin: 0; font-size: 22px; font-weight: 600; }
.welcome-sub { margin: 6px 0 0; opacity: 0.9; font-size: 14px; }
.role-switch { display: flex; align-items: center; gap: 8px; font-size: 13px; }
.stat-row { margin-bottom: 0; }
.metric-card { cursor: pointer; text-align: center; transition: transform 0.15s; }
.metric-card:hover { transform: translateY(-2px); }
.metric-card :deep(.el-card__body) { padding: 20px 16px; }
.metric-value { font-size: 32px; font-weight: 700; color: #1c71d8; line-height: 1.2; }
.metric-value.warn { color: #e6a23c; }
.metric-value.success { color: #67c23a; }
.metric-value.danger { color: #f56c6c; }
.metric-label { margin-top: 8px; font-size: 14px; color: #606266; display: flex; align-items: center; justify-content: center; gap: 4px; }
.clickable-warn { border-color: #faecd8; }
.panel-card { margin-bottom: 0; }
.panel-head { display: flex; justify-content: space-between; align-items: center; }
.phase-row { display: flex; align-items: center; gap: 12px; margin-bottom: 14px; }
.phase-row:last-child { margin-bottom: 0; }
.phase-name { width: 72px; flex-shrink: 0; color: #606266; font-size: 13px; }
.phase-row :deep(.el-progress) { flex: 1; }
.analysis-grid { margin-top: 4px; }
.analysis-item {
  background: #f5f7fa;
  border-radius: 8px;
  padding: 16px;
  text-align: center;
  margin-bottom: 12px;
}
.analysis-num { font-size: 24px; font-weight: 700; color: #303133; }
.analysis-num.success { color: #67c23a; }
.analysis-num.warn { color: #e6a23c; }
</style>
