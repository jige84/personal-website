# CHG-009-mobile-home 回滚

| 字段 | 内容 |
| --- | --- |
| 触发条件 | 手机首页无法阅读标题或按钮，或桌面首页布局被移动端样式改坏 |
| 回滚步骤 | 用 Git 恢复 `BaseLayout`、首页视图、动效脚本、样式和血透卡片组件；只删除 `src/styles/mobile/shell.css` 与 `src/styles/mobile/home.css`，保留 CHG-010 的 `pages.css`；重新构建公开站 |
| 验证方式 | `/` 与 `/en/` 仍可打开；桌面首屏仍是全幅轮播；手机标题完整可见 |
| 最近验证日期 | 2026-12-21 |
