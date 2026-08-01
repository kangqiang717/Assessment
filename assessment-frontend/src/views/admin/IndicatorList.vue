<template>
  <CrudPage ref="pageRef" title="评价指标" :fetch-api="indicatorApi.page" :query="query" :query-defaults="queryDefaults">
    <template #toolbar>
      <el-button type="primary" @click="openDialog()">新建</el-button>
    </template>
    <template #filter="{ load, reset }">
      <el-form :inline="true" :model="query">
        <el-form-item label="来源">
          <el-select v-model="query.indicatorType" clearable style="width:120px">
            <el-option label="A类(自动)" value="A" />
            <el-option label="B类(人工)" value="B" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="indicatorCode" label="编码" width="150" />
    <el-table-column prop="indicatorName" label="名称" min-width="140" />
    <el-table-column prop="indicatorType" label="类型" width="90">
      <template #default="{ row }">
        <el-tag :type="row.indicatorType === 'A' ? 'primary' : 'warning'">{{ row.indicatorType }}类</el-tag>
      </template>
    </el-table-column>
    <el-table-column label="数据源/库" width="160" show-overflow-tooltip>
      <template #default="{ row }">
        <span v-if="row.indicatorType === 'A'">
          {{ datasourceName(row.datasourceId) }}{{ row.dbCatalog ? ' / ' + row.dbCatalog : '' }}
        </span>
        <span v-else class="text-muted">—</span>
      </template>
    </el-table-column>
    <el-table-column prop="weight" label="权重" width="80" />
    <el-table-column prop="unit" label="单位" width="70" />
    <el-table-column prop="isRequired" label="必选" width="70">
      <template #default="{ row }">{{ row.isRequired ? '是' : '否' }}</template>
    </el-table-column>
    <el-table-column prop="formulaDesc" label="说明" width="160" show-overflow-tooltip />
    <el-table-column label="操作" width="200" fixed="right">
      <template #default="{ row }">
        <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
        <el-button v-if="row.indicatorType === 'A'" type="primary" link @click="quickPreview(row)">预览SQL</el-button>
        <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
      </template>
    </el-table-column>
  </CrudPage>

  <el-dialog v-model="dialogVisible" :title="form.id ? '编辑评价指标' : '新建评价指标'" width="760px" destroy-on-close @open="onDialogOpen">
    <el-form ref="formRef" :model="form" :rules="rules" label-width="110px">
      <el-row :gutter="12">
        <el-col :span="12">
          <el-form-item label="指标编码" prop="indicatorCode">
            <el-input v-model="form.indicatorCode" :disabled="!!form.id" placeholder="如 DATA_DEMAND_COUNT" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="指标名称" prop="indicatorName">
            <el-input v-model="form.indicatorName" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-form-item label="指标类型" prop="indicatorType">
        <el-radio-group v-model="form.indicatorType" @change="onTypeChange">
          <el-radio label="A">A类（自动取数）</el-radio>
          <el-radio label="B">B类（人工填报）</el-radio>
        </el-radio-group>
      </el-form-item>

      <template v-if="form.indicatorType === 'A'">
        <el-divider content-position="left">数据源与 SQL</el-divider>
        <el-row :gutter="12">
          <el-col :span="12">
            <el-form-item label="数据源" prop="datasourceId">
              <el-select
                v-model="form.datasourceId"
                filterable
                placeholder="选择数据源"
                style="width:100%"
                @change="onDatasourceChange"
              >
                <el-option
                  v-for="d in datasourceOptions"
                  :key="d.id"
                  :label="`${d.name}（${dbTypeLabel(d.dbType)}）`"
                  :value="d.id"
                />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="数据库" prop="dbCatalog">
              <el-select
                v-model="form.dbCatalog"
                filterable
                allow-create
                placeholder="选择或输入库名"
                style="width:100%"
                :loading="dbLoading"
                :disabled="!form.datasourceId"
                @change="form.dbSchema = ''"
              >
                <el-option
                  v-for="opt in databaseOptions"
                  :key="opt.value"
                  :label="opt.label"
                  :value="opt.value"
                />
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="Schema">
          <el-select
            v-model="form.dbSchema"
            clearable
            filterable
            allow-create
            placeholder="可选，Oracle/金仓等"
            style="width:100%"
            :loading="schemaLoading"
            :disabled="!form.datasourceId || !form.dbCatalog"
          >
            <el-option v-for="s in schemaOptions" :key="s" :label="s" :value="s" />
          </el-select>
        </el-form-item>
        <el-form-item label="取数 SQL" prop="querySql">
          <el-input
            v-model="form.querySql"
            type="textarea"
            :rows="8"
            placeholder="仅支持 SELECT，示例：SELECT COUNT(*) AS cnt FROM your_table WHERE ..."
            class="sql-editor"
          />
          <div class="sql-actions">
            <el-button size="small" :loading="previewing" :disabled="!canPreview" @click="handlePreview">
              测试预览
            </el-button>
            <span class="sql-tip">仅允许 SELECT / WITH 查询，预览最多 50 行</span>
          </div>
        </el-form-item>
      </template>

      <el-row :gutter="12">
        <el-col :span="8">
          <el-form-item label="权重">
            <el-input-number v-model="form.weight" :min="0" :max="100" :precision="2" style="width:100%" />
          </el-form-item>
        </el-col>
        <el-col :span="8">
          <el-form-item label="单位">
            <el-input v-model="form.unit" />
          </el-form-item>
        </el-col>
        <el-col :span="8">
          <el-form-item label="分类">
            <el-input v-model="form.category" placeholder="如 SHARE" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-form-item label="公式表达式">
        <el-input v-model="form.formulaExpr" placeholder="B类或二次计算可用" />
      </el-form-item>
      <el-form-item label="说明">
        <el-input v-model="form.formulaDesc" type="textarea" :rows="2" />
      </el-form-item>
      <el-form-item label="适用类型">
        <el-input v-model="form.applicableTypes" placeholder="REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST" />
      </el-form-item>
      <el-form-item label="必选">
        <el-switch v-model="form.isRequired" :active-value="1" :inactive-value="0" />
      </el-form-item>
      <el-form-item label="状态">
        <el-switch v-model="form.status" :active-value="1" :inactive-value="0" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="previewVisible" title="SQL 预览结果" width="900px" destroy-on-close append-to-body>
    <div v-if="previewMeta.elapsedMs != null" class="preview-meta">
      耗时 {{ previewMeta.elapsedMs }} ms，共 {{ previewMeta.rowCount }} 行
      <span v-if="previewMeta.truncated">（已截断，仅展示前 50 行）</span>
    </div>
    <el-table v-loading="previewing" :data="previewRows" border stripe max-height="420" empty-text="无数据">
      <el-table-column
        v-for="col in previewColumns"
        :key="col"
        :prop="col"
        :label="col"
        min-width="120"
        show-overflow-tooltip
      />
    </el-table>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, computed, onMounted, watch } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import CrudPage from '@/components/CrudPage.vue'
