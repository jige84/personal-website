# CHG-011-home-cta-flagship 回滚

| 字段 | 内容 |
| --- | --- |
| 触发条件 | 首页或页眉缺少必要入口，血透卡片无法阅读，或应用列表无法进入血透案例 |
| 回滚方法 | Git 恢复 `src/views/HomeView.astro`、`src/layouts/BaseLayout.astro`、`src/components/HemodialysisFeature.astro`、`src/components/WorkCard.astro`、`src/i18n/ui.ts`、`src/utils/hemodialysisShowcase.ts`、`src/styles/global.css`、`src/styles/home.css`、`src/styles/mobile/home.css` 与 `.harness/wiki/业务模型.md` 中本变更相关句子，重新构建并发布；或把服务器备份 `/var/www/ren-personal.bak-20261221-chg011` 拷回 `/var/www/ren-personal` |
| 验证方式 | `/`、`/en/`、`/apps/` 可打开；页眉导航可用；血透案例页可打开 |
| 最近验证日期 | 2026-12-21 |
