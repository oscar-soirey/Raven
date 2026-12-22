/**
 * Raven - render/opengl/gl_context_egl.c
 * OpenGL contexts through EGL (Linux, BSD): windows of X11 and Wayland, and
 * no window at all for the headless runs.
 *
 * libEGL.so.1 and libwayland-egl.so.1 are opened at run time. The types and
 * the constants of EGL used here are declared below, so no header is needed.
 */

#include "gl_context.h"
#include "../../core/context.h"

#include <dlfcn.h>
#include <string.h>

typedef void* EGLDisplay;
typedef void* EGLConfig;
typedef void* EGLContext;
typedef void* EGLSurface;
typedef int EGLint;
typedef unsigned int EGLBoolean;
typedef unsigned int EGLenum;

#define EGL_NONE                               0x3038
#define EGL_ALPHA_SIZE                         0x3021
#define EGL_BLUE_SIZE                          0x3022
#define EGL_GREEN_SIZE                         0x3023
#define EGL_RED_SIZE                           0x3024
#define EGL_SAMPLES                            0x3031
#define EGL_NATIVE_VISUAL_ID                   0x302E
#define EGL_SURFACE_TYPE                       0x3033
#define EGL_RENDERABLE_TYPE                    0x3040
#define EGL_EXTENSIONS                         0x3055
#define EGL_HEIGHT                             0x3056
#define EGL_WIDTH                              0x3057
#define EGL_CONTEXT_MAJOR_VERSION              0x3098
#define EGL_CONTEXT_MINOR_VERSION              0x30FB
#define EGL_CONTEXT_OPENGL_PROFILE_MASK        0x30FD
#define EGL_CONTEXT_OPENGL_CORE_PROFILE_BIT    0x0001
#define EGL_PBUFFER_BIT                        0x0001
#define EGL_WINDOW_BIT                         0x0004
#define EGL_OPENGL_BIT                         0x0008
#define EGL_OPENGL_API                         0x30A2
#define EGL_PLATFORM_DEVICE_EXT                0x313F
#define EGL_PLATFORM_X11_KHR                   0x31D5
#define EGL_PLATFORM_WAYLAND_KHR               0x31D8
#define EGL_PLATFORM_SURFACELESS_MESA          0x31DD

#define RVN_EGL_MAX_CONFIGS 256
#define RVN_EGL_MAX_DEVICES 16

struct rvn_glc_surface_t {
	EGLSurface surface;
	/* Wayland: the wl_egl_window around the wl_surface */
	void* wayland;
	uint32_t width, height;
	/* the swap interval given last, -1: none yet */
	int interval;
};

static struct {
	void* library;
	void* gl_library;
	void* wayland_library;

	void* (*GetProcAddress)(const char* name);
	EGLDisplay (*GetDisplay)(void* native);
	EGLDisplay (*GetPlatformDisplay)(EGLenum platform, void* native, const EGLint* attributes);
	EGLBoolean (*QueryDevices)(EGLint max, void** devices, EGLint* count);
	EGLBoolean (*Initialize)(EGLDisplay display, EGLint* major, EGLint* minor);
	EGLBoolean (*Terminate)(EGLDisplay display);
	EGLBoolean (*BindAPI)(EGLenum api);
	const char* (*QueryString)(EGLDisplay display, EGLint name);
	EGLBoolean (*ChooseConfig)(EGLDisplay display, const EGLint* attributes, EGLConfig* configs, EGLint size, EGLint* count);
	EGLBoolean (*GetConfigAttrib)(EGLDisplay display, EGLConfig config, EGLint name, EGLint* value);
	EGLContext (*CreateContext)(EGLDisplay display, EGLConfig config, EGLContext share, const EGLint* attributes);
	EGLBoolean (*DestroyContext)(EGLDisplay display, EGLContext context);
	/* the native window is an XID (X11) or a pointer (Wayland): both are passed as an unsigned long */
	EGLSurface (*CreateWindowSurface)(EGLDisplay display, EGLConfig config, uintptr_t window, const EGLint* attributes);
	EGLSurface (*CreatePbufferSurface)(EGLDisplay display, EGLConfig config, const EGLint* attributes);
	EGLBoolean (*DestroySurface)(EGLDisplay display, EGLSurface surface);
	EGLBoolean (*QuerySurface)(EGLDisplay display, EGLSurface surface, EGLint name, EGLint* value);
	EGLBoolean (*MakeCurrent)(EGLDisplay display, EGLSurface draw, EGLSurface read, EGLContext context);
	EGLBoolean (*SwapInterval)(EGLDisplay display, EGLint interval);
	EGLBoolean (*SwapBuffers)(EGLDisplay display, EGLSurface surface);
	EGLint (*GetError)(void);

