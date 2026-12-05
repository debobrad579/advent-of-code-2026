const std = @import("std");

pub fn pressButton(display: usize, button: []const u8) !usize {
    switch (button[1]) {
        '*' => {
            const num = try std.fmt.parseInt(usize, button[2 .. button.len - 1], 10);
            return display * num;
        },
        '/' => {
            const num = try std.fmt.parseInt(usize, button[2 .. button.len - 1], 10);
            return display / num;
        },
        'o' => {
            var buffer: [16]u8 = undefined;
            const octal = try std.fmt.bufPrint(&buffer, "{o}", .{display});
            return try std.fmt.parseInt(usize, octal, 10);
        },
        'b' => {
            return display / 10;
        },
        else => {
            if (std.mem.indexOf(u8, button, "->")) |arrow_index| {
                var buffer: [16]u8 = undefined;
                const new_display = try std.fmt.bufPrint(&buffer, "{d}", .{display});
                std.mem.replaceScalar(
                    u8,
                    new_display,
                    button[1],
                    button[arrow_index + 2],
                );
                return try std.fmt.parseInt(usize, new_display, 10);
            }

            const num = try std.fmt.parseInt(usize, button[1 .. button.len - 1], 10);
            return display * 10 + num;
        },
    }
}

pub fn numInArray(array: []const usize, num: usize) bool {
    for (array) |element| {
        if (element == num) return true;
    }

    return false;
}
