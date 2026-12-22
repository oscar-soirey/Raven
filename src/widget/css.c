/**
 * Raven - widget/css.c
 * The syntax of style sheets (see css.h): a sheet becomes the document a
 * theme file in XML would give, and a selector what a rule applies to.
 *
 * The text may come from anywhere: nothing here recurses on the depth of the
 * text (blocks and parentheses are counted), except the variables that name
 * other variables, whose depth, work and size are bounded.
 */

#include "css.h"

#include <math.h>

/* ---------------------------------------------------------------------------
 *  Characters
 * ------------------------------------------------------------------------- */

static int rvn_css_space(char c) {
	/* (a 0 byte would cut every text it is in) */
	return c == ' ' || c == '\t' || c == '\r' || c == '\n' || c == '\f' || c == '\0';
}

static int rvn_css_ident(char c) {
	unsigned char u = (unsigned char)c;
	return (u >= 'a' && u <= 'z') || (u >= 'A' && u <= 'Z') || (u >= '0' && u <= '9') || u == '_' || u == '-' || u >= 0x80u;
}

int rvn_css_is_sheet(const char* text, size_t size) {
	size_t i = 0;
	if (size >= 3 && memcmp(text, "\xEF\xBB\xBF", 3) == 0) i = 3;
	while (i < size && (text[i] == ' ' || text[i] == '\t' || text[i] == '\r' || text[i] == '\n')) i++;
	return i < size && text[i] != '<';
}

/* ---------------------------------------------------------------------------
 *  Reading the text
 * ------------------------------------------------------------------------- */

typedef struct rvn_css_declaration_t {
	const char* name;
	const char* value;
	int line;
	struct rvn_css_declaration_t* next;
} rvn_css_declaration_t;

typedef struct rvn_css_reader_t {
	const char* cursor;
	const char* end;
	int line;
	rvn_xml_document_t* document;
	rvn_css_problem_t problem;
	void* user;
	/** Custom properties of :root ("--brand"), the last one of a name first. */
	rvn_css_declaration_t* variables;
	int variable_count;
	int declaration_count;
	int rule_count;
	/** A limit was passed: said once. */
	int full;
	/** Variables that can still be replaced: a sheet cannot make this run for long. */
	int work;
} rvn_css_reader_t;

static void rvn_css_problem(rvn_css_reader_t* reader, int line, const char* format, const char* a) {
	char message[240];
	if (!reader->problem) return;
	snprintf(message, sizeof(message), format, a ? a : "");
	reader->problem(reader->user, line, message);
}

static void rvn_css_advance(rvn_css_reader_t* reader) {
	if (reader->cursor >= reader->end) return;
	if (*reader->cursor == '\n') reader->line++;
	reader->cursor++;
}

static int rvn_css_at_comment(const rvn_css_reader_t* reader) {
	return reader->end - reader->cursor >= 2 && reader->cursor[0] == '/' && reader->cursor[1] == '*';
}

static void rvn_css_skip_comment(rvn_css_reader_t* reader) {
	int line = reader->line;
	reader->cursor += 2;
	while (reader->cursor < reader->end) {
		if (reader->end - reader->cursor >= 2 && reader->cursor[0] == '*' && reader->cursor[1] == '/') {
			reader->cursor += 2;
			return;
		}
		rvn_css_advance(reader);
	}
	rvn_css_problem(reader, line, "a comment is not closed (*/)%s", "");
}

static void rvn_css_skip_space(rvn_css_reader_t* reader) {
	while (reader->cursor < reader->end) {
		if (rvn_css_at_comment(reader)) rvn_css_skip_comment(reader);
		else if (rvn_css_space(*reader->cursor)) rvn_css_advance(reader);
		else return;
	}
}

/* Appends a quoted string, its quotes included; one that is not closed ends with its line. */
static void rvn_css_take_string(rvn_css_reader_t* reader, rvn_text_t* out) {
	char quote = *reader->cursor;
	int line = reader->line;
	const char* start = reader->cursor;
	reader->cursor++;
	while (reader->cursor < reader->end && *reader->cursor != quote && *reader->cursor != '\n' && *reader->cursor != '\0') reader->cursor++;
	if (out) rvn_text_append(out, start, (size_t)(reader->cursor - start));
	if (out) rvn_text_append(out, &quote, 1);
	if (reader->cursor < reader->end && *reader->cursor == quote) reader->cursor++;
	else rvn_css_problem(reader, line, "a text is not closed (%s)", quote == '"' ? "\"" : "'");
}

/* Skips a {...} the cursor is on, whatever is nested in it. */
static void rvn_css_skip_block(rvn_css_reader_t* reader) {
	int depth = 0;
	while (reader->cursor < reader->end) {
		char c = *reader->cursor;
		if (rvn_css_at_comment(reader)) {
			rvn_css_skip_comment(reader);
			continue;
		}
		if (c == '"' || c == '\'') {
			rvn_css_take_string(reader, NULL);
			continue;
		}
		rvn_css_advance(reader);
		if (c == '{') depth++;
		else if (c == '}' && --depth <= 0) return;
	}
}

/*
 * Reads up to one of the characters of `stops` outside of parentheses and
 * quotes, without the comments and the spaces around; the cursor stays on it.
 */
static void rvn_css_take_until(rvn_css_reader_t* reader, const char* stops, rvn_text_t* out) {
	int depth = 0;
	out->length = 0;
	if (out->data) out->data[0] = '\0';
	while (reader->cursor < reader->end) {
		char c = *reader->cursor;
		if (rvn_css_at_comment(reader)) {
			rvn_css_skip_comment(reader);
			c = ' ';
		} else if (c == '"' || c == '\'') {
			rvn_css_take_string(reader, out);
			continue;
		} else {
			/* (a parenthesis that is not closed does not hide the end of the block) */
			if ((depth == 0 || c == '{' || c == '}') && strchr(stops, c) && c != '\0') break;
			if (c == '(') depth++;
			else if (c == ')' && depth > 0) depth--;
			rvn_css_advance(reader);
		}
		if (rvn_css_space(c)) {
			/* one space for any run of them */
			if (out->length == 0 || out->data[out->length - 1] == ' ') continue;
			c = ' ';
		}
		rvn_text_append(out, &c, 1);
	}
	while (out->length > 0 && out->data[out->length - 1] == ' ') out->data[--out->length] = '\0';
}

