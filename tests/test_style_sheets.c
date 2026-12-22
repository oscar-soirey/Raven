/**
 * Raven tests - style sheets: themes written with the syntax of CSS
 * (selectors, variables, colors, errors, damaged files), what a change of
 * the tree does to the styles, and the ready-made sheets of the library.
 */

#include "test.h"

#include <stdlib.h>
#include <time.h>

/* The color a widget uses for a role, as 0xRRGGBBAA. */
static unsigned color_of(Rid widget, RColorRole role) {
	float r, g, b, a;
	Rwidget_get_color(widget, role, &r, &g, &b, &a);
	return ((unsigned)(r * 255.0f + 0.5f) << 24) | ((unsigned)(g * 255.0f + 0.5f) << 16) | ((unsigned)(b * 255.0f + 0.5f) << 8) | (unsigned)(a * 255.0f + 0.5f);
}

static unsigned theme_color(RColorRole role) {
	float r, g, b, a;
	Rtheme_get_color(role, &r, &g, &b, &a);
	return ((unsigned)(r * 255.0f + 0.5f) << 24) | ((unsigned)(g * 255.0f + 0.5f) << 16) | ((unsigned)(b * 255.0f + 0.5f) << 8) | (unsigned)(a * 255.0f + 0.5f);
}

static void temp_path(char* path, size_t size, const char* name) {
	const char* temp = getenv("TMPDIR") ? getenv("TMPDIR") : (getenv("TEMP") ? getenv("TEMP") : "/tmp");
	snprintf(path, size, "%s/%s", temp, name);
}

static int use_sheet(const char* css) {
	const char* name = Rtheme_load_from_memory(css, 0);
	return name && Rtheme_use(name);
}

/* What the library says, kept to be read. */
static char g_said[8192];
static int g_said_count;

static void keep_errors(RError code, RSeverity severity, const char* detail) {
	size_t length = strlen(g_said);
	(void)code;
	(void)severity;
	g_said_count++;
	snprintf(g_said + length, sizeof(g_said) - length, "%s\n", detail);
}

static void listen_begin(void) {
	g_said[0] = '\0';
	g_said_count = 0;
	Rerror_set_callback(keep_errors);
}

static void listen_end(void) {
	Rerror_set_callback(test_error_callback);
}

#define CHECK_SAID(text) do { \
	g_test_checks++; \
	if (!strstr(g_said, (text))) { \
		g_test_failures++; \
		printf("  FAIL %s:%d: \"%s\" was not said; said:\n%s", __FILE__, __LINE__, (text), g_said); \
	} \
} while (0)

/* ---------------------------------------------------------------------------
 *  The theme itself: :root, variables, colors
 * ------------------------------------------------------------------------- */

static void test_root(void) {
	float r, g, b, a;
	const char* name = Rtheme_load_from_memory(
		"\xEF\xBB\xBF/* a sheet */\n"
		"@charset \"utf-8\";\n"
		":root {\n"
		"  name: \"Night Shift\"; look: raven-dark; motion: smooth;\n"
		"  --brand: #FF6A00; --panel-color: var(--deep); --deep: rgb(16, 32, 48);\n"
		"  accent: var(--brand); accent-pressed: #102030;\n"
		"  background: #010203; color: hsl(120, 100%, 50%);\n"
		"  panel: var(--panel-color);\n"
		"  popup: rgba(255 0 0 / 50%);\n"
		"  header: var(--missing, #0A0B0C);\n"
		"  input: transparent;\n"
		"  track: #abc;\n"
		"  handle: #11223344;\n"
		"  border-radius: 9px; control-height: 31px; font-size: 15;\n"
		"  glass-frost: 50%;\n"
		"  syntax-keyword: #FF0000;\n"
		"}\n", 0);
	CHECK_STR(name, "Night Shift");
	CHECK(Rtheme_use("night shift"));
	CHECK(theme_color(R_COLOR_ACCENT) == 0xFF6A00FFu);
	CHECK(theme_color(R_COLOR_FOCUS) == 0xFF6A00FFu);
	CHECK(theme_color(R_COLOR_ACCENT_PRESSED) == 0x102030FFu);
	CHECK(theme_color(R_COLOR_WINDOW) == 0x010203FFu);
	CHECK(theme_color(R_COLOR_TEXT) == 0x00FF00FFu);
	/* (a variable is found wherever it is given) */
	CHECK(theme_color(R_COLOR_PANEL) == 0x102030FFu);
	CHECK(theme_color(R_COLOR_POPUP) == 0xFF000080u);
	CHECK(theme_color(R_COLOR_HEADER) == 0x0A0B0CFFu);
	CHECK((theme_color(R_COLOR_INPUT) & 0xFFu) == 0);
	CHECK(theme_color(R_COLOR_TRACK) == 0xAABBCCFFu);
	CHECK(theme_color(R_COLOR_HANDLE) == 0x11223344u);
	CHECK_NEAR(Rtheme_get_metric(R_METRIC_CORNER_RADIUS), 9.0f);
	CHECK_NEAR(Rtheme_get_metric(R_METRIC_CONTROL_HEIGHT), 31.0f);
	CHECK_NEAR(Rtheme_get_metric(R_METRIC_FONT_SIZE), 15.0f);
	CHECK_NEAR(Rtheme_get_metric(R_METRIC_GLASS_FROST) * 10.0f, 5.0f);
	Rtheme_get_token_color(R_TOKEN_KEYWORD, &r, &g, &b, &a);
	CHECK(r > 0.99f && g < 0.01f && b < 0.01f);
	CHECK(Rtheme_is_dark());

	/* no look: the sheet follows the one in use, as an XML theme does */
	Rlook_set(R_LOOK_RAVEN_DARK);
	CHECK(use_sheet(":root { name: Follower; panel: #123456; }"));
	CHECK(Rtheme_is_dark());
	Rlook_set(R_LOOK_RAVEN_LIGHT);
	CHECK_STR(Rtheme_get_name(), "Follower");
	CHECK(!Rtheme_is_dark());
	CHECK(theme_color(R_COLOR_PANEL) == 0x123456FFu);
	CHECK(use_sheet(":root { name: Told; color-scheme: dark; }"));
	CHECK(Rtheme_is_dark());
	Rlook_set(R_LOOK_RAVEN_DARK);
	Rtheme_use("Dark");
}

