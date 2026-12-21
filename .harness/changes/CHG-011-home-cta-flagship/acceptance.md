# CHG-011-home-cta-flagship 验收记录

验收对象: CHG-011-home-cta-flagship / 去掉首页与页眉多余按钮，重排血透卡片
验收依据: `summary.md` 验收要点；`需求文档.md` 首页、P-01、第五章成功标准与 C1–C7；`.harness/治理契约.md`；`.harness/rules/项目定制.md`；`.harness/wiki/业务模型.md`；`.harness/agents/acceptance.md`

结论：有条件通过

验收人：验收工程师

日期：2026-12-21

角色说明：本次以独立验收身份执行，只验收、不开发，也不沿用代码评审结论。宿主工具无法做文件级权限隔离，因此在本文件记录角色切换、输入范围、写入文件与执行命令。输入范围仅限已登记变更 `CHG-011-home-cta-flagship` 及其目录产物、相对基线 `3e1a1d21fa2655423b5fb49a18f302dab1fd3646` 的本变更源码差异、本地预览 `http://127.0.0.1:4325/`、构建预览 `http://127.0.0.1:4326/`，以及对 `https://douyacai.cn` 的只读对照。本角色只写入本文件。未改业务代码、需求、契约、wiki、`summary.md`、`test-report.md`、`review.md`、`rollback.md`、`change.json`、`index.json`、`evidence/`、`open-items.json`。未把 `change.json.status` 标为 `accepted` 或 `released`。未提交 Git，未部署，未改 Nginx/HTTPS，未改同机 `douyacai.xin` 与 `tutor.douyacai.xin`。`npm run build` 作为规定验证命令重新生成了 `dist/`。本次测量截图只保存在系统临时目录，未写入 `evidence/`。

本次验收不因 `review.md` 写了「通过」而直接放行。开发自测记录只作对照。需求文档仍把 P-01 写成首页重点推荐案例；本次按负责人要求核验的是去掉可见「主打项目」字样并重排，同时首页仍保留血透卡片和案例入口。不把继续显示「主打项目」四字加码为通过条件。

## 一、验收结论

| 项 | 值 |
| --- | --- |
| 总体结论 | 有条件通过 |
| 通过率 | 14 / 14 项 |

判定理由：`npm test`、`npx astro check`、`npm run build` 均通过。声明的证据文件存在，三条 `outputSha256` 与文件重算值一致。中英文首页首屏和页眉不再出现「查看作品」「查看血透室管理系统」及对应英文按钮。血透卡片栏目标题为「自研系统 / Self-built system」，可见作品名、三项环节、案例入口和「AI 生成内容」。`/apps/` 血透卡片不再出现「主打项目」，仍可进入案例页。390 宽首页无横向滚动，血透卡片与内容列同宽。页眉导航和 390 宽菜单仍可进入医学、AIGC、应用、关于和联系。首页仍把该案例放在首屏之后的重点卡片位置。公开路由、管理接口和播放白名单相对基线未改。

仍记为有条件通过的原因：残余问题均为建议级，不影响本次核心正确性，由项目负责人裁决。包括 1280 宽首页存量 8px 横向尺寸差、负责人尚未目视确认本地改后页面、本变更尚未部署，以及 `change.json.status` 仍为 `in_progress`。

## 二、验收依据逐项结果

