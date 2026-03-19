#!/bin/bash
# /nemo-it installer -- copies skill files into Claude Code configuration
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Installing /nemo-it skill..."

# Create directories
mkdir -p "$CLAUDE_DIR/commands"
mkdir -p "$CLAUDE_DIR/nemo-it/references"
mkdir -p "$CLAUDE_DIR/nemo-it/templates"

# Copy skill command
cp "$SCRIPT_DIR/.claude/commands/nemo-it.md" "$CLAUDE_DIR/commands/nemo-it.md"

# Copy references and templates
cp "$SCRIPT_DIR/.claude/nemo-it/references/owasp-testing-guide.md" "$CLAUDE_DIR/nemo-it/references/"
cp "$SCRIPT_DIR/.claude/nemo-it/templates/nemo-it-attestation.md" "$CLAUDE_DIR/nemo-it/templates/"

echo ""
echo "Done! /nemo-it is installed."
echo ""
echo "To use it, open Claude Code in any project directory:"
echo "  cd ~/Documents/GitHub/my-app"
echo "  claude"
echo "  > /nemo-it"
echo ""
echo "Scan modes:"
echo "  /nemo-it           Full scan (everything)"
echo "  /nemo-it guardrails  NeMo AI safety only"
echo "  /nemo-it owasp       OWASP Testing Guide only"
echo "  /nemo-it deps        Dependency scanning only"
echo "  /nemo-it sast        Static analysis only"
