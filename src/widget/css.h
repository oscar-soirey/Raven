/**
 * Raven - widget/css.h
 * Style sheets: the text of a theme written as CSS, and the selectors of its
 * rules.
 *
 * A sheet is not a second kind of theme: it is read into the same document a
 * theme file in XML gives (<Theme> and its <Style Selector="...">), which
 * widget/theme.c then reads as it reads the others. Only the syntax is here:
 * comments, rules, variables, colors as functions, shorthands.
 */

#ifndef RVN_CSS_H
#define RVN_CSS_H

#include "widget.h"
#include "../xml/xml.h"

/** Largest sheet read, in bytes; what is longer is refused. */
#define RVN_CSS_MAX_SIZE (1024u * 1024u)
/** Most selectors (each one is a rule of the theme), declarations and variables of a sheet. */
#define RVN_CSS_MAX_RULES 4096
#define RVN_CSS_MAX_DECLARATIONS 8192
#define RVN_CSS_MAX_VARIABLES 1024
/** Longest value once its variables are replaced, and how deep a variable can name another. */
#define RVN_CSS_MAX_VALUE 2048
#define RVN_CSS_MAX_DEPTH 16
/** Most elements of one selector ("A > B C" has three). */
#define RVN_CSS_MAX_STEPS 16

/** Told what is wrong in a sheet, with its line. */
typedef void (*rvn_css_problem_t)(void* user, int line, const char* message);

/** R_TRUE when a text is a sheet rather than an XML theme: its first character is not '<'. */
int rvn_css_is_sheet(const char* text, size_t size);
/** R_TRUE when the text holds at least one rule and every block is closed (a file caught half written is not). */
int rvn_css_is_complete(const char* text, size_t size);

/**
 * Reads a sheet into a document whose root is <Theme>: what :root gives are
 * its attributes, each selector is a <Style Selector="...">. What is wrong is
 * told to `problem` and left out. R_FALSE, with document->error, when the
 * text is no sheet at all. rvn_xml_free releases the document either way.
 */
int rvn_css_parse(rvn_xml_document_t* document, const char* text, size_t size, rvn_css_problem_t problem, void* user);

/**
 * Reads a selector ("Toolbar.dark > Button:hover::part(mark)") into what a
 * rule applies to: its type, classes, name, part, states and the elements
 * above it. R_FALSE with the reason in `error`; the rule then holds nothing.
 */
int rvn_selector_parse(const char* text, rvn_style_rule_t* rule, char* error, size_t error_size);
/** Writes the selector of a rule as rvn_selector_parse reads it. */
void rvn_selector_write(const rvn_style_rule_t* rule, rvn_text_t* out);
/** Releases the texts of the selector of a rule. */
void rvn_selector_free(rvn_style_rule_t* rule);
/** Gives `rule`, a flat copy of `source`, texts of its own. */
void rvn_selector_copy(rvn_style_rule_t* rule, const rvn_style_rule_t* source);

/** The ready-made style sheets of the library (widget/style_sheets.c, made by tools/embed_sheets.py). */
typedef struct rvn_style_sheet_t {
	const char* name;
	/** The lines of the sheet, NULL after the last one. */
	const char* const* lines;
} rvn_style_sheet_t;
extern const rvn_style_sheet_t rvn_style_sheets[];
extern const int rvn_style_sheet_count;

#endif /* RVN_CSS_H */
