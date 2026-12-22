/**
 * Raven - widgets/text_input.c
 * TextInput (Slate SEditableTextBox): single-line text field with caret,
 * selection, clipboard and placeholder.
 */

#include "common.h"
#include "../render/renderer.h"
#include "search.h"

typedef struct rvn_text_input_t {
	rvn_widget_t base;
	rvn_textedit_t edit;
	char* placeholder;
	RTextChangedCallback changed;
	void* changed_user;
	RTextChangedCallback committed;
	void* committed_user;
	RTextInputType input_type;
	RReturnKey return_key;
	/** Room kept free at the right of the text (rvn_text_input_set_inset). */
	float inset;
	/** A search field (rvn_text_input_set_search): a magnifier before the text, a cross after it. */
	int search;
	Rid icon;
	/** Spell checking (off by default) and the misspelled words of the text. */
	rvn_spelling_t spelling;
	rvn_spell_line_t spell_line;
} rvn_text_input_t;

static void rvn_text_input_spell_replace(rvn_widget_t* widget, int line, int from, int to, const char* word, const char* text);

static void rvn_text_input_init(rvn_widget_t* widget) {
	rvn_textedit_init(&((rvn_text_input_t*)widget)->edit);
	((rvn_text_input_t*)widget)->input_type = R_TEXT_INPUT_TYPE_TEXT;
	((rvn_text_input_t*)widget)->return_key = R_RETURN_KEY_DEFAULT;
	widget->cursor = R_CURSOR_IBEAM;
	((rvn_text_input_t*)widget)->spelling.replace = rvn_text_input_spell_replace;
}

static void rvn_text_input_destroy(rvn_widget_t* widget) {
	rvn_text_input_t* input = (rvn_text_input_t*)widget;
	rvn_textedit_free(&input->edit);
	rvn_free(input->placeholder);
	rvn_spelling_free(&input->spelling);
	rvn_spell_line_free(&input->spell_line);
}

/* Room of the magnifier and of the cross of a search field. */
static float rvn_text_input_glyph(const rvn_widget_t* widget) {
	return rvn_widget_font_size(widget, 0.0f) + 8.0f;
}

/* Is a point on the cross that empties a search field? */
static int rvn_text_input_on_cross(const rvn_widget_t* widget, float x) {
	const rvn_text_input_t* input = (const rvn_text_input_t*)widget;
	float room = rvn_text_input_glyph(widget) + 6.0f;
	if (!input->search || input->edit.length == 0 || input->edit.read_only) return R_FALSE;
	return rvn_widget_is_rtl(widget) ? x < room : x >= widget->rect.w - room;
}

/* The magnifier, and the cross once something is typed. */
static void rvn_text_input_paint_search(rvn_widget_t* widget, RPainter* painter, rvn_rect_t area) {
	static const float uv[4] = { 0.0f, 0.0f, 1.0f, 1.0f };
	const rvn_text_input_t* input = (const rvn_text_input_t*)widget;
	float room = rvn_text_input_glyph(widget), size = rvn_widget_font_size(widget, 0.0f) + 1.0f, middle = widget->rect.h * 0.5f;
	float left = area.x - room * 0.5f - 2.0f, right = area.x + area.w + room * 0.5f + 2.0f;
	rvn_color_t color = rvn_widget_color(widget, R_COLOR_TEXT_PLACEHOLDER);
	int rtl = rvn_widget_is_rtl(widget);
	float x = rtl ? right : left;
	if (input->icon != R_INVALID_ID) {
		rvn_paint_image(painter, rvn_rect(x - size * 0.5f, middle - size * 0.5f, size, size), input->icon, uv,
			rvn_icon_tint(input->icon, R_FALSE, color, rvn_rgba(1.0f, 1.0f, 1.0f, 1.0f)), 0.0f);
	}
	if (input->edit.length > 0 && !input->edit.read_only)
		rvn_paint_icon(painter, RVN_ICON_CROSS, rtl ? left : right, middle, 8.0f, rvn_color_fade(rvn_widget_text_color(widget, painter), 0.7f));
}

