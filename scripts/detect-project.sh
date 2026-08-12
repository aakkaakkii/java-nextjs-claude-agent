#!/bin/bash
# SessionStart hook: summarize the detected Java/Next.js project layout as additionalContext.
set -uo pipefail

command -v jq >/dev/null 2>&1 || exit 0

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cd "$PROJECT_DIR" 2>/dev/null || exit 0

lines=()

detect_backend() {
  local dir="$1" label="$2"
  if [ -f "$dir/pom.xml" ]; then
    if grep -q "spring-boot" "$dir/pom.xml" 2>/dev/null; then
      lines+=("${label}Backend: Maven + Spring Boot")
    else
      lines+=("${label}Backend: Maven")
    fi
  elif [ -f "$dir/build.gradle" ] || [ -f "$dir/build.gradle.kts" ]; then
    lines+=("${label}Backend: Gradle")
  fi
}

detect_frontend() {
  local dir="$1" label="$2"
  [ -f "$dir/package.json" ] || return 0
  if grep -q '"next"' "$dir/package.json" 2>/dev/null; then
    local pm="npm"
    [ -f "$dir/pnpm-lock.yaml" ] && pm="pnpm"
    [ -f "$dir/yarn.lock" ] && pm="yarn"
    [ -f "$dir/bun.lockb" ] && pm="bun"
    lines+=("${label}Frontend: Next.js (${pm})")
  fi
}

# Root
detect_backend "." ""
detect_frontend "." ""

# One level down, for a typical monorepo (e.g. backend/, frontend/, api/, web/)
for d in */ ; do
  d="${d%/}"
  case "$d" in
    node_modules|target|build|dist|.git) continue ;;
  esac
  detect_backend "$d" "Module '$d' "
  detect_frontend "$d" "Module '$d' "
done

[ ${#lines[@]} -eq 0 ] && exit 0

context="Detected project stack ($(printf '%s; ' "${lines[@]}" | sed 's/; $//')):"$'\n'
for l in "${lines[@]}"; do
  context="${context}- ${l}"$'\n'
done

jq -n --arg ctx "$context" '{hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $ctx}}'