	void* (*wl_egl_window_create)(void* surface, int width, int height);
	void (*wl_egl_window_destroy)(void* window);
	void (*wl_egl_window_resize)(void* window, int width, int height, int dx, int dy);

	EGLDisplay display;
	EGLContext context;
	/* what is current while no window is: nothing when the driver allows it, or a buffer of one pixel */
	EGLSurface idle;
} g_egl;

/* ---------------------------------------------------------------------------
 *  Library
 * ------------------------------------------------------------------------- */

/* (copied as bytes: a function pointer does not convert from void* in ISO C) */
#define RVN_EGL_SYMBOL(library, target, name) \
	do { \
		void* rvn_egl_pointer_ = dlsym(library, name); \
		memcpy(&(target), &rvn_egl_pointer_, sizeof(void*)); \
	} while (0)

/* A whole word of a list of extensions. */
static int rvn_egl_has(const char* list, const char* name) {
	size_t length = strlen(name);
	const char* at = list;
	while (at && (at = strstr(at, name)) != NULL) {
		if ((at == list || at[-1] == ' ') && (at[length] == ' ' || at[length] == '\0')) return R_TRUE;
		at += length;
	}
	return R_FALSE;
}

static int rvn_egl_load(void) {
	void* pointer;
	g_egl.library = dlopen("libEGL.so.1", RTLD_NOW | RTLD_LOCAL);
	if (!g_egl.library) g_egl.library = dlopen("libEGL.so", RTLD_NOW | RTLD_LOCAL);
	if (!g_egl.library) return R_FALSE;
	RVN_EGL_SYMBOL(g_egl.library, g_egl.GetProcAddress, "eglGetProcAddress");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.GetDisplay, "eglGetDisplay");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.Initialize, "eglInitialize");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.Terminate, "eglTerminate");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.BindAPI, "eglBindAPI");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.QueryString, "eglQueryString");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.ChooseConfig, "eglChooseConfig");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.GetConfigAttrib, "eglGetConfigAttrib");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.CreateContext, "eglCreateContext");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.DestroyContext, "eglDestroyContext");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.CreateWindowSurface, "eglCreateWindowSurface");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.CreatePbufferSurface, "eglCreatePbufferSurface");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.DestroySurface, "eglDestroySurface");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.QuerySurface, "eglQuerySurface");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.MakeCurrent, "eglMakeCurrent");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.SwapInterval, "eglSwapInterval");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.SwapBuffers, "eglSwapBuffers");
	RVN_EGL_SYMBOL(g_egl.library, g_egl.GetError, "eglGetError");
	if (!g_egl.GetProcAddress || !g_egl.GetDisplay || !g_egl.Initialize || !g_egl.Terminate || !g_egl.BindAPI || !g_egl.QueryString ||
		!g_egl.ChooseConfig || !g_egl.GetConfigAttrib || !g_egl.CreateContext || !g_egl.DestroyContext || !g_egl.CreateWindowSurface ||
		!g_egl.CreatePbufferSurface || !g_egl.DestroySurface || !g_egl.QuerySurface || !g_egl.MakeCurrent || !g_egl.SwapInterval ||
		!g_egl.SwapBuffers || !g_egl.GetError) return R_FALSE;
	/* extensions of the library itself, not of a display (the EXT function takes the same arguments when there are no attributes) */
	pointer = g_egl.GetProcAddress("eglGetPlatformDisplayEXT");
	memcpy(&g_egl.GetPlatformDisplay, &pointer, sizeof(pointer));
	pointer = g_egl.GetProcAddress("eglQueryDevicesEXT");
	memcpy(&g_egl.QueryDevices, &pointer, sizeof(pointer));
	return R_TRUE;
}

