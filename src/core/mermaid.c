/**
 * Raven - core/mermaid.c
 * Mermaid diagrams: the text read into a model (see core/mermaid.h), the
 * scene that the layouts fill, its summary for screen readers, and the scene
 * written as SVG.
 *
 * The text is read line by line (a flowchart also splits its lines at the
 * semicolons outside of texts). Each kind of diagram has its own small
 * reader; they share the names of the nodes (a table of hashes), the
 * styles (style, classDef, class, :::), the comments, the directives and
 * the accessible title and description. The first error stops the reading:
 * its line and the reason are kept, and the scene then shows them.
 */

#include "mermaid.h"

#include <ctype.h>

/* ---------------------------------------------------------------------------
 *  Small texts
 * ------------------------------------------------------------------------- */

static int rvn_mm_space(char c) {
	return c == ' ' || c == '\t' || c == '\r' || c == '\n' || c == '\f' || c == '\v';
}

static int rvn_mm_alnum(char c) {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9');
}

/* A character of a name: letters, digits, '_', and every byte of a character that is not ASCII. */
static int rvn_mm_id_char(char c) {
	return rvn_mm_alnum(c) || c == '_' || (unsigned char)c >= 0x80u;
}

static const char* rvn_mm_skip(const char* p, const char* end) {
	while (p < end && rvn_mm_space(*p)) p++;
	return p;
}

static void rvn_mm_trim(const char** start, const char** end) {
	while (*start < *end && rvn_mm_space(**start)) (*start)++;
	while (*end > *start && rvn_mm_space((*end)[-1])) (*end)--;
}

/* The word at p, compared without case, followed by a space or the end. */
static int rvn_mm_word(const char* p, const char* end, const char* word) {
	size_t n = strlen(word);
	if ((size_t)(end - p) < n || rvn_strnicmp(p, word, n) != 0) return R_FALSE;
	return p + n == end || rvn_mm_space(p[n]);
}

static int rvn_mm_starts(const char* p, const char* end, const char* prefix) {
	size_t n = strlen(prefix);
	return (size_t)(end - p) >= n && memcmp(p, prefix, n) == 0;
}

static const char* rvn_mm_find(const char* p, const char* end, const char* needle) {
	size_t n = strlen(needle);
	while ((size_t)(end - p) >= n) {
		if (memcmp(p, needle, n) == 0) return p;
		p++;
	}
	return NULL;
}

/*
 * A label as it is shown: the quotes around it removed, <br> as a line
 * break, the entities of Mermaid (#quot; #35;) and of HTML (&amp;) read,
 * the backquotes of a Markdown string dropped. At most RVN_MM_MAX_LABEL bytes.
 */
static char* rvn_mm_label(const char* start, const char* end) {
	rvn_text_t out = { NULL, 0, 0 };
	const char* p;
	rvn_mm_trim(&start, &end);
	if (end - start >= 2 && *start == '"' && end[-1] == '"') {
		start++;
		end--;
	}
	if (end - start >= 2 && *start == '`' && end[-1] == '`') {
		start++;
		end--;
	}
	for (p = start; p < end && out.length < RVN_MM_MAX_LABEL;) {
		if (*p == '<' && (rvn_mm_starts(p, end, "<br>") || rvn_mm_starts(p, end, "<br/>") || rvn_mm_starts(p, end, "<br />") ||
			rvn_mm_starts(p, end, "<BR>"))) {
			while (p < end && *p != '>') p++;
			p++;
			rvn_text_append(&out, "\n", 1);
			continue;
		}
		if (*p == '\\' && p + 1 < end && p[1] == 'n') {
			rvn_text_append(&out, "\n", 1);
			p += 2;
			continue;
		}
		if ((*p == '#' || *p == '&') && p + 2 < end) {
			const char* semi = p + 1;
			while (semi < end && semi - p < 12 && *semi != ';') semi++;
			if (semi < end && *semi == ';') {
				char name[12];
				size_t n = (size_t)(semi - p - 1);
				const char* replace = NULL;
				char utf8[4];
				memcpy(name, p + 1, n);
				name[n] = '\0';
				if (strcmp(name, "quot") == 0) replace = "\"";
				else if (strcmp(name, "amp") == 0) replace = "&";
				else if (strcmp(name, "lt") == 0) replace = "<";
				else if (strcmp(name, "gt") == 0) replace = ">";
				else if (strcmp(name, "nbsp") == 0) replace = " ";
				else if (strcmp(name, "apos") == 0) replace = "'";
				else if (n > 0 && (isdigit((unsigned char)name[0]) || (name[0] == '#' && n > 1))) {
					long code = name[0] == '#' ? strtol(name + 1, NULL, 10) : strtol(name, NULL, 10);
					if (code > 0 && code <= 0x10FFFF) {
						int k = rvn_utf8_encode((uint32_t)code, utf8);
						rvn_text_append(&out, utf8, (size_t)k);
						p = semi + 1;
						continue;
					}
				}
				if (replace) {
					rvn_text_add(&out, replace);
					p = semi + 1;
					continue;
				}
			}
		}
		rvn_text_append(&out, p, 1);
		p++;
	}
	if (!out.data) rvn_text_append(&out, "", 0);
	/* a character cut at the limit is taken away */
	while (out.length > 0 && ((unsigned char)out.data[out.length - 1] & 0xC0u) == 0x80u && out.length >= RVN_MM_MAX_LABEL) out.data[--out.length] = '\0';
	return out.data;
}

/* ---------------------------------------------------------------------------
 *  Colors
 * ------------------------------------------------------------------------- */

static int rvn_mm_hex_digit(char c) {
	if (c >= '0' && c <= '9') return c - '0';
	if (c >= 'a' && c <= 'f') return c - 'a' + 10;
	if (c >= 'A' && c <= 'F') return c - 'A' + 10;
	return -1;
}

int rvn_mm_parse_color(const char* text, int length, rvn_color_t* color) {
	static const struct { const char* name; uint32_t rgb; } names[] = {
		{ "black", 0x000000 }, { "white", 0xFFFFFF }, { "red", 0xFF0000 }, { "green", 0x008000 }, { "blue", 0x0000FF },
		{ "yellow", 0xFFFF00 }, { "orange", 0xFFA500 }, { "purple", 0x800080 }, { "pink", 0xFFC0CB }, { "gray", 0x808080 },
		{ "grey", 0x808080 }, { "lightgray", 0xD3D3D3 }, { "lightgrey", 0xD3D3D3 }, { "darkgray", 0xA9A9A9 }, { "silver", 0xC0C0C0 },
		{ "lightblue", 0xADD8E6 }, { "lightgreen", 0x90EE90 }, { "lightyellow", 0xFFFFE0 }, { "lightpink", 0xFFB6C1 },
		{ "darkblue", 0x00008B }, { "darkgreen", 0x006400 }, { "darkred", 0x8B0000 }, { "navy", 0x000080 }, { "teal", 0x008080 },
		{ "olive", 0x808000 }, { "maroon", 0x800000 }, { "lime", 0x00FF00 }, { "aqua", 0x00FFFF }, { "cyan", 0x00FFFF },
		{ "magenta", 0xFF00FF }, { "fuchsia", 0xFF00FF }, { "gold", 0xFFD700 }, { "coral", 0xFF7F50 }, { "salmon", 0xFA8072 },
		{ "tomato", 0xFF6347 }, { "violet", 0xEE82EE }, { "indigo", 0x4B0082 }, { "brown", 0xA52A2A }, { "beige", 0xF5F5DC },
		{ "ivory", 0xFFFFF0 }, { "khaki", 0xF0E68C }, { "lavender", 0xE6E6FA }, { "skyblue", 0x87CEEB }, { "steelblue", 0x4682B4 },
		{ "aliceblue", 0xF0F8FF }, { "honeydew", 0xF0FFF0 }, { "mintcream", 0xF5FFFA }, { "wheat", 0xF5DEB3 }, { "tan", 0xD2B48C },
		{ "chocolate", 0xD2691E }, { "crimson", 0xDC143C }, { "orchid", 0xDA70D6 }, { "plum", 0xDDA0DD }, { "turquoise", 0x40E0D0 }
	};
	const char* end;
	size_t i;
	if (!text) return R_FALSE;
	if (length < 0) length = (int)strlen(text);
	end = text + length;
	rvn_mm_trim(&text, &end);
	length = (int)(end - text);
	if (length <= 0) return R_FALSE;
	if (text[0] == '#') {
		int digits[8], n = length - 1, k;
		if (n != 3 && n != 4 && n != 6 && n != 8) return R_FALSE;
		for (k = 0; k < n; k++) {
			digits[k] = rvn_mm_hex_digit(text[1 + k]);
			if (digits[k] < 0) return R_FALSE;
		}
		if (n <= 4) {
			*color = rvn_rgba8((uint32_t)(digits[0] * 17), (uint32_t)(digits[1] * 17), (uint32_t)(digits[2] * 17), n == 4 ? (uint32_t)(digits[3] * 17) : 255u);
		} else {
			*color = rvn_rgba8((uint32_t)(digits[0] * 16 + digits[1]), (uint32_t)(digits[2] * 16 + digits[3]), (uint32_t)(digits[4] * 16 + digits[5]),
				n == 8 ? (uint32_t)(digits[6] * 16 + digits[7]) : 255u);
		}
		return R_TRUE;
	}
	if (length > 4 && rvn_strnicmp(text, "rgb", 3) == 0) {
		float values[4] = { 0.0f, 0.0f, 0.0f, 1.0f };
		const char* p = text + 3;
		int count = 0;
		if (p < end && (*p == 'a' || *p == 'A')) p++;
		if (p >= end || *p != '(') return R_FALSE;
		p++;
		while (p < end && count < 4) {
			char* stop;
			char number[32];
			size_t n = 0;
			p = rvn_mm_skip(p, end);
			while (p + n < end && n < sizeof(number) - 1 && (isdigit((unsigned char)p[n]) || p[n] == '.' || p[n] == '-')) n++;
			if (n == 0) break;
			memcpy(number, p, n);
			number[n] = '\0';
			values[count++] = strtof(number, &stop);
			p += n;
			p = rvn_mm_skip(p, end);
			if (p < end && *p == '%') {
				values[count - 1] *= count <= 3 ? 2.55f : 0.01f;
				p++;
			}
			p = rvn_mm_skip(p, end);
			if (p < end && (*p == ',' || *p == '/')) p++;
		}
		if (count < 3) return R_FALSE;
		*color = rvn_rgba(values[0] / 255.0f, values[1] / 255.0f, values[2] / 255.0f, values[3] > 1.0f ? values[3] / 255.0f : values[3]);
		return R_TRUE;
	}
	for (i = 0; i < RVN_COUNT_OF(names); i++) {
		if (strlen(names[i].name) == (size_t)length && rvn_strnicmp(text, names[i].name, (size_t)length) == 0) {
			*color = rvn_hex(names[i].rgb, 255);
			return R_TRUE;
		}
	}
	if (length == 11 && rvn_strnicmp(text, "transparent", 11) == 0) {
		*color = rvn_rgba8(0, 0, 0, 1);
		return R_TRUE;
	}
	return R_FALSE;
}

/* "fill:#f9f,stroke:#333,stroke-width:4px": the properties given are written over `style`. */
static void rvn_mm_parse_style(const char* p, const char* end, rvn_mm_style_t* style) {
	while (p < end) {
		const char* item_end = p;
		const char* colon;
		int depth = 0;
		/* (the commas inside rgb(...) do not separate) */
		while (item_end < end && (*item_end != ',' || depth > 0)) {
			if (*item_end == '(') depth++;
			else if (*item_end == ')' && depth > 0) depth--;
			item_end++;
		}
		colon = p;
		while (colon < item_end && *colon != ':') colon++;
		if (colon < item_end) {
			const char* key = p;
			const char* key_end = colon;
			const char* value = colon + 1;
			const char* value_end = item_end;
			rvn_mm_trim(&key, &key_end);
			rvn_mm_trim(&value, &value_end);
			if (value_end > value && value_end[-1] == ';') value_end--;
			if (key_end - key == 4 && rvn_strnicmp(key, "fill", 4) == 0) rvn_mm_parse_color(value, (int)(value_end - value), &style->fill);
			else if (key_end - key == 6 && rvn_strnicmp(key, "stroke", 6) == 0) rvn_mm_parse_color(value, (int)(value_end - value), &style->stroke);
			else if (key_end - key == 5 && rvn_strnicmp(key, "color", 5) == 0) rvn_mm_parse_color(value, (int)(value_end - value), &style->color);
			else if (key_end - key == 12 && rvn_strnicmp(key, "stroke-width", 12) == 0) {
				float width = strtof(value, NULL);
				if (width > 0.0f) style->stroke_width = rvn_minf(width, 12.0f);
			} else if (key_end - key == 16 && rvn_strnicmp(key, "stroke-dasharray", 16) == 0) {
				style->dashed = (uint8_t)(strtof(value, NULL) > 0.0f);
			}
		}
		p = item_end < end ? item_end + 1 : end;
	}
}

/* `over` given its values over `style`. */
static void rvn_mm_style_merge(rvn_mm_style_t* style, const rvn_mm_style_t* over) {
	if (rvn_color_a(over->fill)) style->fill = over->fill;
	if (rvn_color_a(over->stroke)) style->stroke = over->stroke;
	if (rvn_color_a(over->color)) style->color = over->color;
	if (over->stroke_width > 0.0f) style->stroke_width = over->stroke_width;
	if (over->dashed) style->dashed = over->dashed;
}

/* ---------------------------------------------------------------------------
 *  The reader
 * ------------------------------------------------------------------------- */

typedef struct rvn_mm_class_t {
	char* name;
	rvn_mm_style_t style;
} rvn_mm_class_t;

/** A class or a style given to a node or cluster, applied once everything is read. */
typedef struct rvn_mm_apply_t {
	/** Node index (>= 0 for inline :::), or -1 when targeting by `target` name (node or cluster). */
	int node;
	char* target;
	/** Class name, or NULL for direct `style`. */
	char* name;
	rvn_mm_style_t style;
} rvn_mm_apply_t;

/** A linkStyle rule: edge index >= 0, or -1 for `default`. */
typedef struct rvn_mm_link_style_t {
	int edge;
	rvn_mm_style_t style;
} rvn_mm_link_style_t;

typedef struct rvn_mm_reader_t {
	rvn_mm_t* mm;
	/* the names of the nodes: an open addressing table of indices + 1 */
	int* table;
	uint32_t table_size;
	/* the line being read */
	int line;
	const char* line_start;
	const char* line_end;
	/* clusters open (subgraphs, composite states, boxes, blocks) */
	int stack[64];
	int depth;
	/* sequence diagrams: what each open `end` closes (0 block, 1 box); state diagrams: 1 if current frame is a concurrent region */
	uint8_t stack_kind[64];
	rvn_mm_class_t* classes;
	uint32_t class_count, class_cap;
	rvn_mm_apply_t* applies;
	uint32_t apply_count, apply_cap;
	rvn_mm_link_style_t* link_styles;
	uint32_t link_style_count, link_style_cap;
	/* accDescr { ... } over several lines */
	int in_description;
	rvn_text_t description;
	/* a note of a state diagram over several lines */
	int note_node;
	rvn_text_t note;
	/* classDiagram / erDiagram block currently open, or -1 */
	int in_class;
	int in_er;
	/* gantt / timeline: active section cluster index, or -1 */
	int gantt_section;
	int tl_section;
	/* gitGraph: active branch index */
	int git_current;
	/* mindmap: indentation stack of open ancestor node indices */
	int mind_stack[64];
	int mind_indent[64];
	int mind_depth;
	int mind_top_branches;
	int counter;
} rvn_mm_reader_t;

static void rvn_mm_error(rvn_mm_reader_t* r, const char* format, ...) {
	rvn_mm_t* mm = r->mm;
	char message[256];
	va_list args;
	if (mm->error) return;
	va_start(args, format);
	vsnprintf(message, sizeof(message), format, args);
	va_end(args);
	mm->error = rvn_strdup(message);
	mm->error_line = r->line > 0 ? r->line : 1;
	if (r->line_start && r->line_end > r->line_start) {
		const char* s = r->line_start;
		const char* e = r->line_end;
		rvn_mm_trim(&s, &e);
		if (e - s > 160) e = s + 160;
		mm->error_text = rvn_strndup(s, (size_t)(e - s));
	}
}

/* A short excerpt of a text, for the messages of errors. */
static void rvn_mm_excerpt(const char* p, const char* end, char* out, size_t size) {
	size_t n = 0;
	while (p < end && n + 1 < size && n < 24) out[n++] = *p++;
	out[n] = '\0';
	if (p < end && n >= 3) memcpy(out + n - 3, "...", 4);
}

static uint32_t rvn_mm_hash(const char* text, size_t length) {
	uint32_t h = 2166136261u;
	size_t i;
	for (i = 0; i < length; i++) h = (h ^ (uint8_t)text[i]) * 16777619u;
	return h;
}

static void rvn_mm_table_put(rvn_mm_reader_t* r, int index) {
	const char* id = r->mm->nodes[index].id;
	uint32_t slot = rvn_mm_hash(id, strlen(id)) & (r->table_size - 1u);
	while (r->table[slot]) slot = (slot + 1u) & (r->table_size - 1u);
	r->table[slot] = index + 1;
}

static int rvn_mm_find_node(rvn_mm_reader_t* r, const char* id, size_t length) {
	uint32_t slot;
	if (!r->table) return -1;
	slot = rvn_mm_hash(id, length) & (r->table_size - 1u);
	while (r->table[slot]) {
		const char* name = r->mm->nodes[r->table[slot] - 1].id;
		if (strlen(name) == length && memcmp(name, id, length) == 0) return r->table[slot] - 1;
		slot = (slot + 1u) & (r->table_size - 1u);
	}
	return -1;
}

static int rvn_mm_in_cluster(const rvn_mm_t* mm, int cluster, int ancestor);

/* The node of a name, made the first time; it goes into the cluster open, unless it is in one inside it already. */
static int rvn_mm_node(rvn_mm_reader_t* r, const char* id, size_t length) {
	rvn_mm_t* mm = r->mm;
	int index = rvn_mm_find_node(r, id, length);
	int cluster = r->depth > 0 ? r->stack[r->depth - 1] : -1;
	if (index < 0) {
		rvn_mm_node_t* node;
		if (mm->node_count >= RVN_MM_MAX_NODES) {
			rvn_mm_error(r, "too many nodes (more than %d)", RVN_MM_MAX_NODES);
			return -1;
		}
		RVN_ARRAY_RESERVE(mm->nodes, mm->node_cap, mm->node_count + 1);
		node = &mm->nodes[mm->node_count];
		memset(node, 0, sizeof(*node));
		node->id = rvn_strndup(id, length);
		node->label = rvn_strndup(id, length);
		node->shape = RVN_MM_RECT;
		node->cluster = cluster;
		index = (int)mm->node_count++;
		/* the table stays at most half full */
		if (mm->node_count * 2u > r->table_size) {
			uint32_t i;
			rvn_free(r->table);
			r->table_size = r->table_size ? r->table_size * 2u : 64u;
			r->table = (int*)rvn_calloc(sizeof(int) * r->table_size);
			for (i = 0; i < mm->node_count; i++) rvn_mm_table_put(r, (int)i);
		} else {
			rvn_mm_table_put(r, index);
		}
	} else if (cluster >= 0 && mm->nodes[index].cluster != cluster && rvn_mm_in_cluster(mm, cluster, mm->nodes[index].cluster)) {
		/* named again in a subgraph inside the one it was in: it moves there */
		mm->nodes[index].cluster = cluster;
	}
	return index;
}

/* R_TRUE when `cluster` is `ancestor` or inside it (-1: the whole diagram). */
static int rvn_mm_in_cluster(const rvn_mm_t* mm, int cluster, int ancestor) {
	int guard = 0;
	if (ancestor < 0) return R_TRUE;
	while (cluster >= 0 && guard++ < 1000) {
		if (cluster == ancestor) return R_TRUE;
		cluster = mm->clusters[cluster].parent;
	}
	return R_FALSE;
}

static int rvn_mm_add_edge(rvn_mm_reader_t* r, int from, int to) {
	rvn_mm_t* mm = r->mm;
	rvn_mm_edge_t* edge;
	if (mm->edge_count >= RVN_MM_MAX_EDGES) {
		rvn_mm_error(r, "too many links (more than %d)", RVN_MM_MAX_EDGES);
		return -1;
	}
	RVN_ARRAY_RESERVE(mm->edges, mm->edge_cap, mm->edge_count + 1);
	edge = &mm->edges[mm->edge_count];
	memset(edge, 0, sizeof(*edge));
	edge->from = from;
	edge->to = to;
	edge->head_end = RVN_MM_HEAD_ARROW;
	edge->length = 1;
	return (int)mm->edge_count++;
}

static int rvn_mm_add_cluster(rvn_mm_reader_t* r, char* id, char* title) {
	rvn_mm_t* mm = r->mm;
	rvn_mm_cluster_t* cluster;
	if (r->depth >= (int)RVN_COUNT_OF(r->stack)) {
		rvn_mm_error(r, "too many subgraphs inside each other");
		rvn_free(id);
		rvn_free(title);
		return -1;
	}
	RVN_ARRAY_RESERVE(mm->clusters, mm->cluster_cap, mm->cluster_count + 1);
	cluster = &mm->clusters[mm->cluster_count];
	memset(cluster, 0, sizeof(*cluster));
	cluster->id = id;
	cluster->title = title;
	cluster->parent = r->depth > 0 ? r->stack[r->depth - 1] : -1;
	r->stack_kind[r->depth] = 0;
	r->stack[r->depth++] = (int)mm->cluster_count;
	return (int)mm->cluster_count++;
}

static rvn_mm_event_t* rvn_mm_add_event(rvn_mm_reader_t* r, int kind) {
	rvn_mm_t* mm = r->mm;
	rvn_mm_event_t* event;
	if (mm->event_count >= RVN_MM_MAX_EDGES) {
		rvn_mm_error(r, "too many messages (more than %d)", RVN_MM_MAX_EDGES);
		return NULL;
	}
	RVN_ARRAY_RESERVE(mm->events, mm->event_cap, mm->event_count + 1);
	event = &mm->events[mm->event_count++];
	memset(event, 0, sizeof(*event));
	event->kind = (uint8_t)kind;
	event->from = event->to = -1;
	event->line_number = r->line;
	return event;
}

static void rvn_mm_add_class(rvn_mm_reader_t* r, const char* name, size_t length, const rvn_mm_style_t* style) {
	uint32_t i;
	for (i = 0; i < r->class_count; i++) {
		if (strlen(r->classes[i].name) == length && memcmp(r->classes[i].name, name, length) == 0) {
			rvn_mm_style_merge(&r->classes[i].style, style);
			return;
		}
	}
	if (r->class_count >= 1000u) return;
	RVN_ARRAY_RESERVE(r->classes, r->class_cap, r->class_count + 1);
	r->classes[r->class_count].name = rvn_strndup(name, length);
	r->classes[r->class_count].style = *style;
	r->class_count++;
}

static void rvn_mm_add_apply(rvn_mm_reader_t* r, int node, const char* name, size_t length, const rvn_mm_style_t* style) {
	rvn_mm_apply_t* apply;
	if (node < 0 || r->apply_count >= 20000u) return;
	RVN_ARRAY_RESERVE(r->applies, r->apply_cap, r->apply_count + 1);
	apply = &r->applies[r->apply_count++];
	memset(apply, 0, sizeof(*apply));
	apply->node = node;
	apply->name = name ? rvn_strndup(name, length) : NULL;
	if (style) apply->style = *style;
}

static void rvn_mm_add_apply_target(rvn_mm_reader_t* r, const char* target, size_t target_len, const char* name, size_t name_len, const rvn_mm_style_t* style) {
	rvn_mm_apply_t* apply;
	if (!target || target_len == 0 || r->apply_count >= 20000u) return;
	RVN_ARRAY_RESERVE(r->applies, r->apply_cap, r->apply_count + 1);
	apply = &r->applies[r->apply_count++];
	memset(apply, 0, sizeof(*apply));
	apply->node = -1;
	apply->target = rvn_strndup(target, target_len);
	apply->name = name ? rvn_strndup(name, name_len) : NULL;
	if (style) apply->style = *style;
}

static void rvn_mm_add_link_style(rvn_mm_reader_t* r, int edge, const rvn_mm_style_t* style) {
	rvn_mm_link_style_t* ls;
	if (r->link_style_count >= 20000u) return;
	RVN_ARRAY_RESERVE(r->link_styles, r->link_style_cap, r->link_style_count + 1);
	ls = &r->link_styles[r->link_style_count++];
	ls->edge = edge;
	ls->style = *style;
}

static const rvn_mm_class_t* rvn_mm_class(const rvn_mm_reader_t* r, const char* name) {
	uint32_t i;
	for (i = 0; i < r->class_count; i++) {
		if (strcmp(r->classes[i].name, name) == 0) return &r->classes[i];
	}
	return NULL;
}

