# VCOM 3.8.0 completed in-game verification

## CBA preInit registration — December 2, 2026

Following continued rejection reports, moved explicit registrations from scheduled AI startup into settings preInit and removed the registration-time `cba_settings_ready` gate. The runtime still waits for CBA readiness. Added a startup check and log of the three reported checkbox definitions, including server/client identity; initialization completes only when all three definitions are checkboxes.

Build only: **168 SQF files compiled; eight signed PBOs produced**. This addresses the registration timing dependency. It does not establish that timing caused the user's reported rejection. No validation or native test suites were run for this change; live-server confirmation remains pending.

## Explicit CBA registrations — December 2, 2026

Replaced the registration loops, queue and runtime sorting with **117 explicit CBA calls** in `addons/core/functions/fn_CBASettings.sqf`. The three reported settings (`VCM_Debug`, `VCM_DEBUGCIVLOG`, `VCM_DEBUGRECORD`) are explicit checkboxes. Preserved setting names, types, defaults, ranges, display grouping, synchronization flags, custom side lists and UI callbacks. The completion flag now follows the registrations.

Build only: **168 SQF files compiled; eight signed PBOs produced**. No validation or native test suites were run, as requested. This rewrite has not been verified to resolve the reported live-server rejection.

## Source module layout — December 2, 2026

Moved sources into `addons/core`, `squad`, `vehicles`, `safety`, `support`, `medical`, `equipment` and `main`, matching the built PBOs. Updated module registrations, mission entry points, build paths and test preparation paths. The release build compiled **168 SQF files** and produced **eight signed PBOs**. No validation or runtime test suites were run for this reorganization, as requested; the historical results below predate it.

## CBA debugger menu verification — December 2, 2026

Removed VCOM's startup assignment of server priority 2 for the two debugger switches. CBA now retains the operator's overwrite choice. The reported immediate reset on the user's dedicated server has not been reproduced; this change corrects the startup override without establishing it as the cause of that reset.

- Static validation: **303 SQF files, zero errors, 444 advisory warnings**. All eight signed PBOs rebuilt.
- Packaged graphical suite: **44 checks, zero failures**. The added regression opens CBA's Server tab, verifies both value checkboxes are editable, stages on/off/on edits and activates the visible native OK button. Both CBA values and runtime values match after each save. This exercises the menu save path; checkbox edits are staged programmatically, so it does not test physical mouse input. Existing player-order, gameplay/Zeus overlay and recorder checks also pass. Log: `build/debug/run-20261202-170308/arma3_x64_2026-12-02_17-03-09.rpt`.
- Focused packaged dedicated-server test with one HC: **8 checks, zero failures**. CBA's remote save event applies on/off/on at normal global priority, survives per-setting refresh and reaches the client; the server confirms the final values. Log: `build/multiplayer/run-20261202-170309/server/arma3server_x64_2026-12-02_17-03-09.rpt`.

The graphical menu and dedicated-server transport were tested separately. A human player's logged-in-admin menu on the user's dedicated server remains unverified. Unrelated runtime and load suites were not repeated for this settings-only change.

## Previously completed user checks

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

## Test suite cleanup — December 2, 2026

Reviewed every test scenario and runner. Consolidated AI speech checks in maintenance, keeping both original voice states, repeated updates, ownership cleanup and native feature preservation. Removed the duplicate casualty travel check (the full evacuation scenario still verifies delivery and unconscious state), an always-passing CQB assertion and the unasserted 20-search cover timing loop. The combat controller now runs alongside the feature scenarios, retaining its final liveness check without a separate 20-second sleep. No movement deadlines, multiplayer handoff checks, recorder observation windows or performance warm-up periods were shortened.

`-Suite cover` and `-Suite fire-movement` now allow focused execution. The README explains suite inclusion and removes redundant maintenance/reactions runs from its release command list.

- Static validation: **303 SQF files, zero errors, 444 advisory warnings**; all PowerShell test runners parse. Focused cover mission generation and entry point verified.
- Packaged default runtime: **244 checks, 1 failure**. Both-team movement completion timed out on the second advance; every other check, including consolidated speech and the final combat-controller check, passed. Log: `build/runtime/profiles-20261202-163822/arma3server_x64_2026-12-02_16-38-22.rpt`.
- Focused packaged fire-movement rerun: **77 checks, zero failures**, including both advances, in approximately 25 seconds including server startup. No movement code or deadline changed between those runs. Log: `build/runtime/profiles-20261202-164123/arma3server_x64_2026-12-02_16-41-23.rpt`.
- Shortened packaged advanced suite: **120 checks, zero failures**, including full native evacuation delivery. Log: `build/runtime/profiles-20261202-164202/arma3server_x64_2026-12-02_16-42-02.rpt`.

The removed 20-second wait is a fixed saving; native navigation varies, so these runs do not establish an overall percentage speedup. The combined-run movement timeout remains a test reliability concern. Multiplayer, graphical, load, doctrine and full CQB suites were not rerun for this cleanup; the CQB edit only removes an unconditional pass.

## Order responsiveness and legacy cleanup — December 2, 2026

This revision supersedes the November binding-only speech implementation below. Speech control now also covers AI teammates in player-led groups, while preserving player control. See [MIGRATION.md](MIGRATION.md) for all changes and removed public functions.

Validated with installed Arma 3 2.22.154220 x64 (profiling executable), CBA 3.20.0.261124 and ACE 3.21.4.117:

- HEMTT: **303 SQF files compiled, zero errors, 444 advisory warnings**. All eight signed PBOs built successfully.
- Focused mission-script maintenance suite: **13 checks, zero failures**. Covers independent voice restoration, dismount policy restoration, preservation of newer mission policy, legacy skill-array indexes, actual ammunition pickup from a corpse and physical movement after a silent order. Log: `build/runtime/profiles-20261202-161811/arma3server_x64_2026-12-02_16-18-11.rpt`.
- Full packaged regression: **240 checks, zero failures**, including maintenance, both coordinated advances, retreat, firing safety, vehicles and civilian/surrender reactions. Log: `build/runtime/profiles-20261202-161913/arma3server_x64_2026-12-02_16-19-14.rpt`.
- Visible graphical client: **25 checks, zero failures**. Player-squad command movement crossed the 0.5-meter threshold after **0.601 seconds**. Both native command-sentence and AI radio-protocol suppression were checked, along with restoration and preservation of teammate combat features. This is one controlled scenario, not a universal latency guarantee; the runner uses `-noSound`, so this verifies engine flags and physical movement rather than an audio recording. Log: `build/debug/run-20261202-162203/arma3_x64_2026-12-02_16-22-04.rpt`.
- Packaged multiplayer: **198 checks, zero failures**, with two joining HCs. Voice survives transfers and restores on opt-out; vehicle dismount policy is restored by the new owner; active artillery fires a native projectile; controllers recover after HC disconnect. Log: `build/multiplayer/run-20261202-162330/server/arma3server_x64_2026-12-02_16-23-31.rpt`.
- Packaged 128-AI load and cleanup: **52 checks, zero failures**, over 61.677 seconds. Mean server FPS was 22.6427, tenth-percentile FPS 19.5599; all tracked AI features were restored after disabling VCOM. No matched baseline was run, so this does not establish a performance improvement or regression against the historical runs below. Log: `build/runtime/profiles-20261202-162922/arma3server_x64_2026-12-02_16-29-22.rpt`.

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

