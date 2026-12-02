# VCOM Edited by Fijik 3.8.0 feature guide

This update targets Arma 3 2.22 or newer and requires CBA_A3 and ACE including ACE Medical on every machine. Existing casualty evacuation, rearming, static weapons, mines, formation, vehicle use and artillery functions remain available.

VCOM-controlled AI has native radio speech and automatic radio text disabled. Orders, targeting, firing and movement stay enabled. The existing unit-binding lifecycle applies this once per binding, including headless-client ownership changes, with no additional polling loop. Releasing a unit or handing it to a player restores its previous radio state; mission-muted units remain muted. This does not mute scripted dialogue, voice chat or ACE injury sounds. No fixed FPS or reaction-time improvement is guaranteed.

**In-game testing: 10 of 24 user checks are done.** CBA groups and persistence (01), debugger activation and gameplay/Zeus inspection/display transitions (02–06), firing safety (17), vehicles/convoys (21), cancellation/player control (23), and multiplayer/endurance (24) are user-reported complete. See [TEST_RESULTS.md](TEST_RESULTS.md) for the archived `true` results and [IN_GAME_CHECKLIST.md](IN_GAME_CHECKLIST.md) for the 14 remaining `false` checks. Other HUD compatibility, room/door visuals and the other unmarked behaviors remain waiting.

## Tactical orders and doctrine in 3.8.0

Six additional systems are implemented: counter-flanking against remembered lateral contacts; recon posts and position-only radio reports; night flashlight/IR/hand-flare discipline; spaced defenses and fallback points; default/recon/assault/defend/convoy doctrine; and bounded memory of observed fire, casualties and failed outdoor movement.

All six behaviors operate autonomously. AI selects recon, assault, defense or convoy preferences from remembered contacts, strength, pressure and equipment, with bounded reconsideration. Eight optional modules under **Zeus > VCOM Tactics** supply explicit objectives, fallback/danger overrides and resets. Five Eden-only presets support authored missions. The server validates remote curator identity and editable squads. Point data is synchronized for joining clients; owners execute their own movement. Local tactical markers are visible only in an authorized curator's interface. Mission orders and group opt-outs retain priority.

See [COMMANDS.md](COMMANDS.md) for setup, exact module actions, defaults, reset semantics, mission-script examples and practical limits. CBA exposes feature switches, flank thresholds, report range/interval, point deadlines, night permissions and memory bounds. Attachment and per-unit engagement changes use owned restoration records. Tactical reservation and point context are acquired together to prevent concurrent planners from claiming the same soldiers.

## Required dependencies in 3.7.0

The core PBO requires `cba_main`, `cba_settings`, `ace_main`, `ace_medical` and `ace_medical_engine`. The mission-script installation checks the same dependencies and exits with an RPT error if any are missing. Use a complete ACE installation with Medical enabled.

CBA settings always register. The optional-CBA detection and `VCM_USECBASETTINGS` bypass are removed. Optional userconfig startup defaults still support advanced skill/config arrays; they do not bypass CBA, and saved CBA settings take priority.

ACE Medical owns wounds, treatment and hit reactions. The unused vanilla treatment functions, stance reactions, medic inventory scan and related settings have been removed. VCOM casualty evacuation uses one opt-in setting, `VCM_CASEVAC=false` by default. The redundant `VCM_ACECASEVAC` compatibility switch is removed. Review saved `VCM_CASEVAC` settings when upgrading; an existing saved value of true enables evacuation.

## Full mapped room search in 3.6.0

`VCM_BUILDINGCLEARING`, `VCM_CQBSECTORS` and `VCM_FULLCLEAR` enable a complete search of the building's mapped indoor areas. Geometry sampling expands native building positions, separates floors, identifies door crossings and groups connected indoor search points. Layouts are cached per AI owner, with at most 16 retained buildings and one automatic mapping job at a time. Mapping runs outside the group's safety watcher. Building movement, damage and changed sampling limits invalidate the cache.

The entry team stacks near the actual entrance. One soldier moves while partners cover the rear and outside approaches. Movers use native indoor navigation and retain a mission-enabled native FSM for stairs and door interactions. Nearby unlocked configured doors can open; mission locks remain authoritative. Door locks are checked live when choosing routes and while approaching a doorway. A failed observation point can be covered from another reachable position.

