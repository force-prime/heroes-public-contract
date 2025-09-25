use starknet::ContractAddress;
use heroes::utils::{Vec2};

#[derive(Serde, Copy, Drop, Introspect, Default, PartialEq, DojoStore)]
pub enum UnitAbilityEnum {
    #[default]
    Undefined,
    IgnoreRanged,
    SplashDamage
}

#[derive(Serde, Copy, Drop, Introspect, Default, PartialEq, DojoStore)]
pub enum SpellEnum {
    #[default]
    Undefined,
    MagicDamage,
    StatsBoost
}

#[derive(Serde, Copy, Drop, Introspect, Default, PartialEq, DojoStore)]
pub enum MapConditionsEnum {
    #[default]
    Undefined,
    KillBoss,
    Gold,
    Power,
    KillStacksOfUnit,
    CaptureObjects,
    VisitObjects,
    Score
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Default, DojoStore)]
pub enum PlayerGameState {
    #[default]
    Undefined,
    NotCompleted,
    Win,
    Loss
}

#[derive(Serde, Copy, Drop, Introspect, Default, DojoStore)]
pub enum MapObjectType {
    #[default]
    Undefined,
    Hero,
    Resource,
    Army,
    UnitShop,
    Mine,
    StatsBoost,
    Artifact,
    ResourceBuilding,
    Chest,
    Portal,
    PickableArmy
}

