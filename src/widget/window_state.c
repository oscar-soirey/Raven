/**
 * Raven - widget/window_state.c
 * Remembering windows between launches (Rwindow_set_remember): their size,
 * place, monitor and maximized state, the state of the named widgets inside
 * them, and the values of the application (Rstate_set_string), all in one
 * small text file per application.
 *
 * The file is an INI file of version 1:
 *
 *   ; comment
 *   version=1
 *   [app]
 *   last_file=/home/me/notes.txt
 *   [window main]
 *   x=120
 *   width=1100
 *   [widgets main]
 *   body/sidebar=splitter 250000 750000
 *
 * Names and values are escaped (\\, \n, \r, \xHH) so that any text can be a
 * name or a value. A file that cannot be read is reported, moved aside
 * (".damaged") and replaced; a file of a later version is reported and left
 * alone (nothing is written over it in this run). It is written atomically
 * (a temporary file flushed to the disk, then renamed over it).
 *
 * Numbers are written and read here without the C library, whose decimal
 * separator follows the locale of the process.
 */

#include "widget.h"
#include "../core/context.h"
#include "../core/fs.h"
#include "../platform/platform.h"
#if defined(__EMSCRIPTEN__)
#include <raven/raven_emscripten.h>
#endif

#define RVN_STATE_VERSION 1
#define RVN_STATE_MAX_FILE (4u << 20)
#define RVN_STATE_MAX_MONITORS 16
/** A size taken in this long before maximizing is the maximizing itself (an animation), not the normal size. */
#define RVN_STATE_SETTLE 0.3

typedef struct rvn_state_entry_t {
	char* section;
	char* name;
	char* value;
} rvn_state_entry_t;

#define RVN_WINDOW(variable, id, result) \
	rvn_window_t* variable = rvn_window_check((id), __func__); \
	if (!variable) return result

#define RVN_WINDOW_VOID(variable, id) \
	rvn_window_t* variable = rvn_window_check((id), __func__); \
	if (!variable) return

/* What a remembered window keeps (rvn_window_t::memory). */
struct rvn_window_memory_t {
	char* key;
	/** The state of the widgets is to be put back at the next update of the window. */
	int restore_widgets;
	/** The rectangle it comes back to when it is no longer maximized: position units, pixels. */
	int has_normal;
	int normal[4];
	/** The last size seen while it was normal, and when (see RVN_STATE_SETTLE). */
	int has_recent;
	int recent[4];
	double recent_time;
	/** It was maximized before it was minimized. */
	int was_maximized;
};

static struct {
	/* (set before Rinit too: no allocation) */
	char app_id[128];
	char path_override[1024];
	double delay;
	int delay_set;

	int loaded;
	/** The file is of a later version: it is not written over. */
	int read_only;
	int dirty;
	char* path;
	rvn_state_entry_t* entries;
	uint32_t count, cap;
	Rid timer;
	/** Returned by Rapp_get_id, Rstate_get_path. */
	char id_buffer[128];
} g_state;

/* ---------------------------------------------------------------------------
 *  Numbers
 * ------------------------------------------------------------------------- */

static void rvn_state_add_int(rvn_text_t* text, long long value) {
	char digits[24];
	int count = 0;
	unsigned long long magnitude = value < 0 ? (unsigned long long)(-(value + 1)) + 1u : (unsigned long long)value;
	if (value < 0) rvn_text_append(text, "-", 1);
	do {
		digits[count++] = (char)('0' + (int)(magnitude % 10u));
		magnitude /= 10u;
	} while (magnitude && count < 24);
	while (count > 0) rvn_text_append(text, &digits[--count], 1);
}

/* Three decimals at most, trailing zeros left out. */
static void rvn_state_add_float(rvn_text_t* text, double value) {
	long long thousandths;
	if (!(value == value) || value > 1e12 || value < -1e12) value = 0.0;
	thousandths = (long long)(value * 1000.0 + (value < 0 ? -0.5 : 0.5));
	if (thousandths < 0) {
		rvn_text_append(text, "-", 1);
		thousandths = -thousandths;
	}
	rvn_state_add_int(text, thousandths / 1000);
	if (thousandths % 1000) {
		int fraction = (int)(thousandths % 1000), digits = 3;
		char out[4];
		while (fraction % 10 == 0) {
			fraction /= 10;
			digits--;
		}
		out[digits] = 0;
		while (digits > 0) {
			out[--digits] = (char)('0' + fraction % 10);
			fraction /= 10;
		}
		rvn_text_append(text, ".", 1);
		rvn_text_add(text, out);
	}
}

static const char* rvn_state_skip_spaces(const char* text) {
	while (*text == ' ' || *text == '\t') text++;
	return text;
}

/* A decimal number ("-12.5"); moves *text past it. R_FALSE when there is none. */
static int rvn_state_read_number(const char** text, double* value) {
	const char* p = rvn_state_skip_spaces(*text);
	double result = 0.0, scale = 1.0;
	int negative = R_FALSE, digits = 0;
	if (*p == '-' || *p == '+') negative = *p++ == '-';
	while (*p >= '0' && *p <= '9') {
		if (result < 1e15) result = result * 10.0 + (double)(*p - '0');
		p++;
		digits++;
	}
	if (*p == '.') {
		p++;
		while (*p >= '0' && *p <= '9') {
			scale /= 10.0;
			result += (double)(*p - '0') * scale;
			p++;
			digits++;
		}
	}
	if (digits == 0) return R_FALSE;
	*value = negative ? -result : result;
	*text = p;
	return R_TRUE;
}

static int rvn_state_parse_number(const char* text, double* value) {
	return text && rvn_state_read_number(&text, value) && *rvn_state_skip_spaces(text) == 0;
}

static int rvn_state_read_int(const char** text, int* value) {
	double number;
	if (!rvn_state_read_number(text, &number) || number < -2e9 || number > 2e9) return R_FALSE;
	*value = (int)(number < 0 ? number - 0.5 : number + 0.5);
	return R_TRUE;
}

/* ---------------------------------------------------------------------------
 *  Escaping of the file
 * ------------------------------------------------------------------------- */

static void rvn_state_escape(rvn_text_t* text, const char* value, int is_name) {
	static const char hex[] = "0123456789ABCDEF";
	size_t i, length = strlen(value);
	for (i = 0; i < length; i++) {
		unsigned char c = (unsigned char)value[i];
		int edge = i == 0 || i + 1 == length;
		if (c == '\\') rvn_text_append(text, "\\\\", 2);
		else if (c == '\n') rvn_text_append(text, "\\n", 2);
		else if (c == '\r') rvn_text_append(text, "\\r", 2);
		else if (c < 0x20 || c == 0x7F || (edge && (c == ' ' || c == '\t')) ||
			(is_name && (c == '=' || c == ']' || (i == 0 && (c == '[' || c == ';' || c == '#'))))) {
			char out[4] = { '\\', 'x', hex[c >> 4], hex[c & 15] };
			rvn_text_append(text, out, 4);
		} else {
			rvn_text_append(text, value + i, 1);
		}
	}
}

static int rvn_state_hex(char c) {
	if (c >= '0' && c <= '9') return c - '0';
	if (c >= 'a' && c <= 'f') return c - 'a' + 10;
	if (c >= 'A' && c <= 'F') return c - 'A' + 10;
	return -1;
}

