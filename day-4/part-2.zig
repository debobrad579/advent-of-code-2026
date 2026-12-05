const std = @import("std");

pub fn solution(barcode: []const u8) usize {
    var cleaned_barcode: std.ArrayList(u8) = .empty;
    defer cleaned_barcode.deinit(std.heap.page_allocator);

    for (barcode) |color| {
        if (color != '\n') {
            cleaned_barcode.append(std.heap.page_allocator, color) catch unreachable;
        }
    }

    loop: for (1..cleaned_barcode.items.len + 1) |length| {
        for (cleaned_barcode.items, 0..) |color, i| {
            if (color == '?') continue;

            for (cleaned_barcode.items[0..i], 0..) |previous_color, j| {
                if (j % length == i % length and
                    previous_color != '?' and
                    previous_color != color)
                {
                    continue :loop;
                }
            }
        }

        return length;
    }

    return 0;
}
