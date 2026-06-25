<template>
  <div class="page-wrap">
    <div class="page-header">
      <h2>任务管理</h2>
      <el-button @click="load">刷新</el-button>
    </div>
    <el-table v-loading="loading" :data="list" border stripe>
      <el-table-column prop="taskName" label="任务名称" min-width="160" />
      <el-table-column prop="taskCode" label="任务编码" width="324" />
      <el-table-column prop="taskDesc" label="说明" min-width="220" show-overflow-tooltip />
      <el-table-column label="执行时间" width="150" align="center">
        <template #default="{ row }">
          <el-time-select
            v-model="row.executeTime"
            start="00:00"
            step="00:30"
            end="23:30"
            placeholder="选择时间"
            style="width: 110px"
            @change="val => handleTimeChange(row, val)"
          />
        </template>
      </el-table-column>
      <el-table-column label="状态" width="100" align="center">
        <template #default="{ row }">
          <el-switch
            :model-value="row.status === 1"
            active-text="启用"
            inactive-text="停止"
            inline-prompt
            @change="val => handleStatusChange(row, val)"
          />
        </template>
      </el-table-column>
      <el-table-column prop="lastRunAt" label="上次执行" width="170" />
      <el-table-column label="执行结果" width="100" align="center">
        <template #default="{ row }">
          <el-tag v-if="row.lastRunStatus === 'SUCCESS'" type="success" size="small">成功</el-tag>
          <el-tag v-else-if="row.lastRunStatus === 'FAILED'" type="danger" size="small">失败</el-tag>
          <span v-else>-</span>
        </template>
      </el-table-column>
      <el-table-column prop="lastRunMessage" label="结果说明" min-width="200" show-overflow-tooltip />
      <el-table-column prop="lastDurationMs" label="耗时(ms)" width="100" align="center">
        <template #default="{ row }">
          {{ row.lastDurationMs ?? '-' }}
        </template>
      </el-table-column>
      <el-table-column label="操作" width="120" fixed="right" align="center">
        <template #default="{ row }">
          <el-button type="primary" link :loading="runningId === row.id" @click="handleRun(row)">立即执行</el-button>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { scheduledTaskApi } from '@/api'

const loading = ref(false)
const list = ref([])
const runningId = ref(null)

async function load() {
  loading.value = true
  try {
    const res = await scheduledTaskApi.list()
    list.value = res.data || []
  } finally {
    loading.value = false
  }
}

async function handleTimeChange(row, val) {
  if (!val) return
  try {
    await scheduledTaskApi.update(row.id, { executeTime: val })
    ElMessage.success('执行时间已更新')
    await load()
  } catch (e) {
    await load()
  }
}

async function handleStatusChange(row, enabled) {
  try {
    if (enabled) {
      await scheduledTaskApi.enable(row.id)
      ElMessage.success('任务已启用')
    } else {
      await scheduledTaskApi.disable(row.id)
      ElMessage.success('任务已停止')
    }
    await load()
  } catch (e) {
    await load()
  }
}

async function handleRun(row) {
  runningId.value = row.id
  try {
    await scheduledTaskApi.run(row.id)
    ElMessage.success('任务执行完成')
    await load()
  } finally {
    runningId.value = null
  }
}

onMounted(load)
</script>

<style scoped>
.page-wrap {
  padding: 16px;
}
.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}
.page-header h2 {
  margin: 0;
  font-size: 18px;
  font-weight: 600;
}
</style>
