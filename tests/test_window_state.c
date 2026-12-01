/**
 * Raven tests - remembering windows between launches (widget/window_state.c):
 * each "launch" is an Rinit / Rshutdown of its own, the state file lives in
 * a folder of the build. The null platform plays the monitors
 * (RAVEN_NULL_MONITORS), a maximized window that fills its work area
 * (RAVEN_NULL_MAXIMIZE_FILLS) and a window system without positions
 * (RAVEN_NULL_NO_POSITIONS, as Wayland).
 */

#include "test.h"

#include <stdlib.h>
#if defined(_WIN32)
#include <windows.h>
#else
#include <unistd.h>
#endif

#if !defined(RAVEN_TEST_SHARED)
#include "../src/platform/platform.h"
#include "../src/widget/widget.h"
#endif

#ifndef RAVEN_TEST_OUTPUT
#define RAVEN_TEST_OUTPUT "."
#endif

static char g_path[1024];

static void set_env(const char* name, const char* value) {
#if defined(_WIN32)
	_putenv_s(name, value ? value : "");
#else
	if (value) setenv(name, value, 1);
	else unsetenv(name);
#endif
}

static void sleep_ms(int ms) {
#if defined(_WIN32)
	Sleep((DWORD)ms);
#else
	usleep((useconds_t)ms * 1000u);
#endif
}

/* A launch: the library started with the state file of the test. */
static int launch(void) {
	Rstate_set_path(g_path);
	return test_init(-1);
}

static char* read_text(const char* path) {
	FILE* file = fopen(path, "rb");
	char* data;
	long size;
	if (!file) return NULL;
	fseek(file, 0, SEEK_END);
	size = ftell(file);
	fseek(file, 0, SEEK_SET);
	data = (char*)malloc((size_t)size + 1);
	if (data && fread(data, 1, (size_t)size, file) != (size_t)size) size = 0;
	if (data) data[size] = 0;
	fclose(file);
	return data;
}

static void write_text(const char* path, const char* text) {
	FILE* file = fopen(path, "wb");
	if (!file) return;
	fwrite(text, 1, strlen(text), file);
	fclose(file);
}

static int file_exists(const char* path) {
	FILE* file = fopen(path, "rb");
	if (!file) return 0;
	fclose(file);
	return 1;
}

static void forget_file(void) {
	char other[1100];
	remove(g_path);
	snprintf(other, sizeof(other), "%s.damaged", g_path);
	remove(other);
	snprintf(other, sizeof(other), "%s.tmp", g_path);
	remove(other);
}

static void get_rect(Rid window, int* x, int* y, int* w, int* h) {
	Rwindow_get_position(window, x, y);
	Rwindow_get_size(window, w, h);
}

/* ---------------------------------------------------------------------------
 *  Values of the application, the file and its escapes
 * ------------------------------------------------------------------------- */

static void test_values(void) {
	char* text;
	forget_file();
	if (!launch()) return;
	CHECK_STR(Rstate_get_path(), g_path);
	CHECK_STR(Rstate_get_string("missing", "fallback"), "fallback");
	Rstate_set_string("last_file", "/home/me/notes.txt");
	Rstate_set_string("odd = name\n[x]", "  two\nlines \\ = ; # é  ");
	Rstate_set_string("gone", "soon");
	Rstate_set_string("gone", NULL);
	CHECK(Rstate_save());
	Rshutdown();

	text = read_text(g_path);
	CHECK(text != NULL);
	if (text) {
		CHECK(strstr(text, "version=1\n") != NULL);
		CHECK(strstr(text, "[app]\n") != NULL);
		CHECK(strstr(text, "last_file=/home/me/notes.txt\n") != NULL);
		CHECK(strstr(text, "gone") == NULL);
		/* (never left half written) */
		CHECK(!file_exists(RAVEN_TEST_OUTPUT "/state.ini.tmp"));
		free(text);
	}

	if (!launch()) return;
	CHECK_STR(Rstate_get_string("last_file", NULL), "/home/me/notes.txt");
	CHECK_STR(Rstate_get_string("odd = name\n[x]", NULL), "  two\nlines \\ = ; # é  ");
	CHECK(Rstate_get_string("gone", NULL) == NULL);
	Rstate_clear();
	CHECK(Rstate_get_string("last_file", NULL) == NULL);
	Rshutdown();

	if (!launch()) return;
	CHECK(Rstate_get_string("last_file", NULL) == NULL);
	Rshutdown();
}

