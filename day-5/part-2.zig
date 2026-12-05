const std = @import("std");
const utils = @import("utils.zig");

pub fn solution(buttons: []const u8) usize {
    var nums: std.ArrayList(usize) = .empty;
    defer nums.deinit(std.heap.page_allocator);

    loopThroughButtons(buttons, 0, std.math.maxInt(usize), &nums) catch unreachable;

    var sum: usize = 0;
    for (nums.items) |num| {
        sum += num;
    }
    return sum;
}

fn loopThroughButtons(buttons: []const u8, display: usize, max_depth: usize, nums: *std.ArrayList(usize)) !void {
    if (max_depth == 0) return;

    var new_displays: std.ArrayList(usize) = .empty;
    defer new_displays.deinit(std.heap.page_allocator);

    var nums_changed = false;

    var button_iterator = std.mem.splitScalar(u8, buttons, ' ');

    while (button_iterator.next()) |button| {
        var new_display = try utils.pressButton(display, button);

        if (new_display > 9999) {
            new_display = display;
        } else {
            if (!utils.numInArray(nums.items, display)) {
                nums_changed = true;
                try nums.append(std.heap.page_allocator, display);
            }
        }

        try new_displays.append(std.heap.page_allocator, new_display);
    }

    if (!nums_changed) return;

    for (new_displays.items) |new_display| {
        try loopThroughButtons(
            buttons,
            new_display,
            max_depth - 1,
            nums,
        );
    }
}
