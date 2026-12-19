# 外部技术素材索引（ECC）

> 本文件是 `.harness/` 内**唯一**指向外部素材库（ECC）的入口。
>
> 它**不是规则文件**：不定义门禁、不改变流程、不产生证据、不参与 `check-governance.ps1` 检查。
> 唯一规则来源仍是 `.harness/治理契约.md`。本索引与契约冲突时，一律以契约为准，并须在当次变更的 `summary.md` 写明取舍理由。

---

## 一、素材库位置

- 本地路径：`E:\项目分析\ECC`
- 快照时间：2026-10-31（ECC v2.2.3）
- 说明：路径仅作文档记录。素材库被移动、删除或升级都不影响流程；路径失效时按「第五节第 5 条」处理，**不得自行下载或安装任何插件**。

## 二、四条硬规则

1. **只读，不复制**：需要时按路径读原文，**禁止**把 ECC 的 `rules/`、`hooks/`、`commands/`、`AGENTS.md` 复制进本项目 `.harness/`。理由：这些文件会另行定义与治理契约冲突的规则（如硬编码 80% 覆盖率、强制英文输出），破坏「契约唯一性」。
2. **不进证据链**：读素材**不算**验证。`evidence/` 里必须是本项目实际执行的命令与输出；引用外部素材不能替代实测记录。
3. **产物一律中文**：素材原文是英文，读得懂即可；写进 `summary.md`、`review.md`、`acceptance.md`、代码注释的内容必须中文。
4. **不升格为门禁**：引用写法是「参考 ECC `skills/xxx`（路径）」，**不得**写成「按 ECC 规范执行」或「符合 ECC 标准」。否则等于让外部文档变成第二条判据。

## 三、按阶段取用

| 阶段 | 本阶段要解决的问题 | 素材（相对素材库根） |
| --- | --- | --- |
| 1 需求分析 | 把模糊需求拆成可验证条目 | `agents/planner.md`（拆解与依赖识别，取方法不取其输出格式） |
| 2 方案设计 | 接口与数据结构取舍 | `skills/api-design/SKILL.md`、`agents/architect.md` |
| 3 任务拆分 | 任务粒度与依赖顺序 | `agents/planner.md` |
| 4 编码实现 | 各技术栈写法与坑 | 见第四节「按项目栈」 |
| 5 单元测试 | 该怎么写测试、覆盖什么 | `skills/react-testing/`、`skills/springboot-tdd/`、`agents/tdd-guide.md` |
| 6 代码评审 | 评审维度与防噪声 | `skills/security-review/SKILL.md`；评审方法已内化到本骨架 `skills/expert-reviewer/SKILL.md` |
| 7 集成测试 | 端到端流程怎么测 | `skills/e2e-testing/SKILL.md`、`agents/e2e-runner.md` |
| 8 预发验证 | 验证清单与退出条件 | `skills/verification-loop/SKILL.md` |
| 9 上线部署 | 部署、容器、回滚要点 | `skills/deployment-patterns/SKILL.md`、`skills/docker-patterns/SKILL.md` |
| 10 线上观测 | 观测指标与巡检项 | `skills/production-audit/SKILL.md`、`skills/canary-watch/SKILL.md` |
| 构建/编译报错 | 快速定位与修复顺序 | `agents/build-error-resolver.md` |

## 四、按项目栈取用

**血透室管理系统（React19 + TS5 + AntD6 / Express + PG16 + Redis7）**

| 主题 | 素材 |
| --- | --- |
| 组件与状态 | `skills/react-patterns/SKILL.md` |
| 前端测试 | `skills/react-testing/SKILL.md` |
| TS 类型纪律 | `skills/typescript-patterns/SKILL.md` |
| 后端分层与错误处理 | `skills/backend-patterns/SKILL.md` |
| 接口约定 | `skills/api-design/SKILL.md` |
| PG 索引与查询 | `skills/postgres-patterns/SKILL.md` |
| 缓存 | `skills/redis-patterns/SKILL.md` |
| 迁移 | `skills/database-migrations/SKILL.md` |

**StudyGuard（Spring Boot3 + Java17 / Android Kotlin / Vue3）**

| 主题 | 素材 |
| --- | --- |
| Spring 分层与事务 | `skills/springboot-patterns/SKILL.md` |
| Spring 安全 | `skills/springboot-security/SKILL.md` |
| Java 版本与测试 | `skills/springboot-tdd/SKILL.md`、`skills/java-coding-standards/SKILL.md` |
| JPA 映射与 N+1 | `skills/jpa-patterns/SKILL.md` |
| Kotlin 协程与流 | `skills/kotlin-patterns/SKILL.md`、`skills/kotlin-coroutines-flows/SKILL.md` |
| Android 分层 | `skills/android-clean-architecture/SKILL.md` |
| Vue3 组合式 API | `skills/vue-patterns/SKILL.md` |

**医疗业务视角（谨慎使用）**

| 主题 | 素材 | 注意 |
| --- | --- | --- |
| 临床决策支持 | `skills/healthcare-cdss-patterns/SKILL.md` | 阈值与评分必须回到权威指南核对，不得直接采信 |
| 病历/EMR 建模 | `skills/healthcare-emr-patterns/SKILL.md` | 同上 |
| 隐私合规 | `skills/healthcare-phi-compliance/` | **美国 HIPAA 法域**；国内对应《个人信息保护法》《数据安全法》，条文不可照抄 |

**讲义与文献**

| 主题 | 素材 |
| --- | --- |
| PubMed 检索 | `skills/scientific-db-pubmed-database/SKILL.md` |

## 五、使用方式

1. 只在对应阶段读，**不预读、不整目录复制**。
2. 只取与本次任务相关的段落，读完即用；不需要通读全文。
3. 结论用中文写进当次变更目录，不写进素材库。
4. 素材给出的命令不得直接执行；与项目栈不符时先改写再执行，执行结果才进 `evidence/`。
5. 路径失效或素材缺失：向项目负责人报告，**不得**自行克隆、安装或引入任何插件。

## 六、明确不要拿的东西

| 不要拿 | 原因 |
| --- | --- |
| `rules/`（122 个文件） | 与治理契约冲突：硬编码 80% 覆盖率、函数/文件行数阈值与 `rules/编码规范.md` 不一致 |
| `hooks/`（23 条） | 会把会话摘要写到 `~/.claude`，破坏「证据只落变更目录」；且 Windows 原生下其 POSIX 环境变量写法无法在 PowerShell 执行 |
| `commands/`（98 个斜杠命令） | 与七关并行会造成双流程；当前宿主工具也不支持该命令面 |
| `AGENTS.md` / `CLAUDE.md` | 是它自己的开场指令，会抢占本体系的七关开场规则 |
| `agents/*.md` 原文直接投喂 | 文件里写死了模型名与 Claude 专用工具名；要用必须先改写为中文角色定义并落到 `.harness/agents/` |

---

_v1.3 · 2026-10-31 · 外部素材只读索引，不定义规则、不产生证据_
