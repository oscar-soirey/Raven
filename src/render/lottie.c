/**
 * Raven - render/lottie.c
 * Lottie animations: the file read into a model, a frame of the model drawn
 * by the rasterizer of nanosvg. See lottie.h for what is drawn.
 *
 * Reading: core/json.c gives a tree of values; the model takes from it the
 * layers, the shapes and their properties (a value, or keyframes) into one
 * arena, and the tree is let go.
 *
 * Drawing a frame: each layer shown at that time (from the last of its
 * composition, the bottom one, to the first) gives its shapes. A group
 * gathers the paths of the shapes above it; a fill or a stroke paints the
 * paths gathered so far in its group (those of the groups above it
 * included); a trim cuts them; a repeater draws what is above it again. The
 * paths are placed in pixels at once (the matrices of the groups, the
 * layer, its parents, the view), each paint becomes an NSVGshape, and the
 * shapes of a layer go into one NSVGimage from the bottom one up, which the
 * rasterizer draws in one pass. A layer with masks or a track matte is drawn
 * apart into a buffer of its own (premultiplied), cut by the coverage of its
 * masks or of its matte, and laid over what is under it.
 */

#include "lottie.h"
#include "../core/json.h"

#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#if defined(RAVEN_WITH_SVG)
#include "nanosvg_names.h"
#if defined(__GNUC__) || defined(__clang__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wstrict-prototypes"
#pragma GCC diagnostic ignored "-Wpedantic"
#elif defined(_MSC_VER)
#pragma warning(push, 0)
#endif
#include "nanosvg/nanosvg.h"
#include "nanosvg/nanosvgrast.h"
#if defined(__GNUC__) || defined(__clang__)
#pragma GCC diagnostic pop
#elif defined(_MSC_VER)
#pragma warning(pop)
#endif
#endif

/* Values of a property (a gradient: 4 per color stop, 2 per opacity stop). */
#define LT_MAX_DIMS 512
#define LT_MAX_STOPS 64
#define LT_MAX_KEYFRAMES 100000
#define LT_MAX_VERTICES 100000
/* Groups nested, compositions nested, parents followed, layers drawn apart nested. */
#define LT_MAX_GROUP_DEPTH 48
#define LT_MAX_PRECOMP_DEPTH 12
#define LT_MAX_PARENTS 64
#define LT_MAX_ISOLATION 4
#define LT_MAX_COPIES 1000
#define LT_MAX_STAR_POINTS 1000
/*
 * The work of one frame: items visited, layers drawn, shapes painted, points
 * placed, pixels of the layers drawn apart, segments that nanosvg may cut the
 * frame into (its curves flattened, its dashes).
 */
#define LT_BUDGET_STEPS 2000000L
#define LT_BUDGET_LAYERS 20000L
#define LT_BUDGET_SHAPES 100000L
#define LT_BUDGET_POINTS 4000000L
#define LT_BUDGET_ISOLATED 200000000L
#define LT_BUDGET_EDGES 6000000L
/* Values kept by the model (floats, keyframes and vertices counted in floats), items and layers. */
#define LT_BUDGET_VALUES 8000000L
#define LT_BUDGET_ITEMS 100000L
/* Widest stroke, in pixels. */
#define LT_MAX_STROKE 65536.0f
#define LT_KAPPA 0.5522848f

#define LT_PI 3.14159265358979323846f

/* ---------------------------------------------------------------------------
 *  The model
 * ------------------------------------------------------------------------- */

typedef struct lt_kf_t {
	float t;
	/* values at the start and at the end of the keyframe (dims each) */
	float* s;
	float* e;
	/* easing: out handle (o) and in handle (i), per dimension */
	float ox[4], oy[4], ix[4], iy[4];
	unsigned char ease_dims, hold, spatial;
	/* tangents of a position that moves on a curve */
	float to[3], ti[3];
} lt_kf_t;

typedef struct lt_prop_t {
	int dims;
	/* keyframes; 0: the value never changes */
	int count;
	float* value;
	lt_kf_t* kf;
} lt_prop_t;

/* A path: n vertices, each x, y, in-tangent x, y, out-tangent x, y (the tangents relative to the vertex). */
typedef struct lt_bez_t {
	int n, closed;
	float* v;
} lt_bez_t;

typedef struct lt_path_kf_t {
	float t;
	lt_bez_t s, e;
	float ox, oy, ix, iy;
	int hold;
} lt_path_kf_t;

typedef struct lt_path_prop_t {
	int count;
	lt_bez_t value;
	lt_path_kf_t* kf;
} lt_path_prop_t;

typedef struct lt_transform_t {
	lt_prop_t anchor, position, px, py, scale, rotation, opacity, skew, skew_axis;
	/* the position given as x and y apart */
	int split;
	/* a repeater: the opacity of its first and of its last copy */
	lt_prop_t start_opacity, end_opacity;
} lt_transform_t;

typedef enum lt_item_type_t {
	LT_GROUP,
	LT_RECT,
	LT_ELLIPSE,
	LT_PATH,
	LT_STAR,
	LT_FILL,
	LT_STROKE,
	LT_GRADIENT_FILL,
	LT_GRADIENT_STROKE,
	LT_TRIM,
	LT_REPEATER
} lt_item_type_t;

typedef struct lt_item_t {
	lt_item_type_t type;
	/* drawn the other way round (d: 3) */
	int reversed;
	/* group */
	struct lt_item_t* items;
	int count;
	lt_transform_t* tr;
	/* rect (p, s, r), ellipse (p, s), star (p, r: rotation, a: inner radius, b: outer radius, n: points),
	 * fill (c, o), stroke (c, o, w), gradient (o, w, g: colors, a: start, b: end), trim (a: start, b: end, c: offset),
	 * repeater (n: copies, a: offset) */
	lt_prop_t p, s, r, a, b, c, o, w, g, n;
	lt_path_prop_t path;
	int star_kind;
	int fill_rule, cap, join;
	float miter;
	/* dashes: 'd' dash, 'g' gap, 'o' offset */
	lt_prop_t dash[8];
	char dash_kind[8];
	int dash_count;
	lt_prop_t dash_offset;
	int has_dash_offset;
	int stops, gradient_kind;
	/* trim: 1 all paths at once, 2 one after the other; repeater: 1 copies above, 2 below */
	int mode;
} lt_item_t;

typedef struct lt_mask_t {
	char mode;
	int inverted;
	lt_path_prop_t path;
	lt_prop_t opacity;
} lt_mask_t;

struct lt_comp_t;

typedef struct lt_layer_t {
	int type;
	int index, parent_index, has_parent;
	struct lt_layer_t* parent;
	float ip, op, st, sr;
	int hidden;
	lt_transform_t ks;
	lt_item_t* shapes;
	int shape_count;
	/* solid */
	float solid_w, solid_h, solid_color[3];
	/* precomposition */
	const char* ref_id;
	struct lt_comp_t* ref;
	lt_prop_t time_remap;
	int has_time_remap;
	lt_mask_t* masks;
	int mask_count;
	/* track matte: 1 alpha, 2 alpha inverted, 3 luma, 4 luma inverted; the layer is a matte (td) */
	int matte_mode, is_matte, matte_parent, has_matte_parent;
	struct lt_layer_t* matte;
} lt_layer_t;

typedef struct lt_comp_t {
	const char* id;
	lt_layer_t* layers;
	int count;
} lt_comp_t;

struct rvn_lottie_t {
	rvn_arena_t arena;
	float width, height, frame_rate, ip, op;
	const char* name;
	lt_comp_t root;
	lt_comp_t* assets;
	int asset_count;
#if defined(RAVEN_WITH_SVG)
	NSVGrasterizer* raster;
#endif
};

/* ---------------------------------------------------------------------------
 *  Reading
 * ------------------------------------------------------------------------- */

typedef struct lt_loader_t {
	rvn_arena_t* arena;
	/* items and layers still allowed; values (floats, keyframes and vertices counted in floats) */
	long budget;
	long values;
} lt_loader_t;

static float lt_finite(double value, float fallback) {
	if (!(value == value) || value > 1e30 || value < -1e30) return fallback;
	return (float)value;
}

static float lt_num(const rvn_json_t* value, float fallback) {
	/* [v] for v */
	if (value && value->type == RVN_JSON_ARRAY && value->child) value = value->child;
	return lt_finite(rvn_json_number(value, (double)fallback), fallback);
}

static int lt_int(const rvn_json_t* value, int fallback) {
	float f = lt_num(value, (float)fallback);
	if (f > 1e9f || f < -1e9f) return fallback;
	return (int)f;
}

/* Up to `max` numbers from a number or an array of numbers; returns how many. */
static int lt_floats(const rvn_json_t* value, float* out, int max) {
	const rvn_json_t* item;
	int n = 0;
	if (!value) return 0;
	if (value->type == RVN_JSON_NUMBER) {
		if (max > 0) out[0] = lt_finite(value->number, 0.0f);
		return max > 0 ? 1 : 0;
	}
	if (value->type != RVN_JSON_ARRAY) return 0;
	for (item = value->child; item && n < max; item = item->next) out[n++] = lt_finite(rvn_json_number(item, 0.0), 0.0f);
	return n;
}

static int lt_floats_count(const rvn_json_t* value) {
	if (!value) return 0;
	if (value->type == RVN_JSON_NUMBER) return 1;
	if (value->type == RVN_JSON_ARRAY) return (int)value->length;
	return 0;
}

static void lt_prop_set(lt_loader_t* L, lt_prop_t* prop, int dims, float v0, float v1, float v2) {
	prop->dims = dims;
	prop->count = 0;
	prop->kf = NULL;
	prop->value = (float*)rvn_arena_alloc(L->arena, sizeof(float) * (size_t)(dims > 3 ? dims : 3));
	memset(prop->value, 0, sizeof(float) * (size_t)(dims > 3 ? dims : 3));
	prop->value[0] = v0;
	prop->value[1] = v1;
	prop->value[2] = v2;
}

/* The easing handles of a keyframe: "o": {"x": [..] or n, "y": ...}. */
static int lt_handles(const rvn_json_t* handle, float* x, float* y, float dx, float dy) {
	int nx, ny, i;
	nx = lt_floats(rvn_json_get(handle, "x"), x, 4);
	ny = lt_floats(rvn_json_get(handle, "y"), y, 4);
	if (nx == 0) {
		x[0] = dx;
		nx = 1;
	}
	if (ny == 0) {
		y[0] = dy;
		ny = 1;
	}
	for (i = nx; i < 4; i++) x[i] = x[nx - 1];
	for (i = ny; i < 4; i++) y[i] = y[ny - 1];
	return nx > ny ? nx : ny;
}

static int lt_is_keyframes(const rvn_json_t* k) {
	return k && k->type == RVN_JSON_ARRAY && k->child && k->child->type == RVN_JSON_OBJECT;
}

/*
 * A property: {"a": 0, "k": value} or {"a": 1, "k": [keyframes]}. Missing or
 * not understood, it keeps the value given (dims, v0, v1, v2).
 */
