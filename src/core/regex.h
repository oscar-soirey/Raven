/**
 * Raven - core/regex.h
 * Regular expressions (core/regex.c), for the search of the text editor.
 *
 * An automaton that follows every possibility at once (Thompson, Pike): the
 * time of a search grows with the text and with the pattern, never faster.
 * No pattern can hang the interface, "(a+)+$" included. The price is that
 * back references (\1 inside a pattern) and look-around do not exist.
 *
 *   .  [a-z]  [^a-z]  \d \w \s  \D \W \S  \t \n \xHH \uHHHH
 *   ^  $  \b  \B      (...)  (?:...)  a|b
 *   *  +  ?  {n}  {n,}  {n,m}, and lazy with a ? after
 *
 * The first alternative that matches wins, as in Perl and JavaScript. A
 * match is never empty: "a*" finds the runs of "a", not every place between
 * two characters.
 */

#ifndef RVN_REGEX_H
#define RVN_REGEX_H

#include "base.h"

/** The whole match and nine groups. */
#define RVN_REGEX_GROUPS 10

typedef struct rvn_regex_t rvn_regex_t;

/** Where the match and its groups are: byte offsets, -1 for a group that took no part. */
typedef struct rvn_regex_match_t {
	int start[RVN_REGEX_GROUPS];
	int end[RVN_REGEX_GROUPS];
} rvn_regex_match_t;

/**
 * Compiles a pattern. `fold` gives the lower case of a character, NULL when
 * the case matters. `whole_words`: a match does not start nor end inside a
 * word. Returns NULL when the pattern is not valid: `error` is then what is
 * wrong with it, a static text in English.
 */
rvn_regex_t* rvn_regex_compile(const char* pattern, int length, uint32_t (*fold)(uint32_t), int whole_words, const char** error);
void rvn_regex_free(rvn_regex_t* regex);
/**
 * The first match in text[from..length); what is before `from` still counts
 * for ^ and \b. The regex keeps its working memory: one thread at a time.
 */
int rvn_regex_search(rvn_regex_t* regex, const char* text, int length, int from, rvn_regex_match_t* match);
/**
 * What replaces a match: $1 to $9 are its groups, $0 or $& all of it, $$ a
 * dollar, \n a line break, \t a tab, \\ a backslash. Free with rvn_free.
 */
char* rvn_regex_expand(const char* replacement, const char* text, const rvn_regex_match_t* match, int* length);

#endif /* RVN_REGEX_H */
