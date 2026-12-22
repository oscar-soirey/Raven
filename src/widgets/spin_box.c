/**
 * Raven - widgets/spin_box.c
 * SpinBox (Slate SSpinBox): numeric field. Drag it sideways to scrub the
 * value, click it to type, use the arrow keys or the wheel to step. With
 * Buttons, the looks of Raven also draw a step-down button at the left and a
 * step-up one at the right (the platforms always have theirs); holding a
 * button repeats its step.
 */

#include "common.h"

#define RVN_SPIN_DRAG_THRESHOLD 3.0f
#define RVN_SPIN_PIXELS_PER_STEP 4.0f
/* holding a button: the first repeat after this long, then one step per tick */
#define RVN_SPIN_REPEAT_DELAY 0.4
#define RVN_SPIN_REPEAT_INTERVAL 0.05

typedef struct rvn_spin_box_t {
	rvn_widget_t base;
	rvn_textedit_t edit;
	double value;
	double minimum;
	double maximum;
	double step;
	int decimals;
	int editing;
	int dragging;
	/** What the wheel turned that did not make a step yet (a trackpad turns it by fractions). */
	float wheel_rest;
	float press_x;
	double press_value;
	/* the button under the pointer (+1 up, -1 down, 0 none) */
	int hot;
	/** Rspin_box_set_buttons: the looks of Raven draw step buttons too. */
	int buttons;
	/* the button held down (+1 / -1, 0 none), since when, and the timer repeating its step */
	int held;
	double held_since;
	Rid repeat_timer;
	RSpinBoxChangedCallback callback;
	void* user_data;
} rvn_spin_box_t;

static void rvn_spin_box_init(rvn_widget_t* widget) {
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	rvn_textedit_init(&spin->edit);
	spin->minimum = -1e30;
	spin->maximum = 1e30;
	spin->step = 1.0;
	spin->decimals = 2;
	spin->repeat_timer = R_INVALID_ID;
	widget->cursor = R_CURSOR_RESIZE_H;
}

static void rvn_spin_box_stop_repeat(rvn_spin_box_t* spin) {
	if (spin->repeat_timer != R_INVALID_ID && Rtimer_is_valid(spin->repeat_timer)) Rtimer_destroy(spin->repeat_timer);
	spin->repeat_timer = R_INVALID_ID;
}

static void rvn_spin_box_destroy(rvn_widget_t* widget) {
	rvn_spin_box_stop_repeat((rvn_spin_box_t*)widget);
	rvn_textedit_free(&((rvn_spin_box_t*)widget)->edit);
}

static void rvn_spin_box_format(const rvn_spin_box_t* spin, char* buffer, size_t size) {
	snprintf(buffer, size, "%.*f", spin->decimals, spin->value);
}

static void rvn_spin_box_set(rvn_widget_t* widget, double value, int notify) {
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	double low = spin->minimum < spin->maximum ? spin->minimum : spin->maximum;
	double high = spin->minimum < spin->maximum ? spin->maximum : spin->minimum;
	if (value != value) return; /* NaN */
	if (value < low) value = low;
	if (value > high) value = high;
	if (value == spin->value) return;
	spin->value = value;
	rvn_widget_invalidate_paint(widget);
	if (notify) {
		if (spin->callback) spin->callback(widget->id, value, spin->user_data);
		if (rvn_widget_alive(widget)) rvn_widget_fire_action(widget);
	}
}

/*
 * The buttons of the platforms, on the right: Windows (NumberBox) up then
 * down, side by side in the field; GNOME (SpinButton) minus then plus, in
 * the field; macOS a stepper next to the field, up above down. Their width
 * each (the stepper: its whole width). The looks of Raven drag, and draw
 * buttons only when asked (Buttons): down at the left end, up at the right.
 */
static float rvn_spin_box_button_width(const rvn_widget_t* widget) {
	switch (rvn_widget_family(widget)) {
		case RVN_FAMILY_WINDOWS: return rvn_minf(26.0f, floorf(widget->rect.w * 0.22f));
		case RVN_FAMILY_GNOME: return rvn_minf(rvn_widget_metric(widget, R_METRIC_CONTROL_HEIGHT), floorf(widget->rect.w * 0.24f));
		case RVN_FAMILY_MACOS: return 15.0f;
		default:
			if (!((const rvn_spin_box_t*)widget)->buttons) return 0.0f;
			return rvn_minf(widget->rect.h, floorf(widget->rect.w * 0.25f));
	}
}

