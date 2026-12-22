/**
 * Raven tests - the search of the lists and of the containers.
 *
 * Rwidget_set_searchable and SearchBar on every widget that has them: what is
 * shown while one searches, and that everything else goes on speaking of the
 * items of the application (selection, callbacks, ranges, sorting, editing,
 * the screen readers). Trees keep the branches that lead to a match, open for
 * the time of the search. Rows given by a callback are read some at a time.
 * The keys between the field and the list, the cross, the XML attributes.
 */

#include "test.h"
#include "../src/core/accessibility.h"
#include "../src/widget/widget.h"
#include "../src/widgets/common.h"
#include "../src/widgets/search.h"

#define W 420.0f
#define H 420.0f

static Rid g_window;
static int g_selected, g_selections, g_activated, g_found, g_founds;
static char g_searched[64];

static void on_row(Rid widget, int row, void* user) {
	(void)widget; (void)user;
	g_selections++;
	g_selected = row;
}

static void on_activated(Rid widget, int row, void* user) {
	(void)widget; (void)user;
	g_activated = row;
}

static void on_search(Rid widget, const char* text, int count, void* user) {
	(void)widget; (void)user;
	g_founds++;
	g_found = count;
	snprintf(g_searched, sizeof(g_searched), "%s", text);
}

/* The widget alone in the window, searchable. */
static void show(Rid widget) {
	g_selections = g_founds = 0;
	g_selected = g_activated = g_found = -2;
	g_searched[0] = '\0';
	Rwindow_set_content(g_window, widget);
	if (!Rwidget_is_searchable(widget)) Rwidget_set_searchable(widget, R_TRUE);
	Rwidget_set_search_callback(widget, on_search, NULL);
	Rdraw_frame();
}

/* Types in the field of the widget, in place of what is there. */
static void type(Rid widget, const char* text) {
	Rid field = Rwidget_get_search_field(widget);
	Rwidget_focus(field);
	Rtext_input_select_all(field);
	if (text[0]) Rwindow_inject_text(g_window, text);
	else test_key(g_window, R_KEY_BACKSPACE, 0);
	Rdraw_frame();
}

/* The rows shown, as the application numbers them: "1 4 7". */
static const char* rows(Rid widget, int count) {
	static char out[256];
	rvn_widget_t* w = rvn_widget_get(widget);
	int i, n = rvn_search_shown(w, count);
	size_t used = 0;
	out[0] = '\0';
	for (i = 0; i < n && used + 16 < sizeof(out); i++) used += (size_t)snprintf(out + used, sizeof(out) - used, i ? " %d" : "%d", rvn_search_row(w, i));
	return out;
}

/* The middle of the row at a position on screen. */
static void row_point(Rid widget, float header, int position, float* x, float* y) {
	float w, h, row = rvn_widget_metric(rvn_widget_get(widget), R_METRIC_ROW_HEIGHT);
	Rwidget_get_rect(widget, x, y, &w, &h);
	*x += 60.0f;
	*y += 1.0f + header + row * ((float)position + 0.5f);
}

/* What a screen reader calls the widget. */
static const char* name_of(Rid widget) {
	static rvn_a11y_node_t node;
	return rvn_a11y_describe((rvn_a11y_id_t)widget, &node) ? node.name : "";
}

static void click_row(Rid widget, float header, int position, Ruint modifiers) {
	float x, y;
	row_point(widget, header, position, &x, &y);
	Rwindow_inject_mouse_move(g_window, x, y);
	if (modifiers & R_MOD_SHIFT) Rwindow_inject_key(g_window, R_KEY_LEFT_SHIFT, R_TRUE, modifiers);
	if (modifiers & R_MOD_CTRL) Rwindow_inject_key(g_window, R_KEY_LEFT_CTRL, R_TRUE, modifiers);
	Rwindow_inject_mouse_button(g_window, R_MOUSE_LEFT, R_TRUE);
	Rwindow_inject_mouse_button(g_window, R_MOUSE_LEFT, R_FALSE);
	if (modifiers & R_MOD_SHIFT) Rwindow_inject_key(g_window, R_KEY_LEFT_SHIFT, R_FALSE, 0);
	if (modifiers & R_MOD_CTRL) Rwindow_inject_key(g_window, R_KEY_LEFT_CTRL, R_FALSE, 0);
	Rdraw_frame();
}

static const char* const CITIES[] = { "Paris", "Zürich", "São Paulo", "Lyon", "Porto", "New York", "York", "Zug" };
#define CITY_COUNT 8

static Rid make_list(void) {
	Rid list = Rwidget_create(R_WIDGET_LIST_VIEW);
	int i;
	for (i = 0; i < CITY_COUNT; i++) Rlist_view_add_item(list, CITIES[i]);
	Rlist_view_set_selection_changed_callback(list, on_row, NULL);
	Rlist_view_set_activated_callback(list, on_activated, NULL);
	return list;
}

/* ---- the list ---- */

