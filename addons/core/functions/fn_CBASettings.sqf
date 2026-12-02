if (missionNamespace getVariable ["VCM_CBARegistered", false]) exitWith {true};
diag_log format ["VCOM: Registering explicit CBA settings before runtime startup; server=%1 owner=%2",isServer,clientOwner];

private _sides = [[west, east, resistance], [west, east], [west], [east], [resistance], [resistance, west], [resistance, east]];
private _labels = ["West, East, Resistance", "West, East", "West", "East", "Resistance", "Resistance, West", "Resistance, East"];
private _enabledDefault = _sides find VCM_SIDEENABLED;
if (_enabledDefault < 0) then {_enabledDefault = _sides pushBack VCM_SIDEENABLED; _labels pushBack "Custom"};
private _artilleryDefault = _sides find VCM_ARTYSIDES;
if (_artilleryDefault < 0) then {_artilleryDefault = _sides pushBack VCM_ARTYSIDES; _labels pushBack "Custom"};

// 01 General
["Vcm_ActivateAI", "CHECKBOX", "Vcom Active",
    ["VCOM Edited by Fijik","01 General"], Vcm_ActivateAI, true] call CBA_fnc_addSetting;
["VCM_SKILLCHANGE", "CHECKBOX", "Apply Vcom skills",
    ["VCOM Edited by Fijik","01 General"], VCM_SKILLCHANGE, true] call CBA_fnc_addSetting;
["VCM_SIDEENABLED", "LIST", "Enabled sides",
    ["VCOM Edited by Fijik","01 General"], [_sides,_labels,_enabledDefault], true] call CBA_fnc_addSetting;

// 02 Doctrine and Command Points
["VCM_AUTODOCTRINE", "CHECKBOX", "AI chooses its own squad doctrine",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], missionNamespace getVariable ["VCM_AUTODOCTRINE",true], true] call CBA_fnc_addSetting;
["VCM_COMMANDPOINTS", "CHECKBOX", "Allow VCOM Eden and Zeus command points",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], missionNamespace getVariable ["VCM_COMMANDPOINTS",true], true] call CBA_fnc_addSetting;
["VCM_DOCTRINES", "CHECKBOX", "Use per-squad doctrine presets",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], missionNamespace getVariable ["VCM_DOCTRINES",true], true] call CBA_fnc_addSetting;
["VCM_POINTSECONDS", "SLIDER", "Command-point movement deadline (seconds)",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], [15,120,missionNamespace getVariable ["VCM_POINTSECONDS",45],0], true] call CBA_fnc_addSetting;
["VCM_POINTINTERVAL", "SLIDER", "Command-point replanning interval (seconds)",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], [5,90,missionNamespace getVariable ["VCM_POINTINTERVAL",20],0], true] call CBA_fnc_addSetting;
["VCM_POINTRADIUS", "SLIDER", "Default Zeus point radius (meters)",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], [5,150,missionNamespace getVariable ["VCM_POINTRADIUS",30],0], true] call CBA_fnc_addSetting;
["VCM_POINTMAXDIST", "SLIDER", "Maximum assigned point distance (meters)",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], [100,3000,missionNamespace getVariable ["VCM_POINTMAXDIST",1000],0], true] call CBA_fnc_addSetting;
["VCM_POINTSCAN", "SLIDER", "Observation/defense hold phase (seconds)",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], [5,60,missionNamespace getVariable ["VCM_POINTSCAN",12],0], true] call CBA_fnc_addSetting;
["VCM_POINTARRIVAL", "SLIDER", "Outdoor post stopping tolerance (meters)",
    ["VCOM Edited by Fijik","02 Doctrine and Command Points"], [2,5,missionNamespace getVariable ["VCM_POINTARRIVAL",5],1], true] call CBA_fnc_addSetting;

// 03 Movement and Cover
["VCM_FRMCHANGE", "CHECKBOX", "Change formation",
    ["VCOM Edited by Fijik","03 Movement and Cover"], VCM_FRMCHANGE, true] call CBA_fnc_addSetting;
["VCM_FIREMOVEMENT", "CHECKBOX", "Coordinated fire and movement",
    ["VCOM Edited by Fijik","03 Movement and Cover"], VCM_FIREMOVEMENT, true] call CBA_fnc_addSetting;
