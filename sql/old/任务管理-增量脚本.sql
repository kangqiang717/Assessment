-- 系统定时任务管理
USE `assessment_db`;
drop TABLE IF EXISTS `sys_scheduled_task`;
drop TABLE IF EXISTS `dashboard_stats_cache`;

CREATE TABLE IF NOT EXISTS `sys_scheduled_task` (
  `id`               BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `task_code`        VARCHAR(64)  NOT NULL COMMENT '任务编码',
  `task_name`        VARCHAR(128) NOT NULL COMMENT '任务名称',
  `task_desc`        VARCHAR(512) DEFAULT NULL COMMENT '任务说明',
  `execute_time`     VARCHAR(8)   NOT NULL DEFAULT '00:00' COMMENT '每日执行时间 HH:mm',
  `status`           TINYINT      NOT NULL DEFAULT 1 COMMENT '1启用 0停止',
  `last_run_at`      DATETIME     DEFAULT NULL COMMENT '上次执行时间',
  `last_run_status`  VARCHAR(16)  DEFAULT NULL COMMENT 'SUCCESS/FAILED',
  `last_run_message` VARCHAR(512) DEFAULT NULL COMMENT '上次执行结果',
  `last_duration_ms` BIGINT       DEFAULT NULL COMMENT '上次耗时毫秒',
  `sort_order`       INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `created_at`       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`          TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_task_code` (`task_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='系统定时任务';

CREATE TABLE IF NOT EXISTS `dashboard_stats_cache` (
  `id`         BIGINT      NOT NULL AUTO_INCREMENT,
  `role_type`  VARCHAR(16) NOT NULL COMMENT 'PLATFORM/DEPT',
  `stats_json` MEDIUMTEXT  NOT NULL COMMENT '统计数据JSON',
  `updated_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_type` (`role_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='首页统计缓存';

INSERT IGNORE INTO `sys_scheduled_task` (`task_code`, `task_name`, `task_desc`, `execute_time`, `status`, `sort_order`) VALUES
('DASHBOARD_STATS', '首页指标统计更新', '每日刷新平台/部门管理员首页统计数据缓存', '00:00', 1, 1),
('PERIOD_TASK_SYNC', '周期考核任务同步', '按周期规则同步考核实例状态，并从周期模板生成当期考核任务', '00:00', 1, 2),
('OVERDUE_FILL_CHECK', '超时未填报检查', '检查已超过填报截止日期的考核任务并标记超时未填报', '00:00', 1, 3),
('NOTICE_REMIND', '通知待办提醒', '扫描待发布/待办通知并生成提醒（预留）', '08:00', 0, 4);

INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(26, 10, 'system:scheduled-task', '任务管理', 'MENU', '/system/scheduled-tasks', 10, 1);
