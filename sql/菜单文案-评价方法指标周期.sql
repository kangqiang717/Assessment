-- 页面文案：菜单名称「考核类型/指标/周期」→「评价方法/指标/周期」
-- 执行: mysql -u root -p assessment_db < sql/菜单文案-评价方法指标周期.sql

UPDATE sys_permission
SET perm_name = '评价周期', updated_at = NOW()
WHERE perm_code = 'assess:period' AND deleted = 0 AND perm_name = '考核周期';

UPDATE sys_permission
SET perm_name = '评价指标', updated_at = NOW()
WHERE perm_code = 'assess:indicator' AND deleted = 0 AND perm_name = '考核指标';

-- 兼容历史菜单编码
UPDATE sys_permission
SET perm_name = '评价指标', updated_at = NOW()
WHERE perm_code = 'system:indicator' AND deleted = 0 AND perm_name = '考核指标';

UPDATE sys_permission
SET perm_name = '评价周期', updated_at = NOW()
WHERE perm_code = 'system:period' AND deleted = 0 AND perm_name = '考核周期';
