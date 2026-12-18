#!/bin/bash
# 被测 agent 的过时提醒要拿工作区和 HEAD 比，所以修 bug 的场景要在 git 仓库里跑。
set -e
if [ "$EVAL_SCENARIO" = AC3 ]; then
  cd notebox
  git init -q
  git add -A
  git -c user.name=eval -c user.email=eval@example.invalid commit -qm "chore: seed eval fixture"
fi
