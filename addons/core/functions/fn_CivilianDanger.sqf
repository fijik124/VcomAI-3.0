/* Only validated server gunfire reports may start a reaction on another AI owner. */
params [["_shooter",objNull,[objNull]]];
// Single-player uses owner 0. Multiplayer reports must come from the server.
if (isMultiplayer && {remoteExecutedOwner != 2}) exitWith {};
if (!Vcm_ActivateAI || {!VCM_CIVILIANS} || {isNull _shooter} || {!alive _shooter}) exitWith {};
private _radius = [_shooter,currentWeapon _shooter] call VCM_fnc_CivilianHearingRange;
private _near = _shooter nearEntities ["CAManBase",_radius];
{
    if ([_x] call VCM_fnc_CivilianEligible) then {
        _x setVariable ["VCM_CivilianThreat",[getPosATL _shooter,time + VCM_CIVILIANPANIC],true];
        [_x] call VCM_fnc_CivilianTick;
    };
} forEach _near;
