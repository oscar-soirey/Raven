/**
 * Raven - widgets/search.c
 * The search of the lists and of the containers: a field above the content
 * (Rwidget_set_searchable) or elsewhere in the window (SearchBar), and the
 * engine that both share.
 *
 * What the application knows does not change: an item that does not match
 * is not drawn, and keeps its index, its selection and its state. The items
 * are read a few milliseconds per frame (rvn_search_update), so a list of a
 * million rows fills in while the window goes on.
 */

#include "common.h"
#include "search.h"
#include "../core/accessibility.h"
#include "../render/bidi.h"

/** Seconds a search may take in a frame. */
#define RVN_SEARCH_SLICE 0.004
/** Items read between two looks at the clock. */
#define RVN_SEARCH_STEP 256
/** Between the field and the content. */
#define RVN_SEARCH_GAP 6.0f

typedef struct rvn_search_t {
	rvn_widget_t* owner;
	struct rvn_search_t* next;
	/** The field above the content, or NULL (only a SearchBar, or the application, gives the text). */
	rvn_widget_t* field;
	/** Said in the empty field; NULL: "Search", translated. */
	char* placeholder;
	char* text;
	/** The words of the text, one after the other, each ended by a 0. */
	char* buffer;
	const char* words[RVN_SEARCH_MAX_WORDS];
	int word_count;
	/** Words found in the item being read, a bit for each. */
	uint32_t found_words;

	/** Items shown, in order: those that match among the first `scanned`. */
	int* rows;
	uint32_t row_count;
	uint32_t row_cap;
	int scanned;
	/** What a class that filters itself found. */
	int found;
	int pending;
	int restart;
	/** The text changed: the scroll goes back to the top. (Not when only the content did.) */
	int fresh;
	/** `rows` are the items shown (a filter may do without them). */
	int mapped;

	RSearchCallback callback;
	void* callback_user;
	/** What the callback was last told: a count, or -1 for "tell it whatever the count". */
	int reported;
	int announce;
} rvn_search_t;

typedef struct rvn_search_bar_t {
	rvn_widget_t base;
	struct rvn_search_bar_t* next;
	rvn_widget_t* field;
	char* target_name;
	Rid target;
	char* placeholder;
} rvn_search_bar_t;

static rvn_widget_t* rvn_search_bar_target(rvn_search_bar_t* bar);
static void rvn_search_set_text(rvn_widget_t* widget, const char* text);

/* every search and every SearchBar (UI thread) */
static rvn_search_t* g_searches;
static rvn_search_bar_t* g_bars;
/* when the slice being done ends */
static double g_deadline;

static const char* rvn_search_tr(const char* key, const char* text) {
	return Rtr_exists(key) ? Rtr(key) : text;
}

/* ---------------------------------------------------------------------------
 *  What is shown
 * ------------------------------------------------------------------------- */

int rvn_search_active(const rvn_widget_t* widget) {
	return widget->search && widget->search->word_count > 0;
}

/* The items of the widget are numbered, and some may be left out. */
static int rvn_search_mapped(const rvn_widget_t* widget) {
	return rvn_search_active(widget) && (widget->cls->search->count || widget->search->mapped);
}

int rvn_search_shown(const rvn_widget_t* widget, int count) {
	return rvn_search_mapped(widget) ? (int)widget->search->row_count : count;
}

int rvn_search_row(const rvn_widget_t* widget, int position) {
	if (position < 0 || !rvn_search_mapped(widget)) return position;
	return position < (int)widget->search->row_count ? widget->search->rows[position] : -1;
}

/* The first place whose row is not before `row`. */
static int rvn_search_lower(const rvn_search_t* search, int row) {
	uint32_t from = 0, to = search->row_count;
	while (from < to) {
		uint32_t middle = from + (to - from) / 2;
		if (search->rows[middle] < row) from = middle + 1;
		else to = middle;
	}
	return (int)from;
}

int rvn_search_position(const rvn_widget_t* widget, int row) {
	return rvn_search_mapped(widget) ? rvn_search_lower(widget->search, row) : row;
}

int rvn_search_is_shown(const rvn_widget_t* widget, int row) {
	int at;
	if (row < 0) return R_FALSE;
	if (!rvn_search_mapped(widget)) return R_TRUE;
	at = rvn_search_lower(widget->search, row);
	return at < (int)widget->search->row_count && widget->search->rows[at] == row;
}

int rvn_search_move(const rvn_widget_t* widget, int row, int delta, int count) {
	int shown = rvn_search_shown(widget, count), position;
	if (shown <= 0) return -1;
	position = row < 0 ? -1 : rvn_search_position(widget, row);
	/* (a hidden row is just before its position: the first step down goes there) */
	if (delta > 0 && row >= 0 && !rvn_search_is_shown(widget, row)) position--;
	return rvn_search_row(widget, rvn_clampi(position + delta, 0, shown - 1));
}

/* ---------------------------------------------------------------------------
 *  Matching
 * ------------------------------------------------------------------------- */

static uint32_t rvn_search_all_words(const rvn_search_t* search) {
	return (1u << search->word_count) - 1u;
}

