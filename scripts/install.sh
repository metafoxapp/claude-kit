#!/usr/bin/env bash
# Registers the yn-tools marketplace and installs plugins from it.
# Usage: bash scripts/install.sh [--project] [--dry-run] <plugin>...
#   <plugin>   core, a role (dev, qc, ...) or a product (phpfox, ...); core is always added.
#   --project  install for the repository in the current directory (writes .claude/settings.json)
#              instead of for your user account.
#   --dry-run  print the commands and run nothing.
# Requires the `claude` CLI and read access to the marketplace repository.
set -euo pipefail

MARKETPLACE="yn-tools"
SOURCE="${YN_KIT_SOURCE:-metafoxapp/claude-kit}"
scope="user"; dry=0; plugins="core"

usage() { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --project) scope="project" ;;
    --dry-run) dry=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    *)
      echo "$1" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' || { echo "invalid plugin name: $1" >&2; exit 2; }
      case " $plugins " in *" $1 "*) ;; *) plugins="$plugins $1" ;; esac ;;
  esac
  shift
done

run() {
  echo "+ $*"
  [ "$dry" -eq 1 ] || "$@"
}

if [ "$dry" -eq 0 ]; then
  command -v claude >/dev/null 2>&1 || { echo "claude CLI not found: install Claude Code first" >&2; exit 1; }
fi

# Adding a marketplace that is already registered is not an error worth stopping for.
run claude plugin marketplace add "$SOURCE" --scope "$scope" || echo "marketplace not added (already registered?), continuing"
for p in $plugins; do
  run claude plugin install "$p@$MARKETPLACE" --scope "$scope"
done
echo "done: $plugins ($scope scope). Start a new Claude Code session, then type /core: to see the commands."
