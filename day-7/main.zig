const std = @import("std");

const input = @import("input.zig");
const part1 = @import("part-1.zig");
const part2 = @import("part-2.zig");

pub fn main(init: std.process.Init) !void {
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: std.Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    const part1_solution = part1.solution(input.input);
    const part2_solution = part2.solution(input.input);

    try stdout_writer.print("Part 1: {d},{d}\nPart 2: {d},{d}\n", .{
        part1_solution.x,
        part1_solution.y,
        part2_solution.x,
        part2_solution.y,
    });

    try stdout_writer.flush();
}
