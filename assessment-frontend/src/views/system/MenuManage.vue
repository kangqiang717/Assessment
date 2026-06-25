<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query" class="filter-form">
      <el-form-item label="菜单名称">
        <el-input v-model="query.permName" clearable placeholder="请输入菜单名称" style="width:180px" />
      </el-form-item>
      <el-form-item label="可见">
        <el-select v-model="query.status" clearable placeholder="全部" style="width:120px">
          <el-option label="全部" :value="undefined" />
          <el-option label="显示" :value="1" />
          <el-option label="隐藏" :value="0" />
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
      <el-button type="warning" @click="syncMenus">同步系统菜单</el-button>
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
      <el-table-column prop="permName" label="菜单名称" min-width="180" show-overflow-tooltip />
      <el-table-column prop="permType" label="类型" width="90" align="center">
        <template #default="{ row }">
          <el-tag :type="row.permType === 'DIR' ? 'primary' : 'success'" size="small">
            {{ labelOf(permTypeMap, row.permType) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="path" label="路由地址" min-width="160" show-overflow-tooltip>
        <template #default="{ row }">{{ row.path && row.path !== '#' ? row.path : '-' }}</template>
      </el-table-column>
      <el-table-column prop="permCode" label="权限标识" width="160" show-overflow-tooltip />
      <el-table-column prop="sortOrder" label="排序" width="70" align="center" />
      <el-table-column prop="status" label="可见" width="100" align="center">
        <template #default="{ row }">
          <el-switch
            :model-value="row.status === 1"
            inline-prompt
            active-text="显示"
            inactive-text="隐藏"
            @change="val => toggleVisible(row, val)"
          />
        </template>
      </el-table-column>
      <el-table-column label="操作" width="200" fixed="right">
        <template #default="{ row }">
          <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
          <el-button type="primary" link @click="openDialog(null, row)">新增子项</el-button>
          <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
        </template>
      </el-table-column>
    </ListTable>
  </el-card>

  <el-dialog v-model="dialogVisible" :title="dialogTitle" width="560px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
      <el-form-item label="上级菜单">
        <el-tree-select
          v-model="form.parentId"
          :data="parentTree"
          :props="{ label: 'permName', value: 'id', children: 'children' }"
          check-strictly
          clearable
          placeholder="根目录"
          style="width:100%"
        />
      </el-form-item>
      <el-form-item label="菜单类型" prop="permType">
        <el-radio-group v-model="form.permType">
          <el-radio v-for="(v, k) in permTypeMap" :key="k" :label="k">{{ v }}</el-radio>
        </el-radio-group>
      </el-form-item>
      <el-form-item label="菜单名称" prop="permName">
        <el-input v-model="form.permName" maxlength="64" />
      </el-form-item>
      <el-form-item label="权限标识" prop="permCode">
        <el-input v-model="form.permCode" maxlength="64" :disabled="!!form.id" placeholder="如 system:user" />
      </el-form-item>
      <el-form-item label="路由地址">
        <el-input v-model="form.path" :placeholder="form.permType === 'DIR' ? '目录可填 #' : '/system/users'" />
      </el-form-item>
      <el-form-item label="图标">
        <el-input v-model="form.icon" placeholder="Element Plus 图标名，可选" />
      </el-form-item>
      <el-form-item label="排序">
        <el-input-number v-model="form.sortOrder" :min="0" />
      </el-form-item>
      <el-form-item label="可见">
        <el-radio-group v-model="form.status">
          <el-radio :label="1">显示</el-radio>
          <el-radio :label="0">隐藏</el-radio>
        </el-radio-group>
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
import { menuApi } from '@/api'
import { permTypeMap, labelOf } from '@/utils/dict'

const loading = ref(false)
const saving = ref(false)
const treeData = ref([])
const parentTree = ref([])
const tableRef = ref()
const formRef = ref()
const dialogVisible = ref(false)
const selectedRow = ref(null)
const expandAll = ref(true)

const query = reactive({ permName: '', status: undefined })

const defaultForm = () => ({
  id: null,
  parentId: 0,
  permName: '',
  permCode: '',
  permType: 'MENU',
  path: '',
  icon: '',
  sortOrder: 0,
  status: 1
})
const form = reactive(defaultForm())

const rules = {
  permName: [{ required: true, message: '请输入菜单名称', trigger: 'blur' }],
  permCode: [{ required: true, message: '请输入权限标识', trigger: 'blur' }],
  permType: [{ required: true, message: '请选择类型', trigger: 'change' }]
}

const dialogTitle = computed(() => {
  if (form.id) return '修改菜单'
  return form.parentId ? '新增子菜单' : '新增菜单'
})

async function loadTree() {
  loading.value = true
  try {
    const params = {}
    if (query.permName) params.permName = query.permName
    if (query.status === 0 || query.status === 1) params.status = query.status
    const res = await menuApi.tree(params)
    treeData.value = res.data || []
  } finally {
    loading.value = false
  }
}

async function loadParentTree() {
  const res = await menuApi.tree()
  parentTree.value = [{ id: 0, permName: '根目录', children: res.data || [] }]
}

function resetQuery() {
  query.permName = ''
  query.status = undefined
  loadTree()
}

function openDialog(row, parentRow) {
  Object.assign(form, defaultForm())
  if (row) {
    Object.assign(form, {
      id: row.id,
      parentId: row.parentId ?? 0,
      permName: row.permName,
      permCode: row.permCode,
      permType: row.permType || 'MENU',
      path: row.path === '#' ? '' : (row.path || ''),
      icon: row.icon || '',
      sortOrder: row.sortOrder ?? 0,
      status: row.status ?? 1
    })
  } else if (parentRow) {
    form.parentId = parentRow.id
    form.permType = 'MENU'
  }
  dialogVisible.value = true
}

async function handleSave() {
  await formRef.value?.validate()
  saving.value = true
  try {
    const payload = {
      ...form,
      parentId: form.parentId || 0,
      path: form.permType === 'DIR' && !form.path ? '#' : form.path,
      status: form.status === 0 ? 0 : 1
    }
    if (form.id) {
      await menuApi.update(form.id, payload)
      ElMessage.success('已更新')
    } else {
      await menuApi.create(payload)
      ElMessage.success('已创建')
    }
    dialogVisible.value = false
    await loadTree()
    await loadParentTree()
  } finally {
    saving.value = false
  }
}

async function toggleVisible(row, visible) {
  const status = visible ? 1 : 0
  await menuApi.update(row.id, {
    parentId: row.parentId ?? 0,
    permName: row.permName,
    permCode: row.permCode,
    permType: row.permType,
    path: row.path,
    icon: row.icon,
    sortOrder: row.sortOrder ?? 0,
    status
  })
  row.status = status
  ElMessage.success(visible ? '已设为显示' : '已设为隐藏')
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确定删除菜单「${row.permName}」？`, '提示', { type: 'warning' })
  await menuApi.remove(row.id)
  ElMessage.success('已删除')
  selectedRow.value = null
  await loadTree()
  await loadParentTree()
}

async function syncMenus() {
  await ElMessageBox.confirm(
    '将把菜单数据与系统侧边栏定义对齐，并清理已废弃菜单项。是否继续？',
    '同步系统菜单',
    { type: 'warning' }
  )
  loading.value = true
  try {
    const res = await menuApi.syncFromLayout()
    ElMessage.success(`已同步 ${res.data} 项菜单`)
    await Promise.all([loadTree(), loadParentTree()])
  } finally {
    loading.value = false
  }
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