/* The field itself: all the widget, but the stepper of macOS. */
static rvn_rect_t rvn_spin_box_field(const rvn_widget_t* widget) {
	if (rvn_widget_family(widget) == RVN_FAMILY_MACOS) return rvn_rect(0.0f, 0.0f, rvn_maxf(0.0f, widget->rect.w - 19.0f), widget->rect.h);
	return rvn_rect(0.0f, 0.0f, widget->rect.w, widget->rect.h);
}

static rvn_rect_t rvn_spin_box_area(const rvn_widget_t* widget) {
	float px = rvn_widget_metric(widget, R_METRIC_PADDING_X) * 0.7f;
	float buttons = rvn_spin_box_button_width(widget) * 2.0f;
	if (rvn_widget_family(widget) == RVN_FAMILY_MACOS) return rvn_rect(5.0f, 0.0f, rvn_maxf(0.0f, rvn_spin_box_field(widget).w - 10.0f), widget->rect.h);
	if (rvn_widget_family(widget) == RVN_FAMILY_RAVEN && buttons > 0.0f) {
		/* between the two buttons */
		return rvn_rect(buttons * 0.5f + 2.0f, 0.0f, rvn_maxf(0.0f, widget->rect.w - buttons - 4.0f), widget->rect.h);
	}
	if (buttons > 0.0f) px = rvn_widget_metric(widget, R_METRIC_PADDING_X) - 1.0f;
	return rvn_rect(px, 0.0f, rvn_maxf(0.0f, widget->rect.w - px * 2.0f - buttons), widget->rect.h);
}

/* Where a button is: `up` 1 for the one that adds, 0 for the one that takes away. */
static rvn_rect_t rvn_spin_box_button_rect(const rvn_widget_t* widget, int up) {
	float width = rvn_spin_box_button_width(widget), h = widget->rect.h, w = widget->rect.w;
	switch (rvn_widget_family(widget)) {
		case RVN_FAMILY_RAVEN:
			/* down at the left end, up at the right end */
			return rvn_rect(up ? w - width : 0.0f, 0.0f, width, h);
		case RVN_FAMILY_MACOS:
			return rvn_rect(w - width, up ? 0.0f : floorf(h * 0.5f), width, floorf(h * 0.5f));
		case RVN_FAMILY_GNOME:
			/* minus, then plus at the end */
			return rvn_rect(w - width * (up ? 1.0f : 2.0f), 0.0f, width, h);
		default:
			return rvn_rect(w - width * (up ? 2.0f : 1.0f) - 2.0f, 4.0f, width - 2.0f, h - 8.0f);
	}
}

/* Which button is at (x, y): +1 the one that adds, -1 the other one, 0 none. */
static int rvn_spin_box_button_at(const rvn_widget_t* widget, float x, float y) {
	int up;
	if (rvn_spin_box_button_width(widget) <= 0.0f) return 0;
	for (up = 0; up < 2; up++) {
		rvn_rect_t rect = rvn_spin_box_button_rect(widget, up);
		if (x >= rect.x - 1.0f && x < rect.x + rect.w + 1.0f && y >= rect.y && y < rect.y + rect.h) return up ? 1 : -1;
	}
	return 0;
}

static void rvn_spin_box_begin_edit(rvn_widget_t* widget, int select_all) {
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	char buffer[64];
	if (spin->editing) return;
	rvn_spin_box_format(spin, buffer, sizeof(buffer));
	rvn_textedit_set_text(&spin->edit, buffer);
	if (select_all) rvn_textedit_select_all(&spin->edit);
	else spin->edit.caret = spin->edit.anchor = 0;
	rvn_textedit_set_focused(&spin->edit, widget, R_TRUE);
	spin->editing = R_TRUE;
	widget->cursor = R_CURSOR_IBEAM;
}

