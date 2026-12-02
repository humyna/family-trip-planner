#!/usr/bin/env bash
# family-trip-planner installer for macOS / Linux (also works in WSL and Git Bash).
# Usage: ./install.sh [options]   (run ./install.sh --help for details)
set -euo pipefail

SKILL_NAME="family-trip-planner"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILES=("SKILL.md" "LICENSE")

TARGET="auto"
PROJECT=0
CUSTOM_DIR=""
FORCE=0
UNINSTALL=0

usage() {
  cat <<'EOF'
Install the family-trip-planner skill.

Usage: ./install.sh [--target NAME] [--project] [--dir PATH] [--force] [--uninstall]

Targets (--target, default: auto):
  auto       Install for every supported tool found on this computer
  claude     Claude Code            ~/.claude/skills      (project: ./.claude/skills)
  codex      OpenAI Codex           ~/.codex/skills       (project: ./.codex/skills)
  gemini     Gemini CLI             ~/.gemini/skills      (project: ./.gemini/skills)
  agents     Shared agent folder    ~/.agents/skills      (project: ./.agents/skills)
  workbuddy  WorkBuddy              ~/.workbuddy/skills   (home folder only)
  all        All of the above
  zip        Build dist/family-trip-planner.zip to upload in the Claude app
  prompt     Build dist/PROMPT.md to paste into any chat model (ChatGPT, DeepSeek, Kimi, ...)

Options:
  --project      Install into the current project folder instead of your home folder
  --dir PATH     Install into a custom skills folder (overrides --target)
  --force        Overwrite an existing install without making a backup
  --uninstall    Remove the skill from the chosen target(s)
  -h, --help     Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--target) TARGET="${2:-}"; shift 2 ;;
    -p|--project) PROJECT=1; shift ;;
    -d|--dir) CUSTOM_DIR="${2:-}"; shift 2 ;;
    -f|--force) FORCE=1; shift ;;
    -u|--uninstall) UNINSTALL=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

if [[ ! -f "$SRC_DIR/SKILL.md" ]]; then
  echo "SKILL.md not found next to this script ($SRC_DIR)." >&2
  exit 1
fi

# Resolve the skills folder for a tool. Honours CLAUDE_CONFIG_DIR and CODEX_HOME.
skills_dir() {
  local tool="$1"
  if [[ $PROJECT -eq 1 ]]; then
    case "$tool" in
      claude) echo "$PWD/.claude/skills" ;;
      codex) echo "$PWD/.codex/skills" ;;
      gemini) echo "$PWD/.gemini/skills" ;;
      agents) echo "$PWD/.agents/skills" ;;
      workbuddy) echo "$HOME/.workbuddy/skills" ;;  # WorkBuddy only reads skills from your home folder
    esac
  else
    case "$tool" in
      claude) echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
      codex) echo "${CODEX_HOME:-$HOME/.codex}/skills" ;;
      gemini) echo "$HOME/.gemini/skills" ;;
      agents) echo "$HOME/.agents/skills" ;;
      workbuddy) echo "$HOME/.workbuddy/skills" ;;
    esac
  fi
}

# Folder whose presence means the tool is installed (used by --target auto).
tool_home() {
  case "$1" in
    claude) echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" ;;
    codex) echo "${CODEX_HOME:-$HOME/.codex}" ;;
    gemini) echo "$HOME/.gemini" ;;
    workbuddy) echo "$HOME/.workbuddy" ;;
  esac
}

