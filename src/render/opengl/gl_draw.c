/**
 * Raven - render/opengl/gl_draw.c
 * Drawing with OpenGL 3.3 or WebGL 2: programs, textures, the commands of a
 * frame, the backdrop of glass and the capture.
 *
 * Frames are drawn the way OpenGL counts: the first row of the framebuffer is
 * the bottom one. The shaders (../webgl/shaders.h, adapted from those of the
 * Vulkan backend) turn it over; here only the scissors and the copies do.
 */

#include "gl_draw.h"
#include "../../core/context.h"

#include <math.h>
#include <stddef.h>
#include <string.h>

#include "../webgl/shaders.h"
#include "../webgl/effects.h"

#if defined(__EMSCRIPTEN__)
#define RVN_GL_NAME "WebGL"
/* put in front of every shader: what differs between the two languages */
#define RVN_GL_PREAMBLE "#version 300 es\nprecision highp float;\nprecision highp int;\nprecision highp sampler2D;\n"
#else
#define RVN_GL_NAME "OpenGL"
#define RVN_GL_PREAMBLE "#version 330 core\n"
#endif

/* an effect that cannot run is a rounded rectangle in its first color */
static const char g_fallback_effect[] = "vec4 raven_effect(RavenEffect fx) { return fx.color; }\n";

/* A program that draws instances, and where its uniforms are (-1: it does not use it). */
typedef struct rvn_gl_program_t {
	GLuint name;
	GLint scale, translate, pointer, alpha_only;
} rvn_gl_program_t;

typedef struct rvn_gl_texture_t {
	GLuint name;
	GLenum format;
	RFilterType filter;
} rvn_gl_texture_t;

static struct {
	rvn_gl_program_t ui, fallback;
	GLuint blur;
	GLint blur_step, blur_mode;
	/* `blur_array` has no attribute: the passes of the blur make their triangle themselves */
	GLuint array, blur_array, instances;
	/* the framebuffer object of the passes of the blur */
	GLuint framebuffer;
	GLuint white;
	/* both indexed by the index part of the handles */
	rvn_gl_texture_t* textures;
	uint32_t texture_cap;
	rvn_gl_program_t* shaders;
	uint32_t shader_cap;
} g_draw;

/* What the commands of a frame share. */
typedef struct rvn_gl_pass_t {
	const RDrawData* data;
	const rvn_gl_target_t* target;
	/* the backdrop was captured in this frame */
	int glass;
	const rvn_gl_program_t* program;
} rvn_gl_pass_t;

/* ---------------------------------------------------------------------------
 *  Programs
 * ------------------------------------------------------------------------- */

static GLuint rvn_gl_compile(GLenum type, const char* first, const char* second) {
	const char* sources[3];
	GLuint shader = glCreateShader(type);
	GLint ok = 0;
	char log[2048];
	sources[0] = RVN_GL_PREAMBLE;
	sources[1] = first;
	sources[2] = second ? second : "";
	glShaderSource(shader, 3, sources, NULL);
	glCompileShader(shader);
	glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
	if (ok) return shader;
	log[0] = '\0';
	glGetShaderInfoLog(shader, sizeof(log), NULL, log);
	rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, RVN_GL_NAME " shader: %s", log);
	glDeleteShader(shader);
	return 0;
}

/* Returns 0 on failure, which is reported. `second` continues the fragment shader (may be NULL). */
static GLuint rvn_gl_link(const char* vertex, const char* fragment, const char* second) {
	GLuint vert = rvn_gl_compile(GL_VERTEX_SHADER, vertex, NULL);
	GLuint frag = rvn_gl_compile(GL_FRAGMENT_SHADER, fragment, second);
	GLuint program = 0;
	GLint ok = 0;
	if (vert && frag) {
		program = glCreateProgram();
		glAttachShader(program, vert);
		glAttachShader(program, frag);
		glLinkProgram(program);
		glGetProgramiv(program, GL_LINK_STATUS, &ok);
		if (!ok) {
			char log[2048];
			log[0] = '\0';
			glGetProgramInfoLog(program, sizeof(log), NULL, log);
			rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, RVN_GL_NAME " link: %s", log);
			glDeleteProgram(program);
			program = 0;
		}
	}
	/* (deleting 0 does nothing) */
	glDeleteShader(vert);
	glDeleteShader(frag);
	return program;
}