static void test_list(void) {
	Rid list = make_list();
	float x, y, w, h, fx, fy, fw, fh;
	CHECK(!Rwidget_is_searchable(list));
	CHECK(Rwidget_get_search_field(list) == R_INVALID_ID);
	CHECK(Rwidget_get_search_count(list) == -1);
	show(list);
	CHECK(Rwidget_is_searchable(list));
	/* the field is above the rows, which start under it, and is not a child for the application */
	Rwidget_get_rect(list, &x, &y, &w, &h);
	Rwidget_get_rect(Rwidget_get_search_field(list), &fx, &fy, &fw, &fh);
	CHECK(fh > 10.0f && fy < y && fy + fh <= y && fabsf(fw - w) < 0.5f && y + h <= H + 0.5f);
	CHECK(Rwidget_get_child_count(list) == 0);

	type(list, "zu");
	CHECK_STR(rows(list, CITY_COUNT), "1 7");
	CHECK(Rwidget_get_search_count(list) == 2 && !Rwidget_is_searching(list));
	CHECK(g_found == 2);
	CHECK_STR(g_searched, "zu");
	CHECK_STR(Rwidget_get_search_text(list), "zu");
	/* the application has its items, all of them */
	CHECK(Rlist_view_get_item_count(list) == CITY_COUNT);
	CHECK_STR(Rlist_view_get_item_text(list, 2), "São Paulo");
	/* a click on the second row is the item 7 */
	click_row(list, 0.0f, 1, 0);
	CHECK(Rlist_view_get_selected(list) == 7 && g_selected == 7);
	/* under the rows there is nothing */
	click_row(list, 0.0f, 3, 0);
	CHECK(Rlist_view_get_selected(list) == 7);
	/* accents, words in any order */
	type(list, "SAO");
	CHECK_STR(rows(list, CITY_COUNT), "2");
	type(list, "york new");
	CHECK_STR(rows(list, CITY_COUNT), "5");
	type(list, "  york ");
	CHECK_STR(rows(list, CITY_COUNT), "5 6");
	/* the selected item is hidden, and still selected; Enter does not open what is not seen */
	CHECK(Rlist_view_get_selected(list) == 7);
	Rwidget_focus(list);
	g_activated = -2;
	test_key(g_window, R_KEY_ENTER, 0);
	CHECK(g_activated == -2);
	test_key(g_window, R_KEY_UP, 0);
	CHECK(g_selected == 6);
	test_key(g_window, R_KEY_HOME, 0);
	CHECK(g_selected == 5);
	test_key(g_window, R_KEY_DOWN, 0);
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(g_selected == 6);
	test_key(g_window, R_KEY_ENTER, 0);
	CHECK(g_activated == 6);
	/* the application goes on: added, changed, removed */
	CHECK(Rlist_view_add_item(list, "Yorkshire") == 8);
	Rdraw_frame();
	CHECK_STR(rows(list, 9), "5 6 8");
	Rlist_view_set_item_text(list, 0, "York (Canada)");
	CHECK_STR(rows(list, 9), "0 5 6 8");
	Rlist_view_set_item_text(list, 5, "New Jersey");
	CHECK_STR(rows(list, 9), "0 6 8");
	Rlist_view_remove_item(list, 0);
	CHECK_STR(rows(list, 8), "5 7");
	CHECK(Rlist_view_get_selected(list) == 5);
	Rdraw_frame();
	CHECK(g_found == 2 && Rwidget_get_search_count(list) == 2);
	/* nothing */
	type(list, "york qqq");
	CHECK_STR(rows(list, 8), "");
	CHECK(g_found == 0);
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rlist_view_get_selected(list) == 5);
	/* and everything again */
	type(list, "");
	CHECK_STR(rows(list, 8), "0 1 2 3 4 5 6 7");
	CHECK(g_found == -1 && Rwidget_get_search_count(list) == -1);
	CHECK(Rlist_view_get_selected(list) == 5);
	/* without the field, by the application */
	Rwidget_set_search_text(list, "por");
	CHECK_STR(rows(list, 8), "3");
	CHECK_STR(Rtext_input_get_text(Rwidget_get_search_field(list)), "por");
	Rlist_view_clear_items(list);
	CHECK_STR(rows(list, 0), "");
	Rlist_view_add_item(list, "Portugal");
	Rdraw_frame();
	CHECK_STR(rows(list, 1), "0");
	/* not searchable any more: what was typed is forgotten, the room is given back */
	Rwidget_set_searchable(list, R_FALSE);
	Rdraw_frame();
	CHECK(!Rwidget_is_searchable(list) && Rwidget_get_search_count(list) == -1);
	Rwidget_get_rect(list, &fx, &fy, &fw, &fh);
	CHECK(fy < y && fh > h);
}

/* ---- the keys and the cross ---- */

static void test_keyboard(void) {
	Rid list = make_list(), field;
	float x, y, w, h;
	show(list);
	field = Rwidget_get_search_field(list);
	Rwidget_focus(list);
	test_key(g_window, R_KEY_F, R_MOD_CTRL);
	CHECK(Rwidget_is_focused(field));
	Rwindow_inject_text(g_window, "o");
	CHECK_STR(rows(list, CITY_COUNT), "2 3 4 5 6");
	/* Down: to the list, its first row selected */
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rwidget_is_focused(list) && Rlist_view_get_selected(list) == 2);
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rlist_view_get_selected(list) == 3);
	/* back, with the other modifier; the text is selected to be replaced */
	test_key(g_window, R_KEY_F, R_MOD_SUPER);
	CHECK(Rwidget_is_focused(field));
	/* a row that is shown and selected stays so */
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rlist_view_get_selected(list) == 3);
	/* Escape empties, then leaves */
	Rwidget_focus(field);
	test_key(g_window, R_KEY_ESCAPE, 0);
	CHECK(Rwidget_is_focused(field));
	CHECK_STR(Rtext_input_get_text(field), "");
	CHECK(Rwidget_get_search_count(list) == -1);
	test_key(g_window, R_KEY_ESCAPE, 0);
	CHECK(Rwidget_is_focused(list) && Rlist_view_get_selected(list) == 3);
	/* Tab: the field, then the list */
	Rwidget_focus(field);
	test_key(g_window, R_KEY_TAB, 0);
	CHECK(Rwidget_is_focused(list));
	test_key(g_window, R_KEY_TAB, R_MOD_SHIFT);
	CHECK(Rwidget_is_focused(field));
	/* the cross, at the end of the field */
	type(list, "zug");
	CHECK_STR(rows(list, CITY_COUNT), "7");
	Rwidget_get_rect(field, &x, &y, &w, &h);
	test_click_at(g_window, x + w - h * 0.5f, y + h * 0.5f);
	CHECK_STR(Rtext_input_get_text(field), "");
	CHECK_STR(rows(list, CITY_COUNT), "0 1 2 3 4 5 6 7");
	/* without a search, Ctrl+F is left to the application */
	Rwidget_set_searchable(list, R_FALSE);
	Rwidget_focus(list);
	test_key(g_window, R_KEY_F, R_MOD_CTRL);
	CHECK(Rwidget_is_focused(list));
}

/* ---- the field stays while the rows scroll ---- */

static void test_scroll(void) {
	Rid list = Rwidget_create(R_WIDGET_LIST_VIEW);
	float x, y, w, h, y2;
	char text[32];
	int i;
	for (i = 0; i < 500; i++) {
		snprintf(text, sizeof(text), "Item %d", i);
		Rlist_view_add_item(list, text);
	}
	show(list);
	Rwidget_get_rect(Rwidget_get_search_field(list), &x, &y, &w, &h);
	Rlist_view_scroll_to_item(list, 499);
	Rdraw_frame();
	Rwidget_get_rect(Rwidget_get_search_field(list), &x, &y2, &w, &h);
	CHECK(fabsf(y - y2) < 0.01f);
	/* a new search starts at the top */
	type(list, "9");
	click_row(list, 0.0f, 0, 0);
	CHECK(Rlist_view_get_selected(list) == 9);
	/* a change of the content does not move it */
	Rlist_view_scroll_to_item(list, 499);
	Rdraw_frame();
	Rlist_view_add_item(list, "Item 999");
	Rwidget_refresh_search(list);
	Rdraw_frame();
	click_row(list, 0.0f, 0, 0);
	CHECK(Rlist_view_get_selected(list) > 100);
}