// Retain the saved CBA name while updating the runtime variable.
["VCM_ForceSpeed", "CHECKBOX", "Full speed in combat",
    ["VCOM Edited by Fijik","03 Movement and Cover"], VCM_FullSpeed, true, {VCM_FullSpeed = _this}] call CBA_fnc_addSetting;
["VCM_ADVANCEDMOVEMENT", "CHECKBOX", "Generate tactical waypoints",
    ["VCOM Edited by Fijik","03 Movement and Cover"], VCM_ADVANCEDMOVEMENT, true] call CBA_fnc_addSetting;
["VCM_COVERSEARCH", "CHECKBOX", "Prefer physical cover during team advances",
    ["VCOM Edited by Fijik","03 Movement and Cover"], VCM_COVERSEARCH, true] call CBA_fnc_addSetting;
["VCM_UNSTUCK", "CHECKBOX", "Recover stuck controlled movers",
    ["VCOM Edited by Fijik","03 Movement and Cover"], missionNamespace getVariable ["VCM_UNSTUCK",true], true] call CBA_fnc_addSetting;
["VCM_UNSTUCKRADIUS", "SLIDER", "Alternate-route radius (meters)",
    ["VCOM Edited by Fijik","03 Movement and Cover"], [2,12,missionNamespace getVariable ["VCM_UNSTUCKRADIUS",5],0], true] call CBA_fnc_addSetting;
["VCM_UNSTUCKTRIES", "SLIDER", "Maximum alternate-route attempts",
    ["VCOM Edited by Fijik","03 Movement and Cover"], [0,6,missionNamespace getVariable ["VCM_UNSTUCKTRIES",3],0], true] call CBA_fnc_addSetting;
["VCM_UNSTUCKSECONDS", "SLIDER", "Seconds without movement before recovery",
    ["VCOM Edited by Fijik","03 Movement and Cover"], [2,15,missionNamespace getVariable ["VCM_UNSTUCKSECONDS",4],0], true] call CBA_fnc_addSetting;
["VCM_BOUNDLENGTH", "SLIDER", "Team advance distance (meters)",
    ["VCOM Edited by Fijik","03 Movement and Cover"], [10,40,VCM_BOUNDLENGTH,0], true] call CBA_fnc_addSetting;
["VCM_BOUNDSECONDS", "SLIDER", "Team advance time limit (seconds)",
    ["VCOM Edited by Fijik","03 Movement and Cover"], [5,60,VCM_BOUNDSECONDS,0], true] call CBA_fnc_addSetting;

// 04 Counter-Flanking
["VCM_COUNTERFLANK", "CHECKBOX", "React to remembered flank threats",
    ["VCOM Edited by Fijik","04 Counter-Flanking"], missionNamespace getVariable ["VCM_COUNTERFLANK",true], true] call CBA_fnc_addSetting;
["VCM_FLANKANGLE", "SLIDER", "Counter-flank bearing change (degrees)",
    ["VCOM Edited by Fijik","04 Counter-Flanking"], [30,120,missionNamespace getVariable ["VCM_FLANKANGLE",60],0], true] call CBA_fnc_addSetting;
["VCM_FLANKRANGE", "SLIDER", "Counter-flank contact range (meters)",
    ["VCOM Edited by Fijik","04 Counter-Flanking"], [80,500,missionNamespace getVariable ["VCM_FLANKRANGE",250],0], true] call CBA_fnc_addSetting;
["VCM_FLANKCOOLDOWN", "SLIDER", "Counter-flank cooldown (seconds)",
    ["VCOM Edited by Fijik","04 Counter-Flanking"], [15,180,missionNamespace getVariable ["VCM_FLANKCOOLDOWN",45],0], true] call CBA_fnc_addSetting;
["VCM_FLANKSTEP", "SLIDER", "Counter-flank reposition radius (meters)",
    ["VCOM Edited by Fijik","04 Counter-Flanking"], [5,30,missionNamespace getVariable ["VCM_FLANKSTEP",15],0], true] call CBA_fnc_addSetting;

// 05 Reconnaissance
["VCM_RECON", "CHECKBOX", "Recon observation and radio reports",
    ["VCOM Edited by Fijik","05 Reconnaissance"], missionNamespace getVariable ["VCM_RECON",true], true] call CBA_fnc_addSetting;