static int rvn_gl_program_create(rvn_gl_program_t* program, const char* fragment, const char* second) {
	memset(program, 0, sizeof(*program));
	program->name = rvn_gl_link(rvn_gl_vert, fragment, second);
	if (!program->name) return R_FALSE;
	program->scale = glGetUniformLocation(program->name, "pc.scale");
	program->translate = glGetUniformLocation(program->name, "pc.translate");
	program->pointer = glGetUniformLocation(program->name, "pc.pointer");
	program->alpha_only = glGetUniformLocation(program->name, "u_alpha_only");
	/* the units never change: texture of the command, backdrop, blurred backdrop */
	glUseProgram(program->name);
	glUniform1i(glGetUniformLocation(program->name, "u_texture"), 0);
	glUniform1i(glGetUniformLocation(program->name, "u_backdrop"), 1);
	glUniform1i(glGetUniformLocation(program->name, "u_backdrop_blur"), 2);
	return R_TRUE;
}

const char* rvn_gl_effect_source(int index) {
	return index >= 0 && index < (int)RVN_COUNT_OF(rvn_gl_effects) ? rvn_gl_effects[index] : NULL;
}

int rvn_gl_shader_create(Rid id, const char* effect) {
	uint32_t index = R_ID_INDEX(id);
	rvn_gl_program_t program;
	if (!rvn_gl_program_create(&program, rvn_gl_effect_common, effect)) return R_FALSE;
	if (index >= g_draw.shader_cap) {
		uint32_t cap = index + 32;
		rvn_gl_program_t* shaders = (rvn_gl_program_t*)rvn_calloc(cap * sizeof(*shaders));
		if (g_draw.shader_cap) memcpy(shaders, g_draw.shaders, g_draw.shader_cap * sizeof(*shaders));
		rvn_free(g_draw.shaders);
		g_draw.shaders = shaders;
		g_draw.shader_cap = cap;
	}
	if (g_draw.shaders[index].name) glDeleteProgram(g_draw.shaders[index].name);
	g_draw.shaders[index] = program;
	return R_TRUE;
}

void rvn_gl_shader_destroy(Rid id) {
	uint32_t index = R_ID_INDEX(id);
	if (index >= g_draw.shader_cap || !g_draw.shaders[index].name) return;
	glDeleteProgram(g_draw.shaders[index].name);
	memset(&g_draw.shaders[index], 0, sizeof(g_draw.shaders[index]));
}

/* The program of an R_DRAW_SHADER command. */
static const rvn_gl_program_t* rvn_gl_shader_program(Rid id) {
	uint32_t index = R_ID_INDEX(id);
	if (index < g_draw.shader_cap && g_draw.shaders[index].name) return &g_draw.shaders[index];
	return &g_draw.fallback;
}

/* ---------------------------------------------------------------------------
 *  Textures
 * ------------------------------------------------------------------------- */

static void rvn_gl_texture_parameters(GLint min_filter, GLint mag_filter) {
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, min_filter);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, mag_filter);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
}

/* Pixels are read from memory, tightly packed (a viewport callback may have left anything). */
static void rvn_gl_unpack_state(void) {
	glActiveTexture(GL_TEXTURE0);
	glBindBuffer(GL_PIXEL_UNPACK_BUFFER, 0);
	glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
	glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
	glPixelStorei(GL_UNPACK_SKIP_ROWS, 0);
	glPixelStorei(GL_UNPACK_SKIP_PIXELS, 0);
}

/* Forgets the errors made before (by a viewport callback): the next glGetError speaks of what follows. */
static void rvn_gl_clear_errors(void) {
	int i;
	/* (a lost context answers an error for ever) */
	for (i = 0; i < 16 && glGetError() != GL_NO_ERROR; i++) {
	}
}

void rvn_gl_color_texture(GLuint* name, uint32_t width, uint32_t height) {
	rvn_gl_unpack_state();
	if (!*name) glGenTextures(1, name);
	glBindTexture(GL_TEXTURE_2D, *name);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, (GLsizei)width, (GLsizei)height, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
	rvn_gl_texture_parameters(GL_LINEAR, GL_LINEAR);
}

