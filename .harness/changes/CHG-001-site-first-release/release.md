# CHG-001-site-first-release 发布草案

当前状态：尚未正式上线。本文件记录拟发布方案，等待负责人发布批准。

## 部署位置

Cloudflare Pages

## 部署方式

- 构建命令：`npm run build`
- 输出目录：`dist`
- 主分支更新后自动构建

## 回滚

见 `rollback.md`

## 上线后观测

- 首页、三大列表、一件详情、英文首页返回 200
- 合规标识仍可见

## 已知限制

- 本地预览已通过
- 本环境不是 git 仓库，GitHub 未登录，Cloudflare API 令牌未配置，独立域名尚未绑定
- 正式 Pages 部署仍待账号与仓库就绪后执行
