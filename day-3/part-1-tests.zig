const std = @import("std");

const part1 = @import("part-1.zig");

test "1 square (1)" {
    try std.testing.expectEqual(1, part1.solution(
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ));
}

test "1 square (2)" {
    try std.testing.expectEqual(1, part1.solution(
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    ));
}

test "1 square (3)" {
    try std.testing.expectEqual(1, part1.solution(
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    ));
}

test "1 square (4)" {
    try std.testing.expectEqual(1, part1.solution(
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ));
}

test "2 squares (1)" {
    try std.testing.expectEqual(2, part1.solution(
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ));
}

test "2 squares (2)" {
    try std.testing.expectEqual(2, part1.solution(
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    ));
}

test "2 squares (3)" {
    try std.testing.expectEqual(2, part1.solution(
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ));
}

test "2 squares (4)" {
    try std.testing.expectEqual(2, part1.solution(
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    ));
}

test "5 squares" {
    try std.testing.expectEqual(5, part1.solution(
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ));
}

test "30 squares" {
    try std.testing.expectEqual(30, part1.solution(
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ));
}
