class Equipment
{
    file = "addons\equipment\functions";
    class DropWeapons {};
    // [unitToRearm, rearmLocation] spawn VCM_fnc_ActRearm
    class ActRearm {};
    // [group] call VCM_fnc_ArmStatics;
    class ArmStatics {};
    class DeployStatic {};
    // [group, searchDistance] call VCM_fnc_EmptyStatic;
    class EmptyStatic {};
    // unit call VCM_fnc_HasMine;
    class HasMine {};
    class MineClass {};
    // [] spawn VCM_fnc_MineMonitor;
    class MineMonitor {};
    // [unit, mineArray] spawn VCM_fnc_MinePlant;
    class MinePlant {};
    // [gunner, backpackClassname, staticWeapon] call VCM_fnc_PackStatic;
    class PackStatic {};
    // group call VCM_fnc_RearmSelf;
    class RearmSelf {};
    // group call VCM_fnc_RStatics;
    class RStatics {};
    // [unit, satchelArray] spawn VCM_fnc_SatchelPlant;
    class SatchelPlant {};
};
