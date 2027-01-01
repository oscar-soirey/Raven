/**
 * Raven tests - formatted text: Markdown in labels and in the text editor,
 * and the styles of the fonts they use.
 */

#include "test.h"

#include <stdlib.h>

static int g_links;
static char g_link[256];
static int g_actions;
static char g_action[64];

static void on_link(Rid label, const char* url, void* user_data) {
	(void)label;
	(void)user_data;
	g_links++;
	snprintf(g_link, sizeof(g_link), "%s", url);
}

static void on_action(Rid sender, const char* action, void* user_data) {
	(void)sender;
	(void)user_data;
	g_actions++;
	snprintf(g_action, sizeof(g_action), "%s", action);
}

static Rid g_window;

/* A Markdown label alone in a window 400 wide, laid out. */
static Rid markdown_label(const char* text) {
	Rid label = Rlabel_create(text);
	Rid box = Rwidget_create(R_WIDGET_VBOX);
	Rlabel_set_markdown(label, R_TRUE);
	Rslot_set_valign(label, R_VALIGN_TOP);
	Rwidget_add_child(box, label);
	Rwindow_set_content(g_window, box);
	Rdraw_frame();
	return label;
}

static const char* plain(const char* text) {
	return Rlabel_get_plain_text(markdown_label(text));
}

static float height_of(Rid widget) {
	float x, y, w, h;
	Rwidget_get_rect(widget, &x, &y, &w, &h);
	return h;
}

static void test_inline(void) {
	CHECK_STR(plain("Hello **strong** and *soft* text"), "Hello strong and soft text");
	CHECK_STR(plain("__strong__ _soft_ ***both*** ~~gone~~"), "strong soft both gone");
	CHECK_STR(plain("a `code *not soft*` b"), "a code *not soft* b");
	CHECK_STR(plain("``a ` tick``"), "a ` tick");
	/* marks that open nothing are text */
	CHECK_STR(plain("2 * 3 * 4 and snake_case_name and a * alone"), "2 * 3 * 4 and snake_case_name and a * alone");
	CHECK_STR(plain("**never closed"), "**never closed");
	CHECK_STR(plain("escaped \\*stars\\* and \\_bars\\_"), "escaped *stars* and _bars_");
	CHECK_STR(plain("AT&amp;T &lt;tag&gt; &#65;&#x42; &copy; &unknown;"), "AT&T <tag> AB \xC2\xA9 &unknown;");
	/* lines of a paragraph are one line; two spaces or a backslash break it */
	CHECK_STR(plain("one\ntwo\n   three"), "one two three");
	CHECK_STR(plain("one  \ntwo\\\nthree"), "one\ntwo\nthree");
	CHECK_STR(plain("a [link](https://example.com/a_b) b"), "a link b");
	CHECK_STR(plain("see <https://example.com> or https://example.org/x."), "see https://example.com or https://example.org/x.");
	CHECK_STR(plain("![picture of a bird](missing.png) in a line"), "picture of a bird in a line");
	CHECK_STR(plain(""), "");
	/* not Markdown: the text as it is */
	{
		Rid label = Rlabel_create("**as is**");
		CHECK(!Rlabel_get_markdown(label));
		CHECK_STR(Rlabel_get_plain_text(label), "**as is**");
		Rwidget_destroy(label);
	}
}

