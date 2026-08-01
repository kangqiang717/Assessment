# 考核评估系统 — 麒麟 Kylin-Server-V10-SP3 部署手册

> 本文档适用于**前后端分离**后的生产部署：后端 Spring Boot JAR + 前端静态资源 `dist` + Nginx 反向代理。  
> 目标系统：**银河麒麟高级服务器操作系统 V10 SP3**（`Kylin-Server-V10-SP3`，与 CentOS 7 / RHEL 7 系 yum 源相近）。  
> 当前应用已集成**统一身份认证（OAuth2）**，用户经 IdP 登录；管理员应急本地登录见 [OAUTH2-INTEGRATION.md](OAUTH2-INTEGRATION.md)。

---

## 1. 部署架构

```mermaid
flowchart TB
    User[浏览器] -->|:18081| Nginx[Nginx]
    Nginx -->|"/assessment/ 静态"| Dist["/opt/assessment-frontend/dist"]
    Nginx -->|"/assessment/api 反代"| API["Spring Boot :8193/assessment"]
    Nginx -->|"/assessment/login logout"| API
    API --> IdP["统一身份认证 10.10.10.59:8230"]
    API --> DB[(MySQL 8.x)]
```

| 组件 | 部署位置 | 默认端口 | 说明 |
|------|----------|----------|------|
| 前端 | `/opt/assessment-frontend/dist/` | **18081**（经 Nginx） | Vue 构建产物，`base=/assessment/`，Hash 路由 |
| 后端 | `/opt/assessment/*.jar` | **8193** | `context-path=/assessment`，仅本机访问 |
| 统一身份认证 | 内网 IdP | **8230** | 应用服务器须能访问 `10.10.10.59:8230` |
| 数据库 | 本机或远程 | **3306 / 13306** 等 | 以 `application-prod.yml` 为准 |

**现网访问示例**（政务外网，内网将 IP 换为 `10.10.10.11`）：

| 用途 | 地址 |
|------|------|
| 应用首页 | `http://10.216.131.100:18081/assessment/index` |
| OAuth 登录入口 | `http://10.216.131.100:18081/assessment/login` |
| 单点登出 | `http://10.216.131.100:18081/assessment/logout` |
| API 健康检查 | `http://10.216.131.100:18081/assessment/api/health` |
| 管理员应急登录 | `http://10.216.131.100:18081/assessment/#/admin-login` |

用户经 Nginx 访问 **18081**，不再使用 `:8193` 直连后端。

> OAuth2 专项说明（client_id、redirect_uri、IdP 端点等）见 [OAUTH2-INTEGRATION.md](OAUTH2-INTEGRATION.md)。

---

## 2. 麒麟服务器需安装的软件

### 2.1 软件清单总览

| 类别 | 软件 | 是否必需 | 用途 |
|------|------|----------|------|
| 运行时 | **JDK 8**（OpenJDK 1.8） | **必需** | 运行 `assessment-system-*.jar` |
| Web | **Nginx** | **必需** | 托管前端；反代 `/assessment/api`、`/assessment/login`、`/assessment/logout` |
| 数据库 | **MySQL 8.x 客户端** | **必需** | 执行初始化 SQL（库在远程时仅需客户端） |
| 数据库 | **MySQL 8.x 服务端** | 视情况 | 仅当数据库部署在本机时需要 |
| 系统 | **firewalld** | 推荐 | 放行 18081 等端口 |
| 系统 | **systemd** | 已有 | 管理后端服务开机自启 |
| 传输 | **openssh-server / scp / sftp** | 推荐 | 从 Windows 上传部署包 |
| 构建 | Maven、Node.js | **不需要** | 在 Windows 开发机完成打包与 `npm run build` |

### 2.2 版本建议

| 软件 | 建议版本 |
|------|----------|
| JDK | 1.8.0_xxx（OpenJDK 或 麒麟适配 JDK 8） |
| Nginx | 1.18+ |
| MySQL | 8.0.x |
| 后端应用 | `assessment-system-1.0.0-SNAPSHOT.jar`（Java 8 编译） |

### 2.3 硬件与系统要求（参考）

