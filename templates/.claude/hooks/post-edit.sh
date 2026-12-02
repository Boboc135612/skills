#!/usr/bin/env bash
# 每次 Claude 编辑/写入文件后自动格式化 + lint。
# lint 报错时 exit 2，把错误反馈给 Claude 让它自己修。
# 只用项目里已安装的工具，没装就跳过，不会报错。

input=$(cat)
file=$(printf '%s' "$input" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)
[ -z "$file" ] || [ ! -f "$file" ] && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
out=""
fail=0

case "$file" in
  *.py)
    if command -v ruff >/dev/null 2>&1; then
      ruff format -q "$file"
      out=$(ruff check --fix -q "$file" 2>&1) || fail=1
    fi
    ;;
  *.js|*.jsx|*.ts|*.tsx|*.vue|*.css|*.scss|*.html|*.json|*.md)
    [ -x node_modules/.bin/prettier ] && node_modules/.bin/prettier --write --log-level warn "$file" >/dev/null 2>&1
    case "$file" in
      *.js|*.jsx|*.ts|*.tsx|*.vue)
        if [ -x node_modules/.bin/eslint ]; then
          out=$(node_modules/.bin/eslint --fix "$file" 2>&1) || fail=1
        fi
        ;;
    esac
    ;;
  *.go)
    command -v gofmt >/dev/null 2>&1 && gofmt -w "$file"
    ;;
esac

if [ $fail -ne 0 ]; then
  echo "lint 未通过（$file），请修复：" >&2
  echo "$out" | tail -n 40 >&2
  exit 2
fi
exit 0