static void lt_prop_load(lt_loader_t* L, const rvn_json_t* json, lt_prop_t* prop, int dims, float v0, float v1, float v2) {
	const rvn_json_t* k;
	const rvn_json_t* item;
	int count, i, d;
	lt_prop_set(L, prop, dims, v0, v1, v2);
	if (!json) return;
	k = json->type == RVN_JSON_OBJECT ? rvn_json_get(json, "k") : json;
	if (!k) return;
	if (!lt_is_keyframes(k)) {
		int n = lt_floats_count(k);
		if (n <= 0) return;
		if (n > LT_MAX_DIMS) n = LT_MAX_DIMS;
		if (n > L->values) return;
		L->values -= n;
		if (n > dims) {
			float* value = (float*)rvn_arena_alloc(L->arena, sizeof(float) * (size_t)n);
			memcpy(value, prop->value, sizeof(float) * (size_t)dims);
			prop->value = value;
			prop->dims = n;
		}
		lt_floats(k, prop->value, n);
		return;
	}
	count = (int)k->length;
	if (count > LT_MAX_KEYFRAMES) count = LT_MAX_KEYFRAMES;
	/* the values of the most dimensions */
	for (item = k->child, i = 0; item && i < count; item = item->next, i++) {
		int n = lt_floats_count(rvn_json_get(item, "s"));
		int m = lt_floats_count(rvn_json_get(item, "e"));
		if (m > n) n = m;
		if (n > dims) dims = n;
	}
	if (dims > LT_MAX_DIMS) dims = LT_MAX_DIMS;
	{
		/* (what the model may still keep) */
		long cost = (long)(sizeof(lt_kf_t) / sizeof(float)) + 2L * dims;
		if ((long)count * cost > L->values) count = (int)(L->values / cost);
		if (count <= 0) return;
		L->values -= (long)count * cost;
	}
	prop->dims = dims;
	prop->count = count;
	prop->kf = (lt_kf_t*)rvn_arena_alloc(L->arena, sizeof(lt_kf_t) * (size_t)count);
	memset(prop->kf, 0, sizeof(lt_kf_t) * (size_t)count);
	for (item = k->child, i = 0; item && i < count; item = item->next, i++) {
		lt_kf_t* kf = &prop->kf[i];
		const rvn_json_t* s = rvn_json_get(item, "s");
		const rvn_json_t* e = rvn_json_get(item, "e");
		const rvn_json_t* to = rvn_json_get(item, "to");
		const rvn_json_t* ti = rvn_json_get(item, "ti");
		int nx, ny;
		kf->t = lt_num(rvn_json_get(item, "t"), i > 0 ? prop->kf[i - 1].t : 0.0f);
		/* (keyframes out of order are kept in order) */
		if (i > 0 && kf->t < prop->kf[i - 1].t) kf->t = prop->kf[i - 1].t;
		if (lt_floats_count(s) > 0) {
			kf->s = (float*)rvn_arena_alloc(L->arena, sizeof(float) * (size_t)dims);
			memset(kf->s, 0, sizeof(float) * (size_t)dims);
			lt_floats(s, kf->s, dims);
		}
		if (lt_floats_count(e) > 0) {
			kf->e = (float*)rvn_arena_alloc(L->arena, sizeof(float) * (size_t)dims);
			memset(kf->e, 0, sizeof(float) * (size_t)dims);
			lt_floats(e, kf->e, dims);
		}
		kf->hold = (unsigned char)rvn_json_truthy(rvn_json_get(item, "h"));
		nx = lt_handles(rvn_json_get(item, "o"), kf->ox, kf->oy, 0.0f, 0.0f);
		ny = lt_handles(rvn_json_get(item, "i"), kf->ix, kf->iy, 1.0f, 1.0f);
		kf->ease_dims = (unsigned char)(nx > ny ? nx : ny);
		if (dims >= 2 && (lt_floats_count(to) >= 2 || lt_floats_count(ti) >= 2)) {
			lt_floats(to, kf->to, 3);
			lt_floats(ti, kf->ti, 3);
			kf->spatial = (unsigned char)(kf->to[0] != 0.0f || kf->to[1] != 0.0f || kf->ti[0] != 0.0f || kf->ti[1] != 0.0f);
		}
	}
	prop->count = i;
	if (prop->count == 0) {
		prop->kf = NULL;
		return;
	}
	/* a keyframe without a start value starts where the one before it ended; without an end value, ends where the next one starts */
	for (i = 0; i < prop->count; i++) {
		lt_kf_t* kf = &prop->kf[i];
		if (kf->s) continue;
		if (i > 0) kf->s = prop->kf[i - 1].e ? prop->kf[i - 1].e : prop->kf[i - 1].s;
		else {
			kf->s = (float*)rvn_arena_alloc(L->arena, sizeof(float) * (size_t)dims);
			for (d = 0; d < dims; d++) kf->s[d] = d < 3 ? prop->value[d] : 0.0f;
		}
	}
	for (i = 0; i < prop->count; i++) {
		lt_kf_t* kf = &prop->kf[i];
		if (!kf->e) kf->e = i + 1 < prop->count ? prop->kf[i + 1].s : kf->s;
	}
}

static void lt_bez_load(lt_loader_t* L, const rvn_json_t* json, lt_bez_t* bez) {
	const rvn_json_t* v;
	const rvn_json_t* in;
	const rvn_json_t* out;
	const rvn_json_t* item;
	int n, i;
	memset(bez, 0, sizeof(*bez));
	/* [ {path} ] in keyframes */
	if (json && json->type == RVN_JSON_ARRAY) json = json->child;
	if (!json || json->type != RVN_JSON_OBJECT) return;
	v = rvn_json_get(json, "v");
	in = rvn_json_get(json, "i");
	out = rvn_json_get(json, "o");
	if (!v || v->type != RVN_JSON_ARRAY) return;
	n = (int)v->length;
	if (n > LT_MAX_VERTICES) n = LT_MAX_VERTICES;
	if ((long)n * 6 > L->values) n = (int)(L->values / 6);
	if (n <= 0) return;
	L->values -= (long)n * 6;
	bez->n = n;
	bez->closed = rvn_json_truthy(rvn_json_get(json, "c"));
	bez->v = (float*)rvn_arena_alloc(L->arena, sizeof(float) * 6 * (size_t)n);
	memset(bez->v, 0, sizeof(float) * 6 * (size_t)n);
	for (item = v->child, i = 0; item && i < n; item = item->next, i++) lt_floats(item, bez->v + i * 6, 2);
	if (in && in->type == RVN_JSON_ARRAY)
		for (item = in->child, i = 0; item && i < n; item = item->next, i++) lt_floats(item, bez->v + i * 6 + 2, 2);
	if (out && out->type == RVN_JSON_ARRAY)
		for (item = out->child, i = 0; item && i < n; item = item->next, i++) lt_floats(item, bez->v + i * 6 + 4, 2);
}

static void lt_path_load(lt_loader_t* L, const rvn_json_t* json, lt_path_prop_t* prop) {
	const rvn_json_t* k = json && json->type == RVN_JSON_OBJECT ? rvn_json_get(json, "k") : NULL;
	const rvn_json_t* item;
	int count, i;
	memset(prop, 0, sizeof(*prop));
	if (!k) return;
	/* keyframes: objects with "t" (a static path is an object, or an array of one) */
	if (!(k->type == RVN_JSON_ARRAY && k->child && k->child->type == RVN_JSON_OBJECT && rvn_json_get(k->child, "t"))) {
		lt_bez_load(L, k, &prop->value);
		return;
	}
	count = (int)k->length;
	if (count > LT_MAX_KEYFRAMES) count = LT_MAX_KEYFRAMES;
	if ((long)count * (long)(sizeof(lt_path_kf_t) / sizeof(float)) > L->values) count = (int)(L->values / (long)(sizeof(lt_path_kf_t) / sizeof(float)));
	if (count <= 0) return;
	L->values -= (long)count * (long)(sizeof(lt_path_kf_t) / sizeof(float));
	prop->kf = (lt_path_kf_t*)rvn_arena_alloc(L->arena, sizeof(lt_path_kf_t) * (size_t)count);
	memset(prop->kf, 0, sizeof(lt_path_kf_t) * (size_t)count);
	for (item = k->child, i = 0; item && i < count; item = item->next, i++) {
		lt_path_kf_t* kf = &prop->kf[i];
		float x[4], y[4];
		kf->t = lt_num(rvn_json_get(item, "t"), i > 0 ? prop->kf[i - 1].t : 0.0f);
		if (i > 0 && kf->t < prop->kf[i - 1].t) kf->t = prop->kf[i - 1].t;
		lt_bez_load(L, rvn_json_get(item, "s"), &kf->s);
		lt_bez_load(L, rvn_json_get(item, "e"), &kf->e);
		kf->hold = rvn_json_truthy(rvn_json_get(item, "h"));
		lt_handles(rvn_json_get(item, "o"), x, y, 0.0f, 0.0f);
		kf->ox = x[0];
		kf->oy = y[0];
		lt_handles(rvn_json_get(item, "i"), x, y, 1.0f, 1.0f);
		kf->ix = x[0];
		kf->iy = y[0];
	}
	prop->count = i;
	for (i = 0; i < prop->count; i++)
		if (prop->kf[i].s.n == 0 && i > 0) prop->kf[i].s = prop->kf[i - 1].e.n ? prop->kf[i - 1].e : prop->kf[i - 1].s;
	for (i = 0; i < prop->count; i++)
		if (prop->kf[i].e.n == 0) prop->kf[i].e = i + 1 < prop->count ? prop->kf[i + 1].s : prop->kf[i].s;
	if (prop->count > 0) prop->value = prop->kf[0].s;
}

static void lt_transform_load(lt_loader_t* L, const rvn_json_t* json, lt_transform_t* tr) {
	const rvn_json_t* p = rvn_json_get(json, "p");
	const rvn_json_t* r = rvn_json_get(json, "r");
	memset(tr, 0, sizeof(*tr));
	lt_prop_load(L, rvn_json_get(json, "a"), &tr->anchor, 2, 0.0f, 0.0f, 0.0f);
	if (p && rvn_json_truthy(rvn_json_get(p, "s"))) {
		tr->split = R_TRUE;
		lt_prop_load(L, rvn_json_get(p, "x"), &tr->px, 1, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(p, "y"), &tr->py, 1, 0.0f, 0.0f, 0.0f);
	}
	lt_prop_load(L, tr->split ? NULL : p, &tr->position, 2, 0.0f, 0.0f, 0.0f);
	lt_prop_load(L, rvn_json_get(json, "s"), &tr->scale, 2, 100.0f, 100.0f, 100.0f);
	/* (a 3D layer turns around z) */
	lt_prop_load(L, r ? r : rvn_json_get(json, "rz"), &tr->rotation, 1, 0.0f, 0.0f, 0.0f);
	lt_prop_load(L, rvn_json_get(json, "o"), &tr->opacity, 1, 100.0f, 0.0f, 0.0f);
	lt_prop_load(L, rvn_json_get(json, "sk"), &tr->skew, 1, 0.0f, 0.0f, 0.0f);
	lt_prop_load(L, rvn_json_get(json, "sa"), &tr->skew_axis, 1, 0.0f, 0.0f, 0.0f);
	lt_prop_load(L, rvn_json_get(json, "so"), &tr->start_opacity, 1, 100.0f, 0.0f, 0.0f);
	lt_prop_load(L, rvn_json_get(json, "eo"), &tr->end_opacity, 1, 100.0f, 0.0f, 0.0f);
}

static int lt_items_load(lt_loader_t* L, const rvn_json_t* list, lt_item_t** out, lt_transform_t** tr, int depth);

static int lt_item_load(lt_loader_t* L, const rvn_json_t* json, lt_item_t* item, int depth) {
	const char* ty = rvn_json_string(rvn_json_get(json, "ty"), "");
	memset(item, 0, sizeof(*item));
	item->reversed = lt_int(rvn_json_get(json, "d"), 1) == 3;
	if (strcmp(ty, "gr") == 0) {
		item->type = LT_GROUP;
		if (depth < LT_MAX_GROUP_DEPTH) item->count = lt_items_load(L, rvn_json_get(json, "it"), &item->items, &item->tr, depth + 1);
	} else if (strcmp(ty, "rc") == 0) {
		item->type = LT_RECT;
		lt_prop_load(L, rvn_json_get(json, "p"), &item->p, 2, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "s"), &item->s, 2, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "r"), &item->r, 1, 0.0f, 0.0f, 0.0f);
	} else if (strcmp(ty, "el") == 0) {
		item->type = LT_ELLIPSE;
		lt_prop_load(L, rvn_json_get(json, "p"), &item->p, 2, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "s"), &item->s, 2, 0.0f, 0.0f, 0.0f);
	} else if (strcmp(ty, "sh") == 0) {
		item->type = LT_PATH;
		lt_path_load(L, rvn_json_get(json, "ks"), &item->path);
	} else if (strcmp(ty, "sr") == 0) {
		item->type = LT_STAR;
		item->star_kind = lt_int(rvn_json_get(json, "sy"), 1);
		lt_prop_load(L, rvn_json_get(json, "p"), &item->p, 2, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "r"), &item->r, 1, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "ir"), &item->a, 1, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "or"), &item->b, 1, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "pt"), &item->n, 1, 5.0f, 0.0f, 0.0f);
	} else if (strcmp(ty, "fl") == 0 || strcmp(ty, "st") == 0 || strcmp(ty, "gf") == 0 || strcmp(ty, "gs") == 0) {
		int stroke = ty[1] == 't' || ty[1] == 's', gradient = ty[0] == 'g';
		item->type = gradient ? (stroke ? LT_GRADIENT_STROKE : LT_GRADIENT_FILL) : (stroke ? LT_STROKE : LT_FILL);
		lt_prop_load(L, rvn_json_get(json, "o"), &item->o, 1, 100.0f, 0.0f, 0.0f);
		item->fill_rule = lt_int(rvn_json_get(json, "r"), 1);
		if (gradient) {
			const rvn_json_t* g = rvn_json_get(json, "g");
			item->stops = lt_int(rvn_json_get(g, "p"), 0);
			if (item->stops < 0) item->stops = 0;
			if (item->stops > LT_MAX_STOPS) item->stops = LT_MAX_STOPS;
			lt_prop_load(L, rvn_json_get(g, "k"), &item->g, 1, 0.0f, 0.0f, 0.0f);
			lt_prop_load(L, rvn_json_get(json, "s"), &item->a, 2, 0.0f, 0.0f, 0.0f);
			lt_prop_load(L, rvn_json_get(json, "e"), &item->b, 2, 0.0f, 0.0f, 0.0f);
			item->gradient_kind = lt_int(rvn_json_get(json, "t"), 1);
		} else {
			lt_prop_load(L, rvn_json_get(json, "c"), &item->c, 3, 0.0f, 0.0f, 0.0f);
		}
		if (stroke) {
			const rvn_json_t* dashes = rvn_json_get(json, "d");
			const rvn_json_t* dash;
			lt_prop_load(L, rvn_json_get(json, "w"), &item->w, 1, 1.0f, 0.0f, 0.0f);
			item->cap = lt_int(rvn_json_get(json, "lc"), 2);
			item->join = lt_int(rvn_json_get(json, "lj"), 2);
			item->miter = lt_num(rvn_json_get(json, "ml"), 4.0f);
			if (dashes && dashes->type == RVN_JSON_ARRAY) {
				for (dash = dashes->child; dash; dash = dash->next) {
					const char* kind = rvn_json_string(rvn_json_get(dash, "n"), "d");
					if (kind[0] == 'o') {
						lt_prop_load(L, rvn_json_get(dash, "v"), &item->dash_offset, 1, 0.0f, 0.0f, 0.0f);
						item->has_dash_offset = R_TRUE;
					} else if (item->dash_count < 8) {
						item->dash_kind[item->dash_count] = kind[0] == 'g' ? 'g' : 'd';
						lt_prop_load(L, rvn_json_get(dash, "v"), &item->dash[item->dash_count], 1, 0.0f, 0.0f, 0.0f);
						item->dash_count++;
					}
				}
			}
		} else {
			lt_prop_set(L, &item->w, 1, 0.0f, 0.0f, 0.0f);
		}
	} else if (strcmp(ty, "tm") == 0) {
		item->type = LT_TRIM;
		lt_prop_load(L, rvn_json_get(json, "s"), &item->a, 1, 0.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "e"), &item->b, 1, 100.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "o"), &item->c, 1, 0.0f, 0.0f, 0.0f);
		item->mode = lt_int(rvn_json_get(json, "m"), 1);
	} else if (strcmp(ty, "rp") == 0) {
		item->type = LT_REPEATER;
		lt_prop_load(L, rvn_json_get(json, "c"), &item->n, 1, 1.0f, 0.0f, 0.0f);
		lt_prop_load(L, rvn_json_get(json, "o"), &item->a, 1, 0.0f, 0.0f, 0.0f);
		item->mode = lt_int(rvn_json_get(json, "m"), 1);
		item->tr = (lt_transform_t*)rvn_arena_alloc(L->arena, sizeof(lt_transform_t));
		lt_transform_load(L, rvn_json_get(json, "tr"), item->tr);
	} else {
		/* (merge paths, rounded corners, twist, offset paths...: not drawn) */
		return R_FALSE;
	}
	return R_TRUE;
}

