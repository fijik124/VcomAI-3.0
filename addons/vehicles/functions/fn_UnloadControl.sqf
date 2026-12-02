/* Preserve the vehicle's original dismount policy across groups and owner transfers. */
params ["_vehicle","_group",["_settings",[]]];
if (!local _vehicle) exitWith {};
private _saved = _vehicle getVariable ["VCM_UnloadControl",[]];
if (_settings isEqualTo []) exitWith {
    if (_saved isNotEqualTo [] && {(_saved select 0) isEqualTo _group}) then {
        if (getUnloadInCombat _vehicle isEqualTo (_saved select 2)) then {_vehicle setUnloadInCombat (_saved select 1)};
        _vehicle setVariable ["VCM_UnloadControl",nil,true];
    };
};
private _original = if (_saved isEqualTo []) then {getUnloadInCombat _vehicle} else {_saved select 1};
_vehicle setVariable ["VCM_UnloadControl",[_group,_original,_settings],true];
if (getUnloadInCombat _vehicle isNotEqualTo _settings) then {_vehicle setUnloadInCombat _settings};
