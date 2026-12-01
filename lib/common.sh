# shared helpers for agent modules
# shellcheck shell=bash

say() { printf '%s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

ensure_dir() { local d; for d in "$@"; do mkdir -p "$d"; done; }

oc_dir() { printf '%s\n' "${XDG_CONFIG_HOME:-$HOME/.config}/opencode"; }

ensure_local_bin() {
  ensure_dir "$HOME/.local/bin"
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) say "note: ~/.local/bin is not in PATH for this shell" ;;
  esac
}

# Symlink by default; AGENTS_COPY=1 copies instead.
link_or_copy() {
  local src="$1" dst="$2"
  ensure_dir "$(dirname "$dst")"
  if [ "${AGENTS_COPY:-0}" = "1" ]; then
    cp -f "$src" "$dst"
    say "  copy  $dst"
  else
    ln -sfn "$src" "$dst"
    say "  link  $dst"
  fi
}

backup_then_remove() {
  local p="$1"
  [ -e "$p" ] || [ -L "$p" ] || return 0
  cp -a "$p" "$p.bak.$(date +%Y%m%d%H%M%S)" 2>/dev/null || true
  rm -f "$p"
}
