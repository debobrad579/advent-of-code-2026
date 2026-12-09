const std = @import("std");

const Direction = enum {
    Left,
    Down,
    Up,
    Right,
};

pub fn solution(mainboard: []const u8) u64 {
    const deduced_mainboard = deduceTraces(mainboard) catch unreachable;
    defer std.heap.page_allocator.free(deduced_mainboard);

    return calculateCost(deduced_mainboard);
}

fn deduceTraces(old_mainboard: []const u8) ![]const u8 {
    const mainboard = try std.heap.page_allocator.dupe(u8, old_mainboard);

    const line_length = std.mem.indexOfScalar(u8, mainboard, '\n').?;

    while (true) {
        var changes: u32 = 0;

        for (mainboard, 0..) |trace, i| {
            if (trace != '.') continue;

            const neighbors = [4]usize{ i -% 1, i + (line_length + 1), i -% (line_length + 1), i + 1 };
            const facings = [4]Direction{ .Right, .Up, .Down, .Left };

            var can_connect: [4]bool = undefined;
            var must_connect: [4]bool = undefined;
            for (neighbors, facings, 0..) |neighbor, facing, index| {
                can_connect[index] = isCorrectTrace(mainboard, neighbor, facing);
                must_connect[index] = can_connect[index] and mainboard[neighbor] != '.';
            }

            const directions = if (countTrue(must_connect) == 2) must_connect else if (countTrue(can_connect) == 2) can_connect else continue;

            const left = directions[0];
            const down = directions[1];
            const up = directions[2];
            const right = directions[3];

            mainboard[i] = if (up and down) '|' else if (left and right) '-' else if (down and right) 'F' else if (down and left) '7' else if (up and right) 'L' else 'J';
            changes += 1;
        }

        if (changes == 0) break;
    }

    return mainboard;
}

fn countTrue(flags: [4]bool) u32 {
    var count: u32 = 0;

    for (flags) |flag| {
        if (flag) count += 1;
    }

    return count;
}

fn isCorrectTrace(mainboard: []const u8, index: usize, direction: Direction) bool {
    if (index >= mainboard.len) return false;
    const trace = mainboard[index];
    if (trace == '.') return true;

    return switch (direction) {
        .Left => trace == '-' or trace == 'J' or trace == '7',
        .Down => trace == '|' or trace == 'F' or trace == '7',
        .Up => trace == '|' or trace == 'L' or trace == 'J',
        .Right => trace == '-' or trace == 'F' or trace == 'L',
    };
}

fn calculateCost(mainboard: []const u8) u64 {
    const line_length: usize = std.mem.indexOfScalar(u8, mainboard, '\n').?;

    var cost: u64 = 0;

    for (mainboard, 0..) |trace, i| {
        if (trace == '#' or trace == '.' or trace == '\n') {
            continue;
        }

        const base: u64 = switch (trace) {
            '|' => 2,
            '-' => 3,
            'F' => 5,
            '7' => 7,
            'L' => 11,
            'J' => 13,
            else => 0,
        };

        const position_factor = 1 + i / (line_length + 1) + i % (line_length + 1) * 1000;

        cost += base * position_factor;
    }

    return cost;
}
