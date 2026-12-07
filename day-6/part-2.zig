const std = @import("std");

const parseManual = @import("parse.zig").parseManual;

pub fn solution(manual: []const u8) [2]u32 {
    var lights = parseManual(manual) catch unreachable;
    defer lights.deinit();

    const point1 = findCoordinates(&lights, 1) catch unreachable;
    const point2 = findCoordinates(&lights, 2) catch unreachable;
    const point3 = findCoordinates(&lights, 3) catch unreachable;
    const target = findCoordinates(&lights, 2026) catch unreachable;

    const target1 = [2]i64{ 47, 30 };
    const target2 = [2]i64{ 29, 59 };
    const target3 = [2]i64{ 56, 35 };

    for ([2]bool{ false, true }) |swap_axes| {
        for ([2]i64{ 1, -1 }) |flip_x| {
            for ([2]i64{ 1, -1 }) |flip_y| {
                const oriented_one = transform(point1, swap_axes, flip_x, flip_y);

                const translation = [2]i64{
                    target1[0] - oriented_one[0],
                    target1[1] - oriented_one[1],
                };

                const oriented_two = transform(point2, swap_axes, flip_x, flip_y);
                const oriented_three = transform(point3, swap_axes, flip_x, flip_y);

                if (oriented_two[0] + translation[0] != target2[0] or
                    oriented_two[1] + translation[1] != target2[1]) continue;
                if (oriented_three[0] + translation[0] != target3[0] or
                    oriented_three[1] + translation[1] != target3[1]) continue;

                const oriented_target = transform(target, swap_axes, flip_x, flip_y);
                return .{
                    @intCast(oriented_target[0] + translation[0]),
                    @intCast(oriented_target[1] + translation[1]),
                };
            }
        }
    }

    return [2]u32{ 0, 0 };
}

fn transform(point: [2]u32, swap_axes: bool, flip_x: i64, flip_y: i64) [2]i64 {
    const a: i64 = if (swap_axes) @as(i64, point[1]) else @as(i64, point[0]);
    const b: i64 = if (swap_axes) @as(i64, point[0]) else @as(i64, point[1]);
    return .{ flip_x * a, flip_y * b };
}

fn findCoordinates(lights: *const std.AutoHashMap(u32, [4]u32), id: u32) ![2]u32 {
    const corner = findCorner(lights);

    var coordinates: [2]u32 = .{ 0, 0 };

    for (0..2) |direction| {
        var previous: u32 = corner;

        var current: u32 = 0;
        var seen: usize = 0;
        for (lights.get(corner).?) |c| {
            if (c == 0) continue;
            if (seen == direction) {
                current = c;
                break;
            }
            seen += 1;
        }

        var previous_distance = try findDistance(lights, corner, id);
        var coordinate: u32 = 0;

        while (true) {
            const distance = try findDistance(lights, current, id);

            if (distance > previous_distance) break;

            previous_distance = distance;
            coordinate += 1;

            if (connectionLength(lights.get(current).?) == 2) break;

            var next: ?u32 = null;

            for (0..4) |i| {
                const connection_id = lights.get(current).?[i];

                if (connection_id == 0 or connection_id == previous) continue;

                if (connectionLength(lights.get(connection_id).?) < 4) {
                    next = connection_id;
                    break;
                }
            }

            if (next) |next_id| {
                previous = current;
                current = next_id;
            } else {
                break;
            }
        }

        coordinates[direction] = coordinate;
    }

    return coordinates;
}

fn findCorner(lights: *const std.AutoHashMap(u32, [4]u32)) u32 {
    var iter = lights.iterator();

    while (iter.next()) |light| {
        const id = light.key_ptr.*;
        const connections = light.value_ptr.*;

        if (connectionLength(connections) == 2) {
            return id;
        }
    }

    return 0;
}

fn connectionLength(connections: [4]u32) usize {
    var count: usize = 0;

    for (0..4) |i| {
        if (connections[i] != 0) {
            count += 1;
        }
    }

    return count;
}

fn findDistance(lights: *const std.AutoHashMap(u32, [4]u32), source_id: u32, dest_id: u32) !u32 {
    const Node = struct {
        id: u32,
        distance: u32,
    };

    var queue: std.ArrayList(Node) = .empty;
    defer queue.deinit(std.heap.page_allocator);
    try queue.append(std.heap.page_allocator, .{ .id = source_id, .distance = 0 });

    var visited: std.ArrayList(u32) = .empty;
    defer visited.deinit(std.heap.page_allocator);
    try visited.append(std.heap.page_allocator, source_id);

    while (queue.items.len != 0) {
        const current = queue.orderedRemove(0);

        if (current.id == dest_id) {
            return current.distance;
        }

        const connections = lights.get(current.id).?;

        connections_loop: for (connections) |connection| {
            if (connection == 0) continue;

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

    return error.NoPath;
}
