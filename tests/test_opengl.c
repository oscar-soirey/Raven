/**
 * Raven tests - what is particular to the OpenGL backend (R_BACKEND_OPENGL).
 *
 * How it is chosen (asked for, or in the place of a Vulkan that cannot
 * start), what a viewport callback finds and may leave, and a window with
 * glass and effects that must look the same as with Metal or Vulkan, when the
 * machine has one of them. The frames in general are tested by
 * test_render_opengl and test_golden_opengl.
 *
 * Everything runs without a window system (RAVEN_TEST_WINDOWED=1: in real
 * windows). Without OpenGL 3.3 the test is skipped (exit code 77), or fails
 * with RAVEN_TEST_REQUIRE_GPU=1.
 */

#include "test.h"

#include <stdlib.h>

#if defined(_WIN32)
#include <windows.h>
#define GL_CALL __stdcall
#else
#include <dlfcn.h>
#define GL_CALL
#endif

#define SKIP_CODE 77

/* set when an error or a warning of the library contains "trying OpenGL" */
static int g_fallback_reported;

static void on_error(RError code, RSeverity severity, const char* detail) {
	if (detail && strstr(detail, "trying OpenGL")) {
		g_fallback_reported++;
		CHECK(severity == R_SEVERITY_WARNING && code == R_ERROR_BACKEND);
		return;
	}
	test_error_callback(code, severity, detail);
}

static int start(RBackend backend) {
	RInitDesc desc;
	memset(&desc, 0, sizeof(desc));
	desc.backend = backend;
	desc.headless = getenv("RAVEN_TEST_WINDOWED") == NULL;
	desc.app_name = "test_opengl";
	Rerror_set_callback(on_error);
	if (!Rinit_ex(&desc)) return 0;
	Rset_animations_enabled(R_FALSE);
	return 1;
}

static Rid window_from(const char* xml) {
	Rid window = Rwindow_create_from_xml(xml, strlen(xml));
	CHECK(Rwindow_is_valid(window));
	return window;
}

/* R_TRUE when the backend in use is `name` (the tag is "linux-opengl", "macos-metal"...). */
static int backend_is(const char* name) {
	const char* dash = strrchr(Rtest_get_platform_tag(), '-');
	return dash && strcmp(dash + 1, name) == 0;
}

/* ---------------------------------------------------------------------------
 *  Choice of the backend
 * ------------------------------------------------------------------------- */

/* Names a library that is not Vulkan as the one to open: Vulkan then cannot start, whatever the machine has. */
static void break_vulkan(void) {
#if defined(_WIN32)
	_putenv_s("RAVEN_VULKAN_LIBRARY", "kernel32.dll");
#elif defined(__APPLE__)
	setenv("RAVEN_VULKAN_LIBRARY", "/usr/lib/libSystem.B.dylib", 1);
#else
	setenv("RAVEN_VULKAN_LIBRARY", "libc.so.6", 1);
#endif
}

static void repair_vulkan(void) {
#if defined(_WIN32)
	_putenv_s("RAVEN_VULKAN_LIBRARY", "");
#else
	unsetenv("RAVEN_VULKAN_LIBRARY");
#endif
}

static void test_choice(void) {
	int started;

	CHECK(start(R_BACKEND_OPENGL));
	CHECK(backend_is("opengl"));
	Rshutdown();

#if defined(RAVEN_TEST_VULKAN)
	break_vulkan();
	/* asked for by name: another backend never takes its place */
	EXPECT_ERRORS_BEGIN();
	g_fallback_reported = 0;
	started = start(R_BACKEND_VULKAN);
	EXPECT_ERRORS_END(1);
	CHECK(!started && g_fallback_reported == 0);
	if (started) Rshutdown();
#if !defined(RAVEN_TEST_METAL)
	/* the choice left to Raven: OpenGL, and a warning says so */
	EXPECT_ERRORS_BEGIN();
	started = start(R_BACKEND_DEFAULT);
	EXPECT_ERRORS_END(1);
	CHECK(started && g_fallback_reported == 1);
	if (started) {
		Rid window;
		uint8_t* pixels;
		int width = 0, height = 0;
		CHECK(backend_is("opengl"));
		window = window_from("<Window Width=\"64\" Height=\"64\" ClearColor=\"#336699\"/>");
		pixels = Rwindow_capture(window, &width, &height);
		CHECK(pixels && pixels[0] == 0x33 && pixels[1] == 0x66 && pixels[2] == 0x99);
		Rpixels_free(pixels);
		Rshutdown();
	}
#endif
	repair_vulkan();
#else
	(void)started;
	(void)break_vulkan;
	(void)repair_vulkan;
#endif
}

/* ---------------------------------------------------------------------------
 *  Viewport callback
 * ------------------------------------------------------------------------- */

#define GL_FRONT                    0x0404
#define GL_FRONT_AND_BACK           0x0408
#define GL_CULL_FACE                0x0B44
#define GL_BLEND                    0x0BE2
#define GL_SCISSOR_TEST             0x0C11
#define GL_LINE                     0x1B01
#define GL_COLOR_BUFFER_BIT         0x4000
#define GL_FRAMEBUFFER_BINDING      0x8CA6
#define GL_FRAMEBUFFER_SRGB         0x8DB9

