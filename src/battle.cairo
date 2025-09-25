use heroes::models::{HeroStats, HeroStatsEnum, ArmyUnits, UnitDescription, UnitType, MapStartData, UnitAbilityEnum};
use heroes::heroStats::HeroStatsTrait;
use heroes::math::Math;
use heroes::gameUtils::GameUtils;
use heroes::unitAbilities::IHaveUnitAbility;
use heroes::army::{Army, UnitCount, ArmyIntoImpl, ArmyUnitsIntoImpl, ArrayUnitCountIntoImpl, ArmyTraits};
use core::traits::Into;

use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

pub trait IArmyInfoProvider<TProvider> {
    fn calculateUnitPower(self: @TProvider, enemy: Option<@Army>, unitDescription: UnitDescription, pctBoost: HeroStats, count: u32) -> u32;
    fn calculateUnitAttackPctModifier(self: @TProvider, enemy: @Army, unitDescription: UnitDescription) -> u32;
    fn calculatePower(self: @TProvider, world: WorldStorage) -> u32;
    fn calculatePowerVsEnemy(self: @TProvider, enemy: Option<@Army>, world: WorldStorage) -> u32;
    fn calculateRangedDamage(self: @TProvider, enemy: @Army, world: WorldStorage) -> u32;
    fn calculateAfterRanged(self: @TProvider, world: WorldStorage, attacker: @Army) -> Army;
    fn calculateAfterMagicDamage(self: @TProvider, world: WorldStorage, damage: u32) -> Army;
}

pub impl ArmyIArmyInfoProviderImpl of IArmyInfoProvider<Army> {
    fn calculateUnitPower(self: @Army, enemy: Option<@Army>, unitDescription: UnitDescription, pctBoost: HeroStats, count: u32) -> u32 {
        let c1 = self.stats.get_total_pct_with_coeff(pctBoost, HeroStatsEnum::Attack) * 
            self.stats.get_total_pct_with_coeff(pctBoost, HeroStatsEnum::Defence);

        let attackPctModifier = match (enemy) {
            Option::None => 100,
            Option::Some(e) => self.calculateUnitAttackPctModifier(e, unitDescription),
        };

        let c2 = attackPctModifier * unitDescription.atk * unitDescription.hp;
        let c3 = count * count;
        let c4: u64 = 100 * 100 * 100;
        let power2: u64 = (c1.into() * c2.into() * c3.into()) / c4;
        return Math::sqrt(power2).try_into().unwrap();
    }

    fn calculateUnitAttackPctModifier(self: @Army, enemy: @Army, unitDescription: UnitDescription) -> u32 {
        if unitDescription.have_ability(UnitAbilityEnum::SplashDamage) { 
            return 100 * enemy.units.len();
        }
        return 100;
    }

    fn calculatePowerVsEnemy(self: @Army, enemy: Option<@Army>, world: WorldStorage) -> u32 {
        let mut i: u32 = 0;
        let mut power = 0;
        let army = self.units;

        let map_id = GameUtils::get_map_id(world);
        let startData: MapStartData = world.read_model(map_id);

        loop {
            if i == army.len() {
                break ();
            }

            let unitCount = *army.at(i);
            let unitDescription: UnitDescription = world.read_model(unitCount.id);
            power = power + self.calculateUnitPower(enemy, unitDescription, startData.statsBoost, unitCount.count);

            i = i + 1;
        };

        return power;
    }

    fn calculatePower(self: @Army, world: WorldStorage) -> u32 {
        return self.calculatePowerVsEnemy(Option::None, world);
    }

    fn calculateRangedDamage(self: @Army, enemy: @Army, world: WorldStorage) -> u32 {
        let mut i: u32 = 0;
        let mut damage: u32 = 0;

        let map_id = GameUtils::get_map_id(world);
        let startData: MapStartData = world.read_model(map_id);

        let army = self.units;
        loop {
            if i == army.len() {
                break ();
            }

            let unitCount = *army.at(i);

            let unitDescription: UnitDescription = world.read_model(unitCount.id);

            if unitDescription.unit_type == UnitType::Ranger {
                let attackPctModifier = self.calculateUnitAttackPctModifier(enemy, unitDescription);  
                damage = damage + attackPctModifier * unitCount.count * unitDescription.atk;
            }

            i = i + 1;
        };

        return (self.stats.get_total_pct_with_coeff(startData.statsBoost, HeroStatsEnum::Attack) * damage) / (100 * 100);
    }

