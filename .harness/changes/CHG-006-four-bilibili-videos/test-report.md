# CHG-006-four-bilibili-videos 测试报告

日期：2026-12-20

## 自动化

- `npm test`：27 项通过
- `npx astro check`：0 error
- `npm run build`：成功，86 页

## 人工路径

- `/medical/` 展示 4 个播放窗口及标题说明
- 点击封面后加载对应 BV 号的 B 站播放器
- 详情页仍可站内播放，并显示 AI 标识与免责声明
- `/en/medical/` 同步展示 4 条视频
- 医学列表筛选「宣教视频」后剩 4 件作品
- 首页、`/aigc/`、`/apps/` 仍可打开

证据见 `evidence/`。
