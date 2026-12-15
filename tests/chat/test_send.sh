#!/usr/bin/env bash
# chat init/send: a channel is required, each user sets it (session or local file), nothing is committed.
set -u
PLUGIN="$(cd "$(dirname "$0")/../../plugins/yn-core" && pwd)"
C="$PLUGIN/scripts/chat"
FAILS=0
pass() { echo "  ok   $*"; }
fail() { echo "  FAIL $*"; FAILS=$((FAILS + 1)); }
assert_eq() { if [ "$1" = "$2" ]; then pass "$3"; else fail "$3 (expected '$1', got '$2')"; fi; }

d=$(mktemp -d "${TMPDIR:-/tmp}/yn-chat.XXXXXX"); cd "$d" || exit 1
git init -q -b main
unset YN_CHAT_CHANNEL YN_CHAT_WEBHOOK BITRIX_WEBHOOK YN_CHAT_DIR
export YN_CHAT_ENV_FILE="$d/none.env"

echo "no channel"
out=$(YN_CHAT_DRY_RUN=1 bash "$C/send.sh" "hello" 2>&1); assert_eq "2" "$?" "send fails without a channel"
case "$out" in *"no chat channel for this project"*) pass "says a channel is required" ;; *) fail "message: $out" ;; esac

echo "init"
bash "$C/init.sh" "not a channel" >/dev/null 2>&1; assert_eq "2" "$?" "rejects a bad channel"
bash "$C/init.sh" chat12345 >/dev/null 2>&1; assert_eq "0" "$?" "writes the channel"
assert_eq "channel: chat12345" "$(grep '^channel:' .yn/chat/config.yaml)" "config holds the channel"
assert_eq "" "$(git status --porcelain)" "the config is not visible to git"
bash "$C/init.sh" chat12345 >/dev/null 2>&1
assert_eq "1" "$(grep -cxF '.yn/chat/' .git/info/exclude)" "exclude entry added once"

echo "send"
out=$(YN_CHAT_DRY_RUN=1 bash "$C/send.sh" "line one" 2>&1); assert_eq "0" "$?" "dry run succeeds"
case "$out" in *"channel chat12345"*"line one"*) pass "dry run shows channel and message" ;; *) fail "dry run: $out" ;; esac
out=$(printf 'from stdin' | YN_CHAT_DRY_RUN=1 bash "$C/send.sh" 2>&1)
case "$out" in *"from stdin"*) pass "reads the message from stdin" ;; *) fail "stdin: $out" ;; esac
YN_CHAT_DRY_RUN=1 bash "$C/send.sh" "   " >/dev/null 2>&1; assert_eq "2" "$?" "rejects an empty message"
out=$(YN_CHAT_CHANNEL=chat777 YN_CHAT_DRY_RUN=1 bash "$C/send.sh" x 2>&1)
case "$out" in *"channel chat777"*) pass "YN_CHAT_CHANNEL overrides the file" ;; *) fail "override: $out" ;; esac
out=$(YN_CHAT_CHANNEL=chat777 YN_CHAT_DRY_RUN=1 bash "$C/send.sh" --channel chat888 "per session" 2>&1)
case "$out" in *"channel chat888"*"per session"*) pass "--channel wins for the session" ;; *) fail "--channel: $out" ;; esac
YN_CHAT_DRY_RUN=1 bash "$C/send.sh" --channel "bad one" x >/dev/null 2>&1; assert_eq "2" "$?" "--channel rejects a bad id"

echo "webhook"
bash "$C/send.sh" "hello" >/dev/null 2>&1; assert_eq "3" "$?" "send fails without a webhook"
printf 'BITRIX_WEBHOOK=http://127.0.0.1:9/rest/1/secretvalue/\n' > "$d/p.env"
out=$(YN_CHAT_ENV_FILE="$d/p.env" YN_CHAT_TIMEOUT=3 bash "$C/send.sh" "hello" 2>&1); assert_eq "4" "$?" "unreachable chat is exit 4"
case "$out" in *secretvalue*) fail "webhook leaked into the output" ;; *) pass "webhook is not printed" ;; esac

cd /; rm -rf "$d"
[ "$FAILS" -eq 0 ]