static rvn_rect_t rvn_text_input_area(const rvn_widget_t* widget) {
	/* (Windows: the text starts 10 from the edge) */
	float px = rvn_widget_family(widget) == RVN_FAMILY_WINDOWS ? rvn_widget_metric(widget, R_METRIC_PADDING_X) - 1.0f :
		rvn_widget_family(widget) == RVN_FAMILY_MACOS ? 5.0f : rvn_widget_family(widget) == RVN_FAMILY_GNOME ? 9.0f :
		rvn_widget_metric(widget, R_METRIC_PADDING_X) * 0.7f;
	float inset = ((const rvn_text_input_t*)widget)->inset;
	if (((const rvn_text_input_t*)widget)->search) {
		/* (from right to left: the magnifier is at the right) */
		float before = rvn_text_input_glyph(widget), after = before;
		return rvn_rect(px + before, 0.0f, rvn_maxf(0.0f, widget->rect.w - px * 2.0f - before - after), widget->rect.h);
	}
	return rvn_rect(px, 0.0f, rvn_maxf(0.0f, widget->rect.w - px * 2.0f - inset), widget->rect.h);
}

static rvn_vec2_t rvn_text_input_measure(rvn_widget_t* widget) {
	return rvn_vec2(140.0f, rvn_widget_metric(widget, R_METRIC_CONTROL_HEIGHT));
}

static void rvn_text_input_paint(rvn_widget_t* widget, RPainter* painter) {
	rvn_text_input_t* input = (rvn_text_input_t*)widget;
	rvn_rect_t rect = rvn_rect(0.0f, 0.0f, widget->rect.w, widget->rect.h);
	rvn_rect_t area = rvn_text_input_area(widget);
	/* (a window in the background keeps its focused widget, but shows no focus or caret) */
	int focused = (widget->flags & RVN_WF_FOCUSED) != 0 && (!widget->window || widget->window->active);
	rvn_color_t fill = rvn_widget_color(widget, R_COLOR_INPUT);
	/* the focus ring closes in on the field instead of just appearing */
	float focus = rvn_paint_spring(painter, &widget->press, focused ? 1.0f : 0.0f, R_MOTION_BOUNCY);
	float lit = rvn_clampf(focus, 0.0f, 1.0f);
	rvn_color_t outline = rvn_color_mix(rvn_widget_color(widget, R_COLOR_BORDER), rvn_widget_color(widget, R_COLOR_FOCUS), lit);

	if (!painter->enabled) fill = rvn_color_fade(fill, 0.5f);
	if (rvn_widget_family(widget) != RVN_FAMILY_RAVEN) {
		/*
		 * a field of a platform: on Windows the bottom line darkens, and turns
		 * to the accent while typing; on GNOME a ring of the accent inside it,
		 * on macOS a ring around it
		 */
		int hovered = (widget->flags & RVN_WF_HOVERED) && painter->enabled;
		rvn_part_look_t look;
		rvn_part_look_eased(widget, RVN_PART_BODY, rvn_widget_states(widget, painter, hovered, R_FALSE),
			rvn_widget_hover(widget, painter, hovered), 0.0f, rvn_platform_field_look, NULL, &look);
		rvn_paint_part(painter, rect, &look);
		rvn_platform_paint_field_focus(painter, widget, rect, lit, look.radius);
	} else if (rvn_widget_glass(widget)) {
		/* a field of darker glass; the focus is a ring of the accent color */
		float radius = rvn_control_radius(widget, rect.h);
		rvn_paint_surface(painter, widget, rect, radius, RVN_SURFACE_INPUT, 0.0f, 0.0f);
		if (lit > 0.01f) {
			float away = (1.0f - focus) * 5.0f;
			rvn_paint_box(painter, rvn_rect(rect.x - away, rect.y - away, rect.w + away * 2.0f, rect.h + away * 2.0f),
				radius + away, 0, 1.5f, rvn_color_fade(rvn_widget_color(widget, R_COLOR_FOCUS), lit));
		}
	} else {
		rvn_part_look_t look;
		rvn_part_look_clear(&look);
		look.background = fill;
		look.border = outline;
		look.border_width = rvn_widget_metric(widget, R_METRIC_BORDER_WIDTH);
		look.radius = rvn_widget_metric(widget, R_METRIC_CORNER_RADIUS);
		rvn_part_apply_styles(widget, RVN_PART_BODY, rvn_widget_states(widget, painter, (widget->flags & RVN_WF_HOVERED) != 0, R_FALSE), &look);
		rvn_paint_part(painter, rect, &look);
		if (lit > 0.01f && lit < 0.99f) {
			float away = (1.0f - focus) * 4.0f;
			rvn_paint_box(painter, rvn_rect(rect.x - away, rect.y - away, rect.w + away * 2.0f, rect.h + away * 2.0f),
				rvn_widget_metric(widget, R_METRIC_CORNER_RADIUS) + away, 0, 1.0f,
				rvn_color_fade(rvn_widget_color(widget, R_COLOR_FOCUS), lit * (1.0f - lit) * 2.0f));
		}
	}
	if (input->search) rvn_text_input_paint_search(widget, painter, area);
	if (input->edit.length == 0 && input->placeholder && (!focused || rvn_widget_family(widget) != RVN_FAMILY_RAVEN) &&
		!(focused && rvn_widget_composition(widget, NULL, NULL))) {
		rvn_paint_push_clip(painter, area);
		rvn_paint_text_in(painter, R_INVALID_ID, rvn_widget_font_size(widget, 0.0f), area, 0.0f, input->placeholder, -1,
			rvn_widget_color(widget, R_COLOR_TEXT_PLACEHOLDER));
		rvn_paint_pop_clip(painter);
		/* (Windows keeps the placeholder while the caret blinks in the empty field) */
		if (!focused) return;
	}
	/* (a line of a field is short: it is checked again whenever it changed) */
	input->edit.spelling = NULL;
	if (rvn_spelling_active(&input->spelling) && !input->edit.password) {
		rvn_spell_line_update(&input->spell_line, &input->spelling, input->edit.text, input->edit.length);
		input->edit.spelling = &input->spell_line;
	}
	rvn_textedit_paint(&input->edit, widget, painter, area, R_INVALID_ID, 0.0f,
		rvn_widget_text_color(widget, painter), focused);
	if (focused) rvn_textedit_touch_ends(&input->edit, widget, painter, area, R_INVALID_ID, 0.0f);
}

