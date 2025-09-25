#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct UnitIdToKillCountModel {
    #[key]
    pub game_id: u32,
    #[key]
    pub unit_id: u32,

    pub count: u32
}


#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct DescToCapturedCountModel {
    #[key]
    pub game_id: u32,
    #[key]
    pub description_id: u32,

    pub count: u32
}

#[derive(Copy, Drop, Serde)]
#[dojo::model]
pub struct DescToVisitedCountModel {
    #[key]
    pub game_id: u32,
    #[key]
    pub description_id: u32,

    pub count: u32
}