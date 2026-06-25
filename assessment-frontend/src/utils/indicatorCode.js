/** 按指标编码分段数值比较，如 1.1 < 1.2 < 1.10 < 2.1 */
export function compareIndicatorCode(left, right) {
  if (left == null && right == null) return 0
  if (left == null) return -1
  if (right == null) return 1
  const leftParts = String(left).split('.').map(p => parseInt(p, 10) || 0)
  const rightParts = String(right).split('.').map(p => parseInt(p, 10) || 0)
  const len = Math.max(leftParts.length, rightParts.length)
  for (let i = 0; i < len; i++) {
    const diff = (leftParts[i] || 0) - (rightParts[i] || 0)
    if (diff !== 0) return diff
  }
  return String(left).localeCompare(String(right))
}

export function sortByIndicatorCode(list, codeKey = 'indicatorCode') {
  return [...list].sort((a, b) => compareIndicatorCode(a[codeKey], b[codeKey]))
}
