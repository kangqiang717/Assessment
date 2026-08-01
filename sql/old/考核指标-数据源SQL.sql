-- 考核指标 A 类：数据源 + SQL 配置
-- 执行: mysql -u root -p assessment_db < 考核指标-数据源SQL.sql

USE `assessment_db`;

ALTER TABLE `assess_indicator`
  ADD COLUMN `datasource_id` BIGINT DEFAULT NULL COMMENT '数据源ID(A类)' AFTER `formula_desc`,
  ADD COLUMN `db_catalog` VARCHAR(128) DEFAULT NULL COMMENT '库名/Catalog(A类)' AFTER `datasource_id`,
  ADD COLUMN `db_schema` VARCHAR(128) DEFAULT NULL COMMENT 'Schema(A类,可选)' AFTER `db_catalog`,
  ADD COLUMN `query_sql` TEXT DEFAULT NULL COMMENT '取数SQL(A类,仅SELECT)' AFTER `db_schema`;

ALTER TABLE `assess_indicator` ADD KEY `idx_datasource_id` (`datasource_id`);
