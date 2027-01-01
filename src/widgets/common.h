/**
 * Raven - widgets/common.h
 * Shared by the widget implementations: class declarations and helpers for
 * text, scrollbars and single-line text editing.
 */

#ifndef RVN_WIDGETS_COMMON_H
#define RVN_WIDGETS_COMMON_H

#include "../widget/widget.h"
#include "../render/font.h"

/* ---------------------------------------------------------------------------
 *  Classes (one per file of this folder)
 * ------------------------------------------------------------------------- */

extern const rvn_widget_class_t rvn_class_vbox;
extern const rvn_widget_class_t rvn_class_hbox;
extern const rvn_widget_class_t rvn_class_grid;
extern const rvn_widget_class_t rvn_class_uniform_grid;
extern const rvn_widget_class_t rvn_class_overlay;
extern const rvn_widget_class_t rvn_class_border;
extern const rvn_widget_class_t rvn_class_size_box;
extern const rvn_widget_class_t rvn_class_spacer;
extern const rvn_widget_class_t rvn_class_scroll_box;
extern const rvn_widget_class_t rvn_class_splitter;
extern const rvn_widget_class_t rvn_class_wrap_box;
extern const rvn_widget_class_t rvn_class_canvas;
extern const rvn_widget_class_t rvn_class_switcher;
extern const rvn_widget_class_t rvn_class_tab_view;
extern const rvn_widget_class_t rvn_class_expander;
extern const rvn_widget_class_t rvn_class_label;
extern const rvn_widget_class_t rvn_class_button;
extern const rvn_widget_class_t rvn_class_checkbox;
extern const rvn_widget_class_t rvn_class_slider;
extern const rvn_widget_class_t rvn_class_progress_bar;
extern const rvn_widget_class_t rvn_class_image;
extern const rvn_widget_class_t rvn_class_text_input;
extern const rvn_widget_class_t rvn_class_spin_box;
extern const rvn_widget_class_t rvn_class_combo_box;
extern const rvn_widget_class_t rvn_class_separator;
extern const rvn_widget_class_t rvn_class_list_view;
extern const rvn_widget_class_t rvn_class_tree_view;
extern const rvn_widget_class_t rvn_class_tile_view;
extern const rvn_widget_class_t rvn_class_menu_bar;
extern const rvn_widget_class_t rvn_class_menu;
extern const rvn_widget_class_t rvn_class_menu_item;
extern const rvn_widget_class_t rvn_class_viewport;
extern const rvn_widget_class_t rvn_class_custom;
extern const rvn_widget_class_t rvn_class_text_editor;
extern const rvn_widget_class_t rvn_class_header_bar;
extern const rvn_widget_class_t rvn_class_file_browser;
extern const rvn_widget_class_t rvn_class_dock_area;
extern const rvn_widget_class_t rvn_class_island;
extern const rvn_widget_class_t rvn_class_background_blur;
extern const rvn_widget_class_t rvn_class_color_picker;
extern const rvn_widget_class_t rvn_class_timeline;
extern const rvn_widget_class_t rvn_class_node_graph;
extern const rvn_widget_class_t rvn_class_block_editor;
extern const rvn_widget_class_t rvn_class_table;
extern const rvn_widget_class_t rvn_class_date_picker;
extern const rvn_widget_class_t rvn_class_time_picker;
extern const rvn_widget_class_t rvn_class_toast;
extern const rvn_widget_class_t rvn_class_breadcrumb;
extern const rvn_widget_class_t rvn_class_rating;
extern const rvn_widget_class_t rvn_class_pagination;
extern const rvn_widget_class_t rvn_class_plot;
extern const rvn_widget_class_t rvn_class_pdf_view;
extern const rvn_widget_class_t rvn_class_chart;
extern const rvn_widget_class_t rvn_class_map_view;
extern const rvn_widget_class_t rvn_class_carousel;
extern const rvn_widget_class_t rvn_class_system_web_view;
extern const rvn_widget_class_t rvn_class_diff_view;
extern const rvn_widget_class_t rvn_class_mermaid_view;
extern const rvn_widget_class_t rvn_class_tree_table;
extern const rvn_widget_class_t rvn_class_rich_text_editor;
extern const rvn_widget_class_t rvn_class_video_view;
extern const rvn_widget_class_t rvn_class_lottie_view;

/** Internal class types, outside of the public enum. */
#define RVN_WIDGET_INTERNAL_COMBO_LIST ((RWidgetType)((int)R_WIDGET_LAST_ + 1))
#define RVN_WIDGET_INTERNAL_COMPLETION ((RWidgetType)((int)R_WIDGET_LAST_ + 2))
#define RVN_WIDGET_INTERNAL_CALENDAR ((RWidgetType)((int)R_WIDGET_LAST_ + 3))

/* ---- widgets/date_picker.c: dates of the Gregorian calendar (months 1..12, weekdays 0 = Sunday) ---- */
int  rvn_date_days_in_month(int year, int month);
int  rvn_date_valid(int year, int month, int day);
int  rvn_date_weekday(int year, int month, int day);
void rvn_date_today(int* year, int* month, int* day);
/** "YYYY-MM-DD"; R_FALSE when it is not a valid date. */
int  rvn_date_parse(const char* text, int* year, int* month, int* day);
/** The name of a month or of a day: the locale's (keys Raven.Month1.., Raven.Day0..) or English. */
const char* rvn_date_month_name(int month);
const char* rvn_date_day_name(int weekday);

