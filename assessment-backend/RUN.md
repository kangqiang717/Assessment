# 考核评估系统 - 后端运行说明

麒麟服务器部署详见：[deploy/DEPLOY-KYLIN.md](deploy/DEPLOY-KYLIN.md)

前后端已分离：后端在本目录 `assessment-backend/`，前端在同级 `../assessment-frontend/`。

## 目录规划

```
assessment-backend/
├── src/                          # 共用业务代码
│   └── main/resources/
│       ├── application.yml       # 公共配置
│       ├── application-dev.yml   # 本地/开发
│       └── application-prod.yml  # 生产（classpath 默认）
├── env/
│   ├── dev/
│   │   └── start.bat             # 本地启动（profile=dev）
│   └── prod/
│       ├── config/application-prod.yml   # 生产外置配置
│       ├── jar/                          # 打包后的 jar
│       └── scripts/                      # start.sh / stop.sh / systemd
├── deploy/                       # 部署文档与打包脚本
└── pom.xml
```

| 环境 | Profile | 配置 | 启动方式 |
|------|---------|------|----------|
| 本地/开发 | `dev` | `src/main/resources/application-dev.yml` | `spring-boot:run` |
| 生产 | `prod` | `env/prod/config/application-prod.yml`（外置优先） | `java -jar ... --spring.profiles.active=prod` |

## 前置条件

1. **JDK 8+**（项目按 Java 8 编译；本机可用 JDK 17 运行）
2. **MySQL 8.x**，并已执行 `../sql/` 下初始化与增量脚本
3. 按需修改 `application-dev.yml`（本地库账号密码）或 `env/prod/config/application-prod.yml`（生产）

## 启动后端（本地 / 开发）

PowerShell（推荐）：

```powershell
cd assessment-backend
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=dev"
```

或双击 / 执行：

```powershell
.\env\dev\start.bat
```

## 打包生产

```powershell
cd assessment-backend
.\deploy\package.bat
```

产物在 `env\prod\`：

- `jar/assessment-backend-1.0.0-SNAPSHOT.jar`
- `config/application-prod.yml`
- `scripts/`（start.sh、stop.sh、assessment.service）

服务器启动示例：

```bash
java -jar assessment-backend-1.0.0-SNAPSHOT.jar \
  --spring.profiles.active=prod \
  --spring.config.additional-location=file:/opt/assessment/config/
```

## 启动前端（开发）

另开终端：

```bash
cd ../assessment-frontend
npm install
npm run dev
```

开发服务器：http://127.0.0.1:18081/assessment/

## 验证

| 服务 | 地址 |
|------|------|
| 管理端（开发） | http://127.0.0.1:18081/assessment/index |
| 应急登录 | http://127.0.0.1:18081/assessment/#/admin-login |
| 后端健康检查 | http://localhost:8080/assessment/api/health |
| Swagger | http://localhost:8080/assessment/swagger-ui.html |

默认账号 **admin / Qaz@123#**（`local-login-enabled: true` 时可用应急登录）。

## 门户票据 SSO（生产）

生产配置已写死与门户一致的密钥，**服务器无需再配环境变量**。部署后：

1. 打包上传 `env/prod/`（含 `config/application-prod.yml`）与 Nginx（须含 `/assessment/sso/` 反代）
2. 门户节点地址填：`http://10.216.131.100:18081/assessment/`，SSO 模式选「门户票据」
3. 门户会跳到 `/assessment/sso/portal?ticket=...` 完成单点登录

密钥：`chengde-portal-assessment-sso-shared-secret-2026`（须与门户 `app.portal-sso.secret` 相同）
