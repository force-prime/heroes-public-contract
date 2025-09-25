use heroes::models::{PlayerDay, MapObjectData, StatsDescription, MapObjectVisited, VisitableDescription, ResourcesDescription};
use heroes::utils::{is_same_time_interval};
use heroes::gameUtils::GameUtils;
use heroes::heroStats::{HeroStatsTrait};
use heroes::resources::{ResourcesTrait};
use heroes::player::Player;

use starknet::ContractAddress;
use dojo::world::{WorldStorage};
use dojo::model::{ModelStorage};


pub trait IApplyToPlayer<TProvider> {
    fn apply_to_player(self: TProvider, ref world: WorldStorage, player: ContractAddress);
}

pub trait IUndoFromPlayer<TProvider> {
    fn undo_from_player(self: TProvider, ref world: WorldStorage, player: ContractAddress);
}

pub trait ICheckCanUse<TProvider> {
    fn check_can_use(self: TProvider, world: WorldStorage, player: ContractAddress, obj: MapObjectData);
    fn get(world: WorldStorage, player: ContractAddress, obj: MapObjectData) -> TProvider;
}

pub trait IGetDescriptionModelFor<TModel> {
    fn get(world: WorldStorage, player: ContractAddress, descriptionId: u32) -> TModel;
}

pub fn process_apply<T, +IApplyToPlayer<T>, +IGetDescriptionModelFor<T>, +Drop<T>, +Serde<T>>(ref world: WorldStorage, player: ContractAddress, descriptionId: u32) {
    let description = IGetDescriptionModelFor::<T>::get(world, player, descriptionId);
    description.apply_to_player(ref world, player);
}

pub fn process_undo<T, +IUndoFromPlayer<T>, +IGetDescriptionModelFor<T>, +Drop<T>, +Serde<T>>(ref world: WorldStorage, player: ContractAddress, descriptionId: u32) {
    let description = IGetDescriptionModelFor::<T>::get(world, player, descriptionId);
    description.undo_from_player(ref world, player);
}

pub fn process_apply_with_check<TApply, TCheck, +IApplyToPlayer<TApply>, +IGetDescriptionModelFor<TApply>, +Drop<TApply>, +Serde<TApply>, +ICheckCanUse<TCheck>>(ref world: WorldStorage, player: ContractAddress, obj: MapObjectData) {
    let check = ICheckCanUse::<TCheck>::get(world, player, obj);
    check.check_can_use(world, player, obj);

    process_apply::<TApply>(ref world, player, obj.description_id);
}

pub impl IGetDescriptionModelForStatsDescription of IGetDescriptionModelFor<StatsDescription> {
    fn get(world: WorldStorage, player: ContractAddress, descriptionId: u32) -> StatsDescription {
        return world.read_model(descriptionId);    
    }
}

pub impl IGetDescriptionModelForResourcesDescription of IGetDescriptionModelFor<ResourcesDescription> {
    fn get(world: WorldStorage, player: ContractAddress, descriptionId: u32) -> ResourcesDescription {
        return world.read_model(descriptionId);   
    }
}

pub impl StatsDescriptionApplyToPlayerImpl of IApplyToPlayer<StatsDescription> {
    fn apply_to_player(self: StatsDescription, ref world: WorldStorage, player: ContractAddress)  {
        assert(!self.stats.is_empty(), 'stats missing/empty');    
        Player::add_stat_boost(ref world, player, self.stats);
    }
}

pub impl StatsDescriptionUndoToPlayerImpl of IUndoFromPlayer<StatsDescription> {
    fn undo_from_player(self: StatsDescription, ref world: WorldStorage, player: ContractAddress)  {
        assert(!self.stats.is_empty(), 'stats missing/empty');    
        Player::remove_stat_boost(ref world, player, self.stats);
    }
}

pub impl ResourcesIApplyToPlayerImpl of IApplyToPlayer<ResourcesDescription> {
    fn apply_to_player(self: ResourcesDescription, ref world: WorldStorage, player: ContractAddress)  {
        assert(!self.res.is_empty(), 'res missing/empty');    
        Player::add_resources(ref world, player, self.res);
    }
}

pub impl VisitableCanUseImpl of ICheckCanUse<MapObjectVisited> {
    fn check_can_use(self: MapObjectVisited, world: WorldStorage, player: ContractAddress, obj: MapObjectData)  {
        let game_id = GameUtils::get_game_id(world, player);
        let playerDay: PlayerDay = world.read_model(game_id);

        let visitableData: VisitableDescription = world.read_model(obj.description_id);

        if visitableData.delay == 0 {
            assert(self.day == 0, 'already used once');
            return;
        }

        if is_same_time_interval(self.day, playerDay.day, visitableData.delay) {
            panic!("already used");
        }
    }

    fn get(world: WorldStorage, player: ContractAddress, obj: MapObjectData) -> MapObjectVisited {
        let game_id = GameUtils::get_game_id(world, player);
        let mov: MapObjectVisited = world.read_model((game_id, player, obj.id));
        return mov;
    }
}
