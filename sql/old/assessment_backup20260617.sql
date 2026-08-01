/*
Navicat MySQL Data Transfer

Source Server         : localhost
Source Server Version : 80042
Source Host           : localhost:3306
Source Database       : assessment_db

Target Server Type    : MYSQL
Target Server Version : 80042
File Encoding         : 65001

Date: 2026-06-17 15:35:21
*/

SET FOREIGN_KEY_CHECKS=0;

-- ----------------------------
-- Table structure for assess_announcement
-- ----------------------------
DROP TABLE IF EXISTS `assess_announcement`;
CREATE TABLE `assess_announcement` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `announce_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '公告编码',
  `title` varchar(256) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标题',
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '内容',
  `period_id` bigint DEFAULT NULL COMMENT '关联考核周期',
  `scope_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ALL' COMMENT '范围: ALL/ROLE/SUBJECT/DEPT',
  `scope_ids` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '范围ID列表',
  `publish_status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DRAFT' COMMENT '状态: DRAFT/PUBLISHED/OFFLINE',
  `published_at` datetime DEFAULT NULL COMMENT '发布时间',
  `offline_at` datetime DEFAULT NULL COMMENT '下架时间',
  `created_by` bigint DEFAULT NULL COMMENT '创建人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_announce_code` (`announce_code`),
  KEY `idx_publish_status` (`publish_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='公告';

-- ----------------------------
-- Records of assess_announcement
-- ----------------------------

-- ----------------------------
-- Table structure for assess_audit
-- ----------------------------
DROP TABLE IF EXISTS `assess_audit`;
CREATE TABLE `assess_audit` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `fill_id` bigint NOT NULL COMMENT '填报ID',
  `audit_status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '审核结果: APPROVED/REJECTED',
  `audit_opinion` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '审核意见',
  `reject_reason` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '退回原因',
  `auditor_id` bigint NOT NULL COMMENT '审核人',
  `auditor_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '审核人姓名',
  `auditor_phone` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '审核人联系方式',
  `audited_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
  PRIMARY KEY (`id`),
  KEY `idx_fill_id` (`fill_id`),
  KEY `idx_auditor_id` (`auditor_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核审核记录';

-- ----------------------------
-- Records of assess_audit
-- ----------------------------
INSERT INTO `assess_audit` VALUES ('1', '1', 'APPROVED', '数据完整，同意通过', null, '4', null, null, '2026-05-28 10:04:37');
INSERT INTO `assess_audit` VALUES ('2', '20', 'APPROVED', '1', null, '1', null, null, '2026-06-15 17:17:47');
INSERT INTO `assess_audit` VALUES ('3', '23', 'REJECTED', '111', '111', '1', null, null, '2026-06-16 15:12:37');
INSERT INTO `assess_audit` VALUES ('4', '23', 'REJECTED', '333', '333', '1', null, null, '2026-06-16 15:17:21');
INSERT INTO `assess_audit` VALUES ('5', '33', 'REJECTED', '驳回111', '驳回111', '1', '张三', '13744441111', '2026-06-16 17:15:45');
INSERT INTO `assess_audit` VALUES ('6', '33', 'APPROVED', '同意111', null, '1', '张四', '13422221111', '2026-06-16 17:19:48');
INSERT INTO `assess_audit` VALUES ('7', '38', 'REJECTED', '意见1111', '意见1111', '1', '张三', '13422229999', '2026-06-17 11:17:02');
INSERT INTO `assess_audit` VALUES ('8', '38', 'APPROVED', '通过', null, '1', '张三', '13422221111', '2026-06-17 11:24:08');
INSERT INTO `assess_audit` VALUES ('9', '39', 'APPROVED', '审核意见1111', null, '1', '张山', '13422221111', '2026-06-17 11:29:53');

-- ----------------------------
-- Table structure for assess_content
-- ----------------------------
DROP TABLE IF EXISTS `assess_content`;
CREATE TABLE `assess_content` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `content_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '考核内容编码',
  `content_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '考核内容名称',
  `description` text COLLATE utf8mb4_unicode_ci COMMENT '说明',
  `eval_types` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '适用评价类型',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_content_code` (`content_code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核内容';

-- ----------------------------
-- Records of assess_content
-- ----------------------------
INSERT INTO `assess_content` VALUES ('1', 'CONTENT_SHARE', '数据共享交换考核', '对数据需求、处理及共享率进行考核', 'REGION,DEPT_SINGLE,DEPT_COMPOSITE', '1', '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_content` VALUES ('2', 'CONTENT_QUALITY', '数据质量考核', '对及时性、准确性进行考核', 'REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST', '1', '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_content` VALUES ('3', 'CONTENT_POST_WORK', '岗位履职考核', '对网格巡查员等岗位履职评价', 'POST', '1', '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');

-- ----------------------------
-- Table structure for assess_content_indicator
-- ----------------------------
DROP TABLE IF EXISTS `assess_content_indicator`;
CREATE TABLE `assess_content_indicator` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `content_id` bigint NOT NULL COMMENT '考核内容ID',
  `indicator_id` bigint NOT NULL COMMENT '指标ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_content_indicator` (`content_id`,`indicator_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核内容与指标关联';

-- ----------------------------
-- Records of assess_content_indicator
-- ----------------------------
INSERT INTO `assess_content_indicator` VALUES ('1', '1', '1');
INSERT INTO `assess_content_indicator` VALUES ('2', '1', '2');
INSERT INTO `assess_content_indicator` VALUES ('3', '1', '3');
INSERT INTO `assess_content_indicator` VALUES ('4', '2', '4');
INSERT INTO `assess_content_indicator` VALUES ('5', '2', '5');
INSERT INTO `assess_content_indicator` VALUES ('6', '3', '1');
INSERT INTO `assess_content_indicator` VALUES ('7', '3', '2');
INSERT INTO `assess_content_indicator` VALUES ('8', '3', '3');

-- ----------------------------
-- Table structure for assess_custom_stat
-- ----------------------------
DROP TABLE IF EXISTS `assess_custom_stat`;
CREATE TABLE `assess_custom_stat` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `stat_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '定制统计编码',
  `stat_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '统计名称',
  `user_id` bigint NOT NULL COMMENT '定制用户ID',
  `query_config` json NOT NULL COMMENT '查询条件配置(周期、类型、主体等)',
  `notify_flag` tinyint NOT NULL DEFAULT '0' COMMENT '是否通知: 0否 1是',
  `last_run_at` datetime DEFAULT NULL COMMENT '上次执行时间',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_stat_code` (`stat_code`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='定制绩效统计';

-- ----------------------------
-- Records of assess_custom_stat
-- ----------------------------

-- ----------------------------
-- Table structure for assess_evaluation_model
-- ----------------------------
DROP TABLE IF EXISTS `assess_evaluation_model`;
CREATE TABLE `assess_evaluation_model` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `model_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '模型编码',
  `model_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '模型名称',
  `eval_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '评价类型: REGION/DEPT_SINGLE/DEPT_COMPOSITE/POST',
  `model_config` json DEFAULT NULL COMMENT '模型配置(指标权重、聚合方式等)',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_model_code` (`model_code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评价模型';

-- ----------------------------
-- Records of assess_evaluation_model
-- ----------------------------
INSERT INTO `assess_evaluation_model` VALUES ('1', 'MODEL_REGION', '区域评价模型', 'REGION', '{\"aggregate\": \"WEIGHTED_SUM\", \"indicators\": [1, 2, 3, 4, 5]}', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07');
INSERT INTO `assess_evaluation_model` VALUES ('2', 'MODEL_DEPT_SINGLE', '部门单一指标模型', 'DEPT_SINGLE', '{\"aggregate\": \"SINGLE\", \"indicators\": [1, 2, 3]}', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07');
INSERT INTO `assess_evaluation_model` VALUES ('3', 'MODEL_DEPT_COMPOSITE', '部门综合评价模型', 'DEPT_COMPOSITE', '{\"aggregate\": \"WEIGHTED_SUM\", \"indicators\": [1, 2, 3, 4, 5]}', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07');
INSERT INTO `assess_evaluation_model` VALUES ('4', 'MODEL_POST', '岗位评价模型', 'POST', '{\"aggregate\": \"WEIGHTED_SUM\", \"indicators\": [1, 2, 3, 4, 5]}', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07');

-- ----------------------------
-- Table structure for assess_fill
-- ----------------------------
DROP TABLE IF EXISTS `assess_fill`;
CREATE TABLE `assess_fill` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `fill_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '填报单号',
  `task_id` bigint NOT NULL COMMENT '考核任务ID',
  `period_id` bigint NOT NULL COMMENT '考核周期ID',
  `eval_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '评价类型',
  `subject_id` bigint NOT NULL COMMENT '考核主体ID',
  `fill_status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DRAFT' COMMENT '填报状态: DRAFT/SUBMITTED/APPROVED/REJECTED',
  `total_score` decimal(8,2) DEFAULT NULL COMMENT '综合得分',
  `rank_no` int DEFAULT NULL COMMENT '排名',
  `submitter_id` bigint DEFAULT NULL COMMENT '提交人',
  `submitted_at` datetime DEFAULT NULL COMMENT '提交时间',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '填报说明',
  `filler_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '填报人',
  `filler_phone` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '填报人联系方式',
  `created_by` bigint DEFAULT NULL COMMENT '创建人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fill_code` (`fill_code`),
  UNIQUE KEY `uk_task_fill` (`task_id`),
  KEY `idx_period_subject` (`period_id`,`subject_id`),
  KEY `idx_fill_status` (`fill_status`)
) ENGINE=InnoDB AUTO_INCREMENT=47 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核填报主表';

-- ----------------------------
-- Records of assess_fill
-- ----------------------------
INSERT INTO `assess_fill` VALUES ('19', 'FILL20260615165203_T23', '23', '215', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '4', '2026-06-15 16:52:04', '2026-06-15 16:52:04', '0');
INSERT INTO `assess_fill` VALUES ('20', 'FILL20260615165203_T24', '24', '215', 'DEPT_COMPOSITE', '13', 'APPROVED', '0.00', null, '6', '2026-06-15 17:02:26', '111', null, null, '6', '2026-06-15 16:52:04', '2026-06-15 16:52:04', '0');
INSERT INTO `assess_fill` VALUES ('21', 'FILL20260615165203_T25', '25', '215', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '7', '2026-06-15 16:52:04', '2026-06-15 16:52:04', '0');
INSERT INTO `assess_fill` VALUES ('22', 'FILL20260615165203_T26', '26', '215', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '8', '2026-06-15 16:52:04', '2026-06-15 16:52:04', '0');
INSERT INTO `assess_fill` VALUES ('23', 'FILL20260616094500_T9', '9', '212', 'DEPT_COMPOSITE', '10', 'SUBMITTED', '45.00', null, '6', '2026-06-16 15:17:48', '444', null, null, '6', '2026-06-16 09:45:01', '2026-06-16 09:45:01', '0');
INSERT INTO `assess_fill` VALUES ('24', 'FILL20260616142818_T27', '27', '216', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '4', '2026-06-16 14:28:19', '2026-06-16 14:28:19', '0');
INSERT INTO `assess_fill` VALUES ('25', 'FILL20260616142818_T28', '28', '216', 'DEPT_COMPOSITE', '13', 'DRAFT', '50.00', null, null, null, '111', null, null, '6', '2026-06-16 14:28:19', '2026-06-16 14:28:19', '0');
INSERT INTO `assess_fill` VALUES ('26', 'FILL20260616142818_T29', '29', '216', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '7', '2026-06-16 14:28:19', '2026-06-16 14:28:19', '0');
INSERT INTO `assess_fill` VALUES ('27', 'FILL20260616142818_T30', '30', '216', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '8', '2026-06-16 14:28:19', '2026-06-16 14:28:19', '0');
INSERT INTO `assess_fill` VALUES ('28', 'FILL20260616154351_T31', '31', '217', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '4', '2026-06-16 15:43:51', '2026-06-16 15:43:51', '0');
INSERT INTO `assess_fill` VALUES ('29', 'FILL20260616154351_T32', '32', '217', 'DEPT_COMPOSITE', '13', 'DRAFT', '55.00', null, null, null, '12345', null, null, '6', '2026-06-16 15:43:51', '2026-06-16 15:43:51', '0');
INSERT INTO `assess_fill` VALUES ('30', 'FILL20260616154351_T33', '33', '217', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '7', '2026-06-16 15:43:51', '2026-06-16 15:43:51', '0');
INSERT INTO `assess_fill` VALUES ('31', 'FILL20260616154351_T34', '34', '217', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '8', '2026-06-16 15:43:51', '2026-06-16 15:43:51', '0');
INSERT INTO `assess_fill` VALUES ('32', 'FILL20260616155317_T35', '35', '218', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '4', '2026-06-16 15:53:17', '2026-06-16 15:53:17', '0');
INSERT INTO `assess_fill` VALUES ('33', 'FILL20260616155317_T36', '36', '218', 'DEPT_COMPOSITE', '13', 'APPROVED', '81.00', null, '6', '2026-06-16 17:19:01', '填报说明222', null, null, '6', '2026-06-16 15:53:17', '2026-06-16 15:53:17', '0');
INSERT INTO `assess_fill` VALUES ('34', 'FILL20260616155317_T37', '37', '218', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '7', '2026-06-16 15:53:17', '2026-06-16 15:53:17', '0');
INSERT INTO `assess_fill` VALUES ('35', 'FILL20260616155317_T38', '38', '218', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '8', '2026-06-16 15:53:17', '2026-06-16 15:53:17', '0');
INSERT INTO `assess_fill` VALUES ('37', 'FILL20260617102107_T40', '40', '219', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '4', '2026-06-17 10:21:08', '2026-06-17 10:21:08', '0');
INSERT INTO `assess_fill` VALUES ('38', 'FILL20260617102107_T41', '41', '219', 'REGION', '13', 'APPROVED', '90.00', null, '6', '2026-06-17 11:18:01', '填报说明111', '李斯', '13722221111', '6', '2026-06-17 10:21:08', '2026-06-17 10:21:08', '0');
INSERT INTO `assess_fill` VALUES ('39', 'FILL20260617102108_T42', '42', '219', 'REGION', '9', 'APPROVED', '43.00', null, '7', '2026-06-17 11:27:46', '填报说明\n11111\n11111', '医保局', '13422221111', '7', '2026-06-17 10:21:08', '2026-06-17 10:21:08', '0');
INSERT INTO `assess_fill` VALUES ('40', 'FILL20260617102108_T43', '43', '219', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '8', '2026-06-17 10:21:08', '2026-06-17 10:21:08', '0');
INSERT INTO `assess_fill` VALUES ('43', 'FILL20260617144456_T46', '46', '220', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '4', '2026-06-17 14:44:57', '2026-06-17 14:44:57', '0');
INSERT INTO `assess_fill` VALUES ('44', 'FILL20260617144456_T47', '47', '220', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '6', '2026-06-17 14:44:57', '2026-06-17 14:44:57', '0');
INSERT INTO `assess_fill` VALUES ('45', 'FILL20260617144456_T48', '48', '220', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '7', '2026-06-17 14:44:57', '2026-06-17 14:44:57', '0');
INSERT INTO `assess_fill` VALUES ('46', 'FILL20260617144456_T49', '49', '220', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '8', '2026-06-17 14:44:57', '2026-06-17 14:44:57', '0');

-- ----------------------------
-- Table structure for assess_fill_attachment
-- ----------------------------
DROP TABLE IF EXISTS `assess_fill_attachment`;
CREATE TABLE `assess_fill_attachment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `fill_id` bigint NOT NULL COMMENT '填报ID',
  `fill_detail_id` bigint DEFAULT NULL COMMENT '填报明细ID',
  `file_name` varchar(256) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '文件名',
  `file_path` varchar(512) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '存储路径',
  `file_size` bigint DEFAULT NULL COMMENT '文件大小(字节)',
  `file_type` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '文件类型',
  `uploaded_by` bigint DEFAULT NULL COMMENT '上传人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_fill_id` (`fill_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='填报附件';

-- ----------------------------
-- Records of assess_fill_attachment
-- ----------------------------
INSERT INTO `assess_fill_attachment` VALUES ('2', '23', '44', '供需流程图.jpg', 'fill/23/44/a9b3e2ee4c664450a00622d4445043f1.jpg', '165880', 'image/jpeg', '6', '2026-06-16 09:46:04');
INSERT INTO `assess_fill_attachment` VALUES ('4', '25', '48', '供需流程图.jpg', 'fill/25/48/c3b4f3198bab431ebfbcba440820e181.jpg', '165880', 'image/jpeg', '6', '2026-06-16 14:28:42');
INSERT INTO `assess_fill_attachment` VALUES ('6', '29', '56', '二维码01.png', 'fill/29/56/944d1d199a354086ba40a50d124f475f.png', '16554', 'image/png', '6', '2026-06-16 15:44:37');
INSERT INTO `assess_fill_attachment` VALUES ('7', '29', '56', '全国青少年安全与应急科普绘画大赛.pdf', 'fill/29/56/9d02f7d19cce4f328f8ee8720c11b192.pdf', '623495', 'application/pdf', '6', '2026-06-16 15:44:40');
INSERT INTO `assess_fill_attachment` VALUES ('8', '33', '64', '全国青少年安全与应急科普绘画大赛.pdf', 'fill/33/64/2d9b6e4f71a2457eb47feea73c5ab816.pdf', '623495', 'application/pdf', '6', '2026-06-16 16:53:14');
INSERT INTO `assess_fill_attachment` VALUES ('9', '38', '72', '全国青少年安全与应急科普绘画大赛.pdf', 'fill/38/72/6551fa4a197f4cac95a279de298e9d87.pdf', '623495', 'application/pdf', '6', '2026-06-17 10:22:29');
INSERT INTO `assess_fill_attachment` VALUES ('10', '39', '74', '5.jpg', 'fill/39/74/5ec70d5817d2428b972f010e166b0168.jpg', '122727', 'image/jpeg', '7', '2026-06-17 11:27:02');

-- ----------------------------
-- Table structure for assess_fill_detail
-- ----------------------------
DROP TABLE IF EXISTS `assess_fill_detail`;
CREATE TABLE `assess_fill_detail` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `fill_id` bigint NOT NULL COMMENT '填报主表ID',
  `indicator_id` bigint NOT NULL COMMENT '指标ID',
  `indicator_type` char(1) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'A/B类',
  `auto_value` decimal(18,4) DEFAULT NULL COMMENT '系统自动值(A类,不可篡改)',
  `fill_value` decimal(18,4) DEFAULT NULL COMMENT '填报/展示值',
  `score` decimal(8,2) DEFAULT NULL COMMENT '该项得分',
  `manual_remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '人工补充说明(B类)',
  `snapshot_id` bigint DEFAULT NULL COMMENT '关联平台快照ID',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fill_indicator` (`fill_id`,`indicator_id`),
  KEY `idx_indicator_id` (`indicator_id`)
) ENGINE=InnoDB AUTO_INCREMENT=86 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='填报指标明细';

-- ----------------------------
-- Records of assess_fill_detail
-- ----------------------------
INSERT INTO `assess_fill_detail` VALUES ('36', '19', '9', 'B', null, null, '0.00', null, null, '2026-06-15 16:52:03', '2026-06-15 16:52:03');
INSERT INTO `assess_fill_detail` VALUES ('37', '19', '10', 'A', '0.0000', '0.0000', '0.00', null, null, '2026-06-15 16:52:03', '2026-06-15 16:52:03');
INSERT INTO `assess_fill_detail` VALUES ('38', '20', '9', 'B', null, '50.0000', '0.00', null, null, '2026-06-15 16:52:03', '2026-06-15 16:52:03');
INSERT INTO `assess_fill_detail` VALUES ('39', '20', '10', 'A', '0.0000', '0.0000', '0.00', null, null, '2026-06-15 16:52:03', '2026-06-15 16:52:03');
INSERT INTO `assess_fill_detail` VALUES ('40', '21', '9', 'B', null, null, '0.00', null, null, '2026-06-15 16:52:03', '2026-06-15 16:52:03');
INSERT INTO `assess_fill_detail` VALUES ('41', '21', '10', 'A', '0.0000', '0.0000', '0.00', null, null, '2026-06-15 16:52:03', '2026-06-15 16:52:03');
INSERT INTO `assess_fill_detail` VALUES ('42', '22', '9', 'B', null, null, '0.00', null, null, '2026-06-15 16:52:04', '2026-06-15 16:52:04');
INSERT INTO `assess_fill_detail` VALUES ('43', '22', '10', 'A', '0.0000', '0.0000', '0.00', null, null, '2026-06-15 16:52:04', '2026-06-15 16:52:04');
INSERT INTO `assess_fill_detail` VALUES ('44', '23', '9', 'B', null, '45.0000', '45.00', null, null, '2026-06-16 09:45:00', '2026-06-16 09:45:00');
INSERT INTO `assess_fill_detail` VALUES ('45', '23', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 09:45:00', '2026-06-16 09:45:00');
INSERT INTO `assess_fill_detail` VALUES ('46', '24', '9', 'B', null, null, null, null, null, '2026-06-16 14:28:18', '2026-06-16 14:28:18');
INSERT INTO `assess_fill_detail` VALUES ('47', '24', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 14:28:18', '2026-06-16 14:28:18');
INSERT INTO `assess_fill_detail` VALUES ('48', '25', '9', 'B', null, '50.0000', '50.00', null, null, '2026-06-16 14:28:18', '2026-06-16 14:28:18');
INSERT INTO `assess_fill_detail` VALUES ('49', '25', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 14:28:18', '2026-06-16 14:28:18');
INSERT INTO `assess_fill_detail` VALUES ('50', '26', '9', 'B', null, null, null, null, null, '2026-06-16 14:28:18', '2026-06-16 14:28:18');
INSERT INTO `assess_fill_detail` VALUES ('51', '26', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 14:28:18', '2026-06-16 14:28:18');
INSERT INTO `assess_fill_detail` VALUES ('52', '27', '9', 'B', null, null, null, null, null, '2026-06-16 14:28:18', '2026-06-16 14:28:18');
INSERT INTO `assess_fill_detail` VALUES ('53', '27', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 14:28:18', '2026-06-16 14:28:18');
INSERT INTO `assess_fill_detail` VALUES ('54', '28', '9', 'B', null, null, null, null, null, '2026-06-16 15:43:51', '2026-06-16 15:43:51');
INSERT INTO `assess_fill_detail` VALUES ('55', '28', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 15:43:51', '2026-06-16 15:43:51');
INSERT INTO `assess_fill_detail` VALUES ('56', '29', '9', 'B', null, '45.0000', '45.00', null, null, '2026-06-16 15:43:51', '2026-06-16 15:43:51');
INSERT INTO `assess_fill_detail` VALUES ('57', '29', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 15:43:51', '2026-06-16 15:43:51');
INSERT INTO `assess_fill_detail` VALUES ('58', '30', '9', 'B', null, null, null, null, null, '2026-06-16 15:43:51', '2026-06-16 15:43:51');
INSERT INTO `assess_fill_detail` VALUES ('59', '30', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 15:43:51', '2026-06-16 15:43:51');
INSERT INTO `assess_fill_detail` VALUES ('60', '31', '9', 'B', null, null, null, null, null, '2026-06-16 15:43:51', '2026-06-16 15:43:51');
INSERT INTO `assess_fill_detail` VALUES ('61', '31', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 15:43:51', '2026-06-16 15:43:51');
INSERT INTO `assess_fill_detail` VALUES ('62', '32', '9', 'B', null, null, null, null, null, '2026-06-16 15:53:17', '2026-06-16 15:53:17');
INSERT INTO `assess_fill_detail` VALUES ('63', '32', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 15:53:17', '2026-06-16 15:53:17');
INSERT INTO `assess_fill_detail` VALUES ('64', '33', '9', 'B', null, '56.0000', '56.00', null, null, '2026-06-16 15:53:17', '2026-06-16 15:53:17');
INSERT INTO `assess_fill_detail` VALUES ('65', '33', '10', 'A', '0.0000', null, '25.00', null, null, '2026-06-16 15:53:17', '2026-06-16 15:53:17');
INSERT INTO `assess_fill_detail` VALUES ('66', '34', '9', 'B', null, null, null, null, null, '2026-06-16 15:53:17', '2026-06-16 15:53:17');
INSERT INTO `assess_fill_detail` VALUES ('67', '34', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 15:53:17', '2026-06-16 15:53:17');
INSERT INTO `assess_fill_detail` VALUES ('68', '35', '9', 'B', null, null, null, null, null, '2026-06-16 15:53:17', '2026-06-16 15:53:17');
INSERT INTO `assess_fill_detail` VALUES ('69', '35', '10', 'A', '0.0000', null, null, null, null, '2026-06-16 15:53:17', '2026-06-16 15:53:17');
INSERT INTO `assess_fill_detail` VALUES ('70', '37', '9', 'B', null, null, null, null, null, '2026-06-17 10:21:07', '2026-06-17 10:21:07');
INSERT INTO `assess_fill_detail` VALUES ('71', '37', '10', 'A', '0.0000', null, null, null, null, '2026-06-17 10:21:07', '2026-06-17 10:21:07');
INSERT INTO `assess_fill_detail` VALUES ('72', '38', '9', 'B', null, '70.0000', '70.00', null, null, '2026-06-17 10:21:07', '2026-06-17 10:21:07');
INSERT INTO `assess_fill_detail` VALUES ('73', '38', '10', 'A', '0.0000', null, '20.00', null, null, '2026-06-17 10:21:07', '2026-06-17 10:21:07');
INSERT INTO `assess_fill_detail` VALUES ('74', '39', '9', 'B', null, '43.0000', '43.00', null, null, '2026-06-17 10:21:08', '2026-06-17 10:21:08');
INSERT INTO `assess_fill_detail` VALUES ('75', '39', '10', 'A', '0.0000', null, '30.00', null, null, '2026-06-17 10:21:08', '2026-06-17 10:21:08');
INSERT INTO `assess_fill_detail` VALUES ('76', '40', '9', 'B', null, null, null, null, null, '2026-06-17 10:21:08', '2026-06-17 10:21:08');
INSERT INTO `assess_fill_detail` VALUES ('77', '40', '10', 'A', '0.0000', null, null, null, null, '2026-06-17 10:21:08', '2026-06-17 10:21:08');
INSERT INTO `assess_fill_detail` VALUES ('78', '43', '49', 'B', null, null, null, null, null, '2026-06-17 14:44:56', '2026-06-17 14:44:56');
INSERT INTO `assess_fill_detail` VALUES ('79', '43', '50', 'B', null, null, null, null, null, '2026-06-17 14:44:56', '2026-06-17 14:44:56');
INSERT INTO `assess_fill_detail` VALUES ('80', '44', '49', 'B', null, null, null, null, null, '2026-06-17 14:44:56', '2026-06-17 14:44:56');
INSERT INTO `assess_fill_detail` VALUES ('81', '44', '50', 'B', null, null, null, null, null, '2026-06-17 14:44:56', '2026-06-17 14:44:56');
INSERT INTO `assess_fill_detail` VALUES ('82', '45', '49', 'B', null, null, null, null, null, '2026-06-17 14:44:56', '2026-06-17 14:44:56');
INSERT INTO `assess_fill_detail` VALUES ('83', '45', '50', 'B', null, null, null, null, null, '2026-06-17 14:44:56', '2026-06-17 14:44:56');
INSERT INTO `assess_fill_detail` VALUES ('84', '46', '49', 'B', null, null, null, null, null, '2026-06-17 14:44:56', '2026-06-17 14:44:56');
INSERT INTO `assess_fill_detail` VALUES ('85', '46', '50', 'B', null, null, null, null, null, '2026-06-17 14:44:56', '2026-06-17 14:44:56');

-- ----------------------------
-- Table structure for assess_indicator
-- ----------------------------
DROP TABLE IF EXISTS `assess_indicator`;
CREATE TABLE `assess_indicator` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '指标编码',
  `indicator_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '指标名称',
  `indicator_type` char(1) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '指标来源: A自动 B人工',
  `category` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '分类: TIMELINESS/ACCURACY/SHARE等',
  `unit` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '单位',
  `weight` decimal(5,2) NOT NULL DEFAULT '0.00' COMMENT '权重(0-100)',
  `formula_expr` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '计算公式表达式',
  `formula_desc` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '公式说明',
  `datasource_id` bigint DEFAULT NULL COMMENT '数据源ID(A类)',
  `db_catalog` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '库名/Catalog(A类)',
  `db_schema` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Schema(A类,可选)',
  `query_sql` text COLLATE utf8mb4_unicode_ci COMMENT '取数SQL(A类,仅SELECT)',
  `applicable_types` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '适用评价类型,逗号分隔: REGION,DEPT_SINGLE,DEPT_COMPOSITE,POST',
  `is_required` tinyint NOT NULL DEFAULT '0' COMMENT '是否必选指标: 0否 1是',
  `version_no` int NOT NULL DEFAULT '1' COMMENT '版本号',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_indicator_code` (`indicator_code`),
  KEY `idx_indicator_type` (`indicator_type`),
  KEY `idx_datasource_id` (`datasource_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核指标';

-- ----------------------------
-- Records of assess_indicator
-- ----------------------------

-- ----------------------------
-- Table structure for assess_indicator_l1
-- ----------------------------
DROP TABLE IF EXISTS `assess_indicator_l1`;
CREATE TABLE `assess_indicator_l1` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '一级指标代码',
  `indicator_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '一级指标名称',
  `terminology` text COLLATE utf8mb4_unicode_ci COMMENT '指标术语',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_l1_indicator_code` (`indicator_code`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='一级指标';

-- ----------------------------
-- Records of assess_indicator_l1
-- ----------------------------
INSERT INTO `assess_indicator_l1` VALUES ('1', '1', '开办企业', null, '100', '1', '', '2026-05-28 10:02:54', '2026-06-03 15:52:21', '0');
INSERT INTO `assess_indicator_l1` VALUES ('2', '2', '办理建筑类许可', null, '200', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_indicator_l1` VALUES ('3', '3', '获得电力', null, '300', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_indicator_l1` VALUES ('4', '4', '获得用水', null, '400', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_indicator_l1` VALUES ('5', '5', '获得用气', null, '500', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_indicator_l1` VALUES ('6', '6', '登记财产', null, '600', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_indicator_l1` VALUES ('7', '7', '缴纳税费', null, '700', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_indicator_l1` VALUES ('8', '8', '办理破产', null, '800', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_indicator_l1` VALUES ('9', '9', '获得信贷', null, '900', '1', null, '2026-05-28 10:02:54', '2026-06-03 15:51:35', '1');
INSERT INTO `assess_indicator_l1` VALUES ('16', '10', '数据资产评估', null, '12', '1', '', '2026-06-04 10:41:19', '2026-06-04 10:41:19', '0');
INSERT INTO `assess_indicator_l1` VALUES ('17', '11', '数据共享交换', null, '0', '1', '', '2026-06-04 10:41:59', '2026-06-04 10:41:59', '0');
INSERT INTO `assess_indicator_l1` VALUES ('18', '12', '考核指标001', null, '7', '1', '', '2026-06-15 11:08:48', '2026-06-15 11:09:10', '1');
INSERT INTO `assess_indicator_l1` VALUES ('19', '13', '测试一级', null, '0', '1', '', '2026-06-15 11:10:36', '2026-06-15 11:10:36', '0');

-- ----------------------------
-- Table structure for assess_indicator_l2
-- ----------------------------
DROP TABLE IF EXISTS `assess_indicator_l2`;
CREATE TABLE `assess_indicator_l2` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `l1_id` bigint NOT NULL COMMENT '一级指标ID',
  `subject_id` bigint NOT NULL COMMENT '考核对象(主体)ID',
  `indicator_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '指标代码',
  `version_no` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '1' COMMENT '指标版本',
  `indicator_name` varchar(256) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '二级指标名称',
  `score` decimal(12,4) NOT NULL DEFAULT '0.0000' COMMENT '指标分值',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `report_template` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '填报模板',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `assess_criteria` text COLLATE utf8mb4_unicode_ci COMMENT '考核指标',
  `scoring_standard` text COLLATE utf8mb4_unicode_ci COMMENT '评分标准',
  `advanced_target_ref` text COLLATE utf8mb4_unicode_ci COMMENT '先进地区目标值参考',
  `province_target_ref` text COLLATE utf8mb4_unicode_ci COMMENT '省市目标值参考',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_l2_code_subject_ver` (`subject_id`,`indicator_code`,`version_no`),
  KEY `idx_l1_id` (`l1_id`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='二级指标';

-- ----------------------------
-- Records of assess_indicator_l2
-- ----------------------------
INSERT INTO `assess_indicator_l2` VALUES ('1', '1', '22', '1.1', '1', '数据需求数', '10.0000', '10100', 'PERCENT_SCORE', '1', '', '', '', '', null, '2026-05-28 10:02:55', '2026-06-17 14:50:26', '0');
INSERT INTO `assess_indicator_l2` VALUES ('2', '1', '22', '1.2', '1', '材料提交数', '10.0000', '10200', 'PERCENT_SCORE', '1', '', '', null, null, null, '2026-05-28 10:02:55', '2026-06-17 14:50:12', '0');
INSERT INTO `assess_indicator_l2` VALUES ('3', '2', '22', '2.1', '1', '办理建筑类许可流程', '5.0000', '20100', 'PERCENT_SCORE', '1', '', '', null, null, null, '2026-05-28 10:02:55', '2026-06-17 14:50:19', '0');
INSERT INTO `assess_indicator_l2` VALUES ('4', '1', '0', '1.3', '1', '数据共享率', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-03 16:34:04', '2026-06-03 16:34:04', '0');
INSERT INTO `assess_indicator_l2` VALUES ('5', '1', '0', '1.4', '1', '数据交换数量', '0.0000', '7', 'MANUAL', '1', null, null, null, null, '', '2026-06-03 16:34:21', '2026-06-03 16:35:18', '1');
INSERT INTO `assess_indicator_l2` VALUES ('6', '2', '0', '2.2', '1', '办证通过率', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-03 16:34:50', '2026-06-03 16:34:50', '0');
INSERT INTO `assess_indicator_l2` VALUES ('7', '16', '0', '10.1', '1', '测试指标_人工', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-04 10:42:33', '2026-06-04 10:43:01', '0');
INSERT INTO `assess_indicator_l2` VALUES ('8', '16', '0', '10.2', '1', '测试指标_系统', '0.0000', '0', 'DATA_COUNT', '1', null, null, null, null, '', '2026-06-04 10:42:51', '2026-06-04 10:42:51', '0');
INSERT INTO `assess_indicator_l2` VALUES ('9', '17', '0', '11.1', '1', '测试人工', '0.0000', '2', 'MANUAL', '1', null, null, null, null, '', '2026-06-15 11:09:51', '2026-06-15 11:09:51', '0');
INSERT INTO `assess_indicator_l2` VALUES ('10', '17', '0', '11.2', '1', '测试系统', '0.0000', '1', 'DATA_COUNT', '1', null, null, null, null, '', '2026-06-15 11:10:04', '2026-06-15 11:10:04', '0');

-- ----------------------------
-- Table structure for assess_indicator_l2_rule
-- ----------------------------
DROP TABLE IF EXISTS `assess_indicator_l2_rule`;
CREATE TABLE `assess_indicator_l2_rule` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `l2_id` bigint NOT NULL COMMENT '二级指标ID',
  `rule_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '规则名称',
  `min_value` decimal(18,4) DEFAULT NULL COMMENT '区间下限(含)',
  `max_value` decimal(18,4) DEFAULT NULL COMMENT '区间上限(含)',
  `score` decimal(12,4) NOT NULL COMMENT '对应得分',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_l2_id` (`l2_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='二级指标评分规则';

-- ----------------------------
-- Records of assess_indicator_l2_rule
-- ----------------------------

-- ----------------------------
-- Table structure for assess_notice
-- ----------------------------
DROP TABLE IF EXISTS `assess_notice`;
CREATE TABLE `assess_notice` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `notice_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '通知编码',
  `title` varchar(256) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标题',
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '内容',
  `notice_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '类型: TODO/RESULT/REMIND/CUSTOM',
  `biz_type` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '业务类型: FILL/AUDIT/RESULT等',
  `biz_id` bigint DEFAULT NULL COMMENT '关联业务ID',
  `target_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'USER' COMMENT '目标类型: USER/ROLE/ALL',
  `target_ids` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '目标ID列表(逗号分隔)',
  `send_status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DRAFT' COMMENT '状态: DRAFT/SENT',
  `sent_at` datetime DEFAULT NULL COMMENT '发送时间',
  `created_by` bigint DEFAULT NULL COMMENT '创建人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_notice_code` (`notice_code`),
  KEY `idx_notice_type` (`notice_type`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通知';

-- ----------------------------
-- Records of assess_notice
-- ----------------------------
INSERT INTO `assess_notice` VALUES ('7', 'NT20260601001', '2026年上半年考核填报提醒', '<div data-w-e-type=\"todo\" style=\"text-align: justify;\"><input type=\"checkbox\" disabled=\"\">请各责任单位于2026年7月15日前完成上半年数据共享</div><table style=\"width: auto;\"><tbody><tr><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th></tr><tr><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td></tr><tr><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td></tr><tr><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td></tr></tbody></table><div data-w-e-type=\"todo\" style=\"text-align: justify;\"><input type=\"checkbox\" disabled=\"\"><span style=\"background-color: rgb(54, 207, 201); font-size: 15px; font-family: 仿宋;\">交换考核填报，逾期将影响综合评分。</span></div><pre><code ></code></pre><p><img src=\"/api/files/editor/0197a47effdd423d813eba435beb9b0c.jpg\" alt=\"11.jpg\" data-href=\"/api/files/editor/0197a47effdd423d813eba435beb9b0c.jpg\" style=\"\"/></p>', 'TODO', 'FILL', null, 'USER', '7,6,4,3', 'SENT', '2026-06-01 09:00:00', '2', '2026-05-28 10:07:35', '2026-06-03 15:38:30', '0');
INSERT INTO `assess_notice` VALUES ('8', 'NT20260615002', '考核填报待审核通知', '街道一区域评价填报已提交，请审核人员及时处理。', 'TODO', 'AUDIT', '1', 'ROLE', '4', 'SENT', '2026-07-01 14:30:00', '2', '2026-05-28 10:07:35', '2026-05-28 10:07:35', '0');
INSERT INTO `assess_notice` VALUES ('9', 'NT20260702003', '2026年上半年考核结果发布', '2026年上半年数据共享交换考核结果已发布，请登录系统查看本部门排名与得分明细。', 'RESULT', 'RESULT', null, 'ALL', null, 'SENT', '2026-07-02 09:00:00', '2', '2026-05-28 10:07:35', '2026-05-28 10:07:35', '0');
INSERT INTO `assess_notice` VALUES ('10', 'NT20260710004', '数据交换及时性专项提醒', '近期部分部门数据更新滞后，请加强日常数据共享交换及时性管理。', 'REMIND', null, null, 'ROLE', '2,3', 'SENT', '2026-07-10 08:00:00', '2', '2026-05-28 10:07:35', '2026-05-28 10:07:35', '0');
INSERT INTO `assess_notice` VALUES ('11', 'NT20260720005', '下半年考核准备工作通知', '下半年考核周期即将启动，请提前核对考核主体与指标配置。（草稿，待发送）', 'CUSTOM', null, null, 'ALL', null, 'DRAFT', null, '2', '2026-05-28 10:07:35', '2026-05-28 10:07:35', '0');
INSERT INTO `assess_notice` VALUES ('12', 'NT20260720006', '网格巡查员岗位评价提醒', '请完成所属网格巡查员岗位评价相关数据核对。（草稿）', 'TODO', 'FILL', null, 'USER', '3', 'DRAFT', null, '2', '2026-05-28 10:07:35', '2026-05-28 10:07:35', '0');
INSERT INTO `assess_notice` VALUES ('13', 'NT20260615104807', '测试20260615', '<h1>测试一个特务高贵的身份和公司的符合公司电话噶沙司的测试一个特务高贵的<span style=\"font-family: 仿宋;\">身份和公司的符合公司电话噶沙司的测试一个特务高贵的身份和公司的符合公司电话噶沙司的测试一个特务高贵的身份和公司的符合公司电话噶沙司的测试一个特务高贵的身份和公司的符合公司电话噶沙司的。、、</span></h1><h1>测试一个特务高贵的身份和公司的符合公司电话噶沙司的测试一个特务高贵的身份和公司的符合公司电话噶沙司的、</h1><p><img src=\"/api/files/editor/e00207b3afcb4f099539a034a58ff3e0.jpg\" alt=\"6.jpg\" data-href=\"/api/files/editor/e00207b3afcb4f099539a034a58ff3e0.jpg\" style=\"width: 50%;\"/></p><table style=\"width: auto;\"><tbody><tr><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th><th colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></th></tr><tr><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\">w\'r\'we\'wrwef</td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\">二恶烷</td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td></tr><tr><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td><td colSpan=\"1\" rowSpan=\"1\" width=\"auto\"></td></tr></tbody></table><p><br></p>', 'TODO', null, null, 'ALL', '', 'SENT', '2026-06-15 10:48:19', null, '2026-06-15 10:48:08', '2026-06-15 10:49:05', '1');

-- ----------------------------
-- Table structure for assess_notice_user
-- ----------------------------
DROP TABLE IF EXISTS `assess_notice_user`;
CREATE TABLE `assess_notice_user` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `notice_id` bigint NOT NULL COMMENT '通知ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `read_flag` tinyint NOT NULL DEFAULT '0' COMMENT '已读: 0未读 1已读',
  `read_at` datetime DEFAULT NULL COMMENT '阅读时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_notice_user` (`notice_id`,`user_id`),
  KEY `idx_user_read` (`user_id`,`read_flag`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通知用户关联';

-- ----------------------------
-- Records of assess_notice_user
-- ----------------------------
INSERT INTO `assess_notice_user` VALUES ('7', '7', '3', '1', '2026-06-01 10:00:00');
INSERT INTO `assess_notice_user` VALUES ('8', '8', '4', '0', null);
INSERT INTO `assess_notice_user` VALUES ('9', '9', '1', '1', '2026-07-02 10:00:00');
INSERT INTO `assess_notice_user` VALUES ('10', '9', '2', '1', '2026-07-02 10:05:00');
INSERT INTO `assess_notice_user` VALUES ('11', '9', '3', '0', null);
INSERT INTO `assess_notice_user` VALUES ('12', '10', '2', '1', '2026-07-10 09:00:00');

-- ----------------------------
-- Table structure for assess_period
-- ----------------------------
DROP TABLE IF EXISTS `assess_period`;
CREATE TABLE `assess_period` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `period_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '周期编码',
  `period_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '周期名称',
  `period_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '周期类型: WEEK/MONTH/QUARTER/HALF_YEAR/YEAR/CUSTOM/REALTIME',
  `cron_expression` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Cron表达式(Quartz 6位)',
  `cycle_start_weekday` tinyint DEFAULT NULL COMMENT '鍛ㄨ瘎浠疯捣濮嬫槦鏈?1-7)',
  `cycle_start_day` tinyint DEFAULT NULL COMMENT '璧峰?鏃?1-31)',
  `cycle_start_month` tinyint DEFAULT NULL COMMENT '璧峰?鏈?1-12)',
  `assess_category` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '考核类型',
  `cycle_template_id` bigint DEFAULT NULL COMMENT '周期模板ID',
  `start_date` date NOT NULL COMMENT '开始日期',
  `end_date` date NOT NULL COMMENT '结束日期',
  `audit_start_date` date DEFAULT NULL COMMENT '审核开始时间',
  `is_template` tinyint NOT NULL DEFAULT '0' COMMENT '是否周期模板: 0实例 1模板',
  `status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DRAFT' COMMENT '状态: DRAFT/ACTIVE/CLOSED',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `content_mode` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT 'INDICATOR' COMMENT '内容模式',
  `total_score` decimal(8,2) DEFAULT '100.00' COMMENT '内容总分',
  `allow_attachment` tinyint NOT NULL DEFAULT '0' COMMENT '是否允许填报上传附件',
  `created_by` bigint DEFAULT NULL COMMENT '创建人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_code` (`period_code`),
  KEY `idx_period_type` (`period_type`),
  KEY `idx_date_range` (`start_date`,`end_date`)
) ENGINE=InnoDB AUTO_INCREMENT=224 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核周期';

-- ----------------------------
-- Records of assess_period
-- ----------------------------
INSERT INTO `assess_period` VALUES ('1', 'TMPL_WEEK', '周评价', 'WEEK', '0 0 0 ? * 1/1', '1', null, null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '0 0 0 ? * 1/1（凌晨12点）', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 09:58:52', '0');
INSERT INTO `assess_period` VALUES ('2', 'TMPL_MONTH', '月度评价', 'MONTH', '0 0 0 1 1/1 ?', null, '1', null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '0 0 0 1 1/1 ?（凌晨12点）', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 09:59:49', '0');
INSERT INTO `assess_period` VALUES ('3', 'TMPL_QUARTER', '季度评价', 'QUARTER', '* * * * * ?', null, '1', '1', null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '以自然季度为周期', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 09:51:19', '0');
INSERT INTO `assess_period` VALUES ('4', 'TMPL_HALF_YEAR', '半年评价', 'HALF_YEAR', '0 0 0 1 1,7 ?', null, '3', '1', null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '0 0 0 1 1,7 ?（凌晨12点）', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 10:01:45', '0');
INSERT INTO `assess_period` VALUES ('5', 'TMPL_YEAR', '年度评价', 'YEAR', '0 0 0 1 1 ?', null, '5', '1', null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '每年1月1日的凌晨12点执行', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 10:01:00', '0');
INSERT INTO `assess_period` VALUES ('6', 'TMPL_CUSTOM', '自定义', 'CUSTOM', '* * * * * ?', null, null, null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '自定义起止时间', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-17 11:10:08', '1');
INSERT INTO `assess_period` VALUES ('7', 'TMPL_REALTIME', '实时评价', 'REALTIME', null, null, null, null, null, null, '2026-01-01', '2026-12-31', null, '1', 'ACTIVE', '即时统计', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-15 14:43:06', '1');
INSERT INTO `assess_period` VALUES ('101', 'P2026_H1', '2026年上半年考核', 'HALF_YEAR', null, null, null, null, null, null, '2026-01-01', '2026-06-30', null, '0', 'ACTIVE', '2026年上半年数据共享交换考核', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:24:04', '2026-06-03 09:24:04', '0');
INSERT INTO `assess_period` VALUES ('201', '202601', '考核评价', 'HALF_YEAR', null, null, null, null, null, null, '2023-11-01', '2099-12-31', null, '0', 'ACTIVE', '统计周期内各主体提报的有效数据需求总量，按提报规范性、完整性评分。', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:24:09', '2026-06-03 09:24:09', '0');
INSERT INTO `assess_period` VALUES ('202', '202602', '处理数据需求评价', 'HALF_YEAR', null, null, null, null, null, null, '2023-11-01', '2099-12-31', null, '0', 'ACTIVE', '统计周期内数据需求处理完成情况。', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:24:09', '2026-06-03 09:24:09', '0');
INSERT INTO `assess_period` VALUES ('203', '202603', '数据共享评价', 'HALF_YEAR', null, null, null, null, null, null, '2023-11-01', '2099-12-31', null, '0', 'ACTIVE', '数据共享交换及时性、准确性综合评价。', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:24:09', '2026-06-03 09:24:09', '0');
INSERT INTO `assess_period` VALUES ('204', 'PC20260603161736', '天评价', 'DAY', '0 * 0 1/1 * ?', null, null, null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '每1天的0点0分0秒执行', 'INDICATOR', '100.00', '0', null, '2026-06-03 16:17:37', '2026-06-16 09:56:57', '0');
INSERT INTO `assess_period` VALUES ('205', 'TK20260603163344', '指标_数据共享', 'DAY', null, null, null, null, 'DEPT', '204', '2026-06-03', '2026-08-06', null, '0', 'ACTIVE', '指标_数据共享11111', 'INDICATOR', '150.00', '0', null, '2026-06-03 16:33:45', '2026-06-03 16:33:45', '0');
INSERT INTO `assess_period` VALUES ('206', 'TK20260603171408', '指标_数据共享', 'DAY', null, null, null, null, 'DEPT', '204', '2026-06-03', '2026-08-06', null, '0', 'ACTIVE', '指标_数据共享1111', 'INDICATOR', '150.00', '0', null, '2026-06-03 17:14:08', '2026-06-03 17:14:08', '0');
INSERT INTO `assess_period` VALUES ('207', 'TK20260604104838', '指标_考核评价20260604', 'DAY', null, null, null, null, 'DEPT', '204', '2026-06-03', '2026-08-06', null, '0', 'PAUSED', '指标_考核评价20260604', 'INDICATOR', '100.00', '0', null, '2026-06-04 10:48:38', '2026-06-04 10:48:38', '0');
INSERT INTO `assess_period` VALUES ('208', 'TK20260615113122', '指标_考核评价0615', 'WEEK', null, null, null, null, 'DEPT', '1', '2026-01-01', '2026-12-31', null, '0', 'PENDING', '', 'INDICATOR', '100.00', '0', null, '2026-06-15 11:31:23', '2026-06-15 11:31:23', '0');
INSERT INTO `assess_period` VALUES ('209', 'TK20260615113946', '测试指标_062502', 'WEEK', null, null, null, null, 'DEPT', '1', '2026-01-01', '2026-12-31', null, '0', 'ACTIVE', '111', 'INDICATOR', '100.00', '0', null, '2026-06-15 11:39:47', '2026-06-15 11:39:47', '0');
INSERT INTO `assess_period` VALUES ('210', 'TK20260615150232', '测试061503', 'WEEK', null, null, null, null, 'DEPT', '1', '2026-01-01', '2026-12-31', null, '0', 'PAUSED', '111', 'INDICATOR', '100.00', '0', null, '2026-06-15 15:02:33', '2026-06-15 15:32:44', '1');
INSERT INTO `assess_period` VALUES ('211', 'PC20260615154833', '小时评价', 'HOUR', '0 0 0/1 * * ?', null, null, null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '每天的每1小时0分执行', 'INDICATOR', '100.00', '0', null, '2026-06-15 15:48:33', '2026-06-16 15:51:49', '0');
INSERT INTO `assess_period` VALUES ('212', 'TK20260615155630', '指标_天考核061501', 'DAY', null, null, null, null, 'DEPT', '204', '2026-06-03', '2026-08-06', null, '0', 'ACTIVE', '1111', 'INDICATOR', '100.00', '0', null, '2026-06-15 15:56:30', '2026-06-15 15:56:30', '0');
INSERT INTO `assess_period` VALUES ('213', 'TK20260615163249', '指标_天考核061502', 'DAY', null, null, null, null, 'DEPT', '204', '2026-06-10', '2026-08-06', null, '0', 'PENDING', '111', 'INDICATOR', '100.00', '0', null, '2026-06-15 16:32:49', '2026-06-15 16:34:11', '0');
INSERT INTO `assess_period` VALUES ('214', 'TK20260615163841', '指标_天考核061503', 'DAY', null, null, null, null, 'DEPT', '204', '2026-06-10', '2026-08-06', null, '0', 'PENDING', '111', 'INDICATOR', '100.00', '0', null, '2026-06-15 16:38:41', '2026-06-15 16:50:22', '1');
INSERT INTO `assess_period` VALUES ('215', 'TK20260615165127', '指标_天考核061503', 'DAY', null, null, null, null, 'DEPT', '204', '2026-06-11', '2026-08-06', null, '0', 'ACTIVE', '111', 'INDICATOR', '100.00', '0', null, '2026-06-15 16:51:27', '2026-06-15 16:51:27', '0');
INSERT INTO `assess_period` VALUES ('216', 'TK20260616142733', '指标_天考核061601', 'CUSTOM', null, null, null, null, 'DEPT', '211', '2026-06-16', '2036-06-16', null, '0', 'ACTIVE', '111', 'INDICATOR', '100.00', '0', null, '2026-06-16 14:27:34', '2026-06-16 14:27:34', '0');
INSERT INTO `assess_period` VALUES ('217', 'TK20260616154322', '指标_小时考核061602', 'CUSTOM', null, null, null, null, 'DEPT', '211', '2026-06-16', '2036-06-16', null, '0', 'ACTIVE', '234234325', 'INDICATOR', '100.00', '0', null, '2026-06-16 15:43:23', '2026-06-16 15:43:23', '0');
INSERT INTO `assess_period` VALUES ('218', 'TK20260616155256', '指标_小时考核061603', 'HOUR', null, null, null, null, 'DEPT', '211', '2026-06-16', '2036-06-16', null, '0', 'ACTIVE', '111', 'INDICATOR', '100.00', '0', null, '2026-06-16 15:52:57', '2026-06-16 15:52:57', '0');
INSERT INTO `assess_period` VALUES ('219', 'TK20260617101702', '指标_小时考核061701', 'HOUR', null, null, null, null, 'REGION', '211', '2026-06-16', '2036-06-16', null, '0', 'ACTIVE', '按小时评价', 'INDICATOR', '100.00', '0', null, '2026-06-17 10:17:03', '2026-06-17 10:17:03', '0');
INSERT INTO `assess_period` VALUES ('220', 'TK20260617102028', '自定义_小时考核061701', 'HOUR', null, null, null, null, 'POST', '211', '2026-06-16', '2036-06-16', null, '0', 'ACTIVE', '小时评价001', 'CUSTOM', '100.00', '0', null, '2026-06-17 10:20:29', '2026-06-17 10:20:29', '0');
INSERT INTO `assess_period` VALUES ('221', 'TK20260617143525', 'zidingyi', 'DAY', null, null, null, null, 'DEPT', '204', '2026-06-16', '2036-06-16', null, '0', 'PENDING', '111', 'CUSTOM', '100.00', '0', null, '2026-06-17 14:35:26', '2026-06-17 14:35:33', '1');
INSERT INTO `assess_period` VALUES ('222', 'KH20260617', '指标_小时考核061702', 'HOUR', null, null, null, null, 'POST', '211', '2026-06-17', '2036-06-17', null, '0', 'PENDING', '考核说明111', 'INDICATOR', '100.00', '0', null, '2026-06-17 15:04:09', '2026-06-17 15:04:09', '0');
INSERT INTO `assess_period` VALUES ('223', 'PC20260617150630', '一次性评价', 'ONE_TIME', null, null, null, null, null, null, '2026-06-17', '2036-06-17', null, '1', 'ACTIVE', '每秒执行', 'INDICATOR', '100.00', '0', null, '2026-06-17 15:06:30', '2026-06-17 15:06:30', '0');

-- ----------------------------
-- Table structure for assess_period_attachment
-- ----------------------------
DROP TABLE IF EXISTS `assess_period_attachment`;
CREATE TABLE `assess_period_attachment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `period_id` bigint NOT NULL,
  `file_name` varchar(256) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_path` varchar(512) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_size` bigint DEFAULT NULL,
  `file_type` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uploaded_by` bigint DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_period_id` (`period_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务附件';

-- ----------------------------
-- Records of assess_period_attachment
-- ----------------------------

-- ----------------------------
-- Table structure for assess_period_item
-- ----------------------------
DROP TABLE IF EXISTS `assess_period_item`;
CREATE TABLE `assess_period_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `period_id` bigint NOT NULL COMMENT '考核任务ID',
  `item_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'INDICATOR/CUSTOM',
  `l1_id` bigint DEFAULT NULL,
  `l2_id` bigint DEFAULT NULL,
  `indicator_code` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `indicator_name` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_source_type` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT 'MANUAL' COMMENT 'MANUAL/SYSTEM',
  `datasource_id` bigint DEFAULT NULL COMMENT '数据源ID',
  `db_catalog` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '库名',
  `db_schema` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Schema',
  `db_table_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '数据表',
  `query_sql` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT '取数SQL',
  `assess_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT '考核内容',
  `evaluation_standard` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci COMMENT '评价标准',
  `custom_content` text COLLATE utf8mb4_unicode_ci,
  `scoring_standard` text COLLATE utf8mb4_unicode_ci,
  `score_weight` decimal(8,2) NOT NULL DEFAULT '0.00',
  `score_ratio` decimal(8,2) DEFAULT NULL COMMENT '占比%',
  `allow_attachment` tinyint NOT NULL DEFAULT '0' COMMENT '是否支持上传附件',
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_period_id` (`period_id`)
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务内容明细';

-- ----------------------------
-- Records of assess_period_item
-- ----------------------------
INSERT INTO `assess_period_item` VALUES ('1', '205', 'INDICATOR', '1', '1', '1.1', '数据需求数', 'MANUAL', null, null, null, null, null, null, null, null, null, '75.00', null, '0', '0', '2026-06-03 16:33:44', '2026-06-03 16:33:44');
INSERT INTO `assess_period_item` VALUES ('2', '205', 'INDICATOR', '1', '2', '1.2', '材料提交数', 'MANUAL', null, null, null, null, null, null, null, null, null, '75.00', null, '0', '1', '2026-06-03 16:33:44', '2026-06-03 16:33:44');
INSERT INTO `assess_period_item` VALUES ('3', '206', 'INDICATOR', '1', '4', '1.3', '数据共享率', 'MANUAL', null, null, null, null, null, null, null, null, null, '50.00', null, '0', '0', '2026-06-03 17:14:08', '2026-06-03 17:14:08');
INSERT INTO `assess_period_item` VALUES ('4', '206', 'INDICATOR', '1', '1', '1.1', '数据需求数', 'MANUAL', null, null, null, null, null, null, null, null, null, '40.00', null, '0', '1', '2026-06-03 17:14:08', '2026-06-03 17:14:08');
INSERT INTO `assess_period_item` VALUES ('5', '206', 'INDICATOR', '1', '2', '1.2', '材料提交数', 'MANUAL', null, null, null, null, null, null, null, null, null, '20.00', null, '0', '2', '2026-06-03 17:14:08', '2026-06-03 17:14:08');
INSERT INTO `assess_period_item` VALUES ('6', '206', 'INDICATOR', '2', '6', '2.2', '办证通过率', 'MANUAL', null, null, null, null, null, null, null, null, null, '20.00', null, '0', '3', '2026-06-03 17:14:08', '2026-06-03 17:14:08');
INSERT INTO `assess_period_item` VALUES ('7', '206', 'INDICATOR', '2', '3', '2.1', '办理建筑类许可流程', 'MANUAL', null, null, null, null, null, null, null, null, null, '20.00', null, '0', '4', '2026-06-03 17:14:08', '2026-06-03 17:14:08');
INSERT INTO `assess_period_item` VALUES ('8', '207', 'INDICATOR', '1', '2', '1.2', '材料提交数', 'SYSTEM', null, '', '', '', '', '根据材料提交数打分', '根据材料提交数打分', null, null, '30.00', '0.00', '1', '0', '2026-06-04 10:48:38', '2026-06-04 10:48:38');
INSERT INTO `assess_period_item` VALUES ('9', '207', 'INDICATOR', '1', '4', '1.3', '数据共享率', 'MANUAL', null, '', '', '', '', '111', '111', null, null, '10.00', '0.00', '1', '1', '2026-06-04 10:48:38', '2026-06-04 10:48:38');
INSERT INTO `assess_period_item` VALUES ('10', '207', 'INDICATOR', '2', '3', '2.1', '办理建筑类许可流程', 'SYSTEM', null, '', '', '', '', '工程建设分为四个阶段，各阶段时限达标情况综合评分', '工程建设分为四个阶段，各阶段时限达标情况综合评分', null, null, '20.00', '0.00', '1', '2', '2026-06-04 10:48:38', '2026-06-04 10:48:38');
INSERT INTO `assess_period_item` VALUES ('11', '207', 'INDICATOR', '16', '7', '10.1', '测试指标_人工', 'MANUAL', null, '', '', '', '', '111', '111', null, null, '20.00', '0.00', '0', '3', '2026-06-04 10:48:38', '2026-06-04 10:48:38');
INSERT INTO `assess_period_item` VALUES ('12', '207', 'INDICATOR', '16', '8', '10.2', '测试指标_系统', 'SYSTEM', null, '', '', '', '', '111', '111', null, null, '20.00', '0.00', '0', '4', '2026-06-04 10:48:38', '2026-06-04 10:48:38');
INSERT INTO `assess_period_item` VALUES ('13', '208', 'INDICATOR', '16', '7', '10.1', '测试指标_人工', 'MANUAL', null, '', '', '', '', '考核内容', null, null, null, '50.00', '0.00', '1', '0', '2026-06-15 11:31:22', '2026-06-15 11:31:22');
INSERT INTO `assess_period_item` VALUES ('14', '208', 'INDICATOR', '16', '8', '10.2', '测试指标_系统', 'SYSTEM', null, '', '', '', '', null, null, null, null, '50.00', '0.00', '0', '1', '2026-06-15 11:31:22', '2026-06-15 11:31:22');
INSERT INTO `assess_period_item` VALUES ('15', '209', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '11', '11', null, null, '50.00', '0.00', '0', '0', '2026-06-15 11:39:46', '2026-06-15 11:39:46');
INSERT INTO `assess_period_item` VALUES ('16', '209', 'INDICATOR', '17', '10', '11.2', '测试系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '11', '11', null, null, '50.00', '0.00', '0', '1', '2026-06-15 11:39:46', '2026-06-15 11:39:46');
INSERT INTO `assess_period_item` VALUES ('25', '212', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '11', '11', null, null, '50.00', '0.00', '1', '0', '2026-06-15 15:56:30', '2026-06-15 15:56:30');
INSERT INTO `assess_period_item` VALUES ('26', '212', 'INDICATOR', '17', '10', '11.2', '测试系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '11', '11', null, null, '50.00', '0.00', '0', '1', '2026-06-15 15:56:30', '2026-06-15 15:56:30');
INSERT INTO `assess_period_item` VALUES ('31', '213', 'INDICATOR', '16', '7', '10.1', '测试指标_人工', 'MANUAL', null, '', '', '', '', '111', '111', null, null, '30.00', '0.00', '1', '0', '2026-06-15 16:34:11', '2026-06-15 16:34:11');
INSERT INTO `assess_period_item` VALUES ('32', '213', 'INDICATOR', '16', '8', '10.2', '测试指标_系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '222', '222', null, null, '20.00', '0.00', '0', '1', '2026-06-15 16:34:11', '2026-06-15 16:34:11');
INSERT INTO `assess_period_item` VALUES ('33', '213', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '333', '333', null, null, '25.00', '0.00', '1', '2', '2026-06-15 16:34:11', '2026-06-15 16:34:11');
INSERT INTO `assess_period_item` VALUES ('34', '213', 'INDICATOR', '17', '10', '11.2', '测试系统', 'SYSTEM', '1', 'test', '', '', 'select sum(number) as num from table_a', '444', '444', null, null, '25.00', '0.00', '0', '3', '2026-06-15 16:34:11', '2026-06-15 16:34:11');
INSERT INTO `assess_period_item` VALUES ('39', '215', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '11', '11', null, null, '50.00', '0.00', '1', '0', '2026-06-15 16:51:27', '2026-06-15 16:51:27');
INSERT INTO `assess_period_item` VALUES ('40', '215', 'INDICATOR', '17', '10', '11.2', '测试系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '22', '22', null, null, '50.00', '0.00', '0', '1', '2026-06-15 16:51:27', '2026-06-15 16:51:27');
INSERT INTO `assess_period_item` VALUES ('41', '216', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '11', '11', null, null, '50.00', '0.00', '1', '0', '2026-06-16 14:27:33', '2026-06-16 14:27:33');
INSERT INTO `assess_period_item` VALUES ('42', '216', 'INDICATOR', '17', '10', '11.2', '测试系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '22', '22', null, null, '50.00', '0.00', '0', '1', '2026-06-16 14:27:33', '2026-06-16 14:27:33');
INSERT INTO `assess_period_item` VALUES ('43', '217', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '内容11', '标准22', null, null, '55.00', '0.00', '1', '0', '2026-06-16 15:43:22', '2026-06-16 15:43:22');
INSERT INTO `assess_period_item` VALUES ('44', '217', 'INDICATOR', '17', '10', '11.2', '测试系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '内容33', '标准44', null, null, '45.00', '0.00', '0', '1', '2026-06-16 15:43:22', '2026-06-16 15:43:22');
INSERT INTO `assess_period_item` VALUES ('45', '218', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '111', '111', null, null, '70.00', '0.00', '1', '0', '2026-06-16 15:52:56', '2026-06-16 15:52:56');
INSERT INTO `assess_period_item` VALUES ('46', '218', 'INDICATOR', '17', '10', '11.2', '测试系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '222', '222', null, null, '30.00', '0.00', '0', '1', '2026-06-16 15:52:56', '2026-06-16 15:52:56');
INSERT INTO `assess_period_item` VALUES ('47', '219', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '考核内容11', '评价标准11', null, null, '70.00', '0.00', '1', '0', '2026-06-17 10:17:02', '2026-06-17 10:17:02');
INSERT INTO `assess_period_item` VALUES ('48', '219', 'INDICATOR', '17', '10', '11.2', '测试系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '考核内容22', '评价标准22', null, null, '30.00', '0.00', '0', '1', '2026-06-17 10:17:02', '2026-06-17 10:17:02');
INSERT INTO `assess_period_item` VALUES ('49', '220', 'CUSTOM', null, null, null, null, 'MANUAL', null, null, null, null, null, null, null, '考核内容111', '评价标准111', '70.00', '0.00', '1', '0', '2026-06-17 10:20:28', '2026-06-17 10:20:28');
INSERT INTO `assess_period_item` VALUES ('50', '220', 'CUSTOM', null, null, null, null, 'MANUAL', null, null, null, null, null, null, null, '考核内容222', '评价标准222', '30.00', '0.00', '0', '1', '2026-06-17 10:20:28', '2026-06-17 10:20:28');
INSERT INTO `assess_period_item` VALUES ('52', '222', 'INDICATOR', '16', '7', '10.1', '测试指标_人工', 'MANUAL', null, '', '', '', '', '111', '222', null, null, '20.00', '0.00', '0', '0', '2026-06-17 15:04:09', '2026-06-17 15:04:09');
INSERT INTO `assess_period_item` VALUES ('53', '222', 'INDICATOR', '16', '8', '10.2', '测试指标_系统', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '333', '444', null, null, '30.00', '0.00', '0', '1', '2026-06-17 15:04:09', '2026-06-17 15:04:09');
INSERT INTO `assess_period_item` VALUES ('54', '222', 'INDICATOR', '17', '9', '11.1', '测试人工', 'MANUAL', null, '', '', '', '', '555', '666', null, null, '50.00', '0.00', '0', '2', '2026-06-17 15:04:09', '2026-06-17 15:04:09');

-- ----------------------------
-- Table structure for assess_period_scope
-- ----------------------------
DROP TABLE IF EXISTS `assess_period_scope`;
CREATE TABLE `assess_period_scope` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `period_id` bigint NOT NULL COMMENT '考核任务ID',
  `scope_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'SUBJECT=考核主体 TARGET=考核对象',
  `ref_id` bigint NOT NULL COMMENT '主体或对象ID',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_scope` (`period_id`,`scope_type`,`ref_id`),
  KEY `idx_period_id` (`period_id`)
) ENGINE=InnoDB AUTO_INCREMENT=85 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务适用范围';

-- ----------------------------
-- Records of assess_period_scope
-- ----------------------------
INSERT INTO `assess_period_scope` VALUES ('1', '101', 'SUBJECT_USER', '2', '2026-06-03 15:53:03');
INSERT INTO `assess_period_scope` VALUES ('2', '101', 'TARGET_USER', '1', '2026-06-03 15:53:03');
INSERT INTO `assess_period_scope` VALUES ('3', '101', 'TARGET_USER', '2', '2026-06-03 15:53:03');
INSERT INTO `assess_period_scope` VALUES ('4', '101', 'TARGET_USER', '3', '2026-06-03 15:53:03');
INSERT INTO `assess_period_scope` VALUES ('5', '206', 'SUBJECT_USER', '2', '2026-06-03 17:15:04');
INSERT INTO `assess_period_scope` VALUES ('6', '206', 'TARGET_USER', '7', '2026-06-03 17:15:04');
INSERT INTO `assess_period_scope` VALUES ('7', '206', 'TARGET_USER', '6', '2026-06-03 17:15:04');
INSERT INTO `assess_period_scope` VALUES ('8', '206', 'TARGET_USER', '4', '2026-06-03 17:15:04');
INSERT INTO `assess_period_scope` VALUES ('13', '207', 'SUBJECT_USER', '1', '2026-06-04 10:52:40');
INSERT INTO `assess_period_scope` VALUES ('14', '207', 'TARGET_USER', '4', '2026-06-04 10:52:40');
INSERT INTO `assess_period_scope` VALUES ('15', '207', 'TARGET_USER', '6', '2026-06-04 10:52:40');
INSERT INTO `assess_period_scope` VALUES ('16', '207', 'TARGET_USER', '7', '2026-06-04 10:52:40');
INSERT INTO `assess_period_scope` VALUES ('17', '209', 'SUBJECT_ROLE', '1', '2026-06-15 11:39:58');
INSERT INTO `assess_period_scope` VALUES ('35', '212', 'SUBJECT_ROLE', '1', '2026-06-15 15:57:33');
INSERT INTO `assess_period_scope` VALUES ('36', '212', 'TARGET_USER', '4', '2026-06-15 15:57:33');
INSERT INTO `assess_period_scope` VALUES ('37', '212', 'TARGET_USER', '6', '2026-06-15 15:57:33');
INSERT INTO `assess_period_scope` VALUES ('38', '212', 'TARGET_USER', '7', '2026-06-15 15:57:33');
INSERT INTO `assess_period_scope` VALUES ('39', '212', 'TARGET_USER', '8', '2026-06-15 15:57:33');
INSERT INTO `assess_period_scope` VALUES ('45', '213', 'SUBJECT_ROLE', '1', '2026-06-15 16:36:17');
INSERT INTO `assess_period_scope` VALUES ('46', '213', 'TARGET_USER', '4', '2026-06-15 16:36:17');
INSERT INTO `assess_period_scope` VALUES ('47', '213', 'TARGET_USER', '6', '2026-06-15 16:36:17');
INSERT INTO `assess_period_scope` VALUES ('48', '213', 'TARGET_USER', '7', '2026-06-15 16:36:17');
INSERT INTO `assess_period_scope` VALUES ('49', '213', 'TARGET_USER', '8', '2026-06-15 16:36:17');
INSERT INTO `assess_period_scope` VALUES ('55', '215', 'SUBJECT_USER', '1', '2026-06-15 16:51:50');
INSERT INTO `assess_period_scope` VALUES ('56', '215', 'TARGET_USER', '4', '2026-06-15 16:51:50');
INSERT INTO `assess_period_scope` VALUES ('57', '215', 'TARGET_USER', '6', '2026-06-15 16:51:50');
INSERT INTO `assess_period_scope` VALUES ('58', '215', 'TARGET_USER', '7', '2026-06-15 16:51:50');
INSERT INTO `assess_period_scope` VALUES ('59', '215', 'TARGET_USER', '8', '2026-06-15 16:51:50');
INSERT INTO `assess_period_scope` VALUES ('60', '216', 'SUBJECT_USER', '1', '2026-06-16 14:27:49');
INSERT INTO `assess_period_scope` VALUES ('61', '216', 'TARGET_USER', '4', '2026-06-16 14:27:49');
INSERT INTO `assess_period_scope` VALUES ('62', '216', 'TARGET_USER', '6', '2026-06-16 14:27:49');
INSERT INTO `assess_period_scope` VALUES ('63', '216', 'TARGET_USER', '7', '2026-06-16 14:27:49');
INSERT INTO `assess_period_scope` VALUES ('64', '216', 'TARGET_USER', '8', '2026-06-16 14:27:49');
INSERT INTO `assess_period_scope` VALUES ('65', '217', 'SUBJECT_USER', '1', '2026-06-16 15:43:47');
INSERT INTO `assess_period_scope` VALUES ('66', '217', 'TARGET_USER', '4', '2026-06-16 15:43:47');
INSERT INTO `assess_period_scope` VALUES ('67', '217', 'TARGET_USER', '6', '2026-06-16 15:43:47');
INSERT INTO `assess_period_scope` VALUES ('68', '217', 'TARGET_USER', '7', '2026-06-16 15:43:47');
INSERT INTO `assess_period_scope` VALUES ('69', '217', 'TARGET_USER', '8', '2026-06-16 15:43:47');
INSERT INTO `assess_period_scope` VALUES ('70', '218', 'SUBJECT_USER', '1', '2026-06-16 15:53:10');
INSERT INTO `assess_period_scope` VALUES ('71', '218', 'TARGET_USER', '4', '2026-06-16 15:53:10');
INSERT INTO `assess_period_scope` VALUES ('72', '218', 'TARGET_USER', '6', '2026-06-16 15:53:10');
INSERT INTO `assess_period_scope` VALUES ('73', '218', 'TARGET_USER', '7', '2026-06-16 15:53:10');
INSERT INTO `assess_period_scope` VALUES ('74', '218', 'TARGET_USER', '8', '2026-06-16 15:53:10');
INSERT INTO `assess_period_scope` VALUES ('75', '220', 'SUBJECT_USER', '1', '2026-06-17 10:20:42');
INSERT INTO `assess_period_scope` VALUES ('76', '220', 'TARGET_USER', '4', '2026-06-17 10:20:42');
INSERT INTO `assess_period_scope` VALUES ('77', '220', 'TARGET_USER', '6', '2026-06-17 10:20:42');
INSERT INTO `assess_period_scope` VALUES ('78', '220', 'TARGET_USER', '7', '2026-06-17 10:20:42');
INSERT INTO `assess_period_scope` VALUES ('79', '220', 'TARGET_USER', '8', '2026-06-17 10:20:42');
INSERT INTO `assess_period_scope` VALUES ('80', '219', 'SUBJECT_USER', '1', '2026-06-17 10:20:52');
INSERT INTO `assess_period_scope` VALUES ('81', '219', 'TARGET_USER', '4', '2026-06-17 10:20:52');
INSERT INTO `assess_period_scope` VALUES ('82', '219', 'TARGET_USER', '6', '2026-06-17 10:20:52');
INSERT INTO `assess_period_scope` VALUES ('83', '219', 'TARGET_USER', '7', '2026-06-17 10:20:52');
INSERT INTO `assess_period_scope` VALUES ('84', '219', 'TARGET_USER', '8', '2026-06-17 10:20:52');

-- ----------------------------
-- Table structure for assess_result
-- ----------------------------
DROP TABLE IF EXISTS `assess_result`;
CREATE TABLE `assess_result` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `result_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '结果编码',
  `period_id` bigint NOT NULL COMMENT '考核周期ID',
  `eval_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '评价类型',
  `subject_id` bigint NOT NULL COMMENT '考核主体ID',
  `fill_id` bigint DEFAULT NULL COMMENT '关联填报ID',
  `task_id` bigint DEFAULT NULL COMMENT '关联任务ID',
  `total_score` decimal(8,2) NOT NULL COMMENT '综合得分',
  `rank_no` int DEFAULT NULL COMMENT '排名',
  `publish_status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'UNPUBLISHED' COMMENT '发布状态: UNPUBLISHED/PUBLISHED',
  `published_at` datetime DEFAULT NULL COMMENT '发布时间',
  `result_detail` json DEFAULT NULL COMMENT '结果明细JSON',
  `generated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_result_code` (`result_code`),
  KEY `idx_period_eval_subject` (`period_id`,`eval_type`,`subject_id`),
  KEY `idx_publish_status` (`publish_status`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核结果汇总';

-- ----------------------------
-- Records of assess_result
-- ----------------------------
INSERT INTO `assess_result` VALUES ('1', 'RES2026H1_REG_01', '101', 'REGION', '1', '1', '3', '88.50', '1', 'PUBLISHED', '2026-07-02 09:00:00', '{\"indicators\": [{\"code\": \"DATA_DEMAND_COUNT\", \"score\": 20}, {\"code\": \"DATA_PROCESSED_COUNT\", \"score\": 30}, {\"code\": \"DATA_SHARE_RATE\", \"score\": 30}], \"subjectName\": \"高新区街道一\"}', '2026-05-28 10:04:37', '2026-05-28 10:04:37');

-- ----------------------------
-- Table structure for assess_scoring_rule
-- ----------------------------
DROP TABLE IF EXISTS `assess_scoring_rule`;
CREATE TABLE `assess_scoring_rule` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `indicator_id` bigint NOT NULL COMMENT '关联指标ID',
  `rule_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '细则名称',
  `min_value` decimal(18,4) DEFAULT NULL COMMENT '区间下限(含)',
  `max_value` decimal(18,4) DEFAULT NULL COMMENT '区间上限(含)',
  `score` decimal(8,2) NOT NULL COMMENT '对应得分',
  `rule_expr` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '扩展规则JSON/表达式',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_indicator_id` (`indicator_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='指标评分细则';

-- ----------------------------
-- Records of assess_scoring_rule
-- ----------------------------
INSERT INTO `assess_scoring_rule` VALUES ('1', '3', '优秀(≥90%)', '90.0000', '100.0000', '100.00', null, '1', '1', '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_scoring_rule` VALUES ('2', '3', '良好(80%-89%)', '80.0000', '89.9900', '85.00', null, '2', '1', '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_scoring_rule` VALUES ('3', '3', '合格(60%-79%)', '60.0000', '79.9900', '70.00', null, '3', '1', '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_scoring_rule` VALUES ('4', '3', '不合格(<60%)', '0.0000', '59.9900', '50.00', null, '4', '1', '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');

-- ----------------------------
-- Table structure for assess_subject
-- ----------------------------
DROP TABLE IF EXISTS `assess_subject`;
CREATE TABLE `assess_subject` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `subject_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '主体编码',
  `subject_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '主体名称',
  `subject_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '主体类型: REGION/DEPT/POST',
  `parent_id` bigint NOT NULL DEFAULT '0' COMMENT '父级ID，树形结构',
  `level_type` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '层级: STREET/COMMUNITY/GRID/DEPT/INSPECTOR等',
  `contact_user` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '联系人',
  `contact_phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '联系电话',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_subject_code` (`subject_code`),
  KEY `idx_subject_type` (`subject_type`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核主体';

-- ----------------------------
-- Records of assess_subject
-- ----------------------------
INSERT INTO `assess_subject` VALUES ('1', 'REG_STREET_01', '高新区街道一', 'REGION', '0', 'STREET', null, null, '1', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_subject` VALUES ('2', 'REG_COMM_01', 'XX社区', 'REGION', '1', 'COMMUNITY', null, null, '1', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_subject` VALUES ('3', 'REG_GRID_01', '网格单元01', 'REGION', '2', 'GRID', null, null, '1', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_subject` VALUES ('10', 'DEPT_ZJJ', '住建局', 'DEPT', '0', 'DEPT', null, null, '1', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_subject` VALUES ('11', 'DEPT_GAJ', '公安局', 'DEPT', '0', 'DEPT', null, null, '2', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_subject` VALUES ('12', 'DEPT_SWJ', '商务局', 'DEPT', '0', 'DEPT', null, null, '3', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_subject` VALUES ('20', 'POST_INS_01', '网格巡查员张三', 'POST', '0', 'INSPECTOR', null, null, '1', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_subject` VALUES ('21', 'POST_INS_02', '网格巡查员李四', 'POST', '0', 'INSPECTOR', null, null, '2', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');
INSERT INTO `assess_subject` VALUES ('22', 'DEPT_SPJ', '审批局', 'DEPT', '0', 'DEPT', null, null, '4', '1', null, '2026-05-28 10:03:07', '2026-05-28 10:03:07', '0');

-- ----------------------------
-- Table structure for assess_target
-- ----------------------------
DROP TABLE IF EXISTS `assess_target`;
CREATE TABLE `assess_target` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `parent_id` bigint NOT NULL DEFAULT '0' COMMENT '父节点ID，0为根',
  `target_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '对象编码',
  `target_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '对象名称',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1正常',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_target_code` (`target_code`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_sort_order` (`sort_order`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核对象';

-- ----------------------------
-- Records of assess_target
-- ----------------------------
INSERT INTO `assess_target` VALUES ('1', '0', 'ROOT', '考核评估系统', '0', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_target` VALUES ('2', '1', 'TARGET_SUBJECT', '考核主体', '1', '1', null, '2026-05-28 10:02:54', '2026-06-03 11:08:54', '1');
INSERT INTO `assess_target` VALUES ('3', '1', 'TARGET_OBJECT', '考核对象', '2', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_target` VALUES ('4', '1', 'TARGET_PLATFORM', '平台用户', '3', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_target` VALUES ('5', '3', 'TARGET_DIRECT', '直属单位', '1', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_target` VALUES ('6', '3', 'TARGET_TOWN', '乡镇街办', '2', '1', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_target` VALUES ('7', '3', 'TARGET_VERTICAL', '垂管单位', '3', '0', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `assess_target` VALUES ('8', '3', 'TARGET_SERVICE', '服务企业', '4', '0', null, '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');

-- ----------------------------
-- Table structure for assess_task
-- ----------------------------
DROP TABLE IF EXISTS `assess_task`;
CREATE TABLE `assess_task` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `task_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '任务编码',
  `period_id` bigint NOT NULL COMMENT '考核周期ID',
  `eval_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '评价类型: REGION/DEPT_SINGLE/DEPT_COMPOSITE/POST',
  `subject_id` bigint NOT NULL COMMENT '考核主体ID',
  `model_id` bigint DEFAULT NULL COMMENT '评价模型ID',
  `assignee_id` bigint DEFAULT NULL COMMENT '指派填报人',
  `task_status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING' COMMENT '任务状态: PENDING/IN_PROGRESS/COMPLETED/CANCELLED',
  `due_date` date DEFAULT NULL COMMENT '截止日期',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `created_by` bigint DEFAULT NULL COMMENT '创建人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_task_code` (`task_code`),
  KEY `idx_period_eval` (`period_id`,`eval_type`),
  KEY `idx_subject_id` (`subject_id`),
  KEY `idx_task_status` (`task_status`)
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务';

-- ----------------------------
-- Records of assess_task
-- ----------------------------
INSERT INTO `assess_task` VALUES ('1', 'TASK2026H1_DEPT_10', '101', 'DEPT_COMPOSITE', '10', '3', '3', 'IN_PROGRESS', '2026-07-15', null, '2', '2026-05-28 10:04:37', '2026-05-28 10:07:25', '0');
INSERT INTO `assess_task` VALUES ('2', 'TASK2026H1_DEPT_11', '101', 'DEPT_COMPOSITE', '11', '3', '3', 'IN_PROGRESS', '2026-07-15', null, '2', '2026-05-28 10:04:37', '2026-05-28 10:07:25', '0');
INSERT INTO `assess_task` VALUES ('3', 'TASK2026H1_REG_01', '101', 'REGION', '1', '1', '3', 'COMPLETED', '2026-07-15', null, '2', '2026-05-28 10:04:37', '2026-05-28 10:04:37', '0');
INSERT INTO `assess_task` VALUES ('4', 'TASK2026H1_DEPT_10_S', '101', 'DEPT_SINGLE', '10', '3', '3', 'PENDING', '2026-07-15', null, '2', '2026-05-28 10:07:25', '2026-05-28 10:07:25', '0');
INSERT INTO `assess_task` VALUES ('5', 'TASK2026H1_DEPT_11_S', '101', 'DEPT_SINGLE', '11', '3', '3', 'PENDING', '2026-07-15', null, '2', '2026-05-28 10:07:25', '2026-05-28 10:07:25', '0');
INSERT INTO `assess_task` VALUES ('6', 'TASK2026H1_POST_20', '101', 'POST', '20', '3', '3', 'PENDING', '2026-07-15', null, '2', '2026-05-28 10:07:25', '2026-05-28 10:07:25', '0');
INSERT INTO `assess_task` VALUES ('7', 'TASK2026H1_REG_10', '101', 'REGION', '10', '1', '3', 'PENDING', '2026-07-15', null, '2', '2026-05-28 10:07:25', '2026-05-28 10:07:25', '0');
INSERT INTO `assess_task` VALUES ('8', 'TK20260615155630_U4', '212', 'DEPT_COMPOSITE', '10', null, '4', 'PENDING', '2026-08-06', '考核下发：指标_天考核061501', '2', '2026-06-15 15:57:44', '2026-06-15 15:57:44', '0');
INSERT INTO `assess_task` VALUES ('9', 'TK20260615155630_U6', '212', 'DEPT_COMPOSITE', '10', null, '6', 'IN_PROGRESS', '2026-08-06', '考核下发：指标_天考核061501', '2', '2026-06-15 15:57:44', '2026-06-15 15:57:44', '0');
INSERT INTO `assess_task` VALUES ('10', 'TK20260615155630_U7', '212', 'DEPT_COMPOSITE', '10', null, '7', 'PENDING', '2026-08-06', '考核下发：指标_天考核061501', '2', '2026-06-15 15:57:44', '2026-06-15 15:57:44', '0');
INSERT INTO `assess_task` VALUES ('11', 'TK20260615155630_U8', '212', 'DEPT_COMPOSITE', '10', null, '8', 'PENDING', '2026-08-06', '考核下发：指标_天考核061501', '2', '2026-06-15 15:57:44', '2026-06-15 15:57:44', '0');
INSERT INTO `assess_task` VALUES ('23', 'TK20260615165127_U4', '215', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-08-06', '考核下发：指标_天考核061503', '2', '2026-06-15 16:52:04', '2026-06-15 16:52:04', '0');
INSERT INTO `assess_task` VALUES ('24', 'TK20260615165127_U6', '215', 'DEPT_COMPOSITE', '13', null, '6', 'COMPLETED', '2026-08-06', '考核下发：指标_天考核061503', '2', '2026-06-15 16:52:04', '2026-06-15 16:52:04', '0');
INSERT INTO `assess_task` VALUES ('25', 'TK20260615165127_U7', '215', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-08-06', '考核下发：指标_天考核061503', '2', '2026-06-15 16:52:04', '2026-06-15 16:52:04', '0');
INSERT INTO `assess_task` VALUES ('26', 'TK20260615165127_U8', '215', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-08-06', '考核下发：指标_天考核061503', '2', '2026-06-15 16:52:04', '2026-06-15 16:52:04', '0');
INSERT INTO `assess_task` VALUES ('27', 'TK20260616142733_U4', '216', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_天考核061601', '2', '2026-06-16 14:28:18', '2026-06-16 14:28:18', '0');
INSERT INTO `assess_task` VALUES ('28', 'TK20260616142733_U6', '216', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_天考核061601', '2', '2026-06-16 14:28:19', '2026-06-16 14:28:19', '0');
INSERT INTO `assess_task` VALUES ('29', 'TK20260616142733_U7', '216', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_天考核061601', '2', '2026-06-16 14:28:19', '2026-06-16 14:28:19', '0');
INSERT INTO `assess_task` VALUES ('30', 'TK20260616142733_U8', '216', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_天考核061601', '2', '2026-06-16 14:28:19', '2026-06-16 14:28:19', '0');
INSERT INTO `assess_task` VALUES ('31', 'TK20260616154322_U4', '217', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061602', '2', '2026-06-16 15:43:51', '2026-06-16 15:43:51', '0');
INSERT INTO `assess_task` VALUES ('32', 'TK20260616154322_U6', '217', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061602', '2', '2026-06-16 15:43:51', '2026-06-16 15:43:51', '0');
INSERT INTO `assess_task` VALUES ('33', 'TK20260616154322_U7', '217', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061602', '2', '2026-06-16 15:43:51', '2026-06-16 15:43:51', '0');
INSERT INTO `assess_task` VALUES ('34', 'TK20260616154322_U8', '217', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061602', '2', '2026-06-16 15:43:51', '2026-06-16 15:43:51', '0');
INSERT INTO `assess_task` VALUES ('35', 'TK20260616155256_HR2026061615_U4', '218', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061603', '2', '2026-06-16 15:53:17', '2026-06-16 15:53:17', '0');
INSERT INTO `assess_task` VALUES ('36', 'TK20260616155256_HR2026061615_U6', '218', 'DEPT_COMPOSITE', '13', null, '6', 'COMPLETED', '2036-06-16', '考核下发：指标_小时考核061603', '2', '2026-06-16 15:53:17', '2026-06-16 15:53:17', '0');
INSERT INTO `assess_task` VALUES ('37', 'TK20260616155256_HR2026061615_U7', '218', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061603', '2', '2026-06-16 15:53:17', '2026-06-16 15:53:17', '0');
INSERT INTO `assess_task` VALUES ('38', 'TK20260616155256_HR2026061615_U8', '218', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061603', '2', '2026-06-16 15:53:17', '2026-06-16 15:53:17', '0');
INSERT INTO `assess_task` VALUES ('40', 'TK20260617101702_HR2026061710_U4', '219', 'REGION', '2', null, '4', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061701', '2', '2026-06-17 10:21:08', '2026-06-17 10:21:08', '0');
INSERT INTO `assess_task` VALUES ('41', 'TK20260617101702_HR2026061710_U6', '219', 'REGION', '13', null, '6', 'COMPLETED', '2036-06-16', '考核下发：指标_小时考核061701', '2', '2026-06-17 10:21:08', '2026-06-17 10:21:08', '0');
INSERT INTO `assess_task` VALUES ('42', 'TK20260617101702_HR2026061710_U7', '219', 'REGION', '9', null, '7', 'COMPLETED', '2036-06-16', '考核下发：指标_小时考核061701', '2', '2026-06-17 10:21:08', '2026-06-17 10:21:08', '0');
INSERT INTO `assess_task` VALUES ('43', 'TK20260617101702_HR2026061710_U8', '219', 'REGION', '14', null, '8', 'IN_PROGRESS', '2036-06-16', '考核下发：指标_小时考核061701', '2', '2026-06-17 10:21:08', '2026-06-17 10:21:08', '0');
INSERT INTO `assess_task` VALUES ('46', 'TK20260617102028HR14_U4', '220', 'POST', '2', null, '4', 'IN_PROGRESS', '2036-06-16', '考核下发：自定义_小时考核061701', '2', '2026-06-17 14:44:57', '2026-06-17 14:44:57', '0');
INSERT INTO `assess_task` VALUES ('47', 'TK20260617102028HR14_U6', '220', 'POST', '13', null, '6', 'IN_PROGRESS', '2036-06-16', '考核下发：自定义_小时考核061701', '2', '2026-06-17 14:44:57', '2026-06-17 14:44:57', '0');
INSERT INTO `assess_task` VALUES ('48', 'TK20260617102028HR14_U7', '220', 'POST', '9', null, '7', 'IN_PROGRESS', '2036-06-16', '考核下发：自定义_小时考核061701', '2', '2026-06-17 14:44:57', '2026-06-17 14:44:57', '0');
INSERT INTO `assess_task` VALUES ('49', 'TK20260617102028HR14_U8', '220', 'POST', '14', null, '8', 'IN_PROGRESS', '2036-06-16', '考核下发：自定义_小时考核061701', '2', '2026-06-17 14:44:57', '2026-06-17 14:44:57', '0');

-- ----------------------------
-- Table structure for dashboard_stats_cache
-- ----------------------------
DROP TABLE IF EXISTS `dashboard_stats_cache`;
CREATE TABLE `dashboard_stats_cache` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role_type` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'PLATFORM/DEPT',
  `stats_json` mediumtext COLLATE utf8mb4_general_ci NOT NULL COMMENT '统计数据JSON',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_type` (`role_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='首页统计缓存';

-- ----------------------------
-- Records of dashboard_stats_cache
-- ----------------------------

-- ----------------------------
-- Table structure for platform_stat_snapshot
-- ----------------------------
DROP TABLE IF EXISTS `platform_stat_snapshot`;
CREATE TABLE `platform_stat_snapshot` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `period_id` bigint NOT NULL COMMENT '考核周期ID',
  `subject_id` bigint NOT NULL COMMENT '考核主体ID',
  `snapshot_date` date NOT NULL COMMENT '快照日期',
  `data_demand_count` int NOT NULL DEFAULT '0' COMMENT '数据需求数',
  `data_processed_count` int NOT NULL DEFAULT '0' COMMENT '处理数据需求数',
  `data_share_rate` decimal(8,4) DEFAULT NULL COMMENT '数据共享率(0-1或0-100按配置)',
  `timeliness_score` decimal(8,2) DEFAULT NULL COMMENT '及时性原始分',
  `accuracy_score` decimal(8,2) DEFAULT NULL COMMENT '准确性原始分',
  `raw_payload` json DEFAULT NULL COMMENT '平台原始统计JSON',
  `source_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PLATFORM' COMMENT '来源: PLATFORM/MOCK/MANUAL',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_subject_date` (`period_id`,`subject_id`,`snapshot_date`),
  KEY `idx_subject_id` (`subject_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='平台统计数据快照';

-- ----------------------------
-- Records of platform_stat_snapshot
-- ----------------------------
INSERT INTO `platform_stat_snapshot` VALUES ('1', '101', '10', '2026-06-30', '120', '108', '90.0000', null, null, null, 'MOCK');
INSERT INTO `platform_stat_snapshot` VALUES ('2', '101', '11', '2026-06-30', '80', '64', '80.0000', null, null, null, 'MOCK');
INSERT INTO `platform_stat_snapshot` VALUES ('3', '101', '12', '2026-06-30', '50', '45', '90.0000', null, null, null, 'MOCK');
INSERT INTO `platform_stat_snapshot` VALUES ('4', '101', '1', '2026-06-30', '200', '180', '90.0000', null, null, null, 'MOCK');
INSERT INTO `platform_stat_snapshot` VALUES ('5', '101', '20', '2026-06-30', '30', '28', '93.3333', null, null, null, 'MOCK');

-- ----------------------------
-- Table structure for sys_datasource
-- ----------------------------
DROP TABLE IF EXISTS `sys_datasource`;
CREATE TABLE `sys_datasource` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '数据源名称',
  `db_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '数据库类型',
  `host` varchar(256) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '主机',
  `port` int NOT NULL COMMENT '端口',
  `database_name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '库名/SID/服务名',
  `schema_name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '默认 Schema',
  `username` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户名',
  `password` varchar(512) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '密码',
  `jdbc_url` varchar(1024) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '自定义 JDBC URL（优先）',
  `extra_params` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '额外连接参数',
  `remark` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态 1启用 0禁用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_db_type` (`db_type`),
  KEY `idx_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据源配置';

-- ----------------------------
-- Records of sys_datasource
-- ----------------------------
INSERT INTO `sys_datasource` VALUES ('1', '本地MYSQL', 'MYSQL', '127.0.0.1', '3306', 'bigdata', '', 'root', 'root', '', '', '', '1', '2026-05-29 15:28:36', '2026-06-04 11:19:44', '0');

-- ----------------------------
-- Table structure for sys_dict
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict`;
CREATE TABLE `sys_dict` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `dict_type` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典类型编码',
  `dict_code` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典项编码',
  `dict_label` varchar(128) COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典项名称',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '1启用 0停用',
  `remark` varchar(256) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_dict_type_code` (`dict_type`,`dict_code`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='系统字典';

-- ----------------------------
-- Records of sys_dict
-- ----------------------------
INSERT INTO `sys_dict` VALUES ('1', 'notice_type', 'TODO', '待办提醒', '1', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('2', 'notice_type', 'RESULT', '结果通知', '2', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('3', 'notice_type', 'REMIND', '系统提醒', '3', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('4', 'notice_type', 'CUSTOM', '自定义', '4', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('5', 'org_type', 'GOV', '政府机关', '1', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('6', 'org_type', 'DEPT', '部门', '2', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('7', 'org_type', 'ENTERPRISE', '企事业单位', '3', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('8', 'org_type', 'OTHER', '其他', '4', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('9', 'period_type', 'WEEK', '周评价', '2', '1', '', '2026-06-03 16:09:58', '2026-06-15 14:52:57', '0');
INSERT INTO `sys_dict` VALUES ('10', 'period_type', 'MONTH', '月度评价', '3', '1', '', '2026-06-03 16:09:58', '2026-06-15 14:53:04', '0');
INSERT INTO `sys_dict` VALUES ('11', 'period_type', 'QUARTER', '季度评价', '4', '1', '', '2026-06-03 16:09:58', '2026-06-15 14:53:09', '0');
INSERT INTO `sys_dict` VALUES ('12', 'period_type', 'HALF_YEAR', '半年评价', '5', '1', '', '2026-06-03 16:09:58', '2026-06-15 14:53:14', '0');
INSERT INTO `sys_dict` VALUES ('13', 'period_type', 'YEAR', '年度评价', '6', '1', '', '2026-06-03 16:09:58', '2026-06-15 14:53:19', '0');
INSERT INTO `sys_dict` VALUES ('14', 'period_type', 'CUSTOM', '自定义', '7', '1', '', '2026-06-03 16:09:58', '2026-06-17 11:09:43', '1');
INSERT INTO `sys_dict` VALUES ('15', 'period_type', 'REALTIME', '实时评价', '7', '1', null, '2026-06-03 16:09:58', '2026-06-15 10:56:41', '1');
INSERT INTO `sys_dict` VALUES ('16', 'assess_category', 'REGION', '区域评价', '1', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('17', 'assess_category', 'DEPT', '部门评价', '2', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('18', 'assess_category', 'POST', '岗位评价', '3', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('19', 'data_source', 'SYSTEM', '系统', '1', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('20', 'data_source', 'MANUAL', '人工', '2', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('21', 'send_status', 'DRAFT', '草稿', '1', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('22', 'send_status', 'SENT', '已发布', '2', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('23', 'target_type', 'ALL', '全部用户', '1', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('24', 'target_type', 'USER', '指定用户', '2', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('25', 'perm_type', 'DIR', '目录', '1', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('26', 'perm_type', 'MENU', '菜单', '2', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('27', 'perm_type', 'BUTTON', '按钮', '3', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('28', 'perm_type', 'API', '接口', '4', '1', null, '2026-06-03 16:09:58', '2026-06-03 16:09:58', '0');
INSERT INTO `sys_dict` VALUES ('29', 'period_type', 'DAY', '天评价', '1', '1', '', '2026-06-03 16:11:28', '2026-06-03 16:11:28', '0');
INSERT INTO `sys_dict` VALUES ('30', 'period_type', 'HOUR', '小时评价', '8', '1', '', '2026-06-16 15:50:29', '2026-06-16 15:50:29', '0');
INSERT INTO `sys_dict` VALUES ('31', 'period_type', 'HALF_MONTH', '半月评价', '9', '1', '', '2026-06-16 15:50:53', '2026-06-16 15:51:19', '0');
INSERT INTO `sys_dict` VALUES ('32', 'period_type', 'ONE_TIME', '一次性评价', '10', '1', '', '2026-06-17 10:39:56', '2026-06-17 10:40:02', '0');

-- ----------------------------
-- Table structure for sys_operation_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_operation_log`;
CREATE TABLE `sys_operation_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint DEFAULT NULL COMMENT '操作人ID',
  `username` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '操作人账号',
  `module` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '模块',
  `operation` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '操作类型',
  `request_uri` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '请求URI',
  `request_method` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'HTTP方法',
  `request_params` text COLLATE utf8mb4_unicode_ci COMMENT '请求参数',
  `ip` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'IP地址',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '结果: 0失败 1成功',
  `error_msg` text COLLATE utf8mb4_unicode_ci COMMENT '错误信息',
  `duration_ms` int DEFAULT NULL COMMENT '耗时(毫秒)',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='操作日志';

-- ----------------------------
-- Records of sys_operation_log
-- ----------------------------

-- ----------------------------
-- Table structure for sys_org
-- ----------------------------
DROP TABLE IF EXISTS `sys_org`;
CREATE TABLE `sys_org` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `parent_id` bigint NOT NULL DEFAULT '0' COMMENT '父级机构ID，0为根',
  `org_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '组织机构名称',
  `credit_code` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '统一社会信用代码',
  `org_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '机构类型: GOV/DEPT/ENTERPRISE/OTHER',
  `org_code` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '机构编码(内部)',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `introduction` text COLLATE utf8mb4_unicode_ci COMMENT '机构介绍',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_org_code` (`org_code`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='组织机构';

-- ----------------------------
-- Records of sys_org
-- ----------------------------
INSERT INTO `sys_org` VALUES ('1', '0', '高新区', '91130000MA0000000X', 'GOV', 'GXQ_ROOT', '1', '承德市高新区', '1', '2026-05-28 10:02:33', '2026-05-28 10:02:33', '0');
INSERT INTO `sys_org` VALUES ('2', '1', '社会事务部', '91130000MA0000001X', 'GOV', 'shswb', '1', '', '1', '2026-05-28 10:02:33', '2026-05-28 10:02:33', '0');
INSERT INTO `sys_org` VALUES ('3', '1', '科技创新部', '91130000MA0000002X', 'GOV', 'kjcxb', '3', '', '1', '2026-05-28 10:02:33', '2026-05-29 16:35:37', '1');
INSERT INTO `sys_org` VALUES ('4', '1', '民政局', '91130000MA00000013', 'GOV', 'mzj', '2', '', '1', '2026-06-03 09:28:43', '2026-06-03 09:29:17', '1');
INSERT INTO `sys_org` VALUES ('7', '1', '人社局', '91130000MA0000005X', 'GOV', 'rsj', '0', '', '1', '2026-06-03 15:19:10', '2026-06-03 15:29:02', '1');
INSERT INTO `sys_org` VALUES ('8', '0', '应急管理局', '91130000MA00000056', 'GOV', 'yjglj', '0', '', '1', '2026-06-03 15:19:10', '2026-06-03 15:28:51', '1');
INSERT INTO `sys_org` VALUES ('9', '1', '医保局', '91130000MA00000021', 'GOV', 'ybj', '0', '', '1', '2026-06-03 15:19:10', '2026-06-03 15:19:10', '0');
INSERT INTO `sys_org` VALUES ('10', '0', '统计局', '91130000MA00000028', 'GOV', 'tjj', '0', '', '1', '2026-06-03 15:19:10', '2026-06-03 15:29:48', '1');
INSERT INTO `sys_org` VALUES ('13', '1', '统计局', '91130000MA00000023', 'GOV', 'tjj1', '0', '', '1', '2026-06-03 15:19:10', '2026-06-03 15:19:10', '0');
INSERT INTO `sys_org` VALUES ('14', '1', '应急管理局', '91130000MA00000029', 'GOV', 'yjg', '0', '', '1', '2026-06-15 10:30:30', '2026-06-15 10:30:30', '0');

-- ----------------------------
-- Table structure for sys_permission
-- ----------------------------
DROP TABLE IF EXISTS `sys_permission`;
CREATE TABLE `sys_permission` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `parent_id` bigint NOT NULL DEFAULT '0' COMMENT '父级ID，0为根',
  `perm_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '权限编码',
  `perm_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '权限/菜单名称',
  `perm_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '类型: MENU/BUTTON/API',
  `path` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '路由或接口路径',
  `icon` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '图标',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_perm_code` (`perm_code`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='权限/菜单';

-- ----------------------------
-- Records of sys_permission
-- ----------------------------
INSERT INTO `sys_permission` VALUES ('1', '0', 'dashboard', '首页', 'MENU', '/dashboard', '', '1', '1', '2026-05-28 10:02:54', '2026-06-03 15:08:41', '0');
INSERT INTO `sys_permission` VALUES ('2', '0', 'assess', '考核管理', 'DIR', '#', '', '3', '1', '2026-05-28 10:02:54', '2026-06-15 15:48:23', '1');
INSERT INTO `sys_permission` VALUES ('3', '41', 'assess:task', '考核任务', 'MENU', '/tasks', '', '3', '1', '2026-05-28 10:02:54', '2026-06-15 15:54:10', '0');
INSERT INTO `sys_permission` VALUES ('6', '0', 'assess:result', '考核结果', 'MENU', '/assessment-results', null, '6', '1', '2026-05-28 10:02:54', '2026-06-15 15:29:20', '0');
INSERT INTO `sys_permission` VALUES ('10', '0', 'system', '系统管理', 'DIR', '#', null, '7', '1', '2026-05-28 10:02:54', '2026-06-03 10:09:42', '0');
INSERT INTO `sys_permission` VALUES ('11', '10', 'system:org', '组织机构', 'MENU', '/system/org', null, '1', '1', '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `sys_permission` VALUES ('12', '10', 'system:user', '用户管理', 'MENU', '/system/users', null, '2', '1', '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `sys_permission` VALUES ('13', '10', 'system:role', '角色管理', 'MENU', '/system/roles', null, '3', '1', '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `sys_permission` VALUES ('16', '41', 'system:indicator', '考核指标', 'MENU', '/indicators', null, '2', '1', '2026-05-28 10:02:54', '2026-06-15 15:48:23', '1');
INSERT INTO `sys_permission` VALUES ('19', '10', 'system:menu', '菜单管理', 'MENU', '/system/menus', null, '4', '1', '2026-05-28 10:02:54', '2026-05-28 10:02:54', '0');
INSERT INTO `sys_permission` VALUES ('23', '10', 'system:datasource', '数据源', 'MENU', '/system/datasources', null, '7', '1', '2026-05-29 14:31:02', '2026-05-29 14:31:02', '0');
INSERT INTO `sys_permission` VALUES ('24', '10', 'system:notice', '通知公告管理', 'MENU', '/system/notices', '', '8', '1', '2026-06-03 09:25:53', '2026-06-15 10:44:12', '0');
INSERT INTO `sys_permission` VALUES ('25', '10', 'system:dict', '字典管理', 'MENU', '/system/dicts', null, '5', '1', '2026-06-03 15:58:59', '2026-06-03 17:10:48', '0');
INSERT INTO `sys_permission` VALUES ('26', '10', 'system:scheduled-task', '任务管理', 'MENU', '/system/scheduled-tasks', null, '6', '1', '2026-06-03 16:43:31', '2026-06-03 17:10:56', '0');
INSERT INTO `sys_permission` VALUES ('27', '0', 'assessment-results', '考核结果', 'MENU', '/assessment-results', null, '45', '1', '2026-06-04 11:53:57', '2026-06-15 15:48:23', '1');
INSERT INTO `sys_permission` VALUES ('30', '0', 'fill', '考核信息填报', 'DIR', '#', null, '4', '1', '2026-05-28 10:07:25', '2026-06-15 15:29:20', '0');
INSERT INTO `sys_permission` VALUES ('35', '0', 'audit', '考核信息审核', 'DIR', '#', null, '5', '1', '2026-05-28 10:07:25', '2026-06-15 15:29:20', '0');
INSERT INTO `sys_permission` VALUES ('40', '0', 'notices', '通知公告', 'MENU', '/notices', '', '2', '1', '2026-06-03 10:09:42', '2026-06-03 16:05:55', '0');
INSERT INTO `sys_permission` VALUES ('41', '0', 'assess-mgmt', '考核管理', 'DIR', '#', null, '3', '1', '2026-06-15 15:29:20', '2026-06-15 15:29:20', '0');
INSERT INTO `sys_permission` VALUES ('42', '30', 'fill:pending', '待填报', 'MENU', '/fill/pending', null, '1', '1', '2026-06-15 15:29:20', '2026-06-15 15:29:20', '0');
INSERT INTO `sys_permission` VALUES ('43', '30', 'fill:done', '已填报', 'MENU', '/fill/done', null, '2', '1', '2026-06-15 15:29:20', '2026-06-15 15:29:20', '0');
INSERT INTO `sys_permission` VALUES ('44', '35', 'audit:pending', '待审核', 'MENU', '/audit/pending', null, '1', '1', '2026-06-15 15:29:20', '2026-06-15 15:29:20', '0');
INSERT INTO `sys_permission` VALUES ('45', '35', 'audit:done', '已审核', 'MENU', '/audit/done', null, '2', '1', '2026-06-15 15:29:20', '2026-06-15 15:29:20', '0');
INSERT INTO `sys_permission` VALUES ('46', '41', 'assess:period', '考核周期', 'MENU', '/periods', null, '1', '1', '2026-06-15 15:48:24', '2026-06-15 16:26:58', '0');
INSERT INTO `sys_permission` VALUES ('47', '41', 'assess:indicator', '考核指标', 'MENU', '/indicators', null, '2', '1', '2026-06-15 15:48:24', '2026-06-15 16:26:58', '0');

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `role_code` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '角色编码',
  `role_name` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '角色名称',
  `description` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '描述',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_code` (`role_code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统角色';

-- ----------------------------
-- Records of sys_role
-- ----------------------------
INSERT INTO `sys_role` VALUES ('1', 'SYSTEM_ADMIN', '系统管理员', '系统管理、用户角色及全部基础配置', '1', '1', '2026-05-28 10:02:33', '2026-05-28 10:02:33', '0');
INSERT INTO `sys_role` VALUES ('2', 'PLATFORM_ADMIN', '平台管理员', '平台级配置、考核与发布管理', '2', '1', '2026-05-28 10:02:33', '2026-05-28 10:02:33', '0');
INSERT INTO `sys_role` VALUES ('3', 'DEPT_ADMIN', '部门管理员', '本部门用户与考核业务管理', '3', '1', '2026-05-28 10:02:33', '2026-05-28 10:02:33', '0');

-- ----------------------------
-- Table structure for sys_role_permission
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_permission`;
CREATE TABLE `sys_role_permission` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `permission_id` bigint NOT NULL COMMENT '权限ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_perm` (`role_id`,`permission_id`),
  KEY `idx_permission_id` (`permission_id`)
) ENGINE=InnoDB AUTO_INCREMENT=269 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色权限关联';

-- ----------------------------
-- Records of sys_role_permission
-- ----------------------------
INSERT INTO `sys_role_permission` VALUES ('242', '1', '1');
INSERT INTO `sys_role_permission` VALUES ('247', '1', '3');
INSERT INTO `sys_role_permission` VALUES ('254', '1', '6');
INSERT INTO `sys_role_permission` VALUES ('255', '1', '10');
INSERT INTO `sys_role_permission` VALUES ('256', '1', '11');
INSERT INTO `sys_role_permission` VALUES ('257', '1', '12');
INSERT INTO `sys_role_permission` VALUES ('258', '1', '13');
INSERT INTO `sys_role_permission` VALUES ('259', '1', '19');
INSERT INTO `sys_role_permission` VALUES ('262', '1', '23');
INSERT INTO `sys_role_permission` VALUES ('263', '1', '24');
INSERT INTO `sys_role_permission` VALUES ('260', '1', '25');
INSERT INTO `sys_role_permission` VALUES ('261', '1', '26');
INSERT INTO `sys_role_permission` VALUES ('248', '1', '30');
INSERT INTO `sys_role_permission` VALUES ('251', '1', '35');
INSERT INTO `sys_role_permission` VALUES ('243', '1', '40');
INSERT INTO `sys_role_permission` VALUES ('244', '1', '41');
INSERT INTO `sys_role_permission` VALUES ('249', '1', '42');
INSERT INTO `sys_role_permission` VALUES ('250', '1', '43');
INSERT INTO `sys_role_permission` VALUES ('252', '1', '44');
INSERT INTO `sys_role_permission` VALUES ('253', '1', '45');
INSERT INTO `sys_role_permission` VALUES ('245', '1', '46');
INSERT INTO `sys_role_permission` VALUES ('246', '1', '47');
INSERT INTO `sys_role_permission` VALUES ('32', '2', '1');
INSERT INTO `sys_role_permission` VALUES ('34', '2', '3');
INSERT INTO `sys_role_permission` VALUES ('37', '2', '6');
INSERT INTO `sys_role_permission` VALUES ('53', '2', '35');
INSERT INTO `sys_role_permission` VALUES ('268', '3', '1');
INSERT INTO `sys_role_permission` VALUES ('267', '3', '30');
INSERT INTO `sys_role_permission` VALUES ('264', '3', '40');
INSERT INTO `sys_role_permission` VALUES ('265', '3', '42');
INSERT INTO `sys_role_permission` VALUES ('266', '3', '43');

-- ----------------------------
-- Table structure for sys_scheduled_task
-- ----------------------------
DROP TABLE IF EXISTS `sys_scheduled_task`;
CREATE TABLE `sys_scheduled_task` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `task_code` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务编码',
  `task_name` varchar(128) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务名称',
  `task_desc` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '任务说明',
  `execute_time` varchar(8) COLLATE utf8mb4_general_ci NOT NULL DEFAULT '00:00' COMMENT '每日执行时间 HH:mm',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '1启用 0停止',
  `last_run_at` datetime DEFAULT NULL COMMENT '上次执行时间',
  `last_run_status` varchar(16) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'SUCCESS/FAILED',
  `last_run_message` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '上次执行结果',
  `last_duration_ms` bigint DEFAULT NULL COMMENT '上次耗时毫秒',
  `sort_order` int NOT NULL DEFAULT '0' COMMENT '排序',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_task_code` (`task_code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='系统定时任务';

-- ----------------------------
-- Records of sys_scheduled_task
-- ----------------------------
INSERT INTO `sys_scheduled_task` VALUES ('1', 'DASHBOARD_STATS', '首页指标统计更新', '每日刷新平台/部门管理员首页统计数据缓存', '00:00', '1', null, null, null, null, '1', '2026-06-03 17:53:06', '2026-06-03 17:53:06', '0');
INSERT INTO `sys_scheduled_task` VALUES ('2', 'PERIOD_TASK_SYNC', '周期考核任务同步', '按周期规则同步考核实例状态，并从周期模板生成当期考核任务', '00:00', '1', null, null, null, null, '2', '2026-06-03 17:53:06', '2026-06-03 17:53:06', '0');
INSERT INTO `sys_scheduled_task` VALUES ('3', 'OVERDUE_FILL_CHECK', '超时未填报检查', '检查已超过填报截止日期的考核任务并标记超时未填报', '00:00', '1', null, null, null, null, '3', '2026-06-03 17:53:06', '2026-06-03 17:53:06', '0');
INSERT INTO `sys_scheduled_task` VALUES ('4', 'NOTICE_REMIND', '通知待办提醒', '扫描待发布/待办通知并生成提醒（预留）', '08:00', '0', null, null, null, null, '4', '2026-06-03 17:53:06', '2026-06-03 17:53:06', '0');

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '登录账号',
  `password` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '密码(BCrypt)',
  `real_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '姓名',
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '手机号',
  `email` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '邮箱',
  `org_id` bigint DEFAULT NULL COMMENT '所属组织机构ID',
  `position` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '职位',
  `dept_name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '所属部门(冗余展示)',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态: 0停用 1启用',
  `last_login_at` datetime DEFAULT NULL COMMENT '最后登录时间',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除: 0否 1是',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统用户';

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES ('1', 'admin', '$2a$10$IE0rQQEmccFYgTLVXnTwB.s2bSBBoues7EFQN3wOqn1wma8pNWG1K', '系统管理员', '13200001111', '13200001111@162.com', '1', '管理员', '高新区', '1', '2026-06-17 09:54:51', '2026-05-28 10:02:42', '2026-05-28 10:02:42', '0');
INSERT INTO `sys_user` VALUES ('2', 'assess', '$2a$10$PYjwIF3LDH9/VAVTka1OneJixvnU0e9pEGJoDKmwKiga12Pcir7Oq', '平台管理员', null, null, '1', '管理员', '考核办', '1', '2026-06-17 11:47:35', '2026-05-28 10:02:42', '2026-05-28 10:02:42', '0');
INSERT INTO `sys_user` VALUES ('3', 'dept1', '$2a$10$jSNlalGrWqpo9J3rQvSENOAzKKT3WUknG4Ot7uD4MoJgn.hMOe7he', '部门管理员', null, null, '1', '科长', '高新区', '1', '2026-06-03 15:14:00', '2026-05-28 10:02:42', '2026-05-28 10:02:42', '0');
INSERT INTO `sys_user` VALUES ('4', 'shswb_gly', '$2a$10$fw5iHqkDiWwxG6h/ONeCD.fuiHYKoJubL6bGR9wtAdRmdKU3kbSrW', '社会事务部_管理员', '13922221111', '13922221111@163.com', '2', '', '社会事务部', '1', null, '2026-05-29 16:37:47', '2026-05-29 16:37:47', '0');
INSERT INTO `sys_user` VALUES ('5', 'cszh', '$2a$10$979h.u0/huEt/Hth2C93VODfNqaacwAVteS/2nFtpClouougDNKf.', '测试账号', '13922221111', '13922221111@163.com', '2', '科长', '社会事务部', '1', null, '2026-06-03 09:39:28', '2026-06-03 09:40:04', '1');
INSERT INTO `sys_user` VALUES ('6', 'tjj_gly', '$2a$10$VOW2/Qspa7ZFPewjvD9GjO3UH935JU.jgfYSQ8tougBFjblVDzqw2', '统计局_管理员', '', '', '13', '', '统计局', '1', '2026-06-17 14:46:00', '2026-06-03 15:31:33', '2026-06-03 15:31:33', '0');
INSERT INTO `sys_user` VALUES ('7', 'ybj_gly', '$2a$10$uAwcBTON0B7JLWtbb5eCau8wdHgIVzVArqIWIpjY4BbY7ywO9zmQy', '医保局_管理员', '', '', '9', '', '医保局', '1', '2026-06-17 15:17:08', '2026-06-03 15:31:59', '2026-06-03 15:31:59', '0');
INSERT INTO `sys_user` VALUES ('8', 'yjg_gly', '$2a$10$IdYBma9fe.G2jmSCjz3n.uYiDcycw3KKosL1N0VJes1g3UruZT/SK', '应急局_管理员', '', '', '14', '', '应急管理局', '1', null, '2026-06-15 10:32:59', '2026-06-15 10:32:59', '0');

-- ----------------------------
-- Table structure for sys_user_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_role` (`user_id`,`role_id`),
  KEY `idx_role_id` (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户角色关联';

-- ----------------------------
-- Records of sys_user_role
-- ----------------------------
INSERT INTO `sys_user_role` VALUES ('6', '1', '1');
INSERT INTO `sys_user_role` VALUES ('9', '2', '2');
INSERT INTO `sys_user_role` VALUES ('15', '3', '3');
INSERT INTO `sys_user_role` VALUES ('4', '4', '3');
INSERT INTO `sys_user_role` VALUES ('16', '6', '3');
INSERT INTO `sys_user_role` VALUES ('17', '7', '3');
INSERT INTO `sys_user_role` VALUES ('18', '8', '3');