static rvn_gl_texture_t* rvn_gl_texture(Rid id) {
	uint32_t index = R_ID_INDEX(id);
	return index < g_draw.texture_cap && g_draw.textures[index].name ? &g_draw.textures[index] : NULL;
}

void rvn_gl_texture_filter(Rid id, RFilterType filter) {
	rvn_gl_texture_t* texture = rvn_gl_texture(id);
	GLint value = filter == R_FILTER_NEAREST ? GL_NEAREST : GL_LINEAR;
	if (!texture) return;
	texture->filter = filter;
	glActiveTexture(GL_TEXTURE0);
	glBindTexture(GL_TEXTURE_2D, texture->name);
	rvn_gl_texture_parameters(filter == R_FILTER_MIPMAP ? GL_LINEAR_MIPMAP_LINEAR : value, value);
	if (filter == R_FILTER_MIPMAP) glGenerateMipmap(GL_TEXTURE_2D);
}

int rvn_gl_texture_create(Rid id, const RTextureDesc* desc, const void* pixels) {
	uint32_t index = R_ID_INDEX(id);
	rvn_gl_texture_t* texture;
	if (index >= g_draw.texture_cap) {
		uint32_t cap = index + 64;
		rvn_gl_texture_t* textures = (rvn_gl_texture_t*)rvn_calloc(cap * sizeof(*textures));
		if (g_draw.texture_cap) memcpy(textures, g_draw.textures, g_draw.texture_cap * sizeof(*textures));
		rvn_free(g_draw.textures);
		g_draw.textures = textures;
		g_draw.texture_cap = cap;
	}
	texture = &g_draw.textures[index];
	if (texture->name) glDeleteTextures(1, &texture->name);
	texture->name = 0;
	rvn_gl_clear_errors();
	glGenTextures(1, &texture->name);
	/* (a mask is read as red: the fragment shader turns it into an alpha, WebGL has no swizzle) */
	texture->format = desc->format == R_TEXTURE_ALPHA8 ? GL_RED : GL_RGBA;
	rvn_gl_unpack_state();
	glBindTexture(GL_TEXTURE_2D, texture->name);
	glTexImage2D(GL_TEXTURE_2D, 0, texture->format == GL_RED ? GL_R8 : GL_RGBA8, (GLsizei)desc->width, (GLsizei)desc->height, 0,
		texture->format, GL_UNSIGNED_BYTE, pixels);
	rvn_gl_texture_filter(id, desc->filter);
	if (glGetError() == GL_NO_ERROR) return R_TRUE;
	rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR, RVN_GL_NAME ": cannot create a texture of %ux%u", desc->width, desc->height);
	return R_FALSE;
}

void rvn_gl_texture_update(Rid id, Ruint x, Ruint y, Ruint width, Ruint height, const void* pixels) {
	rvn_gl_texture_t* texture = rvn_gl_texture(id);
	if (!texture) return;
	rvn_gl_unpack_state();
	glBindTexture(GL_TEXTURE_2D, texture->name);
	glTexSubImage2D(GL_TEXTURE_2D, 0, (GLint)x, (GLint)y, (GLsizei)width, (GLsizei)height, texture->format, GL_UNSIGNED_BYTE, pixels);
	if (texture->filter == R_FILTER_MIPMAP) glGenerateMipmap(GL_TEXTURE_2D);
}

void rvn_gl_texture_destroy(Rid id) {
	rvn_gl_texture_t* texture = rvn_gl_texture(id);
	if (!texture) return;
	glDeleteTextures(1, &texture->name);
	memset(texture, 0, sizeof(*texture));
}

/* ---------------------------------------------------------------------------
 *  State
 * ------------------------------------------------------------------------- */

static void rvn_gl_bind_target(const rvn_gl_target_t* target) {
	const GLenum buffer = target->framebuffer ? GL_COLOR_ATTACHMENT0 : GL_BACK;
	glBindFramebuffer(GL_FRAMEBUFFER, target->framebuffer);
	/* a framebuffer remembers these across the viewport callbacks */
#if defined(__EMSCRIPTEN__)
	glDrawBuffers(1, &buffer);
#else
	glDrawBuffer(buffer);
#endif
	glReadBuffer(buffer);
}

