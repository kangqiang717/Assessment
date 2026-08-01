<template>
  <CrudPage ref="pageRef" title="评价周期" :fetch-api="periodApi.page" :query="query" :query-defaults="queryDefaults">
    <template #toolbar>
      <el-button type="primary" @click="openDialog()">新建</el-button>
    </template>
    <template #filter="{ load, reset }">
      <el-form :inline="true" :model="query">
        <el-form-item label="周期类型">
          <el-select v-model="query.periodType" clearable placeholder="全部" style="width:130px">
            <el-option v-for="(v, k) in periodTypeMap" :key="k" :label="v" :value="k" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="periodCode" label="周期编码" width="160" />
    <el-table-column prop="periodName" label="名称" min-width="160" show-overflow-tooltip />
    <el-table-column prop="periodType" label="类型" width="100">
      <template #default="{ row }">{{ labelOf(periodTypeMap, row.periodType) }}</template>
    </el-table-column>
    <el-table-column prop="cronExpression" label="Cron表达式" min-width="140" show-overflow-tooltip />
    <el-table-column prop="status" label="状态" width="90">
      <template #default="{ row }">
        <el-tag :type="row.status === 'ACTIVE' ? 'success' : row.status === 'CLOSED' ? 'info' : 'warning'">
          {{ labelOf(periodStatusMap, row.status) }}
        </el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="remark" label="备注" min-width="180" show-overflow-tooltip />
    <el-table-column label="操作" width="160" fixed="right">
      <template #default="{ row }">
        <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
        <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
      </template>
    </el-table-column>
  </CrudPage>

  <el-dialog v-model="dialogVisible" :title="form.id ? '编辑评价周期' : '新增评价周期'" width="780px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="110px">
      <el-form-item v-if="form.id" label="周期编码">
        <el-input v-model="form.periodCode" disabled />
      </el-form-item>
      <el-form-item label="周期名称" prop="periodName">
        <el-input v-model="form.periodName" maxlength="128" />
      </el-form-item>
      <el-form-item label="周期类型" prop="periodType">
        <el-select v-model="form.periodType" style="width:100%">
          <el-option v-for="(v, k) in periodTypeMap" :key="k" :label="v" :value="k" />
        </el-select>
      </el-form-item>
      <el-form-item v-if="form.periodType !== 'ONE_TIME'" label="Cron表达式" prop="cronExpression">
        <CronExpressionEditor v-model="form.cronExpression" @desc-change="onCronDescChange" />
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-select v-model="form.status" style="width:100%">
          <el-option v-for="(v, k) in periodStatusMap" :key="k" :label="v" :value="k" />
        </el-select>
      </el-form-item>
      <el-form-item label="备注">
        <el-input v-model="form.remark" type="textarea" :rows="2" maxlength="512" show-word-limit :placeholder="form.periodType === 'ONE_TIME' ? '请输入备注' : '可编辑，默认根据 Cron 表达式自动生成'" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, onMounted, computed } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import CrudPage from '@/components/CrudPage.vue'
import CronExpressionEditor from '@/components/CronExpressionEditor.vue'
import { periodApi } from '@/api'
import { periodTypeMap, periodStatusMap, labelOf } from '@/utils/dict'
import { describeCron, DEFAULT_CRON } from '@/utils/cronDescribe'
import { loadDictFromServer } from '@/composables/useDictStore'

const pageRef = ref()
const dialogVisible = ref(false)
const formRef = ref()
const saving = ref(false)

const queryDefaults = { periodType: '', isTemplate: 1 }
const query = reactive({ ...queryDefaults })

const defaultForm = () => ({
  id: null,
  periodCode: '',
  periodName: '',
  periodType: 'HALF_YEAR',
  cronExpression: DEFAULT_CRON,
  status: 'ACTIVE',
  remark: ''
})
const form = reactive(defaultForm())

const rules = computed(() => ({
  periodName: [{ required: true, message: '请输入周期名称', trigger: 'blur' }],
  periodType: [{ required: true, message: '请选择周期类型', trigger: 'change' }],
  cronExpression: form.periodType === 'ONE_TIME'
    ? []
    : [{ required: true, message: '请配置 Cron 表达式', trigger: 'change' }],
  status: [{ required: true, message: '请选择状态', trigger: 'change' }]
}))

function onCronDescChange(desc) {
  form.remark = desc || describeCron(form.cronExpression)
}

function openDialog(row) {
  Object.assign(form, defaultForm())
  if (row) {
    Object.assign(form, {
      id: row.id,
      periodCode: row.periodCode,
      periodName: row.periodName,
      periodType: row.periodType,
      cronExpression: row.cronExpression || DEFAULT_CRON,
      status: row.status || 'ACTIVE',
      remark: row.remark || describeCron(row.cronExpression)
    })
  } else {
    form.remark = describeCron(form.cronExpression)
  }
  dialogVisible.value = true
}

async function handleSave() {
  await formRef.value.validate()
  saving.value = true
  try {
    const payload = {
      periodName: form.periodName,
      periodType: form.periodType,
      cronExpression: form.periodType === 'ONE_TIME' ? null : form.cronExpression,
      status: form.status,
      remark: form.periodType === 'ONE_TIME' ? form.remark : (form.remark || describeCron(form.cronExpression)),
      isTemplate: 1
    }
    if (form.id) {
      await periodApi.update(form.id, { ...payload, periodCode: form.periodCode, isTemplate: 1 })
      ElMessage.success('更新成功')
    } else {
      await periodApi.create(payload)
      ElMessage.success('创建成功')
    }
    dialogVisible.value = false
    pageRef.value?.load()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确认删除评价周期「${row.periodName}」？`, '警告', { type: 'warning' })
  await periodApi.remove(row.id)
  ElMessage.success('删除成功')
  pageRef.value?.load()
}

onMounted(() => loadDictFromServer(true))
</script>
