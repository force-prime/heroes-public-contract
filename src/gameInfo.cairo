use heroes::auxiliaryModels::{UnitIdToKillCountModel, DescToCapturedCountModel, DescToVisitedCountModel};
use heroes::army::Army;
use heroes::gameUtils::GameUtils;
use heroes::models::{MapObjectData, MapObjectVisited};

use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};


#[generate_trait]
pub impl GameInfo of GameInfoTraits {
    fn notify_battle_win(ref world: WorldStorage, player: ContractAddress, enemyArmy: Army) {
        let game_id = GameUtils::get_game_id(world, player);

        let unitId = *enemyArmy.units.at(0).id;
        let mut killCount: UnitIdToKillCountModel = world.read_model((game_id, unitId));
        killCount.count = killCount.count + 1;
        world.write_model(@killCount);
    }

    fn notify_object_captured(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut capturedCount: DescToCapturedCountModel = world.read_model((game_id, obj.description_id));

        capturedCount.count = capturedCount.count + 1;
        world.write_model(@capturedCount);
    }

    fn notify_map_object_before_visit(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        let game_id = GameUtils::get_game_id(world, player);

        let visitedData: MapObjectVisited = world.read_model((game_id, player, obj.id));

        if visitedData.day == 0 {
            let mut visitedCount: DescToVisitedCountModel = world.read_model((game_id, obj.description_id));
            visitedCount.count = visitedCount.count + 1;
            world.write_model(@visitedCount);
        }
    }
} 