    fn calculateAfterMagicDamage(self: @Army, world: WorldStorage, damage: u32) -> Army {
        let units = self.units;
        let defSize = units.len();

        if defSize == 0 {
            return self.with_new_units(array![]);
        }
        
        let mut result = array![];

        let mut i: u32 = 0;
        while i < defSize {
            let unitCount = *units.at(i);
            let count = unitCount.count;

            let unitDescription: UnitDescription = world.read_model(unitCount.id);
            let killCount = damage / unitDescription.hp;

            if killCount < count {
                result.append(UnitCount {id: unitCount.id, count: count - killCount});
            };

            i = i + 1;
        };

        return self.with_new_units(result);
    }

    fn calculateAfterRanged(self: @Army, world: WorldStorage, attacker: @Army) -> Army {
        let damage = attacker.calculateRangedDamage(self, world);

        let units = self.units;
        let defSize = units.len();

        if defSize == 0 {
            return self.with_new_units(array![]);
        }
        
        let damagePerStack = damage / defSize;

        let map_id = GameUtils::get_map_id(world);
        let startData: MapStartData = world.read_model(map_id);

        let mut i: u32 = 0;

        let mut result = array![];

        loop {
            if i == defSize {
                break ();
            }

            let unitCount = *units.at(i);
            let count = unitCount.count;

            let unitDescription: UnitDescription = world.read_model(unitCount.id);
            let mut killCount = 0;

            if !unitDescription.have_ability(UnitAbilityEnum::IgnoreRanged) {
                let stackHP = (self.stats.get_total_pct_with_coeff(startData.statsBoost, HeroStatsEnum::Defence) * unitDescription.hp * count) / 100;
                killCount = (damagePerStack * count) / stackHP;
            }

            if killCount < count {
                result.append(UnitCount {id: unitCount.id, count: count - killCount});
            };

            i = i + 1;
        };

        return self.with_new_units(result);
    }
}

#[generate_trait]
pub impl Battle of BattleTraits {
    fn calculate_battle(world: WorldStorage, attacker: @Army, defender: @Army) -> (ArmyUnits, ArmyUnits) {
        let attackerAfterRanged = @attacker.calculateAfterRanged(world, defender);
        let defenderAfterRanged = @defender.calculateAfterRanged(world, attacker);

        let attackerArmyLeft = Self::calculate_army_left_after_attack(world, attackerAfterRanged, defenderAfterRanged);
        let defenderArmyLeft = Self::calculate_army_left_after_attack(world, defenderAfterRanged, attackerAfterRanged);

        return (attackerArmyLeft.into(), defenderArmyLeft.into());
    }

    fn calculate_army_left_after_attack(world: WorldStorage, attacker: @Army, defender: @Army) -> Array<UnitCount> {
        let attackerPower = attacker.calculatePowerVsEnemy(Option::Some(defender), world);

        if attackerPower == 0 {
            return array![];
        }

        let attackerUnits = attacker.units;

        let defenderPower = defender.calculatePowerVsEnemy(Option::Some(attacker), world);
        let c100: u64 = ((defenderPower.into() * 100) / attackerPower.into());
        let c100_2 = c100 * c100;
        
        let mut i: u32 = 0;

        let mut result = array![];

        loop {
            if i == attackerUnits.len() {
                break ();
            }

            let unitCount = *attackerUnits.at(i);
        
            let killCount: u32 = (c100_2 * unitCount.count.into() / (100 * 100)).try_into().unwrap();
            if killCount < unitCount.count {
                result.append(UnitCount {id: unitCount.id, count: unitCount.count - killCount});
            };

            i = i + 1;
        };

        return result;
    }
} 

#[cfg(test)]
mod tests {
    use heroes::battle::IArmyInfoProvider;

