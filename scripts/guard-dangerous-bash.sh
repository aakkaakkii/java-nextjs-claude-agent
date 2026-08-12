#!/bin/bash
# PreToolUse hook (Bash): force an explicit confirmation for a short list of
# clearly destructive command patterns, instead of silently blocking or allowing them.
set -uo pipefail

command -v jq >/dev/null 2>&1 || exit 0

INPUT=$(cat)
CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)
[ -z "$CMD" ] && exit 0

ask() {
  jq -n --arg reason "$1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "ask", permissionDecisionReason: $reason}}'
  exit 0
}

if printf '%s' "$CMD" | grep -qE '(^|[;&|]|\s)rm\s+(-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*|-[a-zA-Z]*f[a-zA-Z]*r[a-zA-Z]*)\s+(/|~|\$HOME)(\s|$)'; then
  ask "This deletes an entire home or root directory. Confirm this is really intended."
fi

if printf '%s' "$CMD" | grep -qE 'git\s+push\b.*(--force|-f\b)' \
  && printf '%s' "$CMD" | grep -qE '\b(main|master)\b'; then
  ask "Force-push to main/master detected. Confirm this is really intended."
fi

exit 0
