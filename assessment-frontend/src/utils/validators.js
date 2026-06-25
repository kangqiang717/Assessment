/** 常用表单校验规则（Element Plus） */

/** 联系方式：11 位数字 */
export const phonePattern = /^\d{11}$/

export const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/

/** 统一社会信用代码（18位） */
export const creditCodePattern = /^[0-9A-HJ-NPQRTUWXY]{2}\d{6}[0-9A-HJ-NPQRTUWXY]{10}$/

export const creditCodeRule = (message = '请输入正确的18位统一社会信用代码') => ({
  validator: (_, value, callback) => {
    if (!value || creditCodePattern.test(String(value).trim().toUpperCase())) callback()
    else callback(new Error(message))
  },
  trigger: 'blur'
})

export const phoneRule = (message = '请输入11位数字') => ({
  validator: (_, value, callback) => {
    if (!value || phonePattern.test(String(value).trim())) callback()
    else callback(new Error(message))
  },
  trigger: 'blur'
})

export const emailRule = (message = '请输入正确的邮箱') => ({
  validator: (_, value, callback) => {
    if (!value || emailPattern.test(String(value).trim())) callback()
    else callback(new Error(message))
  },
  trigger: 'blur'
})

/** 结束日期/时间不得早于开始 */
export function endAfterStartRule(getStart, message = '结束时间不能早于开始时间') {
  return {
    validator: (_, endVal, callback) => {
      const startVal = typeof getStart === 'function' ? getStart() : getStart
      if (!startVal || !endVal) {
        callback()
        return
      }
      if (String(endVal) < String(startVal)) callback(new Error(message))
      else callback()
    },
    trigger: 'change'
  }
}

export const requiredRule = (message, trigger = 'blur') => [{ required: true, message, trigger }]