static int lt_item_known(const char* ty) {
	static const char* const known[] = { "gr", "rc", "el", "sh", "sr", "fl", "st", "gf", "gs", "tm", "rp" };
	size_t i;
	for (i = 0; i < sizeof(known) / sizeof(known[0]); i++)
		if (strcmp(ty, known[i]) == 0) return R_TRUE;
	return R_FALSE;
}

/* The shapes of a list (a layer's "shapes", a group's "it"); its "tr" goes to *tr. */
static int lt_items_load(lt_loader_t* L, const rvn_json_t* list, lt_item_t** out, lt_transform_t** tr, int depth) {
	const rvn_json_t* json;
	int count = 0, cap = 0;
	*out = NULL;
	if (tr) *tr = NULL;
	if (!list || list->type != RVN_JSON_ARRAY || list->length == 0) return 0;
	/* the shapes drawn, and no more than the budget: only they take room */
	for (json = list->child; json && cap < L->budget; json = json->next) {
		const char* ty = rvn_json_string(rvn_json_get(json, "ty"), "");
		if (json->type == RVN_JSON_OBJECT && lt_item_known(ty) && !rvn_json_truthy(rvn_json_get(json, "hd"))) cap++;
	}
	L->budget -= cap;
	if (cap > 0) *out = (lt_item_t*)rvn_arena_alloc(L->arena, sizeof(lt_item_t) * (size_t)cap);
	for (json = list->child; json; json = json->next) {
		const char* ty = rvn_json_string(rvn_json_get(json, "ty"), "");
		if (json->type != RVN_JSON_OBJECT) continue;
		if (strcmp(ty, "tr") == 0) {
			if (tr && !*tr) {
				*tr = (lt_transform_t*)rvn_arena_alloc(L->arena, sizeof(lt_transform_t));
				lt_transform_load(L, json, *tr);
			}
			continue;
		}
		/* hidden in After Effects; not drawn (merge paths, rounded corners, twist, offset paths...) */
		if (!lt_item_known(ty) || rvn_json_truthy(rvn_json_get(json, "hd"))) continue;
		if (count >= cap) break;
		if (lt_item_load(L, json, &(*out)[count], depth)) count++;
	}
	return count;
}

static float lt_hex(const char* text, int at) {
	int v = 0, i;
	for (i = 0; i < 2; i++) {
		char c = text[at + i];
		v <<= 4;
		if (c >= '0' && c <= '9') v |= c - '0';
		else if (c >= 'a' && c <= 'f') v |= c - 'a' + 10;
		else if (c >= 'A' && c <= 'F') v |= c - 'A' + 10;
	}
	return (float)v / 255.0f;
}

static void lt_layer_load(lt_loader_t* L, const rvn_json_t* json, lt_layer_t* layer) {
	const rvn_json_t* masks = rvn_json_get(json, "masksProperties");
	const rvn_json_t* tm = rvn_json_get(json, "tm");
	memset(layer, 0, sizeof(*layer));
	layer->type = lt_int(rvn_json_get(json, "ty"), -1);
	layer->index = lt_int(rvn_json_get(json, "ind"), -1);
	layer->has_parent = rvn_json_get(json, "parent") != NULL;
	layer->parent_index = lt_int(rvn_json_get(json, "parent"), -1);
	layer->ip = lt_num(rvn_json_get(json, "ip"), 0.0f);
	layer->op = lt_num(rvn_json_get(json, "op"), 1e9f);
	layer->st = lt_num(rvn_json_get(json, "st"), 0.0f);
	layer->sr = lt_num(rvn_json_get(json, "sr"), 1.0f);
	if (!(fabsf(layer->sr) > 1e-4f)) layer->sr = 1.0f;
	layer->hidden = rvn_json_truthy(rvn_json_get(json, "hd"));
	layer->matte_mode = lt_int(rvn_json_get(json, "tt"), 0);
	layer->is_matte = rvn_json_truthy(rvn_json_get(json, "td"));
	layer->has_matte_parent = rvn_json_get(json, "tp") != NULL;
	layer->matte_parent = lt_int(rvn_json_get(json, "tp"), -1);
	lt_transform_load(L, rvn_json_get(json, "ks"), &layer->ks);
	switch (layer->type) {
		case 0:
			layer->ref_id = rvn_json_string(rvn_json_get(json, "refId"), NULL);
			if (layer->ref_id) layer->ref_id = rvn_arena_strndup(L->arena, layer->ref_id, strlen(layer->ref_id));
			if (tm) {
				layer->has_time_remap = R_TRUE;
				lt_prop_load(L, tm, &layer->time_remap, 1, 0.0f, 0.0f, 0.0f);
			}
			break;
		case 1: {
			const char* color = rvn_json_string(rvn_json_get(json, "sc"), "#000000");
			layer->solid_w = lt_num(rvn_json_get(json, "sw"), 0.0f);
			layer->solid_h = lt_num(rvn_json_get(json, "sh"), 0.0f);
			if (color[0] == '#' && strlen(color) >= 7) {
				layer->solid_color[0] = lt_hex(color, 1);
				layer->solid_color[1] = lt_hex(color, 3);
				layer->solid_color[2] = lt_hex(color, 5);
			}
			break;
		}
		case 4: layer->shape_count = lt_items_load(L, rvn_json_get(json, "shapes"), &layer->shapes, NULL, 0); break;
		default: break;
	}
	if (masks && masks->type == RVN_JSON_ARRAY && masks->length > 0 && L->budget > 0) {
		const rvn_json_t* m;
		int cap = (int)(masks->length < 64 ? masks->length : 64);
		layer->masks = (lt_mask_t*)rvn_arena_alloc(L->arena, sizeof(lt_mask_t) * (size_t)cap);
		for (m = masks->child; m && layer->mask_count < cap; m = m->next) {
			lt_mask_t* mask = &layer->masks[layer->mask_count];
			const char* mode = rvn_json_string(rvn_json_get(m, "mode"), "a");
			memset(mask, 0, sizeof(*mask));
			mask->mode = mode[0] ? mode[0] : 'a';
			mask->inverted = rvn_json_truthy(rvn_json_get(m, "inv"));
			lt_path_load(L, rvn_json_get(m, "pt"), &mask->path);
			lt_prop_load(L, rvn_json_get(m, "o"), &mask->opacity, 1, 100.0f, 0.0f, 0.0f);
			L->budget--;
			layer->mask_count++;
		}
	}
}

static void lt_comp_load(lt_loader_t* L, const rvn_json_t* list, lt_comp_t* comp) {
	const rvn_json_t* json;
	int cap, i, j;
	comp->layers = NULL;
	comp->count = 0;
	if (!list || list->type != RVN_JSON_ARRAY || list->length == 0 || L->budget <= 0) return;
	cap = (int)(list->length < (uint32_t)L->budget ? list->length : (uint32_t)L->budget);
	comp->layers = (lt_layer_t*)rvn_arena_alloc(L->arena, sizeof(lt_layer_t) * (size_t)cap);
	for (json = list->child; json && comp->count < cap; json = json->next) {
		if (json->type != RVN_JSON_OBJECT) continue;
		L->budget--;
		lt_layer_load(L, json, &comp->layers[comp->count++]);
	}
	/* parents and mattes: layers of the same composition */
	for (i = 0; i < comp->count; i++) {
		lt_layer_t* layer = &comp->layers[i];
		if (layer->has_parent)
			for (j = 0; j < comp->count; j++)
				if (j != i && comp->layers[j].index == layer->parent_index) {
					layer->parent = &comp->layers[j];
					break;
				}
		if (layer->matte_mode >= 1 && layer->matte_mode <= 4) {
			if (layer->has_matte_parent) {
				for (j = 0; j < comp->count; j++)
					if (j != i && comp->layers[j].index == layer->matte_parent) layer->matte = &comp->layers[j];
			} else if (i > 0 && comp->layers[i - 1].is_matte) {
				layer->matte = &comp->layers[i - 1];
			}
		}
	}
}

static void lt_resolve(rvn_lottie_t* lottie, lt_comp_t* comp) {
	int i, j;
	for (i = 0; i < comp->count; i++) {
		lt_layer_t* layer = &comp->layers[i];
		if (layer->type != 0 || !layer->ref_id) continue;
		for (j = 0; j < lottie->asset_count; j++)
			if (lottie->assets[j].id && strcmp(lottie->assets[j].id, layer->ref_id) == 0) {
				layer->ref = &lottie->assets[j];
				break;
			}
	}
}

rvn_lottie_t* rvn_lottie_load(const char* data, size_t size, char* error, size_t error_size) {
	rvn_json_doc_t* doc;
	const rvn_json_t* root;
	const rvn_json_t* assets;
	rvn_lottie_t* lottie;
	lt_loader_t L;
	int i;
	if (error && error_size) error[0] = '\0';
	if (!data || size == 0 || size > RVN_LOTTIE_MAX_FILE) {
		if (error && error_size) snprintf(error, error_size, "%s", !data || size == 0 ? "empty file" : "file too large");
		return NULL;
	}
	doc = rvn_json_parse(data, size, error, error_size);
	if (!doc) return NULL;
	root = doc->root;
	if (root->type != RVN_JSON_OBJECT || !rvn_json_get(root, "layers")) {
		if (error && error_size) snprintf(error, error_size, "not a Lottie animation (no layers)");
		rvn_json_free(doc);
		return NULL;
	}
	lottie = (rvn_lottie_t*)rvn_calloc(sizeof(rvn_lottie_t));
	rvn_arena_init(&lottie->arena, 65536);
	lottie->width = lt_num(rvn_json_get(root, "w"), 0.0f);
	lottie->height = lt_num(rvn_json_get(root, "h"), 0.0f);
	lottie->frame_rate = lt_num(rvn_json_get(root, "fr"), 30.0f);
	lottie->ip = lt_num(rvn_json_get(root, "ip"), 0.0f);
	lottie->op = lt_num(rvn_json_get(root, "op"), 0.0f);
	{
		const char* name = rvn_json_string(rvn_json_get(root, "nm"), "");
		lottie->name = rvn_arena_strndup(&lottie->arena, name, strlen(name) < 256 ? strlen(name) : 256);
	}
	if (!(lottie->width > 0.0f && lottie->height > 0.0f && lottie->width <= 100000.0f && lottie->height <= 100000.0f)) {
		if (error && error_size) snprintf(error, error_size, "bad size of the animation (w, h)");
		goto fail;
	}
	if (!(lottie->frame_rate > 0.0f && lottie->frame_rate <= 1000.0f)) {
		if (error && error_size) snprintf(error, error_size, "bad frame rate (fr)");
		goto fail;
	}
	if (!(lottie->op > lottie->ip) || lottie->op - lottie->ip > 1e7f) {
		if (error && error_size) snprintf(error, error_size, "bad frames (ip, op)");
		goto fail;
	}
	L.arena = &lottie->arena;
	/* (items and layers: never more than the values of the file) */
	L.budget = LT_BUDGET_ITEMS;
	L.values = LT_BUDGET_VALUES;
	assets = rvn_json_get(root, "assets");
	if (assets && assets->type == RVN_JSON_ARRAY && assets->length > 0) {
		const rvn_json_t* asset;
		int cap = (int)(assets->length < 10000 ? assets->length : 10000);
		lottie->assets = (lt_comp_t*)rvn_arena_alloc(&lottie->arena, sizeof(lt_comp_t) * (size_t)cap);
		for (asset = assets->child; asset && lottie->asset_count < cap; asset = asset->next) {
			const char* id = rvn_json_string(rvn_json_get(asset, "id"), NULL);
			const rvn_json_t* layers = rvn_json_get(asset, "layers");
			lt_comp_t* comp;
			/* (images are not drawn) */
			if (!id || !layers) continue;
			comp = &lottie->assets[lottie->asset_count++];
			comp->id = rvn_arena_strndup(&lottie->arena, id, strlen(id));
			lt_comp_load(&L, layers, comp);
		}
	}
	lt_comp_load(&L, rvn_json_get(root, "layers"), &lottie->root);
	lt_resolve(lottie, &lottie->root);
	for (i = 0; i < lottie->asset_count; i++) lt_resolve(lottie, &lottie->assets[i]);
	rvn_json_free(doc);
	return lottie;
fail:
	rvn_json_free(doc);
	rvn_lottie_free(lottie);
	return NULL;
}

