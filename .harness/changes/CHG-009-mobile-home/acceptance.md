# CHG-009-mobile-home 验收记录

验收对象: CHG-009-mobile-home / 首页移动端独立样式与布局优化
验收依据: `summary.md` 验收要点；`需求文档.md` 第五章成功标准与 C1–C7；`.harness/治理契约.md`；`.harness/rules/项目定制.md`；`.harness/agents/acceptance.md`

结论：有条件通过

验收人：验收工程师

日期：2026-12-21

角色说明：本次以独立验收身份执行复验，只验收、不开发。宿主工具无法做文件级权限隔离，因此在本文件记录角色切换、输入范围、写入文件与执行命令。输入范围仅限已登记变更 `CHG-009-mobile-home` 及其目录产物、相关源码抽查、局域网预览访问日志 `C:\Users\up\.cursor\projects\e\terminals\540301.txt`、本地预览 `http://127.0.0.1:4326/` 与局域网预览 `http://192.168.31.229:4327/`。本角色只写入本文件。未改 `change.json` 状态，未提交 Git，未部署，未连接生产服务器改配置。`npm run build` 作为规定验证命令重新生成了 `dist`。本次测量截图只保存在系统临时目录，未写入 `evidence/`。

本次复验不沿用上次「有条件通过」结论，也不因代码评审「通过」或负责人书面「全部查看了，目测通过」而直接放行。负责人书面确认只作为人工目测依据。日志只证明资源投递。当前代码与当前预览仍由本角色独立测量。

## 一、验收结论

| 项 | 值 |
| --- | --- |
| 总体结论 | 有条件通过 |
| 通过率 | 14 / 14 项 |

判定理由：`npm test`、`npx astro check`、`npm run build` 与治理检查均通过；声明的证据文件存在，三条验证输出哈希与 `change.json` 一致。当前源码与当前预览独立复测后，上次已关闭的重要项继续成立：390 宽下血透卡片、内容列与首页联系区同为 left 28 / width 334；关闭减少动态效果后，1440 与 390 互相切换会按当前宽度更新精选钉住和轮播定位；`rollback.md` 与 `evidence/rollback-check.txt` 均只删除 `shell.css` 与 `home.css`。summary 四条要点在当前 390 / 1440 预览中成立。

上次不能记为通过的原因是负责人尚未查看修复后的手机预览。本次独立核对日志：手机 `192.168.31.155` 在修复后构建上于 09:36:26 请求 `/`，于 09:36:54 请求 `/en/`，当时样式为 `BaseLayout.CUkqcjjr.css`。负责人随后书面回复「全部查看了，目测通过」。该项据此关闭。负责人本次未附新截图，本报告不虚构截图证据。

仍记为有条件通过的原因：残余问题均为建议级，不影响首页核心正确性，由项目负责人裁决。包括菜单按钮高度 36px、主打卡片 AI 可见文案弱于 C4 字面要求、首页按钮高度 42px，以及 `change.json.status` 仍为 `in_progress`。

## 二、验收依据逐项结果

