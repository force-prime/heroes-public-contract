#[cfg(test)]
mod tests {
    
    const RES_DESCRIPTION_ID: u32 = 1;
    const UNIT_SHOP_DESCRIPTION_ID: u32 = 2;
    const ARMY_DESCRIPTION_ID: u32 = 3;
    const ARMY_DESCRIPTION_ID2: u32 = 33;
    const MINE_DESCRIPTION_ID: u32 = 4;
    const STAT_BOOST_DESCRIPTION1_ID: u32 = 5;
    const ARTIFACT_DESCRIPTION_ID: u32 = 6;
    const CHEST_DESCRIPTION_ID: u32 = 7;
    const WINDMILL_DESCRIPTION_ID: u32 = 8;
    const DUMMY_DESCRIPTION_ID: u32 = 66666;

    use heroes::models::{MapCondition, MapConditionDescription, MapConditionsEnum, HeroStats, PlayerDay, MapObjectType, PlayerBalance, PlayerUnits, PlayerMovePoints, PlayerPosition, GlobalData, ArmyUnitsSpread, ArmyDescription, PositionToCellData, MapObjectData, MapStartData, UnitShopDescription, UnitDescription, UnitType, ArmyUnits, CellType, UnitShopState, PlayerStats, StatsDescription, PlayerGame, PlayerGameState, PlayerLevelData, HeroStatsEnum, ResourcesDescription, Resources, VisitableDescription, MapAchievements, PlayerAchievements, ArtifactDescription, ArtifactSlotEnum, PlayerLevel, ResourceEnum, PortalData, HeroDescription, PlayerMana, SpellDescription, SpellEnum, IntegerDescription};
    use heroes::heroStats::HeroStatsTrait;
    use heroes::mapdataActions::{IMapdataActionsDispatcher, IMapdataActionsDispatcherTrait};
    use heroes::actions::{IActionsDispatcher, IActionsDispatcherTrait};
    use heroes::mapObjectsHelpers::MapObjectsHelpers;
    use heroes::utils::{Vec2, Direction, Vec2Trait};

    use dojo::world::{WorldStorage};
    use dojo::model::{ModelStorage};

    use heroes::testBase::tests::*;

    fn skip_days(dispatcher: IActionsDispatcher, days: u32) {
        let mut i = 0;
        loop {
            if i == days {
                break;
            }    
            i = i + 1;
            dispatcher.next_day();
        }
    }

    fn prepare_map_test() -> (IActionsDispatcher, IMapdataActionsDispatcher, WorldStorage) {
        starknet::testing::set_contract_address(starknet::contract_address_const::<1>());

        let (world, actions_system, mapdataActions_system) = start_testing();

        let resDescriptions = array![ 
            ResourcesDescription { id: RES_DESCRIPTION_ID, res: Resources {gold: 1000, exp: 0}},
            ResourcesDescription { id: MINE_DESCRIPTION_ID, res: Resources {gold: 300, exp: 0}}, 
            ResourcesDescription { id: CHEST_DESCRIPTION_ID, res: Resources {gold: 1000, exp: 1500}}
        ];

        let unitShops = array![ UnitShopDescription { id: UNIT_SHOP_DESCRIPTION_ID, unit_id: 1, price: 150, growth_per_week: 7 } ];
        
        let armies = array![ 
            ArmyDescription { id: ARMY_DESCRIPTION_ID, units: ArmyUnitsSpread { 
                unit1_id: 1, unit1_min: 3, unit1_max: 3,
                unit2_id: 0, unit2_min: 0, unit2_max: 0,
                unit3_id: 0, unit3_min: 0, unit3_max: 0,
                unit4_id: 0, unit4_min: 0, unit4_max: 0,
                unit5_id: 0, unit5_min: 0, unit5_max: 0
            } },
            ArmyDescription { id: ARMY_DESCRIPTION_ID2, units: ArmyUnitsSpread { 
                unit1_id: 1, unit1_min: 100, unit1_max: 100,
                unit2_id: 2, unit2_min: 100, unit2_max: 100,
                unit3_id: 0, unit3_min: 0, unit3_max: 0,
                unit4_id: 0, unit4_min: 0, unit4_max: 0,
                unit5_id: 0, unit5_min: 0, unit5_max: 0
            } } 
        ];

        let statBoosts = array![ 
            StatsDescription { id: STAT_BOOST_DESCRIPTION1_ID, stats: HeroStatsTrait::create(5, 5)},
            StatsDescription { id: ARTIFACT_DESCRIPTION_ID, stats: HeroStats {attack: 3, defence: 3, speed: 1, income: 2, wisdom: 5}},
        ];

        let unitDescriptions =  array![
            UnitDescription {id: 1, atk: 1, hp: 2, unit_type: UnitType::Melee, unit_ability: 0},
            UnitDescription {id: 2, atk: 3, hp: 3, unit_type: UnitType::Ranger, unit_ability: 0}];

        let artifactsDescriptions =  array![
            ArtifactDescription {id: ARTIFACT_DESCRIPTION_ID, slot: ArtifactSlotEnum::Helm}];

        let visitablesDescriptions =  array![
            VisitableDescription {id: WINDMILL_DESCRIPTION_ID, delay: 7}];


        let heroes: Array<HeroDescription> = array![
            HeroDescription {
                id: 1, 
                units: ArmyUnits {
                    unit1_id: 1, unit1_count: 100,
                    unit2_id: 0, unit2_count: 0,
                    unit3_id: 0, unit3_count: 0,
                    unit4_id: 0, unit4_count: 0,
                    unit5_id: 0, unit5_count: 0,
                },
                stats: HeroStats { attack: 0, defence: 0, speed: 0, income: 0, wisdom: 10 }
            }
        ];
    
        let spellsDescription: Array<SpellDescription> = array![];
        let integerDescriptions: Array<IntegerDescription> = array![];
        mapdataActions_system.upload_descriptions(
            resDescriptions, 
            unitShops, 
            statBoosts,
            armies,
            unitDescriptions,
            artifactsDescriptions,
            visitablesDescriptions,
            heroes,
            spellsDescription,
            integerDescriptions);

        return (actions_system, mapdataActions_system, world);
    }

