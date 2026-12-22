/* WebGL 2 renderer: the context of the browser and its canvases. The drawing
 * is shared with the OpenGL backend of the desktop (../opengl/gl_draw.c).
 * All GL calls run on the browser's UI thread. */
#include "../opengl/gl_draw.h"
#include "../../core/context.h"
#include "raven/raven_emscripten.h"
#include <emscripten/html5.h>

typedef struct rvn_gl_surface_t {
    Rid window;
    uintptr_t native;
    rvn_gl_glass_t glass;
    struct rvn_gl_surface_t* next;
} rvn_gl_surface_t;

static struct {
    EMSCRIPTEN_WEBGL_CONTEXT_HANDLE context;
    struct rvn_gl_surface_t* surfaces;
} g_gl;

static int rvn_gl_init(const RBackendInitInfo* info) {
    EmscriptenWebGLContextAttributes attrs;
    RVN_UNUSED(info);
    memset(&g_gl, 0, sizeof(g_gl));
    emscripten_webgl_init_context_attributes(&attrs);
    attrs.majorVersion = 2;
    attrs.alpha = EM_TRUE;
    attrs.depth = EM_FALSE;
    attrs.stencil = EM_FALSE;
    attrs.antialias = EM_FALSE;
    attrs.premultipliedAlpha = EM_TRUE;
    g_gl.context = emscripten_webgl_create_context("#raven-render-canvas", &attrs);
    if (g_gl.context <= 0) return R_FALSE;
    emscripten_webgl_make_context_current(g_gl.context);
    if (rvn_gl_draw_init()) return R_TRUE;
    emscripten_webgl_destroy_context(g_gl.context);
    memset(&g_gl, 0, sizeof(g_gl));
    return R_FALSE;
}

/* Release names while the context is still lost, before restoration invalidates
 * the old WebGL object identities. Emscripten also drops its JS table entries. */
void rvn_webgl_context_lost(void) {
    rvn_gl_surface_t* surface;
    if (g_gl.context <= 0) return;
    emscripten_webgl_make_context_current(g_gl.context);
    for (surface = g_gl.surfaces; surface; surface = surface->next)
        rvn_gl_glass_release(&surface->glass);
    rvn_gl_draw_release();
}

static void rvn_gl_shutdown(void) {
    rvn_webgl_context_lost();
    while (g_gl.surfaces) {
        rvn_gl_surface_t* surface = g_gl.surfaces;
        g_gl.surfaces = surface->next; rvn_free(surface);
    }
    rvn_gl_draw_shutdown();
    if (g_gl.context > 0) emscripten_webgl_destroy_context(g_gl.context);
    memset(&g_gl, 0, sizeof(g_gl));
}

static int rvn_gl_surface(Rid window, const RNativeWindow* native,
                          Ruint width, Ruint height) {
    rvn_gl_surface_t* surface = rvn_calloc(sizeof(*surface));
    RVN_UNUSED(width); RVN_UNUSED(height);
    surface->window = window; surface->native = native->window;
    surface->next = g_gl.surfaces; g_gl.surfaces = surface;
    return R_TRUE;
}

static void rvn_gl_destroy_surface(Rid window) {
    rvn_gl_surface_t** link = &g_gl.surfaces;
    while (*link && (*link)->window != window) link = &(*link)->next;
    if (*link) {
        rvn_gl_surface_t* surface = *link;
        *link = surface->next;
        emscripten_webgl_make_context_current(g_gl.context);
        rvn_gl_glass_release(&surface->glass);
        rvn_free(surface);
    }
}

