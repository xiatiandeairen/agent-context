---
name: agent-context
description: 项目上下文（AGENTS.md，.agents/context/ 下的 decisions.md、contracts.md、scenarios.md）的使用和维护。用于：改代码（修 bug、加功能、重构）前读相关上下文、交付前在同一提交里更新；新建或修改这些文档；体检这些文档。
---

# Agent Context

项目上下文是给 agent 读、从代码里倒推不出来的项目知识：`AGENTS.md`（`CLAUDE.md` 是它的软链）和 `.agents/context/` 下的决定记录 `decisions.md`、对外契约 `contracts.md`、核心场景 `scenarios.md`。改代码时把它用起来，交付时把它维护住，这些文档每条都按对应的规范写。

「步骤」一节按顺序做，每步做到完成判据才往下走；其余各节每条写成"情形：效果"。

## 步骤

1. 读：动手前按下表读和任务相关的那份；仓库没有这份就跳过。完成判据：说得出读了哪份、里面有没有和这次任务相关的条目。

   | 任务 | 读 |
   | --- | --- |
   | 出方案、加机制、改架构，或决定不做某事 | `.agents/context/decisions.md` |
   | 改对外命令、输出、数据格式，或判断一处改动算不算契约变化 | `.agents/context/contracts.md` |
   | 定验收、判断改动影响哪些使用场景 | `.agents/context/scenarios.md` |

2. 连带改：代码改完，按「连带改什么」逐行对一遍，碰到的情形在同一个提交里改；新写或改的条目按对应规范的「每条的形状」写（[AGENTS.md](references/agents.md)、[decisions.md](references/decisions.md)、[contracts.md](references/contracts.md)、[scenarios.md](references/scenarios.md)）。完成判据：表里每行都判过碰到没碰到，碰到的已改。
3. 机器检查：跑 `scripts/check <仓库根>`；改动已经提交过的，加 `--base <分支起点>`，否则过时提醒只看得到没提交的部分。FAIL 改到通过；`过时` WARN 逐条打开那一行，和改后的代码对一遍，不符就改。完成判据：没有 FAIL，每条 WARN 都有结论。
4. 语义检查（只在这次改了给 agent 读的文档时）：派一个子 agent，只给它改到的文档对应的规范和这些文档的 diff，让它只查 diff 改到的条目，每条一行判决：列为条目、收什么、形状、对、可达、唯一、有效，各填 ✓ 或 ✗，✗ 写缺什么。有 ✗ 先改再重判。没有子 agent 的环境自己判，表头标"非独立"。完成判据：你自己数一遍 diff 里的改动条数，等于判决表行数，且没有 ✗。
5. 交付：报告里放判决表和 check 结果；没改上下文时写"上下文无需改"和理由（对过哪几行连带改）。完成判据：用户不打开 diff 就看得到这次上下文改了哪几条、每条的判决。

## 通用四项

每条给 agent 读的文字都要：

- 对：写的事实和代码一致，写出的路径存在。
- 可达：该读的时候读得到，有指针指过来，措辞能在该触发时触发。
- 唯一：一个意思只在一处，改一处就改全。
- 有效：每一句都改变 agent 的行为，没有模型默认就会做的、只禁止不给做法的、用弱词凑数的。

## 边界

一条信息写进项目上下文，要三问都答"是"：从项目里（代码、配置、git、约束、`--help`）倒推不出来吗？不容易变吗？这里是它唯一的真源吗？任一问答"否"，按下表找它的家；只有落到最后四行才写进项目上下文。

