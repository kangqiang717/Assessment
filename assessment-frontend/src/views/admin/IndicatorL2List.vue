<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query" class="filter-form">
      <el-form-item label="指标名称">
        <el-input v-model="query.indicatorName" clearable placeholder="名称或代码" style="width:160px" />
      </el-form-item>
      <el-form-item label="一级指标">
        <el-select v-model="query.l1Id" clearable placeholder="所有" style="width:180px">
          <el-option v-for="item in l1Options" :key="item.id" :label="item.indicatorName" :value="item.id" />
        </el-select>
      </el-form-item>
      <el-form-item label="考核对象">
        <el-input v-model="query.subjectName" clearable placeholder="如 审批局" style="width:140px" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" @click="loadData">搜索</el-button>
        <el-button @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <div class="toolbar toolbar-right">
      <el-button type="success" :disabled="!selectedRow" @click="openDialog(selectedRow)">修改</el-button>
      <el-button type="danger" :disabled="!selectedRow" @click="handleDelete(selectedRow)">删除</el-button>
      <el-button type="warning" @click="handleExport">导出</el-button>
      <el-button type="primary" @click="openDialog()">新建</el-button>
    </div>

    <ListTable
      v-loading="loading"
      :data="tableData"
      border
      stripe
      highlight-current-row
      @current-change="row => (selectedRow = row)"
      @selection-change="rows => (selectedRows = rows)"
    >
      <el-table-column type="selection" width="48" />
      <el-table-column prop="indicatorCode" label="指标代码" width="100" />
      <el-table-column prop="l1IndicatorName" label="一级指标" width="140" show-overflow-tooltip />
      <el-table-column prop="indicatorName" label="二级指标" width="140" show-overflow-tooltip />
      <el-table-column prop="assessCriteria" label="考核指标" min-width="220" show-overflow-tooltip />
      <el-table-column prop="score" label="指标分值" width="100" align="center" />
      <el-table-column label="操作" width="200" fixed="right">
        <template #default="{ row }">
          <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
          <el-button type="primary" link @click="openConfig(row)">配置</el-button>
          <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
        </template>
      </el-table-column>
    </ListTable>

    <el-pagination
      class="pager"
      background
      layout="total, prev, pager, next, sizes"
      :total="total"
      v-model:current-page="page"
      v-model:page-size="size"
      :page-sizes="[10, 20, 50]"
      @current-change="loadData"
      @size-change="loadData"
    />
  </el-card>

  <el-dialog
    v-model="dialogVisible"
    :title="form.id ? '修改二级指标' : '添加二级指标'"
    width="720px"
    destroy-on-close
  >
    <el-form ref="formRef" :model="form" :rules="rules" label-width="150px">
      <el-row :gutter="16">
        <el-col :span="12">
          <el-form-item label="一级指标" prop="l1Id">
            <el-select
              v-model="form.l1Id"
              :disabled="!!form.id"
              filterable
              placeholder="请选择"
              style="width:100%"
              @change="onL1Change"
            >
              <el-option v-for="item in l1Options" :key="item.id" :label="item.indicatorName" :value="item.id" />
            </el-select>
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="考核对象" prop="subjectId">
            <el-select
              v-model="form.subjectId"
              :disabled="!!form.id"
              filterable
              placeholder="请选择"
              style="width:100%"
            >
              <el-option v-for="item in subjectOptions" :key="item.id" :label="item.subjectName" :value="item.id" />
            </el-select>
          </el-form-item>
        </el-col>
      </el-row>
      <el-row :gutter="16">
        <el-col :span="12">
          <el-form-item label="指标代码" prop="indicatorCode">
            <el-input v-model="form.indicatorCode" maxlength="64" :disabled="!!form.id" placeholder="如 1.1" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="指标版本" prop="versionNo">
            <el-input v-model="form.versionNo" maxlength="32" :disabled="!!form.id" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-form-item label="指标名称" prop="indicatorName">
        <el-input v-model="form.indicatorName" maxlength="256" />
      </el-form-item>
      <el-row :gutter="16">
        <el-col :span="12">
          <el-form-item label="指标分值" prop="score">
            <el-input-number v-model="form.score" :min="0" :max="99999" :precision="4" style="width:100%" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="排序" prop="sortOrder">
            <el-input-number v-model="form.sortOrder" :min="0" :max="999999" style="width:100%" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-row :gutter="16">
        <el-col :span="12">
          <el-form-item label="填报模板" prop="reportTemplate">
            <el-select v-model="form.reportTemplate" style="width:100%">
              <el-option
                v-for="(label, key) in reportTemplateMap"
                :key="key"
                :label="label"
                :value="key"
              />
            </el-select>
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="指标状态">
            <el-radio-group v-model="form.status">
              <el-radio :value="1">启用</el-radio>
              <el-radio :value="0">停用</el-radio>
            </el-radio-group>
          </el-form-item>
        </el-col>
      </el-row>
      <el-form-item label="考核指标">
        <el-input v-model="form.assessCriteria" type="textarea" :rows="3" maxlength="4000" show-word-limit />
      </el-form-item>
      <el-form-item label="评分标准">
        <el-input v-model="form.scoringStandard" type="textarea" :rows="3" maxlength="4000" show-word-limit />
      </el-form-item>
      <el-form-item label="先进地区目标值参考">
        <el-input v-model="form.advancedTargetRef" type="textarea" :rows="2" maxlength="2000" />
      </el-form-item>
      <el-form-item label="省市目标值参考">
        <el-input v-model="form.provinceTargetRef" type="textarea" :rows="2" maxlength="2000" />
      </el-form-item>
      <el-form-item label="备注">
        <el-input v-model="form.remark" type="textarea" :rows="2" maxlength="512" show-word-limit />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">确定</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="configVisible" title="评分规则配置" width="640px" destroy-on-close>
    <div class="config-head">
      <span>{{ configRow?.indicatorCode }} — {{ configRow?.indicatorName }}</span>
      <el-button type="primary" size="small" @click="openRuleDialog()">新增规则</el-button>
    </div>
    <el-table v-loading="ruleLoading" :data="ruleList" border size="small">
      <el-table-column prop="ruleName" label="规则名称" min-width="120" />
      <el-table-column prop="minValue" label="下限" width="80" />
      <el-table-column prop="maxValue" label="上限" width="80" />
      <el-table-column prop="score" label="得分" width="80" />
      <el-table-column prop="sortOrder" label="排序" width="70" align="center" />
      <el-table-column label="操作" width="120">
        <template #default="{ row }">
          <el-button type="primary" link @click="openRuleDialog(row)">编辑</el-button>
          <el-button type="danger" link @click="handleDeleteRule(row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>
  </el-dialog>

  <el-dialog v-model="ruleDialogVisible" :title="ruleForm.id ? '修改规则' : '新增规则'" width="480px" append-to-body>
    <el-form ref="ruleFormRef" :model="ruleForm" :rules="ruleRules" label-width="90px">
      <el-form-item label="规则名称" prop="ruleName">
        <el-input v-model="ruleForm.ruleName" maxlength="128" />
      </el-form-item>
      <el-form-item label="区间下限">
        <el-input-number v-model="ruleForm.minValue" :precision="4" style="width:100%" />
      </el-form-item>
      <el-form-item label="区间上限">
        <el-input-number v-model="ruleForm.maxValue" :precision="4" style="width:100%" />
      </el-form-item>
      <el-form-item label="得分" prop="score">
        <el-input-number v-model="ruleForm.score" :precision="4" style="width:100%" />
      </el-form-item>
      <el-form-item label="排序">
        <el-input-number v-model="ruleForm.sortOrder" :min="0" style="width:100%" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="ruleDialogVisible = false">取消</el-button>
      <el-button type="primary" :loading="ruleSaving" @click="handleSaveRule">确定</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import ListTable from '@/components/ListTable.vue'
