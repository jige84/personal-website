# CHG-011-home-cta-flagship 发布记录

日期：2026-12-21
发布批准人：项目负责人
批准依据：负责人指示「提交推送并发布」。独立验收结论为有条件通过，无阻塞项。

## 部署位置

- 公开站点：`https://douyacai.cn`
- 服务器：阿里云轻量应用服务器 `Ubuntu-duwg`，公网 `8.219.52.93`
- 站点根目录：`/var/www/ren-personal`
- Nginx 站点：`/etc/nginx/sites-available/ren-personal`（本次不改）

## 部署方式

1. 本地 `npm test`、`npx astro check`、`npm run build`
2. 在服务器备份当前 `/var/www/ren-personal`
3. 只替换 `/var/www/ren-personal` 中的静态文件
4. 不改 Nginx、HTTPS 证书，也不改同机 `https://douyacai.xin` 与 `https://tutor.douyacai.xin`

## 发布前核对

- `npm test`：29 项通过
- `npx astro check`：0 error / 0 warning / 0 hint
- `npm run build`：86 页
- 线上发布前：`https://douyacai.cn/` 返回 200，`Last-Modified: Mon, 21 Dec 2026 01:50:20 GMT`，首页仍含 `nav-cta`、`home-hero__actions`、「查看作品」、「查看血透室管理系统」、「主打项目」
- 同机发布前：`https://douyacai.xin/` 返回 200；`https://tutor.douyacai.xin/` 返回 307 到 `/login?next=%2F`

## 回滚

见 `rollback.md`。服务器备份目录在实际上线后写入本节。

## 上线后观测

待部署完成后补记关键路径、首页文案和同机站点状态。