int rvn_search_text(rvn_widget_t* widget, const char* text) {
	rvn_search_t* search = widget->search;
	int i;
	if (!search) return R_TRUE;
	if (!text || !text[0]) return R_FALSE;
	for (i = 0; i < search->word_count; i++) {
		if (!(search->found_words & (1u << i)) && rvn_utf8_contains_folded(text, search->words[i])) search->found_words |= 1u << i;
	}
	return search->found_words == rvn_search_all_words(search);
}

void rvn_search_item_begin(rvn_widget_t* widget) {
	if (widget->search) widget->search->found_words = 0;
}

int rvn_search_item_found(const rvn_widget_t* widget) {
	return rvn_search_active(widget) && widget->search->found_words == rvn_search_all_words(widget->search);
}

int rvn_search_matches(const rvn_widget_t* widget, const char* text) {
	const rvn_search_t* search = widget->search;
	int i;
	if (!search || !text) return R_FALSE;
	for (i = 0; i < search->word_count; i++) {
		if (!rvn_utf8_contains_folded(text, search->words[i])) return R_FALSE;
	}
	return R_TRUE;
}

int rvn_search_late(void) {
	return rvn_clock_seconds() >= g_deadline;
}

void rvn_search_begin(rvn_widget_t* widget) {
	widget->search->mapped = R_TRUE;
	widget->search->row_count = 0;
}

void rvn_search_put(rvn_widget_t* widget, int row) {
	rvn_search_t* search = widget->search;
	RVN_ARRAY_RESERVE(search->rows, search->row_cap, search->row_count + 1);
	search->rows[search->row_count++] = row;
}

/* Is the item one to show? -1: the application changed the search, or the widget, from its callback. */
static int rvn_search_test(rvn_widget_t* widget, int row) {
	rvn_search_t* search = widget->search;
	rvn_search_item_begin(widget);
	widget->cls->search->read(widget, row);
	if (!rvn_widget_alive(widget) || widget->search != search) return -1;
	return search->found_words == rvn_search_all_words(search);
}

/* Reads items until the end or the end of the slice. R_FALSE when the widget or its search is gone. */
static int rvn_search_scan(rvn_widget_t* widget) {
	rvn_search_t* search = widget->search;
	int restart = search->restart, fresh = search->fresh, before, count, step = 0;
	search->fresh = R_FALSE;
	if (restart) {
		search->restart = R_FALSE;
		search->scanned = 0;
		search->row_count = 0;
	}
	before = (int)search->row_count;
	/* (the count is asked again each time: a callback may add or remove items) */
	while (search->scanned < (count = widget->cls->search->count(widget))) {
		int row = search->scanned, shown;
		shown = rvn_search_test(widget, row);
		if (shown < 0) return R_FALSE;
		/* searched again from the start, by the callback */
		if (search->restart) return R_TRUE;
		if (search->scanned != row) continue;
		if (shown) rvn_search_put(widget, row);
		search->scanned = row + 1;
		if (++step % RVN_SEARCH_STEP == 0 && rvn_search_late()) break;
	}
	search->pending = search->scanned < count;
	search->found = (int)search->row_count;
	if (restart || search->found != before) widget->cls->search->changed(widget, fresh);
	return R_TRUE;
}

/* The results, for the callback of the application and for a screen reader. */
static void rvn_search_report(rvn_widget_t* widget) {
	rvn_search_t* search = widget->search;
	rvn_widget_t* field = search->field;
	int active = search->word_count > 0, count = active ? search->found : -1;
	if (!field) {
		rvn_search_bar_t* bar;
		for (bar = g_bars; bar && !field; bar = bar->next) if (!(bar->base.flags & RVN_WF_DEAD) && bar->field && bar->target == widget->id) field = bar->field;
	}
	if (!search->pending && search->announce) {
		char text[64] = "";
		search->announce = R_FALSE;
		if (active && Rtr_exists("Raven.SearchResults.other")) snprintf(text, sizeof(text), "%s", Rtr_plural("Raven.SearchResults", count));
		else if (active) snprintf(text, sizeof(text), count == 1 ? "%d result" : "%d results", count);
		if (field) Rwidget_set_accessible_description(field->id, text);
		if (text[0] && widget->window) Raccessibility_announce(text, R_FALSE);
	}
	if (search->reported == count) return;
	search->reported = count;
	if (search->callback) {
		char* text = rvn_strdup(search->text ? search->text : "");
		search->callback(widget->id, text, count, search->callback_user);
		rvn_free(text);
	}
}

/* One slice of the search of a widget. */
static void rvn_search_step(rvn_widget_t* widget) {
	rvn_search_t* search = widget->search;
	const rvn_search_ops_t* ops = widget->cls->search;
	rvn_dispatch_begin();
	g_deadline = rvn_clock_seconds() + RVN_SEARCH_SLICE;
	if (search->word_count == 0) {
		/* no search any more: everything is back */
		int restart = search->restart;
		search->pending = search->restart = search->fresh = search->mapped = R_FALSE;
		search->row_count = 0;
		search->scanned = 0;
		search->found = 0;
		if (ops->filter) ops->filter(widget, R_TRUE, &search->found);
		if (restart) ops->changed(widget, R_TRUE);
	} else if (ops->count) {
		if (!rvn_search_scan(widget)) {
			rvn_dispatch_end();
			return;
		}
	} else {
		int restart = search->restart, fresh = search->fresh, before = search->found, done;
		search->restart = search->fresh = R_FALSE;
		/* (before the call: what the filter does may ask for another one) */
		search->pending = R_FALSE;
		done = ops->filter(widget, restart, &search->found);
		if (!rvn_widget_alive(widget) || widget->search != search) {
			rvn_dispatch_end();
			return;
		}
		if (!done) search->pending = R_TRUE;
		if (restart || before != search->found) ops->changed(widget, fresh);
	}
	rvn_widget_invalidate_paint(widget);
	rvn_search_report(widget);
	rvn_dispatch_end();
}