void rvn_lottie_free(rvn_lottie_t* lottie) {
	if (!lottie) return;
#if defined(RAVEN_WITH_SVG)
	if (lottie->raster) nsvgDeleteRasterizer(lottie->raster);
#endif
	rvn_arena_free(&lottie->arena);
	rvn_free(lottie);
}

void rvn_lottie_info(const rvn_lottie_t* lottie, float* width, float* height, float* frame_rate, float* in_frame, float* out_frame) {
	if (width) *width = lottie ? lottie->width : 0.0f;
	if (height) *height = lottie ? lottie->height : 0.0f;
	if (frame_rate) *frame_rate = lottie ? lottie->frame_rate : 0.0f;
	if (in_frame) *in_frame = lottie ? lottie->ip : 0.0f;
	if (out_frame) *out_frame = lottie ? lottie->op : 0.0f;
}

const char* rvn_lottie_name(const rvn_lottie_t* lottie) {
	return lottie && lottie->name ? lottie->name : "";
}

/* ---------------------------------------------------------------------------
 *  Keyframes
 * ------------------------------------------------------------------------- */

static float lt_clampf(float v, float lo, float hi) {
	return v < lo ? lo : (v > hi ? hi : v);
}

float rvn_lottie_ease(float x1, float y1, float x2, float y2, float t) {
	float u, lo = 0.0f, hi = 1.0f;
	int i;
	if (!(t > 0.0f)) return 0.0f;
	if (t >= 1.0f) return 1.0f;
	x1 = lt_clampf(x1, 0.0f, 1.0f);
	x2 = lt_clampf(x2, 0.0f, 1.0f);
	if (x1 == y1 && x2 == y2) return t;
	/* u such that x(u) = t: Newton, then halving where it does not converge */
	u = t;
	for (i = 0; i < 8; i++) {
		float v = 1.0f - u;
		float x = 3.0f * v * v * u * x1 + 3.0f * v * u * u * x2 + u * u * u - t;
		float dx = 3.0f * v * v * x1 + 6.0f * v * u * (x2 - x1) + 3.0f * u * u * (1.0f - x2);
		if (fabsf(x) < 1e-6f) break;
		if (fabsf(dx) < 1e-6f) {
			i = 8;
			break;
		}
		u -= x / dx;
		if (u < 0.0f || u > 1.0f) {
			i = 8;
			break;
		}
	}
	if (i >= 8) {
		u = t;
		for (i = 0; i < 40; i++) {
			float v = 1.0f - u;
			float x = 3.0f * v * v * u * x1 + 3.0f * v * u * u * x2 + u * u * u;
			if (fabsf(x - t) < 1e-7f) break;
			if (x < t) lo = u;
			else hi = u;
			u = (lo + hi) * 0.5f;
		}
	}
	{
		float v = 1.0f - u;
		return 3.0f * v * v * u * y1 + 3.0f * v * u * u * y2 + u * u * u;
	}
}

#if defined(RAVEN_WITH_SVG)

static float lt_cubic1(float p0, float p1, float p2, float p3, float t) {
	float v = 1.0f - t;
	return v * v * v * p0 + 3.0f * v * v * t * p1 + 3.0f * v * t * t * p2 + t * t * t * p3;
}

/* The keyframe in effect at `frame`: the last one that starts at or before it (-1: before the first). */
static int lt_find(const float* times, size_t stride, int count, float frame) {
	int lo = 0, hi = count - 1;
	if (frame < *(const float*)((const char*)times)) return -1;
	while (lo < hi) {
		int mid = (lo + hi + 1) / 2;
		if (*(const float*)((const char*)times + stride * (size_t)mid) <= frame) lo = mid;
		else hi = mid - 1;
	}
	return lo;
}

/* The value of a property at a frame, into out[prop->dims]. */
static void lt_eval(const lt_prop_t* prop, float frame, float* out) {
	const lt_kf_t* kf;
	const lt_kf_t* next;
	int i, d;
	float t;
	if (prop->count == 0) {
		memcpy(out, prop->value, sizeof(float) * (size_t)prop->dims);
		return;
	}
	i = lt_find(&prop->kf[0].t, sizeof(lt_kf_t), prop->count, frame);
	if (i < 0) i = 0;
	kf = &prop->kf[i];
	/* before the first keyframe, on the last one, or held */
	if (i + 1 >= prop->count || kf->hold || frame <= kf->t) {
		memcpy(out, kf->s, sizeof(float) * (size_t)prop->dims);
		return;
	}
	next = &prop->kf[i + 1];
	if (!(next->t > kf->t)) {
		memcpy(out, kf->s, sizeof(float) * (size_t)prop->dims);
		return;
	}
	t = (frame - kf->t) / (next->t - kf->t);
	if (kf->spatial) {
		/* along the curve from s to e, at the eased share of its length */
		float lengths[25], x0 = kf->s[0], y0 = kf->s[1], target, e;
		float c1x = kf->s[0] + kf->to[0], c1y = kf->s[1] + kf->to[1], c2x = kf->e[0] + kf->ti[0], c2y = kf->e[1] + kf->ti[1];
		int k;
		e = rvn_lottie_ease(kf->ox[0], kf->oy[0], kf->ix[0], kf->iy[0], t);
		lengths[0] = 0.0f;
		for (k = 1; k <= 24; k++) {
			float u = (float)k / 24.0f;
			float x = lt_cubic1(kf->s[0], c1x, c2x, kf->e[0], u), y = lt_cubic1(kf->s[1], c1y, c2y, kf->e[1], u);
			lengths[k] = lengths[k - 1] + sqrtf((x - x0) * (x - x0) + (y - y0) * (y - y0));
			x0 = x;
			y0 = y;
		}
		target = e * lengths[24];
		for (k = 1; k < 24 && lengths[k] < target; k++) {}
		{
			float span = lengths[k] - lengths[k - 1];
			float u = ((float)(k - 1) + (span > 0.0f ? (target - lengths[k - 1]) / span : 0.0f)) / 24.0f;
			out[0] = lt_cubic1(kf->s[0], c1x, c2x, kf->e[0], u);
			out[1] = lt_cubic1(kf->s[1], c1y, c2y, kf->e[1], u);
		}
		for (d = 2; d < prop->dims; d++) out[d] = kf->s[d] + (kf->e[d] - kf->s[d]) * e;
		return;
	}
	for (d = 0; d < prop->dims; d++) {
		int h = d < kf->ease_dims ? d : kf->ease_dims - 1;
		float e;
		if (h < 0) h = 0;
		if (h > 3) h = 3;
		e = rvn_lottie_ease(kf->ox[h], kf->oy[h], kf->ix[h], kf->iy[h], t);
		out[d] = kf->s[d] + (kf->e[d] - kf->s[d]) * e;
	}
}

static float lt_eval1(const lt_prop_t* prop, float frame) {
	float out[LT_MAX_DIMS];
	if (prop->dims <= 0) return 0.0f;
	lt_eval(prop, frame, out);
	return out[0];
}

static void lt_eval2(const lt_prop_t* prop, float frame, float* x, float* y) {
	float out[LT_MAX_DIMS];
	out[1] = 0.0f;
	if (prop->dims <= 0) {
		*x = *y = 0.0f;
		return;
	}
	lt_eval(prop, frame, out);
	*x = out[0];
	*y = prop->dims > 1 ? out[1] : out[0];
}

/* A path at a frame: the keyframes' vertices interpolated one by one (same count), else held. */
static const lt_bez_t* lt_eval_path(const lt_path_prop_t* prop, float frame, lt_bez_t* scratch, rvn_arena_t* arena) {
	const lt_path_kf_t* kf;
	const lt_path_kf_t* next;
	float t, e;
	int i, k;
	if (prop->count == 0) return &prop->value;
	i = lt_find(&prop->kf[0].t, sizeof(lt_path_kf_t), prop->count, frame);
	if (i < 0) return &prop->kf[0].s;
	kf = &prop->kf[i];
	if (i + 1 >= prop->count) return &kf->s;
	next = &prop->kf[i + 1];
	if (kf->hold || !(next->t > kf->t) || kf->s.n != kf->e.n || kf->s.n == 0 || frame <= kf->t) return &kf->s;
	t = (frame - kf->t) / (next->t - kf->t);
	e = rvn_lottie_ease(kf->ox, kf->oy, kf->ix, kf->iy, t);
	scratch->n = kf->s.n;
	scratch->closed = kf->s.closed;
	scratch->v = (float*)rvn_arena_alloc(arena, sizeof(float) * 6 * (size_t)kf->s.n);
	for (k = 0; k < kf->s.n * 6; k++) scratch->v[k] = kf->s.v[k] + (kf->e.v[k] - kf->s.v[k]) * e;
	return scratch;
}

/* ---------------------------------------------------------------------------
 *  Matrices: x' = m0 x + m2 y + m4, y' = m1 x + m3 y + m5 (as nanosvg)
 * ------------------------------------------------------------------------- */

static void lt_mat_identity(float* m) {
	m[0] = 1.0f;
	m[1] = 0.0f;
	m[2] = 0.0f;
	m[3] = 1.0f;
	m[4] = 0.0f;
	m[5] = 0.0f;
}

/* out = a b (b first) */
static void lt_mat_mul(float* out, const float* a, const float* b) {
	float r[6];
	r[0] = a[0] * b[0] + a[2] * b[1];
	r[1] = a[1] * b[0] + a[3] * b[1];
	r[2] = a[0] * b[2] + a[2] * b[3];
	r[3] = a[1] * b[2] + a[3] * b[3];
	r[4] = a[0] * b[4] + a[2] * b[5] + a[4];
	r[5] = a[1] * b[4] + a[3] * b[5] + a[5];
	memcpy(out, r, sizeof(r));
}

static int lt_mat_invert(float* out, const float* m) {
	double det = (double)m[0] * m[3] - (double)m[2] * m[1], inv;
	float r[6];
	if (!(fabs(det) > 1e-12) || det != det) return R_FALSE;
	inv = 1.0 / det;
	r[0] = (float)(m[3] * inv);
	r[1] = (float)(-m[1] * inv);
	r[2] = (float)(-m[2] * inv);
	r[3] = (float)(m[0] * inv);
	r[4] = (float)(((double)m[2] * m[5] - (double)m[3] * m[4]) * inv);
	r[5] = (float)(((double)m[1] * m[4] - (double)m[0] * m[5]) * inv);
	memcpy(out, r, sizeof(r));
	return R_TRUE;
}

static void lt_mat_rotate(float* m, float degrees) {
	float a = degrees * LT_PI / 180.0f, c = cosf(a), s = sinf(a), r[6];
	r[0] = c;
	r[1] = s;
	r[2] = -s;
	r[3] = c;
	r[4] = 0.0f;
	r[5] = 0.0f;
	lt_mat_mul(m, r, m);
}

static void lt_mat_then(float* m, float a, float b, float c, float d, float e, float f) {
	float r[6];
	r[0] = a;
	r[1] = b;
	r[2] = c;
	r[3] = d;
	r[4] = e;
	r[5] = f;
	lt_mat_mul(m, r, m);
}

/* How much the matrix scales lengths (a stroke's width). */
static float lt_mat_scale(const float* m) {
	return sqrtf(fabsf(m[0] * m[3] - m[1] * m[2]));
}

/* The matrix of a transform at a frame (anchor, scale, skew, rotation, position) and its opacity (0..1). */
static void lt_transform_eval(const lt_transform_t* tr, float frame, float* m, float* opacity) {
	float ax, ay, px, py, sx, sy, rotation, skew;
	lt_eval2(&tr->anchor, frame, &ax, &ay);
	if (tr->split) {
		px = lt_eval1(&tr->px, frame);
		py = lt_eval1(&tr->py, frame);
	} else {
		lt_eval2(&tr->position, frame, &px, &py);
	}
	lt_eval2(&tr->scale, frame, &sx, &sy);
	rotation = lt_eval1(&tr->rotation, frame);
	skew = lt_eval1(&tr->skew, frame);
	lt_mat_identity(m);
	m[4] = -ax;
	m[5] = -ay;
	lt_mat_then(m, sx / 100.0f, 0.0f, 0.0f, sy / 100.0f, 0.0f, 0.0f);
	if (skew != 0.0f) {
		float axis = lt_eval1(&tr->skew_axis, frame);
		lt_mat_rotate(m, axis);
		lt_mat_then(m, 1.0f, 0.0f, -tanf(lt_clampf(skew, -85.0f, 85.0f) * LT_PI / 180.0f), 1.0f, 0.0f, 0.0f);
		lt_mat_rotate(m, -axis);
	}
	lt_mat_rotate(m, rotation);
	m[4] += px;
	m[5] += py;
	if (opacity) *opacity = lt_clampf(lt_eval1(&tr->opacity, frame) / 100.0f, 0.0f, 1.0f);
}

/* ---------------------------------------------------------------------------
 *  Drawing
 * ------------------------------------------------------------------------- */

/* A path placed in pixels: a first point then 3 per cubic segment (as NSVGpath). */
typedef struct lt_path_t {
	float* pts;
	int npts;
	int closed;
} lt_path_t;

typedef struct lt_geo_t {
	lt_path_t* items;
	int count, cap;
} lt_geo_t;