/* `length` bytes of the file, unescaped. NULL when an escape is not one. */
static char* rvn_state_unescape(const char* text, size_t length) {
	char* out = (char*)rvn_alloc(length + 1);
	size_t i, n = 0;
	for (i = 0; i < length; i++) {
		char c = text[i];
		if (c == '\\') {
			if (i + 1 >= length) break;
			c = text[++i];
			if (c == 'n') out[n++] = '\n';
			else if (c == 'r') out[n++] = '\r';
			else if (c == 't') out[n++] = '\t';
			else if (c == '\\') out[n++] = '\\';
			else if (c == 'x' && i + 2 < length && rvn_state_hex(text[i + 1]) >= 0 && rvn_state_hex(text[i + 2]) >= 0) {
				int value = rvn_state_hex(text[i + 1]) * 16 + rvn_state_hex(text[i + 2]);
				if (value == 0) break;
				out[n++] = (char)value;
				i += 2;
			} else {
				break;
			}
		} else {
			out[n++] = c;
		}
	}
	if (i < length) {
		rvn_free(out);
		return NULL;
	}
	out[n] = 0;
	return out;
}

/* ---------------------------------------------------------------------------
 *  The entries, sorted by section then name
 * ------------------------------------------------------------------------- */

static int rvn_state_compare(const rvn_state_entry_t* entry, const char* section, const char* name) {
	int order = strcmp(entry->section, section);
	return order ? order : strcmp(entry->name, name);
}

/* The index of the entry, or where it would go (*found R_FALSE). */
static uint32_t rvn_state_search(const char* section, const char* name, int* found) {
	uint32_t low = 0, high = g_state.count;
	*found = R_FALSE;
	while (low < high) {
		uint32_t middle = (low + high) / 2;
		int order = rvn_state_compare(&g_state.entries[middle], section, name);
		if (order == 0) {
			*found = R_TRUE;
			return middle;
		}
		if (order < 0) low = middle + 1;
		else high = middle;
	}
	return low;
}

static void rvn_state_free_entry(rvn_state_entry_t* entry) {
	rvn_free(entry->section);
	rvn_free(entry->name);
	rvn_free(entry->value);
}

static void rvn_state_free_entries(void) {
	uint32_t i;
	for (i = 0; i < g_state.count; i++) rvn_state_free_entry(&g_state.entries[i]);
	rvn_free(g_state.entries);
	g_state.entries = NULL;
	g_state.count = g_state.cap = 0;
}

static const char* rvn_state_find(const char* section, const char* name) {
	int found;
	uint32_t index = rvn_state_search(section, name, &found);
	return found ? g_state.entries[index].value : NULL;
}

/* Sets (value) or removes (NULL) an entry; the store becomes dirty when it changed. */
static void rvn_state_put(const char* section, const char* name, const char* value) {
	int found;
	uint32_t index = rvn_state_search(section, name, &found);
	if (found) {
		rvn_state_entry_t* entry = &g_state.entries[index];
		if (value && strcmp(entry->value, value) == 0) return;
		if (value) {
			rvn_str_set(&entry->value, value);
		} else {
			rvn_state_free_entry(entry);
			memmove(entry, entry + 1, sizeof(*entry) * (g_state.count - index - 1));
			g_state.count--;
		}
		g_state.dirty = R_TRUE;
		return;
	}
	if (!value) return;
	RVN_ARRAY_RESERVE(g_state.entries, g_state.cap, g_state.count + 1);
	memmove(&g_state.entries[index + 1], &g_state.entries[index], sizeof(rvn_state_entry_t) * (g_state.count - index));
	g_state.entries[index].section = rvn_strdup(section);
	g_state.entries[index].name = rvn_strdup(name);
	g_state.entries[index].value = rvn_strdup(value);
	g_state.count++;
	g_state.dirty = R_TRUE;
}

/* ---------------------------------------------------------------------------
 *  The file
 * ------------------------------------------------------------------------- */

static const char* rvn_state_app_id(void) {
	const char* id = g_state.app_id[0] ? g_state.app_id : (g_rvn.app_name && g_rvn.app_name[0] ? g_rvn.app_name : "raven");
	size_t i, n = 0;
	for (i = 0; id[i] && n + 1 < sizeof(g_state.id_buffer); i++) {
		char c = id[i];
		int plain = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '.' || c == '-' || c == '_';
		g_state.id_buffer[n++] = plain ? c : '_';
	}
	g_state.id_buffer[n] = 0;
	/* (".." is not a folder of its own) */
	if (n == 0 || strspn(g_state.id_buffer, ".") == n) memcpy(g_state.id_buffer, "raven", 6);
	return g_state.id_buffer;
}

static int rvn_state_env_set(const char* name) {
	char* value = rvn_env_get(name);
	int set = value != NULL;
	rvn_free(value);
	return set;
}

/* The folder the folder of the application goes in. rvn_alloc'ed, or NULL. */
static char* rvn_state_base_dir(void) {
	char* base = rvn_env_get("RAVEN_STATE_DIR");
	char* home;
	char* result;
	if (base) return base;
	if (g_rvn.initialized && g_rvn.platform && g_rvn.platform->app_data_dir) {
		base = g_rvn.platform->app_data_dir();
		if (base) return base;
	}
#if defined(_WIN32)
	base = rvn_env_get("APPDATA");
	if (base) return base;
#elif defined(__EMSCRIPTEN__)
	/* kept in IndexedDB once the application mounted it (Rweb_mount_persistent); in memory otherwise */
	if (rvn_path_is_dir("/persistent")) return rvn_strdup("/persistent");
#elif defined(__APPLE__)
	/* (on iOS, HOME is the sandbox of the application) */
	home = rvn_path_home();
	if (home) {
		result = rvn_path_child(home, "Library/Application Support");
		rvn_free(home);
		return result;
	}
#else
	base = rvn_env_get("XDG_STATE_HOME");
	if (base) return base;
	home = rvn_path_home();
	if (home) {
		result = rvn_path_child(home, ".local/state");
		rvn_free(home);
		return result;
	}
#endif
	home = rvn_path_home();
	if (!home) return NULL;
	result = rvn_path_child(home, ".raven-state");
	rvn_free(home);
	return result;
}

static char* rvn_state_resolve_path(void) {
	char* base;
	char* folder;
	char* path;
	if (g_state.path_override[0]) return rvn_strdup(g_state.path_override);
	/* a run driven by the environment (tests, pictures for documents) neither depends on the layout the
	 * user left nor changes it: it remembers in memory only, unless RAVEN_STATE_DIR says where */
	if (rvn_headless_driven() && !rvn_state_env_set("RAVEN_STATE_DIR")) return NULL;
	base = rvn_state_base_dir();
	if (!base) return NULL;
	folder = rvn_path_child(base, rvn_state_app_id());
	path = rvn_path_child(folder, "state.ini");
	rvn_free(folder);
	rvn_free(base);
	return path;
}

