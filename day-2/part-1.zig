pub fn solution(program: []const u8) usize {
    const pattern = "roygbv";

    var distance: usize = 0;

    for (program) |instruction| {
        distance += 1;
        while (instruction != pattern[distance % pattern.len]) {
            distance += 1;
        }
    }

    return distance;
}
