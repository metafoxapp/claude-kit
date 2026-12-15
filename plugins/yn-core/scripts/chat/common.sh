#!/usr/bin/env bash
# Shared helpers for yn-core chat scripts. Source this file; do not execute it.
# Compatible with bash 3.2 (macOS default).
#
# Two settings, both chosen by each user, neither committed:
#   channel  not a secret. Required for every project. Set per session (--channel,
#            YN_CHAT_CHANNEL) or per user in .yn/chat/config.yaml, which stays local.
#   webhook  a secret, one per person: read from the environment or from a private
#            env file outside the project

yn_chat_root() {
  local common
  if common=$(git rev-parse --git-common-dir 2>/dev/null); then
    (cd "$common/.." 2>/dev/null && pwd -P) || pwd -P
  else
    pwd -P
  fi
}

: "${YN_CHAT_DIR:=$(yn_chat_root)/.yn/chat}"
YN_CHAT_CONFIG="$YN_CHAT_DIR/config.yaml"
: "${YN_CHAT_ENV_FILE:=$HOME/private-env.env}"

yn_chat_die() { echo "yn-chat: $*" >&2; exit "${2:-1}"; }

# yn_chat_channel: prints the project channel, or exits 2 when the project has none.
yn_chat_channel() {
  local c="${1:-${YN_CHAT_CHANNEL:-}}"
  if [ -z "$c" ] && [ -f "$YN_CHAT_CONFIG" ]; then
    c=$(sed -n 's/^channel:[[:space:]]*//p' "$YN_CHAT_CONFIG" | head -1 | tr -d "\"'[:space:]")
  fi
  [ -n "$c" ] || yn_chat_die "no chat channel for this project: each user sets one per project (run /yn-core:chat-init <channel>) or per session (--channel <channel>)" 2
  echo "$c" | grep -Eq '^(chat)?[0-9]+$' || yn_chat_die "channel '$c' is not a dialog id (expected chat<number> or a user id)" 2
  echo "$c"
}

# yn_chat_webhook: prints the webhook base URL without a trailing slash. Never echo it to the user.
yn_chat_webhook() {
  local w="${YN_CHAT_WEBHOOK:-${BITRIX_WEBHOOK:-}}"
  if [ -z "$w" ] && [ -f "$YN_CHAT_ENV_FILE" ]; then
    w=$(sed -n -E 's/^(export[[:space:]]+)?(YN_CHAT_WEBHOOK|BITRIX_WEBHOOK)=//p' "$YN_CHAT_ENV_FILE" | head -1 | tr -d "\"'[:space:]")
  fi
  [ -n "$w" ] || yn_chat_die "no webhook: set YN_CHAT_WEBHOOK or BITRIX_WEBHOOK in the environment or in $YN_CHAT_ENV_FILE" 3
  echo "${w%/}"
}
