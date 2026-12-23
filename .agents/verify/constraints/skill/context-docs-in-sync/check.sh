#!/bin/bash
# 约束：skill/context-docs-in-sync
# 退出码：0 过；1 拦；2 检查出错（文件或要读的小节找不到、解析不了）
# 判定：在当前目录的 skill/ 下，从五处各取一组文档名，以并集为准，哪处缺了就报哪处。
#   规范文件       references/*.md 里第一行是「# .agents/context/<名>」的，名字要和文件名一致
#   description    SKILL.md front matter 的 description 里写到的 *.md，AGENTS.md 除外
#   边界表         SKILL.md「## 边界」各表格行第二列的 .agents/context/<名>
#   骨架           references/agents.md「## 骨架」里的 .agents/context/<名>
#   CONTEXT        scripts/check 里 CONTEXT 的值
set -u -o pipefail
command -v python3 >/dev/null || { echo "检查出错：没有 python3"; exit 2; }
LC_ALL=C.UTF-8 PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1 python3 -I - <<'PY'
import ast, re, sys
from pathlib import Path

NAME = "skill/context-docs-in-sync"
CTX = re.compile(r"\.agents/context/([\w-]+\.md)")
SKILL, REFS = Path("skill/SKILL.md"), Path("skill/references")
AGENTS, CHECK = REFS / "agents.md", Path("skill/scripts/check")


def broken(msg):
    print(f"检查出错：{msg}")
    sys.exit(2)


def section(path, title):
    """Lines of the '## title' section with their numbers; fenced headings do not end it."""
    got, on, fence = [], False, False
    for no, line in enumerate(path.read_text().split("\n"), 1):
        if line.startswith("```"):
            fence = not fence
        elif not fence and line.startswith("## "):
            on = line == f"## {title}"
            if on:
                got.append((no, ""))
            continue
        if on:
            got.append((no, line))
    return got or broken(f"{path} 没有「## {title}」")


def main():
    for p in (SKILL, AGENTS, CHECK):
        if not p.is_file():
            broken(f"找不到 {p}")
    places, bad = {}, []

    specs = set()
    for p in sorted(REFS.glob("*.md")):
        m = re.fullmatch(r"# \.agents/context/([\w-]+\.md)", p.read_text().split("\n")[0].strip())
        if m and m[1] != p.name:
            bad.append(f"{p}:1 标题写的是 {m[1]}，和文件名不一致")
        if m:
            specs.add(p.name)
    places["规范文件"] = (f"{REFS}:1", specs)

    for no, line in enumerate(SKILL.read_text().split("\n"), 1):
        if line.startswith("description:"):
            places["description"] = (f"{SKILL}:{no}", set(re.findall(r"[\w-]+\.md", line)) - {"AGENTS.md", "CLAUDE.md"})
            break
    else:
        broken(f"{SKILL} 没有 description")

    table = section(SKILL, "边界")
    homes = [l.split("|")[2] for _, l in table if l.startswith("|") and l.count("|") >= 4]
    places["边界表"] = (f"{SKILL}:{table[0][0]}", set(CTX.findall(" ".join(homes))))

    bone = section(AGENTS, "骨架")
    places["骨架"] = (f"{AGENTS}:{bone[0][0]}", set(CTX.findall("\n".join(l for _, l in bone))))

    try:
        tree = ast.parse(CHECK.read_text())
        node = next(n for n in tree.body if isinstance(n, ast.Assign) and getattr(n.targets[0], "id", "") == "CONTEXT")
        places["CONTEXT"] = (f"{CHECK}:{node.lineno}", set(ast.literal_eval(node.value)))
    except (SyntaxError, StopIteration, ValueError) as e:
        broken(f"{CHECK} 读不出 CONTEXT：{e!r}")

    union = set().union(*(names for _, names in places.values()))
    if not union:
        broken("五处一份文档都没读到")
    for doc in union:
        lack = [k for k, (_, names) in places.items() if doc not in names]
        have = [k for k in places if k not in lack]
        bad += [f"{places[k][0]} {k}里没有 {doc}（{'、'.join(have)}里有）" for k in lack]
    if bad:
        print(f"{NAME}: 五处写的上下文文档不是同一组")
        print("\n".join(sorted(bad)))
        sys.exit(1)


try:
    main()
except (OSError, UnicodeDecodeError) as e:
    broken(repr(e))
PY
