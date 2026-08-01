/**
 * OAuth2 SSO helpers for unified identity authentication.
 */

export const SSO_LOGIN_PATH = '/assessment/login'
export const SSO_LOGOUT_PATH = '/assessment/logout'
export const APP_INDEX_PATH = '/assessment/index'

export function isOAuth2Enabled() {
  return import.meta.env.VITE_OAUTH2_ENABLED === 'true'
}

export function redirectToSsoLogin(redirectUrl) {
  const target = redirectUrl || APP_INDEX_PATH
  window.location.href = `${SSO_LOGIN_PATH}?redirectUrl=${encodeURIComponent(target)}`
}

export function redirectToSsoLogout() {
  window.location.href = SSO_LOGOUT_PATH
}

/**
 * Parse token from URL query after OAuth callback redirect to /assessment/index?token=...
 * @returns {object|null} login payload or null
 */
export function consumeOAuthTokenFromUrl() {
  const params = new URLSearchParams(window.location.search)
  const token = params.get('token')
  if (!token) return null

  const rolesRaw = params.get('roles') || ''
  const roles = rolesRaw ? rolesRaw.split(',').filter(Boolean) : []

  const payload = {
    token,
    userId: Number(params.get('userId')),
    username: params.get('username') || '',
    realName: params.get('realName') || '',
    roles
  }

  const cleanUrl = window.location.pathname + window.location.hash
  window.history.replaceState(null, '', cleanUrl)
  return payload
}
