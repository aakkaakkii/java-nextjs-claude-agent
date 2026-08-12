#!/bin/bash
# PostToolUse hook (Write|Edit): best-effort auto-format the touched file.
# Always exits 0 — formatting is a courtesy, never a blocker.
set -uo pipefail

command -v jq >/dev/null 2>&1 || exit 0

INPUT=$(cat)
FILE=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -z "$FILE" ] && exit 0
[ -f "$FILE" ] || exit 0

find_up() {
  local dir marker
  dir=$(dirname "$1")
  marker="$2"
  while [ "$dir" != "/" ] && [ -n "$dir" ]; do
    [ -f "$dir/$marker" ] && { printf '%s' "$dir"; return 0; }
    dir=$(dirname "$dir")
  done
  return 1
}

case "$FILE" in
  *.java)
    MODULE=$(find_up "$FILE" "pom.xml") || exit 0
    if grep -q "spotless" "$MODULE/pom.xml" 2>/dev/null; then
      (cd "$MODULE" && timeout 30 mvn -q com.diffplug.spotless:spotless-maven-plugin:apply >/dev/null 2>&1) || true
    fi
    ;;
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs)
    MODULE=$(find_up "$FILE" "package.json") || exit 0
    if [ -x "$MODULE/node_modules/.bin/prettier" ]; then
      (cd "$MODULE" && timeout 20 ./node_modules/.bin/prettier --write "$FILE" >/dev/null 2>&1) || true
    fi
    if [ -x "$MODULE/node_modules/.bin/eslint" ]; then
      (cd "$MODULE" && timeout 20 ./node_modules/.bin/eslint --fix "$FILE" >/dev/null 2>&1) || true
    fi
    ;;
esac

exit 0
