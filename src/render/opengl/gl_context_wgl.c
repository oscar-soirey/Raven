/**
 * Raven - render/opengl/gl_context_wgl.c
 * OpenGL contexts on Windows (WGL).
 *
 * opengl32.dll is opened at run time. A context is made for a pixel format,
 * and only draws into the windows that have the same one: a hidden window of
 * Raven chooses it, and it is given to every window. That hidden window is
 * also what the context is current on when nothing is drawn, or when there
 * is no window at all (headless).
 */

#include "gl_context.h"
#include "../../core/context.h"

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <string.h>

/* WGL_ARB_create_context, WGL_ARB_create_context_profile */
#define WGL_CONTEXT_MAJOR_VERSION_ARB      0x2091
#define WGL_CONTEXT_MINOR_VERSION_ARB      0x2092
#define WGL_CONTEXT_PROFILE_MASK_ARB       0x9126
#define WGL_CONTEXT_CORE_PROFILE_BIT_ARB   0x0001

#define RVN_WGL_CLASS L"RavenOpenGL"

struct rvn_glc_surface_t {
	HWND window;
	HDC dc;
};

static struct {
	HMODULE library;
	HGLRC (WINAPI* CreateContext)(HDC dc);
	BOOL (WINAPI* DeleteContext)(HGLRC context);
	BOOL (WINAPI* MakeCurrent)(HDC dc, HGLRC context);
	PROC (WINAPI* GetProcAddress)(LPCSTR name);
	HGLRC (WINAPI* CreateContextAttribs)(HDC dc, HGLRC share, const int* attributes);
	BOOL (WINAPI* SwapInterval)(int interval);

	HWND window;
	HDC dc;
	int format;
	PIXELFORMATDESCRIPTOR descriptor;
	HGLRC context;
} g_wgl;

/* (copied as bytes: the types of function pointers do not convert into each other without a warning) */
#define RVN_WGL_ASSIGN(target, pointer) \
	do { \
		PROC rvn_wgl_pointer_ = (PROC)(pointer); \
		memcpy(&(target), &rvn_wgl_pointer_, sizeof(rvn_wgl_pointer_)); \
	} while (0)

void* rvn_glc_symbol(const char* name) {
	PROC pointer = g_wgl.GetProcAddress(name);
	/* the functions of OpenGL 1.1 are in the library itself; wglGetProcAddress refuses them, with NULL or a small number */
	if ((uintptr_t)pointer <= 3 || (uintptr_t)pointer == UINTPTR_MAX) pointer = (PROC)GetProcAddress(g_wgl.library, name);
	return (void*)(uintptr_t)pointer;
}

static int rvn_wgl_load(void) {
	g_wgl.library = LoadLibraryA("opengl32.dll");
	if (!g_wgl.library) return R_FALSE;
	RVN_WGL_ASSIGN(g_wgl.CreateContext, GetProcAddress(g_wgl.library, "wglCreateContext"));
	RVN_WGL_ASSIGN(g_wgl.DeleteContext, GetProcAddress(g_wgl.library, "wglDeleteContext"));
	RVN_WGL_ASSIGN(g_wgl.MakeCurrent, GetProcAddress(g_wgl.library, "wglMakeCurrent"));
	RVN_WGL_ASSIGN(g_wgl.GetProcAddress, GetProcAddress(g_wgl.library, "wglGetProcAddress"));
	return g_wgl.CreateContext && g_wgl.DeleteContext && g_wgl.MakeCurrent && g_wgl.GetProcAddress;
}

/* The hidden window, and the pixel format of every window. */
static int rvn_wgl_open_window(void) {
	WNDCLASSW window_class;
	HINSTANCE instance = GetModuleHandleW(NULL);

	memset(&window_class, 0, sizeof(window_class));
	window_class.style = CS_OWNDC;
	window_class.lpfnWndProc = DefWindowProcW;
	window_class.hInstance = instance;
	window_class.lpszClassName = RVN_WGL_CLASS;
	/* (already there when the device was lost: the same one is used) */
	RegisterClassW(&window_class);
	/* a message-only window: the render thread reads no messages, and those sent to every window of the system must not wait for it */
	g_wgl.window = CreateWindowExW(0, RVN_WGL_CLASS, L"", WS_POPUP, 0, 0, 1, 1, HWND_MESSAGE, NULL, instance, NULL);
	g_wgl.dc = g_wgl.window ? GetDC(g_wgl.window) : NULL;
	if (!g_wgl.dc) return R_FALSE;

	g_wgl.descriptor.nSize = sizeof(g_wgl.descriptor);
	g_wgl.descriptor.nVersion = 1;
	g_wgl.descriptor.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER | PFD_SUPPORT_COMPOSITION;
	g_wgl.descriptor.iPixelType = PFD_TYPE_RGBA;
	g_wgl.descriptor.cColorBits = 24;
	/* for the windows that are seen through; the others are given an alpha of 1 */
	g_wgl.descriptor.cAlphaBits = 8;
	g_wgl.format = ChoosePixelFormat(g_wgl.dc, &g_wgl.descriptor);
	return g_wgl.format != 0 && SetPixelFormat(g_wgl.dc, g_wgl.format, &g_wgl.descriptor);
}