static void rvn_mm_apply_one_style(rvn_mm_reader_t* r, const rvn_mm_apply_t* apply, const rvn_mm_style_t* style) {
	rvn_mm_t* mm = r->mm;
	if (apply->node >= 0 && (uint32_t)apply->node < mm->node_count) {
		rvn_mm_style_merge(&mm->nodes[apply->node].style, style);
		return;
	}
	if (apply->target) {
		int idx = rvn_mm_find_node(r, apply->target, strlen(apply->target));
		uint32_t c;
		int matched_cluster = R_FALSE;
		for (c = 0; c < mm->cluster_count; c++) {
			if (mm->clusters[c].id && strcmp(mm->clusters[c].id, apply->target) == 0) {
				rvn_mm_style_merge(&mm->clusters[c].style, style);
				matched_cluster = R_TRUE;
			}
		}
		if (idx >= 0 && (!matched_cluster || mm->nodes[idx].declared)) {
			rvn_mm_style_merge(&mm->nodes[idx].style, style);
		}
	}
}

/* classDef default first, then the classes, then the styles, in the order written; then linkStyle. */
static void rvn_mm_apply_styles(rvn_mm_reader_t* r) {
	rvn_mm_t* mm = r->mm;
	const rvn_mm_class_t* fallback = rvn_mm_class(r, "default");
	uint32_t i;
	if (fallback) {
		for (i = 0; i < mm->node_count; i++) rvn_mm_style_merge(&mm->nodes[i].style, &fallback->style);
	}
	for (i = 0; i < r->apply_count; i++) {
		const rvn_mm_apply_t* apply = &r->applies[i];
		if (apply->name) {
			const rvn_mm_class_t* c = rvn_mm_class(r, apply->name);
			if (c) rvn_mm_apply_one_style(r, apply, &c->style);
		}
	}
	for (i = 0; i < r->apply_count; i++) {
		const rvn_mm_apply_t* apply = &r->applies[i];
		if (!apply->name) rvn_mm_apply_one_style(r, apply, &apply->style);
	}
	/* linkStyle: default rules first, then explicit edge indices */
	for (i = 0; i < r->link_style_count; i++) {
		if (r->link_styles[i].edge < 0) {
			uint32_t e;
			for (e = 0; e < mm->edge_count; e++) rvn_mm_style_merge(&mm->edges[e].style, &r->link_styles[i].style);
		}
	}
	for (i = 0; i < r->link_style_count; i++) {
		int e = r->link_styles[i].edge;
		if (e >= 0 && (uint32_t)e < mm->edge_count) rvn_mm_style_merge(&mm->edges[e].style, &r->link_styles[i].style);
	}
}

/* A name at p: letters, digits, '_', other characters than ASCII, and '-' between two of them (my-node). */
static const char* rvn_mm_read_id(const char* p, const char* end) {
	const char* start = p;
	while (p < end) {
		if (rvn_mm_id_char(*p)) p++;
		else if (*p == '-' && p > start && p + 1 < end && rvn_mm_id_char(p[1]) && p[1] != '-') p++;
		else break;
	}
	return p;
}

/* "classDef a,b fill:#f00", "class n1,n2 name", "style n1 fill:#f00" (the keyword already read). */
static int rvn_mm_style_statement(rvn_mm_reader_t* r, const char* p, const char* end, int keyword) {
	const char* names = rvn_mm_skip(p, end);
	const char* names_end = names;
	const char* rest;
	while (names_end < end && !rvn_mm_space(*names_end)) names_end++;
	rest = rvn_mm_skip(names_end, end);
	if (names_end == names) {
		rvn_mm_error(r, "a name is missing after \"%s\"", keyword == 0 ? "classDef" : (keyword == 1 ? "class" : "style"));
		return R_FALSE;
	}
	if (end > rest && end[-1] == ';') end--;
	if (keyword == 0) {
		/* classDef */
		rvn_mm_style_t style;
		const char* name = names;
		memset(&style, 0, sizeof(style));
		rvn_mm_parse_style(rest, end, &style);
		while (name < names_end) {
			const char* stop = name;
			while (stop < names_end && *stop != ',') stop++;
			if (stop > name) rvn_mm_add_class(r, name, (size_t)(stop - name), &style);
			name = stop + 1;
		}
	} else if (keyword == 1) {
		/* class a,b name */
		const char* name = names;
		const char* class_end = rest;
		while (class_end < end && !rvn_mm_space(*class_end) && *class_end != ';') class_end++;
		if (class_end == rest) {
			rvn_mm_error(r, "a class name is missing");
			return R_FALSE;
		}
		while (name < names_end) {
			const char* stop = name;
			while (stop < names_end && *stop != ',') stop++;
			if (stop > name) rvn_mm_add_apply_target(r, name, (size_t)(stop - name), rest, (size_t)(class_end - rest), NULL);
			name = stop + 1;
		}
	} else {
		rvn_mm_style_t style;
		memset(&style, 0, sizeof(style));
		rvn_mm_parse_style(rest, end, &style);
		rvn_mm_add_apply_target(r, names, (size_t)(names_end - names), NULL, 0, &style);
	}
	return !r->mm->error;
}

/* "linkStyle default stroke:#888" or "linkStyle 0,2 stroke:#f00,stroke-width:3px" */
static void rvn_mm_link_style_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	const char* spec = rvn_mm_skip(p, end);
	const char* spec_end = spec;
	const char* rest;
	rvn_mm_style_t style;
	while (spec_end < end && !rvn_mm_space(*spec_end)) spec_end++;
	rest = rvn_mm_skip(spec_end, end);
	if (spec_end == spec || rest >= end) return;
	if (end > rest && end[-1] == ';') end--;
	memset(&style, 0, sizeof(style));
	rvn_mm_parse_style(rest, end, &style);
	if (spec_end - spec == 7 && rvn_strnicmp(spec, "default", 7) == 0) {
		rvn_mm_add_link_style(r, -1, &style);
		return;
	}
	while (spec < spec_end) {
		const char* comma = spec;
		char digits[16];
		size_t n;
		char* stop = NULL;
		long idx;
		while (comma < spec_end && *comma != ',') comma++;
		n = rvn_minu((uint32_t)(comma - spec), (uint32_t)sizeof(digits) - 1u);
		memcpy(digits, spec, n);
		digits[n] = '\0';
		idx = strtol(digits, &stop, 10);
		if (stop > digits && idx >= 0 && idx < RVN_MM_MAX_EDGES) rvn_mm_add_link_style(r, (int)idx, &style);
		spec = comma < spec_end ? comma + 1 : spec_end;
	}
}

/* accTitle, accDescr (on one line or in { }): what is the same for every kind. R_TRUE when the line was one. */
static int rvn_mm_common_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	if (r->in_description) {
		const char* close = memchr(p, '}', (size_t)(end - p));
		const char* stop = close ? close : end;
		if (r->description.length) rvn_text_append(&r->description, "\n", 1);
		rvn_mm_trim(&p, &stop);
		rvn_text_append(&r->description, p, (size_t)(stop - p));
		if (close) {
			r->in_description = R_FALSE;
			rvn_free(mm->acc_description);
			mm->acc_description = rvn_strdup(r->description.data ? r->description.data : "");
		}
		return R_TRUE;
	}
	if (rvn_mm_starts(p, end, "accTitle")) {
		const char* colon = memchr(p, ':', (size_t)(end - p));
		if (colon) {
			rvn_free(mm->acc_title);
			mm->acc_title = rvn_mm_label(colon + 1, end);
			return R_TRUE;
		}
	}
	if (rvn_mm_starts(p, end, "accDescr")) {
		const char* q = rvn_mm_skip(p + 8, end);
		if (q < end && *q == ':') {
			rvn_free(mm->acc_description);
			mm->acc_description = rvn_mm_label(q + 1, end);
			return R_TRUE;
		}
		if (q < end && *q == '{') {
			r->in_description = R_TRUE;
			r->description.length = 0;
			return rvn_mm_common_statement(r, q + 1, end) || R_TRUE;
		}
	}
	return R_FALSE;
}

/* ---------------------------------------------------------------------------
 *  Flowcharts
 * ------------------------------------------------------------------------- */

typedef struct rvn_mm_link_t {
	uint8_t line, head_start, head_end, length;
	const char* text;
	const char* text_end;
} rvn_mm_link_t;

static char rvn_mm_direction(const char* p, const char* end) {
	if (end - p < 2) {
		if (end - p == 1 && (*p == '>' )) return 'L';
		if (end - p == 1 && (*p == '<' )) return 'R';
		if (end - p == 1 && (*p == 'v' )) return 'T';
		if (end - p == 1 && (*p == '^' )) return 'B';
		return 0;
	}
	if (end - p != 2) return 0;
	if (rvn_strnicmp(p, "TD", 2) == 0 || rvn_strnicmp(p, "TB", 2) == 0) return 'T';
	if (rvn_strnicmp(p, "BT", 2) == 0) return 'B';
	if (rvn_strnicmp(p, "LR", 2) == 0) return 'L';
	if (rvn_strnicmp(p, "RL", 2) == 0) return 'R';
	return 0;
}

/* The head at the end of a link: '>' an arrow, 'x' a cross, 'o' a circle (these two only before a space or a name of a node). */
static int rvn_mm_link_end(const char* p, const char* end, uint8_t* head) {
	if (p >= end) return R_FALSE;
	if (*p == '>') {
		*head = RVN_MM_HEAD_ARROW;
		return R_TRUE;
	}
	if ((*p == 'x' || *p == 'o') && (p + 1 >= end || rvn_mm_space(p[1]) || p[1] == '|' || !rvn_mm_id_char(p[1]))) {
		*head = *p == 'x' ? RVN_MM_HEAD_CROSS : RVN_MM_HEAD_CIRCLE;
		return R_TRUE;
	}
	return R_FALSE;
}

/*
 * A link at p: --> --- -.-> -.- ==> === ~~~, longer ones, the heads <, x, o,
 * a text inside (-- text -->, -. text .->, == text ==>) or after (|text|).
 * Returns where it ends, or NULL when there is none.
 */
static const char* rvn_mm_read_link(const char* p, const char* end, rvn_mm_link_t* link) {
	char mark;
	int n = 0;
	memset(link, 0, sizeof(*link));
	link->length = 1;
	if (p < end && *p == '<' && p + 1 < end && (p[1] == '-' || p[1] == '=')) {
		link->head_start = RVN_MM_HEAD_ARROW;
		p++;
	} else if (p + 2 < end && (*p == 'x' || *p == 'o') && ((p[1] == '-' && (p[2] == '-' || p[2] == '.')) || (p[1] == '=' && p[2] == '='))) {
		link->head_start = *p == 'x' ? RVN_MM_HEAD_CROSS : RVN_MM_HEAD_CIRCLE;
		p++;
	}
	if (p >= end) return NULL;
	mark = *p;
	if (mark == '~') {
		while (p + n < end && p[n] == '~') n++;
		if (n < 3) return NULL;
		link->line = RVN_MM_LINE_INVISIBLE;
		link->length = (uint8_t)rvn_clampi(n - 2, 1, 8);
		p += n;
	} else if (mark == '-' && p + 1 < end && p[1] == '.') {
		/* dotted: -.-> -..-> -.- or -. text .-> */
		int dots = 0;
		const char* q = p + 1;
		link->line = RVN_MM_LINE_DOTTED;
		while (q < end && *q == '.') {
			dots++;
			q++;
		}
		if (q < end && *q == '-') {
			q++;
			if (rvn_mm_link_end(q, end, &link->head_end)) q++;
			link->length = (uint8_t)rvn_clampi(dots, 1, 8);
			p = q;
		} else {
			/* a text, up to ".-" */
			const char* close = rvn_mm_find(q, end, ".-");
			const char* r;
			if (!close) return NULL;
			link->text = q;
			link->text_end = close;
			r = close;
			while (r < end && *r == '.') r++;
			if (r >= end || *r != '-') return NULL;
			r++;
			if (rvn_mm_link_end(r, end, &link->head_end)) r++;
			p = r;
		}
	} else if (mark == '-' || mark == '=') {
		const char* q;
		link->line = mark == '=' ? RVN_MM_LINE_THICK : RVN_MM_LINE_SOLID;
		while (p + n < end && p[n] == mark) n++;
		if (n < 2) return NULL;
		q = p + n;
		if (rvn_mm_link_end(q, end, &link->head_end)) {
			link->length = (uint8_t)rvn_clampi(n - 1, 1, 8);
			p = q + 1;
		} else if (n >= 3) {
			link->length = (uint8_t)rvn_clampi(n - 2, 1, 8);
			p = q;
		} else {
			/* -- text --> : the text runs to the next "--" (or "==") */
			char pair[3];
			const char* close;
			int m = 0;
			pair[0] = mark;
			pair[1] = mark;
			pair[2] = '\0';
			close = rvn_mm_find(q, end, pair);
			if (!close) return NULL;
			link->text = q;
			link->text_end = close;
			while (close + m < end && close[m] == mark) m++;
			q = close + m;
			if (rvn_mm_link_end(q, end, &link->head_end)) {
				link->length = (uint8_t)rvn_clampi(m - 1, 1, 8);
				q++;
			} else {
				if (m < 3) return NULL;
				link->length = (uint8_t)rvn_clampi(m - 2, 1, 8);
			}
			p = q;
		}
	} else {
		return NULL;
	}
	if (!link->head_end && link->head_start) {
		/* x--> is fine; <--- alone is read as a link toward the left node */
	}
	/* |text| */
	{
		const char* q = rvn_mm_skip(p, end);
		if (q < end && *q == '|') {
			const char* close = memchr(q + 1, '|', (size_t)(end - q - 1));
			if (!close) return NULL;
			link->text = q + 1;
			link->text_end = close;
			p = close + 1;
		}
	}
	return p;
}

/* Maps a Mermaid v11 shape name (from @{ shape: ... }) to an rvn_mm_shape_t. */
static uint8_t rvn_mm_v11_shape(const char* s, size_t n) {
	static const struct { const char* name; uint8_t shape; } map[] = {
		{ "rect", RVN_MM_RECT }, { "proc", RVN_MM_RECT }, { "process", RVN_MM_RECT },
		{ "rounded", RVN_MM_ROUND }, { "event", RVN_MM_ROUND },
		{ "stadium", RVN_MM_STADIUM }, { "pill", RVN_MM_STADIUM }, { "terminal", RVN_MM_STADIUM }, { "cloud", RVN_MM_STADIUM },
		{ "subproc", RVN_MM_SUBROUTINE }, { "subprocess", RVN_MM_SUBROUTINE }, { "fr-rect", RVN_MM_SUBROUTINE },
		{ "cyl", RVN_MM_CYLINDER }, { "cylinder", RVN_MM_CYLINDER }, { "db", RVN_MM_CYLINDER }, { "database", RVN_MM_CYLINDER }, { "lin-cyl", RVN_MM_CYLINDER }, { "h-cyl", RVN_MM_CYLINDER },
		{ "circle", RVN_MM_CIRCLE }, { "circ", RVN_MM_CIRCLE }, { "sm-circ", RVN_MM_CIRCLE }, { "f-circ", RVN_MM_CIRCLE },
		{ "dbl-circ", RVN_MM_DOUBLE_CIRCLE }, { "double-circle", RVN_MM_DOUBLE_CIRCLE }, { "fr-circ", RVN_MM_DOUBLE_CIRCLE },
		{ "diam", RVN_MM_RHOMBUS }, { "diamond", RVN_MM_RHOMBUS }, { "decision", RVN_MM_RHOMBUS },
		{ "hex", RVN_MM_HEXAGON }, { "hexagon", RVN_MM_HEXAGON }, { "prepare", RVN_MM_HEXAGON },
		{ "lean-r", RVN_MM_PARALLELOGRAM }, { "in-out", RVN_MM_PARALLELOGRAM },
		{ "lean-l", RVN_MM_PARALLELOGRAM_ALT }, { "out-in", RVN_MM_PARALLELOGRAM_ALT },
		{ "trap-b", RVN_MM_TRAPEZOID }, { "priority", RVN_MM_TRAPEZOID },
		{ "trap-t", RVN_MM_TRAPEZOID_ALT }, { "manual", RVN_MM_TRAPEZOID_ALT },
		{ "flag", RVN_MM_ASYMMETRIC }, { "odd", RVN_MM_ASYMMETRIC }, { "notch-pent", RVN_MM_ASYMMETRIC },
		{ "doc", RVN_MM_NOTE }, { "docs", RVN_MM_NOTE }, { "lin-doc", RVN_MM_NOTE }, { "comment", RVN_MM_NOTE }, { "note", RVN_MM_NOTE }, { "brace", RVN_MM_NOTE }
	};
	size_t i;
	for (i = 0; i < RVN_COUNT_OF(map); i++) {
		if (strlen(map[i].name) == n && rvn_strnicmp(s, map[i].name, n) == 0) return map[i].shape;
	}
	return RVN_MM_RECT;
}

/* Mermaid v11 expanded node syntax: @{ shape: cyl, label: "Postgres" }. Returns end after '}', NULL if malformed. */
static const char* rvn_mm_read_v11_shape(rvn_mm_reader_t* r, const char* p, const char* end, uint8_t* shape, const char** text, const char** text_end) {
	const char* q = p + 2;
	const char* close = NULL;
	char quote = 0;
	int depth = 1;
	*shape = RVN_MM_RECT;
	*text = NULL;
	*text_end = NULL;
	while (q < end) {
		char c = *q;
		if (quote) {
			if (c == '\\' && q + 1 < end) { q += 2; continue; }
			if (c == quote) quote = 0;
		} else if (c == '"' || c == '\'') {
			quote = c;
		} else if (c == '{') {
			depth++;
		} else if (c == '}') {
			depth--;
			if (depth == 0) { close = q; break; }
		}
		q++;
	}
	if (!close) {
		rvn_mm_error(r, "\"@{\" is not closed by \"}\"");
		return NULL;
	}
	q = p + 2;
	while (q < close) {
		const char* k;
		const char* k_end;
		const char* v;
		const char* v_end;
		while (q < close && (rvn_mm_space(*q) || *q == ',')) q++;
		if (q >= close) break;
		k = q;
		while (q < close && *q != ':' && *q != ',') q++;
		k_end = q;
		rvn_mm_trim(&k, &k_end);
		if (k_end - k >= 2 && (*k == '"' || *k == '\'') && k_end[-1] == *k) { k++; k_end--; }
		if (q >= close || *q != ':') {
			while (q < close && *q != ',') q++;
			continue;
		}
		q++;
		while (q < close && rvn_mm_space(*q)) q++;
		v = q;
		if (q < close && (*q == '"' || *q == '\'')) {
			char qm = *q++;
			while (q < close) {
				if (*q == '\\' && q + 1 < close) { q += 2; continue; }
				if (*q == qm) { q++; break; }
				q++;
			}
			v_end = q;
		} else {
			while (q < close && *q != ',') q++;
			v_end = q;
		}
		rvn_mm_trim(&v, &v_end);
		if (k_end - k == 5 && rvn_strnicmp(k, "shape", 5) == 0) {
			const char* s = v;
			const char* se = v_end;
			if (se - s >= 2 && (*s == '"' || *s == '\'') && se[-1] == *s) { s++; se--; }
			*shape = rvn_mm_v11_shape(s, (size_t)(se - s));
		} else if (k_end - k == 5 && rvn_strnicmp(k, "label", 5) == 0) {
			if (v_end - v >= 2 && *v == '\'' && v_end[-1] == '\'') { v++; v_end--; }
			*text = v;
			*text_end = v_end;
		}
	}
	return close + 1;
}

/* A shape around a text at p: [text] (text) {text}... or @{ shape: ... }. Returns where it ends, NULL when malformed, p when there is none. */
static const char* rvn_mm_read_shape(rvn_mm_reader_t* r, const char* p, const char* end, uint8_t* shape, const char** text, const char** text_end) {
	static const struct { const char* open; const char* close; const char* other; uint8_t shape, other_shape; } shapes[] = {
		{ "(((", ")))", NULL, RVN_MM_DOUBLE_CIRCLE, 0 },
		{ "((", "))", NULL, RVN_MM_CIRCLE, 0 },
		{ "([", "])", NULL, RVN_MM_STADIUM, 0 },
		{ "[[", "]]", NULL, RVN_MM_SUBROUTINE, 0 },
		{ "[(", ")]", NULL, RVN_MM_CYLINDER, 0 },
		{ "[/", "/]", "\\]", RVN_MM_PARALLELOGRAM, RVN_MM_TRAPEZOID },
		{ "[\\", "\\]", "/]", RVN_MM_PARALLELOGRAM_ALT, RVN_MM_TRAPEZOID_ALT },
		{ "{{", "}}", NULL, RVN_MM_HEXAGON, 0 },
		{ "(", ")", NULL, RVN_MM_ROUND, 0 },
		{ "[", "]", NULL, RVN_MM_RECT, 0 },
		{ "{", "}", NULL, RVN_MM_RHOMBUS, 0 },
		{ ">", "]", NULL, RVN_MM_ASYMMETRIC, 0 }
	};
	size_t i;
	if (rvn_mm_starts(p, end, "@{")) return rvn_mm_read_v11_shape(r, p, end, shape, text, text_end);
	for (i = 0; i < RVN_COUNT_OF(shapes); i++) {
		const char* q;
		const char* close = NULL;
		const char* other = NULL;
		size_t open_length = strlen(shapes[i].open);
		if (!rvn_mm_starts(p, end, shapes[i].open)) continue;
		q = p + open_length;
		/* a quoted text may hold the closing marks */
		{
			const char* t = rvn_mm_skip(q, end);
			if (t < end && *t == '"') {
				const char* quote = memchr(t + 1, '"', (size_t)(end - t - 1));
				if (quote) {
					const char* after = rvn_mm_skip(quote + 1, end);
					if (rvn_mm_starts(after, end, shapes[i].close)) close = after;
					else if (shapes[i].other && rvn_mm_starts(after, end, shapes[i].other)) other = after;
				}
			}
		}
		if (!close && !other) {
			close = rvn_mm_find(q, end, shapes[i].close);
			if (shapes[i].other) {
				other = rvn_mm_find(q, end, shapes[i].other);
				if (close && other) {
					if (other < close) close = NULL;
					else other = NULL;
				}
			}
		}
		if (!close && !other) {
			rvn_mm_error(r, "\"%s\" is not closed by \"%s\"", shapes[i].open, shapes[i].close);
			return NULL;
		}
		*text = q;
		if (close) {
			*text_end = close;
			*shape = shapes[i].shape;
			return close + strlen(shapes[i].close);
		}
		*text_end = other;
		*shape = shapes[i].other_shape;
		return other + strlen(shapes[i].other);
	}
	return p;
}

/* A node at p: its name, its shape, its classes (:::name). Returns where it ends, NULL when there is none. */
static const char* rvn_mm_read_node(rvn_mm_reader_t* r, const char* p, const char* end, int* index) {
	const char* id_end = rvn_mm_read_id(p, end);
	const char* q;
	uint8_t shape = RVN_MM_RECT;
	const char* text = NULL;
	const char* text_end = NULL;
	if (id_end == p) return NULL;
	*index = rvn_mm_node(r, p, (size_t)(id_end - p));
	if (*index < 0) return NULL;
	q = rvn_mm_read_shape(r, id_end, end, &shape, &text, &text_end);
	if (!q) return NULL;
	if (q != id_end) {
		rvn_mm_node_t* node = &r->mm->nodes[*index];
		if (text && text_end) {
			rvn_free(node->label);
			node->label = rvn_mm_label(text, text_end);
		}
		node->shape = shape;
		node->declared = R_TRUE;
	}
	while (rvn_mm_starts(q, end, ":::")) {
		const char* name = q + 3;
		const char* name_end = name;
		while (name_end < end && (rvn_mm_id_char(*name_end) || *name_end == '-')) name_end++;
		if (name_end > name) rvn_mm_add_apply(r, *index, name, (size_t)(name_end - name), NULL);
		q = name_end;
	}
	return q;
}

/* Nodes joined by '&'. */
static const char* rvn_mm_read_group(rvn_mm_reader_t* r, const char* p, const char* end, int* nodes, int* count, int max) {
	*count = 0;
	for (;;) {
		int index;
		const char* q;
		p = rvn_mm_skip(p, end);
		q = rvn_mm_read_node(r, p, end, &index);
		if (!q) return NULL;
		if (*count < max) nodes[(*count)++] = index;
		p = rvn_mm_skip(q, end);
		if (p < end && *p == '&') {
			p++;
			continue;
		}
		return p;
	}
}

