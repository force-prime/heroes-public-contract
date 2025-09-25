use heroes::models::{PositionToCellData, MapObjectData, CellType, MapStartData, MapObjectRemoved, MapObjectCaptured, MapObjectVisited, PlayerDay};
use heroes::utils::{Vec2};
use heroes::gameUtils::GameUtils;
use heroes::math::Math;
use heroes::gameInfo::GameInfo;
use starknet::{ContractAddress};
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl Map of MapTraits {
    fn get_object_at_pos(world: WorldStorage, player: ContractAddress, position: Vec2) -> Option<MapObjectData> {
        let game_id = GameUtils::get_game_id(world, player);

        let posToMapObject: PositionToCellData = world.read_model(position);

        if posToMapObject.object_id == 0 {
            return Option::None;
        }

        let obj: MapObjectData = world.read_model(posToMapObject.object_id);
        assert(obj.description_id != 0, 'base object not found');

        let removed: MapObjectRemoved = world.read_model((game_id, posToMapObject.object_id));

        if removed.removed != 0 {
            return Option::None;
        }

        return Option::Some(obj);
    }

    fn is_captured(world: WorldStorage, player: ContractAddress, obj: MapObjectData) -> bool {
        let game_id = GameUtils::get_game_id(world, player);
        let capturedData: MapObjectCaptured = world.read_model((game_id, obj.id));
        return capturedData.player == player;
    }

    fn capture_object(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        assert(!Self::is_captured(world, player, obj), 'already captured');
        
        let game_id = GameUtils::get_game_id(world, player);
        let playerDay: PlayerDay = world.read_model(game_id);

        world.write_model(@MapObjectCaptured {game_id: game_id, id: obj.id, player: player, day: playerDay.day});

        GameInfo::notify_object_captured(ref world, player, obj);
    }

    fn visit_object(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        let game_id = GameUtils::get_game_id(world, player);
        let playerDay: PlayerDay = world.read_model(game_id);

        GameInfo::notify_map_object_before_visit(ref world, player, obj);
        world.write_model(@MapObjectVisited {game_id: game_id, player: player, id: obj.id, day: playerDay.day});
    }

    fn remove_object(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        let game_id = GameUtils::get_game_id(world, player);
        world.write_model(@MapObjectRemoved {game_id: game_id, id: obj.id, removed: 1});
    }

    fn get_tile_walk_cost(world: WorldStorage, position: Vec2) -> u32 {
        let posToCellData: PositionToCellData = world.read_model(position); 
        let startData: MapStartData = world.read_model(0);

        return match posToCellData.cell_type {
                CellType::Undefined => 0,
                CellType::Road => startData.move_cost_road,
                CellType::Grass => startData.move_cost_grass,
                CellType::Wall => 0
            };
    }

    fn is_valid_map_position(world: WorldStorage, position: Vec2) -> bool {
        return true;
    }

    fn is_walkable_position(world: WorldStorage, player: ContractAddress, position: Vec2) -> bool {
        let object = Self::get_object_at_pos(world, player, position);
        return object.is_none();
        //return true;
    }

    fn is_adjacent_position(position1: Vec2, position2: Vec2) -> bool {
        let dx = Math::distance(position1.x, position2.x);
        let dy = Math::distance(position1.y, position2.y);

        return (dx + dy) == 1;
    }
} 