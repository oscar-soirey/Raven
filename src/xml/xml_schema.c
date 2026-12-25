/**
 * Raven - xml/xml_schema.c
 * What can be written in XML, as data: the tags and, for each, its
 * attributes with the kind of value they take (Rxml_get_tag_...,
 * Rxml_get_attribute_...). Tools use it to propose and to check; the loader
 * does not: an attribute exists because a class accepts it. The two are kept
 * together by tests/test_xml.c, which gives every attribute listed here to
 * the loader.
 */

#include "xml.h"
#include "../widgets/common.h"

typedef struct rvn_schema_attribute_t {
	const char* name;
	RXmlValueType type;
	const char* choices;
	const char* description;
} rvn_schema_attribute_t;

#define T(name, description) { name, R_XML_TEXT, NULL, description }
#define B(name, description) { name, R_XML_BOOL, NULL, description }
#define N(name, description) { name, R_XML_NUMBER, NULL, description }
#define C(name, choices, description) { name, R_XML_CHOICE, choices, description }
#define K(name, description) { name, R_XML_COLOR, NULL, description }
#define A(name, description) { name, R_XML_ACTION, NULL, description }
#define F(name, description) { name, R_XML_FILE, NULL, description }
#define V(name, description) { name, R_XML_NUMBERS, NULL, description }
#define L(name, description) { name, R_XML_LIST, NULL, description }

#define ORIENTATION "Horizontal|Vertical"
#define STRETCH "Fill|Fit|Cover|None"

/* ---- what every widget has ---- */

static const rvn_schema_attribute_t g_widget[] = {
	T("Name", "Name of the widget, for Rwidget_find."),
	N("Width", "Fixed width; a negative value lets the content decide."),
	N("Height", "Fixed height; a negative value lets the content decide."),
	N("MinWidth", "The width never goes below this."),
	N("MinHeight", "The height never goes below this."),
	N("MaxWidth", "The width never goes above this."),
	N("MaxHeight", "The height never goes above this."),
	C("Visibility", "Visible|Hidden|Collapsed", "Hidden keeps the place of the widget, Collapsed gives it back."),
	B("Enabled", "A disabled widget is dimmed and does not react."),
	N("Opacity", "From 0 (invisible) to 1."),
	C("Material", "Default|Solid|Glass|FrostedGlass|TintedGlass", "What the surface of the widget is made of; Default follows the theme."),
	T("Tooltip", "Text shown when the pointer rests on the widget."),
	C("Cursor", "Arrow|IBeam|Hand|Crosshair|ResizeH|ResizeV|ResizeNWSE|ResizeNESW|Move|NotAllowed|None", "Pointer shown over the widget."),
	C("Appear", "None|Fade|Pop|Zoom|FlyUp|FlyDown|FlyLeft|FlyRight|Drop|SlideLeft|SlideRight", "How the widget comes in when it is first shown."),
	N("AppearDelay", "Seconds before the widget comes in."),
	A("Action", "Name of the action the widget fires."),
	B("HitTestable", "false lets the pointer through to what is behind."),
	B("Focusable", "Can take the keyboard."),
	B("Clip", "Cuts what is inside at the bounds of the widget."),
	B("WindowDrag", "Dragging the widget moves the window (custom header)."),
	T("Class", "Style classes of the widget, separated by spaces: the styles of the theme that name one of them apply."),
	C("Theme", "Default|Dark|Light|GlassDark|GlassLight|HighContrastDark|HighContrastLight", "Theme of the widget and of what it contains: a name, or a theme file; Default follows what is around."),
	C("Direction", "Inherit|LTR|RTL", "Right to left: the children placed as in a mirror, the texts aligned on the right (raven_layout.h)."),
	T("AccessibleName", "What a screen reader says of the widget (its text by default)."),
	T("AccessibleDescription", "A longer explanation, read after the name."),
	C("AccessibleRole", "Auto|None|Group|Text|Heading|Link|Button|ToggleButton|CheckBox|RadioButton|Slider|ProgressBar|SpinButton|TextField|Document|ComboBox|List|ListItem|Tree|TreeItem|Table|MenuBar|Menu|MenuItem|TabList|Tab|TabPanel|Toolbar|StatusBar|Dialog|Alert|Image|Canvas|Separator|ScrollBar|Pane", "What the widget is for a screen reader."),
	B("AccessibleHidden", "Hidden from screen readers, with what it contains (decoration)."),
	C("Remember", "Default|Always|Never|true|false", "Whether the state of the widget (a named Splitter, TabView, Table, TreeView, DockArea...) comes back at the next launch with its remembered window; Never (false) leaves it and what it contains out, Always (true) also keeps the offset of a ScrollBox."),
};

/* ---- the place of a widget in its parent ---- */

static const rvn_schema_attribute_t g_slot[] = {
	N("Slot.Fill", "Share of the free space of the panel the widget takes; 0 keeps its own size."),
	V("Slot.Padding", "Space around the widget: one number, \"x,y\" or \"left,top,right,bottom\"."),
	C("Slot.HAlign", "Fill|Left|Center|Right", "Where the widget sits across its place."),
	C("Slot.VAlign", "Fill|Top|Center|Bottom", "Where the widget sits down its place."),
	B("Slot.Auto", "Takes its own size (the opposite of Slot.Fill)."),
	N("Slot.MaxSize", "The most a filling widget takes along the panel."),
	N("Slot.Column", "Grid: column, from 0."),
	N("Slot.Row", "Grid: row, from 0."),
	N("Slot.ColumnSpan", "Grid: number of columns taken."),
	N("Slot.RowSpan", "Grid: number of rows taken."),
	V("Slot.Anchors", "Canvas: \"x,y\" or \"minx,miny,maxx,maxy\", from 0 to 1 across the canvas."),
	V("Slot.Position", "Canvas: \"x,y\" from the anchor."),
	V("Slot.Size", "Canvas: \"width,height\"."),
	V("Slot.Alignment", "Canvas: \"x,y\", the point of the widget placed at the position, from 0 to 1."),
	T("Slot.Title", "Title of the tab or of the docked panel that holds the widget."),
	F("Slot.Icon", "Icon before the title of the tab (a TabView with Documents=\"true\") or of the docked panel: an icon of Raven (\"raven:folder\") or an image file."),
	C("Slot.Dock", "Left|Right|Top|Bottom|Tab", "DockArea: the side of the area, or of Slot.DockTo, the panel takes."),
	T("Slot.DockTo", "DockArea: name of the panel the panel is placed against."),
	N("Slot.DockSize", "DockArea: share of the place it is cut from, between 0 and 1."),
	B("Slot.Closable", "DockArea: the tab has a close button."),
};

/* ---- fingers, pens and trackpads on one widget (raven_touch.h) ---- */

static const rvn_schema_attribute_t g_touch[] = {
	C("Touch.Mode", "Auto|Scroll|Mouse|None", "What a finger does here: Auto scrolls what scrolls and is a mouse elsewhere, Scroll always scrolls, Mouse is a mouse (no scrolling), None ignores fingers (a surface for the pen)."),
	B("Touch.Gestures", "false: two fingers, on the screen or a trackpad, neither zoom nor pan the widget."),
	B("Pen.Mouse", "false: the pen is not a mouse here; only the pen callback of the application sees it."),
};

/* ---- fingers, pens and trackpads in a window ---- */

