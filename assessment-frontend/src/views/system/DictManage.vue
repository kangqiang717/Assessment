<template>
  <CrudPage ref="pageRef" title="字典管理" :fetch-api="fetchPage" :query="query" :query-defaults="queryDefaults">
    <template #toolbar>
      <el-button type="primary" @click="openDialog()">新建</el-button>
    </template>
    <template #filter="{ load, reset }">
      <el-form :inline="true" :model="query">
        <el-form-item label="字典类型">
          <el-select v-model="query.dictType" clearable filterable placeholder="全部" style="width:160px">
            <el-option v-for="t in dictTypes" :key="t" :label="t" :value="t" />
          </el-select>
        </el-form-item>
        <el-form-item label="关键词">
          <el-input v-model="query.keyword" clearable placeholder="编码/名称" style="width:160px" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="dictType" label="字典类型" width="140" />
    <el-table-column prop="dictCode" label="字典编码" width="140" />
    <el-table-column prop="dictLabel" label="字典名称" min-width="160" />
    <el-table-column prop="sortOrder" label="排序" width="80" align="center" />
    <el-table-column prop="status" label="状态" width="80">
      <template #default="{ row }">
        <el-tag :type="row.status === 1 ? 'success' : 'info'" size="small">
          {{ labelOf(enableStatusMap, row.status) }}
        </el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="remark" label="备注" min-width="140" show-overflow-tooltip />
    <el-table-column label="操作" width="150" fixed="right">
      <template #default="{ row }">
        <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
        <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
      </template>
    </el-table-column>
  </CrudPage>

  <el-dialog v-model="dialogVisible" :title="form.id ? '编辑字典' : '新建字典'" width="520px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
      <el-form-item label="字典类型" prop="dictType">
        <el-select v-model="form.dictType" filterable allow-create default-first-option style="width:100%">
          <el-option v-for="t in dictTypeOptions" :key="t.value" :label="t.label" :value="t.value" />
        </el-select>
      </el-form-item>
      <el-form-item label="字典编码" prop="dictCode">
        <el-input v-model="form.dictCode" maxlength="64" :disabled="!!form.id" />
      </el-form-item>
      <el-form-item label="字典名称" prop="dictLabel">
        <el-input v-model="form.dictLabel" maxlength="128" />
      </el-form-item>
      <el-form-item label="排序">
        <el-input-number v-model="form.sortOrder" :min="0" />
      </el-form-item>
      <el-form-item label="状态">
        <el-radio-group v-model="form.status">
          <el-radio :label="1">启用</el-radio>
          <el-radio :label="0">停用</el-radio>
        </el-radio-group>
      </el-form-item>
      <el-form-item label="备注">
        <el-input v-model="form.remark" type="textarea" :rows="2" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import CrudPage from '@/components/CrudPage.vue'
import { dictApi } from '@/api'
import { enableStatusMap, labelOf } from '@/utils/dict'
import { loadDictFromServer } from '@/composables/useDictStore'

const pageRef = ref()
const formRef = ref()
const dialogVisible = ref(false)
const saving = ref(false)
const dictTypes = ref([])

const queryDefaults = { dictType: '', keyword: '' }
const query = reactive({ ...queryDefaults })

const dictTypeOptions = [
  { value: 'notice_type', label: '通知类型' },
  { value: 'org_type', label: '机构类型' },
  { value: 'period_type', label: '周期类型' },
  { value: 'assess_category', label: '评价方法' },
  { value: 'data_source', label: '数据来源' },
  { value: 'send_status', label: '发布状态' },
  { value: 'target_type', label: '发布范围' },
  { value: 'perm_type', label: '菜单类型' }
]

const form = reactive({
  id: null,
  dictType: 'notice_type',
  dictCode: '',
  dictLabel: '',
  sortOrder: 0,
  status: 1,
  remark: ''
})

const rules = {
  dictType: [{ required: true, message: '请选择字典类型', trigger: 'change' }],
  dictCode: [{ required: true, message: '请输入字典编码', trigger: 'blur' }],
  dictLabel: [{ required: true, message: '请输入字典名称', trigger: 'blur' }]
}

function fetchPage(params) {
  return dictApi.page({
    ...params,
    dictType: query.dictType || undefined,
    keyword: query.keyword || undefined
  })
}

async function loadTypes() {
  const res = await dictApi.types()
  dictTypes.value = res.data || []
}

function openDialog(row) {
  Object.assign(form, {
    id: null,
    dictType: 'notice_type',
    dictCode: '',
    dictLabel: '',
    sortOrder: 0,
    status: 1,
    remark: ''
  })
  if (row) Object.assign(form, row)
  dialogVisible.value = true
}

async function handleSave() {
  await formRef.value?.validate()
  saving.value = true
  try {
    const payload = { ...form }
    delete payload.createdAt
    delete payload.updatedAt
    delete payload.deleted
    if (form.id) {
      await dictApi.update(form.id, payload)
      ElMessage.success('已更新')
    } else {
      await dictApi.create(payload)
      ElMessage.success('已创建')
    }
    dialogVisible.value = false
    await loadDictFromServer(true)
    await loadTypes()
    pageRef.value?.load()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确定删除字典项「${row.dictLabel}」？`, '提示', { type: 'warning' })
  await dictApi.remove(row.id)
  ElMessage.success('已删除')
  await loadDictFromServer()
  await loadTypes()
  pageRef.value?.load()
}

onMounted(loadTypes)
</script>
