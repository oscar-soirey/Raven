/**
 * Raven - widgets/markdown.c
 * Formatted text: reads Markdown, lays it out on a width and paints it. Used
 * by the labels that have Markdown turned on.
 *
 * What is understood:
 *   blocks   paragraphs, # titles (1 to 6), lists (-, *, +, 1.) and lists in
 *            lists, task lists (- [ ] and - [x]), > quotes, ``` code ``` with
 *            the colors of its language, --- rules, | tables | with the
 *            alignment of their columns, images alone on their line, and
 *            ```mermaid blocks drawn as diagrams (core/mermaid.c; turned off
 *            with Rlabel_set_mermaid, they are code again)
 *   inline   **strong**, *emphasis*, ***both***, `code`, ~~struck~~,
 *            <u>underlined</u>,
 *            [links](url), <url>, bare http(s) addresses, \escapes, two
 *            spaces or a backslash at the end of a line for a line break,
 *            the usual &entities;
 *
 * Three steps, each kept by the next: the text is parsed once into blocks
 * and spans; the blocks are laid out when the width changes, into runs of
 * text and boxes placed in the label; painting draws those.
 */

#include "common.h"
#include "../render/renderer.h"
#include "../core/mermaid.h"

/* (the flags of the spans, RVN_MD_BOLD..., are in common.h: the rich text editor reads them too) */

typedef enum rvn_md_block_type_t {
	RVN_MD_PARAGRAPH,
	RVN_MD_HEADING,
	RVN_MD_CODE_BLOCK,
	RVN_MD_RULE,
	RVN_MD_TABLE,
	RVN_MD_IMAGE
} rvn_md_block_type_t;

enum { RVN_MD_NO_MARKER, RVN_MD_BULLET, RVN_MD_NUMBER, RVN_MD_TASK, RVN_MD_TASK_DONE };

/** A piece of text with one look. `start` and `length` are in rvn_md_t::text. */
typedef struct rvn_md_span_t {
	uint32_t start;
	uint32_t length;
	uint16_t flags;
	/** Index in rvn_md_t::links, or -1. */
	int16_t link;
} rvn_md_span_t;

typedef struct rvn_md_block_t {
	uint8_t type;
	/** Title: 1 to 6. */
	uint8_t level;
	/** How many quotes it is in. */
	uint8_t quote;
	/** How many lists it is in. */
	uint8_t list;
	/** What is drawn before it when it starts a list item. */
	uint8_t marker;
	int number;
	/** Text of a paragraph or of a title; alternative text of an image. */
	uint32_t first_span;
	uint32_t span_count;
	/** Code: its lines, in rvn_md_t::text, and the name of its language (0 length = none). */
	uint32_t code_start, code_length;
	uint32_t language_start, language_length;
	/** Table: its cells, row after row, in rvn_md_t::cells; the first row is the header. */
	uint32_t first_cell;
	uint16_t columns;
	uint32_t rows;
	/** Image: its address, in rvn_md_t::links. */
	int16_t link;
	/** Code in Mermaid: its diagram in rvn_md_t::diagrams, or -1. */
	int diagram;
	/** Fenced code block: its horizontal scroll state in rvn_md_t::code_views, or -1. */
	int code_view;
} rvn_md_block_t;

/** Horizontal scroll state and layout geometry for one fenced code block. */
typedef struct rvn_md_code_view_t {
	uint32_t block;
	rvn_scrollbar_t hbar;
	/** Drawn horizontal scroll offset from the last paint (whole pixels). */
	float drawn_scroll;
	/** Outer code box, text clip rect, and horizontal scrollbar track in md coordinates. */
	rvn_rect_t box;
	rvn_rect_t clip;
	rvn_rect_t track;
} rvn_md_code_view_t;

/** A diagram of a ```mermaid block, read once, laid out again when the font changes. */
typedef struct rvn_md_diagram_t {
	rvn_mm_t* mm;
	Rid font, bold;
	float size;
	uint32_t generation;
} rvn_md_diagram_t;

typedef struct rvn_md_cell_t {
	uint32_t first_span;
	uint32_t span_count;
	/** 0 left, 1 center, 2 right. */
	uint8_t align;
} rvn_md_cell_t;

enum {
	RVN_MD_COLOR_TEXT,
	RVN_MD_COLOR_LINK,
	RVN_MD_COLOR_QUOTE,
	/** A kind of token of the code: RVN_MD_COLOR_TOKEN + rvn_token_t. */
	RVN_MD_COLOR_TOKEN
};

/** Text placed by the layout: a part of a line with one font. */
typedef struct rvn_md_run_t {
	float x, y, w;
	/** The line it is on: where a click is on it. */
	float line_y, line_h;
	uint32_t start, length;
	Rid font;
	float size;
	uint8_t color;
	uint8_t flags;
	int16_t link;
	/** Code block view in rvn_md_t::code_views (for horizontal scroll and clipping), or -1. */
	int32_t code_view;
} rvn_md_run_t;

enum {
	RVN_MD_BOX_CODE,
	RVN_MD_BOX_INLINE_CODE,
	RVN_MD_BOX_QUOTE,
	RVN_MD_BOX_RULE,
	RVN_MD_BOX_BULLET,
	RVN_MD_BOX_TASK,
	RVN_MD_BOX_TASK_DONE,
	RVN_MD_BOX_TABLE_HEADER,
	RVN_MD_BOX_TABLE_LINE,
	RVN_MD_BOX_IMAGE,
	/** A diagram: its index in rvn_md_t::diagrams in `texture`, drawn at the scale of the box. */
	RVN_MD_BOX_DIAGRAM
};

typedef struct rvn_md_box_t {
	float x, y, w, h;
	uint8_t kind;
	Rid texture;
} rvn_md_box_t;

struct rvn_md_t {
	/** Every character shown, escapes resolved. Spans and runs point into it. */
	rvn_text_t text;
	/** Its length after parsing: the layout adds the numbers of the lists after it. */
	size_t parsed_length;
	rvn_md_span_t* spans;
	uint32_t span_count, span_cap;
	rvn_md_block_t* blocks;
	uint32_t block_count, block_cap;
	rvn_md_cell_t* cells;
	uint32_t cell_count, cell_cap;
	char** links;
	uint32_t link_count, link_cap;
	rvn_md_diagram_t* diagrams;
	uint32_t diagram_count, diagram_cap;
	rvn_md_code_view_t* code_views;
	uint32_t code_view_count, code_view_cap;
	/** The ```mermaid blocks are drawn as diagrams (Rlabel_set_mermaid). */
	int mermaid;
	/** Fenced code blocks show a copy button (Rlabel_set_code_copy). */
	int code_copy;

	/* layout */
	rvn_md_run_t* runs;
	uint32_t run_count, run_cap;
	rvn_md_box_t* boxes;
	uint32_t box_count, box_cap;
	float laid_width;
	float laid_size;
	Rid laid_font;
	uint32_t laid_generation;
	int laid;
	rvn_vec2_t size;
};

/* ---------------------------------------------------------------------------
 *  Parsing: inline
 * ------------------------------------------------------------------------- */

typedef struct rvn_md_inline_t {
	rvn_md_t* md;
	uint32_t flags;
	int link;
	/** Start, in md->text, of the span being filled. */
	uint32_t span_start;
	/** Nothing was written on the line yet: white space does not start it. */
	int fresh;
} rvn_md_inline_t;

static int rvn_md_add_link(rvn_md_t* md, const char* url, size_t length) {
	if (md->link_count >= 32000u) return -1;
	RVN_ARRAY_RESERVE(md->links, md->link_cap, md->link_count + 1);
	md->links[md->link_count] = rvn_strndup(url, length);
	return (int)md->link_count++;
}

/* Closes the span being filled, if it holds anything. */
static void rvn_md_flush(rvn_md_inline_t* in, uint32_t extra_flags) {
	rvn_md_t* md = in->md;
	uint32_t end = (uint32_t)md->text.length;
	if (end > in->span_start || (extra_flags & RVN_MD_BREAK)) {
		rvn_md_span_t* span;
		RVN_ARRAY_RESERVE(md->spans, md->span_cap, md->span_count + 1);
		span = &md->spans[md->span_count++];
		span->start = in->span_start;
		span->length = end - in->span_start;
		span->flags = (uint16_t)(in->flags | extra_flags);
		span->link = (int16_t)in->link;
	}
	in->span_start = end;
}

static void rvn_md_put(rvn_md_inline_t* in, const char* bytes, size_t length) {
	rvn_text_append(&in->md->text, bytes, length);
	if (length) in->fresh = R_FALSE;
}

static int rvn_md_is_space(char c) {
	return c == ' ' || c == '\t' || c == '\n' || c == '\r';
}

static int rvn_md_is_punct(char c) {
	return (c >= '!' && c <= '/') || (c >= ':' && c <= '@') || (c >= '[' && c <= '`') || (c >= '{' && c <= '~');
}

static int rvn_md_is_word(char c) {
	return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || ((unsigned char)c & 0x80u);
}

/*
 * The places, in the text of one rvn_md_inline, from where the search for a
 * closer is known to find none: one bit per byte for each kind of mark (*, **,
 * _, __, ~~). Without them, marks that close nothing ("*a *a *a ...") would
 * each search to the end of the text.
 */
typedef struct rvn_md_closers_t {
	const char* start;
	size_t length;
	uint8_t* none[5];
} rvn_md_closers_t;

/* One step of the search for a closer: where it goes on from `p`. */
static const char* rvn_md_closer_step(const char* p, const char* end, char mark) {
	if (*p == '\\' && p + 1 < end) return p + 2;
	if (*p == '`') {
		/* marks inside code do not count */
		const char* close;
		int ticks = 0;
		while (p + ticks < end && p[ticks] == '`') ticks++;
		close = p + ticks;
		while (close < end) {
			int run = 0;
			while (close + run < end && close[run] == '`') run++;
			if (run == ticks) break;
			close += run ? run : 1;
		}
		return close < end ? close + ticks : p + ticks;
	}
	if (*p == mark) {
		while (p < end && *p == mark) p++;
		return p;
	}
	return p + 1;
}

/*
 * Is there, after `from`, the same run of `count` marks that could close what one opens here?
 * The search only depends on where it is: once it reaches a place from where an
 * earlier one found nothing, it finds nothing either.
 */
static int rvn_md_has_closer(rvn_md_closers_t* closers, const char* from, const char* end, char mark, int count) {
	int kind = (mark == '*' ? 0 : mark == '_' ? 2 : 4) + (count >= 2 && mark != '~' ? 1 : 0);
	uint8_t* none = closers->none[kind];
	const char* p;
	for (p = from; p < end; p = rvn_md_closer_step(p, end, mark)) {
		size_t at = (size_t)(p - closers->start);
		if (p > from && none && (none[at >> 3] & (1u << (at & 7u)))) break;
		if (*p == mark && p > from && !rvn_md_is_space(p[-1])) {
			int run = 0;
			while (p + run < end && p[run] == mark) run++;
			if (run >= count) return R_TRUE;
		}
	}
	/* none: the places this search went through are remembered */
	if (!none) none = closers->none[kind] = (uint8_t*)rvn_calloc(closers->length / 8 + 1);
	for (p = from; p < end; p = rvn_md_closer_step(p, end, mark)) {
		size_t at = (size_t)(p - closers->start);
		if (p > from) {
			if (none[at >> 3] & (1u << (at & 7u))) break;
			none[at >> 3] |= (uint8_t)(1u << (at & 7u));
		}
	}
	return R_FALSE;
}

static const struct { const char* name; const char* text; } g_md_entities[] = {
	{ "amp", "&" }, { "lt", "<" }, { "gt", ">" }, { "quot", "\"" }, { "apos", "'" }, { "nbsp", "\xC2\xA0" },
	{ "copy", "\xC2\xA9" }, { "reg", "\xC2\xAE" }, { "hellip", "\xE2\x80\xA6" }, { "mdash", "\xE2\x80\x94" },
	{ "ndash", "\xE2\x80\x93" }, { "rarr", "\xE2\x86\x92" }, { "larr", "\xE2\x86\x90" }, { "times", "\xC3\x97" }
};

