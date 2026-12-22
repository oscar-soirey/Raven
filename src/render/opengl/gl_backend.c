/**
 * Raven - render/opengl/gl_backend.c
 * The OpenGL 3.3 backend of the desktop: the backend table, the windows and
 * how a frame gets to them. The drawing is in gl_draw.c, the contexts are in
 * gl_context_*.
 *
 * One context draws every window. A frame goes straight into the back buffer
 * of its window, except when it has to be kept or moved: without a window
 * system, for a capture (the hidden part of a back buffer is undefined), on
 * macOS, and while the window is being resized and its buffer does not have
 * the size of the frame yet. It is then drawn into a texture, and copied.
 */

#include "gl_context.h"
#include "gl_draw.h"
#include "../../core/context.h"

#include <string.h>

/* what a window without frames keeps the turn of the vertical synchronization for */
#define RVN_GL_PACER_SECONDS 0.1

typedef struct rvn_gl_surface_t {
	Rid window;
	/* NULL: no window system (headless) */
	rvn_glc_surface_t* native;
	int transparent;
	/* the texture frames are drawn into when they cannot go straight to the window, and its framebuffer object */
	GLuint offscreen, framebuffer;
	uint32_t width, height;
	rvn_gl_glass_t glass;
	struct rvn_gl_surface_t* next;
} rvn_gl_surface_t;

static struct {
	int initialized;
	int custom_shader_reported;
	rvn_gl_surface_t* surfaces;
	/* the window whose frames wait for the vertical blank, and when it was last drawn */
	Rid pacer;
	double pacer_time;
} g_gl;

/* ---------------------------------------------------------------------------
 *  Surfaces
 * ------------------------------------------------------------------------- */

static rvn_gl_surface_t* rvn_gl_surface_find(Rid window) {
	rvn_gl_surface_t* surface = g_gl.surfaces;
	while (surface && surface->window != window) surface = surface->next;
	return surface;
}

static void rvn_gl_surface_free(rvn_gl_surface_t* surface) {
	/* (the window may be the current one: the objects are deleted without it) */
	rvn_glc_release_window();
	rvn_gl_glass_release(&surface->glass);
	if (surface->framebuffer) glDeleteFramebuffers(1, &surface->framebuffer);
	if (surface->offscreen) glDeleteTextures(1, &surface->offscreen);
	if (surface->native) rvn_glc_surface_destroy(surface->native);
	rvn_free(surface);
}

static int rvn_gl_create_surface(Rid window, const RNativeWindow* native, Ruint width, Ruint height) {
	rvn_gl_surface_t* surface;
	if (!g_gl.initialized) return R_FALSE;
	surface = (rvn_gl_surface_t*)rvn_calloc(sizeof(*surface));
	surface->window = window;
	surface->transparent = native->transparent;
	if (native->system != R_WINDOW_SYSTEM_NONE) {
		surface->native = rvn_glc_surface_create(native, rvn_maxu(width, 1), rvn_maxu(height, 1));
		if (!surface->native) {
			rvn_free(surface);
			return R_FALSE;
		}
	}
	surface->next = g_gl.surfaces;
	g_gl.surfaces = surface;
	return R_TRUE;
}

static void rvn_gl_destroy_surface(Rid window) {
	rvn_gl_surface_t** link = &g_gl.surfaces;
	rvn_gl_surface_t* surface;
	while (*link && (*link)->window != window) link = &(*link)->next;
	surface = *link;
	if (!surface) return;
	*link = surface->next;
	rvn_gl_surface_free(surface);
	if (g_gl.pacer == window) g_gl.pacer = R_INVALID_ID;
}

