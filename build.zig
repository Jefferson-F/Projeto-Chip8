const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe_mod = b.createModule(.{
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = "chip8",
        .root_module = exe_mod,
    });

    exe.root_module.addCMacro("PLATFORM_DESKTOP", "1");
    exe.root_module.addCMacro("GRAPHICS_API_OPENGL_33", "1");

    exe.addIncludePath(b.path("vendor/raylib/src"));
    exe.addIncludePath(b.path("vendor/raylib/src/external/glfw/include"));

    exe.addCSourceFiles(.{
        .files = &.{
            "src/main.c",
            "vendor/raylib/src/rcore.c",
            "vendor/raylib/src/rshapes.c",
            "vendor/raylib/src/rtextures.c",
            "vendor/raylib/src/rtext.c",
            "vendor/raylib/src/external/glfw/src/context.c",
            "vendor/raylib/src/external/glfw/src/init.c",
            "vendor/raylib/src/external/glfw/src/input.c",
            "vendor/raylib/src/external/glfw/src/monitor.c",
            "vendor/raylib/src/external/glfw/src/platform.c",
            "vendor/raylib/src/external/glfw/src/vulkan.c",
            "vendor/raylib/src/external/glfw/src/window.c",
            "vendor/raylib/src/external/glfw/src/egl_context.c",
            "vendor/raylib/src/external/glfw/src/osmesa_context.c",
        },
        .flags = &.{"-std=c99"},
    });

    exe.linkLibC();

    switch (target.result.os.tag) {
        .linux => {
            exe.root_module.addCMacro("_GLFW_X11", "1");
            exe.addCSourceFiles(.{
                .files = &.{
                    "vendor/raylib/src/external/glfw/src/posix_module.c",
                    "vendor/raylib/src/external/glfw/src/posix_time.c",
                    "vendor/raylib/src/external/glfw/src/posix_thread.c",
                    "vendor/raylib/src/external/glfw/src/x11_init.c",
                    "vendor/raylib/src/external/glfw/src/x11_monitor.c",
                    "vendor/raylib/src/external/glfw/src/x11_window.c",
                    "vendor/raylib/src/external/glfw/src/xkb_unicode.c",
                    "vendor/raylib/src/external/glfw/src/glx_context.c",
                    "vendor/raylib/src/external/glfw/src/linux_joystick.c",
                    "vendor/raylib/src/external/glfw/src/posix_poll.c",
                },
                .flags = &.{"-std=c99"},
            });
            exe.linkSystemLibrary("GL");
            exe.linkSystemLibrary("m");
            exe.linkSystemLibrary("pthread");
            exe.linkSystemLibrary("dl");
            exe.linkSystemLibrary("rt");
            exe.linkSystemLibrary("X11");
        },
        .windows => {
            exe.root_module.addCMacro("_GLFW_WIN32", "1");
            exe.addCSourceFiles(.{
                .files = &.{
                    "vendor/raylib/src/external/glfw/src/win32_module.c",
                    "vendor/raylib/src/external/glfw/src/win32_init.c",
                    "vendor/raylib/src/external/glfw/src/win32_joystick.c",
                    "vendor/raylib/src/external/glfw/src/win32_monitor.c",
                    "vendor/raylib/src/external/glfw/src/win32_time.c",
                    "vendor/raylib/src/external/glfw/src/win32_thread.c",
                    "vendor/raylib/src/external/glfw/src/win32_window.c",
                    "vendor/raylib/src/external/glfw/src/wgl_context.c",
                    "vendor/raylib/src/raudio.c",
                },
                .flags = &.{"-std=c99"},
            });
            exe.linkSystemLibrary("opengl32");
            exe.linkSystemLibrary("gdi32");
            exe.linkSystemLibrary("winmm");
        },
        .macos => {
            exe.root_module.addCMacro("_GLFW_COCOA", "1");
            exe.linkFramework("OpenGL");
            exe.linkFramework("Cocoa");
            exe.linkFramework("IOKit");
            exe.linkFramework("CoreVideo");
        },
        else => {},
    }

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());

    const run_step = b.step("run", "Run CHIP-8 emulator");
    run_step.dependOn(&run_cmd.step);
}
