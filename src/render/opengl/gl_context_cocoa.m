/**
 * Raven - render/opengl/gl_context_cocoa.m
 * OpenGL contexts on macOS (CGL). Compiled with ARC.
 *
 * Apple deprecated OpenGL and stopped at version 4.1: Metal is the backend of
 * macOS. This one is there to run, test and compare the OpenGL backend on a
 * Mac.
 *
 * The windows of Raven show a CAMetalLayer (cocoa_platform.m), which OpenGL
 * cannot draw into, and NSOpenGLContext only takes views, on the main thread.
 * So a frame is copied into an IOSurface, memory that OpenGL and the window
 * server share, and shown by a plain layer over the Metal one. Nothing waits
 * for the vertical blank: the window server takes the last frame given.
 *
 * The OpenGL and IOSurface frameworks are opened at run time, and what is
 * used of them is declared here: no header that is marked as deprecated.
 */

#include "gl_context.h"
#include "gl_api.h"
#include "../../core/context.h"

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#include <dlfcn.h>
#include <string.h>

/* (the types of CGL come with QuartzCore) */
typedef struct __IOSurface* rvn_iosurface_t;

/* CGLPixelFormatAttribute */
#define RVN_CGL_COLOR_SIZE      8
#define RVN_CGL_ALPHA_SIZE      11
#define RVN_CGL_ACCELERATED     73
#define RVN_CGL_ALLOW_OFFLINE   96
#define RVN_CGL_PROFILE         99
#define RVN_CGL_PROFILE_CORE    0x3200

/* frames shown, on their way to the screen, and being drawn */
#define RVN_CGL_BUFFERS 3

typedef struct rvn_cgl_buffer_t {
	rvn_iosurface_t surface;
	GLuint texture, framebuffer;
} rvn_cgl_buffer_t;

struct rvn_glc_surface_t {
	/* CALayer of ours, over the CAMetalLayer of the window: retained by hand (a C structure) */
	void* layer;
	rvn_cgl_buffer_t buffers[RVN_CGL_BUFFERS];
	int current;
	uint32_t width, height;
};

static struct {
	void* opengl;
	void* iosurface;
	CGLError (*ChoosePixelFormat)(const int* attributes, CGLPixelFormatObj* format, GLint* count);
	CGLError (*DestroyPixelFormat)(CGLPixelFormatObj format);
	CGLError (*CreateContext)(CGLPixelFormatObj format, CGLContextObj share, CGLContextObj* context);
	CGLError (*DestroyContext)(CGLContextObj context);
	CGLError (*SetCurrentContext)(CGLContextObj context);
	CGLError (*TexImageIOSurface2D)(CGLContextObj context, GLenum target, GLenum internal_format, GLsizei width, GLsizei height,
		GLenum format, GLenum type, rvn_iosurface_t surface, GLuint plane);
	rvn_iosurface_t (*SurfaceCreate)(CFDictionaryRef properties);
	unsigned char (*SurfaceIsInUse)(rvn_iosurface_t surface);
	CGLContextObj context;
} g_cgl;

/* ---------------------------------------------------------------------------
 *  Context
 * ------------------------------------------------------------------------- */

/* (copied as bytes: a function pointer does not convert from void* in ISO C) */
#define RVN_CGL_SYMBOL(library, target, name) \
	do { \
		void* rvn_cgl_pointer_ = dlsym(library, name); \
		memcpy(&(target), &rvn_cgl_pointer_, sizeof(void*)); \
	} while (0)

