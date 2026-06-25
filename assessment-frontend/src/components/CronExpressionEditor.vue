<template>
  <div class="cron-editor">
    <el-tabs v-model="activeTab" type="border-card">
      <el-tab-pane v-for="field in fields" :key="field.key" :label="field.label" :name="field.key">
        <el-radio-group v-model="fieldModes[field.key]" class="mode-group" @change="() => rebuildFromModes()">
          <el-radio label="every">每{{ field.unit }} 允许的通配符[, - * /]</el-radio>
          <el-radio label="range">
            周期从
            <el-input-number v-model="fieldRanges[field.key].from" :min="field.min" :max="field.max" size="small" controls-position="right" @change="() => onRangeChange(field.key)" />
            -
            <el-input-number v-model="fieldRanges[field.key].to" :min="field.min" :max="field.max" size="small" controls-position="right" @change="() => onRangeChange(field.key)" />
            {{ field.unitShort }}
          </el-radio>
          <el-radio label="step">
            从
            <el-input-number v-model="fieldSteps[field.key].from" :min="field.min" :max="field.max" size="small" controls-position="right" @change="() => onStepChange(field.key)" />
            {{ field.unitShort }}开始，每
            <el-input-number v-model="fieldSteps[field.key].step" :min="1" :max="field.max" size="small" controls-position="right" @change="() => onStepChange(field.key)" />
            {{ field.unitShort }}执行一次
          </el-radio>
          <el-radio label="specify">指定</el-radio>
        </el-radio-group>
        <div v-if="fieldModes[field.key] === 'specify'" class="spec-grid">
          <el-checkbox-group v-model="fieldChecks[field.key]" @change="() => onSpecifyChange(field.key)">
            <el-checkbox v-for="n in field.range" :key="n" :label="n - 1 + field.min">{{ n - 1 + field.min }}</el-checkbox>
          </el-checkbox-group>
        </div>
      </el-tab-pane>
    </el-tabs>

    <div class="expr-panel">
      <div class="expr-title">表达式</div>
      <table class="expr-table">
        <thead>
          <tr>
            <th v-for="f in fields" :key="f.key">{{ f.label }}</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td v-for="f in fields" :key="f.key">
              <el-input v-model="parts[f.key]" size="small" @change="emitExpression" />
            </td>
          </tr>
        </tbody>
      </table>
      <div class="expr-row">
        <span>Cron 表达式</span>
        <el-input :model-value="expressionText" readonly />
      </div>
      <div v-if="description" class="expr-desc">备注：{{ description }}</div>
    </div>
  </div>
</template>

<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { DEFAULT_CRON, describeCron } from '@/utils/cronDescribe'

const props = defineProps({
  modelValue: { type: String, default: DEFAULT_CRON }
})
const emit = defineEmits(['update:modelValue', 'desc-change'])

const activeTab = ref('second')

const fields = [
  { key: 'second', label: '秒', unit: '秒', unitShort: '秒', min: 0, max: 59, range: 60 },
  { key: 'minute', label: '分', unit: '分钟', unitShort: '分', min: 0, max: 59, range: 60 },
  { key: 'hour', label: '时', unit: '小时', unitShort: '时', min: 0, max: 23, range: 24 },
  { key: 'day', label: '日', unit: '日', unitShort: '日', min: 1, max: 31, range: 31 },
  { key: 'month', label: '月', unit: '月', unitShort: '月', min: 1, max: 12, range: 12 },
  { key: 'week', label: '周', unit: '周', unitShort: '周', min: 1, max: 7, range: 7 }
]

const parts = reactive({
  second: '*',
  minute: '*',
  hour: '*',
  day: '*',
  month: '*',
  week: '?'
})

const fieldModes = reactive({
  second: 'every', minute: 'every', hour: 'every', day: 'every', month: 'every', week: 'every'
})
const fieldRanges = reactive({
  second: { from: 0, to: 59 }, minute: { from: 0, to: 59 }, hour: { from: 0, to: 23 },
  day: { from: 1, to: 31 }, month: { from: 1, to: 12 }, week: { from: 1, to: 7 }
})
const fieldSteps = reactive({
  second: { from: 0, step: 1 }, minute: { from: 0, step: 1 }, hour: { from: 0, step: 1 },
  day: { from: 1, step: 1 }, month: { from: 1, step: 1 }, week: { from: 1, step: 1 }
})
const fieldChecks = reactive({
  second: [], minute: [], hour: [], day: [], month: [], week: []
})

