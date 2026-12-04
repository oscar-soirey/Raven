/**
 * Raven - widgets/lottie_view.c
 * LottieView: a Lottie animation (Bodymovin JSON) played in a widget.
 *
 * The model (render/lottie.c) draws a frame into pixels at the size the
 * widget shows it (its Stretch, the scale of the window), which go to a
 * texture of the widget's own; a frame is drawn again only when the frame
 * or the size changed. The time comes from the clock of the animations, as
 * for the animated images (widgets/image.c): the fixed step of
 * Rset_animation_time_step / Rtest_set_deterministic, the speed of
 * Rset_animation_speed. It moves on only from one painted frame to the
 * next: hidden, scrolled away, in a window that is not shown, paused, a
 * LottieView costs nothing and asks for no frame. Without animations
 * (reduced motion) it stays on its frame.
 *
 * Frames are counted from the first frame of the file (its "ip"), so that
 * frame 0 is the start and get_frame_count the end; fractional frames are
 * between two.
 */

#include "common.h"
#include "../core/context.h"
#include "../render/renderer.h"
#include "../render/lottie.h"
#include "../xml/xml.h"

/* Largest side of the texture of a frame, in pixels. */
#define RVN_LOTTIE_VIEW_MAX_SIDE 2048

typedef struct rvn_lottie_view_t {
	rvn_widget_t base;
	rvn_lottie_t* lottie;
	char* error;
	char* source;
	/* the file: size, frames per second, first frame, frames */
	float width, height, frame_rate, first;
	double count;

	int autoplay, playing, loop;
	float speed;
	RStretch stretch;
	/* where it is, from the first frame of the file, and the segment it plays */
	double frame;
	double from, to;

	/* the texture of the frame shown, the frame and the placement it was drawn for */
	Rid texture;
	int texture_w, texture_h;
	double texture_frame;
	float texture_view[6];
	uint32_t texture_restores;
	int ui_paint;

	/* when it was last painted: the time goes on only from one frame to the next */
	int painted;
	uint64_t paint_frame;
	double paint_time;

	RLottieCallback callback;
	void* callback_user;
} rvn_lottie_view_t;

static void rvn_lottie_view_init(rvn_widget_t* widget) {
	rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
	view->texture = R_INVALID_ID;
	view->autoplay = R_TRUE;
	view->loop = R_TRUE;
	view->speed = 1.0f;
	view->stretch = R_STRETCH_FIT;
	view->texture_frame = -1.0;
}

static void rvn_lottie_view_drop_texture(rvn_lottie_view_t* view) {
	if (view->texture != R_INVALID_ID) rvn_texture_release(view->texture);
	view->texture = R_INVALID_ID;
	view->texture_w = view->texture_h = 0;
	view->texture_frame = -1.0;
}

static void rvn_lottie_view_set_ui_paint(rvn_widget_t* widget, int wanted) {
	rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
	wanted = wanted ? R_TRUE : R_FALSE;
	if (wanted == view->ui_paint) return;
	view->ui_paint = wanted;
	rvn_widget_add_ui_paint(widget, wanted ? 1 : -1);
}

static void rvn_lottie_view_unload(rvn_widget_t* widget) {
	rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
	rvn_lottie_free(view->lottie);
	view->lottie = NULL;
	rvn_lottie_view_drop_texture(view);
	rvn_lottie_view_set_ui_paint(widget, R_FALSE);
	view->width = view->height = view->frame_rate = view->first = 0.0f;
	view->count = 0.0;
	view->frame = view->from = view->to = 0.0;
	view->playing = R_FALSE;
	view->painted = R_FALSE;
}

static void rvn_lottie_view_destroy(rvn_widget_t* widget) {
	rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
	rvn_lottie_free(view->lottie);
	view->lottie = NULL;
	rvn_lottie_view_drop_texture(view);
	rvn_free(view->error);
	rvn_free(view->source);
}

static rvn_vec2_t rvn_lottie_view_measure(rvn_widget_t* widget) {
	rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
	/* one unit of the composition per logical unit unless the widget is given another size */
	return rvn_vec2(view->width, view->height);
}

