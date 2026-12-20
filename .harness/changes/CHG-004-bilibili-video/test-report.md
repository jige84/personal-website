# CHG-004-bilibili-video 测试报告

日期：2026-12-19

## 自动化

- `npm test`：15 项通过
- `npx astro check`：0 error
- `npm run build`：成功

## 人工路径

- 未填 BV 号时，`/medical/dialysis-fluid-education/` 点击封面后仍播放本地 MP4
- 临时填入 BV 号和平台链接后，中英文详情页出现 B 站播放器、在 B 站打开、抖音/小红书跳转
- 核验后已恢复作品原稿，测试 BV 号未留在仓库
- 管理端编辑页出现 BV 号、抖音链接、小红书链接
- 非法 BV 号保存返回 400；未登录访问 `/api/works` 返回 401

证据见 `evidence/`。
