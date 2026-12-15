/**
 * Raven example - web_browser
 * A browser in the manner of Safari: tabs, an address field in the bar of
 * the window, a sidebar with the favorites and the history, a favorites bar,
 * the favorites of Google Chrome imported, the tabs reopened at the next
 * launch.
 *
 *   CustomHeader + <HeaderBar ButtonSide="Left">   the bar of Safari, lights on the left
 *   <TabView Documents="true">                     one tab per page, closed by its button
 *   Rsystem_web_view_create                        a page, made when a tab is opened
 *   Rstate_set_string                              favorites, history and tabs kept between launches
 *
 * Every tab holds a SystemWebView (WKWebView on macOS, WebView2 on Windows).
 * Only the page of the active tab is painted, so only it is shown: the system
 * hides the others. Raven cannot draw over a page: the favorites and the
 * history are in a sidebar that pushes the page aside, not in menus over it.
 * Where the system has no web view Raven can embed, each tab shows a message
 * in place of its page (see examples/web_view).
 *
 * Keys: Ctrl+T new tab, Ctrl+W close it, Ctrl+Shift+T reopen it, Ctrl+Tab
 * the next one, Ctrl+L the address, Ctrl+R reload, Alt+Left / Alt+Right,
 * Ctrl+D favorite, Ctrl+Shift+B favorites bar, Ctrl+Shift+L sidebar,
 * Ctrl+H history.
 */

#include "../common/example.h"
#include "browser.h"

#include <stdint.h>
#include <time.h>

#ifndef RAVEN_EXAMPLE_DIR
#define RAVEN_EXAMPLE_DIR "."
#endif

#define START_PAGE RAVEN_EXAMPLE_DIR "/pages/start.html"
/* what is typed that is not an address is searched for here */
#define SEARCH_URL "https://duckduckgo.com/?q="
/* buttons of the favorites bar before its "More" button */
#define BAR_MAX 14
/* tabs that Ctrl+Shift+T can reopen */
#define CLOSED_MAX 25
/* rows of the history in the sidebar (the oldest are kept, not shown) */
#define HISTORY_SHOWN 600

static struct {
	Rid window, tabs, address, back, forward, star, star_icon, reload_icon, reload, progress;
	Rid favorites_bar, favorites_line, sidebar, sidebar_line, sidebar_tabs;
	Rid bookmark_tree, bookmark_search, bookmark_status, history_tree, history_search;
	Rid bookmark_menu, history_menu;
	/* the row the menu of the sidebar was opened on */
	Rid menu_tree, menu_item;
	Rid progress_timer, progress_hide;
	float progress_value;
	int show_bar, restoring, bookmarks_dirty, history_dirty;
	/* the address the field was last given by the active page */
	char shown_url[2048];
	char* closed[CLOSED_MAX];
	int closed_count;
	/* the folders of the buttons of the favorites bar */
	char* bar_folders[BAR_MAX];
	int bar_folder_count;
} app;

/* ===========================================================================
 *  Pages
 * ========================================================================= */

static Rid active_page(void) {
	int index = Rtab_view_get_active(app.tabs);
	return index < 0 ? R_INVALID_ID : Rtab_view_get_tab(app.tabs, index);
}

/* The start page has no address worth showing: the field stays empty, as in Safari. */
static int is_start_page(const char* url) {
	size_t length = url ? strlen(url) : 0;
	return length >= 16 && strcmp(url + length - 16, "pages/start.html") == 0;
}

/* The address of a page, "" for the start page. */
static const char* page_url(Rid page) {
	const char* url = Rsystem_web_view_get_url(page);
	return !url || is_start_page(url) ? "" : url;
}

/* Addresses kept in the history: the pages of the web and the files, not the start page nor about:blank. */
static int is_web_url(const char* url) {
	return url && (strncmp(url, "http://", 7) == 0 || strncmp(url, "https://", 8) == 0 || (strncmp(url, "file:", 5) == 0 && !is_start_page(url)));
}

/* Whether `word` is in `text`, the case of ASCII letters aside: the searches of the sidebar. */
static int contains_nocase(const char* text, const char* word) {
	size_t i, k, length = strlen(word);
	if (!length) return 1;
	for (i = 0; text[i]; i++) {
		for (k = 0; k < length && text[i + k]; k++) {
			char a = text[i + k], b = word[k];
			if (a >= 'A' && a <= 'Z') a = (char)(a - 'A' + 'a');
			if (b >= 'A' && b <= 'Z') b = (char)(b - 'A' + 'a');
			if (a != b) break;
		}
		if (k == length) return 1;
	}
	return 0;
}

/* A short text for a button or a tab: a longer one ends with an ellipsis. */
static void shorten(char* out, size_t size, const char* text, size_t max) {
	snprintf(out, size, "%s", text ? text : "");
	if (max + 4 < size && strlen(out) > max) {
		/* (not in the middle of a character of UTF-8) */
		size_t cut = max;
		while (cut > 0 && ((unsigned char)out[cut] & 0xC0) == 0x80) cut--;
		strcpy(out + cut, "...");
	}
}

/* The text of a tab: the title of its page, else its address without the scheme. */
static void update_tab_title(Rid page) {
	const char* title = Rsystem_web_view_get_title(page);
	const char* url = Rsystem_web_view_get_url(page);
	const char* scheme;
	char text[96];
	if (title && title[0]) shorten(text, sizeof(text), title, 28);
	else if (!url || !url[0] || is_start_page(url)) snprintf(text, sizeof(text), "Start Page");
	else {
		scheme = strstr(url, "://");
		shorten(text, sizeof(text), scheme ? scheme + 3 : url, 28);
	}
	Rtab_view_set_tab_title(app.tabs, page, text);
}

