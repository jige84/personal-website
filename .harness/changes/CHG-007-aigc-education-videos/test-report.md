# CHG-007-aigc-education-videos 测试报告

日期：2026-12-20

## 自动化

- `npm test`：28 项通过
- `npx astro check`：0 error
- `npm run build`：成功，86 页

## 人工路径

- `/aigc/` 展示宣教视频栏和 4 个播放窗口
- 点击封面后加载对应 BV 号的 B 站播放器
- `/medical/` 只保留 24 件文字作品，搜索视频标题无结果
- 旧地址 `/medical/dialysis-fluid-education/` 转到 `/aigc/dialysis-fluid-education/`
- `/en/aigc/` 与 `/en/medical/` 同步上述分类
- 首页医学入口 24 件、AIGC 入口 6 件

证据见 `evidence/`。
