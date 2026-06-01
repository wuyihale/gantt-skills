#!/usr/bin/env bash
set -euo pipefail

SKILLS_DIR="$HOME/.cursor/skills"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skills"

echo "=== Gantt Skills Installer ==="
echo ""

# 1. Check Node.js
if ! command -v node &>/dev/null; then
  echo "[ERROR] Node.js is not installed. Please install Node.js first: https://nodejs.org/"
  exit 1
fi
echo "[OK] Node.js $(node -v)"

# 2. Check npm
if ! command -v npm &>/dev/null; then
  echo "[ERROR] npm is not found. Please install npm first."
  exit 1
fi
echo "[OK] npm $(npm -v)"

# 3. Install lark-cli
if command -v lark-cli &>/dev/null; then
  echo "[OK] lark-cli already installed ($(lark-cli --version))"
else
  echo "[INSTALL] Installing lark-cli..."
  npm install -g @larksuite/cli
  echo "[OK] lark-cli installed"
fi

# 4. Copy skills
echo ""
echo "Installing skills to $SKILLS_DIR ..."

for skill in gantt-creator gantt-updater gantt-summary; do
  target="$SKILLS_DIR/$skill"
  if [ -d "$target" ]; then
    read -rp "  $skill already exists. Overwrite? [y/N] " answer
    if [[ "$answer" =~ ^[Yy]$ ]]; then
      rm -rf "$target"
    else
      echo "  Skipped $skill"
      continue
    fi
  fi
  cp -r "$SOURCE_DIR/$skill" "$target"
  echo "  [OK] $skill installed"
done

echo ""
echo "=== Installation complete ==="
echo ""
echo "Next steps:"
echo "  1. Run: lark-cli config init --new"
echo "  2. Run: lark-cli auth login --domain base"
echo "  3. Open Cursor and tell the agent:"
echo "     '帮我创建一个人员资源汇总看板'"
echo ""
