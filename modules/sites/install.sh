#!/usr/bin/env bash
# Module: Hugo sites rnbo.space and c-t.space.
set -euo pipefail

MODULE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$MODULE/../.." && pwd)"
# shellcheck source=../../lib/common.sh
. "$ROOT/lib/common.sh"

HUGO_VERSION="0.150.1"
SITES_ROOT="${SITES_ROOT:-$HOME/sites}"
PROJECTS=(rnbo-space c-t-space)
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/site-sync"
CONFIG="$CONFIG_DIR/config"
STATE_DIR="$HOME/.local/state/site-sync"
OC="$(oc_dir)"
BIN="$HOME/.local/bin/site-sync"
LABEL="com.yopstaru.site-sync"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
WITH_TIMER=0
for arg in "$@"; do
  [ "$arg" = "--timer" ] && WITH_TIMER=1
done

say "== sites module =="
say "sites root: $SITES_ROOT"

command -v git >/dev/null 2>&1 || die "git not found"
ensure_dir "$SITES_ROOT" "$CONFIG_DIR" "$STATE_DIR"
ensure_local_bin

# --- Hugo ---------------------------------------------------------------
HUGO_BIN="$(command -v hugo || true)"
if [ -z "$HUGO_BIN" ]; then
  say "Hugo not found, installing $HUGO_VERSION extended..."
  OS="$(uname -s)"
  if [ "$OS" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
    brew install hugo
    HUGO_BIN="$(command -v hugo)"
  else
    case "$(uname -m)" in
      x86_64) pkg=linux-amd64; [ "$OS" = "Darwin" ] && pkg=darwin-universal ;;
      arm64|aarch64) pkg=linux-arm64; [ "$OS" = "Darwin" ] && pkg=darwin-universal ;;
      *) die "unsupported arch $(uname -m)" ;;
    esac
    tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/hugo.tgz" \
      "https://github.com/gohugoio/hugo/releases/download/v$HUGO_VERSION/hugo_extended_${HUGO_VERSION}_${pkg}.tar.gz"
    tar -xzf "$tmp/hugo.tgz" -C "$tmp" hugo
    install -m 755 "$tmp/hugo" "$HOME/.local/bin/hugo"
    rm -rf "$tmp"
    HUGO_BIN="$HOME/.local/bin/hugo"
  fi
fi
say "Hugo: $HUGO_BIN ($("$HUGO_BIN" version | cut -d' ' -f2))"

# --- CLI ----------------------------------------------------------------
link_or_copy "$MODULE/bin/site-sync" "$BIN"
chmod +x "$BIN" 2>/dev/null || true

# --- OpenCode agent and commands ---------------------------------------
say "OpenCode:"
link_or_copy "$MODULE/agents/site/sync.md" "$OC/agents/site/sync.md"
link_or_copy "$MODULE/commands/site/sync.md" "$OC/commands/site/sync.md"
link_or_copy "$MODULE/commands/site/status.md" "$OC/commands/site/status.md"
link_or_copy "$MODULE/commands/site/publish.md" "$OC/commands/site/publish.md"
# remove legacy un-namespaced files from the first version
backup_then_remove "$OC/agents/site-sync.md"
backup_then_remove "$OC/commands/sync.md"
backup_then_remove "$OC/commands/sync-status.md"

# --- OpenCode skills ----------------------------------------------------
for skill in "$MODULE"/skills/*/; do
  [ -d "$skill" ] || continue
  sname="$(basename "$skill")"
  for f in "$skill"/SKILL.md "$skill"/references/*.md; do
    [ -f "$f" ] || continue
    rel="${f#"$skill"/}"
    link_or_copy "$f" "$OC/skills/$sname/$rel"
  done
done

# --- Config -------------------------------------------------------------
if [ -f "$CONFIG" ]; then
  say "config: $CONFIG exists"
else
  cat >"$CONFIG" <<EOF
SITES_ROOT="$SITES_ROOT"
PROJECTS=(${PROJECTS[*]})
HUGO_BIN="$HUGO_BIN"
NOTIFY=1
STATE_DIR="$STATE_DIR"
EOF
  say "config: $CONFIG written"
fi

# --- GitHub access and clones ------------------------------------------
GH_OUT="$(ssh -o BatchMode=yes -o ConnectTimeout=8 -T git@github.com 2>&1 || true)"
if printf '%s' "$GH_OUT" | grep -q "successfully authenticated"; then
  say "GitHub: authenticated"
  GH_OK=1
else
  say "GitHub: NOT authenticated — add an SSH key first"
  GH_OK=0
fi

for p in "${PROJECTS[@]}"; do
  if [ -d "$SITES_ROOT/$p/.git" ]; then
    say "clone: $p already present"
  elif [ "$GH_OK" -eq 1 ]; then
    say "clone: $p"
    git clone -q "git@github.com:yopstaru-alt/$p.git" "$SITES_ROOT/$p"
  else
    say "clone: $p skipped (no GitHub auth)"
  fi
done

# --- Optional timer -----------------------------------------------------
if [ "$WITH_TIMER" -eq 1 ]; then
  if [ "$(uname -s)" = "Darwin" ]; then
    cat >"$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>$BIN</string>
    <string>pull</string>
    <string>--quiet</string>
  </array>
  <key>StartInterval</key><integer>900</integer>
  <key>RunAtLoad</key><true/>
  <key>EnvironmentVariables</key>
  <dict>
    <key>PATH</key><string>$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
    <key>HOME</key><string>$HOME</string>
  </dict>
  <key>StandardOutPath</key><string>$STATE_DIR/launchd.log</string>
  <key>StandardErrorPath</key><string>$STATE_DIR/launchd.log</string>
</dict>
</plist>
EOF
    launchctl bootout "gui/$(id -u)/$LABEL" >/dev/null 2>&1 || true
    if launchctl bootstrap "gui/$(id -u)" "$PLIST" >/dev/null 2>&1; then
      say "timer: launchd every 15 min"
    else
      launchctl load -w "$PLIST" >/dev/null 2>&1 || true
      say "timer: launchd loaded (legacy)"
    fi
  else
    if command -v crontab >/dev/null 2>&1; then
      TMP_CRON="$(mktemp)"
      crontab -l 2>/dev/null | grep -v '# site-sync' >"$TMP_CRON" || true
      echo "*/15 * * * * /bin/bash $BIN pull --quiet >> $STATE_DIR/cron.log 2>&1 # site-sync" >>"$TMP_CRON"
      crontab "$TMP_CRON"
      rm -f "$TMP_CRON"
      say "timer: cron every 15 min"
    fi
  fi
else
  if [ "$(uname -s)" = "Darwin" ]; then
    launchctl bootout "gui/$(id -u)/$LABEL" >/dev/null 2>&1 || true
    rm -f "$PLIST"
  elif command -v crontab >/dev/null 2>&1; then
    TMP_CRON="$(mktemp)"
    crontab -l 2>/dev/null | grep -v '# site-sync' >"$TMP_CRON" || true
    crontab "$TMP_CRON"
    rm -f "$TMP_CRON"
  fi
  say "timer: disabled (use ./install.sh --timer sites to enable)"
fi

# --- First run ----------------------------------------------------------
say ""
"$BIN" status || true
