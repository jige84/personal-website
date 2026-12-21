# CHG-010-mobile-pages 代码评审

日期：2026-12-21
评审人 / 评审角色：独立代码评审
评审范围：`CHG-010-mobile-pages` 当前源码与相对 `HEAD`（`948c4097cb55192d4468e75eac88690475ea804e`）的差异。文件包括 `src/styles/mobile/pages.css`、`src/layouts/BaseLayout.astro`、`src/components/WorkFilters.astro`、`src/views/ContactView.astro`，以及本变更的 `rollback.md`。本变更叠在 `CHG-009-mobile-home` 引入的手机页眉之上。本次评审针对当前代码，不改写历史验收记录。

角色说明：本角色只写入本文件，未改业务代码、`summary.md`、`test-report.md`、`acceptance.md`、`rollback.md`、`change.json`、`index.json`、wiki 或 `evidence/`。未提交 Git，未部署，未连接生产服务器。评审结论与验收结论分开。历史 `acceptance.md` 仍记录「有条件通过」，那是验收当时的记录，不作为本次评审对当前代码的结论。

## 四问

1. 手机样式是否仍独立？是。列表、详情、关于、联系的手机规则都在 `src/styles/mobile/pages.css` 的 `max-width` 媒体查询内。`src/styles/pages.css` 原文件未改。`src/layouts/BaseLayout.astro` 第 7 行最后引入 `pages.css`。
2. 手机列表、详情、联系是否还能用？本地 390 宽下 `/medical/` 与 `/aigc/` 筛选高度 183.59，第一件作品在首屏内；详情页发布日期与受众并排；联系页邮箱完整单行显示，复制按钮和 `mailto` 仍指向完整邮箱。
3. 桌面是否受影响？1440 宽 `/medical/` 仍为 `240px 912px`，筛选内边距 16px；详情侧栏 `sticky`、内边距 22px；联系卡片内边距 `48px 28px`，GitHub 按钮宽 112.89。
4. 有没有改播放、下载、筛选脚本或作品内容？没有。`WorkFilters.astro` 只给搜索框增加 `placeholder`。`ContactView.astro` 只改邮箱展示拆分，复制仍读取 `data-copy-email`。

## 对上次验收指出问题的复核

上次验收对本变更记为有条件通过，残余多为建议级。本次按当前源码复核其中与代码直接相关的项，并核对该变更依赖的回滚交叉风险。

1. 真机联系页邮箱末字母单独折行：当前代码已处理。`src/views/ContactView.astro` 第 11–13、26–28 行把邮箱拆成局部名、`@`、`<wbr>` 和域名。`src/styles/mobile/pages.css` 第 299–303 行将 `.contact-mail` 设为 `overflow-wrap: break-word`、`word-break: normal`。本地 360 与 390 宽下，可见文本和选区文本都是 `ren15630076500@163.com`，高度分别为 21 与 23，按单行显示。`mailto:ren15630076500@163.com` 仍完整。复制按钮的 `data-copy-email` 仍是完整邮箱，脚本第 66–75 行继续读取该属性，不读取拆分后的可见节点。本次自动化环境未能完成剪贴板读写，因此没有看到「已复制」文案；属性与链接本身未被 `wbr` 改写。
2. 列表筛选、详情并排、桌面侧栏：本地复测仍成立。`/medical/` 390 宽筛选高度 183.59，首张作品 top 473.63；`/aigc/` 390 宽筛选高度 183.59，首条视频 top 535.97。`/medical/ada-easd-2026-dm-notes/` 390 宽下发布日期 x=31、受众 x=203，y 均为 315.28；出处框背景透明，只保留顶部分割线。1440 宽详情侧栏仍为 sticky。
3. 与 CHG-009 回滚的交叉风险：当前 CHG-009 的 `rollback.md` 与 `evidence/rollback-check.txt` 已改为只删除 `shell.css` 与 `home.css`。本变更自己的 `rollback.md` 只删除 `pages.css`、去掉对应引入并恢复 `WorkFilters.astro`。按当前回滚材料，CHG-009 回滚不会删除本变更的 `pages.css`。

`ContactView.astro` 的邮箱拆分是当前工作区里与本变更联系页相关的实现，纳入本次复核。搜索占位符仍为「搜索作品」。

## 发现清单

无阻塞项。按四问门禁与噪声控制，未写入无法定位、非本次引入、仅属风格偏好或后果说不清的条目。关于页两段近义介绍属于既有文案，本次样式变更未改这段内容，不列入本变更发现。

- 🔴 必须修改：无
- 🟡 建议确认：无
- 🟢 可选：无

## 安全性审查

本变更是公开静态页的移动端样式和搜索占位符调整，未新增接口、鉴权、依赖或患者数据流。独立抽查当前改动文件，未发现硬编码密钥。

四类安全证据均存在，本次未改写：

- `.harness/changes/CHG-010-mobile-pages/evidence/security/secrets-scan.txt`
- `.harness/changes/CHG-010-mobile-pages/evidence/security/deps-audit.txt`
- `.harness/changes/CHG-010-mobile-pages/evidence/security/permission-matrix.md`
- `.harness/changes/CHG-010-mobile-pages/evidence/security/data-leak-check.md`

证据结论与本次抽查一致：无新增明文密钥；权限矩阵覆盖列表、详情、关于、联系、管理端写接口和视频播放；联系页继续展示原有公开邮箱、GitHub 与微信二维码，未新增敏感输出。依赖审计沿用既有 4 个 moderate 级 `css-what` 公告，本变更未改 `package.json`。无高危项。

## 自动验证命令与结果

工作目录：`E:\个人网站`。本次复跑输出未写入 `evidence/`。`npm test`、`npx astro check` 与治理检查与 CHG-009 同一次会话执行。

| 命令 | 结果 |
| --- | --- |
| `npm test` | 通过。29 项全部通过，fail 0 |
| `npx astro check` | 通过。68 files；0 errors，0 warnings，0 hints |
| `pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId CHG-010-mobile-pages -Mode local` | 通过。PASS=27 FAIL=0 SKIP=2；状态 `in_progress` |
| `npm run build` | 未在本次评审重跑。`dist/contact/index.html` 已包含 `ren15630076500@<wbr>163.com`、完整 `mailto` 和 `data-copy-email` |

本地预览：Cursor 内置浏览器未能建立标签页，改用本机 Chrome Headless，经 CDP 测量 `http://127.0.0.1:4326/`。HTTP `/medical/`、`/contact/` 返回 200。

| 项 | 结果 |
| --- | --- |
| `/medical/` 390 | 筛选高度 183.59，首张作品可见，占位符「搜索作品」，`clientWidth` 等于 `scrollWidth`，「AI 生成内容」可见 |
| `/aigc/` 390 | 筛选高度 183.59，首条视频可见，无横向滚动 |
| `/medical/ada-easd-2026-dm-notes/` 390 | 发布日期与受众并排，出处框去嵌套，无横向滚动 |
| `/contact/` 360 与 390 | 邮箱单行完整显示；复制按钮通栏、高度 44；`mailto` 与复制属性仍为完整邮箱 |
| `/en/contact/` 390 | 邮箱单行，无横向滚动 |
| 1440 回归 | 列表两列 `240px 912px`；详情侧栏 sticky、内边距 22px；联系卡片内边距 `48px 28px`，GitHub 按钮宽 112.89 |

## 结论

结论：通过

本结论只评价当前代码是否达到可评审标准。评审通过不等于验收通过。历史验收记录仍为有条件通过；是否重新验收由独立验收角色根据当前代码另行作出，本文件不能替代 `acceptance.md`。
