-- 考核任务指标明细扩展 + 考核暂停状态说明
USE `assessment_db`;

ALTER TABLE `assess_period_item` ADD COLUMN `data_source_type` VARCHAR(16) DEFAULT 'MANUAL' COMMENT 'MANUAL/SYSTEM' AFTER `indicator_name`;
ALTER TABLE `assess_period_item` ADD COLUMN `datasource_id` BIGINT DEFAULT NULL COMMENT '数据源ID' AFTER `data_source_type`;
ALTER TABLE `assess_period_item` ADD COLUMN `db_catalog` VARCHAR(128) DEFAULT NULL COMMENT '库名' AFTER `datasource_id`;
ALTER TABLE `assess_period_item` ADD COLUMN `db_schema` VARCHAR(128) DEFAULT NULL COMMENT 'Schema' AFTER `db_catalog`;
ALTER TABLE `assess_period_item` ADD COLUMN `db_table_name` VARCHAR(128) DEFAULT NULL COMMENT '数据表' AFTER `db_schema`;
ALTER TABLE `assess_period_item` ADD COLUMN `query_sql` TEXT DEFAULT NULL COMMENT '取数SQL' AFTER `db_table_name`;
ALTER TABLE `assess_period_item` ADD COLUMN `assess_content` TEXT DEFAULT NULL COMMENT '考核内容' AFTER `query_sql`;
ALTER TABLE `assess_period_item` ADD COLUMN `evaluation_standard` TEXT DEFAULT NULL COMMENT '评价标准' AFTER `assess_content`;
ALTER TABLE `assess_period_item` ADD COLUMN `score_ratio` DECIMAL(8,2) DEFAULT NULL COMMENT '占比%' AFTER `score_weight`;
ALTER TABLE `assess_period_item` ADD COLUMN `allow_attachment` TINYINT NOT NULL DEFAULT 0 COMMENT '是否支持上传附件 0否1是' AFTER `score_ratio`;
