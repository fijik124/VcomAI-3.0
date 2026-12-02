# VCOM 3.8.0 pending in-game verification checklist

**14 checks are waiting; 10 completed checks are archived in [TEST_RESULTS.md](TEST_RESULTS.md).** Original check IDs are preserved.

Change **Done** to `true` when a check passes. Leave it `false` while waiting, untested or failing, and explain the result in **Notes**. Completed rows can then be moved to the results file.

## Test session

### Full client recording for all checklist scenarios

Enable **Record full checklist to client RPT** in local **18 Debugger and Telemetry** options. Also enable **Enable AI debugger and telemetry** in server options for owner-side orders, reasons, rooms, safety holds and equipment evidence. Recording continues when the server overlay or debugger is disabled, which allows checks 07–09 to be exercised. Owner evidence is labelled fresh only while telemetry is enabled and less than ten seconds old.

Keep the player or Zeus camera near the test. Sampling runs every two seconds within the debugger draw distance, using its maximum unit count, including vehicle crews. Each sample records nearby and sampled counts. Move the camera to cover another squad when the limit is reached. Civilian and surrender observations run continuously with full recording enabled. The separate single-shot civilian option remains available.

Use the local debug console to label a scenario with `["15","Two-floor house, entering from south"] call VCM_fnc_ChecklistRecord`. Labels are optional. Record observations about other HUDs, animations or marker readability in the note. Disable recording to write an end record before exiting the mission. An RPT without an end record may be a partial session.

Send the player RPT containing `VCM_CHECKLIST` records for review. It includes mission, terrain, engine, loaded mods, settings changes, timestamps and camera position. Match units and groups by their IDs within each session. Review each scenario against the following evidence.

| Checks | Recorded evidence and acceptance limits |
| --- | --- |
| 01–06 | Settings, panel text/presence, camera and Zeus state, label counts. Restart and persistence require recordings from both sessions. Panel readability needs visual confirmation. |
| 07–09 | Panel, drawing-handler, label and line state while settings change. Other-HUD interaction needs a labelled trial and visual confirmation. |
| 10–13 | Owner decisions, task history, orders, roles, destinations and observed movement. Run a scenario that actually triggers each behavior. |
| 14 | Objective/group state and local curator markers. Test each requested action and use another client's recording to check marker visibility. |
| 15–16 | Room/door snapshots, route, positions and task reasons. Record building names in markers. Test each floor and locked-room scenario. |
| 17–20 | Owner firing locks, AI flags, magazines, stored grenades, smoke/flare state, equipment and lights. Two-second snapshots can miss short events. Use owner RPTs or video when exact firing, backblast or ammunition-transfer timing is inconclusive. |
| 21–22 | Vehicle positions, speed, crew, convoy state, casualty positions, attachment and consciousness. Physical route quality and medical interactions still need the relevant scenario. |
| 23–24 | Waypoints, owner IDs, task cleanup and FPS across the session. JIP requires recording on the joining client. Gather server/HC RPTs for script errors on those machines and repeat the performance baseline with recording disabled. |
| Civilians / surrender | Continuous reaction/captive state, position, stance, carried weapons and nearby dropped weapons. Observe enabled, disabled, mission-lock and ACE release cases. |

These records provide evidence for checklist review. Missing, stale or truncated evidence leaves a check pending. Recording adds disk, telemetry and sampling overhead, so FPS captured during recording is a diagnostic measurement.

- Date:
- Tester:
- Mission / terrain:
- VCOM build:
- Other mods:
- Server / hosting type:
- Headless clients:
- RPT / video / screenshots:

Load CBA, ACE Medical and the updated VCOM on every machine. Restart Arma after replacing the addon. Start with a small mission and AI-led squads, then repeat with your normal mod set. Let AI actually spot enemies; authored waypoints can take priority over autonomous tactics.