import { indicatorApi, datasourceApi } from '@/api'

const pageRef = ref()
const queryDefaults = { indicatorType: '' }
const query = reactive({ ...queryDefaults })
const dialogVisible = ref(false)
const formRef = ref()
const saving = ref(false)
const previewing = ref(false)
const previewVisible = ref(false)
const dbLoading = ref(false)
const schemaLoading = ref(false)

const datasourceOptions = ref([])
const datasourceMap = ref({})
const dbTypeMap = ref({})
const databaseOptions = ref([])
const schemaOptions = ref([])

const previewColumns = ref([])
const previewRows = ref([])
const previewMeta = reactive({ rowCount: 0, elapsedMs: null, truncated: false })

const defaultForm = () => ({
  id: null,
  indicatorCode: '',
  indicatorName: '',
  indicatorType: 'A',
  category: '',
  unit: '',
  weight: 0,
  formulaExpr: '',
  formulaDesc: '',
  applicableTypes: 'REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST',
  isRequired: 1,
  versionNo: 1,
  status: 1,
  remark: '',
  datasourceId: null,
  dbCatalog: '',
  dbSchema: '',
  querySql: ''
})
const form = reactive(defaultForm())

const rules = {
  indicatorCode: [{ required: true, message: '请输入编码', trigger: 'blur' }],
  indicatorName: [{ required: true, message: '请输入名称', trigger: 'blur' }],
  indicatorType: [{ required: true, message: '请选择类型', trigger: 'change' }],
  datasourceId: [{
    validator: (_, __, cb) => {
      if (form.indicatorType === 'A' && !form.datasourceId) cb(new Error('请选择数据源'))
      else cb()
    },
    trigger: 'change'
  }],
  dbCatalog: [{
    validator: (_, __, cb) => {
      if (form.indicatorType === 'A' && !form.dbCatalog) cb(new Error('请选择数据库'))
      else cb()
    },
    trigger: 'change'
  }],
  querySql: [{
    validator: (_, __, cb) => {
      if (form.indicatorType === 'A' && !form.querySql?.trim()) cb(new Error('请填写 SQL'))
      else cb()
    },
    trigger: 'blur'
  }]
}

