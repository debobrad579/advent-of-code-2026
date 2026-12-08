const std = @import("std");

const Input = @import("input.zig").Input;

pub fn solution(input: Input, allocator: std.mem.Allocator) ![]const u8 {
    var arena: std.heap.ArenaAllocator = .init(allocator);
    defer arena.deinit();

    var seed = input.seed;
    var n: usize = 1;
    while (seed.len < input.start + input.len) : (n += 1) {
        seed = try step(seed, n, arena.allocator());
    }

    const password = try allocator.alloc(u8, input.len);

    @memcpy(password, seed[input.start - 1 .. input.start - 1 + input.len]);

    return password;
}

fn step(seed: []const u8, n: usize, allocator: std.mem.Allocator) ![]const u8 {
    const new_seed = try allocator.alloc(u8, seed.len + n);
    for (seed, 0..) |char, i| {
        new_seed[i] = char;
    }
    for (0..n) |i| {
        new_seed[new_seed.len - 1 - i] = seed[n - 1 + i];
    }
    return new_seed;
}
