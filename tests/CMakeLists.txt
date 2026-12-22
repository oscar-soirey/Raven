# Tests.
#
#   test_layout, test_widgets, test_xml, test_threads, test_memory, test_animation,
#   test_text_editor, test_shell, test_dialogs, test_themes, test_markdown, test_tools,
#   test_locale, test_datetime, test_fonts, test_touch, test_more_widgets, test_date_range, test_notifications,
#   test_pdf, test_pdf_document, test_chart, test_carousel, test_animated_images, test_diff_view,
#   test_diff_engine, test_regex, test_mermaid, test_system_web_view, test_deep_trees, test_lifecycle, test_package,
#   test_testing, test_table_edit, test_combo_search, test_transfer, test_device, test_preedit,
#   test_icons, test_spell, test_headless, test_web_input, test_script, test_window_state,
#   test_video_view
#       run headless (null platform + null backend): no display and no GPU are
#       needed, so they run on any build machine.
#   test_media_system
#       plays the clips of examples/media_player/media with the media framework
#       of the system (AVFoundation, Media Foundation, GStreamer), headless;
#       skipped where there is none, or where it cannot decode H.264.
#   headless_cli_tree, headless_cli_script, headless_cli_fail, headless_cli_syntax,
#   headless_cli_quit, headless_cli_snap
#       headless_app.c, an ordinary application, driven from outside by the
#       environment (headless_cli.cmake); the pictures of headless_cli_snap need
#       a GPU backend (skipped without).
#   package_cmake, package_pkgconfig
#       cmake --install of this build into a folder of its own, then
#       tests/package/consumer.c built against it with find_package(raven) and
#       with pkg-config (raven.pc; only where pkg-config or pkgconf is found,
#       not with Visual C++), and run headless.
#   test_wayland
#       the Wayland platform against a small compositor run in the test itself
#       (libwayland-server): skipped where it is not installed.
#   test_render, test_render_metal, test_render_opengl
#       render real frames with the Vulkan backend, with the Metal backend
#       (macOS, iOS) and with the OpenGL one, and check pixels. They are
#       reported as skipped when the machine has no usable driver
#       (RAVEN_TEST_REQUIRE_GPU=1 in the environment: they fail).
#   test_opengl
#       how the OpenGL backend is chosen, its viewport callbacks, and a window
#       compared with the same one drawn by Metal or Vulkan.
#   test_golden
#       renders a form with the GPU backend of the platform and compares it with
#       the golden images of tests/goldens/ (one per OS and backend); skipped
#       without a GPU or without goldens for this OS and backend.
#       test_golden_opengl compares OpenGL with the goldens of Metal.
#
#   test_script_core
#       the core of Raven Script (lexer, parser, type checker, bytecode, virtual
#       machine, formatter, analysis) without the library; it ends with a short
#       fuzzing of mutated scripts (RS_FUZZ_ROUNDS and RS_FUZZ_SEED run it longer).
#
#   raven_benchmark
#       not a test: prints layout and paint timings for a large widget tree.
#
#   ctest --output-on-failure

function(raven_add_test name)
	add_executable(${name} ${name}.c test.h)
	target_link_libraries(${name} PRIVATE raven::raven)
	set_target_properties(${name} PROPERTIES C_STANDARD 11 C_STANDARD_REQUIRED ON FOLDER "tests")
	if(NOT WIN32)
		target_link_libraries(${name} PRIVATE m)
	endif()
	if(MSVC)
		target_compile_definitions(${name} PRIVATE _CRT_SECURE_NO_WARNINGS)
	endif()
	if(NOT RAVEN_WITH_STB_IMAGE)
		target_compile_definitions(${name} PRIVATE RAVEN_TEST_NO_IMAGE_DECODER)
	endif()
	if(RAVEN_BUILD_SHARED)
		# a shared library exports only the API: the checks of a test that look at the
		# internals (src/...) are left out under #if !defined(RAVEN_TEST_SHARED)
		target_compile_definitions(${name} PRIVATE RAVEN_TEST_SHARED)
	endif()
	add_test(NAME ${name} COMMAND ${name})