| # | 验收项 | 结果 | 依据/证据 | 问题说明 |
| --- | --- | --- | --- | --- |
| 1 | 390 宽首页三行标题完整显示，两个按钮纵向排列且不超出屏幕 | 通过 | 本地 390 宽三行分别为「把反复讲解的」「临床问题」「做成可以打开的作品」，行高均为 39.97，右边缘 356；两个按钮宽 322、右边缘 356，纵向排列 | 无 |
| 2 | 手机首页轮播是文字下方卡片，说明文字在卡片内 | 通过 | 390 宽 `.hero-stage` 为 `relative`，位于文案下方；说明层完整落在卡片矩形内；临时截图可见轮播在按钮下方 | 无 |
| 3 | 手机菜单面板全宽，每项可点高度不少于 44px | 通过 | 390 宽展开后 `.menu__panel` 宽 390，7 项高度均为 44 | 菜单按钮本身高度 36px，见建议项 |
| 4 | 1440 宽首页仍是全幅轮播叠加左侧文字 | 通过 | 关闭减少动态效果后首次 1440 加载：轮播 `absolute`，标题行 `nowrap`，横向导航显示，精选 `is-pinned` 为 true，`.pin-spacer` 为 1；`.feature` 与 `.home-contact` 仍为桌面 `content-box`，宽度分别为 1326 与 1296 | 无 |
| 5 | 360 / 430 宽首页无横向滚动，标题不溢出 | 通过 | 360 与 430 宽 `clientWidth` 均等于 `scrollWidth`；三行标题右边缘未超出视口；血透卡片、内容列、联系区在 360 宽同为 304，在 430 宽同为 374 | 无 |
| 6 | `/en/` 390 宽使用纵向首屏 | 通过 | 英文标题按文案折行且完整；按钮纵向；轮播 `relative`；`clientWidth` 与 `scrollWidth` 均为 390；血透卡片宽 334 | 第二行英文标题高度 79.94，按文案自然折成两行 |
| 7 | 自动验证命令实际执行 | 通过 | 见第四节 | 无 |
| 8 | 证据链与哈希 | 通过 | `change.json.evidence` 所列 19 个路径均存在；三条 `outputSha256` 与文件重算值一致 | 本次复跑输出未回写 `evidence/` |
| 9 | 红线：医院名称、行政职务；AI 标注不被手机样式隐藏 | 通过 | 公开构建未检出「副主任医师」；关于页未展示法定姓名或职称；列表与精选可见「AI 生成内容」 | 首页主打卡片可见文案仍是「展示内容含 AI 辅助」，见建议项 |
| 10 | 血透卡片与首页联系区在手机上与内容列对齐 | 通过 | 当前 `HemodialysisFeature.astro` 第 81–87 行与 `mobile/home.css` 第 161–165 行在手机宽度使用 `border-box`。本地与局域网 390 宽实测三者均为 left 28、width 334、right 362 | 上次超宽问题保持关闭 |
| 11 | 宽度变化后首页动效与样式保持一致 | 通过 | `motion.ts` 第 266–334 行按 `matchMedia('(min-width: 980px)')` 应用布局，并监听 `change`。1440 改为 390 后钉住取消、轮播 `relative`、spacer 为 0；再改回 1440 后钉住恢复。连续切换 5 次未见重复 spacer | 减少动态效果开启时脚本会提前返回，不绑定该监听；该路径本就不做钉住 |
| 12 | 回滚步骤不会误伤后续变更 | 通过 | 当前 `rollback.md` 与 `evidence/rollback-check.txt` 均写明只删除 `shell.css` 与 `home.css`，保留 CHG-010 的 `pages.css` | 本次未在工作区实际回退 |
| 13 | 负责人真机查看修复后的首页标题、按钮、轮播、菜单与对齐 | 通过 | 日志：`192.168.31.155` 于 09:36:26 请求 `/` 并取得 `HomeView...CCnVNg_t.js`；09:36:54 请求 `/en/`，样式 `BaseLayout.CUkqcjjr.css` 返回 304。负责人书面确认「全部查看了，目测通过」。本角色另在局域网 390 宽复测标题、按钮、轮播与三块对齐 | 负责人未附本次新截图。日志只证明修复后资源已送达，目测结论以负责人书面确认为准 |
| 14 | 治理检查 | 通过 | `check-governance.ps1 -ChangeId CHG-009-mobile-home -Mode local`：PASS=27 FAIL=0 SKIP=2 | 状态仍为 `in_progress`，符合当前未签核事实 |

## 三、流程完备性检查

变更要素：齐全。`index.json` 已登记 `CHG-009-mobile-home`，目录、档位 `strict`、状态 `in_progress`、Owner 与 `change.json` 一致。`summary.md`、`test-report.md`、`review.md`、`rollback.md`、`acceptance.md`、`change.json` 均存在。`change.json.approval.acceptance` 仍预填批准人与日期；该预填不能当作验收完成。

证据链核验：