/* Calls back after an edit. The text is copied: the callback may change it. */
static void rvn_text_input_notify(rvn_widget_t* widget, int flags) {
	rvn_text_input_t* input = (rvn_text_input_t*)widget;
	char* text;
	if (!(flags & (RVN_TEXTEDIT_CHANGED | RVN_TEXTEDIT_COMMITTED))) return;
	text = rvn_strdup(input->edit.text);
	if ((flags & RVN_TEXTEDIT_CHANGED) && input->changed) input->changed(widget->id, text, input->changed_user);
	if ((flags & RVN_TEXTEDIT_COMMITTED) && rvn_widget_alive(widget)) {
		if (input->committed) input->committed(widget->id, text, input->committed_user);
		if (rvn_widget_alive(widget)) rvn_widget_fire_action(widget);
	}
	rvn_free(text);
}

/* A right click on a misspelled word: the menu of its corrections. */
static int rvn_text_input_spell_menu(rvn_widget_t* widget, float x) {
	rvn_text_input_t* input = (rvn_text_input_t*)widget;
	int from, to;
	if (!rvn_spelling_active(&input->spelling) || input->edit.password) return R_FALSE;
	rvn_spell_line_update(&input->spell_line, &input->spelling, input->edit.text, input->edit.length);
	if (!rvn_spell_line_hit(&input->spell_line, rvn_textedit_offset_at(&input->edit, widget, R_INVALID_ID, 0.0f, x), &from, &to)) {
		return R_FALSE;
	}
	input->spelling.read_only = input->edit.read_only;
	return rvn_spelling_open_menu(&input->spelling, widget, input->edit.text, 0, from, to);
}

static void rvn_text_input_spell_replace(rvn_widget_t* widget, int line, int from, int to, const char* word, const char* text) {
	rvn_text_input_t* input = (rvn_text_input_t*)widget;
	RVN_UNUSED(line);
	/* (only if the word is still where the menu was opened) */
	if (input->edit.read_only || to > input->edit.length || (int)strlen(word) != to - from ||
		memcmp(input->edit.text + from, word, (size_t)(to - from)) != 0) {
		return;
	}
	rvn_widget_invalidate_paint(widget);
	if (rvn_textedit_replace(&input->edit, from, to, text)) rvn_text_input_notify(widget, RVN_TEXTEDIT_CHANGED);
}