/* ---- widgets/date_picker.c: a date picker and its calendar as a screen reader sees them ---- */
#define RVN_CALENDAR_ITEM_SELECTED 1u
#define RVN_CALENDAR_ITEM_DISABLED 2u
#define RVN_CALENDAR_ITEM_FOCUSED  4u
#define RVN_CALENDAR_ITEM_PRESET   8u
/** The value of the field: the date as shown, or the range spoken ("from 12 March 2026 to 18 March 2026"). */
void rvn_date_picker_describe(const rvn_widget_t* picker, char* out, size_t size);
int  rvn_date_picker_is_range_picker(const rvn_widget_t* picker);
/** The items of an open calendar: its presets, then the days of the months shown. */
int  rvn_calendar_item_count(const rvn_widget_t* calendar);
/** The name ("Thursday 12 March 2026"), the rectangle in the calendar and RVN_CALENDAR_ITEM_* of an item; R_FALSE past the last one. */
int  rvn_calendar_item_info(const rvn_widget_t* calendar, int item, char* name, size_t size, rvn_rect_t* rect, uint32_t* flags);
/** The item at a point of the calendar, -1: none. */
int  rvn_calendar_item_at(const rvn_widget_t* calendar, float x, float y);
/** Chooses an item as a click does. */
void rvn_calendar_item_press(rvn_widget_t* calendar, int item);
/** The range the calendar shows (the one being chosen, else the one chosen), spoken; "" for none. */
void rvn_calendar_describe(const rvn_widget_t* calendar, char* out, size_t size);

/** Panels sharing Rpanel_set_spacing start with this layout. */
typedef struct rvn_spaced_panel_t {
	rvn_widget_t base;
	float spacing;
} rvn_spaced_panel_t;

/** Case-insensitive comparison of an attribute name, inside a set_attribute function. */
#define RVN_ATTR(literal) (rvn_stricmp(name, (literal)) == 0)

/* ---------------------------------------------------------------------------
 *  Text helpers (widgets/common.c)
 * ------------------------------------------------------------------------- */

/** Font size of a widget: `size` if positive, else its R_METRIC_FONT_SIZE. */
float rvn_widget_font_size(const rvn_widget_t* widget, float size);
/** Width of a single line of text for a widget. */
float rvn_widget_text_width(const rvn_widget_t* widget, Rid font, float size, const char* text);
/** Height of one line of text for a widget. */
float rvn_widget_line_height(const rvn_widget_t* widget, Rid font, float size);
/** Calls the typed callback result and then the action of the widget; R_TRUE while the widget is alive. */
int rvn_widget_alive(const rvn_widget_t* widget);
/** Draws the keyboard focus outline of a widget when it should be visible. */
void rvn_paint_focus(const rvn_widget_t* widget, RPainter* painter, float radius);

/* ---------------------------------------------------------------------------
 *  Glass themes (widgets/common.c)
 *
 *  With a glass theme (g_rvn.theme.glass) the widgets draw their surfaces
 *  with the helpers below instead of flat boxes. The tint of each kind of
 *  surface comes from a color role, so the palette still drives the look.
 * ------------------------------------------------------------------------- */

typedef enum rvn_surface_t {
	/** Buttons, combo boxes: R_COLOR_CONTROL, _HOVERED, _PRESSED. */
	RVN_SURFACE_CONTROL,
	/** Primary buttons: R_COLOR_ACCENT, _HOVERED, _PRESSED. */
	RVN_SURFACE_ACCENT,
	/** Text fields: R_COLOR_INPUT. */
	RVN_SURFACE_INPUT,
	/** Bars across the window: R_COLOR_PANEL. */
	RVN_SURFACE_BAR,
	/** Panels (Border with the glass material): R_COLOR_PANEL. */
	RVN_SURFACE_PANEL,
	/** Menus, drop-down lists, tooltips: R_COLOR_POPUP. */
	RVN_SURFACE_POPUP,
	/** A knob being dragged: almost clear, strongly refracting. */
	RVN_SURFACE_LENS
} rvn_surface_t;

/** Corner radius of a control of the given height: its metric, or half the height (a capsule) with a glass theme. */
float rvn_control_radius(const rvn_widget_t* widget, float height);
/** Look of a kind of surface in the current theme; `hover` and `press` are 0..1. */
void rvn_glass_style(const rvn_widget_t* widget, rvn_surface_t kind, float hover, float press, rvn_glass_t* glass);
/** Applies the glass metrics of the theme (R_METRIC_GLASS_...) to a glass made by hand. */
void rvn_glass_tune(const rvn_widget_t* widget, rvn_glass_t* glass);
/** Glass surface with one radius, dimmed when the painter is disabled. */
void rvn_paint_surface(RPainter* painter, const rvn_widget_t* widget, rvn_rect_t rect, float radius,
	rvn_surface_t kind, float hover, float press);
/**
 * Background of a hovered or selected row: a plain rectangle, or an inset
 * rounded one with a glass theme.
 */
void rvn_paint_row(RPainter* painter, const rvn_widget_t* widget, rvn_rect_t row, rvn_color_t color);
/** Eased hover / pressed state of a widget for the glass themes (widget->anim). */
float rvn_widget_hover(rvn_widget_t* widget, RPainter* painter, int hovered);
float rvn_widget_press(rvn_widget_t* widget, RPainter* painter, int pressed);
/**
 * Squash and stretch: sets the transform of the widget from its press state
 * (rvn_widget_press), `amount` being the part of its height it loses when
 * fully pressed. To call from the paint function, every time.
 */
void rvn_widget_squash(rvn_widget_t* widget, float press, float amount);
/** A solid knob with a soft shadow (slider, switch), or a lens of clear glass while `press` is 1. */
void rvn_paint_knob(RPainter* painter, const rvn_widget_t* widget, rvn_rect_t rect, float press);
/** R_TRUE when the widget lies on a header bar (macOS 26 makes the controls of bars glass). */
int rvn_widget_on_bar(const rvn_widget_t* widget);

/* ---------------------------------------------------------------------------
 *  The look of Windows 11 (widgets/common.c)
 *
 *  The colors of Fluent that are not color roles of Raven, worked out from
 *  the theme (dark or light), and the base looks shared by several widgets.
 * ------------------------------------------------------------------------- */

