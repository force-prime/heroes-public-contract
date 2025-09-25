
#[cfg(test)]
mod tests {
    #[test]
    #[available_gas(3000000000)]
    fn cairo_math_test() {
        let v: u32 = 122525;
        let v2: u64 = 122525;

        let v_2: u64 = v.into() * v.into();
        let v2_2: u64 = v2 * v2;

        let result1: u32 = (v_2 / v2).try_into().unwrap();
        let result2: u32 = (v_2 / v.into()).try_into().unwrap();

        assert(v_2 == v2_2, 'error1');
        assert(result1 == 122525, 'error2');
        assert(result1 == result2, 'error3');
    }
}