    fn prepare_object_test(objectType: MapObjectType, descriptionId: u32) -> (IActionsDispatcher, IMapdataActionsDispatcher, WorldStorage) {
        let (actions, dataActions, world) = prepare_map_test();

        let cells = array![ 
            PositionToCellData { position: Vec2 {x: 1, y: 1}, cell_type: CellType::Grass, object_id: 1 },
            PositionToCellData { position: Vec2 {x: 1, y: 2}, cell_type: CellType::Grass, object_id: 0 },
            PositionToCellData { position: Vec2 {x: 1, y: 3}, cell_type: CellType::Road, object_id: 0 }, 
            PositionToCellData { position: Vec2 {x: 1, y: 4}, cell_type: CellType::Grass, object_id: 0 }, 
            PositionToCellData { position: Vec2 {x: 2, y: 2}, cell_type: CellType::Grass, object_id: 2 }, 
        ];

        let objects = array![
            MapObjectData {id: 1, description_id: descriptionId, obj_type: objectType, position: Vec2 {x: 1, y: 1}},
            MapObjectData {id: 2, description_id: ARMY_DESCRIPTION_ID, obj_type: MapObjectType::Army, position: Vec2 {x: 2, y: 2}}
        ];

        let mapCondition = MapCondition {
            condition1: MapConditionDescription { condition_type: MapConditionsEnum::Gold, data1: 2000, data2: 0},
            condition2: MapConditionDescription { condition_type: MapConditionsEnum::KillStacksOfUnit, data1: 1, data2: 1},
            condition3: MapConditionDescription { condition_type: MapConditionsEnum::CaptureObjects, data1: MINE_DESCRIPTION_ID, data2: 1}
        };

        let achievements = MapAchievements {
            achievement1: MapCondition {
                condition1: MapConditionDescription { condition_type: MapConditionsEnum::Gold, data1: 2001, data2: 0},
                condition2: Default::default(),
                condition3: Default::default()
            },
            achievement2: MapCondition {
                condition1: MapConditionDescription { condition_type: MapConditionsEnum::KillStacksOfUnit, data1: 1, data2: 1},
                condition2: Default::default(),
                condition3: Default::default()
            },
            achievement3: MapCondition {
                condition1: Default::default(),
                condition2: Default::default(),
                condition3: Default::default()
            }
        };

        let startData = MapStartData {
            id: 0,
    
            position: Vec2 {x:1, y: 4},
            move_cost_road: 5,
            move_cost_grass: 10,
            move_points: 200,
            score_per_day: 1000,
            max_score_day: 50,
            gold_per_day: 100,
            map_condition: mapCondition,
            achievements: achievements,
            statsBoost: HeroStats {attack: 10, defence: 10, speed: 10, income: 50, wisdom: 10},
            max_mana_coeff: 100
        };


        let levels: Array<PlayerLevelData> = array![PlayerLevelData{level: 2, exp: 1}, PlayerLevelData{level: 3, exp: 2}, PlayerLevelData{level: 4, exp: 3}];
        let portals: Array<PortalData> = array![PortalData{id: 1, position: Vec2{x: 5, y: 5} }];
        dataActions.upload_map(cells, objects, startData, levels, portals);

        actions.start_game(1);

        let globalData: GlobalData = world.read_model(0);
        assert(globalData.game_id_counter == 1, 'incorrect game_id_counter');

        actions.move(array![Direction::Up, Direction::Up]);

        let playerPosition: PlayerPosition = world.read_model(1);
        assert(playerPosition.position.is_equal(Vec2 {x: 1, y: 2}), 'incorrect player position');

        let  playerMovePoints: PlayerMovePoints = world.read_model(1);
        assert(playerMovePoints.move_points == 185, 'incorrect move points');

        return (actions, dataActions, world);
    }