/* The folder of the application, under RAVEN_STATE_DIR. */
static void test_location(void) {
	char expected[1200];
	set_env("RAVEN_STATE_DIR", RAVEN_TEST_OUTPUT);
	Rapp_set_id("com.example/../notes");
	CHECK_STR(Rapp_get_id(), "com.example_.._notes");
	Rapp_set_id("com.example.notes");
	Rstate_set_path(NULL);
	if (test_init(-1)) {
#if defined(_WIN32)
		snprintf(expected, sizeof(expected), "%s\\com.example.notes\\state.ini", RAVEN_TEST_OUTPUT);
#else
		snprintf(expected, sizeof(expected), "%s/com.example.notes/state.ini", RAVEN_TEST_OUTPUT);
#endif
		CHECK_STR(Rstate_get_path(), expected);
		Rstate_set_string("k", "v");
		CHECK(Rstate_save());
		CHECK(file_exists(expected));
		Rshutdown();
	}
	remove(expected);
	Rapp_set_id(NULL);
	set_env("RAVEN_STATE_DIR", NULL);
}

/* ---------------------------------------------------------------------------
 *  Size, place, maximized
 * ------------------------------------------------------------------------- */

static void test_geometry(void) {
	Rid window;
	int x, y, w, h;
	char* text;
	forget_file();
	if (!launch()) return;
	window = Rwindow_create("Main", 800, 600, 0);
	Rwindow_set_remember(window, "main");
	CHECK_STR(Rwindow_get_remember(window), "main");
	Rwindow_set_position(window, 100, 120);
	Rwindow_set_size(window, 900, 650);
	Rdraw_frame();
	CHECK(Rwindow_save_state(window));
	text = read_text(g_path);
	CHECK(text && strstr(text, "[window main]\n") && strstr(text, "x=100\n") && strstr(text, "y=120\n") &&
		strstr(text, "width=900\n") && strstr(text, "height=650\n") && strstr(text, "maximized=0\n"));
	free(text);
	Rwindow_set_position(window, 140, 160);
	Rshutdown();

	/* created hidden, as XML does: put back before it is shown */
	if (!launch()) return;
	window = Rwindow_create("Main", 800, 600, R_WINDOW_HIDDEN);
	Rwindow_set_remember(window, "main");
	get_rect(window, &x, &y, &w, &h);
	CHECK(x == 140 && y == 160 && w == 900 && h == 650);
	Rwindow_show(window);
	Rdraw_frame();
	Rshutdown();

	/* a key never saved leaves the window alone */
	if (!launch()) return;
	window = Rwindow_create("Other", 640, 480, 0);
	Rwindow_set_position(window, 7, 8);
	Rwindow_set_remember(window, "other");
	get_rect(window, &x, &y, &w, &h);
	CHECK(x == 7 && y == 8 && w == 640 && h == 480);
	CHECK(!Rwindow_restore_state(window));
	Rwindow_set_remember(window, NULL);
	CHECK(Rwindow_get_remember(window) == NULL);
	CHECK(!Rwindow_save_state(window));
	Rshutdown();
}

static void test_maximized(void) {
	Rid window;
	int x, y, w, h;
	forget_file();
	set_env("RAVEN_NULL_MAXIMIZE_FILLS", "1");
	if (!launch()) return;
	window = Rwindow_create("Main", 700, 500, 0);
	Rwindow_set_remember(window, "main");
	Rwindow_set_position(window, 50, 60);
	Rwindow_maximize(window);
	Rdraw_frame();
	get_rect(window, &x, &y, &w, &h);
	CHECK(Rwindow_is_maximized(window) && w == 1920 && h == 1080);
	Rshutdown();

	/* maximized again, and its normal size kept for when it is restored */
	if (!launch()) return;
	window = Rwindow_create("Main", 640, 480, R_WINDOW_HIDDEN);
	Rwindow_set_remember(window, "main");
	Rwindow_show(window);
	Rdraw_frame();
	CHECK(Rwindow_is_maximized(window));
	Rwindow_restore(window);
	Rdraw_frame();
	get_rect(window, &x, &y, &w, &h);
	CHECK(!Rwindow_is_maximized(window) && x == 50 && y == 60 && w == 700 && h == 500);
	/* minimized: never comes back minimized */
	Rwindow_minimize(window);
	Rdraw_frame();
	Rshutdown();

	if (!launch()) return;
	window = Rwindow_create("Main", 640, 480, 0);
	Rwindow_set_remember(window, "main");
	Rdraw_frame();
	get_rect(window, &x, &y, &w, &h);
	CHECK(!Rwindow_is_minimized(window) && !Rwindow_is_maximized(window) && x == 50 && y == 60 && w == 700 && h == 500);
	/* maximized, then minimized: it comes back maximized */
	Rwindow_maximize(window);
	Rwindow_minimize(window);
	Rdraw_frame();
	Rshutdown();

	if (!launch()) return;
	window = Rwindow_create("Main", 640, 480, 0);
	Rwindow_set_remember(window, "main");
	Rdraw_frame();
	CHECK(Rwindow_is_maximized(window) && !Rwindow_is_minimized(window));
	Rwindow_restore(window);
	get_rect(window, &x, &y, &w, &h);
	CHECK(x == 50 && y == 60 && w == 700 && h == 500);
	Rshutdown();
	set_env("RAVEN_NULL_MAXIMIZE_FILLS", NULL);
}

