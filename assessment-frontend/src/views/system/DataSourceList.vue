<template>
  <CrudPage ref="pageRef" title="数据源管理" :fetch-api="datasourceApi.page" :query="query" :query-defaults="queryDefaults">
    <template #toolbar>
      <el-button type="primary" @click="openDialog()">新建</el-button>
    </template>
    <template #filter="{ load, reset }">
      <el-form :inline="true" :model="query">
        <el-form-item label="关键词">
          <el-input v-model="query.keyword" clearable placeholder="名称/主机" style="width:160px" />
        </el-form-item>
        <el-form-item label="类型">
          <el-select v-model="query.dbType" clearable placeholder="全部" style="width:140px">
            <el-option v-for="t in dbTypes" :key="t.code" :label="t.label" :value="t.code" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="name" label="名称" min-width="140" />
    <el-table-column prop="dbType" label="类型" width="120">
      <template #default="{ row }">{{ dbTypeLabel(row.dbType) }}</template>
    </el-table-column>
    <el-table-column label="连接地址" width="220" show-overflow-tooltip>
      <template #default="{ row }">{{ row.host }}:{{ row.port }}{{ row.databaseName ? '/' + row.databaseName : '' }}</template>
    </el-table-column>
    <el-table-column prop="username" label="用户名" width="110" />
    <el-table-column prop="status" label="状态" width="80">
      <template #default="{ row }">
        <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ labelOf(enableStatusMap, row.status) }}</el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="updatedAt" label="更新时间" width="170" />
    <el-table-column label="操作" width="280" fixed="right">
      <template #default="{ row }">
        <el-button type="primary" link @click="handleTest(row)">测试连接</el-button>
        <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
        <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
      </template>
    </el-table-column>
  </CrudPage>

  <el-dialog v-model="dialogVisible" :title="form.id ? '编辑数据源' : '新建数据源'" width="720px" destroy-on-close @closed="onDialogClosed">
    <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
      <el-form-item label="数据源名称" prop="name">
        <el-input v-model="form.name" placeholder="便于识别的名称" />
      </el-form-item>
      <el-form-item label="数据库类型" prop="dbType">
        <div class="db-type-grid">
          <div
            v-for="t in dbTypes"
            :key="t.code"
            class="db-type-card"
            :class="{ active: form.dbType === t.code }"
            @click="selectDbType(t)"
          >
            <div class="db-type-icon" :style="{ background: typeColor(t.code) }">{{ typeAbbr(t.code) }}</div>
            <span class="db-type-label">{{ t.label }}</span>
          </div>
        </div>
      </el-form-item>
      <el-row :gutter="12">
        <el-col :span="14">
          <el-form-item label="主机" prop="host">
            <el-input v-model="form.host" placeholder="IP 或域名" />
          </el-form-item>
        </el-col>
        <el-col :span="10">
          <el-form-item label="端口" prop="port">
            <el-input-number v-model="form.port" :min="1" :max="65535" :controls="false" style="width:100%" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-row :gutter="12">
        <el-col :span="12">
          <el-form-item label="库名/SID">
            <el-input v-model="form.databaseName" placeholder="database / service" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="Schema">
            <el-input v-model="form.schemaName" placeholder="可选，Oracle/金仓等" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-row :gutter="12">
        <el-col :span="12">
          <el-form-item label="用户名" prop="username">
            <el-input v-model="form.username" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="密码" prop="password">
            <el-input v-model="form.password" type="password" show-password placeholder="编辑留空则不改" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-form-item label="JDBC URL">
        <el-input v-model="form.jdbcUrl" placeholder="可选，填写后优先于自动拼接" />
      </el-form-item>
      <el-form-item label="额外参数">
        <el-input v-model="form.extraParams" placeholder="如 characterEncoding=utf8" />
      </el-form-item>
      <el-form-item label="备注">
        <el-input v-model="form.remark" type="textarea" :rows="2" />
      </el-form-item>
      <el-form-item label="状态">
        <el-switch v-model="form.status" :active-value="1" :inactive-value="0" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button :loading="testing" @click="handleTestForm">测试连接</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">保存</el-button>
    </template>
  </el-dialog>

</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import CrudPage from '@/components/CrudPage.vue'
import { datasourceApi } from '@/api'
import { enableStatusMap, labelOf } from '@/utils/dict'

const pageRef = ref()
const dbTypes = ref([])
const dialogVisible = ref(false)
const formRef = ref()
const saving = ref(false)
const testing = ref(false)
const queryDefaults = { keyword: '', dbType: '' }
const query = reactive({ ...queryDefaults })

