const std = @import("std");

const ITEM_NUMBER = 2026;

pub fn solution(program: []const u8) !u64 {
    var instructions: std.ArrayList(InstructionStruct) = .empty;
    defer instructions.deinit(std.heap.page_allocator);

    var lines = std.mem.splitScalar(u8, program, '\n');

    while (lines.next()) |instruction| {
        try instructions.append(std.heap.page_allocator, try decodeInstruction(instruction));
    }

    var computer = try Computer.new(ITEM_NUMBER, std.heap.page_allocator);
    defer computer.deinit();

    for (0..instructions.items.len) |i| {
        try computer.executeInverse(instructions.items[instructions.items.len - 1 - i]);
    }

    var count: u64 = 0;

    for (computer.accumulators.items) |interval| {
        count += @intCast(interval.max - interval.min + 1);
    }

    return count;
}

const InstructionStruct = struct {
    instruction: Instruction,
    condition: ?Condition,
};

const Instruction = union(enum) {
    add_to_acc: i64,
    subtract_acc: i64,
};

const Condition = union(enum) {
    acc_less_than: i64,
    acc_greater_than: i64,
};

const Interval = struct {
    min: i64,
    max: i64,
};

const Computer = struct {
    accumulators: std.ArrayList(Interval),
    allocator: std.mem.Allocator,

    fn new(initial_acc: i64, allocator: std.mem.Allocator) !Computer {
        var accumulators: std.ArrayList(Interval) = .empty;
        try accumulators.append(allocator, .{ .min = initial_acc, .max = initial_acc });

        return .{
            .accumulators = accumulators,
            .allocator = allocator,
        };
    }

    fn deinit(self: *Computer) void {
        self.accumulators.deinit(self.allocator);
    }

    fn executeInverse(
        self: *Computer,
        instruction: InstructionStruct,
    ) !void {
        var next: std.ArrayList(Interval) = .empty;
        defer next.deinit(self.allocator);

        for (self.accumulators.items) |interval| {
            const result = switch (instruction.instruction) {
                .add_to_acc => |num| Interval{
                    .min = interval.min - num,
                    .max = interval.max - num,
                },
                .subtract_acc => |num| Interval{
                    .min = num - interval.max,
                    .max = num - interval.min,
                },
            };

            if (instruction.condition) |condition| {
                switch (condition) {
                    .acc_less_than => |num| {
                        try appendInterval(
                            &next,
                            self.allocator,
                            result.min,
                            @min(result.max, num - 1),
                        );

                        try appendInterval(
                            &next,
                            self.allocator,
                            @max(interval.min, num),
                            interval.max,
                        );
                    },
                    .acc_greater_than => |num| {
                        try appendInterval(
                            &next,
                            self.allocator,
                            @max(result.min, num + 1),
                            result.max,
                        );

                        try appendInterval(
                            &next,
                            self.allocator,
                            interval.min,
                            @min(interval.max, num),
                        );
                    },
                }
            } else {
                try appendInterval(
                    &next,
                    self.allocator,
                    result.min,
                    result.max,
                );
            }
        }

        mergeIntervals(&next);

        self.accumulators.clearRetainingCapacity();
        try self.accumulators.appendSlice(
            self.allocator,
            next.items,
        );
    }
};

fn appendInterval(
    list: *std.ArrayList(Interval),
    allocator: std.mem.Allocator,
    min: i64,
    max: i64,
) !void {
    if (min <= max) {
        try list.append(allocator, .{
            .min = min,
            .max = max,
        });
    }
}

fn mergeIntervals(list: *std.ArrayList(Interval)) void {
    if (list.items.len <= 1) return;

    std.mem.sort(Interval, list.items, {}, struct {
        fn lessThan(_: void, a: Interval, b: Interval) bool {
            return a.min < b.min;
        }
    }.lessThan);

    var write: usize = 0;

    for (list.items[1..]) |current| {
        const previous = &list.items[write];

        if (previous.max == std.math.maxInt(i64) or
            current.min <= previous.max + 1)
        {
            previous.max = @max(previous.max, current.max);
        } else {
            write += 1;
            list.items[write] = current;
        }
    }

    list.items.len = write + 1;
}

fn decodeInstruction(instruction: []const u8) !InstructionStruct {
    const condition =
        if (std.mem.indexOfScalar(u8, instruction, '<')) |index|
            Condition{
                .acc_less_than = try std.fmt.parseInt(
                    i64,
                    instruction[index + 2 ..],
                    10,
                ),
            }
        else if (std.mem.indexOfScalar(u8, instruction, '>')) |index|
            Condition{
                .acc_greater_than = try std.fmt.parseInt(
                    i64,
                    instruction[index + 2 ..],
                    10,
                ),
            }
        else
            null;

    if (std.mem.indexOfScalar(u8, instruction, '+')) |plus_index| {
        const value =
            if (std.mem.indexOfScalar(u8, instruction, 'i')) |i_index|
                try std.fmt.parseInt(
                    i64,
                    instruction[plus_index + 2 .. i_index - 1],
                    10,
                )
            else
                try std.fmt.parseInt(
                    i64,
                    instruction[plus_index + 2 ..],
                    10,
                );

        return .{
            .instruction = .{ .add_to_acc = value },
            .condition = condition,
        };
    }

    if (std.mem.indexOf(u8, instruction, "- acc")) |minus_index| {
        const equals_index = std.mem.indexOfScalar(
            u8,
            instruction,
            '=',
        ) orelse return error.InvalidInstruction;

        const value = try std.fmt.parseInt(
            i64,
            instruction[equals_index + 2 .. minus_index - 1],
            10,
        );

        return .{
            .instruction = .{ .subtract_acc = value },
            .condition = condition,
        };
    }

    return error.InvalidInstruction;
}
