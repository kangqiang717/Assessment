-- 考核任务：周期模板关联、考核内容明细、附件（已有库执行）

USE `assessment_db`;



CREATE TABLE IF NOT EXISTS `assess_period_item` (

  `id`                BIGINT         NOT NULL AUTO_INCREMENT COMMENT '主键',

  `period_id`         BIGINT         NOT NULL COMMENT '考核任务(周期实例)ID',

  `item_type`         VARCHAR(16)    NOT NULL COMMENT 'INDICATOR/CUSTOM',

  `l1_id`             BIGINT         DEFAULT NULL COMMENT '一级指标ID',

  `l2_id`             BIGINT         DEFAULT NULL COMMENT '二级指标ID',

  `indicator_code`    VARCHAR(64)    DEFAULT NULL COMMENT '指标代码',

  `indicator_name`    VARCHAR(256)   DEFAULT NULL COMMENT '指标名称',

  `custom_content`    TEXT           DEFAULT NULL COMMENT '自定义考核内容',

  `scoring_standard`  TEXT           DEFAULT NULL COMMENT '自定义评分标准',

  `score_weight`      DECIMAL(8,2)   NOT NULL DEFAULT 0 COMMENT '分值或占比',

  `sort_order`        INT            NOT NULL DEFAULT 0 COMMENT '排序',

  `created_at`        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,

  `updated_at`        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  PRIMARY KEY (`id`),

  KEY `idx_period_id` (`period_id`)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务内容明细';



CREATE TABLE IF NOT EXISTS `assess_period_attachment` (

  `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',

  `period_id`    BIGINT       NOT NULL COMMENT '考核任务ID',

  `file_name`    VARCHAR(256) NOT NULL COMMENT '文件名',

  `file_path`    VARCHAR(512) NOT NULL COMMENT '存储路径',

  `file_size`    BIGINT       DEFAULT NULL COMMENT '字节',

  `file_type`    VARCHAR(64)  DEFAULT NULL COMMENT 'MIME/扩展名',

  `uploaded_by`  BIGINT       DEFAULT NULL COMMENT '上传人',

  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

  PRIMARY KEY (`id`),

  KEY `idx_period_id` (`period_id`)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务附件';



-- 若列已存在会报错，可忽略对应语句

ALTER TABLE `assess_period` ADD COLUMN `cycle_template_id` BIGINT DEFAULT NULL COMMENT '周期模板ID' AFTER `period_type`;

ALTER TABLE `assess_period` ADD COLUMN `content_mode` VARCHAR(16) DEFAULT 'INDICATOR' COMMENT '内容模式' AFTER `remark`;

ALTER TABLE `assess_period` ADD COLUMN `total_score` DECIMAL(8,2) DEFAULT 100.00 COMMENT '内容总分' AFTER `content_mode`;