/* Everything the draws of the UI need, whatever a viewport callback or the passes of the blur left. */
static void rvn_gl_bind_ui_state(rvn_gl_pass_t* pass) {
	const rvn_gl_glass_t* glass = pass->target->glass;
	rvn_gl_bind_target(pass->target);
	glBindBuffer(GL_PIXEL_PACK_BUFFER, 0);
	glViewport(0, 0, (GLsizei)pass->data->framebuffer_width, (GLsizei)pass->data->framebuffer_height);
	glDisable(GL_DEPTH_TEST);
	glDisable(GL_CULL_FACE);
	/* the clip of each primitive is applied by the fragment shaders, not by the scissor */
	glDisable(GL_SCISSOR_TEST);
	glDisable(GL_STENCIL_TEST);
	glDisable(GL_POLYGON_OFFSET_FILL);
	glDisable(GL_SAMPLE_ALPHA_TO_COVERAGE);
	glDisable(GL_SAMPLE_COVERAGE);
	glDisable(GL_RASTERIZER_DISCARD);
#if !defined(__EMSCRIPTEN__)
	/* the colors of the UI are sRGB values, blended and written as they are */
	glDisable(GL_FRAMEBUFFER_SRGB);
	glDisable(GL_COLOR_LOGIC_OP);
	glDisable(GL_PRIMITIVE_RESTART);
	glPolygonMode(GL_FRONT_AND_BACK, GL_FILL);
#endif
	glEnable(GL_BLEND);
	glBlendEquation(GL_FUNC_ADD);
	glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
	glBindSampler(0, 0);
	glBindSampler(1, 0);
	glBindSampler(2, 0);
	/* what the glass primitives see through */
	glActiveTexture(GL_TEXTURE1);
	glBindTexture(GL_TEXTURE_2D, pass->glass ? glass->down[0] : g_draw.white);
	glActiveTexture(GL_TEXTURE2);
	glBindTexture(GL_TEXTURE_2D, pass->glass ? glass->up[0] : g_draw.white);
	glActiveTexture(GL_TEXTURE0);
	glBindVertexArray(g_draw.array);
	glBindBuffer(GL_ARRAY_BUFFER, g_draw.instances);
	pass->program = NULL;
}

static void rvn_gl_use_program(rvn_gl_pass_t* pass, const rvn_gl_program_t* program) {
	const RDrawData* data = pass->data;
	if (pass->program == program) return;
	pass->program = program;
	glUseProgram(program->name);
	/* pixels, origin top-left -> clip space, whose y axis points up */
	glUniform2f(program->scale, 2.0f / (float)data->framebuffer_width, -2.0f / (float)data->framebuffer_height);
	glUniform2f(program->translate, -1.0f, 1.0f);
	/* where the pointer is, for the effects */
	glUniform2f(program->pointer, data->pointer[0], data->pointer[1]);
}

/* There is no draw with a first instance before OpenGL 4.2: the attributes start at the one of the command. */
static void rvn_gl_attributes(uint32_t first) {
	static const size_t offsets[8] = {
		offsetof(RDrawInstance, rect), offsetof(RDrawInstance, uv), offsetof(RDrawInstance, clip), offsetof(RDrawInstance, radii),
		offsetof(RDrawInstance, color), offsetof(RDrawInstance, border_color),
		offsetof(RDrawInstance, border_width), offsetof(RDrawInstance, flags)
	};
	GLuint i;
	for (i = 0; i < 8; i++) {
		const void* offset = (const void*)((size_t)first * sizeof(RDrawInstance) + offsets[i]);
		int is_color = i == 4 || i == 5;
		glEnableVertexAttribArray(i);
		if (i == 7) {
			glVertexAttribIPointer(i, 1, GL_UNSIGNED_INT, sizeof(RDrawInstance), offset);
		} else {
			glVertexAttribPointer(i, i == 6 ? 1 : 4, is_color ? GL_UNSIGNED_BYTE : GL_FLOAT, is_color ? GL_TRUE : GL_FALSE,
				sizeof(RDrawInstance), offset);
		}
		glVertexAttribDivisor(i, 1);
	}
}