/* An entity at `p` ("&amp;"): writes what it stands for and returns its length, or 0. */
static size_t rvn_md_entity(rvn_md_inline_t* in, const char* p, const char* end) {
	const char* semi = p + 1;
	size_t i, length;
	while (semi < end && semi - p < 10 && *semi != ';' && !rvn_md_is_space(*semi)) semi++;
	if (semi >= end || *semi != ';') return 0;
	length = (size_t)(semi - p - 1);
	if (length >= 2 && p[1] == '#') {
		uint32_t code = 0;
		char utf8[4];
		const char* digit = p + 2;
		int hex = *digit == 'x' || *digit == 'X';
		if (hex) digit++;
		if (digit == semi) return 0;
		for (; digit < semi; digit++) {
			char c = *digit;
			if (c >= '0' && c <= '9') code = code * (hex ? 16u : 10u) + (uint32_t)(c - '0');
			else if (hex && c >= 'a' && c <= 'f') code = code * 16u + (uint32_t)(c - 'a' + 10);
			else if (hex && c >= 'A' && c <= 'F') code = code * 16u + (uint32_t)(c - 'A' + 10);
			else return 0;
		}
		if (code == 0 || code > 0x10FFFFu) return 0;
		rvn_md_put(in, utf8, (size_t)rvn_utf8_encode(code, utf8));
		return (size_t)(semi - p) + 1;
	}
	for (i = 0; i < RVN_COUNT_OF(g_md_entities); i++) {
		if (strlen(g_md_entities[i].name) == length && memcmp(g_md_entities[i].name, p + 1, length) == 0) {
			rvn_md_put(in, g_md_entities[i].text, strlen(g_md_entities[i].text));
			return length + 2;
		}
	}
	return 0;
}

/* The end of an address that starts at `p` (http://...), without the punctuation that ends a sentence. */
static const char* rvn_md_url_end(const char* p, const char* end) {
	const char* stop = p;
	while (stop < end && !rvn_md_is_space(*stop) && *stop != '<' && *stop != '>' && *stop != '"') stop++;
	while (stop > p && (stop[-1] == '.' || stop[-1] == ',' || stop[-1] == ';' || stop[-1] == ':' || stop[-1] == '!' ||
		stop[-1] == '?' || stop[-1] == ')' || stop[-1] == '\'' || stop[-1] == '*' || stop[-1] == '_')) stop--;
	return stop;
}

static void rvn_md_inline(rvn_md_inline_t* in, const char* p, const char* end, int depth);

/*
 * "[text](url)" or "![alt](url)" at `p` (on the '['). Returns where it ends,
 * or NULL when it is not one. `text_end` is the ']' and `url`, `url_length`
 * the address.
 */
static const char* rvn_md_link_parts(const char* p, const char* end, const char** text_end, const char** url, size_t* url_length) {
	const char* close = p + 1;
	const char* q;
	int nest = 1;
	while (close < end) {
		if (*close == '\\' && close + 1 < end) {
			close += 2;
			continue;
		}
		if (*close == '[') nest++;
		else if (*close == ']' && --nest == 0) break;
		close++;
	}
	if (close >= end || close + 1 >= end || close[1] != '(') return NULL;
	q = close + 2;
	while (q < end && (*q == ' ' || *q == '\n')) q++;
	*url = q;
	if (q < end && *q == '<') {
		*url = ++q;
		while (q < end && *q != '>' && *q != '\n') q++;
		if (q >= end || *q != '>') return NULL;
		*url_length = (size_t)(q - *url);
		q++;
	} else {
		int parens = 0;
		while (q < end && !rvn_md_is_space(*q)) {
			if (*q == '(') parens++;
			else if (*q == ')' && parens-- == 0) break;
			q++;
		}
		*url_length = (size_t)(q - *url);
	}
	/* an optional title, ignored: ("title") */
	while (q < end && (*q == ' ' || *q == '\n')) q++;
	if (q < end && (*q == '"' || *q == '\'')) {
		char quote = *q++;
		while (q < end && *q != quote) q++;
		if (q < end) q++;
		while (q < end && (*q == ' ' || *q == '\n')) q++;
	}
	if (q >= end || *q != ')') return NULL;
	*text_end = close;
	return q + 1;
}

/* Reads inline text into spans, with the looks that are on when it starts. */
static void rvn_md_inline(rvn_md_inline_t* in, const char* p, const char* end, int depth) {
	const char* start = p;
	int space_pending = R_FALSE;
	rvn_md_closers_t closers;
	size_t k;

	memset(&closers, 0, sizeof(closers));
	closers.start = p;
	closers.length = (size_t)(end - p);

	while (p < end) {
		char c = *p;
		char previous = p > start ? p[-1] : ' ';

		/* white space, new lines included, is one space; a line that ends with two spaces or a backslash is a line break */
		if (rvn_md_is_space(c)) {
			const char* q = p;
			int newline = R_FALSE, spaces = 0;
			while (q < end && rvn_md_is_space(*q)) {
				if (*q == '\n') {
					if (!newline && spaces >= 2) {
						rvn_md_flush(in, RVN_MD_BREAK);
						in->fresh = R_TRUE;
					}
					newline = R_TRUE;
				} else if (!newline) {
					spaces++;
				}
				q++;
			}
			space_pending = !in->fresh;
			p = q;
			continue;
		}
		if (space_pending) {
			rvn_md_put(in, " ", 1);
			space_pending = R_FALSE;
		}

		if (c == '\\' && p + 1 < end) {
			if (p[1] == '\n') {
				rvn_md_flush(in, RVN_MD_BREAK);
				in->fresh = R_TRUE;
				p += 2;
				continue;
			}
			if (rvn_md_is_punct(p[1])) {
				rvn_md_put(in, p + 1, 1);
				p += 2;
				continue;
			}
		}

		if (c == '`') {
			const char* close;
			const char* content;
			int ticks = 0;
			while (p + ticks < end && p[ticks] == '`') ticks++;
			content = p + ticks;
			close = content;
			while (close < end) {
				int run = 0;
				while (close + run < end && close[run] == '`') run++;
				if (run == ticks) break;
				close += run ? run : 1;
			}
			if (close < end) {
				const char* q;
				size_t length = (size_t)(close - content);
				/* one space of padding on each side is not part of the code */
				if (length >= 2 && content[0] == ' ' && content[length - 1] == ' ') {
					content++;
					length -= 2;
				}
				rvn_md_flush(in, 0);
				in->flags |= RVN_MD_CODE;
				for (q = content; q < content + length; q++) rvn_md_put(in, *q == '\n' ? " " : q, 1);
				rvn_md_flush(in, 0);
				in->flags &= ~RVN_MD_CODE;
				p = close + ticks;
				continue;
			}
		}

		if (c == '*' || c == '_' || c == '~') {
			int run = 0, used = 0;
			char next;
			while (p + run < end && p[run] == c) run++;
			next = p + run < end ? p[run] : ' ';
			while (used < run) {
				int left = run - used;
				int count = c == '~' ? 2 : (left >= 2 ? 2 : 1);
				uint32_t flag = c == '~' ? RVN_MD_STRIKE : (count == 2 ? RVN_MD_BOLD : RVN_MD_ITALIC);
				int inside_word = c == '_' && rvn_md_is_word(previous) && rvn_md_is_word(next);
				if (left < count) break;
				if (in->flags & flag) {
					/* closes: what is before must be text */
					if (rvn_md_is_space(previous) || inside_word) break;
					rvn_md_flush(in, 0);
					in->flags &= ~flag;
				} else {
					if (rvn_md_is_space(next) || inside_word || !rvn_md_has_closer(&closers, p + run, end, c, count)) break;
					rvn_md_flush(in, 0);
					in->flags |= flag;
				}
				used += count;
			}
			/* marks that neither open nor close anything are text */
			if (used < run) rvn_md_put(in, p + used, (size_t)(run - used));
			p += run;
			continue;
		}

		if ((c == '[' || (c == '!' && p + 1 < end && p[1] == '[')) && depth < 4) {
			const char* open = c == '!' ? p + 1 : p;
			const char* text_end = NULL;
			const char* url = NULL;
			size_t url_length = 0;
			const char* after = rvn_md_link_parts(open, end, &text_end, &url, &url_length);
			if (after) {
				int outer = in->link;
				rvn_md_flush(in, 0);
				in->link = rvn_md_add_link(in->md, url, url_length);
				/* (an image inside a line of text is shown by its alternative text) */
				rvn_md_inline(in, open + 1, text_end, depth + 1);
				rvn_md_flush(in, 0);
				in->link = outer;
				p = after;
				continue;
			}
		}

		if (c == '<') {
			const char* close = p + 1;
			/* <u>underlined</u>: the one tag of HTML read in a line (Markdown has no underline) */
			if (end - p >= 3 && (p[1] == 'u' || p[1] == 'U') && p[2] == '>') {
				rvn_md_flush(in, 0);
				in->flags |= RVN_MD_UNDERLINE;
				p += 3;
				continue;
			}
			if (end - p >= 4 && p[1] == '/' && (p[2] == 'u' || p[2] == 'U') && p[3] == '>') {
				rvn_md_flush(in, 0);
				in->flags &= ~RVN_MD_UNDERLINE;
				p += 4;
				continue;
			}
			while (close < end && *close != '>' && !rvn_md_is_space(*close)) close++;
			if (close < end && *close == '>' && close - p > 4 && (memchr(p + 1, ':', (size_t)(close - p - 1)) || memchr(p + 1, '@', (size_t)(close - p - 1)))) {
				int outer = in->link;
				rvn_md_flush(in, 0);
				in->link = rvn_md_add_link(in->md, p + 1, (size_t)(close - p - 1));
				rvn_md_put(in, p + 1, (size_t)(close - p - 1));
				rvn_md_flush(in, 0);
				in->link = outer;
				p = close + 1;
				continue;
			}
		}

		if (c == 'h' && in->link < 0 && !rvn_md_is_word(previous) && end - p > 8 &&
			(memcmp(p, "http://", 7) == 0 || memcmp(p, "https://", 8) == 0)) {
			const char* stop = rvn_md_url_end(p, end);
			if (stop - p > 8) {
				rvn_md_flush(in, 0);
				in->link = rvn_md_add_link(in->md, p, (size_t)(stop - p));
				rvn_md_put(in, p, (size_t)(stop - p));
				rvn_md_flush(in, 0);
				in->link = -1;
				p = stop;
				continue;
			}
		}

		if (c == '&') {
			size_t used = rvn_md_entity(in, p, end);
			if (used) {
				p += used;
				continue;
			}
		}

		rvn_md_put(in, p, 1);
		p++;
	}
	for (k = 0; k < RVN_COUNT_OF(closers.none); k++) rvn_free(closers.none[k]);
}

/* Reads the inline text of a block; returns its first span and their number. */
static void rvn_md_read_inline(rvn_md_t* md, const char* text, size_t length, uint32_t* first, uint32_t* count) {
	rvn_md_inline_t in;
	in.md = md;
	in.flags = 0;
	in.link = -1;
	in.fresh = R_TRUE;
	in.span_start = (uint32_t)md->text.length;
	*first = md->span_count;
	rvn_md_inline(&in, text, text + length, 0);
	rvn_md_flush(&in, 0);
	*count = md->span_count - *first;
}

/* ---------------------------------------------------------------------------
 *  Parsing: blocks
 * ------------------------------------------------------------------------- */

typedef struct rvn_md_parser_t {
	rvn_md_t* md;
	/** Lines of the paragraph being read, joined by '\n'. */
	rvn_text_t paragraph;
	int paragraph_open;
	uint8_t quote;
	uint8_t list;
	uint8_t marker;
	int number;
	uint8_t heading;
	/** The lists that are open: the indentation of their markers. */
	int indents[8];
	int depth;
} rvn_md_parser_t;

static rvn_md_block_t* rvn_md_add_block(rvn_md_t* md, int type) {
	rvn_md_block_t* block;
	RVN_ARRAY_RESERVE(md->blocks, md->block_cap, md->block_count + 1);
	block = &md->blocks[md->block_count++];
	memset(block, 0, sizeof(*block));
	block->type = (uint8_t)type;
	block->link = -1;
	block->diagram = -1;
	block->code_view = -1;
	return block;
}

/* Is the paragraph nothing but an image? Gives its parts. */
static int rvn_md_lone_image(const char* text, size_t length, const char** alt, size_t* alt_length, const char** url, size_t* url_length) {
	const char* end = text + length;
	const char* text_end = NULL;
	const char* after;
	while (text < end && rvn_md_is_space(*text)) text++;
	while (end > text && rvn_md_is_space(end[-1])) end--;
	if (end - text < 5 || text[0] != '!' || text[1] != '[') return R_FALSE;
	after = rvn_md_link_parts(text + 1, end, &text_end, url, url_length);
	if (!after || after != end) return R_FALSE;
	*alt = text + 2;
	*alt_length = (size_t)(text_end - text - 2);
	return R_TRUE;
}