int rvn_css_is_complete(const char* text, size_t size) {
	rvn_css_reader_t reader;
	int depth = 0, blocks = 0;
	memset(&reader, 0, sizeof(reader));
	reader.cursor = text;
	reader.end = text + size;
	while (reader.cursor < reader.end) {
		char c = *reader.cursor;
		if (rvn_css_at_comment(&reader)) {
			rvn_css_skip_comment(&reader);
			continue;
		}
		if (c == '"' || c == '\'') {
			rvn_css_take_string(&reader, NULL);
			continue;
		}
		reader.cursor++;
		if (c == '{') depth++;
		else if (c == '}' && depth > 0 && --depth == 0) blocks++;
	}
	return blocks > 0 && depth == 0;
}

/* ---------------------------------------------------------------------------
 *  Values: variables, colors, lengths
 * ------------------------------------------------------------------------- */

/* The end of a (...) that starts at `text`, or NULL: quotes are skipped. */
static const char* rvn_css_closing(const char* text) {
	int depth = 0;
	for (; *text; text++) {
		if (*text == '"' || *text == '\'') {
			const char* close = strchr(text + 1, *text);
			if (!close) return NULL;
			text = close;
		} else if (*text == '(') {
			depth++;
		} else if (*text == ')' && --depth == 0) {
			return text;
		}
	}
	return NULL;
}

static const rvn_css_declaration_t* rvn_css_variable(const rvn_css_reader_t* reader, const char* name, size_t length) {
	const rvn_css_declaration_t* walk;
	for (walk = reader->variables; walk; walk = walk->next) {
		if (strncmp(walk->name, name, length) == 0 && walk->name[length] == '\0') return walk;
	}
	return NULL;
}

/* Copies `length` bytes of a value, its var(--name, fallback) replaced. R_FALSE after telling why. */
static int rvn_css_expand(rvn_css_reader_t* reader, const char* text, size_t length, int line, int depth, rvn_text_t* out) {
	const char* end = text + length;
	while (text < end) {
		const char* start = text;
		const char* close;
		const char* name;
		const char* name_end;
		const rvn_css_declaration_t* variable;
		char quoted = 0;
		int ok;
		/* (the word of the function starts there: "myvar(" is none) */
		while (text < end) {
			if (quoted) {
				if (*text == quoted) quoted = 0;
			} else if (*text == '"' || *text == '\'') {
				quoted = *text;
			} else if (end - text >= 4 && rvn_strnicmp(text, "var(", 4) == 0 && (text == start || !rvn_css_ident(text[-1]))) {
				break;
			}
			text++;
		}
		rvn_text_append(out, start, (size_t)(text - start));
		if (out->length > RVN_CSS_MAX_VALUE) {
			rvn_css_problem(reader, line, "a value is too long once its variables are replaced%s", "");
			return R_FALSE;
		}
		if (text >= end) break;
		close = rvn_css_closing(text + 3);
		if (!close || close >= end) {
			rvn_css_problem(reader, line, "var( is not closed%s", "");
			return R_FALSE;
		}
		if (depth >= RVN_CSS_MAX_DEPTH || --reader->work < 0) {
			rvn_css_problem(reader, line, "variables name each other in a loop, or too deeply%s", "");
			return R_FALSE;
		}
		name = text + 4;
		while (*name == ' ') name++;
		name_end = name;
		while (name_end < close && rvn_css_ident(*name_end)) name_end++;
		variable = rvn_css_variable(reader, name, (size_t)(name_end - name));
		if (variable) {
			ok = rvn_css_expand(reader, variable->value, strlen(variable->value), line, depth + 1, out);
		} else {
			const char* fallback = name_end;
			while (*fallback == ' ') fallback++;
			if (*fallback != ',') {
				char missing[64];
				snprintf(missing, sizeof(missing), "%.*s", (int)(close - name < 60 ? close - name : 60), name);
				rvn_css_problem(reader, line, "no variable is called '%s' (they are given in :root)", missing);
				return R_FALSE;
			}
			fallback++;
			while (*fallback == ' ') fallback++;
			ok = rvn_css_expand(reader, fallback, (size_t)(close - fallback), line, depth + 1, out);
		}
		if (!ok) return R_FALSE;
		text = close + 1;
	}
	return R_TRUE;
}

/* The hue of hsl(): one channel of the color. */
static float rvn_css_hue(float p, float q, float t) {
	if (t < 0.0f) t += 1.0f;
	if (t > 1.0f) t -= 1.0f;
	if (t < 1.0f / 6.0f) return p + (q - p) * 6.0f * t;
	if (t < 0.5f) return q;
	if (t < 2.0f / 3.0f) return p + (q - p) * (2.0f / 3.0f - t) * 6.0f;
	return p;
}

