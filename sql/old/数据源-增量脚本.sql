-- 数据源管理模块
-- 执行: mysql -u root -p assessment_db < 数据源-增量脚本.sql

USE `assessment_db`;

CREATE TABLE IF NOT EXISTS `sys_datasource` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name`          VARCHAR(128) NOT NULL COMMENT '数据源名称',
  `db_type`       VARCHAR(32)  NOT NULL COMMENT '数据库类型',
  `host`          VARCHAR(256) NOT NULL COMMENT '主机',
  `port`          INT          NOT NULL COMMENT '端口',
  `database_name` VARCHAR(128) DEFAULT NULL COMMENT '库名/SID/服务名',
  `schema_name`   VARCHAR(128) DEFAULT NULL COMMENT '默认 Schema',
  `username`      VARCHAR(128) NOT NULL COMMENT '用户名',
  `password`      VARCHAR(512) NOT NULL COMMENT '密码',
  `jdbc_url`      VARCHAR(1024) DEFAULT NULL COMMENT '自定义 JDBC URL（优先）',
  `extra_params`  VARCHAR(512) DEFAULT NULL COMMENT '额外连接参数',
  `remark`        VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `status`        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态 1启用 0禁用',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`       TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_db_type` (`db_type`),
  KEY `idx_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据源配置';

INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(23, 10, 'system:datasource', '数据源', 'MENU', '/system/datasources', 7, 1);
