use heroes::utils::{Direction, Vec2};
use heroes::models::{HeroStatsEnum, ResourceEnum};

#[starknet::interface]
pub trait IActions<T> {
    fn start_game(ref self: T, heroDescriptionId: u32);
    fn move(ref self: T, directions: Array<Direction>);
    fn pickup(ref self: T, position: Vec2);
    fn pickup_chest(ref self: T, position: Vec2, res: ResourceEnum);
    fn purchase_unit(ref self: T, position: Vec2, count: u32);
    fn fight(ref self: T, position: Vec2);
    fn fight_v2(ref self: T, position: Vec2, spellId: u32);
    fn next_day(ref self: T);
    fn capture(ref self: T, position: Vec2);
    fn visit(ref self: T, position: Vec2);
    fn level_up(ref self: T, stat: HeroStatsEnum);
    fn equip_artifact(ref self: T, artifact: u32, slotIndex: u32);
    fn unequip_artifact(ref self: T, artifact: u32);
    fn use_object(ref self: T, position: Vec2);
}

#[dojo::contract]
mod actions { 
    use starknet::{get_caller_address};
    use dojo::model::{ModelStorage};
    use heroes::models::{MapObjectType, PlayerBalance, PlayerPosition, MapStartData, PlayerMovePoints, PlayerDay, GlobalData, PlayerIncome, PlayerStats, PlayerMana};
    use heroes::models::{HeroStatsEnum, ResourceEnum};
    use heroes::utils::{Vec2, Direction, next_position};
    use heroes::map::Map;
    use heroes::mapObjects::MapObjects;
    use heroes::gameUtils::GameUtils;
    use heroes::gameState::GameState;
    use heroes::player::Player;
    use heroes::artifacts::Artifacts;
    use heroes::heroStats::{HeroStatsTrait};
    use super::IActions;

    #[abi(embed_v0)]
    impl ActionsImpl of IActions<ContractState> {
        fn start_game(ref self: ContractState, heroDescriptionId: u32) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mut globalData: GlobalData = world.read_model(0);
            let gameId = globalData.game_id_counter + 1;
            globalData.game_id_counter = gameId;
            world.write_model(@globalData);

            GameState::start_game(ref world, player, 0, gameId, heroDescriptionId);
        }

        fn move(ref self: ContractState, directions: Array<Direction>) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let game_id = GameUtils::get_game_id(world, player);
            GameState::check_game_not_completed(world, player);

            let mut playerPosition: PlayerPosition = world.read_model(game_id);
            let mut playerMovePoints: PlayerMovePoints = world.read_model(game_id);

            let mut i: u32 = 0;

            loop {
                if i == directions.len() {
                    break ();
                }

                let direction = *directions.at(i);

                let newPosition = next_position(playerPosition.position, direction);

                assert(Map::is_valid_map_position(world, newPosition), 'Position outside map');
                assert(Map::is_walkable_position(world, player, newPosition), 'Not walkable position');

                let moveCost = Map::get_tile_walk_cost(world, newPosition);

                assert(moveCost > 0, 'Incorrect tile cost');
                assert(playerMovePoints.move_points >= moveCost, 'Not enough movepoints');

                playerPosition.position = newPosition;
                playerMovePoints.move_points = playerMovePoints.move_points - moveCost;

                i = i + 1;
            };
            