static void test_blocks(void) {
	Rid label;
	float one_line, h;

	CHECK_STR(plain("# Title\n\nText under it.\n\n## Second ##\nMore"), "Title\nText under it.\nSecond\nMore");
	CHECK_STR(plain("Title\n=====\n\nSub\n---\ntext"), "Title\nSub\ntext");
	CHECK_STR(plain("- one\n- two\n  - inner\n- [x] done\n- [ ] todo\n\n1. first\n2. second"), "one\ntwo\ninner\ndone\ntodo\nfirst\nsecond");
	CHECK_STR(plain("> quoted *text*\n> on two lines\n\nafter"), "quoted text on two lines\nafter");
	CHECK_STR(plain("```c\nint a = 1;\n  indented();\n```\nafter"), "int a = 1;\n  indented();\nafter");
	CHECK_STR(plain("~~~\n``` not a fence\n~~~"), "``` not a fence");
	CHECK_STR(plain("a\n\n---\n\nb"), "a\n\nb");
	CHECK_STR(plain("| A | B |\n|---|:-:|\n| 1 | **2** |\n| 3 | 4 |\n\nend"), "A\tB\n1\t2\n3\t4\nend");
	/* a table of more rows than 16 bits can count keeps them all */
	{
		const int rows = 65537;
		size_t length = 0;
		int r, lines = 1;
		char* text = (char*)malloc((size_t)rows * 6 + 16);
		const char* out;
		memcpy(text, "| h |\n|---|\n", 12);
		length = 12;
		for (r = 1; r < rows; r++) {
			memcpy(text + length, "| r |\n", 6);
			length += 6;
		}
		text[length] = 0;
		label = markdown_label(text);
		out = Rlabel_get_plain_text(label);
		for (; *out; out++) lines += *out == '\n';
		CHECK(lines == rows);
		CHECK(height_of(label) > 100000.0f);
		free(text);
	}
	/* indented with the XML element it is written in */
	CHECK_STR(plain("\n\t\t# Title\n\n\t\t- item\n\t\t  - inner\n\t"), "Title\nitem\ninner");

	/* sizes: a title is taller than a line, a paragraph wraps on the width of the label */
	label = markdown_label("one line");
	one_line = height_of(label);
	CHECK(one_line > 10.0f && one_line < 30.0f);
	label = markdown_label("# Title");
	CHECK(height_of(label) > one_line * 1.4f);
	label = markdown_label("word word word word word word word word word word word word word word word word word word word word word word word word word word word word");
	h = height_of(label);
	CHECK(h > one_line * 1.8f);
	{
		float x, y, w, hh;
		Rwidget_get_rect(label, &x, &y, &w, &hh);
		CHECK(w <= 400.5f);
	}
	/* ... unless it was told not to */
	Rlabel_set_wrap(label, R_FALSE);
	Rdraw_frame();
	CHECK_NEAR(height_of(label), one_line);
	label = markdown_label("a\n\nb\n\nc");
	CHECK(height_of(label) > one_line * 3.0f);
	label = markdown_label("```\n1\n2\n3\n4\n```");
	CHECK(height_of(label) > one_line * 4.0f);
	/* the text changes: so does the layout */
	Rlabel_set_text(label, "short");
	Rdraw_frame();
	CHECK_NEAR(height_of(label), one_line);
	CHECK_STR(Rlabel_get_plain_text(label), "short");
	/* turned off: the marks show again */
	Rlabel_set_text(label, "# T");
	Rlabel_set_markdown(label, R_FALSE);
	Rdraw_frame();
	CHECK_STR(Rlabel_get_plain_text(label), "# T");
	Rwidget_set_attribute(label, "Markdown", "true");
	CHECK(Rlabel_get_markdown(label));
	CHECK_STR(Rlabel_get_plain_text(label), "T");

	/* a long document, and odd ones, in every theme */
	{
		static const char* const documents[] = {
			"# T\n\n> - a\n> - b\n>\n> ```\n> code\n> ```\n\n| a |\n|---|\n\n1. x\n   continued\n\n   new paragraph\n2. y",
			"***\n___\n- \n-\n#\n####### seven\n|\n||\n|-|\n```",
			"[a](b) [c] (d) [e]() ![](x) <> < > <a@b.c> &; & &#; &#xZZ; \\",
			"* * *\n*a\n_\n__\n** **\n*** x ***\n`\n``\n~~~",
			"| a | b | c |\n|---|---|\n| 1 |\n| 1 | 2 | 3 | 4 | 5 |",
			"deep\n- 1\n  - 2\n    - 3\n      - 4\n        - 5\n          - 6\n            - 7\n              - 8\n                - 9\n                  - 10",
			"> 1\n>> 2\n>>> 3\n>>>> 4\n>>>>> 5\n>>>>>> 6\n>>>>>>> 7\n>>>>>>>> 8\n>>>>>>>>> 9\n>>>>>>>>>> 10"
		};
		static const RTheme themes[] = { R_THEME_DARK, R_THEME_LIGHT, R_THEME_GLASS_DARK, R_THEME_GLASS_LIGHT };
		size_t d, t;
		for (t = 0; t < sizeof(themes) / sizeof(themes[0]); t++) {
			Rtheme_apply(themes[t]);
			for (d = 0; d < sizeof(documents) / sizeof(documents[0]); d++) {
				label = markdown_label(documents[d]);
				CHECK(height_of(label) > 0.0f);
				Rwindow_set_size(g_window, 120, 300);
				Rdraw_frame();
				Rwindow_set_size(g_window, 400, 300);
				Rdraw_frame();
			}
		}
		Rtheme_apply(R_THEME_DARK);
	}
}

