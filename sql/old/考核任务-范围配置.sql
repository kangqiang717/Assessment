-- 考核任务：考核主体 / 考核对象 范围配置

USE `assessment_db`;



CREATE TABLE IF NOT EXISTS `assess_period_scope` (

  `id`         BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',

  `period_id`  BIGINT      NOT NULL COMMENT '考核任务(周期实例)ID',

  `scope_type` VARCHAR(16) NOT NULL COMMENT 'SUBJECT=考核主体 TARGET=考核对象',

  `ref_id`     BIGINT      NOT NULL COMMENT '主体或对象ID',

  `created_at` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,

  PRIMARY KEY (`id`),

  UNIQUE KEY `uk_period_scope` (`period_id`, `scope_type`, `ref_id`),

  KEY `idx_period_id` (`period_id`)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务适用范围';