static void rvn_gl_frame(const RDrawData* data, RCapture* capture) {
    rvn_gl_surface_t* surface = g_gl.surfaces;
    rvn_gl_target_t target;
    while (surface && surface->window != data->window) surface = surface->next;
    if (!surface || !data->framebuffer_width || !data->framebuffer_height ||
        emscripten_is_webgl_context_lost(g_gl.context)) return;
    {
        int width, height;
        emscripten_get_canvas_element_size("#raven-render-canvas", &width, &height);
        if (width != (int)data->framebuffer_width ||
            height != (int)data->framebuffer_height)
            emscripten_set_canvas_element_size("#raven-render-canvas",
                (int)data->framebuffer_width, (int)data->framebuffer_height);
    }
    emscripten_webgl_make_context_current(g_gl.context);
    memset(&target, 0, sizeof(target));
    target.backend = R_BACKEND_WEBGL;
    target.keep_alpha = R_TRUE;
    target.glass = &surface->glass;
    rvn_gl_draw_frame(data, &target, capture);
    EM_ASM({
        const state = Module.ravenWindows.get($0);
        if (!state) return;
        const c = state.canvas;
        const source = Module.ravenRenderCanvas;
        if (c.width !== source.width) c.width = source.width;
        if (c.height !== source.height) c.height = source.height;
        const context = c.getContext('2d');
        context.globalCompositeOperation = 'copy';
        context.drawImage(source, 0, 0);
    }, surface->native);
}

static int rvn_gl_create_shader(Rid id, const uint32_t* spirv, size_t size) {
    rvn_shader_t* shader = rvn_shader_get(id);
    const char* source;
    RVN_UNUSED(spirv); RVN_UNUSED(size);
    if (!shader) return R_FALSE;
    source = shader->source_glsl ? shader->source_glsl
                                 : rvn_gl_effect_source(shader->effect);
    if (!source) {
        rvn_error(R_ERROR_BACKEND, R_SEVERITY_ERROR,
                  "WebGL cannot load SPIR-V: use Rweb_shader_create with GLSL");
        return R_FALSE;
    }
    return rvn_gl_shader_create(id, source);
}

Rid Rweb_shader_create(const char* source, Ruint flags) {
    rvn_shader_t* shader;
    RVN_API_GUARD(R_INVALID_ID);
    if (g_rvn.backend != R_BACKEND_WEBGL) {
        rvn_error(R_ERROR_INVALID_OPERATION, R_SEVERITY_ERROR,
                  "Rweb_shader_create requires the WebGL backend");
        return R_INVALID_ID;
    }
    if (!source || !source[0]) return R_INVALID_ID;
    shader = rvn_calloc(sizeof(*shader));
    shader->flags = flags; shader->effect = -1;
    shader->source_glsl = rvn_strdup(source);
    shader->id = rvn_pool_add(&g_rvn.shaders, shader);
    if (shader->id == R_INVALID_ID) {
        rvn_free(shader->source_glsl); rvn_free(shader); return R_INVALID_ID;
    }
    if (!rvn_gl_create_shader(shader->id, NULL, 0)) {
        rvn_pool_remove(&g_rvn.shaders, shader->id);
        rvn_free(shader->source_glsl); rvn_free(shader); return R_INVALID_ID;
    }
    shader->created = R_TRUE;
    return shader->id;
}

static void rvn_gl_idle(void) {
    if (g_gl.context > 0 && !emscripten_is_webgl_context_lost(g_gl.context))
        glFinish();
}

const RBackendVTable* rvn_backend_webgl(void) {
    static const RBackendVTable table = {
        .name = "WebGL 2",
        .Init = rvn_gl_init,
        .Shutdown = rvn_gl_shutdown,
        .CreateSurface = rvn_gl_surface,
        .DestroySurface = rvn_gl_destroy_surface,
        .CreateTexture = rvn_gl_texture_create,
        .UpdateTexture = rvn_gl_texture_update,
        .SetTextureFilter = rvn_gl_texture_filter,
        .DestroyTexture = rvn_gl_texture_destroy,
        .RenderFrame = rvn_gl_frame,
        .WaitIdle = rvn_gl_idle,
        .CreateShader = rvn_gl_create_shader,
        .DestroyShader = rvn_gl_shader_destroy
    };
    return &table;
}
