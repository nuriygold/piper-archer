#!/bin/bash
set -euo pipefail
response="$(curl --fail --silent --show-error --max-time 10 \
  -X POST 'http://127.0.0.1:8099/run.cgi?value=reset')"
if [[ "$response" != 'ok.' ]]; then
  echo "FlightGear did not accept reset: $response" >&2
  exit 1
fi
echo 'Reset requested for the current practice start.'
