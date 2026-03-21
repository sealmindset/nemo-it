#!/usr/bin/env bash
# install.sh -- Install or update /nemo-it skill into Claude Code
#
# Install from a cloned repo:
#   git clone https://github.com/sealmindset/nemo-it.git
#   cd nemo-it && bash install.sh
#
# Install via curl (no clone needed):
#   curl -fsSL https://raw.githubusercontent.com/sealmindset/nemo-it/main/install.sh | bash
#
# Update (same command either way):
#   curl -fsSL https://raw.githubusercontent.com/sealmindset/nemo-it/main/install.sh | bash
#   -- or from the cloned repo: git pull && bash install.sh

set -euo pipefail

GITHUB_REPO="sealmindset/nemo-it"
GITHUB_BRANCH="main"
GITHUB_RAW="https://raw.githubusercontent.com/${GITHUB_REPO}/${GITHUB_BRANCH}"
CLAUDE_DIR="${HOME}/.claude"
COMMANDS_DIR="${CLAUDE_DIR}/commands"
NEMOIT_DIR="${CLAUDE_DIR}/nemo-it"
VERSION_FILE="${NEMOIT_DIR}/VERSION"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

info()  { echo "  $*"; }
ok()    { echo "  + $*"; }
warn()  { echo "  WARN: $*"; }
fail()  { echo ""; echo "  ERROR: $*"; echo ""; exit 1; }

installed_version() {
  if [ -f "$VERSION_FILE" ]; then
    cat "$VERSION_FILE" | tr -d '[:space:]'
  else
    echo "none"
  fi
}

remote_version() {
  curl -fsSL "${GITHUB_RAW}/VERSION" 2>/dev/null | tr -d '[:space:]' || echo "unknown"
}

# ---------------------------------------------------------------------------
# Determine source: local repo or download from GitHub
# ---------------------------------------------------------------------------

detect_source() {
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"

  if [ -n "$SCRIPT_DIR" ] && [ -d "$SCRIPT_DIR/.claude/commands" ] && [ -d "$SCRIPT_DIR/.claude/nemo-it" ]; then
    SOURCE="local"
    REPO_DIR="$SCRIPT_DIR"
  else
    SOURCE="remote"
    REPO_DIR=""
  fi
}

# ---------------------------------------------------------------------------
# Download repo to a temp directory (for curl installs)
# ---------------------------------------------------------------------------

download_repo() {
  TMPDIR_REPO="$(mktemp -d)"
  trap 'rm -rf "$TMPDIR_REPO"' EXIT

  echo ""
  echo "Downloading latest /nemo-it skill..."
  echo ""

  if command -v git >/dev/null 2>&1; then
    git clone --depth 1 --branch "$GITHUB_BRANCH" \
      "https://github.com/${GITHUB_REPO}.git" "$TMPDIR_REPO/nemo-it" 2>/dev/null \
      || fail "Could not download from GitHub. Check your internet connection."
    REPO_DIR="$TMPDIR_REPO/nemo-it"
  else
    curl -fsSL "https://github.com/${GITHUB_REPO}/archive/refs/heads/${GITHUB_BRANCH}.tar.gz" \
      -o "$TMPDIR_REPO/nemo-it.tar.gz" \
      || fail "Could not download from GitHub. Check your internet connection."
    tar -xzf "$TMPDIR_REPO/nemo-it.tar.gz" -C "$TMPDIR_REPO" \
      || fail "Could not extract download."
    REPO_DIR="$TMPDIR_REPO/nemo-it-${GITHUB_BRANCH}"
  fi

  [ -d "$REPO_DIR/.claude/commands" ] || fail "Download incomplete -- .claude/commands not found."
  [ -d "$REPO_DIR/.claude/nemo-it" ]  || fail "Download incomplete -- .claude/nemo-it not found."
}

# ---------------------------------------------------------------------------
# Install skill
# ---------------------------------------------------------------------------