/* functions of OpenGL 1.1: every library of OpenGL has them, without asking the driver */
static struct {
	void (GL_CALL* Clear)(unsigned mask);
	void (GL_CALL* ClearColor)(float red, float green, float blue, float alpha);
	void (GL_CALL* ColorMask)(unsigned char red, unsigned char green, unsigned char blue, unsigned char alpha);
	void (GL_CALL* CullFace)(unsigned face);
	void (GL_CALL* Disable)(unsigned capability);
	void (GL_CALL* Enable)(unsigned capability);
	void (GL_CALL* GetIntegerv)(unsigned name, int* values);
	void (GL_CALL* PolygonMode)(unsigned face, unsigned mode);
} gl;

static int load_symbol(void* target, const char* name) {
#if defined(_WIN32)
	static HMODULE library;
	FARPROC symbol;
	if (!library) library = LoadLibraryA("opengl32.dll");
	symbol = library ? GetProcAddress(library, name) : NULL;
#else
	static void* library;
	void* symbol;
#if defined(__APPLE__)
	if (!library) library = dlopen("/System/Library/Frameworks/OpenGL.framework/OpenGL", RTLD_NOW);
#else
	if (!library) library = dlopen("libOpenGL.so.0", RTLD_NOW);
	if (!library) library = dlopen("libGL.so.1", RTLD_NOW);
#endif
	symbol = library ? dlsym(library, name) : NULL;
#endif
	memcpy(target, &symbol, sizeof(symbol));
	return symbol != NULL;
}

static RViewportDrawInfo g_info;
static int g_bound = -1;

/* Render thread. Fills the viewport with green, and leaves a state that would hide or change the UI drawn after it. */
static void on_draw(const RViewportDrawInfo* info, void* user_data) {
	(void)user_data;
	g_info = *info;
	gl.GetIntegerv(GL_FRAMEBUFFER_BINDING, &g_bound);
	/* (glClear follows the scissor, which is already on the viewport) */
	gl.ClearColor(0.0f, 1.0f, 0.0f, 1.0f);
	gl.Clear(GL_COLOR_BUFFER_BIT);
	gl.Disable(GL_BLEND);
	gl.Enable(GL_CULL_FACE);
	gl.CullFace(GL_FRONT_AND_BACK);
	gl.PolygonMode(GL_FRONT_AND_BACK, GL_LINE);
	gl.Enable(GL_FRAMEBUFFER_SRGB);
	gl.ColorMask(0, 0, 0, 0);
}

static void check_pixel(const uint8_t* pixels, int width, float scale, int x, int y, int red, int green, int blue) {
	const uint8_t* p = pixels + ((size_t)((float)y * scale) * (size_t)width + (size_t)((float)x * scale)) * 4;
	g_test_checks++;
	if (abs((int)p[0] - red) > 3 || abs((int)p[1] - green) > 3 || abs((int)p[2] - blue) > 3) {
		g_test_failures++;
		printf("  FAIL pixel (%d, %d) = (%d, %d, %d), expected (%d, %d, %d)\n", x, y, p[0], p[1], p[2], red, green, blue);
	}
}

static void test_viewport_callback(void) {
	Rid window;
	uint8_t* pixels;
	int width = 0, height = 0;
	float scale;

	if (!load_symbol(&gl.Clear, "glClear") || !load_symbol(&gl.ClearColor, "glClearColor") || !load_symbol(&gl.ColorMask, "glColorMask") ||
		!load_symbol(&gl.CullFace, "glCullFace") || !load_symbol(&gl.Disable, "glDisable") || !load_symbol(&gl.Enable, "glEnable") ||
		!load_symbol(&gl.GetIntegerv, "glGetIntegerv") || !load_symbol(&gl.PolygonMode, "glPolygonMode")) {
		printf("  skipped: no library to call OpenGL with\n");
		return;
	}
	CHECK(start(R_BACKEND_OPENGL));
	/* not in the middle: a viewport placed from the bottom instead of the top would show */
	window = window_from(
		"<Window Width=\"200\" Height=\"120\" ClearColor=\"#000000\">"
		"  <Canvas>"
		"    <Viewport Name=\"view\" Slot.Position=\"10,10\" Slot.Size=\"60,40\"/>"
		"    <Border Slot.Position=\"40,30\" Slot.Size=\"100,60\" Background=\"#808080\" CornerRadius=\"0\" BorderWidth=\"0\"/>"
		"  </Canvas>"
		"</Window>");
	Rviewport_set_draw_callback(Rwidget_find(window, "view"), on_draw, NULL);
	scale = Rwindow_get_scale(window);
	pixels = Rwindow_capture(window, &width, &height);
	CHECK(pixels != NULL);
	if (pixels) {
		check_pixel(pixels, width, scale, 5, 5, 0, 0, 0);
		check_pixel(pixels, width, scale, 15, 15, 0, 255, 0);
		check_pixel(pixels, width, scale, 65, 25, 0, 255, 0);
		check_pixel(pixels, width, scale, 15, 60, 0, 0, 0);
		/* drawn after the callback, over it: filled, in its own color */
		check_pixel(pixels, width, scale, 60, 40, 0x80, 0x80, 0x80);
		check_pixel(pixels, width, scale, 130, 80, 0x80, 0x80, 0x80);
	}
	Rpixels_free(pixels);
	CHECK(g_info.backend == R_BACKEND_OPENGL);
	CHECK(g_info.command_buffer == NULL && g_info.metal_encoder == NULL);
	/* a capture is drawn offscreen, and the callback is told where */
	CHECK(g_info.gl_framebuffer != 0 && (int)g_info.gl_framebuffer == g_bound);
	Rshutdown();
}

