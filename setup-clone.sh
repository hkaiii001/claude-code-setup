#!/bin/bash
# Claude Code 环境一键复制脚本
# 用法: curl/scp 这个脚本到新电脑，然后运行 bash setup-clone.sh

set -e

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
echo "=== Claude Code 环境安装脚本 ==="
echo "目标目录: $CLAUDE_DIR"
echo ""

# ── Step 1: 系统工具 ──
echo "── Step 1: 安装系统工具 ──"
if ! command -v brew &>/dev/null; then
  echo "错误: 需要先安装 Homebrew (https://brew.sh)"
  exit 1
fi

for tool in tmux rust; do
  if ! brew list "$tool" &>/dev/null; then
    echo "安装 $tool ..."
    brew install "$tool"
  else
    echo "$tool 已安装，跳过"
  fi
done

# 确保 cargo 在 PATH 中
export PATH="$HOME/.cargo/bin:$PATH"

# recon (agent dashboard)
if ! command -v recon &>/dev/null; then
  echo "编译安装 recon ..."
  cargo install --git https://github.com/gavraz/recon.git
else
  echo "recon 已安装，跳过"
fi

# 添加 cargo bin 到 PATH (如果还没有)
if ! grep -q '.cargo/bin' "$HOME/.zshrc" 2>/dev/null; then
  sed -i '' 's|export PATH=$HOME/bin|export PATH=$HOME/bin:$HOME/.cargo/bin|' "$HOME/.zshrc" 2>/dev/null || \
  echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> "$HOME/.zshrc"
  echo "已添加 ~/.cargo/bin 到 PATH"
fi

# ── Step 2: settings.json ──
echo ""
echo "── Step 2: 写入 settings.json ──"
mkdir -p "$CLAUDE_DIR"

if [ -f "$CLAUDE_DIR/settings.json" ]; then
  cp "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/settings.json.bak.$(date +%s)"
  echo "已备份旧 settings.json"
fi

cat > "$CLAUDE_DIR/settings.json" << 'SETTINGS_EOF'
{
  "permissions": {
    "allow": [
      "Bash(git status)",
      "Bash(git log*)",
      "Bash(git diff*)",
      "Bash(git branch*)",
      "Bash(git show*)",
      "Bash(git rev-parse*)",
      "Bash(git remote*)",
      "Bash(git stash list*)",
      "Bash(git tag*)",
      "Bash(ls*)",
      "Bash(pwd)",
      "Bash(which *)",
      "Bash(command -v *)",
      "Bash(echo *)",
      "Bash(cat *)",
      "Bash(head *)",
      "Bash(tail *)",
      "Bash(wc *)",
      "Bash(sort *)",
      "Bash(uniq *)",
      "Bash(cut *)",
      "Bash(tr *)",
      "Bash(dirname *)",
      "Bash(basename *)",
      "Bash(realpath *)",
      "Bash(readlink *)",
      "Bash(file *)",
      "Bash(find *)",
      "Bash(grep *)",
      "Bash(rg *)",
      "Bash(ag *)",
      "Bash(tree *)",
      "Bash(du *)",
      "Bash(df *)",
      "Bash(stat *)",
      "Bash(date*)",
      "Bash(uname *)",
      "Bash(env)",
      "Bash(printenv*)",
      "Bash(type *)",
      "Bash(man *)",
      "Bash(npm list*)",
      "Bash(npm info*)",
      "Bash(npm view*)",
      "Bash(npm --version*)",
      "Bash(node --version*)",
      "Bash(node -e *)",
      "Bash(python3 --version*)",
      "Bash(python3 -c *)",
      "Bash(swift --version*)",
      "Bash(swift package describe*)",
      "Bash(xcodebuild -version*)",
      "Bash(xcodebuild -showsdks*)",
      "Bash(xcrun *)",
      "Bash(brew list*)",
      "Bash(brew info*)",
      "Bash(cargo --version*)",
      "Bash(gh repo view*)",
      "Bash(gh pr list*)",
      "Bash(gh pr view*)",
      "Bash(gh issue list*)",
      "Bash(gh issue view*)",
      "Bash(gh api *)",
      "Bash(jq *)",
      "Bash(curl -s *)",
      "Bash(mkdir -p *)",
      "Bash(cp *)",
      "Bash(mv *)",
      "Bash(touch *)",
      "Bash(chmod *)",
      "Bash(npm install*)",
      "Bash(npm ci*)",
      "Bash(npm run build*)",
      "Bash(npm run test*)",
      "Bash(npm test*)",
      "Bash(npx *)",
      "Read",
      "Edit",
      "Write",
      "Glob",
      "Grep",
      "WebSearch",
      "WebFetch"
    ]
  },
  "model": "claude-opus-4-6"
}
SETTINGS_EOF
echo "settings.json 已写入（基础配置，插件信息将在安装后自动添加）"

