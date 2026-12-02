# VCOM Edited by Fijik

An edited VCOM AI edition for Arma 3 2.22 or newer. Original VCOM by Genesis; this edition is edited by Fijik. **CBA_A3 and ACE, including ACE Medical, are required on the server, headless clients and player clients.**

The 3.8.0 addon is split into eight signed PBOs:

| PBO | Responsibilities |
| --- | --- |
| `vcm_core.pbo` | Settings, synchronization, contacts and shared lifecycle utilities |
| `vcm_squad.pbo` | Squad FSM, cover, fire and movement, retreat and building entry |
| `vcm_vehicles.pbo` | Vehicle use, transports and infantry/vehicle cooperation |
| `vcm_safety.pbo` | Wall-aware firing and barracks grenade restrictions |
| `vcm_support.pbo` | Cross-owner reinforcement and artillery coordination |
| `vcm_medical.pbo` | AI casualty evacuation; ACE Medical owns treatment |
| `vcm_equipment.pbo` | Rearming, static weapons, mines and charges |
| `vcm_main.pbo` | Complete-mod dependency and automatic startup |

Keep all eight PBOs together. They share runtime functions; individual PBOs are not independently removable plugins. Use feature settings to disable behavior. Splitting the files improves organization and targeted updates, without adding scheduler loops or changing the AI algorithms.

Source folders match the PBO modules:

```text
addons/
  core/        functions/, settings/, VcomInit.sqf
  squad/       functions/, fsm/
  vehicles/    functions/
  safety/      functions/
  support/     functions/
  medical/     functions/
  equipment/   functions/
  main/        functions/fn_AddonStart.sqf, modules.hpp
```

Each module owns its `cfgFunctions.hpp`. Debugger settings are in [addons/core/functions/fn_CBASettings.sqf](addons/core/functions/fn_CBASettings.sqf). The root `cfgFunctions.hpp` includes the module registrations for mission-script installations; addon startup belongs to `main`. The build generates each module's `config.cpp` and `$PBOPREFIX$` from the project metadata.

CBA options are registered individually in `fn_CBASettings.sqf`, grouped in display order. There is no registration loop or generated queue. `fn_FeatureSettings.sqf` supplies runtime defaults, synchronization metadata and validation limits; keep those values aligned when changing an option.

Install CBA_A3, ACE and `@VCOM_Edited_by_Fijik` on the server, headless clients and player clients, loading CBA_A3 and ACE first. The addon declares hard dependencies; mission-script startup reports missing dependencies in the RPT and exits. Remove previous VCOM editions, including `@VCOM_AI`, and embedded mission-script copies before loading it. Copy the supplied public key to the server's `keys` directory when signature verification is enabled. Merge the included `REMOTE-EXEC.hpp` into missions with restrictive remote-execution policies.

Configure VCOM through CBA Addon Options. The non-CBA switch, vanilla treatment functions, hit reactions and unused medic scans are removed in 3.7.0. Existing tactical settings and mission-script installation remain supported. Optional `userconfig/VCOM_AI` startup defaults remain available for advanced settings; saved CBA values take priority. [tools/addon-project.json](tools/addon-project.json) assigns every function to one module, and the build checks that its source is in the matching folder. The build copies each function once and rewrites mission-relative module paths to their PBO paths.

Tactical movement uses silent orders and preserves progressing routes. Speech suppression also covers AI teammates in player-led groups; native command sentences are disabled on eligible player clients. Original voice settings return when VCOM is disabled or the group opts out. Player-led squads remain under player control. See [MIGRATION.md](MIGRATION.md) for removed legacy functions and compatibility notes.

Version 3.8.0 adds autonomous counter-flanking, recon observation/reporting, night discipline, defensive positions, doctrine selection and bounded danger memory. AI chooses its own behavior. Eight optional Zeus modules provide specific objectives, fallback/danger overrides and resets; five Eden-only presets support mission authors. Authorized curators see local point/danger markers. See [COMMANDS.md](COMMANDS.md) for automatic decisions, optional overrides, reset controls and limits.

Civilian flight/prone freezing and broken-squad surrender are enabled by default. Configure them under **19 Civilian Reactions** and **20 Surrender** in CBA Addon Options. Surrendered troops drop equipped firearms with attachments and loaded ammunition when weapon dropping is enabled. ACE Captives handles surrender and handcuffing when available. See [FEATURES.md](FEATURES.md) for thresholds, mission opt-outs and cleanup behavior.

