# Harness 工程化开发框架

> **本项目**：个人专业品牌与数字作品展示平台，**严格档**。2026-12-19 按场景 A 新项目纳入治理。
> - 项目定制规则：[`rules/项目定制.md`](rules/项目定制.md)
> - 实现事实：[`wiki/`](wiki/)
> - 变更索引：[`changes/index.json`](changes/index.json)

## 概述

路径、状态、角色、档位与门禁的唯一文字定义见 [`治理契约.md`](治理契约.md)。

## 治理检查

```powershell
pwsh -NoProfile -File .harness/scripts/check-governance.ps1 -ChangeId <CHG-ID> -Mode local
```

检查器自测：`pwsh -NoProfile -File .harness/scripts/tests/check-governance.tests.ps1`

## 使用方式

1. 通读 `治理契约.md`
2. 查阅 `wiki/`
3. 新功能先写入 `changes/index.json`，再创建 `CHG-NNN-功能短名/`
4. 每批验收前运行治理检查