static void rvn_mm_flowchart_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	int left[64], right[64], left_count = 0, right_count = 0;
	char excerpt[32];
	const char* p0;
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (rvn_mm_word(p, end, "end")) {
		if (r->depth <= 0) rvn_mm_error(r, "\"end\" without a subgraph to close");
		else r->depth--;
		return;
	}
	if (rvn_mm_word(p, end, "subgraph")) {
		const char* q = rvn_mm_skip(p + 8, end);
		const char* id_end = rvn_mm_read_id(q, end);
		char* id;
		char* title;
		const char* t = rvn_mm_skip(id_end, end);
		if (q >= end) {
			char name[32];
			snprintf(name, sizeof(name), "subgraph%d", r->counter++);
			id = rvn_strdup(name);
			title = rvn_strdup("");
		} else if (id_end > q && t < end && *t == '[') {
			/* subgraph id [Title] */
			const char* close = rvn_mm_find(t, end, "]");
			id = rvn_strndup(q, (size_t)(id_end - q));
			title = rvn_mm_label(t + 1, close ? close : end);
		} else if (id_end > q && t >= end) {
			id = rvn_strndup(q, (size_t)(id_end - q));
			title = rvn_strndup(q, (size_t)(id_end - q));
		} else {
			/* subgraph "A title" or subgraph A title */
			title = rvn_mm_label(q, end);
			id = rvn_strdup(title);
		}
		rvn_mm_add_cluster(r, id, title);
		return;
	}
	if (rvn_mm_word(p, end, "direction")) {
		const char* q = rvn_mm_skip(p + 9, end);
		/* (a subgraph keeps the direction of the whole graph) */
		if (!rvn_mm_direction(q, end)) rvn_mm_error(r, "unknown direction (TB, TD, BT, LR or RL)");
		return;
	}
	if (rvn_mm_word(p, end, "classDef")) {
		rvn_mm_style_statement(r, p + 8, end, 0);
		return;
	}
	if (rvn_mm_word(p, end, "class")) {
		rvn_mm_style_statement(r, p + 5, end, 1);
		return;
	}
	if (rvn_mm_word(p, end, "style")) {
		rvn_mm_style_statement(r, p + 5, end, 2);
		return;
	}
	if (rvn_mm_word(p, end, "linkStyle")) {
		rvn_mm_link_style_statement(r, p + 9, end);
		return;
	}
	/* click and callbacks: understood, not drawn */
	if (rvn_mm_word(p, end, "click") || rvn_mm_word(p, end, "callback")) return;
	if (rvn_mm_common_statement(r, p, end)) return;

	/* nodes and links: a & b --> c --> d & e */
	p0 = p;
	p = rvn_mm_read_group(r, p, end, left, &left_count, 64);
	if (!p) {
		if (!mm->error) {
			rvn_mm_excerpt(p0, end, excerpt, sizeof(excerpt));
			rvn_mm_error(r, "a node was expected at \"%s\"", excerpt);
		}
		return;
	}
	while (p < end && !mm->error) {
		rvn_mm_link_t link;
		const char* q = rvn_mm_read_link(p, end, &link);
		int i, j;
		if (!q) {
			rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
			rvn_mm_error(r, "a link was expected at \"%s\"", excerpt);
			return;
		}
		q = rvn_mm_read_group(r, q, end, right, &right_count, 64);
		if (!q) {
			if (!mm->error) rvn_mm_error(r, "a node is missing after the link");
			return;
		}
		for (i = 0; i < left_count && !mm->error; i++) {
			for (j = 0; j < right_count && !mm->error; j++) {
				int e = rvn_mm_add_edge(r, left[i], right[j]);
				if (e < 0) break;
				mm->edges[e].line = link.line;
				mm->edges[e].head_start = link.head_start;
				mm->edges[e].head_end = link.head_end;
				mm->edges[e].length = link.length;
				if (link.text && link.text_end > link.text) {
					char* label = rvn_mm_label(link.text, link.text_end);
					if (label[0]) mm->edges[e].label = label;
					else rvn_free(label);
				}
			}
		}
		memcpy(left, right, sizeof(int) * (size_t)right_count);
		left_count = right_count;
		p = rvn_mm_skip(q, end);
	}
}

/* ---------------------------------------------------------------------------
 *  State diagrams
 * ------------------------------------------------------------------------- */

/* The start or the end point of the composite state open, made the first time. */
static int rvn_mm_state_point(rvn_mm_reader_t* r, int start) {
	char name[48];
	int cluster = r->depth > 0 ? r->stack[r->depth - 1] : -1;
	int index;
	snprintf(name, sizeof(name), "[*]%s%d", start ? "start" : "end", cluster);
	index = rvn_mm_node(r, name, strlen(name));
	if (index >= 0) {
		rvn_mm_node_t* node = &r->mm->nodes[index];
		node->shape = (uint8_t)(start ? RVN_MM_START : RVN_MM_END);
		node->declared = R_TRUE;
		node->label[0] = '\0';
		node->cluster = cluster;
	}
	return index;
}

/* A state at p ("[*]" or a name, with :::classes). */
static const char* rvn_mm_read_state(rvn_mm_reader_t* r, const char* p, const char* end, int start, int* index) {
	const char* q;
	p = rvn_mm_skip(p, end);
	if (rvn_mm_starts(p, end, "[*]")) {
		*index = rvn_mm_state_point(r, start);
		return *index < 0 ? NULL : p + 3;
	}
	q = rvn_mm_read_id(p, end);
	while (q < end && (*q == '.' || *q == '-') && q + 1 < end && rvn_mm_id_char(q[1])) q = rvn_mm_read_id(q + 1, end);
	if (q == p) return NULL;
	*index = rvn_mm_node(r, p, (size_t)(q - p));
	if (*index < 0) return NULL;
	r->mm->nodes[*index].shape = r->mm->nodes[*index].shape == RVN_MM_RECT ? (uint8_t)RVN_MM_ROUND : r->mm->nodes[*index].shape;
	while (rvn_mm_starts(q, end, ":::")) {
		const char* name = q + 3;
		const char* name_end = name;
		while (name_end < end && (rvn_mm_id_char(*name_end) || *name_end == '-')) name_end++;
		if (name_end > name) rvn_mm_add_apply(r, *index, name, (size_t)(name_end - name), NULL);
		q = name_end;
	}
	return q;
}

static void rvn_mm_add_note(rvn_mm_reader_t* r, int state, int left, const char* text, size_t length) {
	char name[32];
	int note;
	int e;
	snprintf(name, sizeof(name), "note%d", r->counter++);
	note = rvn_mm_node(r, name, strlen(name));
	if (note < 0 || state < 0) return;
	rvn_free(r->mm->nodes[note].label);
	r->mm->nodes[note].label = rvn_mm_label(text, text + length);
	r->mm->nodes[note].shape = RVN_MM_NOTE;
	r->mm->nodes[note].declared = R_TRUE;
	r->mm->nodes[note].cluster = r->mm->nodes[state].cluster;
	/* the link that holds a note beside its state: no length, no head (core/mermaid_layout.c) */
	e = rvn_mm_add_edge(r, left ? note : state, left ? state : note);
	if (e >= 0) {
		r->mm->edges[e].line = RVN_MM_LINE_DOTTED;
		r->mm->edges[e].head_end = RVN_MM_HEAD_NONE;
		r->mm->edges[e].length = 0;
	}
}

static void rvn_mm_state_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	const char* arrow;
	char excerpt[32];
	rvn_mm_trim(&p, &end);
	if (r->note_node >= 0) {
		/* the lines of a note, up to "end note" */
		if (rvn_mm_word(p, end, "end") && rvn_mm_word(rvn_mm_skip(p + 3, end), end, "note")) {
			int state = r->note_node & 0xFFFFF;
			rvn_mm_add_note(r, state, (r->note_node >> 24) & 1, r->note.data ? r->note.data : "", r->note.length);
			r->note_node = -1;
			r->note.length = 0;
		} else {
			if (r->note.length) rvn_text_append(&r->note, "\n", 1);
			rvn_text_append(&r->note, p, (size_t)(end - p));
		}
		return;
	}
	if (p >= end) return;
	if (*p == '}') {
		if (r->depth <= 0) rvn_mm_error(r, "\"}\" without a composite state to close");
		else {
			/* close any open concurrent region sub-cluster along with the composite state */
			if (r->stack_kind[r->depth - 1] == 1) r->depth--;
			if (r->depth > 0) r->depth--;
		}
		return;
	}
	if (rvn_mm_starts(p, end, "--") && rvn_mm_skip(p + 2, end) == end) {
		/* concurrent region divider inside a composite state */
		if (r->depth > 0) {
			int parent_cl;
			int reg;
			char rname[32];
			if (r->stack_kind[r->depth - 1] == 1) {
				r->depth--;
				parent_cl = r->depth > 0 ? r->stack[r->depth - 1] : -1;
			} else {
				/* wrap nodes already placed in parent_cl into the first region */
				uint32_t k;
				parent_cl = r->stack[r->depth - 1];
				snprintf(rname, sizeof(rname), "region%d", r->counter++);
				reg = rvn_mm_add_cluster(r, rvn_strdup(rname), rvn_strdup(""));
				if (reg >= 0) {
					mm->clusters[reg].is_region = R_TRUE;
					for (k = 0; k < mm->node_count; k++) {
						if (mm->nodes[k].cluster == parent_cl) mm->nodes[k].cluster = reg;
					}
					for (k = 0; k < (uint32_t)reg; k++) {
						if (mm->clusters[k].parent == parent_cl) mm->clusters[k].parent = reg;
					}
					r->depth--;
				}
			}
			snprintf(rname, sizeof(rname), "region%d", r->counter++);
			reg = rvn_mm_add_cluster(r, rvn_strdup(rname), rvn_strdup(""));
			if (reg >= 0) {
				mm->clusters[reg].is_region = R_TRUE;
				r->stack_kind[r->depth - 1] = 1;
			}
		}
		return;
	}
	if (rvn_mm_word(p, end, "direction")) {
		char direction = rvn_mm_direction(rvn_mm_skip(p + 9, end), end);
		if (!direction) rvn_mm_error(r, "unknown direction (TB, TD, BT, LR or RL)");
		else if (r->depth == 0) mm->direction = direction;
		return;
	}
	if (rvn_mm_word(p, end, "hide") || rvn_mm_word(p, end, "scale") || rvn_mm_word(p, end, "click")) return;
	if (rvn_mm_word(p, end, "classDef")) {
		rvn_mm_style_statement(r, p + 8, end, 0);
		return;
	}
	if (rvn_mm_word(p, end, "class")) {
		rvn_mm_style_statement(r, p + 5, end, 1);
		return;
	}
	if (rvn_mm_word(p, end, "style")) {
		rvn_mm_style_statement(r, p + 5, end, 2);
		return;
	}
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "note")) {
		/* note right of S : text, or over several lines up to "end note" */
		const char* q = rvn_mm_skip(p + 4, end);
		int left = 0, state;
		const char* colon;
		if (rvn_mm_word(q, end, "left")) left = 1;
		else if (!rvn_mm_word(q, end, "right")) {
			rvn_mm_error(r, "a note is \"left of\" or \"right of\" a state");
			return;
		}
		q = rvn_mm_skip(q + (left ? 4 : 5), end);
		if (!rvn_mm_word(q, end, "of")) {
			rvn_mm_error(r, "\"of\" is missing in the note");
			return;
		}
		q = rvn_mm_read_state(r, q + 2, end, R_FALSE, &state);
		if (!q) {
			rvn_mm_error(r, "the state of the note is missing");
			return;
		}
		colon = rvn_mm_skip(q, end);
		if (colon < end && *colon == ':') {
			rvn_mm_add_note(r, state, left, colon + 1, (size_t)(end - colon - 1));
		} else {
			r->note_node = state | (left << 24);
			r->note.length = 0;
		}
		return;
	}
	if (rvn_mm_word(p, end, "state")) {
		/* state "Label" as id, state id <<choice>>, state id {, state id : label */
		const char* q = rvn_mm_skip(p + 5, end);
		const char* id;
		const char* id_end;
		char* label = NULL;
		int index;
		if (q < end && *q == '"') {
			const char* close = memchr(q + 1, '"', (size_t)(end - q - 1));
			if (!close) {
				rvn_mm_error(r, "the quote is not closed");
				return;
			}
			label = rvn_mm_label(q + 1, close);
			q = rvn_mm_skip(close + 1, end);
			if (!rvn_mm_word(q, end, "as")) {
				rvn_free(label);
				rvn_mm_error(r, "\"as\" is missing after the name of the state");
				return;
			}
			q = rvn_mm_skip(q + 2, end);
		}
		id = q;
		id_end = rvn_mm_read_id(q, end);
		if (id_end == id) {
			rvn_free(label);
			rvn_mm_error(r, "the name of the state is missing");
			return;
		}
		index = rvn_mm_node(r, id, (size_t)(id_end - id));
		if (index < 0) {
			rvn_free(label);
			return;
		}
		if (mm->nodes[index].shape == RVN_MM_RECT) mm->nodes[index].shape = RVN_MM_ROUND;
		q = rvn_mm_skip(id_end, end);
		if (label) {
			rvn_free(mm->nodes[index].label);
			mm->nodes[index].label = label;
		}
		if (q < end && *q == ':') {
			rvn_free(mm->nodes[index].label);
			mm->nodes[index].label = rvn_mm_label(q + 1, end);
			return;
		}
		if (rvn_mm_starts(q, end, "<<")) {
			const char* close = rvn_mm_find(q, end, ">>");
			if (!close) {
				rvn_mm_error(r, "\"<<\" is not closed by \">>\"");
				return;
			}
			if (rvn_strnicmp(q + 2, "choice", 6) == 0) mm->nodes[index].shape = RVN_MM_RHOMBUS;
			else if (rvn_strnicmp(q + 2, "fork", 4) == 0 || rvn_strnicmp(q + 2, "join", 4) == 0) mm->nodes[index].shape = RVN_MM_BAR;
			mm->nodes[index].declared = R_TRUE;
			if (mm->nodes[index].shape != RVN_MM_ROUND) mm->nodes[index].label[0] = '\0';
			return;
		}
		if (q < end && *q == '{') {
			/* a composite state: a cluster named like the state; the state becomes the cluster */
			char* title = rvn_strdup(mm->nodes[index].label);
			rvn_mm_add_cluster(r, rvn_strndup(id, (size_t)(id_end - id)), title);
			return;
		}
		if (q < end) {
			rvn_mm_excerpt(q, end, excerpt, sizeof(excerpt));
			rvn_mm_error(r, "unexpected \"%s\" after the state", excerpt);
		}
		return;
	}
	arrow = rvn_mm_find(p, end, "-->");
	if (arrow) {
		int from, to, e;
		const char* q = rvn_mm_read_state(r, p, arrow, R_TRUE, &from);
		const char* colon;
		if (!q || rvn_mm_skip(q, arrow) != arrow) {
			if (!mm->error) rvn_mm_error(r, "the state before \"-->\" is missing");
			return;
		}
		q = rvn_mm_read_state(r, arrow + 3, end, R_FALSE, &to);
		if (!q) {
			if (!mm->error) rvn_mm_error(r, "the state after \"-->\" is missing");
			return;
		}
		colon = rvn_mm_skip(q, end);
		if (colon < end && *colon != ':') {
			rvn_mm_excerpt(colon, end, excerpt, sizeof(excerpt));
			rvn_mm_error(r, "unexpected \"%s\" after the transition", excerpt);
			return;
		}
		e = rvn_mm_add_edge(r, from, to);
		if (e >= 0 && colon < end) {
			char* label = rvn_mm_label(colon + 1, end);
			if (label[0]) mm->edges[e].label = label;
			else rvn_free(label);
		}
		return;
	}
	{
		/* a state alone, or "id : label" */
		int index;
		const char* q = rvn_mm_read_state(r, p, end, R_FALSE, &index);
		if (!q) {
			if (!mm->error) {
				rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
				rvn_mm_error(r, "unknown statement \"%s\"", excerpt);
			}
			return;
		}
		q = rvn_mm_skip(q, end);
		if (q < end && *q == ':') {
			char* added = rvn_mm_label(q + 1, end);
			if (mm->nodes[index].has_desc && mm->nodes[index].label && mm->nodes[index].label[0] && added[0]) {
				rvn_text_t joined = { NULL, 0, 0 };
				rvn_text_add(&joined, mm->nodes[index].label);
				rvn_text_append(&joined, "\n", 1);
				rvn_text_add(&joined, added);
				rvn_free(added);
				rvn_free(mm->nodes[index].label);
				mm->nodes[index].label = joined.data;
			} else {
				rvn_free(mm->nodes[index].label);
				mm->nodes[index].label = added;
			}
			mm->nodes[index].has_desc = R_TRUE;
		} else if (q < end) {
			rvn_mm_excerpt(q, end, excerpt, sizeof(excerpt));
			rvn_mm_error(r, "unexpected \"%s\"", excerpt);
		}
	}
}

/* ---------------------------------------------------------------------------
 *  Sequence diagrams
 * ------------------------------------------------------------------------- */

/* A participant named at p .. end (trimmed), made the first time. */
static int rvn_mm_participant(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_trim(&p, &end);
	if (p >= end) return -1;
	if (end - p > 200) end = p + 200;
	return rvn_mm_node(r, p, (size_t)(end - p));
}

static void rvn_mm_sequence_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	static const struct { const char* arrow; uint8_t line, head; } arrows[] = {
		{ "<<-->>", RVN_MM_LINE_DOTTED, 2 }, { "<<->>", RVN_MM_LINE_SOLID, 2 },
		{ "-->>", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_ARROW }, { "->>", RVN_MM_LINE_SOLID, RVN_MM_HEAD_ARROW },
		{ "--x", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_CROSS }, { "-x", RVN_MM_LINE_SOLID, RVN_MM_HEAD_CROSS },
		{ "--)", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_OPEN }, { "-)", RVN_MM_LINE_SOLID, RVN_MM_HEAD_OPEN },
		{ "--\\", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_OPEN }, { "-\\", RVN_MM_LINE_SOLID, RVN_MM_HEAD_OPEN },
		{ "--/", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_OPEN }, { "-/", RVN_MM_LINE_SOLID, RVN_MM_HEAD_OPEN },
		{ "-->", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_NONE }, { "->", RVN_MM_LINE_SOLID, RVN_MM_HEAD_NONE }
	};
	rvn_mm_t* mm = r->mm;
	rvn_mm_event_t* event;
	char excerpt[32];
	const char* q;
	int created = R_FALSE;
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "create")) {
		created = R_TRUE;
		p = rvn_mm_skip(p + 6, end);
	}
	if (rvn_mm_word(p, end, "participant") || rvn_mm_word(p, end, "actor")) {
		int actor = rvn_mm_word(p, end, "actor");
		const char* name = rvn_mm_skip(p + (actor ? 5 : 11), end);
		const char* as = name;
		const char* name_end = end;
		const char* meta = rvn_mm_find(name, end, "@{");
		uint8_t shape = (uint8_t)(actor ? RVN_MM_ACTOR : RVN_MM_RECT);
		int index;
		if (meta) {
			const char* close = rvn_mm_find(meta + 2, end, "}");
			if (rvn_mm_find(meta, close ? close : end, "database")) shape = RVN_MM_CYLINDER;
			else if (rvn_mm_find(meta, close ? close : end, "actor")) shape = RVN_MM_ACTOR;
			end = meta;
			rvn_mm_trim(&name, &end);
			name_end = end;
		}
		/* "participant A as Alice" */
		while (as < end) {
			if (rvn_mm_space(*as) && rvn_mm_word(rvn_mm_skip(as, end), end, "as")) break;
			as++;
		}
		if (as < end) name_end = as;
		index = rvn_mm_participant(r, name, name_end);
		if (index < 0) {
			if (!mm->error) rvn_mm_error(r, "the name of the participant is missing");
			return;
		}
		mm->nodes[index].shape = shape;
		mm->nodes[index].declared = R_TRUE;
		if (as < end) {
			rvn_free(mm->nodes[index].label);
			mm->nodes[index].label = rvn_mm_label(rvn_mm_skip(as, end) + 2, end);
		}
		if (created) {
			event = rvn_mm_add_event(r, RVN_MM_EV_CREATE);
			if (event) event->from = index;
		}
		return;
	}
	if (rvn_mm_word(p, end, "destroy")) {
		int index = rvn_mm_participant(r, p + 7, end);
		if (index >= 0) {
			event = rvn_mm_add_event(r, RVN_MM_EV_DESTROY);
			if (event) event->from = index;
		}
		return;
	}
	if (rvn_mm_word(p, end, "links") || rvn_mm_word(p, end, "link") ||
		rvn_mm_word(p, end, "properties") || rvn_mm_word(p, end, "details")) return;
	if (rvn_mm_word(p, end, "title") || (rvn_mm_starts(p, end, "title") && end - p > 5 && p[5] == ':')) {
		rvn_free(mm->title);
		mm->title = rvn_mm_label(p[5] == ':' ? p + 6 : p + 5, end);
		return;
	}
	if (rvn_mm_word(p, end, "autonumber")) {
		const char* a = rvn_mm_skip(p + 10, end);
		event = rvn_mm_add_event(r, RVN_MM_EV_AUTONUMBER);
		if (!event) return;
		event->from = 1;
		event->to = 1;
		if (rvn_mm_word(a, end, "off")) event->from = 0;
		else if (a < end) {
			char* stop;
			long first = strtol(a, &stop, 10);
			if (stop > a) {
				event->from = (int)rvn_clampi((int)rvn_minf((float)first, 1e6f), 0, 1000000);
				a = rvn_mm_skip(stop, end);
				if (a < end) {
					long step = strtol(a, &stop, 10);
					if (stop > a) event->to = rvn_clampi((int)rvn_minf((float)step, 1e6f), 1, 1000000);
				}
			}
		}
		return;
	}
	if (rvn_mm_word(p, end, "activate") || rvn_mm_word(p, end, "deactivate")) {
		int activate = rvn_mm_word(p, end, "activate");
		int index = rvn_mm_participant(r, p + (activate ? 8 : 10), end);
		if (index < 0) {
			if (!mm->error) rvn_mm_error(r, "the participant to %s is missing", activate ? "activate" : "deactivate");
			return;
		}
		event = rvn_mm_add_event(r, activate ? RVN_MM_EV_ACTIVATE : RVN_MM_EV_DEACTIVATE);
		if (event) event->from = index;
		return;
	}
	if (rvn_mm_word(p, end, "box")) {
		/* box Aqua Group: a cluster that holds the participants declared inside */
		const char* a = rvn_mm_skip(p + 3, end);
		const char* word_end = a;
		rvn_color_t color = 0;
		int cluster;
		while (word_end < end && !rvn_mm_space(*word_end)) word_end++;
		if (rvn_strnicmp(a, "rgb", 3) == 0) {
			const char* close = memchr(a, ')', (size_t)(end - a));
			if (close) word_end = close + 1;
		}
		if (word_end > a && rvn_mm_parse_color(a, (int)(word_end - a), &color)) a = rvn_mm_skip(word_end, end);
		cluster = rvn_mm_add_cluster(r, rvn_strdup("box"), rvn_mm_label(a, end));
		if (cluster >= 0) {
			mm->clusters[cluster].style.fill = color;
			r->stack_kind[r->depth - 1] = 1;
		}
		return;
	}
	{
		static const char* const blocks[] = { "loop", "alt", "opt", "par", "critical", "break", "rect" };
		static const char* const sections[] = { "else", "and", "option" };
		size_t i;
		for (i = 0; i < RVN_COUNT_OF(blocks); i++) {
			if (rvn_mm_word(p, end, blocks[i])) {
				const char* text = rvn_mm_skip(p + strlen(blocks[i]), end);
				if (r->depth >= (int)RVN_COUNT_OF(r->stack)) {
					rvn_mm_error(r, "too many blocks inside each other");
					return;
				}
				event = rvn_mm_add_event(r, RVN_MM_EV_BLOCK);
				if (!event) return;
				event->extra = blocks[i];
				if (i == 6) {
					if (!rvn_mm_parse_color(text, (int)(end - text), &event->color)) event->color = 0;
				} else {
					event->text = rvn_mm_label(text, end);
				}
				r->stack_kind[r->depth] = 0;
				r->stack[r->depth++] = -1;
				return;
			}
		}
		for (i = 0; i < RVN_COUNT_OF(sections); i++) {
			if (rvn_mm_word(p, end, sections[i])) {
				if (r->depth <= 0 || r->stack_kind[r->depth - 1] != 0) {
					rvn_mm_error(r, "\"%s\" outside of a block", sections[i]);
					return;
				}
				event = rvn_mm_add_event(r, RVN_MM_EV_SECTION);
				if (!event) return;
				event->extra = sections[i];
				event->text = rvn_mm_label(p + strlen(sections[i]), end);
				return;
			}
		}
	}
	if (rvn_mm_word(p, end, "end")) {
		if (r->depth <= 0) {
			rvn_mm_error(r, "\"end\" without a block to close");
			return;
		}
		r->depth--;
		if (r->stack_kind[r->depth] == 0) rvn_mm_add_event(r, RVN_MM_EV_END);
		return;
	}
	if (rvn_mm_word(p, end, "note") || (end - p > 4 && rvn_strnicmp(p, "note", 4) == 0 && rvn_mm_space(p[4]))) {
		const char* a = rvn_mm_skip(p + 4, end);
		const char* colon = memchr(a, ':', (size_t)(end - a));
		int where;
		const char* names;
		const char* comma;
		if (rvn_mm_word(a, end, "left") || rvn_mm_word(a, end, "right")) {
			where = rvn_mm_word(a, end, "left") ? RVN_MM_NOTE_LEFT : RVN_MM_NOTE_RIGHT;
			a = rvn_mm_skip(a + (where == RVN_MM_NOTE_LEFT ? 4 : 5), end);
			if (!rvn_mm_word(a, end, "of")) {
				rvn_mm_error(r, "\"of\" is missing in the note");
				return;
			}
			names = a + 2;
		} else if (rvn_mm_word(a, end, "over")) {
			where = RVN_MM_NOTE_OVER;
			names = a + 4;
		} else {
			rvn_mm_error(r, "a note is \"left of\", \"right of\" or \"over\" a participant");
			return;
		}
		if (!colon) {
			rvn_mm_error(r, "\":\" and the text of the note are missing");
			return;
		}
		event = rvn_mm_add_event(r, RVN_MM_EV_NOTE);
		if (!event) return;
		event->line = (uint8_t)where;
		comma = memchr(names, ',', (size_t)(colon - names));
		event->from = rvn_mm_participant(r, names, comma ? comma : colon);
		event->to = comma ? rvn_mm_participant(r, comma + 1, colon) : event->from;
		if (event->from < 0 || event->to < 0) {
			if (!mm->error) rvn_mm_error(r, "the participant of the note is missing");
			return;
		}
		event->text = rvn_mm_label(colon + 1, end);
		return;
	}
	/* a message: A->>B: text */
	for (q = p; q < end; q++) {
		size_t i;
		for (i = 0; i < RVN_COUNT_OF(arrows); i++) {
			const char* arrow = arrows[i].arrow;
			size_t n = strlen(arrow);
			const char* to_start;
			const char* colon;
			int from, to;
			int8_t activation = 0;
			if (!rvn_mm_starts(q, end, arrow)) continue;
			from = rvn_mm_participant(r, p, q);
			if (from < 0) {
				if (!mm->error) rvn_mm_error(r, "the participant before \"%s\" is missing", arrow);
				return;
			}
			to_start = rvn_mm_skip(q + n, end);
			if (to_start < end && (*to_start == '+' || *to_start == '-')) {
				activation = (int8_t)(*to_start == '+' ? 1 : -1);
				to_start++;
			}
			colon = memchr(to_start, ':', (size_t)(end - to_start));
			to = rvn_mm_participant(r, to_start, colon ? colon : end);
			if (to < 0) {
				if (!mm->error) rvn_mm_error(r, "the participant after \"%s\" is missing", arrow);
				return;
			}
			event = rvn_mm_add_event(r, RVN_MM_EV_MESSAGE);
			if (!event) return;
			event->from = from;
			event->to = to;
			event->line = arrows[i].line;
			event->head = arrows[i].head;
			event->activation = activation;
			event->text = colon ? rvn_mm_label(colon + 1, end) : rvn_strdup("");
			return;
		}
	}
	rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
	rvn_mm_error(r, "unknown statement \"%s\"", excerpt);
}

