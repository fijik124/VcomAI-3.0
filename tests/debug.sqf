/* Real graphical client: camera-relative labels and control lifetime in gameplay and Zeus. */
disableSerialization;
private _count = 0;
private _failures = 0;
private _assert = {
    params ["_condition","_name"];
    _count = _count + 1;
    if (!_condition) then {_failures = _failures + 1};
    diag_log format ["VCM_DEBUG_TEST_%1: %2",["FAIL","PASS"] select _condition,_name];
};
private _await = {
    params ["_condition",["_seconds",10]];
    private _deadline = diag_tickTime + _seconds;
    waitUntil {sleep 0.1; call _condition || {diag_tickTime > _deadline}};
    call _condition
};
private _ready = [{hasInterface && {!isNull player} && {!isNull findDisplay 46} &&
    {missionNamespace getVariable ["VCM_ServerReady",false]}},30] call _await;
[_ready,"test runs with an actual player display and VCOM startup"] call _assert;
if (!_ready) exitWith {diag_log format ["VCM_DEBUG_TEST_DONE: %1 checks, %2 failures",_count,_failures]; endMission "LOSER"};
// Stage checkbox edits in CBA's menu, then apply through its visible OK button.
private _debugSettings = ["VCM_Debug","VCM_DEBUGOVERLAY"];
private _savedDebugSettings = _debugSettings apply {[_x,[_x,"server"] call CBA_settings_fnc_get,[_x,"server"] call CBA_settings_fnc_priority]};
[_savedDebugSettings findIf {_x select 2 != 1} < 0,"VCOM startup leaves the debugger's mission override under CBA control"] call _assert;
{
    private _value = _x;
    [] call CBA_settings_fnc_openSettingsMenu;
    private _display = uiNamespace getVariable ["cba_settings_display",displayNull];
    (_display displayCtrl 9003) call CBA_settings_fnc_gui_sourceChanged;
    private _list = _display displayCtrl 4312;
    private _index = -1;
    for "_i" from 0 to (lbSize _list - 1) do {
        if (toLower (_list lbData _i) == "vcom edited by fijik") exitWith {_index = _i};
    };
    [_index >= 0,"CBA menu contains the VCOM category"] call _assert;
    if (_index >= 0) then {_list lbSetCurSel _index};
    {
        private _name = _x;
        private _rows = (allControls _display) select {toLower (_x getVariable ["cba_settings_setting",""]) == toLower _name};
        private _row = _rows param [0,controlNull];
        private _checkbox = _row controlsGroupCtrl 5100;
        [!isNull _checkbox && {ctrlEnabled _checkbox},_name + ": server value checkbox is editable"] call _assert;
        _checkbox cbSetChecked _value;
        (uiNamespace getVariable "cba_settings_serverTemp") setVariable [_name,[_value,[_name,"server"] call CBA_settings_fnc_priority]];
    } forEach _debugSettings;
    // CBA retains a hidden BI Cancel control with the same ID; select the visible OK.
    private _buttons = (allControls _display) select {ctrlIDC _x == 2 && {ctrlShown _x} && {ctrlEnabled _x} && {ctrlClassName _x == "RscButtonMenuOK"}};
    [count _buttons == 1,"CBA menu exposes one active Apply/OK button"] call _assert;
    if (count _buttons == 1) then {(_buttons select 0) ctrlActivate true} else {_display closeDisplay 2};
    sleep 0.3;
    {
        [([_x,"server"] call CBA_settings_fnc_get) isEqualTo _value && {(missionNamespace getVariable _x) isEqualTo _value},
            format ["%1: CBA menu applies %2 without reverting",_x,_value]] call _assert;
    } forEach _debugSettings;
} forEach [true,false,true];
{[_x select 0,_x select 1,_x select 2,"server",true] call CBA_settings_fnc_set} forEach _savedDebugSettings;
private _sentences = sentencesEnabled;
private _playerGroup = group player;
private _teammate = _playerGroup createUnit ["B_Soldier_F",[505,500,0],[],0,"NONE"];
_teammate allowDamage false;
private _features = ["PATH","TARGET","AUTOTARGET","FSM","FIREWEAPON"] apply {_teammate checkAIFeature _x};
_playerGroup setVariable ["Vcm_Disable",false];
[] call VCM_fnc_RadioTick;
[!sentencesEnabled && {!(_teammate checkAIFeature "RADIOPROTOCOL")},"player orders and AI teammate acknowledgements are muted"] call _assert;
[!([_playerGroup] call VCM_fnc_GroupEnabled) && {(_playerGroup getVariable ["VCM_RunId",[]]) isEqualTo []} &&
    {_features isEqualTo (["PATH","TARGET","AUTOTARGET","FSM","FIREWEAPON"] apply {_teammate checkAIFeature _x})},
    "speech control leaves the player in command and preserves teammate combat features"] call _assert;
