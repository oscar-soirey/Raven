/**
 * Raven example - remember
 * A window that comes back as the user left it (remember.xml).
 *
 *   Remember="main"     on the <Window>: its size, place, monitor and
 *                       maximized state, and the named Splitter, DockArea,
 *                       TabView, Table and TreeView inside it, saved as they
 *                       change and put back at the next launch
 *   Rapp_set_id         the folder of the state file of the application
 *   Rstate_set_string   a value of the application in the same file: here
 *                       how many times it was started
 *   Rstate_clear        forgets everything: the next launch starts from the
 *                       defaults
 */

#include "../common/example.h"

#ifndef RAVEN_EXAMPLE_DIR
#define RAVEN_EXAMPLE_DIR "."
#endif

static Rid g_window;

static void on_forget(Rid sender, const char* action, void* user) {
	(void)sender; (void)action; (void)user;
	/* (not remembered any more: else it is saved again as it is when it closes) */
	Rwindow_set_remember(g_window, NULL);
	Rstate_clear();
	Rstate_save();
	Rlabel_set_text(Rwidget_find(g_window, "status"), "Forgotten: the next launch starts from the defaults.");
	Rlist_view_add_item(Rwidget_find(g_window, "log"), "Everything remembered was forgotten.");
}

int main(void) {
	char text[1200];
	int launches;
	/* before Rinit: the folder of the state file (org.raven.examples.remember/state.ini in the folder of the OS) */
	Rapp_set_id("org.raven.examples.remember");
	if (!example_init("remember")) return 1;
	Raction_bind("state.forget", on_forget, NULL);

	/* a value of the application, in the same file as the windows */
	launches = atoi(Rstate_get_string("launches", "0")) + 1;
	snprintf(text, sizeof(text), "%d", launches);
	Rstate_set_string("launches", text);

	g_window = Rwindow_create_from_xml_file(RAVEN_EXAMPLE_DIR "/remember.xml");
	if (g_window == R_INVALID_ID) {
		Rshutdown();
		return 1;
	}
	if (launches > 1) {
		snprintf(text, sizeof(text), "Launch %d: the window, the panels, the tab, the table and the tree are as you left them.", launches);
		Rlabel_set_text(Rwidget_find(g_window, "status"), text);
	}
	{
		/* the state file, with the home folder as ~ */
		const char* path = Rstate_get_path();
		const char* home = getenv("HOME");
		size_t length = home ? strlen(home) : 0;
		if (length > 1 && strncmp(path, home, length) == 0 && path[length] == '/') snprintf(text, sizeof(text), "State file: ~%s", path + length);
		else snprintf(text, sizeof(text), "State file: %s", path);
		Rlabel_set_text(Rwidget_find(g_window, "path"), text);
	}
	snprintf(text, sizeof(text), "Started (launch %d).", launches);
	Rlist_view_add_item(Rwidget_find(g_window, "log"), text);

	example_run(g_window, NULL, NULL);
	return 0;
}