/* The tabs, kept for the next launch: the active one, then one address per line ("" for the start page). */
static void save_session(void) {
	int i, count = Rtab_view_get_tab_count(app.tabs);
	size_t size = 32;
	char* text;
	char* p;
	if (app.restoring) return;
	for (i = 0; i < count; i++) size += strlen(page_url(Rtab_view_get_tab(app.tabs, i))) + 1;
	text = (char*)malloc(size);
	if (!text) return;
	p = text + sprintf(text, "%d\n", Rtab_view_get_active(app.tabs));
	for (i = 0; i < count; i++) p += sprintf(p, "%s\n", page_url(Rtab_view_get_tab(app.tabs, i)));
	Rstate_set_string("browser.session", text);
	free(text);
}

/* ===========================================================================
 *  The start page: the favorites of the bar and the pages visited most
 * ========================================================================= */

typedef struct Text {
	char* data;
	size_t length, capacity;
} Text;

static void text_add(Text* text, const char* part) {
	size_t length = strlen(part);
	if (text->length + length + 1 > text->capacity) {
		size_t capacity = (text->length + length + 1) * 2;
		char* data = (char*)realloc(text->data, capacity);
		if (!data) return;
		text->data = data;
		text->capacity = capacity;
	}
	memcpy(text->data + text->length, part, length + 1);
	text->length += length;
}

static void text_add_entry(Text* text, int first, const char* title, const char* url) {
	char quoted[4200];
	text_add(text, first ? "{\"t\":" : ",{\"t\":");
	if (json_quote(title, quoted, sizeof(quoted)) < 0) json_quote("", quoted, sizeof(quoted));
	text_add(text, quoted);
	text_add(text, ",\"u\":");
	if (json_quote(url, quoted, sizeof(quoted)) < 0) json_quote("", quoted, sizeof(quoted));
	text_add(text, quoted);
	text_add(text, "}");
}

/* The page shows what it is given (start.html, window.ravenStart): it reads nothing itself. */
static void fill_start_page(Rid page) {
	Text text = { NULL, 0, 0 };
	int i, n = 0, frequent[8], count;
	text_add(&text, "window.ravenStart && window.ravenStart({\"favorites\":[");
	for (i = 0; i < bookmarks_count() && n < 16; i++) {
		const Bookmark* item = bookmarks_get(i);
		if (strcmp(item->folder, BOOKMARKS_BAR) != 0) continue;
		text_add_entry(&text, n++ == 0, item->title, item->url);
	}
	text_add(&text, "],\"frequent\":[");
	count = history_most_visited(frequent, 8);
	for (i = 0; i < count; i++) {
		const HistoryEntry* entry = history_get(frequent[i]);
		text_add_entry(&text, i == 0, entry->title[0] ? entry->title : entry->url, entry->url);
	}
	text_add(&text, "]})");
	if (text.data) Rsystem_web_view_run_javascript(page, text.data, NULL, NULL);
	free(text.data);
}

static void fill_start_pages(void) {
	int i;
	for (i = 0; i < Rtab_view_get_tab_count(app.tabs); i++) {
		Rid page = Rtab_view_get_tab(app.tabs, i);
		if (is_start_page(Rsystem_web_view_get_url(page))) fill_start_page(page);
	}
}

/* ===========================================================================
 *  The bar: address, star, reload, progress
 * ========================================================================= */

static void update_star(void) {
	Rid page = active_page();
	const char* url = page != R_INVALID_ID ? page_url(page) : "";
	int marked = url[0] && bookmarks_find_url(url) >= 0;
	if (marked) Rimage_set_tint_color(app.star_icon, 0.96f, 0.65f, 0.14f, 1.0f);
	else Rimage_set_tint_text(app.star_icon, R_TRUE);
	Rwidget_set_enabled(app.star, url[0] != '\0');
	Rwidget_set_tooltip(app.star, marked ? "Remove from Favorites (Ctrl+D)" : "Add to Favorites (Ctrl+D)");
}

static void progress_hide(Rid timer, void* user_data) {
	(void)timer;
	(void)user_data;
	app.progress_hide = R_INVALID_ID;
	if (app.progress_timer == R_INVALID_ID) Rwidget_set_visibility(app.progress, R_HIDDEN);
}

/* While the page loads, the line moves on, slower and slower: the engine tells no percentage. */
static void progress_tick(Rid timer, void* user_data) {
	(void)timer;
	(void)user_data;
	app.progress_value += (0.92f - app.progress_value) * 0.025f;
	Rprogress_bar_set_value(app.progress, app.progress_value);
}

static void progress_set(int loading) {
	if (loading && app.progress_timer == R_INVALID_ID) {
		if (app.progress_hide != R_INVALID_ID) Rtimer_destroy(app.progress_hide);
		app.progress_hide = R_INVALID_ID;
		app.progress_value = 0.08f;
		Rprogress_bar_set_value(app.progress, app.progress_value);
		Rwidget_set_visibility(app.progress, R_VISIBLE);
		app.progress_timer = Rtimer_create(1.0 / 60.0, R_TRUE, progress_tick, NULL);
	} else if (!loading && app.progress_timer != R_INVALID_ID) {
		/* it fills, then goes */
		Rtimer_destroy(app.progress_timer);
		app.progress_timer = R_INVALID_ID;
		Rprogress_bar_set_value(app.progress, 1.0f);
		if (app.progress_hide == R_INVALID_ID) app.progress_hide = Rtimer_create(0.35, R_FALSE, progress_hide, NULL);
	}
}

