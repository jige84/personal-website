# CHG-009-mobile-home 代码评审

日期：2026-12-21
评审人 / 评审角色：独立代码评审
评审范围：`CHG-009-mobile-home` 当前源码与相对 `HEAD`（`948c4097cb55192d4468e75eac88690475ea804e`）的差异。文件包括 `src/components/HemodialysisFeature.astro`、`src/layouts/BaseLayout.astro`、`src/scripts/motion.ts`、`src/styles/home.css`、`src/views/HomeView.astro`、`src/styles/mobile/shell.css`、`src/styles/mobile/home.css`，以及本变更的 `rollback.md` 与 `evidence/rollback-check.txt`。本次评审针对当前代码，不改写历史验收记录。

角色说明：本角色只写入本文件，未改业务代码、`summary.md`、`test-report.md`、`acceptance.md`、`rollback.md`、`change.json`、`index.json`、wiki 或 `evidence/`。未提交 Git，未部署，未连接生产服务器。评审结论与验收结论分开。历史 `acceptance.md` 仍记录「不通过」，那是验收当时的记录，不作为本次评审对当前代码的结论。

## 四问

1. 手机和电脑是否分开样式？是。`src/styles/home.css` 已去掉原来的 `max-width: 979px` 覆盖段；手机首页规则在 `src/styles/mobile/home.css`，手机页眉规则在 `src/styles/mobile/shell.css`。`src/layouts/BaseLayout.astro` 第 3–7 行按桌面样式之后引入这三份移动端样式。
2. 手机首页关键块是否对齐、标题是否可读？本地预览 390 宽下，三行标题完整，两个按钮纵向且右边缘 356；`.feature`、`.home-wrap`、`.collection-card`、`.home-contact` 均为 left 28、width 334、right 362。
3. 桌面是否被带偏？1440 宽首次加载仍是全幅轮播叠加左侧文字；`.feature` 与 `.home-contact` 仍为 `content-box`，宽度分别为 1326 与 1296，与桌面原规则一致。`box-sizing: border-box` 只写在 `max-width: 979px` 内。
4. 有没有改播放、下载或管理端？没有。本变更只改首页展示、页眉、首页动效和精选页码。

## 对上次验收指出问题的复核

上次验收记录指出三项应修复问题。本次按当前源码和本地测量复核，不沿用验收当时的源码状态。

1. 血透卡片与首页联系区手机超宽：已关闭。`src/components/HemodialysisFeature.astro` 第 81–87 行在 `max-width: 979px` 下给 `.feature` 设置 `box-sizing: border-box`。`src/styles/mobile/home.css` 第 161–165 行给 `.home-contact` 设置 `box-sizing: border-box`。本地 390 宽实测两者均为 `border-box`，并与内容列同宽 334。1440 宽下 `.feature` 计算样式仍为 `content-box`、padding `42px`、宽度 1326；`.home-contact` 仍为 `content-box`、padding `72px 28px`、宽度 1296。桌面盒模型未被这次补丁改写。
2. `motion.ts` 只在加载时读取宽度：已关闭。`src/scripts/motion.ts` 第 267–334 行的 `bindHomeLayoutMotion` 先按当前 `matchMedia('(min-width: 980px)')` 应用布局动效，再在第 334 行监听 `change`。每次重算前会先 `kill` 旧的首屏视差和精选钉住，并去掉 `is-pinned`、清掉内联 transform。本地关闭减少动态效果后：1440 首次加载 `is-pinned` 为 true、`.pin-spacer` 为 1、轮播 `absolute`；改为 390 后 `is-pinned` 为 false、`.pin-spacer` 为 0、轮播 `relative` 且 transform 为 `none`；再改回 1440 后钉住恢复。390 首次加载再改为 1440，钉住也能恢复。连续在 1440 与 390 之间切换 5 次，`.pin-spacer` 始终只在桌面宽度为 1、手机宽度为 0，未见重复钉住或残留视差。
3. 回滚误删整个 `src/styles/mobile/`：已关闭。当前 `rollback.md` 写明只删除 `shell.css` 与 `home.css`，保留 CHG-010 的 `pages.css`。`evidence/rollback-check.txt` 第 8 行同样写明不要删除整个目录。按这两份材料执行，不会删掉 `pages.css`。本次未在工作区实际回退。