To record civilian checklist evidence, enable **Record civilian checklist to client RPT** in your local **18 Debugger and Telemetry** options. Follow the [single-shot test and RPT reading guide](IN_GAME_CHECKLIST.md#record-the-civilian-check-on-a-player-client).

For the complete checklist, enable **Record full checklist to client RPT** locally and **Enable AI debugger and telemetry** on the server. The [full recording guide](IN_GAME_CHECKLIST.md#full-client-recording-for-all-checklist-scenarios) explains scenario labels, captured evidence and review limits.

User-reported in-game testing is **done for 10 of 24 checks**: CBA grouping, debugger activation/panel/inspection/Zeus camera/display transitions, firing safety, vehicles/convoys, cancellation/player control, and multiplayer/endurance. Completed checks retain `true` in [TEST_RESULTS.md](TEST_RESULTS.md); the 14 waiting checks remain `false` in [IN_GAME_CHECKLIST.md](IN_GAME_CHECKLIST.md).

Build and package with Node.js, PowerShell and the `hemtt` command on PATH:

```powershell
node tests/validate.mjs
node tools/build-release.mjs
./tests/run-runtime.ps1 -Addon
./tests/run-runtime.ps1 -Addon -Suite advanced
./tests/run-runtime.ps1 -Addon -Suite doctrine -TimeoutSeconds 480
./tests/run-runtime.ps1 -Addon -Suite cqb
./tests/run-runtime.ps1 -Addon -Suite cqb-floors
./tests/run-multiplayer.ps1 -Addon
./tools/package-upload.ps1
```

For routine edits, run `node tests/validate.mjs` and the relevant focused suite below. Rebuild before testing with `-Addon`; omit `-Addon` to test current mission-script sources. The commands above are the broader release checks, not a list to repeat after every edit.

| Changed behavior | Focused runtime suite |
| --- | --- |
| Speech, immediate orders, rearming, dismount policy, legacy skills | `-Suite maintenance` |
| Cover selection and native travel | `-Suite cover` |
| Coordinated advances and cancellation | `-Suite fire-movement` |
| Firing/grenade safety, tactics, mounted firing | `-Suite safety`, `-Suite tactics`, or `-Suite vehicle` |
| Civilians and surrender | `-Suite reactions` |
| Telemetry, recovery, smoke, convoy, coordination and evacuation | `-Suite advanced` |
| Doctrine, command points, recon, night equipment and autonomy | `-Suite doctrine` |
| Room search and cancellation / terrain floor traversal | `-Suite cqb` / `-Suite cqb-floors` |

The default runtime suite (`-Suite all`) already includes maintenance, cover, safety, fire-movement, tactics, vehicle and reactions. Do not rerun those focused suites after it passes unless something changes. The advanced suite includes coordination and evacuation; the CQB suite includes its cancellation/locked-door cases; doctrine includes autonomy. The full multiplayer runner already includes its advanced, reactions and doctrine scenarios, so its `-AdvancedOnly` and `-ReactionsOnly` switches are alternatives for focused work.

Use `./tests/run-debug.ps1 -Visible` for player command, gameplay/Zeus UI and recorder changes. Use `./tests/run-performance.ps1 -Addon` for performance changes; it runs the matched VCOM-off/on load comparison. These cover distinct behavior and remain available separately. Negative dependency startup uses `-Suite dependencies` in mission-script mode.

Version 3.6.0 adds full mapped room search with geometry sampling, floor and door routes, doorway stacking, observed coverage and partial-search reports. Native indoor movement retains its mission-enabled FSM. The debugger displays chosen actions and reasons, native commands, intended destinations, planned CQB routes, room coverage and live door states. CBA exposes search limits and observation timing alongside existing controls. To inspect AI, enable **Enable AI debugger and telemetry** and **Debugger: show panel and 3D overlay** on the **Server** tab under **VCOM Edited by Fijik > 18 Debugger and Telemetry**. Both switches follow the server for all players and later joiners, overriding saved client preferences. Telemetry defaults off and panel visibility defaults on.

Native test runners find the installed Steam Workshop CBA/ACE folders automatically, or accept explicit paths through `-Mods`. The `dependencies` suite deliberately omits automatic mod loading to check failed startup.

Output: `build/upload/VCOM_Edited_by_Fijik-3.8.0.zip`. See [FEATURES.md](FEATURES.md) for behaviors and settings, [MIGRATION.md](MIGRATION.md) for verification, and [ROADMAP.md](ROADMAP.md) for remaining acceptance scenarios.