/* rgb(), rgba(), hsl(), hsla(), with commas or spaces ("rgb(20 30 40 / 50%)"). R_FALSE when it is none of them. */
static int rvn_css_color_function(const char* text, char out[10]) {
	float values[4] = { 0.0f, 0.0f, 0.0f, 1.0f };
	int percent[4] = { 0, 0, 0, 0 };
	float rgb[3];
	int count = 0, hsl, i;
	const char* walk;
	if (rvn_strnicmp(text, "rgba(", 5) == 0 || rvn_strnicmp(text, "hsla(", 5) == 0) walk = text + 5;
	else if (rvn_strnicmp(text, "rgb(", 4) == 0 || rvn_strnicmp(text, "hsl(", 4) == 0) walk = text + 4;
	else return R_FALSE;
	hsl = text[0] == 'h' || text[0] == 'H';
	for (;;) {
		char word[24];
		size_t length = 0;
		while (*walk == ' ' || *walk == ',' || *walk == '/') walk++;
		if (*walk == ')') break;
		if (count == 4) return R_FALSE;
		while (*walk && *walk != ' ' && *walk != ',' && *walk != '/' && *walk != ')') {
			if (length + 1 >= sizeof(word)) return R_FALSE;
			word[length++] = *walk++;
		}
		if (!*walk) return R_FALSE;
		word[length] = '\0';
		if (length > 0 && word[length - 1] == '%') {
			percent[count] = R_TRUE;
			word[length - 1] = '\0';
		} else if (hsl && count == 0 && length > 3 && rvn_stricmp(word + length - 3, "deg") == 0) {
			word[length - 3] = '\0';
		}
		if (!rvn_parse_float(word, &values[count])) return R_FALSE;
		if (percent[count]) values[count] /= 100.0f;
		count++;
	}
	if (count < 3 || walk[1] != '\0') return R_FALSE;
	if (hsl) {
		float hue = fmodf(values[0], 360.0f) / 360.0f, saturation, lightness, p, q;
		/* (the two others are percentages, or numbers from 0 to 100) */
		saturation = rvn_clampf(percent[1] ? values[1] : values[1] / 100.0f, 0.0f, 1.0f);
		lightness = rvn_clampf(percent[2] ? values[2] : values[2] / 100.0f, 0.0f, 1.0f);
		if (hue < 0.0f) hue += 1.0f;
		q = lightness < 0.5f ? lightness * (1.0f + saturation) : lightness + saturation - lightness * saturation;
		p = 2.0f * lightness - q;
		rgb[0] = rvn_css_hue(p, q, hue + 1.0f / 3.0f);
		rgb[1] = rvn_css_hue(p, q, hue);
		rgb[2] = rvn_css_hue(p, q, hue - 1.0f / 3.0f);
	} else {
		for (i = 0; i < 3; i++) rgb[i] = percent[i] ? values[i] : values[i] / 255.0f;
	}
	snprintf(out, 10, "#%02X%02X%02X%02X", (unsigned)(rvn_clampf(rgb[0], 0.0f, 1.0f) * 255.0f + 0.5f),
		(unsigned)(rvn_clampf(rgb[1], 0.0f, 1.0f) * 255.0f + 0.5f), (unsigned)(rvn_clampf(rgb[2], 0.0f, 1.0f) * 255.0f + 0.5f),
		(unsigned)(rvn_clampf(values[3], 0.0f, 1.0f) * 255.0f + 0.5f));
	return R_TRUE;
}

/** Most words of a value ("0 4px 12px #0008" has four). */
#define RVN_CSS_MAX_WORDS 16

/*
 * Cuts a value at its spaces (not those of a function or of a text), and
 * writes each word as a theme file has it: a color function as #RRGGBBAA, a
 * length without its "px", and with `fractions` a percentage as a fraction
 * (opacity: 80%). The number of words; -1 when there are too many.
 */
static int rvn_css_words(rvn_css_reader_t* reader, const char* text, int fractions, const char** words) {
	int count = 0;
	while (*text) {
		const char* start;
		char* word;
		char color[10];
		size_t length;
		while (*text == ' ') text++;
		if (!*text) break;
		start = text;
		while (*text && *text != ' ') {
			if (*text == '(') {
				const char* close = rvn_css_closing(text);
				text = close ? close + 1 : text + strlen(text);
			} else if (*text == '"' || *text == '\'') {
				const char* close = strchr(text + 1, *text);
				text = close ? close + 1 : text + strlen(text);
			} else {
				text++;
			}
		}
		if (count == RVN_CSS_MAX_WORDS) return -1;
		length = (size_t)(text - start);
		word = rvn_arena_strndup(&reader->document->arena, start, length);
		if (rvn_css_color_function(word, color)) {
			word = rvn_arena_strndup(&reader->document->arena, color, strlen(color));
		} else if (length > 1 && ((word[0] >= '0' && word[0] <= '9') || word[0] == '.' || word[0] == '-' || word[0] == '+')) {
			float number;
			char unit = word[length - 1];
			if (length > 2 && rvn_stricmp(word + length - 2, "px") == 0) {
				word[length - 2] = '\0';
			} else if (unit == '%' && fractions) {
				word[length - 1] = '\0';
				if (rvn_parse_float(word, &number)) {
					char fraction[32];
					snprintf(fraction, sizeof(fraction), "%g", (double)number / 100.0);
					word = rvn_arena_strndup(&reader->document->arena, fraction, strlen(fraction));
				} else {
					word[length - 1] = '%';
				}
			}
		}
		words[count++] = word;
	}
	return count;
}

/* The words again as one text, separated by spaces. */
static const char* rvn_css_join(rvn_css_reader_t* reader, const char* const* words, int count) {
	size_t length = 0;
	char* text;
	char* out;
	int i;
	if (count == 1) return words[0];
	for (i = 0; i < count; i++) length += strlen(words[i]) + 1;
	text = out = (char*)rvn_arena_alloc(&reader->document->arena, length + 1);
	for (i = 0; i < count; i++) {
		size_t size = strlen(words[i]);
		if (i > 0) *out++ = ' ';
		memcpy(out, words[i], size);
		out += size;
	}
	*out = '\0';
	return text;
}

/* A file or a name: without url(...) nor quotes. */
static const char* rvn_css_unquote(rvn_css_reader_t* reader, const char* value) {
	size_t length = strlen(value);
	if (rvn_strnicmp(value, "url(", 4) == 0 && value[length - 1] == ')') {
		value += 4;
		length -= 5;
		while (length > 0 && *value == ' ') {
			value++;
			length--;
		}
		while (length > 0 && value[length - 1] == ' ') length--;
	}
	if (length >= 2 && (value[0] == '"' || value[0] == '\'') && value[length - 1] == value[0]) {
		value++;
		length -= 2;
	}
	return rvn_arena_strndup(&reader->document->arena, value, length);
}