A room receives a search record only after a soldier enters its detected room on the correct floor and completes a sector scan with unobstructed observation of its search points. The search continues after the initial reported contact disappears. `searched` means all mapped rooms were observed; it does not certify that every hidden enemy is dead. A remaining known hostile produces `searched-contact-remains`. Locked or unreachable rooms, sampling limits, room limits and timeouts produce a partial report with reasons. New mission orders, feature disable, casualties and ownership changes release owned unit state. Ownership handoff retains an interrupted report.

Additional CBA controls:

| Setting | Default | Purpose |
| --- | ---: | --- |
| `VCM_FULLCLEAR` | `true` | Use the full mapped-room search controller. |
| `VCM_CQBROOMS` | `32` | Maximum rooms attempted; reaching the limit reports partial coverage. |
| `VCM_CQBSECONDS` | `35` | Deadline for exterior staging and each room search, in seconds. |
| `VCM_CQBTIME` | `300` | Total interior search deadline, in seconds. |
| `VCM_CQBSCAN` | `2` | Observation time at a search position, in seconds. |
| `VCM_CQBNODES` | `256` | Maximum sampled points retained in one building layout. |

Existing saved `VCM_CQBROOMS` values remain in effect. A saved value of eight now limits attempts to eight rooms. The debugger shows current room, searched/total rooms, blocked count and final reason. Layouts infer rooms from geometry and configured door data; unusual models, inaccessible native paths and script-spawned buildings require map-specific acceptance. Explosive breaching is not added, and locked doors are not bypassed.

## New controls and debugger

Open **Options > Addon Options > VCOM Edited by Fijik**. Feature flags and numeric controls are server/mission settings. Each feature can be disabled independently. Sliders cover recovery delays/retries/radius, grenade clearance, smoke cooldown, room count/deadline, anti-tank range/reservation, coordination radius/cooldown, planning budget/intervals, casualty distances, convoy gap/speed and retreat thresholds/deadlines. Exact defaults and limits are maintained in [fn_FeatureSettings.sqf](Vcom/Functions/VCM_Functions/fn_FeatureSettings.sqf). Saved CBA values take priority through CBA's normal server/mission setting rules. The supplied userconfig can seed startup defaults with server file patching enabled.

All 117 settings appear in 20 numbered, collapsible groups: General; Doctrine and Command Points; Movement and Cover; Counter-Flanking; Reconnaissance; Night Combat; Defense and Withdrawal; Building Clearing; Fire and Grenade Safety; Tactical Danger Memory; Smoke Cover; Squad Coordination and Reinforcements; Anti-Tank and Artillery; Vehicles and Convoys; Equipment and Resupply; Casualty Evacuation; Performance; Debugger and Telemetry; Civilian Reactions; and Surrender. The master activation switch appears first. Each group lists switches before sliders and lists, sorting each set alphabetically by its displayed name. Existing setting IDs and saved values remain supported, including the legacy `VCM_ForceSpeed` setting name.

To enable the debugger:

1. As the server operator, log in as admin and open **CBA Addon Options > Server > VCOM Edited by Fijik > 18 Debugger and Telemetry**. Toggle **Enable AI debugger and telemetry** (`VCM_Debug`) on or off during the mission; no restart is needed. On a hosted server, the host controls this setting.
2. Leave **Debugger: show panel and 3D overlay** (`VCM_DEBUGOVERLAY`) enabled on the **Server** tab (the default). Both switches follow the server for every player, including later joiners; saved client preferences cannot hide the panel.
3. Point at an AI group or select its units/group in Zeus; otherwise the nearest group with recent telemetry is selected. Distance is measured from the active camera, including Zeus and spectator cameras.

**Forced by server** on the Client tab means the server operator controls telemetry and panel visibility. Change the value checkbox on the **Server** tab and press **OK** to apply it. VCOM leaves CBA's saved values and overwrite priorities intact. If a mission preset takes priority, also check **Overwrite Mission** on that row; VCOM no longer forces this checkbox at startup. If the Server tab itself is locked by a `VCM_Debug` or `VCM_DEBUGOVERLAY` entry in the server's `cba_settings.sqf`, edit that entry or remove it and restart the mission before using the live checkbox; CBA locks file-defined settings in its menu.

The panel uses its own control on the gameplay or Zeus display, so mission hints cannot replace it. It explains waiting server settings, missing telemetry and disabled VCOM instead of leaving an empty view. Disabling either server switch removes the panel and drawing handler for everyone. Server debugging remains off by default, so nothing is displayed until debugging is enabled.

