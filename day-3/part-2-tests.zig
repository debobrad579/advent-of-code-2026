const std = @import("std");

const part2 = @import("part-2.zig");

test "1 square (1)" {
    try std.testing.expectEqual(1, part2.solution(
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ));
}

test "1 square (2)" {
    try std.testing.expectEqual(1, part2.solution(
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    ));
}

test "1 square (3)" {
    try std.testing.expectEqual(1, part2.solution(
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
    ));
}

test "1 square (4)" {
    try std.testing.expectEqual(1, part2.solution(
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    ));
}

test "6 squares (1)" {
    try std.testing.expectEqual(6, part2.solution(
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    ));
}

test "6 squares (2)" {
    try std.testing.expectEqual(6, part2.solution(
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    ));
}

test "5 squares" {
    try std.testing.expectEqual(5, part2.solution(
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ));
}

test "196 squares" {
    try std.testing.expectEqual(196, part2.solution(
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ));
}
