/* Player Fired handler. Observe the public reaction state even when the AI belongs to a server or HC. */
params ["_shooter","_weapon"];
if (!hasInterface || {!VCM_DEBUGCIVLOG} || {_shooter != player} || {!local _shooter} || {_weapon in ["Throw","Put"]}) exitWith {};
private _previous = missionNamespace getVariable ["VCM_RecordLastShot",-100];
VCM_RecordLastShot = time;
if (!scriptDone (missionNamespace getVariable ["VCM_CivilianRecording",scriptNull])) exitWith {VCM_RecordInterrupted = true};
if (time - _previous < 10) exitWith {}; // The hearing relay accepts one shot per ten seconds.
private _origin = getPosATL _shooter;
private _radius = [_shooter,_weapon] call VCM_fnc_CivilianHearingRange;
private _near = (_shooter nearEntities ["CAManBase",_radius]) select {
    alive _x && {side group _x == civilian} && {!isPlayer _x} && {isNull objectParent _x} &&
    {primaryWeapon _x == "" && {handgunWeapon _x == ""} && {secondaryWeapon _x == ""}}
};
private _subjects = _near select [0,8];
private _start = time;
private _window = VCM_CIVILIANPANIC + 10;
VCM_RecordInterrupted = false;
diag_log format ["VCM_CIV_CHECK shot=%1 mission=%2 terrain=%3 owner=%4 weapon=%5 radius=%6 vcom=%7 enabled=%8 freezeChance=%9 window_s=%10 subjects=%11 nearby=%12",
    _start,missionName,worldName,clientOwner,_weapon,_radius,Vcm_ActivateAI,VCM_CIVILIANS,VCM_CIVILIANFREEZE,_window,count _subjects,count _near];
if (_subjects isEqualTo []) exitWith {diag_log format ["VCM_CIV_CHECK shot=%1 end=no-subjects",_start]};
private _starts = _subjects apply {getPosATL _x};
VCM_CivilianRecording = [_shooter,_origin,_subjects,_starts,_start,_window] spawn {
    params ["_shooter","_origin","_subjects","_starts","_start","_window"];
    private _end = "";
    while {_end == ""} do {
        _end = switch (true) do {
            case (!VCM_DEBUGCIVLOG): {"recording-disabled"};
            case (VCM_RecordInterrupted): {"another-shot"};
            case (!alive _shooter || {player != _shooter}): {"player-changed"};
            default {""};
        };
        if (_end == "") then {
            {
                private _unit = _x;
                if (!alive _unit) then {
                    diag_log format ["VCM_CIV_CHECK shot=%1 t=%2 subject=%3 unavailable",_start,time - _start,_forEachIndex];
                } else {
                    private _group = group _unit;
                    private _optOut = _unit getVariable ["VCM_NOCIVILIAN",false] || {_group getVariable ["VCM_NOCIVILIAN",false]} || {_group getVariable ["Vcm_Disable",false]};
                    private _mode = (_unit getVariable ["VCM_CivilianState",[]]) param [5,"idle"];
                    private _wp = currentWaypoint _group;
                    private _wpPos = if (_wp < count waypoints _group) then {waypointPosition [_group,_wp]} else {[]};
                    diag_log format ["VCM_CIV_CHECK shot=%1 t=%2 subject=%3 id=%4 enabled=%5 optOut=%6 mode=%7 stance=%8 speed_kmh=%9 moved_m=%10 away_m=%11 cmd=%12 wp=%13 wpPos=%14 wpDist_m=%15 vcom=%16",
                        _start,time - _start,_forEachIndex,netId _unit,VCM_CIVILIANS,_optOut,_mode,stance _unit,round speed _unit,
                        round (_unit distance2D (_starts select _forEachIndex)),round ((_unit distance2D _origin) - ((_starts select _forEachIndex) distance2D _origin)),
                        currentCommand _unit,_wp,_wpPos,if (_wpPos isEqualTo []) then {-1} else {round (_unit distance2D _wpPos)},Vcm_ActivateAI];
                };
            } forEach _subjects;
            if (time - _start >= _window) then {_end = "window-complete"} else {sleep 1};
        };
    };
    diag_log format ["VCM_CIV_CHECK shot=%1 end=%2",_start,_end];
};
