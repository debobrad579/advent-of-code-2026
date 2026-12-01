const std = @import("std");

pub fn solution(ids: []const u32, allocator: std.mem.Allocator) !u32 {
    var map: std.AutoHashMap(u32, u32) = .init(allocator);
    defer map.deinit();

    for (ids) |id| {
        if (map.get(id)) |old_count| {
            try map.put(id, old_count + 1);
        } else {
            try map.put(id, 1);
        }
    }

    var mc_id: u32 = 0;
    var mc_count: u32 = 0;

    var smc_id: u32 = 0;
    var smc_count: u32 = 0;

    var tmc_id: u32 = 0;
    var tmc_count: u32 = 0;

    var iterator = map.iterator();
    while (iterator.next()) |entry| {
        const id = entry.key_ptr.*;
        const count = entry.value_ptr.*;

        if (count > mc_count) {
            tmc_count = smc_count;
            tmc_id = smc_id;
            smc_count = mc_count;
            smc_id = mc_id;
            mc_count = count;
            mc_id = id;
        } else if (count > smc_count) {
            tmc_count = smc_count;
            tmc_id = smc_id;
            smc_count = count;
            smc_id = id;
        } else if (count > tmc_count) {
            tmc_count = count;
            tmc_id = id;
        }
    }

    return mc_id * smc_id * tmc_id;
}