static int rvn_text_input_event(rvn_widget_t* widget, const REvent* event) {
	rvn_text_input_t* input = (rvn_text_input_t*)widget;
	rvn_rect_t area = rvn_text_input_area(widget);
	int flags;

	switch (event->type) {
		case R_EVENT_FOCUS_GAINED:
			rvn_textedit_set_focused(&input->edit, widget, R_TRUE);
			/* reaching the field with Tab selects its content, like most toolkits */
			if (widget->window && widget->window->focus_visible) rvn_textedit_select_all(&input->edit);
			return R_TRUE;
		case R_EVENT_FOCUS_LOST:
			rvn_textedit_set_focused(&input->edit, widget, R_FALSE);
			return R_TRUE;
		case R_EVENT_MOUSE_DOWN:
			if (event->button != R_MOUSE_LEFT) return R_FALSE;
			if (rvn_text_input_on_cross(widget, event->local_x)) {
				rvn_textedit_set_text(&input->edit, "");
				rvn_widget_invalidate_paint(widget);
				rvn_text_input_notify(widget, RVN_TEXTEDIT_CHANGED);
				return R_TRUE;
			}
			rvn_textedit_mouse_down(&input->edit, widget, R_INVALID_ID, 0.0f, event->local_x - area.x,
				event->clicks, (event->modifiers & R_MOD_SHIFT) != 0);
			rvn_widget_capture_mouse(widget);
			rvn_widget_invalidate_paint(widget);
			return R_TRUE;
		case R_EVENT_MOUSE_MOVE:
			/* (the release went elsewhere) */
			if (input->edit.mouse_selecting && !rvn_widget_has_mouse(widget)) input->edit.mouse_selecting = R_FALSE;
			if (!input->edit.mouse_selecting) return R_FALSE;
			rvn_textedit_mouse_drag(&input->edit, widget, R_INVALID_ID, 0.0f, event->local_x - area.x);
			rvn_widget_invalidate_paint(widget);
			return R_TRUE;
		case R_EVENT_MOUSE_UP:
			if (event->button == R_MOUSE_RIGHT) return rvn_text_input_spell_menu(widget, event->local_x - area.x);
			if (event->button != R_MOUSE_LEFT) return R_FALSE;
			input->edit.mouse_selecting = R_FALSE;
			rvn_widget_release_mouse(widget);
			return R_TRUE;
		case R_EVENT_KEY_DOWN:
			flags = rvn_textedit_key(&input->edit, event);
			if (!flags) return R_FALSE;
			rvn_widget_invalidate_paint(widget);
			rvn_text_input_notify(widget, flags);
			return R_TRUE;
		case R_EVENT_TEXT:
			flags = rvn_textedit_input(&input->edit, event->codepoint);
			if (!flags) return R_FALSE;
			rvn_widget_invalidate_paint(widget);
			rvn_text_input_notify(widget, flags);
			return R_TRUE;
		default:
			return R_FALSE;
	}
}

static int rvn_parse_text_input_type(const char* value, RTextInputType* type) {
	static const struct { const char* name; RTextInputType type; } names[] = {
		{ "Text", R_TEXT_INPUT_TYPE_TEXT }, { "Email", R_TEXT_INPUT_TYPE_EMAIL }, { "Number", R_TEXT_INPUT_TYPE_NUMBER },
		{ "Decimal", R_TEXT_INPUT_TYPE_DECIMAL }, { "Phone", R_TEXT_INPUT_TYPE_PHONE }, { "Url", R_TEXT_INPUT_TYPE_URL },
		{ "Search", R_TEXT_INPUT_TYPE_SEARCH }
	};
	size_t i;
	for (i = 0; i < RVN_COUNT_OF(names); i++) {
		if (rvn_stricmp(value, names[i].name) == 0) { *type = names[i].type; return R_TRUE; }
	}
	return R_FALSE;
}

