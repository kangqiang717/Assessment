<template>

  <div class="org-layout">

    <el-card shadow="never" class="org-tree-card">

      <template #header><span>组织机构</span></template>

      <el-tree

        :data="treeData"

        node-key="id"

        :props="{ label: 'orgName', children: 'children' }"

        highlight-current

        default-expand-all

        @node-click="onTreeClick"

      />

    </el-card>

    <div class="org-main">

      <CrudPage ref="pageRef" title="机构列表" :fetch-api="fetchPage" :query="query">

        <template #toolbar>

          <el-button type="primary" @click="openDialog()">新建</el-button>

          <el-upload :show-file-list="false" :http-request="handleImport" accept=".xlsx,.xls">

            <el-button>导入</el-button>

          </el-upload>

          <el-button @click="handleExport">导出</el-button>

        </template>

        <template #filter>

          <el-form :inline="true" :model="query">

            <el-form-item label="关键词">

              <el-input v-model="query.keyword" clearable placeholder="名称/编码" style="width:160px" />

            </el-form-item>

            <el-form-item>

              <el-button type="primary" @click="pageRef?.load()">查询</el-button>
              <el-button @click="resetListQuery">重置</el-button>

            </el-form-item>

          </el-form>

        </template>

        <el-table-column prop="orgCode" label="机构编码" width="120" />

        <el-table-column prop="orgName" label="组织机构名称" min-width="140" />

        <el-table-column prop="creditCode" label="统一社会信用代码" width="180" show-overflow-tooltip />

        <el-table-column prop="orgType" label="机构类型" width="110">

          <template #default="{ row }">{{ labelOf(orgTypeMap, row.orgType) }}</template>

        </el-table-column>

        <el-table-column prop="status" label="状态" width="80">

          <template #default="{ row }">

            <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ labelOf(enableStatusMap, row.status) }}</el-tag>

          </template>

        </el-table-column>

        <el-table-column prop="createdAt" label="创建时间" width="170" />

        <el-table-column label="操作" width="150" fixed="right">

          <template #default="{ row }">

            <el-button type="primary" link @click="openDialog(row)">编辑</el-button>

            <el-button type="danger" link @click="handleDelete(row)">删除</el-button>

          </template>

        </el-table-column>

      </CrudPage>

    </div>

  </div>



  <el-dialog v-model="dialogVisible" :title="form.id ? '编辑机构' : '新建机构'" width="560px" destroy-on-close>

    <el-form ref="formRef" :model="form" :rules="rules" label-width="130px">

      <el-form-item label="机构编码" prop="orgCode">

        <el-input v-model="form.orgCode" maxlength="64" :disabled="!!form.id" />

      </el-form-item>

      <el-form-item label="上级机构">

        <el-tree-select

          v-model="form.parentId"

          :data="treeSelectData"

          :props="{ label: 'orgName', value: 'id', children: 'children' }"

          check-strictly

          clearable

          placeholder="根节点留空"

          style="width:100%"

        />

      </el-form-item>

      <el-form-item label="组织机构名称" prop="orgName">

        <el-input v-model="form.orgName" maxlength="128" />

      </el-form-item>

      <el-form-item label="统一社会信用代码" prop="creditCode">

        <el-input v-model="form.creditCode" maxlength="18" placeholder="18位统一社会信用代码" />

      </el-form-item>

      <el-form-item label="组织机构类型" prop="orgType">

        <el-select v-model="form.orgType" style="width:100%">

          <el-option v-for="(v, k) in orgTypeMap" :key="k" :label="v" :value="k" />

        </el-select>

      </el-form-item>

      <el-form-item label="状态">

        <el-radio-group v-model="form.status">

          <el-radio :label="1">启用</el-radio>

          <el-radio :label="0">停用</el-radio>

        </el-radio-group>

      </el-form-item>

    </el-form>

    <template #footer>

      <el-button @click="dialogVisible = false">取消</el-button>

      <el-button type="primary" :loading="saving" @click="handleSave">保存</el-button>

    </template>

  </el-dialog>

</template>



<script setup>

import { ref, reactive, onMounted, computed } from 'vue'

import { ElMessage, ElMessageBox } from 'element-plus'

import CrudPage from '@/components/CrudPage.vue'

import { orgApi } from '@/api'

import { orgTypeMap, enableStatusMap, labelOf } from '@/utils/dict'

import { creditCodeRule } from '@/utils/validators'



const pageRef = ref()

const treeData = ref([])

const dialogVisible = ref(false)

const formRef = ref()

const saving = ref(false)

const selectedParentId = ref(null)



const queryDefaults = { parentId: null, keyword: '' }
const query = reactive({ ...queryDefaults })



const defaultForm = () => ({

  id: null,

  parentId: 0,

  orgName: '',

  creditCode: '',

  orgType: 'DEPT',

  orgCode: '',

  sortOrder: 0,

  introduction: '',

  status: 1

})

const form = reactive(defaultForm())



const rules = {

  orgName: [{ required: true, message: '请输入组织机构名称', trigger: 'blur' }],

  orgType: [{ required: true, message: '请选择机构类型', trigger: 'change' }],

  orgCode: [{ required: true, message: '请输入机构编码', trigger: 'blur' }],

  creditCode: [creditCodeRule()]

}



const treeSelectData = computed(() => [{ id: 0, orgName: '根节点', children: treeData.value }])



function fetchPage(params) {

  return orgApi.page({ ...params, parentId: query.parentId, keyword: query.keyword || undefined })

}



async function loadTree() {

  const res = await orgApi.tree()

  treeData.value = res.data || []

}



function onTreeClick(node) {

  selectedParentId.value = node.id

  query.parentId = node.id

  pageRef.value?.load()

}

function resetListQuery() {
  query.parentId = null
  query.keyword = ''
  selectedParentId.value = null
  pageRef.value?.load()
}



function openDialog(row) {

  Object.assign(form, defaultForm())

  if (row) {

    Object.assign(form, row)

    form.parentId = row.parentId ?? 0

  } else {

    form.parentId = selectedParentId.value ?? 0

  }

  dialogVisible.value = true

}



async function handleSave() {

  await formRef.value?.validate()

  saving.value = true

  try {

    const payload = { ...form, parentId: form.parentId || 0 }

    if (form.id) {

      await orgApi.update(form.id, payload)

      ElMessage.success('已更新')

    } else {

      await orgApi.create(payload)

      ElMessage.success('已创建')

    }

    dialogVisible.value = false

    await loadTree()

    pageRef.value?.load()

  } finally {

    saving.value = false

  }

}



async function handleDelete(row) {

  await ElMessageBox.confirm(`确定删除机构「${row.orgName}」？`, '提示', { type: 'warning' })

  await orgApi.remove(row.id)

  ElMessage.success('已删除')

  await loadTree()

  pageRef.value?.load()

}



async function handleExport() {

  await orgApi.exportExcel()

}



async function handleImport({ file }) {

  const res = await orgApi.import(file)

  ElMessage.success(`导入 ${res.data} 条`)

  await loadTree()

  pageRef.value?.load()

}



onMounted(loadTree)

</script>



<style scoped>

.org-layout { display: flex; gap: 16px; align-items: flex-start; }

.org-tree-card { width: 240px; flex-shrink: 0; }

.org-main { flex: 1; min-width: 0; }

</style>