/* Reads a file held in memory; R_FALSE with an error kept when it is not a Lottie animation. */
static int rvn_lottie_view_load(rvn_widget_t* widget, const char* data, size_t size) {
	rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
	char error[160];
	float in_frame, out_frame;
	rvn_lottie_t* lottie = rvn_lottie_load(data, size, error, sizeof(error));
	rvn_lottie_view_unload(widget);
	rvn_str_set(&view->error, lottie ? NULL : error);
	rvn_widget_invalidate_layout(widget);
	if (!lottie) return R_FALSE;
	view->lottie = lottie;
	rvn_lottie_info(lottie, &view->width, &view->height, &view->frame_rate, &in_frame, &out_frame);
	view->first = in_frame;
	view->count = (double)out_frame - (double)in_frame;
	view->from = 0.0;
	view->to = view->count;
	view->frame = view->speed < 0.0f ? view->to : 0.0;
	view->playing = view->autoplay;
	rvn_lottie_view_set_ui_paint(widget, R_TRUE);
	return R_TRUE;
}

static int rvn_lottie_view_load_path(rvn_widget_t* widget, const char* path) {
	size_t size = 0;
	char* data = path && path[0] ? rvn_read_file(path, &size) : NULL;
	int ok;
	if (!data) {
		char error[600];
		rvn_lottie_view_unload(widget);
		snprintf(error, sizeof(error), "cannot read %s", path ? path : "(null)");
		rvn_str_set(&((rvn_lottie_view_t*)widget)->error, error);
		rvn_widget_invalidate_layout(widget);
		return R_FALSE;
	}
	ok = rvn_lottie_view_load(widget, data, size);
	rvn_free(data);
	return ok;
}

/* ---------------------------------------------------------------------------
 *  Playback
 * ------------------------------------------------------------------------- */

typedef struct rvn_lottie_event_t {
	Rid widget;
	RLottieEvent event;
} rvn_lottie_event_t;

/* The callback (and the action at the end), at the next frame: they may change the tree, which must not change while it is painted. */
static void rvn_lottie_view_event_task(void* user_data) {
	rvn_lottie_event_t* event = (rvn_lottie_event_t*)user_data;
	rvn_widget_t* widget = rvn_widget_get(event->widget);
	RLottieEvent kind = event->event;
	rvn_free(event);
	if (!widget || widget->cls->type != R_WIDGET_LOTTIE_VIEW) return;
	{
		rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
		if (view->callback) view->callback(widget->id, kind, view->callback_user);
	}
	if (kind == R_LOTTIE_COMPLETE && rvn_widget_alive(widget)) rvn_widget_fire_action(widget);
}

static void rvn_lottie_view_post(rvn_widget_t* widget, RLottieEvent kind) {
	rvn_lottie_event_t* event = (rvn_lottie_event_t*)rvn_alloc(sizeof(rvn_lottie_event_t));
	event->widget = widget->id;
	event->event = kind;
	Rtask_post(rvn_lottie_view_event_task, event);
}

/* Moves the playback on by `frames` (negative: backwards). */
static void rvn_lottie_view_advance(rvn_widget_t* widget, rvn_lottie_view_t* view, double frames) {
	double length = view->to - view->from;
	if (!(length > 0.0)) {
		view->frame = view->from;
		return;
	}
	/* (more than a whole play at once, after a long stall: one play at most) */
	if (frames > length) frames = length;
	if (frames < -length) frames = -length;
	view->frame += frames;
	/* (a small margin: the fixed steps of the clock add up to the frames they are meant to) */
	if (frames > 0.0 && view->frame >= view->to - 1e-6) {
		if (view->loop) {
			view->frame -= length;
			if (view->frame < view->from) view->frame = view->from;
			rvn_lottie_view_post(widget, R_LOTTIE_LOOP);
		} else {
			view->frame = view->to;
			view->playing = R_FALSE;
			rvn_lottie_view_post(widget, R_LOTTIE_COMPLETE);
		}
	} else if (frames < 0.0 && view->frame <= view->from + 1e-6) {
		if (view->loop) {
			view->frame += length;
			if (view->frame > view->to) view->frame = view->to;
			rvn_lottie_view_post(widget, R_LOTTIE_LOOP);
		} else {
			view->frame = view->from;
			view->playing = R_FALSE;
			rvn_lottie_view_post(widget, R_LOTTIE_COMPLETE);
		}
	}
}