typedef enum rvn_fluent_t {
	/** The edge of controls that is not ControlBorder: the bottom one in the light, the top one in the dark. */
	RVN_FLUENT_STROKE_EDGE,
	/** Outlines of check boxes and radio buttons, the bottom line of fields, the arrows. */
	RVN_FLUENT_STRONG_STROKE,
	/** The edges of an accent button: top, bottom. */
	RVN_FLUENT_ACCENT_EDGE_TOP,
	RVN_FLUENT_ACCENT_EDGE_BOTTOM,
	/** Flat controls pressed (SubtleFillColorTertiary). */
	RVN_FLUENT_SUBTLE_PRESSED,
	/** Check boxes and radio buttons that are off: at rest, hovered, pressed. */
	RVN_FLUENT_ALT_FILL,
	RVN_FLUENT_ALT_FILL_HOVERED,
	RVN_FLUENT_ALT_FILL_PRESSED,
	RVN_FLUENT_TEXT_SECONDARY,
	RVN_FLUENT_TEXT_ON_ACCENT_SECONDARY,
	RVN_FLUENT_TEXT_ON_ACCENT_DISABLED,
	RVN_FLUENT_CONTROL_DISABLED,
	RVN_FLUENT_ACCENT_DISABLED,
	/** A field being typed into. */
	RVN_FLUENT_INPUT_ACTIVE,
	/** The solid round of the thumb of a slider, of the knob of a switch that is on. */
	RVN_FLUENT_SOLID_CONTROL,
	/** The inner line of the focus ring. */
	RVN_FLUENT_FOCUS_INNER,
	/** The button that closes a window, under the pointer. */
	RVN_FLUENT_CLOSE,
	RVN_FLUENT_CLOSE_PRESSED,
	/** A card (an expander) and its outline. */
	RVN_FLUENT_CARD,
	RVN_FLUENT_CARD_BORDER
} rvn_fluent_t;

rvn_color_t rvn_fluent(const rvn_widget_t* widget, rvn_fluent_t token);
/**
 * Base look of a button of Windows (Button, ComboBox...): `states` tells its
 * style (RVN_STATE_PRIMARY, RVN_STATE_FLAT) and its state. An rvn_part_base_t.
 */
void rvn_fluent_button_look(const rvn_widget_t* widget, int part, uint32_t states, rvn_part_look_t* look, const void* context);
/** Base look of a field of Windows (TextInput, SpinBox): the bottom line darkens, and turns to the accent when focused. */
void rvn_fluent_field_look(const rvn_widget_t* widget, int part, uint32_t states, rvn_part_look_t* look, const void* context);
/** Base look of a flyout of Windows (menus, the list of a combo box, tooltips). */
void rvn_fluent_popup_look(const rvn_widget_t* widget, int part, uint32_t states, rvn_part_look_t* look, const void* context);
/** A row of a list, a menu, a tree (hovered, pressed, selected) of Windows: inset, rounded, with the pill of the selection. */
void rvn_fluent_paint_item(RPainter* painter, const rvn_widget_t* widget, rvn_rect_t row, uint32_t states, int indicator, float indicator_shown);
/** The look of a surface of a popup (menus, list of a combo box), with its shadow, for any look. */
void rvn_paint_popup_surface(RPainter* painter, const rvn_widget_t* widget, rvn_rect_t rect, float radius, float shadow);
/** A chevron of Windows (the glyph of Segoe Fluent Icons, or drawn when the system has no such font). `angle` as rvn_paint_chevron. */
void rvn_fluent_paint_chevron(RPainter* painter, const rvn_widget_t* widget, float cx, float cy, float size, float angle, rvn_color_t color);

/** Base look of a row of Windows (RVN_PART_ITEM) and of the pill of the selection (RVN_PART_INDICATOR). */
void rvn_fluent_item_look(const rvn_widget_t* widget, int part, uint32_t states, rvn_part_look_t* look, const void* context);

/* ---------------------------------------------------------------------------
 *  The looks of the platforms (widgets/platform_looks.c)
 *
 *  What a widget drawn in the look of a platform (rvn_widget_family not
 *  RVN_FAMILY_RAVEN) asks, whatever the platform: Windows (widgets/common.c),
 *  macOS (Aqua) and GNOME (libadwaita).
 * ------------------------------------------------------------------------- */

/** The kinds of rows: of a list (a list, a tree, the list of a combo box), of a menu, of a bar (the titles of a menu bar). */
#define RVN_ITEM_LIST 0
#define RVN_ITEM_MENU 1
#define RVN_ITEM_BAR  2

/** The color of the text of a widget seen through: the greys of libadwaita and of AppKit. */
rvn_color_t rvn_platform_ink(const rvn_widget_t* widget, float alpha);
/** Secondary text (shortcuts, placeholders, glyphs) of the platform. */
rvn_color_t rvn_platform_secondary(const rvn_widget_t* widget);
/** rvn_part_base_t of a button (states: RVN_STATE_PRIMARY, RVN_STATE_FLAT), of a field, of a flyout or a tooltip. */
void rvn_platform_button_look(const rvn_widget_t* widget, int part, uint32_t states, rvn_part_look_t* look, const void* context);
void rvn_platform_field_look(const rvn_widget_t* widget, int part, uint32_t states, rvn_part_look_t* look, const void* context);
void rvn_platform_popup_look(const rvn_widget_t* widget, int part, uint32_t states, rvn_part_look_t* look, const void* context);
/** A row (RVN_PART_ITEM) or the pill of its selection (RVN_PART_INDICATOR), with the styles. */
void rvn_platform_item_look(const rvn_widget_t* widget, int part, uint32_t states, int kind, rvn_part_look_t* look);
/** Draws a row: its background, and the pill when it is selected (Windows). */
void rvn_platform_paint_item(RPainter* painter, const rvn_widget_t* widget, rvn_rect_t row, uint32_t states, int kind, float indicator_shown);
/** The color of the text of a row in its states (white on the selection of macOS...). */
rvn_color_t rvn_platform_item_foreground(const rvn_widget_t* widget, uint32_t states, int kind);
/** A chevron of the platform; `angle` as rvn_paint_chevron. */
void rvn_platform_paint_chevron(RPainter* painter, const rvn_widget_t* widget, float cx, float cy, float size, float angle, rvn_color_t color);
/** The frame of a list or a tree (a card on Windows and GNOME, a bordered table on macOS), with the styles of the widget. */
void rvn_platform_paint_list_frame(RPainter* painter, const rvn_widget_t* widget, rvn_rect_t rect, uint32_t states);
/** A row of a list inset in its line, as the platform draws it. */
rvn_rect_t rvn_platform_row(const rvn_widget_t* widget, rvn_rect_t line);
/** macOS: the ring of the focus around a field (`focus`: 0..1); nothing on the other platforms. */
void rvn_platform_paint_field_focus(RPainter* painter, const rvn_widget_t* widget, rvn_rect_t rect, float focus, float radius);

