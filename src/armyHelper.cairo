use heroes::models::{ArmyDescription, MapObjectData, ArmyUnits, ArmyUnitsSpread};
use heroes::random::Random;
use heroes::gameUtils::GameUtils;
use heroes::army::{Army, ArmyUnitsIntoImpl};
use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl ArmyHelper of ArmyHelperTraits {
    fn get_army_from_description(world: WorldStorage, player: ContractAddress, obj: MapObjectData) -> Army {
        let game_id = GameUtils::get_game_id(world, player);

        let armySpread: ArmyDescription = world.read_model(obj.description_id);
        let units = armySpread.units;

        assert(units.unit1_id != 0, 'empty army description');

        let seed = game_id + obj.id;

        let units = Self::get_army_from_spread(units, seed);

        return Army {units: units.into(), stats: Default::default()};
    }

    fn get_army_from_spread(units: ArmyUnitsSpread, seed: u32) -> ArmyUnits {
        let count1 = Random::random_range(seed, units.unit1_min, units.unit1_max);
        let count2 = Random::random_range(seed, units.unit2_min, units.unit2_max);
        let count3 = Random::random_range(seed, units.unit3_min, units.unit3_max);
        let count4 = Random::random_range(seed, units.unit4_min, units.unit4_max);
        let count5 = Random::random_range(seed, units.unit5_min, units.unit5_max);

        let army: ArmyUnits = ArmyUnits {
            unit1_id: units.unit1_id,
            unit1_count: count1,
            unit2_id: units.unit2_id,
            unit2_count: count2,
            unit3_id: units.unit3_id,
            unit3_count: count3,
            unit4_id: units.unit4_id,
            unit4_count: count4,
            unit5_id: units.unit5_id,
            unit5_count: count5,
        };

        return army;
    }
}

#[cfg(test)]
mod tests {
    use super::{ArmyHelper};
    use heroes::models::{ArmyUnitsSpread};

    #[test]
    #[available_gas(2000000)]
    fn army_from_spread_test() {
        let mut spread: ArmyUnitsSpread = Default::default();
        spread.unit1_id = 1;
        spread.unit1_min = 10;
        spread.unit1_max = 100;

        spread.unit2_id = 2;
        spread.unit2_min = 66;
        spread.unit2_max = 66;

        spread.unit3_id = 3;
        spread.unit3_min = 0;
        spread.unit3_max = 666;

        let army = ArmyHelper::get_army_from_spread(spread, 16);

        assert(army.unit1_id == 1, 'incorrect unit1 id');
        assert(army.unit2_id == 2, 'incorrect unit2 id');
        assert(army.unit3_id == 3, 'incorrect unit3 id');

        assert(army.unit1_count == 92, 'incorrect unit1 id');
        assert(army.unit2_count == 66, 'incorrect unit2 id');
        assert(army.unit3_count == 514, 'incorrect unit3 id');
    }
}