void* rvn_glc_symbol(const char* name) {
	void* pointer = g_egl.GetProcAddress(name);
	if (pointer) return pointer;
	/* EGL before 1.5 may only give the functions of extensions */
	if (!g_egl.gl_library) g_egl.gl_library = dlopen("libGL.so.1", RTLD_NOW | RTLD_LOCAL);
	return g_egl.gl_library ? dlsym(g_egl.gl_library, name) : NULL;
}

/* ---------------------------------------------------------------------------
 *  Display and context
 * ------------------------------------------------------------------------- */

static int rvn_egl_try_display(EGLDisplay display) {
	EGLint major = 0, minor = 0;
	if (!display || !g_egl.Initialize(display, &major, &minor)) return R_FALSE;
	g_egl.display = display;
	return R_TRUE;
}

static int rvn_egl_open_display(const RBackendInitInfo* info) {
	const char* extensions = g_egl.QueryString(NULL, EGL_EXTENSIONS);
	int platforms = g_egl.GetPlatformDisplay != NULL;

	if (info->window_system == R_WINDOW_SYSTEM_X11 || info->window_system == R_WINDOW_SYSTEM_WAYLAND) {
		int wayland = info->window_system == R_WINDOW_SYSTEM_WAYLAND;
		if (platforms && rvn_egl_has(extensions, wayland ? "EGL_EXT_platform_wayland" : "EGL_EXT_platform_x11") &&
			rvn_egl_try_display(g_egl.GetPlatformDisplay(wayland ? EGL_PLATFORM_WAYLAND_KHR : EGL_PLATFORM_X11_KHR, info->native_display, NULL))) {
			return R_TRUE;
		}
		return rvn_egl_try_display(g_egl.GetDisplay(info->native_display));
	}
	/* no window system: Mesa draws without any, the other drivers on a device of their list */
	if (platforms && rvn_egl_has(extensions, "EGL_MESA_platform_surfaceless") &&
		rvn_egl_try_display(g_egl.GetPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA, NULL, NULL))) return R_TRUE;
	if (platforms && g_egl.QueryDevices && rvn_egl_has(extensions, "EGL_EXT_platform_device")) {
		void* devices[RVN_EGL_MAX_DEVICES];
		EGLint count = 0, i;
		if (!g_egl.QueryDevices(RVN_EGL_MAX_DEVICES, devices, &count)) count = 0;
		for (i = 0; i < count; i++) {
			if (rvn_egl_try_display(g_egl.GetPlatformDisplay(EGL_PLATFORM_DEVICE_EXT, devices[i], NULL))) return R_TRUE;
		}
	}
	return rvn_egl_try_display(g_egl.GetDisplay(NULL));
}

/*
 * A config of 8 bits per channel. visual: the one of the window (X11), or 0;
 * alpha: whether the buffer needs an alpha channel (when the visual does not
 * tell). Returns NULL when there is none.
 */
static EGLConfig rvn_egl_config(EGLint surface_type, uintptr_t visual, int alpha) {
	EGLConfig configs[RVN_EGL_MAX_CONFIGS];
	EGLConfig fallback = NULL;
	EGLint attributes[16], count = 0, i, n = 0;
	attributes[n++] = EGL_SURFACE_TYPE;
	attributes[n++] = surface_type;
	attributes[n++] = EGL_RENDERABLE_TYPE;
	attributes[n++] = EGL_OPENGL_BIT;
	attributes[n++] = EGL_RED_SIZE;
	attributes[n++] = 8;
	attributes[n++] = EGL_GREEN_SIZE;
	attributes[n++] = 8;
	attributes[n++] = EGL_BLUE_SIZE;
	attributes[n++] = 8;
	attributes[n] = EGL_NONE;
	if (!g_egl.ChooseConfig(g_egl.display, attributes, configs, RVN_EGL_MAX_CONFIGS, &count)) return NULL;
	for (i = 0; i < count; i++) {
		EGLint red = 0, alpha_size = 0, samples = 0, id = 0;
		g_egl.GetConfigAttrib(g_egl.display, configs[i], EGL_RED_SIZE, &red);
		g_egl.GetConfigAttrib(g_egl.display, configs[i], EGL_ALPHA_SIZE, &alpha_size);
		g_egl.GetConfigAttrib(g_egl.display, configs[i], EGL_SAMPLES, &samples);
		g_egl.GetConfigAttrib(g_egl.display, configs[i], EGL_NATIVE_VISUAL_ID, &id);
		/* (the deep color ones come first) */
		if (red != 8 || samples > 1) continue;
		if (visual) {
			if ((uintptr_t)(unsigned int)id == visual) return configs[i];
			continue;
		}
		if ((alpha_size == 8) == (alpha != 0)) return configs[i];
		if (!fallback) fallback = configs[i];
	}
	return fallback;
}