typedef struct lt_ops_t {
	NSVGshape** items;
	int count, cap;
} lt_ops_t;

typedef struct lt_canvas_t {
	/* premultiplied pixels; NULL while nothing was laid in them */
	uint8_t* px;
	/* shapes not drawn yet, from the bottom one */
	NSVGshape* head;
	NSVGshape* tail;
} lt_canvas_t;

typedef struct lt_ctx_t {
	rvn_lottie_t* lottie;
	rvn_arena_t arena;
	int width, height;
	uint8_t* scratch;
	long steps, layers, shapes, points;
	/* pixels that the layers drawn apart may still cost; segments the rasterizer may still be given */
	long isolated, edges;
	/* how far outside the picture a point may be (farther: brought nearer; what is that far is not seen) */
	float reach;
	int isolation;
	/* the path being built, in the units of its shape */
	float* build;
	int build_count, build_cap;
} lt_ctx_t;

static void* lt_alloc(lt_ctx_t* ctx, size_t size) {
	return rvn_arena_alloc(&ctx->arena, size);
}

static int lt_budget(lt_ctx_t* ctx) {
	return ctx->steps > 0 && ctx->shapes > 0 && ctx->points > 0 && ctx->edges > 0;
}

/* ---- building a path (points x, y; a first point then 3 per segment) ---- */

static void lt_build_put(lt_ctx_t* ctx, float x, float y) {
	if (ctx->build_count + 2 > ctx->build_cap) {
		int cap = ctx->build_cap ? ctx->build_cap * 2 : 256;
		ctx->build = (float*)rvn_realloc(ctx->build, sizeof(float) * (size_t)cap);
		ctx->build_cap = cap;
	}
	ctx->build[ctx->build_count++] = x;
	ctx->build[ctx->build_count++] = y;
}

static void lt_build_cubic(lt_ctx_t* ctx, float x1, float y1, float x2, float y2, float x3, float y3) {
	lt_build_put(ctx, x1, y1);
	lt_build_put(ctx, x2, y2);
	lt_build_put(ctx, x3, y3);
}

static void lt_build_line(lt_ctx_t* ctx, float x, float y) {
	float x0 = ctx->build[ctx->build_count - 2], y0 = ctx->build[ctx->build_count - 1];
	lt_build_cubic(ctx, x0 + (x - x0) / 3.0f, y0 + (y - y0) / 3.0f, x0 + (x - x0) * 2.0f / 3.0f, y0 + (y - y0) * 2.0f / 3.0f, x, y);
}

/* Places the path built in pixels by `m` and adds it to `geo` (drawn the other way round when asked). */
static void lt_build_commit(lt_ctx_t* ctx, lt_geo_t* geo, const float* m, int closed, int reversed) {
	int n = ctx->build_count / 2, i;
	lt_path_t* path;
	float* pts;
	if (n < 2 || ctx->points < n) {
		ctx->build_count = 0;
		return;
	}
	ctx->points -= n;
	pts = (float*)lt_alloc(ctx, sizeof(float) * 2 * (size_t)n);
	for (i = 0; i < n; i++) {
		int from = reversed ? n - 1 - i : i;
		float x = ctx->build[from * 2], y = ctx->build[from * 2 + 1];
		float px = m[0] * x + m[2] * y + m[4], py = m[1] * x + m[3] * y + m[5];
		/* (not a number: the path is dropped; far away: brought nearer) */
		if (!(px == px) || !(py == py)) {
			ctx->build_count = 0;
			return;
		}
		pts[i * 2] = lt_clampf(px, -ctx->reach, ctx->reach + (float)ctx->width);
		pts[i * 2 + 1] = lt_clampf(py, -ctx->reach, ctx->reach + (float)ctx->height);
	}
	ctx->build_count = 0;
	if (geo->count + 1 > geo->cap) {
		int cap = geo->cap ? geo->cap * 2 : 8;
		lt_path_t* items = (lt_path_t*)lt_alloc(ctx, sizeof(lt_path_t) * (size_t)cap);
		if (geo->count) memcpy(items, geo->items, sizeof(lt_path_t) * (size_t)geo->count);
		geo->items = items;
		geo->cap = cap;
	}
	path = &geo->items[geo->count++];
	path->pts = pts;
	path->npts = n;
	path->closed = closed;
}

static void lt_geo_add(lt_ctx_t* ctx, lt_geo_t* geo, const lt_path_t* path) {
	if (geo->count + 1 > geo->cap) {
		int cap = geo->cap ? geo->cap * 2 : 8;
		lt_path_t* items = (lt_path_t*)lt_alloc(ctx, sizeof(lt_path_t) * (size_t)cap);
		if (geo->count) memcpy(items, geo->items, sizeof(lt_path_t) * (size_t)geo->count);
		geo->items = items;
		geo->cap = cap;
	}
	geo->items[geo->count++] = *path;
}

static void lt_shape_rect(lt_ctx_t* ctx, const lt_item_t* item, float frame) {
	float px, py, w, h, r, L, R, T, B;
	lt_eval2(&item->p, frame, &px, &py);
	lt_eval2(&item->s, frame, &w, &h);
	r = lt_eval1(&item->r, frame);
	w = fabsf(w);
	h = fabsf(h);
	r = lt_clampf(r, 0.0f, (w < h ? w : h) * 0.5f);
	L = px - w * 0.5f;
	R = px + w * 0.5f;
	T = py - h * 0.5f;
	B = py + h * 0.5f;
	if (r <= 0.0f) {
		lt_build_put(ctx, R, T);
		lt_build_line(ctx, R, B);
		lt_build_line(ctx, L, B);
		lt_build_line(ctx, L, T);
		lt_build_line(ctx, R, T);
	} else {
		float c = r * (1.0f - LT_KAPPA);
		lt_build_put(ctx, R, T + r);
		lt_build_line(ctx, R, B - r);
		lt_build_cubic(ctx, R, B - c, R - c, B, R - r, B);
		lt_build_line(ctx, L + r, B);
		lt_build_cubic(ctx, L + c, B, L, B - c, L, B - r);
		lt_build_line(ctx, L, T + r);
		lt_build_cubic(ctx, L, T + c, L + c, T, L + r, T);
		lt_build_line(ctx, R - r, T);
		lt_build_cubic(ctx, R - c, T, R, T + c, R, T + r);
	}
}

static void lt_shape_ellipse(lt_ctx_t* ctx, const lt_item_t* item, float frame) {
	float cx, cy, rx, ry, kx, ky;
	lt_eval2(&item->p, frame, &cx, &cy);
	lt_eval2(&item->s, frame, &rx, &ry);
	rx = fabsf(rx) * 0.5f;
	ry = fabsf(ry) * 0.5f;
	kx = rx * LT_KAPPA;
	ky = ry * LT_KAPPA;
	lt_build_put(ctx, cx, cy - ry);
	lt_build_cubic(ctx, cx + kx, cy - ry, cx + rx, cy - ky, cx + rx, cy);
	lt_build_cubic(ctx, cx + rx, cy + ky, cx + kx, cy + ry, cx, cy + ry);
	lt_build_cubic(ctx, cx - kx, cy + ry, cx - rx, cy + ky, cx - rx, cy);
	lt_build_cubic(ctx, cx - rx, cy - ky, cx - kx, cy - ry, cx, cy - ry);
}

static void lt_shape_star(lt_ctx_t* ctx, const lt_item_t* item, float frame) {
	float cx, cy, rotation = lt_eval1(&item->r, frame), outer = lt_eval1(&item->b, frame), inner = lt_eval1(&item->a, frame);
	float points = lt_eval1(&item->n, frame), angle;
	int n, i, star = item->star_kind != 2, vertices;
	lt_eval2(&item->p, frame, &cx, &cy);
	n = (int)lt_clampf(floorf(points + 0.5f), 0.0f, (float)LT_MAX_STAR_POINTS);
	if (n < 2) return;
	vertices = star ? n * 2 : n;
	angle = (rotation - 90.0f) * LT_PI / 180.0f;
	for (i = 0; i <= vertices; i++) {
		float radius = star && (i & 1) ? inner : outer;
		float a = angle + (float)i * 2.0f * LT_PI / (float)vertices;
		float x = cx + radius * cosf(a), y = cy + radius * sinf(a);
		if (i == 0) lt_build_put(ctx, x, y);
		else lt_build_line(ctx, x, y);
	}
}

static void lt_shape_path(lt_ctx_t* ctx, const lt_bez_t* bez) {
	int k, n = bez->n;
	if (n < 1 || !bez->v) return;
	lt_build_put(ctx, bez->v[0], bez->v[1]);
	for (k = 0; k + 1 < n + (bez->closed ? 1 : 0); k++) {
		const float* a = bez->v + k * 6;
		const float* b = bez->v + ((k + 1) % n) * 6;
		lt_build_cubic(ctx, a[0] + a[4], a[1] + a[5], b[0] + b[2], b[1] + b[3], b[0], b[1]);
	}
}

/* ---- trim paths ---- */

#define LT_SAMPLES 16

/* Lengths of each segment of a path, sampled; cumulative[k * (LT_SAMPLES + 1) + j]. */
static float* lt_measure(lt_ctx_t* ctx, const lt_path_t* path, float* total) {
	int segments = (path->npts - 1) / 3, k, j;
	float* table = (float*)lt_alloc(ctx, sizeof(float) * (size_t)(segments * (LT_SAMPLES + 1) + 1));
	float sum = 0.0f;
	for (k = 0; k < segments; k++) {
		const float* p = path->pts + k * 6;
		float x0 = p[0], y0 = p[1];
		table[k * (LT_SAMPLES + 1)] = sum;
		for (j = 1; j <= LT_SAMPLES; j++) {
			float u = (float)j / (float)LT_SAMPLES;
			float x = lt_cubic1(p[0], p[2], p[4], p[6], u), y = lt_cubic1(p[1], p[3], p[5], p[7], u);
			sum += sqrtf((x - x0) * (x - x0) + (y - y0) * (y - y0));
			table[k * (LT_SAMPLES + 1) + j] = sum;
			x0 = x;
			y0 = y;
		}
	}
	*total = sum;
	return table;
}

/* The parameter of segment k at the length `at` (within it). */
static float lt_param(const float* table, int k, float at) {
	const float* row = table + k * (LT_SAMPLES + 1);
	int j;
	for (j = 1; j < LT_SAMPLES && row[j] < at; j++) {}
	{
		float span = row[j] - row[j - 1];
		float f = span > 0.0f ? (at - row[j - 1]) / span : 0.0f;
		return ((float)(j - 1) + lt_clampf(f, 0.0f, 1.0f)) / (float)LT_SAMPLES;
	}
}

/* The part of a cubic between t0 and t1 (de Casteljau). */
static void lt_cubic_part(const float* p, float t0, float t1, float* out) {
	float a[8], b[8];
	int i;
	memcpy(a, p, sizeof(a));
	/* split at t1: keep the left */
	if (t1 < 1.0f) {
		float x01 = a[0] + (a[2] - a[0]) * t1, y01 = a[1] + (a[3] - a[1]) * t1;
		float x12 = a[2] + (a[4] - a[2]) * t1, y12 = a[3] + (a[5] - a[3]) * t1;
		float x23 = a[4] + (a[6] - a[4]) * t1, y23 = a[5] + (a[7] - a[5]) * t1;
		float xa = x01 + (x12 - x01) * t1, ya = y01 + (y12 - y01) * t1;
		float xb = x12 + (x23 - x12) * t1, yb = y12 + (y23 - y12) * t1;
		b[0] = a[0];
		b[1] = a[1];
		b[2] = x01;
		b[3] = y01;
		b[4] = xa;
		b[5] = ya;
		b[6] = xa + (xb - xa) * t1;
		b[7] = ya + (yb - ya) * t1;
		memcpy(a, b, sizeof(a));
		t0 = t1 > 0.0f ? t0 / t1 : 0.0f;
	}
	/* split at t0: keep the right */
	if (t0 > 0.0f) {
		float x01 = a[0] + (a[2] - a[0]) * t0, y01 = a[1] + (a[3] - a[1]) * t0;
		float x12 = a[2] + (a[4] - a[2]) * t0, y12 = a[3] + (a[5] - a[3]) * t0;
		float x23 = a[4] + (a[6] - a[4]) * t0, y23 = a[5] + (a[7] - a[5]) * t0;
		float xa = x01 + (x12 - x01) * t0, ya = y01 + (y12 - y01) * t0;
		float xb = x12 + (x23 - x12) * t0, yb = y12 + (y23 - y12) * t0;
		b[0] = xa + (xb - xa) * t0;
		b[1] = ya + (yb - ya) * t0;
		b[2] = xb;
		b[3] = yb;
		b[4] = x23;
		b[5] = y23;
		b[6] = a[6];
		b[7] = a[7];
		memcpy(a, b, sizeof(a));
	}
	for (i = 0; i < 8; i++) out[i] = a[i];
}

/* Appends to the path being built the part of `path` between the lengths a and b. */
static void lt_trim_part(lt_ctx_t* ctx, const lt_path_t* path, const float* table, float a, float b) {
	int segments = (path->npts - 1) / 3, k;
	for (k = 0; k < segments; k++) {
		float s0 = table[k * (LT_SAMPLES + 1)], s1 = table[k * (LT_SAMPLES + 1) + LT_SAMPLES];
		float from = a > s0 ? a : s0, to = b < s1 ? b : s1, part[8];
		if (to < from || (to == from && s1 > s0)) continue;
		lt_cubic_part(path->pts + k * 6, from > s0 ? lt_param(table, k, from) : 0.0f, to < s1 ? lt_param(table, k, to) : 1.0f, part);
		if (ctx->build_count == 0) lt_build_put(ctx, part[0], part[1]);
		lt_build_cubic(ctx, part[2], part[3], part[4], part[5], part[6], part[7]);
	}
}

