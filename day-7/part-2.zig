const std = @import("std");

pub fn solution(locations: []const u8) Point {
    var equations = parseLocations(locations) catch unreachable;
    defer equations.deinit(std.heap.page_allocator);

    var ids: IDMap = .init(std.heap.page_allocator);
    defer ids.deinit();

    for (equations.items) |equation| {
        intern(&ids, equation.left_operand) catch unreachable;
        intern(&ids, equation.right_operand1) catch unreachable;
        intern(&ids, equation.right_operand2) catch unreachable;
    }

    const matrix = buildMatrix(equations.items, ids) catch unreachable;
    defer matrix.deinit();

    const pivots = std.heap.page_allocator.alloc(?usize, ids.count()) catch unreachable;
    defer std.heap.page_allocator.free(pivots);

    matrix.gaussJordan(pivots);

    const target = ids.get("X") orelse unreachable;

    const row = pivots[target] orelse unreachable;
    const pivot = matrix.at(row, target).*;

    return Point{
        .x = @intCast(@divExact(matrix.at(row, matrix.rhsX()).*, pivot)),
        .y = @intCast(@divExact(matrix.at(row, matrix.rhsY()).*, pivot)),
    };
}

pub const Point = struct {
    x: i32,
    y: i32,
};

const Equation = struct {
    left_coefficient: i32,
    left_operand: Operand,
    right_operand1: Operand,
    right_operand2: Operand,
};

const Operand = union(enum) {
    Value: Point,
    Variable: []const u8,
};

const EquationList = std.ArrayList(Equation);
const IDMap = std.StringHashMap(usize);

const Matrix = struct {
    data: []i64,
    rows: usize,
    cols: usize,

    fn init(rows: usize, n_vars: usize) !Matrix {
        const cols = n_vars + 2;
        const data = try std.heap.page_allocator.alloc(i64, rows * cols);
        @memset(data, 0);
        return .{ .data = data, .rows = rows, .cols = cols };
    }

    fn deinit(self: Matrix) void {
        std.heap.page_allocator.free(self.data);
    }

    fn at(self: Matrix, row: usize, col: usize) *i64 {
        return &self.data[row * self.cols + col];
    }

    fn nVars(self: Matrix) usize {
        return self.cols - 2;
    }
    fn rhsX(self: Matrix) usize {
        return self.cols - 2;
    }
    fn rhsY(self: Matrix) usize {
        return self.cols - 1;
    }

    fn swapRows(self: Matrix, a: usize, b: usize) void {
        if (a == b) return;

        for (0..self.cols) |col| {
            std.mem.swap(i64, self.at(a, col), self.at(b, col));
        }
    }

    fn addTo(self: Matrix, row: usize, col: usize, value: i64) void {
        self.at(row, col).* += value;
    }

    fn addConstant(self: Matrix, row: usize, point: Point, scale: i64) void {
        self.addTo(row, self.rhsX(), scale * point.x);
        self.addTo(row, self.rhsY(), scale * point.y);
    }

    fn addEquation(self: Matrix, row: usize, ids: IDMap, equation: Equation) void {
        const coefficient: i64 = equation.left_coefficient;

        switch (equation.left_operand) {
            .Variable => |name| self.addTo(row, ids.get(name).?, coefficient),
            .Value => |point| self.addConstant(row, point, -coefficient),
        }

        for ([_]Operand{ equation.right_operand1, equation.right_operand2 }) |operand| {
            switch (operand) {
                .Variable => |name| self.addTo(row, ids.get(name).?, -1),
                .Value => |point| self.addConstant(row, point, 1),
            }
        }
    }

    fn gaussJordan(self: Matrix, pivots: []?usize) void {
        var row: usize = 0;

        for (0..self.nVars()) |col| {
            pivots[col] = null;
            if (row >= self.rows) continue;

            {
                var pivot = row;
                while (pivot < self.rows and self.at(pivot, col).* == 0) pivot += 1;
                if (pivot == self.rows) continue;
                self.swapRows(row, pivot);
            }

            const pivot = self.at(row, col).*;
            for (0..self.rows) |i| {
                if (i == row) continue;
                const factor = self.at(i, col).*;
                if (factor == 0) continue;
                for (0..self.cols) |j| {
                    self.at(i, j).* = pivot * self.at(i, j).* - factor * self.at(row, j).*;
                }
                self.reduceRow(i);
            }

            pivots[col] = row;
            row += 1;
        }
    }

    fn reduceRow(self: Matrix, row: usize) void {
        var gcd: u64 = 0;

        for (0..self.cols) |col| {
            const value = self.at(row, col).*;
            if (value != 0) gcd = std.math.gcd(gcd, @abs(value));
        }

        if (gcd <= 1) return;

        for (0..self.cols) |col| {
            self.at(row, col).* = @divExact(self.at(row, col).*, @as(i64, @intCast(gcd)));
        }
    }
};

