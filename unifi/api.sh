#!/bin/sh
# Read-only UniFi Network API helper. Needs `op` signed in, and `jq`.
#   ./api.sh <path>...   GET /proxy/network/<path>, one login for all paths
# Only sends GET apart from the login. The user is View Only; see AGENTS.md "UniFi".
set -eu
[ $# -ge 1 ] || { echo "usage: $0 <path>..." >&2; exit 2; }
base="https://cloudkey.management.agb.ingenstans.se"
# A single `op` call, since 1Password may ask for approval on each one.
item=$(op item get "Unifi Agent" --vault agb --format json)
jar=$(mktemp)
trap 'rm -f "$jar"' EXIT
# Credentials go in through stdin so they don't show up in `ps`.
printf '%s' "$item" |
  jq '.fields | map({(.id): .value}) | add | {username, password}' |
  curl -sS --fail-with-body -m 30 -c "$jar" -o /dev/null \
    -H 'Content-Type: application/json' --data-binary @- "$base/api/auth/login"
for path in "$@"; do
  curl -sS --fail-with-body -m 60 -b "$jar" "$base/proxy/network/$path"
  echo
done
