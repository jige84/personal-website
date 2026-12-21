# CHG-011-home-cta-flagship 代码评审

日期：2026-12-21
评审人 / 评审角色：独立代码评审
评审范围：`CHG-011-home-cta-flagship` 相对基线 `HEAD`（`3e1a1d21fa2655423b5fb49a18f302dab1fd3646`）的源码差异。文件包括 `src/views/HomeView.astro`、`src/layouts/BaseLayout.astro`、`src/components/HemodialysisFeature.astro`、`src/components/WorkCard.astro`、`src/i18n/ui.ts`、`src/utils/hemodialysisShowcase.ts`、`src/styles/global.css`、`src/styles/home.css`、`src/styles/mobile/home.css`，以及 `.harness/wiki/业务模型.md` 中与本变更相关的句子。工作区另有 `README.md`、`.harness/rules/项目定制.md`、wiki 中的部署说明句子和 `.cursor/`，不纳入本变更。`index.json` 已登记本变更，档位 `strict`，状态 `in_progress`。

角色说明：宿主工具无法做文件级权限隔离。本会话从开发实现切换为独立代码评审。输入范围是上述必读材料、相对 `HEAD` 的源码 diff、本地预览 `http://127.0.0.1:4325/`、本次独立构建的 `dist/`，以及对 `https://douyacai.cn` 的只读对照。本角色只写入本文件。未改业务代码、`summary.md`、`test-report.md`、`acceptance.md`、`rollback.md`、`change.json`、`index.json`、wiki 或 `evidence/`。未提交 Git，未部署，未改 Nginx，未连接生产服务器改配置。`npm run build` 按验证要求重写了本地 `dist/` 构建产物。评审结论与验收结论分开。开发自测记录只作对照，不作为本次独立结论。

## 四问

1. 三处多余按钮是否从源码和样式里一起拿掉？是。`src/views/HomeView.astro` 第 67–75 行首屏只保留身份、标题和介绍。`src/layouts/BaseLayout.astro` 第 68–73 行页眉只保留导航和语言切换。`src/i18n/ui.ts` 已去掉 `viewWorks`。`src/styles/global.css`、`src/styles/home.css`、`src/styles/mobile/home.css` 中对应的 `.nav-cta` 与 `.home-hero__actions` 规则已删除。`src/` 内检索不到 `nav-cta`、`home-hero__actions`、`viewWorks`。
2. 血透卡片是否换成「自研系统」并重排？是。`src/utils/hemodialysisShowcase.ts` 第 12–15 行中文标签为「自研系统」，英文为 `Self-built system`。`src/components/HemodialysisFeature.astro` 第 16–34 行按栏目标题、AI 标识、作品名、说明、三项编号环节和案例入口排列。`src/content/works/hemodialysis-management-system.md` 第 15 行 `aiGenerated: true`，卡片第 20 行使用全站文案「AI 生成内容」/`AI-generated content`。
3. 应用列表是否还挂「主打项目」，案例入口是否还在？`src/components/WorkCard.astro` 第 33–35 行只保留分类和 AI 标识。第 43 行在 `flagship` 为真时仍输出「查看产品案例」/`Read the case study`。本地 `/apps/` 血透卡片可点进 `/apps/hemodialysis-management-system/`。
4. 页眉导航和 C4 标识是否还在？在。`src/layouts/BaseLayout.astro` 第 27–33、68–81 行仍提供首页、医学、AIGC、应用、关于、联系。390 宽打开菜单后上述入口都在。血透作品 `aiGenerated: true`，首页卡片和应用列表都显示 AI 标识。需求文档仍把 P-01 写成首页重点推荐案例；本次按负责人要求改的是可见标签和排版，首页仍保留该卡片和案例入口。

## 发现清单

无阻塞项。按四问门禁与噪声控制，未写入无法定位、非本次引入、仅属风格偏好或后果说不清的条目。

- 🔴 必须修改：无
- 🟡 建议确认：无
- 🟢 可选：无

1280 宽首页 `documentElement.scrollWidth` 为 1273、`clientWidth` 为 1265，`window.scrollTo(80, 0)` 后 `scrollX` 为 8。溢出节点是 `.home-contact`：`src/styles/home.css` 第 480–483 行宽度 `min(1240px, calc(100% - 48px))`、左右 padding 28px，计算样式为 `content-box`，实测矩形宽 1273。该规则在基线 `HEAD` 已存在，本变更未改 `.home-contact`。390 宽下 `src/styles/mobile/home.css` 第 150–151 行已把联系区设为 `border-box`，页面 `scrollWidth` 等于 `clientWidth`。血透卡片在 1280 宽实测 left 24、right 1241、width 1217，未超出视口。此项属存量，不列入本变更发现。

## 安全性审查

本变更是公开静态页的按钮删除、血透卡片文案与排版调整，未新增接口、鉴权、依赖或患者数据流。独立抽查上述改动文件，未发现硬编码密钥、口令或令牌，也未发现 `console.log`。

