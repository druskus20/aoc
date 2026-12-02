const std = @import("std");
const Io = std.Io;

pub fn readInput(init: std.process.Init, day: u32) ![]u8 {
    const file_path = std.fmt.allocPrint(init.arena, "input/day{d}.txt", .{day}) catch return error.OutOfMemory;

    const file = try std.fs.path.openFile(file_path, .{});

    const input = try file.readToEndAlloc(init.arena, 1024);
    return input;
}