/* ---------------------------------------------------------------------------
 *  Selectors and the cascade
 * ------------------------------------------------------------------------- */

static const char g_tree_xml[] =
	"<Window Width=\"500\" Height=\"400\"><VBox Name=\"root\">"
	"<Border Name=\"bar\" Class=\"toolbar\"><HBox Name=\"row\">"
	"<Button Name=\"direct\" Text=\"A\"/>"
	"<Border Name=\"group\" Class=\"group\"><Button Name=\"deep\" Class=\"big red\" Text=\"B\"/></Border>"
	"</HBox></Border>"
	"<Border Name=\"other\"><VBox Name=\"place\"><Button Name=\"plain\" Text=\"C\"/></VBox></Border>"
	"<Label Name=\"label\" Class=\"red\">Text</Label>"
	"</VBox></Window>";

static Rid tree(void) {
	return Rwindow_create_from_xml(g_tree_xml, strlen(g_tree_xml));
}

/* The panel color of a widget under a sheet that gives `panel` in several rules: which one won. */
static unsigned winner(Rid widget, const char* css) {
	CHECK(use_sheet(css));
	return color_of(widget, R_COLOR_PANEL) >> 8;
}

static void test_cascade(void) {
	Rid window = tree();
	Rid deep = Rwidget_find(window, "deep"), direct = Rwidget_find(window, "direct"), plain = Rwidget_find(window, "plain");
	Rid label = Rwidget_find(window, "label");

	/* the later of two equals, whatever is between them */
	CHECK(winner(deep, "Button { panel: #000001 } Button { panel: #000002 }") == 2);
	CHECK(winner(deep, "Button { panel: #000001 } .red { panel: #000002 } Button { panel: #000003 }") == 2);
	/* (the same selector again is another rule: it does not carry the first one along) */
	CHECK(winner(deep, ".red { panel: #000001 } .big { panel: #000002 } .red { popup: #000003 }") == 2);
	/* *, a type, a class, two classes, a type and a class, a name */
	CHECK(winner(plain, "* { panel: #000001 }") == 1);
	CHECK(winner(deep, "Button { panel: #000002 } * { panel: #000001 }") == 2);
	CHECK(winner(deep, ".red { panel: #000002 } Button { panel: #000001 }") == 2);
	CHECK(winner(deep, ".red.big { panel: #000002 } Button.red { panel: #000001 }") == 2);
	CHECK(winner(deep, "Button.red { panel: #000002 } .red { panel: #000001 }") == 2);
	CHECK(winner(deep, "#deep { panel: #000002 } Button.red.big { panel: #000001 }") == 2);
	/* ancestors count too: any number of types is less than one class */
	CHECK(winner(deep, "Border Button { panel: #000002 } Button { panel: #000001 }") == 2);
	CHECK(winner(deep, ".red { panel: #000002 } VBox Border HBox Border Button { panel: #000001 }") == 2);
	CHECK(winner(deep, "#bar Button { panel: #000002 } .toolbar .group .red.big { panel: #000001 }") == 2);
	/* several classes: all of them */
	CHECK(use_sheet(".red.big { panel: #000007 }"));
	CHECK(color_of(deep, R_COLOR_PANEL) == 0x000007FFu);
	CHECK(color_of(label, R_COLOR_PANEL) != 0x000007FFu);
	/* a list */
	CHECK(use_sheet("Label, #plain ,Button.big { panel: #000008 }"));
	CHECK(color_of(label, R_COLOR_PANEL) == 0x000008FFu);
	CHECK(color_of(plain, R_COLOR_PANEL) == 0x000008FFu);
	CHECK(color_of(deep, R_COLOR_PANEL) == 0x000008FFu);
	CHECK(color_of(direct, R_COLOR_PANEL) != 0x000008FFu);

	/* what was given to the widget itself wins over any selector */
	Rwidget_set_color(plain, R_COLOR_PANEL, 0.0f, 0.0f, 1.0f, 1.0f);
	CHECK(color_of(plain, R_COLOR_PANEL) == 0x0000FFFFu);

	/* the styles of the C API are rules after those of the sheet */
	CHECK(use_sheet("Button { panel: #000001 }"));
	Rtheme_set_style_color("Button", NULL, R_COLOR_PANEL, 1.0f, 1.0f, 1.0f, 1.0f);
	CHECK(color_of(direct, R_COLOR_PANEL) == 0xFFFFFFFFu);

	Rwindow_destroy(window);
	Rtheme_use("Dark");
}