static int rvn_parse_return_key(const char* value, RReturnKey* key) {
	static const struct { const char* name; RReturnKey key; } names[] = {
		{ "Default", R_RETURN_KEY_DEFAULT }, { "Done", R_RETURN_KEY_DONE }, { "Go", R_RETURN_KEY_GO },
		{ "Next", R_RETURN_KEY_NEXT }, { "Search", R_RETURN_KEY_SEARCH }, { "Send", R_RETURN_KEY_SEND }
	};
	size_t i;
	for (i = 0; i < RVN_COUNT_OF(names); i++) {
		if (rvn_stricmp(value, names[i].name) == 0) { *key = names[i].key; return R_TRUE; }
	}
	return R_FALSE;
}

static int rvn_text_input_set_attribute(rvn_widget_t* widget, const char* name, const char* value) {
	rvn_text_input_t* input = (rvn_text_input_t*)widget;
	if (RVN_ATTR("Text")) {
		rvn_textedit_set_text(&input->edit, value);
	} else if (RVN_ATTR("Placeholder")) {
		rvn_str_set(&input->placeholder, value);
	} else if (RVN_ATTR("Password")) {
		if (!rvn_parse_bool(value, &input->edit.password)) return R_FALSE;
	} else if (RVN_ATTR("ReadOnly")) {
		if (!rvn_parse_bool(value, &input->edit.read_only)) return R_FALSE;
	} else if (RVN_ATTR("InputType")) {
		if (!rvn_parse_text_input_type(value, &input->input_type)) return R_FALSE;
	} else if (RVN_ATTR("ReturnKey")) {
		if (!rvn_parse_return_key(value, &input->return_key)) return R_FALSE;
	} else if (RVN_ATTR("MaxLength")) {
		if (!rvn_parse_int(value, &input->edit.max_chars)) return R_FALSE;
	} else if (RVN_ATTR("SpellCheck")) {
		if (!rvn_parse_bool(value, &input->spelling.enabled)) return R_FALSE;
	} else if (RVN_ATTR("SpellLanguage")) {
		rvn_spelling_set_language(&input->spelling, value);
	} else {
		return R_FALSE;
	}
	rvn_widget_invalidate_paint(widget);
	return R_TRUE;
}

/* ---- the selection with a finger, on phones (widget/text_touch.c) ---- */

static rvn_text_pos_t rvn_text_input_touch_position(rvn_widget_t* widget, float x, float y) {
	rvn_text_pos_t pos;
	RVN_UNUSED(y);
	pos.line = 0;
	pos.column = rvn_textedit_offset_at(&((rvn_text_input_t*)widget)->edit, widget, R_INVALID_ID, 0.0f, x - rvn_text_input_area(widget).x);
	return pos;
}

static void rvn_text_input_touch_get(rvn_widget_t* widget, rvn_text_pos_t* anchor, rvn_text_pos_t* caret) {
	const rvn_textedit_t* edit = &((rvn_text_input_t*)widget)->edit;
	anchor->line = caret->line = 0;
	anchor->column = edit->anchor;
	caret->column = edit->caret;
}

static void rvn_text_input_touch_set(rvn_widget_t* widget, rvn_text_pos_t anchor, rvn_text_pos_t caret) {
	rvn_text_input_set_selection(widget, anchor.column, caret.column);
}

static void rvn_text_input_touch_word(rvn_widget_t* widget, rvn_text_pos_t pos, rvn_text_pos_t* from, rvn_text_pos_t* to) {
	from->line = to->line = 0;
	rvn_textedit_word_at(&((rvn_text_input_t*)widget)->edit, pos.column, &from->column, &to->column);
}

static unsigned rvn_text_input_touch_state(rvn_widget_t* widget) {
	const rvn_textedit_t* edit = &((rvn_text_input_t*)widget)->edit;
	unsigned state = 0;
	if (!edit->read_only) state |= RVN_TEXT_TOUCH_EDITABLE;
	if (edit->password) state |= RVN_TEXT_TOUCH_SECRET;
	if (edit->length == 0) state |= RVN_TEXT_TOUCH_EMPTY;
	else if (rvn_mini(edit->anchor, edit->caret) == 0 && rvn_maxi(edit->anchor, edit->caret) == edit->length) state |= RVN_TEXT_TOUCH_ALL;
	return state;
}

