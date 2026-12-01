#!/usr/bin/env bash
# Root dispatcher. Contains no project-specific logic: every module owns its install.sh.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULES="$ROOT/modules"
# shellcheck source=lib/common.sh
. "$ROOT/lib/common.sh"
COPY=0
TIMER=0
TARGETS=()

usage() {
  cat <<EOF
usage: $(basename "$0") [options] <module|all>

options:
  --list     list available modules
  --copy     copy agent files instead of symlinking
  --timer    let modules install their background timer (if supported)

examples:
  ./install.sh --list
  ./install.sh sites
  ./install.sh all
EOF
}

list_modules() {
  local d name desc
  for d in "$MODULES"/*/; do
    [ -f "$d/module.conf" ] || continue
    name=""; desc=""
    # shellcheck disable=SC1090
    ( . "$d/module.conf"; printf '%-14s %s\n' "${NAME:-$(basename "$d")}" "${DESCRIPTION:-}" )
  done
}

for arg in "$@"; do
  case "$arg" in
    --list) list_modules; exit 0 ;;
    --copy) COPY=1 ;;
    --timer) TIMER=1 ;;
    -h|--help) usage; exit 0 ;;
    *) TARGETS+=("$arg") ;;
  esac
done

if [ "${#TARGETS[@]}" -eq 0 ]; then
  usage
  printf '\nmodules:\n'
  list_modules
  exit 0
fi

if [ "${TARGETS[0]}" = "all" ]; then
  TARGETS=()
  for d in "$MODULES"/*/; do
    [ -f "$d/module.conf" ] && TARGETS+=("$(basename "$d")")
  done
fi

for name in "${TARGETS[@]}"; do
  dir="$MODULES/$name"
  [ -d "$dir" ] || die "module not found: $name"
  [ -x "$dir/install.sh" ] || die "module $name has no executable install.sh"
  printf '\n== module: %s ==\n' "$name"
  args=()
  [ "$TIMER" -eq 1 ] && args+=(--timer)
  if [ "${#args[@]}" -gt 0 ]; then
    ( cd "$dir" && AGENTS_COPY="$COPY" ./install.sh "${args[@]}" )
  else
    ( cd "$dir" && AGENTS_COPY="$COPY" ./install.sh )
  fi
done

printf '\nDone.\n'