static void rvn_spin_box_end_edit(rvn_widget_t* widget, int apply) {
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	if (!spin->editing) return;
	spin->editing = R_FALSE;
	widget->cursor = R_CURSOR_RESIZE_H;
	rvn_textedit_set_focused(&spin->edit, widget, R_FALSE);
	if (apply) {
		char* end = NULL;
		double value;
		/* accept a decimal comma as well */
		char* text = rvn_strdup(spin->edit.text);
		char* comma = strchr(text, ',');
		if (comma) *comma = '.';
		value = strtod(text, &end);
		if (end != text) rvn_spin_box_set(widget, value, R_TRUE);
		rvn_free(text);
	}
	if (rvn_widget_alive(widget)) rvn_widget_invalidate_paint(widget);
}

static rvn_vec2_t rvn_spin_box_measure(rvn_widget_t* widget) {
	return rvn_vec2(80.0f, rvn_widget_metric(widget, R_METRIC_CONTROL_HEIGHT));
}

static void rvn_spin_box_paint(rvn_widget_t* widget, RPainter* painter) {
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	rvn_rect_t rect = rvn_rect(0.0f, 0.0f, widget->rect.w, widget->rect.h);
	int focused = (widget->flags & RVN_WF_FOCUSED) != 0;
	rvn_color_t fill = rvn_widget_color(widget, R_COLOR_INPUT);
	rvn_color_t text = rvn_widget_text_color(widget, painter);
	char buffer[64];

	if (!painter->enabled) fill = rvn_color_fade(fill, 0.5f);
	if (rvn_widget_family(widget) != RVN_FAMILY_RAVEN) {
		/* a field of a platform, the value on the left, its buttons on the right (see rvn_spin_box_button_rect) */
		const int family = rvn_widget_family(widget);
		int hovered = (widget->flags & RVN_WF_HOVERED) && painter->enabled;
		rvn_rect_t field = rvn_spin_box_field(widget);
		int hot = 0, up;
		rvn_part_look_t look;
		rvn_part_look_eased(widget, RVN_PART_BODY, rvn_widget_states(widget, painter, hovered, R_FALSE),
			rvn_widget_hover(widget, painter, hovered), 0.0f, rvn_platform_field_look, NULL, &look);
		rvn_paint_part(painter, field, &look);
		rvn_platform_paint_field_focus(painter, widget, field, focused ? 1.0f : 0.0f, look.radius);
		if (hovered) hot = spin->hot;
		if (family == RVN_FAMILY_MACOS) {
			/* the stepper: one small button cut in two */
			rvn_rect_t stepper = rvn_rect(rect.w - 15.0f, floorf((rect.h - 22.0f) * 0.5f), 15.0f, rvn_minf(22.0f, rect.h));
			rvn_part_look_t box;
			rvn_part_look(widget, RVN_PART_ARROW, rvn_widget_states(widget, painter, R_FALSE, R_FALSE), rvn_platform_button_look, NULL, &box);
			rvn_paint_part(painter, stepper, &box);
			rvn_paint_rect(painter, rvn_rect(stepper.x + 2.0f, stepper.y + floorf(stepper.h * 0.5f), stepper.w - 4.0f, 1.0f),
				rvn_widget_color(widget, R_COLOR_SEPARATOR));
		}
		for (up = 1; up >= 0; up--) {
			rvn_rect_t button = rvn_spin_box_button_rect(widget, up);
			uint32_t states = rvn_widget_states(widget, painter, hot == (up ? 1 : -1), R_FALSE) | RVN_STATE_FLAT;
			rvn_color_t glyph = painter->enabled ? rvn_platform_secondary(widget) : text;
			float cx = button.x + button.w * 0.5f, cy = button.y + button.h * 0.5f;
			rvn_part_look_t arrow;
			if (family != RVN_FAMILY_MACOS) {
				rvn_part_look(widget, RVN_PART_ARROW, states, rvn_platform_button_look, NULL, &arrow);
				if (family == RVN_FAMILY_GNOME) arrow.radius = rvn_widget_metric(widget, R_METRIC_CORNER_RADIUS);
				rvn_paint_part(painter, button, &arrow);
				if (rvn_color_a(arrow.foreground) && family == RVN_FAMILY_GNOME) glyph = arrow.foreground;
			}
			if (family == RVN_FAMILY_GNOME) {
				/* list-remove and list-add, the symbolic icons */
				rvn_paint_line(painter, cx - 6.0f, cy, cx + 6.0f, cy, 1.5f, glyph);
				if (up) rvn_paint_line(painter, cx, cy - 6.0f, cx, cy + 6.0f, 1.5f, glyph);
			} else if (family == RVN_FAMILY_MACOS) {
				rvn_platform_paint_chevron(painter, widget, cx, cy + (up ? 1.0f : -1.0f), 9.0f, up ? -1.5707964f : 1.5707964f,
					hot == (up ? 1 : -1) ? rvn_widget_color(widget, R_COLOR_TEXT) : glyph);
			} else {
				rvn_platform_paint_chevron(painter, widget, cx, cy, 12.0f, up ? -1.5707964f : 1.5707964f, glyph);
			}
		}
		if (spin->editing) {
			rvn_textedit_paint(&spin->edit, widget, painter, rvn_spin_box_area(widget), R_INVALID_ID, 0.0f, text, R_TRUE);
			return;
		}
		rvn_spin_box_format(spin, buffer, sizeof(buffer));
		rvn_paint_push_clip(painter, rvn_spin_box_area(widget));
		rvn_paint_text_in(painter, R_INVALID_ID, rvn_widget_font_size(widget, 0.0f), rvn_spin_box_area(widget), 0.0f, buffer, -1, text);
		rvn_paint_pop_clip(painter);
		return;
	}
	if (rvn_widget_glass(widget)) {
		float radius = rvn_control_radius(widget, rect.h);
		rvn_paint_surface(painter, widget, rect, radius, RVN_SURFACE_INPUT, 0.0f, 0.0f);
		if (focused) rvn_paint_box(painter, rect, radius, 0, 1.5f, rvn_widget_color(widget, R_COLOR_FOCUS));
	} else {
		rvn_paint_box(painter, rect, rvn_widget_metric(widget, R_METRIC_CORNER_RADIUS), fill,
			rvn_widget_metric(widget, R_METRIC_BORDER_WIDTH), rvn_widget_color(widget, focused ? R_COLOR_FOCUS : R_COLOR_BORDER));
	}
	if (rvn_spin_box_button_width(widget) > 0.0f) {
		/* the step buttons: a chevron each, a fill when hovered or held, a line between them and the value */
		int hovered = (widget->flags & RVN_WF_HOVERED) && painter->enabled;
		float inset = rvn_maxf(1.0f, rvn_widget_metric(widget, R_METRIC_BORDER_WIDTH));
		float radius = rvn_maxf(0.0f, rvn_widget_metric(widget, R_METRIC_CORNER_RADIUS) - inset);
		int up;
		for (up = 0; up < 2; up++) {
			rvn_rect_t button = rvn_spin_box_button_rect(widget, up);
			int sign = up ? 1 : -1;
			rvn_rect_t inner = rvn_rect(button.x + inset, button.y + inset, rvn_maxf(0.0f, button.w - inset * 2.0f), rvn_maxf(0.0f, button.h - inset * 2.0f));
			if (painter->enabled && spin->held == sign && spin->hot == sign) {
				rvn_paint_box(painter, inner, radius, rvn_widget_color(widget, R_COLOR_CONTROL_PRESSED), 0.0f, 0);
			} else if (hovered && spin->hot == sign) {
				rvn_paint_box(painter, inner, radius, rvn_widget_color(widget, R_COLOR_CONTROL_HOVERED), 0.0f, 0);
			}
			rvn_paint_rect(painter, rvn_rect(up ? button.x : button.x + button.w - 1.0f, button.y + 5.0f, 1.0f, rvn_maxf(0.0f, button.h - 10.0f)),
				rvn_widget_color(widget, R_COLOR_SEPARATOR));
			rvn_paint_icon(painter, up ? RVN_ICON_CHEVRON_UP : RVN_ICON_CHEVRON_DOWN, button.x + button.w * 0.5f, button.y + button.h * 0.5f, 7.0f, text);
		}
	}
	if (spin->editing) {
		rvn_textedit_paint(&spin->edit, widget, painter, rvn_spin_box_area(widget), R_INVALID_ID, 0.0f, text, R_TRUE);
		return;
	}
	rvn_spin_box_format(spin, buffer, sizeof(buffer));
	{
		rvn_rect_t area = rvn_spin_box_button_width(widget) > 0.0f ? rvn_spin_box_area(widget) : rect;
		rvn_paint_push_clip(painter, area);
		rvn_paint_text_in(painter, R_INVALID_ID, rvn_widget_font_size(widget, 0.0f), area, 0.5f, buffer, -1, text);
		rvn_paint_pop_clip(painter);
	}
}