/* ---- rows given by a callback ---- */

static int g_asked, g_needle;

static const char* virtual_text(Rid list, int row, void* user) {
	static char text[32];
	(void)list; (void)user;
	g_asked++;
	snprintf(text, sizeof(text), row % 1000 == g_needle ? "needle %d" : "row %d", row);
	return text;
}

static void test_virtual(void) {
	Rid list = Rwidget_create(R_WIDGET_LIST_VIEW);
	int frames = 0, last = 0, grew = 0, count;
	g_needle = 7;
	Rlist_view_set_virtual_items(list, 1000000, virtual_text, NULL);
	Rlist_view_set_selection_changed_callback(list, on_row, NULL);
	show(list);
	g_asked = 0;
	Rwidget_set_search_text(list, "NEEDLE");
	/* a part of them at once, the others with the frames */
	CHECK(Rwidget_is_searching(list));
	CHECK(g_asked > 0 && g_asked < 1000000);
	CHECK(!rvn_window_is_settled(rvn_widget_get(list)->window));
	while (Rwidget_is_searching(list) && frames < 20000) {
		Rdraw_frame();
		frames++;
		count = rvn_search_shown(rvn_widget_get(list), 0);
		CHECK(count >= last);
		if (count > last) grew++;
		last = count;
	}
	CHECK(frames > 1 && grew > 1);
	CHECK(Rwidget_get_search_count(list) == 1000 && g_found == 1000);
	CHECK(rvn_search_row(rvn_widget_get(list), 999) == 999007);
	Rdraw_frame();
	click_row(list, 0.0f, 2, 0);
	CHECK(g_selected == 2007);
	/* one more row, like a log: the ones before are not read again */
	Rdraw_frame();
	g_asked = 0;
	Rlist_view_set_virtual_items(list, 1001010, virtual_text, NULL);
	while (Rwidget_is_searching(list)) Rdraw_frame();
	CHECK(Rwidget_get_search_count(list) == 1002 && g_asked < 5000);
	CHECK(Rlist_view_get_selected(list) == 2007);
	/* the texts are others */
	g_needle = 8;
	Rwidget_refresh_search(list);
	while (Rwidget_is_searching(list)) Rdraw_frame();
	CHECK(rvn_search_row(rvn_widget_get(list), 0) == 8);
	/* emptied in the middle of a search */
	Rwidget_set_search_text(list, "needle 5");
	Rwidget_set_search_text(list, "");
	CHECK(!Rwidget_is_searching(list) && Rwidget_get_search_count(list) == -1);
	Rdraw_frame();
}

/* the application deletes the list from the callback that tells the results, or from the one that gives the texts */
static void on_search_delete(Rid widget, const char* text, int count, void* user) {
	(void)text; (void)count; (void)user;
	Rwidget_destroy(widget);
}

static const char* text_delete(Rid list, int row, void* user) {
	(void)user;
	if (row == 3 && Rwidget_is_searching(list)) Rwidget_destroy(list);
	return "text";
}

static void test_deleted(void) {
	Rid list = make_list();
	show(list);
	Rwidget_set_search_callback(list, on_search_delete, NULL);
	Rwidget_focus(Rwidget_get_search_field(list));
	Rwindow_inject_text(g_window, "z");
	CHECK(!Rwidget_is_valid(list));
	Rdraw_frame();
	list = Rwidget_create(R_WIDGET_LIST_VIEW);
	Rlist_view_set_virtual_items(list, 100, text_delete, NULL);
	show(list);
	Rwidget_set_search_text(list, "x");
	CHECK(!Rwidget_is_valid(list));
	Rdraw_frame();
	/* the field itself, by the application */
	list = make_list();
	show(list);
	Rwidget_set_search_text(list, "zug");
	Rwidget_destroy(Rwidget_get_search_field(list));
	CHECK(!Rwidget_is_searchable(list));
	Rwidget_set_search_text(list, "");
	Rdraw_frame();
	CHECK_STR(rows(list, CITY_COUNT), "0 1 2 3 4 5 6 7");
}

/* ---- the table ---- */

static int on_edited(Rid table, int row, int column, const char* text, void* user) {
	(void)table; (void)column; (void)text;
	*(int*)user = row;
	return R_TRUE;
}

static Rid make_table(void) {
	static const char* const people[] = {
		"Ada|London|36", "Grace|New York|85", "Linus|Portland|56", "Zoé|Lyon|41", "Margaret|New York|87", "Alan|London|41", "Edsger|Austin|72"
	};
	Rid table = Rwidget_create(R_WIDGET_TABLE);
	int i;
	Rtable_add_column(table, "Name", 100.0f);
	Rtable_add_column(table, "City", 100.0f);
	Rtable_add_column(table, "Age", 60.0f);
	for (i = 0; i < 7; i++) Rtable_add_row(table, people[i]);
	Rtable_set_selection_changed_callback(table, on_row, NULL);
	Rtable_set_activated_callback(table, on_activated, NULL);
	return table;
}

static float header_of(Rid table) {
	return rvn_widget_metric(rvn_widget_get(table), R_METRIC_ROW_HEIGHT) + 4.0f;
}

