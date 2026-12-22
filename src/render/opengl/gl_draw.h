/**
 * Raven - render/opengl/gl_draw.h
 * Drawing with OpenGL, shared by the two backends that use it: OpenGL 3.3 on
 * the desktop (gl_backend.c) and WebGL 2 in the browser
 * (../webgl/webgl_backend.c). They keep what differs: the context, the
 * windows, and how a frame gets to the screen.
 *
 * Every function needs the context of the backend to be current.
 */

#ifndef RVN_GL_DRAW_H
#define RVN_GL_DRAW_H

#include "../renderer.h"
#include "gl_api.h"

/** Reductions of the frame that build the blurred backdrop: 1/2, 1/4, 1/8 (vk_glass.c). */
#define RVN_GL_BLUR_LEVELS 3

/** The backdrop of the glass of one window. Zero: nothing made yet. */
typedef struct rvn_gl_glass_t {
	/** Copy of the frame, then its reductions (down[0] is the sharp backdrop) and their enlarged versions (up[0]: the blurred one). */
	GLuint scene;
	GLuint down[RVN_GL_BLUR_LEVELS];
	GLuint up[RVN_GL_BLUR_LEVELS - 1];
	uint32_t width, height;
	/** The textures hold a whole capture: the next ones may only refresh a part. */
	int filled;
} rvn_gl_glass_t;

/** Where a frame is drawn, and how. */
typedef struct rvn_gl_target_t {
	/** Framebuffer object with one color texture, or 0: the back buffer of the current window. */
	GLuint framebuffer;
	/** What the viewport callbacks are told. */
	RBackend backend;
	/** R_FALSE: a capture is opaque whatever alpha the frame has (a window that is not seen through). */
	int keep_alpha;
	rvn_gl_glass_t* glass;
} rvn_gl_target_t;

/** Makes the programs and the buffers. R_FALSE: reported, and everything is released. */
int  rvn_gl_draw_init(void);
/** Deletes every OpenGL object, textures and effects included; keeps the tables. */
void rvn_gl_draw_release(void);
/** rvn_gl_draw_release, and frees the tables. */
void rvn_gl_draw_shutdown(void);

void rvn_gl_glass_release(rvn_gl_glass_t* glass);

int  rvn_gl_texture_create(Rid id, const RTextureDesc* desc, const void* pixels);
void rvn_gl_texture_update(Rid id, Ruint x, Ruint y, Ruint width, Ruint height, const void* pixels);
void rvn_gl_texture_filter(Rid id, RFilterType filter);
void rvn_gl_texture_destroy(Rid id);

/** Makes shader `id` from the GLSL of its raven_effect function. */
int  rvn_gl_shader_create(Rid id, const char* effect);
/** The GLSL of the built-in effect `index` (rvn_effect_index_of), or NULL. */
const char* rvn_gl_effect_source(int index);
void rvn_gl_shader_destroy(Rid id);

/** Draws the frame into the target and, with `capture`, reads it back. */
void rvn_gl_draw_frame(const RDrawData* data, const rvn_gl_target_t* target, RCapture* capture);

/** Makes (or makes again) a color texture of this size. */
void rvn_gl_color_texture(GLuint* name, uint32_t width, uint32_t height);

#endif /* RVN_GL_DRAW_H */
