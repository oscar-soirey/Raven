/**
 * Raven - widgets/search.h
 * The search of the lists and of the containers (Rwidget_set_searchable,
 * SearchBar): one engine that decides what is shown, a few functions per
 * class that tell it what there is to search.
 *
 * A class keeps speaking of its items by the index the application knows.
 * Only where it goes from an item to a place on screen, and back, it asks
 * rvn_search_position and rvn_search_row; without a search both return what
 * they are given.
 */

#ifndef RVN_WIDGETS_SEARCH_H
#define RVN_WIDGETS_SEARCH_H

#include "../widget/widget.h"

/** Words of a search; the ones after are not looked at. */
#define RVN_SEARCH_MAX_WORDS 16

/** What a class tells of itself (rvn_widget_class_t::search). */
typedef struct rvn_search_ops_t {
	/* ---- items numbered from 0 (lists, tables, tiles); count is NULL for the others ---- */
	/** How many items the application has. */
	int  (*count)(rvn_widget_t* widget);
	/** Gives the texts of an item to rvn_search_text, one after the other. */
	void (*read)(rvn_widget_t* widget, int item);

	/* ---- the others (trees, containers) ---- */
	/**
	 * Filters the content itself. `restart`: the text or the content is not
	 * the one of the last call. Puts what was found so far in `found` and
	 * returns R_FALSE when there is more to do (rvn_search_late).
	 */
	int  (*filter)(rvn_widget_t* widget, int restart, int* found);

	/** What is shown changed. `restart`: it is another search, or none any more. */
	void (*changed)(rvn_widget_t* widget, int restart);
	/** The keyboard comes from the field: something shown is selected. May be NULL. */
	void (*enter)(rvn_widget_t* widget);
	/** Where the first row is from the top of the widget (under a header). NULL: 1. */
	float (*top)(const rvn_widget_t* widget);
} rvn_search_ops_t;

/** The ops of the containers of widgets: their children are hidden and shown. */
extern const rvn_search_ops_t rvn_search_children;

/* ---- asked by the classes ---- */

/** R_TRUE while something is typed in the search of the widget. */
int rvn_search_active(const rvn_widget_t* widget);
/** Items shown, of `count` that there are. */
int rvn_search_shown(const rvn_widget_t* widget, int count);
/** The item shown at a position; -1 for a position that is not one. */
int rvn_search_row(const rvn_widget_t* widget, int position);
/** The position of an item, or where it would be when it is hidden. */
int rvn_search_position(const rvn_widget_t* widget, int row);
int rvn_search_is_shown(const rvn_widget_t* widget, int row);
/**
 * The row that a key which moves by `delta` rows goes to from `row` (-1: none),
 * among `count` rows. From a hidden row, the nearest shown one on that side.
 */
int rvn_search_move(const rvn_widget_t* widget, int row, int delta, int count);

/** Reads a text of the item being looked at. R_TRUE when every word was found: the other texts need not be read. */
int rvn_search_text(rvn_widget_t* widget, const char* text);
/** Before the texts of an item, for a class that filters itself; and after them, whether they have all the words. */
void rvn_search_item_begin(rvn_widget_t* widget);
int rvn_search_item_found(const rvn_widget_t* widget);
/** R_TRUE when a text alone has all the words. */
int rvn_search_matches(const rvn_widget_t* widget, const char* text);
/** R_TRUE when the time of this slice is over. */
int rvn_search_late(void);
/** A filter whose items are numbered too tells those that are shown, in order, after rvn_search_begin. */
void rvn_search_begin(rvn_widget_t* widget);
void rvn_search_put(rvn_widget_t* widget, int row);

/* ---- told by the classes; nothing happens without a search ---- */

/** The content changed: it is searched again. */
void rvn_search_refresh(rvn_widget_t* widget);
/** Items were added at the end. */
void rvn_search_grew(rvn_widget_t* widget);
void rvn_search_item_changed(rvn_widget_t* widget, int row);
void rvn_search_item_removed(rvn_widget_t* widget, int row);

/** Draws the words that were found behind a text that rvn_paint_text_in will draw with the same arguments. */
void rvn_search_paint_found(const rvn_widget_t* widget, RPainter* painter, Rid font, float size, rvn_rect_t rect, float align, const char* text);

/* ---- asked by the core (widget/) ---- */

/** The search field above the widget, or NULL. */
rvn_widget_t* rvn_search_field(const rvn_widget_t* widget);
/** Room taken above the content; what is added to the height the class wants (`height`). */
float rvn_search_field_height(const rvn_widget_t* widget);
float rvn_search_measure(rvn_widget_t* widget, float height);
/** Places the field in the `height` above the rectangle of the widget. */
void rvn_search_arrange(rvn_widget_t* widget, float height);
void rvn_search_paint(rvn_widget_t* widget, RPainter* painter);
void rvn_search_child_removed(rvn_widget_t* widget, rvn_widget_t* child);
/** Releases the search of a widget that is being freed, not its field. */
void rvn_search_free(rvn_widget_t* widget);
/** R_TRUE while a search of the window has more to look at. */
int  rvn_search_pending(const rvn_window_t* window);
/** Goes on with the searches of a window, a few milliseconds at most. */
void rvn_search_update(rvn_window_t* window);
/** Gives the keyboard to the field that filters what `widget` is in; R_FALSE when there is none. */
int  rvn_search_focus_field(rvn_widget_t* widget);
/** Searchable, SearchPlaceholder. R_FALSE: not one of them, or not a widget that can be searched. */
int  rvn_search_set_attribute(rvn_widget_t* widget, const char* name, const char* value);

/* ---- widgets/text_input.c ---- */
/** Makes a TextInput a search field: a magnifier before the text, a cross that empties it. */
void rvn_text_input_set_search(rvn_widget_t* input, int enabled);

#endif /* RVN_WIDGETS_SEARCH_H */
