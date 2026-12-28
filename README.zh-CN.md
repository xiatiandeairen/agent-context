<div align="center">

# agent-context

**维护 agent 做判断前要读的文档：`AGENTS.md`、你否掉的做法、别人依赖的接口。**

改代码前先读相关的部分，交付时把变旧的一起改掉；<br>
一个脚本查出断掉的链接、重复的规则，以及所指代码已经改过的行。

[![Release](https://img.shields.io/github/v/release/xiatiandeairen/agent-context?color=2b7bb9)](https://github.com/xiatiandeairen/agent-context/releases)
[![Python](https://img.shields.io/badge/python-3.9%2B-3776ab?logo=python&logoColor=white)](skill/scripts/check)
[![Claude Code skill](https://img.shields.io/badge/Claude%20Code-skill-d97757)](skill/SKILL.md)
[![License](https://img.shields.io/badge/license-MIT%20%2F%20Apache--2.0-blue)](#许可证)

[English](README.md) · 简体中文

[快速开始](#快速开始) · [用法](#用法) · [原理](#原理) · [常见问题](#常见问题)

</div>

<br>

```console
$ skill/scripts/check ~/shopfront
PASS 软链 CLAUDE.md
PASS 篇幅 AGENTS.md 26 行
PASS 上下文指针 AGENTS.md
PASS 上下文指针 AGENTS.md
WARN 过时 .agents/context/contracts.md:5 写出的 src/router.ts 在 HEAD 之后改过，复核这一行
```

<sub>在样例项目 [`evals/files/clean`](evals/files/clean) 里改了 `src/router.ts` 之后的真实输出，路径缩短过。</sub>

## 目录

- [为什么用 agent-context](#为什么用-agent-context)
- [快速开始](#快速开始)
- [用法](#用法)
- [原理](#原理)
- [它会动什么](#它会动什么)
- [常见问题](#常见问题)
- [参与贡献](#参与贡献)
- [许可证](#许可证)

## 为什么用 agent-context

有些事从代码里看不出来：什么不归这里管、试过又放弃了什么、改一个格式会坏掉谁。不写下来，agent 会把放弃过的做法再提一遍；什么都写，又没人读，还有一半是过时的。

| 问题 | agent-context 怎么解决 |
| --- | --- |
| agent 又提起你否掉的做法 | `decisions.md` 记没选的做法，每条带证据、日期，以及出现什么情形才重新考虑 |
| 它改了一个输出，别处的脚本正依赖它 | `contracts.md` 列出哪些有人依赖、改了会坏掉谁、改之前要谁同意 |
| `AGENTS.md` 越写越像第二份 README | 每份文档都有规范写明收什么；其余的放回该在的地方：代码、测试、issue 或 git 历史 |
| 文档跟不上代码 | 这次改动让哪行过时，就在同一次交付里改掉；`check` 会指出所指文件已经改过的行 |

边界：只收 agent 做判断要用、又从代码里找不到的。产品行为、计划、进度、设计文档都不收。

## 快速开始

```bash
git clone https://github.com/xiatiandeairen/agent-context
cd agent-context
mkdir -p ~/.claude/skills
ln -s "$PWD/skill" ~/.claude/skills/agent-context
```

然后在你项目的 Claude Code 里说"体检这个仓库的 agent 文档"。你会得到一份清单，逐行写明保留、挪走、修正还是删除，带文件和行号；你确认之前什么都不改。之后 agent 改代码前会先读这些文档。

想停在某个发布版，而不是跟着最新提交走，在克隆的目录里执行 `git checkout v0.1.0`。脚本只需要 Python 3.9 或更高版本。

## 用法

直接跟 agent 说：

| 你说 | 会发生什么 |
| --- | --- |
| 在有 `AGENTS.md` 的仓库里说"修这个 bug" | 先读相关的部分；改动让哪行不对了，或否掉了一个做法，就更新文档，并逐条列给你看 |
| "给这个项目写 `AGENTS.md`" | 先找齐一手来源，给你看准备写什么，你同意后才建文件；找不到出处的列出来，不写进去 |
| "体检 agent 文档" | 先跑机器检查，再逐行对照规范判断，按严重程度分三组 |

也可以自己跑脚本：

```bash
skill/scripts/check <仓库>                      # 和 HEAD 比：还没提交的改动
skill/scripts/check --base origin/main <仓库>   # 和分支的起点比
```

| 结果 | 含义 | 下一步 |
| --- | --- | --- |
| `PASS` | 没问题 | 不用管 |
| `FAIL` | 链接断了、`CLAUDE.md` 不是指向 `AGENTS.md` 的软链、超过 200 行、子目录重复了根目录的规则，或 `AGENTS.md` 没指向某份文档 | 改掉 |
| `WARN` | 某一行提到的文件改过了 | 重读那一行，它可能仍然是对的 |
| `SKIP` | 查不了，例如不在 git 仓库里 | 不用管 |

有 `FAIL` 时退出码是 1，否则是 0。

## 原理

```mermaid
flowchart LR
    T["要改代码"] --> R["AGENTS.md 写着<br/>该读哪份"]
    R --> D["decisions.md<br/>否掉的做法、接受的局限"]
    R --> K["contracts.md<br/>谁依赖什么"]
    D --> W["agent 改代码"]
    K --> W
    W --> Q{"有哪行不对了<br/>或缺了？"}
    Q -- "没有" --> E["交付"]
    Q -- "有" --> U["同一次交付里改掉，<br/>跑 check"]
    U --> E
```

- **`AGENTS.md`** 每次会话都会加载，所以只收职责范围、怎样算做完、硬约束、偏好、什么要先问人，和检查兜不住的教训。`CLAUDE.md` 是指向它的软链。
- **`.agents/context/decisions.md`** 和 **`contracts.md`** 在任务用得上时才读。
- **每一行都要过四问**：对不对、需要时读不读得到、是不是只有这一份、会不会改变 agent 的做法。
- 各份规范都带合格和违例的例子：[`agents.md`](skill/references/agents.md)、[`decisions.md`](skill/references/decisions.md)、[`contracts.md`](skill/references/contracts.md)、[`audit.md`](skill/references/audit.md)。

## 它会动什么

agent 会改 `AGENTS.md`、`CLAUDE.md` 和 `.agents/context/` 下的文件；新建之前先问你，你或项目写明不归它改的也先问。`check` 只读：读你的文件，用 `git` 看哪些改过。不向外发送任何东西。

## 常见问题

<details>
<summary><b>我已经有一份很长的 CLAUDE.md，要重写吗？</b></summary>

不用，让它体检。它会逐行告诉你哪些保留、哪些挪走、哪些代码里本来就有，只改你确认的。
</details>

<details>
<summary><b>为什么不收命令清单和目录结构？</b></summary>

这些 agent 从项目里就读得到，抄一份只会过时。`AGENTS.md` 的每一行每次会话都会加载，要值得占这个位置。
</details>

<details>
<summary><b>我的文档必须用中文吗？</b></summary>

不用，跟着你 `AGENTS.md` 的语言走。skill 本身和 `check` 的输出是中文。
</details>

## 参与贡献

欢迎提 issue 和 pull request。改 `skill/` 之前：

- 跑 `bash .agents/verify/constraints/skill/context-docs-in-sync/check.sh`，它保证写到文档名的五处说的是同一组。
- 在 [`evals/evals.json`](evals/evals.json) 里受影响的场景上对比改前改后的行为，并在 pull request 里写明跑了哪几个。

版本号怎么定、怎么发布见 [RELEASING.md](RELEASING.md)。

## 许可证

可任选 [Apache License, Version 2.0](LICENSE-APACHE) 或 [MIT license](LICENSE-MIT)。
