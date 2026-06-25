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

访问：http://localhost:5173

开发模式下 `/api` 由 Vite 代理到后端（见 `.env.development` 中 `VITE_API_PROXY_TARGET`）。

## 生产构建

```bash
npm install
npm run build
```

产物在 `dist/`，由 Nginx 等静态服务器托管；`/api` 需反代到后端（见 `../assessment-system/deploy/nginx-assessment.conf`）。

## 环境变量

| 变量 | 说明 |
|------|------|
| `VITE_API_BASE_URL` | Axios 请求前缀，开发默认 `/api` |
| `VITE_API_PROXY_TARGET` | 仅开发：`vite dev` 代理目标后端地址 |

## 页面路由

| 路由 | 功能 |
|------|------|
| /dashboard | 首页 |
| /subjects | 考核主体 |
| /indicators | 考核指标 |
| /periods | 考核周期 |
| /tasks | 考核任务 |
| /fills | 考核填报 |
| /results | 考核结果 |
| /notices | 通知管理 |

当前为免登录模式，可直接访问各业务页面。
