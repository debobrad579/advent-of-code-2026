const std = @import("std");

pub fn solution(barcodes: []const u8) !usize {
    var sum: usize = 0;

    var lines = std.mem.splitScalar(u8, barcodes, '\n');

    loop_1: while (lines.next()) |barcode| {
        loop_2: for (1..barcode.len + 1) |length| {
            for (barcode, 0..) |color, i| {
                if (color == '?') continue;

                for (barcode[0..i], 0..) |previous_color, j| {
                    if (j % length == i % length and
                        previous_color != '?' and
                        previous_color != color)
                    {
                        continue :loop_2;
                    }
                }
            }

            sum += length;
            continue :loop_1;
        }
    }

    return sum;
}
