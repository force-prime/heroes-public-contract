#[generate_trait]
pub impl Random of RandomTraits {
    fn random(seed: u32) -> u32 {
        let hi = seed / 127773;
        let lo = seed % 127773;
        let p1 = 16807 * lo;
        let p2 = 2836 * hi;
        if p2 >= p1 {
            return 2147483647 - p2 + p1;
        }
        else {
            return p1 - p2;
        }
    }

    fn random_range(seed: u32, min: u32, max: u32) -> u32 {
        let delta = max - min;
        if delta == 0 {
            return max;
        }
        let rnd = Self::random(seed);
        return min + rnd % delta;
    }
} 

#[cfg(test)]
mod tests {
    use super::{Random};

    #[test]
    #[available_gas(2000000)]
    fn random_test() {
        let mut next = Random::random(66666);
        assert(next == 1120455462, 'random1 incorrect');

        next = Random::random(next);
        assert(next == 210849291, 'random2 incorrect');

        next = Random::random(next);
        assert(next == 396016287, 'random3 incorrect');

        next = Random::random(next);
        assert(next == 793913556, 'random4 incorrect');
    }
}

