# 考核评估系统 - 运行说明

麒麟服务器部署详见：[deploy/DEPLOY-KYLIN.md](deploy/DEPLOY-KYLIN.md)

前后端已分离：后端在本目录，前端在同级 `../assessment-frontend/`。

## 前置条件

1. **JDK 8**（推荐 `jdk1.8.0_xxx`，本项目按 Java 8 编译）
2. **MySQL 8.x** 本地运行，并已执行 `../sql/初始化脚本.sql`；另按需执行 `../sql/` 下各增量脚本（如 `考核周期-字段补齐.sql`、`考核任务-内容扩展.sql`、`功能增强-增量脚本.sql`）
3. **考核任务报 `Unknown column 'audit_start_date'`**：在库中执行 `../sql/考核周期-字段补齐.sql`（可重复执行，自动跳过已有列）
4. 修改 `src/main/resources/application.yml` 中的数据库账号密码（默认 `root` / `root`）

## 启动后端

```bash
cd assessment-system

# Git Bash 示例（未安装全局 Maven 时用项目自带 mvnw）
export PATH="/d/softwaresetup/apache-maven-3.9.16/bin:$PATH"
export JAVA_HOME="/d/Program Files/Java/jdk1.8.0_491"
./mvnw clean package -DskipTests
java -jar target/assessment-system-1.0.0-SNAPSHOT.jar
```

**Windows CMD**（或已把 Maven 加入 PATH 时仍可用 `mvn`）：

```cmd
set JAVA_HOME=D:\Program Files\Java\jdk1.8.0_491
mvnw.cmd clean package -DskipTests
java -jar target\assessment-system-1.0.0-SNAPSHOT.jar
```

**Git Bash 里 `mvn: command not found`？**  
CMD 能用 `mvn` 而 IDE 终端不行，是因为 Git Bash 未加载 Windows 的 Maven 路径。任选其一：

- **推荐**：在本目录用 **`./mvnw`**（不依赖全局 Maven）
- **或** 当前终端临时生效：
  ```bash
  export PATH="/d/softwaresetup/apache-maven-3.9.16/bin:$PATH"
  export JAVA_HOME="/d/Program Files/Java/jdk1.8.0_491"
  mvn -v
  ```
- **或** 永久写入 `~/.bashrc` 后重开终端（路径按本机 Maven 安装目录修改）


1. 先停掉旧后端（Git Bash）：

# 查占用 8080 的进程
netstat -ano | grep 8080
# 结束进程（把 PID 换成上一步看到的数字）
taskkill //PID 20500 //F
2. 再打包：

cd /e/Project_Y/Assessment/assessment-system
export JAVA_HOME="/d/Program Files/Java/jdk1.8.0_491"
./mvnw clean package -DskipTests
3. 启动新版本：


java -jar target/assessment-system-1.0.0-SNAPSHOT.jar

## 启动前端（开发）

另开终端：

```bash
cd /e/Project_Y/Assessment/assessment-frontend/
npm install
npm run dev
```

## 验证

| 服务 | 地址 |
|------|------|
| 管理端（开发） | http://localhost:5173 |
| API 根说明 | http://localhost:8080/ |
| 健康检查 | http://localhost:8080/api/health |
| 首页统计 | GET /api/dashboard/stats（随 X-Demo-Role 返回平台/部门视图） |
| Swagger | http://localhost:8080/swagger-ui.html |

默认账号 **admin / Qaz@123#**。登录后右上角可查看个人信息、修改密码、退出。填报/审核页内可切换「演示角色」。

## 主要接口

| 模块 | 路径 |
|------|------|
| 考核主体 | GET /api/admin/subjects |
| 考核指标 | GET /api/admin/indicators |
| 考核周期 | GET /api/admin/periods |
| 考核任务 | GET /api/tasks |
| 考核填报 | GET /api/fills |
| 考核结果 | GET /api/results |
| 通知 | GET /api/notices |
| 公告 | GET /api/announcements |
| 组织机构 | GET /api/system/orgs/tree |
| 用户管理 | GET /api/system/users |
| 角色管理 | GET /api/system/roles |
| 菜单管理 | GET /api/system/menus/tree |
| 数据源 | GET/POST/PUT/DELETE /api/system/datasources；类型 GET /types；测试 POST /test、/{id}/test；元数据 GET /{id}/metadata |
| 考核指标 | CRUD /api/admin/indicators；A 类 SQL 预览 POST /api/admin/indicators/sql-preview |
| 考核任务 | GET/POST/PUT/DELETE /api/tasks；范围配置 GET/PUT /tasks/{id}/scope；周期模板、指标树、附件 |
| 一级指标 | GET/POST/PUT/DELETE /api/admin/indicator-l1，导出 GET /api/admin/indicator-l1/export |
| 二级指标 | GET/POST/PUT/DELETE /api/admin/indicator-l2，导出 GET /api/admin/indicator-l2/export；评分规则 /api/admin/indicator-l2/{id}/rules |
| 考核对象 | 树形 GET /api/admin/targets/tree，CRUD /api/admin/targets，下拉 GET /api/admin/targets/options |
| 填报/审批 | GET /api/fills?evalType=&mode=fill\|audit；POST /api/fills/from-task/{taskId}；PUT 保存；POST submit/audit；请求头 `X-Demo-Role`: DEPT_ADMIN / PLATFORM_ADMIN |
