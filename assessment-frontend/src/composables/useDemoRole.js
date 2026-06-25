import { ref, watch } from 'vue'

const STORAGE_KEY = 'assessment_demo_role'

export const DEMO_ROLES = {
  DEPT_ADMIN: { value: 'DEPT_ADMIN', label: '部门管理员（填报）' },
  PLATFORM_ADMIN: { value: 'PLATFORM_ADMIN', label: '平台管理员（审批）' }
}

const role = ref(localStorage.getItem(STORAGE_KEY) || 'DEPT_ADMIN')

watch(role, val => {
  localStorage.setItem(STORAGE_KEY, val)
})

export function useDemoRole() {
  return { role }
}

export function getDemoRole() {
  return role.value
}

export function setDemoRole(val) {
  role.value = val
  localStorage.setItem(STORAGE_KEY, val)
}

/** 根据登录角色自动设置演示角色 */
export function syncDemoRoleFromLogin(roles) {
  const list = roles || []
  if (list.includes('PLATFORM_ADMIN') || list.includes('SYSTEM_ADMIN')) {
    setDemoRole('PLATFORM_ADMIN')
  } else if (list.includes('DEPT_ADMIN')) {
    setDemoRole('DEPT_ADMIN')
  }
}
