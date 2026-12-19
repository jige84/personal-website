# CHG-001-site-first-release 独立验收结论

验收对象: CHG-001-site-first-release / 个人专业品牌网站第一期
验收依据: `需求文档.md` 第五章成功标准与 C1–C7；PRD V2.0 第 12 章；`.harness/治理契约.md`；`.harness/rules/项目定制.md`；《首批作品内容清单》C1–C7 定义

结论：有条件通过

验收人：acceptance（验收工程师）

日期：2026-12-19

## 一、验收结论

| 字段 | 内容 |
| --- | --- |
| 总体结论 | 有条件通过 |
| 验收角色 | acceptance（验收工程师） |
| 验收日期 | 2026-12-19 |
| 通过率 | 成功标准 6 项均达到第一期可验收口径；C1–C7 七项全部通过；PRD 第 12 章 13 条中 12 条本地可走通，第 12 条正式自动部署按需求记为残余风险 |

判定理由：上一轮阻塞项是已发布指南解读 `dialysis-guideline-notes` 的 C2 出处缺失。本轮独立复核确认该作品 `status: hidden`，公开列表、sitemap 与预览路径 `/medical/dialysis-guideline-notes/`、`/en/medical/dialysis-guideline-notes/` 均为不可访问；待确认课件 `guideline-lecture-slides` 同样 hidden 且路径 404。当前 9 件已发布作品逐件核对 C1–C7，未再发现阻塞失败。`npm test`、`npx astro check`、`npm run build`、治理检查与欠账检查均通过。素材占位、视频平台链接未就绪、Cloudflare 账号与域名未绑定，按需求文档记为残余风险，不升格为阻塞项。仍有建议级问题，故结论为有条件通过，由项目负责人裁决是否收口。

本次验收只覆盖写入本文件。未改业务代码、需求、wiki、`change.json`、`index.json`、测试结果、evidence 与发布状态。`change.json.status` 仍为 `ready_for_review`。

开发环节声称的整改（指南解读改 hidden、新增课件与展板样板、补 `/en/404/`、`og:image`、favicon、单测改为引用 `src/utils/works.ts`）均经本轮独立复核，不直接采信声明。

## 二、验收依据逐项结果

### 2.1 需求文档成功标准

| # | 验收项 | 结果 | 依据/证据 | 问题说明 |
| --- | --- | --- | --- | --- |
| 1 | PRD V2.0 第 12 章 13 条功能验收通过 | 通过（第一期口径） | 见 2.2 | 第 5、12 条按需求允许的占位与本地构建口径验收 |
| 2 | 已发布作品全部通过 C1–C7 | 通过 | 见 2.3 | 9 件 published 作品逐件核对 |
| 3 | 三大板块、详情、搜索筛选、双语、响应式可走通 | 通过 | 预览 `http://127.0.0.1:4321` 主路径 200；医学列表 4 件；搜索「高磷」剩讲义与宣教；英文详情回退提示；390px 下 DOM 含「菜单」 | Cursor 内置浏览器本轮未能保持标签页，交互以 HTTP、Edge 渲染与 CDP 交叉核验 |
| 4 | 新增一件已发布作品只需新增内容文件和媒体 | 通过（代码抽查） | `src/content/works/*.md` + `src/content.config.ts` glob；列表/详情由 published 集合生成 | 本轮验收只读，未实际新增文件 |
| 5 | `npm run build` 产出 `dist`，Cloudflare Pages 可按该产物部署 | 通过（本地构建） | 本轮构建 34 页，输出 `dist`；`README.md` 写明 Pages 命令与输出目录 | 正式 Pages 部署见 OI-002 |
| 6 | 代码中的站点资源根地址集中配置 | 通过 | `src/config/site.ts` 的 `assetBase` / `fileBase`，封面与文件走 `resolveAsset` / `resolveFile` | `videoEmbedBase` 已声明，当前无外部视频地址 |

### 2.2 PRD V2.0 第 12 章

