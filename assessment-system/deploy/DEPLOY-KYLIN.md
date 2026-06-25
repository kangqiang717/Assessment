# 考核评估系统 — 麒麟 Kylin-Server-V10-SP3 部署手册

> 本文档适用于**前后端分离**后的生产部署：后端 Spring Boot JAR + 前端静态资源 `dist` + Nginx 反向代理。  
> 目标系统：**银河麒麟高级服务器操作系统 V10 SP3**（`Kylin-Server-V10-SP3`，与 CentOS 7 / RHEL 7 系 yum 源相近）。  
> 当前应用为**免登录**模式，用户通过浏览器直接访问管理端。

---

## 1. 部署架构

```mermaid
flowchart TB
    User[浏览器] -->|:18081| Nginx[Nginx]
    Nginx -->|静态文件| Dist["/opt/assessment-frontend/dist"]
    Nginx -->|/api 反代| API["Spring Boot :8193"]
    API --> DB[(MySQL 8.x)]
```

| 组件 | 部署位置 | 默认端口 | 说明 |
|------|----------|----------|------|
| 前端 | `/opt/assessment-frontend/dist/` | **18081**（经 Nginx） | Vue 构建产物，Hash 路由 |
| 后端 API | `/opt/assessment/*.jar` | **8193** | 仅本机访问，由 Nginx 转发 `/api` |
| 数据库 | 本机或远程 | **3306 / 13306** 等 | 以 `application-prod.yml` 为准 |

**现网访问示例**：

- 内网：`http://10.10.10.11:18081/#/login`
- 政务外网（端口映射）：`http://10.216.131.100:18081/#/login`

用户经 Nginx 访问 **18081**，不再使用 `:8193` 直连后端。

---

## 2. 麒麟服务器需安装的软件

### 2.1 软件清单总览

| 类别 | 软件 | 是否必需 | 用途 |
|------|------|----------|------|
| 运行时 | **JDK 8**（OpenJDK 1.8） | **必需** | 运行 `assessment-system-*.jar` |
| Web | **Nginx** | **必需** | 托管前端静态资源；将 `/api` 反代到后端 |
| 数据库 | **MySQL 8.x 客户端** | **必需** | 执行初始化 SQL（库在远程时仅需客户端） |
| 数据库 | **MySQL 8.x 服务端** | 视情况 | 仅当数据库部署在本机时需要 |
| 系统 | **firewalld** | 推荐 | 放行 HTTP（80）及运维调试端口 |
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
| 18081 | TCP | 是 | Nginx，用户访问管理端（现网内网 10.10.10.11；外网 10.216.131.100 经映射） |
| 8193 | TCP | 否（推荐） | 后端 API，仅 `127.0.0.1` 供 Nginx 反代 |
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

验证：`curl -I http://127.0.0.1/` 应返回 HTTP 响应头。

### 3.3 安装 MySQL 客户端（远程库场景）

业务库若部署在其它机器（如 `10.10.10.16:13306`），服务器只需客户端工具：

```bash
sudo yum install -y mysql
mysql --version
```

### 3.4 安装 MySQL 服务端（本机库场景，可选）

```bash
sudo yum install -y mysql-server
sudo systemctl enable mysqld
sudo systemctl start mysqld
# 按麒麟/MySQL 文档完成 root 初始密码与安全配置
```

### 3.5 配置防火墙（firewalld）

```bash
sudo systemctl enable firewalld
sudo systemctl start firewalld

# 对外开放 HTTP（Nginx 18081，现网端口）
sudo firewall-cmd --permanent --add-port=18081/tcp
# 若需临时直连调试后端（不推荐生产长期开放）
# sudo firewall-cmd --permanent --add-port=8193/tcp

sudo firewall-cmd --reload
sudo firewall-cmd --list-all
```

### 3.6 SELinux（若启用）

若 Nginx 无法读取 `/opt/assessment-frontend/dist`，可执行：

```bash
# 查看 SELinux 状态
getenforce

# 允许 Nginx 访问自定义目录（按需）
sudo chcon -R -t httpd_sys_content_t /opt/assessment-frontend/dist
```

或按单位安全规范配置 SELinux 策略，**生产环境不建议随意关闭 SELinux**。

---

## 4. Windows 开发机打包（上传前）

在 Windows 上完成构建，麒麟服务器**无需**安装 Maven、Node.js。

### 4.1 打包后端

```cmd
cd /d e:\Project_Y\考核评估系统_DEMO\assessment-system\deploy
package.bat
```

