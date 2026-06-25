<template>
  <CrudPage ref="pageRef" title="考核填报" :fetch-api="fillApi.page" :query="query" :query-defaults="queryDefaults">
    <template #filter="{ load, reset }">
      <el-form :inline="true">
        <el-form-item label="状态">
          <el-select v-model="query.fillStatus" clearable style="width:110px">
            <el-option v-for="(v,k) in fillStatusMap" :key="k" :label="v" :value="k" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="fillCode" label="填报单号" min-width="160" />
    <el-table-column prop="evalType" label="类型" width="120">
      <template #default="{ row }">{{ labelOf(evalTypeMap, row.evalType) }}</template>
    </el-table-column>
    <el-table-column prop="subjectId" label="主体ID" width="90" />
    <el-table-column prop="fillStatus" label="状态" width="100">
      <template #default="{ row }">
        <el-tag :type="statusType(row.fillStatus)">{{ labelOf(fillStatusMap, row.fillStatus) }}</el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="totalScore" label="得分" width="80" />
    <el-table-column prop="rankNo" label="排名" width="70" />
    <el-table-column prop="submittedAt" label="提交时间" width="170" />
    <el-table-column label="操作" width="100" fixed="right">
      <template #default="{ row }">
        <el-button
          v-if="row.fillStatus === 'DRAFT' || row.fillStatus === 'REJECTED'"
          type="primary"
          link
          @click="handleSubmit(row)"
        >提交</el-button>
      </template>
    </el-table-column>
  </CrudPage>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import CrudPage from '@/components/CrudPage.vue'
import { fillApi } from '@/api'
import { evalTypeMap, fillStatusMap, labelOf } from '@/utils/dict'

const pageRef = ref()
const queryDefaults = { fillStatus: '' }
const query = reactive({ ...queryDefaults })

function statusType(s) {
  return { DRAFT: 'info', SUBMITTED: 'warning', APPROVED: 'success', REJECTED: 'danger' }[s] || ''
}

async function handleSubmit(row) {
  await ElMessageBox.confirm('确认提交该填报？', '提示')
  await fillApi.submit(row.id)
  ElMessage.success('提交成功')
  pageRef.value?.load()
}
</script>