/** Where a source of `size` texels goes in an area, and which part of it shows (widgets/image.c). */
void rvn_image_fit(RStretch stretch, rvn_vec2_t size, float width, float height, const float uv_in[4],
	rvn_rect_t* rect, float uv_out[4]);
int  rvn_parse_stretch(const char* value, RStretch* stretch);
/** Texture / font of a file named in an attribute, loaded once (xml/xml_loader.c). */
Rid rvn_xml_texture(const char* path);
Rid rvn_xml_font(const char* path);
/** Theme named in an attribute: the name of a theme, or the path of a theme file (widget/theme.c). NULL after reporting the error. */
const rvn_theme_t* rvn_xml_theme(const char* value);
void rvn_xml_shutdown(void);
/** A mouse button was pressed on `hit` (NULL: on nothing): the unfolded islands of the window it is not in fold (widgets/island.c). */
void rvn_islands_pressed(rvn_window_t* window, rvn_widget_t* hit, int on_popup);
/* the island in the camera housing of the screen (widget/window.c places it there) */
int rvn_island_wants_notch(const rvn_widget_t* island);
/** The size of the housing it lives in, in logical units (0, 0: it is in its window again). */
void rvn_island_set_notch(rvn_widget_t* island, float width, float height);
/** The largest of its folded and unfolded capsules (after a measure). */
rvn_vec2_t rvn_island_extent(const rvn_widget_t* island);
/** An island of the window asked for the housing, or does not any more: widget/window.c looks again. */
void rvn_window_notch_changed(rvn_window_t* window);
void rvn_islands_shutdown(void);
/* ---- widgets/map_view.c: the markers of a MapView as the children a screen reader sees ---- */
/** The marker at `index` (in the order they were added): its label and the rectangle of its pin. R_FALSE past the last. */
int  rvn_map_view_marker_info(const rvn_widget_t* widget, int index, const char** label, rvn_rect_t* rect);
/** What a click on the marker at `index` does (its callback). */
void rvn_map_view_press_marker(rvn_widget_t* widget, int index);
/* ---- widgets/text_input.c: a TextInput held by another widget (the editor of a cell, the field of a combo box) ---- */
/** Selects from `start` to `end` (bytes; the caret at `end`). */
void rvn_text_input_set_selection(rvn_widget_t* input, int start, int end);
/** Room kept free at the right of the text (the arrow of a combo box). */
void rvn_text_input_set_inset(rvn_widget_t* input, float right);
/* ---- widgets/combo_box.c: the list of a combo box as a screen reader sees it ---- */
/** The combo box a list belongs to. */
rvn_widget_t* rvn_combo_list_owner(const rvn_widget_t* list);
/** The list of a combo box when it is open, else NULL. */
rvn_widget_t* rvn_combo_box_open_list(const rvn_widget_t* combo);
/** Rows shown (those that match what was typed); a row saying that nothing matches is not counted. */
int  rvn_combo_list_row_count(const rvn_widget_t* list);
/** The text of a row and the rectangle it has in the list; R_FALSE past the last row. */
int  rvn_combo_list_row_info(const rvn_widget_t* list, int row, const char** text, rvn_rect_t* rect);
/** The highlighted row (-1: none); the row of the selected item. */
int  rvn_combo_list_hot(const rvn_widget_t* list);
int  rvn_combo_list_selected_row(const rvn_widget_t* list);
/** Chooses a row, as a click does (the list closes). */
void rvn_combo_list_choose(rvn_widget_t* list, int row);

/* ---- widgets/diff_view.c: the rows of a diff view, for screen readers ---- */
int rvn_diff_view_row_at(rvn_widget_t* widget, float x, float y);
rvn_rect_t rvn_diff_view_row_rect(rvn_widget_t* widget, int row);
/** "added line 12: return 0;", "removed line 7: ...; added line 7: ...", "40 unchanged lines, folded". */
void rvn_diff_view_describe_row(rvn_widget_t* widget, int row, rvn_text_t* out);
int rvn_diff_view_row_is_fold(rvn_widget_t* widget, int row);

/* ---- widgets/mermaid_view.c: Mermaid diagrams, for the view and the Markdown ---- */
struct rvn_mm_t;
/** Lays a diagram out in a font and a size; `bold` receives the bold of the font (for the painting). */
void rvn_mermaid_layout(struct rvn_mm_t* mm, Rid font, float size, Rid* bold);
/** The colors of the slots of a scene (RVN_MM_C_COUNT_ of them), from the theme of a widget or the theme of the diagram. */
void rvn_mermaid_colors(const rvn_widget_t* widget, const struct rvn_mm_t* mm, rvn_color_t* colors);
/** Paints a laid out diagram with its top left corner at (x, y), at a scale. */
void rvn_mermaid_paint(const struct rvn_mm_t* mm, RPainter* painter, float x, float y, float scale, const rvn_color_t* colors, Rid font, Rid bold);
/** Closes PDFium when a PdfView opened it (widgets/pdf_view.c). */
void rvn_pdf_shutdown(void);
/** Releases what the file dialogs remember (widgets/dialogs.c). */
void rvn_dialogs_shutdown(void);
/** A window to show a dialog in: the one given, else any, else a new one (*created). */
rvn_window_t* rvn_dialog_window(Rid id, const char* title, int width, int height, int* created);
/** Shows a dialog and runs the application until it closes; returns its result. */
int rvn_dialog_wait(rvn_window_t* window, rvn_widget_t* content);

