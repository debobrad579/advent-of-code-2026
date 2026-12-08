const std = @import("std");

const Input = @import("input.zig").Input;

pub fn solution(input: Input, allocator: std.mem.Allocator) ![]const u8 {
    const start = input.start + 100_000_000_000_000;

    const password = try allocator.alloc(u8, input.len);

    for (start - 1..start - 1 + input.len, 0..) |char_index, i| {
        password[i] = getPasswordChar(input.seed, char_index);
    }

    return password;
}

fn getPasswordChar(seed: []const u8, char_index: usize) u8 {
    const len: u128 = @intCast(seed.len);
    var index: u128 = @intCast(char_index);

    while (index >= len) {
        var lo: u128 = 0;
        var hi: u128 = index;

        while (lo + 1 < hi) {
            const mid = lo + (hi - lo) / 2;

            if (getStepStart(mid, len) > index) {
                hi = mid;
            } else {
                lo = mid;
            }
        }

        const step = lo;

        index = getStepStart(step, len) + 2 * step - 2 - index;
    }

    return seed[@intCast(index)];
}

fn getStepStart(step: u128, len: u128) u128 {
    return len + step * (step - 1) / 2;
}
