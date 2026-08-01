/*
Navicat MySQL Data Transfer

Source Server         : localhost
Source Server Version : 80042
Source Host           : localhost:3306
Source Database       : assessment_db

Target Server Type    : MYSQL
Target Server Version : 80042
File Encoding         : 65001

Date: 2026-07-08 17:07:44
*/

SET FOREIGN_KEY_CHECKS=0;

-- ----------------------------
-- Table structure for assess_audit
-- ----------------------------
DROP TABLE IF EXISTS `assess_audit`;
CREATE TABLE `assess_audit` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `fill_id` bigint NOT NULL COMMENT '填报ID',
  `audit_status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '审核结果: APPROVED/REJECTED',
  `audit_opinion` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '审核意见',
  `reject_reason` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '退回原因',
  `auditor_id` bigint NOT NULL COMMENT '审核人',
  `auditor_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '审核人姓名',
  `auditor_phone` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '审核人联系方式',
  `audited_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
  PRIMARY KEY (`id`),
  KEY `idx_fill_id` (`fill_id`),
  KEY `idx_auditor_id` (`auditor_id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核审核记录';

-- ----------------------------
-- Records of assess_audit
-- ----------------------------
INSERT INTO `assess_audit` VALUES ('10', '75', 'SUBMITTED', '呃呃v从v标点符号吃个饭', null, '6', '张三', '13522229999', '2026-06-17 17:11:59');
INSERT INTO `assess_audit` VALUES ('11', '75', 'REJECTED', '温特沃TV', '温特沃TV', '1', '李斯', '13211115555', '2026-06-17 17:13:40');
INSERT INTO `assess_audit` VALUES ('12', '75', 'SUBMITTED', '呃呃v从v标点符号吃个饭而法恩莎的11111111111111111111111', null, '6', '张三', '13522229999', '2026-06-17 17:15:15');
INSERT INTO `assess_audit` VALUES ('13', '75', 'APPROVED', '但是公司', null, '1', '李斯', '13211115555', '2026-06-17 17:16:17');
INSERT INTO `assess_audit` VALUES ('14', '67', 'SUBMITTED', '的符合公司', null, '6', '张三', '13422221111', '2026-06-17 17:18:24');
INSERT INTO `assess_audit` VALUES ('15', '83', 'SUBMITTED', '填报说明填报说明', null, '6', '张三', '13422221111', '2026-06-17 18:07:57');
INSERT INTO `assess_audit` VALUES ('16', '83', 'APPROVED', '111', null, '2', '李斯', '13211112222', '2026-06-17 18:14:00');
INSERT INTO `assess_audit` VALUES ('17', '67', 'REJECTED', '111', '111', '2', '里斯', '13422221111', '2026-06-17 18:15:06');
INSERT INTO `assess_audit` VALUES ('18', '67', 'SUBMITTED', '的符合公司', null, '6', '张三', '13422221111', '2026-06-18 10:07:25');
INSERT INTO `assess_audit` VALUES ('19', '115', 'SUBMITTED', '填报说明111111', null, '6', '张三', '13422221111', '2026-06-18 15:30:16');
INSERT INTO `assess_audit` VALUES ('20', '115', 'REJECTED', '审核意见111111111', '审核意见111111111', '1', '李斯', '13422221111', '2026-06-18 15:32:51');
INSERT INTO `assess_audit` VALUES ('21', '115', 'SUBMITTED', '填报说明111111', null, '6', '张三', '13422221111', '2026-06-18 15:33:21');
INSERT INTO `assess_audit` VALUES ('22', '115', 'REJECTED', '审核意见1111111112222222', '审核意见1111111112222222', '1', '李斯', '13422221111', '2026-06-18 15:33:55');
INSERT INTO `assess_audit` VALUES ('23', '115', 'SUBMITTED', '填报说明111111', null, '6', '张三', '13422221111', '2026-06-18 15:34:20');
INSERT INTO `assess_audit` VALUES ('24', '115', 'REJECTED', '审核意见333333333', '审核意见333333333', '1', '李斯', '13422221111', '2026-06-18 15:35:07');
INSERT INTO `assess_audit` VALUES ('25', '115', 'SUBMITTED', '填报说明111111', null, '6', '张三', '13422221111', '2026-06-18 15:35:25');
INSERT INTO `assess_audit` VALUES ('26', '115', 'APPROVED', '审核意见44444444444', null, '1', '李斯', '13422221111', '2026-06-18 15:36:07');
INSERT INTO `assess_audit` VALUES ('27', '175', 'SUBMITTED', '填报说明111112222233333333', null, '6', '张三', '13422222222', '2026-06-18 15:45:39');
INSERT INTO `assess_audit` VALUES ('28', '175', 'APPROVED', '审核意见1111', null, '1', '李斯', '13422226666', '2026-06-18 15:47:04');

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
  `draft_saved` tinyint NOT NULL DEFAULT '0' COMMENT '是否已保存草稿：0否 1是',
  `created_by` bigint DEFAULT NULL COMMENT '创建人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fill_code` (`fill_code`),
  UNIQUE KEY `uk_task_fill` (`task_id`),
  KEY `idx_period_subject` (`period_id`,`subject_id`),
  KEY `idx_fill_status` (`fill_status`)
) ENGINE=InnoDB AUTO_INCREMENT=286 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核填报主表';