static int rvn_cgl_load(void) {
	g_cgl.opengl = dlopen("/System/Library/Frameworks/OpenGL.framework/OpenGL", RTLD_NOW | RTLD_LOCAL);
	g_cgl.iosurface = dlopen("/System/Library/Frameworks/IOSurface.framework/IOSurface", RTLD_NOW | RTLD_LOCAL);
	if (!g_cgl.opengl || !g_cgl.iosurface) return R_FALSE;
	RVN_CGL_SYMBOL(g_cgl.opengl, g_cgl.ChoosePixelFormat, "CGLChoosePixelFormat");
	RVN_CGL_SYMBOL(g_cgl.opengl, g_cgl.DestroyPixelFormat, "CGLDestroyPixelFormat");
	RVN_CGL_SYMBOL(g_cgl.opengl, g_cgl.CreateContext, "CGLCreateContext");
	RVN_CGL_SYMBOL(g_cgl.opengl, g_cgl.DestroyContext, "CGLDestroyContext");
	RVN_CGL_SYMBOL(g_cgl.opengl, g_cgl.SetCurrentContext, "CGLSetCurrentContext");
	RVN_CGL_SYMBOL(g_cgl.opengl, g_cgl.TexImageIOSurface2D, "CGLTexImageIOSurface2D");
	RVN_CGL_SYMBOL(g_cgl.iosurface, g_cgl.SurfaceCreate, "IOSurfaceCreate");
	RVN_CGL_SYMBOL(g_cgl.iosurface, g_cgl.SurfaceIsInUse, "IOSurfaceIsInUse");
	return g_cgl.ChoosePixelFormat && g_cgl.DestroyPixelFormat && g_cgl.CreateContext && g_cgl.DestroyContext &&
		g_cgl.SetCurrentContext && g_cgl.TexImageIOSurface2D && g_cgl.SurfaceCreate && g_cgl.SurfaceIsInUse;
}

void* rvn_glc_symbol(const char* name) {
	return dlsym(g_cgl.opengl, name);
}

int rvn_glc_init(const RBackendInitInfo* info) {
	/* (the first one asks for a GPU; the virtual machines of a CI only have the software renderer) */
	static const int accelerated[] = {
		RVN_CGL_PROFILE, RVN_CGL_PROFILE_CORE, RVN_CGL_COLOR_SIZE, 24, RVN_CGL_ALPHA_SIZE, 8, RVN_CGL_ALLOW_OFFLINE, RVN_CGL_ACCELERATED, 0
	};
	static const int any[] = { RVN_CGL_PROFILE, RVN_CGL_PROFILE_CORE, RVN_CGL_COLOR_SIZE, 24, RVN_CGL_ALPHA_SIZE, 8, 0 };
	CGLPixelFormatObj format = NULL;
	GLint count = 0;

	RVN_UNUSED(info);
	memset(&g_cgl, 0, sizeof(g_cgl));
	if (!rvn_cgl_load()) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot open the OpenGL framework");
		return R_FALSE;
	}
	if (g_cgl.ChoosePixelFormat(accelerated, &format, &count) != 0 || !format) g_cgl.ChoosePixelFormat(any, &format, &count);
	if (format) {
		g_cgl.CreateContext(format, NULL, &g_cgl.context);
		g_cgl.DestroyPixelFormat(format);
	}
	if (!g_cgl.context || g_cgl.SetCurrentContext(g_cgl.context) != 0) {
		rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot make a context of OpenGL 3.3");
		rvn_glc_shutdown();
		return R_FALSE;
	}
	return R_TRUE;
}

void rvn_glc_shutdown(void) {
	if (g_cgl.context) {
		g_cgl.SetCurrentContext(NULL);
		g_cgl.DestroyContext(g_cgl.context);
	}
	/* (frameworks of the system are not unloaded) */
	memset(&g_cgl, 0, sizeof(g_cgl));
}

void rvn_glc_release_window(void) {
	/* (the context has no window here: it stays current on this thread) */
}

/* ---------------------------------------------------------------------------
 *  Windows
 * ------------------------------------------------------------------------- */

static void rvn_cgl_buffers_release(rvn_glc_surface_t* surface) {
	int i;
	for (i = 0; i < RVN_CGL_BUFFERS; i++) {
		rvn_cgl_buffer_t* buffer = &surface->buffers[i];
		if (buffer->framebuffer) glDeleteFramebuffers(1, &buffer->framebuffer);
		if (buffer->texture) glDeleteTextures(1, &buffer->texture);
		/* (the layer keeps the one it shows) */
		if (buffer->surface) CFRelease((CFTypeRef)buffer->surface);
		memset(buffer, 0, sizeof(*buffer));
	}
	surface->width = surface->height = 0;
}

