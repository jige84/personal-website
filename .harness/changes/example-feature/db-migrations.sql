-- ============================================================
-- 数据库迁移脚本
-- 功能名称：{功能名称}
-- 创建日期：{YYYY-MM-DD}
-- 负责人：{姓名}
-- 描述：{变更描述}
-- ============================================================

-- 1. 新增表
-- CREATE TABLE IF NOT EXISTS new_table (
--     id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
--     -- 其他字段...
--     PRIMARY KEY (id)
-- ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='{表描述}';

-- 2. 修改现有表
-- ALTER TABLE existing_table ADD COLUMN new_column VARCHAR(64) NOT NULL DEFAULT '' COMMENT '{字段描述}';

-- 3. 新增索引
-- CREATE INDEX idx_table_field ON existing_table (field_name);

-- 4. 数据迁移（如有）
-- UPDATE existing_table SET new_column = old_column WHERE condition;