static const rvn_schema_attribute_t g_window_touch[] = {
	B("Touch.MouseEmulation", "A finger drives the widgets as the mouse does: a tap clicks, a drag drags (default true)."),
	N("Touch.Slop", "How far a finger moves before a press becomes a drag or a scroll (default 8)."),
	N("Touch.LongPress", "Seconds a finger rests before the press is a right click; 0 turns it off (default 0.5)."),
	B("Touch.Inertia", "Flicked content keeps going and slows down (default true)."),
	N("Touch.Deceleration", "How fast flicked content slows down, units per second per second (default 2400)."),
	B("Touch.Gestures", "Two fingers pinch to zoom and pan (default true)."),
	B("Touch.PalmRejection", "Fingers are ignored while a pen is near the screen (default true)."),
	N("Touch.MinSize", "Smallest height of what a finger presses: controls and rows are at least this high, check boxes and slider handles half of it; 0 leaves the sizes of the theme (default 44 on iOS, 48 on Android, 0 elsewhere)."),
	B("Pen.MouseEmulation", "The pen drives the widgets as the mouse does; its barrel button is the right button (default true)."),
	N("Pen.PressureCurve", "The pressure is the one of the pen to this power: 1 as it is, below 1 softer, above 1 harder."),
	N("Pen.PressureThreshold", "Pressure, 0 to 1, the tip needs before it presses (default 0)."),
	B("Trackpad.Gestures", "The pinch and the rotation of a trackpad zoom what zooms, as two fingers on the screen do (default true)."),
	B("Trackpad.SwipeNavigation", "Three or more fingers swiped across a trackpad go back or forward, as the side buttons of a mouse (default true)."),
	N("Trackpad.SwipeDistance", "How far the fingers of a swipe go across before it navigates (default 120)."),
};

/* ---- colors and metrics of the theme, for one widget and what it contains ---- */

static const rvn_schema_attribute_t g_colors[] = {
	K("Color.Window", ""), K("Color.Panel", ""), K("Color.Border", ""), K("Color.Text", ""), K("Color.TextDisabled", ""),
	K("Color.TextPlaceholder", ""), K("Color.Accent", ""), K("Color.AccentHovered", ""), K("Color.AccentPressed", ""),
	K("Color.AccentText", ""), K("Color.Control", ""), K("Color.ControlHovered", ""), K("Color.ControlPressed", ""),
	K("Color.ControlBorder", ""), K("Color.Input", ""), K("Color.Focus", ""), K("Color.Selection", ""), K("Color.RowHovered", ""),
	K("Color.Track", ""), K("Color.Handle", ""), K("Color.HandleHovered", ""), K("Color.Separator", ""), K("Color.Header", ""),
	K("Color.HeaderHovered", ""), K("Color.TabActive", ""), K("Color.Popup", ""), K("Color.PopupBorder", ""), K("Color.Shadow", ""),
	K("Color.Tooltip", ""), K("Color.TooltipText", ""), K("Color.Switch", ""), K("Color.Success", ""), K("Color.Warning", ""),
	K("Color.Danger", ""), K("Color.Link", ""), K("Color.Code", ""), K("Color.SearchMatch", ""), K("Color.SearchCurrent", ""), K("Color.Spelling", ""),
	K("Color.DiffAdded", ""), K("Color.DiffRemoved", ""), K("Color.DiffAddedWord", ""), K("Color.DiffRemovedWord", ""),
};

static const rvn_schema_attribute_t g_metrics[] = {
	N("Metric.FontSize", ""), N("Metric.CornerRadius", ""), N("Metric.BorderWidth", ""), N("Metric.ControlHeight", ""),
	N("Metric.PaddingX", ""), N("Metric.PaddingY", ""), N("Metric.Spacing", ""), N("Metric.ScrollbarSize", ""),
	N("Metric.RowHeight", ""), N("Metric.Indent", ""), N("Metric.SplitterSize", ""), N("Metric.CheckSize", ""),
	N("Metric.SliderHandleSize", ""), N("Metric.PopupRadius", ""), N("Metric.GlassFrost", ""), N("Metric.GlassRefraction", ""),
	N("Metric.GlassSaturation", ""), N("Metric.GlassRim", ""), N("Metric.GlassShadow", ""), N("Metric.BlurRadius", ""),
};

/* ---- tags ---- */

static const rvn_schema_attribute_t g_window[] = {
	T("Title", "Title of the window."),
	N("Width", "Width of the content, in logical units."),
	N("Height", "Height of the content."),
	N("MinWidth", "The user cannot make the window narrower."),
	N("MinHeight", "The user cannot make the window shorter."),
	B("Resizable", "false fixes the size."),
	B("CustomHeader", "No title bar from the system: a HeaderBar of the interface replaces it."),
	B("Borderless", "No frame at all."),
	B("Maximized", "Starts maximized."),
	B("Hidden", "Starts hidden, until Rwindow_show."),
	B("IsSplashScreen", "A splash screen: no frame, a fixed size, centered on the screen, above the other windows, out of the taskbar."),
	K("ClearColor", "Color behind the content."),
	F("Background", "Image behind the content (what glass refracts)."),
	B("Transparent", "The window can be seen through where nothing is drawn (needs a compositing window system)."),
	C("Backdrop", "None|Transparent|Blur|Acrylic|Mica", "What the system shows behind a window that is seen through: the desktop as it is, blurred, or a material of Windows 11."),
	C("Theme", "Default|Dark|Light|GlassDark|GlassLight|HighContrastDark|HighContrastLight", "Theme of this window only (its content, island, menus and background): a name, or a theme file; the other windows keep the one of the application. Default: the one of the application."),
	T("Remember", "A key: the window comes back at the next launch with the size, place and maximized state the user left it in, and its named widgets as they were (Rwindow_set_remember)."),
};

