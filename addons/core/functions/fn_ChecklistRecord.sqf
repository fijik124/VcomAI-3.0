/* The existing client timer samples camera-local evidence, including when the overlay is disabled. */
params [["_check","",[""]],["_note","",[""]]];
if (!hasInterface) exitWith {};
disableSerialization;
private _active = missionNamespace getVariable ["VCM_ChecklistActive",false];
if (!VCM_DEBUGRECORD) exitWith {
    if (_active) then {diag_log format ["VCM_CHECKLIST end t=%1 reason=disabled",time]};
    VCM_ChecklistActive = false;
};
if (!_active) then {
    VCM_ChecklistActive = true;
    VCM_ChecklistNext = -1;
    VCM_ChecklistSettings = [];
    diag_log format ["VCM_CHECKLIST begin schema=1 date=%1 mission=%2 terrain=%3 engine=%4 owner=%5 server=%6 multiplayer=%7 jip=%8",
        systemTimeUTC,missionName,worldName,productVersion,clientOwner,isServer,isMultiplayer,didJIP];
    diag_log format ["VCM_CHECKLIST mods=%1",getLoadedModsInfo];
};
if (_check != "") then {diag_log format ["VCM_CHECKLIST marker t=%1 check=%2 note=%3",time,_check select [0,80],_note select [0,400]]};
if (diag_tickTime < VCM_ChecklistNext) exitWith {};
VCM_ChecklistNext = diag_tickTime + 2;
private _settings = ([] call VCM_fnc_SettingsSnapshot) + (([] call VCM_fnc_FeatureSettings) select {!(_x select 7)} apply {
    [_x select 0,missionNamespace getVariable (_x select 0)]
});
if (_settings isNotEqualTo VCM_ChecklistSettings) then {
    {diag_log format ["VCM_CHECKLIST setting t=%1 data=%2",time,_x]} forEach _settings;
    VCM_ChecklistSettings = _settings;
};
private _center = positionCameraToWorld [0,0,0];
private _near = _center nearEntities ["CAManBase",VCM_DEBUGDISTANCE];
{ {_near pushBackUnique _x} forEach crew _x } forEach (_center nearEntities [["LandVehicle","Air","Ship"],VCM_DEBUGDISTANCE]);
_near = [_near,[],{_x distance2D _center},"ASCEND"] call BIS_fnc_sortBy;
private _units = _near select [0,floor VCM_DEBUGUNITS];
private _groups = [];
{_groups pushBackUnique group _x} forEach _units;
private _panel = uiNamespace getVariable ["VCM_DebugPanel",controlNull];
diag_log format ["VCM_CHECKLIST sample t=%1 fps=%2 camera=%3 nearby=%4 sampled=%5 ready=%6 telemetry=%7 overlay=%8 zeus=%9 panel=%10 draw=%11 labels=%12 lines=%13",
    time,diag_fps,_center,count _near,count _units,VCM_SettingsReady,VCM_Debug,VCM_DEBUGOVERLAY,!isNull findDisplay 312,
    [!isNull _panel,ctrlShown _panel,ctrlText _panel],missionNamespace getVariable ["VCM_DebugDrawID",-1],
    count (missionNamespace getVariable ["VCM_DebugVisible",[]]),count (missionNamespace getVariable ["VCM_DebugLines",[]])];
{
    private _group = _x;
    private _info = _group getVariable ["VCM_DebugInfo",[]];
    private _state = _group getVariable ["VCM_DebugState",[]];
    private _fresh = VCM_Debug && {time - (_state param [0,-100]) < 10};
    diag_log format ["VCM_CHECKLIST group t=%1 id=%2 name=%3 owner=%4 fresh=%5 currentWaypoint=%6",
        time,netId _group,groupId _group,groupOwner _group,_fresh,currentWaypoint _group];
    {diag_log format ["VCM_CHECKLIST group-info t=%1 id=%2 index=%3 data=%4",time,netId _group,_forEachIndex,_x]} forEach _info;
    {diag_log format ["VCM_CHECKLIST waypoint t=%1 group=%2 data=%3",time,netId _group,
        [_x select 1,waypointType _x,waypointPosition _x,waypointName _x]]} forEach waypoints _group;
    {diag_log format ["VCM_CHECKLIST group-state t=%1 id=%2 field=%3 data=%4",time,netId _group,_x,_group getVariable [_x,[]]]}
        forEach ["VCM_Objective","VCM_FallbackPoint","VCM_Doctrine","Vcm_Disable"];
    if (_fresh) then {
        {
            private _field = ["decision","orders","route","rooms","doors"] select _forEachIndex;
            {diag_log format ["VCM_CHECKLIST telemetry t=%1 group=%2 field=%3 index=%4 data=%5",time,netId _group,
                _field,_forEachIndex,_x]} forEach _x;
        } forEach (_state select [1,5]);
        {
            _x params ["_id","_fields"];
            {diag_log format ["VCM_CHECKLIST owner-unit t=%1 group=%2 id=%3 field=%4 data=%5",time,netId _group,_id,_x select 0,_x select 1]} forEach _fields;
        } forEach (_state param [6,[]]);
    };
} forEach _groups;
private _vehicles = [];
{
    private _unit = _x;
    private _vehicle = vehicle _unit;
    if (_vehicle != _unit) then {_vehicles pushBackUnique _vehicle};
    diag_log format ["VCM_CHECKLIST unit t=%1 id=%2 class=%3 group=%4 owner=%5 pos=%6 stance=%7 speed=%8 life=%9 captive=%10 vehicle=%11 attached=%12",
        time,netId _unit,typeOf _unit,netId group _unit,owner _unit,getPosATL _unit,stance _unit,speed _unit,
        lifeState _unit,captive _unit,netId _vehicle,netId attachedTo _unit];
    {
        diag_log format ["VCM_CHECKLIST unit-state t=%1 id=%2 field=%3 data=%4",time,netId _unit,_x,_unit getVariable [_x,[]]];
    } forEach ["VCM_CivilianState","VCM_CivilianThreat","VCM_NOCIVILIAN","VCM_SurrenderState","VCM_StoredGrenades","VCM_LastSmoke","VCM_LastFlare",
        "ace_captives_isHandcuffed","ace_captives_isSurrendering","ACE_isUnconscious"];
    diag_log format ["VCM_CHECKLIST inventory t=%1 id=%2 weapons=%3 magazines=%4 assigned=%5",
        time,netId _unit,weaponsItems _unit,magazinesAmmoFull _unit,assignedItems _unit];
} forEach _units;
{
    diag_log format ["VCM_CHECKLIST vehicle t=%1 id=%2 class=%3 pos=%4 speed=%5 damage=%6 crew=%7",
        time,netId _x,typeOf _x,getPosATL _x,speed _x,damage _x,(crew _x) apply {netId _x}];
    diag_log format ["VCM_CHECKLIST convoy t=%1 id=%2 data=%3",time,netId _x,_x getVariable ["VCM_DebugConvoy",[]]];
} forEach _vehicles;
{
    diag_log format ["VCM_CHECKLIST dropped-weapons t=%1 id=%2 pos=%3 cargo=%4",time,netId _x,getPosATL _x,weaponsItemsCargo _x];
} forEach ((_center nearObjects ["WeaponHolderSimulated",VCM_DEBUGDISTANCE]) select [0,32]);
{
    diag_log format ["VCM_CHECKLIST curator-marker t=%1 name=%2 pos=%3 text=%4",time,_x,markerPos _x,markerText _x];
} forEach (missionNamespace getVariable ["VCM_CuratorMarkers",[]]);