            world.write_model(@playerMovePoints);
            world.write_model(@playerPosition);
        }

        fn pickup(ref self: ContractState, position: Vec2) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mapObject = MapObjects::interact_with_object(ref world, player, position);

            match mapObject.obj_type {
                MapObjectType::Undefined => panic!("Undefined not pickable"),
                MapObjectType::Hero => panic!("Hero not pickable"),
                MapObjectType::Resource => MapObjects::pickup_resource(ref world, player, mapObject),
                MapObjectType::Army => panic!("Army not pickable"),
                MapObjectType::UnitShop => panic!("UnitShop not pickable"),
                MapObjectType::Mine => panic!("Mine not pickable"),
                MapObjectType::StatsBoost => panic!("StatsBoost not pickable"),
                MapObjectType::Artifact => MapObjects::pickup_artifact(ref world, player, mapObject),
                MapObjectType::ResourceBuilding => panic!("ResourceBuilding not pickable"),
                MapObjectType::Chest => panic!("Chest not pickable"),
                MapObjectType::Portal => panic!("Portal not pickable"),
                MapObjectType::PickableArmy => MapObjects::pickup_army(ref world, player, mapObject)
            }

            GameState::check_completed(ref world, player);
        }

        fn pickup_chest(ref self: ContractState, position: Vec2, res: ResourceEnum) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mapObject = MapObjects::interact_with_object(ref world, player, position);
            MapObjects::pickup_chest(ref world, player, mapObject, res);

            GameState::check_completed(ref world, player);
        }

        fn capture(ref self: ContractState, position: Vec2) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mapObject = MapObjects::interact_with_object(ref world, player, position);

            match mapObject.obj_type {
                MapObjectType::Undefined => panic!("Undefined not capturable"),
                MapObjectType::Hero => panic!("Hero not capturable"),
                MapObjectType::Resource => panic!("Resource not capturable"),
                MapObjectType::Army => panic!("Army not capturable"),
                MapObjectType::UnitShop => MapObjects::capture_unit_shop(ref world, player, mapObject),
                MapObjectType::Mine => MapObjects::capture_mine(ref world, player, mapObject),
                MapObjectType::StatsBoost => panic!("StatsBoost not capturable"),
                MapObjectType::Artifact => panic!("Artifact not capturable"),
                MapObjectType::ResourceBuilding => panic!("ResourceBuilding not capturable"),
                MapObjectType::Chest => panic!("Chest not capturable"),
                MapObjectType::Portal => panic!("Portal not capturable"),
                MapObjectType::PickableArmy => panic!("PickableArmy not capturable")
            }

            GameState::check_completed(ref world, player);
        }

        fn visit(ref self: ContractState, position: Vec2) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mapObject = MapObjects::interact_with_object(ref world, player, position);

            match mapObject.obj_type {
                MapObjectType::Undefined => panic!("Undefined not visitable"),
                MapObjectType::Hero => panic!("Hero not visitable"),
                MapObjectType::Resource => panic!("Resource not visitable"),
                MapObjectType::Army => panic!("Army not visitable"),
                MapObjectType::UnitShop =>  panic!("UnitShop not visitable"),
                MapObjectType::Mine => panic!("Mine not visitable"),
                MapObjectType::StatsBoost => MapObjects::visit_stat_boost_building(ref world, player, mapObject),
                MapObjectType::Artifact => panic!("Artifact not visitable"),
                MapObjectType::ResourceBuilding => MapObjects::visit_resource_building(ref world, player, mapObject),
                MapObjectType::Chest => panic!("Chest not visitable"),
                MapObjectType::Portal => panic!("Portal not visitable"),
                MapObjectType::PickableArmy => panic!("PickableArmy not visitable")
            }

            GameState::check_completed(ref world, player);
        }

        fn use_object(ref self: ContractState, position: Vec2) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mapObject = MapObjects::interact_with_object(ref world, player, position);

            match mapObject.obj_type {
                MapObjectType::Undefined => panic!("Undefined not usable"),
                MapObjectType::Hero => panic!("Hero not usable"),
                MapObjectType::Resource => panic!("Resource not usable"),
                MapObjectType::Army => panic!("Army not usable"),
                MapObjectType::UnitShop =>  panic!("UnitShop not usable"),
                MapObjectType::Mine => panic!("Mine not usable"),
                MapObjectType::StatsBoost => panic!("Stats boost not usable"),
                MapObjectType::Artifact => panic!("Artifact not usable"),
                MapObjectType::ResourceBuilding => panic!("Res building not usable"),
                MapObjectType::Chest => panic!("Chest not usable"),
                MapObjectType::Portal => MapObjects::visit_portal(ref world, player, mapObject),
                MapObjectType::PickableArmy => panic!("PickableArmy not usable")
            }

            GameState::check_completed(ref world, player);
        }

        fn purchase_unit(ref self: ContractState, position: Vec2, count: u32) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mapObject = MapObjects::interact_with_object(ref world, player, position);
            MapObjects::buy_units(ref world, player, mapObject, count);

            GameState::check_completed(ref world, player);
        }

        fn fight(ref self: ContractState, position: Vec2) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mapObject = MapObjects::interact_with_object(ref world, player, position);
            MapObjects::fight(ref world, player, mapObject);

            GameState::check_completed(ref world, player);
        }

        fn fight_v2(ref self: ContractState, position: Vec2, spellId: u32) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let mapObject = MapObjects::interact_with_object(ref world, player, position);
            MapObjects::fight_v2(ref world, player, mapObject, spellId);

            GameState::check_completed(ref world, player);
        }

        fn next_day(ref self: ContractState) {
            let mut world = self.world_default();
            let player = get_caller_address();

            let game_id = GameUtils::get_game_id(world, player);
            GameState::check_game_not_completed(world, player);

            let startData: MapStartData = world.read_model(0);
            let startDataStats = startData.statsBoost;
            let pStats: PlayerStats = world.read_model(game_id);
            let stats = pStats.stats;
            let income: PlayerIncome = world.read_model(game_id);

            let mut playerMovePoints: PlayerMovePoints = world.read_model(game_id);
            let mut playerDay: PlayerDay = world.read_model(game_id);
            let mut playerBalance: PlayerBalance = world.read_model(game_id);
            let mut playerMana: PlayerMana = world.read_model(game_id);

            playerMovePoints.move_points = startData.move_points + stats.speed * startDataStats.speed;
            playerDay.day = playerDay.day + 1;
            playerBalance.gold = playerBalance.gold + startData.gold_per_day + income.gold + stats.income * startDataStats.income;

            let maxMana = (stats.wisdom * startData.max_mana_coeff) / 100;
            let manaGrow = (stats.wisdom * startDataStats.wisdom) / 100;
            playerMana.mana = playerMana.mana + manaGrow;
            if playerMana.mana > maxMana {
                playerMana.mana = maxMana;
            };

            world.write_model(@playerMovePoints);
            world.write_model(@playerDay);
            world.write_model(@playerBalance);
            world.write_model(@playerMana);

            GameState::check_completed(ref world, player);
        }

        fn level_up(ref self: ContractState, stat: HeroStatsEnum) {
            let mut world = self.world_default();
            let player = get_caller_address();

            GameState::check_game_not_completed(world, player);

            Player::check_can_level_up(world, player);
            
            Player::level_up(ref world, player);
            Player::add_stat_boost(ref world, player, HeroStatsTrait::create_single(stat, 1));

            GameState::check_completed(ref world, player);
        }

        fn equip_artifact(ref self: ContractState, artifact: u32, slotIndex: u32) {
            let mut world = self.world_default();
            let player = get_caller_address();

            GameState::check_game_not_completed(world, player);
            
            Artifacts::equip_artifact(ref world, player, artifact, slotIndex);
        }

        fn unequip_artifact(ref self: ContractState, artifact: u32) {
            let mut world = self.world_default();
            let player = get_caller_address();

            GameState::check_game_not_completed(world, player);
            
            Artifacts::unequip_artifact(ref world, player, artifact);
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"heroes")
        }
    }
}