| 项目 | 建议 |
|------|------|
| CPU | 2 核及以上 |
| 内存 | 4 GB 及以上（JVM 默认 `-Xmx1024m`） |
| 磁盘 | 10 GB 及以上（含日志、前端静态文件） |
| 架构 | x86_64 或 **aarch64**（鲲鹏/飞腾需使用对应架构的 JDK、MySQL、Nginx 安装包） |
| 操作系统 | Kylin-Server-V10-SP3 或同系列 |

### 2.4 网络与端口

| 端口 | 协议 | 对外开放 | 说明 |
|------|------|----------|------|
| 18081 | TCP | 是 | Nginx，用户访问管理端（内网 10.10.10.11；外网 10.216.131.100 经映射） |
| 8193 | TCP | 否（推荐） | 后端，仅 `127.0.0.1` 供 Nginx 反代 |
| 8230 | TCP | 否 | 应用服务器 → IdP `10.10.10.59:8230`（须内网可达） |
| 3306 / 13306 | TCP | 视 DB 策略 | 应用服务器到数据库服务器 |

---

## 3. 软件安装步骤（麒麟服务器）

以下命令在 **root** 或 **sudo** 权限下执行。若系统使用 `dnf` 而非 `yum`，可将 `yum` 替换为 `dnf`。

### 3.1 安装 JDK 8

```bash
sudo yum install -y java-1.8.0-openjdk java-1.8.0-openjdk-devel
java -version
# 应显示 1.8.0_xxx

# 确认 JAVA_HOME（供 systemd 使用，路径以实际为准）
readlink -f $(which java)
# 常见路径：/usr/lib/jvm/java-1.8.0-openjdk
```

**aarch64 架构**：请使用麒麟软件源或厂商提供的 **ARM64** 版 JDK 8，勿安装 x86_64 包。

### 3.2 安装 Nginx

```bash
sudo yum install -y nginx
sudo systemctl enable nginx
sudo systemctl start nginx
sudo systemctl status nginx
```

### 3.3 安装 MySQL 客户端（远程库场景）

```bash
sudo yum install -y mysql
mysql --version
```

### 3.4 安装 MySQL 服务端（本机库场景，可选）

```bash
sudo yum install -y mysql-server
sudo systemctl enable mysqld
sudo systemctl start mysqld
```

### 3.5 配置防火墙（firewalld）

```bash
sudo systemctl enable firewalld
sudo systemctl start firewalld
sudo firewall-cmd --permanent --add-port=18081/tcp
sudo firewall-cmd --reload
sudo firewall-cmd --list-all
```

### 3.6 SELinux（若启用）

若 Nginx 无法读取 `/opt/assessment-frontend/dist`：

```bash
getenforce
sudo chcon -R -t httpd_sys_content_t /opt/assessment-frontend/dist
```

---

## 4. Windows 开发机打包（上传前）

在 Windows 上完成构建，麒麟服务器**无需**安装 Maven、Node.js。

### 4.1 打包后端

```cmd
cd e:\Project_Y\Assessment\assessment-system
mvn clean package -DskipTests

cd deploy
./package.bat
```

产物目录：`assessment-system\deploy\release\`

| 文件/目录 | 说明 |
|-----------|------|
| `assessment-system-1.0.0-SNAPSHOT.jar` | 后端可执行包 |
| `config/application-prod.yml` | 生产配置（含 OAuth2、context-path） |
| `scripts/` | `start.sh`、`stop.sh`、`assessment.service`、`nginx-assessment.conf` |
| `sql/` | 初始化及增量脚本 |

打包前请确认 [application-prod.yml](../application-prod.yml) 中数据库、OAuth2、`callback-url` 等已按现网填写。

### 4.2 打包前端

```cmd
cd e:\Project_Y\Assessment\assessment-frontend
npm install
npm run build
```

产物目录：`assessment-frontend\dist\`（`vite.config.js` 已设置 `base: '/assessment/'`）。

---

## 5. 服务器目录规划

```text
/opt/assessment/
├── assessment-system-1.0.0-SNAPSHOT.jar
├── config/
│   └── application-prod.yml
├── logs/
├── sql/
│   ├── 初始化脚本.sql
│   └── oauth2_migration.sql          # OAuth2 增量（升级时执行）
├── scripts/
│   ├── nginx-assessment.conf
│   └── assessment.service
└── uploads/

