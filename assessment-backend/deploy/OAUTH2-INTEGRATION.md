# 统一身份认证（OAuth2）部署说明

## 本地开发（认证中心已注册）

| 配置项 | 值 |
|--------|-----|
| 应用地址 | `http://127.0.0.1:18081/assessment/index` |
| redirect_uri | `http://127.0.0.1:18081/assessment/login` |
| 登出地址 | `http://127.0.0.1:18081/assessment/logout` |
| client_id | `cpHBsWiCNp` |
| client_secret | 配置于 `src/main/resources/application-dev.yml` 的 `assessment.oauth2.client-secret` |
| IdP 基址 | `http://172.16.16.110:8230/zwmh/oauth2/` |

本地开发：后端 `:8080`，前端 Vite `:18081`（`vite.config.js`），OAuth 回调经 Vite 代理到后端。

## 生产环境（认证中心已注册）

| 配置项 | 值 |
|--------|-----|
| 应用名称 | 考核评估系统CD |
| client_id | `Z5zJgJcdPz` |
| client_secret | 配置于 `env/prod/config/application-prod.yml` 的 `assessment.oauth2.client-secret` |
| redirect_uri | `http://10.216.131.100:18081/assessment/login` |
| 登出地址 | `http://10.216.131.100:18081/assessment/logout` |
| 应用地址 | `http://10.216.131.100:18081/assessment/index` |

## IdP 地址

### 本地 IdP

| 端点 | URL |
|------|-----|
| 登录页 | `http://172.16.16.110:8230/zwmh/oauth2/login` |
| 授权 | `http://172.16.16.110:8230/zwmh/oauth2/authorize` |
| Token | `http://172.16.16.110:8230/zwmh/oauth2/token` |
| 登出 | `http://172.16.16.110:8230/zwmh/oauth2/logout` |
| 用户信息 | `http://172.16.16.110:8230/zwmh/oauth2/users/getInfo` |

### 生产 IdP

| 端点 | URL |
|------|-----|
| 登录页 | `http://10.10.10.59:8230/zwmh/oauth2/login` |
| 授权 | `http://10.10.10.59:8230/zwmh/oauth2/authorize` |
| Token | `http://10.10.10.59:8230/zwmh/oauth2/token` |
| 登出 | `http://10.10.10.59:8230/zwmh/oauth2/logout` |
| 用户信息 | `http://10.10.10.59:8230/zwmh/oauth2/users/getInfo` |

## 部署步骤

1. 执行数据库脚本：`sql/oauth2_migration.sql`
2. 配置 `env/prod/config/application-prod.yml`（参考 `deploy/application-prod.yml.example`，含 `client-id` / `client-secret`）
3. 前端构建：`npm run build`（`base=/assessment/`）
4. 更新 Nginx：使用 `deploy/nginx-assessment.conf`
5. 确认服务器可访问 IdP：本地 `http://172.16.16.110:8230`，生产 `http://10.10.10.59:8230`

## 路径说明

- 后端 `context-path`：`/assessment`
- API 前缀：`/assessment/api/`
- OAuth 回调：`GET /assessment/login`（须与认证中心 redirect_uri 完全一致）
- 管理员应急登录：`/assessment/#/admin-login`（仅 SYSTEM_ADMIN 可用本地密码）
- 生产退出回跳：`assessment.oauth2.logout-goto-url` 指向统一身份认证登录页（如 `http://10.216.131.100:8230/zwmh/oauth2/login`）；浏览器侧 `logout-uri` 使用政务外网 IdP 地址