# ── Step 3: 通过 Claude Code 安装插件 ──
echo ""
echo "── Step 3: 安装插件 ──"
echo "请在 Claude Code 中依次运行以下命令："
echo ""
cat << 'COMMANDS'
# ── 添加 Marketplaces ──
/plugin marketplace add jarrodwatts/claude-hud
/plugin marketplace add anthropics/skills
/plugin marketplace add AvdLee/SwiftUI-Agent-Skill
/plugin marketplace add haider-nawaz/liquid-glass-skill
/plugin marketplace add kylehughes/apple-platform-build-tools-claude-code-plugin
/plugin marketplace add barkain/claude-code-workflow-orchestration
/plugin marketplace add VoltAgent/awesome-claude-code-subagents

# ── 安装 Plugins ──
/plugin install skill-creator
/plugin install document-skills
/plugin install frontend-design
/plugin install code-simplifier
/plugin install ralph-loop
/plugin install swiftui-expert
/plugin install liquid-glass
/plugin install apple-platform-build-tools
/plugin install voltagent-core-dev
/plugin install voltagent-lang
/plugin install voltagent-infra
/plugin install voltagent-qa-sec
/plugin install voltagent-data-ai
/plugin install voltagent-dev-exp
/plugin install voltagent-domains
/plugin install voltagent-biz
/plugin install voltagent-meta
/plugin install voltagent-research

# ── 重新加载 ──
/reload-plugins

# ── 配置 HUD ──
/claude-hud:setup
COMMANDS

# ── Step 4: 手动 Skills ──
echo ""
echo "── Step 4: 安装手动 Skills ──"
mkdir -p "$CLAUDE_DIR/skills"

echo "克隆 rshankras/claude-code-apple-skills ..."
TMP_DIR=$(mktemp -d)
git clone --depth 1 https://github.com/rshankras/claude-code-apple-skills.git "$TMP_DIR/apple-skills" 2>/dev/null
if [ -d "$TMP_DIR/apple-skills/skills" ]; then
  cp -rn "$TMP_DIR/apple-skills/skills/"* "$CLAUDE_DIR/skills/" 2>/dev/null || \
  cp -r "$TMP_DIR/apple-skills/skills/"* "$CLAUDE_DIR/skills/"
  echo "  -> Apple Skills 已安装"
fi

echo "克隆 hmohamed01/swift-development ..."
git clone --depth 1 https://github.com/hmohamed01/swift-development.git "$TMP_DIR/swift-dev" 2>/dev/null
if [ -d "$TMP_DIR/swift-dev" ]; then
  cp -r "$TMP_DIR/swift-dev" "$CLAUDE_DIR/skills/swift-development"
  echo "  -> Swift Development 已安装"
fi

echo "克隆 patrickserrano/skills ..."
git clone --depth 1 https://github.com/patrickserrano/skills.git "$TMP_DIR/ps-skills" 2>/dev/null
if [ -d "$TMP_DIR/ps-skills/skills" ]; then
  for skill in "$TMP_DIR/ps-skills/skills/"*/; do
    name=$(basename "$skill")
    if [ ! -d "$CLAUDE_DIR/skills/$name" ]; then
      cp -r "$skill" "$CLAUDE_DIR/skills/$name"
      echo "  -> $name 已安装"
    fi
  done
fi

echo "克隆 kmshdev/claude-swift-toolkit ..."
git clone --depth 1 https://github.com/kmshdev/claude-swift-toolkit.git "$CLAUDE_DIR/plugins/claude-swift-toolkit" 2>/dev/null
echo "  -> Swift Toolkit 已安装"

rm -rf "$TMP_DIR"

# ── 完成 ──
echo ""
echo "========================================="
echo "  自动部分已完成！"
echo "========================================="
echo ""
echo "还需要手动完成:"
echo "  1. 打开 Claude Code (运行 claude)"
echo "  2. 复制上面 Step 3 的命令逐条运行"
echo "  3. 运行 /claude-hud:setup 配置状态栏"
echo "  4. 重启 Claude Code 使 HUD 生效"
echo ""