private _origin = getPosATL _teammate;
private _orderTime = diag_tickTime;
_teammate commandMove [535,500,0];
private _moved = [{_teammate distance2D _origin > 0.5},5] call _await;
diag_log format ["VCM_ORDER_LATENCY: player-command=%1 seconds",diag_tickTime - _orderTime];
[_moved,"native player-squad command starts physical movement within five seconds"] call _assert;
_playerGroup setVariable ["Vcm_Disable",true];
[] call VCM_fnc_RadioTick;
[sentencesEnabled isEqualTo _sentences && {_teammate checkAIFeature "RADIOPROTOCOL"},
    "player squad opt-out restores original sentence and teammate voice settings"] call _assert;
enableSentences false;
_playerGroup setVariable ["Vcm_Disable",false]; [] call VCM_fnc_RadioTick;
_playerGroup setVariable ["Vcm_Disable",true]; [] call VCM_fnc_RadioTick;
[!sentencesEnabled,"speech release preserves mission-disabled sentences"] call _assert;
enableSentences _sentences;
deleteVehicle _teammate;
VCM_Debug = false;
VCM_DEBUGOVERLAY = true;
VCM_DebugStatusUntil = -1;
[] call VCM_fnc_DebugUI;
[isNull (uiNamespace getVariable ["VCM_DebugPanel",controlNull]) &&
    {missionNamespace getVariable ["VCM_DebugDrawID",-1] < 0},"enabled overlay draws nothing while server debugging is off"] call _assert;
VCM_Debug = true;
VCM_DEBUGINTERVAL = 0.5;
VCM_DEBUGDISTANCE = 100;
private _group = createGroup [west,true];
_group setVariable ["VCM_NOAUTOTACTICS",true];
_group setVariable ["VCM_Skilldisable",true];
for "_i" from 0 to 3 do {
    private _unit = _group createUnit ["B_Soldier_F",[2200,2000 + _i * 4,0],[],0,"NONE"];
    _unit allowDamage false;
};
_group call VCM_fnc_SquadExc;
private _camera = "camera" camCreate [2180,1980,8];
_camera cameraEffect ["internal","back"];
cameraEffectEnableHUD true;
_camera camSetTarget leader _group; _camera camCommit 0;
private _shown = [{
    private _panel = uiNamespace getVariable ["VCM_DebugPanel",controlNull];
    !isNull _panel && {ctrlShown _panel} && {ctrlParent _panel == findDisplay 46} &&
    {count (missionNamespace getVariable ["VCM_DebugVisible",[]]) == 4}
},10] call _await;
[_shown,"main debugger enables the gameplay panel and four real unit labels"] call _assert;
[(missionNamespace getVariable ["VCM_DebugCameraPosition",[0,0,0]]) distance2D player > 1000 &&
    {missionNamespace getVariable ["VCM_DebugSelectedGroup",grpNull] == _group},
    "debugger finds the squad near a scripted camera far from the player's body"] call _assert;
private _panel = uiNamespace getVariable ["VCM_DebugPanel",controlNull];
[!isNull _panel && {(ctrlPosition _panel select 2) > 0} && {(ctrlPosition _panel select 3) > 0} &&
    {ctrlText _panel find "VCOM Edited by Fijik" >= 0},"gameplay panel contains readable debugger content at a nonzero size"] call _assert;
private _draw = missionNamespace getVariable ["VCM_DebugDrawID",-1];
for "_i" from 0 to 3 do {[] call VCM_fnc_DebugUI};
[_draw >= 0 && {_draw == (missionNamespace getVariable ["VCM_DebugDrawID",-1])},"repeated updates retain one Draw3D handler"] call _assert;
VCM_SettingsReady = false;
[] call VCM_fnc_DebugUI;
[ctrlText (uiNamespace getVariable ["VCM_DebugPanel",controlNull]) find "Waiting for server settings" >= 0,
    "waiting clients see a server-settings status panel"] call _assert;
VCM_SettingsReady = true;
VCM_DebugNextUI = -1;
_camera setPos [4000,4000,8]; sleep 0.3;
[] call VCM_fnc_DebugUI;
[VCM_DebugVisible isEqualTo [] && {ctrlText (uiNamespace getVariable ["VCM_DebugPanel",controlNull]) find "Waiting for fresh AI telemetry" >= 0},
    "an empty camera area explains missing data instead of showing a blank debugger"] call _assert;
VCM_DEBUGOVERLAY = false;
[] call VCM_fnc_DebugUI;
[isNull (uiNamespace getVariable ["VCM_DebugPanel",controlNull]) && {VCM_DebugDrawID < 0} &&
    {VCM_DebugVisible isEqualTo []},"server overlay switch removes the panel, labels and drawing handler"] call _assert;
