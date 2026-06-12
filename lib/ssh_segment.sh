#!/usr/bin/env bash

prompt_ssh_segment() {
  local host=""
  if [[ -n "${SSH_CONNECTION:-}" ]]; then
    host="${HOSTNAME:-}"
    if [[ -z "$host" ]]; then
      host="$(hostname 2>/dev/null || true)"
    fi
  fi
  if [[ -n "$host" ]]; then
    printf 'ssh:%s' "$host"
  fi
}