/* A monitor that is gone, a resolution that changed: back on a work area. */
static void test_off_screen(void) {
	Rid window;
	int x, y, w, h;
	forget_file();
	set_env("RAVEN_NULL_MONITORS", "0,0,1920,1080;1920,0,1280,1024");
	if (!launch()) return;
	window = Rwindow_create("Main", 1000, 700, 0);
	Rwindow_set_remember(window, "main");
	Rwindow_set_position(window, 2100, 100);
	Rdraw_frame();
	Rshutdown();

	/* the same monitors: where it was */
	if (!launch()) return;
	window = Rwindow_create("Main", 640, 480, R_WINDOW_HIDDEN);
	Rwindow_set_remember(window, "main");
	get_rect(window, &x, &y, &w, &h);
	CHECK(x == 2100 && y == 100 && w == 1000 && h == 700);
	Rshutdown();

	/* the second monitor is gone: on the first, whole, at the same size */
	set_env("RAVEN_NULL_MONITORS", "0,0,1920,1080");
	if (!launch()) return;
	window = Rwindow_create("Main", 640, 480, R_WINDOW_HIDDEN);
	Rwindow_set_remember(window, "main");
	get_rect(window, &x, &y, &w, &h);
	CHECK(x == 920 && y == 100 && w == 1000 && h == 700);
	/* (a window never shown is not saved) */
	Rwindow_show(window);
	Rwindow_set_size(window, 3000, 2000);
	Rwindow_set_position(window, -500, -400);
	Rshutdown();

	/* too large for the work area (a taskbar of 40 at the bottom): made smaller, in its corner */
	set_env("RAVEN_NULL_MONITORS", "0,0,1920,1080,1,0,0,1920,1040");
	if (!launch()) return;
	window = Rwindow_create("Main", 640, 480, R_WINDOW_HIDDEN);
	Rwindow_set_remember(window, "main");
	get_rect(window, &x, &y, &w, &h);
	CHECK(x == 0 && y == 0 && w == 1920 && h == 1040);
	Rshutdown();
	set_env("RAVEN_NULL_MONITORS", NULL);
}

/* Wayland: no positions, the size and the maximized state still. */
static void test_no_positions(void) {
	Rid window;
	int x, y, w, h;
	char* text;
	forget_file();
	set_env("RAVEN_NULL_NO_POSITIONS", "1");
	if (!launch()) return;
	window = Rwindow_create("Main", 800, 600, 0);
	Rwindow_set_remember(window, "main");
	Rwindow_set_position(window, 300, 200);
	Rwindow_set_size(window, 1024, 700);
	Rshutdown();
	text = read_text(g_path);
	CHECK(text && strstr(text, "width=1024\n") && !strstr(text, "x=") && !strstr(text, "y="));
	free(text);

	if (!launch()) return;
	window = Rwindow_create("Main", 800, 600, R_WINDOW_HIDDEN);
	Rwindow_set_position(window, 11, 12);
	Rwindow_set_remember(window, "main");
	get_rect(window, &x, &y, &w, &h);
	CHECK(x == 11 && y == 12 && w == 1024 && h == 700);
	Rshutdown();
	set_env("RAVEN_NULL_NO_POSITIONS", NULL);
}