/* The bar follows the active page; force: even over what is being typed (another tab). */
static void refresh(int force) {
	Rid page = active_page();
	const char* url;
	const char* title;
	int loading;
	if (page == R_INVALID_ID) return;
	url = Rsystem_web_view_get_url(page);
	if (!url) url = "";
	/* what is being typed stays while the page loads */
	if (force || (strcmp(url, app.shown_url) != 0 && !Rwidget_is_focused(app.address))) {
		snprintf(app.shown_url, sizeof(app.shown_url), "%s", url);
		Rtext_input_set_text(app.address, is_start_page(url) ? "" : url);
	}
	Rwidget_set_enabled(app.back, Rsystem_web_view_can_go_back(page));
	Rwidget_set_enabled(app.forward, Rsystem_web_view_can_go_forward(page));
	loading = Rsystem_web_view_is_supported() && Rsystem_web_view_is_loading(page);
	Rimage_set_texture(app.reload_icon, Ricon_get(loading ? "close" : "refresh"));
	Rwidget_set_tooltip(app.reload, loading ? "Stop loading this page" : "Reload this page (Ctrl+R)");
	progress_set(loading);
	update_star();
	title = Rsystem_web_view_get_title(page);
	Rwindow_set_title(app.window, title && title[0] ? title : "Raven - web browser");
}

/* ===========================================================================
 *  The favorites bar
 * ========================================================================= */

static void open_url(const char* url, int new_tab);
static void show_sidebar(int show, int tab);
static void reveal_folder(const char* folder);

static void on_bar_bookmark(Rid button, void* user_data) {
	const Bookmark* item = bookmarks_get((int)(intptr_t)user_data);
	(void)button;
	if (item) open_url(item->url, R_FALSE);
}

static void on_bar_folder(Rid button, void* user_data) {
	int index = (int)(intptr_t)user_data;
	(void)button;
	show_sidebar(R_TRUE, 0);
	reveal_folder(index >= 0 && index < app.bar_folder_count ? app.bar_folders[index] : BOOKMARKS_BAR);
}

static Rid bar_button(const char* text, const char* icon, const char* tooltip) {
	Rid button = Rwidget_create(R_WIDGET_BUTTON);
	Rid row = Rwidget_create(R_WIDGET_HBOX);
	Rid label = Rlabel_create(text);
	Rbutton_set_style(button, R_BUTTON_FLAT);
	Rpanel_set_spacing(row, 5.0f);
	if (icon) {
		Rid image = Rwidget_create(R_WIDGET_IMAGE);
		Rimage_set_texture(image, Ricon_get(icon));
		Rwidget_set_size(image, 13.0f, 13.0f);
		Rwidget_add_child(row, image);
		Rslot_set_valign(image, R_VALIGN_CENTER);
	}
	Rwidget_add_child(row, label);
	Rslot_set_valign(label, R_VALIGN_CENTER);
	Rwidget_add_child(button, row);
	if (tooltip) Rwidget_set_tooltip(button, tooltip);
	Rwidget_add_child(app.favorites_bar, button);
	Rslot_set_valign(button, R_VALIGN_CENTER);
	return button;
}

/* One button per favorite of "Favorites", one per folder of it, in the order of the favorites. */
static void rebuild_favorites_bar(void) {
	int i, shown = 0, more = 0;
	while (Rwidget_get_child_count(app.favorites_bar) > 0) Rwidget_destroy(Rwidget_get_child(app.favorites_bar, 0));
	for (i = 0; i < app.bar_folder_count; i++) free(app.bar_folders[i]);
	app.bar_folder_count = 0;
	for (i = 0; i < bookmarks_count(); i++) {
		const Bookmark* item = bookmarks_get(i);
		char text[80];
		Rid button;
		if (!bookmarks_folder_in(item->folder, BOOKMARKS_BAR)) continue;
		if (strcmp(item->folder, BOOKMARKS_BAR) == 0) {
			if (shown == BAR_MAX) {
				more = 1;
				break;
			}
			shorten(text, sizeof(text), item->title, 22);
			button = bar_button(text, NULL, item->url);
			Rbutton_set_clicked_callback(button, on_bar_bookmark, (void*)(intptr_t)i);
			shown++;
		} else {
			/* "Favorites/News/World": the button of "Favorites/News", once */
			const char* name = item->folder + strlen(BOOKMARKS_BAR) + 1;
			const char* slash = strchr(name, '/');
			size_t length = slash ? (size_t)(slash - item->folder) : strlen(item->folder);
			char folder_name[256];
			int k, known = 0;
			for (k = 0; k < app.bar_folder_count; k++) {
				if (strlen(app.bar_folders[k]) == length && strncmp(app.bar_folders[k], item->folder, length) == 0) known = 1;
			}
			if (known) continue;
			if (shown == BAR_MAX) {
				more = 1;
				break;
			}
			app.bar_folders[app.bar_folder_count] = (char*)malloc(length + 1);
			if (!app.bar_folders[app.bar_folder_count]) continue;
			memcpy(app.bar_folders[app.bar_folder_count], item->folder, length);
			app.bar_folders[app.bar_folder_count][length] = '\0';
			snprintf(folder_name, sizeof(folder_name), "%s", app.bar_folders[app.bar_folder_count] + strlen(BOOKMARKS_BAR) + 1);
			shorten(text, sizeof(text), folder_name, 22);
			button = bar_button(text, "folder", "Show this folder in the sidebar");
			Rbutton_set_clicked_callback(button, on_bar_folder, (void*)(intptr_t)app.bar_folder_count);
			app.bar_folder_count++;
			shown++;
		}
	}
	if (more) {
		Rid button = bar_button("More", "chevron-right", "All the favorites, in the sidebar");
		Rbutton_set_clicked_callback(button, on_bar_folder, (void*)(intptr_t)-1);
	}
	if (shown == 0) {
		Rid label = Rlabel_create("Favorites show here: press the star of the address field (Ctrl+D), or import them from Chrome in the sidebar (Ctrl+Shift+L).");
		Rwidget_set_opacity(label, 0.55f);
		Rwidget_add_child(app.favorites_bar, label);
		Rslot_set_valign(label, R_VALIGN_CENTER);
		Rslot_set_padding(label, 6.0f, 0.0f, 0.0f, 0.0f);
	}
}