产物目录：`assessment-system\deploy\release\`

| 文件/目录 | 说明 |
|-----------|------|
| `assessment-system-1.0.0-SNAPSHOT.jar` | 后端可执行包 |
| `config/application-prod.yml` | 生产配置（端口、数据库等） |
| `scripts/` | `start.sh`、`stop.sh`、`assessment.service`、`nginx-assessment.conf` |
| `sql/` | `初始化脚本.sql`、`通知测试数据.sql` |

### 4.2 打包前端

```cmd
cd /d e:\Project_Y\考核评估系统_DEMO\assessment-frontend
npm install
npm run build
```

产物目录：`assessment-frontend\dist\`（整个目录上传到服务器）。

---

## 5. 服务器目录规划

```text
/opt/assessment/                              # 后端
├── assessment-system-1.0.0-SNAPSHOT.jar
├── config/
│   └── application-prod.yml                  # 生产配置
├── logs/
│   ├── app.log                               # 应用日志
│   └── console.log                           # 启动脚本输出
├── sql/
│   ├── 初始化脚本.sql
│   └── 通知测试数据.sql                      # 可选
├── scripts/
│   ├── start.sh
│   ├── stop.sh
│   ├── assessment.service
│   └── nginx-assessment.conf
├── start.sh                                  # 可从 scripts 复制到根目录
├── stop.sh
└── app.pid                                   # 脚本启动时生成

/opt/assessment-frontend/
└── dist/                                     # 前端构建产物
    ├── index.html
    └── assets/