["VCM_HEARINGDISTANCE", "SLIDER", "Gunfire hearing distance",
    ["VCOM Edited by Fijik","05 Reconnaissance"], [0,10000,VCM_HEARINGDISTANCE,0], true] call CBA_fnc_addSetting;
["VCM_RECONSTANDOFF", "SLIDER", "Recon preferred standoff (meters)",
    ["VCOM Edited by Fijik","05 Reconnaissance"], [100,500,missionNamespace getVariable ["VCM_RECONSTANDOFF",200],0], true] call CBA_fnc_addSetting;
["VCM_REPORTRANGE", "SLIDER", "Recon radio report range (meters)",
    ["VCOM Edited by Fijik","05 Reconnaissance"], [100,3000,missionNamespace getVariable ["VCM_REPORTRANGE",1000],0], true] call CBA_fnc_addSetting;
["VCM_RECONREPORT", "SLIDER", "Recon report interval (seconds)",
    ["VCOM Edited by Fijik","05 Reconnaissance"], [10,90,missionNamespace getVariable ["VCM_RECONREPORT",30],0], true] call CBA_fnc_addSetting;

// 06 Night Combat
["VCM_NIGHTFLARES", "CHECKBOX", "Allow carried hand flares at night",
    ["VCOM Edited by Fijik","06 Night Combat"], missionNamespace getVariable ["VCM_NIGHTFLARES",true], true] call CBA_fnc_addSetting;
["VCM_NIGHTFLASHLIGHTS", "CHECKBOX", "Allow night flashlights for troops without NVG",
    ["VCOM Edited by Fijik","06 Night Combat"], missionNamespace getVariable ["VCM_NIGHTFLASHLIGHTS",true], true] call CBA_fnc_addSetting;
["VCM_NIGHTDISCIPLINE", "CHECKBOX", "Manage AI night attachment discipline",
    ["VCOM Edited by Fijik","06 Night Combat"], missionNamespace getVariable ["VCM_NIGHTDISCIPLINE",true], true] call CBA_fnc_addSetting;
["VCM_FLARECOOLDOWN", "SLIDER", "Hand-flare cooldown (seconds)",
    ["VCOM Edited by Fijik","06 Night Combat"], [30,300,missionNamespace getVariable ["VCM_FLARECOOLDOWN",90],0], true] call CBA_fnc_addSetting;

// 07 Defense and Withdrawal
["VCM_DEFENSE", "CHECKBOX", "Plan defensive and fallback positions",
    ["VCOM Edited by Fijik","07 Defense and Withdrawal"], missionNamespace getVariable ["VCM_DEFENSE",true], true] call CBA_fnc_addSetting;
["VCM_TACTICALRETREAT", "CHECKBOX", "Tactical withdrawal",
    ["VCOM Edited by Fijik","07 Defense and Withdrawal"], VCM_TACTICALRETREAT, true] call CBA_fnc_addSetting;
["VCM_RETREATLOSS", "SLIDER", "Retreat casualty fraction",
    ["VCOM Edited by Fijik","07 Defense and Withdrawal"], [0.1,0.9,missionNamespace getVariable ["VCM_RETREATLOSS",0.4],2], true] call CBA_fnc_addSetting;
["VCM_RETREATSUPPRESSION", "SLIDER", "Retreat suppression threshold",
    ["VCOM Edited by Fijik","07 Defense and Withdrawal"], [0.3,1,missionNamespace getVariable ["VCM_RETREATSUPPRESSION",0.65],2], true] call CBA_fnc_addSetting;
["VCM_RETREATCOOLDOWN", "SLIDER", "Withdrawal cooldown (seconds)",
    ["VCOM Edited by Fijik","07 Defense and Withdrawal"], [20,300,missionNamespace getVariable ["VCM_RETREATCOOLDOWN",90],0], true] call CBA_fnc_addSetting;
["VCM_RETREATSECONDS", "SLIDER", "Withdrawal phase deadline (seconds)",
    ["VCOM Edited by Fijik","07 Defense and Withdrawal"], [10,90,missionNamespace getVariable ["VCM_RETREATSECONDS",25],0], true] call CBA_fnc_addSetting;

// 08 Building Clearing
["VCM_BUILDINGCLEARING", "CHECKBOX", "Building entry and support teams",
    ["VCOM Edited by Fijik","08 Building Clearing"], VCM_BUILDINGCLEARING, true] call CBA_fnc_addSetting;