/* Holding a button: after a pause, its step again on every tick while the pointer stays on it. */
static void rvn_spin_box_repeat_tick(Rid timer, void* user_data) {
	rvn_widget_t* widget = rvn_widget_get((Rid)(uintptr_t)user_data);
	rvn_spin_box_t* spin;
	RVN_UNUSED(timer);
	if (!widget || widget->cls->type != R_WIDGET_SPIN_BOX) return;
	spin = (rvn_spin_box_t*)widget;
	if (!spin->held) {
		rvn_spin_box_stop_repeat(spin);
		return;
	}
	if (rvn_clock_seconds() - spin->held_since < RVN_SPIN_REPEAT_DELAY || spin->hot != spin->held) return;
	rvn_spin_box_set(widget, spin->value + (spin->held > 0 ? spin->step : -spin->step), R_TRUE);
}

static void rvn_spin_box_release(rvn_widget_t* widget) {
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	spin->held = 0;
	rvn_spin_box_stop_repeat(spin);
	rvn_widget_invalidate_paint(widget);
}

static int rvn_spin_box_event(rvn_widget_t* widget, const REvent* event) {
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	rvn_rect_t area = rvn_spin_box_area(widget);
	int flags;

	switch (event->type) {
		case R_EVENT_FOCUS_GAINED:
			/* reaching the field with Tab starts typing right away */
			if (widget->window && widget->window->focus_visible) rvn_spin_box_begin_edit(widget, R_TRUE);
			return R_TRUE;
		case R_EVENT_FOCUS_LOST:
			rvn_spin_box_end_edit(widget, R_TRUE);
			return R_TRUE;
		case R_EVENT_MOUSE_DOWN:
			if (event->button != R_MOUSE_LEFT) return R_FALSE;
			/* the buttons step the value, and step again while held */
			{
				int button = rvn_spin_box_button_at(widget, event->local_x, event->local_y);
				if (button) {
					Rid id = widget->id;
					if (spin->editing) rvn_spin_box_end_edit(widget, R_TRUE);
					if (!rvn_widget_alive(widget)) return R_TRUE;
					rvn_widget_capture_mouse(widget);
					spin->hot = spin->held = button;
					spin->held_since = rvn_clock_seconds();
					rvn_spin_box_stop_repeat(spin);
					spin->repeat_timer = Rtimer_create(RVN_SPIN_REPEAT_INTERVAL, R_TRUE, rvn_spin_box_repeat_tick, (void*)(uintptr_t)id);
					rvn_widget_invalidate_paint(widget);
					rvn_spin_box_set(widget, spin->value + (button > 0 ? spin->step : -spin->step), R_TRUE);
					return R_TRUE;
				}
			}
			rvn_widget_capture_mouse(widget);
			if (spin->editing) {
				rvn_textedit_mouse_down(&spin->edit, widget, R_INVALID_ID, 0.0f, event->local_x - area.x,
					event->clicks, (event->modifiers & R_MOD_SHIFT) != 0);
			} else {
				widget->flags |= RVN_WF_PRESSED;
				spin->dragging = R_FALSE;
				spin->press_x = event->x;
				spin->press_value = spin->value;
			}
			rvn_widget_invalidate_paint(widget);
			return R_TRUE;
		case R_EVENT_MOUSE_MOVE:
			if (!rvn_widget_has_mouse(widget)) {
				/* (the release went elsewhere) */
				if (spin->held) rvn_spin_box_release(widget);
				spin->edit.mouse_selecting = R_FALSE;
				spin->dragging = R_FALSE;
				widget->flags &= ~RVN_WF_PRESSED;
			}
			{
				int hot = rvn_spin_box_button_at(widget, event->local_x, event->local_y);
				if (hot != spin->hot) {
					spin->hot = hot;
					rvn_widget_invalidate_paint(widget);
				}
				/* a button is clicked, not scrubbed */
				widget->cursor = hot ? R_CURSOR_ARROW : (spin->editing ? R_CURSOR_IBEAM : R_CURSOR_RESIZE_H);
			}
			if (spin->held) return R_TRUE;
			if (spin->editing) {
				if (!spin->edit.mouse_selecting) return R_FALSE;
				rvn_textedit_mouse_drag(&spin->edit, widget, R_INVALID_ID, 0.0f, event->local_x - area.x);
				rvn_widget_invalidate_paint(widget);
				return R_TRUE;
			}
			if (!(widget->flags & RVN_WF_PRESSED)) return R_FALSE;
			if (!spin->dragging && fabsf(event->x - spin->press_x) > RVN_SPIN_DRAG_THRESHOLD) spin->dragging = R_TRUE;
			if (spin->dragging) {
				/* Shift scrubs ten times finer */
				double scale = (event->modifiers & R_MOD_SHIFT) ? 0.1 : 1.0;
				double steps = floor((double)(event->x - spin->press_x) / RVN_SPIN_PIXELS_PER_STEP);
				rvn_spin_box_set(widget, spin->press_value + steps * spin->step * scale, R_TRUE);
			}
			return R_TRUE;
		case R_EVENT_MOUSE_UP:
			if (event->button != R_MOUSE_LEFT) return R_FALSE;
			rvn_widget_release_mouse(widget);
			if (spin->held) {
				rvn_spin_box_release(widget);
				return R_TRUE;
			}
			if (spin->editing) {
				spin->edit.mouse_selecting = R_FALSE;
				return R_TRUE;
			}
			if (!(widget->flags & RVN_WF_PRESSED)) return R_FALSE;
			widget->flags &= ~RVN_WF_PRESSED;
			/* a click without a drag switches to typing */
			if (!spin->dragging) rvn_spin_box_begin_edit(widget, R_TRUE);
			spin->dragging = R_FALSE;
			rvn_widget_invalidate_paint(widget);
			return R_TRUE;
		case R_EVENT_MOUSE_LEAVE:
			if (spin->hot && !spin->held) {
				spin->hot = 0;
				rvn_widget_invalidate_paint(widget);
			}
			return R_FALSE;
		case R_EVENT_MOUSE_WHEEL:
			/* only a focused field steps with the wheel: it must not hijack the scrolling of a panel */
			if (!(widget->flags & RVN_WF_FOCUSED) || spin->editing || event->wheel_y == 0.0f) return R_FALSE;
			{
				/* a step per notch: the small turns of a trackpad add up to one */
				int steps = rvn_wheel_notches(&spin->wheel_rest, event->wheel_y);
				if (steps != 0) rvn_spin_box_set(widget, spin->value + (double)steps * spin->step, R_TRUE);
			}
			return R_TRUE;
		case R_EVENT_KEY_DOWN:
			if (spin->editing) {
				if (event->key == R_KEY_ESCAPE) {
					rvn_spin_box_end_edit(widget, R_FALSE);
					return R_TRUE;
				}
				flags = rvn_textedit_key(&spin->edit, event);
				if (flags & RVN_TEXTEDIT_COMMITTED) rvn_spin_box_end_edit(widget, R_TRUE);
				else if (flags) rvn_widget_invalidate_paint(widget);
				return flags != 0;
			}
			switch (event->key) {
				case R_KEY_UP:
				case R_KEY_RIGHT:
					rvn_spin_box_set(widget, spin->value + spin->step, R_TRUE);
					return R_TRUE;
				case R_KEY_DOWN:
				case R_KEY_LEFT:
					rvn_spin_box_set(widget, spin->value - spin->step, R_TRUE);
					return R_TRUE;
				case R_KEY_ENTER:
				case R_KEY_KP_ENTER:
					rvn_spin_box_begin_edit(widget, R_TRUE);
					return R_TRUE;
				default:
					return R_FALSE;
			}
		case R_EVENT_TEXT:
			/* typing a number starts an edit that replaces the value */
			if (!spin->editing) {
				uint32_t c = event->codepoint;
				if (!((c >= '0' && c <= '9') || c == '-' || c == '.' || c == ',')) return R_FALSE;
				rvn_spin_box_begin_edit(widget, R_TRUE);
			}
			if (rvn_textedit_input(&spin->edit, event->codepoint)) rvn_widget_invalidate_paint(widget);
			return R_TRUE;
		default:
			return R_FALSE;
	}
}