static const rvn_text_touch_ops_t rvn_text_input_touch = {
	rvn_text_input_touch_position,
	rvn_text_input_touch_get,
	rvn_text_input_touch_set,
	rvn_text_input_touch_word,
	rvn_text_input_touch_state
};

const rvn_widget_class_t rvn_class_text_input = {
	.type = R_WIDGET_TEXT_INPUT,
	.name = "TextInput",
	.size = sizeof(rvn_text_input_t),
	.flags = RVN_CF_NO_CHILDREN | RVN_CF_FOCUSABLE | RVN_CF_SURFACE,
	.init = rvn_text_input_init,
	.destroy = rvn_text_input_destroy,
	.measure = rvn_text_input_measure,
	.paint = rvn_text_input_paint,
	.event = rvn_text_input_event,
	.set_attribute = rvn_text_input_set_attribute,
	.text_touch = &rvn_text_input_touch
};

void Rtext_input_set_text(Rid id, const char* text) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	if (rvn_textedit_set_text(&((rvn_text_input_t*)widget)->edit, text)) rvn_widget_invalidate_paint(widget);
}

const char* Rtext_input_get_text(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_TEXT_INPUT, "");
	return ((rvn_text_input_t*)widget)->edit.text;
}

void Rtext_input_set_placeholder(Rid id, const char* text) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	if (rvn_str_set(&((rvn_text_input_t*)widget)->placeholder, text)) rvn_widget_invalidate_paint(widget);
}

void Rtext_input_set_password(Rid id, int password) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	((rvn_text_input_t*)widget)->edit.password = password != 0;
	rvn_widget_invalidate_paint(widget);
}

int Rtext_input_is_password(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_TEXT_INPUT, R_FALSE);
	return ((rvn_text_input_t*)widget)->edit.password != 0;
}

int Rtext_input_is_read_only(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_TEXT_INPUT, R_FALSE);
	return ((rvn_text_input_t*)widget)->edit.read_only != 0;
}

void Rtext_input_set_read_only(Rid id, int read_only) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	((rvn_text_input_t*)widget)->edit.read_only = read_only != 0;
	rvn_widget_invalidate_paint(widget);
}

void Rtext_input_set_max_length(Rid id, int max_length) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	((rvn_text_input_t*)widget)->edit.max_chars = max_length > 0 ? max_length : 0;
}

void Rtext_input_select_all(Rid id) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	rvn_textedit_select_all(&((rvn_text_input_t*)widget)->edit);
	rvn_widget_invalidate_paint(widget);
}

void Rtext_input_set_spell_check(Rid id, int enabled) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	((rvn_text_input_t*)widget)->spelling.enabled = enabled != 0;
	rvn_widget_invalidate_paint(widget);
}

int Rtext_input_get_spell_check(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_TEXT_INPUT, R_FALSE);
	return ((rvn_text_input_t*)widget)->spelling.enabled != 0;
}

void Rtext_input_set_spell_language(Rid id, const char* language) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	if (rvn_spelling_set_language(&((rvn_text_input_t*)widget)->spelling, language)) rvn_widget_invalidate_paint(widget);
}

void Rtext_input_set_changed_callback(Rid id, RTextChangedCallback callback, void* user_data) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	((rvn_text_input_t*)widget)->changed = callback;
	((rvn_text_input_t*)widget)->changed_user = user_data;
}

void Rtext_input_set_committed_callback(Rid id, RTextChangedCallback callback, void* user_data) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	((rvn_text_input_t*)widget)->committed = callback;
	((rvn_text_input_t*)widget)->committed_user = user_data;
}

void Rtext_input_set_input_type(Rid id, RTextInputType type) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	if (type < R_TEXT_INPUT_TYPE_TEXT || type > R_TEXT_INPUT_TYPE_SEARCH) {
		rvn_error(R_ERROR_INVALID_ENUM, R_SEVERITY_ERROR, "Rtext_input_set_input_type: invalid type");
		return;
	}
	((rvn_text_input_t*)widget)->input_type = type;
}