/opt/assessment-frontend/
└── dist/
    ├── index.html
    └── assets/
```

### 5.1 上传示例

```bash
scp -r deploy/release/* root@服务器IP:/opt/assessment/
scp -r assessment-frontend/dist root@服务器IP:/opt/assessment-frontend/
# 同步 OAuth2 SQL（若 release 包中未含）
scp sql/oauth2_migration.sql root@服务器IP:/opt/assessment/sql/
```

---

## 6. 麒麟系统部署步骤

### 步骤 1：创建目录与运行用户

```bash
sudo mkdir -p /opt/assessment/{config,logs,sql,scripts,uploads,backup}
sudo mkdir -p /opt/assessment-frontend
sudo useradd -r -s /sbin/nologin assessment 2>/dev/null || true
```

### 步骤 2：放置文件并授权

```bash
sudo chown -R assessment:assessment /opt/assessment
sudo chmod +x /opt/assessment/scripts/*.sh
sudo chown -R root:root /opt/assessment-frontend
sudo chmod -R a+rX /opt/assessment-frontend/dist
```

### 步骤 3：修改生产配置

```bash
sudo vi /opt/assessment/config/application-prod.yml
```

**必须核对**的项：

| 配置项 | 说明 | 示例 |
|--------|------|------|
| `server.port` | 后端监听端口 | `8193` |
| `server.servlet.context-path` | 应用上下文 | `/assessment` |
| `spring.datasource.*` | 数据库连接 | 按现网填写 |
| `assessment.oauth2.enabled` | 启用统一身份认证 | `true` |
| `assessment.oauth2.client-id` | 认证中心客户端 ID | `Z5zJgJcdPz` |
| `assessment.oauth2.client-secret` | 客户端密钥 | 按认证中心分配填写 |
| `assessment.oauth2.callback-url` | OAuth 回调（与认证中心注册一致） | `http://10.216.131.100:18081/assessment/login` |
| `assessment.oauth2.frontend-index-url` | 登录成功后跳转 | `http://10.216.131.100:18081/assessment/index` |
| `assessment.oauth2.*-uri` | IdP 端点 | `http://10.10.10.59:8230/zwmh/oauth2/...` |
| `assessment.oauth2.local-login-enabled` | 管理员应急本地登录 | `true`（关闭设为 `false`） |
| `assessment.upload-dir` | 附件目录 | `/opt/assessment/uploads` |
| `logging.file.name` | 日志路径 | `/opt/assessment/logs/app.log` |

完整模板见 [application-prod.yml.example](application-prod.yml.example)。

### 步骤 4：初始化数据库

**首次部署**：

```bash
mysql -h 10.10.10.16 -P 13306 -u root -p < /opt/assessment/sql/初始化脚本.sql
```

**集成 OAuth2（必做）**：

```bash
mysql -h 10.10.10.16 -P 13306 -u root -p assessment_db < /opt/assessment/sql/oauth2_migration.sql
```

确认库 `assessment_db` 已创建；`sys_user` 含 `external_id`、`auth_source` 字段；存在 `ASSESS_USER` 角色。

### 步骤 5：配置 Nginx

```bash
sudo cp /opt/assessment/scripts/nginx-assessment.conf /etc/nginx/conf.d/assessment.conf
sudo nginx -t
sudo systemctl reload nginx
```

确认配置包含（完整示例见 [nginx-assessment.conf](nginx-assessment.conf)）：

- `location = /assessment/login` → `http://127.0.0.1:8193/assessment/login`
- `location = /assessment/logout` → `http://127.0.0.1:8193/assessment/logout`
- `location /assessment/api/` → `http://127.0.0.1:8193/assessment/api/`
- `location /assessment/` → 前端 `dist`（`alias /opt/assessment-frontend/dist/`）

### 步骤 6：配置 systemd 开机自启（推荐）

```bash
sudo cp /opt/assessment/scripts/assessment.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable assessment
sudo systemctl start assessment
sudo systemctl status assessment
```

或使用 [start.sh](start.sh) 脚本启动。

### 步骤 7：验证部署

```bash
# 后端健康检查（直连）
curl -s http://127.0.0.1:8193/assessment/api/health

# 经 Nginx
curl -s http://127.0.0.1:18081/assessment/api/health

# 应用服务器到 IdP 网络（须通）
curl -I http://10.10.10.59:8230/zwmh/oauth2/login
```

**浏览器验证**：

| 地址 | 预期 |
|------|------|
| `http://服务器IP:18081/assessment/index` | 未登录时跳转 IdP 或 `/assessment/login` |
| `http://服务器IP:18081/assessment/api/health` | JSON，`status: UP`，`dbConnected: true` |
| IdP 登录成功后 | 回到 `/assessment/index` 并进入系统首页 |

### 步骤 8：查看日志

```bash
sudo journalctl -u assessment -f
tail -f /opt/assessment/logs/app.log
sudo tail -f /var/log/nginx/error.log
```

---

## 7. 日常运维

### 7.1 启停服务

```bash
sudo systemctl restart assessment
sudo nginx -t && sudo systemctl reload nginx
```

### 7.2 版本更新

1. Windows 重新打包后端与 `npm run build`
2. 覆盖 JAR 与 `dist`
3. 若有新 SQL 增量脚本，在库上执行
4. 重启后端并 reload Nginx

```bash
sudo systemctl restart assessment
curl -s http://127.0.0.1:8193/assessment/api/health
```

---

## 8. 常见问题

| 现象 | 可能原因 | 处理 |
|------|----------|------|
| 打不开 `/assessment/index` | 防火墙、Nginx 未启动 | 检查 18081、`nginx -t` |
| 页面空白 | `dist` 未上传或 Nginx `alias` 错误 | 确认 `/opt/assessment-frontend/dist/index.html` |
| API 404 | 反代路径未含 `/assessment` | 核对 Nginx 与 `context-path` |
| SSO 登录后报错 | IdP 不可达、密钥错误、redirect_uri 不一致 | 见 [OAUTH2-INTEGRATION.md](OAUTH2-INTEGRATION.md) |
| `dbConnected: false` | 数据库配置或网络 | 核对 `application-prod.yml` |
| 本地 admin 无法登录 | `local-login-enabled: false` 或非 SYSTEM_ADMIN | 调整 OAuth2 配置或角色 |

---

## 9. 部署检查清单

- [ ] JDK 8、Nginx 已安装
- [ ] MySQL 客户端可连接目标库
- [ ] JAR、`application-prod.yml`、`dist` 已上传
- [ ] 已执行初始化 SQL + `oauth2_migration.sql`
- [ ] `application-prod.yml` 含 `context-path: /assessment` 与 OAuth2 配置
- [ ] Nginx 已配置 `/assessment/` 路由且 `nginx -t` 通过
- [ ] 服务器可访问 `10.10.10.59:8230`
- [ ] `assessment` 服务 `active (running)`
- [ ] 防火墙已放行 18081
- [ ] 浏览器 SSO 登录可进入系统

---

## 10. 流程总览

```text
Windows 开发机
  ├─ mvn package / package.bat  → 后端 release 包
  └─ npm run build              → dist（base=/assessment/）
           ↓ scp
麒麟服务器
  ├─ yum 安装 JDK 8、Nginx
  ├─ 配置 application-prod.yml（含 OAuth2）
  ├─ 执行 初始化脚本.sql + oauth2_migration.sql
  ├─ Nginx：/assessment/ 静态 + /assessment/api + /assessment/login|logout
  ├─ systemctl start assessment（:8193，context-path=/assessment）
  └─ 用户访问 http://服务器IP:18081/assessment/index
```

---

## 11. 相关文件索引

| 文件 | 路径 |
|------|------|
| 本手册 | `assessment-system/deploy/DEPLOY-KYLIN.md` |
| OAuth2 专项说明 | `assessment-system/deploy/OAUTH2-INTEGRATION.md` |
| 索引速查 | `Kirin_RUN.md`（项目根目录） |
| Nginx 示例 | `assessment-system/deploy/nginx-assessment.conf` |
| 生产配置模板 | `assessment-system/deploy/application-prod.yml.example` |
| OAuth2 SQL | `sql/oauth2_migration.sql` |
| systemd 单元 | `assessment-system/deploy/assessment.service` |
| Windows 打包脚本 | `assessment-system/deploy/package.bat` |
