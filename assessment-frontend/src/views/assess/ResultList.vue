<template>
  <CrudPage ref="pageRef" title="考核结果" :fetch-api="resultApi.page" :query="query" :query-defaults="queryDefaults">
    <template #filter="{ load, reset }">
      <el-form :inline="true">
        <el-form-item label="评价类型">
          <el-select v-model="query.evalType" clearable style="width:140px">
            <el-option v-for="(v,k) in evalTypeMap" :key="k" :label="v" :value="k" />
          </el-select>
        </el-form-item>
        <el-form-item label="发布状态">
          <el-select v-model="query.publishStatus" clearable style="width:110px">
            <el-option label="已发布" value="PUBLISHED" />
            <el-option label="未发布" value="UNPUBLISHED" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="resultCode" label="结果编码" min-width="160" />
    <el-table-column prop="evalType" label="类型" width="120">
      <template #default="{ row }">{{ labelOf(evalTypeMap, row.evalType) }}</template>
    </el-table-column>
    <el-table-column prop="subjectId" label="主体ID" width="90" />
    <el-table-column prop="totalScore" label="综合得分" width="100" />
    <el-table-column prop="rankNo" label="排名" width="70" />
    <el-table-column prop="publishStatus" label="发布" width="90">
      <template #default="{ row }">
        <el-tag :type="row.publishStatus === 'PUBLISHED' ? 'success' : 'info'">
          {{ labelOf(publishStatusMap, row.publishStatus) }}
        </el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="publishedAt" label="发布时间" width="170" />
  </CrudPage>
</template>

<script setup>
import { ref, reactive } from 'vue'
import CrudPage from '@/components/CrudPage.vue'
import { resultApi } from '@/api'
import { evalTypeMap, publishStatusMap, labelOf } from '@/utils/dict'

const pageRef = ref()
const queryDefaults = { evalType: '', publishStatus: '' }
const query = reactive({ ...queryDefaults })
</script>