/* ---------------------------------------------------------------------------
 *  Properties
 * ------------------------------------------------------------------------- */

/* The properties whose name in CSS is not the one of a theme file. NULL: not at that place. */
static const struct { const char* css; const char* root; const char* rule; } g_css_names[] = {
	{ "background", "Window", "Background" }, { "background-color", "Window", "Background" },
	{ "color", "Text", "Text" }, { "border-color", "Border", "BorderColor" },
	{ "border-radius", "CornerRadius", "CornerRadius" }, { "accent-color", "Accent", "AccentColor" },
	{ "outline-color", "Focus", "Focus" }, { "font-family", "Font", NULL }
};

/* "border-top-color" as a theme file has it: "BorderTopColor". */
static const char* rvn_css_camel(rvn_css_reader_t* reader, const char* name) {
	char* text = rvn_arena_strndup(&reader->document->arena, name, strlen(name));
	char* out = text;
	int upper = R_TRUE;
	for (; *name; name++) {
		if (*name == '-') {
			upper = R_TRUE;
			continue;
		}
		*out++ = upper && *name >= 'a' && *name <= 'z' ? (char)(*name - 'a' + 'A') : *name;
		upper = R_FALSE;
	}
	*out = '\0';
	return text;
}

static rvn_xml_node_t* rvn_css_node(rvn_css_reader_t* reader, const char* name, int line) {
	rvn_xml_node_t* node = (rvn_xml_node_t*)rvn_arena_alloc(&reader->document->arena, sizeof(rvn_xml_node_t));
	rvn_xml_node_t* root = reader->document->root;
	memset(node, 0, sizeof(*node));
	node->name = name;
	node->text = "";
	node->line = line;
	node->column = 1;
	if (root) {
		node->parent = root;
		if (root->last_child) root->last_child->next = node;
		else root->first_child = node;
		root->last_child = node;
	}
	return node;
}

/* Adds an attribute at the end of a list: the last one of a name is the one that counts. */
static void rvn_css_attribute(rvn_css_reader_t* reader, rvn_xml_attribute_t** list, const char* name, const char* value, int line) {
	rvn_xml_attribute_t* attribute;
	rvn_xml_attribute_t** place = list;
	while (*place) {
		if (rvn_stricmp((*place)->name, name) == 0) *place = (*place)->next;
		else place = &(*place)->next;
	}
	attribute = (rvn_xml_attribute_t*)rvn_arena_alloc(&reader->document->arena, sizeof(rvn_xml_attribute_t));
	attribute->name = name;
	attribute->value = value;
	attribute->line = line;
	attribute->next = NULL;
	*place = attribute;
}

static int rvn_css_is_number(const char* word) {
	float number;
	return rvn_parse_float(word, &number);
}

/* border: 1px solid #fff; border: none */
static void rvn_css_border(rvn_css_reader_t* reader, rvn_xml_attribute_t** list, const char* const* words, int count, int root, int line) {
	int i;
	for (i = 0; i < count; i++) {
		rvn_color_t color;
		if (rvn_stricmp(words[i], "none") == 0) rvn_css_attribute(reader, list, "BorderWidth", "0", line);
		else if (rvn_stricmp(words[i], "solid") == 0) continue;
		else if (rvn_css_is_number(words[i])) rvn_css_attribute(reader, list, "BorderWidth", words[i], line);
		else if (rvn_parse_color(words[i], &color)) rvn_css_attribute(reader, list, root ? "Border" : "BorderColor", words[i], line);
		else rvn_css_problem(reader, line, "border: '%s' is neither a width, 'solid', 'none' nor a color", words[i]);
	}
}

/* box-shadow: 0 4px 12px #0008; the blur and the color are kept: Raven places the shadow itself. */
static void rvn_css_shadow(rvn_css_reader_t* reader, rvn_xml_attribute_t** list, const char* const* words, int count, int line) {
	const char* numbers[4];
	const char* color = NULL;
	int number_count = 0, i;
	if (count == 1 && rvn_stricmp(words[0], "none") == 0) {
		rvn_css_attribute(reader, list, "ShadowSize", "0", line);
		return;
	}
	for (i = 0; i < count; i++) {
		rvn_color_t ignored;
		if (rvn_css_is_number(words[i]) && number_count < 4) numbers[number_count++] = words[i];
		else if (rvn_parse_color(words[i], &ignored) && !color) color = words[i];
		else break;
	}
	if (i < count || number_count < 2) {
		rvn_css_problem(reader, line, "box-shadow: expected two offsets, a blur and a color (one shadow, not inset)%s", "");
		return;
	}
	rvn_css_attribute(reader, list, "ShadowSize", number_count > 2 ? numbers[2] : "0", line);
	if (color) rvn_css_attribute(reader, list, "ShadowColor", color, line);
}

