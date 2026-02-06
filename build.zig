const std = @import("std");
const zemscripten = @import("zemscripten");

pub fn build(b: *std.Build) !void {
    const activateEmsdk = zemscripten.activateEmsdkStep(b);
    const activate = b.step("activate", "Activate emsdk");
    activate.dependOn(activateEmsdk);

    const target = b.standardTargetOptions(.{
        .default_target = .{
            .cpu_arch = .wasm32,
            .os_tag = .emscripten,
            .cpu_features_add = std.Target.wasm.featureSet(&[_]std.Target.wasm.Feature{
                .atomics,
                .bulk_memory,
                .tail_call,
            }),
        },
    });
    //const optimize = b.standardOptimizeOption(.{});
    const optimize = b.standardOptimizeOption(.{});

    const lib = b.addLibrary(.{
        .name = "main",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    lib.rdynamic = true;

    const emsdk = b.dependency("emsdk", .{}).path("/Users/moh/emsdk/upstream/emscripten/cache/sysroot/include");
    lib.addSystemIncludePath(emsdk);

    // lib.addIncludePath(.{ .cwd_relative = "/Users/moh/emsdk/upstream/emscripten/cache/sysroot/include" });
    // lib.addIncludePath(.{ .cwd_relative = "/Users/moh/emsdk/upstream/emscripten/cache/sysroot/include/emscripten" });
    // lib.addLibraryPath(.{ .cwd_relative = "/Users/moh/emsdk/upstream/emscripten/cache/sysroot/lib/wasm32-emscripten" });
    // lib.linkSystemLibrary("html5");
    lib.linkLibC();

    const emcc_flags = zemscripten.emccDefaultFlags(b.allocator, .{
        .optimize = optimize,
        .fsanitize = false,
    });

    var emcc_settings = zemscripten.emccDefaultSettings(b.allocator, .{
        .optimize = optimize,
        .emsdk_allocator = .dlmalloc,
    });

    try emcc_settings.put("ERROR_ON_UNDEFINED_SYMBOLS", "0");
    try emcc_settings.put("EXPORTED_FUNCTIONS", "['_main']");
    try emcc_settings.put("EXPORTED_RUNTIME_METHODS", "['ccall', 'cwrap']");

    const emcc_step = zemscripten.emccStep(b, &.{}, &.{lib}, .{
        .optimize = optimize,
        .flags = emcc_flags,
        .settings = emcc_settings,
        .out_file_name = "main.mjs",
        .install_dir = .prefix,
    });

    inline for (.{
        "src/demo/index.html",
    }) |sub_path| {
        const file = b.addInstallFile(
            b.path(sub_path),
            std.fs.path.basename(sub_path),
        );
        emcc_step.dependOn(&file.step);
    }
    b.getInstallStep().dependOn(emcc_step);
}
