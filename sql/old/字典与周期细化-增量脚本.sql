-- 字典管理 + 考核周期起始点字段
USE `assessment_db`;

SET @db := DATABASE();

-- sys_dict
CREATE TABLE IF NOT EXISTS `sys_dict` (
  `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `dict_type`   VARCHAR(64)  NOT NULL COMMENT '字典类型编码',
  `dict_code`   VARCHAR(64)  NOT NULL COMMENT '字典项编码',
  `dict_label`  VARCHAR(128) NOT NULL COMMENT '字典项名称',
  `sort_order`  INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `status`      TINYINT      NOT NULL DEFAULT 1 COMMENT '1启用 0停用',
  `remark`      VARCHAR(256) DEFAULT NULL COMMENT '备注',
  `created_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`     TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_dict_type_code` (`dict_type`, `dict_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统字典';

-- cycle_start_weekday
SET @sql := (
  SELECT IF(COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `cycle_start_weekday` TINYINT DEFAULT NULL COMMENT ''周评价起始星期(1-7)'' AFTER `period_type`',
    'SELECT ''skip cycle_start_weekday''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'cycle_start_weekday'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- cycle_start_day
SET @sql := (
  SELECT IF(COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `cycle_start_day` TINYINT DEFAULT NULL COMMENT ''起始日(1-31)'' AFTER `cycle_start_weekday`',
    'SELECT ''skip cycle_start_day''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'cycle_start_day'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- cycle_start_month
SET @sql := (
  SELECT IF(COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `cycle_start_month` TINYINT DEFAULT NULL COMMENT ''起始月(1-12)'' AFTER `cycle_start_day`',
    'SELECT ''skip cycle_start_month''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'cycle_start_month'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 字典菜单
INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(25, 10, 'system:dict', '字典管理', 'MENU', '/system/dicts', 9, 1);

-- 初始字典数据（与前端 dict.js 对齐，可重复执行）
INSERT IGNORE INTO `sys_dict` (`dict_type`, `dict_code`, `dict_label`, `sort_order`, `status`) VALUES
('notice_type', 'TODO', '待办提醒', 1, 1),
('notice_type', 'RESULT', '结果通知', 2, 1),
('notice_type', 'REMIND', '系统提醒', 3, 1),
('notice_type', 'CUSTOM', '自定义', 4, 1),
('org_type', 'GOV', '政府机关', 1, 1),
('org_type', 'DEPT', '部门', 2, 1),
('org_type', 'ENTERPRISE', '企事业单位', 3, 1),
('org_type', 'OTHER', '其他', 4, 1),
('period_type', 'WEEK', '周评价', 1, 1),
('period_type', 'MONTH', '月度评价', 2, 1),
('period_type', 'QUARTER', '季度评价', 3, 1),
('period_type', 'HALF_YEAR', '半年评价', 4, 1),
('period_type', 'YEAR', '年度评价', 5, 1),
('period_type', 'CUSTOM', '自定义', 6, 1),
('period_type', 'REALTIME', '实时评价', 7, 1),
('assess_category', 'REGION', '区域评价', 1, 1),
('assess_category', 'DEPT', '部门评价', 2, 1),
('assess_category', 'POST', '岗位评价', 3, 1),
('data_source', 'SYSTEM', '系统', 1, 1),
('data_source', 'MANUAL', '人工', 2, 1),
('send_status', 'DRAFT', '草稿', 1, 1),
('send_status', 'SENT', '已发布', 2, 1),
('target_type', 'ALL', '全部用户', 1, 1),
('target_type', 'USER', '指定用户', 2, 1),
('perm_type', 'DIR', '目录', 1, 1),
('perm_type', 'MENU', '菜单', 2, 1),
('perm_type', 'BUTTON', '按钮', 3, 1),
('perm_type', 'API', '接口', 4, 1);
