-- ============================================================
-- 回滚脚本
-- 功能名称：{功能名称}
-- 创建日期：{YYYY-MM-DD}
-- 负责人：{姓名}
-- 描述：回滚 db-migrations.sql 中的所有变更
-- ============================================================

-- 注意：回滚脚本的执行顺序应与迁移脚本相反（后添加的先回滚）

-- 1. 回滚数据迁移（如有）
-- UPDATE existing_table SET new_column = '' WHERE condition;

-- 2. 删除索引
-- DROP INDEX idx_table_field ON existing_table;

-- 3. 删除新增字段
-- ALTER TABLE existing_table DROP COLUMN new_column;

-- 4. 删除新增表
-- DROP TABLE IF EXISTS new_table;