int rvn_glc_init(const RBackendInitInfo* info) {
	static const EGLint attributes[] = {
		EGL_CONTEXT_MAJOR_VERSION, 3, EGL_CONTEXT_MINOR_VERSION, 3,
		EGL_CONTEXT_OPENGL_PROFILE_MASK, EGL_CONTEXT_OPENGL_CORE_PROFILE_BIT, EGL_NONE
	};
	const char* extensions;
	EGLConfig config = NULL;

	memset(&g_egl, 0, sizeof(g_egl));
	if (!rvn_egl_load()) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: libEGL.so.1 is not installed");
		return R_FALSE;
	}
	if (!rvn_egl_open_display(info)) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: EGL has no driver for this display (0x%x)", (unsigned)g_egl.GetError());
		rvn_glc_shutdown();
		return R_FALSE;
	}
	extensions = g_egl.QueryString(g_egl.display, EGL_EXTENSIONS);
	/*
	 * The context is made without a config when the driver allows it: the
	 * same one then draws the opaque windows and those with an alpha channel,
	 * which have different visuals on X11.
	 */
	if (!rvn_egl_has(extensions, "EGL_KHR_no_config_context") && !rvn_egl_has(extensions, "EGL_MESA_configless_context")) {
		int windows = info->window_system == R_WINDOW_SYSTEM_X11 || info->window_system == R_WINDOW_SYSTEM_WAYLAND;
		config = rvn_egl_config(windows ? EGL_WINDOW_BIT : EGL_PBUFFER_BIT, 0, info->window_system == R_WINDOW_SYSTEM_WAYLAND);
	}
	if (g_egl.BindAPI(EGL_OPENGL_API)) g_egl.context = g_egl.CreateContext(g_egl.display, config, NULL, attributes);
	if (!g_egl.context) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: the driver has no OpenGL 3.3 (0x%x)", (unsigned)g_egl.GetError());
		rvn_glc_shutdown();
		return R_FALSE;
	}
	if (!rvn_egl_has(extensions, "EGL_KHR_surfaceless_context")) {
		static const EGLint size[] = { EGL_WIDTH, 1, EGL_HEIGHT, 1, EGL_NONE };
		if (!config) config = rvn_egl_config(EGL_PBUFFER_BIT, 0, R_FALSE);
		g_egl.idle = config ? g_egl.CreatePbufferSurface(g_egl.display, config, size) : NULL;
	}
	if (!g_egl.MakeCurrent(g_egl.display, g_egl.idle, g_egl.idle, g_egl.context)) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot use the context (0x%x)", (unsigned)g_egl.GetError());
		rvn_glc_shutdown();
		return R_FALSE;
	}
	return R_TRUE;
}

void rvn_glc_shutdown(void) {
	if (g_egl.display) {
		g_egl.MakeCurrent(g_egl.display, NULL, NULL, NULL);
		if (g_egl.idle) g_egl.DestroySurface(g_egl.display, g_egl.idle);
		if (g_egl.context) g_egl.DestroyContext(g_egl.display, g_egl.context);
		/* (the connection of the window system is closed after this: nothing may use it any more) */
		g_egl.Terminate(g_egl.display);
	}
	/* The libraries stay open: some drivers do not survive being unloaded (threads and exit handlers of their own). */
	memset(&g_egl, 0, sizeof(g_egl));
}

void rvn_glc_release_window(void) {
	g_egl.MakeCurrent(g_egl.display, g_egl.idle, g_egl.idle, g_egl.context);
}

/* ---------------------------------------------------------------------------
 *  Windows
 * ------------------------------------------------------------------------- */

