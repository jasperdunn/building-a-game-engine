const sdl3 = @import("sdl3");

pub const Point = struct {
    x: f32,
    y: f32,
    size: f32,

    pub fn toRect(self: Point) sdl3.rect.FRect {
        const half_size = self.size / 2;

        return .{
            .x = self.x - half_size,
            .y = self.y - half_size,
            .w = self.size,
            .h = self.size,
        };
    }

    /// Convert a point from Normalized Device Coordinates to Screen Space Coordinates (pixels).
    /// This is known as the viewport transform.
    pub fn toScreenSpace(self: Point, width: f32, height: f32) Point {
        return .{
            .x = (self.x + 1) / 2 * width,
            // We have to flip the sign for the Y axis, since NDCs have +Y up,
            // whereas Screen Space Coordinates have +Y down.
            .y = (1 - self.y) / 2 * height,
            .size = self.size,
        };
    }
};
