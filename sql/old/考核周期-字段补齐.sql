-- 考核周期表字段补齐（库结构落后于代码时执行）
-- 执行: mysql -u root -p assessment_db < 考核周期-字段补齐.sql

USE `assessment_db`;

SET @db := DATABASE();

-- audit_start_date
SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `audit_start_date` DATE DEFAULT NULL COMMENT ''审核开始时间'' AFTER `end_date`',
    'SELECT ''skip audit_start_date'''
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'audit_start_date'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- cycle_template_id
SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `cycle_template_id` BIGINT DEFAULT NULL COMMENT ''周期模板ID'' AFTER `period_type`',
    'SELECT ''skip cycle_template_id'''
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'cycle_template_id'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- content_mode
SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `content_mode` VARCHAR(16) DEFAULT ''INDICATOR'' COMMENT ''内容模式'' AFTER `remark`',
    'SELECT ''skip content_mode'''
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'content_mode'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- total_score
SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `total_score` DECIMAL(8,2) DEFAULT 100.00 COMMENT ''内容总分'' AFTER `content_mode`',
    'SELECT ''skip total_score'''
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'total_score'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- assess_category（考核类型：REGION/DEPT/POST）
SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `assess_category` VARCHAR(16) DEFAULT NULL COMMENT ''考核类型'' AFTER `period_type`',
    'SELECT ''skip assess_category'''
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'assess_category'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- allow_attachment
SET @sql := (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE `assess_period` ADD COLUMN `allow_attachment` TINYINT NOT NULL DEFAULT 0 COMMENT ''是否允许填报上传附件'' AFTER `total_score`',
    'SELECT ''skip allow_attachment'''
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'assess_period' AND COLUMN_NAME = 'allow_attachment'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
