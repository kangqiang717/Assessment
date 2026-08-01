-- 考核对象（树形）
USE `assessment_db`;

CREATE TABLE IF NOT EXISTS `assess_target` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `parent_id`    BIGINT       NOT NULL DEFAULT 0 COMMENT '父节点ID，0为根',
  `target_code`  VARCHAR(64)  NOT NULL COMMENT '对象编码',
  `target_name`  VARCHAR(128) NOT NULL COMMENT '对象名称',
  `sort_order`   INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `status`       TINYINT      NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1正常',
  `remark`       VARCHAR(512) DEFAULT NULL COMMENT '备注',
  `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_target_code` (`target_code`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核对象';

INSERT IGNORE INTO `assess_target` (`id`, `parent_id`, `target_code`, `target_name`, `sort_order`, `status`, `remark`) VALUES
(1, 0, 'ROOT',           '考核评估系统', 0, 1, NULL),
(2, 1, 'TARGET_SUBJECT', '考核主体',     1, 1, NULL),
(3, 1, 'TARGET_OBJECT',  '考核对象',     2, 1, NULL),
(4, 1, 'TARGET_PLATFORM','平台用户',     3, 1, NULL),
(5, 3, 'TARGET_DIRECT',  '直属单位',     1, 1, NULL),
(6, 3, 'TARGET_TOWN',    '乡镇街办',     2, 1, NULL),
(7, 3, 'TARGET_VERTICAL','垂管单位',     3, 0, NULL),
(8, 3, 'TARGET_SERVICE', '服务企业',     4, 0, NULL);

INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(22, 10, 'system:target', '考核对象', 'MENU', '/targets', 4, 1);