static void show_favorites_bar(int show) {
	app.show_bar = show;
	Rwidget_set_visibility(app.favorites_bar, show ? R_VISIBLE : R_COLLAPSED);
	Rwidget_set_visibility(app.favorites_line, show ? R_VISIBLE : R_COLLAPSED);
	Rstate_set_string("browser.favorites_bar", show ? "1" : "0");
}

/* ===========================================================================
 *  The sidebar: favorites
 * ========================================================================= */

/* The path of a folder row: the names of the rows above it and its own, with '/'. */
static void folder_path(Rid item, char* out, size_t size) {
	char rest[1024];
	Rid parent = Rtree_item_get_parent(item);
	if (parent == R_INVALID_ID) {
		snprintf(out, size, "%s", Rtree_item_get_text(item));
		return;
	}
	folder_path(parent, rest, sizeof(rest));
	snprintf(out, size, "%s/%s", rest, Rtree_item_get_text(item));
}

static Rid tree_child(Rid tree, Rid parent, int index) {
	return parent == R_INVALID_ID ? Rtree_view_get_item(tree, index) : Rtree_item_get_child(parent, index);
}

static int tree_child_count(Rid tree, Rid parent) {
	return parent == R_INVALID_ID ? Rtree_view_get_item_count(tree) : Rtree_item_get_child_count(parent);
}

static Rid find_folder_row(Rid parent, const char* folder) {
	int i, count = tree_child_count(app.bookmark_tree, parent);
	for (i = 0; i < count; i++) {
		Rid item = tree_child(app.bookmark_tree, parent, i);
		char path[1024];
		if (Rtree_item_get_user_handle(item)) continue;
		folder_path(item, path, sizeof(path));
		if (strcmp(path, folder) == 0) return item;
		if (bookmarks_folder_in(folder, path)) return find_folder_row(item, folder);
	}
	return R_INVALID_ID;
}

/* The open folders, to open them again once the tree is rebuilt. */
typedef struct Expanded {
	char** paths;
	int count;
} Expanded;

static void collect_expanded(Rid parent, Expanded* expanded) {
	int i, count = tree_child_count(app.bookmark_tree, parent);
	for (i = 0; i < count; i++) {
		Rid item = tree_child(app.bookmark_tree, parent, i);
		char path[1024];
		char** paths;
		if (Rtree_item_get_user_handle(item) || !Rtree_item_is_expanded(item)) continue;
		folder_path(item, path, sizeof(path));
		paths = (char**)realloc(expanded->paths, (size_t)(expanded->count + 1) * sizeof(char*));
		if (!paths) return;
		expanded->paths = paths;
		expanded->paths[expanded->count++] = browser_strdup(path);
		collect_expanded(item, expanded);
	}
}

static Rid add_bookmark_row(Rid parent, int index) {
	Rid row = Rtree_view_add_item(app.bookmark_tree, parent, bookmarks_get(index)->title);
	Rtree_item_set_icon(row, Ricon_get("link"), 0.0f, 0.0f, 1.0f, 1.0f);
	Rtree_item_set_user_handle(row, (void*)(intptr_t)(index + 1));
	return row;
}

static void rebuild_bookmark_tree(void) {
	const char* filter = Rtext_input_get_text(app.bookmark_search);
	Expanded expanded = { NULL, 0 };
	int i, first = Rtree_view_get_item_count(app.bookmark_tree) == 0;
	app.bookmarks_dirty = R_FALSE;
	collect_expanded(R_INVALID_ID, &expanded);
	Rtree_view_clear_items(app.bookmark_tree);
	if (filter && filter[0]) {
		/* a search: the favorites that match, without their folders */
		for (i = 0; i < bookmarks_count(); i++) {
			const Bookmark* item = bookmarks_get(i);
			if (contains_nocase(item->title, filter) || contains_nocase(item->url, filter)) add_bookmark_row(R_INVALID_ID, i);
		}
	} else {
		const char** folders;
		int count = bookmarks_folders(&folders);
		Rid* rows = (Rid*)calloc((size_t)count, sizeof(Rid));
		for (i = 0; rows && i < count; i++) {
			const char* slash = strrchr(folders[i], '/');
			Rid parent = R_INVALID_ID;
			int k;
			for (k = 0; slash && k < i; k++) {
				if (strlen(folders[k]) == (size_t)(slash - folders[i]) && strncmp(folders[k], folders[i], (size_t)(slash - folders[i])) == 0) parent = rows[k];
			}
			rows[i] = Rtree_view_add_item(app.bookmark_tree, parent, slash ? slash + 1 : folders[i]);
			Rtree_item_set_icon(rows[i], Ricon_get("folder"), 0.0f, 0.0f, 1.0f, 1.0f);
			/* the bar is open at the first launch, and the folders that were open stay open */
			if (first && strcmp(folders[i], BOOKMARKS_BAR) == 0) Rtree_item_set_expanded(rows[i], R_TRUE);
			for (k = 0; k < expanded.count; k++) {
				if (strcmp(expanded.paths[k], folders[i]) == 0) Rtree_item_set_expanded(rows[i], R_TRUE);
			}
		}
		for (i = 0; rows && i < bookmarks_count(); i++) {
			int k;
			for (k = 0; k < count; k++) {
				if (strcmp(folders[k], bookmarks_get(i)->folder) == 0) {
					add_bookmark_row(rows[k], i);
					break;
				}
			}
		}
		free(rows);
	}
	for (i = 0; i < expanded.count; i++) free(expanded.paths[i]);
	free(expanded.paths);
}

