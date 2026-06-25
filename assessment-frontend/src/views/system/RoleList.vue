<template>
  <CrudPage ref="pageRef" title="角色管理" :fetch-api="roleApi.page" :query="query" :query-defaults="queryDefaults">
    <template #toolbar>
      <el-button type="primary" @click="openDialog()">新建</el-button>
    </template>
    <template #filter="{ load, reset }">
      <el-form :inline="true" :model="query">
        <el-form-item label="关键词">
          <el-input v-model="query.keyword" clearable placeholder="名称/编码" style="width:160px" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="roleName" label="角色名称" width="140" />
    <el-table-column prop="roleCode" label="角色编码" width="140" />
    <el-table-column prop="description" label="描述" min-width="200" show-overflow-tooltip />
    <el-table-column prop="sortOrder" label="排序" width="70" align="center" />
    <el-table-column prop="status" label="状态" width="80">
      <template #default="{ row }">
        <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ labelOf(enableStatusMap, row.status) }}</el-tag>
      </template>
    </el-table-column>
    <el-table-column label="操作" width="280" fixed="right">
      <template #default="{ row }">
        <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
        <el-button type="primary" link @click="openPermAuth(row)">授权</el-button>
        <el-button type="primary" link @click="openAssign(row)">分配用户</el-button>
        <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
      </template>
    </el-table-column>
  </CrudPage>

  <el-dialog v-model="dialogVisible" :title="form.id ? '编辑角色' : '新建角色'" width="480px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
      <el-form-item label="角色名称" prop="roleName">
        <el-input v-model="form.roleName" />
      </el-form-item>
      <el-form-item label="角色编码" prop="roleCode">
        <el-input v-model="form.roleCode" :disabled="!!form.id" placeholder="如 SYSTEM_ADMIN" />
      </el-form-item>
      <el-form-item label="描述">
        <el-input v-model="form.description" type="textarea" :rows="2" />
      </el-form-item>
      <el-form-item label="排序">
        <el-input-number v-model="form.sortOrder" :min="0" />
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

  <el-dialog v-model="permVisible" title="菜单授权" width="480px" destroy-on-close>
    <p class="auth-user">角色：{{ permRole?.roleName }}</p>
    <el-tree
      ref="permTreeRef"
      v-loading="permLoading"
      :data="menuTree"
      node-key="id"
      show-checkbox
      default-expand-all
      :props="{ label: 'permName', children: 'children' }"
    />
    <template #footer>
      <el-button @click="permVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="savePermAuth">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="assignVisible" title="分配用户" width="520px" destroy-on-close>
    <p class="auth-user">角色：{{ assignRole?.roleName }}</p>
    <el-select v-model="assignUserIds" multiple filterable style="width:100%" placeholder="选择用户">
      <el-option v-for="u in allUsers" :key="u.id" :label="`${u.realName}（${u.username}）`" :value="u.id" />
    </el-select>
    <template #footer>
      <el-button @click="assignVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="saveAssign">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import CrudPage from '@/components/CrudPage.vue'
import { roleApi, userApi, menuApi } from '@/api'
import { enableStatusMap, labelOf } from '@/utils/dict'

const pageRef = ref()
const allUsers = ref([])
const dialogVisible = ref(false)
const assignVisible = ref(false)
const permVisible = ref(false)
const permLoading = ref(false)
const permTreeRef = ref()
const menuTree = ref([])
const permRole = ref(null)
const formRef = ref()
const saving = ref(false)
const assignRole = ref(null)
const assignUserIds = ref([])

const queryDefaults = { keyword: '' }
const query = reactive({ ...queryDefaults })

const defaultForm = () => ({
  id: null,
  roleName: '',
  roleCode: '',
  description: '',
  sortOrder: 0,
  status: 1
})
const form = reactive(defaultForm())

const rules = {
  roleName: [{ required: true, message: '请输入角色名称', trigger: 'blur' }],
  roleCode: [{ required: true, message: '请输入角色编码', trigger: 'blur' }]
}

async function loadUsers() {
  const res = await userApi.page({ page: 1, size: 500 })
  allUsers.value = res.data?.records || []
}

function openDialog(row) {
  Object.assign(form, defaultForm())
  if (row) Object.assign(form, row)
  dialogVisible.value = true
}

async function loadMenuTree() {
  const res = await menuApi.tree()
  menuTree.value = res.data || []
}

async function openPermAuth(row) {
  permRole.value = row
  permVisible.value = true
  permLoading.value = true
  try {
    if (!menuTree.value.length) await loadMenuTree()
    const res = await roleApi.permissionIds(row.id)
    const checked = res.data || []
    permTreeRef.value?.setCheckedKeys(checked)
  } finally {
    permLoading.value = false
  }
}

async function savePermAuth() {
  saving.value = true
  try {
    const checked = permTreeRef.value?.getCheckedKeys(false) || []
    const half = permTreeRef.value?.getHalfCheckedKeys() || []
    const ids = [...new Set([...checked, ...half])]
    await roleApi.assignPermissions(permRole.value.id, ids)
    ElMessage.success('菜单授权已保存')
    permVisible.value = false
  } finally {
    saving.value = false
  }
}

async function openAssign(row) {
  assignRole.value = row
  const res = await roleApi.userIds(row.id)
  assignUserIds.value = res.data || []
  assignVisible.value = true
}

async function handleSave() {
  await formRef.value?.validate()
  saving.value = true
  try {
    if (form.id) {
      await roleApi.update(form.id, { ...form })
    } else {
      await roleApi.create({ ...form })
    }
    ElMessage.success('已保存')
    dialogVisible.value = false
    pageRef.value?.load()
  } finally {
    saving.value = false
  }
}

async function saveAssign() {
  saving.value = true
  try {
    await roleApi.assignUsers(assignRole.value.id, assignUserIds.value)
    ElMessage.success('用户分配已保存')
    assignVisible.value = false
  } finally {
    saving.value = false
  }
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确定删除角色「${row.roleName}」？`, '提示', { type: 'warning' })
  await roleApi.remove(row.id)
  ElMessage.success('已删除')
  pageRef.value?.load()
}

onMounted(() => {
  loadUsers()
  loadMenuTree()
})
</script>

<style scoped>
.auth-user { margin-bottom: 12px; color: #606266; }
</style>
