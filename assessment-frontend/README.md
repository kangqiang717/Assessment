# 考核评估系统 - 前端

Vue 3 + Vite + Element Plus + Pinia + Vue Router（Hash 模式）

## 环境要求

- Node.js 18+
- 后端 API 已启动（开发默认 `http://localhost:8080`）

## 安装与开发

```bash
npm install
npm run dev
```

访问：http://127.0.0.1:18081/assessment/index

开发模式下 `/assessment/api`、`/assessment/login` 由 Vite 代理到后端（见 `vite.config.js`）。

## 生产构建

```bash
npm install
npm run build
```

产物在 `dist/`，部署路径为 **`/assessment/`**（`vite.config.js` 中 `base: '/assessment/'`）。Nginx 需反代 `/assessment/api/` 并托管静态资源，详见 `../assessment-backend/deploy/nginx-assessment.conf`。

## 环境变量

| 变量 | 说明 |
|------|------|
| `VITE_API_BASE_URL` | Axios 请求前缀，生产为 `/assessment/api` |
| `VITE_API_PROXY_TARGET` | 仅开发：代理目标后端（默认 `http://localhost:8080`） |
| `VITE_OAUTH2_ENABLED` | 是否启用统一身份认证（生产 `true`） |

## 登录说明

- **生产**：统一身份认证 SSO，入口 `/assessment/login`
- **管理员应急**：`/assessment/#/admin-login`（需后端 `local-login-enabled: true`）

## 页面路由

| 路由 | 功能 |
|------|------|
| /dashboard | 首页 |
| /subjects | 考核主体 |
| /indicators | 评价指标 |
| /periods | 评价周期 |
| /tasks | 考核任务 |
| /fills | 考核填报 |
| /results | 考核结果 |
| /notices | 通知管理 |

业务页面需登录后访问（统一身份认证或管理员应急登录）。
