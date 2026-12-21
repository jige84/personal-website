# CHG-010-mobile-pages 验收记录

验收对象: CHG-010-mobile-pages / 列表、详情、关于、联系页移动端独立样式
验收依据: `summary.md` 验收要点；`需求文档.md` 第五章成功标准与 C1–C7；`.harness/治理契约.md`；`.harness/rules/项目定制.md`；`.harness/agents/acceptance.md`

结论：有条件通过

验收人：验收工程师

日期：2026-12-21

角色说明：本次以独立验收身份执行复验，只验收、不开发。宿主工具无法做文件级权限隔离，因此在本文件记录角色切换、输入范围、写入文件与执行命令。输入范围仅限已登记变更 `CHG-010-mobile-pages` 及其目录产物、相关源码抽查、局域网预览访问日志 `C:\Users\up\.cursor\projects\e\terminals\540301.txt`、本地预览 `http://127.0.0.1:4326/` 与局域网预览 `http://192.168.31.229:4327/`。本角色只写入本文件。未改 `change.json` 状态，未提交 Git，未部署，未连接生产服务器改配置。`npm run build` 作为规定验证命令重新生成了 `dist`。本次测量截图只保存在系统临时目录，未写入 `evidence/`。

本次复验不沿用上次「有条件通过」结论，也不因代码评审「通过」或负责人书面「全部查看了，目测通过」而直接放行。负责人书面确认只作为人工目测依据。日志只证明资源投递。当前代码与当前预览仍由本角色独立测量。

## 一、验收结论

| 项 | 值 |
| --- | --- |
| 总体结论 | 有条件通过 |
| 通过率 | 13 / 13 项 |

判定理由：`npm test`、`npx astro check`、`npm run build` 与治理检查均通过；声明的证据文件存在，三条验证输出哈希与 `change.json` 一致。当前 390 宽下 `/aigc/` 与 `/medical/` 筛选面板高度 183.59px，且能看到第一件作品；详情页发布日期与受众并排，出处说明不再是嵌套卡片；抽查的 360/430 页面 `clientWidth` 等于 `scrollWidth`；1440 宽下侧栏、粘性信息栏和联系卡片保持桌面布局。当前 360 与 390 宽联系页邮箱完整单行显示，`mailto` 与 `data-copy-email` 仍是完整邮箱。

上次不能记为通过的原因是负责人尚未查看修复后的联系页邮箱和详情头部。本次独立核对日志：手机 `192.168.31.155` 在修复后构建上于 09:36:05 请求 `/contact/`，并取得 `BaseLayout.CUkqcjjr.css` 与 `ContactView...CIeS3H5d.js`；随后于 09:37:09 请求 `/aigc/`，09:37:51 请求 `/medical/`，09:37:53 请求 `/medical/ada-easd-2026-dm-notes/`。负责人随后书面回复「全部查看了，目测通过」。该项据此关闭。负责人本次未附新截图，本报告不虚构截图证据。

仍记为有条件通过的原因：残余问题均为建议级，不影响列表、详情、联系页核心正确性，由项目负责人裁决。包括分类按钮高度 36px、无头环境仍未能确认复制成功文案、关于页两段近义介绍、证据目录仍无关于页改后截图，以及 `change.json.status` 仍为 `in_progress`。

## 二、验收依据逐项结果