static void test_table(void) {
	Rid table = make_table();
	float header;
	int edited = -1;
	show(table);
	header = header_of(table);
	/* any column, the words in any order and in different columns */
	type(table, "41");
	CHECK_STR(rows(table, 7), "3 5");
	type(table, "london alan");
	CHECK_STR(rows(table, 7), "5");
	type(table, "new");
	CHECK_STR(rows(table, 7), "1 4");
	CHECK(Rtable_get_row_count(table) == 7);
	click_row(table, header, 1, 0);
	CHECK(Rtable_get_selected(table) == 4 && g_selected == 4);
	test_key(g_window, R_KEY_UP, 0);
	CHECK(g_selected == 1);
	test_key(g_window, R_KEY_PAGE_DOWN, 0);
	CHECK(g_selected == 4);
	test_key(g_window, R_KEY_ENTER, 0);
	CHECK(g_activated == 4);
	/* sorted while it is searched: the rows have other numbers, the selection follows its row */
	Rtable_sort(table, 0, R_TRUE);
	Rdraw_frame();
	CHECK_STR(rows(table, 7), "1 3");
	CHECK_STR(Rtable_get_cell(table, 1, 0), "Margaret");
	CHECK(Rtable_get_selected(table) == 1);
	/* edited: the callback has the row of the application; a row that does not match any more leaves */
	Rtable_set_column_editable(table, 1, R_TRUE);
	Rtable_set_cell_edited_callback(table, on_edited, &edited);
	CHECK(Rtable_edit_cell(table, 3, 1));
	Rdraw_frame();
	Rwindow_inject_text(g_window, "Boston");
	test_key(g_window, R_KEY_ENTER, 0);
	CHECK(edited == 3);
	CHECK_STR(Rtable_get_cell(table, 3, 1), "Boston");
	CHECK_STR(rows(table, 7), "1");
	/* Tab in the editor goes on with the rows shown */
	type(table, "o");
	CHECK_STR(rows(table, 7), "0 1 2 3 5 6");
	type(table, "l");
	CHECK_STR(rows(table, 7), "0 2 5 6");
	CHECK(Rtable_edit_cell(table, 2, 1));
	test_key(g_window, R_KEY_TAB, 0);
	CHECK(Rtable_is_editing(table) && Rtable_get_selected(table) == 5);
	CHECK(edited == 2);
	Rtable_end_edit(table, R_FALSE);
	/* removed under the search */
	Rtable_remove_row(table, 0);
	CHECK_STR(rows(table, 6), "1 4 5");
	Rtable_clear_rows(table);
	Rdraw_frame();
	CHECK_STR(rows(table, 0), "");
	CHECK(Rwidget_get_search_count(table) == 0);
}

static void test_table_multi(void) {
	Rid table = make_table();
	float header;
	show(table);
	header = header_of(table);
	Rtable_set_multi_select(table, R_TRUE);
	type(table, "l");      /* Ada London, Linus Portland, Zoé Lyon, Alan London */
	CHECK_STR(rows(table, 7), "0 2 3 5");
	click_row(table, header, 0, 0);
	click_row(table, header, 3, R_MOD_SHIFT);
	/* a range takes the rows one sees, not those between them */
	CHECK(Rtable_get_selection_count(table) == 4);
	CHECK(Rtable_is_row_selected(table, 0) && Rtable_is_row_selected(table, 2) && Rtable_is_row_selected(table, 5));
	CHECK(!Rtable_is_row_selected(table, 1) && !Rtable_is_row_selected(table, 4));
	click_row(table, header, 1, R_MOD_CTRL);
	CHECK(!Rtable_is_row_selected(table, 2) && Rtable_get_selection_count(table) == 3);
	/* Ctrl+A too */
	type(table, "york");
	Rwidget_focus(table);
	test_key(g_window, R_KEY_A, R_MOD_CTRL);
	CHECK(Rtable_get_selection_count(table) == 2 && Rtable_is_row_selected(table, 1) && Rtable_is_row_selected(table, 4));
	/* the search ends: the selection is as it was */
	type(table, "");
	CHECK(Rtable_get_selection_count(table) == 2 && Rtable_is_row_selected(table, 4));
	Rwidget_focus(table);
	test_key(g_window, R_KEY_A, R_MOD_CTRL);
	CHECK(Rtable_get_selection_count(table) == 7);
}

static const char* virtual_cell(Rid table, int row, int column, void* user) {
	static char text[32];
	(void)table; (void)user;
	if (column == 0) snprintf(text, sizeof(text), "file %d", row);
	else snprintf(text, sizeof(text), row % 2 ? "odd" : "even");
	return text;
}

static void test_table_virtual(void) {
	Rid table = Rwidget_create(R_WIDGET_TABLE);
	Rtable_add_column(table, "Name", 100.0f);
	Rtable_add_column(table, "Parity", 100.0f);
	Rtable_set_virtual_rows(table, 1000, virtual_cell, NULL);
	Rtable_set_selection_changed_callback(table, on_row, NULL);
	show(table);
	type(table, "odd 99");
	while (Rwidget_is_searching(table)) Rdraw_frame();
	CHECK_STR(rows(table, 1000), "99 199 299 399 499 599 699 799 899 991 993 995 997 999");
	click_row(table, header_of(table), 9, 0);
	CHECK(g_selected == 991);
	Rtable_set_virtual_rows(table, 1100, virtual_cell, NULL);
	Rdraw_frame();
	CHECK(Rwidget_get_search_count(table) == 15 && Rtable_get_selected(table) == 991);
	Rtable_set_virtual_rows(table, 200, virtual_cell, NULL);
	Rdraw_frame();
	CHECK_STR(rows(table, 200), "99 199");
	CHECK(Rtable_get_selected(table) == -1);
}

/* ---- the trees ---- */

static Rid g_tree_selected;

static void on_tree(Rid tree, Rid item, void* user) {
	(void)tree; (void)user;
	g_tree_selected = item;
}

