<template>



  <CrudPage ref="pageRef" title="通知公告管理" :fetch-api="fetchPage" :query="query" :query-defaults="queryDefaults">



    <template #toolbar>



      <el-button type="primary" @click="openDialog()">新建</el-button>



    </template>



    <template #filter="{ load, reset }">



      <el-form :inline="true" :model="query">



        <el-form-item label="标题">



          <el-input v-model="query.title" clearable placeholder="标题" style="width:160px" />



        </el-form-item>



        <el-form-item label="类型">



          <el-select v-model="query.noticeType" clearable placeholder="全部" style="width:120px">



            <el-option v-for="(v, k) in noticeTypeMap" :key="k" :label="v" :value="k" />



          </el-select>



        </el-form-item>



        <el-form-item label="状态">



          <el-select v-model="query.sendStatus" clearable placeholder="全部" style="width:100px">



            <el-option v-for="(v, k) in sendStatusMap" :key="k" :label="v" :value="k" />



          </el-select>



        </el-form-item>



        <el-form-item>



          <el-button type="primary" @click="load">查询</el-button>



          <el-button @click="reset">重置</el-button>



        </el-form-item>



      </el-form>



    </template>



    <el-table-column prop="title" label="标题" min-width="180" show-overflow-tooltip />



    <el-table-column prop="noticeType" label="类型" width="100">



      <template #default="{ row }">{{ labelOf(noticeTypeMap, row.noticeType) }}</template>



    </el-table-column>



    <el-table-column prop="targetType" label="发布范围" width="100">



      <template #default="{ row }">{{ labelOf(targetTypeMap, row.targetType) }}</template>



    </el-table-column>



    <el-table-column prop="sendStatus" label="状态" width="90">



      <template #default="{ row }">



        <el-tag :type="row.sendStatus === 'SENT' ? 'success' : 'info'">



          {{ labelOf(sendStatusMap, row.sendStatus) }}



        </el-tag>



      </template>



    </el-table-column>



    <el-table-column prop="sentAt" label="发布时间" width="170" />



    <el-table-column prop="createdAt" label="创建时间" width="170" />



    <el-table-column label="操作" width="220" fixed="right">



      <template #default="{ row }">



        <el-button v-if="row.sendStatus === 'SENT'" type="primary" link @click="openView(row)">查看</el-button>



        <el-button v-else type="primary" link @click="openDialog(row)">编辑</el-button>



        <el-button v-if="row.sendStatus !== 'SENT'" type="success" link @click="handlePublish(row)">发布</el-button>



        <el-button type="danger" link @click="handleDelete(row)">删除</el-button>



      </template>



    </el-table-column>



  </CrudPage>







  <el-dialog v-model="dialogVisible" :title="viewMode ? '查看通知' : (form.id ? '编辑通知' : '新增通知')" width="720px" destroy-on-close>



    <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">



      <el-form-item label="标题" prop="title">



        <el-input v-model="form.title" maxlength="256" show-word-limit :disabled="viewMode" />



      </el-form-item>



      <el-form-item label="通知类型" prop="noticeType">



        <el-select v-model="form.noticeType" style="width:100%" :disabled="viewMode">



          <el-option v-for="(v, k) in noticeTypeMap" :key="k" :label="v" :value="k" />



        </el-select>



      </el-form-item>



      <el-form-item label="发布范围" prop="targetType">



        <el-select v-model="form.targetType" style="width:100%" :disabled="viewMode" @change="onTargetTypeChange">



          <el-option v-for="(v, k) in targetTypeMap" :key="k" :label="v" :value="k" />



        </el-select>



      </el-form-item>



      <el-form-item v-if="form.targetType === 'USER'" label="选择用户" prop="targetUserIds">



        <el-select v-model="form.targetUserIds" multiple filterable style="width:100%" placeholder="可多选用户" :disabled="viewMode">



          <el-option



            v-for="u in userOptions"



            :key="u.id"



            :label="`${u.realName}（${u.username}）`"



            :value="u.id"



          />



        </el-select>



      </el-form-item>



      <el-form-item label="内容" prop="content">



        <div v-if="viewMode" class="view-content" v-html="form.content" />

        <RichEditor v-else v-model="form.content" />



      </el-form-item>



    </el-form>



    <template #footer>



      <el-button v-if="!viewMode" @click="dialogVisible = false">取消</el-button>



      <el-button v-if="!viewMode" type="primary" :loading="saving" @click="handleSave">保存</el-button>



    </template>



  </el-dialog>



