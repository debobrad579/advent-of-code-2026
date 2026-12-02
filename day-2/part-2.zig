const std = @import("std");

pub fn solution(program: []const u8, allocator: std.mem.Allocator) !usize {
    const pattern = "roygbv";

    var map: std.AutoHashMap(u8, u32) = .init(allocator);
    defer map.deinit();

    for (program) |instruction| {
        if (map.get(instruction)) |count| {
            try map.put(instruction, count + 1);
        } else {
            try map.put(instruction, 1);
        }
    }

    var distance: usize = 0;

    outer: for (0..program.len) |_| {
        for (0..pattern.len) |offset| {
            const instruction = pattern[(distance + pattern.len - offset) % pattern.len];

            if (map.get(instruction)) |count| {
                if (count == 0) continue;

                try map.put(instruction, count - 1);

                distance += 1;
                while (instruction != pattern[distance % pattern.len]) {
                    distance += 1;
                }

                continue :outer;
            }
        }
    }

    return distance;
}