static void test_tree(void) {
	Rid tree = Rwidget_create(R_WIDGET_TREE_VIEW);
	Rid europe = Rtree_view_add_item(tree, R_INVALID_ID, "Europe");
	Rid france = Rtree_view_add_item(tree, europe, "France");
	Rid paris = Rtree_view_add_item(tree, france, "Paris");
	Rid spain = Rtree_view_add_item(tree, europe, "Spain");
	Rid asia = Rtree_view_add_item(tree, R_INVALID_ID, "Asia");
	Rid japan = Rtree_view_add_item(tree, asia, "Japan");
	Rid tokyo = Rtree_view_add_item(tree, japan, "Tokyo");
	rvn_a11y_node_t node;
	Rtree_view_set_selection_changed_callback(tree, on_tree, NULL);
	Rtree_item_set_expanded(asia, R_TRUE);
	show(tree);
	Rtree_view_set_selected_item(tree, spain);
	Rtree_item_set_expanded(europe, R_FALSE);
	CHECK(Rtree_view_get_selected_item(tree) == europe);
	Rdraw_frame();
	/* the branches that lead to it, open, and it */
	type(tree, "paris");
	CHECK(Rwidget_get_search_count(tree) == 1);
	click_row(tree, 0.0f, 0, 0);
	CHECK(g_tree_selected == europe || Rtree_view_get_selected_item(tree) == europe);
	click_row(tree, 0.0f, 1, 0);
	CHECK(Rtree_view_get_selected_item(tree) == france);
	/* `expanded` is what the application and the user made it (selecting France opened Europe, as ever) */
	CHECK(!Rtree_item_is_expanded(france));
	click_row(tree, 0.0f, 3, 0);
	CHECK(Rtree_view_get_selected_item(tree) == france);
	type(tree, "tokyo");
	CHECK(!Rtree_item_is_expanded(japan));
	/* Down from the field: the match, not the branch above it */
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rwidget_is_focused(tree) && Rtree_view_get_selected_item(tree) == tokyo);
	/* under a branch that matches, everything can be looked at */
	type(tree, "japan");
	click_row(tree, 0.0f, 1, 0);
	CHECK(Rtree_view_get_selected_item(tree) == japan);
	/* Left closes for the time of the search */
	type(tree, "a");
	Rtree_view_set_selected_item(tree, asia);
	Rwidget_focus(tree);
	Rdraw_frame();
	test_key(g_window, R_KEY_LEFT, 0);
	Rdraw_frame();
	CHECK(Rtree_item_is_expanded(asia));
	/* the screen reader has the top items that are shown */
	type(tree, "tokyo");
	CHECK(rvn_a11y_child_count(tree) == 2);  /* the field, Asia */
	CHECK(rvn_a11y_describe(rvn_a11y_child(tree, 1), &node));
	CHECK_STR(node.name, "Asia");
	/* the state from before */
	type(tree, "");
	CHECK(rvn_a11y_child_count(tree) == 3);
	CHECK(Rtree_item_is_expanded(asia));
	(void)paris;
}

static void test_tree_state(void) {
	Rid tree = Rwidget_create(R_WIDGET_TREE_VIEW);
	Rid a = Rtree_view_add_item(tree, R_INVALID_ID, "a");
	Rid b = Rtree_view_add_item(tree, a, "b");
	Rtree_view_add_item(tree, b, "needle");
	show(tree);
	type(tree, "needle");
	click_row(tree, 0.0f, 0, 0);
	CHECK(Rtree_view_get_selected_item(tree) == a);
	CHECK(!Rtree_item_is_expanded(a) && !Rtree_item_is_expanded(b));
	type(tree, "");
	/* one row again: nothing under it */
	Rtree_view_set_selected_item(tree, R_INVALID_ID);
	click_row(tree, 0.0f, 1, 0);
	CHECK(Rtree_view_get_selected_item(tree) == R_INVALID_ID);
	/* a text that changes, an item that comes */
	type(tree, "straw");
	CHECK(Rwidget_get_search_count(tree) == 0);
	Rtree_item_set_text(b, "strawberry");
	CHECK(Rwidget_get_search_count(tree) == 1);
	Rtree_view_add_item(tree, R_INVALID_ID, "straw");
	Rdraw_frame();
	CHECK(g_found == 2);
}

static void test_tree_table(void) {
	Rid table = Rwidget_create(R_WIDGET_TREE_TABLE);
	int src, tests, main_c, util, readme, table_test;
	Rtable_add_column(table, "Name", 160.0f);
	Rtable_add_column(table, "Kind", 100.0f);
	src = Rtree_table_add_node(table, 0, "src|Folder");
	main_c = Rtree_table_add_node(table, src, "main.c|C source");
	util = Rtree_table_add_node(table, src, "util.c|C source");
	tests = Rtree_table_add_node(table, 0, "tests|Folder");
	table_test = Rtree_table_add_node(table, tests, "table.c|C source");
	readme = Rtree_table_add_node(table, 0, "README|Text");
	Rtree_table_set_expanded(table, tests, R_TRUE);
	Rtable_set_selection_changed_callback(table, on_row, NULL);
	show(table);
	Rtree_table_select_node(table, readme);
	type(table, "source main");
	CHECK(Rwidget_get_search_count(table) == 1);
	CHECK(Rtable_get_row_count(table) == 2);
	CHECK(Rtree_table_get_row_node(table, 0) == src && Rtree_table_get_row_node(table, 1) == main_c);
	CHECK(!Rtree_table_is_expanded(table, src));
	/* hidden, and selected all the same */
	CHECK(Rtree_table_get_selected_node(table) == readme && Rtable_get_selected(table) == -1);
	type(table, "");
	CHECK(Rtree_table_get_selected_node(table) == readme && Rtable_get_selected(table) == 3);
	CHECK(Rtable_get_row_count(table) == 4 && !Rtree_table_is_expanded(table, src) && Rtree_table_is_expanded(table, tests));
	/* Down takes the first match */
	type(table, "util");
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rtree_table_get_selected_node(table) == util && g_selected == 1);
	/* Left on the branch closes it, for the time of the search; Right opens it again */
	test_key(g_window, R_KEY_LEFT, 0);
	CHECK(Rtree_table_get_selected_node(table) == src);
	test_key(g_window, R_KEY_LEFT, 0);
	CHECK(Rtable_get_row_count(table) == 1 && !Rtree_table_is_expanded(table, src));
	test_key(g_window, R_KEY_RIGHT, 0);
	CHECK(Rtable_get_row_count(table) == 2 && !Rtree_table_is_expanded(table, src));
	/* the cells change */
	Rtree_table_set_node_cell(table, table_test, 0, "util_test.c");
	CHECK(Rtable_get_row_count(table) == 4);
	Rtree_table_remove_node(table, util);
	CHECK(Rtable_get_row_count(table) == 2 && Rtree_table_get_selected_node(table) != util);
	Rdraw_frame();
	CHECK(g_found == 1);
	/* selected by the application while it is hidden */
	Rtree_table_select_node(table, main_c);
	CHECK(Rtree_table_get_selected_node(table) == main_c);
	type(table, "");
	CHECK(Rtree_table_get_selected_node(table) == main_c && Rtree_table_get_row_node(table, Rtable_get_selected(table)) == main_c);
	/* several: those that are hidden come back, a plain click forgets them */
	Rtable_set_multi_select(table, R_TRUE);
	Rtree_table_expand_all(table, 0);
	Rtable_select_all(table);
	CHECK(Rtable_get_selection_count(table) == 5);
	type(table, "main");
	CHECK(Rtable_get_selection_count(table) == 2);
	type(table, "");
	CHECK(Rtable_get_selection_count(table) == 5);
	type(table, "main");
	click_row(table, header_of(table), 1, 0);
	type(table, "");
	CHECK(Rtable_get_selection_count(table) == 1 && Rtree_table_get_selected_node(table) == main_c);
	/* sorted while it is searched */
	type(table, "c");
	Rtable_sort(table, 0, R_TRUE);
	Rdraw_frame();
	CHECK(Rtree_table_get_selected_node(table) == main_c);
	type(table, "");
	CHECK(Rtree_table_get_selected_node(table) == main_c);
}

