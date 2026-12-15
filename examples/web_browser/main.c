/**
 * Raven example - web_browser
 * A small browser in the manner of Safari: tabs, an address field in the bar
 * of the window, back, forward, reload, and a start page of favorites.
 *
 *   CustomHeader + <HeaderBar ButtonSide="Left">   the bar of Safari, lights on the left
 *   <TabView Documents="true">                     one tab per page, closed by its button
 *   Rsystem_web_view_create                        a page, made when a tab is opened
 *
 * Every tab holds a SystemWebView (WKWebView on macOS, WebView2 on Windows).
 * Only the page of the active tab is painted, so only it is shown: the system
 * hides the others. Where the system has no web view Raven can embed, each tab
 * shows a message in place of its page (see examples/web_view).
 *
 * Keys: Ctrl+T new tab, Ctrl+W close it, Ctrl+L the address, Ctrl+R reload,
 * Alt+Left / Alt+Right back and forward.
 */

#include "../common/example.h"

#ifndef RAVEN_EXAMPLE_DIR
#define RAVEN_EXAMPLE_DIR "."
#endif

#define START_PAGE RAVEN_EXAMPLE_DIR "/pages/start.html"
/* what is typed that is not an address is searched for here */
#define SEARCH_URL "https://duckduckgo.com/?q="

static struct {
	Rid window, tabs, address, back, forward;
	/* the address the field was last given by the active page */
	char shown_url[2048];
} app;

static Rid active_page(void) {
	int index = Rtab_view_get_active(app.tabs);
	return index < 0 ? R_INVALID_ID : Rtab_view_get_tab(app.tabs, index);
}

/* The start page has no address worth showing: the field stays empty, as in Safari. */
static int is_start_page(const char* url) {
	size_t length = url ? strlen(url) : 0;
	return length >= 16 && strcmp(url + length - 16, "pages/start.html") == 0;
}

/* The text of a tab: the title of its page, else its address without the scheme. */
static void update_tab_title(Rid page) {
	const char* title = Rsystem_web_view_get_title(page);
	const char* url = Rsystem_web_view_get_url(page);
	const char* scheme;
	char text[64];
	if (title && title[0]) snprintf(text, sizeof(text), "%s", title);
	else if (!url || !url[0] || is_start_page(url)) snprintf(text, sizeof(text), "Start Page");
	else {
		scheme = strstr(url, "://");
		snprintf(text, sizeof(text), "%s", scheme ? scheme + 3 : url);
	}
	/* long titles end with an ellipsis */
	if (strlen(text) > 28) strcpy(text + 25, "...");
	Rtab_view_set_tab_title(app.tabs, page, text);
}

/* The bar follows the active page; force: even over what is being typed (another tab). */
static void refresh(int force) {
	Rid page = active_page();
	const char* url;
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
	Rwindow_set_title(app.window, Rsystem_web_view_get_title(page)[0] ? Rsystem_web_view_get_title(page) : "Raven - web browser");
}

static void on_web_event(Rid page, RSystemWebViewEvent event, void* user_data) {
	(void)event;
	(void)user_data;
	update_tab_title(page);
	if (page == active_page()) refresh(R_FALSE);
}

static void open_tab(const char* url) {
	Rid page = Rsystem_web_view_create();
	Rsystem_web_view_set_event_callback(page, on_web_event, NULL);
	Rtab_view_add_tab(app.tabs, "Start Page", page);
	if (url) Rsystem_web_view_load_url(page, url);
	else Rsystem_web_view_load_file(page, START_PAGE);
	Rtab_view_show_tab(app.tabs, page);
	refresh(R_TRUE);
	/* a new tab waits for an address */
	if (!url) {
		Rwidget_focus(app.address);
		Rtext_input_select_all(app.address);
	}
}

/* The last tab is not closed: it goes back to the start page. */
static int on_tab_close(Rid tabs, int index, Rid page, void* user_data) {
	(void)index;
	(void)user_data;
	if (Rtab_view_get_tab_count(tabs) > 1) return R_TRUE;
	Rsystem_web_view_load_file(page, START_PAGE);
	return R_FALSE;
}

static void on_tab_changed(Rid tabs, int index, void* user_data) {
	(void)tabs;
	(void)index;
	(void)user_data;
	refresh(R_TRUE);
}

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
	Rid page = active_page();
	(void)sender;
	(void)action;
	(void)user_data;
	while (text && *text == ' ') text++;
	if (!text || !text[0] || page == R_INVALID_ID) return;
	if (strstr(text, "://") || strncmp(text, "about:", 6) == 0) snprintf(url, sizeof(url), "%s", text);
	else if (!strchr(text, ' ') && (strchr(text, '.') || strncmp(text, "localhost", 9) == 0)) snprintf(url, sizeof(url), "https://%s", text);
	else {
		url_encode(text, query, sizeof(query));
		snprintf(url, sizeof(url), "%s%s", SEARCH_URL, query);
	}
	Rsystem_web_view_load_url(page, url);
	Rwidget_focus(page);
}

static void action_browser(Rid sender, const char* action, void* user_data) {
	Rid page = active_page();
	(void)sender;
	(void)user_data;
	if (strcmp(action, "browser.new_tab") == 0) open_tab(NULL);
	else if (strcmp(action, "browser.focus_address") == 0) {
		Rwidget_focus(app.address);
		Rtext_input_select_all(app.address);
	}
	if (page == R_INVALID_ID) return;
	if (strcmp(action, "browser.back") == 0) Rsystem_web_view_go_back(page);
	else if (strcmp(action, "browser.forward") == 0) Rsystem_web_view_go_forward(page);
	else if (strcmp(action, "browser.reload") == 0) Rsystem_web_view_reload(page);
	else if (strcmp(action, "browser.share") == 0) {
		const char* url = Rsystem_web_view_get_url(page);
		if (url && url[0] && !is_start_page(url)) Rclipboard_set_text(url);
	}
	else if (strcmp(action, "browser.close_tab") == 0) {
		if (on_tab_close(app.tabs, Rtab_view_get_active(app.tabs), page, NULL)) {
			Rwidget_destroy(page);
			refresh(R_TRUE);
		}
	}
}

int main(void) {
	static const char* actions[] = {
		"browser.new_tab", "browser.close_tab", "browser.focus_address", "browser.back",
		"browser.forward", "browser.reload", "browser.share"
	};
	size_t i;
	if (!example_init("Raven web browser")) return 1;
	/* the look of macOS, on every system */
	Rlook_set(R_LOOK_MACOS_LIGHT);
	if (!Rsystem_web_view_is_supported()) fprintf(stderr, "This system has no web view Raven can embed: each tab shows a message.\n");

	Raction_bind("browser.go", action_go, NULL);
	for (i = 0; i < sizeof(actions) / sizeof(actions[0]); i++) Raction_bind(actions[i], action_browser, NULL);

	app.window = Rwindow_create_from_xml_file(RAVEN_EXAMPLE_DIR "/web_browser.xml");
	if (app.window == R_INVALID_ID) {
		Rshutdown();
		return 1;
	}
	app.tabs = Rwidget_find(app.window, "tabs");
	app.address = Rwidget_find(app.window, "address");
	app.back = Rwidget_find(app.window, "back");
	app.forward = Rwidget_find(app.window, "forward");
	Rtab_view_set_close_callback(app.tabs, on_tab_close, NULL);
	Rtab_view_set_changed_callback(app.tabs, on_tab_changed, NULL);
	open_tab(NULL);
	Rwindow_show(app.window);

	example_run(app.window, NULL, NULL);
	return Rget_exit_code();
}