| 路径 | 结果 |
| --- | --- |
| evidence/test-output.txt | 存在；SHA256 `8c12befff6d588267ea9689268d0f1eaec05156d6e80ccd97b52a64ce3b791f7` 匹配 |
| evidence/check-output.txt | 存在；SHA256 `1d656f9a58e656b4f3a732ce8604e646b48993921f8b260c03fea404466a1d42` 匹配 |
| evidence/build-output.txt | 存在；SHA256 `1ab36cb7cbdde2d4ad3ab4c8c305834f11ca3f9f637e3a5cbfd9576cd2ddd54a` 匹配 |
| evidence/browser-check.txt | 存在 |
| evidence/rollback-check.txt | 存在；已写明不要删除整个 `src/styles/mobile/` |
| evidence/live-https-check.txt | 存在；记录线上仍是改版前首页 |
| evidence/home-390-hero.png 等截图 | 均存在 |
| evidence/security/secrets-scan.txt | 存在 |
| evidence/security/deps-audit.txt | 存在 |
| evidence/security/permission-matrix.md | 存在 |
| evidence/security/data-leak-check.md | 存在 |

开发侧测试报告中的自动化结论与本次复跑一致。变更目录内截图只能作为开发自测留存。负责人本次未提交新截图。本次独立测量截图未写入 `evidence/`，因为本角色不得改证据文件。

## 四、自动验证结果

工作目录：`E:\个人网站`。

| 命令 | 结果 | 关键输出摘要 |
| --- | --- | --- |
| `pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId CHG-009-mobile-home -Mode local` | 通过 | PASS=27 FAIL=0 SKIP=2；状态合法 `in_progress`；三条证据哈希匹配 |
| `npm test` | 通过 | 29 项全部通过，fail 0 |
| `npx astro check` | 通过 | 68 files；0 errors，0 warnings，0 hints |
| `npm run build` | 通过 | 86 page(s) built；`dist/index.html` 时间 2026-12-21 09:40:45；样式仍为 `BaseLayout.CUkqcjjr.css` |
| HTTP `http://127.0.0.1:4326/`、`/en/`、`/medical/`、`/contact/` | 通过 | 构建完成后均返回 200 |
| HTTP `http://192.168.31.229:4327/`、`/en/`、`/medical/`、`/contact/` | 通过 | 构建完成后均返回 200 |
| 本地 Chrome Headless + CDP 测量 360 / 390 / 430 / 1440 | 通过 | 关闭 `prefers-reduced-motion` 后测量；标题、按钮、轮播、菜单、对齐、宽度切换与桌面首屏符合要点 |
| 局域网 4327 抽测 390 首页 | 通过 | 三行标题完整，按钮纵向，轮播 `relative`，三张卡片同宽 334 |
| Cursor 内置浏览器 | 未能建立可用标签页 | 改用本机 Chrome Headless 通过 CDP 测量并截图 |
| 线上 `https://douyacai.cn/` | 只读核对 | 返回 200，`Last-Modified: Sun, 20 Dec 2026 09:45:02 GMT`，样式仍为 `BaseLayout.CQ-Nrj5L.css`，不是本次预览构建 |

失败命令：无。

本次复跑输出未回写 `evidence/`，因此不替换 `change.json` 已绑定的历史哈希。哈希核验针对变更目录中已归档文件。

## 五、领域规则与数据一致性核验

| 数据项 | 权威值 | 实现值 | 结论 |
| --- | --- | --- | --- |
| 首页医学作品计数 | 已发布医学文字类作品 | 本地 390 首页分类卡片显示「24 件作品」 | 一致 |
| 首页 AIGC / 应用计数 | 已发布对应作品 | 「6 件作品」「3 件作品」 | 一致 |
| 轮播窗口 | 每日最多 6 张 | 本地 390 首页显示 `01 / 06` | 一致 |
| C3 医院名称与行政职务 | 全站不出现 | 公开页未检出「副主任医师」；关于页未展示职称 | 通过 |
| C4 AI 标识 | `aiGenerated: true` 须在标题附近显著显示「AI 生成内容」 | 精选卡片显示「AI 生成内容」且未被隐藏；首页主打卡片可见文案为「展示内容含 AI 辅助」，`title` 为「AI 生成内容」 | 手机样式未隐藏标注；主打卡片文案弱于 C4 字面要求，记建议项 |
| C6 免责声明 | 页脚显示 | 关于页页脚含免责声明 | 通过 |

本变更不改作品正文、下载开关或播放白名单。医疗公式类数值不在本次范围。

## 六、契约冻结检查

