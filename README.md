<p align="center"><img src="assets/icon.png" width="120" alt="Triforce 图标：金色三角护符，顶部红宝石和右下绿宝石还在，左下角的宝石托座空着"></p>

# 🔺 Triforce（三角神力）

让 **Claude Code** 当总指挥，把其他模型当帮手的一套多模型协同脚本。

> **现状：智慧碎片缺席。** Gemini 这块暂时停用（原因见[下文](#为什么-gemini-暂时停用)），现在是 **Claude + Codex** 两块碎片在干活。原本 Gemini 负责的“独立出第二份方案”，改由 Codex 以只读方式完成。图标左下角空着的托座，就是那块还没找回来的智慧。

| 碎片 | 模型 | 负责 | 脚本 | 状态 |
|---|---|---|---|---|
| 勇气 Courage | Claude（Claude Code） | 听懂需求、拆解、派活、验收、汇报 | — | ✅ |
| 力量 Power | Codex（GPT） | 写成块的后端/算法、独立出第二份方案、代码审查、出图 | `codex-worker`、`codex-image` | ✅ |
| 智慧 Wisdom | Gemini | 原本负责独立方案和文案顾问 | `gemini-ask` | ⏸️ 停用 |

核心思路：**一个模型拍板，其他模型出主意或干活，结果都要回到总指挥核实。** 大方案让两个不同的模型背靠背各出一份再合并，避免单一模型的盲区；成块的独立代码交给 Codex，Claude 读 diff、跑测试后才合并。

## 为什么 Gemini 暂时停用

`gemini-ask` 原本通过 Google 的 Antigravity CLI（`agy -p` 无头模式）调用 Gemini。实际接入后发现两个问题：

1. **条款不允许。** Antigravity 官方 FAQ 写明：个人订阅不支持把 `agy` 封装进第三方编码代理（并点名了 Claude Code），用 Antigravity 账号接入第三方软件可能导致账号被暂停或终止。`agy -p` 只面向自己写脚本和 CI。Triforce 正是让 Claude Code 去调 `agy`，所以停用。
2. **Gemini CLI 也走不通。** Google 官方的 Gemini CLI 已不再支持个人账号用 Google 登录，提示迁移到 Antigravity。

合规的恢复路径是改用 **Google AI Studio 的 API Key**（Google 给第三方代理推荐的方式），按用量计费，不牵连个人账号。在那之前，`gemini-ask` 保留在仓库里，但一运行就会提示停用并退出。

## 两个在用的脚本

### `codex-worker` — 力量：派活 / 出方案 / 审查

```bash
codex-worker <工作目录> "任务"              # 写代码：GPT-6.2-Astra，只能写工作目录
codex-worker --plan <目录> "需求和背景"      # 只读，独立出第二份方案：GPT-6.2-Astra
codex-worker --review <目录> "审查范围"      # 只读，代码审查：GPT-6.2-Sol
codex-worker --review --deep <目录> "范围"   # 敏感代码深审：GPT-6.2-Astra xhigh
codex-worker [--plan|--review] --resume <会话ID> <目录> "追加指令"
```

- 所有模式都**不能联网**、不自动审批；写代码模式只能写 `<工作目录>`，`--plan` 和 `--review` 是**只读**沙盒。装依赖、联网测试、提交推送都留给 Claude。
- 默认推理档位 high，`--deep` 用 xhigh。结束时打印会话 ID，方便用 `--resume` 追加。
- 审查分两级：只有会算错钱、丢数据、越权、发错消息、让发布出事故的才【挡合并】，其余都是【建议】。

### `codex-image` — 力量：出图

```bash
codex-image <输出文件.png> "画面描述"
codex-image --ref <参考图> [--ref <参考图2>] <输出文件.png> "怎么改/参照什么"
```

- 调用 Codex 的图片生成工具（调度模型用 GPT-6.2-Sol），只把图存到指定路径，不改其他文件。本仓库的图标就是这样做的：拿旧图标当参考，取走左下角的宝石。

所有调用都会把完整输出存到 `~/.local/state/ai-team/{codex,image}/` 下的日志。

## 安装

前提：macOS / Linux，有 `zsh`，并已安装、登录：

- [Claude Code](https://claude.com/claude-code)
- [Codex CLI](https://github.com/openai/codex)（`codex`）

```bash
git clone https://github.com/jiaxiaofan813-byte/triforce.git
cd triforce
./install.sh
```

`install.sh` 会把脚本复制到 `~/.local/bin/`（确保它在你的 `PATH` 里）。

然后把 [`CLAUDE.md.example`](CLAUDE.md.example) 里的规则合并进你的 `~/.claude/CLAUDE.md`，Claude Code 就会按 Triforce 的分工自动派活。安装脚本**不会**动你的 CLAUDE.md。

## 分工规则（摘要）

完整版见 [`CLAUDE.md.example`](CLAUDE.md.example)。

- **小事 Claude 自己做**：几十行的修改、修审查发现、要和页面来回对接口的功能，派活的沟通成本不划算。
- **大方案**（架构、数据存储、长期绑定的服务）：Claude 出一份，同时让 Codex（Astra，只读）只拿原始需求独立出一份；Claude 合并，写明一致点、采纳点、不采纳的理由，定不下来的交给人拍板。
- **前端、视觉、文案、验收**：Claude 自己做。
- **成块的后端/算法/数据处理**：接口定死、和页面无关的独立模块交给 Codex；Claude 定接口和验收标准，交回后读 diff、自己跑测试。
- **代码审查**：较大改动合并前请 Codex 只读审查（默认 Sol；涉及钱、权限、登录、对外发消息的用 `--deep`），最多两轮。
- **出图**：位图交给 `codex-image`，Claude 写全画面描述，出图后自己看一遍，不对就改描述重出（最多三次）。

## 安全设计

- 帮手默认拿最小权限：出方案和审查只读；写代码只写工作目录、断网、不提交。
- 不让 Claude 直接调 `codex exec`，避免拿到过大权限。
- 帮手交回的一切都由 Claude 核实，不直接当结论。
- 只用各家允许的方式接入：不合规的接法（比如个人 Antigravity 账号被第三方代理调用）宁可停用。

## License

MIT
