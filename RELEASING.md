# Releasing agent-context

## Version numbers

agent-context uses `0.MINOR.PATCH` ([SemVer](https://semver.org/#spec-item-4)). The git tag is the only place the version is written: `v0.1.0`, release title `agent-context 0.1.0`.

| Part | When it goes up |
| --- | --- |
| MINOR (`0.2.0`) | Something breaks for people who use it, or it can do something new |
| PATCH (`0.1.1`) | Only fixes, including wording that makes the agent follow an existing rule better |
| `1.0.0` | It has its first outside user. From then on breaking changes raise MAJOR |

Changes that reach nobody who uses the skill (README, `evals/`, `.agents/`) do not need a release.

## Breaking changes

People and other tools depend on these, so a change to any of them is breaking:

- the skill name `agent-context` and the path `skill/`
- which documents exist and where: `AGENTS.md`, `.agents/context/decisions.md`, `.agents/context/contracts.md`
- `skill/scripts/check`: its path, its arguments, its exit codes, and the start of each line (`PASS`, `FAIL`, `WARN` or `SKIP`, then the name of the check)
- a specification that makes entries people already have count as wrong

Mark it in the commit body: `BREAKING CHANGE: <what users change>`, and say in the release notes what to do with existing documents.

## Steps

1. Be on `main`, clean and level with `origin/main`: `git fetch && git status -sb`.
2. Read what changed since the last tag: `git log -p v<last>..main -- skill`. It decides the version number.
3. Run the checks:

   ```bash
   bash .agents/verify/constraints/skill/context-docs-in-sync/check.sh   # exit 0
   skill/scripts/check evals/files/clean                                 # exit 0
   skill/scripts/check evals/files/violations                            # exit 1, with FAIL lines
   ```

4. If `skill/` changed, run the scenarios it affects in `evals/evals.json` and compare with the last release.
5. Write the notes to a file: only what a user notices, grouped as Added, Changed, Removed and Fixed, breaking changes first. Check it with `gitleaks dir <file> --no-banner --redact`.
6. Tag and publish:

   ```bash
   git tag -a v<version> -m "agent-context <version>"
   git push origin v<version>
   gh release create v<version> --verify-tag --title "agent-context <version>" --notes-file <file>
   ```

7. Check it: `gh release view v<version>` and `git ls-remote --tags origin`.

A published tag is not moved. If a release is wrong, fix it and publish the next PATCH.