| 信息 | 家 | 文档里怎么写 |
| --- | --- | --- |
| 值、默认值、字段、枚举、命令参数、目录结构、技术栈、选定的做法 | 代码、配置、`--help`、目录本身 | 只写名字或入口命令 |
| 要长期守的要求、不变量，以及为什么 | 约束和它的 `why`（agent-verify）、检查、测试、lint、hook | `AGENTS.md` 写一行"由哪个检查兜底" |
| 只有改某处代码时才会踩的坑 | 那处代码的注释 | 不写；多处代码都会踩的才进 `AGENTS.md` |
| 做过什么、什么时候做的 | git 历史 | 不写 |
| 版本目标、暂缓的事 | issue 系统：milestone、issue | 不写；暂缓的事在 issue 正文写触发条件 |
| 用例表、验收记录、进度、计划 | 约束、验证报告、git、issue | 不写，也不建这类文档 |
| 一次任务的请求和执行结果 | 执行记录 `.agents/feature/`、`.agents/bugfix/` | 不写，也不在 `AGENTS.md` 里引用 |
| 给人看的介绍、安装、设计文档 | README、`docs/` | 不写，也不在 `AGENTS.md` 里引用 |
| 只对某台机器或某个人成立（换一个人在这个仓库干活不必遵守） | memory、用户级全局指令 | 不写进项目 |
| 职责范围、决策偏好、先问人、经验教训，以及其他在仓库里干活需要、检查兜不住的 | `AGENTS.md` | 见 [agents.md](references/agents.md) |
| 考虑过但没选的做法、接受的局限 | `.agents/context/decisions.md` | 见 [decisions.md](references/decisions.md) |
| 哪些对外的面算契约，改了要谁拍板 | `.agents/context/contracts.md` | 见 [contracts.md](references/contracts.md)；具体值仍以代码和 `--help` 为准 |
| 产品层面的核心场景：谁在什么情形下用、现在是什么效果 | `.agents/context/scenarios.md` | 见 [scenarios.md](references/scenarios.md) |

## 连带改什么

| 情形 | 改 | 不改 |
| --- | --- | --- |
| 否掉一个做法、下线一个功能，或决定不修一个局限 | `decisions.md` 加一行 | — |
| 采用了 `decisions.md` 里否掉的做法 | 删掉那一行，当初选的做法写进新决定的"否掉的做法" | — |
| 对外命令、输出、退出码、数据格式变了 | 代码和测试；给调用方的 `SKILL.md` 说明，以及 expect 或输入引用了这些行为的 eval 场景；新增或去掉一个契约面时改 `contracts.md`；场景的效果变了改 `scenarios.md` | `AGENTS.md`，除非入口命令或完成标准变了 |
| 新增一条硬约束 | 先加检查，再在 `AGENTS.md` 写一行并注明检查 | — |
| 踩到一个坑 | 能做成检查就做检查；做不成时，项目级写进 `AGENTS.md` 的经验教训，调用方会踩的写进 `SKILL.md`，只对本机或本人成立的交给 memory | — |
| 新增一份给 agent 读的材料（skill、脚本、附属文档） | 先并入主题相同的现有文件；确需新建时，`AGENTS.md` 的"做什么读什么"加一行 | 给人看的文档不加 |
| 项目或模块的职责变了 | 该目录 `AGENTS.md` 的职责范围；分界另一侧的模块也有 `AGENTS.md` 时一起改 | — |
| 目录、技术栈变了 | 只修失效的指针 | 不补目录树、技术栈 |
| 新建 `.agents/context/` 下的文件 | `AGENTS.md` 的"做什么读什么"加一行指向它（由 `scripts/check` 兜底） | — |
| `AGENTS.md` 超 200 行 | 只和某个目录有关的下沉到该目录的 `AGENTS.md`，只影响一处代码的挪到那处注释 | — |

顺序：先改源（代码、检查），再改指向它的文字，放在同一个提交里。

## 写和体检

- 新建或修改某份文档：先读它的规范，产出的每条都符合「收什么」和「每条的形状」；`.agents/context/` 下文件的语言跟 `AGENTS.md`。问题引用写"<文档>·<块或条目>·<要素>"，如"decisions·形状·证据"、"agents·硬约束"。
- 体检已有文档：按 [audit.md](references/audit.md) 出清单，用户确认后再改。
