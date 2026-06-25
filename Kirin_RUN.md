# 考核评估系统 — 麒麟系统部署手册（索引）

> 完整步骤见 [assessment-system/deploy/DEPLOY-KYLIN.md](assessment-system/deploy/DEPLOY-KYLIN.md)。  
> 本文档按**当前项目现网规划**整理：内网访问 + 政务外网端口映射，端口 **18081**。

---

## 1. 生产访问地址

| 场景 | 地址 | 说明 |
|------|------|------|
| **内网** | http://10.10.10.11:18081/#/login | 应用部署服务器内网 IP |
| **政务外网** | http://10.216.131.100:18081/#/login | 网络层映射到内网 `10.10.10.11:18081` |
| API 健康检查 | http://10.10.10.11:18081/api/health | 经 Nginx 反代，无需直连后端 |

前端使用 **Hash 路由**，登录页路径为 `/#/login`；浏览器地址栏可能只显示 `/login` 为习惯写法，实际以 `#/login` 为准。

**架构要点**：用户只访问 Nginx **18081**；后端 Spring Boot 监听 **8193**（仅本机 `127.0.0.1`，不对外）；政务外网 IP 由防火墙/负载做 NAT，**应用内无需单独配置外网 IP**。

```
浏览器 → Nginx :18081 → 静态 dist
                      → /api → 127.0.0.1:8193
后端 JAR → MySQL（如 10.10.10.16:13306）
```

---

## 2. 需要修改的配置文件

### 2.1 麒麟服务器（必改）

| 配置文件 | 服务器路径 | 修改项 |
|----------|------------|--------|
| **Nginx 站点** | `/etc/nginx/conf.d/assessment.conf` | `listen 18081;`；`root` 指向前端 `dist`；`proxy_pass` 指 `http://127.0.0.1:8193/api/` |
| **后端生产配置** | `/opt/assessment/config/application-prod.yml` | 数据库 URL/账号密码、JWT `secret`、`server.port: 8193`、日志路径 |
| **防火墙** | `firewalld` | 放行 **18081/tcp**（内网；外网映射由网络组配置） |

Nginx 示例（仓库模板）：[assessment-system/deploy/nginx-assessment.conf](assessment-system/deploy/nginx-assessment.conf)

后端生产配置模板：[assessment-system/application-prod.yml](assessment-system/application-prod.yml)  
（打包前在开发机填写，随 `deploy/package.bat` 进入 `release/config/`）

### 2.2 Windows 开发机（打包前）

| 配置文件 | 路径 | 修改项 |
|----------|------|--------|
| **后端生产配置** | `assessment-system/application-prod.yml` | 与服务器一致：DB、JWT、端口 8193 |
| **前端生产环境变量** | `assessment-frontend/.env.production` | 保持 `VITE_API_BASE_URL=/api`（**不要写 IP 或 18081**） |

### 2.3 一般无需修改

| 文件 | 原因 |
|------|------|
| `assessment-system/src/main/resources/application.yml` | 本地开发用（8080），生产由 `application-prod.yml` 覆盖 |
| `assessment-frontend/.env.development` | 仅 `npm run dev` 使用 |
| `assessment-frontend/vite.config.js` | 生产构建不依赖代理，Nginx 同域反代 `/api` |
| `SecurityConfig.java` / CORS | 生产为 Nginx 同域，前后端同源，无需配 IP 白名单 |
| `deploy/start.sh`、`assessment.service` | 启动参数已固定 `--spring.profiles.active=prod` |

**结论**：内外网两个 URL 共用**同一套** Nginx + 后端配置；外网地址 `10.216.131.100` 仅在网络映射层配置，**不必**写进 Java 或 Vue 代码。

---

## 3. 关键配置示例

### 3.1 Nginx（`/etc/nginx/conf.d/assessment.conf`）

