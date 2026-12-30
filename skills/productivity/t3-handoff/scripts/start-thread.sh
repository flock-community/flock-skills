#!/bin/sh
# Start a T3 Code thread in the current project, seeded with a handoff summary, and print its link.
# Usage: start-thread.sh <title> <summary-file> [<worktree-base> <new-branch>]
set -eu

if [ $# -ne 2 ] && [ $# -ne 4 ]; then
  echo "usage: $0 <title> <summary-file> [<worktree-base> <new-branch>]" >&2
  exit 64
fi
title=$1
summary=$2
[ -s "$summary" ] || { echo "summary file is missing or empty: $summary" >&2; exit 66; }

# Prefer the CLI T3 Code installs next to its data: a t3 on PATH can be a different
# version than the running server, and then refuses to open its database.
t3="${T3CODE_HOME:-$HOME/.t3}/bin/t3"
[ -x "$t3" ] || t3=$(command -v t3) || { echo "t3 CLI not found: is this session running in T3 Code?" >&2; exit 127; }

if [ $# -eq 4 ]; then
  set -- --worktree "$3" --branch "$4"
else
  set --
fi

# Continue on this thread's provider and model: without --model, thread start needs a
# project default model and fails when the project has none.
# Continue in this thread's project: thread start refuses '.' in a git worktree that
# several projects share.
project=.
if [ -n "${T3CODE_THREAD_ID:-}" ]; then
  current=$("$t3" thread show --json "$T3CODE_THREAD_ID")
  project=$(printf '%s' "$current" | sed -n 's/^{"thread":{[^{}]*"projectId":"\([^"]*\)".*/\1/p')
  [ -n "$project" ] || project=.
  provider=$(printf '%s' "$current" | sed -n 's/^{"thread":{.*"providerInstanceId":"\([^"]*\)".*/\1/p')
  model=$(printf '%s' "$current" | sed -n 's/^{"thread":{[^}]*"model":"\([^"]*\)".*/\1/p')
  if [ -n "$provider" ] && [ -n "$model" ]; then
    set -- "$@" --provider "$provider" --model "$model"
  fi
fi

started=$("$t3" thread start --title "$title" --json "$@" "$project" - < "$summary")
id=$(printf '%s' "$started" | sed -n 's/.*"threadId":"\([^"]*\)".*/\1/p')
[ -n "$id" ] || { echo "thread start returned no thread id: $started" >&2; exit 70; }
# thread start prints no link; thread show does.
link=$("$t3" thread show --json "$id" | sed -n 's/^{"thread":{[^}]*"link":"\([^"]*\)".*/\1/p')
echo "${link:-thread started: $id}"
