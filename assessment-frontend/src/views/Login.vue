<template>
  <div class="login-page">
    <div class="login-card">
      <h1>考核评估系统</h1>

      <el-button
        v-if="oauth2Enabled"
        type="primary"
        size="large"
        class="sso-btn"
        @click="handleSsoLogin"
      >
        统一身份认证登录
      </el-button>

      <template v-if="showLocalLogin">
        <el-divider v-if="oauth2Enabled" />
        <el-form ref="formRef" :model="form" :rules="rules" @submit.prevent="handleLogin">
          <el-form-item prop="username">
            <el-input v-model="form.username" placeholder="用户名" size="large" />
          </el-form-item>
          <el-form-item prop="password">
            <el-input v-model="form.password" type="password" placeholder="密码" size="large" show-password @keyup.enter="handleLogin" />
          </el-form-item>
          <el-button type="primary" size="large" class="login-btn" :loading="loading" @click="handleLogin">登 录</el-button>
        </el-form>
      </template>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage } from 'element-plus'
import { authApi } from '@/api'
import { useUserStore } from '@/stores/user'
import { loadDictFromServer } from '@/composables/useDictStore'
import { isOAuth2Enabled, redirectToSsoLogin } from '@/utils/oauth'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()
const formRef = ref()
const loading = ref(false)
const oauth2Enabled = ref(isOAuth2Enabled())
const showLocalLogin = ref(!oauth2Enabled.value)
const form = reactive({ username: '', password: '' })
const rules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
}

onMounted(async () => {
  if (!oauth2Enabled.value) return
  try {
    const res = await authApi.config()
    showLocalLogin.value = res.data?.localLoginEnabled !== false
  } catch {
    showLocalLogin.value = true
  }
})

function handleSsoLogin() {
  redirectToSsoLogin(window.location.origin + '/assessment/index')
}

async function handleLogin() {
  await formRef.value.validate()
  loading.value = true
  try {
    const res = await authApi.login(form)
    userStore.setLogin(res.data)
    try {
      await loadDictFromServer(true)
    } catch {
      // 字典失败不影响进入系统
    }
    ElMessage.success('登录成功')
    // 应急本地登录固定进入系统首页，不走 SSO
    const redirect = typeof route.query.redirect === 'string' && route.query.redirect.startsWith('/')
      ? route.query.redirect
      : '/dashboard'
    await router.replace(redirect)
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-page { min-height: 100vh; display: flex; align-items: center; justify-content: center; background: linear-gradient(135deg, #1a5fb4, #62a0ea); }
.login-card { width: 400px; padding: 40px 36px; background: #fff; border-radius: 12px; box-shadow: 0 12px 40px rgba(0,0,0,.15); }
h1 { margin: 0 0 28px; text-align: center; color: #1c71d8; font-size: 22px; }
.sso-btn { width: 100%; margin-bottom: 8px; }
.login-btn { width: 100%; margin-top: 8px; }
</style>