| # | 验收项 | 结果 | 依据/证据 | 问题说明 |
| --- | --- | --- | --- | --- |
| 1 | 三大核心板块均能正常访问 | 通过 | `/medical/` `/aigc/` `/apps/` 及对应 `/en/` 均为 200 | |
| 2 | 医学资料、PPT、视频、展板均能按类型展示 | 通过 | 已发布：讲义 PDF、课件 PDF、宣教视频占位、展板画廊 | 课件与展板使用明确标注的占位素材 |
| 3 | PDF 能在线预览并按授权设置下载 | 通过 | 讲义页有 iframe、新窗口打开与下载；课件页有预览与新窗口打开、无下载按钮 | 两件共用占位 PDF `Placeholder handout. Official PDF pending.` |
| 4 | 图片能高清查看 | 通过（占位） | 展板、AIGC 画廊、应用预览图可点开原图 | 当前为 SVG 占位，非正式高清素材 |
| 5 | 视频能正常播放 | 通过（需求允许的待发布口径） | 宣教短片与 AIGC 短片无 `videoUrl` 时展示封面与「视频即将发布」，未嵌入无效播放器 | 正式平台链接就绪后需再验真实播放 |
| 6 | AIGC 作品能展示图片、视频和创作说明 | 通过 | 资产库与图像选集有画廊与说明；短片集有创作流程与待发布说明 | 短片尚无真实成片链接 |
| 7 | 应用产品能展示功能、界面和演示 | 通过（结构） | 两件应用详情有功能说明与占位界面 | 无在线演示入口；需求允许无演示时不放入口 |
| 8 | 作品支持搜索、分类和标签筛选 | 通过 | 列表含关键词、二级分类、标签；医学页含年份；CDP 实测搜索「高磷」仅保留讲义与宣教；关键词可匹配标签 | |
| 9 | 首页能够展示精选作品和最新作品 | 通过 | 首页含身份、三大入口、精选、最新、能力、经历、联系、页脚免责 | 精选当前 5 件 |
| 10 | 中英文页面可正常切换 | 通过 | 页面级切换；英文详情显示 `English version in preparation` 并回退中文正文 | |
| 11 | 桌面端和手机端布局正常 | 通过（结构） | 桌面导航完整；390px 下 CDP 测得 `details` 显示「菜单」、桌面 `nav` 为 `none`；窄屏筛选与正文可读 | 负责人仍需在真机或桌面浏览器目视确认折叠菜单可展开 |
| 12 | GitHub 更新能够自动触发 Cloudflare Pages 部署 | 未在本环境验证 | `release.md` 写明远程仓库与 Pages 账号未绑定 | 需求允许账号未就绪时先完成本地构建与部署配置；记入 OI-002 |
| 13 | 网站不存在明显的死链、加载错误和内容错位 | 通过 | 主导航、已发布详情、封面、PDF、sitemap、robots、`/favicon.svg`、`/en/404/` 为 200；隐藏作品与未知路径为 404；构建 HTML 内部 href/src 抽检无失败 | 浏览器默认请求 `/favicon.ico` 仍 404，见建议项 |

### 2.3 C1–C7（已发布作品逐件）

已发布 9 件：`hyperphosphatemia-management`、`hyperkalemia-slides`、`edu-ep01-hyperphosphatemia`、`edu-poster-series`、`medical-asset-library`、`ai-image-gallery`、`aigc-shorts`、`hemodialysis-management-system`、`studyguard-app`。

未公开 2 件：`dialysis-guideline-notes`（hidden）、`guideline-lecture-slides`（hidden）。二者不进入公开构建。

| 作品 | C1 | C2 | C3 | C4 | C5 | C6 | C7 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 高磷血症讲义 | 通过：占位封面与占位 PDF，正文写明病例为虚构、PDF 不含患者信息 | 通过：非指南原文；出处为个人教学整理 | 通过 | 通过：`aiGenerated: false`，标题附近无 AI 标识 | 通过：专业内容 | 通过：页脚免责 | 通过 |
| 高钾血症课件 | 通过：同一占位 PDF，无患者信息 | 通过：个人教学整理，无原文下载 | 通过 | 通过：非 AI 作品，标题附近无标识 | 通过：专业内容 | 通过：页脚免责 | 通过 |
| 宣教短片 EP01 | 通过：占位封面，无真实患者出镜素材 | 通过：个人宣教创作，不提供视频下载 | 通过 | 通过：标题附近显示「AI 生成内容」 | 通过：科普内容 | 通过：详情页与页脚均有免责 | 通过 |
| 宣教展板系列 | 通过：占位图，版权写明不含真实患者形象 | 通过：个人视觉样板 | 通过 | 通过：标题附近显示「AI 生成内容」 | 通过：科普内容 | 通过：详情页与页脚均有免责 | 通过 |
| 医疗场景与角色资产库 | 通过：声明不含真实患者形象，预览为占位 | 通过：个人 AIGC 整理 | 通过 | 通过：标题附近显示「AI 生成内容」 | 通过：专业内容 | 通过：页脚免责 | 通过 |
| AI 图像作品选集 | 通过：占位图 | 通过：个人 AIGC 图像创作 | 通过 | 通过：标题附近显示「AI 生成内容」 | 通过：专业内容 | 通过：页脚免责 | 通过 |
| AIGC 短片作品集 | 通过：声明画面不使用真实患者形象 | 通过：个人短片整理，不提供站内下载 | 通过 | 通过：标题附近显示「AI 生成内容」 | 通过：专业内容 | 通过：页脚免责 | 通过 |
| 血透室管理系统 | 通过：占位界面写明 sample data only，正文写明不放未脱敏截图 | 通过：自主开发系统说明 | 通过 | 通过：非 AI 作品 | 通过：专业内容 | 通过：医疗场景详情页与页脚均有免责 | 通过 |
| StudyGuard 学习卫士 | 通过：占位界面，声明学生信息须脱敏 | 通过：自主学习类应用 | 通过 | 通过：非 AI 作品 | 通过：专业内容 | 通过：页脚免责（非医疗场景、非公众科普） | 通过 |

