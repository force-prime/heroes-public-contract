use heroes::models::{PlayerStats, HeroStats, PlayerBalance, PlayerUnits, ArmyUnits, PlayerIncome, PlayerLevel, PlayerLevelData, Resources, ResourceEnum, PlayerPosition};
use heroes::utils::{Vec2};
use heroes::gameUtils::GameUtils;
use heroes::heroStats::{HeroStatsTrait};
use heroes::battle::{IArmyInfoProvider};
use heroes::army::{Army, ArmyTraits, ArmyUnitsIntoImpl};
use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl Player of PlayerTraits {
    fn subtract_gold(ref world: WorldStorage, player: ContractAddress, count: u32) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentBalance: PlayerBalance = world.read_model(game_id);
        let goldBalance = currentBalance.gold;

        assert(goldBalance >= count, 'not enough gold');

        currentBalance.gold -= count;
        world.write_model(@currentBalance);
    }

    fn add_gold(ref world: WorldStorage, player: ContractAddress, count: u32) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentBalance: PlayerBalance = world.read_model(game_id);

        currentBalance.gold += count;
        world.write_model(@currentBalance);
    }

    fn add_units(ref world: WorldStorage, player: ContractAddress, unit_id: u32, count: u32) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut playerUnits: PlayerUnits = world.read_model(game_id);
        
        ArmyTraits::add_units(ref playerUnits.units, unit_id, count);
        world.write_model(@playerUnits);
    }

    fn add_army(ref world: WorldStorage, player: ContractAddress, units: ArmyUnits) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut playerUnits: PlayerUnits = world.read_model(game_id);
        
        ArmyTraits::add_army(ref playerUnits.units, units);
        world.write_model(@playerUnits);
    }

    fn add_mine_income(ref world: WorldStorage, player: ContractAddress, count: u32) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentIncome: PlayerIncome = world.read_model(game_id);

        currentIncome.gold += count;
        world.write_model(@currentIncome);
    }

    fn add_stat_boost(ref world: WorldStorage, player: ContractAddress, stats: HeroStats) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentStats: PlayerStats = world.read_model(game_id);

        currentStats.stats.add(stats);

        world.write_model(@currentStats);
    }

    fn remove_stat_boost(ref world: WorldStorage, player: ContractAddress, stats: HeroStats) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentStats: PlayerStats = world.read_model(game_id);

        currentStats.stats.sub(stats);

        world.write_model(@currentStats);
    }

    fn get_power(world: WorldStorage, player: ContractAddress) -> u32 {
        let game_id = GameUtils::get_game_id(world, player);

        let myUnits: PlayerUnits = world.read_model(game_id);
        let myStats: PlayerStats = world.read_model(game_id);

        let army = Army { units: myUnits.units.into(), stats: myStats.stats };
        return army.calculatePower(world);
    }

    fn level_up(ref world: WorldStorage, player: ContractAddress) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentLevel: PlayerLevel = world.read_model(game_id);

        currentLevel.level = currentLevel.level + 1;
        world.write_model(@currentLevel);
    }

    fn add_exp(ref world: WorldStorage, player: ContractAddress, exp: u32) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut currentLevel: PlayerLevel = world.read_model(game_id);

        currentLevel.exp = currentLevel.exp + exp;
        world.write_model(@currentLevel);
    }

    fn add_resource(ref world: WorldStorage, player: ContractAddress, res: ResourceEnum, count: u32) {
        match res {
            ResourceEnum::Undefined => panic!("Incorrect res"),
            ResourceEnum::Gold => Self::add_gold(ref world, player, count),
            ResourceEnum::Exp => Self::add_exp(ref world, player, count)
        }  
    }

    fn add_resources(ref world: WorldStorage, player: ContractAddress, res: Resources) {
        if res.exp != 0 {
            Self::add_exp(ref world, player, res.exp);
        }
        if res.gold != 0 {
            Self::add_gold(ref world, player, res.gold);
        }
    }

    fn check_can_level_up(world: WorldStorage, player: ContractAddress) {
        let game_id = GameUtils::get_game_id(world, player);

        let myLevel: PlayerLevel = world.read_model(game_id);
        let nextLevel = myLevel.level + 1;
        let nextLevelData: PlayerLevelData = world.read_model(nextLevel);

        // max level reached
        if nextLevelData.exp == 0 { 
            panic!("max level reached");
        }

        if myLevel.exp < nextLevelData.exp {
            panic!("not enough exp");
        }
    }

    fn set_position(ref world: WorldStorage, player: ContractAddress, pos: Vec2) {
        let game_id = GameUtils::get_game_id(world, player);
        let mut playerPosition: PlayerPosition = world.read_model(game_id);
        playerPosition.position = pos;
        world.write_model(@playerPosition);
    }
} 
