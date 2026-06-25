<template>
  <div v-loading="loading" class="notice-detail">
    <el-page-header @back="goBack">
      <template #content>
        <span class="detail-title">{{ notice.title || '通知详情' }}</span>
      </template>
    </el-page-header>
    <p class="meta">
      <el-tag size="small">{{ labelOf(noticeTypeMap, notice.noticeType) }}</el-tag>
      <span v-if="notice.sentAt"> · {{ formatDateTime(notice.sentAt) }}</span>
    </p>
    <el-card shadow="never" class="content-card">
      <div class="content" v-html="notice.content" />
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { noticeApi } from '@/api'
import { noticeTypeMap, labelOf } from '@/utils/dict'
import { formatDateTime } from '@/utils/format'
import { usePageTabs } from '@/composables/usePageTabs'

const route = useRoute()
const router = useRouter()
const { openTab } = usePageTabs()
const loading = ref(false)
const notice = ref({})

async function loadDetail() {
  loading.value = true
  try {
    const res = await noticeApi.get(route.params.id)
    notice.value = res.data || {}
    openTab({ path: route.path, title: notice.value.title || '通知详情' })
  } finally {
    loading.value = false
  }
}

function goBack() {
  router.push('/notices')
}

watch(() => route.params.id, loadDetail)
onMounted(loadDetail)
</script>

<style scoped>
.notice-detail { display: flex; flex-direction: column; gap: 12px; }
.detail-title { font-size: 18px; font-weight: 600; }
.meta { margin: 0; color: #888; font-size: 13px; display: flex; align-items: center; gap: 8px; }
.content-card { margin-top: 4px; }
.content { line-height: 1.7; color: #333; }
.content :deep(img) { max-width: 100%; }
</style>