C2 补充：全站公开构建未托管指南/共识原文 PDF；当前无已发布解读类作品。隐藏稿 `dialysis-guideline-notes` 的 source 仍写出处未齐，因其不公开，不构成已发布作品 C2 失败。

C3 补充：对外名称为「个人专业品牌」，身份为「医生 · 血液净化与医学教育方向」。公开 HTML 未检出医院名称或行政职务。隐藏稿标题含「肾内科」，未生成公开页。

## 三、流程完备性检查

变更要素: 齐全。`index.json` 已登记 `CHG-001-site-first-release`，目录、档位 `strict`、状态 `ready_for_review`、Owner 一致。`change.json` 含 id/title/tier/status/owner/riskLevel/approval/verification/evidence/rollback/cost。另有 `summary.md`、`test-report.md`、`review.md`、`rollback.md`、`release.md`。验收对象以登记 ChangeId 为准，未按目录排序推断。

证据链核验:

| 路径 | 结果 |
| --- | --- |
| `evidence/test-output.txt` | 存在；SHA-256 `ae7109308e5246fd43d348404e1194a925b16d31d5badc62ab1e9b81baab40ae`，与 `change.json` 一致 |
| `evidence/check-output.txt` | 存在；SHA-256 `4e3901791e81fb5021434e47610c897090965f2f14f7e93adfaac07b0a489398`，与声明一致 |
| `evidence/build-output.txt` | 存在；SHA-256 `80bf1a6d3b7b1bc4d7626d5bec3de333ef25fe887ca061d469cbff51cf706e3c`，与声明一致 |
| `evidence/browser-check.txt` | 存在 |
| `evidence/rollback-check.txt` | 存在 |
| `evidence/security/secrets-scan.txt` | 存在 |
| `evidence/security/deps-audit.txt` | 存在 |
| `evidence/security/permission-matrix.md` | 存在 |
| `evidence/security/data-leak-check.md` | 存在 |

治理机检（写入本文件之前）: `check-governance.ps1 -ChangeId CHG-001-site-first-release -Mode local` 为 PASS=28 FAIL=0 SKIP=1。`check-open-items.ps1` 为 PASS=6 FAIL=0 SKIP=1，3 条 open 未逾期。写入本文件后建议开发或负责人再跑一次治理检查；验收人不改其他产物。

归档说明: `evidence/test-output.txt` 等文件中文在部分环境下显示乱码，但哈希与声明一致，且本轮独立重跑命令结果为通过。哈希只证明归档后文件未被改写，执行真实性以本轮独立重跑为准。

## 四、自动验证结果

以下命令均在项目根 `E:\个人网站` 实际执行，输出按本轮结果记录。

