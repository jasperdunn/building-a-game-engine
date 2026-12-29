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
    /// `fov_y` is the vertical field of view in radians.
    pub fn toNDC(self: Point, aspect_ratio: f32, fov_y: f32) Point {
        // Scales the view so that the edges of the field of view land on the edges of NDC.
        const focal_length = 1 / @tan(fov_y / 2);

        return .{
            .position = .{
                // We divide x and y by the point's distance from the camera, which is -z since the
                // camera faces down the negative z-axis. This makes things appear smaller the
                // further away they are. This is the perspective divide.
                //
                // We also divide x by the aspect ratio. NDC uses a square range of numbers -1 to 1,
                // but our window is wider than it is tall. We keep the correct proportions by
                // scaling x down to compensate for the window stretching.
                .x = self.position.x / -self.position.z * focal_length / aspect_ratio,
                .y = self.position.y / -self.position.z * focal_length,
                .z = self.position.z,
            },
            .size = self.size / -self.position.z * focal_length,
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
            // We multiply by height instead of width because toNDC has already divided x
            // by the aspect ratio, so one meter covers the same number of pixels on both axes.
            // Using width here would scale every point by the aspect ratio.
            .size = self.size / 2 * height,
        };
    }
};
