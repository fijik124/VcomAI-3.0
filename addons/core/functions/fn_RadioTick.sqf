/* Speech ownership is independent of tactical control, including player-led squads. */
private _units = allUnits + (missionNamespace getVariable ["VCM_RadioUnits",[]]);
private _owned = [];
{
    private _unit = _x;
    if (!isNull _unit && {local _unit}) then {
        private _saved = _unit getVariable "VCM_RadioProtocol";
        private _mute = Vcm_ActivateAI && {alive _unit} && {side group _unit in VCM_SIDEENABLED} &&
            {!((group _unit) getVariable ["Vcm_Disable",false])} && {!([_unit] call VCM_fnc_HumanControlled)};
        if (_mute) then {
            if (isNil "_saved") then {_unit setVariable ["VCM_RadioProtocol",_unit checkAIFeature "RADIOPROTOCOL",true]};
            _unit disableAI "RADIOPROTOCOL";
            _owned pushBack _unit;
        } else {
            if (!isNil "_saved") then {
                _unit enableAIFeature ["RADIOPROTOCOL",_saved];
                _unit setVariable ["VCM_RadioProtocol",nil,true];
            };
        };
    };
} forEach (_units arrayIntersect _units);
VCM_RadioUnits = _owned;
if (hasInterface) then {
    // Player command sentences are separate from AI RADIOPROTOCOL; leave scripted conversations alone.
    private _mute = Vcm_ActivateAI && {!isNull player} && {alive player} && {side group player in VCM_SIDEENABLED} &&
        {!((group player) getVariable ["Vcm_Disable",false])};
    if (_mute) then {
        if (isNil "VCM_SavedSentences") then {VCM_SavedSentences = sentencesEnabled};
        enableSentences false;
    } else {
        if (!isNil "VCM_SavedSentences") then {enableSentences VCM_SavedSentences; VCM_SavedSentences = nil};
    };
};
