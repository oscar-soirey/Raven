/**
 * Raven - render/opengl/gl_context.h
 * The part of the OpenGL backend that depends on the window system: one
 * context, shared by every window, and how a window shows what was drawn.
 *
 *   gl_context_wgl.c     Windows
 *   gl_context_egl.c     Linux and BSD: X11, Wayland, and no window system
 *   gl_context_cocoa.m   macOS
 *
 * The library of OpenGL is opened at run time: nothing is linked, and no
 * header of it is needed. Every function is called on the render thread.
 */

#ifndef RVN_GL_CONTEXT_H
#define RVN_GL_CONTEXT_H

#include "../renderer.h"

typedef struct rvn_glc_surface_t rvn_glc_surface_t;

/** What a window gives to draw into, for one frame. */
typedef struct rvn_glc_frame_t {
	/** 0 (the back buffer), or a framebuffer object. */
	uint32_t framebuffer;
	/** Its real size: it may not have followed the window yet. */
	uint32_t width, height;
	/** R_TRUE: its first row is the top one, so a frame has to be turned over when it is copied there. */
	int flipped;
} rvn_glc_frame_t;

/** Opens the library, makes a context of OpenGL 3.3 (core) and makes it current. R_FALSE: reported. */
int  rvn_glc_init(const RBackendInitInfo* info);
void rvn_glc_shutdown(void);
/** The address of an OpenGL function, or NULL. */
void* rvn_glc_symbol(const char* name);
/** Makes the context current without a window. */
void rvn_glc_release_window(void);

/** NULL: reported. */
rvn_glc_surface_t* rvn_glc_surface_create(const RNativeWindow* native, uint32_t width, uint32_t height);
void rvn_glc_surface_destroy(rvn_glc_surface_t* surface);
/** Makes the window current, at this size. R_FALSE: nothing can be drawn there now. */
int  rvn_glc_surface_begin(rvn_glc_surface_t* surface, uint32_t width, uint32_t height, rvn_glc_frame_t* frame);
/** Shows the frame, after the next vertical blank when `vsync`. */
void rvn_glc_surface_present(rvn_glc_surface_t* surface, int vsync);

#endif /* RVN_GL_CONTEXT_H */
