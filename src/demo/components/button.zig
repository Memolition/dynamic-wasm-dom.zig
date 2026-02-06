const std = @import("std");
const Component = @import("../../component.zig");
const DOM = @import("../../dom.zig");

extern fn emscripten_run_script(script: [*]const u8) void;

pub const Button = struct {
    ctx: *Component.ComponentCtx,
    on_click: *const fn () void,

    pub fn create(alloc: std.mem.Allocator, parent_id: [:0]const u8, label: [:0]const u8) !*Component.ComponentCtx {
        const ctx = try alloc.create(Component.ComponentCtx);
        var id_buf: [128:0]u8 = undefined;
        const button_id: [:0]const u8 = std.fmt.bufPrintZ(&id_buf, "{s}_btn_{}", .{ parent_id, std.time.milliTimestamp() }) catch unreachable;

        DOM.createElement("button", button_id);
        DOM.setAttribute(button_id, "class", "counter-btn");
        DOM.appendChild(parent_id, button_id);
        DOM.setInnerText(button_id, label);

        ctx.* = .{
            .parent = null,
            .elem = null,
            .state = 0,
            .children = try std.ArrayList(*Component.Component).initCapacity(alloc, 0),
            .id = try alloc.dupeZ(u8, button_id),
        };

        std.debug.print("Button created: {s}\n", .{button_id});
        return ctx;
    }
};