Labels show group, task, role, native command, behavior and suppression. Lines show owner-reported movement destinations. The panel shows local and owner FPS, task phase, last result, measured planning time, planning interval, recent events and counters. RPT events include the owner, run token and reason for task completion/cancellation, failed movement, recovery, smoke decisions and firing vetoes. Debug history is bounded (30 records per group by default); network summaries contain only the latest five events, at two-second intervals by default. Label count and range are bounded and adjustable locally. Turning the server overlay off removes each client's Draw3D handler, cached labels and panel. Turning telemetry off stops collection, publication and debug RPT events. Existing bounded history remains available until the mission ends. Debugging is disabled by default.

Telemetry reports observed state and wall-clock planning duration, including scheduler delays. It is a diagnostic view, not a script breakpoint debugger or a precise CPU profiler. The 3D renderer requires a graphical player client; dedicated servers and headless clients publish data without drawing.

## AI intent debugger in 3.6.0

Enable **Enable AI debugger and telemetry** and **Debugger: show panel and 3D overlay** in CBA Addon Options. Point at a soldier to select its squad; otherwise the nearest visible squad is selected. The panel shows the controller's chosen action and reason, current phase, owner, FPS, planning time, recent events and incomplete-search reasons. Unit labels show native command, behavior, suppression percentage, role and safety holds or recent route retries.

Destination lines show current owner-reported movement endpoints. The selected squad adds a cyan planned CQB route, yellow intended goal and red remembered threat marker. Room markers show observed point counts: green searched, yellow active, gray pending and red blocked. Door labels distinguish open, closed and mission-locked doors. Toggle planned destinations/routes and room/door markers separately with `VCM_DEBUGPLANS` and `VCM_DEBUGROOMS`; both are local preferences under the overlay switch.

The display reports actual VCOM decisions and native command state. It cannot read the engine's private reasoning or full native path. A planned CQB graph route can differ from the native path actually walked. Threat markers use remembered contact positions, not hidden enemies' exact positions. Telemetry is diagnostic information for mission builders and should be disabled in normal play.

Collection stops when server debugging is disabled. Publication uses the existing configurable interval. Each group snapshot limits units to 64, planned route points to 32, rooms to 32 and doors to 48. Drawing uses cached data, the existing distance/unit limits and only the selected squad's room geometry. Stale owner snapshots expire after ten seconds.

## Additional AI behavior in 3.5.0

| Behavior | Default controls | Runtime behavior |
| --- | --- | --- |
| Stuck movers | `VCM_UNSTUCK=true`, `VCM_UNSTUCKSECONDS=4`, `VCM_UNSTUCKTRIES=3`, `VCM_UNSTUCKRADIUS=5` | Short physical alternate destinations, finite retries and unchanged task deadlines; never teleports or enables mission-disabled pathfinding. |
| Outdoor grenade safety | `VCM_GRENADESAFETY=true`, `VCM_GRENADEFRIENDLY=15` | Bounded ballistic samples reject geometry collisions and lethal impact points near non-hostiles. Rejected native throws conserve their magazine. |
| Smoke cover | `VCM_SMOKECOVER=true`, `VCM_SMOKECOOLDOWN=45` | Withdrawal/rescue support can throw carried smoke toward the threat using native ammunition. Barracks restrictions still apply. Chemlights and lethal smoke are excluded. |
| Room progression | `VCM_CQBSECTORS=true`, `VCM_CQBROOMS=32`, `VCM_CQBSECONDS=35` | Full room search is described above. Turning `VCM_FULLCLEAR` off retains the legacy position queue. Support watches sectors and mission locks remain authoritative. |
| Anti-tank coordination | `VCM_ATCOORD=true`, `VCM_ATRANGE=500`, `VCM_ATLEASE=20` | Server reserves a known ground vehicle for one launcher. Owner checks firing rules, front lane and a 15-meter backblast area. One rocket is allowed per reservation, with brief covering support afterward. |
| Multi-squad roles | `VCM_MULTISQUAD=true`, `VCM_COORDRANGE=500`, `VCM_COORDCOOLDOWN=45` | Server assigns at most three nearby ready radio-equipped squads assault, support and flank roles. Each owner executes bounded local movement/support tasks. |
| Cross-owner escorts | `VCM_CROSSOWNER_ESCORT=true`, plus `VCM_COMBINEDARMS` | Server leases a nearby friendly ground vehicle to an infantry group on another owner. Separate jobs stage the vehicle, screen it and unload eligible stationary passengers without changing ownership. New routes or expired leases cancel cooperation. |
| Adaptive planning | `VCM_ADAPTIVEBUDGET=true`, `VCM_BUDGETMS=3`, `VCM_NEARTICK=2`, `VCM_FARTICK=12`, `VCM_ACTIVEDISTANCE=800` | Distant idle groups plan less often. A soft per-owner/frame budget defers planning; hit/fire events wake quiet groups. Safety, binding and cleanup retain their own update rates. |
| Casualty evacuation | `VCM_CASEVAC=false`, `VCM_EVACRANGE=40`, `VCM_EVACDISTANCE=15` | When enabled, a local AI rescuer can approach an unconscious squadmate and carry it toward a nearby position scoring better physical cover. Attachments and walking speed are restored on release/handoff. Medical state and supplies are unchanged. |
| Convoy control | `VCM_CONVOY=true`, `VCM_CONVOYGAP=25`, `VCM_CONVOYSPEED=45` | Groups with at least two AI ground vehicles retain their route, apply spacing/speed caps, wait for nearby non-hostile pedestrians and use bounded detours when stalled. Prior mission speed limits are preserved on release. |

