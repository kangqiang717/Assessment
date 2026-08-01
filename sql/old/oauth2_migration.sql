-- OAuth2 / 统一身份认证集成
-- sys_user 扩展字段
ALTER TABLE sys_user
  ADD COLUMN external_id VARCHAR(64) NULL COMMENT '统一身份认证用户ID' AFTER last_login_at,
  ADD COLUMN auth_source VARCHAR(20) DEFAULT 'LOCAL' COMMENT 'LOCAL/OAUTH2' AFTER external_id;

ALTER TABLE sys_user ADD UNIQUE KEY uk_external_id (external_id);

-- 考核普通用户角色（SSO 首次登录默认角色）
INSERT INTO sys_role (role_code, role_name, description, sort_order, status, created_at, updated_at, deleted)
SELECT 'ASSESS_USER', '考核用户', 'SSO 默认角色，填报与查看', 4, 1, NOW(), NOW(), 0
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_role WHERE role_code = 'ASSESS_USER' AND deleted = 0);

-- 菜单权限：首页、通知公告、考核填报（待填报/已填报）
INSERT INTO sys_role_permission (role_id, permission_id)
SELECT r.id, p.id
FROM sys_role r
CROSS JOIN sys_permission p
WHERE r.role_code = 'ASSESS_USER' AND r.deleted = 0
  AND p.deleted = 0
  AND p.perm_code IN ('dashboard', 'notices', 'fill:pending', 'fill:done')
  AND NOT EXISTS (
    SELECT 1 FROM sys_role_permission rp
    WHERE rp.role_id = r.id AND rp.permission_id = p.id
  );