static void test_links(void) {
	Rid label = markdown_label("Go to [the site](https://example.com/page) or [save](action:file.save), or stay.");
	float x, y, w, h;

	Rwidget_get_rect(label, &x, &y, &w, &h);
	Rlabel_set_link_callback(label, on_link, NULL);
	g_links = 0;
	/* the first link starts after "Go to ": about 40 units in */
	Rwindow_inject_mouse_move(g_window, x + 4.0f, y + h * 0.5f);
	CHECK(Rwindow_get_hovered_widget(g_window) == label);
	test_click_at(g_window, x + 4.0f, y + h * 0.5f);
	CHECK(g_links == 0);
	{
		/* walks along the line until a click follows a link */
		float at;
		for (at = 10.0f; at < 200.0f && g_links == 0; at += 6.0f) test_click_at(g_window, x + at, y + h * 0.5f);
		CHECK(g_links == 1);
		CHECK_STR(g_link, "https://example.com/page");
		for (; at < 380.0f && strcmp(g_link, "action:file.save") != 0; at += 6.0f) test_click_at(g_window, x + at, y + h * 0.5f);
		CHECK_STR(g_link, "action:file.save");
		/* without a callback, an action link fires its action */
		Rlabel_set_link_callback(label, NULL, NULL);
		Raction_bind("file.save", on_action, NULL);
		g_actions = 0;
		test_click_at(g_window, x + at - 6.0f, y + h * 0.5f);
		CHECK(g_actions == 1);
		CHECK_STR(g_action, "file.save");
		Raction_unbind("file.save");
	}
	/* the tooltip tells where the link under the pointer goes (not for an action link), and goes after */
	label = markdown_label("See [the notes](D:/docs/notes.md), [save](action:file.save) or [the site](https://example.com/page).");
	Rwidget_get_rect(label, &x, &y, &w, &h);
	CHECK_STR(Rwidget_get_tooltip(label), "");
	{
		float at;
		int saw_notes = 0, saw_site = 0, saw_action = 0;
		for (at = 4.0f; at < w; at += 3.0f) {
			const char* tip;
			Rwindow_inject_mouse_move(g_window, x + at, y + h * 0.5f);
			tip = Rwidget_get_tooltip(label);
			if (strcmp(tip, "D:/docs/notes.md") == 0) saw_notes = 1;
			else if (strcmp(tip, "https://example.com/page") == 0) saw_site = 1;
			else if (tip[0]) saw_action = 1;
		}
		CHECK(saw_notes && saw_site && !saw_action);
		Rwindow_inject_mouse_move(g_window, x + 2.0f, y + h * 0.5f);
		CHECK_STR(Rwidget_get_tooltip(label), "");
		/* over a link again, then away from the label */
		for (at = 4.0f; at < w && !Rwidget_get_tooltip(label)[0]; at += 3.0f) Rwindow_inject_mouse_move(g_window, x + at, y + h * 0.5f);
		CHECK_STR(Rwidget_get_tooltip(label), "D:/docs/notes.md");
		Rwindow_inject_mouse_move(g_window, x + at, y + h + 40.0f);
		CHECK_STR(Rwidget_get_tooltip(label), "");
		/* a tooltip of the application stays, over a link too */
		Rwidget_set_tooltip(label, "Notes");
		for (at = 4.0f; at < w; at += 3.0f) {
			Rwindow_inject_mouse_move(g_window, x + at, y + h * 0.5f);
			if (strcmp(Rwidget_get_tooltip(label), "Notes") != 0) break;
		}
		CHECK(at >= w);
		/* the text changes under a hovered link: its address goes with it */
		Rwidget_set_tooltip(label, NULL);
		for (at = 4.0f; at < w && !Rwidget_get_tooltip(label)[0]; at += 3.0f) Rwindow_inject_mouse_move(g_window, x + at, y + h * 0.5f);
		CHECK(Rwidget_get_tooltip(label)[0] != 0);
		Rlabel_set_text(label, "no links now");
		CHECK_STR(Rwidget_get_tooltip(label), "");
	}
	/* a label without links lets the mouse through, as labels do */
	label = markdown_label("no link *here*");
	Rwidget_get_rect(label, &x, &y, &w, &h);
	Rwindow_inject_mouse_move(g_window, x + 4.0f, y + h * 0.5f);
	CHECK(Rwindow_get_hovered_widget(g_window) != label);
}