四类安全证据均存在，本次未改写：

- `.harness/changes/CHG-011-home-cta-flagship/evidence/security/secrets-scan.txt`
- `.harness/changes/CHG-011-home-cta-flagship/evidence/security/deps-audit.txt`
- `.harness/changes/CHG-011-home-cta-flagship/evidence/security/permission-matrix.md`
- `.harness/changes/CHG-011-home-cta-flagship/evidence/security/data-leak-check.md`

证据结论与本次抽查一致：改动文件无明文密钥；权限矩阵覆盖首页、页眉、应用列表、案例页、管理端写接口和视频播放；本变更未新增敏感输出。依赖审计记录既有 4 个 moderate 级 `css-what` 公告，本变更未改 `package.json`。无高危项。

## 自动验证命令与结果

工作目录：`E:\个人网站`。本次复跑输出未写入 `evidence/`。开发自测记录未当作独立结论。

| 命令 | 结果 |
| --- | --- |
| `git rev-parse HEAD` | `3e1a1d21fa2655423b5fb49a18f302dab1fd3646`，与指定基线一致 |
| `git diff HEAD --` 上述源码文件 | 10 个文件，+91 / −107。wiki 同文件另有部署说明句子，不纳入本变更 |
| `npm test` | 通过。29 项全部通过，fail 0。`tests/` 相对 `HEAD` 无改动 |
| `npx astro check` | 通过。68 files；0 errors，0 warnings，0 hints |
| `npm run build` | 通过。86 page(s) built |
| `pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId CHG-011-home-cta-flagship -Mode local` | 未通过。写入本文件前：PASS=22 FAIL=2 SKIP=2。失败项为严格档缺少 `review.md` 与 `acceptance.md`。本次按任务只写 `review.md`，不写 `acceptance.md` |

构建产物检索：`dist/index.html`、`dist/en/index.html`、`dist/apps/index.html`、`dist/en/apps/index.html` 均不含「查看作品」「查看血透室管理系统」「主打项目」「Flagship project」「View works」、`nav-cta`、`home-hero__actions`。中文首页含「自研系统」「AI 生成内容」「血透室管理系统」「查看产品案例」和三项环节。英文首页含 `Self-built system`、`AI-generated content`、`Read the case study`。`/apps/` 仍含「查看产品案例」。

本地预览：`http://127.0.0.1:4325/`、`/en/`、`/apps/` 返回 200。Cursor 内置浏览器未能保持可用标签页，改用本机 Chrome Headless，经 CDP 测量同一预览地址。

| 项 | 结果 |
| --- | --- |
| `/` 390 | 首屏无行动按钮；页眉为菜单；卡片「自研系统」「AI 生成内容」「血透室管理系统」，三项为 01/02/03；案例入口 `/apps/hemodialysis-management-system/`；卡片宽 334；`scrollWidth` 等于 `clientWidth` 390；尝试横向滚动后 `scrollX` 为 0 |
| `/` 1280 | 页眉导航含医学、AIGC、应用、关于、联系，无「查看作品」；首屏无行动按钮；卡片「自研系统」，宽 1217，right 1241，未超出视口；点击案例入口进入血透案例页 |
| `/en/` 390 | 无 `View works` / `Flagship project`；卡片为 `Self-built system`、`AI-generated content`、`Hemodialysis Unit Management System`；菜单含 Medical Works、AI Creations、Apps & Products、About、Contact；无横向滚动 |
| `/en/` 1280 | 页眉导航仍在；卡片为 `Self-built system`；案例入口 `/en/apps/hemodialysis-management-system/` |
| `/apps/` 390 与 1280 | 血透卡片无「主打项目」，保留「AI 生成内容」和「查看产品案例」；点击后进入案例页 |
| `/medical/` 1280 | 页眉导航仍在，无 `nav-cta` |
| 1280 宽首页横向尺寸 | `scrollWidth` 1273、`clientWidth` 1265。溢出来源是存量 `.home-contact` 的 `content-box` 宽度，见上文。血透卡片本身未超出内容列 |

线上只读对照：`https://douyacai.cn/` 返回 200，页面仍含「查看作品」「查看血透室管理系统」「主打项目」、`nav-cta`、`home-hero__actions` 和「展示内容含 AI 辅助」，不含「自研系统」。本次改动尚未出现在生产站点。未改 Nginx，未部署。

写入本文件后再次运行同一条治理检查：PASS=23 FAIL=1 SKIP=2。`review.md` 已存在并通过；剩余失败项为严格档缺少 `acceptance.md`。本次按任务不写验收文件。

## 结论

结论：通过

本结论只评价当前代码是否达到可评审标准。评审通过不等于验收通过。是否验收由独立验收角色根据当前代码另行作出，本文件不能替代 `acceptance.md`。