static void rvn_lottie_view_animate(rvn_widget_t* widget, rvn_lottie_view_t* view, RPainter* painter) {
	rvn_window_t* window = painter->window;
	double rate = (double)view->frame_rate * (double)view->speed;
	int moving = view->playing && Rget_animations_enabled() && rate != 0.0;
	if (moving && window) {
		/* the time of the animations, only from one painted frame to the next: hidden, it did not go on */
		int continued = view->painted && view->paint_frame + 1 == window->frame_index;
		double dt;
		if (g_rvn.animation_time_step > 0.0) {
			dt = g_rvn.animation_time_step * (double)Rget_animation_speed();
		} else {
			/* (a window shown again after a while, or a long stall, goes on with the next frame rather than far ahead) */
			dt = (window->paint_time - view->paint_time) * (double)Rget_animation_speed();
			if (dt > 0.25) dt = 0.25;
		}
		if (continued && dt > 0.0) rvn_lottie_view_advance(widget, view, dt * rate);
	}
	if (window) {
		/* (still, it counts no time: the next frame it moves in starts the clock again) */
		view->painted = moving;
		view->paint_frame = window->frame_index;
		view->paint_time = window->paint_time;
	}
	if (moving && view->playing) {
		/* a fixed step: every frame is a step of the animation; the clock: a frame when the next one of the file is due */
		if (g_rvn.animation_time_step > 0.0) rvn_paint_keep_animating(painter);
		else if (rate * (double)Rget_animation_speed() != 0.0) rvn_paint_wake_after(painter, 1.0 / fabs(rate * (double)Rget_animation_speed()));
	}
}

/* Where the composition goes in the widget (logical units): scale (kx, ky) and offset (ox, oy). */
static void rvn_lottie_view_place(const rvn_lottie_view_t* view, float w, float h, float* kx, float* ky, float* ox, float* oy) {
	float k;
	*kx = *ky = 1.0f;
	*ox = *oy = 0.0f;
	if (!(view->width > 0.0f && view->height > 0.0f)) return;
	switch (view->stretch) {
		case R_STRETCH_FILL:
			*kx = w / view->width;
			*ky = h / view->height;
			return;
		case R_STRETCH_COVER: k = rvn_maxf(w / view->width, h / view->height); break;
		case R_STRETCH_NONE:
			*ox = floorf((w - view->width) * 0.5f);
			*oy = floorf((h - view->height) * 0.5f);
			return;
		case R_STRETCH_FIT:
		default: k = rvn_minf(w / view->width, h / view->height); break;
	}
	*kx = *ky = k;
	*ox = (w - view->width * k) * 0.5f;
	*oy = (h - view->height * k) * 0.5f;
}

/* The frame of the file drawn for a position: the end of the file is its last instant. */
static float rvn_lottie_view_file_frame(const rvn_lottie_view_t* view, double frame) {
	double last = view->count - 0.001;
	if (frame > last) frame = last;
	if (frame < 0.0) frame = 0.0;
	return (float)((double)view->first + frame);
}

