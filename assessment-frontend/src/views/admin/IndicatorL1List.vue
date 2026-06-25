<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query" class="filter-form">
      <el-form-item label="一级指标">
        <el-input v-model="query.indicatorName" clearable placeholder="名称或代码" style="width:200px" />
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
      <el-table-column prop="indicatorCode" label="一级指标代码" width="130" />
      <el-table-column prop="indicatorName" label="一级指标名称" min-width="200" show-overflow-tooltip />
      <el-table-column prop="sortOrder" label="排序" width="80" align="center" />
      <el-table-column prop="status" label="状态" width="80" align="center">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'info'" size="small">
            {{ row.status === 1 ? '启用' : '停用' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="150" fixed="right">
        <template #default="{ row }">
          <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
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

  <el-dialog v-model="dialogVisible" :title="form.id ? '修改一级指标' : '添加一级指标'" width="520px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="120px">
      <el-form-item label="一级指标代码" prop="indicatorCode">
        <el-input v-model="form.indicatorCode" maxlength="64" :disabled="!!form.id" placeholder="如 1" />
      </el-form-item>
      <el-form-item label="一级指标名称" prop="indicatorName">
        <el-input v-model="form.indicatorName" maxlength="128" />
      </el-form-item>
      <el-form-item label="指标术语">
        <el-input v-model="form.terminology" type="textarea" :rows="3" maxlength="2000" show-word-limit />
      </el-form-item>
      <el-form-item label="排序" prop="sortOrder">
        <el-input-number v-model="form.sortOrder" :min="0" :max="99999" style="width:100%" />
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
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import ListTable from '@/components/ListTable.vue'
import { indicatorL1Api } from '@/api'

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

const query = reactive({ indicatorName: '' })

const defaultForm = () => ({
  id: null,
  indicatorCode: '',
  indicatorName: '',
  terminology: '',
  sortOrder: 100,
  status: 1,
  remark: ''
})
const form = reactive(defaultForm())

const rules = {
  indicatorCode: [{ required: true, message: '请输入一级指标代码', trigger: 'blur' }],
  indicatorName: [{ required: true, message: '请输入一级指标名称', trigger: 'blur' }],
  sortOrder: [{ required: true, message: '请输入排序', trigger: 'change' }]
}

async function loadData() {
  loading.value = true
  try {
    const res = await indicatorL1Api.page({
      page: page.value,
      size: size.value,
      indicatorName: query.indicatorName || undefined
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
  page.value = 1
  loadData()
}

function openDialog(row) {
  Object.assign(form, defaultForm())
  if (row) {
    Object.assign(form, {
      id: row.id,
      indicatorCode: row.indicatorCode,
      indicatorName: row.indicatorName,
      terminology: row.terminology || '',
      sortOrder: row.sortOrder ?? 0,
      status: row.status ?? 1,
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
      await indicatorL1Api.update(form.id, payload)
      ElMessage.success('已更新')
    } else {
      await indicatorL1Api.create(payload)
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
  await ElMessageBox.confirm(`确定删除一级指标「${row.indicatorName}」？`, '提示', { type: 'warning' })
  await indicatorL1Api.remove(row.id)
  ElMessage.success('已删除')
  selectedRow.value = null
  loadData()
}

async function handleExport() {
  await indicatorL1Api.exportExcel({ indicatorName: query.indicatorName || undefined })
}

onMounted(loadData)
</script>

<style scoped>
.filter-form { margin-bottom: 8px; }
.toolbar { margin-bottom: 12px; display: flex; gap: 8px; flex-wrap: wrap; }
.pager { margin-top: 16px; justify-content: flex-end; }
</style>