int rvn_search_pending(const rvn_window_t* window) {
	const rvn_search_t* search;
	for (search = g_searches; search; search = search->next) {
		if (search->owner->window != window) continue;
		if (search->pending) return R_TRUE;
	}
	return R_FALSE;
}

/* A SearchBar with a text whose target is new (a document that was just loaded, or loaded again). */
static void rvn_search_update_bars(rvn_window_t* window) {
	rvn_search_bar_t* bar = g_bars;
	while (bar) {
		rvn_widget_t* target;
		if (bar->base.window != window || (bar->base.flags & RVN_WF_DEAD) || !bar->field || rvn_widget_get(bar->target) || !Rtext_input_get_text(bar->field->id)[0] ||
			!(target = rvn_search_bar_target(bar))) {
			bar = bar->next;
			continue;
		}
		rvn_search_set_text(target, Rtext_input_get_text(bar->field->id));
		/* (its callback may have deleted any of them) */
		bar = g_bars;
		if (window->dead) return;
	}
}

void rvn_search_update(rvn_window_t* window) {
	rvn_search_t* search;
	Rid first[16];
	uint32_t count = 0, i;
	if (g_bars) rvn_search_update_bars(window);
	if (window->dead) return;
	for (search = g_searches; search && count < RVN_COUNT_OF(first); search = search->next) {
		rvn_widget_t* owner = search->owner;
		if (owner->window != window) continue;
		/* a text inside a container changed: its children are looked at again */
		if (search->word_count > 0 && owner->cls->search == &rvn_search_children && (owner->flags & RVN_WF_MEASURE_DIRTY)) search->pending = R_TRUE;
		if (search->pending) first[count++] = owner->id;
	}
	/* (by their handles: a callback may delete any of them) */
	for (i = 0; i < count; i++) {
		rvn_widget_t* owner = rvn_widget_get(first[i]);
		if (owner && owner->search && owner->search->pending) rvn_search_step(owner);
		if (window->dead) return;
	}
}

/* ---- told by the classes ---- */

void rvn_search_refresh(rvn_widget_t* widget) {
	if (!rvn_search_active(widget)) return;
	/* (at once: the rows found may not exist any more) */
	widget->search->row_count = 0;
	widget->search->scanned = 0;
	widget->search->restart = widget->search->pending = R_TRUE;
	rvn_widget_invalidate_layout(widget);
}

void rvn_search_grew(rvn_widget_t* widget) {
	if (rvn_search_active(widget)) widget->search->pending = R_TRUE;
}

void rvn_search_item_changed(rvn_widget_t* widget, int row) {
	rvn_search_t* search = widget->search;
	int at, was, shown;
	if (!rvn_search_mapped(widget) || !widget->cls->search->count || row >= search->scanned) return;
	at = rvn_search_lower(search, row);
	was = at < (int)search->row_count && search->rows[at] == row;
	shown = rvn_search_test(widget, row);
	if (shown < 0 || shown == was) return;
	if (shown) {
		RVN_ARRAY_RESERVE(search->rows, search->row_cap, search->row_count + 1);
		memmove(&search->rows[at + 1], &search->rows[at], sizeof(int) * (search->row_count - (uint32_t)at));
		search->rows[at] = row;
		search->row_count++;
	} else {
		memmove(&search->rows[at], &search->rows[at + 1], sizeof(int) * (search->row_count - (uint32_t)at - 1));
		search->row_count--;
	}
	/* (the count is told with the next frame) */
	search->pending = R_TRUE;
	rvn_widget_invalidate_layout(widget);
}

void rvn_search_item_removed(rvn_widget_t* widget, int row) {
	rvn_search_t* search = widget->search;
	uint32_t at, i;
	if (!rvn_search_mapped(widget) || !widget->cls->search->count || row >= search->scanned) return;
	at = (uint32_t)rvn_search_lower(search, row);
	if (at < search->row_count && search->rows[at] == row) {
		memmove(&search->rows[at], &search->rows[at + 1], sizeof(int) * (search->row_count - at - 1));
		search->row_count--;
	}
	for (i = at; i < search->row_count; i++) search->rows[i]--;
	search->scanned--;
	search->pending = R_TRUE;
	rvn_widget_invalidate_layout(widget);
}

/* ---------------------------------------------------------------------------
 *  Containers of widgets
 * ------------------------------------------------------------------------- */

