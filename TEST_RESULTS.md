# VCOM 3.8.0 completed in-game verification

**Done: 10 of 24 checks. Waiting: 14 checks.**

Source: the user's `true` marks in the original in-game checklist, recorded on November 15, 2026. These are user-reported in-game results, separate from the automated native and graphical test counts in [MIGRATION.md](MIGRATION.md). Session date, terrain, mod set, server topology, RPT evidence and numerical benchmark results were not supplied.

Completed checks have been removed from the active [IN_GAME_CHECKLIST.md](IN_GAME_CHECKLIST.md). Their original IDs and `true` statuses are retained here. Remaining checks keep their original IDs and stay `false` until verified.

| ID | Check | Passing result | Done | Notes |
| --- | --- | --- | --- | --- |
| 01 | Addon settings | All 104 controls appear in 18 numbered groups, switches precede value controls, and saved changes survive a mission restart. | true | |
| 02 | Enable debugging | In group 18, enable **Enable AI debugger and telemetry** and **Debugger: show panel and 3D overlay**. Both settings take effect. | true | |
| 03 | Gameplay panel | Near an active AI squad, its group, owner, FPS, task, reason and unit labels appear and update every few seconds. | true | |
| 04 | Squad inspection | Pointing at different squads changes the inspected squad. | true | |
| 05 | Zeus camera | With the camera far from the player's body, the debugger follows nearby squads; selecting another squad changes inspection. | true | |
| 06 | Display switching | Opening and closing Zeus repeatedly preserves readable output without duplicate panels or labels. | true | |
| 17 | Firing safety | Infantry and a direct-fire vehicle gunner hold fire behind a solid blocked lane and resume after it opens. | true | |
| 21 | Vehicles and convoys | Multiple vehicles maintain spacing, halt for pedestrians, dismount appropriately, retain necessary crew and recover from obstacles. | true | |
| 23 | Cancellation and player control | New waypoints or direct control cancel temporary VCOM orders without freezing units or deleting the authored route. | true | |
| 24 | Multiplayer and endurance | Join-in-progress works, HC transfers work when applicable, and a 30-minute battle completes. Compare performance with debugging off and inspect RPT logs for script errors. | true | |

Completion applies to the described checks in the user's tested setup. Additional terrains, equipment, mission integrations and network configurations are not automatically certified. In particular, debugger/HUD coexistence, missing-data messages, disable cleanup, Zeus objective modules and room/door search visuals remain pending where their checklist rows are still `false`.

## Full checklist recorder verification

On November 24, 2026, the graphical client suite passed **20 checks with zero failures**, including local recording with telemetry disabled, owner evidence publication and recording cleanup. The runner also checked that the player RPT contained session, settings, samples, groups, units, owner evidence, scenario markers and an end record. Log: `build/debug/run-20261124-151737/arma3_x64_2026-11-24_15-17-38.rpt`.

The final packaged advanced runtime suite passed **107 checks with zero failures**, including the expanded telemetry schema. Log: `build/runtime/profiles-20261124-152108/arma3server_x64_2026-11-24_15-21-08.rpt`. HEMTT compiled 308 validation files with zero errors and 443 warnings. Full checklist gameplay acceptance still follows the individual pending scenarios.

## Server-controlled debugger verification

On November 24, 2026, both `VCM_Debug` and `VCM_DEBUGOVERLAY` became server-controlled settings. The rebuilt addon passed **121 runtime checks with zero failures**, including on/off/on changes despite conflicting mission presets. Log: `build/runtime/profiles-20261124-172700/arma3server_x64_2026-11-24_17-27-00.rpt`.

Dedicated-server tests with two headless clients verified that disabled client preferences cannot override enabled server debugging, live server changes reach an existing client, and later joiners receive the current settings. A stale six-field telemetry assertion was updated for the existing seven-field checklist schema and passed on rerun. The rerun completed **133 checks with 3 failures**: room search did not become active before its timeout, and two dependent ownership-transfer checks failed. Those three checks passed in the preceding run against the same addon; this intermittent room-search issue remains unresolved. Rerun log: `build/multiplayer/run-20261124-173141/server/arma3server_x64_2026-11-24_17-31-41.rpt`.

HEMTT compiled 308 validation files with zero errors and 443 warnings. All 171 staged functions matched source, and the released PBOs matched their build outputs and manifest hashes. Graphical gameplay/Zeus acceptance was not rerun for this change. Update the server, headless clients and players together because the synchronized settings schema now includes overlay visibility.

## AI radio speech disabled

On November 24, 2026, VCOM unit binding began disabling native `RADIOPROTOCOL` while preserving the original value for cleanup and ownership transfers. Player-controlled and remotely controlled units are excluded from binding. No new scheduled loop, setting or dependency was added.

All eight focused native checks passed: initial muting, repeated binding, restoration of both enabled and mission-muted states, and preservation of movement, targeting, FSM and firing features. The full advanced suite completed **129 checks with 1 failure** in the separate evacuation-delivery scenario. Log: `build/runtime/profiles-20261124-182149/arma3server_x64_2026-11-24_18-21-49.rpt`.

The 128-AI, 60-second load baseline averaged **28.7578 server FPS**; the first muted run averaged **28.7477 FPS**. Its cleanup assertion exposed a fixture race: original feature states were being sampled while VCOM could already bind the spawning units. The fixture now captures all original states before enabling VCOM. The corrected muted run passed **52 checks with zero failures**, averaged **28.7868 FPS**, and restored every tracked feature including radio protocol. Its tenth-percentile FPS was **28.4192**, matching the baseline. These short runs show approximately unchanged performance, not a guaranteed FPS or AI reaction-time improvement. Logs: `build/runtime/profiles-20261124-181748/arma3server_x64_2026-11-24_18-17-49.rpt`, `build/runtime/profiles-20261124-181948/arma3server_x64_2026-11-24_18-19-48.rpt`, and `build/runtime/profiles-20261124-182315/arma3server_x64_2026-11-24_18-23-16.rpt`.

The multiplayer lifecycle suite passed **93 checks with zero failures**, including server-to-headless-client and return transfers with speech still disabled, restoration after disabling VCOM, both late joiners, civilian reactions and surrender cleanup. Log: `build/multiplayer/run-20261124-183146/server/arma3server_x64_2026-11-24_18-31-46.rpt`.

HEMTT again compiled 308 validation files with zero errors and 443 warnings. All 171 staged functions matched source and release manifest hashes verified. Live player audio and Zeus remote-control acceptance were not rerun.

## Civilian checklist evidence from the graphical client

On November 24, 2026, the packaged addon ran on VR in a single-player client with CBA and ACE. The graphical suite passed 17 assertions and the runner verified two complete civilian recording windows. These additional observations sit outside the original 24 manual checks.

| Observation | Player RPT evidence |
| --- | --- |
| Prone freeze and flight | At shot `7.393`, subject 0 was prone at zero speed at 5 seconds. Between 8 and 13 seconds its VCOM mode was `flee`, and distance gained from the shot increased from 9 to 29 m. |
| Recovery | At 14 seconds the same civilian returned to `idle`. Its distance to the original MOVE waypoint fell from 110 to 59 m over the next eight seconds. |
| Mission opt-out and disabled setting | The opted-out civilian stayed VCOM-idle throughout the enabled trial. At shot `29.598`, the unlocked civilian stayed VCOM-idle throughout the disabled trial. |

Local evidence file: `build/debug/run-20261124-150412/arma3_x64_2026-11-24_15-04-12.rpt`. The test used an initial freeze chance of 1 and a 12-second calm-down delay. A mixed group at the default chance and the user's usual mission/mod set remain manual checks.

