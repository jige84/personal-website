# CHG-007-aigc-education-videos

## 改什么

把 4 条宣教视频从医学专业作品改到 AIGC 创作页，并单独列出「宣教视频」栏。医学专业作品列表只保留讲义和指南解读等文字作品。

## 为什么

负责人确认这些成片属于 AIGC 展示，不应继续放在医学文字作品列表中。

## 用户故事

- 作为访问者，我希望在 AIGC 页单独看到宣教视频栏，并能直接播放。
- 作为访问者，我希望医学专业作品页只看到文字类讲义和解读。
- 作为访问者，我希望旧的医学视频地址仍能打开对应成片。

## 影响面

- 4 条视频的分类、详情路径、医学/AIGC 列表、首页入口文案
- 旧路径 `/medical/{slug}/` 与 `/en/medical/{slug}/` 重定向到 AIGC 详情
- 不改播放白名单和管理端鉴权

## 方案

- 4 条视频改为 `category: aigc`
- AIGC 列表页展示宣教视频栏，作品网格不再重复列出这些视频
- 医学列表只展示 `mediaType: document` 的作品
- 为旧医学视频路径增加重定向

## 验收要点

- Given 打开 `/aigc/`，When 查看页面，Then 出现宣教视频栏和 4 个播放窗口
- Given 打开 `/medical/`，When 查看列表，Then 不出现这 4 条视频，只保留文字作品
- Given 打开旧地址 `/medical/dialysis-fluid-education/`，When 访问，Then 转到 `/aigc/dialysis-fluid-education/`
- Given 打开 `/en/aigc/`，When 查看页面，Then 同样展示宣教视频栏

## 风险

- 分类变更会改变详情路径，需保留旧地址重定向
- 课件预览和展板不是文字作品，本次不进入医学列表；详情地址仍保留
