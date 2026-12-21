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

也可以启动本机内容管理端：

```bash
npm run admin
```

打开 `http://127.0.0.1:4322/`，使用 `.env` 中的 `ADMIN_PASSWORD` 登录。可修改作品、更换透析宣教视频/讲义/封面，并上传头像与简历 PDF。管理端默认只监听本机，不进入公开静态站。

- 仅 `status: published` 会公开
- 指南原文不要放入仓库
- 联系邮箱、GitHub、简历 PDF 也可在管理端「站点资料」中更新。联系页同时展示微信二维码 `/images/wechat-qr.jpg`。
- 视频主平台为 B 站：作品里填 BV 号即可站内播放；抖音、小红书填写对应链接后显示跳转按钮

## 验证

```bash
npm test
npx astro check
npm run build
```

## 当前交付状态（2026-12-19）

- 关于我与简历已合并到 `/about/`。公开页默认不展示姓名、职称和教育经历，展示工作经历与擅长领域。自研血透室管理系统只写在擅长领域。简历版块声明如需要简历请联系我。简历 PDF 去除医院名称、行政职务、电话与住址。
- 作品库中通过 C1–C7 检查的讲义、课件预览、宣教内容、AIGC 图像与临床小工具已写入站点。医学讲义与指南解读详情页提供个人整理后的全文，可在线阅读，不提供下载。如需本人整理稿，读者通过联系页来信说明用途。`99_待确认`、指南原文 PDF、带医院落款课件、未脱敏系统截图未上线。
- 世界肾脏日短片因字幕乱码暂不公开。
- 站点头像已更换为负责人提供的证件照。
- GitHub 仓库：https://github.com/jige84/personal-website 。公开站点部署在阿里云轻量应用服务器 `Ubuntu-duwg`（新加坡 `ap-southeast-1`，公网 `8.219.52.93`），域名 `https://douyacai.cn`。站点文件目录为 `/var/www/ren-personal`。
- 本机内容管理端：`npm run admin`，地址 `http://127.0.0.1:4322/`。
- 视频主平台定为 B 站：作品填写 BV 号后详情页嵌入播放器。AIGC 列表页单独展示「宣教视频」栏；医学专业作品列表只保留文字类讲义和解读。当前公开 4 条 B 站成片，详情在 `/aigc/{slug}/`。抖音、小红书先做跳转。尚未填写 BV 号的已发布视频仍可用本地 MP4 过渡播放。
- 站点根地址为 `https://douyacai.cn`，写在 `astro.config.mjs` 与 `public/robots.txt`。

## 治理

开发前阅读 `.harness/README.md`。
