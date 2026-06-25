<template>
  <div class="rich-editor">
    <div ref="toolbarRef" class="toolbar-container" />
    <div ref="editorRef" class="editor-container" />
  </div>
</template>

<script setup>
import { onBeforeUnmount, onMounted, ref, shallowRef, watch } from 'vue'
import '@wangeditor/editor/dist/css/style.css'
import { createEditor, createToolbar } from '@wangeditor/editor'
import request from '@/utils/request'

const props = defineProps({
  modelValue: { type: String, default: '' }
})
const emit = defineEmits(['update:modelValue'])

const toolbarRef = ref()
const editorRef = ref()
const editor = shallowRef(null)

function uploadImage(file, insertFn) {
  const fd = new FormData()
  fd.append('file', file)
  request.post('/files/upload', fd, {
    headers: { 'Content-Type': 'multipart/form-data' }
  }).then(res => {
    const url = res.data?.url
    if (url) {
      const path = url.startsWith('/api') ? url : `/api${url.startsWith('/') ? '' : '/'}${url}`
      insertFn(path, file.name, path)
    }
  }).catch(() => {})
}

onMounted(() => {
  editor.value = createEditor({
    selector: editorRef.value,
    html: props.modelValue || '',
    config: {
      placeholder: '请输入内容…',
      MENU_CONF: {
        uploadImage: {
          customUpload: uploadImage
        }
      }
    },
    mode: 'default'
  })
  createToolbar({
    editor: editor.value,
    selector: toolbarRef.value,
    config: {
      excludeKeys: ['group-video', 'fullScreen']
    },
    mode: 'default'
  })
  editor.value.on('change', () => {
    emit('update:modelValue', editor.value.getHtml())
  })
})

watch(() => props.modelValue, val => {
  if (editor.value && val !== editor.value.getHtml()) {
    editor.value.setHtml(val || '')
  }
})

onBeforeUnmount(() => {
  editor.value?.destroy()
})

defineExpose({
  getHtml: () => editor.value?.getHtml() || ''
})
</script>

<style scoped>
.rich-editor { border: 1px solid #dcdfe6; border-radius: 4px; overflow: hidden; }
.toolbar-container { border-bottom: 1px solid #dcdfe6; }
.editor-container { min-height: 240px; }
</style>
