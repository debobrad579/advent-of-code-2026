const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    {
        const exe = b.addExecutable(.{
            .name = "1",
            .root_module = b.createModule(.{
                .root_source_file = b.path("day-1/main.zig"),
                .target = target,
                .optimize = optimize,
            }),
        });

        b.installArtifact(exe);
        b.step("1", "Day 1").dependOn(&b.addRunArtifact(exe).step);
    }

    {
        const exe = b.addExecutable(.{
            .name = "2",
            .root_module = b.createModule(.{
                .root_source_file = b.path("day-2/main.zig"),
                .target = target,
                .optimize = optimize,
            }),
        });

        b.installArtifact(exe);
        b.step("2", "Day 2").dependOn(&b.addRunArtifact(exe).step);
    }
}
