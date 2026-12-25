# Next session checkpoint

Saved 2026-12-25. Repository is `nuriygold/piper-archer`, branch `practice/kfty-controller-g1000`; draft PR #8 is open. Issues #1–#7 exist and remain open with progress comments. The worktree was clean at checkpoint.

## State at shutdown

FlightGear 2024.1.8 on the Apple M4 Mac mini. Archer CX was loaded at KFTY Runway 26, paused, with its ground engine setup complete. The controller bridge process was running, but its latest status reported the controller disconnected. CUA Driver was stopped. This process state will not persist after shutdown.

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
