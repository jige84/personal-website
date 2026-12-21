# CHG-010-mobile-pages 测试报告

日期：2026-12-21

## 自动化

- `npm test`：29 项通过
- `npx astro check`：0 error / 0 warning
- `npm run build`：成功，86 页

## 人工路径

预览地址：`http://127.0.0.1:4326/`

- `/medical/` 390：筛选 184px，首张作品可见；分类筛选后件数从 24 变为 9
- `/medical/ada-easd-2026-dm-notes/` 390：发布日期与受众并排，出处框去嵌套
- `/contact/` 360 与 390：邮箱单行完整显示，复制与 GitHub 通栏，二维码可见
- `/en/contact/` 390：无横向滚动
- 1440 宽回归：列表侧栏 240px；详情侧栏 sticky、内边距 22px；联系卡片内边距 48px 28px，GitHub 按钮宽 112.89px

## 线上

- 尚未部署。SSH 仍不可用，未上传站点文件，未动 Nginx