endfunction()

raven_add_test(test_layout)
raven_add_test(test_script)

# the core of Raven Script alone (src/script/rs_*.c): no library, no window
add_executable(test_script_core test_script_core.c ${RAVEN_SCRIPT_CORE_SOURCES_ABSOLUTE})
set_target_properties(test_script_core PROPERTIES C_STANDARD 11 C_STANDARD_REQUIRED ON FOLDER "tests")
if(NOT WIN32)
	target_link_libraries(test_script_core PRIVATE m)
endif()
if(MSVC)
	target_compile_definitions(test_script_core PRIVATE _CRT_SECURE_NO_WARNINGS)
endif()
add_test(NAME test_script_core COMMAND test_script_core)
raven_add_test(test_widgets)
if(NOT RAVEN_BUILD_SHARED)
	raven_add_test(test_menu_decorations)
endif()
raven_add_test(test_xml)
raven_add_test(test_threads)
raven_add_test(test_memory)
if(NOT RAVEN_BUILD_SHARED)
	raven_add_test(test_handles)
endif()
raven_add_test(test_animation)
raven_add_test(test_text_editor)
raven_add_test(test_shell)
raven_add_test(test_dock_tearing)
if(NOT RAVEN_BUILD_SHARED)
	raven_add_test(test_dock_in_window)
endif()
raven_add_test(test_editor_features)
if(NOT RAVEN_BUILD_SHARED)
	raven_add_test(test_drop_highlight)
endif()
raven_add_test(test_dialogs)
raven_add_test(test_themes)
raven_add_test(test_markdown)
raven_add_test(test_tools)
if(NOT RAVEN_BUILD_SHARED)
	raven_add_test(test_draw_shadow)
	raven_add_test(test_effect_hover)
	target_compile_definitions(test_effect_hover PRIVATE "RAVEN_TEST_LIQUID=\"${PROJECT_SOURCE_DIR}/examples/effects/liquid.spv\"")
endif()
raven_add_test(test_locale)
# the clock of the locale, the TimePicker on 12 hours, time zones read from tests/data/zoneinfo
raven_add_test(test_datetime)
# remembered windows: size, place, monitors, maximized, the widgets inside, damaged files (widget/window_state.c)
raven_add_test(test_window_state)
file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/test_window_state_output")
target_compile_definitions(test_window_state PRIVATE "RAVEN_TEST_OUTPUT=\"${CMAKE_CURRENT_BINARY_DIR}/test_window_state_output\"")
file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/test_datetime_output")
target_compile_definitions(test_datetime PRIVATE
	"RAVEN_TEST_ZONEINFO=\"${CMAKE_CURRENT_SOURCE_DIR}/data/zoneinfo\""
	"RAVEN_TEST_OUTPUT=\"${CMAKE_CURRENT_BINARY_DIR}/test_datetime_output\"")
if(NOT RAVEN_BUILD_SHARED)
	# Tests the shared screen-reader tree/actions used by all native platforms.
	raven_add_test(test_accessibility)
endif()
raven_add_test(test_host_platform)
# permissions, pickers, camera, share, haptics, downloads: a phone played by the host platform, then a desktop
raven_add_test(test_device)
if(NOT RAVEN_BUILD_SHARED)
	# text selected with a finger as on phones: handles, the edit menu (widget/text_touch.c)
	raven_add_test(test_text_touch)
endif()
if(NOT RAVEN_BUILD_SHARED)
	# the bookkeeping of the input methods of Linux (text-input-v3, XIM), apart from the window systems
	raven_add_test(test_preedit)
