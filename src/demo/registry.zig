const std = @import("std");
const ComponentFactory = @import("../component_factory.zig");
const Component = @import("../component.zig");
const Counter = @import("./components/counter.zig").Counter;
const Button = @import("./components/button.zig").Button;

fn button_factory(alloc: std.mem.Allocator, parent_id: [:0]const u8) anyerror!*Component.ComponentCtx {
    return Button.create(alloc, parent_id, "Click me");
}

pub fn register(factory: *ComponentFactory.Factory) !void {
    try factory.register("counter", Counter.create);
    try factory.register("button", button_factory);
}