| # | 验收项 | 结果 | 依据/证据 | 问题说明 |
| --- | --- | --- | --- | --- |
| 1 | 打开中文或英文首页，首屏和页眉不再出现「查看作品」「查看血透室管理系统」及对应英文按钮 | 通过 | 本地 `/` 与 `/en/` 在 390 和 1280 宽均无 `.home-hero__actions`、`.nav-cta`；构建产物 `dist/index.html`、`dist/en/index.html` 不含上述文案 | `/aigc/` 列表仍有作品卡片内「查看作品」文本链，不属于首页首屏或页眉 |
| 2 | 打开中英文首页血透卡片，不出现「主打项目 / Flagship project」，栏目标题为「自研系统 / Self-built system」，并能看到作品名、三项环节和案例入口 | 通过 | 中文卡片可见「自研系统」「血透室管理系统」「排班与机位」「透析工作台」「质控报表」「查看产品案例」；英文卡片可见 `Self-built system`、`Hemodialysis Unit Management System`、`Scheduling`、`Treatment workspace`、`Quality reporting`、`Read the case study` | 无 |
| 3 | 打开 `/apps/`，血透作品卡片不再出现「主打项目」标签，仍可进入案例页 | 通过 | `/apps/` 390 与 1280 宽卡片文案含「AI 生成内容」「查看产品案例」，不含「主打项目」；点击后进入 `/apps/hemodialysis-management-system/` | 无 |
| 4 | 用 390 宽和 1280 宽打开首页，血透卡片不超出内容列，页面无横向滚动 | 通过 | 390 宽：卡片 left 28、right 362、width 334，与内容列一致，`scrollWidth` 等于 `clientWidth` 390。1280 宽：卡片 left 24、right 1241、width 1217，与内容列一致 | 1280 宽首页 `scrollWidth` 1273、`clientWidth` 1265，尝试横向滚动后 `scrollX` 为 8。来源是存量 `.home-contact`，见第九节。血透卡片未超出内容列，不记为本变更阻塞 |
| 5 | 打开任意公开页，页眉仍可通过导航或菜单进入医学、AIGC、应用、关于和联系 | 通过 | 1280 宽 `/`、`/en/`、`/apps/`、`/medical/`、`/contact/` 页眉含上述入口。390 宽打开菜单后，中文为首页、医学专业作品、AIGC 创作、应用与产品、关于我、联系合作；英文对应 Home、Medical Works、AI Creations、Apps & Products、About、Contact | 无 |
| 6 | 首页仍重点推荐 P-01 血透案例 | 通过 | 中英文首页在首屏之后仍渲染 `#flagship` 血透卡片，案例入口分别指向 `/apps/hemodialysis-management-system/` 与 `/en/apps/hemodialysis-management-system/` | 可见标签已按负责人要求改为「自研系统」，不再显示「主打项目」 |
| 7 | C4：`aiGenerated: true` 的作品在标题附近显著显示「AI 生成内容」 | 通过 | 血透作品 `aiGenerated: true`。首页卡片标题上方显示「AI 生成内容」/`AI-generated content`；`/apps/` 卡片和案例页同样可见 | 本变更把首页卡片旧文案「展示内容含 AI 辅助」改为全站统一的「AI 生成内容」 |
| 8 | C3：全站不出现医院名称与行政职务 | 通过 | 构建产物未检出「副主任医师」。抽查首页、应用列表、案例页、医学列表未见医院名称或行政职务 | `src/config/resume.ts` 仍保存职称字段，公开页未渲染 |
| 9 | 自动验证命令实际执行 | 通过 | 见第四节 | 无 |
| 10 | 证据链与哈希 | 通过 | `change.json.evidence` 所列 13 个路径均存在；三条 `outputSha256` 与文件重算值一致 | 无 |
| 11 | 契约冻结：公开路由、管理接口、播放白名单 | 通过 | 相对 HEAD，`src/pages`、`src/utils/video.ts`、`src/components/VideoPlayer.astro`、`server`、`package.json` 无差异 | 无 |
| 12 | 安全核查 | 通过 | 改动文件未发现硬编码密钥。四类安全证据存在。独立复跑 `npm audit --omit=dev` 仍为既有 4 个 moderate 级 `css-what` 公告 | 见 OI-003，本变更未改依赖 |
| 13 | 治理检查 | 通过 | 写入本文件前：PASS=23 FAIL=1 SKIP=2，失败项为缺少 `acceptance.md`。写入后：PASS=27 FAIL=0 SKIP=2 | 状态仍为 `in_progress` |
| 14 | 生产只读对照：本变更尚未上线 | 通过 | `https://douyacai.cn/` 返回 200，页面仍含「查看作品」「查看血透室管理系统」「主打项目」、`nav-cta`、`home-hero__actions`，不含「自研系统」 | 未上线不记为已发布 |

## 三、流程完备性检查

