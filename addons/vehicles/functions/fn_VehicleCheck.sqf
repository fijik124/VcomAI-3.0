/* Track every vehicle whose combat dismount policy this group owns. */
params ["_group"];
if (!([_group] call VCM_fnc_GroupEnabled)) exitWith {[false,[]]};
private _allInVehicle = true;
private _vehicles = [];
{
    private _vehicle = objectParent _x;
    if (isNull _vehicle) then {_allInVehicle = false} else {_vehicles pushBackUnique _vehicle};
} forEach units _group;
private _controlled = _vehicles select {local _x && {(crew _x) findIf {[_x] call VCM_fnc_HumanControlled} < 0}};
{[_x,_group] call VCM_fnc_UnloadControl} forEach ((_group getVariable ["VCM_UnloadVehicles",[]]) - _controlled);
private _enemy = leader _group call VCM_fnc_ClstEmy;
private _nearEnemy = !isNull _enemy && {_enemy distance2D leader _group <= VCM_DISEMBARKRANGE};
{
    private _unload = !VCM_CARGOCHNG || {_nearEnemy} || {damage _x > 0.2};
    [_x,_group,[_unload,_unload && {VCM_TURRETUNLOAD}]] call VCM_fnc_UnloadControl;
} forEach _controlled;
_group setVariable ["VCM_UnloadVehicles",_controlled,true];
[_allInVehicle,_vehicles]
