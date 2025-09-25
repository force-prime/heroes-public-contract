use heroes::models::{StatsDescription, PlayerStats, PlayerPosition, MapObjectData, UnitShopDescription, ResourcesDescription, PlayerUnits, UnitShopState, PlayerDay, MapObjectVisited, ResourceEnum, PortalData, SpellDescription, PlayerMana};
use heroes::gameState::GameState;
use heroes::utils::{Vec2, Vec2Trait};
use heroes::player::Player;
use heroes::battle::Battle;
use heroes::battle::{IArmyInfoProvider};
use heroes::army::{Army, ArmyTraits, ArmyIntoImpl, ArmyUnitsIntoImpl, ArmyIntoImpl2};
use heroes::map::Map;
use heroes::gameUtils::GameUtils;
use heroes::armyHelper::ArmyHelper;
use heroes::gameScore::GameScore;
use heroes::mapObjectsHelpers::MapObjectsHelpers;
use heroes::commonGameData::{process_apply, process_apply_with_check};
use heroes::resources::{ResourcesTrait};
use heroes::gameInfo::GameInfo;
use heroes::artifacts::Artifacts;
use heroes::spells::Spells;

use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl MapObjects of MapObjectTraits {
    fn initialize_map(world: WorldStorage, player: ContractAddress, randomSeed: u32) {
        // let game_id = GameUtils::get_game_id(world, player);
    }

    fn buy_units(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData, count: u32) {
        let game_id = GameUtils::get_game_id(world, player);

        let description: UnitShopDescription = world.read_model(obj.description_id);
        let mut state: UnitShopState = world.read_model((game_id, obj.id));
        let currentDay: PlayerDay = world.read_model(game_id);

        assert(description.id != 0, 'UnitShopDescription missing');
        assert(Map::is_captured(world, player, obj), 'unit shop not captured');

        let maxUnits = MapObjectsHelpers::get_max_units_to_buy(state, description, currentDay.day);
        assert(maxUnits >= count, 'not enough units');

        state.units_count = maxUnits - count; 
        state.last_growth_day = currentDay.day;
        world.write_model(@state);

        let totalCost = description.price * count;
        
        Player::subtract_gold(ref world, player, totalCost);
        Player::add_units(ref world, player, description.unit_id, count);
    }

    fn pickup_resource(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        process_apply::<ResourcesDescription>(ref world, player, obj.description_id);
        Map::remove_object(ref world, player, obj);
    }

    fn pickup_artifact(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        Artifacts::add_artifact_to_player(ref world, player, obj.description_id);
        Map::remove_object(ref world, player, obj);
    }

    fn pickup_army(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        let army = ArmyHelper::get_army_from_description(world, player, obj);
        Player::add_army(ref world, player, army.into());
        Map::remove_object(ref world, player, obj);
    }

    fn pickup_chest(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData, res: ResourceEnum) {
        let chestRes: ResourcesDescription = world.read_model(obj.description_id);
        Player::add_resource(ref world, player, res, chestRes.res.get_res(res));
        Map::remove_object(ref world, player, obj);
    }

    fn fight(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        Self::fight_v2(ref world, player, obj, 0);
    }
   
    fn fight_v2(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData, spellId: u32) {
        let game_id = GameUtils::get_game_id(world, player);
   
        let mut myUnits: PlayerUnits = world.read_model(game_id);
        let myStats: PlayerStats = world.read_model(game_id);
   
        let enemyArmy = ArmyHelper::get_army_from_description(world, player, obj);
        let myArmy = Army { units: myUnits.units.into(), stats: myStats.stats};
        
        let (myArmyAfterSpell, enemyArmyAfterSpell) = Self::use_spell(ref world, game_id, spellId, @myArmy, @enemyArmy);
     
        let (myUnitsLeft, _) = Battle::calculate_battle(world, myArmyAfterSpell, enemyArmyAfterSpell);
   
        myUnits.units = myUnitsLeft;
        
        world.write_model(@myUnits);
   
        if myUnitsLeft.is_empty() {
            return;
        }
   
        let battleScore = enemyArmy.calculatePower(world);
   
        GameScore::add_score_for_battle(ref world, player, battleScore);
        Player::add_exp(ref world, player, battleScore);
   
        GameInfo::notify_battle_win(ref world, player, enemyArmy);
   
        Map::remove_object(ref world, player, obj);
    }
   
    fn capture_unit_shop(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        let game_id = GameUtils::get_game_id(world, player);

        let description: UnitShopDescription = world.read_model(obj.description_id);
        let currentDay: PlayerDay = world.read_model(game_id);

        world.write_model(@UnitShopState {game_id: game_id, id: obj.id, last_growth_day: currentDay.day, units_count: description.growth_per_week });

        Map::capture_object(ref world, player, obj);
    }

    fn capture_mine(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        let description: ResourcesDescription = world.read_model(obj.description_id);
        
        assert(!description.res.is_empty(), 'ResourcesDescription missing');

        Map::capture_object(ref world, player, obj);
        Player::add_mine_income(ref world, player, description.res.gold);
    }

    fn visit_stat_boost_building(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        process_apply_with_check::<StatsDescription, MapObjectVisited>(ref world, player, obj);
        Map::visit_object(ref world, player, obj);
    }

    fn visit_resource_building(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        process_apply_with_check::<ResourcesDescription, MapObjectVisited>(ref world, player, obj);
        Map::visit_object(ref world, player, obj);
    }
    
    fn visit_portal(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
        let portalData: PortalData = world.read_model(obj.id);
        if !portalData.position.is_zero() {
            Player::set_position(ref world, player, portalData.position);
        }
    }

    fn interact_with_object(ref world: WorldStorage, player: ContractAddress, position: Vec2) -> MapObjectData {
        let game_id = GameUtils::get_game_id(world, player);
        GameState::check_game_not_completed(world, player);

        let playerPosition: PlayerPosition = world.read_model(game_id);

        assert(Map::is_adjacent_position(playerPosition.position, position), 'Not adjacent');

        let mapObject = Map::get_object_at_pos(world, player, position);

        match mapObject {
            Option::Some(obj) => obj,
            Option::None => panic!("No map object")
        }
    }

    fn use_spell(ref world: WorldStorage, gameId: u32, spellId: u32, myArmy: @Army, enemyArmy: @Army) -> (@Army, @Army) {
        if spellId == 0 {
            return (myArmy, enemyArmy);
        };

        let spellDescription: SpellDescription = world.read_model(spellId);
   
        let mut playerMana: PlayerMana = world.read_model(gameId);
        assert(playerMana.mana >= spellDescription.cost, 'not enough mana');
        playerMana.mana = playerMana.mana - spellDescription.cost;
        world.write_model(@playerMana);
   
        return Spells::calculateArmiesAfterSpell(spellDescription, world, myArmy, enemyArmy);
    }

} 