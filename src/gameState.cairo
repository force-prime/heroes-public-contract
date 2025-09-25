use heroes::models::{MapStartData, PlayerGame, PlayerGameData, PlayerGameState, PlayerPosition, PlayerMovePoints, PlayerDay, PlayerUnits, PlayerScore, PlayerLevel, HeroDescription, PlayerStats, PlayerMana};
use heroes::gameUtils::GameUtils;
use heroes::gameScore::GameScore;
use heroes::mapConditions::MapConditions;
use heroes::achievements::Achievements;
use heroes::army::{ArmyTraits};

use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl GameState of GameStateTraits {
    fn check_game_not_completed(world: WorldStorage, player: ContractAddress) {
        let currentGame: PlayerGame = world.read_model(player);
        assert(currentGame.state == PlayerGameState::NotCompleted, 'game is completed');
    }

    fn start_game(ref world: WorldStorage, player: ContractAddress, mapId: u32, gameId: u32, heroDescriptionId: u32) {
        let startData: MapStartData = world.read_model(mapId);
            
        let heroData: HeroDescription = world.read_model(heroDescriptionId);
        assert(!heroData.units.is_empty(), 'empty hero description');

        world.write_model(@PlayerGame {player: player, state: PlayerGameState::NotCompleted, game_id: gameId, map_id: mapId, hero_id: heroDescriptionId});
        world.write_model(@PlayerPosition { game_id: gameId, position: startData.position });
        world.write_model(@PlayerMovePoints { game_id: gameId, move_points: startData.move_points + startData.statsBoost.speed * heroData.stats.speed });
        world.write_model(@PlayerUnits { game_id: gameId, units: heroData.units });
        world.write_model(@PlayerStats { game_id: gameId, stats: heroData.stats });
        world.write_model(@PlayerDay { game_id: gameId, day: 1 });
        world.write_model(@PlayerScore { game_id: gameId, score: 0 });
        world.write_model(@PlayerLevel { game_id: gameId, exp: 0, level: 1 });
        world.write_model(@PlayerGameData { game_id: gameId, hero_id: heroDescriptionId });
        world.write_model(@PlayerMana { game_id: gameId, mana: (heroData.stats.wisdom * startData.max_mana_coeff) / 100 });
    }

    fn set_completed(ref world: WorldStorage, player: ContractAddress, isWin: bool) {
        let mut currentGame: PlayerGame = world.read_model(player);

        if isWin {
            currentGame.state = PlayerGameState::Win;
            GameScore::finalize_score(ref world, player);
            Achievements::check_for_completion(ref world, player);
        } else {
            currentGame.state = PlayerGameState::Loss;
        }

        world.write_model(@currentGame);
    }

     fn check_completed(ref world: WorldStorage, player: ContractAddress) {
        let game_id = GameUtils::get_game_id(world, player);

        let units: PlayerUnits = world.read_model(game_id);
        if units.units.is_empty() {
            Self::set_completed(ref world, player, false);
            return;
        }

        let startData: MapStartData = world.read_model(0);
        let conditions = startData.map_condition;

        let completed = conditions.check(world, player);
        
        if completed {
            Self::set_completed(ref world, player, true);
        }
    }


} 
