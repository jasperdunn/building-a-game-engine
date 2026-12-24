const std = @import("std");
const sdl3 = @import("sdl3");
const Point = @import("point.zig").Point;
const math = @import("math.zig");
const Vec3 = math.Vec3;

const window_width = 1280;
const window_height = 720;

pub fn main() !void {
    try sdl3.init(.{ .video = true });
    defer sdl3.shutdown();

    const window, const renderer = try sdl3.render.Renderer.initWithWindow(
        "What's up? SDL3",
        window_width,
        window_height,
        .{},
    );
    defer window.deinit();
    defer renderer.deinit();

    // This built-in feature of the SDL Renderer allows us to sync to the display's refresh rate
    // instead of hardcoding an FPS cap like we were doing in "The square moves faster on my machine".
    // https://www.jasperdunn.com/blog/the-square-moves-faster-on-my-machine/
    try renderer.setVSync(.{ .on_each_num_refresh = 1 });

    const vertices = [_]Vec3{
        // Front square
        .init(1, 1, 1),
        .init(-1, 1, 1),
        .init(1, -1, 1),
        .init(-1, -1, 1),

        // Back square
        .init(1, 1, -1),
        .init(-1, 1, -1),
        .init(1, -1, -1),
        .init(-1, -1, -1),
    };

    const edges = [_][2]usize{
        // Front square
        .{ 0, 1 }, .{ 2, 3 }, .{ 0, 2 }, .{ 1, 3 },

        // Back square
        .{ 4, 5 }, .{ 6, 7 }, .{ 4, 6 }, .{ 5, 7 },

        // Connecting the front and back squares
        .{ 0, 4 }, .{ 1, 5 }, .{ 2, 6 }, .{ 3, 7 },
    };

    var distance: f32 = 8;
    const movement_speed: f32 = 4;
    var radians: f32 = 0;
    const radians_per_second: f32 = 1;

    var running = true;
    var previous_frame_ns = sdl3.timer.getNanosecondsSinceInit();

    // Render loop
    while (running) {
        // Calculate delta time
        const current_frame_ns = sdl3.timer.getNanosecondsSinceInit();
        defer previous_frame_ns = current_frame_ns;
        const delta_ns = current_frame_ns - previous_frame_ns;
        const delta_seconds = @as(f32, @floatFromInt(delta_ns)) / std.time.ns_per_s;

        // Event loop
        while (sdl3.events.poll()) |event| {
            switch (event) {
                .quit => running = false,
                .key_down => |keyboard| {
                    if (keyboard.key == .escape) {
                        running = false;
                    }
                },
                else => {},
            }
        }

        // Update
        const keys = sdl3.keyboard.getState();

        if (keys[@intFromEnum(sdl3.Scancode.w)]) {
            distance -= movement_speed * delta_seconds;
        } else if (keys[@intFromEnum(sdl3.Scancode.s)]) {
            distance += movement_speed * delta_seconds;
        }

        // We're clamping the distance so we don't move too close or too far away.
        distance = @min(8, @max(3, distance));

        radians = @mod(radians + radians_per_second * delta_seconds, std.math.tau * 2);

        // Draw
        try renderer.setDrawColor(.{ .r = 227, .g = 115, .b = 94, .a = 255 });
        try renderer.clear();

        try renderer.setDrawColor(.{ .r = 0, .g = 0, .b = 0, .a = 255 });

        var screen_positions: [vertices.len]sdl3.rect.FPoint = undefined;

        // Vertices
        for (vertices, 0..) |model_position, index| {
            const view_position = model_position
                .rotateY(radians)
                .rotateX(radians / 2)
                .add(.init(0, 0, -distance));

            const point = Point{ .position = view_position, .size = 20 };
            const screen_point = point.toNDC().toScreenSpace(window_width, window_height);

            screen_positions[index] = .{ .x = screen_point.position.x, .y = screen_point.position.y };
            try renderer.renderFillRect(screen_point.toRect());
        }

        // Edges
        for (edges) |edge| {
            const start = screen_positions[edge[0]];
            const end = screen_positions[edge[1]];

            try renderer.renderLine(start, end);
        }

        try renderer.present();
    }
}