/* ---------------------------------------------------------------------------
 *  Pies
 * ------------------------------------------------------------------------- */

static void rvn_mm_pie_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "showData")) {
		mm->show_data = R_TRUE;
		p = rvn_mm_skip(p + 8, end);
		if (p >= end) return;
	}
	if (rvn_mm_word(p, end, "title")) {
		rvn_free(mm->title);
		mm->title = rvn_mm_label(p + 5, end);
		return;
	}
	if (*p == '"' || *p == '\'') {
		const char* close = memchr(p + 1, *p, (size_t)(end - p - 1));
		const char* colon;
		char number[64];
		char* stop;
		double value;
		size_t n;
		rvn_mm_slice_t* slice;
		if (!close) {
			rvn_mm_error(r, "the quote is not closed");
			return;
		}
		colon = rvn_mm_skip(close + 1, end);
		if (colon >= end || *colon != ':') {
			rvn_mm_error(r, "\":\" and a value are missing after the label");
			return;
		}
		colon = rvn_mm_skip(colon + 1, end);
		n = rvn_minu((uint32_t)(end - colon), (uint32_t)sizeof(number) - 1u);
		memcpy(number, colon, n);
		number[n] = '\0';
		value = strtod(number, &stop);
		while (*stop && rvn_mm_space(*stop)) stop++;
		if (stop == number || *stop || !(value >= 0.0) || value > 1e300) {
			rvn_mm_error(r, "the value of the slice is not a positive number");
			return;
		}
		if (mm->slice_count >= 1000u) {
			rvn_mm_error(r, "too many slices");
			return;
		}
		RVN_ARRAY_RESERVE(mm->slices, mm->slice_cap, mm->slice_count + 1);
		slice = &mm->slices[mm->slice_count++];
		slice->label = rvn_mm_label(p + 1, close);
		slice->value = value;
		return;
	}
	{
		char excerpt[32];
		rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
		rvn_mm_error(r, "unknown statement \"%s\"", excerpt);
	}
}

/* ---------------------------------------------------------------------------
 *  Class diagrams
 * ------------------------------------------------------------------------- */

/* Appends a line to a heap-allocated newline-separated buffer (*dst), capped at RVN_MM_MAX_LABEL * 4. */
static void rvn_mm_append_line(char** dst, const char* text, size_t len) {
	rvn_text_t out = { NULL, 0, 0 };
	if (!text || len == 0) return;
	if (*dst && (*dst)[0]) {
		size_t cur = strlen(*dst);
		if (cur >= RVN_MM_MAX_LABEL * 4u) return;
		rvn_text_append(&out, *dst, cur);
		rvn_text_append(&out, "\n", 1);
	}
	if (len > RVN_MM_MAX_LABEL) len = RVN_MM_MAX_LABEL;
	rvn_text_append(&out, text, len);
	rvn_free(*dst);
	*dst = out.data;
}

/* Formats ~T~ generic syntax as <T> for display. */
static char* rvn_mm_format_generics(const char* s, const char* end) {
	rvn_text_t out = { NULL, 0, 0 };
	const char* p;
	int open = 0;
	rvn_mm_trim(&s, &end);
	for (p = s; p < end && out.length < RVN_MM_MAX_LABEL; p++) {
		if (*p == '~') {
			rvn_text_append(&out, open ? ">" : "<", 1);
			open = !open;
		} else {
			rvn_text_append(&out, p, 1);
		}
	}
	if (!out.data) rvn_text_append(&out, "", 0);
	return out.data;
}

/* Reads a class identifier (with optional ~Generic~ and :::class), returning end pointer or NULL. */
static const char* rvn_mm_read_class_id(rvn_mm_reader_t* r, const char* p, const char* end, int* index) {
	const char* start;
	const char* id_end;
	const char* q;
	const char* gen_end = NULL;
	p = rvn_mm_skip(p, end);
	if (p >= end) return NULL;
	if (*p == '`') {
		const char* close = memchr(p + 1, '`', (size_t)(end - p - 1));
		if (!close || close == p + 1) return NULL;
		start = p + 1;
		id_end = close;
		q = close + 1;
	} else {
		start = p;
		id_end = rvn_mm_read_id(p, end);
		while (id_end < end && *id_end == '.' && id_end + 1 < end && rvn_mm_id_char(id_end[1])) {
			id_end = rvn_mm_read_id(id_end + 1, end);
		}
		if (id_end == start) return NULL;
		q = id_end;
	}
	if (q < end && *q == '~') {
		const char* close = memchr(q + 1, '~', (size_t)(end - q - 1));
		if (close) {
			gen_end = close + 1;
			q = gen_end;
		}
	}
	*index = rvn_mm_node(r, start, (size_t)(id_end - start));
	if (*index < 0) return NULL;
	if (gen_end && !r->mm->nodes[*index].declared) {
		rvn_free(r->mm->nodes[*index].label);
		r->mm->nodes[*index].label = rvn_mm_format_generics(start, gen_end);
	}
	while (rvn_mm_starts(q, end, ":::")) {
		const char* name = q + 3;
		const char* name_end = name;
		while (name_end < end && (rvn_mm_id_char(*name_end) || *name_end == '-')) name_end++;
		if (name_end > name) rvn_mm_add_apply(r, *index, name, (size_t)(name_end - name), NULL);
		q = name_end;
	}
	return q;
}

static void rvn_mm_class_add_member(rvn_mm_t* mm, int idx, const char* p, const char* end) {
	rvn_mm_node_t* node;
	char* formatted;
	if (idx < 0 || (uint32_t)idx >= mm->node_count) return;
	node = &mm->nodes[idx];
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (rvn_mm_starts(p, end, "<<")) {
		const char* close = rvn_mm_find(p + 2, end, ">>");
		if (close) {
			rvn_free(node->stereotype);
			node->stereotype = rvn_strndup(p, (size_t)(close + 2 - p));
			return;
		}
	}
	formatted = rvn_mm_format_generics(p, end);
	if (strchr(formatted, '(') != NULL) rvn_mm_append_line(&node->methods, formatted, strlen(formatted));
	else rvn_mm_append_line(&node->fields, formatted, strlen(formatted));
	rvn_free(formatted);
}

static void rvn_mm_class_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	static const struct { const char* op; uint8_t line, hs, he; } rels[] = {
		{ "<|--", RVN_MM_LINE_SOLID, RVN_MM_HEAD_TRIANGLE, RVN_MM_HEAD_NONE },
		{ "--|>", RVN_MM_LINE_SOLID, RVN_MM_HEAD_NONE, RVN_MM_HEAD_TRIANGLE },
		{ "<|..", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_TRIANGLE, RVN_MM_HEAD_NONE },
		{ "..|>", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_NONE, RVN_MM_HEAD_TRIANGLE },
		{ "<-->", RVN_MM_LINE_SOLID, RVN_MM_HEAD_OPEN, RVN_MM_HEAD_OPEN },
		{ "<..>", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_OPEN, RVN_MM_HEAD_OPEN },
		{ "*--", RVN_MM_LINE_SOLID, RVN_MM_HEAD_DIAMOND, RVN_MM_HEAD_NONE },
		{ "--*", RVN_MM_LINE_SOLID, RVN_MM_HEAD_NONE, RVN_MM_HEAD_DIAMOND },
		{ "*..", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_DIAMOND, RVN_MM_HEAD_NONE },
		{ "..*", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_NONE, RVN_MM_HEAD_DIAMOND },
		{ "o--", RVN_MM_LINE_SOLID, RVN_MM_HEAD_DIAMOND_OPEN, RVN_MM_HEAD_NONE },
		{ "--o", RVN_MM_LINE_SOLID, RVN_MM_HEAD_NONE, RVN_MM_HEAD_DIAMOND_OPEN },
		{ "o..", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_DIAMOND_OPEN, RVN_MM_HEAD_NONE },
		{ "..o", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_NONE, RVN_MM_HEAD_DIAMOND_OPEN },
		{ "<--", RVN_MM_LINE_SOLID, RVN_MM_HEAD_OPEN, RVN_MM_HEAD_NONE },
		{ "-->", RVN_MM_LINE_SOLID, RVN_MM_HEAD_NONE, RVN_MM_HEAD_OPEN },
		{ "<..", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_OPEN, RVN_MM_HEAD_NONE },
		{ "..>", RVN_MM_LINE_DOTTED, RVN_MM_HEAD_NONE, RVN_MM_HEAD_OPEN },
		{ "--",  RVN_MM_LINE_SOLID, RVN_MM_HEAD_NONE, RVN_MM_HEAD_NONE },
		{ "..",  RVN_MM_LINE_DOTTED, RVN_MM_HEAD_NONE, RVN_MM_HEAD_NONE }
	};
	rvn_mm_t* mm = r->mm;
	char excerpt[32];
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (r->in_class >= 0) {
		if (*p == '}') {
			r->in_class = -1;
			return;
		}
		rvn_mm_class_add_member(mm, r->in_class, p, end);
		return;
	}
	if (*p == '}') {
		if (r->depth <= 0) rvn_mm_error(r, "\"}\" without a namespace or class to close");
		else r->depth--;
		return;
	}
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "title")) {
		rvn_free(mm->title);
		mm->title = rvn_mm_label(p + 5, end);
		return;
	}
	if (rvn_mm_word(p, end, "direction")) {
		char dir = rvn_mm_direction(rvn_mm_skip(p + 9, end), end);
		if (!dir) rvn_mm_error(r, "unknown direction (TB, TD, BT, LR or RL)");
		else if (r->depth == 0) mm->direction = dir;
		return;
	}
	if (rvn_mm_word(p, end, "classDef")) { rvn_mm_style_statement(r, p + 8, end, 0); return; }
	if (rvn_mm_word(p, end, "class")) {
		/* "class Name { ... }", "class Name["Label"]", or CSS "class a,b styleName" */
		const char* q = rvn_mm_skip(p + 5, end);
		const char* brace = memchr(q, '{', (size_t)(end - q));
		const char* bracket = memchr(q, '[', (size_t)(end - q));
		int idx = -1;
		const char* after;
		/* CSS class assignment: "class A,B cssClass" (no '{', no '[', two space-separated tokens, not a single class decl) */
		if (!brace && !bracket) {
			const char* sp = q;
			while (sp < end && !rvn_mm_space(*sp)) sp++;
			if (sp < end && rvn_mm_skip(sp, end) < end && memchr(q, ',', (size_t)(sp - q)) != NULL) {
				rvn_mm_style_statement(r, p + 5, end, 1);
				return;
			}
			if (sp < end) {
				const char* second = rvn_mm_skip(sp, end);
				const char* second_end = second;
				while (second_end < end && !rvn_mm_space(*second_end) && *second_end != ';') second_end++;
				/* check if second token is an existing classDef name */
				if (second_end > second && rvn_mm_skip(second_end, end) == end) {
					uint32_t ci;
					for (ci = 0; ci < r->class_count; ci++) {
						if (strlen(r->classes[ci].name) == (size_t)(second_end - second) &&
							memcmp(r->classes[ci].name, second, (size_t)(second_end - second)) == 0) {
							rvn_mm_style_statement(r, p + 5, end, 1);
							return;
						}
					}
				}
			}
		}
		after = rvn_mm_read_class_id(r, q, end, &idx);
		if (!after) {
			if (!mm->error) rvn_mm_error(r, "class name is missing");
			return;
		}
		mm->nodes[idx].declared = R_TRUE;
		after = rvn_mm_skip(after, end);
		if (after < end && *after == '[') {
			const char* close = memchr(after + 1, ']', (size_t)(end - after - 1));
			if (close) {
				rvn_free(mm->nodes[idx].label);
				mm->nodes[idx].label = rvn_mm_label(after + 1, close);
				after = rvn_mm_skip(close + 1, end);
			}
		}
		if (after < end && *after == '{') {
			const char* close = memchr(after + 1, '}', (size_t)(end - after - 1));
			if (close) {
				if (close > after + 1) rvn_mm_class_add_member(mm, idx, after + 1, close);
			} else {
				r->in_class = idx;
			}
		}
		return;
	}
	if (rvn_mm_word(p, end, "style")) { rvn_mm_style_statement(r, p + 5, end, 2); return; }
	if (rvn_mm_word(p, end, "linkStyle")) { rvn_mm_link_style_statement(r, p + 9, end); return; }
	if (rvn_mm_word(p, end, "click") || rvn_mm_word(p, end, "callback") || rvn_mm_word(p, end, "link")) return;
	if (rvn_mm_word(p, end, "namespace")) {
		const char* q = rvn_mm_skip(p + 9, end);
		const char* brace = memchr(q, '{', (size_t)(end - q));
		const char* name_end = brace ? brace : end;
		char* name;
		rvn_mm_trim(&q, &name_end);
		if (name_end <= q) {
			rvn_mm_error(r, "namespace name is missing");
			return;
		}
		name = rvn_strndup(q, (size_t)(name_end - q));
		rvn_mm_add_cluster(r, name, rvn_strdup(name));
		return;
	}
	if (rvn_mm_starts(p, end, "<<")) {
		/* <<interface>> ClassName */
		const char* close = rvn_mm_find(p + 2, end, ">>");
		int idx = -1;
		if (!close) {
			rvn_mm_error(r, "\"<<\" is not closed by \">>\"");
			return;
		}
		if (!rvn_mm_read_class_id(r, close + 2, end, &idx)) {
			if (!mm->error) rvn_mm_error(r, "class name is missing after stereotype");
			return;
		}
		rvn_free(mm->nodes[idx].stereotype);
		mm->nodes[idx].stereotype = rvn_strndup(p, (size_t)(close + 2 - p));
		return;
	}
	if (rvn_mm_word(p, end, "note")) {
		const char* q = rvn_mm_skip(p + 4, end);
		int target = -1;
		const char* quote;
		if (rvn_mm_word(q, end, "for")) {
			q = rvn_mm_read_class_id(r, q + 3, end, &target);
			if (!q) {
				if (!mm->error) rvn_mm_error(r, "class name is missing in note");
				return;
			}
			q = rvn_mm_skip(q, end);
		}
		quote = q;
		if (target >= 0) {
			rvn_mm_add_note(r, target, 0, quote, (size_t)(end - quote));
		} else {
			char nname[32];
			int note;
			snprintf(nname, sizeof(nname), "note%d", r->counter++);
			note = rvn_mm_node(r, nname, strlen(nname));
			if (note >= 0) {
				rvn_free(mm->nodes[note].label);
				mm->nodes[note].label = rvn_mm_label(quote, end);
				mm->nodes[note].shape = RVN_MM_NOTE;
				mm->nodes[note].declared = R_TRUE;
			}
		}
		return;
	}

	/* Relationship: ClassA ["1"] <op> ["0..*"] ClassB [: label] */
	{
		const char* op_pos = NULL;
		size_t op_idx = 0;
		const char* scan;
		char in_q = 0;
		const char* colon_outside = NULL;
		for (scan = p; scan < end; scan++) {
			if (in_q) {
				if (*scan == in_q) in_q = 0;
				continue;
			}
			if (*scan == '"' || *scan == '`') { in_q = *scan; continue; }
			if (*scan == ':' && (scan + 1 >= end || scan[1] != ':') && (scan == p || scan[-1] != ':')) {
				if (!colon_outside) colon_outside = scan;
				break;
			}
			{
				size_t k;
				for (k = 0; k < RVN_COUNT_OF(rels); k++) {
					size_t n = strlen(rels[k].op);
					if (rvn_mm_starts(scan, end, rels[k].op)) {
						/* make sure we didn't match inside an identifier for o-- / *-- */
						if ((rels[k].op[0] == 'o') && scan > p && rvn_mm_id_char(scan[-1])) continue;
						if ((rels[k].op[n - 1] == 'o') && scan + n < end && rvn_mm_id_char(scan[n])) continue;
						op_pos = scan;
						op_idx = k;
						break;
					}
				}
				if (op_pos) break;
			}
		}
		if (op_pos) {
			int from = -1, to = -1, e;
			const char* left_end = op_pos;
			const char* right_start = op_pos + strlen(rels[op_idx].op);
			const char* right_end = end;
			const char* colon = NULL;
			char* lcard = NULL;
			char* rcard = NULL;
			const char* q;
			/* find ':' label after right_start (outside quotes) */
			in_q = 0;
			for (scan = right_start; scan < end; scan++) {
				if (in_q) { if (*scan == in_q) in_q = 0; continue; }
				if (*scan == '"' || *scan == '`') { in_q = *scan; continue; }
				if (*scan == ':' && (scan + 1 >= end || scan[1] != ':') && (scan == right_start || scan[-1] != ':')) {
					colon = scan;
					right_end = scan;
					break;
				}
			}
			/* left: ClassA ["card"] */
			q = rvn_mm_read_class_id(r, p, left_end, &from);
			if (!q) {
				if (!mm->error) rvn_mm_error(r, "class name before \"%s\" is missing", rels[op_idx].op);
				return;
			}
			q = rvn_mm_skip(q, left_end);
			if (q < left_end && *q == '"') {
				const char* close = memchr(q + 1, '"', (size_t)(left_end - q - 1));
				if (close) lcard = rvn_mm_label(q + 1, close);
			}
			/* right: ["card"] ClassB */
			q = rvn_mm_skip(right_start, right_end);
			if (q < right_end && *q == '"') {
				const char* close = memchr(q + 1, '"', (size_t)(right_end - q - 1));
				if (close) {
					rcard = rvn_mm_label(q + 1, close);
					q = rvn_mm_skip(close + 1, right_end);
				}
			}
			if (!rvn_mm_read_class_id(r, q, right_end, &to)) {
				rvn_free(lcard);
				rvn_free(rcard);
				if (!mm->error) rvn_mm_error(r, "class name after \"%s\" is missing", rels[op_idx].op);
				return;
			}
			e = rvn_mm_add_edge(r, from, to);
			if (e >= 0) {
				mm->edges[e].line = rels[op_idx].line;
				mm->edges[e].head_start = rels[op_idx].hs;
				mm->edges[e].head_end = rels[op_idx].he;
				mm->edges[e].label_start = lcard;
				mm->edges[e].label_end = rcard;
				if (colon) {
					char* lbl = rvn_mm_label(colon + 1, end);
					if (lbl[0]) mm->edges[e].label = lbl;
					else rvn_free(lbl);
				}
			} else {
				rvn_free(lcard);
				rvn_free(rcard);
			}
			return;
		}
		/* Inline member: ClassName : +int x */
		if (colon_outside) {
			int idx = -1;
			const char* q = rvn_mm_read_class_id(r, p, colon_outside, &idx);
			if (q && rvn_mm_skip(q, colon_outside) == colon_outside) {
				rvn_mm_class_add_member(mm, idx, colon_outside + 1, end);
				return;
			}
		}
	}
	rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
	rvn_mm_error(r, "unknown statement \"%s\"", excerpt);
}

/* ---------------------------------------------------------------------------
 *  Entity-relationship diagrams
 * ------------------------------------------------------------------------- */

static const char* rvn_mm_read_er_entity(rvn_mm_reader_t* r, const char* p, const char* end, int* index) {
	const char* start;
	const char* id_end;
	const char* q;
	p = rvn_mm_skip(p, end);
	if (p >= end) return NULL;
	if (*p == '"') {
		const char* close = memchr(p + 1, '"', (size_t)(end - p - 1));
		if (!close || close == p + 1) return NULL;
		start = p + 1;
		id_end = close;
		q = close + 1;
	} else {
		start = p;
		id_end = rvn_mm_read_id(p, end);
		if (id_end == start) return NULL;
		q = id_end;
	}
	*index = rvn_mm_node(r, start, (size_t)(id_end - start));
	if (*index < 0) return NULL;
	if (q < end && *q == '[') {
		const char* close = memchr(q + 1, ']', (size_t)(end - q - 1));
		if (close) {
			rvn_free(r->mm->nodes[*index].label);
			r->mm->nodes[*index].label = rvn_mm_label(q + 1, close);
			r->mm->nodes[*index].declared = R_TRUE;
			q = close + 1;
		}
	}
	return q;
}

static uint8_t rvn_mm_er_card(const char* s, size_t n) {
	if (n == 2) {
		if (memcmp(s, "||", 2) == 0) return RVN_MM_HEAD_ER_ONE;
		if (memcmp(s, "|o", 2) == 0 || memcmp(s, "o|", 2) == 0) return RVN_MM_HEAD_ER_ZERO_ONE;
		if (memcmp(s, "}|", 2) == 0 || memcmp(s, "|{", 2) == 0) return RVN_MM_HEAD_ER_MANY;
		if (memcmp(s, "}o", 2) == 0 || memcmp(s, "o{", 2) == 0) return RVN_MM_HEAD_ER_ZERO_MANY;
	}
	return RVN_MM_HEAD_NONE;
}

static void rvn_mm_er_add_attr(rvn_mm_t* mm, int idx, const char* p, const char* end) {
	rvn_mm_node_t* node;
	const char* t0;
	const char* t1;
	const char* n0;
	const char* n1;
	const char* k0 = NULL;
	const char* k1 = NULL;
	const char* c0 = NULL;
	const char* c1 = NULL;
	rvn_text_t row = { NULL, 0, 0 };
	if (idx < 0 || (uint32_t)idx >= mm->node_count) return;
	node = &mm->nodes[idx];
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	/* type */
	t0 = p;
	while (p < end && !rvn_mm_space(*p)) p++;
	t1 = p;
	p = rvn_mm_skip(p, end);
	/* name */
	n0 = p;
	while (p < end && !rvn_mm_space(*p)) p++;
	n1 = p;
	p = rvn_mm_skip(p, end);
	/* optional PK/FK/UK keys (before any quoted comment) */
	if (p < end && *p != '"') {
		k0 = p;
		while (p < end && *p != '"') p++;
		k1 = p;
		rvn_mm_trim(&k0, &k1);
	}
	/* optional "comment" */
	if (p < end && *p == '"') {
		const char* close = memchr(p + 1, '"', (size_t)(end - p - 1));
		c0 = p + 1;
		c1 = close ? close : end;
	}
	rvn_text_append(&row, t0, (size_t)(t1 - t0));
	rvn_text_append(&row, "\t", 1);
	if (n1 > n0) rvn_text_append(&row, n0, (size_t)(n1 - n0));
	rvn_text_append(&row, "\t", 1);
	if (k0 && k1 > k0) rvn_text_append(&row, k0, (size_t)(k1 - k0));
	rvn_text_append(&row, "\t", 1);
	if (c0 && c1 > c0) rvn_text_append(&row, c0, (size_t)(c1 - c0));
	rvn_mm_append_line(&node->fields, row.data, row.length);
	rvn_free(row.data);
}