endif()
if(RAVEN_PLATFORM_SELECTED STREQUAL "cocoa")
	# Real AppKit key events through RavenCocoaView, with the null renderer (no Vulkan).
	add_executable(test_cocoa_input test_cocoa_input.m test.h)
	target_link_libraries(test_cocoa_input PRIVATE raven::raven ${RAVEN_APPKIT_FRAMEWORK})
	add_test(NAME test_cocoa_input COMMAND test_cocoa_input)
	# The real NSPasteboard (the general one is given back at the end) and the start of a drag session out of a window.
	add_executable(test_cocoa_transfer test_cocoa_transfer.m test.h)
	target_link_libraries(test_cocoa_transfer PRIVATE raven::raven ${RAVEN_APPKIT_FRAMEWORK})
	add_test(NAME test_cocoa_transfer COMMAND test_cocoa_transfer)
	# a real WKWebView in a Cocoa window: pages given as text, scripts, messages, where the view is placed
	add_executable(test_cocoa_web_view test_cocoa_web_view.m test.h)
	target_link_libraries(test_cocoa_web_view PRIVATE raven::raven ${RAVEN_APPKIT_FRAMEWORK})
	add_test(NAME test_cocoa_web_view COMMAND test_cocoa_web_view)
	set_tests_properties(test_cocoa_web_view PROPERTIES TIMEOUT 180)
endif()
if(RAVEN_PLATFORM_SELECTED STREQUAL "win32")
	# Real GDI redirection surface behind DWM backdrops; no Vulkan driver required.
	raven_add_test(test_win32_backdrop)
	target_link_libraries(test_win32_backdrop PRIVATE user32 gdi32)
	set_tests_properties(test_win32_backdrop PROPERTIES SKIP_RETURN_CODE 77)
	# a real Microsoft Edge WebView2 in a Win32 window (skipped without the WebView2 Runtime); each step of WebView2 is printed
	raven_add_test(test_win32_web_view)
	target_link_libraries(test_win32_web_view PRIVATE user32)
	set_tests_properties(test_win32_web_view PROPERTIES SKIP_RETURN_CODE 77 TIMEOUT 240 ENVIRONMENT "RAVEN_WEBVIEW2_LOG=1")
endif()
raven_add_test(test_touch)
# the text field of the browser platform: UTF-16 offsets, the text around the caret, field attributes
if(NOT RAVEN_BUILD_SHARED)
	raven_add_test(test_web_input)
endif()
if(NOT RAVEN_BUILD_SHARED)
	# pause / resume, low memory, the native surface lost and made again, Back (sent as a phone's window system would)
	raven_add_test(test_lifecycle)
endif()
raven_add_test(test_more_widgets)
# a DatePicker that chooses a range of two dates: clicks, keyboard, limits, presets, callbacks
raven_add_test(test_date_range)
# notifications with tags, buttons and an icon, through the fallback toast (the null platform has none of its own)
raven_add_test(test_notifications)
raven_add_test(test_chart)
raven_add_test(test_carousel)
# the clipboard formats and the drags out of the windows (the null platform's clipboard)
raven_add_test(test_transfer)
# SystemWebView where the system has no web view (headless): the widget, its API, its XML, its message
raven_add_test(test_system_web_view)
# media players and VideoView on the fake media of the tests (Rtest_set_fake_media)
raven_add_test(test_video_view)
# real files played by the framework of the system (AVFoundation, Media Foundation, GStreamer);
# skipped where there is none
raven_add_test(test_media_system)
target_compile_definitions(test_media_system PRIVATE "RAVEN_TEST_MEDIA=\"${PROJECT_SOURCE_DIR}/examples/media_player/media\"")
set_tests_properties(test_media_system PROPERTIES SKIP_RETURN_CODE 77 TIMEOUT 120)
raven_add_test(test_animated_images)
target_sources(test_animated_images PRIVATE anim_foreign_gif.h anim_foreign_expected.h)
raven_add_test(test_diff_view)
raven_add_test(test_rich_text)
if(NOT RAVEN_BUILD_SHARED)
	# the comparison itself (core/diff.c), through its internal header
	raven_add_test(test_diff_engine)
	raven_add_test(test_regex)
	# Mermaid diagrams: the reader and the layouts through their internal header, the widget, the Markdown
	raven_add_test(test_mermaid)