install_skill() {
  mkdir -p "$COMMANDS_DIR"
  mkdir -p "$NEMOIT_DIR"

  # Copy skill command(s)
  echo "  Copying skill commands..."
  SKILL_COUNT=0
  for cmd_file in "$REPO_DIR/.claude/commands/"*.md; do
    if [ -f "$cmd_file" ]; then
      cmd_name="$(basename "$cmd_file")"
      cp "$cmd_file" "$COMMANDS_DIR/"
      ok "$cmd_name"
      SKILL_COUNT=$((SKILL_COUNT + 1))
    fi
  done

  if [ "$SKILL_COUNT" -eq 0 ]; then
    fail "No skill files found in $REPO_DIR/.claude/commands/"
  fi

  # Copy references and templates
  echo "  Copying references and templates..."
  rm -rf "$NEMOIT_DIR"
  cp -r "$REPO_DIR/.claude/nemo-it" "$NEMOIT_DIR"

  [ -d "$NEMOIT_DIR/references" ] || fail "Copy failed -- references directory missing."

  # Write version file
  if [ -f "$REPO_DIR/VERSION" ]; then
    cp "$REPO_DIR/VERSION" "$VERSION_FILE"
  else
    echo "0.0.0" > "$VERSION_FILE"
  fi
}

# ---------------------------------------------------------------------------
# Report results
# ---------------------------------------------------------------------------

report() {
  local new_ver
  new_ver="$(installed_version)"

  echo ""
  if [ "$ACTION" = "update" ]; then
    echo "Updated successfully! (v${OLD_VERSION} -> v${new_ver})"
  else
    echo "Installed successfully! (v${new_ver})"
  fi

  echo ""
  echo "  Skills installed:"
  echo "    /nemo-it  -- Security attestation (scan any app)"
  echo ""
  echo "  Files copied to:"
  echo "    $COMMANDS_DIR/nemo-it.md"
  echo "    $NEMOIT_DIR/ (references, templates)"
  echo ""
  echo "  IMPORTANT: Restart Claude Code for changes to take effect."
  echo ""
  echo "  To get started:"
  echo "    cd ~/Documents/GitHub/my-app"
  echo "    claude"
  echo "    /nemo-it"
  echo ""
  echo "  Scan modes:"
  echo "    /nemo-it             Full scan (everything)"
  echo "    /nemo-it guardrails  NeMo AI safety only"
  echo "    /nemo-it owasp       OWASP Testing Guide only"
  echo "    /nemo-it deps        Dependency scanning only"
  echo "    /nemo-it sast        Static analysis only"
  echo ""
  echo "  To update later:"
  echo "    curl -fsSL https://raw.githubusercontent.com/${GITHUB_REPO}/${GITHUB_BRANCH}/install.sh | bash"
  echo ""
}

# ---------------------------------------------------------------------------
# Check for updates
# ---------------------------------------------------------------------------

check_update() {
  local current remote
  current="$(installed_version)"
  remote="$(remote_version)"

  if [ "$remote" = "unknown" ]; then
    echo "Could not check for updates. Verify your internet connection."
    return 1
  fi

  if [ "$current" = "$remote" ]; then
    echo "You're already on the latest version (v${current})."
    return 0
  fi

  echo "Update available: v${current} -> v${remote}"
  return 2
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

main() {
  OLD_VERSION="$(installed_version)"
  if [ "$OLD_VERSION" = "none" ]; then
    ACTION="install"
  else
    ACTION="update"
  fi

  echo ""
  if [ "$ACTION" = "update" ]; then
    echo "Updating /nemo-it skill (currently v${OLD_VERSION})..."
  else
    echo "Installing /nemo-it skill into Claude Code..."
  fi
  echo ""

  detect_source
  if [ "$SOURCE" = "remote" ]; then
    download_repo
  fi

  install_skill
  report
}

if [ "${1:-}" = "check" ]; then
  check_update
  exit $?
fi

main