</template>







<script setup>



import { ref, reactive, onMounted } from 'vue'



import { ElMessage, ElMessageBox } from 'element-plus'



import CrudPage from '@/components/CrudPage.vue'



import RichEditor from '@/components/RichEditor.vue'



import { noticeApi, userApi } from '@/api'



import { noticeTypeMap, sendStatusMap, targetTypeMap, labelOf } from '@/utils/dict'







const pageRef = ref()



const dialogVisible = ref(false)



const viewMode = ref(false)



const formRef = ref()



const saving = ref(false)



const userOptions = ref([])







const queryDefaults = { title: '', noticeType: '', sendStatus: '' }



const query = reactive({ ...queryDefaults })







const defaultForm = () => ({



  id: null,



  title: '',



  content: '',



  noticeType: 'REMIND',



  targetType: 'ALL',



  targetUserIds: [],



  sendStatus: 'DRAFT'



})







const form = reactive(defaultForm())







const rules = {



  title: [{ required: true, message: '请输入标题', trigger: 'blur' }],



  noticeType: [{ required: true, message: '请选择类型', trigger: 'change' }],



  content: [{ required: true, message: '请输入内容', trigger: 'blur' }],



  targetType: [{ required: true, message: '请选择发布范围', trigger: 'change' }],



  targetUserIds: [{



    validator: (_, __, cb) => {



      if (form.targetType === 'USER' && (!form.targetUserIds || !form.targetUserIds.length)) {



        cb(new Error('请选择至少一名用户'))



      } else cb()



    },



    trigger: 'change'



  }]



}







function fetchPage(params) {



  return noticeApi.page({



    ...params,



    title: query.title || undefined,



    noticeType: query.noticeType || undefined,



    sendStatus: query.sendStatus || undefined



  })



}







function parseTargetIds(str) {



  if (!str) return []



  return String(str).split(',').map(s => s.trim()).filter(Boolean).map(Number).filter(n => !Number.isNaN(n))



}







function onTargetTypeChange() {



  if (form.targetType === 'ALL') {



    form.targetUserIds = []



  }



}







async function loadUsers() {



  const res = await userApi.page({ page: 1, size: 500 })



  userOptions.value = res.data?.records || []



}







function fillForm(row) {



  Object.assign(form, defaultForm(), {



    id: row.id,



    title: row.title,



    content: row.content,



    noticeType: row.noticeType,



    targetType: row.targetType || 'ALL',



    targetUserIds: row.targetType === 'USER' ? parseTargetIds(row.targetIds) : [],



    sendStatus: row.sendStatus



  })



}







function openDialog(row) {



  viewMode.value = false



  Object.assign(form, defaultForm())



  if (row) fillForm(row)



  dialogVisible.value = true



}







function openView(row) {



  viewMode.value = true



  fillForm(row)



  dialogVisible.value = true



}







async function handleSave() {



  if (viewMode.value) return



  await formRef.value.validate()



  saving.value = true



  try {



    const payload = {



      title: form.title,



      content: form.content,



      noticeType: form.noticeType,



      targetType: form.targetType,



      targetIds: form.targetType === 'USER' ? form.targetUserIds.join(',') : '',



      sendStatus: form.sendStatus



    }



    if (form.id) {



      await noticeApi.update(form.id, payload)



      ElMessage.success('更新成功')



    } else {



      await noticeApi.create(payload)



      ElMessage.success('创建成功')



    }



    dialogVisible.value = false



    pageRef.value?.load()



  } finally {



    saving.value = false



  }



}







async function handlePublish(row) {



  await ElMessageBox.confirm(`确认发布通知「${row.title}」？`, '提示')



  await noticeApi.publish(row.id)



  ElMessage.success('发布成功')



  pageRef.value?.load()



}







async function handleDelete(row) {



  await ElMessageBox.confirm(`确认删除通知「${row.title}」？`, '警告', { type: 'warning' })



  await noticeApi.remove(row.id)



  ElMessage.success('删除成功')



  pageRef.value?.load()



}







onMounted(loadUsers)

</script>

<style scoped>
.view-content { min-height: 120px; padding: 12px; border: 1px solid #eee; border-radius: 4px; line-height: 1.6; }
.view-content :deep(img) { max-width: 100%; }
</style>


