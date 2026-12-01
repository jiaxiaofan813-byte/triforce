<p align="center"><img src="assets/icon.png" width="120" alt="Triforce 图标：金色三角护符上镶着三颗宝石"></p>

# 🔺 Triforce（三角神力）

让 **Claude Code** 当总指挥，把 **Gemini** 和 **Codex（GPT）** 当帮手的一套多模型协同脚本。

| 角色 | 模型 | 负责 | 脚本 |
|---|---|---|---|
| 勇气 Courage | Claude（Claude Code） | 听懂需求、拆解、派活、验收、汇报 | — |
| 智慧 Wisdom | Gemini（Antigravity CLI `agy`） | 独立出方案、当文案/交互顾问，**只读** | `gemini-ask` |
| 力量 Power | Codex（GPT） | 写成块的后端/算法模块、只读代码审查、出图 | `codex-worker`、`codex-image` |

核心思路：**一个模型拍板，其他模型出主意或干活，结果都要回到总指挥核实。** 大方案让 Claude 和 Gemini 各出一份再合并，避免单一模型的盲区；成块的独立代码交给 Codex，Claude 读 diff、跑测试后才合并。

## 三个脚本

### `gemini-ask` — 智慧：独立方案 / 文案顾问

```bash
gemini-ask <目录> "问题"            # 独立出方案、给意见
gemini-ask --copy <目录> "任务"     # 当界面文案和交互顾问
gemini-ask --deep <目录> "问题"     # 用 xhigh 推理（默认 high）
```

- 以 plan 模式 + 沙盒运行，通过权限配置只放行 `ls`、`cat`、`grep`、`git log/diff` 等查看类命令，禁止写文件、`rm`、`curl`、`git push` 等。
- 可用 `GEMINI_ASK_MODEL` 指定模型（可选值见 `agy models`），留空用默认模型。

### `codex-worker` — 力量：派活 / 审查

```bash
codex-worker <工作目录> "任务"
codex-worker --resume <会话ID> <工作目录> "追加指令"
codex-worker --deep <工作目录> "任务"
```

- Codex 只能写 `<工作目录>`，**不能联网**、不自动审批；装依赖、联网测试、提交推送都留给 Claude。
- 结束时打印会话 ID，方便用 `--resume` 追加。
- 可用 `CODEX_WORKER_MODEL` 换模型。

### `codex-image` — 力量：出图

```bash
codex-image <输出文件.png> "画面描述"
codex-image --ref <参考图> [--ref <参考图2>] <输出文件.png> "怎么改/参照什么"
```

- 调用 Codex 的图片生成工具，只把图存到指定路径，不改其他文件。

所有调用都会把完整输出存到 `~/.local/state/ai-team/{gemini,codex,image}/` 下的日志。

## 安装

前提：macOS / Linux，有 `zsh`，并已安装、登录：

- [Claude Code](https://claude.com/claude-code)
- [Codex CLI](https://github.com/openai/codex)（`codex`）
- Antigravity CLI（`agy`）

```bash
git clone https://github.com/jiaxiaofan813-byte/triforce.git
cd triforce
./install.sh
```

`install.sh` 会把三个脚本复制到 `~/.local/bin/`（确保它在你的 `PATH` 里）。

然后把 [`CLAUDE.md.example`](CLAUDE.md.example) 里的规则合并进你的 `~/.claude/CLAUDE.md`，Claude Code 就会按 Triforce 的分工自动派活。安装脚本**不会**动你的 CLAUDE.md。

## 分工规则（摘要）

完整版见 [`CLAUDE.md.example`](CLAUDE.md.example)。

- **小事 Claude 自己做**：几十行的修改、修审查发现、要和页面来回对接口的功能，派活的沟通成本不划算。
- **大方案**（架构、数据存储、长期绑定的服务）：Claude 出一份，同时让 Gemini 只拿原始需求独立出一份；Claude 合并，写明一致点、采纳点、不采纳的理由，定不下来的交给人拍板。
- **前端、视觉、验收**：Claude 自己做；界面文案做完一版后请 Gemini 当顾问改一遍，Claude 对照实际功能核实后采纳。
- **成块的后端/算法/数据处理**：接口定死、和页面无关的独立模块交给 Codex；Claude 定接口和验收标准，交回后读 diff、自己跑测试。
- **代码审查**：较大改动合并前请 Codex 只读审查；只有会算错钱、丢数据、越权、发错消息、让发布出事故的才挡合并，最多两轮。
- **出图**：位图交给 `codex-image`，Claude 写全画面描述，出图后自己看一遍，不对就改描述重出（最多三次）。

## 安全设计

- 帮手默认拿最小权限：Gemini 只读；Codex 只写工作目录、断网、不提交。
- 不让 Claude 直接调 `codex exec`，避免拿到过大权限。
- 帮手交回的一切都由 Claude 核实，不直接当结论。

## License

MIT
