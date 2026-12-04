/**
 * Raven - core/json.c
 * A small JSON reader: see json.h.
 *
 * A recursive descent bounded by RVN_JSON_MAX_DEPTH. The values and their
 * strings go to one arena. Numbers are read here rather than by strtod,
 * whose decimal point follows the locale of the application.
 */

#include "json.h"

#include <math.h>
#include <stdio.h>

typedef struct rvn_json_reader_t {
	const char* c;
	const char* end;
	const char* start;
	rvn_arena_t* arena;
	const char* error;
	const char* error_at;
} rvn_json_reader_t;

static int rvn_json_fail(rvn_json_reader_t* r, const char* message) {
	if (!r->error) {
		r->error = message;
		r->error_at = r->c;
	}
	return R_FALSE;
}

static void rvn_json_space(rvn_json_reader_t* r) {
	while (r->c < r->end && (*r->c == ' ' || *r->c == '\t' || *r->c == '\n' || *r->c == '\r')) r->c++;
}

static int rvn_json_hex4(rvn_json_reader_t* r, uint32_t* out) {
	uint32_t value = 0;
	int i;
	if (r->end - r->c < 4) return rvn_json_fail(r, "short \\u escape");
	for (i = 0; i < 4; i++) {
		char h = r->c[i];
		value <<= 4;
		if (h >= '0' && h <= '9') value |= (uint32_t)(h - '0');
		else if (h >= 'a' && h <= 'f') value |= (uint32_t)(h - 'a' + 10);
		else if (h >= 'A' && h <= 'F') value |= (uint32_t)(h - 'A' + 10);
		else return rvn_json_fail(r, "bad \\u escape");
	}
	r->c += 4;
	*out = value;
	return R_TRUE;
}

static size_t rvn_json_put_utf8(char* out, uint32_t code) {
	if (code < 0x80) {
		out[0] = (char)code;
		return 1;
	}
	if (code < 0x800) {
		out[0] = (char)(0xC0 | (code >> 6));
		out[1] = (char)(0x80 | (code & 0x3F));
		return 2;
	}
	if (code < 0x10000) {
		out[0] = (char)(0xE0 | (code >> 12));
		out[1] = (char)(0x80 | ((code >> 6) & 0x3F));
		out[2] = (char)(0x80 | (code & 0x3F));
		return 3;
	}
	out[0] = (char)(0xF0 | (code >> 18));
	out[1] = (char)(0x80 | ((code >> 12) & 0x3F));
	out[2] = (char)(0x80 | ((code >> 6) & 0x3F));
	out[3] = (char)(0x80 | (code & 0x3F));
	return 4;
}

/* A string, the reader on its opening quote. Its decoded text is never longer than its source. */
static int rvn_json_string_value(rvn_json_reader_t* r, const char** text, uint32_t* length) {
	const char* from;
	char* out;
	size_t n = 0;
	r->c++;
	from = r->c;
	/* the closing quote first: the size of the copy */
	while (r->c < r->end && *r->c != '"') {
		if (*r->c == '\\') r->c++;
		r->c++;
	}
	if (r->c >= r->end) return rvn_json_fail(r, "unterminated string");
	if ((size_t)(r->c - from) > 0x7FFFFFFFu) return rvn_json_fail(r, "string too long");
	out = (char*)rvn_arena_alloc(r->arena, (size_t)(r->c - from) + 1);
	r->c = from;
	while (*r->c != '"') {
		unsigned char ch = (unsigned char)*r->c;
		if (ch < 0x20) return rvn_json_fail(r, "control character in a string");
		if (ch != '\\') {
			out[n++] = (char)ch;
			r->c++;
			continue;
		}
		r->c++;
		switch (*r->c++) {
			case '"': out[n++] = '"'; break;
			case '\\': out[n++] = '\\'; break;
			case '/': out[n++] = '/'; break;
			case 'b': out[n++] = '\b'; break;
			case 'f': out[n++] = '\f'; break;
			case 'n': out[n++] = '\n'; break;
			case 'r': out[n++] = '\r'; break;
			case 't': out[n++] = '\t'; break;
			case 'u': {
				uint32_t code, low;
				if (!rvn_json_hex4(r, &code)) return R_FALSE;
				if (code >= 0xD800 && code <= 0xDBFF && r->end - r->c >= 6 && r->c[0] == '\\' && r->c[1] == 'u') {
					const char* back = r->c;
					r->c += 2;
					if (!rvn_json_hex4(r, &low)) return R_FALSE;
					if (low >= 0xDC00 && low <= 0xDFFF) code = 0x10000 + ((code - 0xD800) << 10) + (low - 0xDC00);
					else r->c = back;
				}
				/* (a lone surrogate: the replacement character; 3 bytes, from 6 of source) */
				if (code >= 0xD800 && code <= 0xDFFF) code = 0xFFFD;
				n += rvn_json_put_utf8(out + n, code);
				break;
			}
			default:
				r->c--;
				return rvn_json_fail(r, "bad escape in a string");
		}
	}
	r->c++;
	out[n] = '\0';
	*text = out;
	*length = (uint32_t)n;
	return R_TRUE;
}