```nginx
server {
    listen 18081;
    server_name _;   # 内网 10.10.10.11 与外网映射共用同一端口

    root /opt/assessment-frontend/dist;
    index index.html;

    client_max_body_size 25m;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:8193/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

修改后执行：

```bash
sudo nginx -t && sudo systemctl reload nginx
```

### 3.2 后端（`/opt/assessment/config/application-prod.yml`）

```yaml
server:
  port: 8193          # 仅本机，不改为 18081

spring:
  datasource:
    url: jdbc:mysql://10.10.10.16:13306/assessment_db?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true
    username: root
    password: <按现网填写>

assessment:
  upload-dir: /opt/assessment/uploads   # 建议生产使用绝对路径
  jwt:
    secret: <至少32位随机字符串>
    expiration-ms: 86400000

logging:
  file:
    name: /opt/assessment/logs/app.log
```

### 3.3 前端（`.env.production`，打包前确认）

```env
VITE_API_BASE_URL=/api
```

构建：`cd assessment-frontend && npm run build`，上传 `dist/` 至 `/opt/assessment-frontend/dist/`。

### 3.4 防火墙

```bash
sudo firewall-cmd --permanent --add-port=18081/tcp
sudo firewall-cmd --reload
```

---

## 4. 部署流程摘要

| 步骤 | 位置 | 操作 |
|------|------|------|
| 1 | Windows | 修改 `application-prod.yml` → `deploy/package.bat` 打后端包 |
| 2 | Windows | `npm run build` 生成前端 `dist` |
| 3 | 麒麟 | 安装 JDK 8、Nginx；上传 JAR、`config/`、`dist/` |
| 4 | 麒麟 | 配置 Nginx **18081** + `application-prod.yml` |
| 5 | 麒麟 | 执行 SQL 初始化（首次）；`systemctl start assessment` |
| 6 | 验证 | 内网访问 `http://10.10.10.11:18081/api/health` |
| 7 | 网络 | 确认外网 `10.216.131.100:18081` 映射到内网 `10.10.10.11:18081` |

默认账号：**admin / Qaz@123#**（以库中数据为准）。

---

## 5. 文档与脚本索引

| 内容 | 路径 |
|------|------|
| 完整麒麟部署步骤 | [assessment-system/deploy/DEPLOY-KYLIN.md](assessment-system/deploy/DEPLOY-KYLIN.md) |
| Nginx 模板 | [assessment-system/deploy/nginx-assessment.conf](assessment-system/deploy/nginx-assessment.conf) |
| 生产配置模板 | [assessment-system/deploy/application-prod.yml.example](assessment-system/deploy/application-prod.yml.example) |
| Windows 打后端包 | [assessment-system/deploy/package.bat](assessment-system/deploy/package.bat) |
| 本地开发说明 | [assessment-system/RUN.md](assessment-system/RUN.md) |
| 前端构建说明 | [assessment-frontend/README.md](assessment-frontend/README.md) |
| 数据库脚本 | [sql/初始化脚本.sql](sql/初始化脚本.sql) 及 `sql/` 下增量脚本 |

---

## 6. 常见问题

| 现象 | 处理 |
|------|------|
| 内网能访问，外网不能 | 检查政务外网 **10.216.131.100:18081 → 10.10.10.11:18081** 映射与边界防火墙 |
| 页面能开，接口 404 | 检查 Nginx `location /api/` 与后端 **8193** 是否一致 |
| 页面空白 | 确认 `/opt/assessment-frontend/dist/index.html` 存在且 Nginx `root` 正确 |
| 附件/上传失败 | 确认 `client_max_body_size` 与 `assessment.upload-dir` 目录权限 |

---

## 7. 端口一览（现网）

| 端口 | 服务 | 是否对外开放 |
|------|------|----------------|
| **18081** | Nginx（前端 + `/api` 入口） | 是（内网；外网经映射） |
| **8193** | Spring Boot | 否（仅 127.0.0.1） |
| **13306** | MySQL | 否（仅应用服务器访问 DB） |
