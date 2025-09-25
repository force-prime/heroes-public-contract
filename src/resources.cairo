use heroes::models::{Resources, ResourceEnum};

#[generate_trait]
pub impl ResourcesImpl of ResourcesTrait {
    fn is_empty(self: Resources) -> bool {
        if self.gold != 0 {
            return false;
        }
        if self.exp != 0 {
            return false;
        }
        return true;
    }
    
    fn add(ref self: Resources, res: Resources) {
        self.gold = self.gold + res.gold;
        self.exp = self.exp + res.exp;
    }

    fn add_res(ref self: Resources, res: ResourceEnum, value: u32) {
        match res {
            ResourceEnum::Undefined => panic!("Incorrect res"),
            ResourceEnum::Gold => self.gold = self.gold + value,
            ResourceEnum::Exp => self.exp = self.exp + value,
        }  
    }

    fn get_res(self: @Resources, res: ResourceEnum) -> u32 {
        match res {
            ResourceEnum::Undefined => panic!("Incorrect res"),
            ResourceEnum::Gold => *self.gold,
            ResourceEnum::Exp => *self.exp,
        }  
    }
}