```

### 5.1 上传示例

```bash
# 在 Windows 打包后，使用 scp（将 服务器IP 替换为实际地址）
scp -r deploy/release/* root@服务器IP:/opt/assessment/
scp -r assessment-frontend/dist root@服务器IP:/opt/assessment-frontend/
```

也可通过 WinSCP、堡垒机等工具上传。

---

## 6. 麒麟系统部署步骤

### 步骤 1：创建目录与运行用户

```bash
sudo mkdir -p /opt/assessment/{config,logs,sql,scripts,backup}
sudo mkdir -p /opt/assessment-frontend

# 专用系统用户（无登录 shell）
sudo useradd -r -s /sbin/nologin assessment 2>/dev/null || true
```

### 步骤 2：放置文件并授权

将 Windows 上传的文件按 [第 5 节](#5-服务器目录规划) 目录结构摆放，然后：

```bash
sudo chown -R assessment:assessment /opt/assessment
sudo chmod +x /opt/assessment/scripts/*.sh

# 前端静态资源需 Nginx 可读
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
| `spring.datasource.url` | JDBC 地址、库名 | `jdbc:mysql://10.10.10.16:13306/assessment_db?...` |
| `spring.datasource.username` | 数据库用户 | 按现网填写 |
| `spring.datasource.password` | 数据库密码 | 按现网填写 |
| `assessment.upload-dir` | 附件存储目录（建议绝对路径） | `/opt/assessment/uploads` |
| `logging.file.name` | 日志路径 | `/opt/assessment/logs/app.log` |

> 请勿将含真实密码的配置文件提交到公开仓库。

### 步骤 4：初始化数据库（仅首次部署）

在**能访问数据库**的机器上执行（可在麒麟服务器上，若已安装 mysql 客户端）：

```bash
mysql -h 10.10.10.16 -P 13306 -u root -p < /opt/assessment/sql/初始化脚本.sql

# 可选：导入通知测试数据
mysql -h 10.10.10.16 -P 13306 -u root -p assessment_db < /opt/assessment/sql/通知测试数据.sql
```

确认库 `assessment_db` 已创建且表结构正确。

### 步骤 5：配置 Nginx

```bash
sudo cp /opt/assessment/scripts/nginx-assessment.conf /etc/nginx/conf.d/assessment.conf
```

确认配置中：

- `root` 为 `/opt/assessment-frontend/dist;`
- `proxy_pass` 指向 `http://127.0.0.1:8193/api/;`（与 `server.port` 一致）

```bash
sudo nginx -t
sudo systemctl reload nginx
```

完整示例见仓库：`deploy/nginx-assessment.conf`。

### 步骤 6：配置 systemd 开机自启（推荐）

```bash
sudo cp /opt/assessment/scripts/assessment.service /etc/systemd/system/

# 若 JAVA_HOME 路径与默认不同，编辑 service 文件：
# sudo vi /etc/systemd/system/assessment.service

sudo systemctl daemon-reload
sudo systemctl enable assessment
sudo systemctl start assessment
sudo systemctl status assessment
```

**或使用脚本启动**（不经过 systemd）：

```bash
sudo cp /opt/assessment/scripts/start.sh /opt/assessment/
sudo cp /opt/assessment/scripts/stop.sh /opt/assessment/
sudo chmod +x /opt/assessment/*.sh
sudo -u assessment /opt/assessment/start.sh
```

### 步骤 7：验证部署

```bash
# 后端健康检查
curl -s http://127.0.0.1:8193/api/health

# Nginx 首页
curl -I http://127.0.0.1/

# 通过 Nginx 访问 API
curl -s http://127.0.0.1/api/health
```

**浏览器验证**（将 `服务器IP` 替换为实际 IP）：

| 地址 | 预期 |
|------|------|
| `http://服务器IP/` | 打开 Vue 管理端（工作台等） |
| `http://服务器IP/api/health` | 返回 JSON，`status: UP`，`dbConnected: true` |

### 步骤 8：查看日志

```bash
# systemd 方式
sudo journalctl -u assessment -f

# 应用日志
tail -f /opt/assessment/logs/app.log
tail -f /opt/assessment/logs/console.log

# Nginx
sudo tail -f /var/log/nginx/error.log
```

---

## 7. 日常运维

### 7.1 启停服务

```bash
# systemd
sudo systemctl start assessment
sudo systemctl stop assessment
sudo systemctl restart assessment

# 或脚本
sudo /opt/assessment/stop.sh
sudo -u assessment /opt/assessment/start.sh
```

```bash
sudo systemctl reload nginx    # 修改 Nginx 配置后
```

### 7.2 版本更新

1. Windows 重新执行 `package.bat` 与 `npm run build`
2. 上传新 JAR 覆盖 `/opt/assessment/assessment-system-1.0.0-SNAPSHOT.jar`
3. 上传新 `dist` 覆盖 `/opt/assessment-frontend/dist/`
4. 重启后端并 reload Nginx：

```bash
sudo cp /opt/assessment/assessment-system-1.0.0-SNAPSHOT.jar \
        /opt/assessment/backup/assessment-system-$(date +%Y%m%d).jar

sudo systemctl restart assessment
sudo nginx -t && sudo systemctl reload nginx
curl -s http://127.0.0.1:8193/api/health
```

---

## 8. 常见问题

| 现象 | 可能原因 | 处理 |
|------|----------|------|
| 浏览器打不开 `http://IP/` | 防火墙未放行 80、Nginx 未启动 | `systemctl status nginx`；`firewall-cmd --list-all` |
| 页面空白、404 | `dist` 未上传或 `root` 路径错误 | 检查 `/opt/assessment-frontend/dist/index.html` 与 Nginx 配置 |
| 页面能开但无数据 | `/api` 反代失败或后端未启动 | `curl http://127.0.0.1:8193/api/health`；检查 `proxy_pass` 端口 |
| `dbConnected: false` | 数据库地址/账号/网络 | 核对 `application-prod.yml`；从服务器 `telnet` 或 `mysql` 测试连通 |
| 端口 8193 已被占用 | 重复启动 | `ss -lntp \| grep 8193`；停止多余进程 |
| Permission denied（Nginx） | SELinux 或目录权限 | `chcon` 或调整目录权限（见 3.6 节） |
| aarch64 启动失败 | 安装了 x86 的 JDK/JAR 环境不匹配 | 使用 ARM64 版 JDK 与依赖 |

---

## 9. 部署检查清单

- [ ] JDK 8 已安装，`java -version` 正常
- [ ] Nginx 已安装并开机自启
- [ ] MySQL 客户端可连接目标库
- [ ] `/opt/assessment` 下 JAR、配置、SQL、脚本齐全
- [ ] `/opt/assessment-frontend/dist` 已上传
- [ ] `application-prod.yml` 端口、数据库已按现网修改
- [ ] 初始化 SQL 已执行（首次）
- [ ] Nginx `assessment.conf` 已启用且 `nginx -t` 通过
- [ ] `assessment` 服务 `active (running)`
- [ ] 防火墙已放行 80
- [ ] 浏览器可访问管理端且接口返回数据

---

## 10. 流程总览

```text
Windows 开发机
  ├─ package.bat          → 后端 release 包
  └─ npm run build        → assessment-frontend/dist
           ↓ scp / SFTP
麒麟服务器
  ├─ yum 安装 JDK 8、Nginx、mysql 客户端
  ├─ 配置 application-prod.yml
  ├─ 执行 初始化脚本.sql（首次）
  ├─ 配置 Nginx → /opt/assessment-frontend/dist + 反代 /api
  ├─ systemctl start assessment（:8193）
  └─ 用户访问 http://服务器IP/
```

---

## 11. 相关文件索引

| 文件 | 路径 |
|------|------|
| 本手册 | `assessment-system/deploy/DEPLOY-KYLIN.md` |
| Nginx 示例 | `assessment-system/deploy/nginx-assessment.conf` |
| 生产配置模板 | `assessment-system/application-prod.yml` |
| systemd 单元 | `assessment-system/deploy/assessment.service` |
| 启动/停止脚本 | `assessment-system/deploy/start.sh`、`stop.sh` |
| Windows 打包脚本 | `assessment-system/deploy/package.bat` |
| 数据库脚本 | `初始化脚本.sql`（项目根目录） |
| 前端构建说明 | `assessment-frontend/README.md` |