/* A declaration of a rule, or of :root (`syntax` then receives the colors of code), as attributes. */
static void rvn_css_declare(rvn_css_reader_t* reader, const rvn_css_declaration_t* declaration, int root,
	rvn_xml_attribute_t** list, rvn_xml_attribute_t** syntax, rvn_text_t* scratch) {

	const char* words[RVN_CSS_MAX_WORDS];
	const char* name = declaration->name;
	const char* value;
	int line = declaration->line, count;
	size_t i;

	scratch->length = 0;
	if (scratch->data) scratch->data[0] = '\0';
	if (!rvn_css_expand(reader, declaration->value, strlen(declaration->value), line, 0, scratch)) return;
	/* "#fff !important" */
	if (scratch->length > 9 && rvn_stricmp(scratch->data + scratch->length - 9, "important") == 0) {
		size_t cut = scratch->length - 9;
		while (cut > 0 && scratch->data[cut - 1] == ' ') cut--;
		if (cut > 0 && scratch->data[cut - 1] == '!') {
			rvn_css_problem(reader, line, "!important is ignored (%s): give the rule a more precise selector", name);
			scratch->length = cut - 1;
			scratch->data[cut - 1] = '\0';
		}
	}
	count = scratch->data ? rvn_css_words(reader, scratch->data, rvn_stricmp(name, "opacity") == 0 || rvn_stricmp(name, "glow") == 0 ||
		rvn_strnicmp(name, "glass-", 6) == 0, words) : 0;
	if (count == 0) {
		rvn_css_problem(reader, line, "'%s' has no value", name);
		return;
	}
	if (count < 0) {
		rvn_css_problem(reader, line, "the value of '%s' has too many words", name);
		return;
	}
	if (rvn_stricmp(name, "border") == 0) {
		rvn_css_border(reader, list, words, count, root, line);
		return;
	}
	if (rvn_stricmp(name, "box-shadow") == 0 && !root) {
		rvn_css_shadow(reader, list, words, count, line);
		return;
	}
	value = rvn_css_join(reader, words, count);
	if (root) {
		if (rvn_stricmp(name, "color-scheme") == 0) {
			if (rvn_stricmp(value, "dark") == 0) rvn_css_attribute(reader, list, "Dark", "true", line);
			else if (rvn_stricmp(value, "light") == 0) rvn_css_attribute(reader, list, "Dark", "false", line);
			else rvn_css_problem(reader, line, "color-scheme: '%s' is neither dark nor light", value);
			return;
		}
		if (rvn_strnicmp(name, "syntax-", 7) == 0) {
			rvn_css_attribute(reader, syntax, rvn_css_camel(reader, name + 7), value, line);
			return;
		}
		if (rvn_stricmp(name, "look") == 0 || rvn_stricmp(name, "base") == 0 || rvn_stricmp(name, "motion") == 0) {
			/* raven-dark is RavenDark; a name in quotes is kept as it is */
			value = value[0] == '"' || value[0] == '\'' ? rvn_css_unquote(reader, value) : rvn_css_camel(reader, value);
		} else if (rvn_stricmp(name, "name") == 0 || rvn_stricmp(name, "font") == 0 || rvn_stricmp(name, "font-family") == 0 ||
			rvn_stricmp(name, "wallpaper") == 0) {
			value = rvn_css_unquote(reader, value);
		}
	}
	/* (short names of theme files for the size and the shape of a part, which say something else in CSS) */
	if (rvn_stricmp(name, "width") == 0 || rvn_stricmp(name, "style") == 0 || rvn_stricmp(name, "form") == 0) {
		rvn_css_problem(reader, line, "'%s' is not a property of a style sheet", name);
		return;
	}
	/* frosted-glass is FrostedGlass */
	if (rvn_stricmp(name, "material") == 0) value = rvn_css_camel(reader, value);
	for (i = 0; i < RVN_COUNT_OF(g_css_names); i++) {
		if (rvn_stricmp(g_css_names[i].css, name) != 0) continue;
		name = root ? g_css_names[i].root : g_css_names[i].rule;
		if (!name) {
			rvn_css_problem(reader, line, "'%s' is only read in :root", declaration->name);
			return;
		}
		rvn_css_attribute(reader, list, name, value, line);
		return;
	}
	rvn_css_attribute(reader, list, rvn_css_camel(reader, name), value, line);
}

/* ---------------------------------------------------------------------------
 *  Rules
 * ------------------------------------------------------------------------- */

/* The rules of a sheet as they were read: the variables they use may be given after them. */
typedef struct rvn_css_rule_t {
	const char* selectors;
	int line;
	rvn_css_declaration_t* declarations;
	struct rvn_css_rule_t* next;
} rvn_css_rule_t;

static int rvn_css_full(rvn_css_reader_t* reader, int full, const char* what) {
	if (full && !reader->full) {
		rvn_css_problem(reader, reader->line, "too many %s: the rest of the sheet is ignored", what);
		reader->full = R_TRUE;
	}
	return full;
}

/* The declarations of a block; the cursor is after its '{'. */
static rvn_css_declaration_t* rvn_css_read_block(rvn_css_reader_t* reader, int block_line, rvn_text_t* scratch) {
	rvn_css_declaration_t* first = NULL;
	rvn_css_declaration_t** last = &first;
	for (;;) {
		rvn_css_declaration_t* declaration;
		const char* start;
		const char* name;
		int line;
		rvn_css_skip_space(reader);
		if (reader->cursor >= reader->end) {
			rvn_css_problem(reader, block_line, "the block of this rule is not closed (})%s", "");
			return first;
		}
		if (*reader->cursor == '}') {
			reader->cursor++;
			return first;
		}
		if (*reader->cursor == ';') {
			reader->cursor++;
			continue;
		}
		line = reader->line;
		start = reader->cursor;
		while (reader->cursor < reader->end && rvn_css_ident(*reader->cursor)) reader->cursor++;
		name = rvn_arena_strndup(&reader->document->arena, start, (size_t)(reader->cursor - start));
		rvn_css_skip_space(reader);
		if (!name[0] || reader->cursor >= reader->end || *reader->cursor != ':') {
			/* not a declaration: what follows, up to its end, is left out */
			rvn_css_take_until(reader, ";{}", scratch);
			if (reader->cursor < reader->end && *reader->cursor == '{') {
				rvn_css_problem(reader, line, "a rule cannot be inside another one%s", "");
				rvn_css_skip_block(reader);
			} else {
				rvn_css_problem(reader, line, "expected 'property: value;'%s", "");
			}
			continue;
		}
		reader->cursor++;
		rvn_css_take_until(reader, ";{}", scratch);
		if (reader->cursor < reader->end && *reader->cursor == '{') {
			/* "a:hover { ... }" inside a block */
			rvn_css_problem(reader, line, "a rule cannot be inside another one%s", "");
			rvn_css_skip_block(reader);
			continue;
		}
		if (scratch->length > RVN_CSS_MAX_VALUE) {
			rvn_css_problem(reader, line, "the value of '%s' is too long", name);
			continue;
		}
		if (rvn_css_full(reader, reader->declaration_count >= RVN_CSS_MAX_DECLARATIONS, "declarations")) continue;
		reader->declaration_count++;
		declaration = (rvn_css_declaration_t*)rvn_arena_alloc(&reader->document->arena, sizeof(rvn_css_declaration_t));
		declaration->name = name;
		declaration->value = rvn_arena_strndup(&reader->document->arena, scratch->data ? scratch->data : "", scratch->length);
		declaration->line = line;
		declaration->next = NULL;
		*last = declaration;
		last = &declaration->next;
	}
}