/* The texts a user reads in a subtree. */
static void rvn_search_read_widget(rvn_widget_t* owner, rvn_widget_t* widget, int depth) {
	rvn_a11y_node_t node;
	uint32_t i;
	if (depth > 32 || widget->visibility != R_VISIBLE || (widget->flags & RVN_WF_DEAD)) return;
	if (rvn_a11y_describe((rvn_a11y_id_t)widget->id, &node)) {
		rvn_search_text(owner, node.name);
		if (!(node.states & (RVN_A11Y_PASSWORD | RVN_A11Y_HAS_RANGE))) rvn_search_text(owner, node.value);
	}
	for (i = 0; i < widget->child_count; i++) rvn_search_read_widget(owner, widget->children[i], depth + 1);
}

static int rvn_search_filter_children(rvn_widget_t* widget, int restart, int* found) {
	rvn_search_t* search = widget->search;
	int active = search->word_count > 0, changed = R_FALSE;
	uint32_t i;
	RVN_UNUSED(restart);
	*found = 0;
	for (i = 0; i < widget->child_count; i++) {
		rvn_widget_t* child = widget->children[i];
		int hidden = R_FALSE, was = (child->flags & RVN_WF_FILTERED) != 0;
		/* (looked at as if it was shown: a hidden widget has no name) */
		child->flags &= ~RVN_WF_FILTERED;
		if (active) {
			rvn_search_item_begin(widget);
			rvn_search_read_widget(widget, child, 0);
			hidden = !rvn_search_item_found(widget);
			if (!hidden) (*found)++;
		}
		if (hidden != was) changed = R_TRUE;
		if (!hidden) continue;
		/* measured too: left dirty, it would not tell the next change of its text */
		rvn_widget_measure(child);
		child->flags |= RVN_WF_FILTERED;
		if (!was && child->window) rvn_window_forget_widget(child->window, child);
	}
	if (changed) rvn_widget_invalidate_layout(widget);
	return R_TRUE;
}

static void rvn_search_children_changed(rvn_widget_t* widget, int restart) {
	RVN_UNUSED(restart);
	rvn_widget_invalidate_layout(widget);
}

const rvn_search_ops_t rvn_search_children = {
	.filter = rvn_search_filter_children,
	.changed = rvn_search_children_changed
};

/* ---------------------------------------------------------------------------
 *  The field
 * ------------------------------------------------------------------------- */

static rvn_search_t* rvn_search_make(rvn_widget_t* widget) {
	rvn_search_t* search = widget->search;
	if (search) return search;
	search = (rvn_search_t*)rvn_calloc(sizeof(rvn_search_t));
	search->owner = widget;
	search->reported = -1;
	search->next = g_searches;
	g_searches = search;
	widget->search = search;
	return search;
}

/* The widget a SearchBar filters, looked for by its name when it is not known (any more). */
static rvn_widget_t* rvn_search_bar_target(rvn_search_bar_t* bar) {
	rvn_widget_t* target = rvn_widget_get(bar->target);
	if (!target && bar->target_name && bar->base.window && bar->base.window->root) {
		rvn_widget_t* top = &bar->base;
		while (top->parent) top = top->parent;
		target = rvn_widget_get(Rwidget_find(top->id, bar->target_name));
		if (!target) target = rvn_widget_get(Rwidget_find(bar->base.window->id, bar->target_name));
	}
	if (target && !target->cls->search) {
		rvn_error(R_ERROR_INVALID_OPERATION, R_SEVERITY_WARNING, "SearchBar: a %s cannot be searched", target->cls->name);
		rvn_free(bar->target_name);
		bar->target_name = NULL;
		target = NULL;
	}
	bar->target = target ? target->id : R_INVALID_ID;
	return target;
}

/* The widget whose search a function or a field speaks of: itself, or the one a SearchBar filters. */
static rvn_widget_t* rvn_search_subject(rvn_widget_t* widget) {
	if (widget->cls->type == R_WIDGET_SEARCH_BAR) return rvn_search_bar_target((rvn_search_bar_t*)widget);
	return widget;
}

static void rvn_search_set_text(rvn_widget_t* widget, const char* text) {
	rvn_search_t* search = rvn_search_make(widget);
	rvn_search_bar_t* bar;
	const char* p;
	char* out;
	if (!text) text = "";
	if (strcmp(search->text ? search->text : "", text) == 0) return;
	{
		char* copy = rvn_strdup(text);
		rvn_free(search->text);
		search->text = copy;
		text = copy;
	}
	/* the words: what the spaces separate */
	rvn_free(search->buffer);
	search->buffer = out = (char*)rvn_alloc(strlen(text) + 1);
	search->word_count = 0;
	for (p = text; *p;) {
		const char* start = out;
		while (*p == ' ' || *p == '\t') p++;
		while (*p && *p != ' ' && *p != '\t') *out++ = *p++;
		if (out == start) break;
		*out++ = '\0';
		if (search->word_count < RVN_SEARCH_MAX_WORDS) search->words[search->word_count++] = start;
		/* (the 0 took the place of the space, or of the end) */
		if (*p) p++;
	}
	/* every field that shows it */
	if (search->field && strcmp(Rtext_input_get_text(search->field->id), text) != 0) Rtext_input_set_text(search->field->id, text);
	for (bar = g_bars; bar; bar = bar->next) {
		if (!(bar->base.flags & RVN_WF_DEAD) && bar->field && bar->target == widget->id && strcmp(Rtext_input_get_text(bar->field->id), text) != 0) Rtext_input_set_text(bar->field->id, text);
	}
	search->restart = search->pending = search->fresh = R_TRUE;
	search->mapped = R_FALSE;
	search->announce = R_TRUE;
	/* told again even when the number of results is the same */
	search->reported = -2;
	/* the first slice at once: a list of an ordinary size is filtered when this returns */
	rvn_search_step(widget);
}

