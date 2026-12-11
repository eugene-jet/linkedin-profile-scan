#!/bin/bash
# SessionStart hook (startup) for Claude Code.
#
# The copy in ~/.claude/hooks serves every project on this machine. A project
# also keeps an identical copy in .claude/hooks, registered in its own
# .claude/settings.json, so that its worktrees, cloud sessions and teammates
# get the hook as well. The user settings and the project settings register
# the same command, which runs the project's copy when there is one and this
# copy otherwise. Claude Code runs identical hook commands only once, so the
# notes below are never printed twice.
#
# Tells Claude how far the current branch is behind the remote default branch
# and, when the project keeps status notes (docs/claude/status.md, or
# docs/status.md), prints their «Наступні кроки» section, or «Next steps» in a
# project whose docs are in English, as it stands on that branch. It is
# read-only: it fetches the default branch into its remote-tracking ref and
# never pulls, merges or switches branches. Whatever goes wrong (no git, no remote, no network), it exits 0
# quietly, so a session never waits on it for more than a few seconds.

# The session's own folder comes from the hook input's `cwd` field. In a
# worktree session CLAUDE_PROJECT_DIR names the main checkout instead, so it is
# only a fallback, for a run by hand or an input without `cwd`. The terminal
# check keeps a run by hand from waiting on stdin.
cwd=""
[ -t 0 ] || cwd=$(jq -r '.cwd // empty' 2>/dev/null)
cd "${cwd:-${CLAUDE_PROJECT_DIR:-$PWD}}" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

# The remote default branch: origin/HEAD when it is set, otherwise origin/main
# or origin/master.
base=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
if [ -z "$base" ]; then
  for name in main master; do
    if git show-ref --verify --quiet "refs/remotes/origin/$name"; then
      base="origin/$name"
      break
    fi
  done
fi
[ -n "$base" ] || exit 0

# Fetch for at most 5 seconds and never ask for credentials. macOS has no
# `timeout`, so perl's alarm stands in for it. The subshell, with its stderr
# discarded, keeps bash's "Alarm clock" notice out of the hook's output.
stale=""
if ! (GIT_TERMINAL_PROMPT=0 perl -e 'alarm shift; exec @ARGV' 5 \
  git fetch --quiet origin "${base#origin/}"; exit $?) 2>/dev/null; then
  stale=" (не вдалося оновити з remote, дані можуть бути застарілими)"
fi

branch=$(git branch --show-current 2>/dev/null)
behind=$(git rev-list --count "HEAD..$base" 2>/dev/null)
if [ -n "$behind" ]; then
  if [ "$behind" = "0" ]; then
    echo "Git: гілка ${branch:-(detached HEAD)} не відстає від $base$stale."
  else
    echo "Git: гілка ${branch:-(detached HEAD)} відстає від $base на $behind коміт(ів)$stale."
  fi
fi

# The project's next steps, taken from the default branch so that a stale
# worktree still sees the latest notes.
status=""
for file in docs/claude/status.md docs/status.md; do
  status=$(git show "$base:$file" 2>/dev/null) && break
done
[ -n "$status" ] || exit 0
section=$(printf '%s\n' "$status" | awk '
  /^## (Наступні кроки|Next steps)/ { inside = 1; print; next }
  inside && /^## /                  { exit }
  inside                            { print }
' | head -n 60)
if [ -n "$section" ]; then
  echo
  echo "З $file на $base:"
  printf '%s\n' "$section"
fi
exit 0