static void reveal_folder(const char* folder) {
	Rid row, parent;
	if (app.bookmarks_dirty || Rtext_input_get_text(app.bookmark_search)[0]) {
		Rtext_input_set_text(app.bookmark_search, "");
		rebuild_bookmark_tree();
	}
	row = find_folder_row(R_INVALID_ID, folder);
	if (row == R_INVALID_ID) return;
	for (parent = row; parent != R_INVALID_ID; parent = Rtree_item_get_parent(parent)) Rtree_item_set_expanded(parent, R_TRUE);
	Rtree_view_set_selected_item(app.bookmark_tree, row);
	Rtree_view_scroll_to_item(app.bookmark_tree, row);
}

/* After every change of the favorites: kept, and shown everywhere they are. */
static void bookmarks_changed(void) {
	bookmarks_save();
	rebuild_favorites_bar();
	if (Rwidget_get_visibility(app.sidebar) == R_VISIBLE) rebuild_bookmark_tree();
	else app.bookmarks_dirty = R_TRUE;
	update_star();
	fill_start_pages();
}

/* ===========================================================================
 *  The sidebar: history
 * ========================================================================= */

/* "Today", "Yesterday", the day of the week, else the date. */
static void day_label(long long seconds, char* out, size_t size) {
	time_t now = time(NULL), when = (time_t)seconds;
	struct tm today, day;
	int days;
	today = *localtime(&now);
	day = *localtime(&when);
	today.tm_hour = today.tm_min = today.tm_sec = 0;
	day.tm_hour = day.tm_min = day.tm_sec = 0;
	days = (int)((mktime(&today) - mktime(&day) + 43200) / 86400);
	if (days <= 0) snprintf(out, size, "Today");
	else if (days == 1) snprintf(out, size, "Yesterday");
	else strftime(out, size, days < 7 ? "%A" : "%d %B %Y", &day);
}

static void rebuild_history_tree(void) {
	const char* filter = Rtext_input_get_text(app.history_search);
	Rid group = R_INVALID_ID;
	char label[64], last[64] = "";
	int i, shown = 0, groups = 0;
	app.history_dirty = R_FALSE;
	Rtree_view_clear_items(app.history_tree);
	for (i = 0; i < history_count() && shown < HISTORY_SHOWN; i++) {
		const HistoryEntry* entry = history_get(i);
		Rid row;
		if (filter && filter[0] && !contains_nocase(entry->title, filter) && !contains_nocase(entry->url, filter)) continue;
		/* one group per day, the two newest open */
		day_label(entry->time, label, sizeof(label));
		if (strcmp(label, last) != 0) {
			snprintf(last, sizeof(last), "%s", label);
			group = Rtree_view_add_item(app.history_tree, R_INVALID_ID, label);
			Rtree_item_set_icon(group, Ricon_get("clock"), 0.0f, 0.0f, 1.0f, 1.0f);
			if (groups++ < 2 || (filter && filter[0])) Rtree_item_set_expanded(group, R_TRUE);
		}
		row = Rtree_view_add_item(app.history_tree, group, entry->title[0] ? entry->title : entry->url);
		Rtree_item_set_icon(row, Ricon_get("file"), 0.0f, 0.0f, 1.0f, 1.0f);
		Rtree_item_set_user_handle(row, (void*)(intptr_t)(i + 1));
		shown++;
	}
}

static void history_changed(void) {
	history_save();
	if (Rwidget_get_visibility(app.sidebar) == R_VISIBLE && Rtab_view_get_active(app.sidebar_tabs) == 1) rebuild_history_tree();
	else app.history_dirty = R_TRUE;
}

/* tab: 0 favorites, 1 history, -1 the one shown. */
static void show_sidebar(int show, int tab) {
	Rwidget_set_visibility(app.sidebar, show ? R_VISIBLE : R_COLLAPSED);
	Rwidget_set_visibility(app.sidebar_line, show ? R_VISIBLE : R_COLLAPSED);
	Rstate_set_string("browser.sidebar", show ? "1" : "0");
	if (!show) return;
	if (tab >= 0) Rtab_view_set_active(app.sidebar_tabs, tab);
	if (app.bookmarks_dirty) rebuild_bookmark_tree();
	if (app.history_dirty) rebuild_history_tree();
}

static int sidebar_shows(int tab) {
	return Rwidget_get_visibility(app.sidebar) == R_VISIBLE && Rtab_view_get_active(app.sidebar_tabs) == tab;
}

/* ===========================================================================
 *  Tabs
 * ========================================================================= */

static void on_web_event(Rid page, RSystemWebViewEvent event, void* user_data) {
	const char* url = Rsystem_web_view_get_url(page);
	(void)user_data;
	update_tab_title(page);
	if (event == R_SYSTEM_WEB_VIEW_NAVIGATED) {
		if (is_web_url(url)) {
			history_visit(url, Rsystem_web_view_get_title(page));
			history_changed();
		}
		save_session();
	} else if (event == R_SYSTEM_WEB_VIEW_TITLE) {
		if (is_web_url(url)) {
			history_set_title(url, Rsystem_web_view_get_title(page));
			history_changed();
		}
	} else if (event == R_SYSTEM_WEB_VIEW_LOADED && is_start_page(url)) {
		fill_start_page(page);
	}
	if (page == active_page()) refresh(R_FALSE);
}

/* url: NULL or "" for the start page. */
static Rid open_tab(const char* url, int focus_address) {
	Rid page = Rsystem_web_view_create();
	Rsystem_web_view_set_event_callback(page, on_web_event, NULL);
	Rtab_view_add_tab(app.tabs, "Start Page", page);
	if (url && url[0]) Rsystem_web_view_load_url(page, url);
	else Rsystem_web_view_load_file(page, START_PAGE);
	update_tab_title(page);
	if (app.restoring) return page;
	Rtab_view_show_tab(app.tabs, page);
	refresh(R_TRUE);
	/* a new tab waits for an address */
	if (focus_address) {
		Rwidget_focus(app.address);
		Rtext_input_select_all(app.address);
	}
	save_session();
	return page;
}