static void rvn_md_end_paragraph(rvn_md_parser_t* parser) {
	rvn_md_t* md = parser->md;
	rvn_md_block_t* block;
	const char* alt;
	const char* url;
	size_t alt_length, url_length;
	if (!parser->paragraph_open) return;
	parser->paragraph_open = R_FALSE;

	if (!parser->heading && rvn_md_lone_image(parser->paragraph.data, parser->paragraph.length, &alt, &alt_length, &url, &url_length)) {
		int link = rvn_md_add_link(md, url, url_length);
		block = rvn_md_add_block(md, RVN_MD_IMAGE);
		block->link = (int16_t)link;
		rvn_md_read_inline(md, alt, alt_length, &block->first_span, &block->span_count);
	} else {
		block = rvn_md_add_block(md, parser->heading ? RVN_MD_HEADING : RVN_MD_PARAGRAPH);
		block->level = parser->heading;
		rvn_md_read_inline(md, parser->paragraph.data ? parser->paragraph.data : "", parser->paragraph.length, &block->first_span, &block->span_count);
	}
	block->quote = parser->quote;
	block->list = parser->list;
	block->marker = parser->marker;
	block->number = parser->number;
	parser->marker = RVN_MD_NO_MARKER;
	parser->heading = 0;
	parser->paragraph.length = 0;
	if (parser->paragraph.data) parser->paragraph.data[0] = '\0';
}

static void rvn_md_paragraph_line(rvn_md_parser_t* parser, const char* line, size_t length) {
	if (parser->paragraph_open) rvn_text_append(&parser->paragraph, "\n", 1);
	rvn_text_append(&parser->paragraph, line, length);
	parser->paragraph_open = R_TRUE;
}

/* "---", "***", "___", with or without spaces: a rule. */
static int rvn_md_is_rule(const char* line, size_t length) {
	char mark = 0;
	int count = 0;
	size_t i;
	for (i = 0; i < length; i++) {
		char c = line[i];
		if (c == ' ' || c == '\t') continue;
		if (c != '-' && c != '*' && c != '_') return R_FALSE;
		if (mark && c != mark) return R_FALSE;
		mark = c;
		count++;
	}
	return count >= 3;
}

/* "|---|:-:|--:|": the line under the header of a table. Counts its columns. */
static int rvn_md_is_table_rule(const char* line, size_t length, int* columns) {
	size_t i = 0;
	int count = 0, dashes = 0, any_pipe = R_FALSE;
	while (i < length && (line[i] == ' ' || line[i] == '\t')) i++;
	if (i < length && line[i] == '|') {
		any_pipe = R_TRUE;
		i++;
	}
	for (;;) {
		dashes = 0;
		while (i < length && (line[i] == ' ' || line[i] == '\t')) i++;
		if (i < length && line[i] == ':') i++;
		while (i < length && line[i] == '-') {
			dashes++;
			i++;
		}
		if (i < length && line[i] == ':') i++;
		while (i < length && (line[i] == ' ' || line[i] == '\t')) i++;
		if (dashes == 0) break;
		count++;
		if (i < length && line[i] == '|') {
			any_pipe = R_TRUE;
			i++;
			continue;
		}
		break;
	}
	while (i < length && (line[i] == ' ' || line[i] == '\t')) i++;
	if (i != length || count == 0 || !any_pipe) return R_FALSE;
	*columns = count;
	return R_TRUE;
}

/* Cuts a row of a table into cells; calls back for each, at most `max`. Returns their number. */
static int rvn_md_split_row(const char* line, size_t length, const char** starts, size_t* lengths, int max) {
	size_t i = 0, cell_start;
	int count = 0;
	while (i < length && (line[i] == ' ' || line[i] == '\t')) i++;
	if (i < length && line[i] == '|') i++;
	cell_start = i;
	for (; i <= length; i++) {
		int at_end = i == length;
		if (!at_end && line[i] == '\\' && i + 1 < length) {
			i++;
			continue;
		}
		if (at_end || line[i] == '|') {
			size_t a = cell_start, b = i;
			while (a < b && (line[a] == ' ' || line[a] == '\t')) a++;
			while (b > a && (line[b - 1] == ' ' || line[b - 1] == '\t')) b--;
			/* (the pipe that closes the row is not followed by a cell) */
			if (at_end && a == b && count > 0) break;
			if (count < max) {
				starts[count] = line + a;
				lengths[count] = b - a;
			}
			count++;
			cell_start = i + 1;
		}
	}
	return count;
}

static void rvn_md_cell_align(const char* rule, size_t length, int column, uint8_t* align) {
	const char* starts[64];
	size_t lengths[64];
	int count = rvn_md_split_row(rule, length, starts, lengths, 64);
	*align = 0;
	if (column < count && column < 64 && lengths[column] > 0) {
		int left = starts[column][0] == ':', right = starts[column][lengths[column] - 1] == ':';
		*align = (uint8_t)(left && right ? 1 : (right ? 2 : 0));
	}
}

#define RVN_MD_MAX_COLUMNS 32

/*
 * Text written inside an XML element is indented with the element. Returns
 * the text without the indentation its lines share (tabs count as one), to
 * release with rvn_free; NULL when there is none to remove.
 */
static char* rvn_md_dedent(const char* source) {
	const char* p = source;
	size_t common = (size_t)-1;
	rvn_text_t out;
	while (*p) {
		const char* line_end = strchr(p, '\n');
		size_t indent = 0;
		if (!line_end) line_end = p + strlen(p);
		while (p + indent < line_end && (p[indent] == ' ' || p[indent] == '\t')) indent++;
		/* (blank lines say nothing about the indentation; neither does the first line, which follows the tag) */
		if (p + indent < line_end && p != source && indent < common) common = indent;
		p = *line_end ? line_end + 1 : line_end;
	}
	if (common == (size_t)-1 || common == 0) return NULL;
	memset(&out, 0, sizeof(out));
	p = source;
	while (*p) {
		const char* line_end = strchr(p, '\n');
		size_t indent = 0;
		if (!line_end) line_end = p + strlen(p);
		while (indent < common && p + indent < line_end && (p[indent] == ' ' || p[indent] == '\t')) indent++;
		rvn_text_append(&out, p + indent, (size_t)(line_end - p - indent));
		if (*line_end) rvn_text_append(&out, "\n", 1);
		p = *line_end ? line_end + 1 : line_end;
	}
	return out.data;
}

rvn_md_t* rvn_md_parse(const char* source) {
	rvn_md_t* md = (rvn_md_t*)rvn_calloc(sizeof(rvn_md_t));
	rvn_md_parser_t parser;
	char* dedented = source ? rvn_md_dedent(source) : NULL;
	const char* p = dedented ? dedented : (source ? source : "");
	const char* end = p + strlen(p);
	/* code between fences */
	int in_code = R_FALSE, fence_length = 0, fence_indent = 0;
	char fence_mark = 0;
	rvn_md_block_t* code = NULL;
	int blank_before = R_TRUE;

	memset(&parser, 0, sizeof(parser));
	parser.md = md;
	/* (offset 0 of the text is never the start of a span that matters: keeps "0 length = none" simple) */
	rvn_text_append(&md->text, " ", 1);

	while (p < end) {
		const char* line = p;
		const char* line_end = (const char*)memchr(p, '\n', (size_t)(end - p));
		const char* next = line_end ? line_end + 1 : end;
		const char* q;
		size_t length;
		int indent = 0, quote = 0, columns = 0;

		if (!line_end) line_end = end;
		if (line_end > line && line_end[-1] == '\r') line_end--;
		p = next;

		/* the quotes the line is in */
		q = line;
		for (;;) {
			const char* mark = q;
			int spaces = 0;
			while (mark < line_end && *mark == ' ' && spaces < 3) {
				mark++;
				spaces++;
			}
			if (mark < line_end && *mark == '>' && !in_code) {
				quote++;
				q = mark + 1;
				if (q < line_end && *q == ' ') q++;
				continue;
			}
			break;
		}
		line = q;
		while (q < line_end && (*q == ' ' || *q == '\t')) {
			indent += *q == '\t' ? 4 : 1;
			q++;
		}
		length = (size_t)(line_end - q);

		if (in_code) {
			size_t run = 0, rest;
			while (run < length && q[run] == fence_mark) run++;
			rest = run;
			while (rest < length && (q[rest] == ' ' || q[rest] == '\t')) rest++;
			/* the fence that closes: at least as long as the one that opened, alone on its line */
			if (run >= (size_t)fence_length && rest == length) {
				in_code = R_FALSE;
			} else {
				/* the line as written, less the indentation of the fence */
				const char* raw = line;
				int skip = fence_indent;
				while (skip > 0 && raw < line_end && *raw == ' ') {
					raw++;
					skip--;
				}
				if (code->code_length > 0) rvn_text_append(&md->text, "\n", 1);
				rvn_text_append(&md->text, raw, (size_t)(line_end - raw));
				code->code_length = (uint32_t)md->text.length - code->code_start;
			}
			if (!in_code) {
				/* (an empty block still shows as one empty line) */
				blank_before = R_FALSE;
			}
			continue;
		}

		if (length == 0) {
			rvn_md_end_paragraph(&parser);
			blank_before = R_TRUE;
			continue;
		}
		if (quote != parser.quote) {
			rvn_md_end_paragraph(&parser);
			/* (a quote starts over: the lists that were open are not its lists) */
			if (blank_before || quote > parser.quote) {
				parser.depth = 0;
				parser.list = 0;
			}
			parser.quote = (uint8_t)rvn_mini(quote, 8);
		}

		/* fenced code */
		if ((q[0] == '`' || q[0] == '~') && length >= 3) {
			int run = 0;
			while ((size_t)run < length && q[run] == q[0]) run++;
			if (run >= 3 && (q[0] == '~' || !memchr(q + run, '`', length - (size_t)run))) {
				const char* info = q + run;
				const char* info_end;
				rvn_md_end_paragraph(&parser);
				while (info < line_end && (*info == ' ' || *info == '\t')) info++;
				info_end = info;
				while (info_end < line_end && !rvn_md_is_space(*info_end) && *info_end != '{' && *info_end != ',') info_end++;
				code = rvn_md_add_block(md, RVN_MD_CODE_BLOCK);
				code->quote = parser.quote;
				code->list = indent >= 2 && parser.depth > 0 ? parser.list : 0;
				code->language_start = (uint32_t)md->text.length;
				code->language_length = (uint32_t)(info_end - info);
				rvn_text_append(&md->text, info, (size_t)(info_end - info));
				rvn_text_append(&md->text, "\n", 1);
				code->code_start = (uint32_t)md->text.length;
				in_code = R_TRUE;
				fence_mark = q[0];
				fence_length = run;
				fence_indent = indent;
				blank_before = R_FALSE;
				continue;
			}
		}

		/* a title */
		if (q[0] == '#') {
			int level = 0;
			while ((size_t)level < length && q[level] == '#') level++;
			if (level <= 6 && ((size_t)level == length || q[level] == ' ' || q[level] == '\t')) {
				const char* text = q + level;
				const char* text_end = line_end;
				while (text < text_end && (*text == ' ' || *text == '\t')) text++;
				/* closing marks: "## Title ##" */
				while (text_end > text && (text_end[-1] == ' ' || text_end[-1] == '\t')) text_end--;
				{
					const char* hashes = text_end;
					while (hashes > text && hashes[-1] == '#') hashes--;
					if (hashes < text_end && (hashes == text || hashes[-1] == ' ')) text_end = hashes;
				}
				while (text_end > text && (text_end[-1] == ' ' || text_end[-1] == '\t')) text_end--;
				rvn_md_end_paragraph(&parser);
				parser.depth = 0;
				parser.list = 0;
				parser.heading = (uint8_t)level;
				rvn_md_paragraph_line(&parser, text, (size_t)(text_end - text));
				rvn_md_end_paragraph(&parser);
				blank_before = R_FALSE;
				continue;
			}
		}

		/* a rule (a line of dashes right under a paragraph makes it a title instead) */
		if (rvn_md_is_rule(q, length)) {
			if (parser.paragraph_open && q[0] == '-' && !memchr(q, ' ', length)) {
				parser.heading = 2;
				rvn_md_end_paragraph(&parser);
			} else {
				rvn_md_block_t* rule;
				rvn_md_end_paragraph(&parser);
				parser.depth = 0;
				parser.list = 0;
				rule = rvn_md_add_block(md, RVN_MD_RULE);
				rule->quote = parser.quote;
			}
			blank_before = R_FALSE;
			continue;
		}
		if (parser.paragraph_open && length >= 2 && q[0] == '=' && strspn(q, "= \t") >= length) {
			parser.heading = 1;
			rvn_md_end_paragraph(&parser);
			blank_before = R_FALSE;
			continue;
		}

		/* a table: a row, then the line of dashes */
		if (!parser.paragraph_open && memchr(q, '|', length) && next < end) {
			const char* rule = next;
			const char* rule_end = (const char*)memchr(rule, '\n', (size_t)(end - rule));
			const char* rule_text;
			int rule_quote = 0;
			if (!rule_end) rule_end = end;
			if (rule_end > rule && rule_end[-1] == '\r') rule_end--;
			/* (inside a quote, the rule line has its marks too) */
			rule_text = rule;
			while (rule_quote < quote && rule_text < rule_end) {
				while (rule_text < rule_end && *rule_text == ' ') rule_text++;
				if (rule_text < rule_end && *rule_text == '>') {
					rule_text++;
					rule_quote++;
				} else {
					break;
				}
			}
			if (rule_quote == quote && rvn_md_is_table_rule(rule_text, (size_t)(rule_end - rule_text), &columns)) {
				const char* starts[RVN_MD_MAX_COLUMNS];
				size_t lengths[RVN_MD_MAX_COLUMNS];
				rvn_md_block_t* table;
				uint32_t table_index;
				const char* row = q;
				size_t row_length = length;
				int c, rows = 0;
				if (columns > RVN_MD_MAX_COLUMNS) columns = RVN_MD_MAX_COLUMNS;
				table = rvn_md_add_block(md, RVN_MD_TABLE);
				table_index = md->block_count - 1;
				table->quote = parser.quote;
				table->columns = (uint16_t)columns;
				table->first_cell = md->cell_count;
				p = rule_end < end ? rule_end + 1 : end;
				for (;;) {
					int found = rvn_md_split_row(row, row_length, starts, lengths, RVN_MD_MAX_COLUMNS);
					RVN_ARRAY_RESERVE(md->cells, md->cell_cap, md->cell_count + (uint32_t)columns);
					for (c = 0; c < columns; c++) {
						rvn_md_cell_t* cell = &md->cells[md->cell_count++];
						memset(cell, 0, sizeof(*cell));
						rvn_md_cell_align(rule_text, (size_t)(rule_end - rule_text), c, &cell->align);
						if (c < found) rvn_md_read_inline(md, starts[c], lengths[c], &cell->first_span, &cell->span_count);
					}
					rows++;
					/* the next row, as long as there is one */
					if (p >= end) break;
					{
						const char* row_end = (const char*)memchr(p, '\n', (size_t)(end - p));
						const char* text = p;
						int row_quote = 0;
						if (!row_end) row_end = end;
						while (row_quote < quote && text < row_end) {
							while (text < row_end && *text == ' ') text++;
							if (text < row_end && *text == '>') {
								text++;
								row_quote++;
							} else {
								break;
							}
						}
						while (text < row_end && (*text == ' ' || *text == '\t')) text++;
						row_length = (size_t)(row_end - text);
						if (row_length > 0 && text[row_length - 1] == '\r') row_length--;
						if (row_quote != quote || row_length == 0 || !memchr(text, '|', row_length)) break;
						row = text;
						p = row_end < end ? row_end + 1 : end;
					}
				}
				md->blocks[table_index].rows = (uint32_t)rows;
				blank_before = R_FALSE;
				continue;
			}
		}

		/* a list item */
		{
			const char* text = NULL;
			int marker = RVN_MD_NO_MARKER, number = 0;
			if ((q[0] == '-' || q[0] == '*' || q[0] == '+') && length >= 2 && (q[1] == ' ' || q[1] == '\t')) {
				marker = RVN_MD_BULLET;
				text = q + 2;
			} else if (q[0] >= '0' && q[0] <= '9') {
				const char* digit = q;
				while (digit < line_end && *digit >= '0' && *digit <= '9' && digit - q < 9) {
					number = number * 10 + (*digit - '0');
					digit++;
				}
				if (digit + 1 < line_end && (*digit == '.' || *digit == ')') && (digit[1] == ' ' || digit[1] == '\t')) {
					marker = RVN_MD_NUMBER;
					text = digit + 2;
				}
			}
			/* (a number in the middle of a paragraph does not start a list unless it is 1) */
			if (marker == RVN_MD_NUMBER && parser.paragraph_open && parser.depth == 0 && number != 1) marker = RVN_MD_NO_MARKER;
			if (marker != RVN_MD_NO_MARKER) {
				rvn_md_end_paragraph(&parser);
				while (parser.depth > 0 && parser.indents[parser.depth - 1] > indent) parser.depth--;
				if (parser.depth == 0 || indent >= parser.indents[parser.depth - 1] + 2) {
					if (parser.depth < 8) parser.indents[parser.depth++] = indent;
				}
				parser.list = (uint8_t)parser.depth;
				while (text < line_end && (*text == ' ' || *text == '\t')) text++;
				if (marker == RVN_MD_BULLET && line_end - text >= 3 && text[0] == '[' && text[2] == ']' &&
					(text[1] == ' ' || text[1] == 'x' || text[1] == 'X') && (line_end - text == 3 || text[3] == ' ')) {
					marker = text[1] == ' ' ? RVN_MD_TASK : RVN_MD_TASK_DONE;
					text += 3;
					while (text < line_end && (*text == ' ' || *text == '\t')) text++;
				}
				parser.marker = (uint8_t)marker;
				parser.number = number;
				rvn_md_paragraph_line(&parser, text, (size_t)(line_end - text));
				blank_before = R_FALSE;
				continue;
			}
		}

		/* text: more of the paragraph, or a new one */
		if (!parser.paragraph_open) {
			if (parser.depth > 0 && blank_before && indent < 2) {
				/* not indented after a blank line: the lists are over */
				parser.depth = 0;
				parser.list = 0;
			}
			parser.marker = RVN_MD_NO_MARKER;
		}
		/* (with the spaces at its end: two of them ask for a line break) */
		rvn_md_paragraph_line(&parser, q, length);
		blank_before = R_FALSE;
	}
	rvn_md_end_paragraph(&parser);
	rvn_free(parser.paragraph.data);
	rvn_free(dedented);
	md->parsed_length = md->text.length;
	md->mermaid = R_TRUE;
	md->code_copy = R_TRUE;
	/* code views (horizontal scroll state) and Mermaid diagrams for fenced code blocks */
	{
		uint32_t b;
		for (b = 0; b < md->block_count; b++) {
			rvn_md_block_t* block = &md->blocks[b];
			rvn_md_code_view_t* cv;
			rvn_md_diagram_t* diagram;
			if (block->type != RVN_MD_CODE_BLOCK) continue;
			RVN_ARRAY_RESERVE(md->code_views, md->code_view_cap, md->code_view_count + 1);
			cv = &md->code_views[md->code_view_count];
			memset(cv, 0, sizeof(*cv));
			cv->block = b;
			block->code_view = (int)md->code_view_count++;
			if (block->language_length != 7 ||
				rvn_strnicmp(md->text.data + block->language_start, "mermaid", 7) != 0) continue;
			RVN_ARRAY_RESERVE(md->diagrams, md->diagram_cap, md->diagram_count + 1);
			diagram = &md->diagrams[md->diagram_count];
			memset(diagram, 0, sizeof(*diagram));
			diagram->mm = rvn_mm_parse(md->text.data + block->code_start, (int)block->code_length);
			if (!diagram->mm) continue;
			block->diagram = (int)md->diagram_count++;
		}
	}
	return md;
}