-- ----------------------------
-- Records of assess_fill
-- ----------------------------
INSERT INTO `assess_fill` VALUES ('66', 'FILL20260617164528_T69', '69', '227', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-17 16:45:29', '2026-06-17 16:45:29', '0');
INSERT INTO `assess_fill` VALUES ('67', 'FILL20260617164528_T70', '70', '227', 'REGION', '13', 'SUBMITTED', '54.00', null, '6', '2026-06-18 10:07:25', '的符合公司', '张三', '13422221111', '1', '6', '2026-06-17 16:45:29', '2026-06-18 10:05:39', '0');
INSERT INTO `assess_fill` VALUES ('68', 'FILL20260617164528_T71', '71', '227', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-17 16:45:29', '2026-06-17 16:45:29', '0');
INSERT INTO `assess_fill` VALUES ('69', 'FILL20260617164528_T72', '72', '227', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-17 16:45:29', '2026-06-17 16:45:29', '0');
INSERT INTO `assess_fill` VALUES ('70', 'FILL20260617165004_T73', '73', '228', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-17 16:50:05', '2026-06-17 16:50:05', '0');
INSERT INTO `assess_fill` VALUES ('71', 'FILL20260617165004_T74', '74', '228', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-17 16:50:05', '2026-06-17 16:50:05', '0');
INSERT INTO `assess_fill` VALUES ('72', 'FILL20260617165004_T75', '75', '228', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-17 16:50:05', '2026-06-17 16:50:05', '0');
INSERT INTO `assess_fill` VALUES ('73', 'FILL20260617165004_T76', '76', '228', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-17 16:50:05', '2026-06-17 16:50:05', '0');
INSERT INTO `assess_fill` VALUES ('74', 'FILL20260617170147_T77', '77', '230', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_fill` VALUES ('75', 'FILL20260617170148_T78', '78', '230', 'POST', '13', 'APPROVED', '75.00', null, '6', '2026-06-17 17:15:15', '呃呃v从v标点符号吃个饭而法恩莎的11111111111111111111111', '张三', '13522229999', '1', '6', '2026-06-17 17:01:48', '2026-06-18 10:05:39', '0');
INSERT INTO `assess_fill` VALUES ('76', 'FILL20260617170148_T79', '79', '230', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_fill` VALUES ('77', 'FILL20260617170148_T80', '80', '230', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_fill` VALUES ('78', 'FILL20260617170148_T81', '81', '229', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_fill` VALUES ('79', 'FILL20260617170148_T82', '82', '229', 'DEPT_COMPOSITE', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_fill` VALUES ('80', 'FILL20260617170148_T83', '83', '229', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_fill` VALUES ('81', 'FILL20260617170148_T84', '84', '229', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_fill` VALUES ('82', 'FILL20260617180539_T85', '85', '231', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-17 18:05:40', '2026-06-17 18:05:40', '0');
INSERT INTO `assess_fill` VALUES ('83', 'FILL20260617180540_T86', '86', '231', 'POST', '13', 'APPROVED', '44.00', null, '6', '2026-06-17 18:07:57', '填报说明填报说明', '张三', '13422221111', '1', '6', '2026-06-17 18:05:40', '2026-06-18 10:05:39', '0');
INSERT INTO `assess_fill` VALUES ('84', 'FILL20260617180540_T87', '87', '231', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-17 18:05:40', '2026-06-17 18:05:40', '0');
INSERT INTO `assess_fill` VALUES ('85', 'FILL20260617180540_T88', '88', '231', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-17 18:05:40', '2026-06-17 18:05:40', '0');
INSERT INTO `assess_fill` VALUES ('86', 'FILL20260618093619_T89', '89', '232', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 09:36:20', '2026-06-18 09:36:20', '0');
INSERT INTO `assess_fill` VALUES ('87', 'FILL20260618093619_T90', '90', '232', 'REGION', '13', 'DRAFT', '58.00', null, null, null, '填报说明11111111', '张三', '13422221111', '1', '6', '2026-06-18 09:36:20', '2026-06-18 10:05:39', '0');
INSERT INTO `assess_fill` VALUES ('88', 'FILL20260618093619_T91', '91', '232', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 09:36:20', '2026-06-18 09:36:20', '0');
INSERT INTO `assess_fill` VALUES ('89', 'FILL20260618093619_T92', '92', '232', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 09:36:20', '2026-06-18 09:36:20', '0');
INSERT INTO `assess_fill` VALUES ('90', 'FILL20260618095733_T93', '93', '233', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 09:57:34', '2026-06-18 09:57:34', '0');
INSERT INTO `assess_fill` VALUES ('91', 'FILL20260618095733_T94', '94', '233', 'REGION', '13', 'DRAFT', '50.00', null, null, null, '歌发生改变', '张三', '13422228888', '1', '6', '2026-06-18 09:57:34', '2026-06-18 10:05:39', '0');
INSERT INTO `assess_fill` VALUES ('92', 'FILL20260618095733_T95', '95', '233', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 09:57:34', '2026-06-18 09:57:34', '0');
INSERT INTO `assess_fill` VALUES ('93', 'FILL20260618095733_T96', '96', '233', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 09:57:34', '2026-06-18 09:57:34', '0');
INSERT INTO `assess_fill` VALUES ('94', 'FILL20260618100000_T97', '97', '227', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('95', 'FILL20260618100000_T98', '98', '227', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('96', 'FILL20260618100000_T99', '99', '227', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('97', 'FILL20260618100000_T100', '100', '227', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('98', 'FILL20260618100000_T101', '101', '228', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('99', 'FILL20260618100000_T102', '102', '228', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('100', 'FILL20260618100000_T103', '103', '228', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('101', 'FILL20260618100000_T104', '104', '228', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('102', 'FILL20260618100000_T105', '105', '230', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('103', 'FILL20260618100000_T106', '106', '230', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('104', 'FILL20260618100000_T107', '107', '230', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('105', 'FILL20260618100000_T108', '108', '230', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('106', 'FILL20260618100000_T109', '109', '231', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_fill` VALUES ('107', 'FILL20260618100000_T110', '110', '231', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('108', 'FILL20260618100000_T111', '111', '231', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('109', 'FILL20260618100000_T112', '112', '231', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('110', 'FILL20260618100000_T113', '113', '232', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('111', 'FILL20260618100000_T114', '114', '232', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('112', 'FILL20260618100000_T115', '115', '232', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('113', 'FILL20260618100000_T116', '116', '232', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('114', 'FILL20260618100000_T117', '117', '233', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('115', 'FILL20260618100000_T118', '118', '233', 'REGION', '13', 'APPROVED', '55.00', null, '6', '2026-06-18 15:35:25', '填报说明111111', '张三', '13422221111', '1', '6', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('116', 'FILL20260618100000_T119', '119', '233', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('117', 'FILL20260618100000_T120', '120', '233', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_fill` VALUES ('118', 'FILL20260618101802_T121', '121', '235', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_fill` VALUES ('119', 'FILL20260618101803_T122', '122', '235', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_fill` VALUES ('120', 'FILL20260618101803_T123', '123', '235', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_fill` VALUES ('121', 'FILL20260618101803_T124', '124', '235', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_fill` VALUES ('122', 'FILL20260618101803_T125', '125', '234', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_fill` VALUES ('123', 'FILL20260618101803_T126', '126', '234', 'DEPT_COMPOSITE', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_fill` VALUES ('124', 'FILL20260618101803_T127', '127', '234', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_fill` VALUES ('125', 'FILL20260618101803_T128', '128', '234', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_fill` VALUES ('126', 'FILL20260618110000_T129', '129', '227', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('127', 'FILL20260618110000_T130', '130', '227', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('128', 'FILL20260618110000_T131', '131', '227', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('129', 'FILL20260618110000_T132', '132', '227', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('130', 'FILL20260618110000_T133', '133', '228', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('131', 'FILL20260618110000_T134', '134', '228', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('132', 'FILL20260618110000_T135', '135', '228', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('133', 'FILL20260618110000_T136', '136', '228', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('134', 'FILL20260618110000_T137', '137', '231', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('135', 'FILL20260618110000_T138', '138', '231', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_fill` VALUES ('136', 'FILL20260618110000_T139', '139', '231', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('137', 'FILL20260618110000_T140', '140', '231', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('138', 'FILL20260618110000_T141', '141', '232', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('139', 'FILL20260618110000_T142', '142', '232', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('140', 'FILL20260618110000_T143', '143', '232', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('141', 'FILL20260618110000_T144', '144', '232', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('142', 'FILL20260618110000_T145', '145', '233', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('143', 'FILL20260618110000_T146', '146', '233', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('144', 'FILL20260618110000_T147', '147', '233', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('145', 'FILL20260618110000_T148', '148', '233', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('146', 'FILL20260618110000_T149', '149', '234', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('147', 'FILL20260618110000_T150', '150', '234', 'DEPT_COMPOSITE', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('148', 'FILL20260618110001_T151', '151', '234', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('149', 'FILL20260618110001_T152', '152', '234', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('150', 'FILL20260618110001_T153', '153', '235', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('151', 'FILL20260618110001_T154', '154', '235', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('152', 'FILL20260618110001_T155', '155', '235', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('153', 'FILL20260618110001_T156', '156', '235', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_fill` VALUES ('154', 'FILL20260618120000_T157', '157', '227', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('155', 'FILL20260618120000_T158', '158', '227', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('156', 'FILL20260618120000_T159', '159', '227', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('157', 'FILL20260618120000_T160', '160', '227', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('158', 'FILL20260618120000_T161', '161', '228', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('159', 'FILL20260618120000_T162', '162', '228', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('160', 'FILL20260618120000_T163', '163', '228', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('161', 'FILL20260618120000_T164', '164', '228', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('162', 'FILL20260618120000_T165', '165', '231', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('163', 'FILL20260618120000_T166', '166', '231', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('164', 'FILL20260618120000_T167', '167', '231', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_fill` VALUES ('165', 'FILL20260618120000_T168', '168', '231', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('166', 'FILL20260618120000_T169', '169', '232', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('167', 'FILL20260618120000_T170', '170', '232', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('168', 'FILL20260618120000_T171', '171', '232', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('169', 'FILL20260618120000_T172', '172', '232', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('170', 'FILL20260618120000_T173', '173', '233', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('171', 'FILL20260618120000_T174', '174', '233', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('172', 'FILL20260618120000_T175', '175', '233', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('173', 'FILL20260618120000_T176', '176', '233', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('174', 'FILL20260618120000_T177', '177', '234', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('175', 'FILL20260618120000_T178', '178', '234', 'DEPT_COMPOSITE', '13', 'APPROVED', '92.00', null, '6', '2026-06-18 15:45:39', '填报说明111112222233333333', '张三', '13422222222', '1', '6', '2026-06-18 12:00:01', '2026-06-18 15:47:04', '0');
INSERT INTO `assess_fill` VALUES ('176', 'FILL20260618120000_T179', '179', '234', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('177', 'FILL20260618120000_T180', '180', '234', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('178', 'FILL20260618120000_T181', '181', '235', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('179', 'FILL20260618120001_T182', '182', '235', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('180', 'FILL20260618120001_T183', '183', '235', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('181', 'FILL20260618120001_T184', '184', '235', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_fill` VALUES ('182', 'FILL20260618153214_T185', '185', '227', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('183', 'FILL20260618153214_T186', '186', '227', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('184', 'FILL20260618153214_T187', '187', '227', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('185', 'FILL20260618153214_T188', '188', '227', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('186', 'FILL20260618153214_T189', '189', '228', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('187', 'FILL20260618153214_T190', '190', '228', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('188', 'FILL20260618153214_T191', '191', '228', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('189', 'FILL20260618153214_T192', '192', '228', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('190', 'FILL20260618153214_T193', '193', '231', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('191', 'FILL20260618153214_T194', '194', '231', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_fill` VALUES ('192', 'FILL20260618153214_T195', '195', '231', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('193', 'FILL20260618153214_T196', '196', '231', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('194', 'FILL20260618153214_T197', '197', '232', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('195', 'FILL20260618153214_T198', '198', '232', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('196', 'FILL20260618153214_T199', '199', '232', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('197', 'FILL20260618153214_T200', '200', '232', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('198', 'FILL20260618153214_T201', '201', '233', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('199', 'FILL20260618153214_T202', '202', '233', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('200', 'FILL20260618153214_T203', '203', '233', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('201', 'FILL20260618153214_T204', '204', '233', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('202', 'FILL20260618153214_T205', '205', '234', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('203', 'FILL20260618153214_T206', '206', '234', 'DEPT_COMPOSITE', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('204', 'FILL20260618153214_T207', '207', '234', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('205', 'FILL20260618153214_T208', '208', '234', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('206', 'FILL20260618153214_T209', '209', '235', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('207', 'FILL20260618153215_T210', '210', '235', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('208', 'FILL20260618153215_T211', '211', '235', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('209', 'FILL20260618153215_T212', '212', '235', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_fill` VALUES ('210', 'FILL20260618160000_T213', '213', '227', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('211', 'FILL20260618160000_T214', '214', '227', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('212', 'FILL20260618160000_T215', '215', '227', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('213', 'FILL20260618160000_T216', '216', '227', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('214', 'FILL20260618160000_T217', '217', '228', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('215', 'FILL20260618160000_T218', '218', '228', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('216', 'FILL20260618160000_T219', '219', '228', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('217', 'FILL20260618160000_T220', '220', '228', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('218', 'FILL20260618160000_T221', '221', '231', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('219', 'FILL20260618160000_T222', '222', '231', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('220', 'FILL20260618160000_T223', '223', '231', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_fill` VALUES ('221', 'FILL20260618160000_T224', '224', '231', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('222', 'FILL20260618160000_T225', '225', '232', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('223', 'FILL20260618160000_T226', '226', '232', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('224', 'FILL20260618160000_T227', '227', '232', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('225', 'FILL20260618160000_T228', '228', '232', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('226', 'FILL20260618160000_T229', '229', '233', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('227', 'FILL20260618160000_T230', '230', '233', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('228', 'FILL20260618160000_T231', '231', '233', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('229', 'FILL20260618160000_T232', '232', '233', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('230', 'FILL20260618160000_T233', '233', '234', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('231', 'FILL20260618160000_T234', '234', '234', 'DEPT_COMPOSITE', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('232', 'FILL20260618160000_T235', '235', '234', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('233', 'FILL20260618160000_T236', '236', '234', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_fill` VALUES ('234', 'FILL20260618171621_T237', '237', '227', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 17:16:21', '2026-06-18 17:16:21', '0');
INSERT INTO `assess_fill` VALUES ('235', 'FILL20260618171621_T238', '238', '227', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 17:16:21', '2026-06-18 17:16:21', '0');
INSERT INTO `assess_fill` VALUES ('236', 'FILL20260618171621_T239', '239', '227', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 17:16:21', '2026-06-18 17:16:21', '0');
INSERT INTO `assess_fill` VALUES ('237', 'FILL20260618171621_T240', '240', '227', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 17:16:21', '2026-06-18 17:16:21', '0');
INSERT INTO `assess_fill` VALUES ('238', 'FILL20260618171621_T241', '241', '228', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('239', 'FILL20260618171621_T242', '242', '228', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('240', 'FILL20260618171621_T243', '243', '228', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('241', 'FILL20260618171621_T244', '244', '228', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('242', 'FILL20260618171622_T245', '245', '231', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('243', 'FILL20260618171622_T246', '246', '231', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('244', 'FILL20260618171622_T247', '247', '231', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('245', 'FILL20260618171622_T248', '248', '231', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('246', 'FILL20260618171622_T249', '249', '232', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_fill` VALUES ('247', 'FILL20260618171622_T250', '250', '232', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('248', 'FILL20260618171622_T251', '251', '232', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('249', 'FILL20260618171622_T252', '252', '232', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('250', 'FILL20260618171622_T253', '253', '233', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('251', 'FILL20260618171622_T254', '254', '233', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('252', 'FILL20260618171622_T255', '255', '233', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('253', 'FILL20260618171622_T256', '256', '233', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('254', 'FILL20260618171622_T257', '257', '234', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('255', 'FILL20260618171622_T258', '258', '234', 'DEPT_COMPOSITE', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('256', 'FILL20260618171623_T259', '259', '234', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('257', 'FILL20260618171623_T260', '260', '234', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_fill` VALUES ('258', 'FILL20260618180000_T261', '261', '227', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('259', 'FILL20260618180000_T262', '262', '227', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('260', 'FILL20260618180000_T263', '263', '227', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('261', 'FILL20260618180000_T264', '264', '227', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('262', 'FILL20260618180000_T265', '265', '228', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('263', 'FILL20260618180000_T266', '266', '228', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('264', 'FILL20260618180000_T267', '267', '228', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('265', 'FILL20260618180000_T268', '268', '228', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('266', 'FILL20260618180000_T269', '269', '232', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('267', 'FILL20260618180000_T270', '270', '232', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('268', 'FILL20260618180000_T271', '271', '232', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('269', 'FILL20260618180000_T272', '272', '232', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('270', 'FILL20260618180000_T273', '273', '233', 'REGION', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('271', 'FILL20260618180000_T274', '274', '233', 'REGION', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('272', 'FILL20260618180000_T275', '275', '233', 'REGION', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('273', 'FILL20260618180000_T276', '276', '233', 'REGION', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('274', 'FILL20260618180000_T277', '277', '234', 'DEPT_COMPOSITE', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('275', 'FILL20260618180000_T278', '278', '234', 'DEPT_COMPOSITE', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('276', 'FILL20260618180000_T279', '279', '234', 'DEPT_COMPOSITE', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('277', 'FILL20260618180000_T280', '280', '234', 'DEPT_COMPOSITE', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_fill` VALUES ('278', 'FILL20260706180000_T281', '281', '230', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-07-06 18:00:00', '2026-07-06 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('279', 'FILL20260706180000_T282', '282', '230', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-07-06 18:00:00', '2026-07-06 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('280', 'FILL20260706180000_T283', '283', '230', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-07-06 18:00:00', '2026-07-06 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('281', 'FILL20260706180000_T284', '284', '230', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-07-06 18:00:00', '2026-07-06 18:00:00', '0');
INSERT INTO `assess_fill` VALUES ('282', 'FILL20260708170000_T285', '285', '230', 'POST', '2', 'DRAFT', null, null, null, null, null, null, null, '0', '4', '2026-07-08 17:00:00', '2026-07-08 17:00:00', '0');
INSERT INTO `assess_fill` VALUES ('283', 'FILL20260708170000_T286', '286', '230', 'POST', '13', 'DRAFT', null, null, null, null, null, null, null, '0', '6', '2026-07-08 17:00:00', '2026-07-08 17:00:00', '0');
INSERT INTO `assess_fill` VALUES ('284', 'FILL20260708170000_T287', '287', '230', 'POST', '9', 'DRAFT', null, null, null, null, null, null, null, '0', '7', '2026-07-08 17:00:00', '2026-07-08 17:00:00', '0');
INSERT INTO `assess_fill` VALUES ('285', 'FILL20260708170000_T288', '288', '230', 'POST', '14', 'DRAFT', null, null, null, null, null, null, null, '0', '8', '2026-07-08 17:00:01', '2026-07-08 17:00:01', '0');

-- ----------------------------
-- Table structure for assess_fill_attachment
-- ----------------------------
DROP TABLE IF EXISTS `assess_fill_attachment`;
CREATE TABLE `assess_fill_attachment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `fill_id` bigint NOT NULL COMMENT '填报ID',
  `fill_detail_id` bigint DEFAULT NULL COMMENT '填报明细ID',
  `file_name` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '文件名',
  `file_path` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '存储路径',
  `file_size` bigint DEFAULT NULL COMMENT '文件大小(字节)',
  `file_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '文件类型',
  `uploaded_by` bigint DEFAULT NULL COMMENT '上传人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_fill_id` (`fill_id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='填报附件';

-- ----------------------------
-- Records of assess_fill_attachment
-- ----------------------------
INSERT INTO `assess_fill_attachment` VALUES ('11', '75', '123', '供需流程图.jpg', 'fill/75/123/9e7538fff94548a294fb57c0d91a434f.jpg', '165880', 'image/jpeg', '6', '2026-06-17 17:05:20');
INSERT INTO `assess_fill_attachment` VALUES ('12', '75', '124', '全国青少年安全与应急科普绘画大赛.pdf', 'fill/75/124/df39a6a1ddf8484db669281ff917c632.pdf', '623495', 'application/pdf', '6', '2026-06-17 17:05:24');
INSERT INTO `assess_fill_attachment` VALUES ('13', '75', '124', '二维码01.png', 'fill/75/124/38f4666153384d5780f1dfa3d9edd740.png', '16554', 'image/png', '6', '2026-06-17 17:06:21');
INSERT INTO `assess_fill_attachment` VALUES ('14', '75', '124', 'dl_lineage_edge.sql', 'fill/75/124/f32452a3dd3d4d55aa7e75f6090e5b51.sql', '1295', 'application/octet-stream', '6', '2026-06-17 17:06:27');
INSERT INTO `assess_fill_attachment` VALUES ('16', '83', '149', '承德高新区智慧城市基础框架项目一标段（一平台）功能清单.xlsx', 'fill/83/149/9a8a3ea4f3954d6b8234196cc80de215.xlsx', '35125', 'xlsx', '6', '2026-06-17 18:07:23');
INSERT INTO `assess_fill_attachment` VALUES ('17', '83', '150', '数据共享教程v1.0-承德(1).docx', 'fill/83/150/069825cc1ef54415b6868d6729fb63e2.docx', '2589556', 'docx', '6', '2026-06-17 18:07:29');
INSERT INTO `assess_fill_attachment` VALUES ('18', '83', '150', '全国青少年安全与应急科普绘画大赛.pdf', 'fill/83/150/91b0257e79d847eeaebc3e49750367bf.pdf', '623495', 'pdf', '6', '2026-06-17 18:07:49');
INSERT INTO `assess_fill_attachment` VALUES ('19', '87', '163', '煤矿智能化标准体系建设指南.docx', 'fill/87/163/2d0cb468b1014fe8adb524936b0c81ee.docx', '151300', 'docx', '6', '2026-06-18 09:37:04');
INSERT INTO `assess_fill_attachment` VALUES ('20', '87', '162', '高平初设功能清单(1).xlsx', 'fill/87/162/4f6d81ece82f42eb8edfd70d507fd915.xlsx', '42265', 'xlsx', '6', '2026-06-18 09:37:10');
INSERT INTO `assess_fill_attachment` VALUES ('21', '87', '161', '山西省财政厅 山西省政务信息管理局关于印发《省直部门信息化建设项目支出预算方案编制规范和预算编制标准》的通知-2020(1)(OCR).pdf', 'fill/87/161/7f3dad8548d547478d9e1936f7a605ae.pdf', '1681209', 'pdf', '6', '2026-06-18 09:37:28');
INSERT INTO `assess_fill_attachment` VALUES ('22', '91', '173', '山西省财政厅 山西省政务信息管理局关于印发《省直部门信息化建设项目支出预算方案编制规范和预算编制标准》的通知-2020(1)(OCR).pdf', 'fill/91/173/cf7a44ceb0484c20af3449f53e72b95e.pdf', '1681209', 'pdf', '6', '2026-06-18 09:57:51');
INSERT INTO `assess_fill_attachment` VALUES ('23', '91', '174', 'AI提示词.xlsx', 'fill/91/174/ddb47282bd22499abae398e0b2cd56ac.xlsx', '10893', 'xlsx', '6', '2026-06-18 09:57:55');
INSERT INTO `assess_fill_attachment` VALUES ('24', '91', '175', '数据仓库整理.docx', 'fill/91/175/aa0f3b2cafe4474cb7c432f83835dfbe.docx', '37964', 'docx', '6', '2026-06-18 09:58:03');
INSERT INTO `assess_fill_attachment` VALUES ('25', '115', '249', '山西省财政厅 山西省政务信息管理局关于印发《省直部门信息化建设项目支出预算方案编制规范和预算编制标准》的通知-2020(1)(OCR).pdf', 'fill/115/249/afc3dad24e71423c817b11481d4f89ce.pdf', '1681209', 'pdf', '6', '2026-06-18 15:28:37');
INSERT INTO `assess_fill_attachment` VALUES ('26', '115', '250', '问题.xlsx', 'fill/115/250/c607f6572fda4da28b513ba3a73623ae.xlsx', '445426', 'xlsx', '6', '2026-06-18 15:28:52');
INSERT INTO `assess_fill_attachment` VALUES ('27', '115', '251', '常用Linux命令.docx', 'fill/115/251/a587e12c250f4f628078fc135c6e164e.docx', '326296', 'docx', '6', '2026-06-18 15:28:57');
INSERT INTO `assess_fill_attachment` VALUES ('28', '115', '250', '常用SQL.txt', 'fill/115/250/7b31b515e92c4a90a397312d64f47c50.txt', '7296', 'txt', '6', '2026-06-18 15:29:07');
INSERT INTO `assess_fill_attachment` VALUES ('29', '115', '250', '6.jpg', 'fill/115/250/fe5b84ab53c344b7a605045447e28eca.jpg', '34575', 'jpg', '6', '2026-06-18 15:29:22');
INSERT INTO `assess_fill_attachment` VALUES ('30', '175', '412', '9.jpg', 'fill/175/412/8ceb314640ed43a9956cd0d650f291a9.jpg', '25770', 'jpg', '6', '2026-06-18 15:43:55');

-- ----------------------------
-- Table structure for assess_fill_detail
-- ----------------------------
DROP TABLE IF EXISTS `assess_fill_detail`;
CREATE TABLE `assess_fill_detail` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `fill_id` bigint NOT NULL COMMENT '填报主表ID',
  `indicator_id` bigint NOT NULL COMMENT '指标ID',
  `indicator_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'A/B类',
  `auto_value` decimal(18,4) DEFAULT NULL COMMENT '系统自动值(A类,不可篡改)',
  `fill_value` decimal(18,4) DEFAULT NULL COMMENT '填报/展示值',
  `score` decimal(8,2) DEFAULT NULL COMMENT '该项得分',
  `manual_remark` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '人工补充说明(B类)',
  `snapshot_id` bigint DEFAULT NULL COMMENT '关联平台快照ID',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fill_indicator` (`fill_id`,`indicator_id`),
  KEY `idx_indicator_id` (`indicator_id`)
) ENGINE=InnoDB AUTO_INCREMENT=726 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='填报指标明细';

-- ----------------------------
-- Records of assess_fill_detail
-- ----------------------------
INSERT INTO `assess_fill_detail` VALUES ('98', '66', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('99', '66', '17', 'B', null, null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('100', '66', '20', 'B', null, null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('101', '67', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('102', '67', '17', 'B', null, '24.0000', '24.00', null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('103', '67', '20', 'B', null, '30.0000', '30.00', null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('104', '68', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('105', '68', '17', 'B', null, null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('106', '68', '20', 'B', null, null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('107', '69', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('108', '69', '17', 'B', null, null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('109', '69', '20', 'B', null, null, null, null, null, '2026-06-17 16:45:28', '2026-06-17 16:45:28');
INSERT INTO `assess_fill_detail` VALUES ('110', '70', '64', 'B', null, null, null, null, null, '2026-06-17 16:50:04', '2026-06-17 16:50:04');
INSERT INTO `assess_fill_detail` VALUES ('111', '70', '65', 'B', null, null, null, null, null, '2026-06-17 16:50:04', '2026-06-17 16:50:04');
INSERT INTO `assess_fill_detail` VALUES ('112', '71', '64', 'B', null, null, null, null, null, '2026-06-17 16:50:04', '2026-06-17 16:50:04');
INSERT INTO `assess_fill_detail` VALUES ('113', '71', '65', 'B', null, null, null, null, null, '2026-06-17 16:50:04', '2026-06-17 16:50:04');
INSERT INTO `assess_fill_detail` VALUES ('114', '72', '64', 'B', null, null, null, null, null, '2026-06-17 16:50:04', '2026-06-17 16:50:04');
INSERT INTO `assess_fill_detail` VALUES ('115', '72', '65', 'B', null, null, null, null, null, '2026-06-17 16:50:04', '2026-06-17 16:50:04');
INSERT INTO `assess_fill_detail` VALUES ('116', '73', '64', 'B', null, null, null, null, null, '2026-06-17 16:50:04', '2026-06-17 16:50:04');
INSERT INTO `assess_fill_detail` VALUES ('117', '73', '65', 'B', null, null, null, null, null, '2026-06-17 16:50:04', '2026-06-17 16:50:04');
INSERT INTO `assess_fill_detail` VALUES ('118', '74', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 17:01:47', '2026-06-17 17:01:47');
INSERT INTO `assess_fill_detail` VALUES ('119', '74', '17', 'B', null, null, null, null, null, '2026-06-17 17:01:47', '2026-06-17 17:01:47');
INSERT INTO `assess_fill_detail` VALUES ('120', '74', '20', 'B', null, null, null, null, null, '2026-06-17 17:01:47', '2026-06-17 17:01:47');
INSERT INTO `assess_fill_detail` VALUES ('121', '74', '21', 'B', null, null, null, null, null, '2026-06-17 17:01:47', '2026-06-17 17:01:47');
INSERT INTO `assess_fill_detail` VALUES ('122', '74', '27', 'A', '0.0000', null, null, null, null, '2026-06-17 17:01:47', '2026-06-17 17:01:47');
INSERT INTO `assess_fill_detail` VALUES ('123', '75', '16', 'A', '0.0000', null, '10.00', null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('124', '75', '17', 'B', null, '20.0000', '20.00', null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('125', '75', '20', 'B', null, '20.0000', '20.00', null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('126', '75', '21', 'B', null, '15.0000', '15.00', null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('127', '75', '27', 'A', '0.0000', null, '10.00', null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('128', '76', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('129', '76', '17', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('130', '76', '20', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('131', '76', '21', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('132', '76', '27', 'A', '0.0000', null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('133', '77', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('134', '77', '17', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('135', '77', '20', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('136', '77', '21', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('137', '77', '27', 'A', '0.0000', null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('138', '78', '17', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('139', '78', '20', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('140', '79', '17', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('141', '79', '20', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('142', '80', '17', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('143', '80', '20', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('144', '81', '17', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('145', '81', '20', 'B', null, null, null, null, null, '2026-06-17 17:01:48', '2026-06-17 17:01:48');
INSERT INTO `assess_fill_detail` VALUES ('146', '82', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 18:05:39', '2026-06-17 18:05:39');
INSERT INTO `assess_fill_detail` VALUES ('147', '82', '17', 'B', null, null, null, null, null, '2026-06-17 18:05:39', '2026-06-17 18:05:39');
INSERT INTO `assess_fill_detail` VALUES ('148', '82', '20', 'B', null, null, null, null, null, '2026-06-17 18:05:39', '2026-06-17 18:05:39');
INSERT INTO `assess_fill_detail` VALUES ('149', '83', '16', 'A', '0.0000', null, '23.00', null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('150', '83', '17', 'B', null, '32.0000', '32.00', null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('151', '83', '20', 'B', null, '12.0000', '22.00', null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('152', '84', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('153', '84', '17', 'B', null, null, null, null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('154', '84', '20', 'B', null, null, null, null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('155', '85', '16', 'A', '0.0000', null, null, null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('156', '85', '17', 'B', null, null, null, null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('157', '85', '20', 'B', null, null, null, null, null, '2026-06-17 18:05:40', '2026-06-17 18:05:40');
INSERT INTO `assess_fill_detail` VALUES ('158', '86', '17', 'B', null, null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('159', '86', '20', 'B', null, null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('160', '86', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('161', '87', '17', 'B', null, '30.0000', '30.00', null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('162', '87', '20', 'B', null, '28.0000', '28.00', null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('163', '87', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('164', '88', '17', 'B', null, null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('165', '88', '20', 'B', null, null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('166', '88', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('167', '89', '17', 'B', null, null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('168', '89', '20', 'B', null, null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('169', '89', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 09:36:19', '2026-06-18 09:36:19');
INSERT INTO `assess_fill_detail` VALUES ('170', '90', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('171', '90', '17', 'B', null, null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('172', '90', '20', 'B', null, null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('173', '91', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('174', '91', '17', 'B', null, '24.0000', '24.00', null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('175', '91', '20', 'B', null, '26.0000', '26.00', null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('176', '92', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('177', '92', '17', 'B', null, null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('178', '92', '20', 'B', null, null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('179', '93', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('180', '93', '17', 'B', null, null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('181', '93', '20', 'B', null, null, null, null, null, '2026-06-18 09:57:33', '2026-06-18 09:57:33');
INSERT INTO `assess_fill_detail` VALUES ('182', '94', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('183', '94', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('184', '94', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('185', '95', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('186', '95', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('187', '95', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('188', '96', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('189', '96', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('190', '96', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('191', '97', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('192', '97', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('193', '97', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('194', '98', '64', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('195', '98', '65', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('196', '99', '64', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('197', '99', '65', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('198', '100', '64', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('199', '100', '65', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('200', '101', '64', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('201', '101', '65', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('202', '102', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('203', '102', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('204', '102', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('205', '102', '21', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('206', '102', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('207', '103', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('208', '103', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('209', '103', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('210', '103', '21', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('211', '103', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('212', '104', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('213', '104', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('214', '104', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('215', '104', '21', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('216', '104', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('217', '105', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('218', '105', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('219', '105', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('220', '105', '21', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('221', '105', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('222', '106', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('223', '106', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('224', '106', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('225', '107', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('226', '107', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('227', '107', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('228', '108', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('229', '108', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('230', '108', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('231', '109', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('232', '109', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('233', '109', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('234', '110', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('235', '110', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('236', '110', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('237', '111', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('238', '111', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('239', '111', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('240', '112', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('241', '112', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('242', '112', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('243', '113', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('244', '113', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('245', '113', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('246', '114', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('247', '114', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('248', '114', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('249', '115', '16', 'A', '0.0000', null, '0.00', null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('250', '115', '17', 'B', null, '30.0000', '30.00', null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('251', '115', '20', 'B', null, '25.0000', '25.00', null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('252', '116', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('253', '116', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('254', '116', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('255', '117', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('256', '117', '17', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('257', '117', '20', 'B', null, null, null, null, null, '2026-06-18 10:00:00', '2026-06-18 10:00:00');
INSERT INTO `assess_fill_detail` VALUES ('258', '118', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:18:02', '2026-06-18 10:18:02');
INSERT INTO `assess_fill_detail` VALUES ('259', '118', '22', 'B', null, null, null, null, null, '2026-06-18 10:18:02', '2026-06-18 10:18:02');
INSERT INTO `assess_fill_detail` VALUES ('260', '118', '23', 'B', null, null, null, null, null, '2026-06-18 10:18:02', '2026-06-18 10:18:02');
INSERT INTO `assess_fill_detail` VALUES ('261', '119', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('262', '119', '22', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('263', '119', '23', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('264', '120', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('265', '120', '22', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('266', '120', '23', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('267', '121', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('268', '121', '22', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('269', '121', '23', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('270', '122', '82', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('271', '122', '83', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('272', '123', '82', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('273', '123', '83', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('274', '124', '82', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('275', '124', '83', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('276', '125', '82', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('277', '125', '83', 'B', null, null, null, null, null, '2026-06-18 10:18:03', '2026-06-18 10:18:03');
INSERT INTO `assess_fill_detail` VALUES ('278', '126', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('279', '126', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('280', '126', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('281', '127', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('282', '127', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('283', '127', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('284', '128', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('285', '128', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('286', '128', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('287', '129', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('288', '129', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('289', '129', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('290', '130', '64', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('291', '130', '65', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('292', '131', '64', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('293', '131', '65', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('294', '132', '64', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('295', '132', '65', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('296', '133', '64', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('297', '133', '65', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('298', '134', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('299', '134', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('300', '134', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('301', '135', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('302', '135', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('303', '135', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('304', '136', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('305', '136', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('306', '136', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('307', '137', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('308', '137', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('309', '137', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('310', '138', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('311', '138', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('312', '138', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('313', '139', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('314', '139', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('315', '139', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('316', '140', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('317', '140', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('318', '140', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('319', '141', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('320', '141', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('321', '141', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('322', '142', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('323', '142', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('324', '142', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('325', '143', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('326', '143', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('327', '143', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('328', '144', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('329', '144', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('330', '144', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('331', '145', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('332', '145', '17', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('333', '145', '20', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('334', '146', '82', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('335', '146', '83', 'B', null, null, null, null, null, '2026-06-18 11:00:00', '2026-06-18 11:00:00');
INSERT INTO `assess_fill_detail` VALUES ('336', '147', '82', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('337', '147', '83', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('338', '148', '82', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('339', '148', '83', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('340', '149', '82', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('341', '149', '83', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('342', '150', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('343', '150', '22', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('344', '150', '23', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('345', '151', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('346', '151', '22', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('347', '151', '23', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('348', '152', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('349', '152', '22', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('350', '152', '23', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('351', '153', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('352', '153', '22', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('353', '153', '23', 'B', null, null, null, null, null, '2026-06-18 11:00:01', '2026-06-18 11:00:01');
INSERT INTO `assess_fill_detail` VALUES ('354', '154', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('355', '154', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('356', '154', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('357', '155', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('358', '155', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('359', '155', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('360', '156', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('361', '156', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('362', '156', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('363', '157', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('364', '157', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('365', '157', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('366', '158', '64', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('367', '158', '65', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('368', '159', '64', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('369', '159', '65', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('370', '160', '64', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('371', '160', '65', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('372', '161', '64', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('373', '161', '65', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('374', '162', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('375', '162', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('376', '162', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('377', '163', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('378', '163', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('379', '163', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('380', '164', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('381', '164', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('382', '164', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('383', '165', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('384', '165', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('385', '165', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('386', '166', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('387', '166', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('388', '166', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('389', '167', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('390', '167', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('391', '167', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('392', '168', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('393', '168', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('394', '168', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('395', '169', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('396', '169', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('397', '169', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('398', '170', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('399', '170', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('400', '170', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('401', '171', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('402', '171', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('403', '171', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('404', '172', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('405', '172', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('406', '172', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('407', '173', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('408', '173', '17', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('409', '173', '20', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('410', '174', '82', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('411', '174', '83', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('412', '175', '82', 'B', null, '25.0000', '25.00', null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('413', '175', '83', 'B', null, '67.0000', '67.00', null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('414', '176', '82', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('415', '176', '83', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('416', '177', '82', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('417', '177', '83', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('418', '178', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('419', '178', '22', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('420', '178', '23', 'B', null, null, null, null, null, '2026-06-18 12:00:00', '2026-06-18 12:00:00');
INSERT INTO `assess_fill_detail` VALUES ('421', '179', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('422', '179', '22', 'B', null, null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('423', '179', '23', 'B', null, null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('424', '180', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('425', '180', '22', 'B', null, null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('426', '180', '23', 'B', null, null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('427', '181', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('428', '181', '22', 'B', null, null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('429', '181', '23', 'B', null, null, null, null, null, '2026-06-18 12:00:01', '2026-06-18 12:00:01');
INSERT INTO `assess_fill_detail` VALUES ('430', '182', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('431', '182', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('432', '182', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('433', '183', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('434', '183', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('435', '183', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('436', '184', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('437', '184', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('438', '184', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('439', '185', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('440', '185', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('441', '185', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('442', '186', '64', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('443', '186', '65', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('444', '187', '64', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('445', '187', '65', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('446', '188', '64', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('447', '188', '65', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('448', '189', '64', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('449', '189', '65', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('450', '190', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('451', '190', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('452', '190', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('453', '191', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('454', '191', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('455', '191', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('456', '192', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('457', '192', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('458', '192', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('459', '193', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('460', '193', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('461', '193', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('462', '194', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('463', '194', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('464', '194', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('465', '195', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('466', '195', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('467', '195', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('468', '196', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('469', '196', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('470', '196', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('471', '197', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('472', '197', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('473', '197', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('474', '198', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('475', '198', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('476', '198', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('477', '199', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('478', '199', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('479', '199', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('480', '200', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('481', '200', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('482', '200', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('483', '201', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('484', '201', '17', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('485', '201', '20', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('486', '202', '82', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('487', '202', '83', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('488', '203', '82', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('489', '203', '83', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('490', '204', '82', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('491', '204', '83', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('492', '205', '82', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('493', '205', '83', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('494', '206', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('495', '206', '22', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('496', '206', '23', 'B', null, null, null, null, null, '2026-06-18 15:32:14', '2026-06-18 15:32:14');
INSERT INTO `assess_fill_detail` VALUES ('497', '207', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('498', '207', '22', 'B', null, null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('499', '207', '23', 'B', null, null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('500', '208', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('501', '208', '22', 'B', null, null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('502', '208', '23', 'B', null, null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('503', '209', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('504', '209', '22', 'B', null, null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('505', '209', '23', 'B', null, null, null, null, null, '2026-06-18 15:32:15', '2026-06-18 15:32:15');
INSERT INTO `assess_fill_detail` VALUES ('506', '210', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('507', '210', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('508', '210', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('509', '211', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('510', '211', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('511', '211', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('512', '212', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('513', '212', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('514', '212', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('515', '213', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('516', '213', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('517', '213', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('518', '214', '64', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('519', '214', '65', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('520', '215', '64', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('521', '215', '65', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('522', '216', '64', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('523', '216', '65', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('524', '217', '64', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('525', '217', '65', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('526', '218', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('527', '218', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('528', '218', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('529', '219', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('530', '219', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('531', '219', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('532', '220', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('533', '220', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('534', '220', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('535', '221', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('536', '221', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('537', '221', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('538', '222', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('539', '222', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('540', '222', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('541', '223', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('542', '223', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('543', '223', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('544', '224', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('545', '224', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('546', '224', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('547', '225', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('548', '225', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('549', '225', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('550', '226', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('551', '226', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('552', '226', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('553', '227', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('554', '227', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('555', '227', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('556', '228', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('557', '228', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('558', '228', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('559', '229', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('560', '229', '17', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('561', '229', '20', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('562', '230', '82', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('563', '230', '83', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('564', '231', '82', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('565', '231', '83', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('566', '232', '82', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('567', '232', '83', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('568', '233', '82', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('569', '233', '83', 'B', null, null, null, null, null, '2026-06-18 16:00:00', '2026-06-18 16:00:00');
INSERT INTO `assess_fill_detail` VALUES ('570', '234', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('571', '234', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('572', '234', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('573', '235', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('574', '235', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('575', '235', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('576', '236', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('577', '236', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('578', '236', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('579', '237', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('580', '237', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('581', '237', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('582', '238', '64', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('583', '238', '65', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('584', '239', '64', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('585', '239', '65', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('586', '240', '64', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('587', '240', '65', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('588', '241', '64', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('589', '241', '65', 'B', null, null, null, null, null, '2026-06-18 17:16:21', '2026-06-18 17:16:21');
INSERT INTO `assess_fill_detail` VALUES ('590', '242', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('591', '242', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('592', '242', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('593', '243', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('594', '243', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('595', '243', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('596', '244', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('597', '244', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('598', '244', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('599', '245', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('600', '245', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('601', '245', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('602', '246', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('603', '246', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('604', '246', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('605', '247', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('606', '247', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('607', '247', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('608', '248', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('609', '248', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('610', '248', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('611', '249', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('612', '249', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('613', '249', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('614', '250', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('615', '250', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('616', '250', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('617', '251', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('618', '251', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('619', '251', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('620', '252', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('621', '252', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('622', '252', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('623', '253', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('624', '253', '17', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('625', '253', '20', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('626', '254', '82', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('627', '254', '83', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('628', '255', '82', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('629', '255', '83', 'B', null, null, null, null, null, '2026-06-18 17:16:22', '2026-06-18 17:16:22');
INSERT INTO `assess_fill_detail` VALUES ('630', '256', '82', 'B', null, null, null, null, null, '2026-06-18 17:16:23', '2026-06-18 17:16:23');
INSERT INTO `assess_fill_detail` VALUES ('631', '256', '83', 'B', null, null, null, null, null, '2026-06-18 17:16:23', '2026-06-18 17:16:23');
INSERT INTO `assess_fill_detail` VALUES ('632', '257', '82', 'B', null, null, null, null, null, '2026-06-18 17:16:23', '2026-06-18 17:16:23');
INSERT INTO `assess_fill_detail` VALUES ('633', '257', '83', 'B', null, null, null, null, null, '2026-06-18 17:16:23', '2026-06-18 17:16:23');
INSERT INTO `assess_fill_detail` VALUES ('634', '258', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('635', '258', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('636', '258', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('637', '259', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('638', '259', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('639', '259', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('640', '260', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('641', '260', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('642', '260', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('643', '261', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('644', '261', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('645', '261', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('646', '262', '64', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('647', '262', '65', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('648', '263', '64', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('649', '263', '65', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('650', '264', '64', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('651', '264', '65', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('652', '265', '64', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('653', '265', '65', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('654', '266', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('655', '266', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('656', '266', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('657', '267', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('658', '267', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('659', '267', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('660', '268', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('661', '268', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('662', '268', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('663', '269', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('664', '269', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('665', '269', '27', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('666', '270', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('667', '270', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('668', '270', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('669', '271', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('670', '271', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('671', '271', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('672', '272', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('673', '272', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('674', '272', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('675', '273', '16', 'A', '0.0000', null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('676', '273', '17', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('677', '273', '20', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('678', '274', '82', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('679', '274', '83', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('680', '275', '82', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('681', '275', '83', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('682', '276', '82', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('683', '276', '83', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('684', '277', '82', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('685', '277', '83', 'B', null, null, null, null, null, '2026-06-18 18:00:00', '2026-06-18 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('686', '278', '16', 'A', '0.0000', null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('687', '278', '17', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('688', '278', '20', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('689', '278', '21', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('690', '278', '27', 'A', '0.0000', null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('691', '279', '16', 'A', '0.0000', null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('692', '279', '17', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('693', '279', '20', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('694', '279', '21', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('695', '279', '27', 'A', '0.0000', null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('696', '280', '16', 'A', '0.0000', null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('697', '280', '17', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('698', '280', '20', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('699', '280', '21', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('700', '280', '27', 'A', '0.0000', null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('701', '281', '16', 'A', '0.0000', null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('702', '281', '17', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('703', '281', '20', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('704', '281', '21', 'B', null, null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('705', '281', '27', 'A', '0.0000', null, null, null, null, '2026-07-06 18:00:00', '2026-07-06 18:00:00');
INSERT INTO `assess_fill_detail` VALUES ('706', '282', '16', 'A', '0.0000', null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('707', '282', '17', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('708', '282', '20', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('709', '282', '21', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('710', '282', '27', 'A', '0.0000', null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('711', '283', '16', 'A', '0.0000', null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('712', '283', '17', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('713', '283', '20', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('714', '283', '21', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('715', '283', '27', 'A', '0.0000', null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('716', '284', '16', 'A', '0.0000', null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('717', '284', '17', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('718', '284', '20', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('719', '284', '21', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('720', '284', '27', 'A', '0.0000', null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('721', '285', '16', 'A', '0.0000', null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('722', '285', '17', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('723', '285', '20', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('724', '285', '21', 'B', null, null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');
INSERT INTO `assess_fill_detail` VALUES ('725', '285', '27', 'A', '0.0000', null, null, null, null, '2026-07-08 17:00:00', '2026-07-08 17:00:00');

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
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='一级指标';

-- ----------------------------
-- Records of assess_indicator_l1
-- ----------------------------
INSERT INTO `assess_indicator_l1` VALUES ('20', '1', '一级指标01', null, '0', '1', '', '2026-06-17 16:36:32', '2026-06-17 16:36:32', '0');
INSERT INTO `assess_indicator_l1` VALUES ('21', '2', '一级指标02', null, '0', '1', '', '2026-06-17 16:36:44', '2026-06-17 16:36:44', '0');
INSERT INTO `assess_indicator_l1` VALUES ('22', '3', '一级指标03', null, '0', '1', '', '2026-06-17 16:37:28', '2026-06-17 16:37:28', '0');
INSERT INTO `assess_indicator_l1` VALUES ('23', '4', '一级指标04', null, '0', '1', '', '2026-06-17 16:37:36', '2026-06-17 16:37:36', '0');
INSERT INTO `assess_indicator_l1` VALUES ('24', '5', '一级指标05', null, '0', '1', '', '2026-06-17 16:38:12', '2026-06-17 16:38:12', '0');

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
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='二级指标';

-- ----------------------------
-- Records of assess_indicator_l2
-- ----------------------------
INSERT INTO `assess_indicator_l2` VALUES ('16', '20', '0', '1.1', '1', '系统1.1', '0.0000', '0', 'DATA_COUNT', '1', null, null, null, null, '', '2026-06-17 16:37:08', '2026-06-17 16:37:08', '0');
INSERT INTO `assess_indicator_l2` VALUES ('17', '20', '0', '1.2', '1', '人工1.2', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-17 16:37:16', '2026-06-17 16:37:16', '0');
INSERT INTO `assess_indicator_l2` VALUES ('18', '21', '0', '2.1', '1', '系统2.1', '0.0000', '0', 'DATA_COUNT', '1', null, null, null, null, '', '2026-06-17 16:38:24', '2026-06-17 16:38:24', '0');
INSERT INTO `assess_indicator_l2` VALUES ('19', '21', '0', '2.2', '1', '系统2.2', '0.0000', '0', 'DATA_COUNT', '1', null, null, null, null, '', '2026-06-17 16:38:32', '2026-06-17 16:38:32', '0');
INSERT INTO `assess_indicator_l2` VALUES ('20', '20', '0', '1.3', '1', '人工1.3', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-17 16:38:47', '2026-06-17 16:38:47', '0');
INSERT INTO `assess_indicator_l2` VALUES ('21', '20', '0', '1.4', '1', '人工1.4', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-17 16:38:56', '2026-06-17 16:38:56', '0');
INSERT INTO `assess_indicator_l2` VALUES ('22', '22', '0', '3.1', '1', '人工3.1', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-17 16:39:08', '2026-06-17 16:39:08', '0');
INSERT INTO `assess_indicator_l2` VALUES ('23', '22', '0', '3.2', '1', '人工3.2', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-17 16:39:17', '2026-06-17 16:39:17', '0');
INSERT INTO `assess_indicator_l2` VALUES ('24', '22', '0', '3.3', '1', '人工3.3', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-17 16:39:24', '2026-06-17 16:39:24', '0');
INSERT INTO `assess_indicator_l2` VALUES ('25', '21', '0', '2.3', '1', '人工2.3', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-17 16:39:37', '2026-06-17 16:39:37', '0');
INSERT INTO `assess_indicator_l2` VALUES ('26', '21', '0', '2.4', '1', '人工2.4', '0.0000', '0', 'MANUAL', '1', null, null, null, null, '', '2026-06-17 16:39:44', '2026-06-17 16:39:44', '0');
INSERT INTO `assess_indicator_l2` VALUES ('27', '21', '0', '2.5', '1', '系统2.5', '0.0000', '0', 'DATA_COUNT', '1', null, null, null, null, '', '2026-06-17 16:40:06', '2026-06-17 16:40:06', '0');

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
) ENGINE=InnoDB AUTO_INCREMENT=236 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核周期';

-- ----------------------------
-- Records of assess_period
-- ----------------------------
INSERT INTO `assess_period` VALUES ('1', 'TMPL_WEEK', '周评价', 'WEEK', '0 0 0 ? * 1/1', '1', null, null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '0 0 0 ? * 1/1（凌晨12点）', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 09:58:52', '0');
INSERT INTO `assess_period` VALUES ('2', 'TMPL_MONTH', '月度评价', 'MONTH', '0 0 0 1 1/1 ?', null, '1', null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '0 0 0 1 1/1 ?（凌晨12点）', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 09:59:49', '0');
INSERT INTO `assess_period` VALUES ('3', 'TMPL_QUARTER', '季度评价', 'QUARTER', '* * * * * ?', null, '1', '1', null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '以自然季度为周期', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 09:51:19', '0');
INSERT INTO `assess_period` VALUES ('4', 'TMPL_HALF_YEAR', '半年评价', 'HALF_YEAR', '0 0 0 1 1,7 ?', null, '3', '1', null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '0 0 0 1 1,7 ?（凌晨12点）', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 10:01:45', '0');
INSERT INTO `assess_period` VALUES ('5', 'TMPL_YEAR', '年度评价', 'YEAR', '0 0 0 1 1 ?', null, '5', '1', null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '每年1月1日的凌晨12点执行', 'INDICATOR', '100.00', '0', null, '2026-06-03 09:23:10', '2026-06-16 10:01:00', '0');
INSERT INTO `assess_period` VALUES ('204', 'PC20260603161736', '天评价', 'DAY', '0 * 0 1/1 * ?', null, null, null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '每1天的0点0分0秒执行', 'INDICATOR', '100.00', '0', null, '2026-06-03 16:17:37', '2026-06-16 09:56:57', '0');
INSERT INTO `assess_period` VALUES ('211', 'PC20260615154833', '小时评价', 'HOUR', '0 0 0/1 * * ?', null, null, null, null, null, '2026-06-16', '2036-06-16', null, '1', 'ACTIVE', '每天的每1小时0分执行', 'INDICATOR', '100.00', '0', null, '2026-06-15 15:48:33', '2026-06-16 15:51:49', '0');
INSERT INTO `assess_period` VALUES ('223', 'PC20260617150630', '一次性评价', 'ONE_TIME', null, null, null, null, null, null, '2026-06-17', '2036-06-17', null, '1', 'ACTIVE', '', 'INDICATOR', '100.00', '0', null, '2026-06-17 15:06:30', '2026-06-17 15:41:29', '0');
INSERT INTO `assess_period` VALUES ('227', 'KH2026061701HR16', '指标_小时_061701', 'HOUR', null, null, null, null, 'REGION', '211', '2026-06-17', '2026-06-17', null, '0', 'ACTIVE', '考核说明1111', 'INDICATOR', '120.00', '0', null, '2026-06-17 16:42:24', '2026-06-17 16:42:24', '0');
INSERT INTO `assess_period` VALUES ('228', 'KH2026061702HR16', '自定义_小时_061702', 'HOUR', null, null, null, null, 'REGION', '211', '2026-06-17', '2026-06-17', null, '0', 'ACTIVE', '考核说明111', 'CUSTOM', '100.00', '0', null, '2026-06-17 16:49:06', '2026-06-17 16:49:06', '0');
INSERT INTO `assess_period` VALUES ('229', 'KH2026061703OT01', '指标_一次性_061703', 'ONE_TIME', null, null, null, null, 'DEPT', '223', '2026-06-17', '2026-06-17', null, '0', 'ACTIVE', '考核说明1111', 'INDICATOR', '100.00', '0', null, '2026-06-17 16:51:19', '2026-06-17 16:51:19', '0');
INSERT INTO `assess_period` VALUES ('230', 'KH2026061704D0617', '指标_天_061704', 'DAY', null, null, null, null, 'POST', '204', '2026-06-17', '2026-06-22', null, '0', 'ACTIVE', '指标_天_0617额外提供发生过的', 'INDICATOR', '100.00', '0', null, '2026-06-17 16:59:12', '2026-06-17 16:59:12', '0');
INSERT INTO `assess_period` VALUES ('231', 'KH2026061705HR18', '指标_小时_061705', 'HOUR', null, null, null, null, 'POST', '211', '2026-06-17', '2026-06-17', null, '0', 'ACTIVE', '指标_小时_061701我粉色高富帅', 'INDICATOR', '100.00', '0', null, '2026-06-17 18:00:47', '2026-06-17 18:00:47', '0');
INSERT INTO `assess_period` VALUES ('232', 'KH2026061801HR9', '指标_小时_061801', 'HOUR', null, null, null, null, 'REGION', '211', '2026-06-18', '2026-06-19', null, '0', 'ACTIVE', '指标_小时_061801指标_小时_061801指标_小时_061801', 'INDICATOR', '100.00', '0', null, '2026-06-18 09:35:45', '2026-06-18 09:35:45', '0');
INSERT INTO `assess_period` VALUES ('233', 'KH2026061802HR9', '指标_小时_061802', 'HOUR', null, null, null, null, 'REGION', '211', '2026-06-18', '2026-06-23', null, '0', 'ACTIVE', '指标_小时_061802指标_小时_061802指标_小时_061802', 'INDICATOR', '100.00', '0', null, '2026-06-18 09:57:12', '2026-06-18 09:57:12', '0');
INSERT INTO `assess_period` VALUES ('234', 'KH2026061803HR10', '自定义_小时_061803', 'HOUR', null, null, null, null, 'DEPT', '211', '2026-06-18', '2026-06-19', null, '0', 'ACTIVE', '1111', 'CUSTOM', '100.00', '0', null, '2026-06-18 10:16:30', '2026-06-18 10:16:30', '0');
INSERT INTO `assess_period` VALUES ('235', 'KH2026061804HR10', '指标_小时_061803', 'HOUR', null, null, null, null, 'POST', '211', '2026-06-18', '2026-06-23', null, '0', 'PAUSED', '考核说明考核说明考核说明考核说明考核说明考核说明考核说明', 'INDICATOR', '100.00', '0', null, '2026-06-18 10:16:48', '2026-06-18 10:17:29', '0');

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
) ENGINE=InnoDB AUTO_INCREMENT=87 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务内容明细';

-- ----------------------------
-- Records of assess_period_item
-- ----------------------------
INSERT INTO `assess_period_item` VALUES ('61', '227', 'INDICATOR', '20', '16', '1.1', '系统1.1', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '考核内容', '评价标准', null, null, '40.00', '0.00', '1', '0', '2026-06-17 16:42:23', '2026-06-17 16:42:23');
INSERT INTO `assess_period_item` VALUES ('62', '227', 'INDICATOR', '20', '17', '1.2', '人工1.2', 'MANUAL', null, '', '', '', '', '考核内容', '评价标准', null, null, '40.00', '0.00', '1', '1', '2026-06-17 16:42:23', '2026-06-17 16:42:23');
INSERT INTO `assess_period_item` VALUES ('63', '227', 'INDICATOR', '20', '20', '1.3', '人工1.3', 'MANUAL', null, '', '', '', '', '考核内容', '评价标准', null, null, '40.00', '0.00', '0', '2', '2026-06-17 16:42:23', '2026-06-17 16:42:23');
INSERT INTO `assess_period_item` VALUES ('64', '228', 'CUSTOM', null, null, 'd0bc8b4d-7170-458c-9ecc-70e30e575b5b', 'd0bc8b4d-7170-458c-9ecc-70e30e575b5b', 'MANUAL', null, null, null, null, null, null, null, '考核内容111', '评价标准111', '70.00', '0.00', '1', '0', '2026-06-17 16:49:05', '2026-06-17 16:49:05');
INSERT INTO `assess_period_item` VALUES ('65', '228', 'CUSTOM', null, null, '3c17c6f3-0332-4173-a00c-3b6b9670103b', '3c17c6f3-0332-4173-a00c-3b6b9670103b', 'MANUAL', null, null, null, null, null, null, null, '考核内容222', '评价标准222', '30.00', '0.00', '0', '1', '2026-06-17 16:49:05', '2026-06-17 16:49:05');
INSERT INTO `assess_period_item` VALUES ('66', '229', 'INDICATOR', '20', '17', '1.2', '人工1.2', 'MANUAL', null, '', '', '', '', '考核内容111', '评价标准111', null, null, '50.00', '0.00', '1', '0', '2026-06-17 16:51:19', '2026-06-17 16:51:19');
INSERT INTO `assess_period_item` VALUES ('67', '229', 'INDICATOR', '20', '20', '1.3', '人工1.3', 'MANUAL', null, '', '', '', '', '考核内容222', '评价标准222', null, null, '50.00', '0.00', '0', '1', '2026-06-17 16:51:19', '2026-06-17 16:51:19');
INSERT INTO `assess_period_item` VALUES ('68', '230', 'INDICATOR', '20', '16', '1.1', '系统1.1', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '1', '1', null, null, '20.00', '0.00', '1', '0', '2026-06-17 16:59:12', '2026-06-17 16:59:12');
INSERT INTO `assess_period_item` VALUES ('69', '230', 'INDICATOR', '20', '17', '1.2', '人工1.2', 'MANUAL', null, '', '', '', '', '2', '2', null, null, '20.00', '0.00', '1', '1', '2026-06-17 16:59:12', '2026-06-17 16:59:12');
INSERT INTO `assess_period_item` VALUES ('70', '230', 'INDICATOR', '20', '20', '1.3', '人工1.3', 'MANUAL', null, '', '', '', '', '3', '3', null, null, '20.00', '0.00', '0', '2', '2026-06-17 16:59:12', '2026-06-17 16:59:12');
INSERT INTO `assess_period_item` VALUES ('71', '230', 'INDICATOR', '20', '21', '1.4', '人工1.4', 'MANUAL', null, '', '', '', '', '4', '4', null, null, '20.00', '0.00', '0', '3', '2026-06-17 16:59:12', '2026-06-17 16:59:12');
INSERT INTO `assess_period_item` VALUES ('72', '230', 'INDICATOR', '21', '27', '2.5', '系统2.5', 'SYSTEM', null, '', '', '', '', '5', '5', null, null, '20.00', '0.00', '0', '4', '2026-06-17 16:59:12', '2026-06-17 16:59:12');
INSERT INTO `assess_period_item` VALUES ('73', '231', 'INDICATOR', '20', '16', '1.1', '系统1.1', 'SYSTEM', null, '', '', '', '', '11', '11', null, null, '33.34', '0.00', '1', '0', '2026-06-17 18:00:46', '2026-06-17 18:00:46');
INSERT INTO `assess_period_item` VALUES ('74', '231', 'INDICATOR', '20', '17', '1.2', '人工1.2', 'MANUAL', null, '', '', '', '', '22', '22', null, null, '33.33', '0.00', '1', '1', '2026-06-17 18:00:46', '2026-06-17 18:00:46');
INSERT INTO `assess_period_item` VALUES ('75', '231', 'INDICATOR', '20', '20', '1.3', '人工1.3', 'MANUAL', null, '', '', '', '', '33', '33', null, null, '33.33', '0.00', '0', '2', '2026-06-17 18:00:46', '2026-06-17 18:00:46');
INSERT INTO `assess_period_item` VALUES ('76', '232', 'INDICATOR', '20', '17', '1.2', '人工1.2', 'MANUAL', null, '', '', '', '', '11', '22', null, null, '33.33', '0.00', '1', '0', '2026-06-18 09:35:44', '2026-06-18 09:35:44');
INSERT INTO `assess_period_item` VALUES ('77', '232', 'INDICATOR', '20', '20', '1.3', '人工1.3', 'MANUAL', null, '', '', '', '', '33', '44', null, null, '33.33', '0.00', '1', '1', '2026-06-18 09:35:44', '2026-06-18 09:35:44');
INSERT INTO `assess_period_item` VALUES ('78', '232', 'INDICATOR', '21', '27', '2.5', '系统2.5', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '44', '66', null, null, '33.34', '0.00', '1', '2', '2026-06-18 09:35:44', '2026-06-18 09:35:44');
INSERT INTO `assess_period_item` VALUES ('79', '233', 'INDICATOR', '20', '16', '1.1', '系统1.1', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '考核内容11', '评价标准11', null, null, '33.33', '0.00', '1', '0', '2026-06-18 09:57:11', '2026-06-18 09:57:11');
INSERT INTO `assess_period_item` VALUES ('80', '233', 'INDICATOR', '20', '17', '1.2', '人工1.2', 'MANUAL', null, '', '', '', '', '考核内容11', '评价标准11', null, null, '33.33', '0.00', '1', '1', '2026-06-18 09:57:11', '2026-06-18 09:57:11');
INSERT INTO `assess_period_item` VALUES ('81', '233', 'INDICATOR', '20', '20', '1.3', '人工1.3', 'MANUAL', null, '', '', '', '', '考核内容11', '评价标准11', null, null, '33.34', '0.00', '1', '2', '2026-06-18 09:57:11', '2026-06-18 09:57:11');
INSERT INTO `assess_period_item` VALUES ('82', '234', 'CUSTOM', null, null, '4a945d0e-402c-48be-946b-b55002de5d2d', '4a945d0e-402c-48be-946b-b55002de5d2d', 'MANUAL', null, null, null, null, null, null, null, '111', '111', '30.00', '0.00', '1', '0', '2026-06-18 10:16:30', '2026-06-18 10:16:30');
INSERT INTO `assess_period_item` VALUES ('83', '234', 'CUSTOM', null, null, 'b5443633-b938-431b-8a55-478d0fda3e20', 'b5443633-b938-431b-8a55-478d0fda3e20', 'MANUAL', null, null, null, null, null, null, null, '111', '111', '70.00', '0.00', '1', '1', '2026-06-18 10:16:30', '2026-06-18 10:16:30');
INSERT INTO `assess_period_item` VALUES ('84', '235', 'INDICATOR', '21', '27', '2.5', '系统2.5', 'SYSTEM', '1', 'test', '', '', 'select dwmc,number from table_a union all select dwmc,number from table_b', '11', '11', null, null, '33.34', '0.00', '1', '0', '2026-06-18 10:17:29', '2026-06-18 10:17:29');
INSERT INTO `assess_period_item` VALUES ('85', '235', 'INDICATOR', '22', '22', '3.1', '人工3.1', 'MANUAL', null, '', '', '', '', '11', '11', null, null, '33.33', '0.00', '1', '1', '2026-06-18 10:17:29', '2026-06-18 10:17:29');
INSERT INTO `assess_period_item` VALUES ('86', '235', 'INDICATOR', '22', '23', '3.2', '人工3.2', 'MANUAL', null, '', '', '', '', '11', '11', null, null, '33.33', '0.00', '1', '2', '2026-06-18 10:17:29', '2026-06-18 10:17:29');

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
) ENGINE=InnoDB AUTO_INCREMENT=145 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务适用范围';

-- ----------------------------
-- Records of assess_period_scope
-- ----------------------------
INSERT INTO `assess_period_scope` VALUES ('100', '227', 'SUBJECT_USER', '1', '2026-06-17 16:42:37');
INSERT INTO `assess_period_scope` VALUES ('101', '227', 'TARGET_USER', '4', '2026-06-17 16:42:37');
INSERT INTO `assess_period_scope` VALUES ('102', '227', 'TARGET_USER', '6', '2026-06-17 16:42:37');
INSERT INTO `assess_period_scope` VALUES ('103', '227', 'TARGET_USER', '7', '2026-06-17 16:42:37');
INSERT INTO `assess_period_scope` VALUES ('104', '227', 'TARGET_USER', '8', '2026-06-17 16:42:37');
INSERT INTO `assess_period_scope` VALUES ('105', '228', 'SUBJECT_USER', '1', '2026-06-17 16:49:56');
INSERT INTO `assess_period_scope` VALUES ('106', '228', 'TARGET_USER', '4', '2026-06-17 16:49:56');
INSERT INTO `assess_period_scope` VALUES ('107', '228', 'TARGET_USER', '6', '2026-06-17 16:49:56');
INSERT INTO `assess_period_scope` VALUES ('108', '228', 'TARGET_USER', '7', '2026-06-17 16:49:56');
INSERT INTO `assess_period_scope` VALUES ('109', '228', 'TARGET_USER', '8', '2026-06-17 16:49:56');
INSERT INTO `assess_period_scope` VALUES ('110', '229', 'SUBJECT_USER', '1', '2026-06-17 17:01:11');
INSERT INTO `assess_period_scope` VALUES ('111', '229', 'TARGET_USER', '4', '2026-06-17 17:01:11');
INSERT INTO `assess_period_scope` VALUES ('112', '229', 'TARGET_USER', '6', '2026-06-17 17:01:11');
INSERT INTO `assess_period_scope` VALUES ('113', '229', 'TARGET_USER', '7', '2026-06-17 17:01:11');
INSERT INTO `assess_period_scope` VALUES ('114', '229', 'TARGET_USER', '8', '2026-06-17 17:01:11');
INSERT INTO `assess_period_scope` VALUES ('115', '230', 'SUBJECT_USER', '1', '2026-06-17 17:01:41');
INSERT INTO `assess_period_scope` VALUES ('116', '230', 'TARGET_USER', '4', '2026-06-17 17:01:41');
INSERT INTO `assess_period_scope` VALUES ('117', '230', 'TARGET_USER', '6', '2026-06-17 17:01:41');
INSERT INTO `assess_period_scope` VALUES ('118', '230', 'TARGET_USER', '7', '2026-06-17 17:01:41');
INSERT INTO `assess_period_scope` VALUES ('119', '230', 'TARGET_USER', '8', '2026-06-17 17:01:41');
INSERT INTO `assess_period_scope` VALUES ('120', '231', 'SUBJECT_USER', '1', '2026-06-17 18:05:33');
INSERT INTO `assess_period_scope` VALUES ('121', '231', 'TARGET_USER', '4', '2026-06-17 18:05:33');
INSERT INTO `assess_period_scope` VALUES ('122', '231', 'TARGET_USER', '6', '2026-06-17 18:05:33');
INSERT INTO `assess_period_scope` VALUES ('123', '231', 'TARGET_USER', '7', '2026-06-17 18:05:33');
INSERT INTO `assess_period_scope` VALUES ('124', '231', 'TARGET_USER', '8', '2026-06-17 18:05:33');
INSERT INTO `assess_period_scope` VALUES ('125', '232', 'SUBJECT_USER', '1', '2026-06-18 09:36:15');
INSERT INTO `assess_period_scope` VALUES ('126', '232', 'TARGET_USER', '4', '2026-06-18 09:36:15');
INSERT INTO `assess_period_scope` VALUES ('127', '232', 'TARGET_USER', '6', '2026-06-18 09:36:15');
INSERT INTO `assess_period_scope` VALUES ('128', '232', 'TARGET_USER', '7', '2026-06-18 09:36:15');
INSERT INTO `assess_period_scope` VALUES ('129', '232', 'TARGET_USER', '8', '2026-06-18 09:36:15');
INSERT INTO `assess_period_scope` VALUES ('130', '233', 'SUBJECT_USER', '1', '2026-06-18 09:57:27');
INSERT INTO `assess_period_scope` VALUES ('131', '233', 'TARGET_USER', '4', '2026-06-18 09:57:27');
INSERT INTO `assess_period_scope` VALUES ('132', '233', 'TARGET_USER', '6', '2026-06-18 09:57:27');
INSERT INTO `assess_period_scope` VALUES ('133', '233', 'TARGET_USER', '7', '2026-06-18 09:57:27');
INSERT INTO `assess_period_scope` VALUES ('134', '233', 'TARGET_USER', '8', '2026-06-18 09:57:27');
INSERT INTO `assess_period_scope` VALUES ('135', '235', 'SUBJECT_USER', '1', '2026-06-18 10:17:47');
INSERT INTO `assess_period_scope` VALUES ('136', '235', 'TARGET_USER', '4', '2026-06-18 10:17:47');
INSERT INTO `assess_period_scope` VALUES ('137', '235', 'TARGET_USER', '6', '2026-06-18 10:17:47');
INSERT INTO `assess_period_scope` VALUES ('138', '235', 'TARGET_USER', '7', '2026-06-18 10:17:47');
INSERT INTO `assess_period_scope` VALUES ('139', '235', 'TARGET_USER', '8', '2026-06-18 10:17:47');
INSERT INTO `assess_period_scope` VALUES ('140', '234', 'SUBJECT_USER', '1', '2026-06-18 10:17:57');
INSERT INTO `assess_period_scope` VALUES ('141', '234', 'TARGET_USER', '4', '2026-06-18 10:17:57');
INSERT INTO `assess_period_scope` VALUES ('142', '234', 'TARGET_USER', '6', '2026-06-18 10:17:57');
INSERT INTO `assess_period_scope` VALUES ('143', '234', 'TARGET_USER', '7', '2026-06-18 10:17:57');
INSERT INTO `assess_period_scope` VALUES ('144', '234', 'TARGET_USER', '8', '2026-06-18 10:17:57');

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
) ENGINE=InnoDB AUTO_INCREMENT=289 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='考核任务';

-- ----------------------------
-- Records of assess_task
-- ----------------------------
INSERT INTO `assess_task` VALUES ('69', 'KH2026061701HR16HR16_U4', '227', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-17 16:45:29', '2026-06-17 16:45:29', '0');
INSERT INTO `assess_task` VALUES ('70', 'KH2026061701HR16HR16_U6', '227', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-17 16:45:29', '2026-06-17 16:45:29', '0');
INSERT INTO `assess_task` VALUES ('71', 'KH2026061701HR16HR16_U7', '227', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-17 16:45:29', '2026-06-17 16:45:29', '0');
INSERT INTO `assess_task` VALUES ('72', 'KH2026061701HR16HR16_U8', '227', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-17 16:45:29', '2026-06-17 16:45:29', '0');
INSERT INTO `assess_task` VALUES ('73', 'KH2026061702HR16HR16_U4', '228', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-17 16:50:05', '2026-06-17 16:50:05', '0');
INSERT INTO `assess_task` VALUES ('74', 'KH2026061702HR16HR16_U6', '228', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-17 16:50:05', '2026-06-17 16:50:05', '0');
INSERT INTO `assess_task` VALUES ('75', 'KH2026061702HR16HR16_U7', '228', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-17 16:50:05', '2026-06-17 16:50:05', '0');
INSERT INTO `assess_task` VALUES ('76', 'KH2026061702HR16HR16_U8', '228', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-17 16:50:05', '2026-06-17 16:50:05', '0');
INSERT INTO `assess_task` VALUES ('77', 'KH2026061704D0617D0617_U4', '230', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_task` VALUES ('78', 'KH2026061704D0617D0617_U6', '230', 'POST', '13', null, '6', 'COMPLETED', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_task` VALUES ('79', 'KH2026061704D0617D0617_U7', '230', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_task` VALUES ('80', 'KH2026061704D0617D0617_U8', '230', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_task` VALUES ('81', 'KH2026061703OT01OT01_U4', '229', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_一次性_061703', '2', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_task` VALUES ('82', 'KH2026061703OT01OT01_U6', '229', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_一次性_061703', '2', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_task` VALUES ('83', 'KH2026061703OT01OT01_U7', '229', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_一次性_061703', '2', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_task` VALUES ('84', 'KH2026061703OT01OT01_U8', '229', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_一次性_061703', '2', '2026-06-17 17:01:48', '2026-06-17 17:01:48', '0');
INSERT INTO `assess_task` VALUES ('85', 'KH2026061705HR18_U4', '231', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-17 18:05:40', '2026-06-17 18:05:40', '0');
INSERT INTO `assess_task` VALUES ('86', 'KH2026061705HR18_U6', '231', 'POST', '13', null, '6', 'COMPLETED', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-17 18:05:40', '2026-06-17 18:05:40', '0');
INSERT INTO `assess_task` VALUES ('87', 'KH2026061705HR18_U7', '231', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-17 18:05:40', '2026-06-17 18:05:40', '0');
INSERT INTO `assess_task` VALUES ('88', 'KH2026061705HR18_U8', '231', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-17 18:05:40', '2026-06-17 18:05:40', '0');
INSERT INTO `assess_task` VALUES ('89', 'KH2026061801HR9_U4', '232', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 09:36:20', '2026-06-18 09:36:20', '0');
INSERT INTO `assess_task` VALUES ('90', 'KH2026061801HR9_U6', '232', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 09:36:20', '2026-06-18 09:36:20', '0');
INSERT INTO `assess_task` VALUES ('91', 'KH2026061801HR9_U7', '232', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 09:36:20', '2026-06-18 09:36:20', '0');
INSERT INTO `assess_task` VALUES ('92', 'KH2026061801HR9_U8', '232', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 09:36:20', '2026-06-18 09:36:20', '0');
INSERT INTO `assess_task` VALUES ('93', 'KH2026061802HR9_U4', '233', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 09:57:34', '2026-06-18 09:57:34', '0');
INSERT INTO `assess_task` VALUES ('94', 'KH2026061802HR9_U6', '233', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 09:57:34', '2026-06-18 09:57:34', '0');
INSERT INTO `assess_task` VALUES ('95', 'KH2026061802HR9_U7', '233', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 09:57:34', '2026-06-18 09:57:34', '0');
INSERT INTO `assess_task` VALUES ('96', 'KH2026061802HR9_U8', '233', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 09:57:34', '2026-06-18 09:57:34', '0');
INSERT INTO `assess_task` VALUES ('97', 'KH2026061701HR10_U4', '227', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('98', 'KH2026061701HR10_U6', '227', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('99', 'KH2026061701HR10_U7', '227', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('100', 'KH2026061701HR10_U8', '227', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('101', 'KH2026061702HR10_U4', '228', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('102', 'KH2026061702HR10_U6', '228', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('103', 'KH2026061702HR10_U7', '228', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('104', 'KH2026061702HR10_U8', '228', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('105', 'KH2026061704D0618_U4', '230', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('106', 'KH2026061704D0618_U6', '230', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('107', 'KH2026061704D0618_U7', '230', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('108', 'KH2026061704D0618_U8', '230', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('109', 'KH2026061705HR10_U4', '231', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 10:00:00', '2026-06-18 10:00:00', '0');
INSERT INTO `assess_task` VALUES ('110', 'KH2026061705HR10_U6', '231', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('111', 'KH2026061705HR10_U7', '231', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('112', 'KH2026061705HR10_U8', '231', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('113', 'KH2026061801HR10_U4', '232', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('114', 'KH2026061801HR10_U6', '232', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('115', 'KH2026061801HR10_U7', '232', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('116', 'KH2026061801HR10_U8', '232', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('117', 'KH2026061802HR10_U4', '233', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('118', 'KH2026061802HR10_U6', '233', 'REGION', '13', null, '6', 'COMPLETED', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('119', 'KH2026061802HR10_U7', '233', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('120', 'KH2026061802HR10_U8', '233', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 10:00:01', '2026-06-18 10:00:01', '0');
INSERT INTO `assess_task` VALUES ('121', 'KH2026061804HR10_U4', '235', 'POST', '2', null, '4', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_task` VALUES ('122', 'KH2026061804HR10_U6', '235', 'POST', '13', null, '6', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_task` VALUES ('123', 'KH2026061804HR10_U7', '235', 'POST', '9', null, '7', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_task` VALUES ('124', 'KH2026061804HR10_U8', '235', 'POST', '14', null, '8', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_task` VALUES ('125', 'KH2026061803HR10_U4', '234', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_task` VALUES ('126', 'KH2026061803HR10_U6', '234', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_task` VALUES ('127', 'KH2026061803HR10_U7', '234', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_task` VALUES ('128', 'KH2026061803HR10_U8', '234', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 10:18:03', '2026-06-18 10:18:03', '0');
INSERT INTO `assess_task` VALUES ('129', 'KH2026061701HR11_U4', '227', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('130', 'KH2026061701HR11_U6', '227', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('131', 'KH2026061701HR11_U7', '227', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('132', 'KH2026061701HR11_U8', '227', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('133', 'KH2026061702HR11_U4', '228', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('134', 'KH2026061702HR11_U6', '228', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('135', 'KH2026061702HR11_U7', '228', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('136', 'KH2026061702HR11_U8', '228', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('137', 'KH2026061705HR11_U4', '231', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('138', 'KH2026061705HR11_U6', '231', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 11:00:00', '2026-06-18 11:00:00', '0');
INSERT INTO `assess_task` VALUES ('139', 'KH2026061705HR11_U7', '231', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('140', 'KH2026061705HR11_U8', '231', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('141', 'KH2026061801HR11_U4', '232', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('142', 'KH2026061801HR11_U6', '232', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('143', 'KH2026061801HR11_U7', '232', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('144', 'KH2026061801HR11_U8', '232', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('145', 'KH2026061802HR11_U4', '233', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('146', 'KH2026061802HR11_U6', '233', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('147', 'KH2026061802HR11_U7', '233', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('148', 'KH2026061802HR11_U8', '233', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('149', 'KH2026061803HR11_U4', '234', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('150', 'KH2026061803HR11_U6', '234', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('151', 'KH2026061803HR11_U7', '234', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('152', 'KH2026061803HR11_U8', '234', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('153', 'KH2026061804HR11_U4', '235', 'POST', '2', null, '4', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('154', 'KH2026061804HR11_U6', '235', 'POST', '13', null, '6', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('155', 'KH2026061804HR11_U7', '235', 'POST', '9', null, '7', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('156', 'KH2026061804HR11_U8', '235', 'POST', '14', null, '8', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 11:00:01', '2026-06-18 11:00:01', '0');
INSERT INTO `assess_task` VALUES ('157', 'KH2026061701HR12_U4', '227', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('158', 'KH2026061701HR12_U6', '227', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('159', 'KH2026061701HR12_U7', '227', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('160', 'KH2026061701HR12_U8', '227', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('161', 'KH2026061702HR12_U4', '228', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('162', 'KH2026061702HR12_U6', '228', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('163', 'KH2026061702HR12_U7', '228', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('164', 'KH2026061702HR12_U8', '228', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('165', 'KH2026061705HR12_U4', '231', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('166', 'KH2026061705HR12_U6', '231', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('167', 'KH2026061705HR12_U7', '231', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 12:00:00', '2026-06-18 12:00:00', '0');
INSERT INTO `assess_task` VALUES ('168', 'KH2026061705HR12_U8', '231', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('169', 'KH2026061801HR12_U4', '232', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('170', 'KH2026061801HR12_U6', '232', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('171', 'KH2026061801HR12_U7', '232', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('172', 'KH2026061801HR12_U8', '232', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('173', 'KH2026061802HR12_U4', '233', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('174', 'KH2026061802HR12_U6', '233', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('175', 'KH2026061802HR12_U7', '233', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('176', 'KH2026061802HR12_U8', '233', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('177', 'KH2026061803HR12_U4', '234', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('178', 'KH2026061803HR12_U6', '234', 'DEPT_COMPOSITE', '13', null, '6', 'COMPLETED', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 12:00:01', '2026-06-18 15:47:04', '0');
INSERT INTO `assess_task` VALUES ('179', 'KH2026061803HR12_U7', '234', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('180', 'KH2026061803HR12_U8', '234', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('181', 'KH2026061804HR12_U4', '235', 'POST', '2', null, '4', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('182', 'KH2026061804HR12_U6', '235', 'POST', '13', null, '6', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('183', 'KH2026061804HR12_U7', '235', 'POST', '9', null, '7', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('184', 'KH2026061804HR12_U8', '235', 'POST', '14', null, '8', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 12:00:01', '2026-06-18 12:00:01', '0');
INSERT INTO `assess_task` VALUES ('185', 'KH2026061701HR15_U4', '227', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('186', 'KH2026061701HR15_U6', '227', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('187', 'KH2026061701HR15_U7', '227', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('188', 'KH2026061701HR15_U8', '227', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('189', 'KH2026061702HR15_U4', '228', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('190', 'KH2026061702HR15_U6', '228', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('191', 'KH2026061702HR15_U7', '228', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('192', 'KH2026061702HR15_U8', '228', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('193', 'KH2026061705HR15_U4', '231', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('194', 'KH2026061705HR15_U6', '231', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 15:32:14', '2026-06-18 15:32:14', '0');
INSERT INTO `assess_task` VALUES ('195', 'KH2026061705HR15_U7', '231', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('196', 'KH2026061705HR15_U8', '231', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('197', 'KH2026061801HR15_U4', '232', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('198', 'KH2026061801HR15_U6', '232', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('199', 'KH2026061801HR15_U7', '232', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('200', 'KH2026061801HR15_U8', '232', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('201', 'KH2026061802HR15_U4', '233', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('202', 'KH2026061802HR15_U6', '233', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('203', 'KH2026061802HR15_U7', '233', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('204', 'KH2026061802HR15_U8', '233', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('205', 'KH2026061803HR15_U4', '234', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('206', 'KH2026061803HR15_U6', '234', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('207', 'KH2026061803HR15_U7', '234', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('208', 'KH2026061803HR15_U8', '234', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('209', 'KH2026061804HR15_U4', '235', 'POST', '2', null, '4', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('210', 'KH2026061804HR15_U6', '235', 'POST', '13', null, '6', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('211', 'KH2026061804HR15_U7', '235', 'POST', '9', null, '7', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('212', 'KH2026061804HR15_U8', '235', 'POST', '14', null, '8', 'PAUSED', '2026-06-23', '考核下发：指标_小时_061803', '2', '2026-06-18 15:32:15', '2026-06-18 15:32:15', '0');
INSERT INTO `assess_task` VALUES ('213', 'KH2026061701HR16_U4', '227', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('214', 'KH2026061701HR16_U6', '227', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('215', 'KH2026061701HR16_U7', '227', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('216', 'KH2026061701HR16_U8', '227', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('217', 'KH2026061702HR16_U4', '228', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('218', 'KH2026061702HR16_U6', '228', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('219', 'KH2026061702HR16_U7', '228', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('220', 'KH2026061702HR16_U8', '228', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('221', 'KH2026061705HR16_U4', '231', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('222', 'KH2026061705HR16_U6', '231', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('223', 'KH2026061705HR16_U7', '231', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 16:00:00', '2026-06-18 16:00:00', '0');
INSERT INTO `assess_task` VALUES ('224', 'KH2026061705HR16_U8', '231', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('225', 'KH2026061801HR16_U4', '232', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('226', 'KH2026061801HR16_U6', '232', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('227', 'KH2026061801HR16_U7', '232', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('228', 'KH2026061801HR16_U8', '232', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('229', 'KH2026061802HR16_U4', '233', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('230', 'KH2026061802HR16_U6', '233', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('231', 'KH2026061802HR16_U7', '233', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('232', 'KH2026061802HR16_U8', '233', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('233', 'KH2026061803HR16_U4', '234', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('234', 'KH2026061803HR16_U6', '234', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('235', 'KH2026061803HR16_U7', '234', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('236', 'KH2026061803HR16_U8', '234', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 16:00:01', '2026-06-18 16:00:01', '0');
INSERT INTO `assess_task` VALUES ('237', 'KH2026061701HR17_U4', '227', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 17:16:21', '2026-06-18 17:16:21', '0');
INSERT INTO `assess_task` VALUES ('238', 'KH2026061701HR17_U6', '227', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 17:16:21', '2026-06-18 17:16:21', '0');
INSERT INTO `assess_task` VALUES ('239', 'KH2026061701HR17_U7', '227', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 17:16:21', '2026-06-18 17:16:21', '0');
INSERT INTO `assess_task` VALUES ('240', 'KH2026061701HR17_U8', '227', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 17:16:21', '2026-06-18 17:16:21', '0');
INSERT INTO `assess_task` VALUES ('241', 'KH2026061702HR17_U4', '228', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('242', 'KH2026061702HR17_U6', '228', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('243', 'KH2026061702HR17_U7', '228', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('244', 'KH2026061702HR17_U8', '228', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('245', 'KH2026061705HR17_U4', '231', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('246', 'KH2026061705HR17_U6', '231', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('247', 'KH2026061705HR17_U7', '231', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('248', 'KH2026061705HR17_U8', '231', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061705', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('249', 'KH2026061801HR17_U4', '232', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 17:16:22', '2026-06-18 17:16:22', '0');
INSERT INTO `assess_task` VALUES ('250', 'KH2026061801HR17_U6', '232', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('251', 'KH2026061801HR17_U7', '232', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('252', 'KH2026061801HR17_U8', '232', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('253', 'KH2026061802HR17_U4', '233', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('254', 'KH2026061802HR17_U6', '233', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('255', 'KH2026061802HR17_U7', '233', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('256', 'KH2026061802HR17_U8', '233', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('257', 'KH2026061803HR17_U4', '234', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('258', 'KH2026061803HR17_U6', '234', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('259', 'KH2026061803HR17_U7', '234', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('260', 'KH2026061803HR17_U8', '234', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 17:16:23', '2026-06-18 17:16:23', '0');
INSERT INTO `assess_task` VALUES ('261', 'KH2026061701HR18_U4', '227', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('262', 'KH2026061701HR18_U6', '227', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('263', 'KH2026061701HR18_U7', '227', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('264', 'KH2026061701HR18_U8', '227', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：指标_小时_061701', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('265', 'KH2026061702HR18_U4', '228', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('266', 'KH2026061702HR18_U6', '228', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('267', 'KH2026061702HR18_U7', '228', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('268', 'KH2026061702HR18_U8', '228', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-17', '考核下发：自定义_小时_061702', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('269', 'KH2026061801HR18_U4', '232', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('270', 'KH2026061801HR18_U6', '232', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('271', 'KH2026061801HR18_U7', '232', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 18:00:00', '2026-06-18 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('272', 'KH2026061801HR18_U8', '232', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：指标_小时_061801', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('273', 'KH2026061802HR18_U4', '233', 'REGION', '2', null, '4', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('274', 'KH2026061802HR18_U6', '233', 'REGION', '13', null, '6', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('275', 'KH2026061802HR18_U7', '233', 'REGION', '9', null, '7', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('276', 'KH2026061802HR18_U8', '233', 'REGION', '14', null, '8', 'IN_PROGRESS', '2026-06-23', '考核下发：指标_小时_061802', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('277', 'KH2026061803HR18_U4', '234', 'DEPT_COMPOSITE', '2', null, '4', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('278', 'KH2026061803HR18_U6', '234', 'DEPT_COMPOSITE', '13', null, '6', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('279', 'KH2026061803HR18_U7', '234', 'DEPT_COMPOSITE', '9', null, '7', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('280', 'KH2026061803HR18_U8', '234', 'DEPT_COMPOSITE', '14', null, '8', 'IN_PROGRESS', '2026-06-19', '考核下发：自定义_小时_061803', '2', '2026-06-18 18:00:01', '2026-06-18 18:00:01', '0');
INSERT INTO `assess_task` VALUES ('281', 'KH2026061704D0706_U4', '230', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-07-06 18:00:00', '2026-07-06 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('282', 'KH2026061704D0706_U6', '230', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-07-06 18:00:00', '2026-07-06 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('283', 'KH2026061704D0706_U7', '230', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-07-06 18:00:00', '2026-07-06 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('284', 'KH2026061704D0706_U8', '230', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-07-06 18:00:00', '2026-07-06 18:00:00', '0');
INSERT INTO `assess_task` VALUES ('285', 'KH2026061704D0708_U4', '230', 'POST', '2', null, '4', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-07-08 17:00:00', '2026-07-08 17:00:00', '0');
INSERT INTO `assess_task` VALUES ('286', 'KH2026061704D0708_U6', '230', 'POST', '13', null, '6', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-07-08 17:00:00', '2026-07-08 17:00:00', '0');
INSERT INTO `assess_task` VALUES ('287', 'KH2026061704D0708_U7', '230', 'POST', '9', null, '7', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-07-08 17:00:00', '2026-07-08 17:00:01', '0');
INSERT INTO `assess_task` VALUES ('288', 'KH2026061704D0708_U8', '230', 'POST', '14', null, '8', 'IN_PROGRESS', '2026-06-22', '考核下发：指标_天_061704', '2', '2026-07-08 17:00:01', '2026-07-08 17:00:01', '0');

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
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统角色';

-- ----------------------------
-- Records of sys_role
-- ----------------------------
INSERT INTO `sys_role` VALUES ('1', 'SYSTEM_ADMIN', '系统管理员', '系统管理、用户角色及全部基础配置', '1', '1', '2026-05-28 10:02:33', '2026-05-28 10:02:33', '0');
INSERT INTO `sys_role` VALUES ('2', 'PLATFORM_ADMIN', '平台管理员', '平台级配置、考核与发布管理', '2', '1', '2026-05-28 10:02:33', '2026-05-28 10:02:33', '0');
INSERT INTO `sys_role` VALUES ('3', 'DEPT_ADMIN', '部门管理员', '本部门用户与考核业务管理', '3', '1', '2026-05-28 10:02:33', '2026-05-28 10:02:33', '0');
INSERT INTO `sys_role` VALUES ('4', 'ASSESS_USER', '考核用户', 'SSO 默认角色，填报与查看', '4', '1', '2026-07-03 09:30:15', '2026-07-03 09:30:15', '0');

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
) ENGINE=InnoDB AUTO_INCREMENT=274 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色权限关联';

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
INSERT INTO `sys_role_permission` VALUES ('273', '4', '40');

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
  `external_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '统一身份认证用户ID',
  `auth_source` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT 'LOCAL' COMMENT 'LOCAL/OAUTH2',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除: 0否 1是',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  UNIQUE KEY `uk_external_id` (`external_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统用户';

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES ('1', 'admin', '$2a$10$IE0rQQEmccFYgTLVXnTwB.s2bSBBoues7EFQN3wOqn1wma8pNWG1K', '管理员', '13753147381', '13200001111@162.com', '1', '管理员', '山西省行政审批服务管理局', '1', '2026-07-06 17:37:12', '1', 'OAUTH2', '2026-05-28 10:02:42', '2026-07-06 17:37:12', '0');
INSERT INTO `sys_user` VALUES ('2', 'assess', '$2a$10$PYjwIF3LDH9/VAVTka1OneJixvnU0e9pEGJoDKmwKiga12Pcir7Oq', '平台管理员', null, null, '1', '管理员', '考核办', '1', '2026-06-18 15:46:10', null, 'LOCAL', '2026-05-28 10:02:42', '2026-06-18 15:46:10', '0');
INSERT INTO `sys_user` VALUES ('3', 'dept1', '$2a$10$jSNlalGrWqpo9J3rQvSENOAzKKT3WUknG4Ot7uD4MoJgn.hMOe7he', '部门管理员', null, null, '1', '科长', '高新区', '1', '2026-06-03 15:14:00', null, 'LOCAL', '2026-05-28 10:02:42', '2026-05-28 10:02:42', '0');
INSERT INTO `sys_user` VALUES ('4', 'shswb_gly', '$2a$10$fw5iHqkDiWwxG6h/ONeCD.fuiHYKoJubL6bGR9wtAdRmdKU3kbSrW', '社会事务部_管理员', '13922221111', '13922221111@163.com', '2', '', '社会事务部', '1', null, null, 'LOCAL', '2026-05-29 16:37:47', '2026-05-29 16:37:47', '0');
INSERT INTO `sys_user` VALUES ('5', 'cszh', '$2a$10$979h.u0/huEt/Hth2C93VODfNqaacwAVteS/2nFtpClouougDNKf.', '测试账号', '13922221111', '13922221111@163.com', '2', '科长', '社会事务部', '1', null, null, 'LOCAL', '2026-06-03 09:39:28', '2026-06-03 09:40:04', '1');
INSERT INTO `sys_user` VALUES ('6', 'tjj_gly', '$2a$10$VOW2/Qspa7ZFPewjvD9GjO3UH935JU.jgfYSQ8tougBFjblVDzqw2', '统计局_管理员', '', '', '13', '', '统计局', '1', '2026-06-18 09:55:59', null, 'LOCAL', '2026-06-03 15:31:33', '2026-06-03 15:31:33', '0');
INSERT INTO `sys_user` VALUES ('7', 'ybj_gly', '$2a$10$uAwcBTON0B7JLWtbb5eCau8wdHgIVzVArqIWIpjY4BbY7ywO9zmQy', '医保局_管理员', '', '', '9', '', '医保局', '1', '2026-06-17 15:17:08', null, 'LOCAL', '2026-06-03 15:31:59', '2026-06-03 15:31:59', '0');
INSERT INTO `sys_user` VALUES ('8', 'yjg_gly', '$2a$10$IdYBma9fe.G2jmSCjz3n.uYiDcycw3KKosL1N0VJes1g3UruZT/SK', 'yjg_gly', '13422225555', '', '14', '', '太原市数据局', '1', '2026-07-06 17:42:56', '24c7f3637fd1424585e9ce29cbc45ad2', 'OAUTH2', '2026-06-15 10:32:59', '2026-07-06 17:42:56', '0');
INSERT INTO `sys_user` VALUES ('9', 'khpg_ceshi', '$2a$10$2AmKxOvwe.wuPMHFzDo7XuddK0BAD03veewmnphJFmtaDBiTOPkKC', 'KHPG测试', '13211115555', null, null, null, '太原市数据局', '1', '2026-07-06 17:25:05', 'b42257f514cb461fa687378f8e14bef5', 'OAUTH2', '2026-07-06 17:25:05', '2026-07-06 17:25:05', '0');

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
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户角色关联';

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
INSERT INTO `sys_user_role` VALUES ('19', '9', '4');
