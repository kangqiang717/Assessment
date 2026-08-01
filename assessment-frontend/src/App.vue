<template>
  <router-view />
</template>

<script setup>
import { onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/stores/user'
import { consumeOAuthTokenFromUrl } from '@/utils/oauth'
import { loadDictFromServer } from '@/composables/useDictStore'

const router = useRouter()
const userStore = useUserStore()

onMounted(async () => {
  const oauthPayload = consumeOAuthTokenFromUrl()
  if (!oauthPayload) return

  userStore.setLogin(oauthPayload)
  try {
    await loadDictFromServer(true)
    ElMessage.success('登录成功')
    router.replace('/dashboard')
  } catch {
    router.replace('/dashboard')
  }
})
</script>

<style>
html, body, #app {
  margin: 0;
  height: 100%;
  font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
}
</style>