void rvn_md_set_mermaid(rvn_md_t* md, int enabled) {
	if (!md || md->mermaid == !!enabled) return;
	md->mermaid = !!enabled;
	md->laid = R_FALSE;
}

void rvn_md_set_code_copy(rvn_md_t* md, int enabled) {
	if (!md || md->code_copy == !!enabled) return;
	md->code_copy = !!enabled;
	md->laid = R_FALSE;
}

int rvn_md_code_block_count(const rvn_md_t* md) {
	uint32_t i;
	int count = 0;
	if (!md) return 0;
	for (i = 0; i < md->block_count; i++) {
		const rvn_md_block_t* block = &md->blocks[i];
		if (block->type == RVN_MD_CODE_BLOCK && !(md->mermaid && block->diagram >= 0)) count++;
	}
	return count;
}

int rvn_md_diagram_count(const rvn_md_t* md) {
	uint32_t i;
	int count = 0;
	if (!md || !md->mermaid) return 0;
	for (i = 0; i < md->box_count; i++) count += md->boxes[i].kind == RVN_MD_BOX_DIAGRAM;
	return count;
}

void rvn_md_free(rvn_md_t* md) {
	uint32_t i;
	if (!md) return;
	for (i = 0; i < md->link_count; i++) rvn_free(md->links[i]);
	rvn_free(md->links);
	for (i = 0; i < md->diagram_count; i++) rvn_mm_free(md->diagrams[i].mm);
	rvn_free(md->diagrams);
	rvn_free(md->code_views);
	rvn_free(md->text.data);
	rvn_free(md->spans);
	rvn_free(md->blocks);
	rvn_free(md->cells);
	rvn_free(md->runs);
	rvn_free(md->boxes);
	rvn_free(md);
}

/* ---------------------------------------------------------------------------
 *  Layout
 * ------------------------------------------------------------------------- */

typedef struct rvn_md_font_t {
	Rid id;
	rvn_font_t* font;
	/** From the top of its line box to its baseline, and the height of that box. */
	float base;
	float height;
	float size;
} rvn_md_font_t;

typedef struct rvn_md_layout_t {
	rvn_md_t* md;
	const rvn_widget_t* widget;
	Rid font;
	Rid mono;
	float size;
	/** Width of the widest thing placed so far. */
	float widest;
} rvn_md_layout_t;

static void rvn_md_font(rvn_md_font_t* out, Rid id, float size) {
	rvn_font_metrics_t metrics;
	out->id = id;
	out->font = rvn_font_resolve(id);
	out->size = size;
	rvn_font_metrics(out->font, size, &metrics);
	out->height = metrics.line_height;
	out->base = metrics.ascent + (metrics.line_height - metrics.ascent - metrics.descent) * 0.5f;
}

static rvn_md_box_t* rvn_md_add_box(rvn_md_t* md, int kind, float x, float y, float w, float h) {
	rvn_md_box_t* box;
	RVN_ARRAY_RESERVE(md->boxes, md->box_cap, md->box_count + 1);
	box = &md->boxes[md->box_count++];
	box->kind = (uint8_t)kind;
	box->x = x;
	box->y = y;
	box->w = w;
	box->h = h;
	box->texture = R_INVALID_ID;
	return box;
}

static rvn_md_run_t* rvn_md_add_run(rvn_md_t* md) {
	rvn_md_run_t* run;
	RVN_ARRAY_RESERVE(md->runs, md->run_cap, md->run_count + 1);
	run = &md->runs[md->run_count++];
	memset(run, 0, sizeof(*run));
	run->link = -1;
	run->code_view = -1;
	return run;
}

/* Ends a line of a flow: gives the runs since `first` their height and their place across. */
static float rvn_md_end_line(rvn_md_layout_t* layout, uint32_t first, float x0, float y, float width, float pen, int align,
	float min_height, float min_base, const float* bases, const float* heights) {

	rvn_md_t* md = layout->md;
	float height = min_height, base = min_base, shift = 0.0f, leading;
	uint32_t i;
	for (i = first; i < md->run_count; i++) {
		base = rvn_maxf(base, bases[i - first]);
		height = rvn_maxf(height, heights[i - first]);
	}
	/* air between the lines */
	leading = floorf(height * 0.26f + 0.5f);
	height = ceilf(height) + leading;
	if (width > 0.0f && align) shift = rvn_maxf(0.0f, (width - pen) * (align == 1 ? 0.5f : 1.0f));
	for (i = first; i < md->run_count; i++) {
		rvn_md_run_t* run = &md->runs[i];
		run->x += shift;
		run->y = y + leading * 0.5f + (base - bases[i - first]);
		run->line_y = y;
		run->line_h = height;
		if (run->flags & RVN_MD_CODE) {
			/* the tile behind a piece of code */
			rvn_md_add_box(md, RVN_MD_BOX_INLINE_CODE, run->x - 3.0f, y + leading * 0.5f - 1.0f, run->w + 6.0f, height - leading + 2.0f);
		}
	}
	layout->widest = rvn_maxf(layout->widest, x0 + pen + shift);
	return height;
}

#define RVN_MD_LINE_RUNS 256

/*
 * Lays spans out from (x0, y), wrapped on `width` (0: on one line). Returns
 * the height it took.
 */
