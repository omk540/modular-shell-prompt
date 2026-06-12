#!/usr/bin/env bash

prompt_exit_segment() {
  local status="${1:-0}"
  if [[ "$status" =~ ^[0-9]+$ ]]; then
    printf '[%s]' "$status"
  else
    printf '[?]'
  fi
}
