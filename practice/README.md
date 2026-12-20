# KFTY practice on macOS

The working interim aircraft is the C172P with FlightGear's maintained FG1000. The Archer CX cockpit and engine load after compatibility fixes, but its airborne dynamics remain unstable (issue #6). Do not use the Archer for pattern or landing practice yet. Archer FG1000 integration is a prototype; its engine display limits are not calibrated or verified.

The official FlightGear 2024.1.8 app is installed separately from this aircraft fork. Local scenery includes the full KFTY airport, taxiways, and all installed runways, including both directions of 08/26. Downloaded scenery and simulator binaries are not committed.

## Launch and repeat

Quit the current simulator before selecting a different start. From this aircraft checkout:

```sh
bash practice/launch.sh runway-26
bash practice/launch.sh final-26
bash practice/launch.sh runway-08
bash practice/launch.sh final-08
```

The local workspace also contains double-clickable `g1000-*.command` files for those four starts. Starts use noon, calm wind, clear visibility and a paused cockpit. Runway starts have the engine idling and parking brake set. Press **Shift+B** on the Mac keyboard to release the parking brake before takeoff (verified); press it again to reapply. Plus resumes the simulation.

Final starts request a 1.5 NM, 3-degree approach at 70 knots with the engine running and landing flaps set. A brief engine initialization advances the aircraft before pausing, so the observed position and speed differ slightly from those requested values. This is simulator practice, not a calibrated aircraft training device.

To repeat the same selected start, click **Repeat current start** in the pitch/power/trim panel, double-click local `repeat.command`, or run:

```sh
bash practice/repeat.sh
```

Reset restores the launch position and reapplies engine, power, flaps, trim and brakes. Controller reset is not assigned. The verified local reset command is the fallback. To repeat a landing, launch a `final-*` start once, then use Repeat after every attempt.

## Nonbliep Pro Controller

| Physical control | Action |
| --- | --- |
| Left stick | Roll and pitch; pull back for nose up |
| Right stick left/right | Rudder and ground steering |
| L / R bumpers (above ZL/ZR) | Reduce / increase throttle; release retains setting |
| D-pad top / bottom | Retract / extend flaps one step per press |
| B (bottom face button) | Wheel brakes while held |
| Plus (+) | Pause / resume |
| Y / X | Nose-up / nose-down elevator trim; release retains trim |

The D-pad is the cross-shaped control below the left stick. The practice panel displays live pitch attitude, throttle percentage, engine RPM and elevator trim. FG1000 provides the attitude/airspeed/altitude display and map.

FlightGear's built-in Joystick Configuration was tried first: this controller exposed buttons but no usable analog axes on this Mac. A small local Swift bridge uses Apple's GameController framework and sends semantic inputs only to FlightGear's loopback address `127.0.0.1:8099`. The launcher disables the conflicting legacy joystick subsystem for this isolated practice session. No adapter or extra controller hardware is required.

The bridge is compiled locally with `swiftc` on first launch. Bindings are stored at `UserData/KFTY-Controller.xml` in the practice workspace; existing copies are preserved. This profile is specific to the physically checked Nonbliep controller. Recheck button identity before using another controller. A 12% stick deadzone removes measured center drift. Disconnect or stale input pauses the sim, centers flight/steering inputs and releases wheel brakes; throttle and trim retain their settings. Wake the controller and press Plus after reconnection.

## Isolation and development

Use the practice scripts for these presets: manually changing aircraft in a launcher opened with practice arguments can leave conflicting aircraft options. The scripts explicitly unset the Mac bundle’s `FG_LAUNCHER` variable, whose presence otherwise forces the selection screen even with the launcher disabled.

Practice data uses a separate `FG_HOME` under the workspace and ignores existing autosave/settings. Set `FG_APP`, `FG_ROOT`, or `FG_PRACTICE_DIR` for different locations. Downloaded scenery is cached under `Scenery`; TerraSync is disabled during these starts after the KFTY cache was installed. Additional areas require scenery downloads.

To inspect the experimental Archer deliberately:

```sh
FG_PRACTICE_AIRCRAFT=piper-archer-cx FG_ALLOW_EXPERIMENTAL_ARCHER=1 bash practice/launch.sh runway-26
```

This override does not make its flight dynamics ready. See issues #1–#7 and [VERIFICATION.md](VERIFICATION.md) for actual checks. Hardware input identity, simulated control response, and a full human-flown pattern are separate checks; do not describe an unflown pattern as verified.