static float rvn_md_flow(rvn_md_layout_t* layout, uint32_t first_span, uint32_t span_count, float x0, float y, float width,
	float size, uint32_t forced, int align, int color) {

	rvn_md_t* md = layout->md;
	const char* text = md->text.data;
	rvn_md_font_t fonts[4], mono, plain;
	float bases[RVN_MD_LINE_RUNS], heights[RVN_MD_LINE_RUNS];
	uint32_t line_first = md->run_count, s;
	float pen = 0.0f, top = y;
	int made[4] = { 0, 0, 0, 0 };

	rvn_md_font(&plain, rvn_font_variant(layout->font, forced), size);
	rvn_md_font(&mono, layout->mono, size * 0.94f);

	for (s = 0; s < span_count; s++) {
		const rvn_md_span_t* span = &md->spans[first_span + s];
		uint32_t style = ((span->flags & RVN_MD_BOLD) ? RVN_FONT_BOLD : 0u) | ((span->flags & RVN_MD_ITALIC) ? RVN_FONT_ITALIC : 0u) | forced;
		const rvn_md_font_t* font;
		uint32_t at = span->start, stop = span->start + span->length;
		rvn_md_run_t* run = NULL;

		if (span->flags & RVN_MD_CODE) {
			font = &mono;
		} else {
			if (!made[style]) {
				rvn_md_font(&fonts[style], rvn_font_variant(layout->font, style), size);
				made[style] = R_TRUE;
			}
			font = &fonts[style];
		}

		while (at < stop) {
			/* a word and the spaces after it */
			uint32_t word_end = at, next;
			float word_width, full_width;
			while (word_end < stop && text[word_end] != ' ') word_end++;
			next = word_end;
			while (next < stop && text[next] == ' ') next++;
			word_width = rvn_text_width(font->font, font->size, text + at, (int)(word_end - at));
			full_width = word_width + rvn_text_width(font->font, font->size, text + word_end, (int)(next - word_end));

			if (width > 0.0f && pen > 0.0f && pen + word_width > width + 0.5f) {
				y += rvn_md_end_line(layout, line_first, x0, y, width, pen, align, plain.height, plain.base, bases, heights);
				line_first = md->run_count;
				pen = 0.0f;
				run = NULL;
				/* (the spaces a line was cut on do not start the next one) */
				if (word_end == at) {
					at = next;
					continue;
				}
			}
			if (!run || md->run_count - line_first >= RVN_MD_LINE_RUNS) {
				if (md->run_count - line_first >= RVN_MD_LINE_RUNS) {
					y += rvn_md_end_line(layout, line_first, x0, y, width, pen, align, plain.height, plain.base, bases, heights);
					line_first = md->run_count;
					pen = 0.0f;
				}
				run = rvn_md_add_run(md);
				run->x = x0 + pen;
				run->start = at;
				run->font = font->id;
				run->size = font->size;
				run->flags = (uint8_t)(span->flags & (RVN_MD_CODE | RVN_MD_STRIKE | RVN_MD_UNDERLINE));
				run->link = span->link;
				run->color = (uint8_t)(span->link >= 0 ? RVN_MD_COLOR_LINK : color);
				bases[md->run_count - 1 - line_first] = font->base;
				heights[md->run_count - 1 - line_first] = font->height;
			}
			run->length += next - at;
			run->w += full_width;
			pen += full_width;
			at = next;
		}
		if (span->flags & RVN_MD_BREAK) {
			y += rvn_md_end_line(layout, line_first, x0, y, width, pen, align, plain.height, plain.base, bases, heights);
			line_first = md->run_count;
			pen = 0.0f;
		}
	}
	if (md->run_count > line_first || y == top) {
		y += rvn_md_end_line(layout, line_first, x0, y, width, pen, align, plain.height, plain.base, bases, heights);
	}
	return y - top;
}

/* Width spans take on one line. */
static float rvn_md_natural_width(rvn_md_layout_t* layout, uint32_t first_span, uint32_t span_count, float size, uint32_t forced) {
	rvn_md_t* md = layout->md;
	float width = 0.0f;
	uint32_t s;
	for (s = 0; s < span_count; s++) {
		const rvn_md_span_t* span = &md->spans[first_span + s];
		uint32_t style = ((span->flags & RVN_MD_BOLD) ? RVN_FONT_BOLD : 0u) | ((span->flags & RVN_MD_ITALIC) ? RVN_FONT_ITALIC : 0u) | forced;
		rvn_font_t* font = rvn_font_resolve((span->flags & RVN_MD_CODE) ? layout->mono : rvn_font_variant(layout->font, style));
		width += rvn_text_width(font, (span->flags & RVN_MD_CODE) ? size * 0.94f : size, md->text.data + span->start, (int)span->length);
	}
	return width;
}

static float rvn_md_code_block(rvn_md_layout_t* layout, const rvn_md_block_t* block, float x0, float y, float width) {
	rvn_md_t* md = layout->md;
	const char* text = md->text.data;
	rvn_md_font_t mono;
	const rvn_language_t* language = NULL;
	rvn_md_code_view_t* cv = block->code_view >= 0 && (uint32_t)block->code_view < md->code_view_count
		? &md->code_views[block->code_view] : NULL;
	char name[32];
	float pad_x = floorf(layout->size * 0.8f), pad_y = floorf(layout->size * 0.6f);
	float top = y, widest = 0.0f, line_height, text_bottom;
	uint32_t at = block->code_start, stop = block->code_start + block->code_length;
	uint32_t box_index = md->box_count;
	uint8_t state = 0;

	rvn_md_font(&mono, layout->mono, layout->size * 0.94f);
	line_height = ceilf(mono.height * 1.18f);
	if (block->language_length > 0 && block->language_length < sizeof(name)) {
		memcpy(name, text + block->language_start, block->language_length);
		name[block->language_length] = '\0';
		language = rvn_language_find(name);
	}
	rvn_md_add_box(md, RVN_MD_BOX_CODE, x0, y, 0.0f, 0.0f);
	y += pad_y;
	for (;;) {
		uint32_t line_end = at;
		rvn_span_t spans[96];
		int span_count = 0, i, cursor = 0, length;
		float pen = 0.0f;
		while (line_end < stop && text[line_end] != '\n') line_end++;
		length = (int)(line_end - at);
		if (language) state = rvn_syntax_line(language, text + at, length, state, spans, 96, &span_count);
		/* the line, cut where its color changes */
		for (i = 0; i <= span_count; i++) {
			int piece_start = i < span_count ? spans[i].start : length;
			int piece_end = i < span_count ? spans[i].end : length;
			int k;
			for (k = 0; k < 2; k++) {
				int a = k == 0 ? cursor : piece_start, b = k == 0 ? piece_start : piece_end;
				rvn_md_run_t* run;
				if (b <= a) continue;
				run = rvn_md_add_run(md);
				run->x = x0 + pad_x + pen;
				run->y = y + (line_height - mono.height) * 0.5f;
				run->line_y = y;
				run->line_h = line_height;
				run->start = at + (uint32_t)a;
				run->length = (uint32_t)(b - a);
				run->font = mono.id;
				run->size = mono.size;
				run->w = rvn_text_width(mono.font, mono.size, text + at + a, b - a);
				run->color = (uint8_t)(k == 0 || i >= span_count ? RVN_MD_COLOR_TEXT : RVN_MD_COLOR_TOKEN + spans[i].token);
				run->code_view = block->code_view;
				pen += run->w;
			}
			cursor = piece_end;
		}
		widest = rvn_maxf(widest, pen);
		y += line_height;
		if (line_end >= stop) break;
		at = line_end + 1;
	}
	text_bottom = y;
	{
		/* as wide as the text around it; without wrapping, as wide as its longest line (plus room for the copy button) */
		float box_width = width > 0.0f ? width : widest + pad_x * 2.0f + (md->code_copy ? 28.0f : 0.0f);
		float content_w = widest + pad_x * 2.0f;
		float bar_size = layout->widget ? rvn_widget_metric(layout->widget, R_METRIC_SCROLLBAR_SIZE) : 10.0f;
		int has_hbar = R_FALSE;
		if (bar_size < 6.0f) bar_size = 10.0f;
		if (content_w > box_width + 0.5f && md->code_copy) content_w += 24.0f;
		if (cv) {
			float before = cv->hbar.offset;
			cv->hbar.content = content_w;
			cv->hbar.viewport = box_width;
			rvn_scrollbar_clamp(&cv->hbar);
			if (cv->hbar.offset < before && cv->hbar.shown.started && cv->hbar.shown.value > cv->hbar.offset) {
				rvn_spring_set(&cv->hbar.shown, cv->hbar.offset);
			}
			has_hbar = rvn_scrollbar_needed(&cv->hbar) && box_width >= 24.0f;
		}
		if (has_hbar) {
			float gap_y = floorf(pad_y * 0.5f);
			float inset_x = rvn_minf(5.0f, floorf(box_width * 0.1f));
			cv->track = rvn_rect(x0 + inset_x, text_bottom + gap_y, box_width - inset_x * 2.0f, bar_size);
			y = cv->track.y + cv->track.h + 2.0f;
		} else {
			y = text_bottom + pad_y;
		}
		md->boxes[box_index].w = box_width;
		md->boxes[box_index].h = y - top;
		md->boxes[box_index].texture = (Rid)(block - md->blocks);
		if (cv) {
			float clip_l = x0 + pad_x * 0.5f;
			float clip_r = x0 + box_width - pad_x * 0.5f;
			if (clip_r < clip_l) clip_r = clip_l;
			cv->box = rvn_rect(x0, top, box_width, y - top);
			cv->clip = rvn_rect(clip_l, top, clip_r - clip_l, (has_hbar ? cv->track.y : y) - top);
		}
		layout->widest = rvn_maxf(layout->widest, x0 + box_width);
	}
	return y - top;
}

/*
 * A ```mermaid block: its diagram, laid out at the size of the text and
 * scaled down to the width (never up). A text that is not a diagram is
 * drawn as the box that tells its error.
 */
static float rvn_md_diagram(rvn_md_layout_t* layout, const rvn_md_block_t* block, float x0, float y, float width) {
	rvn_md_t* md = layout->md;
	rvn_md_diagram_t* diagram = &md->diagrams[block->diagram];
	rvn_md_box_t* box;
	float scale = 1.0f;
	if (!diagram->mm->laid || diagram->font != layout->font || diagram->size != layout->size || diagram->generation != g_rvn.style_generation) {
		rvn_mermaid_layout(diagram->mm, layout->font, layout->size, &diagram->bold);
		diagram->font = layout->font;
		diagram->size = layout->size;
		diagram->generation = g_rvn.style_generation;
	}
	if (diagram->mm->width <= 0.0f || diagram->mm->height <= 0.0f) return 0.0f;
	if (width > 0.0f && diagram->mm->width > width) scale = width / diagram->mm->width;
	box = rvn_md_add_box(md, RVN_MD_BOX_DIAGRAM, x0, y, diagram->mm->width * scale, diagram->mm->height * scale);
	box->texture = (Rid)block->diagram;
	layout->widest = rvn_maxf(layout->widest, x0 + box->w);
	return box->h;
}

static float rvn_md_table(rvn_md_layout_t* layout, const rvn_md_block_t* block, float x0, float y, float width) {
	rvn_md_t* md = layout->md;
	float widths[RVN_MD_MAX_COLUMNS];
	float pad_x = floorf(layout->size * 0.75f), pad_y = floorf(layout->size * 0.36f);
	float total = 0.0f, top = y, x;
	int columns = block->columns, rows = (int)block->rows, r, c;

	if (columns <= 0 || rows <= 0) return 0.0f;
	for (c = 0; c < columns; c++) {
		widths[c] = layout->size * 2.0f;
		for (r = 0; r < rows; r++) {
			const rvn_md_cell_t* cell = &md->cells[block->first_cell + (uint32_t)(r * columns + c)];
			widths[c] = rvn_maxf(widths[c], rvn_md_natural_width(layout, cell->first_span, cell->span_count, layout->size, r == 0 ? RVN_FONT_BOLD : 0u) + 1.0f);
		}
		total += widths[c] + pad_x * 2.0f;
	}
	/* too wide: the columns give up room in proportion, and their text wraps */
	if (width > 0.0f && total > width) {
		float room = rvn_maxf(width - pad_x * 2.0f * (float)columns, layout->size * 2.0f * (float)columns);
		float sum = total - pad_x * 2.0f * (float)columns;
		total = 0.0f;
		for (c = 0; c < columns; c++) {
			widths[c] = rvn_maxf(layout->size * 2.0f, floorf(widths[c] * room / sum));
			total += widths[c] + pad_x * 2.0f;
		}
	}
	for (r = 0; r < rows; r++) {
		float row_height = 0.0f;
		uint32_t header_box = 0;
		if (r == 0) {
			header_box = md->box_count;
			rvn_md_add_box(md, RVN_MD_BOX_TABLE_HEADER, x0, y, total, 0.0f);
		}
		x = x0;
		for (c = 0; c < columns; c++) {
			const rvn_md_cell_t* cell = &md->cells[block->first_cell + (uint32_t)(r * columns + c)];
			float height = rvn_md_flow(layout, cell->first_span, cell->span_count, x + pad_x, y + pad_y, widths[c], layout->size,
				r == 0 ? RVN_FONT_BOLD : 0u, cell->align, RVN_MD_COLOR_TEXT);
			row_height = rvn_maxf(row_height, height);
			x += widths[c] + pad_x * 2.0f;
		}
		row_height += pad_y * 2.0f;
		if (r == 0) md->boxes[header_box].h = row_height;
		y += row_height;
		rvn_md_add_box(md, RVN_MD_BOX_TABLE_LINE, x0, y - 1.0f, total, 1.0f);
	}
	rvn_md_add_box(md, RVN_MD_BOX_TABLE_LINE, x0, top, total, 1.0f);
	/* the lines between the columns, and around */
	x = x0;
	for (c = 0; c <= columns; c++) {
		rvn_md_add_box(md, RVN_MD_BOX_TABLE_LINE, c == columns ? x - 1.0f : x, top, 1.0f, y - top);
		if (c < columns) x += widths[c] + pad_x * 2.0f;
	}
	layout->widest = rvn_maxf(layout->widest, x0 + total);
	return y - top;
}

