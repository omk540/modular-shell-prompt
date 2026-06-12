#!/usr/bin/env bash
# Modular shell prompt entry point. Source this file from ~/.bashrc.

PROMPT_ROOT="${PROMPT_ROOT:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
PROMPT_CONFIG="${PROMPT_CONFIG:-$PROMPT_ROOT/config/prompt.toml}"

prompt_config_value() {
  local key="$1"
  local fallback="$2"
  local value=""
  if [[ -r "$PROMPT_CONFIG" ]]; then
    value="$(awk -v key="$key" '
      $0 ~ "^[[:space:]]*" key "[[:space:]]*=" {
        sub(/^[^=]*=[[:space:]]*/, "", $0)
        gsub(/^"|"[[:space:]]*$/, "", $0)
        print
        exit
      }
    ' "$PROMPT_CONFIG")"
  fi
  printf '%s\n' "${value:-$fallback}"
}

prompt_bool() {
  case "${1:-}" in
    true|TRUE|1|yes|on) printf 'true\n' ;;
    *) printf 'false\n' ;;
  esac
}

PROMPT_SHOW_GIT="$(prompt_bool "$(prompt_config_value show_git true)")"
PROMPT_SHOW_EXIT="$(prompt_bool "$(prompt_config_value show_exit true)")"
PROMPT_SHOW_SSH="$(prompt_bool "$(prompt_config_value show_ssh false)")"
PROMPT_COLOR="$(prompt_config_value color auto)"
PROMPT_SEPARATOR="$(prompt_config_value separator " ")"

# shellcheck source=lib/git_segment.sh
source "$PROMPT_ROOT/lib/git_segment.sh"
# shellcheck source=lib/exit_segment.sh
source "$PROMPT_ROOT/lib/exit_segment.sh"
# shellcheck source=lib/ssh_segment.sh
source "$PROMPT_ROOT/lib/ssh_segment.sh"

prompt_color() {
  local code="$1"
  local text="$2"
  if [[ "$PROMPT_COLOR" == "never" ]]; then
    printf '%s' "$text"
  else
    printf '\001\e[%sm\002%s\001\e[0m\002' "$code" "$text"
  fi
}

prompt_command() {
  local status=$?
  local suffix=""
  local segment

  if [[ "$PROMPT_SHOW_SSH" == "true" ]]; then
    segment="$(prompt_ssh_segment)"
    [[ -n "$segment" ]] && suffix+="${PROMPT_SEPARATOR}${segment}"
  fi

  if [[ "$PROMPT_SHOW_GIT" == "true" ]]; then
    segment="$(prompt_git_segment)"
    [[ -n "$segment" ]] && suffix+="${PROMPT_SEPARATOR}$(prompt_color '0;33' "$segment")"
  fi

  if [[ "$PROMPT_SHOW_EXIT" == "true" ]]; then
    segment="$(prompt_exit_segment "$status")"
    if [[ "$status" -eq 0 ]]; then
      suffix+="${PROMPT_SEPARATOR}$(prompt_color '0;32' "$segment")"
    else
      suffix+="${PROMPT_SEPARATOR}$(prompt_color '0;31' "$segment")"
    fi
  fi

  PS1="$(prompt_color '1;34' '\u@\h'):$(prompt_color '1;32' '\w')${suffix} \$ "
}

case "${PROMPT_COMMAND:-}" in
  *prompt_command*) ;;
  *) PROMPT_COMMAND="prompt_command${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac
