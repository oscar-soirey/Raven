/**
 * Raven
 * raven_text_editor.h : multi-line text editor, and the languages it knows;
 * the rich text editor (styled text: notes, mails, messages).
 *
 * R_WIDGET_TEXT_EDITOR edits a text of any number of lines: selection with
 * the mouse and the keyboard, clipboard, undo and redo, line numbers, word
 * wrap. It scrolls by itself. In XML:
 *
 *     <TextEditor Name="notes" Wrap="true" Placeholder="Write here"/>
 *     <TextEditor Language="Rust" LineNumbers="true" Slot.Fill="1"/>
 *
 * Given a language, the editor colors the text, proposes words while typing
 * (the words of the language and the names already written in the text),
 * shows which bracket closes which, indents after an opening bracket, closes
 * brackets and quotes, and comments lines out. C, C++, C#, Java, JavaScript,
 * TypeScript, Python, Rust, Zig, GLSL, JSON, CSS, XML and HTML are built in; any
 * of them can be changed, and others declared, with Rlanguage_register.
 *
 * This is what the editor knows from the text alone. What needs to
 * understand a whole program (the type of an expression, the errors of a
 * compiler) comes from outside, through two doors: a completion callback
 * that adds its own proposals, and markers that underline a part of the text
 * with a message.
 *
 * Positions are a line and a column, both starting at 0; a column is a byte
 * offset in the UTF-8 text of its line. Out-of-range positions are clamped.
 *
 * Keys: arrows, Home / End, Page Up / Down, with Ctrl to move by word or to
 * the ends of the text and with Shift to select; Ctrl+A, C, X, V; Ctrl+Z,
 * Ctrl+Y or Ctrl+Shift+Z; Tab and Shift+Tab indent the selected lines;
 * Ctrl+Space proposes words; Ctrl+/ comments the selected lines out.
 * A double click selects a word, a triple click a line.
 *
 * Ctrl+F (Cmd+F on macOS) opens a find bar over the text, Ctrl+H
 * (Cmd+Option+F) the same bar with a row to replace; the selected text is
 * what it looks for. Enter and Shift+Enter, F3 and Shift+F3, Cmd+G and
 * Cmd+Shift+G go to the next and the previous match; Escape closes it. The
 * search itself (Rtext_editor_set_search, Rtext_editor_find_next...) works
 * without the bar, for an application that has its own.
 *
 * Several cursors: Alt+click (Option+click) adds one; Ctrl+D (Cmd+D) selects
 * the word at the caret, then adds the next occurrence of the selection;
 * Ctrl+Shift+L (Cmd+Shift+L), or Alt+Enter in the find bar, puts one on
 * every occurrence; Ctrl+Alt+Up / Down (Cmd+Option+Up / Down) adds one on
 * the row above or below; Alt+Shift+drag selects a column. Typing, erasing,
 * Enter, Tab, the clipboard and the arrows then act at every cursor; Escape
 * goes back to one. The main cursor (the last one added) is the one the view
 * follows, the one the functions of a single cursor (Rtext_editor_get_cursor,
 * Rtext_editor_get_selection...) speak of, and the one where an input method
 * composes; what it commits is typed at every cursor.
 *
 * Folding: a line that opens a bracket closed on a later line, or that the
 * next lines are more indented than, starts a region that can be folded.
 * With line numbers, a marker in their margin folds and unfolds it (the
 * markers show while the pointer is over the margin); Ctrl+Shift+[ and
 * Ctrl+Shift+] (Cmd+Option+[ and ]) fold and unfold at the caret. A folded
 * region shows its first line followed by "..." (a click unfolds it).
 */

#ifndef RAVEN_TEXT_EDITOR_H
#define RAVEN_TEXT_EDITOR_H

#include "raven_widget.h"

/** Shorthands of Rtext_editor_set_language for two languages. */
typedef enum RSyntax{
	R_SYNTAX_NONE = 0x0340,
	R_SYNTAX_XML,
	R_SYNTAX_C
}RSyntax;

typedef enum RLanguageFlags{
	/** Tags and attributes instead of code: XML, HTML. The words and the comments of the description are not used. */
	R_LANGUAGE_MARKUP          = (1 << 0),
	/** Selectors, properties and values: CSS. */
	R_LANGUAGE_STYLE_SHEET     = (1 << 1),
	/** A block comment may hold another one (Rust). */
	R_LANGUAGE_NESTED_COMMENTS = (1 << 2),
	/** Between single quotes there is one character; any other single quote is not a text (C, Java, Rust). */
	R_LANGUAGE_CHAR_LITERALS   = (1 << 3),
	/** A line that ends with ':' indents the next one (Python). */
	R_LANGUAGE_INDENT_ON_COLON = (1 << 4),
	/** The words of the language are recognized whatever their case. */
	R_LANGUAGE_IGNORE_CASE     = (1 << 5),
	/** Markup that holds JavaScript in script elements and CSS in style elements (HTML). */
	R_LANGUAGE_EMBEDS          = (1 << 6),
	/**
	 * Formatted text written in Markdown: titles, strong and emphasized
	 * text, code, links, lists. The editor shows the text as it is written,
	 * marks included, with strong text in bold, emphasized text in italic
	 * and titles in bold: what will be formatted is seen while typing.
	 */
	R_LANGUAGE_FORMATTED_TEXT  = (1 << 7)
}RLanguageFlags;

/**
 * What the editor knows of a language. Every field but the name may be NULL.
 * Lists of words are separated by spaces.
 */
typedef struct RLanguageDesc {
	/** sizeof(RLanguageDesc), to set before the structure is read or filled: fields that later versions of Raven add come after the others. 0: the first version. */
	Ruint size;
	/** "Rust". Compared without case. */
	const char* name;
	/** Extensions of its files, separated by ';': "rs". */
	const char* extensions;
	/** Words of the language itself: if, while, return... */
	const char* keywords;
	/** Names of types and of what is always there: int, String, print... */
	const char* types;
	/** Values with a name: true, false, null... */
	const char* constants;
	/** What starts a comment that ends with its line: two slashes, a hash. */
	const char* line_comment;
	/** What opens and closes a comment that may span lines. */
	const char* block_comment_start;
	const char* block_comment_end;
	/** Characters that open and close a text on one line: a double quote, a single quote. */
	const char* string_quotes;
	/**
	 * Marks of the texts that span lines, separated by spaces: three double
	 * quotes, a backquote. When what closes such a text is not what opens it,
	 * write both around three dots: R"(...)" . Nothing is escaped in those.
	 */
	const char* multiline_strings;
	/** What starts a line for the preprocessor: "#". */
	const char* directive;
	/** What starts an annotation: "@" (@Override), or "#[" up to its closing bracket. */
	const char* annotation;
	/** Bitmask of RLanguageFlags. */
	Ruint flags;
	/**
	 * Markup with R_LANGUAGE_EMBEDS: the language of what is between
	 * <script> and </script> (the name of a language: "C", "Rust"...).
	 * NULL: JavaScript, as in HTML.
	 */
	const char* script_language;
} RLanguageDesc;

/** What a part of the text is, for the language of the editor (Rtext_editor_get_token). */
typedef enum RToken{
	R_TOKEN_TEXT = 0x03A0,
	R_TOKEN_COMMENT,
	R_TOKEN_STRING,
	R_TOKEN_NUMBER,
	R_TOKEN_KEYWORD,
	/** A type, or a name that is always there. */
	R_TOKEN_TYPE,
	/** A name followed by an opening parenthesis. */
	R_TOKEN_FUNCTION,
	/** The name of an element, in markup and in the selectors of a style sheet. */
	R_TOKEN_TAG,
	/** The name of an attribute (markup), of a class or of a property (style sheets), of a key (JSON). */
	R_TOKEN_ATTRIBUTE,
	R_TOKEN_PUNCTUATION,
	/** A line for the preprocessor, an annotation, a declaration of a document. */
	R_TOKEN_DIRECTIVE,
	/** Formatted text (the Markdown language): a title, strong text, emphasized text, a link. */
	R_TOKEN_HEADING,
	R_TOKEN_STRONG,
	R_TOKEN_EMPHASIS,
	R_TOKEN_LINK
}RToken;

/** Options of a search (Rtext_editor_set_search), a bitmask. */
typedef enum RSearchFlags{
	/**
	 * Upper and lower case differ. Without it the case is ignored, for the
	 * letters of ASCII, Latin-1, the Latin letters of Unicode, Greek,
	 * Cyrillic and Armenian.
	 */
	R_SEARCH_MATCH_CASE = (1 << 0),
	/** A match is a whole word: "for" does not find the start of "format". */
	R_SEARCH_WHOLE_WORD = (1 << 1),
	/**
	 * The query is a regular expression: . [a-z] [^a-z] \d \w \s \b ^ $
	 * (...) (?:...) a|b * + ? {n,m}, and lazy with a ? after. No back
	 * reference inside the expression and no look-around: in exchange, the
	 * time of a search only grows with the text, whatever the expression.
	 * A match is never empty. In the replacement, $1 to $9 are the groups,
	 * $0 the whole match, $$ a dollar, \n a line break, \t a tab.
	 */
	R_SEARCH_REGEX = (1 << 2)
}RSearchFlags;

/** What a marker says about the text it underlines. */
typedef enum RMarkerKind{
	R_MARKER_ERROR = 0x0350,
	R_MARKER_WARNING,
	R_MARKER_INFO
}RMarkerKind;


