<template>
  <el-dropdown trigger="click" @command="onCommand">
    <span class="user-trigger">
      <el-icon><User /></el-icon>
      <span class="user-name">{{ displayName }}</span>
      <el-icon class="arrow"><ArrowDown /></el-icon>
    </span>
    <template #dropdown>
      <el-dropdown-menu>
        <el-dropdown-item command="profile">个人信息</el-dropdown-item>
        <el-dropdown-item command="password">修改密码</el-dropdown-item>
        <el-dropdown-item divided command="logout">退出登录</el-dropdown-item>
      </el-dropdown-menu>
    </template>
  </el-dropdown>

  <el-dialog v-model="profileVisible" title="个人信息" width="480px" destroy-on-close>
    <el-form ref="profileRef" :model="profileForm" :rules="profileRules" label-width="90px">
      <el-form-item label="用户名">
        <el-input :model-value="userStore.userInfo?.username" disabled />
      </el-form-item>
      <el-form-item label="姓名" prop="realName">
        <el-input v-model="profileForm.realName" />
      </el-form-item>
      <el-form-item label="手机号" prop="phone">
        <el-input v-model="profileForm.phone" />
      </el-form-item>
      <el-form-item label="邮箱" prop="email">
        <el-input v-model="profileForm.email" />
      </el-form-item>
      <el-form-item label="职位">
        <el-input v-model="profileForm.position" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="profileVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="saveProfile">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="pwdVisible" title="修改密码" width="440px" destroy-on-close>
    <el-form ref="pwdRef" :model="pwdForm" :rules="pwdRules" label-width="90px">
      <el-form-item label="原密码" prop="oldPassword">
        <el-input v-model="pwdForm.oldPassword" type="password" show-password />
      </el-form-item>
      <el-form-item label="新密码" prop="newPassword">
        <el-input v-model="pwdForm.newPassword" type="password" show-password />
      </el-form-item>
      <el-form-item label="确认密码" prop="confirmPassword">
        <el-input v-model="pwdForm.confirmPassword" type="password" show-password />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="pwdVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="savePassword">确定</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, computed } from 'vue'
import { isOAuth2Enabled, redirectToSsoLogout } from '@/utils/oauth'
import { ElMessage } from 'element-plus'
import { User, ArrowDown } from '@element-plus/icons-vue'
import { useUserStore } from '@/stores/user'
import { authApi } from '@/api'
import { phoneRule, emailRule } from '@/utils/validators'

const userStore = useUserStore()
const profileVisible = ref(false)
const pwdVisible = ref(false)
const saving = ref(false)
const profileRef = ref()
const pwdRef = ref()

const displayName = computed(() =>
  userStore.userInfo?.realName || userStore.userInfo?.username || '用户'
)

const profileForm = reactive({
  realName: '',
  phone: '',
  email: '',
  position: ''
})

const profileRules = {
  phone: [phoneRule()],
  email: [emailRule()]
}

const pwdForm = reactive({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

const pwdRules = {
  oldPassword: [{ required: true, message: '请输入原密码', trigger: 'blur' }],
  newPassword: [{ required: true, message: '请输入新密码', trigger: 'blur' }, { min: 6, message: '至少 6 位', trigger: 'blur' }],
  confirmPassword: [{
    validator: (_, v, cb) => {
      if (v !== pwdForm.newPassword) cb(new Error('两次密码不一致'))
      else cb()
    },
    trigger: 'blur'
  }]
}

function onCommand(cmd) {
  if (cmd === 'profile') openProfile()
  else if (cmd === 'password') openPassword()
  else if (cmd === 'logout') handleLogout()
}

async function openProfile() {
  await userStore.fetchMe().catch(() => {})
  const u = userStore.userInfo || {}
  profileForm.realName = u.realName || ''
  profileForm.phone = u.phone || ''
  profileForm.email = u.email || ''
  profileForm.position = u.position || ''
  profileVisible.value = true
}

function openPassword() {
  pwdForm.oldPassword = ''
  pwdForm.newPassword = ''
  pwdForm.confirmPassword = ''
  pwdVisible.value = true
}

async function saveProfile() {
  await profileRef.value.validate()
  saving.value = true
  try {
    await authApi.updateProfile({ ...profileForm })
    await userStore.fetchMe()
    ElMessage.success('保存成功')
    profileVisible.value = false
  } finally {
    saving.value = false
  }
}

async function savePassword() {
  await pwdRef.value.validate()
  saving.value = true
  try {
    await authApi.changePassword({
      oldPassword: pwdForm.oldPassword,
      newPassword: pwdForm.newPassword
    })
    ElMessage.success('密码已修改，请重新登录')
    pwdVisible.value = false
    handleLogout()
  } finally {
    saving.value = false
  }
}

function handleLogout() {
  userStore.logout()
  if (isOAuth2Enabled()) {
    redirectToSsoLogout()
  } else {
    window.location.hash = '#/admin-login'
  }
}
</script>

<style scoped>
.user-trigger {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  cursor: pointer;
  color: #333;
  font-size: 14px;
}
.user-name { max-width: 120px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.arrow { font-size: 12px; color: #999; }
</style>