#if !defined(RAVEN_TEST_SHARED)
/* The rules of rvn_window_state_fit, with monitors of different scales. */
static void test_fit(void) {
	rvn_pmonitor_t monitors[2];
	int frame[4] = { 30, 0, 0, 0 };
	int x, y;
	float w, h;
	memset(monitors, 0, sizeof(monitors));
	/* a laptop at 200 % (positions in pixels) and a screen at 100 % on its right */
	monitors[0].width = monitors[0].work_width = 2880;
	monitors[0].height = 1800;
	monitors[0].work_height = 1740;
	monitors[0].scale = monitors[0].unit = 2.0f;
	monitors[1].x = monitors[1].work_x = 2880;
	monitors[1].width = monitors[1].work_width = 1920;
	monitors[1].height = monitors[1].work_height = 1080;
	monitors[1].scale = monitors[1].unit = 1.0f;

	/* whole on the second one (1000 x 700 logical = 1000 x 700 pixels there): kept */
	x = 3000; y = 100; w = 1000; h = 700;
	CHECK(rvn_window_state_fit(monitors, 2, frame, 1.0f, &x, &y, &w, &h) == 1);
	CHECK(x == 3000 && y == 100 && w == 1000.0f && h == 700.0f);
	/* the title bar above the work area: brought down below its top */
	x = 3000; y = 10; w = 1000; h = 700;
	CHECK(rvn_window_state_fit(monitors, 2, frame, 1.0f, &x, &y, &w, &h) == 1);
	CHECK(x == 3000 && y == 30);
	/* on the laptop, 1000 x 700 logical are 2000 x 1400 pixels: whole there too */
	x = 100; y = 100; w = 1000; h = 700;
	CHECK(rvn_window_state_fit(monitors, 2, frame, 1.0f, &x, &y, &w, &h) == 0);
	CHECK(x == 100 && y == 100 && w == 1000.0f && h == 700.0f);
	/* across both, mostly on the laptop: pulled onto it whole */
	x = 1500; y = 100; w = 1000; h = 700;
	CHECK(rvn_window_state_fit(monitors, 2, frame, 1.0f, &x, &y, &w, &h) == 0);
	CHECK(x == 880 && y == 100);
	/* too tall for the laptop: its height in logical units shrinks to the work area */
	x = 0; y = 0; w = 1000; h = 1000;
	CHECK(rvn_window_state_fit(monitors, 2, frame, 1.0f, &x, &y, &w, &h) == 0);
	CHECK(y == 30 && h == 855.0f);
	/* nowhere near any monitor: on the nearest one */
	x = 9000; y = 5000; w = 400; h = 300;
	CHECK(rvn_window_state_fit(monitors, 2, frame, 1.0f, &x, &y, &w, &h) == 1);
	CHECK(x == 2880 + 1920 - 400 && y == 1080 - 300);
	/* no monitor: nothing to do */
	CHECK(rvn_window_state_fit(monitors, 0, NULL, 1.0f, &x, &y, &w, &h) == -1);
}
#endif

/* ---------------------------------------------------------------------------
 *  The widgets inside
 * ------------------------------------------------------------------------- */

static const char g_xml[] =
	"<Window Title=\"Layout\" Width=\"900\" Height=\"600\" Remember=\"main\">"
	"  <Splitter Name=\"split\">"
	"    <TreeView Name=\"tree\" Slot.Fill=\"1\">"
	"      <Item Text=\"Root\" Expanded=\"true\">"
	"        <Item Text=\"a/b\"><Item Text=\"leaf\"/></Item>"
	"        <Item Text=\"c\"><Item Text=\"x\"/></Item>"
	"      </Item>"
	"    </TreeView>"
	"    <VBox Name=\"right\" Slot.Fill=\"2\">"
	"      <TabView Name=\"tabs\" Slot.Fill=\"1\">"
	"        <Table Name=\"table\" Slot.Title=\"Data\">"
	"          <Column Header=\"Name\" Width=\"100\" Sortable=\"true\"/><Column Header=\"Size\" Width=\"60\"/><Column Header=\"Kind\" Width=\"60\"/>"
	"          <Row>a|1|y</Row><Row>b|2|x</Row>"
	"        </Table>"
	"        <Label Slot.Title=\"Notes\" Text=\"notes\"/>"
	"        <Label Slot.Title=\"Log\" Text=\"log\"/>"
	"      </TabView>"
	"      <DockArea Name=\"dock\" Slot.Fill=\"1\">"
	"        <Label Name=\"one\" Slot.Title=\"One\" Text=\"1\"/>"
	"        <Label Name=\"two\" Slot.Title=\"Two\" Text=\"2\" Slot.Dock=\"Right\"/>"
	"      </DockArea>"
	"      <Switcher Name=\"switcher\"><Label Text=\"a\"/><Label Text=\"b\"/></Switcher>"
	"      <Expander Name=\"more\" Title=\"More\"><Label Text=\"inside\"/></Expander>"
	"      <ScrollBox Name=\"scroll\" Remember=\"Always\" Height=\"40\">"
	"        <Label Text=\"1\"/><Label Text=\"2\"/><Label Text=\"3\"/><Label Text=\"4\"/><Label Text=\"5\"/><Label Text=\"6\"/>"
	"      </ScrollBox>"
	"      <ScrollBox Name=\"plain\" Height=\"40\">"
	"        <Label Text=\"1\"/><Label Text=\"2\"/><Label Text=\"3\"/><Label Text=\"4\"/><Label Text=\"5\"/><Label Text=\"6\"/>"
	"      </ScrollBox>"
	"      <Splitter Name=\"skip\" Remember=\"false\" Height=\"40\"><Label Slot.Fill=\"1\"/><Label Slot.Fill=\"1\"/></Splitter>"
	"      <VBox Name=\"never\" Remember=\"Never\"><Expander Name=\"inner\" Title=\"Inner\"><Label Text=\"i\"/></Expander></VBox>"
	"    </VBox>"
	"  </Splitter>"
	"</Window>";