static int rvn_json_number_value(rvn_json_reader_t* r, double* out) {
	double value = 0.0, fraction = 0.0, scale = 1.0;
	int negative = R_FALSE, exponent = 0, exp_negative = R_FALSE, digits = 0;
	if (r->c < r->end && *r->c == '-') {
		negative = R_TRUE;
		r->c++;
	}
	while (r->c < r->end && *r->c >= '0' && *r->c <= '9') {
		value = value * 10.0 + (double)(*r->c - '0');
		r->c++;
		digits++;
	}
	if (!digits) return rvn_json_fail(r, "bad number");
	if (r->c < r->end && *r->c == '.') {
		r->c++;
		digits = 0;
		while (r->c < r->end && *r->c >= '0' && *r->c <= '9') {
			/* (digits past what a double holds change nothing) */
			if (digits < 30) {
				scale *= 0.1;
				fraction += (double)(*r->c - '0') * scale;
			}
			r->c++;
			digits++;
		}
		if (!digits) return rvn_json_fail(r, "bad number");
		value += fraction;
	}
	if (r->c < r->end && (*r->c == 'e' || *r->c == 'E')) {
		r->c++;
		if (r->c < r->end && (*r->c == '+' || *r->c == '-')) exp_negative = *r->c++ == '-';
		digits = 0;
		while (r->c < r->end && *r->c >= '0' && *r->c <= '9') {
			if (exponent < 10000) exponent = exponent * 10 + (*r->c - '0');
			r->c++;
			digits++;
		}
		if (!digits) return rvn_json_fail(r, "bad number");
		value *= pow(10.0, exp_negative ? -(double)exponent : (double)exponent);
	}
	*out = negative ? -value : value;
	return R_TRUE;
}

static int rvn_json_literal(rvn_json_reader_t* r, const char* word, size_t length) {
	if ((size_t)(r->end - r->c) < length || memcmp(r->c, word, length) != 0) return rvn_json_fail(r, "unexpected character");
	r->c += length;
	return R_TRUE;
}

static rvn_json_t* rvn_json_new(rvn_json_reader_t* r, rvn_json_type_t type) {
	rvn_json_t* value = (rvn_json_t*)rvn_arena_alloc(r->arena, sizeof(rvn_json_t));
	memset(value, 0, sizeof(*value));
	value->type = type;
	return value;
}

static rvn_json_t* rvn_json_value(rvn_json_reader_t* r, int depth) {
	rvn_json_t* value;
	rvn_json_space(r);
	if (r->c >= r->end) {
		rvn_json_fail(r, "unexpected end");
		return NULL;
	}
	switch (*r->c) {
		case '{':
		case '[': {
			int object = *r->c == '{';
			char close = object ? '}' : ']';
			rvn_json_t* last = NULL;
			if (depth >= RVN_JSON_MAX_DEPTH) {
				rvn_json_fail(r, "nested too deep");
				return NULL;
			}
			value = rvn_json_new(r, object ? RVN_JSON_OBJECT : RVN_JSON_ARRAY);
			r->c++;
			rvn_json_space(r);
			if (r->c < r->end && *r->c == close) {
				r->c++;
				return value;
			}
			for (;;) {
				const char* key = NULL;
				uint32_t key_length;
				rvn_json_t* item;
				if (object) {
					rvn_json_space(r);
					if (r->c >= r->end || *r->c != '"') {
						rvn_json_fail(r, "expected a name");
						return NULL;
					}
					if (!rvn_json_string_value(r, &key, &key_length)) return NULL;
					rvn_json_space(r);
					if (r->c >= r->end || *r->c != ':') {
						rvn_json_fail(r, "expected ':'");
						return NULL;
					}
					r->c++;
				}
				item = rvn_json_value(r, depth + 1);
				if (!item) return NULL;
				item->key = key;
				if (last) last->next = item;
				else value->child = item;
				last = item;
				if (value->length < 0xFFFFFFFFu) value->length++;
				rvn_json_space(r);
				if (r->c < r->end && *r->c == ',') {
					r->c++;
					continue;
				}
				if (r->c < r->end && *r->c == close) {
					r->c++;
					return value;
				}
				rvn_json_fail(r, object ? "expected ',' or '}'" : "expected ',' or ']'");
				return NULL;
			}
		}
		case '"':
			value = rvn_json_new(r, RVN_JSON_STRING);
			if (!rvn_json_string_value(r, &value->string, &value->length)) return NULL;
			return value;
		case 't':
			if (!rvn_json_literal(r, "true", 4)) return NULL;
			value = rvn_json_new(r, RVN_JSON_TRUE);
			value->number = 1.0;
			return value;
		case 'f':
			if (!rvn_json_literal(r, "false", 5)) return NULL;
			return rvn_json_new(r, RVN_JSON_FALSE);
		case 'n':
			if (!rvn_json_literal(r, "null", 4)) return NULL;
			return rvn_json_new(r, RVN_JSON_NULL);
		default: {
			double number;
			if (*r->c != '-' && (*r->c < '0' || *r->c > '9')) {
				rvn_json_fail(r, "unexpected character");
				return NULL;
			}
			if (!rvn_json_number_value(r, &number)) return NULL;
			value = rvn_json_new(r, RVN_JSON_NUMBER);
			/* (1e999 is no number a file means) */
			value->number = isfinite(number) ? number : 0.0;
			return value;
		}
	}
}

