<template>
  <CrudPage ref="pageRef" title="考核主体" :fetch-api="subjectApi.page" :query="query" :query-defaults="queryDefaults">
    <template #filter="{ load, reset }">
      <el-form :inline="true" :model="query">
        <el-form-item label="类型">
          <el-select v-model="query.subjectType" clearable placeholder="全部" style="width:120px">
            <el-option label="区域" value="REGION" />
            <el-option label="部门" value="DEPT" />
            <el-option label="岗位" value="POST" />
          </el-select>
        </el-form-item>
        <el-form-item label="关键词">
          <el-input v-model="query.keyword" clearable placeholder="名称/编码" style="width:160px" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="subjectCode" label="编码" width="140" />
    <el-table-column prop="subjectName" label="名称" min-width="160" />
    <el-table-column prop="subjectType" label="类型" width="90">
      <template #default="{ row }">{{ labelOf(subjectTypeMap, row.subjectType) }}</template>
    </el-table-column>
    <el-table-column prop="levelType" label="层级" width="100" />
    <el-table-column prop="status" label="状态" width="80">
      <template #default="{ row }">
        <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ row.status === 1 ? '启用' : '停用' }}</el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="sortOrder" label="排序" width="70" />
  </CrudPage>
</template>

<script setup>
import { ref, reactive } from 'vue'
import CrudPage from '@/components/CrudPage.vue'
import { subjectApi } from '@/api'
import { subjectTypeMap, labelOf } from '@/utils/dict'

const pageRef = ref()
const queryDefaults = { subjectType: '', keyword: '' }
const query = reactive({ ...queryDefaults })
</script>
