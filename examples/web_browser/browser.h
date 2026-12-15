/**
 * Raven example - web_browser
 * What the files of the browser share.
 *
 *   bookmarks.c   the favorites and their folders, kept between launches
 *   history.c     the pages visited, kept between launches
 *   chrome.c      the favorites of Google Chrome, read from its files
 *   json.c        a small JSON reader (the files of Chrome)
 *   main.c        the window: tabs, bar, sidebar, favorites bar
 *
 * The favorites and the history are kept with the remembered state of the
 * application (Rstate_set_string), beside the size of the window.
 */

#ifndef BROWSER_H
#define BROWSER_H

#include <stddef.h>

/* ---------------------------------------------------------------------------
 *  Favorites
 *
 *  A favorite is a title and an address in a folder. Folders are paths with
 *  '/' between their names; "Favorites" is the folder shown in the bar under
 *  the address field, "Favorites/Work" a folder of the bar.
 * ------------------------------------------------------------------------- */

#define BOOKMARKS_BAR "Favorites"

typedef struct Bookmark {
	char* folder;
	char* title;
	char* url;
} Bookmark;

void bookmarks_load(void);
void bookmarks_save(void);
int bookmarks_count(void);
const Bookmark* bookmarks_get(int index);
/** Adds a favorite at the end of its folder. Returns its index. */
int bookmarks_add(const char* folder, const char* title, const char* url);
void bookmarks_remove(int index);
/** Removes a folder, its subfolders and everything in them. Returns how many favorites went. */
int bookmarks_remove_folder(const char* folder);
/** The first favorite of the address in any folder, or -1. */
int bookmarks_find_url(const char* url);
/** The folders that hold favorites, each once, with their parents, in order. Returns the count. */
int bookmarks_folders(const char*** folders);
/** Whether `folder` is `parent` or inside it. */
int bookmarks_folder_in(const char* folder, const char* parent);

/* ---------------------------------------------------------------------------
 *  History
 * ------------------------------------------------------------------------- */

typedef struct HistoryEntry {
	char* url;
	char* title;
	/* seconds since 1970 */
	long long time;
	int visits;
} HistoryEntry;

void history_load(void);
void history_save(void);
/** A visit: the newest entry of the address goes first, or a new one is made. */
void history_visit(const char* url, const char* title);
/** The title of the address, once its page tells it. */
void history_set_title(const char* url, const char* title);
int history_count(void);
/** Newest first. */
const HistoryEntry* history_get(int index);
void history_remove(int index);
void history_clear(void);
/** The most visited addresses, up to `max`: their indexes in `out`. Returns the count. */
int history_most_visited(int* out, int max);

/* ---------------------------------------------------------------------------
 *  Chrome
 * ------------------------------------------------------------------------- */

typedef struct ChromeImport {
	int profiles;
	int bookmarks;
	int folders;
	/* why nothing was imported, when nothing was */
	char error[1200];
} ChromeImport;

/**
 * Reads the favorites of every profile of Chrome found on this computer and
 * puts them in "Favorites/Chrome" (its bar) and "Imported from Chrome" (the
 * rest). A new import replaces the previous one.
 */
ChromeImport chrome_import_all(void);
/** The same with one Bookmarks file (Chrome, Edge, Brave... keep the same format). */
ChromeImport chrome_import_file(const char* path, const char* label);

/* ---------------------------------------------------------------------------
 *  JSON (only what reading the files of Chrome needs)
 * ------------------------------------------------------------------------- */

typedef enum JsonType { JSON_NULL, JSON_BOOL, JSON_NUMBER, JSON_STRING, JSON_ARRAY, JSON_OBJECT } JsonType;

typedef struct Json {
	JsonType type;
	/* JSON_STRING: the text; JSON_OBJECT: the key of each member is in `keys` */
	char* string;
	double number;
	struct Json* items;
	char** keys;
	int count;
} Json;

/** Parses a document. NULL when it is not JSON. Free with json_free. */
Json* json_parse(const char* text, size_t length);
void json_free(Json* value);
/** The member of an object, or NULL. */
const Json* json_get(const Json* object, const char* key);
/** The text of a string member, or `fallback`. */
const char* json_get_string(const Json* object, const char* key, const char* fallback);
/** Writes `text` as a JSON string, quotes included, in `out`. Returns the length, or -1 when it does not fit. */
int json_quote(const char* text, char* out, size_t size);

/* ---------------------------------------------------------------------------
 *  Text
 * ------------------------------------------------------------------------- */

char* browser_strdup(const char* text);
/** Copies `text` without tabs nor line breaks (the stored lines are separated by them). */
char* browser_clean(const char* text);

#endif
