
#[derive(Serde, Copy, Drop, Introspect, Default, DojoStore)]
pub enum Direction {
    #[default]
    None,
    Left,
    Right,
    Up,
    Down,
}

impl DirectionIntoFelt252 of Into<Direction, felt252> {
    fn into(self: Direction) -> felt252 {
        match self {
            Direction::None => 0,
            Direction::Left => 1,
            Direction::Right => 2,
            Direction::Up => 3,
            Direction::Down => 4,
        }
    }
}

#[derive(Copy, Drop, Serde, Introspect, Default, DojoStore)]
pub struct Vec2 {
    pub x: u32,
    pub y: u32
}

pub fn next_position(mut vec: Vec2, direction: Direction) -> Vec2 {
    match direction {
        Direction::None => { return vec; },
        Direction::Left => { vec.x -= 1; },
        Direction::Right => {vec.x += 1; },
        Direction::Up => { vec.y -= 1; },
        Direction::Down => { vec.y += 1; },
    };
    vec
}

pub fn is_same_time_interval(lastDay: u32, currentDay: u32, delay: u32) -> bool {
    if lastDay == 0 || currentDay == 0 {
        return lastDay == currentDay;
    }

    let lastInterval = (lastDay - 1) / delay + 1;
    let currentInterval = (currentDay - 1) / delay + 1;
    return lastInterval == currentInterval;
}

pub trait Vec2Trait {
    fn is_zero(self: Vec2) -> bool;
    fn is_equal(self: Vec2, b: Vec2) -> bool;
}

pub impl Vec2Impl of Vec2Trait {
    fn is_zero(self: Vec2) -> bool {
        if self.x == 0 && self.y == 0 {
            return true;
        }
        false
    }

    fn is_equal(self: Vec2, b: Vec2) -> bool {
        self.x == b.x && self.y == b.y
    }
}

#[cfg(test)]
mod tests {
    use super::{Vec2, Vec2Trait};

    #[test]
    #[available_gas(100000)]
    fn test_vec_is_zero() {
        assert(Vec2Trait::is_zero(Vec2 { x: 0, y: 0 }), 'not zero');
        assert(!Vec2Trait::is_zero(Vec2 { x: 0, y: 1 }), 'zero');
    }

    #[test]
    #[available_gas(100000)]
    fn test_vec_is_equal() {
        let position = Vec2 { x: 420, y: 0 };
        assert(position.is_equal(Vec2 { x: 420, y: 0 }), 'not equal');
    }
}
