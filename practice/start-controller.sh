#!/bin/bash
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
practice_dir="${FG_PRACTICE_DIR:-$(cd -- "$script_dir/../../.." && pwd)}"
binary="$practice_dir/controller-bridge"
if [[ ! -x "$binary" || "$script_dir/ControllerBridge.swift" -nt "$binary" ]]; then
  swiftc "$script_dir/ControllerBridge.swift" -o "$binary"
fi
if [[ -f "$practice_dir/controller-bridge.pid" ]]; then
  controller_pid="$(cat "$practice_dir/controller-bridge.pid")"
  if [[ "$controller_pid" =~ ^[0-9]+$ ]] && kill -0 "$controller_pid" 2>/dev/null; then
    controller_process="$(ps -p "$controller_pid" -o comm=)"
    if [[ "$controller_process" == "$binary" ]]; then exit 0; fi
  fi
fi
nohup "$binary" >>"$practice_dir/controller-bridge.log" 2>&1 &
echo "$!" >"$practice_dir/controller-bridge.pid"
