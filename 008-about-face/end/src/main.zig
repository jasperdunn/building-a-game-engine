const std = @import("std");
const sdl3 = @import("sdl3");
const Point = @import("point.zig").Point;
const math = @import("math.zig");
const Vec3 = math.Vec3;

const initial_window_width = 1280;
const initial_window_height = 720;
const fov_y: f32 = std.math.degreesToRadians(60);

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

/// Everything that `update` and `draw` need to render a frame.
const Scene = struct {
    renderer: sdl3.render.Renderer,
    distance: f32,
    movement_speed: f32,
    radians: f32,
    radians_per_second: f32,
    previous_frame_ns: u64,
};

pub fn main() !void {
    try sdl3.init(.{ .video = true });
    defer sdl3.shutdown();

    const window, const renderer = try sdl3.render.Renderer.initWithWindow(
        "What's up? SDL3",
        initial_window_width,
        initial_window_height,
        .{ .resizable = true },
    );
    defer window.deinit();
    defer renderer.deinit();

    // This built-in feature of the SDL Renderer allows us to sync to the display's refresh rate
    // instead of hardcoding an FPS cap like we were doing in "The square moves faster on my machine".
    // https://www.jasperdunn.com/blog/the-square-moves-faster-on-my-machine/
    try renderer.setVSync(.{ .on_each_num_refresh = 1 });

    var scene = Scene{
        .renderer = renderer,
        .distance = 8,
        .movement_speed = 4,
        .radians = 0,
        .radians_per_second = 1,
        .previous_frame_ns = sdl3.timer.getNanosecondsSinceInit(),
    };

    const render_while_resizing = try sdl3.events.addWatch(Scene, renderWhileResizing, &scene);
    defer sdl3.events.removeWatch(render_while_resizing, &scene);

    var running = true;

    // Render loop
    while (running) {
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

        update(&scene);
        try draw(&scene);
    }
}

fn update(scene: *Scene) void {
    // Calculate delta time
    const current_frame_ns = sdl3.timer.getNanosecondsSinceInit();
    const delta_ns = current_frame_ns - scene.previous_frame_ns;
    const delta_seconds = @as(f32, @floatFromInt(delta_ns)) / std.time.ns_per_s;
    scene.previous_frame_ns = current_frame_ns;

    const keys = sdl3.keyboard.getState();

    if (keys[@intFromEnum(sdl3.Scancode.w)]) {
        scene.distance -= scene.movement_speed * delta_seconds;
    } else if (keys[@intFromEnum(sdl3.Scancode.s)]) {
        scene.distance += scene.movement_speed * delta_seconds;
    }

    // We're clamping the distance so we don't move too close or too far away.
    scene.distance = @min(8, @max(3, scene.distance));

    scene.radians = @mod(scene.radians + scene.radians_per_second * delta_seconds, std.math.tau * 2);
}

fn draw(scene: *const Scene) !void {
    const width, const height = try scene.renderer.getCurrentOutputSize();
    const window_width: f32 = @floatFromInt(width);
    const window_height: f32 = @floatFromInt(height);
    const aspect_ratio = window_width / window_height;

    try scene.renderer.setDrawColor(.{ .r = 227, .g = 115, .b = 94, .a = 255 });
    try scene.renderer.clear();

    try scene.renderer.setDrawColor(.{ .r = 0, .g = 0, .b = 0, .a = 255 });

    var screen_positions: [vertices.len]sdl3.rect.FPoint = undefined;

    // Vertices
    for (vertices, 0..) |model_position, index| {
        const view_position = model_position
            .rotateY(scene.radians)
            .rotateX(scene.radians / 2)
            .add(.init(0, 0, -scene.distance));

        const point = Point{ .position = view_position, .size = 0.2 };
        const screen_point = point.toNDC(aspect_ratio, fov_y).toScreenSpace(window_width, window_height);

        screen_positions[index] = .{ .x = screen_point.position.x, .y = screen_point.position.y };
        try scene.renderer.renderFillRect(screen_point.toRect());
    }

    // Edges
    for (edges) |edge| {
        const start = screen_positions[edge[0]];
        const end = screen_positions[edge[1]];

        try scene.renderer.renderLine(start, end);
    }

    try scene.renderer.present();
}

fn renderWhileResizing(scene: ?*Scene, event: *sdl3.events.Event) bool {
    switch (event.*) {
        .window_exposed => |window_exposed| {
            if (window_exposed.live_resize) {
                update(scene.?);
                draw(scene.?) catch |err| {
                    std.log.err("Unable to draw while resizing: {s}", .{@errorName(err)});
                };
            }
        },
        else => {},
    }

    // SDL ignores the return value of an event watcher.
    return true;
}
