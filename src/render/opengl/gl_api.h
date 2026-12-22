/**
 * Raven - render/opengl/gl_api.h
 * The OpenGL that Raven calls.
 *
 * In the browser it comes from the headers of Emscripten (WebGL 2). On the
 * desktop nothing is included and nothing is linked: the few types, constants
 * and functions the renderer needs are declared here, and the functions are
 * looked up at run time (gl_loader.c) in a table, `rvn_gl`. The macros at the
 * end give them their usual names, so that the same code draws in both.
 */

#ifndef RVN_GL_API_H
#define RVN_GL_API_H

#if defined(__EMSCRIPTEN__)

#include <GLES3/gl3.h>

#else

#include <stddef.h>
#include <stdint.h>

/* the calling convention of OpenGL (APIENTRY) */
#if defined(_WIN32)
#define RVN_GL_CALL __stdcall
#else
#define RVN_GL_CALL
#endif

typedef unsigned int GLenum;
typedef unsigned int GLuint;
typedef unsigned int GLbitfield;
typedef int GLint;
typedef int GLsizei;
typedef float GLfloat;
typedef unsigned char GLboolean;
typedef unsigned char GLubyte;
typedef char GLchar;
typedef ptrdiff_t GLsizeiptr;

#define GL_FALSE                       0
#define GL_TRUE                        1
#define GL_NO_ERROR                    0
#define GL_ZERO                        0
#define GL_ONE                         1
#define GL_TRIANGLES                   0x0004
#define GL_TRIANGLE_STRIP              0x0005
#define GL_ONE_MINUS_SRC_ALPHA         0x0303
#define GL_BACK                        0x0405
#define GL_FRONT_AND_BACK              0x0408
#define GL_CULL_FACE                   0x0B44
#define GL_DEPTH_TEST                  0x0B71
#define GL_STENCIL_TEST                0x0B90
#define GL_BLEND                       0x0BE2
#define GL_COLOR_LOGIC_OP              0x0BF2
#define GL_SCISSOR_TEST                0x0C11
#define GL_UNPACK_ROW_LENGTH           0x0CF2
#define GL_UNPACK_SKIP_ROWS            0x0CF3
#define GL_UNPACK_SKIP_PIXELS          0x0CF4
#define GL_UNPACK_ALIGNMENT            0x0CF5
#define GL_PACK_ROW_LENGTH             0x0D02
#define GL_PACK_SKIP_ROWS              0x0D03
#define GL_PACK_SKIP_PIXELS            0x0D04
#define GL_PACK_ALIGNMENT              0x0D05
#define GL_TEXTURE_2D                  0x0DE1
#define GL_UNSIGNED_BYTE               0x1401
#define GL_UNSIGNED_INT                0x1405
#define GL_FLOAT                       0x1406
#define GL_RED                         0x1903
#define GL_RGBA                        0x1908
#define GL_FILL                        0x1B02
#define GL_RENDERER                    0x1F01
#define GL_VERSION                     0x1F02
#define GL_NEAREST                     0x2600
#define GL_LINEAR                      0x2601
#define GL_LINEAR_MIPMAP_LINEAR        0x2703
#define GL_TEXTURE_MAG_FILTER          0x2800
#define GL_TEXTURE_MIN_FILTER          0x2801
#define GL_TEXTURE_WRAP_S              0x2802
#define GL_TEXTURE_WRAP_T              0x2803
#define GL_COLOR_BUFFER_BIT            0x4000
#define GL_FUNC_ADD                    0x8006
#define GL_POLYGON_OFFSET_FILL         0x8037
#define GL_RGBA8                       0x8058
#define GL_SAMPLE_ALPHA_TO_COVERAGE    0x809E
#define GL_SAMPLE_COVERAGE             0x80A0
#define GL_CLAMP_TO_EDGE               0x812F
#define GL_MAJOR_VERSION               0x821B
#define GL_MINOR_VERSION               0x821C
#define GL_R8                          0x8229
#define GL_TEXTURE0                    0x84C0
#define GL_TEXTURE1                    0x84C1
#define GL_TEXTURE2                    0x84C2
#define GL_TEXTURE_RECTANGLE           0x84F5
#define GL_BGRA                        0x80E1
#define GL_UNSIGNED_INT_8_8_8_8_REV    0x8367
#define GL_ARRAY_BUFFER                0x8892
#define GL_STREAM_DRAW                 0x88E0
#define GL_PIXEL_PACK_BUFFER           0x88EB
#define GL_PIXEL_UNPACK_BUFFER         0x88EC
#define GL_FRAGMENT_SHADER             0x8B30
#define GL_VERTEX_SHADER               0x8B31
#define GL_COMPILE_STATUS              0x8B81
#define GL_LINK_STATUS                 0x8B82
#define GL_RASTERIZER_DISCARD          0x8C89
#define GL_READ_FRAMEBUFFER            0x8CA8
#define GL_DRAW_FRAMEBUFFER            0x8CA9
#define GL_FRAMEBUFFER_COMPLETE        0x8CD5
#define GL_COLOR_ATTACHMENT0           0x8CE0
#define GL_FRAMEBUFFER                 0x8D40
#define GL_FRAMEBUFFER_SRGB            0x8DB9
#define GL_PRIMITIVE_RESTART           0x8F9D

