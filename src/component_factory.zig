const std = @import("std");
const Component = @import("component.zig");

pub const ComponentFn = *const fn (std.mem.Allocator, [:0]const u8) anyerror!*Component.ComponentCtx;

pub const Factory = struct {
    map: std.StringHashMap(ComponentFn),
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) !Factory {
        var f = Factory{
            .map = undefined,
            .allocator = allocator,
        };
        f.map = std.StringHashMap(ComponentFn).init(f.allocator);
        return f;
    }

    pub fn deinit(self: *Factory) void {
        self.map.deinit();
    }

    pub fn register(self: *Factory, name: []const u8, fn_ptr: ComponentFn) !void {
        try self.map.put(name, fn_ptr);
    }

    pub fn mountComponent(self: *Factory, comp_type: []const u8, parent_id: [:0]const u8, alloc: std.mem.Allocator) !?*Component.ComponentCtx {
        if (self.map.get(comp_type)) |factory| {
            return try factory(alloc, parent_id);
        }
        return null;
    }
};