static void rvn_mm_er_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	char excerpt[32];
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (r->in_er >= 0) {
		if (*p == '}') {
			r->in_er = -1;
			return;
		}
		rvn_mm_er_add_attr(mm, r->in_er, p, end);
		return;
	}
	if (*p == '}') {
		rvn_mm_error(r, "\"}\" without an entity to close");
		return;
	}
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "title")) {
		rvn_free(mm->title);
		mm->title = rvn_mm_label(p + 5, end);
		return;
	}
	if (rvn_mm_word(p, end, "direction")) {
		char dir = rvn_mm_direction(rvn_mm_skip(p + 9, end), end);
		if (!dir) rvn_mm_error(r, "unknown direction (TB, TD, BT, LR or RL)");
		else mm->direction = dir;
		return;
	}
	if (rvn_mm_word(p, end, "classDef")) { rvn_mm_style_statement(r, p + 8, end, 0); return; }
	if (rvn_mm_word(p, end, "class")) { rvn_mm_style_statement(r, p + 5, end, 1); return; }
	if (rvn_mm_word(p, end, "style")) { rvn_mm_style_statement(r, p + 5, end, 2); return; }

	/* Relationship: ENTITY1 <lcard>(--|..)<rcard> ENTITY2 [: label] */
	{
		const char* scan;
		char in_q = 0;
		for (scan = p + 2; scan + 3 < end; scan++) {
			if (in_q) { if (*scan == in_q) in_q = 0; continue; }
			if (*scan == '"') { in_q = '"'; continue; }
			if ((scan[0] == '-' && scan[1] == '-') || (scan[0] == '.' && scan[1] == '.')) {
				uint8_t hs = rvn_mm_er_card(scan - 2, 2);
				uint8_t he = rvn_mm_er_card(scan + 2, 2);
				if (hs != RVN_MM_HEAD_NONE && he != RVN_MM_HEAD_NONE) {
					int from = -1, to = -1, e;
					const char* left_end = scan - 2;
					const char* right_start = scan + 4;
					const char* colon = NULL;
					const char* right_end = end;
					const char* q;
					in_q = 0;
					for (q = right_start; q < end; q++) {
						if (in_q) { if (*q == in_q) in_q = 0; continue; }
						if (*q == '"') { in_q = '"'; continue; }
						if (*q == ':') { colon = q; right_end = q; break; }
					}
					if (!rvn_mm_read_er_entity(r, p, left_end, &from)) {
						if (!mm->error) rvn_mm_error(r, "left entity is missing");
						return;
					}
					if (!rvn_mm_read_er_entity(r, right_start, right_end, &to)) {
						if (!mm->error) rvn_mm_error(r, "right entity is missing");
						return;
					}
					e = rvn_mm_add_edge(r, from, to);
					if (e >= 0) {
						mm->edges[e].line = (uint8_t)(scan[0] == '.' ? RVN_MM_LINE_DOTTED : RVN_MM_LINE_SOLID);
						mm->edges[e].head_start = hs;
						mm->edges[e].head_end = he;
						if (colon) {
							char* lbl = rvn_mm_label(colon + 1, end);
							if (lbl[0]) mm->edges[e].label = lbl;
							else rvn_free(lbl);
						}
					}
					return;
				}
			}
		}
	}

	/* Entity block or standalone entity: CUSTOMER { ... } or CUSTOMER["Label"] */
	{
		int idx = -1;
		const char* after = rvn_mm_read_er_entity(r, p, end, &idx);
		if (after) {
			after = rvn_mm_skip(after, end);
			if (after < end && *after == '{') {
				const char* close = memchr(after + 1, '}', (size_t)(end - after - 1));
				if (close) {
					if (close > after + 1) rvn_mm_er_add_attr(mm, idx, after + 1, close);
				} else {
					r->in_er = idx;
				}
				return;
			}
			if (after == end) return;
		}
	}
	rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
	rvn_mm_error(r, "unknown statement \"%s\"", excerpt);
}

/* ---------------------------------------------------------------------------
 *  Gantt charts
 * ------------------------------------------------------------------------- */

static double rvn_mm_ymd_to_jdn(int y, int m, int d) {
	int a = (14 - m) / 12;
	int yy = y + 4800 - a;
	int mm = m + 12 * a - 3;
	return (double)(d + (153 * mm + 2) / 5 + 365 * yy + yy / 4 - yy / 100 + yy / 400 - 32045);
}

static int rvn_mm_parse_int_field(const char* p, const char* end, int* out, const char** next) {
	int v = 0, digits = 0;
	while (p < end && isdigit((unsigned char)*p) && digits < 6) {
		v = v * 10 + (*p - '0');
		p++;
		digits++;
	}
	if (digits == 0) return R_FALSE;
	*out = v;
	*next = p;
	return R_TRUE;
}

/* Reads YYYY-MM-DD, YYYY/MM/DD, DD-MM-YYYY, or MM/DD/YYYY (with optional HH:mm[:ss]). */
static int rvn_mm_parse_gantt_date(const char* p, const char* end, const char* fmt, double* out_day) {
	int a = 0, b = 0, c = 0, y = 0, m = 0, d = 0;
	int hh = 0, mn = 0, ss = 0;
	char sep;
	const char* q;
	rvn_mm_trim(&p, &end);
	if (!rvn_mm_parse_int_field(p, end, &a, &q)) return R_FALSE;
	if (q >= end || (*q != '-' && *q != '/' && *q != '.')) return R_FALSE;
	sep = *q++;
	if (!rvn_mm_parse_int_field(q, end, &b, &q)) return R_FALSE;
	if (q >= end || *q != sep) return R_FALSE;
	q++;
	if (!rvn_mm_parse_int_field(q, end, &c, &q)) return R_FALSE;
	if (a >= 1900 && a <= 2200) {
		y = a; m = b; d = c;
	} else if (c >= 1900 && c <= 2200) {
		int month_first = fmt && (rvn_strnicmp(fmt, "MM", 2) == 0);
		if (month_first || (b > 12 && a <= 12)) {
			m = a; d = b; y = c;
		} else {
			d = a; m = b; y = c;
		}
	} else {
		return R_FALSE;
	}
	if (y < 1900 || y > 2200 || m < 1 || m > 12 || d < 1 || d > 31) return R_FALSE;
	if (q < end) {
		if (*q == ' ' || *q == 'T' || *q == 't') {
			q++;
			if (!rvn_mm_parse_int_field(q, end, &hh, &q)) return R_FALSE;
			if (q < end && *q == ':') {
				q++;
				if (!rvn_mm_parse_int_field(q, end, &mn, &q)) return R_FALSE;
				if (q < end && *q == ':') {
					q++;
					if (!rvn_mm_parse_int_field(q, end, &ss, &q)) return R_FALSE;
				}
			}
			if (hh < 0 || hh > 23 || mn < 0 || mn > 59 || ss < 0 || ss > 59) return R_FALSE;
		}
		if (q != end) return R_FALSE;
	}
	*out_day = rvn_mm_ymd_to_jdn(y, m, d) + ((double)hh * 3600.0 + (double)mn * 60.0 + (double)ss) / 86400.0;
	return R_TRUE;
}

/* Reads a duration like 5d, 2w, 12h, 30m, 45s. */
static int rvn_mm_parse_gantt_duration(const char* p, const char* end, double* out_days) {
	char buf[48];
	char* stop = NULL;
	double val, scale = 0.0;
	size_t n;
	rvn_mm_trim(&p, &end);
	if (p >= end || !isdigit((unsigned char)*p)) return R_FALSE;
	n = rvn_minu((uint32_t)(end - p), (uint32_t)sizeof(buf) - 1u);
	memcpy(buf, p, n);
	buf[n] = '\0';
	val = strtod(buf, &stop);
	if (stop == buf || !(val >= 0.0) || val > 1e8) return R_FALSE;
	if (stop[0] == '\0' || stop[1] != '\0') return R_FALSE;
	switch (stop[0]) {
		case 'd': case 'D': scale = 1.0; break;
		case 'w': case 'W': scale = 7.0; break;
		case 'h': case 'H': scale = 1.0 / 24.0; break;
		case 'm': case 'M': scale = 1.0 / 1440.0; break;
		case 's': case 'S': scale = 1.0 / 86400.0; break;
		default: return R_FALSE;
	}
	val *= scale;
	if (val > 36500.0) val = 36500.0;
	*out_days = val;
	return R_TRUE;
}

static void rvn_mm_gantt_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	const char* colon;
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "title")) {
		rvn_free(mm->title);
		mm->title = rvn_mm_label(p + 5, end);
		return;
	}
	if (rvn_mm_word(p, end, "dateFormat")) {
		const char* s = rvn_mm_skip(p + 10, end);
		rvn_free(mm->date_format);
		mm->date_format = rvn_strndup(s, (size_t)(end - s));
		return;
	}
	if (rvn_mm_word(p, end, "axisFormat")) {
		const char* s = rvn_mm_skip(p + 10, end);
		rvn_free(mm->axis_format);
		mm->axis_format = rvn_strndup(s, (size_t)(end - s));
		return;
	}
	if (rvn_mm_word(p, end, "excludes")) {
		const char* s = rvn_mm_skip(p + 8, end);
		const char* q = s;
		while (q < end) {
			if ((size_t)(end - q) >= 8 && rvn_strnicmp(q, "weekends", 8) == 0) {
				mm->excludes_weekends = R_TRUE;
				break;
			}
			q++;
		}
		return;
	}
	if (rvn_mm_word(p, end, "todayMarker")) {
		const char* s = rvn_mm_skip(p + 11, end);
		if (rvn_mm_word(s, end, "off")) {
			mm->today_marker_off = R_TRUE;
		} else {
			rvn_mm_style_t st;
			memset(&st, 0, sizeof(st));
			rvn_mm_parse_style(s, end, &st);
			if (rvn_color_a(st.stroke)) mm->today_marker_color = st.stroke;
			else if (rvn_color_a(st.fill)) mm->today_marker_color = st.fill;
			else rvn_mm_parse_color(s, (int)(end - s), &mm->today_marker_color);
		}
		return;
	}
	if (rvn_mm_word(p, end, "tickInterval") || rvn_mm_word(p, end, "weekday") || rvn_mm_word(p, end, "weekend") ||
		rvn_mm_word(p, end, "inclusiveEndDates") || rvn_mm_word(p, end, "topAxis")) {
		return;
	}
	if (rvn_mm_word(p, end, "section")) {
		const char* title = rvn_mm_skip(p + 7, end);
		char sid[32];
		rvn_mm_cluster_t* cl;
		if (mm->cluster_count >= 500u) {
			rvn_mm_error(r, "too many sections");
			return;
		}
		snprintf(sid, sizeof(sid), "section%u", mm->cluster_count);
		RVN_ARRAY_RESERVE(mm->clusters, mm->cluster_cap, mm->cluster_count + 1);
		cl = &mm->clusters[mm->cluster_count];
		memset(cl, 0, sizeof(*cl));
		cl->id = rvn_strdup(sid);
		cl->title = rvn_mm_label(title, end);
		cl->parent = -1;
		r->gantt_section = (int)mm->cluster_count++;
		return;
	}
	/* Task line: <label> : <tags/id/start/duration> */
	colon = memchr(p, ':', (size_t)(end - p));
	if (!colon) {
		char excerpt[32];
		rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
		rvn_mm_error(r, "unknown statement \"%s\"", excerpt);
		return;
	}
	{
		const char* lstart = p;
		const char* lend = colon;
		const char* q = colon + 1;
		rvn_mm_gantt_task_t* task;
		int idx;
		rvn_mm_trim(&lstart, &lend);
		if (lstart >= lend) {
			rvn_mm_error(r, "the task has no label");
			return;
		}
		if (mm->task_count >= RVN_MM_MAX_NODES) {
			rvn_mm_error(r, "too many tasks");
			return;
		}
		RVN_ARRAY_RESERVE(mm->tasks, mm->task_cap, mm->task_count + 1);
		idx = (int)mm->task_count++;
		task = &mm->tasks[idx];
		memset(task, 0, sizeof(*task));
		task->label = rvn_mm_label(lstart, lend);
		task->section = r->gantt_section;
		task->duration_days = -1.0;

		/* Parse comma-separated metadata tokens */
		while (q < end) {
			const char* comma = memchr(q, ',', (size_t)(end - q));
			const char* ts = q;
			const char* te = comma ? comma : end;
			double val = 0.0;
			q = comma ? comma + 1 : end;
			rvn_mm_trim(&ts, &te);
			if (ts >= te) continue;
			if (te - ts == 4 && rvn_strnicmp(ts, "done", 4) == 0) {
				task->flags |= RVN_MM_GANTT_DONE;
			} else if (te - ts == 6 && rvn_strnicmp(ts, "active", 6) == 0) {
				task->flags |= RVN_MM_GANTT_ACTIVE;
			} else if (te - ts == 4 && rvn_strnicmp(ts, "crit", 4) == 0) {
				task->flags |= RVN_MM_GANTT_CRIT;
			} else if ((te - ts == 9 && rvn_strnicmp(ts, "milestone", 9) == 0) || (te - ts == 4 && rvn_strnicmp(ts, "vert", 4) == 0)) {
				task->flags |= RVN_MM_GANTT_MILESTONE;
			} else if (te - ts > 6 && rvn_strnicmp(ts, "after", 5) == 0 && rvn_mm_space(ts[5])) {
				const char* dep = rvn_mm_skip(ts + 5, te);
				if (dep < te) {
					rvn_free(task->after_ids);
					task->after_ids = rvn_strndup(dep, (size_t)(te - dep));
				}
			} else if (te - ts > 6 && rvn_strnicmp(ts, "until", 5) == 0 && rvn_mm_space(ts[5])) {
				/* accepted cleanly */
			} else if (rvn_mm_parse_gantt_date(ts, te, mm->date_format, &val)) {
				if (!task->has_start && !task->after_ids) {
					task->start_day = val;
					task->has_start = 1;
				} else if (!task->has_end) {
					task->end_day = val;
					task->has_end = 1;
				}
			} else if (rvn_mm_parse_gantt_duration(ts, te, &val)) {
				task->duration_days = val;
			} else if (!task->id && !task->has_start && !task->after_ids) {
				/* task identifier (single token without spaces) */
				const char* k = ts;
				int has_space = 0;
				while (k < te) {
					if (rvn_mm_space(*k)) { has_space = 1; break; }
					k++;
				}
				if (!has_space) task->id = rvn_strndup(ts, (size_t)(te - ts));
			}
		}
		if (!task->id) {
			char auto_id[32];
			snprintf(auto_id, sizeof(auto_id), "task%d", idx);
			task->id = rvn_strdup(auto_id);
		}
		/* Mirror task in mm->nodes for Rmermaid_view_get_node inspection */
		{
			int node_idx = rvn_mm_node(r, task->id, strlen(task->id));
			if (node_idx >= 0) {
				rvn_free(mm->nodes[node_idx].label);
				mm->nodes[node_idx].label = rvn_strdup(task->label);
				mm->nodes[node_idx].cluster = task->section;
				mm->nodes[node_idx].shape = (task->flags & RVN_MM_GANTT_MILESTONE) ? RVN_MM_RHOMBUS : RVN_MM_ROUND;
				mm->nodes[node_idx].declared = 1;
			}
		}
	}
}

static double rvn_mm_gantt_skip_weekend(double day) {
	int jdn = (int)floor(day);
	int dow = ((jdn % 7) + 7) % 7;
	if (dow == 5) return (double)(jdn + 2);
	if (dow == 6) return (double)(jdn + 1);
	return day;
}

static double rvn_mm_gantt_add_workdays(double start, double dur) {
	double cur = rvn_mm_gantt_skip_weekend(start);
	int whole;
	double frac;
	if (dur <= 0.0) return cur;
	if (dur > 3650.0) return cur + dur * 1.4;
	whole = (int)floor(dur);
	frac = dur - (double)whole;
	while (whole > 0) {
		cur += 1.0;
		cur = rvn_mm_gantt_skip_weekend(cur);
		whole--;
	}
	return cur + frac;
}

static int rvn_mm_gantt_find_task(const rvn_mm_t* mm, const char* id, size_t len) {
	uint32_t i;
	for (i = 0; i < mm->task_count; i++) {
		if (mm->tasks[i].id && strlen(mm->tasks[i].id) == len && memcmp(mm->tasks[i].id, id, len) == 0) return (int)i;
	}
	return -1;
}

/* Resolves start/end dates for all Gantt tasks and builds dependency edges in mm->edges. */
static void rvn_mm_resolve_gantt(rvn_mm_t* mm) {
	double anchor = rvn_mm_ymd_to_jdn(2025, 1, 1);
	int has_anchor = 0;
	uint32_t i;
	int pass;
	if (mm->task_count == 0) return;
	for (i = 0; i < mm->task_count; i++) {
		if (mm->tasks[i].has_start) {
			if (!has_anchor || mm->tasks[i].start_day < anchor) {
				anchor = mm->tasks[i].start_day;
				has_anchor = 1;
			}
		}
	}
	for (pass = 0; pass < 4; pass++) {
		double prev_end = anchor;
		for (i = 0; i < mm->task_count; i++) {
			rvn_mm_gantt_task_t* t = &mm->tasks[i];
			double dur = t->duration_days >= 0.0 ? t->duration_days : ((t->flags & RVN_MM_GANTT_MILESTONE) ? 0.0 : 1.0);
			if (t->after_ids && t->after_ids[0]) {
				const char* p = t->after_ids;
				const char* end = p + strlen(p);
				double latest = -1e18;
				int found = 0;
				while (p < end) {
					const char* s;
					p = rvn_mm_skip(p, end);
					s = p;
					while (p < end && !rvn_mm_space(*p)) p++;
					if (p > s) {
						int dep = rvn_mm_gantt_find_task(mm, s, (size_t)(p - s));
						if (dep >= 0 && dep != (int)i) {
							if (!found || mm->tasks[dep].end_day > latest) latest = mm->tasks[dep].end_day;
							found = 1;
							if (pass == 0 && mm->edge_count < RVN_MM_MAX_EDGES) {
								RVN_ARRAY_RESERVE(mm->edges, mm->edge_cap, mm->edge_count + 1);
								{
									rvn_mm_edge_t* e = &mm->edges[mm->edge_count++];
									memset(e, 0, sizeof(*e));
									e->from = dep;
									e->to = (int)i;
									e->line = RVN_MM_LINE_SOLID;
									e->head_end = RVN_MM_HEAD_ARROW;
									e->length = 1;
								}
							}
						}
					}
				}
				t->start_day = found ? latest : prev_end;
			} else if (!t->has_start) {
				t->start_day = prev_end;
			}
			if (mm->excludes_weekends && !(t->flags & RVN_MM_GANTT_MILESTONE)) {
				t->start_day = rvn_mm_gantt_skip_weekend(t->start_day);
			}
			if (t->has_end) {
				if (t->end_day < t->start_day) t->end_day = t->start_day;
			} else if (t->flags & RVN_MM_GANTT_MILESTONE) {
				t->end_day = t->start_day;
			} else if (mm->excludes_weekends) {
				t->end_day = rvn_mm_gantt_add_workdays(t->start_day, dur);
			} else {
				t->end_day = t->start_day + dur;
			}
			prev_end = t->end_day;
		}
	}
}

/* ---------------------------------------------------------------------------
 *  XY charts (xychart-beta / xychart)
 * ------------------------------------------------------------------------- */

static int rvn_mm_parse_double(const char* p, const char* end, double* out) {
	char buf[64];
	char* stop = NULL;
	double v;
	size_t n;
	rvn_mm_trim(&p, &end);
	if (p >= end) return R_FALSE;
	n = rvn_minu((uint32_t)(end - p), (uint32_t)sizeof(buf) - 1u);
	memcpy(buf, p, n);
	buf[n] = '\0';
	v = strtod(buf, &stop);
	while (*stop && rvn_mm_space(*stop)) stop++;
	if (stop == buf || *stop || !(v >= -1e12 && v <= 1e12)) return R_FALSE;
	*out = v;
	return R_TRUE;
}

static void rvn_mm_xy_parse_axis(rvn_mm_reader_t* r, int is_y, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	const char* bracket;
	const char* arrow;
	const char* title_end = end;
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	bracket = !is_y ? memchr(p, '[', (size_t)(end - p)) : NULL;
	arrow = rvn_mm_find(p, end, "-->");

	/* Optional quoted or bare title preceding [cats] or min --> max */
	if (bracket) {
		title_end = bracket;
	} else if (arrow) {
		/* Walk back over the min number before --> */
		const char* q = arrow;
		while (q > p && rvn_mm_space(q[-1])) q--;
		while (q > p && !rvn_mm_space(q[-1])) q--;
		title_end = q;
	}
	if (title_end > p) {
		const char* ts = p;
		const char* te = title_end;
		rvn_mm_trim(&ts, &te);
		if (ts < te) {
			if (is_y) {
				rvn_free(mm->xy_y_title);
				mm->xy_y_title = rvn_mm_label(ts, te);
			} else {
				rvn_free(mm->xy_x_title);
				mm->xy_x_title = rvn_mm_label(ts, te);
			}
		}
	}

	if (bracket) {
		const char* close = memchr(bracket + 1, ']', (size_t)(end - bracket - 1));
		const char* q;
		if (!close) {
			rvn_mm_error(r, "missing \"]\" in x-axis categories");
			return;
		}
		q = bracket + 1;
		while (q < close) {
			const char* s = rvn_mm_skip(q, close);
			const char* e;
			if (s >= close) break;
			if (*s == '"' || *s == '\'') {
				char qc = *s++;
				e = memchr(s, qc, (size_t)(close - s));
				if (!e) {
					rvn_mm_error(r, "the quote is not closed");
					return;
				}
				q = rvn_mm_skip(e + 1, close);
				if (q < close && *q == ',') q++;
			} else {
				const char* comma = memchr(s, ',', (size_t)(close - s));
				e = comma ? comma : close;
				q = comma ? comma + 1 : close;
				rvn_mm_trim(&s, &e);
			}
			if (mm->xy_x_cat_count < 256u) {
				RVN_ARRAY_RESERVE(mm->xy_x_cats, mm->xy_x_cat_cap, mm->xy_x_cat_count + 1);
				mm->xy_x_cats[mm->xy_x_cat_count++] = rvn_mm_label(s, e);
			}
		}
		return;
	}

	if (arrow) {
		double vmin = 0.0, vmax = 0.0;
		if (!rvn_mm_parse_double(title_end, arrow, &vmin) || !rvn_mm_parse_double(arrow + 3, end, &vmax)) {
			rvn_mm_error(r, "invalid axis range");
			return;
		}
		if (is_y) {
			mm->xy_y_has_range = R_TRUE;
			mm->xy_y_min = vmin;
			mm->xy_y_max = vmax;
		} else {
			mm->xy_x_has_range = R_TRUE;
			mm->xy_x_min = vmin;
			mm->xy_x_max = vmax;
		}
	}
}

static void rvn_mm_xychart_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "title")) {
		rvn_free(mm->title);
		mm->title = rvn_mm_label(p + 5, end);
		return;
	}
	if (rvn_mm_word(p, end, "horizontal")) {
		mm->xy_horizontal = R_TRUE;
		return;
	}
	if (rvn_mm_word(p, end, "vertical")) {
		mm->xy_horizontal = R_FALSE;
		return;
	}
	if (rvn_mm_word(p, end, "x-axis")) {
		rvn_mm_xy_parse_axis(r, R_FALSE, p + 6, end);
		return;
	}
	if (rvn_mm_word(p, end, "y-axis")) {
		rvn_mm_xy_parse_axis(r, R_TRUE, p + 6, end);
		return;
	}
	if (rvn_mm_word(p, end, "bar") || rvn_mm_word(p, end, "line")) {
		int is_line = rvn_mm_word(p, end, "line");
		const char* q = rvn_mm_skip(p + (is_line ? 4 : 3), end);
		const char* open = memchr(q, '[', (size_t)(end - q));
		const char* close;
		char* label = NULL;
		rvn_mm_xy_series_t* ser;
		if (!open) {
			rvn_mm_error(r, "missing \"[\" in %s series", is_line ? "line" : "bar");
			return;
		}
		close = memchr(open + 1, ']', (size_t)(end - open - 1));
		if (!close) {
			rvn_mm_error(r, "missing \"]\" in %s series", is_line ? "line" : "bar");
			return;
		}
		if (mm->xy_series_count >= 32u) {
			rvn_mm_error(r, "too many series");
			return;
		}
		if (open > q) {
			const char* ls = q;
			const char* le = open;
			rvn_mm_trim(&ls, &le);
			if (ls < le) label = rvn_mm_label(ls, le);
		}
		RVN_ARRAY_RESERVE(mm->xy_series, mm->xy_series_cap, mm->xy_series_count + 1);
		ser = &mm->xy_series[mm->xy_series_count++];
		memset(ser, 0, sizeof(*ser));
		ser->kind = is_line ? RVN_MM_XY_LINE : RVN_MM_XY_BAR;
		ser->label = label;
		q = open + 1;
		while (q < close) {
			const char* comma = memchr(q, ',', (size_t)(close - q));
			const char* vs = q;
			const char* ve = comma ? comma : close;
			double v = 0.0;
			q = comma ? comma + 1 : close;
			rvn_mm_trim(&vs, &ve);
			if (vs >= ve) continue;
			if (!rvn_mm_parse_double(vs, ve, &v)) {
				rvn_mm_error(r, "series value is not a number");
				return;
			}
			if (ser->count < 256u) {
				RVN_ARRAY_RESERVE(ser->values, ser->cap, ser->count + 1);
				ser->values[ser->count++] = v;
			}
		}
		/* Mirror series in mm->nodes for inspection */
		{
			char sid[32];
			int nidx;
			snprintf(sid, sizeof(sid), "series%u", mm->xy_series_count - 1u);
			nidx = rvn_mm_node(r, sid, strlen(sid));
			if (nidx >= 0) {
				rvn_free(mm->nodes[nidx].label);
				if (ser->label && ser->label[0]) {
					mm->nodes[nidx].label = rvn_strdup(ser->label);
				} else {
					char def[32];
					snprintf(def, sizeof(def), "%s %u", is_line ? "Line" : "Bar", mm->xy_series_count);
					mm->nodes[nidx].label = rvn_strdup(def);
				}
				mm->nodes[nidx].declared = 1;
			}
		}
		return;
	}
	{
		char excerpt[32];
		rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
		rvn_mm_error(r, "unknown statement \"%s\"", excerpt);
	}
}

