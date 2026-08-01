-- 考核任务（考核周期实例）扩展字段
USE `assessment_db`;

ALTER TABLE `assess_period` ADD COLUMN `audit_start_date` DATE DEFAULT NULL COMMENT '审核开始时间' AFTER `end_date`;

-- 示例考核任务数据（与参考界面一致，可按需调整）
INSERT IGNORE INTO `assess_period` (`id`, `period_code`, `period_name`, `period_type`, `start_date`, `end_date`, `audit_start_date`, `is_template`, `status`, `remark`) VALUES
(201, '202601', '考核评价',         'HALF_YEAR', '2023-11-01', '2099-12-31', '2024-03-05', 0, 'ACTIVE', '统计周期内各主体提报的有效数据需求总量，按提报规范性、完整性评分，提报无遗漏、符合规范得满分，缺漏或不规范按比例扣分。'),
(202, '202602', '处理数据需求评价', 'HALF_YEAR', '2023-11-01', '2099-12-31', '2024-03-05', 0, 'ACTIVE', '统计周期内数据需求处理完成情况。'),
(203, '202603', '数据共享评价',       'HALF_YEAR', '2023-11-01', '2099-12-31', '2024-03-05', 0, 'ACTIVE', '数据共享交换及时性、准确性综合评价。');
