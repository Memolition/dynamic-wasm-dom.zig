const std = @import("std");
const DOM = @import("dom.zig");
const comp_fac = @import("component_factory.zig");
const demo_reg = @import("demo/registry.zig");

const c = @cImport({
    @cInclude("emscripten.h");
    @cInclude("emscripten/html5.h");
});

extern fn emscripten_run_script(script: [*]const u8) void;

var fixed_buffer: [1024 * 1024]u8 = undefined;
var fba = std.heap.FixedBufferAllocator.init(&fixed_buffer);

export fn main() c_int {
    emscripten_run_script("document.getElementById('app').innerHTML = 'SIMPLE TEST WORKS'");

    DOM.cacheExisting("app");

    var factory = try comp_fac.Factory.init(fba.allocator());

    // register demo-specific components
    demo_reg.register(&factory) catch |err| {
        std.debug.print("Register failed: {}\n", .{err});
        return 1;
    };

    const counter_ctx = factory.mountComponent("counter", "app", fba.allocator()) catch |err| {
        std.debug.print("Mount failed: {}\n", .{err});
        factory.deinit();
        return 1;
    };

    std.debug.print("Counter mounted: {}\n", .{counter_ctx.?});

    factory.deinit();
    return 0;
}