/* Reads the text of the file into the entries. R_FALSE when it is not a state file (damaged); *future for a later version. */
static int rvn_state_parse(const char* data, size_t size, int* future) {
	const char* p = data;
	const char* end = data + size;
	char* section = NULL;
	int version = 0, ok = R_TRUE;
	*future = R_FALSE;
	if (memchr(data, 0, size)) return R_FALSE;
	while (p < end && ok) {
		const char* line = p;
		const char* line_end = memchr(p, '\n', (size_t)(end - p));
		const char* equal;
		if (!line_end) line_end = end;
		p = line_end < end ? line_end + 1 : end;
		while (line < line_end && (*line == ' ' || *line == '\t')) line++;
		while (line_end > line && (line_end[-1] == '\r' || line_end[-1] == ' ' || line_end[-1] == '\t')) line_end--;
		if (line == line_end || *line == ';' || *line == '#') continue;
		if (*line == '[') {
			char* name;
			if (line_end[-1] != ']' || version == 0) {
				ok = R_FALSE;
				break;
			}
			name = rvn_state_unescape(line + 1, (size_t)(line_end - line - 2));
			if (!name || !name[0]) {
				rvn_free(name);
				ok = R_FALSE;
				break;
			}
			rvn_free(section);
			section = name;
			continue;
		}
		equal = memchr(line, '=', (size_t)(line_end - line));
		if (!equal) {
			ok = R_FALSE;
			break;
		}
		{
			const char* name_end = equal;
			const char* value = equal + 1;
			char* name_text;
			char* value_text;
			while (name_end > line && (name_end[-1] == ' ' || name_end[-1] == '\t')) name_end--;
			while (value < line_end && (*value == ' ' || *value == '\t')) value++;
			name_text = rvn_state_unescape(line, (size_t)(name_end - line));
			value_text = rvn_state_unescape(value, (size_t)(line_end - value));
			if (!name_text || !value_text || !name_text[0]) {
				ok = R_FALSE;
			} else if (!section) {
				/* before the sections: only the version, first */
				double number;
				if (version != 0 || strcmp(name_text, "version") != 0 || !rvn_state_parse_number(value_text, &number) ||
					number < 1 || number != (double)(int)number) {
					ok = R_FALSE;
				} else if ((int)number > RVN_STATE_VERSION) {
					*future = R_TRUE;
					ok = R_FALSE;
				} else {
					version = (int)number;
				}
			} else {
				rvn_state_put(section, name_text, value_text);
			}
			rvn_free(name_text);
			rvn_free(value_text);
		}
	}
	rvn_free(section);
	/* a file with a version and nothing else is a state file; a file without one is not */
	if (ok && version == 0) ok = R_FALSE;
	return ok;
}

static void rvn_state_load(void) {
	char* data;
	size_t size = 0;
	int future = R_FALSE;
	uint64_t stamp, file_size = 0;
	if (g_state.loaded) return;
	g_state.loaded = R_TRUE;
	g_state.read_only = R_FALSE;
	g_state.dirty = R_FALSE;
	rvn_free(g_state.path);
	g_state.path = rvn_state_resolve_path();
	if (!g_state.path || !rvn_file_stamp(g_state.path, &stamp, &file_size)) return;
	if (file_size > RVN_STATE_MAX_FILE) {
		data = NULL;
	} else {
		data = rvn_read_file(g_state.path, &size);
		if (!data) return;
		/* an empty file remembers nothing (and is no mistake) */
		if (size == 0 || strspn(data, " \t\r\n") == size) {
			rvn_free(data);
			return;
		}
	}
	if (data && rvn_state_parse(data, size, &future)) {
		rvn_free(data);
		g_state.dirty = R_FALSE;
		return;
	}
	rvn_free(data);
	rvn_state_free_entries();
	g_state.dirty = R_FALSE;
	if (future) {
		/* a later version of Raven wrote it: kept for that version */
		g_state.read_only = R_TRUE;
		rvn_error(R_ERROR_INVALID_FILE_FORMAT, R_SEVERITY_WARNING,
			"remembered windows: %s was written by a later version of Raven; it is ignored and left as it is", g_state.path);
	} else {
		char* aside = (char*)rvn_alloc(strlen(g_state.path) + 9);
		memcpy(aside, g_state.path, strlen(g_state.path));
		memcpy(aside + strlen(g_state.path), ".damaged", 9);
		rvn_error(R_ERROR_INVALID_FILE_FORMAT, R_SEVERITY_WARNING,
			"remembered windows: %s cannot be read; it is moved to %s and the windows start from their defaults", g_state.path, aside);
		rvn_replace_file(g_state.path, aside);
		rvn_free(aside);
	}
}

static int rvn_state_write(void) {
	rvn_text_t text;
	const char* section = NULL;
	char* folder;
	uint32_t i;
	int ok;
	rvn_state_load();
	if (g_state.read_only || !g_state.path) return R_FALSE;
	memset(&text, 0, sizeof(text));
	rvn_text_add(&text, "; The windows and the layout of this application, as they were left (Raven).\n");
	rvn_text_add(&text, "; Deleting this file brings the defaults back.\n");
	rvn_text_add(&text, "version=");
	rvn_state_add_int(&text, RVN_STATE_VERSION);
	rvn_text_add(&text, "\n");
	for (i = 0; i < g_state.count; i++) {
		const rvn_state_entry_t* entry = &g_state.entries[i];
		if (!section || strcmp(section, entry->section) != 0) {
			section = entry->section;
			rvn_text_add(&text, "\n[");
			rvn_state_escape(&text, section, R_TRUE);
			rvn_text_add(&text, "]\n");
		}
		rvn_state_escape(&text, entry->name, R_TRUE);
		rvn_text_add(&text, "=");
		rvn_state_escape(&text, entry->value, R_FALSE);
		rvn_text_add(&text, "\n");
	}
	folder = rvn_path_parent(g_state.path);
	if (folder) rvn_make_dirs(folder);
	rvn_free(folder);
	ok = rvn_write_file_atomic(g_state.path, text.data ? text.data : "", text.length);
	rvn_free(text.data);
	if (!ok) {
		rvn_error(R_ERROR_PLATFORM, R_SEVERITY_WARNING, "remembered windows: cannot write %s", g_state.path);
		return R_FALSE;
	}
	g_state.dirty = R_FALSE;
#if defined(__EMSCRIPTEN__)
	/* into IndexedDB (nothing happens when /persistent is not mounted) */
	if (strncmp(g_state.path, "/persistent/", 12) == 0) Rweb_sync_persistent(NULL, NULL);
#endif
	return R_TRUE;
}

/* ---------------------------------------------------------------------------
 *  Where windows may go
 * ------------------------------------------------------------------------- */

/* 0: no geometry (phones, tablets, browsers), 1: size and maximized only (Wayland), 2: everything. */
static int rvn_state_geometry_mode(void) {
	switch (g_rvn.platform ? g_rvn.platform->system : R_WINDOW_SYSTEM_NONE) {
		case R_WINDOW_SYSTEM_ANDROID:
		case R_WINDOW_SYSTEM_UIKIT:
		case R_WINDOW_SYSTEM_EMSCRIPTEN:
			return 0;
		case R_WINDOW_SYSTEM_WAYLAND:
			return 1;
		case R_WINDOW_SYSTEM_NONE: {
			/* the tests play Wayland with it */
			const char* value = getenv("RAVEN_NULL_NO_POSITIONS");
			return value && value[0] == '1' ? 1 : 2;
		}
		default:
			return 2;
	}
}

