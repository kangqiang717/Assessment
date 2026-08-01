-- =============================================================================
-- 考核评估系统 - 数据库初始化脚本
-- 数据库: MySQL 8.x
-- 字符集: utf8mb4
-- 说明: 依据 README.md 需求与 plan.md 开发计划编写
-- 默认管理员: admin / Qaz@123# (BCrypt 由启动时 PasswordInitRunner 同步)
-- =============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- -----------------------------------------------------------------------------
-- 1. 创建数据库
-- -----------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS `assessment_db`
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE `assessment_db`;

-- =============================================================================
-- 2. 系统管理 - 用户 / 角色 / 权限 (RBAC)
-- =============================================================================

DROP TABLE IF EXISTS `sys_user_role`;
DROP TABLE IF EXISTS `sys_role_permission`;
DROP TABLE IF EXISTS `sys_operation_log`;
DROP TABLE IF EXISTS `sys_permission`;
DROP TABLE IF EXISTS `sys_role`;
DROP TABLE IF EXISTS `sys_user`;
DROP TABLE IF EXISTS `sys_org`;

CREATE TABLE `sys_org` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `parent_id`     BIGINT       NOT NULL DEFAULT 0 COMMENT '父级机构ID，0为根',
  `org_name`      VARCHAR(128) NOT NULL COMMENT '组织机构名称',
  `credit_code`   VARCHAR(32)  DEFAULT NULL COMMENT '统一社会信用代码',
  `org_type`      VARCHAR(32)  NOT NULL COMMENT '机构类型: GOV/DEPT/ENTERPRISE/OTHER',
  `org_code`      VARCHAR(64)  NOT NULL COMMENT '机构编码(内部)',
  `sort_order`    INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `introduction`  TEXT         DEFAULT NULL COMMENT '机构介绍',
  `status`        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`       TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_org_code` (`org_code`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='组织机构';

CREATE TABLE `sys_user` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username`      VARCHAR(64)  NOT NULL COMMENT '登录账号',
  `password`      VARCHAR(128) NOT NULL COMMENT '密码(BCrypt)',
  `real_name`     VARCHAR(64)  DEFAULT NULL COMMENT '姓名',
  `phone`         VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
  `email`         VARCHAR(128) DEFAULT NULL COMMENT '邮箱',
  `org_id`        BIGINT       DEFAULT NULL COMMENT '所属组织机构ID',
  `position`      VARCHAR(64)  DEFAULT NULL COMMENT '职位',
  `dept_name`     VARCHAR(128) DEFAULT NULL COMMENT '所属部门(冗余展示)',
  `status`        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `last_login_at` DATETIME     DEFAULT NULL COMMENT '最后登录时间',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted`       TINYINT      NOT NULL DEFAULT 0 COMMENT '逻辑删除: 0否 1是',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统用户';

CREATE TABLE `sys_role` (
  `id`          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
  `role_code`   VARCHAR(32) NOT NULL COMMENT '角色编码',
  `role_name`   VARCHAR(64) NOT NULL COMMENT '角色名称',
  `description` VARCHAR(256) DEFAULT NULL COMMENT '描述',
  `sort_order`  INT         NOT NULL DEFAULT 0 COMMENT '排序',
  `status`      TINYINT     NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `created_at`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`     TINYINT     NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_code` (`role_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统角色';

CREATE TABLE `sys_permission` (
  `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `parent_id`      BIGINT       NOT NULL DEFAULT 0 COMMENT '父级ID，0为根',
  `perm_code`      VARCHAR(64)  NOT NULL COMMENT '权限编码',
  `perm_name`      VARCHAR(64)  NOT NULL COMMENT '权限/菜单名称',
  `perm_type`      VARCHAR(16)  NOT NULL COMMENT '类型: MENU/BUTTON/API',
  `path`           VARCHAR(256) DEFAULT NULL COMMENT '路由或接口路径',
  `icon`           VARCHAR(64)  DEFAULT NULL COMMENT '图标',
  `sort_order`     INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `status`         TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `created_at`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`        TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_perm_code` (`perm_code`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='权限/菜单';

CREATE TABLE `sys_user_role` (
  `id`      BIGINT NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `role_id` BIGINT NOT NULL COMMENT '角色ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_role` (`user_id`, `role_id`),
  KEY `idx_role_id` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户角色关联';

CREATE TABLE `sys_role_permission` (
  `id`            BIGINT NOT NULL AUTO_INCREMENT,
  `role_id`       BIGINT NOT NULL COMMENT '角色ID',
  `permission_id` BIGINT NOT NULL COMMENT '权限ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_perm` (`role_id`, `permission_id`),
  KEY `idx_permission_id` (`permission_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色权限关联';

CREATE TABLE `sys_operation_log` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `user_id`       BIGINT       DEFAULT NULL COMMENT '操作人ID',
  `username`      VARCHAR(64)  DEFAULT NULL COMMENT '操作人账号',
  `module`        VARCHAR(64)  NOT NULL COMMENT '模块',
  `operation`     VARCHAR(64)  NOT NULL COMMENT '操作类型',
  `request_uri`   VARCHAR(512) DEFAULT NULL COMMENT '请求URI',
  `request_method` VARCHAR(16) DEFAULT NULL COMMENT 'HTTP方法',
  `request_params` TEXT         DEFAULT NULL COMMENT '请求参数',
  `ip`            VARCHAR(64)  DEFAULT NULL COMMENT 'IP地址',
  `status`        TINYINT      NOT NULL DEFAULT 1 COMMENT '结果: 0失败 1成功',
  `error_msg`     TEXT         DEFAULT NULL COMMENT '错误信息',
  `duration_ms`   INT          DEFAULT NULL COMMENT '耗时(毫秒)',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='操作日志';

-- =============================================================================
-- 3. 考核基础配置
-- =============================================================================

DROP TABLE IF EXISTS `assess_content_indicator`;
DROP TABLE IF EXISTS `assess_scoring_rule`;
DROP TABLE IF EXISTS `assess_evaluation_model`;
DROP TABLE IF EXISTS `assess_content`;
DROP TABLE IF EXISTS `assess_target`;
DROP TABLE IF EXISTS `assess_indicator_l2_rule`;
DROP TABLE IF EXISTS `assess_indicator_l2`;
DROP TABLE IF EXISTS `assess_indicator_l1`;
DROP TABLE IF EXISTS `assess_indicator`;
DROP TABLE IF EXISTS `assess_subject`;
DROP TABLE IF EXISTS `assess_period_scope`;
DROP TABLE IF EXISTS `assess_period_attachment`;
DROP TABLE IF EXISTS `assess_period_item`;
DROP TABLE IF EXISTS `assess_period`;

CREATE TABLE `assess_subject` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `subject_code` VARCHAR(64)  NOT NULL COMMENT '主体编码',
  `subject_name` VARCHAR(128) NOT NULL COMMENT '主体名称',
  `subject_type` VARCHAR(16)  NOT NULL COMMENT '主体类型: REGION/DEPT/POST',
  `parent_id`    BIGINT       NOT NULL DEFAULT 0 COMMENT '父级ID，树形结构',
  `level_type`   VARCHAR(32)  DEFAULT NULL COMMENT '层级: STREET/COMMUNITY/GRID/DEPT/INSPECTOR等',
  `contact_user` VARCHAR(64)  DEFAULT NULL COMMENT '联系人',
  `contact_phone` VARCHAR(20) DEFAULT NULL COMMENT '联系电话',
  `sort_order`   INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `status`       TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `remark`       VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_subject_code` (`subject_code`),
  KEY `idx_subject_type` (`subject_type`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核主体';

CREATE TABLE `assess_indicator` (
  `id`              BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_code`  VARCHAR(64)   NOT NULL COMMENT '指标编码',
  `indicator_name`  VARCHAR(128)  NOT NULL COMMENT '指标名称',
  `indicator_type`  CHAR(1)       NOT NULL COMMENT '指标来源: A自动 B人工',
  `category`        VARCHAR(32)   DEFAULT NULL COMMENT '分类: TIMELINESS/ACCURACY/SHARE等',
  `unit`            VARCHAR(16)   DEFAULT NULL COMMENT '单位',
  `weight`          DECIMAL(5,2)  NOT NULL DEFAULT 0.00 COMMENT '权重(0-100)',
  `formula_expr`    VARCHAR(512)  DEFAULT NULL COMMENT '计算公式表达式',
  `formula_desc`    VARCHAR(256)  DEFAULT NULL COMMENT '公式说明',
  `datasource_id`   BIGINT        DEFAULT NULL COMMENT '数据源ID(A类)',
  `db_catalog`      VARCHAR(128)  DEFAULT NULL COMMENT '库名/Catalog(A类)',
  `db_schema`       VARCHAR(128)  DEFAULT NULL COMMENT 'Schema(A类,可选)',
  `query_sql`       TEXT          DEFAULT NULL COMMENT '取数SQL(A类,仅SELECT)',
  `applicable_types` VARCHAR(128) DEFAULT NULL COMMENT '适用评价类型,逗号分隔: REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST',
  `is_required`     TINYINT       NOT NULL DEFAULT 0 COMMENT '是否必选指标: 0否 1是',
  `version_no`      INT           NOT NULL DEFAULT 1 COMMENT '版本号',
  `status`          TINYINT       NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `remark`          VARCHAR(512)  DEFAULT NULL COMMENT '备注',
  `created_at`      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`         TINYINT       NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_indicator_code` (`indicator_code`),
  KEY `idx_indicator_type` (`indicator_type`),
  KEY `idx_datasource_id` (`datasource_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核指标';

CREATE TABLE `assess_indicator_l1` (
  `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_code`  VARCHAR(64)  NOT NULL COMMENT '一级指标代码',
  `indicator_name`  VARCHAR(128) NOT NULL COMMENT '一级指标名称',
  `terminology`     TEXT         DEFAULT NULL COMMENT '指标术语',
  `sort_order`      INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `status`          TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `remark`          VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `created_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`         TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_l1_indicator_code` (`indicator_code`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='一级指标';

CREATE TABLE `assess_target` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `parent_id`    BIGINT       NOT NULL DEFAULT 0 COMMENT '父节点ID，0为根',
  `target_code`  VARCHAR(64)  NOT NULL COMMENT '对象编码',
  `target_name`  VARCHAR(128) NOT NULL COMMENT '对象名称',
  `sort_order`   INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `status`       TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1正常',
  `remark`       VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_target_code` (`target_code`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核对象';

CREATE TABLE `assess_indicator_l2` (
  `id`                   BIGINT         NOT NULL AUTO_INCREMENT COMMENT '主键',
  `l1_id`                BIGINT         NOT NULL COMMENT '一级指标ID',
  `subject_id`           BIGINT         NOT NULL COMMENT '考核对象(主体)ID',
  `indicator_code`       VARCHAR(64)    NOT NULL COMMENT '指标代码',
  `version_no`           VARCHAR(32)    NOT NULL DEFAULT '1' COMMENT '指标版本',
  `indicator_name`       VARCHAR(256)   NOT NULL COMMENT '二级指标名称',
  `score`                DECIMAL(12,4)  NOT NULL DEFAULT 0 COMMENT '指标分值',
  `sort_order`           INT            NOT NULL DEFAULT 0 COMMENT '排序',
  `report_template`      VARCHAR(64)    NOT NULL COMMENT '填报模板',
  `status`               TINYINT        NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `assess_criteria`      TEXT           DEFAULT NULL COMMENT '考核指标',
  `scoring_standard`     TEXT           DEFAULT NULL COMMENT '评分标准',
  `advanced_target_ref`  TEXT           DEFAULT NULL COMMENT '先进地区目标值参考',
  `province_target_ref`  TEXT           DEFAULT NULL COMMENT '省市目标值参考',
  `remark`               VARCHAR(512)   DEFAULT NULL COMMENT '备注',
  `created_at`           DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`           DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`              TINYINT        NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_l2_code_subject_ver` (`subject_id`, `indicator_code`, `version_no`),
  KEY `idx_l1_id` (`l1_id`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='二级指标';

CREATE TABLE `assess_indicator_l2_rule` (
  `id`           BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  `l2_id`        BIGINT        NOT NULL COMMENT '二级指标ID',
  `rule_name`    VARCHAR(128)  NOT NULL COMMENT '规则名称',
  `min_value`    DECIMAL(18,4) DEFAULT NULL COMMENT '区间下限(含)',
  `max_value`    DECIMAL(18,4) DEFAULT NULL COMMENT '区间上限(含)',
  `score`        DECIMAL(12,4) NOT NULL COMMENT '对应得分',
  `sort_order`   INT           NOT NULL DEFAULT 0 COMMENT '排序',
  `status`       TINYINT       NOT NULL DEFAULT 1 COMMENT '状态',
  `created_at`   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT       NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_l2_id` (`l2_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='二级指标评分规则';

CREATE TABLE `assess_scoring_rule` (
  `id`            BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_id`  BIGINT        NOT NULL COMMENT '关联指标ID',
  `rule_name`     VARCHAR(128)  NOT NULL COMMENT '细则名称',
  `min_value`     DECIMAL(18,4) DEFAULT NULL COMMENT '区间下限(含)',
  `max_value`     DECIMAL(18,4) DEFAULT NULL COMMENT '区间上限(含)',
  `score`         DECIMAL(8,2)  NOT NULL COMMENT '对应得分',
  `rule_expr`     VARCHAR(512)  DEFAULT NULL COMMENT '扩展规则JSON/表达式',
  `sort_order`    INT           NOT NULL DEFAULT 0 COMMENT '排序',
  `status`        TINYINT       NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `created_at`    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`       TINYINT       NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_indicator_id` (`indicator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='指标评分细则';

CREATE TABLE `assess_content` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `content_code` VARCHAR(64)  NOT NULL COMMENT '考核内容编码',
  `content_name` VARCHAR(128) NOT NULL COMMENT '考核内容名称',
  `description`  TEXT         DEFAULT NULL COMMENT '说明',
  `eval_types`   VARCHAR(128) DEFAULT NULL COMMENT '适用评价类型',
  `status`       TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_content_code` (`content_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核内容';

CREATE TABLE `assess_content_indicator` (
  `id`           BIGINT NOT NULL AUTO_INCREMENT,
  `content_id`   BIGINT NOT NULL COMMENT '考核内容ID',
  `indicator_id` BIGINT NOT NULL COMMENT '指标ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_content_indicator` (`content_id`, `indicator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核内容与指标关联';

CREATE TABLE `assess_evaluation_model` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `model_code`   VARCHAR(64)  NOT NULL COMMENT '模型编码',
  `model_name`   VARCHAR(128) NOT NULL COMMENT '模型名称',
  `eval_type`    VARCHAR(32)  NOT NULL COMMENT '评价类型: REGION/DEPT_SINGLE/DEPT_COMPOSITE/POST',
  `model_config` JSON         DEFAULT NULL COMMENT '模型配置(指标权重、聚合方式等)',
  `status`       TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `remark`       VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_model_code` (`model_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评价模型';

CREATE TABLE `assess_period` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `period_code`   VARCHAR(64)  NOT NULL COMMENT '周期编码',
  `period_name`   VARCHAR(128) NOT NULL COMMENT '周期名称',
  `period_type`   VARCHAR(16)  NOT NULL COMMENT '周期类型: WEEK/MONTH/QUARTER/HALF_YEAR/YEAR/CUSTOM/REALTIME',
  `cycle_template_id` BIGINT    DEFAULT NULL COMMENT '周期模板ID',
  `start_date`    DATE         NOT NULL COMMENT '开始日期',
  `end_date`      DATE         NOT NULL COMMENT '结束日期',
  `audit_start_date` DATE      DEFAULT NULL COMMENT '审核开始时间',
  `is_template`   TINYINT      NOT NULL DEFAULT 0 COMMENT '是否周期模板: 0实例 1模板',
  `status`        VARCHAR(16)  NOT NULL DEFAULT 'DRAFT' COMMENT '状态: DRAFT/ACTIVE/CLOSED',
  `remark`        VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `content_mode`  VARCHAR(16)  DEFAULT 'INDICATOR' COMMENT '内容模式',
  `total_score`   DECIMAL(8,2) DEFAULT 100.00 COMMENT '内容总分',
  `allow_attachment` TINYINT   NOT NULL DEFAULT 0 COMMENT '是否允许填报上传附件',
  `created_by`    BIGINT       DEFAULT NULL COMMENT '创建人',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`       TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_code` (`period_code`),
  KEY `idx_period_type` (`period_type`),
  KEY `idx_date_range` (`start_date`, `end_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核周期';

CREATE TABLE `assess_period_item` (
  `id`                BIGINT         NOT NULL AUTO_INCREMENT COMMENT '主键',
  `period_id`         BIGINT         NOT NULL COMMENT '考核任务ID',
  `item_type`         VARCHAR(16)    NOT NULL COMMENT 'INDICATOR/CUSTOM',
  `l1_id`             BIGINT         DEFAULT NULL,
  `l2_id`             BIGINT         DEFAULT NULL,
  `indicator_code`    VARCHAR(64)    DEFAULT NULL,
  `indicator_name`    VARCHAR(256)   DEFAULT NULL,
  `custom_content`    TEXT           DEFAULT NULL,
  `scoring_standard`  TEXT           DEFAULT NULL,
  `score_weight`      DECIMAL(8,2)   NOT NULL DEFAULT 0,
  `sort_order`        INT            NOT NULL DEFAULT 0,
  `created_at`        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_period_id` (`period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务内容明细';

CREATE TABLE `assess_period_attachment` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT,
  `period_id`    BIGINT       NOT NULL,
  `file_name`    VARCHAR(256) NOT NULL,
  `file_path`    VARCHAR(512) NOT NULL,
  `file_size`    BIGINT       DEFAULT NULL,
  `file_type`    VARCHAR(64)  DEFAULT NULL,
  `uploaded_by`  BIGINT       DEFAULT NULL,
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_period_id` (`period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务附件';

CREATE TABLE `assess_period_scope` (
  `id`         BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
  `period_id`  BIGINT      NOT NULL COMMENT '考核任务ID',
  `scope_type` VARCHAR(16) NOT NULL COMMENT 'SUBJECT=考核主体 TARGET=考核对象',
  `ref_id`     BIGINT      NOT NULL COMMENT '主体或对象ID',
  `created_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_scope` (`period_id`, `scope_type`, `ref_id`),
  KEY `idx_period_id` (`period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务适用范围';

-- =============================================================================
-- 4. 平台数据快照 (A类指标数据来源)
-- =============================================================================

DROP TABLE IF EXISTS `platform_stat_snapshot`;

CREATE TABLE `platform_stat_snapshot` (
  `id`                  BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  `period_id`           BIGINT        NOT NULL COMMENT '考核周期ID',
  `subject_id`          BIGINT        NOT NULL COMMENT '考核主体ID',
  `snapshot_date`       DATE          NOT NULL COMMENT '快照日期',
  `data_demand_count`   INT           NOT NULL DEFAULT 0 COMMENT '数据需求数',
  `data_processed_count` INT          NOT NULL DEFAULT 0 COMMENT '处理数据需求数',
  `data_share_rate`     DECIMAL(8,4)  DEFAULT NULL COMMENT '数据共享率(0-1或0-100按配置)',
  `timeliness_score`    DECIMAL(8,2)  DEFAULT NULL COMMENT '及时性原始分',
  `accuracy_score`      DECIMAL(8,2)  DEFAULT NULL COMMENT '准确性原始分',
  `raw_payload`         JSON          DEFAULT NULL COMMENT '平台原始统计JSON',
  `source_type`         VARCHAR(16)   NOT NULL DEFAULT 'PLATFORM' COMMENT '来源: PLATFORM/MOCK/MANUAL',
  `created_at`          DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_subject_date` (`period_id`, `subject_id`, `snapshot_date`),
  KEY `idx_subject_id` (`subject_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='平台统计数据快照';

-- =============================================================================
-- 5. 考核任务 / 填报 / 审核 / 结果
-- =============================================================================

DROP TABLE IF EXISTS `assess_fill_attachment`;
DROP TABLE IF EXISTS `assess_fill_detail`;
DROP TABLE IF EXISTS `assess_audit`;
DROP TABLE IF EXISTS `assess_result`;
DROP TABLE IF EXISTS `assess_fill`;
DROP TABLE IF EXISTS `assess_task`;

CREATE TABLE `assess_task` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `task_code`    VARCHAR(64)  NOT NULL COMMENT '任务编码',
  `period_id`    BIGINT       NOT NULL COMMENT '考核周期ID',
  `eval_type`    VARCHAR(32)  NOT NULL COMMENT '评价类型: REGION/DEPT_SINGLE/DEPT_COMPOSITE/POST',
  `subject_id`   BIGINT       NOT NULL COMMENT '考核主体ID',
  `model_id`     BIGINT       DEFAULT NULL COMMENT '评价模型ID',
  `assignee_id`  BIGINT       DEFAULT NULL COMMENT '指派填报人',
  `task_status`  VARCHAR(16)  NOT NULL DEFAULT 'PENDING' COMMENT '任务状态: PENDING/IN_PROGRESS/COMPLETED/CANCELLED',
  `due_date`     DATE         DEFAULT NULL COMMENT '截止日期',
  `remark`       VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `created_by`   BIGINT       DEFAULT NULL COMMENT '创建人',
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_task_code` (`task_code`),
  KEY `idx_period_eval` (`period_id`, `eval_type`),
  KEY `idx_subject_id` (`subject_id`),
  KEY `idx_task_status` (`task_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务';

CREATE TABLE `assess_fill` (
  `id`              BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  `fill_code`       VARCHAR(64)   NOT NULL COMMENT '填报单号',
  `task_id`         BIGINT        NOT NULL COMMENT '考核任务ID',
  `period_id`       BIGINT        NOT NULL COMMENT '考核周期ID',
  `eval_type`       VARCHAR(32)   NOT NULL COMMENT '评价类型',
  `subject_id`      BIGINT        NOT NULL COMMENT '考核主体ID',
  `fill_status`     VARCHAR(16)   NOT NULL DEFAULT 'DRAFT' COMMENT '填报状态: DRAFT/SUBMITTED/APPROVED/REJECTED',
  `total_score`     DECIMAL(8,2)  DEFAULT NULL COMMENT '综合得分',
  `rank_no`         INT           DEFAULT NULL COMMENT '排名',
  `submitter_id`    BIGINT        DEFAULT NULL COMMENT '提交人',
  `submitted_at`    DATETIME      DEFAULT NULL COMMENT '提交时间',
  `remark`          VARCHAR(512)  DEFAULT NULL COMMENT '填报说明',
  `created_by`      BIGINT        DEFAULT NULL COMMENT '创建人',
  `created_at`      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`         TINYINT       NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fill_code` (`fill_code`),
  UNIQUE KEY `uk_task_fill` (`task_id`),
  KEY `idx_period_subject` (`period_id`, `subject_id`),
  KEY `idx_fill_status` (`fill_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核填报主表';

CREATE TABLE `assess_fill_detail` (
  `id`               BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  `fill_id`          BIGINT        NOT NULL COMMENT '填报主表ID',
  `indicator_id`     BIGINT        NOT NULL COMMENT '指标ID',
  `indicator_type`   CHAR(1)       NOT NULL COMMENT 'A/B类',
  `auto_value`       DECIMAL(18,4) DEFAULT NULL COMMENT '系统自动值(A类,不可篡改)',
  `fill_value`       DECIMAL(18,4) DEFAULT NULL COMMENT '填报/展示值',
  `score`            DECIMAL(8,2)  DEFAULT NULL COMMENT '该项得分',
  `manual_remark`    VARCHAR(512)  DEFAULT NULL COMMENT '人工补充说明(B类)',
  `snapshot_id`      BIGINT        DEFAULT NULL COMMENT '关联平台快照ID',
  `created_at`       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fill_indicator` (`fill_id`, `indicator_id`),
  KEY `idx_indicator_id` (`indicator_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='填报指标明细';

CREATE TABLE `assess_fill_attachment` (
  `id`          BIGINT       NOT NULL AUTO_INCREMENT,
  `fill_id`     BIGINT       NOT NULL COMMENT '填报ID',
  `file_name`   VARCHAR(256) NOT NULL COMMENT '文件名',
  `file_path`   VARCHAR(512) NOT NULL COMMENT '存储路径',
  `file_size`   BIGINT       DEFAULT NULL COMMENT '文件大小(字节)',
  `file_type`   VARCHAR(32)  DEFAULT NULL COMMENT '文件类型',
  `uploaded_by` BIGINT       DEFAULT NULL COMMENT '上传人',
  `created_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_fill_id` (`fill_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='填报附件';

CREATE TABLE `assess_audit` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `fill_id`       BIGINT       NOT NULL COMMENT '填报ID',
  `audit_status`  VARCHAR(16)  NOT NULL COMMENT '审核结果: APPROVED/REJECTED',
  `audit_opinion` VARCHAR(512) DEFAULT NULL COMMENT '审核意见',
  `reject_reason` VARCHAR(512) DEFAULT NULL COMMENT '退回原因',
  `auditor_id`    BIGINT       NOT NULL COMMENT '审核人',
  `audited_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
  PRIMARY KEY (`id`),
  KEY `idx_fill_id` (`fill_id`),
  KEY `idx_auditor_id` (`auditor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核审核记录';

CREATE TABLE `assess_result` (
  `id`              BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  `result_code`     VARCHAR(64)   NOT NULL COMMENT '结果编码',
  `period_id`       BIGINT        NOT NULL COMMENT '考核周期ID',
  `eval_type`       VARCHAR(32)   NOT NULL COMMENT '评价类型',
  `subject_id`      BIGINT        NOT NULL COMMENT '考核主体ID',
  `fill_id`         BIGINT        DEFAULT NULL COMMENT '关联填报ID',
  `task_id`         BIGINT        DEFAULT NULL COMMENT '关联任务ID',
  `total_score`     DECIMAL(8,2)  NOT NULL COMMENT '综合得分',
  `rank_no`         INT           DEFAULT NULL COMMENT '排名',
  `publish_status`  VARCHAR(16)   NOT NULL DEFAULT 'UNPUBLISHED' COMMENT '发布状态: UNPUBLISHED/PUBLISHED',
  `published_at`    DATETIME      DEFAULT NULL COMMENT '发布时间',
  `result_detail`   JSON          DEFAULT NULL COMMENT '结果明细JSON',
  `generated_at`    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
  `created_at`      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_result_code` (`result_code`),
  KEY `idx_period_eval_subject` (`period_id`, `eval_type`, `subject_id`),
  KEY `idx_publish_status` (`publish_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核结果汇总';

-- =============================================================================
-- 6. 通知 / 公告 / 定制统计
-- =============================================================================

DROP TABLE IF EXISTS `assess_notice_user`;
DROP TABLE IF EXISTS `assess_custom_stat`;
DROP TABLE IF EXISTS `assess_notice`;
DROP TABLE IF EXISTS `assess_announcement`;

CREATE TABLE `assess_notice` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `notice_code`  VARCHAR(64)  NOT NULL COMMENT '通知编码',
  `title`        VARCHAR(256) NOT NULL COMMENT '标题',
  `content`      TEXT         NOT NULL COMMENT '内容',
  `notice_type`  VARCHAR(32)  NOT NULL COMMENT '类型: TODO/RESULT/REMIND/CUSTOM',
  `biz_type`     VARCHAR(32)  DEFAULT NULL COMMENT '业务类型: FILL/AUDIT/RESULT等',
  `biz_id`       BIGINT       DEFAULT NULL COMMENT '关联业务ID',
  `target_type`  VARCHAR(16)  NOT NULL DEFAULT 'USER' COMMENT '目标类型: USER/ROLE/ALL',
  `target_ids`   VARCHAR(512) DEFAULT NULL COMMENT '目标ID列表(逗号分隔)',
  `send_status`  VARCHAR(16)  NOT NULL DEFAULT 'DRAFT' COMMENT '状态: DRAFT/SENT',
  `sent_at`      DATETIME     DEFAULT NULL COMMENT '发送时间',
  `created_by`   BIGINT       DEFAULT NULL COMMENT '创建人',
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_notice_code` (`notice_code`),
  KEY `idx_notice_type` (`notice_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通知';

CREATE TABLE `assess_notice_user` (
  `id`         BIGINT   NOT NULL AUTO_INCREMENT,
  `notice_id`  BIGINT   NOT NULL COMMENT '通知ID',
  `user_id`    BIGINT   NOT NULL COMMENT '用户ID',
  `read_flag`  TINYINT  NOT NULL DEFAULT 0 COMMENT '已读: 0未读 1已读',
  `read_at`    DATETIME DEFAULT NULL COMMENT '阅读时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_notice_user` (`notice_id`, `user_id`),
  KEY `idx_user_read` (`user_id`, `read_flag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通知用户关联';

CREATE TABLE `assess_announcement` (
  `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `announce_code`   VARCHAR(64)  NOT NULL COMMENT '公告编码',
  `title`           VARCHAR(256) NOT NULL COMMENT '标题',
  `content`         TEXT         NOT NULL COMMENT '内容',
  `period_id`       BIGINT       DEFAULT NULL COMMENT '关联考核周期',
  `scope_type`      VARCHAR(16)  NOT NULL DEFAULT 'ALL' COMMENT '范围: ALL/ROLE/SUBJECT/DEPT',
  `scope_ids`       VARCHAR(512) DEFAULT NULL COMMENT '范围ID列表',
  `publish_status`  VARCHAR(16)  NOT NULL DEFAULT 'DRAFT' COMMENT '状态: DRAFT/PUBLISHED/OFFLINE',
  `published_at`    DATETIME     DEFAULT NULL COMMENT '发布时间',
  `offline_at`      DATETIME     DEFAULT NULL COMMENT '下架时间',
  `created_by`      BIGINT       DEFAULT NULL COMMENT '创建人',
  `created_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`         TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_announce_code` (`announce_code`),
  KEY `idx_publish_status` (`publish_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='公告';

CREATE TABLE `assess_custom_stat` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `stat_code`     VARCHAR(64)  NOT NULL COMMENT '定制统计编码',
  `stat_name`     VARCHAR(128) NOT NULL COMMENT '统计名称',
  `user_id`       BIGINT       NOT NULL COMMENT '定制用户ID',
  `query_config`  JSON         NOT NULL COMMENT '查询条件配置(周期、类型、主体等)',
  `notify_flag`   TINYINT      NOT NULL DEFAULT 0 COMMENT '是否通知: 0否 1是',
  `last_run_at`   DATETIME     DEFAULT NULL COMMENT '上次执行时间',
  `status`        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`       TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_stat_code` (`stat_code`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='定制绩效统计';

-- =============================================================================
-- 7. 初始化数据 - 角色
-- =============================================================================

INSERT INTO `sys_org` (`id`, `parent_id`, `org_name`, `credit_code`, `org_type`, `org_code`, `sort_order`, `introduction`, `status`) VALUES
(1, 0, '高新区', '91130000MA0000000X', 'GOV', 'GXQ_ROOT', 1, '承德市高新区', 1);

INSERT INTO `sys_role` (`id`, `role_code`, `role_name`, `description`, `sort_order`) VALUES
(1, 'SYSTEM_ADMIN',   '系统管理员', '系统管理、用户角色及全部基础配置', 1),
(2, 'PLATFORM_ADMIN', '平台管理员', '平台级配置、考核与发布管理', 2),
(3, 'DEPT_ADMIN',     '部门管理员', '本部门用户与考核业务管理', 3);

-- =============================================================================
-- 8. 初始化数据 - 用户 (密码 Qaz@123# 由 PasswordInitRunner 启动时同步)
-- =============================================================================

INSERT INTO `sys_user` (`id`, `username`, `password`, `real_name`, `phone`, `email`, `org_id`, `position`, `dept_name`, `status`) VALUES
(1, 'admin',   '$2a$10$7JB720yubVSZvUI0rEqK/.piqEKA9Skt0aQLf2EFogw2IudA2y0Ge', '系统管理员', NULL, NULL, 1, '管理员', '信息中心', 1),
(2, 'assess',  '$2a$10$7JB720yubVSZvUI0rEqK/.piqEKA9Skt0aQLf2EFogw2IudA2y0Ge', '平台管理员', NULL, NULL, 1, '管理员', '考核办',   1),
(3, 'dept1',   '$2a$10$7JB720yubVSZvUI0rEqK/.piqEKA9Skt0aQLf2EFogw2IudA2y0Ge', '部门管理员', NULL, NULL, 1, '科长',   '住建局',   1);

INSERT INTO `sys_user_role` (`user_id`, `role_id`) VALUES
(1, 1),
(2, 2),
(3, 3);

-- =============================================================================
-- 9. 初始化数据 - 权限菜单
-- =============================================================================

INSERT INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`) VALUES
(1,  0, 'dashboard',        '工作台',     'MENU', '/dashboard',        1),
(2,  0, 'assess',           '考核管理',   'MENU', NULL,                2),
(3,  2, 'assess:task',      '考核任务',   'MENU', '/assess/task',      1),
(4,  2, 'assess:fill',      '考核填报',   'MENU', '/assess/fill',      2),
(5,  2, 'assess:audit',     '考核审核',   'MENU', '/assess/audit',     3),
(6,  2, 'assess:result',    '考核结果',   'MENU', '/assess/result',    4),
(7,  0, 'publish',          '发布管理',   'MENU', NULL,                3),
(8,  7, 'publish:notice',   '通知管理',   'MENU', '/publish/notice',   1),
(9,  7, 'publish:announce', '公告管理',   'MENU', '/publish/announce', 2),
(10, 0, 'system',           '系统管理',   'DIR',  NULL,                4),
(11, 10, 'system:org',      '组织机构',   'MENU', '/system/org',       1),
(12, 10, 'system:user',     '用户管理',   'MENU', '/system/users',     2),
(13, 10, 'system:role',     '角色管理',   'MENU', '/system/roles',     3),
(19, 10, 'system:menu',     '菜单管理',   'MENU', '/system/menus',     4),
(20, 10, 'system:indicator-l1', '一级指标', 'MENU', '/indicators/l1', 5),
(21, 10, 'system:indicator-l2', '二级指标', 'MENU', '/indicators/l2', 6),
(22, 10, 'system:target',     '考核对象', 'MENU', '/targets',         4),
(15, 10, 'system:subject',  '考核主体',   'MENU', '/system/subject',   5),
(16, 10, 'system:indicator','考核指标',   'MENU', '/system/indicator', 6),
(17, 10, 'system:content',  '考核内容',   'MENU', '/system/content',   7),
(18, 10, 'system:period',   '考核周期',   'MENU', '/system/period',    8);

-- 系统管理员拥有全部权限
INSERT INTO `sys_role_permission` (`role_id`, `permission_id`)
SELECT 1, `id` FROM `sys_permission`;

-- 平台管理员: 工作台+考核+发布+考核配置
INSERT INTO `sys_role_permission` (`role_id`, `permission_id`) VALUES
(2, 1), (2, 2), (2, 3), (2, 4), (2, 5), (2, 6), (2, 7), (2, 8), (2, 9),
(2, 15), (2, 16), (2, 17), (2, 18);

-- 部门管理员: 工作台+填报+本部门用户查看
INSERT INTO `sys_role_permission` (`role_id`, `permission_id`) VALUES
(3, 1), (3, 4), (3, 12);

-- =============================================================================
-- 10. 初始化数据 - 考核指标 (必选三项 + 示例B类)
-- =============================================================================

INSERT INTO `assess_target` (`id`, `parent_id`, `target_code`, `target_name`, `sort_order`, `status`, `remark`) VALUES
(1, 0, 'ROOT',           '考核评估系统', 0, 1, NULL),
(2, 1, 'TARGET_SUBJECT', '考核主体',     1, 1, NULL),
(3, 1, 'TARGET_OBJECT',  '考核对象',     2, 1, NULL),
(4, 1, 'TARGET_PLATFORM','平台用户',     3, 1, NULL),
(5, 3, 'TARGET_DIRECT',  '直属单位',     1, 1, NULL),
(6, 3, 'TARGET_TOWN',    '乡镇街办',     2, 1, NULL),
(7, 3, 'TARGET_VERTICAL','垂管单位',     3, 0, NULL),
(8, 3, 'TARGET_SERVICE', '服务企业',     4, 0, NULL);

INSERT INTO `assess_indicator_l1` (`id`, `indicator_code`, `indicator_name`, `terminology`, `sort_order`, `status`, `remark`) VALUES
(1, '1', '开办企业111',     NULL, 100, 1, NULL),
(2, '2', '办理建筑类许可', NULL, 200, 1, NULL),
(3, '3', '获得电力',       NULL, 300, 1, NULL),
(4, '4', '获得用水',       NULL, 400, 1, NULL),
(5, '5', '获得用气',       NULL, 500, 1, NULL),
(6, '6', '登记财产',       NULL, 600, 1, NULL),
(7, '7', '缴纳税费',       NULL, 700, 1, NULL),
(8, '8', '办理破产',       NULL, 800, 1, NULL),
(9, '9', '获得信贷',       NULL, 900, 1, NULL);

INSERT INTO `assess_indicator_l2` (`id`, `l1_id`, `subject_id`, `indicator_code`, `version_no`, `indicator_name`, `score`, `sort_order`, `report_template`, `status`, `assess_criteria`, `scoring_standard`, `advanced_target_ref`, `province_target_ref`, `remark`) VALUES
(1, 1, 22, '1.1', '1', '数据需求数', 10.0000, 10100, 'PERCENT_SCORE', 1, '根据数据需求数打分', '根据数据需求数打分', '50', '50', NULL),
(2, 1, 22, '1.2', '1', '材料提交数', 10.0000, 10200, 'PERCENT_SCORE', 1, '根据材料提交数打分', '根据材料提交数打分', NULL, NULL, NULL),
(3, 2, 22, '2.1', '1', '办理建筑类许可流程', 5.0000, 20100, 'PERCENT_SCORE', 1, '工程建设分为四个阶段，各阶段时限达标情况综合评分', '工程建设分为四个阶段，各阶段时限达标情况综合评分', NULL, NULL, NULL);

INSERT INTO `assess_indicator` (`id`, `indicator_code`, `indicator_name`, `indicator_type`, `category`, `unit`, `weight`, `formula_expr`, `formula_desc`, `applicable_types`, `is_required`, `version_no`) VALUES
(1, 'DATA_DEMAND_COUNT',    '数据需求数',       'A', 'SHARE',    '件', 20.00, NULL, '统计周期内提出的数据需求总量', 'REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST', 1, 1),
(2, 'DATA_PROCESSED_COUNT', '处理数据需求数',   'A', 'SHARE',    '件', 30.00, NULL, '统计周期内已处理完成的数据需求数量', 'REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST', 1, 1),
(3, 'DATA_SHARE_RATE',      '数据共享率',       'A', 'SHARE',    '%',  30.00, 'processed/demand*100', '处理数/需求数*100，上限100', 'REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST', 1, 1),
(4, 'DATA_TIMELINESS',      '数据交换及时性',   'B', 'TIMELINESS', '分', 10.00, NULL, '日常工作记录评分', 'REGION,DEPT_SINGLE,DEPT_COMPOSITE', 0, 1),
(5, 'DATA_ACCURACY',        '数据交换准确性',   'B', 'ACCURACY',   '分', 10.00, NULL, '日常工作记录评分', 'REGION,DEPT_SINGLE,DEPT_COMPOSITE', 0, 1);

-- 数据共享率评分细则示例
INSERT INTO `assess_scoring_rule` (`indicator_id`, `rule_name`, `min_value`, `max_value`, `score`, `sort_order`) VALUES
(3, '优秀(≥90%)', 90.00, 100.00, 100.00, 1),
(3, '良好(80%-89%)', 80.00, 89.99, 85.00, 2),
(3, '合格(60%-79%)', 60.00, 79.99, 70.00, 3),
(3, '不合格(<60%)', 0.00, 59.99, 50.00, 4);

-- =============================================================================
-- 11. 初始化数据 - 考核内容
-- =============================================================================

INSERT INTO `assess_content` (`id`, `content_code`, `content_name`, `description`, `eval_types`) VALUES
(1, 'CONTENT_SHARE',     '数据共享交换考核', '对数据需求、处理及共享率进行考核', 'REGION,DEPT_SINGLE,DEPT_COMPOSITE'),
(2, 'CONTENT_QUALITY',   '数据质量考核',     '对及时性、准确性进行考核',         'REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST'),
(3, 'CONTENT_POST_WORK', '岗位履职考核',     '对网格巡查员等岗位履职评价',       'POST');

INSERT INTO `assess_content_indicator` (`content_id`, `indicator_id`) VALUES
(1, 1), (1, 2), (1, 3),
(2, 4), (2, 5),
(3, 1), (3, 2), (3, 3);

-- =============================================================================
-- 12. 初始化数据 - 评价模型
-- =============================================================================

INSERT INTO `assess_evaluation_model` (`id`, `model_code`, `model_name`, `eval_type`, `model_config`) VALUES
(1, 'MODEL_REGION',         '区域评价模型',     'REGION',          '{"indicators":[1,2,3,4,5],"aggregate":"WEIGHTED_SUM"}'),
(2, 'MODEL_DEPT_SINGLE',    '部门单一指标模型', 'DEPT_SINGLE',     '{"indicators":[1,2,3],"aggregate":"SINGLE"}'),
(3, 'MODEL_DEPT_COMPOSITE', '部门综合评价模型', 'DEPT_COMPOSITE', '{"indicators":[1,2,3,4,5],"aggregate":"WEIGHTED_SUM"}'),
(4, 'MODEL_POST',           '岗位评价模型',     'POST',            '{"indicators":[1,2,3,4,5],"aggregate":"WEIGHTED_SUM"}');

-- =============================================================================
-- 13. 初始化数据 - 考核主体 (示例树)
-- =============================================================================

INSERT INTO `assess_subject` (`id`, `subject_code`, `subject_name`, `subject_type`, `parent_id`, `level_type`, `sort_order`) VALUES
-- 区域
(1,  'REG_STREET_01',   '高新区街道一',   'REGION', 0, 'STREET',    1),
(2,  'REG_COMM_01',     'XX社区',         'REGION', 1, 'COMMUNITY', 1),
(3,  'REG_GRID_01',     '网格单元01',     'REGION', 2, 'GRID',      1),
-- 部门
(10, 'DEPT_ZJJ',        '住建局',         'DEPT',   0, 'DEPT',      1),
(11, 'DEPT_GAJ',        '公安局',         'DEPT',   0, 'DEPT',      2),
(12, 'DEPT_SWJ',        '商务局',         'DEPT',   0, 'DEPT',      3),
(22, 'DEPT_SPJ',        '审批局',         'DEPT',   0, 'DEPT',      4),
-- 岗位
(20, 'POST_INS_01',     '网格巡查员张三', 'POST',   0, 'INSPECTOR', 1),
(21, 'POST_INS_02',     '网格巡查员李四', 'POST',   0, 'INSPECTOR', 2);

-- =============================================================================
-- 14. 初始化数据 - 考核周期模板
-- =============================================================================

INSERT INTO `assess_period` (`id`, `period_code`, `period_name`, `period_type`, `start_date`, `end_date`, `is_template`, `status`, `remark`) VALUES
(1,  'TMPL_WEEK',       '周评价模板',     'WEEK',       '2026-01-01', '2026-12-31', 1, 'ACTIVE', '以自然周为周期'),
(2,  'TMPL_MONTH',      '月度评价模板',   'MONTH',      '2026-01-01', '2026-12-31', 1, 'ACTIVE', '以自然月为周期'),
(3,  'TMPL_QUARTER',    '季度评价模板',   'QUARTER',    '2026-01-01', '2026-12-31', 1, 'ACTIVE', '以自然季度为周期'),
(4,  'TMPL_HALF_YEAR',  '半年评价模板',   'HALF_YEAR',  '2026-01-01', '2026-12-31', 1, 'ACTIVE', '建议默认综合考核周期'),
(5,  'TMPL_YEAR',       '年度评价模板',   'YEAR',       '2026-01-01', '2026-12-31', 1, 'ACTIVE', '以自然年为周期'),
(6,  'TMPL_CUSTOM',     '自定义周期模板', 'CUSTOM',     '2026-01-01', '2026-12-31', 1, 'ACTIVE', '自定义起止时间'),
(7,  'TMPL_REALTIME',   '实时评价',       'REALTIME',   '2026-01-01', '2026-12-31', 1, 'ACTIVE', '即时统计');

-- 示例：2026年上半年考核实例
INSERT INTO `assess_period` (`id`, `period_code`, `period_name`, `period_type`, `start_date`, `end_date`, `is_template`, `status`, `created_by`, `remark`) VALUES
(101, 'P2026_H1', '2026年上半年考核', 'HALF_YEAR', '2026-01-01', '2026-06-30', '2026-07-01', 0, 'ACTIVE', 2, '2026年上半年数据共享交换考核');

INSERT INTO `assess_period` (`id`, `period_code`, `period_name`, `period_type`, `start_date`, `end_date`, `audit_start_date`, `is_template`, `status`, `remark`) VALUES
(201, '202601', '考核评价',         'HALF_YEAR', '2023-11-01', '2099-12-31', '2024-03-05', 0, 'ACTIVE', '统计周期内各主体提报的有效数据需求总量，按提报规范性、完整性评分。'),
(202, '202602', '处理数据需求评价', 'HALF_YEAR', '2023-11-01', '2099-12-31', '2024-03-05', 0, 'ACTIVE', '统计周期内数据需求处理完成情况。'),
(203, '202603', '数据共享评价',       'HALF_YEAR', '2023-11-01', '2099-12-31', '2024-03-05', 0, 'ACTIVE', '数据共享交换及时性、准确性综合评价。');

-- =============================================================================
-- 15. 初始化数据 - 示例平台快照 (Mock)
-- =============================================================================

INSERT INTO `platform_stat_snapshot` (`period_id`, `subject_id`, `snapshot_date`, `data_demand_count`, `data_processed_count`, `data_share_rate`, `source_type`) VALUES
(101, 10, '2026-06-30', 120, 108, 90.0000, 'MOCK'),
(101, 11, '2026-06-30',  80,  64, 80.0000, 'MOCK'),
(101, 12, '2026-06-30',  50,  45, 90.0000, 'MOCK'),
(101,  1, '2026-06-30', 200, 180, 90.0000, 'MOCK'),
(101, 20, '2026-06-30',  30,  28, 93.3333, 'MOCK');

-- =============================================================================
-- 16. 初始化数据 - 示例考核任务与填报 (演示闭环)
-- =============================================================================

INSERT INTO `assess_task` (`id`, `task_code`, `period_id`, `eval_type`, `subject_id`, `model_id`, `assignee_id`, `task_status`, `due_date`, `created_by`) VALUES
(1, 'TASK2026H1_DEPT_10', 101, 'DEPT_COMPOSITE', 10, 3, 3, 'PENDING',   '2026-07-15', 2),
(2, 'TASK2026H1_DEPT_11', 101, 'DEPT_COMPOSITE', 11, 3, 3, 'PENDING',   '2026-07-15', 2),
(3, 'TASK2026H1_REG_01',  101, 'REGION',         1,  1, 3, 'COMPLETED', '2026-07-15', 2);

INSERT INTO `assess_fill` (`id`, `fill_code`, `task_id`, `period_id`, `eval_type`, `subject_id`, `fill_status`, `total_score`, `rank_no`, `submitter_id`, `submitted_at`, `created_by`) VALUES
(1, 'FILL2026H1_001', 3, 101, 'REGION', 1, 'APPROVED', 88.50, 1, 3, '2026-07-01 10:00:00', 3);

INSERT INTO `assess_fill_detail` (`fill_id`, `indicator_id`, `indicator_type`, `auto_value`, `fill_value`, `score`, `snapshot_id`) VALUES
(1, 1, 'A', 200.0000, 200.0000, 20.00, NULL),
(1, 2, 'A', 180.0000, 180.0000, 30.00, NULL),
(1, 3, 'A',  90.0000,  90.0000, 30.00, NULL),
(1, 4, 'B', NULL, 8.5000, 4.25, NULL),
(1, 5, 'B', NULL, 8.5000, 4.25, NULL);

INSERT INTO `assess_audit` (`fill_id`, `audit_status`, `audit_opinion`, `auditor_id`) VALUES
(1, 'APPROVED', '数据完整，同意通过', 4);

INSERT INTO `assess_result` (`result_code`, `period_id`, `eval_type`, `subject_id`, `fill_id`, `task_id`, `total_score`, `rank_no`, `publish_status`, `published_at`, `result_detail`) VALUES
('RES2026H1_REG_01', 101, 'REGION', 1, 1, 3, 88.50, 1, 'PUBLISHED', '2026-07-02 09:00:00',
 '{"subjectName":"高新区街道一","indicators":[{"code":"DATA_DEMAND_COUNT","score":20},{"code":"DATA_PROCESSED_COUNT","score":30},{"code":"DATA_SHARE_RATE","score":30}]}');

-- =============================================================================
-- 17. 初始化数据 - 通知管理测试数据
-- =============================================================================

INSERT INTO `assess_notice` (`id`, `notice_code`, `title`, `content`, `notice_type`, `biz_type`, `biz_id`, `target_type`, `target_ids`, `send_status`, `sent_at`, `created_by`) VALUES
(1, 'NT20260601001', '2026年上半年考核填报提醒', '请各责任单位于2026年7月15日前完成上半年数据共享交换考核填报，逾期将影响综合评分。', 'TODO', 'FILL', NULL, 'ROLE', '3', 'SENT', '2026-06-01 09:00:00', 2),
(2, 'NT20260615002', '考核填报待审核通知', '街道一区域评价填报已提交，请审核人员及时处理。', 'TODO', 'AUDIT', 1, 'ROLE', '4', 'SENT', '2026-07-01 14:30:00', 2),
(3, 'NT20260702003', '2026年上半年考核结果发布', '2026年上半年数据共享交换考核结果已发布，请登录系统查看本部门排名与得分明细。', 'RESULT', 'RESULT', NULL, 'ALL', NULL, 'SENT', '2026-07-02 09:00:00', 2),
(4, 'NT20260710004', '数据交换及时性专项提醒', '近期部分部门数据更新滞后，请加强日常数据共享交换及时性管理。', 'REMIND', NULL, NULL, 'ROLE', '2,3', 'SENT', '2026-07-10 08:00:00', 2),
(5, 'NT20260720005', '下半年考核准备工作通知', '下半年考核周期即将启动，请提前核对考核主体与指标配置。（草稿，待发送）', 'CUSTOM', NULL, NULL, 'ALL', NULL, 'DRAFT', NULL, 2),
(6, 'NT20260720006', '网格巡查员岗位评价提醒', '请完成所属网格巡查员岗位评价相关数据核对。（草稿）', 'TODO', 'FILL', NULL, 'USER', '3', 'DRAFT', NULL, 2);

INSERT INTO `assess_notice_user` (`notice_id`, `user_id`, `read_flag`, `read_at`) VALUES
(1, 3, 1, '2026-06-01 10:00:00'),
(2, 4, 0, NULL),
(3, 1, 1, '2026-07-02 10:00:00'),
(3, 2, 1, '2026-07-02 10:05:00'),
(3, 3, 0, NULL),
(4, 2, 1, '2026-07-10 09:00:00');

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================================
-- 执行完毕
-- 表数量: 24
-- 默认账号: admin / Qaz@123# (assess、dept1 等同密码，启动时自动同步)
-- =============================================================================
