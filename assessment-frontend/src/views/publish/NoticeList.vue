<template>
  <CrudPage ref="pageRef" title="通知管理" :fetch-api="noticeApi.page" :query="query">
    <template #toolbar>
      <el-button type="primary" @click="openDialog()">新增通知</el-button>
    </template>
    <template #filter>
      <el-form :inline="true" :model="query">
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
        <el-form-item label="关键词">
          <el-input v-model="query.keyword" clearable placeholder="标题/编码" style="width:160px" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="pageRef?.load()">查询</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="noticeCode" label="编码" width="150" />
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
        <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
        <el-button v-if="row.sendStatus !== 'SENT'" type="success" link @click="handlePublish(row)">发布</el-button>
        <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
      </template>
    </el-table-column>
  </CrudPage>

  <el-dialog v-model="dialogVisible" :title="form.id ? '编辑通知' : '新增通知'" width="560px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
      <el-form-item label="通知编码" prop="noticeCode">
        <el-input v-model="form.noticeCode" placeholder="留空则自动生成" :disabled="!!form.id" />
      </el-form-item>
      <el-form-item label="标题" prop="title">
        <el-input v-model="form.title" maxlength="256" show-word-limit />
      </el-form-item>
      <el-form-item label="通知类型" prop="noticeType">
        <el-select v-model="form.noticeType" style="width:100%">
          <el-option v-for="(v, k) in noticeTypeMap" :key="k" :label="v" :value="k" />
        </el-select>
      </el-form-item>
      <el-form-item label="发布范围" prop="targetType">
        <el-select v-model="form.targetType" style="width:100%">
          <el-option v-for="(v, k) in targetTypeMap" :key="k" :label="v" :value="k" />
        </el-select>
      </el-form-item>
      <el-form-item v-if="form.targetType !== 'ALL'" label="目标ID">
        <el-input v-model="form.targetIds" placeholder="多个用逗号分隔，如 1,2,3" />
      </el-form-item>
      <el-form-item label="业务类型">
        <el-input v-model="form.bizType" placeholder="如 FILL / AUDIT / RESULT" />
      </el-form-item>
      <el-form-item label="内容" prop="content">
        <el-input v-model="form.content" type="textarea" :rows="5" maxlength="2000" show-word-limit />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import CrudPage from '@/components/CrudPage.vue'
import { noticeApi } from '@/api'
import { noticeTypeMap, sendStatusMap, targetTypeMap, labelOf } from '@/utils/dict'

const pageRef = ref()
const dialogVisible = ref(false)
const formRef = ref()
const saving = ref(false)

const query = reactive({
  noticeType: '',
  sendStatus: '',
  keyword: ''
})

const defaultForm = () => ({
  id: null,
  noticeCode: '',
  title: '',
  content: '',
  noticeType: 'REMIND',
  bizType: '',
  bizId: null,
  targetType: 'ALL',
  targetIds: '',
  sendStatus: 'DRAFT'
})

const form = reactive(defaultForm())

const rules = {
  title: [{ required: true, message: '请输入标题', trigger: 'blur' }],
  noticeType: [{ required: true, message: '请选择类型', trigger: 'change' }],
  content: [{ required: true, message: '请输入内容', trigger: 'blur' }],
  targetType: [{ required: true, message: '请选择发布范围', trigger: 'change' }]
}

function openDialog(row) {
  Object.assign(form, defaultForm())
  if (row) {
    Object.assign(form, {
      id: row.id,
      noticeCode: row.noticeCode,
      title: row.title,
      content: row.content,
      noticeType: row.noticeType,
      bizType: row.bizType || '',
      bizId: row.bizId,
      targetType: row.targetType || 'ALL',
      targetIds: row.targetIds || '',
      sendStatus: row.sendStatus
    })
  }
  dialogVisible.value = true
}

async function handleSave() {
  await formRef.value.validate()
  saving.value = true
  try {
    const payload = { ...form }
    delete payload.id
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
</script>
