<template>

  <el-card shadow="never">

    <el-form :inline="true" class="filter-form">

      <el-form-item label="考核名称">

        <el-input v-model="query.taskName" clearable placeholder="请输入" style="width:160px" />

      </el-form-item>

      <el-form-item label="考核类型">

        <el-select v-model="query.assessCategory" clearable placeholder="全部" style="width:120px">

          <el-option v-for="(v, k) in subjectTypeMap" :key="k" :label="v" :value="k" />

        </el-select>

      </el-form-item>

      <el-form-item label="填报状态">

        <el-select v-model="query.fillStatus" clearable placeholder="全部" style="width:120px">

          <el-option v-for="(v, k) in resultFillStatusMap" :key="k" :label="v" :value="k" />

        </el-select>

      </el-form-item>

      <el-form-item label="考核阶段">

        <el-select v-model="query.assessPhase" clearable placeholder="全部" style="width:140px">

          <el-option v-for="(v, k) in assessPhaseMap" :key="k" :label="v" :value="k" />

        </el-select>

      </el-form-item>

      <el-form-item label="考核对象">

        <el-select v-model="query.userId" filterable clearable placeholder="全部" style="width:220px">

          <el-option

            v-for="u in targetOptions"

            :key="u.id"

            :label="`${u.realName}（${u.username}）`"

            :value="u.id"

          />

        </el-select>

      </el-form-item>

      <el-form-item label="考核周期">

        <el-select v-model="query.periodType" clearable placeholder="全部" style="width:140px">

          <el-option v-for="(v, k) in periodTypeMap" :key="k" :label="v" :value="k" />

        </el-select>

      </el-form-item>

      <el-form-item>

        <el-button type="primary" @click="loadData">查询</el-button>

        <el-button @click="resetQuery">重置</el-button>

      </el-form-item>

    </el-form>

    <result-table

      v-loading="loading"

      :rows="rows"

      :sort-field="sortField"

      :sort-order="sortOrder"

      @sort-change="handleSortChange"

    />

  </el-card>

</template>



<script setup>

import { ref, reactive, onMounted } from 'vue'

import { assessmentResultApi } from '@/api'

import { subjectTypeMap, assessPhaseMap, resultFillStatusMap, periodTypeMap } from '@/utils/dict'

import ResultTable from './components/ResultTable.vue'



const loading = ref(false)

const rows = ref([])

const targetOptions = ref([])

const sortField = ref('submittedAt')

const sortOrder = ref('descending')



const query = reactive({

  taskName: '',

  assessCategory: '',

  fillStatus: '',

  assessPhase: '',

  userId: null,

  periodType: ''

})



function buildParams() {

  const params = {

    sortField: sortField.value,

    sortOrder: sortOrder.value === 'ascending' ? 'asc' : 'desc'

  }

  if (query.taskName) params.taskName = query.taskName

  if (query.assessCategory) params.assessCategory = query.assessCategory

  if (query.fillStatus) params.fillStatus = query.fillStatus

  if (query.assessPhase) params.assessPhase = query.assessPhase

  if (query.userId) params.userId = query.userId

  if (query.periodType) params.periodType = query.periodType

  return params

}



async function loadOptions() {

  const res = await assessmentResultApi.targetOptions()

  targetOptions.value = res.data || []

}



async function loadData() {

  loading.value = true

  try {

    const res = await assessmentResultApi.list(buildParams())

    rows.value = res.data || []

  } finally {

    loading.value = false

  }

}



function resetQuery() {

  query.taskName = ''

  query.assessCategory = ''

  query.fillStatus = ''

  query.assessPhase = ''

  query.userId = null

  query.periodType = ''

  sortField.value = 'submittedAt'

  sortOrder.value = 'descending'

  loadData()

}



function handleSortChange({ prop, order }) {

  if (!order) {

    sortField.value = 'submittedAt'

    sortOrder.value = 'descending'

  } else {

    sortField.value = prop

    sortOrder.value = order

  }

  loadData()

}



onMounted(async () => {

  await loadOptions()

  await loadData()

})

</script>



<style scoped>

.filter-form { margin-bottom: 12px; }

</style>