    // import models
    use heroes::models::{UnitDescription, UnitType, ArmyUnits, MapStartData, HeroDescription, UnitAbilityEnum};
    use heroes::gameState::GameState;
    use heroes::gameUtils::GameUtils;
    use heroes::heroStats::HeroStatsTrait;
    use heroes::unitAbilities::{UnitAbilityEnumToIntImpl};
    use heroes::army::{Army, UnitCount, ArmyIntoImpl, ArmyUnitsIntoImpl, ArrayUnitCountIntoImpl, ArmyTraits};
    use super::{Battle};

    use heroes::mapdataActions::{IMapdataActionsDispatcherTrait};

    use heroes::testBase::tests::*;
    use dojo::world::{WorldStorage};

    fn prepare_battle_test() -> WorldStorage {
        let (mut world, _, mapdataActions_system) = start_testing();

        mapdataActions_system.upload_map(array![], array![], MapStartData {
            id: 0,
    
            position: Default::default(),
            move_points: 0,
            move_cost_road: 0,
            move_cost_grass: 0,
            score_per_day: 0,
            max_score_day: 0,
            gold_per_day: 0,
            map_condition: Default::default(),
            achievements: Default::default(),

            statsBoost: HeroStatsTrait::create(5, 5),
            max_mana_coeff: 100
        }, array![], array![]);

        let caller = starknet::contract_address_const::<1>();
        starknet::testing::set_caller_address(caller);

        let mut units: ArmyUnits = Default::default();
        units.unit1_id = 1;
        units.unit1_count = 1;


        mapdataActions_system.upload_descriptions(array! [], array! [], array![], array![],
            array![
                    UnitDescription {id: 1, atk: 2, hp: 5, unit_type: UnitType::Ranger, unit_ability: 0},
                    UnitDescription {id: 2, atk: 1, hp: 25, unit_type: UnitType::Melee, unit_ability: 0},
                    UnitDescription {id: 3, atk: 5, hp: 5, unit_type: UnitType::Melee, unit_ability: UnitAbilityEnum::IgnoreRanged.into()},
                    UnitDescription {id: 4, atk: 5, hp: 5, unit_type: UnitType::Ranger, unit_ability: UnitAbilityEnum::SplashDamage.into()},

                    UnitDescription {id: 101, atk: 3, hp: 12, unit_type: UnitType::Melee, unit_ability: 0},
                    UnitDescription {id: 102, atk: 5, hp: 20, unit_type: UnitType::Ranger, unit_ability: 0},
                    UnitDescription {id: 103, atk: 4, hp: 36, unit_type: UnitType::Melee, unit_ability: 0},
                    UnitDescription {id: 104, atk: 15, hp: 60, unit_type: UnitType::Melee, unit_ability: 0},
                    UnitDescription {id: 105, atk: 12, hp: 27, unit_type: UnitType::Ranger, unit_ability: 0},
                    UnitDescription {id: 201, atk: 2, hp: 8, unit_type: UnitType::Melee, unit_ability: 0},
                  ], array![], array![],
                array![
                    HeroDescription {id: 1, units: units, stats: Default::default()}
                ], 
                array![], array![]);

        GameState::start_game(ref world, caller, 0, 1, 1);

        return world;
    }

    #[test]
    #[available_gas(2000000)]
    fn into_test() {
        let army1: ArmyUnits = ArmyUnits {
            unit1_id: 1, unit1_count: 5,
            unit2_id: 2, unit2_count: 10,
            unit3_id: 3, unit3_count: 15,
            unit4_id: 0, unit4_count: 0,
            unit5_id: 0, unit5_count: 0
        };
    
        let armyCount: Array<UnitCount> = array![UnitCount {id: 1, count: 5}, UnitCount {id: 2, count: 8}];
    
        let army1IntoArmyCount: Array<UnitCount> = army1.into();
        assert(army1IntoArmyCount.len() == 3, 'invalid len');
        let unit3 = *army1IntoArmyCount.at(2);
        assert(unit3.id == 3, 'invalid id');
        assert(unit3.count == 15, 'invalid count');
    
        let armyCountIntoArmyUnits: ArmyUnits = armyCount.into();
        assert(armyCountIntoArmyUnits.unit2_id == 2, 'invalid id');
        assert(armyCountIntoArmyUnits.unit2_count == 8, 'invalid count');
        assert(armyCountIntoArmyUnits.unit3_id == 0, 'invalid id');
        assert(armyCountIntoArmyUnits.unit3_count == 0, 'invalid count');
    }
  