#[derive(Serde, Copy, Drop, Introspect, Default, DojoStore)]
pub enum CellType {
    #[default]
    Undefined,
    Road,
    Grass,
    Wall
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Default, DojoStore)]
pub enum UnitType {
    #[default]
    Undefined,
    Melee,
    Ranger
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Default, DojoStore)]
pub enum HeroStatsEnum {
    #[default]
    Undefined,
    Attack,
    Defence,
    Speed,
    Income,
    Wisdom
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Default, DojoStore)]
pub enum ArtifactSlotEnum {
    #[default]
    Undefined,
    Helm,
    Weapon,
    Armor,
    Shield,
    Boots,
    Item
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Default, DojoStore)]
pub enum ResourceEnum {
    #[default]
    Undefined,
    Gold,
    Exp
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct GlobalData {
    #[key]
    dummy: u32,

    pub game_id_counter: u32,
    version: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerGame {
    #[key]
    pub player: ContractAddress,

    pub state: PlayerGameState,
    pub game_id: u32,
    pub map_id: u32,
    pub hero_id: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerGameData {
    #[key]
    pub game_id: u32,

    pub hero_id: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerArtifacts {
    #[key]
    pub game_id: u32,

    pub count: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerArtifact {
    #[key]
    pub game_id: u32,
    #[key]
    pub index: u32,

    pub artifact: u32,
    pub slot_index: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerPosition {
    #[key]
    pub game_id: u32,
    pub position: Vec2
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerLevel {
    #[key]
    pub game_id: u32,
    pub exp: u32,
    pub level: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerStats {
    #[key]
    pub game_id: u32,
    pub stats: HeroStats
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerMovePoints {
    #[key]
    pub game_id: u32,
    pub move_points: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerScore {
    #[key]
    pub game_id: u32,
    pub score: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerDay {
    #[key]
    pub game_id: u32,
    pub day: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerBalance {
    #[key]
    pub game_id: u32,
    pub gold: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerIncome {
    #[key]
    pub game_id: u32,
    pub gold: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerMana {
    #[key]
    pub game_id: u32,
    pub mana: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerUnits {
    #[key]
    pub game_id: u32,

    pub units: ArmyUnits
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerAchievements {
    #[key]
    pub game_id: u32,

    pub achievement1: u32,
    pub achievement2: u32,
    pub achievement3: u32,
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct MapObjectRemoved {
    #[key]
    pub game_id: u32,
    #[key]
    pub id: u32,
    
    pub removed: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct MapObjectCaptured {
    #[key]
    pub game_id: u32,
    #[key]
    pub id: u32,
    
    pub player: ContractAddress,
    pub day: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct MapObjectVisited {
    #[key]
    pub game_id: u32,
    #[key]
    pub player: ContractAddress,
    #[key]
    pub id: u32,
    
    pub day: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct UnitShopState {
    #[key]
    pub game_id: u32,
    #[key]
    pub id: u32,
    
    pub last_growth_day: u32,
    pub units_count: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PositionToCellData {
    #[key]
    pub position: Vec2,
    pub cell_type: CellType,
    pub object_id: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct MapStartData {
    #[key]
    pub id: u32,
    
    pub position: Vec2,
    
    pub move_cost_road: u32,
    pub move_cost_grass: u32,
    
    pub score_per_day: u32,
    pub max_score_day: u32,
    pub gold_per_day: u32,
    pub move_points: u32,
    pub map_condition: MapCondition,
    pub achievements: MapAchievements,
    pub statsBoost: HeroStats,
    pub max_mana_coeff: u32
}

#[derive(Copy, Drop, Serde, Introspect, Default, DojoStore)]
pub struct MapAchievements {
    pub achievement1: MapCondition,
    pub achievement2: MapCondition,
    pub achievement3: MapCondition,
}

#[derive(Copy, Drop, Serde, Introspect, Default, DojoStore)]
pub struct MapCondition {
    pub condition1: MapConditionDescription,
    pub condition2: MapConditionDescription,
    pub condition3: MapConditionDescription
}

#[derive(Copy, Drop, Serde, Introspect, Default, DojoStore)]
pub struct MapConditionDescription {
    pub condition_type: MapConditionsEnum,
    pub data1: u32,
    pub data2: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PlayerLevelData {
    #[key]
    pub level: u32,
    pub exp: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct MapObjectData {
    #[key]
    pub id: u32,
    
    pub position: Vec2,
    pub obj_type: MapObjectType,
    pub description_id: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct UnitShopDescription {
    #[key]
    pub id: u32,
    pub unit_id: u32,
    pub price: u32,
    pub growth_per_week: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct ResourcesDescription {
    #[key]
    pub id: u32,

    pub res: Resources
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct StatsDescription {
    #[key]
    pub id: u32,

    pub stats: HeroStats
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct UnitDescription {
    #[key]
    pub id: u32,

    pub atk: u32,
    pub hp: u32,
    pub unit_type: UnitType,
    pub unit_ability: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct ArmyDescription {
    #[key]
    pub id: u32,

    pub units: ArmyUnitsSpread
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct VisitableDescription {
    #[key]
    pub id: u32,

    pub delay: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct ArtifactDescription {
    #[key]
    pub id: u32,

    pub slot: ArtifactSlotEnum
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct SpellDescription {
    #[key]
    pub id: u32,

    pub cost: u32,
    pub spell: SpellEnum
}


#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct IntegerDescription {
    #[key]
    pub id: u32,

    pub value: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct HeroDescription {
    #[key]
    pub id: u32,

    pub units: ArmyUnits,
    pub stats: HeroStats
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct PortalData {
    #[key]
    pub id: u32,

    pub position: Vec2,
}

#[derive(Copy, Drop, Serde, Introspect, Default, DojoStore)]
pub struct Resources {
    pub gold: u32,
    pub exp: u32
}

#[derive(Copy, Drop, Serde, Introspect, Default, DojoStore)]
pub struct HeroStats {
    pub attack: u32,
    pub defence: u32,
    pub speed: u32,
    pub income: u32,
    pub wisdom: u32
}

#[derive(Copy, Drop, Serde, Introspect, Default, DojoStore)]
pub struct ArmyUnits {
    pub unit1_id: u32,
    pub unit1_count: u32,
    pub unit2_id: u32,
    pub unit2_count: u32,
    pub unit3_id: u32,
    pub unit3_count: u32,
    pub unit4_id: u32,
    pub unit4_count: u32,
    pub unit5_id: u32,
    pub unit5_count: u32,
}

#[derive(Copy, Drop, Serde, Introspect, Default, DojoStore)]
pub struct ArmyUnitsSpread {
    pub unit1_id: u32,
    pub unit1_min: u32, pub unit1_max: u32,
    pub unit2_id: u32,
    pub unit2_min: u32, pub unit2_max: u32,
    pub unit3_id: u32,
    pub unit3_min: u32, pub unit3_max: u32,
    pub unit4_id: u32,
    pub unit4_min: u32, pub unit4_max: u32,
    pub unit5_id: u32,
    pub unit5_min: u32, pub unit5_max: u32,
}
