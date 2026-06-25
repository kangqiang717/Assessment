<template>
  <el-table ref="innerRef" class="list-table" style="width: 100%" v-bind="$attrs">
    <slot />
  </el-table>
</template>

<script setup>
import { ref } from 'vue'

defineOptions({ inheritAttrs: false })

const innerRef = ref()

defineExpose({
  /** 透传 Element Plus Table 实例方法（树表展开等） */
  toggleRowExpansion: (...args) => innerRef.value?.toggleRowExpansion(...args),
  setCurrentRow: (...args) => innerRef.value?.setCurrentRow(...args),
  clearSelection: (...args) => innerRef.value?.clearSelection(...args),
  getTableRef: () => innerRef.value
})
</script>