/* return type, name without "gl", parameters */
#define RVN_GL_FUNCTIONS(X) \
	X(void, ActiveTexture, (GLenum texture)) \
	X(void, AttachShader, (GLuint program, GLuint shader)) \
	X(void, BindBuffer, (GLenum target, GLuint buffer)) \
	X(void, BindFramebuffer, (GLenum target, GLuint framebuffer)) \
	X(void, BindSampler, (GLuint unit, GLuint sampler)) \
	X(void, BindTexture, (GLenum target, GLuint texture)) \
	X(void, BindVertexArray, (GLuint array)) \
	X(void, BlendEquation, (GLenum mode)) \
	X(void, BlendFunc, (GLenum source, GLenum destination)) \
	X(void, BlitFramebuffer, (GLint sx0, GLint sy0, GLint sx1, GLint sy1, GLint dx0, GLint dy0, GLint dx1, GLint dy1, GLbitfield mask, GLenum filter)) \
	X(void, BufferData, (GLenum target, GLsizeiptr size, const void* data, GLenum usage)) \
	X(GLenum, CheckFramebufferStatus, (GLenum target)) \
	X(void, Clear, (GLbitfield mask)) \
	X(void, ClearColor, (GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha)) \
	X(void, ColorMask, (GLboolean red, GLboolean green, GLboolean blue, GLboolean alpha)) \
	X(void, CompileShader, (GLuint shader)) \
	X(void, CopyTexSubImage2D, (GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint x, GLint y, GLsizei width, GLsizei height)) \
	X(GLuint, CreateProgram, (void)) \
	X(GLuint, CreateShader, (GLenum type)) \
	X(void, DeleteBuffers, (GLsizei count, const GLuint* names)) \
	X(void, DeleteFramebuffers, (GLsizei count, const GLuint* names)) \
	X(void, DeleteProgram, (GLuint program)) \
	X(void, DeleteShader, (GLuint shader)) \
	X(void, DeleteTextures, (GLsizei count, const GLuint* names)) \
	X(void, DeleteVertexArrays, (GLsizei count, const GLuint* names)) \
	X(void, Disable, (GLenum capability)) \
	X(void, DrawArrays, (GLenum mode, GLint first, GLsizei count)) \
	X(void, DrawArraysInstanced, (GLenum mode, GLint first, GLsizei count, GLsizei instances)) \
	X(void, DrawBuffer, (GLenum buffer)) \
	X(void, Enable, (GLenum capability)) \
	X(void, EnableVertexAttribArray, (GLuint index)) \
	X(void, Finish, (void)) \
	X(void, Flush, (void)) \
	X(void, FramebufferTexture2D, (GLenum target, GLenum attachment, GLenum texture_target, GLuint texture, GLint level)) \
	X(void, GenBuffers, (GLsizei count, GLuint* names)) \
	X(void, GenFramebuffers, (GLsizei count, GLuint* names)) \
	X(void, GenTextures, (GLsizei count, GLuint* names)) \
	X(void, GenVertexArrays, (GLsizei count, GLuint* names)) \
	X(void, GenerateMipmap, (GLenum target)) \
	X(GLenum, GetError, (void)) \
	X(void, GetIntegerv, (GLenum name, GLint* values)) \
	X(void, GetProgramInfoLog, (GLuint program, GLsizei size, GLsizei* length, GLchar* log)) \
	X(void, GetProgramiv, (GLuint program, GLenum name, GLint* values)) \
	X(void, GetShaderInfoLog, (GLuint shader, GLsizei size, GLsizei* length, GLchar* log)) \
	X(void, GetShaderiv, (GLuint shader, GLenum name, GLint* values)) \
	X(const GLubyte*, GetString, (GLenum name)) \
	X(GLint, GetUniformLocation, (GLuint program, const GLchar* name)) \
	X(void, LinkProgram, (GLuint program)) \
	X(void, PixelStorei, (GLenum name, GLint value)) \
	X(void, PolygonMode, (GLenum face, GLenum mode)) \
	X(void, ReadBuffer, (GLenum buffer)) \
	X(void, ReadPixels, (GLint x, GLint y, GLsizei width, GLsizei height, GLenum format, GLenum type, void* pixels)) \
	X(void, Scissor, (GLint x, GLint y, GLsizei width, GLsizei height)) \
	X(void, ShaderSource, (GLuint shader, GLsizei count, const GLchar* const* sources, const GLint* lengths)) \
	X(void, TexImage2D, (GLenum target, GLint level, GLint internal_format, GLsizei width, GLsizei height, GLint border, GLenum format, GLenum type, const void* pixels)) \
	X(void, TexParameteri, (GLenum target, GLenum name, GLint value)) \
	X(void, TexSubImage2D, (GLenum target, GLint level, GLint x, GLint y, GLsizei width, GLsizei height, GLenum format, GLenum type, const void* pixels)) \
	X(void, Uniform1i, (GLint location, GLint x)) \
	X(void, Uniform2f, (GLint location, GLfloat x, GLfloat y)) \
	X(void, UseProgram, (GLuint program)) \
	X(void, VertexAttribDivisor, (GLuint index, GLuint divisor)) \
	X(void, VertexAttribIPointer, (GLuint index, GLint size, GLenum type, GLsizei stride, const void* pointer)) \
	X(void, VertexAttribPointer, (GLuint index, GLint size, GLenum type, GLboolean normalized, GLsizei stride, const void* pointer)) \
	X(void, Viewport, (GLint x, GLint y, GLsizei width, GLsizei height))