static void test_fonts(void) {
	Rid font = Rfont_get_default();
	Rid bold = Rfont_get_variant(font, R_FONT_BOLD);
	Rid italic = Rfont_get_variant(font, R_FONT_ITALIC);
	Rid both = Rfont_get_variant(font, R_FONT_BOLD_ITALIC);
	float regular_width, bold_width, height, bold_height;

	CHECK(Rfont_get_variant(font, R_FONT_REGULAR) == font);
	CHECK(Rfont_is_valid(bold) && Rfont_is_valid(italic) && Rfont_is_valid(both));
	CHECK(bold != font && italic != font && both != bold && both != italic);
	/* asked again: the same ones; the bold of the italic is the bold italic */
	CHECK(Rfont_get_variant(font, R_FONT_BOLD) == bold);
	CHECK(Rfont_get_variant(italic, R_FONT_BOLD) == both);
	CHECK(Rfont_get_variant(bold, R_FONT_REGULAR) == bold);
	/* the styles Raven derives take the same room: text does not move when its style changes */
	Rfont_measure_text(font, 14.0f, "The quick brown fox", &regular_width, &height);
	Rfont_measure_text(bold, 14.0f, "The quick brown fox", &bold_width, &bold_height);
	CHECK_NEAR(regular_width, bold_width);
	CHECK_NEAR(height, bold_height);

	/* a real font for a style */
	Rfont_set_variant(font, R_FONT_BOLD, Rfont_get_monospace());
	CHECK(Rfont_get_variant(font, R_FONT_BOLD) == Rfont_get_monospace());
	CHECK(!Rfont_is_valid(bold));
	Rfont_set_variant(font, R_FONT_BOLD, R_INVALID_ID);
	bold = Rfont_get_variant(font, R_FONT_BOLD);
	CHECK(Rfont_is_valid(bold) && bold != Rfont_get_monospace());

	EXPECT_ERRORS_BEGIN();
	Rfont_destroy(italic);
	Rfont_set_variant(font, R_FONT_REGULAR, bold);
	Rfont_set_variant(font, R_FONT_BOLD, font);
	Rfont_set_variant(italic, R_FONT_BOLD, font);
	CHECK(Rfont_get_variant(font, (RFontStyle)0) == R_INVALID_ID);
	EXPECT_ERRORS_END(5);
	CHECK(Rfont_is_valid(italic));
}

static void test_editor(void) {
	Rid editor = Rwidget_create(R_WIDGET_TEXT_EDITOR);
	Rwindow_set_content(g_window, editor);
	CHECK(!Rtext_editor_get_markdown(editor));
	Rtext_editor_set_markdown(editor, R_TRUE);
	CHECK(Rtext_editor_get_markdown(editor));
	CHECK_STR(Rtext_editor_get_language(editor), "Markdown");
	CHECK_STR(Rlanguage_for_file("notes/README.md"), "Markdown");
	Rtext_editor_set_text(editor,
		"# Title\n"
		"plain **strong** and *soft* `code` [link](url) ~~gone~~ 2 * 3\n"
		"- item\n"
		"```c\n"
		"int *a = *b;\n"
		"```\n"
		"after *the* block\n");
	Rdraw_frame();
	CHECK(Rtext_editor_get_token(editor, 0, 0) == R_TOKEN_HEADING);
	CHECK(Rtext_editor_get_token(editor, 0, 4) == R_TOKEN_HEADING);
	CHECK(Rtext_editor_get_token(editor, 1, 0) == R_TOKEN_TEXT);
	CHECK(Rtext_editor_get_token(editor, 1, 6) == R_TOKEN_STRONG);
	CHECK(Rtext_editor_get_token(editor, 1, 10) == R_TOKEN_STRONG);
	CHECK(Rtext_editor_get_token(editor, 1, 16) == R_TOKEN_TEXT);
	CHECK(Rtext_editor_get_token(editor, 1, 21) == R_TOKEN_EMPHASIS);
	CHECK(Rtext_editor_get_token(editor, 1, 28) == R_TOKEN_STRING);
	CHECK(Rtext_editor_get_token(editor, 1, 35) == R_TOKEN_LINK);
	CHECK(Rtext_editor_get_token(editor, 1, 47) == R_TOKEN_COMMENT);
	/* a star alone is a star */
	CHECK(Rtext_editor_get_token(editor, 1, 58) == R_TOKEN_TEXT);
	CHECK(Rtext_editor_get_token(editor, 2, 0) == R_TOKEN_KEYWORD);
	CHECK(Rtext_editor_get_token(editor, 2, 3) == R_TOKEN_TEXT);
	CHECK(Rtext_editor_get_token(editor, 3, 0) == R_TOKEN_PUNCTUATION);
	/* inside a block of code nothing is formatted */
	CHECK(Rtext_editor_get_token(editor, 4, 5) == R_TOKEN_STRING);
	CHECK(Rtext_editor_get_token(editor, 5, 1) == R_TOKEN_PUNCTUATION);
	CHECK(Rtext_editor_get_token(editor, 6, 7) == R_TOKEN_EMPHASIS);
	/* typing a fence changes what follows */
	Rtext_editor_set_text(editor, "```\n*a*\n");
	Rdraw_frame();
	CHECK(Rtext_editor_get_token(editor, 1, 1) == R_TOKEN_STRING);
	Rtext_editor_set_markdown(editor, R_FALSE);
	CHECK_STR(Rtext_editor_get_language(editor), "");
	Rwidget_set_attribute(editor, "Markdown", "true");
	CHECK(Rtext_editor_get_markdown(editor));
	Rdraw_frame();
}