static int rvn_cgl_buffer_create(rvn_cgl_buffer_t* buffer, uint32_t width, uint32_t height) {
	NSDictionary* properties = @{
		@"IOSurfaceWidth": @(width), @"IOSurfaceHeight": @(height),
		@"IOSurfaceBytesPerElement": @4, @"IOSurfacePixelFormat": @(0x42475241u) /* 'BGRA' */
	};
	buffer->surface = g_cgl.SurfaceCreate((__bridge CFDictionaryRef)properties);
	if (!buffer->surface) return R_FALSE;
	glGenTextures(1, &buffer->texture);
	glActiveTexture(GL_TEXTURE0);
	glBindTexture(GL_TEXTURE_RECTANGLE, buffer->texture);
	if (g_cgl.TexImageIOSurface2D(g_cgl.context, GL_TEXTURE_RECTANGLE, GL_RGBA8, (GLsizei)width, (GLsizei)height,
		GL_BGRA, GL_UNSIGNED_INT_8_8_8_8_REV, buffer->surface, 0) != 0) return R_FALSE;
	glGenFramebuffers(1, &buffer->framebuffer);
	glBindFramebuffer(GL_FRAMEBUFFER, buffer->framebuffer);
	glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_RECTANGLE, buffer->texture, 0);
	return glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE;
}

rvn_glc_surface_t* rvn_glc_surface_create(const RNativeWindow* native, uint32_t width, uint32_t height) {
	@autoreleasepool {
		rvn_glc_surface_t* surface;
		CALayer* window = (__bridge CALayer*)(void*)native->window;
		CALayer* layer;
		RVN_UNUSED(width);
		RVN_UNUSED(height);
		if (native->system != R_WINDOW_SYSTEM_COCOA || !window) {
			rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: the window system 0x%x is not one CGL can draw into", (unsigned)native->system);
			return NULL;
		}
		surface = (rvn_glc_surface_t*)rvn_calloc(sizeof(*surface));
		/* (a transaction: the render thread has no run loop to commit one) */
		[CATransaction begin];
		[CATransaction setDisableActions:YES];
		layer = [CALayer layer];
		layer.opaque = native->transparent ? NO : YES;
		layer.frame = window.bounds;
		layer.autoresizingMask = kCALayerWidthSizable | kCALayerHeightSizable;
		[window addSublayer:layer];
		[CATransaction commit];
		surface->layer = (__bridge_retained void*)layer;
		return surface;
	}
}

void rvn_glc_surface_destroy(rvn_glc_surface_t* surface) {
	@autoreleasepool {
		CALayer* layer = (__bridge_transfer CALayer*)surface->layer;
		[CATransaction begin];
		[CATransaction setDisableActions:YES];
		layer.contents = nil;
		[layer removeFromSuperlayer];
		[CATransaction commit];
		rvn_cgl_buffers_release(surface);
		rvn_free(surface);
	}
}

int rvn_glc_surface_begin(rvn_glc_surface_t* surface, uint32_t width, uint32_t height, rvn_glc_frame_t* frame) {
	@autoreleasepool {
		int i;
		if (surface->width != width || surface->height != height) {
			rvn_cgl_buffers_release(surface);
			for (i = 0; i < RVN_CGL_BUFFERS; i++) {
				if (!rvn_cgl_buffer_create(&surface->buffers[i], width, height)) {
					rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, "OpenGL: cannot create a buffer of %ux%u for the window", width, height);
					rvn_cgl_buffers_release(surface);
					return R_FALSE;
				}
			}
			surface->width = width;
			surface->height = height;
		}
		/* the next one that the window server does not read any more (the oldest when it reads them all) */
		for (i = 1; i <= RVN_CGL_BUFFERS; i++) {
			int next = (surface->current + i) % RVN_CGL_BUFFERS;
			if (i < RVN_CGL_BUFFERS && g_cgl.SurfaceIsInUse(surface->buffers[next].surface)) continue;
			surface->current = i < RVN_CGL_BUFFERS ? next : (surface->current + 1) % RVN_CGL_BUFFERS;
			break;
		}
		frame->framebuffer = surface->buffers[surface->current].framebuffer;
		frame->width = width;
		frame->height = height;
		/* (a layer shows the first row of an IOSurface at the top) */
		frame->flipped = R_TRUE;
		return R_TRUE;
	}
}

void rvn_glc_surface_present(rvn_glc_surface_t* surface, int vsync) {
	@autoreleasepool {
		CALayer* layer = (__bridge CALayer*)surface->layer;
		RVN_UNUSED(vsync);
		/* the GPU finishes the drawing before the window server reads the surface: it only has to be sent */
		glFlush();
		[CATransaction begin];
		[CATransaction setDisableActions:YES];
		layer.contents = (__bridge id)(void*)surface->buffers[surface->current].surface;
		[CATransaction commit];
	}
}
