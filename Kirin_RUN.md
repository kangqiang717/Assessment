# 考核评估系统 — 麒麟系统部署手册（索引）

> 完整步骤见 [assessment-backend/deploy/DEPLOY-KYLIN.md](assessment-backend/deploy/DEPLOY-KYLIN.md)。  
> 统一身份认证（OAuth2）专项说明见 [assessment-backend/deploy/OAUTH2-INTEGRATION.md](assessment-backend/deploy/OAUTH2-INTEGRATION.md)。  
> 现网：内网 **10.10.10.11:18081**，政务外网 **10.216.131.100:18081**（端口映射）。

---

## 1. 生产访问地址

应用部署在 **`/assessment/`** 上下文路径下，已集成统一身份认证。

| 场景 | 地址 | 说明 |
|------|------|------|
| **应用首页（内网）** | http://10.10.10.11:18081/assessment/index | 未登录会走 SSO |
| **应用首页（政务外网）** | http://10.216.131.100:18081/assessment/index | 映射到内网 18081 |
| OAuth 登录 | http://10.216.131.100:18081/assessment/login | 与认证中心 redirect_uri 一致 |
| 单点登出 | http://10.216.131.100:18081/assessment/logout | |
| API 健康检查 | http://10.10.10.11:18081/assessment/api/health | 经 Nginx 反代 |
| 管理员应急登录 | http://10.216.131.100:18081/assessment/#/admin-login | 仅 SYSTEM_ADMIN；可配置关闭 |

**架构要点**：

```
浏览器 → Nginx :18081
           ├─ /assessment/          → 前端 dist（Vue Hash 路由）
           ├─ /assessment/api/       → 127.0.0.1:8193/assessment/api/
           └─ /assessment/login|logout → 127.0.0.1:8193（OAuth2）
后端 JAR（context-path=/assessment）→ MySQL（如 10.10.10.16:13306）
                                    → IdP（10.10.10.59:8230）
```

---

## 2. 需要修改的配置文件

### 2.1 麒麟服务器（必改）

| 配置文件 | 服务器路径 | 修改项 |
|----------|------------|--------|
| **Nginx 站点** | `/etc/nginx/conf.d/assessment.conf` | `/assessment/` 静态、`/assessment/api/`、`/assessment/login`、`/assessment/logout` 反代 |
| **后端生产配置** | `/opt/assessment/config/application-prod.yml` | `context-path: /assessment`、数据库、JWT、**OAuth2**（client-id/secret、callback-url、IdP 地址） |
| **防火墙** | `firewalld` | 放行 **18081/tcp** |

模板：[nginx-assessment.conf](assessment-backend/deploy/nginx-assessment.conf)、[application-prod.yml.example](assessment-backend/deploy/application-prod.yml.example)

### 2.2 Windows 开发机（打包前）

| 配置文件 | 路径 | 修改项 |
|----------|------|--------|
| **后端生产配置** | `assessment-backend/env/prod/config/application-prod.yml` | 与服务器一致 |
| **前端生产环境变量** | `assessment-frontend/.env.production` | `VITE_API_BASE_URL=/assessment/api` |
| **前端构建** | `assessment-frontend/vite.config.js` | 已设 `base: '/assessment/'` |

### 2.3 数据库（首次或升级 OAuth2 时）

```bash
mysql -h 10.10.10.16 -P 13306 -u root -p assessment_db < sql/oauth2_migration.sql
```

---

## 3. 关键配置示例

### 3.1 Nginx（摘要）

完整配置见 [nginx-assessment.conf](assessment-backend/deploy/nginx-assessment.conf)，核心结构：

```nginx
location = /assessment/login {
    proxy_pass http://127.0.0.1:8193/assessment/login;
}
location = /assessment/logout {
    proxy_pass http://127.0.0.1:8193/assessment/logout;
}
location /assessment/api/ {
    proxy_pass http://127.0.0.1:8193/assessment/api/;
}
location /assessment/ {
    alias /opt/assessment-frontend/dist/;
    try_files $uri $uri/ /assessment/index.html;
}
```

