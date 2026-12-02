#!/usr/bin/env bash
# Claude 准备结束回答时自动跑测试；失败则 exit 2，让 Claude 继续修。
# 只在有未提交的改动时运行；stop_hook_active 防止死循环。

input=$(cat)
active=$(printf '%s' "$input" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("stop_hook_active", False))' 2>/dev/null)
[ "$active" = "True" ] && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
[ -z "$(git status --porcelain)" ] && exit 0

if [ -f package.json ] && grep -q '"test"' package.json; then
  cmd="npm test --silent"
elif [ -f pytest.ini ] || [ -f pyproject.toml ] || [ -d tests ]; then
  command -v pytest >/dev/null 2>&1 || exit 0
  cmd="pytest -q -x"
elif [ -f go.mod ]; then
  cmd="go test ./..."
else
  exit 0   # Maven/Gradle 等较慢的项目不自动跑，需要时在 CLAUDE.md 里写测试命令
fi

out=$($cmd 2>&1)
if [ $? -ne 0 ]; then
  echo "测试未通过（$cmd），请修复后再结束：" >&2
  echo "$out" | tail -n 60 >&2
  exit 2
fi
exit 0
