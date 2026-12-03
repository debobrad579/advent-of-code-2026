const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    for (1..13) |day| {
        var day_buffer: [8]u8 = undefined;
        var path_buffer: [32]u8 = undefined;

        const dayStr = try std.fmt.bufPrint(
            &day_buffer,
            "{d}",
            .{day},
        );

        const pathStr = try std.fmt.bufPrint(
            &path_buffer,
            "day-{d}/main.zig",
            .{day},
        );

        const exe = b.addExecutable(.{
            .name = dayStr,
            .root_module = b.createModule(.{
                .root_source_file = b.path(pathStr),
                .target = target,
                .optimize = optimize,
            }),
        });

        b.installArtifact(exe);
        b.step(dayStr, dayStr).dependOn(&b.addRunArtifact(exe).step);
    }
}