static void open_url(const char* url, int new_tab) {
	Rid page = active_page();
	if (new_tab || page == R_INVALID_ID) {
		open_tab(url, R_FALSE);
		return;
	}
	Rsystem_web_view_load_url(page, url);
	update_tab_title(page);
	Rwidget_focus(page);
}

static void remember_closed(Rid page) {
	const char* url = page_url(page);
	if (!url[0]) return;
	if (app.closed_count == CLOSED_MAX) {
		free(app.closed[0]);
		memmove(app.closed, app.closed + 1, (CLOSED_MAX - 1) * sizeof(char*));
		app.closed_count--;
	}
	app.closed[app.closed_count++] = browser_strdup(url);
}

/* The last tab is not closed: it goes back to the start page. */
static int on_tab_close(Rid tabs, int index, Rid page, void* user_data) {
	(void)index;
	(void)user_data;
	remember_closed(page);
	if (Rtab_view_get_tab_count(tabs) > 1) return R_TRUE;
	Rsystem_web_view_load_file(page, START_PAGE);
	return R_FALSE;
}

static void on_tab_changed(Rid tabs, int index, void* user_data) {
	(void)tabs;
	(void)index;
	(void)user_data;
	refresh(R_TRUE);
	save_session();
}

static void close_active_tab(void) {
	Rid page = active_page();
	if (page == R_INVALID_ID) return;
	if (on_tab_close(app.tabs, Rtab_view_get_active(app.tabs), page, NULL)) Rwidget_destroy(page);
	refresh(R_TRUE);
	save_session();
}

/* The tabs of the last launch, or a start page. */
static void restore_session(void) {
	const char* text = Rstate_get_string("browser.session", NULL);
	char* copy;
	char* line;
	char* next;
	int active = 0, count = 0;
	if (!text) {
		open_tab(NULL, R_TRUE);
		return;
	}
	copy = browser_strdup(text);
	app.restoring = R_TRUE;
	/* every line ends with '\n'; an empty one is a start page */
	for (line = copy; line && (next = strchr(line, '\n')) != NULL; line = next) {
		*next++ = '\0';
		if (line == copy) active = atoi(line);
		else {
			open_tab(line, R_FALSE);
			count++;
		}
	}
	free(copy);
	app.restoring = R_FALSE;
	if (count == 0) {
		open_tab(NULL, R_TRUE);
		return;
	}
	if (active < 0 || active >= count) active = 0;
	Rtab_view_set_active(app.tabs, active);
	refresh(R_TRUE);
}

/* ===========================================================================
 *  The address field
 * ========================================================================= */

/* Letters, digits and -_.~ as they are, the rest as %XX: the query of a search. */
static void url_encode(const char* text, char* out, size_t size) {
	static const char hex[] = "0123456789ABCDEF";
	size_t n = 0;
	for (; *text && n + 4 < size; text++) {
		unsigned char c = (unsigned char)*text;
		if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.' || c == '~') out[n++] = (char)c;
		else if (c == ' ') out[n++] = '+';
		else {
			out[n++] = '%';
			out[n++] = hex[c >> 4];
			out[n++] = hex[c & 15];
		}
	}
	out[n] = '\0';
}

/* What is typed: an address (with or without its scheme), or words to search for. */
static void action_go(Rid sender, const char* action, void* user_data) {
	const char* text = Rtext_input_get_text(app.address);
	char url[2048], query[1536];
	(void)sender;
	(void)action;
	(void)user_data;
	while (text && *text == ' ') text++;
	if (!text || !text[0]) return;
	if (strstr(text, "://") || strncmp(text, "about:", 6) == 0) snprintf(url, sizeof(url), "%s", text);
	else if (!strchr(text, ' ') && (strchr(text, '.') || strncmp(text, "localhost", 9) == 0)) snprintf(url, sizeof(url), "https://%s", text);
	else {
		url_encode(text, query, sizeof(query));
		snprintf(url, sizeof(url), "%s%s", SEARCH_URL, query);
	}
	open_url(url, R_FALSE);
}

/* ===========================================================================
 *  The rows of the sidebar
 * ========================================================================= */

/* The address of a row of a tree of the sidebar, or NULL for a folder or a day. */
static const char* row_url(Rid tree, Rid item) {
	int index;
	if (item == R_INVALID_ID) return NULL;
	index = (int)(intptr_t)Rtree_item_get_user_handle(item) - 1;
	if (index < 0) return NULL;
	if (tree == app.bookmark_tree) return bookmarks_get(index) ? bookmarks_get(index)->url : NULL;
	return history_get(index) ? history_get(index)->url : NULL;
}

static void on_row_activated(Rid tree, Rid item, void* user_data) {
	const char* url = row_url(tree, item);
	(void)user_data;
	if (url) open_url(url, R_FALSE);
}

/* Deletes a row: a favorite, a folder and what it holds, or a page of the history. */
static void delete_row(Rid tree, Rid item) {
	int index;
	if (item == R_INVALID_ID) return;
	index = (int)(intptr_t)Rtree_item_get_user_handle(item) - 1;
	if (tree == app.history_tree) {
		if (index < 0) return;
		history_remove(index);
		history_save();
		rebuild_history_tree();
		fill_start_pages();
		return;
	}
	if (index >= 0) {
		bookmarks_remove(index);
	} else {
		char path[1024], question[1300];
		folder_path(item, path, sizeof(path));
		snprintf(question, sizeof(question), "Delete the folder \"%s\" and every favorite in it?", Rtree_item_get_text(item));
		if (Rmessage_box(app.window, "Delete a folder", question, R_MESSAGE_YES_NO) != R_MESSAGE_RESULT_YES) return;
		bookmarks_remove_folder(path);
	}
	bookmarks_changed();
	rebuild_bookmark_tree();
}