static void rvn_lottie_view_paint(rvn_widget_t* widget, RPainter* painter) {
	rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
	float kx, ky, ox, oy, vx0, vy0, vx1, vy1, scale, matrix[6];
	int tw, th;
	rvn_texture_t* texture;
	float uv[4] = { 0.0f, 0.0f, 1.0f, 1.0f };
	if (!view->lottie || !Ris_ui_thread()) return;
	rvn_lottie_view_animate(widget, view, painter);
	rvn_lottie_view_place(view, widget->rect.w, widget->rect.h, &kx, &ky, &ox, &oy);
	/* the part of the composition inside the widget, in pixels */
	vx0 = rvn_maxf(ox, 0.0f);
	vy0 = rvn_maxf(oy, 0.0f);
	vx1 = rvn_minf(ox + view->width * kx, widget->rect.w);
	vy1 = rvn_minf(oy + view->height * ky, widget->rect.h);
	if (!(vx1 > vx0 && vy1 > vy0)) return;
	scale = painter->scale > 0.0f ? painter->scale : 1.0f;
	tw = (int)ceilf((vx1 - vx0) * scale - 0.01f);
	th = (int)ceilf((vy1 - vy0) * scale - 0.01f);
	if (tw > RVN_LOTTIE_VIEW_MAX_SIDE || th > RVN_LOTTIE_VIEW_MAX_SIDE) {
		/* (larger than that: drawn smaller and stretched) */
		float shrink = (float)RVN_LOTTIE_VIEW_MAX_SIDE / (float)(tw > th ? tw : th);
		scale *= shrink;
		tw = (int)ceilf((vx1 - vx0) * scale - 0.01f);
		th = (int)ceilf((vy1 - vy0) * scale - 0.01f);
	}
	if (tw < 1) tw = 1;
	if (th < 1) th = 1;
	matrix[0] = kx * scale;
	matrix[1] = 0.0f;
	matrix[2] = 0.0f;
	matrix[3] = ky * scale;
	matrix[4] = (ox - vx0) * scale;
	matrix[5] = (oy - vy0) * scale;
	texture = view->texture != R_INVALID_ID ? rvn_texture_get(view->texture) : NULL;
	if (!texture || view->texture_frame != view->frame || view->texture_w != tw || view->texture_h != th
		|| memcmp(view->texture_view, matrix, sizeof(matrix)) != 0 || texture->restores != view->texture_restores) {
		uint8_t* pixels = (uint8_t*)rvn_alloc((size_t)tw * (size_t)th * 4);
		rvn_lottie_render(view->lottie, rvn_lottie_view_file_frame(view, view->frame), pixels, tw, th, matrix);
		if (texture && texture->width == tw && texture->height == th) {
			rvn_texture_replace_pixels(view->texture, pixels);
		} else {
			rvn_lottie_view_drop_texture(view);
			view->texture = rvn_texture_create_raw(tw, th, R_TEXTURE_RGBA8, R_FILTER_LINEAR, pixels);
			texture = view->texture != R_INVALID_ID ? rvn_texture_get(view->texture) : NULL;
			if (!texture) return;
		}
		view->texture_w = tw;
		view->texture_h = th;
		view->texture_frame = view->frame;
		memcpy(view->texture_view, matrix, sizeof(matrix));
		view->texture_restores = texture->restores;
	}
	rvn_paint_image(painter, rvn_rect(vx0, vy0, vx1 - vx0, vy1 - vy0), view->texture, uv,
		painter->enabled ? 0xFFFFFFFFu : rvn_color_fade(0xFFFFFFFFu, 0.4f), 0.0f);
}

static int rvn_lottie_view_set_attribute(rvn_widget_t* widget, const char* name, const char* value) {
	rvn_lottie_view_t* view = (rvn_lottie_view_t*)widget;
	if (RVN_ATTR("Source")) {
		char* path = value && value[0] ? rvn_xml_resolve_path(value) : NULL;
		int ok = path && rvn_lottie_view_load_path(widget, path);
		rvn_str_set(&view->source, value);
		rvn_free(path);
		if (!ok) return R_FALSE;
	} else if (RVN_ATTR("AutoPlay") || RVN_ATTR("Autoplay")) {
		if (!rvn_parse_bool(value, &view->autoplay)) return R_FALSE;
		view->playing = view->autoplay && view->lottie != NULL;
	} else if (RVN_ATTR("Loop")) {
		if (!rvn_parse_bool(value, &view->loop)) return R_FALSE;
	} else if (RVN_ATTR("Speed")) {
		float speed;
		if (!rvn_parse_float(value, &speed)) return R_FALSE;
		Rlottie_view_set_speed(widget->id, speed);
	} else if (RVN_ATTR("Stretch")) {
		if (!rvn_parse_stretch(value, &view->stretch)) return R_FALSE;
	} else if (RVN_ATTR("Frame")) {
		float frame;
		if (!rvn_parse_float(value, &frame)) return R_FALSE;
		Rlottie_view_set_frame(widget->id, (double)frame);
	} else if (RVN_ATTR("Progress")) {
		float progress;
		if (!rvn_parse_float(value, &progress)) return R_FALSE;
		Rlottie_view_set_progress(widget->id, (double)progress);
	} else if (RVN_ATTR("Segment")) {
		float range[2];
		if (rvn_parse_floats(value, range, 2) != 2) return R_FALSE;
		Rlottie_view_set_segment(widget->id, (double)range[0], (double)range[1]);
	} else {
		return R_FALSE;
	}
	rvn_widget_invalidate_layout(widget);
	return R_TRUE;
}

