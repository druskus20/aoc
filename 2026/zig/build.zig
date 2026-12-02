const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const common = b.createModule(.{
        .root_source_file = b.path("src/common.zig"),
        .target = target,
    });

    const days = [_][]const u8{
        "day01",
        "day02",
    };

    for (days) |day| {
        const file = b.fmt("src/{s}.zig", .{day});

        const exe = b.addExecutable(.{
            .name = day,
            .root_module = b.createModule(.{
                .root_source_file = b.path(file),
                .target = target,
                .optimize = optimize,
                .imports = &.{
                    .{ .name = "common", .module = common },
                },
            }),
        });

        b.installArtifact(exe);

        const run_cmd = b.addRunArtifact(exe);
        run_cmd.addPassthruArgs();

        const step = b.step(day, b.fmt("Run {s}", .{day}));
        step.dependOn(&run_cmd.step);
    }

    registerFetchStep(b);
}

/// Always registered (so -Dday/-Dyear are valid options), but only executed
/// on `zig build fetch`. Keep this free of side effects: errors go through
/// b.addFail so they only fire when the fetch step is actually requested.
fn registerFetchStep(b: *std.Build) void {
    const fetch_step = b.step("fetch", "Fetch Advent of Code input (-Dday=N [-Dyear=YYYY])");

    const day = b.option(u8, "day", "Advent of Code day (1-25)");
    const year = b.option(u16, "year", "Advent of Code year") orelse 2026;

    const d = day orelse {
        fetch_step.dependOn(&b.addFail("fetch requires -Dday=<1-25>").step);
        return;
    };
    if (d < 1 or d > 25) {
        fetch_step.dependOn(&b.addFail("-Dday must be between 1 and 25").step);
        return;
    }

    const output = b.fmt("inputs/day{d:0>2}.txt", .{d});

    // AOC_SESSION is read by the shell at run time, so it never ends up in the
    // build graph and a missing session only breaks this step.
    const cmd = b.addSystemCommand(&.{
        "sh", "-c",
        b.fmt(
            \\: "${{AOC_SESSION:?AOC_SESSION is not set}}"
            \\mkdir -p inputs
            \\curl -sSf -H "Cookie: session=$AOC_SESSION" https://adventofcode.com/{d}/day/{d}/input -o {s}
        , .{ year, d, output }),
    });

    fetch_step.dependOn(&cmd.step);
}
