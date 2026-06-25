<template>
  <FillWorkbench :mode="mode" :list-tab="listTab" />
</template>

<script setup>
import FillWorkbench from './FillWorkbench.vue'

defineProps({
  mode: { type: String, default: 'fill' },
  listTab: { type: String, default: 'pending' }
})
</script>
