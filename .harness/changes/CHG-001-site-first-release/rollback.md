# CHG-001-site-first-release 回滚

| 字段 | 内容 |
| --- | --- |
| 触发条件 | 上线后出现合规事故、构建失败或主要路径不可用 |
| 回滚步骤 | 停止继续发布；将代码回退到上一成功构建对应版本；Cloudflare Pages 回滚到上一成功部署 |
| 验证方式 | 重新执行 `npm run build`，访问 `/`、`/medical/`、`/en/` |
| 最近验证日期 | 2026-12-19 |
| 验证证据 | `evidence/build-output.txt` |