static void test_combinators(void) {
	Rid window = tree();
	Rid deep = Rwidget_find(window, "deep"), direct = Rwidget_find(window, "direct"), plain = Rwidget_find(window, "plain");

	#define HAS(widget) (color_of((widget), R_COLOR_PANEL) == 0x000009FFu)
	CHECK(use_sheet(".toolbar Button { panel: #000009 }"));
	CHECK(HAS(deep) && HAS(direct) && !HAS(plain));
	CHECK(use_sheet("HBox > Button { panel: #000009 }"));
	CHECK(!HAS(deep) && HAS(direct) && !HAS(plain));
	CHECK(use_sheet(".toolbar > Button { panel: #000009 }"));
	CHECK(!HAS(deep) && !HAS(direct));
	CHECK(use_sheet(".toolbar>HBox>Border>Button { panel: #000009 }"));
	CHECK(HAS(deep) && !HAS(direct));
	/* the group nearest to the button does not fit, the one above it does */
	CHECK(use_sheet("VBox > Border Button { panel: #000009 }"));
	CHECK(HAS(deep) && HAS(direct) && HAS(plain));
	CHECK(use_sheet("Border Border Button { panel: #000009 }"));
	CHECK(HAS(deep) && !HAS(direct) && !HAS(plain));
	CHECK(use_sheet("Border Border Border Button { panel: #000009 }"));
	CHECK(!HAS(deep) && !HAS(direct));
	CHECK(use_sheet("#bar .group > * { panel: #000009 }"));
	CHECK(HAS(deep) && !HAS(direct));

	/* widgets of the same type and classes, told apart by where they are: also once painted */
	CHECK(use_sheet("Button { control-height: 32px } #bar Button { control-height: 40px }"));
	Rdraw_frame();
	CHECK_NEAR(Rwidget_get_metric(direct, R_METRIC_CONTROL_HEIGHT), 40.0f);
	CHECK_NEAR(Rwidget_get_metric(plain, R_METRIC_CONTROL_HEIGHT), 32.0f);
	{
		float x, y, w, h;
		Rwidget_get_rect(plain, &x, &y, &w, &h);
		CHECK_NEAR(h, 32.0f);
	}
	Rwindow_destroy(window);
	Rtheme_use("Dark");
}

/* A match is kept until what it depends on changes. */
static void test_tree_changes(void) {
	Rid window = tree();
	Rid deep = Rwidget_find(window, "deep"), plain = Rwidget_find(window, "plain"), other = Rwidget_find(window, "other");
	Rid bar = Rwidget_find(window, "bar"), group = Rwidget_find(window, "group"), row = Rwidget_find(window, "row");
	Rid place = Rwidget_find(window, "place");
	Rid loose, inner;

	CHECK(use_sheet(".toolbar Button { panel: #000009 } #save { panel: #00000A } #save Button { popup: #00000B }"));
	Rdraw_frame();
	CHECK(HAS(deep) && !HAS(plain));

	/* the classes of an ancestor */
	Rwidget_add_class(other, "toolbar");
	CHECK(HAS(plain));
	Rwidget_remove_class(other, "toolbar");
	CHECK(!HAS(plain));
	Rwidget_set_class(bar, NULL);
	CHECK(!HAS(deep));
	Rwidget_set_attribute(bar, "Class", "wide toolbar");
	CHECK(HAS(deep));

	/* a name: of the widget, of an ancestor */
	Rwidget_set_name(plain, "save");
	CHECK(color_of(plain, R_COLOR_PANEL) == 0x00000AFFu);
	Rwidget_set_attribute(plain, "Name", "plain");
	CHECK(color_of(plain, R_COLOR_PANEL) != 0x00000AFFu);
	Rwidget_set_name(group, "save");
	CHECK(color_of(deep, R_COLOR_POPUP) == 0x00000BFFu);
	Rwidget_set_name(group, "group");
	CHECK(color_of(deep, R_COLOR_POPUP) != 0x00000BFFu);

	/* another parent, in the same window */
	Rwidget_add_child(row, plain);
	CHECK(HAS(plain));
	Rwidget_add_child(place, plain);
	CHECK(!HAS(plain));
	/* a whole branch, whose widgets do not move themselves */
	Rwidget_add_child(place, group);
	CHECK(!HAS(deep));
	Rwidget_add_child(row, group);
	CHECK(HAS(deep));

	/* widgets that are in no window */
	loose = Rwidget_create(R_WIDGET_BORDER);
	inner = Rwidget_add_child(loose, Rbutton_create("Loose"));
	CHECK(!HAS(inner));
	{
		Rid holder = Rwidget_create(R_WIDGET_BORDER);
		Rwidget_set_class(holder, "toolbar");
		CHECK(!HAS(inner));
		Rwidget_add_child(holder, loose);
		CHECK(HAS(inner));
		Rwidget_remove_child(holder, loose);
		CHECK(!HAS(inner));
		Rwidget_destroy(holder);
	}
	Rwidget_destroy(loose);

	/* the sheet of a part of the window, whose selectors look above that part */
	CHECK(Rtheme_load_from_memory(":root { name: Part } .outside Button { panel: #000009 }", 0) != NULL);
	Rtheme_use("Dark");
	CHECK(Rwidget_set_theme(other, "Part"));
	Rwidget_add_child(place, plain = Rbutton_create("New"));
	CHECK(!HAS(plain));
	Rwidget_set_class(Rwidget_find(window, "root"), "outside");
	CHECK(HAS(plain));
	CHECK(!HAS(deep));

	Rwindow_destroy(window);
	Rtheme_use("Dark");
}

