use heroes::models::{UnitShopState, UnitShopDescription};

#[generate_trait]
pub impl MapObjectsHelpers of MapObjectsHelpersTraits {
    fn get_max_units_to_buy(shopState: UnitShopState, shopDescription: UnitShopDescription, currentDay: u32) -> u32 {
        let lastGrowthWeek = (shopState.last_growth_day - 1) / 7 + 1;
        let currentWeek = (currentDay - 1) / 7 + 1;
        let weeksPassed = currentWeek - lastGrowthWeek;

        return shopState.units_count + weeksPassed * shopDescription.growth_per_week;
    }
}