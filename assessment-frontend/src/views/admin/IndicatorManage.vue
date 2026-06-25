<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query" class="filter-form">
      <el-form-item label="指标名称">
        <el-input v-model="query.keyword" clearable placeholder="名称" style="width:200px" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" @click="loadTree">查询</el-button>
        <el-button @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>
    <div class="toolbar toolbar-right">
      <el-button type="primary" @click="openDialog('L1')">新建一级指标</el-button>
      <el-button type="primary" :disabled="!selectedL1" @click="openDialog('L2', selectedL1)">新建二级指标</el-button>
      <el-button @click="toggleExpand">{{ expandAll ? '折叠全部' : '展开全部' }}</el-button>
    </div>
    <ListTable
      ref="tableRef"
      v-loading="loading"
      :data="treeData"
      row-key="rowKey"
      border
      stripe
      :default-expand-all="expandAll"
      :tree-props="{ children: 'children' }"
      highlight-current-row
      @current-change="onCurrentChange"
    >
      <el-table-column prop="indicatorName" label="指标名称" min-width="240" show-overflow-tooltip />
      <el-table-column prop="levelLabel" label="级别" width="90" align="center" />
      <el-table-column prop="dataSourceLabel" label="数据来源" width="100" align="center" />
      <el-table-column prop="status" label="状态" width="80" align="center">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'info'" size="small">
            {{ row.status === 1 ? '启用' : '停用' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="160" fixed="right">
        <template #default="{ row }">
          <el-button type="primary" link @click="openDialog(row.level, row.parentL1, row)">编辑</el-button>
          <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
        </template>
      </el-table-column>
    </ListTable>
  </el-card>

  <el-dialog v-model="dialogVisible" :title="dialogTitle" width="520px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
      <el-form-item label="指标名称" prop="indicatorName">
        <el-input v-model="form.indicatorName" maxlength="128" />
      </el-form-item>
      <el-form-item v-if="form.level === 'L2'" label="数据来源" prop="dataSourceType">
        <el-select v-model="form.dataSourceType" style="width:100%">
          <el-option label="系统" value="SYSTEM" />
          <el-option label="人工" value="MANUAL" />
        </el-select>
      </el-form-item>
      <el-form-item label="状态">
        <el-switch v-model="form.status" :active-value="1" :inactive-value="0" />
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
import { ref, reactive, computed, nextTick } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import ListTable from '@/components/ListTable.vue'
import { indicatorL1Api, indicatorL2Api } from '@/api'
import { compareIndicatorCode } from '@/utils/indicatorCode'

const loading = ref(false)
const saving = ref(false)
const treeData = ref([])
const selectedL1 = ref(null)
const dialogVisible = ref(false)
const formRef = ref()
const tableRef = ref()
const expandAll = ref(true)
const query = reactive({ keyword: '' })

const form = reactive({
  id: null,
  level: 'L1',
  l1Id: null,
  indicatorCode: '',
  indicatorName: '',
  dataSourceType: 'MANUAL',
  sortOrder: 0,
  status: 1,
  remark: ''
})

const rules = {
  indicatorName: [{ required: true, message: '请输入指标名称', trigger: 'blur' }],
  dataSourceType: [{ required: true, message: '请选择数据来源', trigger: 'change' }]
}

const dialogTitle = computed(() => {
  if (form.id) return form.level === 'L1' ? '编辑一级指标' : '编辑二级指标'
  return form.level === 'L1' ? '新建一级指标' : '新建二级指标'
})

function mapDataSource(row) {
  const t = row.reportTemplate || row.dataSourceType
  if (t === 'SYSTEM' || t === 'DATA_COUNT' || t === 'PERCENT_SCORE') return '系统'
  return '人工'
}

function toDataSourceType(val) {
  return val === 'SYSTEM' ? 'DATA_COUNT' : 'MANUAL'
}

async function loadTree() {
  loading.value = true
  try {
    const [l1Res, l2Res] = await Promise.all([
      indicatorL1Api.page({ page: 1, size: 500, indicatorName: query.keyword || undefined }),
      indicatorL2Api.page({ page: 1, size: 2000, indicatorName: query.keyword || undefined })
    ])
    const l1List = (l1Res.data?.records || []).slice().sort((a, b) => compareIndicatorCode(a.indicatorCode, b.indicatorCode))
    const l2List = (l2Res.data?.records || []).slice().sort((a, b) => compareIndicatorCode(a.indicatorCode, b.indicatorCode))
    const kw = (query.keyword || '').trim().toLowerCase()
    treeData.value = l1List.map(l1 => {
      let children = l2List.filter(l2 => l2.l1Id === l1.id).map(l2 => ({
        rowKey: `L2-${l2.id}`,
        id: l2.id,
        level: 'L2',
        parentL1: l1,
        indicatorCode: l2.indicatorCode,
        indicatorName: l2.indicatorName,
        levelLabel: '二级',
        dataSourceLabel: mapDataSource(l2),
        reportTemplate: l2.reportTemplate,
        sortOrder: l2.sortOrder,
        status: l2.status,
        remark: l2.remark,
        l1Id: l1.id
      }))
      if (kw && !l1.indicatorName?.toLowerCase().includes(kw) && !l1.indicatorCode?.toLowerCase().includes(kw)) {
        children = children.filter(c =>
          c.indicatorName?.toLowerCase().includes(kw) || c.indicatorCode?.toLowerCase().includes(kw))
      }
      if (kw && !children.length && !l1.indicatorName?.toLowerCase().includes(kw) && !l1.indicatorCode?.toLowerCase().includes(kw)) {
        return null
      }
      return {
        rowKey: `L1-${l1.id}`,
        id: l1.id,
        level: 'L1',
        indicatorCode: l1.indicatorCode,
        indicatorName: l1.indicatorName,
        levelLabel: '一级',
        dataSourceLabel: '-',
        sortOrder: l1.sortOrder,
        status: l1.status,
        remark: l1.remark,
        children
      }
    }).filter(Boolean)
  } finally {
    loading.value = false
  }
}

function toggleExpand() {
  expandAll.value = !expandAll.value
  nextTick(() => {
    const toggle = (rows, expanded) => {
      rows.forEach(row => {
        tableRef.value?.toggleRowExpansion?.(row, expanded)
        if (row.children?.length) toggle(row.children, expanded)
      })
    }
    toggle(treeData.value, expandAll.value)
  })
}

function resetQuery() {
  query.keyword = ''
  loadTree()
}

function onCurrentChange(row) {
  selectedL1.value = row?.level === 'L1' ? row : row?.parentL1 || null
}

function openDialog(level, parentL1, row) {
  Object.assign(form, {
    id: null,
    level,
    l1Id: parentL1?.id || null,
    indicatorCode: '',
    indicatorName: '',
    dataSourceType: 'MANUAL',
    sortOrder: 0,
    status: 1,
    remark: ''
  })
  if (row) {
    Object.assign(form, {
      id: row.id,
      level: row.level,
      l1Id: row.l1Id || row.id,
      indicatorCode: row.indicatorCode,
      indicatorName: row.indicatorName,
      dataSourceType: row.reportTemplate === 'DATA_COUNT' || row.reportTemplate === 'PERCENT_SCORE' ? 'SYSTEM' : 'MANUAL',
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
    if (form.level === 'L1') {
      const payload = {
        indicatorName: form.indicatorName,
        sortOrder: form.sortOrder,
        status: form.status,
        remark: form.remark
      }
      if (form.id) payload.indicatorCode = form.indicatorCode
      if (form.id) await indicatorL1Api.update(form.id, payload)
      else await indicatorL1Api.create(payload)
    } else {
      const payload = {
        l1Id: form.l1Id,
        indicatorName: form.indicatorName,
        reportTemplate: toDataSourceType(form.dataSourceType),
        sortOrder: form.sortOrder,
        status: form.status,
        remark: form.remark,
        score: 0
      }
      if (form.id) payload.indicatorCode = form.indicatorCode
      if (form.id) await indicatorL2Api.update(form.id, payload)
      else await indicatorL2Api.create(payload)
    }
    ElMessage.success('已保存')
    dialogVisible.value = false
    loadTree()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确定删除「${row.indicatorName}」？`, '提示', { type: 'warning' })
  if (row.level === 'L1') await indicatorL1Api.remove(row.id)
  else await indicatorL2Api.remove(row.id)
  ElMessage.success('已删除')
  loadTree()
}

loadTree()
</script>

<style scoped>
.filter-form { margin-bottom: 8px; }
.toolbar { margin-bottom: 12px; display: flex; gap: 8px; flex-wrap: wrap; }
.toolbar-right { justify-content: flex-end; }
</style>
