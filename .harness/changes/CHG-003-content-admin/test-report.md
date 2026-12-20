# CHG-003-content-admin 测试报告

日期：2026-12-19

## 自动化

- `npm test`：9 项通过
- `npx astro check`：0 error
- `npm run build`：成功

## 人工路径

- 未登录访问 `/api/works` 返回 401
- 本机管理端可登录
- 「透析内容更换」可列出透析相关作品，并打开 `dialysis-fluid-education` 编辑页
- 「站点资料」可读取当前邮箱、GitHub、头像和简历路径
- 通过接口新建草稿、上传 PDF、再删除草稿成功；核对文件已清理

证据见 `evidence/`。