/* Makes the offscreen texture of the surface follow the size of the frame. */
static int rvn_gl_offscreen_prepare(rvn_gl_surface_t* surface, uint32_t width, uint32_t height) {
	if (surface->offscreen && surface->width == width && surface->height == height) return R_TRUE;
	rvn_gl_color_texture(&surface->offscreen, width, height);
	if (!surface->framebuffer) glGenFramebuffers(1, &surface->framebuffer);
	glBindFramebuffer(GL_FRAMEBUFFER, surface->framebuffer);
	glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, surface->offscreen, 0);
	surface->width = width;
	surface->height = height;
	if (glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE) return R_TRUE;
	rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot create an offscreen target of %ux%u", width, height);
	surface->width = surface->height = 0;
	return R_FALSE;
}

/* ---------------------------------------------------------------------------
 *  Frame
 * ------------------------------------------------------------------------- */

/* Copies the offscreen texture to the window, top left corners together. */
static void rvn_gl_copy_to_window(const rvn_gl_surface_t* surface, const rvn_glc_frame_t* window, const float clear[4]) {
	GLint width = (GLint)rvn_minu(surface->width, window->width), height = (GLint)rvn_minu(surface->height, window->height);
	GLint top = (GLint)surface->height, window_top = (GLint)window->height;
	const GLenum buffer = window->framebuffer ? GL_COLOR_ATTACHMENT0 : GL_BACK;

	glBindFramebuffer(GL_FRAMEBUFFER, window->framebuffer);
	glDrawBuffer(buffer);
	/* (it would crop the copy) */
	glDisable(GL_SCISSOR_TEST);
	if (window->width > surface->width || window->height > surface->height) {
		glClearColor(clear[0], clear[1], clear[2], clear[3]);
		glClear(GL_COLOR_BUFFER_BIT);
	}
	glBindFramebuffer(GL_READ_FRAMEBUFFER, surface->framebuffer);
	glReadBuffer(GL_COLOR_ATTACHMENT0);
	if (window->flipped) {
		glBlitFramebuffer(0, top - height, width, top, 0, height, width, 0, GL_COLOR_BUFFER_BIT, GL_NEAREST);
	} else {
		glBlitFramebuffer(0, top - height, width, top, 0, window_top - height, width, window_top, GL_COLOR_BUFFER_BIT, GL_NEAREST);
	}
	glBindFramebuffer(GL_FRAMEBUFFER, window->framebuffer);
}

/*
 * Each presentation that waits for the vertical blank blocks the thread until
 * then, and one thread draws every window: with two windows moving, both would
 * run at half the rate of the screen. So one window at a time sets the pace,
 * and the others show their frames at once.
 */
static int rvn_gl_waits_for_blank(Rid window) {
	double now = rvn_clock_seconds();
	if (g_gl.pacer != window && g_gl.pacer != R_INVALID_ID && now - g_gl.pacer_time < RVN_GL_PACER_SECONDS) return R_FALSE;
	g_gl.pacer = window;
	g_gl.pacer_time = now;
	return R_TRUE;
}

static void rvn_gl_render_frame(const RDrawData* data, RCapture* capture) {
	rvn_gl_surface_t* surface = rvn_gl_surface_find(data->window);
	rvn_glc_frame_t window;
	rvn_gl_target_t target;

	if (capture) memset(capture, 0, sizeof(*capture));
	if (!surface || data->framebuffer_width == 0 || data->framebuffer_height == 0) return;

	memset(&window, 0, sizeof(window));
	if (surface->native && !rvn_glc_surface_begin(surface->native, data->framebuffer_width, data->framebuffer_height, &window)) return;

	memset(&target, 0, sizeof(target));
	target.backend = R_BACKEND_OPENGL;
	target.keep_alpha = surface->transparent;
	target.glass = &surface->glass;
	if (!surface->native || capture || window.flipped || window.width != data->framebuffer_width || window.height != data->framebuffer_height) {
		if (!rvn_gl_offscreen_prepare(surface, data->framebuffer_width, data->framebuffer_height)) return;
		target.framebuffer = surface->framebuffer;
	} else {
		target.framebuffer = window.framebuffer;
	}
	rvn_gl_draw_frame(data, &target, capture);
	if (!surface->native) {
		/* nobody swaps the buffers: the driver is told to start */
		glFlush();
		return;
	}

	if (target.framebuffer != window.framebuffer) rvn_gl_copy_to_window(surface, &window, data->clear_color);
	if (!surface->transparent) {
		/* a compositor may blend with the alpha of the buffer: the window is opaque whatever the frame left there */
		glColorMask(GL_FALSE, GL_FALSE, GL_FALSE, GL_TRUE);
		glClearColor(0.0f, 0.0f, 0.0f, 1.0f);
		glClear(GL_COLOR_BUFFER_BIT);
		glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
	}
	rvn_glc_surface_present(surface->native, data->vsync && rvn_gl_waits_for_blank(data->window));
}

