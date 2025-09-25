use heroes::models::{PositionToCellData, ResourcesDescription, UnitShopDescription, ArmyDescription, MapObjectData, MapStartData, UnitDescription, StatsDescription, PlayerLevelData, ArtifactDescription, VisitableDescription, PortalData, HeroDescription, IntegerDescription, SpellDescription};

#[starknet::interface]
pub trait IMapdataActions<T> {
    fn upload_map(ref self: T, 
        cells: Array<PositionToCellData>, 
        mapObjects: Array<MapObjectData>, 
        mapData: MapStartData, 
        playerLevels: Array<PlayerLevelData>,
        portals: Array<PortalData>);

    fn upload_descriptions(ref self: T, 
        resources: Array<ResourcesDescription>, 
        unitShops: Array<UnitShopDescription>, 
        statDescriptions: Array<StatsDescription>, 
        armies: Array<ArmyDescription>, 
        units: Array<UnitDescription>, 
        artifacts: Array<ArtifactDescription>,
        visitables: Array<VisitableDescription>,
        heroes: Array<HeroDescription>, 
        spells: Array<SpellDescription>, 
        integerDescriptions: Array<IntegerDescription>);
}

#[dojo::contract]
mod mapdataActions {
    use heroes::models::{ResourcesDescription, UnitShopDescription, ArmyDescription, MapObjectData, MapStartData, PositionToCellData, UnitDescription, StatsDescription, PlayerLevelData, ArtifactDescription, VisitableDescription, PortalData, HeroDescription, IntegerDescription, SpellDescription};
    use heroes::map::Map;
    use super::IMapdataActions;
    use dojo::world::{WorldStorage};
    use dojo::model::{ModelStorage, Model};

    fn upload_array<T, +Model<T>, +Copy<T>, +Drop<T>>(ref world: WorldStorage, array: Array<T>) {
        let mut i: u32 = 0;

        loop {
            if i == array.len() {
                break ();
            }
            let cell = *array.at(i);
            world.write_model(@cell);

            i = i + 1;
        };
    }

    #[abi(embed_v0)]
    impl MapdataActionsImpl of IMapdataActions<ContractState> {
        fn upload_map(ref self: ContractState, cells: Array<PositionToCellData>, mapObjects: Array<MapObjectData>, mapData: MapStartData, playerLevels: Array<PlayerLevelData>, portals: Array<PortalData>) {
            let mut world = self.world_default();

            upload_array::<PositionToCellData>(ref world, cells);
            upload_array::<MapObjectData>(ref world, mapObjects);
            upload_array::<PlayerLevelData>(ref world, playerLevels);
            upload_array::<PortalData>(ref world, portals);

            world.write_model(@mapData);
        }

        fn upload_descriptions(ref self: ContractState, resources: Array<ResourcesDescription>, unitShops: Array<UnitShopDescription>, 
                statDescriptions: Array<StatsDescription>, armies: Array<ArmyDescription>, units: Array<UnitDescription>, 
                artifacts: Array<ArtifactDescription>, visitables: Array<VisitableDescription>,
                heroes: Array<HeroDescription>, 
                spells: Array<SpellDescription>, integerDescriptions: Array<IntegerDescription>) {
                    
            let mut world = self.world_default();                    

            upload_array::<ResourcesDescription>(ref world, resources);
            upload_array::<UnitShopDescription>(ref world, unitShops);
            upload_array::<StatsDescription>(ref world, statDescriptions);
            upload_array::<ArmyDescription>(ref world, armies);
            upload_array::<UnitDescription>(ref world, units);
            upload_array::<ArtifactDescription>(ref world, artifacts);
            upload_array::<VisitableDescription>(ref world, visitables);
            upload_array::<HeroDescription>(ref world, heroes);
            upload_array::<SpellDescription>(ref world, spells);
            upload_array::<IntegerDescription>(ref world, integerDescriptions);
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"heroes")
        }
    }
}