变更要素：齐全。`index.json` 已登记 `CHG-011-home-cta-flagship`，目录、档位 `strict`、状态 `in_progress`、Owner 与 `change.json` 一致。验收对象按指定 ChangeId 定位，未按目录排序或最大编号推断。`summary.md`、`test-report.md`、`review.md`、`rollback.md`、`change.json` 均存在。`change.json` 含 `id`、`title`、`tier`、`status`、`owner`、`riskLevel`、`approval`、`verification`、`evidence`、`rollback`，严格档另含 `cost`。`approval.acceptance` 仍为空，不能当作验收完成。

证据链核验：

| 路径 | 结果 |
| --- | --- |
| evidence/test-output.txt | 存在；SHA256 `945f6b23a55b509278283c571f3cad55b10f42eb3ca206fd7743706d3186ca55` 匹配 |
| evidence/check-output.txt | 存在；SHA256 `ba875eca9e9267c68ab8e6ca38f790cfa9bbcab59d04da27e42aada282c35212` 匹配 |
| evidence/build-output.txt | 存在；SHA256 `4c11e2a837b1a6580e93cce6e9f432a3b597a1f785f687f7d6d79623fd0ca376` 匹配 |
| evidence/browser-check.txt | 存在 |
| evidence/rollback-check.txt | 存在；回滚范围限定为本变更改动文件，未要求删除整个 `src/styles/mobile/` |
| evidence/home-390-hero.png、home-390-feature.png | 存在 |
| evidence/home-1280-hero.png、home-1280-feature.png | 存在 |
| evidence/security/secrets-scan.txt | 存在 |
| evidence/security/deps-audit.txt | 存在 |
| evidence/security/permission-matrix.md | 存在 |
| evidence/security/data-leak-check.md | 存在 |

工作区另有 `README.md`、`.harness/rules/项目定制.md`、`.cursor/`，以及 `.harness/wiki/业务模型.md` 中的部署说明句子，不属于本变更声称范围。本变更相关的 wiki 句子是首页按钮删除和血透卡片改称「自研系统」。本次独立测量截图未写入 `evidence/`，因为本角色不得改证据文件。

## 四、自动验证结果

工作目录：`E:\个人网站`。本次复跑输出未回写 `evidence/`，哈希核验针对变更目录中已归档文件。

| 命令 | 结果 | 关键输出摘要 |
| --- | --- | --- |
| `git rev-parse HEAD` | 通过 | `3e1a1d21fa2655423b5fb49a18f302dab1fd3646`，与指定基线一致 |
| `npm test` | 通过 | 29 项全部通过，fail 0 |
| `npx astro check` | 通过 | 68 files；0 errors，0 warnings，0 hints |
| `npm run build` | 通过 | 86 page(s) built |
| `pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId CHG-011-home-cta-flagship -Mode local`（写入前） | 未通过 | PASS=23 FAIL=1 SKIP=2。失败项为严格档缺少 `acceptance.md`。三条证据哈希匹配。状态合法 `in_progress` |
| `npm audit --omit=dev --registry https://registry.npmjs.org` | 命令退出码 1 | 既有 4 个 moderate 级 `css-what` 公告，与证据和 OI-003 一致。本变更未改依赖 |
| HTTP 本地预览 `http://127.0.0.1:4325/` | 通过 | 返回 200；首页含「自研系统」「AI 生成内容」「查看产品案例」，不含「查看作品」「查看血透室管理系统」「主打项目」 |
| 线上 `https://douyacai.cn/` | 只读核对 | 返回 200，仍为改前页面 |
| Cursor 内置浏览器 | 未能建立可用标签页 | 新建标签后导航报 view 不存在。改用本机 Chrome Headless，经 CDP 测量 `http://127.0.0.1:4325/` |
| Chrome Headless + CDP 测量 390 / 1280 | 通过 | 见第二节与第九节。测量文件在系统临时目录 |
| `pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId CHG-011-home-cta-flagship -Mode local`（写入后） | 通过 | PASS=27 FAIL=0 SKIP=2。`acceptance.md` 已存在，结论、验收人、日期三项内容门禁通过。SKIP 两项分别为未发布时 `release.md` 可选，以及严格档发布批准在未发布时暂不执行 |

失败命令：写入 `acceptance.md` 之前的治理检查因缺少本文件失败，属预期。`npm audit` 因既有 moderate 公告返回非零，不作为本变更功能失败。

