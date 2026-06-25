<template>



  <el-card shadow="never">



    <template #header><span>通知公告</span></template>



    <el-form :inline="true" :model="query" class="filter-form">



      <el-form-item label="标题">



        <el-input v-model="query.title" clearable placeholder="请输入标题" style="width:200px" @keyup.enter="loadData" />



      </el-form-item>



      <el-form-item>



        <el-button type="primary" @click="loadData">查询</el-button>



        <el-button @click="resetQuery">重置</el-button>



      </el-form-item>



    </el-form>



    <ListTable v-loading="loading" :data="tableData" border stripe>



      <el-table-column prop="title" label="标题" min-width="200" show-overflow-tooltip>



        <template #default="{ row }">



          <el-button type="primary" link @click="openDetail(row)">{{ row.title }}</el-button>



        </template>



      </el-table-column>



      <el-table-column prop="noticeType" label="类型" width="120">



        <template #default="{ row }">{{ labelOf(noticeTypeMap, row.noticeType) }}</template>



      </el-table-column>



      <el-table-column prop="sentAt" label="发布时间" width="180" />



    </ListTable>



    <el-pagination



      class="pager"



      background



      layout="total, prev, pager, next"



      :total="total"



      v-model:current-page="page"



      v-model:page-size="size"



      @current-change="loadData"



    />



  </el-card>



</template>







<script setup>



import { ref, reactive, onMounted } from 'vue'



import { useRouter } from 'vue-router'



import ListTable from '@/components/ListTable.vue'



import { noticeApi } from '@/api'



import { noticeTypeMap, labelOf } from '@/utils/dict'



import { formatDateTime } from '@/utils/format'



import { usePageTabs } from '@/composables/usePageTabs'







const router = useRouter()



const { openTab } = usePageTabs()



const loading = ref(false)



const tableData = ref([])



const total = ref(0)



const page = ref(1)



const size = ref(10)



const query = reactive({ title: '' })







function formatRows(rows) {



  return (rows || []).map(r => ({



    ...r,



    sentAt: r.sentAt ? formatDateTime(r.sentAt) : r.sentAt



  }))



}







async function loadData() {



  loading.value = true



  try {



    const res = await noticeApi.published({



      page: page.value,



      size: size.value,



      title: query.title || undefined



    })



    tableData.value = formatRows(res.data?.records)



    total.value = res.data?.total || 0



  } finally {



    loading.value = false



  }



}







function resetQuery() {



  query.title = ''



  page.value = 1



  loadData()



}







function openDetail(row) {



  const path = `/notices/${row.id}`



  openTab({ path, title: row.title || '通知详情' })



  router.push(path)



}







onMounted(loadData)



</script>







<style scoped>



.filter-form { margin-bottom: 12px; }



.pager { margin-top: 16px; justify-content: flex-end; }



</style>