static const rvn_schema_attribute_t g_box[] = { N("Spacing", "Space between the children.") };
static const rvn_schema_attribute_t g_grid[] = {
	T("Columns", "Share of the width of each column: \"0,1,2\" (0 = the size of its content)."),
	T("Rows", "Share of the height of each row."),
	N("Spacing", "Space between the cells."),
};
static const rvn_schema_attribute_t g_uniform_grid[] = {
	N("Columns", "Number of columns; 0 fits as many as the width allows."),
	V("MinCellSize", "\"width,height\" every cell has at least."),
	N("Spacing", "Space between the cells."),
};
static const rvn_schema_attribute_t g_border[] = {
	V("Padding", "Space between the border and its content."),
	K("Background", "Color of the surface."),
	K("BorderColor", "Color of the outline."),
	N("BorderWidth", "Width of the outline."),
	V("CornerRadius", "One number, or \"top-left,top-right,bottom-right,bottom-left\"."),
	V("Shadow", "\"blur\" or \"blur,x,y\"."),
	T("Effect", "An effect as its background: aurora, shimmer, neon, ripple, plasma, grain, spotlight, mesh, or a .spv file (raven_shader.h)."),
	K("EffectColor", "First color of the effect."),
	K("EffectColor2", "Second color of the effect."),
	V("EffectParams", "The four parameters of the effect: \"a,b,c,d\" (fewer keep the defaults of the others)."),
	B("EffectAnimate", "Draws frames while it is shown (the animated effects do by default)."),
	B("EffectPointer", "The effect follows the pointer: where it is, over the border and pressing it (true by default)."),
	B("EffectBackdrop", "The .spv effect reads what is behind it (R_SHADER_BACKDROP)."),
};
static const rvn_schema_attribute_t g_size_box[] = { V("AspectRatio", "Width over height: \"1.5\" or \"16,9\".") };
static const rvn_schema_attribute_t g_scroll_box[] = {
	C("Orientation", ORIENTATION, "The way the content scrolls and is stacked."),
	B("ScrollBoth", "Scrolls both ways."),
	N("Spacing", "Space between the children."),
};
static const rvn_schema_attribute_t g_splitter[] = {
	C("Orientation", ORIENTATION, "Horizontal puts the panes side by side."),
	N("MinPaneSize", "The smallest a pane can be dragged to."),
};
static const rvn_schema_attribute_t g_switcher[] = { N("Index", "Which child is shown, from 0.") };
static const rvn_schema_attribute_t g_carousel[] = {
	N("Page", "Which page is shown, from 0."),
	B("Loop", "After the last page comes the first one, and before the first the last."),
	N("Autoplay", "Seconds between the pages turned by themselves; 0 (default) never. It waits while the pointer is on it."),
	B("Indicators", "The dots of the pages along the bottom edge (default true)."),
	B("Arrows", "The previous / next buttons shown under the pointer (default true)."),
	C("Orientation", ORIENTATION, "Pages side by side (default) or one above the other."),
	A("OnChanged", "Action fired when the user or the autoplay goes to another page."),
};
static const rvn_schema_attribute_t g_tab_view[] = { N("ActiveTab", "Which tab is shown, from 0."), A("OnChanged", "Action fired when the tab changes.") };
static const rvn_schema_attribute_t g_expander[] = {
	T("Title", "Text of the header."),
	B("Expanded", "The content is shown."),
	A("OnChanged", "Action fired when it opens or closes."),
};
static const rvn_schema_attribute_t g_label[] = {
	T("Text", "The text."),
	N("TextSize", "Size of the text; 0 uses the theme."),
	C("TextAlign", "Left|Center|Right", "Where the lines sit across the label."),
	B("Wrap", "Long lines continue on the next one."),
	K("Color", "Color of the text."),
	F("Font", "Font file, or \"monospace\"."),
	B("Markdown", "The text is Markdown: headings, emphasis, lists, quotes, code, tables, links."),
	B("Selectable", "The text can be selected with the mouse and copied, as on a web page."),
	B("Mermaid", "Markdown: the ```mermaid blocks are drawn as diagrams (default true); false shows them as code."),
	B("CodeCopy", "Markdown: fenced code blocks show a floating copy button (default true)."),
};
static const rvn_schema_attribute_t g_button[] = {
	T("Text", "The text of the button."),
	C("Style", "Default|Primary|Flat", "Primary is the button of the main action; Flat has no surface until hovered."),
	A("OnClicked", "Action fired by a click."),
};
static const rvn_schema_attribute_t g_checkbox[] = {
	T("Text", "The text beside the box."),
	B("Checked", "Its state."),
	C("Style", "Check|Radio|Switch", "What it looks like."),
	A("OnChanged", "Action fired when the state changes."),
};
static const rvn_schema_attribute_t g_slider[] = {
	N("Min", "Lowest value."),
	N("Max", "Highest value."),
	N("Value", "The value."),
	N("Step", "The value moves by this much; 0 moves freely."),
	C("Orientation", ORIENTATION, "The way the slider lies."),
	A("OnChanged", "Action fired when the value changes."),
};
static const rvn_schema_attribute_t g_progress_bar[] = {
	N("Value", "How far, from 0 to 1."),
};
static const rvn_schema_attribute_t g_separator[] = { C("Orientation", ORIENTATION, "Horizontal is a line across.") };
static const rvn_schema_attribute_t g_image[] = {
	F("Source", "Image file, or an icon of Raven: \"raven:search\" (drawn in the color of the text)."),
	C("Stretch", STRETCH, "How the image fills its place."),
	K("Tint", "Color the image is multiplied by; the color of an icon in currentColor (the text color by default)."),
	N("CornerRadius", "Rounds the corners."),
	V("Region", "Part of the image shown: \"minu,minv,maxu,maxv\" from 0 to 1."),
	B("TintText", "Tinted with the color of the text around it: white icons that follow the theme."),
	B("Animate", "An animated GIF or APNG plays (default); false: it stays on its first frame."),
	N("Loop", "Times an animation plays, 0 for forever. Default: what the file says."),
};
static const rvn_schema_attribute_t g_lottie_view[] = {
	F("Source", "Lottie file (.json: Bodymovin, exported from After Effects or LottieFiles)."),
	B("AutoPlay", "Plays as soon as it is loaded (default true)."),
	B("Loop", "Starts again at the end (default true); false: stops on its last frame and fires its action."),
	N("Speed", "Speed of the playback: 1 as the file says, 2 twice as fast, negative backwards."),
	C("Stretch", STRETCH, "How the animation fills its place (default Fit)."),
	V("Segment", "Frames played: \"from,to\" (an intro, then a loop of its middle)."),
	N("Frame", "Frame shown, from 0."),
	N("Progress", "Frame shown, as a share of the segment from 0 to 1."),
};
static const rvn_schema_attribute_t g_text_input[] = {
	T("Text", "The text."),
	T("Placeholder", "Shown, dimmed, while the input is empty."),
	B("Password", "Shows dots."),
	B("ReadOnly", "Can be selected and copied, not changed."),
	N("MaxLength", "Most characters accepted; 0 for no limit."),
	C("InputType", "Text|Email|Number|Decimal|Phone|Url|Search", "What it holds: picks the on-screen keyboard on mobile."),
	C("ReturnKey", "Default|Done|Go|Next|Search|Send", "The return key of the on-screen keyboard."),
	B("SpellCheck", "Underlines the misspelled words, with corrections on a right click (off by default)."),
	T("SpellLanguage", "Language of the spell checking (\"en_US\", \"fr\"...); none: the language of the application."),
	A("OnChanged", "Action fired at each change."),
	A("OnCommitted", "Action fired by Enter."),
};
static const rvn_schema_attribute_t g_spin_box[] = {
	N("Min", "Lowest value."),
	N("Max", "Highest value."),
	N("Value", "The value."),
	N("Step", "What the arrows add."),
	N("Decimals", "Digits shown after the point."),
	A("OnChanged", "Action fired when the value changes."),
};
static const rvn_schema_attribute_t g_combo_box[] = {
	L("Items", "The choices, separated by '|'."),
	N("Selected", "Which one is chosen, from 0; -1 for none."),
	B("Editable", "A text field: any text can be typed, not only the items."),
	B("Searchable", "Typing filters the list to the items that contain the text, without regard to case or accents."),
	T("Text", "The text of an editable combo box (the item equal to it is selected)."),
	A("OnChanged", "Action fired when the choice changes."),
};
static const rvn_schema_attribute_t g_list_view[] = {
	L("Items", "The rows, separated by '|'."),
	N("Selected", "Which row is selected, from 0; -1 for none."),
	A("OnChanged", "Action fired when the selection changes."),
	A("OnActivated", "Action fired by a double click or Enter."),
};
static const rvn_schema_attribute_t g_table[] = {
	L("Columns", "The headers of the columns, separated by '|' (or Column elements: Header, Width, Fill, Sortable, Align, Editable, Kind=\"Text|Check|Progress\")."),
	N("FrozenColumns", "The first columns that stay in place when the table scrolls sideways."),
	B("MultiSelect", "Ctrl/Cmd-click toggles rows; Shift selects an anchored range."),
	C("SelectionMode", "Single|Multiple|None", "One row at a time (default), any number of rows (Ctrl/Cmd+click, Shift+click, Shift+arrows, Space, Ctrl/Cmd+A), or none."),
	N("Selected", "Which row is selected, from 0; -1 for none."),
	N("SortColumn", "The column the rows are sorted by, from 0; -1 for none."),
	B("SortDescending", "Sorted from the largest to the smallest."),
	B("ShowHeader", "Shows the row of the headers."),
	B("GridLines", "Lines between the rows and the columns."),
	B("Striped", "Every other row a little darker."),
	A("OnActivated", "Action fired by a double click or Enter."),
};
static const rvn_schema_attribute_t g_tree_table[] = {
	L("Columns", "The headers of the columns, separated by '|' (or Column elements: Header, Width, Fill, Sortable, Align, Editable, Kind=\"Text|Check|Progress\"). The first column shows the hierarchy."),
	B("GuideLines", "Vertical lines that join the children of a node."),
	B("TypeSearch", "Typing the first letters of a name goes to it (default true)."),
	N("FrozenColumns", "The first columns that stay in place when the table scrolls sideways."),
	B("MultiSelect", "Ctrl/Cmd-click toggles rows; Shift selects an anchored range of the rows shown."),
	C("SelectionMode", "Single|Multiple|None", "One row at a time (default), any number of rows, or none."),
	N("Selected", "Which row shown is selected, from 0; -1 for none."),
	N("SortColumn", "The column the children of every node are sorted by, from 0; -1 for none."),
	B("SortDescending", "Sorted from the largest to the smallest."),
	B("ShowHeader", "Shows the row of the headers."),
	B("GridLines", "Lines between the rows and the columns."),
	B("Striped", "Every other row a little darker."),
	A("OnActivated", "Action fired by a double click or Enter."),
};
static const rvn_schema_attribute_t g_date_picker[] = {
	T("Date", "The date, \"YYYY-MM-DD\" or Today."),
	T("Min", "The earliest date that can be chosen, \"YYYY-MM-DD\"."),
	T("Max", "The latest date that can be chosen, \"YYYY-MM-DD\"."),
	C("FirstDayOfWeek", "Sunday|Monday|Saturday", "The day the weeks of the calendar start with (or 0 to 6)."),
	T("Format", "How the date is written: YYYY, MM, M, DD, D, MMMM, MMM, dddd, ddd; default YYYY-MM-DD."),
	T("TimeZone", "The time zone of the date for Rdate_picker_get_instant: \"Europe/Paris\"; empty: the zone of the system."),
	C("SelectionMode", "Single|Range", "One date (default) or a range of two: a first and a last day."),
	T("Selection", "The range, \"YYYY-MM-DD/YYYY-MM-DD\" (first and last day included); empty: none."),
	N("Months", "The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date."),
	N("MinDays", "The fewest days of a range the user chooses, both ends counted; 0: no limit."),
	N("MaxDays", "The most days of a range the user chooses, both ends counted; 0: no limit."),
	T("Placeholder", "Shown, dimmed, while a range picker has no range."),
	L("Presets", "Presets of a range in a column of the calendar: Today, Yesterday, Last7Days, Last30Days, ThisMonth, LastMonth."),
	A("OnChanged", "Action fired when the user chooses a date, or a whole range."),
};
static const rvn_schema_attribute_t g_time_picker[] = {
	T("Time", "The time, \"HH:MM\" or \"HH:MM:SS\"."),
	B("ShowSeconds", "Shows the seconds."),
	N("MinuteStep", "Step of the minutes for the arrows and the wheel."),
	C("Clock", "Auto|12|24", "12 hours with AM and PM, or 24 hours; Auto: as the locale does."),
	T("TimeZone", "The time zone of the time: \"America/New_York\", \"Europe/Paris\"; empty: the zone of the system."),
	B("ShowTimeZone", "Writes the time zone after the time (\"EST\", \"CET\", \"UTC+3\")."),
	T("Date", "The day of the time, for its time zone: \"YYYY-MM-DD\" or Today (default)."),
	A("OnChanged", "Action fired when the user changes the time."),
};
static const rvn_schema_attribute_t g_toast[] = {
	T("Text", "A message shown when the window opens."),
	N("Duration", "Seconds a message written here stays; 0: until hidden."),
	C("Kind", "Info|Success|Warning|Error", "The color of the dot before the message."),
	T("ActionText", "A button at the end of the message (\"Undo\")."),
	A("OnClicked", "Action fired by the button of the message."),
	C("Queue", "Replace|Sequence|Stack", "A message that comes while another is shown: takes its place, waits its turn, or stacks up."),
	N("MaxVisible", "How many messages a Stack shows at once (default 3)."),
};
static const rvn_schema_attribute_t g_breadcrumb[] = {
	L("Items", "The items, separated by '|' (or Item elements); the last one is the current place."),
	A("OnClicked", "Action fired when the user clicks an item."),
};
static const rvn_schema_attribute_t g_rating[] = {
	N("Value", "The score, from 0 to Max."),
	N("Max", "Number of stars."),
	B("AllowHalf", "Half stars can be chosen."),
	B("ReadOnly", "Shown only."),
	N("StarSize", "Size of a star."),
	A("OnChanged", "Action fired when the user changes the score."),
};
static const rvn_schema_attribute_t g_pagination[] = {
	N("PageCount", "Number of pages."),
	N("Page", "The current page, from 0."),
	N("Siblings", "Page numbers shown on each side of the current one."),
	A("OnChanged", "Action fired when the user goes to another page."),
};
static const rvn_schema_attribute_t g_plot[] = {
	T("Title", "The title over the data."),
	C("Legend", "Hidden|TopLeft|Top|TopRight|Right|BottomRight|Bottom|BottomLeft|Left|Outside", "Where the legend is."),
	B("Crosshair", "Lines across the data through the pointer."),
	B("MouseText", "The coordinates of the pointer in a corner of the data."),
	B("Tooltips", "The values of the point under the pointer, next to it."),
	B("Grid", "Lines at the ticks of X and Y."),
	T("XLabel", "The name of the horizontal axis (YLabel, X2Label, Y2Label for the others)."),
	C("XScale", "Linear|Log|SymLog", "How X spreads its values (YScale, X2Scale, Y2Scale)."),
	N("XMin", "The lowest X shown (YMin, X2Min, Y2Min); the axis then stops following the data."),
	N("XMax", "The highest X shown (YMax, X2Max, Y2Max)."),
	T("XFormat", "A printf format for the labels of X, \"%.1f s\" (YFormat...)."),
	N("XLinearThreshold", "SymLog: X is linear from minus this to this (default 1)."),
	B("XGrid", "Lines at the ticks of X (YGrid, X2Grid, Y2Grid)."),
	B("XInverted", "X grows to the left (YInverted: Y grows down)."),
	B("XLocked", "The user cannot move or zoom X (YLocked...)."),
	B("XVisible", "Shows or hides X (Y2Visible shows the right axis without a series on it)."),
	T("YLabel", "The name of the vertical axis on the left."),
	C("YScale", "Linear|Log|SymLog", "How Y spreads its values."),
	T("Y2Label", "The name of the vertical axis on the right."),
	C("Y2Scale", "Linear|Log|SymLog", "How the right axis spreads its values."),
	A("OnChanged", "Action fired while the user drags a drag line."),
};
static const rvn_schema_attribute_t g_pdf_view[] = {
	F("Source", "The PDF file shown."),
	T("Password", "The password of the document, when it has one."),
	C("Fit", "Width|Page|None", "How the pages are sized: the widest fills the width, the largest fits whole, or the Zoom."),
	N("Zoom", "A zoom of its own (1: the printed size); the fit becomes None."),
	N("Page", "The page shown at the top, counted from 1."),
	A("OnChanged", "Action fired when the current page changes as the user scrolls."),
};
static const rvn_schema_attribute_t g_chart[] = {
	C("Kind", "Pie|Donut|Gauge|Heatmap|Sparkline", "What the chart draws."),
	T("Title", "The title over a pie, a donut or a heatmap, under the value of a gauge."),
	T("Format", "A printf format for the values, with their unit: \"%.0f%%\", \"$%.2f\"."),
	K("Color", "The arc of a gauge outside the bands, the line of a sparkline (default: the accent)."),
	B("Legend", "The slices beside a pie or a donut, the scale under a heatmap."),
	N("Hole", "The hole of a donut, as a part of its radius (0.2 to 0.9)."),
	T("CenterText", "What the middle of a donut shows (default: the total)."),
	T("CenterCaption", "A small text under it."),
	N("Selected", "The slice lifted as selected, from 0 (-1: none)."),
	N("Min", "The lowest value of a gauge (default 0); a fixed lowest value for a heatmap or a sparkline."),
	N("Max", "The highest value of a gauge (default 100); a fixed highest value for a heatmap or a sparkline."),
	N("Value", "The value of a gauge."),
	V("Values", "The values of a sparkline."),
	B("Fill", "Shades the area under the line of a sparkline."),
	B("Marker", "A dot on the last value of a sparkline."),
	L("RowLabels", "The names of the rows of a heatmap, separated by '|' (or the Label of its Row elements)."),
	L("ColumnLabels", "The names of the columns of a heatmap, separated by '|'."),
	K("LowColor", "The color of the lowest values of a heatmap."),
	K("HighColor", "The color of the highest values of a heatmap."),
	A("OnClicked", "Action fired when the user clicks a slice or a cell."),
};
static const rvn_schema_attribute_t g_map_view[] = {
	N("Latitude", "Latitude of the center, in degrees (held within +/-85.0511)."),
	N("Longitude", "Longitude of the center, in degrees."),
	N("Zoom", "The zoom: 0 shows the whole world in one tile, each step doubles the scale."),
	N("MinZoom", "The smallest zoom the user can reach (default 0)."),
	N("MaxZoom", "The largest zoom the user can reach, and of the tiles asked for (default 19, at most 24)."),
	T("TilePath", "Reads the tiles from files: a path with {z}, {x} and {y} ({-y}: the row counted from the south, TMS)."),
	N("TileSize", "Logical size of a tile at a whole zoom (default 256, held within 16 .. 1024)."),
	T("Attribution", "The credit of the tiles, written in the bottom right corner."),
	A("OnChanged", "Action fired when the user moves or zooms the map."),
};
static const rvn_schema_attribute_t g_tree_view[] = {
	A("OnChanged", "Action fired when the selection changes."),
	A("OnActivated", "Action fired by a double click or Enter."),
};
static const rvn_schema_attribute_t g_tile_view[] = {
	N("TileWidth", "Width of a tile."),
	C("Layout", "Tiles|Rows", "Tiles: a grid. Rows: one item per line, as wide as the view, the icon on the left."),
	N("TileHeight", "Height of a tile, name included."),
	N("IconSize", "Size of the icon of a tile."),
	N("IconWidth", "Rows layout: width of the box of the icon (0: square)."),
	N("HeaderHeight", "Height of the header of a section (Rtile_view_set_sections)."),
	N("Spacing", "Space between the tiles."),
	T("EmptyText", "Text shown when there is no tile."),
	T("DragType", "Type given to Rdrag_begin when tiles are dragged; empty: no drag."),
	A("OnActivated", "Action fired by a double click or Enter."),
};
static const rvn_schema_attribute_t g_menu_bar[] = {
	B("Native", "false keeps the bar in the window on macOS too, instead of the menu bar of the system."),
};
static const rvn_schema_attribute_t g_menu[] = { T("Title", "Text of the menu in its bar, or in the menu that holds it.") };
static const rvn_schema_attribute_t g_menu_item[] = {
	T("Text", "Text of the item."),
	T("Shortcut", "Keys shown beside it and that fire it: \"Ctrl+S\"."),
	T("ShortcutText", "Display-only hint; overrides shortcut text without changing its binding."),
	B("Checkable", "Clicking it checks and unchecks it."),
	B("Checked", "Its state."),
	B("Separator", "A line instead of an item."),
	F("Icon", "Icon before the text: an icon of Raven (\"raven:save\") or an image file."),
	A("OnClicked", "Action fired by the item."),
};
static const rvn_schema_attribute_t g_system_web_view[] = {
	T("Url", "Address of the page shown (\"https://...\", \"file:///...\")."),
	F("Source", "A page of the computer (an .html file), found next to the document."),
	T("Html", "HTML shown as the page."),
	T("BaseUrl", "Where the relative addresses of Html are looked for."),
	A("OnChanged", "Action fired when the view shows another address."),
};
static const rvn_schema_attribute_t g_video_view[] = {
	F("Source", "A video or sound file, found next to the document."),
	T("Url", "An address the system streams (\"https://...\")."),
	B("AutoPlay", "Plays as soon as it is loaded."),
	B("Loop", "Starts again at the end."),
	B("Muted", "Without sound."),
	N("Volume", "Loudness, 0 to 1 (default 1)."),
	N("Rate", "Speed: 1 normal, 0.5 half, 2 twice."),
	B("Controls", "Play / pause, the time, a bar to go anywhere, the sound, over the bottom of the picture."),
	C("Stretch", STRETCH, "How the picture fills its place (Fit by default)."),
	A("OnChanged", "Action fired when it starts or stops playing, ends, or fails."),
};
static const rvn_schema_attribute_t g_viewport[] = {
	C("Stretch", STRETCH, "How the picture fills its place."),
	B("FlipY", "Turns the picture upside down (some renderers draw that way)."),
	B("Realtime", "Drawn again at every frame."),
	F("Source", "Image shown until the application draws."),
};
static const rvn_schema_attribute_t g_text_editor[] = {
	T("Text", "The text."),
	C("Language", "None|C|C++|C#|Java|JavaScript|TypeScript|Python|Rust|GLSL|JSON|CSS|XML|HTML", "Colors the text and helps while typing."),
	B("LineNumbers", "Shows the line numbers in a margin."),
	B("Wrap", "Long lines continue on the next row."),
	B("ReadOnly", "Can be scrolled, selected and copied, not changed."),
	T("Placeholder", "Shown, dimmed, while the editor is empty."),
	N("TabSize", "Width of a tab, in spaces."),
	B("TabSpaces", "The Tab key writes spaces."),
	B("Completion", "Proposes words while typing."),
	B("AutoPairs", "Closes brackets and quotes, indents after them."),
	N("TextSize", "Size of the text; 0 uses the theme."),
	N("Zoom", "Zoom of the text, 1 = 100 % (0.5 .. 4): Ctrl + wheel changes it."),
	B("Zoomable", "Ctrl + wheel, Ctrl + '+' / '-' / 0 zoom the text (on by default)."),
	F("Font", "Font file, or \"monospace\"."),
	B("Markdown", "The text is Markdown, styled where it is typed (the same as Language=\"Markdown\")."),
	B("FindBar", "The find bar (Ctrl+F, Ctrl+H) and its keys (on by default)."),
	T("Search", "Text searched for: its matches are highlighted."),
	B("Folding", "Regions of the text can be folded: markers beside the line numbers, Ctrl+Shift+[ and ] (on by default)."),
	B("SpellCheck", "Underlines the misspelled words, with corrections on a right click (off by default)."),
	T("SpellLanguage", "Language of the spell checking (\"en_US\", \"fr\"...); none: the language of the application."),
	A("OnChanged", "Action fired at each change."),
};
static const rvn_schema_attribute_t g_diff_view[] = {
	F("LeftSource", "The file before, compared with RightSource; its path is the name shown unless LeftName is given."),
	F("RightSource", "The file after."),
	T("Left", "The text before (or a <Left> element holding it)."),
	T("Right", "The text after (or a <Right> element holding it)."),
	T("LeftName", "Name shown over the text before (its extension chooses the colors of the code)."),
	T("RightName", "Name shown over the text after."),
	T("Patch", "A unified diff (git diff, diff -u) to show instead of two texts (or a <Patch> element holding it)."),
	F("PatchSource", "A file holding a unified diff."),
	C("Mode", "Unified|Split", "One column, or the two texts side by side (Split)."),
	N("Context", "Unchanged lines shown around each change (3); the others are folded. All, or -1: every line."),
	C("IgnoreWhitespace", "None|Trailing|All", "Spaces that do not count: none, those at the end of the lines, all of them."),
	B("IgnoreCase", "Upper and lower case letters are the same."),
	B("WordDiff", "Marks the words that changed inside a changed line (default true)."),
	B("LineNumbers", "The numbers of the lines of both sides (default true)."),
	C("Language", "None|C|C++|C#|Java|JavaScript|TypeScript|Python|Rust|GLSL|JSON|CSS|XML|HTML", "Colors the code; by default guessed from the extension of the names."),
	A("OnClicked", "Action fired when a line or its number is clicked."),
};
static const rvn_schema_attribute_t g_mermaid_view[] = {
	T("Text", "The diagram, in the language of Mermaid (or the text inside the element, best in a CDATA section)."),
	F("Source", "A file holding the diagram (.mmd)."),
	C("Fit", "Width|None|Contain", "Scaled down to the width (Width, the default), its own size (None), or scaled to fill the widget (Contain)."),
	N("Zoom", "A factor on the size of the diagram (1)."),
};

