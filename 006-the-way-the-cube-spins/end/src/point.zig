const sdl3 = @import("sdl3");
const math = @import("math.zig");
const Vec3 = math.Vec3;

pub const Point = struct {
    position: Vec3,
    size: f32,

    pub fn toFPoint(self: Point) sdl3.rect.FPoint {
        return .{ .x = self.position.x, .y = self.position.y };
    }

    pub fn toRect(self: Point) sdl3.rect.FRect {
        const half_size = self.size / 2;

        return .{
            .x = self.position.x - half_size,
            .y = self.position.y - half_size,
            .w = self.size,
            .h = self.size,
        };
    }

    /// Convert a point from view space to normalized device coordinates (NDC)
    /// by applying a basic perspective projection and the perspective divide.
    pub fn toNDC(self: Point) Point {
        return .{
            .position = .{
                // We divide x and y by the point's distance from the camera, which is -z since the
                // camera faces down the negative z-axis. This makes things appear smaller the
                // further away they are. This is the perspective divide.
                .x = self.position.x / -self.position.z,
                .y = self.position.y / -self.position.z,
                .z = self.position.z,
            },
            .size = self.size,
        };
    }

    /// Convert a point from normalized device coordinates to screen space coordinates (pixels).
    /// This is known as the viewport transform.
    pub fn toScreenSpace(self: Point, width: f32, height: f32) Point {
        return .{
            .position = .{
                .x = (self.position.x + 1) / 2 * width,
                // We have to flip the sign for the y-axis, since NDCs have +y up,
                // whereas screen space coordinates have +y down.
                .y = (1 - self.position.y) / 2 * height,
                .z = self.position.z,
            },
            .size = self.size,
        };
    }
};
