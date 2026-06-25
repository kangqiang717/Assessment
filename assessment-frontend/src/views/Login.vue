<template>
  <div class="login-page">
    <div class="login-card">
      <h1>考核评估系统</h1>
      <p class="subtitle">承德市高新区数据共享交换考核平台</p>
      <el-form ref="formRef" :model="form" :rules="rules" @submit.prevent="handleLogin">
        <el-form-item prop="username">
          <el-input v-model="form.username" placeholder="用户名" size="large" />
        </el-form-item>
        <el-form-item prop="password">
          <el-input v-model="form.password" type="password" placeholder="密码" size="large" show-password @keyup.enter="handleLogin" />
        </el-form-item>
        <el-button type="primary" size="large" class="login-btn" :loading="loading" @click="handleLogin">登 录</el-button>
      </el-form>
      <p class="hint">演示账号：admin / Qaz@123#</p>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage } from 'element-plus'
import { authApi } from '@/api'
import { useUserStore } from '@/stores/user'
import { loadDictFromServer } from '@/composables/useDictStore'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()
const formRef = ref()
const loading = ref(false)
const form = reactive({ username: 'admin', password: 'Qaz@123#' })
const rules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
}

async function handleLogin() {
  await formRef.value.validate()
  loading.value = true
  try {
    const res = await authApi.login(form)
    userStore.setLogin(res.data)
    await loadDictFromServer(true)
    ElMessage.success('登录成功')
    const redirect = route.query.redirect || '/dashboard'
    router.push(redirect)
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-page { min-height: 100vh; display: flex; align-items: center; justify-content: center; background: linear-gradient(135deg, #1a5fb4, #62a0ea); }
.login-card { width: 400px; padding: 40px 36px; background: #fff; border-radius: 12px; box-shadow: 0 12px 40px rgba(0,0,0,.15); }
h1 { margin: 0 0 8px; text-align: center; color: #1c71d8; font-size: 22px; }
.subtitle { text-align: center; color: #888; font-size: 13px; margin-bottom: 28px; }
.login-btn { width: 100%; margin-top: 8px; }
.hint { text-align: center; color: #aaa; font-size: 12px; margin-top: 16px; }
</style>
