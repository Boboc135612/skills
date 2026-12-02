#!/usr/bin/env bash
# 通用跨平台 Skill 安装脚本：同时安装到 Claude Code / Antigravity(Gemini) / Codex（如存在）。
# 用法：
#   ./install.sh                     # 默认安装 engineering-workflow
#   ./install.sh --all               # 安装 skills/ 下的全部 skill
#   ./install.sh engineering-workflow thesis-project-generator
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_SRC="$REPO_DIR/skills"

targets=("$HOME/.claude/skills" "$HOME/.gemini/config/skills")
[ -d "$HOME/.codex" ] && targets+=("$HOME/.codex/skills")
[ -d "$HOME/.agents" ] && targets+=("$HOME/.agents/skills")

skills=()
if [ "$#" -eq 0 ]; then
  skills=("engineering-workflow")
elif [ "$1" = "--all" ]; then
  for d in "$SKILLS_SRC"/*/; do
    [ -f "$d/SKILL.md" ] && skills+=("$(basename "$d")")
  done
else
  skills=("$@")
fi

for skill in "${skills[@]}"; do
  src="$SKILLS_SRC/$skill"
  if [ ! -f "$src/SKILL.md" ]; then
    echo "跳过：找不到 $src/SKILL.md" >&2
    continue
  fi
  for dest_root in "${targets[@]}"; do
    mkdir -p "$dest_root"
    ln -sfn "$src" "$dest_root/$skill"
    echo "已安装：$dest_root/$skill -> $src"
  done
done
