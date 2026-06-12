#!/usr/bin/env bash

prompt_git_segment() {
  command -v git >/dev/null 2>&1 || return 0
  local branch
  branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)" || return 0
  if [[ -z "$branch" ]]; then
    return 0
  fi
  if [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then
    printf '(%s*)' "$branch"
  else
    printf '(%s)' "$branch"
  fi
}