| ID | Check | Passing result | Done | Notes |
| --- | --- | --- | --- | --- |
| 07 | Other HUDs | Mission hints, radio messages and ACE interactions do not replace the debugger panel. | false | |
| 08 | Missing data | Moving outside draw distance produces a waiting-for-telemetry message. | false | |
| 09 | Disable debugging | Disabling the server debugger or server overlay removes its panel, labels and lines on all players. Client preferences cannot disable a server-enabled overlay. | false | |
| 10 | Fire and movement | At least four eligible infantry facing a known enemy alternate movement and covering roles and physically travel toward intended destinations. | false | |
| 11 | Counter-flanking | A newly observed threat from another direction can trigger a short reposition while teammates cover. | false | |
| 12 | Reconnaissance | Scout elements observe cautiously and report known contacts instead of immediately charging. | false | |
| 13 | Defense and withdrawal | Sufficient pressure or losses can trigger spaced defenses or withdrawal; an assigned fallback influences a retreat when its criteria trigger. | false | |
| 14 | Zeus orders | Recon, defense and fallback assignments work; restart, removal and squad reset work; tactical markers appear only in the authorized curator view. | false | |
| 15 | Building clearing | A small house, two-floor house and barracks show staged entry, covering soldiers, physical floor traversal and changing room status. Record each building tested. | false | |
| 16 | Locked rooms | Locked doors remain respected, and inaccessible areas produce an incomplete/partial report. Searched means mapped areas were observed, not that every hidden enemy is dead. | false | |
| 18 | Grenade handling | Restricted grenades remain conserved inside barracks and become available again outdoors. | false | |
| 19 | Smoke and anti-tank | Real smoke throws consume carried ammunition; launcher fire is coordinated; a friendly behind a launcher can veto its backblast lane. | false | |
| 20 | Night equipment | Equipped flashlights, NVGs/IR lasers and carried ACE hand flares behave according to contact and stealth conditions without creating equipment or ammunition. | false | |
| 22 | ACE evacuation | With casualty evacuation explicitly enabled, a casualty physically moves toward cover, detaches afterward and remains under ACE medical control. | false | |

## Additional checks for civilian reactions and surrender

These scenarios supplement the original 24 checks and await manual verification. The [graphical client results](TEST_RESULTS.md#civilian-checklist-evidence-from-the-graphical-client) document the civilian behavior already observed on VR.

- With **19 Civilian Reactions** enabled, fire near several unarmed civilians. Confirm a mix of running away and brief prone freezing, then a return to normal orders after quiet. Repeat with the feature disabled and with a mission-locked civilian.
- With **20 Surrender** enabled, heavily suppress or inflict severe losses on an AI squad near an enemy it has spotted. For a repeatable manual test, temporarily set surrender chance to 1. Confirm raised hands, no firing, and dropped weapons retaining attachments and ammunition. Test the weapon-drop toggle and ACE handcuff/release interactions. Restore the desired chance afterward.

### Record the civilian check on a player client

1. On the testing player's PC, open **CBA Addon Options → VCOM Edited by Fijik → 18 Debugger and Telemetry** and enable **Record civilian checklist to client RPT**. This local checkbox works with the overlay and server debugger off.
2. Use a quiet mission with VCOM active, civilian reactions enabled, and several unarmed AI civilians on foot near the player. Give an unlocked civilian a MOVE waypoint far enough away to remain active after recovery. On another civilian set `this setVariable ["VCM_NOCIVILIAN",true,true]` in its Eden init so the opt-out is visible to the client.
3. After at least ten quiet seconds, fire **one** rifle shot into a safe backstop. Wait for the configured calm-down delay plus ten seconds (40 seconds by default). The client samples up to eight nearby civilians once per second. Repeat with civilian reactions disabled. If the enabled trial did not produce both behaviors, repeat it. You can set the initial freeze chance to 0 or 1 for separate trials and restore it afterward.
4. Open the latest player `arma3_x64_*.rpt` in `%LOCALAPPDATA%\Arma 3` or your custom `-profiles` directory. Filter for `VCM_CIV_CHECK` or send the RPT for review. Group lines by shot and subject within the mission. Disable the local checkbox when finished.

| Checklist evidence | What to look for in the same subject's samples |
| --- | --- |
| Flees from the shot | During `mode=flee`, both `moved_m` and `away_m` increase by several metres. The latter measures distance gained from the shot origin. |
| Freezes briefly | `mode=freeze` with `stance=PRONE` and near-zero speed, followed by `mode=flee`. The `t` field gives elapsed mission seconds. |
| Resumes normal orders | After quiet, the reacting subject returns to `mode=idle`. Confirm the original waypoint and observe decreasing `wpDist_m` or advancement to the next waypoint. An idle sample alone only proves the VCOM reaction cleared. |
| Disabled and mission-locked controls | During separate comparisons, an unlocked subject with `enabled=false` and a locked subject with `enabled=true optOut=true` stay `mode=idle` across their windows. Keep `vcom=true` for both. |

Record the shot and subject numbers in the test notes. `end=window-complete` records the end of sampling. Review the observations before marking a check complete. Missing subjects, interrupted windows, missing reaction modes or an unobserved route leave the corresponding check pending.

## Failure details

Copy this block for each problem:

- Check ID:
- Expected result:
- Actual result:
- Steps to reproduce:
- Terrain / building:
- AI group size:
- Debugger task / reason:
- Mods:
- Screenshot / video / RPT:
- Retest result:
