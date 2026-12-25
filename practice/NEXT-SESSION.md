# Next session checkpoint

Saved 2026-12-25. Repository is `nuriygold/piper-archer`, branch `practice/kfty-controller-g1000`; draft PR #8 is open. Issues #1–#7 track the beginner setup and Archer work. Issues #9–#13 track the hardware phase. All 12 are open.

## Start here after device optimization

1. Review the device changes, remeasure disk space and inventory the current display and USB connections for [#10](https://github.com/nuriygold/piper-archer/issues/10). Record budget and desk constraints before selecting hardware. Keep FlightGear closed until the user is ready to run it.
2. For a performance baseline, use the C172 FG1000 runway-26 preset below. Record resolution, graphics settings and frame times at KFTY. Confirm the controller bridge starts and FlightGear keeps focus when clicked. Terminal previously regained focus during a session. The launcher fix addresses conflicting aircraft selections. Window focus still needs a hands-on check.
3. Follow [the cockpit roadmap](https://github.com/nuriygold/piper-archer/issues/9). Use #10 measurements for #11 (roll via ailerons, pitch, rudder pedals, toe brakes, power and trim) and #12 (outside view and instrument monitors). Run #13 with the combined station. Hardware selection and purchases are pending.
4. For Archer development, start with #6. Capture the first divergent flight property before changing model parameters. See the remaining work below.

## State at shutdown

FlightGear 2024.1.8 on the Apple M4 Mac mini. FlightGear and the controller bridge are stopped. The last session was a paused Archer CX cockpit inspection at KFTY Runway 26 with parking brake set and controller disconnected. Resume from a saved preset. The four C172 starts and both short-final resets passed runtime checks. A full pattern still needs a human pilot.

## Resume

Use the repository path `/Users/claw/Projects/flightgear-practice/Aircraft/piper-archer` and review this file plus `practice/README.md` and `practice/VERIFICATION.md`.

For verified practice in the interim C172 FG1000, double-click `/Users/claw/Projects/flightgear-practice/g1000-runway-26.command` (or use the corresponding `g1000-final-26.command`, `g1000-runway-08.command`, `g1000-final-08.command`). The practice script now unsets the macOS bundle's `FG_LAUNCHER` setting, so use the script/preset instead of manually selecting an aircraft in that launcher. The controller bridge starts with the practice script; wake the paired Pro Controller with Home if needed.

For Archer development/cockpit inspection, use the explicit experimental override documented in `practice/README.md`. Do not use it for takeoff/pattern/landing until issue #6 is resolved. The Archer G1000 remains prototype work under #7.

## Remaining work

1. Diagnose and fix Archer airborne JSBSim stability (#6).
2. Complete and calibrate Archer FG1000 presentation and engine data (#7).
3. Check controller response, disconnect/reconnect, taxi, takeoff, pattern and landing hands-on (#2, #4).
4. Revisit the C172 upstream particle-effects Nasal error and suppress the recurring unrelated KVPS AI taxi-route warnings if they affect the session.
5. Review/update issues and draft PR #8 after evidence changes; do not close blocked issues as complete.

Device/storage optimization is a separate follow-up. Last measured free disk was about 14 GB. The practice UserData had grown to 4.5 GB, mostly a 4.3 GB log; inspect before removing generated logs or download artifacts.