/*
 * Marks that close nothing ("*a *a *a ..."): each one looked for a closer to
 * the end of the text, so a long line took a time that grows with its square
 * (seconds for these 90 KB, on every frame in the editor). The text is
 * still the text, and both stay fast.
 */
static void test_unclosed_marks(void) {
	static const char* const units[] = { "**a ", "__a ", "~~a ", "*a ", "_a " };
	const int repeat = 5000;
	size_t u, length = 0, unit_length;
	char* text = (char*)malloc((size_t)repeat * 5 * 4 + 1);
	Rid label, editor;
	double start;
	int r;
	for (u = 0; u < sizeof(units) / sizeof(units[0]); u++) {
		unit_length = strlen(units[u]);
		for (r = 0; r < repeat; r++) {
			memcpy(text + length, units[u], unit_length);
			length += unit_length;
		}
	}
	text[length - 1] = 0;

	start = Rget_time();
	label = markdown_label(text);
	CHECK_STR(Rlabel_get_plain_text(label), text);
	editor = Rwidget_create(R_WIDGET_TEXT_EDITOR);
	Rtext_editor_set_markdown(editor, R_TRUE);
	Rwindow_set_content(g_window, editor);
	Rtext_editor_set_text(editor, text);
	Rdraw_frame();
	Rtext_editor_insert_text(editor, "x");
	Rdraw_frame();
	CHECK(Rtext_editor_get_token(editor, 0, 1) == R_TOKEN_TEXT);
	CHECK(Rtext_editor_get_token(editor, 0, (int)length - 3) == R_TOKEN_TEXT);
	CHECK(Rget_time() - start < 2.0);
	free(text);
}

