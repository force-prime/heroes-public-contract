#[generate_trait]
pub impl Math of MathTraits {
    fn sqrt(value: u64) -> u64 {
        if value <= 1 {
            return value;
        }

        let mut x0 = value / 2;
        let mut x1 = (x0 + value / x0) / 2;

        loop {
            if x1 >= x0 {
                break ();
            }
            x0 = x1;
            x1 = (x0 + value / x0) / 2;
        };

        return x0;
    }

    fn distance<T, +Copy<T>, +Drop<T>, +PartialOrd<T>, +Sub<T>>(p1: T, p2: T) -> T {
        if p1 > p2 {
            return p1 - p2;
        } else {
            return p2 - p1;
        }
    }
} 

#[cfg(test)]
mod tests {
    use super::{Math};

    #[test]
    #[available_gas(2000000)]
    fn sqrt_test() {
        assert(Math::sqrt(1) == 1, 'invalid sqrt');
        assert(Math::sqrt(15) == 3, 'invalid sqrt');
        assert(Math::sqrt(16) == 4, 'invalid sqrt');
        assert(Math::sqrt(17) == 4, 'invalid sqrt');
    }

    #[test]
    #[available_gas(2000000)]
    fn distance_test() {
        let v1: u32 = 2;
        let v2: u32 = 17;
        assert(Math::distance(v1, v2) == 15, 'invalid distance1');
        assert(Math::distance(v2, v1) == 15, 'invalid distance2');
    }
}