/**
 * Raven example - web_browser
 * The pages visited, newest first, kept in the remembered state of the
 * application as lines "time<TAB>visits<TAB>address<TAB>title".
 */

#include "browser.h"

#include <Raven.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define STATE_KEY "browser.history"
/* the oldest go beyond this */
#define HISTORY_MAX 1500

static struct {
	HistoryEntry* items;
	int count, capacity;
} g_hi;

static void free_entry(HistoryEntry* entry) {
	free(entry->url);
	free(entry->title);
}

int history_count(void) {
	return g_hi.count;
}

const HistoryEntry* history_get(int index) {
	return index >= 0 && index < g_hi.count ? &g_hi.items[index] : NULL;
}

void history_remove(int index) {
	if (index < 0 || index >= g_hi.count) return;
	free_entry(&g_hi.items[index]);
	memmove(&g_hi.items[index], &g_hi.items[index + 1], (size_t)(g_hi.count - index - 1) * sizeof(HistoryEntry));
	g_hi.count--;
}

void history_clear(void) {
	while (g_hi.count > 0) history_remove(g_hi.count - 1);
}

/* Puts an entry first (the others move down by one). */
static HistoryEntry* insert_first(void) {
	if (g_hi.count == HISTORY_MAX) history_remove(g_hi.count - 1);
	if (g_hi.count == g_hi.capacity) {
		int capacity = g_hi.capacity ? g_hi.capacity * 2 : 128;
		HistoryEntry* items = (HistoryEntry*)realloc(g_hi.items, (size_t)capacity * sizeof(HistoryEntry));
		if (!items) return NULL;
		g_hi.items = items;
		g_hi.capacity = capacity;
	}
	memmove(&g_hi.items[1], &g_hi.items[0], (size_t)g_hi.count * sizeof(HistoryEntry));
	g_hi.count++;
	memset(&g_hi.items[0], 0, sizeof(HistoryEntry));
	return &g_hi.items[0];
}

void history_visit(const char* url, const char* title) {
	HistoryEntry previous, *entry;
	int i, visits = 0;
	if (!url || !url[0]) return;
	memset(&previous, 0, sizeof(previous));
	for (i = 0; i < g_hi.count; i++) {
		if (strcmp(g_hi.items[i].url, url) == 0) {
			/* the same address goes back to the top, with one more visit */
			visits = g_hi.items[i].visits;
			if ((!title || !title[0]) && g_hi.items[i].title[0]) previous.title = browser_strdup(g_hi.items[i].title);
			history_remove(i);
			break;
		}
	}
	entry = insert_first();
	if (!entry) {
		free(previous.title);
		return;
	}
	entry->url = browser_clean(url);
	entry->title = previous.title ? previous.title : browser_clean(title ? title : "");
	entry->time = (long long)time(NULL);
	entry->visits = visits + 1;
}

void history_set_title(const char* url, const char* title) {
	int i;
	if (!url || !title || !title[0]) return;
	for (i = 0; i < g_hi.count; i++) {
		if (strcmp(g_hi.items[i].url, url) == 0) {
			free(g_hi.items[i].title);
			g_hi.items[i].title = browser_clean(title);
			return;
		}
	}
}

int history_most_visited(int* out, int max) {
	int i, k, n = 0;
	for (i = 0; i < g_hi.count; i++) {
		/* insertion in `out`, the most visited first (the newest first among equals) */
		for (k = n; k > 0 && g_hi.items[out[k - 1]].visits < g_hi.items[i].visits; k--) {
			if (k < max) out[k] = out[k - 1];
		}
		if (k < max) {
			out[k] = i;
			if (n < max) n++;
		}
	}
	return n;
}

void history_save(void) {
	size_t size = 1;
	char* text;
	char* p;
	int i;
	for (i = 0; i < g_hi.count; i++) size += strlen(g_hi.items[i].url) + strlen(g_hi.items[i].title) + 48;
	text = (char*)malloc(size);
	if (!text) return;
	p = text;
	for (i = 0; i < g_hi.count; i++) {
		const HistoryEntry* entry = &g_hi.items[i];
		p += sprintf(p, "%lld\t%d\t%s\t%s\n", entry->time, entry->visits, entry->url, entry->title);
	}
	*p = '\0';
	Rstate_set_string(STATE_KEY, text);
	free(text);
}

void history_load(void) {
	const char* text = Rstate_get_string(STATE_KEY, "");
	char* copy = browser_strdup(text);
	char* line;
	char* next;
	history_clear();
	for (line = copy; line && *line; line = next) {
		char* fields[4];
		int n = 1;
		HistoryEntry* entry;
		next = strchr(line, '\n');
		if (next) *next++ = '\0';
		fields[0] = line;
		while (n < 4 && (fields[n] = strchr(fields[n - 1], '\t')) != NULL) *fields[n]++ = '\0', n++;
		if (n < 4 || g_hi.count == HISTORY_MAX) continue;
		/* the lines are newest first: each goes at the end */
		if (g_hi.count == g_hi.capacity) {
			int capacity = g_hi.capacity ? g_hi.capacity * 2 : 128;
			HistoryEntry* items = (HistoryEntry*)realloc(g_hi.items, (size_t)capacity * sizeof(HistoryEntry));
			if (!items) break;
			g_hi.items = items;
			g_hi.capacity = capacity;
		}
		entry = &g_hi.items[g_hi.count++];
		entry->time = strtoll(fields[0], NULL, 10);
		entry->visits = atoi(fields[1]);
		entry->url = browser_strdup(fields[2]);
		entry->title = browser_strdup(fields[3]);
	}
	free(copy);
}
