/*
Navicat MySQL Data Transfer

Source Server         : localhost
Source Server Version : 80042
Source Host           : localhost:3306
Source Database       : data_lineage

Target Server Type    : MYSQL
Target Server Version : 80042
File Encoding         : 65001

Date: 2026-05-22 10:08:06
*/

SET FOREIGN_KEY_CHECKS=0;

-- ----------------------------
-- Table structure for dl_lineage_edge
-- ----------------------------
DROP TABLE IF EXISTS `dl_lineage_edge`;
CREATE TABLE `dl_lineage_edge` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `source_db` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '源库',
  `source_table` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '源表',
  `target_db` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '目标库',
  `target_table` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '目标表',
  `remark` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_source` (`source_db`,`source_table`),
  KEY `idx_target` (`target_db`,`target_table`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='数据血缘关系';
