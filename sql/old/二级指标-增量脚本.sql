-- 二级指标管理
USE `assessment_db`;

CREATE TABLE IF NOT EXISTS `assess_indicator_l2` (
  `id`                   BIGINT         NOT NULL AUTO_INCREMENT COMMENT '主键',
  `l1_id`                BIGINT         NOT NULL COMMENT '一级指标ID',
  `subject_id`           BIGINT         NOT NULL COMMENT '考核对象(主体)ID',
  `indicator_code`       VARCHAR(64)    NOT NULL COMMENT '指标代码',
  `version_no`           VARCHAR(32)    NOT NULL DEFAULT '1' COMMENT '指标版本',
  `indicator_name`       VARCHAR(256)   NOT NULL COMMENT '二级指标名称',
  `score`                DECIMAL(12,4)  NOT NULL DEFAULT 0 COMMENT '指标分值',
  `sort_order`           INT            NOT NULL DEFAULT 0 COMMENT '排序',
  `report_template`      VARCHAR(64)    NOT NULL COMMENT '填报模板',
  `status`               TINYINT        NOT NULL DEFAULT 1 COMMENT '状态: 0停用 1启用',
  `assess_criteria`      TEXT           DEFAULT NULL COMMENT '考核指标',
  `scoring_standard`     TEXT           DEFAULT NULL COMMENT '评分标准',
  `advanced_target_ref`  TEXT           DEFAULT NULL COMMENT '先进地区目标值参考',
  `province_target_ref`  TEXT           DEFAULT NULL COMMENT '省市目标值参考',
  `remark`               VARCHAR(512)   DEFAULT NULL COMMENT '备注',
  `created_at`           DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`           DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`              TINYINT        NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_l2_code_subject_ver` (`subject_id`, `indicator_code`, `version_no`),
  KEY `idx_l1_id` (`l1_id`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='二级指标';

CREATE TABLE IF NOT EXISTS `assess_indicator_l2_rule` (
  `id`           BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
  `l2_id`        BIGINT        NOT NULL COMMENT '二级指标ID',
  `rule_name`    VARCHAR(128)  NOT NULL COMMENT '规则名称',
  `min_value`    DECIMAL(18,4) DEFAULT NULL COMMENT '区间下限(含)',
  `max_value`    DECIMAL(18,4) DEFAULT NULL COMMENT '区间上限(含)',
  `score`        DECIMAL(12,4) NOT NULL COMMENT '对应得分',
  `sort_order`   INT           NOT NULL DEFAULT 0 COMMENT '排序',
  `status`       TINYINT       NOT NULL DEFAULT 1 COMMENT '状态',
  `created_at`   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted`      TINYINT       NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_l2_id` (`l2_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='二级指标评分规则';

INSERT IGNORE INTO `assess_subject` (`id`, `subject_code`, `subject_name`, `subject_type`, `parent_id`, `level_type`, `sort_order`, `status`) VALUES
(22, 'DEPT_SPJ', '审批局', 'DEPT', 0, 'DEPT', 4, 1);

INSERT IGNORE INTO `assess_indicator_l2` (`id`, `l1_id`, `subject_id`, `indicator_code`, `version_no`, `indicator_name`, `score`, `sort_order`, `report_template`, `status`, `assess_criteria`, `scoring_standard`, `advanced_target_ref`, `province_target_ref`, `remark`) VALUES
(1, 1, 22, '1.1', '1', '数据需求数', 10.0000, 10100, 'PERCENT_SCORE', 1, '根据数据需求数打分', '根据数据需求数打分', '50', '50', NULL),
(2, 1, 22, '1.2', '1', '材料提交数', 10.0000, 10200, 'PERCENT_SCORE', 1, '根据材料提交数打分', '根据材料提交数打分', NULL, NULL, NULL),
(3, 2, 22, '2.1', '1', '办理建筑类许可流程', 5.0000, 20100, 'PERCENT_SCORE', 1, '工程建设分为四个阶段，各阶段时限达标情况综合评分', '工程建设分为四个阶段，各阶段时限达标情况综合评分', NULL, NULL, NULL);

INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(21, 10, 'system:indicator-l2', '二级指标', 'MENU', '/indicators/l2', 6, 1);
