use heroes::gameUtils::GameUtils;
use heroes::models::{PlayerAchievements, MapStartData};
use heroes::mapConditions::MapConditions;

use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl Achievements of AchievementsTraits {
    fn check_for_completion(ref world: WorldStorage, player: ContractAddress) {
        let game_id = GameUtils::get_game_id(world, player);

        let startData: MapStartData = world.read_model(0);
        let conditions = startData.achievements;
        
        let mut playerAchievements: PlayerAchievements = world.read_model(game_id);

        if !conditions.achievement1.is_empty() && conditions.achievement1.check(world, player) {
            playerAchievements.achievement1 = 1;
        }

        if !conditions.achievement2.is_empty() && conditions.achievement2.check(world, player) {
            playerAchievements.achievement2 = 1;
        }
        
        if !conditions.achievement3.is_empty() && conditions.achievement3.check(world, player) {
            playerAchievements.achievement3 = 1;
        }

        world.write_model(@playerAchievements);
    }
} 