int rvn_glc_init(const RBackendInitInfo* info) {
	static const int attributes[] = {
		WGL_CONTEXT_MAJOR_VERSION_ARB, 3, WGL_CONTEXT_MINOR_VERSION_ARB, 3,
		WGL_CONTEXT_PROFILE_MASK_ARB, WGL_CONTEXT_CORE_PROFILE_BIT_ARB, 0
	};
	HGLRC first;

	RVN_UNUSED(info);
	memset(&g_wgl, 0, sizeof(g_wgl));
	if (!rvn_wgl_load()) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot open opengl32.dll");
		rvn_glc_shutdown();
		return R_FALSE;
	}
	if (!rvn_wgl_open_window()) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: no pixel format to draw with (error %lu)", (unsigned long)GetLastError());
		rvn_glc_shutdown();
		return R_FALSE;
	}
	/* the function that makes a context of a given version is only found with a context, of any version */
	first = g_wgl.CreateContext(g_wgl.dc);
	if (first && g_wgl.MakeCurrent(g_wgl.dc, first)) {
		RVN_WGL_ASSIGN(g_wgl.CreateContextAttribs, g_wgl.GetProcAddress("wglCreateContextAttribsARB"));
		/* (WGL_EXT_swap_control; without it the frames wait as the driver is set to) */
		RVN_WGL_ASSIGN(g_wgl.SwapInterval, g_wgl.GetProcAddress("wglSwapIntervalEXT"));
		if (g_wgl.CreateContextAttribs) g_wgl.context = g_wgl.CreateContextAttribs(g_wgl.dc, NULL, attributes);
		g_wgl.MakeCurrent(NULL, NULL);
	}
	if (first) g_wgl.DeleteContext(first);
	if (!g_wgl.context || !g_wgl.MakeCurrent(g_wgl.dc, g_wgl.context)) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: the driver has no OpenGL 3.3");
		rvn_glc_shutdown();
		return R_FALSE;
	}
	return R_TRUE;
}

void rvn_glc_shutdown(void) {
	if (g_wgl.context) {
		g_wgl.MakeCurrent(NULL, NULL);
		g_wgl.DeleteContext(g_wgl.context);
	}
	if (g_wgl.window) {
		if (g_wgl.dc) ReleaseDC(g_wgl.window, g_wgl.dc);
		DestroyWindow(g_wgl.window);
	}
	/* (it does nothing when the class was not registered) */
	UnregisterClassW(RVN_WGL_CLASS, GetModuleHandleW(NULL));
	if (g_wgl.library) FreeLibrary(g_wgl.library);
	memset(&g_wgl, 0, sizeof(g_wgl));
}

void rvn_glc_release_window(void) {
	g_wgl.MakeCurrent(g_wgl.dc, g_wgl.context);
}

rvn_glc_surface_t* rvn_glc_surface_create(const RNativeWindow* native, uint32_t width, uint32_t height) {
	rvn_glc_surface_t* surface;
	HWND window = (HWND)native->window;
	HDC dc;
	RVN_UNUSED(width);
	RVN_UNUSED(height);
	if (native->system != R_WINDOW_SYSTEM_WIN32) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: the window system 0x%x is not one WGL can draw into", (unsigned)native->system);
		return NULL;
	}
	dc = GetDC(window);
	/* the pixel format of a window is given once: it has it already when the backend was started again */
	if (!dc || (GetPixelFormat(dc) != g_wgl.format && !SetPixelFormat(dc, g_wgl.format, &g_wgl.descriptor)) ||
		!g_wgl.MakeCurrent(dc, g_wgl.context)) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot draw into the window (error %lu)", (unsigned long)GetLastError());
		if (dc) ReleaseDC(window, dc);
		return NULL;
	}
	surface = (rvn_glc_surface_t*)rvn_calloc(sizeof(*surface));
	surface->window = window;
	surface->dc = dc;
	return surface;
}

void rvn_glc_surface_destroy(rvn_glc_surface_t* surface) {
	rvn_glc_release_window();
	ReleaseDC(surface->window, surface->dc);
	rvn_free(surface);
}

int rvn_glc_surface_begin(rvn_glc_surface_t* surface, uint32_t width, uint32_t height, rvn_glc_frame_t* frame) {
	RECT client;
	if (!g_wgl.MakeCurrent(surface->dc, g_wgl.context)) return R_FALSE;
	frame->framebuffer = 0;
	frame->flipped = R_FALSE;
	frame->width = width;
	frame->height = height;
	/* the back buffer follows the client area by itself */
	if (GetClientRect(surface->window, &client) && client.right > 0 && client.bottom > 0) {
		frame->width = (uint32_t)client.right;
		frame->height = (uint32_t)client.bottom;
	}
	return R_TRUE;
}

void rvn_glc_surface_present(rvn_glc_surface_t* surface, int vsync) {
	/* (given each time: it belongs to the current window) */
	if (g_wgl.SwapInterval) g_wgl.SwapInterval(vsync ? 1 : 0);
	SwapBuffers(surface->dc);
}
