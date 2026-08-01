-- 标记填报是否已保存过草稿（用于待填报列表「填报/编辑/提交」流程）
SET @db = DATABASE();

SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
   WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_fill' AND COLUMN_NAME = 'draft_saved') = 0,
  'ALTER TABLE `assess_fill` ADD COLUMN `draft_saved` TINYINT NOT NULL DEFAULT 0 COMMENT ''是否已保存草稿：0否 1是'' AFTER `filler_phone`',
  'SELECT ''draft_saved already exists'' AS msg'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE `assess_fill`
SET `draft_saved` = 1
WHERE `draft_saved` = 0
  AND (`updated_at` > `created_at` OR `filler_name` IS NOT NULL OR `remark` IS NOT NULL);