static const rvn_schema_attribute_t g_rich_text_editor[] = {
	T("Text", "The document, in Markdown (or the text inside the element)."),
	T("Markdown", "The document, in Markdown."),
	T("Html", "The document, in HTML (what it can hold of it)."),
	T("PlainText", "The document, as plain text: a paragraph per line."),
	T("Placeholder", "Shown, dimmed, while the document is empty."),
	B("ReadOnly", "Can be scrolled, selected and copied, not changed; links follow on a click."),
	B("Toolbar", "The toolbar of the looks and the kinds of paragraphs (on by default)."),
	B("MarkdownShortcuts", "What is typed as Markdown (\"# \", \"- \", **bold**...) is formatted as it is typed (on by default)."),
	B("SpellCheck", "Underlines the misspelled words, with corrections on a right click (off by default)."),
	T("SpellLanguage", "Language of the spell checking (\"en_US\", \"fr\"...); none: the language of the application."),
	N("TextSize", "Size of the text; 0 uses the theme."),
	F("Font", "Font file of the text (titles are made from it; code is monospace)."),
	A("OnChanged", "Action fired at each change."),
};
static const rvn_schema_attribute_t g_header_bar[] = {
	T("Title", "Text of the bar."),
	C("Buttons", "All|None|Close|Close,Minimize|Close,Maximize", "The window buttons the bar shows."),
	C("ButtonSide", "Right|Left", "Where the window buttons are (default: the side of the system, whatever the look)."),
	C("TitleAlign", "Center|Left", "Where the title is."),
	B("Background", "false leaves the bar without a surface, over what is behind."),
};
static const rvn_schema_attribute_t g_file_browser[] = {
	T("Directory", "Folder shown first."),
	C("Mode", "Open|Save|Folder", "What is being chosen."),
	T("Filter", "Patterns of the files shown: \"*.png;*.jpg\"."),
	T("FileName", "Save: the name proposed."),
	T("DefaultExtension", "Save: added to a name typed without one."),
	B("ShowHidden", "Shows the hidden files."),
	B("Multiple", "Open: several files can be chosen."),
	B("Controls", "false hides the name, the filter and the buttons."),
	B("Places", "false hides the list of places."),
};
static const rvn_schema_attribute_t g_dock_area[] = {
	C("FloatMode", "Window|InWindow", "Future floats use an OS window or a card inside the containing window."),
	B("Movable", "false keeps the panels where they are."),
	T("Layout", "An arrangement saved with Rdock_area_save_layout."),
	B("CloseHides", "The close button of a tab hides its panel (Rdock_area_open_panel brings it back) instead of deleting it."),
	B("Tearable", "false: a tab dragged out of the area does not take its panel to a window of its own."),
};
static const rvn_schema_attribute_t g_island[] = {
	B("Expanded", "Unfolded."),
	B("ExpandOnHover", "Unfolds while the pointer is over it."),
	B("ExpandOnClick", "A click unfolds it and folds it back."),
	B("Attached", "Hangs from the top edge, like a notch, instead of floating below it."),
	B("Notch", "On a screen with a camera housing (a MacBook), lives in it, outside of the window: it stays there when the window moves. Elsewhere it stays in the window."),
};
static const rvn_schema_attribute_t g_background_blur[] = {
	C("Style", "Plain|Frosted|Glass|Native", "Plain only blurs; Frosted adds a veil and grain; Glass bends light at its rim; Native shows the desktop, blurred by the system, through a window that is seen through."),
	N("Radius", "How far the blur spreads; 0 uses the theme."),
	K("Tint", "Color laid over what is blurred; its alpha is its strength."),
	N("Saturation", "Colors of what is behind: 1 unchanged, 0 gray, more than 1 vivid."),
	N("Grain", "Fine noise, from 0 to 1 (what keeps a blur from banding)."),
	N("Shadow", "Blur of the shadow under the panel; 0 = none."),
	V("Padding", "Space around the child."),
	N("CornerRadius", "Radius of the corners."),
};
static const rvn_schema_attribute_t g_color_picker[] = {
	K("Color", "The color."),
	K("Previous", "The color shown next to it, to compare."),
	B("Alpha", "Shows the opacity strip; false makes colors opaque."),
	B("Popup", "A swatch the size of a button, that opens the picker when clicked."),
	B("Compact", "Only the square, the hues and the opacity."),
	C("Numbers", "RGB|HSV", "The numbers shown under the square."),
	T("Swatches", "Colors proposed under the picker: \"#FF453A, #0A84FF, white\"."),
	A("OnChanged", "Action fired when the user changes the color."),
};
static const rvn_schema_attribute_t g_timeline[] = {
	N("Duration", "Length of the sequence, in seconds."),
	N("Time", "Where the playhead is, in seconds."),
	N("FrameRate", "Frames per second: times snap to frames and show as seconds:frames; 0 = none."),
	B("Snapping", "Items snap to frames, to the playhead and to each other."),
	N("ViewStart", "First second shown."),
	N("ViewEnd", "Last second shown."),
	B("Loop", "Playing starts again at the end."),
	B("Playing", "The playhead runs."),
	N("HeaderWidth", "Width of the names of the tracks; 0 fits the longest."),
	N("TrackHeight", "Height of the tracks that have none of their own; 0 follows the theme."),
	N("RulerHeight", "Height of the ruler of time; 0 follows the theme."),
	A("OnChanged", "Action fired when the user moves, stretches or removes something."),
	C("Preset", "Auto|Modern|Blueprint|Blender|Neon", "The look it starts from; Auto follows the theme of the window. Any part can then be changed: Clip.Glow=\"0.5\", Key.Shape=\"Circle\"..."),
	C("ClipStyle", "Solid|Gradient|Tint|Outline", "How the clips are filled (also ClipStyle on a Track, Style on a Clip)."),
	N("ClipRadius", "Corners of the clips."),
	C("KeyShape", "Diamond|Circle|Ring|Square|Triangle", "The form of the keys (also on a Track)."),
	N("KeySize", "Half the size of the keys."),
	C("GridStyle", "Lines|Dots|None", "The lines of time across the tracks."),
	K("PlayheadColor", "Color of the playhead."),
	N("PlayheadWidth", "Width of its line."),
};
static const rvn_schema_attribute_t g_block_editor[] = {
	N("Zoom", "Size of the canvas: 1 = life size."),
	B("Palette", "The column of blocks to drag from, on the left."),
	A("OnChanged", "Action fired when the user snaps, moves, edits or deletes blocks."),
};
static const rvn_schema_attribute_t g_node_graph[] = {
	N("Zoom", "Size of the canvas: 1 = life size."),
	N("CenterX", "What the middle of the widget shows, across the canvas."),
	N("CenterY", "What the middle of the widget shows, down the canvas."),
	B("Grid", "The dots of the canvas."),
	B("Minimap", "The whole graph, small, in a corner: a press or a drag there moves the view."),
	C("Flow", "Auto|true|false", "The pulses that run along the links: while the pointer is over the graph, always, or never."),
	B("ReadOnly", "The user can look, select and move the view, but not change the graph."),
	B("FrameAll", "Starts with every node in view."),
	A("OnChanged", "Action fired when the user links, unlinks, moves or removes something."),
	C("Preset", "Auto|Modern|Blueprint|Blender|Neon", "The look it starts from; Auto follows the theme of the window. Any part can then be changed: Link.Glow=\"1\", Node.CornerRadius=\"4\", Header.Gradient=\"#000\"..."),
	C("LinkShape", "Bezier|Straight|Step|Angled", "The form of the links (also LinkShape on a Type)."),
	N("LinkWidth", "Thickness of the links."),
	N("LinkGlow", "Light around the links, 0..1."),
	C("PinShape", "Circle|Ring|Square|Diamond|Triangle|Arrow", "The form of the pins (also Shape on a Type, an Input, an Output)."),
	N("PinSize", "Half the size of the pins."),
	C("GridStyle", "Dots|Lines|Cross|None", "The grid of the canvas."),
	N("GridSize", "Space between the points of the grid."),
	N("NodeRadius", "Corners of the nodes."),
	C("HeaderStyle", "Solid|Gradient|Stripe|Tint|Outline|None", "How the headers wear the color of their node (also on a Node)."),
	N("HeaderHeight", "Height of the headers of the nodes."),
};