static long long rvn_state_overlap(int ax, int ay, int aw, int ah, int bx, int by, int bw, int bh) {
	long long w = (long long)rvn_mini(ax + aw, bx + bw) - rvn_maxi(ax, bx);
	long long h = (long long)rvn_mini(ay + ah, by + bh) - rvn_maxi(ay, by);
	return w > 0 && h > 0 ? w * h : 0;
}

int rvn_window_state_fit(const rvn_pmonitor_t* monitors, int count, const int frame[4], float ui_scale,
	int* x, int* y, float* width, float* height) {
	static const int no_frame[4] = { 0, 0, 0, 0 };
	int i, target = -1;
	long long best = 0;
	if (count <= 0) return -1;
	if (!frame) frame = no_frame;
	if (ui_scale <= 0.0f) ui_scale = 1.0f;
	/* where it is whole on the work area of a monitor, it stays */
	for (i = 0; i < count; i++) {
		const rvn_pmonitor_t* m = &monitors[i];
		float unit = (m->unit > 0.0f ? m->unit : 1.0f) * ui_scale;
		int ow = (int)(*width * unit + 0.5f) + frame[1] + frame[3];
		int oh = (int)(*height * unit + 0.5f) + frame[0] + frame[2];
		int ox = *x - frame[3], oy = *y - frame[0];
		if (ox >= m->work_x && oy >= m->work_y && ox + ow <= m->work_x + m->work_width && oy + oh <= m->work_y + m->work_height) return i;
	}
	/* else the monitor that shows most of it, or the nearest one */
	for (i = 0; i < count; i++) {
		const rvn_pmonitor_t* m = &monitors[i];
		float unit = (m->unit > 0.0f ? m->unit : 1.0f) * ui_scale;
		long long area = rvn_state_overlap(*x - frame[3], *y - frame[0], (int)(*width * unit) + frame[1] + frame[3],
			(int)(*height * unit) + frame[0] + frame[2], m->x, m->y, m->width, m->height);
		if (area > best) {
			best = area;
			target = i;
		}
	}
	if (target < 0) {
		double best_distance = -1.0;
		for (i = 0; i < count; i++) {
			const rvn_pmonitor_t* m = &monitors[i];
			double dx = (double)*x - (m->work_x + m->work_width * 0.5), dy = (double)*y - (m->work_y + m->work_height * 0.5);
			double distance = dx * dx + dy * dy;
			if (best_distance < 0.0 || distance < best_distance) {
				best_distance = distance;
				target = i;
			}
		}
	}
	{
		const rvn_pmonitor_t* m = &monitors[target];
		float unit = (m->unit > 0.0f ? m->unit : 1.0f) * ui_scale;
		int room_w = m->work_width - frame[1] - frame[3], room_h = m->work_height - frame[0] - frame[2];
		int ow, oh, ox, oy;
		/* made smaller when it does not fit */
		if (room_w > 0 && *width * unit > (float)room_w) *width = (float)room_w / unit;
		if (room_h > 0 && *height * unit > (float)room_h) *height = (float)room_h / unit;
		ow = (int)(*width * unit + 0.5f) + frame[1] + frame[3];
		oh = (int)(*height * unit + 0.5f) + frame[0] + frame[2];
		ox = rvn_clampi(*x - frame[3], m->work_x, rvn_maxi(m->work_x, m->work_x + m->work_width - ow));
		oy = rvn_clampi(*y - frame[0], m->work_y, rvn_maxi(m->work_y, m->work_y + m->work_height - oh));
		*x = ox + frame[3];
		*y = oy + frame[0];
	}
	return target;
}

/* ---------------------------------------------------------------------------
 *  A window: geometry
 * ------------------------------------------------------------------------- */

static void rvn_state_section(char* out, size_t size, const char* kind, const char* key) {
	snprintf(out, size, "%s %s", kind, key);
}

static void rvn_state_put_number(const char* section, const char* name, double value) {
	rvn_text_t text;
	memset(&text, 0, sizeof(text));
	rvn_state_add_float(&text, value);
	rvn_state_put(section, name, text.data);
	rvn_free(text.data);
}

static int rvn_state_get_number(const char* section, const char* name, double* value) {
	return rvn_state_parse_number(rvn_state_find(section, name), value);
}

static float rvn_state_platform_scale(rvn_window_t* window) {
	float scale = g_rvn.platform->window_get_scale(window->platform) * g_rvn.ui_scale;
	return scale > 0.0f ? scale : 1.0f;
}

static void rvn_state_live_rect(rvn_window_t* window, int rect[4]) {
	g_rvn.platform->window_get_position(window->platform, &rect[0], &rect[1]);
	g_rvn.platform->window_get_size(window->platform, &rect[2], &rect[3]);
}

/* A size seen while the window is normal; the one before it becomes the normal size once it has lasted. */
static void rvn_state_sample(rvn_window_t* window) {
	rvn_window_memory_t* memory = window->memory;
	double now;
	if (!memory || window->state != RVN_PWINDOW_NORMAL || !window->visible) return;
	if (g_rvn.platform->window_get_state(window->platform) != RVN_PWINDOW_NORMAL) return;
	now = rvn_clock_seconds();
	if (memory->has_recent && now - memory->recent_time >= RVN_STATE_SETTLE) {
		memcpy(memory->normal, memory->recent, sizeof(memory->normal));
		memory->has_normal = R_TRUE;
	}
	rvn_state_live_rect(window, memory->recent);
	memory->recent_time = now;
	memory->has_recent = R_TRUE;
}

static void rvn_state_capture_geometry(rvn_window_t* window, const char* key) {
	rvn_window_memory_t* memory = window->memory;
	char section[300];
	int mode = rvn_state_geometry_mode(), rect[4] = { 0, 0, 0, 0 }, have_rect = R_FALSE, maximized;
	rvn_pwindow_state_t state;
	float scale;
	if (mode == 0 || !window->visible || (window->window_flags & R_WINDOW_SPLASH_SCREEN)) return;
	rvn_state_section(section, sizeof(section), "window", key);
	state = g_rvn.platform->window_get_state(window->platform);
	maximized = state == RVN_PWINDOW_MAXIMIZED || (state == RVN_PWINDOW_MINIMIZED && memory->was_maximized);
	if (state == RVN_PWINDOW_NORMAL) {
		rvn_state_live_rect(window, rect);
		memcpy(memory->normal, rect, sizeof(rect));
		memory->has_normal = have_rect = R_TRUE;
	} else if (g_rvn.platform->window_get_normal_rect &&
		g_rvn.platform->window_get_normal_rect(window->platform, &rect[0], &rect[1], &rect[2], &rect[3])) {
		have_rect = R_TRUE;
	} else if (memory->has_normal) {
		memcpy(rect, memory->normal, sizeof(rect));
		have_rect = R_TRUE;
	} else if (memory->has_recent) {
		memcpy(rect, memory->recent, sizeof(rect));
		have_rect = R_TRUE;
	}
	scale = rvn_state_platform_scale(window);
	if (have_rect && rect[2] > 0 && rect[3] > 0) {
		if (mode == 2) {
			rvn_state_put_number(section, "x", rect[0]);
			rvn_state_put_number(section, "y", rect[1]);
		}
		rvn_state_put_number(section, "width", (double)((int)((float)rect[2] / scale + 0.5f)));
		rvn_state_put_number(section, "height", (double)((int)((float)rect[3] / scale + 0.5f)));
	}
	rvn_state_put_number(section, "maximized", maximized ? 1 : 0);
	rvn_state_put_number(section, "scale", g_rvn.platform->window_get_scale(window->platform));
	if (mode == 2 && have_rect && g_rvn.platform->monitors) {
		/* the work area it was on, for whoever reads the file */
		rvn_pmonitor_t monitors[RVN_STATE_MAX_MONITORS];
		int count = g_rvn.platform->monitors(monitors, RVN_STATE_MAX_MONITORS), i;
		for (i = 0; i < count && i < RVN_STATE_MAX_MONITORS; i++) {
			const rvn_pmonitor_t* m = &monitors[i];
			if (rect[0] >= m->x && rect[1] >= m->y && rect[0] < m->x + m->width && rect[1] < m->y + m->height) {
				rvn_text_t text;
				memset(&text, 0, sizeof(text));
				rvn_state_add_int(&text, m->work_x);
				rvn_text_add(&text, " ");
				rvn_state_add_int(&text, m->work_y);
				rvn_text_add(&text, " ");
				rvn_state_add_int(&text, m->work_width);
				rvn_text_add(&text, " ");
				rvn_state_add_int(&text, m->work_height);
				rvn_state_put(section, "monitor", text.data);
				rvn_free(text.data);
				break;
			}
		}
	}
}

