# CHG-008-list-sidebar-aigc-categories 测试报告

日期：2026-12-20

## 自动化

- `npm test`：29 项通过
- `npx astro check`：0 error
- `npm run build`：成功，86 页

## 人工路径

- `/aigc/` 左侧有搜索和分类按钮，右侧按宣教视频、AI 图像、角色与场景资产分区
- 点选「宣教视频」保留 4 件；点选「AI 图像」保留 1 件
- 搜索「百分之五」保留 1 件，点击封面后加载对应 BV 号的 B 站播放器
- `/medical/` 搜索在左侧边栏，24 件文字作品仍可分页
- `/apps/` 搜索也在左侧边栏
- `/en/aigc/` 同步英文分类
- 390 宽时筛选栏叠在作品区上方

证据见 `evidence/`。