typedef struct rvn_schema_tag_t {
	const char* tag;
	const rvn_schema_attribute_t* attributes;
	int count;
	const char* description;
} rvn_schema_tag_t;

#define TAG(tag, attributes, description) { tag, attributes, (int)RVN_COUNT_OF(attributes), description }
#define TAG_PLAIN(tag, description) { tag, NULL, 0, description }

static const rvn_schema_tag_t g_tags[] = {
	TAG("Window", g_window, "A window; it contains one element, and optionally an Island and Shortcut elements."),
	TAG("VBox", g_box, "Stacks its children from top to bottom."),
	TAG("HBox", g_box, "Lines its children up from left to right."),
	TAG("Grid", g_grid, "Places its children in rows and columns (Slot.Column, Slot.Row)."),
	TAG("UniformGrid", g_uniform_grid, "Cells of the same size, filled in order."),
	TAG_PLAIN("Overlay", "Puts its children on top of each other."),
	TAG("Border", g_border, "A surface with padding around one child."),
	TAG("SizeBox", g_size_box, "Gives one child a size or a shape."),
	TAG_PLAIN("Spacer", "Empty space."),
	TAG("ScrollBox", g_scroll_box, "Scrolls content that is larger than its place."),
	TAG("Splitter", g_splitter, "Panes separated by bars the user drags."),
	TAG("WrapBox", g_box, "Lines its children up and continues on the next line."),
	TAG_PLAIN("Canvas", "Places its children freely (Slot.Position, Slot.Size, Slot.Anchors)."),
	TAG("Switcher", g_switcher, "Shows one of its children."),
	TAG("TabView", g_tab_view, "Its children as tabs (Slot.Title)."),
	TAG("Carousel", g_carousel, "Its children as pages shown one at a time, swiped, with dots and arrows."),
	TAG("Expander", g_expander, "A header that shows and hides one child."),
	TAG("Label", g_label, "Text."),
	TAG("Button", g_button, "A button, with a text or with one child."),
	TAG("Checkbox", g_checkbox, "A box to check, a radio button or a switch."),
	TAG("Slider", g_slider, "A value chosen by dragging."),
	TAG("ProgressBar", g_progress_bar, "How far something is."),
	TAG("Image", g_image, "A picture."),
	TAG("LottieView", g_lottie_view, "A Lottie animation (Bodymovin JSON), played: shapes, gradients, trim paths, masks, mattes, precompositions."),
	TAG("TextInput", g_text_input, "One line of text to type."),
	TAG("SpinBox", g_spin_box, "A number to type or to step."),
	TAG("ComboBox", g_combo_box, "One choice in a list that drops down."),
	TAG("Separator", g_separator, "A line between things."),
	TAG("ListView", g_list_view, "Rows of text, one selected; any number of them."),
	TAG("TreeView", g_tree_view, "Rows inside rows, made of Item elements."),
	TAG("TileView", g_tile_view, "A grid of tiles, an icon over a name, given by the application (Rtile_view_set_items)."),
	TAG("MenuBar", g_menu_bar, "A bar of Menu elements; on macOS, shown in the menu bar of the system."),
	TAG("Menu", g_menu, "A menu: MenuItem, Separator and Menu elements."),
	TAG("MenuItem", g_menu_item, "An item of a menu."),
	TAG("Viewport", g_viewport, "A place the application draws in with its own renderer."),
	TAG("SystemWebView", g_system_web_view, "A web page shown by the engine of the system (WKWebView on macOS and iOS) over the widget; elsewhere a message."),
	TAG("VideoView", g_video_view, "A video (or a sound) played by the media framework of the system, with controls; elsewhere a message."),
	TAG_PLAIN("Custom", "A widget painted and measured by the application."),
	TAG("TextEditor", g_text_editor, "Text of several lines: notes, code."),
	TAG("MermaidView", g_mermaid_view, "A diagram written in Mermaid (flowchart, sequence, state, pie), drawn natively."),
	TAG("RichTextEditor", g_rich_text_editor, "Styled text edited: paragraphs, titles, lists, quotes, code; bold, italic, underlined, struck, links; read and written as Markdown, written as HTML."),
	TAG("DiffView", g_diff_view, "The differences between two texts or files, or a patch: one column or side by side, unchanged lines folded, the words that changed marked."),
	TAG("HeaderBar", g_header_bar, "The title bar of a window with a custom header; holds any widgets."),
	TAG("FileBrowser", g_file_browser, "Folders and files to choose from."),
	TAG("DockArea", g_dock_area, "Panels the user arranges by dragging their tabs."),
	TAG("Island", g_island, "A pill at the top of the window that unfolds: first child folded, second unfolded."),
	TAG("BackgroundBlur", g_background_blur, "A panel that shows what is behind it out of focus, around one child."),
	TAG("ColorPicker", g_color_picker, "Chooses a color: square, hues, opacity, code, numbers, swatches."),
	TAG("Timeline", g_timeline, "A sequencer: Track elements holding Clip and Key elements, and Marker elements."),
	TAG("BlockEditor", g_block_editor, "Blocks that snap into each other (Scratch): Kind elements (Name, Label, Shape, Category) and Category elements (Name, Color)."),
	TAG("Table", g_table, "Rows of cells under columns that can be resized and sorted: Column and Row elements; any number of rows."),
	TAG("TreeTable", g_tree_table, "A table whose rows nest (files and folders, an outline): Column elements, and Row (or Item) elements that hold rows, with Cells, Icon=\"raven:folder\", Expanded and HasChildren; sorting keeps the hierarchy."),
	TAG("DatePicker", g_date_picker, "A date, chosen in a calendar that drops down."),
	TAG("TimePicker", g_time_picker, "A time of the day: hours, minutes, optionally seconds."),
	TAG("Toast", g_toast, "A short message that rises over the content for a few seconds (in an Overlay)."),
	TAG("Breadcrumb", g_breadcrumb, "The path to the current place: links separated by chevrons."),
	TAG("Rating", g_rating, "A score shown and chosen with stars."),
	TAG("Pagination", g_pagination, "Page numbers with previous and next."),
	TAG("MapView", g_map_view, "A map of slippy-map tiles (Web Mercator z/x/y) given by the application or read from files: dragged, zoomed, with Marker elements (Latitude, Longitude, Label, Color)."),
	TAG("PdfView", g_pdf_view, "The pages of a PDF document, scrolled and zoomed (drawn by PDFium, loaded at run time)."),
	TAG("Chart", g_chart, "The charts of dashboards: a pie or a donut of Slice elements (Label, Value, Color), a gauge with Band elements (From, To, Color), a heatmap of Row elements (Label, Values), a sparkline of Values."),
	TAG("Plot", g_plot, "Curves of X / Y data: Series elements (Name, Color, Line, LineWidth, Marker, MarkerSize, MarkerFilled, Step, Fill, XAxis, Axis, MaxPoints, X and Y lists or Points \"x,y x,y\"), Scatter elements, and DragLine elements (Axis, Value, Label, Color)."),
	TAG("NodeGraph", g_node_graph, "Nodes linked by wires: Node elements (Input, Output, any widget), Link, Type and Group elements."),
};

