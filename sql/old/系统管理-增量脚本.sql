-- 已有 assessment_db 库升级：组织机构 + 用户扩展字段
-- 执行: mysql -u root -p assessment_db < 系统管理-增量脚本.sql

USE `assessment_db`;

CREATE TABLE IF NOT EXISTS `sys_org` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `parent_id`     BIGINT       NOT NULL DEFAULT 0 COMMENT '父级机构ID，0为根',
  `org_name`      VARCHAR(128) NOT NULL COMMENT '组织机构名称',
  `credit_code`   VARCHAR(32)  DEFAULT NULL COMMENT '统一社会信用代码',
  `org_type`      VARCHAR(32)  NOT NULL COMMENT '机构类型',
  `org_code`      VARCHAR(64)  NOT NULL COMMENT '机构编码(内部)',
  `sort_order`    INT          NOT NULL DEFAULT 0 COMMENT '排序',
  `introduction`  TEXT         DEFAULT NULL COMMENT '机构介绍',
  `status`        TINYINT      NOT NULL DEFAULT 1 COMMENT '状态',
  `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`       TINYINT      NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_org_code` (`org_code`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='组织机构';

INSERT IGNORE INTO `sys_org` (`id`, `parent_id`, `org_name`, `credit_code`, `org_type`, `org_code`, `sort_order`, `introduction`, `status`)
VALUES (1, 0, '高新区', '91130000MA0000000X', 'GOV', 'GXQ_ROOT', 1, '承德市高新区', 1);

-- 若列已存在可跳过对应语句
ALTER TABLE `sys_user` ADD COLUMN `org_id` BIGINT DEFAULT NULL COMMENT '所属组织机构ID' AFTER `email`;
ALTER TABLE `sys_user` ADD COLUMN `position` VARCHAR(64) DEFAULT NULL COMMENT '职位' AFTER `org_id`;

UPDATE `sys_user` SET `org_id` = 1 WHERE `org_id` IS NULL;

-- 菜单管理（若不存在）
INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(19, 10, 'system:menu', '菜单管理', 'MENU', '/system/menus', 4, 1);

UPDATE `sys_permission` SET `perm_type` = 'DIR' WHERE `id` = 10 AND `perm_code` = 'system';

INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(20, 10, 'system:indicator-l1', '一级指标', 'MENU', '/indicators/l1', 5, 1),
(21, 10, 'system:indicator-l2', '二级指标', 'MENU', '/indicators/l2', 6, 1),
(22, 10, 'system:target', '考核对象', 'MENU', '/targets', 4, 1);