/* PDF documents written by the application (widgets/pdf_document.c), freed by Rshutdown. */
void rvn_pdf_documents_shutdown(void);
/* PDFium for printing (widgets/pdf_view.c): `data` must outlive the document. */
void* rvn_pdfium_open(const void* data, size_t size, const char* password);
int rvn_pdfium_page_count(void* document);
int rvn_pdfium_page_size(void* document, int index, double* width, double* height);
int rvn_pdfium_render_bgra(void* document, int index, uint8_t* pixels, int width, int height);
void rvn_pdfium_close(void* document);
#if defined(RAVEN_PLATFORM_COCOA)
/* The print panel of macOS (platform/cocoa/cocoa_print.m); `window` is an NSWindow or NULL. */
int rvn_cocoa_print_pdf(const char* data, size_t size, const char* title, const char* printer, int copies,
	int show_panel, const char* output, const char* password, void* window);
#endif

/* ---------------------------------------------------------------------------
 *  Formatted text (widgets/markdown.c), used by the labels
 * ------------------------------------------------------------------------- */

/** A Markdown text, parsed, and laid out for a width. */
typedef struct rvn_md_t rvn_md_t;

/* The looks of a span of text. */
#define RVN_MD_BOLD      (1u << 0)
#define RVN_MD_ITALIC    (1u << 1)
#define RVN_MD_CODE      (1u << 2)
#define RVN_MD_STRIKE    (1u << 3)
/** The line ends after this span. */
#define RVN_MD_BREAK     (1u << 4)
/** <u>...</u> */
#define RVN_MD_UNDERLINE (1u << 5)

rvn_md_t* rvn_md_parse(const char* source);
void rvn_md_free(rvn_md_t* md);
/**
 * Places the text for a font, a size and a width (0: nothing wraps) and
 * returns the room it takes. Cheap when nothing changed. UI thread only.
 */
rvn_vec2_t rvn_md_layout(rvn_md_t* md, const rvn_widget_t* widget, Rid font, float size, float width);
typedef struct rvn_md_paint_t {
	int hot_link;
	int sel_from, sel_to;
	rvn_color_t selection;
	int code_copy;
	int hot_copy;
	int pressed_copy;
	int copied_block;
} rvn_md_paint_t;

/** Draws what the last layout placed, from (x, y) in the widget (boxes, selection, text runs, code scrollbars, copy buttons). */
void rvn_md_paint(rvn_md_t* md, const rvn_widget_t* widget, RPainter* painter, float x, float y, rvn_color_t color, const rvn_md_paint_t* state);
/** Link at a point of the laid out text, or -1. */
int rvn_md_link_at(const rvn_md_t* md, float x, float y);
/** Address of a link, or NULL. */
const char* rvn_md_link(const rvn_md_t* md, int link);
int rvn_md_link_count(const rvn_md_t* md);
/** The text without its marks, appended to `out`. */
void rvn_md_plain_text(const rvn_md_t* md, rvn_text_t* out);
/** Draws the ```mermaid blocks as diagrams (on after parsing) or as code. */
void rvn_md_set_mermaid(rvn_md_t* md, int enabled);
/** Shows a copy button on fenced code blocks (on after parsing). */
void rvn_md_set_code_copy(rvn_md_t* md, int enabled);
/** How many fenced code blocks are shown as code (excluding rendered Mermaid diagrams). */
int rvn_md_code_block_count(const rvn_md_t* md);
/** Code block whose copy button contains (x, y), or -1. */
int rvn_md_code_copy_at(const rvn_md_t* md, float x, float y);
/** Raw text of code block `block_index` (not NUL-terminated), or NULL. */
const char* rvn_md_code_text(const rvn_md_t* md, int block_index, size_t* length);
/** R_TRUE when at least one laid-out code block needs a horizontal scrollbar. */
int rvn_md_has_code_scroll(const rvn_md_t* md);
/** Code block view whose horizontal scrollbar track contains (x, y) in md coordinates, or -1. */
int rvn_md_code_scroll_at(const rvn_md_t* md, float x, float y);
/** Mouse down/move/up for code block horizontal scrollbars (`ox`: md horizontal origin in widget coordinates). */
int rvn_md_code_scroll_event(rvn_md_t* md, rvn_widget_t* widget, const REvent* event, float ox, int* active, int* changed);
/** Cancels any active code block scrollbar drag. */
void rvn_md_code_scroll_cancel(rvn_md_t* md, rvn_widget_t* widget, int* active);
/** Scrolls the code block containing (x, y) horizontally by `delta` logical units. */
int rvn_md_code_scroll_wheel(rvn_md_t* md, float x, float y, float delta, int* hit);
/** How many diagrams the last layout placed. */
int rvn_md_diagram_count(const rvn_md_t* md);
/** How many diagrams a Markdown label shows (tests). */
int rvn_label_diagram_count(rvn_widget_t* widget);
/*
 * Selection of a selectable label, as offsets into the text shown
 * (rvn_md_text): the offset at a point of the laid out text (the nearest
 * one), the selection painted behind the text, the text selected as it is
 * copied (line breaks between the blocks, tabs between the cells), and the
 * paragraph around an offset (a triple click).
 */
const char* rvn_md_text(const rvn_md_t* md);
int rvn_md_text_length(const rvn_md_t* md);
int rvn_md_offset_at(const rvn_md_t* md, float x, float y);
void rvn_md_paint_selection(const rvn_md_t* md, RPainter* painter, float x, float y, int from, int to, rvn_color_t color);
void rvn_md_selected_text(const rvn_md_t* md, int from, int to, rvn_text_t* out);
void rvn_md_paragraph_at(const rvn_md_t* md, int offset, int* from, int* to);

