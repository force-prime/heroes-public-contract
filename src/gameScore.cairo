use heroes::models::{PlayerScore, MapStartData, PlayerDay};
use heroes::gameUtils::GameUtils;

use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl GameScore of GameScoreTraits {
    fn add_score_for_battle(ref world: WorldStorage, player: ContractAddress, armyPower: u32) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentScore: PlayerScore = world.read_model(game_id);

        currentScore.score = currentScore.score + armyPower;

        world.write_model(@currentScore);
    }

    fn finalize_score(ref world: WorldStorage, player: ContractAddress) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentScore: PlayerScore = world.read_model(game_id);

        let currentDay: PlayerDay = world.read_model(game_id);
        let startData: MapStartData = world.read_model(0);

        if currentDay.day < startData.max_score_day {
            currentScore.score = currentScore.score + (startData.max_score_day - currentDay.day) * startData.score_per_day;
        }

        world.write_model(@currentScore);
    }
} 