/* @media, @import...: none is known; left out with its block. */
static void rvn_css_skip_at_rule(rvn_css_reader_t* reader, rvn_text_t* scratch) {
	int line = reader->line;
	char name[40];
	const char* start = ++reader->cursor;
	while (reader->cursor < reader->end && rvn_css_ident(*reader->cursor)) reader->cursor++;
	snprintf(name, sizeof(name), "%.*s", (int)rvn_minf((float)(reader->cursor - start), 32.0f), start);
	rvn_css_take_until(reader, ";{}", scratch);
	if (reader->cursor < reader->end) {
		if (*reader->cursor == '{') rvn_css_skip_block(reader);
		else reader->cursor++;
	}
	/* (the text is UTF-8 whatever it says) */
	if (rvn_stricmp(name, "charset") != 0) rvn_css_problem(reader, line, "@%s is not known: it is ignored", name);
}

/* The next selector of a list ("A, B"), as a text of the arena; NULL after the last one. */
static const char* rvn_css_next_selector(rvn_css_reader_t* reader, const char** list) {
	const char* start = *list;
	const char* walk;
	int depth = 0;
	size_t length;
	if (!start) return NULL;
	for (walk = start; *walk && !(*walk == ',' && depth == 0); walk++) {
		if (*walk == '(') depth++;
		else if (*walk == ')' && depth > 0) depth--;
	}
	*list = *walk ? walk + 1 : NULL;
	while (start < walk && *start == ' ') start++;
	length = (size_t)(walk - start);
	while (length > 0 && start[length - 1] == ' ') length--;
	return rvn_arena_strndup(&reader->document->arena, start, length);
}

static void rvn_css_read_rules(rvn_css_reader_t* reader, rvn_css_rule_t** rules, rvn_text_t* scratch) {
	rvn_css_rule_t** last = rules;
	while (!reader->full) {
		rvn_css_rule_t* rule;
		int line;
		rvn_css_skip_space(reader);
		if (reader->cursor >= reader->end) return;
		if (*reader->cursor == '@') {
			rvn_css_skip_at_rule(reader, scratch);
			continue;
		}
		line = reader->line;
		rvn_css_take_until(reader, ";{}", scratch);
		if (reader->cursor >= reader->end || *reader->cursor != '{') {
			rvn_css_problem(reader, line, "expected 'selector { ... }'%s", "");
			if (reader->cursor < reader->end) reader->cursor++;
			continue;
		}
		rule = (rvn_css_rule_t*)rvn_arena_alloc(&reader->document->arena, sizeof(rvn_css_rule_t));
		rule->selectors = rvn_arena_strndup(&reader->document->arena, scratch->data ? scratch->data : "", scratch->length);
		rule->line = line;
		rule->next = NULL;
		reader->cursor++;
		rule->declarations = rvn_css_read_block(reader, line, scratch);
		*last = rule;
		last = &rule->next;
	}
}

/* Keeps the custom properties ("--brand") of the :root blocks, the last one of a name first. */
static void rvn_css_collect_variables(rvn_css_reader_t* reader, const rvn_css_rule_t* rule) {
	const char* list = rule->selectors;
	const char* selector;
	rvn_css_declaration_t* declaration;
	rvn_css_declaration_t* next;
	int root = R_FALSE;
	while ((selector = rvn_css_next_selector(reader, &list)) != NULL) root |= rvn_stricmp(selector, ":root") == 0;
	for (declaration = rule->declarations; declaration; declaration = next) {
		rvn_css_declaration_t* variable;
		next = declaration->next;
		if (strncmp(declaration->name, "--", 2) != 0) continue;
		if (!root) {
			rvn_css_problem(reader, declaration->line, "'%s': variables are only read in :root", declaration->name);
			continue;
		}
		if (rvn_css_full(reader, reader->variable_count >= RVN_CSS_MAX_VARIABLES, "variables")) return;
		reader->variable_count++;
		variable = (rvn_css_declaration_t*)rvn_arena_alloc(&reader->document->arena, sizeof(rvn_css_declaration_t));
		*variable = *declaration;
		variable->next = reader->variables;
		reader->variables = variable;
	}
}

