/**
 * Raven example - style sheets
 * Themes written with the syntax of CSS, and the ready-made ones of the library.
 *
 *   Theme="Graphite"                   a ready-made style sheet, for a part of a window
 *   Theme="harbor.css"                 a file, loaded again when it is saved
 *   Rtheme_use("Vellum")               the same, for the whole application
 *   Rtheme_load("harbor.css")          reads a sheet and keeps it under its name
 *   Rtheme_get_style_sheet_name(i)     the ready-made ones
 *
 * style_sheets.xml shows one interface in six themes; harbor.css has a rule
 * of each kind: variables, classes, states, parts, names, what a widget is in.
 */

#include "../common/example.h"

#ifndef RAVEN_EXAMPLE_DIR
#define RAVEN_EXAMPLE_DIR "."
#endif

int main(void) {
	Rid window;
	int i;
	if (!example_init("Raven style sheets")) return 1;

	printf("Ready-made style sheets:");
	for (i = 0; i < Rtheme_get_style_sheet_count(); i++) printf(" %s", Rtheme_get_style_sheet_name(i));
	printf("\n");

	window = Rwindow_create_from_xml_file(RAVEN_EXAMPLE_DIR "/style_sheets.xml");
	if (window == R_INVALID_ID) {
		Rshutdown();
		return 1;
	}
	Rwindow_show(window);
	example_run(window, NULL, NULL);
	return Rget_exit_code();
}
