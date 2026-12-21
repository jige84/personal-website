# CHG-011-home-cta-flagship 发布记录

日期：2026-12-21
发布批准人：项目负责人
批准依据：负责人指示「提交推送并发布」。独立验收结论为有条件通过，无阻塞项。

## 部署位置

- 公开站点：`https://douyacai.cn`
- 服务器：阿里云轻量应用服务器 `Ubuntu-duwg`，公网 `8.219.52.93`
- 站点根目录：`/var/www/ren-personal`
- Nginx 站点：`/etc/nginx/sites-available/ren-personal`（本次未改）

## 部署方式

1. 本地 `npm test`、`npx astro check`、`npm run build`
2. 提交 `dc4c5a5` 并推送到 `origin/main`
3. 服务器备份：`/var/www/ren-personal.bak-20261221-chg011`
4. 只替换 `/var/www/ren-personal` 中的静态文件
5. 未改 Nginx、HTTPS 证书，也未改同机 `https://douyacai.xin` 与 `https://tutor.douyacai.xin`

## 发布前核对

- `npm test`：29 项通过
- `npx astro check`：0 error / 0 warning / 0 hint
- `npm run build`：86 页
- 线上发布前：`https://douyacai.cn/` 返回 200，`Last-Modified: Mon, 21 Dec 2026 01:50:20 GMT`，首页仍含 `nav-cta`、`home-hero__actions`、「查看作品」、「查看血透室管理系统」、「主打项目」
- 同机发布前：`https://douyacai.xin/` 返回 200；`https://tutor.douyacai.xin/` 返回 307 到 `/login?next=%2F`
- Nginx 配置时间：`ren-personal` 为 `2026-12-19 16:55:01`，`studyguard` 为 `2026-12-08 09:35:12`

## 回滚

见 `rollback.md`。若需立刻回到发布前页面，可把 `/var/www/ren-personal.bak-20261221-chg011` 拷回 `/var/www/ren-personal`。

## 上线后观测

- `https://douyacai.cn/`、`/medical/`、`/aigc/`、`/apps/`、`/en/`、`/about/`、`/contact/`、`/apps/hemodialysis-management-system/`、`/en/apps/` 均返回 200
- 首页 `Last-Modified: Mon, 21 Dec 2026 02:24:12 GMT`
- 中文首页含「自研系统」「AI 生成内容」「查看产品案例」，不含「查看作品」「查看血透室管理系统」「主打项目」、`nav-cta`
- 英文首页含 `Self-built system`、`AI-generated content`、`Read the case study`，不含 `View works`、`Flagship project`
- `/apps/` 血透卡片含「AI 生成内容」「查看产品案例」，不含「主打项目」
- 浏览器打开首页：页眉保留导航，首屏无行动按钮，血透卡片为「自研系统」
- 同机发布后：`https://douyacai.xin/` 仍返回 200；`https://tutor.douyacai.xin/` 仍返回 307 到 `/login?next=%2F`
- 发布后 Nginx 配置时间未变
