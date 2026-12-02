class VCOM
{
	tag = "VCM";

	class FSM
	{
		file = "Vcom\FSMS";

		// group spawn VCM_fnc_SQUADBEH
		class SQUADBEH
		{
			ext = ".fsm";
		};
	};

	class Functions
	{
		file = "Vcom\Functions\VCM_Functions";
		class InitSettings { preInit = 1; };
		class CivilianEligible {};
		class CivilianDanger {};
		class CivilianHearingRange {};
		class RecordCivilianShot {};
		class CivilianTick {};
		class CivilianRelease {};
		class SurrenderPlan {};
		class Surrender {};
		class SurrenderTick {};
		class SurrenderRelease {};
		class DropWeapons {};
		class Doctrine {};
		class AutoDoctrine {};
		class Autonomy {};
		class DoctrineRelease {};
		class CommandTick {};
		class CommanderRequest {};
		class CommanderOrder {};
		class ZeusModule {};
		class CuratorUI {};
		class DangerRemember {};
		class DangerPenalty {};
		class DefensivePosition {};
		class CounterFlankPlan {};
		class ObjectivePlan {};
		class ObjectiveTask {};
		class ObjectiveValid {};
		class ReconRelease {};
		class ReconReport {};
		class ReconPublish {};
		class NightTick {};
		class NightRelease {};
		class RestoreNight {};
		class DebugTrace {};
		class DebugDecision {};
		class DebugState {};
		class DebugPublish {};
		class DebugUI {};
		class ChecklistRecord {};
		class DebugPanel {};
		class PlanBudget {};
		class RecoveryPosition {};
		class ReturnMagazines {};
		class ThrowSafe {};
		class SmokeCover {};
		class OpenNearDoors {};
		class TaskOperation {};
		class ReleaseUnitState {};
		class EvacPlan {};
		class Evacuate {};
		class EvacAttach {};
		class EvacRelease {};
		class VehicleFrontClear {};
		class ConvoyRelease {};
		class ConvoyTick {};
		class FeatureSettings {};
		class CQBDoors {};
		class CQBFloor {};
		class CQBLink {};
		class CQBLayout {};
		class CQBRoute {};
		class CQBMove {};
		class CQBRoomAt {};
		class CQBRelease {};
		class ClearRooms {};
		class CoordReady {};
		class CoordRelease {};
		class CoordRequest {};
		class TeamAssign {};
		class ATAssign {};
		class ATLaneClear {};
		class VehicleAssist {};
		class InfantryAssist {};
		class GroupEnabled {};
		class HumanControlled {};
		class ActionValid {};
		class MoveTo {};
		class BindUnits {};
		class CleanupGroup {};
		class RestoreCombat {};
		class AddWaypoint {};
		class ClearWaypoints {};
		class SettingsSnapshot {};
		class ApplySettings {};
		class ValidateSettings {};
		class RequestSettings {};
		class HearingRelay {};
		class PlayAnimation {};
		class ContactPosition {};
		class ArtilleryAmmo {};
		class ArtillerySafe {};
		class DeployStatic {};
		class MineClass {};
		class FireMoveReady {};
		class BoundUnitReady {};
		class FireMovePlan {};
		class FireLaneClear {};
		class BoundPosition {};
		class CoverProtection {};
		class PhysicalFireLane {};
		class InsideBarracks {};
		class RestoreSafety {};
		class SafetyTick {};
		class FiredSafety {};
		class SupportRequest {};
		class SupportAssign {};
		class ArtilleryFire {};
		class TacticalReady {};
		class TacticalUnits {};
		class TacticalValid {};
		class ReleaseTacticalUnit {};
		class EndTactical {};
		class TacticalSupport {};
		class RunTactical {};
		class RetreatPlan {};
		class RetreatPosition {};
		class Retreat {};
		class TacticalTick {};
		class ClearBuildingPlan {};
		class CombinedArmsPlan {};
		class CombinedArms {};
		class AttackControl {};
		class MovementControl {};
		class KnownContacts {};
		class CanFollow {};
		class IssueMove {};
		class BoundSupport {};
		class ReleaseBoundUnit {};
		class EndFireMove {};
		class FireMove {};

		// [unitToRearm, rearmLocation] spawn VCM_fnc_ActRearm
		class ActRearm {};

		// [group] call VCM_fnc_ArmStatics;
		class ArmStatics {};

		// [callGroup, enemyGroup] call VCM_fnc_ArtyCall;
		class ArtyCall {};

		// group call VCM_fnc_ArtyManage;
		class ArtyManage {};

		// [entity, unit] call VCM_fnc_BoxNrst;
		class BoxNrst {};

		// unit call VCM_fnc_CheckArty;
		class CheckArty {};

		// [string] call VCM_fnc_Classname;
		class Classname {};

		// [group, enemy] call VCM_fnc_ClearBuilding;
		class ClearBuilding {};

		// unit call VCM_fnc_ClstEmy;
		class ClstEmy {};

		// [list, object, order, script] call VCM_fnc_ClstObj;
		class ClstObj {};

		// [unit, killer] call VCM_fnc_ClstWarn;
		class ClstWarn {};

		// [group, searchDistance] call VCM_fnc_EmptyStatic;
		class EmptyStatic {};

		// unit call VCM_fnc_EnemyArray;
		class EnemyArray {};

		// [groupLeader, moveDistance] call VCM_fnc_FindCover;
		class FindCover {};

		// [groupLeader] spawn VCM_fnc_FlankMove;
		class FlankMove {};

		// [groupLeader, moveDistance] call VCM_fnc_ForceMove;
		class ForceMove {};

		// unit call VCM_fnc_FriendlyArray;
		class FriendlyArray {};

		// unit call VCM_fnc_FrmChnge;
		class FrmChnge {};

		// group spawn VCM_fnc_Garrison;
		class Garrison {};

		// group call VCM_fnc_GarrisonLight;
		class GarrisonLight {};

		// unit call VCM_fnc_HasMine;
		class HasMine {};

		// [unit, weapon, muzzle, mode, ammo, magazine, bullet, gunner] call VCM_fnc_HearingAids;
		class HearingAids {};

		// [object, searchRadius, precision, sortingOrder] call VCM_fnc_Heights;
		class Heights {};

		// [] call VCM_fnc_IRCHECK;
		class IRCHECK {};

		// [array, unitToReveal, revealAmount] call VCM_fnc_KnowAbout;
		class KnowAbout {};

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

		// group call VCM_fnc_SquadExc;
		class SquadExc {};

		// group call VCM_fnc_WyptChk;
		class WyptChk {};

		//group call VCM_fnc_VehicleCommandeer;
		class vehiclecommandeer {};

		//group call VCM_fnc_VehicleCheck;
		class VehicleCheck {};

		//group call VCM_fnc_VehicleMove;
		class VehicleMove {};

		//group call VCM_fnc_IsTransport;
		class IsTransport {};

		//[_pos,_dist,_params] call VCM_fnc_isFlatEmpty;
		class isFlatEmpty {};

		//[] call VCM_fnc_CBASettings;
		class CBASettings {};
	};

};