static void rvn_search_typed(Rid input, const char* text, void* user) {
	rvn_widget_t* owner = rvn_widget_get((Rid)(uintptr_t)user);
	rvn_widget_t* target = owner ? rvn_search_subject(owner) : NULL;
	RVN_UNUSED(input);
	if (target) rvn_search_set_text(target, text);
}

static rvn_widget_t* rvn_search_first_focusable(rvn_widget_t* widget) {
	uint32_t i;
	for (i = 0; i < widget->child_count; i++) {
		rvn_widget_t* child = widget->children[i];
		rvn_widget_t* found;
		if (child->visibility != R_VISIBLE || (child->flags & (RVN_WF_DISABLED | RVN_WF_FILTERED))) continue;
		if (widget->cls->child_active && !widget->cls->child_active(widget, child)) continue;
		if ((child->flags & RVN_WF_FOCUSABLE) && !(child->flags & RVN_WF_NO_TAB)) return child;
		found = rvn_search_first_focusable(child);
		if (found) return found;
	}
	return NULL;
}

/* From the field to what it filters. */
static int rvn_search_leave_field(rvn_widget_t* target, int select) {
	rvn_widget_t* to = (target->flags & RVN_WF_FOCUSABLE) ? target : rvn_search_first_focusable(target);
	if (!to || !to->window) return R_FALSE;
	to->window->focus_visible = R_TRUE;
	rvn_widget_focus(to);
	if (select && rvn_widget_alive(target) && target->cls->search->enter) target->cls->search->enter(target);
	return R_TRUE;
}

static int rvn_search_field_event(Rid id, const REvent* event, void* user) {
	rvn_widget_t* owner = rvn_widget_get((Rid)(uintptr_t)user);
	rvn_widget_t* field = rvn_widget_get(id);
	rvn_widget_t* target;
	if (event->type != R_EVENT_KEY_DOWN || !owner || !field) return R_FALSE;
	target = rvn_search_subject(owner);
	switch (event->key) {
		case R_KEY_ESCAPE:
			if (Rtext_input_get_text(id)[0]) {
				Rtext_input_set_text(id, "");
				if (target) rvn_search_set_text(target, "");
				return R_TRUE;
			}
			return target && rvn_search_leave_field(target, R_FALSE);
		case R_KEY_DOWN:
			if (event->modifiers & (R_MOD_SHIFT | R_MOD_CTRL | R_MOD_ALT | R_MOD_SUPER)) return R_FALSE;
			return target && rvn_search_leave_field(target, R_TRUE);
		case R_KEY_F:
			if (!(event->modifiers & (R_MOD_CTRL | R_MOD_SUPER)) || (event->modifiers & (R_MOD_ALT | R_MOD_SHIFT))) return R_FALSE;
			rvn_text_input_set_selection(field, 0, (int)strlen(Rtext_input_get_text(id)));
			return R_TRUE;
		default:
			return R_FALSE;
	}
}

static rvn_widget_t* rvn_search_make_field(rvn_widget_t* owner) {
	rvn_widget_t* field = rvn_widget_create(R_WIDGET_TEXT_INPUT);
	void* user = (void*)(uintptr_t)owner->id;
	if (!field) return NULL;
	rvn_text_input_set_search(field, R_TRUE);
	Rtext_input_set_input_type(field->id, R_TEXT_INPUT_TYPE_SEARCH);
	Rtext_input_set_changed_callback(field->id, rvn_search_typed, user);
	field->event_callback = rvn_search_field_event;
	field->event_user = user;
	return field;
}

/* Its texts, in the language of the moment. */
static void rvn_search_label_field(rvn_widget_t* field, const char* placeholder) {
	const char* text = placeholder ? placeholder : rvn_search_tr("Raven.Search", "Search");
	Rtext_input_set_placeholder(field->id, text);
	Rwidget_set_accessible_name(field->id, text);
}

int rvn_search_focus_field(rvn_widget_t* widget) {
	rvn_widget_t* walk;
	rvn_widget_t* field = NULL;
	rvn_window_t* window = widget->window;
	for (walk = widget; walk && !field; walk = walk->parent) {
		rvn_search_bar_t* bar;
		if (walk->search) field = walk->search->field;
		if (!walk->cls->search) continue;
		for (bar = g_bars; bar && !field; bar = bar->next) {
			if (!(bar->base.flags & RVN_WF_DEAD) && bar->field && bar->base.window == window && rvn_search_bar_target(bar) == walk && rvn_widget_is_shown(bar->field)) field = bar->field;
		}
	}
	if (!field || !window || !rvn_widget_is_enabled(field)) return R_FALSE;
	window->focus_visible = R_TRUE;
	Rwidget_focus(field->id);
	return R_TRUE;
}

