-- 填报单增加填报人、联系方式
SET @db = DATABASE();

SET @sql = (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_fill` ADD COLUMN `filler_name` VARCHAR(64) DEFAULT NULL COMMENT ''填报人'' AFTER `remark`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_fill' AND COLUMN_NAME = 'filler_name'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_fill` ADD COLUMN `filler_phone` VARCHAR(32) DEFAULT NULL COMMENT ''填报人联系方式'' AFTER `filler_name`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_fill' AND COLUMN_NAME = 'filler_phone'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