/* ---------------------------------------------------------------------------
 *  Timelines
 * ------------------------------------------------------------------------- */

static void rvn_mm_tl_add_event(rvn_mm_tl_period_t* period, const char* s, const char* e) {
	rvn_mm_trim(&s, &e);
	if (s >= e || period->event_count >= 64u) return;
	RVN_ARRAY_RESERVE(period->events, period->event_cap, period->event_count + 1);
	period->events[period->event_count++] = rvn_mm_label(s, e);
}

static void rvn_mm_timeline_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "title")) {
		rvn_free(mm->title);
		mm->title = rvn_mm_label(p + 5, end);
		return;
	}
	if (rvn_mm_word(p, end, "section")) {
		const char* title = rvn_mm_skip(p + 7, end);
		char sid[32];
		rvn_mm_cluster_t* cl;
		if (mm->cluster_count >= 200u) {
			rvn_mm_error(r, "too many sections");
			return;
		}
		snprintf(sid, sizeof(sid), "section%u", mm->cluster_count);
		RVN_ARRAY_RESERVE(mm->clusters, mm->cluster_cap, mm->cluster_count + 1);
		cl = &mm->clusters[mm->cluster_count];
		memset(cl, 0, sizeof(*cl));
		cl->id = rvn_strdup(sid);
		cl->title = rvn_mm_label(title, end);
		cl->parent = -1;
		r->tl_section = (int)mm->cluster_count++;
		return;
	}
	/* Continuation event line: `: event 1 : event 2` */
	if (*p == ':') {
		rvn_mm_tl_period_t* cur;
		const char* q = p + 1;
		if (mm->tl_period_count == 0) {
			rvn_mm_error(r, "an event has no period before it");
			return;
		}
		cur = &mm->tl_periods[mm->tl_period_count - 1];
		while (q <= end) {
			const char* next = q;
			char quote = 0;
			while (next < end) {
				if (quote) { if (*next == quote) quote = 0; }
				else if (*next == '"' || *next == '\'') quote = *next;
				else if (*next == ':') break;
				next++;
			}
			rvn_mm_tl_add_event(cur, q, next);
			if (next >= end) break;
			q = next + 1;
		}
		return;
	}
	/* New period: `period : event1 : event2` or bare `period` */
	{
		const char* first_colon = p;
		const char* q;
		char quote = 0;
		rvn_mm_tl_period_t* period;
		if (mm->tl_period_count >= 200u) {
			rvn_mm_error(r, "too many timeline periods");
			return;
		}
		while (first_colon < end) {
			if (quote) { if (*first_colon == quote) quote = 0; }
			else if (*first_colon == '"' || *first_colon == '\'') quote = *first_colon;
			else if (*first_colon == ':') break;
			first_colon++;
		}
		RVN_ARRAY_RESERVE(mm->tl_periods, mm->tl_period_cap, mm->tl_period_count + 1);
		period = &mm->tl_periods[mm->tl_period_count++];
		memset(period, 0, sizeof(*period));
		period->label = rvn_mm_label(p, first_colon);
		period->section = r->tl_section;
		/* Mirror period in mm->nodes for inspection */
		{
			char pid[32];
			int nidx;
			snprintf(pid, sizeof(pid), "period%u", mm->tl_period_count - 1u);
			nidx = rvn_mm_node(r, pid, strlen(pid));
			if (nidx >= 0) {
				rvn_free(mm->nodes[nidx].label);
				mm->nodes[nidx].label = rvn_strdup(period->label);
				mm->nodes[nidx].cluster = period->section;
				mm->nodes[nidx].declared = 1;
			}
		}
		if (first_colon < end) {
			q = first_colon + 1;
			while (q <= end) {
				const char* next = q;
				quote = 0;
				while (next < end) {
					if (quote) { if (*next == quote) quote = 0; }
					else if (*next == '"' || *next == '\'') quote = *next;
					else if (*next == ':') break;
					next++;
				}
				rvn_mm_tl_add_event(period, q, next);
				if (next >= end) break;
				q = next + 1;
			}
		}
	}
}

/* ---------------------------------------------------------------------------
 *  Git graphs
 * ------------------------------------------------------------------------- */

static int rvn_mm_git_find_branch(const rvn_mm_t* mm, const char* name, size_t len) {
	uint32_t i;
	for (i = 0; i < mm->git_branch_count; i++) {
		if (mm->git_branches[i].name && strlen(mm->git_branches[i].name) == len && memcmp(mm->git_branches[i].name, name, len) == 0) return (int)i;
	}
	return -1;
}

static int rvn_mm_git_add_branch(rvn_mm_t* mm, const char* name, size_t len, int order, int head, int fork_commit) {
	rvn_mm_git_branch_t* b;
	int existing = rvn_mm_git_find_branch(mm, name, len);
	if (existing >= 0) return existing;
	if (mm->git_branch_count >= 64u) return -1;
	RVN_ARRAY_RESERVE(mm->git_branches, mm->git_branch_cap, mm->git_branch_count + 1);
	b = &mm->git_branches[mm->git_branch_count];
	memset(b, 0, sizeof(*b));
	b->name = rvn_strndup(name, len);
	b->order = order;
	b->head = head;
	b->fork_commit = fork_commit;
	return (int)mm->git_branch_count++;
}

static const char* rvn_mm_git_read_token(const char* p, const char* end, const char** s, const char** e) {
	p = rvn_mm_skip(p, end);
	if (p >= end) { *s = *e = p; return p; }
	if (*p == '"' || *p == '\'') {
		char qc = *p++;
		const char* close = memchr(p, qc, (size_t)(end - p));
		if (!close) { *s = p; *e = end; return end; }
		*s = p;
		*e = close;
		return close + 1;
	}
	*s = p;
	while (p < end && !rvn_mm_space(*p) && *p != ':' && *p != ',') p++;
	*e = p;
	return p;
}

static void rvn_mm_git_parse_attrs(const char* p, const char* end, char** out_id, char** out_tag, uint8_t* out_type, int* out_order, int* has_order) {
	while (p < end) {
		const char* ks;
		const char* ke;
		const char* vs;
		const char* ve;
		p = rvn_mm_skip(p, end);
		if (p >= end) break;
		ks = p;
		while (p < end && !rvn_mm_space(*p) && *p != ':') p++;
		ke = p;
		p = rvn_mm_skip(p, end);
		if (p >= end || *p != ':') continue;
		p = rvn_mm_git_read_token(p + 1, end, &vs, &ve);
		if (ke - ks == 2 && rvn_strnicmp(ks, "id", 2) == 0 && out_id && ve > vs) {
			rvn_free(*out_id);
			*out_id = rvn_mm_label(vs, ve);
		} else if (ke - ks == 3 && rvn_strnicmp(ks, "tag", 3) == 0 && out_tag && ve > vs) {
			rvn_free(*out_tag);
			*out_tag = rvn_mm_label(vs, ve);
		} else if (ke - ks == 4 && rvn_strnicmp(ks, "type", 4) == 0 && out_type) {
			if (ve - vs == 7 && rvn_strnicmp(vs, "REVERSE", 7) == 0) *out_type = RVN_MM_GIT_REVERSE;
			else if (ve - vs == 9 && rvn_strnicmp(vs, "HIGHLIGHT", 9) == 0) *out_type = RVN_MM_GIT_HIGHLIGHT;
			else *out_type = RVN_MM_GIT_NORMAL;
		} else if (ke - ks == 5 && rvn_strnicmp(ks, "order", 5) == 0 && out_order && has_order && ve > vs) {
			char buf[32];
			size_t n = rvn_minu((uint32_t)(ve - vs), (uint32_t)sizeof(buf) - 1u);
			memcpy(buf, vs, n);
			buf[n] = '\0';
			*out_order = (int)strtol(buf, NULL, 10);
			*has_order = R_TRUE;
		}
	}
}

static int rvn_mm_git_add_commit(rvn_mm_reader_t* r, int branch, int parent1, int parent2, uint8_t op, char* id, char* tag, uint8_t type) {
	rvn_mm_t* mm = r->mm;
	rvn_mm_git_commit_t* c;
	int idx;
	if (mm->git_commit_count >= 500u) {
		rvn_free(id);
		rvn_free(tag);
		rvn_mm_error(r, "too many commits");
		return -1;
	}
	if (!id || !id[0]) {
		char buf[32];
		rvn_free(id);
		snprintf(buf, sizeof(buf), "c%u", mm->git_commit_count + 1u);
		id = rvn_strdup(buf);
	}
	RVN_ARRAY_RESERVE(mm->git_commits, mm->git_commit_cap, mm->git_commit_count + 1);
	idx = (int)mm->git_commit_count++;
	c = &mm->git_commits[idx];
	memset(c, 0, sizeof(*c));
	c->id = id;
	c->tag = tag;
	c->branch = branch;
	c->parent1 = parent1;
	c->parent2 = parent2;
	c->type = type;
	c->op = op;
	if (branch >= 0 && (uint32_t)branch < mm->git_branch_count) mm->git_branches[branch].head = idx;

	/* Mirror commit in mm->nodes & parent links in mm->edges */
	{
		char nid[32];
		int nidx;
		snprintf(nid, sizeof(nid), "commit%d", idx);
		nidx = rvn_mm_node(r, nid, strlen(nid));
		if (nidx >= 0) {
			rvn_free(mm->nodes[nidx].label);
			mm->nodes[nidx].label = rvn_strdup(c->id);
			mm->nodes[nidx].shape = RVN_MM_CIRCLE;
			mm->nodes[nidx].declared = 1;
		}
		if (parent1 >= 0 && mm->edge_count < RVN_MM_MAX_EDGES) {
			RVN_ARRAY_RESERVE(mm->edges, mm->edge_cap, mm->edge_count + 1);
			{
				rvn_mm_edge_t* e = &mm->edges[mm->edge_count++];
				memset(e, 0, sizeof(*e));
				e->from = parent1;
				e->to = idx;
				e->line = RVN_MM_LINE_SOLID;
				e->length = 1;
			}
		}
		if (parent2 >= 0 && mm->edge_count < RVN_MM_MAX_EDGES) {
			RVN_ARRAY_RESERVE(mm->edges, mm->edge_cap, mm->edge_count + 1);
			{
				rvn_mm_edge_t* e = &mm->edges[mm->edge_count++];
				memset(e, 0, sizeof(*e));
				e->from = parent2;
				e->to = idx;
				e->line = op == RVN_MM_GIT_OP_CHERRY_PICK ? RVN_MM_LINE_DOTTED : RVN_MM_LINE_SOLID;
				e->length = 1;
			}
		}
	}
	return idx;
}

static void rvn_mm_gitgraph_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	rvn_mm_trim(&p, &end);
	if (p >= end) return;
	if (rvn_mm_common_statement(r, p, end)) return;
	if (rvn_mm_word(p, end, "title")) {
		rvn_free(mm->title);
		mm->title = rvn_mm_label(p + 5, end);
		return;
	}
	if (mm->git_branch_count == 0) r->git_current = rvn_mm_git_add_branch(mm, "main", 4, 0, -1, -1);

	if (rvn_mm_word(p, end, "commit")) {
		char* id = NULL;
		char* tag = NULL;
		uint8_t type = RVN_MM_GIT_NORMAL;
		int cur = r->git_current;
		int head = cur >= 0 && (uint32_t)cur < mm->git_branch_count ? mm->git_branches[cur].head : -1;
		rvn_mm_git_parse_attrs(p + 6, end, &id, &tag, &type, NULL, NULL);
		rvn_mm_git_add_commit(r, cur, head, -1, RVN_MM_GIT_OP_COMMIT, id, tag, type);
		return;
	}
	if (rvn_mm_word(p, end, "branch")) {
		const char* ns;
		const char* ne;
		const char* rest = rvn_mm_git_read_token(p + 6, end, &ns, &ne);
		int order = (int)mm->git_branch_count;
		int has_order = R_FALSE;
		int cur = r->git_current;
		int head = cur >= 0 && (uint32_t)cur < mm->git_branch_count ? mm->git_branches[cur].head : -1;
		int bidx;
		if (ns >= ne) {
			rvn_mm_error(r, "branch name is missing");
			return;
		}
		rvn_mm_git_parse_attrs(rest, end, NULL, NULL, NULL, &order, &has_order);
		bidx = rvn_mm_git_add_branch(mm, ns, (size_t)(ne - ns), order, head, head);
		if (bidx < 0) {
			rvn_mm_error(r, "too many branches");
			return;
		}
		r->git_current = bidx;
		return;
	}
	if (rvn_mm_word(p, end, "checkout") || rvn_mm_word(p, end, "switch")) {
		size_t kw = rvn_mm_word(p, end, "checkout") ? 8 : 6;
		const char* ns;
		const char* ne;
		int bidx;
		rvn_mm_git_read_token(p + kw, end, &ns, &ne);
		if (ns >= ne) {
			rvn_mm_error(r, "branch name is missing");
			return;
		}
		bidx = rvn_mm_git_find_branch(mm, ns, (size_t)(ne - ns));
		if (bidx < 0) {
			char excerpt[32];
			rvn_mm_excerpt(ns, ne, excerpt, sizeof(excerpt));
			rvn_mm_error(r, "unknown branch \"%s\"", excerpt);
			return;
		}
		r->git_current = bidx;
		return;
	}
	if (rvn_mm_word(p, end, "merge")) {
		const char* ns;
		const char* ne;
		const char* rest = rvn_mm_git_read_token(p + 5, end, &ns, &ne);
		int other, cur = r->git_current;
		char* id = NULL;
		char* tag = NULL;
		uint8_t type = RVN_MM_GIT_NORMAL;
		if (ns >= ne) {
			rvn_mm_error(r, "branch name is missing in merge");
			return;
		}
		other = rvn_mm_git_find_branch(mm, ns, (size_t)(ne - ns));
		if (other < 0) {
			char excerpt[32];
			rvn_mm_excerpt(ns, ne, excerpt, sizeof(excerpt));
			rvn_mm_error(r, "unknown branch \"%s\"", excerpt);
			return;
		}
		rvn_mm_git_parse_attrs(rest, end, &id, &tag, &type, NULL, NULL);
		rvn_mm_git_add_commit(r, cur, mm->git_branches[cur].head, mm->git_branches[other].head, RVN_MM_GIT_OP_MERGE, id, tag, type);
		return;
	}
	if (rvn_mm_word(p, end, "cherry-pick")) {
		char* target_id = NULL;
		char* tag = NULL;
		uint8_t type = RVN_MM_GIT_NORMAL;
		int found = -1, cur = r->git_current;
		uint32_t i;
		rvn_mm_git_parse_attrs(p + 11, end, &target_id, &tag, &type, NULL, NULL);
		if (!target_id || !target_id[0]) {
			rvn_free(target_id);
			rvn_free(tag);
			rvn_mm_error(r, "cherry-pick requires id");
			return;
		}
		for (i = 0; i < mm->git_commit_count; i++) {
			if (mm->git_commits[i].id && strcmp(mm->git_commits[i].id, target_id) == 0) {
				found = (int)i;
				break;
			}
		}
		if (found < 0) {
			char excerpt[32];
			rvn_mm_excerpt(target_id, target_id + strlen(target_id), excerpt, sizeof(excerpt));
			rvn_free(target_id);
			rvn_free(tag);
			rvn_mm_error(r, "unknown commit \"%s\"", excerpt);
			return;
		}
		{
			char* cid = NULL;
			rvn_text_t nm = { NULL, 0, 0 };
			rvn_text_printf(&nm, "%s*", target_id);
			cid = nm.data;
			rvn_free(target_id);
			rvn_mm_git_add_commit(r, cur, mm->git_branches[cur].head, found, RVN_MM_GIT_OP_CHERRY_PICK, cid, tag, type);
		}
		return;
	}
	{
		char excerpt[32];
		rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
		rvn_mm_error(r, "unknown statement \"%s\"", excerpt);
	}
}

/* ---------------------------------------------------------------------------
 *  Mindmaps
 * ------------------------------------------------------------------------- */

static void rvn_mm_mindmap_statement(rvn_mm_reader_t* r, const char* p, const char* end) {
	rvn_mm_t* mm = r->mm;
	int indent = 0;
	const char* q;
	const char* ls = p;
	const char* le = end;
	uint8_t shape = RVN_MM_ROUND;
	int parent = -1, color_idx = -1, idx;
	rvn_mm_mind_node_t* mn;

	/* Measure exact indentation from original line_start */
	if (r->line_start && r->line_start <= p) {
		for (q = r->line_start; q < p; q++) {
			if (*q == '\t') indent += 4;
			else if (*q == ' ') indent += 1;
		}
	}
	rvn_mm_trim(&ls, &le);
	if (ls >= le) return;
	if (rvn_mm_common_statement(r, ls, le)) return;
	/* Ignore standalone icon / class decorators */
	if (rvn_mm_starts(ls, le, "::icon(") || rvn_mm_starts(ls, le, ":::")) return;
	/* Strip trailing :::className if present */
	{
		const char* cls = rvn_mm_find(ls, le, ":::");
		if (cls && cls > ls) {
			le = cls;
			rvn_mm_trim(&ls, &le);
			if (ls >= le) return;
		}
	}

	/* Detect optional leading identifier immediately before shape wrapper */
	{
		const char* opener = ls;
		const char* inner_s = ls;
		const char* inner_e = le;
		while (opener < le && rvn_mm_id_char(*opener)) opener++;
		if (opener == le) opener = ls;
		else if (opener > ls && *opener != '(' && *opener != '[' && *opener != '{' && *opener != ')') opener = ls;

		if (le - opener >= 6 && memcmp(opener, "(((", 3) == 0 && memcmp(le - 3, ")))", 3) == 0) {
			shape = RVN_MM_DOUBLE_CIRCLE; inner_s = opener + 3; inner_e = le - 3;
		} else if (le - opener >= 4 && memcmp(opener, "((", 2) == 0 && memcmp(le - 2, "))", 2) == 0) {
			shape = RVN_MM_CIRCLE; inner_s = opener + 2; inner_e = le - 2;
		} else if (le - opener >= 4 && memcmp(opener, "))", 2) == 0 && memcmp(le - 2, "((", 2) == 0) {
			shape = RVN_MM_HEXAGON; inner_s = opener + 2; inner_e = le - 2;
		} else if (le - opener >= 4 && memcmp(opener, "{{", 2) == 0 && memcmp(le - 2, "}}", 2) == 0) {
			shape = RVN_MM_HEXAGON; inner_s = opener + 2; inner_e = le - 2;
		} else if (le - opener >= 2 && *opener == ')' && le[-1] == '(') {
			shape = RVN_MM_STADIUM; inner_s = opener + 1; inner_e = le - 1;
		} else if (le - opener >= 2 && *opener == '(' && le[-1] == ')') {
			shape = RVN_MM_ROUND; inner_s = opener + 1; inner_e = le - 1;
		} else if (le - opener >= 2 && *opener == '[' && le[-1] == ']') {
			shape = RVN_MM_RECT; inner_s = opener + 1; inner_e = le - 1;
		} else if (mm->mind_node_count == 0) {
			shape = RVN_MM_STADIUM;
		}
		ls = inner_s;
		le = inner_e;
	}

	if (mm->mind_node_count >= RVN_MM_MAX_NODES) {
		rvn_mm_error(r, "too many mindmap nodes");
		return;
	}

	if (r->mind_depth == 0) {
		parent = -1;
		color_idx = -1;
	} else {
		while (r->mind_depth > 1 && r->mind_indent[r->mind_depth - 1] >= indent) r->mind_depth--;
		parent = r->mind_stack[r->mind_depth - 1];
		if (parent == 0) {
			color_idx = r->mind_top_branches++;
		} else {
			color_idx = mm->mind_nodes[parent].color_idx;
		}
	}

	RVN_ARRAY_RESERVE(mm->mind_nodes, mm->mind_node_cap, mm->mind_node_count + 1);
	idx = (int)mm->mind_node_count++;
	mn = &mm->mind_nodes[idx];
	memset(mn, 0, sizeof(*mn));
	mn->label = rvn_mm_label(ls, le);
	mn->parent = parent;
	mn->indent = indent;
	mn->shape = shape;
	mn->color_idx = color_idx;

	if (r->mind_depth < 64) {
		r->mind_stack[r->mind_depth] = idx;
		r->mind_indent[r->mind_depth] = indent;
		r->mind_depth++;
	}

	/* Mirror node & parent edge into mm->nodes / mm->edges */
	{
		char nid[32];
		int nidx;
		snprintf(nid, sizeof(nid), "m%d", idx);
		nidx = rvn_mm_node(r, nid, strlen(nid));
		if (nidx >= 0) {
			rvn_free(mm->nodes[nidx].label);
			mm->nodes[nidx].label = rvn_strdup(mn->label);
			mm->nodes[nidx].shape = mn->shape;
			mm->nodes[nidx].declared = 1;
		}
		if (parent >= 0 && mm->edge_count < RVN_MM_MAX_EDGES) {
			RVN_ARRAY_RESERVE(mm->edges, mm->edge_cap, mm->edge_count + 1);
			{
				rvn_mm_edge_t* e = &mm->edges[mm->edge_count++];
				memset(e, 0, sizeof(*e));
				e->from = parent;
				e->to = idx;
				e->line = RVN_MM_LINE_SOLID;
				e->length = 1;
			}
		}
	}
}

/* ---------------------------------------------------------------------------
 *  The text
 * ------------------------------------------------------------------------- */

/* %%{init: {"theme": "forest"}}%%: the theme, if there is one. */
static void rvn_mm_directive(rvn_mm_t* mm, const char* p, const char* end) {
	const char* key = rvn_mm_find(p, end, "theme");
	const char* value;
	const char* value_end;
	if (!key) return;
	value = key + 5;
	while (value < end && (*value == '"' || *value == '\'' || rvn_mm_space(*value) || *value == ':')) value++;
	value_end = value;
	while (value_end < end && rvn_mm_alnum(*value_end)) value_end++;
	if (value_end > value) {
		rvn_free(mm->theme);
		mm->theme = rvn_strndup(value, (size_t)(value_end - value));
	}
}

/*
 * Moves the links that name a subgraph (or a composite state) to a node
 * inside it, and takes away the node that the name made: a link cannot end
 * on a box here, it ends on what the box holds first.
 */
static void rvn_mm_resolve_cluster_links(rvn_mm_t* mm) {
	/* where a link that names a cluster goes: from its end point (or its last node), to its start point (or its first node) */
	int* to_node;
	int* from_node;
	uint32_t i, j, kept = 0;
	int any = R_FALSE;
	if (!mm->cluster_count || !mm->node_count) return;
	to_node = (int*)rvn_alloc(sizeof(int) * mm->node_count);
	from_node = (int*)rvn_alloc(sizeof(int) * mm->node_count);
	for (i = 0; i < mm->node_count; i++) {
		to_node[i] = from_node[i] = (int)i;
		if (mm->nodes[i].declared) continue;
		for (j = 0; j < mm->cluster_count; j++) {
			int first = -1, last = -1, start = -1, end = -1;
			uint32_t k;
			if (strcmp(mm->clusters[j].id, mm->nodes[i].id) != 0) continue;
			for (k = 0; k < mm->node_count; k++) {
				if (k == i || !rvn_mm_in_cluster(mm, mm->nodes[k].cluster, (int)j) || mm->nodes[k].shape == RVN_MM_NOTE) continue;
				if (strcmp(mm->nodes[k].id, mm->nodes[i].id) == 0) continue;
				if (first < 0) first = (int)k;
				last = (int)k;
				if (mm->nodes[k].cluster == (int)j && mm->nodes[k].shape == RVN_MM_START && start < 0) start = (int)k;
				if (mm->nodes[k].cluster == (int)j && mm->nodes[k].shape == RVN_MM_END && end < 0) end = (int)k;
			}
			if (first >= 0) {
				to_node[i] = start >= 0 ? start : first;
				from_node[i] = end >= 0 ? end : last;
			}
			break;
		}
		if (to_node[i] != (int)i) any = R_TRUE;
	}
	if (any) {
		/* the nodes kept, packed */
		int* index = (int*)rvn_alloc(sizeof(int) * mm->node_count);
		for (i = 0; i < mm->node_count; i++) {
			if (to_node[i] == (int)i) {
				index[i] = (int)kept;
				if (kept != i) mm->nodes[kept] = mm->nodes[i];
				kept++;
			} else {
				index[i] = -1;
				rvn_free(mm->nodes[i].id);
				rvn_free(mm->nodes[i].label);
			}
		}
		for (i = 0; i < mm->edge_count; i++) {
			mm->edges[i].from = index[from_node[mm->edges[i].from]];
			mm->edges[i].to = index[to_node[mm->edges[i].to]];
		}
		mm->node_count = kept;
		rvn_free(index);
	}
	rvn_free(to_node);
	rvn_free(from_node);
}

