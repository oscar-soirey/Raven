/**
 * Raven - render/opengl/gl_loader.c
 * Looks up the OpenGL functions of the current context at run time.
 */

#include "gl_api.h"

#include <string.h>

rvn_gl_functions_t rvn_gl;

const char* rvn_gl_load(void* (*symbol)(const char* name)) {
	void* pointer;
	memset(&rvn_gl, 0, sizeof(rvn_gl));
	/* (copied as bytes: a function pointer does not convert from void* in ISO C) */
#define RVN_GL_LOAD(result, name, parameters) \
	pointer = symbol("gl" #name); \
	if (!pointer) return "gl" #name; \
	memcpy(&rvn_gl.name, &pointer, sizeof(pointer));
	RVN_GL_FUNCTIONS(RVN_GL_LOAD)
#undef RVN_GL_LOAD
	return NULL;
}
