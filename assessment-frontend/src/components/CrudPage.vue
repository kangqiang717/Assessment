<template>

  <el-card shadow="never">

    <template #header>

      <div class="card-header">

        <span class="card-title">{{ title }}</span>

        <div v-if="$slots.toolbar" class="toolbar-right">

          <slot name="toolbar" />

        </div>

      </div>

    </template>

    <slot name="filter" :load="load" :reset="resetQuery" />

    <ListTable v-loading="loading" :data="tableData" stripe border style="margin-top:12px">

      <slot />

    </ListTable>

    <el-pagination

      v-if="showPage"

      class="pager"

      background

      layout="total, prev, pager, next, sizes"

      :total="total"

      v-model:current-page="page"

      v-model:page-size="size"

      :page-sizes="[10, 20, 50]"

      @current-change="load"

      @size-change="load"

    />

  </el-card>

</template>



<script setup>

import { ref, onMounted, watch } from 'vue'

import { formatDateTime } from '@/utils/format'

import ListTable from '@/components/ListTable.vue'



function formatRowDates(row) {

  const r = { ...row }

  Object.keys(r).forEach(k => {

    if (r[k] != null && /(At|Time|Date)$/.test(k) && typeof r[k] === 'string') {

      r[k] = formatDateTime(r[k])

    }

  })

  return r

}



const props = defineProps({

  title: String,

  fetchApi: { type: Function, required: true },

  query: { type: Object, default: () => ({}) },

  queryDefaults: { type: Object, default: null },

  showPage: { type: Boolean, default: true }

})



const loading = ref(false)

const tableData = ref([])

const total = ref(0)

const page = ref(1)

const size = ref(10)



async function load() {

  loading.value = true

  try {

    const res = await props.fetchApi({ page: page.value, size: size.value, ...props.query })

    const data = res.data

    const rows = data.records || data || []

    tableData.value = rows.map(formatRowDates)

    total.value = data.total ?? tableData.value.length

  } finally {

    loading.value = false

  }

}



function resetQuery() {

  if (props.queryDefaults) {

    Object.keys(props.queryDefaults).forEach(k => {

      props.query[k] = props.queryDefaults[k]

    })

  }

  page.value = 1

  load()

}



watch(() => props.query, () => { page.value = 1; load() }, { deep: true })

onMounted(load)

defineExpose({ load, resetQuery, tableData })

</script>



<style scoped>

.card-header { display: flex; justify-content: space-between; align-items: center; gap: 12px; }

.card-title { flex-shrink: 0; }

.toolbar-right { margin-left: auto; display: flex; flex-wrap: wrap; gap: 8px; justify-content: flex-end; }

.pager { margin-top: 16px; justify-content: flex-end; }

</style>