/* ---------------------------------------------------------------------------
 *  Glass: the backdrop and its blur (the passes of vk_glass.c, same numbers)
 * ------------------------------------------------------------------------- */

void rvn_gl_glass_release(rvn_gl_glass_t* glass) {
	if (glass->scene) glDeleteTextures(1, &glass->scene);
	/* (deleting 0 does nothing) */
	if (glass->width) {
		glDeleteTextures(RVN_GL_BLUR_LEVELS, glass->down);
		glDeleteTextures(RVN_GL_BLUR_LEVELS - 1, glass->up);
	}
	memset(glass, 0, sizeof(*glass));
}

static uint32_t rvn_gl_level_size(uint32_t size, int level) {
	return rvn_maxu(size >> (level + 1), 1);
}

/* Makes the textures for a frame of this size. R_FALSE: glass shows white. */
static int rvn_gl_glass_prepare(rvn_gl_glass_t* glass, uint32_t width, uint32_t height) {
	int i;
	if (glass->width == width && glass->height == height) return R_TRUE;
	rvn_gl_clear_errors();
	rvn_gl_color_texture(&glass->scene, width, height);
	for (i = 0; i < RVN_GL_BLUR_LEVELS; i++) {
		uint32_t w = rvn_gl_level_size(width, i), h = rvn_gl_level_size(height, i);
		rvn_gl_color_texture(&glass->down[i], w, h);
		/* enlarged copies exist for every size but the smallest */
		if (i + 1 < RVN_GL_BLUR_LEVELS) rvn_gl_color_texture(&glass->up[i], w, h);
	}
	glass->width = width;
	glass->height = height;
	glass->filled = R_FALSE;
	if (glGetError() == GL_NO_ERROR) return R_TRUE;
	rvn_gl_glass_release(glass);
	return R_FALSE;
}

/* An area of the frame, in pixels, origin top-left. */
typedef struct rvn_gl_area_t {
	float x0, y0, x1, y1;
} rvn_gl_area_t;

/*
 * Filters `source` (the reduction `source_level` of the frame, -1: the frame)
 * into `target`: all of it, or only what shows `area`, the rest keeping its
 * content. mode: 0 = reduce, 1 = enlarge (blur.frag).
 */
static void rvn_gl_glass_filter(const rvn_gl_glass_t* glass, GLuint source, int source_level, GLuint target, int target_level,
	int mode, float spread, const rvn_gl_area_t* area) {

	uint32_t source_width = source_level < 0 ? glass->width : rvn_gl_level_size(glass->width, source_level);
	uint32_t source_height = source_level < 0 ? glass->height : rvn_gl_level_size(glass->height, source_level);
	int width = (int)rvn_gl_level_size(glass->width, target_level), height = (int)rvn_gl_level_size(glass->height, target_level);
	/* offsets are in texels of the source: a whole one when reducing, halves when enlarging */
	float texels = spread * (mode == 0 ? 1.0f : 0.5f);

	if (area) {
		float fx = (float)width / (float)glass->width, fy = (float)height / (float)glass->height;
		int x0 = rvn_maxi((int)floorf(area->x0 * fx), 0), y0 = rvn_maxi((int)floorf(area->y0 * fy), 0);
		int x1 = rvn_mini((int)ceilf(area->x1 * fx), width), y1 = rvn_mini((int)ceilf(area->y1 * fy), height);
		if (x1 <= x0 || y1 <= y0) return;
		glEnable(GL_SCISSOR_TEST);
		glScissor(x0, height - y1, x1 - x0, y1 - y0);
	}
	glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, target, 0);
	glViewport(0, 0, width, height);
	glBindTexture(GL_TEXTURE_2D, source);
	glUniform2f(g_draw.blur_step, texels / (float)source_width, texels / (float)source_height);
	glUniform1i(g_draw.blur_mode, mode);
	glDrawArrays(GL_TRIANGLES, 0, 3);
	if (area) glDisable(GL_SCISSOR_TEST);
}