["VCM_CQBSECTORS", "CHECKBOX", "Queued building entry and room progression",
    ["VCOM Edited by Fijik","08 Building Clearing"], missionNamespace getVariable ["VCM_CQBSECTORS",true], true] call CBA_fnc_addSetting;
["VCM_FULLCLEAR", "CHECKBOX", "Search all mapped rooms and floors",
    ["VCOM Edited by Fijik","08 Building Clearing"], missionNamespace getVariable ["VCM_FULLCLEAR",true], true] call CBA_fnc_addSetting;
["VCM_CQBSECONDS", "SLIDER", "Building movement phase deadline (seconds)",
    ["VCOM Edited by Fijik","08 Building Clearing"], [10,90,missionNamespace getVariable ["VCM_CQBSECONDS",35],0], true] call CBA_fnc_addSetting;
["VCM_CQBNODES", "SLIDER", "Maximum cached building search points",
    ["VCOM Edited by Fijik","08 Building Clearing"], [64,384,missionNamespace getVariable ["VCM_CQBNODES",256],0], true] call CBA_fnc_addSetting;
["VCM_CQBROOMS", "SLIDER", "Maximum rooms per search (reports partial at limit)",
    ["VCOM Edited by Fijik","08 Building Clearing"], [2,96,missionNamespace getVariable ["VCM_CQBROOMS",32],0], true] call CBA_fnc_addSetting;
["VCM_CQBSCAN", "SLIDER", "Room observation time (seconds)",
    ["VCOM Edited by Fijik","08 Building Clearing"], [1,6,missionNamespace getVariable ["VCM_CQBSCAN",2],1], true] call CBA_fnc_addSetting;
["VCM_CQBTIME", "SLIDER", "Total room-search deadline (seconds)",
    ["VCOM Edited by Fijik","08 Building Clearing"], [60,900,missionNamespace getVariable ["VCM_CQBTIME",300],0], true] call CBA_fnc_addSetting;

// 09 Fire and Grenade Safety
["VCM_NOGRENADESINDOORS", "CHECKBOX", "No grenade throws inside barracks",
    ["VCOM Edited by Fijik","09 Fire and Grenade Safety"], VCM_NOGRENADESINDOORS, true] call CBA_fnc_addSetting;
["VCM_GRENADESAFETY", "CHECKBOX", "Outdoor grenade trajectory and blast safety",
    ["VCOM Edited by Fijik","09 Fire and Grenade Safety"], missionNamespace getVariable ["VCM_GRENADESAFETY",true], true] call CBA_fnc_addSetting;
["VCM_WALLCHECK", "CHECKBOX", "Prevent firing through walls",
    ["VCOM Edited by Fijik","09 Fire and Grenade Safety"], VCM_WALLCHECK, true] call CBA_fnc_addSetting;
["VCM_GRENADEFRIENDLY", "SLIDER", "Minimum grenade clearance from non-hostiles (meters)",
    ["VCOM Edited by Fijik","09 Fire and Grenade Safety"], [5,40,missionNamespace getVariable ["VCM_GRENADEFRIENDLY",15],0], true] call CBA_fnc_addSetting;

// 10 Tactical Danger Memory
["VCM_DANGERMEMORY", "CHECKBOX", "Remember recent tactical danger",
    ["VCOM Edited by Fijik","10 Tactical Danger Memory"], missionNamespace getVariable ["VCM_DANGERMEMORY",true], true] call CBA_fnc_addSetting;
["VCM_DANGERMAX", "SLIDER", "Maximum danger records per squad",
    ["VCOM Edited by Fijik","10 Tactical Danger Memory"], [4,48,missionNamespace getVariable ["VCM_DANGERMAX",24],0], true] call CBA_fnc_addSetting;
["VCM_DANGERRADIUS", "SLIDER", "Tactical danger influence radius (meters)",
    ["VCOM Edited by Fijik","10 Tactical Danger Memory"], [5,60,missionNamespace getVariable ["VCM_DANGERRADIUS",25],0], true] call CBA_fnc_addSetting;
["VCM_DANGERTIME", "SLIDER", "Tactical danger memory lifetime (seconds)",
    ["VCOM Edited by Fijik","10 Tactical Danger Memory"], [30,900,missionNamespace getVariable ["VCM_DANGERTIME",300],0], true] call CBA_fnc_addSetting;