| 命令 | 结果 | 关键输出摘要 |
| --- | --- | --- |
| `npm test` | 通过 | 5 tests, 5 pass, 0 fail, duration_ms 70.7062。用例含未发布过滤、关键词+年份、关键词匹配标签、免责声明、下载授权。`tests/works.test.mjs` 从 `../src/utils/works.ts` 导入 `canDownload` / `filterWorks` / `needsDisclaimer` |
| `npx astro check` | 通过 | Result (41 files): 0 errors, 0 warnings, 0 hints |
| `npm run build` | 通过 | 34 page(s) built；`sitemap-index.xml` 已生成；Complete。公开医学详情 4 件，无指南解读页 |
| `pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId CHG-001-site-first-release -Mode local` | 通过 | PASS=28 FAIL=0 SKIP=1（严格档当前非 released，发布批准待发布时再填） |
| `pwsh -NoProfile -File .harness/scripts/check-open-items.ps1` | 通过 | PASS=6 FAIL=0 SKIP=1；未关闭 3 条 / 已关闭 0 条；无逾期 |
| 预览抽检 `http://127.0.0.1:4321` | 通过（主路径与隐藏作品） | 预览已在监听。主路径与 9 件已发布详情 200；`/medical/dialysis-guideline-notes/`、`/medical/guideline-lecture-slides/`、`/en/medical/dialysis-guideline-notes/` 为 404；未知路径 404；`/en/404/` 为 200 |
| 证据哈希复核 | 通过 | 三条 verification 的 `outputSha256` 与对应 evidence 文件重算值完全一致 |
| `npm audit --registry=https://registry.npmjs.org` | 有公告、与归档一致 | 4 moderate，均来自 `css-what` 依赖链；强制修复会把 Astro 降到 5.x。已登记 OI-003 |

本轮 `npm test` / `astro check` / `build` 的即时输出与归档 evidence 文本并非逐字节相同（耗时、时间戳、控制台编码不同），退出码与通过结论一致。验收不改 evidence。

## 五、领域规则与数据一致性核验

| 数据项 | 权威值 | 实现值 | 结论 |
| --- | --- | --- | --- |
| 对外名称 | 「个人专业品牌」 | 首页与导航为「个人专业品牌」 | 一致 |
| 身份表述 | 「医生 · 血液净化与医学教育方向」 | 首页/关于/简历一致 | 一致 |
| 默认语言与英文路径 | 中文默认，英文 `/en/` | 构建路由符合 | 一致 |
| 未配置联系渠道 | 不渲染、不放虚构链接 | 联系页显示「联系渠道将在配置完成后显示。」 | 一致 |
| 简历 PDF 未就绪 | 不显示失效下载按钮 | 简历页提示 PDF 尚未提供 | 一致 |
| 待确认作品不公开 | hidden/未确认不公开 | 指南解读与待确认课件路径 404，医学列表仅 4 件 | 一致 |
| 无平台链接的宣教视频 | 封面 + 「视频即将发布」，不嵌无效播放器 | 宣教详情与 AIGC 短片详情符合 | 一致 |
| 占位内容标注 | 明确标注占位 | 已发布详情标题附近显示「样板占位内容，正式素材就绪后替换」 | 一致 |
| 品牌强调色 | 低饱和蓝 | `--accent: #3b6ea5` | 一致 |
| 占位 PDF | 可区分占位，不含患者信息 | 604 字节，正文 `Placeholder handout. Official PDF pending.` | 一致（占位） |
| 指南解读出处 | 解读类作品有出处说明 | 该作品已 hidden，不进入公开页 | 本轮不再构成已发布 C2 失败 |
| 站点 URL | 正式域名就绪前可用占位 | `astro.config.mjs` 与 robots/sitemap 使用 `https://example.pages.dev` | 与「账号未就绪先本地构建」相符；上线前必须替换 |
| 下载授权 | 仅授权且存在文件时可下载 | 讲义 `allowDownload: true` 显示下载；课件 `allowDownload: false` 不显示下载 | 一致 |

本项目无医疗计算公式或剂量数值。日期字段均为 `YYYY-MM-DD`，年份筛选值为 2026，与内容文件一致。

## 六、契约冻结检查

完好。第一期无后端 HTTP API。页面路由与 `.harness/wiki/接口协议.md` 一致，含 `/404.html` 与 `/en/404/`。无上一发布基线 tag 可对比；本次为第一期静态站，无未登记的协议改动。

## 七、代码级抽查与安全核查

阻塞问题: 无。上一轮 C2 阻塞项已关闭。

重要问题: 无。上一轮列出的课件/展板类型缺口、`/en/404/` 死链、缺少 `og:image`、单测未绑定源码，本轮均已复核关闭。

建议问题:

1. 站点声明 `/favicon.svg` 为 200，但 `/favicon.ico` 仍 404。
2. 列表卡片显示类型与 AI 标识，未重复受众徽章；详情页已满足 C5。
3. 英文详情在已有英文标题与摘要时仍显示 `English version in preparation`。
4. 全站 `og:image` 统一指向讲义占位 SVG，未按作品封面区分；部分分享端对 SVG 支持有限。
5. `astro.config.mjs` / `robots.txt` 仍使用 `https://example.pages.dev`。
6. `videoEmbedBase` 已配置但播放逻辑直接使用作品 `videoUrl`。
7. 依赖链 4 个 moderate（css-what），已登记 OI-003。
8. sitemap 收录了 `/en/404/`。