Distances are meters, times are seconds, and convoy speed is km/h. Casualty evacuation requires `VCM_CASEVAC=true`; it defaults false. It uses owned native attachments and reads ACE unconsciousness, without calling ACE's private drag functions or performing treatment. Mission-specific ACE interaction remains an acceptance case.

Grenade prediction uses a short gravity-only trajectory and snapshot friendly checks. Modded drag, fuses, penetration, geometry and units moving into the blast area can differ. Smoke selection recognizes non-lethal native smoke simulations with a configured smoke effect; custom effects without a smoke name need explicit mod acceptance. Legacy room progression follows configured `buildingPos` points; full mode expands those into a geometry-derived search graph. Native pathfinding and model geometry still determine which areas can be reached and observed. The planning budget is soft and establishes no guaranteed FPS increase.

## Firing and indoor safety

- `VCM_WALLCHECK = true`: engaged infantry and direct-fire vehicle gunners check physical firing geometry toward the remembered target. VCOM temporarily owns the native `FIREWEAPON` feature when blocked and releases its lock when the lane clears. A local `FiredMan` handler also checks direct bullet/shell paths. Indirect artillery is exempt from straight-line checks. Scripted suppression requires both physical and visible clearance, with an additional friendly/civilian corridor check.
- `VCM_NOGRENADESINDOORS = true`: AI inside the roofed bounds of a barracks store their thrown magazines, including smoke, until they leave. A synchronous throw guard removes an indoor projectile launched between scans and conserves its magazine. Human players are excluded. Death, disable, player control and ownership changes release owned inventory state. If restored items no longer fit, they are placed in a ground holder rather than discarded.
- Barracks class names are recognized without translated display names. Add modded building base classes to `VCM_BARRACKSCLASSES = ["My_Barracks_Base"]`. The restriction concerns the thrower's location; it does not prohibit outdoor throws aimed into a building. Arbitrary mod scripts that create explosives without native firing events are outside the projectile guard.

## Infantry tactics

- `VCM_FIREMOVEMENT = true`: alternate supporting and advancing teams. Machine gunners get priority for the first support role. Default advances are 10 meters with a 15-second deadline per team. `VCM_COVERSEARCH` scores nearby physical cover and reserves separated destinations.
- `VCM_TACTICALRETREAT = true`: choose a withdrawal after at least 40% casualties from the squad's peak strength, average suppression of at least 0.65, or a severe primary-ammunition shortage. At least four original soldiers and two survivors are required. Up to 12 participants withdraw in two bounded teams, with support fire only when engagement rules and firing lanes permit. Positions favor cover and increased distance from the remembered contact. Each phase allows 25 seconds; the cooldown is 90 seconds.
- `VCM_REACTIVESUPPRESSION = true`: available squadmates provide short support pulses when another soldier is suppressed. A support task lasts three seconds, with a 12-second cooldown. It does not add ammunition or improve accuracy.
- `VCM_BUILDINGCLEARING = true`: a remembered contact inside a nearby building can produce a two-person outside support element and two to four entry soldiers. The entry team approaches an exterior staging area before moving to separate interior positions. The approach and room phases have deadlines. This does not implement explosive door breaching or guarantee a route through every modded building.

