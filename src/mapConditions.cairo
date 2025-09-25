use heroes::models::{MapObjectRemoved, PlayerBalance, PlayerScore, MapConditionsEnum, MapConditionDescription, MapCondition};
use heroes::auxiliaryModels::{UnitIdToKillCountModel, DescToCapturedCountModel, DescToVisitedCountModel};
use heroes::gameUtils::GameUtils;
use heroes::player::Player;

use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl MapConditions of MapConditionsTrait {
    fn is_empty(self: MapCondition) -> bool {
        return self.condition1.condition_type == MapConditionsEnum::Undefined &&
               self.condition2.condition_type == MapConditionsEnum::Undefined &&
               self.condition3.condition_type == MapConditionsEnum::Undefined;
    }

    fn check(self: MapCondition, world: WorldStorage, player: ContractAddress) -> bool {
        return Self::check_condition(world, player, self.condition1) && 
            Self::check_condition(world, player, self.condition2) &&
            Self::check_condition(world, player, self.condition3);
    }

    fn check_condition(world: WorldStorage, player: ContractAddress, condition: MapConditionDescription) -> bool {
        match condition.condition_type {
            MapConditionsEnum::Undefined => true,
            MapConditionsEnum::KillBoss => Self::check_kill_unit_condition(world, player, condition.data1),
            MapConditionsEnum::Gold => Self::check_gold_condition(world, player, condition.data1),
            MapConditionsEnum::Power => Self::check_power_condition(world, player, condition.data1),
            MapConditionsEnum::KillStacksOfUnit => Self::check_kill_stacks_condition(world, player, condition.data1, condition.data2),
            MapConditionsEnum::CaptureObjects => Self::check_capture_objects_condition(world, player, condition.data1, condition.data2),
            MapConditionsEnum::VisitObjects => Self::check_visited_objects_condition(world, player, condition.data1, condition.data2),
            MapConditionsEnum::Score => Self::check_score_condition(world, player, condition.data1),
        }
    }

    fn check_kill_unit_condition(world: WorldStorage, player: ContractAddress, armyId: u32) -> bool {
        let game_id = GameUtils::get_game_id(world, player);

        let removed: MapObjectRemoved = world.read_model((game_id, armyId));

        return removed.removed == 1;
    }

    fn check_gold_condition(world: WorldStorage, player: ContractAddress, gold: u32) -> bool {
        let game_id = GameUtils::get_game_id(world, player);

        let currentBalance: PlayerBalance = world.read_model(game_id);

        return currentBalance.gold >= gold;
    }

    fn check_power_condition(world: WorldStorage, player: ContractAddress, power: u32) -> bool {
        let currentPower = Player::get_power(world, player);
            
        return currentPower >= power;
    }

    fn check_kill_stacks_condition(world: WorldStorage, player: ContractAddress, unitId: u32, count: u32) -> bool {
        let game_id = GameUtils::get_game_id(world, player);

        let currentKillCount: UnitIdToKillCountModel = world.read_model((game_id, unitId));

        return currentKillCount.count >= count;
    }

    fn check_capture_objects_condition(world: WorldStorage, player: ContractAddress, descriptionId: u32, count: u32) -> bool {
        let game_id = GameUtils::get_game_id(world, player);

        let currentCapturedCount: DescToCapturedCountModel = world.read_model((game_id, descriptionId));
            
        return currentCapturedCount.count >= count;
    }

    fn check_visited_objects_condition(world: WorldStorage, player: ContractAddress, descriptionId: u32, count: u32) -> bool {
        let game_id = GameUtils::get_game_id(world, player);

        let currentVisitedCount: DescToVisitedCountModel = world.read_model((game_id, descriptionId));
            
        return currentVisitedCount.count >= count;
    }

    fn check_score_condition(world: WorldStorage, player: ContractAddress, score: u32) -> bool {
        let game_id = GameUtils::get_game_id(world, player);

        let currentScore: PlayerScore = world.read_model(game_id);
            
        return currentScore.score >= score;
    }
} 