/* The blocks of a parsed text, as they were read (the rich text editor imports them). */
enum { RVN_MD_INFO_PARAGRAPH, RVN_MD_INFO_HEADING, RVN_MD_INFO_CODE, RVN_MD_INFO_RULE, RVN_MD_INFO_TABLE, RVN_MD_INFO_IMAGE };
typedef struct rvn_md_block_info_t {
	int type;
	/** Title: 1 to 6. */
	int level;
	/** How many quotes and lists it is in. */
	int quote;
	int list;
	/** It starts a list item: 0 no, 1 a bullet (or a task), 2 a number. */
	int marker;
	int number;
	/** Code: its lines, '\n' between them. */
	const char* code;
	int code_length;
	/** The spans of a paragraph, a title, the alternative text of an image; a table: its columns and rows. */
	int span_count;
	int columns, rows;
} rvn_md_block_info_t;
int rvn_md_block_count(const rvn_md_t* md);
int rvn_md_block_info(const rvn_md_t* md, int block, rvn_md_block_info_t* info);
/**
 * A span of a block (`cell`: of a cell of a table, row after row; else
 * ignored): its text (not ended by a '\0'), its flags (RVN_MD_...), its
 * link or NULL. `span` -1 only counts. Returns the number of spans, -1 out of range.
 */
int rvn_md_block_span(const rvn_md_t* md, int block, int cell, int span, const char** text, int* length, uint32_t* flags, const char** link);

/* ---------------------------------------------------------------------------
 *  Syntax colors (widgets/syntax.c), used by the text editor
 * ------------------------------------------------------------------------- */

typedef enum rvn_token_t {
	RVN_TOKEN_TEXT = 0,
	RVN_TOKEN_COMMENT,
	RVN_TOKEN_STRING,
	RVN_TOKEN_NUMBER,
	RVN_TOKEN_KEYWORD,
	RVN_TOKEN_TAG,
	RVN_TOKEN_ATTRIBUTE,
	RVN_TOKEN_PUNCTUATION,
	RVN_TOKEN_PREPROCESSOR,
	RVN_TOKEN_TYPE,
	RVN_TOKEN_FUNCTION,
	/* formatted text (Markdown) */
	RVN_TOKEN_HEADING,
	RVN_TOKEN_STRONG,
	RVN_TOKEN_EMPHASIS,
	RVN_TOKEN_LINK,
	RVN_TOKEN_COUNT
} rvn_token_t;

/** A run of bytes of a line with one kind of token. What no span covers is plain text. */
typedef struct rvn_span_t {
	int start;
	int end;
	uint8_t token;
} rvn_span_t;

/** A language of the text editor (Rlanguage_register), ready to be used by the lexers. */
typedef struct rvn_language_t rvn_language_t;

/** Language by name, by one of its other names, or by the extension of its files. NULL when unknown. */
const rvn_language_t* rvn_language_find(const char* name);
const RLanguageDesc* rvn_language_desc(const rvn_language_t* language);
/** Changes each time a language is declared: what was found before must be looked for again. */
uint32_t rvn_language_generation(void);
/** The words of a language: list 0 = keywords, 1 = types, 2 = constants. */
int rvn_language_word_count(const rvn_language_t* language, int list);
const char* rvn_language_word(const rvn_language_t* language, int list, int index);
void rvn_languages_shutdown(void);

/**
 * Cuts one line into spans, in order. `state` is what the line starts in (0
 * at the top of the text); the result is the state of the next line.
 * `spans` may be NULL to only compute the state.
 */
uint8_t rvn_syntax_line(const rvn_language_t* language, const char* text, int length, uint8_t state,
	rvn_span_t* spans, int max, int* count);
/** The public name of a kind of token. */
RToken rvn_token_public(rvn_token_t token);
/** Color of a token in a theme; `text` is the color of plain text. */
rvn_color_t rvn_syntax_color(const rvn_theme_t* theme, rvn_token_t token, rvn_color_t text);

/* ---------------------------------------------------------------------------
 *  Scrollbar (widgets/common.c): state + painting + mouse handling
 * ------------------------------------------------------------------------- */

typedef struct rvn_scrollbar_t {
	/** Current scroll position, 0 .. content - viewport. */
	float offset;
	/** Length of the content and of the visible part. */
	float content;
	float viewport;
	int dragging;
	/** Distance between the cursor and the start of the thumb while dragging. */
	float grab;
	/**
	 * The position that is drawn. It glides to `offset`, and a wheel that
	 * pushes against an end sends it past the end for a moment: the content
	 * stretches away and comes back, as on a phone.
	 */
	RSpring shown;
	/** Glass themes: the thumb only shows while the content moves or the pointer is near. */
	RSpring fade;
	/** Windows: the hairline widens to a thumb over its track while the pointer is on it. */
	RSpring expand;
	/** What a finger moved that did not make a whole unit yet (rvn_scrollbar_pan). */
	float pan_rest;
	/** The same for the wheel (a trackpad scrolls by fractions of a unit). */
	float wheel_rest;
} rvn_scrollbar_t;

float rvn_scrollbar_max(const rvn_scrollbar_t* bar);
int   rvn_scrollbar_needed(const rvn_scrollbar_t* bar);
/** Clamps the offset; returns R_TRUE when it changed. */
int   rvn_scrollbar_clamp(rvn_scrollbar_t* bar);
int   rvn_scrollbar_set(rvn_scrollbar_t* bar, float offset);
/**
 * Scrolls by `delta` logical units (the wheel). Returns R_TRUE when the
 * offset changed; at an end of the range it returns R_FALSE and makes the
 * content bounce, which only needs a repaint. The fractions of a unit add up
 * (the small steps of a trackpad).
 */
int   rvn_scrollbar_wheel(rvn_scrollbar_t* bar, float delta);
/**
 * Whole notches of a wheel that may turn by fractions (a trackpad, a wheel
 * that scrolls smoothly), for what steps (a value, a zoom by stops): the
 * fractions add up in *rest, and a turn the other way starts again.
 */
