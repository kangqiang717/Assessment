-- 一级指标管理
USE `assessment_db`;

CREATE TABLE IF NOT EXISTS `assess_indicator_l1` (
  `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_code`  VARCHAR(64)  NOT NULL COMMENT '一级指标代码',
  `indicator_name`  VARCHAR(128) NOT NULL COMMENT '一级指标名称',
  `terminology`     TEXT         DEFAULT NULL COMMENT '指标术语',
  `sort_order`      INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `status`          TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `remark`          VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `created_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`         TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_l1_indicator_code` (`indicator_code`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='一级指标';

INSERT IGNORE INTO `assess_indicator_l1` (`id`, `indicator_code`, `indicator_name`, `terminology`, `sort_order`, `status`, `remark`) VALUES
(1, '1', '开办企业111',     NULL, 100, 1, NULL),
(2, '2', '办理建筑类许可', NULL, 200, 1, NULL),
(3, '3', '获得电力',       NULL, 300, 1, NULL),
(4, '4', '获得用水',       NULL, 400, 1, NULL),
(5, '5', '获得用气',       NULL, 500, 1, NULL),
(6, '6', '登记财产',       NULL, 600, 1, NULL),
(7, '7', '缴纳税费',       NULL, 700, 1, NULL),
(8, '8', '办理破产',       NULL, 800, 1, NULL),
(9, '9', '获得信贷',       NULL, 900, 1, NULL);