#ifdef __cplusplus
extern "C" {
#endif

	/** @param text Initial content, or NULL. */
	RAVEN_API Rid Rtext_editor_create(const char* text);

	/* ---- content ---- */

	/** @brief Replaces the whole text. The history of undo is cleared; the changed callback is not called. */
	RAVEN_API void Rtext_editor_set_text(Rid editor, const char* text);
	/** @return The whole text, lines separated by '\n'. Valid until the next call or the next edit. */
	RAVEN_API const char* Rtext_editor_get_text(Rid editor);
	/** @return The number of bytes of Rtext_editor_get_text. */
	RAVEN_API int Rtext_editor_get_length(Rid editor);

	RAVEN_API int Rtext_editor_get_line_count(Rid editor);
	/** @return One line, without its line break. Valid until the next edit. NULL when `line` is out of range. */
	RAVEN_API const char* Rtext_editor_get_line(Rid editor, int line);

	/**
	 * @brief Types a text at the cursor, replacing the selection, as the user
	 * would (at every cursor when there are several): it can be undone and
	 * the changed callback is called.
	 */
	RAVEN_API void Rtext_editor_insert_text(Rid editor, const char* text);

	/* ---- cursor and selection ---- */

	RAVEN_API void Rtext_editor_set_cursor(Rid editor, int line, int column);
	RAVEN_API void Rtext_editor_get_cursor(Rid editor, int* line, int* column);

	/** @brief Selects from one position to another; the cursor is on the second. */
	RAVEN_API void Rtext_editor_select(Rid editor, int from_line, int from_column, int to_line, int to_column);
	RAVEN_API void Rtext_editor_select_all(Rid editor);
	/** @brief Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected. */
	RAVEN_API int Rtext_editor_get_selection(Rid editor, int* from_line, int* from_column, int* to_line, int* to_column);
	/** @return The selected text, "" when there is none. Valid until the next call or the next edit. */
	RAVEN_API const char* Rtext_editor_get_selected_text(Rid editor);

	/** @brief Scrolls so that a line is visible. */
	RAVEN_API void Rtext_editor_scroll_to_line(Rid editor, int line);

	/* ---- several cursors ---- */

	/**
	 * @brief Adds a cursor (a caret) to the editor; the main cursor stays
	 * the main one. A cursor over another one, or at the place of another
	 * caret, becomes one with it. Rtext_editor_set_cursor,
	 * Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
	 */
	RAVEN_API void Rtext_editor_add_cursor(Rid editor, int line, int column);
	/** @brief Adds a cursor that selects from one position to another (its caret on the second). */
	RAVEN_API void Rtext_editor_add_selection(Rid editor, int from_line, int from_column, int to_line, int to_column);
	/** @return The number of cursors, the main one included (1 at least). */
	RAVEN_API int Rtext_editor_get_cursor_count(Rid editor);
	/**
	 * @brief A cursor by its index, in the order of the text (0 for the
	 * first): its caret and the anchor of its selection (the same position
	 * when nothing is selected). Returns R_FALSE when `index` is out of range.
	 */
	RAVEN_API int Rtext_editor_get_cursor_at(Rid editor, int index, int* line, int* column, int* anchor_line, int* anchor_column);
	/** @return The index of the main cursor, in the order of Rtext_editor_get_cursor_at. */
	RAVEN_API int Rtext_editor_get_main_cursor(Rid editor);
	/** @brief Back to the main cursor alone, as Escape does. */
	RAVEN_API void Rtext_editor_clear_cursors(Rid editor);
	/**
	 * @brief What Ctrl+D does: with nothing selected, selects the word at
	 * each caret; else adds a cursor on the next occurrence of the main
	 * selection (with its case, a whole word when it was selected so) that no
	 * cursor selects, going on from the start of the text. Returns R_FALSE
	 * when there is none.
	 */
	RAVEN_API int Rtext_editor_add_next_occurrence(Rid editor);
	/** @brief What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number. */
	RAVEN_API int Rtext_editor_select_all_occurrences(Rid editor);

	/* ---- folding ---- */

	/**
	 * @brief Folds the region that starts at a line: the lines after it, up
	 * to the one before the bracket that closes it (or to the last one more
	 * indented), are hidden. When the line starts none, or it is folded
	 * already, the nearest region around the line is folded. Cursors in it
	 * go to the end of its first line. Returns R_FALSE when there is none.
	 * Line numbers stay those of the text. Folds follow the lines when text
	 * is added or removed elsewhere; editing a hidden line (or the line break
	 * of the first line) unfolds its region, and so does a match of the
	 * search or a cursor that goes into it.
	 */
	RAVEN_API int Rtext_editor_fold(Rid editor, int line);
	/** @brief Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there. */
	RAVEN_API int Rtext_editor_unfold(Rid editor, int line);
	/** @brief Folds every region, those inside others too. */
	RAVEN_API void Rtext_editor_fold_all(Rid editor);
	RAVEN_API void Rtext_editor_unfold_all(Rid editor);
	/** @return R_TRUE when a folded region starts at this line. */
	RAVEN_API int Rtext_editor_is_folded(Rid editor, int line);
	/** @return R_TRUE when the line is hidden in a folded region. */
	RAVEN_API int Rtext_editor_is_line_hidden(Rid editor, int line);
	/** @return The last line of the region that starts at a line (folded or not), -1 when it starts none. */
	RAVEN_API int Rtext_editor_get_fold_end(Rid editor, int line);
	/**
	 * @brief R_FALSE unfolds everything and stops folding: no markers, and
	 * Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
	 * XML: Folding="false".
	 */
	RAVEN_API void Rtext_editor_set_folding(Rid editor, int enabled);
	RAVEN_API int Rtext_editor_get_folding(Rid editor);

	/* ---- history ---- */

	RAVEN_API void Rtext_editor_undo(Rid editor);
	RAVEN_API void Rtext_editor_redo(Rid editor);
	RAVEN_API int Rtext_editor_can_undo(Rid editor);
	RAVEN_API int Rtext_editor_can_redo(Rid editor);

	/* ---- options ---- */

	/** @brief A read-only editor can still be scrolled, selected and copied. */
	RAVEN_API void Rtext_editor_set_read_only(Rid editor, int read_only);
	/** @brief Long lines continue on the next row instead of scrolling sideways. Off by default. */
	RAVEN_API void Rtext_editor_set_word_wrap(Rid editor, int enabled);
	/** @brief Shows the line numbers in a margin. Off by default. */
	RAVEN_API void Rtext_editor_set_line_numbers(Rid editor, int enabled);
	/** @brief Width of a tab, in spaces (4 by default). */
	RAVEN_API void Rtext_editor_set_tab_size(Rid editor, int spaces);
	/** @brief R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default. */
	RAVEN_API void Rtext_editor_set_tab_inserts_spaces(Rid editor, int enabled);
	/** @brief The same as Rtext_editor_set_language with "XML", "C" or NULL. */
	RAVEN_API void Rtext_editor_set_syntax(Rid editor, RSyntax syntax);
	/**
	 * @param font R_INVALID_ID uses the font of the theme (or the fixed-width
	 * font, with a language).
	 * @param size 0 uses the font size of the theme.
	 */
	RAVEN_API void Rtext_editor_set_font(Rid editor, Rid font, float size);
	/** @brief Text shown, dimmed, while the editor is empty. */
	RAVEN_API void Rtext_editor_set_placeholder(Rid editor, const char* text);

	/* ---- zoom ---- */

	/**
	 * @brief Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
	 * The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
	 * Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
	 * program, the top of the view stays and the zoom callback is not called.
	 * XML: Zoom="1.25".
	 */
	RAVEN_API void Rtext_editor_set_zoom(Rid editor, float zoom);
	RAVEN_API float Rtext_editor_get_zoom(Rid editor);
	/** @brief R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false". */
	RAVEN_API void Rtext_editor_set_zoomable(Rid editor, int zoomable);
	/** @brief Called when the user zoomed (to zoom other editors the same, or to keep it for the next time). */
	typedef void (*RTextEditorZoomCallback)(Rid editor, float zoom, void* user_data);
	RAVEN_API void Rtext_editor_set_zoom_callback(Rid editor, RTextEditorZoomCallback callback, void* user_data);

	/* ---- languages ---- */

	/**
	 * @brief Declares a language, or replaces the one that has this name: to
	 * add words to a built-in language, read it with Rlanguage_get, change
	 * what you want and register it again. The strings are copied.
	 */
	RAVEN_API int Rlanguage_register(const RLanguageDesc* desc);
	/** @brief Reads the description of a language. The strings belong to the library. Returns R_FALSE when it is unknown. */
	RAVEN_API int Rlanguage_get(const char* name, RLanguageDesc* desc);
	RAVEN_API int Rlanguage_get_count(void);
	RAVEN_API const char* Rlanguage_get_name(int index);
	/** @return The name of the language of a file, from its extension, or NULL. */
	RAVEN_API const char* Rlanguage_for_file(const char* path);

	/**
	 * @brief Gives the editor a language, by name ("C++", "Python"...), by
	 * another usual name ("cpp", "js") or by the extension of its files
	 * ("rs"). NULL or "" removes it. An editor with a language uses the
	 * fixed-width font unless it was given a font.
	 */
	RAVEN_API void Rtext_editor_set_language(Rid editor, const char* name);
	/** @return The name of the language of the editor, or "". */
	RAVEN_API const char* Rtext_editor_get_language(Rid editor);

	/**
	 * @brief R_TRUE makes the editor an editor of Markdown (the "Markdown"
	 * language; Markdown="true" in XML): the text stays as it is written,
	 * and what it formats shows while typing, strong text in bold,
	 * emphasized text in italic, titles in bold, code, links and marks in
	 * their colors. A label with Rlabel_set_markdown shows the same text
	 * formatted. R_FALSE removes the language.
	 */
	RAVEN_API void Rtext_editor_set_markdown(Rid editor, int enabled);
	RAVEN_API int Rtext_editor_get_markdown(Rid editor);

	/**
	 * @brief Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
	 * a right click on one offers corrections (see SPELL CHECKING in
	 * raven_controls.h). Only the lines shown are checked, again when they
	 * change. Off by default: it is meant for prose, not for code.
	 */
	RAVEN_API void Rtext_editor_set_spell_check(Rid editor, int enabled);
	RAVEN_API int Rtext_editor_get_spell_check(Rid editor);
	/** @brief Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language). */
	RAVEN_API void Rtext_editor_set_spell_language(Rid editor, const char* language);

	/**
	 * @brief What the language of the editor makes of the character at a
	 * position: the colors come from it. R_TOKEN_TEXT without a language.
	 */
	RAVEN_API RToken Rtext_editor_get_token(Rid editor, int line, int column);

	/* ---- help while typing ---- */

	/** @brief R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default. */
	RAVEN_API void Rtext_editor_set_completion(Rid editor, int enabled);
	/** @brief Proposes words for what is before the cursor, as Ctrl+Space does. */
	RAVEN_API void Rtext_editor_show_completions(Rid editor);
	RAVEN_API int Rtext_editor_is_completing(Rid editor);
	/**
	 * @brief Called each time the editor gathers its proposals, with the
	 * start of the word being typed: add your own with
	 * Rtext_editor_add_completion (the fields of a structure, the answers of
	 * a language server...). They are listed before the others.
	 */
	typedef void (*RCompletionCallback)(Rid editor, const char* prefix, void* user_data);
	RAVEN_API void Rtext_editor_set_completion_callback(Rid editor, RCompletionCallback callback, void* user_data);
	/**
	 * @brief Adds a proposal. Only from a completion callback. Proposals that
	 * do not start with the prefix are left out; the others keep the order
	 * they were added in.
	 * @param detail A few words shown beside it ("function", "int"), or NULL.
	 */
	RAVEN_API void Rtext_editor_add_completion(Rid editor, const char* text, const char* detail);
	/**
	 * @brief Adds a proposal that writes another text than the one it shows
	 * and is matched on: "Threshold", listed and filtered as such, that
	 * writes "Threshold(" when chosen. Only from a completion callback.
	 * @param insert What replaces the word being typed; NULL or "" is `text`.
	 */
	RAVEN_API void Rtext_editor_add_completion_insert(Rid editor, const char* text, const char* detail, const char* insert);
	/**
	 * @brief R_FALSE leaves the words of the language and the names of the
	 * text out of the proposals: only the completion callback's are listed
	 * (a language server that knows better). On by default.
	 */
	RAVEN_API void Rtext_editor_set_completion_words(Rid editor, int enabled);
	/**
	 * @brief R_FALSE stops the editor from closing brackets and quotes and
	 * from indenting after them. On by default; it only acts with a language.
	 */
	RAVEN_API void Rtext_editor_set_auto_pairs(Rid editor, int enabled);

	/* ---- markers ---- */

	/**
	 * @brief Underlines a part of a line and attaches a message to it, shown
	 * when the pointer rests there: an error of a compiler, a warning.
	 * Markers follow their line when text is added or removed above it, and
	 * go away when their own line is edited.
	 * @param to_column -1 for the end of the line.
	 */
	RAVEN_API void Rtext_editor_add_marker(Rid editor, int line, int from_column, int to_column, RMarkerKind kind, const char* message);
	RAVEN_API void Rtext_editor_clear_markers(Rid editor);
	RAVEN_API int Rtext_editor_get_marker_count(Rid editor);
	/**
	 * @brief Called while the pointer moves over the text where no marker
	 * is, with the position under it: the text returned (NULL or "" for
	 * none) is shown as the tooltip, as a marker's message is (what a name
	 * stands for, the value of a variable). The text must stay valid until
	 * the next call.
	 */
	typedef const char* (*RTextEditorHoverCallback)(Rid editor, int line, int column, void* user_data);
	RAVEN_API void Rtext_editor_set_hover_callback(Rid editor, RTextEditorHoverCallback callback, void* user_data);

	/* ---- search and replace ---- */

	/**
	 * @brief Sets what is searched for, with RSearchFlags, and shows every
	 * match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
	 * R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
	 * break finds nothing. NULL or "" clears the search. The selection does
	 * not move; Rtext_editor_find_next goes to a match.
	 */
	RAVEN_API void Rtext_editor_set_search(Rid editor, const char* query, Ruint flags);
	/** @return The text searched for, "" when there is none. */
	RAVEN_API const char* Rtext_editor_get_search(Rid editor);
	/** @return The RSearchFlags of the search. */
	RAVEN_API Ruint Rtext_editor_get_search_flags(Rid editor);
	/** @return What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing. */
	RAVEN_API const char* Rtext_editor_get_search_error(Rid editor);
	/**
	 * @brief Selects the next match after the selection (or the cursor),
	 * going on from the start of the text after its end, and scrolls to it.
	 * Returns R_FALSE when the text has no match.
	 */
	RAVEN_API int Rtext_editor_find_next(Rid editor);
	/** @brief The same, toward the start: the match before the selection, from the end of the text after its start. */
	RAVEN_API int Rtext_editor_find_previous(Rid editor);
	/** @return The number of matches in the whole text. Counted once per change of the text or of the search. */
	RAVEN_API int Rtext_editor_get_match_count(Rid editor);
	/** @return The index of the selected match (0 for the first in the text), -1 when the selection is not a match. */
	RAVEN_API int Rtext_editor_get_match_index(Rid editor);
	/**
	 * @brief Where a match is: its line and the columns of its first byte and
	 * of the byte after it. Returns R_FALSE when `index` is out of range.
	 */
	RAVEN_API int Rtext_editor_get_match(Rid editor, int index, int* line, int* from_column, int* to_column);
	/** @brief Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range. */
	RAVEN_API int Rtext_editor_select_match(Rid editor, int index);
	/**
	 * @brief Replaces the selected match by `replacement` (where $1 is a
	 * group of a regular expression: R_SEARCH_REGEX), as one step of the
	 * history, then selects the next match. When the selection is not a
	 * match, only selects the next one (the user sees what will be replaced).
	 * Returns R_TRUE when something was replaced. As with
	 * Rtext_editor_insert_text, the changed callback is called.
	 */
	RAVEN_API int Rtext_editor_replace(Rid editor, const char* replacement);
	/**
	 * @brief Replaces every match by `replacement`, as a single step of the
	 * history (one undo puts them all back). Returns the number of matches
	 * replaced.
	 */
	RAVEN_API int Rtext_editor_replace_all(Rid editor, const char* replacement);

	/**
	 * @brief Opens the find bar of the editor (Ctrl+F), with the row to
	 * replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
	 * Text selected on one line becomes the text searched for.
	 * Its texts are English unless the locale has the keys Raven.Find,
	 * Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
	 * ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
	 * Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
	 * Raven.FindToggleReplace.
	 */
	RAVEN_API void Rtext_editor_show_find(Rid editor, int replace);
	/** @brief Closes the find bar; the matches are no longer shown, F3 still goes to the next one. */
	RAVEN_API void Rtext_editor_hide_find(Rid editor);
	RAVEN_API int Rtext_editor_is_find_shown(Rid editor);
	/**
	 * @brief R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
	 * Cmd+G), which then go to the shortcuts of the window: for an
	 * application with its own search, built on Rtext_editor_set_search. On
	 * by default. XML: FindBar="false".
	 */
	RAVEN_API void Rtext_editor_set_find_bar(Rid editor, int enabled);

	/* ---- colors ---- */

	/**
	 * @brief Color of a kind of token in the theme in use, instead of the
	 * one Raven picks for dark and for light themes. Theme files set them
	 * with <Syntax Keyword="#FF7AB2" String="..."/>.
	 */
	RAVEN_API void Rtheme_set_token_color(RToken token, float r, float g, float b, float a);
	RAVEN_API void Rtheme_get_token_color(RToken token, float* r, float* g, float* b, float* a);
	/** @brief Back to the colors Raven picks. */
	RAVEN_API void Rtheme_clear_token_colors(void);

	/* ---- callback ---- */

	/**
	 * @brief Called after each change made by the user (typing, pasting,
	 * undoing...) or by Rtext_editor_insert_text. The action of the widget
	 * (OnChanged in XML) fires at the same time.
	 */
	typedef void (*RTextEditorChangedCallback)(Rid editor, void* user_data);
	RAVEN_API void Rtext_editor_set_changed_callback(Rid editor, RTextEditorChangedCallback callback, void* user_data);


	/* ============================================================================
	 *  RICH TEXT EDITOR
	 * ============================================================================ */

	/**
	 * R_WIDGET_RICH_TEXT_EDITOR edits styled text: notes, mails, messages,
	 * comments (TextEditor is for code; a Markdown Label only shows). In XML:
	 *
	 *     <RichTextEditor Name="note" Placeholder="Write a note" Slot.Fill="1">
	 *         # Groceries
	 *         - **eggs**, *milk*
	 *     </RichTextEditor>
	 *
	 * The document is a list of paragraphs (RRichTextBlock): text, titles of
	 * three levels, items of bulleted and numbered lists (lists in lists, by
	 * indentation), quotes, lines of code. Their text has looks
	 * (RRichTextStyle): bold, italic, underlined, struck, inline code, and
	 * links. It is read and written as Markdown (Rrich_text_editor_set_markdown
	 * / get_markdown, what the editor holds goes through unchanged), written
	 * as HTML and plain text, and HTML is read too (a subset: what the
	 * document can hold).
	 *
	 * Positions are a paragraph (from 0) and a byte offset in the UTF-8 text
	 * of that paragraph. Out-of-range positions are clamped.
	 *
	 * Keys (Cmd instead of Ctrl on macOS): arrows, Home / End, Page Up /
	 * Down, with Ctrl (or Alt) to move by word and Shift to select; Ctrl+A,
	 * C, X, V; Ctrl+Z, Ctrl+Y or Ctrl+Shift+Z. Ctrl+B, I, U toggle bold,
	 * italic, underline, Ctrl+Shift+X strikes, Ctrl+E makes inline code,
	 * Ctrl+K edits the link of the selection (in a bar over the text: Enter
	 * applies, Escape cancels, an empty address removes the link).
	 * Ctrl+Shift+1, 2, 3 make a title, Ctrl+Shift+0 a paragraph, Ctrl+Shift+7
	 * a numbered list, Ctrl+Shift+8 a bulleted list, Ctrl+Shift+9 a quote.
	 * Tab and Shift+Tab indent and outdent the items of a list. Enter starts a
	 * paragraph (Shift+Enter a line in the same paragraph); Enter on an empty
	 * item ends its list, on the empty last line of a code block ends the
	 * block. Backspace at the start of an item, a title or a quote makes it a
	 * paragraph again. Ctrl+click (Cmd+click) on a link follows it
	 * (Rrich_text_editor_set_link_callback).
	 *
	 * What is typed as Markdown is formatted as it is typed (unless
	 * MarkdownShortcuts is off): "# ", "## ", "### " start a title, "- " or
	 * "* " a bulleted list, "1. " a numbered one, "> " a quote, "```" a code
	 * block; **bold**, *italic*, ~~struck~~ and `code` take their look when
	 * the closing mark is typed. Each of these is a step of the history of
	 * its own: Ctrl+Z gives back what was typed.
	 *
	 * The clipboard gets the selection as HTML, plain text and Markdown
	 * ("text/markdown"); pasting takes HTML when there is some (cleaned: only
	 * what the document can hold is kept, links that would run code are
	 * dropped), else plain text.
	 *
	 * A toolbar above the text (on by default) shows the looks and the kinds
	 * of paragraphs, lit when the selection has them; Rrich_text_editor_set_toolbar
	 * hides it for an application that makes its own from
	 * Rrich_text_editor_toggle_style, set_block, get_style, get_block and the
	 * selection callback.
	 */

	/** Looks of text: a bitmask. */
	typedef enum RRichTextStyle{
		R_RICH_TEXT_BOLD          = (1 << 0),
		R_RICH_TEXT_ITALIC        = (1 << 1),
		R_RICH_TEXT_UNDERLINE     = (1 << 2),
		R_RICH_TEXT_STRIKETHROUGH = (1 << 3),
		/** Inline code: a monospace font on a tile. */
		R_RICH_TEXT_CODE          = (1 << 4),
		/** Only in what Rrich_text_editor_get_style returns: the text is a link (Rrich_text_editor_set_link sets it). */
		R_RICH_TEXT_LINK          = (1 << 5)
	}RRichTextStyle;

	/** Kinds of paragraphs. */
	typedef enum RRichTextBlock{
		R_RICH_TEXT_PARAGRAPH = 0x0CC0,
		R_RICH_TEXT_HEADING_1,
		R_RICH_TEXT_HEADING_2,
		R_RICH_TEXT_HEADING_3,
		/** An item of a bulleted list. */
		R_RICH_TEXT_BULLET_LIST,
		/** An item of a numbered list: numbered 1, 2, 3... in its list and its level. */
		R_RICH_TEXT_NUMBERED_LIST,
		R_RICH_TEXT_QUOTE,
		/** A line of a block of code: monospace, kept as typed, no looks. */
		R_RICH_TEXT_CODE_BLOCK
	}RRichTextBlock;

	RAVEN_API Rid Rrich_text_editor_create(void);

	/* ---- content ---- */

	/** @brief Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown. */
	RAVEN_API void Rrich_text_editor_set_markdown(Rid editor, const char* markdown);
	/** @brief The document as Markdown; set_markdown gives the same document back. Valid until the next call. */
	RAVEN_API const char* Rrich_text_editor_get_markdown(Rid editor);
	/** @brief Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html. */
	RAVEN_API void Rrich_text_editor_set_html(Rid editor, const char* html);
	/** @brief The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call. */
	RAVEN_API const char* Rrich_text_editor_get_html(Rid editor);
	/** @brief Replaces the document with plain text: a paragraph per line. Clears the history. */
	RAVEN_API void Rrich_text_editor_set_text(Rid editor, const char* text);
	/** @brief The text without its looks, a line per paragraph. Valid until the next call. */
	RAVEN_API const char* Rrich_text_editor_get_text(Rid editor);
	/** @brief Types plain text in place of the selection, as one step of the history (the changed callback is called). */
	RAVEN_API void Rrich_text_editor_insert_text(Rid editor, const char* text);
	/** @brief Puts HTML in place of the selection, as pasting it would (one step of the history). */
	RAVEN_API void Rrich_text_editor_insert_html(Rid editor, const char* html);
	/** @brief Puts Markdown in place of the selection (one step of the history). */
	RAVEN_API void Rrich_text_editor_insert_markdown(Rid editor, const char* markdown);

	RAVEN_API int Rrich_text_editor_get_paragraph_count(Rid editor);
	/** @brief The text of a paragraph, without its looks. Valid until the next call. */
	RAVEN_API const char* Rrich_text_editor_get_paragraph_text(Rid editor, int paragraph);
	RAVEN_API RRichTextBlock Rrich_text_editor_get_paragraph_block(Rid editor, int paragraph);
	/** @brief How deep an item of a list is (0: not in another list). */
	RAVEN_API int Rrich_text_editor_get_paragraph_indent(Rid editor, int paragraph);
	/** @brief The looks (RRichTextStyle) of the character at `offset` of a paragraph. */
	RAVEN_API Ruint Rrich_text_editor_get_style_at(Rid editor, int paragraph, int offset);

	/* ---- selection ---- */

	/** @brief Selects from the anchor to the caret (equal: no selection, the caret there). */
	RAVEN_API void Rrich_text_editor_set_selection(Rid editor, int anchor_paragraph, int anchor_offset, int caret_paragraph, int caret_offset);
	RAVEN_API void Rrich_text_editor_get_selection(Rid editor, int* anchor_paragraph, int* anchor_offset, int* caret_paragraph, int* caret_offset);
	RAVEN_API void Rrich_text_editor_select_all(Rid editor);
	/** @brief The selected text, without its looks. Valid until the next call. */
	RAVEN_API const char* Rrich_text_editor_get_selected_text(Rid editor);

	/* ---- formatting ---- */

	/**
	 * @brief Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
	 * over the selection; with no selection, for what is typed next at the
	 * caret.
	 */
	RAVEN_API void Rrich_text_editor_set_style(Rid editor, Ruint style, int enabled);
	/** @brief Turns a look off where all the selection has it, else on (Ctrl+B...). */
	RAVEN_API void Rrich_text_editor_toggle_style(Rid editor, Ruint style);
	/**
	 * @brief The looks the whole selection has (with no selection: those
	 * that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
	 */
	RAVEN_API Ruint Rrich_text_editor_get_style(Rid editor);
	/** @brief Makes the paragraphs of the selection of a kind. Lines of code lose their looks. */
	RAVEN_API void Rrich_text_editor_set_block(Rid editor, RRichTextBlock block);
	/** @brief The kind of the paragraph of the caret. */
	RAVEN_API RRichTextBlock Rrich_text_editor_get_block(Rid editor);
	/** @brief Indents (`levels` > 0) or outdents the items of lists of the selection (Tab, Shift+Tab). */
	RAVEN_API void Rrich_text_editor_indent(Rid editor, int levels);
	/**
	 * @brief Makes the selection a link to `url` (NULL or "": no link any
	 * more). With no selection: the link the caret is in; outside of any, the
	 * address is typed as a link.
	 */
	RAVEN_API void Rrich_text_editor_set_link(Rid editor, const char* url);
	/** @brief The address of the link at the caret (or at the start of the selection), NULL when there is none. */
	RAVEN_API const char* Rrich_text_editor_get_link(Rid editor);
	/** @brief Opens the bar where the address of the link of the selection is typed (Ctrl+K). */
	RAVEN_API void Rrich_text_editor_edit_link(Rid editor);

	/* ---- history ---- */

	RAVEN_API int Rrich_text_editor_undo(Rid editor);
	RAVEN_API int Rrich_text_editor_redo(Rid editor);
	RAVEN_API int Rrich_text_editor_can_undo(Rid editor);
	RAVEN_API int Rrich_text_editor_can_redo(Rid editor);
	RAVEN_API void Rrich_text_editor_clear_history(Rid editor);

	/* ---- options ---- */

	/** @brief The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly. */
	RAVEN_API void Rrich_text_editor_set_read_only(Rid editor, int read_only);
	RAVEN_API int Rrich_text_editor_is_read_only(Rid editor);
	/** @brief Text shown while the document is empty. XML: Placeholder. */
	RAVEN_API void Rrich_text_editor_set_placeholder(Rid editor, const char* text);
	/** @brief Shows or hides the toolbar (shown by default). XML: Toolbar. */
	RAVEN_API void Rrich_text_editor_set_toolbar(Rid editor, int visible);
	RAVEN_API int Rrich_text_editor_get_toolbar(Rid editor);
	/** @brief Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts. */
	RAVEN_API void Rrich_text_editor_set_markdown_shortcuts(Rid editor, int enabled);
	/** @brief Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage. */
	RAVEN_API void Rrich_text_editor_set_spell_check(Rid editor, int enabled);
	RAVEN_API void Rrich_text_editor_set_spell_language(Rid editor, const char* language);
	/** @brief The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize. */
	RAVEN_API void Rrich_text_editor_set_font(Rid editor, Rid font, float size);
	/** @brief Scrolls so that the caret is seen. */
	RAVEN_API void Rrich_text_editor_scroll_to_caret(Rid editor);

	/* ---- callbacks ---- */

	/** @brief Called after each change of the document (typing, pasting, undoing, formatting, the set functions). The action of the widget (OnChanged) fires too. */
	typedef void (*RRichTextChangedCallback)(Rid editor, void* user_data);
	RAVEN_API void Rrich_text_editor_set_changed_callback(Rid editor, RRichTextChangedCallback callback, void* user_data);
	/** @brief Called when the selection or the caret moved (to update a toolbar of the application). */
	RAVEN_API void Rrich_text_editor_set_selection_callback(Rid editor, RRichTextChangedCallback callback, void* user_data);
	/**
	 * @brief Called when a link is followed: Ctrl+click (Cmd+click), or a
	 * click when the editor is read-only. Without a callback, a link
	 * written action:name fires the action "name" and http, https and mailto
	 * links open in the browser (Ropen_url).
	 */
	typedef void (*RRichTextLinkCallback)(Rid editor, const char* url, void* user_data);
	RAVEN_API void Rrich_text_editor_set_link_callback(Rid editor, RRichTextLinkCallback callback, void* user_data);

#ifdef __cplusplus
} /* extern "C" */
#endif

#endif /* RAVEN_TEXT_EDITOR_H */