import { indicatorL1Api, indicatorL2Api, subjectApi } from '@/api'
import { reportTemplateMap } from '@/utils/dict'

const loading = ref(false)
const saving = ref(false)
const tableData = ref([])
const total = ref(0)
const page = ref(1)
const size = ref(10)
const selectedRow = ref(null)
const selectedRows = ref([])
const dialogVisible = ref(false)
const formRef = ref()
const l1Options = ref([])
const subjectOptions = ref([])

const query = reactive({ indicatorName: '', l1Id: null, subjectName: '' })

const defaultForm = () => ({
  id: null,
  l1Id: null,
  subjectId: null,
  indicatorCode: '',
  versionNo: '1',
  indicatorName: '',
  score: 10,
  sortOrder: 10100,
  reportTemplate: 'PERCENT_SCORE',
  status: 1,
  assessCriteria: '',
  scoringStandard: '',
  advancedTargetRef: '',
  provinceTargetRef: '',
  remark: ''
})
const form = reactive(defaultForm())

const rules = {
  l1Id: [{ required: true, message: '请选择一级指标', trigger: 'change' }],
  subjectId: [{ required: true, message: '请选择考核对象', trigger: 'change' }],
  indicatorCode: [{ required: true, message: '请输入指标代码', trigger: 'blur' }],
  versionNo: [{ required: true, message: '请输入指标版本', trigger: 'blur' }],
  indicatorName: [{ required: true, message: '请输入指标名称', trigger: 'blur' }],
  score: [{ required: true, message: '请输入指标分值', trigger: 'change' }],
  sortOrder: [{ required: true, message: '请输入排序', trigger: 'change' }],
  reportTemplate: [{ required: true, message: '请选择填报模板', trigger: 'change' }]
}