static Rid open_layout(void) {
	Rid window = Rwindow_create_from_xml(g_xml, sizeof(g_xml) - 1);
	CHECK(window != R_INVALID_ID);
	Rdraw_frame();
	Rdraw_frame();
	return window;
}

static Rid find(Rid window, const char* name) {
	return Rwidget_find(Rwindow_get_content(window), name);
}

static float width_of(Rid widget) {
	float x, y, w, h;
	Rwidget_get_rect(widget, &x, &y, &w, &h);
	return w;
}

static Rid tree_item(Rid tree, const char* first, const char* second) {
	Rid root = Rtree_view_get_item(tree, 0);
	int i;
	if (!second) return root;
	for (i = 0; i < Rtree_item_get_child_count(root); i++) {
		Rid item = Rtree_item_get_child(root, i);
		if (strcmp(Rtree_item_get_text(item), second) == 0) return item;
	}
	(void)first;
	return R_INVALID_ID;
}

static void test_widgets(void) {
	Rid window, split, tree, tabs, table, dock;
	char layout[512];
	float x, y, before_left, skip_left;
	char* text;
	forget_file();
	if (!launch()) return;
	window = open_layout();
	CHECK(Rwindow_is_valid(window));
	CHECK_STR(Rwindow_get_remember(window), "main");
	split = find(window, "split");
	tree = find(window, "tree");
	tabs = find(window, "tabs");
	table = find(window, "table");
	dock = find(window, "dock");
	before_left = width_of(tree);
	CHECK(Rwidget_get_remember(find(window, "scroll")) == R_REMEMBER_ALWAYS);
	CHECK(Rwidget_get_remember(find(window, "skip")) == R_REMEMBER_NEVER);
	CHECK(Rwidget_get_remember(tree) == R_REMEMBER_DEFAULT);
	/* the user changes everything */
	Rslot_set_fill(tree, 3.0f);
	Rslot_set_fill(find(window, "right"), 1.0f);
	Rslot_set_fill(Rwidget_get_child(find(window, "skip"), 0), 3.0f);
	Rtree_item_set_expanded(tree_item(tree, "Root", "a/b"), R_TRUE);
	Rtree_item_set_expanded(tree_item(tree, "Root", "c"), R_FALSE);
	Rtree_view_set_selected_item(tree, Rtree_item_get_child(tree_item(tree, "Root", "a/b"), 0));
	Rtab_view_set_active(tabs, 2);
	Rtable_set_column_width(table, 1, 77.0f);
	Rtable_sort(table, 0, R_TRUE);
	Rdock_area_move_panel(dock, find(window, "two"), R_DOCK_BOTTOM, R_INVALID_ID, 0.3f);
	Rswitcher_set_index(find(window, "switcher"), 1);
	/* (both open by default) */
	CHECK(Rexpander_is_expanded(find(window, "more")) && Rexpander_is_expanded(find(window, "inner")));
	Rexpander_set_expanded(find(window, "more"), R_FALSE);
	Rexpander_set_expanded(find(window, "inner"), R_FALSE);
	Rscroll_box_set_offset(find(window, "scroll"), 0.0f, 25.0f);
	Rscroll_box_set_offset(find(window, "plain"), 0.0f, 25.0f);
	Rdraw_frame();
	snprintf(layout, sizeof(layout), "%s", Rdock_area_save_layout(dock));
	before_left = width_of(tree);
	skip_left = width_of(Rwidget_get_child(find(window, "skip"), 0));
	CHECK(before_left > 600.0f);
	Rwindow_close(window);
	Rdraw_frame();
	text = read_text(g_path);
	CHECK(text && strstr(text, "[widgets main]\n") && strstr(text, "split=splitter 750000 250000\n") &&
		strstr(text, "split/right/tabs=tab 2 Log\n") && strstr(text, "split/right/switcher=switcher 1\n") &&
		strstr(text, "split/right/scroll=scroll 0 25\n") && !strstr(text, "plain") && !strstr(text, "skip") && !strstr(text, "inner"));
	free(text);
	Rshutdown();

	if (!launch()) return;
	window = open_layout();
	split = find(window, "split");
	tree = find(window, "tree");
	tabs = find(window, "tabs");
	table = find(window, "table");
	dock = find(window, "dock");
	(void)split;
	CHECK_NEAR(width_of(tree), before_left);
	CHECK(width_of(Rwidget_get_child(find(window, "skip"), 0)) < skip_left - 1.0f);
	CHECK(Rtree_item_is_expanded(tree_item(tree, "Root", NULL)));
	CHECK(Rtree_item_is_expanded(tree_item(tree, "Root", "a/b")));
	CHECK(!Rtree_item_is_expanded(tree_item(tree, "Root", "c")));
	CHECK(Rtree_view_get_selected_item(tree) == Rtree_item_get_child(tree_item(tree, "Root", "a/b"), 0));
	CHECK(Rtab_view_get_active(tabs) == 2);
	/* (the width laid out: the table shown) */
	Rtab_view_set_active(tabs, 0);
	Rdraw_frame();
	CHECK_NEAR(Rtable_get_column_width(table, 1), 77.0f);
	Rtab_view_set_active(tabs, 2);
	CHECK(Rtable_get_sort_column(table) == 0 && Rtable_is_sort_descending(table));
	CHECK_STR(Rtable_get_cell(table, 0, 0), "b");
	CHECK_STR(Rdock_area_save_layout(dock), layout);
	CHECK(Rswitcher_get_index(find(window, "switcher")) == 1);
	CHECK(!Rexpander_is_expanded(find(window, "more")));
	CHECK(Rexpander_is_expanded(find(window, "inner")));
	Rscroll_box_get_offset(find(window, "scroll"), &x, &y);
	CHECK_NEAR(y, 25.0f);
	Rscroll_box_get_offset(find(window, "plain"), &x, &y);
	CHECK_NEAR(y, 0.0f);
	/* the tab is found by its title when the tabs moved */
	Rshutdown();

	if (!launch()) return;
	{
		/* a tab inserted before "Log" by a later version of the application */
		Rid w2 = Rwindow_create("Tabs", 400, 300, R_WINDOW_HIDDEN);
		Rid tv = Rwidget_create(R_WIDGET_TAB_VIEW);
		Rid log;
		Rtab_view_add_tab(tv, "Data", Rwidget_create(R_WIDGET_LABEL));
		Rtab_view_add_tab(tv, "Notes", Rwidget_create(R_WIDGET_LABEL));
		Rtab_view_add_tab(tv, "New", Rwidget_create(R_WIDGET_LABEL));
		log = Rwidget_create(R_WIDGET_LABEL);
		Rtab_view_add_tab(tv, "Log", log);
		Rwidget_set_name(tv, "tabs");
		{
			Rid box = Rwidget_create(R_WIDGET_VBOX);
			Rid right = Rwidget_create(R_WIDGET_VBOX);
			Rid splitter = Rwidget_create(R_WIDGET_SPLITTER);
			Rwidget_set_name(splitter, "split");
			Rwidget_set_name(right, "right");
			Rwidget_add_child(right, tv);
			Rwidget_add_child(splitter, right);
			Rwidget_add_child(box, splitter);
			Rwindow_set_content(w2, box);
		}
		Rwindow_set_remember(w2, "main");
		Rwindow_show(w2);
		Rdraw_frame();
		CHECK(Rtab_view_get_active(tv) == 3);
		/* its own state not saved over the others: a widget gone stays in the file */
		Rwindow_close(w2);
		Rdraw_frame();
	}
	Rshutdown();
	text = read_text(g_path);
	CHECK(text && strstr(text, "split/right/switcher=switcher 1\n"));
	free(text);
}