static int rvn_state_restore_geometry(rvn_window_t* window, const char* key) {
	char section[300];
	int mode = rvn_state_geometry_mode();
	double x = 0, y = 0, width = 0, height = 0, maximized = 0;
	int has_position, has_size;
	if (mode == 0 || (window->window_flags & R_WINDOW_SPLASH_SCREEN)) return R_FALSE;
	rvn_state_section(section, sizeof(section), "window", key);
	has_position = mode == 2 && rvn_state_get_number(section, "x", &x) && rvn_state_get_number(section, "y", &y);
	has_size = rvn_state_get_number(section, "width", &width) && rvn_state_get_number(section, "height", &height) &&
		width >= 1 && height >= 1 && width < 100000 && height < 100000;
	if (!rvn_state_get_number(section, "maximized", &maximized) && !has_position && !has_size) return R_FALSE;
	if (window->window_flags & R_WINDOW_NO_RESIZE) has_size = R_FALSE;
	if (has_position && g_rvn.platform->monitors) {
		rvn_pmonitor_t monitors[RVN_STATE_MAX_MONITORS];
		int count = g_rvn.platform->monitors(monitors, RVN_STATE_MAX_MONITORS);
		int frame[4] = { 0, 0, 0, 0 };
		int px = (int)x, py = (int)y;
		float fw, fh;
		if (!has_size) {
			int w_px, h_px;
			g_rvn.platform->window_get_size(window->platform, &w_px, &h_px);
			width = (float)w_px / window->scale;
			height = (float)h_px / window->scale;
		}
		fw = (float)width;
		fh = (float)height;
		if (g_rvn.platform->window_get_frame) g_rvn.platform->window_get_frame(window->platform, frame);
		if (rvn_window_state_fit(monitors, rvn_mini(count, RVN_STATE_MAX_MONITORS), frame, g_rvn.ui_scale, &px, &py, &fw, &fh) >= 0) {
			/* placed first: on another monitor the window may take its scale */
			g_rvn.platform->window_set_position(window->platform, px, py);
			if (fw != (float)width || fh != (float)height) has_size = R_TRUE;
			width = fw;
			height = fh;
			x = px;
			y = py;
		} else {
			has_position = R_FALSE;
		}
	} else {
		has_position = R_FALSE;
	}
	if (has_size) {
		float scale = rvn_state_platform_scale(window);
		g_rvn.platform->window_set_size(window->platform, rvn_maxi((int)((float)width * scale + 0.5f), 1),
			rvn_maxi((int)((float)height * scale + 0.5f), 1));
	}
	if (window->memory) {
		/* what it goes back to from maximized, even where the window system does not tell */
		rvn_state_live_rect(window, window->memory->normal);
		if (has_position) {
			window->memory->normal[0] = (int)x;
			window->memory->normal[1] = (int)y;
		}
		window->memory->has_normal = R_TRUE;
		window->memory->was_maximized = maximized != 0;
	}
	if (!(window->window_flags & R_WINDOW_NO_RESIZE)) {
		rvn_pwindow_state_t state = g_rvn.platform->window_get_state(window->platform);
		if (maximized != 0 && state != RVN_PWINDOW_MAXIMIZED) g_rvn.platform->window_set_state(window->platform, RVN_PWINDOW_MAXIMIZED);
		/* (left normal: also a window created maximized, Maximized="true", which may not be yet) */
		else if (maximized == 0 && (state == RVN_PWINDOW_MAXIMIZED || (window->window_flags & R_WINDOW_MAXIMIZED))) {
			g_rvn.platform->window_set_state(window->platform, RVN_PWINDOW_NORMAL);
		}
	}
	return R_TRUE;
}

/* ---------------------------------------------------------------------------
 *  A window: its widgets
 * ------------------------------------------------------------------------- */

static int rvn_state_kind(const rvn_widget_t* widget) {
	switch (widget->cls->type) {
		case R_WIDGET_SPLITTER:
		case R_WIDGET_TAB_VIEW:
		case R_WIDGET_SWITCHER:
		case R_WIDGET_TABLE:
		case R_WIDGET_TREE_VIEW:
		case R_WIDGET_EXPANDER:
		case R_WIDGET_DOCK_AREA:
			return widget->remember != 2;
		case R_WIDGET_SCROLL_BOX:
			return widget->remember == 1;
		default:
			return R_FALSE;
	}
}

/* "a%2Fb": the texts of the items of a tree, joined by '/'. */
static void rvn_state_add_path_part(rvn_text_t* text, const char* part) {
	static const char hex[] = "0123456789ABCDEF";
	for (; part && *part; part++) {
		unsigned char c = (unsigned char)*part;
		if (c == '/' || c == '%' || c == '\n' || c == '\r') {
			char out[3] = { '%', hex[c >> 4], hex[c & 15] };
			rvn_text_append(text, out, 3);
		} else {
			rvn_text_append(text, part, 1);
		}
	}
}

static void rvn_state_tree_path(rvn_text_t* text, Rid item) {
	Rid parent = Rtree_item_get_parent(item);
	if (parent != R_INVALID_ID) {
		rvn_state_tree_path(text, parent);
		rvn_text_append(text, "/", 1);
	}
	rvn_state_add_path_part(text, Rtree_item_get_text(item));
}

static void rvn_state_tree_collect(rvn_text_t* out, Rid item, int depth) {
	int i, count = Rtree_item_get_child_count(item);
	if (depth > 64) return;
	if (count > 0 && Rtree_item_is_expanded(item)) {
		rvn_text_add(out, "\n+");
		rvn_state_tree_path(out, item);
	}
	for (i = 0; i < count; i++) rvn_state_tree_collect(out, Rtree_item_get_child(item, i), depth + 1);
}

