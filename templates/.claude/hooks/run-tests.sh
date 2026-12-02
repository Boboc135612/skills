#!/usr/bin/env bash
# Agent 准备结束回答时自动跑测试；失败则 exit 2，让其继续修复。
# 仅在本轮确实修改过代码（由 post-edit.sh 打标）时运行；stop_hook_active 防止死循环。

input=$(cat)
active=$(printf '%s' "$input" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("stop_hook_active", False))' 2>/dev/null)
[ "$active" = "True" ] && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
marker="/tmp/.claude-code-edited-$(printf '%s' "$PWD" | cksum | awk '{print $1}')"
[ ! -f "$marker" ] && exit 0
rm -f "$marker"

has_npm_test() {
  [ -f package.json ] || return 1
  python3 -c '
import json, sys
try:
    t = json.load(open("package.json")).get("scripts", {}).get("test", "")
except Exception:
    sys.exit(1)
sys.exit(0 if t and "no test specified" not in t else 1)
' 2>/dev/null
}

if has_npm_test; then
  cmd="CI=true npm test --silent"
elif [ -f pytest.ini ] || [ -d tests ] || ([ -f pyproject.toml ] && grep -q 'pytest' pyproject.toml); then
  command -v pytest >/dev/null 2>&1 || exit 0
  cmd="pytest -q -x"
elif [ -f go.mod ]; then
  cmd="go test ./..."
else
  exit 0   # Maven/Gradle 等较慢的项目不自动跑，需要时在 CLAUDE.md / AGENTS.md 里写测试命令
fi

out=$(eval "$cmd" 2>&1)
if [ $? -ne 0 ]; then
  echo "测试未通过（$cmd），请修复后再结束：" >&2
  echo "$out" | tail -n 60 >&2
  exit 2
fi
exit 0
