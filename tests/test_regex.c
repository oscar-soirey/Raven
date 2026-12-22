/**
 * Raven tests - regular expressions (core/regex.c): what they find, what
 * they refuse, what replaces a match, and that no pattern takes forever.
 */

#include "test.h"
#include "../src/core/regex.h"

#include <stdlib.h>
#include <time.h>

static uint32_t lower(uint32_t c) {
	if (c >= 'A' && c <= 'Z') return c + 32u;
	return (c >= 0xC0u && c <= 0xDEu && c != 0xD7u) ? c + 32u : c;
}

/* The matches of a line, as "[one][two]"; "error: ..." for a pattern that is not valid. */
static const char* find_all(const char* pattern, const char* text, int ignore_case, int whole) {
	static char out[1024];
	const char* error = NULL;
	rvn_regex_t* regex = rvn_regex_compile(pattern, (int)strlen(pattern), ignore_case ? lower : NULL, whole, &error);
	rvn_regex_match_t match;
	int at = 0, length = (int)strlen(text);
	size_t used = 0;
	out[0] = 0;
	if (!regex) {
		snprintf(out, sizeof(out), "error: %s", error ? error : "?");
		return out;
	}
	while (rvn_regex_search(regex, text, length, at, &match)) {
		CHECK(match.start[0] >= at && match.end[0] > match.start[0] && match.end[0] <= length);
		used += (size_t)snprintf(out + used, sizeof(out) - used, "[%.*s]", match.end[0] - match.start[0], text + match.start[0]);
		at = match.end[0];
	}
	rvn_regex_free(regex);
	return out;
}

#define FIND(pattern, text, expected) CHECK_STR(find_all(pattern, text, 0, 0), expected)

static void test_matches(void) {
	FIND("cat", "a cat, a cot, cats", "[cat][cat]");
	FIND("c.t", "a cat, a cot, ct", "[cat][cot]");
	FIND("c[ao]t", "cat cot cut", "[cat][cot]");
	FIND("c[^ao]t", "cat cot cut", "[cut]");
	FIND("[a-c]+", "abcd cab", "[abc][cab]");
	FIND("[]x]+", "a]x]b", "[]x]]");
	FIND("[a-]+", "a-b-", "[a-][-]");
	FIND("[\\d.]+", "v1.25 b", "[1.25]");
	FIND("[^\\s,]+", "ab, c d", "[ab][c][d]");
	FIND("\\d+", "12 a 345", "[12][345]");
	FIND("\\w+", "caf\xC3\xA9 au_lait!", "[caf\xC3\xA9][au_lait]");
	FIND("\\W+", "a, b", "[, ]");
	FIND("\\S+", "a  b", "[a][b]");
	FIND("a\\.b", "a.b axb", "[a.b]");
	FIND("\\x41\\u00e9", "A\xC3\xA9", "[A\xC3\xA9]");
	FIND("a\\tb", "a\tb", "[a\tb]");
	FIND(".", "\xC3\xA9\xE2\x82\xAC", "[\xC3\xA9][\xE2\x82\xAC]");
	FIND("[\xC3\xA0-\xC3\xBF]+", "a\xC3\xA9\xC3\xA8z", "[\xC3\xA9\xC3\xA8]");
	/* places */
	FIND("^a", "aaa", "[a]");
	FIND("a$", "aaa", "[a]");
	FIND("^$", "", "");
	FIND("\\bcat\\b", "cat cats concat cat", "[cat][cat]");
	FIND("\\Bcat", "cat concat", "[cat]");
	/* repeated */
	FIND("a*", "baac", "[aa]");
	FIND("a?b", "ab b aab", "[ab][b][ab]");
	FIND("a{2}", "aaaaa", "[aa][aa]");
	FIND("a{2,}", "a aa aaaa", "[aa][aaaa]");
	FIND("a{1,2}", "aaa", "[aa][a]");
	FIND("a{0}b", "ab", "[b]");
	FIND("a{x}", "a{x}", "[a{x}]");
	FIND("a{,2}", "a{,2}", "[a{,2}]");
	FIND("<.+>", "<a><b>", "[<a><b>]");
	FIND("<.+?>", "<a><b>", "[<a>][<b>]");
	FIND("a{1,3}?", "aaa", "[a][a][a]");
	FIND("a??b", "ab", "[ab]");
	/* one or the other, the first that matches */
	FIND("cat|dog", "dog cat", "[dog][cat]");
	FIND("a|ab", "ab", "[a]");
	FIND("ab|a", "ab", "[ab]");
	FIND("(a|b)+c", "ababc", "[ababc]");
	FIND("x(a||b)y", "xay xy xby", "[xay][xy][xby]");
	/* loops around nothing end */
	FIND("(a*)*b", "aab", "[aab]");
	FIND("(a*)+", "aa", "[aa]");
	FIND("(|a)+", "aa", "[aa]");
	FIND("(?:(?:a?)*)*", "aa b", "[aa]");
	/* bytes that are not UTF-8 do not stop it */
	FIND("a.b", "a\xFF" "b", "[a\xFF" "b]");
	/* the case, the words */
	CHECK_STR(find_all("CaT", "cat CAT", 1, 0), "[cat][CAT]");
	CHECK_STR(find_all("[A-C]+", "abcABC", 1, 0), "[abcABC]");
	CHECK_STR(find_all("[a-c]+", "abcABC", 1, 0), "[abcABC]");
	CHECK_STR(find_all("[^a]", "Aab", 1, 0), "[b]");
	CHECK_STR(find_all("\xC3\x89T[\xC3\x89]", "\xC3\xA9t\xC3\xA9", 1, 0), "[\xC3\xA9t\xC3\xA9]");
	CHECK_STR(find_all("ca|cat", "cat scat", 0, 1), "[cat]");
	CHECK_STR(find_all("\\(\\w+", "f(ab)(c", 0, 1), "[(ab][(c]");
}

