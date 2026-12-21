# CHG-011-home-cta-flagship 测试报告

日期：2026-12-21

## 自动化

- `npm test`：29 项通过
- `npx astro check`：0 error / 0 warning
- `npm run build`：成功，86 页

## 人工路径

预览地址：`http://127.0.0.1:4325/`

- `/` 390：首屏无行动按钮；血透卡片为「自研系统」，宽 334，无横向滚动
- `/` 1280：页眉无「查看作品」；血透卡片宽 1217，未超出视口
- `/en/`：无 View works / Flagship project；卡片为 Self-built system
- 构建后的 `/apps/` 不再含「主打项目」，仍保留「查看产品案例」

## 线上

- 尚未部署。未上传站点文件，未动 Nginx
