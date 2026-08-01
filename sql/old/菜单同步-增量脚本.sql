-- 将 sys_permission 路由与前端 MainLayout / router 对齐（可重复执行）
-- 推荐：在「菜单管理」页面点击「同步系统菜单」，或执行本脚本

-- 删除废弃菜单的角色关联
DELETE rp FROM sys_role_permission rp
INNER JOIN sys_permission p ON rp.permission_id = p.id
WHERE p.perm_code IN (
  'publish', 'publish:notice', 'publish:announce',
  'assess:fill', 'assess:audit', 'assess:target', 'assess:subject',
  'fill:region', 'fill:dept-single', 'fill:dept-composite', 'fill:post',
  'audit:region', 'audit:dept-single', 'audit:dept-composite', 'audit:post',
  'system:indicator-l1', 'system:indicator-l2', 'system:target', 'system:subject',
  'system:content', 'system:period'
);

DELETE FROM sys_permission WHERE perm_code IN (
  'publish', 'publish:notice', 'publish:announce',
  'assess:fill', 'assess:audit', 'assess:target', 'assess:subject',
  'fill:region', 'fill:dept-single', 'fill:dept-composite', 'fill:post',
  'audit:region', 'audit:dept-single', 'audit:dept-composite', 'audit:post',
  'system:indicator-l1', 'system:indicator-l2', 'system:target', 'system:subject',
  'system:content', 'system:period'
);

-- 根级与目录（通过 perm_code 更新/插入，需配合后端 sync API 或手工维护 id）
UPDATE sys_permission SET perm_name='首页', perm_type='MENU', path='/dashboard', sort_order=1, status=1 WHERE perm_code='dashboard';

INSERT INTO sys_permission (parent_id, perm_code, perm_name, perm_type, path, sort_order, status)
SELECT 0, 'notices', '通知公告', 'MENU', '/notices', 2, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code='notices');

INSERT INTO sys_permission (parent_id, perm_code, perm_name, perm_type, path, sort_order, status)
SELECT 0, 'assess-mgmt', '考核管理', 'DIR', '#', 3, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code='assess-mgmt');

UPDATE sys_permission SET parent_id=(SELECT id FROM (SELECT id FROM sys_permission WHERE perm_code='assess-mgmt') t),
  perm_name='考核周期', perm_type='MENU', path='/periods', sort_order=1, status=1
WHERE perm_code IN ('assess:period', 'system:period');

UPDATE sys_permission SET parent_id=(SELECT id FROM (SELECT id FROM sys_permission WHERE perm_code='assess-mgmt') t),
  perm_name='考核指标', perm_type='MENU', path='/indicators', sort_order=2, status=1
WHERE perm_code='system:indicator';

UPDATE sys_permission SET parent_id=(SELECT id FROM (SELECT id FROM sys_permission WHERE perm_code='assess-mgmt') t),
  perm_name='考核任务', perm_type='MENU', path='/tasks', sort_order=3, status=1
WHERE perm_code='assess:task';

UPDATE sys_permission SET perm_name='考核信息填报', perm_type='DIR', path='#', sort_order=4, status=1 WHERE perm_code='fill';
UPDATE sys_permission SET perm_name='待填报', perm_type='MENU', path='/fill/pending', sort_order=1, status=1 WHERE perm_code='fill:pending';
UPDATE sys_permission SET perm_name='已填报', perm_type='MENU', path='/fill/done', sort_order=2, status=1 WHERE perm_code='fill:done';

INSERT INTO sys_permission (parent_id, perm_code, perm_name, perm_type, path, sort_order, status)
SELECT 0, 'fill:pending', '待填报', 'MENU', '/fill/pending', 1, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code='fill:pending');

INSERT INTO sys_permission (parent_id, perm_code, perm_name, perm_type, path, sort_order, status)
SELECT 0, 'fill:done', '已填报', 'MENU', '/fill/done', 2, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code='fill:done');

UPDATE sys_permission SET parent_id=(SELECT id FROM (SELECT id FROM sys_permission WHERE perm_code='fill') t)
WHERE perm_code IN ('fill:pending', 'fill:done');

UPDATE sys_permission SET perm_name='考核信息审核', perm_type='DIR', path='#', sort_order=5, status=1 WHERE perm_code='audit';
UPDATE sys_permission SET perm_name='待审核', path='/audit/pending', sort_order=1, status=1 WHERE perm_code='audit:pending';
UPDATE sys_permission SET perm_name='已审核', path='/audit/done', sort_order=2, status=1 WHERE perm_code='audit:done';

INSERT INTO sys_permission (parent_id, perm_code, perm_name, perm_type, path, sort_order, status)
SELECT 0, 'audit:pending', '待审核', 'MENU', '/audit/pending', 1, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code='audit:pending');

INSERT INTO sys_permission (parent_id, perm_code, perm_name, perm_type, path, sort_order, status)
SELECT 0, 'audit:done', '已审核', 'MENU', '/audit/done', 2, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code='audit:done');

UPDATE sys_permission SET parent_id=(SELECT id FROM (SELECT id FROM sys_permission WHERE perm_code='audit') t)
WHERE perm_code IN ('audit:pending', 'audit:done');

UPDATE sys_permission SET perm_name='考核结果', perm_type='MENU', path='/assessment-results', sort_order=6, status=1
WHERE perm_code='assess:result';

INSERT INTO sys_permission (parent_id, perm_code, perm_name, perm_type, path, sort_order, status)
SELECT 0, 'assess:result', '考核结果', 'MENU', '/assessment-results', 6, 1 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code='assess:result');