/* What a widget remembers, as a text ("splitter 250000 750000"), or NULL. rvn_alloc'ed. */
static char* rvn_state_capture_widget(rvn_widget_t* widget) {
	rvn_text_t text;
	Rid id = widget->id;
	uint32_t i;
	memset(&text, 0, sizeof(text));
	switch (widget->cls->type) {
		case R_WIDGET_SPLITTER: {
			double total = 0.0;
			if (widget->child_count < 2) break;
			for (i = 0; i < widget->child_count; i++) total += rvn_maxf(widget->children[i]->slot.fill, 0.0f);
			if (total <= 0.0) break;
			rvn_text_add(&text, "splitter");
			/* parts of a million: the fills only count relative to each other */
			for (i = 0; i < widget->child_count; i++) {
				rvn_text_add(&text, " ");
				rvn_state_add_int(&text, (long long)((double)rvn_maxf(widget->children[i]->slot.fill, 0.0f) / total * 1000000.0 + 0.5));
			}
			break;
		}
		case R_WIDGET_TAB_VIEW: {
			int active = Rtab_view_get_active(id);
			rvn_widget_t* content = active >= 0 ? rvn_widget_get(Rtab_view_get_tab(id, active)) : NULL;
			if (active < 0) break;
			rvn_text_add(&text, "tab ");
			rvn_state_add_int(&text, active);
			if (content && content->slot.title) {
				rvn_text_add(&text, " ");
				rvn_text_add(&text, content->slot.title);
			}
			break;
		}
		case R_WIDGET_SWITCHER:
			rvn_text_add(&text, "switcher ");
			rvn_state_add_int(&text, Rswitcher_get_index(id));
			break;
		case R_WIDGET_TABLE: {
			int count = Rtable_get_column_count(id), column;
			if (count <= 0) break;
			rvn_text_add(&text, "table ");
			rvn_state_add_int(&text, Rtable_get_sort_column(id));
			rvn_text_add(&text, Rtable_is_sort_descending(id) ? " 1" : " 0");
			for (column = 0; column < count; column++) {
				rvn_text_add(&text, " ");
				rvn_state_add_float(&text, rvn_table_column_wanted_width(widget, column));
			}
			break;
		}
		case R_WIDGET_TREE_VIEW: {
			int count = Rtree_view_get_item_count(id), index;
			Rid selected = Rtree_view_get_selected_item(id);
			rvn_text_add(&text, "tree");
			if (selected != R_INVALID_ID) {
				rvn_text_add(&text, "\n=");
				rvn_state_tree_path(&text, selected);
			}
			for (index = 0; index < count; index++) rvn_state_tree_collect(&text, Rtree_view_get_item(id, index), 0);
			break;
		}
		case R_WIDGET_EXPANDER:
			rvn_text_add(&text, Rexpander_is_expanded(id) ? "expander 1" : "expander 0");
			break;
		case R_WIDGET_DOCK_AREA: {
			const char* layout = Rdock_area_save_layout(id);
			if (!layout || !layout[0]) break;
			rvn_text_add(&text, "dock ");
			rvn_text_add(&text, layout);
			break;
		}
		case R_WIDGET_SCROLL_BOX: {
			float x = 0.0f, y = 0.0f;
			Rscroll_box_get_offset(id, &x, &y);
			rvn_text_add(&text, "scroll ");
			rvn_state_add_float(&text, x);
			rvn_text_add(&text, " ");
			rvn_state_add_float(&text, y);
			break;
		}
		default:
			break;
	}
	return text.data;
}

/* The item of a tree at a path of texts, or R_INVALID_ID. */
static Rid rvn_state_tree_find(Rid tree, const char* path, size_t length) {
	Rid parent = R_INVALID_ID;
	size_t start = 0;
	while (start <= length) {
		size_t end = start;
		rvn_text_t part;
		int i, count;
		Rid found = R_INVALID_ID;
		while (end < length && path[end] != '/') end++;
		memset(&part, 0, sizeof(part));
		{
			size_t k;
			for (k = start; k < end; k++) {
				if (path[k] == '%' && k + 2 < end && rvn_state_hex(path[k + 1]) >= 0 && rvn_state_hex(path[k + 2]) >= 0) {
					char c = (char)(rvn_state_hex(path[k + 1]) * 16 + rvn_state_hex(path[k + 2]));
					rvn_text_append(&part, &c, 1);
					k += 2;
				} else {
					rvn_text_append(&part, path + k, 1);
				}
			}
		}
		count = parent == R_INVALID_ID ? Rtree_view_get_item_count(tree) : Rtree_item_get_child_count(parent);
		for (i = 0; i < count; i++) {
			Rid item = parent == R_INVALID_ID ? Rtree_view_get_item(tree, i) : Rtree_item_get_child(parent, i);
			const char* item_text = Rtree_item_get_text(item);
			if (strcmp(item_text ? item_text : "", part.data ? part.data : "") == 0) {
				found = item;
				break;
			}
		}
		rvn_free(part.data);
		if (found == R_INVALID_ID) return R_INVALID_ID;
		parent = found;
		if (end >= length) break;
		start = end + 1;
	}
	return parent;
}

static void rvn_state_tree_collapse(Rid item, int depth) {
	int i, count = Rtree_item_get_child_count(item);
	if (depth > 64) return;
	if (count > 0 && Rtree_item_is_expanded(item)) Rtree_item_set_expanded(item, R_FALSE);
	for (i = 0; i < count; i++) rvn_state_tree_collapse(Rtree_item_get_child(item, i), depth + 1);
}

static void rvn_state_apply_widget(rvn_widget_t* widget, const char* value) {
	Rid id = widget->id;
	const char* p;
	switch (widget->cls->type) {
		case R_WIDGET_SPLITTER: {
			int parts[64], count = 0, i;
			if (strncmp(value, "splitter ", 9) != 0) return;
			p = value + 9;
			while (count < 64 && rvn_state_read_int(&p, &parts[count])) count++;
			if (*rvn_state_skip_spaces(p) || count != (int)widget->child_count) return;
			for (i = 0; i < count; i++) {
				if (parts[i] <= 0 || parts[i] > 1000000) return;
			}
			for (i = 0; i < count; i++) Rslot_set_fill(widget->children[i]->id, (float)parts[i] / 1000000.0f);
			break;
		}
		case R_WIDGET_TAB_VIEW: {
			int index, count = Rtab_view_get_tab_count(id), i;
			if (strncmp(value, "tab ", 4) != 0) return;
			p = value + 4;
			if (!rvn_state_read_int(&p, &index)) return;
			if (*p == ' ') {
				/* the tab of that title, wherever it went; else the same place */
				const char* title = p + 1;
				for (i = 0; i < count; i++) {
					rvn_widget_t* content = rvn_widget_get(Rtab_view_get_tab(id, i));
					if (content && content->slot.title && strcmp(content->slot.title, title) == 0) {
						index = i;
						break;
					}
				}
			}
			if (index >= 0 && index < count) Rtab_view_set_active(id, index);
			break;
		}
		case R_WIDGET_SWITCHER: {
			int index;
			if (strncmp(value, "switcher ", 9) != 0) return;
			p = value + 9;
			if (rvn_state_read_int(&p, &index) && index >= 0 && index < (int)widget->child_count) Rswitcher_set_index(id, index);
			break;
		}
		case R_WIDGET_TABLE: {
			int sort, descending, count = Rtable_get_column_count(id), column = 0;
			double width;
			if (strncmp(value, "table ", 6) != 0) return;
			p = value + 6;
			if (!rvn_state_read_int(&p, &sort) || !rvn_state_read_int(&p, &descending)) return;
			while (column < count && rvn_state_read_number(&p, &width)) {
				if (width >= 1.0 && width < 100000.0) Rtable_set_column_width(id, column, (float)width);
				column++;
			}
			if (sort >= 0 && sort < count && (sort != Rtable_get_sort_column(id) || (descending != 0) != (Rtable_is_sort_descending(id) != 0))) {
				Rtable_sort(id, sort, descending != 0);
			}
			break;
		}
		case R_WIDGET_TREE_VIEW: {
			int i, count = Rtree_view_get_item_count(id);
			if (strncmp(value, "tree", 4) != 0 || (value[4] && value[4] != '\n')) return;
			/* open exactly the nodes that were open */
			for (i = 0; i < count; i++) rvn_state_tree_collapse(Rtree_view_get_item(id, i), 0);
			p = value + 4;
			while (*p == '\n') {
				const char* line = p + 1;
				const char* end = strchr(line, '\n');
				size_t length;
				Rid item;
				if (!end) end = line + strlen(line);
				length = (size_t)(end - line);
				if (length > 1) {
					item = rvn_state_tree_find(id, line + 1, length - 1);
					if (item != R_INVALID_ID && line[0] == '+') Rtree_item_set_expanded(item, R_TRUE);
					else if (item != R_INVALID_ID && line[0] == '=') Rtree_view_set_selected_item(id, item);
				}
				p = end;
			}
			break;
		}
		case R_WIDGET_EXPANDER:
			if (strcmp(value, "expander 1") == 0) Rexpander_set_expanded(id, R_TRUE);
			else if (strcmp(value, "expander 0") == 0) Rexpander_set_expanded(id, R_FALSE);
			break;
		case R_WIDGET_DOCK_AREA:
			if (strncmp(value, "dock ", 5) == 0) Rdock_area_load_layout(id, value + 5);
			break;
		case R_WIDGET_SCROLL_BOX: {
			double x, y;
			if (strncmp(value, "scroll ", 7) != 0) return;
			p = value + 7;
			if (rvn_state_read_number(&p, &x) && rvn_state_read_number(&p, &y)) Rscroll_box_set_offset(id, (float)x, (float)y);
			break;
		}
		default:
			break;
	}
}