/* Two windows, two keys; a window built after Rwindow_set_remember; Rwindow_restore_state. */
static void test_two_windows(void) {
	Rid a, b, sa, sb, la, lb;
	forget_file();
	if (!launch()) return;
	a = Rwindow_create("A", 500, 400, 0);
	b = Rwindow_create("B", 500, 400, 0);
	Rwindow_set_remember(a, "editor");
	Rwindow_set_remember(b, "viewer");
	Rwindow_set_position(a, 10, 20);
	Rwindow_set_position(b, 600, 20);
	sa = Rwidget_create(R_WIDGET_SPLITTER);
	sb = Rwidget_create(R_WIDGET_SPLITTER);
	Rwidget_set_name(sa, "split");
	Rwidget_set_name(sb, "split");
	la = Rwidget_add_child(sa, Rwidget_create(R_WIDGET_LABEL));
	Rwidget_add_child(sa, Rwidget_create(R_WIDGET_LABEL));
	lb = Rwidget_add_child(sb, Rwidget_create(R_WIDGET_LABEL));
	Rwidget_add_child(sb, Rwidget_create(R_WIDGET_LABEL));
	Rwindow_set_content(a, sa);
	Rwindow_set_content(b, sb);
	Rslot_set_fill(la, 1.0f);
	Rslot_set_fill(Rwidget_get_child(sa, 1), 4.0f);
	Rslot_set_fill(lb, 4.0f);
	Rslot_set_fill(Rwidget_get_child(sb, 1), 1.0f);
	Rdraw_frame();
	Rshutdown();

	if (!launch()) return;
	a = Rwindow_create("A", 500, 400, R_WINDOW_HIDDEN);
	b = Rwindow_create("B", 500, 400, R_WINDOW_HIDDEN);
	Rwindow_set_remember(b, "viewer");
	Rwindow_set_remember(a, "editor");
	{
		int x, y;
		Rwindow_get_position(a, &x, &y);
		CHECK(x == 10 && y == 20);
		Rwindow_get_position(b, &x, &y);
		CHECK(x == 600 && y == 20);
	}
	/* content given after Rwindow_set_remember: put back at its first layout */
	sa = Rwidget_create(R_WIDGET_SPLITTER);
	Rwidget_set_name(sa, "split");
	la = Rwidget_add_child(sa, Rwidget_create(R_WIDGET_LABEL));
	Rwidget_add_child(sa, Rwidget_create(R_WIDGET_LABEL));
	Rwindow_set_content(a, sa);
	Rwindow_show(a);
	Rwindow_show(b);
	Rdraw_frame();
	CHECK(fabs(width_of(la) / (width_of(la) + width_of(Rwidget_get_child(sa, 1))) - 0.2) < 0.01);
	/* (b had no content at its first frame: it waits for it) */
	sb = Rwidget_create(R_WIDGET_SPLITTER);
	Rwidget_set_name(sb, "split");
	lb = Rwidget_add_child(sb, Rwidget_create(R_WIDGET_LABEL));
	Rwidget_add_child(sb, Rwidget_create(R_WIDGET_LABEL));
	Rwindow_set_content(b, sb);
	Rdraw_frame();
	CHECK(fabs(width_of(lb) / (width_of(lb) + width_of(Rwidget_get_child(sb, 1))) - 0.8) < 0.01);
	/* changed by the application, then put back on demand */
	Rslot_set_fill(lb, 1.0f);
	Rslot_set_fill(Rwidget_get_child(sb, 1), 1.0f);
	Rdraw_frame();
	CHECK(fabs(width_of(lb) / (width_of(lb) + width_of(Rwidget_get_child(sb, 1))) - 0.5) < 0.01);
	CHECK(Rwindow_restore_state(b));
	Rdraw_frame();
	CHECK(fabs(width_of(lb) / (width_of(lb) + width_of(Rwidget_get_child(sb, 1))) - 0.8) < 0.01);
	Rshutdown();
}