const rvn_widget_class_t rvn_class_lottie_view = {
	.type = R_WIDGET_LOTTIE_VIEW,
	.name = "LottieView",
	.size = sizeof(rvn_lottie_view_t),
	.flags = RVN_CF_NO_CHILDREN | RVN_CF_NO_HIT,
	.init = rvn_lottie_view_init,
	.destroy = rvn_lottie_view_destroy,
	.measure = rvn_lottie_view_measure,
	.paint = rvn_lottie_view_paint,
	.set_attribute = rvn_lottie_view_set_attribute
};

/* ---------------------------------------------------------------------------
 *  Public API
 * ------------------------------------------------------------------------- */

Rid Rlottie_view_create(void) {
	rvn_widget_t* widget;
	RVN_API_GUARD(R_INVALID_ID);
	widget = rvn_widget_create(R_WIDGET_LOTTIE_VIEW);
	return widget ? widget->id : R_INVALID_ID;
}

int Rlottie_view_load_file(Rid id, const char* path) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, R_FALSE);
	rvn_str_set(&((rvn_lottie_view_t*)widget)->source, path);
	return rvn_lottie_view_load_path(widget, path);
}

int Rlottie_view_load_data(Rid id, const void* data, size_t size) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, R_FALSE);
	rvn_str_set(&((rvn_lottie_view_t*)widget)->source, NULL);
	return rvn_lottie_view_load(widget, (const char*)data, size);
}

int Rlottie_view_is_loaded(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, R_FALSE);
	return ((rvn_lottie_view_t*)widget)->lottie != NULL;
}

const char* Rlottie_view_get_error(Rid id) {
	rvn_lottie_view_t* view;
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, "");
	view = (rvn_lottie_view_t*)widget;
	return view->error ? view->error : "";
}

const char* Rlottie_view_get_name(Rid id) {
	rvn_lottie_view_t* view;
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, "");
	view = (rvn_lottie_view_t*)widget;
	return view->lottie ? rvn_lottie_name(view->lottie) : "";
}

void Rlottie_view_play(Rid id) {
	rvn_lottie_view_t* view;
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	view = (rvn_lottie_view_t*)widget;
	if (!view->lottie || view->playing) return;
	/* a play that ended starts again */
	if (!view->loop && view->speed >= 0.0f && view->frame >= view->to - 1e-6) view->frame = view->from;
	if (!view->loop && view->speed < 0.0f && view->frame <= view->from + 1e-6) view->frame = view->to;
	view->playing = R_TRUE;
	/* (the time it was paused is not counted) */
	view->painted = R_FALSE;
	rvn_widget_invalidate_paint(widget);
}

void Rlottie_view_pause(Rid id) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	((rvn_lottie_view_t*)widget)->playing = R_FALSE;
	rvn_widget_invalidate_paint(widget);
}

void Rlottie_view_stop(Rid id) {
	rvn_lottie_view_t* view;
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	view = (rvn_lottie_view_t*)widget;
	view->playing = R_FALSE;
	view->frame = view->speed < 0.0f ? view->to : view->from;
	rvn_widget_invalidate_paint(widget);
}

int Rlottie_view_is_playing(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, R_FALSE);
	return ((rvn_lottie_view_t*)widget)->playing;
}

