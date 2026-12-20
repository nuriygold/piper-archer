#!/bin/bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
aircraft_dir="$(dirname -- "$script_dir")"
practice_dir="${FG_PRACTICE_DIR:-$(cd -- "$aircraft_dir/../.." && pwd)}"
app="${FG_APP:-$HOME/Applications/FlightGear.app}"
if [[ ! -x "$app/Contents/MacOS/FlightGear" && -z "${FG_APP:-}" ]]; then
  app=/Applications/FlightGear.app
fi
fgroot="${FG_ROOT:-$HOME/Library/Application Support/FlightGear/fgdata_2024_1}"
practice_aircraft="${FG_PRACTICE_AIRCRAFT:-c172p-fg1000-kap}"

mode="${1:-runway-26}"
case "$mode" in
  runway-26|final-26) runway=26 ;;
  runway-08|final-08) runway=08 ;;
  *) echo 'Use runway-26, final-26, runway-08 or final-08.' >&2; exit 2 ;;
esac
if [[ ! -x "$app/Contents/MacOS/FlightGear" ]]; then
  echo 'Install the official FlightGear app first, or set FG_APP to its .app path.' >&2
  exit 1
fi
if [[ ! -f "$fgroot/defaults.xml" ]]; then
  echo 'FlightGear base data is not ready. Complete setup, or set FG_ROOT to its data folder.' >&2
  exit 1
fi

args=(
  --disable-launcher
  "--fg-root=$fgroot"
  --no-default-config
  --ignore-autosave
  "--fg-aircraft=$(dirname -- "$aircraft_dir")"
  "--aircraft=$practice_aircraft"
  "--fg-scenery=$practice_dir/Scenery:$fgroot/Scenery"
  "--terrasync-dir=$practice_dir/Scenery"
  --disable-terrasync
  --prop:/sim/input/no-joystick-input=true
  --prop:/sim/terrasync/http-server=https://terrasync.eti.pg.gda.pl/ts
  --airport=KFTY
  "--runway=$runway"
  --timeofday=noon
  --disable-real-weather-fetch
  '--metar=KFTY 201700Z 00000KT CAVOK 20/10 Q1013'
  --wind=0@0
  --turbulence=0
  --visibility=20000
  --enable-freeze
  --prop:/sim/current-view/view-number=0
  "--prop:/sim/kfty-practice/start=$mode"
  "--prop:/sim/kfty-practice/resources=$script_dir"
  "--prop:/nasal/kfty_practice/file=$script_dir/start.nas"
  --prop:/nasal/kfty_practice/enabled=true
  "--prop:/nasal/kfty_avionics/file=$script_dir/avionics.nas"
  --prop:/nasal/kfty_avionics/enabled=true
  "--prop:/nasal/kfty_controller/file=$script_dir/controller.nas"
  --prop:/nasal/kfty_controller/enabled=true
  --disable-clouds
  --log-level=warn
  --geometry=1280x800
  --httpd=127.0.0.1:8099
)
if [[ "$mode" == final-* ]]; then
  args+=(--in-air --offset-distance=1.5 --glideslope=3 --vc=70)
else
  args+=(--on-ground --vc=0)
fi
if [[ "${2:-}" == --print-args ]]; then
  printf '%s\n' "${args[@]}"
  exit 0
fi
if [[ "$practice_aircraft" == piper-archer-* && "${FG_ALLOW_EXPERIMENTAL_ARCHER:-}" != 1 ]]; then
  echo 'Archer airborne dynamics are unresolved (#6). Use the default C172 FG1000 for practice.' >&2
  echo 'Development only: explicitly set FG_ALLOW_EXPERIMENTAL_ARCHER=1 to inspect the Archer.' >&2
  exit 1
fi
if pgrep -f "^$app/Contents/MacOS/FlightGear([[:space:]]|$)" >/dev/null; then
  echo 'Quit the current FlightGear session before launching a different practice start.' >&2
  exit 1
fi
mkdir -p "$practice_dir/UserData" "$practice_dir/Scenery"
if [[ ! -f "$practice_dir/UserData/KFTY-Controller.xml" ]]; then
  cp "$script_dir/controller-map.xml" "$practice_dir/UserData/KFTY-Controller.xml"
fi
bash "$script_dir/start-controller.sh"
# The official Mac bundle sets FG_LAUNCHER; its presence forces the launcher,
# even when --disable-launcher is passed. Practice scripts supply all options.
unset FG_LAUNCHER
export FG_HOME="$practice_dir/UserData"
exec "$app/Contents/MacOS/FlightGear" "${args[@]}" "--config=$practice_dir/UserData/KFTY-Controller.xml"