/* ---- the field above the content, for the core ---- */

rvn_widget_t* rvn_search_field(const rvn_widget_t* widget) {
	return widget->search ? widget->search->field : NULL;
}

float rvn_search_field_height(const rvn_widget_t* widget) {
	if (!widget->search || !widget->search->field) return 0.0f;
	return rvn_widget_measure(widget->search->field).y + RVN_SEARCH_GAP;
}

/* What is said in the place of the rows, or NULL. */
static const char* rvn_search_message(const rvn_widget_t* widget) {
	const rvn_search_t* search = widget->search;
	if (search->word_count == 0 || search->found > 0) return NULL;
	return search->pending ? rvn_search_tr("Raven.Searching", "Searching...") : rvn_search_tr("Raven.NoMatches", "No matches");
}

float rvn_search_measure(rvn_widget_t* widget, float height) {
	float more = 0.0f;
	/* (a container with nothing left has no height of its own for the message) */
	if (rvn_search_message(widget)) more = rvn_maxf(0.0f, rvn_widget_metric(widget, R_METRIC_ROW_HEIGHT) + 2.0f - height);
	return more + rvn_search_field_height(widget);
}

void rvn_search_arrange(rvn_widget_t* widget, float height) {
	rvn_widget_t* field = widget->search->field;
	if (!field) return;
	rvn_search_label_field(field, widget->search->placeholder);
	rvn_widget_arrange(field, 0.0f, -height, widget->rect.w, rvn_maxf(0.0f, height - RVN_SEARCH_GAP));
}

void rvn_search_paint(rvn_widget_t* widget, RPainter* painter) {
	const char* message = rvn_search_message(widget);
	if (message) {
		float top = widget->cls->search->top ? widget->cls->search->top(widget) : 1.0f;
		rvn_paint_text_in(painter, R_INVALID_ID, rvn_widget_font_size(widget, 0.0f),
			rvn_rect(0.0f, top, widget->rect.w, rvn_widget_metric(widget, R_METRIC_ROW_HEIGHT)), 0.5f, message, -1,
			rvn_widget_color(widget, R_COLOR_TEXT_PLACEHOLDER));
	}
	if (widget->search->field) rvn_widget_paint(widget->search->field, painter);
}

void rvn_search_paint_found(const rvn_widget_t* widget, RPainter* painter, Rid font_id, float size, rvn_rect_t rect, float align, const char* text) {
	const rvn_search_t* search = widget->search;
	rvn_font_t* font;
	rvn_color_t color;
	rvn_font_metrics_t metrics;
	float x, y;
	int i;
	if (!rvn_search_active(widget) || !text || !text[0]) return;
	/* (a text drawn from right to left has its letters elsewhere) */
	if (painter->rtl || rvn_bidi_needed(text, -1)) return;
	font = rvn_font_resolve(font_id);
	if (!font) return;
	size = rvn_font_size_resolve(size);
	rvn_font_metrics(font, size, &metrics);
	x = rect.x + (align > 0.0f ? (rect.w - rvn_text_width(font, size, text, -1)) * align : 0.0f);
	y = rect.y + (rect.h - metrics.line_height) * 0.5f;
	color = rvn_widget_color(widget, R_COLOR_SEARCH_MATCH);
	for (i = 0; i < search->word_count; i++) {
		int at = 0, from, to;
		while (text[at] && rvn_utf8_find_folded(text + at, search->words[i], &from, &to) && to > from) {
			float left = x + rvn_text_width(font, size, text, at + from), right = x + rvn_text_width(font, size, text, at + to);
			right = rvn_minf(right, rect.x + rect.w);
			if (left >= right) break;
			rvn_paint_box(painter, rvn_rect(left, y, right - left, metrics.line_height), 2.0f, color, 0.0f, 0);
			at += to;
		}
	}
}

void rvn_search_child_removed(rvn_widget_t* widget, rvn_widget_t* child) {
	if (widget->search->field == child) widget->search->field = NULL;
	else if (widget->cls->search == &rvn_search_children) rvn_search_refresh(widget);
}

void rvn_search_free(rvn_widget_t* widget) {
	rvn_search_t* search = widget->search;
	rvn_search_t** link;
	if (!search) return;
	for (link = &g_searches; *link; link = &(*link)->next) {
		if (*link != search) continue;
		*link = search->next;
		break;
	}
	rvn_free(search->placeholder);
	rvn_free(search->text);
	rvn_free(search->buffer);
	rvn_free(search->rows);
	rvn_free(search);
	widget->search = NULL;
}

/* ---------------------------------------------------------------------------
 *  Public API
 * ------------------------------------------------------------------------- */

/* The widget a public function is about; NULL after reporting what is wrong. */
static rvn_widget_t* rvn_search_check(Rid id, const char* function) {
	rvn_widget_t* widget = rvn_widget_check(id, 0, function);
	if (!widget || widget->cls->search || widget->cls->type == R_WIDGET_SEARCH_BAR) return widget;
	rvn_error(R_ERROR_INVALID_OPERATION, R_SEVERITY_ERROR, "%s: a %s cannot be searched", function, widget->cls->name);
	return NULL;
}

