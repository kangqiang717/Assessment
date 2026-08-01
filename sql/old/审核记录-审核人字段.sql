-- 审核记录增加审核人姓名、联系方式（手动填写）
SET @db = DATABASE();

SET @sql = (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_audit` ADD COLUMN `auditor_name` VARCHAR(64) DEFAULT NULL COMMENT ''审核人姓名'' AFTER `auditor_id`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_audit' AND COLUMN_NAME = 'auditor_name'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_audit` ADD COLUMN `auditor_phone` VARCHAR(32) DEFAULT NULL COMMENT ''审核人联系方式'' AFTER `auditor_name`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_audit' AND COLUMN_NAME = 'auditor_phone'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 周期类型字典：天评价、小时评价、半月评价
INSERT IGNORE INTO `sys_dict_item` (`dict_type`, `dict_code`, `dict_label`, `sort_order`, `status`) VALUES
('period_type', 'DAY', '天评价', 7, 1),
('period_type', 'HOUR', '小时评价', 8, 1),
('period_type', 'HALF_MONTH', '半月评价', 9, 1);
