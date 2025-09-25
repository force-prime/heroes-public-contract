use heroes::gameUtils::GameUtils;
use heroes::army::{Army, ArmyTraits};
use heroes::heroStats::{HeroStatsTrait};
use heroes::models::{HeroStats, SpellDescription, SpellEnum, IntegerDescription, StatsDescription};
use heroes::battle::{ArmyIArmyInfoProviderImpl};
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl Spells of SpellsTraits {
    fn calculateArmiesAfterSpell(spellDescription: SpellDescription, world: WorldStorage, attacker: @Army, defender: @Army) -> (@Army, @Army) {
        match spellDescription.spell {
            SpellEnum::Undefined => (attacker, defender),
            SpellEnum::MagicDamage => Self::applyMagicDamage(spellDescription, world, attacker, defender),
            SpellEnum::StatsBoost => Self::applyStatsBoost(spellDescription, world, attacker, defender),
        }  
    }

    fn applyMagicDamage(spellDescription: SpellDescription, world: WorldStorage, attacker: @Army, defender: @Army) -> (@Army, @Army) {
        let description: IntegerDescription = world.read_model(spellDescription.id);
        let damage = description.value;

        // assert(damage > 0, 'Zero damage');

        let defenderAfterMagic = defender.calculateAfterMagicDamage(world, damage);

        return (attacker, @defenderAfterMagic);
    }

    fn applyStatsBoost(spellDescription: SpellDescription, world: WorldStorage, attacker: @Army, defender: @Army) -> (@Army, @Army) {
        let description: StatsDescription = world.read_model(spellDescription.id);
        assert(!description.stats.is_empty(), 'Zero stats');

        let mut newStats: HeroStats = attacker.stats.clone();
        newStats.add(description.stats);

        let attackerUpdated = attacker.with_new_stats(newStats);

        return (@attackerUpdated, defender);
    }
}
