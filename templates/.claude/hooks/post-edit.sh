#!/usr/bin/env bash
# 每次编辑/写入文件后自动格式化 + lint，并记录本轮代码变更标记供 run-tests.sh 使用。
# lint 报错时 exit 2，把错误反馈给 Agent 让它自己修；未安装对应工具则跳过。

input=$(cat)
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

files=$(printf '%s' "$input" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin).get("tool_input", {})
except Exception:
    sys.exit(0)
seen = []
for p in [d.get("file_path", "")] + [e.get("file_path", "") for e in d.get("edits", []) if isinstance(e, dict)]:
    if p and p not in seen:
        seen.append(p)
for p in seen:
    print(p)
' 2>/dev/null)

[ -z "$files" ] && exit 0

marker="/tmp/.claude-code-edited-$(printf '%s' "$PWD" | cksum | awk '{print $1}')"
out=""
fail=0

while IFS= read -r file; do
  [ -z "$file" ] || [ ! -f "$file" ] && continue

  # 仅在改动非纯文档文件时打标记，避免改 README 也触发全量测试
  case "$file" in
    *.md|*.txt) ;;
    *) touch "$marker" ;;
  esac

  case "$file" in
    *.py)
      if command -v ruff >/dev/null 2>&1; then
        ruff format -q "$file"
        res=$(ruff check --fix -q "$file" 2>&1) || { fail=1; out="${out}${res}\n"; }
      fi
      ;;
    *.js|*.jsx|*.ts|*.tsx|*.vue|*.css|*.scss|*.html|*.json|*.md)
      [ -x node_modules/.bin/prettier ] && node_modules/.bin/prettier --write --log-level warn "$file" >/dev/null 2>&1
      case "$file" in
        *.js|*.jsx|*.ts|*.tsx|*.vue)
          if [ -x node_modules/.bin/eslint ]; then
            res=$(node_modules/.bin/eslint --fix "$file" 2>&1) || { fail=1; out="${out}${res}\n"; }
          fi
          ;;
      esac
      ;;
    *.go)
      command -v gofmt >/dev/null 2>&1 && gofmt -w "$file"
      ;;
  esac
done <<< "$files"

if [ $fail -ne 0 ]; then
  echo "lint 未通过，请修复：" >&2
  printf '%b' "$out" | tail -n 40 >&2
  exit 2
fi
exit 0
