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

    var lc_id: u32 = 0;
    var lc_count: u32 = std.math.maxInt(u32);

    var slc_id: u32 = 0;
    var slc_count: u32 = std.math.maxInt(u32);

    var tlc_id: u32 = 0;
    var tlc_count: u32 = std.math.maxInt(u32);

    var iterator = map.iterator();
    while (iterator.next()) |entry| {
        const id = entry.key_ptr.*;
        const count = entry.value_ptr.*;

        if (count < lc_count) {
            tlc_count = slc_count;
            tlc_id = slc_id;
            slc_count = lc_count;
            slc_id = lc_id;
            lc_count = count;
            lc_id = id;
        } else if (count < slc_count) {
            tlc_count = slc_count;
            tlc_id = slc_id;
            slc_count = count;
            slc_id = id;
        } else if (count < tlc_count) {
            tlc_count = count;
            tlc_id = id;
        }
    }

    return lc_id * slc_id * tlc_id;
}
