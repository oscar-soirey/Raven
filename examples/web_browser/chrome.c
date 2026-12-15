/**
 * Raven example - web_browser
 * The favorites of Google Chrome.
 *
 * Chrome keeps them in a JSON file named Bookmarks in the folder of each
 * profile, which it rewrites as they change: it can be read while Chrome
 * runs. The profiles and their names are in the file "Local State" next to
 * them (profile.info_cache). The folders of Chrome:
 *
 *   Windows  %LOCALAPPDATA%\Google\Chrome\User Data\<profile>\Bookmarks
 *   macOS    ~/Library/Application Support/Google/Chrome/<profile>/Bookmarks
 *   Linux    ~/.config/google-chrome/<profile>/Bookmarks
 *
 * In the file, "roots" holds "bookmark_bar", "other" and "synced": nodes
 * whose "type" is "url" (with "name" and "url") or "folder" (with "name"
 * and "children").
 */

#include "browser.h"

#include <Raven.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define IMPORT_BAR BOOKMARKS_BAR "/Chrome"
#define IMPORT_OTHER "Imported from Chrome"

#ifdef _WIN32
#define SEPARATOR "\\"
#else
#define SEPARATOR "/"
#endif

/* The folder of the profiles of Chrome, or "" when the system tells nothing. */
static void chrome_folder(char* out, size_t size) {
	const char* base;
#if defined(_WIN32)
	base = getenv("LOCALAPPDATA");
	snprintf(out, size, "%s\\Google\\Chrome\\User Data", base ? base : "");
#elif defined(__APPLE__)
	base = getenv("HOME");
	snprintf(out, size, "%s/Library/Application Support/Google/Chrome", base ? base : "");
#else
	base = getenv("XDG_CONFIG_HOME");
	if (base && base[0]) snprintf(out, size, "%s/google-chrome", base);
	else {
		base = getenv("HOME");
		snprintf(out, size, "%s/.config/google-chrome", base ? base : "");
	}
#endif
	if (!base || !base[0]) out[0] = '\0';
}

static Json* read_json(const char* path) {
	size_t size = 0;
	char* text = Rfile_read(path, &size);
	Json* json;
	if (!text) return NULL;
	json = json_parse(text, size);
	Rmemory_free(text);
	return json;
}

/* A name of folder without '/': it would make two folders. */
static void folder_name(char* out, size_t size, const char* name) {
	char* p;
	snprintf(out, size, "%s", name && name[0] ? name : "Untitled");
	for (p = out; *p; p++) {
		if (*p == '/') *p = '-';
	}
}

static void import_node(const Json* node, const char* folder, ChromeImport* result) {
	const char* type = json_get_string(node, "type", "");
	if (strcmp(type, "url") == 0) {
		const char* url = json_get_string(node, "url", "");
		/* the pages of Chrome itself do not open elsewhere */
		if (!url[0] || strncmp(url, "chrome://", 9) == 0 || strncmp(url, "javascript:", 11) == 0) return;
		if (bookmarks_add(folder, json_get_string(node, "name", url), url) >= 0) result->bookmarks++;
	} else if (strcmp(type, "folder") == 0) {
		const Json* children = json_get(node, "children");
		char name[256], path[1024];
		int i;
		folder_name(name, sizeof(name), json_get_string(node, "name", ""));
		snprintf(path, sizeof(path), "%s/%s", folder, name);
		result->folders++;
		if (!children || children->type != JSON_ARRAY) return;
		for (i = 0; i < children->count; i++) import_node(&children->items[i], path, result);
	}
}

/* The children of a root, straight into `folder` (the root itself is not a folder here). */
static void import_root(const Json* roots, const char* key, const char* folder, ChromeImport* result) {
	const Json* children = json_get(json_get(roots, key), "children");
	int i;
	if (!children || children->type != JSON_ARRAY) return;
	for (i = 0; i < children->count; i++) import_node(&children->items[i], folder, result);
}