const configVisible = ref(false)
const configRow = ref(null)
const ruleLoading = ref(false)
const ruleList = ref([])
const ruleDialogVisible = ref(false)
const ruleSaving = ref(false)
const ruleFormRef = ref()
const defaultRuleForm = () => ({
  id: null,
  ruleName: '',
  minValue: null,
  maxValue: null,
  score: 0,
  sortOrder: 0,
  status: 1
})
const ruleForm = reactive(defaultRuleForm())
const ruleRules = {
  ruleName: [{ required: true, message: '请输入规则名称', trigger: 'blur' }],
  score: [{ required: true, message: '请输入得分', trigger: 'change' }]
}

async function loadOptions() {
  const [l1Res, subRes] = await Promise.all([
    indicatorL1Api.options(),
    subjectApi.page({ page: 1, size: 500 })
  ])
  l1Options.value = l1Res.data || []
  subjectOptions.value = subRes.data?.records || []
}

async function loadData() {
  loading.value = true
  try {
    const res = await indicatorL2Api.page({
      page: page.value,
      size: size.value,
      indicatorName: query.indicatorName || undefined,
      l1Id: query.l1Id || undefined,
      subjectName: query.subjectName || undefined
    })
    const data = res.data
    tableData.value = data.records || []
    total.value = data.total || 0
  } finally {
    loading.value = false
  }
}

function resetQuery() {
  query.indicatorName = ''
  query.l1Id = null
  query.subjectName = ''
  page.value = 1
  loadData()
}

function onL1Change(l1Id) {
  const l1 = l1Options.value.find(i => i.id === l1Id)
  if (!l1 || form.indicatorCode || form.id) return
  const code = l1.indicatorCode
  if (code) {
    const siblings = tableData.value.filter(r => r.l1Id === l1Id)
    const next = siblings.length + 1
    form.indicatorCode = `${code}.${next}`
  }
}

function openDialog(row) {
  Object.assign(form, defaultForm())
  if (row) {
    Object.assign(form, {
      id: row.id,
      l1Id: row.l1Id,
      subjectId: row.subjectId,
      indicatorCode: row.indicatorCode,
      versionNo: row.versionNo || '1',
      indicatorName: row.indicatorName,
      score: row.score ?? 0,
      sortOrder: row.sortOrder ?? 0,
      reportTemplate: row.reportTemplate || 'PERCENT_SCORE',
      status: row.status ?? 1,
      assessCriteria: row.assessCriteria || '',
      scoringStandard: row.scoringStandard || '',
      advancedTargetRef: row.advancedTargetRef || '',
      provinceTargetRef: row.provinceTargetRef || '',
      remark: row.remark || ''
    })
  }
  dialogVisible.value = true
}

async function handleSave() {
  await formRef.value?.validate()
  saving.value = true
  try {
    const payload = { ...form }
    if (form.id) {
      await indicatorL2Api.update(form.id, payload)
      ElMessage.success('已更新')
    } else {
      await indicatorL2Api.create(payload)
      ElMessage.success('已添加')
    }
    dialogVisible.value = false
    loadData()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row) {
  if (!row?.id) return
  await ElMessageBox.confirm(`确定删除二级指标「${row.indicatorName}」？`, '提示', { type: 'warning' })
  await indicatorL2Api.remove(row.id)
  ElMessage.success('已删除')
  selectedRow.value = null
  loadData()
}

async function handleExport() {
  await indicatorL2Api.exportExcel({
    indicatorName: query.indicatorName || undefined,
    l1Id: query.l1Id || undefined,
    subjectName: query.subjectName || undefined
  })
}

async function openConfig(row) {
  configRow.value = row
  configVisible.value = true
  await loadRules()
}

async function loadRules() {
  if (!configRow.value?.id) return
  ruleLoading.value = true
  try {
    const res = await indicatorL2Api.listRules(configRow.value.id)
    ruleList.value = res.data || []
  } finally {
    ruleLoading.value = false
  }
}

function openRuleDialog(row) {
  Object.assign(ruleForm, defaultRuleForm())
  if (row) {
    Object.assign(ruleForm, { ...row })
  }
  ruleDialogVisible.value = true
}

async function handleSaveRule() {
  await ruleFormRef.value?.validate()
  ruleSaving.value = true
  try {
    const l2Id = configRow.value.id
    if (ruleForm.id) {
      await indicatorL2Api.updateRule(l2Id, ruleForm.id, { ...ruleForm })
    } else {
      await indicatorL2Api.createRule(l2Id, { ...ruleForm })
    }
    ruleDialogVisible.value = false
    ElMessage.success('已保存')
    loadRules()
  } finally {
    ruleSaving.value = false
  }
}

async function handleDeleteRule(row) {
  await ElMessageBox.confirm(`确定删除规则「${row.ruleName}」？`, '提示', { type: 'warning' })
  await indicatorL2Api.removeRule(configRow.value.id, row.id)
  ElMessage.success('已删除')
  loadRules()
}

onMounted(async () => {
  await loadOptions()
  loadData()
})
</script>

<style scoped>
.filter-form { margin-bottom: 8px; }
.toolbar { margin-bottom: 12px; display: flex; gap: 8px; flex-wrap: wrap; }
.pager { margin-top: 16px; justify-content: flex-end; }
.config-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
</style>
