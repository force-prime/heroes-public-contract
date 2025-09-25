use heroes::models::{HeroStats, HeroStatsEnum};

#[generate_trait]
pub impl HeroStatsTraitImpl of HeroStatsTrait {
    fn is_empty(self: HeroStats) -> bool {
        if self.attack != 0 {
            return false;
        }
        if self.defence != 0 {
            return false;
        }
        if self.speed != 0 {
            return false;
        }
        if self.income != 0 {
            return false;
        }
        if self.wisdom != 0 {
            return false;
        }
        return true;
    }
    
    fn add(ref self: HeroStats, stats: HeroStats) {
        self.attack = self.attack + stats.attack;
        self.defence = self.defence + stats.defence;
        self.speed = self.speed + stats.speed;
        self.income = self.income + stats.income;
        self.wisdom = self.wisdom + stats.wisdom;
    }

    fn sub(ref self: HeroStats, stats: HeroStats) {
        self.attack = self.attack - stats.attack;
        self.defence = self.defence - stats.defence;
        self.speed = self.speed - stats.speed;
        self.income = self.income - stats.income;
        self.wisdom = self.wisdom - stats.wisdom;
    }

    fn add_stat(ref self: HeroStats, stat: HeroStatsEnum, value: u32) {
        match stat {
            HeroStatsEnum::Undefined => panic!("Incorrect hero stat"),
            HeroStatsEnum::Attack => self.attack = self.attack + value,
            HeroStatsEnum::Defence => self.defence = self.defence + value,
            HeroStatsEnum::Speed => self.speed = self.speed + value,
            HeroStatsEnum::Income => self.income = self.income + value,
            HeroStatsEnum::Wisdom => self.wisdom = self.wisdom + value
        }  
    }

    fn get_stat(self: @HeroStats, stat: HeroStatsEnum) -> u32 {
        match stat {
            HeroStatsEnum::Undefined => panic!("Incorrect hero stat"),
            HeroStatsEnum::Attack => *self.attack,
            HeroStatsEnum::Defence => *self.defence,
            HeroStatsEnum::Speed => *self.speed,
            HeroStatsEnum::Income => *self.income,
            HeroStatsEnum::Wisdom => *self.wisdom
        }  
    }

    fn get_total_pct_with_coeff(self: @HeroStats, coeff: HeroStats, stat: HeroStatsEnum) -> u32 {
        return 100 + self.get_stat(stat) * coeff.get_stat(stat);
    }

    fn create(attack: u32, defence: u32) -> HeroStats {
        let mut stats: HeroStats = Default::default();
        stats.attack = attack;
        stats.defence = defence;
        return stats;
    }

    fn create_single(stat: HeroStatsEnum, value: u32) -> HeroStats {
        let mut stats: HeroStats = Default::default();
        stats.add_stat(stat, value);
        return stats;
    }
}

#[cfg(test)]
mod tests {
    use super::{HeroStatsTrait};
    use heroes::models::{HeroStatsEnum};

    #[test]
    #[available_gas(2000000)]
    fn HeroStatsTraitImpl_test() {
        let mut stats = HeroStatsTrait::create(2, 12);
        let mut statsToAdd = HeroStatsTrait::create_single(HeroStatsEnum::Speed, 3);
        stats.add_stat(HeroStatsEnum::Attack, 2);
        stats.add(statsToAdd);

        assert(stats.attack == 2 + 2, 'attack incorrect');
        assert(stats.defence == 12 + 0, 'defence incorrect');
        assert(stats.speed == 0 + 3, 'speed incorrect');

        assert(stats.get_stat(HeroStatsEnum::Defence) == stats.defence, 'incorrect defence');
    }
}

