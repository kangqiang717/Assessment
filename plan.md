# 考核评估系统 — 开发计划

## 1. 技术选型

| 层次 | 技术选型 | 说明 |
|------|----------|------|
| 语言 | Java 17+ | LTS 版本，与主流框架兼容 |
| 基础框架 | Spring Boot 3.x | Web、配置、依赖注入 |
| 安全 | Spring Security + JWT | 认证鉴权、无状态 API |
| 持久层 | MyBatis-Plus | CRUD、分页、条件构造 |
| 数据库 | MySQL 8.x | 业务数据存储 |
| 缓存 | Redis（可选） | 会话、统计结果缓存 |
| 任务调度 | Spring `@Scheduled` / Quartz | 周期评价自动触发 |
| 接口文档 | SpringDoc OpenAPI 3 | Swagger UI |
| 构建工具 | Maven | 多模块工程管理 |
| 前端（二期） | Vue 3 + Element Plus | 管理端页面，一期可先 REST API |

---

## 2. 工程结构（当前 DEMO）

```
考核评估系统_DEMO/
├── assessment-backend/      # 后端 API（Java 8 + Spring Boot 2.7）
├── assessment-frontend/    # 前端（Vue 3 + Vite + Element Plus）
├── 初始化脚本.sql
├── design.md
├── README.md
└── plan.md
```

- **后端**：单模块 Maven，`com.assessment` 包划分 controller / service / mapper
- **前端**：独立构建 `dist/`，开发时 Vite 代理 `/api` 至后端
- **生产**：Nginx 托管静态资源，反代 `/api` 至后端端口（见 `assessment-backend/deploy/nginx-assessment.conf`）

---

## 3. 开发阶段划分

### 阶段一：基础框架与系统管理（第 1～2 周）

**目标：** 可登录、可配置，为后续评价提供元数据。

| 序号 | 任务 | 交付物 |
|------|------|--------|
| 1.1 | 初始化 Spring Boot 工程、统一异常与响应封装 | 可运行空项目 |
| 1.2 | 用户、角色、权限（RBAC） | 登录 API、权限拦截 |
| 1.3 | 考核主体管理（区域/部门/岗位树或分类） | CRUD API |
| 1.4 | 考核指标设置（A/B 类、权重、评分细则） | CRUD API |
| 1.5 | 考核内容、考核周期设置（固定五种 + 自定义） | CRUD API |
| 1.6 | 操作日志基础表 | 关键操作留痕 |

**里程碑 M1：** 管理员可完成全部基础配置并通过接口验证。

---

### 阶段二：数据采集与指标计算（第 3～4 周）

**目标：** A 类指标自动统计，评价引擎可算分。

| 序号 | 任务 | 交付物 |
|------|------|--------|
| 2.1 | 设计并建库：周期、任务、主体、指标、填报、审核、结果表 | DDL 脚本 |
| 2.2 | 对接平台：业务数据、日志数据采集接口（Mock 先行） | `integration` 模块 |
| 2.3 | 实现必选指标统计：数据需求数、处理数、共享率 | 统计 Service |
| 2.4 | 评价引擎：按周期 + 模型聚合区域/部门/岗位得分 | `EvaluationEngine` |
| 2.5 | 定时任务：按周期配置自动生成评价任务 | 调度 Job |

**里程碑 M2：** 选定周期可一键生成三类评价 preliminary 结果。

---

### 阶段三：填报与审核流程（第 5～6 周）

**目标：** 考核业务闭环（填 → 审 → 结果）。

| 序号 | 任务 | 交付物 |
|------|------|--------|
| 3.1 | 考核任务生成与分配（按主体、类型） | 任务列表 API |
| 3.2 | 业务系统评价填报（区域） | 填报 API + 草稿 |
| 3.3 | 部门评价填报（单一 / 综合） | 填报 API |
| 3.4 | 岗位评价填报 | 填报 API |
| 3.5 | B 类指标人工录入与附件（可选） | 扩展字段 |
| 3.6 | 审核流程：提交、通过、退回 | 状态机 + 审核 API |
| 3.7 | 考核结果定稿与查询、导出 | 结果 API |

**里程碑 M3：** 完整走通一条「半年评价 - 部门综合」样例流程。

---

### 阶段四：发布与通知（第 7 周）

**目标：** 结果对外发布与用户触达。

| 序号 | 任务 | 交付物 |
|------|------|--------|
| 4.1 | 公告管理：创建、发布、下架、范围控制 | 公告 API |
| 4.2 | 通知管理：待办、结果通知、已读未读 | 通知 API |
| 4.3 | 定制统计：按用户条件组合查询绩效结果 | 统计 API |
| 4.4 | 通知推送扩展点（站内信优先，短信/邮件接口预留） | 适配接口 |