rvn_vec2_t rvn_md_layout(rvn_md_t* md, const rvn_widget_t* widget, Rid font, float size, float width) {
	static const float heading_scale[7] = { 1.0f, 1.9f, 1.52f, 1.26f, 1.1f, 1.0f, 0.92f };
	rvn_md_layout_t layout;
	float y = 0.0f, gap = 0.0f;
	float quote_indent, list_indent;
	uint32_t b;
	uint8_t open_quote = 0;
	float quote_top[9];
	rvn_font_t* resolved = rvn_font_resolve(font);

	if (!resolved) return rvn_vec2(0.0f, 0.0f);
	if (md->laid && md->laid_width == width && md->laid_size == size && md->laid_font == font &&
		md->laid_generation == g_rvn.style_generation) return md->size;
	md->run_count = 0;
	md->box_count = 0;
	md->text.length = md->parsed_length;
	for (b = 0; b < md->code_view_count; b++) {
		rvn_md_code_view_t* cv = &md->code_views[b];
		cv->hbar.content = 0.0f;
		cv->hbar.viewport = 0.0f;
		cv->box = rvn_rect(0.0f, 0.0f, 0.0f, 0.0f);
		cv->clip = rvn_rect(0.0f, 0.0f, 0.0f, 0.0f);
		cv->track = rvn_rect(0.0f, 0.0f, 0.0f, 0.0f);
	}
	layout.md = md;
	layout.widget = widget;
	layout.font = font;
	layout.mono = g_rvn.mono_font;
	layout.size = size;
	layout.widest = 0.0f;
	quote_indent = floorf(size * 1.15f);
	list_indent = floorf(size * 1.7f);

	for (b = 0; b <= md->block_count; b++) {
		const rvn_md_block_t* block = b < md->block_count ? &md->blocks[b] : NULL;
		uint8_t quote = block ? block->quote : 0;
		float x0, room, height = 0.0f, before;

		/* the bars of the quotes that end here */
		while (open_quote > quote) {
			float top = quote_top[open_quote];
			rvn_md_add_box(md, RVN_MD_BOX_QUOTE, quote_indent * (float)(open_quote - 1), top, 3.0f, y - top);
			open_quote--;
		}
		if (!block) break;

		/* the space above: more before a title, less between the items of a list */
		before = size * 0.72f;
		if (block->type == RVN_MD_HEADING) before = size * (block->level <= 2 ? 1.25f : 1.0f);
		else if (block->list > 0 && b > 0 && md->blocks[b - 1].list > 0) before = size * (block->marker ? 0.3f : 0.4f);
		if (b > 0 && md->blocks[b - 1].type == RVN_MD_HEADING) before = size * 0.5f;
		if (b == 0) before = 0.0f;
		y += rvn_maxf(before, gap);
		gap = 0.0f;
		while (open_quote < quote) quote_top[++open_quote] = y;

		x0 = quote_indent * (float)quote + list_indent * (float)block->list;
		room = width > 0.0f ? rvn_maxf(width - x0, size * 4.0f) : 0.0f;

		switch (block->type) {
			case RVN_MD_HEADING: {
				float heading_size = floorf(size * heading_scale[rvn_clampi(block->level, 1, 6)] + 0.5f);
				height = rvn_md_flow(&layout, block->first_span, block->span_count, x0, y, room, heading_size, RVN_FONT_BOLD, 0, RVN_MD_COLOR_TEXT);
				/* the two largest are underlined across */
				if (block->level <= 2) {
					height += floorf(size * 0.3f);
					rvn_md_add_box(md, RVN_MD_BOX_RULE, x0, y + height, room > 0.0f ? room : -1.0f, 1.0f);
					height += 1.0f;
				}
				break;
			}
			case RVN_MD_CODE_BLOCK:
				if (md->mermaid && block->diagram >= 0) height = rvn_md_diagram(&layout, block, x0, y, room);
				else height = rvn_md_code_block(&layout, block, x0, y, room);
				break;
			case RVN_MD_RULE:
				rvn_md_add_box(md, RVN_MD_BOX_RULE, x0, y + floorf(size * 0.3f), room > 0.0f ? room : -1.0f, 1.0f);
				height = floorf(size * 0.6f) + 1.0f;
				break;
			case RVN_MD_TABLE:
				height = rvn_md_table(&layout, block, x0, y, room);
				break;
			case RVN_MD_IMAGE: {
				Rid texture = block->link >= 0 ? rvn_xml_texture(md->links[block->link]) : R_INVALID_ID;
				int image_width = 0, image_height = 0;
				if (texture != R_INVALID_ID) Rtexture_get_size(texture, &image_width, &image_height);
				if (image_width > 0 && image_height > 0) {
					float density = Rtexture_get_density(texture);
					float w = floorf((float)image_width / density), h = floorf((float)image_height / density);
					rvn_md_box_t* box;
					if (room > 0.0f && w > room) {
						h = floorf(h * room / w);
						w = room;
					}
					box = rvn_md_add_box(md, RVN_MD_BOX_IMAGE, x0, y, w, h);
					box->texture = texture;
					layout.widest = rvn_maxf(layout.widest, x0 + w);
					height = h;
				} else {
					/* an image that cannot be shown is told by its alternative text */
					height = rvn_md_flow(&layout, block->first_span, block->span_count, x0, y, room, size, RVN_FONT_ITALIC, 0, RVN_MD_COLOR_QUOTE);
				}
				break;
			}
			case RVN_MD_PARAGRAPH:
			default:
				if (block->marker != RVN_MD_NO_MARKER) {
					rvn_md_font_t regular;
					float marker_x = x0 - list_indent;
					rvn_md_font(&regular, font, size);
					if (block->marker == RVN_MD_NUMBER) {
						/* the number, right against the text */
						char number[16];
						uint32_t start = (uint32_t)md->text.length;
						rvn_md_run_t* run;
						float number_width;
						snprintf(number, sizeof(number), "%d.", block->number);
						rvn_text_add(&md->text, number);
						number_width = rvn_text_width(regular.font, size, number, -1);
						run = rvn_md_add_run(md);
						run->x = x0 - number_width - floorf(size * 0.4f);
						run->y = y + floorf(regular.height * 0.13f + 0.5f);
						run->line_y = y;
						run->line_h = regular.height;
						run->w = number_width;
						run->start = start;
						run->length = (uint32_t)strlen(number);
						run->font = regular.id;
						run->size = size;
						run->color = RVN_MD_COLOR_QUOTE;
					} else {
						float line = ceilf(regular.height) + floorf(regular.height * 0.26f + 0.5f);
						float side = block->marker == RVN_MD_BULLET ? floorf(size * 0.36f) : floorf(size * 0.95f);
						int kind = block->marker == RVN_MD_BULLET ? RVN_MD_BOX_BULLET : (block->marker == RVN_MD_TASK ? RVN_MD_BOX_TASK : RVN_MD_BOX_TASK_DONE);
						/* (the bullets of lists in lists are smaller rings: see the painting) */
						rvn_md_box_t* box = rvn_md_add_box(md, kind, marker_x + floorf((list_indent - side) * 0.55f), y + floorf((line - side) * 0.5f), side, side);
						box->texture = (Rid)block->list;
					}
				}
				height = rvn_md_flow(&layout, block->first_span, block->span_count, x0, y, room, size, 0u, 0,
					quote > 0 ? RVN_MD_COLOR_QUOTE : RVN_MD_COLOR_TEXT);
				break;
		}
		y += height;
	}

	/* rules asked to span the text: now that its width is known; clamp any inactive code views (e.g. Mermaid) */
	{
		uint32_t i;
		float full = width > 0.0f ? width : layout.widest;
		for (i = 0; i < md->box_count; i++) {
			if (md->boxes[i].kind == RVN_MD_BOX_RULE && md->boxes[i].w < 0.0f) md->boxes[i].w = rvn_maxf(full - md->boxes[i].x, 0.0f);
		}
		for (i = 0; i < md->code_view_count; i++) {
			if (md->code_views[i].box.w <= 0.0f) {
				rvn_scrollbar_clamp(&md->code_views[i].hbar);
				md->code_views[i].drawn_scroll = 0.0f;
			}
		}
	}
	md->size = rvn_vec2(ceilf(layout.widest), ceilf(y));
	md->laid = R_TRUE;
	md->laid_width = width;
	md->laid_size = size;
	md->laid_font = font;
	md->laid_generation = g_rvn.style_generation;
	return md->size;
}

/* ---------------------------------------------------------------------------
 *  Painting and pointing
 * ------------------------------------------------------------------------- */

static int rvn_md_code_copy_rect(const rvn_md_t* md, const rvn_md_box_t* box, rvn_rect_t* out) {
	float btn, margin = 6.0f, y, area_h;
	if (box->kind != RVN_MD_BOX_CODE) return R_FALSE;
	area_h = box->h;
	if (md && (uint32_t)box->texture < md->block_count) {
		int cv_idx = md->blocks[(uint32_t)box->texture].code_view;
		if (cv_idx >= 0 && (uint32_t)cv_idx < md->code_view_count && md->code_views[cv_idx].track.h > 0.0f) {
			area_h = rvn_maxf(0.0f, md->code_views[cv_idx].track.y - box->y);
		}
	}
	btn = rvn_minf(24.0f, rvn_maxf(16.0f, area_h - 6.0f));
	if (box->w < btn + 8.0f || area_h < btn + 2.0f) return R_FALSE;
	y = area_h < btn + margin * 2.0f ? floorf((area_h - btn) * 0.5f) : margin;
	if (out) *out = rvn_rect(box->x + box->w - btn - margin, box->y + y, btn, btn);
	return R_TRUE;
}

static void rvn_md_paint_copy_button(const rvn_widget_t* widget, RPainter* painter, rvn_rect_t rect,
	rvn_color_t code_bg, rvn_color_t line_color, rvn_color_t text_color, rvn_color_t accent_color,
	int is_hot, int is_pressed, int is_copied) {
	rvn_color_t fill, border, ink;
	float icon_size = floorf(rvn_minf(14.0f, rect.w * 0.58f));
	float ix = rect.x + floorf((rect.w - icon_size) * 0.5f);
	float iy = rect.y + floorf((rect.h - icon_size) * 0.5f);
	Rid icon = R_INVALID_ID;

	if (is_pressed) fill = rvn_widget_color(widget, R_COLOR_CONTROL_PRESSED);
	else if (is_hot) fill = rvn_widget_color(widget, R_COLOR_CONTROL_HOVERED);
	else if (is_copied) fill = rvn_color_fade(code_bg, 0.92f);
	else fill = rvn_color_fade(code_bg, 0.85f);

	if (is_copied) border = rvn_color_fade(accent_color, 0.7f);
	else if (is_hot || is_pressed) border = rvn_widget_color(widget, R_COLOR_CONTROL_BORDER);
	else border = rvn_color_fade(line_color, 0.35f);

	if (is_copied) ink = accent_color;
	else if (is_hot || is_pressed) ink = text_color;
	else ink = rvn_color_fade(text_color, 0.55f);

	rvn_paint_box(painter, rect, 5.0f, fill, 1.0f, border);

#if defined(RAVEN_WITH_SVG)
	icon = Ricon_get(is_copied ? "check" : "copy");
#endif
	if (icon != R_INVALID_ID) {
		rvn_paint_image(painter, rvn_rect(ix, iy, icon_size, icon_size), icon, NULL,
			rvn_icon_tint(icon, R_FALSE, ink, rvn_hex(0xFFFFFF, 255)), 0.0f);
	} else if (is_copied) {
		rvn_paint_icon(painter, RVN_ICON_CHECK, rect.x + rect.w * 0.5f, rect.y + rect.h * 0.5f, icon_size * 0.72f, ink);
	} else {
		/* fallback when RAVEN_WITH_SVG is off: two overlapping rounded squares */
		float side = floorf(icon_size * 0.62f);
		float off = floorf(icon_size * 0.28f);
		float x1 = rect.x + floorf((rect.w - (side + off)) * 0.5f);
		float y1 = rect.y + floorf((rect.h - (side + off)) * 0.5f);
		rvn_paint_box(painter, rvn_rect(x1, y1, side, side), 1.5f, 0, 1.25f, ink);
		rvn_paint_box(painter, rvn_rect(x1 + off, y1 + off, side, side), 1.5f, (is_hot || is_pressed) ? fill : code_bg, 1.25f, ink);
	}
}