typedef struct rvn_gl_functions_t {
#define RVN_GL_MEMBER(result, name, parameters) result (RVN_GL_CALL* name) parameters;
	RVN_GL_FUNCTIONS(RVN_GL_MEMBER)
#undef RVN_GL_MEMBER
} rvn_gl_functions_t;

extern rvn_gl_functions_t rvn_gl;

/**
 * Fills `rvn_gl` for the current context. Returns NULL, or the name of the
 * first function the driver does not have.
 */
const char* rvn_gl_load(void* (*symbol)(const char* name));

#define glActiveTexture            rvn_gl.ActiveTexture
#define glAttachShader             rvn_gl.AttachShader
#define glBindBuffer               rvn_gl.BindBuffer
#define glBindFramebuffer          rvn_gl.BindFramebuffer
#define glBindSampler              rvn_gl.BindSampler
#define glBindTexture              rvn_gl.BindTexture
#define glBindVertexArray          rvn_gl.BindVertexArray
#define glBlendEquation            rvn_gl.BlendEquation
#define glBlendFunc                rvn_gl.BlendFunc
#define glBlitFramebuffer          rvn_gl.BlitFramebuffer
#define glBufferData               rvn_gl.BufferData
#define glCheckFramebufferStatus   rvn_gl.CheckFramebufferStatus
#define glClear                    rvn_gl.Clear
#define glClearColor               rvn_gl.ClearColor
#define glColorMask                rvn_gl.ColorMask
#define glCompileShader            rvn_gl.CompileShader
#define glCopyTexSubImage2D        rvn_gl.CopyTexSubImage2D
#define glCreateProgram            rvn_gl.CreateProgram
#define glCreateShader             rvn_gl.CreateShader
#define glDeleteBuffers            rvn_gl.DeleteBuffers
#define glDeleteFramebuffers       rvn_gl.DeleteFramebuffers
#define glDeleteProgram            rvn_gl.DeleteProgram
#define glDeleteShader             rvn_gl.DeleteShader
#define glDeleteTextures           rvn_gl.DeleteTextures
#define glDeleteVertexArrays       rvn_gl.DeleteVertexArrays
#define glDisable                  rvn_gl.Disable
#define glDrawArrays               rvn_gl.DrawArrays
#define glDrawArraysInstanced      rvn_gl.DrawArraysInstanced
#define glDrawBuffer               rvn_gl.DrawBuffer
#define glEnable                   rvn_gl.Enable
#define glEnableVertexAttribArray  rvn_gl.EnableVertexAttribArray
#define glFinish                   rvn_gl.Finish
#define glFlush                    rvn_gl.Flush
#define glFramebufferTexture2D     rvn_gl.FramebufferTexture2D
#define glGenBuffers               rvn_gl.GenBuffers
#define glGenFramebuffers          rvn_gl.GenFramebuffers
#define glGenTextures              rvn_gl.GenTextures
#define glGenVertexArrays          rvn_gl.GenVertexArrays
#define glGenerateMipmap           rvn_gl.GenerateMipmap
#define glGetError                 rvn_gl.GetError
#define glGetIntegerv              rvn_gl.GetIntegerv
#define glGetProgramInfoLog        rvn_gl.GetProgramInfoLog
#define glGetProgramiv             rvn_gl.GetProgramiv
#define glGetShaderInfoLog         rvn_gl.GetShaderInfoLog
#define glGetShaderiv              rvn_gl.GetShaderiv
#define glGetString                rvn_gl.GetString
#define glGetUniformLocation       rvn_gl.GetUniformLocation
#define glLinkProgram              rvn_gl.LinkProgram
#define glPixelStorei              rvn_gl.PixelStorei
#define glPolygonMode              rvn_gl.PolygonMode
#define glReadBuffer               rvn_gl.ReadBuffer
#define glReadPixels               rvn_gl.ReadPixels
#define glScissor                  rvn_gl.Scissor
#define glShaderSource             rvn_gl.ShaderSource
#define glTexImage2D               rvn_gl.TexImage2D
#define glTexParameteri            rvn_gl.TexParameteri
#define glTexSubImage2D            rvn_gl.TexSubImage2D
#define glUniform1i                rvn_gl.Uniform1i
#define glUniform2f                rvn_gl.Uniform2f
#define glUseProgram               rvn_gl.UseProgram
#define glVertexAttribDivisor      rvn_gl.VertexAttribDivisor
#define glVertexAttribIPointer     rvn_gl.VertexAttribIPointer
#define glVertexAttribPointer      rvn_gl.VertexAttribPointer
#define glViewport                 rvn_gl.Viewport

#endif /* __EMSCRIPTEN__ */

#endif /* RVN_GL_API_H */