完好。本次改动集中在首页展示、页眉手机样式和首页动效，未改公开路由、管理接口或播放白名单。`BaseLayout.astro` 引入 `src/styles/mobile/shell.css`、`home.css`、`pages.css`。wiki 已写明宽度不超过 979px 时血透卡片和首页联系区与内容列同宽，以及窗口跨越 979px 时动效按当前宽度重新判断；与当前实现相符。wiki 中部分隐藏作品名单与当前已发布构建不完全一致，属既有文档滞后，不构成本次协议改动。

## 七、代码级抽查与安全核查

抽查范围：`src/components/HemodialysisFeature.astro`、`src/layouts/BaseLayout.astro`、`src/scripts/motion.ts`、`src/styles/home.css`、`src/views/HomeView.astro`、`src/styles/mobile/shell.css`、`src/styles/mobile/home.css`。

上次三项重要问题复查：

1. 血透卡片与首页联系区手机超宽：保持关闭。手机宽度下 `.feature` 与 `.home-contact` 均为 `border-box`，并与 `.home-wrap` 同宽。1440 宽下二者仍为 `content-box`。
2. `motion.ts` 只在加载时读取宽度：保持关闭。当前实现先清理旧视差和钉住，再按当前宽度重算，并监听断点 `change`。
3. 回滚误删整个 `src/styles/mobile/`：保持关闭。

建议问题：

1. `src/styles/mobile/shell.css` 菜单按钮高度 36px。验收要点约束的是展开后的菜单项，该项已测得 44px。
2. 首页主打卡片 AI 可见文案不是「AI 生成内容」。
3. 首页按钮高度 42px，来自全局 `.btn` 的 `min-height: 42px`。summary 未把首页按钮写成 44px 要点。
4. `change.json.status` 仍为 `in_progress`。

安全核查：未发现本变更新增硬编码密钥。`src/` 内按 `api_key` / `secret` / `password` / `token` 检索无命中。管理端与播放白名单未改。依赖审计仍报告 4 个既有 moderate 级 `css-what` 公告，对应欠账 OI-003，本变更未升级依赖。未改 Nginx/HTTPS。

## 八、人工验收清单（如需项目负责人动手）

上次要求负责人补看的修复后手机预览已经完成。负责人书面确认「全部查看了，目测通过」，覆盖被要求强制刷新的页面：`http://192.168.31.229:4327/`、`/en/`、`/medical/`、`/aigc/`、`/medical/ada-easd-2026-dm-notes/`、`/contact/`。本角色不把该书面确认扩展为负责人已提交截图。

仍可由负责人自行决定是否处理的建议项：

1. 菜单按钮高度 36px。判定标准：不影响展开后菜单项 44px 即可暂缓。
2. 主打卡片 AI 可见文案。判定标准：若要求严格对齐 C4 字面，再改成「AI 生成内容」。
3. 首页按钮高度 42px。判定标准：summary 未把该项写成验收要点。

## 九、风险与残余问题

- 生产尚未发布本次改动。线上首页仍是 2026-12-20 构建，不在本次放行范围。
- 负责人本次只提供书面目测确认，未附新截图。修复后视觉结论同时来自本次本地与局域网测量。
- 严格档回滚未在工作区实际演练。
- 依赖中的 4 个 moderate 公告仍开放，见 OI-003。
- 本变更与 CHG-010 共用 `src/styles/mobile/`。当前回滚材料已避免删除整个目录。
- 有条件通过后的条件若需跟踪，应由后续角色登记欠账；本角色不改 `open-items.json`。

上次问题关闭情况：

- 「血透卡片与联系区超宽」：保持关闭。
- 「`motion.ts` 只在加载时判断宽度」：保持关闭。
- 「回滚核对删除整个 mobile 目录」：保持关闭。
- 「负责人真机确认」：已关闭。日志证明修复后资源已投递；负责人书面确认目测通过；本角色独立复测通过。

整改分级:

- 🔴阻塞：无。当前代码与预览已关闭上次三项重要问题，自动验证通过，负责人修复后真机确认已完成。
- 🟡重要：无。
- 🔵建议：菜单按钮高度 36px；主打卡片 AI 可见文案与 C4 字面不完全一致；首页按钮高度 42px；`change.json` 状态仍为 `in_progress`。
