# 账号说明

## 应急地址登录（本地）

- 地址：`http://服务器:18081/assessment/#/admin-login`（本地开发如 `http://127.0.0.1:18081/assessment/#/admin-login`）
- 超级管理员：`admin` / `Qaz@123#`
- 条件：用户须具备 `SYSTEM_ADMIN` 角色；后端 `local-login-enabled: true`

## 统一身份认证登录（SSO）

- 入口：系统首页未登录会跳转 IdP，或应急页点击「统一身份认证登录」
- 账号密码：**由统一身份认证平台发放**，本系统不保存、也无法提供 IdP 侧密码
- 本系统权限：SSO 用户首次登录默认角色一般为 `ASSESS_USER`；若需超级管理员，在本系统「用户管理」中为其分配 `SYSTEM_ADMIN`
- 若 IdP 账号与本地 `admin` 同名（loginName=`admin`），会关联已有本地管理员账号及其角色

其他演示账号（本地密码均为 `Qaz@123#`，OAuth2 开启时普通用户需走 SSO）：
- 平台管理员：`assess`
- 部门相关账号以库中 `sys_user` 为准
