cmake_minimum_required(VERSION 3.16)

project(raven VERSION 0.3.1 DESCRIPTION "Raven - lightweight multithreaded GUI library in C" LANGUAGES C)

if(APPLE)
	# Cocoa is the native macOS window API; almost all Raven code remains C.
	enable_language(OBJC)
	set(CMAKE_OBJC_STANDARD 11)
	set(CMAKE_OBJC_STANDARD_REQUIRED ON)
	add_compile_definitions(_DARWIN_C_SOURCE)
endif()

# ---------------------------------------------------------------------------
#  Options
# ---------------------------------------------------------------------------

if(EMSCRIPTEN)
    set(RAVEN_PLATFORM "emscripten" CACHE STRING "Window system")
    set(RAVEN_BACKEND_VULKAN OFF CACHE BOOL "Vulkan")
    set(RAVEN_BUILD_WEB OFF CACHE BOOL "Native Chromium embedding")
    set(RAVEN_BUILD_TOOLS OFF CACHE BOOL "Desktop tools")
    set(RAVEN_BUILD_TESTS OFF CACHE BOOL "Native tests")
endif()
option(RAVEN_BACKEND_WEBGL "Compile the WebGL 2 backend" ${EMSCRIPTEN})

# ON when Raven is the project being built, OFF when it is added with add_subdirectory
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
	set(RAVEN_IS_TOP_LEVEL ON)
else()
	set(RAVEN_IS_TOP_LEVEL OFF)
endif()

option(RAVEN_BUILD_SHARED "Build Raven as a shared library (raven.dll / libraven.so)" OFF)
option(RAVEN_BUILD_EXAMPLES "Build the example programs" ${RAVEN_IS_TOP_LEVEL})
option(RAVEN_BUILD_TESTS "Build the tests and the benchmark" ${RAVEN_IS_TOP_LEVEL})
option(RAVEN_BUILD_TOOLS "Build the tools (the designer)" ${RAVEN_IS_TOP_LEVEL})
option(RAVEN_BUILD_INSTALLER "Build the Raven SDK Installer (tools/installer, C++17)" OFF)
option(RAVEN_BUILD_FUZZERS "Build the libFuzzer programs of tests/fuzz (clang; the whole build is instrumented with ASan and UBSan)" OFF)
option(RAVEN_BUILD_WEB "Compile the web pages (raven_web.h: they drive an installed Chromium-based browser) into the library" ON)
option(RAVEN_BACKEND_VULKAN "Compile the Vulkan backend" ON)
option(RAVEN_BACKEND_METAL "Compile the Metal backend (macOS, iOS)" ${APPLE})
if(WIN32 OR (APPLE AND NOT CMAKE_SYSTEM_NAME STREQUAL "iOS") OR (UNIX AND NOT APPLE AND NOT ANDROID AND NOT EMSCRIPTEN))
	set(RAVEN_HAS_DESKTOP_OPENGL ON)
else()
	set(RAVEN_HAS_DESKTOP_OPENGL OFF)
endif()
option(RAVEN_BACKEND_OPENGL "Compile the OpenGL 3.3 backend (Windows, Linux, macOS)" ${RAVEN_HAS_DESKTOP_OPENGL})
option(RAVEN_WITH_STB_IMAGE "Decode PNG / JPEG / BMP / TGA textures with stb_image" ON)
option(RAVEN_WITH_SVG "Draw SVG images (icons) with nanosvg" ON)
option(RAVEN_FETCH_VULKAN_HEADERS "Download the Vulkan headers when no Vulkan SDK is found" ON)
option(RAVEN_REBUILD_SHADERS "Recompile the GLSL shaders (needs glslangValidator or glslc)" OFF)
option(RAVEN_WARNINGS_AS_ERRORS "Treat compiler warnings as errors" OFF)
option(RAVEN_MSVC_STATIC_RUNTIME "Visual C++: link the C runtime statically (/MT) instead of using its DLL (/MD)" OFF)
set(RAVEN_PLATFORM "auto" CACHE STRING "Window system: auto, win32, x11, cocoa, uikit, emscripten, android or null")
option(RAVEN_WAYLAND "Linux and BSD: compile native Wayland beside X11 (nothing of Wayland is needed to build: its libraries are opened at run time)" ON)
set_property(CACHE RAVEN_PLATFORM PROPERTY STRINGS auto win32 x11 cocoa uikit null emscripten android)