安全核查: `src`、`public`、`tests` 未发现硬编码密钥；`.gitignore` 忽略 `.env` 与 `.env.*`；无登录与写接口；联系页无虚构邮箱；占位 PDF 无患者信息；指南原文未入库。第一期静态站无越权写通道。视频点击逻辑用 `URL` 校验协议后以 `replaceChildren` 写入 iframe，当前无外部 `videoUrl`。

页面与内容抽查: 首页、医学/AIGC/应用列表、讲义、课件、宣教、展板、资产库、短片、血透系统、英文讲义详情、联系、简历、关于、404 均已打开核对。内容文件 frontmatter 与页面标题、受众、AI 标识、出处、下载开关一致。

## 八、人工验收清单

以下步骤需项目负责人亲自走一遍。本轮 Cursor 内置浏览器未能保持可用标签页，可视化点击由 Edge 渲染、CDP 与 HTTP 交叉完成，不能替代负责人目视确认。

1. 打开 `http://127.0.0.1:4321/`。判定：首页可见身份「医生 · 血液净化与医学教育方向」、三大入口、精选、最新、页脚免责声明。
2. 打开 `/medical/`，搜索「高磷」。判定：仅保留讲义与宣教两件；列表无指南解读。
3. 打开 `/medical/hyperphosphatemia-management/`。判定：PDF 可预览，可见下载按钮，占位有明确标注。
4. 打开 `/medical/hyperkalemia-slides/`。判定：PDF 可预览，无下载按钮。
5. 打开 `/medical/edu-ep01-hyperphosphatemia/`。判定：标题附近有「AI 生成内容」和公众标识，有免责声明，显示「视频即将发布」，无无效播放器。
6. 打开 `/medical/edu-poster-series/`。判定：画廊图可点开，标题附近有 AI 与公众标识。
7. 打开 `/medical/dialysis-guideline-notes/`。判定：进入「页面不存在」，不能阅读该解读。
8. 打开 `/en/medical/hyperphosphatemia-management/`。判定：英文标题摘要 + `English version in preparation` + 中文正文。
9. 将窗口缩到约 390px 宽。判定：出现「菜单」，展开后可见全部导航与 English，正文可读。
10. 打开任意不存在路径，再点 English。判定：落到 `/en/`，而不是再次死链。再打开 `/en/404/`，判定可返回中文首页。

证据要求: 负责人勾选记录或预览截图由开发/负责人归档；验收人不改 evidence 与其他文件。

## 九、风险与残余问题

需求文档已允许、本轮不升格为阻塞项的残余风险:

- 样板作品仍使用明确标注的占位封面、占位 PDF 与占位界面。正式素材入库后必须重新做 C1–C7 逐件检查。对应 OI-001，到期 2027-01-31。
- 宣教短片与 AIGC 短片尚无平台链接，播放能力按「视频即将发布」结构验收。正式链接就绪后需再验「视频能正常播放」。
- 对外联系邮箱、GitHub、简历 PDF 尚未提供。联系页与简历页按未就绪口径展示。对应 OI-001。
- Cloudflare 账号、GitHub 远程仓库与独立域名尚未就绪，正式 Pages 自动部署与 HTTPS 未做。对应 OI-002，到期 2027-01-31。
- 正式域名未定时，sitemap/robots/canonical/og:image 仍指向 `https://example.pages.dev`。

其他残余:

- OI-003 Astro 依赖链 4 个 moderate 级 css-what 公告。到期 2027-03-31。
- 隐藏稿 `hidden-guideline-slides.md` 标题含科室方向词，当前不公开；若日后公开须先处理 C3。
- 隐藏稿 `dialysis-guideline-notes` 出处仍未齐，公开前必须补全名称、发布机构、期刊、年份和卷期页码。

整改分级:

- 🔴阻塞: 无。
- 🟡重要: 无。
- 🔵建议: `/favicon.ico`；列表受众徽章；英文回退提示策略；按作品区分分享图；上线前替换示例域名；接通 `videoEmbedBase`；处理 css-what 公告；sitemap 是否收录 `/en/404/`。

建议: 项目负责人按第八节完成人工目视确认，并裁决是否接受占位素材、视频待发布与本地部署配置等残余风险。验收人不将 `change.json.status` 标为 `accepted` 或 `released`，也不代执行 git 提交。
