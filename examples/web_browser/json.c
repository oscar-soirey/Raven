/**
 * Raven example - web_browser
 * A small JSON reader: enough for the files of Chrome (Bookmarks, Local
 * State). Strings are given in UTF-8, \u escapes and surrogate pairs included.
 */

#include "browser.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* deeper than this is not a file of Chrome */
#define JSON_MAX_DEPTH 128

typedef struct Reader {
	const char* p;
	const char* end;
	int failed;
} Reader;

static void skip_space(Reader* r) {
	while (r->p < r->end && (*r->p == ' ' || *r->p == '\t' || *r->p == '\n' || *r->p == '\r')) r->p++;
}

static int hex4(const char* p, unsigned* out) {
	unsigned value = 0;
	int i;
	for (i = 0; i < 4; i++) {
		char c = p[i];
		value <<= 4;
		if (c >= '0' && c <= '9') value |= (unsigned)(c - '0');
		else if (c >= 'a' && c <= 'f') value |= (unsigned)(c - 'a' + 10);
		else if (c >= 'A' && c <= 'F') value |= (unsigned)(c - 'A' + 10);
		else return 0;
	}
	*out = value;
	return 1;
}

static size_t put_utf8(char* out, unsigned code) {
	if (code < 0x80) { out[0] = (char)code; return 1; }
	if (code < 0x800) { out[0] = (char)(0xC0 | (code >> 6)); out[1] = (char)(0x80 | (code & 0x3F)); return 2; }
	if (code < 0x10000) {
		out[0] = (char)(0xE0 | (code >> 12)); out[1] = (char)(0x80 | ((code >> 6) & 0x3F)); out[2] = (char)(0x80 | (code & 0x3F));
		return 3;
	}
	out[0] = (char)(0xF0 | (code >> 18)); out[1] = (char)(0x80 | ((code >> 12) & 0x3F));
	out[2] = (char)(0x80 | ((code >> 6) & 0x3F)); out[3] = (char)(0x80 | (code & 0x3F));
	return 4;
}

/* After the opening quote. The text is never longer than the escaped one. */
static char* read_string(Reader* r) {
	const char* start = r->p;
	char* out;
	size_t n = 0;
	while (r->p < r->end && *r->p != '"') r->p += (*r->p == '\\' && r->p + 1 < r->end) ? 2 : 1;
	if (r->p >= r->end) {
		r->failed = 1;
		return NULL;
	}
	out = (char*)malloc((size_t)(r->p - start) + 1);
	if (!out) {
		r->failed = 1;
		return NULL;
	}
	r->p = start;
	while (*r->p != '"') {
		char c = *r->p++;
		if (c != '\\') {
			out[n++] = c;
			continue;
		}
		c = *r->p++;
		switch (c) {
			case 'n': out[n++] = '\n'; break;
			case 't': out[n++] = '\t'; break;
			case 'r': out[n++] = '\r'; break;
			case 'b': out[n++] = '\b'; break;
			case 'f': out[n++] = '\f'; break;
			case 'u': {
				unsigned code, low;
				if (r->end - r->p < 4 || !hex4(r->p, &code)) {
					r->failed = 1;
					free(out);
					return NULL;
				}
				r->p += 4;
				if (code >= 0xD800 && code < 0xDC00 && r->end - r->p >= 6 && r->p[0] == '\\' && r->p[1] == 'u' && hex4(r->p + 2, &low) && low >= 0xDC00 && low < 0xE000) {
					code = 0x10000 + ((code - 0xD800) << 10) + (low - 0xDC00);
					r->p += 6;
				}
				/* (6 escaped bytes give at most 4) */
				n += put_utf8(out + n, code);
				break;
			}
			default: out[n++] = c; break;
		}
	}
	r->p++;
	out[n] = '\0';
	return out;
}

static int read_value(Reader* r, Json* value, int depth);
static void free_members(Json* value);

static int append(Json* value, Json* item, char* key) {
	Json* items = (Json*)realloc(value->items, (size_t)(value->count + 1) * sizeof(Json));
	if (!items) return 0;
	value->items = items;
	if (value->type == JSON_OBJECT) {
		char** keys = (char**)realloc(value->keys, (size_t)(value->count + 1) * sizeof(char*));
		if (!keys) return 0;
		value->keys = keys;
		keys[value->count] = key;
	}
	value->items[value->count++] = *item;
	return 1;
}