| # | 验收项 | 结果 | 依据/证据 | 问题说明 |
| --- | --- | --- | --- | --- |
| 1 | 390 宽打开 `/aigc/`，筛选面板不超过 200px，并能看到第一件作品 | 通过 | 本地筛选高 `183.59`，首条视频 `top=535.97`，位于首屏内；搜索框占位符「搜索作品」；「AI 生成内容」可见 | 无 |
| 2 | 390 宽打开 `/medical/`，筛选面板不超过 200px，并能看到第一件作品 | 通过 | 本地与局域网筛选高均为 `183.59`，首张作品 `top=473.63`，`clientWidth` 等于 `scrollWidth` | 无 |
| 3 | 390 宽打开详情页，发布日期与受众并排，出处说明不再嵌套卡片 | 通过 | `/medical/ada-easd-2026-dm-notes/`：发布日期 x=31、受众 x=203，y 均为 315.28；`.source-box` 背景透明，仅保留顶部分割线。临时截图可见日期与受众左右并排，出处说明不再套卡片 | 无 |
| 4 | 360 / 430 宽打开列表、详情、关于、联系及英文页，页面宽度等于视口，无横向滚动 | 通过 | 13 个路径 × 360 与 430：全部 `clientWidth === scrollWidth`。路径覆盖 `/`、`/medical/`、`/aigc/`、`/apps/`、`/about/`、`/contact/`、详情页，以及对应 `/en/` 页面 | `/aigc/` 分类胶囊可横滑，页面本身无横向滚动 |
| 5 | 1440 宽侧栏筛选、粘性信息栏、联系卡片尺寸与改动前一致 | 通过 | `/medical/` 列为 `240px 912px`，筛选宽 240、内边距 16px；详情侧栏 `sticky`、内边距 `22px`；联系卡片内边距 `48px 28px`，GitHub 按钮宽 `112.89` | 「与改动前一致」对照当前桌面规则和本次测量 |
| 6 | 关于、联系、英文列表在 390 宽可打开且无横向滚动 | 通过 | `/about/`、`/contact/`、`/en/contact/`、`/en/medical/` 在本次抽测中无横向滚动 | 关于页两段近义介绍属既有文案，见建议项 |
| 7 | 联系页邮箱在 360 / 390 宽完整可读，复制属性与 mailto 仍为完整邮箱 | 通过 | 360 宽邮箱高度 21，390 宽高度 23，可见文本均为 `ren15630076500@163.com`；`href` 为 `mailto:ren15630076500@163.com`；`data-copy-email` 同为完整邮箱。局域网 360 宽复测结果相同。临时截图可见邮箱单行完整显示 | 无头浏览器点击复制后，按钮文案未变为「已复制」，该环境未能确认剪贴板写入，见建议项 |
| 8 | 自动验证命令实际执行 | 通过 | 见第四节 | 无 |
| 9 | 证据链与哈希 | 通过 | `change.json.evidence` 所列 17 个路径均存在；三条 `outputSha256` 与文件重算值一致 | `evidence/test-output.txt` 中文可读性一般，见建议项 |
| 10 | 红线：医院名称、行政职务；AI 标注不被手机样式隐藏 | 通过 | 公开页未检出「副主任医师」；390 宽列表与详情可见「AI 生成内容」 | `pages.css` 的 `display: none` 只作用于筛选标题和分类滚动条 |
| 11 | 搜索框占位符 | 通过 | 中文页占位符为「搜索作品」 | 无 |
| 12 | 负责人真机查看修复后的列表筛选、详情头部、联系页邮箱 | 通过 | 日志：`/contact/` 09:36:05 取得修复后样式与 `ContactView...CIeS3H5d.js`；`/aigc/` 09:37:09；`/medical/` 09:37:51；详情页 09:37:53。负责人书面确认「全部查看了，目测通过」。本角色另独立复测筛选高度、详情并排和邮箱单行 | 负责人未附本次新截图。日志只证明修复后资源已送达，目测结论以负责人书面确认为准 |
| 13 | 治理检查 | 通过 | `check-governance.ps1 -ChangeId CHG-010-mobile-pages -Mode local`：PASS=27 FAIL=0 SKIP=2 | 状态仍为 `in_progress` |

## 三、流程完备性检查

变更要素：齐全。`index.json` 已登记 `CHG-010-mobile-pages`，目录、档位 `strict`、状态 `in_progress`、Owner 与 `change.json` 一致。`summary.md`、`test-report.md`、`review.md`、`rollback.md`、`acceptance.md`、`change.json` 均存在。`change.json.approval.acceptance` 仍预填批准人与日期；该预填不能当作验收完成。

证据链核验：