/* Captures the frame drawn so far into the backdrop textures. The state of the UI must be bound, and is bound again after. */
static void rvn_gl_glass_capture(rvn_gl_pass_t* pass, const int rect[4]) {
	rvn_gl_glass_t* glass = pass->target->glass;
	/* the blur is sized in pixels: follow the scale of the window (within reason) */
	float spread = rvn_clampf(pass->data->scale, 1.0f, 3.0f);
	/* a pixel of the blurred image depends on the frame up to about 18 x spread pixels away, plus the bilinear samples */
	float margin = 18.0f * spread + 20.0f;
	uint32_t frame_width = pass->data->framebuffer_width, frame_height = pass->data->framebuffer_height;
	float width = (float)frame_width, height = (float)frame_height;
	rvn_gl_area_t area;
	const rvn_gl_area_t* partial;
	int i, x0, y0, x1, y1;

	area.x0 = rvn_maxf((float)rect[0] - margin, 0.0f);
	area.y0 = rvn_maxf((float)rect[1] - margin, 0.0f);
	area.x1 = rvn_minf((float)(rect[0] + rect[2]) + margin, width);
	area.y1 = rvn_minf((float)(rect[1] + rect[3]) + margin, height);
	if (rect[2] <= 0 || rect[3] <= 0) {
		/* no area given: everything */
		area.x0 = area.y0 = 0.0f;
		area.x1 = width;
		area.y1 = height;
	}
	if (area.x1 <= area.x0 || area.y1 <= area.y0) return;
	if (!rvn_gl_glass_prepare(glass, frame_width, frame_height)) return;
	/* an area is only worth its bookkeeping when it is clearly smaller than the frame,
	 * and only possible once the textures hold a whole capture */
	partial = glass->filled && (area.x1 - area.x0) * (area.y1 - area.y0) < width * height * 0.8f ? &area : NULL;

	/*
	 * The back buffer of a window cannot be sampled: what is needed of the
	 * frame is copied first (a little more than the area, for the samples
	 * around its edge).
	 */
	x0 = y0 = 0;
	x1 = (int)frame_width;
	y1 = (int)frame_height;
	if (partial) {
		x0 = rvn_maxi((int)floorf(area.x0) - 4, 0);
		y0 = rvn_maxi((int)floorf(area.y0) - 4, 0);
		x1 = rvn_mini((int)ceilf(area.x1) + 4, x1);
		y1 = rvn_mini((int)ceilf(area.y1) + 4, y1);
	}
	glActiveTexture(GL_TEXTURE0);
	glBindTexture(GL_TEXTURE_2D, glass->scene);
	glCopyTexSubImage2D(GL_TEXTURE_2D, 0, x0, (int)frame_height - y1, x0, (int)frame_height - y1, x1 - x0, y1 - y0);

	glDisable(GL_BLEND);
	glUseProgram(g_draw.blur);
	glBindVertexArray(g_draw.blur_array);
	glBindFramebuffer(GL_FRAMEBUFFER, g_draw.framebuffer);
	/* frame -> 1/2 -> 1/4 -> 1/8: down[0] doubles as the sharp backdrop */
	for (i = 0; i < RVN_GL_BLUR_LEVELS; i++) {
		rvn_gl_glass_filter(glass, i == 0 ? glass->scene : glass->down[i - 1], i - 1, glass->down[i], i, 0, i == 0 ? 1.0f : spread, partial);
	}
	/* ... and back up to half size: up[0] is the blurred backdrop */
	for (i = RVN_GL_BLUR_LEVELS - 2; i >= 0; i--) {
		rvn_gl_glass_filter(glass, i == RVN_GL_BLUR_LEVELS - 2 ? glass->down[RVN_GL_BLUR_LEVELS - 1] : glass->up[i + 1], i + 1,
			glass->up[i], i, 1, spread, partial);
	}
	glass->filled = R_TRUE;
	pass->glass = R_TRUE;
	rvn_gl_bind_ui_state(pass);
}

/* ---------------------------------------------------------------------------
 *  Frame
 * ------------------------------------------------------------------------- */

