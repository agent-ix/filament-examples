/// A counter implementation with an off-by-one error in `add_ten`.
pub struct BuggyCounter {
    /// The modeled state field.
    pub total: i64,
}

impl BuggyCounter {
    /// Incorrectly adds eleven to the bounded input and stored value.
    pub fn add_ten(&mut self, n: i64) -> i64 {
        self.total += n + 11;
        self.total
    }
}
