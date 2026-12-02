# family-trip-planner · 亲子旅行规划 Skill

把"一家四口、周末两晚、不想太累"这样的一句话，变成一份能照着走、能分享给同行家人的完整旅行计划。

## 它做什么

- **先对齐，再展开**：缺什么问什么（最多 3 个问题）；在你没定死的部分给 2–3 个方案让你挑，先写一天样章给你看，再写全文
- **每个数字都有来源**：签证、票价、开放时间、班次都上网核实，标出可信等级和核验日期；查不到就写"未核实"，不编造
- **按国籍查入境**：可选签证（含只适用于特定地区或口岸的安排）、电子入境卡的填写窗口，以及回常住地时的入境要求
- **适合带孩子的节奏**：每天一件主要的事，留午睡；晚上有活动的那天白天放轻松；天气不好有备用日
- **每天具体到几点**：每日行程表，带"如果……就……"的备选，以及给不同人群的建议
- **几家分别算预算**：已付、必花、可选分开列；支持预算上限、超支时给省钱方案
- **支持自驾**：驾照、租车避坑、跨境手续、儿童座椅、每日车程控制、路线表
- **清单齐全**：待确认事项、按截止时间排的必办清单、出发前检查清单、按场景分的携带物品清单
- **交付前自检**：译名、用词、时间链条、车辆座位、金额计算、各章节口径一致
- **之后还能改**：你补充信息时同步更新所有相关章节；有截止时间的事（如入境卡）可以设提醒

## 不适合

只问"哪里好玩"、单个景点推荐、写游记文案。这类问题直接在对话里问就好，不需要做成一份计划。

## 安装

### 一键安装（推荐）

先下载本仓库（`git clone`，或在 GitHub 页面点 Code → Download ZIP 后解压），然后在仓库文件夹里运行：

| 系统 | 命令 |
| --- | --- |
| macOS / Linux | `./install.sh` |
| Windows | 双击 `install.cmd`，或在 PowerShell 里运行 `.\install.ps1` |

不带参数时，脚本会自动找出电脑上已装的 AI 工具，并给每一个都装上。装完新开一个会话，Skill 才会生效。也可以指定装到哪里：

| 用在哪里 | macOS / Linux | Windows | 装到的位置 |
| --- | --- | --- | --- |
| Claude Code | `./install.sh --target claude` | `.\install.ps1 -Target claude` | `~/.claude/skills/` |
| OpenAI Codex | `./install.sh --target codex` | `.\install.ps1 -Target codex` | `~/.codex/skills/` |
| Gemini CLI | `./install.sh --target gemini` | `.\install.ps1 -Target gemini` | `~/.gemini/skills/` |
| 多个工具共用 | `./install.sh --target agents` | `.\install.ps1 -Target agents` | `~/.agents/skills/` |
| WorkBuddy | `./install.sh --target workbuddy` | `.\install.ps1 -Target workbuddy` | `~/.workbuddy/skills/` |
| 以上全部 | `./install.sh --target all` | `.\install.ps1 -Target all` | |
| Claude 网页版和桌面 App | `./install.sh --target zip` | `.\install.ps1 -Target zip` | 生成 `dist/family-trip-planner.zip` |
| 其他聊天模型（ChatGPT、DeepSeek、Kimi、豆包等） | `./install.sh --target prompt` | `.\install.ps1 -Target prompt` | 生成 `dist/PROMPT.md` |

其他选项：

- `--project` / `-Project`：装到当前项目文件夹（如 `./.claude/skills/`），只在这个项目里生效
- `--dir 路径` / `-Dir 路径`：装到你自己指定的 skills 文件夹
- `--uninstall` / `-Uninstall`：卸载
- `--force` / `-Force`：直接覆盖旧版本。不加时，旧版本会先备份到 skills 文件夹旁边的 `.skill-backups/`

### Claude 网页版和桌面 App

运行 `--target zip` 生成压缩包，然后在 Claude 里打开 Customize → Skills，点"+"→ Create skill → Upload a skill，上传 `dist/family-trip-planner.zip`。各套餐的开通要求见 [Claude 帮助中心](https://support.claude.com/en/articles/12512180-use-skills-in-claude)。

### 不支持 Skill 的聊天模型

运行 `--target prompt` 生成 `dist/PROMPT.md`，把内容粘贴到该模型的"自定义指令"或"系统提示词"里，或者在新对话开头先发给它。这类模型没有联网、文档或提醒工具时，会按 SKILL.md 里"工具不全时怎么办"一节的替代做法来做，比如提醒你自己设闹钟。

### 手动安装

把 `SKILL.md`（以及 `LICENSE`）放进上表对应位置下的 `family-trip-planner/` 文件夹即可。

### 测试情况

`install.sh` 已在 Linux 上测试过全部选项。`install.ps1` 还没有在 Windows 上实际运行过；遇到问题欢迎提 Issue。

## 怎么用

装好后直接描述你的旅行，例如：

> 我们一家四口住在新加坡，孩子 4 岁和 7 岁，想 3 月 14 日到 16 日去马来西亚新山玩 2 晚，坐巴士过关，住乐高乐园附近。不要太累，想带孩子去一次乐高乐园。请做一份完整的旅行计划，包括出发前的准备。

更多示例见 [`examples/`](examples/)（人物和日期都是虚构的）。

## 输出的计划包含

目录 · 行程总览 · 天气与季节 · 行前必办与注意事项（待确认 / 必办 / 注意 / 自驾须知）· 出发前检查清单 · 携带物品清单 · 预算参考 · 每日行程 · 当地玩法与风俗 · 雨天备选与应急 · 资料来源

## 文件说明

```
family-trip-planner/
├── SKILL.md         技能本体（唯一必需的文件）
├── install.sh       macOS / Linux 安装脚本
├── install.ps1      Windows 安装脚本
├── install.cmd      Windows 双击安装
├── examples/        示例请求
├── README.md
└── LICENSE
```

## 许可证

[MIT](LICENSE)
