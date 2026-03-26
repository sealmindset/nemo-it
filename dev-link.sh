#!/usr/bin/env bash
# dev-link.sh -- Symlink the repo into ~/.claude for development
#
# Instead of copying files (like install.sh does), this creates symlinks
# so that edits in the repo are immediately live in Claude Code.
# Run this once after cloning; after that, `git pull` is all you need.
#
# Usage:
#   cd ~/Documents/GitHub/nemo-it
#   bash dev-link.sh
#
# To undo (go back to installed copies):
#   bash install.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"
COMMANDS_DIR="${CLAUDE_DIR}/commands"
NEMOIT_DIR="${CLAUDE_DIR}/nemo-it"

# Verify we're in the repo
if [ ! -d "$SCRIPT_DIR/.claude/commands" ] || [ ! -d "$SCRIPT_DIR/.claude/nemo-it" ]; then
  echo "ERROR: Run this from the nemo-it repo root."
  exit 1
fi

echo ""
echo "Linking /nemo-it skill for development..."
echo ""

# Ensure target directories exist
mkdir -p "$COMMANDS_DIR"

# Link nemo-it references/templates directory
if [ -L "$NEMOIT_DIR" ]; then
  echo "  ~/.claude/nemo-it is already a symlink -- replacing"
  rm "$NEMOIT_DIR"
elif [ -d "$NEMOIT_DIR" ]; then
  echo "  ~/.claude/nemo-it is a directory -- removing copy"
  rm -rf "$NEMOIT_DIR"
fi
ln -s "$SCRIPT_DIR/.claude/nemo-it" "$NEMOIT_DIR"
echo "  + ~/.claude/nemo-it -> $SCRIPT_DIR/.claude/nemo-it"

# Link command file
target="$COMMANDS_DIR/nemo-it.md"
if [ -L "$target" ] || [ -f "$target" ]; then
  rm "$target"
fi
ln -s "$SCRIPT_DIR/.claude/commands/nemo-it.md" "$target"
echo "  + ~/.claude/commands/nemo-it.md -> $SCRIPT_DIR/.claude/commands/nemo-it.md"

echo ""
echo "Done! Repo is now live-linked to Claude Code."
echo "  - Edits in the repo take effect immediately"
echo "  - git pull syncs collaborator changes instantly"
echo "  - To undo: bash install.sh (reverts to copies)"
echo ""
