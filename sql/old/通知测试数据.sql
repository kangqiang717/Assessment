-- =============================================================================
-- 通知模块测试数据（在已初始化库上增量执行）
-- 用法: mysql -u root -p assessment_db < 通知测试数据.sql
-- =============================================================================

USE `assessment_db`;

-- 清除同编码旧数据（可重复执行）
DELETE FROM `assess_notice_user` WHERE `notice_id` IN (
  SELECT `id` FROM `assess_notice` WHERE `notice_code` IN (
    'NT20260601001','NT20260615002','NT20260702003','NT20260710004','NT20260720005','NT20260720006'
  )
);
DELETE FROM `assess_notice` WHERE `notice_code` IN (
  'NT20260601001','NT20260615002','NT20260702003','NT20260710004','NT20260720005','NT20260720006'
);

INSERT INTO `assess_notice` (`notice_code`, `title`, `content`, `notice_type`, `biz_type`, `biz_id`, `target_type`, `target_ids`, `send_status`, `sent_at`, `created_by`) VALUES
('NT20260601001', '2026年上半年考核填报提醒', '请各责任单位于2026年7月15日前完成上半年数据共享交换考核填报，逾期将影响综合评分。', 'TODO', 'FILL', NULL, 'ROLE', '3', 'SENT', '2026-06-01 09:00:00', 2),
('NT20260615002', '考核填报待审核通知', '街道一区域评价填报已提交，请审核人员及时处理。', 'TODO', 'AUDIT', 1, 'ROLE', '4', 'SENT', '2026-07-01 14:30:00', 2),
('NT20260702003', '2026年上半年考核结果发布', '2026年上半年数据共享交换考核结果已发布，请登录系统查看本部门排名与得分明细。', 'RESULT', 'RESULT', NULL, 'ALL', NULL, 'SENT', '2026-07-02 09:00:00', 2),
('NT20260710004', '数据交换及时性专项提醒', '近期部分部门数据更新滞后，请加强日常数据共享交换及时性管理。', 'REMIND', NULL, NULL, 'ROLE', '2,3', 'SENT', '2026-07-10 08:00:00', 2),
('NT20260720005', '下半年考核准备工作通知', '下半年考核周期即将启动，请提前核对考核主体与指标配置。（草稿，待发送）', 'CUSTOM', NULL, NULL, 'ALL', NULL, 'DRAFT', NULL, 2),
('NT20260720006', '网格巡查员岗位评价提醒', '请完成所属网格巡查员岗位评价相关数据核对。（草稿）', 'TODO', 'FILL', NULL, 'USER', '3', 'DRAFT', NULL, 2);

INSERT INTO `assess_notice_user` (`notice_id`, `user_id`, `read_flag`, `read_at`)
SELECT n.id, u.user_id, u.read_flag, u.read_at FROM `assess_notice` n
JOIN (
  SELECT 'NT20260601001' AS code, 3 AS user_id, 1 AS read_flag, '2026-06-01 10:00:00' AS read_at
  UNION ALL SELECT 'NT20260615002', 4, 0, NULL
  UNION ALL SELECT 'NT20260702003', 1, 1, '2026-07-02 10:00:00'
  UNION ALL SELECT 'NT20260702003', 2, 1, '2026-07-02 10:05:00'
  UNION ALL SELECT 'NT20260702003', 3, 0, NULL
  UNION ALL SELECT 'NT20260710004', 2, 1, '2026-07-10 09:00:00'
) u ON n.notice_code = u.code;