/* node n has the children 10 n + 1 to 10 n + 9, on three levels */
static int vcount(Rid table, int node, void* user) { (void)table; (void)user; return node < 100 ? 9 : 0; }
static int vchild(Rid table, int node, int index, void* user) { (void)table; (void)user; return node * 10 + index + 1; }
static const char* vtext(Rid table, int node, int column, void* user) {
	static char text[32];
	(void)table; (void)user;
	snprintf(text, sizeof(text), column ? "kind" : "node-%d", node);
	return text;
}

static void test_tree_table_virtual(void) {
	Rid table = Rwidget_create(R_WIDGET_TREE_TABLE);
	int row;
	Rtable_add_column(table, "Name", 160.0f);
	Rtable_add_column(table, "Kind", 100.0f);
	Rtree_table_set_virtual(table, vcount, vchild, NULL, vtext, NULL);
	Rtree_table_set_expanded(table, 3, R_TRUE);
	Rtree_table_set_expanded(table, 35, R_TRUE);
	Rtable_set_selection_changed_callback(table, on_row, NULL);
	show(table);
	CHECK(Rtable_get_row_count(table) == 27);
	type(table, "357");
	/* 3, 35, 357: rows 2, 7 and 14 of the table */
	CHECK_STR(rows(table, 27), "2 7 14");
	CHECK(Rwidget_get_search_count(table) == 1);
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rtree_table_get_selected_node(table) == 357 && g_selected == 14);
	test_key(g_window, R_KEY_UP, 0);
	CHECK(Rtree_table_get_selected_node(table) == 35);
	/* closed: the match is not among the open rows any more */
	test_key(g_window, R_KEY_LEFT, 0);
	Rdraw_frame();
	CHECK(Rwidget_get_search_count(table) == 0);
	type(table, "node-9");
	CHECK_STR(rows(table, 18), "17");
	row = Rtree_table_get_node_row(table, 9);
	CHECK(row == 17);
	type(table, "");
	CHECK(Rtree_table_get_selected_node(table) == 35);
}

/* ---- the tiles ---- */

static void tile(Rid view, int index, RTileItem* item, void* user) {
	(void)view; (void)user;
	item->text = CITIES[index];
	item->detail = index % 2 ? "odd" : "even";
}

static void section(Rid view, int index, RTileSection* out, void* user) {
	(void)view; (void)user;
	out->first = index * 4;
	out->text = index ? "Second" : "First";
}

static void test_tiles(void) {
	Rid view = Rwidget_create(R_WIDGET_TILE_VIEW);
	float x, y, w, h;
	Rtile_view_set_items(view, CITY_COUNT, tile, NULL);
	Rtile_view_set_tile_size(view, 90.0f, 60.0f, 20.0f);
	Rtile_view_set_selection_changed_callback(view, on_row, NULL);
	Rtile_view_set_activated_callback(view, on_activated, NULL);
	show(view);
	type(view, "york");
	CHECK_STR(rows(view, CITY_COUNT), "5 6");
	CHECK(Rtile_view_get_item_at(view, 20.0f, 20.0f) == 5 && Rtile_view_get_item_at(view, 120.0f, 20.0f) == 6);
	CHECK(Rtile_view_get_item_at(view, 220.0f, 20.0f) == -1);
	Rwidget_get_rect(view, &x, &y, &w, &h);
	test_click_at(g_window, x + 120.0f, y + 20.0f);
	CHECK(g_selected == 6 && Rtile_view_is_selected(view, 6));
	test_key(g_window, R_KEY_LEFT, 0);
	CHECK(g_selected == 5);
	test_key(g_window, R_KEY_ENTER, 0);
	CHECK(g_activated == 5);
	test_key(g_window, R_KEY_A, R_MOD_CTRL);
	CHECK(Rtile_view_get_selection_count(view) == 2);
	/* the second line is searched too */
	type(view, "z odd");
	CHECK_STR(rows(view, CITY_COUNT), "1 7");
	CHECK(Rtile_view_get_selection_count(view) == 2);
	type(view, "");
	CHECK(Rtile_view_get_selection_count(view) == 2 && Rtile_view_is_selected(view, 5));
	/* sections: the header of one without a match goes, a folded one is open while one searches */
	Rtile_view_set_sections(view, 2, section, NULL);
	Rtile_view_set_section_folded(view, 1, R_TRUE);
	Rdraw_frame();
	CHECK(Rtile_view_get_section_at(view, 40.0f, 15.0f) == 0);
	type(view, "zug");
	CHECK(Rtile_view_get_section_at(view, 40.0f, 15.0f) == 1);
	CHECK(Rtile_view_get_item_at(view, 20.0f, 60.0f) == 7);
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rtile_view_get_current(view) == 7);
	CHECK(Rtile_view_is_section_folded(view, 1));
	type(view, "");
	CHECK(Rtile_view_get_item_at(view, 20.0f, 60.0f) == 0);
	CHECK(Rtile_view_is_section_folded(view, 1));
}

/* ---- containers of widgets ---- */