_camera cameraEffect ["terminate","back"]; camDestroy _camera;
private _logicGroup = createGroup sideLogic;
private _curator = _logicGroup createUnit ["ModuleCurator_F",[0,0,0],[],0,"NONE"];
player assignCurator _curator;
_curator addCuratorEditableObjects [units _group,true];
[{!isNull getAssignedCuratorLogic player},10] call _await;
openCuratorInterface;
private _zeus = [{!isNull findDisplay 312 && {!isNull curatorCamera}},10] call _await;
[_zeus,"native Zeus interface opens on the test client"] call _assert;
if (_zeus) then {
    curatorCamera setPos [2180,1980,15];
    curatorCamera setVectorDirAndUp [[1,1,-0.6],[0,0,1]];
    VCM_DEBUGOVERLAY = true; VCM_DebugNextUI = -1;
    private _zeusPanel = [{
        private _panel = uiNamespace getVariable ["VCM_DebugPanel",controlNull];
        !isNull _panel && {ctrlShown _panel} && {ctrlParent _panel == findDisplay 312} &&
        {count (missionNamespace getVariable ["VCM_DebugVisible",[]]) == 4}
    },10] call _await;
    [_zeusPanel,"Zeus owns a visible debugger panel and camera-local unit labels"] call _assert;
    [(VCM_DebugCameraPosition distance2D player) > 1000 && {VCM_DebugSelectedGroup == _group},
        "Zeus telemetry follows curator camera rather than the player's distant body"] call _assert;
    findDisplay 312 closeDisplay 2;
    [{isNull findDisplay 312},5] call _await;
    private _returned = [{
        private _panel = uiNamespace getVariable ["VCM_DebugPanel",controlNull];
        !isNull _panel && {ctrlParent _panel == findDisplay 46}
    },5] call _await;
    [_returned,"closing Zeus recreates the panel on the gameplay display"] call _assert;
};
VCM_Debug = false; VCM_DebugStatusUntil = -1;
VCM_DEBUGRECORD = true;
{_x setPosATL (player getPos [20 + _forEachIndex * 3,90])} forEach units _group;
["10","graphical checklist recorder test"] call VCM_fnc_ChecklistRecord;
[missionNamespace getVariable ["VCM_ChecklistActive",false],"full recorder runs while server telemetry is disabled"] call _assert;
VCM_Debug = true;
_group setVariable ["VCM_NextDebug",-1];
[_group] call VCM_fnc_DebugPublish;
private _ownerState = [_group] call VCM_fnc_DebugState;
[count (_ownerState param [6,[]]) == 4,"owner telemetry includes per-unit checklist evidence"] call _assert;
VCM_ChecklistNext = -1;
[] call VCM_fnc_ChecklistRecord;
VCM_DEBUGRECORD = false;
[] call VCM_fnc_ChecklistRecord;
[!(missionNamespace getVariable ["VCM_ChecklistActive",true]),"full recorder stops when its local checkbox is disabled"] call _assert;
VCM_Debug = false;
[] call VCM_fnc_DebugUI;
[isNull (uiNamespace getVariable ["VCM_DebugPanel",controlNull]) && {VCM_DebugDrawID < 0},
    "disabling the main debugger cleans up the panel and Draw3D handler"] call _assert;
_group setVariable ["Vcm_Disable",true];
{deleteVehicle _x} forEach units _group;
deleteGroup _group;
unassignCurator _curator; deleteVehicle _curator; deleteGroup _logicGroup;
[!VCM_DEBUGCIVLOG && {VCM_SettingSchema findIf {(_x select 0) == "VCM_DEBUGCIVLOG"} < 0},
    "civilian RPT recording defaults off and stays local"] call _assert;
private _civilGroup = createGroup [civilian,true];
private _civilian = _civilGroup createUnit ["C_man_1",player getPos [20,90],[],0,"NONE"];
private _lockedGroup = createGroup [civilian,true];
private _locked = _lockedGroup createUnit ["C_man_1",player getPos [25,90],[],0,"NONE"];
_locked setVariable ["VCM_NOCIVILIAN",true,true];
player selectWeapon (primaryWeapon player);
sleep 2;
_civilGroup addWaypoint [player getPos [160,90],0];
VCM_CIVILIANPANIC = 12;
VCM_CIVILIANFREEZE = 1;
VCM_DEBUGCIVLOG = true;
{
    VCM_CIVILIANS = _x;
    _civilian setPosATL (player getPos [20,90]);
    _locked setPosATL (player getPos [25,90]);
    private _before = time;
    private _shot = false;
    for "_attempt" from 1 to 3 do {
        player forceWeaponFire [currentMuzzle player,"Single"];
        _shot = [{(missionNamespace getVariable ["VCM_RecordLastShot",-1]) >= _before},2] call _await;
        if (_shot) exitWith {};
    };
    [_shot,format ["player Fired handler starts civilian recording with reactions %1",_x]] call _assert;
    [{scriptDone (missionNamespace getVariable ["VCM_CivilianRecording",scriptNull])},30] call _await;
} forEach [true,false];
VCM_DEBUGCIVLOG = false;
deleteVehicle _civilian; deleteVehicle _locked; deleteGroup _civilGroup; deleteGroup _lockedGroup;
diag_log format ["VCM_DEBUG_TEST_DONE: %1 checks, %2 failures",_count,_failures];
endMission (["END1","LOSER"] select (_failures > 0));