static void test_code_selection_and_copy(void) {
	const char* long_code =
		"const long_line = \"0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789\";\n"
		"const y = 2;";
	const char* long_md =
		"```zig\n"
		"const long_line = \"0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789\";\n"
		"const y = 2;\n"
		"```";
	Rid label;
	float x, y, w, h;

	/* 1. Mouse selection inside a code block preserves blank lines and indentation on Ctrl+C */
	label = markdown_label("```c\nint a = 1;\n\n  int b = 2;\n```");
	CHECK(Rlabel_get_code_copy(label));
	Rlabel_set_selectable(label, R_TRUE);
	Rdraw_frame();
	Rwidget_get_rect(label, &x, &y, &w, &h);
	Rclipboard_set_text("before");
	Rwindow_inject_mouse_move(g_window, x + 2.0f, y + 10.0f);
	Rwindow_inject_mouse_button(g_window, R_MOUSE_LEFT, R_TRUE);
	Rwindow_inject_mouse_move(g_window, x + w - 36.0f, y + h - 8.0f);
	Rwindow_inject_mouse_button(g_window, R_MOUSE_LEFT, R_FALSE);
	Rdraw_frame();
	CHECK_STR(Rlabel_get_selected_text(label), "int a = 1;\n\n  int b = 2;");
	test_key(g_window, R_KEY_C, R_MOD_CTRL);
	CHECK_STR(Rclipboard_get_text(), "int a = 1;\n\n  int b = 2;");

	/* 2. Copy button works by default even when Selectable is false, and copies full untruncated code */
	label = markdown_label(long_md);
	CHECK(!Rlabel_get_selectable(label));
	CHECK(Rlabel_get_code_copy(label));
	Rwidget_get_rect(label, &x, &y, &w, &h);
	Rclipboard_set_text("before");
	Rwindow_inject_mouse_move(g_window, x + w - 16.0f, y + 16.0f);
	CHECK(Rwindow_get_hovered_widget(g_window) == label);
	test_click_at(g_window, x + w - 16.0f, y + 16.0f);
	Rdraw_frame();
	CHECK_STR(Rclipboard_get_text(), long_code);

	/* 3. Clicking the copy button on a selectable label copies without starting a selection */
	Rlabel_set_selectable(label, R_TRUE);
	Rlabel_clear_selection(label);
	Rdraw_frame();
	Rclipboard_set_text("before");
	test_click_at(g_window, x + w - 16.0f, y + 16.0f);
	Rdraw_frame();
	CHECK_STR(Rclipboard_get_text(), long_code);
	CHECK_STR(Rlabel_get_selected_text(label), "");

	/* 4. CodeCopy can be turned off via C API and XML attribute */
	Rlabel_set_selectable(label, R_FALSE);
	Rlabel_set_code_copy(label, R_FALSE);
	CHECK(!Rlabel_get_code_copy(label));
	Rdraw_frame();
	Rclipboard_set_text("before");
	/* overflowing code block stays hit-testable for its horizontal scrollbar, but the copy button is gone */
	test_click_at(g_window, x + w - 16.0f, y + 16.0f);
	CHECK_STR(Rclipboard_get_text(), "before");
	CHECK(Rwidget_set_attribute(label, "CodeCopy", "true"));
	CHECK(Rlabel_get_code_copy(label));
	CHECK(Rwidget_set_attribute(label, "CodeCopy", "false"));
	CHECK(!Rlabel_get_code_copy(label));
	/* a non-overflowing code block with CodeCopy and Selectable off lets the mouse through */
	label = markdown_label("```c\nint a = 1;\n```");
	Rlabel_set_code_copy(label, R_FALSE);
	Rdraw_frame();
	Rwidget_get_rect(label, &x, &y, &w, &h);
	Rwindow_inject_mouse_move(g_window, x + w - 16.0f, y + 16.0f);
	CHECK(Rwindow_get_hovered_widget(g_window) != label);

	/* 5. Rendered Mermaid diagrams do not show a copy button; turning Mermaid off shows code + copy button */
	label = markdown_label("```mermaid\ngraph LR\n  A --> B\n```");
	Rwidget_get_rect(label, &x, &y, &w, &h);
	Rwindow_inject_mouse_move(g_window, x + w - 16.0f, y + 16.0f);
	CHECK(Rwindow_get_hovered_widget(g_window) != label);
	Rlabel_set_mermaid(label, R_FALSE);
	Rdraw_frame();
	Rwidget_get_rect(label, &x, &y, &w, &h);
	Rclipboard_set_text("before");
	test_click_at(g_window, x + w - 16.0f, y + 16.0f);
	CHECK_STR(Rclipboard_get_text(), "graph LR\n  A --> B");
}

static void drag_select_line(Rid window, float x0, float x1, float y) {
	/* break any multi-click chain from earlier fast test injections */
	Rwindow_inject_mouse_move(window, 1.0f, 295.0f);
	Rwindow_inject_mouse_button(window, R_MOUSE_RIGHT, R_TRUE);
	Rwindow_inject_mouse_button(window, R_MOUSE_RIGHT, R_FALSE);
	Rwindow_inject_mouse_move(window, x0, y);
	Rwindow_inject_mouse_button(window, R_MOUSE_LEFT, R_TRUE);
	Rwindow_inject_mouse_move(window, x1, y);
	Rwindow_inject_mouse_button(window, R_MOUSE_LEFT, R_FALSE);
}