/* The kind of diagram from its first line; R_MERMAID_NONE with an error when it is not one that is drawn. */
static RMermaidKind rvn_mm_header(rvn_mm_reader_t* r, const char* p, const char* end, const char** rest) {
	static const char* const others[] = {
		"journey", "quadrantChart",
		"requirementDiagram", "C4Context", "C4Container", "C4Component", "C4Dynamic", "C4Deployment", "sankey-beta",
		"block-beta", "packet-beta", "architecture-beta", "kanban", "radar-beta"
	};
	const char* word_end = p;
	size_t i, n;
	while (word_end < end && !rvn_mm_space(*word_end) && *word_end != ';') word_end++;
	n = (size_t)(word_end - p);
	*rest = word_end;
	if ((n == 9 && memcmp(p, "flowchart", 9) == 0) || (n == 5 && memcmp(p, "graph", 5) == 0)) return R_MERMAID_FLOWCHART;
	if (n == 15 && memcmp(p, "sequenceDiagram", 15) == 0) return R_MERMAID_SEQUENCE;
	if ((n == 12 && memcmp(p, "stateDiagram", 12) == 0) || (n == 15 && memcmp(p, "stateDiagram-v2", 15) == 0)) return R_MERMAID_STATE;
	if (n == 3 && memcmp(p, "pie", 3) == 0) return R_MERMAID_PIE;
	if ((n == 12 && memcmp(p, "classDiagram", 12) == 0) || (n == 15 && memcmp(p, "classDiagram-v2", 15) == 0)) return R_MERMAID_CLASS;
	if (n == 9 && memcmp(p, "erDiagram", 9) == 0) return R_MERMAID_ER;
	if (n == 5 && memcmp(p, "gantt", 5) == 0) return R_MERMAID_GANTT;
	if ((n == 12 && memcmp(p, "xychart-beta", 12) == 0) || (n == 7 && memcmp(p, "xychart", 7) == 0)) return R_MERMAID_XYCHART;
	if (n == 8 && memcmp(p, "timeline", 8) == 0) return R_MERMAID_TIMELINE;
	if ((n == 8 && memcmp(p, "gitGraph", 8) == 0) || (n == 9 && memcmp(p, "gitGraph:", 9) == 0)) return R_MERMAID_GITGRAPH;
	if (n == 7 && memcmp(p, "mindmap", 7) == 0) return R_MERMAID_MINDMAP;
	for (i = 0; i < RVN_COUNT_OF(others); i++) {
		if (strlen(others[i]) == n && memcmp(p, others[i], n) == 0) {
			rvn_mm_error(r, "%s diagrams are not supported", others[i]);
			return R_MERMAID_NONE;
		}
	}
	{
		char excerpt[32];
		rvn_mm_excerpt(p, end, excerpt, sizeof(excerpt));
		rvn_mm_error(r, "unknown kind of diagram \"%s\"", excerpt);
	}
	return R_MERMAID_NONE;
}

/* Calls the reader of the kind for each statement of a line (a flowchart cuts its lines at the ';' outside of texts). */
static void rvn_mm_statements(rvn_mm_reader_t* r, RMermaidKind kind, const char* p, const char* end) {
	if (kind == R_MERMAID_FLOWCHART) {
		const char* start = p;
		const char* q;
		char quote = 0;
		int depth = 0;
		for (q = p; q < end && !r->mm->error; q++) {
			char c = *q;
			if (quote) {
				if (c == quote) quote = 0;
				continue;
			}
			if (c == '"' || c == '|') quote = c;
			else if (c == '[' || c == '(' || c == '{') depth++;
			else if ((c == ']' || c == ')' || c == '}') && depth > 0) depth--;
			else if (c == ';' && depth == 0) {
				rvn_mm_flowchart_statement(r, start, q);
				start = q + 1;
			}
		}
		if (!r->mm->error) rvn_mm_flowchart_statement(r, start, end);
	} else if (kind == R_MERMAID_SEQUENCE) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_sequence_statement(r, p, end);
	} else if (kind == R_MERMAID_STATE) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_state_statement(r, p, end);
	} else if (kind == R_MERMAID_PIE) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_pie_statement(r, p, end);
	} else if (kind == R_MERMAID_CLASS) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_class_statement(r, p, end);
	} else if (kind == R_MERMAID_ER) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_er_statement(r, p, end);
	} else if (kind == R_MERMAID_GANTT) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_gantt_statement(r, p, end);
	} else if (kind == R_MERMAID_XYCHART) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_xychart_statement(r, p, end);
	} else if (kind == R_MERMAID_TIMELINE) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_timeline_statement(r, p, end);
	} else if (kind == R_MERMAID_GITGRAPH) {
		if (end > p && end[-1] == ';') end--;
		rvn_mm_gitgraph_statement(r, p, end);
	} else if (kind == R_MERMAID_MINDMAP) {
		rvn_mm_mindmap_statement(r, p, end);
	}
}

/* Strips a trailing inline %% comment outside of quotes. */
static const char* rvn_mm_strip_comment(const char* s, const char* e) {
	const char* q;
	char quote = 0;
	for (q = s; q + 1 < e; q++) {
		char c = *q;
		if (quote) {
			if (c == '\\' && q + 1 < e) { q++; continue; }
			if (c == quote) quote = 0;
		} else if (c == '"' || c == '\'') {
			quote = c;
		} else if (c == '%' && q[1] == '%') {
			e = q;
			break;
		}
	}
	while (e > s && rvn_mm_space(e[-1])) e--;
	return e;
}

/* R_TRUE when a flowchart line leaves a double-quoted string or @{ ... } open across lines. */
static int rvn_mm_needs_continuation(const char* s, const char* e) {
	const char* q;
	int in_quote = 0;
	int brace_depth = 0;
	for (q = s; q < e; q++) {
		char c = *q;
		if (in_quote) {
			if (c == '\\' && q + 1 < e) { q++; continue; }
			if (c == '"') in_quote = 0;
		} else if (c == '"') {
			in_quote = 1;
		} else if (c == '@' && q + 1 < e && q[1] == '{') {
			brace_depth++;
			q++;
		} else if (brace_depth > 0) {
			if (c == '{') brace_depth++;
			else if (c == '}') brace_depth--;
		}
	}
	return in_quote || brace_depth > 0;
}

rvn_mm_t* rvn_mm_parse(const char* source, int length) {
	rvn_mm_t* mm = (rvn_mm_t*)rvn_calloc(sizeof(rvn_mm_t));
	rvn_mm_reader_t reader;
	rvn_text_t joined = { NULL, 0, 0 };
	const char* p;
	const char* end;
	RMermaidKind kind = R_MERMAID_NONE;
	int front_matter = 0, first = 1;
	uint32_t i;

	if (!mm) return NULL;
	mm->direction = 'T';
	mm->kind = R_MERMAID_NONE;
	if (!source) source = "";
	if (length < 0) length = (int)strlen(source);
	memset(&reader, 0, sizeof(reader));
	reader.mm = mm;
	reader.note_node = -1;
	reader.in_class = -1;
	reader.in_er = -1;
	reader.gantt_section = -1;
	reader.tl_section = -1;
	p = source;
	end = source + length;

	while (p < end && !mm->error) {
		const char* line_end = memchr(p, '\n', (size_t)(end - p));
		const char* s;
		const char* e;
		if (!line_end) line_end = end;
		reader.line++;
		reader.line_start = p;
		reader.line_end = line_end;
		s = p;
		e = line_end;
		rvn_mm_trim(&s, &e);
		p = line_end < end ? line_end + 1 : end;

		/* front matter: --- title: ... / theme: ... --- before the diagram */
		if (first && e - s == 3 && memcmp(s, "---", 3) == 0) {
			front_matter = 1;
			first = 0;
			continue;
		}
		if (front_matter) {
			if (e - s == 3 && memcmp(s, "---", 3) == 0) front_matter = 0;
			else if (rvn_mm_starts(s, e, "title:")) {
				rvn_free(mm->title);
				mm->title = rvn_mm_label(s + 6, e);
			} else if (rvn_mm_starts(s, e, "theme:")) {
				const char* tv = s + 6;
				const char* te = e;
				rvn_mm_trim(&tv, &te);
				if (te - tv >= 2 && (*tv == '"' || *tv == '\'') && te[-1] == *tv) { tv++; te--; }
				if (te > tv) {
					rvn_free(mm->theme);
					mm->theme = rvn_strndup(tv, (size_t)(te - tv));
				}
			}
			continue;
		}
		if (s >= e) continue;
		first = 0;
		/* %%{ directives }%% and %% comments */
		if (rvn_mm_starts(s, e, "%%{")) {
			rvn_mm_directive(mm, s, e);
			continue;
		}
		if (rvn_mm_starts(s, e, "%%")) continue;
		/* strip trailing inline %% comments */
		e = rvn_mm_strip_comment(s, e);
		if (s >= e) continue;
		if (kind == R_MERMAID_NONE) {
			const char* rest;
			kind = rvn_mm_header(&reader, s, e, &rest);
			if (kind == R_MERMAID_NONE) break;
			mm->kind = kind;
			rest = rvn_mm_skip(rest, e);
			if (kind == R_MERMAID_FLOWCHART) {
				/* graph TD; A --> B */
				const char* dir_end = rest;
				char direction;
				while (dir_end < e && !rvn_mm_space(*dir_end) && *dir_end != ';') dir_end++;
				direction = rvn_mm_direction(rest, dir_end);
				if (direction) {
					mm->direction = direction;
					rest = dir_end;
				} else if (rest < e && *rest != ';') {
					rvn_mm_error(&reader, "unknown direction (TB, TD, BT, LR or RL)");
					break;
				}
				rest = rvn_mm_skip(rest, e);
				if (rest < e && *rest == ';') rest++;
				if (rest < e) rvn_mm_statements(&reader, kind, rest, e);
			} else if (kind == R_MERMAID_PIE) {
				if (rest < e) rvn_mm_pie_statement(&reader, rest, e);
			} else if (kind == R_MERMAID_XYCHART) {
				if (rest < e) rvn_mm_xychart_statement(&reader, rest, e);
			} else if (kind == R_MERMAID_GITGRAPH) {
				mm->direction = 'L';
				reader.git_current = rvn_mm_git_add_branch(mm, "main", 4, 0, -1, -1);
				if (rest < e) {
					const char* ds = rest;
					const char* de = e;
					if (de > ds && de[-1] == ':') de--;
					rvn_mm_trim(&ds, &de);
					if (ds < de) {
						char dir = rvn_mm_direction(ds, de);
						if (dir) mm->direction = dir;
						else {
							char excerpt[32];
							rvn_mm_excerpt(ds, de, excerpt, sizeof(excerpt));
							rvn_mm_error(&reader, "unknown direction \"%s\" for gitGraph", excerpt);
						}
					}
				}
			} else if (rest < e && *rest != ';') {
				char excerpt[32];
				rvn_mm_excerpt(rest, e, excerpt, sizeof(excerpt));
				rvn_mm_error(&reader, "unexpected \"%s\" after the kind of diagram", excerpt);
			}
			continue;
		}
		/* join multi-line quoted labels or @{ ... } blocks in flowcharts */
		if (kind == R_MERMAID_FLOWCHART && rvn_mm_needs_continuation(s, e) && p < end) {
			joined.length = 0;
			rvn_text_append(&joined, s, (size_t)(e - s));
			while (p < end && rvn_mm_needs_continuation(joined.data, joined.data + joined.length) && joined.length < RVN_MM_MAX_LABEL * 2u) {
				const char* next_end = memchr(p, '\n', (size_t)(end - p));
				const char* ns = p;
				const char* ne;
				if (!next_end) next_end = end;
				reader.line++;
				ne = next_end;
				rvn_mm_trim(&ns, &ne);
				p = next_end < end ? next_end + 1 : end;
				rvn_text_append(&joined, "\n", 1);
				rvn_text_append(&joined, ns, (size_t)(ne - ns));
			}
			s = joined.data;
			e = rvn_mm_strip_comment(joined.data, joined.data + joined.length);
		}
		rvn_mm_statements(&reader, kind, s, e);
	}
	if (!mm->error && reader.in_description) {
		rvn_mm_error(&reader, "accDescr { is not closed by }");
	}
	if (!mm->error && reader.note_node >= 0) rvn_mm_error(&reader, "the note is not closed by \"end note\"");
	if (!mm->error && reader.in_class >= 0) rvn_mm_error(&reader, "a class block is not closed by \"}\"");
	if (!mm->error && reader.in_er >= 0) rvn_mm_error(&reader, "an entity block is not closed by \"}\"");
	if (!mm->error && reader.depth > 0) {
		reader.line_start = NULL;
		if (kind == R_MERMAID_STATE) rvn_mm_error(&reader, "a composite state is not closed by \"}\"");
		else if (kind == R_MERMAID_CLASS) rvn_mm_error(&reader, "a namespace is not closed by \"}\"");
		else if (kind == R_MERMAID_SEQUENCE) rvn_mm_error(&reader, "a block is not closed by \"end\"");
		else rvn_mm_error(&reader, "a subgraph is not closed by \"end\"");
	}
	if (!mm->error) {
		rvn_mm_apply_styles(&reader);
		if (kind == R_MERMAID_FLOWCHART || kind == R_MERMAID_STATE) rvn_mm_resolve_cluster_links(mm);
		if (kind == R_MERMAID_GANTT) rvn_mm_resolve_gantt(mm);
		if (kind == R_MERMAID_PIE && mm->slice_count == 0 && !mm->title) {
			/* an empty pie is still a pie */
		}
	}
	if (mm->error) mm->kind = R_MERMAID_NONE;

	rvn_free(reader.table);
	for (i = 0; i < reader.class_count; i++) rvn_free(reader.classes[i].name);
	rvn_free(reader.classes);
	for (i = 0; i < reader.apply_count; i++) {
		rvn_free(reader.applies[i].target);
		rvn_free(reader.applies[i].name);
	}
	rvn_free(reader.applies);
	rvn_free(reader.link_styles);
	rvn_free(reader.description.data);
	rvn_free(reader.note.data);
	rvn_free(joined.data);
	return mm;
}

void rvn_mm_free(rvn_mm_t* mm) {
	uint32_t i;
	if (!mm) return;
	for (i = 0; i < mm->node_count; i++) {
		rvn_free(mm->nodes[i].id);
		rvn_free(mm->nodes[i].label);
		rvn_free(mm->nodes[i].stereotype);
		rvn_free(mm->nodes[i].fields);
		rvn_free(mm->nodes[i].methods);
	}
	for (i = 0; i < mm->edge_count; i++) {
		rvn_free(mm->edges[i].label);
		rvn_free(mm->edges[i].label_start);
		rvn_free(mm->edges[i].label_end);
	}
	for (i = 0; i < mm->cluster_count; i++) {
		rvn_free(mm->clusters[i].id);
		rvn_free(mm->clusters[i].title);
	}
	for (i = 0; i < mm->event_count; i++) rvn_free(mm->events[i].text);
	for (i = 0; i < mm->slice_count; i++) rvn_free(mm->slices[i].label);
	for (i = 0; i < mm->task_count; i++) {
		rvn_free(mm->tasks[i].id);
		rvn_free(mm->tasks[i].label);
		rvn_free(mm->tasks[i].after_ids);
	}
	for (i = 0; i < mm->xy_x_cat_count; i++) rvn_free(mm->xy_x_cats[i]);
	for (i = 0; i < mm->xy_series_count; i++) {
		rvn_free(mm->xy_series[i].label);
		rvn_free(mm->xy_series[i].values);
	}
	for (i = 0; i < mm->tl_period_count; i++) {
		uint32_t j;
		rvn_free(mm->tl_periods[i].label);
		for (j = 0; j < mm->tl_periods[i].event_count; j++) rvn_free(mm->tl_periods[i].events[j]);
		rvn_free(mm->tl_periods[i].events);
	}
	for (i = 0; i < mm->git_branch_count; i++) rvn_free(mm->git_branches[i].name);
	for (i = 0; i < mm->git_commit_count; i++) {
		rvn_free(mm->git_commits[i].id);
		rvn_free(mm->git_commits[i].tag);
	}
	for (i = 0; i < mm->mind_node_count; i++) rvn_free(mm->mind_nodes[i].label);
	rvn_free(mm->nodes);
	rvn_free(mm->edges);
	rvn_free(mm->clusters);
	rvn_free(mm->events);
	rvn_free(mm->slices);
	rvn_free(mm->tasks);
	rvn_free(mm->date_format);
	rvn_free(mm->axis_format);
	rvn_free(mm->xy_x_title);
	rvn_free(mm->xy_y_title);
	rvn_free(mm->xy_x_cats);
	rvn_free(mm->xy_series);
	rvn_free(mm->tl_periods);
	rvn_free(mm->git_branches);
	rvn_free(mm->git_commits);
	rvn_free(mm->mind_nodes);
	rvn_free(mm->items);
	rvn_free(mm->points);
	rvn_free(mm->strings.data);
	rvn_free(mm->error);
	rvn_free(mm->error_text);
	rvn_free(mm->title);
	rvn_free(mm->acc_title);
	rvn_free(mm->acc_description);
	rvn_free(mm->theme);
	rvn_free(mm);
}

/* ---------------------------------------------------------------------------
 *  The scene
 * ------------------------------------------------------------------------- */

rvn_mm_item_t* rvn_mm_add_item(rvn_mm_t* mm, int kind) {
	rvn_mm_item_t* item;
	RVN_ARRAY_RESERVE(mm->items, mm->item_cap, mm->item_count + 1);
	item = &mm->items[mm->item_count++];
	memset(item, 0, sizeof(*item));
	item->kind = (uint8_t)kind;
	item->text = RVN_MM_C_TEXT;
	item->text_scale = 1.0f;
	item->stroke_width = 1.0f;
	item->align = 0.5f;
	return item;
}

void rvn_mm_item_set_text(rvn_mm_t* mm, rvn_mm_item_t* item, const char* text, int length) {
	if (!text) return;
	if (length < 0) length = (int)strlen(text);
	item->text_start = (uint32_t)mm->strings.length;
	item->text_length = (uint32_t)length;
	rvn_text_append(&mm->strings, text, (size_t)length);
	/* each text ends with a '\0' of its own */
	rvn_text_append(&mm->strings, "", 1);
}

uint32_t rvn_mm_add_point(rvn_mm_t* mm, float x, float y) {
	RVN_ARRAY_RESERVE(mm->points, mm->point_cap, (mm->point_count + 1) * 2u);
	mm->points[mm->point_count * 2u] = x;
	mm->points[mm->point_count * 2u + 1u] = y;
	return mm->point_count++;
}

void rvn_mm_layout(rvn_mm_t* mm, const rvn_mm_measure_t* measure) {
	if (!mm || !measure) return;
	mm->item_count = 0;
	mm->point_count = 0;
	mm->strings.length = 0;
	mm->width = mm->height = 0.0f;
	mm->font_size = measure->size;
	mm->line_height = measure->line_height;
	if (mm->error) rvn_mm_layout_error(mm, measure);
	else if (mm->kind == R_MERMAID_FLOWCHART || mm->kind == R_MERMAID_STATE || mm->kind == R_MERMAID_CLASS || mm->kind == R_MERMAID_ER) rvn_mm_layout_graph(mm, measure);
	else if (mm->kind == R_MERMAID_SEQUENCE) rvn_mm_layout_sequence(mm, measure);
	else if (mm->kind == R_MERMAID_PIE) rvn_mm_layout_pie(mm, measure);
	else if (mm->kind == R_MERMAID_GANTT) rvn_mm_layout_gantt(mm, measure);
	else if (mm->kind == R_MERMAID_XYCHART) rvn_mm_layout_xychart(mm, measure);
	else if (mm->kind == R_MERMAID_TIMELINE) rvn_mm_layout_timeline(mm, measure);
	else if (mm->kind == R_MERMAID_GITGRAPH) rvn_mm_layout_gitgraph(mm, measure);
	else if (mm->kind == R_MERMAID_MINDMAP) rvn_mm_layout_mindmap(mm, measure);
	mm->laid = R_TRUE;
}

void rvn_mm_summary(const rvn_mm_t* mm, rvn_text_t* out) {
	uint32_t i, nodes = 0, edges = 0;
	if (!mm) return;
	if (mm->error) {
		rvn_text_printf(out, "Mermaid diagram with an error on line %d: %s", mm->error_line, mm->error);
		return;
	}
	if (mm->acc_title && mm->acc_title[0]) {
		rvn_text_add(out, mm->acc_title);
		rvn_text_add(out, ", ");
	} else if (mm->title && mm->title[0]) {
		rvn_text_add(out, mm->title);
		rvn_text_add(out, ", ");
	}
	switch (mm->kind) {
		case R_MERMAID_FLOWCHART:
		case R_MERMAID_STATE:
			for (i = 0; i < mm->node_count; i++) {
				uint8_t shape = mm->nodes[i].shape;
				if (shape != RVN_MM_NOTE && (mm->kind == R_MERMAID_FLOWCHART || (shape != RVN_MM_START && shape != RVN_MM_END))) nodes++;
			}
			for (i = 0; i < mm->edge_count; i++) {
				if (mm->edges[i].length > 0) edges++;
			}
			if (mm->kind == R_MERMAID_FLOWCHART) {
				rvn_text_printf(out, "flowchart with %u node%s and %u link%s", nodes, nodes == 1 ? "" : "s", edges, edges == 1 ? "" : "s");
				if (mm->cluster_count) rvn_text_printf(out, " in %u subgraph%s", mm->cluster_count, mm->cluster_count == 1 ? "" : "s");
			} else {
				rvn_text_printf(out, "state diagram with %u state%s and %u transition%s", nodes, nodes == 1 ? "" : "s", edges, edges == 1 ? "" : "s");
			}
			break;
		case R_MERMAID_SEQUENCE:
			for (i = 0; i < mm->event_count; i++) {
				if (mm->events[i].kind == RVN_MM_EV_MESSAGE) edges++;
			}
			rvn_text_printf(out, "sequence diagram with %u participant%s and %u message%s", mm->node_count, mm->node_count == 1 ? "" : "s",
				edges, edges == 1 ? "" : "s");
			break;
		case R_MERMAID_PIE: {
			double total = 0.0;
			rvn_text_printf(out, "pie chart with %u slice%s", mm->slice_count, mm->slice_count == 1 ? "" : "s");
			for (i = 0; i < mm->slice_count; i++) total += mm->slices[i].value;
			for (i = 0; i < mm->slice_count && i < 20u; i++) {
				rvn_text_printf(out, "%s %s %.0f%%", i ? "," : ":", mm->slices[i].label,
					total > 0.0 ? mm->slices[i].value * 100.0 / total : 0.0);
			}
			break;
		}
		case R_MERMAID_CLASS:
			for (i = 0; i < mm->node_count; i++) if (mm->nodes[i].shape != RVN_MM_NOTE) nodes++;
			for (i = 0; i < mm->edge_count; i++) if (mm->edges[i].length > 0) edges++;
			rvn_text_printf(out, "class diagram with %u class%s and %u relation%s", nodes, nodes == 1 ? "" : "es", edges, edges == 1 ? "" : "s");
			break;
		case R_MERMAID_ER:
			rvn_text_printf(out, "entity-relationship diagram with %u entit%s and %u relationship%s", mm->node_count, mm->node_count == 1 ? "y" : "ies",
				mm->edge_count, mm->edge_count == 1 ? "" : "s");
			break;
		case R_MERMAID_GANTT:
			rvn_text_printf(out, "Gantt chart with %u task%s", mm->task_count, mm->task_count == 1 ? "" : "s");
			if (mm->cluster_count) rvn_text_printf(out, " in %u section%s", mm->cluster_count, mm->cluster_count == 1 ? "" : "s");
			break;
		case R_MERMAID_XYCHART: {
			uint32_t pts = mm->xy_x_cat_count;
			for (i = 0; i < mm->xy_series_count; i++) if (mm->xy_series[i].count > pts) pts = mm->xy_series[i].count;
			rvn_text_printf(out, "XY chart with %u series and %u point%s", mm->xy_series_count, pts, pts == 1 ? "" : "s");
			break;
		}
		case R_MERMAID_TIMELINE: {
			uint32_t evs = 0;
			for (i = 0; i < mm->tl_period_count; i++) evs += mm->tl_periods[i].event_count;
			rvn_text_printf(out, "timeline with %u period%s and %u event%s", mm->tl_period_count, mm->tl_period_count == 1 ? "" : "s",
				evs, evs == 1 ? "" : "s");
			if (mm->cluster_count) rvn_text_printf(out, " in %u section%s", mm->cluster_count, mm->cluster_count == 1 ? "" : "s");
			break;
		}
		case R_MERMAID_GITGRAPH:
			rvn_text_printf(out, "git graph with %u commit%s on %u branch%s", mm->git_commit_count, mm->git_commit_count == 1 ? "" : "s",
				mm->git_branch_count, mm->git_branch_count == 1 ? "" : "es");
			break;
		case R_MERMAID_MINDMAP:
			rvn_text_printf(out, "mindmap with %u node%s", mm->mind_node_count, mm->mind_node_count == 1 ? "" : "s");
			break;
		default:
			rvn_text_add(out, "empty Mermaid diagram");
			break;
	}
}

/* ---------------------------------------------------------------------------
 *  Themes of Mermaid
 * ------------------------------------------------------------------------- */

