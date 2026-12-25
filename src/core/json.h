/**
 * Raven - core/json.h
 * A small JSON reader (core/json.c): the text read into a tree of values
 * kept in one arena, released at once. Made for the Lottie files of
 * render/lottie.c, usable by anything else inside Raven.
 *
 * It reads RFC 8259 JSON (strings with their escapes and surrogate pairs,
 * numbers read without the locale) and never fails otherwise than by
 * returning NULL: any text, however broken or hostile, is read in a time
 * bounded by its size, and nested no deeper than RVN_JSON_MAX_DEPTH.
 */

#ifndef RVN_JSON_H
#define RVN_JSON_H

#include "base.h"

/** Deepest nesting of arrays and objects read; deeper is an error. */
#define RVN_JSON_MAX_DEPTH 256

typedef enum rvn_json_type_t {
	RVN_JSON_NULL,
	RVN_JSON_FALSE,
	RVN_JSON_TRUE,
	RVN_JSON_NUMBER,
	RVN_JSON_STRING,
	RVN_JSON_ARRAY,
	RVN_JSON_OBJECT
} rvn_json_type_t;

typedef struct rvn_json_t {
	rvn_json_type_t type;
	/** The value of a number (also 1 for true, 0 for false and null). */
	double number;
	/** A string, decoded and null-terminated (it may hold '\0' itself: see `length`); NULL for the other types. */
	const char* string;
	/** Bytes of the string; values of an array or an object. */
	uint32_t length;
	/** The name of the value in the object it is in (NULL in an array). */
	const char* key;
	/** First value of an array or an object, and the value after this one in its parent. */
	struct rvn_json_t* child;
	struct rvn_json_t* next;
} rvn_json_t;

typedef struct rvn_json_doc_t {
	rvn_arena_t arena;
	rvn_json_t* root;
} rvn_json_doc_t;

/**
 * Reads `size` bytes of JSON (a byte order mark is skipped). Returns NULL
 * when the text is not JSON, with the reason and its byte in `error` (may be
 * NULL, else at least 128 bytes). Release with rvn_json_free.
 */
rvn_json_doc_t* rvn_json_parse(const char* text, size_t size, char* error, size_t error_size);
void rvn_json_free(rvn_json_doc_t* doc);

/** The value named `key` in an object (the first one), or NULL (also when `object` is NULL or no object). */
const rvn_json_t* rvn_json_get(const rvn_json_t* object, const char* key);
/** The value at `index` in an array, or NULL. */
const rvn_json_t* rvn_json_at(const rvn_json_t* array, uint32_t index);
/** The number of a number, a boolean, else `fallback`. */
double rvn_json_number(const rvn_json_t* value, double fallback);
/** The text of a string, else `fallback`. */
const char* rvn_json_string(const rvn_json_t* value, const char* fallback);
/** R_TRUE for an array, an object, a number other than 0, true. */
int rvn_json_truthy(const rvn_json_t* value);

#endif