    #[test]
    #[available_gas(1300000000)]
    fn test_Army() {
        let world = prepare_battle_test();

        let armyCount: Array<UnitCount> = array![UnitCount {id: 1, count: 5}, UnitCount {id: 2, count: 8}];

        let mut army = Army {units: armyCount, stats: HeroStatsTrait::create(0, 0)};
        
        assert(army.calculatePower(world) == 15 + 40, 'incorrect army power');
        assert(army.calculateRangedDamage(@army, world) == 2 * 5, 'incorrect ranged damage');

        army.stats = HeroStatsTrait::create(5, 5);

        assert(army.calculatePower(world) == 19 + 50, '2: incorrect army power');
        assert(army.calculateRangedDamage(@army, world) == 12, '2: incorrect ranged damage');
    }

    #[test]
    #[available_gas(1300000000)]
    fn test_battle_logic() {
        let world = prepare_battle_test();

        let armyCount: Array<UnitCount> = array![UnitCount {id: 1, count: 20}, UnitCount {id: 2, count: 20}];
        let armyCount2: Array<UnitCount> = array![UnitCount {id: 1, count: 20}, UnitCount {id: 2, count: 10}];
        let armyCount3: Array<UnitCount> = array![UnitCount {id: 1, count: 10000}, UnitCount {id: 2, count: 10000}];

        let stats = HeroStatsTrait::create(0, 0);

        let mut army1 = Army {units: armyCount, stats: stats};
        let mut army2 = Army {units: armyCount2, stats: stats};
        let army3 = Army {units: armyCount3, stats: stats};

        let defenderLeft = army1.calculateAfterRanged(world, @army2);
        let defenderLeftAsArmy: ArmyUnits = defenderLeft.into();

        assert(defenderLeftAsArmy.unit1_id == 1, 'incorrect unit id1');
        assert(defenderLeftAsArmy.unit2_id == 2, 'incorrect unit id2');
        assert(defenderLeftAsArmy.unit1_count == 16, 'incorrect count id1');
        assert(defenderLeftAsArmy.unit2_count == 20, 'incorrect count id2');

        army2.stats = HeroStatsTrait::create(5, 5);

        let defenderLeft = army1.calculateAfterRanged(world, @army2);
        let defenderLeftAsArmy: ArmyUnits = defenderLeft.into();

        assert(defenderLeftAsArmy.unit1_count == 15, '2: incorrect count id1');
        assert(defenderLeftAsArmy.unit2_count == 19, '2: incorrect count id2');

        let (army2Left, army3Left) = Battle::calculate_battle(world, @army2, @army3);

        assert(army2Left.is_empty(), 'army3Left not empty');

        assert(!army3Left.is_empty(), 'shouldBeEmpty is empty');
        assert(army3Left.unit1_count == 10000 - 5, 'army3Left count1 incorrect');
        assert(army3Left.unit2_count == 10000 - 1, 'army3Left count2 incorrect');
    }

    #[test]
    #[available_gas(3000000000)]
    fn test_battle_logic2() {
        let world = prepare_battle_test();

        let armyCount: Array<UnitCount> = array![UnitCount {id: 1, count: 101}, UnitCount {id: 2, count: 60}];
        let armyCount2: Array<UnitCount> = array![UnitCount {id: 1, count: 60}, UnitCount {id: 2, count: 101}];

        let mut army1 = Army {units: armyCount, stats: HeroStatsTrait::create(4, 2)};
        let mut army2 = Army {units: armyCount2, stats: HeroStatsTrait::create(2, 4)};

        //let defender1Left = army1.calculateAfterRanged(world, @army2);
        //let defender2Left = army2.calculateAfterRanged(world, @army1);

        //defender1Left.units.print();
        //defender2Left.units.print();

        let (army1Left, army2Left) = Battle::calculate_battle(world, @army1, @army2);

        //army2Left.unit1_count.print();        
        //army2Left.unit2_count.print();

        assert(army1Left.is_empty(), 'army1 should be empty');
        assert(army2Left.unit1_count == 6, 'army2Left count1 incorrect');
        assert(army2Left.unit2_count == 14, 'army2Left count2 incorrect');
    }

