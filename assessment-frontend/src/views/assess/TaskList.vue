<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query" class="filter-form">
      <el-form-item label="考核名称">
        <el-input v-model="query.taskName" clearable placeholder="请输入考核名称" style="width:200px" />
      </el-form-item>
      <el-form-item label="评价方法">
        <el-select v-model="query.assessCategory" clearable placeholder="全部" style="width:140px">
          <el-option label="业务系统评价" value="REGION" />
          <el-option label="部门评价" value="DEPT" />
          <el-option label="岗位评价" value="POST" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" @click="loadData">搜索</el-button>
        <el-button @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <div class="toolbar toolbar-right">
      <el-button type="primary" @click="openDialog()">新增</el-button>
      <el-button type="success" :disabled="!selectedRows.length" @click="handleBatchStart">开启</el-button>
      <el-button type="warning" :disabled="!selectedRows.length" @click="handleBatchPause">暂停</el-button>
      <el-button type="danger" :disabled="!selectedRows.length" @click="handleBatchDelete">删除</el-button>
    </div>

    <ListTable
      ref="tableRef"
      v-loading="loading"
      :data="tableData"
      border
      stripe
      highlight-current-row
      @selection-change="rows => (selectedRows = rows)"
      @current-change="row => (selectedRow = row)"
    >
      <el-table-column type="selection" width="48" />
      <el-table-column prop="taskCode" label="考核代码" width="198" />
      <el-table-column prop="taskName" label="考核名称" min-width="140" show-overflow-tooltip />
      <el-table-column prop="cycleTemplateName" label="评价周期" width="120" show-overflow-tooltip>
        <template #default="{ row }">{{ row.cycleTemplateName || labelOf(periodTypeMap, row.periodType) }}</template>
      </el-table-column>
      <el-table-column prop="assessCategory" label="评价方法" width="120" show-overflow-tooltip>
        <template #default="{ row }">{{ assessCategoryLabel(row.assessCategory) }}</template>
      </el-table-column>
      <el-table-column label="起止时间" width="210">
        <template #default="{ row }">{{ row.startDate }} —— {{ row.endDate }}</template>
      </el-table-column>
      <el-table-column prop="totalScore" label="总分" width="70" align="center" />
      <el-table-column prop="assessPhase" label="考核阶段" width="90" align="center">
        <template #default="{ row }">
          <el-tag :type="phaseTagType(row.assessPhase)" size="small">
            {{ row.assessPhaseName || labelOf(assessPhaseMap, row.assessPhase) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="status" label="运行状态" width="90" align="center">
        <template #default="{ row }">
          <el-tag :type="runStatusTagType(row.status)" size="small">
            {{ row.statusName || labelOf(periodStatusMap, row.status) || row.status }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="180" fixed="right">
        <template #default="{ row }">
          <el-button type="primary" link @click="openView(row)">查看</el-button>
          <el-button v-if="row.status === 'PENDING'" type="primary" link @click="openDialog(row)">编辑</el-button>
          <el-button type="primary" link @click="openConfig(row)">配置</el-button>
        </template>
      </el-table-column>
    </ListTable>

    <el-pagination
      class="pager"
      background
      layout="total, prev, pager, next, sizes"
      :total="total"
      v-model:current-page="page"
      v-model:page-size="size"
      :page-sizes="[10, 20, 50]"
      @current-change="loadData"
      @size-change="loadData"
    />
  </el-card>

  <el-dialog
    v-model="dialogVisible"
    :title="form.id ? '修改考核信息' : '添加考核信息'"
    width="900px"
    top="5vh"
    destroy-on-close
    @closed="resetDialogForm"
  >
    <el-form ref="formRef" :model="form" :rules="rules" label-width="110px">
      <el-row :gutter="16">
        <el-col :span="12">
          <el-form-item v-if="form.id" label="考核代码">
            <el-input v-model="form.taskCode" disabled />
          </el-form-item>
          <el-form-item v-else label="考核代码">
            <el-input value="保存后自动生成" disabled />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="考核名称" prop="taskName">
            <el-input v-model="form.taskName" maxlength="128" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-form-item label="评价方法" prop="assessCategory">
        <el-select v-model="form.assessCategory" style="width:100%">
          <el-option label="业务系统评价" value="REGION" />
          <el-option label="部门评价" value="DEPT" />
          <el-option label="岗位评价" value="POST" />
        </el-select>
      </el-form-item>
      <el-form-item label="评价周期" prop="cycleTemplateId">
        <el-select
          v-model="form.cycleTemplateId"
          placeholder="请选择评价周期（在「评价周期」模块中配置）"
          filterable
          style="width:100%"
          @change="onTemplateChange"
        >
          <el-option
            v-for="t in periodOptions"
            :key="t.id"
            :label="`${t.periodName}（${labelOf(periodTypeMap, t.periodType)}）`"
            :value="t.id"
          />
        </el-select>
      </el-form-item>
      <el-row :gutter="16">
        <el-col :span="12">
          <el-form-item label="开始时间" prop="startDate">
            <el-date-picker v-model="form.startDate" type="date" value-format="YYYY-MM-DD" style="width:100%" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="结束时间" prop="endDate">
            <el-date-picker v-model="form.endDate" type="date" value-format="YYYY-MM-DD" style="width:100%" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-form-item label="考核说明">
        <el-input v-model="form.description" type="textarea" :rows="2" maxlength="2000" show-word-limit />
      </el-form-item>

      <el-divider content-position="left">考核内容</el-divider>
      <el-form-item label="内容类型">
        <el-radio-group v-model="form.contentMode">
          <el-radio label="INDICATOR">评价指标</el-radio>
          <el-radio label="CUSTOM">自定义</el-radio>
        </el-radio-group>
      </el-form-item>
      <el-form-item label="总分">
        <el-input-number v-model="form.totalScore" :min="1" :max="1000" :precision="2" style="width:160px" />
        <span class="score-hint">各分项分值之和须等于总分</span>
      </el-form-item>

      <div v-show="form.contentMode === 'INDICATOR'" class="content-block">
        <div class="content-toolbar">
          <el-button type="primary" size="small" @click="openIndicatorDialog">选择评价指标</el-button>
          <span class="score-sum">指标合计：{{ indicatorScoreSum }} / {{ form.totalScore }}</span>
        </div>
        <el-table :data="indicatorItems" border size="small" class="content-table-fixed" empty-text="请点击「选择评价指标」">
          <el-table-column prop="indicatorCode" label="指标代码" width="80" />
          <el-table-column prop="indicatorName" label="二级指标" min-width="100" show-overflow-tooltip />
          <el-table-column label="数据来源" width="80" align="center">
            <template #default="{ row }">
              {{ row.dataSourceType === 'SYSTEM' ? '系统' : '人工' }}
            </template>
          </el-table-column>
          <el-table-column label="考核内容" min-width="100">
            <template #default="{ row }">
              <el-input v-model="row.assessContent" type="textarea" :rows="2" placeholder="考核内容" />
            </template>
          </el-table-column>
          <el-table-column label="评价标准" min-width="100">
            <template #default="{ row }">
              <el-input v-model="row.evaluationStandard" type="textarea" :rows="2" placeholder="评价标准" />
            </template>
          </el-table-column>
          <el-table-column label="分值" width="150">
            <template #default="{ row }">
              <el-input-number v-model="row.scoreWeight" :min="0" :max="form.totalScore" :precision="2" size="small" style="width:100%" />
            </template>
          </el-table-column>
          <el-table-column label="支持附件" width="90" align="center">
            <template #default="{ row }">
              <el-switch v-model="row.allowAttachment" :active-value="1" :inactive-value="0" size="small" />
            </template>
          </el-table-column>
          <el-table-column label="操作" width="120" fixed="right">
            <template #default="{ row, $index }">
              <el-button v-if="row.dataSourceType === 'SYSTEM'" type="primary" link @click="openSystemConfig(row)">配置</el-button>
              <el-button type="danger" link @click="indicatorItems.splice($index, 1)">移除</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <div v-show="form.contentMode === 'CUSTOM'" class="content-block">
        <div class="content-toolbar">
          <el-button type="primary" size="small" @click="addCustomRow">添加自定义项</el-button>
          <span class="score-sum">自定义合计：{{ customScoreSum }} / {{ form.totalScore }}</span>
        </div>
        <el-table :data="customItems" border size="small" class="content-table-fixed" empty-text="请点击「添加自定义项」">
          <el-table-column label="考核内容" min-width="140">
            <template #default="{ row }">
              <el-input v-model="row.customContent" type="textarea" :rows="2" placeholder="请输入考核内容" />
            </template>
          </el-table-column>
          <el-table-column label="评价标准" min-width="140">
            <template #default="{ row }">
              <el-input v-model="row.scoringStandard" type="textarea" :rows="2" placeholder="请输入评价标准" />
            </template>
          </el-table-column>
          <el-table-column label="分值" width="150">
            <template #default="{ row }">
              <el-input-number v-model="row.scoreWeight" :min="0" :max="form.totalScore" :precision="2" size="small" style="width:100%" />
            </template>
          </el-table-column>
          <el-table-column label="支持附件" width="90" align="center">
            <template #default="{ row }">
              <el-switch v-model="row.allowAttachment" :active-value="1" :inactive-value="0" size="small" />
            </template>
          </el-table-column>
          <el-table-column label="操作" width="70">
            <template #default="{ $index }">
              <el-button type="danger" link @click="customItems.splice($index, 1)">删除</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </el-form>
    <template #footer>
      <el-button type="primary" :loading="saving" @click="handleSave">确定</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="configVisible" title="考核范围配置" width="640px" destroy-on-close>
    <el-form label-width="100px">
      <el-form-item label="考核主体">
        <el-select v-model="configSubjectUserId" filterable clearable placeholder="选择用户（单选）" style="width:100%">
          <el-option v-for="u in userOptions" :key="'s-' + u.id" :label="`${u.realName}（${u.username}）`" :value="u.id" />
        </el-select>
      </el-form-item>
      <el-form-item label="考核对象">
        <el-select v-model="configTargetUserIds" multiple filterable placeholder="选择用户（可多选）" style="width:100%">
          <el-option v-for="u in userOptions" :key="u.id" :label="`${u.realName}（${u.username}）`" :value="u.id" />
        </el-select>
        <div class="scope-actions">
          <el-select v-model="configBatchRoleId" filterable clearable placeholder="选择角色批量加入" size="small" style="width:200px;margin-right:8px">
            <el-option v-for="r in roleOptions" :key="r.id" :label="r.roleName" :value="r.id" />
          </el-select>
          <el-button size="small" link type="primary" @click="batchAddUsersByRole">将当前角色下的用户全部加入</el-button>
          <el-button size="small" link @click="configTargetUserIds = []">清空</el-button>
        </div>
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="configVisible = false">取消</el-button>
      <el-button type="primary" :loading="configSaving" @click="saveConfig">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="viewVisible" title="查看考核信息" width="920px" top="5vh" destroy-on-close>
    <el-descriptions v-if="viewData" :column="2" border size="small">
      <el-descriptions-item label="考核代码">{{ viewData.taskCode }}</el-descriptions-item>
      <el-descriptions-item label="考核名称">{{ viewData.taskName }}</el-descriptions-item>
      <el-descriptions-item label="评价方法">{{ assessCategoryLabel(viewData.assessCategory) }}</el-descriptions-item>
      <el-descriptions-item label="评价周期">{{ viewData.cycleTemplateName || labelOf(periodTypeMap, viewData.periodType) }}</el-descriptions-item>
      <el-descriptions-item label="考核阶段">{{ viewData.assessPhaseName }}</el-descriptions-item>
      <el-descriptions-item label="运行状态">{{ viewData.statusName || labelOf(periodStatusMap, viewData.status) }}</el-descriptions-item>
      <el-descriptions-item label="起止时间" :span="2">{{ viewData.startDate }} —— {{ viewData.endDate }}</el-descriptions-item>
      <el-descriptions-item label="总分">{{ viewData.totalScore }}</el-descriptions-item>
      <el-descriptions-item label="内容类型">{{ contentModeLabel(viewData.contentMode) }}</el-descriptions-item>
      <el-descriptions-item label="考核说明" :span="2">{{ viewData.description || '-' }}</el-descriptions-item>
      <el-descriptions-item label="考核主体" :span="2">
        {{ (viewData.scopeSubjectNames || []).join('、') || '未配置' }}
      </el-descriptions-item>
      <el-descriptions-item label="考核对象" :span="2">
        {{ (viewData.scopeTargetNames || []).join('、') || '未配置' }}
      </el-descriptions-item>
    </el-descriptions>
    <el-divider v-if="viewData?.items?.length" content-position="left">考核内容</el-divider>
    <el-table v-if="viewData?.items?.length" :data="viewData.items" border size="small">
      <el-table-column prop="itemType" label="类型" width="80">
        <template #default="{ row }">{{ row.itemType === 'CUSTOM' ? '自定义' : '指标' }}</template>
      </el-table-column>
      <el-table-column prop="indicatorCode" label="指标代码" width="90" />
      <el-table-column prop="indicatorName" label="名称/内容" min-width="120">
        <template #default="{ row }">{{ row.indicatorName || row.customContent }}</template>
      </el-table-column>
      <el-table-column prop="assessContent" label="考核内容" min-width="140" show-overflow-tooltip>
        <template #default="{ row }">{{ row.assessContent || row.customContent || '-' }}</template>
      </el-table-column>
      <el-table-column prop="evaluationStandard" label="评价标准" min-width="140" show-overflow-tooltip>
        <template #default="{ row }">{{ row.evaluationStandard || row.scoringStandard || '-' }}</template>
      </el-table-column>
      <el-table-column label="数据来源" width="90" align="center">
        <template #default="{ row }">
          {{ row.itemType === 'CUSTOM' ? '-' : (row.dataSourceType === 'SYSTEM' ? '系统' : '人工') }}
        </template>
      </el-table-column>
      <el-table-column prop="scoreWeight" label="分值" width="70" align="center" />
      <el-table-column label="指标SQL" min-width="160" show-overflow-tooltip>
        <template #default="{ row }">
          {{ row.itemType !== 'CUSTOM' && row.dataSourceType === 'SYSTEM' ? (row.querySql || '-') : '-' }}
        </template>
      </el-table-column>
      <el-table-column label="支持附件" width="90" align="center">
        <template #default="{ row }">{{ row.allowAttachment === 1 ? '是' : '否' }}</template>
      </el-table-column>
    </el-table>
  </el-dialog>

  <el-dialog v-model="indicatorDialogVisible" title="选择评价指标" width="720px" append-to-body destroy-on-close @opened="syncIndicatorPickSelection">
    <div class="tree-toolbar">
      <el-button size="small" @click="selectAllIndicators">全选二级指标</el-button>
      <el-button size="small" @click="clearIndicatorCheck">清空</el-button>
    </div>
    <el-table
      ref="indicatorPickTableRef"
      :data="indicatorPickRows"
      border
      size="small"
      max-height="420"
      row-key="treeKey"
      @selection-change="onIndicatorPickChange"
    >
      <el-table-column type="selection" width="45" />
      <el-table-column prop="l1Name" label="一级指标" min-width="120" show-overflow-tooltip />
      <el-table-column label="二级指标" min-width="140" show-overflow-tooltip>
        <template #default="{ row }">{{ row.code }} {{ row.name }}</template>
      </el-table-column>
      <el-table-column label="数据来源" width="90" align="center">
        <template #default="{ row }">{{ isSystemTemplate(row.reportTemplate) ? '系统' : '人工' }}</template>
      </el-table-column>
    </el-table>
    <template #footer>
      <el-button @click="indicatorDialogVisible = false">取消</el-button>
      <el-button type="primary" @click="confirmIndicators">确定</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="systemConfigVisible" title="系统取数配置" width="720px" append-to-body destroy-on-close>
    <el-form label-width="100px">
      <el-form-item label="数据源">
        <el-select v-model="systemConfigForm.datasourceId" filterable placeholder="请选择数据源" style="width:100%" @change="onConfigDatasourceChange">
          <el-option v-for="ds in datasourceOptions" :key="ds.id" :label="ds.name" :value="ds.id" />
        </el-select>
      </el-form-item>
      <el-form-item label="数据库">
        <el-select v-model="systemConfigForm.dbCatalog" filterable allow-create default-first-option placeholder="请选择数据库" style="width:100%">
          <el-option v-for="db in databaseOptions" :key="db" :label="db" :value="db" />
        </el-select>
      </el-form-item>
      <el-form-item label="SQL">
        <el-input v-model="systemConfigForm.querySql" type="textarea" :rows="6" class="sql-editor" placeholder="支持单表或多表 SQL 查询" />
        <div class="sql-actions">
          <el-button size="small" type="primary" :loading="previewing" @click="handleSqlPreview">预览执行结果</el-button>
        </div>
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="systemConfigVisible = false">取消</el-button>
      <el-button type="primary" @click="saveSystemConfig">确定</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="previewVisible" title="SQL 预览结果" width="800px" append-to-body destroy-on-close>
    <div v-if="previewMeta.elapsedMs != null" class="preview-meta">
      共 {{ previewMeta.rowCount }} 行，耗时 {{ previewMeta.elapsedMs }} ms
      <span v-if="previewMeta.truncated">（结果已截断）</span>
    </div>
    <el-table :data="previewRows" border size="small" max-height="400">
      <el-table-column v-for="col in previewColumns" :key="col" :prop="col" :label="col" min-width="120" show-overflow-tooltip />
    </el-table>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, computed, onMounted, nextTick } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import ListTable from '@/components/ListTable.vue'
import { taskApi, periodApi, roleApi, datasourceApi, indicatorApi, userApi } from '@/api'
import { assessPhaseMap, periodTypeMap, periodStatusMap, labelOf } from '@/utils/dict'
import { endAfterStartRule } from '@/utils/validators'
import { compareIndicatorCode } from '@/utils/indicatorCode'

const loading = ref(false)
const saving = ref(false)
const tableData = ref([])
const total = ref(0)
const page = ref(1)
const size = ref(10)
const selectedRow = ref(null)
const selectedRows = ref([])
const tableRef = ref()
const dialogVisible = ref(false)
const formRef = ref()
const periodOptions = ref([])

const indicatorDialogVisible = ref(false)
const indicatorPickTableRef = ref()
const indicatorTree = ref([])
const indicatorPickSelection = ref([])
const indicatorItems = ref([])
const customItems = ref([])
const configVisible = ref(false)
const configSaving = ref(false)
const configPeriodId = ref(null)
const roleOptions = ref([])
const configSubjectUserId = ref(null)
const configTargetUserIds = ref([])
const configBatchRoleId = ref(null)
const userOptions = ref([])

const viewVisible = ref(false)
const viewData = ref(null)

const systemConfigVisible = ref(false)
const systemConfigRow = ref(null)
const systemConfigForm = reactive({
  datasourceId: null,
  dbCatalog: '',
  dbSchema: '',
  dbTableName: '',
  querySql: ''
})
const datasourceOptions = ref([])
const databaseOptions = ref([])
const tableOptions = ref([])
const previewVisible = ref(false)
const previewing = ref(false)
const previewColumns = ref([])
const previewRows = ref([])
const previewMeta = reactive({ rowCount: 0, elapsedMs: null, truncated: false })

const query = reactive({ taskName: '', assessCategory: '' })

function assessCategoryLabel(v) {
  return { REGION: '业务系统评价', DEPT: '部门评价', POST: '岗位评价' }[v] || v || '-'
}

function contentModeLabel(v) {
  return { INDICATOR: '评价指标', CUSTOM: '自定义' }[v] || v || '-'
}

function todayStr() {
  const d = new Date()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${d.getFullYear()}-${m}-${day}`
}

const defaultForm = () => ({
  id: null,
  taskCode: '',
  taskName: '',
  cycleTemplateId: null,
  periodType: 'HALF_YEAR',
  startDate: todayStr(),
  endDate: todayStr(),
  description: '',
  assessCategory: 'DEPT',
  status: 'PENDING',
  contentMode: 'INDICATOR',
  totalScore: 100,
  allowAttachment: 0
})
const form = reactive(defaultForm())

const rules = {
  taskName: [{ required: true, message: '请输入考核名称', trigger: 'blur' }],
  assessCategory: [{ required: true, message: '请选择评价方法', trigger: 'change' }],
  cycleTemplateId: [{ required: true, message: '请选择评价周期', trigger: 'change' }],
  startDate: [{ required: true, message: '请选择开始时间', trigger: 'change' }],
  endDate: [
    { required: true, message: '请选择结束时间', trigger: 'change' },
    endAfterStartRule(() => form.startDate)
  ]
}

const indicatorScoreSum = computed(() =>
  indicatorItems.value.reduce((s, r) => s + (Number(r.scoreWeight) || 0), 0).toFixed(2)
)
const customScoreSum = computed(() =>
  customItems.value.reduce((s, r) => s + (Number(r.scoreWeight) || 0), 0).toFixed(2)
)

const indicatorPickRows = computed(() => {
  const rows = []
  const walk = (nodes, l1Name = '') => {
    ;(nodes || []).forEach(n => {
      if (n.nodeType === 'L1') {
        walk(n.children, n.name)
      } else if (n.nodeType === 'L2') {
        rows.push({ ...n, l1Name })
      }
    })
  }
  walk(indicatorTree.value)
  return rows
})

function sortIndicatorItems() {
  indicatorItems.value.sort((a, b) => compareIndicatorCode(a.indicatorCode, b.indicatorCode))
}

function isSystemTemplate(template) {
  return template === 'SYSTEM' || template === 'DATA_COUNT' || template === 'PERCENT_SCORE'
}

function newIndicatorRow(node, weight = 0) {
  const system = isSystemTemplate(node.reportTemplate)
  return {
    itemType: 'INDICATOR',
    l1Id: node.parentId,
    l2Id: node.id,
    indicatorCode: node.code,
    indicatorName: node.name,
    dataSourceType: system ? 'SYSTEM' : 'MANUAL',
    datasourceId: null,
    dbCatalog: '',
    dbSchema: '',
    dbTableName: '',
    querySql: '',
    assessContent: node.assessCriteria || '',
    evaluationStandard: node.scoringStandard || '',
    scoreWeight: weight,
    scoreRatio: 0,
    allowAttachment: 0
  }
}

function runStatusTagType(status) {
  if (status === 'ACTIVE') return 'success'
  if (status === 'PAUSED') return 'warning'
  if (status === 'PENDING') return 'info'
  if (status === 'CLOSED') return 'info'
  return ''
}

function phaseTagType(phase) {
  if (phase === 'IN_PROGRESS') return 'success'
  if (phase === 'NOT_STARTED') return 'warning'
  if (phase === 'FINISHED') return 'info'
  if (phase === 'PAUSED') return 'warning'
  return ''
}

function buildTreeNodes(nodes) {
  return (nodes || []).map(n => ({
    treeKey: `${n.nodeType}-${n.id}`,
    label: n.nodeType === 'L1' ? `[一级] ${n.name}` : `${n.code} ${n.name}`,
    nodeType: n.nodeType,
    id: n.id,
    parentId: n.parentId,
    code: n.code,
    name: n.name,
    score: n.score,
    reportTemplate: n.reportTemplate,
    assessCriteria: n.assessCriteria,
    scoringStandard: n.scoringStandard,
    disabled: n.nodeType === 'L1',
    children: buildTreeNodes(n.children)
  }))
}

async function loadPeriodOptions() {
  const res = await periodApi.options()
  periodOptions.value = res.data || []
}

async function loadIndicatorTree() {
  const res = await taskApi.indicatorTree()
  indicatorTree.value = buildTreeNodes(res.data || [])
}

async function loadData() {
  loading.value = true
  try {
    const res = await taskApi.page({
      page: page.value,
      size: size.value,
      taskName: query.taskName || undefined,
      assessCategory: query.assessCategory || undefined
    })
    tableData.value = res.data?.records || []
    total.value = res.data?.total || 0
  } finally {
    loading.value = false
  }
}

function resetQuery() {
  query.taskName = ''
  query.assessCategory = ''
  page.value = 1
  loadData()
}

function onTemplateChange(id) {
  const t = periodOptions.value.find(p => p.id === id)
  if (t) {
    form.periodType = t.periodType
    if (!form.startDate && t.startDate) form.startDate = t.startDate
    if (!form.endDate && t.endDate) form.endDate = t.endDate
  }
}

function addCustomRow() {
  customItems.value.push({
    itemType: 'CUSTOM',
    customContent: '',
    scoringStandard: '',
    scoreWeight: 0,
    scoreRatio: 0,
    allowAttachment: 0
  })
}

function openIndicatorDialog() {
  indicatorDialogVisible.value = true
}

function onIndicatorPickChange(rows) {
  indicatorPickSelection.value = rows || []
}

function syncIndicatorPickSelection() {
  nextTick(() => {
    const table = indicatorPickTableRef.value
    if (!table) return
    table.clearSelection()
    const selectedIds = new Set(indicatorItems.value.map(i => i.l2Id))
    indicatorPickRows.value.forEach(row => {
      if (selectedIds.has(row.id)) {
        table.toggleRowSelection(row, true)
      }
    })
  })
}

function selectAllIndicators() {
  indicatorPickTableRef.value?.clearSelection()
  indicatorPickRows.value.forEach(row => {
    indicatorPickTableRef.value?.toggleRowSelection(row, true)
  })
}

function clearIndicatorCheck() {
  indicatorPickTableRef.value?.clearSelection()
}

function confirmIndicators() {
  const l2Nodes = indicatorPickSelection.value.filter(n => n.nodeType === 'L2')
  const existing = new Set(indicatorItems.value.map(i => i.l2Id))
  const n = l2Nodes.length
  const per = n > 0 ? Math.round((form.totalScore / n) * 100) / 100 : 0
  let remain = form.totalScore
  l2Nodes.forEach((node, idx) => {
    if (existing.has(node.id)) return
    const weight = idx === n - 1 ? remain : per
    remain -= weight
    const row = newIndicatorRow(node, weight)
    indicatorItems.value.push(row)
  })
  sortIndicatorItems()
  indicatorDialogVisible.value = false
}

function buildPayloadItems() {
  const mode = form.contentMode
  const items = []
  if (mode === 'INDICATOR') {
    indicatorItems.value.forEach((row, i) => {
      items.push({ ...row, sortOrder: i })
    })
  } else if (mode === 'CUSTOM') {
    customItems.value.forEach((row, i) => {
      items.push({ ...row, itemType: 'CUSTOM', sortOrder: i })
    })
  }
  return items
}

function resetDialogForm() {
  indicatorItems.value = []
  customItems.value = []
}

async function openDialog(row) {
  Object.assign(form, defaultForm())
  indicatorItems.value = []
  customItems.value = []
  if (row) {
    const res = await taskApi.get(row.id)
    const d = res.data
    Object.assign(form, {
      id: d.id,
      taskCode: d.taskCode,
      taskName: d.taskName,
      cycleTemplateId: d.cycleTemplateId,
      periodType: d.periodType,
      startDate: d.startDate,
      endDate: d.endDate,
      description: d.description || '',
      assessCategory: d.assessCategory || 'DEPT',
      contentMode: d.contentMode || 'INDICATOR',
      totalScore: d.totalScore ?? 100,
      allowAttachment: d.allowAttachment ?? 0
    })
    ;(d.items || []).forEach(item => {
      const row = {
        ...item,
        dataSourceType: item.dataSourceType || 'MANUAL',
        allowAttachment: item.allowAttachment ?? 0,
        scoreRatio: item.scoreRatio ?? 0
      }
      if (item.itemType === 'CUSTOM') {
        customItems.value.push(row)
      } else {
        indicatorItems.value.push(row)
      }
    })
    sortIndicatorItems()
  }
  dialogVisible.value = true
}

async function handleSave() {
  await formRef.value?.validate()
  if (form.startDate > form.endDate) {
    ElMessage.warning('开始时间不能晚于结束时间')
    return
  }
  const items = buildPayloadItems()
  for (const row of items) {
    if (row.itemType === 'INDICATOR') {
      if (!row.assessContent?.trim()) {
        ElMessage.warning(`请填写指标「${row.indicatorName}」的考核内容`)
        return
      }
      if (!row.evaluationStandard?.trim()) {
        ElMessage.warning(`请填写指标「${row.indicatorName}」的评价标准`)
        return
      }
    }
    if (row.itemType === 'CUSTOM') {
      if (!row.customContent?.trim()) {
        ElMessage.warning('请填写自定义考核内容')
        return
      }
      if (!row.scoringStandard?.trim()) {
        ElMessage.warning('请填写自定义评价标准')
        return
      }
    }
  }
  if (items.length > 0) {
    const sum = items.reduce((s, r) => s + (Number(r.scoreWeight) || 0), 0)
    const total = Number(form.totalScore) || 100
    if (Math.abs(sum - total) > 0.01) {
      ElMessage.warning(`分值合计 ${sum.toFixed(2)} 须等于总分 ${total}，不能高于或低于总分`)
      return
    }
  }
  saving.value = true
  try {
    const payload = {
      ...form,
      items,
      description: form.description
    }
    let taskId = form.id
    if (form.id) {
      await taskApi.update(form.id, payload)
      ElMessage.success('已更新')
    } else {
      const res = await taskApi.create(payload)
      taskId = res.data?.id
      ElMessage.success('已添加')
    }
    dialogVisible.value = false
    loadData()
  } finally {
    saving.value = false
  }
}

async function handleBatchDelete() {
  if (!selectedRows.value.length) return
  await ElMessageBox.confirm(`确定删除选中的 ${selectedRows.value.length} 条考核？`, '提示', { type: 'warning' })
  await taskApi.batchDelete(selectedRows.value.map(r => r.id))
  ElMessage.success('已删除')
  selectedRows.value = []
  loadData()
}

async function handleBatchPause() {
  if (!selectedRows.value.length) return
  await taskApi.batchPause(selectedRows.value.map(r => r.id))
  ElMessage.success('已暂停')
  loadData()
}

async function isTaskConfigured(periodId) {
  const res = await taskApi.getScope(periodId)
  const data = res.data || {}
  const hasSubject = !!data.selectedSubjectUserId || !!data.selectedSubjectRoleId
  const hasTarget = (data.selectedTargetUserIds?.length > 0)
    || (data.selectedTargetRoleIds?.length > 0)
  return hasSubject && hasTarget
}

async function handleBatchStart() {
  if (!selectedRows.value.length) return
  for (const row of selectedRows.value) {
    if (!(await isTaskConfigured(row.id))) {
      ElMessage.warning('该考核任务还未"配置"，请"配置"后再启动！')
      return
    }
  }
  try {
    await taskApi.batchStart(selectedRows.value.map(r => r.id))
    ElMessage.success('已开启')
    loadData()
  } catch (e) {
    // 错误信息由 request 拦截器展示
  }
}

async function loadRoleOptions() {
  const res = await roleApi.all()
  roleOptions.value = res.data || []
}

async function loadUserOptions() {
  const res = await userApi.page({ page: 1, size: 500, status: 1 })
  userOptions.value = res.data?.records || []
}

async function batchAddUsersByRole() {
  if (!configBatchRoleId.value) {
    ElMessage.warning('请先选择要批量加入的角色')
    return
  }
  const res = await roleApi.userIds(configBatchRoleId.value)
  const ids = res.data || []
  configTargetUserIds.value = [...new Set([...configTargetUserIds.value, ...ids])]
  ElMessage.success(`已加入 ${ids.length} 名用户`)
}

async function openConfig(row) {
  configPeriodId.value = row.id
  await Promise.all([loadRoleOptions(), loadUserOptions()])
  const res = await taskApi.getScope(row.id)
  const data = res.data || {}
  configSubjectUserId.value = data.selectedSubjectUserId || null
  configTargetUserIds.value = [...(data.selectedTargetUserIds || [])]
  configBatchRoleId.value = null
  configVisible.value = true
}

async function saveConfig() {
  if (!configSubjectUserId.value) {
    ElMessage.warning('请选择考核主体用户')
    return
  }
  if (!configTargetUserIds.value.length) {
    ElMessage.warning('请选择考核对象')
    return
  }
  configSaving.value = true
  try {
    await taskApi.saveScope(configPeriodId.value, {
      subjectUserId: configSubjectUserId.value,
      targetUserIds: configTargetUserIds.value
    })
    ElMessage.success('配置已保存')
    configVisible.value = false
    loadData()
  } finally {
    configSaving.value = false
  }
}

async function openView(row) {
  const res = await taskApi.get(row.id)
  viewData.value = res.data
  viewVisible.value = true
}

async function loadDatasourceOptions() {
  const res = await datasourceApi.page({ page: 1, size: 200 })
  datasourceOptions.value = res.data?.records || []
}

async function openSystemConfig(row) {
  systemConfigRow.value = row
  const tables = row.dbTableName
    ? String(row.dbTableName).split(',').map(s => s.trim()).filter(Boolean)
    : []
  Object.assign(systemConfigForm, {
    datasourceId: row.datasourceId || null,
    dbCatalog: row.dbCatalog || '',
    dbSchema: row.dbSchema || '',
    dbTableName: tables,
    querySql: row.querySql || ''
  })
  databaseOptions.value = []
  tableOptions.value = []
  await loadDatasourceOptions()
  if (systemConfigForm.datasourceId) {
    await loadDatabaseOptions()
    if (systemConfigForm.dbCatalog) {
      await loadTableOptions()
    }
  }
  systemConfigVisible.value = true
}

async function onConfigDatasourceChange() {
  systemConfigForm.dbCatalog = ''
  systemConfigForm.dbSchema = ''
  systemConfigForm.dbTableName = []
  databaseOptions.value = []
  tableOptions.value = []
  const ds = datasourceOptions.value.find(d => d.id === systemConfigForm.datasourceId)
  if (ds?.databaseName) {
    systemConfigForm.dbCatalog = ds.databaseName
  }
  await loadDatabaseOptions()
  if (systemConfigForm.dbCatalog) {
    await loadTableOptions()
  }
}

async function onConfigDatabaseChange() {
  systemConfigForm.dbTableName = []
  await loadTableOptions()
}

async function loadDatabaseOptions() {
  if (!systemConfigForm.datasourceId) return
  const res = await datasourceApi.metadata(systemConfigForm.datasourceId, {})
  const data = res.data || {}
  const opts = []
  ;(data.catalogs || []).forEach(c => opts.push(c.name))
  if (!opts.length) {
    ;(data.schemas || []).forEach(s => opts.push(s.name))
  }
  const ds = datasourceOptions.value.find(d => d.id === systemConfigForm.datasourceId)
  if (ds?.databaseName && !opts.includes(ds.databaseName)) {
    opts.unshift(ds.databaseName)
  }
  if (systemConfigForm.dbCatalog && !opts.includes(systemConfigForm.dbCatalog)) {
    opts.unshift(systemConfigForm.dbCatalog)
  }
  databaseOptions.value = opts
}

async function loadTableOptions() {
  if (!systemConfigForm.datasourceId) return
  const ds = datasourceOptions.value.find(d => d.id === systemConfigForm.datasourceId)
  if (!systemConfigForm.dbCatalog && ds?.databaseName) {
    systemConfigForm.dbCatalog = ds.databaseName
  }
  const res = await datasourceApi.metadata(systemConfigForm.datasourceId, {
    catalog: systemConfigForm.dbCatalog || undefined,
    schema: systemConfigForm.dbSchema || undefined
  })
  const data = res.data || {}
  if (!systemConfigForm.dbSchema && data.schemas?.length === 1) {
    systemConfigForm.dbSchema = data.schemas[0].name
  }
  tableOptions.value = (data.tables || []).map(t => t.name)
}

function onConfigTableChange(tableNames) {
  if (!tableNames?.length) return
  if (!systemConfigForm.querySql) {
    const schemaPrefix = systemConfigForm.dbSchema ? `${systemConfigForm.dbSchema}.` : ''
    if (tableNames.length === 1) {
      systemConfigForm.querySql = `SELECT * FROM ${schemaPrefix}${tableNames[0]} LIMIT 50`
    } else {
      systemConfigForm.querySql = tableNames.map(t => `SELECT * FROM ${schemaPrefix}${t} LIMIT 50`).join(';\n')
    }
  }
}

function saveSystemConfig() {
  if (!systemConfigRow.value) return
  const tables = Array.isArray(systemConfigForm.dbTableName)
    ? systemConfigForm.dbTableName.join(',')
    : systemConfigForm.dbTableName
  Object.assign(systemConfigRow.value, {
    ...systemConfigForm,
    dbTableName: tables
  })
  systemConfigVisible.value = false
  ElMessage.success('配置已保存')
}

async function handleSqlPreview() {
  if (!systemConfigForm.datasourceId || !systemConfigForm.querySql) {
    ElMessage.warning('请先选择数据源并填写 SQL')
    return
  }
  previewing.value = true
  previewColumns.value = []
  previewRows.value = []
  try {
    const res = await indicatorApi.sqlPreview({
      datasourceId: systemConfigForm.datasourceId,
      dbCatalog: systemConfigForm.dbCatalog,
      dbSchema: systemConfigForm.dbSchema,
      sql: systemConfigForm.querySql,
      maxRows: 50
    })
    const data = res.data || {}
    previewColumns.value = data.columns || []
    previewRows.value = (data.rows || []).map(r => {
      const row = {}
      previewColumns.value.forEach(c => { row[c] = r[c] })
      return row
    })
    previewMeta.rowCount = data.rowCount ?? previewRows.value.length
    previewMeta.elapsedMs = data.elapsedMs
    previewMeta.truncated = !!data.truncated
    previewVisible.value = true
  } finally {
    previewing.value = false
  }
}

onMounted(() => {
  loadPeriodOptions()
  loadIndicatorTree()
  loadData()
})
</script>

<style scoped>
.filter-form { margin-bottom: 8px; }
.toolbar { margin-bottom: 12px; display: flex; gap: 8px; flex-wrap: wrap; }
.toolbar-right { justify-content: flex-end; }
.attach-hint { margin-left: 12px; font-size: 12px; color: #909399; }
.pager { margin-top: 16px; justify-content: flex-end; }
.content-block { margin-bottom: 16px; }
.content-table-fixed { width: 100%; table-layout: fixed; }
.content-toolbar { margin-bottom: 8px; display: flex; align-items: center; gap: 12px; }
.score-sum { color: #666; font-size: 13px; }
.score-hint { margin-left: 12px; color: #999; font-size: 12px; }
.tree-toolbar { margin-bottom: 8px; }
.sql-editor { font-family: Consolas, Monaco, monospace; font-size: 13px; }
.sql-actions { margin-top: 8px; }
.preview-meta { font-size: 13px; color: #666; margin-bottom: 10px; }
.att-table { margin-top: 12px; }
.scope-section { margin-bottom: 8px; }
.scope-head { display: flex; align-items: center; gap: 12px; margin-bottom: 8px; }
.scope-title { font-weight: 600; margin-right: 8px; }
.scope-check-group { display: flex; flex-direction: column; gap: 6px; max-height: 200px; overflow-y: auto; }
.scope-check-item { margin-right: 0; }
.att-list { margin: 0; padding-left: 20px; color: #666; }
</style>
