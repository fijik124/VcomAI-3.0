/* Real-engine regressions for silent orders, dismount restoration and corpse rearming. */
private _savedSettings = [VCM_CARGOCHNG,VCM_TURRETUNLOAD,VCM_SKILLCHANGE,VCM_CLASSNAMESPECIFIC,VCM_SIDESPECIFICSKILL,VCM_SKILL_CLASSNAMES];
VCM_CARGOCHNG = true; VCM_TURRETUNLOAD = true;
private _group = createGroup [west,true];
_group setVariable ["VCM_NOAUTOTACTICS",true];
_group setVariable ["VCM_Skilldisable",true];
private _unit = _group createUnit ["B_Soldier_F",[18000,18000,0],[],0,"NONE"];
_unit enableSimulationGlobal false;
private _run = [clientOwner,-200];
_group setVariable ["VCM_RunId",_run];
{
    _unit enableAIFeature ["RADIOPROTOCOL",_x];
    private _native = ["PATH","TARGET","AUTOTARGET","FSM","FIREWEAPON"] apply {_unit checkAIFeature _x};
    [] call VCM_fnc_RadioTick;
    [!(_unit checkAIFeature "RADIOPROTOCOL"),"unbound AI receives independent speech control"] call _assert;
    [] call VCM_fnc_RadioTick;
    [_unit getVariable "VCM_RadioProtocol" isEqualTo _x,"repeated speech updates preserve the original voice state"] call _assert;
    [_unit] call VCM_fnc_ReleaseUnitState;
    [!(_unit checkAIFeature "RADIOPROTOCOL"),"tactical cleanup cannot unmute an eligible squad"] call _assert;
    _group setVariable ["Vcm_Disable",true];
    [] call VCM_fnc_RadioTick;
    [_unit checkAIFeature "RADIOPROTOCOL" isEqualTo _x && {isNil {_unit getVariable "VCM_RadioProtocol"}},
        "speech release restores enabled and mission-muted originals and clears ownership"] call _assert;
    [_native isEqualTo (["PATH","TARGET","AUTOTARGET","FSM","FIREWEAPON"] apply {_unit checkAIFeature _x}),
        "muting speech preserves movement, targeting, FSM and firing"] call _assert;
    _group setVariable ["Vcm_Disable",false];
} forEach [true,false];

private _vehicle = createVehicle ["B_Truck_01_transport_F",[18000,18000,0],[],0,"NONE"];
_vehicle enableSimulationGlobal false;
_vehicle setUnloadInCombat [true,false];
_unit moveInDriver _vehicle;
_group call VCM_fnc_VehicleCheck;
[getUnloadInCombat _vehicle isEqualTo [false,false],"VCOM owns the healthy vehicle's combat dismount policy"] call _assert;
_group call VCM_fnc_VehicleCheck;
_group setVariable ["Vcm_Disable",true];
[_group,_run] call VCM_fnc_CleanupGroup;
[getUnloadInCombat _vehicle isEqualTo [true,false] && {isNil {_vehicle getVariable "VCM_UnloadControl"}},
    "disabling the group restores its original dismount policy after repeated updates"] call _assert;
_group setVariable ["Vcm_Disable",false];
_group setVariable ["VCM_RunId",_run];
_group call VCM_fnc_VehicleCheck;
moveOut _unit;
_group call VCM_fnc_VehicleCheck;
[getUnloadInCombat _vehicle isEqualTo [true,false],"leaving a vehicle releases its original dismount policy"] call _assert;
[_vehicle,_group,[false,false]] call VCM_fnc_UnloadControl;
_vehicle setUnloadInCombat [false,true];
[_vehicle,_group] call VCM_fnc_UnloadControl;
[getUnloadInCombat _vehicle isEqualTo [false,true],"release preserves a newer mission-authored dismount policy"] call _assert;
deleteVehicle _vehicle;

VCM_SKILLCHANGE = true; VCM_CLASSNAMESPECIFIC = true; VCM_SIDESPECIFICSKILL = false;
VCM_SKILL_CLASSNAMES = [[typeOf _unit,[0.1,0.2,0.3,0.4,0.5,0.6,0.7,0.8,0.99,0.31]]];
_group setVariable ["VCM_Skilldisable",false];
_group call VCM_AIDIFSET;
[abs ((_unit skill "reloadSpeed") - 0.31) < 0.001,"legacy ten-slot skill arrays retain reloadSpeed at index nine"] call _assert;
_group setVariable ["VCM_Skilldisable",true];

// Exercise the real search and native rearm action; CfgFunctions are compiled final.
private _bodyGroup = createGroup [west,true];
_bodyGroup setVariable ["Vcm_Disable",true];
private _body = _bodyGroup createUnit ["B_Soldier_F",[18001,18000,0],[],0,"NONE"];
private _magazine = currentMagazine _unit;
{_unit removeMagazine _x} forEach magazines _unit;
_body addMagazine _magazine;
_body setDamage 1;
sleep 0.5;
_unit enableSimulationGlobal true;
_unit setPosATL [18000,18000,0];
private _ammoBefore = {_x == _magazine} count magazines _unit;
_group call VCM_fnc_RearmSelf;
private _rearmDeadline = diag_tickTime + 15;
waitUntil {sleep 0.25; ({_x == _magazine} count magazines _unit) > _ammoBefore || {diag_tickTime > _rearmDeadline}};
diag_log format ["VCM_REARM_RESULT: magazine=%1 current=%2 before=%3 after=%4 body=%5",_magazine,currentMagazine _unit,_ammoBefore,magazines _unit,magazines _body];
[({_x == _magazine} count magazines _unit) > _ammoBefore,"AI physically takes matching ammunition from a nearby corpse"] call _assert;
deleteVehicle _body; deleteGroup _bodyGroup;

_unit enableSimulationGlobal true;
_unit setPosATL [18000,18000,0];
_unit setDir 90;
sleep 0.5;
private _key = [_run,1];
_unit setVariable ["VCM_TaskKey",_key];
[_unit,_key] call VCM_fnc_MovementControl;
private _start = getPosATL _unit;
private _issued = diag_tickTime;
[_unit,[18020,18000,0],_run,_key] call VCM_fnc_IssueMove;
waitUntil {sleep 0.05; _unit distance2D _start > 0.5 || {diag_tickTime - _issued > 5}};
private _latency = diag_tickTime - _issued;
diag_log format ["VCM_ORDER_LATENCY: silent-script=%1 seconds",_latency];
[_unit distance2D _start > 0.5 && {_latency < 5},"silent tactical order starts physical movement within five seconds"] call _assert;
[_unit,_key] call VCM_fnc_ReleaseTacticalUnit;
_group setVariable ["Vcm_Disable",true];
[] call VCM_fnc_RadioTick;
[_group,_run] call VCM_fnc_CleanupGroup;
deleteVehicle _unit; deleteGroup _group;
_savedSettings params ["_cargo","_turret","_skill","_class","_side","_classes"];
VCM_CARGOCHNG = _cargo; VCM_TURRETUNLOAD = _turret; VCM_SKILLCHANGE = _skill;
VCM_CLASSNAMESPECIFIC = _class; VCM_SIDESPECIFICSKILL = _side; VCM_SKILL_CLASSNAMES = _classes;
