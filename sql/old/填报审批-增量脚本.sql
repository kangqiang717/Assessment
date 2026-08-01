-- 填报/审批演示数据：考核任务实例 + 待填报/待审核样例
USE `assessment_db`;

-- 部门综合（已有 1、2）补充单一指标、岗位、区域待办
INSERT IGNORE INTO `assess_task` (`id`, `task_code`, `period_id`, `eval_type`, `subject_id`, `model_id`, `assignee_id`, `task_status`, `due_date`, `created_by`) VALUES
(4, 'TASK2026H1_DEPT_10_S', 101, 'DEPT_SINGLE',   10, 3, 3, 'PENDING', '2026-07-15', 2),
(5, 'TASK2026H1_DEPT_11_S', 101, 'DEPT_SINGLE',   11, 3, 3, 'PENDING', '2026-07-15', 2),
(6, 'TASK2026H1_POST_20',   101, 'POST',          20, 3, 3, 'PENDING', '2026-07-15', 2),
(7, 'TASK2026H1_REG_10',    101, 'REGION',        10, 1, 3, 'PENDING', '2026-07-15', 2);

-- 待审核：部门综合住建局
INSERT IGNORE INTO `assess_fill` (`id`, `fill_code`, `task_id`, `period_id`, `eval_type`, `subject_id`, `fill_status`, `total_score`, `submitter_id`, `submitted_at`, `created_by`, `remark`) VALUES
(2, 'FILL2026H1_002', 1, 101, 'DEPT_COMPOSITE', 10, 'SUBMITTED', 75.50, 3, '2026-07-10 15:00:00', 3, '住建局上半年填报');

INSERT IGNORE INTO `assess_fill_detail` (`fill_id`, `indicator_id`, `indicator_type`, `auto_value`, `fill_value`, `score`) VALUES
(2, 1, 'A', 120.0000, 120.0000, 20.00),
(2, 2, 'A', 108.0000, 108.0000, 25.50),
(2, 3, 'A', 90.0000, 90.0000, 30.00);

-- 草稿：公安局部门综合
INSERT IGNORE INTO `assess_fill` (`id`, `fill_code`, `task_id`, `period_id`, `eval_type`, `subject_id`, `fill_status`, `total_score`, `created_by`, `remark`) VALUES
(3, 'FILL2026H1_003', 2, 101, 'DEPT_COMPOSITE', 11, 'DRAFT', 0.00, 3, '草稿中');

INSERT IGNORE INTO `assess_fill_detail` (`fill_id`, `indicator_id`, `indicator_type`, `auto_value`, `fill_value`, `score`) VALUES
(3, 1, 'A', 80.0000, 80.0000, 0),
(3, 2, 'A', 64.0000, 64.0000, 0),
(3, 3, 'A', 80.0000, 80.0000, 0);

UPDATE `assess_task` SET `task_status` = 'IN_PROGRESS' WHERE `id` = 1;
UPDATE `assess_task` SET `task_status` = 'IN_PROGRESS' WHERE `id` = 2;

-- 菜单权限（填报/审批子模块，可选）
INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(30, 0, 'fill', '考核信息填报', 'DIR', NULL, 5, 1),
(31, 30, 'fill:region', '业务系统评价填报', 'MENU', '/fill/region', 1, 1),
(32, 30, 'fill:dept-single', '单一指标填报', 'MENU', '/fill/dept-single', 2, 1),
(33, 30, 'fill:dept-composite', '综合指标填报', 'MENU', '/fill/dept-composite', 3, 1),
(34, 30, 'fill:post', '岗位评价填报', 'MENU', '/fill/post', 4, 1),
(35, 0, 'audit', '考核信息审核', 'DIR', NULL, 6, 1),
(36, 35, 'audit:region', '业务系统评价审核', 'MENU', '/audit/region', 1, 1),
(37, 35, 'audit:dept-single', '单一指标审核', 'MENU', '/audit/dept-single', 2, 1),
(38, 35, 'audit:dept-composite', '综合指标审核', 'MENU', '/audit/dept-composite', 3, 1),
(39, 35, 'audit:post', '岗位评价审核', 'MENU', '/audit/post', 4, 1);

INSERT IGNORE INTO `sys_role_permission` (`role_id`, `permission_id`) VALUES
(3, 30), (3, 31), (3, 32), (3, 33), (3, 34),
(2, 35), (2, 36), (2, 37), (2, 38), (2, 39);