typedef struct rvn_state_walk_t {
	const char* section;
	int save;
	int applied;
	/* the paths seen in this walk: a second widget of the same path is left out */
	char** seen;
	uint32_t seen_count, seen_cap;
} rvn_state_walk_t;

static int rvn_state_seen(rvn_state_walk_t* walk, const char* path) {
	uint32_t i;
	for (i = 0; i < walk->seen_count; i++) {
		if (strcmp(walk->seen[i], path) == 0) return R_TRUE;
	}
	RVN_ARRAY_RESERVE(walk->seen, walk->seen_cap, walk->seen_count + 1);
	walk->seen[walk->seen_count++] = rvn_strdup(path);
	return R_FALSE;
}

static void rvn_state_walk(rvn_state_walk_t* walk, rvn_widget_t* widget, rvn_text_t* path, int depth) {
	size_t length = path->length;
	uint32_t i;
	if (!widget || widget->remember == 2 || depth > 256) return;
	if (widget->name && widget->name[0] && !(widget->flags & RVN_WF_INTERNAL)) {
		if (path->length) rvn_text_append(path, "/", 1);
		rvn_text_add(path, widget->name);
		if (rvn_state_kind(widget) && !rvn_state_seen(walk, path->data)) {
			if (walk->save) {
				char* value = rvn_state_capture_widget(widget);
				if (value) rvn_state_put(walk->section, path->data, value);
				rvn_free(value);
			} else {
				const char* value = rvn_state_find(walk->section, path->data);
				if (value) {
					rvn_state_apply_widget(widget, value);
					walk->applied++;
				}
			}
		}
	}
	/* (what the widget did may have changed its children: count again each time) */
	for (i = 0; i < widget->child_count; i++) rvn_state_walk(walk, widget->children[i], path, depth + 1);
	path->length = length;
	if (path->data) path->data[length] = 0;
}

static int rvn_state_widgets(rvn_window_t* window, const char* key, int save) {
	rvn_state_walk_t walk;
	rvn_text_t path;
	char section[300];
	uint32_t i;
	rvn_state_section(section, sizeof(section), "widgets", key);
	memset(&walk, 0, sizeof(walk));
	memset(&path, 0, sizeof(path));
	walk.section = section;
	walk.save = save;
	if (window->root) rvn_state_walk(&walk, window->root, &path, 0);
	if (window->island) rvn_state_walk(&walk, window->island, &path, 0);
	for (i = 0; i < walk.seen_count; i++) rvn_free(walk.seen[i]);
	rvn_free(walk.seen);
	rvn_free(path.data);
	return walk.applied;
}

/* ---------------------------------------------------------------------------
 *  Saving as things change
 * ------------------------------------------------------------------------- */

static void rvn_state_capture(rvn_window_t* window) {
	if (!window->memory || window->dead) return;
	rvn_state_capture_geometry(window, window->memory->key);
	rvn_state_widgets(window, window->memory->key, R_TRUE);
}

static void rvn_state_timer_fired(Rid timer, void* user) {
	uint32_t i;
	RVN_UNUSED(timer);
	RVN_UNUSED(user);
	g_state.timer = R_INVALID_ID;
	for (i = 0; i < g_rvn.windows.used; i++) {
		rvn_window_t* window = (rvn_window_t*)rvn_pool_at(&g_rvn.windows, i);
		if (window && !window->dead && window->memory) rvn_state_capture(window);
	}
	if (g_state.dirty) rvn_state_write();
}

static double rvn_state_delay(void) {
	return g_state.delay_set ? g_state.delay : 1.0;
}

void rvn_window_memory_touch(rvn_window_t* window) {
	if (!window || !window->memory || window->dead || !g_rvn.initialized) return;
	if (g_state.timer != R_INVALID_ID && Rtimer_is_valid(g_state.timer)) Rtimer_destroy(g_state.timer);
	g_state.timer = Rtimer_create(rvn_state_delay(), R_FALSE, rvn_state_timer_fired, NULL);
}

void rvn_window_memory_resized(rvn_window_t* window) {
	if (!window->memory) return;
	rvn_state_sample(window);
	rvn_window_memory_touch(window);
}

void rvn_window_memory_state(rvn_window_t* window, rvn_pwindow_state_t previous, rvn_pwindow_state_t state) {
	rvn_window_memory_t* memory = window->memory;
	if (!memory) return;
	if (previous == RVN_PWINDOW_NORMAL && state != RVN_PWINDOW_NORMAL && memory->has_recent) {
		/* a size taken just now was the window maximizing (or minimizing): the one before it is the normal one */
		if (rvn_clock_seconds() - memory->recent_time >= RVN_STATE_SETTLE || !memory->has_normal) {
			memcpy(memory->normal, memory->recent, sizeof(memory->normal));
			memory->has_normal = R_TRUE;
		}
		memory->has_recent = R_FALSE;
	}
	if (state != RVN_PWINDOW_MINIMIZED) memory->was_maximized = state == RVN_PWINDOW_MAXIMIZED;
	rvn_window_memory_touch(window);
}

int rvn_window_memory_update(rvn_window_t* window) {
	rvn_window_memory_t* memory = window->memory;
	if (!memory || !memory->restore_widgets || !window->root) return R_FALSE;
	memory->restore_widgets = R_FALSE;
	rvn_state_load();
	return rvn_state_widgets(window, memory->key, R_FALSE) > 0;
}

