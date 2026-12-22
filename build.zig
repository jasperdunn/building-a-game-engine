const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const sdl3 = b.dependency("sdl3", .{
        .target = target,
        .optimize = optimize,
    });

    for (try findFolders(b)) |folder| {
        const article = std.fs.path.dirname(folder).?;
        const begin_or_end = std.fs.path.basename(folder);

        const exe = b.addExecutable(.{
            // The name of a program can't have a slash in it.
            .name = b.fmt("{s}-{s}", .{ article, begin_or_end }),
            .root_module = b.createModule(.{
                .root_source_file = b.path(b.pathJoin(&.{ folder, "src/main.zig" })),
                .target = target,
                .optimize = optimize,
                .imports = &.{
                    .{ .name = "sdl3", .module = sdl3.module("sdl3") },
                },
            }),
        });

        b.installArtifact(exe);

        const run_step = b.step(folder, "");
        run_step.dependOn(&b.addRunArtifact(exe).step);
    }
}

fn findFolders(b: *std.Build) ![]const []const u8 {
    const io = b.graph.io;

    var root = try b.build_root.handle.openDir(io, ".", .{ .iterate = true });
    defer root.close(io);

    var folders: std.ArrayList([]const u8) = .empty;
    var entries = root.iterate();

    while (try entries.next(io)) |entry| {
        if (entry.kind != .directory or !std.ascii.isDigit(entry.name[0])) {
            continue;
        }

        for ([_][]const u8{ "begin", "end" }) |begin_or_end| {
            const folder = b.fmt("{s}/{s}", .{ entry.name, begin_or_end });

            // Some articles don't have a `begin` folder.
            root.access(io, b.fmt("{s}/src/main.zig", .{folder}), .{}) catch {
                continue;
            };

            try folders.append(b.allocator, folder);
        }
    }

    std.mem.sort([]const u8, folders.items, {}, comparePaths);

    return folders.items;
}

fn comparePaths(_: void, a: []const u8, b: []const u8) bool {
    return std.mem.lessThan(u8, a, b);
}
