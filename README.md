# Kris's Claude Code Skills

个人 Claude Code 技能库。

## 内容

- `skills/engineering-workflow`：编程全流程（需求澄清、计划、隔离、TDD、根因诊断、读陌生代码库、前端、验证、审查、收尾、交接）
- `skills/thesis-project-generator`：毕业设计项目生成器
- `templates/`：新项目模板，包括 CLAUDE.md、自动 lint 和测试的 hooks

## 安装 skill（全局，所有项目可用）

macOS / Linux：
```bash
git clone https://github.com/Boboc135612/skills.git ~/kris-skills
mkdir -p ~/.claude/skills
ln -s ~/kris-skills/skills/engineering-workflow ~/.claude/skills/engineering-workflow
ln -s ~/kris-skills/skills/thesis-project-generator ~/.claude/skills/thesis-project-generator
```
以后执行 `cd ~/kris-skills && git pull` 即可更新。

Windows（PowerShell）：
```powershell
git clone https://github.com/Boboc135612/skills.git $HOME\kris-skills
New-Item -ItemType Directory -Force $HOME\.claude\skills
Copy-Item -Recurse $HOME\kris-skills\skills\engineering-workflow $HOME\.claude\skills\
```

## 使用 skill

- 自动：Claude 根据 description 判断，写代码、修 Bug 等任务时会自动调用。
- 手动：在 Claude Code 里输入 `/engineering-workflow`，或者直接说“按 engineering-workflow 来”。

## 给项目加 CLAUDE.md 和 hooks

在项目根目录执行：
```bash
cp ~/kris-skills/templates/CLAUDE.md .
mkdir -p .claude && cp -r ~/kris-skills/templates/.claude/hooks .claude/
cp ~/kris-skills/templates/.claude/settings.json .claude/   # 如果已有 settings.json，手动合并 hooks 部分
```
- 每次改完文件：自动格式化并 lint（ruff / prettier / eslint / gofmt，项目里装了才会跑），有报错就让 Claude 自己修。
- Claude 结束回答前：如果有未提交的改动，自动跑测试（npm test / pytest / go test），失败了 Claude 会继续修。
- 依赖 python3 和 bash；Windows 需要装 Git for Windows。