/* Cuts the paths of `count` sets: each path apart (mode 1), or all of them one after the other as one (mode 2). */
static void lt_trim(lt_ctx_t* ctx, lt_geo_t* sets, int count, const lt_item_t* item, float frame) {
	float s = lt_clampf(lt_eval1(&item->a, frame) / 100.0f, 0.0f, 1.0f);
	float e = lt_clampf(lt_eval1(&item->b, frame) / 100.0f, 0.0f, 1.0f);
	float o = fmodf(lt_eval1(&item->c, frame), 360.0f) / 360.0f;
	float ranges[4], identity[6], length, total = 0.0f, base = 0.0f;
	int nranges, i, k, j;
	if (s > e) {
		float t = s;
		s = e;
		e = t;
	}
	length = e - s;
	if (length >= 1.0f - 1e-5f) return;
	if (length <= 1e-5f) {
		for (j = 0; j < count; j++) sets[j].count = 0;
		return;
	}
	/* moved by the offset, from [0, 1): past 1 it goes on from the start */
	s += o;
	s -= floorf(s);
	e = s + length;
	ranges[0] = s;
	if (e <= 1.0f) {
		ranges[1] = e;
		nranges = 1;
	} else {
		ranges[1] = 1.0f;
		ranges[2] = 0.0f;
		ranges[3] = e - 1.0f;
		nranges = 2;
	}
	lt_mat_identity(identity);
	ctx->build_count = 0;
	if (item->mode == 2)
		for (j = 0; j < count; j++)
			for (k = 0; k < sets[j].count; k++) {
				float l;
				lt_measure(ctx, &sets[j].items[k], &l);
				total += l;
			}
	for (j = 0; j < count; j++) {
		lt_geo_t out;
		memset(&out, 0, sizeof(out));
		for (k = 0; k < sets[j].count; k++) {
			const lt_path_t* path = &sets[j].items[k];
			float l;
			float* table = lt_measure(ctx, path, &l);
			if (item->mode == 2) {
				/* the share of the whole that falls on this path */
				for (i = 0; i < nranges; i++) {
					float a = ranges[i * 2] * total - base, b = ranges[i * 2 + 1] * total - base;
					if (b <= 0.0f || a >= l) continue;
					lt_trim_part(ctx, path, table, a > 0.0f ? a : 0.0f, b < l ? b : l);
					lt_build_commit(ctx, &out, identity, R_FALSE, R_FALSE);
				}
				base += l;
				continue;
			}
			if (!(l > 0.0f)) continue;
			if (nranges == 2 && path->closed) {
				/* across the start of a closed path: one piece */
				lt_trim_part(ctx, path, table, ranges[0] * l, l);
				lt_trim_part(ctx, path, table, 0.0f, ranges[3] * l);
				lt_build_commit(ctx, &out, identity, R_FALSE, R_FALSE);
				continue;
			}
			for (i = 0; i < nranges; i++) {
				lt_trim_part(ctx, path, table, ranges[i * 2] * l, ranges[i * 2 + 1] * l);
				lt_build_commit(ctx, &out, identity, R_FALSE, R_FALSE);
			}
		}
		sets[j] = out;
	}
}

/* ---- paints ---- */

/*
 * About how many segments nanosvg cuts the paths into (Wang's bound for its
 * tolerance of a quarter of a pixel, at most 1024 per curve, as it does),
 * twice for a stroke (its two sides).
 */
static long lt_edges(const lt_geo_t* geo, int stroke) {
	long edges = 0;
	int k, j;
	for (k = 0; k < geo->count; k++) {
		const float* p = geo->items[k].pts;
		for (j = 0; j + 3 < geo->items[k].npts; j += 3, p += 6) {
			float ax = fabsf(p[0] - 2.0f * p[2] + p[4]) + fabsf(p[2] - 2.0f * p[4] + p[6]);
			float ay = fabsf(p[1] - 2.0f * p[3] + p[5]) + fabsf(p[3] - 2.0f * p[5] + p[7]);
			float n = sqrtf(3.0f * (ax + ay));
			edges += 2 + (n < 1024.0f ? (long)n : 1024L);
		}
		edges += 2;
	}
	return stroke ? edges * 2 + 16 : edges;
}

static NSVGshape* lt_shape_new(lt_ctx_t* ctx, const lt_geo_t* geo, float opacity, int stroke) {
	NSVGshape* shape;
	NSVGpath* last = NULL;
	long edges;
	int k;
	if (geo->count == 0 || !(opacity > 0.0f) || ctx->shapes <= 0) return NULL;
	/* (past the budget of the frame, the shapes left are not drawn) */
	edges = lt_edges(geo, stroke);
	if (edges > ctx->edges) {
		ctx->edges = 0;
		return NULL;
	}
	ctx->edges -= edges;
	ctx->shapes--;
	shape = (NSVGshape*)lt_alloc(ctx, sizeof(NSVGshape));
	memset(shape, 0, sizeof(*shape));
	shape->opacity = lt_clampf(opacity, 0.0f, 1.0f);
	shape->flags = NSVG_FLAGS_VISIBLE;
	shape->miterLimit = 4.0f;
	shape->fill.type = NSVG_PAINT_NONE;
	shape->stroke.type = NSVG_PAINT_NONE;
	for (k = 0; k < geo->count; k++) {
		NSVGpath* path = (NSVGpath*)lt_alloc(ctx, sizeof(NSVGpath));
		memset(path, 0, sizeof(*path));
		path->pts = geo->items[k].pts;
		path->npts = geo->items[k].npts;
		path->closed = (char)geo->items[k].closed;
		if (last) last->next = path;
		else shape->paths = path;
		last = path;
	}
	return shape;
}

static unsigned int lt_rgba(float r, float g, float b, float a) {
	unsigned int ri = (unsigned int)(lt_clampf(r, 0.0f, 1.0f) * 255.0f + 0.5f);
	unsigned int gi = (unsigned int)(lt_clampf(g, 0.0f, 1.0f) * 255.0f + 0.5f);
	unsigned int bi = (unsigned int)(lt_clampf(b, 0.0f, 1.0f) * 255.0f + 0.5f);
	unsigned int ai = (unsigned int)(lt_clampf(a, 0.0f, 1.0f) * 255.0f + 0.5f);
	return ri | (gi << 8) | (bi << 16) | (ai << 24);
}

/* A color of the file: 0..1, or 0..255 in old files. */
static void lt_color(const lt_prop_t* prop, float frame, float* rgba) {
	float v[LT_MAX_DIMS];
	int i;
	lt_eval(prop, frame, v);
	if (prop->dims < 4) v[3] = 1.0f;
	if (prop->dims < 3) v[1] = v[2] = v[0];
	if (v[0] > 1.0f || v[1] > 1.0f || v[2] > 1.0f)
		for (i = 0; i < 3; i++) v[i] /= 255.0f;
	for (i = 0; i < 4; i++) rgba[i] = lt_clampf(v[i], 0.0f, 1.0f);
}

/* The stops of a gradient: its color stops, with the alpha of its opacity stops at each offset of either. */
static NSVGgradient* lt_gradient(lt_ctx_t* ctx, const lt_item_t* item, float frame, const float* m) {
	float v[LT_MAX_DIMS], offsets[LT_MAX_STOPS * 2], sx, sy, ex, ey, g[6];
	int colors = item->stops, alphas, count = 0, i, j;
	NSVGgradient* gradient;
	if (colors <= 0 || item->g.dims < colors * 4) return NULL;
	lt_eval(&item->g, frame, v);
	alphas = (item->g.dims - colors * 4) / 2;
	if (alphas > LT_MAX_STOPS) alphas = LT_MAX_STOPS;
	for (i = 0; i < colors; i++) offsets[count++] = lt_clampf(v[i * 4], 0.0f, 1.0f);
	for (i = 0; i < alphas; i++) offsets[count++] = lt_clampf(v[colors * 4 + i * 2], 0.0f, 1.0f);
	/* in order, once each */
	for (i = 1; i < count; i++) {
		float t = offsets[i];
		for (j = i; j > 0 && offsets[j - 1] > t; j--) offsets[j] = offsets[j - 1];
		offsets[j] = t;
	}
	for (i = 1, j = 1; i < count; i++)
		if (offsets[i] - offsets[j - 1] > 1e-5f) offsets[j++] = offsets[i];
	count = count > 0 ? j : 0;
	gradient = (NSVGgradient*)lt_alloc(ctx, sizeof(NSVGgradient) + sizeof(NSVGgradientStop) * (size_t)count);
	memset(gradient, 0, sizeof(NSVGgradient));
	gradient->nstops = count;
	gradient->spread = NSVG_SPREAD_PAD;
	for (i = 0; i < count; i++) {
		float at = offsets[i], rgb[3], alpha = 1.0f;
		int c;
		/* the color at this offset */
		for (c = 0; c + 1 < colors && v[(c + 1) * 4] < at; c++) {}
		if (c + 1 < colors && at >= v[c * 4]) {
			float span = v[(c + 1) * 4] - v[c * 4], f = span > 0.0f ? (at - v[c * 4]) / span : 0.0f;
			for (j = 0; j < 3; j++) rgb[j] = v[c * 4 + 1 + j] + (v[(c + 1) * 4 + 1 + j] - v[c * 4 + 1 + j]) * lt_clampf(f, 0.0f, 1.0f);
		} else {
			for (j = 0; j < 3; j++) rgb[j] = v[c * 4 + 1 + j];
		}
		if (alphas > 0) {
			const float* a = v + colors * 4;
			for (c = 0; c + 1 < alphas && a[(c + 1) * 2] < at; c++) {}
			if (c + 1 < alphas && at >= a[c * 2]) {
				float span = a[(c + 1) * 2] - a[c * 2], f = span > 0.0f ? (at - a[c * 2]) / span : 0.0f;
				alpha = a[c * 2 + 1] + (a[(c + 1) * 2 + 1] - a[c * 2 + 1]) * lt_clampf(f, 0.0f, 1.0f);
			} else {
				alpha = a[c * 2 + 1];
			}
		}
		gradient->stops[i].offset = at;
		gradient->stops[i].color = lt_rgba(rgb[0], rgb[1], rgb[2], alpha);
	}
	/* from the gradient's square (linear: along y from 0 to 1; radial: the unit circle) to pixels, then back */
	lt_eval2(&item->a, frame, &sx, &sy);
	lt_eval2(&item->b, frame, &ex, &ey);
	if (item->gradient_kind == 2) {
		float r = sqrtf((ex - sx) * (ex - sx) + (ey - sy) * (ey - sy));
		g[0] = r;
		g[1] = 0.0f;
		g[2] = 0.0f;
		g[3] = r;
	} else {
		float dx = ex - sx, dy = ey - sy;
		g[0] = dy;
		g[1] = -dx;
		g[2] = dx;
		g[3] = dy;
	}
	g[4] = sx;
	g[5] = sy;
	lt_mat_mul(g, m, g);
	if (!lt_mat_invert(gradient->xform, g)) {
		/* (a gradient of no length: its last color) */
		for (i = 0; i < count; i++) gradient->stops[i].color = gradient->stops[count - 1].color;
		lt_mat_identity(gradient->xform);
	}
	return gradient;
}