static void on_menu_open(Rid menu_item, void* user_data) {
	const char* url = row_url(app.menu_tree, app.menu_item);
	(void)menu_item;
	if (url) open_url(url, (int)(intptr_t)user_data);
}

static void on_menu_copy(Rid menu_item, void* user_data) {
	const char* url = row_url(app.menu_tree, app.menu_item);
	(void)menu_item;
	(void)user_data;
	if (url) Rclipboard_set_text(url);
}

static void on_menu_delete(Rid menu_item, void* user_data) {
	(void)menu_item;
	(void)user_data;
	delete_row(app.menu_tree, app.menu_item);
}

/* The menu of a row opens over the sidebar, beside the page: never over it. */
static void on_row_menu(Rid tree, Rid item, float x, float y, void* user_data) {
	(void)user_data;
	if (!row_url(tree, item)) return;
	app.menu_tree = tree;
	app.menu_item = item;
	Rmenu_open(tree == app.bookmark_tree ? app.bookmark_menu : app.history_menu, app.window, x, y);
}

static Rid make_row_menu(const char* delete_text) {
	Rid menu = Rwidget_create(R_WIDGET_MENU);
	Rmenu_item_set_clicked_callback(Rmenu_add_item(menu, "Open"), on_menu_open, (void*)(intptr_t)R_FALSE);
	Rmenu_item_set_clicked_callback(Rmenu_add_item(menu, "Open in New Tab"), on_menu_open, (void*)(intptr_t)R_TRUE);
	Rmenu_item_set_clicked_callback(Rmenu_add_item(menu, "Copy Address"), on_menu_copy, NULL);
	Rmenu_add_separator(menu);
	Rmenu_item_set_clicked_callback(Rmenu_add_item(menu, delete_text), on_menu_delete, NULL);
	return menu;
}

static void on_bookmark_search(Rid input, const char* text, void* user_data) {
	(void)input;
	(void)text;
	(void)user_data;
	rebuild_bookmark_tree();
}

static void on_history_search(Rid input, const char* text, void* user_data) {
	(void)input;
	(void)text;
	(void)user_data;
	rebuild_history_tree();
}

static void on_sidebar_tab(Rid tabs, int index, void* user_data) {
	(void)tabs;
	(void)user_data;
	if (index == 1 && app.history_dirty) rebuild_history_tree();
	if (index == 0 && app.bookmarks_dirty) rebuild_bookmark_tree();
}

/* ===========================================================================
 *  Import
 * ========================================================================= */

static void show_import(const ChromeImport* result, const char* from) {
	char text[1400];
	if (result->profiles == 0) snprintf(text, sizeof(text), "%s", result->error);
	else snprintf(text, sizeof(text), "%d favorites in %d folders imported from %s%s. Its bar is in Favorites > Chrome.",
		result->bookmarks, result->folders, from, result->profiles > 1 ? " (every profile)" : "");
	Rlabel_set_text(app.bookmark_status, text);
	if (result->profiles == 0) return;
	bookmarks_changed();
	show_sidebar(R_TRUE, 0);
	reveal_folder(BOOKMARKS_BAR);
}

static void action_import(Rid sender, const char* action, void* user_data) {
	ChromeImport result;
	(void)sender;
	(void)user_data;
	if (strcmp(action, "browser.import_chrome") == 0) {
		result = chrome_import_all();
		show_import(&result, "Chrome");
	} else {
		RFileDialogDesc desc;
		const char* path;
		memset(&desc, 0, sizeof(desc));
		desc.parent = app.window;
		desc.title = "Import a Bookmarks file of Chrome, Edge or Brave";
		path = Rfile_dialog_open(&desc);
		if (!path) return;
		result = chrome_import_file(path, "file");
		show_import(&result, "the file");
	}
}

/* ===========================================================================
 *  Actions
 * ========================================================================= */

/* The star: the page goes into Favorites, or out of every folder it is in. */
static void toggle_bookmark(Rid page) {
	const char* url = page_url(page);
	int index;
	if (!url[0]) return;
	if (bookmarks_find_url(url) >= 0) {
		while ((index = bookmarks_find_url(url)) >= 0) bookmarks_remove(index);
	} else {
		bookmarks_add(BOOKMARKS_BAR, Rsystem_web_view_get_title(page), url);
	}
	bookmarks_changed();
}