// 11 Smoke Cover
["VCM_SMOKECOVER", "CHECKBOX", "Smoke cover for retreat and rescue",
    ["VCOM Edited by Fijik","11 Smoke Cover"], missionNamespace getVariable ["VCM_SMOKECOVER",true], true] call CBA_fnc_addSetting;
["VCM_SMOKECOOLDOWN", "SLIDER", "Smoke-cover cooldown (seconds)",
    ["VCOM Edited by Fijik","11 Smoke Cover"], [10,180,missionNamespace getVariable ["VCM_SMOKECOOLDOWN",45],0], true] call CBA_fnc_addSetting;

// 12 Squad Coordination and Reinforcements
["VCM_MULTISQUAD", "CHECKBOX", "Coordinate assault support and flank squads",
    ["VCOM Edited by Fijik","12 Squad Coordination and Reinforcements"], missionNamespace getVariable ["VCM_MULTISQUAD",true], true] call CBA_fnc_addSetting;
["VCM_CROSSOWNER_SUPPORT", "CHECKBOX", "Reinforcements across headless clients",
    ["VCOM Edited by Fijik","12 Squad Coordination and Reinforcements"], VCM_CROSSOWNER_SUPPORT, true] call CBA_fnc_addSetting;
["VCM_REACTIVESUPPRESSION", "CHECKBOX", "Support pressured squadmates",
    ["VCOM Edited by Fijik","12 Squad Coordination and Reinforcements"], VCM_REACTIVESUPPRESSION, true] call CBA_fnc_addSetting;
["VCM_COORDCOOLDOWN", "SLIDER", "Multi-squad coordination cooldown (seconds)",
    ["VCOM Edited by Fijik","12 Squad Coordination and Reinforcements"], [15,180,missionNamespace getVariable ["VCM_COORDCOOLDOWN",45],0], true] call CBA_fnc_addSetting;
["VCM_COORDRANGE", "SLIDER", "Multi-squad coordination range (meters)",
    ["VCOM Edited by Fijik","12 Squad Coordination and Reinforcements"], [100,1500,missionNamespace getVariable ["VCM_COORDRANGE",500],0], true] call CBA_fnc_addSetting;
["VCM_WARNDELAY", "SLIDER", "Reinforcement delay",
    ["VCOM Edited by Fijik","12 Squad Coordination and Reinforcements"], [0,10000,VCM_WARNDELAY,0], true] call CBA_fnc_addSetting;
["VCM_WARNDIST", "SLIDER", "Reinforcement range",
    ["VCOM Edited by Fijik","12 Squad Coordination and Reinforcements"], [0,10000,VCM_WARNDIST,0], true] call CBA_fnc_addSetting;

// 13 Anti-Tank and Artillery
["VCM_ARTYENABLE", "CHECKBOX", "AI artillery",
    ["VCOM Edited by Fijik","13 Anti-Tank and Artillery"], VCM_ARTYENABLE, true] call CBA_fnc_addSetting;
["VCM_ATCOORD", "CHECKBOX", "Coordinate anti-tank firing",
    ["VCOM Edited by Fijik","13 Anti-Tank and Artillery"], missionNamespace getVariable ["VCM_ATCOORD",true], true] call CBA_fnc_addSetting;
["VCM_ATLEASE", "SLIDER", "Anti-tank target reservation (seconds)",
    ["VCOM Edited by Fijik","13 Anti-Tank and Artillery"], [5,60,missionNamespace getVariable ["VCM_ATLEASE",20],0], true] call CBA_fnc_addSetting;
["VCM_ARTYDELAY", "SLIDER", "Artillery request delay",
    ["VCOM Edited by Fijik","13 Anti-Tank and Artillery"], [0,5000,VCM_ARTYDELAY,0], true] call CBA_fnc_addSetting;
["VCM_ARTYSIDES", "LIST", "Artillery sides",
    ["VCOM Edited by Fijik","13 Anti-Tank and Artillery"], [_sides,_labels,_artilleryDefault], true] call CBA_fnc_addSetting;
["VCM_ATRANGE", "SLIDER", "Maximum coordinated anti-tank range (meters)",
    ["VCOM Edited by Fijik","13 Anti-Tank and Artillery"], [100,1000,missionNamespace getVariable ["VCM_ATRANGE",500],0], true] call CBA_fnc_addSetting;

