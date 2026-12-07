const std = @import("std");

const input = @import("input.zig");
const part1 = @import("part-1.zig");
const part2 = @import("part-2.zig");

pub fn main(init: std.process.Init) !void {
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: std.Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    const part2_solution = part2.solution(input.input);

    try stdout_writer.print("Part 1: {d}\nPart 2: {d},{d}\n", .{
        part1.solution(input.input),
        part2_solution[0],
        part2_solution[1],
    });

    try stdout_writer.flush();
}