static int rvn_egl_load_wayland(void) {
	if (g_egl.wl_egl_window_create) return R_TRUE;
	if (!g_egl.wayland_library) g_egl.wayland_library = dlopen("libwayland-egl.so.1", RTLD_NOW | RTLD_LOCAL);
	if (!g_egl.wayland_library) return R_FALSE;
	RVN_EGL_SYMBOL(g_egl.wayland_library, g_egl.wl_egl_window_destroy, "wl_egl_window_destroy");
	RVN_EGL_SYMBOL(g_egl.wayland_library, g_egl.wl_egl_window_resize, "wl_egl_window_resize");
	if (!g_egl.wl_egl_window_destroy || !g_egl.wl_egl_window_resize) return R_FALSE;
	RVN_EGL_SYMBOL(g_egl.wayland_library, g_egl.wl_egl_window_create, "wl_egl_window_create");
	return g_egl.wl_egl_window_create != NULL;
}

rvn_glc_surface_t* rvn_glc_surface_create(const RNativeWindow* native, uint32_t width, uint32_t height) {
	rvn_glc_surface_t* surface;
	EGLConfig config;
	uintptr_t window = native->window;
	void* wayland = NULL;

	if (native->system == R_WINDOW_SYSTEM_WAYLAND) {
		if (!rvn_egl_load_wayland()) {
			rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: libwayland-egl.so.1 is needed to draw into a Wayland window");
			return NULL;
		}
		wayland = g_egl.wl_egl_window_create((void*)native->window, (int)width, (int)height);
		if (!wayland) {
			rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot make a wl_egl_window");
			return NULL;
		}
		window = (uintptr_t)wayland;
		/* (always with an alpha channel, so that every window suits the context; opaque ones are given an alpha of 1) */
		config = rvn_egl_config(EGL_WINDOW_BIT, 0, R_TRUE);
	} else if (native->system == R_WINDOW_SYSTEM_X11) {
		config = rvn_egl_config(EGL_WINDOW_BIT, native->visual, native->transparent);
	} else {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: the window system 0x%x is not one EGL can draw into", (unsigned)native->system);
		return NULL;
	}
	surface = (rvn_glc_surface_t*)rvn_calloc(sizeof(*surface));
	surface->wayland = wayland;
	surface->width = width;
	surface->height = height;
	surface->interval = -1;
	if (config) surface->surface = g_egl.CreateWindowSurface(g_egl.display, config, window, NULL);
	/* (a context made with a config only draws into the windows that look like it: said now rather than at each frame) */
	if (!surface->surface || !g_egl.MakeCurrent(g_egl.display, surface->surface, surface->surface, g_egl.context)) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot draw into the window (0x%x)", config ? (unsigned)g_egl.GetError() : 0u);
		rvn_glc_surface_destroy(surface);
		return NULL;
	}
	return surface;
}

void rvn_glc_surface_destroy(rvn_glc_surface_t* surface) {
	rvn_glc_release_window();
	if (surface->surface) g_egl.DestroySurface(g_egl.display, surface->surface);
	if (surface->wayland) g_egl.wl_egl_window_destroy(surface->wayland);
	rvn_free(surface);
}

int rvn_glc_surface_begin(rvn_glc_surface_t* surface, uint32_t width, uint32_t height, rvn_glc_frame_t* frame) {
	EGLint real_width = 0, real_height = 0;
	/* Wayland: the client gives the size. X11: the buffers follow the window by themselves. */
	if (surface->wayland && (surface->width != width || surface->height != height)) {
		g_egl.wl_egl_window_resize(surface->wayland, (int)width, (int)height, 0, 0);
		surface->width = width;
		surface->height = height;
	}
	if (!g_egl.MakeCurrent(g_egl.display, surface->surface, surface->surface, g_egl.context)) return R_FALSE;
	frame->framebuffer = 0;
	frame->flipped = R_FALSE;
	frame->width = width;
	frame->height = height;
	if (!surface->wayland && g_egl.QuerySurface(g_egl.display, surface->surface, EGL_WIDTH, &real_width) &&
		g_egl.QuerySurface(g_egl.display, surface->surface, EGL_HEIGHT, &real_height) && real_width > 0 && real_height > 0) {
		frame->width = (uint32_t)real_width;
		frame->height = (uint32_t)real_height;
	}
	return R_TRUE;
}

void rvn_glc_surface_present(rvn_glc_surface_t* surface, int vsync) {
	int interval = vsync ? 1 : 0;
	if (surface->interval != interval) {
		g_egl.SwapInterval(g_egl.display, interval);
		surface->interval = interval;
	}
	g_egl.SwapBuffers(g_egl.display, surface->surface);
}
