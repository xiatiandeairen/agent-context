<div align="center">

# agent-context

**Keeps the documents your coding agent reads before it decides: `AGENTS.md`, the options you turned down, and the interfaces others depend on.**

The agent reads the part that matters before it changes code, and corrects it in the same delivery.<br>
A script finds broken links, duplicated rules and lines whose code has changed.

[![Release](https://img.shields.io/github/v/release/xiatiandeairen/agent-context?color=2b7bb9)](https://github.com/xiatiandeairen/agent-context/releases)
[![Python](https://img.shields.io/badge/python-3.9%2B-3776ab?logo=python&logoColor=white)](skill/scripts/check)
[![Claude Code skill](https://img.shields.io/badge/Claude%20Code-skill-d97757)](skill/SKILL.md)
[![License](https://img.shields.io/badge/license-MIT%20%2F%20Apache--2.0-blue)](#license)

English · [简体中文](README.zh-CN.md)

[Quick start](#quick-start) · [Usage](#usage) · [How it works](#how-it-works) · [FAQ](#faq)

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

<sub>Real output on the sample project [`evals/files/clean`](evals/files/clean) after editing `src/router.ts`; paths are shortened. The skill and the script speak Chinese. The checks are: the `CLAUDE.md` link, the length of `AGENTS.md`, and whether it points to the other two documents. The last line says "line 5 of contracts.md names src/router.ts, which has changed since HEAD; read that line again".</sub>

## Contents

- [Why agent-context](#why-agent-context)
- [Quick start](#quick-start)
- [Usage](#usage)
- [How it works](#how-it-works)
- [What it touches](#what-it-touches)
- [FAQ](#faq)
- [Contributing](#contributing)
- [License](#license)

## Why agent-context

Some things cannot be worked out from the code: what is out of scope, what you tried and dropped, who breaks when a format changes. When they are not written down, the agent suggests the dropped idea again. When everything is written down, nobody reads it, and half of it is out of date.

| Problem | What agent-context does |
| --- | --- |
| The agent brings back an approach you turned down | `decisions.md` keeps the options not taken, each with its evidence, its date and what would make you think again |
| It changes an output that a script elsewhere depends on | `contracts.md` lists what others depend on, who breaks, and who has to agree first |
| `AGENTS.md` grows into a second README | Each document has a specification of what belongs in it. The rest goes to its real home: code, tests, issues or git history |
| The documents fall behind the code | What a change makes wrong is fixed in the same delivery, and `check` points out lines whose files have changed |

Boundary: only what an agent needs for a decision and cannot find in the code. Product behaviour, plans, progress and design documents stay out.

## Quick start

```bash
git clone https://github.com/xiatiandeairen/agent-context
cd agent-context
mkdir -p ~/.claude/skills
ln -s "$PWD/skill" ~/.claude/skills/agent-context
```

Then, in Claude Code inside your project, say "audit the agent docs of this repository". You get a list of what to keep, move, fix or delete, with file and line; nothing changes until you confirm. From then on the agent reads the documents before it changes code.

To stay on a release instead of the latest commit, run `git checkout v0.1.0` in the clone. The script needs Python 3.9 or later and nothing else.

## Usage

Talk to the agent:

| You say | What happens |
| --- | --- |
| "Fix this bug", in a repository with `AGENTS.md` | Reads the parts that matter first; if the change makes a line wrong or something was turned down, updates it and lists each edit for you to review |
| "Write an `AGENTS.md` for this project" | Collects first-hand sources, shows you what it would write, and creates the files once you agree. What has no source is listed instead of written |
| "Audit the agent docs" | The mechanical checks, then every line judged against its specification, in three groups by severity |

Or run the script yourself:

```bash
skill/scripts/check <repository>                      # compares with HEAD: what is not committed yet
skill/scripts/check --base origin/main <repository>   # compares with where the branch started
```

| Result | Meaning | Next step |
| --- | --- | --- |
| `PASS` | Fine | Nothing |
| `FAIL` | A broken link, a `CLAUDE.md` that is not a link to `AGENTS.md`, more than 200 lines, a rule repeated in a subdirectory, or a document `AGENTS.md` does not point to | Fix it |
| `WARN` | A line names a file that has changed | Read the line again; it may still be right |
| `SKIP` | Could not be checked, for example outside a git repository | Nothing |

The exit code is 1 when anything is `FAIL`, otherwise 0.

## How it works

```mermaid
flowchart LR
    T["a change to the code"] --> R["AGENTS.md says<br/>which document to read"]
    R --> D["decisions.md<br/>turned down, accepted limits"]
    R --> K["contracts.md<br/>who depends on what"]
    D --> W["the agent changes the code"]
    K --> W
    W --> Q{"is a line now wrong<br/>or missing?"}
    Q -- "no" --> E["deliver"]
    Q -- "yes" --> U["fix it in the same delivery,<br/>run check"]
    U --> E
```

- **`AGENTS.md`** is loaded in every session, so it only holds the scope, what "finished" means, hard constraints, preferences, when to ask first, and lessons no check can catch. `CLAUDE.md` is a link to it.
- **`.agents/context/decisions.md`** and **`contracts.md`** are read when the task calls for them.
- **Every line has to pass four questions**: is it true, will it be found when needed, is it the only copy, and does it change what the agent does?
- The specifications, with good and bad examples: [`agents.md`](skill/references/agents.md), [`decisions.md`](skill/references/decisions.md), [`contracts.md`](skill/references/contracts.md), [`audit.md`](skill/references/audit.md).

## What it touches

The agent edits `AGENTS.md`, `CLAUDE.md` and files under `.agents/context/`. It asks before creating them, and before touching documents you or the project say are not its to change. `check` only reads: your files, and `git` to see what has changed. Nothing is sent anywhere.

## FAQ

<details>
<summary><b>I already have a long CLAUDE.md. Do I start over?</b></summary>

No. Ask for an audit. It says line by line what to keep, what to move and what the code already tells, and changes only what you confirm.
</details>

<details>
<summary><b>Why not list the commands and the directory layout?</b></summary>

The agent can read those from the project, and a copy goes out of date. Every line of `AGENTS.md` is loaded in every session, so it has to earn its place.
</details>

<details>
<summary><b>Do my documents have to be in Chinese?</b></summary>

No. They keep the language of your `AGENTS.md`. The skill itself and the output of `check` are in Chinese.
</details>

## Contributing

Issues and pull requests are welcome. Before sending a change to `skill/`:

- Run `bash .agents/verify/constraints/skill/context-docs-in-sync/check.sh`. It makes sure the five places that name the documents agree.
- Compare the agent's behaviour before and after on the scenarios it affects in [`evals/evals.json`](evals/evals.json), and say in the pull request which ones you ran.

How versions are numbered and released is in [RELEASING.md](RELEASING.md).

## License

Licensed under either of [Apache License, Version 2.0](LICENSE-APACHE) or [MIT license](LICENSE-MIT) at your option.
