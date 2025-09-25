use heroes::gameUtils::GameUtils;
use heroes::models::{PlayerArtifacts, PlayerArtifact, ArtifactDescription, ArtifactSlotEnum, StatsDescription};
use heroes::mapConditions::MapConditions;
use heroes::commonGameData::{process_apply, process_undo};

use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};

#[generate_trait]
pub impl Artifacts of ArtifactsTraits {
    fn add_artifact_to_player(ref world: WorldStorage, player: ContractAddress, artifactId: u32) {
        let game_id = GameUtils::get_game_id(world, player);

        let mut playerArtifacts: PlayerArtifacts = world.read_model(game_id);
        playerArtifacts.count = playerArtifacts.count + 1;

        let newArtifact = PlayerArtifact { game_id: game_id, index: playerArtifacts.count, artifact: artifactId, slot_index: 0 };

        world.write_model(@playerArtifacts);
        world.write_model(@newArtifact);
    }

    fn remove_artifact_from_player(ref world: WorldStorage, player: ContractAddress, artifactIndex: u32) {
        assert(artifactIndex > 0, 'zero artifact index');

        let game_id = GameUtils::get_game_id(world, player);

        let mut playerArtifact: PlayerArtifact = world.read_model((game_id, artifactIndex));
        assert(playerArtifact.artifact != 0, 'incorrect player artifact');
        assert(playerArtifact.slot_index == 0, 'cant remove equipped artifact');

        playerArtifact.artifact = 0;

        world.write_model(@playerArtifact);
    }

    fn equip_artifact(ref world: WorldStorage, player: ContractAddress, artifactIndex: u32, slotIndex: u32) {
        assert(artifactIndex > 0, 'zero artifact index');
        assert(slotIndex > 0, 'zero slot index');

        let game_id = GameUtils::get_game_id(world, player);

        let mut playerArtifact: PlayerArtifact = world.read_model((game_id, artifactIndex));
        assert(playerArtifact.artifact != 0, 'incorrect player artifact');
        assert(playerArtifact.slot_index == 0, 'already equipped');

        let artifactDescription: ArtifactDescription = world.read_model(playerArtifact.artifact);
        assert(artifactDescription.slot != ArtifactSlotEnum::Undefined, 'artifact description not found');

        let maxCount = Self::get_max_slots_count(artifactDescription.slot);
        assert(slotIndex <= maxCount, 'artifactIndex too big');

        assert(Self::is_slot_available(world, player, artifactDescription.slot, slotIndex), 'slot is occupied');

        playerArtifact.slot_index = slotIndex;

        world.write_model(@playerArtifact);

        Self::apply_artifact_effect(ref world, player, artifactDescription);
    }

    fn unequip_artifact(ref world: WorldStorage, player: ContractAddress, artifactIndex: u32) {
        assert(artifactIndex > 0, 'zero artifact index');

        let game_id = GameUtils::get_game_id(world, player);

        let mut playerArtifact: PlayerArtifact = world.read_model((game_id, artifactIndex));
        assert(playerArtifact.artifact != 0, 'incorrect player artifact');

        assert(playerArtifact.slot_index > 0, 'not equipped');

        playerArtifact.slot_index = 0;

        world.write_model(@playerArtifact);

        let artifactDescription: ArtifactDescription = world.read_model(playerArtifact.artifact);
        Self::undo_artifact_effect(ref world, player, artifactDescription);
    }

    fn apply_artifact_effect(ref world: WorldStorage, player: ContractAddress, artifact: ArtifactDescription) {
        process_apply::<StatsDescription>(ref world, player, artifact.id);
    }

    fn undo_artifact_effect(ref world: WorldStorage, player: ContractAddress, artifact: ArtifactDescription) {
        process_undo::<StatsDescription>(ref world, player, artifact.id);
    }

    fn get_max_slots_count(slot: ArtifactSlotEnum) -> u32 {
        return 1;
    }

    fn is_slot_available(world: WorldStorage, player: ContractAddress, slot: ArtifactSlotEnum, slotIndex: u32) -> bool {
        let game_id = GameUtils::get_game_id(world, player);

        let mut playerArtifacts: PlayerArtifacts = world.read_model(game_id);

        let mut i: u32 = 1;
        let mut available: bool = true;

        loop {
            if i > playerArtifacts.count {
                break();
            }

            let artifact: PlayerArtifact = world.read_model((game_id, i));
            let artifactDescription: ArtifactDescription = world.read_model(artifact.artifact);

            if artifactDescription.slot == slot && artifact.slot_index == slotIndex {
                available = false;
                break();
            }

            i = i + 1;
        };

        return available;
    }
} 