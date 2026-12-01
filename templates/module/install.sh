#!/usr/bin/env bash
# Module template. Copy to modules/<name>/ and adapt.
set -euo pipefail

MODULE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$MODULE/../.." && pwd)"
# shellcheck source=../../lib/common.sh
. "$ROOT/lib/common.sh"

OC="$(oc_dir)"
BIN="$HOME/.local/bin/example"
ensure_local_bin

# 1. CLI or tool (optional)
# link_or_copy "$MODULE/bin/example" "$BIN"

# 2. Agent and commands (namespaced by directory name)
# link_or_copy "$MODULE/agents/example/main.md" "$OC/agents/example/main.md"
# link_or_copy "$MODULE/commands/example/run.md" "$OC/commands/example/run.md"

# 3. Project-specific config (outside the repo!)
# ensure_dir "${XDG_CONFIG_HOME:-$HOME/.config}/example"
# [ -f "$CONFIG" ] || cat >"$CONFIG" <<EOF
# PARAM=value
# EOF

# 4. Dependencies, clones, etc.

# 5. Optional timer: only if called with --timer
# WITH_TIMER=0; for a in "$@"; do [ "$a" = "--timer" ] && WITH_TIMER=1; done

say "module example: nothing to do yet (edit modules/example/install.sh)"
