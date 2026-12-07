const std = @import("std");

pub const Point = struct {
    x: i32,
    y: i32,
};

const Instruction = union(enum) {
    At: Point,
    From: FromInstruction,
    Between: BetweenInstruction,
};

const FromInstruction = struct {
    distance: Point,
    operand: []const u8,
};

const BetweenInstruction = struct {
    operand1: []const u8,
    operand2: []const u8,
};

const InstructionMap = std.StringHashMap(Instruction);

pub fn solution(locations: []const u8) Point {
    var instruction_map = parseInstructions(locations) catch unreachable;
    defer instruction_map.deinit();

    return computeInstruction(&instruction_map, "SHOVEL") catch unreachable;
}

fn computeInstruction(instruction_map: *const InstructionMap, location: []const u8) !Point {
    const instruction: Instruction = try (instruction_map.get(location) orelse error.InvalidLocation);
    switch (instruction) {
        .At => |point| {
            return point;
        },
        .From => |from| {
            const point = try computeInstruction(instruction_map, from.operand);
            return Point{
                .x = point.x + from.distance.x,
                .y = point.y + from.distance.y,
            };
        },
        .Between => |between| {
            const point1 = try computeInstruction(instruction_map, between.operand1);
            const point2 = try computeInstruction(instruction_map, between.operand2);
            return Point{
                .x = @divTrunc(point1.x + point2.x, 2),
                .y = @divTrunc(point1.y + point2.y, 2),
            };
        },
    }
}

fn parseInstructions(instructions: []const u8) !InstructionMap {
    var map: InstructionMap = .init(std.heap.page_allocator);

    var lines = std.mem.splitScalar(u8, instructions, '\n');

    while (lines.next()) |instruction| {
        const first = std.mem.indexOfScalar(u8, instruction, ' ').?;
        const dest = instruction[0..first];
        const second = std.mem.indexOfScalarPos(u8, instruction, first + 1, ' ').?;

        switch (instruction[second + 1]) {
            'a' => {
                const third = std.mem.indexOfScalarPos(u8, instruction, second + 1, ' ').?;
                try map.put(dest, Instruction{ .At = try parsePoint(instruction[third + 1 ..]) });
            },
            'b' => {
                const third = std.mem.indexOfScalarPos(u8, instruction, second + 1, ' ').?;
                const fourth = std.mem.indexOfScalarPos(u8, instruction, third + 1, ' ').?;
                const fifth = std.mem.indexOfScalarPos(u8, instruction, fourth + 1, ' ').?;

                try map.put(dest, Instruction{ .Between = BetweenInstruction{
                    .operand1 = instruction[third + 1 .. fourth],
                    .operand2 = instruction[fifth + 1 ..],
                } });
            },
            else => {
                const third = std.mem.indexOfScalarPos(u8, instruction, second + 1, ' ').?;
                const fourth = std.mem.indexOfScalarPos(u8, instruction, third + 1, ' ').?;

                try map.put(dest, Instruction{ .From = FromInstruction{
                    .distance = try parsePoint(instruction[second + 1 .. third]),
                    .operand = instruction[fourth + 1 ..],
                } });
            },
        }
    }

    return map;
}

fn parsePoint(point: []const u8) !Point {
    const comma_index = try (std.mem.findScalar(u8, point, ',') orelse error.NoComma);

    return Point{
        .x = try std.fmt.parseInt(i32, point[0..comma_index], 10),
        .y = try std.fmt.parseInt(i32, point[comma_index + 1 ..], 10),
    };
}
