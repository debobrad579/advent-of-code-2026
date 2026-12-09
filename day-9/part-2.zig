const std = @import("std");

const Direction = enum {
    Left,
    Down,
    Up,
    Right,
};

pub fn solution(mainboard: []const u8) u64 {
    const deduced_mainboard = repairTraces(mainboard) orelse unreachable;
    defer std.heap.page_allocator.free(deduced_mainboard);

    return calculateCost(deduced_mainboard);
}

fn repairTraces(damaged_mainboard: []const u8) ?[]const u8 {
    const mainboard = deduceTraces(damaged_mainboard) orelse return null;

    if (hasSubLoop(mainboard)) {
        std.heap.page_allocator.free(mainboard);
        return null;
    }

    const i = std.mem.indexOfScalar(u8, mainboard, '.') orelse {
        if (isConnectedCircuit(mainboard)) return mainboard;
        std.heap.page_allocator.free(mainboard);
        return null;
    };

    for ("|-F7LJ") |shape| {
        const new_mainboard = std.heap.page_allocator.dupe(u8, mainboard) catch unreachable;
        new_mainboard[i] = shape;

        if (isValid(new_mainboard, i)) {
            if (repairTraces(new_mainboard)) |result| {
                std.heap.page_allocator.free(new_mainboard);
                std.heap.page_allocator.free(mainboard);
                return result;
            }
        }

        std.heap.page_allocator.free(new_mainboard);
    }

    std.heap.page_allocator.free(mainboard);

    return null;
}

fn isTrace(c: u8) bool {
    return c == '|' or c == '-' or c == 'F' or c == '7' or c == 'L' or c == 'J';
}

fn hasSubLoop(mainboard: []const u8) bool {
    const line_length = std.mem.indexOfScalar(u8, mainboard, '\n').? + 1;

    var total: usize = 0;
    for (mainboard) |trace| {
        if (trace != '#' and trace != '\n') total += 1;
    }

    const visited = std.heap.page_allocator.alloc(bool, mainboard.len) catch unreachable;
    defer std.heap.page_allocator.free(visited);
    @memset(visited, false);

    for (mainboard, 0..) |trace, start| {
        if (!isTrace(trace) or visited[start]) continue;

        var previous = start;
        var current = start;
        var count: usize = 0;

        while (true) {
            visited[current] = true;
            count += 1;

            const neighbors = [4]usize{ current -% 1, current + line_length, current -% line_length, current + 1 };
            const directions = [4]Direction{ .Left, .Down, .Up, .Right };
            const facings = [4]Direction{ .Right, .Up, .Down, .Left };

            var next: ?usize = null;

            for (neighbors, directions, facings) |neighbor, direction, facing| {
                if (neighbor == previous or !isCorrectTrace(mainboard, current, direction)) continue;
                if (neighbor < mainboard.len and isTrace(mainboard[neighbor]) and isCorrectTrace(mainboard, neighbor, facing)) next = neighbor;
                break;
            }

            if (next == null) break;

            if (next.? == start) {
                if (count != total) return true;
                break;
            }

            if (visited[next.?]) break;

            previous = current;
            current = next.?;
        }
    }

    return false;
}

fn isConnectedCircuit(mainboard: []const u8) bool {
    const line_length = std.mem.indexOfScalar(u8, mainboard, '\n').? + 1;
    var total: usize = 0;
    var start: usize = 0;

    for (mainboard, 0..) |trace, i| {
        if (trace == '#' or trace == '\n') continue;
        if (total == 0) start = i;
        total += 1;
    }

    var previous = start;
    var current = start;
    var count: usize = 0;

    while (true) {
        const neighbors = [4]usize{ current -% 1, current + line_length, current -% line_length, current + 1 };
        const directions = [4]Direction{ .Left, .Down, .Up, .Right };
        for (neighbors, directions) |neighbor, direction| {
            if (neighbor != previous and isCorrectTrace(mainboard, current, direction)) {
                previous = current;
                current = neighbor;
                break;
            }
        }
        count += 1;
        if (current == start) break;
    }

    return count == total;
}

fn isValid(mainboard: []const u8, i: usize) bool {
    const line_length = std.mem.indexOfScalar(u8, mainboard, '\n').? + 1;
    const neighbors = [4]usize{ i -% 1, i + line_length, i -% line_length, i + 1 };
    const directions = [4]Direction{ .Left, .Down, .Up, .Right };
    const facings = [4]Direction{ .Right, .Up, .Down, .Left };

    for (neighbors, directions, facings) |neighbor, direction, facing| {
        if (neighbor < mainboard.len and mainboard[neighbor] == '.') continue;
        if (isCorrectTrace(mainboard, i, direction) != isCorrectTrace(mainboard, neighbor, facing)) return false;
    }

    return true;
}

fn deduceTraces(damaged_mainboard: []const u8) ?[]u8 {
    const mainboard = std.heap.page_allocator.dupe(u8, damaged_mainboard) catch unreachable;

    const line_length = std.mem.indexOfScalar(u8, mainboard, '\n').? + 1;

    while (true) {
        var changes: u32 = 0;

        for (mainboard, 0..) |trace, i| {
            if (trace != '.') continue;

            const neighbors = [4]usize{ i -% 1, i + line_length, i -% line_length, i + 1 };
            const facings = [4]Direction{ .Right, .Up, .Down, .Left };

            var can_connect: [4]bool = undefined;
            var must_connect: [4]bool = undefined;
            for (neighbors, facings, 0..) |neighbor, facing, index| {
                can_connect[index] = isCorrectTrace(mainboard, neighbor, facing);
                must_connect[index] = can_connect[index] and mainboard[neighbor] != '.';
            }

            if (countTrue(can_connect) < 2 or countTrue(must_connect) > 2) {
                std.heap.page_allocator.free(mainboard);
                return null;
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
