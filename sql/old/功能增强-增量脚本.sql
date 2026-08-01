-- 功能增强：考核周期字段、任务附件开关、通知公告菜单
-- 建议先执行: 考核周期-字段补齐.sql（可重复执行）
-- 执行: mysql -u root -p assessment_db < 功能增强-增量脚本.sql

USE `assessment_db`;

-- 若未执行 考核周期-字段补齐.sql，以下单条 ALTER 可能报错，可忽略已存在列的错误
ALTER TABLE `assess_period` ADD COLUMN `audit_start_date` DATE DEFAULT NULL COMMENT '审核开始时间' AFTER `end_date`;
ALTER TABLE `assess_period` ADD COLUMN `allow_attachment` TINYINT NOT NULL DEFAULT 0 COMMENT '是否允许填报上传附件: 0否 1是' AFTER `total_score`;

INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(24, 10, 'system:notice', '通知公告', 'MENU', '/system/notices', 8, 1);