int   rvn_wheel_notches(float* rest, float amount);
/**
 * Scrolls by `delta` logical units under a finger: what is drawn follows at
 * once (no gliding), the fractions of a unit add up. `coasting` (the
 * inertia): reaching an end makes the content bounce. R_TRUE while it moves.
 */
int   rvn_scrollbar_pan(rvn_scrollbar_t* bar, float delta, int coasting);
/** While painting: advances the drawn position and returns it. It may lie outside 0 .. max. */
float rvn_scrollbar_shown(rvn_scrollbar_t* bar, RPainter* painter);
void  rvn_scrollbar_paint(rvn_scrollbar_t* bar, const rvn_widget_t* widget, RPainter* painter,
	rvn_rect_t track, int vertical, float mouse_x, float mouse_y);
/**
 * Handles mouse down / move / up on the track (given in widget coordinates).
 * Returns R_TRUE when the event was used; *changed is set when the offset moved.
 */
int   rvn_scrollbar_event(rvn_scrollbar_t* bar, rvn_widget_t* widget, const REvent* event,
	rvn_rect_t track, int vertical, int* changed);

/* ---------------------------------------------------------------------------
 *  Spell checking of TextInput and TextEditor (widgets/spelling.c)
 * ------------------------------------------------------------------------- */

/** The misspelled words of a line of text, for the text and the results they were found for. */
typedef struct rvn_spell_line_t {
	uint32_t hash;
	uint32_t generation;
	int checked;
	int count;
	/** count pairs of byte offsets [start, end). */
	int* ranges;
} rvn_spell_line_t;

/** The spell checking of a widget. */
typedef struct rvn_spelling_t {
	int enabled;
	/** Language asked for (NULL: the default of Rspell_set_language, else the locale). */
	char* language;
	/** No corrections offered (the text cannot be changed). */
	int read_only;
	/** The menu of corrections (created on first use) and the word it is about. */
	rvn_widget_t* menu;
	rvn_widget_t* owner;
	char* word;
	int line, from, to;
	/** Replaces the word at (line, from, to) by `text`, if `word` is still there. */
	void (*replace)(rvn_widget_t* widget, int line, int from, int to, const char* word, const char* text);
} rvn_spelling_t;

/** R_TRUE when the widget checks its spelling and the system has a checker. */
int  rvn_spelling_active(const rvn_spelling_t* spelling);
/** Changes the language; R_FALSE when it is the same. */
int  rvn_spelling_set_language(rvn_spelling_t* spelling, const char* language);
void rvn_spelling_free(rvn_spelling_t* spelling);
/** Checks a line again when its text or the results changed. R_TRUE when it did (it costs a call to the checker). */
int  rvn_spell_line_update(rvn_spell_line_t* line, const rvn_spelling_t* spelling, const char* text, int length);
/** R_TRUE when the results of the line are those of this text. */
int  rvn_spell_line_current(const rvn_spell_line_t* line, const char* text, int length);
/** The misspelled word that touches `offset`. */
int  rvn_spell_line_hit(const rvn_spell_line_t* line, int offset, int* from, int* to);
void rvn_spell_line_free(rvn_spell_line_t* line);
/** The wavy line under a misspelled word, from x0 to x1, its bottom at `bottom`. */
void rvn_paint_spelling(RPainter* painter, float x0, float x1, float bottom, rvn_color_t color);
/** Opens the menu of corrections of text[from..to) of a line at the pointer. */
int  rvn_spelling_open_menu(rvn_spelling_t* spelling, rvn_widget_t* owner, const char* text, int line, int from, int to);
void rvn_spell_shutdown(void);

/* ---------------------------------------------------------------------------
 *  Single-line text editing (widgets/textedit.c), used by TextInput and SpinBox
 * ------------------------------------------------------------------------- */

#define RVN_TEXTEDIT_HANDLED   (1 << 0)
#define RVN_TEXTEDIT_CHANGED   (1 << 1)
#define RVN_TEXTEDIT_COMMITTED (1 << 2)

typedef struct rvn_textedit_t {
	char* text;
	int length;
	int cap;
	/** Caret and selection anchor, as byte offsets. The selection is the range between them. */
	int caret;
	int anchor;
	float scroll;
	int max_chars;
	int password;
	int read_only;
	int mouse_selecting;
	Rid blink_timer;
	double blink_start;
	/** The misspelled words to underline (TextInput with spell checking), or NULL. */
	const rvn_spell_line_t* spelling;
} rvn_textedit_t;

void rvn_textedit_init(rvn_textedit_t* edit);
/** Selects [start, end) (byte offsets, snapped to characters); end is the caret. */
void rvn_textedit_set_selection(rvn_textedit_t* edit, int start, int end);
/** Replaces [start, end) with text, the caret after it; R_TRUE when the text changed. */
int  rvn_textedit_replace(rvn_textedit_t* edit, int start, int end, const char* text);
void rvn_textedit_free(rvn_textedit_t* edit);
/** Returns R_TRUE when the text changed. */
int  rvn_textedit_set_text(rvn_textedit_t* edit, const char* text);
void rvn_textedit_select_all(rvn_textedit_t* edit);
/** Starts or stops the caret blinking of the widget owning the editor. */
void rvn_textedit_set_focused(rvn_textedit_t* edit, rvn_widget_t* widget, int focused);
/** Key and text events. Returns a combination of RVN_TEXTEDIT_... flags. */
int  rvn_textedit_key(rvn_textedit_t* edit, const REvent* event);
int  rvn_textedit_input(rvn_textedit_t* edit, uint32_t codepoint);
/** Mouse press / drag at a horizontal position relative to the left of the text area. */
void rvn_textedit_mouse_down(rvn_textedit_t* edit, const rvn_widget_t* widget, Rid font, float size,
	float x, int clicks, int extend);
