#!/usr/bin/env bash
# PreToolUse hook (Bash): blocks any git/gh command that changes repository state.
# Only the site owner commits, pushes, or switches branches: pushing to main publishes the site.
# Read-only commands (status, diff, log, show, blame, branch listing, fetch...) are allowed.

input="$(cat)"

git_writes='commit|push|pull|reset|checkout|switch|restore|stash|rebase|merge|cherry-pick|revert|tag|add|rm|mv|clean|am|apply|filter-branch|filter-repo|update-ref|update-index|replace|notes|worktree|submodule|gc|prune|init|clone'

# git [-C path | -c key=val ...] <write-subcommand>
if printf '%s' "$input" | grep -Eq "(^|[^[:alnum:]_./-])git([[:space:]]+-[cC][[:space:]]+[^[:space:]]+)*[[:space:]]+(${git_writes})([[:space:]\"';&|)]|\$)"; then
  echo "BLOCKED by project guardrail: git commands that modify the repository (commit, push, add, checkout, reset, stash...) are reserved for the site owner. Use read-only git commands (status, diff, log, show) and tell the user what to run instead." >&2
  exit 2
fi

# git branch with destructive/move flags
if printf '%s' "$input" | grep -Eq "(^|[^[:alnum:]_./-])git([[:space:]]+-[cC][[:space:]]+[^[:space:]]+)*[[:space:]]+branch[[:space:]]+(-[dDmMcCf]|--delete|--move|--copy|--force|--set-upstream)"; then
  echo "BLOCKED by project guardrail: modifying branches is reserved for the site owner." >&2
  exit 2
fi

# gh commands that publish or modify remote state
if printf '%s' "$input" | grep -Eq "(^|[^[:alnum:]_./-])gh[[:space:]]+(pr[[:space:]]+(create|merge|close|edit|comment|review)|release|workflow[[:space:]]+(run|enable|disable)|run[[:space:]]+(rerun|cancel)|repo[[:space:]]+(create|edit|delete|fork|sync)|issue[[:space:]]+(create|close|edit|comment))"; then
  echo "BLOCKED by project guardrail: gh commands that modify GitHub state are reserved for the site owner." >&2
  exit 2
fi

exit 0