static NSVGshape* lt_paint(lt_ctx_t* ctx, const lt_geo_t* geo, const lt_item_t* item, float frame, const float* m, float opacity) {
	int stroke = item->type == LT_STROKE || item->type == LT_GRADIENT_STROKE;
	int gradient = item->type == LT_GRADIENT_FILL || item->type == LT_GRADIENT_STROKE;
	float alpha = opacity * lt_clampf(lt_eval1(&item->o, frame) / 100.0f, 0.0f, 1.0f), rgba[4] = { 0.0f, 0.0f, 0.0f, 1.0f };
	float scale = lt_mat_scale(m), width = 0.0f;
	NSVGpaint paint;
	NSVGshape* shape;
	memset(&paint, 0, sizeof(paint));
	if (stroke) {
		width = lt_eval1(&item->w, frame) * scale;
		if (!(width > 0.0f)) return NULL;
	}
	if (gradient) {
		NSVGgradient* g = lt_gradient(ctx, item, frame, m);
		if (!g) return NULL;
		paint.type = item->gradient_kind == 2 ? NSVG_PAINT_RADIAL_GRADIENT : NSVG_PAINT_LINEAR_GRADIENT;
		paint.gradient = g;
	} else {
		lt_color(&item->c, frame, rgba);
		paint.type = NSVG_PAINT_COLOR;
		paint.color = lt_rgba(rgba[0], rgba[1], rgba[2], 1.0f);
		alpha *= rgba[3];
	}
	shape = lt_shape_new(ctx, geo, alpha, stroke);
	if (!shape) return NULL;
	if (stroke) {
		float period = 0.0f;
		int i;
		shape->stroke = paint;
		shape->paintOrder = (unsigned char)(NSVG_PAINT_STROKE | (NSVG_PAINT_MARKERS << 2) | (NSVG_PAINT_MARKERS << 4));
		shape->strokeWidth = width < LT_MAX_STROKE ? width : LT_MAX_STROKE;
		shape->strokeLineCap = (char)(item->cap == 1 ? NSVG_CAP_BUTT : item->cap == 3 ? NSVG_CAP_SQUARE : NSVG_CAP_ROUND);
		shape->strokeLineJoin = (char)(item->join == 1 ? NSVG_JOIN_MITER : item->join == 3 ? NSVG_JOIN_BEVEL : NSVG_JOIN_ROUND);
		shape->miterLimit = item->miter > 1.0f && item->miter < 1000.0f ? item->miter : 4.0f;
		for (i = 0; i < item->dash_count; i++) {
			float length = lt_eval1(&item->dash[i], frame) * scale;
			shape->strokeDashArray[i] = length > 0.0f ? length : 0.0f;
			period += shape->strokeDashArray[i];
		}
		shape->strokeDashCount = (char)item->dash_count;
		if (item->has_dash_offset) shape->strokeDashOffset = lt_eval1(&item->dash_offset, frame) * scale;
		/* dashes much smaller than a pixel, or too many along the path, are drawn as a line */
		if (item->dash_count > 0) {
			float extent = 0.0f;
			const NSVGpath* path;
			for (path = shape->paths; path; path = path->next)
				for (i = 1; i < path->npts; i++)
					extent += fabsf(path->pts[i * 2] - path->pts[i * 2 - 2]) + fabsf(path->pts[i * 2 + 1] - path->pts[i * 2 - 1]);
			if (!(period > 0.25f) || extent / period > 100000.0f || !(shape->strokeDashOffset == shape->strokeDashOffset)) shape->strokeDashCount = 0;
			else if ((long)(extent / period) * 8 > ctx->edges) shape->strokeDashCount = 0;
			else ctx->edges -= (long)(extent / period) * 8;
		}
	} else {
		shape->fill = paint;
		shape->paintOrder = (unsigned char)(NSVG_PAINT_FILL | (NSVG_PAINT_MARKERS << 2) | (NSVG_PAINT_MARKERS << 4));
		shape->fillRule = (char)(item->fill_rule == 2 ? NSVG_FILLRULE_EVENODD : NSVG_FILLRULE_NONZERO);
	}
	return shape;
}

static void lt_ops_push(lt_ctx_t* ctx, lt_ops_t* ops, NSVGshape* shape) {
	if (!shape) return;
	if (ops->count + 1 > ops->cap) {
		int cap = ops->cap ? ops->cap * 2 : 16;
		NSVGshape** items = (NSVGshape**)lt_alloc(ctx, sizeof(NSVGshape*) * (size_t)cap);
		if (ops->count) memcpy(items, ops->items, sizeof(NSVGshape*) * (size_t)ops->count);
		ops->items = items;
		ops->cap = cap;
	}
	ops->items[ops->count++] = shape;
}

/*
 * The shapes of a layer, gathered before they are painted. As in After
 * Effects (and lottie-web), a trim cuts every path above it in its group,
 * those of the groups above it included, wherever the fills and strokes
 * are; a fill or a stroke paints every path above it in its group, as cut by
 * all the trims that apply to them. So the paths are gathered first (each
 * shape gives a set of paths), the trims cut their sets, then the paints are
 * made. The sets that a trim or a paint at a place of a group applies to
 * are those given by the items above it in the group: a run [from, to).
 */
typedef struct lt_use_t {
	const lt_item_t* item;
	int from, to;
	float m[6];
	float opacity;
} lt_use_t;

typedef struct lt_scene_t {
	lt_geo_t* sets;
	int set_count, set_cap;
	lt_use_t* trims;
	int trim_count, trim_cap;
	lt_use_t* paints;
	int paint_count, paint_cap;
} lt_scene_t;

static lt_use_t* lt_use_push(lt_ctx_t* ctx, lt_use_t** list, int* count, int* cap) {
	if (*count + 1 > *cap) {
		int grown = *cap ? *cap * 2 : 16;
		lt_use_t* items = (lt_use_t*)lt_alloc(ctx, sizeof(lt_use_t) * (size_t)grown);
		if (*count) memcpy(items, *list, sizeof(lt_use_t) * (size_t)*count);
		*list = items;
		*cap = grown;
	}
	return &(*list)[(*count)++];
}

static lt_geo_t* lt_set_push(lt_ctx_t* ctx, lt_scene_t* scene) {
	if (scene->set_count + 1 > scene->set_cap) {
		int grown = scene->set_cap ? scene->set_cap * 2 : 16;
		lt_geo_t* items = (lt_geo_t*)lt_alloc(ctx, sizeof(lt_geo_t) * (size_t)grown);
		if (scene->set_count) memcpy(items, scene->sets, sizeof(lt_geo_t) * (size_t)scene->set_count);
		scene->sets = items;
		scene->set_cap = grown;
	}
	memset(&scene->sets[scene->set_count], 0, sizeof(lt_geo_t));
	return &scene->sets[scene->set_count++];
}

/* The matrix of one step of a repeater: turned and scaled around its anchor, then moved. */
static void lt_repeater_step(const lt_transform_t* tr, float frame, float* m) {
	float ax, ay, px, py, sx, sy, rotation = lt_eval1(&tr->rotation, frame);
	lt_eval2(&tr->anchor, frame, &ax, &ay);
	lt_eval2(&tr->position, frame, &px, &py);
	lt_eval2(&tr->scale, frame, &sx, &sy);
	lt_mat_identity(m);
	m[4] = -ax;
	m[5] = -ay;
	lt_mat_rotate(m, rotation);
	lt_mat_then(m, sx / 100.0f, 0.0f, 0.0f, sy / 100.0f, 0.0f, 0.0f);
	m[4] += ax + px;
	m[5] += ay + py;
}

/* Gathers the items [0, end) of a list: their sets of paths, trims and paints (the first paint is the top one). */
static void lt_gather(lt_ctx_t* ctx, lt_scene_t* scene, const lt_item_t* items, int end, const float* m, float opacity, float frame, int depth) {
	int start = scene->set_count, paints = scene->paint_count, trims = scene->trim_count, i;
	if (depth > LT_MAX_GROUP_DEPTH * 2) return;
	for (i = 0; i < end && lt_budget(ctx); i++) {
		const lt_item_t* item = &items[i];
		ctx->steps--;
		switch (item->type) {
			case LT_GROUP: {
				float gm[6], go = 1.0f;
				if (item->tr) {
					float local[6];
					lt_transform_eval(item->tr, frame, local, &go);
					lt_mat_mul(gm, m, local);
				} else {
					memcpy(gm, m, sizeof(gm));
				}
				lt_gather(ctx, scene, item->items, item->count, gm, opacity * go, frame, depth + 1);
				break;
			}
			case LT_RECT:
			case LT_ELLIPSE:
			case LT_STAR:
			case LT_PATH: {
				int closed = R_TRUE;
				ctx->build_count = 0;
				if (item->type == LT_RECT) lt_shape_rect(ctx, item, frame);
				else if (item->type == LT_ELLIPSE) lt_shape_ellipse(ctx, item, frame);
				else if (item->type == LT_STAR) lt_shape_star(ctx, item, frame);
				else {
					lt_bez_t scratch;
					const lt_bez_t* bez = lt_eval_path(&item->path, frame, &scratch, &ctx->arena);
					lt_shape_path(ctx, bez);
					closed = bez->closed;
				}
				lt_build_commit(ctx, lt_set_push(ctx, scene), m, closed, item->reversed);
				break;
			}
			case LT_FILL:
			case LT_STROKE:
			case LT_GRADIENT_FILL:
			case LT_GRADIENT_STROKE: {
				lt_use_t* use = lt_use_push(ctx, &scene->paints, &scene->paint_count, &scene->paint_cap);
				use->item = item;
				use->from = start;
				use->to = scene->set_count;
				memcpy(use->m, m, sizeof(use->m));
				use->opacity = opacity;
				break;
			}
			case LT_TRIM: {
				lt_use_t* use = lt_use_push(ctx, &scene->trims, &scene->trim_count, &scene->trim_cap);
				use->item = item;
				use->from = start;
				use->to = scene->set_count;
				break;
			}
			case LT_REPEATER: {
				/* what is above is gathered again, once per copy (the first one where it was) */
				float step[6], inverse[6], copy[6], cm[6];
				float copies = lt_eval1(&item->n, frame), offset = lt_eval1(&item->a, frame);
				float so = lt_eval1(&item->tr->start_opacity, frame) / 100.0f, eo = lt_eval1(&item->tr->end_opacity, frame) / 100.0f;
				int n = (int)lt_clampf(ceilf(copies), 0.0f, (float)LT_MAX_COPIES);
				int shift = (int)lt_clampf(floorf(offset), (float)-LT_MAX_COPIES, (float)LT_MAX_COPIES), k, j;
				scene->set_count = start;
				scene->paint_count = paints;
				scene->trim_count = trims;
				lt_repeater_step(item->tr, frame, step);
				if (!lt_mat_invert(inverse, step)) lt_mat_identity(inverse);
				for (k = 0; k < n && lt_budget(ctx); k++) {
					/* mode 1: each copy above the one before, so the last one is met first */
					int index = item->mode == 2 ? k : n - 1 - k;
					float f = n > 1 ? (float)index / (float)(n - 1) : 0.0f;
					lt_mat_identity(copy);
					for (j = 0; j < index + shift; j++) lt_mat_mul(copy, step, copy);
					for (j = 0; j < -(index + shift); j++) lt_mat_mul(copy, inverse, copy);
					lt_mat_mul(cm, m, copy);
					lt_gather(ctx, scene, items, i, cm, opacity * lt_clampf(so + (eo - so) * f, 0.0f, 1.0f), frame, depth + 1);
				}
				break;
			}
		}
	}
}

/* The paints of a scene, cut by its trims, as shapes from the top one down. */
static void lt_scene_paint(lt_ctx_t* ctx, lt_scene_t* scene, float frame, lt_ops_t* ops) {
	int i, j, k;
	for (i = 0; i < scene->trim_count && lt_budget(ctx); i++) {
		const lt_use_t* trim = &scene->trims[i];
		if (trim->to > trim->from) lt_trim(ctx, scene->sets + trim->from, trim->to - trim->from, trim->item, frame);
	}
	for (i = 0; i < scene->paint_count && lt_budget(ctx); i++) {
		const lt_use_t* paint = &scene->paints[i];
		lt_geo_t geo;
		memset(&geo, 0, sizeof(geo));
		for (j = paint->from; j < paint->to; j++)
			for (k = 0; k < scene->sets[j].count; k++) lt_geo_add(ctx, &geo, &scene->sets[j].items[k]);
		lt_ops_push(ctx, ops, lt_paint(ctx, &geo, paint->item, frame, paint->m, paint->opacity));
	}
}

/* ---- layers ---- */

static void lt_canvas_flush(lt_ctx_t* ctx, lt_canvas_t* canvas) {
	NSVGimage image;
	size_t n = (size_t)ctx->width * (size_t)ctx->height, i;
	uint8_t* dst;
	const uint8_t* src = ctx->scratch;
	if (!canvas->head) return;
	image.width = (float)ctx->width;
	image.height = (float)ctx->height;
	image.shapes = canvas->head;
	nsvgRasterize(ctx->lottie->raster, &image, 0.0f, 0.0f, 1.0f, ctx->scratch, ctx->width, ctx->height, ctx->width * 4);
	canvas->head = canvas->tail = NULL;
	if (!canvas->px) {
		canvas->px = (uint8_t*)rvn_alloc(n * 4);
		dst = canvas->px;
		for (i = 0; i < n; i++, src += 4, dst += 4) {
			unsigned a = src[3];
			dst[0] = (uint8_t)((src[0] * a + 127) / 255);
			dst[1] = (uint8_t)((src[1] * a + 127) / 255);
			dst[2] = (uint8_t)((src[2] * a + 127) / 255);
			dst[3] = (uint8_t)a;
		}
		return;
	}
	dst = canvas->px;
	for (i = 0; i < n; i++, src += 4, dst += 4) {
		unsigned a = src[3], k = 255 - a;
		if (a == 0) continue;
		dst[0] = (uint8_t)((src[0] * a + dst[0] * k + 127) / 255);
		dst[1] = (uint8_t)((src[1] * a + dst[1] * k + 127) / 255);
		dst[2] = (uint8_t)((src[2] * a + dst[2] * k + 127) / 255);
		dst[3] = (uint8_t)(a + (dst[3] * k + 127) / 255);
	}
}

/* Lays premultiplied pixels over a canvas, and takes them (rvn_alloc'ed). */
static void lt_canvas_over(lt_ctx_t* ctx, lt_canvas_t* canvas, uint8_t* pixels) {
	size_t n = (size_t)ctx->width * (size_t)ctx->height, i;
	uint8_t* dst;
	const uint8_t* px = pixels;
	lt_canvas_flush(ctx, canvas);
	if (!canvas->px) {
		canvas->px = pixels;
		return;
	}
	dst = canvas->px;
	for (i = 0; i < n; i++, px += 4, dst += 4) {
		unsigned k = 255u - px[3];
		if (px[3] == 0) continue;
		dst[0] = (uint8_t)(px[0] + (dst[0] * k + 127) / 255);
		dst[1] = (uint8_t)(px[1] + (dst[1] * k + 127) / 255);
		dst[2] = (uint8_t)(px[2] + (dst[2] * k + 127) / 255);
		dst[3] = (uint8_t)(px[3] + (dst[3] * k + 127) / 255);
	}
	rvn_free(pixels);
}