static int read_container(Reader* r, Json* value, int depth, char close) {
	r->p++;
	skip_space(r);
	if (r->p < r->end && *r->p == close) {
		r->p++;
		return 1;
	}
	for (;;) {
		Json item;
		char* key = NULL;
		skip_space(r);
		if (close == '}') {
			if (r->p >= r->end || *r->p != '"') return 0;
			r->p++;
			key = read_string(r);
			skip_space(r);
			if (!key || r->p >= r->end || *r->p != ':') {
				free(key);
				return 0;
			}
			r->p++;
		}
		memset(&item, 0, sizeof(item));
		if (!read_value(r, &item, depth + 1) || !append(value, &item, key)) {
			/* item is on the stack: only what it holds is freed */
			free(key);
			free_members(&item);
			return 0;
		}
		skip_space(r);
		if (r->p < r->end && *r->p == ',') {
			r->p++;
			continue;
		}
		if (r->p < r->end && *r->p == close) {
			r->p++;
			return 1;
		}
		return 0;
	}
}

static int read_value(Reader* r, Json* value, int depth) {
	skip_space(r);
	if (r->p >= r->end || depth > JSON_MAX_DEPTH) return 0;
	switch (*r->p) {
		case '{': value->type = JSON_OBJECT; return read_container(r, value, depth, '}');
		case '[': value->type = JSON_ARRAY; return read_container(r, value, depth, ']');
		case '"':
			r->p++;
			value->type = JSON_STRING;
			value->string = read_string(r);
			return value->string != NULL;
		case 't': case 'f': case 'n': {
			const char* word = *r->p == 't' ? "true" : (*r->p == 'f' ? "false" : "null");
			size_t length = strlen(word);
			if ((size_t)(r->end - r->p) < length || strncmp(r->p, word, length) != 0) return 0;
			r->p += length;
			value->type = word[0] == 'n' ? JSON_NULL : JSON_BOOL;
			value->number = word[0] == 't' ? 1.0 : 0.0;
			return 1;
		}
		default: {
			char number[64];
			size_t n = 0;
			while (r->p < r->end && n + 1 < sizeof(number) && strchr("+-.eE0123456789", *r->p)) number[n++] = *r->p++;
			if (n == 0) return 0;
			number[n] = '\0';
			value->type = JSON_NUMBER;
			value->number = strtod(number, NULL);
			return 1;
		}
	}
}

/* Frees what a value holds, not the value. */
static void free_members(Json* value) {
	int i;
	for (i = 0; i < value->count; i++) {
		free_members(&value->items[i]);
		if (value->keys) free(value->keys[i]);
	}
	free(value->items);
	free(value->keys);
	free(value->string);
	memset(value, 0, sizeof(*value));
}

Json* json_parse(const char* text, size_t length) {
	Reader r;
	Json* value = (Json*)calloc(1, sizeof(Json));
	if (!value || !text) {
		free(value);
		return NULL;
	}
	r.p = text;
	r.end = text + length;
	r.failed = 0;
	/* a byte order mark */
	if (length >= 3 && (unsigned char)text[0] == 0xEF && (unsigned char)text[1] == 0xBB && (unsigned char)text[2] == 0xBF) r.p += 3;
	if (!read_value(&r, value, 0) || r.failed) {
		free_members(value);
		free(value);
		return NULL;
	}
	return value;
}

void json_free(Json* value) {
	if (!value) return;
	free_members(value);
	free(value);
}

const Json* json_get(const Json* object, const char* key) {
	int i;
	if (!object || object->type != JSON_OBJECT) return NULL;
	for (i = 0; i < object->count; i++) {
		if (object->keys[i] && strcmp(object->keys[i], key) == 0) return &object->items[i];
	}
	return NULL;
}

const char* json_get_string(const Json* object, const char* key, const char* fallback) {
	const Json* value = json_get(object, key);
	return value && value->type == JSON_STRING ? value->string : fallback;
}

int json_quote(const char* text, char* out, size_t size) {
	static const char hex[] = "0123456789abcdef";
	size_t n = 0;
	const unsigned char* p;
	if (size < 3) return -1;
	out[n++] = '"';
	for (p = (const unsigned char*)(text ? text : ""); *p; p++) {
		char escape = 0;
		if (n + 8 >= size) return -1;
		switch (*p) {
			case '"': escape = '"'; break;
			case '\\': escape = '\\'; break;
			case '\n': escape = 'n'; break;
			case '\r': escape = 'r'; break;
			case '\t': escape = 't'; break;
			default: break;
		}
		if (escape) {
			out[n++] = '\\';
			out[n++] = escape;
		} else if (*p < 0x20 || *p == '<' || *p == '>' || *p == '&') {
			/* < > & escaped too: the text may end up in a script of a page */
			out[n++] = '\\'; out[n++] = 'u'; out[n++] = '0'; out[n++] = '0';
			out[n++] = hex[*p >> 4]; out[n++] = hex[*p & 15];
		} else {
			out[n++] = (char)*p;
		}
	}
	out[n++] = '"';
	out[n] = '\0';
	return (int)n;
}
