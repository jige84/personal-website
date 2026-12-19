# CI 与质量门禁技能（Unit Test CI）

## 技能描述

本技能用于配置和维护 CI / 质量门禁。Agent 确保检查项可被治理检查与项目自有流水线解释，**不假定**某一语言或 CI 产品。

阈值由项目在开工模板声明；未声明则按 `.harness/治理契约.md` 档位处理。下方 YAML 中的数字均为**由项目填写的示例**，不是母版强制值。

可与 `.harness/ci/github-governance.yml` 配合：治理检查始终可运行；`build`/`test`/`lint`/`secret_scan`/`dependency_scan` 由项目在 `change.json.verification.commands` 中用 `kind` 声明。

## 触发条件

- 代码提交到版本库
- 需要配置或调整 CI 流水线
- 质量门禁指标需要更新

## CI 流水线检查项

### 1. 编译检查
- 项目编译/构建通过（命令由项目声明）

### 2. 静态代码分析
- Lint / 格式检查按项目配置
- 复杂度等阈值：**由项目填写**（示例：圈复杂度上限由项目声明）

### 3. 单元测试
- 全部测试通过
- 覆盖率 / 超时：**由项目填写**（示例字段如下，须替换为项目值）

### 4. 安全扫描
- 依赖与敏感信息扫描：标准/严格档按治理契约必需；结果归档到变更 `evidence/`

### 5. 构建产物
- 构建成功；产物大小限制由项目声明

## 质量门禁配置（示例，由项目填写）

```yaml
quality-gates:
  compile:
    status: required
  lint:
    status: required
  unit-test:
    status: required
    coverage-min: "由项目填写，例：80%"
    core-coverage: "由项目填写"
    timeout: "由项目填写，例：5m"
  security-scan:
    status: required   # 标准/严格；轻量推荐
    severity-threshold: "由项目填写"
  build:
    status: required
    artifact-size-limit: "由项目填写，例：500MB"
```

## 执行步骤

1. 确认治理检查脚本可用：`scripts/check-governance.ps1`
2. 按项目命令执行构建/测试/扫描，结果写入变更目录
3. 任一 required 检查失败则阻断推进
4. 生成质量报告到 `test-report.md` / `evidence/`

## 输出物

- CI 执行日志（摘要落入 `evidence/`）
- `test-report.md` 更新

## 质量门禁

- [ ] 治理检查通过
- [ ] 所有项目 required 检查通过
- [ ] 无未豁免的高危扫描问题（按档位）
