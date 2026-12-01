const std = @import("std");

const input = @import("input.zig");

pub fn main(init: std.process.Init) !void {
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: std.Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    try stdout_writer.print("{d}\n", .{try solution(&input.input, init.gpa)});

    try stdout_writer.flush();
}

fn solution(ids: []const i32, allocator: std.mem.Allocator) !i32 {
    var map: std.AutoHashMap(i32, u32) = .init(allocator);
    defer map.deinit();

    for (ids) |id| {
        if (map.get(id)) |old_count| {
            try map.put(id, old_count + 1);
        } else {
            try map.put(id, 1);
        }
    }

    var mc_id: i32 = 0;
    var mc_count: u32 = 0;

    var smc_id: i32 = 0;
    var smc_count: u32 = 0;

    var tmc_id: i32 = 0;
    var tmc_count: u32 = 0;

    var iterator = map.iterator();
    while (iterator.next()) |entry| {
        const key = entry.key_ptr.*;
        const value = entry.value_ptr.*;

        if (value > mc_count) {
            tmc_count = smc_count;
            tmc_id = smc_id;
            smc_count = mc_count;
            smc_id = mc_id;
            mc_count = value;
            mc_id = key;
        } else if (value > smc_count) {
            tmc_count = smc_count;
            tmc_id = smc_id;
            smc_count = value;
            smc_id = key;
        } else if (value > tmc_count) {
            tmc_count = value;
            tmc_id = key;
        }
    }

    return mc_id * smc_id * tmc_id;
}