const TYPE_COLORS = {
  MYSQL: '#00758f',
  ORACLE: '#f80000',
  SQLSERVER: '#cc2927',
  POSTGRESQL: '#336791',
  DM: '#1e4f9c',
  KINGBASE: '#c41230',
  OCEANBASE: '#006aff',
  TIDB: '#e30a34',
  GBASE: '#d40000',
  HBASE: '#333',
  HIVE: '#fdee21'
}

const defaultForm = () => ({
  id: null,
  name: '',
  dbType: 'MYSQL',
  host: '127.0.0.1',
  port: 3306,
  databaseName: '',
  schemaName: '',
  username: '',
  password: '',
  jdbcUrl: '',
  extraParams: '',
  remark: '',
  status: 1
})
const form = reactive(defaultForm())

const rules = {
  name: [{ required: true, message: '请输入名称', trigger: 'blur' }],
  dbType: [{ required: true, message: '请选择类型', trigger: 'change' }],
  host: [{ required: true, message: '请输入主机', trigger: 'blur' }],
  port: [{ required: true, message: '请输入端口', trigger: 'blur' }],
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{
    validator: (_, v, cb) => {
      if (!form.id && !v) cb(new Error('请输入密码'))
      else cb()
    },
    trigger: 'blur'
  }]
}

function dbTypeLabel(code) {
  return dbTypes.value.find(t => t.code === code)?.label || code
}

function typeColor(code) {
  return TYPE_COLORS[code] || '#666'
}

function typeAbbr(code) {
  const map = {
    MYSQL: 'My', ORACLE: 'O', SQLSERVER: 'SS', POSTGRESQL: 'Pg',
    DM: '达', KINGBASE: '金', OCEANBASE: 'OB', TIDB: 'Ti',
    GBASE: 'Gb', HBASE: 'Hb', HIVE: 'Hi'
  }
  return map[code] || code?.slice(0, 2)
}

function selectDbType(t) {
  form.dbType = t.code
  if (!form.id || form.port === defaultForm().port) {
    form.port = t.defaultPort
  }
}

async function loadDbTypes() {
  const res = await datasourceApi.types()
  dbTypes.value = res.data || res || []
}

onMounted(loadDbTypes)

async function openDialog(row) {
  Object.assign(form, defaultForm())
  if (row?.id) {
    const res = await datasourceApi.get(row.id)
    const data = res.data || res
    Object.assign(form, {
      id: data.id,
      name: data.name,
      dbType: data.dbType,
      host: data.host,
      port: data.port,
      databaseName: data.databaseName || '',
      schemaName: data.schemaName || '',
      username: data.username,
      password: '',
      jdbcUrl: data.jdbcUrl || '',
      extraParams: data.extraParams || '',
      remark: data.remark || '',
      status: data.status
    })
  } else {
    const t = dbTypes.value.find(x => x.code === 'MYSQL')
    if (t) selectDbType(t)
  }
  dialogVisible.value = true
}

function onDialogClosed() {
  formRef.value?.resetFields?.()
}

async function handleSave() {
  await formRef.value.validate()
  saving.value = true
  try {
    const payload = { ...form }
    if (form.id) {
      await datasourceApi.update(form.id, payload)
    } else {
      await datasourceApi.create(payload)
    }
    ElMessage.success('保存成功')
    dialogVisible.value = false
    pageRef.value?.load()
  } finally {
    saving.value = false
  }
}

async function handleTest(row) {
  try {
    await datasourceApi.testById(row.id)
    ElMessage.success('连接成功')
  } catch (e) {
    /* request 拦截器已提示 */
  }
}

async function handleTestForm() {
  await formRef.value.validate().catch(() => {})
  testing.value = true
  try {
    await datasourceApi.test({ ...form })
    ElMessage.success('连接成功')
  } finally {
    testing.value = false
  }
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确定删除数据源「${row.name}」？`, '提示', { type: 'warning' })
  await datasourceApi.remove(row.id)
  ElMessage.success('已删除')
  pageRef.value?.load()
}

</script>

<style scoped>
.db-type-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 10px;
  width: 100%;
}
.db-type-card {
  border: 1px solid #e4e7ed;
  border-radius: 8px;
  padding: 10px 8px;
  text-align: center;
  cursor: pointer;
  transition: border-color 0.2s, box-shadow 0.2s;
}
.db-type-card:hover {
  border-color: #409eff;
}
.db-type-card.active {
  border-color: #409eff;
  box-shadow: 0 0 0 1px #409eff;
  background: #ecf5ff;
}
.db-type-icon {
  width: 40px;
  height: 40px;
  margin: 0 auto 6px;
  border-radius: 8px;
  color: #fff;
  font-size: 14px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
}
.db-type-label {
  font-size: 12px;
  color: #333;
}
</style>