void rvn_textedit_mouse_drag(rvn_textedit_t* edit, const rvn_widget_t* widget, Rid font, float size, float x);
/** The byte offset of the text at a horizontal position relative to the left of the text area. */
int  rvn_textedit_offset_at(const rvn_textedit_t* edit, const rvn_widget_t* widget, Rid font, float size, float x);
/** Draws selection, text and caret inside `area` (widget coordinates). */
void rvn_text_input_rect(const rvn_widget_t* widget, const RPainter* painter, rvn_rect_t caret);
/** The composition of an input method when the widget has the focus (Rwindow_inject_composition), else NULL. */
const char* rvn_widget_composition(const rvn_widget_t* widget, int* start, int* end);
/** Underlines a composition from x0 to x1, thicker from target_x0 to target_x1, at `baseline`. */
void rvn_paint_composition_underline(RPainter* painter, float x0, float x1, float target_x0, float target_x1,
	float baseline, rvn_color_t color);
void rvn_textedit_paint(rvn_textedit_t* edit, const rvn_widget_t* widget, RPainter* painter,
	rvn_rect_t area, Rid font, float size, rvn_color_t color, int focused);
/** The word at a byte offset, as a double click selects it (from == to: none; a password has none). */
void rvn_textedit_word_at(const rvn_textedit_t* edit, int offset, int* from, int* to);
/** After rvn_textedit_paint of a field with the focus: where its selection ends are, for the handles of a finger (widget/text_touch.c). */
void rvn_textedit_touch_ends(const rvn_textedit_t* edit, const rvn_widget_t* widget, RPainter* painter,
	rvn_rect_t area, Rid font, float size);

/* ---------------------------------------------------------------------------
 *  Looks of the editors drawn on a canvas: NodeGraph, Timeline (canvas_look.c)
 * ------------------------------------------------------------------------- */

/**
 * The look a NodeGraph or a Timeline starts from (RVisualPreset): AUTO
 * follows the family of the theme of the widget (Raven, Windows, macOS,
 * GNOME) and whether it is dark; the others are looks of their own.
 */
typedef enum rvn_canvas_preset_t {
	RVN_CANVAS_RAVEN = 0,
	RVN_CANVAS_WINDOWS,
	RVN_CANVAS_MACOS,
	RVN_CANVAS_GNOME,
	RVN_CANVAS_MODERN,
	RVN_CANVAS_BLUEPRINT,
	RVN_CANVAS_BLENDER,
	RVN_CANVAS_NEON
} rvn_canvas_preset_t;

/** What a look is drawn with: its preset (AUTO resolved), whether it is dark, the colors of the theme it reads. */
typedef struct rvn_canvas_look_t {
	rvn_canvas_preset_t preset;
	int dark;
	rvn_color_t text, accent, window, input, panel, popup, popup_border, border, separator, success, danger, warning;
} rvn_canvas_look_t;

/** The preset given (RVisualPreset, R_PRESET_AUTO and 0 meaning the theme) made concrete for a widget. */
void rvn_canvas_look(const rvn_widget_t* widget, int preset, rvn_canvas_look_t* look);
/** RVisualPreset by name ("Auto", "Modern", "Blueprint", "Blender", "Neon"); R_FALSE when unknown. */
int  rvn_canvas_preset_by_name(const char* name, int* preset);
const char* rvn_canvas_preset_name(int preset);

/** What was given to the parts of one widget or of one item (attributes, Rnode_graph_set_node_style...): laid over the styles. */
typedef struct rvn_look_overrides_t {
	rvn_part_look_t look[RVN_PART_COUNT];
	uint32_t mask[RVN_PART_COUNT];
} rvn_look_overrides_t;

/** What was given to one item (a node, a type of pin, a track, a clip): up to three of its parts. */
typedef struct rvn_item_look_t {
	rvn_part_look_t look[3];
	uint32_t mask[3];
} rvn_item_look_t;

/** Sets a property of slot `slot` of an item; R_FALSE when the property or the value is not one. */
int  rvn_item_look_set(rvn_item_look_t* item, int slot, const char* property, const char* value);
/** Lays slot `slot` of an item (may be NULL) over a look. */
void rvn_item_look_apply(const rvn_item_look_t* item, int slot, rvn_part_look_t* look);

/** Sets a property of a part (a name of rvn_part_property: "Shape", "Background"...); R_FALSE when the name or the value is not one. */
int  rvn_look_override(rvn_look_overrides_t* over, int part, const char* property, const char* value);
/** "Link.Shape", "Pin.Size", "Header.Background": a part, a dot, a property. R_TRUE when it is one (and it was set). */
int  rvn_look_override_dotted(rvn_look_overrides_t* over, const char* name, const char* value, int* handled);
/** A part as the look gives it, then the styles of the theme, then what was given to the widget (`over`, may be NULL). */
void rvn_canvas_part(const rvn_widget_t* widget, int part, uint32_t states, rvn_part_base_t base, const void* context,
	const rvn_look_overrides_t* over, rvn_part_look_t* look);

/** A rectangle shading from `from` to `to`, left to right or top to bottom (corners as rvn_paint_box4). */
void rvn_paint_gradient(RPainter* painter, rvn_rect_t rect, const float radii[4], rvn_color_t from, rvn_color_t to, int horizontal);
/**
 * A mark centered on (cx, cy), `half` from its middle to its edge: RVN_SHAPE_CIRCLE,
 * RING, SQUARE, DIAMOND, TRIANGLE, ARROW (pointing right). `hollow`: only
 * its outline, `ring` wide, the inside of the color `inside`.
 */
void rvn_paint_mark(RPainter* painter, int shape, float cx, float cy, float half, rvn_color_t color, int hollow, float ring, rvn_color_t inside);
/** The same mark, a little larger, as light around it (Glow). */
void rvn_paint_mark_glow(RPainter* painter, int shape, float cx, float cy, float half, rvn_color_t color, float glow);
/** 0..1: how light a color is (to put dark or light text on it). */
float rvn_color_lightness(rvn_color_t color);

#endif /* RVN_WIDGETS_COMMON_H */
