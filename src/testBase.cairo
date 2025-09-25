
#[cfg(test)]
pub mod tests {
    use heroes::auxiliaryModels::{m_UnitIdToKillCountModel, m_DescToCapturedCountModel, m_DescToVisitedCountModel};
    use heroes::models::{m_PlayerMana, m_ResourcesDescription, m_UnitShopDescription, m_ArmyDescription, m_StatsDescription, m_UnitDescription, m_ArtifactDescription, m_VisitableDescription, m_HeroDescription, m_SpellDescription, m_IntegerDescription, m_PositionToCellData, m_MapObjectData, m_MapStartData, m_PlayerLevelData, m_PortalData, m_GlobalData, m_PlayerPosition, m_PlayerMovePoints, m_PlayerGame, m_PlayerUnits, m_PlayerStats, m_PlayerDay, m_PlayerScore, m_PlayerLevel, m_PlayerGameData, m_UnitShopState, m_MapObjectCaptured, m_PlayerBalance, m_MapObjectRemoved, m_MapObjectVisited, m_PlayerAchievements, m_PlayerArtifact, m_PlayerArtifacts, m_PlayerIncome};

    use heroes::mapdataActions::{mapdataActions, IMapdataActionsDispatcher};
    use heroes::actions::{actions, IActionsDispatcher};

    use dojo_cairo_test::WorldStorageTestTrait;
    use dojo_cairo_test::{
        spawn_test_world, NamespaceDef, TestResource, ContractDefTrait, ContractDef,
    };

    use dojo::world::{WorldStorage, WorldStorageTrait};

    pub fn namespace_def() -> NamespaceDef {
        let ndef = NamespaceDef {
            namespace: "heroes",
            resources: [
                TestResource::Model(m_PlayerMana::TEST_CLASS_HASH),
                TestResource::Model(m_ResourcesDescription::TEST_CLASS_HASH),
                TestResource::Model(m_UnitShopDescription::TEST_CLASS_HASH),
                TestResource::Model(m_ArmyDescription::TEST_CLASS_HASH),
                TestResource::Model(m_StatsDescription::TEST_CLASS_HASH),
                TestResource::Model(m_UnitDescription::TEST_CLASS_HASH),
                TestResource::Model(m_ArtifactDescription::TEST_CLASS_HASH),
                TestResource::Model(m_VisitableDescription::TEST_CLASS_HASH),
                TestResource::Model(m_HeroDescription::TEST_CLASS_HASH),
                TestResource::Model(m_SpellDescription::TEST_CLASS_HASH),
                TestResource::Model(m_IntegerDescription::TEST_CLASS_HASH),
                TestResource::Model(m_PositionToCellData::TEST_CLASS_HASH),
                TestResource::Model(m_MapObjectData::TEST_CLASS_HASH),
                TestResource::Model(m_MapStartData::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerLevelData::TEST_CLASS_HASH),
                TestResource::Model(m_PortalData::TEST_CLASS_HASH),
                TestResource::Model(m_GlobalData::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerPosition::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerMovePoints::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerGame::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerUnits::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerStats::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerDay::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerScore::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerLevel::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerGameData::TEST_CLASS_HASH),
                TestResource::Model(m_UnitShopState::TEST_CLASS_HASH),
                TestResource::Model(m_MapObjectCaptured::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerBalance::TEST_CLASS_HASH),
                TestResource::Model(m_MapObjectRemoved::TEST_CLASS_HASH),
                TestResource::Model(m_MapObjectVisited::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerAchievements::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerArtifact::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerArtifacts::TEST_CLASS_HASH),
                TestResource::Model(m_PlayerIncome::TEST_CLASS_HASH),
                
                TestResource::Model(m_UnitIdToKillCountModel::TEST_CLASS_HASH),
                TestResource::Model(m_DescToCapturedCountModel::TEST_CLASS_HASH),
                TestResource::Model(m_DescToVisitedCountModel::TEST_CLASS_HASH),
                

                TestResource::Contract(actions::TEST_CLASS_HASH),
                TestResource::Contract(mapdataActions::TEST_CLASS_HASH),
            ]
                .span(),
        };

        ndef
    }

    fn contract_defs() -> Span<ContractDef> {
        [
            ContractDefTrait::new(@"heroes", @"actions")
                .with_writer_of([dojo::utils::bytearray_hash(@"heroes")].span()),
            ContractDefTrait::new(@"heroes", @"mapdataActions")
                .with_writer_of([dojo::utils::bytearray_hash(@"heroes")].span())
        ]
            .span()
    }

    pub fn start_testing() -> (WorldStorage, IActionsDispatcher, IMapdataActionsDispatcher) {
        let ndef = namespace_def();

        let mut world = spawn_test_world([ndef].span());
        world.sync_perms_and_inits(contract_defs());

        //let contract_address = world.deploy_contract('salt', mapdataActions::TEST_CLASS_HASH.try_into().unwrap(), array![].span());

        let (contract_address, _) = world.dns(@"mapdataActions").unwrap();
        let mapdataActions_system = IMapdataActionsDispatcher { contract_address };

        let (contract_address2, _) = world.dns(@"actions").unwrap();
        let actions_system = IActionsDispatcher { contract_address: contract_address2 };

        return (world, actions_system, mapdataActions_system);
    }

}