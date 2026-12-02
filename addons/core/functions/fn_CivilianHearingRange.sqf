params ["_shooter","_weapon"];
private _muzzle = (_shooter weaponAccessories _weapon) param [0,""];
if (_muzzle != "" && {getNumber (configFile >> "CfgWeapons" >> _muzzle >> "ItemInfo" >> "AmmoCoef" >> "audibleFire") < 1}) exitWith {VCM_CIVILIANRANGE * 0.25};
VCM_CIVILIANRANGE
