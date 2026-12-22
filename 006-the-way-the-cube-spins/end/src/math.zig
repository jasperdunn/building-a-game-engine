pub const Vec3 = struct {
    x: f32,
    y: f32,
    z: f32,

    pub fn init(x: f32, y: f32, z: f32) Vec3 {
        return .{ .x = x, .y = y, .z = z };
    }

    pub fn rotateX(self: Vec3, radians: f32) Vec3 {
        const sin = @sin(radians);
        const cos = @cos(radians);

        return .{
            .x = self.x,
            .y = self.y * cos - self.z * sin,
            .z = self.y * sin + self.z * cos,
        };
    }

    pub fn rotateY(self: Vec3, radians: f32) Vec3 {
        const sin = @sin(radians);
        const cos = @cos(radians);

        return .{
            .x = self.x * cos + self.z * sin,
            .y = self.y,
            .z = -self.x * sin + self.z * cos,
        };
    }

    pub fn add(self: Vec3, other: Vec3) Vec3 {
        return .{
            .x = self.x + other.x,
            .y = self.y + other.y,
            .z = self.z + other.z,
        };
    }
};