static int rvn_spin_box_set_attribute(rvn_widget_t* widget, const char* name, const char* value) {
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	float number;
	if (RVN_ATTR("Buttons")) {
		int on;
		if (!rvn_parse_bool(value, &on)) return R_FALSE;
		Rspin_box_set_buttons(widget->id, on);
		return R_TRUE;
	}
	if (!rvn_parse_float(value, &number)) return R_FALSE;
	if (RVN_ATTR("Min")) spin->minimum = number;
	else if (RVN_ATTR("Max")) spin->maximum = number;
	else if (RVN_ATTR("Step")) spin->step = number;
	else if (RVN_ATTR("Decimals")) spin->decimals = rvn_clampi((int)number, 0, 9);
	else if (RVN_ATTR("Value")) {
		rvn_spin_box_set(widget, number, R_FALSE);
		return R_TRUE;
	} else {
		return R_FALSE;
	}
	rvn_spin_box_set(widget, spin->value, R_FALSE);
	rvn_widget_invalidate_paint(widget);
	return R_TRUE;
}

const rvn_widget_class_t rvn_class_spin_box = {
	.type = R_WIDGET_SPIN_BOX,
	.name = "SpinBox",
	.size = sizeof(rvn_spin_box_t),
	.flags = RVN_CF_NO_CHILDREN | RVN_CF_FOCUSABLE | RVN_CF_SURFACE,
	.init = rvn_spin_box_init,
	.destroy = rvn_spin_box_destroy,
	.measure = rvn_spin_box_measure,
	.paint = rvn_spin_box_paint,
	.event = rvn_spin_box_event,
	.set_attribute = rvn_spin_box_set_attribute
};