static void test_errors(void) {
	FIND("(a", "a", "error: Missing )");
	FIND("a)", "a", "error: Missing (");
	FIND("[a", "a", "error: Missing ]");
	FIND("[]", "a", "error: Missing ]");
	FIND("*a", "a", "error: Nothing to repeat");
	FIND("a**", "a", "error: Nothing to repeat");
	FIND("a|+", "a", "error: Nothing to repeat");
	FIND("a\\", "a", "error: Nothing after \\");
	FIND("[z-a]", "a", "error: The range is in the wrong order");
	FIND("[a-\\d]", "a", "error: A range needs two characters");
	FIND("a{3,2}", "a", "error: The counts are in the wrong order");
	FIND("a{1001}", "a", "error: Repeated too many times");
	FIND("a{99999999999999}", "a", "error: Repeated too many times");
	FIND("(a)\\1", "aa", "error: Back references are not supported");
	FIND("\\q", "q", "error: Unknown escape");
	FIND("\\x4", "a", "error: \\x needs two hexadecimal digits");
	FIND("(?=a)", "a", "error: Unknown kind of group");
	FIND("((a{100}){100}){100}", "a", "error: The expression is too large");
	FIND("(?:(?:(?:){1000}){1000}){1000}", "a", "error: The expression is too large");
	{
		char deep[600];
		memset(deep, '(', sizeof(deep));
		deep[599] = 0;
		FIND(deep, "a", "error: Too many groups inside each other");
	}
}

static void test_groups(void) {
	const char* text = "x = foo(12, bar)";
	const char* error;
	const char* pattern = "(\\w+)\\((\\d+), (\\w+)\\)|(never)";
	rvn_regex_t* regex = rvn_regex_compile(pattern, (int)strlen(pattern), NULL, 0, &error);
	rvn_regex_match_t match;
	char* out;
	int length;
	CHECK(regex != NULL);
	CHECK(rvn_regex_search(regex, text, (int)strlen(text), 0, &match));
	CHECK(match.start[0] == 4 && match.end[0] == 16);
	CHECK(match.start[1] == 4 && match.end[1] == 7);
	CHECK(match.start[2] == 8 && match.end[2] == 10);
	CHECK(match.start[4] == -1 && match.end[4] == -1);
	out = rvn_regex_expand("$1($3, $2)$4 $& $$5 $ \\t\\n\\\\ \\q $9", text, &match, &length);
	CHECK_STR(out, "foo(bar, 12) foo(12, bar) $5 $ \t\n\\ \\q ");
	CHECK(length == (int)strlen(out));
	rvn_free(out);
	/* from the middle of a line, what comes before still counts */
	rvn_regex_free(regex);
	regex = rvn_regex_compile("^x|\\bo+", 7, NULL, 0, &error);
	CHECK(!rvn_regex_search(regex, "x foo", 5, 1, &match));
	rvn_regex_free(regex);
	/* the last turn of a loop is what a group keeps */
	regex = rvn_regex_compile("(?:(a)|(b))+", 12, NULL, 0, &error);
	CHECK(rvn_regex_search(regex, "ab", 2, 0, &match));
	CHECK(match.start[2] == 1 && match.end[2] == 2);
	rvn_regex_free(regex);
	/* more than nine groups: the others group */
	CHECK_STR(find_all("(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)(k)", "abcdefghijk", 0, 0), "[abcdefghijk]");
}

/* What makes a backtracking engine take centuries. */
static void test_time(void) {
	static char text[200001];
	static const char* const patterns[] = { "(a+)+$b", "(a|aa)+c", "(.*)*x", "(a?){50}a{50}b", "(x+x+)+y", "a.*b.*c.*d" };
	size_t i;
	clock_t start = clock();
	memset(text, 'a', sizeof(text) - 1);
	for (i = 0; i < sizeof(patterns) / sizeof(patterns[0]); i++) {
		rvn_regex_match_t match;
		rvn_regex_t* regex = rvn_regex_compile(patterns[i], (int)strlen(patterns[i]), NULL, 0, NULL);
		CHECK(regex != NULL);
		CHECK(!rvn_regex_search(regex, text, i == 3 ? 20000 : 200000, 0, &match));
		rvn_regex_free(regex);
	}
	/* (it takes a fraction of a second; the limit is for slow machines and sanitizers) */
	CHECK((double)(clock() - start) / CLOCKS_PER_SEC < 60.0);
	printf("  %.2f s\n", (double)(clock() - start) / CLOCKS_PER_SEC);
}

int main(void) {
	CHECK(test_init(0));
	RUN(test_matches);
	RUN(test_errors);
	RUN(test_groups);
	RUN(test_time);
	Rshutdown();
	return test_report("test_regex");
}