Committed movers temporarily own targeting, auto-targeting, automatic combat entry and native FSM flags, plus their movement behavior. The group temporarily suspends autonomous attack orders. Owned state is restored on role changes, completion, cancellation and locality handoff. Pathfinding remains enabled; engagement rules and skill settings are not widened. A stalled controlled mover can request a bounded native path replan, without teleporting or replacing authored waypoints. Delayed legacy actions cannot issue follow-up orders over a newer reservation.

## Support across AI owners

Reinforcement and artillery requests now pass through a server coordinator. Headless-client requests resolve their identity against the requesting group's current owner; player-client requests use the engine sender ID. Messages contain fixed data, not executable code or arbitrary recipient IDs.

- `VCM_CROSSOWNER_SUPPORT = true`: up to two eligible friendly infantry groups can respond, including groups owned by other headless clients. Responders recheck radio availability, commitments, mission waypoints and group opt-outs on their own machines.
- Artillery can use guns owned by another AI machine. The gun owner rechecks HE ammunition, range, firing rules, activation state and nearby non-hostiles before firing. A request dispatches at most two guns and at most three rounds per gun. Request and asset cooldowns limit repeat orders. Friendly checks are snapshots and cannot guarantee safety if units enter the impact area afterward.

## Infantry and ground vehicles

`VCM_COMBINEDARMS = true` coordinates separate friendly infantry and AI ground-vehicle groups. The original same-owner planner uses known contacts 80–600 meters away, bounded vehicle staging and infantry screen positions behind the vehicle. Stationary transports can unload assigned infantry at a suitable standoff while retaining their driver and gunner. Version 3.5.0 also provides server-issued cross-owner escorts through `VCM_CROSSOWNER_ESCORT`. Authored vehicle or infantry routes cancel autonomous cooperation. Aircraft tactics remain outside this controller.

## Civilian reactions

**19 Civilian Reactions** enables unarmed civilians to react to nearby infantry gunfire independently of `VCM_SIDEENABLED`. `VCM_CIVILIANS=true` by default. Shots are relayed through the server to each nearby civilian's current owner, including shots fired by units outside VCOM combat groups. The default hearing range is 150 meters (`VCM_CIVILIANRANGE`); a suppressor reduces it to one quarter. Hearing reports are limited to one per shooter per ten seconds.

Civilians either run toward a bounded empty position farther from the heard shots, or initially freeze prone with a 25% probability (`VCM_CIVILIANFREEZE`). A freeze lasts 4–8 seconds before another escape attempt. Escape moves span up to 45 meters (`VCM_CIVILIANESCAPE`); stalled movers try another destination after six seconds. If no suitable dry position exists, the civilian lies prone and retries. After 30 seconds without another heard shot (`VCM_CIVILIANPANIC`), normal stance, forced speed, behavior and owned AI features are restored. Mission waypoints are retained.

Players, remote-controlled units, armed civilians, vehicle occupants, attached or incapacitated units and ACE captives are excluded. Mission-disabled movement/pathfinding and zero forced speed prevent initial takeover. Set `VCM_NOCIVILIAN=true` on a civilian or its group to opt out; the existing group `Vcm_Disable` flag also applies. Disabling the feature or taking control releases the reaction. Public state snapshots let a new AI owner continue and clean up an inherited episode.

## Surrender and dropped weapons

**20 Surrender** enables `VCM_SURRENDER=true` and `VCM_SURRENDERDROP=true` by default. An AI-led squad can surrender when it remembers a hostile within 60 meters (`VCM_SURRENDERRANGE`) and has suffered at least 60% casualties from a peak of four or more soldiers (`VCM_SURRENDERLOSS`), averages at least 0.85 suppression (`VCM_SURRENDERSUPPRESSION`), or has no usable primary/handgun ammunition. An eligible squad has a 35% surrender chance (`VCM_SURRENDERCHANCE`), with at least 30 seconds between eligible rolls. Setting the chance to zero prevents automatic surrender. Healthy groups are checked at most once every five seconds by the existing group scanner.

