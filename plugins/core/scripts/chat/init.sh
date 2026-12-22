#!/usr/bin/env bash
# Records the chat channel this user wants for this project in .yn/chat/config.yaml.
# The file is personal: it is added to .git/info/exclude and is not committed.
# Usage: init.sh <channel>     e.g. init.sh chat12345
set -uo pipefail
. "$(dirname "$0")/common.sh"

c="${1:-}"
[ -n "$c" ] || yn_chat_die "usage: init.sh <channel>" 2
echo "$c" | grep -Eq '^(chat)?[0-9]+$' || yn_chat_die "channel '$c' is not a dialog id (expected chat<number> or a user id)" 2
mkdir -p "$YN_CHAT_DIR"
{
  echo "# Chat channel this user chose for this project. Personal: do not commit."
  echo "channel: $c"
} > "$YN_CHAT_CONFIG"

# Keep it out of git without touching the tracked .gitignore.
if common=$(git rev-parse --git-common-dir 2>/dev/null); then
  mkdir -p "$common/info"
  grep -qxF '.yn/chat/' "$common/info/exclude" 2>/dev/null || echo '.yn/chat/' >> "$common/info/exclude"
fi
echo "channel $c written to $YN_CHAT_CONFIG (local, not committed)"