/* Calls the application with the viewport and scissor set to the widget (rvn_vk_run_callback). */
static void rvn_gl_run_callback(const rvn_gl_pass_t* pass, const RDrawCommand* command) {
	RViewportDrawInfo info;
	int width = (int)pass->data->framebuffer_width, height = (int)pass->data->framebuffer_height;
	int x0 = rvn_maxi(command->clip[0], 0);
	int y0 = rvn_maxi(command->clip[1], 0);
	int x1 = rvn_mini(command->clip[0] + command->clip[2], width);
	int y1 = rvn_mini(command->clip[1] + command->clip[3], height);

	if (!command->callback || x1 <= x0 || y1 <= y0 || command->rect[2] <= 0 || command->rect[3] <= 0) return;
	memset(&info, 0, sizeof(info));
	info.backend = pass->target->backend;
	info.viewport = command->viewport;
	info.window = pass->data->window;
	info.x = command->rect[0];
	info.y = command->rect[1];
	info.width = command->rect[2];
	info.height = command->rect[3];
	info.clip_x = x0;
	info.clip_y = y0;
	info.clip_width = x1 - x0;
	info.clip_height = y1 - y0;
	info.framebuffer_width = width;
	info.framebuffer_height = height;
	info.frame_index = pass->data->frame_index;
	info.gl_framebuffer = pass->target->framebuffer;
	glViewport(info.x, height - info.y - info.height, info.width, info.height);
	glEnable(GL_SCISSOR_TEST);
	glScissor(x0, height - y1, x1 - x0, y1 - y0);
	command->callback(&info, command->user_data);
}