void Rlottie_view_set_autoplay(Rid id, int autoplay) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	((rvn_lottie_view_t*)widget)->autoplay = autoplay ? R_TRUE : R_FALSE;
}

void Rlottie_view_set_frame(Rid id, double frame) {
	rvn_lottie_view_t* view;
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	view = (rvn_lottie_view_t*)widget;
	if (!(frame == frame)) {
		rvn_error(R_ERROR_INVALID_VALUE, R_SEVERITY_ERROR, "Rlottie_view_set_frame: not a number");
		return;
	}
	view->frame = frame < 0.0 ? 0.0 : (frame > view->count ? view->count : frame);
	rvn_widget_invalidate_paint(widget);
}

double Rlottie_view_get_frame(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, 0.0);
	return ((rvn_lottie_view_t*)widget)->frame;
}

void Rlottie_view_set_progress(Rid id, double progress) {
	rvn_lottie_view_t* view;
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	view = (rvn_lottie_view_t*)widget;
	if (!(progress == progress)) return;
	if (progress < 0.0) progress = 0.0;
	if (progress > 1.0) progress = 1.0;
	Rlottie_view_set_frame(id, view->from + (view->to - view->from) * progress);
}

double Rlottie_view_get_progress(Rid id) {
	rvn_lottie_view_t* view;
	double progress;
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, 0.0);
	view = (rvn_lottie_view_t*)widget;
	if (!(view->to > view->from)) return 0.0;
	progress = (view->frame - view->from) / (view->to - view->from);
	return progress < 0.0 ? 0.0 : (progress > 1.0 ? 1.0 : progress);
}

void Rlottie_view_set_loop(Rid id, int loop) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	((rvn_lottie_view_t*)widget)->loop = loop ? R_TRUE : R_FALSE;
}

int Rlottie_view_get_loop(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, R_FALSE);
	return ((rvn_lottie_view_t*)widget)->loop;
}

void Rlottie_view_set_speed(Rid id, float speed) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	if (!(speed == speed) || speed > 1000.0f || speed < -1000.0f) {
		rvn_error(R_ERROR_INVALID_VALUE, R_SEVERITY_ERROR, "Rlottie_view_set_speed: speed out of range");
		return;
	}
	((rvn_lottie_view_t*)widget)->speed = speed;
	rvn_widget_invalidate_paint(widget);
}

float Rlottie_view_get_speed(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, 1.0f);
	return ((rvn_lottie_view_t*)widget)->speed;
}

void Rlottie_view_set_segment(Rid id, double from_frame, double to_frame) {
	rvn_lottie_view_t* view;
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	view = (rvn_lottie_view_t*)widget;
	if (!(from_frame == from_frame) || !(to_frame == to_frame)) return;
	if (from_frame < 0.0) from_frame = 0.0;
	if (to_frame > view->count || to_frame <= from_frame) {
		/* the end of the file; (b <= a: the whole file) */
		if (to_frame <= from_frame) from_frame = 0.0;
		to_frame = view->count;
	}
	if (from_frame > to_frame) from_frame = to_frame;
	view->from = from_frame;
	view->to = to_frame;
	if (view->frame < view->from || view->frame > view->to) view->frame = view->speed < 0.0f ? view->to : view->from;
	rvn_widget_invalidate_paint(widget);
}

void Rlottie_view_get_segment(Rid id, double* from_frame, double* to_frame) {
	rvn_lottie_view_t* view;
	if (from_frame) *from_frame = 0.0;
	if (to_frame) *to_frame = 0.0;
	{
		RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
		view = (rvn_lottie_view_t*)widget;
		if (from_frame) *from_frame = view->from;
		if (to_frame) *to_frame = view->to;
	}
}

double Rlottie_view_get_frame_count(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, 0.0);
	return ((rvn_lottie_view_t*)widget)->count;
}

float Rlottie_view_get_frame_rate(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, 0.0f);
	return ((rvn_lottie_view_t*)widget)->frame_rate;
}

