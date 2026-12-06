const std = @import("std");

pub fn parseManual(manual: []const u8) !std.AutoHashMap(u32, [4]u32) {
    var lights: std.AutoHashMap(u32, [4]u32) = .init(std.heap.page_allocator);

    var iter = std.mem.splitScalar(u8, manual, '\n');

    while (iter.next()) |line| {
        const dash_index: usize = try (std.mem.indexOfScalar(u8, line, '-') orelse error.NoHyphen);
        const id = try std.fmt.parseInt(u32, line[0..dash_index], 10);

        var rest = line[dash_index + 1 ..];

        while (std.mem.indexOfScalar(u8, rest, ',')) |comma_index| : (rest = rest[comma_index + 1 ..]) {
            const connection_id = try std.fmt.parseInt(
                u32,
                rest[0..comma_index],
                10,
            );
            try createConnection(&lights, id, connection_id);
            try createConnection(&lights, connection_id, id);
        }

        {
            const connection_id = try std.fmt.parseInt(
                u32,
                rest,
                10,
            );
            try createConnection(&lights, id, connection_id);
            try createConnection(&lights, connection_id, id);
        }
    }

    return lights;
}

fn createConnection(lights: *std.AutoHashMap(u32, [4]u32), id: u32, connection_id: u32) !void {
    if (lights.getPtr(id)) |connections| {
        for (1..4) |i| {
            if (connections[i] == 0) {
                connections[i] = connection_id;
                break;
            }
        }
    } else {
        try lights.put(id, [4]u32{ connection_id, 0, 0, 0 });
    }
}