开发声称的另外两项里，联系页邮箱折行属于 `CHG-010-mobile-pages`，见该变更的 `review.md`。

## 发现清单

无阻塞项。按四问门禁与噪声控制，未写入无法定位、非本次引入、仅属风格偏好或后果说不清的条目。

- 🔴 必须修改：无
- 🟡 建议确认：无
- 🟢 可选：无

## 安全性审查

本变更是公开静态站的首页与页眉展示调整，未新增接口、鉴权、依赖或患者数据流。独立抽查当前改动文件，未发现硬编码密钥。`src/` 内按 `api_key` / `secret` / `password` / `token` 检索无命中。

四类安全证据均存在，本次未改写：

- `.harness/changes/CHG-009-mobile-home/evidence/security/secrets-scan.txt`
- `.harness/changes/CHG-009-mobile-home/evidence/security/deps-audit.txt`
- `.harness/changes/CHG-009-mobile-home/evidence/security/permission-matrix.md`
- `.harness/changes/CHG-009-mobile-home/evidence/security/data-leak-check.md`

证据结论与本次抽查一致：无新增明文密钥；权限矩阵覆盖公开首页、列表页眉、本机管理写接口和视频播放；未新增患者信息、医院名称或行政职务。依赖审计仍报告 4 个既有 moderate 级 `css-what` 公告，本变更未升级依赖。无高危项。

## 自动验证命令与结果

工作目录：`E:\个人网站`。本次复跑输出未写入 `evidence/`。

| 命令 | 结果 |
| --- | --- |
| `npm test` | 通过。29 项全部通过，fail 0 |
| `npx astro check` | 通过。68 files；0 errors，0 warnings，0 hints |
| `pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId CHG-009-mobile-home -Mode local` | 通过。PASS=27 FAIL=0 SKIP=2；状态 `in_progress` |
| `npm run build` | 未在本次评审重跑。`dist/index.html` 时间为 2026-12-21 09:19:50，晚于本次相关源码 09:16 的修改时间；构建产物已包含 `border-box`、精选页码和 `matchMedia` 的 `change` 监听 |

本地预览：Cursor 内置浏览器未能建立标签页，改用本机 Chrome Headless，经 CDP 测量 `http://127.0.0.1:4326/`。预览服务当时已在运行，HTTP `/` 返回 200。关闭 `prefers-reduced-motion` 后测量：

| 项 | 结果 |
| --- | --- |
| 首页 390 | 三行标题高度均为 39.97；按钮宽 322、右边缘 356；`.feature` / 内容列 / `.home-contact` 均为 left 28、width 334；`clientWidth` 与 `scrollWidth` 均为 390；轮播 `relative`；精选未钉住 |
| 首页菜单 390 | 展开后面板宽 390，7 项高度均为 44 |
| 首页 1440 | 轮播 `absolute`，标题 `nowrap`，横向精选按钮显示，精选钉住；`.feature` 与 `.home-contact` 保持桌面 `content-box` |
| 宽度切换 | 1440↔390 后钉住、轮播定位和 `.pin-spacer` 按当前宽度更新，连续切换未见重复 spacer |
| `/en/` 390 | 纵向首屏，无横向滚动，血透卡片与内容列同为 width 334 |

## 结论

结论：通过

本结论只评价当前代码是否达到可评审标准。评审通过不等于验收通过。历史验收记录仍为不通过；是否重新验收由独立验收角色根据当前代码另行作出，本文件不能替代 `acceptance.md`。
