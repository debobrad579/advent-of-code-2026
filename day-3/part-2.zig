const std = @import("std");

pub fn solution(map: []const u8) !usize {
    const side_length: usize = try (std.mem.indexOfScalar(u8, map, '\n') orelse error.NoNewline);

    var count: usize = 0;

    loop_1: for (0..map.len) |i| {
        if (map[i] != '#') continue;
        const col = i % (side_length + 1);
        const line = i / (side_length + 1);

        loop_2: for (1..side_length - col) |j| {
            const bottom_index_start = i + (side_length + 1) * j;
            if (bottom_index_start + j >= map.len) continue :loop_1;

            for (0..side_length - line) |k| {
                if (k > col or bottom_index_start - k + j + (side_length + 1) * k >= map.len) continue :loop_2;

                const top_right = map[i + j + (side_length + 1) * k];
                const bottom_left = map[bottom_index_start - k];
                const bottom_right = map[bottom_index_start - k + j + (side_length + 1) * k];

                if (top_right == '#' and bottom_left == '#' and bottom_right == '#') {
                    count += 1;
                }
            }
        }
    }

    return count;
}
