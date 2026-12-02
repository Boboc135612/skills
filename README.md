# Kris's Engineering Skills

跨平台通用 AI 编程技能库（兼容 **Claude Code**、**Antigravity / Gemini**、**Codex**）。

## 内容

- `skills/engineering-workflow`：精简多模态编程全流程（需求澄清、分级 TDD、根因诊断、代码审查、收尾交接，**内置设计稿/截图/录屏多模态视觉闭环，与 `impeccable` / `taste-skill` 无缝协同**）
- `skills/thesis-project-generator`：毕业设计项目生成器
- `templates/`：新项目模板（`CLAUDE.md`、`post-edit.sh` 自动 lint、`run-tests.sh` 仅在改代码后跑测试）
- `install.sh`：一键安装到 Claude Code（`~/.claude/skills`）与 Antigravity（`~/.gemini/config/skills`）

## 一键安装（macOS / Linux）

```bash
git clone https://github.com/Boboc135612/skills.git ~/kris-skills
~/kris-skills/install.sh          # 安装 engineering-workflow（默认）
# ~/kris-skills/install.sh --all  # 安装全部 skill
```

更新：
```bash
cd ~/kris-skills && git pull
```

Windows（PowerShell）：
```powershell
git clone https://github.com/Boboc135612/skills.git $HOME\kris-skills
New-Item -ItemType Directory -Force $HOME\.claude\skills, $HOME\.gemini\config\skills
Copy-Item -Recurse -Force $HOME\kris-skills\skills\engineering-workflow $HOME\.claude\skills\
Copy-Item -Recurse -Force $HOME\kris-skills\skills\engineering-workflow $HOME\.gemini\config\skills\
```

## 搭配 `impeccable` + `taste-skill`

- `engineering-workflow` 负责**工程执行、多模态视觉 diff 验收、状态完备性与无障碍底线**。
- 当环境同时装有 `impeccable` 或 `taste-skill` 时，视觉审美、字体配对、配色与动效由它们主导，规则不打架；用户直接丢入设计稿、网页截图或录屏即可让模型对照视觉逐像素精修。

## 给项目加 `CLAUDE.md`（/ `AGENTS.md`）和 hooks

```bash
cp ~/kris-skills/templates/CLAUDE.md .
ln -sf CLAUDE.md AGENTS.md   # 让 Antigravity / Codex 共用同一份项目说明
mkdir -p .claude && cp -r ~/kris-skills/templates/.claude/hooks .claude/
cp ~/kris-skills/templates/.claude/settings.json .claude/   # 已有 settings.json 时请手动合并 hooks
```

- `post-edit.sh`：支持 `Edit` / `Write` / `MultiEdit` 与相对路径，自动按项目已装工具执行 ruff / prettier / eslint / gofmt，并在改动代码文件时打标。
- `run-tests.sh`：仅在本轮确实改过代码时执行测试（纯问答不触发），自动忽略 `npm init` 默认的 `"no test specified"`，并以 `CI=true` 防止 Vitest / Jest 卡死在 watch 模式。