double Rlottie_view_get_duration(Rid id) {
	rvn_lottie_view_t* view;
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, 0.0);
	view = (rvn_lottie_view_t*)widget;
	return view->frame_rate > 0.0f ? view->count / (double)view->frame_rate : 0.0;
}

void Rlottie_view_get_size(Rid id, float* width, float* height) {
	if (width) *width = 0.0f;
	if (height) *height = 0.0f;
	{
		RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
		if (width) *width = ((rvn_lottie_view_t*)widget)->width;
		if (height) *height = ((rvn_lottie_view_t*)widget)->height;
	}
}

void Rlottie_view_set_stretch(Rid id, RStretch stretch) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	if (stretch < R_STRETCH_FILL || stretch > R_STRETCH_NONE) {
		rvn_error(R_ERROR_INVALID_ENUM, R_SEVERITY_ERROR, "Rlottie_view_set_stretch: invalid stretch mode");
		return;
	}
	((rvn_lottie_view_t*)widget)->stretch = stretch;
	rvn_widget_invalidate_paint(widget);
}

void Rlottie_view_set_callback(Rid id, RLottieCallback callback, void* user_data) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_LOTTIE_VIEW);
	((rvn_lottie_view_t*)widget)->callback = callback;
	((rvn_lottie_view_t*)widget)->callback_user = user_data;
}

/* A frame drawn into new pixels, the composition fitted in width x height. */
static uint8_t* rvn_lottie_frame_pixels(rvn_lottie_t* lottie, double frame, int width, int height) {
	float w, h, fr, in_frame, out_frame, k, view[6];
	double last;
	uint8_t* pixels;
	if (width <= 0 || height <= 0 || width > RVN_LOTTIE_MAX_SIDE || height > RVN_LOTTIE_MAX_SIDE || !(frame == frame)) return NULL;
	rvn_lottie_info(lottie, &w, &h, &fr, &in_frame, &out_frame);
	k = rvn_minf((float)width / w, (float)height / h);
	view[0] = k;
	view[1] = 0.0f;
	view[2] = 0.0f;
	view[3] = k;
	view[4] = ((float)width - w * k) * 0.5f;
	view[5] = ((float)height - h * k) * 0.5f;
	last = (double)out_frame - (double)in_frame - 0.001;
	if (frame > last) frame = last;
	if (frame < 0.0) frame = 0.0;
	pixels = (uint8_t*)rvn_alloc((size_t)width * (size_t)height * 4);
	if (!rvn_lottie_render(lottie, (float)((double)in_frame + frame), pixels, width, height, view)) {
		rvn_free(pixels);
		return NULL;
	}
	return pixels;
}

uint8_t* Rlottie_view_render(Rid id, double frame, int width, int height) {
	rvn_lottie_view_t* view;
	RVN_WIDGET(widget, id, R_WIDGET_LOTTIE_VIEW, NULL);
	view = (rvn_lottie_view_t*)widget;
	if (!view->lottie) return NULL;
	return rvn_lottie_frame_pixels(view->lottie, frame, width, height);
}

uint8_t* Rlottie_render(const void* data, size_t size, double frame, int width, int height) {
	rvn_lottie_t* lottie = rvn_lottie_load((const char*)data, size, NULL, 0);
	uint8_t* pixels;
	if (!lottie) return NULL;
	pixels = rvn_lottie_frame_pixels(lottie, frame, width, height);
	rvn_lottie_free(lottie);
	return pixels;
}

int Rlottie_get_info(const void* data, size_t size, float* width, float* height, float* frame_rate, double* frame_count) {
	rvn_lottie_t* lottie = rvn_lottie_load((const char*)data, size, NULL, 0);
	float in_frame, out_frame;
	if (width) *width = 0.0f;
	if (height) *height = 0.0f;
	if (frame_rate) *frame_rate = 0.0f;
	if (frame_count) *frame_count = 0.0;
	if (!lottie) return R_FALSE;
	rvn_lottie_info(lottie, width, height, frame_rate, &in_frame, &out_frame);
	if (frame_count) *frame_count = (double)out_frame - (double)in_frame;
	rvn_lottie_free(lottie);
	return R_TRUE;
}