void rvn_md_paint(rvn_md_t* md, const rvn_widget_t* widget, RPainter* painter, float ox, float oy, rvn_color_t color, const rvn_md_paint_t* state) {
	const rvn_theme_t* theme = rvn_widget_theme(widget);
	rvn_color_t link = painter->enabled ? rvn_widget_color(widget, R_COLOR_LINK) : color;
	rvn_color_t dim = rvn_color_fade(color, 0.72f);
	rvn_color_t line = rvn_widget_color(widget, R_COLOR_SEPARATOR);
	rvn_color_t code = rvn_widget_color(widget, R_COLOR_CODE);
	rvn_color_t accent = rvn_widget_color(widget, R_COLOR_ACCENT);
	rvn_color_t diagram_colors[RVN_MM_C_COUNT_];
	int hot_link = state ? state->hot_link : -1;
	uint32_t i;

	for (i = 0; i < md->code_view_count; i++) {
		rvn_md_code_view_t* cv = &md->code_views[i];
		if (cv->track.w > 0.0f && rvn_scrollbar_needed(&cv->hbar)) {
			float sx = rvn_scrollbar_shown(&cv->hbar, painter);
			cv->drawn_scroll = floorf(sx * painter->scale + 0.5f) / painter->scale;
		} else {
			rvn_spring_set(&cv->hbar.shown, 0.0f);
			cv->drawn_scroll = 0.0f;
		}
	}

	for (i = 0; i < md->box_count; i++) {
		const rvn_md_box_t* box = &md->boxes[i];
		rvn_rect_t rect = rvn_rect(ox + box->x, oy + box->y, box->w, box->h);
		switch (box->kind) {
			case RVN_MD_BOX_CODE:
				rvn_paint_box(painter, rect, 7.0f, code, 1.0f, rvn_color_fade(line, 0.6f));
				break;
			case RVN_MD_BOX_INLINE_CODE:
				rvn_paint_box(painter, rect, 4.0f, code, 0.0f, 0);
				break;
			case RVN_MD_BOX_QUOTE:
				rvn_paint_box(painter, rect, 1.5f, rvn_color_fade(accent, 0.75f), 0.0f, 0);
				break;
			case RVN_MD_BOX_RULE:
			case RVN_MD_BOX_TABLE_LINE:
				rvn_paint_rect(painter, rect, line);
				break;
			case RVN_MD_BOX_TABLE_HEADER:
				rvn_paint_rect(painter, rect, rvn_color_fade(code, 0.8f));
				break;
			case RVN_MD_BOX_BULLET:
				/* a disc, then rings for the lists inside lists */
				if ((uint32_t)box->texture <= 1u) rvn_paint_box(painter, rect, rect.w * 0.5f, dim, 0.0f, 0);
				else rvn_paint_box(painter, rect, rect.w * 0.5f, 0, 1.2f, dim);
				break;
			case RVN_MD_BOX_TASK:
				rvn_paint_box(painter, rect, 3.5f, 0, 1.3f, dim);
				break;
			case RVN_MD_BOX_TASK_DONE:
				rvn_paint_box(painter, rect, 3.5f, accent, 0.0f, 0);
				rvn_paint_icon(painter, RVN_ICON_CHECK, rect.x + rect.w * 0.5f, rect.y + rect.h * 0.5f, rect.w * 0.62f,
					rvn_widget_color(widget, R_COLOR_ACCENT_TEXT));
				break;
			case RVN_MD_BOX_IMAGE:
				/* (an icon in currentColor takes the color of the text) */
				rvn_paint_image(painter, rect, box->texture, NULL, rvn_icon_tint(box->texture, R_FALSE, color, rvn_hex(0xFFFFFF, 255)), 6.0f);
				break;
			case RVN_MD_BOX_DIAGRAM: {
				const rvn_md_diagram_t* diagram = &md->diagrams[(uint32_t)box->texture];
				if (diagram->mm->width <= 0.0f) break;
				rvn_mermaid_colors(widget, diagram->mm, diagram_colors);
				rvn_mermaid_paint(diagram->mm, painter, rect.x, rect.y, rect.w / diagram->mm->width, diagram_colors, diagram->font, diagram->bold);
				break;
			}
			default:
				break;
		}
	}

	/* selection: above code/table backgrounds, behind the text */
	if (state && state->sel_from < state->sel_to) {
		rvn_md_paint_selection(md, painter, ox, oy, state->sel_from, state->sel_to, state->selection);
	}

	for (i = 0; i < md->run_count; i++) {
		const rvn_md_run_t* run = &md->runs[i];
		rvn_color_t run_color = color;
		float rx = run->x;
		int clipped = R_FALSE;
		rvn_rect_t clip_rect = { 0 };
		if (run->color == RVN_MD_COLOR_LINK) run_color = link;
		else if (run->color == RVN_MD_COLOR_QUOTE) run_color = dim;
		else if (run->color >= RVN_MD_COLOR_TOKEN) run_color = rvn_syntax_color(theme, (rvn_token_t)(run->color - RVN_MD_COLOR_TOKEN), color);
		if (run->code_view >= 0 && (uint32_t)run->code_view < md->code_view_count) {
			const rvn_md_code_view_t* cv = &md->code_views[run->code_view];
			rx -= cv->drawn_scroll;
			if (rx >= cv->clip.x + cv->clip.w + 2.0f || rx + run->w <= cv->clip.x - 2.0f) continue;
			clipped = R_TRUE;
			clip_rect = rvn_rect(ox + cv->clip.x, oy + run->line_y, cv->clip.w, run->line_h);
		}
		if (clipped) rvn_paint_push_clip(painter, clip_rect);
		rvn_paint_text(painter, run->font, run->size, ox + rx, oy + run->y, md->text.data + run->start, (int)run->length, run_color);
		if (clipped) rvn_paint_pop_clip(painter);
		if (run->flags & RVN_MD_STRIKE) {
			rvn_paint_rect(painter, rvn_rect(ox + rx, oy + run->line_y + floorf(run->line_h * 0.54f), run->w, 1.0f), run_color);
		}
		/* the link under the pointer is underlined, and what was written <u>so</u> */
		if ((run->link >= 0 && run->link == hot_link) || (run->flags & RVN_MD_UNDERLINE)) {
			rvn_paint_rect(painter, rvn_rect(ox + rx, oy + run->line_y + run->line_h - floorf(run->line_h * 0.2f), run->w, 1.0f), run_color);
		}
	}

	/* horizontal scrollbars for overflowing fenced code blocks */
	if (md->code_view_count > 0 && widget) {
		rvn_vec2_t origin = rvn_widget_origin(widget);
		float mouse_x = widget->window ? widget->window->mouse_x - origin.x : -1.0f;
		float mouse_y = widget->window ? widget->window->mouse_y - origin.y : -1.0f;
		for (i = 0; i < md->code_view_count; i++) {
			rvn_md_code_view_t* cv = &md->code_views[i];
			if (cv->track.w <= 0.0f || cv->track.h <= 0.0f || !rvn_scrollbar_needed(&cv->hbar)) continue;
			rvn_scrollbar_paint(&cv->hbar, widget, painter,
				rvn_rect(ox + cv->track.x, oy + cv->track.y, cv->track.w, cv->track.h),
				R_FALSE, mouse_x, mouse_y);
		}
	}

	/* floating copy buttons on fenced code blocks */
	if (state && state->code_copy) {
		for (i = 0; i < md->box_count; i++) {
			const rvn_md_box_t* box = &md->boxes[i];
			rvn_rect_t btn;
			int block_index, is_hot, is_pressed, is_copied;
			if (!rvn_md_code_copy_rect(md, box, &btn)) continue;
			block_index = (int)box->texture;
			is_hot = painter->enabled && state->hot_copy == block_index;
			is_pressed = is_hot && state->pressed_copy == block_index;
			is_copied = state->copied_block == block_index;
			rvn_md_paint_copy_button(widget, painter, rvn_rect(ox + btn.x, oy + btn.y, btn.w, btn.h),
				code, line, color, accent, is_hot, is_pressed, is_copied);
		}
	}
}

int rvn_md_code_copy_at(const rvn_md_t* md, float x, float y) {
	uint32_t i;
	if (!md || !md->code_copy) return -1;
	for (i = 0; i < md->box_count; i++) {
		rvn_rect_t btn;
		if (!rvn_md_code_copy_rect(md, &md->boxes[i], &btn)) continue;
		if (x >= btn.x && x < btn.x + btn.w && y >= btn.y && y < btn.y + btn.h) return (int)md->boxes[i].texture;
	}
	return -1;
}

int rvn_md_has_code_scroll(const rvn_md_t* md) {
	uint32_t i;
	if (!md) return R_FALSE;
	for (i = 0; i < md->code_view_count; i++) {
		if (md->code_views[i].track.w > 0.0f && rvn_scrollbar_needed(&md->code_views[i].hbar)) return R_TRUE;
	}
	return R_FALSE;
}

int rvn_md_code_scroll_at(const rvn_md_t* md, float x, float y) {
	uint32_t i;
	if (!md) return -1;
	for (i = 0; i < md->code_view_count; i++) {
		const rvn_md_code_view_t* cv = &md->code_views[i];
		if (cv->track.w <= 0.0f || cv->track.h <= 0.0f || !rvn_scrollbar_needed(&cv->hbar)) continue;
		if (rvn_rect_contains(cv->track, x, y)) return (int)i;
	}
	return -1;
}

int rvn_md_code_scroll_event(rvn_md_t* md, rvn_widget_t* widget, const REvent* event, float ox, int* active, int* changed) {
	*changed = R_FALSE;
	if (!md || !active) return R_FALSE;
	if (*active >= 0) {
		rvn_md_code_view_t* cv;
		rvn_rect_t track;
		int used;
		if ((uint32_t)*active >= md->code_view_count) {
			*active = -1;
			rvn_widget_release_mouse(widget);
			return R_FALSE;
		}
		cv = &md->code_views[*active];
		track = rvn_rect(ox + cv->track.x, cv->track.y, cv->track.w, cv->track.h);
		used = rvn_scrollbar_event(&cv->hbar, widget, event, track, R_FALSE, changed);
		if (!cv->hbar.dragging) *active = -1;
		return used;
	}
	if (event->type == R_EVENT_MOUSE_DOWN && event->button == R_MOUSE_LEFT) {
		uint32_t i;
		for (i = 0; i < md->code_view_count; i++) {
			rvn_md_code_view_t* cv = &md->code_views[i];
			rvn_rect_t track;
			if (cv->track.w <= 0.0f || cv->track.h <= 0.0f || !rvn_scrollbar_needed(&cv->hbar)) continue;
			track = rvn_rect(ox + cv->track.x, cv->track.y, cv->track.w, cv->track.h);
			if (rvn_scrollbar_event(&cv->hbar, widget, event, track, R_FALSE, changed)) {
				if (cv->hbar.dragging) *active = (int)i;
				return R_TRUE;
			}
		}
	}
	return R_FALSE;
}

void rvn_md_code_scroll_cancel(rvn_md_t* md, rvn_widget_t* widget, int* active) {
	if (!active || *active < 0) return;
	if (md && (uint32_t)*active < md->code_view_count) {
		md->code_views[*active].hbar.dragging = R_FALSE;
	}
	*active = -1;
	if (widget) rvn_widget_release_mouse(widget);
}

int rvn_md_code_scroll_wheel(rvn_md_t* md, float x, float y, float delta, int* hit) {
	uint32_t i;
	if (hit) *hit = R_FALSE;
	if (!md || delta == 0.0f) return R_FALSE;
	for (i = 0; i < md->code_view_count; i++) {
		rvn_md_code_view_t* cv = &md->code_views[i];
		if (cv->track.w <= 0.0f || !rvn_scrollbar_needed(&cv->hbar)) continue;
		if (!rvn_rect_contains(cv->box, x, y)) continue;
		if (hit) *hit = R_TRUE;
		return rvn_scrollbar_wheel(&cv->hbar, delta);
	}
	return R_FALSE;
}

const char* rvn_md_code_text(const rvn_md_t* md, int block_index, size_t* length) {
	const rvn_md_block_t* block;
	if (length) *length = 0;
	if (!md || block_index < 0 || (uint32_t)block_index >= md->block_count) return NULL;
	block = &md->blocks[block_index];
	if (block->type != RVN_MD_CODE_BLOCK) return NULL;
	if (length) *length = block->code_length;
	return md->text.data ? md->text.data + block->code_start : "";
}