const canPreview = computed(() =>
  form.indicatorType === 'A' && form.datasourceId && form.querySql?.trim()
)

function dbTypeLabel(code) {
  return dbTypeMap.value[code] || code
}

function datasourceName(id) {
  return datasourceMap.value[id] || (id ? `#${id}` : '')
}

async function loadDatasources() {
  const [typesRes, pageRes] = await Promise.all([
    datasourceApi.types(),
    datasourceApi.page({ page: 1, size: 200, status: 1 })
  ])
  const types = typesRes.data || []
  dbTypeMap.value = Object.fromEntries(types.map(t => [t.code, t.label]))
  const records = pageRes.data?.records || pageRes.data || []
  datasourceOptions.value = records.filter(d => d.status === 1)
  datasourceMap.value = Object.fromEntries(records.map(d => [d.id, d.name]))
}

onMounted(loadDatasources)

async function loadDatabaseOptions() {
  if (!form.datasourceId) {
    databaseOptions.value = []
    return
  }
  dbLoading.value = true
  try {
    const res = await datasourceApi.metadata(form.datasourceId, {})
    const data = res.data || {}
    const opts = []
    ;(data.catalogs || []).forEach(c => {
      opts.push({ value: c.name, label: `库 ${c.name}` })
    })
    if (!opts.length) {
      ;(data.schemas || []).forEach(s => {
        opts.push({ value: s.name, label: `模式 ${s.name}` })
      })
    }
    const ds = datasourceOptions.value.find(d => d.id === form.datasourceId)
    if (ds?.databaseName && !opts.find(o => o.value === ds.databaseName)) {
      opts.unshift({ value: ds.databaseName, label: `默认 ${ds.databaseName}` })
    }
    databaseOptions.value = opts
  } catch {
    databaseOptions.value = []
  } finally {
    dbLoading.value = false
  }
}

async function loadSchemaOptions() {
  if (!form.datasourceId || !form.dbCatalog) {
    schemaOptions.value = []
    return
  }
  schemaLoading.value = true
  try {
    const res = await datasourceApi.metadata(form.datasourceId, { catalog: form.dbCatalog })
    const data = res.data || {}
    schemaOptions.value = (data.schemas || []).map(s => s.name)
  } catch {
    schemaOptions.value = []
  } finally {
    schemaLoading.value = false
  }
}

function onDatasourceChange() {
  form.dbCatalog = ''
  form.dbSchema = ''
  loadDatabaseOptions()
}

