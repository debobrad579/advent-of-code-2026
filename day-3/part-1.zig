const std = @import("std");

pub fn solution(map: []const u8) !usize {
    const side_length: usize = try (std.mem.indexOfScalar(u8, map, '\n') orelse error.NoNewline);

    var count: usize = 0;

    outer: for (0..map.len) |i| {
        if (map[i] != '#') continue;

        for (1..side_length - i % (side_length + 1)) |j| {
            if (i + (side_length + 1) * j + j >= map.len) continue :outer;

            const top_right = map[i + j];
            const bottom_left = map[i + (side_length + 1) * j];
            const bottom_right = map[i + (side_length + 1) * j + j];

            if (top_right == '#' and bottom_left == '#' and bottom_right == '#') {
                count += 1;
            }
        }
    }

    return count;
}