## 五、领域规则与数据一致性核验

| 数据项 | 权威值 | 实现值 | 结论 |
| --- | --- | --- | --- |
| 首页血透栏目标题 | 负责人要求改为「自研系统 / Self-built system」 | `hemodialysisShowcaseCopy` 与页面一致 | 一致 |
| 血透作品名 | 「血透室管理系统」 / `Hemodialysis Unit Management System` | 首页卡片与案例页一致 | 一致 |
| 三项环节 | 排班与机位、透析工作台、质控报表；英文 Scheduling、Treatment workspace、Quality reporting | 中英文首页卡片一致 | 一致 |
| 案例入口 | 「查看产品案例」 / `Read the case study` | 首页卡片与 `/apps/` 卡片一致，并可进入案例页 | 一致 |
| 首页重点推荐 | 需求文档：P-01 在中英文首页重点推荐 | 首页首屏之后仍保留该卡片和案例入口 | 通过 |
| C3 医院名称与行政职务 | 全站不出现 | 公开构建页未检出「副主任医师」 | 通过 |
| C4 AI 标识 | 标题附近显著显示「AI 生成内容」 | 首页血透卡片、应用列表和案例页可见 | 通过 |
| C5 受众标识 | 页面显示专业或公众 | 案例页本次抽查仍可打开；本变更未改受众字段 | 未发现本变更引入的缺失 |
| 导航文案 | 医学、AIGC、应用、关于、联系 | 中英文页眉与菜单一致 | 一致 |
| 医学列表件数 | 医学列表只展示文字类讲义和解读 | 本地 `/medical/` 显示「24 件作品」 | 与既有实现一致 |
| 应用列表件数 | 已发布应用 | 本地 `/apps/` 显示「3 件作品」，首位为血透案例 | 一致 |

本变更不改作品正文、下载开关或播放白名单。医疗公式类数值不在本次范围。

## 六、契约冻结检查

完好。相对基线 HEAD，公开路由文件、管理接口、播放白名单和站点资源配置无差异。`VideoPlayer.astro` 仍只允许本站视频或 `player.bilibili.com/player.html`。`/resume/` 仍按既有规则存在。本变更改动集中在首页、页眉、血透卡片、应用列表卡片文案和对应样式。`.harness/wiki/业务模型.md` 中与本变更相关的句子已改成当前实现；同文件另有部署说明句子，不属于本变更。wiki `接口协议.md` 仍把 `hemodialysis-management-system` 列在隐藏作品示例中，属既有文档滞后，不是本变更引入的协议改动。

## 七、代码级抽查与安全核查

抽查范围：相对 HEAD 的 `src/views/HomeView.astro`、`src/layouts/BaseLayout.astro`、`src/components/HemodialysisFeature.astro`、`src/components/WorkCard.astro`、`src/i18n/ui.ts`、`src/utils/hemodialysisShowcase.ts`、`src/styles/global.css`、`src/styles/home.css`、`src/styles/mobile/home.css`。差异统计为 9 个源码文件；连同 wiki 相关句子共 10 个文件，+91 / −107。

当前实现：

1. `HomeView.astro` 首屏只保留身份、标题和介绍，已删除两个行动按钮。滚动提示仍指向 `#flagship`。
2. `BaseLayout.astro` 页眉只保留品牌、导航和语言切换，已删除 `nav-cta`。390 宽菜单仍列出全部导航。
3. `HemodialysisFeature.astro` 按栏目标题、AI 标识、作品名、说明、三项编号环节和案例入口排列，并设置 `box-sizing: border-box`。
4. `WorkCard.astro` 不再输出「主打项目」标签，`flagship` 为真时仍输出案例入口。
5. `ui.ts` 已删除页眉用的 `viewWorks`。`viewWork: '查看作品'` 仍供 AIGC 列表作品链使用。
6. 对应 `.nav-cta` 与 `.home-hero__actions` 样式已从 `global.css`、`home.css`、`mobile/home.css` 删除。

建议问题：

