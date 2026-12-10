const std = @import("std");

const allocator = std.heap.page_allocator;

pub fn solution(mazes: []const u8) !u64 {
    var product: u64 = 1;

    var regions = std.mem.splitSequence(u8, mazes, "\n\n");
    while (regions.next()) |region| {
        var count: u64 = 0;

        var start: usize = 0;
        while (std.mem.indexOfScalarPos(u8, region, start, '@')) |robotIndex| : (start = robotIndex + 1) {
            const path = try shortestPath(region, robotIndex);
            count += path;
        }

        product *= count;
    }

    return product;
}

fn shortestPath(region: []const u8, startIndex: usize) !u64 {
    const Node = struct {
        index: usize,
        distance: u64,
    };

    const line_length = std.mem.indexOfScalar(u8, region, '\n').? + 1;

    const directions = [_]usize{ 1, @as(usize, 0) -% 1, line_length, @as(usize, 0) -% line_length };

    var queue: std.ArrayList(Node) = .empty;
    defer queue.deinit(allocator);
    try queue.append(allocator, .{ .index = startIndex, .distance = 0 });

    var visited: std.ArrayList(usize) = .empty;
    defer visited.deinit(allocator);
    try visited.append(allocator, startIndex);

    while (queue.items.len != 0) {
        const current = queue.orderedRemove(0);

        if (region[current.index] == 'S') {
            return current.distance;
        }

        for (directions) |direction| {
            const index = current.index +% direction;

            if (index >= region.len or (region[index] != '.' and region[index] != 'S') or indexInVisited(visited.items, index)) {
                continue;
            }

            try visited.append(allocator, index);
            try queue.append(allocator, .{
                .index = index,
                .distance = current.distance + 1,
            });
        }
    }

    return error.NoPathFound;
}

fn indexInVisited(visited: []const usize, index: usize) bool {
    for (visited) |visited_index| {
        if (visited_index == index) {
            return true;
        }
    }

    return false;
}