// 14 Vehicles and Convoys
["VCM_TURRETUNLOAD", "CHECKBOX", "Allow turret crew dismounting",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], VCM_TURRETUNLOAD, true] call CBA_fnc_addSetting;
["VCM_CONVOY", "CHECKBOX", "Convoy spacing and pedestrian protection",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], missionNamespace getVariable ["VCM_CONVOY",true], true] call CBA_fnc_addSetting;
["VCM_COMBINEDARMS", "CHECKBOX", "Infantry and ground vehicle coordination",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], VCM_COMBINEDARMS, true] call CBA_fnc_addSetting;
["VCM_CROSSOWNER_ESCORT", "CHECKBOX", "Infantry vehicle cooperation across owners",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], missionNamespace getVariable ["VCM_CROSSOWNER_ESCORT",true], true] call CBA_fnc_addSetting;
["VCM_CARGOCHNG", "CHECKBOX", "Manage combat dismounting",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], VCM_CARGOCHNG, true] call CBA_fnc_addSetting;
["VCM_ClassSteal", "CHECKBOX", "Require crew and pilots",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], VCM_ClassSteal, true] call CBA_fnc_addSetting;
["VCM_StealVeh", "CHECKBOX", "Use empty vehicles",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], VCM_StealVeh, true] call CBA_fnc_addSetting;
["VCM_CONVOYSPEED", "SLIDER", "Convoy speed cap (km/h)",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], [10,90,missionNamespace getVariable ["VCM_CONVOYSPEED",45],0], true] call CBA_fnc_addSetting;
["VCM_CONVOYGAP", "SLIDER", "Convoy vehicle spacing (meters)",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], [10,80,missionNamespace getVariable ["VCM_CONVOYGAP",25],0], true] call CBA_fnc_addSetting;
["VCM_DISEMBARKRANGE", "SLIDER", "Dismount distance",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], [50,1000,VCM_DISEMBARKRANGE,0], true] call CBA_fnc_addSetting;
["VCM_AIDISTANCEVEHPATH", "SLIDER", "Vehicle search distance",
    ["VCOM Edited by Fijik","14 Vehicles and Convoys"], [0,1000,VCM_AIDISTANCEVEHPATH,0], true] call CBA_fnc_addSetting;

// 15 Equipment and Resupply
["VCM_MINECHANCE", "SLIDER", "Mine placement chance",
    ["VCOM Edited by Fijik","15 Equipment and Resupply"], [0,100,VCM_MINECHANCE,0], true] call CBA_fnc_addSetting;
["VCM_AIMagLimit", "SLIDER", "Rearm magazine threshold",
    ["VCOM Edited by Fijik","15 Equipment and Resupply"], [2,10,VCM_AIMagLimit,0], true] call CBA_fnc_addSetting;
["VCM_STATICARMT", "SLIDER", "Static weapon occupation time",
    ["VCOM Edited by Fijik","15 Equipment and Resupply"], [0,10000,VCM_STATICARMT,0], true] call CBA_fnc_addSetting;

// 16 Casualty Evacuation
["VCM_CASEVAC", "CHECKBOX", "Evacuate AI casualties toward cover (ACE Medical)",
    ["VCOM Edited by Fijik","16 Casualty Evacuation"], missionNamespace getVariable ["VCM_CASEVAC",false], true] call CBA_fnc_addSetting;
["VCM_EVACRANGE", "SLIDER", "Maximum casualty approach distance (meters)",
    ["VCOM Edited by Fijik","16 Casualty Evacuation"], [10,100,missionNamespace getVariable ["VCM_EVACRANGE",40],0], true] call CBA_fnc_addSetting;
["VCM_EVACDISTANCE", "SLIDER", "Maximum casualty evacuation distance (meters)",
    ["VCOM Edited by Fijik","16 Casualty Evacuation"], [5,30,missionNamespace getVariable ["VCM_EVACDISTANCE",15],0], true] call CBA_fnc_addSetting;

// 17 Performance
["VCM_ADAPTIVEBUDGET", "CHECKBOX", "Adaptive planning budget",
    ["VCOM Edited by Fijik","17 Performance"], missionNamespace getVariable ["VCM_ADAPTIVEBUDGET",true], true] call CBA_fnc_addSetting;