/* ---------------------------------------------------------------------------
 *  Properties
 * ------------------------------------------------------------------------- */

static void test_properties(void) {
	const char* xml =
		"<Window Width=\"500\" Height=\"400\"><VBox>"
		"<Border Name=\"card\" Class=\"card\"><Label Name=\"in\">In</Label></Border>"
		"<ListView Name=\"list\" Class=\"card\" Items=\"a|b\"/>"
		"<Button Name=\"danger\" Class=\"danger\" Style=\"Primary\" Text=\"Delete\"/>"
		"<TextInput Name=\"field\"/>"
		"</VBox></Window>";
	Rid window = Rwindow_create_from_xml(xml, strlen(xml));
	Rid card = Rwidget_find(window, "card"), list = Rwidget_find(window, "list"), danger = Rwidget_find(window, "danger");
	Rid field = Rwidget_find(window, "field");
	char path[512];
	char* saved;
	size_t size = 0;

	CHECK(use_sheet(
		".card { background: #112233; border: 2px solid #445566; border-radius: 7px; color: #778899; material: tinted-glass; }"
		".danger { accent-color: #CC0000; }"
		"TextInput { font-size: 21px; accent: #00CC00; }"
		"Button:hover { background: #ABCDEF; opacity: 50%; }"
		"Button.danger:hover:active::part(focus) { border-color: #010101; border-width: 3px; }"
		"Slider::part(scroll-thumb) { box-shadow: 0 4px 12px rgb(0 0 0 / 40%); shape: none; }"
		"Border { box-shadow: none; border-top-color: #0F0F0F; }"));
	/* the background is the one of the widget, whichever role it draws it from */
	CHECK(color_of(card, R_COLOR_PANEL) == 0x112233FFu);
	CHECK(color_of(list, R_COLOR_INPUT) == 0x112233FFu);
	CHECK(color_of(list, R_COLOR_BORDER) == 0x445566FFu);
	CHECK(color_of(card, R_COLOR_TEXT) == 0x778899FFu);
	CHECK_NEAR(Rwidget_get_metric(card, R_METRIC_CORNER_RADIUS), 7.0f);
	CHECK_NEAR(Rwidget_get_metric(list, R_METRIC_BORDER_WIDTH), 2.0f);
	CHECK(Rwidget_get_material(card) == R_MATERIAL_TINTED_GLASS);
	/* accent-color brings its shades, "accent" is the role alone */
	CHECK(color_of(danger, R_COLOR_ACCENT) == 0xCC0000FFu);
	CHECK(color_of(danger, R_COLOR_ACCENT_HOVERED) != theme_color(R_COLOR_ACCENT_HOVERED));
	CHECK(color_of(field, R_COLOR_ACCENT) == 0x00CC00FFu);
	CHECK(color_of(field, R_COLOR_ACCENT_HOVERED) == theme_color(R_COLOR_ACCENT_HOVERED));
	CHECK_NEAR(Rwidget_get_metric(field, R_METRIC_FONT_SIZE), 21.0f);
	Rdraw_frame();

	/* saved as XML, the selectors go along, and are read back the same */
	temp_path(path, sizeof(path), "raven_test_sheet_saved.xml");
	CHECK(Rtheme_save(path, "Kept"));
	saved = (char*)Rfile_read(path, &size);
	CHECK(saved != NULL);
	if (saved) {
		CHECK(strstr(saved, "Selector=\".card\"") != NULL);
		CHECK(strstr(saved, "Selector=\"Button.danger:Hovered:Pressed::part(Focus)\"") != NULL);
		CHECK(strstr(saved, "Selector=\"Slider::part(ScrollThumb)\" ShadowColor=\"#00000066\" ShadowSize=\"12\" Shape=\"None\"") != NULL);
		CHECK(strstr(saved, "Background=\"#ABCDEF\"") != NULL && strstr(saved, "Opacity=\"0.5\"") != NULL);
		Rmemory_free(saved);
	}
	Rtheme_use("Dark");
	CHECK(color_of(card, R_COLOR_PANEL) != 0x112233FFu);
	CHECK_STR(Rtheme_load(path), "Kept");
	CHECK(Rtheme_use("Kept"));
	CHECK(color_of(card, R_COLOR_PANEL) == 0x112233FFu);
	CHECK(color_of(list, R_COLOR_INPUT) == 0x112233FFu);
	CHECK(color_of(danger, R_COLOR_ACCENT) == 0xCC0000FFu);
	remove(path);

	/* the same selectors in a theme written by hand in XML */
	CHECK(use_sheet("<Theme Name=\"Xml\" Look=\"RavenDark\"><Style Selector=\"VBox &gt; .card\" Background=\"#010203\"/></Theme>"));
	CHECK(color_of(card, R_COLOR_PANEL) == 0x010203FFu);
	Rwindow_destroy(window);
	Rtheme_use("Dark");
}