    fn check_unit_shop_balance(world: WorldStorage, expected: u32) {
        let description: UnitShopDescription = world.read_model(2);
        let state: UnitShopState = world.read_model((1, 1));
        let currentDay: PlayerDay = world.read_model(1);

        // MapObjectsHelpers::get_max_units_to_buy(state, description, currentDay.day).print();
        assert(MapObjectsHelpers::get_max_units_to_buy(state, description, currentDay.day) == expected, 'incorrect max units');
    }

    #[test]
    #[available_gas(1300000000)]
    fn game_test_mine_income() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::Mine, MINE_DESCRIPTION_ID);

        actions.capture(Vec2{ x: 1, y: 1 });

        // + 100 * 4 + 300 * 4 gold
        skip_days(actions, 4);
        
        let mut currentBalance: PlayerBalance = world.read_model(1);
        assert(currentBalance.gold == 1600, 'incorrect gold count');
    }

    #[test]
    #[should_panic(expected:('not enough gold','ENTRYPOINT_FAILED'))]
    #[available_gas(1300000000)]
    fn game_test_purchase_unit_no_res() {
        let (actions, _dataActions, _world) = prepare_object_test(MapObjectType::UnitShop, UNIT_SHOP_DESCRIPTION_ID);

        actions.capture(Vec2{ x: 1, y: 1 });
        actions.purchase_unit(Vec2{ x: 1, y: 1 }, 1); 
    }

    #[test]
    #[available_gas(11300000000)]
    fn game_test_purchase_unit() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::UnitShop, UNIT_SHOP_DESCRIPTION_ID);

        actions.capture(Vec2{ x: 1, y: 1 });

        check_unit_shop_balance(world, 7);

        // + 700 gold
        skip_days(actions, 7);
        
        check_unit_shop_balance(world, 7 + 7);

        actions.purchase_unit(Vec2{ x: 1, y: 1 }, 4); 

        check_unit_shop_balance(world, 7 + 7 - 4);

        let myArmy: PlayerUnits = world.read_model(1);
        assert(myArmy.units.unit1_id == 1 && myArmy.units.unit1_count == 100 + 4, 'incorrect army');

        let mut currentBalance: PlayerBalance = world.read_model(1);
        assert(currentBalance.gold == 100, 'incorrect gold left');

        skip_days(actions, 6);

        check_unit_shop_balance(world, 7 + 7 - 4);

        skip_days(actions, 1);

        check_unit_shop_balance(world, 7 + 7 + 7 - 4);

        actions.purchase_unit(Vec2{ x: 1, y: 1 }, 1); 

        check_unit_shop_balance(world, 7 + 7 + 7 - 4 - 1);

        skip_days(actions, 10);

        check_unit_shop_balance(world, 7 + 7 + 7 + 7 - 4 - 1);
    }

    #[test]
    #[available_gas(1300000000)]
    fn game_test_resource_building() {
        let (actions, _dataActions, mut world) = prepare_object_test(MapObjectType::ResourceBuilding, RES_DESCRIPTION_ID);
        world.write_model(@VisitableDescription {id: RES_DESCRIPTION_ID, delay: 7});

        let currentResources: PlayerBalance = world.read_model(1);
        assert(currentResources.gold == 0, 'incorrect initial gold');

        actions.visit(Vec2{ x: 1, y: 1 });

        let currentResources: PlayerBalance = world.read_model(1);
        assert(currentResources.gold == 1000, 'incorrect gold');

        skip_days(actions, 7);

        actions.visit(Vec2{ x: 1, y: 1 });

        let currentResources: PlayerBalance = world.read_model(1);
        assert(currentResources.gold == 1000 + 1000 + 7 * 100, 'incorrect gold2');
    }

    #[test]
    #[should_panic(expected:("already used",'ENTRYPOINT_FAILED'))]
    #[available_gas(1300000000)]
    fn game_test_resource_building_cant_use_yet() {
        let (actions, _dataActions, mut world) = prepare_object_test(MapObjectType::ResourceBuilding, RES_DESCRIPTION_ID);
        world.write_model(@VisitableDescription {id: RES_DESCRIPTION_ID, delay: 7});

        actions.visit(Vec2{ x: 1, y: 1 });
        skip_days(actions, 6);
        actions.visit(Vec2{ x: 1, y: 1 });
    }

    #[test]
    #[available_gas(1300000000)]
    fn game_test_boost_stats_once() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::StatsBoost, STAT_BOOST_DESCRIPTION1_ID);

        let currentStats: PlayerStats = world.read_model(1);
        assert(currentStats.stats.attack == 0, 'incorrect initial attack');
        assert(currentStats.stats.defence == 0, 'incorrect initial defence');

        actions.visit(Vec2{ x: 1, y: 1 });

        let currentStats: PlayerStats = world.read_model(1);

        assert(currentStats.stats.attack == 5, 'incorrect attack');
        assert(currentStats.stats.defence == 5, 'incorrect defence');
    }

    #[test]
    #[should_panic(expected:('already used once','ENTRYPOINT_FAILED'))]
    #[available_gas(2300000000)]
    fn game_test_boost_stats_only_once() {
        let (actions, _dataActions, _world) = prepare_object_test(MapObjectType::StatsBoost, STAT_BOOST_DESCRIPTION1_ID);
        actions.visit(Vec2{ x: 1, y: 1 });
        skip_days(actions, 15);
        actions.visit(Vec2{ x: 1, y: 1 });
    }

    #[test]
    #[available_gas(2300000000)]
    fn game_test_artifact() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::Artifact, ARTIFACT_DESCRIPTION_ID);

        skip_days(actions, 4);

        let currentStats: PlayerStats = world.read_model(1);
        assert(currentStats.stats.attack == 0, 'incorrect initial stats');

        actions.pickup(Vec2{ x: 1, y: 1 });

        let playerMovePoints: PlayerMovePoints = world.read_model(1);
        assert(playerMovePoints.move_points == 200, 'incorrect move points');

        let currentStats: PlayerStats = world.read_model(1);
        assert(currentStats.stats.attack == 0, 'incorrect stats after pickup');

        actions.equip_artifact(1, 1);
        let currentStats: PlayerStats = world.read_model(1);
        assert(currentStats.stats.attack != 0, 'incorrect stats after equip');

        actions.unequip_artifact(1);
        let currentStats: PlayerStats = world.read_model(1);
        assert(currentStats.stats.attack == 0, 'incorrect stats after unequip');

        actions.equip_artifact(1, 1);

        skip_days(actions, 4);
        
        let mut currentBalance: PlayerBalance = world.read_model(1);
        assert(currentBalance.gold == 100 * 8 + 4 * 2 * 50, 'incorrect gold count');

        let playerMovePoints: PlayerMovePoints = world.read_model(1);
        assert(playerMovePoints.move_points == 200 + 1 * 10, 'incorrect move points2');
    }

    #[test]
    #[should_panic(expected:('already equipped','ENTRYPOINT_FAILED'))]
    #[available_gas(1300000000)]
    fn game_test_artifact_cantequip() {
        let (actions, _dataActions, _world) = prepare_object_test(MapObjectType::Artifact, ARTIFACT_DESCRIPTION_ID);

        actions.pickup(Vec2{ x: 1, y: 1 });
        actions.equip_artifact(1, 1);
        actions.equip_artifact(1, 2);
    }

    #[test]
    #[should_panic(expected:('incorrect player artifact','ENTRYPOINT_FAILED'))]
    #[available_gas(1300000000)]
    fn game_test_artifact_cantequip2() {
        let (actions, _dataActions, _world) = prepare_object_test(MapObjectType::Artifact, ARTIFACT_DESCRIPTION_ID);

        actions.equip_artifact(1, 1);
    }

    #[test]
    #[should_panic(expected:('not equipped','ENTRYPOINT_FAILED'))]
    #[available_gas(1300000000)]
    fn game_test_artifact_cantunequip() {
        let (actions, _dataActions, _world) = prepare_object_test(MapObjectType::Artifact, ARTIFACT_DESCRIPTION_ID);

        actions.pickup(Vec2{ x: 1, y: 1 });
        actions.unequip_artifact(1);
    }

    #[test]
    #[available_gas(11300000000)]
    fn game_test_end_condition() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::Mine, MINE_DESCRIPTION_ID);

        skip_days(actions, 19);

        let currentGame: PlayerGame = world.read_model(1);
        assert(currentGame.state == PlayerGameState::NotCompleted, 'incorrect state 0');

        let currentAchievements: PlayerAchievements = world.read_model(1);
        assert(currentAchievements.achievement1 == 0, 'should not have achievement 1');
        assert(currentAchievements.achievement2 == 0, 'should not have achievement 2');

        // 2000 gold condition
        skip_days(actions, 1);
        let currentGame: PlayerGame = world.read_model(1);
        assert(currentGame.state == PlayerGameState::NotCompleted, 'incorrect state 1');
        
        actions.fight(Vec2{ x: 2, y: 2 });
        let currentGame: PlayerGame = world.read_model(1);
        assert(currentGame.state == PlayerGameState::NotCompleted, 'incorrect state 2');

        actions.capture(Vec2{ x: 1, y: 1 });
        let currentGame: PlayerGame = world.read_model(1);
        assert(currentGame.state == PlayerGameState::Win, 'incorrect final state');

        let currentAchievements: PlayerAchievements = world.read_model(1);
        assert(currentAchievements.achievement1 == 0, 'should not have achievement 1');
        assert(currentAchievements.achievement2 == 1, 'should have achievement 2');
    }

    #[test]
    #[should_panic(expected:("not enough exp",'ENTRYPOINT_FAILED'))]
    #[available_gas(11300000000)]
    fn game_test_level_up_fail() {
        let (actions, _dataActions, _world) = prepare_object_test(MapObjectType::Artifact, STAT_BOOST_DESCRIPTION1_ID);

        actions.level_up(HeroStatsEnum::Attack);
    }

    #[test]
    #[available_gas(11300000000)]
    fn game_test_level_up() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::Army, ARMY_DESCRIPTION_ID);

        actions.fight(Vec2{ x: 1, y: 1 });

        actions.level_up(HeroStatsEnum::Speed);
        actions.level_up(HeroStatsEnum::Defence);
        actions.level_up(HeroStatsEnum::Speed);

        let playerLevel: PlayerLevel = world.read_model(1);
        assert(playerLevel.level == 4, 'incorrect level');

        let playerStats: PlayerStats = world.read_model(1);
        let stats = playerStats.stats;

        assert(stats.attack == 0, 'incorrect attack');
        assert(stats.defence == 1, 'incorrect defence');
        assert(stats.speed == 2, 'incorrect speed');
    }

    #[test]
    #[available_gas(11300000000)]
    fn game_test_chest_gold() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::Chest, CHEST_DESCRIPTION_ID);

        actions.pickup_chest(Vec2{ x: 1, y: 1 }, ResourceEnum::Gold);

        let currentResources: PlayerBalance = world.read_model(1);
        assert(currentResources.gold == 1000, 'incorrect gold');

        let playerLevel: PlayerLevel = world.read_model(1);
        assert(playerLevel.exp == 0, 'incorrect exp');
    }


    #[test]
    #[available_gas(11300000000)]
    fn game_test_chest_exp() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::Chest, CHEST_DESCRIPTION_ID);

        actions.pickup_chest(Vec2{ x: 1, y: 1 }, ResourceEnum::Exp);

        let currentResources: PlayerBalance = world.read_model(1);
        assert(currentResources.gold == 0, 'incorrect gold');

        let playerLevel: PlayerLevel = world.read_model(1);
        assert(playerLevel.exp == 1500, 'incorrect exp');
    }

    #[test]
    #[available_gas(11300000000)]
    fn game_test_portal() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::Portal, DUMMY_DESCRIPTION_ID);

        let playerPosition: PlayerPosition = world.read_model(1);
        assert(playerPosition.position.is_equal(Vec2 {x: 1, y: 2}), 'incorrect player position');

        actions.use_object(Vec2{ x: 1, y: 1 });

        let playerPosition: PlayerPosition = world.read_model(1);
        assert(playerPosition.position.is_equal(Vec2 {x: 5, y: 5}), 'incorrect player position');
    }

    #[test]
    #[available_gas(11300000000)]
    fn game_test_pickup_army() {
        let (actions, _dataActions, world) = prepare_object_test(MapObjectType::PickableArmy, ARMY_DESCRIPTION_ID);

        let myArmy: PlayerUnits = world.read_model(1);
        assert(myArmy.units.unit1_id == 1 && myArmy.units.unit1_count == 100, 'incorrect army');

        actions.pickup(Vec2{ x: 1, y: 1 });

        let myArmy: PlayerUnits = world.read_model(1);
        assert(myArmy.units.unit1_id == 1 && myArmy.units.unit1_count == 100 + 3, 'incorrect army');
    }

    #[test]
    #[available_gas(11300000000)]
    fn test_mana_growth() {
        let (actions, _dataActions, mut world) = prepare_object_test(MapObjectType::PickableArmy, ARMY_DESCRIPTION_ID);

        let mut myMana: PlayerMana = world.read_model(1);
        assert!(myMana.mana == 10, "{} incorrect start mana", myMana.mana);

        skip_days(actions, 2);

        let mut myMana: PlayerMana = world.read_model(1);
        assert!(myMana.mana == 10, "{} incorrect 3nd day mana", myMana.mana);

        let mut myMana: PlayerMana = world.read_model(1);
        myMana.mana = 0;
        world.write_model(@myMana);

        skip_days(actions, 3);

        let mut myMana: PlayerMana = world.read_model(1);
        assert!(myMana.mana == 3, "{} incorrect 3th day mana", myMana.mana);
    }

    
    #[test]
    #[available_gas(11300000000)]
    fn game_test_magic_1() {
        let (actions, _dataActions, mut world) = prepare_object_test(MapObjectType::Army, ARMY_DESCRIPTION_ID2);

        world.write_model(@SpellDescription{id: 1, spell: SpellEnum::MagicDamage, cost: 10});
        world.write_model(@IntegerDescription{id: 1, value: 300});

        let myArmy: PlayerUnits = world.read_model(1);
        assert!(myArmy.units.unit1_id == 1 && myArmy.units.unit1_count == 100, "incorrect army before {}", myArmy.units.unit1_count);

        actions.fight_v2(Vec2{ x: 1, y: 1 }, 1);

        let myArmy: PlayerUnits = world.read_model(1);
        assert!(myArmy.units.unit1_id == 1 && myArmy.units.unit1_count == 100, "incorrect army after {}", myArmy.units.unit1_count);

        let myMana: PlayerMana = world.read_model(1);
        assert!(myMana.mana == 0, "incorrect mana after {}", myMana.mana);
    }

    #[test]
    #[available_gas(11300000000)]
    fn game_test_magic_2() {
        let (actions, _dataActions, mut world) = prepare_object_test(MapObjectType::Army, ARMY_DESCRIPTION_ID2);

        world.write_model(@SpellDescription{id: 1, spell: SpellEnum::StatsBoost, cost: 0});
        world.write_model(@StatsDescription{id: 1, stats: HeroStatsTrait::create(100, 100)});

        let myArmy: PlayerUnits = world.read_model(1);
        assert!(myArmy.units.unit1_id == 1 && myArmy.units.unit1_count == 100, "incorrect army before {}", myArmy.units.unit1_count);

        actions.fight_v2(Vec2{ x: 1, y: 1 }, 1);

        let myArmy: PlayerUnits = world.read_model(1);
        assert!(myArmy.units.unit1_id == 1 && myArmy.units.unit1_count == 79, "incorrect army after {}", myArmy.units.unit1_count);
    }

    #[test]
    #[should_panic(expected:('not enough mana','ENTRYPOINT_FAILED'))]
    #[available_gas(11300000000)]
    fn game_test_magic_not_enough_mana() {
        let (actions, _dataActions, mut world) = prepare_object_test(MapObjectType::Army, ARMY_DESCRIPTION_ID2);

        world.write_model(@SpellDescription{id: 1, spell: SpellEnum::MagicDamage, cost: 11});
        world.write_model(@IntegerDescription{id: 1, value: 300});

        actions.fight_v2(Vec2{ x: 1, y: 1 }, 1);
    }
}