### 3.2 后端 OAuth2（摘要）

```yaml
server:
  port: 8193
  servlet:
    context-path: /assessment

assessment:
  oauth2:
    enabled: true
    client-id: Z5zJgJcdPz
    client-secret: hj0HXDzFNs7dJO9prACj
    callback-url: http://10.216.131.100:18081/assessment/login
    frontend-index-url: http://10.216.131.100:18081/assessment/index
    authorization-uri: http://10.10.10.59:8230/zwmh/oauth2/authorize?...
    # 其余见 application-prod.yml.example
```

### 3.3 前端（`.env.production`）

```env
VITE_API_BASE_URL=/assessment/api
VITE_OAUTH2_ENABLED=true
```

构建：`cd assessment-frontend && npm run build`

---

## 4. 部署流程摘要

| 步骤 | 位置 | 操作 |
|------|------|------|
| 1 | Windows | 修改 `env/prod/config/application-prod.yml` → `deploy/package.bat` 打包 |
| 2 | Windows | `npm run build` 生成 `dist` |
| 3 | 麒麟 | 安装 JDK 8、Nginx；上传 JAR、config、dist |
| 4 | 麒麟 | 执行 `初始化脚本.sql` + **`oauth2_migration.sql`** |
| 5 | 麒麟 | 配置 Nginx + `application-prod.yml` |
| 6 | 麒麟 | `systemctl start assessment` |
| 7 | 验证 | `curl http://127.0.0.1:18081/assessment/api/health` |
| 8 | 验证 | 浏览器访问 `/assessment/index` 完成 SSO 登录 |
| 9 | 网络 | 确认服务器可访问 `10.10.10.59:8230` |

---

## 5. 文档与脚本索引

| 内容 | 路径 |
|------|------|
| 完整麒麟部署步骤 | [assessment-backend/deploy/DEPLOY-KYLIN.md](assessment-backend/deploy/DEPLOY-KYLIN.md) |
| OAuth2 部署说明 | [assessment-backend/deploy/OAUTH2-INTEGRATION.md](assessment-backend/deploy/OAUTH2-INTEGRATION.md) |
| Nginx 模板 | [assessment-backend/deploy/nginx-assessment.conf](assessment-backend/deploy/nginx-assessment.conf) |
| 生产配置模板 | [assessment-backend/deploy/application-prod.yml.example](assessment-backend/deploy/application-prod.yml.example) |
| OAuth2 SQL | [sql/oauth2_migration.sql](sql/oauth2_migration.sql) |
| Windows 打后端包 | [assessment-backend/deploy/package.bat](assessment-backend/deploy/package.bat) |

---

## 6. 常见问题

| 现象 | 处理 |
|------|------|
| 内网能访问，外网不能 | 检查 **10.216.131.100:18081 → 10.10.10.11:18081** 映射 |
| 页面能开，接口 404 | Nginx 是否反代 `/assessment/api/`，后端是否有 `context-path: /assessment` |
| SSO 登录失败 | 核对 `callback-url` 与认证中心注册一致；检查到 IdP 的网络 |
| 本地 admin 无法登录 | 确认 `local-login-enabled: true` 且用户为 SYSTEM_ADMIN |
| 页面空白 | 确认 `dist` 在 `/opt/assessment-frontend/dist/`，且访问路径含 `/assessment/` |

---

## 7. 端口一览

| 端口 | 服务 | 是否对外开放 |
|------|------|----------------|
| **18081** | Nginx（前端 + API + OAuth） | 是 |
| **8193** | Spring Boot | 否（127.0.0.1） |
| **8230** | 统一身份认证 IdP | 应用服务器内网访问 |
| **13306** | MySQL | 否（应用服务器访问 DB） |
