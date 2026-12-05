const std = @import("std");
const utils = @import("utils.zig");

pub fn solution(buttons: []const u8) usize {
    var nums: std.ArrayList(usize) = .empty;
    defer nums.deinit(std.heap.page_allocator);

    var button_iterator1 = std.mem.splitScalar(u8, buttons, ' ');

    while (button_iterator1.next()) |button1| {
        var button_iterator2 = std.mem.splitScalar(u8, buttons, ' ');

        while (button_iterator2.next()) |button2| {
            var button_iterator3 = std.mem.splitScalar(u8, buttons, ' ');

            while (button_iterator3.next()) |button3| {
                const display = utils.pressButton(
                    utils.pressButton(
                        utils.pressButton(0, button1) catch unreachable,
                        button2,
                    ) catch unreachable,
                    button3,
                ) catch unreachable;

                if (!utils.numInArray(nums.items, display)) {
                    nums.append(std.heap.page_allocator, display) catch unreachable;
                }
            }
        }
    }

    var sum: usize = 0;
    for (nums.items) |num| {
        sum += num;
    }
    return sum;
}