| 路径 | 结果 |
| --- | --- |
| evidence/test-output.txt | 存在；SHA256 `8c12befff6d588267ea9689268d0f1eaec05156d6e80ccd97b52a64ce3b791f7` 匹配 |
| evidence/check-output.txt | 存在；SHA256 `1d656f9a58e656b4f3a732ce8604e646b48993921f8b260c03fea404466a1d42` 匹配 |
| evidence/build-output.txt | 存在；SHA256 `1ab36cb7cbdde2d4ad3ab4c8c305834f11ca3f9f637e3a5cbfd9576cd2ddd54a` 匹配 |
| evidence/browser-check.txt | 存在 |
| evidence/rollback-check.txt | 存在；回滚范围限定为 `pages.css`、`BaseLayout` 引入和 `WorkFilters.astro` |
| evidence/aigc-390-before.png、aigc-390-after.png | 存在 |
| evidence/medical-390-after.png | 存在 |
| evidence/detail-390-before.png、apps-detail-390-after.png | 存在 |
| evidence/about-390-before.png | 存在；变更目录内仍无关于页改后截图 |
| evidence/contact-390-before.png、contact-390-after.png | 存在 |
| evidence/security/* | 四类文件均存在 |

本变更依赖 CHG-009 引入的手机页眉。当前 `src/styles/mobile/` 同时包含两笔变更的文件。CHG-009 当前回滚材料已改为只删除 `shell.css` 与 `home.css`。负责人本次未提交新截图。本次独立测量截图未写入 `evidence/`，因为本角色不得改证据文件。

## 四、自动验证结果

工作目录：`E:\个人网站`。治理检查、`npm test`、`npx astro check` 与 `npm run build` 与 CHG-009 同一次会话执行。

| 命令 | 结果 | 关键输出摘要 |
| --- | --- | --- |
| `pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId CHG-010-mobile-pages -Mode local` | 通过 | PASS=27 FAIL=0 SKIP=2；状态合法 `in_progress`；三条证据哈希匹配 |
| `npm test` | 通过 | 29 项全部通过，fail 0 |
| `npx astro check` | 通过 | 68 files；0 errors，0 warnings，0 hints |
| `npm run build` | 通过 | 86 page(s) built |
| HTTP 本地预览 `/medical/` `/aigc/` `/contact/` 及详情页 | 通过 | 构建完成后均返回 200；联系页含 `<wbr>`、完整 `mailto` 和 `data-copy-email` |
| HTTP 局域网预览上述路径 | 通过 | 构建完成后均返回 200 |
| 本地 Chrome Headless + CDP 测量 360 / 390 / 430 / 1440 | 通过 | 筛选高度、详情并排、无横向滚动、桌面侧栏与粘性栏、邮箱单行均符合 |
| 局域网 4327 抽测 `/medical/` 390 与 `/contact/` 360 | 通过 | 筛选高度 183.59，首件作品可见；邮箱单行，复制属性完整 |
| Cursor 内置浏览器 | 未能建立可用标签页 | 改用本机 Chrome Headless 通过 CDP 测量并截图 |
| 线上 `https://douyacai.cn/` | 只读核对 | 返回 200，`Last-Modified: Sun, 20 Dec 2026 09:45:02 GMT`，样式仍为 `BaseLayout.CQ-Nrj5L.css`，不是本次预览构建 |

失败命令：无。

本次复跑输出未回写 `evidence/`，哈希核验针对变更目录中已归档文件。

## 五、领域规则与数据一致性核验

| 数据项 | 权威值 | 实现值 | 结论 |
| --- | --- | --- | --- |
| 医学列表件数 | 医学列表只展示文字类讲义和解读 | 本地 `/medical/` 显示「24 件作品」 | 一致 |
| AIGC 件数 | 已发布 AIGC | 本地 `/aigc/` 显示「6 件作品」 | 一致 |
| 搜索占位符 | 中文「搜索作品」 | 页面 `placeholder` 一致 | 一致 |
| C2 出处说明 | 解读类作品有出处说明 | 详情页可见「出处与声明」及 ADA/EASD 2026 出处 | 通过 |
| C3 医院名称与行政职务 | 全站不出现 | 公开页未检出「副主任医师」 | 通过 |
| C4 AI 标识 | 标题附近显著显示「AI 生成内容」 | 390 宽医学列表、AIGC 列表与详情页可见该标注 | 通过 |
| C5 受众标识 | 页面显示专业或公众 | 详情页显示「专业内容 · 供医务人员参考」；AIGC 列表显示「科普内容 · 不替代诊疗建议」 | 通过 |
| C6 免责声明 | 公众作品与页脚 | AIGC 列表可见公众标识与不替代诊疗建议说明 | 通过 |
| 筛选面板高度 | summary：不超过 200px | `/aigc/` 与 `/medical/` 均为 183.59px | 通过 |
| 联系渠道 | 联系页展示邮箱、GitHub 与微信二维码 | 本地 360/390 联系页可见完整邮箱、复制、GitHub 与二维码 | 通过 |
| 联系邮箱 | 站点配置 `ren15630076500@163.com` | 可见文本、mailto、复制属性一致 | 通过 |

本变更不改作品正文、下载开关或播放白名单。医疗公式类数值不在本次范围。

## 六、契约冻结检查

完好。本次新增 `src/styles/mobile/pages.css`，并给搜索框增加占位符。公开路由、管理接口、播放白名单未改。`/resume/` 仍重定向到 `/about/`。接口协议中关于手机筛选紧凑布局的描述与当前实现相符。wiki 中部分隐藏作品名单与当前已发布构建不完全一致，属既有文档滞后，不是本变更引入的协议改动。

## 七、代码级抽查与安全核查

抽查范围：`src/styles/mobile/pages.css`、`src/layouts/BaseLayout.astro`、`src/components/WorkFilters.astro`、`src/views/ContactView.astro`、`src/styles/pages.css`。

当前实现：

1. 列表、详情、关于、联系的手机规则都在 `pages.css` 的 `max-width` 媒体查询内。`src/styles/pages.css` 桌面规则仍保留 1440 宽侧栏、粘性栏和联系卡片尺寸。
2. `ContactView.astro` 把可见邮箱拆成局部名、`@`、`<wbr>` 和域名；复制脚本继续读取 `data-copy-email`，不读取拆分后的可见节点。`pages.css` 第 299–303 行将 `.contact-mail` 设为 `overflow-wrap: break-word`、`word-break: normal`。
3. 详情信息在 819px 以下改为两列，出处框去掉嵌套背景。

建议问题：

1. `src/styles/mobile/pages.css` 分类按钮 `min-height: 36px`。本次 `/aigc/` 390 宽实测 4 个分类按钮高度均为 36。summary 未把 44px 写成列表页验收要点。
2. 变更目录证据中仍只有关于页改前截图。
3. 无头浏览器点击「复制邮箱」后，按钮文案仍为「复制邮箱」，未能在该环境看到「已复制」。复制属性与 mailto 未被改写。
4. 关于页两段介绍分别来自 `resumeContent.publicSummaryZh` 与 `ui.experienceText`，属既有文案。
5. `change.json.status` 仍为 `in_progress`。
6. 负责人书面确认覆盖了被点名的列表、详情和联系页，但未附新截图；英文内页与 1440 桌面也未列入本次点名页。这两类页面已由本角色独立测量通过。

安全核查：未发现本变更新增硬编码密钥。管理端脚本未改。依赖审计沿用既有 4 个 moderate 级 `css-what` 公告，见 OI-003。未改 Nginx/HTTPS。

## 八、人工验收清单（如需项目负责人动手）

上次要求负责人补看的修复后手机预览已经完成。负责人书面确认「全部查看了，目测通过」，覆盖被要求强制刷新的页面：`http://192.168.31.229:4327/`、`/en/`、`/medical/`、`/aigc/`、`/medical/ada-easd-2026-dm-notes/`、`/contact/`。本角色不把该书面确认扩展为负责人已提交截图，也不把未点名的英文内页和 1440 桌面记为负责人已确认。

仍可由负责人自行决定是否处理的建议项：

1. 分类按钮高度 36px。判定标准：不影响筛选可用性即可暂缓。
2. 复制邮箱成功文案。判定标准：真机点「复制邮箱」后，按钮应变为「已复制」，或至少能确认复制到的是完整邮箱。
3. 关于页两段近义介绍。判定标准：不影响阅读即可暂缓。

## 九、风险与残余问题

- 生产尚未发布本次改动。本次只验收本地构建与本地/局域网预览。线上站点仍是更早的构建。
- 负责人本次只提供书面目测确认，未附新截图。修复后视觉结论同时来自本次本地与局域网测量。
- 820–899px 时筛选也会使用紧凑布局，summary 已声明为预期。
- 严格档回滚未在工作区实际演练。本变更自己的回滚说明没有要求删除整个 `src/styles/mobile/`。
- 依赖中的 4 个 moderate 公告仍开放，见 OI-003。
- 本变更叠在 CHG-009 之上。当前 CHG-009 回滚材料已避免误删 `pages.css`。
- 有条件通过后的条件若需跟踪，应由后续角色登记欠账；本角色不改 `open-items.json`。

上次问题关闭情况：

- 「真机联系页邮箱末字母单独折行」：已关闭。当前预览按单行测得；负责人已在修复后真机查看联系页并书面确认目测通过。
- 「详情头部两列缺负责人截图」：负责人未补交截图；本地测量仍通过；负责人已打开修复后详情页并书面确认目测通过。本项按书面确认与独立测量记为通过。
- 「联系页缺少修复后手机打开记录」：已关闭。日志显示 09:36:05 已取得修复后联系页脚本。

整改分级:

- 🔴阻塞：无。summary 四条要点在当前预览中成立，联系页本地邮箱显示与复制属性完整，未发现正确性、契约或红线失败。负责人修复后真机确认已完成。
- 🟡重要：无。
- 🔵建议：分类按钮高度 36px；无头环境未能确认复制成功文案；关于页两段近义介绍；`change.json` 状态仍为 `in_progress`；负责人未附本次新截图，英文内页与 1440 桌面也未列入本次点名页。
