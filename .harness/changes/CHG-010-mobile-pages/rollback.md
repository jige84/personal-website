# CHG-010-mobile-pages 回滚

| 字段 | 内容 |
| --- | --- |
| 触发条件 | 手机列表无法筛选、详情或联系页错位，或桌面布局被移动端样式波及 |
| 回滚方法 | 删除 `src/styles/mobile/pages.css`，从 `BaseLayout` 去掉对应引入，Git 恢复 `WorkFilters.astro`，重新构建并发布 |
| 验证方式 | `/medical/`、`/aigc/`、`/apps/`、任一详情页、`/contact/` 可打开，筛选可用，桌面侧栏正常 |
| 最近验证日期 | 2026-12-21 |
