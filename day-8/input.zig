pub const Input = struct {
    seed: []const u8,
    start: usize,
    len: usize,
};

pub const example = Input{
    .seed = "abcde",
    .start = 60,
    .len = 8,
};

pub const input = Input{
    .seed = "gwcsktvn",
    .start = 1573,
    .len = 16,
};