static void test_container(RWidgetType type_of) {
	Rid outer = Rwidget_create(R_WIDGET_VBOX);
	Rid box = Rwidget_create(type_of), rowbox, label, button, check, input;
	float x, y, w, h, y2;
	Rid holder = box;
	Rwidget_add_child(outer, box);
	/* (a scroll box holds its widgets itself) */
	label = Rlabel_create("Screen brightness");
	button = Rbutton_create("Calibrate the screen");
	rowbox = Rwidget_create(R_WIDGET_HBOX);
	check = Rwidget_create(R_WIDGET_CHECKBOX);
	Rcheckbox_set_text(check, "Wi-Fi réseau");
	input = Rwidget_create(R_WIDGET_TEXT_INPUT);
	Rtext_input_set_text(input, "home");
	Rwidget_add_child(rowbox, check);
	Rwidget_add_child(rowbox, input);
	Rwidget_add_child(holder, label);
	Rwidget_add_child(holder, button);
	Rwidget_add_child(holder, rowbox);
	show(outer);
	Rwidget_set_searchable(outer, R_FALSE);
	Rwidget_set_searchable(box, R_TRUE);
	Rwidget_set_search_callback(box, on_search, NULL);
	Rdraw_frame();
	/* the field is not one of its children */
	CHECK(Rwidget_get_child_count(box) == 3 && Rwidget_get_child(box, 0) == label);
	type(box, "screen");
	CHECK(Rwidget_get_search_count(box) == 2 && g_found == 2);
	CHECK(rvn_widget_is_shown(rvn_widget_get(label)) && rvn_widget_is_shown(rvn_widget_get(button)) && !rvn_widget_is_shown(rvn_widget_get(check)));
	/* the visibility is the application's */
	CHECK(Rwidget_get_visibility(rowbox) == R_VISIBLE);
	/* a child that holds the words in two of its widgets; what is left takes the place of the others */
	Rwidget_get_rect(label, &x, &y, &w, &h);
	type(box, "HOME reseau");
	CHECK(Rwidget_get_search_count(box) == 1 && rvn_widget_is_shown(rvn_widget_get(check)));
	Rwidget_get_rect(rowbox, &x, &y2, &w, &h);
	CHECK(fabsf(y - y2) < 1.5f);
	/* Down: to the first widget that takes the keyboard */
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rwidget_is_focused(check));
	test_key(g_window, R_KEY_F, R_MOD_CTRL);
	CHECK(Rwidget_is_focused(Rwidget_get_search_field(box)));
	/* a text that changes, a child that comes and one that goes */
	type(box, "volume");
	CHECK(Rwidget_get_search_count(box) == 0);
	Rlabel_set_text(label, "Volume");
	Rdraw_frame();
	CHECK(Rwidget_get_search_count(box) == 1 && rvn_widget_is_shown(rvn_widget_get(label)));
	Rwidget_add_child(holder, Rbutton_create("Volume up"));
	Rdraw_frame();
	CHECK(Rwidget_get_search_count(box) == 2);
	Rwidget_destroy(label);
	Rdraw_frame();
	CHECK(Rwidget_get_search_count(box) == 1);
	/* a child taken out while it is hidden is shown where it goes */
	Rwidget_remove_child(box, button);
	Rwidget_add_child(outer, button);
	Rdraw_frame();
	CHECK(rvn_widget_is_shown(rvn_widget_get(button)));
	type(box, "");
	CHECK(rvn_widget_is_shown(rvn_widget_get(check)));
}

static void test_containers(void) {
	test_container(R_WIDGET_VBOX);
	test_container(R_WIDGET_WRAP_BOX);
	test_container(R_WIDGET_SCROLL_BOX);
}

/* ---- the SearchBar ---- */

static void test_search_bar(void) {
	static const char* xml =
		"<VBox><HBox><SearchBar Name=\"find\" For=\"cities\" Placeholder=\"Find a city\" Slot.Fill=\"1\"/></HBox>"
		"<ListView Name=\"cities\" Items=\"Paris|Lyon|Porto\" Slot.Fill=\"1\"/>"
		"<ListView Name=\"others\" Items=\"Paris|Rome\" Slot.Fill=\"1\"/></VBox>";
	Rid root = Rwidget_create_from_xml(xml, strlen(xml)), bar, list, others, field;
	CHECK(root != R_INVALID_ID);
	Rwindow_set_content(g_window, root);
	Rdraw_frame();
	bar = Rwidget_find(root, "find");
	list = Rwidget_find(root, "cities");
	others = Rwidget_find(root, "others");
	field = Rwidget_get_search_field(bar);
	CHECK(field != R_INVALID_ID && Rsearch_bar_get_target(bar) == list);
	CHECK(!Rwidget_is_searchable(list));
	CHECK_STR(name_of(field), "Find a city");
	Rwidget_focus(list);
	test_key(g_window, R_KEY_F, R_MOD_CTRL);
	CHECK(Rwidget_is_focused(field));
	Rwindow_inject_text(g_window, "p");
	CHECK_STR(rows(list, 3), "0 2");
	CHECK_STR(rows(others, 2), "0 1");
	CHECK(Rwidget_get_search_count(bar) == 2);
	CHECK_STR(Rwidget_get_search_text(list), "p");
	test_key(g_window, R_KEY_DOWN, 0);
	CHECK(Rwidget_is_focused(list) && Rlist_view_get_selected(list) == 0);
	/* another target: the first one is whole again */
	Rsearch_bar_set_target(bar, others);
	Rdraw_frame();
	CHECK_STR(rows(list, 3), "0 1 2");
	CHECK_STR(rows(others, 2), "0");
	/* the bar goes away: its list does not stay filtered */
	Rwidget_destroy(bar);
	Rdraw_frame();
	CHECK_STR(rows(others, 2), "0 1");
	/* the list comes after the bar has a text */
	{
		static const char* late = "<VBox><SearchBar Name=\"find\" For=\"late\" Text=\"ro\"/><VBox Name=\"room\"/></VBox>";
		root = Rwidget_create_from_xml(late, strlen(late));
		Rwindow_set_content(g_window, root);
		Rdraw_frame();
		CHECK(Rsearch_bar_get_target(Rwidget_find(root, "find")) == R_INVALID_ID);
		list = Rwidget_create(R_WIDGET_LIST_VIEW);
		Rwidget_set_name(list, "late");
		Rlist_view_add_item(list, "Paris");
		Rlist_view_add_item(list, "Rome");
		Rwidget_add_child(Rwidget_find(root, "room"), list);
		Rdraw_frame();
		CHECK_STR(rows(list, 2), "1");
	}
}

/* ---- the screen readers ---- */