static void rvn_gl_draw_instances(rvn_gl_pass_t* pass, const RDrawCommand* command) {
	const rvn_gl_texture_t* texture = rvn_gl_texture(command->texture);
	const rvn_gl_program_t* program = command->type == R_DRAW_SHADER ? rvn_gl_shader_program(command->shader) : &g_draw.ui;
	if (command->instance_count == 0 || command->first_instance > pass->data->instance_count ||
		command->instance_count > pass->data->instance_count - command->first_instance) return;
	rvn_gl_use_program(pass, program);
	glBindTexture(GL_TEXTURE_2D, texture ? texture->name : g_draw.white);
	glUniform1i(program->alpha_only, texture && texture->format == GL_RED);
	/* premultiplied colors; an erase removes what was there by as much as the coverage */
	glBlendFunc(command->type == R_DRAW_ERASE ? GL_ZERO : GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
	rvn_gl_attributes(command->first_instance);
	/* four vertices generated by the vertex shader, one instance per primitive */
	glDrawArraysInstanced(GL_TRIANGLE_STRIP, 0, 4, (GLsizei)command->instance_count);
}

static void rvn_gl_read_back(const rvn_gl_pass_t* pass, RCapture* capture) {
	size_t row = (size_t)pass->data->framebuffer_width * 4, i;
	uint32_t height = pass->data->framebuffer_height, y;
	uint8_t* pixels = Rpixels_alloc(row * height);
	uint8_t* swap;
	if (!pixels) return;
	rvn_gl_bind_target(pass->target);
	glBindBuffer(GL_PIXEL_PACK_BUFFER, 0);
	glPixelStorei(GL_PACK_ALIGNMENT, 1);
	glPixelStorei(GL_PACK_ROW_LENGTH, 0);
	glPixelStorei(GL_PACK_SKIP_ROWS, 0);
	glPixelStorei(GL_PACK_SKIP_PIXELS, 0);
	glReadPixels(0, 0, (GLsizei)pass->data->framebuffer_width, (GLsizei)height, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
	/* the first row is the bottom one */
	swap = (uint8_t*)rvn_alloc(row);
	for (y = 0; y < height / 2; y++) {
		uint8_t* a = pixels + y * row;
		uint8_t* b = pixels + (height - y - 1) * row;
		memcpy(swap, a, row);
		memcpy(a, b, row);
		memcpy(b, swap, row);
	}
	rvn_free(swap);
	if (!pass->target->keep_alpha) {
		for (i = 3; i < row * height; i += 4) pixels[i] = 255;
	}
	capture->pixels = pixels;
	capture->width = (int)pass->data->framebuffer_width;
	capture->height = (int)height;
}

void rvn_gl_draw_frame(const RDrawData* data, const rvn_gl_target_t* target, RCapture* capture) {
	rvn_gl_pass_t pass;
	uint32_t i;

	pass.data = data;
	pass.target = target;
	pass.glass = R_FALSE;
	rvn_gl_bind_ui_state(&pass);
	glClearColor(data->clear_color[0], data->clear_color[1], data->clear_color[2], data->clear_color[3]);
	glClear(GL_COLOR_BUFFER_BIT);
	/* (new storage every frame: the driver keeps the old one until the GPU has read it) */
	if (data->instance_count) {
		glBufferData(GL_ARRAY_BUFFER, (GLsizeiptr)(data->instance_count * sizeof(RDrawInstance)), data->instances, GL_STREAM_DRAW);
	}
	for (i = 0; i < data->command_count; i++) {
		const RDrawCommand* command = &data->commands[i];
		switch (command->type) {
			case R_DRAW_CALLBACK:
				rvn_gl_run_callback(&pass, command);
				/* the application bound its own state: start again from a known one */
				rvn_gl_bind_ui_state(&pass);
				break;
			case R_DRAW_BACKDROP:
				rvn_gl_glass_capture(&pass, command->rect);
				break;
			case R_DRAW_INSTANCES:
			case R_DRAW_ERASE:
			case R_DRAW_SHADER:
				rvn_gl_draw_instances(&pass, command);
				break;
		}
	}
	if (capture) rvn_gl_read_back(&pass, capture);
}

/* ---------------------------------------------------------------------------
 *  Module
 * ------------------------------------------------------------------------- */

int rvn_gl_draw_init(void) {
	static const uint8_t white[4] = { 255, 255, 255, 255 };
	memset(&g_draw, 0, sizeof(g_draw));
	if (!rvn_gl_program_create(&g_draw.ui, rvn_gl_frag, NULL) ||
		!rvn_gl_program_create(&g_draw.fallback, rvn_gl_effect_common, g_fallback_effect)) {
		rvn_gl_draw_release();
		return R_FALSE;
	}
	g_draw.blur = rvn_gl_link(rvn_gl_blur_vert, rvn_gl_blur_frag, NULL);
	if (!g_draw.blur) {
		rvn_gl_draw_release();
		return R_FALSE;
	}
	g_draw.blur_step = glGetUniformLocation(g_draw.blur, "pc.step");
	g_draw.blur_mode = glGetUniformLocation(g_draw.blur, "pc.mode");
	glUseProgram(g_draw.blur);
	glUniform1i(glGetUniformLocation(g_draw.blur, "u_source"), 0);

	glGenVertexArrays(1, &g_draw.array);
	glGenVertexArrays(1, &g_draw.blur_array);
	glGenBuffers(1, &g_draw.instances);
	glGenFramebuffers(1, &g_draw.framebuffer);
	/* sampled by the draws without a texture, and as the backdrop of a frame that has none */
	rvn_gl_color_texture(&g_draw.white, 1, 1);
	glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, white);
	return R_TRUE;
}

void rvn_gl_draw_release(void) {
	uint32_t i;
	for (i = 0; i < g_draw.texture_cap; i++) {
		if (g_draw.textures[i].name) glDeleteTextures(1, &g_draw.textures[i].name);
		g_draw.textures[i].name = 0;
	}
	for (i = 0; i < g_draw.shader_cap; i++) {
		if (g_draw.shaders[i].name) glDeleteProgram(g_draw.shaders[i].name);
		g_draw.shaders[i].name = 0;
	}
	if (g_draw.white) glDeleteTextures(1, &g_draw.white);
	if (g_draw.framebuffer) glDeleteFramebuffers(1, &g_draw.framebuffer);
	if (g_draw.instances) glDeleteBuffers(1, &g_draw.instances);
	if (g_draw.array) glDeleteVertexArrays(1, &g_draw.array);
	if (g_draw.blur_array) glDeleteVertexArrays(1, &g_draw.blur_array);
	if (g_draw.blur) glDeleteProgram(g_draw.blur);
	if (g_draw.fallback.name) glDeleteProgram(g_draw.fallback.name);
	if (g_draw.ui.name) glDeleteProgram(g_draw.ui.name);
	g_draw.white = g_draw.framebuffer = g_draw.instances = g_draw.array = g_draw.blur_array = g_draw.blur = 0;
	g_draw.ui.name = g_draw.fallback.name = 0;
}

void rvn_gl_draw_shutdown(void) {
	rvn_gl_draw_release();
	rvn_free(g_draw.textures);
	rvn_free(g_draw.shaders);
	memset(&g_draw, 0, sizeof(g_draw));
}
