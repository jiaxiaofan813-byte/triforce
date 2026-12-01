#!/bin/zsh
# 把 Triforce 脚本装到 ~/.local/bin
set -euo pipefail
cd "$(dirname "$0")"
DEST="${TRIFORCE_BIN:-$HOME/.local/bin}"
mkdir -p "$DEST"
for f in bin/*; do install -m 755 "$f" "$DEST/"; echo "已安装：$DEST/$(basename "$f")"; done
command -v codex >/dev/null || echo "⚠️ 没找到 codex，请先安装并登录 Codex CLI"
echo "ℹ️ gemini-ask 目前停用（智慧碎片缺席），原因见 README。"
[[ ":$PATH:" == *":$DEST:"* ]] || echo "⚠️ $DEST 不在 PATH 里，请加进 ~/.zshrc"
echo "下一步：把 CLAUDE.md.example 的规则合并进 ~/.claude/CLAUDE.md"