["VCM_NEARTICK", "SLIDER", "Active tactical planning interval (seconds)",
    ["VCOM Edited by Fijik","17 Performance"], [1,5,missionNamespace getVariable ["VCM_NEARTICK",2],1], true] call CBA_fnc_addSetting;
["VCM_FARTICK", "SLIDER", "Distant idle planning interval (seconds)",
    ["VCOM Edited by Fijik","17 Performance"], [5,30,missionNamespace getVariable ["VCM_FARTICK",12],0], true] call CBA_fnc_addSetting;
["VCM_ACTIVEDISTANCE", "SLIDER", "Player activity radius (meters)",
    ["VCOM Edited by Fijik","17 Performance"], [100,2500,missionNamespace getVariable ["VCM_ACTIVEDISTANCE",800],0], true] call CBA_fnc_addSetting;
["VCM_BUDGETMS", "SLIDER", "Soft planning budget per owner/frame (milliseconds)",
    ["VCOM Edited by Fijik","17 Performance"], [0.5,10,missionNamespace getVariable ["VCM_BUDGETMS",3],1], true] call CBA_fnc_addSetting;

// 18 Debugger and Telemetry
["VCM_DEBUGPLANS", "CHECKBOX", "Debugger: show intended goals and CQB routes",
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], missionNamespace getVariable ["VCM_DEBUGPLANS",true], false] call CBA_fnc_addSetting;
["VCM_DEBUGOVERLAY", "CHECKBOX", ["Debugger: show panel and 3D overlay","Server-controlled panel, labels and routes in gameplay and Zeus. Also enable AI debugger and telemetry on the Server tab. Saved client preferences cannot turn this off."],
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], missionNamespace getVariable ["VCM_DEBUGOVERLAY",true], true, {
        if (hasInterface) then {
            private _previous = missionNamespace getVariable ["VCM_DebugPreviousOverlay",_this];
            VCM_DebugPreviousOverlay = _this;
            if (_this && {!_previous} && {missionNamespace getVariable ["VCM_DebugUIReady",false]}) then {
                VCM_DebugStatusUntil = diag_tickTime + 8;
            };
            VCM_DebugNextUI = -1;
            [] call VCM_fnc_DebugUI;
        };
    }] call CBA_fnc_addSetting;
["VCM_DEBUGROOMS", "CHECKBOX", "Debugger: show room coverage and door state",
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], missionNamespace getVariable ["VCM_DEBUGROOMS",true], false] call CBA_fnc_addSetting;
["VCM_Debug", "CHECKBOX", ["Enable AI debugger and telemetry","Server operator: log in as admin and use the Server tab to switch telemetry on or off during the mission. The server controls both telemetry and panel visibility for all players, including later joiners."],
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], VCM_Debug, true, {
        if (hasInterface) then {
            VCM_DebugNextUI = -1;
            [] call VCM_fnc_DebugUI;
        };
    }] call CBA_fnc_addSetting;
["VCM_DEBUGCIVLOG", "CHECKBOX", "Record civilian checklist to client RPT",
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], missionNamespace getVariable ["VCM_DEBUGCIVLOG",false], false] call CBA_fnc_addSetting;
["VCM_DEBUGRECORD", "CHECKBOX", "Record full checklist to client RPT",
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], missionNamespace getVariable ["VCM_DEBUGRECORD",false], false] call CBA_fnc_addSetting;
["VCM_DEBUGHISTORY", "SLIDER", "Debug history records per group",
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], [5,100,missionNamespace getVariable ["VCM_DEBUGHISTORY",30],0], true] call CBA_fnc_addSetting;
["VCM_DEBUGINTERVAL", "SLIDER", "Debug telemetry interval (seconds)",
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], [0.5,5,missionNamespace getVariable ["VCM_DEBUGINTERVAL",2],1], true] call CBA_fnc_addSetting;
["VCM_DEBUGDISTANCE", "SLIDER", "Debugger: draw distance (meters)",
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], [50,2000,missionNamespace getVariable ["VCM_DEBUGDISTANCE",500],0], false] call CBA_fnc_addSetting;
["VCM_DEBUGUNITS", "SLIDER", "Debugger: maximum visible unit labels",
    ["VCOM Edited by Fijik","18 Debugger and Telemetry"], [8,128,missionNamespace getVariable ["VCM_DEBUGUNITS",48],0], false] call CBA_fnc_addSetting;

