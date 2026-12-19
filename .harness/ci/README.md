# GitHub Actions 治理检查适配说明

## 用途

将本目录的 `github-governance.yml` 复制到业务项目的 `.github/workflows/governance.yml`，在 pull request 与默认分支推送时运行 `.harness/scripts/check-governance.ps1`。

本工作流**只做治理结构检查**，不代替业务测试，也不在 PR 中部署。

## 复制步骤

1. 确保项目已有 `.harness/scripts/check-governance.ps1` 与 `changes/index.json`
2. 复制：

```text
.harness/ci/github-governance.yml  →  .github/workflows/governance.yml
```

3. 按需启用分支保护：要求 `governance` job 通过后方可合并

## 项目命令登记

在各变更的 `change.json.verification.commands` 中可为条目增加可选字段 `kind`，取值仅限：

- `build`
- `test`
- `lint`
- `secret_scan`
- `dependency_scan`

PR / push 工作流**禁止** `release` / `deploy`。示例适配层默认对已声明命令输出 `[SKIP]` 提示，由项目另建专用 workflow 实际执行（避免母版假定 Node/Python/Java）。

未配置任何 `kind` 时输出 `[SKIP] 未配置项目命令`，**不失败**。

> **重要**：本工作流**不会真正执行** build/test/lint 等项目命令，只做治理结构检查并对已声明命令给出 `[SKIP]` 提示。业务仓库必须另建自有 CI 真正跑测试，避免误以为「governance 通过 = 测试已跑」。

## 严格项目发布审批

生产发布请另建受保护的 `workflow_dispatch` 工作流，绑定 GitHub Environment 人工审批。发布前须：

1. 变更状态为 `accepted`
2. 具备 `rollback.md` 与负责人发布批准
3. 本地或 CI 治理检查已通过

**本示例工作流不读取、不打印任何密钥或 Secrets。**

## 母版自测

在 AI 开发体系仓库内，工作流会识别 `templates/骨架` 作为 harness 根并检查示例变更。

### 欠账台账 job

本模板同时包含 `open-items` job：校验 `.harness/open-items.json` 并跑脚本自测，逾期即失败。
复制到项目后，记得在分支保护里把 `open-items` 设为 required check，否则只亮红灯、不拦合并。
