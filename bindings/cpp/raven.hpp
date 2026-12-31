// Raven for C++.
//
// Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.
//
// The C API is used as it is (same enumerations, same structures); this header
// adds, in the namespace raven:
//
//   - a class for each kind of handle (Window, Widget, Button, TextEditor,
//     XmlNode...), whose member functions are the C functions of that object:
//     Rbutton_set_text(button, "OK") is button.set_text("OK"). A class is the
//     size of a handle and converts to and from Rid; it does not own what it
//     names (call destroy(), as in C);
//   - an overload of every function that takes a callback, taking anything
//     callable instead (a lambda with captures): the last parameter of the C
//     callback, user_data, is not passed to it. The callable is kept until
//     another one replaces it for the same object, or until the program ends;
//   - a Painter around RPainter*, and every other function as raven::name
//     (Rdraw_frame is raven::draw_frame).
//
//   #include <raven.hpp>
//
//   raven::init(R_BACKEND_DEFAULT);
//   auto window = raven::Window::create("Hello", 400, 200, R_WINDOW_DEFAULT);
//   auto button = raven::Button::create("Quit");
//   button.set_clicked_callback([](Rid) { raven::quit(0); });
//   window.set_content(button);
//   while (raven::wait_frame(-1.0)) {}
//   raven::shutdown();

#ifndef RAVEN_HPP
#define RAVEN_HPP

#include <Raven.h>

#include <cstdint>
#include <functional>
#include <unordered_map>
#include <utility>

namespace raven {

namespace detail {

// The callables given to the library: one per (object, function), replaced when set again.
struct Kept {
	void* callable = nullptr;
	void (*destroy)(void*) = nullptr;
};

struct Registry {
	std::unordered_map<std::uint64_t, Kept> map;
	~Registry() {
		for (auto& entry : map) {
			if (entry.second.callable) entry.second.destroy(entry.second.callable);
		}
	}
};

inline std::unordered_map<std::uint64_t, Kept>& kept() {
	static Registry registry;
	return registry.map;
}

template <typename Function>
inline void* keep(std::uint64_t object, std::uint32_t slot, Function function) {
	Kept& entry = kept()[(object << 16) ^ slot];
	if (entry.callable) entry.destroy(entry.callable);
	entry.callable = new Function(std::move(function));
	entry.destroy = [](void* callable) { delete static_cast<Function*>(callable); };
	return entry.callable;
}

inline std::uint64_t key_of(const char* text) {
	std::uint64_t hash = 1469598103934665603ull;
	for (; text && *text; text++) hash = (hash ^ static_cast<unsigned char>(*text)) * 1099511628211ull;
	return hash >> 16;
}

} // namespace detail

/// A handle of the library. Converts to and from Rid; false when it names nothing.
class Handle {
public:
	constexpr Handle() noexcept : id_(R_INVALID_ID) {}
	constexpr Handle(Rid id) noexcept : id_(id) {}
	constexpr Rid id() const noexcept { return id_; }
	constexpr operator Rid() const noexcept { return id_; }
	constexpr explicit operator bool() const noexcept { return id_ != R_INVALID_ID; }

protected:
	Rid id_;
};

class Widget : public Handle {
public:
	using Handle::Handle;
	constexpr Widget() noexcept = default;

	/// Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT.
	void set_remember(RRemember mode) const { Rwidget_set_remember(id_, mode); }

	RRemember get_remember() const { return Rwidget_get_remember(id_); }

	/// What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says).
	void set_touch_mode(RTouchMode mode) const { Rwidget_set_touch_mode(id_, mode); }

	RTouchMode get_touch_mode() const { return Rwidget_get_touch_mode(id_); }

	/// R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE).
	void set_touch_gestures(int enabled) const { Rwidget_set_touch_gestures(id_, enabled); }

	int get_touch_gestures() const { return Rwidget_get_touch_gestures(id_); }

	/// R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE).
	void set_pen_mouse(int enabled) const { Rwidget_set_pen_mouse(id_, enabled); }

	int get_pen_mouse() const { return Rwidget_get_pen_mouse(id_); }

	void set_touch_callback(RTouchCallback callback, void* user_data) const { Rwidget_set_touch_callback(id_, callback, user_data); }
	void set_touch_callback(std::function<int(Rid, const RTouchEvent*)> callback) const {
		Rwidget_set_touch_callback(id_, [](Rid widget, const RTouchEvent* event, void* kept_) -> int { return (*static_cast<std::function<int(Rid, const RTouchEvent*)>*>(kept_))(widget, event); }, detail::keep(id_, 1, std::move(callback)));
	}

	void set_pen_callback(RPenCallback callback, void* user_data) const { Rwidget_set_pen_callback(id_, callback, user_data); }
	void set_pen_callback(std::function<int(Rid, const RPenEvent*)> callback) const {
		Rwidget_set_pen_callback(id_, [](Rid widget, const RPenEvent* event, void* kept_) -> int { return (*static_cast<std::function<int(Rid, const RPenEvent*)>*>(kept_))(widget, event); }, detail::keep(id_, 2, std::move(callback)));
	}

	void set_gesture_callback(RGestureCallback callback, void* user_data) const { Rwidget_set_gesture_callback(id_, callback, user_data); }
	void set_gesture_callback(std::function<int(Rid, const RGestureEvent*)> callback) const {
		Rwidget_set_gesture_callback(id_, [](Rid widget, const RGestureEvent* event, void* kept_) -> int { return (*static_cast<std::function<int(Rid, const RGestureEvent*)>*>(kept_))(widget, event); }, detail::keep(id_, 3, std::move(callback)));
	}

	/// Creates a widget. It is not shown until it is added to a parent
	/// that belongs to a window (Rwidget_add_child, Rwindow_set_content).
	static Widget create(RWidgetType type) { return Widget(Rwidget_create(type)); }

	/// Deletes a widget and all its descendants.
	void destroy() const { Rwidget_destroy(id_); }

	int is_valid() const { return Rwidget_is_valid(id_); }

	RWidgetType get_type() const { return Rwidget_get_type(id_); }

	/// Appends a child to a panel. The parent takes ownership.
	/// A widget that already has a parent is moved.
	/// Returns: `child`, so calls can be nested:
	///         Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
	///         R_INVALID_ID when the child replaced in a single-child container
	///         had a destroy callback that destroyed the container or `child`;
	///         `child`, when it is still there, is then not added.
	Rid add_child(Rid child) const { return Rwidget_add_child(id_, child); }

	Rid insert_child(Rid child, int index) const { return Rwidget_insert_child(id_, child, index); }

	/// Detaches a child without deleting it. The caller owns it again.
	void remove_child(Rid child) const { Rwidget_remove_child(id_, child); }

	/// Deletes every child of a panel.
	void clear_children() const { Rwidget_clear_children(id_); }

	Rid get_parent() const { return Rwidget_get_parent(id_); }

	int get_child_count() const { return Rwidget_get_child_count(id_); }

	Rid get_child(int index) const { return Rwidget_get_child(id_, index); }

	/// Returns: The window showing the widget, or R_INVALID_ID.
	Rid get_window() const { return Rwidget_get_window(id_); }

	void set_name(const char* name) const { Rwidget_set_name(id_, name); }

	const char* get_name() const { return Rwidget_get_name(id_); }

	/// Finds a widget by name.
	/// scope A window or a widget; the search covers its whole subtree.
	/// Returns: R_INVALID_ID when no widget has that name.
	Rid find(const char* name) const { return Rwidget_find(id_, name); }

	void set_visibility(RVisibility visibility) const { Rwidget_set_visibility(id_, visibility); }

	RVisibility get_visibility() const { return Rwidget_get_visibility(id_); }

	/// A disabled widget ignores input and is drawn dimmed, with its descendants.
	void set_enabled(int enabled) const { Rwidget_set_enabled(id_, enabled); }

	int is_enabled() const { return Rwidget_is_enabled(id_); }

	/// R_FALSE lets mouse events pass through the widget (not its children).
	void set_hit_testable(int hit_testable) const { Rwidget_set_hit_testable(id_, hit_testable); }

	/// Opacity multiplier applied to the widget and its descendants (0..1).
	void set_opacity(float opacity) const { Rwidget_set_opacity(id_, opacity); }

	/// Gives the widget a transition that plays each time it appears:
	/// when its window is first drawn, when it is added to a window that is
	/// shown, and when it becomes visible again (Rwidget_set_visibility, a
	/// tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
	/// delay_seconds Time before it starts. Give growing delays to the
	/// items of a group to make them arrive one after the other.
	void set_transition(RTransition transition, float delay_seconds) const { Rwidget_set_transition(id_, transition, delay_seconds); }

	/// Plays a transition once, now, whatever the widget was given with Rwidget_set_transition.
	void play_transition(RTransition transition, float delay_seconds) const { Rwidget_play_transition(id_, transition, delay_seconds); }

	/// R_TRUE clips the descendants to the bounds of the widget.
	void set_clipping(int clip) const { Rwidget_set_clipping(id_, clip); }

	/// Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
	///  lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
	void set_tooltip(const char* text) const { Rwidget_set_tooltip(id_, text); }

	/// Returns: The tooltip text of the widget, "" when it has none.
	const char* get_tooltip() const { return Rwidget_get_tooltip(id_); }

	void set_cursor(RCursor cursor) const { Rwidget_set_cursor(id_, cursor); }

	/// Size constraints, in logical units. They apply to the desired size the
	/// widget reports to its parent. A negative value removes the constraint
	/// on that axis.
	void set_size(float width, float height) const { Rwidget_set_size(id_, width, height); }

	void set_min_size(float width, float height) const { Rwidget_set_min_size(id_, width, height); }

	void set_max_size(float width, float height) const { Rwidget_set_max_size(id_, width, height); }

	/// Bounds of the widget in its window, in logical units, after the last layout.
	void get_rect(float* x, float* y, float* width, float* height) const { Rwidget_get_rect(id_, x, y, width, height); }

	void get_desired_size(float* width, float* height) const { Rwidget_get_desired_size(id_, width, height); }

	int is_hovered() const { return Rwidget_is_hovered(id_); }

	void set_focusable(int focusable) const { Rwidget_set_focusable(id_, focusable); }

	/// Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view).
	void focus() const { Rwidget_focus(id_); }

	int is_focused() const { return Rwidget_is_focused(id_); }

	void set_user_handle(void* handle) const { Rwidget_set_user_handle(id_, handle); }

	void* get_user_handle() const { return Rwidget_get_user_handle(id_); }

	void set_destroy_callback(RWidgetDestroyCallback callback, void* user_data) const { Rwidget_set_destroy_callback(id_, callback, user_data); }
	void set_destroy_callback(std::function<void(Rid)> callback) const {
		Rwidget_set_destroy_callback(id_, [](Rid widget, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(widget); }, detail::keep(id_, 4, std::move(callback)));
	}

	void set_event_callback(RWidgetEventCallback callback, void* user_data) const { Rwidget_set_event_callback(id_, callback, user_data); }
	void set_event_callback(std::function<int(Rid, const REvent*)> callback) const {
		Rwidget_set_event_callback(id_, [](Rid widget, const REvent* event, void* kept_) -> int { return (*static_cast<std::function<int(Rid, const REvent*)>*>(kept_))(widget, event); }, detail::keep(id_, 5, std::move(callback)));
	}

	/// Name of the action fired by the main event of the widget: button
	/// click, value change, text commit, item activation (see Raction_bind).
	void set_action(const char* action) const { Rwidget_set_action(id_, action); }

	const char* get_action() const { return Rwidget_get_action(id_); }

	/// Makes the widget a target for what is dragged from other
	/// applications: files from the file manager, text. It is highlighted
	/// while a drop on it would be accepted. NULL removes the callback.
	void set_drop_callback(RDropCallback callback, void* user_data) const { Rwidget_set_drop_callback(id_, callback, user_data); }
	void set_drop_callback(std::function<int(Rid, const RDropEvent*)> callback) const {
		Rwidget_set_drop_callback(id_, [](Rid target, const RDropEvent* event, void* kept_) -> int { return (*static_cast<std::function<int(Rid, const RDropEvent*)>*>(kept_))(target, event); }, detail::keep(id_, 6, std::move(callback)));
	}

	/// In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
	/// widget moves the window and a double click maximizes it, as a title bar
	/// does. The buttons, fields and other controls inside it keep working.
	/// In XML: WindowDrag="true".
	void set_window_drag(int enabled) const { Rwidget_set_window_drag(id_, enabled); }

	/// Deepest widget of a subtree under a point of its window, or R_INVALID_ID.
	Rid hit_test(float x, float y) const { return Rwidget_hit_test(id_, x, y); }

	/// Deepest visible widget of a subtree under a point of its window,
	/// whether it reacts to the pointer or not: a label, a panel, a disabled
	/// button. What a design tool selects with a click.
	Rid pick(float x, float y) const { return Rwidget_pick(id_, x, y); }

	/// Menu opened by a right click on the widget. The widget does not own it.
	void set_context_menu(Rid menu) const { Rwidget_set_context_menu(id_, menu); }

	/// Asks for the widget to be laid out and painted again.
	void invalidate() const { Rwidget_invalidate(id_); }

	/// Overrides a theme color for one widget. R_COLOR_TEXT is also
	/// inherited by its descendants.
	void set_color(RColorRole role, float r, float g, float b, float a) const { Rwidget_set_color(id_, role, r, g, b, a); }

	void clear_color(RColorRole role) const { Rwidget_clear_color(id_, role); }

	/// The color the widget is drawn with for a role: its own, else
	/// the one of the styles of its theme that apply to it, else the one of
	/// its theme. What a custom widget should draw itself with.
	void get_color(RColorRole role, float* r, float* g, float* b, float* a) const { Rwidget_get_color(id_, role, r, g, b, a); }

	/// Gives one widget a material of its own, whatever the theme:
	/// a solid button in a glass window, a panel of clear glass in a flat one.
	/// A widget that draws no surface (a box, a label) gets one of this
	/// material behind it: any widget can become a panel of glass.
	/// In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
	/// material R_MATERIAL_DEFAULT follows the theme again.
	void set_material(RMaterial material) const { Rwidget_set_material(id_, material); }

	/// Returns: The material the widget is drawn with: its own, or the one of the theme.
	RMaterial get_material() const { return Rwidget_get_material(id_); }

	/// Overrides a theme metric for one widget.
	void set_metric(RMetric metric, float value) const { Rwidget_set_metric(id_, metric, value); }

	void clear_metric(RMetric metric) const { Rwidget_clear_metric(id_, metric); }

	/// Returns: The metric the widget uses: its own, else the one of a style,
	/// else the one of its theme; grown for larger text
	/// (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
	float get_metric(RMetric metric) const { return Rwidget_get_metric(id_, metric); }

	/// Classes of the widget, separated by spaces ("danger large"):
	/// the styles of the theme made for these classes apply to it
	/// (Rtheme_set_style_color, <Style Class="danger" .../> in a theme file).
	/// In XML: Class="...". NULL or "" removes them.
	void set_class(const char* classes) const { Rwidget_set_class(id_, classes); }

	/// Returns: The classes, "" when it has none. Valid until they change.
	const char* get_class() const { return Rwidget_get_class(id_); }

	void add_class(const char* style_class) const { Rwidget_add_class(id_, style_class); }

	void remove_class(const char* style_class) const { Rwidget_remove_class(id_, style_class); }

	int has_class(const char* style_class) const { return Rwidget_has_class(id_, style_class); }

	/// Gives the widget and everything inside it a theme of their own,
	/// by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
	/// bar in a light window, a preview of another theme. Menus and lists
	/// opened from inside follow. In XML: Theme="...".
	/// name NULL or "" follows the parent (the application theme) again.
	/// Returns: R_FALSE, after reporting an error, when no theme has that name.
	int set_theme(const char* name) const { return Rwidget_set_theme(id_, name); }

	/// Returns: Name of the theme the widget is drawn with.
	const char* get_theme() const { return Rwidget_get_theme(id_); }

	/// Gives the widget and everything inside it a font, for the texts
	/// that have none of their own (a label given Rlabel_set_font keeps its
	/// own): a tool whose panels wear one font while the interface it shows
	/// keeps the font of the application. Menus and lists opened from inside
	/// follow.
	/// font R_INVALID_ID: the font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
	void set_font(Rid font) const { Rwidget_set_font(id_, font); }

	/// Returns: The font given to the widget itself, or R_INVALID_ID.
	Rid get_font() const { return Rwidget_get_font(id_); }

	/// Scrolls every ScrollBox above the widget so that the widget is
	/// visible. The library does it by itself for the focused widget when the
	/// focus comes from Tab or Rwidget_focus, and for a text field above the
	/// on-screen keyboard (Rwindow_get_keyboard_area).
	void scroll_into_view() const { Rwidget_scroll_into_view(id_); }

	/// Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL.
	void set_direction(RDirection direction) const { Rwidget_set_direction(id_, direction); }

	/// The direction the widget is laid out in: R_DIRECTION_LTR or _RTL.
	RDirection get_direction() const { return Rwidget_get_direction(id_); }

	/// Creates a widget tree from a document whose root element is a
	/// widget. The caller owns the returned widget until it is added to a parent.
	static Widget create_from_xml(const char* xml, size_t size) { return Widget(Rwidget_create_from_xml(xml, size)); }

	static Widget create_from_xml_file(const char* path) { return Widget(Rwidget_create_from_xml_file(path)); }

	/// Sets a property from text, with the names and value syntax of the
	/// XML attributes. Handy for scripting and data-driven tools.
	/// Returns: R_TRUE when the attribute exists for this widget and the value is valid.
	int set_attribute(const char* name, const char* value) const { return Rwidget_set_attribute(id_, name, value); }

	/// Returns: The node a widget was built from, or R_INVALID_ID: not built
	/// from a document, or the document is gone. The widgets inside a tag
	/// declared with <Widget> all come from the node where the tag is used.
	Rid get_xml_node() const { return Rwidget_get_xml_node(id_); }

	/// Makes a widget show a key: an attribute ("Text", "Tooltip",
	/// "Title", "Placeholder"... any attribute that takes a text) is set to the
	/// translation now and every time the language changes. NULL or "" stops it.
	/// Same as Rwidget_set_attribute(widget, attribute, "@key").
	void set_text_key(const char* attribute, const char* key) const { Rwidget_set_text_key(id_, attribute, key); }

	/// What the screen reader says of the widget; NULL: what it shows (or the label before it).
	void set_accessible_name(const char* name) const { Rwidget_set_accessible_name(id_, name); }

	/// The name the screen reader uses (given, or found). Valid until the next call.
	const char* get_accessible_name() const { return Rwidget_get_accessible_name(id_); }

	/// A longer explanation, read after the name.
	void set_accessible_description(const char* description) const { Rwidget_set_accessible_description(id_, description); }

	void set_accessible_role(RAccessibleRole role) const { Rwidget_set_accessible_role(id_, role); }

	/// The role the screen reader sees (given, or the one of the type).
	RAccessibleRole get_accessible_role() const { return Rwidget_get_accessible_role(id_); }

	/// R_TRUE: hidden from screen readers, with what it contains (decoration).
	void set_accessible_hidden(int hidden) const { Rwidget_set_accessible_hidden(id_, hidden); }

	/// The widget is named by another one (a label): its text is the name.
	void set_accessible_labelled_by(Rid label) const { Rwidget_set_accessible_labelled_by(id_, label); }

	/// Explicit screen-reader press action, including for custom widgets.
	/// NULL removes the override. Does not change pointer or keyboard handling.
	/// Disabled widgets (including disabled ancestors) cannot be pressed.
	void set_accessible_action(RAccessiblePressCallback press, void* user_data) const { Rwidget_set_accessible_action(id_, press, user_data); }
	void set_accessible_action(std::function<void(Rid)> press) const {
		Rwidget_set_accessible_action(id_, [](Rid widget, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(widget); }, detail::keep(id_, 7, std::move(press)));
	}

	/// Override the checked state: 1 checked, 0 unchecked, -1 restores the
	/// widget's default (not checkable for a custom widget). The application owns
	/// this state; a press callback updates it when appropriate.
	void set_accessible_checked(int checked) const { Rwidget_set_accessible_checked(id_, checked); }

	/// Space kept around the child, inside its slot. All panels.
	void slot_set_padding(float left, float top, float right, float bottom) const { Rslot_set_padding(id_, left, top, right, bottom); }

	/// Alignment of the child inside its slot. Default: fill. All panels.
	void slot_set_halign(RHAlign align) const { Rslot_set_halign(id_, align); }

	void slot_set_valign(RVAlign align) const { Rslot_set_valign(id_, align); }

	/// The slot takes the desired size of the child along the panel
	/// direction (Slate AutoWidth / AutoHeight). This is the default.
	/// VBox, HBox.
	void slot_set_auto() const { Rslot_set_auto(id_); }

	/// The slot shares the space left by the auto slots, in proportion
	/// to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
	/// In a Splitter, the coefficient is the relative size of the pane.
	void slot_set_fill(float coefficient) const { Rslot_set_fill(id_, coefficient); }

	/// Upper bound of the slot along the panel direction. 0 = none. VBox, HBox.
	void slot_set_max_size(float max_size) const { Rslot_set_max_size(id_, max_size); }

	/// Cell of the child. Grid, UniformGrid.
	void slot_set_grid(int column, int row) const { Rslot_set_grid(id_, column, row); }

	void slot_set_grid_span(int column_span, int row_span) const { Rslot_set_grid_span(id_, column_span, row_span); }

	/// Canvas placement. Anchors are fractions of the canvas size (0..1).
	///   - anchors equal on an axis: the child is at anchor + position, with
	///     the slot size (or its desired size when the slot size is <= 0);
	///   - anchors different on an axis: the child stretches between them,
	///     position and size are then the near and far margins.
	/// Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
	void slot_set_anchors(float min_x, float min_y, float max_x, float max_y) const { Rslot_set_anchors(id_, min_x, min_y, max_x, max_y); }

	void slot_set_position(float x, float y) const { Rslot_set_position(id_, x, y); }

	void slot_set_size(float width, float height) const { Rslot_set_size(id_, width, height); }

	void slot_set_alignment(float x, float y) const { Rslot_set_alignment(id_, x, y); }

	/// Title of the tab showing the child. TabView.
	void slot_set_title(const char* title) const { Rslot_set_title(id_, title); }
};

class Label : public Widget {
public:
	using Widget::Widget;
	constexpr Label() noexcept = default;
	/// The same widget, seen as a Label: nothing is checked.
	constexpr explicit Label(const Handle& other) noexcept : Widget(other.id()) {}

	/// Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text.
	static Label create(const char* text) { return Label(Rlabel_create(text)); }

	/// Sets the text. '\n' starts a new line.
	void set_text(const char* text) const { Rlabel_set_text(id_, text); }

	const char* get_text() const { return Rlabel_get_text(id_); }

	/// R_INVALID_ID uses the theme font.
	void set_font(Rid font) const { Rlabel_set_font(id_, font); }

	/// Font size in logical units. 0 uses R_METRIC_FONT_SIZE.
	void set_text_size(float size) const { Rlabel_set_text_size(id_, size); }

	void set_text_align(RTextAlign align) const { Rlabel_set_text_align(id_, align); }

	/// R_TRUE wraps the text on the width given by the parent.
	void set_wrap(int wrap) const { Rlabel_set_wrap(id_, wrap); }

	/// Text color (R_COLOR_TEXT of this widget).
	void set_color(float r, float g, float b, float a) const { Rlabel_set_color(id_, r, g, b, a); }

	/// R_TRUE reads the text as Markdown and shows it formatted
	/// (Markdown="true" in XML):
	///
	///   # titles, **strong**, *emphasis*, `code`, ~~struck~~, [links](url),
	///   lists and lists in lists, - [x] task lists, > quotes, --- rules,
	///   | tables |, images alone on their line, and ``` blocks of code with
	///   the colors of their language (```c, ```python...: the languages of
	///   the text editor, raven_text_editor.h).
	///
	/// The text wraps on the width of the label unless Rlabel_set_wrap said
	/// otherwise; put the label in a scroll box for a long document. Strong
	/// and emphasized text use the bold and italic of the font
	/// (Rfont_set_variant), which Raven derives from the font itself when it
	/// was given none. The colors come from the theme: R_COLOR_LINK,
	/// R_COLOR_CODE, R_COLOR_SEPARATOR, R_COLOR_ACCENT.
	void set_markdown(int enabled) const { Rlabel_set_markdown(id_, enabled); }

	int get_markdown() const { return Rlabel_get_markdown(id_); }

	/// Markdown: draws the blocks of code whose language is "mermaid"
	/// as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
	/// they are shown as code. A diagram wider than the label is scaled down.
	void set_mermaid(int enabled) const { Rlabel_set_mermaid(id_, enabled); }

	int get_mermaid() const { return Rlabel_get_mermaid(id_); }

	/// Markdown: shows a floating copy button in the top-right corner
	/// of fenced code blocks (on by default; CodeCopy="false" in XML turns it
	/// off). Clicking it copies the raw code of the block to the clipboard.
	void set_code_copy(int enabled) const { Rlabel_set_code_copy(id_, enabled); }

	int get_code_copy() const { return Rlabel_get_code_copy(id_); }

	void set_link_callback(RLabelLinkCallback callback, void* user_data) const { Rlabel_set_link_callback(id_, callback, user_data); }
	void set_link_callback(std::function<void(Rid, const char*)> callback) const {
		Rlabel_set_link_callback(id_, [](Rid label, const char* url, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(label, url); }, detail::keep(id_, 8, std::move(callback)));
	}

	/// The text of a Markdown label without its marks, as a reader sees it. Valid until the next call.
	const char* get_plain_text() const { return Rlabel_get_plain_text(id_); }

	/// R_TRUE lets the user select the text of the label with the
	/// mouse, as on a web page (Selectable="true" in XML): drag to select, a
	/// double click selects a word, a triple click a paragraph, Shift + click
	/// extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects
	/// everything. A click elsewhere takes the selection away. Plain and
	/// Markdown labels alike: a copy of a Markdown label is its text without
	/// the marks, and its links are still clicked, not selected. The label
	/// takes the mouse (what holds it no longer receives the clicks on it) and
	/// the keyboard after a click; Tab passes it by. Default R_FALSE.
	void set_selectable(int selectable) const { Rlabel_set_selectable(id_, selectable); }

	int get_selectable() const { return Rlabel_get_selectable(id_); }

	/// The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call.
	const char* get_selected_text() const { return Rlabel_get_selected_text(id_); }

	/// Selects the whole text of a selectable label.
	void select_all() const { Rlabel_select_all(id_); }

	void clear_selection() const { Rlabel_clear_selection(id_); }
};

class Button : public Widget {
public:
	using Widget::Widget;
	constexpr Button() noexcept = default;
	/// The same widget, seen as a Button: nothing is checked.
	constexpr explicit Button(const Handle& other) noexcept : Widget(other.id()) {}

	/// Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text.
	static Button create(const char* text) { return Button(Rbutton_create(text)); }

	/// Sets the content of the button to a label. A button can instead
	/// hold any single child widget (Rwidget_add_child), e.g. an HBox with an icon.
	void set_text(const char* text) const { Rbutton_set_text(id_, text); }

	void set_style(RButtonStyle style) const { Rbutton_set_style(id_, style); }

	void set_clicked_callback(RButtonClickedCallback callback, void* user_data) const { Rbutton_set_clicked_callback(id_, callback, user_data); }
	void set_clicked_callback(std::function<void(Rid)> callback) const {
		Rbutton_set_clicked_callback(id_, [](Rid button, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(button); }, detail::keep(id_, 9, std::move(callback)));
	}
};

class Checkbox : public Widget {
public:
	using Widget::Widget;
	constexpr Checkbox() noexcept = default;
	/// The same widget, seen as a Checkbox: nothing is checked.
	constexpr explicit Checkbox(const Handle& other) noexcept : Widget(other.id()) {}

	static Checkbox create(const char* text) { return Checkbox(Rcheckbox_create(text)); }

	void set_text(const char* text) const { Rcheckbox_set_text(id_, text); }

	const char* get_text() const { return Rcheckbox_get_text(id_); }

	void set_checked(int checked) const { Rcheckbox_set_checked(id_, checked); }

	int is_checked() const { return Rcheckbox_is_checked(id_); }

	void set_style(RCheckboxStyle style) const { Rcheckbox_set_style(id_, style); }

	void set_changed_callback(RCheckboxChangedCallback callback, void* user_data) const { Rcheckbox_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid, int)> callback) const {
		Rcheckbox_set_changed_callback(id_, [](Rid checkbox, int checked, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(checkbox, checked); }, detail::keep(id_, 10, std::move(callback)));
	}
};

class Slider : public Widget {
public:
	using Widget::Widget;
	constexpr Slider() noexcept = default;
	/// The same widget, seen as a Slider: nothing is checked.
	constexpr explicit Slider(const Handle& other) noexcept : Widget(other.id()) {}

	static Slider create() { return Slider(Rwidget_create(R_WIDGET_SLIDER)); }

	void set_range(float minimum, float maximum) const { Rslider_set_range(id_, minimum, maximum); }

	void set_value(float value) const { Rslider_set_value(id_, value); }

	float get_value() const { return Rslider_get_value(id_); }

	/// The range given with Rslider_set_range and the step (NULL for what is not wanted).
	void get_range(float* minimum, float* maximum, float* step) const { Rslider_get_range(id_, minimum, maximum, step); }

	/// Snaps the value to multiples of `step`. 0 = continuous (default).
	void set_step(float step) const { Rslider_set_step(id_, step); }

	void set_orientation(ROrientation orientation) const { Rslider_set_orientation(id_, orientation); }

	void set_changed_callback(RSliderChangedCallback callback, void* user_data) const { Rslider_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid, float)> callback) const {
		Rslider_set_changed_callback(id_, [](Rid slider, float value, void* kept_) -> void { return (*static_cast<std::function<void(Rid, float)>*>(kept_))(slider, value); }, detail::keep(id_, 11, std::move(callback)));
	}
};

class ProgressBar : public Widget {
public:
	using Widget::Widget;
	constexpr ProgressBar() noexcept = default;
	/// The same widget, seen as a ProgressBar: nothing is checked.
	constexpr explicit ProgressBar(const Handle& other) noexcept : Widget(other.id()) {}

	static ProgressBar create() { return ProgressBar(Rwidget_create(R_WIDGET_PROGRESSBAR)); }

	/// Progress between 0 and 1.
	void set_value(float value) const { Rprogress_bar_set_value(id_, value); }

	float get_value() const { return Rprogress_bar_get_value(id_); }
};

class Image : public Widget {
public:
	using Widget::Widget;
	constexpr Image() noexcept = default;
	/// The same widget, seen as a Image: nothing is checked.
	constexpr explicit Image(const Handle& other) noexcept : Widget(other.id()) {}

	static Image create() { return Image(Rwidget_create(R_WIDGET_IMAGE)); }

	/// Decodes an image file held in memory (PNG, JPEG, BMP, TGA) into
	/// tightly packed RGBA8 pixels, without making a texture: for pictures
	/// that arrive one after the other and go to Rtexture_update. Thread-safe,
	/// so that the decoding can be done away from the UI thread.
	/// Returns: The pixels, to release with Rpixels_free; NULL when the data
	/// is not an image Raven can read.
	static uint8_t* decode(const void* data, size_t data_size, int* width, int* height) { return Rimage_decode(data, data_size, width, height); }

	/// Reads what an image file in memory holds without keeping its
	/// pixels: its size, its frames (1 for a still image, more for an animated
	/// GIF or APNG) and how many times it plays (0: forever). Thread-safe.
	/// Each pointer may be NULL.
	/// Returns: R_FALSE when the data is not an image Raven can read.
	static int decode_info(const void* data, size_t data_size, int* width, int* height, int* frame_count, int* loop_count) { return Rimage_decode_info(data, data_size, width, height, frame_count, loop_count); }

	/// Decodes one frame of an animated GIF or APNG into tightly packed
	/// RGBA8 pixels, composed as it is shown (the frames before it drawn and
	/// disposed of). Frame 0 of a still image is the image. Thread-safe.
	/// delay Receives the seconds the frame is shown (0 for a still image); may be NULL.
	/// Returns: The pixels, to release with Rpixels_free; NULL when the frame does not exist.
	static uint8_t* decode_frame(const void* data, size_t data_size, int frame, int* width, int* height, double* delay) { return Rimage_decode_frame(data, data_size, frame, width, height, delay); }

	/// Encodes tightly packed RGBA8 pixels (what Rwindow_capture
	/// returns) as a PNG file in memory. Thread-safe.
	/// size Receives the number of bytes.
	/// Returns: The bytes of the file, to release with Rpixels_free; NULL when
	/// there are no pixels.
	static uint8_t* encode_png(const uint8_t* rgba, int width, int height, size_t* size) { return Rimage_encode_png(rgba, width, height, size); }

	/// Writes tightly packed RGBA8 pixels to a PNG file: a screenshot
	/// of Rwindow_capture, a picture made by the application. Thread-safe.
	/// Returns: R_FALSE when the file cannot be written.
	static int save_png(const char* path, const uint8_t* rgba, int width, int height) { return Rimage_save_png(path, rgba, width, height); }

	void set_texture(Rid texture) const { Rimage_set_texture(id_, texture); }

	/// Color the image is multiplied by (white by default). An SVG in
	/// currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
	/// the text around it until a tint is given; then in the tint. XML: Tint.
	void set_tint_color(float r, float g, float b, float a) const { Rimage_set_tint_color(id_, r, g, b, a); }

	/// R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText.
	void set_tint_text(int enabled) const { Rimage_set_tint_text(id_, enabled); }

	void set_stretch(RStretch stretch) const { Rimage_set_stretch(id_, stretch); }

	/// Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1.
	void set_region(float min_u, float min_v, float max_u, float max_v) const { Rimage_set_region(id_, min_u, min_v, max_u, max_v); }

	void set_corner_radius(float radius) const { Rimage_set_corner_radius(id_, radius); }

	/// R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more).
	int is_animated() const { return Rimage_is_animated(id_); }

	/// Returns: The frames of its animation; 1 for a still image, 0 without a texture.
	int get_frame_count() const { return Rimage_get_frame_count(id_); }

	/// Returns: The seconds one play of its animation lasts (0 for a still image).
	double get_duration() const { return Rimage_get_duration(id_); }

	/// Returns: The seconds a frame of its animation is shown (0 for a frame that does not exist).
	double get_frame_delay(int frame) const { return Rimage_get_frame_delay(id_, frame); }

	/// Plays the animation from the frame it is on (from the first
	/// again when it had finished). An Image plays as soon as it is given an
	/// animated texture, unless XML says Animate="false".
	void play() const { Rimage_play(id_); }

	/// Stops the animation on the frame it is on.
	void pause() const { Rimage_pause(id_); }

	/// Stops the animation and shows its first frame.
	void stop() const { Rimage_stop(id_); }

	int is_playing() const { return Rimage_is_playing(id_); }

	/// Shows a frame (from 0), playing on from it if it plays.
	void set_frame(int frame) const { Rimage_set_frame(id_, frame); }

	int get_frame() const { return Rimage_get_frame(id_); }

	/// How many times the animation plays before it stops on its last
	/// frame: 0 forever, -1 what the file says (the default). XML: Loop
	/// (a number; also Forever, Once).
	void set_loop_count(int count) const { Rimage_set_loop_count(id_, count); }

	/// Returns: The plays of the animation (0: forever), the file's unless it was set.
	int get_loop_count() const { return Rimage_get_loop_count(id_); }

	void set_finished_callback(RImageFinishedCallback callback, void* user_data) const { Rimage_set_finished_callback(id_, callback, user_data); }
	void set_finished_callback(std::function<void(Rid)> callback) const {
		Rimage_set_finished_callback(id_, [](Rid image, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(image); }, detail::keep(id_, 12, std::move(callback)));
	}
};

class TextInput : public Widget {
public:
	using Widget::Widget;
	constexpr TextInput() noexcept = default;
	/// The same widget, seen as a TextInput: nothing is checked.
	constexpr explicit TextInput(const Handle& other) noexcept : Widget(other.id()) {}

	static TextInput create() { return TextInput(Rwidget_create(R_WIDGET_TEXT_INPUT)); }

	void set_text(const char* text) const { Rtext_input_set_text(id_, text); }

	const char* get_text() const { return Rtext_input_get_text(id_); }

	/// Dimmed text shown while the input is empty.
	void set_placeholder(const char* text) const { Rtext_input_set_placeholder(id_, text); }

	void set_password(int password) const { Rtext_input_set_password(id_, password); }

	int is_password() const { return Rtext_input_is_password(id_); }

	int is_read_only() const { return Rtext_input_is_read_only(id_); }

	void set_read_only(int read_only) const { Rtext_input_set_read_only(id_, read_only); }

	/// Maximum number of characters. 0 = no limit (default).
	void set_max_length(int max_length) const { Rtext_input_set_max_length(id_, max_length); }

	void select_all() const { Rtext_input_select_all(id_); }

	/// What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT.
	void set_input_type(RTextInputType type) const { Rtext_input_set_input_type(id_, type); }

	RTextInputType get_input_type() const { return Rtext_input_get_input_type(id_); }

	/// The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT.
	void set_return_key(RReturnKey key) const { Rtext_input_set_return_key(id_, key); }

	RReturnKey get_return_key() const { return Rtext_input_get_return_key(id_); }

	/// Called on every edit.
	void set_changed_callback(RTextChangedCallback callback, void* user_data) const { Rtext_input_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid, const char*)> callback) const {
		Rtext_input_set_changed_callback(id_, [](Rid text_input, const char* text, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(text_input, text); }, detail::keep(id_, 13, std::move(callback)));
	}

	/// Called when Enter is pressed. This also fires the action of the widget.
	void set_committed_callback(RTextChangedCallback callback, void* user_data) const { Rtext_input_set_committed_callback(id_, callback, user_data); }
	void set_committed_callback(std::function<void(Rid, const char*)> callback) const {
		Rtext_input_set_committed_callback(id_, [](Rid text_input, const char* text, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(text_input, text); }, detail::keep(id_, 14, std::move(callback)));
	}

	/// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
	/// a right click on one offers corrections (see SPELL CHECKING). Off by
	/// default. A password is never checked.
	void set_spell_check(int enabled) const { Rtext_input_set_spell_check(id_, enabled); }

	int get_spell_check() const { return Rtext_input_get_spell_check(id_); }

	/// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
	void set_spell_language(const char* language) const { Rtext_input_set_spell_language(id_, language); }
};

class SpinBox : public Widget {
public:
	using Widget::Widget;
	constexpr SpinBox() noexcept = default;
	/// The same widget, seen as a SpinBox: nothing is checked.
	constexpr explicit SpinBox(const Handle& other) noexcept : Widget(other.id()) {}

	static SpinBox create() { return SpinBox(Rwidget_create(R_WIDGET_SPIN_BOX)); }

	void set_range(double minimum, double maximum) const { Rspin_box_set_range(id_, minimum, maximum); }

	void set_value(double value) const { Rspin_box_set_value(id_, value); }

	double get_value() const { return Rspin_box_get_value(id_); }

	/// The range and the step (NULL for what is not wanted).
	void get_range(double* minimum, double* maximum, double* step) const { Rspin_box_get_range(id_, minimum, maximum, step); }

	void set_step(double step) const { Rspin_box_set_step(id_, step); }

	/// Digits shown after the decimal point. Default: 2.
	void set_decimals(int decimals) const { Rspin_box_set_decimals(id_, decimals); }

	/// Step buttons in the looks of Raven too: a down button at the left
	/// end and an up button at the right end, the value between them (XML
	/// `Buttons="True"`). A click steps once; holding a button repeats its step.
	/// The platform looks (Windows, GNOME, macOS) always draw their own buttons.
	/// Default: R_FALSE (drag to scrub, arrows / wheel to step).
	void set_buttons(int buttons) const { Rspin_box_set_buttons(id_, buttons); }

	int get_buttons() const { return Rspin_box_get_buttons(id_); }

	void set_changed_callback(RSpinBoxChangedCallback callback, void* user_data) const { Rspin_box_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid, double)> callback) const {
		Rspin_box_set_changed_callback(id_, [](Rid spin_box, double value, void* kept_) -> void { return (*static_cast<std::function<void(Rid, double)>*>(kept_))(spin_box, value); }, detail::keep(id_, 15, std::move(callback)));
	}
};

class ComboBox : public Widget {
public:
	using Widget::Widget;
	constexpr ComboBox() noexcept = default;
	/// The same widget, seen as a ComboBox: nothing is checked.
	constexpr explicit ComboBox(const Handle& other) noexcept : Widget(other.id()) {}

	static ComboBox create() { return ComboBox(Rwidget_create(R_WIDGET_COMBO_BOX)); }

	/// Returns: The index of the new item.
	int add_item(const char* text) const { return Rcombo_box_add_item(id_, text); }

	void clear_items() const { Rcombo_box_clear_items(id_); }

	int get_item_count() const { return Rcombo_box_get_item_count(id_); }

	const char* get_item_text(int index) const { return Rcombo_box_get_item_text(id_, index); }

	/// Selects an item. -1 selects nothing.
	void set_selected(int index) const { Rcombo_box_set_selected(id_, index); }

	int get_selected() const { return Rcombo_box_get_selected(id_); }

	void set_changed_callback(RComboBoxChangedCallback callback, void* user_data) const { Rcombo_box_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid, int)> callback) const {
		Rcombo_box_set_changed_callback(id_, [](Rid combo_box, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(combo_box, index); }, detail::keep(id_, 16, std::move(callback)));
	}

	/// R_TRUE: the combo box is a text field with its list: the user
	/// may type a text that is not one of the items (Editable="true"). The text
	/// is Rcombo_box_get_text; choosing an item puts its text there. A typed
	/// text equal to an item selects it, any other selects nothing (-1).
	void set_editable(int editable) const { Rcombo_box_set_editable(id_, editable); }

	int is_editable() const { return Rcombo_box_is_editable(id_); }

	/// R_TRUE: typing in the combo box filters its list (Searchable="true"):
	/// the items that contain what was typed, without regard to case or
	/// accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
	/// matches. Up and Down move in the list, Enter chooses, Escape closes it.
	/// A searchable combo box that is not editable comes back to the item
	/// chosen when nothing is.
	void set_searchable(int searchable) const { Rcombo_box_set_searchable(id_, searchable); }

	int is_searchable() const { return Rcombo_box_is_searchable(id_); }

	/// The text shown: what was typed in an editable combo box, else the text of the selected item ("" for none).
	const char* get_text() const { return Rcombo_box_get_text(id_); }

	/// Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text.
	void set_text(const char* text) const { Rcombo_box_set_text(id_, text); }

	void set_text_changed_callback(RComboBoxTextCallback callback, void* user_data) const { Rcombo_box_set_text_changed_callback(id_, callback, user_data); }
	void set_text_changed_callback(std::function<void(Rid, const char*)> callback) const {
		Rcombo_box_set_text_changed_callback(id_, [](Rid combo_box, const char* text, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(combo_box, text); }, detail::keep(id_, 17, std::move(callback)));
	}

	/// Opens (R_TRUE) or closes the list.
	void set_open(int open) const { Rcombo_box_set_open(id_, open); }

	int is_open() const { return Rcombo_box_is_open(id_); }
};

class Separator : public Widget {
public:
	using Widget::Widget;
	constexpr Separator() noexcept = default;
	/// The same widget, seen as a Separator: nothing is checked.
	constexpr explicit Separator(const Handle& other) noexcept : Widget(other.id()) {}

	static Separator create() { return Separator(Rwidget_create(R_WIDGET_SEPARATOR)); }

	/// R_HORIZONTAL draws a horizontal line (default).
	void set_orientation(ROrientation orientation) const { Rseparator_set_orientation(id_, orientation); }
};

class ListView : public Widget {
public:
	using Widget::Widget;
	constexpr ListView() noexcept = default;
	/// The same widget, seen as a ListView: nothing is checked.
	constexpr explicit ListView(const Handle& other) noexcept : Widget(other.id()) {}

	static ListView create() { return ListView(Rwidget_create(R_WIDGET_LIST_VIEW)); }

	/// Returns: The index of the new item.
	int add_item(const char* text) const { return Rlist_view_add_item(id_, text); }

	void set_item_text(int index, const char* text) const { Rlist_view_set_item_text(id_, index, text); }

	const char* get_item_text(int index) const { return Rlist_view_get_item_text(id_, index); }

	void remove_item(int index) const { Rlist_view_remove_item(id_, index); }

	void clear_items() const { Rlist_view_clear_items(id_); }

	int get_item_count() const { return Rlist_view_get_item_count(id_); }

	void set_virtual_items(int count, RListItemTextCallback callback, void* user_data) const { Rlist_view_set_virtual_items(id_, count, callback, user_data); }
	void set_virtual_items(int count, std::function<const char*(Rid, int)> callback) const {
		Rlist_view_set_virtual_items(id_, count, [](Rid list_view, int index, void* kept_) -> const char* { return (*static_cast<std::function<const char*(Rid, int)>*>(kept_))(list_view, index); }, detail::keep(id_, 18, std::move(callback)));
	}

	void set_item_color_callback(RListItemColorCallback callback, void* user_data) const { Rlist_view_set_item_color_callback(id_, callback, user_data); }
	void set_item_color_callback(std::function<int(Rid, int, float*, float*, float*, float*)> callback) const {
		Rlist_view_set_item_color_callback(id_, [](Rid list_view, int index, float* r, float* g, float* b, float* a, void* kept_) -> int { return (*static_cast<std::function<int(Rid, int, float*, float*, float*, float*)>*>(kept_))(list_view, index, r, g, b, a); }, detail::keep(id_, 19, std::move(callback)));
	}

	/// Selects a row. -1 selects nothing.
	void set_selected(int index) const { Rlist_view_set_selected(id_, index); }

	int get_selected() const { return Rlist_view_get_selected(id_); }

	void scroll_to_item(int index) const { Rlist_view_scroll_to_item(id_, index); }

	void set_selection_changed_callback(RListEventCallback callback, void* user_data) const { Rlist_view_set_selection_changed_callback(id_, callback, user_data); }
	void set_selection_changed_callback(std::function<void(Rid, int)> callback) const {
		Rlist_view_set_selection_changed_callback(id_, [](Rid list_view, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(list_view, index); }, detail::keep(id_, 20, std::move(callback)));
	}

	/// Called on double click or Enter. This also fires the action of the widget.
	void set_activated_callback(RListEventCallback callback, void* user_data) const { Rlist_view_set_activated_callback(id_, callback, user_data); }
	void set_activated_callback(std::function<void(Rid, int)> callback) const {
		Rlist_view_set_activated_callback(id_, [](Rid list_view, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(list_view, index); }, detail::keep(id_, 21, std::move(callback)));
	}
};

class TreeView : public Widget {
public:
	using Widget::Widget;
	constexpr TreeView() noexcept = default;
	/// The same widget, seen as a TreeView: nothing is checked.
	constexpr explicit TreeView(const Handle& other) noexcept : Widget(other.id()) {}

	static TreeView create() { return TreeView(Rwidget_create(R_WIDGET_TREE_VIEW)); }

	/// Adds an item.
	/// parent_item Item to add under, or R_INVALID_ID for a top-level item.
	/// Returns: The handle of the new item.
	Rid add_item(Rid parent_item, const char* text) const { return Rtree_view_add_item(id_, parent_item, text); }

	void clear_items() const { Rtree_view_clear_items(id_); }

	/// Top-level items of a tree.
	int get_item_count() const { return Rtree_view_get_item_count(id_); }

	Rid get_item(int index) const { return Rtree_view_get_item(id_, index); }

	/// Selects an item. R_INVALID_ID selects nothing.
	void set_selected_item(Rid item) const { Rtree_view_set_selected_item(id_, item); }

	Rid get_selected_item() const { return Rtree_view_get_selected_item(id_); }

	void set_selection_changed_callback(RTreeEventCallback callback, void* user_data) const { Rtree_view_set_selection_changed_callback(id_, callback, user_data); }
	void set_selection_changed_callback(std::function<void(Rid, Rid)> callback) const {
		Rtree_view_set_selection_changed_callback(id_, [](Rid tree_view, Rid item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, Rid)>*>(kept_))(tree_view, item); }, detail::keep(id_, 22, std::move(callback)));
	}

	/// Called on double click or Enter. This also fires the action of the widget.
	void set_activated_callback(RTreeEventCallback callback, void* user_data) const { Rtree_view_set_activated_callback(id_, callback, user_data); }
	void set_activated_callback(std::function<void(Rid, Rid)> callback) const {
		Rtree_view_set_activated_callback(id_, [](Rid tree_view, Rid item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, Rid)>*>(kept_))(tree_view, item); }, detail::keep(id_, 23, std::move(callback)));
	}

	/// Several items can be selected: Ctrl + click adds or removes one,
	/// Shift + click selects a range. The selection callback receives the item
	/// clicked last (the primary one, Rtree_view_get_selected_item).
	void set_multi_select(int enabled) const { Rtree_view_set_multi_select(id_, enabled); }

	void clear_selection() const { Rtree_view_clear_selection(id_); }

	/// Selected items, top to bottom.
	int get_selection_count() const { return Rtree_view_get_selection_count(id_); }

	Rid get_selection(int index) const { return Rtree_view_get_selection(id_, index); }

	void scroll_to_item(Rid item) const { Rtree_view_scroll_to_item(id_, item); }

	void set_context_callback(RTreeContextCallback callback, void* user_data) const { Rtree_view_set_context_callback(id_, callback, user_data); }
	void set_context_callback(std::function<void(Rid, Rid, float, float)> callback) const {
		Rtree_view_set_context_callback(id_, [](Rid tree_view, Rid item, float x, float y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, Rid, float, float)>*>(kept_))(tree_view, item, x, y); }, detail::keep(id_, 24, std::move(callback)));
	}

	/// Items can be dragged: the selection is given to Rdrag_begin with
	/// this type and, as data, the handles of the items in decimal separated
	/// by spaces. NULL: no drag (default).
	void set_drag_type(const char* type) const { Rtree_view_set_drag_type(id_, type); }

	/// Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID.
	Rid get_item_at(float local_x, float local_y) const { return Rtree_view_get_item_at(id_, local_x, local_y); }

	/// Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it.
	void set_drop_highlight(Rid item, int whole_tree) const { Rtree_view_set_drop_highlight(id_, item, whole_tree); }
};

class MenuItem : public Widget {
public:
	using Widget::Widget;
	constexpr MenuItem() noexcept = default;
	/// The same widget, seen as a MenuItem: nothing is checked.
	constexpr explicit MenuItem(const Handle& other) noexcept : Widget(other.id()) {}

	static MenuItem create() { return MenuItem(Rwidget_create(R_WIDGET_MENU_ITEM)); }

	void set_text(const char* text) const { Rmenu_item_set_text(id_, text); }

	const char* get_text() const { return Rmenu_item_get_text(id_); }

	/// Shows a shortcut next to the item and triggers the item when the
	/// keys are pressed in the window of its menu bar.
	void set_shortcut(RKey key, Ruint modifiers) const { Rmenu_item_set_shortcut(id_, key, modifiers); }

	/// Display-only shortcut hint; copied, never binds a key. Overrides
	/// the formatted shortcut without changing its binding. NULL restores the
	/// formatted shortcut; an empty string hides it. XML: ShortcutText.
	void set_shortcut_text(const char* text) const { Rmenu_item_set_shortcut_text(id_, text); }

	void set_checkable(int checkable) const { Rmenu_item_set_checkable(id_, checkable); }

	void set_checked(int checked) const { Rmenu_item_set_checked(id_, checked); }

	/// Icon drawn before the text of a menu item (after the check mark column).
	/// texture R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture.
	/// tint    R_TRUE: the texture is a mask drawn in the text color (monochrome icons).
	///                An SVG in currentColor (Ricon_get) always is. XML: Icon.
	void set_icon(Rid texture, float u0, float v0, float u1, float v1, int tint) const { Rmenu_item_set_icon(id_, texture, u0, v0, u1, v1, tint); }

	int is_checked() const { return Rmenu_item_is_checked(id_); }

	void set_clicked_callback(RMenuItemClickedCallback callback, void* user_data) const { Rmenu_item_set_clicked_callback(id_, callback, user_data); }
	void set_clicked_callback(std::function<void(Rid)> callback) const {
		Rmenu_item_set_clicked_callback(id_, [](Rid item, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(item); }, detail::keep(id_, 25, std::move(callback)));
	}
};

class Menu : public Widget {
public:
	using Widget::Widget;
	constexpr Menu() noexcept = default;
	/// The same widget, seen as a Menu: nothing is checked.
	constexpr explicit Menu(const Handle& other) noexcept : Widget(other.id()) {}

	static Menu create() { return Menu(Rwidget_create(R_WIDGET_MENU)); }

	/// The menu bar of the system. On macOS, the first MenuBar of a
	/// window is shown in the bar at the top of the screen while the window is
	/// the active one, after the menu of the application (About, Hide, Quit);
	/// it then takes no room in the window. Its shortcuts are those of the
	/// system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
	/// drawn in the window. On by default; R_FALSE keeps it in the window
	/// everywhere. In XML: <MenuBar Native="false">.
	void bar_set_native(int native) const { Rmenu_bar_set_native(id_, native); }

	/// Returns: R_TRUE while the menu bar is shown by the system instead of the window.
	int bar_is_native() const { return Rmenu_bar_is_native(id_); }

	/// Creates a menu inside a menu bar or as a sub-menu of another menu.
	Rid add_menu(const char* title) const { return Rmenu_add_menu(id_, title); }

	void set_title(const char* title) const { Rmenu_set_title(id_, title); }

	Rid add_item(const char* text) const { return Rmenu_add_item(id_, text); }

	Rid add_separator() const { return Rmenu_add_separator(id_); }

	/// A noninteractive caption row, skipped by keyboard navigation.
	Rid add_header(const char* text) const { return Rmenu_add_header(id_, text); }

	/// A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars.
	Rid bar_add_divider() const { return Rmenu_bar_add_divider(id_); }

	/// Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars.
	void set_title_color(float r, float g, float b, float a) const { Rmenu_set_title_color(id_, r, g, b, a); }

	/// Opens a menu as a popup at a position of the window (logical units).
	void open(Rid window, float x, float y) const { Rmenu_open(id_, window, x, y); }
};

class Panel : public Widget {
public:
	using Widget::Widget;
	constexpr Panel() noexcept = default;
	/// The same widget, seen as a Panel: nothing is checked.
	constexpr explicit Panel(const Handle& other) noexcept : Widget(other.id()) {}

	/// Gap inserted between neighbouring children.
	void set_spacing(float spacing) const { Rpanel_set_spacing(id_, spacing); }

	float get_spacing() const { return Rpanel_get_spacing(id_); }
};

class UniformGrid : public Widget {
public:
	using Widget::Widget;
	constexpr UniformGrid() noexcept = default;
	/// The same widget, seen as a UniformGrid: nothing is checked.
	constexpr explicit UniformGrid(const Handle& other) noexcept : Widget(other.id()) {}

	static UniformGrid create() { return UniformGrid(Rwidget_create(R_WIDGET_UNIFORM_GRID)); }

	/// Places children automatically, left to right then top to bottom,
	/// in the given number of columns. 0 uses the grid cell of each slot (default).
	void set_columns(int columns) const { Runiform_grid_set_columns(id_, columns); }

	void set_min_cell_size(float width, float height) const { Runiform_grid_set_min_cell_size(id_, width, height); }
};

class Grid : public Widget {
public:
	using Widget::Widget;
	constexpr Grid() noexcept = default;
	/// The same widget, seen as a Grid: nothing is checked.
	constexpr explicit Grid(const Handle& other) noexcept : Widget(other.id()) {}

	static Grid create() { return Grid(Rwidget_create(R_WIDGET_GRID)); }

	/// Lets a column / row grow to take a share of the free space
	/// (Slate FillColumn / FillRow). 0 sizes it to its content (default).
	void set_column_fill(int column, float coefficient) const { Rgrid_set_column_fill(id_, column, coefficient); }

	void set_row_fill(int row, float coefficient) const { Rgrid_set_row_fill(id_, row, coefficient); }
};

class Border : public Widget {
public:
	using Widget::Widget;
	constexpr Border() noexcept = default;
	/// The same widget, seen as a Border: nothing is checked.
	constexpr explicit Border(const Handle& other) noexcept : Widget(other.id()) {}

	static Border create() { return Border(Rwidget_create(R_WIDGET_BORDER)); }

	/// Space between the outline and the child.
	void set_padding(float left, float top, float right, float bottom) const { Rborder_set_padding(id_, left, top, right, bottom); }

	/// Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background.
	void set_background(float r, float g, float b, float a) const { Rborder_set_background(id_, r, g, b, a); }

	/// Outline width and color. Width 0 draws no outline (default).
	void set_outline(float width, float r, float g, float b, float a) const { Rborder_set_outline(id_, width, r, g, b, a); }

	void set_corner_radius(float top_left, float top_right, float bottom_right, float bottom_left) const { Rborder_set_corner_radius(id_, top_left, top_right, bottom_right, bottom_left); }

	/// Soft drop shadow behind the border. Blur 0 disables it (default).
	void set_shadow(float blur, float offset_x, float offset_y) const { Rborder_set_shadow(id_, blur, offset_x, offset_y); }

	/// What the border is made of. R_MATERIAL_GLASS turns it into a
	/// panel of glass tinted by its background color (the alpha of the color
	/// is the strength of the tint): floating tool bars, side bars, cards.
	void set_material(RMaterial material) const { Rborder_set_material(id_, material); }

	/// The background of a border becomes an effect (its Background,
	/// if any, is drawn under it; its child over it). R_INVALID_ID removes it.
	/// XML: Effect="aurora" or Effect="file.spv", EffectColor, EffectColor2,
	/// EffectParams="a,b,c,d", EffectAnimate, EffectBackdrop (for a file).
	void set_effect(Rid shader, const RShaderLook* look) const { Rborder_set_effect(id_, shader, look); }

	Rid get_effect() const { return Rborder_get_effect(id_); }
};

class SizeBox : public Widget {
public:
	using Widget::Widget;
	constexpr SizeBox() noexcept = default;
	/// The same widget, seen as a SizeBox: nothing is checked.
	constexpr explicit SizeBox(const Handle& other) noexcept : Widget(other.id()) {}

	static SizeBox create() { return SizeBox(Rwidget_create(R_WIDGET_SIZE_BOX)); }

	/// Keeps the child at a fixed width / height ratio, as large as fits.
	/// 0 disables it (default). The fixed, minimum and maximum sizes are set
	/// with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
	void set_aspect_ratio(float ratio) const { Rsize_box_set_aspect_ratio(id_, ratio); }
};

class Spacer : public Widget {
public:
	using Widget::Widget;
	constexpr Spacer() noexcept = default;
	/// The same widget, seen as a Spacer: nothing is checked.
	constexpr explicit Spacer(const Handle& other) noexcept : Widget(other.id()) {}

	static Spacer create() { return Spacer(Rwidget_create(R_WIDGET_SPACER)); }

	void set_size(float width, float height) const { Rspacer_set_size(id_, width, height); }
};

class ScrollBox : public Widget {
public:
	using Widget::Widget;
	constexpr ScrollBox() noexcept = default;
	/// The same widget, seen as a ScrollBox: nothing is checked.
	constexpr explicit ScrollBox(const Handle& other) noexcept : Widget(other.id()) {}

	static ScrollBox create() { return ScrollBox(Rwidget_create(R_WIDGET_SCROLL_BOX)); }

	/// Direction in which children are stacked and scrolled. Default: R_VERTICAL.
	void set_orientation(ROrientation orientation) const { Rscroll_box_set_orientation(id_, orientation); }

	/// R_TRUE also scrolls across the stacking direction when the content is too large.
	void set_scroll_both(int enabled) const { Rscroll_box_set_scroll_both(id_, enabled); }

	void set_offset(float x, float y) const { Rscroll_box_set_offset(id_, x, y); }

	void get_offset(float* x, float* y) const { Rscroll_box_get_offset(id_, x, y); }

	void scroll_to_end() const { Rscroll_box_scroll_to_end(id_); }
};

class Splitter : public Widget {
public:
	using Widget::Widget;
	constexpr Splitter() noexcept = default;
	/// The same widget, seen as a Splitter: nothing is checked.
	constexpr explicit Splitter(const Handle& other) noexcept : Widget(other.id()) {}

	static Splitter create() { return Splitter(Rwidget_create(R_WIDGET_SPLITTER)); }

	/// R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them.
	void set_orientation(ROrientation orientation) const { Rsplitter_set_orientation(id_, orientation); }

	void set_min_pane_size(float size) const { Rsplitter_set_min_pane_size(id_, size); }
};

class Switcher : public Widget {
public:
	using Widget::Widget;
	constexpr Switcher() noexcept = default;
	/// The same widget, seen as a Switcher: nothing is checked.
	constexpr explicit Switcher(const Handle& other) noexcept : Widget(other.id()) {}

	static Switcher create() { return Switcher(Rwidget_create(R_WIDGET_SWITCHER)); }

	void set_index(int index) const { Rswitcher_set_index(id_, index); }

	int get_index() const { return Rswitcher_get_index(id_); }
};

class TabView : public Widget {
public:
	using Widget::Widget;
	constexpr TabView() noexcept = default;
	/// The same widget, seen as a TabView: nothing is checked.
	constexpr explicit TabView(const Handle& other) noexcept : Widget(other.id()) {}

	static TabView create() { return TabView(Rwidget_create(R_WIDGET_TAB_VIEW)); }

	/// Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
	/// Returns: The index of the new tab, or -1.
	int add_tab(const char* title, Rid content) const { return Rtab_view_add_tab(id_, title, content); }

	void set_active(int index) const { Rtab_view_set_active(id_, index); }

	int get_active() const { return Rtab_view_get_active(id_); }

	void set_changed_callback(RTabChangedCallback callback, void* user_data) const { Rtab_view_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid, int)> callback) const {
		Rtab_view_set_changed_callback(id_, [](Rid tab_view, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(tab_view, index); }, detail::keep(id_, 26, std::move(callback)));
	}

	/// Documents mode: the major tabs of an application (the level,
	/// then one tab per open asset, as in Unreal): tabs on the left with an
	/// icon and a close button (a middle click closes too), shrinking when
	/// they do not fit, no slide between pages. XML: Documents="true".
	void set_documents(int documents) const { Rtab_view_set_documents(id_, documents); }

	int get_tab_count() const { return Rtab_view_get_tab_count(id_); }

	/// The page of a tab, R_INVALID_ID if none.
	Rid get_tab(int index) const { return Rtab_view_get_tab(id_, index); }

	/// Index of the tab of a page, -1 if none.
	int find_tab(Rid content) const { return Rtab_view_find_tab(id_, content); }

	void set_tab_title(Rid content, const char* title) const { Rtab_view_set_tab_title(id_, content, title); }

	/// Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon.
	void set_tab_icon(Rid content, Rid texture, float u0, float v0, float u1, float v1, int tint) const { Rtab_view_set_tab_icon(id_, content, texture, u0, v0, u1, v1, tint); }

	/// R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default.
	void set_tab_closable(Rid content, int closable) const { Rtab_view_set_tab_closable(id_, content, closable); }

	/// Shows the tab of a page (the changed callback is called).
	void show_tab(Rid content) const { Rtab_view_show_tab(id_, content); }

	void set_close_callback(RTabCloseCallback callback, void* user_data) const { Rtab_view_set_close_callback(id_, callback, user_data); }
	void set_close_callback(std::function<int(Rid, int, Rid)> callback) const {
		Rtab_view_set_close_callback(id_, [](Rid tab_view, int index, Rid content, void* kept_) -> int { return (*static_cast<std::function<int(Rid, int, Rid)>*>(kept_))(tab_view, index, content); }, detail::keep(id_, 27, std::move(callback)));
	}
};

class Expander : public Widget {
public:
	using Widget::Widget;
	constexpr Expander() noexcept = default;
	/// The same widget, seen as a Expander: nothing is checked.
	constexpr explicit Expander(const Handle& other) noexcept : Widget(other.id()) {}

	static Expander create() { return Expander(Rwidget_create(R_WIDGET_EXPANDER)); }

	void set_title(const char* title) const { Rexpander_set_title(id_, title); }

	const char* get_title() const { return Rexpander_get_title(id_); }

	void set_expanded(int expanded) const { Rexpander_set_expanded(id_, expanded); }

	int is_expanded() const { return Rexpander_is_expanded(id_); }

	void set_changed_callback(RExpanderChangedCallback callback, void* user_data) const { Rexpander_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid, int)> callback) const {
		Rexpander_set_changed_callback(id_, [](Rid expander, int expanded, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(expander, expanded); }, detail::keep(id_, 28, std::move(callback)));
	}
};

class TextEditor : public Widget {
public:
	using Widget::Widget;
	constexpr TextEditor() noexcept = default;
	/// The same widget, seen as a TextEditor: nothing is checked.
	constexpr explicit TextEditor(const Handle& other) noexcept : Widget(other.id()) {}

	/// text Initial content, or NULL.
	static TextEditor create(const char* text) { return TextEditor(Rtext_editor_create(text)); }

	/// Replaces the whole text. The history of undo is cleared; the changed callback is not called.
	void set_text(const char* text) const { Rtext_editor_set_text(id_, text); }

	/// Returns: The whole text, lines separated by '\n'. Valid until the next call or the next edit.
	const char* get_text() const { return Rtext_editor_get_text(id_); }

	/// Returns: The number of bytes of Rtext_editor_get_text.
	int get_length() const { return Rtext_editor_get_length(id_); }

	int get_line_count() const { return Rtext_editor_get_line_count(id_); }

	/// Returns: One line, without its line break. Valid until the next edit. NULL when `line` is out of range.
	const char* get_line(int line) const { return Rtext_editor_get_line(id_, line); }

	/// Types a text at the cursor, replacing the selection, as the user
	/// would (at every cursor when there are several): it can be undone and
	/// the changed callback is called.
	void insert_text(const char* text) const { Rtext_editor_insert_text(id_, text); }

	void set_cursor(int line, int column) const { Rtext_editor_set_cursor(id_, line, column); }

	void get_cursor(int* line, int* column) const { Rtext_editor_get_cursor(id_, line, column); }

	/// Selects from one position to another; the cursor is on the second.
	void select(int from_line, int from_column, int to_line, int to_column) const { Rtext_editor_select(id_, from_line, from_column, to_line, to_column); }

	void select_all() const { Rtext_editor_select_all(id_); }

	/// Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected.
	int get_selection(int* from_line, int* from_column, int* to_line, int* to_column) const { return Rtext_editor_get_selection(id_, from_line, from_column, to_line, to_column); }

	/// Returns: The selected text, "" when there is none. Valid until the next call or the next edit.
	const char* get_selected_text() const { return Rtext_editor_get_selected_text(id_); }

	/// Scrolls so that a line is visible.
	void scroll_to_line(int line) const { Rtext_editor_scroll_to_line(id_, line); }

	/// Adds a cursor (a caret) to the editor; the main cursor stays
	/// the main one. A cursor over another one, or at the place of another
	/// caret, becomes one with it. Rtext_editor_set_cursor,
	/// Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
	void add_cursor(int line, int column) const { Rtext_editor_add_cursor(id_, line, column); }

	/// Adds a cursor that selects from one position to another (its caret on the second).
	void add_selection(int from_line, int from_column, int to_line, int to_column) const { Rtext_editor_add_selection(id_, from_line, from_column, to_line, to_column); }

	/// Returns: The number of cursors, the main one included (1 at least).
	int get_cursor_count() const { return Rtext_editor_get_cursor_count(id_); }

	/// A cursor by its index, in the order of the text (0 for the
	/// first): its caret and the anchor of its selection (the same position
	/// when nothing is selected). Returns R_FALSE when `index` is out of range.
	int get_cursor_at(int index, int* line, int* column, int* anchor_line, int* anchor_column) const { return Rtext_editor_get_cursor_at(id_, index, line, column, anchor_line, anchor_column); }

	/// Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at.
	int get_main_cursor() const { return Rtext_editor_get_main_cursor(id_); }

	/// Back to the main cursor alone, as Escape does.
	void clear_cursors() const { Rtext_editor_clear_cursors(id_); }

	/// What Ctrl+D does: with nothing selected, selects the word at
	/// each caret; else adds a cursor on the next occurrence of the main
	/// selection (with its case, a whole word when it was selected so) that no
	/// cursor selects, going on from the start of the text. Returns R_FALSE
	/// when there is none.
	int add_next_occurrence() const { return Rtext_editor_add_next_occurrence(id_); }

	/// What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number.
	int select_all_occurrences() const { return Rtext_editor_select_all_occurrences(id_); }

	/// Folds the region that starts at a line: the lines after it, up
	/// to the one before the bracket that closes it (or to the last one more
	/// indented), are hidden. When the line starts none, or it is folded
	/// already, the nearest region around the line is folded. Cursors in it
	/// go to the end of its first line. Returns R_FALSE when there is none.
	/// Line numbers stay those of the text. Folds follow the lines when text
	/// is added or removed elsewhere; editing a hidden line (or the line break
	/// of the first line) unfolds its region, and so does a match of the
	/// search or a cursor that goes into it.
	int fold(int line) const { return Rtext_editor_fold(id_, line); }

	/// Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there.
	int unfold(int line) const { return Rtext_editor_unfold(id_, line); }

	/// Folds every region, those inside others too.
	void fold_all() const { Rtext_editor_fold_all(id_); }

	void unfold_all() const { Rtext_editor_unfold_all(id_); }

	/// Returns: R_TRUE when a folded region starts at this line.
	int is_folded(int line) const { return Rtext_editor_is_folded(id_, line); }

	/// Returns: R_TRUE when the line is hidden in a folded region.
	int is_line_hidden(int line) const { return Rtext_editor_is_line_hidden(id_, line); }

	/// Returns: The last line of the region that starts at a line (folded or not), -1 when it starts none.
	int get_fold_end(int line) const { return Rtext_editor_get_fold_end(id_, line); }

	/// R_FALSE unfolds everything and stops folding: no markers, and
	/// Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
	/// XML: Folding="false".
	void set_folding(int enabled) const { Rtext_editor_set_folding(id_, enabled); }

	int get_folding() const { return Rtext_editor_get_folding(id_); }

	void undo() const { Rtext_editor_undo(id_); }

	void redo() const { Rtext_editor_redo(id_); }

	int can_undo() const { return Rtext_editor_can_undo(id_); }

	int can_redo() const { return Rtext_editor_can_redo(id_); }

	/// A read-only editor can still be scrolled, selected and copied.
	void set_read_only(int read_only) const { Rtext_editor_set_read_only(id_, read_only); }

	/// Long lines continue on the next row instead of scrolling sideways. Off by default.
	void set_word_wrap(int enabled) const { Rtext_editor_set_word_wrap(id_, enabled); }

	/// Shows the line numbers in a margin. Off by default.
	void set_line_numbers(int enabled) const { Rtext_editor_set_line_numbers(id_, enabled); }

	/// Width of a tab, in spaces (4 by default).
	void set_tab_size(int spaces) const { Rtext_editor_set_tab_size(id_, spaces); }

	/// R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default.
	void set_tab_inserts_spaces(int enabled) const { Rtext_editor_set_tab_inserts_spaces(id_, enabled); }

	/// The same as Rtext_editor_set_language with "XML", "C" or NULL.
	void set_syntax(RSyntax syntax) const { Rtext_editor_set_syntax(id_, syntax); }

	/// font R_INVALID_ID uses the font of the theme (or the fixed-width
	/// font, with a language).
	/// size 0 uses the font size of the theme.
	void set_font(Rid font, float size) const { Rtext_editor_set_font(id_, font, size); }

	/// Text shown, dimmed, while the editor is empty.
	void set_placeholder(const char* text) const { Rtext_editor_set_placeholder(id_, text); }

	/// Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
	/// The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
	/// Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
	/// program, the top of the view stays and the zoom callback is not called.
	/// XML: Zoom="1.25".
	void set_zoom(float zoom) const { Rtext_editor_set_zoom(id_, zoom); }

	float get_zoom() const { return Rtext_editor_get_zoom(id_); }

	/// R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false".
	void set_zoomable(int zoomable) const { Rtext_editor_set_zoomable(id_, zoomable); }

	void set_zoom_callback(RTextEditorZoomCallback callback, void* user_data) const { Rtext_editor_set_zoom_callback(id_, callback, user_data); }
	void set_zoom_callback(std::function<void(Rid, float)> callback) const {
		Rtext_editor_set_zoom_callback(id_, [](Rid editor, float zoom, void* kept_) -> void { return (*static_cast<std::function<void(Rid, float)>*>(kept_))(editor, zoom); }, detail::keep(id_, 29, std::move(callback)));
	}

	/// Gives the editor a language, by name ("C++", "Python"...), by
	/// another usual name ("cpp", "js") or by the extension of its files
	/// ("rs"). NULL or "" removes it. An editor with a language uses the
	/// fixed-width font unless it was given a font.
	void set_language(const char* name) const { Rtext_editor_set_language(id_, name); }

	/// Returns: The name of the language of the editor, or "".
	const char* get_language() const { return Rtext_editor_get_language(id_); }

	/// R_TRUE makes the editor an editor of Markdown (the "Markdown"
	/// language; Markdown="true" in XML): the text stays as it is written,
	/// and what it formats shows while typing, strong text in bold,
	/// emphasized text in italic, titles in bold, code, links and marks in
	/// their colors. A label with Rlabel_set_markdown shows the same text
	/// formatted. R_FALSE removes the language.
	void set_markdown(int enabled) const { Rtext_editor_set_markdown(id_, enabled); }

	int get_markdown() const { return Rtext_editor_get_markdown(id_); }

	/// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
	/// a right click on one offers corrections (see SPELL CHECKING in
	/// raven_controls.h). Only the lines shown are checked, again when they
	/// change. Off by default: it is meant for prose, not for code.
	void set_spell_check(int enabled) const { Rtext_editor_set_spell_check(id_, enabled); }

	int get_spell_check() const { return Rtext_editor_get_spell_check(id_); }

	/// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
	void set_spell_language(const char* language) const { Rtext_editor_set_spell_language(id_, language); }

	/// What the language of the editor makes of the character at a
	/// position: the colors come from it. R_TOKEN_TEXT without a language.
	RToken get_token(int line, int column) const { return Rtext_editor_get_token(id_, line, column); }

	/// R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default.
	void set_completion(int enabled) const { Rtext_editor_set_completion(id_, enabled); }

	/// Proposes words for what is before the cursor, as Ctrl+Space does.
	void show_completions() const { Rtext_editor_show_completions(id_); }

	int is_completing() const { return Rtext_editor_is_completing(id_); }

	void set_completion_callback(RCompletionCallback callback, void* user_data) const { Rtext_editor_set_completion_callback(id_, callback, user_data); }
	void set_completion_callback(std::function<void(Rid, const char*)> callback) const {
		Rtext_editor_set_completion_callback(id_, [](Rid editor, const char* prefix, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(editor, prefix); }, detail::keep(id_, 30, std::move(callback)));
	}

	/// Adds a proposal. Only from a completion callback. Proposals that
	/// do not start with the prefix are left out; the others keep the order
	/// they were added in.
	/// detail A few words shown beside it ("function", "int"), or NULL.
	void add_completion(const char* text, const char* detail) const { Rtext_editor_add_completion(id_, text, detail); }

	/// Adds a proposal that writes another text than the one it shows
	/// and is matched on: "Threshold", listed and filtered as such, that
	/// writes "Threshold(" when chosen. Only from a completion callback.
	/// insert What replaces the word being typed; NULL or "" is `text`.
	void add_completion_insert(const char* text, const char* detail, const char* insert) const { Rtext_editor_add_completion_insert(id_, text, detail, insert); }

	/// R_FALSE leaves the words of the language and the names of the
	/// text out of the proposals: only the completion callback's are listed
	/// (a language server that knows better). On by default.
	void set_completion_words(int enabled) const { Rtext_editor_set_completion_words(id_, enabled); }

	/// R_FALSE stops the editor from closing brackets and quotes and
	/// from indenting after them. On by default; it only acts with a language.
	void set_auto_pairs(int enabled) const { Rtext_editor_set_auto_pairs(id_, enabled); }

	/// Underlines a part of a line and attaches a message to it, shown
	/// when the pointer rests there: an error of a compiler, a warning.
	/// Markers follow their line when text is added or removed above it, and
	/// go away when their own line is edited.
	/// to_column -1 for the end of the line.
	void add_marker(int line, int from_column, int to_column, RMarkerKind kind, const char* message) const { Rtext_editor_add_marker(id_, line, from_column, to_column, kind, message); }

	void clear_markers() const { Rtext_editor_clear_markers(id_); }

	int get_marker_count() const { return Rtext_editor_get_marker_count(id_); }

	void set_hover_callback(RTextEditorHoverCallback callback, void* user_data) const { Rtext_editor_set_hover_callback(id_, callback, user_data); }
	void set_hover_callback(std::function<const char*(Rid, int, int)> callback) const {
		Rtext_editor_set_hover_callback(id_, [](Rid editor, int line, int column, void* kept_) -> const char* { return (*static_cast<std::function<const char*(Rid, int, int)>*>(kept_))(editor, line, column); }, detail::keep(id_, 31, std::move(callback)));
	}

	/// Sets what is searched for, with RSearchFlags, and shows every
	/// match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
	/// R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
	/// break finds nothing. NULL or "" clears the search. The selection does
	/// not move; Rtext_editor_find_next goes to a match.
	void set_search(const char* query, Ruint flags) const { Rtext_editor_set_search(id_, query, flags); }

	/// Returns: The text searched for, "" when there is none.
	const char* get_search() const { return Rtext_editor_get_search(id_); }

	/// Returns: The RSearchFlags of the search.
	Ruint get_search_flags() const { return Rtext_editor_get_search_flags(id_); }

	/// Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing.
	const char* get_search_error() const { return Rtext_editor_get_search_error(id_); }

	/// Selects the next match after the selection (or the cursor),
	/// going on from the start of the text after its end, and scrolls to it.
	/// Returns R_FALSE when the text has no match.
	int find_next() const { return Rtext_editor_find_next(id_); }

	/// The same, toward the start: the match before the selection, from the end of the text after its start.
	int find_previous() const { return Rtext_editor_find_previous(id_); }

	/// Returns: The number of matches in the whole text. Counted once per change of the text or of the search.
	int get_match_count() const { return Rtext_editor_get_match_count(id_); }

	/// Returns: The index of the selected match (0 for the first in the text), -1 when the selection is not a match.
	int get_match_index() const { return Rtext_editor_get_match_index(id_); }

	/// Where a match is: its line and the columns of its first byte and
	/// of the byte after it. Returns R_FALSE when `index` is out of range.
	int get_match(int index, int* line, int* from_column, int* to_column) const { return Rtext_editor_get_match(id_, index, line, from_column, to_column); }

	/// Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range.
	int select_match(int index) const { return Rtext_editor_select_match(id_, index); }

	/// Replaces the selected match by `replacement` (where $1 is a
	/// group of a regular expression: R_SEARCH_REGEX), as one step of the
	/// history, then selects the next match. When the selection is not a
	/// match, only selects the next one (the user sees what will be replaced).
	/// Returns R_TRUE when something was replaced. As with
	/// Rtext_editor_insert_text, the changed callback is called.
	int replace(const char* replacement) const { return Rtext_editor_replace(id_, replacement); }

	/// Replaces every match by `replacement`, as a single step of the
	/// history (one undo puts them all back). Returns the number of matches
	/// replaced.
	int replace_all(const char* replacement) const { return Rtext_editor_replace_all(id_, replacement); }

	/// Opens the find bar of the editor (Ctrl+F), with the row to
	/// replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
	/// Text selected on one line becomes the text searched for.
	/// Its texts are English unless the locale has the keys Raven.Find,
	/// Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
	/// ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
	/// Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
	/// Raven.FindToggleReplace.
	void show_find(int replace) const { Rtext_editor_show_find(id_, replace); }

	/// Closes the find bar; the matches are no longer shown, F3 still goes to the next one.
	void hide_find() const { Rtext_editor_hide_find(id_); }

	int is_find_shown() const { return Rtext_editor_is_find_shown(id_); }

	/// R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
	/// Cmd+G), which then go to the shortcuts of the window: for an
	/// application with its own search, built on Rtext_editor_set_search. On
	/// by default. XML: FindBar="false".
	void set_find_bar(int enabled) const { Rtext_editor_set_find_bar(id_, enabled); }

	void set_changed_callback(RTextEditorChangedCallback callback, void* user_data) const { Rtext_editor_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid)> callback) const {
		Rtext_editor_set_changed_callback(id_, [](Rid editor, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(editor); }, detail::keep(id_, 32, std::move(callback)));
	}
};

class HeaderBar : public Widget {
public:
	using Widget::Widget;
	constexpr HeaderBar() noexcept = default;
	/// The same widget, seen as a HeaderBar: nothing is checked.
	constexpr explicit HeaderBar(const Handle& other) noexcept : Widget(other.id()) {}

	/// title Text shown in the bar; NULL shows the title of the window.
	static HeaderBar create(const char* title) { return HeaderBar(Rheader_bar_create(title)); }

	/// title NULL shows the title of the window.
	void set_title(const char* title) const { Rheader_bar_set_title(id_, title); }

	/// buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a resizable window.
	void set_buttons(Ruint buttons) const { Rheader_bar_set_buttons(id_, buttons); }

	/// side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows.
	/// R_HALIGN_LEFT: three round colored buttons, as on macOS. Until it is
	/// set, the side is the one of the system the program runs on (left on
	/// macOS, right elsewhere), whatever the look.
	void set_button_side(RHAlign side) const { Rheader_bar_set_button_side(id_, side); }

	/// align R_HALIGN_CENTER (default) or R_HALIGN_LEFT.
	void set_title_align(RHAlign align) const { Rheader_bar_set_title_align(id_, align); }

	/// R_TRUE: the title sits in a dark tab hanging from the top edge of
	/// the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
	void set_title_notch(int notch) const { Rheader_bar_set_title_notch(id_, notch); }

	/// R_FALSE removes the background of the bar: for a header that
	/// floats above the content (in an Overlay) or sits inside a glass panel.
	void set_background(int enabled) const { Rheader_bar_set_background(id_, enabled); }
};

class DockArea : public Widget {
public:
	using Widget::Widget;
	constexpr DockArea() noexcept = default;
	/// The same widget, seen as a DockArea: nothing is checked.
	constexpr explicit DockArea(const Handle& other) noexcept : Widget(other.id()) {}

	static DockArea create() { return DockArea(Rdock_area_create()); }

	/// Adds a panel. The dock area takes ownership of the widget.
	/// title    Text of its tab.
	/// side     Where it goes.
	/// relative A panel of the area to split or to share tabs with, or
	///                 R_INVALID_ID for the whole area (with R_DOCK_TAB: the
	///                 first group of tabs).
	/// size     Part of the split space given to the new panel, 0..1
	///                 (0 = a half, or a quarter along the whole area).
	void add_panel(Rid panel, const char* title, RDockSide side, Rid relative, float size) const { Rdock_area_add_panel(id_, panel, title, side, relative, size); }

	/// Moves a panel of the area somewhere else in it.
	void move_panel(Rid panel, RDockSide side, Rid relative, float size) const { Rdock_area_move_panel(id_, panel, side, relative, size); }

	/// Removes a panel and deletes it.
	void close_panel(Rid panel) const { Rdock_area_close_panel(id_, panel); }

	void set_panel_title(Rid panel, const char* title) const { Rdock_area_set_panel_title(id_, panel, title); }

	/// Icon drawn before the title of the tab of a panel (and on the chip while it is dragged).
	/// texture Texture of the icon, R_INVALID_ID removes it.
	/// u0,v0,u1,v1 Region of the texture (0, 0, 1, 1 : all of it).
	/// tint    R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
	void set_panel_icon(Rid panel, Rid texture, float u0, float v0, float u1, float v1, int tint) const { Rdock_area_set_panel_icon(id_, panel, texture, u0, v0, u1, v1, tint); }

	/// R_FALSE removes the close button of the tab of a panel. Panels can be closed by default.
	void set_panel_closable(Rid panel, int closable) const { Rdock_area_set_panel_closable(id_, panel, closable); }

	/// Takes a panel out of the arrangement without deleting it (a
	/// window of an application closed from its menu). Its tab disappears
	/// and its neighbours take its place; the area remembers where it was.
	void hide_panel(Rid panel) const { Rdock_area_hide_panel(id_, panel); }

	/// Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden).
	void open_panel(Rid panel) const { Rdock_area_open_panel(id_, panel); }

	/// Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab.
	int is_panel_open(Rid panel) const { return Rdock_area_is_panel_open(id_, panel); }

	/// R_TRUE: the close button of a tab hides its panel
	/// (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
	/// The close callback is asked first either way.
	void set_close_hides(int hides) const { Rdock_area_set_close_hides(id_, hides); }

	/// Brings the tab of a panel to the front.
	void show_panel(Rid panel) const { Rdock_area_show_panel(id_, panel); }

	/// Returns: R_TRUE when the panel is the one shown in its group of tabs.
	int is_panel_shown(Rid panel) const { return Rdock_area_is_panel_shown(id_, panel); }

	/// R_FALSE stops the user from moving the panels (the borders can still be dragged).
	void set_movable(int movable) const { Rdock_area_set_movable(id_, movable); }

	/// Describes how the panels are arranged, as a short text to keep
	/// in a settings file. Panels are named by their widget name
	/// (Rwidget_set_name): unnamed panels are not part of the description.
	/// Returns: A string valid until the next call.
	const char* save_layout() const { return Rdock_area_save_layout(id_); }

	/// Arranges the panels as a saved description says. Panels of the
	/// area that the description does not name keep a place; names it has
	/// that match no panel are ignored in legacy descriptions. Versioned
	/// descriptions with floating cards reject unknown or duplicate names.
	/// Returns: R_FALSE when the text is not a layout (nothing is changed).
	int load_layout(const char* layout) const { return Rdock_area_load_layout(id_, layout); }

	void set_close_callback(RDockCloseCallback callback, void* user_data) const { Rdock_area_set_close_callback(id_, callback, user_data); }
	void set_close_callback(std::function<int(Rid, Rid)> callback) const {
		Rdock_area_set_close_callback(id_, [](Rid area, Rid panel, void* kept_) -> int { return (*static_cast<std::function<int(Rid, Rid)>*>(kept_))(area, panel); }, detail::keep(id_, 33, std::move(callback)));
	}

	/// Tearing: a tab dragged out of the area takes its panel to a
	/// window of its own (a floating area of the same family), and a tab
	/// dragged from such a window over the area docks it back where it is
	/// dropped. A double click on the tab of a floating window, or closing
	/// that window, puts its panels back where they were. Dragging the only
	/// tab of a floating window moves the window. R_TRUE by default; XML:
	/// Tearable="false". The functions of this area that take a panel also
	/// work on its panels that are in floating windows.
	void set_tearable(int tearable) const { Rdock_area_set_tearable(id_, tearable); }

	int is_tearable() const { return Rdock_area_is_tearable(id_); }

	/// Default for future floats/tears; existing floating panels keep their mode.
	void set_float_mode(RDockFloatMode mode) const { Rdock_area_set_float_mode(id_, mode); }

	/// How the windows of torn-off panels are made (native windows,
	/// R_DOCK_FLOAT_WINDOW; in-window cards are not windows).
	/// flags    RWindowFlags they are created with: R_WINDOW_NO_RESIZE,
	///                 R_WINDOW_BORDERLESS, R_WINDOW_CUSTOM_HEADER and
	///                 R_WINDOW_TRANSPARENT (the others are ignored).
	///                 R_WINDOW_DEFAULT by default.
	/// callback May be NULL: the floating area is the whole window.
	/// Dragging the only tab of such a window still moves it, and closing
	/// it (its header bar's close button too) docks its panels back.
	void set_float_window(Ruint flags, RDockFloatWindowCallback callback, void* user_data) const { Rdock_area_set_float_window(id_, flags, callback, user_data); }
	void set_float_window(Ruint flags, std::function<Rid(Rid, Rid, Rid, Rid)> callback) const {
		Rdock_area_set_float_window(id_, flags, [](Rid area, Rid panel, Rid window, Rid floating_area, void* kept_) -> Rid { return (*static_cast<std::function<Rid(Rid, Rid, Rid, Rid)>*>(kept_))(area, panel, window, floating_area); }, detail::keep(id_, 34, std::move(callback)));
	}

	/// Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y. Returns its containing window.
	Rid float_panel(Rid panel, int x, int y) const { return Rdock_area_float_panel(id_, panel, x, y); }

	/// A floating panel goes back where it was in the area.
	void dock_panel(Rid panel) const { Rdock_area_dock_panel(id_, panel); }

	/// The window a floating panel is in, R_INVALID_ID when it is docked in the area.
	Rid get_panel_window(Rid panel) const { return Rdock_area_get_panel_window(id_, panel); }

	void set_changed_callback(RDockChangedCallback callback, void* user_data) const { Rdock_area_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid)> callback) const {
		Rdock_area_set_changed_callback(id_, [](Rid area, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(area); }, detail::keep(id_, 35, std::move(callback)));
	}
};

class Island : public Widget {
public:
	using Widget::Widget;
	constexpr Island() noexcept = default;
	/// The same widget, seen as a Island: nothing is checked.
	constexpr explicit Island(const Handle& other) noexcept : Widget(other.id()) {}

	static Island create() { return Island(Risland_create()); }

	/// Unfolds or folds the island. The changed callback is not called.
	void set_expanded(int expanded) const { Risland_set_expanded(id_, expanded); }

	int is_expanded() const { return Risland_is_expanded(id_); }

	/// Unfolds the island, and folds it back by itself after a while:
	/// to tell something to the user. It stays open while the pointer is on it.
	void expand_for(double seconds) const { Risland_expand_for(id_, seconds); }

	/// R_TRUE (default): the island unfolds under the pointer and folds back when it leaves.
	void set_expand_on_hover(int enabled) const { Risland_set_expand_on_hover(id_, enabled); }

	/// R_TRUE (default): a click on the island unfolds or folds it.
	void set_expand_on_click(int enabled) const { Risland_set_expand_on_click(id_, enabled); }

	/// R_TRUE gives the island square upper corners: a notch that hangs
	/// from the edge it touches, instead of a capsule that floats under it.
	void set_attached(int attached) const { Risland_set_attached(id_, attached); }

	/// R_TRUE: on a screen with a camera housing at its top (the notch
	/// of a MacBook), the island of a window (Rwindow_set_island) lives in the
	/// housing itself, in a window of its own anchored to the screen: it stays
	/// there when the window is moved, and takes the mouse and the keyboard as
	/// usual. Folded, it is the housing grown into two ears: the first Spacer
	/// of its folded content becomes the room of the camera (what is before
	/// it shows on the left, what is after on the right). Unfolded, its
	/// content starts under the camera.
	///
	/// It is in the housing while its window is the last one of the
	/// application the user worked in, is shown, and is on that screen; it
	/// goes back into its window otherwise, and on the window systems and
	/// screens without a housing (where nothing changes). XML: Notch="true".
	void set_notch(int enabled) const { Risland_set_notch(id_, enabled); }

	int get_notch() const { return Risland_get_notch(id_); }

	/// R_TRUE while the island is in the camera housing of the screen.
	int is_in_notch() const { return Risland_is_in_notch(id_); }

	void set_changed_callback(RIslandChangedCallback callback, void* user_data) const { Risland_set_changed_callback(id_, callback, user_data); }
	void set_changed_callback(std::function<void(Rid, int)> callback) const {
		Risland_set_changed_callback(id_, [](Rid island, int expanded, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(island, expanded); }, detail::keep(id_, 36, std::move(callback)));
	}
};

class FileBrowser : public Widget {
public:
	using Widget::Widget;
	constexpr FileBrowser() noexcept = default;
	/// The same widget, seen as a FileBrowser: nothing is checked.
	constexpr explicit FileBrowser(const Handle& other) noexcept : Widget(other.id()) {}

	static FileBrowser create() { return FileBrowser(Rfile_browser_create()); }

	void set_mode(RFileBrowserMode mode) const { Rfile_browser_set_mode(id_, mode); }

	/// Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read.
	int set_directory(const char* path) const { return Rfile_browser_set_directory(id_, path); }

	const char* get_directory() const { return Rfile_browser_get_directory(id_); }

	/// Reads the folder again.
	void refresh() const { Rfile_browser_refresh(id_); }

	/// Kinds of files the user chooses from; the first one is active. The strings are copied.
	void set_filters(const RFileFilter* filters, int count) const { Rfile_browser_set_filters(id_, filters, count); }

	void set_show_hidden(int show) const { Rfile_browser_set_show_hidden(id_, show); }

	/// R_TRUE lets several files be selected (Ctrl and Shift with a click).
	void set_multiple(int multiple) const { Rfile_browser_set_multiple(id_, multiple); }

	/// R_FALSE hides the name field, the filter list and the buttons:
	/// what remains is an explorer to put in a side panel. Shown by default.
	void set_controls_visible(int visible) const { Rfile_browser_set_controls_visible(id_, visible); }

	/// R_FALSE hides the list of places on the left.
	void set_places_visible(int visible) const { Rfile_browser_set_places_visible(id_, visible); }

	/// Name typed in the name field (save mode).
	void set_file_name(const char* name) const { Rfile_browser_set_file_name(id_, name); }

	/// Added to a name typed without extension, in save mode.
	void set_default_extension(const char* extension) const { Rfile_browser_set_default_extension(id_, extension); }

	/// Paths of the selected entries. The strings are valid until the selection or the folder changes.
	int get_selection_count() const { return Rfile_browser_get_selection_count(id_); }

	const char* get_selection(int index) const { return Rfile_browser_get_selection(id_, index); }

	/// Selects an entry of the folder by its name.
	void select(const char* name) const { Rfile_browser_select(id_, name); }

	void set_accepted_callback(RFileBrowserCallback callback, void* user_data) const { Rfile_browser_set_accepted_callback(id_, callback, user_data); }
	void set_accepted_callback(std::function<void(Rid, const char*)> callback) const {
		Rfile_browser_set_accepted_callback(id_, [](Rid browser, const char* path, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(browser, path); }, detail::keep(id_, 37, std::move(callback)));
	}

	/// Called by the Cancel button.
	void set_cancelled_callback(RFileBrowserCallback callback, void* user_data) const { Rfile_browser_set_cancelled_callback(id_, callback, user_data); }
	void set_cancelled_callback(std::function<void(Rid, const char*)> callback) const {
		Rfile_browser_set_cancelled_callback(id_, [](Rid browser, const char* path, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(browser, path); }, detail::keep(id_, 38, std::move(callback)));
	}

	/// Called when the selection changes; `path` is the entry under the cursor, or NULL.
	void set_selection_changed_callback(RFileBrowserCallback callback, void* user_data) const { Rfile_browser_set_selection_changed_callback(id_, callback, user_data); }
	void set_selection_changed_callback(std::function<void(Rid, const char*)> callback) const {
		Rfile_browser_set_selection_changed_callback(id_, [](Rid browser, const char* path, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(browser, path); }, detail::keep(id_, 39, std::move(callback)));
	}
};

class Viewport : public Widget {
public:
	using Widget::Widget;
	constexpr Viewport() noexcept = default;
	/// The same widget, seen as a Viewport: nothing is checked.
	constexpr explicit Viewport(const Handle& other) noexcept : Widget(other.id()) {}

	static Viewport create() { return Viewport(Rwidget_create(R_WIDGET_VIEWPORT)); }

	/// Shows a texture. R_INVALID_ID shows nothing.
	void set_texture(Rid texture) const { Rviewport_set_texture(id_, texture); }

	/// How the texture is fitted in the widget. Default: R_STRETCH_FILL.
	void set_stretch(RStretch stretch) const { Rviewport_set_stretch(id_, stretch); }

	/// R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up).
	void set_flip_y(int flip) const { Rviewport_set_flip_y(id_, flip); }

	void set_draw_callback(RViewportDrawCallback callback, void* user_data) const { Rviewport_set_draw_callback(id_, callback, user_data); }
	void set_draw_callback(std::function<void(const RViewportDrawInfo*)> callback) const {
		Rviewport_set_draw_callback(id_, [](const RViewportDrawInfo* info, void* kept_) -> void { return (*static_cast<std::function<void(const RViewportDrawInfo*)>*>(kept_))(info); }, detail::keep(id_, 40, std::move(callback)));
	}

	/// Creates (or destroys) the native child window of the viewport.
	/// The viewport must already be in a window.
	/// Returns: R_TRUE on success.
	int set_native(int enabled) const { return Rviewport_set_native(id_, enabled); }

	/// Fills `native` with the handles of the child window.
	int get_native_handle(RNativeWindow* native) const { return Rviewport_get_native_handle(id_, native); }

	/// Size of the viewport in pixels after the last layout.
	void get_pixel_size(int* width, int* height) const { Rviewport_get_pixel_size(id_, width, height); }

	void set_resize_callback(RViewportResizeCallback callback, void* user_data) const { Rviewport_set_resize_callback(id_, callback, user_data); }
	void set_resize_callback(std::function<void(Rid, int, int)> callback) const {
		Rviewport_set_resize_callback(id_, [](Rid viewport, int width, int height, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int)>*>(kept_))(viewport, width, height); }, detail::keep(id_, 41, std::move(callback)));
	}

	/// R_TRUE redraws the window every frame while the viewport is
	/// visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
	void set_realtime(int realtime) const { Rviewport_set_realtime(id_, realtime); }
};

class Custom : public Widget {
public:
	using Widget::Widget;
	constexpr Custom() noexcept = default;
	/// The same widget, seen as a Custom: nothing is checked.
	constexpr explicit Custom(const Handle& other) noexcept : Widget(other.id()) {}

	static Custom create() { return Custom(Rwidget_create(R_WIDGET_CUSTOM)); }

	void set_paint_callback(RPaintCallback callback, void* user_data) const { Rcustom_set_paint_callback(id_, callback, user_data); }
	void set_paint_callback(std::function<void(Rid, RPainter*, float, float)> callback) const {
		Rcustom_set_paint_callback(id_, [](Rid widget, RPainter* painter, float width, float height, void* kept_) -> void { return (*static_cast<std::function<void(Rid, RPainter*, float, float)>*>(kept_))(widget, painter, width, height); }, detail::keep(id_, 42, std::move(callback)));
	}

	/// Reports the desired size of the widget. Without it the widget asks for 0 x 0.
	void set_measure_callback(RMeasureCallback callback, void* user_data) const { Rcustom_set_measure_callback(id_, callback, user_data); }
	void set_measure_callback(std::function<void(Rid, float*, float*)> callback) const {
		Rcustom_set_measure_callback(id_, [](Rid widget, float* width, float* height, void* kept_) -> void { return (*static_cast<std::function<void(Rid, float*, float*)>*>(kept_))(widget, width, height); }, detail::keep(id_, 43, std::move(callback)));
	}
};

class Window : public Handle {
public:
	using Handle::Handle;
	constexpr Window() noexcept = default;

	void get_frame_stats(RFrameStats* stats) const { Rwindow_get_frame_stats(id_, stats); }

	/// Opens a top-level window.
	/// width,height Client size in logical units.
	/// flags        Bitmask of RWindowFlags.
	static Window create(const char* title, int width, int height, Ruint flags) { return Window(Rwindow_create(title, width, height, flags)); }

	/// Closes a window and deletes its content widgets.
	void destroy() const { Rwindow_destroy(id_); }

	int is_valid() const { return Rwindow_is_valid(id_); }

	/// Number of windows of the application: every window made with
	/// Rwindow_create or from XML that is not destroyed yet, the hidden ones,
	/// the splash screen, owned windows (Rwindow_set_owner), the floating
	/// windows of dock areas and a window Raven opened to show a dialog
	/// included. The window of an inspector (Rwindow_get_inspector) and the
	/// one that shows an island in the camera housing are not counted: they
	/// belong to their window. A window is no longer counted from the moment
	/// it starts to be destroyed (Rwindow_destroy, closed, or with its
	/// owner). Menus, lists and popups are inside their window
	/// (Rwindow_get_popup_count).
	static int get_count() { return Rwindow_get_count(); }

	/// Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the
	/// order they were created; R_INVALID_ID out of range. Destroying a window
	/// moves the ones after it down, and takes the windows it owns with it:
	/// to destroy several, read the handles first, then destroy the ones that
	/// are still valid (Rwindow_is_valid).
	static Window get_at(int index) { return Window(Rwindow_get_at(index)); }

	/// Sets the root widget of the window. The window takes ownership of
	/// the widget; the previous content is deleted.
	void set_content(Rid widget) const { Rwindow_set_content(id_, widget); }

	Rid get_content() const { return Rwindow_get_content(id_); }

	void set_title(const char* title) const { Rwindow_set_title(id_, title); }

	const char* get_title() const { return Rwindow_get_title(id_); }

	void set_size(int width, int height) const { Rwindow_set_size(id_, width, height); }

	void get_size(int* width, int* height) const { Rwindow_get_size(id_, width, height); }

	/// The part of the window the system covers (status bar, notch,
	/// home indicator, navigation bar), in logical units. The content of the
	/// window is laid out inside it already. All 0 on desktop.
	void get_safe_area(RInsets* insets) const { Rwindow_get_safe_area(id_, insets); }

	/// The part of the window the on-screen keyboard covers (only
	/// `bottom` is set), in logical units; 0 when it is hidden or there is
	/// none (desktop). The content is laid out above it already, and the
	/// field that has the focus is scrolled into view above it, by the
	/// ScrollBoxes that hold it, when the keyboard comes or changes height,
	/// when the window turns, and when another field takes the focus.
	void get_keyboard_area(RInsets* insets) const { Rwindow_get_keyboard_area(id_, insets); }

	/// Called when the on-screen keyboard appears, changes height or goes away (mobile). NULL removes it.
	void set_keyboard_callback(RKeyboardCallback callback, void* user_data) const { Rwindow_set_keyboard_callback(id_, callback, user_data); }
	void set_keyboard_callback(std::function<void(Rid, int, float)> callback) const {
		Rwindow_set_keyboard_callback(id_, [](Rid window, int visible, float height, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, float)>*>(kept_))(window, visible, height); }, detail::keep(id_, 44, std::move(callback)));
	}

	/// No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away.
	void clear_focus() const { Rwindow_clear_focus(id_); }

	void set_back_callback(RBackCallback callback, void* user_data) const { Rwindow_set_back_callback(id_, callback, user_data); }
	void set_back_callback(std::function<int(Rid)> callback) const {
		Rwindow_set_back_callback(id_, [](Rid window, void* kept_) -> int { return (*static_cast<std::function<int(Rid)>*>(kept_))(window); }, detail::keep(id_, 45, std::move(callback)));
	}

	/// R_TRUE while the application has somewhere to go back to (a page
	/// under the one shown). Android 13 and later ask for Back only while the
	/// window wants it (predictive back): at the root page the system handles
	/// Back itself and animates back to the home screen. Default R_FALSE.
	void set_back_enabled(int enabled) const { Rwindow_set_back_enabled(id_, enabled); }

	/// Returns: R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so.
	int wants_back() const { return Rwindow_wants_back(id_); }

	void set_min_size(int width, int height) const { Rwindow_set_min_size(id_, width, height); }

	void set_position(int x, int y) const { Rwindow_set_position(id_, x, y); }

	void get_position(int* x, int* y) const { Rwindow_get_position(id_, x, y); }

	/// Size of the drawable area in pixels.
	void get_framebuffer_size(int* width, int* height) const { Rwindow_get_framebuffer_size(id_, width, height); }

	/// Returns: Pixels per logical unit (monitor scale x global UI scale).
	float get_scale() const { return Rwindow_get_scale(id_); }

	void show() const { Rwindow_show(id_); }

	void hide() const { Rwindow_hide(id_); }

	/// Shows the window in front of the others with the keyboard, and
	/// makes the application the active one. Rwindow_show alone does not take
	/// the keyboard from another application (a prompt that appears while the
	/// user types elsewhere); this is for a window the user just asked for (a
	/// card opened from a tray icon). Where the system has no such request,
	/// the same as Rwindow_show.
	void focus() const { Rwindow_focus(id_); }

	void maximize() const { Rwindow_maximize(id_); }

	void minimize() const { Rwindow_minimize(id_); }

	void restore() const { Rwindow_restore(id_); }

	int is_maximized() const { return Rwindow_is_maximized(id_); }

	int is_minimized() const { return Rwindow_is_minimized(id_); }

	/// Returns: R_TRUE while the window is the one the user is working in.
	int is_active() const { return Rwindow_is_active(id_); }

	/// Asks to close the window, as the close button of its title bar
	/// does: the close callback is asked first and may refuse.
	void close() const { Rwindow_close(id_); }

	/// Custom headers. Call these from a mouse-down handler, while the left
	/// button is held: the window follows the pointer until the button is
	/// released (the widget does not receive the release). A
	/// R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
	/// it by themselves.
	void begin_move() const { Rwindow_begin_move(id_); }

	void begin_resize(RWindowEdge edge) const { Rwindow_begin_resize(id_, edge); }

	/// Icon of the window (title bar, task bar), from tightly packed
	/// RGBA8 pixels; NULL goes back to the default: on Windows the first icon
	/// of the executable, when it has one. Windows and X11.
	void set_icon(const uint8_t* rgba, int width, int height) const { Rwindow_set_icon(id_, rgba, width, height); }

	void set_clear_color(float r, float g, float b, float a) const { Rwindow_set_clear_color(id_, r, g, b, a); }

	/// Image drawn behind the content, scaled to cover the window:
	/// what the glass of a glass theme looks through. R_INVALID_ID removes it.
	void set_background(Rid texture) const { Rwindow_set_background(id_, texture); }

	/// Chooses what shows behind a window created with
	/// R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
	/// R_BACKDROP_NONE the window is not cleared with its color and the
	/// wallpaper of the theme is not drawn: only what the widgets draw hides
	/// the screen. In XML: <Window Backdrop="Blur">.
	/// Returns: R_TRUE when the window system does it; R_FALSE (the window
	/// then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
	int set_backdrop(RBackdrop backdrop) const { return Rwindow_set_backdrop(id_, backdrop); }

	RBackdrop get_backdrop() const { return Rwindow_get_backdrop(id_); }

	/// Gives the window a theme of its own, by name ("Dark",
	/// "WindowsLight", or a theme of Rtheme_load): everything inside it (its
	/// content, its island, its menus, lists and dialogs, its background) is
	/// drawn with that theme, while the other windows keep the one of the
	/// application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
	/// In XML: <Window Theme="...">.
	/// name NULL or "": the theme of the application again.
	/// Returns: R_FALSE, after reporting an error, when no theme has that name.
	int set_theme(const char* name) const { return Rwindow_set_theme(id_, name); }

	/// Returns: Name of the theme the window is drawn with (the one of the application when it has none of its own).
	const char* get_theme() const { return Rwindow_get_theme(id_); }

	/// Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme).
	int has_own_theme() const { return Rwindow_has_own_theme(id_); }

	/// Opacity of the whole window, its frame included, from 0 to 1:
	/// a window that fades, a tool that lets what is under it show.
	/// Returns: R_FALSE when the window system cannot do it.
	int set_opacity(float opacity) const { return Rwindow_set_opacity(id_, opacity); }

	float get_opacity() const { return Rwindow_get_opacity(id_); }

	/// Keeps the window above the other windows (splash screens, tools).
	/// Returns: R_FALSE when the window system cannot do it.
	int set_topmost(int topmost) const { return Rwindow_set_topmost(id_, topmost); }

	/// Gives the window an owner (a tool window or an inspector of the
	/// main window): it stays above its owner, has no button of its own in the
	/// taskbar, is minimized and restored with it (where the window system
	/// does it: Windows, X11), and is destroyed with it (everywhere: Raven
	/// destroys the windows a window owns before the window). R_INVALID_ID
	/// gives the window back its independence.
	/// Returns: R_FALSE when the window system cannot keep the window with its
	/// owner (it is still destroyed with it), or when the owner is not valid
	/// or is owned by the window (nothing is changed then).
	int set_owner(Rid owner) const { return Rwindow_set_owner(id_, owner); }

	/// Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID.
	Rid get_owner() const { return Rwindow_get_owner(id_); }

	/// Picture in picture: the window becomes a small floating window
	/// that stays above the other windows, on every desktop (every space of
	/// macOS, over the applications in full screen too), in a corner of the
	/// work area of its monitor. It loses its title bar where the system
	/// allows: the empty parts of its content move it, its edges resize it,
	/// and its size keeps the proportions it was given. Leaving it gives back
	/// the size, place, frame and state the window had.
	///
	/// Raven does not add a button to leave it: the content shows one, with
	/// the built-in action "window.picture_in_picture" (it goes in and out).
	/// Returns: R_FALSE when the window system cannot keep a window above the
	/// others (Wayland): the window is left as it is.
	int set_picture_in_picture(int enabled) const { return Rwindow_set_picture_in_picture(id_, enabled); }

	int is_picture_in_picture() const { return Rwindow_is_picture_in_picture(id_); }

	/// Size (logical units) and corner of the window in picture in
	/// picture, for the next time it goes in (now, when it is in). 0, 0 (the
	/// default): 320 wide, with the proportions the content has when it goes
	/// in. The proportions of width / height are kept while the user resizes.
	void set_picture_in_picture_layout(int width, int height, RPictureInPictureCorner corner) const { Rwindow_set_picture_in_picture_layout(id_, width, height, corner); }

	/// Centers the window on the work area of its monitor (no task bar).
	void center() const { Rwindow_center(id_); }

	/// Shows (R_TRUE) or hides (R_FALSE) the inspector of the window: a
	/// window beside it that lists its widgets as a tree, says what the
	/// selected one is (type, name, classes, place and size in the window,
	/// desired size, constraints, slot, visibility, state, style, action,
	/// children) and what the last frame cost (layout, paint and render
	/// times, widgets, instances, draw calls). The selected widget is
	/// outlined in the window, with its type and size. "Pick" selects the
	/// next widget clicked in the window (that click goes to the inspector
	/// only). It follows the window as it changes; closing it hides it, and
	/// it goes with the window. Nothing opens it but this function.
	void set_inspector(int shown) const { Rwindow_set_inspector(id_, shown); }

	int is_inspector_shown() const { return Rwindow_is_inspector_shown(id_); }

	/// Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden.
	Rid get_inspector() const { return Rwindow_get_inspector(id_); }

	/// Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML).
	int is_splash_screen() const { return Rwindow_is_splash_screen(id_); }

	/// Asks for a new frame even if no widget changed. Thread-safe.
	void request_redraw() const { Rwindow_request_redraw(id_); }

	/// R_TRUE redraws the window every frame (games, live viewports).
	void set_continuous_redraw(int enabled) const { Rwindow_set_continuous_redraw(id_, enabled); }

	void set_close_callback(RWindowCloseCallback callback, void* user_data) const { Rwindow_set_close_callback(id_, callback, user_data); }
	void set_close_callback(std::function<int(Rid)> callback) const {
		Rwindow_set_close_callback(id_, [](Rid window, void* kept_) -> int { return (*static_cast<std::function<int(Rid)>*>(kept_))(window); }, detail::keep(id_, 46, std::move(callback)));
	}

	void set_resize_callback(RWindowResizeCallback callback, void* user_data) const { Rwindow_set_resize_callback(id_, callback, user_data); }
	void set_resize_callback(std::function<void(Rid, int, int)> callback) const {
		Rwindow_set_resize_callback(id_, [](Rid window, int width, int height, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int)>*>(kept_))(window, width, height); }, detail::keep(id_, 47, std::move(callback)));
	}

	/// Takes what is dropped on the window from other applications,
	/// where no widget takes it (Rwidget_set_drop_callback). NULL removes it.
	void set_drop_callback(RDropCallback callback, void* user_data) const { Rwindow_set_drop_callback(id_, callback, user_data); }
	void set_drop_callback(std::function<int(Rid, const RDropEvent*)> callback) const {
		Rwindow_set_drop_callback(id_, [](Rid target, const RDropEvent* event, void* kept_) -> int { return (*static_cast<std::function<int(Rid, const RDropEvent*)>*>(kept_))(target, event); }, detail::keep(id_, 48, std::move(callback)));
	}

	void set_user_handle(void* handle) const { Rwindow_set_user_handle(id_, handle); }

	void* get_user_handle() const { return Rwindow_get_user_handle(id_); }

	/// Fills `native` with the OS handles of the window.
	int get_native_handle(RNativeWindow* native) const { return Rwindow_get_native_handle(id_, native); }

	/// Reads back the last rendered frame as tightly packed RGBA8 pixels.
	/// Blocks until the frame is rendered. Free the result with Rpixels_free.
	/// The alpha is 255, except for a window that is seen through
	/// (R_WINDOW_TRANSPARENT): its pixels are then premultiplied by their
	/// alpha, as the window system receives them.
	/// Returns: NULL when the backend cannot capture.
	uint8_t* capture(int* width, int* height) const { return Rwindow_capture(id_, width, height); }

	/// Widget that has the keyboard focus in the window, or R_INVALID_ID.
	Rid get_focused_widget() const { return Rwindow_get_focused_widget(id_); }

	/// Deepest widget under the cursor, or R_INVALID_ID.
	Rid get_hovered_widget() const { return Rwindow_get_hovered_widget(id_); }

	void get_mouse_position(float* x, float* y) const { Rwindow_get_mouse_position(id_, x, y); }

	/// Inject input as if it came from the OS. Positions are in logical units.
	/// Useful for automated tests, replays and when Raven is driven by a host
	/// application.
	void inject_mouse_move(float x, float y) const { Rwindow_inject_mouse_move(id_, x, y); }

	void inject_mouse_button(RMouseButton button, int pressed) const { Rwindow_inject_mouse_button(id_, button, pressed); }

	void inject_mouse_wheel(float wheel_x, float wheel_y) const { Rwindow_inject_mouse_wheel(id_, wheel_x, wheel_y); }

	void inject_key(RKey key, int pressed, Ruint modifiers) const { Rwindow_inject_key(id_, key, pressed, modifiers); }

	void inject_text(const char* text) const { Rwindow_inject_text(id_, text); }

	/// The text an input method is composing (preedit: Chinese,
	/// Japanese, Korean, dead keys), as the platforms send it. The focused
	/// TextInput, SpinBox or TextEditor shows it at its caret, underlined, in
	/// place of its selection, but it is not in its text and no changed
	/// callback runs. [selection_start, selection_end) are bytes of `text`:
	/// the part the input method works on (underlined thicker), or the caret
	/// when they are equal; -1 is the end of `text`. NULL or "" ends the
	/// composition without typing anything (cancel). The committed text comes
	/// through Rwindow_inject_text, which ends the composition too, and so
	/// does a change of focus. Ignored when the focus takes no text.
	void inject_composition(const char* text, int selection_start, int selection_end) const { Rwindow_inject_composition(id_, text, selection_start, selection_end); }

	/// A drag from another application moves over the window
	/// (`inside` R_TRUE) or leaves it.
	/// Returns: R_TRUE when a drop at this position would be accepted.
	int inject_drag(float x, float y, int inside) const { return Rwindow_inject_drag(id_, x, y, inside); }

	/// Drops files and / or text at a position. Returns R_TRUE when a target took them.
	int inject_drop(float x, float y, const char*const* paths, int path_count, const char* text) const { return Rwindow_inject_drop(id_, x, y, paths, path_count, text); }

	/// The end of the drag out of the window that the window system
	/// holds (Rdrag_begin_external), as it reports it: `operation` is what the
	/// target did (an RDragOperation). Returns R_FALSE when no such drag is in
	/// progress.
	int inject_drag_end(RDragOperation operation) const { return Rwindow_inject_drag_end(id_, operation); }

	/// Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it.
	int inject_back() const { return Rwindow_inject_back(id_); }

	/// R_TRUE while the key is held down in the window (cleared when the window loses the keyboard).
	int is_key_down(RKey key) const { return Rwindow_is_key_down(id_, key); }

	/// R_TRUE while the mouse button is held down over (or captured by) the window.
	int is_mouse_button_down(RMouseButton button) const { return Rwindow_is_mouse_button_down(id_, button); }

	/// Modifiers (RModifier) of the last input event.
	Ruint get_modifiers() const { return Rwindow_get_modifiers(id_); }

	/// R_TRUE while the pointer is over the client area.
	int is_mouse_inside() const { return Rwindow_is_mouse_inside(id_); }

	/// R_TRUE when the keyboard focus is in a text input, spin box or text editor.
	int wants_text_input() const { return Rwindow_wants_text_input(id_); }

	/// The kind of the focused text input; R_FALSE when there is none.
	int get_text_input_info(RTextInputInfo* info) const { return Rwindow_get_text_input_info(id_, info); }

	/// Its text (UTF-8), valid until it changes; NULL when there is none.
	const char* get_text_input_text() const { return Rwindow_get_text_input_text(id_); }

	/// Its selection: start == end is the caret. R_FALSE when there is none.
	int get_text_input_selection(int* start, int* end) const { return Rwindow_get_text_input_selection(id_, start, end); }

	/// Selects bytes [start, end) of it (end before start puts the caret at end).
	int set_text_input_selection(int start, int end) const { return Rwindow_set_text_input_selection(id_, start, end); }

	/// Replaces bytes [start, end) of it with `text` and puts the caret
	/// after it, as typing would (the changed callback runs; MaxLength
	/// applies). R_FALSE when there is none or it is read-only.
	int replace_text_input(int start, int end, const char* text) const { return Rwindow_replace_text_input(id_, start, end, text); }

	/// The composition of the input method in progress (UTF-8, valid
	/// until it changes) and its selection in bytes; NULL when there is none.
	/// Any output pointer may be NULL.
	const char* get_text_composition(int* selection_start, int* selection_end) const { return Rwindow_get_text_composition(id_, selection_start, selection_end); }

	/// R_TRUE while a menu, list or dialog is open over the window.
	int has_popup() const { return Rwindow_has_popup(id_); }

	/// Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
	/// Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
	/// outputs when there is no visible editable caret, the window is inactive, or focus changed
	/// since painting. Any output pointer may be NULL. While an input method
	/// composes, it is the caret inside the composition: where its candidate
	/// window goes.
	int get_text_input_rect(int* x, int* y, int* width, int* height) const { return Rwindow_get_text_input_rect(id_, x, y, width, height); }

	/// Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top.
	int get_popup_count() const { return Rwindow_get_popup_count(id_); }

	/// Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range.
	Rid get_popup(int index) const { return Rwindow_get_popup(id_, index); }

	/// R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE.
	void set_tab_navigation(int enabled) const { Rwindow_set_tab_navigation(id_, enabled); }

	void set_event_hook(RWindowEventHook hook, void* user_data) const { Rwindow_set_event_hook(id_, hook, user_data); }
	void set_event_hook(std::function<int(Rid, const REvent*)> hook) const {
		Rwindow_set_event_hook(id_, [](Rid window, const REvent* event, void* kept_) -> int { return (*static_cast<std::function<int(Rid, const REvent*)>*>(kept_))(window, event); }, detail::keep(id_, 49, std::move(hook)));
	}

	void register_shortcut(RKey key, Ruint modifiers, const char* action) const { Rwindow_register_shortcut(id_, key, modifiers, action); }

	void unregister_shortcut(RKey key, Ruint modifiers) const { Rwindow_unregister_shortcut(id_, key, modifiers); }

	/// Remembers the window under `key` (several windows take
	/// different keys): what was saved under that key is put back now, the
	/// size and place at once and the state of the widgets at the next
	/// layout, then the window is saved as it changes. NULL stops remembering
	/// it (what was saved stays). To see no jump from the default size,
	/// create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
	/// (XML does that for Remember="key").
	void set_remember(const char* key) const { Rwindow_set_remember(id_, key); }

	/// Returns: The key given to Rwindow_set_remember, or NULL.
	const char* get_remember() const { return Rwindow_get_remember(id_); }

	/// Saves the window and its widgets now and writes the file.
	/// Returns: R_FALSE when the window is not remembered or the file cannot be written.
	int save_state() const { return Rwindow_save_state(id_); }

	/// Puts back what was saved for the window now (its widgets
	/// included): after the application has built content that was not there
	/// at Rwindow_set_remember. Returns: R_FALSE when nothing was saved for it.
	int restore_state() const { return Rwindow_restore_state(id_); }

	/// Settings of one window; NULL: it follows Rtouch_set_settings again.
	void set_touch_settings(const RTouchSettings* settings) const { Rwindow_set_touch_settings(id_, settings); }

	/// The settings the window follows (its own, or those of the application).
	void get_touch_settings(RTouchSettings* settings) const { Rwindow_get_touch_settings(id_, settings); }

	/// Fingers on the window now.
	int get_touch_count() const { return Rwindow_get_touch_count(id_); }

	/// R_TRUE while a pen is near the screen over the window.
	int is_pen_in_range() const { return Rwindow_is_pen_in_range(id_); }

	/// R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger).
	int is_touch_active() const { return Rwindow_is_touch_active(id_); }

	/// A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`.
	void inject_touch(int id, RTouchPhase phase, float x, float y) const { Rwindow_inject_touch(id_, id, phase, x, y); }

	/// A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton.
	void inject_pen(RPenPhase phase, float x, float y, float pressure, float tilt_x, float tilt_y, Ruint buttons, int eraser) const { Rwindow_inject_pen(id_, phase, x, y, pressure, tilt_x, tilt_y, buttons, eraser); }

	/// A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
	/// R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
	/// and `rotation_delta` (degrees, clockwise) what changed since the previous
	/// event, `pan_x`, `pan_y` how far the fingers moved since then.
	void inject_trackpad_gesture(RGestureKind kind, RGesturePhase phase, float x, float y, float scale_delta, float rotation_delta, float pan_x, float pan_y, int fingers) const { Rwindow_inject_trackpad_gesture(id_, kind, phase, x, y, scale_delta, rotation_delta, pan_x, pan_y, fingers); }

	/// Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
	/// (logical units), the content following them. Sent as a precise wheel
	/// (REvent::wheel_precise) at the pointer.
	void inject_trackpad_scroll(float dx, float dy) const { Rwindow_inject_trackpad_scroll(id_, dx, dy); }

	/// The fingers that scrolled left the trackpad, on a system that
	/// leaves the inertia to the application (Wayland): flicked content keeps
	/// going (Touch.Inertia).
	void inject_trackpad_scroll_end() const { Rwindow_inject_trackpad_scroll_end(id_); }

	/// Advances the inertia of flicked content by `seconds` at once,
	/// and fires a long press that is due, without waiting (tests).
	void advance_touch(double seconds) const { Rwindow_advance_touch(id_, seconds); }

	/// Closes every open menu and popup of the window.
	void close_popups() const { Rwindow_close_popups(id_); }

	/// Shows a widget (usually an island) floating at the top of a
	/// window, in the middle, above its content. The window takes ownership;
	/// the previous one is deleted. R_INVALID_ID removes it. The padding of
	/// its slot (Rslot_set_padding) is its distance from the top edge.
	void set_island(Rid widget) const { Rwindow_set_island(id_, widget); }

	Rid get_island() const { return Rwindow_get_island(id_); }

	/// A progress bar on the icon of the application: on the button of
	/// the window in the taskbar (Windows), on the icon in the Dock (macOS),
	/// on the launcher (Linux). There is one icon for the whole application in
	/// the Dock and the launchers: the last window that set it is shown.
	/// value From 0 to 1 (not used by NONE and INDETERMINATE).
	/// Returns: R_FALSE where the system shows no progress.
	int set_taskbar_progress(RTaskbarProgress state, float value) const { return Rwindow_set_taskbar_progress(id_, state, value); }

	/// Asks the user to look at the window when it is not the active
	/// one: its taskbar button flashes (Windows), the icon bounces in the
	/// Dock (macOS), the window is marked urgent (X11, the launchers of
	/// Linux). `critical`: until the user comes to the window; otherwise a few
	/// times. Nothing happens when the window is already the active one.
	int request_attention(int critical) const { return Rwindow_request_attention(id_, critical); }

	/// Returns: R_TRUE while a dialog is shown in the window.
	int has_dialog() const { return Rwindow_has_dialog(id_); }

	/// Creates a window from a document whose root element is <Window>.
	/// xml  UTF-8 text. It does not need to be null-terminated.
	/// size Size of the text in bytes.
	/// Returns: The window, or R_INVALID_ID. Parse errors are reported with
	///         their line and column through the error callback (R_ERROR_XML).
	static Window create_from_xml(const char* xml, size_t size) { return Window(Rwindow_create_from_xml(xml, size)); }

	static Window create_from_xml_file(const char* path) { return Window(Rwindow_create_from_xml_file(path)); }
};

class TreeItem : public Handle {
public:
	using Handle::Handle;
	constexpr TreeItem() noexcept = default;

	/// Deletes an item and its descendants.
	void destroy() const { Rtree_item_destroy(id_); }

	int is_valid() const { return Rtree_item_is_valid(id_); }

	void set_text(const char* text) const { Rtree_item_set_text(id_, text); }

	const char* get_text() const { return Rtree_item_get_text(id_); }

	void set_expanded(int expanded) const { Rtree_item_set_expanded(id_, expanded); }

	int is_expanded() const { return Rtree_item_is_expanded(id_); }

	void set_user_handle(void* handle) const { Rtree_item_set_user_handle(id_, handle); }

	void* get_user_handle() const { return Rtree_item_get_user_handle(id_); }

	/// Returns: The parent item, or R_INVALID_ID for a top-level item.
	Rid get_parent() const { return Rtree_item_get_parent(id_); }

	int get_child_count() const { return Rtree_item_get_child_count(id_); }

	Rid get_child(int index) const { return Rtree_item_get_child(id_, index); }

	/// Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
	/// An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
	void set_icon(Rid texture, float u0, float v0, float u1, float v1) const { Rtree_item_set_icon(id_, texture, u0, v0, u1, v1); }

	/// Color of the text of the item; alpha 0 goes back to the theme.
	void set_text_color(float r, float g, float b, float a) const { Rtree_item_set_text_color(id_, r, g, b, a); }

	void set_selected(int selected) const { Rtree_item_set_selected(id_, selected); }

	int is_selected() const { return Rtree_item_is_selected(id_); }
};

class Font : public Handle {
public:
	using Handle::Handle;
	constexpr Font() noexcept = default;

	/// Creates a font from the content of a .ttf / .otf file.
	/// The buffer is copied. Glyphs are rasterized on demand, at the exact
	/// pixel size needed by each window scale, into a shared atlas.
	/// Returns: R_INVALID_ID on failure.
	static Font create(const char* data, size_t data_size) { return Font(Rfont_create(data, data_size)); }

	static Font create_from_file(const char* path) { return Font(Rfont_create_from_file(path)); }

	void destroy() const { Rfont_destroy(id_); }

	int is_valid() const { return Rfont_is_valid(id_); }

	/// Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A).
	static Font get_default() { return Font(Rfont_get_default()); }

	/// Returns: The fixed-width font embedded in the library (Roboto Mono, same
	/// characters), used by default by the text editors. In XML: Font="monospace".
	static Font get_monospace() { return Font(Rfont_get_monospace()); }

	/// Font used for the characters missing from `font` (symbols, icons,
	/// other scripts). Fallbacks can be chained.
	void set_fallback(Rid fallback) const { Rfont_set_fallback(id_, fallback); }

	/// Gives a font the font to use for one of its styles: the bold
	/// file of the same family, its italic file. Formatted text (Markdown
	/// labels, the Markdown of the text editor) uses them.
	///
	/// A font that was given none still has the three styles: Raven draws
	/// its glyphs thicker for bold and slanted for italic, keeping their
	/// advances, so that text does not move when its style changes.
	/// variant R_INVALID_ID goes back to the style Raven derives.
	void set_variant(RFontStyle style, Rid variant) const { Rfont_set_variant(id_, style, variant); }

	/// Returns: The font drawn for a style of `font`: the one given with
	/// Rfont_set_variant, else the one Raven derives from it (made on first
	/// use; it lives as long as `font` and cannot be deleted by itself).
	/// Usable wherever a font is: Rlabel_set_font, Rdraw_text...
	Rid get_variant(RFontStyle style) const { return Rfont_get_variant(id_, style); }

	/// Measures a UTF-8 string, in logical units, at scale 1.
	/// font R_INVALID_ID uses the theme font.
	/// size Font size; 0 uses R_METRIC_FONT_SIZE.
	void measure_text(float size, const char* text, float* width, float* height) const { Rfont_measure_text(id_, size, text, width, height); }
};

class Texture : public Handle {
public:
	using Handle::Handle;
	constexpr Texture() noexcept = default;

	/// Creates a texture from the content of an image file (PNG, JPEG,
	/// BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
	/// animated GIF or APNG keeps its frames: an Image showing it plays them.
	/// Returns: R_INVALID_ID on failure.
	static Texture create(const char* data, size_t data_size) { return Texture(Rtexture_create(data, data_size)); }

	/// Same as Rtexture_create, decoded on a worker thread. The handle
	/// is usable at once; widgets showing it draw nothing until it is ready.
	/// The buffer is copied.
	static Texture create_async(const char* data, size_t data_size) { return Texture(Rtexture_create_async(data, data_size)); }

	/// Draws an SVG image (an icon) into a texture, at `scale` pixels per
	/// unit of the SVG. The widgets show it at the size the SVG gives, whatever
	/// the scale (Rtexture_get_density).
	///
	/// 0 or less: at the size it is shown. It is first drawn at a scale of 2;
	/// once painted, it is drawn again (on a worker thread) with as many pixels
	/// as the screen shows it with: the scale of the monitor of the window, an
	/// Image that stretches it, a zoom. It follows when the window moves to a
	/// screen of another density or the image grows, and comes down when it is
	/// shown much smaller (sides of at most 4096 pixels). Its width and height
	/// in pixels (Rtexture_get_size) change then; its size in logical units
	/// does not. Rtexture_create, Rtexture_create_from_file and the asynchronous
	/// ones read SVG files this way. Paths, fills, strokes and gradients are
	/// drawn; text, filters and masks are not.
	///
	/// currentColor: an SVG painted only in currentColor (fill="currentColor",
	/// stroke="currentColor") is drawn in white, keeping its shape and its
	/// opacity, and the widgets that show it (Image, the icons of menu items,
	/// tabs, tree items, dock panels, tiles, nodes) tint it with the color of
	/// their text at draw time: it follows the theme, hover, pressed and
	/// disabled without being drawn again. Rdraw_image draws it in its tint
	/// color. In an SVG that also uses other colors, currentColor is black.
	/// See Rtexture_uses_current_color.
	static Texture create_from_svg(const char* svg, size_t svg_size, float scale) { return Texture(Rtexture_create_from_svg(svg, svg_size, scale)); }

	/// R_TRUE when the texture is an SVG painted only in currentColor:
	/// white where it is painted, tinted with the color of the text by the
	/// widgets that show it (see Rtexture_create_from_svg).
	int uses_current_color() const { return Rtexture_uses_current_color(id_); }

	/// Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise.
	float get_density() const { return Rtexture_get_density(id_); }

	static Texture create_from_file(const char* path) { return Texture(Rtexture_create_from_file(path)); }

	/// Reads and decodes the file on a worker thread.
	static Texture create_from_file_async(const char* path) { return Texture(Rtexture_create_from_file_async(path)); }

	/// Downloads an http:// or https:// image and decodes it on a worker
	/// thread, as an Image whose Source is a URL does. The handle is usable at
	/// once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
	/// a texture that could not be downloaded is ready with a size of 0, and the
	/// failure is reported as a warning). Desktops download with WinHTTP or
	/// `curl`; iOS and Android through their platform. Android needs the INTERNET
	/// permission in the manifest; iOS refuses http:// unless Info.plist allows
	/// it (App Transport Security). Up to 32 MiB.
	static Texture create_from_url_async(const char* url) { return Texture(Rtexture_create_from_url_async(url)); }

	/// Creates a texture from tightly packed RGBA8 pixels (straight alpha). Its filter is R_FILTER_LINEAR.
	static Texture create_from_pixels(const uint8_t* rgba, int width, int height) { return Texture(Rtexture_create_from_pixels(rgba, width, height)); }

	/// Replaces the pixels of a texture. The size may change. Use it to
	/// show frames produced on the CPU or read back from another renderer.
	void update(const uint8_t* rgba, int width, int height) const { Rtexture_update(id_, rgba, width, height); }

	/// Returns: R_TRUE once an asynchronous texture is decoded (or failed).
	int is_ready() const { return Rtexture_is_ready(id_); }

	/// Blocks until an asynchronous texture is ready.
	void wait() const { Rtexture_wait(id_); }

	void destroy() const { Rtexture_destroy(id_); }

	int is_valid() const { return Rtexture_is_valid(id_); }

	void get_size(int* width, int* height) const { Rtexture_get_size(id_, width, height); }

	/// How the texture is smoothed when it is scaled. The textures made
	/// from image files start with R_FILTER_MIPMAP, the others with
	/// R_FILTER_LINEAR.
	void set_filter(RFilterType filter) const { Rtexture_set_filter(id_, filter); }
};

class Timer : public Handle {
public:
	using Handle::Handle;
	constexpr Timer() noexcept = default;

	/// Calls a function on the UI thread after `interval_seconds`.
	/// repeat R_TRUE to fire repeatedly, R_FALSE to fire once and delete itself.
	static Timer create(double interval_seconds, int repeat, RTimerCallback callback, void* user_data) { return Timer(Rtimer_create(interval_seconds, repeat, callback, user_data)); }
	static Rid create(double interval_seconds, int repeat, std::function<void(Rid)> callback) {
		return Rtimer_create(interval_seconds, repeat, [](Rid timer, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(timer); }, detail::keep(0, 50, std::move(callback)));
	}

	void destroy() const { Rtimer_destroy(id_); }

	int is_valid() const { return Rtimer_is_valid(id_); }
};

class XmlDocument : public Handle {
public:
	using Handle::Handle;
	constexpr XmlDocument() noexcept = default;

	/// A new document with one element.
	static XmlDocument create(const char* root_tag) { return XmlDocument(Rxml_document_create(root_tag)); }

	/// Reads a text into a document. Comments are kept.
	/// error When not NULL, a mistake in the text is described there
	/// and nothing is reported; when NULL it goes to the error callback.
	/// Returns: The document, or R_INVALID_ID.
	static XmlDocument parse(const char* xml, size_t size, RXmlError* error) { return XmlDocument(Rxml_document_parse(xml, size, error)); }

	/// Reads a file. The paths written in it are relative to its folder.
	static XmlDocument load(const char* path) { return XmlDocument(Rxml_document_load(path)); }

	/// Releases a document and its nodes. What was built from it lives on.
	void destroy() const { Rxml_document_destroy(id_); }

	int is_valid() const { return Rxml_document_is_valid(id_); }

	Rid get_root() const { return Rxml_document_get_root(id_); }

	/// Writes the document as text, one element per line, indented
	/// with tabs. Rxml_node_get_line then says where each node was written.
	/// Returns: The text, valid until the next call for this document or its destruction.
	const char* to_string() const { return Rxml_document_to_string(id_); }

	int save(const char* path) const { return Rxml_document_save(id_, path); }

	/// Builds the widgets the document describes, as
	/// Rwidget_create_from_xml does. When the root is a <Window>, builds what
	/// the window would show (R_INVALID_ID when it is empty).
	Rid create_widget() const { return Rxml_document_create_widget(id_); }

	/// Builds the window the document describes, as Rwindow_create_from_xml does.
	Rid create_window() const { return Rxml_document_create_window(id_); }
};

class XmlNode : public Handle {
public:
	using Handle::Handle;
	constexpr XmlNode() noexcept = default;

	int is_valid() const { return Rxml_node_is_valid(id_); }

	Rid get_document() const { return Rxml_node_get_document(id_); }

	/// Returns: The tag of an element, "" for a comment.
	const char* get_tag() const { return Rxml_node_get_tag(id_); }

	void set_tag(const char* tag) const { Rxml_node_set_tag(id_, tag); }

	int is_comment() const { return Rxml_node_is_comment(id_); }

	/// The text inside an element (<Label>this</Label>), or the text of a comment.
	const char* get_text() const { return Rxml_node_get_text(id_); }

	void set_text(const char* text) const { Rxml_node_set_text(id_, text); }

	Rid get_parent() const { return Rxml_node_get_parent(id_); }

	int get_child_count() const { return Rxml_node_get_child_count(id_); }

	Rid get_child(int index) const { return Rxml_node_get_child(id_, index); }

	/// Returns: The place of a node among the children of its parent; 0 for the root.
	int get_index() const { return Rxml_node_get_index(id_); }

	/// index Where among the children; -1 for the end.
	/// Returns: The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
	///         deeper than a document can be: 256 levels under the root, as
	///         when a text is read. The same holds for the functions below.
	Rid add_child(const char* tag, int index) const { return Rxml_node_add_child(id_, tag, index); }

	Rid add_comment(const char* text, int index) const { return Rxml_node_add_comment(id_, text, index); }

	/// Reads a piece of XML (one element and what it contains) and
	/// adds it: what a palette, a paste or a template inserts.
	Rid add_xml(const char* xml, size_t size, int index) const { return Rxml_node_add_xml(id_, xml, size, index); }

	/// Removes a node and what it contains. The root stays.
	void remove() const { Rxml_node_remove(id_); }

	/// Moves a node, with what it contains, under another parent of
	/// the same document or elsewhere under its own.
	/// index Where among the children of the new parent, counted once the node has left its place; -1 for the end.
	/// Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
	int move(Rid new_parent, int index) const { return Rxml_node_move(id_, new_parent, index); }

	/// Copies a node and what it contains, right after it. Returns the copy.
	Rid duplicate() const { return Rxml_node_duplicate(id_); }

	/// The node as text. Valid until the next call for this document.
	const char* to_string() const { return Rxml_node_to_string(id_); }

	int get_attribute_count() const { return Rxml_node_get_attribute_count(id_); }

	const char* get_attribute_name(int index) const { return Rxml_node_get_attribute_name(id_, index); }

	const char* get_attribute_value(int index) const { return Rxml_node_get_attribute_value(id_, index); }

	/// Returns: The value of an attribute (names are compared without case), or NULL when the node does not have it.
	const char* get_attribute(const char* name) const { return Rxml_node_get_attribute(id_, name); }

	/// Sets an attribute, added after the others when it is new. A NULL value removes it.
	void set_attribute(const char* name, const char* value) const { Rxml_node_set_attribute(id_, name, value); }

	/// Returns: The line of the node, starting at 1, in the text the document
	/// was read from or last written to; 0 for a node added since.
	int get_line() const { return Rxml_node_get_line(id_); }

	/// Returns: The widget (the window, for a <Window>) the node became the
	/// last time the document was built, or R_INVALID_ID: never built,
	/// destroyed since, or not a widget (an <Item>, a comment). A tag declared
	/// with <Widget> gives the widget it stands for.
	Rid get_widget() const { return Rxml_node_get_widget(id_); }
};

/// What a paint callback draws with.
class Painter {
public:
	constexpr Painter(RPainter* painter) noexcept : painter_(painter) {}
	constexpr operator RPainter*() const noexcept { return painter_; }

	/// Filled rectangle with rounded corners (radius 0 = sharp).
	void rect(float x, float y, float width, float height, float radius, float r, float g, float b, float a) const { Rdraw_rect(painter_, x, y, width, height, radius, r, g, b, a); }

	/// Soft shadow or glow: a rounded rectangle blurred by `blur` logical units.
	/// Offset the rectangle for a drop shadow, or draw it under a shape for a glow.
	/// Nonpositive width, height or blur draws nothing. Uses the same primitive as Border shadows.
	void shadow(float x, float y, float width, float height, float radius, float blur, float r, float g, float b, float a) const { Rdraw_shadow(painter_, x, y, width, height, radius, blur, r, g, b, a); }

	/// Outline of a rounded rectangle, drawn inside its bounds.
	void rect_outline(float x, float y, float width, float height, float radius, float thickness, float r, float g, float b, float a) const { Rdraw_rect_outline(painter_, x, y, width, height, radius, thickness, r, g, b, a); }

	void circle(float center_x, float center_y, float radius, float r, float g, float b, float a) const { Rdraw_circle(painter_, center_x, center_y, radius, r, g, b, a); }

	/// Anti-aliased line with round caps.
	void line(float x0, float y0, float x1, float y1, float thickness, float r, float g, float b, float a) const { Rdraw_line(painter_, x0, y0, x1, y1, thickness, r, g, b, a); }

	/// Anti-aliased cubic Bezier curve from (x0, y0) to (x1, y1), pulled by two control points.
	void curve(float x0, float y0, float cx0, float cy0, float cx1, float cy1, float x1, float y1, float thickness, float r, float g, float b, float a) const { Rdraw_curve(painter_, x0, y0, cx0, cy0, cx1, cy1, x1, y1, thickness, r, g, b, a); }

	void triangle(float x0, float y0, float x1, float y1, float x2, float y2, float r, float g, float b, float a) const { Rdraw_triangle(painter_, x0, y0, x1, y1, x2, y2, r, g, b, a); }

	/// Texture stretched to a rectangle and multiplied by a tint color.
	void image(Rid texture, float x, float y, float width, float height, float r, float g, float b, float a) const { Rdraw_image(painter_, texture, x, y, width, height, r, g, b, a); }

	/// Draws UTF-8 text; (x, y) is the top-left corner of the first line.
	/// font R_INVALID_ID uses the theme font.
	/// size 0 uses R_METRIC_FONT_SIZE.
	void text(Rid font, float size, float x, float y, const char* text, float r, float g, float b, float a) const { Rdraw_text(painter_, font, size, x, y, text, r, g, b, a); }

	/// Rounded rectangle of glass. It shows what was drawn before it,
	/// frosted and bent along its rim, under a tint: (r, g, b) is the color of
	/// the tint and `a` its strength (0 = clear glass, 1 = opaque color).
	/// Works with any theme. Needs a backend that implements glass (the Vulkan
	/// backend does).
	void glass(float x, float y, float width, float height, float radius, float r, float g, float b, float a) const { Rdraw_glass(painter_, x, y, width, height, radius, r, g, b, a); }

	/// Animates a value from the paint callback of a custom widget.
	/// Moves the spring toward `target` by the time elapsed since the last
	/// frame and returns its value. While it moves, the window keeps drawing
	/// frames by itself. The first call puts the spring on its target.
	///
	///     static RSpring size;                                  (zeroed)
	///     float s = Rdraw_spring(painter, &size, hovered ? 1.0f : 0.0f, R_MOTION_BOUNCY);
	///     Rdraw_circle(painter, cx, cy, 20.0f + 8.0f * s, ...);
	float spring(RSpring* spring, float target, RMotion motion) const { return Rdraw_spring(painter_, spring, target, motion); }

	/// Restricts the following draws to a rectangle, intersected with the current one.
	void push_clip_rect(float x, float y, float width, float height) const { Rdraw_push_clip_rect(painter_, x, y, width, height); }

	void pop_clip_rect() const { Rdraw_pop_clip_rect(painter_); }

	/// From a paint callback: draws the effect over a rectangle of the
	/// widget (logical units, from its top left corner).
	void shader(Rid shader, float x, float y, float width, float height, const RShaderLook* look) const { Rdraw_shader(painter_, shader, x, y, width, height, look); }

private:
	RPainter* painter_;
};

/// Starts the library with default settings on the given backend.
/// The calling thread becomes the UI thread.
/// Returns: R_TRUE on success. On failure, see Rerror_get_last.
inline int init(RBackend backend) { return Rinit(backend); }

/// Starts the library with explicit settings.
/// desc Settings, or NULL for the defaults.
inline int init_ex(const RInitDesc* desc) { return Rinit_ex(desc); }

/// Destroys every window, widget and resource, stops the worker and
/// render threads and releases the backend.
inline void shutdown() { Rshutdown(); }

inline int is_initialized() { return Ris_initialized(); }

/// Returns: The library version, e.g. "0.1.0".
inline const char* get_version() { return Rget_version(); }

/// Replaces the allocator of Raven with the functions of the
/// application (an engine allocator, a tracker...). NULL selects the
/// allocator of Raven again. Must be called before Rinit, and before any
/// other function that allocates. The functions are called from several
/// threads; alloc must return memory aligned for any type (16 bytes).
inline void set_allocator(const RAllocator* allocator) { Rset_allocator(allocator); }

/// Returns: An allocator that forwards to malloc, realloc and free of the C
/// runtime: Rset_allocator(Rallocator_get_system()) is how memory tools
/// that follow malloc (Valgrind, heap profilers) see the blocks of Raven.
/// The environment variable RAVEN_ALLOCATOR=system does the same without
/// recompiling, and it is the default in a build with AddressSanitizer.
inline const RAllocator* allocator_get_system() { return Rallocator_get_system(); }

/// Memory from the allocator of Raven (or from the one given to
/// Rset_allocator), for the application: custom widgets, pixel buffers.
/// Aligned on 16 bytes. Never returns NULL: running out of memory is a
/// fatal error. Thread-safe.
inline void* memory_alloc(size_t size) { return Rmemory_alloc(size); }

/// Resizes a block, keeping its content. A NULL block is allocated. Thread-safe.
inline void* memory_realloc(void* ptr, size_t size) { return Rmemory_realloc(ptr, size); }

/// Frees a block. NULL is ignored. Thread-safe.
inline void memory_free(void* ptr) { Rmemory_free(ptr); }

/// What the library holds right now. Thread-safe.
inline void memory_get_stats(RMemoryStats* stats) { Rmemory_get_stats(stats); }

/// Walks the whole heap of Raven and verifies its structure.
/// Returns: R_FALSE when it is corrupted (a buffer overrun wrote over a block
/// header). Slow: for tests and for hunting a bug. Thread-safe.
inline int memory_check() { return Rmemory_check(); }

/// Returns to the OS the regions of the heap that hold nothing. Thread-safe.
inline void memory_trim() { Rmemory_trim(); }

/// Produces one frame: processes the pending OS events without
/// waiting, runs the posted tasks and the timers, then lays out, paints and
/// submits every window that changed. A window in which nothing changed is
/// not drawn again, so the call is cheap when the UI is idle.
/// Returns: R_FALSE once Rquit was called or the last window is closed.
inline int draw_frame() { return Rdraw_frame(); }

/// Same as Rdraw_frame, but first sleeps until there is something to
/// do: an OS event, a posted task, a timer, an animation, a pending redraw.
/// timeout_seconds Longest sleep. Negative sleeps without limit, 0
/// does not sleep.
inline int wait_frame(double timeout_seconds) { return Rwait_frame(timeout_seconds); }

/// Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe.
inline void quit(int exit_code) { Rquit(exit_code); }

/// Returns: The code given to Rquit, 0 when the last window was closed.
inline int get_exit_code() { return Rget_exit_code(); }

/// Returns: R_FALSE once Rquit was called or every window is closed.
inline int is_running() { return Ris_running(); }

/// Processes the pending OS events without producing a frame.
/// Rdraw_frame does it already: only useful to keep the windows responsive
/// during a long operation.
inline void poll_events() { Rpoll_events(); }

/// Sleeps until an OS event, a posted task, a timer or a pending
/// redraw, and processes the OS events. Rwait_frame does it already.
/// timeout_seconds Maximum wait. Negative waits without limit.
inline void wait_events(double timeout_seconds) { Rwait_events(timeout_seconds); }

inline void set_frame_callback(RFrameCallback callback, void* user_data) { Rset_frame_callback(callback, user_data); }
inline void set_frame_callback(std::function<void(double)> callback) {
	Rset_frame_callback([](double delta_seconds, void* kept_) -> void { return (*static_cast<std::function<void(double)>*>(kept_))(delta_seconds); }, detail::keep(0, 51, std::move(callback)));
}

/// Returns: Seconds between the last two frames.
inline double get_delta_time() { return Rget_delta_time(); }

/// Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe.
inline double get_time() { return Rget_time(); }

inline void set_app_event_callback(RAppEventCallback callback, void* user_data) { Rset_app_event_callback(callback, user_data); }
inline void set_app_event_callback(std::function<void(RAppEvent)> callback) {
	Rset_app_event_callback([](RAppEvent event, void* kept_) -> void { return (*static_cast<std::function<void(RAppEvent)>*>(kept_))(event); }, detail::keep(0, 52, std::move(callback)));
}

/// Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background.
inline int is_app_paused() { return Ris_app_paused(); }

/// Handles an RAppEvent as if the system had sent it: for tests,
/// and for a host application (raven_host.h) that knows the lifecycle.
/// UI thread.
inline void inject_app_event(RAppEvent event) { Rinject_app_event(event); }

/// Scale of the whole interface, on top of the one of the monitor
/// (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
inline void set_ui_scale(float scale) { Rset_ui_scale(scale); }

/// R_TRUE: every frame waits for the vertical synchronization of the
/// screen (no tearing, no wasted frames); R_FALSE: as fast as possible
/// (RInitDesc.disable_vsync at start). Takes effect at the next frame.
inline void set_vsync(int enabled) { Rset_vsync(enabled); }

inline int get_vsync() { return Rget_vsync(); }

inline float get_ui_scale() { return Rget_ui_scale(); }

/// R_FALSE makes every change immediate: for users who ask for
/// reduced motion (Raccessibility_set_reduce_motion), and for tests that
/// read the state right after an input.
inline void set_animations_enabled(int enabled) { Rset_animations_enabled(enabled); }

inline int get_animations_enabled() { return Rget_animations_enabled(); }

/// Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion.
inline void set_animation_speed(float speed) { Rset_animation_speed(speed); }

inline float get_animation_speed() { return Rget_animation_speed(); }

/// When positive, each frame advances the animations by exactly this
/// many seconds instead of the time really elapsed: frames rendered one by
/// one for a video or a screenshot, deterministic tests. 0 follows the clock.
inline void set_animation_time_step(double seconds) { Rset_animation_time_step(seconds); }

/// Queues a function to run on the UI thread during the next frame
/// and wakes Rwait_frame. Thread-safe: this is how worker threads touch the UI.
inline void task_post(RTaskCallback task, void* user_data) { Rtask_post(task, user_data); }
inline void task_post(std::function<void()> task) {
	Rtask_post([](void* kept_) -> void { return (*static_cast<std::function<void()>*>(kept_))(); }, detail::keep(0, 53, std::move(task)));
}

/// Runs a function on a worker thread of the job system. Thread-safe.
inline void task_run_async(RTaskCallback task, void* user_data) { Rtask_run_async(task, user_data); }
inline void task_run_async(std::function<void()> task) {
	Rtask_run_async([](void* kept_) -> void { return (*static_cast<std::function<void()>*>(kept_))(); }, detail::keep(0, 54, std::move(task)));
}

/// Splits [0, count) into ranges of at most `grain` items and runs them
/// on the worker threads and the calling thread. Returns when all are done.
inline void parallel_for(Ruint count, Ruint grain, RParallelRangeCallback function, void* user_data) { Rparallel_for(count, grain, function, user_data); }
inline void parallel_for(Ruint count, Ruint grain, std::function<void(Ruint, Ruint)> function) {
	Rparallel_for(count, grain, [](Ruint begin, Ruint end, void* kept_) -> void { return (*static_cast<std::function<void(Ruint, Ruint)>*>(kept_))(begin, end); }, detail::keep(0, 55, std::move(function)));
}

/// Wakes Rwait_frame and Rwait_events from any thread.
inline void wake_up() { Rwake_up(); }

inline int get_worker_thread_count() { return Rget_worker_thread_count(); }

inline int is_ui_thread() { return Ris_ui_thread(); }

inline void action_bind(const char* name, RActionCallback callback, void* user_data) { Raction_bind(name, callback, user_data); }
inline void action_bind(const char* name, std::function<void(Rid, const char*)> callback) {
	Raction_bind(name, [](Rid sender, const char* action, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(sender, action); }, detail::keep(detail::key_of(name), 56, std::move(callback)));
}

inline void action_unbind(const char* name) { Raction_unbind(name); }

/// Fires an action as a widget would: the function bound to the
/// name is called, or the default handler. What a tool bar button, a
/// script or a test uses to do what a menu item does.
/// sender Passed to the function; R_INVALID_ID when there is none.
inline void action_fire(const char* name, Rid sender) { Raction_fire(name, sender); }

/// Receives every action that has no bound function and is not one of the built-in actions (e.g. a script bridge).
inline void action_set_default_handler(RActionCallback callback, void* user_data) { Raction_set_default_handler(callback, user_data); }
inline void action_set_default_handler(std::function<void(Rid, const char*)> callback) {
	Raction_set_default_handler([](Rid sender, const char* action, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(sender, action); }, detail::keep(0, 57, std::move(callback)));
}

inline int action_bind_with_parameters(const char* name, const char* signature, RActionParametersCallback callback, void* user_data) { return Raction_bind_with_parameters(name, signature, callback, user_data); }
inline int action_bind_with_parameters(const char* name, const char* signature, std::function<void(RActionContext*)> callback) {
	return Raction_bind_with_parameters(name, signature, [](RActionContext* context, void* kept_) -> void { return (*static_cast<std::function<void(RActionContext*)>*>(kept_))(context); }, detail::keep(detail::key_of(name), 58, std::move(callback)));
}

/// Returns: The widget whose event fired the action, R_INVALID_ID when a script calls it.
inline Rid action_get_sender(const RActionContext* context) { return Raction_get_sender(context); }

inline const char* action_get_name(const RActionContext* context) { return Raction_get_name(context); }

/// Returns: The number of arguments given: the parameters of the signature, fewer when an event gives fewer... never more.
inline int action_get_argument_count(const RActionContext* context) { return Raction_get_argument_count(context); }

/// The arguments, by position from 0. A wrong index or type reports an error and gives 0, "" or R_FALSE.
inline double action_get_number(const RActionContext* context, int index) { return Raction_get_number(context, index); }

/// Returns: Valid until the function returns.
inline const char* action_get_string(const RActionContext* context, int index) { return Raction_get_string(context, index); }

inline int action_get_bool(const RActionContext* context, int index) { return Raction_get_bool(context, index); }

/// The value returned to the script; of the type of the signature (what is set last counts).
inline void action_return_number(RActionContext* context, double value) { Raction_return_number(context, value); }

inline void action_return_string(RActionContext* context, const char* value) { Raction_return_string(context, value); }

inline void action_return_bool(RActionContext* context, int value) { Raction_return_bool(context, value); }

/// The function failed: the script that called it stops with error
/// RS205 and this message (the application goes on; so does the next event).
inline void action_fail(RActionContext* context, const char* message) { Raction_fail(context, message); }

/// The actions Raven knows by itself: an interface written in XML
/// uses them with no C at all (OnClicked="app.quit").
///
///   app.quit                          quits (Rquit(0))
///   window.close, window.minimize,    the window of the widget
///   window.maximize, window.restore   (maximize goes back when it already is)
///   window.picture_in_picture         in and out of picture in picture
///   island.expand, island.fold,       the island of that window
///   island.toggle
///   theme.dark, theme.light,          the look of Raven, dark or light
///   theme.toggle
///   theme:NAME                        Rtheme_use(NAME): a theme loaded or built in
///   language:CODE                     Rlocale_set_language(CODE)
///   open:ADDRESS                      Ropen_url (https:, mailto:, a file)
///   copy:TEXT                         the text to the clipboard
///   show:NAME, hide:NAME, toggle:NAME the widget named NAME in the window (hidden: Collapsed)
///   enable:NAME, disable:NAME
///   focus:NAME
///   page:NAME=2, page:NAME=+1         what a Switcher, a TabView, a ComboBox or a ListView
///                                     shows; +1 and -1 step, and go round
///
/// A function bound to one of these names (Raction_bind) replaces it; the
/// default handler receives the others only.
/// enabled R_FALSE turns them all off: a design tool that shows
/// interfaces without running them. On by default.
inline void action_set_builtins(int enabled) { Raction_set_builtins(enabled); }

/// Returns: R_TRUE when the name is one of the built-in actions (Raction_set_builtins), whether they are on or not.
inline int action_is_builtin(const char* name) { return Raction_is_builtin(name); }

/// Opens an address with the program the user has for it: a web
/// page in the browser, a mailto: in the mail program, a file in its
/// application. Returns at once. On iOS and Android the system opens it
/// (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
/// and Raven must be initialized and this be called on the UI thread.
/// Returns: R_FALSE when the OS could not be asked (nothing tells whether
/// a program then really opened it).
inline int open_url(const char* url) { return Ropen_url(url); }

inline void clipboard_set_text(const char* text) { Rclipboard_set_text(text); }

/// Copies one content in two formats: `html` for the programs that
/// paste formatting (word processors, chat, mail) and `text` for the
/// others (editors, terminals). Each program takes the format it prefers.
/// Where the window system has no clipboard formats, or `html` is NULL,
/// it is Rclipboard_set_text(text).
inline void clipboard_set_html(const char* text, const char* html) { Rclipboard_set_html(text, html); }

/// Returns: The clipboard text, or "" when empty. Valid until the next call.
/// On iOS a read that does not follow a paste of the user (the Paste of a
/// menu, a button, Command-V) shows the system's question "Allow Paste?",
/// and on Android 12+ the system says that the application pasted: read it
/// when the user pastes, not to look at it. Android lets only the
/// application in front read it.
inline const char* clipboard_get_text() { return Rclipboard_get_text(); }

/// Returns: R_TRUE when the clipboard holds text, without reading it (no
/// question of the system on iOS): to enable a Paste button.
inline int clipboard_has_text() { return Rclipboard_has_text(); }

/// Replaces what the clipboard holds with one content in several
/// formats (RDataItem): each program pastes the one it prefers.
/// Returns: R_TRUE when every format was put on the clipboard; R_FALSE when
/// some could not be (a window system that only takes text: X11 and
/// Wayland for now, where the text/plain item, if any, still is).
inline int clipboard_set_data(const RDataItem* items, int count) { return Rclipboard_set_data(items, count); }

/// Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it.
inline int clipboard_has_data(const char* mime) { return Rclipboard_has_data(mime); }

/// What the clipboard holds in one format, converted from the
/// native one when needed (a bitmap given as image/png...).
/// Returns: The bytes, followed by a '\0' that `size` does not count, to
/// release with Rmemory_free; NULL when the clipboard does not hold it.
inline char* clipboard_get_data(const char* mime, size_t* size) { return Rclipboard_get_data(mime, size); }

/// Copies a picture: RGBA8 pixels, straight alpha, rows `stride`
/// bytes apart (0: width * 4). It goes on the clipboard as image/png
/// (and as the bitmaps of the system), so that image editors, documents
/// and mail paste it.
/// Returns: R_FALSE when it could not be put there.
inline int clipboard_set_image(const uint8_t* rgba, int width, int height, int stride) { return Rclipboard_set_image(rgba, width, height, stride); }

/// Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read.
inline int clipboard_has_image() { return Rclipboard_has_image(); }

/// The picture on the clipboard (copied from any program: PNG,
/// TIFF, a bitmap...), as tightly packed RGBA8 pixels, straight alpha.
/// Returns: The pixels, to release with Rpixels_free; NULL when there is
/// none (or no decoder: RAVEN_WITH_STB_IMAGE off).
inline uint8_t* clipboard_get_image(int* width, int* height) { return Rclipboard_get_image(width, height); }

/// Retrieves and clears the last recorded error.
/// detail   Optional output: human-readable description.
/// severity Optional output: severity of the error.
/// Returns: R_NO_ERROR when nothing was recorded.
inline RError error_get_last(const char** detail, RSeverity* severity) { return Rerror_get_last(detail, severity); }

inline const char* error_to_string(RError error) { return Rerror_to_string(error); }

inline const char* severity_to_string(RSeverity severity) { return Rseverity_to_string(severity); }

inline void error_set_callback(RErrorCallback callback) { Rerror_set_callback(callback); }

inline void set_device_reset_callback(RDeviceResetCallback callback, void* user_data) { Rset_device_reset_callback(callback, user_data); }
inline void set_device_reset_callback(std::function<void()> callback) {
	Rset_device_reset_callback([](void* kept_) -> void { return (*static_cast<std::function<void()>*>(kept_))(); }, detail::keep(0, 59, std::move(callback)));
}

/// During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
/// in target-local logical units (window-local for a window callback).
/// Clipped to the target; zero width or height hides it without refusing
/// the drop. Each callback starts with the default highlight again.
/// Dimensions must be finite and nonnegative; coordinates must be finite.
inline void drop_set_highlight_rect(float x, float y, float width, float height) { Rdrop_set_highlight_rect(x, y, width, height); }

/// Starts dragging `data` from `source` (call it while a mouse button
/// is held, typically from a mouse-move event once the pointer has moved
/// a few units). Until the button is released, the widgets with a drop
/// callback (Rwidget_set_drop_callback) under the pointer receive
/// R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
/// `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
/// refuses the drop there. Escape cancels. `label` follows the pointer.
/// Returns: R_FALSE when the widget is not in a window.
inline int drag_begin(Rid source, const char* type, const char* data, const char* label) { return Rdrag_begin(source, type, data, label); }

/// R_TRUE while a drag started by Rdrag_begin is in progress in the window.
inline int drag_is_active(Rid window) { return Rdrag_is_active(window); }

/// Type of the drag in progress, or NULL.
inline const char* drag_get_type(Rid window) { return Rdrag_get_type(window); }

/// Data of the drag in progress, or NULL.
inline const char* drag_get_data(Rid window) { return Rdrag_get_data(window); }

/// Ends the drag in progress without dropping (the target receives R_DROP_LEAVE).
inline void drag_cancel(Rid window) { Rdrag_cancel(window); }

/// Lets the user drag data out of the window, to another
/// application: a picture into a document, files into the file manager,
/// text into an editor. `items` is one content in several formats
/// (RDataItem, copied): the target takes the one it prefers.
/// `operations` is a bitmask of RDragOperation the target may do (0:
/// R_DRAG_OPERATION_COPY).
///
/// Call it as Rdrag_begin, while the mouse button is held (from a mouse
/// move once the pointer has moved a few units). The window system then
/// takes the drag at the next move of the pointer: it shows the picture
/// that follows the pointer (Rdrag_set_image) and the cursor that tells
/// what a drop there does; the button released, `callback` (may be NULL)
/// is told what the target did.
///
/// Called while a drag inside the application (Rdrag_begin) is in progress
/// in the window of `source`, it gives that drag the data for outside:
/// the drag stays inside the window, to its drop targets, and becomes a
/// drag of the window system only when the pointer leaves the window.
/// Brought back over a window of the application, it still comes to the
/// drop targets with the type and data given to Rdrag_begin.
///
/// Implemented on macOS and Windows; elsewhere it returns R_FALSE
/// (Rdrag_external_supported).
/// Returns: R_FALSE when the widget is not in a window or the window
/// system cannot drag out of its windows.
inline int drag_begin_external(Rid source, const RDataItem* items, int count, Ruint operations, RDragFinishedCallback callback, void* user_data) { return Rdrag_begin_external(source, items, count, operations, callback, user_data); }
inline int drag_begin_external(Rid source, const RDataItem* items, int count, Ruint operations, std::function<void(Rid, RDragOperation)> callback) {
	return Rdrag_begin_external(source, items, count, operations, [](Rid source, RDragOperation operation, void* kept_) -> void { return (*static_cast<std::function<void(Rid, RDragOperation)>*>(kept_))(source, operation); }, detail::keep(source, 60, std::move(callback)));
}

/// The picture that follows the pointer during the drag given by
/// Rdrag_begin_external (RGBA8 pixels, straight alpha, tightly packed,
/// copied), held by the pointer at its center. Call it right after
/// Rdrag_begin_external. Without it the system chooses: the picture
/// dragged, the icons of the files, or a generic one.
inline void drag_set_image(const uint8_t* rgba, int width, int height) { Rdrag_set_image(rgba, width, height); }

/// R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external).
inline int drag_external_supported() { return Rdrag_external_supported(); }

/// R_TRUE from Rdrag_begin_external until its callback was called.
inline int drag_external_is_active() { return Rdrag_external_is_active(); }

/// The name of the application, as a reverse domain name
/// ("com.example.notes"): the folder of its remembered state. May be
/// called before Rinit. Without it, RInitDesc::app_name is used, else
/// "raven". Characters other than letters, digits, '.', '-' and '_'
/// become '_'.
inline void app_set_id(const char* id) { Rapp_set_id(id); }

/// Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven".
inline const char* app_get_id() { return Rapp_get_id(); }

/// Keeps a value of the application in the same file (the last
/// file opened, a choice of the user): it is there at the next launch.
/// NULL removes it. Written with the rest (Rstate_save to write now).
inline void state_set_string(const char* key, const char* value) { Rstate_set_string(key, value); }

/// Returns: The value kept under `key`, or `fallback`. Valid until that value changes.
inline const char* state_get_string(const char* key, const char* fallback) { return Rstate_get_string(key, fallback); }

/// Forgets everything remembered (windows, widgets and values); the
/// file is emptied at the next save. A window still remembered is saved
/// again when it changes or closes: Rwindow_set_remember(window, NULL)
/// first for a next launch that starts from the defaults.
inline void state_clear() { Rstate_clear(); }

/// Writes what changed now. Returns: R_FALSE when the file cannot be written.
inline int state_save() { return Rstate_save(); }

/// The file of the remembered state. NULL (the default): state.ini
/// in a folder named after Rapp_get_id in RAVEN_STATE_DIR when that
/// variable is set, else in
///   Windows   %APPDATA%
///   macOS     ~/Library/Application Support (iOS: in the sandbox of the application)
///   Linux     $XDG_STATE_HOME, else ~/.local/state
///   Android   the internal storage of the application
///   browsers  /persistent when the application mounted it (Rweb_mount_persistent): kept in IndexedDB
/// A run driven by the environment (RAVEN_HEADLESS, RAVEN_SCRIPT...) has no
/// file unless RAVEN_STATE_DIR is set or a path given here: it remembers in
/// memory only, and Rstate_get_path gives "".
inline void state_set_path(const char* path) { Rstate_set_path(path); }

/// Returns: The file of the remembered state (it may not exist yet).
inline const char* state_get_path() { return Rstate_get_path(); }

/// Seconds a change has to settle before it is written. Default: 1.
inline void state_set_save_delay(double seconds) { Rstate_set_save_delay(seconds); }

/// The settings every window follows, unless it has its own.
inline void touch_get_settings(RTouchSettings* settings) { Rtouch_get_settings(settings); }

/// Changes them; NULL puts back the defaults.
inline void touch_set_settings(const RTouchSettings* settings) { Rtouch_set_settings(settings); }

/// The defaults, to start from.
inline void touch_get_default_settings(RTouchSettings* settings) { Rtouch_get_default_settings(settings); }

/// Changes the look of the application. The theme file in use, if
/// it names no look of its own, is laid again over the new one; colors
/// and metrics changed with Rtheme_set_... are lost; what was given to
/// widgets (Rwidget_set_color...) is kept.
///
///   Rlook_set(R_LOOK_NATIVE_LIGHT);   the look of the platform, light
///
/// Theme files that name no look (no Look attribute) follow it too, so a
/// part of a window given one (Theme="paper.xml") changes with it.
inline void look_set(RLook look) { Rlook_set(look); }

/// The look given to Rlook_set (R_LOOK_RAVEN_DARK at start).
inline RLook look_get() { return Rlook_get(); }

/// @deprecated Rlook_set: a built-in theme is a look of Raven.
inline void theme_apply(RTheme theme) { Rtheme_apply(theme); }

inline void theme_set_color(RColorRole role, float r, float g, float b, float a) { Rtheme_set_color(role, r, g, b, a); }

inline void theme_get_color(RColorRole role, float* r, float* g, float* b, float* a) { Rtheme_get_color(role, r, g, b, a); }

/// Changes a size of the theme in use. It lasts until the look or
/// the theme is chosen again (Rlook_set, Rtheme_use), but not through a
/// switch between light and dark made by Rtheme_follow_system.
inline void theme_set_metric(RMetric metric, float value) { Rtheme_set_metric(metric, value); }

inline float theme_get_metric(RMetric metric) { return Rtheme_get_metric(metric); }

/// Material of every widget that was not given one with
/// Rwidget_set_material. Rtheme_apply sets it: solid for the flat
/// themes, frosted glass for the glass themes.
inline void theme_set_material(RMaterial material) { Rtheme_set_material(material); }

inline RMaterial theme_get_material() { return Rtheme_get_material(); }

/// Font used by widgets that have no font of their own.
inline void theme_set_font(Rid font) { Rtheme_set_font(font); }

inline Rid theme_get_font() { return Rtheme_get_font(); }

/// Sets the accent color and everything that follows from it: its
/// hovered and pressed shades, the focus outline, the selection, the links.
inline void theme_set_accent(float r, float g, float b) { Rtheme_set_accent(r, g, b); }

/// Tells whether the theme is a dark one. It decides the tint of
/// the glass, the colors of the code and which wallpaper the glass themes
/// use. Rtheme_apply and the theme files set it.
inline void theme_set_dark(int dark) { Rtheme_set_dark(dark); }

/// R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform does not tell (desktop today).
inline int theme_get_system_dark() { return Rtheme_get_system_dark(); }

/// Follows the dark or light mode of the system with the Raven look
/// (R_LOOK_RAVEN_DARK / R_LOOK_RAVEN_LIGHT), now and when it changes.
/// Off by default. Does nothing where the platform does not tell (desktop today).
///
/// A switch is Rlook_set, except that the sizes given with
/// Rtheme_set_metric stay. Colors and styles set with Rtheme_set_... are
/// those of one mode and are lost; to keep colors, sizes and styles of
/// the application through the switch, put them in a theme that names no
/// look (Rtheme_load_from_memory, then Rtheme_use): it is laid over the
/// new look.
inline void theme_follow_system(int enabled) { Rtheme_follow_system(enabled); }

inline int theme_is_dark() { return Rtheme_is_dark(); }

/// Image drawn behind the content of the windows that have no
/// background of their own, or R_INVALID_ID for none (the window color).
inline void theme_set_wallpaper(Rid texture) { Rtheme_set_wallpaper(texture); }

inline Rid theme_get_wallpaper() { return Rtheme_get_wallpaper(); }

/// Gives a color to the widgets of a type and / or of a class,
/// instead of the color of the theme.
/// widget      Tag of a type of widget ("Button"), or NULL for every type.
/// style_class A class (Rwidget_set_class, Class="..."), or NULL
///                    for the widgets of the type whatever their classes.
///
/// When several styles give the same value to a widget, the one with a
/// type and a class wins over the one with a class, which wins over the
/// one with a type; between equals, the last one set wins.
inline void theme_set_style_color(const char* widget, const char* style_class, RColorRole role, float r, float g, float b, float a) { Rtheme_set_style_color(widget, style_class, role, r, g, b, a); }

inline void theme_set_style_metric(const char* widget, const char* style_class, RMetric metric, float value) { Rtheme_set_style_metric(widget, style_class, metric, value); }

/// R_MATERIAL_DEFAULT removes the material of the style.
inline void theme_set_style_material(const char* widget, const char* style_class, RMaterial material) { Rtheme_set_style_material(widget, style_class, material); }

/// Removes every style of the theme. Rtheme_apply and Rtheme_use do it too.
inline void theme_clear_styles() { Rtheme_clear_styles(); }

/// Reads a theme file and keeps the theme under its name (the Name
/// attribute, else the name of the file). It does not change the theme in
/// use unless a theme of that name is the one in use.
///
/// The file is watched like the interface files (Rxml_set_live_reload):
/// saving it updates every widget that uses the theme.
/// Returns: The name of the theme, valid until Rshutdown, or NULL after
/// reporting an error.
inline const char* theme_load(const char* path) { return Rtheme_load(path); }

/// Same, from a text. `size` may be 0 for a null-terminated text.
inline const char* theme_load_from_memory(const char* xml, size_t size) { return Rtheme_load_from_memory(xml, size); }

/// Makes a named theme the theme of the application: a theme
/// given by Rtheme_load (laid over the look in use when it names no
/// look), or the name of a look ("WindowsLight", "RavenDark"; the old
/// "Dark", "Light", "GlassDark"... too), which is then Rlook_set.
/// Values changed with Rtheme_set_... are lost.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
inline int theme_use(const char* name) { return Rtheme_use(name); }

/// Name of the theme in use ("Dark" at start).
inline const char* theme_get_name() { return Rtheme_get_name(); }

/// Number of named themes, the four built-in ones included.
inline int theme_get_count() { return Rtheme_get_count(); }

/// Name of the index-th one, or NULL.
inline const char* theme_get_name_at(int index) { return Rtheme_get_name_at(index); }

/// Writes the theme in use, with every change made since it was
/// applied, as a theme file.
/// name Name given to the theme in the file; NULL keeps the current one.
inline int theme_save(const char* path, const char* name) { return Rtheme_save(path, name); }

/// Releases pixels returned by Raven (Rimage_decode, Rwindow_capture). Thread-safe.
inline void pixels_free(uint8_t* pixels) { Rpixels_free(pixels); }

/// An icon shipped with Raven, by its name: "search", "settings",
/// "close"... (Ricon_get_name lists them; "raven:search" works too, as in
/// XML: Source="raven:search"). The icons are the ones of Lucide (ISC
/// License), 24 x 24 logical units, drawn with lines in currentColor: the
/// widgets that show them tint them with the color of their text, so they
/// follow the theme and the states (Rtexture_create_from_svg). Drawn at
/// the density they are shown with, sharp on every screen.
/// Returns: A texture owned by Raven, made on first use and then shared
/// (do not destroy it; if it was, the next call makes it again);
/// R_INVALID_ID, with an error, when there is no icon of that name.
inline Rid icon_get(const char* name) { return Ricon_get(name); }

/// Returns: The number of icons shipped with Raven.
inline int icon_get_count() { return Ricon_get_count(); }

/// Returns: The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out of range.
inline const char* icon_get_name(int index) { return Ricon_get_name(index); }

/// Creates a panel that shows what is behind it out of focus,
/// with one child over it. In XML:
///
///   <BackgroundBlur Style="Frosted" Radius="24" CornerRadius="18" Padding="16">
///       <Label>Over a blurred view of the window</Label>
///   </BackgroundBlur>
///
/// It works in any theme and with any material: it is not the glass of
/// the glass themes (which bends and reflects), but the looks of
/// RBlurStyle. Unlike the opacity of a widget, it does not let what is
/// behind show sharp.
inline Rid background_blur_create() { return Rbackground_blur_create(); }

inline void background_blur_set_style(Rid blur, RBlurStyle style) { Rbackground_blur_set_style(blur, style); }

inline RBlurStyle background_blur_get_style(Rid blur) { return Rbackground_blur_get_style(blur); }

/// How far what is behind goes out of focus, in logical units:
/// 4 softens, 20 hides the details, 60 leaves only colors. A negative
/// value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
inline void background_blur_set_radius(Rid blur, float radius) { Rbackground_blur_set_radius(blur, radius); }

inline float background_blur_get_radius(Rid blur) { return Rbackground_blur_get_radius(blur); }

/// Color laid over the blur; its alpha is how much of it. Without
/// one, R_BLUR_PLAIN has none and the other styles take theirs from the
/// theme (R_COLOR_PANEL).
inline void background_blur_set_tint(Rid blur, float r, float g, float b, float a) { Rbackground_blur_set_tint(blur, r, g, b, a); }

/// Removes the tint given with Rbackground_blur_set_tint.
inline void background_blur_clear_tint(Rid blur) { Rbackground_blur_clear_tint(blur); }

/// Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style.
inline void background_blur_set_saturation(Rid blur, float saturation) { Rbackground_blur_set_saturation(blur, saturation); }

/// Fine grain over the blur, 0 = none .. 1. Negative = the one of the style.
inline void background_blur_set_grain(Rid blur, float grain) { Rbackground_blur_set_grain(blur, grain); }

inline void background_blur_set_corner_radius(Rid blur, float top_left, float top_right, float bottom_right, float bottom_left) { Rbackground_blur_set_corner_radius(blur, top_left, top_right, bottom_right, bottom_left); }

/// Space between the edge and the child.
inline void background_blur_set_padding(Rid blur, float left, float top, float right, float bottom) { Rbackground_blur_set_padding(blur, left, top, right, bottom); }

/// Soft shadow under the panel; blur 0 = none (default).
inline void background_blur_set_shadow(Rid blur, float shadow_blur) { Rbackground_blur_set_shadow(blur, shadow_blur); }

/// Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL.
inline void set_layout_direction(RDirection direction) { Rset_layout_direction(direction); }

/// The direction the windows use now: R_DIRECTION_LTR or _RTL.
inline RDirection get_layout_direction() { return Rget_layout_direction(); }

/// A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file).
inline Rid lottie_view_create() { return Rlottie_view_create(); }

/// Loads a Lottie file (.json) and plays it from its start unless
/// autoplay is off. XML: Source (relative to the XML file).
/// Returns: R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
inline int lottie_view_load_file(Rid view, const char* path) { return Rlottie_view_load_file(view, path); }

/// Loads a Lottie animation held in memory (the JSON text, `size` bytes). Returns: R_FALSE as Rlottie_view_load_file.
inline int lottie_view_load_data(Rid view, const void* data, size_t size) { return Rlottie_view_load_data(view, data, size); }

/// R_TRUE when the view holds an animation.
inline int lottie_view_is_loaded(Rid view) { return Rlottie_view_is_loaded(view); }

/// Returns: Why the last load failed (with the byte of the JSON where it went wrong), or "".
inline const char* lottie_view_get_error(Rid view) { return Rlottie_view_get_error(view); }

/// Returns: The name the file gives the animation ("nm"), or "".
inline const char* lottie_view_get_name(Rid view) { return Rlottie_view_get_name(view); }

/// Plays from the frame it is on (from the start of its segment again when it had completed).
inline void lottie_view_play(Rid view) { Rlottie_view_play(view); }

/// Stops on the frame it is on.
inline void lottie_view_pause(Rid view) { Rlottie_view_pause(view); }

/// Stops and goes back to the start of its segment (its end, played backwards).
inline void lottie_view_stop(Rid view) { Rlottie_view_stop(view); }

inline int lottie_view_is_playing(Rid view) { return Rlottie_view_is_playing(view); }

/// R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay.
inline void lottie_view_set_autoplay(Rid view, int autoplay) { Rlottie_view_set_autoplay(view, autoplay); }

/// Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame.
inline void lottie_view_set_frame(Rid view, double frame) { Rlottie_view_set_frame(view, frame); }

inline double lottie_view_get_frame(Rid view) { return Rlottie_view_get_frame(view); }

/// Shows the frame at `progress` (0..1) of its segment. XML: Progress.
inline void lottie_view_set_progress(Rid view, double progress) { Rlottie_view_set_progress(view, progress); }

inline double lottie_view_get_progress(Rid view) { return Rlottie_view_get_progress(view); }

/// R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop.
inline void lottie_view_set_loop(Rid view, int loop) { Rlottie_view_set_loop(view, loop); }

inline int lottie_view_get_loop(Rid view) { return Rlottie_view_get_loop(view); }

/// Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed.
inline void lottie_view_set_speed(Rid view, float speed) { Rlottie_view_set_speed(view, speed); }

inline float lottie_view_get_speed(Rid view) { return Rlottie_view_get_speed(view); }

/// Plays only the frames from `from_frame` to `to_frame` (an intro,
/// then a loop of its middle). `to_frame` <= `from_frame` plays the whole
/// animation again. XML: Segment="from, to".
inline void lottie_view_set_segment(Rid view, double from_frame, double to_frame) { Rlottie_view_set_segment(view, from_frame, to_frame); }

inline void lottie_view_get_segment(Rid view, double* from_frame, double* to_frame) { Rlottie_view_get_segment(view, from_frame, to_frame); }

/// Returns: The frames of the animation (its end frame); 0 without an animation.
inline double lottie_view_get_frame_count(Rid view) { return Rlottie_view_get_frame_count(view); }

/// Returns: The frames per second of the animation.
inline float lottie_view_get_frame_rate(Rid view) { return Rlottie_view_get_frame_rate(view); }

/// Returns: The seconds one play of the whole animation lasts at speed 1.
inline double lottie_view_get_duration(Rid view) { return Rlottie_view_get_duration(view); }

/// The size of the animation, in its units (the size the view asks for unless it is given one).
inline void lottie_view_get_size(Rid view, float* width, float* height) { Rlottie_view_get_size(view, width, height); }

/// How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch.
inline void lottie_view_set_stretch(Rid view, RStretch stretch) { Rlottie_view_set_stretch(view, stretch); }

inline void lottie_view_set_callback(Rid view, RLottieCallback callback, void* user_data) { Rlottie_view_set_callback(view, callback, user_data); }
inline void lottie_view_set_callback(Rid view, std::function<void(Rid, RLottieEvent)> callback) {
	Rlottie_view_set_callback(view, [](Rid view, RLottieEvent event, void* kept_) -> void { return (*static_cast<std::function<void(Rid, RLottieEvent)>*>(kept_))(view, event); }, detail::keep(view, 61, std::move(callback)));
}

/// Draws a frame of its animation into tightly packed RGBA8 pixels,
/// fitted in `width` x `height` (at most 4096 each), whatever the view
/// shows: a texture of the application, a test.
/// Returns: The pixels, to release with Rpixels_free; NULL without an animation.
inline uint8_t* lottie_view_render(Rid view, double frame, int width, int height) { return Rlottie_view_render(view, frame, width, height); }

/// Draws a frame of a Lottie animation held in memory into tightly
/// packed RGBA8 pixels, fitted in `width` x `height`, without a widget.
/// Thread-safe.
/// Returns: The pixels, to release with Rpixels_free; NULL when the data is not a Lottie animation.
inline uint8_t* lottie_render(const void* data, size_t size, double frame, int width, int height) { return Rlottie_render(data, size, frame, width, height); }

/// Reads what a Lottie animation held in memory is: its size, its
/// frames per second and its frames. Each pointer may be NULL. Thread-safe.
/// Returns: R_FALSE when the data is not a Lottie animation.
inline int lottie_get_info(const void* data, size_t size, float* width, float* height, float* frame_rate, double* frame_count) { return Rlottie_get_info(data, size, width, height, frame_rate, frame_count); }

/// R_TRUE when the system has a spell checker that Raven can use.
inline int spell_is_supported() { return Rspell_is_supported(); }

/// The languages the checker has dictionaries for.
inline int spell_get_language_count() { return Rspell_get_language_count(); }

inline const char* spell_get_language_at(int index) { return Rspell_get_language_at(index); }

/// The language used when a widget or a call gives none. NULL
/// follows the locale again.
/// Returns: R_FALSE when the checker has no dictionary for it (the default
/// of the system is then used).
inline int spell_set_language(const char* language) { return Rspell_set_language(language); }

/// The code of the language used by default, as the checker names it; "" when there is no checker.
inline const char* spell_get_language() { return Rspell_get_language(); }

/// Checks a text. `language` NULL: the default.
/// Returns: The number of misspelled words, read with Rspell_get_misspelling.
inline int spell_check(const char* text, const char* language) { return Rspell_check(text, language); }

/// A misspelled word found by the last Rspell_check: bytes [start, end) of its text.
inline int spell_get_misspelling(int index, int* start, int* end) { return Rspell_get_misspelling(index, start, end); }

/// Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion.
inline int spell_suggest(const char* word, const char* language) { return Rspell_suggest(word, language); }

/// A correction found by the last Rspell_suggest; valid until the next call.
inline const char* spell_get_suggestion(int index) { return Rspell_get_suggestion(index); }

/// Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session).
inline void spell_learn(const char* word, const char* language) { Rspell_learn(word, language); }

/// The word is no longer a misspelling, in every language, until the application quits.
inline void spell_ignore(const char* word) { Rspell_ignore(word); }

/// Gives the tiles: `count` of them, described by `callback`. The selection is cleared.
inline void tile_view_set_items(Rid tile_view, int count, RTileItemCallback callback, void* user_data) { Rtile_view_set_items(tile_view, count, callback, user_data); }
inline void tile_view_set_items(Rid tile_view, int count, std::function<void(Rid, int, RTileItem*)> callback) {
	Rtile_view_set_items(tile_view, count, [](Rid tile_view, int index, RTileItem* item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, RTileItem*)>*>(kept_))(tile_view, index, item); }, detail::keep(tile_view, 62, std::move(callback)));
}

/// Draws the tiles again (their description changed, not their number).
inline void tile_view_refresh(Rid tile_view) { Rtile_view_refresh(tile_view); }

inline int tile_view_get_count(Rid tile_view) { return Rtile_view_get_count(tile_view); }

/// Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64.
inline void tile_view_set_tile_size(Rid tile_view, float width, float height, float icon_size) { Rtile_view_set_tile_size(tile_view, width, height, icon_size); }

inline void tile_view_set_empty_text(Rid tile_view, const char* text) { Rtile_view_set_empty_text(tile_view, text); }

/// Layout="Rows": width of the box the icon is drawn in (its height is the
/// icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
inline void tile_view_set_icon_width(Rid tile_view, float width) { Rtile_view_set_icon_width(tile_view, width); }

/// `count` sections, described by `callback`, all unfolded. Rtile_view_set_items removes them: give them after the tiles.
inline void tile_view_set_sections(Rid tile_view, int count, RTileSectionCallback callback, void* user_data) { Rtile_view_set_sections(tile_view, count, callback, user_data); }
inline void tile_view_set_sections(Rid tile_view, int count, std::function<void(Rid, int, RTileSection*)> callback) {
	Rtile_view_set_sections(tile_view, count, [](Rid tile_view, int section, RTileSection* out, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, RTileSection*)>*>(kept_))(tile_view, section, out); }, detail::keep(tile_view, 63, std::move(callback)));
}

inline int tile_view_get_section_count(Rid tile_view) { return Rtile_view_get_section_count(tile_view); }

/// The section of a tile, or -1 (before the first section).
inline int tile_view_get_section_of(Rid tile_view, int index) { return Rtile_view_get_section_of(tile_view, index); }

/// Folds or unfolds a section (the toggled callback is not called).
inline void tile_view_set_section_folded(Rid tile_view, int section, int folded) { Rtile_view_set_section_folded(tile_view, section, folded); }

inline int tile_view_is_section_folded(Rid tile_view, int section) { return Rtile_view_is_section_folded(tile_view, section); }

/// The section whose header is at a point relative to the widget, or -1.
inline int tile_view_get_section_at(Rid tile_view, float local_x, float local_y) { return Rtile_view_get_section_at(tile_view, local_x, local_y); }

/// Called when the user folds or unfolds a section (`index`: the section).
inline void tile_view_set_section_toggled_callback(Rid tile_view, RTileEventCallback callback, void* user_data) { Rtile_view_set_section_toggled_callback(tile_view, callback, user_data); }
inline void tile_view_set_section_toggled_callback(Rid tile_view, std::function<void(Rid, int)> callback) {
	Rtile_view_set_section_toggled_callback(tile_view, [](Rid tile_view, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(tile_view, index); }, detail::keep(tile_view, 64, std::move(callback)));
}

inline void tile_view_set_selected(Rid tile_view, int index, int selected) { Rtile_view_set_selected(tile_view, index, selected); }

inline int tile_view_is_selected(Rid tile_view, int index) { return Rtile_view_is_selected(tile_view, index); }

inline void tile_view_clear_selection(Rid tile_view) { Rtile_view_clear_selection(tile_view); }

inline void tile_view_select_only(Rid tile_view, int index) { Rtile_view_select_only(tile_view, index); }

/// The tile clicked last, or -1.
inline int tile_view_get_current(Rid tile_view) { return Rtile_view_get_current(tile_view); }

inline int tile_view_get_selection_count(Rid tile_view) { return Rtile_view_get_selection_count(tile_view); }

/// Index of the nth selected tile, in order.
inline int tile_view_get_selection(Rid tile_view, int nth) { return Rtile_view_get_selection(tile_view, nth); }

inline void tile_view_scroll_to(Rid tile_view, int index) { Rtile_view_scroll_to(tile_view, index); }

/// Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1.
inline int tile_view_get_item_at(Rid tile_view, float local_x, float local_y) { return Rtile_view_get_item_at(tile_view, local_x, local_y); }

/// Highlights the tile a drop would go to; -1 removes it.
inline void tile_view_set_drop_highlight(Rid tile_view, int index) { Rtile_view_set_drop_highlight(tile_view, index); }

/// Tiles can be dragged: the selected tiles are given to Rdrag_begin
/// with this type and, as data, their indices separated by spaces.
inline void tile_view_set_drag_type(Rid tile_view, const char* type) { Rtile_view_set_drag_type(tile_view, type); }

inline void tile_view_set_drag_data_callback(Rid tile_view, RTileDragDataCallback callback, void* user_data) { Rtile_view_set_drag_data_callback(tile_view, callback, user_data); }
inline void tile_view_set_drag_data_callback(Rid tile_view, std::function<const char*(Rid)> callback) {
	Rtile_view_set_drag_data_callback(tile_view, [](Rid tile_view, void* kept_) -> const char* { return (*static_cast<std::function<const char*(Rid)>*>(kept_))(tile_view); }, detail::keep(tile_view, 65, std::move(callback)));
}

/// Tiles can be dragged out of the window, to other applications:
/// when the user starts dragging the selected tiles (`index` is the one
/// under the pointer), the callback gives their data by calling
/// Rdrag_begin_external (the pictures, the files they stand for...), and
/// Rdrag_set_image. With a drag type too (Rtile_view_set_drag_type), the
/// drag first goes to the drop targets of the window and only leaves it
/// with the pointer. NULL: the tiles stay in the application (default).
inline void tile_view_set_drag_out_callback(Rid tile_view, RTileEventCallback callback, void* user_data) { Rtile_view_set_drag_out_callback(tile_view, callback, user_data); }
inline void tile_view_set_drag_out_callback(Rid tile_view, std::function<void(Rid, int)> callback) {
	Rtile_view_set_drag_out_callback(tile_view, [](Rid tile_view, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(tile_view, index); }, detail::keep(tile_view, 66, std::move(callback)));
}

inline void tile_view_set_selection_changed_callback(Rid tile_view, RTileEventCallback callback, void* user_data) { Rtile_view_set_selection_changed_callback(tile_view, callback, user_data); }
inline void tile_view_set_selection_changed_callback(Rid tile_view, std::function<void(Rid, int)> callback) {
	Rtile_view_set_selection_changed_callback(tile_view, [](Rid tile_view, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(tile_view, index); }, detail::keep(tile_view, 67, std::move(callback)));
}

inline void tile_view_set_activated_callback(Rid tile_view, RTileEventCallback callback, void* user_data) { Rtile_view_set_activated_callback(tile_view, callback, user_data); }
inline void tile_view_set_activated_callback(Rid tile_view, std::function<void(Rid, int)> callback) {
	Rtile_view_set_activated_callback(tile_view, [](Rid tile_view, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(tile_view, index); }, detail::keep(tile_view, 68, std::move(callback)));
}

inline void tile_view_set_context_callback(Rid tile_view, RTileContextCallback callback, void* user_data) { Rtile_view_set_context_callback(tile_view, callback, user_data); }
inline void tile_view_set_context_callback(Rid tile_view, std::function<void(Rid, int, float, float)> callback) {
	Rtile_view_set_context_callback(tile_view, [](Rid tile_view, int index, float x, float y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, float, float)>*>(kept_))(tile_view, index, x, y); }, detail::keep(tile_view, 69, std::move(callback)));
}

/// Adds a column.
/// width Width in logical units; 0 or less gives the default (120).
/// Returns: The index of the column. The stored rows get an empty cell in it.
inline int table_add_column(Rid table, const char* header, float width) { return Rtable_add_column(table, header, width); }

inline int table_get_column_count(Rid table) { return Rtable_get_column_count(table); }

/// Removes the columns and the stored rows.
inline void table_clear_columns(Rid table) { Rtable_clear_columns(table); }

inline void table_set_column_header(Rid table, int column, const char* header) { Rtable_set_column_header(table, column, header); }

inline const char* table_get_column_header(Rid table, int column) { return Rtable_get_column_header(table, column); }

inline void table_set_column_width(Rid table, int column, float width) { Rtable_set_column_width(table, column, width); }

/// The width the column has on screen (a filling column takes more than its width).
inline float table_get_column_width(Rid table, int column) { return Rtable_get_column_width(table, column); }

/// > 0: the column takes this share of the room the others leave; 0: its width only.
inline void table_set_column_fill(Rid table, int column, float fill) { Rtable_set_column_fill(table, column, fill); }

/// R_FALSE: a click on the header does not sort (default R_TRUE).
inline void table_set_column_sortable(Rid table, int column, int sortable) { Rtable_set_column_sortable(table, column, sortable); }

/// Where the texts sit in the cells: 0 left, 0.5 center, 1 right.
inline void table_set_column_align(Rid table, int column, float align) { Rtable_set_column_align(table, column, align); }

/// Adds a row.
/// cells The texts of the cells, separated by '|' ("Ada|36|London"),
///              or NULL for an empty row; Rtable_set_cell gives a text holding a '|'.
/// Returns: The index of the row.
inline int table_add_row(Rid table, const char* cells) { return Rtable_add_row(table, cells); }

inline void table_set_cell(Rid table, int row, int column, const char* text) { Rtable_set_cell(table, row, column, text); }

inline const char* table_get_cell(Rid table, int row, int column) { return Rtable_get_cell(table, row, column); }

inline void table_remove_row(Rid table, int row) { Rtable_remove_row(table, row); }

inline void table_clear_rows(Rid table) { Rtable_clear_rows(table); }

inline int table_get_row_count(Rid table) { return Rtable_get_row_count(table); }

inline void table_set_virtual_rows(Rid table, int count, RTableCellTextCallback callback, void* user_data) { Rtable_set_virtual_rows(table, count, callback, user_data); }
inline void table_set_virtual_rows(Rid table, int count, std::function<const char*(Rid, int, int)> callback) {
	Rtable_set_virtual_rows(table, count, [](Rid table, int row, int column, void* kept_) -> const char* { return (*static_cast<std::function<const char*(Rid, int, int)>*>(kept_))(table, row, column); }, detail::keep(table, 70, std::move(callback)));
}

inline void table_set_cell_color_callback(Rid table, RTableCellColorCallback callback, void* user_data) { Rtable_set_cell_color_callback(table, callback, user_data); }
inline void table_set_cell_color_callback(Rid table, std::function<int(Rid, int, int, float*, float*, float*, float*)> callback) {
	Rtable_set_cell_color_callback(table, [](Rid table, int row, int column, float* r, float* g, float* b, float* a, void* kept_) -> int { return (*static_cast<std::function<int(Rid, int, int, float*, float*, float*, float*)>*>(kept_))(table, row, column, r, g, b, a); }, detail::keep(table, 71, std::move(callback)));
}

/// Stored rows: a fixed text color; column -1 colors the row; cells override it.
/// Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
inline void table_set_cell_text_color(Rid table, int row, int column, float r, float g, float b, float a) { Rtable_set_cell_text_color(table, row, column, r, g, b, a); }

/// Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE).
inline void table_set_multi_select(Rid table, int enabled) { Rtable_set_multi_select(table, enabled); }

/// Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
/// Going to single keeps the selected row, going to none clears the selection.
inline void table_set_selection_mode(Rid table, RTableSelectionMode mode) { Rtable_set_selection_mode(table, mode); }

inline RTableSelectionMode table_get_selection_mode(Rid table) { return Rtable_get_selection_mode(table); }

inline void table_set_row_selected(Rid table, int row, int selected) { Rtable_set_row_selected(table, row, selected); }

inline int table_is_row_selected(Rid table, int row) { return Rtable_is_row_selected(table, row); }

/// Selects (`selected` R_TRUE) or deselects the rows first..last, both
/// included, keeping the others: multiple selection only (in single
/// selection, selecting a range selects `last`).
inline void table_select_range(Rid table, int first, int last, int selected) { Rtable_select_range(table, first, last, selected); }

/// Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes.
inline void table_select_all(Rid table) { Rtable_select_all(table); }

inline void table_clear_selection(Rid table) { Rtable_clear_selection(table); }

inline int table_get_selection_count(Rid table) { return Rtable_get_selection_count(table); }

/// Selected row at index, top to bottom; -1 outside the selection.
inline int table_get_selection(Rid table, int index) { return Rtable_get_selection(table, index); }

/// The selection as runs of consecutive rows, top to bottom: the
/// fast way to go through a large selection (select all of a million rows
/// is one range).
inline int table_get_selection_range_count(Rid table) { return Rtable_get_selection_range_count(table); }

/// The rows first..last (both included) of a range of the selection. Returns: R_FALSE outside the ranges.
inline int table_get_selection_range(Rid table, int index, int* first, int* last) { return Rtable_get_selection_range(table, index, first, last); }

/// Replaces the selection with one row. -1 selects nothing, including in multi-select mode.
inline void table_set_selected(Rid table, int row) { Rtable_set_selected(table, row); }

/// The selected row (-1: none). In multiple selection, the one
/// selected last, or else the first one; the selection changed callback
/// receives it.
inline int table_get_selected(Rid table) { return Rtable_get_selected(table); }

/// The row the keyboard is on: the selected row in single
/// selection; in multiple selection the row last clicked or reached with
/// the arrows, which Space toggles (it may be unselected). -1: none.
inline int table_get_current_row(Rid table) { return Rtable_get_current_row(table); }

inline void table_scroll_to_row(Rid table, int row) { Rtable_scroll_to_row(table, row); }

/// Sorts by a column (stored rows are moved); -1 shows no sorted column.
inline void table_sort(Rid table, int column, int descending) { Rtable_sort(table, column, descending); }

inline int table_get_sort_column(Rid table) { return Rtable_get_sort_column(table); }

inline int table_is_sort_descending(Rid table) { return Rtable_is_sort_descending(table); }

inline void table_set_header_visible(Rid table, int visible) { Rtable_set_header_visible(table, visible); }

inline void table_set_grid_lines(Rid table, int visible) { Rtable_set_grid_lines(table, visible); }

/// Every other row a little darker.
inline void table_set_striped(Rid table, int striped) { Rtable_set_striped(table, striped); }

inline void table_set_selection_changed_callback(Rid table, RTableEventCallback callback, void* user_data) { Rtable_set_selection_changed_callback(table, callback, user_data); }
inline void table_set_selection_changed_callback(Rid table, std::function<void(Rid, int)> callback) {
	Rtable_set_selection_changed_callback(table, [](Rid table, int row, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(table, row); }, detail::keep(table, 72, std::move(callback)));
}

/// Called on double click or Enter. This also fires the action of the widget.
inline void table_set_activated_callback(Rid table, RTableEventCallback callback, void* user_data) { Rtable_set_activated_callback(table, callback, user_data); }
inline void table_set_activated_callback(Rid table, std::function<void(Rid, int)> callback) {
	Rtable_set_activated_callback(table, [](Rid table, int row, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(table, row); }, detail::keep(table, 73, std::move(callback)));
}

inline void table_set_sort_callback(Rid table, RTableSortCallback callback, void* user_data) { Rtable_set_sort_callback(table, callback, user_data); }
inline void table_set_sort_callback(Rid table, std::function<void(Rid, int, int)> callback) {
	Rtable_set_sort_callback(table, [](Rid table, int column, int descending, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int)>*>(kept_))(table, column, descending); }, detail::keep(table, 74, std::move(callback)));
}

/// R_TRUE: the cells of the column are edited in place by the user (default R_FALSE).
inline void table_set_column_editable(Rid table, int column, int editable) { Rtable_set_column_editable(table, column, editable); }

inline int table_is_column_editable(Rid table, int column) { return Rtable_is_column_editable(table, column); }

inline void table_set_cell_edited_callback(Rid table, RTableCellEditedCallback callback, void* user_data) { Rtable_set_cell_edited_callback(table, callback, user_data); }
inline void table_set_cell_edited_callback(Rid table, std::function<int(Rid, int, int, const char*)> callback) {
	Rtable_set_cell_edited_callback(table, [](Rid table, int row, int column, const char* text, void* kept_) -> int { return (*static_cast<std::function<int(Rid, int, int, const char*)>*>(kept_))(table, row, column, text); }, detail::keep(table, 75, std::move(callback)));
}

/// Opens the editor on a cell, its text selected, as F2 does (the
/// row is selected and scrolled into view). Any column can be edited this
/// way, editable or not. Returns: R_TRUE when the editor is open.
inline int table_edit_cell(Rid table, int row, int column) { return Rtable_edit_cell(table, row, column); }

inline int table_is_editing(Rid table) { return Rtable_is_editing(table); }

/// Closes the editor: `commit` R_TRUE keeps the text (through the
/// cell edited callback), R_FALSE forgets it. Returns: R_FALSE when the text
/// was refused (the editor then stays open), R_TRUE otherwise.
inline int table_end_edit(Rid table, int commit) { return Rtable_end_edit(table, commit); }

/// The first `count` columns stay in place when the table scrolls
/// sideways; a thin shadow marks where the others pass under them. 0 (the
/// default): every column scrolls.
inline void table_set_frozen_columns(Rid table, int count) { Rtable_set_frozen_columns(table, count); }

inline int table_get_frozen_columns(Rid table) { return Rtable_get_frozen_columns(table); }

/// Text (default), check box or progress bar: how the cells of the
/// column are drawn from their texts. A check column is made editable (the
/// user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
/// only) and centered. For anything else, a cell color callback and the
/// texts are what the table offers: it draws no other widget in its cells.
inline void table_set_column_kind(Rid table, int column, RTableColumnKind kind) { Rtable_set_column_kind(table, column, kind); }

inline RTableColumnKind table_get_column_kind(Rid table, int column) { return Rtable_get_column_kind(table, column); }

/// A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked.
inline int table_is_cell_checked(Rid table, int row, int column) { return Rtable_is_cell_checked(table, row, column); }

/// Stored rows: writes "1" or "0" in the cell (no callback is called).
inline void table_set_cell_checked(Rid table, int row, int column, int checked) { Rtable_set_cell_checked(table, row, column, checked); }

/// Adds a node at the end of the children of `parent` (0: the top
/// level), with its cells separated by '|' as in Rtable_add_row (NULL:
/// empty). Returns: The number naming the node (> 0), or 0 on error.
inline int tree_table_add_node(Rid tree_table, int parent, const char* cells) { return Rtree_table_add_node(tree_table, parent, cells); }

/// Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last).
inline int tree_table_insert_node(Rid tree_table, int parent, int index, const char* cells) { return Rtree_table_insert_node(tree_table, parent, index, cells); }

/// Removes a node and every node under it.
inline void tree_table_remove_node(Rid tree_table, int node) { Rtree_table_remove_node(tree_table, node); }

/// Moves a node, with its subtree, among the children of `parent` at
/// `index` (-1: last). A node cannot go under itself. Returns: R_TRUE when moved.
inline int tree_table_move_node(Rid tree_table, int node, int parent, int index) { return Rtree_table_move_node(tree_table, node, parent, index); }

/// R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown.
inline int tree_table_is_node_valid(Rid tree_table, int node) { return Rtree_table_is_node_valid(tree_table, node); }

/// Stored nodes, shown or not (the root not counted).
inline int tree_table_get_node_count(Rid tree_table) { return Rtree_table_get_node_count(tree_table); }

/// The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown.
inline int tree_table_get_parent(Rid tree_table, int node) { return Rtree_table_get_parent(tree_table, node); }

/// Children of a node (0: the top-level nodes). Virtual: asks the application.
inline int tree_table_get_child_count(Rid tree_table, int node) { return Rtree_table_get_child_count(tree_table, node); }

/// The child of a node at `index`, or 0. Virtual: asks the application.
inline int tree_table_get_child(Rid tree_table, int node, int index) { return Rtree_table_get_child(tree_table, node, index); }

/// Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown.
inline int tree_table_get_depth(Rid tree_table, int node) { return Rtree_table_get_depth(tree_table, node); }

/// The text of a cell of a stored node, shown or not.
inline void tree_table_set_node_cell(Rid tree_table, int node, int column, const char* text) { Rtree_table_set_node_cell(tree_table, node, column, text); }

/// The text of a cell of a node (virtual: asks the application). "" for none.
inline const char* tree_table_get_node_cell(Rid tree_table, int node, int column) { return Rtree_table_get_node_cell(tree_table, node, column); }

/// An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none.
inline void tree_table_set_node_icon(Rid tree_table, int node, Rid texture) { Rtree_table_set_node_icon(tree_table, node, texture); }

inline Rid tree_table_get_node_icon(Rid tree_table, int node) { return Rtree_table_get_node_icon(tree_table, node); }

/// A stored node shows a chevron before it has children
/// (HasChildren="true"): opening it calls the expanded callback, where the
/// application adds them (now, or later when they are loaded).
inline void tree_table_set_node_has_children(Rid tree_table, int node, int has_children) { Rtree_table_set_node_has_children(tree_table, node, has_children); }

/// Opens or closes a node (a node inside a closed one keeps the state it is given).
inline void tree_table_set_expanded(Rid tree_table, int node, int expanded) { Rtree_table_set_expanded(tree_table, node, expanded); }

inline int tree_table_is_expanded(Rid tree_table, int node) { return Rtree_table_is_expanded(tree_table, node); }

/// Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it.
inline void tree_table_expand_all(Rid tree_table, int node) { Rtree_table_expand_all(tree_table, node); }

/// Closes a node and every node under it (0: the whole tree).
inline void tree_table_collapse_all(Rid tree_table, int node) { Rtree_table_collapse_all(tree_table, node); }

/// The node shown at a row, 0 for none.
inline int tree_table_get_row_node(Rid tree_table, int row) { return Rtree_table_get_row_node(tree_table, row); }

/// The row a node is shown at, -1 when it is inside a closed node (or does not exist).
inline int tree_table_get_node_row(Rid tree_table, int node) { return Rtree_table_get_node_row(tree_table, node); }

/// Opens the parents of a stored node and scrolls to it.
inline void tree_table_reveal_node(Rid tree_table, int node) { Rtree_table_reveal_node(tree_table, node); }

/// Reveals a node and makes it the selection (0: none); the selection callback is not called.
inline void tree_table_select_node(Rid tree_table, int node) { Rtree_table_select_node(tree_table, node); }

/// The node of the selected row (the last one clicked in multiple selection), 0 for none.
inline int tree_table_get_selected_node(Rid tree_table) { return Rtree_table_get_selected_node(tree_table); }

/// Called when the user or the application opens or closes a node (lazy loading).
inline void tree_table_set_expanded_callback(Rid tree_table, RTreeTableExpandCallback callback, void* user_data) { Rtree_table_set_expanded_callback(tree_table, callback, user_data); }
inline void tree_table_set_expanded_callback(Rid tree_table, std::function<void(Rid, int, int)> callback) {
	Rtree_table_set_expanded_callback(tree_table, [](Rid tree_table, int node, int expanded, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int)>*>(kept_))(tree_table, node, expanded); }, detail::keep(tree_table, 76, std::move(callback)));
}

/// Makes the tree virtual: the stored nodes are removed and the
/// application gives the tree with the callbacks, asked for the rows
/// drawn only. `has_children` may be NULL (the count is asked then).
/// `child_count` NULL makes the tree stored again, empty.
inline void tree_table_set_virtual(Rid tree_table, RTreeTableChildCountCallback child_count, RTreeTableChildCallback child, RTreeTableHasChildrenCallback has_children, RTreeTableNodeTextCallback cell_text, void* user_data) { Rtree_table_set_virtual(tree_table, child_count, child, has_children, cell_text, user_data); }
inline void tree_table_set_virtual(Rid tree_table, RTreeTableChildCountCallback child_count, RTreeTableChildCallback child, RTreeTableHasChildrenCallback has_children, std::function<const char*(Rid, int, int)> cell_text) {
	Rtree_table_set_virtual(tree_table, child_count, child, has_children, [](Rid tree_table, int node, int column, void* kept_) -> const char* { return (*static_cast<std::function<const char*(Rid, int, int)>*>(kept_))(tree_table, node, column); }, detail::keep(tree_table, 77, std::move(cell_text)));
}

/// Virtual tree: the icons of the nodes.
inline void tree_table_set_icon_callback(Rid tree_table, RTreeTableNodeIconCallback callback, void* user_data) { Rtree_table_set_icon_callback(tree_table, callback, user_data); }
inline void tree_table_set_icon_callback(Rid tree_table, std::function<Rid(Rid, int)> callback) {
	Rtree_table_set_icon_callback(tree_table, [](Rid tree_table, int node, void* kept_) -> Rid { return (*static_cast<std::function<Rid(Rid, int)>*>(kept_))(tree_table, node); }, detail::keep(tree_table, 78, std::move(callback)));
}

/// Virtual tree: the children of `node` changed (0: anything, after a
/// sort for instance). Their counts are asked again; the nodes that were
/// open stay open, found again by their numbers.
inline void tree_table_refresh(Rid tree_table, int node) { Rtree_table_refresh(tree_table, node); }

/// Vertical lines that join the children of a node (GuideLines="true").
inline void tree_table_set_guide_lines(Rid tree_table, int visible) { Rtree_table_set_guide_lines(tree_table, visible); }

inline int tree_table_get_guide_lines(Rid tree_table) { return Rtree_table_get_guide_lines(tree_table); }

/// Typing the first letters of a name goes to it (TypeSearch, on by default).
inline void tree_table_set_type_search(Rid tree_table, int enabled) { Rtree_table_set_type_search(tree_table, enabled); }

/// Sets the date (today when the picker is created). An invalid date is refused.
inline void date_picker_set_date(Rid date_picker, int year, int month, int day) { Rdate_picker_set_date(date_picker, year, month, day); }

inline void date_picker_get_date(Rid date_picker, int* year, int* month, int* day) { Rdate_picker_get_date(date_picker, year, month, day); }

/// The earliest and the latest dates that can be chosen; 0 for year leaves that side open.
inline void date_picker_set_range(Rid date_picker, int min_year, int min_month, int min_day, int max_year, int max_month, int max_day) { Rdate_picker_set_range(date_picker, min_year, min_month, min_day, max_year, max_month, max_day); }

/// 0 = Sunday (default), 1 = Monday...
inline void date_picker_set_first_day_of_week(Rid date_picker, int day) { Rdate_picker_set_first_day_of_week(date_picker, day); }

/// How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
/// of the month), MMM (its first three letters), dddd (the name of the day),
/// ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
inline void date_picker_set_format(Rid date_picker, const char* format) { Rdate_picker_set_format(date_picker, format); }

/// The date as the field shows it (valid until the next call).
inline const char* date_picker_get_text(Rid date_picker) { return Rdate_picker_get_text(date_picker); }

/// Opens or closes the calendar.
inline void date_picker_set_open(Rid date_picker, int open) { Rdate_picker_set_open(date_picker, open); }

inline int date_picker_is_open(Rid date_picker) { return Rdate_picker_is_open(date_picker); }

inline void date_picker_set_changed_callback(Rid date_picker, RDateChangedCallback callback, void* user_data) { Rdate_picker_set_changed_callback(date_picker, callback, user_data); }
inline void date_picker_set_changed_callback(Rid date_picker, std::function<void(Rid, int, int, int)> callback) {
	Rdate_picker_set_changed_callback(date_picker, [](Rid date_picker, int year, int month, int day, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int, int)>*>(kept_))(date_picker, year, month, day); }, detail::keep(date_picker, 79, std::move(callback)));
}

/// The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML.
inline void date_picker_set_time_zone(Rid date_picker, const char* zone) { Rdate_picker_set_time_zone(date_picker, zone); }

inline const char* date_picker_get_time_zone(Rid date_picker) { return Rdate_picker_get_time_zone(date_picker); }

/// Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker.
inline void date_picker_set_instant(Rid date_picker, double utc) { Rdate_picker_set_instant(date_picker, utc); }

/// The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to).
inline double date_picker_get_instant(Rid date_picker) { return Rdate_picker_get_instant(date_picker); }

/// One date (default) or a range of two. In the range mode the field
/// shows "first – last" in the Format of the picker (the placeholder while
/// there is no range) and the calendar shows two months unless
/// Rdate_picker_set_month_count says another number.
inline void date_picker_set_selection_mode(Rid date_picker, RDateSelectionMode mode) { Rdate_picker_set_selection_mode(date_picker, mode); }

inline RDateSelectionMode date_picker_get_selection_mode(Rid date_picker) { return Rdate_picker_get_selection_mode(date_picker); }

/// Sets the range (no callback is called): the ends are swapped if the
/// first is the later, and kept inside the bounds of Rdate_picker_set_range.
/// The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
inline void date_picker_set_selection(Rid date_picker, int start_year, int start_month, int start_day, int end_year, int end_month, int end_day) { Rdate_picker_set_selection(date_picker, start_year, start_month, start_day, end_year, end_month, end_day); }

/// The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL.
inline int date_picker_get_selection(Rid date_picker, int* start_year, int* start_month, int* start_day, int* end_year, int* end_month, int* end_day) { return Rdate_picker_get_selection(date_picker, start_year, start_month, start_day, end_year, end_month, end_day); }

/// No range any more: the field shows its placeholder.
inline void date_picker_clear_selection(Rid date_picker) { Rdate_picker_clear_selection(date_picker); }

/// The range as instants of the time zone of the picker: the first
/// instant of the first day, and the first instant of the day after the
/// last one (an end excluded, so that the range holds its last day whole).
/// R_FALSE (and zeros) when there is no range.
inline int date_picker_get_selection_instants(Rid date_picker, double* start_utc, double* end_utc) { return Rdate_picker_get_selection_instants(date_picker, start_utc, end_utc); }

inline void date_picker_set_selection_callback(Rid date_picker, RDateSelectionCallback callback, void* user_data) { Rdate_picker_set_selection_callback(date_picker, callback, user_data); }
inline void date_picker_set_selection_callback(Rid date_picker, std::function<void(Rid, int, int, int, int, int, int)> callback) {
	Rdate_picker_set_selection_callback(date_picker, [](Rid date_picker, int start_year, int start_month, int start_day, int end_year, int end_month, int end_day, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int, int, int, int, int)>*>(kept_))(date_picker, start_year, start_month, start_day, end_year, end_month, end_day); }, detail::keep(date_picker, 80, std::move(callback)));
}

/// The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML.
inline void date_picker_set_month_count(Rid date_picker, int months) { Rdate_picker_set_month_count(date_picker, months); }

/// The months the calendar shows (the default resolved).
inline int date_picker_get_month_count(Rid date_picker) { return Rdate_picker_get_month_count(date_picker); }

/// The fewest and the most days a range chosen by the user can have,
/// both ends counted (2 days = 1 night); 0: no limit. The days that would
/// break them cannot be clicked as the second end. MinDays, MaxDays in XML.
inline void date_picker_set_selection_limits(Rid date_picker, int min_days, int max_days) { Rdate_picker_set_selection_limits(date_picker, min_days, max_days); }

/// Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder).
inline void date_picker_set_placeholder(Rid date_picker, const char* text) { Rdate_picker_set_placeholder(date_picker, text); }

/// Adds a preset to the column at the left of the calendar: a click
/// chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
/// in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
inline void date_picker_add_preset(Rid date_picker, const char* label, int start_year, int start_month, int start_day, int end_year, int end_month, int end_day) { Rdate_picker_add_preset(date_picker, label, start_year, start_month, start_day, end_year, end_month, end_day); }

inline void date_picker_clear_presets(Rid date_picker) { Rdate_picker_clear_presets(date_picker); }

inline int date_picker_get_preset_count(Rid date_picker) { return Rdate_picker_get_preset_count(date_picker); }

inline void time_picker_set_time(Rid time_picker, int hour, int minute, int second) { Rtime_picker_set_time(time_picker, hour, minute, second); }

inline void time_picker_get_time(Rid time_picker, int* hour, int* minute, int* second) { Rtime_picker_get_time(time_picker, hour, minute, second); }

inline void time_picker_set_seconds_visible(Rid time_picker, int visible) { Rtime_picker_set_seconds_visible(time_picker, visible); }

/// Step of the minutes for the arrows and the wheel (default 1).
inline void time_picker_set_minute_step(Rid time_picker, int step) { Rtime_picker_set_minute_step(time_picker, step); }

inline void time_picker_set_changed_callback(Rid time_picker, RTimeChangedCallback callback, void* user_data) { Rtime_picker_set_changed_callback(time_picker, callback, user_data); }
inline void time_picker_set_changed_callback(Rid time_picker, std::function<void(Rid, int, int, int)> callback) {
	Rtime_picker_set_changed_callback(time_picker, [](Rid time_picker, int hour, int minute, int second, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int, int)>*>(kept_))(time_picker, hour, minute, second); }, detail::keep(time_picker, 81, std::move(callback)));
}

/// 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML.
inline void time_picker_set_clock(Rid time_picker, RClock clock) { Rtime_picker_set_clock(time_picker, clock); }

inline RClock time_picker_get_clock(Rid time_picker) { return Rtime_picker_get_clock(time_picker); }

/// The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call).
inline const char* time_picker_get_text(Rid time_picker) { return Rtime_picker_get_text(time_picker); }

/// The time zone of the time ("America/New_York", see
/// Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
/// unknown zone is refused. TimeZone="..." in XML.
inline void time_picker_set_time_zone(Rid time_picker, const char* zone) { Rtime_picker_set_time_zone(time_picker, zone); }

/// The zone set, "" for none.
inline const char* time_picker_get_time_zone(Rid time_picker) { return Rtime_picker_get_time_zone(time_picker); }

/// Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML.
inline void time_picker_set_time_zone_visible(Rid time_picker, int visible) { Rtime_picker_set_time_zone_visible(time_picker, visible); }

/// The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML.
inline void time_picker_set_date(Rid time_picker, int year, int month, int day) { Rtime_picker_set_date(time_picker, year, month, day); }

inline void time_picker_get_date(Rid time_picker, int* year, int* month, int* day) { Rtime_picker_get_date(time_picker, year, month, day); }

/// Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time.
inline void time_picker_set_instant(Rid time_picker, double utc) { Rtime_picker_set_instant(time_picker, utc); }

/// The instant the day and the time are in the zone. A time the
/// clocks skipped is moved forward, a time they repeated is the first
/// (see Rtimezone_from_local).
inline double time_picker_get_instant(Rid time_picker) { return Rtime_picker_get_instant(time_picker); }

/// Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now.
inline void toast_show(Rid toast, const char* text, double seconds) { Rtoast_show(toast, text, seconds); }

/// Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is).
inline void toast_show_kind(Rid toast, const char* text, RToastKind kind, double seconds) { Rtoast_show_kind(toast, text, kind, seconds); }

/// Hides the newest message shown; the next one waiting comes.
inline void toast_hide(Rid toast) { Rtoast_hide(toast); }

/// Hides every message, and forgets those waiting.
inline void toast_clear(Rid toast) { Rtoast_clear(toast); }

inline int toast_is_shown(Rid toast) { return Rtoast_is_shown(toast); }

/// Returns: The messages shown and waiting.
inline int toast_get_count(Rid toast) { return Rtoast_get_count(toast); }

/// Returns: The newest message shown (the last one, once hidden; the clicked one in the action callback).
inline const char* toast_get_text(Rid toast) { return Rtoast_get_text(toast); }

inline void toast_set_queue(Rid toast, RToastQueue queue) { Rtoast_set_queue(toast, queue); }

inline RToastQueue toast_get_queue(Rid toast) { return Rtoast_get_queue(toast); }

/// How many messages a R_TOAST_STACK shows at once (default 3).
inline void toast_set_max_visible(Rid toast, int count) { Rtoast_set_max_visible(toast, count); }

/// The kind of the next messages (and of the message shown, with R_TOAST_REPLACE).
inline void toast_set_kind(Rid toast, RToastKind kind) { Rtoast_set_kind(toast, kind); }

/// A button at the end of the next messages ("Undo"); NULL or "" removes it.
inline void toast_set_action_text(Rid toast, const char* text) { Rtoast_set_action_text(toast, text); }

inline void toast_set_action_callback(Rid toast, RToastCallback callback, void* user_data) { Rtoast_set_action_callback(toast, callback, user_data); }
inline void toast_set_action_callback(Rid toast, std::function<void(Rid)> callback) {
	Rtoast_set_action_callback(toast, [](Rid toast, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(toast); }, detail::keep(toast, 82, std::move(callback)));
}

/// Replaces the items: their texts separated by '|'.
inline void breadcrumb_set_items(Rid breadcrumb, const char* items) { Rbreadcrumb_set_items(breadcrumb, items); }

/// Returns: The index of the new item, at the end.
inline int breadcrumb_add_item(Rid breadcrumb, const char* text) { return Rbreadcrumb_add_item(breadcrumb, text); }

/// Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked.
inline void breadcrumb_truncate(Rid breadcrumb, int count) { Rbreadcrumb_truncate(breadcrumb, count); }

inline int breadcrumb_get_item_count(Rid breadcrumb) { return Rbreadcrumb_get_item_count(breadcrumb); }

inline const char* breadcrumb_get_item_text(Rid breadcrumb, int index) { return Rbreadcrumb_get_item_text(breadcrumb, index); }

inline void breadcrumb_set_clicked_callback(Rid breadcrumb, RBreadcrumbCallback callback, void* user_data) { Rbreadcrumb_set_clicked_callback(breadcrumb, callback, user_data); }
inline void breadcrumb_set_clicked_callback(Rid breadcrumb, std::function<void(Rid, int)> callback) {
	Rbreadcrumb_set_clicked_callback(breadcrumb, [](Rid breadcrumb, int index, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(breadcrumb, index); }, detail::keep(breadcrumb, 83, std::move(callback)));
}

/// The score, from 0 to the number of stars.
inline void rating_set_value(Rid rating, float value) { Rrating_set_value(rating, value); }

inline float rating_get_value(Rid rating) { return Rrating_get_value(rating); }

/// Number of stars (default 5, at most 20).
inline void rating_set_max(Rid rating, int max) { Rrating_set_max(rating, max); }

inline int rating_get_max(Rid rating) { return Rrating_get_max(rating); }

/// Half stars can be chosen (a whole star by default).
inline void rating_set_allow_half(Rid rating, int allow) { Rrating_set_allow_half(rating, allow); }

/// Shown only, the user cannot change it.
inline void rating_set_read_only(Rid rating, int read_only) { Rrating_set_read_only(rating, read_only); }

/// Size of a star (default 18).
inline void rating_set_star_size(Rid rating, float size) { Rrating_set_star_size(rating, size); }

inline void rating_set_changed_callback(Rid rating, RRatingChangedCallback callback, void* user_data) { Rrating_set_changed_callback(rating, callback, user_data); }
inline void rating_set_changed_callback(Rid rating, std::function<void(Rid, float)> callback) {
	Rrating_set_changed_callback(rating, [](Rid rating, float value, void* kept_) -> void { return (*static_cast<std::function<void(Rid, float)>*>(kept_))(rating, value); }, detail::keep(rating, 84, std::move(callback)));
}

inline void pagination_set_page_count(Rid pagination, int count) { Rpagination_set_page_count(pagination, count); }

inline int pagination_get_page_count(Rid pagination) { return Rpagination_get_page_count(pagination); }

inline void pagination_set_page(Rid pagination, int page) { Rpagination_set_page(pagination, page); }

inline int pagination_get_page(Rid pagination) { return Rpagination_get_page(pagination); }

/// Page numbers shown around the current one (default 1).
inline void pagination_set_siblings(Rid pagination, int siblings) { Rpagination_set_siblings(pagination, siblings); }

inline void pagination_set_changed_callback(Rid pagination, RPageChangedCallback callback, void* user_data) { Rpagination_set_changed_callback(pagination, callback, user_data); }
inline void pagination_set_changed_callback(Rid pagination, std::function<void(Rid, int)> callback) {
	Rpagination_set_changed_callback(pagination, [](Rid pagination, int page, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(pagination, page); }, detail::keep(pagination, 85, std::move(callback)));
}

inline void plot_set_title(Rid plot, const char* title) { Rplot_set_title(plot, title); }

inline const char* plot_get_title(Rid plot) { return Rplot_get_title(plot); }

/// Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index.
inline int plot_add_series(Rid plot, const char* name) { return Rplot_add_series(plot, name); }

inline void plot_remove_series(Rid plot, int series) { Rplot_remove_series(plot, series); }

/// Removes every series and every drag line.
inline void plot_clear(Rid plot) { Rplot_clear(plot); }

inline int plot_get_series_count(Rid plot) { return Rplot_get_series_count(plot); }

inline void plot_set_series_name(Rid plot, int series, const char* name) { Rplot_set_series_name(plot, series, name); }

inline const char* plot_get_series_name(Rid plot, int series) { return Rplot_get_series_name(plot, series); }

/// Replaces the points of a series with `count` points, copied.
/// x The X of the points, or NULL: 0, 1, 2...
/// y The Y of the points. NaN leaves a gap in the line.
inline void plot_set_series_data(Rid plot, int series, const double* x, const double* y, int count) { Rplot_set_series_data(plot, series, x, y, count); }

/// Adds points after those of a series (x NULL: numbered after the last one).
inline void plot_append_series_data(Rid plot, int series, const double* x, const double* y, int count) { Rplot_append_series_data(plot, series, x, y, count); }

/// Adds one point after those of a series.
inline void plot_add_point(Rid plot, int series, double x, double y) { Rplot_add_point(plot, series, x, y); }

inline void plot_clear_series_data(Rid plot, int series) { Rplot_clear_series_data(plot, series); }

inline int plot_get_point_count(Rid plot, int series) { return Rplot_get_point_count(plot, series); }

/// One point of a series. Returns R_FALSE when there is no such point.
inline int plot_get_point(Rid plot, int series, int index, double* x, double* y) { return Rplot_get_point(plot, series, index, x, y); }

/// Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default).
inline void plot_set_series_max_points(Rid plot, int series, int max) { Rplot_set_series_max_points(plot, series, max); }

/// The color of a series (by default the next one of a palette of ten).
inline void plot_set_series_color(Rid plot, int series, float r, float g, float b, float a) { Rplot_set_series_color(plot, series, r, g, b, a); }

/// How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width).
inline void plot_set_series_line(Rid plot, int series, RPlotLine line, float width) { Rplot_set_series_line(plot, series, line, width); }

/// The mark on each point and its radius (default none, 4; size 0 keeps the size).
inline void plot_set_series_marker(Rid plot, int series, RPlotMarker marker, float size) { Rplot_set_series_marker(plot, series, marker, size); }

/// Filled markers (the default) or only their outline.
inline void plot_set_series_marker_filled(Rid plot, int series, int filled) { Rplot_set_series_marker_filled(plot, series, filled); }

/// Draws the line in steps: along at the height of a point, then up or down to the next.
inline void plot_set_series_step(Rid plot, int series, int step) { Rplot_set_series_step(plot, series, step); }

/// Shades the area between the line and zero, at this opacity (0: none, the default).
inline void plot_set_series_fill(Rid plot, int series, float opacity) { Rplot_set_series_fill(plot, series, opacity); }

/// The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2.
inline void plot_set_series_axes(Rid plot, int series, RPlotAxis x_axis, RPlotAxis y_axis) { Rplot_set_series_axes(plot, series, x_axis, y_axis); }

/// Shows or hides a series (the user does it with a click on its name in the legend).
inline void plot_set_series_visible(Rid plot, int series, int visible) { Rplot_set_series_visible(plot, series, visible); }

inline int plot_is_series_visible(Rid plot, int series) { return Rplot_is_series_visible(plot, series); }

/// The name written along an axis.
inline void plot_set_axis_label(Rid plot, RPlotAxis axis, const char* label) { Rplot_set_axis_label(plot, axis, label); }

inline const char* plot_get_axis_label(Rid plot, RPlotAxis axis) { return Rplot_get_axis_label(plot, axis); }

inline void plot_set_axis_scale(Rid plot, RPlotAxis axis, RPlotScale scale) { Rplot_set_axis_scale(plot, axis, scale); }

inline RPlotScale plot_get_axis_scale(Rid plot, RPlotAxis axis) { return Rplot_get_axis_scale(plot, axis); }

/// R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1).
inline void plot_set_axis_linear_threshold(Rid plot, RPlotAxis axis, double threshold) { Rplot_set_axis_linear_threshold(plot, axis, threshold); }

/// Shows this range of an axis; the axis then stops following the data.
inline void plot_set_axis_range(Rid plot, RPlotAxis axis, double min, double max) { Rplot_set_axis_range(plot, axis, min, max); }

/// The range an axis shows now (after the user moved or zoomed it).
inline void plot_get_axis_range(Rid plot, RPlotAxis axis, double* min, double* max) { Rplot_get_axis_range(plot, axis, min, max); }

/// The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again).
inline void plot_set_axis_auto_fit(Rid plot, RPlotAxis axis, int auto_fit) { Rplot_set_axis_auto_fit(plot, axis, auto_fit); }

inline int plot_is_axis_auto_fit(Rid plot, RPlotAxis axis) { return Rplot_is_axis_auto_fit(plot, axis); }

/// How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks.
inline void plot_set_axis_format(Rid plot, RPlotAxis axis, const char* format) { Rplot_set_axis_format(plot, axis, format); }

/// 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default).
inline void plot_set_axis_visible(Rid plot, RPlotAxis axis, int visible) { Rplot_set_axis_visible(plot, axis, visible); }

/// Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y).
inline void plot_set_axis_grid(Rid plot, RPlotAxis axis, int grid) { Rplot_set_axis_grid(plot, axis, grid); }

/// The values grow the other way (to the left, or down).
inline void plot_set_axis_inverted(Rid plot, RPlotAxis axis, int inverted) { Rplot_set_axis_inverted(plot, axis, inverted); }

/// The user cannot move or zoom this axis (the application still can).
inline void plot_set_axis_locked(Rid plot, RPlotAxis axis, int locked) { Rplot_set_axis_locked(plot, axis, locked); }

/// Fits every axis that is not locked to the data, and has them follow it again (what a double click does).
inline void plot_fit(Rid plot) { Rplot_fit(plot); }

/// Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT).
inline void plot_set_legend(Rid plot, RPlotLegend legend) { Rplot_set_legend(plot, legend); }

/// Lines across the data through the pointer.
inline void plot_set_crosshair(Rid plot, int crosshair) { Rplot_set_crosshair(plot, crosshair); }

/// The coordinates of the pointer in a corner of the data (on by default).
inline void plot_set_mouse_text(Rid plot, int shown) { Rplot_set_mouse_text(plot, shown); }

/// The values of the point under the pointer, written next to it (on by default).
inline void plot_set_tooltips(Rid plot, int shown) { Rplot_set_tooltips(plot, shown); }

/// Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data.
inline int plot_get_mouse_position(Rid plot, double* x, double* y) { return Rplot_get_mouse_position(plot, x, y); }

/// Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner.
inline void plot_data_to_point(Rid plot, double x, double y, float* point_x, float* point_y) { Rplot_data_to_point(plot, x, y, point_x, point_y); }

/// The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner.
inline void plot_point_to_data(Rid plot, float point_x, float point_y, double* x, double* y) { Rplot_point_to_data(plot, point_x, point_y, x, y); }

/// Adds a line across the data that the user drags: vertical at an X
/// (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
/// Its value is written on it, after `label` (may be NULL). Returns its index.
inline int plot_add_drag_line(Rid plot, RPlotAxis axis, double value, const char* label) { return Rplot_add_drag_line(plot, axis, value, label); }

inline void plot_remove_drag_line(Rid plot, int line) { Rplot_remove_drag_line(plot, line); }

inline int plot_get_drag_line_count(Rid plot) { return Rplot_get_drag_line_count(plot); }

inline void plot_set_drag_line_value(Rid plot, int line, double value) { Rplot_set_drag_line_value(plot, line, value); }

inline double plot_get_drag_line_value(Rid plot, int line) { return Rplot_get_drag_line_value(plot, line); }

/// The color of a drag line (by default the accent of the theme).
inline void plot_set_drag_line_color(Rid plot, int line, float r, float g, float b, float a) { Rplot_set_drag_line_color(plot, line, r, g, b, a); }

inline void plot_set_view_changed_callback(Rid plot, RPlotViewCallback callback, void* user_data) { Rplot_set_view_changed_callback(plot, callback, user_data); }
inline void plot_set_view_changed_callback(Rid plot, std::function<void(Rid)> callback) {
	Rplot_set_view_changed_callback(plot, [](Rid plot, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(plot); }, detail::keep(plot, 86, std::move(callback)));
}

inline void plot_set_drag_line_callback(Rid plot, RPlotDragLineCallback callback, void* user_data) { Rplot_set_drag_line_callback(plot, callback, user_data); }
inline void plot_set_drag_line_callback(Rid plot, std::function<void(Rid, int, double)> callback) {
	Rplot_set_drag_line_callback(plot, [](Rid plot, int line, double value, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, double)>*>(kept_))(plot, line, value); }, detail::keep(plot, 87, std::move(callback)));
}

inline void plot_set_series_toggled_callback(Rid plot, RPlotSeriesCallback callback, void* user_data) { Rplot_set_series_toggled_callback(plot, callback, user_data); }
inline void plot_set_series_toggled_callback(Rid plot, std::function<void(Rid, int, int)> callback) {
	Rplot_set_series_toggled_callback(plot, [](Rid plot, int series, int visible, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int)>*>(kept_))(plot, series, visible); }, detail::keep(plot, 88, std::move(callback)));
}

/// A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie).
inline Rid chart_create(RChartKind kind) { return Rchart_create(kind); }

inline void chart_set_kind(Rid chart, RChartKind kind) { Rchart_set_kind(chart, kind); }

inline RChartKind chart_get_kind(Rid chart) { return Rchart_get_kind(chart); }

/// The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers).
inline void chart_set_title(Rid chart, const char* title) { Rchart_set_title(chart, title); }

inline const char* chart_get_title(Rid chart) { return Rchart_get_title(chart); }

/// How the values are written (the gauge, the middle of a donut, what
/// the pointer shows): a printf format for one double with its unit, "%.0f%%",
/// "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
inline void chart_set_format(Rid chart, const char* format) { Rchart_set_format(chart, format); }

/// The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent).
inline void chart_set_color(Rid chart, float r, float g, float b, float a) { Rchart_set_color(chart, r, g, b, a); }

/// The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default).
inline void chart_set_legend(Rid chart, int shown) { Rchart_set_legend(chart, shown); }

/// Removes the slices, the bands, the grid and the values.
inline void chart_clear(Rid chart) { Rchart_clear(chart); }

/// What is under the pointer: a slice, a point of a sparkline, or a
/// cell of a heatmap as row * columns + column; -1 for nothing.
inline int chart_get_hovered(Rid chart) { return Rchart_get_hovered(chart); }

/// Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid.
inline int chart_add_slice(Rid chart, const char* label, double value) { return Rchart_add_slice(chart, label, value); }

inline void chart_remove_slice(Rid chart, int slice) { Rchart_remove_slice(chart, slice); }

inline int chart_get_slice_count(Rid chart) { return Rchart_get_slice_count(chart); }

inline void chart_set_slice_value(Rid chart, int slice, double value) { Rchart_set_slice_value(chart, slice, value); }

inline double chart_get_slice_value(Rid chart, int slice) { return Rchart_get_slice_value(chart, slice); }

inline void chart_set_slice_label(Rid chart, int slice, const char* label) { Rchart_set_slice_label(chart, slice, label); }

inline const char* chart_get_slice_label(Rid chart, int slice) { return Rchart_get_slice_label(chart, slice); }

/// The color of a slice; an alpha of 0 gives it back its color of the palette.
inline void chart_set_slice_color(Rid chart, int slice, float r, float g, float b, float a) { Rchart_set_slice_color(chart, slice, r, g, b, a); }

/// The sum of the values of the slices.
inline double chart_get_total(Rid chart) { return Rchart_get_total(chart); }

/// The slice lifted as selected, or -1 for none (the user selects one with a click).
inline void chart_set_selected(Rid chart, int slice) { Rchart_set_selected(chart, slice); }

inline int chart_get_selected(Rid chart) { return Rchart_get_selected(chart); }

/// The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62).
inline void chart_set_hole(Rid chart, float ratio) { Rchart_set_hole(chart, ratio); }

/// What the middle of a donut shows when the pointer is not over a
/// slice: `text` in large (NULL or "": the total) over `caption` in small
/// (NULL or "": none).
inline void chart_set_center_text(Rid chart, const char* text, const char* caption) { Rchart_set_center_text(chart, text, caption); }

inline void chart_set_slice_clicked_callback(Rid chart, RChartSliceCallback callback, void* user_data) { Rchart_set_slice_clicked_callback(chart, callback, user_data); }
inline void chart_set_slice_clicked_callback(Rid chart, std::function<void(Rid, int, int)> callback) {
	Rchart_set_slice_clicked_callback(chart, [](Rid chart, int slice, int selected, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int)>*>(kept_))(chart, slice, selected); }, detail::keep(chart, 89, std::move(callback)));
}

/// The range of a gauge (default 0 to 100), and a fixed range for the
/// colors of a heatmap and the height of a sparkline, which otherwise follow
/// their values. min == max goes back to these defaults.
inline void chart_set_range(Rid chart, double min, double max) { Rchart_set_range(chart, min, max); }

/// The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline).
inline void chart_get_range(Rid chart, double* min, double* max) { Rchart_get_range(chart, min, max); }

/// The value of a gauge, kept within its range when drawn.
inline void chart_set_value(Rid chart, double value) { Rchart_set_value(chart, value); }

inline double chart_get_value(Rid chart) { return Rchart_get_value(chart); }

/// Colors a part of the range of a gauge (an alpha of 0: the success,
/// warning and danger colors of the theme, one after the other). The arc
/// takes the color of the band its value is in. Returns the index of the band.
inline int chart_add_band(Rid chart, double from, double to, float r, float g, float b, float a) { return Rchart_add_band(chart, from, to, r, g, b, a); }

inline void chart_clear_bands(Rid chart) { Rchart_clear_bands(chart); }

inline int chart_get_band_count(Rid chart) { return Rchart_get_band_count(chart); }

/// The cells of a heatmap: `rows` x `columns` values, row after row,
/// copied (NULL: all 0). NaN leaves a cell empty.
inline void chart_set_grid(Rid chart, int rows, int columns, const float* values) { Rchart_set_grid(chart, rows, columns, values); }

inline int chart_get_row_count(Rid chart) { return Rchart_get_row_count(chart); }

inline int chart_get_column_count(Rid chart) { return Rchart_get_column_count(chart); }

inline void chart_set_cell(Rid chart, int row, int column, float value) { Rchart_set_cell(chart, row, column, value); }

inline float chart_get_cell(Rid chart, int row, int column) { return Rchart_get_cell(chart, row, column); }

/// The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left).
inline void chart_set_row_labels(Rid chart, const char* labels) { Rchart_set_row_labels(chart, labels); }

/// The names of the columns, separated by '|' (shown over them, as many as fit).
inline void chart_set_column_labels(Rid chart, const char* labels) { Rchart_set_column_labels(chart, labels); }

/// The name of a row or of a column, "" when it has none.
inline const char* chart_get_row_label(Rid chart, int row) { return Rchart_get_row_label(chart, row); }

inline const char* chart_get_column_label(Rid chart, int column) { return Rchart_get_column_label(chart, column); }

/// The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent).
inline void chart_set_color_scale(Rid chart, float low_r, float low_g, float low_b, float low_a, float high_r, float high_g, float high_b, float high_a) { Rchart_set_color_scale(chart, low_r, low_g, low_b, low_a, high_r, high_g, high_b, high_a); }

inline void chart_set_cell_clicked_callback(Rid chart, RChartCellCallback callback, void* user_data) { Rchart_set_cell_clicked_callback(chart, callback, user_data); }
inline void chart_set_cell_clicked_callback(Rid chart, std::function<void(Rid, int, int, float)> callback) {
	Rchart_set_cell_clicked_callback(chart, [](Rid chart, int row, int column, float value, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int, float)>*>(kept_))(chart, row, column, value); }, detail::keep(chart, 90, std::move(callback)));
}

/// The values of a sparkline, copied. NaN leaves a gap.
inline void chart_set_values(Rid chart, const float* values, int count) { Rchart_set_values(chart, values, count); }

/// Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them).
inline void chart_push_value(Rid chart, float value, int max_count) { Rchart_push_value(chart, value, max_count); }

inline int chart_get_value_count(Rid chart) { return Rchart_get_value_count(chart); }

inline float chart_get_value_at(Rid chart, int index) { return Rchart_get_value_at(chart, index); }

/// Shades the area under the line of a sparkline (on by default).
inline void chart_set_fill(Rid chart, int fill) { Rchart_set_fill(chart, fill); }

/// A dot on the last value of a sparkline (on by default).
inline void chart_set_marker(Rid chart, int shown) { Rchart_set_marker(chart, shown); }

/// R_TRUE when PDFium can be loaded (it is, the first time this is asked).
inline int pdf_is_available() { return Rpdf_is_available(); }

/// Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
/// cannot: Rpdf_view_get_status tells why (a password is needed, not a
/// PDF, no PDFium). The view then shows that instead of pages.
inline int pdf_view_load_file(Rid view, const char* path, const char* password) { return Rpdf_view_load_file(view, path, password); }

/// Same as Rpdf_view_load_file, from bytes in memory (copied).
inline int pdf_view_load_memory(Rid view, const char* data, size_t data_size, const char* password) { return Rpdf_view_load_memory(view, data, data_size, password); }

/// Closes the document: the view is empty.
inline void pdf_view_close(Rid view) { Rpdf_view_close(view); }

inline RPdfStatus pdf_view_get_status(Rid view) { return Rpdf_view_get_status(view); }

inline int pdf_view_get_page_count(Rid view) { return Rpdf_view_get_page_count(view); }

/// Size of a page in points (1/72 inch), as it is shown (its rotation applied).
inline void pdf_view_get_page_size(Rid view, int page, float* width, float* height) { Rpdf_view_get_page_size(view, page, width, height); }

/// Scrolls to the top of a page; it becomes the current page.
inline void pdf_view_set_page(Rid view, int page) { Rpdf_view_set_page(view, page); }

/// The current page: the one a third down the view.
inline int pdf_view_get_page(Rid view) { return Rpdf_view_get_page(view); }

/// A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE.
inline void pdf_view_set_zoom(Rid view, float zoom) { Rpdf_view_set_zoom(view, zoom); }

/// The zoom the pages show at, the one a fit gives included.
inline float pdf_view_get_zoom(Rid view) { return Rpdf_view_get_zoom(view); }

inline void pdf_view_set_fit(Rid view, RPdfFit fit) { Rpdf_view_set_fit(view, fit); }

inline RPdfFit pdf_view_get_fit(Rid view) { return Rpdf_view_get_fit(view); }

/// The title of the document (its information), "" when it has none.
inline const char* pdf_view_get_title(Rid view) { return Rpdf_view_get_title(view); }

/// The text of a page (UTF-8), to search it or copy it. Valid until
/// the next call for this view.
inline const char* pdf_view_get_page_text(Rid view, int page) { return Rpdf_view_get_page_text(view, page); }

inline void pdf_view_set_page_changed_callback(Rid view, RPdfPageChangedCallback callback, void* user_data) { Rpdf_view_set_page_changed_callback(view, callback, user_data); }
inline void pdf_view_set_page_changed_callback(Rid view, std::function<void(Rid, int)> callback) {
	Rpdf_view_set_page_changed_callback(view, [](Rid view, int page, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(view, page); }, detail::keep(view, 91, std::move(callback)));
}

inline Rid carousel_create() { return Rcarousel_create(); }

/// Shows a page, gliding to it when `animated` (and the animations
/// are on), at once otherwise. The page changed callback is not called.
inline void carousel_set_page(Rid carousel, int page, int animated) { Rcarousel_set_page(carousel, page, animated); }

/// The page shown, -1 when the carousel has none.
inline int carousel_get_page(Rid carousel) { return Rcarousel_get_page(carousel); }

/// Its children.
inline int carousel_get_page_count(Rid carousel) { return Rcarousel_get_page_count(carousel); }

/// Glides to the next / previous page; nothing at the last / first one unless it loops.
inline void carousel_next(Rid carousel) { Rcarousel_next(carousel); }

inline void carousel_prev(Rid carousel) { Rcarousel_prev(carousel); }

/// R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE).
inline void carousel_set_loop(Rid carousel, int loop) { Rcarousel_set_loop(carousel, loop); }

inline int carousel_get_loop(Rid carousel) { return Rcarousel_get_loop(carousel); }

/// Goes to the next page by itself every `seconds` (0: never, the
/// default); after the last page it comes back to the first. It waits
/// while the pointer is on the carousel, while the pages are dragged and
/// while the keyboard is in it; a page chosen by the user starts the
/// interval again.
inline void carousel_set_autoplay(Rid carousel, double seconds) { Rcarousel_set_autoplay(carousel, seconds); }

inline double carousel_get_autoplay(Rid carousel) { return Rcarousel_get_autoplay(carousel); }

/// The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE).
inline void carousel_set_indicators_visible(Rid carousel, int visible) { Rcarousel_set_indicators_visible(carousel, visible); }

inline int carousel_get_indicators_visible(Rid carousel) { return Rcarousel_get_indicators_visible(carousel); }

/// The previous / next buttons shown while the pointer is on the carousel (default R_TRUE).
inline void carousel_set_arrows_visible(Rid carousel, int visible) { Rcarousel_set_arrows_visible(carousel, visible); }

inline int carousel_get_arrows_visible(Rid carousel) { return Rcarousel_get_arrows_visible(carousel); }

/// R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other.
inline void carousel_set_orientation(Rid carousel, ROrientation orientation) { Rcarousel_set_orientation(carousel, orientation); }

inline ROrientation carousel_get_orientation(Rid carousel) { return Rcarousel_get_orientation(carousel); }

inline void carousel_set_page_changed_callback(Rid carousel, RCarouselPageChangedCallback callback, void* user_data) { Rcarousel_set_page_changed_callback(carousel, callback, user_data); }
inline void carousel_set_page_changed_callback(Rid carousel, std::function<void(Rid, int)> callback) {
	Rcarousel_set_page_changed_callback(carousel, [](Rid carousel, int page, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(carousel, page); }, detail::keep(carousel, 92, std::move(callback)));
}

/// Prints the document shown (see Rpdf_print); the job is named after its title.
inline int pdf_view_print(Rid view, const RPdfPrintDesc* desc) { return Rpdf_view_print(view, desc); }

inline Rid map_view_create() { return Rmap_view_create(); }

/// Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps.
inline void map_view_set_center(Rid map, double latitude, double longitude) { Rmap_view_set_center(map, latitude, longitude); }

/// The place at the middle of the map (longitude from -180 to 180).
inline void map_view_get_center(Rid map, double* latitude, double* longitude) { Rmap_view_get_center(map, latitude, longitude); }

/// The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed.
inline void map_view_set_zoom(Rid map, double zoom) { Rmap_view_set_zoom(map, zoom); }

inline double map_view_get_zoom(Rid map) { return Rmap_view_get_zoom(map); }

/// The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range.
inline void map_view_set_zoom_range(Rid map, double min_zoom, double max_zoom) { Rmap_view_set_zoom_range(map, min_zoom, max_zoom); }

inline void map_view_get_zoom_range(Rid map, double* min_zoom, double* max_zoom) { Rmap_view_get_zoom_range(map, min_zoom, max_zoom); }

/// Glides to a place and a zoom (at once when animations are off).
inline void map_view_animate_to(Rid map, double latitude, double longitude, double zoom) { Rmap_view_animate_to(map, latitude, longitude, zoom); }

/// The place at a point of the widget.
inline void map_view_screen_to_latlon(Rid map, float x, float y, double* latitude, double* longitude) { Rmap_view_screen_to_latlon(map, x, y, latitude, longitude); }

/// Where a place is in the widget (of the copies of the world side by side, the one nearest the middle).
inline void map_view_latlon_to_screen(Rid map, double latitude, double longitude, float* x, float* y) { Rmap_view_latlon_to_screen(map, latitude, longitude, x, y); }

/// Called once for each tile the map needs. Answer with
/// Rmap_view_set_tile, Rmap_view_set_tile_data or Rmap_view_set_tile_failed,
/// at once or later. Setting it forgets the tiles of the previous source.
inline void map_view_set_tile_callback(Rid map, RMapTileCallback callback, void* user_data) { Rmap_view_set_tile_callback(map, callback, user_data); }
inline void map_view_set_tile_callback(Rid map, std::function<void(Rid, int, int, int)> callback) {
	Rmap_view_set_tile_callback(map, [](Rid map, int z, int x, int y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int, int)>*>(kept_))(map, z, x, y); }, detail::keep(map, 93, std::move(callback)));
}

/// Called when a tile asked for and not answered yet is no longer wanted (the user went elsewhere). Optional.
inline void map_view_set_tile_cancel_callback(Rid map, RMapTileCallback callback, void* user_data) { Rmap_view_set_tile_cancel_callback(map, callback, user_data); }
inline void map_view_set_tile_cancel_callback(Rid map, std::function<void(Rid, int, int, int)> callback) {
	Rmap_view_set_tile_cancel_callback(map, [](Rid map, int z, int x, int y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, int, int)>*>(kept_))(map, z, x, y); }, detail::keep(map, 94, std::move(callback)));
}

/// The pixels of a tile: `width` x `height` RGBA8, tightly packed
/// (they are copied; any size, shown at the tile size). Thread-safe: from
/// another thread it is applied on the UI thread during the next frame.
inline void map_view_set_tile(Rid map, int z, int x, int y, const uint8_t* rgba, int width, int height) { Rmap_view_set_tile(map, z, x, y, rgba, width, height); }

/// A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe.
inline void map_view_set_tile_data(Rid map, int z, int x, int y, const void* data, size_t data_size) { Rmap_view_set_tile_data(map, z, x, y, data, data_size); }

/// There is no such tile: the coarser one stays shown in its place. Thread-safe.
inline void map_view_set_tile_failed(Rid map, int z, int x, int y) { Rmap_view_set_tile_failed(map, z, x, y); }

/// Reads the tiles from files instead of asking for them: a path
/// where {z}, {x} and {y} are replaced ({-y}: the row counted from the
/// south, as in TMS and MBTiles). The files are read and decoded on a
/// worker thread; a missing file is a tile that failed. NULL or "": the
/// tile callback again. Local files only.
inline void map_view_set_tile_path(Rid map, const char* path_template) { Rmap_view_set_tile_path(map, path_template); }

inline const char* map_view_get_tile_path(Rid map) { return Rmap_view_get_tile_path(map); }

/// Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger.
inline void map_view_set_tile_size(Rid map, int size) { Rmap_view_set_tile_size(map, size); }

inline int map_view_get_tile_size(Rid map) { return Rmap_view_get_tile_size(map); }

/// Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are always kept.
inline void map_view_set_cache_size(Rid map, size_t bytes) { Rmap_view_set_cache_size(map, bytes); }

/// Memory the decoded tiles take now, in bytes.
inline size_t map_view_get_cache_usage(Rid map) { return Rmap_view_get_cache_usage(map); }

/// Forgets every tile (they are asked for again): the tiles of the source changed.
inline void map_view_clear_tiles(Rid map) { Rmap_view_clear_tiles(map); }

inline RMapTileState map_view_get_tile_state(Rid map, int z, int x, int y) { return Rmap_view_get_tile_state(map, z, x, y); }

/// Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1.
inline int map_view_add_marker(Rid map, double latitude, double longitude, const char* label) { return Rmap_view_add_marker(map, latitude, longitude, label); }

inline void map_view_remove_marker(Rid map, int marker) { Rmap_view_remove_marker(map, marker); }

inline void map_view_clear_markers(Rid map) { Rmap_view_clear_markers(map); }

inline int map_view_get_marker_count(Rid map) { return Rmap_view_get_marker_count(map); }

inline void map_view_set_marker_position(Rid map, int marker, double latitude, double longitude) { Rmap_view_set_marker_position(map, marker, latitude, longitude); }

inline void map_view_set_marker_label(Rid map, int marker, const char* label) { Rmap_view_set_marker_label(map, marker, label); }

/// The color of a pin (by default the accent of the theme).
inline void map_view_set_marker_color(Rid map, int marker, float r, float g, float b, float a) { Rmap_view_set_marker_color(map, marker, r, g, b, a); }

inline void map_view_set_marker_clicked_callback(Rid map, RMapMarkerCallback callback, void* user_data) { Rmap_view_set_marker_clicked_callback(map, callback, user_data); }
inline void map_view_set_marker_clicked_callback(Rid map, std::function<void(Rid, int)> callback) {
	Rmap_view_set_marker_clicked_callback(map, [](Rid map, int marker, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(map, marker); }, detail::keep(map, 95, std::move(callback)));
}

inline void map_view_set_view_changed_callback(Rid map, RMapViewCallback callback, void* user_data) { Rmap_view_set_view_changed_callback(map, callback, user_data); }
inline void map_view_set_view_changed_callback(Rid map, std::function<void(Rid, double, double, double)> callback) {
	Rmap_view_set_view_changed_callback(map, [](Rid map, double latitude, double longitude, double zoom, void* kept_) -> void { return (*static_cast<std::function<void(Rid, double, double, double)>*>(kept_))(map, latitude, longitude, zoom); }, detail::keep(map, 96, std::move(callback)));
}

/// A line written in the bottom right corner: the credit most tile
/// licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
inline void map_view_set_attribution(Rid map, const char* text) { Rmap_view_set_attribution(map, text); }

inline const char* map_view_get_attribution(Rid map) { return Rmap_view_get_attribution(map); }

/// Returns: R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system).
inline int system_web_view_is_supported() { return Rsystem_web_view_is_supported(); }

inline Rid system_web_view_create() { return Rsystem_web_view_create(); }

/// Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder.
inline void system_web_view_load_url(Rid view, const char* url) { Rsystem_web_view_load_url(view, url); }

/// Shows a file of the computer (an .html file, and what it refers to in its folder).
inline void system_web_view_load_file(Rid view, const char* path) { Rsystem_web_view_load_file(view, path); }

/// Shows HTML given as text.
/// base_url Where the relative addresses of the text are looked
/// for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
inline void system_web_view_load_html(Rid view, const char* html, const char* base_url) { Rsystem_web_view_load_html(view, html, base_url); }

inline void system_web_view_reload(Rid view) { Rsystem_web_view_reload(view); }

inline void system_web_view_stop(Rid view) { Rsystem_web_view_stop(view); }

inline void system_web_view_go_back(Rid view) { Rsystem_web_view_go_back(view); }

inline void system_web_view_go_forward(Rid view) { Rsystem_web_view_go_forward(view); }

inline int system_web_view_can_go_back(Rid view) { return Rsystem_web_view_can_go_back(view); }

inline int system_web_view_can_go_forward(Rid view) { return Rsystem_web_view_can_go_forward(view); }

/// Returns: The address of the page shown (the one asked for, where unsupported). Valid until it changes.
inline const char* system_web_view_get_url(Rid view) { return Rsystem_web_view_get_url(view); }

/// Returns: The title of the page, "" when it has none. Valid until it changes.
inline const char* system_web_view_get_title(Rid view) { return Rsystem_web_view_get_title(view); }

inline int system_web_view_is_loading(Rid view) { return Rsystem_web_view_is_loading(view); }

/// Returns: Why the last page could not be shown, or "" when all is well.
inline const char* system_web_view_get_error(Rid view) { return Rsystem_web_view_get_error(view); }

/// Runs JavaScript in the page; the value of its last statement is
/// the result. If it is a promise, the result is what the promise
/// resolves to. The callback (may be NULL) always comes later, never
/// during this call.
inline void system_web_view_run_javascript(Rid view, const char* script, RSystemWebViewResultCallback callback, void* user_data) { Rsystem_web_view_run_javascript(view, script, callback, user_data); }
inline void system_web_view_run_javascript(Rid view, const char* script, std::function<void(Rid, const char*, const char*)> callback) {
	Rsystem_web_view_run_javascript(view, script, [](Rid view, const char* result, const char* error, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*, const char*)>*>(kept_))(view, result, error); }, detail::keep(view, 97, std::move(callback)));
}

inline void system_web_view_set_message_callback(Rid view, RSystemWebViewMessageCallback callback, void* user_data) { Rsystem_web_view_set_message_callback(view, callback, user_data); }
inline void system_web_view_set_message_callback(Rid view, std::function<void(Rid, const char*)> callback) {
	Rsystem_web_view_set_message_callback(view, [](Rid view, const char* message, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(view, message); }, detail::keep(view, 98, std::move(callback)));
}

/// Called when something happens in the page. The action of the
/// widget (Rwidget_set_action, OnChanged in XML) is fired as well each
/// time the address changes.
inline void system_web_view_set_event_callback(Rid view, RSystemWebViewEventCallback callback, void* user_data) { Rsystem_web_view_set_event_callback(view, callback, user_data); }
inline void system_web_view_set_event_callback(Rid view, std::function<void(Rid, RSystemWebViewEvent)> callback) {
	Rsystem_web_view_set_event_callback(view, [](Rid view, RSystemWebViewEvent event, void* kept_) -> void { return (*static_cast<std::function<void(Rid, RSystemWebViewEvent)>*>(kept_))(view, event); }, detail::keep(view, 99, std::move(callback)));
}

/// The view of the system, to go further than these functions:
/// a WKWebView* on macOS and iOS, an ICoreWebView2* on Windows (NULL
/// until WebView2 has made the view, a moment after it is created). NULL
/// where unsupported.
inline void* system_web_view_get_native_handle(Rid view) { return Rsystem_web_view_get_native_handle(view); }

/// Returns: R_TRUE when the system can play media here (the framework is there).
inline int media_is_supported() { return Rmedia_is_supported(); }

/// Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none.
inline const char* media_get_backend_name() { return Rmedia_get_backend_name(); }

/// A player with nothing loaded, for sound or for pictures drawn by the application.
inline Rid media_player_create() { return Rmedia_player_create(); }

/// Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it).
inline void media_player_destroy(Rid player) { Rmedia_player_destroy(player); }

/// Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended).
inline int media_player_is_valid(Rid player) { return Rmedia_player_is_valid(player); }

/// Opens a file; it is then paused at its start (R_MEDIA_LOADING,
/// then R_MEDIA_PAUSED). What was loaded before is stopped.
/// Returns: R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
inline int media_player_load_file(Rid player, const char* path) { return Rmedia_player_load_file(player, path); }

/// Opens an address ("https://...", "file:///..."), where the system streams it.
inline int media_player_load_url(Rid player, const char* url) { return Rmedia_player_load_url(player, url); }

/// Stops and lets go of what is loaded (R_MEDIA_EMPTY).
inline void media_player_close(Rid player) { Rmedia_player_close(player); }

/// Returns: The file or address loaded, "" when none.
inline const char* media_player_get_source(Rid player) { return Rmedia_player_get_source(player); }

/// Plays. While it loads, it plays as soon as it can; at its end, it starts again.
inline void media_player_play(Rid player) { Rmedia_player_play(player); }

inline void media_player_pause(Rid player) { Rmedia_player_pause(player); }

/// Pauses and goes back to the start.
inline void media_player_stop(Rid player) { Rmedia_player_stop(player); }

/// Goes to a time, in seconds from the start (playing or paused, it stays so).
inline void media_player_seek(Rid player, double seconds) { Rmedia_player_seek(player, seconds); }

inline RMediaState media_player_get_state(Rid player) { return Rmedia_player_get_state(player); }

/// Returns: Seconds from the start.
inline double media_player_get_position(Rid player) { return Rmedia_player_get_position(player); }

/// Returns: Seconds; 0 while it loads, and for a live stream.
inline double media_player_get_duration(Rid player) { return Rmedia_player_get_duration(player); }

/// Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels.
inline int media_player_get_video_size(Rid player, int* width, int* height) { return Rmedia_player_get_video_size(player, width, height); }

inline int media_player_has_audio(Rid player) { return Rmedia_player_has_audio(player); }

/// Returns: Why it cannot be played, "" when all is well.
inline const char* media_player_get_error(Rid player) { return Rmedia_player_get_error(player); }

/// The loudness, 0 (silent) to 1 (as recorded, the default).
inline void media_player_set_volume(Rid player, float volume) { Rmedia_player_set_volume(player, volume); }

inline float media_player_get_volume(Rid player) { return Rmedia_player_get_volume(player); }

inline void media_player_set_muted(Rid player, int muted) { Rmedia_player_set_muted(player, muted); }

inline int media_player_is_muted(Rid player) { return Rmedia_player_is_muted(player); }

/// R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent).
inline void media_player_set_loop(Rid player, int loop) { Rmedia_player_set_loop(player, loop); }

inline int media_player_get_loop(Rid player) { return Rmedia_player_get_loop(player); }

/// The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can).
inline void media_player_set_rate(Rid player, float rate) { Rmedia_player_set_rate(player, rate); }

inline float media_player_get_rate(Rid player) { return Rmedia_player_get_rate(player); }

/// The picture of now, as a texture to draw (Rdraw_image, an
/// Image): brought up to date by this call, so call it each time you
/// draw, from the UI thread. The same texture all along, while the size of
/// the picture stays the same. R_INVALID_ID before the first picture.
inline Rid media_player_get_texture(Rid player) { return Rmedia_player_get_texture(player); }

/// Returns: The pictures taken from the stream since it was loaded (a measure of the frame rate, a test).
inline int media_player_get_frame_count(Rid player) { return Rmedia_player_get_frame_count(player); }

/// Called when the player changes; `player` is the player itself, even for the player of a VideoView.
inline void media_player_set_event_callback(Rid player, RMediaEventCallback callback, void* user_data) { Rmedia_player_set_event_callback(player, callback, user_data); }
inline void media_player_set_event_callback(Rid player, std::function<void(Rid, RMediaEvent)> callback) {
	Rmedia_player_set_event_callback(player, [](Rid player, RMediaEvent event, void* kept_) -> void { return (*static_cast<std::function<void(Rid, RMediaEvent)>*>(kept_))(player, event); }, detail::keep(player, 100, std::move(callback)));
}

/// Plays a sound once, for the interface (a click, a chime), and
/// forgets it: the player it makes deletes itself at the end, or on an
/// error. Several play at once.
/// volume 0 to 1.
/// Returns: That player, valid until the sound ends (to stop it sooner);
/// R_INVALID_ID when it cannot be played.
inline Rid sound_play(const char* path, float volume) { return Rsound_play(path, volume); }

/// Stops every sound of Rsound_play.
inline void sound_stop_all() { Rsound_stop_all(); }

/// VideoView: the picture of a media player, fitted in the widget as an
/// Image (Rvideo_view_set_stretch), with controls over it when asked:
/// play / pause, the time, a bar to go anywhere in it, the sound and its
/// loudness, and full screen when the application handles it. The
/// keyboard: Space or K plays and pauses, Left / Right go 5 seconds back
/// and forth, Home / End to the start and the end, Up / Down change the
/// loudness, M turns the sound off and on. A sound without picture shows
/// its name. Where media cannot be played (Rmedia_is_supported) it shows
/// why.
///
/// The action of the widget (Rwidget_set_action, OnChanged in XML) is
/// fired each time its state changes.
inline Rid video_view_create() { return Rvideo_view_create(); }

/// Returns: Its player, for every Rmedia_player_* function (they also take the VideoView itself).
inline Rid video_view_get_player(Rid view) { return Rvideo_view_get_player(view); }

/// Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays.
inline int video_view_load_file(Rid view, const char* path) { return Rvideo_view_load_file(view, path); }

inline int video_view_load_url(Rid view, const char* url) { return Rvideo_view_load_url(view, url); }

/// R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE.
inline void video_view_set_autoplay(Rid view, int autoplay) { Rvideo_view_set_autoplay(view, autoplay); }

inline int video_view_get_autoplay(Rid view) { return Rvideo_view_get_autoplay(view); }

/// How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it.
inline void video_view_set_stretch(Rid view, RStretch stretch) { Rvideo_view_set_stretch(view, stretch); }

inline RStretch video_view_get_stretch(Rid view) { return Rvideo_view_get_stretch(view); }

/// R_TRUE shows the controls over the bottom of the picture (XML
/// Controls): always while it does not play, while the pointer moves
/// over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
inline void video_view_set_controls(Rid view, int shown) { Rvideo_view_set_controls(view, shown); }

inline int video_view_get_controls(Rid view) { return Rvideo_view_get_controls(view); }

/// Returns: R_TRUE while the controls are shown (they hide while it plays).
inline int video_view_are_controls_visible(Rid view) { return Rvideo_view_are_controls_visible(view); }

/// The controls get a full screen button, which calls this with
/// the state asked for: the application gives the view the room (hides
/// what is around it, makes its window fill the screen) and the button
/// shows the way back. NULL removes the button.
inline void video_view_set_fullscreen_callback(Rid view, RVideoViewFullscreenCallback callback, void* user_data) { Rvideo_view_set_fullscreen_callback(view, callback, user_data); }
inline void video_view_set_fullscreen_callback(Rid view, std::function<void(Rid, int)> callback) {
	Rvideo_view_set_fullscreen_callback(view, [](Rid view, int fullscreen, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(view, fullscreen); }, detail::keep(view, 101, std::move(callback)));
}

/// The state the button shows (also set by its clicks).
inline void video_view_set_fullscreen(Rid view, int fullscreen) { Rvideo_view_set_fullscreen(view, fullscreen); }

inline int video_view_is_fullscreen(Rid view) { return Rvideo_view_is_fullscreen(view); }

inline Rid pdf_document_create() { return Rpdf_document_create(); }

inline void pdf_document_delete(Rid document) { Rpdf_document_delete(document); }

/// The information of the document, shown by readers (the title in their window).
inline void pdf_document_set_title(Rid document, const char* title) { Rpdf_document_set_title(document, title); }

inline void pdf_document_set_author(Rid document, const char* author) { Rpdf_document_set_author(document, author); }

inline void pdf_document_set_subject(Rid document, const char* subject) { Rpdf_document_set_subject(document, subject); }

/// Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size.
inline int pdf_document_add_page(Rid document, float width, float height) { return Rpdf_document_add_page(document, width, height); }

inline int pdf_document_get_page_count(Rid document) { return Rpdf_document_get_page_count(document); }

inline void pdf_document_set_fill_color(Rid document, float r, float g, float b, float a) { Rpdf_document_set_fill_color(document, r, g, b, a); }

inline void pdf_document_set_stroke_color(Rid document, float r, float g, float b, float a) { Rpdf_document_set_stroke_color(document, r, g, b, a); }

/// Width of the lines and outlines, in points (default 1).
inline void pdf_document_set_line_width(Rid document, float width) { Rpdf_document_set_line_width(document, width); }

/// A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint.
inline void pdf_document_draw_rect(Rid document, float x, float y, float width, float height, float radius, Ruint paint) { Rpdf_document_draw_rect(document, x, y, width, height, radius, paint); }

/// The ellipse inside a rectangle.
inline void pdf_document_draw_ellipse(Rid document, float x, float y, float width, float height, Ruint paint) { Rpdf_document_draw_ellipse(document, x, y, width, height, paint); }

/// A line in the stroke color.
inline void pdf_document_draw_line(Rid document, float x1, float y1, float x2, float y2) { Rpdf_document_draw_line(document, x1, y1, x2, y2); }

/// Adds a TrueType font (.ttf) to the document (the data is
/// copied, and embedded in the file). Returns its number for
/// Rpdf_document_set_font, -1 when it is not a TrueType font.
inline int pdf_document_add_font(Rid document, const char* data, size_t data_size) { return Rpdf_document_add_font(document, data, data_size); }

inline int pdf_document_add_font_from_file(Rid document, const char* path) { return Rpdf_document_add_font_from_file(document, path); }

/// The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle.
inline void pdf_document_set_font(Rid document, int font, float size, Ruint style) { Rpdf_document_set_font(document, font, size, style); }

/// Distance between two lines of text in the current font.
inline float pdf_document_get_line_height(Rid document) { return Rpdf_document_get_line_height(document); }

/// Width of a text in the current font, in points (of its widest line).
inline float pdf_document_measure_text(Rid document, const char* text) { return Rpdf_document_measure_text(document, text); }

/// Text in the fill color, the top of its first line at y ('\n'
/// starts a line below). Returns its width.
inline float pdf_document_draw_text(Rid document, float x, float y, const char* text) { return Rpdf_document_draw_text(document, x, y, text); }

/// Text wrapped at the spaces to fit `width`, each line placed by
/// `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
/// height it took.
inline float pdf_document_draw_paragraph(Rid document, float x, float y, float width, const char* text, RHAlign align) { return Rpdf_document_draw_paragraph(document, x, y, width, text, align); }

/// A picture of RGBA8 pixels stretched over a rectangle. A width or
/// height of 0 keeps the proportions of the picture; both 0: 96 pixels per inch.
inline void pdf_document_draw_image(Rid document, float x, float y, float width, float height, const uint8_t* rgba, int pixels_width, int pixels_height) { Rpdf_document_draw_image(document, x, y, width, height, rgba, pixels_width, pixels_height); }

/// What a window shows (Rwindow_capture), as a picture: a report of
/// the screen, a chart. A width and height of 0: the size it has on the
/// screen. Returns R_FALSE when the window cannot be captured.
inline int pdf_document_draw_window(Rid document, Rid window, float x, float y, float width, float height) { return Rpdf_document_draw_window(document, window, x, y, width, height); }

/// Writes the file. Returns R_FALSE when it cannot be written.
inline int pdf_document_save(Rid document, const char* path) { return Rpdf_document_save(document, path); }

/// The file in memory (followed by a '\0' not counted), to release with Rmemory_free; `size` receives its length.
inline char* pdf_document_save_memory(Rid document, size_t* size) { return Rpdf_document_save_memory(document, size); }

/// Prints a PDF document with the print system: on macOS the print
/// panel, on Windows the print dialog (the pages are drawn by PDFium, see
/// PDF VIEW), on Linux and the other systems CUPS (lp or lpr) after a
/// dialog of Raven that chooses the printer. It waits until the job is
/// sent. `desc` may be NULL. Returns R_FALSE when cancelled or when it
/// cannot print. Not in the browser.
inline int pdf_print(const RPdfPrintDesc* desc, const char* data, size_t data_size) { return Rpdf_print(desc, data, data_size); }

inline int pdf_print_file(const RPdfPrintDesc* desc, const char* path) { return Rpdf_print_file(desc, path); }

/// Prints a document written by the application.
inline int pdf_document_print(Rid document, const RPdfPrintDesc* desc) { return Rpdf_document_print(document, desc); }

/// Declares a language, or replaces the one that has this name: to
/// add words to a built-in language, read it with Rlanguage_get, change
/// what you want and register it again. The strings are copied.
inline int language_register(const RLanguageDesc* desc) { return Rlanguage_register(desc); }

/// Reads the description of a language. The strings belong to the library. Returns R_FALSE when it is unknown.
inline int language_get(const char* name, RLanguageDesc* desc) { return Rlanguage_get(name, desc); }

inline int language_get_count() { return Rlanguage_get_count(); }

inline const char* language_get_name(int index) { return Rlanguage_get_name(index); }

/// Returns: The name of the language of a file, from its extension, or NULL.
inline const char* language_for_file(const char* path) { return Rlanguage_for_file(path); }

/// Color of a kind of token in the theme in use, instead of the
/// one Raven picks for dark and for light themes. Theme files set them
/// with <Syntax Keyword="#FF7AB2" String="..."/>.
inline void theme_set_token_color(RToken token, float r, float g, float b, float a) { Rtheme_set_token_color(token, r, g, b, a); }

inline void theme_get_token_color(RToken token, float* r, float* g, float* b, float* a) { Rtheme_get_token_color(token, r, g, b, a); }

/// Back to the colors Raven picks.
inline void theme_clear_token_colors() { Rtheme_clear_token_colors(); }

inline Rid rich_text_editor_create() { return Rrich_text_editor_create(); }

/// Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown.
inline void rich_text_editor_set_markdown(Rid editor, const char* markdown) { Rrich_text_editor_set_markdown(editor, markdown); }

/// The document as Markdown; set_markdown gives the same document back. Valid until the next call.
inline const char* rich_text_editor_get_markdown(Rid editor) { return Rrich_text_editor_get_markdown(editor); }

/// Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html.
inline void rich_text_editor_set_html(Rid editor, const char* html) { Rrich_text_editor_set_html(editor, html); }

/// The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call.
inline const char* rich_text_editor_get_html(Rid editor) { return Rrich_text_editor_get_html(editor); }

/// Replaces the document with plain text: a paragraph per line. Clears the history.
inline void rich_text_editor_set_text(Rid editor, const char* text) { Rrich_text_editor_set_text(editor, text); }

/// The text without its looks, a line per paragraph. Valid until the next call.
inline const char* rich_text_editor_get_text(Rid editor) { return Rrich_text_editor_get_text(editor); }

/// Types plain text in place of the selection, as one step of the history (the changed callback is called).
inline void rich_text_editor_insert_text(Rid editor, const char* text) { Rrich_text_editor_insert_text(editor, text); }

/// Puts HTML in place of the selection, as pasting it would (one step of the history).
inline void rich_text_editor_insert_html(Rid editor, const char* html) { Rrich_text_editor_insert_html(editor, html); }

/// Puts Markdown in place of the selection (one step of the history).
inline void rich_text_editor_insert_markdown(Rid editor, const char* markdown) { Rrich_text_editor_insert_markdown(editor, markdown); }

inline int rich_text_editor_get_paragraph_count(Rid editor) { return Rrich_text_editor_get_paragraph_count(editor); }

/// The text of a paragraph, without its looks. Valid until the next call.
inline const char* rich_text_editor_get_paragraph_text(Rid editor, int paragraph) { return Rrich_text_editor_get_paragraph_text(editor, paragraph); }

inline RRichTextBlock rich_text_editor_get_paragraph_block(Rid editor, int paragraph) { return Rrich_text_editor_get_paragraph_block(editor, paragraph); }

/// How deep an item of a list is (0: not in another list).
inline int rich_text_editor_get_paragraph_indent(Rid editor, int paragraph) { return Rrich_text_editor_get_paragraph_indent(editor, paragraph); }

/// The looks (RRichTextStyle) of the character at `offset` of a paragraph.
inline Ruint rich_text_editor_get_style_at(Rid editor, int paragraph, int offset) { return Rrich_text_editor_get_style_at(editor, paragraph, offset); }

/// Selects from the anchor to the caret (equal: no selection, the caret there).
inline void rich_text_editor_set_selection(Rid editor, int anchor_paragraph, int anchor_offset, int caret_paragraph, int caret_offset) { Rrich_text_editor_set_selection(editor, anchor_paragraph, anchor_offset, caret_paragraph, caret_offset); }

inline void rich_text_editor_get_selection(Rid editor, int* anchor_paragraph, int* anchor_offset, int* caret_paragraph, int* caret_offset) { Rrich_text_editor_get_selection(editor, anchor_paragraph, anchor_offset, caret_paragraph, caret_offset); }

inline void rich_text_editor_select_all(Rid editor) { Rrich_text_editor_select_all(editor); }

/// The selected text, without its looks. Valid until the next call.
inline const char* rich_text_editor_get_selected_text(Rid editor) { return Rrich_text_editor_get_selected_text(editor); }

/// Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
/// over the selection; with no selection, for what is typed next at the
/// caret.
inline void rich_text_editor_set_style(Rid editor, Ruint style, int enabled) { Rrich_text_editor_set_style(editor, style, enabled); }

/// Turns a look off where all the selection has it, else on (Ctrl+B...).
inline void rich_text_editor_toggle_style(Rid editor, Ruint style) { Rrich_text_editor_toggle_style(editor, style); }

/// The looks the whole selection has (with no selection: those
/// that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
inline Ruint rich_text_editor_get_style(Rid editor) { return Rrich_text_editor_get_style(editor); }

/// Makes the paragraphs of the selection of a kind. Lines of code lose their looks.
inline void rich_text_editor_set_block(Rid editor, RRichTextBlock block) { Rrich_text_editor_set_block(editor, block); }

/// The kind of the paragraph of the caret.
inline RRichTextBlock rich_text_editor_get_block(Rid editor) { return Rrich_text_editor_get_block(editor); }

/// Indents (`levels` > 0) or outdents the items of lists of the selection (Tab, Shift+Tab).
inline void rich_text_editor_indent(Rid editor, int levels) { Rrich_text_editor_indent(editor, levels); }

/// Makes the selection a link to `url` (NULL or "": no link any
/// more). With no selection: the link the caret is in; outside of any, the
/// address is typed as a link.
inline void rich_text_editor_set_link(Rid editor, const char* url) { Rrich_text_editor_set_link(editor, url); }

/// The address of the link at the caret (or at the start of the selection), NULL when there is none.
inline const char* rich_text_editor_get_link(Rid editor) { return Rrich_text_editor_get_link(editor); }

/// Opens the bar where the address of the link of the selection is typed (Ctrl+K).
inline void rich_text_editor_edit_link(Rid editor) { Rrich_text_editor_edit_link(editor); }

inline int rich_text_editor_undo(Rid editor) { return Rrich_text_editor_undo(editor); }

inline int rich_text_editor_redo(Rid editor) { return Rrich_text_editor_redo(editor); }

inline int rich_text_editor_can_undo(Rid editor) { return Rrich_text_editor_can_undo(editor); }

inline int rich_text_editor_can_redo(Rid editor) { return Rrich_text_editor_can_redo(editor); }

inline void rich_text_editor_clear_history(Rid editor) { Rrich_text_editor_clear_history(editor); }

/// The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly.
inline void rich_text_editor_set_read_only(Rid editor, int read_only) { Rrich_text_editor_set_read_only(editor, read_only); }

inline int rich_text_editor_is_read_only(Rid editor) { return Rrich_text_editor_is_read_only(editor); }

/// Text shown while the document is empty. XML: Placeholder.
inline void rich_text_editor_set_placeholder(Rid editor, const char* text) { Rrich_text_editor_set_placeholder(editor, text); }

/// Shows or hides the toolbar (shown by default). XML: Toolbar.
inline void rich_text_editor_set_toolbar(Rid editor, int visible) { Rrich_text_editor_set_toolbar(editor, visible); }

inline int rich_text_editor_get_toolbar(Rid editor) { return Rrich_text_editor_get_toolbar(editor); }

/// Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts.
inline void rich_text_editor_set_markdown_shortcuts(Rid editor, int enabled) { Rrich_text_editor_set_markdown_shortcuts(editor, enabled); }

/// Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage.
inline void rich_text_editor_set_spell_check(Rid editor, int enabled) { Rrich_text_editor_set_spell_check(editor, enabled); }

inline void rich_text_editor_set_spell_language(Rid editor, const char* language) { Rrich_text_editor_set_spell_language(editor, language); }

/// The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize.
inline void rich_text_editor_set_font(Rid editor, Rid font, float size) { Rrich_text_editor_set_font(editor, font, size); }

/// Scrolls so that the caret is seen.
inline void rich_text_editor_scroll_to_caret(Rid editor) { Rrich_text_editor_scroll_to_caret(editor); }

inline void rich_text_editor_set_changed_callback(Rid editor, RRichTextChangedCallback callback, void* user_data) { Rrich_text_editor_set_changed_callback(editor, callback, user_data); }
inline void rich_text_editor_set_changed_callback(Rid editor, std::function<void(Rid)> callback) {
	Rrich_text_editor_set_changed_callback(editor, [](Rid editor, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(editor); }, detail::keep(editor, 102, std::move(callback)));
}

/// Called when the selection or the caret moved (to update a toolbar of the application).
inline void rich_text_editor_set_selection_callback(Rid editor, RRichTextChangedCallback callback, void* user_data) { Rrich_text_editor_set_selection_callback(editor, callback, user_data); }
inline void rich_text_editor_set_selection_callback(Rid editor, std::function<void(Rid)> callback) {
	Rrich_text_editor_set_selection_callback(editor, [](Rid editor, void* kept_) -> void { return (*static_cast<std::function<void(Rid)>*>(kept_))(editor); }, detail::keep(editor, 103, std::move(callback)));
}

inline void rich_text_editor_set_link_callback(Rid editor, RRichTextLinkCallback callback, void* user_data) { Rrich_text_editor_set_link_callback(editor, callback, user_data); }
inline void rich_text_editor_set_link_callback(Rid editor, std::function<void(Rid, const char*)> callback) {
	Rrich_text_editor_set_link_callback(editor, [](Rid editor, const char* url, void* kept_) -> void { return (*static_cast<std::function<void(Rid, const char*)>*>(kept_))(editor, url); }, detail::keep(editor, 104, std::move(callback)));
}

/// A short text on the icon of the application: a number of unread
/// messages, "!". macOS: the badge of the Dock. Windows: a small round
/// icon on the taskbar buttons of the windows, drawn from the text (one
/// to three characters fit). Linux: a number only (the text is read as
/// one; anything else shows nothing). NULL or "": no badge.
inline int taskbar_set_badge(const char* text) { return Rtaskbar_set_badge(text); }

/// The menu of the icon of the application in the Dock (macOS),
/// above the entries of the system. A MENU without a parent: its
/// MenuItems fire as when chosen in a window (clicked callback, action),
/// and what changes in it shows the next time the menu opens.
/// R_INVALID_ID: none. R_FALSE where the system has no such menu.
inline int taskbar_set_menu(Rid menu) { return Rtaskbar_set_menu(menu); }

/// The tasks of the jump list of Windows (right click on the button
/// of the application in the taskbar, or on its tile in the Start menu).
/// Choosing one starts the application again with its arguments: the
/// application reads them as any other command line. count 0: none.
/// R_FALSE where there is no jump list.
inline int taskbar_set_jump_list(const RJumpTask* tasks, int count) { return Rtaskbar_set_jump_list(tasks, count); }

/// Returns: R_TRUE when the system shows tray icons: always on Windows and
/// macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
/// the desktop). An icon made where none runs yet appears when one starts.
inline int tray_is_supported() { return Rtray_is_supported(); }

/// Puts an icon of the application beside the clock. While one
/// exists, the application goes on running when its last window closes
/// (Ris_running): Rquit (or the action app.quit) ends it.
/// Returns: R_INVALID_ID where the system has none.
inline Rid tray_create() { return Rtray_create(); }

inline void tray_destroy(Rid tray) { Rtray_destroy(tray); }

inline int tray_is_valid(Rid tray) { return Rtray_is_valid(tray); }

/// The picture, from tightly packed RGBA8 pixels (straight alpha);
/// the system scales it (16 to 32 pixels square fit everywhere). Copied.
inline void tray_set_icon(Rid tray, const uint8_t* rgba, int width, int height) { Rtray_set_icon(tray, rgba, width, height); }

/// The text shown when the pointer rests on the icon (and its title for the Linux panels).
inline void tray_set_tooltip(Rid tray, const char* text) { Rtray_set_tooltip(tray, text); }

/// The menu the system shows for the icon: on a right click
/// (Windows, Linux), on a click (macOS). A MENU without a parent, whose
/// MenuItems fire as when chosen in a window; what changes in it shows
/// the next time it opens. R_INVALID_ID: none.
inline void tray_set_menu(Rid tray, Rid menu) { Rtray_set_menu(tray, menu); }

/// Called on a click: the left button (activate), the right one
/// when there is no menu, the middle one. On macOS an icon with a menu
/// opens it instead.
inline void tray_set_clicked_callback(Rid tray, RTrayClickedCallback callback, void* user_data) { Rtray_set_clicked_callback(tray, callback, user_data); }
inline void tray_set_clicked_callback(Rid tray, std::function<void(Rid, RMouseButton)> callback) {
	Rtray_set_clicked_callback(tray, [](Rid tray, RMouseButton button, void* kept_) -> void { return (*static_cast<std::function<void(Rid, RMouseButton)>*>(kept_))(tray, button); }, detail::keep(tray, 105, std::move(callback)));
}

/// A short text shown beside the icon (macOS menu bar), drawn by the
/// system in its own font and colors; the item widens to fit it. NULL or
/// "": the icon alone. Systems that show no text there ignore it (the
/// tooltip is the place for it).
inline void tray_set_title(Rid tray, const char* text) { Rtray_set_title(tray, text); }

/// Where the icon is on the screen, in the units and coordinates of
/// Rwindow_set_position (a window can then open just under it).
/// Returns: R_FALSE when the system does not tell (the outputs are then 0).
inline int tray_get_rect(Rid tray, int* x, int* y, int* width, int* height) { return Rtray_get_rect(tray, x, y, width, height); }

inline Rid color_picker_create() { return Rcolor_picker_create(); }

/// Sets the color (0..1 each). The callback is not called.
inline void color_picker_set_color(Rid picker, float r, float g, float b, float a) { Rcolor_picker_set_color(picker, r, g, b, a); }

inline void color_picker_get_color(Rid picker, float* r, float* g, float* b, float* a) { Rcolor_picker_get_color(picker, r, g, b, a); }

/// The same color as hue (0..360), saturation and value (0..1).
/// The picker remembers the hue of a gray and the saturation of black,
/// which red, green and blue cannot tell.
inline void color_picker_set_hsv(Rid picker, float hue, float saturation, float value) { Rcolor_picker_set_hsv(picker, hue, saturation, value); }

inline void color_picker_get_hsv(Rid picker, float* hue, float* saturation, float* value) { Rcolor_picker_get_hsv(picker, hue, saturation, value); }

/// Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
/// '#' may be left out) or one of the color names of the XML attributes.
/// A code without opacity leaves the opacity as it is.
/// Returns: R_FALSE when the text is not a color (the color is unchanged).
inline int color_picker_set_hex(Rid picker, const char* text) { return Rcolor_picker_set_hex(picker, text); }

/// Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes.
inline const char* color_picker_get_hex(Rid picker) { return Rcolor_picker_get_hex(picker); }

/// R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque.
inline void color_picker_set_alpha_enabled(Rid picker, int enabled) { Rcolor_picker_set_alpha_enabled(picker, enabled); }

/// The color shown next to the current one, to compare with what
/// was there before: clicking it comes back to it. Rcolor_picker_set_color
/// does not change it; a popup picker takes it when it opens.
inline void color_picker_set_previous_color(Rid picker, float r, float g, float b, float a) { Rcolor_picker_set_previous_color(picker, r, g, b, a); }

/// Adds a color to the row of swatches: one click takes it.
inline void color_picker_add_swatch(Rid picker, float r, float g, float b, float a) { Rcolor_picker_add_swatch(picker, r, g, b, a); }

inline void color_picker_clear_swatches(Rid picker) { Rcolor_picker_clear_swatches(picker); }

inline int color_picker_get_swatch_count(Rid picker) { return Rcolor_picker_get_swatch_count(picker); }

/// R_TRUE turns the widget into a swatch that opens the picker in a popup.
inline void color_picker_set_popup(Rid picker, int popup) { Rcolor_picker_set_popup(picker, popup); }

/// R_TRUE hides the code and the numbers: only the square, the strips and the swatches.
inline void color_picker_set_compact(Rid picker, int compact) { Rcolor_picker_set_compact(picker, compact); }

inline void color_picker_set_changed_callback(Rid picker, RColorChangedCallback callback, void* user_data) { Rcolor_picker_set_changed_callback(picker, callback, user_data); }
inline void color_picker_set_changed_callback(Rid picker, std::function<void(Rid, float, float, float, float)> callback) {
	Rcolor_picker_set_changed_callback(picker, [](Rid picker, float r, float g, float b, float a, void* kept_) -> void { return (*static_cast<std::function<void(Rid, float, float, float, float)>*>(kept_))(picker, r, g, b, a); }, detail::keep(picker, 106, std::move(callback)));
}

/// Red, green, blue (0..1) to hue (0..360), saturation, value (0..1).
inline void color_rgb_to_hsv(float r, float g, float b, float* hue, float* saturation, float* value) { Rcolor_rgb_to_hsv(r, g, b, hue, saturation, value); }

inline void color_hsv_to_rgb(float hue, float saturation, float value, float* r, float* g, float* b) { Rcolor_hsv_to_rgb(hue, saturation, value, r, g, b); }

inline Rid timeline_create() { return Rtimeline_create(); }

/// Length of the sequence. The view and the playhead stay within 0 .. duration.
inline void timeline_set_duration(Rid timeline, double seconds) { Rtimeline_set_duration(timeline, seconds); }

inline double timeline_get_duration(Rid timeline) { return Rtimeline_get_duration(timeline); }

/// Moves the playhead. The time callback is not called.
inline void timeline_set_time(Rid timeline, double seconds) { Rtimeline_set_time(timeline, seconds); }

inline double timeline_get_time(Rid timeline) { return Rtimeline_get_time(timeline); }

/// Frames per second. With a frame rate the ruler counts in
/// frames ("2:12" is second 2, frame 12) and everything snaps to frames;
/// 0 (default) counts in seconds and snaps to the marks of the ruler.
inline void timeline_set_frame_rate(Rid timeline, double frames_per_second) { Rtimeline_set_frame_rate(timeline, frames_per_second); }

inline double timeline_get_frame_rate(Rid timeline) { return Rtimeline_get_frame_rate(timeline); }

/// R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move).
inline void timeline_set_snapping(Rid timeline, int enabled) { Rtimeline_set_snapping(timeline, enabled); }

/// The part of the sequence that is shown. Zooming is showing less.
inline void timeline_set_view(Rid timeline, double start, double end) { Rtimeline_set_view(timeline, start, end); }

inline void timeline_get_view(Rid timeline, double* start, double* end) { Rtimeline_get_view(timeline, start, end); }

/// Makes the playhead run by itself, at the speed of the clock,
/// calling the time callback at each frame; at the end it stops, or
/// starts again with Rtimeline_set_loop.
inline void timeline_set_playing(Rid timeline, int playing) { Rtimeline_set_playing(timeline, playing); }

inline int timeline_is_playing(Rid timeline) { return Rtimeline_is_playing(timeline); }

inline void timeline_set_loop(Rid timeline, int loop) { Rtimeline_set_loop(timeline, loop); }

/// Width of the column of the names of the tracks. 0 (default): fits the longest name.
inline void timeline_set_header_width(Rid timeline, float width) { Rtimeline_set_header_width(timeline, width); }

/// Returns: The width of the column of the names, as laid out now.
inline float timeline_get_header_width(Rid timeline) { return Rtimeline_get_header_width(timeline); }

/// Height of the ruler of time (and of the markers' flags band). 0 (default): automatic.
inline void timeline_set_ruler_height(Rid timeline, float height) { Rtimeline_set_ruler_height(timeline, height); }

inline float timeline_get_ruler_height(Rid timeline) { return Rtimeline_get_ruler_height(timeline); }

/// Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic.
inline void timeline_set_default_track_height(Rid timeline, float height) { Rtimeline_set_default_track_height(timeline, height); }

inline float timeline_get_default_track_height(Rid timeline) { return Rtimeline_get_default_track_height(timeline); }

/// Returns: The track, or 0. Tracks are shown in the order they were added.
inline int timeline_add_track(Rid timeline, const char* name) { return Rtimeline_add_track(timeline, name); }

/// Removes a track and everything on it.
inline void timeline_remove_track(Rid timeline, int track) { Rtimeline_remove_track(timeline, track); }

inline int timeline_get_track_count(Rid timeline) { return Rtimeline_get_track_count(timeline); }

/// Returns: The index-th track from the top, or 0.
inline int timeline_get_track(Rid timeline, int index) { return Rtimeline_get_track(timeline, index); }

inline void timeline_set_track_name(Rid timeline, int track, const char* name) { Rtimeline_set_track_name(timeline, track, name); }

inline const char* timeline_get_track_name(Rid timeline, int track) { return Rtimeline_get_track_name(timeline, track); }

/// Color of the clips and keys of the track that have none of their own.
inline void timeline_set_track_color(Rid timeline, int track, float r, float g, float b) { Rtimeline_set_track_color(timeline, track, r, g, b); }

/// Height of the track in logical units; 0 = the default.
inline void timeline_set_track_height(Rid timeline, int track, float height) { Rtimeline_set_track_height(timeline, track, height); }

/// A locked track shows its items but does not let the user change them.
inline void timeline_set_track_locked(Rid timeline, int track, int locked) { Rtimeline_set_track_locked(timeline, track, locked); }

/// A muted track is drawn dimmed; what muting means is up to the application.
inline void timeline_set_track_muted(Rid timeline, int track, int muted) { Rtimeline_set_track_muted(timeline, track, muted); }

/// A property of the look of a track: "ClipStyle" (Solid,
/// Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
/// "KeySize", "ClipRadius", "Background" (its lane), or a part and a
/// property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
/// the one of the timeline.
/// Returns: R_FALSE when the name or the value is not one.
inline int timeline_set_track_style(Rid timeline, int track, const char* property, const char* value) { return Rtimeline_set_track_style(timeline, track, property, value); }

inline int timeline_is_track_muted(Rid timeline, int track) { return Rtimeline_is_track_muted(timeline, track); }

/// Returns: The clip, or 0 when the track does not exist.
inline int timeline_add_clip(Rid timeline, int track, double start, double length, const char* label) { return Rtimeline_add_clip(timeline, track, start, length, label); }

/// Returns: The key, or 0.
inline int timeline_add_key(Rid timeline, int track, double time) { return Rtimeline_add_key(timeline, track, time); }

/// A named moment of the whole sequence, shown on the ruler and across the tracks.
inline int timeline_add_marker(Rid timeline, double time, const char* label) { return Rtimeline_add_marker(timeline, time, label); }

inline void timeline_remove_item(Rid timeline, int item) { Rtimeline_remove_item(timeline, item); }

/// Removes every track, clip, key and marker.
inline void timeline_clear(Rid timeline) { Rtimeline_clear(timeline); }

inline RTimelineItem timeline_get_item_type(Rid timeline, int item) { return Rtimeline_get_item_type(timeline, item); }

/// Returns: The track of a clip or of a key; 0 for a marker.
inline int timeline_get_item_track(Rid timeline, int item) { return Rtimeline_get_item_track(timeline, item); }

inline double timeline_get_item_start(Rid timeline, int item) { return Rtimeline_get_item_start(timeline, item); }

/// Returns: The length of a clip; 0 for a key or a marker.
inline double timeline_get_item_length(Rid timeline, int item) { return Rtimeline_get_item_length(timeline, item); }

/// Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep).
inline void timeline_set_item(Rid timeline, int item, int track, double start, double length) { Rtimeline_set_item(timeline, item, track, start, length); }

inline void timeline_set_item_label(Rid timeline, int item, const char* label) { Rtimeline_set_item_label(timeline, item, label); }

inline const char* timeline_get_item_label(Rid timeline, int item) { return Rtimeline_get_item_label(timeline, item); }

inline void timeline_set_item_color(Rid timeline, int item, float r, float g, float b) { Rtimeline_set_item_color(timeline, item, r, g, b); }

/// A property of the look of one clip, key or marker: "Style"
/// (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
/// property of its part ("Background", "BorderColor", "Glow",
/// "CornerRadius", "Foreground" for its label...).
inline int timeline_set_item_style(Rid timeline, int item, const char* property, const char* value) { return Rtimeline_set_item_style(timeline, item, property, value); }

/// The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML).
inline void timeline_set_preset(Rid timeline, RVisualPreset preset) { Rtimeline_set_preset(timeline, preset); }

inline RVisualPreset timeline_get_preset(Rid timeline) { return Rtimeline_get_preset(timeline); }

inline int timeline_get_item_count(Rid timeline) { return Rtimeline_get_item_count(timeline); }

/// Returns: The index-th item, in the order they were added, or 0.
inline int timeline_get_item(Rid timeline, int index) { return Rtimeline_get_item(timeline, index); }

/// Selects an item, alone or (add) with the ones already selected.
inline void timeline_select(Rid timeline, int item, int add) { Rtimeline_select(timeline, item, add); }

inline void timeline_clear_selection(Rid timeline) { Rtimeline_clear_selection(timeline); }

inline int timeline_is_selected(Rid timeline, int item) { return Rtimeline_is_selected(timeline, item); }

inline int timeline_get_selection_count(Rid timeline) { return Rtimeline_get_selection_count(timeline); }

inline int timeline_get_selected(Rid timeline, int index) { return Rtimeline_get_selected(timeline, index); }

inline void timeline_set_time_callback(Rid timeline, RTimelineTimeCallback callback, void* user_data) { Rtimeline_set_time_callback(timeline, callback, user_data); }
inline void timeline_set_time_callback(Rid timeline, std::function<void(Rid, double)> callback) {
	Rtimeline_set_time_callback(timeline, [](Rid timeline, double seconds, void* kept_) -> void { return (*static_cast<std::function<void(Rid, double)>*>(kept_))(timeline, seconds); }, detail::keep(timeline, 107, std::move(callback)));
}

/// Called for each item the user moved, stretched or retimed, as
/// it happens. The action of the widget (OnChanged in XML) fires once
/// per gesture, when the button is released.
inline void timeline_set_changed_callback(Rid timeline, RTimelineItemCallback callback, void* user_data) { Rtimeline_set_changed_callback(timeline, callback, user_data); }
inline void timeline_set_changed_callback(Rid timeline, std::function<void(Rid, int)> callback) {
	Rtimeline_set_changed_callback(timeline, [](Rid timeline, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(timeline, item); }, detail::keep(timeline, 108, std::move(callback)));
}

/// Called when the selection changed; `item` is the item just clicked, or 0.
inline void timeline_set_selection_callback(Rid timeline, RTimelineItemCallback callback, void* user_data) { Rtimeline_set_selection_callback(timeline, callback, user_data); }
inline void timeline_set_selection_callback(Rid timeline, std::function<void(Rid, int)> callback) {
	Rtimeline_set_selection_callback(timeline, [](Rid timeline, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(timeline, item); }, detail::keep(timeline, 109, std::move(callback)));
}

/// Called when an item is double-clicked.
inline void timeline_set_activated_callback(Rid timeline, RTimelineItemCallback callback, void* user_data) { Rtimeline_set_activated_callback(timeline, callback, user_data); }
inline void timeline_set_activated_callback(Rid timeline, std::function<void(Rid, int)> callback) {
	Rtimeline_set_activated_callback(timeline, [](Rid timeline, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(timeline, item); }, detail::keep(timeline, 110, std::move(callback)));
}

/// Called when the user deletes an item (the Delete key), before
/// it is removed: its values can still be read. Without this callback the
/// Delete key does nothing: the application decides what can be deleted.
inline void timeline_set_removed_callback(Rid timeline, RTimelineItemCallback callback, void* user_data) { Rtimeline_set_removed_callback(timeline, callback, user_data); }
inline void timeline_set_removed_callback(Rid timeline, std::function<void(Rid, int)> callback) {
	Rtimeline_set_removed_callback(timeline, [](Rid timeline, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(timeline, item); }, detail::keep(timeline, 111, std::move(callback)));
}

inline Rid node_graph_create() { return Rnode_graph_create(); }

/// x,y Top-left corner of the node, in the units of the canvas.
inline int node_graph_add_node(Rid graph, const char* title, float x, float y) { return Rnode_graph_add_node(graph, title, x, y); }

/// Removes a node, its pins, their links, and the widget it holds.
inline void node_graph_remove_node(Rid graph, int node) { Rnode_graph_remove_node(graph, node); }

inline void node_graph_clear(Rid graph) { Rnode_graph_clear(graph); }

inline int node_graph_get_node_count(Rid graph) { return Rnode_graph_get_node_count(graph); }

inline int node_graph_get_node(Rid graph, int index) { return Rnode_graph_get_node(graph, index); }

inline void node_graph_set_node_title(Rid graph, int node, const char* title) { Rnode_graph_set_node_title(graph, node, title); }

inline const char* node_graph_get_node_title(Rid graph, int node) { return Rnode_graph_get_node_title(graph, node); }

inline void node_graph_set_node_position(Rid graph, int node, float x, float y) { Rnode_graph_set_node_position(graph, node, x, y); }

inline void node_graph_get_node_position(Rid graph, int node, float* x, float* y) { Rnode_graph_get_node_position(graph, node, x, y); }

/// Size of a node on the canvas: Raven works it out from its title, its pins and its content.
inline void node_graph_get_node_size(Rid graph, int node, float* width, float* height) { Rnode_graph_get_node_size(graph, node, width, height); }

/// Color of the header of the node; without one it takes the accent color of the theme.
inline void node_graph_set_node_color(Rid graph, int node, float r, float g, float b) { Rnode_graph_set_node_color(graph, node, r, g, b); }

/// A property of the look of one node: "HeaderStyle" (Solid,
/// Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
/// "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
/// "Icon" (an image file shown before its title), or a part and a property
/// ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
/// one of the graph.
/// Returns: R_FALSE when the name or the value is not one.
inline int node_graph_set_node_style(Rid graph, int node, const char* property, const char* value) { return Rnode_graph_set_node_style(graph, node, property, value); }

/// Puts a widget inside the node, under its pins: the graph owns
/// it from now on. R_INVALID_ID removes (and deletes) the one it had.
inline void node_graph_set_node_content(Rid graph, int node, Rid widget) { Rnode_graph_set_node_content(graph, node, widget); }

inline Rid node_graph_get_node_content(Rid graph, int node) { return Rnode_graph_get_node_content(graph, node); }

/// Name of the node, the `Name` of its XML element: what
/// <Link From="name.pin"> and Rnode_graph_find_node look for. Not shown.
inline void node_graph_set_node_name(Rid graph, int node, const char* name) { Rnode_graph_set_node_name(graph, node, name); }

inline const char* node_graph_get_node_name(Rid graph, int node) { return Rnode_graph_get_node_name(graph, node); }

/// Returns: The node of that name, or 0.
inline int node_graph_find_node(Rid graph, const char* name) { return Rnode_graph_find_node(graph, name); }

/// Value the application attaches to a node.
inline void node_graph_set_node_user_data(Rid graph, int node, void* user_data) { Rnode_graph_set_node_user_data(graph, node, user_data); }

inline void* node_graph_get_node_user_data(Rid graph, int node) { return Rnode_graph_get_node_user_data(graph, node); }

/// type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0.
inline int node_graph_add_input(Rid graph, int node, const char* label, const char* type) { return Rnode_graph_add_input(graph, node, label, type); }

inline int node_graph_add_output(Rid graph, int node, const char* label, const char* type) { return Rnode_graph_add_output(graph, node, label, type); }

inline void node_graph_remove_pin(Rid graph, int pin) { Rnode_graph_remove_pin(graph, pin); }

inline int node_graph_get_pin_node(Rid graph, int pin) { return Rnode_graph_get_pin_node(graph, pin); }

inline int node_graph_is_pin_output(Rid graph, int pin) { return Rnode_graph_is_pin_output(graph, pin); }

inline const char* node_graph_get_pin_label(Rid graph, int pin) { return Rnode_graph_get_pin_label(graph, pin); }

inline const char* node_graph_get_pin_type(Rid graph, int pin) { return Rnode_graph_get_pin_type(graph, pin); }

/// Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label.
inline void node_graph_set_pin_name(Rid graph, int pin, const char* name) { Rnode_graph_set_pin_name(graph, pin, name); }

/// Returns: The pin of a node with that name (or label), or 0.
inline int node_graph_find_pin(Rid graph, int node, const char* name) { return Rnode_graph_find_pin(graph, node, name); }

/// Where a pin is on the canvas (the middle of its dot).
inline void node_graph_get_pin_position(Rid graph, int pin, float* x, float* y) { Rnode_graph_get_pin_position(graph, pin, x, y); }

/// Returns: The index-th input (or output) of a node, or 0.
inline int node_graph_get_input(Rid graph, int node, int index) { return Rnode_graph_get_input(graph, node, index); }

inline int node_graph_get_output(Rid graph, int node, int index) { return Rnode_graph_get_output(graph, node, index); }

/// Color of the pins of a type and of the links between them.
inline void node_graph_set_type_color(Rid graph, const char* type, float r, float g, float b) { Rnode_graph_set_type_color(graph, type, r, g, b); }

/// A property of the pins of a type and of their links: "Shape"
/// (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
/// "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
inline int node_graph_set_type_style(Rid graph, const char* type, const char* property, const char* value) { return Rnode_graph_set_type_style(graph, type, property, value); }

/// The same for one pin ("Shape", "Size", "Glow", "Color").
inline int node_graph_set_pin_style(Rid graph, int pin, const char* property, const char* value) { return Rnode_graph_set_pin_style(graph, pin, property, value); }

/// Links an output to an input, as the user does by dragging.
/// The connect callback is not asked.
/// Returns: The link; 0 when the pins cannot be linked (two inputs, the
/// same node, different types).
inline int node_graph_connect(Rid graph, int output_pin, int input_pin) { return Rnode_graph_connect(graph, output_pin, input_pin); }

inline void node_graph_disconnect(Rid graph, int link) { Rnode_graph_disconnect(graph, link); }

inline int node_graph_get_link_count(Rid graph) { return Rnode_graph_get_link_count(graph); }

inline int node_graph_get_link(Rid graph, int index) { return Rnode_graph_get_link(graph, index); }

inline int node_graph_get_link_output(Rid graph, int link) { return Rnode_graph_get_link_output(graph, link); }

inline int node_graph_get_link_input(Rid graph, int link) { return Rnode_graph_get_link_input(graph, link); }

/// Returns: The link that arrives at an input pin, or 0.
inline int node_graph_get_input_link(Rid graph, int input_pin) { return Rnode_graph_get_input_link(graph, input_pin); }

/// Adds a group: a titled frame behind the nodes, to say what a part
/// of the graph is for. Dragged by its title, it takes along the nodes and
/// the groups that are whole inside it; its corner resizes it. x, y: its
/// top-left corner on the canvas. Returns its number (never that of a
/// node), or 0.
inline int node_graph_add_group(Rid graph, const char* title, float x, float y, float width, float height) { return Rnode_graph_add_group(graph, title, x, y, width, height); }

/// Removes a group; what it holds stays.
inline void node_graph_remove_group(Rid graph, int group) { Rnode_graph_remove_group(graph, group); }

inline int node_graph_get_group_count(Rid graph) { return Rnode_graph_get_group_count(graph); }

inline int node_graph_get_group(Rid graph, int index) { return Rnode_graph_get_group(graph, index); }

inline void node_graph_set_group_title(Rid graph, int group, const char* title) { Rnode_graph_set_group_title(graph, group, title); }

inline const char* node_graph_get_group_title(Rid graph, int group) { return Rnode_graph_get_group_title(graph, group); }

/// Moves or resizes a group alone: the nodes stay where they are.
inline void node_graph_set_group_rect(Rid graph, int group, float x, float y, float width, float height) { Rnode_graph_set_group_rect(graph, group, x, y, width, height); }

inline void node_graph_get_group_rect(Rid graph, int group, float* x, float* y, float* width, float* height) { Rnode_graph_get_group_rect(graph, group, x, y, width, height); }

/// Color of the frame and of its title; a negative component restores the color of the look.
inline void node_graph_set_group_color(Rid graph, int group, float r, float g, float b) { Rnode_graph_set_group_color(graph, group, r, g, b); }

inline int node_graph_is_group_selected(Rid graph, int group) { return Rnode_graph_is_group_selected(graph, group); }

/// The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group).
inline int node_graph_get_group_at(Rid graph, float x, float y) { return Rnode_graph_get_group_at(graph, x, y); }

/// What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit).
inline void node_graph_set_view(Rid graph, float center_x, float center_y, float zoom) { Rnode_graph_set_view(graph, center_x, center_y, zoom); }

inline void node_graph_get_view(Rid graph, float* center_x, float* center_y, float* zoom) { Rnode_graph_get_view(graph, center_x, center_y, zoom); }

/// Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now.
inline void node_graph_to_canvas(Rid graph, float x, float y, float* canvas_x, float* canvas_y) { Rnode_graph_to_canvas(graph, x, y, canvas_x, canvas_y); }

inline void node_graph_from_canvas(Rid graph, float canvas_x, float canvas_y, float* x, float* y) { Rnode_graph_from_canvas(graph, canvas_x, canvas_y, x, y); }

/// Moves and zooms so that every node shows.
inline void node_graph_frame_all(Rid graph) { Rnode_graph_frame_all(graph); }

/// R_FALSE hides the grid of dots (shown by default).
inline void node_graph_set_grid_visible(Rid graph, int visible) { Rnode_graph_set_grid_visible(graph, visible); }

/// R_TRUE shows the whole graph, small, in the bottom right corner
/// (Minimap="true" in XML; hidden by default): its nodes in their colors,
/// and a frame around what the widget shows. A press there brings the
/// view, a drag moves it. A graph too small for it does not show it.
inline void node_graph_set_minimap(Rid graph, int visible) { Rnode_graph_set_minimap(graph, visible); }

inline int node_graph_get_minimap(Rid graph) { return Rnode_graph_get_minimap(graph); }

/// The pulses of light that run along the links, from output to
/// input. By default they run while the pointer is over the graph, and
/// the window rests the rest of the time. R_TRUE makes them run all the
/// time (the window then draws without pause); R_FALSE stops them.
inline void node_graph_set_flow_visible(Rid graph, int visible) { Rnode_graph_set_flow_visible(graph, visible); }

/// R_TRUE: the user can look but not move, link or delete.
inline void node_graph_set_read_only(Rid graph, int read_only) { Rnode_graph_set_read_only(graph, read_only); }

/// The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML).
inline void node_graph_set_preset(Rid graph, RVisualPreset preset) { Rnode_graph_set_preset(graph, preset); }

inline RVisualPreset node_graph_get_preset(Rid graph) { return Rnode_graph_get_preset(graph); }

inline void node_graph_select_node(Rid graph, int node, int add) { Rnode_graph_select_node(graph, node, add); }

inline void node_graph_clear_selection(Rid graph) { Rnode_graph_clear_selection(graph); }

inline int node_graph_is_node_selected(Rid graph, int node) { return Rnode_graph_is_node_selected(graph, node); }

inline int node_graph_get_selection_count(Rid graph) { return Rnode_graph_get_selection_count(graph); }

inline int node_graph_get_selected_node(Rid graph, int index) { return Rnode_graph_get_selected_node(graph, index); }

inline void node_graph_set_connect_callback(Rid graph, RNodeGraphConnectCallback callback, void* user_data) { Rnode_graph_set_connect_callback(graph, callback, user_data); }
inline void node_graph_set_connect_callback(Rid graph, std::function<int(Rid, int, int)> callback) {
	Rnode_graph_set_connect_callback(graph, [](Rid graph, int output_pin, int input_pin, void* kept_) -> int { return (*static_cast<std::function<int(Rid, int, int)>*>(kept_))(graph, output_pin, input_pin); }, detail::keep(graph, 112, std::move(callback)));
}

/// Called after the user made a link, and before a link the user removed goes (its pins can still be read).
inline void node_graph_set_linked_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data) { Rnode_graph_set_linked_callback(graph, callback, user_data); }
inline void node_graph_set_linked_callback(Rid graph, std::function<void(Rid, int)> callback) {
	Rnode_graph_set_linked_callback(graph, [](Rid graph, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(graph, item); }, detail::keep(graph, 113, std::move(callback)));
}

inline void node_graph_set_unlinked_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data) { Rnode_graph_set_unlinked_callback(graph, callback, user_data); }
inline void node_graph_set_unlinked_callback(Rid graph, std::function<void(Rid, int)> callback) {
	Rnode_graph_set_unlinked_callback(graph, [](Rid graph, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(graph, item); }, detail::keep(graph, 114, std::move(callback)));
}

/// Called for each node the user moved, when the button is released.
inline void node_graph_set_moved_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data) { Rnode_graph_set_moved_callback(graph, callback, user_data); }
inline void node_graph_set_moved_callback(Rid graph, std::function<void(Rid, int)> callback) {
	Rnode_graph_set_moved_callback(graph, [](Rid graph, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(graph, item); }, detail::keep(graph, 115, std::move(callback)));
}

/// Called when the selection changed; `item` is the node just clicked, or 0.
inline void node_graph_set_selection_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data) { Rnode_graph_set_selection_callback(graph, callback, user_data); }
inline void node_graph_set_selection_callback(Rid graph, std::function<void(Rid, int)> callback) {
	Rnode_graph_set_selection_callback(graph, [](Rid graph, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(graph, item); }, detail::keep(graph, 116, std::move(callback)));
}

/// Called when the user deletes a node (the Delete key), before
/// it is removed. Without this callback the Delete key only removes
/// links: the application decides whether nodes can be deleted.
inline void node_graph_set_removed_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data) { Rnode_graph_set_removed_callback(graph, callback, user_data); }
inline void node_graph_set_removed_callback(Rid graph, std::function<void(Rid, int)> callback) {
	Rnode_graph_set_removed_callback(graph, [](Rid graph, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(graph, item); }, detail::keep(graph, 117, std::move(callback)));
}

/// Called for each group the user moved or resized, when the button is released; the nodes that moved with it are told as usual.
inline void node_graph_set_group_changed_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data) { Rnode_graph_set_group_changed_callback(graph, callback, user_data); }
inline void node_graph_set_group_changed_callback(Rid graph, std::function<void(Rid, int)> callback) {
	Rnode_graph_set_group_changed_callback(graph, [](Rid graph, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(graph, item); }, detail::keep(graph, 118, std::move(callback)));
}

/// Called when the user deletes a selected group (the Delete key),
/// before it is removed. Without this callback the Delete key leaves the
/// groups.
inline void node_graph_set_group_removed_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data) { Rnode_graph_set_group_removed_callback(graph, callback, user_data); }
inline void node_graph_set_group_removed_callback(Rid graph, std::function<void(Rid, int)> callback) {
	Rnode_graph_set_group_removed_callback(graph, [](Rid graph, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(graph, item); }, detail::keep(graph, 119, std::move(callback)));
}

/// Called when the user double-clicks a node (to open what it stands for).
inline void node_graph_set_activated_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data) { Rnode_graph_set_activated_callback(graph, callback, user_data); }
inline void node_graph_set_activated_callback(Rid graph, std::function<void(Rid, int)> callback) {
	Rnode_graph_set_activated_callback(graph, [](Rid graph, int item, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(graph, item); }, detail::keep(graph, 120, std::move(callback)));
}

inline void node_graph_set_context_callback(Rid graph, RNodeGraphContextCallback callback, void* user_data) { Rnode_graph_set_context_callback(graph, callback, user_data); }
inline void node_graph_set_context_callback(Rid graph, std::function<void(Rid, int, float, float)> callback) {
	Rnode_graph_set_context_callback(graph, [](Rid graph, int node, float x, float y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, float, float)>*>(kept_))(graph, node, x, y); }, detail::keep(graph, 121, std::move(callback)));
}

/// Double click on the empty canvas (`item` 0): the application acts
/// there (a search to add a node...). Without this callback it frames all nodes.
inline void node_graph_set_canvas_activated_callback(Rid graph, RNodeGraphPointCallback callback, void* user_data) { Rnode_graph_set_canvas_activated_callback(graph, callback, user_data); }
inline void node_graph_set_canvas_activated_callback(Rid graph, std::function<void(Rid, int, float, float)> callback) {
	Rnode_graph_set_canvas_activated_callback(graph, [](Rid graph, int item, float x, float y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, float, float)>*>(kept_))(graph, item, x, y); }, detail::keep(graph, 122, std::move(callback)));
}

/// A wire the user pulled from a pin was released on nothing: `item` is
/// that pin, x, y where it was dropped (to offer a node to connect it to). The
/// wire draws back as usual.
inline void node_graph_set_wire_dropped_callback(Rid graph, RNodeGraphPointCallback callback, void* user_data) { Rnode_graph_set_wire_dropped_callback(graph, callback, user_data); }
inline void node_graph_set_wire_dropped_callback(Rid graph, std::function<void(Rid, int, float, float)> callback) {
	Rnode_graph_set_wire_dropped_callback(graph, [](Rid graph, int item, float x, float y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, float, float)>*>(kept_))(graph, item, x, y); }, detail::keep(graph, 123, std::move(callback)));
}

/// A pin was clicked, not dragged (`item` is the pin, x, y on the canvas):
/// the application may link in two clicks (Rnode_graph_set_pin_emphasis shows where
/// the second may go). With this callback such a click neither detaches the wire
/// of an input nor counts as a wire dropped on nothing.
inline void node_graph_set_pin_clicked_callback(Rid graph, RNodeGraphPointCallback callback, void* user_data) { Rnode_graph_set_pin_clicked_callback(graph, callback, user_data); }
inline void node_graph_set_pin_clicked_callback(Rid graph, std::function<void(Rid, int, float, float)> callback) {
	Rnode_graph_set_pin_clicked_callback(graph, [](Rid graph, int item, float x, float y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, float, float)>*>(kept_))(graph, item, x, y); }, detail::keep(graph, 124, std::move(callback)));
}

/// The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0.
inline int node_graph_get_node_at(Rid graph, float x, float y) { return Rnode_graph_get_node_at(graph, x, y); }

/// The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin).
inline int node_graph_get_pin_at(Rid graph, float x, float y) { return Rnode_graph_get_pin_at(graph, x, y); }

/// The link under a point of the widget, or 0 (hidden links are never under it).
inline int node_graph_get_link_at(Rid graph, float x, float y) { return Rnode_graph_get_link_at(graph, x, y); }

/// R_TRUE: this input keeps every link made to it (a state that several
/// transitions enter) instead of one. Pulling a wire from it starts a new one.
inline void node_graph_set_pin_multiple(Rid graph, int pin, int multiple) { Rnode_graph_set_pin_multiple(graph, pin, multiple); }

/// R_TRUE: the node is running (live debug) : a soft ring breathes around it.
inline void node_graph_set_node_active(Rid graph, int node, int active) { Rnode_graph_set_node_active(graph, node, active); }

/// Color of that ring (the success color of the theme by default).
inline void node_graph_set_node_active_color(Rid graph, int node, float r, float g, float b) { Rnode_graph_set_node_active_color(graph, node, r, g, b); }

/// R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph).
inline void node_graph_set_node_deletable(Rid graph, int node, int deletable) { Rnode_graph_set_node_deletable(graph, node, deletable); }

/// Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph).
inline void node_graph_set_node_shown(Rid graph, int node) { Rnode_graph_set_node_shown(graph, node); }

/// The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output.
inline void node_graph_set_link_shown(Rid graph, int link) { Rnode_graph_set_link_shown(graph, link); }

/// An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it.
inline void node_graph_set_node_icon(Rid graph, int node, Rid texture) { Rnode_graph_set_node_icon(graph, node, texture); }

/// A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it.
inline void node_graph_set_node_badge(Rid graph, int node, const char* text) { Rnode_graph_set_node_badge(graph, node, text); }

/// A short text in a chip of the pin's color outside the node, beside the pin
/// (left of an input, right of an output): the name of what goes out or comes in
/// there, as a net label of a schematic. NULL or "" removes it.
inline void node_graph_set_pin_tag(Rid graph, int pin, const char* text) { Rnode_graph_set_pin_tag(graph, pin, text); }

/// R_TRUE: the link stays (its pins are linked, the application keeps
/// it) but is not drawn and not picked: its two ends are shown otherwise (pin
/// tags naming it, as the labels of a schematic stand for a wire).
inline void node_graph_set_link_hidden(Rid graph, int link, int hidden) { Rnode_graph_set_link_hidden(graph, link, hidden); }

/// How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
/// to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
inline void node_graph_set_pin_emphasis(Rid graph, int pin, int emphasis) { Rnode_graph_set_pin_emphasis(graph, pin, emphasis); }

/// The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin.
inline int node_graph_get_tag_at(Rid graph, float x, float y) { return Rnode_graph_get_tag_at(graph, x, y); }

/// R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
/// thicker edge) — every tag of one net lit while the pointer is on one of them.
inline void node_graph_set_pin_tag_lit(Rid graph, int pin, int lit) { Rnode_graph_set_pin_tag_lit(graph, pin, lit); }

/// Pin labels wider than `width` (logical units) are cut short with an
/// ellipsis and the nodes are laid out with them so (compact ports); 0, the
/// default, shows every label whole.
inline void node_graph_set_pin_label_width(Rid graph, float width) { Rnode_graph_set_pin_label_width(graph, width); }

inline float node_graph_get_pin_label_width(Rid graph) { return Rnode_graph_get_pin_label_width(graph); }

/// Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color.
inline void node_graph_set_node_badge_color(Rid graph, int node, float r, float g, float b) { Rnode_graph_set_node_badge_color(graph, node, r, g, b); }

inline Rid block_editor_create() { return Rblock_editor_create(); }

/// A kind of block, and its block in the palette. Returns its index, -1 on an error.
inline int block_editor_add_kind(Rid editor, const char* name, const char* label, RBlockShape shape, const char* category) { return Rblock_editor_add_kind(editor, name, label, shape, category); }

/// Color of the blocks of a category (Raven picks one from its name otherwise).
inline void block_editor_set_category_color(Rid editor, const char* category, float r, float g, float b) { Rblock_editor_set_category_color(editor, category, r, g, b); }

inline void block_editor_set_palette_visible(Rid editor, int visible) { Rblock_editor_set_palette_visible(editor, visible); }

/// A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error.
inline int block_editor_add_block(Rid editor, const char* kind, float x, float y) { return Rblock_editor_add_block(editor, kind, x, y); }

/// Removes a block and everything that hangs under it.
inline void block_editor_remove_block(Rid editor, int block) { Rblock_editor_remove_block(editor, block); }

inline void block_editor_clear(Rid editor) { Rblock_editor_clear(editor); }

/// Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there.
inline int block_editor_attach(Rid editor, int block, int target, RBlockPlace place, int index) { return Rblock_editor_attach(editor, block, target, place, index); }

/// Takes a block (with what is under it) out: a script of its own at x, y.
inline void block_editor_detach(Rid editor, int block, float x, float y) { Rblock_editor_detach(editor, block, x, y); }

inline int block_editor_get_script_count(Rid editor) { return Rblock_editor_get_script_count(editor); }

/// The top block of a script.
inline int block_editor_get_script(Rid editor, int index) { return Rblock_editor_get_script(editor, index); }

inline const char* block_editor_get_kind(Rid editor, int block) { return Rblock_editor_get_kind(editor, block); }

/// The block under it, 0 if none.
inline int block_editor_get_next(Rid editor, int block) { return Rblock_editor_get_next(editor, block); }

inline int block_editor_get_mouth_count(Rid editor, int block) { return Rblock_editor_get_mouth_count(editor, block); }

/// The first block in a mouth of a C block, 0 if empty.
inline int block_editor_get_body(Rid editor, int block, int mouth) { return Rblock_editor_get_body(editor, block, mouth); }

inline int block_editor_get_slot_count(Rid editor, int block) { return Rblock_editor_get_slot_count(editor, block); }

/// The value block in a slot, 0 if the slot holds a typed value.
inline int block_editor_get_input(Rid editor, int block, int slot) { return Rblock_editor_get_input(editor, block, slot); }

/// The typed value of a slot.
inline const char* block_editor_get_value(Rid editor, int block, int slot) { return Rblock_editor_get_value(editor, block, slot); }

inline void block_editor_set_value(Rid editor, int block, int slot, const char* value) { Rblock_editor_set_value(editor, block, slot, value); }

/// Where a block hangs: the block it hangs from (0: the top of a script).
inline int block_editor_get_parent(Rid editor, int block, RBlockPlace* place, int* index) { return Rblock_editor_get_parent(editor, block, place, index); }

inline void block_editor_get_position(Rid editor, int block, float* x, float* y) { Rblock_editor_get_position(editor, block, x, y); }

/// R_TRUE: the block is running: a halo breathes around it.
inline void block_editor_set_block_glow(Rid editor, int block, int glow) { Rblock_editor_set_block_glow(editor, block, glow); }

/// Every script as text (valid until the next call).
inline const char* block_editor_save(Rid editor) { return Rblock_editor_save(editor); }

/// Replaces the scripts with those of a text from Rblock_editor_save.
inline int block_editor_load(Rid editor, const char* text) { return Rblock_editor_load(editor, text); }

inline void block_editor_set_changed_callback(Rid editor, RBlockEditorCallback callback, void* user_data) { Rblock_editor_set_changed_callback(editor, callback, user_data); }
inline void block_editor_set_changed_callback(Rid editor, std::function<void(Rid, int)> callback) {
	Rblock_editor_set_changed_callback(editor, [](Rid editor, int block, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(editor, block); }, detail::keep(editor, 125, std::move(callback)));
}

inline void block_editor_set_clicked_callback(Rid editor, RBlockEditorCallback callback, void* user_data) { Rblock_editor_set_clicked_callback(editor, callback, user_data); }
inline void block_editor_set_clicked_callback(Rid editor, std::function<void(Rid, int)> callback) {
	Rblock_editor_set_clicked_callback(editor, [](Rid editor, int block, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(editor, block); }, detail::keep(editor, 126, std::move(callback)));
}

inline void block_editor_set_context_callback(Rid editor, RBlockEditorContextCallback callback, void* user_data) { Rblock_editor_set_context_callback(editor, callback, user_data); }
inline void block_editor_set_context_callback(Rid editor, std::function<void(Rid, int, float, float)> callback) {
	Rblock_editor_set_context_callback(editor, [](Rid editor, int block, float x, float y, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int, float, float)>*>(kept_))(editor, block, x, y); }, detail::keep(editor, 127, std::move(callback)));
}

/// The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in).
inline void block_editor_set_slot_options(Rid editor, const char* kind, int slot, const char* options) { Rblock_editor_set_slot_options(editor, kind, slot, options); }

/// R_FALSE: the kind is not in the palette (its blocks stay where they are).
inline void block_editor_set_kind_visible(Rid editor, const char* kind, int visible) { Rblock_editor_set_kind_visible(editor, kind, visible); }

/// A new label for a kind (a function that takes one more input...).
/// The blocks of that kind keep the values of the slots that are still there.
inline int block_editor_set_kind_label(Rid editor, const char* kind, const char* label) { return Rblock_editor_set_kind_label(editor, kind, label); }

/// R_FALSE: the user cannot delete the block (the entry of a function). Not saved.
inline void block_editor_set_block_deletable(Rid editor, int block, int deletable) { Rblock_editor_set_block_deletable(editor, block, deletable); }

inline int block_editor_get_selection_count(Rid editor) { return Rblock_editor_get_selection_count(editor); }

inline int block_editor_get_selected(Rid editor, int index) { return Rblock_editor_get_selected(editor, index); }

/// Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears).
inline void block_editor_select(Rid editor, int block, int add) { Rblock_editor_select(editor, block, add); }

/// Pan (canvas units at the top left) and zoom.
inline void block_editor_get_view(Rid editor, float* x, float* y, float* zoom) { Rblock_editor_get_view(editor, x, y, zoom); }

inline void block_editor_set_view(Rid editor, float x, float y, float zoom) { Rblock_editor_set_view(editor, x, y, zoom); }

/// The differences between two texts as a unified diff (the format
/// of `diff -u` and `git diff`), with `context` unchanged lines around each
/// change (3 is usual). `left_name` and `right_name` follow `---` and `+++`
/// (NULL: "a" and "b"). `flags`: RDiffFlags. It touches nothing else of
/// the library: it may be called from any thread.
/// Returns: The patch followed by a '\0' (an empty text when the texts are
/// the same), to release with Rmemory_free; NULL when a text is NULL.
/// `size` receives its length in bytes, and may be NULL.
inline char* diff_unified(const char* left, const char* right, const char* left_name, const char* right_name, int context, uint32_t flags, size_t* size) { return Rdiff_unified(left, right, left_name, right_name, context, flags, size); }

/// The number of changes (runs of lines removed and / or added) between two texts. Any thread.
inline int diff_count_changes(const char* left, const char* right, uint32_t flags) { return Rdiff_count_changes(left, right, flags); }

inline Rid diff_view_create() { return Rdiff_view_create(); }

/// The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n".
inline void diff_view_set_texts(Rid diff_view, const char* left, const char* right) { Rdiff_view_set_texts(diff_view, left, right); }

/// Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code.
inline void diff_view_set_names(Rid diff_view, const char* left_name, const char* right_name) { Rdiff_view_set_names(diff_view, left_name, right_name); }

/// Compares two files. Their paths become the names unless names
/// were given. Returns: R_FALSE when a file cannot be read (it is compared
/// as empty).
inline int diff_view_load_files(Rid diff_view, const char* left_path, const char* right_path) { return Rdiff_view_load_files(diff_view, left_path, right_path); }

/// Shows a patch (unified diff: the output of `git diff`, `diff -u`)
/// instead of two texts: each file with its name, each hunk with its header.
/// Returns: R_FALSE when the text holds no hunk (nothing is shown).
inline int diff_view_set_patch(Rid diff_view, const char* patch) { return Rdiff_view_set_patch(diff_view, patch); }

inline void diff_view_set_mode(Rid diff_view, RDiffViewMode mode) { Rdiff_view_set_mode(diff_view, mode); }

inline RDiffViewMode diff_view_get_mode(Rid diff_view) { return Rdiff_view_get_mode(diff_view); }

/// Unchanged lines shown around each change (3 by default); the
/// others are folded. A negative number shows every line.
inline void diff_view_set_context(Rid diff_view, int lines) { Rdiff_view_set_context(diff_view, lines); }

inline int diff_view_get_context(Rid diff_view) { return Rdiff_view_get_context(diff_view); }

/// How lines are compared: RDiffFlags (0 by default). Not used by a patch.
inline void diff_view_set_flags(Rid diff_view, uint32_t flags) { Rdiff_view_set_flags(diff_view, flags); }

inline uint32_t diff_view_get_flags(Rid diff_view) { return Rdiff_view_get_flags(diff_view); }

/// Marks the words that changed inside a changed line (default R_TRUE).
inline void diff_view_set_word_diff(Rid diff_view, int enabled) { Rdiff_view_set_word_diff(diff_view, enabled); }

/// Shows the numbers of the lines (default R_TRUE).
inline void diff_view_set_line_numbers(Rid diff_view, int visible) { Rdiff_view_set_line_numbers(diff_view, visible); }

/// Colors the code as the text editor does: a language name of
/// Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
/// NULL (default) to guess it from the extension of the names.
inline void diff_view_set_language(Rid diff_view, const char* language) { Rdiff_view_set_language(diff_view, language); }

/// The number of changes: runs of lines removed and / or added.
inline int diff_view_get_change_count(Rid diff_view) { return Rdiff_view_get_change_count(diff_view); }

/// Where a change is: its first line and its number of lines on
/// each side (a count of 0: nothing on that side; the line is then the one
/// after which the other side's lines go). Returns: R_FALSE when there is
/// no such change.
inline int diff_view_get_change(Rid diff_view, int change, int* left_line, int* left_count, int* right_line, int* right_count) { return Rdiff_view_get_change(diff_view, change, left_line, left_count, right_line, right_count); }

/// Scrolls to a change (from 0) and marks it as the current one.
inline void diff_view_go_to_change(Rid diff_view, int change) { Rdiff_view_go_to_change(diff_view, change); }

/// The current change, -1 before the first one is gone to.
inline int diff_view_get_current_change(Rid diff_view) { return Rdiff_view_get_current_change(diff_view); }

/// Goes to the next / previous change. Returns: Its index, -1 when there is none.
inline int diff_view_next_change(Rid diff_view) { return Rdiff_view_next_change(diff_view); }

inline int diff_view_prev_change(Rid diff_view) { return Rdiff_view_prev_change(diff_view); }

/// The rows shown, folds, hunk headers and notes included.
inline int diff_view_get_row_count(Rid diff_view) { return Rdiff_view_get_row_count(diff_view); }

/// What a row shows, and the numbers of its lines (0 for a side it
/// has no line of). A fold gives the first line it hides on each side.
inline RDiffRowKind diff_view_get_row(Rid diff_view, int row, int* left_line, int* right_line) { return Rdiff_view_get_row(diff_view, row, left_line, right_line); }

/// The text of a row on one side (in unified mode the side does not
/// matter for a line); a fold, a hunk, a file or a note give their label.
/// Valid until the next call. "" when there is none.
inline const char* diff_view_get_row_text(Rid diff_view, int row, RDiffSide side) { return Rdiff_view_get_row_text(diff_view, row, side); }

/// Shows the lines of a fold. Returns: R_FALSE when the row is not a fold.
inline int diff_view_expand(Rid diff_view, int row) { return Rdiff_view_expand(diff_view, row); }

/// The first row at the top of the view; Rdiff_view_scroll_to_row brings one there.
inline int diff_view_get_first_visible_row(Rid diff_view) { return Rdiff_view_get_first_visible_row(diff_view); }

inline void diff_view_scroll_to_row(Rid diff_view, int row) { Rdiff_view_scroll_to_row(diff_view, row); }

/// Attaches a short note to a line (a review comment, an error): a
/// mark in the gutter and the text in a row under the line, which is never
/// folded away. Several notes may go to one line.
inline void diff_view_add_annotation(Rid diff_view, RDiffSide side, int line, const char* text) { Rdiff_view_add_annotation(diff_view, side, line, text); }

inline void diff_view_clear_annotations(Rid diff_view) { Rdiff_view_clear_annotations(diff_view); }

/// The text selected by the user ("" when none), one line after another.
inline const char* diff_view_get_selected_text(Rid diff_view) { return Rdiff_view_get_selected_text(diff_view); }

/// Called when a line or its number is clicked (the action of the widget is fired too).
inline void diff_view_set_line_clicked_callback(Rid diff_view, RDiffViewLineCallback callback, void* user_data) { Rdiff_view_set_line_clicked_callback(diff_view, callback, user_data); }
inline void diff_view_set_line_clicked_callback(Rid diff_view, std::function<void(Rid, RDiffSide, int, int)> callback) {
	Rdiff_view_set_line_clicked_callback(diff_view, [](Rid diff_view, RDiffSide side, int line, int in_gutter, void* kept_) -> void { return (*static_cast<std::function<void(Rid, RDiffSide, int, int)>*>(kept_))(diff_view, side, line, in_gutter); }, detail::keep(diff_view, 128, std::move(callback)));
}

inline Rid mermaid_view_create(const char* source) { return Rmermaid_view_create(source); }

/// The text of the diagram (NULL: none). It is read and laid out again.
inline void mermaid_view_set_source(Rid view, const char* source) { Rmermaid_view_set_source(view, source); }

inline const char* mermaid_view_get_source(Rid view) { return Rmermaid_view_get_source(view); }

/// Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be read.
inline int mermaid_view_load_file(Rid view, const char* path) { return Rmermaid_view_load_file(view, path); }

/// The kind of diagram read; R_MERMAID_NONE for an empty text or an error.
inline RMermaidKind mermaid_view_get_kind(Rid view) { return Rmermaid_view_get_kind(view); }

/// The line (from 1) of the first error of the text; 0 when it was read.
inline int mermaid_view_get_error_line(Rid view) { return Rmermaid_view_get_error_line(view); }

/// What the error is ("unknown statement \"foo\""); "" when none.
inline const char* mermaid_view_get_error(Rid view) { return Rmermaid_view_get_error(view); }

/// "flowchart with 12 nodes and 11 links": the accessible name of the view.
inline const char* mermaid_view_get_summary(Rid view) { return Rmermaid_view_get_summary(view); }

/// The nodes of a flowchart, state, class, ER or mindmap diagram,
/// the participants of a sequence diagram, the tasks of a Gantt chart, the
/// series of an XY chart, the periods of a timeline, the commits of a git
/// graph, or the slices of a pie.
inline int mermaid_view_get_node_count(Rid view) { return Rmermaid_view_get_node_count(view); }

/// A node: its name in the text, its label, and its rectangle in the
/// units of the diagram (Rmermaid_view_get_scale gives the size on screen).
/// Any pointer may be NULL. The texts are valid until the source changes.
/// Returns: R_FALSE when `index` is out of range.
inline int mermaid_view_get_node(Rid view, int index, const char** id, const char** label, float* x, float* y, float* width, float* height) { return Rmermaid_view_get_node(view, index, id, label, x, y, width, height); }

/// Links of a flowchart, state, class, ER or mindmap diagram, Gantt dependencies, git commit links, or sequence messages.
inline int mermaid_view_get_edge_count(Rid view) { return Rmermaid_view_get_edge_count(view); }

/// The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label.
inline int mermaid_view_get_edge(Rid view, int index, int* from, int* to, const char** label) { return Rmermaid_view_get_edge(view, index, from, to, label); }

/// The size of the diagram in its own units (at the font size of the widget).
inline void mermaid_view_get_diagram_size(Rid view, float* width, float* height) { Rmermaid_view_get_diagram_size(view, width, height); }

inline void mermaid_view_set_fit(Rid view, RMermaidFit fit) { Rmermaid_view_set_fit(view, fit); }

inline RMermaidFit mermaid_view_get_fit(Rid view) { return Rmermaid_view_get_fit(view); }

/// A factor applied to the size of the diagram (1 by default; 0.25 to 8).
inline void mermaid_view_set_zoom(Rid view, float zoom) { Rmermaid_view_set_zoom(view, zoom); }

inline float mermaid_view_get_zoom(Rid view) { return Rmermaid_view_get_zoom(view); }

/// The scale the diagram is drawn at: the zoom, and what the fit made of it.
inline float mermaid_view_get_scale(Rid view) { return Rmermaid_view_get_scale(view); }

/// Writes the view as shown as a PNG file (the window is captured,
/// Rwindow_capture). Returns: R_FALSE when the view is not in a shown
/// window, the backend cannot capture, or the file cannot be written.
inline int mermaid_view_save_png(Rid view, const char* path) { return Rmermaid_view_save_png(view, path); }

/// Writes the diagram as an SVG file, in the colors of the theme.
inline int mermaid_view_save_svg(Rid view, const char* path) { return Rmermaid_view_save_svg(view, path); }

/// The diagram as an SVG document, to release with Rmemory_free.
/// `size` receives its length in bytes, and may be NULL.
inline char* mermaid_view_to_svg(Rid view, size_t* size) { return Rmermaid_view_to_svg(view, size); }

/// Reads a text without drawing it: what an editor checks as the
/// user types. Callable from any thread.
/// error_line Receives the line of the first error (from 1), 0 when none; may be NULL.
/// Returns: The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
inline RMermaidKind mermaid_check(const char* source, int* error_line) { return Rmermaid_check(source, error_line); }

/// What the first error of a text is ("unknown statement \"foo\""),
/// to release with Rmemory_free; NULL when the text has none. `size`
/// receives its length in bytes, and may be NULL. Callable from any thread.
inline char* mermaid_check_message(const char* source, size_t* size) { return Rmermaid_check_message(source, size); }

/// Shows a widget as a dialog of a window. The window takes
/// ownership of `content`: it is deleted when the dialog closes, so read
/// what you need from it before, or in `closed`.
/// The Escape key dismisses the dialog (result 0).
inline void dialog_open(Rid window, Rid content, RDialogClosedCallback closed, void* user_data) { Rdialog_open(window, content, closed, user_data); }
inline void dialog_open(Rid window, Rid content, std::function<void(Rid, int)> closed) {
	Rdialog_open(window, content, [](Rid content, int result, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(content, result); }, detail::keep(window, 129, std::move(closed)));
}

/// Closes the dialog that contains a widget (the content itself or
/// anything inside it: the button that was clicked).
/// result Passed to the closed callback and returned by Rdialog_run.
inline void dialog_close(Rid widget, int result) { Rdialog_close(widget, result); }

/// Shows a dialog and waits until it closes. Returns its result.
inline int dialog_run(Rid window, Rid content) { return Rdialog_run(window, content); }

/// Shows a widget as a popup over the window, its top-left corner at
/// x, y (window coordinates; moved to stay inside the window): a search box,
/// a palette, a picker. Unlike a dialog it does not block the window: a click
/// outside it, or Escape, closes it. The application keeps the content (it is
/// not deleted on close) and can open it again. `closed` (may be NULL) is
/// called when it closes, with the result given to Rpopup_close (0 when dismissed).
/// The content draws its own background (a Border with a Background...).
inline void popup_open(Rid window, Rid content, float x, float y, RDialogClosedCallback closed, void* user_data) { Rpopup_open(window, content, x, y, closed, user_data); }
inline void popup_open(Rid window, Rid content, float x, float y, std::function<void(Rid, int)> closed) {
	Rpopup_open(window, content, x, y, [](Rid content, int result, void* kept_) -> void { return (*static_cast<std::function<void(Rid, int)>*>(kept_))(content, result); }, detail::keep(window, 130, std::move(closed)));
}

/// Closes the popup that contains a widget (the content or anything inside it).
inline void popup_close(Rid widget, int result) { Rpopup_close(widget, result); }

/// Returns: R_TRUE while the widget is shown as a popup.
inline int popup_is_open(Rid content) { return Rpopup_is_open(content); }

/// Shows a message with buttons and waits for the answer.
/// window R_INVALID_ID: the first window of the application.
/// title  May be NULL.
inline RMessageResult message_box(Rid window, const char* title, const char* text, RMessageButtons buttons) { return Rmessage_box(window, title, text, buttons); }

/// Asks for a file to open.
/// desc May be NULL.
/// Returns: The path (UTF-8), valid until the next file dialog, or NULL when the user cancelled.
inline const char* file_dialog_open(const RFileDialogDesc* desc) { return Rfile_dialog_open(desc); }

/// Asks where to save a file. An existing file was confirmed by the user.
inline const char* file_dialog_save(const RFileDialogDesc* desc) { return Rfile_dialog_save(desc); }

/// Asks for a folder.
inline const char* file_dialog_select_folder(const RFileDialogDesc* desc) { return Rfile_dialog_select_folder(desc); }

/// What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE.
inline int file_dialog_get_result_count() { return Rfile_dialog_get_result_count(); }

inline const char* file_dialog_get_result(int index) { return Rfile_dialog_get_result(index); }

/// Registers a file held in memory under a path: every file Raven
/// reads (XML documents and their Include, Source and Font attributes,
/// themes, textures, fonts, Rfile_read) is looked up here first, so that
/// resources embedded in the executable need no file beside it. A relative
/// path names the file as it is written in the XML once joined to the
/// folder of the document that names it (Rxml_set_base_path for a
/// document given as text), e.g. "ui/editor.xml". Paths compare with '/'
/// and '\\' alike. Memory files are not watched for live reload. Call it
/// after Rinit; Rshutdown forgets every file.
/// copy R_TRUE: Raven keeps a copy; R_FALSE: `data` must outlive Raven (static data).
inline int file_register_memory(const char* path, const void* data, size_t size, int copy) { return Rfile_register_memory(path, data, size, copy); }

inline void file_unregister_memory(const char* path) { Rfile_unregister_memory(path); }

/// R_TRUE when `path` is a file registered with Rfile_register_memory.
inline int file_is_memory(const char* path) { return Rfile_is_memory(path); }

/// Whole files, with UTF-8 paths on every platform.
/// On Android and iOS, a relative path that names no file held in memory
/// and no file on disk is read from the app's package (the APK's assets/,
/// the bundle's resources), and so is every file Raven reads by its path.
/// Returns: Rfile_read: the content followed by a '\0', to release with
/// Rmemory_free; NULL when the file cannot be read. `size` may be NULL.
inline char* file_read(const char* path, size_t* size) { return Rfile_read(path, size); }

inline int file_write(const char* path, const void* data, size_t size) { return Rfile_write(path, data, size); }

/// Returns: R_TRUE when the system took the notification.
inline int notification_show(const char* title, const char* body, RNotificationUrgency urgency) { return Rnotification_show(title, body, urgency); }

/// R_FALSE when the system shows no notifications here (Rnotification_show then always uses
/// the fallback): the null platform, no notification server on Linux, an executable outside of a
/// bundle on macOS.
inline int notification_is_supported() { return Rnotification_is_supported(); }

/// Called with the notifications the system could not show; NULL: none.
inline void notification_set_fallback(RNotificationFallback callback, void* user_data) { Rnotification_set_fallback(callback, user_data); }
inline void notification_set_fallback(std::function<void(const char*, const char*, RNotificationUrgency)> callback) {
	Rnotification_set_fallback([](const char* title, const char* body, RNotificationUrgency urgency, void* kept_) -> void { return (*static_cast<std::function<void(const char*, const char*, RNotificationUrgency)>*>(kept_))(title, body, urgency); }, detail::keep(0, 131, std::move(callback)));
}

/// Called when the user clicks a notification of Rnotification_show
/// (on the UI thread), as R_NOTIFICATION_ACTIVATED of
/// Rnotification_set_callback, which also tells which one. NULL: none.
inline void notification_set_clicked_callback(RNotificationClickedCallback callback, void* user_data) { Rnotification_set_clicked_callback(callback, user_data); }
inline void notification_set_clicked_callback(std::function<void()> callback) {
	Rnotification_set_clicked_callback([](void* kept_) -> void { return (*static_cast<std::function<void()>*>(kept_))(); }, detail::keep(0, 132, std::move(callback)));
}

/// Shows a notification described by `desc` (see RNotificationDesc).
/// Returns: R_TRUE when the system took it; R_FALSE when it went to the fallback (or nowhere).
inline int notification_show_desc(const RNotificationDesc* desc) { return Rnotification_show_desc(desc); }

/// Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called.
inline void notification_close(const char* tag) { Rnotification_close(tag); }

inline void notification_set_callback(RNotificationCallback callback, void* user_data) { Rnotification_set_callback(callback, user_data); }
inline void notification_set_callback(std::function<void(const char*, RNotificationEvent, const char*)> callback) {
	Rnotification_set_callback([](const char* tag, RNotificationEvent event, const char* action, void* kept_) -> void { return (*static_cast<std::function<void(const char*, RNotificationEvent, const char*)>*>(kept_))(tag, event, action); }, detail::keep(0, 133, std::move(callback)));
}

/// R_TRUE (the default): a click on a notification (not on one of
/// its buttons) brings its window back before the callback is called:
/// shown again if it was hidden or minimized, in front, with the keyboard.
/// R_FALSE: the application does what it wants in the callback.
inline void notification_set_bring_to_front(int enabled) { Rnotification_set_bring_to_front(enabled); }

/// A Toast that shows the notifications the system could not show,
/// with their title, icon and buttons; a click on one, or on a button, is
/// reported to Rnotification_set_callback as for the system's. Put it in
/// an Overlay (Queue="Stack" shows several at once). It takes the place
/// of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
inline void notification_set_fallback_toast(Rid toast) { Rnotification_set_fallback_toast(toast); }

/// Whether the notifications of the system have that feature here (R_FALSE where there are none).
inline int notification_supports(RNotificationFeature feature) { return Rnotification_supports(feature); }

/// What the user answered, without asking. Cheap: the platform
/// remembers it. On iOS the status of notifications is known shortly after
/// the start (R_PERMISSION_NOT_ASKED until then).
inline RPermissionStatus permission_get_status(RPermission permission) { return Rpermission_get_status(permission); }

/// Asks the user, with the question of the system, when the status
/// is R_PERMISSION_NOT_ASKED or R_PERMISSION_DENIED; otherwise only answers
/// with the status. Several requests for the same permission share one
/// question. `callback` may be NULL.
inline void permission_request(RPermission permission, RPermissionCallback callback, void* user_data) { Rpermission_request(permission, callback, user_data); }
inline void permission_request(RPermission permission, std::function<void(RPermission, RPermissionStatus)> callback) {
	Rpermission_request(permission, [](RPermission permission, RPermissionStatus status, void* kept_) -> void { return (*static_cast<std::function<void(RPermission, RPermissionStatus)>*>(kept_))(permission, status); }, detail::keep(0, 134, std::move(callback)));
}

/// Opens the page of the application in the Settings of the system,
/// where the user changes what was refused for good (R_PERMISSION_BLOCKED).
/// Returns: R_FALSE when the platform has no such page.
inline int permission_open_settings() { return Rpermission_open_settings(); }

/// Returns: The name of a permission or a status ("camera", "granted"...), for logs.
inline const char* permission_to_string(RPermission permission) { return Rpermission_to_string(permission); }

inline const char* permission_status_to_string(RPermissionStatus status) { return Rpermission_status_to_string(status); }

/// Asks for one file to read (several with R_FILE_DIALOG_MULTIPLE). `desc` may be NULL.
inline void file_open_async(const RFileDialogDesc* desc, RDeviceCallback callback, void* user_data) { Rfile_open_async(desc, callback, user_data); }
inline void file_open_async(const RFileDialogDesc* desc, std::function<void(RDeviceResult, const RPickedFile*, int)> callback) {
	Rfile_open_async(desc, [](RDeviceResult result, const RPickedFile* files, int count, void* kept_) -> void { return (*static_cast<std::function<void(RDeviceResult, const RPickedFile*, int)>*>(kept_))(result, files, count); }, detail::keep(0, 135, std::move(callback)));
}

/// Saves `size` bytes (copied: `data` may be freed at once) as a
/// file where the user chooses, proposed under `desc->file_name`. The
/// callback gives the file as saved: its name, and its path on desktops.
inline void file_save_async(const RFileDialogDesc* desc, const void* data, size_t size, RDeviceCallback callback, void* user_data) { Rfile_save_async(desc, data, size, callback, user_data); }
inline void file_save_async(const RFileDialogDesc* desc, const void* data, size_t size, std::function<void(RDeviceResult, const RPickedFile*, int)> callback) {
	Rfile_save_async(desc, data, size, [](RDeviceResult result, const RPickedFile* files, int count, void* kept_) -> void { return (*static_cast<std::function<void(RDeviceResult, const RPickedFile*, int)>*>(kept_))(result, files, count); }, detail::keep(0, 136, std::move(callback)));
}

/// Same as Rfile_save_async, for a file that already exists (a path Raven can read), copied where the user chooses.
inline void file_export_async(const RFileDialogDesc* desc, const char* path, RDeviceCallback callback, void* user_data) { Rfile_export_async(desc, path, callback, user_data); }
inline void file_export_async(const RFileDialogDesc* desc, const char* path, std::function<void(RDeviceResult, const RPickedFile*, int)> callback) {
	Rfile_export_async(desc, path, [](RDeviceResult result, const RPickedFile* files, int count, void* kept_) -> void { return (*static_cast<std::function<void(RDeviceResult, const RPickedFile*, int)>*>(kept_))(result, files, count); }, detail::keep(0, 137, std::move(callback)));
}

/// Asks for a folder: desktops only for now (R_DEVICE_UNSUPPORTED on iOS and Android).
inline void file_select_folder_async(const RFileDialogDesc* desc, RDeviceCallback callback, void* user_data) { Rfile_select_folder_async(desc, callback, user_data); }
inline void file_select_folder_async(const RFileDialogDesc* desc, std::function<void(RDeviceResult, const RPickedFile*, int)> callback) {
	Rfile_select_folder_async(desc, [](RDeviceResult result, const RPickedFile* files, int count, void* kept_) -> void { return (*static_cast<std::function<void(RDeviceResult, const RPickedFile*, int)>*>(kept_))(result, files, count); }, detail::keep(0, 138, std::move(callback)));
}

/// Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator).
inline int camera_is_available() { return Rcamera_is_available(); }

/// Shows the camera of the system to take one photo. It asks for
/// R_PERMISSION_CAMERA first when needed (R_DEVICE_DENIED when refused).
/// The photo is a JPEG file in the cache of the application, with its
/// size in pixels, upright.
inline void camera_take_photo(RDeviceCallback callback, void* user_data) { Rcamera_take_photo(callback, user_data); }
inline void camera_take_photo(std::function<void(RDeviceResult, const RPickedFile*, int)> callback) {
	Rcamera_take_photo([](RDeviceResult result, const RPickedFile* files, int count, void* kept_) -> void { return (*static_cast<std::function<void(RDeviceResult, const RPickedFile*, int)>*>(kept_))(result, files, count); }, detail::keep(0, 139, std::move(callback)));
}

/// Shows the photo picker of the system (desktops: a file dialog for
/// images). No permission is needed: the application only sees what the
/// user picks. Each photo is a file Raven can load (iOS: converted to JPEG
/// when it is HEIC).
/// max_count How many photos may be picked; 0: no limit.
inline void photo_pick(int max_count, RDeviceCallback callback, void* user_data) { Rphoto_pick(max_count, callback, user_data); }
inline void photo_pick(int max_count, std::function<void(RDeviceResult, const RPickedFile*, int)> callback) {
	Rphoto_pick(max_count, [](RDeviceResult result, const RPickedFile* files, int count, void* kept_) -> void { return (*static_cast<std::function<void(RDeviceResult, const RPickedFile*, int)>*>(kept_))(result, files, count); }, detail::keep(0, 140, std::move(callback)));
}

/// Returns: R_TRUE when the device can play haptics (a phone; never a desktop).
inline int haptic_is_supported() { return Rhaptic_is_supported(); }

/// A short vibration, as the controls of the system play when
/// touched. Nothing happens where there are none, or when the user turned
/// them off. Returns: R_TRUE when it was handed to the system.
inline int haptic_play(RHaptic haptic) { return Rhaptic_play(haptic); }

/// Shows the share sheet of the system with a text and / or a file,
/// to send them to another application (mail, chat, Files...). The
/// callback says R_DEVICE_DONE once something was chosen (Android: once the
/// sheet was shown; it does not tell more), R_DEVICE_CANCELLED when it was
/// closed. R_DEVICE_UNSUPPORTED on desktops.
inline void share_show(const RShareDesc* desc, RDeviceCallback callback, void* user_data) { Rshare_show(desc, callback, user_data); }
inline void share_show(const RShareDesc* desc, std::function<void(RDeviceResult, const RPickedFile*, int)> callback) {
	Rshare_show(desc, [](RDeviceResult result, const RPickedFile* files, int count, void* kept_) -> void { return (*static_cast<std::function<void(RDeviceResult, const RPickedFile*, int)>*>(kept_))(result, files, count); }, detail::keep(0, 141, std::move(callback)));
}

/// Sets the function that gets the answers to requests made before
/// a restart. Set it at the start, after Rinit: the answers waiting are
/// then given to it, and those that come later too, on the UI thread at a
/// later frame (never inside this call), each once. Until a callback is
/// set they are kept (Android: also across further restarts, for a day).
/// `callback` NULL keeps them again. Forgotten by Rshutdown.
inline void device_set_restored_callback(RDeviceRestoredCallback callback, void* user_data) { Rdevice_set_restored_callback(callback, user_data); }
inline void device_set_restored_callback(std::function<void(RDeviceRequest, RDeviceResult, const RPickedFile*, int)> callback) {
	Rdevice_set_restored_callback([](RDeviceRequest request, RDeviceResult result, const RPickedFile* files, int count, void* kept_) -> void { return (*static_cast<std::function<void(RDeviceRequest, RDeviceResult, const RPickedFile*, int)>*>(kept_))(request, result, files, count); }, detail::keep(0, 142, std::move(callback)));
}

/// Pushes a spring away from its target (units per second): it bounces back.
inline void spring_kick(RSpring* spring, float velocity) { Rspring_kick(spring, velocity); }

/// Puts a spring at rest on a value, without animation.
inline void spring_set(RSpring* spring, float value) { Rspring_set(spring, value); }

/// A shader from SPIR-V code (a fragment shader written with
/// raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
/// when the code is not SPIR-V; a backend that refuses it reports an error
/// and the effect is drawn as a rectangle.
inline Rid shader_create(const void* spirv, size_t size, Ruint flags) { return Rshader_create(spirv, size, flags); }

/// The same, from a .spv file (UTF-8 path, relative to the current folder).
inline Rid shader_create_from_file(const char* path, Ruint flags) { return Rshader_create_from_file(path, flags); }

inline void shader_destroy(Rid shader) { Rshader_destroy(shader); }

inline int shader_is_valid(Rid shader) { return Rshader_is_valid(shader); }

inline Ruint shader_get_flags(Rid shader) { return Rshader_get_flags(shader); }

/// A built-in effect, created the first time it is asked for.
inline Rid effect_get(REffect effect) { return Reffect_get(effect); }

/// A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID.
inline Rid effect_find(const char* name) { return Reffect_find(name); }

inline const char* effect_get_name(REffect effect) { return Reffect_get_name(effect); }

/// Its colors and parameters when nothing else is given (Rshader_look_init uses them).
inline void effect_get_defaults(REffect effect, RShaderLook* look) { Reffect_get_defaults(effect, look); }

/// White to white, no parameter, no texture, square corners, animated when the shader is.
inline void shader_look_init(RShaderLook* look) { Rshader_look_init(look); }

/// Fills a look with the defaults of the shader when it is a built-in effect (else Rshader_look_init).
inline void shader_look_defaults(Rid shader, RShaderLook* look) { Rshader_look_defaults(shader, look); }

/// A folder looked into after the one of the document (see above),
/// and the first one for the documents given from memory. NULL or "": none.
inline void xml_set_base_path(const char* path) { Rxml_set_base_path(path); }

/// Turns auto-loading on or off (see above). It is on by default;
/// the environment variable RAVEN_AUTO_LOAD=0 turns it off without
/// rebuilding. Turned off, the register functions are the only way in;
/// the places where paths are looked for stay the same.
inline void xml_set_auto_load(int enabled) { Rxml_set_auto_load(enabled); }

inline int xml_get_auto_load() { return Rxml_get_auto_load(); }

/// Turns live reload on or off. It is on by default, except in
/// the browser (Emscripten), where watching files would keep the page
/// drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
/// default without rebuilding. When off, files are never looked at again.
inline void xml_set_live_reload(int enabled) { Rxml_set_live_reload(enabled); }

inline int xml_get_live_reload() { return Rxml_get_live_reload(); }

inline void xml_set_reload_callback(RXmlReloadCallback callback, void* user_data) { Rxml_set_reload_callback(callback, user_data); }
inline void xml_set_reload_callback(std::function<void(const char*, int)> callback) {
	Rxml_set_reload_callback([](const char* path, int ok, void* kept_) -> void { return (*static_cast<std::function<void(const char*, int)>*>(kept_))(path, ok); }, detail::keep(0, 143, std::move(callback)));
}

/// Looks at the files now, without waiting for the next look
/// (there are five per second), even when live reload is off.
/// Returns: The number of files found changed.
inline int xml_check_files() { return Rxml_check_files(); }

/// Reads the <Widget Name="..."> declarations of a document (its
/// root, or the children of a <Widgets> root) so that the tags they
/// declare can be used in the documents loaded afterwards.
/// Returns: The number of tags declared.
inline int xml_register_widgets(const char* xml, size_t size) { return Rxml_register_widgets(xml, size); }

inline int xml_register_widgets_from_file(const char* path) { return Rxml_register_widgets_from_file(path); }

inline void xml_unregister_widget(const char* name) { Rxml_unregister_widget(name); }

inline int xml_is_widget_registered(const char* name) { return Rxml_is_widget_registered(name); }

/// The declared tags, for tools that list them.
inline int xml_get_registered_widget_count() { return Rxml_get_registered_widget_count(); }

inline const char* xml_get_registered_widget_name(int index) { return Rxml_get_registered_widget_name(index); }

/// Registers a tag (or replaces what it was registered with).
/// Returns: R_FALSE when the name is the one of a widget of Raven, or when too many tags are registered (64).
inline int xml_register_tag(const char* tag, RXmlTagCreateCallback create, RXmlTagAttributeCallback set_attribute, void* user_data) { return Rxml_register_tag(tag, create, set_attribute, user_data); }
inline int xml_register_tag(const char* tag, RXmlTagCreateCallback create, std::function<int(Rid, const char*, const char*)> set_attribute) {
	return Rxml_register_tag(tag, create, [](Rid widget, const char* name, const char* value, void* kept_) -> int { return (*static_cast<std::function<int(Rid, const char*, const char*)>*>(kept_))(widget, name, value); }, detail::keep(detail::key_of(tag), 144, std::move(set_attribute)));
}

inline void xml_unregister_tag(const char* tag) { Rxml_unregister_tag(tag); }

inline int xml_is_tag_registered(const char* tag) { return Rxml_is_tag_registered(tag); }

/// The path of a file named in a document: as the attributes
/// Source of Raven read it, looked for where files are looked for (see
/// Rxml_set_base_path): the folder of the document being loaded (while it
/// loads) and its subfolders, the base path, the current folder, PATH.
/// When no place holds it, the path it would have next to the document
/// (else in the base path). For the attributes of the tags made by code
/// that name files.
/// Returns: The path; valid until the next call.
inline const char* xml_resolve_path(const char* path) { return Rxml_resolve_path(path); }

/// The tags of the library, <Window> included. Those declared with <Widget> are listed by Rxml_get_registered_widget_name.
inline int xml_get_tag_count() { return Rxml_get_tag_count(); }

inline const char* xml_get_tag_name(int index) { return Rxml_get_tag_name(index); }

/// Returns: One line about a tag, "" when there is nothing to say.
inline const char* xml_get_tag_description(const char* tag) { return Rxml_get_tag_description(tag); }

/// Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2.
inline int xml_get_tag_children(const char* tag) { return Rxml_get_tag_children(tag); }

/// The attributes of a tag: its own first, then those every widget
/// has, then those of its place in its parent. For a tag declared with
/// <Widget>, its own are its parameters.
inline int xml_get_attribute_count(const char* tag) { return Rxml_get_attribute_count(tag); }

inline int xml_get_attribute_info(const char* tag, int index, RXmlAttributeInfo* info) { return Rxml_get_attribute_info(tag, index, info); }

/// Loads a script given as text (not an XML document): its
/// functions become actions, its globals are initialized.
/// name Names it in the diagnostics (a file name); may be NULL.
/// Returns: R_FALSE when it has an error (nothing of it is installed).
inline int script_load(const char* source, size_t size, const char* name) { return Rscript_load(source, size, name); }

/// The same from a file (.rvs).
inline int script_load_file(const char* path) { return Rscript_load_file(path); }

/// Checks a script, or the scripts of an XML document and the
/// functions its widgets name, without running anything nor building a
/// widget. The diagnostics are reported as usual.
/// source A script, or an XML document (text that starts with '<').
/// Returns: The number of errors.
inline int script_check(const char* source, size_t size, const char* name) { return Rscript_check(source, size, name); }

/// Returns: The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read.
inline int script_check_file(const char* path) { return Rscript_check_file(path); }

/// Formats a script: one statement per line, blocks indented,
/// spaces around operators; comments are kept.
/// indent One level of indentation; NULL for four spaces.
/// Returns: The text, valid until the next call; NULL when the script has a
/// syntax error (it is not changed).
inline const char* script_format(const char* source, size_t size, const char* indent) { return Rscript_format(source, size, indent); }

/// Removes every script function (their actions are unbound) and every global. Not while a script runs.
inline void script_reset() { Rscript_reset(); }

/// Returns: R_TRUE when a script function has that name.
inline int script_has_function(const char* name) { return Rscript_has_function(name); }

/// R_FALSE: the <Script> elements of the documents are read but not
/// compiled nor run (a design tool that shows interfaces without running
/// them). On by default.
inline void script_set_enabled(int enabled) { Rscript_set_enabled(enabled); }

inline int script_is_enabled() { return Rscript_is_enabled(); }

/// The limits of the scripts. 0 keeps a value.
/// max_instructions Instructions one invocation (an event) may run (10 000 000).
/// max_depth Calls nested (200).
/// max_memory Bytes of strings and arrays alive (64 MB).
inline void script_set_limits(Ruint max_instructions, int max_depth, size_t max_memory) { Rscript_set_limits(max_instructions, max_depth, max_memory); }

inline void script_set_log_callback(RScriptLogCallback callback, void* user_data) { Rscript_set_log_callback(callback, user_data); }
inline void script_set_log_callback(std::function<void(const char*)> callback) {
	Rscript_set_log_callback([](const char* message, void* kept_) -> void { return (*static_cast<std::function<void(const char*)>*>(kept_))(message); }, detail::keep(0, 145, std::move(callback)));
}

inline void script_set_diagnostic_callback(RScriptDiagnosticCallback callback, void* user_data) { Rscript_set_diagnostic_callback(callback, user_data); }
inline void script_set_diagnostic_callback(std::function<void(RSeverity, const char*, const char*, int, int, const char*)> callback) {
	Rscript_set_diagnostic_callback([](RSeverity severity, const char* code, const char* file, int line, int column, const char* text, void* kept_) -> void { return (*static_cast<std::function<void(RSeverity, const char*, const char*, int, int, const char*)>*>(kept_))(severity, code, file, line, column, text); }, detail::keep(0, 146, std::move(callback)));
}

/// Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an error.
inline int locale_load_csv(const char* path) { return Rlocale_load_csv(path); }

/// Same, from text in memory (UTF-8).
inline int locale_load_csv_from_memory(const char* csv, size_t size) { return Rlocale_load_csv_from_memory(csv, size); }

/// Forgets every table.
inline void locale_clear() { Rlocale_clear(); }

/// Adds or replaces one text of one language.
inline void locale_set_text(const char* language, const char* key, const char* text) { Rlocale_set_text(language, key, text); }

/// Number of languages in the tables, and their codes, in the order of the columns.
inline int locale_get_language_count() { return Rlocale_get_language_count(); }

inline const char* locale_get_language_at(int index) { return Rlocale_get_language_at(index); }

/// Chooses the language: an exact code ("pt-BR"), or its first part
/// ("pt") when the tables have no such column. Every widget that shows a key
/// is updated, and the layout of the windows follows its direction (an
/// Arabic, Hebrew, Persian or Urdu language is laid out from right to left,
/// see Rset_layout_direction). Returns R_FALSE when no column matches (the
/// language is set all the same: the texts fall back).
inline int locale_set_language(const char* code) { return Rlocale_set_language(code); }

inline const char* locale_get_language() { return Rlocale_get_language(); }

/// The language of the user, from the system ("fr-FR", "en-US"...).
inline const char* locale_get_system_language() { return Rlocale_get_system_language(); }

/// The language whose texts are shown when the current one has none (default: the first column).
inline void locale_set_fallback_language(const char* code) { Rlocale_set_fallback_language(code); }

/// R_TRUE when the language is written from right to left.
inline int locale_is_rtl() { return Rlocale_is_rtl(); }

/// Called after the language or the tables changed (the widgets are already updated).
inline void locale_set_changed_callback(RLocaleChangedCallback callback, void* user_data) { Rlocale_set_changed_callback(callback, user_data); }
inline void locale_set_changed_callback(std::function<void(const char*)> callback) {
	Rlocale_set_changed_callback([](const char* language, void* kept_) -> void { return (*static_cast<std::function<void(const char*)>*>(kept_))(language); }, detail::keep(0, 147, std::move(callback)));
}

/// The text of a key in the current language (see the fallbacks above). Never NULL.
inline const char* tr(const char* key) { return Rtr(key); }

/// R_TRUE when the key has a text in the current language or the fallback one.
inline int tr_exists(const char* key) { return Rtr_exists(key); }

/// The text of a key with its {0} {1} ... replaced by the arguments
/// (translators may put them in any order). "{{" is a brace.
inline const char* tr_format(const char* key, const char*const* args, int arg_count) { return Rtr_format(key, args, arg_count); }

/// The plural form of a key for a count: the key followed by the CLDR
/// category of the count in the current language (".zero", ".one", ".two",
/// ".few", ".many", ".other"), else ".other", else the key itself. {n} is
/// replaced by the count, written in the conventions of the language.
inline const char* tr_plural(const char* key, int count) { return Rtr_plural(key, count); }

/// A number written in the conventions of the language: decimal separator and digit grouping ("1 234,5" in French).
inline const char* locale_format_number(double value, int decimals) { return Rlocale_format_number(value, decimals); }

/// Forces the clock of every time shown (a setting of the
/// application): R_CLOCK_12_HOUR, R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default)
/// to follow the locale. A TimePicker can still choose its own (Clock="24").
inline void locale_set_clock(RClock clock) { Rlocale_set_clock(clock); }

inline RClock locale_get_clock() { return Rlocale_get_clock(); }

/// R_TRUE when times are shown on 12 hours with AM and PM. With
/// Rlocale_set_clock, what it forces; else, when the application chose a
/// language (Rlocale_set_language), the usage of that language (from CLDR:
/// en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most
/// others 24); else the setting of the user on the system (Windows, macOS,
/// the LC_TIME of Linux), or the usage of the language of the system.
inline int locale_uses_12_hour_clock() { return Rlocale_uses_12_hour_clock(); }

/// "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the tables have them. Never NULL.
inline const char* locale_get_day_period(int pm) { return Rlocale_get_day_period(pm); }

/// A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05".
inline const char* locale_format_time(int hour, int minute, int second, int show_seconds) { return Rlocale_format_time(hour, minute, second, show_seconds); }

/// The zone of the system ("Europe/Paris"): the TZ variable, the
/// link /etc/localtime, else what the system says; "UTC" when it says
/// nothing. Valid until the next call.
inline const char* timezone_get_system() { return Rtimezone_get_system(); }

/// The folder of the tz database (the files "Europe/Paris"...), or
/// the packed tzdata file of Android, to read instead of the system's: for
/// a database shipped with the application, or tests. It is then the only
/// one read. NULL: the system's (or the TZDIR variable). Forgets the zones
/// read so far.
inline void timezone_set_directory(const char* path) { Rtimezone_set_directory(path); }

/// R_TRUE when the zone is known. Every function takes a name of
/// the tz database, "UTC", a POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or
/// NULL / "" for the zone of the system.
inline int timezone_is_valid(const char* zone) { return Rtimezone_is_valid(zone); }

/// The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone.
inline int timezone_to_local(const char* zone, double utc, int* year, int* month, int* day, int* hour, int* minute, int* second) { return Rtimezone_to_local(zone, utc, year, month, day, hour, minute, second); }

/// The instant a date and time of a zone is. When the clocks go
/// forward, the times they skip do not exist: such a time is moved forward
/// by the length of the gap (02:30 becomes 03:30). When they go back, the
/// times of the hour repeated happen twice: the first is taken (still in
/// summer time). Rtimezone_count_local tells these cases apart.
inline double timezone_from_local(const char* zone, int year, int month, int day, int hour, int minute, int second) { return Rtimezone_from_local(zone, year, month, day, hour, minute, second); }

/// How many instants show this date and time in the zone: 1, 0 (skipped when the clocks went forward) or 2 (repeated when they went back).
inline int timezone_count_local(const char* zone, int year, int month, int day, int hour, int minute, int second) { return Rtimezone_count_local(zone, year, month, day, hour, minute, second); }

/// Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New York in summer).
inline int timezone_get_offset(const char* zone, double utc) { return Rtimezone_get_offset(zone, utc); }

/// R_TRUE when the zone is on summer (daylight saving) time at the instant.
inline int timezone_is_daylight_saving(const char* zone, double utc) { return Rtimezone_is_daylight_saving(zone, utc); }

/// The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database has no name).
inline const char* timezone_get_abbreviation(const char* zone, double utc) { return Rtimezone_get_abbreviation(zone, utc); }

/// The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3" when it has no name.
inline const char* timezone_get_label(const char* zone, double utc) { return Rtimezone_get_label(zone, utc); }

/// Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text.
inline void accessibility_set_text_scale(float scale) { Raccessibility_set_text_scale(scale); }

inline float accessibility_get_text_scale() { return Raccessibility_get_text_scale(); }

/// Themes of high contrast: black and white, yellow focus, thick
/// borders (the dark one, or the light one when the theme in use is light).
/// R_FALSE goes back to the theme used before.
inline void accessibility_set_high_contrast(int enabled) { Raccessibility_set_high_contrast(enabled); }

inline int accessibility_get_high_contrast() { return Raccessibility_get_high_contrast(); }

/// R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker.
inline void accessibility_set_focus_always_visible(int enabled) { Raccessibility_set_focus_always_visible(enabled); }

inline int accessibility_get_focus_always_visible() { return Raccessibility_get_focus_always_visible(); }

/// Reduced motion, for the whole application: R_TRUE and nothing
/// moves by itself. Changes are immediate (no spring, no slide, no bounce,
/// no transition), and the effects (raven_shader.h) stand still; they still
/// follow the pointer. Same as Rset_animations_enabled(R_FALSE).
inline void accessibility_set_reduce_motion(int enabled) { Raccessibility_set_reduce_motion(enabled); }

inline int accessibility_get_reduce_motion() { return Raccessibility_get_reduce_motion(); }

/// A filter on the colors of the interface (pictures and viewports keep theirs).
inline void accessibility_set_color_filter(RColorFilter filter) { Raccessibility_set_color_filter(filter); }

inline RColorFilter accessibility_get_color_filter() { return Raccessibility_get_color_filter(); }

inline void accessibility_get_system_settings(RAccessibilitySettings* settings) { Raccessibility_get_system_settings(settings); }

/// Applies the settings of the system (text size, contrast, motion).
inline void accessibility_follow_system() { Raccessibility_follow_system(); }

/// Has a message read (a save that ended, an error). `assertive`: interrupts what is being read.
inline void accessibility_announce(const char* text, int assertive) { Raccessibility_announce(text, assertive); }

/// R_TRUE when a screen reader is reading the windows of the application.
inline int accessibility_is_screen_reader_active() { return Raccessibility_is_screen_reader_active(); }

/// Makes the next Rinit use the host platform. The structure is copied; NULL restores the default.
inline void host_platform_register(const RHostPlatformDesc* desc) { Rhost_platform_register(desc); }

/// Returns: R_TRUE while the running library uses the host platform.
inline int host_platform_is_active() { return Rhost_platform_is_active(); }

/// Size of a host window in pixels, and pixels per logical unit.
inline void host_window_set_size(Rid window, int width, int height, float scale) { Rhost_window_set_size(window, width, height, scale); }

/// What covers a host window on a phone or a tablet, in pixels: the
/// safe area (status bar, notch, home indicator; NULL: none) and the height
/// of the on-screen keyboard over its bottom (0: hidden). The content is laid
/// out inside them (Rwindow_get_safe_area, Rwindow_get_keyboard_area).
inline void host_window_set_insets(Rid window, const RInsets* safe_area, int keyboard_height) { Rhost_window_set_insets(window, safe_area, keyboard_height); }

/// The application's system is in dark (R_TRUE) or light (R_FALSE)
/// mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
/// and Rtheme_follow_system follows it.
inline void host_set_system_dark(int dark) { Rhost_set_system_dark(dark); }

inline void host_inject_mouse_move(Rid window, int x, int y, Ruint modifiers) { Rhost_inject_mouse_move(window, x, y, modifiers); }

inline void host_inject_mouse_button(Rid window, int x, int y, RMouseButton button, int pressed, Ruint modifiers) { Rhost_inject_mouse_button(window, x, y, button, pressed, modifiers); }

inline void host_inject_mouse_wheel(Rid window, float wheel_x, float wheel_y, Ruint modifiers) { Rhost_inject_mouse_wheel(window, wheel_x, wheel_y, modifiers); }

/// The pointer left the window: hover states end.
inline void host_inject_mouse_leave(Rid window) { Rhost_inject_mouse_leave(window); }

/// repeat R_TRUE for a key held down (auto-repeat).
inline void host_inject_key(Rid window, RKey key, int pressed, Ruint modifiers, int repeat) { Rhost_inject_key(window, key, pressed, modifiers, repeat); }

/// One typed Unicode code point.
inline void host_inject_text(Rid window, uint32_t codepoint) { Rhost_inject_text(window, codepoint); }

/// The input method of the application's system composes `text`
/// (preedit), with its selection in bytes (see Rwindow_inject_composition).
/// NULL or "" cancels it; the committed text then comes through
/// Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
/// candidate window.
inline void host_inject_composition(Rid window, const char* text, int selection_start, int selection_end) { Rhost_inject_composition(window, text, selection_start, selection_end); }

/// The window gained or lost the keyboard. Losing it closes popups and drops captures.
inline void host_inject_focus(Rid window, int focused) { Rhost_inject_focus(window, focused); }

/// The user asked to close the window (its close callback decides).
inline void host_inject_close(Rid window) { Rhost_inject_close(window); }

/// The user answered a permission_request (or the status changed
/// by itself). The waiting Rpermission_request callbacks get it at the
/// next frame. Any thread.
inline void host_permission_answer(RPermission permission, RPermissionStatus status) { Rhost_permission_answer(permission, status); }

/// The end of a service_request: the files it gave (copied; paths
/// Raven can read; size 0 is read from the file), at the next frame. Once
/// per request. Any thread.
inline void host_service_complete(Ruint request, RDeviceResult result, const RPickedFile* files, int count) { Rhost_service_complete(request, result, files, count); }

/// The answer to a request made before the application was started
/// again (an embedder whose process the system ended while its screen was
/// in front), for the Rdevice_set_restored_callback of the application:
/// `service` is the kind of request it was (not R_HOST_SERVICE_SHARE); the
/// files are copied. Kept until the application sets the callback, then
/// given to it at a later frame. Any thread.
inline void host_service_restored(RHostService service, RDeviceResult result, const RPickedFile* files, int count) { Rhost_service_restored(service, result, files, count); }

/// R_TRUE makes what is drawn depend only on what the test does:
/// every frame advances the animations by 1/60 s (Rset_animation_time_step),
/// and the carets of the text fields stay lit instead of blinking. R_FALSE
/// gives the clock back (time step 0).
inline void test_set_deterministic(int enabled) { Rtest_set_deterministic(enabled); }

inline int test_is_deterministic() { return Rtest_is_deterministic(); }

/// Media players (raven_controls.h, VIDEO AND SOUND) made from now
/// on play a fake clip instead of their file: `duration` seconds of
/// `width` x `height` pictures, `fps` per second, computed from the time
/// (the red channel of the top-left pixel is the number of the picture,
/// modulo 256), with a sound track. It plays on the clock of the
/// animations, so with Rtest_set_deterministic each frame is 1/60 s of
/// it. It opens at the first frame after the load; a source whose name
/// contains "invalid" fails then, one that ends in .wav, .mp3, .m4a, .aac,
/// .ogg or .flac has no picture. Rmedia_is_supported is then R_TRUE.
/// A duration of 0 or less gives the media of the system back.
inline void test_set_fake_media(double duration, int width, int height, double fps) { Rtest_set_fake_media(duration, width, height, fps); }

/// Returns: What the goldens of this run are made with, "OS-backend":
/// "macos-metal", "linux-vulkan", "windows-vulkan", "web-webgl"... and
/// "null" with the null backend.
inline const char* test_get_platform_tag() { return Rtest_get_platform_tag(); }

/// Finds a widget by name (Rwidget_set_name, Name="" in XML). The
/// path may have several names separated by '/': "settings/ok" is the
/// widget named "ok" inside the one named "settings". In a window, the
/// open popups (menus, dialogs) are searched first, top first, then the
/// content.
/// scope A window or a widget.
/// Returns: R_INVALID_ID when nothing has that name (no error is reported).
inline Rid test_find(Rid scope, const char* path) { return Rtest_find(scope, path); }

/// Moves the mouse to the middle of the widget, presses and releases the left button.
inline int test_click(Rid widget) { return Rtest_click(widget); }

/// Two clicks in a row on the middle of the widget, seen as a double click.
inline int test_double_click(Rid widget) { return Rtest_double_click(widget); }

/// A click of the right button on the middle of the widget (a context menu).
inline int test_right_click(Rid widget) { return Rtest_right_click(widget); }

/// Clicks at a position of a widget or a window.
/// clicks 1 for a click, 2 for a double click, 3 for a triple click.
/// modifiers RModifier held during the clicks (R_MOD_SHIFT...).
inline int test_click_at(Rid target, float x, float y, RMouseButton button, int clicks, Ruint modifiers) { return Rtest_click_at(target, x, y, button, clicks, modifiers); }

/// Moves the mouse over the middle of the widget, without clicking.
inline int test_hover(Rid widget) { return Rtest_hover(widget); }

/// Moves the mouse to a position of a widget or a window.
inline int test_hover_at(Rid target, float x, float y) { return Rtest_hover_at(target, x, y); }

/// Presses the left button on the middle of the widget, moves by
/// (dx, dy) in several steps, and releases: a slider, a splitter, a
/// window dragged by a widget.
inline int test_drag(Rid widget, float dx, float dy) { return Rtest_drag(widget, dx, dy); }

/// Drags from the middle of one widget to the middle of another (drag and drop).
inline int test_drag_to(Rid from, Rid to) { return Rtest_drag_to(from, to); }

/// Turns the mouse wheel over the middle of the widget: `wheel_y`
/// notches (positive: toward the top, as a wheel turned away from the
/// user), `wheel_x` notches sideways.
inline int test_scroll(Rid widget, float wheel_x, float wheel_y) { return Rtest_scroll(widget, wheel_x, wheel_y); }

/// Presses and releases a key, with RModifier held. A widget
/// target gets the keyboard focus first; a window sends the key to what
/// has the focus.
inline int test_key(Rid target, RKey key, Ruint modifiers) { return Rtest_key(target, key, modifiers); }

/// Types UTF-8 text as a keyboard would. A widget target gets the
/// keyboard focus first. '\n', '\t' and '\b' are sent as the keys Enter,
/// Tab and Backspace.
inline int test_type_text(Rid target, const char* text) { return Rtest_type_text(target, text); }

/// A finger touches the middle of the widget and leaves at once.
inline int test_tap(Rid widget) { return Rtest_tap(widget); }

/// A finger put on the middle of the widget moves by (dx, dy) in
/// `seconds`, and leaves: a fast swipe flicks a list, which then coasts
/// (Rtest_settle lets it stop).
inline int test_swipe(Rid widget, float dx, float dy, double seconds) { return Rtest_swipe(widget, dx, dy, seconds); }

/// Produces `frames` frames (Rdraw_frame). Returns: R_FALSE once the application quits.
inline int test_pump(int frames) { return Rtest_pump(frames); }

/// Returns: R_TRUE when nothing waits for a frame: no posted task, no layout
/// to do, nothing to paint, no animation, no layout spring, no inertia.
/// Windows that redraw all the time (Rwindow_set_continuous_redraw, a
/// realtime viewport) and the timers are not counted.
inline int test_is_idle() { return Rtest_is_idle(); }

/// Produces frames until Rtest_is_idle, each advancing the
/// animations by the time step (1/60 s unless Rset_animation_time_step
/// gives another), for at most `max_seconds` of that time.
/// Returns: R_FALSE when it was still moving at the end.
inline int test_settle(double max_seconds) { return Rtest_settle(max_seconds); }

/// Returns: What the user reads in the widget: the text of a field, else
/// its label (as screen readers say it: the text of a Label, a Button, a
/// Checkbox...). "" when it has none. Valid until the next call.
inline const char* test_get_text(Rid widget) { return Rtest_get_text(widget); }

/// Returns: R_TRUE when the widget can be seen: in a window, Visible with
/// all that holds it, on the page a Switcher or a TabView shows, and laid
/// out with a size.
inline int test_is_shown(Rid widget) { return Rtest_is_shown(widget); }

/// Returns: R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item.
inline int test_is_checked(Rid widget) { return Rtest_is_checked(widget); }

/// Captures a window, or the rectangle of one widget, and compares
/// it with the PNG file `golden_path` (see the top of this file).
/// target A window or a widget.
/// options NULL for the defaults.
/// result Receives the details; may be NULL.
/// Returns: R_TRUE when the capture matches (or the golden was written
/// because RAVEN_UPDATE_GOLDENS=1).
inline int test_expect_golden(Rid target, const char* golden_path, const RGoldenOptions* options, RGoldenResult* result) { return Rtest_expect_golden(target, golden_path, options, result); }

/// Compares two RGBA8 images of the same size as Rtest_expect_golden
/// does, without files.
/// diff_rgba When not NULL, receives width * height * 4 bytes: the
/// expected image faded, with the different pixels in red.
/// Returns: The number of pixels farther apart than `channel_tolerance`;
/// -1 when an image is missing.
inline int test_compare_pixels(const uint8_t* actual, const uint8_t* expected, int width, int height, int channel_tolerance, int* max_channel_difference, uint8_t* diff_rgba) { return Rtest_compare_pixels(actual, expected, width, height, channel_tolerance, max_channel_difference, diff_rgba); }

/// The widgets as JSON, what a test, a script or an agent reads of
/// the interface. Each widget gives its "type" (its XML tag), "name" and
/// "path" (for Rtest_find) when it has a name, its accessibility "role",
/// its "text" (Rtest_get_text), "label" and "value" when they differ,
/// "bounds" [x, y, width, height] in logical units of its window,
/// "shown", "enabled", and when they apply "focused", "checked",
/// "selected", "expanded", "number"/"minimum"/"maximum", the rows of a
/// list ("items") and its "children", in the order of the layout.
/// target A window or a widget; R_INVALID_ID for every window of
/// the application: {"raven": version, "backend": tag, "windows": [...]},
/// each with its "title", "size", "scale", "content", "popups".
/// Returns: The JSON text, valid until the next call. "" on error.
inline const char* test_dump_tree(Rid target) { return Rtest_dump_tree(target); }

/// Rtest_dump_tree written to a file ("-": the standard output).
inline int test_save_tree(Rid target, const char* path) { return Rtest_save_tree(target, path); }

/// Captures a window, or the rectangle of a widget, into a PNG
/// file. The null backend draws nothing: its picture is the clear color.
inline int test_save_png(Rid target, const char* path) { return Rtest_save_png(target, path); }

/// Runs a script of steps, one per line, as RAVEN_SCRIPT does (see
/// "Driving any application headlessly" in README.md):
///
///     click form/user
///     type "ada"
///     key Enter
///     expect status text "Welcome, ada"
///     snap after-login
///
/// The frames are produced by the function (Rdraw_frame) until the script
/// ends. A widget is named by its name or path, by "text:Sign in" (the
/// first one shown that reads it), or a point of the window by "@x,y".
/// script The text of the script.
/// source_name The name its messages give it ("login.script"); may be NULL.
/// Returns: R_TRUE when every step was done and every check was true;
/// R_FALSE otherwise, with the reason in Rtest_get_script_error.
inline int test_run_script(const char* script, const char* source_name) { return Rtest_run_script(script, source_name); }

/// Returns: Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when it passed.
inline const char* test_get_script_error() { return Rtest_get_script_error(); }

} // namespace raven

#endif // RAVEN_HPP
