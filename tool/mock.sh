#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if [ ! -f mock/db.commute.local.json ]; then
  cp mock/db.seed.json mock/db.commute.local.json
fi
exec npx --yes json-server@1.0.0-beta.15 mock/db.commute.local.json --host 127.0.0.1 --port 3010