void Rspin_box_set_range(Rid id, double minimum, double maximum) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_SPIN_BOX);
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	spin->minimum = minimum;
	spin->maximum = maximum;
	rvn_spin_box_set(widget, spin->value, R_FALSE);
}

void Rspin_box_set_value(Rid id, double value) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_SPIN_BOX);
	rvn_spin_box_set(widget, value, R_FALSE);
}

double Rspin_box_get_value(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_SPIN_BOX, 0.0);
	return ((rvn_spin_box_t*)widget)->value;
}

void Rspin_box_get_range(Rid id, double* minimum, double* maximum, double* step) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_SPIN_BOX);
	if (minimum) *minimum = ((rvn_spin_box_t*)widget)->minimum;
	if (maximum) *maximum = ((rvn_spin_box_t*)widget)->maximum;
	if (step) *step = ((rvn_spin_box_t*)widget)->step;
}

void Rspin_box_set_step(Rid id, double step) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_SPIN_BOX);
	((rvn_spin_box_t*)widget)->step = step;
}

void Rspin_box_set_decimals(Rid id, int decimals) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_SPIN_BOX);
	((rvn_spin_box_t*)widget)->decimals = rvn_clampi(decimals, 0, 9);
	rvn_widget_invalidate_paint(widget);
}

void Rspin_box_set_changed_callback(Rid id, RSpinBoxChangedCallback callback, void* user_data) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_SPIN_BOX);
	((rvn_spin_box_t*)widget)->callback = callback;
	((rvn_spin_box_t*)widget)->user_data = user_data;
}

void Rspin_box_set_buttons(Rid id, int buttons) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_SPIN_BOX);
	rvn_spin_box_t* spin = (rvn_spin_box_t*)widget;
	spin->buttons = buttons != 0;
	spin->hot = 0;
	if (!spin->buttons && spin->held && rvn_widget_family(widget) == RVN_FAMILY_RAVEN) rvn_spin_box_release(widget);
	rvn_widget_invalidate_paint(widget);
}

int Rspin_box_get_buttons(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_SPIN_BOX, R_FALSE);
	return ((rvn_spin_box_t*)widget)->buttons;
}