rvn_json_doc_t* rvn_json_parse(const char* text, size_t size, char* error, size_t error_size) {
	rvn_json_reader_t r;
	rvn_json_doc_t* doc;
	if (error && error_size) error[0] = '\0';
	if (!text) {
		if (error && error_size) snprintf(error, error_size, "no text");
		return NULL;
	}
	memset(&r, 0, sizeof(r));
	doc = (rvn_json_doc_t*)rvn_calloc(sizeof(rvn_json_doc_t));
	rvn_arena_init(&doc->arena, 65536);
	r.start = text;
	r.c = text;
	r.end = text + size;
	r.arena = &doc->arena;
	if (size >= 3 && (uint8_t)text[0] == 0xEF && (uint8_t)text[1] == 0xBB && (uint8_t)text[2] == 0xBF) r.c += 3;
	doc->root = rvn_json_value(&r, 0);
	if (doc->root) {
		rvn_json_space(&r);
		/* (a '\0' at the end, as files read whole have, is no garbage) */
		while (r.c < r.end && *r.c == '\0') r.c++;
		if (r.c < r.end) {
			rvn_json_fail(&r, "text after the value");
			doc->root = NULL;
		}
	}
	if (!doc->root) {
		if (error && error_size)
			snprintf(error, error_size, "%s at byte %lu", r.error ? r.error : "not JSON", (unsigned long)(r.error_at ? r.error_at - text : 0));
		rvn_json_free(doc);
		return NULL;
	}
	return doc;
}

void rvn_json_free(rvn_json_doc_t* doc) {
	if (!doc) return;
	rvn_arena_free(&doc->arena);
	rvn_free(doc);
}

const rvn_json_t* rvn_json_get(const rvn_json_t* object, const char* key) {
	const rvn_json_t* item;
	if (!object || object->type != RVN_JSON_OBJECT || !key) return NULL;
	for (item = object->child; item; item = item->next)
		if (item->key && strcmp(item->key, key) == 0) return item;
	return NULL;
}

const rvn_json_t* rvn_json_at(const rvn_json_t* array, uint32_t index) {
	const rvn_json_t* item;
	if (!array || (array->type != RVN_JSON_ARRAY && array->type != RVN_JSON_OBJECT)) return NULL;
	for (item = array->child; item && index > 0; item = item->next) index--;
	return item;
}

double rvn_json_number(const rvn_json_t* value, double fallback) {
	if (!value) return fallback;
	if (value->type == RVN_JSON_NUMBER || value->type == RVN_JSON_TRUE || value->type == RVN_JSON_FALSE) return value->number;
	return fallback;
}

const char* rvn_json_string(const rvn_json_t* value, const char* fallback) {
	return value && value->type == RVN_JSON_STRING ? value->string : fallback;
}

int rvn_json_truthy(const rvn_json_t* value) {
	if (!value) return R_FALSE;
	switch (value->type) {
		case RVN_JSON_TRUE:
		case RVN_JSON_ARRAY:
		case RVN_JSON_OBJECT: return R_TRUE;
		case RVN_JSON_NUMBER: return value->number != 0.0;
		default: return R_FALSE;
	}
}