install_to() {
  local base="$1" dest="$1/$SKILL_NAME"
  if [[ $UNINSTALL -eq 1 ]]; then
    if [[ -d "$dest" ]]; then rm -rf "$dest"; echo "Removed  $dest"; else echo "Not found $dest"; fi
    return
  fi
  mkdir -p "$base"
  if [[ -e "$dest" ]]; then
    if [[ $FORCE -eq 1 ]]; then
      rm -rf "$dest"
    else
      # Keep backups outside the skills folder, or the tool would load them as a second copy.
      local backup_root backup n=1
      backup_root="$(dirname "$base")/.skill-backups"
      mkdir -p "$backup_root"
      backup="$backup_root/$SKILL_NAME-$(date +%Y%m%d%H%M%S)"
      while [[ -e "$backup" ]]; do backup="$backup_root/$SKILL_NAME-$(date +%Y%m%d%H%M%S)-$n"; n=$((n+1)); done
      mv "$dest" "$backup"
      echo "Backed up the old version to $backup"
    fi
  fi
  mkdir -p "$dest"
  for f in "${FILES[@]}"; do
    if [[ -f "$SRC_DIR/$f" ]]; then cp "$SRC_DIR/$f" "$dest/$f"; fi
  done
  echo "Installed $dest"
}

build_zip() {
  local stage out
  stage="$(mktemp -d)"
  out="$SRC_DIR/dist/$SKILL_NAME.zip"
  mkdir -p "$stage/$SKILL_NAME" "$SRC_DIR/dist"
  for f in "${FILES[@]}"; do
    if [[ -f "$SRC_DIR/$f" ]]; then cp "$SRC_DIR/$f" "$stage/$SKILL_NAME/$f"; fi
  done
  rm -f "$out"
  if command -v zip >/dev/null 2>&1; then
    (cd "$stage" && zip -qr "$out" "$SKILL_NAME")
  elif command -v python3 >/dev/null 2>&1; then
    (cd "$stage" && python3 -m zipfile -c "$out" "$SKILL_NAME")
  else
    echo "Need either 'zip' or 'python3' to build the zip." >&2
    rm -rf "$stage"; exit 1
  fi
  rm -rf "$stage"
  echo "Built $out"
  echo "Upload it in the Claude app: Customize > Skills > + > Create skill > Upload a skill."
}

build_prompt() {
  local out="$SRC_DIR/dist/PROMPT.md"
  mkdir -p "$SRC_DIR/dist"
  {
    echo "请在本次对话中按下面的说明工作。没有联网、文档或提醒工具时，按「工具不全时怎么办」一节的替代做法处理。"
    echo
    # Drop the YAML front matter (the first block between two '---' lines).
    awk 'NR==1 && $0=="---" {skip=1; next} skip && $0=="---" {skip=0; lead=1; next} skip {next} lead && $0=="" {next} {lead=0; print}' "$SRC_DIR/SKILL.md"
  } > "$out"
  echo "Built $out"
  echo "Paste its content into the system prompt / custom instructions of any chat model."
}

if [[ -n "$CUSTOM_DIR" ]]; then
  install_to "$CUSTOM_DIR"
  exit 0
fi

case "$TARGET" in
  zip) build_zip ;;
  prompt) build_prompt ;;
  claude|codex|gemini|agents|workbuddy) install_to "$(skills_dir "$TARGET")" ;;
  all)
    for t in claude codex gemini agents workbuddy; do install_to "$(skills_dir "$t")"; done ;;
  auto)
    found=0
    for t in claude codex gemini workbuddy; do
      if [[ -d "$(tool_home "$t")" ]]; then
        install_to "$(skills_dir "$t")"; found=1
      fi
    done
    if [[ $found -eq 0 ]]; then
      echo "No supported tool found (looked for ~/.claude, ~/.codex, ~/.gemini, ~/.workbuddy)." >&2
      echo "Pick one with --target, e.g. ./install.sh --target claude, or run ./install.sh --target prompt." >&2
      exit 1
    fi ;;
  *) echo "Unknown target: $TARGET" >&2; usage; exit 2 ;;
esac

if [[ "$TARGET" != "zip" && "$TARGET" != "prompt" && $UNINSTALL -eq 0 ]]; then
  echo "Done. Start a new session in your AI tool so it picks up the skill."
fi