static void test_code_horizontal_scroll(void) {
	const char* long_code =
		"HEAD_START 0123456789 abcdefghijklmnopqrstuvwxyz ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789 TAIL_END";
	const char* long_md =
		"```c\n"
		"HEAD_START 0123456789 abcdefghijklmnopqrstuvwxyz ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789 TAIL_END\n"
		"```";
	const char* two_blocks_md =
		"```c\n"
		"FIRST_HEAD 0123456789 abcdefghijklmnopqrstuvwxyz ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789 FIRST_TAIL\n"
		"```\n\n"
		"```c\n"
		"SECOND_HEAD 0123456789 abcdefghijklmnopqrstuvwxyz ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789 SECOND_TAIL\n"
		"```";
	Rid label, scroll;
	float short_h, long_h, wide_h;
	float x, y, w, h;

	/* 1. Overflowing code block reserves space for a horizontal scrollbar; disappears when window widens */
	label = markdown_label("```c\nint a = 1;\n```");
	short_h = height_of(label);
	label = markdown_label(long_md);
	long_h = height_of(label);
	CHECK(long_h > short_h + 4.0f);
	Rwindow_set_size(g_window, 1400, 300);
	Rdraw_frame();
	wide_h = height_of(label);
	CHECK_NEAR(wide_h, short_h);
	Rwindow_set_size(g_window, 400, 300);
	Rdraw_frame();
	CHECK_NEAR(height_of(label), long_h);

	/* 2. Track click and thumb drag scroll horizontally and keep selection & copy button working */
	Rlabel_set_selectable(label, R_TRUE);
	Rdraw_frame();
	Rwidget_get_rect(label, &x, &y, &w, &h);
	/* before scrolling: visible text starts at HEAD_START and does not show TAIL_END */
	drag_select_line(g_window, x + 8.0f, x + w - 40.0f, y + 14.0f);
	CHECK(strstr(Rlabel_get_selected_text(label), "HEAD_START") != NULL);
	CHECK(strstr(Rlabel_get_selected_text(label), "TAIL_END") == NULL);

	/* click right end of scrollbar track: scrolls right without starting a text selection */
	Rlabel_clear_selection(label);
	test_click_at(g_window, x + w - 12.0f, y + h - 6.0f);
	Rdraw_frame();
	CHECK_STR(Rlabel_get_selected_text(label), "");
	/* selecting across visible area now hits TAIL_END (scrolled into view) */
	drag_select_line(g_window, x + 10.0f, x + w - 34.0f, y + 14.0f);
	CHECK(strstr(Rlabel_get_selected_text(label), "TAIL_END") != NULL);
	CHECK(strstr(Rlabel_get_selected_text(label), "HEAD_START") == NULL);

	/* copy button on 1-line overflowing block stays clickable above the scrollbar and copies full code */
	Rclipboard_set_text("before");
	test_click_at(g_window, x + w - 16.0f, y + 14.0f);
	Rdraw_frame();
	CHECK_STR(Rclipboard_get_text(), long_code);

	/* drag thumb back to the left end: HEAD_START returns into view */
	Rwindow_inject_mouse_move(g_window, x + w - 16.0f, y + h - 6.0f);
	Rwindow_inject_mouse_button(g_window, R_MOUSE_LEFT, R_TRUE);
	Rwindow_inject_mouse_move(g_window, x + 8.0f, y + h - 6.0f);
	Rwindow_inject_mouse_button(g_window, R_MOUSE_LEFT, R_FALSE);
	Rdraw_frame();
	drag_select_line(g_window, x + 8.0f, x + w - 40.0f, y + 14.0f);
	CHECK(strstr(Rlabel_get_selected_text(label), "HEAD_START") != NULL);
	CHECK(strstr(Rlabel_get_selected_text(label), "TAIL_END") == NULL);

	/* 3. Vertical wheel bubbles to outer ScrollBox; horizontal wheel & Shift+wheel scroll code block */
	{
		Rid filler = Rlabel_create("a\n\nb\n\nc\n\nd\n\ne\n\nf\n\ng\n\nh\n\ni\n\nj\n\nk\n\nl\n\nm\n\nn\n\no");
		float sx = 0.0f, sy = 0.0f;
		scroll = Rwidget_create(R_WIDGET_SCROLL_BOX);
		label = Rlabel_create(long_md);
		Rlabel_set_markdown(label, R_TRUE);
		Rlabel_set_selectable(label, R_TRUE);
		Rwidget_add_child(scroll, label);
		Rwidget_add_child(scroll, filler);
		Rwindow_set_content(g_window, scroll);
		Rdraw_frame();
		Rwidget_get_rect(label, &x, &y, &w, &h);

		/* plain vertical wheel scrolls outer ScrollBox, not the code block */
		Rwindow_inject_mouse_move(g_window, x + 40.0f, y + 14.0f);
		Rwindow_inject_mouse_wheel(g_window, 0.0f, -2.0f);
		Rdraw_frame();
		Rscroll_box_get_offset(scroll, &sx, &sy);
		CHECK(sy > 0.0f);

		/* reset outer scroll, then horizontal wheel scrolls code block right without scrolling outer box */
		Rscroll_box_set_offset(scroll, 0.0f, 0.0f);
		Rdraw_frame();
		Rwidget_get_rect(label, &x, &y, &w, &h);
		Rwindow_inject_mouse_move(g_window, x + 40.0f, y + 14.0f);
		Rwindow_inject_mouse_wheel(g_window, -20.0f, 0.0f);
		Rdraw_frame();
		Rscroll_box_get_offset(scroll, &sx, &sy);
		CHECK_NEAR(sy, 0.0f);
		drag_select_line(g_window, x + 10.0f, x + w - 34.0f, y + 14.0f);
		CHECK(strstr(Rlabel_get_selected_text(label), "TAIL_END") != NULL);
		CHECK(strstr(Rlabel_get_selected_text(label), "HEAD_START") == NULL);

		/* Shift + wheel scrolls code block back left */
		Rwindow_inject_mouse_move(g_window, x + 40.0f, y + 14.0f);
		Rwindow_inject_key(g_window, R_KEY_LEFT_SHIFT, R_TRUE, R_MOD_SHIFT);
		Rwindow_inject_mouse_wheel(g_window, 0.0f, 20.0f);
		Rwindow_inject_key(g_window, R_KEY_LEFT_SHIFT, R_FALSE, 0);
		Rdraw_frame();
		drag_select_line(g_window, x + 8.0f, x + w - 40.0f, y + 14.0f);
		CHECK(strstr(Rlabel_get_selected_text(label), "HEAD_START") != NULL);
		CHECK(strstr(Rlabel_get_selected_text(label), "TAIL_END") == NULL);
	}

	/* 4. Multiple code blocks scroll independently and render across all themes */
	{
		static const RTheme themes[] = { R_THEME_DARK, R_THEME_LIGHT, R_THEME_GLASS_DARK, R_THEME_GLASS_LIGHT };
		size_t t;
		label = markdown_label(two_blocks_md);
		Rlabel_set_selectable(label, R_TRUE);
		Rdraw_frame();
		Rwidget_get_rect(label, &x, &y, &w, &h);
		/* scroll only the first code block via horizontal wheel near its top */
		Rwindow_inject_mouse_move(g_window, x + 40.0f, y + 14.0f);
		Rwindow_inject_mouse_wheel(g_window, -20.0f, 0.0f);
		Rdraw_frame();
		/* first block scrolled to FIRST_TAIL; second block stays at SECOND_HEAD */
		drag_select_line(g_window, x + 10.0f, x + w - 34.0f, y + 14.0f);
		CHECK(strstr(Rlabel_get_selected_text(label), "FIRST_TAIL") != NULL);
		CHECK(strstr(Rlabel_get_selected_text(label), "FIRST_HEAD") == NULL);
		drag_select_line(g_window, x + 8.0f, x + w - 40.0f, y + h - 28.0f);
		CHECK(strstr(Rlabel_get_selected_text(label), "SECOND_HEAD") != NULL);
		CHECK(strstr(Rlabel_get_selected_text(label), "SECOND_TAIL") == NULL);
		for (t = 0; t < sizeof(themes) / sizeof(themes[0]); t++) {
			Rtheme_apply(themes[t]);
			Rdraw_frame();
		}
		Rtheme_apply(R_THEME_DARK);
	}
}

int main(void) {
	if (!test_init(0)) {
		printf("test_markdown: cannot initialize Raven\n");
		return 1;
	}
	g_window = Rwindow_create("Markdown", 400, 300, R_WINDOW_DEFAULT);
	RUN(test_inline);
	RUN(test_blocks);
	RUN(test_links);
	RUN(test_fonts);
	RUN(test_editor);
	RUN(test_unclosed_marks);
	RUN(test_code_selection_and_copy);
	RUN(test_code_horizontal_scroll);
	Rwindow_destroy(g_window);
	Rshutdown();
	return test_report("test_markdown");
}