if(RAVEN_IS_TOP_LEVEL)
	# one folder for the programs and the DLL, so that a shared build runs in place
	if(NOT CMAKE_RUNTIME_OUTPUT_DIRECTORY)
		set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
	endif()
	# generators with a single configuration (Makefiles, Ninja): optimized by default
	get_property(RAVEN_MULTI_CONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
	if(NOT RAVEN_MULTI_CONFIG AND NOT CMAKE_BUILD_TYPE)
		set(CMAKE_BUILD_TYPE "Release" CACHE STRING "Debug, Release, RelWithDebInfo or MinSizeRel" FORCE)
	endif()
	# Visual Studio: targets sorted in folders, F5 starts an example
	set_property(GLOBAL PROPERTY USE_FOLDERS ON)
	if(RAVEN_BUILD_EXAMPLES)
		set_property(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}" PROPERTY VS_STARTUP_PROJECT raven_editor)
	endif()
endif()

if(MSVC AND RAVEN_MSVC_STATIC_RUNTIME)
	# for a program that must run without the Visual C++ redistributable
	set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
endif()

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
include(RavenCompilerOptions)

if(RAVEN_BUILD_FUZZERS)
	# libFuzzer comes with clang (not with Apple's: on macOS, the clang of Homebrew's llvm);
	# the library is linked into each fuzzer, so it is static
	if(NOT CMAKE_C_COMPILER_ID MATCHES "Clang" OR CMAKE_C_COMPILER_ID STREQUAL "AppleClang" OR MSVC OR RAVEN_BUILD_SHARED)
		message(FATAL_ERROR "RAVEN_BUILD_FUZZERS needs clang with libFuzzer (not Apple clang, not clang-cl) and RAVEN_BUILD_SHARED=OFF")
	endif()
	# every file is instrumented for the coverage of libFuzzer and for the sanitizers, the library
	# included; RAVEN_FUZZING: nothing is downloaded or opened outside (core/fs.c)
	add_compile_options(-fsanitize=fuzzer-no-link,address,undefined -fno-sanitize-recover=undefined -fno-omit-frame-pointer -g)
	add_link_options(-fsanitize=address,undefined)
	add_compile_definitions(RAVEN_FUZZING)
endif()

if(EMSCRIPTEN)
    if(RAVEN_BACKEND_VULKAN OR RAVEN_BUILD_WEB OR RAVEN_BUILD_SHARED)
        message(FATAL_ERROR "Browser builds require RAVEN_BACKEND_VULKAN=OFF, RAVEN_BUILD_WEB=OFF and RAVEN_BUILD_SHARED=OFF")
    endif()
endif()

# ---------------------------------------------------------------------------
#  Window system
# ---------------------------------------------------------------------------

if(RAVEN_PLATFORM STREQUAL "auto")
	if(EMSCRIPTEN)
        set(RAVEN_PLATFORM_SELECTED "emscripten")
	elseif(ANDROID OR CMAKE_SYSTEM_NAME STREQUAL "Android")
		set(RAVEN_PLATFORM_SELECTED "android")
	elseif(WIN32)
		set(RAVEN_PLATFORM_SELECTED "win32")
	elseif(CMAKE_SYSTEM_NAME STREQUAL "iOS")
		set(RAVEN_PLATFORM_SELECTED "uikit")
	elseif(APPLE)
		set(RAVEN_PLATFORM_SELECTED "cocoa")
	elseif(UNIX)
		set(RAVEN_PLATFORM_SELECTED "x11")
	else()
		set(RAVEN_PLATFORM_SELECTED "null")
		message(WARNING "Raven: no native window system is implemented for this OS: building the headless (null) platform only.")
	endif()
else()
	set(RAVEN_PLATFORM_SELECTED "${RAVEN_PLATFORM}")
endif()

# ---------------------------------------------------------------------------
#  Sources
# ---------------------------------------------------------------------------

set(RAVEN_PUBLIC_HEADERS
	include/Raven.h
	include/raven/raven_core.h
	include/raven/raven_window.h
	include/raven/raven_touch.h
	include/raven/raven_style.h
	include/raven/raven_resources.h
	include/raven/raven_widget.h
	include/raven/raven_layout.h
	include/raven/raven_controls.h
	include/raven/raven_text_editor.h
	include/raven/raven_shell.h
	include/raven/raven_dialogs.h
	include/raven/raven_device.h
	include/raven/raven_viewport.h
	include/raven/raven_draw.h
	include/raven/raven_xml.h
	include/raven/raven_script.h
	include/raven/raven_locale.h
	include/raven/raven_accessibility.h
	include/raven/raven_backend.h
	include/raven/raven_host.h
	include/raven/raven_testing.h
	include/raven/raven_android.h
	include/raven/raven_vulkan.h
)

set(RAVEN_CORE_SOURCES
	src/core/base.h
	src/core/context.c
	src/core/locale.c
	src/core/timezone.c
	src/core/accessibility.c
	src/core/accessibility_touch.c
	src/core/context.h
	src/core/deflate.c
	src/core/diff.c
	src/core/diff.h
	src/core/mermaid.c
	src/core/mermaid.h
	src/core/mermaid_layout.c
	src/core/error.c
	src/core/file.c
	src/core/handle.c
	src/core/handle.h
	src/core/heap.c
	src/core/fs.c
	src/core/fs_watch.c
	src/core/fs_watch.h
	src/core/fs.h
	src/core/heap.h
	src/core/jobs.c
	src/core/jobs.h
	src/core/lfmap.c
	src/core/lfmap.h
	src/core/memory.c
	src/core/regex.c
	src/core/regex.h
	src/core/thread.h
	src/core/transfer.c
	src/core/transfer.h
	src/core/utf8.c
)

set(RAVEN_PLATFORM_SOURCES
	src/platform/platform.c
	src/platform/preedit.c
	src/platform/preedit.h
	src/platform/web_input.c
	src/platform/web_input.h
	src/platform/notify.c
	src/platform/services.c
	src/platform/spell.c
	src/platform/spell.h
	src/platform/taskbar.c
	src/platform/tray.c
	src/platform/platform.h
	src/platform/null/null_platform.c
	src/platform/host/host_platform.c
)

set(RAVEN_RENDER_SOURCES
	src/render/draw.c
	src/render/draw.h
	src/render/font.c
	src/render/font_system.c
	src/render/bidi.c
	src/render/font.h
	src/render/font_raster.c
	src/render/icons.c
	src/render/icons.h
	src/render/image_decode.c
	src/render/anim_decode.c
	src/render/image_encode.c
	src/render/svg_decode.c
	src/render/renderer.c
	src/render/renderer.h
	src/render/texture.c
	src/render/shader.c
	src/render/device.c
	src/render/null/null_backend.c
	src/resources/default_font.c
	src/resources/mono_font.c
	src/resources/icons.c
)

set(RAVEN_WIDGET_SOURCES
	src/widget/actions.c
	src/widget/anim.c
	src/widget/events.c
	src/widget/touch.c
	src/widget/text_touch.c
	src/widget/layout.c
	src/widget/direction.c
	src/widget/paint.c
	src/widget/registry.c
	src/widget/style.c
	src/widget/theme.c
	src/widget/look.c
	src/widgets/platform_looks.c
	src/widget/widget.c
	src/widget/widget.h
	src/widget/window.c
	src/widget/window_state.c
	src/widget/inspector.c
	src/widget/testing.c
	src/widget/headless.c
)

set(RAVEN_WIDGETS_SOURCES
	src/widgets/common.c
	src/widgets/common.h
	src/widgets/textedit.c
	src/widgets/spelling.c
	# panels
	src/widgets/background_blur.c
	src/widgets/border.c
	src/widgets/box_panel.c
	src/widgets/canvas.c
	src/widgets/expander.c
	src/widgets/grid.c
	src/widgets/overlay.c
	src/widgets/scroll_box.c
	src/widgets/size_box.c
	src/widgets/splitter.c
	src/widgets/switcher.c
	src/widgets/tab_view.c
	src/widgets/wrap_box.c
	# controls
	src/widgets/button.c
	src/widgets/checkbox.c
	src/widgets/color_picker.c
	src/widgets/timeline.c
	src/widgets/node_graph.c
	src/widgets/canvas_look.c
	src/widgets/block_editor.c
	src/widgets/tile_view.c
	src/widgets/combo_box.c
	src/widgets/image.c
	src/widgets/label.c
	src/widgets/markdown.c
	src/widgets/list_view.c
	src/widgets/menu.c
	src/widgets/progress_bar.c
	src/widgets/slider.c
	src/widgets/spin_box.c
	src/widgets/syntax.c
	src/widgets/text_editor.c
	src/widgets/header_bar.c
	src/widgets/file_browser.c
	src/widgets/dialogs.c
	src/widgets/dock_area.c
	src/widgets/island.c
	src/widgets/text_input.c
	src/widgets/tree_view.c
	src/widgets/viewport.c
	src/widgets/table.c
	src/widgets/tree_table.c
	src/widgets/date_picker.c
	src/widgets/time_picker.c
	src/widgets/toast.c
	src/widgets/breadcrumb.c
	src/widgets/rating.c
	src/widgets/pagination.c
	src/widgets/plot.c
	src/widgets/pdf_view.c
	src/widgets/chart.c
	src/widgets/map_view.c
	src/widgets/carousel.c
	src/widgets/system_web_view.c
	src/widgets/diff_view.c
	src/widgets/mermaid_view.c
	src/widgets/rich_text.c
	src/widgets/rich_text.h
	src/widgets/rich_text_doc.c
	src/widgets/video_view.c
	src/media/media.c
	src/media/media.h
	src/widgets/pdf_document.c
	src/widgets/pdf_print.c
)

set(RAVEN_XML_SOURCES
	src/xml/xml.h
	src/xml/xml_attributes.c
	src/xml/xml_components.c
	src/xml/xml_dom.c
	src/xml/xml_schema.c
	src/xml/xml_loader.c
	src/xml/xml_watch.c
	src/xml/xml_parser.c
)

# Raven Script: the core of the language (rs_*: no dependency on the rest, shared with the
# command line tool and the language server) and its bridge to the library (script_raven.c)
set(RAVEN_SCRIPT_CORE_SOURCES
	src/script/rs.h
	src/script/rs_internal.h
	src/script/rs_common.c
	src/script/rs_builtins.c
	src/script/rs_lexer.c
	src/script/rs_parser.c
	src/script/rs_checker.c
	src/script/rs_compiler.c
	src/script/rs_vm.c
	src/script/rs_batch.c
	src/script/rs_format.c
	src/script/rs_analysis.c
)
# (absolute: the tests and the tools compile them too)
set(RAVEN_SCRIPT_CORE_SOURCES_ABSOLUTE "")
foreach(source ${RAVEN_SCRIPT_CORE_SOURCES})
	list(APPEND RAVEN_SCRIPT_CORE_SOURCES_ABSOLUTE "${CMAKE_CURRENT_SOURCE_DIR}/${source}")
endforeach()
set(RAVEN_SCRIPT_SOURCES
	${RAVEN_SCRIPT_CORE_SOURCES}
	src/script/script_raven.h
	src/script/script_raven.c
)

set(RAVEN_DEFINITIONS "")
set(RAVEN_LIBRARIES "")

# core/file.c uses CoreFoundation even with the null or host platform.
if(APPLE)
	find_library(RAVEN_COREFOUNDATION_FRAMEWORK CoreFoundation REQUIRED)
	list(APPEND RAVEN_LIBRARIES ${RAVEN_COREFOUNDATION_FRAMEWORK})
endif()

# The HTTP(S) image loader uses WinHTTP even in a headless Windows build.
if(WIN32)
	list(APPEND RAVEN_LIBRARIES winhttp)
endif()

# threads
if(WIN32)
	list(APPEND RAVEN_CORE_SOURCES src/core/thread_win32.c)
else()
	list(APPEND RAVEN_CORE_SOURCES src/core/thread_posix.c)
	set(THREADS_PREFER_PTHREAD_FLAG ON)
	find_package(Threads REQUIRED)
	list(APPEND RAVEN_LIBRARIES Threads::Threads)
	# libm, and libdl for loading the Vulkan library at run time
	list(APPEND RAVEN_LIBRARIES m ${CMAKE_DL_LIBS})
endif()

# window system
if(RAVEN_PLATFORM_SELECTED STREQUAL "win32")
	list(APPEND RAVEN_PLATFORM_SOURCES
		src/platform/win32/win32_platform.c
		src/platform/win32/win32_uia.c
		src/platform/win32/win32_manipulation.c
		src/platform/win32/win32_taskbar.c
		src/platform/win32/win32_spell.c
		src/platform/win32/win32_taskbar.h
		src/platform/win32/win32_transfer.c
		src/platform/win32/win32_transfer.h
		src/platform/win32/win32_manipulation.h
		src/platform/win32/win32_web_view.c
		src/platform/win32/win32_web_view.h
		src/platform/win32/webview2_com.h
	)
	list(APPEND RAVEN_DEFINITIONS RAVEN_PLATFORM_WIN32)
	list(APPEND RAVEN_LIBRARIES user32 gdi32 shell32 comdlg32 ole32)
	if(MINGW)
		# some MinGW distributions declare the API of Windows XP unless told otherwise; Raven needs Windows 7
		list(APPEND RAVEN_DEFINITIONS _WIN32_WINNT=0x0601 WINVER=0x0601)
	endif()
elseif(RAVEN_PLATFORM_SELECTED STREQUAL "x11")
	find_package(X11 REQUIRED)
	list(APPEND RAVEN_PLATFORM_SOURCES
		src/platform/x11/x11_platform.c
		src/platform/atspi.c
		src/platform/x11/x11_keys.c
		src/platform/x11/x11_xi2.c
		src/platform/x11/x11_internal.h
		src/platform/sni.c
		src/platform/sni.h
		src/platform/spell_unix.c
	)
	list(APPEND RAVEN_DEFINITIONS RAVEN_PLATFORM_X11)
	list(APPEND RAVEN_LIBRARIES ${X11_X11_LIB})
	if(RAVEN_WAYLAND)
		list(APPEND RAVEN_PLATFORM_SOURCES
			src/platform/wayland/wayland_platform.c
			src/platform/wayland/wayland_protocols.h
		)
		list(APPEND RAVEN_DEFINITIONS RAVEN_PLATFORM_WAYLAND)
	endif()
elseif(RAVEN_PLATFORM_SELECTED STREQUAL "cocoa")
	if(NOT APPLE)
		message(FATAL_ERROR "Raven: the cocoa platform is only available on macOS")
	endif()
	list(APPEND RAVEN_PLATFORM_SOURCES src/platform/cocoa/cocoa_platform.m src/platform/cocoa/cocoa_print.m
		src/platform/cocoa/cocoa_spell.m
		src/platform/apple/webkit_web_view.m src/platform/apple/webkit_web_view.h)
	# (WebKit is opened at run time, when the first SystemWebView is made: it is not linked)
	set_source_files_properties(src/platform/apple/webkit_web_view.m PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
	list(APPEND RAVEN_DEFINITIONS RAVEN_PLATFORM_COCOA)
	find_library(RAVEN_APPKIT_FRAMEWORK AppKit)
	find_library(RAVEN_QUARTZCORE_FRAMEWORK QuartzCore)
	find_library(RAVEN_METAL_FRAMEWORK Metal)
	# (the notifications of Rnotification_show)
	find_library(RAVEN_USERNOTIFICATIONS_FRAMEWORK UserNotifications)
	if(NOT RAVEN_APPKIT_FRAMEWORK OR NOT RAVEN_QUARTZCORE_FRAMEWORK OR NOT RAVEN_METAL_FRAMEWORK OR NOT RAVEN_USERNOTIFICATIONS_FRAMEWORK)
		message(FATAL_ERROR "Raven: Cocoa builds require the AppKit, QuartzCore, Metal and UserNotifications frameworks")
	endif()
	list(APPEND RAVEN_LIBRARIES ${RAVEN_APPKIT_FRAMEWORK} ${RAVEN_QUARTZCORE_FRAMEWORK} ${RAVEN_METAL_FRAMEWORK}
		${RAVEN_USERNOTIFICATIONS_FRAMEWORK})
elseif(RAVEN_PLATFORM_SELECTED STREQUAL "uikit")
	if(NOT CMAKE_SYSTEM_NAME STREQUAL "iOS")
		message(FATAL_ERROR "Raven: the uikit platform is only available on iOS (CMAKE_SYSTEM_NAME=iOS)")
	endif()
	list(APPEND RAVEN_PLATFORM_SOURCES src/platform/uikit/uikit_platform.m src/platform/uikit/uikit_services.m
		src/platform/apple/webkit_web_view.m src/platform/apple/webkit_web_view.h)
	set_source_files_properties(src/platform/uikit/uikit_platform.m src/platform/uikit/uikit_services.m
		src/platform/apple/webkit_web_view.m PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
	list(APPEND RAVEN_DEFINITIONS RAVEN_PLATFORM_UIKIT)
	find_library(RAVEN_UIKIT_FRAMEWORK UIKit)
	find_library(RAVEN_QUARTZCORE_FRAMEWORK QuartzCore)
	find_library(RAVEN_METAL_FRAMEWORK Metal)
	# the fonts of the system: CoreText finds them and draws the color emoji (render/font_system.c)
	find_library(RAVEN_CORETEXT_FRAMEWORK CoreText)
	find_library(RAVEN_COREGRAPHICS_FRAMEWORK CoreGraphics)
	if(NOT RAVEN_UIKIT_FRAMEWORK OR NOT RAVEN_QUARTZCORE_FRAMEWORK OR NOT RAVEN_METAL_FRAMEWORK OR
		NOT RAVEN_CORETEXT_FRAMEWORK OR NOT RAVEN_COREGRAPHICS_FRAMEWORK)
		message(FATAL_ERROR "Raven: UIKit builds require the UIKit, QuartzCore, Metal, CoreText and CoreGraphics frameworks")
	endif()
	list(APPEND RAVEN_LIBRARIES ${RAVEN_UIKIT_FRAMEWORK} ${RAVEN_QUARTZCORE_FRAMEWORK} ${RAVEN_METAL_FRAMEWORK}
		${RAVEN_CORETEXT_FRAMEWORK} ${RAVEN_COREGRAPHICS_FRAMEWORK})
	# the services of the device (uikit_services.m): permissions, notifications, the pickers,
	# the camera, photos (ImageIO turns HEIC into JPEG)
	foreach(framework AVFoundation Photos PhotosUI UniformTypeIdentifiers UserNotifications ImageIO CoreLocation)
		find_library(RAVEN_${framework}_FRAMEWORK ${framework})
		if(NOT RAVEN_${framework}_FRAMEWORK)
			message(FATAL_ERROR "Raven: UIKit builds require the ${framework} framework (the services of the device)")
		endif()
		list(APPEND RAVEN_LIBRARIES ${RAVEN_${framework}_FRAMEWORK})
	endforeach()
elseif(RAVEN_PLATFORM_SELECTED STREQUAL "emscripten")
    if(NOT EMSCRIPTEN)
        message(FATAL_ERROR "The emscripten platform requires the Emscripten toolchain")
    endif()
    list(APPEND RAVEN_PLATFORM_SOURCES src/platform/emscripten/emscripten_platform.c
        src/platform/emscripten/emscripten_services.c
        src/platform/emscripten/emscripten_accessibility.c)
    list(APPEND RAVEN_DEFINITIONS RAVEN_PLATFORM_EMSCRIPTEN)
elseif(RAVEN_PLATFORM_SELECTED STREQUAL "android")
	if(NOT CMAKE_SYSTEM_NAME STREQUAL "Android")
		message(FATAL_ERROR "Raven: the android platform requires the Android NDK toolchain")
	endif()
	# NativeActivity through android_native_app_glue (compiled by the application)
	list(APPEND RAVEN_PLATFORM_SOURCES src/platform/android/android_platform.c)
	list(APPEND RAVEN_DEFINITIONS RAVEN_PLATFORM_ANDROID)
	list(APPEND RAVEN_LIBRARIES android log)
	set(RAVEN_ANDROID_GLUE_DIR "${CMAKE_ANDROID_NDK}/sources/android/native_app_glue")
elseif(NOT RAVEN_PLATFORM_SELECTED STREQUAL "null")
	message(FATAL_ERROR "Raven: unknown RAVEN_PLATFORM '${RAVEN_PLATFORM_SELECTED}' (expected auto, win32, x11, cocoa, uikit, emscripten, android or null)")
endif()

# Video and sound (src/media): the media framework of the system. Each is loaded at run time, the
# first time something is played, so that a program that plays nothing loads none of it and an
# application links nothing more: AVFoundation with dlopen, Media Foundation with LoadLibrary (it is
# missing from the "N" editions of Windows), GStreamer with dlopen where it is installed.
if(APPLE)
	list(APPEND RAVEN_PLATFORM_SOURCES src/media/media_avfoundation.m)
	set_source_files_properties(src/media/media_avfoundation.m PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
	list(APPEND RAVEN_DEFINITIONS RAVEN_MEDIA_AVFOUNDATION)
	find_library(RAVEN_FOUNDATION_FRAMEWORK Foundation)
	if(NOT RAVEN_FOUNDATION_FRAMEWORK)
		message(FATAL_ERROR "Raven: Apple builds require the Foundation framework (media/media_avfoundation.m)")
	endif()
	list(APPEND RAVEN_LIBRARIES ${RAVEN_FOUNDATION_FRAMEWORK})
elseif(WIN32)
	list(APPEND RAVEN_PLATFORM_SOURCES src/media/media_mf.c)
	list(APPEND RAVEN_DEFINITIONS RAVEN_MEDIA_MEDIA_FOUNDATION)
elseif(UNIX AND NOT ANDROID AND NOT EMSCRIPTEN)
	list(APPEND RAVEN_PLATFORM_SOURCES src/media/media_gstreamer.c)
	list(APPEND RAVEN_DEFINITIONS RAVEN_MEDIA_GSTREAMER)
endif()

if(RAVEN_BACKEND_WEBGL)
    if(NOT EMSCRIPTEN)
        message(FATAL_ERROR "The WebGL backend requires Emscripten")
    endif()
    # (the drawing is shared with the OpenGL backend of the desktop)
    list(APPEND RAVEN_RENDER_SOURCES src/render/webgl/webgl_backend.c
        src/render/opengl/gl_draw.c
        src/render/opengl/gl_draw.h
        src/render/opengl/gl_api.h
        src/render/webgl/shaders.h
        src/render/webgl/effects.h)
    list(APPEND RAVEN_DEFINITIONS RAVEN_BACKEND_WEBGL_ENABLED)
endif()

# OpenGL backend: no header and no library is needed, OpenGL is opened at run time
if(RAVEN_BACKEND_OPENGL)
	if(NOT RAVEN_HAS_DESKTOP_OPENGL)
		message(FATAL_ERROR "The OpenGL backend is only available on Windows, Linux, BSD and macOS")
	endif()
	list(APPEND RAVEN_RENDER_SOURCES
		src/render/opengl/gl_api.h
		src/render/opengl/gl_backend.c
		src/render/opengl/gl_context.h
		src/render/opengl/gl_draw.c
		src/render/opengl/gl_draw.h
		src/render/opengl/gl_loader.c
		src/render/webgl/shaders.h
		src/render/webgl/effects.h
	)
	if(WIN32)
		list(APPEND RAVEN_RENDER_SOURCES src/render/opengl/gl_context_wgl.c)
	elseif(APPLE)
		list(APPEND RAVEN_RENDER_SOURCES src/render/opengl/gl_context_cocoa.m)
		set_source_files_properties(src/render/opengl/gl_context_cocoa.m PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
		find_library(RAVEN_QUARTZCORE_FRAMEWORK QuartzCore)
		find_library(RAVEN_FOUNDATION_FRAMEWORK Foundation)
		list(APPEND RAVEN_LIBRARIES ${RAVEN_QUARTZCORE_FRAMEWORK} ${RAVEN_FOUNDATION_FRAMEWORK})
	else()
		list(APPEND RAVEN_RENDER_SOURCES src/render/opengl/gl_context_egl.c)
	endif()
	if(NOT MSVC)
		# the shaders are strings longer than what ISO C asks compilers to accept
		set_source_files_properties(src/render/opengl/gl_draw.c PROPERTIES COMPILE_OPTIONS "-Wno-overlength-strings")
	endif()
	list(APPEND RAVEN_DEFINITIONS RAVEN_BACKEND_OPENGL_ENABLED)
endif()

# Vulkan backend: only the headers are needed, the library is loaded at run time
if(RAVEN_BACKEND_VULKAN)
	include(RavenVulkanHeaders)
	list(APPEND RAVEN_RENDER_SOURCES
		src/render/vulkan/vk_backend.c
		src/render/vulkan/vk_backend.h
		src/render/vulkan/vk_device.c
		src/render/vulkan/vk_frame.c
		src/render/vulkan/vk_glass.c
		src/render/vulkan/vk_loader.c
		src/render/vulkan/vk_loader.h
		src/render/vulkan/vk_pipeline.c
		src/render/vulkan/vk_public.c
		src/render/vulkan/vk_surface.c
		src/render/vulkan/vk_texture.c
	)
	list(APPEND RAVEN_DEFINITIONS RAVEN_BACKEND_VULKAN_ENABLED)
	if(RAVEN_REBUILD_SHADERS)
		include(RavenShaders)
		raven_compile_shader(src/render/vulkan/shaders/ui.vert src/render/vulkan/generated/ui_vert_spv.h rvn_ui_vert_spv)
		raven_compile_shader(src/render/vulkan/shaders/ui.frag src/render/vulkan/generated/ui_frag_spv.h rvn_ui_frag_spv)
		raven_compile_shader(src/render/vulkan/shaders/blur.vert src/render/vulkan/generated/blur_vert_spv.h rvn_blur_vert_spv)
		raven_compile_shader(src/render/vulkan/shaders/blur.frag src/render/vulkan/generated/blur_frag_spv.h rvn_blur_frag_spv)
		raven_compile_shader(src/render/vulkan/shaders/effects/aurora.frag src/render/vulkan/generated/effect_aurora_spv.h rvn_effect_aurora_spv)
		raven_compile_shader(src/render/vulkan/shaders/effects/shimmer.frag src/render/vulkan/generated/effect_shimmer_spv.h rvn_effect_shimmer_spv)
		raven_compile_shader(src/render/vulkan/shaders/effects/neon.frag src/render/vulkan/generated/effect_neon_spv.h rvn_effect_neon_spv)
		raven_compile_shader(src/render/vulkan/shaders/effects/ripple.frag src/render/vulkan/generated/effect_ripple_spv.h rvn_effect_ripple_spv)
		raven_compile_shader(src/render/vulkan/shaders/effects/plasma.frag src/render/vulkan/generated/effect_plasma_spv.h rvn_effect_plasma_spv)
		raven_compile_shader(src/render/vulkan/shaders/effects/grain.frag src/render/vulkan/generated/effect_grain_spv.h rvn_effect_grain_spv)
		raven_compile_shader(src/render/vulkan/shaders/effects/spotlight.frag src/render/vulkan/generated/effect_spotlight_spv.h rvn_effect_spotlight_spv)
		raven_compile_shader(src/render/vulkan/shaders/effects/mesh.frag src/render/vulkan/generated/effect_mesh_spv.h rvn_effect_mesh_spv)
	endif()
endif()

# Metal backend: nothing to install, the shaders are compiled at run time from their sources
if(RAVEN_BACKEND_METAL)
	if(NOT APPLE)
		message(FATAL_ERROR "The Metal backend is only available on macOS and iOS")
	endif()
	set(RAVEN_METAL_SOURCES
		src/render/metal/metal_backend.m
		src/render/metal/metal_pipeline.m
		src/render/metal/metal_texture.m
		src/render/metal/metal_frame.m
	)
	list(APPEND RAVEN_RENDER_SOURCES ${RAVEN_METAL_SOURCES}
		src/render/metal/metal_backend.h
		src/render/metal/generated/shaders.h)
	set_source_files_properties(${RAVEN_METAL_SOURCES} PROPERTIES COMPILE_OPTIONS "-fobjc-arc;-Wno-overlength-strings")
	find_library(RAVEN_METAL_FRAMEWORK Metal)
	find_library(RAVEN_QUARTZCORE_FRAMEWORK QuartzCore)
	find_library(RAVEN_FOUNDATION_FRAMEWORK Foundation)
	if(NOT RAVEN_METAL_FRAMEWORK OR NOT RAVEN_QUARTZCORE_FRAMEWORK OR NOT RAVEN_FOUNDATION_FRAMEWORK)
		message(FATAL_ERROR "Raven: the Metal backend requires the Metal, QuartzCore and Foundation frameworks")
	endif()
	list(APPEND RAVEN_LIBRARIES ${RAVEN_METAL_FRAMEWORK} ${RAVEN_QUARTZCORE_FRAMEWORK} ${RAVEN_FOUNDATION_FRAMEWORK})
	list(APPEND RAVEN_DEFINITIONS RAVEN_BACKEND_METAL_ENABLED)
endif()

if(RAVEN_WITH_SVG)
	list(APPEND RAVEN_DEFINITIONS RAVEN_WITH_SVG)
endif()
if(RAVEN_WITH_STB_IMAGE)
	list(APPEND RAVEN_DEFINITIONS RAVEN_WITH_STB_IMAGE)
	if(NOT MSVC)
		# the integer IDCT of stb_image wraps on the coefficients of a damaged JPEG, as its SSE2
		# version does by design (they give the same pixels): not a finding of UBSan in a build
		# with the sanitizers (THIRD_PARTY.md); its other checks, and AddressSanitizer, stay
		set_source_files_properties(src/render/image_decode.c PROPERTIES COMPILE_OPTIONS "-fno-sanitize=signed-integer-overflow")
	endif()
endif()

# ---------------------------------------------------------------------------
#  Library
# ---------------------------------------------------------------------------

if(RAVEN_BUILD_SHARED)
	add_library(raven SHARED)
	target_compile_definitions(raven PRIVATE RAVEN_BUILD_DLL INTERFACE RAVEN_USE_DLL)
	set_target_properties(raven PROPERTIES C_VISIBILITY_PRESET hidden)
else()
	add_library(raven STATIC)
endif()
add_library(raven::raven ALIAS raven)
# RAVEN_REBUILD_SHADERS: the headers made from the GLSL shaders are built before the library
get_property(RAVEN_SHADER_HEADERS GLOBAL PROPERTY RAVEN_SHADER_HEADERS)
if(RAVEN_SHADER_HEADERS)
	target_sources(raven PRIVATE ${RAVEN_SHADER_HEADERS})
endif()

# web pages (raven_web.h): compiled into the same library
set(RAVEN_WEB_SOURCES "")
if(RAVEN_BUILD_WEB)
	set(RAVEN_WEB_SOURCES
		web/include/raven_web.h
		web/src/web_internal.h
		web/src/web_json.c
		web/src/web_browser.c
		web/src/web_view.c
		web/src/web_posix.c
		web/src/web_win32.c
	)
endif()

target_sources(raven PRIVATE
	${RAVEN_WEB_SOURCES}
	${RAVEN_PUBLIC_HEADERS}
	${RAVEN_CORE_SOURCES}
	${RAVEN_PLATFORM_SOURCES}
	${RAVEN_RENDER_SOURCES}
	${RAVEN_WIDGET_SOURCES}
	${RAVEN_WIDGETS_SOURCES}
	${RAVEN_XML_SOURCES}
	${RAVEN_SCRIPT_SOURCES}
)
source_group(TREE "${CMAKE_CURRENT_SOURCE_DIR}" FILES
	${RAVEN_PUBLIC_HEADERS} ${RAVEN_CORE_SOURCES} ${RAVEN_PLATFORM_SOURCES} ${RAVEN_RENDER_SOURCES}
	${RAVEN_WIDGET_SOURCES} ${RAVEN_WIDGETS_SOURCES} ${RAVEN_XML_SOURCES} ${RAVEN_SCRIPT_SOURCES})

target_include_directories(raven
	PUBLIC
		$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
		$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/web/include>
		$<INSTALL_INTERFACE:include>
	PRIVATE
		${CMAKE_CURRENT_SOURCE_DIR}/third_party
)
target_compile_definitions(raven PRIVATE ${RAVEN_DEFINITIONS} RVN_VERSION_STRING="${PROJECT_VERSION}")
if(APPLE)
	# the frameworks by name, not by the path of the SDK they were found in: a static library
	# hands them to the programs (ravenTargets.cmake), which may be built with another SDK
	# (Xcode instead of the command line tools, another version, a Homebrew bottle, vcpkg)
	set(RAVEN_APPLE_LIBRARIES "")
	foreach(library IN LISTS RAVEN_LIBRARIES)
		if(library MATCHES "/([^/]+)\\.framework/?$")
			list(APPEND RAVEN_APPLE_LIBRARIES "-framework ${CMAKE_MATCH_1}")
		else()
			list(APPEND RAVEN_APPLE_LIBRARIES "${library}")
		endif()
	endforeach()
	list(REMOVE_DUPLICATES RAVEN_APPLE_LIBRARIES)
	set(RAVEN_LIBRARIES ${RAVEN_APPLE_LIBRARIES})
endif()
target_link_libraries(raven PRIVATE ${RAVEN_LIBRARIES})
set_target_properties(raven PROPERTIES
	C_STANDARD 11
	C_STANDARD_REQUIRED ON
	C_EXTENSIONS OFF
	POSITION_INDEPENDENT_CODE ON
	VERSION ${PROJECT_VERSION}
	SOVERSION ${PROJECT_VERSION_MAJOR}
)
raven_set_compiler_options(raven)
if(EMSCRIPTEN)
    set_target_properties(raven PROPERTIES C_EXTENSIONS ON)
    target_compile_options(raven PRIVATE -Wno-overlength-strings -Wno-dollar-in-identifier-extension
        -Wno-variadic-macro-arguments-omitted
        -Wno-gnu-zero-variadic-macro-arguments)
    target_compile_definitions(raven PRIVATE _POSIX_C_SOURCE=200809L)
    target_link_options(raven PUBLIC
        "-sMIN_WEBGL_VERSION=2" "-sMAX_WEBGL_VERSION=2"
        "-sEXPORTED_FUNCTIONS=['_main','_malloc','_free']" "-lidbfs.js" "-sFETCH=1" "-sALLOW_MEMORY_GROWTH=1" "-sENVIRONMENT=web"
        "-sEXPORTED_RUNTIME_METHODS=['ccall','UTF8ToString']")
endif()

if(MINGW AND RAVEN_BUILD_SHARED)
	# the DLL is raven.dll, as with Visual C++ (libraven.dll.a is what programs link with),
	# and it does not need the DLLs of the compiler to be shipped beside it
	set_target_properties(raven PROPERTIES PREFIX "")
	target_link_options(raven PRIVATE -static-libgcc)
endif()

if(RAVEN_PLATFORM_SELECTED STREQUAL "x11")
	target_include_directories(raven PRIVATE ${X11_INCLUDE_DIR})
endif()
if(RAVEN_PLATFORM_SELECTED STREQUAL "android")
	# SYSTEM: the NDK's header is not held to Raven's warnings (app_dummy() has no prototype, -Wstrict-prototypes)
	target_include_directories(raven SYSTEM PRIVATE ${RAVEN_ANDROID_GLUE_DIR})
	# 16 KB pages, the Java part (raven_java) and the AAR (raven_aar)
	include(RavenAndroid)
endif()
if(RAVEN_BACKEND_VULKAN)
	target_include_directories(raven PRIVATE ${RAVEN_VULKAN_INCLUDE_DIR})
endif()

if(RAVEN_PLATFORM_SELECTED STREQUAL "x11" AND RAVEN_WAYLAND)
	set(RAVEN_PLATFORM_SUMMARY "x11+wayland")
else()
	set(RAVEN_PLATFORM_SUMMARY "${RAVEN_PLATFORM_SELECTED}")
endif()
message(STATUS "Raven ${PROJECT_VERSION}: platform=${RAVEN_PLATFORM_SUMMARY} vulkan=${RAVEN_BACKEND_VULKAN} metal=${RAVEN_BACKEND_METAL} opengl=${RAVEN_BACKEND_OPENGL} webgl=${RAVEN_BACKEND_WEBGL} shared=${RAVEN_BUILD_SHARED}")

# ---------------------------------------------------------------------------
#  Examples, tools and tests
# ---------------------------------------------------------------------------

if(RAVEN_BUILD_TESTS)
	enable_testing()
	add_subdirectory(tests)
	add_subdirectory(bindings)
endif()

# the fuzzers (tests/fuzz): libFuzzer programs, or, in the tests of a static library, programs
# that run their corpus (the fuzzers reach internal functions, which a shared library hides)
if(RAVEN_BUILD_FUZZERS OR (RAVEN_BUILD_TESTS AND NOT RAVEN_BUILD_SHARED))
	enable_testing()
	add_subdirectory(tests/fuzz)
endif()

# (before the examples: one of them shows web pages; after enable_testing: it has a test)
include(GNUInstallDirs)
if(RAVEN_BUILD_WEB)
	add_subdirectory(web)
endif()

if(RAVEN_BUILD_EXAMPLES)
	add_subdirectory(examples)
endif()

# (after enable_testing: the designer has a test of its own)
if(RAVEN_BUILD_TOOLS)
	add_subdirectory(tools)
endif()

# the installer of the SDK (its own CMakeLists: it is C++)
if(RAVEN_BUILD_INSTALLER)
	add_subdirectory(tools/installer)
endif()

# ---------------------------------------------------------------------------
#  Install:  find_package(raven)  +  target_link_libraries(app PRIVATE raven::raven)
# ---------------------------------------------------------------------------

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

install(TARGETS raven EXPORT ravenTargets
	ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
	LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
	RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
install(DIRECTORY include/raven DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(FILES include/Raven.h DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT ravenTargets NAMESPACE raven:: DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/raven)

configure_package_config_file(cmake/ravenConfig.cmake.in "${CMAKE_CURRENT_BINARY_DIR}/ravenConfig.cmake"
	INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/raven)
write_basic_package_version_file("${CMAKE_CURRENT_BINARY_DIR}/ravenConfigVersion.cmake"
	VERSION ${PROJECT_VERSION} COMPATIBILITY SameMinorVersion)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/ravenConfig.cmake" "${CMAKE_CURRENT_BINARY_DIR}/ravenConfigVersion.cmake"
	DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/raven)

# pkg-config:  cc app.c $(pkg-config --cflags --libs raven)   (lib/pkgconfig/raven.pc)
include(RavenPkgConfig)
raven_write_pkgconfig(raven ${RAVEN_LIBRARIES})

# ---------------------------------------------------------------------------
#  Packages:  cmake --build <dir> --target package
#  (dist.bat and dist.sh build the complete ones: static and shared together)
# ---------------------------------------------------------------------------

if(RAVEN_IS_TOP_LEVEL)
	install(FILES README.md THIRD_PARTY.md DESTINATION ${CMAKE_INSTALL_DATADIR}/raven)
	install(DIRECTORY docs DESTINATION ${CMAKE_INSTALL_DATADIR}/raven)
	# the licenses of what the library contains (THIRD_PARTY.md says what and why)
	file(GLOB RAVEN_THIRD_PARTY_LICENSES RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}/third_party" "third_party/*/LICENSE*" "third_party/*/OFL*")
	foreach(license ${RAVEN_THIRD_PARTY_LICENSES})
		get_filename_component(component "${license}" DIRECTORY)
		install(FILES "third_party/${license}" DESTINATION ${CMAKE_INSTALL_DATADIR}/raven/licenses/${component})
	endforeach()
	install(DIRECTORY bindings DESTINATION ${CMAKE_INSTALL_DATADIR}/raven
		PATTERN "CMakeLists.txt" EXCLUDE PATTERN "target" EXCLUDE PATTERN "__pycache__" EXCLUDE PATTERN "Cargo.lock" EXCLUDE)

	if(MSVC)
		set(RAVEN_PACKAGE_COMPILER "msvc")
	elseif(MINGW)
		set(RAVEN_PACKAGE_COMPILER "mingw")
	else()
		string(TOLOWER "${CMAKE_C_COMPILER_ID}" RAVEN_PACKAGE_COMPILER)
	endif()
	string(TOLOWER "${CMAKE_SYSTEM_NAME}-${CMAKE_SYSTEM_PROCESSOR}" RAVEN_PACKAGE_SYSTEM)
	if(RAVEN_BUILD_SHARED)
		set(RAVEN_PACKAGE_KIND "shared")
	else()
		set(RAVEN_PACKAGE_KIND "static")
	endif()
	set(CPACK_PACKAGE_NAME "raven")
	set(CPACK_PACKAGE_VERSION "${PROJECT_VERSION}")
	set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "${PROJECT_DESCRIPTION}")
	set(CPACK_PACKAGE_FILE_NAME "raven-${PROJECT_VERSION}-${RAVEN_PACKAGE_SYSTEM}-${RAVEN_PACKAGE_COMPILER}-${RAVEN_PACKAGE_KIND}")
	if(WIN32)
		set(CPACK_GENERATOR "ZIP")
	else()
		set(CPACK_GENERATOR "TGZ")
	endif()
	include(CPack)
endif()

if(EMSCRIPTEN)
    option(RAVEN_BUILD_WEB_TESTS "Build browser integration fixtures" OFF)
    if(RAVEN_BUILD_WEB_TESTS)
        if(CMAKE_RUNTIME_OUTPUT_DIRECTORY)
            set(RAVEN_WEB_TEST_OUTPUT "${CMAKE_RUNTIME_OUTPUT_DIRECTORY}")
        else()
            set(RAVEN_WEB_TEST_OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/bin")
        endif()
        add_executable(raven_web_test tests/web/app.c)
        target_link_libraries(raven_web_test PRIVATE raven::raven)
        set_target_properties(raven_web_test PROPERTIES SUFFIX ".html"
            RUNTIME_OUTPUT_DIRECTORY "${RAVEN_WEB_TEST_OUTPUT}")
        configure_file(tests/web/asset.svg "${RAVEN_WEB_TEST_OUTPUT}/asset.svg" COPYONLY)
        raven_set_compiler_options(raven_web_test)
        target_link_options(raven_web_test PRIVATE
            "--shell-file=${CMAKE_CURRENT_SOURCE_DIR}/examples/web/shell.html")
        set_property(TARGET raven_web_test APPEND PROPERTY LINK_DEPENDS
            "${CMAKE_CURRENT_SOURCE_DIR}/examples/web/shell.html")
    endif()
    option(RAVEN_BUILD_WEB_EXAMPLE "Build the standalone browser example" ${RAVEN_IS_TOP_LEVEL})
    if(RAVEN_BUILD_WEB_EXAMPLE)
        add_executable(raven_web_demo examples/web/main.c)
        target_link_libraries(raven_web_demo PRIVATE raven::raven)
        raven_set_compiler_options(raven_web_demo)
        set_target_properties(raven_web_demo PROPERTIES SUFFIX ".html")
        target_link_options(raven_web_demo PRIVATE
            "--shell-file=${CMAKE_CURRENT_SOURCE_DIR}/examples/web/shell.html")
        set_property(TARGET raven_web_demo APPEND PROPERTY LINK_DEPENDS
            "${CMAKE_CURRENT_SOURCE_DIR}/examples/web/shell.html")
    endif()
endif()
