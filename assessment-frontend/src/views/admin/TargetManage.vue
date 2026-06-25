<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query" class="filter-form">
      <el-form-item label="对象名称">
        <el-input v-model="query.targetName" clearable placeholder="请输入对象名称" style="width:180px" />
      </el-form-item>
      <el-form-item label="对象状态">
        <el-select v-model="query.status" clearable placeholder="所有" style="width:120px">
          <el-option label="所有" :value="null" />
          <el-option v-for="(v, k) in targetStatusMap" :key="k" :label="v" :value="Number(k)" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" :icon="Search" @click="loadTree">搜索</el-button>
        <el-button :icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <div class="toolbar">
      <el-button type="primary" :icon="Plus" @click="openDialog()">新增</el-button>
      <el-button type="success" :icon="Edit" :disabled="!selectedRow" @click="openDialog(selectedRow)">修改</el-button>
      <el-button type="info" @click="toggleExpand">{{ expandAll ? '折叠' : '展开' }}</el-button>
    </div>

    <ListTable
      ref="tableRef"
      v-loading="loading"
      :data="treeData"
      row-key="id"
      border
      stripe
      highlight-current-row
      :default-expand-all="expandAll"
      :tree-props="{ children: 'children' }"
      @current-change="row => (selectedRow = row)"
    >
      <el-table-column prop="targetName" label="对象名称" min-width="220" show-overflow-tooltip />
      <el-table-column prop="sortOrder" label="排序" width="80" align="center" />
      <el-table-column prop="status" label="状态" width="90" align="center">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'danger'" size="small">
            {{ labelOf(targetStatusMap, row.status) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="createdAt" label="创建时间" width="170" />
      <el-table-column label="操作" width="220" fixed="right">
        <template #default="{ row }">
          <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
          <el-button type="primary" link @click="openDialog(null, row)">新增</el-button>
          <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
        </template>
      </el-table-column>
    </ListTable>
  </el-card>

  <el-dialog v-model="dialogVisible" :title="dialogTitle" width="520px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
      <el-form-item label="上级对象">
        <el-tree-select
          v-model="form.parentId"
          :data="parentTree"
          :props="{ label: 'targetName', value: 'id', children: 'children' }"
          check-strictly
          clearable
          placeholder="根节点"
          style="width:100%"
        />
      </el-form-item>
      <el-form-item label="对象编码" prop="targetCode">
        <el-input v-model="form.targetCode" maxlength="64" :disabled="!!form.id" placeholder="如 TARGET_DIRECT" />
      </el-form-item>
      <el-form-item label="对象名称" prop="targetName">
        <el-input v-model="form.targetName" maxlength="128" />
      </el-form-item>
      <el-form-item label="排序">
        <el-input-number v-model="form.sortOrder" :min="0" :max="99999" />
      </el-form-item>
      <el-form-item label="状态">
        <el-radio-group v-model="form.status">
          <el-radio v-for="(v, k) in targetStatusMap" :key="k" :label="Number(k)">{{ v }}</el-radio>
        </el-radio-group>
      </el-form-item>
      <el-form-item label="备注">
        <el-input v-model="form.remark" type="textarea" :rows="2" maxlength="512" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">确定</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, computed, onMounted, nextTick } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Edit, Search, Refresh } from '@element-plus/icons-vue'
import ListTable from '@/components/ListTable.vue'
import { targetApi } from '@/api'
import { targetStatusMap, labelOf } from '@/utils/dict'

const loading = ref(false)
const saving = ref(false)
const treeData = ref([])
const parentTree = ref([])
const tableRef = ref()
const formRef = ref()
const dialogVisible = ref(false)
const selectedRow = ref(null)
const expandAll = ref(true)

const query = reactive({ targetName: '', status: null })

const defaultForm = () => ({
  id: null,
  parentId: 0,
  targetCode: '',
  targetName: '',
  sortOrder: 0,
  status: 1,
  remark: ''
})
const form = reactive(defaultForm())

const rules = {
  targetCode: [{ required: true, message: '请输入对象编码', trigger: 'blur' }],
  targetName: [{ required: true, message: '请输入对象名称', trigger: 'blur' }]
}

const dialogTitle = computed(() => {
  if (form.id) return '修改考核对象'
  return form.parentId ? '新增子对象' : '新增考核对象'
})

async function loadTree() {
  loading.value = true
  try {
    const params = {}
    if (query.targetName) params.targetName = query.targetName
    if (query.status !== null && query.status !== '') params.status = query.status
    const res = await targetApi.tree(params)
    treeData.value = res.data || []
  } finally {
    loading.value = false
  }
}

async function loadParentTree() {
  const res = await targetApi.tree()
  parentTree.value = [{ id: 0, targetName: '根节点', children: res.data || [] }]
}

function resetQuery() {
  query.targetName = ''
  query.status = null
  loadTree()
}

function openDialog(row, parentRow) {
  Object.assign(form, defaultForm())
  if (row) {
    Object.assign(form, {
      id: row.id,
      parentId: row.parentId ?? 0,
      targetCode: row.targetCode,
      targetName: row.targetName,
      sortOrder: row.sortOrder ?? 0,
      status: row.status ?? 1,
      remark: row.remark || ''
    })
  } else if (parentRow) {
    form.parentId = parentRow.id
  }
  dialogVisible.value = true
}

async function handleSave() {
  await formRef.value?.validate()
  saving.value = true
  try {
    const payload = { ...form, parentId: form.parentId || 0 }
    if (form.id) {
      await targetApi.update(form.id, payload)
      ElMessage.success('已更新')
    } else {
      await targetApi.create(payload)
      ElMessage.success('已创建')
    }
    dialogVisible.value = false
    await loadTree()
    await loadParentTree()
  } finally {
    saving.value = false
  }
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确定删除「${row.targetName}」？`, '提示', { type: 'warning' })
  await targetApi.remove(row.id)
  ElMessage.success('已删除')
  selectedRow.value = null
  await loadTree()
  await loadParentTree()
}

function toggleExpand() {
  expandAll.value = !expandAll.value
  nextTick(() => {
    const toggle = (rows, expanded) => {
      rows.forEach(row => {
        tableRef.value?.toggleRowExpansion(row, expanded)
        if (row.children?.length) toggle(row.children, expanded)
      })
    }
    toggle(treeData.value, expandAll.value)
  })
}

onMounted(async () => {
  await Promise.all([loadTree(), loadParentTree()])
})
</script>

<style scoped>
.filter-form { margin-bottom: 8px; }
.toolbar { margin-bottom: 12px; display: flex; gap: 8px; }
</style>