fn buildMatrix(equations: []const Equation, ids: IDMap) !Matrix {
    const matrix = try Matrix.init(equations.len, ids.count());

    for (equations, 0..) |equation, row| {
        matrix.addEquation(row, ids, equation);
    }

    return matrix;
}

fn intern(ids: *IDMap, operand: Operand) !void {
    switch (operand) {
        .Value => {},
        .Variable => |name| {
            const result = try ids.getOrPut(name);
            if (!result.found_existing) result.value_ptr.* = ids.count() - 1;
        },
    }
}

fn parseLocations(locations: []const u8) !EquationList {
    var equations: EquationList = .empty;

    var lines = std.mem.splitScalar(u8, locations, '\n');

    while (lines.next()) |raw| {
        const location = std.mem.trim(u8, raw, "\r");
        if (location.len == 0) continue;

        const first = std.mem.indexOfScalar(u8, location, ' ').?;
        const dest = location[0..first];
        const second = std.mem.indexOfScalarPos(u8, location, first + 1, ' ').?;

        switch (location[second + 1]) {
            'a' => {
                const third = std.mem.indexOfScalarPos(u8, location, second + 1, ' ').?;

                try equations.append(std.heap.page_allocator, Equation{
                    .left_coefficient = 1,
                    .left_operand = Operand{ .Variable = dest },
                    .right_operand1 = Operand{ .Value = try parsePoint(location[third + 1 ..]) },
                    .right_operand2 = Operand{ .Value = Point{ .x = 0, .y = 0 } },
                });
            },
            'b' => {
                const third = std.mem.indexOfScalarPos(u8, location, second + 1, ' ').?;
                const fourth = std.mem.indexOfScalarPos(u8, location, third + 1, ' ').?;
                const fifth = std.mem.indexOfScalarPos(u8, location, fourth + 1, ' ').?;

                try equations.append(std.heap.page_allocator, Equation{
                    .left_coefficient = 2,
                    .left_operand = Operand{ .Variable = dest },
                    .right_operand1 = Operand{ .Variable = location[third + 1 .. fourth] },
                    .right_operand2 = Operand{ .Variable = location[fifth + 1 ..] },
                });
            },
            else => {
                const third = std.mem.indexOfScalarPos(u8, location, second + 1, ' ').?;
                const fourth = std.mem.indexOfScalarPos(u8, location, third + 1, ' ').?;

                try equations.append(std.heap.page_allocator, Equation{
                    .left_coefficient = 1,
                    .left_operand = Operand{ .Variable = dest },
                    .right_operand1 = Operand{ .Value = try parsePoint(location[second + 1 .. third]) },
                    .right_operand2 = Operand{ .Variable = location[fourth + 1 ..] },
                });
            },
        }
    }

    return equations;
}

fn parsePoint(point: []const u8) !Point {
    const comma_index = std.mem.findScalar(u8, point, ',') orelse return error.NoComma;

    return Point{
        .x = try std.fmt.parseInt(i32, point[0..comma_index], 10),
        .y = try std.fmt.parseInt(i32, point[comma_index + 1 ..], 10),
    };
}
