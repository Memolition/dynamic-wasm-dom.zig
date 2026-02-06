const std = @import("std");

pub const c = @cImport({
    @cInclude("emscripten.h");
    @cInclude("emscripten/html5.h");
});

pub extern fn emscripten_run_script(script: [*]const u8) void;

pub fn createElement(tag: [:0]const u8, id: ?[:0]const u8) void {
    var js_buf: [512:0]u8 = undefined;
    const js: [:0]const u8 = if (id) |i|
        std.fmt.bufPrintZ(
            &js_buf,
            "window.zigElems ||= []; window.zigElems['{s}'] = document.createElement('{s}');window.zigElems['{s}'].id='{s}';",
            .{ i, tag, i, i },
        ) catch return
    else
        std.fmt.bufPrintZ(
            &js_buf,
            "window.zigElems ||= []; window.zigElems['{s}'] = document.createElement('{s}');",
            .{ "", tag },
        ) catch return;
    emscripten_run_script(js.ptr);
}

pub fn appendChild(parent_id: [:0]const u8, child_id: [:0]const u8) void {
    var js_buf: [256:0]u8 = undefined;

    const js = std.fmt.bufPrintZ(
        &js_buf,
        "window.zigElems['{s}'].appendChild(window.zigElems['{s}']);",
        .{ parent_id, child_id },
    ) catch return;
    std.debug.print("JS: {s}\n", .{js});
    emscripten_run_script(js.ptr);
}

pub fn setAttribute(elem_id: [:0]const u8, name: [:0]const u8, value: [:0]const u8) void {
    var js_buf: [256:0]u8 = undefined;
    const js = std.fmt.bufPrintZ(
        &js_buf,
        "window.zigElems['{s}'].setAttribute('{s}','{s}');",
        .{ elem_id, name, value },
    ) catch return;
    emscripten_run_script(js.ptr);
}

pub fn setInnerText(elem_id: [:0]const u8, text: [:0]const u8) void {
    var js_buf: [256:0]u8 = undefined;
    const js = std.fmt.bufPrintZ(
        &js_buf,
        "window.zigElems['{s}'].innerText = '{s}';",
        .{ elem_id, text },
    ) catch return;
    emscripten_run_script(js.ptr);
}

pub fn setInnerHTML(elem_id: [:0]const u8, html: [:0]const u8) void {
    var js_buf: [256:0]u8 = undefined;
    const js = std.fmt.bufPrintZ(
        &js_buf,
        "window.zigElems['{s}'].innerHTML = '{s}';",
        .{ elem_id, html },
    ) catch return;
    emscripten_run_script(js.ptr);
}

pub fn setClickCallback(
    elem_id: [:0]const u8,
    user_data: ?*anyopaque,
    callback: c.em_mouse_callback_func,
) i32 {
    var selector_buf: [256:0]u8 = undefined;
    const selector = std.fmt.bufPrintZ(&selector_buf, "#{s}", .{elem_id}) catch return -1;
    return c.emscripten_set_click_callback(selector.ptr, user_data, false, callback);
}

pub fn cacheExisting(id: [:0]const u8) void {
    var js_buf: [128:0]u8 = undefined;
    const js = std.fmt.bufPrintZ(&js_buf, "window.zigElems ||= []; window.zigElems['{s}'] = document.getElementById('{s}');", .{ id, id }) catch return;
    emscripten_run_script(js.ptr);
}