/* ---------------------------------------------------------------------------
 *  Mistakes and damaged files
 * ------------------------------------------------------------------------- */

static void test_mistakes(void) {
	Rid window = tree();
	Rid plain = Rwidget_find(window, "plain");
	const char* name;

	listen_begin();
	name = Rtheme_load_from_memory(
		":root {\n"                                   /* 1 */
		"  name: Odd;\n"
		"  panel: red-ish;\n"                         /* 3 */
		"  window: #101010;\n"
		"  speed: 3;\n"                               /* 5 */
		"  track: var(--nowhere);\n"
		"}\n"
		"Buton { panel: #111111 }\n"                  /* 8 */
		"Button:hovering { panel: #111111 }\n"
		"Button + Label { panel: #111111 }\n"         /* 10 */
		"Button {\n"
		"  margin: 4px;\n"                            /* 12 */
		"  border-radius: 2em;\n"
		"  panel #222222;\n"                          /* 14 */
		"  popup: #333333 !important;\n"
		"  Label { panel: #111111 }\n"                /* 16 */
		"  header: #444444;\n"
		"}\n"
		"Border:hover Button { panel: #111111 }\n"    /* 19 */
		"Button::part(elbow) { background: #111111 }\n"
		"Button:hover { font-size: 12px }\n"          /* 21 */
		"@media print { Button { panel: #111111 } }\n"
		"Label { --local: 1; }\n"                     /* 23 */
		"VBox { background: #111111 }\n"
		"Label, Button, Checkbox { track: nope; panel: #555555 }\n" /* 25 */
		"Slider::part(thumb) { width: 40px }\n"        /* 26 */
		"Button { selection: #666666", 0);
	listen_end();
	CHECK_STR(name, "Odd");
	CHECK_SAID(":3: 'red-ish' is not a color");
	CHECK_SAID(":5: 'speed' is not a property of :root");
	CHECK_SAID(":6: no variable is called '--nowhere'");
	CHECK_SAID(":8: 'Buton': no widget is called 'Buton'");
	CHECK_SAID(":9: 'Button:hovering': ':hovering' is not a state");
	CHECK_SAID(":10: 'Button + Label': '+' is not supported");
	CHECK_SAID(":12: 'margin' is not a property");
	CHECK_SAID(":13: '2em' is not a number");
	CHECK_SAID(":14: expected 'property: value;'");
	CHECK_SAID(":15: !important is ignored");
	CHECK_SAID(":16: a rule cannot be inside another one");
	CHECK_SAID(":19: 'Border:hover Button': a state or a part is only read on the last element");
	CHECK_SAID(":20: 'Button::part(elbow)': no part is called 'elbow'");
	CHECK_SAID(":21: 'font-size' is not a property of a part or of a state");
	CHECK_SAID(":22: @media is not known");
	CHECK_SAID(":23: '--local': variables are only read in :root");
	CHECK_SAID(":24: a VBox draws no background");
	CHECK_SAID(":25: 'nope' is not a color");
	CHECK_SAID(":26: 'width' is not a property");
	CHECK_SAID(":27: the block of this rule is not closed");
	/* once each, and nothing else (three selectors share line 25) */
	CHECK(g_said_count == 20);
	/* the rest is used */
	CHECK(Rtheme_use("Odd"));
	CHECK(theme_color(R_COLOR_WINDOW) == 0x101010FFu);
	CHECK(color_of(plain, R_COLOR_POPUP) == 0x333333FFu);
	CHECK(color_of(plain, R_COLOR_HEADER) == 0x444444FFu);
	CHECK(color_of(plain, R_COLOR_PANEL) == 0x555555FFu);
	CHECK(color_of(plain, R_COLOR_SELECTION) == 0x666666FFu);

	/* what is no sheet at all is refused, as an XML file that cannot be read */
	EXPECT_ERRORS_BEGIN();
	CHECK(Rtheme_load_from_memory("just some words", 0) == NULL);
	CHECK(Rtheme_load_from_memory("/* nothing */", 0) == NULL);
	CHECK(Rtheme_load_from_memory("   ", 0) == NULL);
	CHECK(Rtheme_load_from_memory(":root { name: Dark }", 0) == NULL);
	EXPECT_ERRORS_END(4);
	Rwindow_destroy(window);
	Rtheme_use("Dark");
}