static void action_browser(Rid sender, const char* action, void* user_data) {
	Rid page = active_page();
	(void)sender;
	(void)user_data;
	if (strcmp(action, "browser.new_tab") == 0) open_tab(NULL, R_TRUE);
	else if (strcmp(action, "browser.close_tab") == 0) close_active_tab();
	else if (strcmp(action, "browser.reopen_tab") == 0) {
		if (app.closed_count > 0) {
			char* url = app.closed[--app.closed_count];
			open_tab(url, R_FALSE);
			free(url);
		}
	} else if (strcmp(action, "browser.next_tab") == 0 || strcmp(action, "browser.previous_tab") == 0) {
		int count = Rtab_view_get_tab_count(app.tabs);
		int step = strcmp(action, "browser.next_tab") == 0 ? 1 : count - 1;
		if (count > 1) Rtab_view_set_active(app.tabs, (Rtab_view_get_active(app.tabs) + step) % count);
	} else if (strcmp(action, "browser.focus_address") == 0) {
		Rwidget_focus(app.address);
		Rtext_input_select_all(app.address);
	} else if (strcmp(action, "browser.sidebar") == 0) {
		show_sidebar(Rwidget_get_visibility(app.sidebar) != R_VISIBLE, -1);
	} else if (strcmp(action, "browser.history") == 0) {
		int shown = sidebar_shows(1);
		show_sidebar(!shown, 1);
		if (!shown) Rwidget_focus(app.history_search);
	} else if (strcmp(action, "browser.favorites_bar") == 0) {
		show_favorites_bar(!app.show_bar);
	} else if (strcmp(action, "browser.bookmark_delete") == 0) {
		delete_row(app.bookmark_tree, Rtree_view_get_selected_item(app.bookmark_tree));
	} else if (strcmp(action, "browser.history_delete") == 0) {
		delete_row(app.history_tree, Rtree_view_get_selected_item(app.history_tree));
	} else if (strcmp(action, "browser.history_clear") == 0) {
		if (history_count() > 0 && Rmessage_box(app.window, "Clear history", "Forget every page visited?", R_MESSAGE_YES_NO) == R_MESSAGE_RESULT_YES) {
			history_clear();
			history_save();
			rebuild_history_tree();
			fill_start_pages();
		}
	}
	if (page == R_INVALID_ID) return;
	if (strcmp(action, "browser.back") == 0) Rsystem_web_view_go_back(page);
	else if (strcmp(action, "browser.forward") == 0) Rsystem_web_view_go_forward(page);
	else if (strcmp(action, "browser.reload") == 0) {
		/* while it loads, the button stops */
		if (Rsystem_web_view_is_loading(page)) Rsystem_web_view_stop(page);
		else Rsystem_web_view_reload(page);
	} else if (strcmp(action, "browser.bookmark") == 0) toggle_bookmark(page);
	else if (strcmp(action, "browser.share") == 0) {
		const char* url = page_url(page);
		if (url[0]) Rclipboard_set_text(url);
	}
}

int main(void) {
	static const char* actions[] = {
		"browser.new_tab", "browser.close_tab", "browser.reopen_tab", "browser.next_tab", "browser.previous_tab",
		"browser.focus_address", "browser.back", "browser.forward", "browser.reload", "browser.share",
		"browser.bookmark", "browser.sidebar", "browser.history", "browser.favorites_bar",
		"browser.bookmark_delete", "browser.history_delete", "browser.history_clear"
	};
	size_t i;
	/* the folder of the favorites, the history and the tabs (Rstate_get_path) */
	Rapp_set_id("org.raven.examples.web_browser");
	if (!example_init("Raven web browser")) return 1;
	/* the look of macOS, on every system */
	Rlook_set(R_LOOK_MACOS_LIGHT);
	if (!Rsystem_web_view_is_supported()) fprintf(stderr, "This system has no web view Raven can embed: each tab shows a message.\n");

	Raction_bind("browser.go", action_go, NULL);
	Raction_bind("browser.import_chrome", action_import, NULL);
	Raction_bind("browser.import_file", action_import, NULL);
	for (i = 0; i < sizeof(actions) / sizeof(actions[0]); i++) Raction_bind(actions[i], action_browser, NULL);

	app.window = Rwindow_create_from_xml_file(RAVEN_EXAMPLE_DIR "/web_browser.xml");
	if (app.window == R_INVALID_ID) {
		Rshutdown();
		return 1;
	}
#define FIND(field, name) app.field = Rwidget_find(app.window, name)
	FIND(tabs, "tabs"); FIND(address, "address"); FIND(back, "back"); FIND(forward, "forward");
	FIND(star, "star"); FIND(star_icon, "star_icon"); FIND(reload_icon, "reload_icon"); FIND(reload, "reload");
	FIND(progress, "progress"); FIND(favorites_bar, "favorites_bar"); FIND(favorites_line, "favorites_line");
	FIND(sidebar, "sidebar"); FIND(sidebar_line, "sidebar_line"); FIND(sidebar_tabs, "sidebar_tabs");
	FIND(bookmark_tree, "bookmark_tree"); FIND(bookmark_search, "bookmark_search"); FIND(bookmark_status, "bookmark_status");
	FIND(history_tree, "history_tree"); FIND(history_search, "history_search");
#undef FIND
	app.progress_timer = app.progress_hide = R_INVALID_ID;

	Rtab_view_set_close_callback(app.tabs, on_tab_close, NULL);
	Rtab_view_set_changed_callback(app.tabs, on_tab_changed, NULL);
	Rtab_view_set_changed_callback(app.sidebar_tabs, on_sidebar_tab, NULL);
	Rtree_view_set_activated_callback(app.bookmark_tree, on_row_activated, NULL);
	Rtree_view_set_activated_callback(app.history_tree, on_row_activated, NULL);
	Rtree_view_set_context_callback(app.bookmark_tree, on_row_menu, NULL);
	Rtree_view_set_context_callback(app.history_tree, on_row_menu, NULL);
	Rtext_input_set_changed_callback(app.bookmark_search, on_bookmark_search, NULL);
	Rtext_input_set_changed_callback(app.history_search, on_history_search, NULL);
	app.bookmark_menu = make_row_menu("Delete Favorite");
	app.history_menu = make_row_menu("Delete from History");

	bookmarks_load();
	history_load();
	rebuild_favorites_bar();
	rebuild_bookmark_tree();
	rebuild_history_tree();
	show_favorites_bar(strcmp(Rstate_get_string("browser.favorites_bar", "1"), "1") == 0);
	show_sidebar(strcmp(Rstate_get_string("browser.sidebar", "0"), "1") == 0, -1);
	restore_session();
	Rwindow_show(app.window);

	/* (Rshutdown, at the end of the run, writes what changed since the last save) */
	example_run(app.window, NULL, NULL);
	return Rget_exit_code();
}
