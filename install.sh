#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Install the modular shell prompt.

Usage: ./install.sh [--dry-run] [--bashrc PATH]

Options:
  --dry-run      Print actions without changing files.
  --bashrc PATH  Bash startup file to update (default: $HOME/.bashrc).
  -h, --help     Show this help.
USAGE
}

DRY_RUN=0
BASHRC="${HOME}/.bashrc"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --bashrc)
      if [[ $# -lt 2 ]]; then
        printf 'missing value for --bashrc\n' >&2
        exit 1
      fi
      BASHRC="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${XDG_CONFIG_HOME:-$HOME/.config}/modular-prompt"
MARKER="# modular shell prompt"
SOURCE_LINE=". \"$TARGET/prompt.sh\""

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf 'dry-run: %s\n' "$*"
  else
    "$@"
  fi
}

run mkdir -p "$TARGET/lib" "$TARGET/config"
run cp "$ROOT/prompt.sh" "$TARGET/prompt.sh"
run cp "$ROOT/lib/git_segment.sh" "$TARGET/lib/git_segment.sh"
run cp "$ROOT/lib/exit_segment.sh" "$TARGET/lib/exit_segment.sh"
run cp "$ROOT/lib/ssh_segment.sh" "$TARGET/lib/ssh_segment.sh"
run cp "$ROOT/config/prompt.toml" "$TARGET/config/prompt.toml"

if [[ -f "$BASHRC" ]] && grep -Fq "$MARKER" "$BASHRC"; then
  printf 'startup file already configured: %s\n' "$BASHRC"
  exit 0
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  printf 'dry-run: append prompt source line to %s\n' "$BASHRC"
  exit 0
fi

mkdir -p "$(dirname -- "$BASHRC")"
{
  printf '\n%s\n' "$MARKER"
  printf '%s\n' "$SOURCE_LINE"
} >> "$BASHRC"
printf 'prompt installed in %s\n' "$TARGET"
