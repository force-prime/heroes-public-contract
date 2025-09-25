use heroes::models::{PlayerGame};
use starknet::{ContractAddress, get_caller_address};
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl GameUtils of GameUtilsTraits {
    fn get_game_id(world: WorldStorage, player: ContractAddress) -> u32 {
        let playerGame: PlayerGame = world.read_model(player);

        assert(playerGame.game_id != 0, 'no game found');
        return playerGame.game_id;
    }

    fn get_map_id(world: WorldStorage) -> u32 {
        let player = get_caller_address();
        let playerGame: PlayerGame = world.read_model(player);

        assert(playerGame.game_id != 0, 'no game found');
        return playerGame.map_id;
    }
}