function onTypeChange() {
  if (form.indicatorType !== 'A') {
    form.datasourceId = null
    form.dbCatalog = ''
    form.dbSchema = ''
    form.querySql = ''
  }
}

function onDialogOpen() {
  if (form.indicatorType === 'A' && form.datasourceId) {
    loadDatabaseOptions()
    if (form.dbCatalog) loadSchemaOptions()
  }
}

async function openDialog(row) {
  Object.assign(form, defaultForm())
  if (row?.id) {
    const res = await indicatorApi.get(row.id)
    const data = res.data || res
    Object.assign(form, {
      id: data.id,
      indicatorCode: data.indicatorCode,
      indicatorName: data.indicatorName,
      indicatorType: data.indicatorType,
      category: data.category || '',
      unit: data.unit || '',
      weight: Number(data.weight) || 0,
      formulaExpr: data.formulaExpr || '',
      formulaDesc: data.formulaDesc || '',
      applicableTypes: data.applicableTypes || '',
      isRequired: data.isRequired ?? 0,
      versionNo: data.versionNo ?? 1,
      status: data.status ?? 1,
      remark: data.remark || '',
      datasourceId: data.datasourceId || null,
      dbCatalog: data.dbCatalog || '',
      dbSchema: data.dbSchema || '',
      querySql: data.querySql || ''
    })
  }
  dialogVisible.value = true
}

async function handleSave() {
  await formRef.value.validate()
  saving.value = true
  try {
    const payload = { ...form }
    if (form.id) {
      await indicatorApi.update(form.id, payload)
    } else {
      await indicatorApi.create(payload)
    }
    ElMessage.success('保存成功')
    dialogVisible.value = false
    pageRef.value?.load()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确定删除指标「${row.indicatorName}」？`, '提示', { type: 'warning' })
  await indicatorApi.remove(row.id)
  ElMessage.success('已删除')
  pageRef.value?.load()
}

function buildPreviewPayload(row) {
  return {
    datasourceId: row?.datasourceId ?? form.datasourceId,
    dbCatalog: row?.dbCatalog ?? form.dbCatalog,
    dbSchema: row?.dbSchema ?? form.dbSchema,
    sql: row?.querySql ?? form.querySql,
    maxRows: 50
  }
}

async function runPreview(payload) {
  previewing.value = true
  previewColumns.value = []
  previewRows.value = []
  try {
    const res = await indicatorApi.sqlPreview(payload)
    const data = res.data || {}
    previewColumns.value = data.columns || []
    previewRows.value = (data.rows || []).map(r => {
      const row = {}
      previewColumns.value.forEach(c => { row[c] = r[c] })
      return row
    })
    previewMeta.rowCount = data.rowCount ?? previewRows.value.length
    previewMeta.elapsedMs = data.elapsedMs
    previewMeta.truncated = !!data.truncated
    previewVisible.value = true
  } finally {
    previewing.value = false
  }
}

async function handlePreview() {
  if (!canPreview.value) {
    ElMessage.warning('请先选择数据源并填写 SQL')
    return
  }
  await runPreview(buildPreviewPayload())
}

async function quickPreview(row) {
  if (!row.datasourceId || !row.querySql) {
    ElMessage.warning('该指标未配置数据源或 SQL')
    return
  }
  await runPreview(buildPreviewPayload(row))
}

watch(() => form.dbCatalog, val => {
  if (val && form.datasourceId) loadSchemaOptions()
})
</script>

<style scoped>
.text-muted { color: #999; }
.sql-editor { font-family: Consolas, Monaco, monospace; font-size: 13px; }
.sql-actions { margin-top: 8px; display: flex; align-items: center; gap: 12px; }
.sql-tip { font-size: 12px; color: #909399; }
.preview-meta { font-size: 13px; color: #666; margin-bottom: 10px; }
</style>
