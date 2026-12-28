#!/bin/sh
# Read-only OPNsense API helper. Run from opnsense/:
#   op run --env-file .env -- ./api.sh <path>                 GET  /api/<path>
#   op run --env-file .env -- ./api.sh <path> '<json body>'   POST (search endpoints only)
# The key's user has read-only privileges; see CLAUDE.md "OPNsense".
set -eu
url="https://opnsense.agb.ingenstans.se/api/$1"
if [ $# -ge 2 ]; then
  exec curl -sS --fail-with-body -m 280 -u "$OPN_KEY:$OPN_SECRET" \
    -H 'Content-Type: application/json' -d "$2" "$url"
fi
exec curl -sS --fail-with-body -m 280 -u "$OPN_KEY:$OPN_SECRET" "$url"
