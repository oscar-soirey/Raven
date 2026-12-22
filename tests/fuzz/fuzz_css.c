/**
 * Raven fuzzers - style sheets (widget/css.c): a theme written with the
 * syntax of CSS is read, used by a small interface (headless, null backend)
 * whose classes, names and parents then change, laid out and painted.
 *
 * Invariant: the theme a sheet gives is written as an XML theme that reads
 * back as the same theme (its selectors go along).
 */

#include "fuzz.h"
#include "../../src/widget/widget.h"

/* The themes a sheet names stay until the end: Raven starts again after this many of them. */
#define FUZZ_RESTART 256

static const char g_interface[] =
	"<VBox Name=\"root\">"
	"<Border Name=\"a\" Class=\"a card\"><HBox Name=\"row\"><Button Name=\"b\" Class=\"b\" Text=\"B\"/><Label Class=\"title\" Text=\"L\"/></HBox></Border>"
	"<Border Name=\"c\" Class=\"sidebar\"><VBox Name=\"column\"><ListView Items=\"1|2\" Selected=\"0\" Height=\"40\"/><Slider Value=\"0.5\"/>"
	"<Checkbox Text=\"C\" Checked=\"true\"/><TextInput/></VBox></Border>"
	"</VBox>";

static Rid g_window = R_INVALID_ID;
static int g_inputs = 0;

static void fuzz_begin(void) {
	RInitDesc desc;
	Rid content;
	memset(&desc, 0, sizeof(desc));
	desc.backend = R_BACKEND_NULL;
	desc.headless = R_TRUE;
	Rerror_set_callback(fuzz_quiet_errors);
	FUZZ_CHECK(Rinit_ex(&desc));
	Rset_animations_enabled(R_FALSE);
	/* nothing but the sheet: no file of the current folder is loaded for it, no watcher */
	Rxml_set_auto_load(R_FALSE);
	Rxml_set_live_reload(R_FALSE);
	g_window = Rwindow_create("fuzz", 300, 200, 0);
	content = Rwidget_create_from_xml(g_interface, sizeof(g_interface) - 1);
	FUZZ_CHECK(content != R_INVALID_ID);
	Rwindow_set_content(g_window, content);
}

int LLVMFuzzerInitialize(int* argc, char*** argv) {
	(void)argc;
	(void)argv;
	fuzz_begin();
	return 0;
}

int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
	const char* name;
	rvn_text_t first, second;
	Rid button, row, column;
	/* (a size of 0 stands for a text that ends with a 0) */
	if (size == 0) return 0;
	if (g_window == R_INVALID_ID) fuzz_begin();
	if (++g_inputs % FUZZ_RESTART == 0) {
		Rshutdown();
		fuzz_begin();
	}

	name = Rtheme_load_from_memory((const char*)data, size);
	if (!name || !Rtheme_use(name)) return 0;
	Rdraw_frame();
	button = Rwidget_find(g_window, "b");
	row = Rwidget_find(g_window, "row");
	column = Rwidget_find(g_window, "column");
	Rwidget_set_class(row, "toolbar");
	Rwidget_set_name(row, "bar");
	Rwidget_add_child(column, button);
	Rwindow_inject_mouse_move(g_window, 20.0f, 60.0f);
	Rdraw_frame();
	Rwidget_set_class(row, NULL);
	Rwidget_set_name(row, "row");
	Rwidget_insert_child(row, button, 0);

	memset(&first, 0, sizeof(first));
	memset(&second, 0, sizeof(second));
	rvn_theme_write(&g_rvn.theme, "Again", &first);
	FUZZ_CHECK(Rtheme_load_from_memory(first.data, first.length) != NULL);
	FUZZ_CHECK(Rtheme_use("Again"));
	rvn_theme_write(&g_rvn.theme, "Again", &second);
	if (strcmp(first.data, second.data) != 0) fprintf(stderr, "--- written\n%s\n--- read back\n%s\n", first.data, second.data);
	FUZZ_CHECK(strcmp(first.data, second.data) == 0);
	Rmemory_free(first.data);
	Rmemory_free(second.data);
	Rtheme_use("Dark");
	return 0;
}