int rvn_css_parse(rvn_xml_document_t* document, const char* text, size_t size, rvn_css_problem_t problem, void* user) {
	rvn_css_reader_t reader;
	rvn_css_rule_t* rules = NULL;
	rvn_css_rule_t* rule;
	rvn_xml_attribute_t* syntax = NULL;
	rvn_text_t scratch;

	memset(document, 0, sizeof(*document));
	rvn_arena_init(&document->arena, 16384);
	memset(&scratch, 0, sizeof(scratch));
	memset(&reader, 0, sizeof(reader));
	reader.cursor = text;
	reader.end = text + size;
	reader.line = 1;
	reader.document = document;
	reader.problem = problem;
	reader.user = user;
	reader.work = 100000;
	document->error_line = 1;
	document->error_column = 1;
	if (size > RVN_CSS_MAX_SIZE) {
		snprintf(document->error, sizeof(document->error), "the style sheet is larger than %u bytes", RVN_CSS_MAX_SIZE);
		return R_FALSE;
	}
	if (size >= 3 && memcmp(text, "\xEF\xBB\xBF", 3) == 0) reader.cursor += 3;
	rvn_css_read_rules(&reader, &rules, &scratch);
	if (!rules) {
		snprintf(document->error, sizeof(document->error), "neither a <Theme> nor a style sheet: no rule was found");
		rvn_free(scratch.data);
		return R_FALSE;
	}
	for (rule = rules; rule; rule = rule->next) rvn_css_collect_variables(&reader, rule);

	document->root = rvn_css_node(&reader, "Theme", 1);
	for (rule = rules; rule; rule = rule->next) {
		const char* list = rule->selectors;
		const char* selector;
		rvn_xml_attribute_t* values = NULL;
		int read = R_FALSE, root_read = R_FALSE;
		while ((selector = rvn_css_next_selector(&reader, &list)) != NULL) {
			const rvn_css_declaration_t* declaration;
			int root = rvn_stricmp(selector, ":root") == 0;
			/* (the selectors of a list share their values: they are read once) */
			if (root ? !root_read : !read) {
				for (declaration = rule->declarations; declaration; declaration = declaration->next) {
					if (strncmp(declaration->name, "--", 2) == 0) continue;
					rvn_css_declare(&reader, declaration, root, root ? &document->root->attributes : &values, &syntax, &scratch);
				}
			}
			if (root) {
				root_read = R_TRUE;
				continue;
			}
			read = R_TRUE;
			/* nothing in it: nothing to match */
			if (!values && rule->declarations) continue;
			if (rvn_css_full(&reader, reader.rule_count >= RVN_CSS_MAX_RULES, "selectors")) break;
			reader.rule_count++;
			{
				rvn_xml_node_t* node = rvn_css_node(&reader, "Style", rule->line);
				rvn_css_attribute(&reader, &node->attributes, "Selector", selector, 0);
				node->attributes->next = values;
			}
		}
	}
	if (syntax) rvn_css_node(&reader, "Syntax", syntax->line)->attributes = syntax;
	rvn_free(scratch.data);
	return R_TRUE;
}

/* ---------------------------------------------------------------------------
 *  Selectors
 * ------------------------------------------------------------------------- */

void rvn_selector_free(rvn_style_rule_t* rule) {
	uint32_t i;
	for (i = 0; i < rule->above_count; i++) {
		rvn_free(rule->above[i].cls);
		rvn_free(rule->above[i].name);
	}
	rvn_free(rule->above);
	rvn_free(rule->cls);
	rvn_free(rule->name);
	rule->above = NULL;
	rule->above_count = 0;
	rule->cls = NULL;
	rule->name = NULL;
}

void rvn_selector_copy(rvn_style_rule_t* rule, const rvn_style_rule_t* source) {
	uint32_t i;
	rule->cls = rvn_strdup(source->cls);
	rule->name = rvn_strdup(source->name);
	rule->above = NULL;
	if (!source->above_count) return;
	rule->above = (rvn_style_step_t*)rvn_alloc(sizeof(rvn_style_step_t) * source->above_count);
	for (i = 0; i < source->above_count; i++) {
		rule->above[i] = source->above[i];
		rule->above[i].cls = rvn_strdup(source->above[i].cls);
		rule->above[i].name = rvn_strdup(source->above[i].name);
	}
}

typedef struct rvn_selector_reader_t {
	const char* cursor;
	char* error;
	size_t error_size;
} rvn_selector_reader_t;

static int rvn_selector_fail(rvn_selector_reader_t* reader, const char* format, const char* a) {
	snprintf(reader->error, reader->error_size, format, a);
	return R_FALSE;
}

/* A word at the cursor into `word`; R_FALSE when there is none, or when it is too long. */
static int rvn_selector_word(rvn_selector_reader_t* reader, char* word, size_t size) {
	size_t length = 0;
	while (rvn_css_ident(*reader->cursor)) {
		if (length + 1 >= size) return R_FALSE;
		word[length++] = *reader->cursor++;
	}
	word[length] = '\0';
	return length > 0;
}

/* ":hover", ":checked", "::part(knob)": only on the last element of a selector. */
static int rvn_selector_pseudo(rvn_selector_reader_t* reader, int* part, uint32_t* states) {
	char word[64];
	uint32_t state;
	int element = R_FALSE;
	reader->cursor++;
	if (*reader->cursor == ':') {
		element = R_TRUE;
		reader->cursor++;
	}
	if (!rvn_selector_word(reader, word, sizeof(word))) return rvn_selector_fail(reader, "expected a state after ':'%s", "");
	if (element) {
		char compact[64];
		size_t i, length = 0;
		if (rvn_stricmp(word, "part") != 0 || *reader->cursor != '(') return rvn_selector_fail(reader, "'::%s' is not known: ::part(name)", word);
		reader->cursor++;
		while (*reader->cursor == ' ') reader->cursor++;
		if (!rvn_selector_word(reader, word, sizeof(word))) return rvn_selector_fail(reader, "::part() has no name%s", "");
		while (*reader->cursor == ' ') reader->cursor++;
		if (*reader->cursor != ')') return rvn_selector_fail(reader, "::part(%s is not closed", word);
		reader->cursor++;
		if (*part != RVN_PART_BODY) return rvn_selector_fail(reader, "a selector has one ::part(), not '%s' too", word);
		/* scroll-thumb is ScrollThumb */
		for (i = 0; word[i]; i++) {
			if (word[i] != '-') compact[length++] = word[i];
		}
		compact[length] = '\0';
		if (!rvn_part_by_name(compact, part)) return rvn_selector_fail(reader, "no part is called '%s'", word);
		return R_TRUE;
	}
	if (*reader->cursor == '(') return rvn_selector_fail(reader, "':%s()' is not supported", word);
	if (rvn_stricmp(word, "active") == 0) *states |= RVN_STATE_PRESSED;
	else if (rvn_stricmp(word, "focus-visible") == 0) *states |= RVN_STATE_FOCUSED;
	else if (rvn_states_parse(word, &state, NULL, 0) && state) *states |= state;
	else return rvn_selector_fail(reader, "':%s' is not a state", word);
	return R_TRUE;
}