int rvn_md_link_at(const rvn_md_t* md, float x, float y) {
	uint32_t i;
	for (i = 0; i < md->run_count; i++) {
		const rvn_md_run_t* run = &md->runs[i];
		if (run->link < 0) continue;
		if (x >= run->x && x < run->x + run->w && y >= run->line_y && y < run->line_y + run->line_h) return run->link;
	}
	return -1;
}

const char* rvn_md_link(const rvn_md_t* md, int link) {
	return link >= 0 && (uint32_t)link < md->link_count ? md->links[link] : NULL;
}

int rvn_md_link_count(const rvn_md_t* md) {
	return (int)md->link_count;
}

/* ---------------------------------------------------------------------------
 *  Selection (selectable labels): offsets into the text shown
 * ------------------------------------------------------------------------- */

/* (the numbers of the lists are added after the text by the layout: they are not selected) */
static int rvn_md_selectable(const rvn_md_t* md, const rvn_md_run_t* run) {
	return run->length > 0 && run->start < md->parsed_length;
}

int rvn_md_text_length(const rvn_md_t* md) {
	return (int)md->parsed_length;
}

const char* rvn_md_text(const rvn_md_t* md) {
	return md->text.data ? md->text.data : "";
}

/* Where an offset of a run is across. */
static float rvn_md_run_x(const rvn_md_t* md, const rvn_md_run_t* run, uint32_t offset) {
	rvn_font_t* font;
	if (offset <= run->start) return run->x;
	if (offset >= run->start + run->length) return run->x + run->w;
	font = rvn_font_resolve(run->font);
	if (!font) return run->x;
	return run->x + rvn_text_width(font, run->size, md->text.data + run->start, (int)(offset - run->start));
}

int rvn_md_offset_at(const rvn_md_t* md, float x, float y) {
	const rvn_md_run_t* line = NULL;
	const rvn_md_run_t* pick = NULL;
	float best = 1e30f;
	rvn_font_t* font;
	uint32_t i;
	/* the line under the point, else the nearest one */
	for (i = 0; i < md->run_count; i++) {
		const rvn_md_run_t* run = &md->runs[i];
		float distance;
		if (!rvn_md_selectable(md, run)) continue;
		distance = y < run->line_y ? run->line_y - y : (y >= run->line_y + run->line_h ? y - run->line_y - run->line_h + 0.001f : 0.0f);
		if (distance < best) {
			best = distance;
			line = run;
		}
	}
	if (!line) return 0;
	/* scrolled code block: convert visual x into layout coordinates */
	if (line->code_view >= 0 && (uint32_t)line->code_view < md->code_view_count) {
		x += md->code_views[line->code_view].hbar.offset;
	}
	/* on it, the run under the point, else the nearest one */
	best = 1e30f;
	for (i = 0; i < md->run_count; i++) {
		const rvn_md_run_t* run = &md->runs[i];
		float distance;
		if (!rvn_md_selectable(md, run) || fabsf(run->line_y - line->line_y) > 0.01f) continue;
		distance = x < run->x ? run->x - x : (x >= run->x + run->w ? x - run->x - run->w + 0.001f : 0.0f);
		if (distance < best) {
			best = distance;
			pick = run;
		}
	}
	/* (an x that is not a number is near nothing: the line itself) */
	if (!pick) pick = line;
	if (x <= pick->x) return (int)pick->start;
	if (x >= pick->x + pick->w) return (int)(pick->start + pick->length);
	font = rvn_font_resolve(pick->font);
	if (!font) return (int)pick->start;
	return (int)pick->start + rvn_text_offset_at(font, pick->size, md->text.data + pick->start, (int)pick->length, x - pick->x);
}

/*
 * What separates two runs that follow each other, in a copy: nothing in a
 * line, a tab between the cells of a table, nothing where a line was wrapped
 * (the space it was cut on ends the first run), a line break otherwise.
 */
static const char* rvn_md_between(const rvn_md_t* md, const rvn_md_run_t* a, const rvn_md_run_t* b) {
	uint32_t end = a->start + a->length, i;
	if (b->start > end) {
		for (i = end; i < b->start; i++) if (md->text.data[i] == '\n') return "\n";
	}
	if (fabsf(a->line_y - b->line_y) <= 0.01f) return b->x > a->x + a->w + 4.0f ? "\t" : "";
	if (end > a->start && md->text.data[end - 1] == ' ') return "";
	return "\n";
}

void rvn_md_paint_selection(const rvn_md_t* md, RPainter* painter, float ox, float oy, int from, int to, rvn_color_t color) {
	uint32_t i;
	if (from >= to) return;
	for (i = 0; i < md->run_count; i++) {
		const rvn_md_run_t* run = &md->runs[i];
		uint32_t start, end;
		float x0, x1;
		if (!rvn_md_selectable(md, run)) continue;
		start = rvn_maxi(from, (int)run->start);
		end = rvn_mini(to, (int)(run->start + run->length));
		if (start >= end) continue;
		x0 = rvn_md_run_x(md, run, start);
		x1 = rvn_md_run_x(md, run, end);
		if (run->code_view >= 0 && (uint32_t)run->code_view < md->code_view_count) {
			const rvn_md_code_view_t* cv = &md->code_views[run->code_view];
			float clip_l = cv->clip.x;
			float clip_r = cv->clip.x + cv->clip.w;
			x0 -= cv->drawn_scroll;
			x1 -= cv->drawn_scroll;
			if (x1 <= clip_l || x0 >= clip_r) continue;
			if (x0 < clip_l) x0 = clip_l;
			if (x1 > clip_r) x1 = clip_r;
		}
		rvn_paint_rect(painter, rvn_rect(ox + x0, oy + run->line_y, x1 - x0, run->line_h), color);
	}
}

static void rvn_md_append_between(const rvn_md_t* md, const rvn_md_run_t* a, const rvn_md_run_t* b, rvn_text_t* out) {
	uint32_t end = a->start + a->length, i;
	if (b->start > end) {
		int all_newlines = R_TRUE;
		for (i = end; i < b->start; i++) {
			if (md->text.data[i] != '\n') {
				all_newlines = R_FALSE;
				break;
			}
		}
		if (all_newlines) {
			rvn_text_append(out, md->text.data + end, (size_t)(b->start - end));
			return;
		}
	}
	rvn_text_add(out, rvn_md_between(md, a, b));
}

void rvn_md_selected_text(const rvn_md_t* md, int from, int to, rvn_text_t* out) {
	const rvn_md_run_t* previous = NULL;
	uint32_t i;
	for (i = 0; i < md->run_count; i++) {
		const rvn_md_run_t* run = &md->runs[i];
		int start, end;
		if (!rvn_md_selectable(md, run)) continue;
		start = rvn_maxi(from, (int)run->start);
		end = rvn_mini(to, (int)(run->start + run->length));
		if (start >= end) continue;
		if (previous) rvn_md_append_between(md, previous, run, out);
		rvn_text_append(out, md->text.data + start, (size_t)(end - start));
		previous = run;
	}
	if (!out->data) rvn_text_append(out, "", 0);
}

void rvn_md_paragraph_at(const rvn_md_t* md, int offset, int* from, int* to) {
	int at = -1, first, last, i;
	for (i = 0; i < (int)md->run_count && at < 0; i++) {
		const rvn_md_run_t* run = &md->runs[i];
		if (rvn_md_selectable(md, run) && offset >= (int)run->start && offset <= (int)(run->start + run->length)) at = i;
	}
	if (at < 0) {
		*from = *to = offset;
		return;
	}
	/* the runs on both sides, until a line break */
	first = last = at;
	for (i = at - 1; i >= 0; i--) {
		if (!rvn_md_selectable(md, &md->runs[i])) continue;
		if (rvn_md_between(md, &md->runs[i], &md->runs[first])[0] == '\n') break;
		first = i;
	}
	for (i = at + 1; i < (int)md->run_count; i++) {
		if (!rvn_md_selectable(md, &md->runs[i])) continue;
		if (rvn_md_between(md, &md->runs[last], &md->runs[i])[0] == '\n') break;
		last = i;
	}
	*from = (int)md->runs[first].start;
	*to = (int)(md->runs[last].start + md->runs[last].length);
}

void rvn_md_plain_text(const rvn_md_t* md, rvn_text_t* out) {
	uint32_t b, s;
	for (b = 0; b < md->block_count; b++) {
		const rvn_md_block_t* block = &md->blocks[b];
		if (b > 0) rvn_text_append(out, "\n", 1);
		if (block->type == RVN_MD_CODE_BLOCK && md->mermaid && block->diagram >= 0) {
			/* a diagram: what it is, then its text */
			rvn_mm_summary(md->diagrams[block->diagram].mm, out);
			rvn_text_append(out, "\n", 1);
			rvn_text_append(out, md->text.data + block->code_start, block->code_length);
		} else if (block->type == RVN_MD_CODE_BLOCK) {
			rvn_text_append(out, md->text.data + block->code_start, block->code_length);
		} else if (block->type == RVN_MD_TABLE) {
			uint32_t c, cells = (uint32_t)block->columns * block->rows;
			for (c = 0; c < cells; c++) {
				const rvn_md_cell_t* cell = &md->cells[block->first_cell + c];
				if (c > 0) rvn_text_append(out, c % block->columns ? "\t" : "\n", 1);
				for (s = 0; s < cell->span_count; s++) {
					const rvn_md_span_t* span = &md->spans[cell->first_span + s];
					rvn_text_append(out, md->text.data + span->start, span->length);
				}
			}
		} else {
			for (s = 0; s < block->span_count; s++) {
				const rvn_md_span_t* span = &md->spans[block->first_span + s];
				rvn_text_append(out, md->text.data + span->start, span->length);
				if (span->flags & RVN_MD_BREAK) rvn_text_append(out, "\n", 1);
			}
		}
	}
	if (!out->data) rvn_text_append(out, "", 0);
}

/* ---------------------------------------------------------------------------
 *  The parsed blocks, read by the rich text editor (widgets/rich_text_doc.c)
 * ------------------------------------------------------------------------- */

int rvn_md_block_count(const rvn_md_t* md) {
	return md ? (int)md->block_count : 0;
}

int rvn_md_block_info(const rvn_md_t* md, int index, rvn_md_block_info_t* info) {
	const rvn_md_block_t* block;
	memset(info, 0, sizeof(*info));
	if (!md || index < 0 || (uint32_t)index >= md->block_count) return R_FALSE;
	block = &md->blocks[index];
	switch (block->type) {
		case RVN_MD_HEADING: info->type = RVN_MD_INFO_HEADING; break;
		case RVN_MD_CODE_BLOCK: info->type = RVN_MD_INFO_CODE; break;
		case RVN_MD_RULE: info->type = RVN_MD_INFO_RULE; break;
		case RVN_MD_TABLE: info->type = RVN_MD_INFO_TABLE; break;
		case RVN_MD_IMAGE: info->type = RVN_MD_INFO_IMAGE; break;
		default: info->type = RVN_MD_INFO_PARAGRAPH; break;
	}
	info->level = block->level;
	info->quote = block->quote;
	info->list = block->list;
	info->marker = block->marker == RVN_MD_BULLET || block->marker == RVN_MD_TASK || block->marker == RVN_MD_TASK_DONE ? 1
		: (block->marker == RVN_MD_NUMBER ? 2 : 0);
	info->number = block->number;
	if (block->type == RVN_MD_CODE_BLOCK) {
		info->code = md->text.data + block->code_start;
		info->code_length = (int)block->code_length;
	}
	if (block->type == RVN_MD_TABLE) {
		info->columns = block->columns;
		info->rows = (int)block->rows;
	} else {
		info->span_count = (int)block->span_count;
	}
	return R_TRUE;
}

int rvn_md_block_span(const rvn_md_t* md, int index, int cell, int span, const char** text, int* length, uint32_t* flags, const char** link) {
	const rvn_md_block_t* block;
	const rvn_md_span_t* s;
	uint32_t first, count;
	if (!md || index < 0 || (uint32_t)index >= md->block_count) return -1;
	block = &md->blocks[index];
	if (block->type == RVN_MD_TABLE) {
		if (cell < 0 || (uint32_t)cell >= (uint32_t)block->columns * block->rows) return -1;
		first = md->cells[block->first_cell + (uint32_t)cell].first_span;
		count = md->cells[block->first_cell + (uint32_t)cell].span_count;
	} else {
		first = block->first_span;
		count = block->span_count;
	}
	if (span < 0) return (int)count;
	if ((uint32_t)span >= count) return -1;
	s = &md->spans[first + (uint32_t)span];
	if (text) *text = md->text.data + s->start;
	if (length) *length = (int)s->length;
	if (flags) *flags = s->flags;
	if (link) *link = s->link >= 0 ? md->links[s->link] : NULL;
	return (int)count;
}