endif()
raven_add_test(test_pdf)
# without PDFium (RAVEN_PDFIUM, or the library next to the test) it is reported as skipped
set_tests_properties(test_pdf PROPERTIES SKIP_RETURN_CODE 77)
raven_add_test(test_map_view)
# PDF documents written by Raven (read back by PdfView when PDFium is there) and printing to a file
raven_add_test(test_pdf_document)
target_compile_definitions(test_pdf_document PRIVATE "RAVEN_TEST_FONT=\"${PROJECT_SOURCE_DIR}/third_party/roboto/Roboto-Regular-subset.ttf\"")
if(NOT RAVEN_BUILD_SHARED)
	raven_add_test(test_table_features)
	# cells edited in place, frozen columns; editable and searchable combo boxes (the screen reader tree is internal)
	raven_add_test(test_table_edit)
	# TreeTable: the nodes, the rows shown, sorting within parents, keys, a virtual tree of 100 000 nodes (the screen reader tree is internal)
	raven_add_test(test_tree_table)
	raven_add_test(test_combo_search)
endif()
# the icons shipped with Raven and SVGs in currentColor, tinted by the widgets (a backend of the test records what is drawn)
raven_add_test(test_icons)
if(NOT RAVEN_WITH_SVG)
	target_compile_definitions(test_more_widgets PRIVATE RAVEN_TEST_NO_SVG)
	target_compile_definitions(test_icons PRIVATE RAVEN_TEST_NO_SVG)
endif()
if(NOT RAVEN_BUILD_SHARED)
	# spell checking with a checker of the test (same results everywhere): underlines, menu, cost of a long text
	raven_add_test(test_spell)
endif()
# the spell checker of the system (macOS, Windows, Enchant / Hunspell): skipped where there is none or no English
raven_add_test(test_spell_native)
set_tests_properties(test_spell_native PROPERTIES SKIP_RETURN_CODE 77)
# raven_testing.h: widgets driven by name, frames until idle, golden images (headless, null backend)
raven_add_test(test_testing)
file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/test_testing_output")
target_compile_definitions(test_testing PRIVATE "RAVEN_TEST_OUTPUT=\"${CMAKE_CURRENT_BINARY_DIR}/test_testing_output\"")
# the tree as JSON and the scripts of steps, in the process (headless, null backend)
raven_add_test(test_headless)
file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/test_headless_output")
target_compile_definitions(test_headless PRIVATE "RAVEN_TEST_OUTPUT=\"${CMAKE_CURRENT_BINARY_DIR}/test_headless_output\"")
# an ordinary application driven from outside by the environment (RAVEN_HEADLESS, RAVEN_SCRIPT, RAVEN_TREE,
# RAVEN_SNAP): the tree, a script, the exit codes; the pictures need a GPU backend (skipped without)
add_executable(headless_app headless_app.c)
target_link_libraries(headless_app PRIVATE raven::raven)
set_target_properties(headless_app PROPERTIES C_STANDARD 11 C_STANDARD_REQUIRED ON FOLDER "tests")
foreach(case tree script fail syntax quit snap)
	add_test(NAME headless_cli_${case} COMMAND "${CMAKE_COMMAND}" "-DAPP=$<TARGET_FILE:headless_app>" -DCASE=${case}
		"-DOUT=${CMAKE_CURRENT_BINARY_DIR}/headless_cli_output/${case}" -P "${CMAKE_CURRENT_SOURCE_DIR}/headless_cli.cmake")
endforeach()
set_tests_properties(headless_cli_snap PROPERTIES SKIP_REGULAR_EXPRESSION "SKIPPED")
# trees far deeper than the stack allows a recursion to follow: the stack is made small (by the program itself elsewhere)
raven_add_test(test_deep_trees)
if(MSVC)
	target_link_options(test_deep_trees PRIVATE /STACK:524288)