/* Texts made to hurt: each is read (or refused) in no time, and the library goes on. */
static void test_damaged(void) {
	static const char* const texts[] = {
		"{", "}", "{}", "{}{}{}", "}}}}{{{{", "a{b:c", "a{b", "a{", ":", "::", "a::{}", "#{}", ".{}", ">{a:b}", "a>{a:b}", "Button >> Label{panel:red}",
		"/*", "/**/", "/*/{}", "\"", "'{'", "Button{panel:\"}", "Button{panel:'\n}", "@", "@{", "@a{{{}", "@a;", "Button{:red}", "Button{panel:}", "Button{panel:;}",
		"Button{panel:var(}", "Button{panel:var()}", "Button{panel:var(--a}", "Button{panel:var(,)}", "Button{panel:var(--a,)}", "Button{panel:rgb(}",
		"Button{panel:rgb()}", "Button{panel:rgb(1,2,3,4,5)}", "Button{panel:hsl(1e30 5% 5%)}", "Button{panel:rgb(-1e30 1e30 0)}", "Button{border:}",
		"Button{border:1px 2px solid solid red}", "Button{box-shadow:0 0 0 0 0 0 0}", "Button:hover:hover::part(knob)::part(knob){size:1}",
		"Button{panel:url(}", "Button{material:url()}", ":root{font:url()}", ":root{name:\"\"}", ":root{name:url(}", "\xFF\xFE{\xFF:\xFE}", "Button{opacity:%}",
		":root{--a:var(--a);panel:var(--a)}", ":root{--a:var(--b);--b:var(--a);panel:var(--b)}", ":root,:root,:root{}", "Button,,{panel:red}", ",{}", "Button.{panel:red}",
		"Selector{selector:a}", "Button{selector:Label;widget:Label;part:Knob;state:Hovered}"
	};
	size_t i, k, size;
	char* text;
	clock_t start;
	Rid window = tree();

	EXPECT_ERRORS_BEGIN();
	for (i = 0; i < sizeof(texts) / sizeof(texts[0]); i++) {
		const char* name = Rtheme_load_from_memory(texts[i], 0);
		if (name) Rtheme_use(name);
		Rdraw_frame();
	}
	/* every prefix of a sheet, and the sheet with each byte changed */
	{
		static const char sheet[] = ":root{name:Cut;--a:#102030;panel:var(--a, red)}\n/* c */ .a > Button#b:hover::part(knob), Label{color:rgb(1 2 3 / 4%);border:1px solid #fff}";
		char copy[sizeof(sheet)];
		for (i = 1; i < sizeof(sheet); i++) {
			const char* name = Rtheme_load_from_memory(sheet, i);
			if (name) Rtheme_use(name);
		}
		for (i = 0; i + 1 < sizeof(sheet); i++) {
			static const char bytes[] = { '\0', '{', '}', '(', ')', '"', ';', ':', '>', '/', '\x80' };
			for (k = 0; k < sizeof(bytes); k++) {
				memcpy(copy, sheet, sizeof(sheet));
				copy[i] = bytes[k];
				Rtheme_load_from_memory(copy, sizeof(copy) - 1);
			}
		}
	}

	/* large ones: nested, repeated, growing */
	size = 900000;
	text = (char*)malloc(size + 1);
	text[size] = '\0';
	start = clock();
	memset(text, '{', size);
	Rtheme_load_from_memory(text, size);
	memset(text, '(', size);
	memcpy(text, "Button{panel:", 13);
	Rtheme_load_from_memory(text, size);
	for (i = 0; i + 6 <= size; i += 6) memcpy(text + i, ":root,", 6);
	memcpy(text + size - 40, "{panel:red;window:blue;track:#fff;a:b;}  ", 40);
	Rtheme_load_from_memory(text, size);
	for (i = 0; i + 16 <= size; i += 16) memcpy(text + i, "* *>*{size:1px;}", 16);
	{
		const char* name = Rtheme_load_from_memory(text, size);
		CHECK(name != NULL);
		if (name) Rtheme_use(name);
		Rdraw_frame();
	}
	/* a variable that doubles at each step: 2^40 copies, if nothing stopped it */
	{
		size_t length = (size_t)snprintf(text, size, ":root{name:Laughs;--v0:#fff #fff;");
		for (i = 1; i <= 40; i++) length += (size_t)snprintf(text + length, size - length, "--v%d:var(--v%d) var(--v%d);", (int)i, (int)i - 1, (int)i - 1);
		for (i = 0; i < 2000; i++) length += (size_t)snprintf(text + length, size - length, "panel:var(--v%d);", (int)(i % 40) + 1);
		length += (size_t)snprintf(text + length, size - length, "window:#010203}");
		CHECK_STR(Rtheme_load_from_memory(text, length), "Laughs");
		CHECK(Rtheme_use("Laughs"));
		CHECK(theme_color(R_COLOR_WINDOW) == 0x010203FFu);
	}
	CHECK((double)(clock() - start) / CLOCKS_PER_SEC < 20.0);
	free(text);
	/* larger than a sheet can be */
	text = (char*)malloc(2u << 20);
	memset(text, ' ', 2u << 20);
	memcpy(text, "Button{panel:red}", 17);
	CHECK(Rtheme_load_from_memory(text, 2u << 20) == NULL);
	free(text);
	EXPECT_ERRORS_END(50);

	Rwindow_destroy(window);
	Rtheme_use("Dark");
}

