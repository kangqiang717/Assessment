<template>
  <CrudPage ref="pageRef" title="用户管理" :fetch-api="userApi.page" :query="query" :query-defaults="queryDefaults">
    <template #toolbar>
      <el-button type="primary" @click="openDialog()">新建</el-button>
    </template>
    <template #filter="{ load, reset }">
      <el-form :inline="true" :model="query">
        <el-form-item label="组织机构">
          <el-tree-select
            v-model="query.orgId"
            :data="orgTree"
            :props="{ label: 'orgName', value: 'id', children: 'children' }"
            check-strictly
            clearable
            placeholder="全部"
            style="width:180px"
          />
        </el-form-item>
        <el-form-item label="关键词">
          <el-input v-model="query.keyword" clearable placeholder="账号/姓名" style="width:160px" />
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.status" clearable placeholder="全部" style="width:100px">
            <el-option v-for="(v, k) in enableStatusMap" :key="k" :label="v" :value="Number(k)" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </template>
    <el-table-column prop="username" label="用户账号" width="130" />
    <el-table-column prop="realName" label="姓名" width="100" />
    <el-table-column prop="orgName" label="组织机构" width="120" />
    <el-table-column prop="position" label="职位" width="100" />
    <el-table-column prop="roleNames" label="角色" min-width="140">
      <template #default="{ row }">{{ (row.roleNames || []).join('、') || '-' }}</template>
    </el-table-column>
    <el-table-column prop="status" label="状态" width="80">
      <template #default="{ row }">
        <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ labelOf(enableStatusMap, row.status) }}</el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="createdAt" label="创建时间" width="170" />
    <el-table-column label="操作" width="280" fixed="right">
      <template #default="{ row }">
        <el-button type="primary" link @click="openDialog(row)">编辑</el-button>
        <el-button type="primary" link @click="openAuth(row)">授权</el-button>
        <el-button type="primary" link @click="handleResetPwd(row)">重置密码</el-button>
        <el-button v-if="row.status === 1" type="warning" link @click="toggleStatus(row, 0)">停用</el-button>
        <el-button v-else type="success" link @click="toggleStatus(row, 1)">启用</el-button>
        <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
      </template>
    </el-table-column>
  </CrudPage>

  <el-dialog v-model="dialogVisible" :title="form.id ? '编辑用户' : '新建用户'" width="520px" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
      <el-form-item label="用户账号" prop="username">
        <el-input v-model="form.username" :disabled="!!form.id" placeholder="不含中文" />
      </el-form-item>
      <el-form-item label="姓名" prop="realName">
        <el-input v-model="form.realName" />
      </el-form-item>
      <el-form-item label="组织机构" prop="orgId">
        <el-tree-select
          v-model="form.orgId"
          :data="orgTree"
          :props="{ label: 'orgName', value: 'id', children: 'children' }"
          check-strictly
          style="width:100%"
        />
      </el-form-item>
      <el-form-item label="手机号" prop="phone">
        <el-input v-model="form.phone" maxlength="11" />
      </el-form-item>
      <el-form-item label="邮箱" prop="email">
        <el-input v-model="form.email" />
      </el-form-item>
      <el-form-item label="职位">
        <el-input v-model="form.position" />
      </el-form-item>
      <el-form-item label="是否启用">
        <el-switch v-model="form.status" :active-value="1" :inactive-value="0" />
      </el-form-item>
      <el-form-item v-if="!form.id" label="初始密码">
        <span class="hint">Qaz@123#</span>
      </el-form-item>
      <el-form-item label="角色">
        <el-select v-model="form.roleIds" multiple style="width:100%">
          <el-option v-for="r in roleList" :key="r.id" :label="r.roleName" :value="r.id" />
        </el-select>
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="handleSave">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="authVisible" title="用户授权" width="420px" destroy-on-close>
    <p class="auth-user">用户：{{ authUser?.realName }}（{{ authUser?.username }}）</p>
    <el-select v-model="authRoleIds" multiple style="width:100%">
      <el-option v-for="r in roleList" :key="r.id" :label="r.roleName" :value="r.id" />
    </el-select>
    <template #footer>
      <el-button @click="authVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="saveAuth">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import CrudPage from '@/components/CrudPage.vue'
import { userApi, roleApi, orgApi } from '@/api'
import { enableStatusMap, labelOf } from '@/utils/dict'
import { phoneRule, emailRule } from '@/utils/validators'

const pageRef = ref()
const orgTree = ref([])
const roleList = ref([])
const dialogVisible = ref(false)
const authVisible = ref(false)
const formRef = ref()
const saving = ref(false)
const authUser = ref(null)
const authRoleIds = ref([])

const queryDefaults = { orgId: null, status: null, keyword: '' }
const query = reactive({ ...queryDefaults })

const defaultForm = () => ({
  id: null,
  username: '',
  realName: '',
  phone: '',
  email: '',
  orgId: null,
  position: '',
  status: 1,
  roleIds: []
})
const form = reactive(defaultForm())

const rules = {
  username: [
    { required: true, message: '请输入用户账号', trigger: 'blur' },
    { pattern: /^[a-zA-Z0-9_@.\-]+$/, message: '用户名不能包含中文', trigger: 'blur' }
  ],
  realName: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
  orgId: [{ required: true, message: '请选择组织机构', trigger: 'change' }],
  phone: [phoneRule()],
  email: [emailRule()]
}

async function loadMeta() {
  const [treeRes, roleRes] = await Promise.all([orgApi.tree(), roleApi.all()])
  orgTree.value = treeRes.data || []
  roleList.value = roleRes.data || []
}

function openDialog(row) {
  Object.assign(form, defaultForm())
  if (row) {
    Object.assign(form, {
      id: row.id,
      username: row.username,
      realName: row.realName,
      phone: row.phone,
      email: row.email,
      orgId: row.orgId,
      position: row.position,
      status: row.status,
      roleIds: [...(row.roleIds || [])]
    })
  }
  dialogVisible.value = true
}

function openAuth(row) {
  authUser.value = row
  authRoleIds.value = [...(row.roleIds || [])]
  authVisible.value = true
}

async function handleSave() {
  await formRef.value?.validate()
  saving.value = true
  try {
    const payload = { ...form }
    if (form.id) {
      await userApi.update(form.id, payload)
    } else {
      await userApi.create(payload)
    }
    ElMessage.success('已保存')
    dialogVisible.value = false
    pageRef.value?.load()
  } finally {
    saving.value = false
  }
}

async function saveAuth() {
  saving.value = true
  try {
    await userApi.assignRoles(authUser.value.id, authRoleIds.value)
    ElMessage.success('授权已保存')
    authVisible.value = false
    pageRef.value?.load()
  } finally {
    saving.value = false
  }
}

async function handleResetPwd(row) {
  await ElMessageBox.confirm(`将密码重置为 Qaz@123# ？`, '重置密码', { type: 'warning' })
  await userApi.resetPassword(row.id)
  ElMessage.success('密码已重置')
}

async function toggleStatus(row, status) {
  await userApi.updateStatus(row.id, status)
  ElMessage.success(status === 1 ? '已启用' : '已停用')
  pageRef.value?.load()
}

async function handleDelete(row) {
  await ElMessageBox.confirm(`确定删除用户「${row.realName}」？`, '提示', { type: 'warning' })
  await userApi.remove(row.id)
  ElMessage.success('已删除')
  pageRef.value?.load()
}

onMounted(loadMeta)
</script>

<style scoped>
.hint { color: #909399; font-size: 13px; }
.auth-user { margin-bottom: 12px; color: #606266; }
</style>