static const rvn_schema_tag_t* rvn_schema_tag(const char* tag) {
	const rvn_widget_class_t* cls;
	size_t i;
	if (!tag) return NULL;
	for (i = 0; i < RVN_COUNT_OF(g_tags); i++) {
		if (rvn_stricmp(g_tags[i].tag, tag) == 0) return &g_tags[i];
	}
	/* another name of a class ("TextBlock", "Notch") */
	cls = rvn_widget_class_by_name(tag);
	if (!cls) return NULL;
	for (i = 0; i < RVN_COUNT_OF(g_tags); i++) {
		if (strcmp(g_tags[i].tag, cls->name) == 0) return &g_tags[i];
	}
	return NULL;
}

static int rvn_schema_is_window(const rvn_schema_tag_t* tag) {
	return tag == &g_tags[0];
}

/* ---------------------------------------------------------------------------
 *  Public API
 * ------------------------------------------------------------------------- */

int Rxml_get_tag_count(void) {
	return (int)RVN_COUNT_OF(g_tags);
}

const char* Rxml_get_tag_name(int index) {
	if (index < 0 || index >= (int)RVN_COUNT_OF(g_tags)) return NULL;
	return g_tags[index].tag;
}

const char* Rxml_get_tag_description(const char* tag) {
	const rvn_schema_tag_t* entry = rvn_schema_tag(tag);
	return entry ? entry->description : "";
}