/* One Bookmarks file. `suffix`: "" with one profile, " (Name)" with several. */
static int import_one(const char* path, const char* suffix, ChromeImport* result) {
	Json* file = read_json(path);
	const Json* roots = json_get(file, "roots");
	char bar[512], other[512];
	if (!roots) {
		json_free(file);
		return 0;
	}
	snprintf(bar, sizeof(bar), "%s%s", IMPORT_BAR, suffix);
	snprintf(other, sizeof(other), "%s%s", IMPORT_OTHER, suffix);
	import_root(roots, "bookmark_bar", bar, result);
	{
		char folder[600];
		snprintf(folder, sizeof(folder), "%s/Other bookmarks", other);
		import_root(roots, "other", folder, result);
		snprintf(folder, sizeof(folder), "%s/Mobile bookmarks", other);
		import_root(roots, "synced", folder, result);
	}
	json_free(file);
	result->profiles++;
	return 1;
}

/* A new import replaces the previous one. */
static void forget_previous(void) {
	int i;
	for (i = bookmarks_count() - 1; i >= 0; i--) {
		const Bookmark* item = bookmarks_get(i);
		if (strncmp(item->folder, IMPORT_BAR, strlen(IMPORT_BAR)) == 0 || strncmp(item->folder, IMPORT_OTHER, strlen(IMPORT_OTHER)) == 0) {
			/* "Favorites/Chrome", "Favorites/Chrome (Work)/..." but not "Favorites/Chromebook" */
			char next = item->folder[strncmp(item->folder, IMPORT_BAR, strlen(IMPORT_BAR)) == 0 ? strlen(IMPORT_BAR) : strlen(IMPORT_OTHER)];
			if (next == '\0' || next == '/' || next == ' ') bookmarks_remove(i);
		}
	}
}

ChromeImport chrome_import_all(void) {
	ChromeImport result;
	char root[1024], path[1400];
	Json* state;
	const Json* cache;
	memset(&result, 0, sizeof(result));
	chrome_folder(root, sizeof(root));
	if (!root[0]) {
		snprintf(result.error, sizeof(result.error), "The folder of Chrome is not known on this system.");
		return result;
	}
	snprintf(path, sizeof(path), "%s" SEPARATOR "Local State", root);
	state = read_json(path);
	cache = json_get(json_get(state, "profile"), "info_cache");
	forget_previous();
	if (cache && cache->type == JSON_OBJECT && cache->count > 0) {
		int i;
		for (i = 0; i < cache->count; i++) {
			char suffix[300];
			const char* name = json_get_string(&cache->items[i], "name", cache->keys[i]);
			char clean[256];
			folder_name(clean, sizeof(clean), name);
			if (cache->count > 1) snprintf(suffix, sizeof(suffix), " (%s)", clean);
			else suffix[0] = '\0';
			snprintf(path, sizeof(path), "%s" SEPARATOR "%s" SEPARATOR "Bookmarks", root, cache->keys[i]);
			import_one(path, suffix, &result);
		}
	} else {
		/* no Local State: the usual folders of the profiles */
		static const char* names[] = { "Default", "Profile 1", "Profile 2", "Profile 3", "Profile 4", "Profile 5" };
		size_t i;
		for (i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
			char suffix[64];
			if (i) snprintf(suffix, sizeof(suffix), " (%s)", names[i]);
			else suffix[0] = '\0';
			snprintf(path, sizeof(path), "%s" SEPARATOR "%s" SEPARATOR "Bookmarks", root, names[i]);
			import_one(path, suffix, &result);
		}
	}
	json_free(state);
	if (result.profiles == 0) snprintf(result.error, sizeof(result.error), "No favorites of Chrome were found in %s.", root);
	return result;
}

ChromeImport chrome_import_file(const char* path, const char* label) {
	ChromeImport result;
	char suffix[300];
	char folder[600];
	memset(&result, 0, sizeof(result));
	if (label && label[0]) snprintf(suffix, sizeof(suffix), " (%s)", label);
	else suffix[0] = '\0';
	/* the previous import of this same file goes, the others stay */
	snprintf(folder, sizeof(folder), "%s%s", IMPORT_BAR, suffix);
	bookmarks_remove_folder(folder);
	snprintf(folder, sizeof(folder), "%s%s", IMPORT_OTHER, suffix);
	bookmarks_remove_folder(folder);
	if (!import_one(path, suffix, &result)) snprintf(result.error, sizeof(result.error), "This file is not a Bookmarks file of Chrome.");
	return result;
}
