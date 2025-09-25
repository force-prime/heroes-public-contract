use heroes::gameUtils::GameUtils;
use heroes::models::{UnitAbilityEnum, UnitDescription};

pub impl UnitAbilityEnumToIntImpl of Into<UnitAbilityEnum, u32> {
    fn into(self: UnitAbilityEnum) -> u32 {
        match (self) {
            UnitAbilityEnum::Undefined => 0,
            UnitAbilityEnum::IgnoreRanged => 1,
            UnitAbilityEnum::SplashDamage => 2
        }
    }
}

pub trait IHaveUnitAbility<T> {
    fn have_ability(self: @T, ability: UnitAbilityEnum) -> bool;
}

pub impl IHaveUnitAbilityImpl of IHaveUnitAbility<UnitDescription> {
    fn have_ability(self: @UnitDescription, ability: UnitAbilityEnum) -> bool {
        return (*self.unit_ability | ability.into()) == *self.unit_ability;    
    }
}