int Rxml_get_tag_children(const char* tag) {
	const rvn_schema_tag_t* entry = rvn_schema_tag(tag);
	const rvn_widget_class_t* cls;
	if (!entry) return 2;
	if (rvn_schema_is_window(entry)) return 1;
	cls = rvn_widget_class_by_name(entry->tag);
	if (!cls) return 2;
	if (cls->flags & RVN_CF_NO_CHILDREN) return 0;
	return (cls->flags & RVN_CF_SINGLE_CHILD) ? 1 : 2;
}

/* The parameters of a tag declared with <Widget>. */
static int rvn_schema_parameter_count(const char* tag) {
	int count = 0;
	while (rvn_xml_component_parameter(tag, count, NULL, NULL)) count++;
	return count;
}

int Rxml_get_attribute_count(const char* tag) {
	const rvn_schema_tag_t* entry = rvn_schema_tag(tag);
	int shared = (int)(RVN_COUNT_OF(g_widget) + RVN_COUNT_OF(g_slot) + RVN_COUNT_OF(g_touch) + RVN_COUNT_OF(g_colors) + RVN_COUNT_OF(g_metrics));
	if (!tag) return 0;
	if (entry) return rvn_schema_is_window(entry) ? entry->count + (int)RVN_COUNT_OF(g_window_touch) : entry->count + shared;
	return rvn_schema_parameter_count(tag) + shared;
}