/* ---------------------------------------------------------------------------
 *  Files that cannot be used, saving as things change
 * ------------------------------------------------------------------------- */

static void test_bad_files(void) {
	Rid window;
	int x, y, w, h;
	char damaged[1100];
	char* text;
	snprintf(damaged, sizeof(damaged), "%s.damaged", g_path);

	/* damaged: reported, moved aside, the window starts from its defaults */
	forget_file();
	write_text(g_path, "version=1\n[window main]\nx=10\nthis line is not an entry\n");
	if (!launch()) return;
	EXPECT_ERRORS_BEGIN();
	window = Rwindow_create("Main", 640, 480, 0);
	Rwindow_set_position(window, 5, 6);
	Rwindow_set_remember(window, "main");
	EXPECT_ERRORS_END(1);
	get_rect(window, &x, &y, &w, &h);
	CHECK(x == 5 && y == 6 && w == 640 && h == 480);
	Rshutdown();
	CHECK(file_exists(damaged));
	text = read_text(g_path);
	CHECK(text && strstr(text, "version=1\n") && strstr(text, "width=640\n"));
	free(text);

	/* random bytes, a missing version, a bad escape, a NUL: never fatal */
	{
		static const char* const bad[] = {
			"\x01\x02\xff\xfe garbage \x80",
			"[window main]\nx=1\n",
			"version=1\n[window main]\nx=\\q\n",
			"version=one\n",
			"version=1\n[unclosed\n",
		};
		size_t i;
		for (i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
			forget_file();
			write_text(g_path, bad[i]);
			if (!launch()) return;
			EXPECT_ERRORS_BEGIN();
			CHECK(Rstate_get_string("x", NULL) == NULL);
			EXPECT_ERRORS_END(1);
			Rshutdown();
		}
		forget_file();
		{
			FILE* file = fopen(g_path, "wb");
			if (file) {
				fwrite("version=1\n[app]\nx=a\0b\n", 1, 23, file);
				fclose(file);
			}
		}
		if (!launch()) return;
		EXPECT_ERRORS_BEGIN();
		CHECK(Rstate_get_string("x", NULL) == NULL);
		EXPECT_ERRORS_END(1);
		Rshutdown();
	}

	/* empty: nothing remembered, nothing said */
	forget_file();
	write_text(g_path, "");
	if (!launch()) return;
	CHECK(Rstate_get_string("x", "none") != NULL);
	window = Rwindow_create("Main", 640, 480, 0);
	Rwindow_set_remember(window, "main");
	Rshutdown();
	CHECK(!file_exists(damaged));

	/* a later version: reported, ignored, and not written over */
	forget_file();
	write_text(g_path, "version=99\n[window main]\nwidth=1234\nnew_thing=?\n");
	if (!launch()) return;
	EXPECT_ERRORS_BEGIN();
	window = Rwindow_create("Main", 640, 480, 0);
	Rwindow_set_remember(window, "main");
	EXPECT_ERRORS_END(1);
	get_rect(window, &x, &y, &w, &h);
	CHECK(w == 640 && h == 480);
	Rwindow_set_size(window, 700, 500);
	CHECK(!Rwindow_save_state(window));
	Rstate_set_string("k", "v");
	CHECK(!Rstate_save());
	Rshutdown();
	text = read_text(g_path);
	CHECK(text && strcmp(text, "version=99\n[window main]\nwidth=1234\nnew_thing=?\n") == 0);
	free(text);
	CHECK(!file_exists(damaged));
	forget_file();
}

