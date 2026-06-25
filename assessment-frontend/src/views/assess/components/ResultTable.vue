<template>

  <el-table

    :data="rows"

    border

    stripe

    empty-text="暂无考核结果"

    @sort-change="onSortChange"

  >

    <el-table-column prop="taskCode" label="任务编码" width="324" show-overflow-tooltip />

    <el-table-column prop="taskName" label="考核名称" min-width="160" show-overflow-tooltip />

    <el-table-column prop="periodTypeName" label="考核周期" width="120" />

    <el-table-column label="考核对象" min-width="140">

      <template #default="{ row }">

        {{ row.targetUserName ? `${row.targetUserName}（${row.loginName}）` : '-' }}

      </template>

    </el-table-column>

    <el-table-column label="起止时间" width="210">

      <template #default="{ row }">{{ formatDateRange(row.startDate, row.endDate) }}</template>

    </el-table-column>

    <el-table-column label="得分" width="80" align="center">

      <template #default="{ row }">{{ row.totalScore ?? '-' }}</template>

    </el-table-column>

    <el-table-column prop="assessPhaseName" label="考核阶段" width="120" />

    <el-table-column label="填报状态" width="100" align="center">

      <template #default="{ row }">

        <el-tag :type="fillTagType(row.fillStatus)" size="small">{{ row.fillStatusName }}</el-tag>

      </template>

    </el-table-column>

    <el-table-column

      prop="overdueDays"

      label="超时天数"

      width="110"

      align="center"

      sortable="custom"

      :sort-orders="['ascending', 'descending']"

    >

      <template #default="{ row }">

        <span v-if="row.overdueDays > 0" class="overdue">{{ row.overdueDays }} 天</span>

        <span v-else>-</span>

      </template>

    </el-table-column>

    <el-table-column

      prop="submittedAt"

      label="提交时间"

      width="170"

      sortable="custom"

      :sort-orders="['ascending', 'descending']"

    />

  </el-table>

</template>



<script setup>

defineProps({

  rows: { type: Array, default: () => [] },

  sortField: { type: String, default: 'submittedAt' },

  sortOrder: { type: String, default: 'descending' }

})



const emit = defineEmits(['sort-change'])



function onSortChange(payload) {

  emit('sort-change', payload)

}



function fillTagType(status) {

  if (status === 'APPROVED' || status === 'SUBMITTED') return 'success'

  if (status === 'REJECTED') return 'danger'

  if (status === 'DRAFT') return 'warning'

  return 'info'

}



function formatDateRange(start, end) {

  if (!start && !end) return '-'

  return `${start || '-'} —— ${end || '-'}`

}

</script>



<style scoped>

.overdue { color: #f56c6c; font-weight: 600; }

</style>


