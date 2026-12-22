/**
 * Raven example - search
 * The search every list and every box of widgets has (search.xml): a table
 * filtered by a SearchBar of the toolbar, a tree, tiles, a million rows
 * given by a callback and a page of settings, each with its own field
 * (Searchable="true"). The code below only fills them; the one thing it
 * asks of the searches is their count, for the status line.
 */

#include "../common/example.h"

#ifndef RAVEN_EXAMPLE_DIR
#define RAVEN_EXAMPLE_DIR "."
#endif

#define LOG_LINES 1000000

static Rid g_status;

static void on_search(Rid table, const char* text, int count, void* user_data) {
	char line[160];
	(void)user_data;
	if (count < 0) snprintf(line, sizeof(line), "%d books", Rtable_get_row_count(table));
	else snprintf(line, sizeof(line), "%d of %d books for \"%s\"", count, Rtable_get_row_count(table), text);
	Rlabel_set_text(g_status, line);
}

static void icon_tile(Rid tiles, int index, RTileItem* item, void* user_data) {
	(void)tiles;
	(void)user_data;
	item->text = Ricon_get_name(index);
	item->icon = Ricon_get(item->text);
}

static const char* log_line(Rid list, int row, void* user_data) {
	static const char* const what[] = { "opened", "saved", "closed", "printed", "renamed" };
	static char text[64];
	(void)list;
	(void)user_data;
	snprintf(text, sizeof(text), "%07d  %s %s", row, what[(row / 7) % 5], row % 1013 == 0 ? "with an error" : "a file");
	return text;
}

int main(void) {
	static const char* const books[] = {
		"The Left Hand of Darkness|Ursula K. Le Guin|1969|1", "A Wizard of Earthsea|Ursula K. Le Guin|1968|1",
		"The Dispossessed|Ursula K. Le Guin|1974|0", "Les Misérables|Victor Hugo|1862|0", "Notre-Dame de Paris|Victor Hugo|1831|1",
		"Le Petit Prince|Antoine de Saint-Exupéry|1943|1", "Ficciones|Jorge Luis Borges|1944|1", "Cien años de soledad|Gabriel García Márquez|1967|1",
		"Dom Casmurro|Machado de Assis|1899|0", "Grande Sertão: Veredas|João Guimarães Rosa|1956|0", "A Hora da Estrela|Clarice Lispector|1977|1",
		"The Hound of the Baskervilles|Arthur Conan Doyle|1902|1", "Middlemarch|George Eliot|1871|0", "Frankenstein|Mary Shelley|1818|1",
		"The Waves|Virginia Woolf|1931|0", "Orlando|Virginia Woolf|1928|1", "Beloved|Toni Morrison|1987|0", "Solaris|Stanisław Lem|1961|1"
	};
	Rid window, table;
	size_t i;
	if (!example_init("Raven search")) return 1;
	Rlook_set(R_LOOK_RAVEN_DARK);
	window = Rwindow_create_from_xml_file(RAVEN_EXAMPLE_DIR "/search.xml");
	if (window == R_INVALID_ID) {
		Rshutdown();
		return 1;
	}
	g_status = Rwidget_find(window, "status");
	table = Rwidget_find(window, "books");
	for (i = 0; i < sizeof(books) / sizeof(books[0]); i++) Rtable_add_row(table, books[i]);
	Rwidget_set_search_callback(table, on_search, NULL);
	on_search(table, "", -1, NULL);
	Rtile_view_set_items(Rwidget_find(window, "icons"), Ricon_get_count(), icon_tile, NULL);
	Rlist_view_set_virtual_items(Rwidget_find(window, "log"), LOG_LINES, log_line, NULL);

	example_run(window, NULL, NULL);
	return 0;
}