/* A change is written once it has settled, without a close or Rshutdown (a crash keeps it). */
static void test_debounce(void) {
	Rid window, tabs;
	int i, written = 0;
	char* text;
	forget_file();
	if (!launch()) return;
	Rstate_set_save_delay(0.2);
	window = open_layout();
	tabs = find(window, "tabs");
	CHECK(!file_exists(g_path));
	/* chosen by the user (a click on the tab of "Notes") */
	{
		float x, y, w, h;
		Rwidget_get_rect(tabs, &x, &y, &w, &h);
		for (i = 0; i < 40 && Rtab_view_get_active(tabs) != 1; i++) {
			test_click_at(window, x + 8.0f + (float)i * 6.0f, y + 12.0f);
			Rdraw_frame();
		}
	}
	CHECK(Rtab_view_get_active(tabs) == 1);
	/* not at once */
	Rdraw_frame();
	text = read_text(g_path);
	CHECK(!text || !strstr(text, "tab 1"));
	free(text);
	for (i = 0; i < 200 && !written; i++) {
		sleep_ms(10);
		Rdraw_frame();
		text = read_text(g_path);
		written = text && strstr(text, "split/right/tabs=tab 1 Notes\n") != NULL;
		free(text);
	}
	CHECK(written);
	{
		char temporary[1100];
		snprintf(temporary, sizeof(temporary), "%s.tmp", g_path);
		CHECK(!file_exists(temporary));
	}
	Rstate_set_save_delay(1.0);
	Rshutdown();
}

int main(void) {
	snprintf(g_path, sizeof(g_path), "%s/state.ini", RAVEN_TEST_OUTPUT);
	RUN(test_values);
	RUN(test_location);
	RUN(test_geometry);
	RUN(test_maximized);
	RUN(test_off_screen);
	RUN(test_no_positions);
#if !defined(RAVEN_TEST_SHARED)
	RUN(test_fit);
#endif
	RUN(test_widgets);
	RUN(test_two_windows);
	RUN(test_bad_files);
	RUN(test_debounce);
	forget_file();
	return test_report("test_window_state");
}