static void rvn_search_set_searchable(rvn_widget_t* widget, int enabled) {
	rvn_search_t* search = widget->search;
	rvn_widget_t* field;
	if ((enabled != 0) == (search && search->field)) return;
	if (enabled) {
		search = rvn_search_make(widget);
		field = rvn_search_make_field(widget);
		if (!field) return;
		search->field = field;
		rvn_widget_adopt(widget, field);
		if (search->text) Rtext_input_set_text(field->id, search->text);
	} else {
		int focused;
		field = search->field;
		focused = field->window && field->window->focus == field;
		rvn_dispatch_begin();
		rvn_search_set_text(widget, "");
		if (rvn_widget_alive(widget) && widget->search && widget->search->field) {
			rvn_widget_destroy(widget->search->field);
			if (focused) rvn_widget_focus(widget);
		}
		rvn_dispatch_end();
	}
	rvn_widget_invalidate_layout(widget);
}

void Rwidget_set_searchable(Rid id, int searchable) {
	rvn_widget_t* widget = rvn_widget_check(id, 0, __func__);
	if (!widget) return;
	if (!widget->cls->search) {
		rvn_error(R_ERROR_INVALID_OPERATION, R_SEVERITY_ERROR, "Rwidget_set_searchable: a %s cannot be searched", widget->cls->name);
		return;
	}
	rvn_search_set_searchable(widget, searchable);
}

int Rwidget_is_searchable(Rid id) {
	RVN_WIDGET(widget, id, 0, R_FALSE);
	return rvn_search_field(widget) != NULL;
}

void Rwidget_set_search_text(Rid id, const char* text) {
	rvn_widget_t* widget = rvn_search_check(id, __func__);
	rvn_widget_t* target;
	if (!widget) return;
	target = rvn_search_subject(widget);
	/* (a target that is not there yet takes the text when it is: rvn_search_update) */
	if (target != widget && ((rvn_search_bar_t*)widget)->field) Rtext_input_set_text(((rvn_search_bar_t*)widget)->field->id, text ? text : "");
	if (target) rvn_search_set_text(target, text);
}

const char* Rwidget_get_search_text(Rid id) {
	rvn_widget_t* widget = rvn_search_check(id, __func__);
	if (!widget) return "";
	if (widget->cls->type == R_WIDGET_SEARCH_BAR)
		return ((rvn_search_bar_t*)widget)->field ? Rtext_input_get_text(((rvn_search_bar_t*)widget)->field->id) : "";
	return widget->search && widget->search->text ? widget->search->text : "";
}

void Rwidget_set_search_placeholder(Rid id, const char* text) {
	rvn_widget_t* widget = rvn_search_check(id, __func__);
	char** placeholder;
	if (!widget) return;
	placeholder = widget->cls->type == R_WIDGET_SEARCH_BAR ? &((rvn_search_bar_t*)widget)->placeholder : &rvn_search_make(widget)->placeholder;
	if (rvn_str_set(placeholder, text && text[0] ? text : NULL)) rvn_widget_invalidate_layout(widget);
}

Rid Rwidget_get_search_field(Rid id) {
	rvn_widget_t* widget = rvn_search_check(id, __func__);
	rvn_widget_t* field;
	if (!widget) return R_INVALID_ID;
	field = widget->cls->type == R_WIDGET_SEARCH_BAR ? ((rvn_search_bar_t*)widget)->field : rvn_search_field(widget);
	return field ? field->id : R_INVALID_ID;
}

int Rwidget_get_search_count(Rid id) {
	rvn_widget_t* widget = rvn_search_check(id, __func__);
	if (widget) widget = rvn_search_subject(widget);
	if (!widget || !rvn_search_active(widget)) return -1;
	/* (what changed since the last frame is looked at first) */
	if (widget->search->pending) {
		rvn_search_step(widget);
		widget = rvn_widget_get(widget->id);
		if (!widget || !rvn_search_active(widget)) return -1;
	}
	return widget->search->found;
}

int Rwidget_is_searching(Rid id) {
	rvn_widget_t* widget = rvn_search_check(id, __func__);
	if (widget) widget = rvn_search_subject(widget);
	return widget && widget->search && widget->search->word_count > 0 && widget->search->pending;
}

void Rwidget_refresh_search(Rid id) {
	rvn_widget_t* widget = rvn_search_check(id, __func__);
	if (widget) widget = rvn_search_subject(widget);
	if (widget) rvn_search_refresh(widget);
}

void Rwidget_set_search_callback(Rid id, RSearchCallback callback, void* user_data) {
	rvn_widget_t* widget = rvn_search_check(id, __func__);
	rvn_search_t* search;
	if (widget) widget = rvn_search_subject(widget);
	if (!widget) return;
	search = rvn_search_make(widget);
	search->callback = callback;
	search->callback_user = user_data;
}