int rvn_mm_theme_colors(const char* theme, rvn_color_t* c) {
	static const uint32_t slices_light[12] = {
		0xECECFF, 0xFFFFDE, 0xB9B9FF, 0xD8FFD8, 0xFFD8D8, 0xD8F5FF, 0xFFE9C9, 0xE0D8FF, 0xCDE8D0, 0xF8D8EE, 0xD0D0D0, 0xFFF4B3
	};
	static const uint32_t slices_forest[12] = {
		0xCDE498, 0xCDFFB2, 0x6EAA49, 0xA6D49F, 0xEBF4C6, 0x9DC88D, 0x8AB17D, 0xC5E1A5, 0x7CA982, 0xDCEDC2, 0xB5D99C, 0xE8F3D6
	};
	static const uint32_t slices_dark[12] = {
		0x1F2020, 0x0B0000, 0x4D5D61, 0x3F5E3B, 0x5E3B3B, 0x3B4A5E, 0x5E553B, 0x4B3B5E, 0x3B5E59, 0x5E3B55, 0x555555, 0x2F3B5E
	};
	static const uint32_t slices_neutral[12] = {
		0xEEEEEE, 0xD6D6D6, 0xBDBDBD, 0xA6A6A6, 0x8E8E8E, 0x777777, 0xE4E4E4, 0xCCCCCC, 0xB3B3B3, 0x999999, 0x808080, 0x666666
	};
	const uint32_t* slices;
	uint32_t node, border, text, line, cluster, cluster_border, note, note_border, background, label;
	int i;
	if (!theme) return R_FALSE;
	if (rvn_stricmp(theme, "default") == 0 || rvn_stricmp(theme, "base") == 0) {
		node = 0xECECFF; border = 0x9370DB; text = 0x333333; line = 0x333333; cluster = 0xFFFFDE; cluster_border = 0xAAAA33;
		note = 0xFFF5AD; note_border = 0xAAAA33; background = 0xFFFFFF; label = 0xE8E8E8; slices = slices_light;
	} else if (rvn_stricmp(theme, "forest") == 0) {
		node = 0xCDE498; border = 0x13540C; text = 0x000000; line = 0x008000; cluster = 0xCDFFB2; cluster_border = 0x6EAA49;
		note = 0xFFF5AD; note_border = 0x6EAA49; background = 0xFFFFFF; label = 0xE8E8E8; slices = slices_forest;
	} else if (rvn_stricmp(theme, "dark") == 0) {
		node = 0x1F2020; border = 0xCCCCCC; text = 0xCCCCCC; line = 0xD3D3D3; cluster = 0x2D3637; cluster_border = 0x777777;
		note = 0x4E4E4E; note_border = 0x888888; background = 0x333333; label = 0x585858; slices = slices_dark;
	} else if (rvn_stricmp(theme, "neutral") == 0) {
		node = 0xEEEEEE; border = 0x999999; text = 0x333333; line = 0x666666; cluster = 0xF4F4F4; cluster_border = 0x999999;
		note = 0xEEEEEE; note_border = 0x999999; background = 0xFFFFFF; label = 0xE8E8E8; slices = slices_neutral;
	} else {
		return R_FALSE;
	}
	c[RVN_MM_C_NONE] = 0;
	c[RVN_MM_C_EXPLICIT] = 0;
	c[RVN_MM_C_BACKGROUND] = rvn_hex(background, 255);
	c[RVN_MM_C_NODE] = rvn_hex(node, 255);
	c[RVN_MM_C_NODE_BORDER] = rvn_hex(border, 255);
	c[RVN_MM_C_TEXT] = rvn_hex(text, 255);
	c[RVN_MM_C_LINE] = rvn_hex(line, 255);
	c[RVN_MM_C_CLUSTER] = rvn_hex(cluster, 255);
	c[RVN_MM_C_CLUSTER_BORDER] = rvn_hex(cluster_border, 255);
	c[RVN_MM_C_NOTE] = rvn_hex(note, 255);
	c[RVN_MM_C_NOTE_BORDER] = rvn_hex(note_border, 255);
	c[RVN_MM_C_NOTE_TEXT] = rvn_hex(text, 255);
	c[RVN_MM_C_LABEL] = rvn_hex(label, 255);
	c[RVN_MM_C_ACTIVATION] = rvn_hex(rvn_stricmp(theme, "dark") == 0 ? 0x81B1DB : 0xF4F4F4, 255);
	c[RVN_MM_C_BLOCK_BORDER] = rvn_hex(cluster_border, 255);
	c[RVN_MM_C_ACCENT] = rvn_hex(border, 255);
	c[RVN_MM_C_ACCENT_TEXT] = rvn_hex(background, 255);
	c[RVN_MM_C_ERROR] = rvn_hex(0xFFE4E1, 255);
	c[RVN_MM_C_ERROR_BORDER] = rvn_hex(0xD9534F, 255);
	c[RVN_MM_C_ERROR_TEXT] = rvn_hex(0x552222, 255);
	for (i = 0; i < 12; i++) c[RVN_MM_C_SLICE + i] = rvn_hex(slices[i], 255);
	return R_TRUE;
}

/* ---------------------------------------------------------------------------
 *  SVG
 * ------------------------------------------------------------------------- */

static void rvn_mm_svg_color(rvn_text_t* out, const char* attribute, rvn_color_t color) {
	uint32_t a = rvn_color_a(color);
	if (a == 0) {
		rvn_text_printf(out, " %s=\"none\"", attribute);
		return;
	}
	rvn_text_printf(out, " %s=\"#%02x%02x%02x\"", attribute, color & 0xFFu, (color >> 8) & 0xFFu, (color >> 16) & 0xFFu);
	if (a < 255u) rvn_text_printf(out, " %s-opacity=\"%.3f\"", attribute, (double)a / 255.0);
}

static rvn_color_t rvn_mm_resolve(const rvn_color_t* colors, uint8_t slot, rvn_color_t explicit_color) {
	if (slot == RVN_MM_C_EXPLICIT) return explicit_color;
	if (slot >= RVN_MM_C_COUNT_) return 0;
	return colors[slot];
}

static void rvn_mm_svg_escape(rvn_text_t* out, const char* text, size_t length) {
	size_t i;
	for (i = 0; i < length; i++) {
		switch (text[i]) {
			case '<': rvn_text_add(out, "&lt;"); break;
			case '>': rvn_text_add(out, "&gt;"); break;
			case '&': rvn_text_add(out, "&amp;"); break;
			case '"': rvn_text_add(out, "&quot;"); break;
			default: rvn_text_append(out, text + i, 1); break;
		}
	}
}

int rvn_mm_shape_polygon(const rvn_mm_item_t* item, float* xy, int max) {
	float x = item->x, y = item->y, w = item->w, h = item->h;
	float pts[12];
	int n = 0, i;
#define RVN_MM_PT(px, py) do { pts[n * 2] = (px); pts[n * 2 + 1] = (py); n++; } while (0)
	switch (item->shape) {
		case RVN_MM_RHOMBUS:
			RVN_MM_PT(x + w * 0.5f, y); RVN_MM_PT(x + w, y + h * 0.5f); RVN_MM_PT(x + w * 0.5f, y + h); RVN_MM_PT(x, y + h * 0.5f);
			break;
		case RVN_MM_HEXAGON: {
			float s = h * 0.25f;
			RVN_MM_PT(x + s, y); RVN_MM_PT(x + w - s, y); RVN_MM_PT(x + w, y + h * 0.5f);
			RVN_MM_PT(x + w - s, y + h); RVN_MM_PT(x + s, y + h); RVN_MM_PT(x, y + h * 0.5f);
			break;
		}
		case RVN_MM_PARALLELOGRAM: {
			float s = h * 0.3f;
			RVN_MM_PT(x + s, y); RVN_MM_PT(x + w, y); RVN_MM_PT(x + w - s, y + h); RVN_MM_PT(x, y + h);
			break;
		}
		case RVN_MM_PARALLELOGRAM_ALT: {
			float s = h * 0.3f;
			RVN_MM_PT(x, y); RVN_MM_PT(x + w - s, y); RVN_MM_PT(x + w, y + h); RVN_MM_PT(x + s, y + h);
			break;
		}
		case RVN_MM_TRAPEZOID: {
			float s = h * 0.3f;
			RVN_MM_PT(x + s, y); RVN_MM_PT(x + w - s, y); RVN_MM_PT(x + w, y + h); RVN_MM_PT(x, y + h);
			break;
		}
		case RVN_MM_TRAPEZOID_ALT: {
			float s = h * 0.3f;
			RVN_MM_PT(x, y); RVN_MM_PT(x + w, y); RVN_MM_PT(x + w - s, y + h); RVN_MM_PT(x + s, y + h);
			break;
		}
		case RVN_MM_ASYMMETRIC: {
			float s = h * 0.35f;
			RVN_MM_PT(x, y); RVN_MM_PT(x + w, y); RVN_MM_PT(x + w, y + h); RVN_MM_PT(x, y + h); RVN_MM_PT(x + s, y + h * 0.5f);
			break;
		}
		case RVN_MM_TAG: {
			float s = h * 0.35f;
			RVN_MM_PT(x, y); RVN_MM_PT(x + w, y); RVN_MM_PT(x + w, y + h - s); RVN_MM_PT(x + w - s, y + h); RVN_MM_PT(x, y + h);
			break;
		}
		default:
			return 0;
	}
#undef RVN_MM_PT
	if (n > max) n = max;
	for (i = 0; i < n * 2; i++) xy[i] = pts[i];
	return n;
}

void rvn_mm_svg(const rvn_mm_t* mm, const rvn_color_t* colors, const char* font_family, rvn_text_t* out) {
	uint32_t i;
	float size, line_height;
	if (!mm) return;
	size = mm->font_size > 0.0f ? mm->font_size : 14.0f;
	line_height = mm->line_height > 0.0f ? mm->line_height : size * 1.3f;
	rvn_text_printf(out, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%.0f\" height=\"%.0f\" viewBox=\"0 0 %.2f %.2f\">\n",
		(double)ceilf(mm->width), (double)ceilf(mm->height), (double)mm->width, (double)mm->height);
	rvn_text_add(out, "<rect width=\"100%\" height=\"100%\"");
	rvn_mm_svg_color(out, "fill", colors[RVN_MM_C_BACKGROUND]);
	rvn_text_add(out, "/>\n");
	for (i = 0; i < mm->item_count; i++) {
		const rvn_mm_item_t* item = &mm->items[i];
		rvn_color_t fill = rvn_mm_resolve(colors, item->fill, item->fill_color);
		rvn_color_t stroke = rvn_mm_resolve(colors, item->stroke, item->stroke_color);
		switch (item->kind) {
			case RVN_MM_ITEM_SHAPE: {
				float xy[64];
				int n = rvn_mm_shape_polygon(item, xy, 32), k;
				if (item->shape == RVN_MM_CYLINDER) {
					float ry = rvn_minf(item->h * 0.15f, item->w * 0.1f + 3.0f), rx = item->w * 0.5f;
					rvn_text_printf(out, "<path d=\"M%.2f %.2f a%.2f %.2f 0 0 0 %.2f 0 v%.2f a%.2f %.2f 0 0 1 %.2f 0 Z M%.2f %.2f a%.2f %.2f 0 0 0 %.2f 0\"",
						(double)item->x, (double)(item->y + ry), (double)rx, (double)ry, (double)item->w, (double)(item->h - 2.0f * ry),
						(double)rx, (double)ry, (double)-item->w, (double)item->x, (double)(item->y + ry), (double)rx, (double)ry, (double)item->w);
				} else if (n > 0) {
					rvn_text_add(out, "<polygon points=\"");
					for (k = 0; k < n; k++) rvn_text_printf(out, "%s%.2f,%.2f", k ? " " : "", (double)xy[k * 2], (double)xy[k * 2 + 1]);
					rvn_text_add(out, "\"");
				} else if (item->shape == RVN_MM_CIRCLE || item->shape == RVN_MM_DOUBLE_CIRCLE || item->shape == RVN_MM_START || item->shape == RVN_MM_END) {
					rvn_text_printf(out, "<circle cx=\"%.2f\" cy=\"%.2f\" r=\"%.2f\"", (double)(item->x + item->w * 0.5f), (double)(item->y + item->h * 0.5f),
						(double)(item->w * 0.5f));
				} else {
					float radius = item->shape == RVN_MM_ROUND ? 5.0f : (item->shape == RVN_MM_STADIUM ? item->h * 0.5f : (item->shape == RVN_MM_BAR ? 2.0f : 0.0f));
					rvn_text_printf(out, "<rect x=\"%.2f\" y=\"%.2f\" width=\"%.2f\" height=\"%.2f\" rx=\"%.2f\"", (double)item->x, (double)item->y,
						(double)item->w, (double)item->h, (double)radius);
				}
				rvn_mm_svg_color(out, "fill", fill);
				rvn_mm_svg_color(out, "stroke", stroke);
				if (rvn_color_a(stroke)) rvn_text_printf(out, " stroke-width=\"%.2f\"", (double)item->stroke_width);
				if (item->line == RVN_MM_LINE_DOTTED) rvn_text_add(out, " stroke-dasharray=\"4 3\"");
				rvn_text_add(out, "/>\n");
				if (item->shape == RVN_MM_DOUBLE_CIRCLE || item->shape == RVN_MM_END) {
					float inset = item->shape == RVN_MM_END ? item->w * 0.25f : 4.0f;
					rvn_text_printf(out, "<circle cx=\"%.2f\" cy=\"%.2f\" r=\"%.2f\"", (double)(item->x + item->w * 0.5f), (double)(item->y + item->h * 0.5f),
						(double)(item->w * 0.5f - inset));
					if (item->shape == RVN_MM_END) rvn_mm_svg_color(out, "fill", stroke);
					else rvn_text_add(out, " fill=\"none\"");
					rvn_mm_svg_color(out, "stroke", stroke);
					rvn_text_add(out, "/>\n");
				}
				if (item->shape == RVN_MM_SUBROUTINE) {
					float inset = rvn_minf(8.0f, item->w * 0.1f);
					rvn_text_printf(out, "<path d=\"M%.2f %.2f v%.2f M%.2f %.2f v%.2f\"", (double)(item->x + inset), (double)item->y, (double)item->h,
						(double)(item->x + item->w - inset), (double)item->y, (double)item->h);
					rvn_mm_svg_color(out, "stroke", stroke);
					rvn_text_add(out, "/>\n");
				}
				break;
			}
			case RVN_MM_ITEM_PATH: {
				uint32_t k;
				if (item->point_count < 2) break;
				rvn_text_add(out, "<polyline fill=\"none\" points=\"");
				for (k = 0; k < item->point_count; k++) {
					const float* pt = &mm->points[(item->first_point + k) * 2u];
					rvn_text_printf(out, "%s%.2f,%.2f", k ? " " : "", (double)pt[0], (double)pt[1]);
				}
				rvn_text_add(out, "\"");
				rvn_mm_svg_color(out, "stroke", stroke);
				rvn_text_printf(out, " stroke-width=\"%.2f\" stroke-linecap=\"round\" stroke-linejoin=\"round\"", (double)item->stroke_width);
				if (item->line == RVN_MM_LINE_DOTTED) rvn_text_add(out, " stroke-dasharray=\"3 3\"");
				rvn_text_add(out, "/>\n");
				{
					/* the heads, as the painter draws them */
					int end;
					for (end = 0; end < 2; end++) {
						uint8_t head = end ? item->head_end : item->head_start;
						const float* a = &mm->points[(item->first_point + (end ? item->point_count - 1u : 0u)) * 2u];
						const float* b = &mm->points[(item->first_point + (end ? item->point_count - 2u : 1u)) * 2u];
						float dx = a[0] - b[0], dy = a[1] - b[1], len = sqrtf(dx * dx + dy * dy), s = 8.0f + item->stroke_width;
						if (head == RVN_MM_HEAD_NONE || len <= 0.0f) continue;
						dx /= len;
						dy /= len;
						if (head == RVN_MM_HEAD_ARROW) {
							rvn_text_printf(out, "<polygon points=\"%.2f,%.2f %.2f,%.2f %.2f,%.2f\"", (double)a[0], (double)a[1],
								(double)(a[0] - dx * s - dy * s * 0.45f), (double)(a[1] - dy * s + dx * s * 0.45f),
								(double)(a[0] - dx * s + dy * s * 0.45f), (double)(a[1] - dy * s - dx * s * 0.45f));
							rvn_mm_svg_color(out, "fill", stroke);
							rvn_text_add(out, "/>\n");
						} else if (head == RVN_MM_HEAD_OPEN) {
							rvn_text_printf(out, "<polyline fill=\"none\" points=\"%.2f,%.2f %.2f,%.2f %.2f,%.2f\"", (double)(a[0] - dx * s * 0.6f - dy * s * 0.45f),
								(double)(a[1] - dy * s * 0.6f + dx * s * 0.45f), (double)a[0], (double)a[1], (double)(a[0] - dx * s * 0.6f + dy * s * 0.45f),
								(double)(a[1] - dy * s * 0.6f - dx * s * 0.45f));
							rvn_mm_svg_color(out, "stroke", stroke);
							rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)item->stroke_width);
						} else if (head == RVN_MM_HEAD_CROSS) {
							float h = s * 0.4f;
							rvn_text_printf(out, "<path d=\"M%.2f %.2f L%.2f %.2f M%.2f %.2f L%.2f %.2f\"", (double)(a[0] - h), (double)(a[1] - h), (double)(a[0] + h),
								(double)(a[1] + h), (double)(a[0] - h), (double)(a[1] + h), (double)(a[0] + h), (double)(a[1] - h));
							rvn_mm_svg_color(out, "stroke", stroke);
							rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)(item->stroke_width + 0.5f));
						} else if (head == RVN_MM_HEAD_CIRCLE) {
							rvn_text_printf(out, "<circle cx=\"%.2f\" cy=\"%.2f\" r=\"%.2f\"", (double)(a[0] - dx * 4.0f), (double)(a[1] - dy * 4.0f), 4.0);
							rvn_mm_svg_color(out, "fill", colors[RVN_MM_C_BACKGROUND]);
							rvn_mm_svg_color(out, "stroke", stroke);
							rvn_text_add(out, "/>\n");
						} else if (head == RVN_MM_HEAD_TRIANGLE) {
							float bx = a[0] - dx * s * 1.15f, by = a[1] - dy * s * 1.15f;
							rvn_text_printf(out, "<polygon points=\"%.2f,%.2f %.2f,%.2f %.2f,%.2f\"", (double)a[0], (double)a[1],
								(double)(bx - dy * s * 0.55f), (double)(by + dx * s * 0.55f),
								(double)(bx + dy * s * 0.55f), (double)(by - dx * s * 0.55f));
							rvn_mm_svg_color(out, "fill", colors[RVN_MM_C_BACKGROUND]);
							rvn_mm_svg_color(out, "stroke", stroke);
							rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)item->stroke_width);
						} else if (head == RVN_MM_HEAD_DIAMOND || head == RVN_MM_HEAD_DIAMOND_OPEN) {
							float l = s * 1.35f, hw = s * 0.48f;
							float mx = a[0] - dx * l * 0.5f, my = a[1] - dy * l * 0.5f;
							float tx = a[0] - dx * l, ty = a[1] - dy * l;
							rvn_text_printf(out, "<polygon points=\"%.2f,%.2f %.2f,%.2f %.2f,%.2f %.2f,%.2f\"",
								(double)a[0], (double)a[1], (double)(mx - dy * hw), (double)(my + dx * hw),
								(double)tx, (double)ty, (double)(mx + dy * hw), (double)(my - dx * hw));
							rvn_mm_svg_color(out, "fill", head == RVN_MM_HEAD_DIAMOND ? stroke : colors[RVN_MM_C_BACKGROUND]);
							rvn_mm_svg_color(out, "stroke", stroke);
							rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)item->stroke_width);
						} else if (head == RVN_MM_HEAD_ER_ONE || head == RVN_MM_HEAD_ER_ZERO_ONE || head == RVN_MM_HEAD_ER_MANY || head == RVN_MM_HEAD_ER_ZERO_MANY) {
							float bh = s * 0.52f, d1 = s * 0.55f, d2 = s * 1.15f;
							if (head == RVN_MM_HEAD_ER_ONE || head == RVN_MM_HEAD_ER_ZERO_ONE) {
								float p1x = a[0] - dx * d1, p1y = a[1] - dy * d1;
								rvn_text_printf(out, "<line x1=\"%.2f\" y1=\"%.2f\" x2=\"%.2f\" y2=\"%.2f\"",
									(double)(p1x - dy * bh), (double)(p1y + dx * bh), (double)(p1x + dy * bh), (double)(p1y - dx * bh));
								rvn_mm_svg_color(out, "stroke", stroke);
								rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)item->stroke_width);
							} else {
								float fx = a[0] - dx * d2, fy = a[1] - dy * d2;
								rvn_text_printf(out, "<path fill=\"none\" d=\"M%.2f %.2f L%.2f %.2f M%.2f %.2f L%.2f %.2f\"",
									(double)fx, (double)fy, (double)(a[0] - dy * bh * 1.15f), (double)(a[1] + dx * bh * 1.15f),
									(double)fx, (double)fy, (double)(a[0] + dy * bh * 1.15f), (double)(a[1] - dx * bh * 1.15f));
								rvn_mm_svg_color(out, "stroke", stroke);
								rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)item->stroke_width);
							}
							if (head == RVN_MM_HEAD_ER_ONE || head == RVN_MM_HEAD_ER_MANY) {
								float p2x = a[0] - dx * d2, p2y = a[1] - dy * d2;
								rvn_text_printf(out, "<line x1=\"%.2f\" y1=\"%.2f\" x2=\"%.2f\" y2=\"%.2f\"",
									(double)(p2x - dy * bh), (double)(p2y + dx * bh), (double)(p2x + dy * bh), (double)(p2y - dx * bh));
								rvn_mm_svg_color(out, "stroke", stroke);
								rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)item->stroke_width);
							} else {
								float cr = s * 0.36f;
								rvn_text_printf(out, "<circle cx=\"%.2f\" cy=\"%.2f\" r=\"%.2f\"",
									(double)(a[0] - dx * (d2 + cr * 0.6f)), (double)(a[1] - dy * (d2 + cr * 0.6f)), (double)cr);
								rvn_mm_svg_color(out, "fill", colors[RVN_MM_C_BACKGROUND]);
								rvn_mm_svg_color(out, "stroke", stroke);
								rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)item->stroke_width);
							}
						}
					}
				}
				break;
			}
			case RVN_MM_ITEM_WEDGE: {
				float cx = item->x, cy = item->y, r = item->w;
				float x0 = cx + sinf(item->a0) * r, y0 = cy - cosf(item->a0) * r;
				float x1 = cx + sinf(item->a1) * r, y1 = cy - cosf(item->a1) * r;
				if (item->a1 - item->a0 >= 6.2831f) {
					rvn_text_printf(out, "<circle cx=\"%.2f\" cy=\"%.2f\" r=\"%.2f\"", (double)cx, (double)cy, (double)r);
				} else {
					rvn_text_printf(out, "<path d=\"M%.2f %.2f L%.2f %.2f A%.2f %.2f 0 %d 1 %.2f %.2f Z\"", (double)cx, (double)cy, (double)x0, (double)y0,
						(double)r, (double)r, item->a1 - item->a0 > 3.14159265f ? 1 : 0, (double)x1, (double)y1);
				}
				rvn_mm_svg_color(out, "fill", fill);
				rvn_mm_svg_color(out, "stroke", stroke);
				rvn_text_printf(out, " stroke-width=\"%.2f\"/>\n", (double)item->stroke_width);
				break;
			}
			default:
				break;
		}
		/* the text of a shape or a text item */
		if (item->text_length && (item->kind == RVN_MM_ITEM_SHAPE || item->kind == RVN_MM_ITEM_TEXT)) {
			const char* text = rvn_mm_item_text(mm, item);
			const char* line = text;
			const char* stop = text + item->text_length;
			rvn_color_t color = rvn_mm_resolve(colors, item->text, item->text_color);
			float item_line = line_height * item->text_scale;
			int lines = 1, k = 0;
			const char* c;
			float top;
			for (c = text; c < stop; c++) if (*c == '\n') lines++;
			top = item->kind == RVN_MM_ITEM_TEXT ? item->y : item->y + (item->h - item_line * (float)lines) * 0.5f;
			while (line <= stop) {
				const char* line_end = memchr(line, '\n', (size_t)(stop - line));
				float x = item->x + item->w * item->align;
				if (!line_end) line_end = stop;
				rvn_text_printf(out, "<text x=\"%.2f\" y=\"%.2f\" font-family=\"%s\" font-size=\"%.2f\" text-anchor=\"%s\" dominant-baseline=\"central\"",
					(double)x, (double)(top + item_line * ((float)k + 0.5f)), font_family ? font_family : "sans-serif", (double)(size * item->text_scale),
					item->align < 0.25f ? "start" : (item->align > 0.75f ? "end" : "middle"));
				if (item->bold) rvn_text_add(out, " font-weight=\"bold\"");
				rvn_mm_svg_color(out, "fill", color);
				rvn_text_add(out, ">");
				rvn_mm_svg_escape(out, line, (size_t)(line_end - line));
				rvn_text_add(out, "</text>\n");
				k++;
				if (line_end >= stop) break;
				line = line_end + 1;
			}
		}
	}
	rvn_text_add(out, "</svg>\n");
}
