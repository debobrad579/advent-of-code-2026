const std = @import("std");

const parseManual = @import("parse.zig").parseManual;

pub fn solution(manual: []const u8) u32 {
    var lights = parseManual(manual) catch unreachable;
    defer lights.deinit();

    var iter = lights.iterator();
    loop: while (iter.next()) |light| {
        const id = light.key_ptr.*;
        const connections = light.value_ptr.*;

        const distance = findDistanceToEdge(&lights, connections[0]) catch unreachable;
        for (1..4) |i| {
            if (connections[i] == 0) continue :loop;
            if (findDistanceToEdge(&lights, connections[i]) catch unreachable != distance) continue :loop;
        }

        return id;
    }

    return 0;
}

fn findDistanceToEdge(lights: *const std.AutoHashMap(u32, [4]u32), id: u32) !u32 {
    const Node = struct {
        id: u32,
        distance: u32,
    };

    var queue: std.ArrayList(Node) = .empty;
    try queue.append(std.heap.page_allocator, .{ .id = id, .distance = 0 });

    var visited: std.ArrayList(u32) = .empty;
    try visited.append(std.heap.page_allocator, id);

    while (queue.items.len != 0) {
        const current = queue.orderedRemove(0);
        const connections = lights.get(current.id) orelse unreachable;

        if (connections[0] == 0 or connections[1] == 0 or
            connections[2] == 0 or connections[3] == 0)
        {
            return current.distance;
        }

        connections_loop: for (connections) |connection| {
            for (visited.items) |visited_connection| {
                if (connection == visited_connection) {
                    continue :connections_loop;
                }
            }

            try visited.append(std.heap.page_allocator, connection);
            try queue.append(std.heap.page_allocator, .{
                .id = connection,
                .distance = current.distance + 1,
            });
        }
    }

    return 0;
}