int rvn_search_set_attribute(rvn_widget_t* widget, const char* name, const char* value) {
	int enabled;
	if (!widget->cls->search) return R_FALSE;
	if (RVN_ATTR("Searchable")) {
		if (!rvn_parse_bool(value, &enabled)) return R_FALSE;
		rvn_search_set_searchable(widget, enabled);
		return R_TRUE;
	}
	if (RVN_ATTR("SearchPlaceholder")) {
		Rwidget_set_search_placeholder(widget->id, value);
		return R_TRUE;
	}
	return R_FALSE;
}

/* ---------------------------------------------------------------------------
 *  SearchBar
 * ------------------------------------------------------------------------- */

static void rvn_search_bar_init(rvn_widget_t* widget) {
	rvn_search_bar_t* bar = (rvn_search_bar_t*)widget;
	bar->target = R_INVALID_ID;
	bar->field = rvn_search_make_field(widget);
	if (bar->field) rvn_widget_add_child(widget, bar->field, -1);
	bar->next = g_bars;
	g_bars = bar;
}

/* A SearchBar goes away or looks elsewhere: what only it filtered is shown whole again, with the next frame. */
static void rvn_search_bar_release(rvn_search_bar_t* bar) {
	rvn_widget_t* target = rvn_widget_get(bar->target);
	rvn_search_t* search = target ? target->search : NULL;
	rvn_search_bar_t* other;
	if (!search || search->field || search->word_count == 0) return;
	for (other = g_bars; other; other = other->next) if (other != bar && other->target == bar->target) return;
	rvn_str_set(&search->text, NULL);
	search->word_count = 0;
	search->row_count = 0;
	search->restart = search->pending = search->fresh = search->announce = R_TRUE;
	rvn_widget_invalidate_layout(target);
}

static void rvn_search_bar_destroy(rvn_widget_t* widget) {
	rvn_search_bar_t* bar = (rvn_search_bar_t*)widget;
	rvn_search_bar_t** link;
	for (link = &g_bars; *link; link = &(*link)->next) {
		if (*link != bar) continue;
		*link = bar->next;
		break;
	}
	rvn_search_bar_release(bar);
	rvn_free(bar->target_name);
	rvn_free(bar->placeholder);
}

static void rvn_search_bar_arrange(rvn_widget_t* widget) {
	rvn_search_bar_t* bar = (rvn_search_bar_t*)widget;
	if (!bar->field) return;
	rvn_search_label_field(bar->field, bar->placeholder);
	rvn_widget_arrange(bar->field, 0.0f, 0.0f, widget->rect.w, widget->rect.h);
}

/* Its field is gone: with the bar, or deleted by the application. */
static void rvn_search_bar_children_changed(rvn_widget_t* widget) {
	if (widget->child_count == 0) ((rvn_search_bar_t*)widget)->field = NULL;
}

static int rvn_search_bar_set_attribute(rvn_widget_t* widget, const char* name, const char* value) {
	rvn_search_bar_t* bar = (rvn_search_bar_t*)widget;
	if (RVN_ATTR("For")) {
		rvn_search_bar_release(bar);
		rvn_str_set(&bar->target_name, value[0] ? value : NULL);
		bar->target = R_INVALID_ID;
		return R_TRUE;
	}
	if (RVN_ATTR("Placeholder")) {
		Rwidget_set_search_placeholder(widget->id, value);
		return R_TRUE;
	}
	if (RVN_ATTR("Text")) {
		Rwidget_set_search_text(widget->id, value);
		rvn_widget_invalidate_layout(widget);
		return R_TRUE;
	}
	return R_FALSE;
}

const rvn_widget_class_t rvn_class_search_bar = {
	.type = R_WIDGET_SEARCH_BAR,
	.name = "SearchBar",
	.size = sizeof(rvn_search_bar_t),
	.flags = RVN_CF_NO_CHILDREN | RVN_CF_NO_HIT,
	.init = rvn_search_bar_init,
	.destroy = rvn_search_bar_destroy,
	.arrange = rvn_search_bar_arrange,
	.children_changed = rvn_search_bar_children_changed,
	.set_attribute = rvn_search_bar_set_attribute
};

void Rsearch_bar_set_target(Rid id, Rid target_id) {
	rvn_search_bar_t* bar;
	rvn_widget_t* target = NULL;
	RVN_WIDGET_VOID(widget, id, R_WIDGET_SEARCH_BAR);
	bar = (rvn_search_bar_t*)widget;
	if (target_id != R_INVALID_ID) {
		target = rvn_widget_check(target_id, 0, __func__);
		if (!target) return;
		if (!target->cls->search) {
			rvn_error(R_ERROR_INVALID_OPERATION, R_SEVERITY_ERROR, "Rsearch_bar_set_target: a %s cannot be searched", target->cls->name);
			return;
		}
	}
	if (bar->target != target_id) rvn_search_bar_release(bar);
	rvn_str_set(&bar->target_name, NULL);
	bar->target = target_id;
	if (target && bar->field && Rtext_input_get_text(bar->field->id)[0]) rvn_search_set_text(target, Rtext_input_get_text(bar->field->id));
}

Rid Rsearch_bar_get_target(Rid id) {
	RVN_WIDGET(widget, id, R_WIDGET_SEARCH_BAR, R_INVALID_ID);
	return rvn_search_bar_target((rvn_search_bar_t*)widget) ? ((rvn_search_bar_t*)widget)->target : R_INVALID_ID;
}