elseif(WIN32)
	target_link_options(test_deep_trees PRIVATE -Wl,--stack,524288)
endif()
# damaged fonts: cut short and changed at random, loaded and drawn (meant to run under AddressSanitizer too)
raven_add_test(test_fonts)
target_compile_definitions(test_fonts PRIVATE "RAVEN_TEST_FONT=\"${PROJECT_SOURCE_DIR}/third_party/roboto/Roboto-Regular-subset.ttf\"")
if(NOT RAVEN_BUILD_SHARED)
	# the application's package (APK assets, iOS bundle) through a provider of the test (core/file.c)
	raven_add_test(test_package)
	target_compile_definitions(test_package PRIVATE "RAVEN_TEST_FONT=\"${PROJECT_SOURCE_DIR}/third_party/roboto/Roboto-Regular-subset.ttf\"")
endif()

# the installed package, used as a program outside this tree uses it: `cmake --install` into a
# folder of the build, then tests/package/consumer.c built with pkg-config (raven.pc) and with
# find_package(raven), and run headless
if(NOT CMAKE_CROSSCOMPILING)
	get_property(RAVEN_TESTS_MULTI_CONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
	set(RAVEN_CONSUMER_ARGS
		-DBUILD_DIR=${PROJECT_BINARY_DIR} -DCONFIG=$<CONFIG> -DSHARED=${RAVEN_BUILD_SHARED}
		-DC_COMPILER=${CMAKE_C_COMPILER})
	if(NOT RAVEN_TESTS_MULTI_CONFIG)
		list(APPEND RAVEN_CONSUMER_ARGS "-DGENERATOR=${CMAKE_GENERATOR}")
	endif()
	add_test(NAME package_cmake COMMAND ${CMAKE_COMMAND} -DMODE=cmake ${RAVEN_CONSUMER_ARGS}
		-DWORK_DIR=${CMAKE_CURRENT_BINARY_DIR}/package_cmake -P ${CMAKE_CURRENT_SOURCE_DIR}/package/package_consumer.cmake)
	set_tests_properties(package_cmake PROPERTIES TIMEOUT 300)
	find_program(RAVEN_PKG_CONFIG NAMES pkgconf pkg-config)
	if(RAVEN_PKG_CONFIG AND NOT MSVC)
		add_test(NAME package_pkgconfig COMMAND ${CMAKE_COMMAND} -DMODE=pkgconfig ${RAVEN_CONSUMER_ARGS}
			-DPKG_CONFIG=${RAVEN_PKG_CONFIG}
			-DWORK_DIR=${CMAKE_CURRENT_BINARY_DIR}/package_pkgconfig -P ${CMAKE_CURRENT_SOURCE_DIR}/package/package_consumer.cmake)
		set_tests_properties(package_pkgconfig PROPERTIES TIMEOUT 300)
	endif()
endif()

# the Wayland platform against a compositor of its own (skipped without libwayland-server)
if(RAVEN_PLATFORM_SELECTED STREQUAL "x11" AND RAVEN_WAYLAND)
	raven_add_test(test_wayland)
	target_include_directories(test_wayland PRIVATE ${PROJECT_SOURCE_DIR}/src/platform/wayland)
	find_package(Threads REQUIRED)
	target_link_libraries(test_wayland PRIVATE Threads::Threads ${CMAKE_DL_LIBS})
	set_tests_properties(test_wayland PROPERTIES SKIP_RETURN_CODE 77)
	find_package(Python3 COMPONENTS Interpreter QUIET)
	if(Python3_FOUND)
		# wayland_protocols.h is what tools/wayland/gen_wayland.py writes from third_party/wayland-protocols
		add_test(NAME wayland_protocols_up_to_date
			COMMAND ${Python3_EXECUTABLE} ${PROJECT_SOURCE_DIR}/tools/wayland/gen_wayland.py --check)
	endif()
endif()

# one executable for the GPU backends: RAVEN_BACKEND picks the one it renders with
if(RAVEN_BACKEND_VULKAN OR RAVEN_BACKEND_METAL OR RAVEN_BACKEND_OPENGL)
	raven_add_test(test_render)
	if(APPLE)
		# it sends messages to a Metal encoder itself (objc_msgSend): libobjc comes with a static Raven only
		target_link_libraries(test_render PRIVATE objc)
	endif()
	if(RAVEN_BACKEND_VULKAN)
		target_compile_definitions(test_render PRIVATE RAVEN_TEST_VULKAN=1)
		set_tests_properties(test_render PROPERTIES SKIP_RETURN_CODE 77 ENVIRONMENT "RAVEN_BACKEND=vulkan")
	else()
		# (no Vulkan in the library: only the tests of the others are run)
		target_compile_definitions(test_render PRIVATE RAVEN_TEST_VULKAN=0)
		set_tests_properties(test_render PROPERTIES DISABLED TRUE)
	endif()
	if(RAVEN_BACKEND_METAL)
		add_test(NAME test_render_metal COMMAND test_render)
		set_tests_properties(test_render_metal PROPERTIES SKIP_RETURN_CODE 77 ENVIRONMENT "RAVEN_BACKEND=metal")
		find_package(Python3 COMPONENTS Interpreter QUIET)
		if(Python3_FOUND)
			# generated/shaders.h is what src/render/metal/generate_shaders.py writes from the .metal files
			add_test(NAME metal_shaders_up_to_date
				COMMAND ${Python3_EXECUTABLE} ${PROJECT_SOURCE_DIR}/src/render/metal/generate_shaders.py --check)
		endif()
	endif()
	if(RAVEN_BACKEND_OPENGL)
		add_test(NAME test_render_opengl COMMAND test_render)
		set_tests_properties(test_render_opengl PROPERTIES SKIP_RETURN_CODE 77 ENVIRONMENT "RAVEN_BACKEND=opengl")
		raven_add_test(test_opengl)
		target_link_libraries(test_opengl PRIVATE ${CMAKE_DL_LIBS})
		set_tests_properties(test_opengl PROPERTIES SKIP_RETURN_CODE 77)
		if(RAVEN_BACKEND_VULKAN)
			target_compile_definitions(test_opengl PRIVATE RAVEN_TEST_VULKAN)
		endif()
		if(RAVEN_BACKEND_METAL)
			target_compile_definitions(test_opengl PRIVATE RAVEN_TEST_METAL)
		endif()
	endif()
endif()

# golden images rendered by the GPU backend, compared with tests/goldens/ (skipped without a GPU, or without goldens of this OS and backend)
if(RAVEN_BACKEND_VULKAN OR RAVEN_BACKEND_METAL OR RAVEN_BACKEND_OPENGL)
	raven_add_test(test_golden)
	target_compile_definitions(test_golden PRIVATE
		"RAVEN_TEST_GOLDENS=\"${CMAKE_CURRENT_SOURCE_DIR}/goldens\""
		"RAVEN_TEST_OUTPUT=\"${CMAKE_CURRENT_BINARY_DIR}/golden_failures\"")
	set_tests_properties(test_golden PROPERTIES SKIP_RETURN_CODE 77)
	if(RAVEN_BACKEND_OPENGL)
		add_test(NAME test_golden_opengl COMMAND test_golden)
		set_tests_properties(test_golden_opengl PROPERTIES SKIP_RETURN_CODE 77 ENVIRONMENT "RAVEN_BACKEND=opengl")
	endif()
endif()

# Not a test: prints timings for a large widget tree (see the top of benchmark.c).
add_executable(raven_benchmark benchmark.c)
target_link_libraries(raven_benchmark PRIVATE raven::raven)
set_target_properties(raven_benchmark PROPERTIES C_STANDARD 11 C_STANDARD_REQUIRED ON FOLDER "tests")
if(MSVC)
	target_compile_definitions(raven_benchmark PRIVATE _CRT_SECURE_NO_WARNINGS)
endif()
