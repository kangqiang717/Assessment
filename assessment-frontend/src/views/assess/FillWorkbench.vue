<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query" class="filter-form">
      <el-form-item label="考核名称">
        <el-input v-model="query.taskName" clearable placeholder="请输入" style="width:160px" />
      </el-form-item>
      <el-form-item label="任务编码">
        <el-input v-model="query.taskCode" clearable placeholder="请输入" style="width:160px" />
      </el-form-item>
      <el-form-item label="评价周期">
        <el-select v-model="query.periodType" clearable placeholder="全部" style="width:140px">
          <el-option v-for="(v, k) in periodTypeMap" :key="k" :label="v" :value="k" />
        </el-select>
      </el-form-item>
      <el-form-item label="评价方法">
        <el-select v-model="query.assessCategory" clearable placeholder="全部" style="width:140px">
          <el-option label="业务系统评价" value="REGION" />
          <el-option label="部门评价" value="DEPT" />
          <el-option label="岗位评价" value="POST" />
        </el-select>
      </el-form-item>
      <el-form-item label="状态">
        <el-select v-model="query.fillStatus" clearable placeholder="全部" style="width:120px">
          <el-option v-for="(v, k) in statusOptions" :key="k" :label="v" :value="k" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" @click="loadData">搜索</el-button>
        <el-button @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <ListTable v-loading="loading" :data="tableData" border stripe>
      <el-table-column prop="taskCode" label="任务编码" width="324" show-overflow-tooltip />
      <el-table-column prop="periodName" label="考核名称" min-width="140" show-overflow-tooltip />
      <el-table-column prop="periodTypeName" label="评价周期" width="100">
        <template #default="{ row }">{{ row.periodTypeName || labelOf(periodTypeMap, row.periodType) }}</template>
      </el-table-column>
      <el-table-column prop="assessCategory" label="评价方法" width="120" show-overflow-tooltip>
        <template #default="{ row }">{{ assessCategoryLabel(row.assessCategory) }}</template>
      </el-table-column>
      <el-table-column label="起止时间" width="200">
        <template #default="{ row }">{{ formatDateRange(row.startDate, row.endDate) }}</template>
      </el-table-column>
      <el-table-column v-if="!isFillMode" prop="targetName" label="考核对象" width="130" show-overflow-tooltip />
      <el-table-column prop="fillStatus" label="状态" width="100" align="center">
        <template #default="{ row }">
          <el-tag :type="statusTag(row.fillStatus)" size="small">{{ labelOf(fillStatusMap, row.fillStatus) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column v-if="showListScoreColumn" prop="totalScore" label="得分" width="80" align="center">
        <template #default="{ row }">{{ formatScore(row.totalScore) }}</template>
      </el-table-column>
      <el-table-column v-if="showListSubmittedAtColumn" prop="submittedAt" label="提交时间" width="170" />
      <el-table-column v-if="showListUpdatedAtColumn" :prop="listUpdatedAtProp" label="更新时间" width="170" />
      <el-table-column label="操作" :width="isFillMode ? 180 : 200" fixed="right">
        <template #default="{ row }">
          <el-button type="primary" link @click="openDetail(row)">{{ actionLabel(row) }}</el-button>
          <el-button
            v-if="canSubmitRow(row)"
            type="success"
            link
            @click="handleSubmit(row)"
          >提交</el-button>
        </template>
      </el-table-column>
    </ListTable>

    <el-pagination
      class="pager"
      background
      layout="total, prev, pager, next"
      :total="total"
      v-model:current-page="page"
      v-model:page-size="size"
      @current-change="loadData"
    />
  </el-card>

  <el-dialog v-model="detailVisible" :title="detailTitle" width="1080px" destroy-on-close top="5vh">
    <el-descriptions v-if="current" :column="2" border size="small" class="desc">
      <el-descriptions-item label="任务编码">{{ current.taskCode || '-' }}</el-descriptions-item>
      <el-descriptions-item label="考核名称">{{ current.periodName || '-' }}</el-descriptions-item>
      <el-descriptions-item label="评价周期">{{ current.periodTypeName || labelOf(periodTypeMap, current.periodType) }}</el-descriptions-item>
      <el-descriptions-item label="起止时间">{{ formatDateRange(current.startDate, current.endDate) }}</el-descriptions-item>
      <el-descriptions-item v-if="!isFillMode" label="考核对象">{{ current.targetName || '-' }}</el-descriptions-item>
      <el-descriptions-item v-if="!isFillMode" label="提交时间">{{ current.submittedAt || '-' }}</el-descriptions-item>
      <el-descriptions-item label="考核说明" :span="2">{{ current.description || '-' }}</el-descriptions-item>
    </el-descriptions>

    <el-table :data="detailTableRows" border size="small" class="detail-table" :show-summary="showTotalRow" :summary-method="summaryMethod">
      <el-table-column label="指标" min-width="110" show-overflow-tooltip>
        <template #default="{ row }">{{ row.indicatorName || row.indicatorCode || '-' }}</template>
      </el-table-column>
      <el-table-column prop="assessContent" label="考核内容" min-width="140" show-overflow-tooltip />
      <el-table-column prop="evaluationStandard" label="考核标准" min-width="140" show-overflow-tooltip />
      <el-table-column v-if="showDataSourceColumn" label="数据来源" width="80" align="center">
        <template #default="{ row }">{{ isSystemRow(row) ? '系统' : '人工' }}</template>
      </el-table-column>
      <el-table-column prop="scoreWeight" label="分值" width="70" align="center" />
      <el-table-column v-if="showSelfScoreColumn" label="自评" width="90" align="center">
        <template #default="{ row }">
          <span v-if="fillViewMode && isSystemRow(row)">-</span>
          <span v-else>{{ formatScore(row.fillValue) }}</span>
        </template>
      </el-table-column>
      <el-table-column v-if="showFillScoreColumn" label="得分" width="110" align="center">
        <template #default="{ row }">
          <span v-if="isSystemRow(row)">-</span>
          <el-input-number
            v-else-if="fillScoreEditable"
            v-model="row.score"
            :min="0"
            :max="row.scoreWeight != null ? Number(row.scoreWeight) : undefined"
            :precision="2"
            size="small"
            controls-position="right"
            style="width:100%"
          />
          <span v-else>{{ formatScore(row.score) }}</span>
        </template>
      </el-table-column>
      <el-table-column v-if="showAuditScoreColumn" label="得分" width="110" align="center">
        <template #default="{ row }">
          <el-input-number
            v-model="row.score"
            :min="0"
            :max="row.scoreWeight != null ? Number(row.scoreWeight) : undefined"
            :precision="2"
            size="small"
            controls-position="right"
            style="width:100%"
          />
        </template>
      </el-table-column>
      <el-table-column v-if="showViewScoreColumn" label="得分" width="90" align="center">
        <template #default="{ row }">{{ formatScore(row.score) }}</template>
      </el-table-column>
      <el-table-column v-if="showViewAttachmentColumn" label="附件" width="200">
        <template #default="{ row }">
          <template v-if="row.attachments?.length">
            <div v-for="att in row.attachments" :key="att.id" class="att-line">
              <el-button type="primary" link size="small" class="att-link" @click="previewAttachment(att)">
                {{ att.fileName }}
              </el-button>
            </div>
          </template>
          <span v-else>-</span>
        </template>
      </el-table-column>
      <el-table-column v-if="editable" label="附件" width="160">
        <template #default="{ row }">
          <template v-if="row.allowAttachment === 1">
            <el-upload :show-file-list="false" :http-request="opt => uploadAttachment(row, opt)">
              <el-button type="primary" link size="small">上传</el-button>
            </el-upload>
            <div v-for="att in row.attachments || []" :key="att.id" class="att-line">
              <el-button type="primary" link size="small" class="att-link" @click="previewAttachment(att)">
                {{ att.fileName }}
              </el-button>
              <el-button type="danger" link size="small" @click="removeAttachment(row, att.id)">删</el-button>
            </div>
          </template>
          <span v-else>-</span>
        </template>
      </el-table-column>
      <el-table-column v-if="auditEditable" label="操作" width="100" fixed="right">
        <template #default="{ row }">
          <el-button v-if="isSystemRow(row)" type="primary" link size="small" @click="previewSql(row)">预览SQL</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-form v-if="editable" class="remark-form" label-width="80px">
      <el-form-item label="填报人">
        <el-input v-model="editFillerName" placeholder="请填写填报人" />
      </el-form-item>
      <el-form-item label="联系方式">
        <el-input v-model="editFillerPhone" maxlength="11" placeholder="请填写11位数字联系方式" />
      </el-form-item>
      <el-form-item label="填报说明">
        <el-input v-model="editRemark" type="textarea" :rows="2" />
      </el-form-item>
    </el-form>

    <div v-if="showRemarkReadonly" class="remark-readonly">
      <div v-if="fillViewMode" class="remark-line">
        <span class="remark-label">填报人：</span>
        <span>{{ current?.fillerName || '-' }}</span>
      </div>
      <div v-if="fillViewMode" class="remark-line">
        <span class="remark-label">联系方式：</span>
        <span>{{ current?.fillerPhone || '-' }}</span>
      </div>
      <div class="remark-line">
        <span class="remark-label">填报说明：</span>
        <span>{{ current?.remark || '-' }}</span>
      </div>
    </div>

    <template v-if="auditEditable">
      <el-divider>审批</el-divider>
      <el-form label-width="90px">
        <el-form-item label="审核人">
          <el-input v-model="auditForm.auditorName" placeholder="请填写审核人" />
        </el-form-item>
        <el-form-item label="联系方式">
          <el-input v-model="auditForm.auditorPhone" maxlength="11" placeholder="请填写11位数字联系方式" />
        </el-form-item>
        <el-form-item label="审核意见" required>
          <el-input v-model="auditForm.auditOpinion" type="textarea" :rows="2" placeholder="请填写审核意见" />
        </el-form-item>
      </el-form>
    </template>

    <div v-if="current?.auditHistory?.length" class="audit-history">
      <el-divider>审核记录</el-divider>
      <el-table :data="current.auditHistory" border size="small">
        <el-table-column prop="auditOpinion" label="审核意见" min-width="180" show-overflow-tooltip />
        <el-table-column label="结果" width="80" align="center">
          <template #default="{ row }">
            <el-tag :type="recordResultTag(row)" size="small">{{ recordResultLabel(row) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="auditorName" label="审核人/填报人" width="110" />
        <el-table-column prop="auditorPhone" label="联系方式" width="120" />
        <el-table-column prop="auditedAt" label="创建时间" width="170" />
      </el-table>
    </div>

    <template #footer>
      <el-button v-if="editable" type="primary" :loading="saving" @click="handleSave(false)">保存</el-button>
      <template v-if="auditEditable">
        <el-button type="success" :loading="saving" @click="handleAudit(true)">通过</el-button>
        <el-button type="danger" :loading="saving" @click="handleAudit(false)">驳回</el-button>
      </template>
    </template>
  </el-dialog>

  <el-dialog v-model="filePreviewVisible" :title="filePreviewTitle" width="860px" destroy-on-close top="5vh" @closed="resetFilePreview">
    <div v-if="filePreviewType === 'image'" class="file-preview-body">
      <img :src="filePreviewUrl" :alt="filePreviewTitle" class="preview-image" />
    </div>
    <iframe v-else-if="filePreviewType === 'pdf'" :src="filePreviewUrl" class="preview-iframe" title="附件预览" />
    <div v-else class="file-preview-fallback">
      <p>当前文件类型暂不支持在线预览，请下载后查看。</p>
      <el-button type="primary" link @click="downloadCurrentPreview">下载文件</el-button>
    </div>
  </el-dialog>

  <el-dialog v-model="sqlPreviewVisible" title="SQL 预览结果" width="800px" destroy-on-close>
    <div v-if="sqlPreviewMeta.rowCount != null" class="preview-meta">
      共 {{ sqlPreviewMeta.rowCount }} 行，耗时 {{ sqlPreviewMeta.elapsedMs }} ms
      <span v-if="sqlPreviewMeta.truncated">（已截断）</span>
    </div>
    <el-table v-if="sqlPreviewColumns.length" :data="sqlPreviewRows" border size="small" max-height="400">
      <el-table-column v-for="col in sqlPreviewColumns" :key="col" :prop="col" :label="col" min-width="100" />
    </el-table>
    <el-empty v-else description="无数据" />
  </el-dialog>
</template>

<script setup>
import { ref, reactive, computed, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import ListTable from '@/components/ListTable.vue'
import { fillApi, indicatorApi } from '@/api'
import { fillStatusMap, periodTypeMap, labelOf } from '@/utils/dict'
import { phonePattern } from '@/utils/validators'
import { useUserStore } from '@/stores/user'

const props = defineProps({
  evalType: { type: String, default: '' },
  mode: { type: String, default: 'fill' },
  listTab: { type: String, default: 'pending' }
})

const route = useRoute()

const userStore = useUserStore()

const effectiveMode = computed(() => {
  if (props.mode) return props.mode
  return route.path.startsWith('/audit') ? 'audit' : 'fill'
})

const effectiveListTab = computed(() => {
  if (props.listTab) return props.listTab
  return route.path.includes('/done') ? 'done' : 'pending'
})

const isFillMode = computed(() => effectiveMode.value === 'fill')

const isDeptAdmin = computed(() => (userStore.userInfo?.roles || []).includes('DEPT_ADMIN'))
const isAdminViewOnly = computed(() => {
  const roles = userStore.userInfo?.roles || []
  return roles.includes('PLATFORM_ADMIN') || roles.includes('SYSTEM_ADMIN')
})

const isFillPendingList = computed(() => isFillMode.value && effectiveListTab.value === 'pending')
const isDoneList = computed(() => effectiveListTab.value === 'done')
const showListScoreColumn = computed(() => !isFillPendingList.value)
const showListSubmittedAtColumn = computed(() => !isFillPendingList.value)
const showListUpdatedAtColumn = computed(() => isFillPendingList.value || isDoneList.value)
const listUpdatedAtProp = computed(() => (isFillPendingList.value ? 'updatedAt' : 'recordUpdatedAt'))

const loading = ref(false)
const saving = ref(false)
const tableData = ref([])
const total = ref(0)
const page = ref(1)
const size = ref(10)

const query = reactive({ taskName: '', taskCode: '', periodType: '', assessCategory: '', fillStatus: '' })

function assessCategoryLabel(v) {
  return { REGION: '业务系统评价', DEPT: '部门评价', POST: '岗位评价' }[v] || v || '-'
}

const statusOptions = computed(() => {
  if (isFillMode.value) {
    if (effectiveListTab.value === 'done') {
      return { SUBMITTED: '待审核', APPROVED: '审核通过' }
    }
    return { DRAFT: '未填报', REJECTED: '驳回待填报' }
  }
  if (effectiveListTab.value === 'done') {
    return { APPROVED: '审核通过', REJECTED: '已驳回' }
  }
  return { SUBMITTED: '待审核' }
})

const detailVisible = ref(false)
const current = ref(null)
const editRemark = ref('')
const editFillerName = ref('')
const editFillerPhone = ref('')
const auditForm = reactive({ auditorName: '', auditorPhone: '', auditOpinion: '' })

const sqlPreviewVisible = ref(false)
const sqlPreviewColumns = ref([])
const sqlPreviewRows = ref([])
const sqlPreviewMeta = reactive({ rowCount: null, elapsedMs: null, truncated: false })

const filePreviewVisible = ref(false)
const filePreviewUrl = ref('')
const filePreviewBlobUrl = ref('')
const filePreviewTitle = ref('')
const filePreviewType = ref('')

const editable = computed(() =>
  canFillActions.value &&
  current.value &&
  (current.value.fillStatus === 'DRAFT' || current.value.fillStatus === 'REJECTED')
)

const auditEditable = computed(() =>
  !isFillMode.value &&
  effectiveListTab.value === 'pending' &&
  current.value?.fillStatus === 'SUBMITTED'
)

const fillViewMode = computed(() =>
  isFillMode.value && !editable.value
)

const auditViewMode = computed(() =>
  !isFillMode.value && effectiveListTab.value === 'done'
)

const detailTitle = computed(() => (isFillMode.value ? '考核信息填报' : '考核信息审核'))

const showDataSourceColumn = computed(() => isFillMode.value)
const showSelfScoreColumn = computed(() => auditEditable.value || auditViewMode.value || fillViewMode.value)
const showFillScoreColumn = computed(() => editable.value)
const showAuditScoreColumn = computed(() => auditEditable.value)
const showViewScoreColumn = computed(() => fillViewMode.value || auditViewMode.value)
const showViewAttachmentColumn = computed(() => fillViewMode.value || auditEditable.value || auditViewMode.value)
const showTotalRow = computed(() => auditEditable.value || fillViewMode.value || auditViewMode.value)
const showRemarkReadonly = computed(() => auditEditable.value || fillViewMode.value || auditViewMode.value)
const fillScoreEditable = computed(() => editable.value)

const detailTableRows = computed(() => current.value?.details || [])

function isSystemRow(row) {
  return row.indicatorType === 'A' || row.dataSourceType === 'SYSTEM'
}

function formatScore(v) {
  if (v == null || v === '') return '-'
  return Number(v).toFixed(2).replace(/\.?0+$/, m => (m === '.' ? '' : m))
}

function formatDateRange(start, end) {
  if (!start && !end) return '-'
  const s = start || '-'
  const e = end || '-'
  return `${s} ~ ${e}`
}

function calcTotalScore(field = 'score') {
  return (current.value?.details || []).reduce((sum, d) => sum + (Number(d[field]) || 0), 0)
}

function summaryMethod({ columns }) {
  const sums = []
  columns.forEach((col, index) => {
    if (index === 0) {
      sums[index] = '总分'
      return
    }
    if (col.label === '自评') {
      const total = (current.value?.details || []).reduce((sum, d) => {
        if (fillViewMode.value && isSystemRow(d)) return sum
        return sum + (Number(d.fillValue) || 0)
      }, 0)
      sums[index] = formatScore(total)
      return
    }
    if (col.label === '得分') {
      sums[index] = formatScore(calcTotalScore('score'))
      return
    }
    sums[index] = ''
  })
  return sums
}

function resolveAttachmentUrl(att) {
  const url = att?.fileUrl || ''
  if (!url) return ''
  if (url.startsWith('http://') || url.startsWith('https://')) return url
  const base = import.meta.env.VITE_API_BASE_URL || '/api'
  let resolved
  if (url.startsWith('/api/')) {
    resolved = base === '/api' ? url : url.replace(/^\/api/, base)
  } else {
    resolved = `${base.replace(/\/$/, '')}/${url.replace(/^\//, '')}`
  }
  if (resolved.startsWith('/')) {
    return `${window.location.origin}${resolved}`
  }
  return resolved
}

function resolveMimeType(att) {
  const name = (att?.fileName || '').toLowerCase()
  const ext = (att?.fileType || '').toLowerCase().replace(/^\./, '')
  const fromName = name.includes('.') ? name.slice(name.lastIndexOf('.') + 1) : ''
  const type = ext || fromName
  const map = {
    pdf: 'application/pdf',
    png: 'image/png',
    jpg: 'image/jpeg',
    jpeg: 'image/jpeg',
    gif: 'image/gif',
    webp: 'image/webp',
    doc: 'application/msword',
    docx: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    xls: 'application/vnd.ms-excel',
    xlsx: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    ppt: 'application/vnd.ms-powerpoint',
    pptx: 'application/vnd.openxmlformats-officedocument.presentationml.presentation'
  }
  return map[type] || ''
}

function resolvePreviewType(att) {
  const name = (att?.fileName || '').toLowerCase()
  const type = (att?.fileType || '').toLowerCase()
  if (/\.(png|jpe?g|gif|webp|bmp|svg)$/.test(name) || type.startsWith('image/') || /^(png|jpe?g|gif|webp|bmp|svg)$/.test(type)) {
    return 'image'
  }
  if (/\.pdf$/.test(name) || type === 'application/pdf' || type === 'pdf') {
    return 'pdf'
  }
  return 'other'
}

async function fetchAttachmentBlob(att) {
  const url = resolveAttachmentUrl(att)
  if (!url) {
    throw new Error('附件地址无效')
  }
  const token = localStorage.getItem('token')
  const res = await fetch(url, {
    headers: token ? { Authorization: `Bearer ${token}` } : {}
  })
  if (!res.ok) {
    throw new Error('附件加载失败')
  }
  const raw = await res.arrayBuffer()
  const mime = resolveMimeType(att) || res.headers.get('content-type') || 'application/octet-stream'
  if (raw.byteLength < 64) {
    const text = new TextDecoder().decode(raw)
    if (text.trim().startsWith('{') || text.trim().startsWith('<')) {
      throw new Error('附件加载失败')
    }
  }
  return new Blob([raw], { type: mime.split(';')[0] })
}

function downloadBlob(blob, fileName) {
  const url = URL.createObjectURL(blob)
  const link = document.createElement('a')
  link.href = url
  link.download = fileName || '附件'
  link.click()
  URL.revokeObjectURL(url)
}

async function previewAttachment(att) {
  const type = resolvePreviewType(att)
  try {
    const blob = await fetchAttachmentBlob(att)
    const fileName = att.fileName || '附件'
    if (type === 'other') {
      downloadBlob(blob, fileName)
      return
    }
    if (filePreviewBlobUrl.value) {
      URL.revokeObjectURL(filePreviewBlobUrl.value)
    }
    filePreviewBlobUrl.value = URL.createObjectURL(blob)
    filePreviewUrl.value = filePreviewBlobUrl.value
    filePreviewTitle.value = fileName
    filePreviewType.value = type
    filePreviewVisible.value = true
  } catch {
    ElMessage.error('附件加载失败，请稍后重试')
  }
}

function downloadCurrentPreview() {
  if (!filePreviewUrl.value) return
  const link = document.createElement('a')
  link.href = filePreviewUrl.value
  link.download = filePreviewTitle.value || '附件'
  link.click()
}

function resetFilePreview() {
  if (filePreviewBlobUrl.value) {
    URL.revokeObjectURL(filePreviewBlobUrl.value)
  }
  filePreviewUrl.value = ''
  filePreviewBlobUrl.value = ''
  filePreviewTitle.value = ''
  filePreviewType.value = ''
}

async function loadData() {
  loading.value = true
  try {
    const res = await fillApi.page({
      page: page.value,
      size: size.value,
      evalType: props.evalType || undefined,
      mode: effectiveMode.value,
      listTab: effectiveListTab.value,
      taskName: query.taskName || undefined,
      taskCode: query.taskCode || undefined,
      periodType: query.periodType || undefined,
      assessCategory: query.assessCategory || undefined,
      fillStatus: query.fillStatus || undefined
    })
    tableData.value = res.data?.records || []
    total.value = res.data?.total || 0
  } finally {
    loading.value = false
  }
}

function resetQuery() {
  query.taskName = ''
  query.taskCode = ''
  query.periodType = ''
  query.assessCategory = ''
  query.fillStatus = ''
  page.value = 1
  loadData()
}

function statusTag(s) {
  return { DRAFT: 'info', SUBMITTED: 'warning', APPROVED: 'success', REJECTED: 'danger' }[s] || ''
}

function recordResultLabel(row) {
  if (row.recordType === 'FILL' || row.auditStatus === 'SUBMITTED') return '填报'
  if (row.auditStatus === 'APPROVED') return '通过'
  return '驳回'
}

function recordResultTag(row) {
  if (row.recordType === 'FILL' || row.auditStatus === 'SUBMITTED') return 'info'
  if (row.auditStatus === 'APPROVED') return 'success'
  return 'danger'
}

function hasBeenFilled(row) {
  if (row?.draftSaved === true || row?.draftSaved === 1) return true
  if (!row?.updatedAt || !row?.createdAt) return false
  const updated = Date.parse(String(row.updatedAt).replace(' ', 'T'))
  const created = Date.parse(String(row.createdAt).replace(' ', 'T'))
  return !Number.isNaN(updated) && !Number.isNaN(created) && updated > created
}

const canFillActions = computed(() =>
  isFillMode.value && isDeptAdmin.value && !isAdminViewOnly.value
)

function canSubmitRow(row) {
  return canFillActions.value &&
    effectiveListTab.value === 'pending' &&
    hasBeenFilled(row) &&
    (row.fillStatus === 'DRAFT' || row.fillStatus === 'REJECTED')
}

function actionLabel(row) {
  if (!isFillMode.value) {
    return effectiveListTab.value === 'pending' ? '审核' : '查看'
  }
  if (effectiveListTab.value !== 'pending') return '查看'
  if (isAdminViewOnly.value) return '查看'
  return hasBeenFilled(row) ? '编辑' : '填报'
}

async function openDetail(row) {
  const res = await fillApi.get(row.id)
  current.value = res.data
  editRemark.value = res.data?.remark || ''
  editFillerName.value = res.data?.fillerName || ''
  editFillerPhone.value = res.data?.fillerPhone || ''
  auditForm.auditorName = ''
  auditForm.auditorPhone = ''
  auditForm.auditOpinion = ''
  if (auditEditable.value) {
    for (const d of current.value?.details || []) {
      if (!isSystemRow(d) && d.score == null && d.fillValue != null) {
        d.score = d.fillValue
      }
    }
  }
  detailVisible.value = true
}

function buildDetailPayload() {
  return (current.value?.details || []).map(d => ({
    id: d.id,
    indicatorId: d.indicatorId,
    score: isSystemRow(d) && !auditEditable.value ? undefined : d.score,
    manualRemark: d.manualRemark
  }))
}

function validateContactPhone(phone) {
  if (!phone?.trim()) return true
  if (!phonePattern.test(phone.trim())) {
    ElMessage.warning('联系方式须为11位数字')
    return false
  }
  return true
}

function validateFillScores() {
  for (const d of current.value?.details || []) {
    if (!isSystemRow(d) && (d.score == null || d.score === '')) {
      ElMessage.warning('请填写得分！')
      return false
    }
    if (!isSystemRow(d) && d.score != null && d.scoreWeight != null && Number(d.score) > Number(d.scoreWeight)) {
      ElMessage.warning('请检查所填得分!')
      return false
    }
  }
  return true
}

function validateAuditScores() {
  for (const d of current.value?.details || []) {
    if (d.score != null && d.scoreWeight != null && Number(d.score) > Number(d.scoreWeight)) {
      ElMessage.warning('请检查所填得分!')
      return false
    }
  }
  return true
}

async function handleSave(audit = false) {
  if (!audit && editable.value && !validateFillScores()) return
  if (!audit && editable.value && !validateContactPhone(editFillerPhone.value)) return
  saving.value = true
  try {
    const payload = {
      remark: editRemark.value,
      fillerName: editFillerName.value,
      fillerPhone: editFillerPhone.value,
      details: buildDetailPayload()
    }
    const res = await fillApi.save(current.value.id, payload, audit)
    current.value = res.data
    ElMessage.success('已保存')
    detailVisible.value = false
    loadData()
  } finally {
    saving.value = false
  }
}

async function uploadAttachment(row, { file }) {
  const res = await fillApi.uploadAttachment(current.value.id, row.id, file)
  if (!row.attachments) row.attachments = []
  row.attachments.push(res.data)
  ElMessage.success('上传成功')
}

async function removeAttachment(row, attId) {
  await fillApi.deleteAttachment(current.value.id, attId)
  row.attachments = (row.attachments || []).filter(a => a.id !== attId)
  ElMessage.success('已删除')
}

async function previewSql(row) {
  if (!row.datasourceId || !row.querySql) {
    ElMessage.warning('该指标未配置 SQL')
    return
  }
  const res = await indicatorApi.sqlPreview({
    datasourceId: row.datasourceId,
    dbCatalog: row.dbCatalog,
    dbSchema: row.dbSchema,
    sql: row.querySql,
    maxRows: 50
  })
  const data = res.data || {}
  sqlPreviewColumns.value = data.columns || []
  sqlPreviewRows.value = (data.rows || []).map(r => {
    const obj = {}
    sqlPreviewColumns.value.forEach(c => { obj[c] = r[c] })
    return obj
  })
  sqlPreviewMeta.rowCount = data.rowCount ?? sqlPreviewRows.value.length
  sqlPreviewMeta.elapsedMs = data.elapsedMs
  sqlPreviewMeta.truncated = !!data.truncated
  sqlPreviewVisible.value = true
}

async function handleSubmit(row) {
  if (!hasBeenFilled(row)) {
    ElMessage.warning('请先保存填报内容后再提交')
    return
  }
  await ElMessageBox.confirm('确认提交？提交后将进入已填报列表，等待平台管理员审批。', '提示', { type: 'warning' })
  await fillApi.submit(row.id)
  ElMessage.success('已提交')
  loadData()
}

function validateAuditForm(approved = true) {
  if (!auditForm.auditOpinion?.trim()) {
    ElMessage.warning('请填写审核意见')
    return false
  }
  if (!validateContactPhone(auditForm.auditorPhone)) return false
  return validateAuditScores()
}

async function handleAudit(approved) {
  if (!validateAuditForm(approved)) return
  saving.value = true
  try {
    await fillApi.save(current.value.id, { details: buildDetailPayload() }, true)
    await fillApi.audit(current.value.id, {
      approved,
      auditOpinion: auditForm.auditOpinion,
      auditorName: auditForm.auditorName?.trim() || undefined,
      auditorPhone: auditForm.auditorPhone?.trim() || undefined
    })
    ElMessage.success(approved ? '已通过' : '已驳回')
    detailVisible.value = false
    loadData()
  } finally {
    saving.value = false
  }
}

watch(() => route.path, () => {
  page.value = 1
  loadData()
})

onMounted(() => {
  loadData()
})
</script>

<style scoped>
.filter-form { margin-bottom: 8px; }
.toolbar { margin-bottom: 12px; display: flex; align-items: center; justify-content: space-between; gap: 12px; }
.toolbar-hint .hint-text { font-size: 13px; color: #909399; }
.pager { margin-top: 16px; justify-content: flex-end; }
.desc { margin-bottom: 12px; }
.detail-table { margin-bottom: 12px; }
.remark-form { margin-top: 8px; }
.remark-readonly { margin: 8px 0 12px; font-size: 14px; color: #606266; }
.remark-line { margin-bottom: 6px; }
.remark-label { font-weight: 500; margin-right: 4px; }
.audit-history { margin-top: 8px; }
.att-line { font-size: 12px; line-height: 1.6; }
.att-link { padding: 0; height: auto; white-space: normal; text-align: left; }
.preview-meta { margin-bottom: 8px; font-size: 13px; color: #909399; }
.file-preview-body { text-align: center; }
.preview-image { max-width: 100%; max-height: 70vh; object-fit: contain; }
.preview-iframe { width: 100%; height: 70vh; border: none; }
.file-preview-fallback { padding: 24px; text-align: center; color: #606266; }
</style>