/* ---------------------------------------------------------------------------
 *  Effects
 * ------------------------------------------------------------------------- */

static int rvn_gl_create_shader(Rid id, const uint32_t* spirv, size_t size) {
	/* (drivers read GLSL here, not SPIR-V: the built-in effects are known by their words) */
	const char* effect = rvn_gl_effect_source(rvn_effect_index_of(spirv, size));
	/* the handle may have had another shader */
	rvn_gl_shader_destroy(id);
	if (effect) return rvn_gl_shader_create(id, effect);
	if (!g_gl.custom_shader_reported) {
		g_gl.custom_shader_reported = R_TRUE;
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_WARNING,
			"OpenGL: effects given as SPIR-V cannot run on the OpenGL backend: they are drawn as rounded rectangles");
	}
	/* (usable either way: only its look is reduced) */
	return R_TRUE;
}

/* ---------------------------------------------------------------------------
 *  Table
 * ------------------------------------------------------------------------- */

static void rvn_gl_wait_idle(void) {
	if (g_gl.initialized) glFinish();
}

static void rvn_gl_shutdown(void) {
	if (!g_gl.initialized) return;
	while (g_gl.surfaces) {
		rvn_gl_surface_t* surface = g_gl.surfaces;
		g_gl.surfaces = surface->next;
		rvn_gl_surface_free(surface);
	}
	rvn_gl_draw_shutdown();
	rvn_glc_shutdown();
	memset(&g_gl, 0, sizeof(g_gl));
}

static int rvn_gl_init(const RBackendInitInfo* info) {
	const char* missing;
	GLint major = 0, minor = 0;

	memset(&g_gl, 0, sizeof(g_gl));
	g_gl.pacer = R_INVALID_ID;
	if (!rvn_glc_init(info)) return R_FALSE;
	missing = rvn_gl_load(rvn_glc_symbol);
	if (missing) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: the driver has no %s (OpenGL 3.3 is needed)", missing);
		rvn_glc_shutdown();
		return R_FALSE;
	}
	glGetIntegerv(GL_MAJOR_VERSION, &major);
	glGetIntegerv(GL_MINOR_VERSION, &minor);
	if (major < 3 || (major == 3 && minor < 3)) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: the driver only has OpenGL %d.%d (3.3 is needed)", (int)major, (int)minor);
		rvn_glc_shutdown();
		return R_FALSE;
	}
	if (!rvn_gl_draw_init()) {
		rvn_glc_shutdown();
		return R_FALSE;
	}
	g_gl.initialized = R_TRUE;
	return R_TRUE;
}

const RBackendVTable* rvn_backend_opengl(void) {
	static const RBackendVTable vtable = {
		"OpenGL",
		rvn_gl_init,
		rvn_gl_shutdown,
		rvn_gl_create_surface,
		rvn_gl_destroy_surface,
		rvn_gl_texture_create,
		rvn_gl_texture_update,
		rvn_gl_texture_filter,
		rvn_gl_texture_destroy,
		rvn_gl_render_frame,
		rvn_gl_wait_idle,
		rvn_gl_create_shader,
		rvn_gl_shader_destroy
	};
	return &vtable;
}