/* ---------------------------------------------------------------------------
 *  Files
 * ------------------------------------------------------------------------- */

static void test_files(void) {
	char path[512], xml[900];
	Rid window, button;
	const char* first = "Border Button { panel: #000009 }";
	const char* second = "Border > Button { panel: #00000A }\n";
	const char* half = "Border > Button { panel: #00000B";

	temp_path(path, sizeof(path), "raven_test_sheet.css");
	CHECK(Rfile_write(path, first, strlen(first)));
	/* Theme="file.css", named after the file */
	snprintf(xml, sizeof(xml), "<Window Width=\"300\" Height=\"200\"><Border Name=\"border\" Theme=\"%s\"><Button Name=\"button\" Text=\"A\"/></Border></Window>", path);
	window = Rwindow_create_from_xml(xml, strlen(xml));
	button = Rwidget_find(window, "button");
	CHECK(HAS(button));
	CHECK_STR(Rwidget_get_theme(button), "raven_test_sheet");
	Rdraw_frame();
	/* saved again: what uses it follows */
	CHECK(Rfile_write(path, second, strlen(second)));
	CHECK(Rxml_check_files() >= 1);
	CHECK(color_of(button, R_COLOR_PANEL) == 0x00000AFFu);
	/* caught half written: tried again before it is taken as it is */
	CHECK(Rfile_write(path, half, strlen(half)));
	EXPECT_ERRORS_BEGIN();
	Rxml_check_files();
	EXPECT_ERRORS_END(0);
	CHECK(Rfile_write(path, first, strlen(first)));
	EXPECT_ERRORS_BEGIN();
	Rxml_check_files();
	EXPECT_ERRORS_END(0);
	CHECK(HAS(button));
	/* the other way in, and a damaged XML file is not taken for a sheet */
	CHECK_STR(Rtheme_load(path), "raven_test_sheet");
	remove(path);
	temp_path(path, sizeof(path), "raven_test_not_a_sheet.xml");
	CHECK(Rfile_write(path, first, strlen(first)));
	EXPECT_ERRORS_BEGIN();
	CHECK(Rtheme_load(path) == NULL);
	EXPECT_ERRORS_END(1);
	remove(path);
	Rwindow_destroy(window);
}

/* ---------------------------------------------------------------------------
 *  The ready-made sheets
 * ------------------------------------------------------------------------- */

static float luminance(RColorRole role) {
	float c[4];
	int i;
	Rtheme_get_color(role, &c[0], &c[1], &c[2], &c[3]);
	for (i = 0; i < 3; i++) c[i] = c[i] <= 0.04045f ? c[i] / 12.92f : powf((c[i] + 0.055f) / 1.055f, 2.4f);
	return 0.2126f * c[0] + 0.7152f * c[1] + 0.0722f * c[2];
}

static float contrast(RColorRole a, RColorRole b) {
	float x = luminance(a), y = luminance(b);
	return x > y ? (x + 0.05f) / (y + 0.05f) : (y + 0.05f) / (x + 0.05f);
}