**里程碑 M4：** 审核通过后可发公告并通知指定用户。

---

### 阶段五：联调、测试与部署（第 8 周）

| 序号 | 任务 | 交付物 |
|------|------|--------|
| 5.1 | 与数据共享交换平台联调真实数据源 | 联调报告 |
| 5.2 | 单元测试（评价引擎、指标计算） | 测试报告 |
| 5.3 | 接口测试、权限回归 | Postman/自动化集合 |
| 5.4 | 部署文档、配置说明、初始化 SQL | `docs/deploy.md` |
| 5.5 | （可选）管理端前端核心页面 | 前端工程 |

**里程碑 M5：** 满足 README 验收标准，可演示交付。

---

## 4. 数据库设计要点

### 4.1 核心表（命名示例）

| 表名 | 用途 |
|------|------|
| `sys_user` / `sys_role` / `sys_permission` | 权限体系 |
| `assess_subject` | 考核主体（区域/部门/岗位） |
| `assess_indicator` | 考核指标（含 A/B 类型、公式） |
| `assess_content` | 考核内容 |
| `assess_period` | 考核周期实例 |
| `assess_task` | 考核任务（周期 × 类型 × 主体） |
| `assess_fill` | 填报主表 |
| `assess_fill_detail` | 填报指标明细 |
| `assess_audit` | 审核记录 |
| `assess_result` | 评价结果汇总 |
| `assess_notice` / `assess_announcement` | 通知、公告 |
| `platform_stat_snapshot` | 平台统计数据快照（供 A 类指标） |

### 4.2 关键状态

**填报状态：** `DRAFT` → `SUBMITTED` → `APPROVED` / `REJECTED`

**任务状态：** `PENDING` → `IN_PROGRESS` → `COMPLETED`

---

## 5. 核心接口规划（REST 概要）

| 模块 | 路径前缀 | 主要接口 |
|------|----------|----------|
| 认证 | `/api/auth` | login, logout, refresh |
| 系统管理 | `/api/admin` | users, roles, permissions, subjects, indicators, periods, contents |
| 评价任务 | `/api/tasks` | list, generate, detail |
| 填报 | `/api/fills` | save, submit, detail（按评价类型分子资源） |
| 审核 | `/api/audits` | approve, reject, pending-list |
| 结果 | `/api/results` | query, export, statistics/custom |
| 发布 | `/api/notices`, `/api/announcements` | CRUD, publish |

---

## 6. 评价引擎设计要点

```
输入：周期 ID + 评价类型（REGION / DEPT_SINGLE / DEPT_COMPOSITE / POST）
      + 主体 ID 列表（可选，默认全量）

步骤：
  1. 加载当期生效指标与评分细则
  2. 拉取 / 读取 A 类指标统计快照
  3. 合并已填报 B 类指标
  4. 按模型计算单项得分与综合得分
  5. 写入 assess_result，关联 assess_task

输出：评价结果列表 + 排名（可选）
```

- **区域评价模型**、**人员评价模型** 以配置表驱动，避免硬编码公式
- 大数据量评价采用**异步任务** + 进度查询

---

## 7. 风险与应对

| 风险 | 应对 |
|------|------|
| 平台数据接口未就绪 | 阶段二使用 Mock 数据与快照表，并行推进接口协议 |
| 指标公式频繁变更 | 指标配置表增加 `formula_expr` 或规则 JSON，版本号控制 |
| 半年考核数据量大 | 统计预聚合 + 定时快照，评价时读快照 |
| 权限模型复杂 | 先 RBAC，后期可按数据范围（主体树）做数据权限 |

---

## 8. 质量保障

- 代码规范：阿里巴巴 Java 开发手册（可选 Checkstyle）
- 提交前：`mvn test` 通过
- 评价引擎、共享率计算等核心逻辑**单元测试覆盖率 ≥ 80%**
- 每个阶段结束对照 README 验收条目做演示检查

---

## 9. 交付清单

| 交付物 | 阶段 |
|--------|------|
| README.md（需求文档） | 当前 |
| plan.md（开发计划） | 当前 |
| DDL + 初始化数据脚本 | M1～M2 |
| 可运行后端工程（Java） | M1～M5 累计 |
| OpenAPI 接口文档 | M1 起持续 |
| 部署与运维说明 | M5 |
| （可选）前端管理界面 | M5 |

---

## 10. 下一步行动

1. 确认技术选型（单模块 / 多模块、是否一期含前端）
2. 初始化 Maven + Spring Boot 工程
3. 执行阶段一任务 1.1～1.3，完成登录与考核主体管理
4. 输出详细 ER 图与 DDL（可在 `docs/schema.sql`）

详细需求见 [README.md](./README.md)，业务来源见 [design.md](./design.md)。
