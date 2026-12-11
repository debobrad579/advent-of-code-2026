const std = @import("std");

const ITEM_NUMBER = 2026;

pub fn solution(program: []const u8) !i64 {
    var computer: Computer = .new(ITEM_NUMBER);

    var lines = std.mem.splitScalar(u8, program, '\n');
    while (lines.next()) |instruction| {
        computer.execute(try decodeInstruction(instruction));
    }

    return computer.accumulator;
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

const Computer = struct {
    accumulator: i64,

    fn new(initial_acc: i64) Computer {
        return Computer{ .accumulator = initial_acc };
    }

    fn execute(self: *Computer, instruction: InstructionStruct) void {
        if (instruction.condition) |condition| {
            switch (condition) {
                .acc_less_than => |num| {
                    if (self.accumulator >= num) return;
                },
                .acc_greater_than => |num| {
                    if (self.accumulator <= num) return;
                },
            }
        }

        switch (instruction.instruction) {
            .add_to_acc => |num| {
                self.accumulator += num;
            },
            .subtract_acc => |num| {
                self.accumulator = num - self.accumulator;
            },
        }
    }
};

fn decodeInstruction(instruction: []const u8) !InstructionStruct {
    const condition =
        if (std.mem.indexOfScalar(u8, instruction, '<')) |less_than_index|
            Condition{
                .acc_less_than = try std.fmt.parseInt(i64, instruction[less_than_index + 2 ..], 10),
            }
        else if (std.mem.indexOfScalar(u8, instruction, '>')) |greater_than_index|
            Condition{
                .acc_greater_than = try std.fmt.parseInt(i64, instruction[greater_than_index + 2 ..], 10),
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

        return InstructionStruct{
            .instruction = Instruction{ .add_to_acc = value },
            .condition = condition,
        };
    }

    if (std.mem.indexOf(u8, instruction, "- acc")) |minus_index| {
        const value =
            if (std.mem.indexOfScalar(u8, instruction, '=')) |equals_index|
                try std.fmt.parseInt(
                    i64,
                    instruction[equals_index + 2 .. minus_index - 1],
                    10,
                )
            else
                return error.InvalidInstruction;

        return InstructionStruct{
            .instruction = Instruction{ .subtract_acc = value },
            .condition = condition,
        };
    }

    return error.InvalidInstruction;
}
