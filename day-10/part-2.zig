const std = @import("std");

const allocator = std.heap.page_allocator;

pub fn solution(mazes: []const u8) !u64 {
    var product: u64 = 1;

    var regions = std.mem.splitSequence(u8, mazes, "\n\n");
    while (regions.next()) |region| {
        var robotIndices: std.ArrayList(usize) = .empty;
        defer robotIndices.deinit(allocator);

        var start: usize = 0;
        while (std.mem.indexOfScalarPos(u8, region, start, '@')) |robotIndex| : (start = robotIndex + 1) {
            try robotIndices.append(allocator, robotIndex);
        }

        product *= try fewestInstructions(region, robotIndices.items);
    }

    return product;
}

fn fewestInstructions(region: []const u8, startIndices: []const usize) !u64 {
    const Node = struct {
        indices: []const u16,
        distance: u64,
    };

    const line_length: u16 = @intCast(std.mem.indexOfScalar(u8, region, '\n').? + 1);

    const directions = [_]u16{
        1,
        @as(u16, 0) -% 1,
        line_length,
        @as(u16, 0) -% line_length,
    };

    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();

    const initialIndices = try arena.allocator().alloc(u16, startIndices.len);
    for (startIndices, 0..) |index, i| {
        initialIndices[i] = @intCast(index);
    }

    const scratch = try arena.allocator().alloc(u16, startIndices.len);

    var queue: std.ArrayList(Node) = .empty;
    try queue.append(arena.allocator(), .{
        .indices = initialIndices,
        .distance = 0,
    });

    var visited: std.StringHashMapUnmanaged(void) = .empty;
    try visited.put(arena.allocator(), std.mem.sliceAsBytes(initialIndices), {});

    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const current = queue.items[head];

        if (allAtShelter(region, current.indices)) {
            return current.distance;
        }

        for (directions) |direction| {
            for (current.indices, 0..) |index, i| {
                var new_index = index +% direction;

                if (new_index >= region.len or region[new_index] == '#') {
                    new_index = index;
                }

                scratch[i] = @intCast(new_index);
            }

            const bytes = std.mem.sliceAsBytes(scratch);

            if (visited.contains(bytes)) continue;

            const indices = try arena.allocator().dupe(u16, scratch);

            try visited.put(
                arena.allocator(),
                std.mem.sliceAsBytes(indices),
                {},
            );

            try queue.append(arena.allocator(), .{
                .indices = indices,
                .distance = current.distance + 1,
            });
        }
    }

    return error.NoPathFound;
}

fn allAtShelter(region: []const u8, indices: []const u16) bool {
    for (indices) |index| {
        if (region[index] != 'S') return false;
    }

    return true;
}