/* Multiplies premultiplied pixels by a coverage (0..255 per pixel). */
static void lt_multiply(lt_ctx_t* ctx, uint8_t* px, const uint8_t* coverage) {
	size_t n = (size_t)ctx->width * (size_t)ctx->height, i;
	for (i = 0; i < n; i++, px += 4) {
		unsigned c = coverage[i];
		if (c == 255) continue;
		px[0] = (uint8_t)((px[0] * c + 127) / 255);
		px[1] = (uint8_t)((px[1] * c + 127) / 255);
		px[2] = (uint8_t)((px[2] * c + 127) / 255);
		px[3] = (uint8_t)((px[3] * c + 127) / 255);
	}
}

/* The world matrix of a layer (its parents' before its own) at a frame of its composition. */
static void lt_layer_matrix(const lt_layer_t* layer, float frame, float* m, float* opacity) {
	const lt_layer_t* parent;
	int hops = 0;
	lt_transform_eval(&layer->ks, frame - layer->st, m, opacity);
	for (parent = layer->parent; parent && hops < LT_MAX_PARENTS; parent = parent->parent, hops++) {
		float pm[6];
		lt_transform_eval(&parent->ks, frame - parent->st, pm, NULL);
		lt_mat_mul(m, pm, m);
	}
}

static void lt_comp_draw(lt_ctx_t* ctx, const lt_comp_t* comp, float frame, const float* m, float opacity, lt_canvas_t* canvas, int depth);

/* What the layer itself draws (without its masks and matte). */
static void lt_layer_content(lt_ctx_t* ctx, const lt_layer_t* layer, float frame, const float* m, float opacity, lt_canvas_t* canvas,
	int depth) {
	float local = frame - layer->st;
	switch (layer->type) {
		case 0:
			if (layer->ref && depth < LT_MAX_PRECOMP_DEPTH) {
				float inner = layer->has_time_remap ? lt_eval1(&layer->time_remap, local) * ctx->lottie->frame_rate : local / layer->sr;
				lt_comp_draw(ctx, layer->ref, inner, m, opacity, canvas, depth + 1);
			}
			break;
		case 1:
		case 4: {
			lt_ops_t ops;
			int i;
			memset(&ops, 0, sizeof(ops));
			if (layer->type == 1) {
				float color[3], full = 100.0f;
				lt_item_t fill;
				lt_geo_t geo;
				if (!(layer->solid_w > 0.0f && layer->solid_h > 0.0f)) break;
				memset(&geo, 0, sizeof(geo));
				ctx->build_count = 0;
				lt_build_put(ctx, 0.0f, 0.0f);
				lt_build_line(ctx, layer->solid_w, 0.0f);
				lt_build_line(ctx, layer->solid_w, layer->solid_h);
				lt_build_line(ctx, 0.0f, layer->solid_h);
				lt_build_line(ctx, 0.0f, 0.0f);
				lt_build_commit(ctx, &geo, m, R_TRUE, R_FALSE);
				memset(&fill, 0, sizeof(fill));
				fill.type = LT_FILL;
				memcpy(color, layer->solid_color, sizeof(color));
				fill.c.dims = 3;
				fill.c.value = color;
				fill.o.dims = 1;
				fill.o.value = &full;
				lt_ops_push(ctx, &ops, lt_paint(ctx, &geo, &fill, 0.0f, m, opacity));
			} else {
				lt_scene_t scene;
				memset(&scene, 0, sizeof(scene));
				lt_gather(ctx, &scene, layer->shapes, layer->shape_count, m, opacity, local, 0);
				lt_scene_paint(ctx, &scene, local, &ops);
			}
			/* from the bottom one up */
			for (i = ops.count - 1; i >= 0; i--) {
				NSVGshape* shape = ops.items[i];
				shape->next = NULL;
				if (canvas->tail) canvas->tail->next = shape;
				else canvas->head = shape;
				canvas->tail = shape;
			}
			break;
		}
		default:
			break;
	}
}

/* The coverage of the masks of a layer, 0..255 per pixel (rvn_alloc'ed); NULL when none applies. */
static uint8_t* lt_masks(lt_ctx_t* ctx, const lt_layer_t* layer, float frame, const float* m) {
	size_t n = (size_t)ctx->width * (size_t)ctx->height, i;
	uint8_t* coverage = NULL;
	int k;
	for (k = 0; k < layer->mask_count; k++) {
		const lt_mask_t* mask = &layer->masks[k];
		lt_geo_t geo;
		lt_bez_t scratch;
		const lt_bez_t* bez;
		NSVGshape* shape;
		NSVGimage image;
		float opacity;
		if (mask->mode == 'n') continue;
		if (!coverage) {
			coverage = (uint8_t*)rvn_alloc(n);
			memset(coverage, mask->mode == 's' || mask->mode == 'i' ? 255 : 0, n);
		}
		memset(&geo, 0, sizeof(geo));
		bez = lt_eval_path(&mask->path, frame, &scratch, &ctx->arena);
		ctx->build_count = 0;
		lt_shape_path(ctx, bez);
		lt_build_commit(ctx, &geo, m, R_TRUE, R_FALSE);
		opacity = lt_clampf(lt_eval1(&mask->opacity, frame) / 100.0f, 0.0f, 1.0f);
		memset(ctx->scratch, 0, n * 4);
		shape = opacity > 0.0f ? lt_shape_new(ctx, &geo, opacity, R_FALSE) : NULL;
		if (shape) {
			shape->fill.type = NSVG_PAINT_COLOR;
			shape->fill.color = 0xFFFFFFFFu;
			shape->paintOrder = (unsigned char)(NSVG_PAINT_FILL | (NSVG_PAINT_MARKERS << 2) | (NSVG_PAINT_MARKERS << 4));
			image.width = (float)ctx->width;
			image.height = (float)ctx->height;
			image.shapes = shape;
			nsvgRasterize(ctx->lottie->raster, &image, 0.0f, 0.0f, 1.0f, ctx->scratch, ctx->width, ctx->height, ctx->width * 4);
		}
		for (i = 0; i < n; i++) {
			unsigned a = ctx->scratch[i * 4 + 3], c = coverage[i];
			if (mask->inverted) a = 255u - a;
			switch (mask->mode) {
				case 's': c = (c * (255u - a) + 127) / 255; break;
				case 'i': c = (c * a + 127) / 255; break;
				/* add (and lighten, darken, difference: as add) */
				default: c = c + a - (c * a + 127) / 255; break;
			}
			coverage[i] = (uint8_t)c;
		}
	}
	return coverage;
}

static void lt_layer_draw(lt_ctx_t* ctx, const lt_layer_t* layer, float frame, const float* view, float opacity, lt_canvas_t* canvas,
	int depth, int as_matte) {
	float m[6], local[6], layer_opacity = 1.0f;
	int masked, matted;
	if (ctx->layers <= 0 || !lt_budget(ctx)) return;
	ctx->layers--;
	lt_layer_matrix(layer, frame, local, &layer_opacity);
	lt_mat_mul(m, view, local);
	opacity *= layer_opacity;
	if (!(opacity > 0.0f) && !as_matte) return;
	masked = layer->mask_count > 0;
	matted = !as_matte && layer->matte != NULL;
	/* (drawn apart, each costs passes over every pixel: past the budget of the frame, without masks nor matte) */
	if ((!masked && !matted) || ctx->isolation >= LT_MAX_ISOLATION || ctx->isolated < (long)ctx->width * ctx->height) {
		lt_layer_content(ctx, layer, frame, m, opacity, canvas, depth);
		return;
	}
	ctx->isolated -= (long)ctx->width * ctx->height * (1 + layer->mask_count + (matted ? 1 : 0));
	/* apart: drawn alone, cut by its masks and its matte, then laid over the canvas */
	ctx->isolation++;
	{
		lt_canvas_t own;
		size_t n = (size_t)ctx->width * (size_t)ctx->height, i;
		memset(&own, 0, sizeof(own));
		lt_layer_content(ctx, layer, frame, m, opacity, &own, depth);
		lt_canvas_flush(ctx, &own);
		if (own.px && masked) {
			uint8_t* coverage = lt_masks(ctx, layer, frame, m);
			if (coverage) lt_multiply(ctx, own.px, coverage);
			rvn_free(coverage);
		}
		if (own.px && matted) {
			const lt_layer_t* matte = layer->matte;
			lt_canvas_t source;
			uint8_t* coverage = (uint8_t*)rvn_alloc(n);
			int luma = layer->matte_mode >= 3, inverted = layer->matte_mode == 2 || layer->matte_mode == 4;
			memset(&source, 0, sizeof(source));
			if (frame >= matte->ip && frame < matte->op) {
				lt_layer_draw(ctx, matte, frame, view, 1.0f, &source, depth, R_TRUE);
				lt_canvas_flush(ctx, &source);
			}
			for (i = 0; i < n; i++) {
				unsigned c = 0;
				if (source.px) {
					const uint8_t* p = source.px + i * 4;
					c = luma ? (p[0] * 54u + p[1] * 183u + p[2] * 19u) >> 8 : p[3];
				}
				coverage[i] = (uint8_t)(inverted ? 255u - c : c);
			}
			lt_multiply(ctx, own.px, coverage);
			rvn_free(coverage);
			rvn_free(source.px);
		}
		if (own.px) lt_canvas_over(ctx, canvas, own.px);
	}
	ctx->isolation--;
}

static void lt_comp_draw(lt_ctx_t* ctx, const lt_comp_t* comp, float frame, const float* m, float opacity, lt_canvas_t* canvas, int depth) {
	int i;
	/* the last layer is the bottom one */
	for (i = comp->count - 1; i >= 0 && lt_budget(ctx); i--) {
		const lt_layer_t* layer = &comp->layers[i];
		if (layer->is_matte || layer->hidden) continue;
		if (!(frame >= layer->ip && frame < layer->op)) continue;
		lt_layer_draw(ctx, layer, frame, m, opacity, canvas, depth, R_FALSE);
	}
}

int rvn_lottie_render(rvn_lottie_t* lottie, float frame, uint8_t* pixels, int width, int height, const float view[6]) {
	lt_ctx_t ctx;
	lt_canvas_t canvas;
	size_t n, i;
	if (!lottie || !pixels || width <= 0 || height <= 0 || width > RVN_LOTTIE_MAX_SIDE || height > RVN_LOTTIE_MAX_SIDE) return R_FALSE;
	n = (size_t)width * (size_t)height;
	memset(pixels, 0, n * 4);
	if (!lottie->raster) lottie->raster = nsvgCreateRasterizer();
	if (!lottie->raster) return R_FALSE;
	for (i = 0; i < 6; i++)
		if (!(view[i] == view[i]) || fabsf(view[i]) > 1e6f) return R_FALSE;
	if (!(frame == frame)) frame = lottie->ip;
	memset(&ctx, 0, sizeof(ctx));
	memset(&canvas, 0, sizeof(canvas));
	ctx.lottie = lottie;
	ctx.width = width;
	ctx.height = height;
	ctx.steps = LT_BUDGET_STEPS;
	ctx.layers = LT_BUDGET_LAYERS;
	ctx.shapes = LT_BUDGET_SHAPES;
	ctx.points = LT_BUDGET_POINTS;
	ctx.isolated = LT_BUDGET_ISOLATED;
	ctx.edges = LT_BUDGET_EDGES;
	ctx.reach = (float)(width > height ? width : height) * 8.0f + 1024.0f;
	rvn_arena_init(&ctx.arena, 65536);
	ctx.scratch = (uint8_t*)rvn_alloc(n * 4);
	lt_comp_draw(&ctx, &lottie->root, frame, view, 1.0f, &canvas, 0);
	if (!canvas.px && canvas.head) {
		/* one pass straight into the pixels (nanosvg gives them not premultiplied) */
		NSVGimage image;
		image.width = (float)width;
		image.height = (float)height;
		image.shapes = canvas.head;
		nsvgRasterize(lottie->raster, &image, 0.0f, 0.0f, 1.0f, pixels, width, height, width * 4);
	} else if (canvas.px) {
		const uint8_t* src;
		uint8_t* dst = pixels;
		lt_canvas_flush(&ctx, &canvas);
		src = canvas.px;
		for (i = 0; i < n; i++, src += 4, dst += 4) {
			unsigned a = src[3];
			if (a == 0) continue;
			dst[0] = (uint8_t)((src[0] * 255u + a / 2) / a > 255u ? 255u : (src[0] * 255u + a / 2) / a);
			dst[1] = (uint8_t)((src[1] * 255u + a / 2) / a > 255u ? 255u : (src[1] * 255u + a / 2) / a);
			dst[2] = (uint8_t)((src[2] * 255u + a / 2) / a > 255u ? 255u : (src[2] * 255u + a / 2) / a);
			dst[3] = (uint8_t)a;
		}
	}
	rvn_free(canvas.px);
	rvn_free(ctx.scratch);
	rvn_free(ctx.build);
	rvn_arena_free(&ctx.arena);
	return R_TRUE;
}

#else /* RAVEN_WITH_SVG */

int rvn_lottie_render(rvn_lottie_t* lottie, float frame, uint8_t* pixels, int width, int height, const float view[6]) {
	RVN_UNUSED(lottie);
	RVN_UNUSED(frame);
	RVN_UNUSED(view);
	if (pixels && width > 0 && height > 0 && width <= RVN_LOTTIE_MAX_SIDE && height <= RVN_LOTTIE_MAX_SIDE)
		memset(pixels, 0, (size_t)width * (size_t)height * 4);
	return R_FALSE;
}

#endif