static void test_accessibility(void) {
	Rid list = make_list(), field;
	rvn_a11y_node_t node;
	rvn_a11y_id_t item;
	show(list);
	field = Rwidget_get_search_field(list);
	CHECK(rvn_a11y_child(list, 0) != 0 && rvn_a11y_child_count(list) == CITY_COUNT + 1);
	CHECK(rvn_a11y_describe((rvn_a11y_id_t)field, &node));
	CHECK(node.role == R_ROLE_TEXT_FIELD);
	CHECK_STR(node.name, "Search");
	CHECK(rvn_a11y_parent((rvn_a11y_id_t)field) == (rvn_a11y_id_t)list);
	type(list, "york");
	CHECK(rvn_a11y_describe((rvn_a11y_id_t)field, &node));
	CHECK_STR(node.description, "2 results");
	CHECK(rvn_a11y_child_count(list) == 3);
	/* an item is the one of the application, whatever its place */
	{
		int i;
		for (i = 0; i < rvn_a11y_child_count(list); i++) CHECK(rvn_a11y_index_in_parent(rvn_a11y_child(list, i)) == i);
	}
	CHECK(rvn_a11y_child(list, 0) == (rvn_a11y_id_t)field);
	item = rvn_a11y_child(list, 1);
	CHECK(rvn_a11y_describe(item, &node));
	CHECK_STR(node.name, "New York");
	CHECK(rvn_a11y_act(item, RVN_A11Y_SELECT));
	CHECK(Rlist_view_get_selected(list) == 5);
	Rwidget_focus(list);
	CHECK(rvn_a11y_focus(g_window) == item);
	{
		/* (the point of a row of a table is asked for) */
		Rid table = make_table();
		show(table);
		type(table, "new");
		item = rvn_a11y_child(table, 2);
		CHECK(rvn_a11y_describe(item, &node));
		CHECK(rvn_a11y_hit(g_window, node.x + node.width * 0.5f, node.y + node.height * 0.5f) == item);
		CHECK(rvn_a11y_act(item, RVN_A11Y_SELECT) && Rtable_get_selected(table) == 4);
	}
	list = make_list();
	show(list);
	field = Rwidget_get_search_field(list);
	/* the texts of the interface are those of the application */
	Rlocale_set_text("en", "Raven.Search", "Look for");
	Rwidget_set_search_text(list, "zug");
	Rwidget_set_search_placeholder(list, NULL);
	CHECK(rvn_a11y_describe((rvn_a11y_id_t)field, &node));
	CHECK_STR(node.description, "1 result");
	Rwidget_set_search_placeholder(list, "Find a city");
	Rdraw_frame();
	CHECK(rvn_a11y_describe((rvn_a11y_id_t)field, &node));
	CHECK_STR(node.name, "Find a city");
}

/* ---- XML, and what cannot be searched ---- */

static void test_xml(void) {
	static const char* const tags[] = { "ListView", "TreeView", "Table", "TreeTable", "TileView", "VBox", "HBox", "WrapBox", "ScrollBox" };
	char xml[160];
	size_t i;
	for (i = 0; i < sizeof(tags) / sizeof(tags[0]); i++) {
		Rid widget;
		snprintf(xml, sizeof(xml), "<%s Searchable=\"true\" SearchPlaceholder=\"Filter\"/>", tags[i]);
		widget = Rwidget_create_from_xml(xml, strlen(xml));
		CHECK(widget != R_INVALID_ID && Rwidget_is_searchable(widget));
		Rwindow_set_content(g_window, widget);
		Rdraw_frame();
		CHECK_STR(name_of(Rwidget_get_search_field(widget)), "Filter");
		/* nothing in it: the search finds nothing, and does no harm */
		type(widget, "x");
		CHECK(Rwidget_get_search_count(widget) == 0);
	}
	{
		Rid label = Rlabel_create("text");
		EXPECT_ERRORS_BEGIN();
		Rwidget_set_searchable(label, R_TRUE);
		Rwidget_set_search_text(label, "x");
		EXPECT_ERRORS_END(2);
		CHECK(!Rwidget_is_searchable(label));
		Rwidget_destroy(label);
	}
}

/* ---- every look draws it, in both directions ---- */

static void test_looks(void) {
	static const char* xml =
		"<VBox><ListView Name=\"a\" Searchable=\"true\" Items=\"Paris|Lyon|Porto\" Slot.Fill=\"1\"/>"
		"<TreeView Name=\"b\" Searchable=\"true\" Slot.Fill=\"1\"><Item Text=\"Europe\"><Item Text=\"Paris\"/></Item></TreeView>"
		"<Table Name=\"c\" Searchable=\"true\" Slot.Fill=\"1\"><Column Header=\"City\" Width=\"90\"/><Row>Paris</Row><Row>Rome</Row></Table>"
		"<HBox Name=\"d\" Searchable=\"true\"><Label Text=\"Paris\"/><Button Text=\"Rome\"/></HBox></VBox>";
	static const char* const names[] = { "a", "b", "c", "d" };
	static const char* const texts[] = { "par", "nothing", "" };
	int look, rtl;
	size_t i, t;
	for (rtl = 0; rtl < 2; rtl++) for (look = R_LOOK_RAVEN_DARK; look <= R_LOOK_MACOS_GLASS_LIGHT; look++) {
		Rid root = Rwidget_create_from_xml(xml, strlen(xml));
		Rlook_set((RLook)look);
		Rwidget_set_direction(root, rtl ? R_DIRECTION_RTL : R_DIRECTION_LTR);
		Rwindow_set_content(g_window, root);
		for (t = 0; t < 3; t++) {
			for (i = 0; i < 4; i++) Rwidget_set_search_text(Rwidget_find(root, names[i]), texts[t]);
			Rdraw_frame();
			for (i = 0; i < 4; i++) CHECK(Rwidget_get_search_count(Rwidget_find(root, names[i])) == (t == 0 ? 1 : t == 1 ? 0 : -1));
		}
	}
	Rlook_set(R_LOOK_RAVEN_DARK);
}

int main(void) {
	if (!test_init(1)) return 1;
	Rset_animations_enabled(R_FALSE);
	Rlook_set(R_LOOK_RAVEN_DARK);
	g_window = Rwindow_create("Search", (int)W, (int)H, 0);
	RUN(test_list);
	RUN(test_keyboard);
	RUN(test_scroll);
	RUN(test_virtual);
	RUN(test_deleted);
	RUN(test_table);
	RUN(test_table_multi);
	RUN(test_table_virtual);
	RUN(test_tree);
	RUN(test_tree_state);
	RUN(test_tree_table);
	RUN(test_tree_table_virtual);
	RUN(test_tiles);
	RUN(test_containers);
	RUN(test_search_bar);
	RUN(test_accessibility);
	RUN(test_xml);
	RUN(test_looks);
	Rwindow_destroy(g_window);
	Rshutdown();
	return test_report("test_list_search");
}