// 19 Civilian Reactions
["VCM_CIVILIANS", "CHECKBOX", "Civilian flight and prone freezing",
    ["VCOM Edited by Fijik","19 Civilian Reactions"], missionNamespace getVariable ["VCM_CIVILIANS",true], true] call CBA_fnc_addSetting;
["VCM_CIVILIANFREEZE", "SLIDER", "Chance of initial prone freeze",
    ["VCOM Edited by Fijik","19 Civilian Reactions"], [0,1,missionNamespace getVariable ["VCM_CIVILIANFREEZE",0.25],2], true] call CBA_fnc_addSetting;
["VCM_CIVILIANPANIC", "SLIDER", "Civilian calm-down delay after gunfire (seconds)",
    ["VCOM Edited by Fijik","19 Civilian Reactions"], [10,120,missionNamespace getVariable ["VCM_CIVILIANPANIC",30],0], true] call CBA_fnc_addSetting;
["VCM_CIVILIANESCAPE", "SLIDER", "Civilian escape distance per move (meters)",
    ["VCOM Edited by Fijik","19 Civilian Reactions"], [15,100,missionNamespace getVariable ["VCM_CIVILIANESCAPE",45],0], true] call CBA_fnc_addSetting;
["VCM_CIVILIANRANGE", "SLIDER", "Civilian gunfire hearing range (meters)",
    ["VCOM Edited by Fijik","19 Civilian Reactions"], [25,400,missionNamespace getVariable ["VCM_CIVILIANRANGE",150],0], true] call CBA_fnc_addSetting;

// 20 Surrender
["VCM_SURRENDER", "CHECKBOX", "Allow broken AI squads to surrender",
    ["VCOM Edited by Fijik","20 Surrender"], missionNamespace getVariable ["VCM_SURRENDER",true], true] call CBA_fnc_addSetting;
["VCM_SURRENDERDROP", "CHECKBOX", "Drop equipped firearms when surrendering",
    ["VCOM Edited by Fijik","20 Surrender"], missionNamespace getVariable ["VCM_SURRENDERDROP",true], true] call CBA_fnc_addSetting;
["VCM_SURRENDERRANGE", "SLIDER", "Maximum remembered enemy range for surrender (meters)",
    ["VCOM Edited by Fijik","20 Surrender"], [10,150,missionNamespace getVariable ["VCM_SURRENDERRANGE",60],0], true] call CBA_fnc_addSetting;
["VCM_SURRENDERLOSS", "SLIDER", "Surrender casualty fraction",
    ["VCOM Edited by Fijik","20 Surrender"], [0.4,0.95,missionNamespace getVariable ["VCM_SURRENDERLOSS",0.6],2], true] call CBA_fnc_addSetting;
["VCM_SURRENDERCHANCE", "SLIDER", "Surrender chance per morale check",
    ["VCOM Edited by Fijik","20 Surrender"], [0,1,missionNamespace getVariable ["VCM_SURRENDERCHANCE",0.35],2], true] call CBA_fnc_addSetting;
["VCM_SURRENDERSUPPRESSION", "SLIDER", "Surrender suppression threshold",
    ["VCOM Edited by Fijik","20 Surrender"], [0.5,1,missionNamespace getVariable ["VCM_SURRENDERSUPPRESSION",0.85],2], true] call CBA_fnc_addSetting;

private _debugType = (cba_settings_default getVariable ["VCM_Debug",[]]) param [2,"UNREGISTERED"];
private _civilianLogType = (cba_settings_default getVariable ["VCM_DEBUGCIVLOG",[]]) param [2,"UNREGISTERED"];
private _recordType = (cba_settings_default getVariable ["VCM_DEBUGRECORD",[]]) param [2,"UNREGISTERED"];
VCM_CBARegistered = _debugType == "CHECKBOX" && {_civilianLogType == "CHECKBOX"} && {_recordType == "CHECKBOX"};
diag_log format ["VCOM: CBA checkbox types server=%1 owner=%2 VCM_Debug=%3 VCM_DEBUGCIVLOG=%4 VCM_DEBUGRECORD=%5 registered=%6",
    isServer,clientOwner,_debugType,_civilianLogType,_recordType,VCM_CBARegistered];
if (!VCM_CBARegistered) then {diag_log "VCOM ERROR: Debugger checkbox registration failed; AI startup cancelled."};
VCM_CBARegistered
