# CHG-002-content-and-resume 测试报告

日期：2026-12-19

## 自动化

- `npm test`：5 项通过
- `npx astro check`：0 error
- `npm run build`：80 页成功

## 人工路径

- 负责人目视验收通过
- 首页、关于我、简历页已换成新证件照
- `/favicon.ico` 返回 200
- 占位 PDF 已移除，对应公开路径 404
- 公开 HTML 未检出医院名称、电话与旧品牌名

证据见 `evidence/`。
