#!/bin/sh
# Read-only OPNsense API helper. Needs `op` signed in.
#   ./api.sh <path>                 GET  /api/<path>
#   ./api.sh <path> '<json body>'   POST (search endpoints only)
# The key's user has read-only privileges; see AGENTS.md "OPNsense".
set -eu
url="https://opnsense.agb.ingenstans.se/api/$1"
key=$(op read "op://agb/OPNSense Agent/key")
secret=$(op read "op://agb/OPNSense Agent/secret")
if [ $# -ge 2 ]; then
  set -- -H 'Content-Type: application/json' --data-raw "$2"
else
  set --
fi
# Credentials go in through stdin so they don't show up in `ps`.
printf 'user = "%s:%s"\n' "$key" "$secret" |
  curl -sS --fail-with-body -m 280 -K - "$@" "$url"
