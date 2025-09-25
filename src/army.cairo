
use heroes::models::{ArmyUnits, HeroStats};

#[derive(Copy, Drop, Serde)]
pub struct UnitCount {
    pub id: u32,
    pub count: u32
}

#[derive(Drop, Serde, Clone)]
pub struct Army {
    pub units: Array<UnitCount>,
    pub stats: HeroStats
}

#[generate_trait]
pub impl ArmyTraitsImpl of ArmyTraits {
    fn with_new_units(self: @Army, units: Array<UnitCount>) -> Army {
        return Army {
            units: units,
            stats: self.stats.clone()
        };
    }

    fn with_new_stats(self: @Army, stats: HeroStats) -> Army {
        return Army {
            units: self.units.clone(),
            stats: stats
        };
    }

    fn is_empty(self: ArmyUnits) -> bool {
        if self.unit1_id != 0 && self.unit1_count != 0 {
            return false;
        }
        if self.unit2_id != 0 && self.unit2_count != 0 {
            return false;
        }
        if self.unit3_id != 0 && self.unit3_count != 0 {
            return false;
        }
        if self.unit4_id != 0 && self.unit4_count != 0 {
            return false;
        }
        if self.unit5_id != 0 && self.unit5_count != 0 {
            return false;
        }
        return true;
    }

    fn get_unit_count(self: @Army, unitId: u32) -> u32{
        let mut i = 0;
        let mut result = 0;
        while i < self.units.len() {
            let unit = *self.units.at(i);
            if unit.id == unitId {
                result = unit.count;
                break;
            };
            i = i + 1;
        };
        return result;
    }

    fn add_army(ref army: ArmyUnits, add: ArmyUnits) {
        Self::add_units(ref army, add.unit1_id, add.unit1_count);
        Self::add_units(ref army, add.unit2_id, add.unit2_count);
        Self::add_units(ref army, add.unit3_id, add.unit3_count);
        Self::add_units(ref army, add.unit4_id, add.unit4_count);
        Self::add_units(ref army, add.unit5_id, add.unit5_count);
    }

    fn add_units(ref army: ArmyUnits, unit_id: u32, count: u32) {
        if unit_id == 0 || count == 0 {
            return;
        }

        if army.unit1_id == unit_id {
            army.unit1_count = army.unit1_count + count;
            return;
        }
        if army.unit2_id == unit_id {
            army.unit2_count = army.unit2_count + count;
            return;
        }
        if army.unit3_id == unit_id {
            army.unit3_count = army.unit3_count + count;
            return;
        }
        if army.unit4_id == unit_id {
            army.unit4_count = army.unit4_count + count;
            return;
        }
        if army.unit5_id == unit_id {
            army.unit5_count = army.unit5_count + count;
            return;
        }

        if army.unit1_id == 0 {
            army.unit1_id = unit_id;
            army.unit1_count = count;
            return;
        }
        if army.unit2_id == 0 {
            army.unit2_id = unit_id;
            army.unit2_count = count;
            return;
        }
        if army.unit3_id == 0 {
            army.unit3_id = unit_id;
            army.unit3_count = count;
            return;
        }
        if army.unit4_id == 0 {
            army.unit4_id = unit_id;
            army.unit4_count = count;
            return;
        }
        if army.unit5_id == 0 {
            army.unit5_id = unit_id;
            army.unit5_count = count;
            return;
        }

        panic!("army is already full");
    }
}

pub impl ArmyIntoImpl of Into<Army, Array<UnitCount>> {
    fn into(self: Army) -> Array<UnitCount> {
        return self.units.clone();
    }
}

pub impl ArmyIntoImpl2 of Into<Army, ArmyUnits> {
    fn into(self: Army) -> ArmyUnits {
        return self.units.into();
    }
}

pub impl ArmyUnitsIntoImpl of Into<ArmyUnits, Array<UnitCount>> {
    fn into(self: ArmyUnits) -> Array<UnitCount> {
        let mut result = array![];

        if self.unit1_count > 0 && self.unit1_id > 0 {
            result.append(UnitCount {id: self.unit1_id, count: self.unit1_count});
        }
        if self.unit2_count > 0 && self.unit2_id > 0 {
            result.append(UnitCount {id: self.unit2_id, count: self.unit2_count});
        }
        if self.unit3_count > 0 && self.unit3_id > 0 {
            result.append(UnitCount {id: self.unit3_id, count: self.unit3_count});
        }
        if self.unit4_count > 0 && self.unit4_id > 0 {
            result.append(UnitCount {id: self.unit4_id, count: self.unit4_count});
        }
        if self.unit5_count > 0 && self.unit5_id > 0 {
            result.append(UnitCount {id: self.unit5_id, count: self.unit5_count});
        }

        return result;
    }
}

pub impl ArrayUnitCountIntoImpl of Into<Array<UnitCount>, ArmyUnits> {
    fn into(self: Array<UnitCount>) -> ArmyUnits {
        let mut result: ArmyUnits = Default::default();
        let len = self.len();

        if len > 0 {
            let unitCount = *self.at(0);
            result.unit1_id = unitCount.id;
            result.unit1_count = unitCount.count;
        }

        if len > 1 {
            let unitCount = *self.at(1);
            result.unit2_id = unitCount.id;
            result.unit2_count = unitCount.count;
        }

        if len > 2 {
            let unitCount = *self.at(2);
            result.unit3_id = unitCount.id;
            result.unit3_count = unitCount.count;
        }

        if len > 3 {
            let unitCount = *self.at(3);
            result.unit4_id = unitCount.id;
            result.unit4_count = unitCount.count;
        }

        if len > 4 {
            let unitCount = *self.at(4);
            result.unit5_id = unitCount.id;
            result.unit5_count = unitCount.count;
        }

        if len > 5 {
            panic!("incorrect UnitCount size");
        }

        return result;
    }
}