    #[test]
    #[available_gas(3000000000)]
    fn test_battle_logic3() {
        let world = prepare_battle_test();

        let armyCount: Array<UnitCount> = array![UnitCount {id: 1, count: 10}, UnitCount {id: 2, count: 10}];
        let armyCount2: Array<UnitCount> = array![UnitCount {id: 3, count: 20}];

        let army1 = Army {units: armyCount, stats: HeroStatsTrait::create(0, 0)};
        let army2 = Army {units: armyCount2, stats: HeroStatsTrait::create(0, 0)};

        //let defender1Left = army1.calculateAfterRanged(world, @army2);
        //let defender2Left = army2.calculateAfterRanged(world, @army1);

        //defender1Left.units.print();
        //defender2Left.units.print();

        let (army1Left, army2Left) = Battle::calculate_battle(world, @army1, @army2);

        //army2Left.unit1_count.print();        
        //army2Left.unit2_count.print();

        assert(army1Left.is_empty(), 'army1 should be empty');
        assert(army2Left.unit1_count == 7, 'army2Left count1 incorrect');
    }

    #[test]
    #[available_gas(3000000000)]
    fn test_battle_logic4() {
        let world = prepare_battle_test();

        let armyCount: Array<UnitCount> = array![UnitCount {id: 1, count: 10}, UnitCount {id: 2, count: 10}];
        let armyCount2: Array<UnitCount> = array![UnitCount {id: 4, count: 20}];

        let army1 = Army {units: armyCount, stats: HeroStatsTrait::create(0, 0)};
        let army2 = Army {units: armyCount2, stats: HeroStatsTrait::create(0, 0)};

        //let defender1Left = army1.calculateAfterRanged(world, @army2);
        //let defender2Left = army2.calculateAfterRanged(world, @army1);

        //defender1Left.units.print();
        //defender2Left.units.print();

        let (army1Left, army2Left) = Battle::calculate_battle(world, @army1, @army2);

        //army2Left.unit1_count.print();        
        //army2Left.unit2_count.print();

        assert(army1Left.is_empty(), 'army1 should be empty');
        assert(army2Left.unit1_count == 14, 'army2Left count1 incorrect');
    }

    #[test]
    #[available_gas(3000000000)]
    fn test_battle_logic5() {
        let world = prepare_battle_test();
        
        let armyCount: Array<UnitCount> = array![
            UnitCount {id: 102, count: 34},
            UnitCount {id: 103, count: 44},
            UnitCount {id: 104, count: 49},
            UnitCount {id: 105, count: 7},
        ];

        let armyCount2: Array<UnitCount> = array![
            UnitCount {id: 201, count: 70}];

        let mut army1 = Army {units: armyCount, stats: HeroStatsTrait::create(24, 16)};
        let mut army2 = Army {units: armyCount2, stats: HeroStatsTrait::create(0, 0)};

        let defender2Left = army2.calculateAfterRanged(world, @army1);
        let defenderLeftAsArmy: ArmyUnits = defender2Left.into();

        assert(defenderLeftAsArmy.unit1_count == 1, 'incorrect count id1');

        let (army1Left, army2Left) = Battle::calculate_battle(world, @army1, @army2);
   
        assert(army2Left.is_empty(), 'army1 should be empty');
        assert(army1Left.unit1_count == 34, 'army2Left count1 incorrect');
        assert(army1Left.unit4_count == 7, 'army2Left count4 incorrect');
    }

    #[test]
    #[available_gas(3000000000)]
    fn test_battle_logic6() {
        let world = prepare_battle_test();

        let armyCount: Array<UnitCount> = array![UnitCount {id: 1, count: 20}, UnitCount {id: 2, count: 20}];

        let stats = HeroStatsTrait::create(0, 0);

        let army1 = Army {units: armyCount, stats: stats};

        let army1AfterMagic = army1.calculateAfterMagicDamage(world, 24);

        assert!(army1AfterMagic.get_unit_count(1) == 20 - 4, "incorrect id1 count = {}", army1AfterMagic.get_unit_count(1));
        assert!(army1AfterMagic.get_unit_count(2) == 20 - 0, "incorrect id2 count = {}", army1AfterMagic.get_unit_count(2));
    }
}