1. 1280 宽首页存在存量横向尺寸差，见第九节。
2. `tests/hemodialysis-showcase.test.mjs` 用例名仍写「主打展示」，断言本身只检查公开应用作品识别和路径，本次 29 项测试通过。
3. `change.json.status` 仍为 `in_progress`。
4. 开发证据 `browser-check.txt` 记录了 1280 宽 `scrollWidth` 1273、`clientWidth` 1265，但把该项写成「血透卡片未超出视口」，未单独标明页面仍可横向移动 8px。本次独立测量已补核。

安全核查：未发现本变更新增硬编码密钥、口令或令牌。管理端脚本未改。权限矩阵覆盖首页、页眉、应用列表、案例页、管理端写接口和视频播放。依赖审计沿用既有 4 个 moderate 级 `css-what` 公告，见 OI-003。未改 Nginx/HTTPS。

## 八、人工验收清单（如需项目负责人动手）

负责人尚未目视确认本地改后页面。本角色不代负责人确认，也不把未上线记为已发布。

1. 打开 `http://127.0.0.1:4325/`。判定标准：首屏无「查看血透室管理系统」「查看作品」；页眉无「查看作品」；血透卡片为「自研系统」，可见作品名、三项环节、「AI 生成内容」和「查看产品案例」。
2. 打开 `http://127.0.0.1:4325/en/`。判定标准：无 `View works`、`Flagship project`；卡片为 `Self-built system`，可见英文作品名、三项环节和 `Read the case study`。
3. 将窗口分别调到约 390 宽和 1280 宽，查看首页血透卡片。判定标准：卡片不超出内容列；390 宽页面无横向滚动。1280 宽若感觉页面可轻微左右移动，对照第九节存量联系区问题。
4. 打开 `http://127.0.0.1:4325/apps/`，点击血透作品。判定标准：卡片无「主打项目」，能进入 `/apps/hemodialysis-management-system/`。
5. 在 1280 宽查看页眉，在 390 宽打开菜单。判定标准：仍能进入医学、AIGC、应用、关于和联系。
6. 如需对照生产，只读打开 `https://douyacai.cn/`。判定标准：线上仍是改前页面。本变更尚未部署。

证据要求：负责人目视后书面回复即可。本报告不虚构负责人截图。

## 九、风险与残余问题

- 生产尚未发布本次改动。本次只验收本地源码、本地预览和本次构建产物。线上站点仍是更早的构建。
- 负责人尚未目视确认本地改后页面。
- 1280 宽中英文首页：`documentElement.clientWidth` 为 1265，`scrollWidth` 为 1273，执行 `window.scrollTo(80, 0)` 后 `scrollX` 为 8。血透卡片 left 24、right 1241、width 1217，与内容列一致，未超出。溢出来源是 `.home-contact`：`src/styles/home.css` 宽度 `min(1240px, calc(100% - 48px))`、左右 padding 28px，计算样式为 `content-box`，实测矩形 left 0、right 1273、width 1273。该规则在基线 HEAD 已存在，本变更未改 `.home-contact`。390 宽下 `src/styles/mobile/home.css` 已把联系区设为 `border-box`，页面无横向滚动。`/apps/`、`/medical/`、`/contact/` 在 1280 宽 `scrollWidth` 等于 `clientWidth`。此项属存量，不作为本变更阻塞。
- 去掉首屏按钮后，血透案例改由首页卡片、应用列表和导航进入。本次点击首页案例入口和应用列表卡片均可到达案例页。
- 严格档回滚未在工作区实际演练。`rollback-check.txt` 已写明本次核对未实际回退构建，因为当前变更尚未发布。
- 依赖中的 4 个 moderate 公告仍开放，见 OI-003。
- 有条件通过后的条件若需跟踪，应由后续角色登记欠账；本角色不改 `open-items.json`。
- Cursor 内置浏览器本次不可用，页面测量改用本机 Chrome Headless/CDP。

整改分级:

- 🔴阻塞：无。summary 五条要点在当前预览中成立；首页仍保留血透卡片和案例入口；未发现正确性、契约或红线失败。
- 🟡重要：无。1280 宽横向尺寸差属存量，且血透卡片未超出内容列。
- 🔵建议：负责人目视确认本地改后页面；1280 宽首页存量 `.home-contact` 横向尺寸差；测试用例名仍写「主打展示」；`change.json` 状态仍为 `in_progress`；本变更尚未部署。
