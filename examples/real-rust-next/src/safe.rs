/// A counter implementation that adds ten to its input and stored value.
pub struct SafeCounter {
    /// The modeled state field.
    pub total: i64,
}

impl SafeCounter {
    /// Adds the bounded input and ten to `total`, then returns the new total.
    pub fn add_ten(&mut self, n: i64) -> i64 {
        self.total += n + 10;
        self.total
    }
}
