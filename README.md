# 个人专业品牌与数字作品展示平台

中英文静态个人品牌网站。功能依据《需求文档.md》，合规执行 C1–C7。

## 本地运行

```bash
npm install
npm run dev
```

## 构建

```bash
npm run build
```

输出目录：`dist`

## Cloudflare Pages

- 构建命令：`npm run build`
- 输出目录：`dist`
- Node 版本：与本地一致即可

## 内容维护

新增一件作品：在 `src/content/works/` 增加 Markdown，并把封面等小文件放到 `public/`。

- 仅 `status: published` 会公开
- 指南原文不要放入仓库
- 联系邮箱、GitHub、简历 PDF 在 `src/config/site.ts` 填写

## 验证

```bash
npm test
npx astro check
npm run build
```

## 当前交付状态（2026-12-19）

- 对外名称与简历已接入：任计阁 / Ren Jige；公开简历去除医院名称、行政职务、电话与住址。
- 作品库中通过 C1–C7 检查的讲义、课件预览、宣教内容、AIGC 图像与临床小工具已写入站点；`99_待确认`、指南原文/全文译稿、带医院落款课件、未脱敏系统截图未上线。
- 世界肾脏日短片因字幕乱码暂不公开。
- 站点头像已更换为负责人提供的证件照。
- GitHub 仓库：https://github.com/jige84/personal-website ；国内正式托管平台尚未选定。
- 站点根地址当前为 `https://example.pages.dev`，正式域名就绪后需替换 `astro.config.mjs` 与 `public/robots.txt`。

## 治理

开发前阅读 `.harness/README.md`。