Surrender ends VCOM combat tasks, blocks movement and firing, makes the soldiers captive and raises their hands. When ACE Captives is available and initialized, it owns the surrender animation/status and subsequent handcuffing. Otherwise VCOM uses native captive status and animation. Equipped rifles, handguns and launchers are transferred to ground weapon holders with attachments and exact loaded magazine round counts; spare inventory stays carried. Repeated updates and ownership transfers do not repeat a completed transfer. Turning weapon dropping off leaves firearms carried while surrender still blocks firing.

The whole surviving squad must be local, conscious, on foot and free of player control, existing captivity or mission-disabled movement/pathfinding. `VCM_NOSURRENDER=true` on any living member or the group prevents surrender; group `Vcm_Disable` and `VCM_NOAUTOTACTICS` also prevent initiation. Authored routes are preserved. Surrender continues until an ACE release, handcuffing, incapacitation, player takeover, a group change or disabling the feature requires cleanup. Cleanup restores owned state and leaves dropped equipment on the ground; it never releases ACE handcuffs. The original state travels with the units during HC handoffs.

## Mission control

All feature toggles above are synchronized server settings and CBA checkboxes. Existing `Vcm_Disable`, `VCM_NOFLANK`, `VCM_NORESCUE`, `VCM_TOUGHSQUAD` and skill/formation opt-outs remain supported. `VCM_NOARTY` opts an artillery group out of automatic fire missions. `VCM_NOAUTOTACTICS` skips the periodic new tactical-task planner; use `VCM_NOFLANK` to prohibit all autonomous movement for a group.

## Performance work

- Native contacts and individual remembered positions are reused within the same simulation frame, without carrying reveal results into a later frame. Crew and passengers share their platform's contact query.
- Safety scans run at most twice per second per unit. Indoor geometry is cached briefly for stationary units; an actual throw always requests a fresh indoor check. Throwable classification is prepared once from config. Empty inventories skip indoor geometry checks.
- Routine grenade checks read only magazine class names; full ammunition records are allocated when an indoor inventory actually needs storage. Mounted crew skip this inventory scan.
- Committed tasks, small squads and opted-out groups skip unnecessary tactical planning. The automatic group scanner uses the local controller token instead of repeatedly searching the active-group array.
- Mine simulation remains native. Empty registries return immediately; registry pruning runs once per second. Expired support-request records are periodically removed.
- Searches, support pulses, moves and tasks have bounded work or deadlines. No new per-frame global entity scanner is installed.

Run `./tests/run-performance.ps1 -Addon` for sequential VCOM-off/on measurements using the same 128-unit VR combat setup and required CBA/ACE stack in both variants. It records mean FPS, 10th-percentile FPS, active script counts and cleanup checks in `build/performance.csv`. This is a repeatable stress smoke test, not a guarantee for another map, modset or long campaign. Use `-Seconds 1800` for a 30-minute measurement of each variant.

The final 3.6.0 benchmark averaged 28.62 server FPS disabled and 28.81 enabled over approximately 61 seconds per variant on November 8, 2026. All 16 enabled squad controllers shut down cleanly, with no duplicated controllers or unrestored native AI flags. FPS remained similar; this short VR run does not establish a speedup or measure sustained building-search load. The eight-PBO layout itself establishes no FPS increase. See [MIGRATION.md](MIGRATION.md) for current and historical verification results and log locations.

## Build and install

`node tools/build-release.mjs` runs the `hemtt release --no-bin` command and writes the signed addon under `build/upload/@VCOM_Edited_by_Fijik`. Its eight PBOs separate core, squad, vehicle, safety, support, medical, equipment and startup responsibilities. Each PBO has its own signature; one public verification key covers the complete build. Load the mod on the server, headless clients and player clients. Keep the full PBO set together and disable behavior through settings. The addon starts automatically; remove older VCOM addons, including `@VCOM_AI`, and embedded mission-script copies to avoid conflicting functions. The supplied key belongs in the server's `keys` folder when signature verification is enabled. No private key is included in the upload folder. The module map is in [README.md](README.md).

For a mission with restrictive remote-execution settings, merge the supplied `REMOTE-EXEC.hpp` declarations. The addon does not replace another mod's global remote-execution policy. See [MIGRATION.md](MIGRATION.md) for mission-script installation, legacy settings and validation results.

After validating the PBOs, run `./tools/package-upload.ps1` to create `build/upload/VCOM_Edited_by_Fijik-3.8.0.zip` and its SHA-256 checksum. Documentation refreshes without rebuilding or changing the tested PBOs and signatures. The eight-PBO layout provides separate files for maintenance and updates.