void rvn_window_memory_closing(rvn_window_t* window) {
	if (!window->memory) return;
	rvn_state_capture(window);
	if (g_state.dirty) rvn_state_write();
}

void rvn_window_memory_free(rvn_window_t* window) {
	if (!window->memory) return;
	rvn_free(window->memory->key);
	rvn_free(window->memory);
	window->memory = NULL;
}

void rvn_window_state_shutdown(void) {
	if (g_state.timer != R_INVALID_ID && Rtimer_is_valid(g_state.timer)) Rtimer_destroy(g_state.timer);
	g_state.timer = R_INVALID_ID;
	if (g_state.loaded && g_state.dirty) rvn_state_write();
	rvn_state_free_entries();
	rvn_free(g_state.path);
	g_state.path = NULL;
	g_state.loaded = R_FALSE;
	g_state.dirty = R_FALSE;
	g_state.read_only = R_FALSE;
}

/* ---------------------------------------------------------------------------
 *  Public API
 * ------------------------------------------------------------------------- */

void Rapp_set_id(const char* id) {
	size_t length = id ? strlen(id) : 0;
	if (length >= sizeof(g_state.app_id)) length = sizeof(g_state.app_id) - 1;
	memcpy(g_state.app_id, id ? id : "", length);
	g_state.app_id[length] = 0;
	/* the file follows the id: read again when next needed (what changed is written to the old one first) */
	if (g_state.loaded && !g_state.path_override[0]) {
		if (g_state.dirty) rvn_state_write();
		rvn_state_free_entries();
		g_state.loaded = R_FALSE;
	}
}

const char* Rapp_get_id(void) {
	return rvn_state_app_id();
}

void Rwindow_set_remember(Rid id, const char* key) {
	RVN_WINDOW_VOID(window, id);
	if (!key || !key[0]) {
		if (window->memory) rvn_state_capture(window);
		rvn_window_memory_free(window);
		return;
	}
	if (window->memory && strcmp(window->memory->key, key) == 0) return;
	if (window->memory) rvn_state_capture(window);
	rvn_window_memory_free(window);
	rvn_state_load();
	window->memory = (rvn_window_memory_t*)rvn_calloc(sizeof(rvn_window_memory_t));
	window->memory->key = rvn_strdup(key);
	window->memory->was_maximized = window->state == RVN_PWINDOW_MAXIMIZED;
	if (window->state == RVN_PWINDOW_NORMAL) {
		/* what it goes back to from maximized, until it is seen otherwise */
		rvn_state_live_rect(window, window->memory->normal);
		window->memory->has_normal = R_TRUE;
	}
	rvn_state_restore_geometry(window, key);
	window->memory->restore_widgets = R_TRUE;
	window->needs_layout = R_TRUE;
	window->needs_paint = R_TRUE;
}

const char* Rwindow_get_remember(Rid id) {
	RVN_WINDOW(window, id, NULL);
	return window->memory ? window->memory->key : NULL;
}

int Rwindow_save_state(Rid id) {
	RVN_WINDOW(window, id, R_FALSE);
	if (!window->memory) return R_FALSE;
	rvn_state_load();
	rvn_state_capture(window);
	return g_state.dirty ? rvn_state_write() : !g_state.read_only;
}

int Rwindow_restore_state(Rid id) {
	int found;
	RVN_WINDOW(window, id, R_FALSE);
	if (!window->memory) return R_FALSE;
	rvn_state_load();
	found = rvn_state_restore_geometry(window, window->memory->key);
	window->memory->restore_widgets = R_FALSE;
	if (rvn_state_widgets(window, window->memory->key, R_FALSE) > 0) found = R_TRUE;
	window->needs_layout = R_TRUE;
	window->needs_paint = R_TRUE;
	return found;
}

void Rwidget_set_remember(Rid id, RRemember mode) {
	RVN_WIDGET_VOID(widget, id, 0);
	switch (mode) {
		case R_REMEMBER_DEFAULT: widget->remember = 0; break;
		case R_REMEMBER_ALWAYS: widget->remember = 1; break;
		case R_REMEMBER_NEVER: widget->remember = 2; break;
		default: rvn_error(R_ERROR_INVALID_ENUM, R_SEVERITY_ERROR, "Rwidget_set_remember: invalid mode 0x%x", (unsigned)mode); break;
	}
}

RRemember Rwidget_get_remember(Rid id) {
	RVN_WIDGET(widget, id, 0, R_REMEMBER_DEFAULT);
	return widget->remember == 1 ? R_REMEMBER_ALWAYS : (widget->remember == 2 ? R_REMEMBER_NEVER : R_REMEMBER_DEFAULT);
}

void Rstate_set_string(const char* key, const char* value) {
	RVN_API_GUARD_VOID();
	if (!key || !key[0]) {
		rvn_error(R_ERROR_INVALID_VALUE, R_SEVERITY_ERROR, "Rstate_set_string: the key is empty");
		return;
	}
	rvn_state_load();
	rvn_state_put("app", key, value);
	if (g_state.dirty && g_state.timer == R_INVALID_ID) g_state.timer = Rtimer_create(rvn_state_delay(), R_FALSE, rvn_state_timer_fired, NULL);
}

const char* Rstate_get_string(const char* key, const char* fallback) {
	const char* value;
	RVN_API_GUARD(fallback);
	if (!key) return fallback;
	rvn_state_load();
	value = rvn_state_find("app", key);
	return value ? value : fallback;
}

void Rstate_clear(void) {
	uint32_t i;
	RVN_API_GUARD_VOID();
	rvn_state_load();
	if (g_state.count) g_state.dirty = R_TRUE;
	rvn_state_free_entries();
	/* the windows open now are not saved over it until they change again */
	for (i = 0; i < g_rvn.windows.used; i++) {
		rvn_window_t* window = (rvn_window_t*)rvn_pool_at(&g_rvn.windows, i);
		if (window && window->memory) window->memory->restore_widgets = R_FALSE;
	}
}

int Rstate_save(void) {
	RVN_API_GUARD(R_FALSE);
	rvn_state_load();
	if (!g_state.dirty) return !g_state.read_only && g_state.path != NULL;
	return rvn_state_write();
}

void Rstate_set_path(const char* path) {
	size_t length = path ? strlen(path) : 0;
	if (length >= sizeof(g_state.path_override)) {
		rvn_error(R_ERROR_INVALID_VALUE, R_SEVERITY_ERROR, "Rstate_set_path: the path is too long");
		return;
	}
	if (g_state.loaded) {
		if (g_state.dirty) rvn_state_write();
		rvn_state_free_entries();
		g_state.loaded = R_FALSE;
	}
	memcpy(g_state.path_override, path ? path : "", length);
	g_state.path_override[length] = 0;
}

const char* Rstate_get_path(void) {
	if (g_state.loaded && g_state.path) return g_state.path;
	rvn_free(g_state.path);
	g_state.path = rvn_state_resolve_path();
	return g_state.path ? g_state.path : "";
}

void Rstate_set_save_delay(double seconds) {
	g_state.delay = seconds >= 0.0 && seconds < 3600.0 ? seconds : 1.0;
	g_state.delay_set = R_TRUE;
}