RTextInputType Rtext_input_get_input_type(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_TEXT_INPUT, R_TEXT_INPUT_TYPE_TEXT);
	return ((rvn_text_input_t*)widget)->input_type;
}

void Rtext_input_set_return_key(Rid id, RReturnKey key) {
	RVN_WIDGET_VOID(widget, id, R_WIDGET_TEXT_INPUT);
	if (key < R_RETURN_KEY_DEFAULT || key > R_RETURN_KEY_SEND) {
		rvn_error(R_ERROR_INVALID_ENUM, R_SEVERITY_ERROR, "Rtext_input_set_return_key: invalid key");
		return;
	}
	((rvn_text_input_t*)widget)->return_key = key;
}

RReturnKey Rtext_input_get_return_key(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_TEXT_INPUT, R_RETURN_KEY_DEFAULT);
	return ((rvn_text_input_t*)widget)->return_key;
}

void rvn_text_input_set_selection(rvn_widget_t* widget, int start, int end) {
	rvn_textedit_set_selection(&((rvn_text_input_t*)widget)->edit, start, end);
	rvn_widget_invalidate_paint(widget);
}

void rvn_text_input_set_inset(rvn_widget_t* widget, float right) {
	((rvn_text_input_t*)widget)->inset = rvn_maxf(0.0f, right);
	rvn_widget_invalidate_paint(widget);
}

void rvn_text_input_set_search(rvn_widget_t* widget, int enabled) {
	((rvn_text_input_t*)widget)->search = enabled ? R_TRUE : R_FALSE;
	((rvn_text_input_t*)widget)->icon = enabled ? Ricon_get("search") : R_INVALID_ID;
	rvn_widget_invalidate_paint(widget);
}

/* ---------------------------------------------------------------------------
 *  The focused text input, for the text services of the system
 * ------------------------------------------------------------------------- */

static rvn_text_input_t* rvn_text_input_focused(Rid window_id, const char* function) {
	rvn_window_t* window = rvn_window_check(window_id, function);
	rvn_widget_t* focus;
	if (!window) return NULL;
	focus = window->focus;
	if (!focus || (focus->flags & RVN_WF_DEAD) || focus->cls->type != R_WIDGET_TEXT_INPUT) return NULL;
	return (rvn_text_input_t*)focus;
}

int Rwindow_get_text_input_info(Rid window, RTextInputInfo* info) {
	rvn_text_input_t* input;
	if (info) memset(info, 0, sizeof(*info));
	input = rvn_text_input_focused(window, __func__);
	if (!input) return R_FALSE;
	if (info) {
		info->type = input->input_type;
		info->return_key = input->return_key;
		info->password = input->edit.password != 0;
		info->read_only = input->edit.read_only != 0;
		info->max_length = input->edit.max_chars;
	}
	return R_TRUE;
}

const char* Rwindow_get_text_input_text(Rid window) {
	rvn_text_input_t* input = rvn_text_input_focused(window, __func__);
	return input ? input->edit.text : NULL;
}

int Rwindow_get_text_input_selection(Rid window, int* start, int* end) {
	rvn_text_input_t* input = rvn_text_input_focused(window, __func__);
	if (start) *start = 0;
	if (end) *end = 0;
	if (!input) return R_FALSE;
	if (start) *start = rvn_mini(input->edit.anchor, input->edit.caret);
	if (end) *end = rvn_maxi(input->edit.anchor, input->edit.caret);
	return R_TRUE;
}

int Rwindow_set_text_input_selection(Rid window, int start, int end) {
	rvn_text_input_t* input = rvn_text_input_focused(window, __func__);
	if (!input) return R_FALSE;
	rvn_textedit_set_selection(&input->edit, start, end);
	rvn_widget_invalidate_paint(&input->base);
	return R_TRUE;
}

int Rwindow_replace_text_input(Rid window, int start, int end, const char* text) {
	rvn_text_input_t* input = rvn_text_input_focused(window, __func__);
	if (!input || input->edit.read_only) return R_FALSE;
	rvn_widget_invalidate_paint(&input->base);
	if (rvn_textedit_replace(&input->edit, start, end, text)) rvn_text_input_notify(&input->base, RVN_TEXTEDIT_CHANGED);
	return R_TRUE;
}
