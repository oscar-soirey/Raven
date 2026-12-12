/**
 * Raven - render/lottie.h
 * Lottie animations (Bodymovin JSON, exported from After Effects or made on
 * LottieFiles): the file read into a model (render/lottie.c), and a frame of
 * the model drawn into RGBA pixels by the rasterizer of nanosvg, the one
 * that draws the SVG icons. Nothing here knows about widgets: the LottieView
 * widget (widgets/lottie_view.c) plays a model and shows its frames.
 *
 * Drawn: shape, solid, null and precomposition layers (parents, in and out
 * points, start time, stretch, time remapping), their transforms (anchor,
 * position, split position, scale, rotation, skew, opacity), masks (add,
 * subtract, intersect, inverted, opacity) and track mattes (alpha, luma,
 * inverted); groups with their transform, rectangles (rounded), ellipses,
 * paths, polygons and stars, fills, strokes (caps, joins, miter, dashes),
 * linear and radial gradients (with their opacity stops), trim paths, and
 * repeaters. Keyframes: hold, linear, cubic easing per dimension, spatial
 * tangents of positions, paths interpolated vertex by vertex.
 *
 * Skipped without harm: text and image layers, effects, expressions, blend
 * modes, 3D, merge paths, rounded corners, the roundness of stars, the
 * highlight of radial gradients, the feather and expansion of masks.
 *
 * A file is read in a time and a memory bounded by its size (and by the
 * budgets of the model), and a frame is drawn within the budgets of a frame
 * (render/lottie.c: items, layers, shapes, points, segments, pixels drawn
 * apart), whatever it holds: a damaged or hostile file gives an error or a
 * partial picture, never a crash or a hang.
 */

#ifndef RVN_LOTTIE_H
#define RVN_LOTTIE_H

#include "../core/base.h"

/** Largest file read, in bytes. */
#define RVN_LOTTIE_MAX_FILE (16u * 1024u * 1024u)
/** Largest side of a frame drawn, in pixels. */
#define RVN_LOTTIE_MAX_SIDE 4096

typedef struct rvn_lottie_t rvn_lottie_t;

/**
 * Reads a Lottie file. NULL when it is not one, with the reason in `error`
 * (may be NULL, else at least 128 bytes). Not thread-safe with itself: one
 * model is drawn by one thread at a time.
 */
rvn_lottie_t* rvn_lottie_load(const char* data, size_t size, char* error, size_t error_size);
void rvn_lottie_free(rvn_lottie_t* lottie);

/** The size of the composition (its units), frames per second, first frame and the frame it ends at (excluded). */
void rvn_lottie_info(const rvn_lottie_t* lottie, float* width, float* height, float* frame_rate, float* in_frame, float* out_frame);
/** The name the file gives the animation ("nm"), or "". */
const char* rvn_lottie_name(const rvn_lottie_t* lottie);

/**
 * Draws a frame (fractional frames are between two) into `width` x
 * `height` RGBA8 pixels, not premultiplied, cleared first. `view` places the
 * composition: a point (x, y) of it goes to (view[0] x + view[2] y + view[4],
 * view[1] x + view[3] y + view[5]) pixels. Returns R_FALSE when nothing can
 * be drawn (no rasterizer: RAVEN_WITH_SVG off; a size out of range).
 */
int rvn_lottie_render(rvn_lottie_t* lottie, float frame, uint8_t* pixels, int width, int height, const float view[6]);

/* ---- for the tests: the evaluation of keyframes ---- */

/** The value of a cubic easing (handles (x1, y1) and (x2, y2), as in CSS) at the progress `t` (0..1). */
float rvn_lottie_ease(float x1, float y1, float x2, float y2, float t);

#endif