const expressionText = computed(() =>
  [parts.second, parts.minute, parts.hour, parts.day, parts.month, parts.week].join(' ')
)
const description = computed(() => describeCron(expressionText.value))

function emitExpression() {
  const expr = expressionText.value
  emit('update:modelValue', expr)
  emit('desc-change', describeCron(expr))
}

function partToMode(key, val) {
  if (!val || val === '*') return 'every'
  if (val === '?') return 'every'
  if (val.includes('/')) return 'step'
  if (val.includes('-')) return 'range'
  if (val.includes(',')) return 'specify'
  if (/^\d+$/.test(val)) return 'specify'
  return 'every'
}

function parseToUi(key, val) {
  fieldModes[key] = partToMode(key, val)
  if (fieldModes[key] === 'range') {
    const [from, to] = val.split('-').map(Number)
    fieldRanges[key] = { from, to }
  } else if (fieldModes[key] === 'step') {
    const [start, step] = val.split('/')
    fieldSteps[key] = { from: start === '*' ? fields.find(f => f.key === key).min : Number(start), step: Number(step) }
  } else if (fieldModes[key] === 'specify') {
    fieldChecks[key] = val.split(',').map(Number)
  } else {
    fieldChecks[key] = []
  }
}

function rebuildFromModes() {
  fields.forEach(f => {
    const mode = fieldModes[f.key]
    if (mode === 'every') {
      parts[f.key] = f.key === 'week' ? '?' : '*'
    } else if (mode === 'range') {
      parts[f.key] = `${fieldRanges[f.key].from}-${fieldRanges[f.key].to}`
    } else if (mode === 'step') {
      parts[f.key] = `${fieldSteps[f.key].from}/${fieldSteps[f.key].step}`
    } else if (mode === 'specify') {
      const list = [...fieldChecks[f.key]].sort((a, b) => a - b)
      parts[f.key] = list.length ? list.join(',') : (f.key === 'week' ? '?' : '*')
    }
    if (f.key === 'week' && parts.week !== '?' && parts.week !== '*') {
      parts.day = '?'
    } else if (f.key === 'day' && parts.day !== '?' && parts.day !== '*') {
      parts.week = '?'
    }
  })
  emitExpression()
}

function onRangeChange(key) {
  fieldModes[key] = 'range'
  rebuildFromModes()
}
function onStepChange(key) {
  fieldModes[key] = 'step'
  rebuildFromModes()
}
function onSpecifyChange(key) {
  fieldModes[key] = 'specify'
  rebuildFromModes()
}

function parseExpression(expr) {
  const tokens = (expr || DEFAULT_CRON).trim().split(/\s+/)
  let keys = ['second', 'minute', 'hour', 'day', 'month', 'week']
  if (tokens.length === 5) {
    keys = ['minute', 'hour', 'day', 'month', 'week']
    tokens.unshift('0')
  }
  keys.forEach((k, i) => {
    parts[k] = tokens[i] || (k === 'week' ? '?' : '*')
    parseToUi(k, parts[k])
  })
}

watch(() => props.modelValue, val => {
  if (val && val !== expressionText.value) parseExpression(val)
}, { immediate: true })

watch(description, d => emit('desc-change', d))
</script>

<style scoped>
.cron-editor { border: 1px solid #ebeef5; border-radius: 4px; }
.mode-group { display: flex; flex-direction: column; align-items: flex-start; gap: 10px; padding: 8px 4px; }
.spec-grid { margin-top: 10px; max-height: 160px; overflow: auto; padding: 8px; background: #fafafa; border-radius: 4px; }
.spec-grid :deep(.el-checkbox) { width: 52px; margin-right: 6px; }
.expr-panel { padding: 12px; border-top: 1px solid #ebeef5; background: #f9fafc; }
.expr-title { font-weight: 600; margin-bottom: 8px; }
.expr-table { width: 100%; border-collapse: collapse; margin-bottom: 10px; font-size: 13px; }
.expr-table th, .expr-table td { border: 1px solid #dcdfe6; padding: 6px; text-align: center; }
.expr-row { display: flex; align-items: center; gap: 8px; }
.expr-row span { white-space: nowrap; font-size: 13px; color: #606266; }
.expr-desc { margin-top: 8px; font-size: 13px; color: #409eff; }
</style>