/* ---------------------------------------------------------------------------
 *  The same picture as the other backends
 * ------------------------------------------------------------------------- */

/* text, a gradient made of an effect that stands still, a lens of glass, a frosted panel, an effect that reads what is behind */
static const char g_scene[] =
	"<Window Width=\"480\" Height=\"320\" ClearColor=\"#203040\">"
	"  <Canvas>"
	"    <Border Slot.Position=\"20,20\" Slot.Size=\"440,280\" Effect=\"mesh\" CornerRadius=\"24\"/>"
	"    <Label Slot.Position=\"40,40\" TextSize=\"44\" Color=\"#FFFFFF\">Raven draws this</Label>"
	"    <Label Slot.Position=\"40,230\" TextSize=\"30\" Color=\"#000000\">through the glass</Label>"
	"    <Border Material=\"Glass\" Slot.Position=\"60,30\" Slot.Size=\"150,110\" CornerRadius=\"40\"/>"
	"    <BackgroundBlur Slot.Position=\"200,200\" Slot.Size=\"180,80\" Radius=\"18\" CornerRadius=\"20\"/>"
	"    <Border Effect=\"ripple\" Slot.Position=\"260,60\" Slot.Size=\"160,110\" CornerRadius=\"16\"/>"
	"  </Canvas>"
	"</Window>";

static uint8_t* render_scene(RBackend backend, int* width, int* height) {
	uint8_t* pixels;
	Rid window;
	if (!start(backend)) return NULL;
	window = window_from(g_scene);
	Rdraw_frame();
	pixels = Rwindow_capture(window, width, height);
	if (pixels) {
		/* (the pixels outlive the library, whose memory must be all freed at the end) */
		size_t size = (size_t)*width * (size_t)*height * 4;
		uint8_t* copy = (uint8_t*)malloc(size);
		if (copy) memcpy(copy, pixels, size);
		Rpixels_free(pixels);
		pixels = copy;
	}
	Rshutdown();
	return pixels;
}

static void test_same_picture(void) {
	static const struct { RBackend backend; const char* name; } others[] = {
#if defined(RAVEN_TEST_METAL)
		{ R_BACKEND_METAL, "Metal" },
#endif
#if defined(RAVEN_TEST_VULKAN)
		{ R_BACKEND_VULKAN, "Vulkan" },
#endif
		{ R_BACKEND_NULL, NULL }
	};
	int width = 0, height = 0, compared = 0;
	uint8_t* pixels = render_scene(R_BACKEND_OPENGL, &width, &height);
	size_t i, k;

	CHECK(pixels != NULL);
	for (i = 0; pixels && others[i].name; i++) {
		int other_width = 0, other_height = 0, worst = 0;
		size_t count = (size_t)width * (size_t)height, far_off = 0;
		uint8_t* other;
		/* (a machine without this one is not an error) */
		EXPECT_ERRORS_BEGIN();
		other = render_scene(others[i].backend, &other_width, &other_height);
		g_test_expect_errors = 0;
		if (!other) continue;
		CHECK(other_width == width && other_height == height);
		for (k = 0; other_width == width && other_height == height && k < count * 4; k++) {
			int difference = abs((int)pixels[k] - (int)other[k]);
			if (difference > worst) worst = difference;
			if (difference > 8) far_off++;
		}
		printf("  %s: %.4f%% of the values differ by more than 8, at most by %d\n", others[i].name,
			100.0 * (double)far_off / (double)(count * 4), worst);
		/* drivers round and filter a little differently: a few pixels, on edges */
		CHECK((double)far_off < 0.002 * (double)(count * 4));
		free(other);
		compared++;
	}
	if (!compared) printf("  nothing to compare with: no other backend starts here\n");
	free(pixels);
}

int main(void) {
	int available;
	EXPECT_ERRORS_BEGIN();
	available = start(R_BACKEND_OPENGL);
	g_test_expect_errors = 0;
	if (!available) {
		printf("test_opengl: %s, no usable OpenGL 3.3\n", getenv("RAVEN_TEST_REQUIRE_GPU") ? "FAILED" : "SKIPPED");
		return getenv("RAVEN_TEST_REQUIRE_GPU") ? 1 : SKIP_CODE;
	}
	Rshutdown();
	g_test_checks = 0;
	g_test_failures = 0;

	RUN(test_choice);
	RUN(test_viewport_callback);
	RUN(test_same_picture);
	return test_report("test_opengl");
}
