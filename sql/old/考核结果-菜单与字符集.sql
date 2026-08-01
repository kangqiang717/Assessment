-- 考核结果菜单 + 排序规则批量修改说明
USE `assessment_db`;

INSERT IGNORE INTO `sys_permission` (`id`, `parent_id`, `perm_code`, `perm_name`, `perm_type`, `path`, `sort_order`, `status`) VALUES
(27, 0, 'assessment-results', '考核结果', 'MENU', '/assessment-results', 45, 1);

-- ============================================================
-- 批量将库/表/列排序规则改为 utf8mb4_general_ci（按需执行）
-- 注意：执行前请备份数据库；大表 ALTER 可能耗时较长
-- ============================================================

-- 1) 修改数据库默认排序规则
-- ALTER DATABASE `assessment_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

-- 2) 生成所有表的 ALTER 语句（在 MySQL 客户端执行后复制结果再执行）
-- SELECT CONCAT('ALTER TABLE `', TABLE_NAME, '` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;')
-- FROM information_schema.TABLES
-- WHERE TABLE_SCHEMA = 'assessment_db' AND TABLE_TYPE = 'BASE TABLE';

-- 3) SQL 脚本乱码预防（新建/导出脚本时）
--    - 文件保存为 UTF-8（无 BOM）
--    - 客户端连接：mysql --default-character-set=utf8mb4
--    - 或在 my.ini / my.cnf 中设置：
--      [client]
--      default-character-set=utf8mb4
--      [mysql]
--      default-character-set=utf8mb4
--    - 执行脚本：mysql -uroot -p --default-character-set=utf8mb4 assessment_db < script.sql