/* One element ("Button.big#save"), into the step `step`; the states and the part apart. */
static int rvn_selector_element(rvn_selector_reader_t* reader, rvn_style_step_t* step, int* part, uint32_t* states) {
	char word[128];
	const char* start = reader->cursor;
	if (*reader->cursor == '*') {
		reader->cursor++;
	} else if (rvn_css_ident(*reader->cursor)) {
		const rvn_widget_class_t* cls;
		if (!rvn_selector_word(reader, word, sizeof(word))) return rvn_selector_fail(reader, "a name is too long%s", "");
		cls = rvn_widget_class_by_name(word);
		if (!cls) return rvn_selector_fail(reader, "no widget is called '%s' (a class is written .name)", word);
		step->type = (int)cls->type;
	}
	for (;;) {
		char kind = *reader->cursor;
		if (kind == '.' || kind == '#') {
			reader->cursor++;
			if (!rvn_selector_word(reader, word, sizeof(word))) return rvn_selector_fail(reader, "expected a name after '%s'", kind == '.' ? "." : "#");
			if (kind == '#') {
				if (step->name) return rvn_selector_fail(reader, "a widget has one name: '#%s' is too many", word);
				step->name = rvn_strdup(word);
			} else {
				/* several classes: the widget has them all */
				rvn_text_t classes;
				memset(&classes, 0, sizeof(classes));
				if (step->cls) rvn_text_printf(&classes, "%s ", step->cls);
				rvn_text_add(&classes, word);
				rvn_free(step->cls);
				step->cls = classes.data;
			}
		} else if (kind == ':') {
			if (!rvn_selector_pseudo(reader, part, states)) return R_FALSE;
		} else {
			break;
		}
	}
	if (reader->cursor == start) {
		char found[2];
		found[0] = *reader->cursor;
		found[1] = '\0';
		if (!found[0]) return rvn_selector_fail(reader, "a selector is empty, or ends with '>' or ','%s", "");
		return rvn_selector_fail(reader, "'%s' is not supported in a selector", (unsigned char)found[0] < 0x80u ? found : "?");
	}
	return R_TRUE;
}

int rvn_selector_parse(const char* text, rvn_style_rule_t* rule, char* error, size_t error_size) {
	rvn_style_step_t steps[RVN_CSS_MAX_STEPS];
	rvn_selector_reader_t reader;
	uint32_t count = 0, states = 0, i;
	int part = RVN_PART_BODY, ok = R_TRUE, child = R_FALSE;
	memset(steps, 0, sizeof(steps));
	reader.cursor = text;
	reader.error = error;
	reader.error_size = error_size;
	error[0] = '\0';
	while (rvn_css_space(*reader.cursor) && *reader.cursor) reader.cursor++;
	for (;;) {
		if (count == RVN_CSS_MAX_STEPS) {
			ok = rvn_selector_fail(&reader, "a selector has too many elements%s", "");
			break;
		}
		/* (a state of an ancestor would have to be looked for at each frame) */
		if (part != RVN_PART_BODY || states) {
			ok = rvn_selector_fail(&reader, "a state or a part is only read on the last element%s", "");
			break;
		}
		steps[count].child = child;
		if (!rvn_selector_element(&reader, &steps[count++], &part, &states)) {
			ok = R_FALSE;
			break;
		}
		child = R_FALSE;
		while (rvn_css_space(*reader.cursor) && *reader.cursor) reader.cursor++;
		if (!*reader.cursor) break;
		if (*reader.cursor == '>') {
			child = R_TRUE;
			reader.cursor++;
			while (rvn_css_space(*reader.cursor) && *reader.cursor) reader.cursor++;
		}
	}
	if (!ok) {
		for (i = 0; i < count; i++) {
			rvn_free(steps[i].cls);
			rvn_free(steps[i].name);
		}
		return R_FALSE;
	}
	/* the last element is the widget itself; the ones above it are kept from the nearest */
	rule->type = steps[count - 1].type;
	rule->cls = steps[count - 1].cls;
	rule->name = steps[count - 1].name;
	rule->part = part;
	rule->states = states;
	rule->selector = R_TRUE;
	rule->above_count = count - 1;
	rule->above = NULL;
	if (count > 1) {
		rule->above = (rvn_style_step_t*)rvn_alloc(sizeof(rvn_style_step_t) * (count - 1));
		for (i = 0; i + 1 < count; i++) {
			rule->above[i] = steps[count - 2 - i];
			/* how it is tied to the element under it, which is what was read there */
			rule->above[i].child = steps[count - 1 - i].child;
		}
	}
	return R_TRUE;
}

static void rvn_selector_write_element(int type, const char* classes, const char* name, rvn_text_t* out) {
	const rvn_widget_class_t* cls = type ? rvn_widget_class_by_type((RWidgetType)type) : NULL;
	if (cls) rvn_text_add(out, cls->name);
	else if (!classes && !name) rvn_text_add(out, "*");
	while (classes && *classes) {
		size_t length = strcspn(classes, " ");
		if (length) {
			rvn_text_add(out, ".");
			rvn_text_append(out, classes, length);
		}
		classes += length;
		while (*classes == ' ') classes++;
	}
	if (name) rvn_text_printf(out, "#%s", name);
}

void rvn_selector_write(const rvn_style_rule_t* rule, rvn_text_t* out) {
	uint32_t i, state;
	for (i = rule->above_count; i > 0; i--) {
		const rvn_style_step_t* step = &rule->above[i - 1];
		rvn_selector_write_element(step->type, step->cls, step->name, out);
		rvn_text_add(out, step->child ? " > " : " ");
	}
	rvn_selector_write_element(rule->type, rule->cls, rule->name, out);
	for (state = 1; state && state <= rule->states; state <<= 1) {
		if (!(rule->states & state)) continue;
		rvn_text_add(out, ":");
		rvn_states_write(state, out);
	}
	if (rule->part) rvn_text_printf(out, "::part(%s)", rvn_part_name(rule->part));
}
