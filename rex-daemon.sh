#!/bin/sh

set -eu

label=com.aiden.rex-server
plist_path="/Library/LaunchDaemons/$label.plist"
rex='/Applications/Rex Beta.app/Contents/Helpers/Rex Server.app/Contents/MacOS/rex'
log_path="$HOME/Library/Logs/rex-server.log"
dry_run=false

usage() {
  cat <<'EOF'
Usage: ./rex-daemon.sh [--dry-run] [-- REX_SERVER_RUN_OPTIONS...]

Runs the Rex server as a launchd daemon with ProcessType Interactive, so the
shells it starts can use every CPU core when nobody is logged in to the desktop.

  --dry-run  Print the launchd property list without installing it.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) dry_run=true ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

staged_plist=$(mktemp)
trap 'rm -f "$staged_plist"' EXIT

plutil -create xml1 "$staged_plist"
plutil -insert Label -string "$label" "$staged_plist"
plutil -insert UserName -string "$(id -un)" "$staged_plist"
plutil -insert ProcessType -string Interactive "$staged_plist"
plutil -insert RunAtLoad -bool true "$staged_plist"
plutil -insert KeepAlive -bool true "$staged_plist"
plutil -insert WorkingDirectory -string "$HOME" "$staged_plist"
plutil -insert StandardOutPath -string "$log_path" "$staged_plist"
plutil -insert StandardErrorPath -string "$log_path" "$staged_plist"
plutil -insert EnvironmentVariables -dictionary "$staged_plist"
plutil -insert EnvironmentVariables.HOME -string "$HOME" "$staged_plist"
plutil -insert EnvironmentVariables.PATH -string "$PATH" "$staged_plist"
plutil -insert EnvironmentVariables.SHELL -string "$SHELL" "$staged_plist"
plutil -insert ProgramArguments -array "$staged_plist"
for argument in "$rex" server run "$@"; do
  plutil -insert ProgramArguments -string "$argument" -append "$staged_plist"
done
plutil -lint -s "$staged_plist"

if [ "$dry_run" = true ]; then
  cat "$staged_plist"
  exit 0
fi

if pgrep -qaf 'MacOS/rex server run'; then
  printf 'A Rex server is running. Stop it first with: rex server stop\n' >&2
  printf 'This ends every open Rex session.\n' >&2
  exit 1
fi

sudo install -o root -g wheel -m 644 "$staged_plist" "$plist_path"
sudo launchctl bootout "system/$label" 2>/dev/null || true
sudo launchctl bootstrap system "$plist_path"
printf 'Installed %s\n' "$plist_path"
