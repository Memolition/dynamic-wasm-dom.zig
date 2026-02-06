const std = @import("std");
const Component = @import("../../component.zig");
const DOM = @import("../../dom.zig");
const Button = @import("./button.zig").Button;

extern fn emscripten_run_script(script: [*]const u8) void;

var global_counter_state: i32 = 5;

pub const Counter = struct {
    ctx: *Component.ComponentCtx,

    fn counterClickCallback(event_type: c_int, mouse_event: [*c]const DOM.c.EmscriptenMouseEvent, _: ?*anyopaque) callconv(.c) bool {
        _ = event_type;
        _ = mouse_event;

        global_counter_state += 1;

        std.debug.print("Zig Counter: {}\n", .{global_counter_state});
        return true;
    }

    pub fn create(alloc: std.mem.Allocator, parent_id: [:0]const u8) !*Component.ComponentCtx {
        const ctx = try alloc.create(Component.ComponentCtx);
        var id_buf: [128:0]u8 = undefined;
        const counter_id: [:0]const u8 = std.fmt.bufPrintZ(&id_buf, "{s}_counter_{}", .{ parent_id, std.time.milliTimestamp() }) catch unreachable;

        DOM.createElement("div", counter_id);
        DOM.setAttribute(counter_id, "class", "counter");
        DOM.appendChild(parent_id, counter_id);

        ctx.* = .{
            .parent = null,
            .elem = null,
            .state = 0,
            .children = try std.ArrayList(*Component.Component).initCapacity(alloc, 1),
            .id = try alloc.dupeZ(u8, counter_id),
        };

        const btn_ctx = try Button.create(alloc, counter_id, "Increment");

        var check_buf: [256:0]u8 = undefined;
        const js_check = std.fmt.bufPrintZ(&check_buf, "console.log('Is button in DOM?', !!document.getElementById('{s}'));", .{btn_ctx.id}) catch unreachable;
        DOM.emscripten_run_script(js_check.ptr);

        const ret = DOM.setClickCallback(btn_ctx.id, ctx, counterClickCallback);
        if (ret != 0) {
            std.debug.print("Failed to attach callback to '{s}' (Error: {})\n", .{ btn_ctx.id, ret });
        } else {
            std.debug.print("Callback attached to '{s}'\n", .{btn_ctx.id});
        }

        std.debug.print("Counter created: {s}\n", .{counter_id});
        return ctx;
    }
};
