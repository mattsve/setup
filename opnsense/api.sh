#!/bin/sh
# Read-only OPNsense API helper. Needs `op` signed in.
#   ./api.sh <path>                 GET  /api/<path>
#   ./api.sh <path> '<json body>'   POST (search endpoints only)
# The key's user has read-only privileges; see AGENTS.md "OPNsense".
set -eu
url="https://opnsense.agb.ingenstans.se/api/$1"
if [ $# -ge 2 ]; then
  set -- -H 'Content-Type: application/json' --data-raw "$2"
else
  set --
fi
# A single `op` call, since 1Password may ask for approval on each one.
# Credentials go in through stdin so they don't show up in `ps`.
echo 'user = "{{ op://agb/OPNSense Agent/key }}:{{ op://agb/OPNSense Agent/secret }}"' |
  op inject |
  curl -sS --fail-with-body -m 280 -K - "$@" "$url"
