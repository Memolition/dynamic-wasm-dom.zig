const std = @import("std");

pub const Component = struct {
    id: u32,
    tag: []const u8,
    render: *const fn (*ComponentCtx) void,
    update: ?*const fn (*ComponentCtx, f32) void,
};

pub const ComponentCtx = struct {
    parent: ?*ComponentCtx,
    elem: ?*anyopaque,
    state: usize,
    children: std.ArrayList(*Component),
    id: [:0]u8,
};