int Rxml_get_attribute_info(const char* tag, int index, RXmlAttributeInfo* info) {
	static const struct { const rvn_schema_attribute_t* attributes; int count; const char* group; } shared[] = {
		{ g_widget, (int)RVN_COUNT_OF(g_widget), "Widget" },
		{ g_slot, (int)RVN_COUNT_OF(g_slot), "Slot" },
		{ g_touch, (int)RVN_COUNT_OF(g_touch), "Touch" },
		{ g_colors, (int)RVN_COUNT_OF(g_colors), "Colors" },
		{ g_metrics, (int)RVN_COUNT_OF(g_metrics), "Metrics" }
	};
	const rvn_schema_tag_t* entry = rvn_schema_tag(tag);
	const rvn_schema_attribute_t* attribute = NULL;
	const char* group = NULL;
	size_t i;

	if (info) memset(info, 0, sizeof(*info));
	if (!tag || !info || index < 0) return R_FALSE;
	if (entry) {
		if (index < entry->count) {
			attribute = &entry->attributes[index];
			group = entry->tag;
		} else if (rvn_schema_is_window(entry)) {
			index -= entry->count;
			if (index >= (int)RVN_COUNT_OF(g_window_touch)) return R_FALSE;
			attribute = &g_window_touch[index];
			group = "Touch";
		}
		index -= entry->count;
	} else {
		const char* name;
		const char* default_value;
		if (rvn_xml_component_parameter(tag, index, &name, &default_value)) {
			info->name = name;
			info->type = R_XML_TEXT;
			info->group = tag;
			info->description = default_value;
			return R_TRUE;
		}
		index -= rvn_schema_parameter_count(tag);
	}
	for (i = 0; !attribute && i < RVN_COUNT_OF(shared); i++) {
		if (index < shared[i].count) {
			attribute = &shared[i].attributes[index];
			group = shared[i].group;
		}
		index -= shared[i].count;
	}
	if (!attribute) return R_FALSE;
	info->name = attribute->name;
	info->type = attribute->type;
	info->choices = attribute->choices;
	info->group = group;
	info->description = attribute->description;
	return R_TRUE;
}