static void test_ready_made(void) {
	const char* xml =
		"<Window Width=\"500\" Height=\"400\"><Border Class=\"window\"><HBox>"
		"<Border Class=\"sidebar\"><VBox><Label Class=\"muted\">M</Label><ListView Name=\"list\" Items=\"a|b\" Selected=\"0\" Height=\"60\"/><Button Text=\"B\"/></VBox></Border>"
		"<VBox><Border Class=\"toolbar\"><HBox><Label Class=\"title\">T</Label><Button Text=\"A\"/><Button Text=\"P\" Style=\"Primary\"/></HBox></Border>"
		"<Border Class=\"card\"><Button Name=\"danger\" Text=\"D\" Class=\"danger\" Style=\"Primary\"/></Border>"
		"<TextInput/><Slider/><Checkbox/><TextEditor Language=\"c\" Text=\"int a;\"/></VBox></HBox></Border></Window>";
	Rid window = Rwindow_create_from_xml(xml, strlen(xml));
	Rid list = Rwidget_find(window, "list"), danger = Rwidget_find(window, "danger");
	int count = Rtheme_get_style_sheet_count(), i;

	CHECK(count == 5);
	CHECK(Rtheme_get_style_sheet_name(-1) == NULL);
	CHECK(Rtheme_get_style_sheet_name(count) == NULL);
	/* the errors of a sheet would fail the test here: it has none */
	for (i = 0; i < count; i++) {
		const char* name = Rtheme_get_style_sheet_name(i);
		CHECK(name != NULL);
		CHECK(Rtheme_use(name));
		CHECK_STR(Rtheme_get_name(), name);
		/* what people read can be read (WCAG 2, AA) */
		if (contrast(R_COLOR_TEXT, R_COLOR_WINDOW) < 4.5f || contrast(R_COLOR_TEXT, R_COLOR_PANEL) < 4.5f ||
			contrast(R_COLOR_TOOLTIP_TEXT, R_COLOR_TOOLTIP) < 4.5f || contrast(R_COLOR_ACCENT_TEXT, R_COLOR_ACCENT) < 3.0f) {
			printf("  %s: text %.1f, panel %.1f, tooltip %.1f, accent %.1f\n", name, (double)contrast(R_COLOR_TEXT, R_COLOR_WINDOW),
				(double)contrast(R_COLOR_TEXT, R_COLOR_PANEL), (double)contrast(R_COLOR_TOOLTIP_TEXT, R_COLOR_TOOLTIP), (double)contrast(R_COLOR_ACCENT_TEXT, R_COLOR_ACCENT));
			CHECK(!"contrast");
		}
		/* the classes they all know */
		CHECK((color_of(list, R_COLOR_INPUT) & 0xFFu) == 0);
		CHECK(color_of(danger, R_COLOR_ACCENT) != theme_color(R_COLOR_ACCENT));
		Rdraw_frame();
#ifdef RAVEN_TEST_SHEETS
		/* what is in the library is what its file says (python3 tools/embed_sheets.py) */
		{
			char path[700], file[64];
			char* first;
			char* second;
			size_t size = 0, k;
			for (k = 0; name[k] && k + 1 < sizeof(file); k++) file[k] = (char)(name[k] >= 'A' && name[k] <= 'Z' ? name[k] + 32 : name[k]);
			file[k] = '\0';
			temp_path(path, sizeof(path), "raven_test_ready_made.xml");
			CHECK(Rtheme_save(path, "Same"));
			first = (char*)Rfile_read(path, &size);
			snprintf(path, sizeof(path), "%s/%s.css", RAVEN_TEST_SHEETS, file);
			/* (it takes the place of the one of the library, which has the same name) */
			CHECK_STR(Rtheme_load(path), name);
			temp_path(path, sizeof(path), "raven_test_ready_made.xml");
			CHECK(Rtheme_save(path, "Same"));
			second = (char*)Rfile_read(path, &size);
			CHECK(first && second && strcmp(first, second) == 0);
			Rmemory_free(first);
			Rmemory_free(second);
			remove(path);
		}
#endif
	}
	/* a sheet for one window */
	Rtheme_use("Dark");
	CHECK(Rwindow_set_theme(window, "Vellum"));
	CHECK_STR(Rwidget_get_theme(list), "Vellum");
	CHECK((color_of(list, R_COLOR_INPUT) & 0xFFu) == 0);
	Rdraw_frame();
	Rwindow_destroy(window);
}

/* The first use of a sheet of the library, by a widget: its selectors about ancestors work. */
static void test_first_use(void) {
	Rid button = Rbutton_create("A"), border = Rwidget_create(R_WIDGET_BORDER);
	Rwidget_add_child(border, button);
	CHECK(Rwidget_set_theme(border, "Lounge"));
	CHECK((color_of(button, R_COLOR_CONTROL_BORDER) & 0xFFu) != 0);
	Rwidget_set_class(border, "sidebar");
	CHECK((color_of(button, R_COLOR_CONTROL_BORDER) & 0xFFu) == 0);
	Rwidget_destroy(border);
	/* the font one of them brings goes away with it */
	CHECK(Rtheme_use("Phosphor"));
	CHECK(Rtheme_get_font() == Rfont_get_monospace());
	CHECK(Rtheme_use("Graphite"));
	CHECK(Rtheme_get_font() == Rfont_get_default());
	Rtheme_use("Phosphor");
	Rtheme_use("Dark");
	CHECK(Rtheme_get_font() == Rfont_get_default());
}

/* A theme of the application with the name of a ready-made one takes its place. */
static void test_same_name(void) {
	CHECK_STR(Rtheme_load_from_memory("<Theme Name=\"Vellum\" Look=\"RavenDark\"><Colors Panel=\"#123456\"/></Theme>", 0), "Vellum");
	CHECK(Rtheme_use("Vellum"));
	CHECK(theme_color(R_COLOR_PANEL) == 0x123456FFu);
	Rtheme_use("Dark");
}

int main(void) {
	if (!test_init(0)) {
		printf("test_style_sheets: cannot initialize Raven\n");
		return 1;
	}
	/* (first: no theme that looks at ancestors was loaded yet) */
	RUN(test_first_use);
	RUN(test_root);
	RUN(test_cascade);
	RUN(test_combinators);
	RUN(test_tree_changes);
	RUN(test_properties);
	RUN(test_mistakes);
	RUN(test_damaged);
	RUN(test_files);
	RUN(test_ready_made);
	RUN(test_same_name);
	Rshutdown();
	return test_report("test_style_sheets");
}
