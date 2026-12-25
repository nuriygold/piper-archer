# Local verification — 2026-12-19

Host: Apple Silicon Mac mini, macOS 26.4.1. Official FlightGear 2024.1.8, isolated practice user data. GitHub account `nuriygold` authenticated; aircraft fork is `nuriygold/piper-archer`.

- Official app and base data launch. Archer CX cockpit and running idle engine verified on Runway 26 after compatibility fixes.
- Installed KFTY database includes 08/26, 09/27 and 14/32. Terrain, airport objects and shared scenery models installed; initial targeted cache SHA1 checks passed. This verifies installed scenery, not current real-world airport conformity.
- C172P FG1000 is the working interim. Runway 26/08 and short-final 26/08 loaded at runtime with finite flight properties, correct alignment, running engine, calm wind and loaded scenery. Short finals observed about 66–69 KIAS after engine settling.
- Current-start reset verified through FlightGear's reset command. Short-final reset restores approach position, heading, speed, flaps, neutral trim and running engine. Calm weather is explicitly reapplied after a reset.
- Nonbliep Pro Controller paired using the Mac's built-in Bluetooth. Built-in FlightGear joystick configuration tried first; analog axes unavailable there. macOS GameController API reads the axes, used through the local bridge.
- User moved both sticks; analog ranges and return to center were observed. Deadzone removes neutral drift. In-simulator pitch/rudder/steering response observed; raw full-range roll input verified.
- User physically pressed D-pad, B, Plus, Y and X. Simulator flaps step/retract, held brake/release, trim up/down and pause/resume observed.
- User held R, released, then held L. Throttle increased, held its released value, then decreased to zero.
- Shift+B parking-brake toggle verified through keyboard input and live property changes (1 → 0 → 1). Controller reconnected after idle; full airborne reconnect behavior remains pending.
- Pitch/power/trim panel readouts and actual power/trim buttons checked. Local repeat command and native panel use the same simulator reset command.
- Shell syntax, XML parsing, Swift typecheck and whitespace checks passed. Code review findings about reconnect pause and clearing steering were corrected.

Remaining checks: human-flown taxi, takeoff, pattern and landing; controller feel/signs under real-time flight; airborne controller disconnect/reconnect behavior. Do not claim these were flown by the agent. Controller reset is unassigned; use Repeat current start or the local repeat command.

Archer airborne flight dynamics remain blocked (#6), including after correcting the wingspan unit. The Archer FG1000 module is a prototype with unverified engine limits; it is not a completed G1000 Archer cockpit. A C172 upstream particle-effects Nasal error was observed during initialization/reset; engine and flight-state checks still passed. Issues remain open and the PR is a draft.

Follow-up: a Mac LaunchServices relaunch forced the launcher through `FG_LAUNCHER`; manual aircraft selection then conflicted with the supplied C172 aircraft argument/path. A direct launch with that variable absent loaded Archer CX at KFTY Runway 26, paused with running engine, controller active and prototype FG1000 initialized. FlightGear remained foreground during observation. The practice script now unsets that variable explicitly. Archer airborne limits remain unchanged.
