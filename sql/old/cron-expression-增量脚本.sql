-- 考核周期增加 Cron 表达式字段
SET @db = DATABASE();

SET @sql = (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `cron_expression` VARCHAR(128) DEFAULT NULL COMMENT ''Cron表达式(Quartz 6位)'' AFTER `period_type`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'cron_expression'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
