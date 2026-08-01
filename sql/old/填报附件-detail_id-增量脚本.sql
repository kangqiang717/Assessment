-- 填报附件关联明细行（可重复执行）
SET @db = DATABASE();

SET @sql = (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_fill_attachment` ADD COLUMN `fill_detail_id` BIGINT DEFAULT NULL COMMENT ''填报明细ID'' AFTER `fill_id`',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_fill_attachment' AND COLUMN_NAME = 'fill_detail_id'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
