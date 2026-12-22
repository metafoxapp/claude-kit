#!/usr/bin/env bash
# Posts one message to the chat channel of this project.
# Usage: send.sh [--channel <channel>] "<message>"      or      echo "<message>" | send.sh
# Channel, first match wins: --channel (this session), YN_CHAT_CHANNEL, .yn/chat/config.yaml.
# Exit: 0 sent, 2 no channel or bad input, 3 no webhook, 4 the chat refused the message.
# YN_CHAT_DRY_RUN=1 prints what would be sent and does not call the chat.
set -uo pipefail
. "$(dirname "$0")/common.sh"

arg_channel=""
if [ "${1:-}" = "--channel" ]; then
  [ -n "${2:-}" ] || yn_chat_die "--channel needs a value" 2
  arg_channel="$2"; shift 2
fi
if [ "$#" -gt 0 ]; then msg="$*"; else msg=$(cat); fi
[ -n "$(printf '%s' "$msg" | tr -d '[:space:]')" ] || yn_chat_die "empty message" 2

channel=$(yn_chat_channel "$arg_channel") || exit $?

if [ "${YN_CHAT_DRY_RUN:-0}" = "1" ]; then
  echo "dry run: channel $channel"
  printf '%s\n' "$msg"
  exit 0
fi

webhook=$(yn_chat_webhook) || exit $?
command -v curl >/dev/null || yn_chat_die "curl not found" 4

resp=$(curl -sS -m "${YN_CHAT_TIMEOUT:-20}" "$webhook/im.message.add" \
  --data-urlencode "DIALOG_ID=$channel" --data-urlencode "MESSAGE=$msg" 2>&1) \
  || yn_chat_die "request failed (network or timeout)" 4

# The webhook URL is a secret: print only the id or the error, never the request.
id=$(printf '%s' "$resp" | sed -n 's/.*"result":[[:space:]]*\([0-9][0-9]*\).*/\1/p' | head -1)
if [ -n "$id" ]; then echo "sent to $channel (message $id)"; exit 0; fi
err=$(printf '%s' "$resp" | sed -n 's/.*"error":[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
yn_chat_die "chat refused the message: ${err:-unexpected response}" 4
