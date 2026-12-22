/**
 * Raven fuzzers - regular expressions (core/regex.c). The first byte holds
 * the options, then come the pattern, a 0 byte, the text, a 0 byte and the
 * replacement.
 *
 * Invariants: an error comes with its message; the matches are inside the
 * text, never empty, one after the other; the groups are inside the match,
 * and what the replacement gives has the length it says.
 */

#include "fuzz.h"
#include "../../src/core/regex.h"

#include <string.h>

int LLVMFuzzerInitialize(int* argc, char*** argv) {
	(void)argc;
	(void)argv;
	return 0;
}

static uint32_t fuzz_fold(uint32_t c) {
	return c >= 'A' && c <= 'Z' ? c + 32u : c;
}

int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
	const char* pattern;
	const char* text;
	const char* cut;
	const char* error = "";
	char replacement[256];
	size_t left, pattern_length, text_length;
	rvn_regex_t* regex;
	rvn_regex_match_t match;
	int options, at = 0, count = 0, g;
	if (size < 1 || size > 8192) return 0;
	options = data[0];
	pattern = (const char*)data + 1;
	left = size - 1;
	cut = (const char*)memchr(pattern, 0, left);
	pattern_length = cut ? (size_t)(cut - pattern) : left;
	text = cut ? cut + 1 : pattern + left;
	left = cut ? left - pattern_length - 1 : 0;
	cut = (const char*)memchr(text, 0, left);
	text_length = cut ? (size_t)(cut - text) : left;
	left = cut ? left - text_length - 1 : 0;
	if (left > sizeof(replacement) - 1) left = sizeof(replacement) - 1;
	if (left) memcpy(replacement, cut + 1, left);
	replacement[left] = 0;

	regex = rvn_regex_compile(pattern, (int)pattern_length, (options & 1) ? fuzz_fold : NULL, options & 2, &error);
	FUZZ_CHECK(regex ? error == NULL : error != NULL && error[0]);
	if (!regex) return 0;
	while (count++ < 200 && rvn_regex_search(regex, text, (int)text_length, at, &match)) {
		char* out;
		int length;
		FUZZ_CHECK(match.start[0] >= at && match.end[0] > match.start[0] && match.end[0] <= (int)text_length);
		for (g = 1; g < RVN_REGEX_GROUPS; g++) {
			FUZZ_CHECK((match.start[g] < 0) == (match.end[g] < 0));
			if (match.start[g] >= 0) FUZZ_CHECK(match.start[g] >= match.start[0] && match.end[g] >= match.start[g] && match.end[g] <= match.end[0]);
		}
		out = rvn_regex_expand(replacement, text, &match, &length);
		FUZZ_CHECK(length >= 0 && strlen(out) <= (size_t)length);
		rvn_free(out);
		at = match.end[0];
	}
	rvn_regex_free(regex);
	return 0;
}
