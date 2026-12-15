/**
 * Raven example - web_browser
 * The favorites: a list of (folder, title, address), kept in the remembered
 * state of the application as lines "folder<TAB>title<TAB>address".
 */

#include "browser.h"

#include <Raven.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define STATE_KEY "browser.bookmarks"

static struct {
	Bookmark* items;
	int count, capacity;
	/* bookmarks_folders: the paths, rebuilt on each call */
	const char** folders;
	char** folder_texts;
	int folder_count;
} g_bm;

char* browser_strdup(const char* text) {
	size_t length = text ? strlen(text) : 0;
	char* copy = (char*)malloc(length + 1);
	if (!copy) return NULL;
	if (length) memcpy(copy, text, length);
	copy[length] = '\0';
	return copy;
}

char* browser_clean(const char* text) {
	char* copy = browser_strdup(text ? text : "");
	char* p;
	for (p = copy; p && *p; p++) {
		if (*p == '\t' || *p == '\n' || *p == '\r') *p = ' ';
	}
	return copy;
}

static void free_item(Bookmark* item) {
	free(item->folder);
	free(item->title);
	free(item->url);
}

int bookmarks_add(const char* folder, const char* title, const char* url) {
	Bookmark* item;
	char* p;
	if (!url || !url[0]) return -1;
	if (g_bm.count == g_bm.capacity) {
		int capacity = g_bm.capacity ? g_bm.capacity * 2 : 64;
		Bookmark* items = (Bookmark*)realloc(g_bm.items, (size_t)capacity * sizeof(Bookmark));
		if (!items) return -1;
		g_bm.items = items;
		g_bm.capacity = capacity;
	}
	item = &g_bm.items[g_bm.count];
	item->folder = browser_clean(folder && folder[0] ? folder : BOOKMARKS_BAR);
	item->title = browser_clean(title && title[0] ? title : url);
	item->url = browser_clean(url);
	/* no empty name between two '/' */
	for (p = item->folder; *p; p++) {
		if (p[0] == '/' && (p[1] == '/' || p[1] == '\0')) p[0] = '-';
	}
	return g_bm.count++;
}

void bookmarks_remove(int index) {
	if (index < 0 || index >= g_bm.count) return;
	free_item(&g_bm.items[index]);
	memmove(&g_bm.items[index], &g_bm.items[index + 1], (size_t)(g_bm.count - index - 1) * sizeof(Bookmark));
	g_bm.count--;
}

int bookmarks_folder_in(const char* folder, const char* parent) {
	size_t length = strlen(parent);
	return strncmp(folder, parent, length) == 0 && (folder[length] == '\0' || folder[length] == '/');
}

int bookmarks_remove_folder(const char* folder) {
	int i, removed = 0;
	for (i = g_bm.count - 1; i >= 0; i--) {
		if (bookmarks_folder_in(g_bm.items[i].folder, folder)) {
			bookmarks_remove(i);
			removed++;
		}
	}
	return removed;
}

int bookmarks_count(void) {
	return g_bm.count;
}

const Bookmark* bookmarks_get(int index) {
	return index >= 0 && index < g_bm.count ? &g_bm.items[index] : NULL;
}

int bookmarks_find_url(const char* url) {
	int i;
	if (!url || !url[0]) return -1;
	for (i = 0; i < g_bm.count; i++) {
		if (strcmp(g_bm.items[i].url, url) == 0) return i;
	}
	return -1;
}

static void add_folder(const char* path, size_t length) {
	int i;
	char* text;
	for (i = 0; i < g_bm.folder_count; i++) {
		if (strlen(g_bm.folder_texts[i]) == length && strncmp(g_bm.folder_texts[i], path, length) == 0) return;
	}
	text = (char*)malloc(length + 1);
	if (!text) return;
	memcpy(text, path, length);
	text[length] = '\0';
	g_bm.folder_texts = (char**)realloc(g_bm.folder_texts, (size_t)(g_bm.folder_count + 1) * sizeof(char*));
	g_bm.folder_texts[g_bm.folder_count++] = text;
}

int bookmarks_folders(const char*** folders) {
	int i;
	for (i = 0; i < g_bm.folder_count; i++) free(g_bm.folder_texts[i]);
	g_bm.folder_count = 0;
	/* the bar first, even empty */
	add_folder(BOOKMARKS_BAR, strlen(BOOKMARKS_BAR));
	for (i = 0; i < g_bm.count; i++) {
		const char* folder = g_bm.items[i].folder;
		const char* slash;
		/* "a/b/c" gives "a", "a/b", "a/b/c": a parent before its children */
		for (slash = strchr(folder, '/'); slash; slash = strchr(slash + 1, '/')) add_folder(folder, (size_t)(slash - folder));
		add_folder(folder, strlen(folder));
	}
	g_bm.folders = (const char**)realloc((void*)g_bm.folders, (size_t)g_bm.folder_count * sizeof(char*));
	for (i = 0; i < g_bm.folder_count; i++) g_bm.folders[i] = g_bm.folder_texts[i];
	*folders = g_bm.folders;
	return g_bm.folder_count;
}

void bookmarks_save(void) {
	size_t size = 1;
	char* text;
	char* p;
	int i;
	for (i = 0; i < g_bm.count; i++) size += strlen(g_bm.items[i].folder) + strlen(g_bm.items[i].title) + strlen(g_bm.items[i].url) + 3;
	text = (char*)malloc(size);
	if (!text) return;
	p = text;
	for (i = 0; i < g_bm.count; i++) {
		const Bookmark* item = &g_bm.items[i];
		p += sprintf(p, "%s\t%s\t%s\n", item->folder, item->title, item->url);
	}
	*p = '\0';
	Rstate_set_string(STATE_KEY, text);
	free(text);
}

void bookmarks_load(void) {
	const char* text = Rstate_get_string(STATE_KEY, NULL);
	char* copy;
	char* line;
	char* next;
	while (g_bm.count > 0) bookmarks_remove(g_bm.count - 1);
	if (!text) {
		/* the first launch: a few favorites, as a new browser has */
		bookmarks_add(BOOKMARKS_BAR, "Wikipedia", "https://www.wikipedia.org");
		bookmarks_add(BOOKMARKS_BAR, "GitHub", "https://github.com");
		bookmarks_add(BOOKMARKS_BAR, "YouTube", "https://www.youtube.com");
		bookmarks_add(BOOKMARKS_BAR, "MDN", "https://developer.mozilla.org");
		bookmarks_add(BOOKMARKS_BAR "/News", "Hacker News", "https://news.ycombinator.com");
		bookmarks_add(BOOKMARKS_BAR "/News", "BBC", "https://www.bbc.com/news");
		bookmarks_add(BOOKMARKS_BAR, "OpenStreetMap", "https://www.openstreetmap.org");
		return;
	}
	copy = browser_strdup(text);
	for (line = copy; line && *line; line = next) {
		char* tab1;
		char* tab2;
		next = strchr(line, '\n');
		if (next) *next++ = '\0';
		tab1 = strchr(line, '\t');
		tab2 = tab1 ? strchr(tab1 + 1, '\t') : NULL;
		if (!tab2) continue;
		*tab1 = *tab2 = '\0';
		bookmarks_add(line, tab1 + 1, tab2 + 1);
	}
	free(copy);
}
