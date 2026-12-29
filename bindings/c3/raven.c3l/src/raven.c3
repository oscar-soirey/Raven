// Raven for C3.
//
// Generated from the C headers by tools/bindgen/gen_c3.py (Raven 0.3.1): do not edit.
//
// The C API with the names of C3: types and constsets in PascalCase without
// the R (RWidgetType is WidgetType), their values without their common prefix
// (R_WIDGET_BUTTON is WidgetType.BUTTON), constants in MACRO_CASE (R_INVALID_ID
// is INVALID_ID), functions in snake_case. Texts are ZString: a string literal
// passes as it is, a String through .zstr_tcopy() (or any zero-terminated copy).
// It is written over raven::c, the C API as it is, which is there for anything
// this module does not cover.
//
//   - a type for each kind of handle (Window, Widget, Button, TextEditor,
//     XmlNode...), whose methods are the C functions of that object:
//     Rbutton_set_text(button, "OK") is button.set_text("OK"). The types are
//     typedefs of Id, inline the one in the other (a Button is a Widget, a
//     Widget is an Id); a cast goes the other way: (Button)widget;
//   - what makes a handle is a function: button_create("OK") returns a Button;
//   - the errors of Raven (RError) are faults, ERROR_INVALID_ID...: what can
//     fail returns an Optional, with the fault of Rerror_get_last (or
//     ERROR_FAILED when nothing was recorded); check() returns the last error;
//   - what answers yes or no returns a bool, and takes a bool for R_TRUE;
//   - Painter is what a paint callback draws with: painter.rect(...).
//
//   import raven;
//
//   fn int main()
//   {
//       raven::init(Backend.VULKAN)!!;
//       defer raven::shutdown();
//       Window window = raven::window_create("Hello", 400, 200, WindowFlags.DEFAULT);
//       Button button = raven::button_create("Quit");
//       button.set_clicked_callback(fn (Id b, void* data) { raven::quit(0); }, null);
//       window.set_content(button);
//       while (raven::wait_frame(-1.0)) {}
//       return raven::get_exit_code();
//   }
module raven;

import raven::c;

<* A handle of the library: a window, a widget, a font... INVALID_ID names nothing. *>
typedef Id = uint;

const CInt VERSION_MAJOR = 0;
const CInt VERSION_MINOR = 3;
const CInt VERSION_PATCH = 1;
const ZString API_VERSION = "0.3";
const CInt FALSE = 0;
const CInt TRUE = 1;
const Id INVALID_ID = (Id)0xFFFFFFFF;
const CInt PRIM_RECT = 0;
const CInt PRIM_GLYPH = 1;
const CInt PRIM_SHADOW = 2;
const CInt PRIM_LINE = 3;
const CInt PRIM_TRIANGLE = 4;
const CInt PRIM_GLASS = 5;
const CInt PRIM_BLUR = 6;
const CInt PRIM_CURVE = 7;
const CInt PRIM_SHADER = 8;
const CInt PRIM_MASK = 15;
const CInt INSTANCE_TEXTURED = 16;
const CInt INSTANCE_NO_POINTER = 32;

<* Whether the handle names something (is not INVALID_ID). *>
fn bool Id.is_valid(self) @inline => self != INVALID_ID;

<* The errors of Raven (Error) as faults, and ERROR_FAILED for a failure without one. *>
excuse
	ERROR_INVALID_ID,
	ERROR_INVALID_ENUM,
	ERROR_INVALID_VALUE,
	ERROR_INVALID_OPERATION,
	ERROR_BACKEND,
	ERROR_PLATFORM,
	ERROR_OUT_OF_MEMORY,
	ERROR_INVALID_FILE_FORMAT,
	ERROR_FILE_NOT_FOUND,
	ERROR_XML,
	ERROR_WRONG_THREAD,
	ERROR_SCRIPT,
	ERROR_FAILED;

<* The fault of an error; ERROR_FAILED for NO_ERROR. *>
fn fault Error.to_fault(self)
{
	switch (self)
	{
		case Error.INVALID_ID: return ERROR_INVALID_ID;
		case Error.INVALID_ENUM: return ERROR_INVALID_ENUM;
		case Error.INVALID_VALUE: return ERROR_INVALID_VALUE;
		case Error.INVALID_OPERATION: return ERROR_INVALID_OPERATION;
		case Error.BACKEND: return ERROR_BACKEND;
		case Error.PLATFORM: return ERROR_PLATFORM;
		case Error.OUT_OF_MEMORY: return ERROR_OUT_OF_MEMORY;
		case Error.INVALID_FILE_FORMAT: return ERROR_INVALID_FILE_FORMAT;
		case Error.FILE_NOT_FOUND: return ERROR_FILE_NOT_FOUND;
		case Error.XML: return ERROR_XML;
		case Error.WRONG_THREAD: return ERROR_WRONG_THREAD;
		case Error.SCRIPT: return ERROR_SCRIPT;
		default: return ERROR_FAILED;
	}
}

<* The last error recorded (and cleared) as a fault, ERROR_FAILED when there is none. *>
fn fault last_fault()
{
	Error error = (Error)c::r_error_get_last(null, null);
	return error.to_fault();
}

<*
 Returns the last error recorded (and clears it) as a fault: raven::check()!;
 Nothing when no error was recorded.
*>
fn void? check()
{
	Error error = (Error)c::r_error_get_last(null, null);
	if (error != Error.NO_ERROR) return error.to_fault()~;
}

constset Backend : CInt
{
	<* The renderer of the platform: WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise. *>
	DEFAULT = 0,
	<* Built-in Vulkan renderer. *>
	VULKAN = 1,
	<* Renders nothing. Used for headless runs and unit tests. *>
	NULL = 2,
	<* Backend supplied with Rbackend_register (see raven_backend.h). *>
	CUSTOM = 3,
	<* Browser renderer (Emscripten, WebGL 2). *>
	WEBGL = 4,
	<* Built-in Metal renderer (macOS, iOS). *>
	METAL = 5,
}

constset Error : CInt
{
	NO_ERROR = 0x0070,
	INVALID_ID = 0x0071,
	INVALID_ENUM = 0x0072,
	INVALID_VALUE = 0x0073,
	INVALID_OPERATION = 0x0074,
	BACKEND = 0x0075,
	PLATFORM = 0x0076,
	OUT_OF_MEMORY = 0x0077,
	INVALID_FILE_FORMAT = 0x0078,
	FILE_NOT_FOUND = 0x0079,
	XML = 0x007A,
	WRONG_THREAD = 0x007B,
	<* A diagnostic of Raven Script (raven_script.h): the text is the whole message, "error[RS102]: ...". *>
	SCRIPT = 0x007C,
}

constset Severity : CInt
{
	WEAK_WARNING = 0x0080,
	WARNING = 0x0081,
	ERROR = 0x0082,
	FATAL = 0x0083,
}

<*
 What the system does with the application, on iOS and Android (desktop
 systems send none of these). A pause is not always followed by
 R_APP_DID_PAUSE: pulling down the notifications (iOS) or a dialog of the
 system in front (Android) gives R_APP_WILL_PAUSE, then R_APP_DID_RESUME.
 At the start, R_APP_WILL_RESUME and R_APP_DID_RESUME may come too.

   leaving the front   R_APP_WILL_PAUSE    still seen: save what must not be lost
   in the background   R_APP_DID_PAUSE     not seen, no GPU work: Raven stops drawing
   coming back         R_APP_WILL_RESUME   Raven draws again
   in front again      R_APP_DID_RESUME    takes input again
*>
constset AppEvent : CInt
{
	<* The application is about to leave the front (home, app switcher, a call). Save the state now. *>
	WILL_PAUSE = 0x0B80,
	<* The application is in the background: Raven has stopped drawing, and waited until the GPU was idle. *>
	DID_PAUSE = 0x0B81,
	<* The application is coming back to the front: Raven draws again. *>
	WILL_RESUME = 0x0B82,
	<* The application is in front and takes input again. *>
	DID_RESUME = 0x0B83,
	<* The system is low on memory: free what can be made again. Raven then drops its own caches and trims its heap. *>
	LOW_MEMORY = 0x0B84,
	<* The application is about to end (Android: the activity is finishing; its window is closed right after). *>
	WILL_TERMINATE = 0x0B85,
}

constset WindowFlags : CInt
{
	DEFAULT = 0,
	NO_RESIZE = 1,
	HIDDEN = 2,
	BORDERLESS = 4,
	MAXIMIZED = 8,
	<*
	 No title bar from the OS: the content covers the whole window and
	 draws its own header, with a R_WIDGET_HEADER_BAR (raven_shell.h) or
	 with any widget given to Rwidget_set_window_drag. The window is still
	 moved, resized, snapped and maximized by the OS, as it does for its own
	 title bars.
	*>
	CUSTOM_HEADER = 0x0010,
	<*
	 The window can be seen through: where the application draws nothing
	 opaque, what is behind the window on the screen shows (the desktop,
	 the other applications), not a color of the application. Glass then
	 looks at the screen itself. What the OS does to what shows through is
	 chosen with Rwindow_set_backdrop. See RBackdrop for what each window
	 system can do.
	*>
	TRANSPARENT = 0x0020,
	<*
	 A splash screen: shown while the application starts. No frame (it
	 implies R_WINDOW_BORDERLESS and R_WINDOW_NO_RESIZE, and cancels
	 R_WINDOW_MAXIMIZED and R_WINDOW_CUSTOM_HEADER), centered on the screen
	 before it is first shown and again when its size changes, above the
	 other windows, out of the taskbar and of Alt+Tab (Windows), of the
	 Window menu and of Cmd+` (macOS), typed _NET_WM_WINDOW_TYPE_SPLASH on
	 X11. Wayland gives it no place of its own: it is a window without frame
	 there. The application destroys it once its main window is ready
	 (creating the main window first keeps Ris_running true).
	*>
	SPLASH_SCREEN = 0x0040,
}

<* Whether every flag of `flags` is set. *>
fn bool WindowFlags.has(self, WindowFlags flags) @inline => (self & flags) == flags;

<* Where a window in picture in picture goes (Rwindow_set_picture_in_picture_layout). *>
constset PictureInPictureCorner : CInt
{
	BOTTOM_RIGHT = 0x0780,
	BOTTOM_LEFT = 0x0781,
	TOP_RIGHT = 0x0782,
	TOP_LEFT = 0x0783,
}

<*
 What is seen behind a window created with R_WINDOW_TRANSPARENT.

   Windows 11          every value
   Windows 10          TRANSPARENT, BLUR, ACRYLIC (MICA gives ACRYLIC)
   macOS               TRANSPARENT; other backdrops fall back to transparency
   X11                 TRANSPARENT with any compositing manager; BLUR where
                       the compositor blurs on request (KWin; picom and
                       others with their own settings); ACRYLIC and MICA
                       give BLUR
   no compositor       nothing: the window stays opaque
*>
constset Backdrop : CInt
{
	<* Opaque: the window color, or the wallpaper of the theme. *>
	NONE = 0x0400,
	<* The screen behind the window, as it is. *>
	TRANSPARENT = 0x0401,
	<* The screen behind the window, blurred by the OS. *>
	BLUR = 0x0402,
	<* Blurred, tinted and grained by the OS (the acrylic of Windows). *>
	ACRYLIC = 0x0403,
	<* A soft tint taken from the wallpaper of the desktop (the mica of Windows 11). *>
	MICA = 0x0404,
}

constset WindowSystem : CInt
{
	NONE = 0x0090,
	WIN32 = 0x0091,
	X11 = 0x0092,
	WAYLAND = 0x0093,
	COCOA = 0x0094,
	EMSCRIPTEN = 0x0095,
	ANDROID = 0x0096,
	UIKIT = 0x0097,
}

<*
 Whether the state of a widget is remembered with the window it is in
 (Rwidget_set_remember, Remember="..." in XML). See Rwindow_set_remember.
*>
constset Remember : CInt
{
	<* Named Splitters, TabViews, Switchers, Tables, TreeViews, Expanders and DockAreas are remembered; ScrollBoxes are not. *>
	DEFAULT = 0x0D10,
	<* Remembered when it has a name, a ScrollBox (its scroll offset) too. *>
	ALWAYS = 0x0D11,
	<* Neither the widget nor what it contains is remembered. *>
	NEVER = 0x0D12,
}

<* What a text input holds: on mobile it picks the on-screen keyboard (letters, @, digits...). *>
constset TextInputType : CInt
{
	TEXT = 0x0B60,
	EMAIL = 0x0B61,
	NUMBER = 0x0B62,
	<* Digits and a decimal separator. *>
	DECIMAL = 0x0B63,
	PHONE = 0x0B64,
	URL = 0x0B65,
	SEARCH = 0x0B66,
}

<* The label and meaning of the return key of the on-screen keyboard. Enter does the same on every key. *>
constset ReturnKey : CInt
{
	DEFAULT = 0x0B70,
	DONE = 0x0B71,
	GO = 0x0B72,
	NEXT = 0x0B73,
	SEARCH = 0x0B74,
	SEND = 0x0B75,
}

<* Edges and corners of a window, for Rwindow_begin_resize. *>
constset WindowEdge : CInt
{
	LEFT = 0x00D0,
	RIGHT = 0x00D1,
	TOP = 0x00D2,
	BOTTOM = 0x00D3,
	TOP_LEFT = 0x00D4,
	TOP_RIGHT = 0x00D5,
	BOTTOM_LEFT = 0x00D6,
	BOTTOM_RIGHT = 0x00D7,
}

constset MouseButton : CInt
{
	LEFT = 0,
	RIGHT = 1,
	MIDDLE = 2,
	X1 = 3,
	X2 = 4,
}

constset Modifier : CInt
{
	SHIFT = 1,
	CTRL = 2,
	ALT = 4,
	SUPER = 8,
}

<* Whether every flag of `flags` is set. *>
fn bool Modifier.has(self, Modifier flags) @inline => (self & flags) == flags;

constset Cursor : CInt
{
	ARROW = 0x00B0,
	IBEAM = 0x00B1,
	HAND = 0x00B2,
	CROSSHAIR = 0x00B3,
	RESIZE_H = 0x00B4,
	RESIZE_V = 0x00B5,
	RESIZE_NWSE = 0x00B6,
	RESIZE_NESW = 0x00B7,
	MOVE = 0x00B8,
	NOT_ALLOWED = 0x00B9,
	<* No pointer at all (a game that hides it). Windows; elsewhere the arrow. *>
	NONE = 0x00BA,
}

<* Keyboard keys. Printable keys use their upper-case ASCII code. *>
constset Key : CInt
{
	UNKNOWN = 0,
	SPACE = 0x0020,
	APOSTROPHE = 0x0027,
	COMMA = 0x002C,
	MINUS = 0x002D,
	PERIOD = 0x002E,
	SLASH = 0x002F,
	KEY_0 = 0x0030,
	KEY_1 = 0x0031,
	KEY_2 = 0x0032,
	KEY_3 = 0x0033,
	KEY_4 = 0x0034,
	KEY_5 = 0x0035,
	KEY_6 = 0x0036,
	KEY_7 = 0x0037,
	KEY_8 = 0x0038,
	KEY_9 = 0x0039,
	SEMICOLON = 0x003B,
	EQUAL = 0x003D,
	A = 0x0041,
	B = 0x0042,
	C = 0x0043,
	D = 0x0044,
	E = 0x0045,
	F = 0x0046,
	G = 0x0047,
	H = 0x0048,
	I = 0x0049,
	J = 0x004A,
	K = 0x004B,
	L = 0x004C,
	M = 0x004D,
	N = 0x004E,
	O = 0x004F,
	P = 0x0050,
	Q = 0x0051,
	R = 0x0052,
	S = 0x0053,
	T = 0x0054,
	U = 0x0055,
	V = 0x0056,
	W = 0x0057,
	X = 0x0058,
	Y = 0x0059,
	Z = 0x005A,
	LEFT_BRACKET = 0x005B,
	BACKSLASH = 0x005C,
	RIGHT_BRACKET = 0x005D,
	GRAVE = 0x0060,
	ESCAPE = 0x0100,
	ENTER = 0x0101,
	TAB = 0x0102,
	BACKSPACE = 0x0103,
	INSERT = 0x0104,
	DELETE = 0x0105,
	RIGHT = 0x0106,
	LEFT = 0x0107,
	DOWN = 0x0108,
	UP = 0x0109,
	PAGE_UP = 0x010A,
	PAGE_DOWN = 0x010B,
	HOME = 0x010C,
	END = 0x010D,
	CAPS_LOCK = 0x010E,
	PRINT_SCREEN = 0x010F,
	PAUSE = 0x0110,
	F1 = 0x0111,
	F2 = 0x0112,
	F3 = 0x0113,
	F4 = 0x0114,
	F5 = 0x0115,
	F6 = 0x0116,
	F7 = 0x0117,
	F8 = 0x0118,
	F9 = 0x0119,
	F10 = 0x011A,
	F11 = 0x011B,
	F12 = 0x011C,
	KP_0 = 0x011D,
	KP_1 = 0x011E,
	KP_2 = 0x011F,
	KP_3 = 0x0120,
	KP_4 = 0x0121,
	KP_5 = 0x0122,
	KP_6 = 0x0123,
	KP_7 = 0x0124,
	KP_8 = 0x0125,
	KP_9 = 0x0126,
	KP_DECIMAL = 0x0127,
	KP_DIVIDE = 0x0128,
	KP_MULTIPLY = 0x0129,
	KP_SUBTRACT = 0x012A,
	KP_ADD = 0x012B,
	KP_ENTER = 0x012C,
	LEFT_SHIFT = 0x012D,
	LEFT_CTRL = 0x012E,
	LEFT_ALT = 0x012F,
	LEFT_SUPER = 0x0130,
	RIGHT_SHIFT = 0x0131,
	RIGHT_CTRL = 0x0132,
	RIGHT_ALT = 0x0133,
	RIGHT_SUPER = 0x0134,
	MENU = 0x0135,
	COUNT = 0x0136,
}

constset EventType : CInt
{
	NONE = 0x00C0,
	MOUSE_MOVE = 0x00C1,
	MOUSE_DOWN = 0x00C2,
	MOUSE_UP = 0x00C3,
	MOUSE_WHEEL = 0x00C4,
	MOUSE_ENTER = 0x00C5,
	MOUSE_LEAVE = 0x00C6,
	KEY_DOWN = 0x00C7,
	KEY_UP = 0x00C8,
	<* A character was typed. `codepoint` holds the Unicode scalar value. *>
	TEXT = 0x00C9,
	FOCUS_GAINED = 0x00CA,
	FOCUS_LOST = 0x00CB,
}

<* Moments of a drag coming from another application (files from the file manager, text...). *>
constset DropPhase : CInt
{
	<* The pointer came over the target. *>
	ENTER = 0x00E0,
	<* It moves over the target. *>
	MOVE = 0x00E1,
	<* It left the target without dropping. *>
	LEAVE = 0x00E2,
	<* The user dropped: `paths` and `text` hold what was dropped. *>
	DROPPED = 0x00E3,
}

<* What the application that takes a drag does with it (Rdrag_begin_external): a bitmask of what is allowed, or the one done. *>
constset DragOperation : CInt
{
	<* Nothing was taken: dropped where nothing accepted it, or cancelled. *>
	NONE = 0,
	<* The target made a copy: the source keeps its data. *>
	COPY = 1,
	<* The target took the data: the source removes it (a file the file manager moved...). *>
	MOVE = 2,
	<* The target made a link, an alias or a shortcut to it. *>
	LINK = 4,
}

<* Whether every flag of `flags` is set. *>
fn bool DragOperation.has(self, DragOperation flags) @inline => (self & flags) == flags;

<* What a finger does on a widget (Rwidget_set_touch_mode). *>
constset TouchMode : CInt
{
	<* The finger scrolls what scrolls under it, and is a mouse elsewhere (default). *>
	AUTO = 0x0480,
	<* A finger moving on the widget always scrolls what contains it, even over a control that drags. *>
	SCROLL = 0x0481,
	<* The finger is a mouse on the widget: pressing presses at once, moving drags, nothing scrolls. *>
	MOUSE = 0x0482,
	<* Fingers are ignored on the widget (only its touch callback sees them): a surface for the pen. *>
	NONE = 0x0483,
}

constset TouchPhase : CInt
{
	<* A finger came down. *>
	DOWN = 0x0490,
	MOVE = 0x0491,
	<* The finger was lifted. *>
	UP = 0x0492,
	<* The system took the finger away (a gesture of its own, the window lost it): nothing must happen as for a lift. *>
	CANCEL = 0x0493,
}

constset PenPhase : CInt
{
	<* The tip touched the screen. *>
	DOWN = 0x04A0,
	<* The pen moves while touching. *>
	MOVE = 0x04A1,
	<* The tip left the screen. *>
	UP = 0x04A2,
	<* The pen moves near the screen without touching it. *>
	HOVER = 0x04A3,
	<* The pen went out of reach. *>
	LEAVE = 0x04A4,
}

<* Buttons on the side of a pen (RPenEvent::buttons). *>
constset PenButton : CInt
{
	BARREL = 1,
	BARREL2 = 2,
}

<* Whether every flag of `flags` is set. *>
fn bool PenButton.has(self, PenButton flags) @inline => (self & flags) == flags;

constset GesturePhase : CInt
{
	<* A second finger came down (a touch screen), or the system recognized a gesture (a trackpad). *>
	BEGIN = 0x04B0,
	UPDATE = 0x04B1,
	<* Fewer than two fingers remain, or the fingers left the trackpad (RGestureEvent::cancelled: the system took the gesture back). *>
	END = 0x04B2,
}

<* What the fingers of a gesture do (RGestureEvent::kind). *>
constset GestureKind : CInt
{
	<* Two fingers that pinch, turn and move together: scale, rotation and pan. *>
	PINCH = 0x04C0,
	<*
	 Three or more fingers that move together on a trackpad: only the pan
	 (scale stays 1). By default, a swipe across goes back or forward.
	*>
	SWIPE = 0x04C1,
}

<* Where the fingers of a gesture are (RGestureEvent::device). *>
constset GestureDevice : CInt
{
	<* On the screen: the library recognized the gesture. *>
	TOUCHSCREEN = 0x04D0,
	<* On a trackpad: the system recognized the gesture; the fingers are not on the window (x, y is the pointer). *>
	TRACKPAD = 0x04D1,
}

<*
 The looks. Each one comes dark and light.

 Raven's looks are the default; the ones of the platforms imitate them
 closely (their shapes, colors, sizes, states and motion), without using
 their widgets. The looks of the platforms are opaque, except macOS Glass
 (macOS 26), whose bars, menus and floating surfaces are glass as on the
 system; the glass materials themselves (Rtheme_set_material) belong to
 the glass looks of Raven.
*>
constset Look : CInt
{
	<* Raven, flat and dense, for tools. The look at start. *>
	RAVEN_DARK = 0x00E0,
	RAVEN_LIGHT = 0x00E1,
	<*
	 Raven in glass: controls are capsules of translucent glass that refract
	 and blur what is behind them, catch the light on their rim and react
	 to the pointer with short animations. Windows get a soft colored
	 background unless they have their own (Rwindow_set_background,
	 Rwindow_set_clear_color).
	*>
	RAVEN_GLASS_DARK = 0x00E2,
	RAVEN_GLASS_LIGHT = 0x00E3,
	<*
	 High contrast, for low vision: pure black and white, yellow (or blue)
	 focus and selection, thick borders, larger text (raven_accessibility.h,
	 Raccessibility_set_high_contrast).
	*>
	RAVEN_HIGH_CONTRAST_DARK = 0x00E4,
	RAVEN_HIGH_CONTRAST_LIGHT = 0x00E5,
	<*
	 Windows 11 (Fluent): its controls, its colors, the accent color the
	 user chose (on Windows), the Segoe UI font when the system has it, and
	 motion without bounce.
	*>
	WINDOWS_DARK = 0x00E6,
	WINDOWS_LIGHT = 0x00E7,
	<*
	 macOS (Sequoia, Aqua): its controls, its colors, the accent color the
	 user chose (on macOS), the San Francisco font when the system has it,
	 no change under the pointer, and selections in the accent color.
	*>
	MACOS_DARK = 0x00E8,
	MACOS_LIGHT = 0x00E9,
	<*
	 GNOME (libadwaita), the desktop of most Linux distributions: flat
	 rounded controls, the accent and the font of the desktop (on Linux).
	*>
	GNOME_DARK = 0x00EA,
	GNOME_LIGHT = 0x00EB,
	<*
	 The look of the platform the application runs on: Windows on Windows,
	 macOS on macOS (macOS Glass from macOS 26 on), GNOME on Linux and the
	 other systems.
	*>
	NATIVE_DARK = 0x00EC,
	NATIVE_LIGHT = 0x00ED,
	<*
	 macOS 26 (Tahoe, Liquid Glass): the controls of macOS, larger and
	 rounder, and glass where the system puts it, on what floats above the
	 content: header bars and their buttons, menus, drop-down lists,
	 tooltips, sheets; the knobs of sliders and switches turn into a lens
	 of clear glass while they are held. The content itself (fields, lists,
	 text) stays opaque. The accent color and the font of the system, on
	 macOS.
	*>
	MACOS_GLASS_DARK = 0x00EE,
	MACOS_GLASS_LIGHT = 0x00EF,
}

<*
 Deprecated: The built-in themes of Raven 0.2, now looks: R_THEME_DARK is
 R_LOOK_RAVEN_DARK and so on, and Rtheme_apply is Rlook_set.
*>
constset Theme : CInt
{
	<* Flat, dense themes for tools. *>
	DARK = 0x00E0,
	LIGHT = 0x00E1,
	<*
	 Glass themes: controls are capsules of translucent glass that refract
	 and blur what is behind them, catch the light on their rim and react
	 to the pointer with short animations. Windows get a soft colored
	 background unless they have their own (Rwindow_set_background,
	 Rwindow_set_clear_color).
	*>
	GLASS_DARK = 0x00E2,
	GLASS_LIGHT = 0x00E3,
	<*
	 High contrast, for low vision: pure black and white, yellow (or blue)
	 focus and selection, thick borders, larger text (raven_accessibility.h,
	 Raccessibility_set_high_contrast).
	*>
	HIGH_CONTRAST_DARK = 0x00E4,
	HIGH_CONTRAST_LIGHT = 0x00E5,
}

<*
 What surfaces are made of, from the clearest to the most opaque. A theme
 has one material for everything (Rtheme_set_material); any widget can be
 given its own (Rwidget_set_material, Material="..." in XML).

 The three glasses share the same anatomy (a tint over what is behind, a
 rim that bends it and catches the light, a shadow) and differ by how much
 they let through. Within one material, surfaces are also told apart by
 their height above the window: bars lie flat, panels float a little,
 controls a little more, menus and dialogs highest; each level has a
 brighter rim and a deeper shadow than the one below.
*>
constset Material : CInt
{
	<* Opaque: filled with the colors of the theme. The material of R_THEME_DARK and R_THEME_LIGHT. *>
	SOLID = 0x02E0,
	<* Clear glass: what is behind stays sharp enough to be recognized, strongly bent at the rim. *>
	GLASS = 0x02E1,
	<* Frosted glass: what is behind is blurred into soft colors. The material of the glass themes. *>
	FROSTED_GLASS = 0x02E2,
	<* Frosted glass colored by the accent color of the theme (or of the widget): for what must stand out. *>
	TINTED_GLASS = 0x02E3,
	<* Not a material: "the one of the theme". Removes the material given to a widget. *>
	DEFAULT = 0x02E4,
}

<* Color roles. The comment lists the widgets reading each role. *>
constset ColorRole : CInt
{
	<* Window clear color. *>
	WINDOW = 0x0100,
	<* Border background. *>
	PANEL = 0x0101,
	<* Border outline, list and input outlines. *>
	BORDER = 0x0102,
	<* Text. Inherited by the children of the widget it is set on. *>
	TEXT = 0x0103,
	TEXT_DISABLED = 0x0104,
	TEXT_PLACEHOLDER = 0x0105,
	<* Primary buttons, checked boxes, slider fill, progress fill. *>
	ACCENT = 0x0106,
	ACCENT_HOVERED = 0x0107,
	ACCENT_PRESSED = 0x0108,
	<* Text and marks drawn on top of the accent color. *>
	ACCENT_TEXT = 0x0109,
	<* Button, combo box, check box background. *>
	CONTROL = 0x010A,
	CONTROL_HOVERED = 0x010B,
	CONTROL_PRESSED = 0x010C,
	CONTROL_BORDER = 0x010D,
	<* Text input, spin box, list and tree background. *>
	INPUT = 0x010E,
	<* Keyboard focus outline. *>
	FOCUS = 0x010F,
	<* Selected rows and selected text. *>
	SELECTION = 0x0110,
	ROW_HOVERED = 0x0111,
	<* Slider track, progress background, scrollbar track. *>
	TRACK = 0x0112,
	<* Scrollbar thumb, slider handle. *>
	HANDLE = 0x0113,
	HANDLE_HOVERED = 0x0114,
	SEPARATOR = 0x0115,
	<* Menu bar, tab bar, expander header. *>
	HEADER = 0x0116,
	HEADER_HOVERED = 0x0117,
	<* Active tab. *>
	TAB_ACTIVE = 0x0118,
	<* Menus, combo box lists. *>
	POPUP = 0x0119,
	POPUP_BORDER = 0x011A,
	SHADOW = 0x011B,
	TOOLTIP = 0x011C,
	TOOLTIP_TEXT = 0x011D,
	<* Track of a switch that is on. *>
	SWITCH = 0x011E,
	<* What went well, what needs attention, what is wrong or destroys something (markers, badges, classes). *>
	SUCCESS = 0x011F,
	WARNING = 0x0120,
	DANGER = 0x0121,
	<* Links of formatted text. *>
	LINK = 0x0122,
	<* Background of code in formatted text. *>
	CODE = 0x0123,
	<* The matches of a search in a text editor (usually see-through). *>
	SEARCH_MATCH = 0x0124,
	<* The selected match of a search in a text editor. *>
	SEARCH_CURRENT = 0x0125,
	<* Wavy underline of the misspelled words of a TextInput or a TextEditor (spell checking). *>
	SPELLING = 0x0126,
	<* Diff view: the background of an added line and of a removed line (see-through: the background shows). *>
	DIFF_ADDED = 0x0127,
	DIFF_REMOVED = 0x0128,
	<* Diff view: the words that changed inside an added line and inside a removed line, over the color of the line. *>
	DIFF_ADDED_WORD = 0x0129,
	DIFF_REMOVED_WORD = 0x012A,
}

<* Sizes, in logical units. *>
constset Metric : CInt
{
	FONT_SIZE = 0x0140,
	CORNER_RADIUS = 0x0141,
	BORDER_WIDTH = 0x0142,
	<* Height of buttons, inputs, combo boxes, tabs, menu bars. *>
	CONTROL_HEIGHT = 0x0143,
	<* Horizontal / vertical padding inside controls. *>
	PADDING_X = 0x0144,
	PADDING_Y = 0x0145,
	<* Gap between an icon or a check mark and its text. *>
	SPACING = 0x0146,
	SCROLLBAR_SIZE = 0x0147,
	<* Height of list, tree and menu rows. *>
	ROW_HEIGHT = 0x0148,
	<* Indentation per tree level. *>
	INDENT = 0x0149,
	SPLITTER_SIZE = 0x014A,
	CHECK_SIZE = 0x014B,
	SLIDER_HANDLE_SIZE = 0x014C,
	<* Corner radius of menus, drop-down lists and tooltips. *>
	POPUP_RADIUS = 0x014D,
	<*
	 The glass of the theme: each one multiplies what the material gives,
	 1 = unchanged. Frost (how much is blurred), refraction (how far the rim
	 bends what is behind), saturation (of what is seen through), rim (the
	 light it catches) and shadow (the one it drops).
	*>
	GLASS_FROST = 0x014E,
	GLASS_REFRACTION = 0x014F,
	GLASS_SATURATION = 0x0150,
	GLASS_RIM = 0x0151,
	GLASS_SHADOW = 0x0152,
	<* Radius of the blur of a BackgroundBlur that was not given one. *>
	BLUR_RADIUS = 0x0153,
}

<* The styles of a font (Rfont_get_variant). *>
constset FontStyle : CInt
{
	REGULAR = 0x0420,
	BOLD = 0x0421,
	ITALIC = 0x0422,
	BOLD_ITALIC = 0x0423,
}

constset FilterType : CInt
{
	LINEAR = 0x02C0,
	<* No smoothing: keeps pixel art sharp. *>
	NEAREST = 0x02C1,
	<*
	 Smooth, with mipmaps: an image shown much smaller than its size stays
	 clean instead of shimmering, for a third more GPU memory. The default
	 of the textures made from image files (Rtexture_create...). Backends
	 without mipmaps treat it as R_FILTER_LINEAR.
	*>
	MIPMAP = 0x02C2,
}

constset WidgetType : CInt
{
	<* Stacks children top to bottom. Slate: SVerticalBox. *>
	VBOX = 0x0200,
	<* Stacks children left to right. Slate: SHorizontalBox. *>
	HBOX = 0x0201,
	<* Rows and columns with spans and fill coefficients. Slate: SGridPanel. *>
	GRID = 0x0202,
	<* Grid whose cells all have the same size. Slate: SUniformGridPanel. *>
	UNIFORM_GRID = 0x0203,
	<* Draws children on top of each other. Slate: SOverlay. *>
	OVERLAY = 0x0204,
	<* One child with a background, an outline and inner padding. Slate: SBorder. *>
	BORDER = 0x0205,
	<* One child with size constraints or a fixed aspect ratio. Slate: SBox. *>
	SIZE_BOX = 0x0206,
	<* Empty space. Slate: SSpacer. *>
	SPACER = 0x0207,
	<* Scrollable stack of children. Slate: SScrollBox. *>
	SCROLL_BOX = 0x0208,
	<* Children separated by draggable handles. Slate: SSplitter. *>
	SPLITTER = 0x0209,
	<* Flows children and wraps to the next line. Slate: SWrapBox. *>
	WRAP_BOX = 0x020A,
	<* Children placed with anchors and offsets. Slate: SConstraintCanvas. *>
	CANVAS = 0x020B,
	<* Shows one child at a time. Slate: SWidgetSwitcher. *>
	SWITCHER = 0x020C,
	<* Tab bar + one page per child. *>
	TAB_VIEW = 0x020D,
	<* Collapsible header + one child. Slate: SExpandableArea. *>
	EXPANDER = 0x020E,
	LABEL = 0x020F,
	BUTTON = 0x0210,
	CHECKBOX = 0x0211,
	SLIDER = 0x0212,
	PROGRESSBAR = 0x0213,
	IMAGE = 0x0214,
	TEXT_INPUT = 0x0215,
	SPIN_BOX = 0x0216,
	COMBO_BOX = 0x0217,
	SEPARATOR = 0x0218,
	LIST_VIEW = 0x0219,
	TREE_VIEW = 0x021A,
	MENU_BAR = 0x021B,
	MENU = 0x021C,
	MENU_ITEM = 0x021D,
	<* Area showing content rendered by the application. *>
	VIEWPORT = 0x021E,
	<* Widget painted and measured by application callbacks. *>
	CUSTOM = 0x021F,
	<* Multi-line text editor. *>
	TEXT_EDITOR = 0x0220,
	<* Title bar of a window with a custom header, holding any widget. *>
	HEADER_BAR = 0x0221,
	<* Panels docked side by side or behind tabs, that the user rearranges. *>
	DOCK_AREA = 0x0222,
	<* A capsule that unfolds into a panel, at the top of a window. *>
	ISLAND = 0x0223,
	<* Explorer of the files of the computer. *>
	FILE_BROWSER = 0x0224,
	<* One child over a blurred view of what is behind it. *>
	BACKGROUND_BLUR = 0x0225,
	<* Chooses a color: hue, saturation, value, opacity, by hand or by numbers. *>
	COLOR_PICKER = 0x0226,
	<* Tracks of clips and keys along a time ruler. *>
	TIMELINE = 0x0227,
	<* Nodes linked by wires, on a canvas that pans and zooms. *>
	NODE_GRAPH = 0x0228,
	<* Grid of tiles (an icon over a name), virtualized. Slate: STileView. *>
	TILE_VIEW = 0x0229,
	<* Blocks that snap into each other, in the style of Scratch. *>
	BLOCK_EDITOR = 0x022A,
	<* Rows of cells under columns that can be resized and sorted, virtualized. *>
	TABLE = 0x022B,
	<* A date, chosen in a calendar that drops down. *>
	DATE_PICKER = 0x022C,
	<* A time of the day: hours, minutes, optionally seconds. *>
	TIME_PICKER = 0x022D,
	<* A short message that rises for a few seconds, with an optional action ("Undo"). *>
	TOAST = 0x022E,
	<* The path to the current place: links separated by chevrons. *>
	BREADCRUMB = 0x022F,
	<* A score shown and chosen with stars. *>
	RATING = 0x0230,
	<* Page numbers with previous and next. *>
	PAGINATION = 0x0231,
	<* Curves of X / Y data: legend, line styles, markers, log axes, a second X and Y axis, pan and zoom. *>
	PLOT = 0x0232,
	<* The pages of a PDF document, scrolled and zoomed (drawn by PDFium, loaded at run time). *>
	PDF_VIEW = 0x0233,
	<* The charts of dashboards: pie, donut, gauge, heatmap, sparkline (RChartKind). *>
	CHART = 0x0234,
	<* A map of slippy-map tiles given by the application (or read from files): panned, zoomed, with markers. *>
	MAP_VIEW = 0x0235,
	<* Pages shown one at a time and swiped (a page view), with dots and arrows. *>
	CAROUSEL = 0x0236,
	<* A web page shown by the engine of the system (WKWebView, WebView2) in a view kept over the widget. *>
	SYSTEM_WEB_VIEW = 0x0237,
	<* The differences between two texts or a patch: unified or side by side, folded, virtualized (raven_tools.h). *>
	DIFF_VIEW = 0x0238,
	<* A diagram written in Mermaid: flowchart, sequence, state, class, ER, Gantt, XYChart, timeline, gitGraph, mindmap, pie (raven_tools.h). *>
	MERMAID_VIEW = 0x0239,
	<* A Table whose rows nest (files and folders): a hierarchy with columns, stored or virtual (raven_controls.h). *>
	TREE_TABLE = 0x023A,
	<* Styled text edited: paragraphs, titles, lists, quotes, code; bold, italic, links; Markdown and HTML (raven_text_editor.h). *>
	RICH_TEXT_EDITOR = 0x023B,
	<* The picture of a media player, with controls (raven_controls.h, VIDEO AND SOUND). *>
	VIDEO_VIEW = 0x023C,
	<* A Lottie animation (Bodymovin JSON from After Effects or LottieFiles), played (raven_controls.h). *>
	LOTTIE_VIEW = 0x023D,
}

constset HAlign : CInt
{
	FILL = 0x0240,
	LEFT = 0x0241,
	CENTER = 0x0242,
	RIGHT = 0x0243,
}

constset VAlign : CInt
{
	FILL = 0x0250,
	TOP = 0x0251,
	CENTER = 0x0252,
	BOTTOM = 0x0253,
}

constset Visibility : CInt
{
	<* Drawn and laid out. *>
	VISIBLE = 0x0260,
	<* Not drawn, but still takes its space in the layout. *>
	HIDDEN = 0x0261,
	<* Not drawn and takes no space. *>
	COLLAPSED = 0x0262,
}

<*
 How a widget arrives. A transition animates what the widget and its
 children draw; the layout is not affected, the widget is in place from the
 first frame for its neighbours and for the mouse.
*>
constset Transition : CInt
{
	NONE = 0x0300,
	<* Becomes opaque. *>
	FADE = 0x0301,
	<* Grows from a smaller size and bounces a little past its own. *>
	POP = 0x0302,
	<* Shrinks from a larger size. *>
	ZOOM = 0x0303,
	<* Flies in from below / above / the right / the left, and settles with a bounce. *>
	FLY_UP = 0x0304,
	FLY_DOWN = 0x0305,
	FLY_LEFT = 0x0306,
	FLY_RIGHT = 0x0307,
	<* Falls from above, squashes on landing and wobbles. *>
	DROP = 0x0308,
	<* Short slide from the right / from the left, without bounce: pages that replace one another. *>
	SLIDE_LEFT = 0x0309,
	SLIDE_RIGHT = 0x030A,
}

constset Orientation : CInt
{
	HORIZONTAL = 0x0270,
	VERTICAL = 0x0271,
}

<*
 The looks of a R_WIDGET_BACKGROUND_BLUR. The first three are drawn by
 Raven from what the window shows behind the widget; the last one is the
 blur of the OS, which sees what is behind the window itself.
*>
constset BlurStyle : CInt
{
	<* What is behind, out of focus, and nothing else (a Gaussian blur). *>
	PLAIN = 0x0440,
	<*
	 Frosted: blurred, its colors a little stronger, under a veil of the
	 panel color of the theme, a fine grain and a hairline. The default.
	*>
	FROSTED = 0x0441,
	<*
	 Glass: a slab that bends what is behind at its rim and catches the
	 light, as the glass materials do (RMaterial); the radius says how
	 frosted it is.
	*>
	GLASS = 0x0442,
	<*
	 Native: the widget opens the window there, and what shows is what the
	 OS puts behind the window (Rwindow_set_backdrop: the blurred desktop,
	 acrylic, mica), under a light veil. It needs a window created with
	 R_WINDOW_TRANSPARENT that the OS could make see-through; anywhere
	 else it is drawn as R_BLUR_FROSTED. The radius is the one of the OS.
	*>
	NATIVE = 0x0443,
}

constset Direction : CInt
{
	<* A widget: the direction of its parent (the default). *>
	INHERIT = 0,
	LTR = 0x0720,
	RTL = 0x0721,
	<* The windows: the direction of the language. *>
	AUTO = 0x0722,
}

constset TextAlign : CInt
{
	LEFT = 0x0280,
	CENTER = 0x0281,
	RIGHT = 0x0282,
}

constset ToastKind : CInt
{
	<* A neutral message (the accent of the theme). *>
	INFO = 0x04E0,
	SUCCESS = 0x04E1,
	WARNING = 0x04E2,
	ERROR = 0x04E3,
}

<* What a Toast does with a message that comes while another one is shown. *>
constset ToastQueue : CInt
{
	<* The new message takes the place of the one shown (the default). *>
	REPLACE = 0x0500,
	<* The messages are shown one after the other, each for its own time. *>
	SEQUENCE = 0x0501,
	<* Up to Rtoast_set_max_visible messages are shown at once, one above the other; the others wait. *>
	STACK = 0x0502,
}

constset ButtonStyle : CInt
{
	<* Filled with R_COLOR_CONTROL. *>
	DEFAULT = 0x0290,
	<* Filled with R_COLOR_ACCENT. *>
	PRIMARY = 0x0291,
	<* No background until hovered (toolbars). *>
	FLAT = 0x0292,
}

constset CheckboxStyle : CInt
{
	CHECK = 0x02A0,
	<* Round mark. Checking one unchecks the other radio boxes of the same parent. *>
	RADIO = 0x02A1,
	<* On / off switch. *>
	SWITCH = 0x02A2,
}

constset Stretch : CInt
{
	<* Stretches the image to the widget, ignoring its aspect ratio. *>
	FILL = 0x02B0,
	<* Largest size that fits entirely, keeping the aspect ratio. *>
	FIT = 0x02B1,
	<* Smallest size that covers the widget, keeping the aspect ratio (cropped). *>
	COVER = 0x02B2,
	<* Original size, centered. *>
	NONE = 0x02B3,
}

<* The axes of a Plot. *>
constset PlotAxis : CInt
{
	<* The horizontal axis under the data. *>
	X = 0x0520,
	<* The vertical axis on the left. *>
	Y = 0x0521,
	<* A second horizontal axis, over the data: shown when a series or a drag line uses it. *>
	X2 = 0x0522,
	<* A second vertical axis, on the right: shown when a series or a drag line uses it. *>
	Y2 = 0x0523,
}

<* How a PdfView sizes its pages. *>
constset PdfFit : CInt
{
	<* The widest page fills the width of the view (default). *>
	WIDTH = 0x05C0,
	<* The largest page fits whole in the view. *>
	PAGE = 0x05C1,
	<* The zoom of Rpdf_view_set_zoom; zooming with the wheel or the keys switches to it. *>
	NONE = 0x05C2,
}

<* What a PdfView holds. *>
constset PdfStatus : CInt
{
	<* No document. *>
	EMPTY = 0x05D0,
	<* A document is shown. *>
	LOADED = 0x05D1,
	<* The document needs a password, or the one given is wrong: load it again with one. *>
	NEEDS_PASSWORD = 0x05D2,
	<* The file could not be read, or is not a PDF document. *>
	ERROR = 0x05D3,
	<* The PDFium library was not found (see Rpdf_is_available). *>
	UNAVAILABLE = 0x05D4,
}

<* The fonts of a PDF document (Rpdf_document_set_font): those of Raven, then the ones added (2, 3...). *>
constset PdfFont : CInt
{
	<* Roboto, the font of the interface of Raven. *>
	SANS = 0,
	<* Roboto Mono. *>
	MONO = 1,
}

<* How a shape of a PDF document is painted: a bitmask. *>
constset PdfPaint : CInt
{
	<* Filled with the fill color. *>
	FILL = 1,
	<* Outlined with the stroke color and the line width. *>
	STROKE = 2,
}

<* Whether every flag of `flags` is set. *>
fn bool PdfPaint.has(self, PdfPaint flags) @inline => (self & flags) == flags;

<* A bitmask of styles of the text of a PDF document. *>
constset PdfTextStyle : CInt
{
	BOLD = 1,
	ITALIC = 2,
	UNDERLINE = 4,
}

<* Whether every flag of `flags` is set. *>
fn bool PdfTextStyle.has(self, PdfTextStyle flags) @inline => (self & flags) == flags;

constset PdfPrintFlags : CInt
{
	<* No dialog: printed at once on the printer named, else the default one. *>
	NO_DIALOG = 1,
}

<* Where a tile of a MapView stands (Rmap_view_get_tile_state). *>
constset MapTileState : CInt
{
	<* Not in the view's cache: never asked for, no longer wanted, or evicted. *>
	NONE = 0x0600,
	<* Asked for (the tile callback was called, or the file is being read): waiting for its pixels. *>
	PENDING = 0x0601,
	<* Its pixels are in the cache. *>
	LOADED = 0x0602,
	<* The application said it has none (Rmap_view_set_tile_failed), or its file could not be read. *>
	FAILED = 0x0603,
}

<* How an axis of a Plot spreads its values. *>
constset PlotScale : CInt
{
	LINEAR = 0x0530,
	<* Powers of ten at even distances; only values above zero are shown. *>
	LOG = 0x0531,
	<*
	 Symmetric logarithm: linear between -t and t (Rplot_set_axis_linear_threshold,
	 1 by default), logarithmic beyond on both sides: shows zero and the
	 negative values a logarithm cannot.
	*>
	SYMLOG = 0x0532,
}

<* How the line of a series of a Plot is drawn. *>
constset PlotLine : CInt
{
	SOLID = 0x0540,
	DASHED = 0x0541,
	DOTTED = 0x0542,
	DASH_DOT = 0x0543,
	<* No line: only the markers (a scatter plot). *>
	NONE = 0x0544,
}

<* The mark drawn on each point of a series of a Plot. *>
constset PlotMarker : CInt
{
	NONE = 0x0550,
	CIRCLE = 0x0551,
	SQUARE = 0x0552,
	DIAMOND = 0x0553,
	TRIANGLE_UP = 0x0554,
	TRIANGLE_DOWN = 0x0555,
	CROSS = 0x0556,
	PLUS = 0x0557,
	ASTERISK = 0x0558,
}

<* Where the legend of a Plot is. *>
constset PlotLegend : CInt
{
	HIDDEN = 0x0560,
	TOP_LEFT = 0x0561,
	TOP = 0x0562,
	TOP_RIGHT = 0x0563,
	RIGHT = 0x0564,
	BOTTOM_RIGHT = 0x0565,
	BOTTOM = 0x0566,
	BOTTOM_LEFT = 0x0567,
	LEFT = 0x0568,
	<* To the right of the data, outside it. *>
	OUTSIDE = 0x0569,
}

<* What a Chart draws. *>
constset ChartKind : CInt
{
	<* Slices of a whole, as parts of a disc (the default). *>
	PIE = 0x0590,
	<* Slices of a whole, as parts of a ring; its middle shows the total, or the slice under the pointer. *>
	DONUT = 0x0591,
	<* One value within a range, on an arc; bands color parts of the range. *>
	GAUGE = 0x0592,
	<* A grid of values, each cell colored from the low color to the high one. *>
	HEATMAP = 0x0593,
	<* A small line of values without axes, to sit in a tile or a cell of a table. *>
	SPARKLINE = 0x0594,
}

<* What happens in a SystemWebView (Rsystem_web_view_set_event_callback). *>
constset SystemWebViewEvent : CInt
{
	<* The view shows another address (Rsystem_web_view_get_url). *>
	NAVIGATED = 0x0B90,
	<* The title of the page changed (Rsystem_web_view_get_title). *>
	TITLE = 0x0B91,
	<* A page starts loading. *>
	LOADING = 0x0B92,
	<* The page and what it refers to are loaded. *>
	LOADED = 0x0B93,
	<* The page could not be loaded, or the engine showing it stopped (Rsystem_web_view_get_error). *>
	FAILED = 0x0B94,
}

<* Where a media player is (Rmedia_player_get_state). *>
constset MediaState : CInt
{
	<* Nothing is loaded. *>
	EMPTY = 0x0CD0,
	<* A file or an address is being opened: its duration and its size are not known yet. *>
	LOADING = 0x0CD1,
	<* Loaded and still: paused, stopped, or loaded without being played. *>
	PAUSED = 0x0CD2,
	PLAYING = 0x0CD3,
	<* It played to its end (without Loop); Rmedia_player_play starts it again. *>
	ENDED = 0x0CD4,
	<* It cannot be played (Rmedia_player_get_error). *>
	ERROR = 0x0CD5,
}

<* What a media player tells (Rmedia_player_set_event_callback). *>
constset MediaEvent : CInt
{
	<* The state changed (Rmedia_player_get_state). *>
	STATE = 0x0CD8,
	<* It is opened: its duration, the size of its picture and its tracks are known. *>
	LOADED = 0x0CD9,
	<* The position moved: about four times a second while it plays, and after a seek. *>
	TIME = 0x0CDA,
	<* It played to its end. With Loop it starts again instead, and this is not sent. *>
	ENDED = 0x0CDB,
	<* It cannot be played: a missing file, a format the system does not read... (Rmedia_player_get_error). *>
	ERROR = 0x0CDC,
}

<* What happened to the playback of a LottieView (RLottieCallback). *>
constset LottieEvent : CInt
{
	<* It played to the end of its segment (to its start, played backwards) and stopped there. *>
	COMPLETE = 0x0E80,
	<* It reached the end of its segment and starts it again (Loop). *>
	LOOP = 0x0E81,
}

<* How the rows of a Table are selected (Rtable_set_selection_mode). *>
constset TableSelectionMode : CInt
{
	<* One row at a time (the default). *>
	SINGLE = 0x0BC0,
	<* Any number of rows: Ctrl/Cmd+click, Shift+click, Shift+arrows, Space, Ctrl/Cmd+A. *>
	MULTIPLE = 0x0BC1,
	<* The user selects nothing (the rows are only shown; cells may still be edited and checked). *>
	NONE = 0x0BC2,
}

<* What the cells of a column show (Rtable_set_column_kind). *>
constset TableColumnKind : CInt
{
	<* Their text (the default). *>
	TEXT = 0x0BD0,
	<*
	 A check box, checked when the text is "1", "true" or "yes". The user
	 toggles it with a click or Space unless the column is made not
	 editable; the cell edited callback is then called with "1" or "0".
	*>
	CHECK = 0x0BD1,
	<* A progress bar, from a number 0..1 or a percentage ("45%"); an empty cell shows nothing. *>
	PROGRESS = 0x0BD2,
}

<* What a DatePicker chooses (SelectionMode="Single|Range" in XML). *>
constset DateSelectionMode : CInt
{
	<* One date (the default): Rdate_picker_get_date. *>
	SINGLE = 0x0D00,
	<* A first and a last day: Rdate_picker_get_selection. *>
	RANGE = 0x0D01,
}

<* Shorthands of Rtext_editor_set_language for two languages. *>
constset Syntax : CInt
{
	NONE = 0x0340,
	XML = 0x0341,
	C = 0x0342,
}

constset LanguageFlags : CInt
{
	<* Tags and attributes instead of code: XML, HTML. The words and the comments of the description are not used. *>
	MARKUP = 1,
	<* Selectors, properties and values: CSS. *>
	STYLE_SHEET = 2,
	<* A block comment may hold another one (Rust). *>
	NESTED_COMMENTS = 4,
	<* Between single quotes there is one character; any other single quote is not a text (C, Java, Rust). *>
	CHAR_LITERALS = 8,
	<* A line that ends with ':' indents the next one (Python). *>
	INDENT_ON_COLON = 0x0010,
	<* The words of the language are recognized whatever their case. *>
	IGNORE_CASE = 0x0020,
	<* Markup that holds JavaScript in script elements and CSS in style elements (HTML). *>
	EMBEDS = 0x0040,
	<*
	 Formatted text written in Markdown: titles, strong and emphasized
	 text, code, links, lists. The editor shows the text as it is written,
	 marks included, with strong text in bold, emphasized text in italic
	 and titles in bold: what will be formatted is seen while typing.
	*>
	FORMATTED_TEXT = 0x0080,
}

<* Whether every flag of `flags` is set. *>
fn bool LanguageFlags.has(self, LanguageFlags flags) @inline => (self & flags) == flags;

<* What a part of the text is, for the language of the editor (Rtext_editor_get_token). *>
constset Token : CInt
{
	TEXT = 0x03A0,
	COMMENT = 0x03A1,
	STRING = 0x03A2,
	NUMBER = 0x03A3,
	KEYWORD = 0x03A4,
	<* A type, or a name that is always there. *>
	TYPE = 0x03A5,
	<* A name followed by an opening parenthesis. *>
	FUNCTION = 0x03A6,
	<* The name of an element, in markup and in the selectors of a style sheet. *>
	TAG = 0x03A7,
	<* The name of an attribute (markup), of a class or of a property (style sheets), of a key (JSON). *>
	ATTRIBUTE = 0x03A8,
	PUNCTUATION = 0x03A9,
	<* A line for the preprocessor, an annotation, a declaration of a document. *>
	DIRECTIVE = 0x03AA,
	<* Formatted text (the Markdown language): a title, strong text, emphasized text, a link. *>
	HEADING = 0x03AB,
	STRONG = 0x03AC,
	EMPHASIS = 0x03AD,
	LINK = 0x03AE,
}

<* Options of a search (Rtext_editor_set_search), a bitmask. *>
constset SearchFlags : CInt
{
	<*
	 Upper and lower case differ. Without it the case is ignored, for the
	 letters of ASCII, Latin-1, the Latin letters of Unicode, Greek,
	 Cyrillic and Armenian.
	*>
	MATCH_CASE = 1,
	<* A match is a whole word: "for" does not find the start of "format". *>
	WHOLE_WORD = 2,
	<*
	 The query is a regular expression: . [a-z] [^a-z] \d \w \s \b ^ $
	 (...) (?:...) a|b * + ? {n,m}, and lazy with a ? after. No back
	 reference inside the expression and no look-around: in exchange, the
	 time of a search only grows with the text, whatever the expression.
	 A match is never empty. In the replacement, $1 to $9 are the groups,
	 $0 the whole match, $$ a dollar, \n a line break, \t a tab.
	*>
	REGEX = 4,
}

<* Whether every flag of `flags` is set. *>
fn bool SearchFlags.has(self, SearchFlags flags) @inline => (self & flags) == flags;

<* What a marker says about the text it underlines. *>
constset MarkerKind : CInt
{
	ERROR = 0x0350,
	WARNING = 0x0351,
	INFO = 0x0352,
}

<* Looks of text: a bitmask. *>
constset RichTextStyle : CInt
{
	BOLD = 1,
	ITALIC = 2,
	UNDERLINE = 4,
	STRIKETHROUGH = 8,
	<* Inline code: a monospace font on a tile. *>
	CODE = 0x0010,
	<* Only in what Rrich_text_editor_get_style returns: the text is a link (Rrich_text_editor_set_link sets it). *>
	LINK = 0x0020,
}

<* Whether every flag of `flags` is set. *>
fn bool RichTextStyle.has(self, RichTextStyle flags) @inline => (self & flags) == flags;

<* Kinds of paragraphs. *>
constset RichTextBlock : CInt
{
	PARAGRAPH = 0x0CC0,
	HEADING_1 = 0x0CC1,
	HEADING_2 = 0x0CC2,
	HEADING_3 = 0x0CC3,
	<* An item of a bulleted list. *>
	BULLET_LIST = 0x0CC4,
	<* An item of a numbered list: numbered 1, 2, 3... in its list and its level. *>
	NUMBERED_LIST = 0x0CC5,
	QUOTE = 0x0CC6,
	<* A line of a block of code: monospace, kept as typed, no looks. *>
	CODE_BLOCK = 0x0CC7,
}

<* Buttons of a header bar. *>
constset HeaderButtons : CInt
{
	NO_BUTTONS = 0,
	CLOSE = 1,
	MINIMIZE = 2,
	MAXIMIZE = 4,
	ALL_BUTTONS = 7,
}

<* Whether every flag of `flags` is set. *>
fn bool HeaderButtons.has(self, HeaderButtons flags) @inline => (self & flags) == flags;

<* A progress bar on the icon of the application (Rwindow_set_taskbar_progress). *>
constset TaskbarProgress : CInt
{
	NONE = 0x07A0,
	NORMAL = 0x07A1,
	<* Shown as paused (yellow on Windows). *>
	PAUSED = 0x07A2,
	<* Shown as failed (red on Windows). *>
	ERROR = 0x07A3,
	<* Something goes on, without knowing how far it is. *>
	INDETERMINATE = 0x07A4,
}

<* Where a panel goes in a dock area, relative to another panel or to the whole area. *>
constset DockSide : CInt
{
	LEFT = 0x0360,
	RIGHT = 0x0361,
	TOP = 0x0362,
	BOTTOM = 0x0363,
	<* Behind the same tabs as the other panel. *>
	TAB = 0x0364,
}

constset DockFloatMode : CInt
{
	WINDOW = 0,
	IN_WINDOW = 1,
}

constset VisualPreset : CInt
{
	<* The look of the theme of the window: its platform, dark or light. *>
	AUTO = 0x0510,
	<* Cards with soft shadows, few lines (follows dark or light). *>
	MODERN = 0x0511,
	<* Headers in gradients, a grid of lines, thick links that glow; pins of the type "exec" are arrows. *>
	BLUEPRINT = 0x0512,
	<* Compact nodes, flat headers in muted colors, thin links. *>
	BLENDER = 0x0513,
	<* Almost black, outlines and links of light. *>
	NEON = 0x0514,
}

<* What an item of a timeline is. *>
constset TimelineItem : CInt
{
	NONE = 0x0460,
	CLIP = 0x0461,
	KEY = 0x0462,
	MARKER = 0x0463,
}

constset BlockShape : CInt
{
	<* A step: snaps under another one, others snap under it. *>
	STATEMENT = 0x0700,
	<* Starts a script ("when the game starts"): nothing goes above it. *>
	HAT = 0x0701,
	<* Ends a script ("stop"): nothing goes under it. *>
	CAP = 0x0702,
	<* Wraps stacks in its mouths ("repeat", "if ... else"). *>
	C = 0x0703,
	<* A rounded value that goes into a slot. *>
	REPORTER = 0x0704,
	<* A hexagonal condition that goes into a %b slot (or a %r one). *>
	BOOLEAN = 0x0705,
}

constset BlockPlace : CInt
{
	NEXT = 0x0710,
	BODY = 0x0711,
	INPUT = 0x0712,
}

constset DiffViewMode : CInt
{
	<* One column: the removed lines, then the added lines, between the lines kept. *>
	UNIFIED = 0x0C50,
	<* Two columns: the left text and the right text side by side, aligned. *>
	SPLIT = 0x0C51,
}

constset DiffSide : CInt
{
	<* The text before (the old one, "a/", the lines removed). *>
	LEFT = 0x0C54,
	<* The text after (the new one, "b/", the lines added). *>
	RIGHT = 0x0C55,
}

constset DiffRowKind : CInt
{
	<* A line that is on both sides. *>
	SAME = 0x0C58,
	<* A line of the left text only. *>
	REMOVED = 0x0C59,
	<* A line of the right text only. *>
	ADDED = 0x0C5A,
	<* Split mode: a removed line facing the added line that replaces it. *>
	CHANGED = 0x0C5B,
	<* Unchanged lines folded away ("12 unchanged lines"); Rdiff_view_expand shows them. *>
	FOLD = 0x0C5C,
	<* A patch: the header of a hunk ("@@ -12,7 +12,8 @@ main"). *>
	HUNK = 0x0C5D,
	<* A patch: the names of a file. *>
	FILE = 0x0C5E,
	<* A note attached to the line above it (Rdiff_view_add_annotation). *>
	NOTE = 0x0C5F,
}

<* How lines are compared (Rdiff_view_set_flags, Rdiff_unified). *>
constset DiffFlags : CInt
{
	<* Spaces and tabs at the end of a line (and a carriage return) do not count. *>
	TRAILING_SPACE = 1,
	<* No space or tab counts, wherever it is. *>
	SPACE = 2,
	<* Upper and lower case letters are the same (A to Z). *>
	CASE = 4,
}

<* Whether every flag of `flags` is set. *>
fn bool DiffFlags.has(self, DiffFlags flags) @inline => (self & flags) == flags;

constset MermaidKind : CInt
{
	<* No diagram: the text is empty, or could not be read (Rmermaid_view_get_error). *>
	NONE = 0x0CF0,
	FLOWCHART = 0x0CF1,
	SEQUENCE = 0x0CF2,
	STATE = 0x0CF3,
	PIE = 0x0CF4,
	CLASS = 0x0CF5,
	ER = 0x0CF6,
	GANTT = 0x0CF7,
	XYCHART = 0x0E90,
	TIMELINE = 0x0E91,
	GITGRAPH = 0x0E92,
	MINDMAP = 0x0E93,
}

constset MermaidFit : CInt
{
	<* Scaled down to the width of the widget, never up (the default). *>
	WIDTH = 0x0CF8,
	<* Its own size (times the zoom); put it in a ScrollBox to scroll. *>
	NONE = 0x0CF9,
	<* Scaled up or down to fill the widget, its proportions kept. *>
	CONTAIN = 0x0CFA,
}

<* How much a notification of the system asks for attention (Rnotification_show). *>
constset NotificationUrgency : CInt
{
	<* No sound; may only go to the list of notifications. *>
	LOW = 0x04F0,
	NORMAL = 0x04F1,
	<* Stays until the user dismisses it, where the system allows it. *>
	CRITICAL = 0x04F2,
}

<* What happened to a notification (Rnotification_set_callback). *>
constset NotificationEvent : CInt
{
	<* The user clicked the notification itself (not one of its buttons). *>
	ACTIVATED = 0x0C20,
	<* The user clicked one of its buttons: `action` is the id of that button. *>
	ACTION_INVOKED = 0x0C21,
	<* It went away without being clicked: closed by the user, or its time ran out (where the system tells). *>
	DISMISSED = 0x0C22,
}

<* What the notifications of the system can do here (Rnotification_supports). *>
constset NotificationFeature : CInt
{
	<* Buttons (RNotificationDesc::actions). *>
	ACTIONS = 1,
	<* A notification shown again with the same tag replaces the first one. *>
	REPLACE = 2,
	<* Rnotification_close takes a notification away. *>
	CLOSE = 4,
	<* An image beside the text (RNotificationDesc::icon). *>
	ICON = 8,
	<* A click on the notification is reported (R_NOTIFICATION_ACTIVATED). *>
	ACTIVATED = 0x0010,
	<* Its dismissal is reported (R_NOTIFICATION_DISMISSED). *>
	DISMISSED = 0x0020,
}

<* Whether every flag of `flags` is set. *>
fn bool NotificationFeature.has(self, NotificationFeature flags) @inline => (self & flags) == flags;

constset FileDialogFlags : CInt
{
	<* Several files can be chosen (Rfile_dialog_open): see Rfile_dialog_get_result. *>
	MULTIPLE = 1,
	<* Never the dialog of the OS: the file browser of Raven, in a dialog of the parent window. *>
	RAVEN = 2,
	SHOW_HIDDEN = 4,
}

<* Whether every flag of `flags` is set. *>
fn bool FileDialogFlags.has(self, FileDialogFlags flags) @inline => (self & flags) == flags;

constset FileBrowserMode : CInt
{
	<* Choose an existing file. *>
	OPEN = 0x0380,
	<* Choose where to save: a name is typed; an existing file must be confirmed. *>
	SAVE = 0x0381,
	<* Choose a folder. *>
	FOLDER = 0x0382,
}

constset MessageButtons : CInt
{
	OK = 0x0390,
	OK_CANCEL = 0x0391,
	YES_NO = 0x0392,
	YES_NO_CANCEL = 0x0393,
}

constset MessageResult : CInt
{
	<* Dismissed (Escape), or the Cancel button. *>
	CANCEL = 0,
	OK = 1,
	YES = 2,
	NO = 3,
}

<* What the application may be allowed to use (Rpermission_request). *>
constset Permission : CInt
{
	CAMERA = 0x0C00,
	<* Notifications of the system (Rnotification_show). *>
	NOTIFICATIONS = 0x0C01,
	<* Reading the whole photo library. Rphoto_pick needs none: the system's picker gives only what the user chose. *>
	PHOTOS = 0x0C02,
	MICROPHONE = 0x0C03,
	<* The location of the device while the application is in use. *>
	LOCATION = 0x0C04,
}

<* What the user answered, or would be asked (Rpermission_get_status). *>
constset PermissionStatus : CInt
{
	<*
	 There is nothing to ask for here: the platform has no such permission,
	 or Raven cannot ask for it on this platform. Whether the service itself
	 exists is told by its own function (Rcamera_is_available,
	 Rnotification_is_supported).
	*>
	UNSUPPORTED = 0x0C10,
	<* Not asked yet: Rpermission_request shows the question of the system. *>
	NOT_ASKED = 0x0C11,
	<* Allowed (also where the system asks nothing: notifications on Windows and Linux). *>
	GRANTED = 0x0C12,
	<* Allowed in part: some photos only (iOS, Android 14), quiet notifications (iOS provisional), the approximate location only. *>
	LIMITED = 0x0C13,
	<* Refused, and the system may ask again (Android, after a first refusal). *>
	DENIED = 0x0C14,
	<*
	 Refused for good, or not the user's to give (parental controls, a
	 profile of the company): the system shows no question any more, only
	 its Settings can change it (Rpermission_open_settings).
	*>
	BLOCKED = 0x0C15,
}

<* How a request of a picker, the camera or a share sheet ended. *>
constset DeviceResult : CInt
{
	<* Done: the files were chosen, the photo taken, the file saved, the sheet shown. *>
	DONE = 0x0C20,
	<* The user closed the screen of the system without choosing. *>
	CANCELLED = 0x0C21,
	<* A permission it needs was refused (Rcamera_take_photo: the camera). *>
	DENIED = 0x0C22,
	<* The platform does not have this service. *>
	UNSUPPORTED = 0x0C23,
	<* Another screen of the system is still open: one at a time. *>
	BUSY = 0x0C24,
	<* The system reported an error (also reported as an R_ERROR_PLATFORM warning). *>
	FAILED = 0x0C25,
}

<* A short vibration that answers a touch (Rhaptic_play). *>
constset Haptic : CInt
{
	<* Impacts: something touched, snapped, landed. *>
	LIGHT = 0x0C30,
	MEDIUM = 0x0C31,
	HEAVY = 0x0C32,
	<* The selection moved (a picker wheel, a switch, a segmented control). *>
	SELECTION = 0x0C33,
	<* The outcome of an action. *>
	SUCCESS = 0x0C34,
	WARNING = 0x0C35,
	ERROR = 0x0C36,
}

<* Which request an answer given after a restart was for (Rdevice_set_restored_callback). *>
constset DeviceRequest : CInt
{
	<* Rfile_open_async. *>
	OPEN_FILES = 0x0C50,
	<* Rfile_save_async, Rfile_export_async. *>
	SAVE_FILE = 0x0C51,
	<* Rfile_select_folder_async. *>
	SELECT_FOLDER = 0x0C52,
	<* Rcamera_take_photo. *>
	TAKE_PHOTO = 0x0C53,
	<* Rphoto_pick. *>
	PICK_PHOTOS = 0x0C54,
}

<*
 How a spring moves. Animations in Raven are springs, as on iOS: a value is
 pulled toward its target and may run past it before settling, which is what
 makes a control feel alive rather than mechanical.
*>
constset Motion : CInt
{
	<* Fast, no bounce: hover, highlights. *>
	SNAPPY = 0x0320,
	<* Slower, no bounce: scrolling, fades, sizes. *>
	SMOOTH = 0x0321,
	<* Runs a little past the target and comes back: switches, popups, pressed buttons. *>
	BOUNCY = 0x0322,
	<* Swings several times around the target: things that fly in or get dropped. *>
	WOBBLY = 0x0323,
}

<* The effects that come with Raven (Reffect_get). *>
constset Effect : CInt
{
	<* Soft lights that drift slowly: color, color2; params: speed, scale, intensity, -. Animated. *>
	AURORA = 0x0B40,
	<* A band of light that sweeps across (loading placeholders): color = base, color2 = light; params: speed, width, angle, -. Animated. *>
	SHIMMER = 0x0B41,
	<* A glowing edge whose colors run around the shape: color, color2; params: speed, width, glow, -. Animated. *>
	NEON = 0x0B42,
	<* Rings that ripple what is behind, like water (reads the backdrop): color = tint; params: speed, strength, density, center x (0..1). Animated. *>
	RIPPLE = 0x0B43,
	<* Bands of color that flow into each other: color, color2; params: speed, scale, contrast, -. Animated. *>
	PLASMA = 0x0B44,
	<* A gradient with the fine grain of film: color (top left) to color2 (bottom right); params: grain, angle, -, -. Animated grain. *>
	GRAIN = 0x0B45,
	<* A soft light that follows a point: color = light, color2 = background; params: x, y (0..1), radius (0..1), -. *>
	SPOTLIGHT = 0x0B46,
	<* Four colors blended across the surface, slowly moving: color, color2 and their mix; params: speed, -, -, -. Animated. *>
	MESH = 0x0B47,
}

<* Flags of Rshader_create. *>
constset ShaderFlags : CInt
{
	<* The effect reads what is drawn behind it (raven_backdrop, raven_backdrop_blur). *>
	BACKDROP = 1,
	<* The effect changes with time: the window keeps drawing frames while it is shown. *>
	ANIMATED = 2,
}

<* Whether every flag of `flags` is set. *>
fn bool ShaderFlags.has(self, ShaderFlags flags) @inline => (self & flags) == flags;

<* The kind of value an attribute takes. *>
constset XmlValueType : CInt
{
	TEXT = 0x03C0,
	<* "true" or "false". *>
	BOOL = 0x03C1,
	NUMBER = 0x03C2,
	<* One of the words of `choices`. *>
	CHOICE = 0x03C3,
	<* "#RGB", "#RRGGBB", "#RRGGBBAA", or a name: white, black, red, transparent... *>
	COLOR = 0x03C4,
	<* The name of an action (Raction_bind). *>
	ACTION = 0x03C5,
	<* The path of a file. *>
	FILE = 0x03C6,
	<* Several numbers separated by commas: "8,4", "0,0,1,1". *>
	NUMBERS = 0x03C7,
	<* Texts separated by '|': "One|Two|Three". *>
	LIST = 0x03C8,
}

<* How the hours of a time are shown. *>
constset Clock : CInt
{
	<* As the locale does (Rlocale_uses_12_hour_clock). *>
	AUTO = 0x0C30,
	<* 1 to 12, with AM and PM. *>
	CLOCK_12_HOUR = 0x0C31,
	<* 0 to 23. *>
	CLOCK_24_HOUR = 0x0C32,
}

constset ColorFilter : CInt
{
	NONE = 0x0740,
	<* Corrections: the colors that cannot be told apart are moved to colors that can. *>
	PROTANOPIA = 0x0741,
	DEUTERANOPIA = 0x0742,
	TRITANOPIA = 0x0743,
	GRAYSCALE = 0x0744,
	INVERT = 0x0745,
	<* Simulations, to see an interface as the color blind see it. *>
	SIMULATE_PROTANOPIA = 0x0746,
	SIMULATE_DEUTERANOPIA = 0x0747,
	SIMULATE_TRITANOPIA = 0x0748,
	SIMULATE_ACHROMATOPSIA = 0x0749,
}

constset AccessibleRole : CInt
{
	<* The role of the type of the widget (the default). *>
	AUTO = 0,
	<* Not exposed: its children are seen as the children of its parent. *>
	NONE = 0x0760,
	WINDOW = 0x0761,
	GROUP = 0x0762,
	TEXT = 0x0763,
	HEADING = 0x0764,
	LINK = 0x0765,
	BUTTON = 0x0766,
	TOGGLE_BUTTON = 0x0767,
	CHECKBOX = 0x0768,
	RADIO_BUTTON = 0x0769,
	SLIDER = 0x076A,
	PROGRESS_BAR = 0x076B,
	SPIN_BUTTON = 0x076C,
	TEXT_FIELD = 0x076D,
	DOCUMENT = 0x076E,
	COMBO_BOX = 0x076F,
	LIST = 0x0770,
	LIST_ITEM = 0x0771,
	TREE = 0x0772,
	TREE_ITEM = 0x0773,
	TABLE = 0x0774,
	MENU_BAR = 0x0775,
	MENU = 0x0776,
	MENU_ITEM = 0x0777,
	TAB_LIST = 0x0778,
	TAB = 0x0779,
	TAB_PANEL = 0x077A,
	TOOLBAR = 0x077B,
	STATUS_BAR = 0x077C,
	DIALOG = 0x077D,
	ALERT = 0x077E,
	IMAGE = 0x077F,
	CANVAS = 0x0780,
	SEPARATOR = 0x0781,
	SCROLL_BAR = 0x0782,
	PANE = 0x0783,
}

<* What a request of a service of the device asks the application for (RHostServiceRequest). *>
constset HostService : CInt
{
	<* Files to read (Rfile_open_async): `filters`, `flags` (R_FILE_DIALOG_MULTIPLE). *>
	OPEN_FILES = 0x0C40,
	<* Save `data` / `size`, or the file `path` when data is NULL, as `file_name` (Rfile_save_async, Rfile_export_async). *>
	SAVE_FILE = 0x0C41,
	<* A folder (Rfile_select_folder_async). *>
	SELECT_FOLDER = 0x0C42,
	<* A photo from the camera (Rcamera_take_photo); camera permission already asked. *>
	TAKE_PHOTO = 0x0C43,
	<* Up to `max_count` photos (0: no limit) from the library (Rphoto_pick). *>
	PICK_PHOTOS = 0x0C44,
	<* The share sheet: `text` and / or the file `path` (`mime_type`), pointing at `anchor_*` (Rshare_show). *>
	SHARE = 0x0C45,
}

constset GoldenStatus : CInt
{
	<* The capture matches the golden. *>
	MATCH = 0x0BA0,
	<* RAVEN_UPDATE_GOLDENS=1: the capture was written as the golden. *>
	UPDATED = 0x0BA1,
	<* Too many pixels differ: NAME.actual.png and NAME.diff.png were written. *>
	MISMATCH = 0x0BA2,
	<* The capture and the golden do not have the same size: NAME.actual.png was written. *>
	SIZE_MISMATCH = 0x0BA3,
	<* There is no golden yet: NAME.actual.png was written (run with RAVEN_UPDATE_GOLDENS=1 to keep it). *>
	MISSING = 0x0BA4,
	<* The window could not be captured, or a file could not be read or written. *>
	FAILED = 0x0BA5,
}

constset DrawCommandType : CInt
{
	<* Draw `instance_count` instances starting at `first_instance`. *>
	INSTANCES = 0,
	<* Call the viewport callback (see raven_viewport.h), then restore the UI state. *>
	CALLBACK = 1,
	<*
	 Capture what has been drawn so far as the backdrop of the GLASS
	 instances that follow. `rect` is the area to capture, in pixels: the
	 rest of the backdrop keeps what the earlier captures of the frame put
	 there. Raven only emits the captures that are needed: one of the whole
	 frame before its first glass, then one each time glass covers something
	 drawn since that place was last captured. A backend may always capture
	 the whole frame; a backend without glass ignores the command.
	*>
	BACKDROP = 2,
	<*
	 Like R_DRAW_INSTANCES, but the instances remove what was drawn where
	 they are instead of drawing over it: the frame becomes transparent
	 there, by as much as their coverage times the alpha of their color.
	 That is how a window that can be seen through (R_WINDOW_TRANSPARENT)
	 opens a hole in itself. With premultiplied colors it is the blend
	 (ZERO, ONE_MINUS_SRC_ALPHA) for the color and for the alpha. A backend
	 whose windows are never transparent ignores the command.
	*>
	ERASE = 3,
	<*
	 Like R_DRAW_INSTANCES (SHADER primitives), drawn with the fragment
	 shader `shader` instead of the one of the UI. The shader sees the same
	 inputs and bindings as the UI shader: the texture of the command, and
	 the backdrop of glass when an R_DRAW_BACKDROP came before. A backend
	 without custom shaders draws the instances as rounded rectangles.
	*>
	SHADER = 4,
}

constset TextureFormat : CInt
{
	<* 4 bytes per pixel: R, G, B, A. *>
	RGBA8 = 0x02D0,
	<* 1 byte per pixel, sampled as (1, 1, 1, value). Used by the glyph atlas. *>
	ALPHA8 = 0x02D1,
}

<* Only seen through a pointer. *>
typedef ActionContext = void;

<* Only seen through a pointer. *>
typedef Painter = void;

<* Only seen through a pointer. *>
typedef AndroidApp = void;

<*
 Registers a function called once per frame, before the layout.
 The body of your loop does the same job; the callback is also called
 while the OS keeps the thread in a loop of its own (on Windows, while
 the user moves or resizes a window), when your loop is not running.
*>
alias FrameCallback = fn void(double delta_seconds, void* user_data);
<*
 Registers a function called when the application changes state
 (RAppEvent), on the UI thread, while the system waits for it: keep it
 short. Between R_APP_DID_PAUSE and R_APP_WILL_RESUME Raven lays out but
 draws nothing, animations stand still and Rwait_frame sleeps until an
 event, a posted task or a timer: the timers of the application keep
 running, so stop those that only drive drawing. Set it after Rinit;
 NULL removes it.
*>
alias AppEventCallback = fn void(AppEvent event, void* user_data);
alias TaskCallback = fn void(void* user_data);
alias ParallelRangeCallback = fn void(uint begin, uint end, void* user_data);
alias TimerCallback = fn void(Id timer, void* user_data);
<*
 Actions connect widgets to application code by name. A widget carries an
 action name (set from XML with OnClicked="file.save", or from C with
 Rwidget_set_action); when its main event fires, the function bound to that
 name is called. Names are resolved when the event fires, so actions can be
 bound before or after the widgets are created.
*>
alias ActionCallback = fn void(Id sender, ZString action, void* user_data);
alias ActionParametersCallback = fn void(ActionContext* context, void* user_data);
<*
 Registers a function called whenever an error is raised.
 The function may be registered before Rinit. It is called on the
 thread that raised the error: errors of the renderer (and the messages
 of the Vulkan validation layers) come from the render thread.
*>
alias ErrorCallback = fn void(Error code, Severity severity, ZString detail);
<*
 Registers a function called after Raven recovered from the loss
 of the GPU device (a driver reset or update, a GPU removed, a long sleep).

 Raven then starts the backend again and remakes what it can by itself:
 the surfaces of the windows, the fonts, the shaders, the textures made
 from image files and the small textures (up to 256 x 256). The pixels of
 the larger textures made from pixels are lost: the textures keep their
 handle and size but are transparent until Rtexture_update fills them
 again, which is what this function is for. Textures that wrap objects of
 the backend (raven_vulkan.h) must be made again, and the Vulkan handles
 returned by Rvulkan_get_device... have changed.

 Called on the UI thread, during Rdraw_frame / Rwait_frame. Set it after
 Rinit; NULL removes it.
*>
alias DeviceResetCallback = fn void(void* user_data);
<* The on-screen keyboard appeared, changed height or went away: `height` in logical units, 0 when hidden. *>
alias KeyboardCallback = fn void(Id window, CInt visible, float height, void* user_data);
<*
 Called for a drop target (a widget, or a window: `target` is its
 handle). Return R_TRUE to accept: while the pointer is over the target this
 shows the "can drop here" cursor and highlights the target; for
 R_DROP_DROPPED it tells the source that the data was taken.
*>
alias DropCallback = fn CInt(Id target, DropEvent* event, void* user_data);
<*
 The end of a drag out of the window (Rdrag_begin_external):
 `operation` is what the target did, R_DRAG_OPERATION_NONE when nothing
 took it. Called once per drag, whatever ended it.
*>
alias DragFinishedCallback = fn void(Id source, DragOperation operation, void* user_data);
<*
 Called on Back when no popup or dialog of Raven is open. Return
 R_TRUE when the application went back, R_FALSE when it had nowhere to
 go (the system then does its default). NULL removes it.
*>
alias BackCallback = fn CInt(Id window, void* user_data);
<*
 Called when the user asks to close the window.
 Return R_TRUE to let the window close, R_FALSE to keep it open.
*>
alias WindowCloseCallback = fn CInt(Id window, void* user_data);
<* Called after the window was resized. Sizes are in logical units. *>
alias WindowResizeCallback = fn void(Id window, CInt width, CInt height, void* user_data);
<*
 Sees every input event of the window (mouse, wheel, keys, text)
 before any widget, with `target` set to the widget under the pointer.
 Returning R_TRUE consumes the event: the widgets do not get it. The
 state read by Rwindow_is_key_down is updated either way.
*>
alias WindowEventHook = fn CInt(Id window, Event* event, void* user_data);
<* Return R_TRUE to take the finger: the library then neither clicks nor scrolls with it. *>
alias TouchCallback = fn CInt(Id widget, TouchEvent* event, void* user_data);
<* Return R_TRUE (on R_PEN_DOWN) to take the stroke: the pen does not act as a mouse until it is lifted. *>
alias PenCallback = fn CInt(Id widget, PenEvent* event, void* user_data);
<* Return R_TRUE (on R_GESTURE_BEGIN) to take the gesture: nothing zooms, pans or navigates by itself. *>
alias GestureCallback = fn CInt(Id widget, GestureEvent* event, void* user_data);
<*
 Called once when the widget is gone: deleted by the application,
 with its parent or its window, or by Rshutdown. The place to release
 what belonged to it (a texture, a connection). The handle it receives
 names nothing any more: it is only there to tell widgets apart.
 Called on the UI thread, shortly after the deletion.
*>
alias WidgetDestroyCallback = fn void(Id widget, void* user_data);
<*
 Receives the input events of a widget before the widget itself.
 Return R_TRUE to consume the event (the widget and its parents will
 not see it), R_FALSE to let it continue.
*>
alias WidgetEventCallback = fn CInt(Id widget, Event* event, void* user_data);
alias TabChangedCallback = fn void(Id tab_view, CInt index, void* user_data);
<*
 The user closes a tab (its button, a middle click). Return R_TRUE
 to delete its page now, R_FALSE to keep it (the application may ask to
 save, then delete the page itself with Rwidget_destroy).
*>
alias TabCloseCallback = fn CInt(Id tab_view, CInt index, Id content, void* user_data);
alias ExpanderChangedCallback = fn void(Id expander, CInt expanded, void* user_data);
<*
 Called when the user clicks a link of a Markdown label.

 Without a callback, a link written [Save](action:file.save) fires the
 action "file.save" (Raction_bind), and http, https and mailto links
 open in the browser or the mail program of the user (Ropen_url).
*>
alias LabelLinkCallback = fn void(Id label, ZString url, void* user_data);
alias ButtonClickedCallback = fn void(Id button, void* user_data);
alias CheckboxChangedCallback = fn void(Id checkbox, CInt checked, void* user_data);
alias SliderChangedCallback = fn void(Id slider, float value, void* user_data);
<* Called when the animation stops after its last play (at the next frame), before the action of the image. *>
alias ImageFinishedCallback = fn void(Id image, void* user_data);
<*
 Called at the next frame when the animation completes (then the
 action of the view is fired) and each time it loops.
*>
alias LottieCallback = fn void(Id view, LottieEvent event, void* user_data);
alias TextChangedCallback = fn void(Id text_input, ZString text, void* user_data);
alias SpinBoxChangedCallback = fn void(Id spin_box, double value, void* user_data);
alias ComboBoxChangedCallback = fn void(Id combo_box, CInt index, void* user_data);
<* Called each time the user changes the text of an editable or searchable combo box. *>
alias ComboBoxTextCallback = fn void(Id combo_box, ZString text, void* user_data);
<*
 Virtual mode, for large or computed data: the list stores nothing and
 asks for the text of the rows it draws. The returned string must stay
 valid until the next call.
*>
alias ListItemTextCallback = fn ZString(Id list_view, CInt index, void* user_data);
<*
 Colors the text of rows (a level, a verdict): the list asks for the color
 of each row it draws, stored or virtual. Set r, g, b, a (0..1) and return
 R_TRUE; R_FALSE (or alpha 0) keeps the color of the theme. The color is
 kept on a selected or hovered row. NULL removes the callback.
*>
alias ListItemColorCallback = fn CInt(Id list_view, CInt index, float* r, float* g, float* b, float* a, void* user_data);
alias ListEventCallback = fn void(Id list_view, CInt index, void* user_data);
alias TreeEventCallback = fn void(Id tree_view, Id item, void* user_data);
<*
 Right click: `item` is the item under the pointer (selected
 first), or R_INVALID_ID in the empty space; x, y in the window, for Rmenu_open.
*>
alias TreeContextCallback = fn void(Id tree_view, Id item, float x, float y, void* user_data);
alias MenuItemClickedCallback = fn void(Id item, void* user_data);
<*
 Describes section `section`: when the sections are given (Rtile_view_set_sections,
 `first` is read) and when its header is drawn (`text`, `detail`). UI thread.
*>
alias TileSectionCallback = fn void(Id tile_view, CInt section, TileSection* out_, void* user_data);
<* Fills `item` for tile `index`. Called on the UI thread, only for the tiles in view. *>
alias TileItemCallback = fn void(Id tile_view, CInt index, TileItem* item, void* user_data);
<* Selection change (`index`: the current tile, or -1) and activation (double click, Enter). *>
alias TileEventCallback = fn void(Id tile_view, CInt index, void* user_data);
<* Right click: the tile under the pointer (selected first), or -1 in the empty space; x, y in the window. *>
alias TileContextCallback = fn void(Id tile_view, CInt index, float x, float y, void* user_data);
<*
 The data of a drag, given by the application (paths of files...)
 instead of the indices: the dragged tiles are the selected ones
 (Rtile_view_get_selection). The text returned is copied; NULL keeps
 the indices.
*>
alias TileDragDataCallback = fn ZString(Id tile_view, void* user_data);
<*
 Virtual mode, for large or computed data: the table stores nothing and
 asks for the texts of the cells it draws. The returned string must stay
 valid until the next call.
*>
alias TableCellTextCallback = fn ZString(Id table, CInt row, CInt column, void* user_data);
<*
 Colors the text of cells (a verdict, a state): the table asks for the
 color of each cell it draws, stored or virtual (`row` is the index of the
 order shown). Set r, g, b, a (0..1) and return R_TRUE; R_FALSE (or alpha 0)
 keeps the color set with Rtable_set_cell_text_color, else the theme's.
 The color is kept on a selected or hovered row. NULL removes the callback.
*>
alias TableCellColorCallback = fn CInt(Id table, CInt row, CInt column, float* r, float* g, float* b, float* a, void* user_data);
alias TableEventCallback = fn void(Id table, CInt row, void* user_data);
<* Called when the user clicks a header; `column` -1: not sorted. *>
alias TableSortCallback = fn void(Id table, CInt column, CInt descending, void* user_data);
<*
 Called when the user keeps the text typed in a cell (Enter, Tab,
 a click elsewhere). Return R_TRUE to accept it: a stored table then
 keeps the text in the cell, unless the callback set the cell itself
 (Rtable_set_cell, to keep "12.50" for "12.5"). A virtual table stores
 nothing: the application keeps the text in its data. Return R_FALSE to
 refuse it: after Enter or Tab the field stays open on the text, so the
 user can correct it; after a click elsewhere the edit is dropped.
 Without a callback, a stored table keeps every text.
*>
alias TableCellEditedCallback = fn CInt(Id table, CInt row, CInt column, ZString text, void* user_data);
<* Called when a node opens (before its children are asked: they can be added or loaded then) or closes. *>
alias TreeTableExpandCallback = fn void(Id tree_table, CInt node, CInt expanded, void* user_data);
<* Virtual tree: how many children `node` has (0: the top-level nodes). *>
alias TreeTableChildCountCallback = fn CInt(Id tree_table, CInt node, void* user_data);
<* Virtual tree: the child of `parent` at `index` (0 .. count - 1), a positive number naming it. *>
alias TreeTableChildCallback = fn CInt(Id tree_table, CInt parent, CInt index, void* user_data);
<* Virtual tree: whether `node` has children (or may have: a folder not read yet), to draw its chevron. *>
alias TreeTableHasChildrenCallback = fn CInt(Id tree_table, CInt node, void* user_data);
<* Virtual tree: the text of a cell of `node`. NULL is "". *>
alias TreeTableNodeTextCallback = fn ZString(Id tree_table, CInt node, CInt column, void* user_data);
<* Virtual tree: the icon of `node` (a texture, Ricon_get("folder")), or R_INVALID_ID. *>
alias TreeTableNodeIconCallback = fn Id(Id tree_table, CInt node, void* user_data);
<* Called when the user chooses a date. This also fires the action of the widget. *>
alias DateChangedCallback = fn void(Id date_picker, CInt year, CInt month, CInt day, void* user_data);
<*
 Called once per range the user chooses (in the calendar or with a
 preset), not on the first click. The changed callback is called then too,
 with the first day, and the action of the widget is fired.
*>
alias DateSelectionCallback = fn void(Id date_picker, CInt start_year, CInt start_month, CInt start_day, CInt end_year, CInt end_month, CInt end_day, void* user_data);
<* Called when the user changes the time. This also fires the action of the widget. *>
alias TimeChangedCallback = fn void(Id time_picker, CInt hour, CInt minute, CInt second, void* user_data);
<* Called by the button of a message, which then hides. This also fires the action of the widget. *>
alias ToastCallback = fn void(Id toast, void* user_data);
<* Called when the user clicks an item. This also fires the action of the widget. *>
alias BreadcrumbCallback = fn void(Id breadcrumb, CInt index, void* user_data);
<* Called when the user changes the score. This also fires the action of the widget. *>
alias RatingChangedCallback = fn void(Id rating, float value, void* user_data);
<* Called when the user goes to another page. This also fires the action of the widget. *>
alias PageChangedCallback = fn void(Id pagination, CInt page, void* user_data);
<* Called when the user moves, zooms or fits the view (Rplot_get_axis_range tells where it is). *>
alias PlotViewCallback = fn void(Id plot, void* user_data);
<* Called while the user drags a drag line. This also fires the action of the widget. *>
alias PlotDragLineCallback = fn void(Id plot, CInt line, double value, void* user_data);
<* Called when the user hides or shows a series from the legend. *>
alias PlotSeriesCallback = fn void(Id plot, CInt series, CInt visible, void* user_data);
<* Called when the user clicks a slice; `selected` tells whether it is now the selected one. *>
alias ChartSliceCallback = fn void(Id chart, CInt slice, CInt selected, void* user_data);
<* Called when the user clicks a cell of a heatmap. *>
alias ChartCellCallback = fn void(Id chart, CInt row, CInt column, float value, void* user_data);
<* Called when the current page changes as the user scrolls. This also fires the action of the widget. *>
alias PdfPageChangedCallback = fn void(Id view, CInt page, void* user_data);
<*
 Called when the user goes to another page (a swipe, the keys, a
 dot, an arrow) and when the autoplay does. This also fires the action
 of the widget.
*>
alias CarouselPageChangedCallback = fn void(Id carousel, CInt page, void* user_data);
<* Asks the application for a tile (z, x, y), or tells it that a tile asked for is no longer wanted. *>
alias MapTileCallback = fn void(Id map, CInt z, CInt x, CInt y, void* user_data);
<* Called when the user clicks a marker. *>
alias MapMarkerCallback = fn void(Id map, CInt marker, void* user_data);
<*
 Called when the user moves or zooms the map (during a drag, at the
 end of an animated zoom), with its new center and zoom. This also fires
 the action of the widget.
*>
alias MapViewCallback = fn void(Id map, double latitude, double longitude, double zoom, void* user_data);
<*
 Receives the result of a script: `result` is its value written
 as JSON ("42", "\"text\"", "{\"a\":1}", "null"), or NULL when the
 script failed, `error` then telling why.
*>
alias SystemWebViewResultCallback = fn void(Id view, ZString result, ZString error, void* user_data);
<* Receives what the page sends with `window.raven.postMessage(value)`. *>
alias SystemWebViewMessageCallback = fn void(Id view, ZString message, void* user_data);
alias SystemWebViewEventCallback = fn void(Id view, SystemWebViewEvent event, void* user_data);
alias MediaEventCallback = fn void(Id player, MediaEvent event, void* user_data);
alias VideoViewFullscreenCallback = fn void(Id view, CInt fullscreen, void* user_data);
<* Called when the user zoomed (to zoom other editors the same, or to keep it for the next time). *>
alias TextEditorZoomCallback = fn void(Id editor, float zoom, void* user_data);
<*
 Called each time the editor gathers its proposals, with the
 start of the word being typed: add your own with
 Rtext_editor_add_completion (the fields of a structure, the answers of
 a language server...). They are listed before the others.
*>
alias CompletionCallback = fn void(Id editor, ZString prefix, void* user_data);
<*
 Called while the pointer moves over the text where no marker
 is, with the position under it: the text returned (NULL or "" for
 none) is shown as the tooltip, as a marker's message is (what a name
 stands for, the value of a variable). The text must stay valid until
 the next call.
*>
alias TextEditorHoverCallback = fn ZString(Id editor, CInt line, CInt column, void* user_data);
<*
 Called after each change made by the user (typing, pasting,
 undoing...) or by Rtext_editor_insert_text. The action of the widget
 (OnChanged in XML) fires at the same time.
*>
alias TextEditorChangedCallback = fn void(Id editor, void* user_data);
<* Called after each change of the document (typing, pasting, undoing, formatting, the set functions). The action of the widget (OnChanged) fires too. *>
alias RichTextChangedCallback = fn void(Id editor, void* user_data);
<*
 Called when a link is followed: Ctrl+click (Cmd+click), or a
 click when the editor is read-only. Without a callback, a link
 written action:name fires the action "name" and http, https and mailto
 links open in the browser (Ropen_url).
*>
alias RichTextLinkCallback = fn void(Id editor, ZString url, void* user_data);
<* Called when the tray icon is clicked (Rtray_set_clicked_callback). *>
alias TrayClickedCallback = fn void(Id tray, MouseButton button, void* user_data);
<*
 Called when the user closes a panel, before it is deleted.
 Return R_FALSE to keep the panel.
*>
alias DockCloseCallback = fn CInt(Id area, Id panel, void* user_data);
<*
 Called when a panel leaves for a window of its own, once the
 window and its floating area are made, before the panel goes there and
 before anything is drawn.
 Returns The content of the window: a widget that holds floating_area
 (a VBox with a header bar above it, for a window made with
 R_WINDOW_CUSTOM_HEADER), or R_INVALID_ID for floating_area itself.
*>
alias DockFloatWindowCallback = fn Id(Id area, Id panel, Id window, Id floating_area, void* user_data);
<* Called after the user moved, resized, showed or closed a panel. *>
alias DockChangedCallback = fn void(Id area, void* user_data);
<* Called when the user unfolds or folds the island. The action of the widget (OnChanged) fires too. *>
alias IslandChangedCallback = fn void(Id island, CInt expanded, void* user_data);
<*
 Called each time the user changes the color: while dragging,
 and when a code or a number is entered. The action of the widget
 (OnChanged in XML) fires too.
*>
alias ColorChangedCallback = fn void(Id picker, float r, float g, float b, float a, void* user_data);
<* The playhead moved: scrubbed by the user, or running by itself. *>
alias TimelineTimeCallback = fn void(Id timeline, double seconds, void* user_data);
<* Something happened to an item; which thing depends on the function the callback was given to. *>
alias TimelineItemCallback = fn void(Id timeline, CInt item, void* user_data);
<*
 Asked when the user is about to link two pins that may be
 linked: return R_FALSE to refuse (a loop, a rule of the application).
*>
alias NodeGraphConnectCallback = fn CInt(Id graph, CInt output_pin, CInt input_pin, void* user_data);
<* Something happened to a link or to a node; which thing depends on the function the callback was given to. *>
alias NodeGraphItemCallback = fn void(Id graph, CInt item, void* user_data);
<*
 Right click: `node` is the node under the pointer (selected first),
 or 0 on the empty canvas; x, y are in the widget (Rnode_graph_to_canvas).
 Without this callback the right button does nothing.
*>
alias NodeGraphContextCallback = fn void(Id graph, CInt node, float x, float y, void* user_data);
<*
 Something happened at a point of the canvas: `item` depends on the
 function the callback was given to; x, y are in canvas units (as node positions).
*>
alias NodeGraphPointCallback = fn void(Id graph, CInt item, float x, float y, void* user_data);
<* A block changed (0: several, or one was deleted), or a script was clicked (its top block). *>
alias BlockEditorCallback = fn void(Id editor, CInt block, void* user_data);
<* Right click: on a block (0 on the canvas), at x, y in the widget. *>
alias BlockEditorContextCallback = fn void(Id editor, CInt block, float x, float y, void* user_data);
<*
 A line, or its number in the gutter, was clicked. `side` is the side
 of the line clicked (in unified mode: the left side for a removed line
 and for the left column of numbers, else the right side), `line` its
 number on that side, from 1.
*>
alias DiffViewLineCallback = fn void(Id diff_view, DiffSide side, CInt line, CInt in_gutter, void* user_data);
<* Called when a dialog closes. `result` is the value given to Rdialog_close, 0 when dismissed. *>
alias DialogClosedCallback = fn void(Id content, CInt result, void* user_data);
<*
 Called when the user chooses: a double click or Enter on a file,
 the Open / Save button. `path` is the first chosen path; with several
 files, read them with Rfile_browser_get_selection. The action of the
 widget (OnActivated in XML) fires at the same time.
*>
alias FileBrowserCallback = fn void(Id browser, ZString path, void* user_data);
alias NotificationFallback = fn void(ZString title, ZString body, NotificationUrgency urgency, void* user_data);
alias NotificationClickedCallback = fn void(void* user_data);
<*
 Called on the UI thread when the user clicks a notification or
 one of its buttons, or dismisses it. `tag` names the notification,
 `action` is the id of the button for R_NOTIFICATION_ACTION_INVOKED, else NULL.
 NULL: none.
*>
alias NotificationCallback = fn void(ZString tag, NotificationEvent event, ZString action, void* user_data);
<* The answer to Rpermission_request. *>
alias PermissionCallback = fn void(Permission permission, PermissionStatus status, void* user_data);
<*
 The end of a request of a picker, the camera, a save or a share
 sheet. `files` (count of them) are what it gave: none unless `result` is
 R_DEVICE_DONE. Called on the UI thread, once.
*>
alias DeviceCallback = fn void(DeviceResult result, PickedFile* files, CInt count, void* user_data);
<*
 The answer to a request made before the application was started
 again (Rdevice_set_restored_callback): `request` tells which kind it was,
 the rest is what its RDeviceCallback would have been given.
*>
alias DeviceRestoredCallback = fn void(DeviceRequest request, DeviceResult result, PickedFile* files, CInt count, void* user_data);
<*
 Called on the render thread each time the window is rendered.
 State you bind (pipeline, descriptor sets, viewport, scissor) does not
 need to be restored. NULL removes the callback.
*>
alias ViewportDrawCallback = fn void(ViewportDrawInfo* info, void* user_data);
<* Called on the UI thread when the pixel size changes: resize your render target here. *>
alias ViewportResizeCallback = fn void(Id viewport, CInt width, CInt height, void* user_data);
alias PaintCallback = fn void(Id widget, Painter* painter, float width, float height, void* user_data);
alias MeasureCallback = fn void(Id widget, float* width, float* height, void* user_data);
<*
 Called each time a file was loaded again.

 Widgets that had to be built again have new handles: this is the
 place to look them up again (Rwidget_find).
*>
alias XmlReloadCallback = fn void(ZString path, CInt ok, void* user_data);
<*
 Tags made by code. A library or an application that builds a widget of
 its own (a R_WIDGET_CUSTOM with its callbacks, or an assembly of
 widgets) can give it a tag: documents then write <MyWidget .../> as
 they write <Button/>.

 `create` makes the widget and returns it. `set_attribute` (may be
 NULL) receives the attributes of the element before Raven looks at
 them: it returns R_TRUE for those it understands, R_FALSE to leave
 them to the widget (Name, Width, Slot..., and what its type knows).
 Rwidget_set_attribute goes through it too.
*>
alias XmlTagCreateCallback = fn Id(ZString tag, void* user_data);
alias XmlTagAttributeCallback = fn CInt(Id widget, ZString name, ZString value, void* user_data);
<* Where app.log writes: the standard output when NULL. *>
alias ScriptLogCallback = fn void(ZString message, void* user_data);
<*
 Receives the diagnostics of the scripts instead of the error
 callback. `text` is the whole message, as the command line shows it;
 `code` is its code ("RS102"); `line` and `column` start at 1 (0 when
 the diagnostic has no place). NULL gives them back to the error callback.
*>
alias ScriptDiagnosticCallback = fn void(Severity severity, ZString code, ZString file, CInt line, CInt column, ZString text, void* user_data);
alias LocaleChangedCallback = fn void(ZString language, void* user_data);
alias AccessiblePressCallback = fn void(Id widget, void* user_data);
<*
 A VkQueue must not be used by two threads at once. When the queue
 is shared with the application, Raven calls `lock` before and `unlock`
 after each use of the queue from its render thread.
*>
alias VulkanQueueLockCallback = fn void(void* user_data);
<*
 Callback strings are borrowed and valid only for the callback.
 success is false on rejection, cancellation, or unavailable browser support.
 Pending callbacks are cancelled without delivery when Raven shuts down.
*>
alias WebCallback = fn void(CInt success, ZString result, void* user_data);
<* Called when the loop of Rweb_start_ex ends, in place of Rshutdown. *>
alias WebShutdownCallback = fn void();

<*
 Optional settings for Rinit_ex. A zero-initialized structure selects the
 default for every field, so new fields can be added without breaking code.
*>
struct InitDesc
{
	<* Rendering backend. R_BACKEND_DEFAULT (0) selects WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise. *>
	Backend backend;
	<* Application name reported to the graphics driver. May be NULL. *>
	ZString app_name;
	<* Worker threads of the job system. 0 = one per spare CPU core, negative = none. *>
	CInt worker_threads;
	<* R_TRUE renders on the UI thread instead of a dedicated render thread. *>
	CInt disable_render_thread;
	<* R_TRUE presents without waiting for the vertical blank. *>
	CInt disable_vsync;
	<* R_TRUE enables the backend debug layer (Vulkan validation) when installed. *>
	CInt enable_validation;
	<* R_TRUE opens no OS window (null platform). Combine with R_BACKEND_NULL for tests. *>
	CInt headless;
	<* Global UI scale multiplier applied on top of the monitor scale. 0 = 1.0. *>
	float ui_scale;
}

<* The type of Allocator.alloc. *>
alias AllocatorAllocFn = fn void*(usz size, void* user_data);
<* The type of Allocator.realloc. *>
alias AllocatorReallocFn = fn void*(void* ptr, usz size, void* user_data);
<* The type of Allocator.free. *>
alias AllocatorFreeFn = fn void(void* ptr, void* user_data);
<* Memory functions of the application, to replace the allocator of Raven. See Rset_allocator. *>
struct Allocator
{
	AllocatorAllocFn alloc;
	AllocatorReallocFn realloc;
	AllocatorFreeFn free;
	void* user_data;
}

<* What the library holds. See Rmemory_get_stats. *>
struct MemoryStats
{
	<* Bytes in the blocks currently allocated. 0 with the allocator of the application. *>
	usz used_bytes;
	<* Highest value of used_bytes since the start. *>
	usz peak_bytes;
	<* Bytes taken from the OS: used_bytes, plus what is free in the heap. *>
	usz reserved_bytes;
	<* Blocks currently allocated. 0 after Rshutdown: anything else is a leak of the library. *>
	usz allocation_count;
	<* Allocations made since the start. *>
	ulong total_allocations;
}

<* Timings and counters of the last frame produced for a window. *>
struct FrameStats
{
	double layout_ms;
	double paint_ms;
	double render_ms;
	uint widget_count;
	uint instance_count;
	uint draw_call_count;
	<* Glass: times the frame was copied and blurred to be seen through (0 without glass). *>
	uint backdrop_count;
	uint paint_job_count;
	ulong frame_index;
}

<*
 One format of something given to the other applications: put on
 the clipboard (Rclipboard_set_data) or dragged out of a window
 (Rdrag_begin_external). The program that receives it takes the format
 it prefers.

 `mime` names the format. Raven gives these their native names on each
 system (and converts them), so that every program understands them:

   text/plain      UTF-8 text
   text/html       HTML (UTF-8)
   image/png       a PNG file (Rimage_encode_png); on Windows it is also
                   given as a bitmap (CF_DIBV5), on macOS also as TIFF
   text/uri-list   files, as file:// URLs, one per line: the file
                   manager copies or moves them, the other programs
                   open them
   text/rtf, image/jpeg, image/tiff, image/gif, application/pdf,
   application/json, text/csv, image/svg+xml

 Any other name is a format of the application ("application/x-myapp-node"):
 passed as it is, and read back by the programs that know it (other
 instances of the application).
*>
struct DataItem
{
	<* The format: a MIME type. *>
	ZString mime;
	<* The bytes (copied by the function they are given to). Text is not followed by a '\0'. *>
	void* data;
	usz size;
}

<* Distances from the edges of a window, in logical units. *>
struct Insets
{
	float top;
	float right;
	float bottom;
	float left;
}

<* What the platform needs to know of the focused text input to set up the on-screen keyboard. *>
struct TextInputInfo
{
	TextInputType type;
	ReturnKey return_key;
	<* R_TRUE: the text is hidden (no suggestions, no autocorrection, no learning). *>
	CInt password;
	CInt read_only;
	<* Most characters accepted; 0 for no limit. *>
	CInt max_length;
}

<*
 Native handles of a window or of a native viewport.
   Win32 : display = HINSTANCE, window = HWND
   X11   : display = Display*,  window = Window (XID), visual = VisualID
   Wayland: display = wl_display*, window = wl_surface* (Linux and BSD choose
           Wayland or X11 when Rinit runs: check `system`)
   Cocoa : display = NSWindow*, window = CAMetalLayer* for Vulkan presentation
   Emscripten: window = opaque browser surface token (no OS window handle)
   Android: window = ANativeWindow*
   UIKit : display = UIWindow*, window = CAMetalLayer* for Vulkan presentation (iOS, iPadOS)
*>
struct NativeWindow
{
	WindowSystem system;
	void* display;
	uptr window;
	uptr visual;
	<*
	 R_TRUE when the window was created with R_WINDOW_TRANSPARENT and the
	 window system gave it an alpha channel: what is presented in it must
	 carry alpha (premultiplied), which a rendering backend asks for when
	 it creates its surface.
	*>
	CInt transparent;
}

<*
 Input event delivered to a widget. Mouse and key events bubble from the
 target widget to its parents until one of them handles the event.
*>
struct Event
{
	EventType type;
	Id window;
	<* Widget the event was first sent to. *>
	Id target;
	<* Cursor position in the window, in logical units. *>
	float x;
	<* Cursor position in the window, in logical units. *>
	float y;
	<* Cursor position relative to the widget receiving the event. *>
	float local_x;
	<* Cursor position relative to the widget receiving the event. *>
	float local_y;
	<* Mouse movement since the previous event (R_EVENT_MOUSE_MOVE). *>
	float delta_x;
	<* Mouse movement since the previous event (R_EVENT_MOUSE_MOVE). *>
	float delta_y;
	<* Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL). *>
	float wheel_x;
	<* Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL). *>
	float wheel_y;
	MouseButton button;
	<* 1 = single click, 2 = double click, ... (R_EVENT_MOUSE_DOWN). *>
	CInt clicks;
	Key key;
	<* Bitmask of RModifier. *>
	Modifier modifiers;
	<* R_TRUE when the key event comes from auto-repeat. *>
	CInt repeat;
	uint codepoint;
	<*
	 R_EVENT_MOUSE_WHEEL: R_TRUE when the wheel comes from a trackpad (or a
	 mouse that scrolls smoothly). wheel_x, wheel_y are then small fractions of
	 a line, a line being 48 logical units the fingers moved: what follows the
	 fingers moves 48 units per line, and a canvas pans rather than zooms.
	*>
	CInt wheel_precise;
}

<*
 What a drop target receives. The files and the text are only known when
 the drop happens (R_DROP_DROPPED), and are valid during the callback.
*>
struct DropEvent
{
	DropPhase phase;
	Id window;
	<* Pointer position in the window, and relative to the target widget. *>
	float x;
	<* Pointer position in the window, and relative to the target widget. *>
	float y;
	float local_x;
	float local_y;
	<* Dropped files and folders, as UTF-8 paths. *>
	ZString* paths;
	CInt path_count;
	<* Dropped text when it is not files, or NULL. For a drag inside the application: its data. *>
	ZString text;
	<* Drag inside the application (Rdrag_begin): its type, else NULL. Set in every phase. *>
	ZString drag_type;
	<* Widget the drag started from, or R_INVALID_ID. *>
	Id drag_source;
}

<* How the library treats fingers and pens (Rtouch_set_settings, Rwindow_set_touch_settings). *>
struct TouchSettings
{
	<* R_TRUE (default): one finger drives the widgets as the mouse does: a tap clicks, a drag drags. *>
	CInt mouse_emulation;
	<* How far a finger moves (logical units) before a press becomes a drag or a scroll. Default 8. *>
	float slop;
	<* Seconds a finger rests before the press is a right click (the context menu); 0 turns it off. Default 0.5. *>
	float long_press;
	<* R_TRUE (default): flicked content keeps going and slows down. *>
	CInt inertia;
	<* How fast it slows down, in logical units per second per second. Default 2400. *>
	float deceleration;
	<* R_TRUE (default): two fingers pinch to zoom and pan. *>
	CInt gestures;
	<* R_TRUE (default): the pen drives the widgets as the mouse does (its barrel button: the right button). *>
	CInt pen_mouse_emulation;
	<* The pressure given to the application is the one of the pen to this power: 1 (default) as it is, below 1 softer, above 1 harder. *>
	float pressure_curve;
	<* Pressure (0..1, after the curve) the tip needs before it presses. Default 0. *>
	float pressure_threshold;
	<* R_TRUE (default): fingers are ignored while a pen is near the screen, and half a second after (the palm resting on it). *>
	CInt palm_rejection;
	<* R_TRUE (default): the pinch and the rotation of a trackpad zoom what zooms, as two fingers on the screen do. *>
	CInt trackpad_gestures;
	<* R_TRUE (default): three or more fingers swiped across a trackpad go back or forward (the side buttons of a mouse). *>
	CInt swipe_navigation;
	<* How far (logical units) the fingers of a swipe go across before it navigates. Default 120. *>
	float swipe_distance;
	<*
	 Smallest height (logical units) of what a finger presses: buttons,
	 fields, combo boxes, tabs and bars are at least this high, rows of
	 lists, trees, tables and menus too, and so are check boxes, switches
	 and sliders, whose box and handle grow to half of it. Whatever the
	 theme or a widget asks for, 0 leaves the sizes as they are.
	 Default 44 on iOS (Apple: 44 points), 48 on Android (Material: 48 dp),
	 0 elsewhere.
	*>
	float min_touch_size;
}

struct TouchEvent
{
	TouchPhase phase;
	Id window;
	<* Widget the finger came down on. *>
	Id target;
	<* Number of the finger, the same from its down to its up. *>
	CInt id;
	<* Position in the window, and relative to the widget receiving the event. *>
	float x;
	<* Position in the window, and relative to the widget receiving the event. *>
	float y;
	float local_x;
	float local_y;
	<* 0..1; 1 when the screen does not tell. *>
	float pressure;
	<* Size of the contact, 0 when the screen does not tell. *>
	float width;
	<* Size of the contact, 0 when the screen does not tell. *>
	float height;
	<* Fingers on the window, this one included (0 after the last up). *>
	CInt count;
	<* Bitmask of RModifier. *>
	Modifier modifiers;
}

struct PenEvent
{
	PenPhase phase;
	Id window;
	<* Widget under the pen; during a stroke, the one it started on. *>
	Id target;
	float x;
	float y;
	float local_x;
	float local_y;
	<* 0..1, after the pressure curve; 0 while hovering. *>
	float pressure;
	<* As the pen gives it, 0..1. *>
	float raw_pressure;
	<* Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown. *>
	float tilt_x;
	<* Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown. *>
	float tilt_y;
	<* Rotation around its axis in degrees, 0..360 (when the pen tells). *>
	float rotation;
	<* R_TRUE when the eraser end touches (or the eraser button is held). *>
	CInt eraser;
	<* Bitmask of RPenButton. *>
	PenButton buttons;
	Modifier modifiers;
}

struct GestureEvent
{
	GesturePhase phase;
	Id window;
	<* Widget under the center of the fingers when the gesture began. *>
	Id target;
	<* Center of the fingers, in the window and relative to the widget receiving the event. *>
	float x;
	<* Center of the fingers, in the window and relative to the widget receiving the event. *>
	float y;
	float local_x;
	float local_y;
	<* Distance between the fingers relative to when the gesture began (2 = twice as far apart). *>
	float scale;
	<* The same since the previous event: what a zoom multiplies by. *>
	float scale_delta;
	<* Movement of the center since the previous event. *>
	float pan_x;
	<* Movement of the center since the previous event. *>
	float pan_y;
	<* Turn of the fingers since the gesture began, in degrees, clockwise. *>
	float rotation;
	<* R_GESTURE_PINCH or R_GESTURE_SWIPE. *>
	GestureKind kind;
	<* R_GESTURE_DEVICE_TOUCHSCREEN or R_GESTURE_DEVICE_TRACKPAD. *>
	GestureDevice device;
	<* Fingers of the gesture (2 for a pinch, 3 or more for a swipe; 0 when the system does not tell). *>
	CInt fingers;
	<* Movement of the center since the gesture began. *>
	float total_x;
	<* Movement of the center since the gesture began. *>
	float total_y;
	<* The same turn as `rotation`, since the previous event. *>
	float rotation_delta;
	<* R_GESTURE_END: R_TRUE when the system took the gesture back (nothing must happen as for an end). *>
	CInt cancelled;
}

<* How a PDF document is printed. Every field may be left to zero. *>
struct PdfPrintDesc
{
	<* Window the print dialog belongs to (0 or R_INVALID_ID: none). *>
	Id window;
	<* Name of the print job, shown in the queue of the printer. NULL: the title of the document or the name of the file. *>
	ZString title;
	<* Name of the printer, as the system knows it. NULL: the one chosen in the dialog, else the default printer. *>
	ZString printer;
	<* Copies to print (0: one); the dialog may change it. *>
	CInt copies;
	<* Bitmask of RPdfPrintFlags. *>
	uint flags;
	<*
	 Path of a file the job is written to instead of a printer. macOS: a
	 PDF made by the print system; Windows: what the driver of the printer
	 makes; elsewhere: the document itself.
	*>
	ZString output;
	<* Password of a document protected by one. *>
	ZString password;
}

<* What a tile shows, filled by the application when the tile is drawn. *>
struct TileItem
{
	<* Name under the icon (valid until the callback returns). *>
	ZString text;
	<* Second line, dimmer, or NULL. *>
	ZString detail;
	<* Small text at the top right of the tile, or NULL. *>
	ZString badge;
	<* Icon texture (R_INVALID_ID: none), the region of it and its tint (white by default; an SVG in currentColor is also tinted with the color of the name). *>
	Id icon;
	float[4] uv;
	float[4] tint;
	float icon_radius;
	<* Color of the name; alpha 0 = the theme. *>
	float[4] text_color;
	<* Layout="Rows": a third line under the detail, dimmer, or NULL. *>
	ZString note;
	<* Color of the detail line; alpha 0 = the theme (dimmer than the name). *>
	float[4] detail_color;
}

<* A section of a tile view: its first tile, and what its header shows. *>
struct TileSection
{
	<* Index of the first tile of the section (read when the sections are given). *>
	CInt first;
	<* Title of the header (valid until the callback returns). *>
	ZString text;
	<* Dimmer text after the title (a count...), or NULL. *>
	ZString detail;
}

<*
 What the editor knows of a language. Every field but the name may be NULL.
 Lists of words are separated by spaces.
*>
struct LanguageDesc
{
	<* "Rust". Compared without case. *>
	ZString name;
	<* Extensions of its files, separated by ';': "rs". *>
	ZString extensions;
	<* Words of the language itself: if, while, return... *>
	ZString keywords;
	<* Names of types and of what is always there: int, String, print... *>
	ZString types;
	<* Values with a name: true, false, null... *>
	ZString constants;
	<* What starts a comment that ends with its line: two slashes, a hash. *>
	ZString line_comment;
	<* What opens and closes a comment that may span lines. *>
	ZString block_comment_start;
	ZString block_comment_end;
	<* Characters that open and close a text on one line: a double quote, a single quote. *>
	ZString string_quotes;
	<*
	 Marks of the texts that span lines, separated by spaces: three double
	 quotes, a backquote. When what closes such a text is not what opens it,
	 write both around three dots: R"(...)" . Nothing is escaped in those.
	*>
	ZString multiline_strings;
	<* What starts a line for the preprocessor: "#". *>
	ZString directive;
	<* What starts an annotation: "@" (@Override), or "#[" up to its closing bracket. *>
	ZString annotation;
	<* Bitmask of RLanguageFlags. *>
	LanguageFlags flags;
	<*
	 Markup with R_LANGUAGE_EMBEDS: the language of what is between
	 <script> and </script> (the name of a language: "C", "Rust"...).
	 NULL: JavaScript, as in HTML.
	*>
	ZString script_language;
}

<* A task of the jump list of Windows (Rtaskbar_set_jump_list). *>
struct JumpTask
{
	<* What the list shows. *>
	ZString title;
	<* The command line given to the application when it is chosen: it is started again with these arguments. *>
	ZString arguments;
	<* The tooltip; NULL: none. *>
	ZString description;
}

<* A button of a notification. *>
struct NotificationAction
{
	<* Given back to the callback ("reply", "snooze"); not empty, and not "default". *>
	ZString id;
	<* Shown to the user ("Reply"). *>
	ZString label;
}

<*
 A notification for Rnotification_show_desc. `size` must be
 sizeof(RNotificationDesc): the fields that later versions of Raven add
 come after the others, and a smaller size tells Raven they were not
 given. The other fields may be left to zero.
*>
struct NotificationDesc
{
	<* sizeof(RNotificationDesc). *>
	uint size;
	<*
	 Names the notification: shown again with the same tag, it replaces the
	 one still shown instead of adding another; Rnotification_close takes it
	 away; the callback is given it. NULL or "": a tag of its own
	 ("raven.1", "raven.2"...).
	*>
	ZString tag;
	ZString title;
	ZString body;
	<* 0: R_NOTIFICATION_NORMAL. *>
	NotificationUrgency urgency;
	<* An image file shown beside the text (PNG, JPEG, SVG...: what Raven reads), or NULL. *>
	ZString icon;
	<* Up to 3 buttons, or NULL. *>
	NotificationAction* actions;
	CInt action_count;
	<* The window brought back when the notification is clicked. R_INVALID_ID: the main window (the first one opened). *>
	Id window;
}

<* A kind of file in a file dialog. *>
struct FileFilter
{
	<* Shown to the user: "Images". *>
	ZString name;
	<* Patterns separated by ';': "*.png;*.jpg". "*" matches everything. *>
	ZString patterns;
}

<* Every field may be left to zero. *>
struct FileDialogDesc
{
	<* Window the dialog belongs to. R_INVALID_ID: none (a window is opened when Raven needs one). *>
	Id parent;
	<* NULL: "Open", "Save as"... *>
	ZString title;
	<* Folder shown first. NULL: the one of the previous dialog, else the home of the user. *>
	ZString directory;
	<* Name proposed to the user (save dialogs). *>
	ZString file_name;
	FileFilter* filters;
	CInt filter_count;
	<* Save dialogs: added to a name typed without extension ("xml"). *>
	ZString default_extension;
	<* Bitmask of RFileDialogFlags. *>
	FileDialogFlags flags;
}

<* A file given by a service of the device. Valid during the callback only: copy what you keep. *>
struct PickedFile
{
	<*
	 A path Raven and the C library can read (Rfile_read, textures, fonts,
	 fopen). On iOS and Android a copy in the cache of the application.
	 NULL for Rfile_save_async on iOS and Android: the file went where the
	 user chose, which the application cannot write to again.
	*>
	ZString path;
	<* The name the user saw ("IMG_0042.JPG"), to show. *>
	ZString name;
	<* The MIME type when the system tells ("image/jpeg"), or NULL. *>
	ZString mime_type;
	<* Bytes. *>
	ulong size;
	<* Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0. *>
	CInt width;
	<* Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0. *>
	CInt height;
}

<* What a share sheet offers to the other applications (Rshare_show). Every field may be left to zero, but not all of them. *>
struct ShareDesc
{
	<* Text, or a link ("https://..."). May be NULL. *>
	ZString text;
	<* A file to send (a path Raven can read), or NULL. *>
	ZString path;
	<* Its MIME type ("image/png"); NULL: guessed from its extension. *>
	ZString mime_type;
	<* The title of the sheet, where the system shows one (Android's chooser). May be NULL. *>
	ZString title;
	<* The widget the sheet points at on a tablet (the button that shares). 0 or R_INVALID_ID: the middle of the window. *>
	Id anchor;
}

<* Passed to the draw callback of a viewport. Sizes are in pixels. *>
struct ViewportDrawInfo
{
	Backend backend;
	Id viewport;
	Id window;
	<* Area of the viewport in the window framebuffer. *>
	CInt x;
	<* Area of the viewport in the window framebuffer. *>
	CInt y;
	<* Area of the viewport in the window framebuffer. *>
	CInt width;
	<* Area of the viewport in the window framebuffer. *>
	CInt height;
	<* Visible part of that area. Already set as the scissor rectangle. *>
	CInt clip_x;
	<* Visible part of that area. Already set as the scissor rectangle. *>
	CInt clip_y;
	<* Visible part of that area. Already set as the scissor rectangle. *>
	CInt clip_width;
	<* Visible part of that area. Already set as the scissor rectangle. *>
	CInt clip_height;
	CInt framebuffer_width;
	CInt framebuffer_height;
	ulong frame_index;
	<* Vulkan: VkCommandBuffer being recorded, inside the render pass. *>
	void* command_buffer;
	<* Vulkan: VkRenderPass in use (one color attachment, no depth). *>
	void* render_pass;
	<* Vulkan: VkFormat of the color attachment; Metal: MTLPixelFormat. *>
	uint color_format;
	<* Metal: id<MTLRenderCommandEncoder> of the frame, inside its render pass (do not end it). *>
	void* metal_encoder;
	<* Metal: id<MTLCommandBuffer> the encoder belongs to. *>
	void* metal_command_buffer;
	<* Metal: id<MTLDevice> of the backend, to make pipeline states that match color_format. *>
	void* metal_device;
}

<* State of one animated value. Zero-initialize it and keep it with the widget. *>
struct Spring
{
	float value;
	float velocity;
	CInt started;
}

<* How an effect is drawn. Start from Rshader_look_init. *>
struct ShaderLook
{
	<* First and second color, 0..1, straight alpha. *>
	float[4] color;
	float[4] color2;
	<* Four numbers the effect reads as fx.params (their meaning is the effect's). *>
	float[4] params;
	<* Radius of the corners, in logical units. *>
	float radius;
	<* Texture the effect reads with raven_texture(), or R_INVALID_ID. *>
	Id texture;
	<* -1: animated when the shader is (R_SHADER_ANIMATED); R_TRUE / R_FALSE forces it. *>
	CInt animate;
	<* R_TRUE (the default): the effect knows where the pointer is (fx.pointer, fx.hover, fx.press). *>
	CInt pointer;
	<*
	 How much the pointer is over it and how much it is pressed, 0..1, as
	 the effect reads them (fx.hover, fx.press). -1 (the default): 1 while
	 the pointer is in the rectangle, and while the left button is down
	 there; a Border eases them itself. The rectangle is clipped to the
	 visible painting area; overlaid siblings do not interrupt its hover.
	*>
	float hover;
	float press;
}

<* Where and why a text could not be read (Rxml_document_parse). *>
struct XmlError
{
	<* Both start at 1. *>
	CInt line;
	CInt column;
	char[160] message;
}

<* One attribute of a tag (Rxml_get_attribute_info). The strings belong to the library. *>
struct XmlAttributeInfo
{
	ZString name;
	XmlValueType type;
	<* R_XML_CHOICE: the words, separated by '|'. NULL otherwise. *>
	ZString choices;
	<* What it belongs to: the tag itself ("Button"), "Widget" for what every widget has, "Slot" for the place in the parent. *>
	ZString group;
	<* One line saying what it does. *>
	ZString description;
}

<* What the system asks for. *>
struct AccessibilitySettings
{
	<* Size of the texts asked by the user (1 = normal). *>
	float text_scale;
	CInt high_contrast;
	CInt reduce_motion;
	<* R_TRUE when a screen reader is running. *>
	CInt screen_reader;
}

<* A request of a service of the device, valid during the call only. Fields that do not concern the service are zero. *>
struct HostServiceRequest
{
	<* Given back to Rhost_service_complete. *>
	uint id;
	HostService service;
	<* The window it is for (R_INVALID_ID: none). *>
	Id window;
	<* What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window. *>
	float anchor_x;
	<* What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window. *>
	float anchor_y;
	<* What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window. *>
	float anchor_width;
	<* What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window. *>
	float anchor_height;
	ZString title;
	FileFilter* filters;
	CInt filter_count;
	<* Bitmask of RFileDialogFlags. *>
	uint flags;
	ZString file_name;
	ZString default_extension;
	void* data;
	usz size;
	ZString path;
	CInt max_count;
	ZString text;
	ZString mime_type;
	ZString share_title;
}

<* The type of HostPlatformDesc.set_cursor. *>
alias HostPlatformDescSetCursorFn = fn void(Id window, Cursor cursor, void* user_data);
<* The type of HostPlatformDesc.clipboard_set. *>
alias HostPlatformDescClipboardSetFn = fn void(ZString text, void* user_data);
<* The type of HostPlatformDesc.clipboard_get. *>
alias HostPlatformDescClipboardGetFn = fn ZString(void* user_data);
<* The type of HostPlatformDesc.wake. *>
alias HostPlatformDescWakeFn = fn void(void* user_data);
<* The type of HostPlatformDesc.permission_status. *>
alias HostPlatformDescPermissionStatusFn = fn PermissionStatus(Permission permission, void* user_data);
<* The type of HostPlatformDesc.permission_request. *>
alias HostPlatformDescPermissionRequestFn = fn void(Permission permission, void* user_data);
<* The type of HostPlatformDesc.service_request. *>
alias HostPlatformDescServiceRequestFn = fn void(HostServiceRequest* request, void* user_data);
<* The type of HostPlatformDesc.open_url. *>
alias HostPlatformDescOpenUrlFn = fn CInt(ZString url, void* user_data);
<* The type of HostPlatformDesc.haptic. *>
alias HostPlatformDescHapticFn = fn CInt(Haptic haptic, void* user_data);
<* The type of HostPlatformDesc.download. *>
alias HostPlatformDescDownloadFn = fn void*(ZString url, usz* size, void* user_data);
struct HostPlatformDesc
{
	<* The pointer over `window` should look like `cursor`. May be NULL. *>
	HostPlatformDescSetCursorFn set_cursor;
	<* Copies UTF-8 text to the clipboard of the application. NULL: the clipboard stays in the process. *>
	HostPlatformDescClipboardSetFn clipboard_set;
	<* The clipboard text, valid until the next call, or NULL. NULL: the clipboard stays in the process. *>
	HostPlatformDescClipboardGetFn clipboard_get;
	<* Raven has work to do (a timer, a posted task, a redraw): produce a frame soon. Thread-safe. May be NULL. *>
	HostPlatformDescWakeFn wake;
	void* user_data;
	<* An RPermissionStatus, without asking. NULL: as on desktops (notifications granted, the rest unsupported). *>
	HostPlatformDescPermissionStatusFn permission_status;
	<* Ask the user (the status is not asked or denied); answer with Rhost_permission_answer. *>
	HostPlatformDescPermissionRequestFn permission_request;
	<* A picker, the camera, a save or a share sheet; answer with Rhost_service_complete. NULL: the file dialogs of Raven, nothing else. *>
	HostPlatformDescServiceRequestFn service_request;
	<* R_TRUE: there is a camera (Rcamera_is_available) for R_HOST_SERVICE_TAKE_PHOTO. *>
	CInt has_camera;
	<* Ropen_url. Returns R_FALSE when it could not. NULL: as on desktops (`open`, `xdg-open`...). *>
	HostPlatformDescOpenUrlFn open_url;
	<* Rhaptic_play: an RHaptic. Returns R_TRUE when played. *>
	HostPlatformDescHapticFn haptic;
	<*
	 Downloads an http(s) URL (images from a URL): returns its content in a
	 buffer from Rmemory_alloc and its size, or NULL. Called on worker
	 threads, several at a time, and may block. NULL: as on desktops.
	*>
	HostPlatformDescDownloadFn download;
}

<* How Rtest_expect_golden compares. NULL options: a tolerance of 2 per channel and no different pixel. *>
struct GoldenOptions
{
	<* Largest difference on one channel (0..255) for which two pixels are still the same. *>
	CInt channel_tolerance;
	<* Share of the pixels (0..1) that may differ while the images still match. *>
	float max_diff_ratio;
	<* R_TRUE: the golden of this OS and backend, "button.png" read as "button.macos-metal.png" (Rtest_get_platform_tag). *>
	CInt per_platform;
	<* Folder of the .actual.png and .diff.png written on a mismatch. NULL: beside the golden. *>
	ZString output_directory;
}

<* What Rtest_expect_golden found. *>
struct GoldenResult
{
	GoldenStatus status;
	<* Size of the capture, in pixels. *>
	CInt width;
	<* Size of the capture, in pixels. *>
	CInt height;
	<* Pixels farther from the golden than the tolerance. *>
	CInt differing_pixels;
	<* Largest difference found on one channel (0..255). *>
	CInt max_channel_difference;
	<* The golden that was read or written (with the platform tag). Valid until the next call. *>
	ZString golden_path;
	<* One line that says what happened, for the log of the test. Valid until the next call. *>
	ZString message;
}

<* Memory exported by Rvulkan_texture_create_shared. *>
struct SharedTextureInfo
{
	<* POSIX: file descriptor (opaque fd). Windows: HANDLE (opaque win32). The caller owns it. *>
	iptr handle;
	<* Size of the memory allocation backing the image, in bytes. *>
	ulong allocation_size;
	CInt width;
	CInt height;
}

<*
 One primitive. All positions are in framebuffer pixels, origin top-left.
 Colors are 4 bytes R, G, B, A in memory order, straight (not premultiplied).

   kind      rect                 uv              radii              border_width
   RECT      x0, y0, x1, y1       u0, v0, u1, v1  tl, tr, br, bl     outline width
   GLYPH     x0, y0, x1, y1       u0, v0, u1, v1  -                  -
   SHADOW    x0, y0, x1, y1       -               tl, tr, br, bl     blur radius
   LINE      ax, ay, bx, by       -               [0] = thickness    -
   TRIANGLE  ax, ay, bx, by       -               [0], [1] = cx, cy  -
   GLASS     x0, y0, x1, y1       see below       tl, tr, br, bl     bevel width
   BLUR      x0, y0, x1, y1       see below       tl, tr, br, bl     outline width
   CURVE     ax, ay, dx, dy       see below       bx, by, cx, cy     thickness
   SHADER    x0, y0, x1, y1       params 0..3     tl, tr, br, bl     time (seconds)

 Fragments outside `clip` (x0, y0, x1, y1) are discarded.

 GLASS shows the *backdrop*: the frame as it was when the last
 R_DRAW_BACKDROP command was executed, sharp and blurred. Its fields are
   uv[0]         frost, 0 = clear glass .. 1 = fully blurred
   uv[1]         refraction: how far, in pixels, the rim bends the backdrop
   uv[2]         saturation of the backdrop, 1 = unchanged
   uv[3]         brightness added to the result (pressed / highlighted glass)
   color         tint laid over the backdrop; its alpha is the strength
   border_color  color of the light caught by the rim; its alpha is the intensity
   border_width  width in pixels of the curved rim that refracts
   flags         bits 8..15 = opacity of the whole primitive, 0..255
 A backend without backdrop support may draw GLASS as a rounded rectangle
 filled with `color`.

 CURVE is the cubic Bezier curve from a (rect[0], rect[1]) to d (rect[2],
 rect[3]) with the control points b and c (radii), drawn as a stroke with
 round ends:
   color         color at a
   border_color  color at d; the stroke shades from one to the other
   border_width  thickness of the stroke, in pixels
   uv[0]         radius of the halo around the stroke, in pixels (0 = none)
   uv[1]         opacity of the halo next to the stroke, 0..1
   uv[2]         where the pulses are: they move from a to d as it grows (one pulse takes the place of the next every 1)
   uv[3]         number of pulses along the curve (0 = none)
   flags         bits 8..15 = how bright the pulses are, 0..255
 A backend may draw it as a chain of LINE primitives.

 BLUR shows the backdrop out of focus, flat (no rim, no bending):
   uv[0]         radius of the blur, in pixels
   uv[1]         grain, 0 = none .. 1 = frosted
   uv[2]         saturation of the backdrop, 1 = unchanged
   uv[3]         brightness added to the result
   color         tint laid over the backdrop; its alpha is the strength
   border_color  color of the outline, when border_width is not 0
   flags         bits 8..15 = opacity of the whole primitive, 0..255
 A backend without backdrop support may draw it as a rounded rectangle
 filled with `color`.

 SHADER is drawn by the fragment shader of its command (R_DRAW_SHADER),
 an effect of the application or of Raven (raven_shader.h):
   uv            four parameters of the effect, as the application gave them
   color         first color of the effect
   border_color  second color of the effect
   border_width  time of the frame, in seconds (for animated effects)
   flags         bits 8..15 = opacity of the whole primitive, 0..255;
                 bits 16..23 = how much the pointer is over it (hover), 0..255;
                 bits 24..31 = how much it is pressed, 0..255;
                 R_INSTANCE_NO_POINTER: the effect does not follow the pointer
 The effect also gets RDrawData::pointer. A backend without custom shaders
 may draw it as a rounded rectangle filled with `color`.

 In a window that can be seen through (RNativeWindow::transparent), the
 alpha of the frame is what the window system blends with: GLASS and BLUR
 keep the alpha of the backdrop where they are not tinted.
*>
struct DrawInstance
{
	float[4] rect;
	float[4] uv;
	float[4] clip;
	float[4] radii;
	uint color;
	uint border_color;
	float border_width;
	uint flags;
}

struct DrawCommand
{
	DrawCommandType type;
	<* Texture sampled by the textured instances of the command, or R_INVALID_ID. *>
	Id texture;
	uint first_instance;
	uint instance_count;
	ViewportDrawCallback callback;
	void* user_data;
	Id viewport;
	<* x, y, width, height in pixels. *>
	CInt[4] rect;
	CInt[4] clip;
	Id shader;
}

<* Everything needed to render one frame of one window. *>
struct DrawData
{
	Id window;
	DrawInstance* instances;
	uint instance_count;
	DrawCommand* commands;
	uint command_count;
	uint framebuffer_width;
	uint framebuffer_height;
	float[4] clear_color;
	ulong frame_index;
	<* Pixels per logical unit of the window: effects sized in pixels (blur) follow it. *>
	float scale;
	<* R_TRUE: the frame waits for the vertical synchronization (Rset_vsync). *>
	CInt vsync;
	<* Where the pointer is, in framebuffer pixels; -1e6, -1e6 when it is not over the window (for the effects, R_DRAW_SHADER). *>
	float[2] pointer;
}

struct TextureDesc
{
	uint width;
	uint height;
	TextureFormat format;
	FilterType filter;
}

struct BackendInitInfo
{
	ZString app_name;
	CInt enable_validation;
	CInt vsync;
	WindowSystem window_system;
	<* Display connection of the window system (X11 Display*), or NULL. *>
	void* native_display;
}

<* Filled by RenderFrame when a capture is requested. *>
struct Capture
{
	<* RGBA8, allocated with Rpixels_alloc. NULL when capture is unsupported. *>
	char* pixels;
	CInt width;
	CInt height;
}

<* The type of BackendVTable.init. *>
alias BackendVTableInitFn = fn CInt(BackendInitInfo* info);
<* The type of BackendVTable.shutdown. *>
alias BackendVTableShutdownFn = fn void();
<* The type of BackendVTable.create_surface. *>
alias BackendVTableCreateSurfaceFn = fn CInt(Id window, NativeWindow* native, uint width, uint height);
<* The type of BackendVTable.destroy_surface. *>
alias BackendVTableDestroySurfaceFn = fn void(Id window);
<* The type of BackendVTable.create_texture. *>
alias BackendVTableCreateTextureFn = fn CInt(Id texture, TextureDesc* desc, void* pixels);
<* The type of BackendVTable.update_texture. *>
alias BackendVTableUpdateTextureFn = fn void(Id texture, uint x, uint y, uint width, uint height, void* pixels);
<* The type of BackendVTable.set_texture_filter. *>
alias BackendVTableSetTextureFilterFn = fn void(Id texture, FilterType filter);
<* The type of BackendVTable.destroy_texture. *>
alias BackendVTableDestroyTextureFn = fn void(Id texture);
<* The type of BackendVTable.render_frame. *>
alias BackendVTableRenderFrameFn = fn void(DrawData* data, Capture* capture);
<* The type of BackendVTable.wait_idle. *>
alias BackendVTableWaitIdleFn = fn void();
<* The type of BackendVTable.create_shader. *>
alias BackendVTableCreateShaderFn = fn CInt(Id shader, uint* spirv, usz size);
<* The type of BackendVTable.destroy_shader. *>
alias BackendVTableDestroyShaderFn = fn void(Id shader);
struct BackendVTable
{
	ZString name;
	BackendVTableInitFn init;
	BackendVTableShutdownFn shutdown;
	<* Creates the presentation surface (swapchain) of a window. *>
	BackendVTableCreateSurfaceFn create_surface;
	BackendVTableDestroySurfaceFn destroy_surface;
	<* `pixels` may be NULL (content undefined until UpdateTexture). *>
	BackendVTableCreateTextureFn create_texture;
	BackendVTableUpdateTextureFn update_texture;
	BackendVTableSetTextureFilterFn set_texture_filter;
	BackendVTableDestroyTextureFn destroy_texture;
	<*
	 Renders and presents one frame. The surface must follow
	 data->framebuffer_width / height (recreate the swapchain when they change).
	*>
	BackendVTableRenderFrameFn render_frame;
	<* Blocks until the GPU finished all submitted work. *>
	BackendVTableWaitIdleFn wait_idle;
	<*
	 Optional (NULL: SHADER primitives are drawn as plain rounded
	 rectangles). Makes a fragment shader of SPIR-V words usable by the
	 R_DRAW_SHADER commands that name `shader`. R_FALSE when it is refused.
	*>
	BackendVTableCreateShaderFn create_shader;
	BackendVTableDestroyShaderFn destroy_shader;
}

// ---- Widget

typedef Widget = inline Id;

<* Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT. *>
fn void Widget.set_remember(self, Remember mode) @inline => c::r_widget_set_remember((c::Rid)self, (c::RRemember)mode);

fn Remember Widget.get_remember(self) @inline => (Remember)c::r_widget_get_remember((c::Rid)self);

<* What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says). *>
fn void Widget.set_touch_mode(self, TouchMode mode) @inline => c::r_widget_set_touch_mode((c::Rid)self, (c::RTouchMode)mode);

fn TouchMode Widget.get_touch_mode(self) @inline => (TouchMode)c::r_widget_get_touch_mode((c::Rid)self);

<* R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE). *>
fn void Widget.set_touch_gestures(self, bool enabled) @inline => c::r_widget_set_touch_gestures((c::Rid)self, (CInt)enabled);

fn CInt Widget.get_touch_gestures(self) @inline => c::r_widget_get_touch_gestures((c::Rid)self);

<* R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE). *>
fn void Widget.set_pen_mouse(self, bool enabled) @inline => c::r_widget_set_pen_mouse((c::Rid)self, (CInt)enabled);

fn CInt Widget.get_pen_mouse(self) @inline => c::r_widget_get_pen_mouse((c::Rid)self);

fn void Widget.set_touch_callback(self, TouchCallback callback, void* user_data) @inline => c::r_widget_set_touch_callback((c::Rid)self, (c::RTouchCallback)callback, user_data);

fn void Widget.set_pen_callback(self, PenCallback callback, void* user_data) @inline => c::r_widget_set_pen_callback((c::Rid)self, (c::RPenCallback)callback, user_data);

fn void Widget.set_gesture_callback(self, GestureCallback callback, void* user_data) @inline => c::r_widget_set_gesture_callback((c::Rid)self, (c::RGestureCallback)callback, user_data);

<*
 Creates a widget. It is not shown until it is added to a parent
 that belongs to a window (Rwidget_add_child, Rwindow_set_content).
*>
fn Widget widget_create(WidgetType type) @inline => (Widget)c::r_widget_create((c::RWidgetType)type);

<* Deletes a widget and all its descendants. *>
fn void Widget.destroy(self) @inline => c::r_widget_destroy((c::Rid)self);

fn bool Widget.is_valid(self) @inline => c::r_widget_is_valid((c::Rid)self) != 0;

fn WidgetType Widget.get_type(self) @inline => (WidgetType)c::r_widget_get_type((c::Rid)self);

<*
 Appends a child to a panel. The parent takes ownership.
 A widget that already has a parent is moved.
 Returns `child`, so calls can be nested:
         Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
         R_INVALID_ID when the child replaced in a single-child container
         had a destroy callback that destroyed the container or `child`;
         `child`, when it is still there, is then not added.
*>
fn Widget Widget.add_child(self, Id child) @inline => (Widget)c::r_widget_add_child((c::Rid)self, (c::Rid)child);

fn Widget Widget.insert_child(self, Id child, CInt index) @inline => (Widget)c::r_widget_insert_child((c::Rid)self, (c::Rid)child, index);

<* Detaches a child without deleting it. The caller owns it again. *>
fn void Widget.remove_child(self, Id child) @inline => c::r_widget_remove_child((c::Rid)self, (c::Rid)child);

<* Deletes every child of a panel. *>
fn void Widget.clear_children(self) @inline => c::r_widget_clear_children((c::Rid)self);

fn Widget Widget.get_parent(self) @inline => (Widget)c::r_widget_get_parent((c::Rid)self);

fn CInt Widget.get_child_count(self) @inline => c::r_widget_get_child_count((c::Rid)self);

fn Widget Widget.get_child(self, CInt index) @inline => (Widget)c::r_widget_get_child((c::Rid)self, index);

<* Returns The window showing the widget, or R_INVALID_ID. *>
fn Window Widget.get_window(self) @inline => (Window)c::r_widget_get_window((c::Rid)self);

fn void Widget.set_name(self, ZString name) @inline => c::r_widget_set_name((c::Rid)self, (char*)name);

fn ZString Widget.get_name(self) @inline => (ZString)c::r_widget_get_name((c::Rid)self);

<*
 Finds a widget by name.
 Returns R_INVALID_ID when no widget has that name.
*>
fn Widget Widget.find(self, ZString name) @inline => (Widget)c::r_widget_find((c::Rid)self, (char*)name);

fn void Widget.set_visibility(self, Visibility visibility) @inline => c::r_widget_set_visibility((c::Rid)self, (c::RVisibility)visibility);

fn Visibility Widget.get_visibility(self) @inline => (Visibility)c::r_widget_get_visibility((c::Rid)self);

<* A disabled widget ignores input and is drawn dimmed, with its descendants. *>
fn void Widget.set_enabled(self, bool enabled) @inline => c::r_widget_set_enabled((c::Rid)self, (CInt)enabled);

fn bool Widget.is_enabled(self) @inline => c::r_widget_is_enabled((c::Rid)self) != 0;

<* R_FALSE lets mouse events pass through the widget (not its children). *>
fn void Widget.set_hit_testable(self, bool hit_testable) @inline => c::r_widget_set_hit_testable((c::Rid)self, (CInt)hit_testable);

<* Opacity multiplier applied to the widget and its descendants (0..1). *>
fn void Widget.set_opacity(self, float opacity) @inline => c::r_widget_set_opacity((c::Rid)self, opacity);

<*
 Gives the widget a transition that plays each time it appears:
 when its window is first drawn, when it is added to a window that is
 shown, and when it becomes visible again (Rwidget_set_visibility, a
 tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
*>
fn void Widget.set_transition(self, Transition transition, float delay_seconds) @inline => c::r_widget_set_transition((c::Rid)self, (c::RTransition)transition, delay_seconds);

<* Plays a transition once, now, whatever the widget was given with Rwidget_set_transition. *>
fn void Widget.play_transition(self, Transition transition, float delay_seconds) @inline => c::r_widget_play_transition((c::Rid)self, (c::RTransition)transition, delay_seconds);

<* R_TRUE clips the descendants to the bounds of the widget. *>
fn void Widget.set_clipping(self, bool clip) @inline => c::r_widget_set_clipping((c::Rid)self, (CInt)clip);

<*
 Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
  lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
*>
fn void Widget.set_tooltip(self, ZString text) @inline => c::r_widget_set_tooltip((c::Rid)self, (char*)text);

<* Returns The tooltip text of the widget, "" when it has none. *>
fn ZString Widget.get_tooltip(self) @inline => (ZString)c::r_widget_get_tooltip((c::Rid)self);

fn void Widget.set_cursor(self, Cursor cursor) @inline => c::r_widget_set_cursor((c::Rid)self, (c::RCursor)cursor);

<*
 Size constraints, in logical units. They apply to the desired size the
 widget reports to its parent. A negative value removes the constraint
 on that axis.
*>
fn void Widget.set_size(self, float width, float height) @inline => c::r_widget_set_size((c::Rid)self, width, height);

fn void Widget.set_min_size(self, float width, float height) @inline => c::r_widget_set_min_size((c::Rid)self, width, height);

fn void Widget.set_max_size(self, float width, float height) @inline => c::r_widget_set_max_size((c::Rid)self, width, height);

<* Bounds of the widget in its window, in logical units, after the last layout. *>
fn void Widget.get_rect(self, float* x, float* y, float* width, float* height) @inline => c::r_widget_get_rect((c::Rid)self, x, y, width, height);

fn void Widget.get_desired_size(self, float* width, float* height) @inline => c::r_widget_get_desired_size((c::Rid)self, width, height);

fn bool Widget.is_hovered(self) @inline => c::r_widget_is_hovered((c::Rid)self) != 0;

fn void Widget.set_focusable(self, bool focusable) @inline => c::r_widget_set_focusable((c::Rid)self, (CInt)focusable);

<* Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view). *>
fn void Widget.focus(self) @inline => c::r_widget_focus((c::Rid)self);

fn bool Widget.is_focused(self) @inline => c::r_widget_is_focused((c::Rid)self) != 0;

fn void Widget.set_user_handle(self, void* handle) @inline => c::r_widget_set_user_handle((c::Rid)self, handle);

fn void* Widget.get_user_handle(self) @inline => c::r_widget_get_user_handle((c::Rid)self);

fn void Widget.set_destroy_callback(self, WidgetDestroyCallback callback, void* user_data) @inline => c::r_widget_set_destroy_callback((c::Rid)self, (c::RWidgetDestroyCallback)callback, user_data);

fn void Widget.set_event_callback(self, WidgetEventCallback callback, void* user_data) @inline => c::r_widget_set_event_callback((c::Rid)self, (c::RWidgetEventCallback)callback, user_data);

<*
 Name of the action fired by the main event of the widget: button
 click, value change, text commit, item activation (see Raction_bind).
*>
fn void Widget.set_action(self, ZString action) @inline => c::r_widget_set_action((c::Rid)self, (char*)action);

fn ZString Widget.get_action(self) @inline => (ZString)c::r_widget_get_action((c::Rid)self);

<*
 Makes the widget a target for what is dragged from other
 applications: files from the file manager, text. It is highlighted
 while a drop on it would be accepted. NULL removes the callback.
*>
fn void Widget.set_drop_callback(self, DropCallback callback, void* user_data) @inline => c::r_widget_set_drop_callback((c::Rid)self, (c::RDropCallback)callback, user_data);

<*
 In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
 widget moves the window and a double click maximizes it, as a title bar
 does. The buttons, fields and other controls inside it keep working.
 In XML: WindowDrag="true".
*>
fn void Widget.set_window_drag(self, bool enabled) @inline => c::r_widget_set_window_drag((c::Rid)self, (CInt)enabled);

<* Deepest widget of a subtree under a point of its window, or R_INVALID_ID. *>
fn Widget Widget.hit_test(self, float x, float y) @inline => (Widget)c::r_widget_hit_test((c::Rid)self, x, y);

<*
 Deepest visible widget of a subtree under a point of its window,
 whether it reacts to the pointer or not: a label, a panel, a disabled
 button. What a design tool selects with a click.
*>
fn Id Widget.pick(self, float x, float y) @inline => (Id)c::r_widget_pick((c::Rid)self, x, y);

<* Menu opened by a right click on the widget. The widget does not own it. *>
fn void Widget.set_context_menu(self, Id menu) @inline => c::r_widget_set_context_menu((c::Rid)self, (c::Rid)menu);

<* Asks for the widget to be laid out and painted again. *>
fn void Widget.invalidate(self) @inline => c::r_widget_invalidate((c::Rid)self);

<*
 Overrides a theme color for one widget. R_COLOR_TEXT is also
 inherited by its descendants.
*>
fn void Widget.set_color(self, ColorRole role, float r, float g, float b, float a) @inline => c::r_widget_set_color((c::Rid)self, (c::RColorRole)role, r, g, b, a);

fn void Widget.clear_color(self, ColorRole role) @inline => c::r_widget_clear_color((c::Rid)self, (c::RColorRole)role);

<*
 The color the widget is drawn with for a role: its own, else
 the one of the styles of its theme that apply to it, else the one of
 its theme. What a custom widget should draw itself with.
*>
fn void Widget.get_color(self, ColorRole role, float* r, float* g, float* b, float* a) @inline => c::r_widget_get_color((c::Rid)self, (c::RColorRole)role, r, g, b, a);

<*
 Gives one widget a material of its own, whatever the theme:
 a solid button in a glass window, a panel of clear glass in a flat one.
 A widget that draws no surface (a box, a label) gets one of this
 material behind it: any widget can become a panel of glass.
 In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
*>
fn void Widget.set_material(self, Material material) @inline => c::r_widget_set_material((c::Rid)self, (c::RMaterial)material);

<* Returns The material the widget is drawn with: its own, or the one of the theme. *>
fn Material Widget.get_material(self) @inline => (Material)c::r_widget_get_material((c::Rid)self);

<* Overrides a theme metric for one widget. *>
fn void Widget.set_metric(self, Metric metric, float value) @inline => c::r_widget_set_metric((c::Rid)self, (c::RMetric)metric, value);

fn void Widget.clear_metric(self, Metric metric) @inline => c::r_widget_clear_metric((c::Rid)self, (c::RMetric)metric);

<*
 Returns The metric the widget uses: its own, else the one of a style,
 else the one of its theme; grown for larger text
 (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
*>
fn float Widget.get_metric(self, Metric metric) @inline => c::r_widget_get_metric((c::Rid)self, (c::RMetric)metric);

<*
 Classes of the widget, separated by spaces ("danger large"):
 the styles of the theme made for these classes apply to it
 (Rtheme_set_style_color, <Style Class="danger" .../> in a theme file).
 In XML: Class="...". NULL or "" removes them.
*>
fn void Widget.set_class(self, ZString classes) @inline => c::r_widget_set_class((c::Rid)self, (char*)classes);

<* Returns The classes, "" when it has none. Valid until they change. *>
fn ZString Widget.get_class(self) @inline => (ZString)c::r_widget_get_class((c::Rid)self);

fn void Widget.add_class(self, ZString style_class) @inline => c::r_widget_add_class((c::Rid)self, (char*)style_class);

fn void Widget.remove_class(self, ZString style_class) @inline => c::r_widget_remove_class((c::Rid)self, (char*)style_class);

fn bool Widget.has_class(self, ZString style_class) @inline => c::r_widget_has_class((c::Rid)self, (char*)style_class) != 0;

<*
 Gives the widget and everything inside it a theme of their own,
 by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
 bar in a light window, a preview of another theme. Menus and lists
 opened from inside follow. In XML: Theme="...".
 Returns R_FALSE, after reporting an error, when no theme has that name.
*>
fn void? Widget.set_theme(self, ZString name)
{
	if (!c::r_widget_set_theme((c::Rid)self, (char*)name)) return last_fault()~;
}

<* Returns Name of the theme the widget is drawn with. *>
fn ZString Widget.get_theme(self) @inline => (ZString)c::r_widget_get_theme((c::Rid)self);

<*
 Gives the widget and everything inside it a font, for the texts
 that have none of their own (a label given Rlabel_set_font keeps its
 own): a tool whose panels wear one font while the interface it shows
 keeps the font of the application. Menus and lists opened from inside
 follow.
*>
fn void Widget.set_font(self, Id font) @inline => c::r_widget_set_font((c::Rid)self, (c::Rid)font);

<* Returns The font given to the widget itself, or R_INVALID_ID. *>
fn Font Widget.get_font(self) @inline => (Font)c::r_widget_get_font((c::Rid)self);

<*
 Scrolls every ScrollBox above the widget so that the widget is
 visible. The library does it by itself for the focused widget when the
 focus comes from Tab or Rwidget_focus, and for a text field above the
 on-screen keyboard (Rwindow_get_keyboard_area).
*>
fn void Widget.scroll_into_view(self) @inline => c::r_widget_scroll_into_view((c::Rid)self);

<* Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL. *>
fn void Widget.set_direction(self, Direction direction) @inline => c::r_widget_set_direction((c::Rid)self, (c::RDirection)direction);

<* The direction the widget is laid out in: R_DIRECTION_LTR or _RTL. *>
fn Direction Widget.get_direction(self) @inline => (Direction)c::r_widget_get_direction((c::Rid)self);

<*
 Creates a widget tree from a document whose root element is a
 widget. The caller owns the returned widget until it is added to a parent.
*>
fn Widget? widget_create_from_xml(ZString xml, usz size)
{
	Id result = (Id)c::r_widget_create_from_xml((char*)xml, size);
	if (result == INVALID_ID) return last_fault()~;
	return (Widget)result;
}

fn Widget? widget_create_from_xml_file(ZString path)
{
	Id result = (Id)c::r_widget_create_from_xml_file((char*)path);
	if (result == INVALID_ID) return last_fault()~;
	return (Widget)result;
}

<*
 Sets a property from text, with the names and value syntax of the
 XML attributes. Handy for scripting and data-driven tools.
 Returns R_TRUE when the attribute exists for this widget and the value is valid.
*>
fn bool Widget.set_attribute(self, ZString name, ZString value) @inline => c::r_widget_set_attribute((c::Rid)self, (char*)name, (char*)value) != 0;

<*
 Returns The node a widget was built from, or R_INVALID_ID: not built
 from a document, or the document is gone. The widgets inside a tag
 declared with <Widget> all come from the node where the tag is used.
*>
fn XmlNode Widget.get_xml_node(self) @inline => (XmlNode)c::r_widget_get_xml_node((c::Rid)self);

<*
 Makes a widget show a key: an attribute ("Text", "Tooltip",
 "Title", "Placeholder"... any attribute that takes a text) is set to the
 translation now and every time the language changes. NULL or "" stops it.
 Same as Rwidget_set_attribute(widget, attribute, "@key").
*>
fn void Widget.set_text_key(self, ZString attribute, ZString key) @inline => c::r_widget_set_text_key((c::Rid)self, (char*)attribute, (char*)key);

<* What the screen reader says of the widget; NULL: what it shows (or the label before it). *>
fn void Widget.set_accessible_name(self, ZString name) @inline => c::r_widget_set_accessible_name((c::Rid)self, (char*)name);

<* The name the screen reader uses (given, or found). Valid until the next call. *>
fn ZString Widget.get_accessible_name(self) @inline => (ZString)c::r_widget_get_accessible_name((c::Rid)self);

<* A longer explanation, read after the name. *>
fn void Widget.set_accessible_description(self, ZString description) @inline => c::r_widget_set_accessible_description((c::Rid)self, (char*)description);

fn void Widget.set_accessible_role(self, AccessibleRole role) @inline => c::r_widget_set_accessible_role((c::Rid)self, (c::RAccessibleRole)role);

<* The role the screen reader sees (given, or the one of the type). *>
fn AccessibleRole Widget.get_accessible_role(self) @inline => (AccessibleRole)c::r_widget_get_accessible_role((c::Rid)self);

<* R_TRUE: hidden from screen readers, with what it contains (decoration). *>
fn void Widget.set_accessible_hidden(self, CInt hidden) @inline => c::r_widget_set_accessible_hidden((c::Rid)self, hidden);

<* The widget is named by another one (a label): its text is the name. *>
fn void Widget.set_accessible_labelled_by(self, Id label) @inline => c::r_widget_set_accessible_labelled_by((c::Rid)self, (c::Rid)label);

<*
 Explicit screen-reader press action, including for custom widgets.
 NULL removes the override. Does not change pointer or keyboard handling.
 Disabled widgets (including disabled ancestors) cannot be pressed.
*>
fn void Widget.set_accessible_action(self, AccessiblePressCallback press, void* user_data) @inline => c::r_widget_set_accessible_action((c::Rid)self, (c::RAccessiblePressCallback)press, user_data);

<*
 Override the checked state: 1 checked, 0 unchecked, -1 restores the
 widget's default (not checkable for a custom widget). The application owns
 this state; a press callback updates it when appropriate.
*>
fn void Widget.set_accessible_checked(self, bool checked) @inline => c::r_widget_set_accessible_checked((c::Rid)self, (CInt)checked);

<* Space kept around the child, inside its slot. All panels. *>
fn void Widget.slot_set_padding(self, float left, float top, float right, float bottom) @inline => c::r_slot_set_padding((c::Rid)self, left, top, right, bottom);

<* Alignment of the child inside its slot. Default: fill. All panels. *>
fn void Widget.slot_set_halign(self, HAlign align) @inline => c::r_slot_set_halign((c::Rid)self, (c::RHAlign)align);

fn void Widget.slot_set_valign(self, VAlign align) @inline => c::r_slot_set_valign((c::Rid)self, (c::RVAlign)align);

<*
 The slot takes the desired size of the child along the panel
 direction (Slate AutoWidth / AutoHeight). This is the default.
 VBox, HBox.
*>
fn void Widget.slot_set_auto(self) @inline => c::r_slot_set_auto((c::Rid)self);

<*
 The slot shares the space left by the auto slots, in proportion
 to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
 In a Splitter, the coefficient is the relative size of the pane.
*>
fn void Widget.slot_set_fill(self, float coefficient) @inline => c::r_slot_set_fill((c::Rid)self, coefficient);

<* Upper bound of the slot along the panel direction. 0 = none. VBox, HBox. *>
fn void Widget.slot_set_max_size(self, float max_size) @inline => c::r_slot_set_max_size((c::Rid)self, max_size);

<* Cell of the child. Grid, UniformGrid. *>
fn void Widget.slot_set_grid(self, CInt column, CInt row) @inline => c::r_slot_set_grid((c::Rid)self, column, row);

fn void Widget.slot_set_grid_span(self, CInt column_span, CInt row_span) @inline => c::r_slot_set_grid_span((c::Rid)self, column_span, row_span);

<*
 Canvas placement. Anchors are fractions of the canvas size (0..1).
   - anchors equal on an axis: the child is at anchor + position, with
     the slot size (or its desired size when the slot size is <= 0);
   - anchors different on an axis: the child stretches between them,
     position and size are then the near and far margins.
 Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
*>
fn void Widget.slot_set_anchors(self, float min_x, float min_y, float max_x, float max_y) @inline => c::r_slot_set_anchors((c::Rid)self, min_x, min_y, max_x, max_y);

fn void Widget.slot_set_position(self, float x, float y) @inline => c::r_slot_set_position((c::Rid)self, x, y);

fn void Widget.slot_set_size(self, float width, float height) @inline => c::r_slot_set_size((c::Rid)self, width, height);

fn void Widget.slot_set_alignment(self, float x, float y) @inline => c::r_slot_set_alignment((c::Rid)self, x, y);

<* Title of the tab showing the child. TabView. *>
fn void Widget.slot_set_title(self, ZString title) @inline => c::r_slot_set_title((c::Rid)self, (char*)title);

// ---- Label

typedef Label = inline Widget;

<* Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text. *>
fn Label label_create(ZString text) @inline => (Label)c::r_label_create((char*)text);

<* Sets the text. '\n' starts a new line. *>
fn void Label.set_text(self, ZString text) @inline => c::r_label_set_text((c::Rid)self, (char*)text);

fn ZString Label.get_text(self) @inline => (ZString)c::r_label_get_text((c::Rid)self);

<* R_INVALID_ID uses the theme font. *>
fn void Label.set_font(self, Id font) @inline => c::r_label_set_font((c::Rid)self, (c::Rid)font);

<* Font size in logical units. 0 uses R_METRIC_FONT_SIZE. *>
fn void Label.set_text_size(self, float size) @inline => c::r_label_set_text_size((c::Rid)self, size);

fn void Label.set_text_align(self, TextAlign align) @inline => c::r_label_set_text_align((c::Rid)self, (c::RTextAlign)align);

<* R_TRUE wraps the text on the width given by the parent. *>
fn void Label.set_wrap(self, bool wrap) @inline => c::r_label_set_wrap((c::Rid)self, (CInt)wrap);

<* Text color (R_COLOR_TEXT of this widget). *>
fn void Label.set_color(self, float r, float g, float b, float a) @inline => c::r_label_set_color((c::Rid)self, r, g, b, a);

<*
 R_TRUE reads the text as Markdown and shows it formatted
 (Markdown="true" in XML):

   # titles, **strong**, *emphasis*, `code`, ~~struck~~, [links](url),
   lists and lists in lists, - [x] task lists, > quotes, --- rules,
   | tables |, images alone on their line, and ``` blocks of code with
   the colors of their language (```c, ```python...: the languages of
   the text editor, raven_text_editor.h).

 The text wraps on the width of the label unless Rlabel_set_wrap said
 otherwise; put the label in a scroll box for a long document. Strong
 and emphasized text use the bold and italic of the font
 (Rfont_set_variant), which Raven derives from the font itself when it
 was given none. The colors come from the theme: R_COLOR_LINK,
 R_COLOR_CODE, R_COLOR_SEPARATOR, R_COLOR_ACCENT.
*>
fn void Label.set_markdown(self, bool enabled) @inline => c::r_label_set_markdown((c::Rid)self, (CInt)enabled);

fn CInt Label.get_markdown(self) @inline => c::r_label_get_markdown((c::Rid)self);

<*
 Markdown: draws the blocks of code whose language is "mermaid"
 as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
 they are shown as code. A diagram wider than the label is scaled down.
*>
fn void Label.set_mermaid(self, bool enabled) @inline => c::r_label_set_mermaid((c::Rid)self, (CInt)enabled);

fn CInt Label.get_mermaid(self) @inline => c::r_label_get_mermaid((c::Rid)self);

<*
 Markdown: shows a floating copy button in the top-right corner
 of fenced code blocks (on by default; CodeCopy="false" in XML turns it
 off). Clicking it copies the raw code of the block to the clipboard.
*>
fn void Label.set_code_copy(self, bool enabled) @inline => c::r_label_set_code_copy((c::Rid)self, (CInt)enabled);

fn CInt Label.get_code_copy(self) @inline => c::r_label_get_code_copy((c::Rid)self);

fn void Label.set_link_callback(self, LabelLinkCallback callback, void* user_data) @inline => c::r_label_set_link_callback((c::Rid)self, (c::RLabelLinkCallback)callback, user_data);

<* The text of a Markdown label without its marks, as a reader sees it. Valid until the next call. *>
fn ZString Label.get_plain_text(self) @inline => (ZString)c::r_label_get_plain_text((c::Rid)self);

<*
 R_TRUE lets the user select the text of the label with the
 mouse, as on a web page (Selectable="true" in XML): drag to select, a
 double click selects a word, a triple click a paragraph, Shift + click
 extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects
 everything. A click elsewhere takes the selection away. Plain and
 Markdown labels alike: a copy of a Markdown label is its text without
 the marks, and its links are still clicked, not selected. The label
 takes the mouse (what holds it no longer receives the clicks on it) and
 the keyboard after a click; Tab passes it by. Default R_FALSE.
*>
fn void Label.set_selectable(self, bool selectable) @inline => c::r_label_set_selectable((c::Rid)self, (CInt)selectable);

fn bool Label.get_selectable(self) @inline => c::r_label_get_selectable((c::Rid)self) != 0;

<* The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call. *>
fn ZString Label.get_selected_text(self) @inline => (ZString)c::r_label_get_selected_text((c::Rid)self);

<* Selects the whole text of a selectable label. *>
fn void Label.select_all(self) @inline => c::r_label_select_all((c::Rid)self);

fn void Label.clear_selection(self) @inline => c::r_label_clear_selection((c::Rid)self);

// ---- Button

typedef Button = inline Widget;

<* Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text. *>
fn Button button_create(ZString text) @inline => (Button)c::r_button_create((char*)text);

<*
 Sets the content of the button to a label. A button can instead
 hold any single child widget (Rwidget_add_child), e.g. an HBox with an icon.
*>
fn void Button.set_text(self, ZString text) @inline => c::r_button_set_text((c::Rid)self, (char*)text);

fn void Button.set_style(self, ButtonStyle style) @inline => c::r_button_set_style((c::Rid)self, (c::RButtonStyle)style);

fn void Button.set_clicked_callback(self, ButtonClickedCallback callback, void* user_data) @inline => c::r_button_set_clicked_callback((c::Rid)self, (c::RButtonClickedCallback)callback, user_data);

// ---- Checkbox

typedef Checkbox = inline Widget;

fn Checkbox checkbox_create(ZString text) @inline => (Checkbox)c::r_checkbox_create((char*)text);

fn void Checkbox.set_text(self, ZString text) @inline => c::r_checkbox_set_text((c::Rid)self, (char*)text);

fn ZString Checkbox.get_text(self) @inline => (ZString)c::r_checkbox_get_text((c::Rid)self);

fn void Checkbox.set_checked(self, bool checked) @inline => c::r_checkbox_set_checked((c::Rid)self, (CInt)checked);

fn bool Checkbox.is_checked(self) @inline => c::r_checkbox_is_checked((c::Rid)self) != 0;

fn void Checkbox.set_style(self, CheckboxStyle style) @inline => c::r_checkbox_set_style((c::Rid)self, (c::RCheckboxStyle)style);

fn void Checkbox.set_changed_callback(self, CheckboxChangedCallback callback, void* user_data) @inline => c::r_checkbox_set_changed_callback((c::Rid)self, (c::RCheckboxChangedCallback)callback, user_data);

// ---- Slider

typedef Slider = inline Widget;

<* A new Slider (widget_create(WidgetType.SLIDER)). *>
fn Slider slider_create() @inline => (Slider)c::r_widget_create(c::R_WIDGET_SLIDER);

fn void Slider.set_range(self, float minimum, float maximum) @inline => c::r_slider_set_range((c::Rid)self, minimum, maximum);

fn void Slider.set_value(self, float value) @inline => c::r_slider_set_value((c::Rid)self, value);

fn float Slider.get_value(self) @inline => c::r_slider_get_value((c::Rid)self);

<* The range given with Rslider_set_range and the step (NULL for what is not wanted). *>
fn void Slider.get_range(self, float* minimum, float* maximum, float* step) @inline => c::r_slider_get_range((c::Rid)self, minimum, maximum, step);

<* Snaps the value to multiples of `step`. 0 = continuous (default). *>
fn void Slider.set_step(self, float step) @inline => c::r_slider_set_step((c::Rid)self, step);

fn void Slider.set_orientation(self, Orientation orientation) @inline => c::r_slider_set_orientation((c::Rid)self, (c::ROrientation)orientation);

fn void Slider.set_changed_callback(self, SliderChangedCallback callback, void* user_data) @inline => c::r_slider_set_changed_callback((c::Rid)self, (c::RSliderChangedCallback)callback, user_data);

// ---- ProgressBar

typedef ProgressBar = inline Widget;

<* A new ProgressBar (widget_create(WidgetType.PROGRESSBAR)). *>
fn ProgressBar progress_bar_create() @inline => (ProgressBar)c::r_widget_create(c::R_WIDGET_PROGRESSBAR);

<* Progress between 0 and 1. *>
fn void ProgressBar.set_value(self, float value) @inline => c::r_progress_bar_set_value((c::Rid)self, value);

fn float ProgressBar.get_value(self) @inline => c::r_progress_bar_get_value((c::Rid)self);

// ---- Image

typedef Image = inline Widget;

<* A new Image (widget_create(WidgetType.IMAGE)). *>
fn Image image_create() @inline => (Image)c::r_widget_create(c::R_WIDGET_IMAGE);

<*
 Decodes an image file held in memory (PNG, JPEG, BMP, TGA) into
 tightly packed RGBA8 pixels, without making a texture: for pictures
 that arrive one after the other and go to Rtexture_update. Thread-safe,
 so that the decoding can be done away from the UI thread.
 Returns The pixels, to release with Rpixels_free; NULL when the data
 is not an image Raven can read.
*>
alias image_decode = c::r_image_decode;

<*
 Reads what an image file in memory holds without keeping its
 pixels: its size, its frames (1 for a still image, more for an animated
 GIF or APNG) and how many times it plays (0: forever). Thread-safe.
 Each pointer may be NULL.
 Returns R_FALSE when the data is not an image Raven can read.
*>
fn bool image_decode_info(void* data, usz data_size, CInt* width, CInt* height, CInt* frame_count, CInt* loop_count) @inline => c::r_image_decode_info(data, data_size, width, height, frame_count, loop_count) != 0;

<*
 Decodes one frame of an animated GIF or APNG into tightly packed
 RGBA8 pixels, composed as it is shown (the frames before it drawn and
 disposed of). Frame 0 of a still image is the image. Thread-safe.
 Returns The pixels, to release with Rpixels_free; NULL when the frame does not exist.
*>
alias image_decode_frame = c::r_image_decode_frame;

<*
 Encodes tightly packed RGBA8 pixels (what Rwindow_capture
 returns) as a PNG file in memory. Thread-safe.
 Returns The bytes of the file, to release with Rpixels_free; NULL when
 there are no pixels.
*>
alias image_encode_png = c::r_image_encode_png;

<*
 Writes tightly packed RGBA8 pixels to a PNG file: a screenshot
 of Rwindow_capture, a picture made by the application. Thread-safe.
 Returns R_FALSE when the file cannot be written.
*>
fn bool image_save_png(ZString path, char* rgba, CInt width, CInt height) @inline => c::r_image_save_png((char*)path, rgba, width, height) != 0;

fn void Image.set_texture(self, Id texture) @inline => c::r_image_set_texture((c::Rid)self, (c::Rid)texture);

<*
 Color the image is multiplied by (white by default). An SVG in
 currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
 the text around it until a tint is given; then in the tint. XML: Tint.
*>
fn void Image.set_tint_color(self, float r, float g, float b, float a) @inline => c::r_image_set_tint_color((c::Rid)self, r, g, b, a);

<* R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText. *>
fn void Image.set_tint_text(self, bool enabled) @inline => c::r_image_set_tint_text((c::Rid)self, (CInt)enabled);

fn void Image.set_stretch(self, Stretch stretch) @inline => c::r_image_set_stretch((c::Rid)self, (c::RStretch)stretch);

<* Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1. *>
fn void Image.set_region(self, float min_u, float min_v, float max_u, float max_v) @inline => c::r_image_set_region((c::Rid)self, min_u, min_v, max_u, max_v);

fn void Image.set_corner_radius(self, float radius) @inline => c::r_image_set_corner_radius((c::Rid)self, radius);

<* R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more). *>
fn bool Image.is_animated(self) @inline => c::r_image_is_animated((c::Rid)self) != 0;

<* Returns The frames of its animation; 1 for a still image, 0 without a texture. *>
fn CInt Image.get_frame_count(self) @inline => c::r_image_get_frame_count((c::Rid)self);

<* Returns The seconds one play of its animation lasts (0 for a still image). *>
fn double Image.get_duration(self) @inline => c::r_image_get_duration((c::Rid)self);

<* Returns The seconds a frame of its animation is shown (0 for a frame that does not exist). *>
fn double Image.get_frame_delay(self, CInt frame) @inline => c::r_image_get_frame_delay((c::Rid)self, frame);

<*
 Plays the animation from the frame it is on (from the first
 again when it had finished). An Image plays as soon as it is given an
 animated texture, unless XML says Animate="false".
*>
fn void Image.play(self) @inline => c::r_image_play((c::Rid)self);

<* Stops the animation on the frame it is on. *>
fn void Image.pause(self) @inline => c::r_image_pause((c::Rid)self);

<* Stops the animation and shows its first frame. *>
fn void Image.stop(self) @inline => c::r_image_stop((c::Rid)self);

fn bool Image.is_playing(self) @inline => c::r_image_is_playing((c::Rid)self) != 0;

<* Shows a frame (from 0), playing on from it if it plays. *>
fn void Image.set_frame(self, CInt frame) @inline => c::r_image_set_frame((c::Rid)self, frame);

fn CInt Image.get_frame(self) @inline => c::r_image_get_frame((c::Rid)self);

<*
 How many times the animation plays before it stops on its last
 frame: 0 forever, -1 what the file says (the default). XML: Loop
 (a number; also Forever, Once).
*>
fn void Image.set_loop_count(self, CInt count) @inline => c::r_image_set_loop_count((c::Rid)self, count);

<* Returns The plays of the animation (0: forever), the file's unless it was set. *>
fn CInt Image.get_loop_count(self) @inline => c::r_image_get_loop_count((c::Rid)self);

fn void Image.set_finished_callback(self, ImageFinishedCallback callback, void* user_data) @inline => c::r_image_set_finished_callback((c::Rid)self, (c::RImageFinishedCallback)callback, user_data);

// ---- TextInput

typedef TextInput = inline Widget;

<* A new TextInput (widget_create(WidgetType.TEXT_INPUT)). *>
fn TextInput text_input_create() @inline => (TextInput)c::r_widget_create(c::R_WIDGET_TEXT_INPUT);

fn void TextInput.set_text(self, ZString text) @inline => c::r_text_input_set_text((c::Rid)self, (char*)text);

fn ZString TextInput.get_text(self) @inline => (ZString)c::r_text_input_get_text((c::Rid)self);

<* Dimmed text shown while the input is empty. *>
fn void TextInput.set_placeholder(self, ZString text) @inline => c::r_text_input_set_placeholder((c::Rid)self, (char*)text);

fn void TextInput.set_password(self, bool password) @inline => c::r_text_input_set_password((c::Rid)self, (CInt)password);

fn bool TextInput.is_password(self) @inline => c::r_text_input_is_password((c::Rid)self) != 0;

fn bool TextInput.is_read_only(self) @inline => c::r_text_input_is_read_only((c::Rid)self) != 0;

fn void TextInput.set_read_only(self, bool read_only) @inline => c::r_text_input_set_read_only((c::Rid)self, (CInt)read_only);

<* Maximum number of characters. 0 = no limit (default). *>
fn void TextInput.set_max_length(self, CInt max_length) @inline => c::r_text_input_set_max_length((c::Rid)self, max_length);

fn void TextInput.select_all(self) @inline => c::r_text_input_select_all((c::Rid)self);

<* What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT. *>
fn void TextInput.set_input_type(self, TextInputType type) @inline => c::r_text_input_set_input_type((c::Rid)self, (c::RTextInputType)type);

fn TextInputType TextInput.get_input_type(self) @inline => (TextInputType)c::r_text_input_get_input_type((c::Rid)self);

<* The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT. *>
fn void TextInput.set_return_key(self, ReturnKey key) @inline => c::r_text_input_set_return_key((c::Rid)self, (c::RReturnKey)key);

fn ReturnKey TextInput.get_return_key(self) @inline => (ReturnKey)c::r_text_input_get_return_key((c::Rid)self);

<* Called on every edit. *>
fn void TextInput.set_changed_callback(self, TextChangedCallback callback, void* user_data) @inline => c::r_text_input_set_changed_callback((c::Rid)self, (c::RTextChangedCallback)callback, user_data);

<* Called when Enter is pressed. This also fires the action of the widget. *>
fn void TextInput.set_committed_callback(self, TextChangedCallback callback, void* user_data) @inline => c::r_text_input_set_committed_callback((c::Rid)self, (c::RTextChangedCallback)callback, user_data);

<*
 Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
 a right click on one offers corrections (see SPELL CHECKING). Off by
 default. A password is never checked.
*>
fn void TextInput.set_spell_check(self, bool enabled) @inline => c::r_text_input_set_spell_check((c::Rid)self, (CInt)enabled);

fn CInt TextInput.get_spell_check(self) @inline => c::r_text_input_get_spell_check((c::Rid)self);

<* Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language). *>
fn void TextInput.set_spell_language(self, ZString language) @inline => c::r_text_input_set_spell_language((c::Rid)self, (char*)language);

// ---- SpinBox

typedef SpinBox = inline Widget;

<* A new SpinBox (widget_create(WidgetType.SPIN_BOX)). *>
fn SpinBox spin_box_create() @inline => (SpinBox)c::r_widget_create(c::R_WIDGET_SPIN_BOX);

fn void SpinBox.set_range(self, double minimum, double maximum) @inline => c::r_spin_box_set_range((c::Rid)self, minimum, maximum);

fn void SpinBox.set_value(self, double value) @inline => c::r_spin_box_set_value((c::Rid)self, value);

fn double SpinBox.get_value(self) @inline => c::r_spin_box_get_value((c::Rid)self);

<* The range and the step (NULL for what is not wanted). *>
fn void SpinBox.get_range(self, double* minimum, double* maximum, double* step) @inline => c::r_spin_box_get_range((c::Rid)self, minimum, maximum, step);

fn void SpinBox.set_step(self, double step) @inline => c::r_spin_box_set_step((c::Rid)self, step);

<* Digits shown after the decimal point. Default: 2. *>
fn void SpinBox.set_decimals(self, CInt decimals) @inline => c::r_spin_box_set_decimals((c::Rid)self, decimals);

<*
 Step buttons in the looks of Raven too: a down button at the left
 end and an up button at the right end, the value between them (XML
 `Buttons="True"`). A click steps once; holding a button repeats its step.
 The platform looks (Windows, GNOME, macOS) always draw their own buttons.
 Default: R_FALSE (drag to scrub, arrows / wheel to step).
*>
fn void SpinBox.set_buttons(self, CInt buttons) @inline => c::r_spin_box_set_buttons((c::Rid)self, buttons);

fn CInt SpinBox.get_buttons(self) @inline => c::r_spin_box_get_buttons((c::Rid)self);

fn void SpinBox.set_changed_callback(self, SpinBoxChangedCallback callback, void* user_data) @inline => c::r_spin_box_set_changed_callback((c::Rid)self, (c::RSpinBoxChangedCallback)callback, user_data);

// ---- ComboBox

typedef ComboBox = inline Widget;

<* A new ComboBox (widget_create(WidgetType.COMBO_BOX)). *>
fn ComboBox combo_box_create() @inline => (ComboBox)c::r_widget_create(c::R_WIDGET_COMBO_BOX);

<* Returns The index of the new item. *>
fn CInt ComboBox.add_item(self, ZString text) @inline => c::r_combo_box_add_item((c::Rid)self, (char*)text);

fn void ComboBox.clear_items(self) @inline => c::r_combo_box_clear_items((c::Rid)self);

fn CInt ComboBox.get_item_count(self) @inline => c::r_combo_box_get_item_count((c::Rid)self);

fn ZString ComboBox.get_item_text(self, CInt index) @inline => (ZString)c::r_combo_box_get_item_text((c::Rid)self, index);

<* Selects an item. -1 selects nothing. *>
fn void ComboBox.set_selected(self, CInt index) @inline => c::r_combo_box_set_selected((c::Rid)self, index);

fn CInt ComboBox.get_selected(self) @inline => c::r_combo_box_get_selected((c::Rid)self);

fn void ComboBox.set_changed_callback(self, ComboBoxChangedCallback callback, void* user_data) @inline => c::r_combo_box_set_changed_callback((c::Rid)self, (c::RComboBoxChangedCallback)callback, user_data);

<*
 R_TRUE: the combo box is a text field with its list: the user
 may type a text that is not one of the items (Editable="true"). The text
 is Rcombo_box_get_text; choosing an item puts its text there. A typed
 text equal to an item selects it, any other selects nothing (-1).
*>
fn void ComboBox.set_editable(self, CInt editable) @inline => c::r_combo_box_set_editable((c::Rid)self, editable);

fn bool ComboBox.is_editable(self) @inline => c::r_combo_box_is_editable((c::Rid)self) != 0;

<*
 R_TRUE: typing in the combo box filters its list (Searchable="true"):
 the items that contain what was typed, without regard to case or
 accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
 matches. Up and Down move in the list, Enter chooses, Escape closes it.
 A searchable combo box that is not editable comes back to the item
 chosen when nothing is.
*>
fn void ComboBox.set_searchable(self, CInt searchable) @inline => c::r_combo_box_set_searchable((c::Rid)self, searchable);

fn bool ComboBox.is_searchable(self) @inline => c::r_combo_box_is_searchable((c::Rid)self) != 0;

<* The text shown: what was typed in an editable combo box, else the text of the selected item ("" for none). *>
fn ZString ComboBox.get_text(self) @inline => (ZString)c::r_combo_box_get_text((c::Rid)self);

<* Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text. *>
fn void ComboBox.set_text(self, ZString text) @inline => c::r_combo_box_set_text((c::Rid)self, (char*)text);

fn void ComboBox.set_text_changed_callback(self, ComboBoxTextCallback callback, void* user_data) @inline => c::r_combo_box_set_text_changed_callback((c::Rid)self, (c::RComboBoxTextCallback)callback, user_data);

<* Opens (R_TRUE) or closes the list. *>
fn void ComboBox.set_open(self, CInt open) @inline => c::r_combo_box_set_open((c::Rid)self, open);

fn bool ComboBox.is_open(self) @inline => c::r_combo_box_is_open((c::Rid)self) != 0;

// ---- Separator

typedef Separator = inline Widget;

<* A new Separator (widget_create(WidgetType.SEPARATOR)). *>
fn Separator separator_create() @inline => (Separator)c::r_widget_create(c::R_WIDGET_SEPARATOR);

<* R_HORIZONTAL draws a horizontal line (default). *>
fn void Separator.set_orientation(self, Orientation orientation) @inline => c::r_separator_set_orientation((c::Rid)self, (c::ROrientation)orientation);

// ---- ListView

typedef ListView = inline Widget;

<* A new ListView (widget_create(WidgetType.LIST_VIEW)). *>
fn ListView list_view_create() @inline => (ListView)c::r_widget_create(c::R_WIDGET_LIST_VIEW);

<* Returns The index of the new item. *>
fn CInt ListView.add_item(self, ZString text) @inline => c::r_list_view_add_item((c::Rid)self, (char*)text);

fn void ListView.set_item_text(self, CInt index, ZString text) @inline => c::r_list_view_set_item_text((c::Rid)self, index, (char*)text);

fn ZString ListView.get_item_text(self, CInt index) @inline => (ZString)c::r_list_view_get_item_text((c::Rid)self, index);

fn void ListView.remove_item(self, CInt index) @inline => c::r_list_view_remove_item((c::Rid)self, index);

fn void ListView.clear_items(self) @inline => c::r_list_view_clear_items((c::Rid)self);

fn CInt ListView.get_item_count(self) @inline => c::r_list_view_get_item_count((c::Rid)self);

fn void ListView.set_virtual_items(self, CInt count, ListItemTextCallback callback, void* user_data) @inline => c::r_list_view_set_virtual_items((c::Rid)self, count, (c::RListItemTextCallback)callback, user_data);

fn void ListView.set_item_color_callback(self, ListItemColorCallback callback, void* user_data) @inline => c::r_list_view_set_item_color_callback((c::Rid)self, (c::RListItemColorCallback)callback, user_data);

<* Selects a row. -1 selects nothing. *>
fn void ListView.set_selected(self, CInt index) @inline => c::r_list_view_set_selected((c::Rid)self, index);

fn CInt ListView.get_selected(self) @inline => c::r_list_view_get_selected((c::Rid)self);

fn void ListView.scroll_to_item(self, CInt index) @inline => c::r_list_view_scroll_to_item((c::Rid)self, index);

fn void ListView.set_selection_changed_callback(self, ListEventCallback callback, void* user_data) @inline => c::r_list_view_set_selection_changed_callback((c::Rid)self, (c::RListEventCallback)callback, user_data);

<* Called on double click or Enter. This also fires the action of the widget. *>
fn void ListView.set_activated_callback(self, ListEventCallback callback, void* user_data) @inline => c::r_list_view_set_activated_callback((c::Rid)self, (c::RListEventCallback)callback, user_data);

// ---- TreeView

typedef TreeView = inline Widget;

<* A new TreeView (widget_create(WidgetType.TREE_VIEW)). *>
fn TreeView tree_view_create() @inline => (TreeView)c::r_widget_create(c::R_WIDGET_TREE_VIEW);

<*
 Adds an item.
 Returns The handle of the new item.
*>
fn TreeItem TreeView.add_item(self, Id parent_item, ZString text) @inline => (TreeItem)c::r_tree_view_add_item((c::Rid)self, (c::Rid)parent_item, (char*)text);

fn void TreeView.clear_items(self) @inline => c::r_tree_view_clear_items((c::Rid)self);

<* Top-level items of a tree. *>
fn CInt TreeView.get_item_count(self) @inline => c::r_tree_view_get_item_count((c::Rid)self);

fn TreeItem TreeView.get_item(self, CInt index) @inline => (TreeItem)c::r_tree_view_get_item((c::Rid)self, index);

<* Selects an item. R_INVALID_ID selects nothing. *>
fn void TreeView.set_selected_item(self, Id item) @inline => c::r_tree_view_set_selected_item((c::Rid)self, (c::Rid)item);

fn TreeItem TreeView.get_selected_item(self) @inline => (TreeItem)c::r_tree_view_get_selected_item((c::Rid)self);

fn void TreeView.set_selection_changed_callback(self, TreeEventCallback callback, void* user_data) @inline => c::r_tree_view_set_selection_changed_callback((c::Rid)self, (c::RTreeEventCallback)callback, user_data);

<* Called on double click or Enter. This also fires the action of the widget. *>
fn void TreeView.set_activated_callback(self, TreeEventCallback callback, void* user_data) @inline => c::r_tree_view_set_activated_callback((c::Rid)self, (c::RTreeEventCallback)callback, user_data);

<*
 Several items can be selected: Ctrl + click adds or removes one,
 Shift + click selects a range. The selection callback receives the item
 clicked last (the primary one, Rtree_view_get_selected_item).
*>
fn void TreeView.set_multi_select(self, bool enabled) @inline => c::r_tree_view_set_multi_select((c::Rid)self, (CInt)enabled);

fn void TreeView.clear_selection(self) @inline => c::r_tree_view_clear_selection((c::Rid)self);

<* Selected items, top to bottom. *>
fn CInt TreeView.get_selection_count(self) @inline => c::r_tree_view_get_selection_count((c::Rid)self);

fn Id TreeView.get_selection(self, CInt index) @inline => (Id)c::r_tree_view_get_selection((c::Rid)self, index);

fn void TreeView.scroll_to_item(self, Id item) @inline => c::r_tree_view_scroll_to_item((c::Rid)self, (c::Rid)item);

fn void TreeView.set_context_callback(self, TreeContextCallback callback, void* user_data) @inline => c::r_tree_view_set_context_callback((c::Rid)self, (c::RTreeContextCallback)callback, user_data);

<*
 Items can be dragged: the selection is given to Rdrag_begin with
 this type and, as data, the handles of the items in decimal separated
 by spaces. NULL: no drag (default).
*>
fn void TreeView.set_drag_type(self, ZString type) @inline => c::r_tree_view_set_drag_type((c::Rid)self, (char*)type);

<* Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID. *>
fn TreeItem TreeView.get_item_at(self, float local_x, float local_y) @inline => (TreeItem)c::r_tree_view_get_item_at((c::Rid)self, local_x, local_y);

<* Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it. *>
fn void TreeView.set_drop_highlight(self, Id item, bool whole_tree) @inline => c::r_tree_view_set_drop_highlight((c::Rid)self, (c::Rid)item, (CInt)whole_tree);

// ---- MenuItem

typedef MenuItem = inline Widget;

<* A new MenuItem (widget_create(WidgetType.MENU_ITEM)). *>
fn MenuItem menu_item_create() @inline => (MenuItem)c::r_widget_create(c::R_WIDGET_MENU_ITEM);

fn void MenuItem.set_text(self, ZString text) @inline => c::r_menu_item_set_text((c::Rid)self, (char*)text);

fn ZString MenuItem.get_text(self) @inline => (ZString)c::r_menu_item_get_text((c::Rid)self);

<*
 Shows a shortcut next to the item and triggers the item when the
 keys are pressed in the window of its menu bar.
*>
fn void MenuItem.set_shortcut(self, Key key, Modifier modifiers) @inline => c::r_menu_item_set_shortcut((c::Rid)self, (c::RKey)key, (c::Ruint)modifiers);

<*
 Display-only shortcut hint; copied, never binds a key. Overrides
 the formatted shortcut without changing its binding. NULL restores the
 formatted shortcut; an empty string hides it. XML: ShortcutText.
*>
fn void MenuItem.set_shortcut_text(self, ZString text) @inline => c::r_menu_item_set_shortcut_text((c::Rid)self, (char*)text);

fn void MenuItem.set_checkable(self, bool checkable) @inline => c::r_menu_item_set_checkable((c::Rid)self, (CInt)checkable);

fn void MenuItem.set_checked(self, bool checked) @inline => c::r_menu_item_set_checked((c::Rid)self, (CInt)checked);

<* Icon drawn before the text of a menu item (after the check mark column). *>
fn void MenuItem.set_icon(self, Id texture, float u0, float v0, float u1, float v1, bool tint) @inline => c::r_menu_item_set_icon((c::Rid)self, (c::Rid)texture, u0, v0, u1, v1, (CInt)tint);

fn bool MenuItem.is_checked(self) @inline => c::r_menu_item_is_checked((c::Rid)self) != 0;

fn void MenuItem.set_clicked_callback(self, MenuItemClickedCallback callback, void* user_data) @inline => c::r_menu_item_set_clicked_callback((c::Rid)self, (c::RMenuItemClickedCallback)callback, user_data);

// ---- Menu

typedef Menu = inline Widget;

<* A new Menu (widget_create(WidgetType.MENU)). *>
fn Menu menu_create() @inline => (Menu)c::r_widget_create(c::R_WIDGET_MENU);

<* Creates a menu inside a menu bar or as a sub-menu of another menu. *>
fn Menu Menu.add_menu(self, ZString title) @inline => (Menu)c::r_menu_add_menu((c::Rid)self, (char*)title);

fn void Menu.set_title(self, ZString title) @inline => c::r_menu_set_title((c::Rid)self, (char*)title);

fn MenuItem Menu.add_item(self, ZString text) @inline => (MenuItem)c::r_menu_add_item((c::Rid)self, (char*)text);

fn Separator Menu.add_separator(self) @inline => (Separator)c::r_menu_add_separator((c::Rid)self);

<* A noninteractive caption row, skipped by keyboard navigation. *>
fn Id Menu.add_header(self, ZString text) @inline => (Id)c::r_menu_add_header((c::Rid)self, (char*)text);

<* Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars. *>
fn void Menu.set_title_color(self, float r, float g, float b, float a) @inline => c::r_menu_set_title_color((c::Rid)self, r, g, b, a);

<* Opens a menu as a popup at a position of the window (logical units). *>
fn void Menu.open(self, Id window, float x, float y) @inline => c::r_menu_open((c::Rid)self, (c::Rid)window, x, y);

// ---- Panel

typedef Panel = inline Widget;

<* Gap inserted between neighbouring children. *>
fn void Panel.set_spacing(self, float spacing) @inline => c::r_panel_set_spacing((c::Rid)self, spacing);

fn float Panel.get_spacing(self) @inline => c::r_panel_get_spacing((c::Rid)self);

// ---- UniformGrid

typedef UniformGrid = inline Widget;

<* A new UniformGrid (widget_create(WidgetType.UNIFORM_GRID)). *>
fn UniformGrid uniform_grid_create() @inline => (UniformGrid)c::r_widget_create(c::R_WIDGET_UNIFORM_GRID);

<*
 Places children automatically, left to right then top to bottom,
 in the given number of columns. 0 uses the grid cell of each slot (default).
*>
fn void UniformGrid.set_columns(self, CInt columns) @inline => c::r_uniform_grid_set_columns((c::Rid)self, columns);

fn void UniformGrid.set_min_cell_size(self, float width, float height) @inline => c::r_uniform_grid_set_min_cell_size((c::Rid)self, width, height);

// ---- Grid

typedef Grid = inline Widget;

<* A new Grid (widget_create(WidgetType.GRID)). *>
fn Grid grid_create() @inline => (Grid)c::r_widget_create(c::R_WIDGET_GRID);

<*
 Lets a column / row grow to take a share of the free space
 (Slate FillColumn / FillRow). 0 sizes it to its content (default).
*>
fn void Grid.set_column_fill(self, CInt column, float coefficient) @inline => c::r_grid_set_column_fill((c::Rid)self, column, coefficient);

fn void Grid.set_row_fill(self, CInt row, float coefficient) @inline => c::r_grid_set_row_fill((c::Rid)self, row, coefficient);

// ---- Border

typedef Border = inline Widget;

<* A new Border (widget_create(WidgetType.BORDER)). *>
fn Border border_create() @inline => (Border)c::r_widget_create(c::R_WIDGET_BORDER);

<* Space between the outline and the child. *>
fn void Border.set_padding(self, float left, float top, float right, float bottom) @inline => c::r_border_set_padding((c::Rid)self, left, top, right, bottom);

<* Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background. *>
fn void Border.set_background(self, float r, float g, float b, float a) @inline => c::r_border_set_background((c::Rid)self, r, g, b, a);

<* Outline width and color. Width 0 draws no outline (default). *>
fn void Border.set_outline(self, float width, float r, float g, float b, float a) @inline => c::r_border_set_outline((c::Rid)self, width, r, g, b, a);

fn void Border.set_corner_radius(self, float top_left, float top_right, float bottom_right, float bottom_left) @inline => c::r_border_set_corner_radius((c::Rid)self, top_left, top_right, bottom_right, bottom_left);

<* Soft drop shadow behind the border. Blur 0 disables it (default). *>
fn void Border.set_shadow(self, float blur, float offset_x, float offset_y) @inline => c::r_border_set_shadow((c::Rid)self, blur, offset_x, offset_y);

<*
 What the border is made of. R_MATERIAL_GLASS turns it into a
 panel of glass tinted by its background color (the alpha of the color
 is the strength of the tint): floating tool bars, side bars, cards.
*>
fn void Border.set_material(self, Material material) @inline => c::r_border_set_material((c::Rid)self, (c::RMaterial)material);

<*
 The background of a border becomes an effect (its Background,
 if any, is drawn under it; its child over it). R_INVALID_ID removes it.
 XML: Effect="aurora" or Effect="file.spv", EffectColor, EffectColor2,
 EffectParams="a,b,c,d", EffectAnimate, EffectBackdrop (for a file).
*>
fn void Border.set_effect(self, Id shader, ShaderLook* look) @inline => c::r_border_set_effect((c::Rid)self, (c::Rid)shader, (c::RShaderLook*)look);

fn Id Border.get_effect(self) @inline => (Id)c::r_border_get_effect((c::Rid)self);

// ---- SizeBox

typedef SizeBox = inline Widget;

<* A new SizeBox (widget_create(WidgetType.SIZE_BOX)). *>
fn SizeBox size_box_create() @inline => (SizeBox)c::r_widget_create(c::R_WIDGET_SIZE_BOX);

<*
 Keeps the child at a fixed width / height ratio, as large as fits.
 0 disables it (default). The fixed, minimum and maximum sizes are set
 with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
*>
fn void SizeBox.set_aspect_ratio(self, float ratio) @inline => c::r_size_box_set_aspect_ratio((c::Rid)self, ratio);

// ---- Spacer

typedef Spacer = inline Widget;

<* A new Spacer (widget_create(WidgetType.SPACER)). *>
fn Spacer spacer_create() @inline => (Spacer)c::r_widget_create(c::R_WIDGET_SPACER);

fn void Spacer.set_size(self, float width, float height) @inline => c::r_spacer_set_size((c::Rid)self, width, height);

// ---- ScrollBox

typedef ScrollBox = inline Widget;

<* A new ScrollBox (widget_create(WidgetType.SCROLL_BOX)). *>
fn ScrollBox scroll_box_create() @inline => (ScrollBox)c::r_widget_create(c::R_WIDGET_SCROLL_BOX);

<* Direction in which children are stacked and scrolled. Default: R_VERTICAL. *>
fn void ScrollBox.set_orientation(self, Orientation orientation) @inline => c::r_scroll_box_set_orientation((c::Rid)self, (c::ROrientation)orientation);

<* R_TRUE also scrolls across the stacking direction when the content is too large. *>
fn void ScrollBox.set_scroll_both(self, bool enabled) @inline => c::r_scroll_box_set_scroll_both((c::Rid)self, (CInt)enabled);

fn void ScrollBox.set_offset(self, float x, float y) @inline => c::r_scroll_box_set_offset((c::Rid)self, x, y);

fn void ScrollBox.get_offset(self, float* x, float* y) @inline => c::r_scroll_box_get_offset((c::Rid)self, x, y);

fn void ScrollBox.scroll_to_end(self) @inline => c::r_scroll_box_scroll_to_end((c::Rid)self);

// ---- Splitter

typedef Splitter = inline Widget;

<* A new Splitter (widget_create(WidgetType.SPLITTER)). *>
fn Splitter splitter_create() @inline => (Splitter)c::r_widget_create(c::R_WIDGET_SPLITTER);

<* R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them. *>
fn void Splitter.set_orientation(self, Orientation orientation) @inline => c::r_splitter_set_orientation((c::Rid)self, (c::ROrientation)orientation);

fn void Splitter.set_min_pane_size(self, float size) @inline => c::r_splitter_set_min_pane_size((c::Rid)self, size);

// ---- Switcher

typedef Switcher = inline Widget;

<* A new Switcher (widget_create(WidgetType.SWITCHER)). *>
fn Switcher switcher_create() @inline => (Switcher)c::r_widget_create(c::R_WIDGET_SWITCHER);

fn void Switcher.set_index(self, CInt index) @inline => c::r_switcher_set_index((c::Rid)self, index);

fn CInt Switcher.get_index(self) @inline => c::r_switcher_get_index((c::Rid)self);

// ---- TabView

typedef TabView = inline Widget;

<* A new TabView (widget_create(WidgetType.TAB_VIEW)). *>
fn TabView tab_view_create() @inline => (TabView)c::r_widget_create(c::R_WIDGET_TAB_VIEW);

<*
 Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
 Returns The index of the new tab, or -1.
*>
fn CInt TabView.add_tab(self, ZString title, Id content) @inline => c::r_tab_view_add_tab((c::Rid)self, (char*)title, (c::Rid)content);

fn void TabView.set_active(self, CInt index) @inline => c::r_tab_view_set_active((c::Rid)self, index);

fn CInt TabView.get_active(self) @inline => c::r_tab_view_get_active((c::Rid)self);

fn void TabView.set_changed_callback(self, TabChangedCallback callback, void* user_data) @inline => c::r_tab_view_set_changed_callback((c::Rid)self, (c::RTabChangedCallback)callback, user_data);

<*
 Documents mode: the major tabs of an application (the level,
 then one tab per open asset, as in Unreal): tabs on the left with an
 icon and a close button (a middle click closes too), shrinking when
 they do not fit, no slide between pages. XML: Documents="true".
*>
fn void TabView.set_documents(self, CInt documents) @inline => c::r_tab_view_set_documents((c::Rid)self, documents);

fn CInt TabView.get_tab_count(self) @inline => c::r_tab_view_get_tab_count((c::Rid)self);

<* The page of a tab, R_INVALID_ID if none. *>
fn Id TabView.get_tab(self, CInt index) @inline => (Id)c::r_tab_view_get_tab((c::Rid)self, index);

<* Index of the tab of a page, -1 if none. *>
fn CInt TabView.find_tab(self, Id content) @inline => c::r_tab_view_find_tab((c::Rid)self, (c::Rid)content);

fn void TabView.set_tab_title(self, Id content, ZString title) @inline => c::r_tab_view_set_tab_title((c::Rid)self, (c::Rid)content, (char*)title);

<* Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon. *>
fn void TabView.set_tab_icon(self, Id content, Id texture, float u0, float v0, float u1, float v1, bool tint) @inline => c::r_tab_view_set_tab_icon((c::Rid)self, (c::Rid)content, (c::Rid)texture, u0, v0, u1, v1, (CInt)tint);

<* R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default. *>
fn void TabView.set_tab_closable(self, Id content, bool closable) @inline => c::r_tab_view_set_tab_closable((c::Rid)self, (c::Rid)content, (CInt)closable);

<* Shows the tab of a page (the changed callback is called). *>
fn void TabView.show_tab(self, Id content) @inline => c::r_tab_view_show_tab((c::Rid)self, (c::Rid)content);

fn void TabView.set_close_callback(self, TabCloseCallback callback, void* user_data) @inline => c::r_tab_view_set_close_callback((c::Rid)self, (c::RTabCloseCallback)callback, user_data);

// ---- Expander

typedef Expander = inline Widget;

<* A new Expander (widget_create(WidgetType.EXPANDER)). *>
fn Expander expander_create() @inline => (Expander)c::r_widget_create(c::R_WIDGET_EXPANDER);

fn void Expander.set_title(self, ZString title) @inline => c::r_expander_set_title((c::Rid)self, (char*)title);

fn ZString Expander.get_title(self) @inline => (ZString)c::r_expander_get_title((c::Rid)self);

fn void Expander.set_expanded(self, bool expanded) @inline => c::r_expander_set_expanded((c::Rid)self, (CInt)expanded);

fn bool Expander.is_expanded(self) @inline => c::r_expander_is_expanded((c::Rid)self) != 0;

fn void Expander.set_changed_callback(self, ExpanderChangedCallback callback, void* user_data) @inline => c::r_expander_set_changed_callback((c::Rid)self, (c::RExpanderChangedCallback)callback, user_data);

// ---- TextEditor

typedef TextEditor = inline Widget;

fn TextEditor text_editor_create(ZString text) @inline => (TextEditor)c::r_text_editor_create((char*)text);

<* Replaces the whole text. The history of undo is cleared; the changed callback is not called. *>
fn void TextEditor.set_text(self, ZString text) @inline => c::r_text_editor_set_text((c::Rid)self, (char*)text);

<* Returns The whole text, lines separated by '\n'. Valid until the next call or the next edit. *>
fn ZString TextEditor.get_text(self) @inline => (ZString)c::r_text_editor_get_text((c::Rid)self);

<* Returns The number of bytes of Rtext_editor_get_text. *>
fn CInt TextEditor.get_length(self) @inline => c::r_text_editor_get_length((c::Rid)self);

fn CInt TextEditor.get_line_count(self) @inline => c::r_text_editor_get_line_count((c::Rid)self);

<* Returns One line, without its line break. Valid until the next edit. NULL when `line` is out of range. *>
fn ZString TextEditor.get_line(self, CInt line) @inline => (ZString)c::r_text_editor_get_line((c::Rid)self, line);

<*
 Types a text at the cursor, replacing the selection, as the user
 would (at every cursor when there are several): it can be undone and
 the changed callback is called.
*>
fn void TextEditor.insert_text(self, ZString text) @inline => c::r_text_editor_insert_text((c::Rid)self, (char*)text);

fn void TextEditor.set_cursor(self, CInt line, CInt column) @inline => c::r_text_editor_set_cursor((c::Rid)self, line, column);

fn void TextEditor.get_cursor(self, CInt* line, CInt* column) @inline => c::r_text_editor_get_cursor((c::Rid)self, line, column);

<* Selects from one position to another; the cursor is on the second. *>
fn void TextEditor.select(self, CInt from_line, CInt from_column, CInt to_line, CInt to_column) @inline => c::r_text_editor_select((c::Rid)self, from_line, from_column, to_line, to_column);

fn void TextEditor.select_all(self) @inline => c::r_text_editor_select_all((c::Rid)self);

<* Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected. *>
fn CInt TextEditor.get_selection(self, CInt* from_line, CInt* from_column, CInt* to_line, CInt* to_column) @inline => c::r_text_editor_get_selection((c::Rid)self, from_line, from_column, to_line, to_column);

<* Returns The selected text, "" when there is none. Valid until the next call or the next edit. *>
fn ZString TextEditor.get_selected_text(self) @inline => (ZString)c::r_text_editor_get_selected_text((c::Rid)self);

<* Scrolls so that a line is visible. *>
fn void TextEditor.scroll_to_line(self, CInt line) @inline => c::r_text_editor_scroll_to_line((c::Rid)self, line);

<*
 Adds a cursor (a caret) to the editor; the main cursor stays
 the main one. A cursor over another one, or at the place of another
 caret, becomes one with it. Rtext_editor_set_cursor,
 Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
*>
fn void TextEditor.add_cursor(self, CInt line, CInt column) @inline => c::r_text_editor_add_cursor((c::Rid)self, line, column);

<* Adds a cursor that selects from one position to another (its caret on the second). *>
fn void TextEditor.add_selection(self, CInt from_line, CInt from_column, CInt to_line, CInt to_column) @inline => c::r_text_editor_add_selection((c::Rid)self, from_line, from_column, to_line, to_column);

<* Returns The number of cursors, the main one included (1 at least). *>
fn CInt TextEditor.get_cursor_count(self) @inline => c::r_text_editor_get_cursor_count((c::Rid)self);

<*
 A cursor by its index, in the order of the text (0 for the
 first): its caret and the anchor of its selection (the same position
 when nothing is selected). Returns R_FALSE when `index` is out of range.
*>
fn CInt TextEditor.get_cursor_at(self, CInt index, CInt* line, CInt* column, CInt* anchor_line, CInt* anchor_column) @inline => c::r_text_editor_get_cursor_at((c::Rid)self, index, line, column, anchor_line, anchor_column);

<* Returns The index of the main cursor, in the order of Rtext_editor_get_cursor_at. *>
fn CInt TextEditor.get_main_cursor(self) @inline => c::r_text_editor_get_main_cursor((c::Rid)self);

<* Back to the main cursor alone, as Escape does. *>
fn void TextEditor.clear_cursors(self) @inline => c::r_text_editor_clear_cursors((c::Rid)self);

<*
 What Ctrl+D does: with nothing selected, selects the word at
 each caret; else adds a cursor on the next occurrence of the main
 selection (with its case, a whole word when it was selected so) that no
 cursor selects, going on from the start of the text. Returns R_FALSE
 when there is none.
*>
fn CInt TextEditor.add_next_occurrence(self) @inline => c::r_text_editor_add_next_occurrence((c::Rid)self);

<* What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number. *>
fn CInt TextEditor.select_all_occurrences(self) @inline => c::r_text_editor_select_all_occurrences((c::Rid)self);

<*
 Folds the region that starts at a line: the lines after it, up
 to the one before the bracket that closes it (or to the last one more
 indented), are hidden. When the line starts none, or it is folded
 already, the nearest region around the line is folded. Cursors in it
 go to the end of its first line. Returns R_FALSE when there is none.
 Line numbers stay those of the text. Folds follow the lines when text
 is added or removed elsewhere; editing a hidden line (or the line break
 of the first line) unfolds its region, and so does a match of the
 search or a cursor that goes into it.
*>
fn CInt TextEditor.fold(self, CInt line) @inline => c::r_text_editor_fold((c::Rid)self, line);

<* Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there. *>
fn CInt TextEditor.unfold(self, CInt line) @inline => c::r_text_editor_unfold((c::Rid)self, line);

<* Folds every region, those inside others too. *>
fn void TextEditor.fold_all(self) @inline => c::r_text_editor_fold_all((c::Rid)self);

fn void TextEditor.unfold_all(self) @inline => c::r_text_editor_unfold_all((c::Rid)self);

<* Returns R_TRUE when a folded region starts at this line. *>
fn bool TextEditor.is_folded(self, CInt line) @inline => c::r_text_editor_is_folded((c::Rid)self, line) != 0;

<* Returns R_TRUE when the line is hidden in a folded region. *>
fn bool TextEditor.is_line_hidden(self, CInt line) @inline => c::r_text_editor_is_line_hidden((c::Rid)self, line) != 0;

<* Returns The last line of the region that starts at a line (folded or not), -1 when it starts none. *>
fn CInt TextEditor.get_fold_end(self, CInt line) @inline => c::r_text_editor_get_fold_end((c::Rid)self, line);

<*
 R_FALSE unfolds everything and stops folding: no markers, and
 Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
 XML: Folding="false".
*>
fn void TextEditor.set_folding(self, bool enabled) @inline => c::r_text_editor_set_folding((c::Rid)self, (CInt)enabled);

fn CInt TextEditor.get_folding(self) @inline => c::r_text_editor_get_folding((c::Rid)self);

fn void TextEditor.undo(self) @inline => c::r_text_editor_undo((c::Rid)self);

fn void TextEditor.redo(self) @inline => c::r_text_editor_redo((c::Rid)self);

fn bool TextEditor.can_undo(self) @inline => c::r_text_editor_can_undo((c::Rid)self) != 0;

fn bool TextEditor.can_redo(self) @inline => c::r_text_editor_can_redo((c::Rid)self) != 0;

<* A read-only editor can still be scrolled, selected and copied. *>
fn void TextEditor.set_read_only(self, bool read_only) @inline => c::r_text_editor_set_read_only((c::Rid)self, (CInt)read_only);

<* Long lines continue on the next row instead of scrolling sideways. Off by default. *>
fn void TextEditor.set_word_wrap(self, bool enabled) @inline => c::r_text_editor_set_word_wrap((c::Rid)self, (CInt)enabled);

<* Shows the line numbers in a margin. Off by default. *>
fn void TextEditor.set_line_numbers(self, bool enabled) @inline => c::r_text_editor_set_line_numbers((c::Rid)self, (CInt)enabled);

<* Width of a tab, in spaces (4 by default). *>
fn void TextEditor.set_tab_size(self, CInt spaces) @inline => c::r_text_editor_set_tab_size((c::Rid)self, spaces);

<* R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default. *>
fn void TextEditor.set_tab_inserts_spaces(self, bool enabled) @inline => c::r_text_editor_set_tab_inserts_spaces((c::Rid)self, (CInt)enabled);

<* The same as Rtext_editor_set_language with "XML", "C" or NULL. *>
fn void TextEditor.set_syntax(self, Syntax syntax) @inline => c::r_text_editor_set_syntax((c::Rid)self, (c::RSyntax)syntax);

fn void TextEditor.set_font(self, Id font, float size) @inline => c::r_text_editor_set_font((c::Rid)self, (c::Rid)font, size);

<* Text shown, dimmed, while the editor is empty. *>
fn void TextEditor.set_placeholder(self, ZString text) @inline => c::r_text_editor_set_placeholder((c::Rid)self, (char*)text);

<*
 Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
 The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
 Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
 program, the top of the view stays and the zoom callback is not called.
 XML: Zoom="1.25".
*>
fn void TextEditor.set_zoom(self, float zoom) @inline => c::r_text_editor_set_zoom((c::Rid)self, zoom);

fn float TextEditor.get_zoom(self) @inline => c::r_text_editor_get_zoom((c::Rid)self);

<* R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false". *>
fn void TextEditor.set_zoomable(self, CInt zoomable) @inline => c::r_text_editor_set_zoomable((c::Rid)self, zoomable);

fn void TextEditor.set_zoom_callback(self, TextEditorZoomCallback callback, void* user_data) @inline => c::r_text_editor_set_zoom_callback((c::Rid)self, (c::RTextEditorZoomCallback)callback, user_data);

<*
 Gives the editor a language, by name ("C++", "Python"...), by
 another usual name ("cpp", "js") or by the extension of its files
 ("rs"). NULL or "" removes it. An editor with a language uses the
 fixed-width font unless it was given a font.
*>
fn void TextEditor.set_language(self, ZString name) @inline => c::r_text_editor_set_language((c::Rid)self, (char*)name);

<* Returns The name of the language of the editor, or "". *>
fn ZString TextEditor.get_language(self) @inline => (ZString)c::r_text_editor_get_language((c::Rid)self);

<*
 R_TRUE makes the editor an editor of Markdown (the "Markdown"
 language; Markdown="true" in XML): the text stays as it is written,
 and what it formats shows while typing, strong text in bold,
 emphasized text in italic, titles in bold, code, links and marks in
 their colors. A label with Rlabel_set_markdown shows the same text
 formatted. R_FALSE removes the language.
*>
fn void TextEditor.set_markdown(self, bool enabled) @inline => c::r_text_editor_set_markdown((c::Rid)self, (CInt)enabled);

fn CInt TextEditor.get_markdown(self) @inline => c::r_text_editor_get_markdown((c::Rid)self);

<*
 Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
 a right click on one offers corrections (see SPELL CHECKING in
 raven_controls.h). Only the lines shown are checked, again when they
 change. Off by default: it is meant for prose, not for code.
*>
fn void TextEditor.set_spell_check(self, bool enabled) @inline => c::r_text_editor_set_spell_check((c::Rid)self, (CInt)enabled);

fn CInt TextEditor.get_spell_check(self) @inline => c::r_text_editor_get_spell_check((c::Rid)self);

<* Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language). *>
fn void TextEditor.set_spell_language(self, ZString language) @inline => c::r_text_editor_set_spell_language((c::Rid)self, (char*)language);

<*
 What the language of the editor makes of the character at a
 position: the colors come from it. R_TOKEN_TEXT without a language.
*>
fn Token TextEditor.get_token(self, CInt line, CInt column) @inline => (Token)c::r_text_editor_get_token((c::Rid)self, line, column);

<* R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default. *>
fn void TextEditor.set_completion(self, bool enabled) @inline => c::r_text_editor_set_completion((c::Rid)self, (CInt)enabled);

<* Proposes words for what is before the cursor, as Ctrl+Space does. *>
fn void TextEditor.show_completions(self) @inline => c::r_text_editor_show_completions((c::Rid)self);

fn bool TextEditor.is_completing(self) @inline => c::r_text_editor_is_completing((c::Rid)self) != 0;

fn void TextEditor.set_completion_callback(self, CompletionCallback callback, void* user_data) @inline => c::r_text_editor_set_completion_callback((c::Rid)self, (c::RCompletionCallback)callback, user_data);

<*
 Adds a proposal. Only from a completion callback. Proposals that
 do not start with the prefix are left out; the others keep the order
 they were added in.
*>
fn void TextEditor.add_completion(self, ZString text, ZString detail) @inline => c::r_text_editor_add_completion((c::Rid)self, (char*)text, (char*)detail);

<*
 Adds a proposal that writes another text than the one it shows
 and is matched on: "Threshold", listed and filtered as such, that
 writes "Threshold(" when chosen. Only from a completion callback.
*>
fn void TextEditor.add_completion_insert(self, ZString text, ZString detail, ZString insert) @inline => c::r_text_editor_add_completion_insert((c::Rid)self, (char*)text, (char*)detail, (char*)insert);

<*
 R_FALSE leaves the words of the language and the names of the
 text out of the proposals: only the completion callback's are listed
 (a language server that knows better). On by default.
*>
fn void TextEditor.set_completion_words(self, bool enabled) @inline => c::r_text_editor_set_completion_words((c::Rid)self, (CInt)enabled);

<*
 R_FALSE stops the editor from closing brackets and quotes and
 from indenting after them. On by default; it only acts with a language.
*>
fn void TextEditor.set_auto_pairs(self, bool enabled) @inline => c::r_text_editor_set_auto_pairs((c::Rid)self, (CInt)enabled);

<*
 Underlines a part of a line and attaches a message to it, shown
 when the pointer rests there: an error of a compiler, a warning.
 Markers follow their line when text is added or removed above it, and
 go away when their own line is edited.
*>
fn void TextEditor.add_marker(self, CInt line, CInt from_column, CInt to_column, MarkerKind kind, ZString message) @inline => c::r_text_editor_add_marker((c::Rid)self, line, from_column, to_column, (c::RMarkerKind)kind, (char*)message);

fn void TextEditor.clear_markers(self) @inline => c::r_text_editor_clear_markers((c::Rid)self);

fn CInt TextEditor.get_marker_count(self) @inline => c::r_text_editor_get_marker_count((c::Rid)self);

fn void TextEditor.set_hover_callback(self, TextEditorHoverCallback callback, void* user_data) @inline => c::r_text_editor_set_hover_callback((c::Rid)self, (c::RTextEditorHoverCallback)callback, user_data);

<*
 Sets what is searched for, with RSearchFlags, and shows every
 match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
 R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
 break finds nothing. NULL or "" clears the search. The selection does
 not move; Rtext_editor_find_next goes to a match.
*>
fn void TextEditor.set_search(self, ZString query, SearchFlags flags) @inline => c::r_text_editor_set_search((c::Rid)self, (char*)query, (c::Ruint)flags);

<* Returns The text searched for, "" when there is none. *>
fn ZString TextEditor.get_search(self) @inline => (ZString)c::r_text_editor_get_search((c::Rid)self);

<* Returns The RSearchFlags of the search. *>
fn SearchFlags TextEditor.get_search_flags(self) @inline => (SearchFlags)c::r_text_editor_get_search_flags((c::Rid)self);

<* Returns What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing. *>
fn ZString TextEditor.get_search_error(self) @inline => (ZString)c::r_text_editor_get_search_error((c::Rid)self);

<*
 Selects the next match after the selection (or the cursor),
 going on from the start of the text after its end, and scrolls to it.
 Returns R_FALSE when the text has no match.
*>
fn CInt TextEditor.find_next(self) @inline => c::r_text_editor_find_next((c::Rid)self);

<* The same, toward the start: the match before the selection, from the end of the text after its start. *>
fn CInt TextEditor.find_previous(self) @inline => c::r_text_editor_find_previous((c::Rid)self);

<* Returns The number of matches in the whole text. Counted once per change of the text or of the search. *>
fn CInt TextEditor.get_match_count(self) @inline => c::r_text_editor_get_match_count((c::Rid)self);

<* Returns The index of the selected match (0 for the first in the text), -1 when the selection is not a match. *>
fn CInt TextEditor.get_match_index(self) @inline => c::r_text_editor_get_match_index((c::Rid)self);

<*
 Where a match is: its line and the columns of its first byte and
 of the byte after it. Returns R_FALSE when `index` is out of range.
*>
fn CInt TextEditor.get_match(self, CInt index, CInt* line, CInt* from_column, CInt* to_column) @inline => c::r_text_editor_get_match((c::Rid)self, index, line, from_column, to_column);

<* Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range. *>
fn CInt TextEditor.select_match(self, CInt index) @inline => c::r_text_editor_select_match((c::Rid)self, index);

<*
 Replaces the selected match by `replacement` (where $1 is a
 group of a regular expression: R_SEARCH_REGEX), as one step of the
 history, then selects the next match. When the selection is not a
 match, only selects the next one (the user sees what will be replaced).
 Returns R_TRUE when something was replaced. As with
 Rtext_editor_insert_text, the changed callback is called.
*>
fn CInt TextEditor.replace(self, ZString replacement) @inline => c::r_text_editor_replace((c::Rid)self, (char*)replacement);

<*
 Replaces every match by `replacement`, as a single step of the
 history (one undo puts them all back). Returns the number of matches
 replaced.
*>
fn CInt TextEditor.replace_all(self, ZString replacement) @inline => c::r_text_editor_replace_all((c::Rid)self, (char*)replacement);

<*
 Opens the find bar of the editor (Ctrl+F), with the row to
 replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
 Text selected on one line becomes the text searched for.
 Its texts are English unless the locale has the keys Raven.Find,
 Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
 ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
 Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
 Raven.FindToggleReplace.
*>
fn void TextEditor.show_find(self, CInt replace) @inline => c::r_text_editor_show_find((c::Rid)self, replace);

<* Closes the find bar; the matches are no longer shown, F3 still goes to the next one. *>
fn void TextEditor.hide_find(self) @inline => c::r_text_editor_hide_find((c::Rid)self);

fn bool TextEditor.is_find_shown(self) @inline => c::r_text_editor_is_find_shown((c::Rid)self) != 0;

<*
 R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
 Cmd+G), which then go to the shortcuts of the window: for an
 application with its own search, built on Rtext_editor_set_search. On
 by default. XML: FindBar="false".
*>
fn void TextEditor.set_find_bar(self, bool enabled) @inline => c::r_text_editor_set_find_bar((c::Rid)self, (CInt)enabled);

fn void TextEditor.set_changed_callback(self, TextEditorChangedCallback callback, void* user_data) @inline => c::r_text_editor_set_changed_callback((c::Rid)self, (c::RTextEditorChangedCallback)callback, user_data);

// ---- HeaderBar

typedef HeaderBar = inline Widget;

fn HeaderBar header_bar_create(ZString title) @inline => (HeaderBar)c::r_header_bar_create((char*)title);

fn void HeaderBar.set_title(self, ZString title) @inline => c::r_header_bar_set_title((c::Rid)self, (char*)title);

fn void HeaderBar.set_buttons(self, HeaderButtons buttons) @inline => c::r_header_bar_set_buttons((c::Rid)self, (c::Ruint)buttons);

fn void HeaderBar.set_button_side(self, HAlign side) @inline => c::r_header_bar_set_button_side((c::Rid)self, (c::RHAlign)side);

fn void HeaderBar.set_title_align(self, HAlign align) @inline => c::r_header_bar_set_title_align((c::Rid)self, (c::RHAlign)align);

<*
 R_TRUE: the title sits in a dark tab hanging from the top edge of
 the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
*>
fn void HeaderBar.set_title_notch(self, CInt notch) @inline => c::r_header_bar_set_title_notch((c::Rid)self, notch);

<*
 R_FALSE removes the background of the bar: for a header that
 floats above the content (in an Overlay) or sits inside a glass panel.
*>
fn void HeaderBar.set_background(self, bool enabled) @inline => c::r_header_bar_set_background((c::Rid)self, (CInt)enabled);

// ---- DockArea

typedef DockArea = inline Widget;

fn DockArea dock_area_create() @inline => (DockArea)c::r_dock_area_create();

<* Adds a panel. The dock area takes ownership of the widget. *>
fn void DockArea.add_panel(self, Id panel, ZString title, DockSide side, Id relative, float size) @inline => c::r_dock_area_add_panel((c::Rid)self, (c::Rid)panel, (char*)title, (c::RDockSide)side, (c::Rid)relative, size);

<* Moves a panel of the area somewhere else in it. *>
fn void DockArea.move_panel(self, Id panel, DockSide side, Id relative, float size) @inline => c::r_dock_area_move_panel((c::Rid)self, (c::Rid)panel, (c::RDockSide)side, (c::Rid)relative, size);

<* Removes a panel and deletes it. *>
fn void DockArea.close_panel(self, Id panel) @inline => c::r_dock_area_close_panel((c::Rid)self, (c::Rid)panel);

fn void DockArea.set_panel_title(self, Id panel, ZString title) @inline => c::r_dock_area_set_panel_title((c::Rid)self, (c::Rid)panel, (char*)title);

<* Icon drawn before the title of the tab of a panel (and on the chip while it is dragged). *>
fn void DockArea.set_panel_icon(self, Id panel, Id texture, float u0, float v0, float u1, float v1, bool tint) @inline => c::r_dock_area_set_panel_icon((c::Rid)self, (c::Rid)panel, (c::Rid)texture, u0, v0, u1, v1, (CInt)tint);

<* R_FALSE removes the close button of the tab of a panel. Panels can be closed by default. *>
fn void DockArea.set_panel_closable(self, Id panel, bool closable) @inline => c::r_dock_area_set_panel_closable((c::Rid)self, (c::Rid)panel, (CInt)closable);

<*
 Takes a panel out of the arrangement without deleting it (a
 window of an application closed from its menu). Its tab disappears
 and its neighbours take its place; the area remembers where it was.
*>
fn void DockArea.hide_panel(self, Id panel) @inline => c::r_dock_area_hide_panel((c::Rid)self, (c::Rid)panel);

<* Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden). *>
fn void DockArea.open_panel(self, Id panel) @inline => c::r_dock_area_open_panel((c::Rid)self, (c::Rid)panel);

<* Returns R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab. *>
fn bool DockArea.is_panel_open(self, Id panel) @inline => c::r_dock_area_is_panel_open((c::Rid)self, (c::Rid)panel) != 0;

<*
 R_TRUE: the close button of a tab hides its panel
 (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
 The close callback is asked first either way.
*>
fn void DockArea.set_close_hides(self, CInt hides) @inline => c::r_dock_area_set_close_hides((c::Rid)self, hides);

<* Brings the tab of a panel to the front. *>
fn void DockArea.show_panel(self, Id panel) @inline => c::r_dock_area_show_panel((c::Rid)self, (c::Rid)panel);

<* Returns R_TRUE when the panel is the one shown in its group of tabs. *>
fn bool DockArea.is_panel_shown(self, Id panel) @inline => c::r_dock_area_is_panel_shown((c::Rid)self, (c::Rid)panel) != 0;

<* R_FALSE stops the user from moving the panels (the borders can still be dragged). *>
fn void DockArea.set_movable(self, CInt movable) @inline => c::r_dock_area_set_movable((c::Rid)self, movable);

<*
 Describes how the panels are arranged, as a short text to keep
 in a settings file. Panels are named by their widget name
 (Rwidget_set_name): unnamed panels are not part of the description.
 Returns A string valid until the next call.
*>
fn ZString DockArea.save_layout(self) @inline => (ZString)c::r_dock_area_save_layout((c::Rid)self);

<*
 Arranges the panels as a saved description says. Panels of the
 area that the description does not name keep a place; names it has
 that match no panel are ignored in legacy descriptions. Versioned
 descriptions with floating cards reject unknown or duplicate names.
 Returns R_FALSE when the text is not a layout (nothing is changed).
*>
fn void? DockArea.load_layout(self, ZString layout)
{
	if (!c::r_dock_area_load_layout((c::Rid)self, (char*)layout)) return last_fault()~;
}

fn void DockArea.set_close_callback(self, DockCloseCallback callback, void* user_data) @inline => c::r_dock_area_set_close_callback((c::Rid)self, (c::RDockCloseCallback)callback, user_data);

<*
 Tearing: a tab dragged out of the area takes its panel to a
 window of its own (a floating area of the same family), and a tab
 dragged from such a window over the area docks it back where it is
 dropped. A double click on the tab of a floating window, or closing
 that window, puts its panels back where they were. Dragging the only
 tab of a floating window moves the window. R_TRUE by default; XML:
 Tearable="false". The functions of this area that take a panel also
 work on its panels that are in floating windows.
*>
fn void DockArea.set_tearable(self, CInt tearable) @inline => c::r_dock_area_set_tearable((c::Rid)self, tearable);

fn bool DockArea.is_tearable(self) @inline => c::r_dock_area_is_tearable((c::Rid)self) != 0;

<* Default for future floats/tears; existing floating panels keep their mode. *>
fn void DockArea.set_float_mode(self, DockFloatMode mode) @inline => c::r_dock_area_set_float_mode((c::Rid)self, (c::RDockFloatMode)mode);

<*
 How the windows of torn-off panels are made (native windows,
 R_DOCK_FLOAT_WINDOW; in-window cards are not windows).
*>
fn void DockArea.set_float_window(self, WindowFlags flags, DockFloatWindowCallback callback, void* user_data) @inline => c::r_dock_area_set_float_window((c::Rid)self, (c::Ruint)flags, (c::RDockFloatWindowCallback)callback, user_data);

<* Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y. Returns its containing window. *>
fn Id DockArea.float_panel(self, Id panel, CInt x, CInt y) @inline => (Id)c::r_dock_area_float_panel((c::Rid)self, (c::Rid)panel, x, y);

<* A floating panel goes back where it was in the area. *>
fn void DockArea.dock_panel(self, Id panel) @inline => c::r_dock_area_dock_panel((c::Rid)self, (c::Rid)panel);

<* The window a floating panel is in, R_INVALID_ID when it is docked in the area. *>
fn Window DockArea.get_panel_window(self, Id panel) @inline => (Window)c::r_dock_area_get_panel_window((c::Rid)self, (c::Rid)panel);

fn void DockArea.set_changed_callback(self, DockChangedCallback callback, void* user_data) @inline => c::r_dock_area_set_changed_callback((c::Rid)self, (c::RDockChangedCallback)callback, user_data);

// ---- Island

typedef Island = inline Widget;

fn Island island_create() @inline => (Island)c::r_island_create();

<* Unfolds or folds the island. The changed callback is not called. *>
fn void Island.set_expanded(self, bool expanded) @inline => c::r_island_set_expanded((c::Rid)self, (CInt)expanded);

fn bool Island.is_expanded(self) @inline => c::r_island_is_expanded((c::Rid)self) != 0;

<*
 Unfolds the island, and folds it back by itself after a while:
 to tell something to the user. It stays open while the pointer is on it.
*>
fn void Island.expand_for(self, double seconds) @inline => c::r_island_expand_for((c::Rid)self, seconds);

<* R_TRUE (default): the island unfolds under the pointer and folds back when it leaves. *>
fn void Island.set_expand_on_hover(self, bool enabled) @inline => c::r_island_set_expand_on_hover((c::Rid)self, (CInt)enabled);

<* R_TRUE (default): a click on the island unfolds or folds it. *>
fn void Island.set_expand_on_click(self, bool enabled) @inline => c::r_island_set_expand_on_click((c::Rid)self, (CInt)enabled);

<*
 R_TRUE gives the island square upper corners: a notch that hangs
 from the edge it touches, instead of a capsule that floats under it.
*>
fn void Island.set_attached(self, CInt attached) @inline => c::r_island_set_attached((c::Rid)self, attached);

<*
 R_TRUE: on a screen with a camera housing at its top (the notch
 of a MacBook), the island of a window (Rwindow_set_island) lives in the
 housing itself, in a window of its own anchored to the screen: it stays
 there when the window is moved, and takes the mouse and the keyboard as
 usual. Folded, it is the housing grown into two ears: the first Spacer
 of its folded content becomes the room of the camera (what is before
 it shows on the left, what is after on the right). Unfolded, its
 content starts under the camera.

 It is in the housing while its window is the last one of the
 application the user worked in, is shown, and is on that screen; it
 goes back into its window otherwise, and on the window systems and
 screens without a housing (where nothing changes). XML: Notch="true".
*>
fn void Island.set_notch(self, bool enabled) @inline => c::r_island_set_notch((c::Rid)self, (CInt)enabled);

fn CInt Island.get_notch(self) @inline => c::r_island_get_notch((c::Rid)self);

<* R_TRUE while the island is in the camera housing of the screen. *>
fn bool Island.is_in_notch(self) @inline => c::r_island_is_in_notch((c::Rid)self) != 0;

fn void Island.set_changed_callback(self, IslandChangedCallback callback, void* user_data) @inline => c::r_island_set_changed_callback((c::Rid)self, (c::RIslandChangedCallback)callback, user_data);

// ---- FileBrowser

typedef FileBrowser = inline Widget;

fn FileBrowser file_browser_create() @inline => (FileBrowser)c::r_file_browser_create();

fn void FileBrowser.set_mode(self, FileBrowserMode mode) @inline => c::r_file_browser_set_mode((c::Rid)self, (c::RFileBrowserMode)mode);

<* Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read. *>
fn void? FileBrowser.set_directory(self, ZString path)
{
	if (!c::r_file_browser_set_directory((c::Rid)self, (char*)path)) return last_fault()~;
}

fn ZString FileBrowser.get_directory(self) @inline => (ZString)c::r_file_browser_get_directory((c::Rid)self);

<* Reads the folder again. *>
fn void FileBrowser.refresh(self) @inline => c::r_file_browser_refresh((c::Rid)self);

<* Kinds of files the user chooses from; the first one is active. The strings are copied. *>
fn void FileBrowser.set_filters(self, FileFilter* filters, CInt count) @inline => c::r_file_browser_set_filters((c::Rid)self, (c::RFileFilter*)filters, count);

fn void FileBrowser.set_show_hidden(self, CInt show) @inline => c::r_file_browser_set_show_hidden((c::Rid)self, show);

<* R_TRUE lets several files be selected (Ctrl and Shift with a click). *>
fn void FileBrowser.set_multiple(self, bool multiple) @inline => c::r_file_browser_set_multiple((c::Rid)self, (CInt)multiple);

<*
 R_FALSE hides the name field, the filter list and the buttons:
 what remains is an explorer to put in a side panel. Shown by default.
*>
fn void FileBrowser.set_controls_visible(self, bool visible) @inline => c::r_file_browser_set_controls_visible((c::Rid)self, (CInt)visible);

<* R_FALSE hides the list of places on the left. *>
fn void FileBrowser.set_places_visible(self, bool visible) @inline => c::r_file_browser_set_places_visible((c::Rid)self, (CInt)visible);

<* Name typed in the name field (save mode). *>
fn void FileBrowser.set_file_name(self, ZString name) @inline => c::r_file_browser_set_file_name((c::Rid)self, (char*)name);

<* Added to a name typed without extension, in save mode. *>
fn void FileBrowser.set_default_extension(self, ZString extension) @inline => c::r_file_browser_set_default_extension((c::Rid)self, (char*)extension);

<* Paths of the selected entries. The strings are valid until the selection or the folder changes. *>
fn CInt FileBrowser.get_selection_count(self) @inline => c::r_file_browser_get_selection_count((c::Rid)self);

fn ZString FileBrowser.get_selection(self, CInt index) @inline => (ZString)c::r_file_browser_get_selection((c::Rid)self, index);

<* Selects an entry of the folder by its name. *>
fn void FileBrowser.select(self, ZString name) @inline => c::r_file_browser_select((c::Rid)self, (char*)name);

fn void FileBrowser.set_accepted_callback(self, FileBrowserCallback callback, void* user_data) @inline => c::r_file_browser_set_accepted_callback((c::Rid)self, (c::RFileBrowserCallback)callback, user_data);

<* Called by the Cancel button. *>
fn void FileBrowser.set_cancelled_callback(self, FileBrowserCallback callback, void* user_data) @inline => c::r_file_browser_set_cancelled_callback((c::Rid)self, (c::RFileBrowserCallback)callback, user_data);

<* Called when the selection changes; `path` is the entry under the cursor, or NULL. *>
fn void FileBrowser.set_selection_changed_callback(self, FileBrowserCallback callback, void* user_data) @inline => c::r_file_browser_set_selection_changed_callback((c::Rid)self, (c::RFileBrowserCallback)callback, user_data);

// ---- Viewport

typedef Viewport = inline Widget;

<* A new Viewport (widget_create(WidgetType.VIEWPORT)). *>
fn Viewport viewport_create() @inline => (Viewport)c::r_widget_create(c::R_WIDGET_VIEWPORT);

<* Shows a texture. R_INVALID_ID shows nothing. *>
fn void Viewport.set_texture(self, Id texture) @inline => c::r_viewport_set_texture((c::Rid)self, (c::Rid)texture);

<* How the texture is fitted in the widget. Default: R_STRETCH_FILL. *>
fn void Viewport.set_stretch(self, Stretch stretch) @inline => c::r_viewport_set_stretch((c::Rid)self, (c::RStretch)stretch);

<* R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up). *>
fn void Viewport.set_flip_y(self, CInt flip) @inline => c::r_viewport_set_flip_y((c::Rid)self, flip);

fn void Viewport.set_draw_callback(self, ViewportDrawCallback callback, void* user_data) @inline => c::r_viewport_set_draw_callback((c::Rid)self, (c::RViewportDrawCallback)callback, user_data);

<*
 Creates (or destroys) the native child window of the viewport.
 The viewport must already be in a window.
 Returns R_TRUE on success.
*>
fn void? Viewport.set_native(self, bool enabled)
{
	if (!c::r_viewport_set_native((c::Rid)self, (CInt)enabled)) return last_fault()~;
}

<* Fills `native` with the handles of the child window. *>
fn CInt Viewport.get_native_handle(self, NativeWindow* native) @inline => c::r_viewport_get_native_handle((c::Rid)self, (c::RNativeWindow*)native);

<* Size of the viewport in pixels after the last layout. *>
fn void Viewport.get_pixel_size(self, CInt* width, CInt* height) @inline => c::r_viewport_get_pixel_size((c::Rid)self, width, height);

fn void Viewport.set_resize_callback(self, ViewportResizeCallback callback, void* user_data) @inline => c::r_viewport_set_resize_callback((c::Rid)self, (c::RViewportResizeCallback)callback, user_data);

<*
 R_TRUE redraws the window every frame while the viewport is
 visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
*>
fn void Viewport.set_realtime(self, CInt realtime) @inline => c::r_viewport_set_realtime((c::Rid)self, realtime);

// ---- Custom

typedef Custom = inline Widget;

<* A new Custom (widget_create(WidgetType.CUSTOM)). *>
fn Custom custom_create() @inline => (Custom)c::r_widget_create(c::R_WIDGET_CUSTOM);

fn void Custom.set_paint_callback(self, PaintCallback callback, void* user_data) @inline => c::r_custom_set_paint_callback((c::Rid)self, (c::RPaintCallback)callback, user_data);

<* Reports the desired size of the widget. Without it the widget asks for 0 x 0. *>
fn void Custom.set_measure_callback(self, MeasureCallback callback, void* user_data) @inline => c::r_custom_set_measure_callback((c::Rid)self, (c::RMeasureCallback)callback, user_data);

// ---- MenuBar

typedef MenuBar = inline Widget;

<* A new MenuBar (widget_create(WidgetType.MENU_BAR)). *>
fn MenuBar menu_bar_create() @inline => (MenuBar)c::r_widget_create(c::R_WIDGET_MENU_BAR);

<*
 The menu bar of the system. On macOS, the first MenuBar of a
 window is shown in the bar at the top of the screen while the window is
 the active one, after the menu of the application (About, Hide, Quit);
 it then takes no room in the window. Its shortcuts are those of the
 system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
 drawn in the window. On by default; R_FALSE keeps it in the window
 everywhere. In XML: <MenuBar Native="false">.
*>
fn void MenuBar.set_native(self, bool native) @inline => c::r_menu_bar_set_native((c::Rid)self, (CInt)native);

<* Returns R_TRUE while the menu bar is shown by the system instead of the window. *>
fn bool MenuBar.is_native(self) @inline => c::r_menu_bar_is_native((c::Rid)self) != 0;

<* A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars. *>
fn Id MenuBar.add_divider(self) @inline => (Id)c::r_menu_bar_add_divider((c::Rid)self);

// ---- BackgroundBlur

typedef BackgroundBlur = inline Widget;

<*
 Creates a panel that shows what is behind it out of focus,
 with one child over it. In XML:

   <BackgroundBlur Style="Frosted" Radius="24" CornerRadius="18" Padding="16">
       <Label>Over a blurred view of the window</Label>
   </BackgroundBlur>

 It works in any theme and with any material: it is not the glass of
 the glass themes (which bends and reflects), but the looks of
 RBlurStyle. Unlike the opacity of a widget, it does not let what is
 behind show sharp.
*>
fn BackgroundBlur background_blur_create() @inline => (BackgroundBlur)c::r_background_blur_create();

fn void BackgroundBlur.set_style(self, BlurStyle style) @inline => c::r_background_blur_set_style((c::Rid)self, (c::RBlurStyle)style);

fn BlurStyle BackgroundBlur.get_style(self) @inline => (BlurStyle)c::r_background_blur_get_style((c::Rid)self);

<*
 How far what is behind goes out of focus, in logical units:
 4 softens, 20 hides the details, 60 leaves only colors. A negative
 value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
*>
fn void BackgroundBlur.set_radius(self, float radius) @inline => c::r_background_blur_set_radius((c::Rid)self, radius);

fn float BackgroundBlur.get_radius(self) @inline => c::r_background_blur_get_radius((c::Rid)self);

<*
 Color laid over the blur; its alpha is how much of it. Without
 one, R_BLUR_PLAIN has none and the other styles take theirs from the
 theme (R_COLOR_PANEL).
*>
fn void BackgroundBlur.set_tint(self, float r, float g, float b, float a) @inline => c::r_background_blur_set_tint((c::Rid)self, r, g, b, a);

<* Removes the tint given with Rbackground_blur_set_tint. *>
fn void BackgroundBlur.clear_tint(self) @inline => c::r_background_blur_clear_tint((c::Rid)self);

<* Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style. *>
fn void BackgroundBlur.set_saturation(self, float saturation) @inline => c::r_background_blur_set_saturation((c::Rid)self, saturation);

<* Fine grain over the blur, 0 = none .. 1. Negative = the one of the style. *>
fn void BackgroundBlur.set_grain(self, float grain) @inline => c::r_background_blur_set_grain((c::Rid)self, grain);

fn void BackgroundBlur.set_corner_radius(self, float top_left, float top_right, float bottom_right, float bottom_left) @inline => c::r_background_blur_set_corner_radius((c::Rid)self, top_left, top_right, bottom_right, bottom_left);

<* Space between the edge and the child. *>
fn void BackgroundBlur.set_padding(self, float left, float top, float right, float bottom) @inline => c::r_background_blur_set_padding((c::Rid)self, left, top, right, bottom);

<* Soft shadow under the panel; blur 0 = none (default). *>
fn void BackgroundBlur.set_shadow(self, float shadow_blur) @inline => c::r_background_blur_set_shadow((c::Rid)self, shadow_blur);

// ---- ColorPicker

typedef ColorPicker = inline Widget;

fn ColorPicker color_picker_create() @inline => (ColorPicker)c::r_color_picker_create();

<* Sets the color (0..1 each). The callback is not called. *>
fn void ColorPicker.set_color(self, float r, float g, float b, float a) @inline => c::r_color_picker_set_color((c::Rid)self, r, g, b, a);

fn void ColorPicker.get_color(self, float* r, float* g, float* b, float* a) @inline => c::r_color_picker_get_color((c::Rid)self, r, g, b, a);

<*
 The same color as hue (0..360), saturation and value (0..1).
 The picker remembers the hue of a gray and the saturation of black,
 which red, green and blue cannot tell.
*>
fn void ColorPicker.set_hsv(self, float hue, float saturation, float value) @inline => c::r_color_picker_set_hsv((c::Rid)self, hue, saturation, value);

fn void ColorPicker.get_hsv(self, float* hue, float* saturation, float* value) @inline => c::r_color_picker_get_hsv((c::Rid)self, hue, saturation, value);

<*
 Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
 '#' may be left out) or one of the color names of the XML attributes.
 A code without opacity leaves the opacity as it is.
 Returns R_FALSE when the text is not a color (the color is unchanged).
*>
fn void? ColorPicker.set_hex(self, ZString text)
{
	if (!c::r_color_picker_set_hex((c::Rid)self, (char*)text)) return last_fault()~;
}

<* Returns "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes. *>
fn ZString ColorPicker.get_hex(self) @inline => (ZString)c::r_color_picker_get_hex((c::Rid)self);

<* R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque. *>
fn void ColorPicker.set_alpha_enabled(self, bool enabled) @inline => c::r_color_picker_set_alpha_enabled((c::Rid)self, (CInt)enabled);

<*
 The color shown next to the current one, to compare with what
 was there before: clicking it comes back to it. Rcolor_picker_set_color
 does not change it; a popup picker takes it when it opens.
*>
fn void ColorPicker.set_previous_color(self, float r, float g, float b, float a) @inline => c::r_color_picker_set_previous_color((c::Rid)self, r, g, b, a);

<* Adds a color to the row of swatches: one click takes it. *>
fn void ColorPicker.add_swatch(self, float r, float g, float b, float a) @inline => c::r_color_picker_add_swatch((c::Rid)self, r, g, b, a);

fn void ColorPicker.clear_swatches(self) @inline => c::r_color_picker_clear_swatches((c::Rid)self);

fn CInt ColorPicker.get_swatch_count(self) @inline => c::r_color_picker_get_swatch_count((c::Rid)self);

<* R_TRUE turns the widget into a swatch that opens the picker in a popup. *>
fn void ColorPicker.set_popup(self, CInt popup) @inline => c::r_color_picker_set_popup((c::Rid)self, popup);

<* R_TRUE hides the code and the numbers: only the square, the strips and the swatches. *>
fn void ColorPicker.set_compact(self, CInt compact) @inline => c::r_color_picker_set_compact((c::Rid)self, compact);

fn void ColorPicker.set_changed_callback(self, ColorChangedCallback callback, void* user_data) @inline => c::r_color_picker_set_changed_callback((c::Rid)self, (c::RColorChangedCallback)callback, user_data);

// ---- Timeline

typedef Timeline = inline Widget;

fn Timeline timeline_create() @inline => (Timeline)c::r_timeline_create();

<* Length of the sequence. The view and the playhead stay within 0 .. duration. *>
fn void Timeline.set_duration(self, double seconds) @inline => c::r_timeline_set_duration((c::Rid)self, seconds);

fn double Timeline.get_duration(self) @inline => c::r_timeline_get_duration((c::Rid)self);

<* Moves the playhead. The time callback is not called. *>
fn void Timeline.set_time(self, double seconds) @inline => c::r_timeline_set_time((c::Rid)self, seconds);

fn double Timeline.get_time(self) @inline => c::r_timeline_get_time((c::Rid)self);

<*
 Frames per second. With a frame rate the ruler counts in
 frames ("2:12" is second 2, frame 12) and everything snaps to frames;
 0 (default) counts in seconds and snaps to the marks of the ruler.
*>
fn void Timeline.set_frame_rate(self, double frames_per_second) @inline => c::r_timeline_set_frame_rate((c::Rid)self, frames_per_second);

fn double Timeline.get_frame_rate(self) @inline => c::r_timeline_get_frame_rate((c::Rid)self);

<* R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move). *>
fn void Timeline.set_snapping(self, bool enabled) @inline => c::r_timeline_set_snapping((c::Rid)self, (CInt)enabled);

<* The part of the sequence that is shown. Zooming is showing less. *>
fn void Timeline.set_view(self, double start, double end) @inline => c::r_timeline_set_view((c::Rid)self, start, end);

fn void Timeline.get_view(self, double* start, double* end) @inline => c::r_timeline_get_view((c::Rid)self, start, end);

<*
 Makes the playhead run by itself, at the speed of the clock,
 calling the time callback at each frame; at the end it stops, or
 starts again with Rtimeline_set_loop.
*>
fn void Timeline.set_playing(self, CInt playing) @inline => c::r_timeline_set_playing((c::Rid)self, playing);

fn bool Timeline.is_playing(self) @inline => c::r_timeline_is_playing((c::Rid)self) != 0;

fn void Timeline.set_loop(self, CInt loop) @inline => c::r_timeline_set_loop((c::Rid)self, loop);

<* Width of the column of the names of the tracks. 0 (default): fits the longest name. *>
fn void Timeline.set_header_width(self, float width) @inline => c::r_timeline_set_header_width((c::Rid)self, width);

<* Returns The width of the column of the names, as laid out now. *>
fn float Timeline.get_header_width(self) @inline => c::r_timeline_get_header_width((c::Rid)self);

<* Height of the ruler of time (and of the markers' flags band). 0 (default): automatic. *>
fn void Timeline.set_ruler_height(self, float height) @inline => c::r_timeline_set_ruler_height((c::Rid)self, height);

fn float Timeline.get_ruler_height(self) @inline => c::r_timeline_get_ruler_height((c::Rid)self);

<* Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic. *>
fn void Timeline.set_default_track_height(self, float height) @inline => c::r_timeline_set_default_track_height((c::Rid)self, height);

fn float Timeline.get_default_track_height(self) @inline => c::r_timeline_get_default_track_height((c::Rid)self);

<* Returns The track, or 0. Tracks are shown in the order they were added. *>
fn CInt Timeline.add_track(self, ZString name) @inline => c::r_timeline_add_track((c::Rid)self, (char*)name);

<* Removes a track and everything on it. *>
fn void Timeline.remove_track(self, CInt track) @inline => c::r_timeline_remove_track((c::Rid)self, track);

fn CInt Timeline.get_track_count(self) @inline => c::r_timeline_get_track_count((c::Rid)self);

<* Returns The index-th track from the top, or 0. *>
fn CInt Timeline.get_track(self, CInt index) @inline => c::r_timeline_get_track((c::Rid)self, index);

fn void Timeline.set_track_name(self, CInt track, ZString name) @inline => c::r_timeline_set_track_name((c::Rid)self, track, (char*)name);

fn ZString Timeline.get_track_name(self, CInt track) @inline => (ZString)c::r_timeline_get_track_name((c::Rid)self, track);

<* Color of the clips and keys of the track that have none of their own. *>
fn void Timeline.set_track_color(self, CInt track, float r, float g, float b) @inline => c::r_timeline_set_track_color((c::Rid)self, track, r, g, b);

<* Height of the track in logical units; 0 = the default. *>
fn void Timeline.set_track_height(self, CInt track, float height) @inline => c::r_timeline_set_track_height((c::Rid)self, track, height);

<* A locked track shows its items but does not let the user change them. *>
fn void Timeline.set_track_locked(self, CInt track, CInt locked) @inline => c::r_timeline_set_track_locked((c::Rid)self, track, locked);

<* A muted track is drawn dimmed; what muting means is up to the application. *>
fn void Timeline.set_track_muted(self, CInt track, CInt muted) @inline => c::r_timeline_set_track_muted((c::Rid)self, track, muted);

<*
 A property of the look of a track: "ClipStyle" (Solid,
 Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
 "KeySize", "ClipRadius", "Background" (its lane), or a part and a
 property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
 the one of the timeline.
 Returns R_FALSE when the name or the value is not one.
*>
fn void? Timeline.set_track_style(self, CInt track, ZString property, ZString value)
{
	if (!c::r_timeline_set_track_style((c::Rid)self, track, (char*)property, (char*)value)) return last_fault()~;
}

fn bool Timeline.is_track_muted(self, CInt track) @inline => c::r_timeline_is_track_muted((c::Rid)self, track) != 0;

<* Returns The clip, or 0 when the track does not exist. *>
fn CInt Timeline.add_clip(self, CInt track, double start, double length, ZString label) @inline => c::r_timeline_add_clip((c::Rid)self, track, start, length, (char*)label);

<* Returns The key, or 0. *>
fn CInt Timeline.add_key(self, CInt track, double time) @inline => c::r_timeline_add_key((c::Rid)self, track, time);

<* A named moment of the whole sequence, shown on the ruler and across the tracks. *>
fn CInt Timeline.add_marker(self, double time, ZString label) @inline => c::r_timeline_add_marker((c::Rid)self, time, (char*)label);

fn void Timeline.remove_item(self, CInt item) @inline => c::r_timeline_remove_item((c::Rid)self, item);

<* Removes every track, clip, key and marker. *>
fn void Timeline.clear(self) @inline => c::r_timeline_clear((c::Rid)self);

fn TimelineItem Timeline.get_item_type(self, CInt item) @inline => (TimelineItem)c::r_timeline_get_item_type((c::Rid)self, item);

<* Returns The track of a clip or of a key; 0 for a marker. *>
fn CInt Timeline.get_item_track(self, CInt item) @inline => c::r_timeline_get_item_track((c::Rid)self, item);

fn double Timeline.get_item_start(self, CInt item) @inline => c::r_timeline_get_item_start((c::Rid)self, item);

<* Returns The length of a clip; 0 for a key or a marker. *>
fn double Timeline.get_item_length(self, CInt item) @inline => c::r_timeline_get_item_length((c::Rid)self, item);

<* Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep). *>
fn void Timeline.set_item(self, CInt item, CInt track, double start, double length) @inline => c::r_timeline_set_item((c::Rid)self, item, track, start, length);

fn void Timeline.set_item_label(self, CInt item, ZString label) @inline => c::r_timeline_set_item_label((c::Rid)self, item, (char*)label);

fn ZString Timeline.get_item_label(self, CInt item) @inline => (ZString)c::r_timeline_get_item_label((c::Rid)self, item);

fn void Timeline.set_item_color(self, CInt item, float r, float g, float b) @inline => c::r_timeline_set_item_color((c::Rid)self, item, r, g, b);

<*
 A property of the look of one clip, key or marker: "Style"
 (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
 property of its part ("Background", "BorderColor", "Glow",
 "CornerRadius", "Foreground" for its label...).
*>
fn CInt Timeline.set_item_style(self, CInt item, ZString property, ZString value) @inline => c::r_timeline_set_item_style((c::Rid)self, item, (char*)property, (char*)value);

<* The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML). *>
fn void Timeline.set_preset(self, VisualPreset preset) @inline => c::r_timeline_set_preset((c::Rid)self, (c::RVisualPreset)preset);

fn VisualPreset Timeline.get_preset(self) @inline => (VisualPreset)c::r_timeline_get_preset((c::Rid)self);

fn CInt Timeline.get_item_count(self) @inline => c::r_timeline_get_item_count((c::Rid)self);

<* Returns The index-th item, in the order they were added, or 0. *>
fn CInt Timeline.get_item(self, CInt index) @inline => c::r_timeline_get_item((c::Rid)self, index);

<* Selects an item, alone or (add) with the ones already selected. *>
fn void Timeline.select(self, CInt item, CInt add) @inline => c::r_timeline_select((c::Rid)self, item, add);

fn void Timeline.clear_selection(self) @inline => c::r_timeline_clear_selection((c::Rid)self);

fn bool Timeline.is_selected(self, CInt item) @inline => c::r_timeline_is_selected((c::Rid)self, item) != 0;

fn CInt Timeline.get_selection_count(self) @inline => c::r_timeline_get_selection_count((c::Rid)self);

fn CInt Timeline.get_selected(self, CInt index) @inline => c::r_timeline_get_selected((c::Rid)self, index);

fn void Timeline.set_time_callback(self, TimelineTimeCallback callback, void* user_data) @inline => c::r_timeline_set_time_callback((c::Rid)self, (c::RTimelineTimeCallback)callback, user_data);

<*
 Called for each item the user moved, stretched or retimed, as
 it happens. The action of the widget (OnChanged in XML) fires once
 per gesture, when the button is released.
*>
fn void Timeline.set_changed_callback(self, TimelineItemCallback callback, void* user_data) @inline => c::r_timeline_set_changed_callback((c::Rid)self, (c::RTimelineItemCallback)callback, user_data);

<* Called when the selection changed; `item` is the item just clicked, or 0. *>
fn void Timeline.set_selection_callback(self, TimelineItemCallback callback, void* user_data) @inline => c::r_timeline_set_selection_callback((c::Rid)self, (c::RTimelineItemCallback)callback, user_data);

<* Called when an item is double-clicked. *>
fn void Timeline.set_activated_callback(self, TimelineItemCallback callback, void* user_data) @inline => c::r_timeline_set_activated_callback((c::Rid)self, (c::RTimelineItemCallback)callback, user_data);

<*
 Called when the user deletes an item (the Delete key), before
 it is removed: its values can still be read. Without this callback the
 Delete key does nothing: the application decides what can be deleted.
*>
fn void Timeline.set_removed_callback(self, TimelineItemCallback callback, void* user_data) @inline => c::r_timeline_set_removed_callback((c::Rid)self, (c::RTimelineItemCallback)callback, user_data);

// ---- NodeGraph

typedef NodeGraph = inline Widget;

fn NodeGraph node_graph_create() @inline => (NodeGraph)c::r_node_graph_create();

fn CInt NodeGraph.add_node(self, ZString title, float x, float y) @inline => c::r_node_graph_add_node((c::Rid)self, (char*)title, x, y);

<* Removes a node, its pins, their links, and the widget it holds. *>
fn void NodeGraph.remove_node(self, CInt node) @inline => c::r_node_graph_remove_node((c::Rid)self, node);

fn void NodeGraph.clear(self) @inline => c::r_node_graph_clear((c::Rid)self);

fn CInt NodeGraph.get_node_count(self) @inline => c::r_node_graph_get_node_count((c::Rid)self);

fn CInt NodeGraph.get_node(self, CInt index) @inline => c::r_node_graph_get_node((c::Rid)self, index);

fn void NodeGraph.set_node_title(self, CInt node, ZString title) @inline => c::r_node_graph_set_node_title((c::Rid)self, node, (char*)title);

fn ZString NodeGraph.get_node_title(self, CInt node) @inline => (ZString)c::r_node_graph_get_node_title((c::Rid)self, node);

fn void NodeGraph.set_node_position(self, CInt node, float x, float y) @inline => c::r_node_graph_set_node_position((c::Rid)self, node, x, y);

fn void NodeGraph.get_node_position(self, CInt node, float* x, float* y) @inline => c::r_node_graph_get_node_position((c::Rid)self, node, x, y);

<* Size of a node on the canvas: Raven works it out from its title, its pins and its content. *>
fn void NodeGraph.get_node_size(self, CInt node, float* width, float* height) @inline => c::r_node_graph_get_node_size((c::Rid)self, node, width, height);

<* Color of the header of the node; without one it takes the accent color of the theme. *>
fn void NodeGraph.set_node_color(self, CInt node, float r, float g, float b) @inline => c::r_node_graph_set_node_color((c::Rid)self, node, r, g, b);

<*
 A property of the look of one node: "HeaderStyle" (Solid,
 Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
 "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
 "Icon" (an image file shown before its title), or a part and a property
 ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
 one of the graph.
 Returns R_FALSE when the name or the value is not one.
*>
fn void? NodeGraph.set_node_style(self, CInt node, ZString property, ZString value)
{
	if (!c::r_node_graph_set_node_style((c::Rid)self, node, (char*)property, (char*)value)) return last_fault()~;
}

<*
 Puts a widget inside the node, under its pins: the graph owns
 it from now on. R_INVALID_ID removes (and deletes) the one it had.
*>
fn void NodeGraph.set_node_content(self, CInt node, Id widget) @inline => c::r_node_graph_set_node_content((c::Rid)self, node, (c::Rid)widget);

fn Widget NodeGraph.get_node_content(self, CInt node) @inline => (Widget)c::r_node_graph_get_node_content((c::Rid)self, node);

<*
 Name of the node, the `Name` of its XML element: what
 <Link From="name.pin"> and Rnode_graph_find_node look for. Not shown.
*>
fn void NodeGraph.set_node_name(self, CInt node, ZString name) @inline => c::r_node_graph_set_node_name((c::Rid)self, node, (char*)name);

fn ZString NodeGraph.get_node_name(self, CInt node) @inline => (ZString)c::r_node_graph_get_node_name((c::Rid)self, node);

<* Returns The node of that name, or 0. *>
fn CInt NodeGraph.find_node(self, ZString name) @inline => c::r_node_graph_find_node((c::Rid)self, (char*)name);

<* Value the application attaches to a node. *>
fn void NodeGraph.set_node_user_data(self, CInt node, void* user_data) @inline => c::r_node_graph_set_node_user_data((c::Rid)self, node, user_data);

fn void* NodeGraph.get_node_user_data(self, CInt node) @inline => c::r_node_graph_get_node_user_data((c::Rid)self, node);

fn CInt NodeGraph.add_input(self, CInt node, ZString label, ZString type) @inline => c::r_node_graph_add_input((c::Rid)self, node, (char*)label, (char*)type);

fn CInt NodeGraph.add_output(self, CInt node, ZString label, ZString type) @inline => c::r_node_graph_add_output((c::Rid)self, node, (char*)label, (char*)type);

fn void NodeGraph.remove_pin(self, CInt pin) @inline => c::r_node_graph_remove_pin((c::Rid)self, pin);

fn CInt NodeGraph.get_pin_node(self, CInt pin) @inline => c::r_node_graph_get_pin_node((c::Rid)self, pin);

fn bool NodeGraph.is_pin_output(self, CInt pin) @inline => c::r_node_graph_is_pin_output((c::Rid)self, pin) != 0;

fn ZString NodeGraph.get_pin_label(self, CInt pin) @inline => (ZString)c::r_node_graph_get_pin_label((c::Rid)self, pin);

fn ZString NodeGraph.get_pin_type(self, CInt pin) @inline => (ZString)c::r_node_graph_get_pin_type((c::Rid)self, pin);

<* Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label. *>
fn void NodeGraph.set_pin_name(self, CInt pin, ZString name) @inline => c::r_node_graph_set_pin_name((c::Rid)self, pin, (char*)name);

<* Returns The pin of a node with that name (or label), or 0. *>
fn CInt NodeGraph.find_pin(self, CInt node, ZString name) @inline => c::r_node_graph_find_pin((c::Rid)self, node, (char*)name);

<* Where a pin is on the canvas (the middle of its dot). *>
fn void NodeGraph.get_pin_position(self, CInt pin, float* x, float* y) @inline => c::r_node_graph_get_pin_position((c::Rid)self, pin, x, y);

<* Returns The index-th input (or output) of a node, or 0. *>
fn CInt NodeGraph.get_input(self, CInt node, CInt index) @inline => c::r_node_graph_get_input((c::Rid)self, node, index);

fn CInt NodeGraph.get_output(self, CInt node, CInt index) @inline => c::r_node_graph_get_output((c::Rid)self, node, index);

<* Color of the pins of a type and of the links between them. *>
fn void NodeGraph.set_type_color(self, ZString type, float r, float g, float b) @inline => c::r_node_graph_set_type_color((c::Rid)self, (char*)type, r, g, b);

<*
 A property of the pins of a type and of their links: "Shape"
 (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
 "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
*>
fn CInt NodeGraph.set_type_style(self, ZString type, ZString property, ZString value) @inline => c::r_node_graph_set_type_style((c::Rid)self, (char*)type, (char*)property, (char*)value);

<* The same for one pin ("Shape", "Size", "Glow", "Color"). *>
fn CInt NodeGraph.set_pin_style(self, CInt pin, ZString property, ZString value) @inline => c::r_node_graph_set_pin_style((c::Rid)self, pin, (char*)property, (char*)value);

<*
 Links an output to an input, as the user does by dragging.
 The connect callback is not asked.
 Returns The link; 0 when the pins cannot be linked (two inputs, the
 same node, different types).
*>
fn CInt NodeGraph.connect(self, CInt output_pin, CInt input_pin) @inline => c::r_node_graph_connect((c::Rid)self, output_pin, input_pin);

fn void NodeGraph.disconnect(self, CInt link) @inline => c::r_node_graph_disconnect((c::Rid)self, link);

fn CInt NodeGraph.get_link_count(self) @inline => c::r_node_graph_get_link_count((c::Rid)self);

fn CInt NodeGraph.get_link(self, CInt index) @inline => c::r_node_graph_get_link((c::Rid)self, index);

fn CInt NodeGraph.get_link_output(self, CInt link) @inline => c::r_node_graph_get_link_output((c::Rid)self, link);

fn CInt NodeGraph.get_link_input(self, CInt link) @inline => c::r_node_graph_get_link_input((c::Rid)self, link);

<* Returns The link that arrives at an input pin, or 0. *>
fn CInt NodeGraph.get_input_link(self, CInt input_pin) @inline => c::r_node_graph_get_input_link((c::Rid)self, input_pin);

<*
 Adds a group: a titled frame behind the nodes, to say what a part
 of the graph is for. Dragged by its title, it takes along the nodes and
 the groups that are whole inside it; its corner resizes it. x, y: its
 top-left corner on the canvas. Returns its number (never that of a
 node), or 0.
*>
fn CInt NodeGraph.add_group(self, ZString title, float x, float y, float width, float height) @inline => c::r_node_graph_add_group((c::Rid)self, (char*)title, x, y, width, height);

<* Removes a group; what it holds stays. *>
fn void NodeGraph.remove_group(self, CInt group) @inline => c::r_node_graph_remove_group((c::Rid)self, group);

fn CInt NodeGraph.get_group_count(self) @inline => c::r_node_graph_get_group_count((c::Rid)self);

fn CInt NodeGraph.get_group(self, CInt index) @inline => c::r_node_graph_get_group((c::Rid)self, index);

fn void NodeGraph.set_group_title(self, CInt group, ZString title) @inline => c::r_node_graph_set_group_title((c::Rid)self, group, (char*)title);

fn ZString NodeGraph.get_group_title(self, CInt group) @inline => (ZString)c::r_node_graph_get_group_title((c::Rid)self, group);

<* Moves or resizes a group alone: the nodes stay where they are. *>
fn void NodeGraph.set_group_rect(self, CInt group, float x, float y, float width, float height) @inline => c::r_node_graph_set_group_rect((c::Rid)self, group, x, y, width, height);

fn void NodeGraph.get_group_rect(self, CInt group, float* x, float* y, float* width, float* height) @inline => c::r_node_graph_get_group_rect((c::Rid)self, group, x, y, width, height);

<* Color of the frame and of its title; a negative component restores the color of the look. *>
fn void NodeGraph.set_group_color(self, CInt group, float r, float g, float b) @inline => c::r_node_graph_set_group_color((c::Rid)self, group, r, g, b);

fn bool NodeGraph.is_group_selected(self, CInt group) @inline => c::r_node_graph_is_group_selected((c::Rid)self, group) != 0;

<* The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group). *>
fn CInt NodeGraph.get_group_at(self, float x, float y) @inline => c::r_node_graph_get_group_at((c::Rid)self, x, y);

<* What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit). *>
fn void NodeGraph.set_view(self, float center_x, float center_y, float zoom) @inline => c::r_node_graph_set_view((c::Rid)self, center_x, center_y, zoom);

fn void NodeGraph.get_view(self, float* center_x, float* center_y, float* zoom) @inline => c::r_node_graph_get_view((c::Rid)self, center_x, center_y, zoom);

<* Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now. *>
fn void NodeGraph.to_canvas(self, float x, float y, float* canvas_x, float* canvas_y) @inline => c::r_node_graph_to_canvas((c::Rid)self, x, y, canvas_x, canvas_y);

fn void NodeGraph.from_canvas(self, float canvas_x, float canvas_y, float* x, float* y) @inline => c::r_node_graph_from_canvas((c::Rid)self, canvas_x, canvas_y, x, y);

<* Moves and zooms so that every node shows. *>
fn void NodeGraph.frame_all(self) @inline => c::r_node_graph_frame_all((c::Rid)self);

<* R_FALSE hides the grid of dots (shown by default). *>
fn void NodeGraph.set_grid_visible(self, bool visible) @inline => c::r_node_graph_set_grid_visible((c::Rid)self, (CInt)visible);

<*
 R_TRUE shows the whole graph, small, in the bottom right corner
 (Minimap="true" in XML; hidden by default): its nodes in their colors,
 and a frame around what the widget shows. A press there brings the
 view, a drag moves it. A graph too small for it does not show it.
*>
fn void NodeGraph.set_minimap(self, bool visible) @inline => c::r_node_graph_set_minimap((c::Rid)self, (CInt)visible);

fn CInt NodeGraph.get_minimap(self) @inline => c::r_node_graph_get_minimap((c::Rid)self);

<*
 The pulses of light that run along the links, from output to
 input. By default they run while the pointer is over the graph, and
 the window rests the rest of the time. R_TRUE makes them run all the
 time (the window then draws without pause); R_FALSE stops them.
*>
fn void NodeGraph.set_flow_visible(self, bool visible) @inline => c::r_node_graph_set_flow_visible((c::Rid)self, (CInt)visible);

<* R_TRUE: the user can look but not move, link or delete. *>
fn void NodeGraph.set_read_only(self, bool read_only) @inline => c::r_node_graph_set_read_only((c::Rid)self, (CInt)read_only);

<* The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML). *>
fn void NodeGraph.set_preset(self, VisualPreset preset) @inline => c::r_node_graph_set_preset((c::Rid)self, (c::RVisualPreset)preset);

fn VisualPreset NodeGraph.get_preset(self) @inline => (VisualPreset)c::r_node_graph_get_preset((c::Rid)self);

fn void NodeGraph.select_node(self, CInt node, CInt add) @inline => c::r_node_graph_select_node((c::Rid)self, node, add);

fn void NodeGraph.clear_selection(self) @inline => c::r_node_graph_clear_selection((c::Rid)self);

fn bool NodeGraph.is_node_selected(self, CInt node) @inline => c::r_node_graph_is_node_selected((c::Rid)self, node) != 0;

fn CInt NodeGraph.get_selection_count(self) @inline => c::r_node_graph_get_selection_count((c::Rid)self);

fn CInt NodeGraph.get_selected_node(self, CInt index) @inline => c::r_node_graph_get_selected_node((c::Rid)self, index);

fn void NodeGraph.set_connect_callback(self, NodeGraphConnectCallback callback, void* user_data) @inline => c::r_node_graph_set_connect_callback((c::Rid)self, (c::RNodeGraphConnectCallback)callback, user_data);

<* Called after the user made a link, and before a link the user removed goes (its pins can still be read). *>
fn void NodeGraph.set_linked_callback(self, NodeGraphItemCallback callback, void* user_data) @inline => c::r_node_graph_set_linked_callback((c::Rid)self, (c::RNodeGraphItemCallback)callback, user_data);

fn void NodeGraph.set_unlinked_callback(self, NodeGraphItemCallback callback, void* user_data) @inline => c::r_node_graph_set_unlinked_callback((c::Rid)self, (c::RNodeGraphItemCallback)callback, user_data);

<* Called for each node the user moved, when the button is released. *>
fn void NodeGraph.set_moved_callback(self, NodeGraphItemCallback callback, void* user_data) @inline => c::r_node_graph_set_moved_callback((c::Rid)self, (c::RNodeGraphItemCallback)callback, user_data);

<* Called when the selection changed; `item` is the node just clicked, or 0. *>
fn void NodeGraph.set_selection_callback(self, NodeGraphItemCallback callback, void* user_data) @inline => c::r_node_graph_set_selection_callback((c::Rid)self, (c::RNodeGraphItemCallback)callback, user_data);

<*
 Called when the user deletes a node (the Delete key), before
 it is removed. Without this callback the Delete key only removes
 links: the application decides whether nodes can be deleted.
*>
fn void NodeGraph.set_removed_callback(self, NodeGraphItemCallback callback, void* user_data) @inline => c::r_node_graph_set_removed_callback((c::Rid)self, (c::RNodeGraphItemCallback)callback, user_data);

<* Called for each group the user moved or resized, when the button is released; the nodes that moved with it are told as usual. *>
fn void NodeGraph.set_group_changed_callback(self, NodeGraphItemCallback callback, void* user_data) @inline => c::r_node_graph_set_group_changed_callback((c::Rid)self, (c::RNodeGraphItemCallback)callback, user_data);

<*
 Called when the user deletes a selected group (the Delete key),
 before it is removed. Without this callback the Delete key leaves the
 groups.
*>
fn void NodeGraph.set_group_removed_callback(self, NodeGraphItemCallback callback, void* user_data) @inline => c::r_node_graph_set_group_removed_callback((c::Rid)self, (c::RNodeGraphItemCallback)callback, user_data);

<* Called when the user double-clicks a node (to open what it stands for). *>
fn void NodeGraph.set_activated_callback(self, NodeGraphItemCallback callback, void* user_data) @inline => c::r_node_graph_set_activated_callback((c::Rid)self, (c::RNodeGraphItemCallback)callback, user_data);

fn void NodeGraph.set_context_callback(self, NodeGraphContextCallback callback, void* user_data) @inline => c::r_node_graph_set_context_callback((c::Rid)self, (c::RNodeGraphContextCallback)callback, user_data);

<*
 Double click on the empty canvas (`item` 0): the application acts
 there (a search to add a node...). Without this callback it frames all nodes.
*>
fn void NodeGraph.set_canvas_activated_callback(self, NodeGraphPointCallback callback, void* user_data) @inline => c::r_node_graph_set_canvas_activated_callback((c::Rid)self, (c::RNodeGraphPointCallback)callback, user_data);

<*
 A wire the user pulled from a pin was released on nothing: `item` is
 that pin, x, y where it was dropped (to offer a node to connect it to). The
 wire draws back as usual.
*>
fn void NodeGraph.set_wire_dropped_callback(self, NodeGraphPointCallback callback, void* user_data) @inline => c::r_node_graph_set_wire_dropped_callback((c::Rid)self, (c::RNodeGraphPointCallback)callback, user_data);

<*
 A pin was clicked, not dragged (`item` is the pin, x, y on the canvas):
 the application may link in two clicks (Rnode_graph_set_pin_emphasis shows where
 the second may go). With this callback such a click neither detaches the wire
 of an input nor counts as a wire dropped on nothing.
*>
fn void NodeGraph.set_pin_clicked_callback(self, NodeGraphPointCallback callback, void* user_data) @inline => c::r_node_graph_set_pin_clicked_callback((c::Rid)self, (c::RNodeGraphPointCallback)callback, user_data);

<* The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0. *>
fn CInt NodeGraph.get_node_at(self, float x, float y) @inline => c::r_node_graph_get_node_at((c::Rid)self, x, y);

<* The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin). *>
fn CInt NodeGraph.get_pin_at(self, float x, float y) @inline => c::r_node_graph_get_pin_at((c::Rid)self, x, y);

<* The link under a point of the widget, or 0 (hidden links are never under it). *>
fn CInt NodeGraph.get_link_at(self, float x, float y) @inline => c::r_node_graph_get_link_at((c::Rid)self, x, y);

<*
 R_TRUE: this input keeps every link made to it (a state that several
 transitions enter) instead of one. Pulling a wire from it starts a new one.
*>
fn void NodeGraph.set_pin_multiple(self, CInt pin, bool multiple) @inline => c::r_node_graph_set_pin_multiple((c::Rid)self, pin, (CInt)multiple);

<* R_TRUE: the node is running (live debug) : a soft ring breathes around it. *>
fn void NodeGraph.set_node_active(self, CInt node, bool active) @inline => c::r_node_graph_set_node_active((c::Rid)self, node, (CInt)active);

<* Color of that ring (the success color of the theme by default). *>
fn void NodeGraph.set_node_active_color(self, CInt node, float r, float g, float b) @inline => c::r_node_graph_set_node_active_color((c::Rid)self, node, r, g, b);

<* R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph). *>
fn void NodeGraph.set_node_deletable(self, CInt node, bool deletable) @inline => c::r_node_graph_set_node_deletable((c::Rid)self, node, (CInt)deletable);

<* Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph). *>
fn void NodeGraph.set_node_shown(self, CInt node) @inline => c::r_node_graph_set_node_shown((c::Rid)self, node);

<* The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output. *>
fn void NodeGraph.set_link_shown(self, CInt link) @inline => c::r_node_graph_set_link_shown((c::Rid)self, link);

<* An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it. *>
fn void NodeGraph.set_node_icon(self, CInt node, Id texture) @inline => c::r_node_graph_set_node_icon((c::Rid)self, node, (c::Rid)texture);

<* A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it. *>
fn void NodeGraph.set_node_badge(self, CInt node, ZString text) @inline => c::r_node_graph_set_node_badge((c::Rid)self, node, (char*)text);

<*
 A short text in a chip of the pin's color outside the node, beside the pin
 (left of an input, right of an output): the name of what goes out or comes in
 there, as a net label of a schematic. NULL or "" removes it.
*>
fn void NodeGraph.set_pin_tag(self, CInt pin, ZString text) @inline => c::r_node_graph_set_pin_tag((c::Rid)self, pin, (char*)text);

<*
 R_TRUE: the link stays (its pins are linked, the application keeps
 it) but is not drawn and not picked: its two ends are shown otherwise (pin
 tags naming it, as the labels of a schematic stand for a wire).
*>
fn void NodeGraph.set_link_hidden(self, CInt link, CInt hidden) @inline => c::r_node_graph_set_link_hidden((c::Rid)self, link, hidden);

<*
 How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
 to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
*>
fn void NodeGraph.set_pin_emphasis(self, CInt pin, CInt emphasis) @inline => c::r_node_graph_set_pin_emphasis((c::Rid)self, pin, emphasis);

<* The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin. *>
fn CInt NodeGraph.get_tag_at(self, float x, float y) @inline => c::r_node_graph_get_tag_at((c::Rid)self, x, y);

<*
 R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
 thicker edge) — every tag of one net lit while the pointer is on one of them.
*>
fn void NodeGraph.set_pin_tag_lit(self, CInt pin, CInt lit) @inline => c::r_node_graph_set_pin_tag_lit((c::Rid)self, pin, lit);

<*
 Pin labels wider than `width` (logical units) are cut short with an
 ellipsis and the nodes are laid out with them so (compact ports); 0, the
 default, shows every label whole.
*>
fn void NodeGraph.set_pin_label_width(self, float width) @inline => c::r_node_graph_set_pin_label_width((c::Rid)self, width);

fn float NodeGraph.get_pin_label_width(self) @inline => c::r_node_graph_get_pin_label_width((c::Rid)self);

<* Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color. *>
fn void NodeGraph.set_node_badge_color(self, CInt node, float r, float g, float b) @inline => c::r_node_graph_set_node_badge_color((c::Rid)self, node, r, g, b);

// ---- TileView

typedef TileView = inline Widget;

<* A new TileView (widget_create(WidgetType.TILE_VIEW)). *>
fn TileView tile_view_create() @inline => (TileView)c::r_widget_create(c::R_WIDGET_TILE_VIEW);

<* Gives the tiles: `count` of them, described by `callback`. The selection is cleared. *>
fn void TileView.set_items(self, CInt count, TileItemCallback callback, void* user_data) @inline => c::r_tile_view_set_items((c::Rid)self, count, (c::RTileItemCallback)callback, user_data);

<* Draws the tiles again (their description changed, not their number). *>
fn void TileView.refresh(self) @inline => c::r_tile_view_refresh((c::Rid)self);

fn CInt TileView.get_count(self) @inline => c::r_tile_view_get_count((c::Rid)self);

<* Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64. *>
fn void TileView.set_tile_size(self, float width, float height, float icon_size) @inline => c::r_tile_view_set_tile_size((c::Rid)self, width, height, icon_size);

fn void TileView.set_empty_text(self, ZString text) @inline => c::r_tile_view_set_empty_text((c::Rid)self, (char*)text);

<*
 Layout="Rows": width of the box the icon is drawn in (its height is the
 icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
*>
fn void TileView.set_icon_width(self, float width) @inline => c::r_tile_view_set_icon_width((c::Rid)self, width);

<* `count` sections, described by `callback`, all unfolded. Rtile_view_set_items removes them: give them after the tiles. *>
fn void TileView.set_sections(self, CInt count, TileSectionCallback callback, void* user_data) @inline => c::r_tile_view_set_sections((c::Rid)self, count, (c::RTileSectionCallback)callback, user_data);

fn CInt TileView.get_section_count(self) @inline => c::r_tile_view_get_section_count((c::Rid)self);

<* The section of a tile, or -1 (before the first section). *>
fn CInt TileView.get_section_of(self, CInt index) @inline => c::r_tile_view_get_section_of((c::Rid)self, index);

<* Folds or unfolds a section (the toggled callback is not called). *>
fn void TileView.set_section_folded(self, CInt section, CInt folded) @inline => c::r_tile_view_set_section_folded((c::Rid)self, section, folded);

fn bool TileView.is_section_folded(self, CInt section) @inline => c::r_tile_view_is_section_folded((c::Rid)self, section) != 0;

<* The section whose header is at a point relative to the widget, or -1. *>
fn CInt TileView.get_section_at(self, float local_x, float local_y) @inline => c::r_tile_view_get_section_at((c::Rid)self, local_x, local_y);

<* Called when the user folds or unfolds a section (`index`: the section). *>
fn void TileView.set_section_toggled_callback(self, TileEventCallback callback, void* user_data) @inline => c::r_tile_view_set_section_toggled_callback((c::Rid)self, (c::RTileEventCallback)callback, user_data);

fn void TileView.set_selected(self, CInt index, bool selected) @inline => c::r_tile_view_set_selected((c::Rid)self, index, (CInt)selected);

fn bool TileView.is_selected(self, CInt index) @inline => c::r_tile_view_is_selected((c::Rid)self, index) != 0;

fn void TileView.clear_selection(self) @inline => c::r_tile_view_clear_selection((c::Rid)self);

fn void TileView.select_only(self, CInt index) @inline => c::r_tile_view_select_only((c::Rid)self, index);

<* The tile clicked last, or -1. *>
fn CInt TileView.get_current(self) @inline => c::r_tile_view_get_current((c::Rid)self);

fn CInt TileView.get_selection_count(self) @inline => c::r_tile_view_get_selection_count((c::Rid)self);

<* Index of the nth selected tile, in order. *>
fn CInt TileView.get_selection(self, CInt nth) @inline => c::r_tile_view_get_selection((c::Rid)self, nth);

fn void TileView.scroll_to(self, CInt index) @inline => c::r_tile_view_scroll_to((c::Rid)self, index);

<* Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1. *>
fn CInt TileView.get_item_at(self, float local_x, float local_y) @inline => c::r_tile_view_get_item_at((c::Rid)self, local_x, local_y);

<* Highlights the tile a drop would go to; -1 removes it. *>
fn void TileView.set_drop_highlight(self, CInt index) @inline => c::r_tile_view_set_drop_highlight((c::Rid)self, index);

<*
 Tiles can be dragged: the selected tiles are given to Rdrag_begin
 with this type and, as data, their indices separated by spaces.
*>
fn void TileView.set_drag_type(self, ZString type) @inline => c::r_tile_view_set_drag_type((c::Rid)self, (char*)type);

fn void TileView.set_drag_data_callback(self, TileDragDataCallback callback, void* user_data) @inline => c::r_tile_view_set_drag_data_callback((c::Rid)self, (c::RTileDragDataCallback)callback, user_data);

<*
 Tiles can be dragged out of the window, to other applications:
 when the user starts dragging the selected tiles (`index` is the one
 under the pointer), the callback gives their data by calling
 Rdrag_begin_external (the pictures, the files they stand for...), and
 Rdrag_set_image. With a drag type too (Rtile_view_set_drag_type), the
 drag first goes to the drop targets of the window and only leaves it
 with the pointer. NULL: the tiles stay in the application (default).
*>
fn void TileView.set_drag_out_callback(self, TileEventCallback callback, void* user_data) @inline => c::r_tile_view_set_drag_out_callback((c::Rid)self, (c::RTileEventCallback)callback, user_data);

fn void TileView.set_selection_changed_callback(self, TileEventCallback callback, void* user_data) @inline => c::r_tile_view_set_selection_changed_callback((c::Rid)self, (c::RTileEventCallback)callback, user_data);

fn void TileView.set_activated_callback(self, TileEventCallback callback, void* user_data) @inline => c::r_tile_view_set_activated_callback((c::Rid)self, (c::RTileEventCallback)callback, user_data);

fn void TileView.set_context_callback(self, TileContextCallback callback, void* user_data) @inline => c::r_tile_view_set_context_callback((c::Rid)self, (c::RTileContextCallback)callback, user_data);

// ---- BlockEditor

typedef BlockEditor = inline Widget;

fn BlockEditor block_editor_create() @inline => (BlockEditor)c::r_block_editor_create();

<* A kind of block, and its block in the palette. Returns its index, -1 on an error. *>
fn CInt BlockEditor.add_kind(self, ZString name, ZString label, BlockShape shape, ZString category) @inline => c::r_block_editor_add_kind((c::Rid)self, (char*)name, (char*)label, (c::RBlockShape)shape, (char*)category);

<* Color of the blocks of a category (Raven picks one from its name otherwise). *>
fn void BlockEditor.set_category_color(self, ZString category, float r, float g, float b) @inline => c::r_block_editor_set_category_color((c::Rid)self, (char*)category, r, g, b);

fn void BlockEditor.set_palette_visible(self, bool visible) @inline => c::r_block_editor_set_palette_visible((c::Rid)self, (CInt)visible);

<* A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error. *>
fn CInt BlockEditor.add_block(self, ZString kind, float x, float y) @inline => c::r_block_editor_add_block((c::Rid)self, (char*)kind, x, y);

<* Removes a block and everything that hangs under it. *>
fn void BlockEditor.remove_block(self, CInt block) @inline => c::r_block_editor_remove_block((c::Rid)self, block);

fn void BlockEditor.clear(self) @inline => c::r_block_editor_clear((c::Rid)self);

<* Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there. *>
fn CInt BlockEditor.attach(self, CInt block, CInt target, BlockPlace place, CInt index) @inline => c::r_block_editor_attach((c::Rid)self, block, target, (c::RBlockPlace)place, index);

<* Takes a block (with what is under it) out: a script of its own at x, y. *>
fn void BlockEditor.detach(self, CInt block, float x, float y) @inline => c::r_block_editor_detach((c::Rid)self, block, x, y);

fn CInt BlockEditor.get_script_count(self) @inline => c::r_block_editor_get_script_count((c::Rid)self);

<* The top block of a script. *>
fn CInt BlockEditor.get_script(self, CInt index) @inline => c::r_block_editor_get_script((c::Rid)self, index);

fn ZString BlockEditor.get_kind(self, CInt block) @inline => (ZString)c::r_block_editor_get_kind((c::Rid)self, block);

<* The block under it, 0 if none. *>
fn CInt BlockEditor.get_next(self, CInt block) @inline => c::r_block_editor_get_next((c::Rid)self, block);

fn CInt BlockEditor.get_mouth_count(self, CInt block) @inline => c::r_block_editor_get_mouth_count((c::Rid)self, block);

<* The first block in a mouth of a C block, 0 if empty. *>
fn CInt BlockEditor.get_body(self, CInt block, CInt mouth) @inline => c::r_block_editor_get_body((c::Rid)self, block, mouth);

fn CInt BlockEditor.get_slot_count(self, CInt block) @inline => c::r_block_editor_get_slot_count((c::Rid)self, block);

<* The value block in a slot, 0 if the slot holds a typed value. *>
fn CInt BlockEditor.get_input(self, CInt block, CInt slot) @inline => c::r_block_editor_get_input((c::Rid)self, block, slot);

<* The typed value of a slot. *>
fn ZString BlockEditor.get_value(self, CInt block, CInt slot) @inline => (ZString)c::r_block_editor_get_value((c::Rid)self, block, slot);

fn void BlockEditor.set_value(self, CInt block, CInt slot, ZString value) @inline => c::r_block_editor_set_value((c::Rid)self, block, slot, (char*)value);

<* Where a block hangs: the block it hangs from (0: the top of a script). *>
fn CInt BlockEditor.get_parent(self, CInt block, BlockPlace* place, CInt* index) @inline => c::r_block_editor_get_parent((c::Rid)self, block, (c::RBlockPlace*)place, index);

fn void BlockEditor.get_position(self, CInt block, float* x, float* y) @inline => c::r_block_editor_get_position((c::Rid)self, block, x, y);

<* R_TRUE: the block is running: a halo breathes around it. *>
fn void BlockEditor.set_block_glow(self, CInt block, CInt glow) @inline => c::r_block_editor_set_block_glow((c::Rid)self, block, glow);

<* Every script as text (valid until the next call). *>
fn ZString BlockEditor.save(self) @inline => (ZString)c::r_block_editor_save((c::Rid)self);

<* Replaces the scripts with those of a text from Rblock_editor_save. *>
fn CInt BlockEditor.load(self, ZString text) @inline => c::r_block_editor_load((c::Rid)self, (char*)text);

fn void BlockEditor.set_changed_callback(self, BlockEditorCallback callback, void* user_data) @inline => c::r_block_editor_set_changed_callback((c::Rid)self, (c::RBlockEditorCallback)callback, user_data);

fn void BlockEditor.set_clicked_callback(self, BlockEditorCallback callback, void* user_data) @inline => c::r_block_editor_set_clicked_callback((c::Rid)self, (c::RBlockEditorCallback)callback, user_data);

fn void BlockEditor.set_context_callback(self, BlockEditorContextCallback callback, void* user_data) @inline => c::r_block_editor_set_context_callback((c::Rid)self, (c::RBlockEditorContextCallback)callback, user_data);

<* The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in). *>
fn void BlockEditor.set_slot_options(self, ZString kind, CInt slot, ZString options) @inline => c::r_block_editor_set_slot_options((c::Rid)self, (char*)kind, slot, (char*)options);

<* R_FALSE: the kind is not in the palette (its blocks stay where they are). *>
fn void BlockEditor.set_kind_visible(self, ZString kind, bool visible) @inline => c::r_block_editor_set_kind_visible((c::Rid)self, (char*)kind, (CInt)visible);

<*
 A new label for a kind (a function that takes one more input...).
 The blocks of that kind keep the values of the slots that are still there.
*>
fn CInt BlockEditor.set_kind_label(self, ZString kind, ZString label) @inline => c::r_block_editor_set_kind_label((c::Rid)self, (char*)kind, (char*)label);

<* R_FALSE: the user cannot delete the block (the entry of a function). Not saved. *>
fn void BlockEditor.set_block_deletable(self, CInt block, bool deletable) @inline => c::r_block_editor_set_block_deletable((c::Rid)self, block, (CInt)deletable);

fn CInt BlockEditor.get_selection_count(self) @inline => c::r_block_editor_get_selection_count((c::Rid)self);

fn CInt BlockEditor.get_selected(self, CInt index) @inline => c::r_block_editor_get_selected((c::Rid)self, index);

<* Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears). *>
fn void BlockEditor.select(self, CInt block, CInt add) @inline => c::r_block_editor_select((c::Rid)self, block, add);

<* Pan (canvas units at the top left) and zoom. *>
fn void BlockEditor.get_view(self, float* x, float* y, float* zoom) @inline => c::r_block_editor_get_view((c::Rid)self, x, y, zoom);

fn void BlockEditor.set_view(self, float x, float y, float zoom) @inline => c::r_block_editor_set_view((c::Rid)self, x, y, zoom);

// ---- Table

typedef Table = inline Widget;

<* A new Table (widget_create(WidgetType.TABLE)). *>
fn Table table_create() @inline => (Table)c::r_widget_create(c::R_WIDGET_TABLE);

<*
 Adds a column.
 Returns The index of the column. The stored rows get an empty cell in it.
*>
fn CInt Table.add_column(self, ZString header, float width) @inline => c::r_table_add_column((c::Rid)self, (char*)header, width);

fn CInt Table.get_column_count(self) @inline => c::r_table_get_column_count((c::Rid)self);

<* Removes the columns and the stored rows. *>
fn void Table.clear_columns(self) @inline => c::r_table_clear_columns((c::Rid)self);

fn void Table.set_column_header(self, CInt column, ZString header) @inline => c::r_table_set_column_header((c::Rid)self, column, (char*)header);

fn ZString Table.get_column_header(self, CInt column) @inline => (ZString)c::r_table_get_column_header((c::Rid)self, column);

fn void Table.set_column_width(self, CInt column, float width) @inline => c::r_table_set_column_width((c::Rid)self, column, width);

<* The width the column has on screen (a filling column takes more than its width). *>
fn float Table.get_column_width(self, CInt column) @inline => c::r_table_get_column_width((c::Rid)self, column);

<* > 0: the column takes this share of the room the others leave; 0: its width only. *>
fn void Table.set_column_fill(self, CInt column, float fill) @inline => c::r_table_set_column_fill((c::Rid)self, column, fill);

<* R_FALSE: a click on the header does not sort (default R_TRUE). *>
fn void Table.set_column_sortable(self, CInt column, bool sortable) @inline => c::r_table_set_column_sortable((c::Rid)self, column, (CInt)sortable);

<* Where the texts sit in the cells: 0 left, 0.5 center, 1 right. *>
fn void Table.set_column_align(self, CInt column, float align) @inline => c::r_table_set_column_align((c::Rid)self, column, align);

<*
 Adds a row.
 Returns The index of the row.
*>
fn CInt Table.add_row(self, ZString cells) @inline => c::r_table_add_row((c::Rid)self, (char*)cells);

fn void Table.set_cell(self, CInt row, CInt column, ZString text) @inline => c::r_table_set_cell((c::Rid)self, row, column, (char*)text);

fn ZString Table.get_cell(self, CInt row, CInt column) @inline => (ZString)c::r_table_get_cell((c::Rid)self, row, column);

fn void Table.remove_row(self, CInt row) @inline => c::r_table_remove_row((c::Rid)self, row);

fn void Table.clear_rows(self) @inline => c::r_table_clear_rows((c::Rid)self);

fn CInt Table.get_row_count(self) @inline => c::r_table_get_row_count((c::Rid)self);

fn void Table.set_virtual_rows(self, CInt count, TableCellTextCallback callback, void* user_data) @inline => c::r_table_set_virtual_rows((c::Rid)self, count, (c::RTableCellTextCallback)callback, user_data);

fn void Table.set_cell_color_callback(self, TableCellColorCallback callback, void* user_data) @inline => c::r_table_set_cell_color_callback((c::Rid)self, (c::RTableCellColorCallback)callback, user_data);

<*
 Stored rows: a fixed text color; column -1 colors the row; cells override it.
 Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
*>
fn void Table.set_cell_text_color(self, CInt row, CInt column, float r, float g, float b, float a) @inline => c::r_table_set_cell_text_color((c::Rid)self, row, column, r, g, b, a);

<* Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE). *>
fn void Table.set_multi_select(self, bool enabled) @inline => c::r_table_set_multi_select((c::Rid)self, (CInt)enabled);

<*
 Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
 Going to single keeps the selected row, going to none clears the selection.
*>
fn void Table.set_selection_mode(self, TableSelectionMode mode) @inline => c::r_table_set_selection_mode((c::Rid)self, (c::RTableSelectionMode)mode);

fn TableSelectionMode Table.get_selection_mode(self) @inline => (TableSelectionMode)c::r_table_get_selection_mode((c::Rid)self);

fn void Table.set_row_selected(self, CInt row, bool selected) @inline => c::r_table_set_row_selected((c::Rid)self, row, (CInt)selected);

fn bool Table.is_row_selected(self, CInt row) @inline => c::r_table_is_row_selected((c::Rid)self, row) != 0;

<*
 Selects (`selected` R_TRUE) or deselects the rows first..last, both
 included, keeping the others: multiple selection only (in single
 selection, selecting a range selects `last`).
*>
fn void Table.select_range(self, CInt first, CInt last, bool selected) @inline => c::r_table_select_range((c::Rid)self, first, last, (CInt)selected);

<* Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes. *>
fn void Table.select_all(self) @inline => c::r_table_select_all((c::Rid)self);

fn void Table.clear_selection(self) @inline => c::r_table_clear_selection((c::Rid)self);

fn CInt Table.get_selection_count(self) @inline => c::r_table_get_selection_count((c::Rid)self);

<* Selected row at index, top to bottom; -1 outside the selection. *>
fn CInt Table.get_selection(self, CInt index) @inline => c::r_table_get_selection((c::Rid)self, index);

<*
 The selection as runs of consecutive rows, top to bottom: the
 fast way to go through a large selection (select all of a million rows
 is one range).
*>
fn CInt Table.get_selection_range_count(self) @inline => c::r_table_get_selection_range_count((c::Rid)self);

<* The rows first..last (both included) of a range of the selection. @return R_FALSE outside the ranges. *>
fn bool Table.get_selection_range(self, CInt index, CInt* first, CInt* last) @inline => c::r_table_get_selection_range((c::Rid)self, index, first, last) != 0;

<* Replaces the selection with one row. -1 selects nothing, including in multi-select mode. *>
fn void Table.set_selected(self, CInt row) @inline => c::r_table_set_selected((c::Rid)self, row);

<*
 The selected row (-1: none). In multiple selection, the one
 selected last, or else the first one; the selection changed callback
 receives it.
*>
fn CInt Table.get_selected(self) @inline => c::r_table_get_selected((c::Rid)self);

<*
 The row the keyboard is on: the selected row in single
 selection; in multiple selection the row last clicked or reached with
 the arrows, which Space toggles (it may be unselected). -1: none.
*>
fn CInt Table.get_current_row(self) @inline => c::r_table_get_current_row((c::Rid)self);

fn void Table.scroll_to_row(self, CInt row) @inline => c::r_table_scroll_to_row((c::Rid)self, row);

<* Sorts by a column (stored rows are moved); -1 shows no sorted column. *>
fn void Table.sort(self, CInt column, bool descending) @inline => c::r_table_sort((c::Rid)self, column, (CInt)descending);

fn CInt Table.get_sort_column(self) @inline => c::r_table_get_sort_column((c::Rid)self);

fn bool Table.is_sort_descending(self) @inline => c::r_table_is_sort_descending((c::Rid)self) != 0;

fn void Table.set_header_visible(self, bool visible) @inline => c::r_table_set_header_visible((c::Rid)self, (CInt)visible);

fn void Table.set_grid_lines(self, bool visible) @inline => c::r_table_set_grid_lines((c::Rid)self, (CInt)visible);

<* Every other row a little darker. *>
fn void Table.set_striped(self, bool striped) @inline => c::r_table_set_striped((c::Rid)self, (CInt)striped);

fn void Table.set_selection_changed_callback(self, TableEventCallback callback, void* user_data) @inline => c::r_table_set_selection_changed_callback((c::Rid)self, (c::RTableEventCallback)callback, user_data);

<* Called on double click or Enter. This also fires the action of the widget. *>
fn void Table.set_activated_callback(self, TableEventCallback callback, void* user_data) @inline => c::r_table_set_activated_callback((c::Rid)self, (c::RTableEventCallback)callback, user_data);

fn void Table.set_sort_callback(self, TableSortCallback callback, void* user_data) @inline => c::r_table_set_sort_callback((c::Rid)self, (c::RTableSortCallback)callback, user_data);

<* R_TRUE: the cells of the column are edited in place by the user (default R_FALSE). *>
fn void Table.set_column_editable(self, CInt column, CInt editable) @inline => c::r_table_set_column_editable((c::Rid)self, column, editable);

fn bool Table.is_column_editable(self, CInt column) @inline => c::r_table_is_column_editable((c::Rid)self, column) != 0;

fn void Table.set_cell_edited_callback(self, TableCellEditedCallback callback, void* user_data) @inline => c::r_table_set_cell_edited_callback((c::Rid)self, (c::RTableCellEditedCallback)callback, user_data);

<*
 Opens the editor on a cell, its text selected, as F2 does (the
 row is selected and scrolled into view). Any column can be edited this
 way, editable or not. @return R_TRUE when the editor is open.
*>
fn bool Table.edit_cell(self, CInt row, CInt column) @inline => c::r_table_edit_cell((c::Rid)self, row, column) != 0;

fn bool Table.is_editing(self) @inline => c::r_table_is_editing((c::Rid)self) != 0;

<*
 Closes the editor: `commit` R_TRUE keeps the text (through the
 cell edited callback), R_FALSE forgets it. @return R_FALSE when the text
 was refused (the editor then stays open), R_TRUE otherwise.
*>
fn bool Table.end_edit(self, CInt commit) @inline => c::r_table_end_edit((c::Rid)self, commit) != 0;

<*
 The first `count` columns stay in place when the table scrolls
 sideways; a thin shadow marks where the others pass under them. 0 (the
 default): every column scrolls.
*>
fn void Table.set_frozen_columns(self, CInt count) @inline => c::r_table_set_frozen_columns((c::Rid)self, count);

fn CInt Table.get_frozen_columns(self) @inline => c::r_table_get_frozen_columns((c::Rid)self);

<*
 Text (default), check box or progress bar: how the cells of the
 column are drawn from their texts. A check column is made editable (the
 user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
 only) and centered. For anything else, a cell color callback and the
 texts are what the table offers: it draws no other widget in its cells.
*>
fn void Table.set_column_kind(self, CInt column, TableColumnKind kind) @inline => c::r_table_set_column_kind((c::Rid)self, column, (c::RTableColumnKind)kind);

fn TableColumnKind Table.get_column_kind(self, CInt column) @inline => (TableColumnKind)c::r_table_get_column_kind((c::Rid)self, column);

<* A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked. *>
fn bool Table.is_cell_checked(self, CInt row, CInt column) @inline => c::r_table_is_cell_checked((c::Rid)self, row, column) != 0;

<* Stored rows: writes "1" or "0" in the cell (no callback is called). *>
fn void Table.set_cell_checked(self, CInt row, CInt column, bool checked) @inline => c::r_table_set_cell_checked((c::Rid)self, row, column, (CInt)checked);

// ---- DatePicker

typedef DatePicker = inline Widget;

<* A new DatePicker (widget_create(WidgetType.DATE_PICKER)). *>
fn DatePicker date_picker_create() @inline => (DatePicker)c::r_widget_create(c::R_WIDGET_DATE_PICKER);

<* Sets the date (today when the picker is created). An invalid date is refused. *>
fn void DatePicker.set_date(self, CInt year, CInt month, CInt day) @inline => c::r_date_picker_set_date((c::Rid)self, year, month, day);

fn void DatePicker.get_date(self, CInt* year, CInt* month, CInt* day) @inline => c::r_date_picker_get_date((c::Rid)self, year, month, day);

<* The earliest and the latest dates that can be chosen; 0 for year leaves that side open. *>
fn void DatePicker.set_range(self, CInt min_year, CInt min_month, CInt min_day, CInt max_year, CInt max_month, CInt max_day) @inline => c::r_date_picker_set_range((c::Rid)self, min_year, min_month, min_day, max_year, max_month, max_day);

<* 0 = Sunday (default), 1 = Monday... *>
fn void DatePicker.set_first_day_of_week(self, CInt day) @inline => c::r_date_picker_set_first_day_of_week((c::Rid)self, day);

<*
 How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
 of the month), MMM (its first three letters), dddd (the name of the day),
 ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
*>
fn void DatePicker.set_format(self, ZString format) @inline => c::r_date_picker_set_format((c::Rid)self, (char*)format);

<* The date as the field shows it (valid until the next call). *>
fn ZString DatePicker.get_text(self) @inline => (ZString)c::r_date_picker_get_text((c::Rid)self);

<* Opens or closes the calendar. *>
fn void DatePicker.set_open(self, CInt open) @inline => c::r_date_picker_set_open((c::Rid)self, open);

fn bool DatePicker.is_open(self) @inline => c::r_date_picker_is_open((c::Rid)self) != 0;

fn void DatePicker.set_changed_callback(self, DateChangedCallback callback, void* user_data) @inline => c::r_date_picker_set_changed_callback((c::Rid)self, (c::RDateChangedCallback)callback, user_data);

<* The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML. *>
fn void DatePicker.set_time_zone(self, ZString zone) @inline => c::r_date_picker_set_time_zone((c::Rid)self, (char*)zone);

fn ZString DatePicker.get_time_zone(self) @inline => (ZString)c::r_date_picker_get_time_zone((c::Rid)self);

<* Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker. *>
fn void DatePicker.set_instant(self, double utc) @inline => c::r_date_picker_set_instant((c::Rid)self, utc);

<* The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to). *>
fn double DatePicker.get_instant(self) @inline => c::r_date_picker_get_instant((c::Rid)self);

<*
 One date (default) or a range of two. In the range mode the field
 shows "first – last" in the Format of the picker (the placeholder while
 there is no range) and the calendar shows two months unless
 Rdate_picker_set_month_count says another number.
*>
fn void DatePicker.set_selection_mode(self, DateSelectionMode mode) @inline => c::r_date_picker_set_selection_mode((c::Rid)self, (c::RDateSelectionMode)mode);

fn DateSelectionMode DatePicker.get_selection_mode(self) @inline => (DateSelectionMode)c::r_date_picker_get_selection_mode((c::Rid)self);

<*
 Sets the range (no callback is called): the ends are swapped if the
 first is the later, and kept inside the bounds of Rdate_picker_set_range.
 The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
*>
fn void DatePicker.set_selection(self, CInt start_year, CInt start_month, CInt start_day, CInt end_year, CInt end_month, CInt end_day) @inline => c::r_date_picker_set_selection((c::Rid)self, start_year, start_month, start_day, end_year, end_month, end_day);

<* The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL. *>
fn CInt DatePicker.get_selection(self, CInt* start_year, CInt* start_month, CInt* start_day, CInt* end_year, CInt* end_month, CInt* end_day) @inline => c::r_date_picker_get_selection((c::Rid)self, start_year, start_month, start_day, end_year, end_month, end_day);

<* No range any more: the field shows its placeholder. *>
fn void DatePicker.clear_selection(self) @inline => c::r_date_picker_clear_selection((c::Rid)self);

<*
 The range as instants of the time zone of the picker: the first
 instant of the first day, and the first instant of the day after the
 last one (an end excluded, so that the range holds its last day whole).
 R_FALSE (and zeros) when there is no range.
*>
fn CInt DatePicker.get_selection_instants(self, double* start_utc, double* end_utc) @inline => c::r_date_picker_get_selection_instants((c::Rid)self, start_utc, end_utc);

fn void DatePicker.set_selection_callback(self, DateSelectionCallback callback, void* user_data) @inline => c::r_date_picker_set_selection_callback((c::Rid)self, (c::RDateSelectionCallback)callback, user_data);

<* The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML. *>
fn void DatePicker.set_month_count(self, CInt months) @inline => c::r_date_picker_set_month_count((c::Rid)self, months);

<* The months the calendar shows (the default resolved). *>
fn CInt DatePicker.get_month_count(self) @inline => c::r_date_picker_get_month_count((c::Rid)self);

<*
 The fewest and the most days a range chosen by the user can have,
 both ends counted (2 days = 1 night); 0: no limit. The days that would
 break them cannot be clicked as the second end. MinDays, MaxDays in XML.
*>
fn void DatePicker.set_selection_limits(self, CInt min_days, CInt max_days) @inline => c::r_date_picker_set_selection_limits((c::Rid)self, min_days, max_days);

<* Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder). *>
fn void DatePicker.set_placeholder(self, ZString text) @inline => c::r_date_picker_set_placeholder((c::Rid)self, (char*)text);

<*
 Adds a preset to the column at the left of the calendar: a click
 chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
 in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
*>
fn void DatePicker.add_preset(self, ZString label, CInt start_year, CInt start_month, CInt start_day, CInt end_year, CInt end_month, CInt end_day) @inline => c::r_date_picker_add_preset((c::Rid)self, (char*)label, start_year, start_month, start_day, end_year, end_month, end_day);

fn void DatePicker.clear_presets(self) @inline => c::r_date_picker_clear_presets((c::Rid)self);

fn CInt DatePicker.get_preset_count(self) @inline => c::r_date_picker_get_preset_count((c::Rid)self);

// ---- TimePicker

typedef TimePicker = inline Widget;

<* A new TimePicker (widget_create(WidgetType.TIME_PICKER)). *>
fn TimePicker time_picker_create() @inline => (TimePicker)c::r_widget_create(c::R_WIDGET_TIME_PICKER);

fn void TimePicker.set_time(self, CInt hour, CInt minute, CInt second) @inline => c::r_time_picker_set_time((c::Rid)self, hour, minute, second);

fn void TimePicker.get_time(self, CInt* hour, CInt* minute, CInt* second) @inline => c::r_time_picker_get_time((c::Rid)self, hour, minute, second);

fn void TimePicker.set_seconds_visible(self, bool visible) @inline => c::r_time_picker_set_seconds_visible((c::Rid)self, (CInt)visible);

<* Step of the minutes for the arrows and the wheel (default 1). *>
fn void TimePicker.set_minute_step(self, CInt step) @inline => c::r_time_picker_set_minute_step((c::Rid)self, step);

fn void TimePicker.set_changed_callback(self, TimeChangedCallback callback, void* user_data) @inline => c::r_time_picker_set_changed_callback((c::Rid)self, (c::RTimeChangedCallback)callback, user_data);

<* 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML. *>
fn void TimePicker.set_clock(self, Clock clock) @inline => c::r_time_picker_set_clock((c::Rid)self, (c::RClock)clock);

fn Clock TimePicker.get_clock(self) @inline => (Clock)c::r_time_picker_get_clock((c::Rid)self);

<* The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call). *>
fn ZString TimePicker.get_text(self) @inline => (ZString)c::r_time_picker_get_text((c::Rid)self);

<*
 The time zone of the time ("America/New_York", see
 Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
 unknown zone is refused. TimeZone="..." in XML.
*>
fn void TimePicker.set_time_zone(self, ZString zone) @inline => c::r_time_picker_set_time_zone((c::Rid)self, (char*)zone);

<* The zone set, "" for none. *>
fn ZString TimePicker.get_time_zone(self) @inline => (ZString)c::r_time_picker_get_time_zone((c::Rid)self);

<* Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML. *>
fn void TimePicker.set_time_zone_visible(self, bool visible) @inline => c::r_time_picker_set_time_zone_visible((c::Rid)self, (CInt)visible);

<* The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML. *>
fn void TimePicker.set_date(self, CInt year, CInt month, CInt day) @inline => c::r_time_picker_set_date((c::Rid)self, year, month, day);

fn void TimePicker.get_date(self, CInt* year, CInt* month, CInt* day) @inline => c::r_time_picker_get_date((c::Rid)self, year, month, day);

<* Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time. *>
fn void TimePicker.set_instant(self, double utc) @inline => c::r_time_picker_set_instant((c::Rid)self, utc);

<*
 The instant the day and the time are in the zone. A time the
 clocks skipped is moved forward, a time they repeated is the first
 (see Rtimezone_from_local).
*>
fn double TimePicker.get_instant(self) @inline => c::r_time_picker_get_instant((c::Rid)self);

// ---- Toast

typedef Toast = inline Widget;

<* A new Toast (widget_create(WidgetType.TOAST)). *>
fn Toast toast_create() @inline => (Toast)c::r_widget_create(c::R_WIDGET_TOAST);

<* Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now. *>
fn void Toast.show(self, ZString text, double seconds) @inline => c::r_toast_show((c::Rid)self, (char*)text, seconds);

<* Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is). *>
fn void Toast.show_kind(self, ZString text, ToastKind kind, double seconds) @inline => c::r_toast_show_kind((c::Rid)self, (char*)text, (c::RToastKind)kind, seconds);

<* Hides the newest message shown; the next one waiting comes. *>
fn void Toast.hide(self) @inline => c::r_toast_hide((c::Rid)self);

<* Hides every message, and forgets those waiting. *>
fn void Toast.clear(self) @inline => c::r_toast_clear((c::Rid)self);

fn bool Toast.is_shown(self) @inline => c::r_toast_is_shown((c::Rid)self) != 0;

<* Returns The messages shown and waiting. *>
fn CInt Toast.get_count(self) @inline => c::r_toast_get_count((c::Rid)self);

<* Returns The newest message shown (the last one, once hidden; the clicked one in the action callback). *>
fn ZString Toast.get_text(self) @inline => (ZString)c::r_toast_get_text((c::Rid)self);

fn void Toast.set_queue(self, ToastQueue queue) @inline => c::r_toast_set_queue((c::Rid)self, (c::RToastQueue)queue);

fn ToastQueue Toast.get_queue(self) @inline => (ToastQueue)c::r_toast_get_queue((c::Rid)self);

<* How many messages a R_TOAST_STACK shows at once (default 3). *>
fn void Toast.set_max_visible(self, CInt count) @inline => c::r_toast_set_max_visible((c::Rid)self, count);

<* The kind of the next messages (and of the message shown, with R_TOAST_REPLACE). *>
fn void Toast.set_kind(self, ToastKind kind) @inline => c::r_toast_set_kind((c::Rid)self, (c::RToastKind)kind);

<* A button at the end of the next messages ("Undo"); NULL or "" removes it. *>
fn void Toast.set_action_text(self, ZString text) @inline => c::r_toast_set_action_text((c::Rid)self, (char*)text);

fn void Toast.set_action_callback(self, ToastCallback callback, void* user_data) @inline => c::r_toast_set_action_callback((c::Rid)self, (c::RToastCallback)callback, user_data);

// ---- Breadcrumb

typedef Breadcrumb = inline Widget;

<* A new Breadcrumb (widget_create(WidgetType.BREADCRUMB)). *>
fn Breadcrumb breadcrumb_create() @inline => (Breadcrumb)c::r_widget_create(c::R_WIDGET_BREADCRUMB);

<* Replaces the items: their texts separated by '|'. *>
fn void Breadcrumb.set_items(self, ZString items) @inline => c::r_breadcrumb_set_items((c::Rid)self, (char*)items);

<* Returns The index of the new item, at the end. *>
fn CInt Breadcrumb.add_item(self, ZString text) @inline => c::r_breadcrumb_add_item((c::Rid)self, (char*)text);

<* Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked. *>
fn void Breadcrumb.truncate(self, CInt count) @inline => c::r_breadcrumb_truncate((c::Rid)self, count);

fn CInt Breadcrumb.get_item_count(self) @inline => c::r_breadcrumb_get_item_count((c::Rid)self);

fn ZString Breadcrumb.get_item_text(self, CInt index) @inline => (ZString)c::r_breadcrumb_get_item_text((c::Rid)self, index);

fn void Breadcrumb.set_clicked_callback(self, BreadcrumbCallback callback, void* user_data) @inline => c::r_breadcrumb_set_clicked_callback((c::Rid)self, (c::RBreadcrumbCallback)callback, user_data);

// ---- Rating

typedef Rating = inline Widget;

<* A new Rating (widget_create(WidgetType.RATING)). *>
fn Rating rating_create() @inline => (Rating)c::r_widget_create(c::R_WIDGET_RATING);

<* The score, from 0 to the number of stars. *>
fn void Rating.set_value(self, float value) @inline => c::r_rating_set_value((c::Rid)self, value);

fn float Rating.get_value(self) @inline => c::r_rating_get_value((c::Rid)self);

<* Number of stars (default 5, at most 20). *>
fn void Rating.set_max(self, CInt max) @inline => c::r_rating_set_max((c::Rid)self, max);

fn CInt Rating.get_max(self) @inline => c::r_rating_get_max((c::Rid)self);

<* Half stars can be chosen (a whole star by default). *>
fn void Rating.set_allow_half(self, CInt allow) @inline => c::r_rating_set_allow_half((c::Rid)self, allow);

<* Shown only, the user cannot change it. *>
fn void Rating.set_read_only(self, bool read_only) @inline => c::r_rating_set_read_only((c::Rid)self, (CInt)read_only);

<* Size of a star (default 18). *>
fn void Rating.set_star_size(self, float size) @inline => c::r_rating_set_star_size((c::Rid)self, size);

fn void Rating.set_changed_callback(self, RatingChangedCallback callback, void* user_data) @inline => c::r_rating_set_changed_callback((c::Rid)self, (c::RRatingChangedCallback)callback, user_data);

// ---- Pagination

typedef Pagination = inline Widget;

<* A new Pagination (widget_create(WidgetType.PAGINATION)). *>
fn Pagination pagination_create() @inline => (Pagination)c::r_widget_create(c::R_WIDGET_PAGINATION);

fn void Pagination.set_page_count(self, CInt count) @inline => c::r_pagination_set_page_count((c::Rid)self, count);

fn CInt Pagination.get_page_count(self) @inline => c::r_pagination_get_page_count((c::Rid)self);

fn void Pagination.set_page(self, CInt page) @inline => c::r_pagination_set_page((c::Rid)self, page);

fn CInt Pagination.get_page(self) @inline => c::r_pagination_get_page((c::Rid)self);

<* Page numbers shown around the current one (default 1). *>
fn void Pagination.set_siblings(self, CInt siblings) @inline => c::r_pagination_set_siblings((c::Rid)self, siblings);

fn void Pagination.set_changed_callback(self, PageChangedCallback callback, void* user_data) @inline => c::r_pagination_set_changed_callback((c::Rid)self, (c::RPageChangedCallback)callback, user_data);

// ---- Plot

typedef Plot = inline Widget;

<* A new Plot (widget_create(WidgetType.PLOT)). *>
fn Plot plot_create() @inline => (Plot)c::r_widget_create(c::R_WIDGET_PLOT);

fn void Plot.set_title(self, ZString title) @inline => c::r_plot_set_title((c::Rid)self, (char*)title);

fn ZString Plot.get_title(self) @inline => (ZString)c::r_plot_get_title((c::Rid)self);

<* Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index. *>
fn CInt Plot.add_series(self, ZString name) @inline => c::r_plot_add_series((c::Rid)self, (char*)name);

fn void Plot.remove_series(self, CInt series) @inline => c::r_plot_remove_series((c::Rid)self, series);

<* Removes every series and every drag line. *>
fn void Plot.clear(self) @inline => c::r_plot_clear((c::Rid)self);

fn CInt Plot.get_series_count(self) @inline => c::r_plot_get_series_count((c::Rid)self);

fn void Plot.set_series_name(self, CInt series, ZString name) @inline => c::r_plot_set_series_name((c::Rid)self, series, (char*)name);

fn ZString Plot.get_series_name(self, CInt series) @inline => (ZString)c::r_plot_get_series_name((c::Rid)self, series);

<* Replaces the points of a series with `count` points, copied. *>
fn void Plot.set_series_data(self, CInt series, double* x, double* y, CInt count) @inline => c::r_plot_set_series_data((c::Rid)self, series, x, y, count);

<* Adds points after those of a series (x NULL: numbered after the last one). *>
fn void Plot.append_series_data(self, CInt series, double* x, double* y, CInt count) @inline => c::r_plot_append_series_data((c::Rid)self, series, x, y, count);

<* Adds one point after those of a series. *>
fn void Plot.add_point(self, CInt series, double x, double y) @inline => c::r_plot_add_point((c::Rid)self, series, x, y);

fn void Plot.clear_series_data(self, CInt series) @inline => c::r_plot_clear_series_data((c::Rid)self, series);

fn CInt Plot.get_point_count(self, CInt series) @inline => c::r_plot_get_point_count((c::Rid)self, series);

<* One point of a series. Returns R_FALSE when there is no such point. *>
fn CInt Plot.get_point(self, CInt series, CInt index, double* x, double* y) @inline => c::r_plot_get_point((c::Rid)self, series, index, x, y);

<* Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default). *>
fn void Plot.set_series_max_points(self, CInt series, CInt max) @inline => c::r_plot_set_series_max_points((c::Rid)self, series, max);

<* The color of a series (by default the next one of a palette of ten). *>
fn void Plot.set_series_color(self, CInt series, float r, float g, float b, float a) @inline => c::r_plot_set_series_color((c::Rid)self, series, r, g, b, a);

<* How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width). *>
fn void Plot.set_series_line(self, CInt series, PlotLine line, float width) @inline => c::r_plot_set_series_line((c::Rid)self, series, (c::RPlotLine)line, width);

<* The mark on each point and its radius (default none, 4; size 0 keeps the size). *>
fn void Plot.set_series_marker(self, CInt series, PlotMarker marker, float size) @inline => c::r_plot_set_series_marker((c::Rid)self, series, (c::RPlotMarker)marker, size);

<* Filled markers (the default) or only their outline. *>
fn void Plot.set_series_marker_filled(self, CInt series, CInt filled) @inline => c::r_plot_set_series_marker_filled((c::Rid)self, series, filled);

<* Draws the line in steps: along at the height of a point, then up or down to the next. *>
fn void Plot.set_series_step(self, CInt series, CInt step) @inline => c::r_plot_set_series_step((c::Rid)self, series, step);

<* Shades the area between the line and zero, at this opacity (0: none, the default). *>
fn void Plot.set_series_fill(self, CInt series, float opacity) @inline => c::r_plot_set_series_fill((c::Rid)self, series, opacity);

<* The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2. *>
fn void Plot.set_series_axes(self, CInt series, PlotAxis x_axis, PlotAxis y_axis) @inline => c::r_plot_set_series_axes((c::Rid)self, series, (c::RPlotAxis)x_axis, (c::RPlotAxis)y_axis);

<* Shows or hides a series (the user does it with a click on its name in the legend). *>
fn void Plot.set_series_visible(self, CInt series, bool visible) @inline => c::r_plot_set_series_visible((c::Rid)self, series, (CInt)visible);

fn bool Plot.is_series_visible(self, CInt series) @inline => c::r_plot_is_series_visible((c::Rid)self, series) != 0;

<* The name written along an axis. *>
fn void Plot.set_axis_label(self, PlotAxis axis, ZString label) @inline => c::r_plot_set_axis_label((c::Rid)self, (c::RPlotAxis)axis, (char*)label);

fn ZString Plot.get_axis_label(self, PlotAxis axis) @inline => (ZString)c::r_plot_get_axis_label((c::Rid)self, (c::RPlotAxis)axis);

fn void Plot.set_axis_scale(self, PlotAxis axis, PlotScale scale) @inline => c::r_plot_set_axis_scale((c::Rid)self, (c::RPlotAxis)axis, (c::RPlotScale)scale);

fn PlotScale Plot.get_axis_scale(self, PlotAxis axis) @inline => (PlotScale)c::r_plot_get_axis_scale((c::Rid)self, (c::RPlotAxis)axis);

<* R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1). *>
fn void Plot.set_axis_linear_threshold(self, PlotAxis axis, double threshold) @inline => c::r_plot_set_axis_linear_threshold((c::Rid)self, (c::RPlotAxis)axis, threshold);

<* Shows this range of an axis; the axis then stops following the data. *>
fn void Plot.set_axis_range(self, PlotAxis axis, double min, double max) @inline => c::r_plot_set_axis_range((c::Rid)self, (c::RPlotAxis)axis, min, max);

<* The range an axis shows now (after the user moved or zoomed it). *>
fn void Plot.get_axis_range(self, PlotAxis axis, double* min, double* max) @inline => c::r_plot_get_axis_range((c::Rid)self, (c::RPlotAxis)axis, min, max);

<* The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again). *>
fn void Plot.set_axis_auto_fit(self, PlotAxis axis, CInt auto_fit) @inline => c::r_plot_set_axis_auto_fit((c::Rid)self, (c::RPlotAxis)axis, auto_fit);

fn bool Plot.is_axis_auto_fit(self, PlotAxis axis) @inline => c::r_plot_is_axis_auto_fit((c::Rid)self, (c::RPlotAxis)axis) != 0;

<* How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks. *>
fn void Plot.set_axis_format(self, PlotAxis axis, ZString format) @inline => c::r_plot_set_axis_format((c::Rid)self, (c::RPlotAxis)axis, (char*)format);

<* 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default). *>
fn void Plot.set_axis_visible(self, PlotAxis axis, bool visible) @inline => c::r_plot_set_axis_visible((c::Rid)self, (c::RPlotAxis)axis, (CInt)visible);

<* Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y). *>
fn void Plot.set_axis_grid(self, PlotAxis axis, CInt grid) @inline => c::r_plot_set_axis_grid((c::Rid)self, (c::RPlotAxis)axis, grid);

<* The values grow the other way (to the left, or down). *>
fn void Plot.set_axis_inverted(self, PlotAxis axis, CInt inverted) @inline => c::r_plot_set_axis_inverted((c::Rid)self, (c::RPlotAxis)axis, inverted);

<* The user cannot move or zoom this axis (the application still can). *>
fn void Plot.set_axis_locked(self, PlotAxis axis, CInt locked) @inline => c::r_plot_set_axis_locked((c::Rid)self, (c::RPlotAxis)axis, locked);

<* Fits every axis that is not locked to the data, and has them follow it again (what a double click does). *>
fn void Plot.fit(self) @inline => c::r_plot_fit((c::Rid)self);

<* Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT). *>
fn void Plot.set_legend(self, PlotLegend legend) @inline => c::r_plot_set_legend((c::Rid)self, (c::RPlotLegend)legend);

<* Lines across the data through the pointer. *>
fn void Plot.set_crosshair(self, CInt crosshair) @inline => c::r_plot_set_crosshair((c::Rid)self, crosshair);

<* The coordinates of the pointer in a corner of the data (on by default). *>
fn void Plot.set_mouse_text(self, bool shown) @inline => c::r_plot_set_mouse_text((c::Rid)self, (CInt)shown);

<* The values of the point under the pointer, written next to it (on by default). *>
fn void Plot.set_tooltips(self, bool shown) @inline => c::r_plot_set_tooltips((c::Rid)self, (CInt)shown);

<* Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data. *>
fn CInt Plot.get_mouse_position(self, double* x, double* y) @inline => c::r_plot_get_mouse_position((c::Rid)self, x, y);

<* Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner. *>
fn void Plot.data_to_point(self, double x, double y, float* point_x, float* point_y) @inline => c::r_plot_data_to_point((c::Rid)self, x, y, point_x, point_y);

<* The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner. *>
fn void Plot.point_to_data(self, float point_x, float point_y, double* x, double* y) @inline => c::r_plot_point_to_data((c::Rid)self, point_x, point_y, x, y);

<*
 Adds a line across the data that the user drags: vertical at an X
 (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
 Its value is written on it, after `label` (may be NULL). Returns its index.
*>
fn CInt Plot.add_drag_line(self, PlotAxis axis, double value, ZString label) @inline => c::r_plot_add_drag_line((c::Rid)self, (c::RPlotAxis)axis, value, (char*)label);

fn void Plot.remove_drag_line(self, CInt line) @inline => c::r_plot_remove_drag_line((c::Rid)self, line);

fn CInt Plot.get_drag_line_count(self) @inline => c::r_plot_get_drag_line_count((c::Rid)self);

fn void Plot.set_drag_line_value(self, CInt line, double value) @inline => c::r_plot_set_drag_line_value((c::Rid)self, line, value);

fn double Plot.get_drag_line_value(self, CInt line) @inline => c::r_plot_get_drag_line_value((c::Rid)self, line);

<* The color of a drag line (by default the accent of the theme). *>
fn void Plot.set_drag_line_color(self, CInt line, float r, float g, float b, float a) @inline => c::r_plot_set_drag_line_color((c::Rid)self, line, r, g, b, a);

fn void Plot.set_view_changed_callback(self, PlotViewCallback callback, void* user_data) @inline => c::r_plot_set_view_changed_callback((c::Rid)self, (c::RPlotViewCallback)callback, user_data);

fn void Plot.set_drag_line_callback(self, PlotDragLineCallback callback, void* user_data) @inline => c::r_plot_set_drag_line_callback((c::Rid)self, (c::RPlotDragLineCallback)callback, user_data);

fn void Plot.set_series_toggled_callback(self, PlotSeriesCallback callback, void* user_data) @inline => c::r_plot_set_series_toggled_callback((c::Rid)self, (c::RPlotSeriesCallback)callback, user_data);

// ---- PdfView

typedef PdfView = inline Widget;

<* A new PdfView (widget_create(WidgetType.PDF_VIEW)). *>
fn PdfView pdf_view_create() @inline => (PdfView)c::r_widget_create(c::R_WIDGET_PDF_VIEW);

<*
 Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
 cannot: Rpdf_view_get_status tells why (a password is needed, not a
 PDF, no PDFium). The view then shows that instead of pages.
*>
fn CInt PdfView.load_file(self, ZString path, ZString password) @inline => c::r_pdf_view_load_file((c::Rid)self, (char*)path, (char*)password);

<* Same as Rpdf_view_load_file, from bytes in memory (copied). *>
fn CInt PdfView.load_memory(self, ZString data, usz data_size, ZString password) @inline => c::r_pdf_view_load_memory((c::Rid)self, (char*)data, data_size, (char*)password);

<* Closes the document: the view is empty. *>
fn void PdfView.close(self) @inline => c::r_pdf_view_close((c::Rid)self);

fn PdfStatus PdfView.get_status(self) @inline => (PdfStatus)c::r_pdf_view_get_status((c::Rid)self);

fn CInt PdfView.get_page_count(self) @inline => c::r_pdf_view_get_page_count((c::Rid)self);

<* Size of a page in points (1/72 inch), as it is shown (its rotation applied). *>
fn void PdfView.get_page_size(self, CInt page, float* width, float* height) @inline => c::r_pdf_view_get_page_size((c::Rid)self, page, width, height);

<* Scrolls to the top of a page; it becomes the current page. *>
fn void PdfView.set_page(self, CInt page) @inline => c::r_pdf_view_set_page((c::Rid)self, page);

<* The current page: the one a third down the view. *>
fn CInt PdfView.get_page(self) @inline => c::r_pdf_view_get_page((c::Rid)self);

<* A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE. *>
fn void PdfView.set_zoom(self, float zoom) @inline => c::r_pdf_view_set_zoom((c::Rid)self, zoom);

<* The zoom the pages show at, the one a fit gives included. *>
fn float PdfView.get_zoom(self) @inline => c::r_pdf_view_get_zoom((c::Rid)self);

fn void PdfView.set_fit(self, PdfFit fit) @inline => c::r_pdf_view_set_fit((c::Rid)self, (c::RPdfFit)fit);

fn PdfFit PdfView.get_fit(self) @inline => (PdfFit)c::r_pdf_view_get_fit((c::Rid)self);

<* The title of the document (its information), "" when it has none. *>
fn ZString PdfView.get_title(self) @inline => (ZString)c::r_pdf_view_get_title((c::Rid)self);

<*
 The text of a page (UTF-8), to search it or copy it. Valid until
 the next call for this view.
*>
fn ZString PdfView.get_page_text(self, CInt page) @inline => (ZString)c::r_pdf_view_get_page_text((c::Rid)self, page);

fn void PdfView.set_page_changed_callback(self, PdfPageChangedCallback callback, void* user_data) @inline => c::r_pdf_view_set_page_changed_callback((c::Rid)self, (c::RPdfPageChangedCallback)callback, user_data);

<* Prints the document shown (see Rpdf_print); the job is named after its title. *>
fn CInt PdfView.print(self, PdfPrintDesc* desc) @inline => c::r_pdf_view_print((c::Rid)self, (c::RPdfPrintDesc*)desc);

// ---- Chart

typedef Chart = inline Widget;

<* A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie). *>
fn Chart chart_create(ChartKind kind) @inline => (Chart)c::r_chart_create((c::RChartKind)kind);

fn void Chart.set_kind(self, ChartKind kind) @inline => c::r_chart_set_kind((c::Rid)self, (c::RChartKind)kind);

fn ChartKind Chart.get_kind(self) @inline => (ChartKind)c::r_chart_get_kind((c::Rid)self);

<* The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers). *>
fn void Chart.set_title(self, ZString title) @inline => c::r_chart_set_title((c::Rid)self, (char*)title);

fn ZString Chart.get_title(self) @inline => (ZString)c::r_chart_get_title((c::Rid)self);

<*
 How the values are written (the gauge, the middle of a donut, what
 the pointer shows): a printf format for one double with its unit, "%.0f%%",
 "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
*>
fn void Chart.set_format(self, ZString format) @inline => c::r_chart_set_format((c::Rid)self, (char*)format);

<* The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent). *>
fn void Chart.set_color(self, float r, float g, float b, float a) @inline => c::r_chart_set_color((c::Rid)self, r, g, b, a);

<* The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default). *>
fn void Chart.set_legend(self, bool shown) @inline => c::r_chart_set_legend((c::Rid)self, (CInt)shown);

<* Removes the slices, the bands, the grid and the values. *>
fn void Chart.clear(self) @inline => c::r_chart_clear((c::Rid)self);

<*
 What is under the pointer: a slice, a point of a sparkline, or a
 cell of a heatmap as row * columns + column; -1 for nothing.
*>
fn CInt Chart.get_hovered(self) @inline => c::r_chart_get_hovered((c::Rid)self);

<* Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid. *>
fn CInt Chart.add_slice(self, ZString label, double value) @inline => c::r_chart_add_slice((c::Rid)self, (char*)label, value);

fn void Chart.remove_slice(self, CInt slice) @inline => c::r_chart_remove_slice((c::Rid)self, slice);

fn CInt Chart.get_slice_count(self) @inline => c::r_chart_get_slice_count((c::Rid)self);

fn void Chart.set_slice_value(self, CInt slice, double value) @inline => c::r_chart_set_slice_value((c::Rid)self, slice, value);

fn double Chart.get_slice_value(self, CInt slice) @inline => c::r_chart_get_slice_value((c::Rid)self, slice);

fn void Chart.set_slice_label(self, CInt slice, ZString label) @inline => c::r_chart_set_slice_label((c::Rid)self, slice, (char*)label);

fn ZString Chart.get_slice_label(self, CInt slice) @inline => (ZString)c::r_chart_get_slice_label((c::Rid)self, slice);

<* The color of a slice; an alpha of 0 gives it back its color of the palette. *>
fn void Chart.set_slice_color(self, CInt slice, float r, float g, float b, float a) @inline => c::r_chart_set_slice_color((c::Rid)self, slice, r, g, b, a);

<* The sum of the values of the slices. *>
fn double Chart.get_total(self) @inline => c::r_chart_get_total((c::Rid)self);

<* The slice lifted as selected, or -1 for none (the user selects one with a click). *>
fn void Chart.set_selected(self, CInt slice) @inline => c::r_chart_set_selected((c::Rid)self, slice);

fn CInt Chart.get_selected(self) @inline => c::r_chart_get_selected((c::Rid)self);

<* The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62). *>
fn void Chart.set_hole(self, float ratio) @inline => c::r_chart_set_hole((c::Rid)self, ratio);

<*
 What the middle of a donut shows when the pointer is not over a
 slice: `text` in large (NULL or "": the total) over `caption` in small
 (NULL or "": none).
*>
fn void Chart.set_center_text(self, ZString text, ZString caption) @inline => c::r_chart_set_center_text((c::Rid)self, (char*)text, (char*)caption);

fn void Chart.set_slice_clicked_callback(self, ChartSliceCallback callback, void* user_data) @inline => c::r_chart_set_slice_clicked_callback((c::Rid)self, (c::RChartSliceCallback)callback, user_data);

<*
 The range of a gauge (default 0 to 100), and a fixed range for the
 colors of a heatmap and the height of a sparkline, which otherwise follow
 their values. min == max goes back to these defaults.
*>
fn void Chart.set_range(self, double min, double max) @inline => c::r_chart_set_range((c::Rid)self, min, max);

<* The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline). *>
fn void Chart.get_range(self, double* min, double* max) @inline => c::r_chart_get_range((c::Rid)self, min, max);

<* The value of a gauge, kept within its range when drawn. *>
fn void Chart.set_value(self, double value) @inline => c::r_chart_set_value((c::Rid)self, value);

fn double Chart.get_value(self) @inline => c::r_chart_get_value((c::Rid)self);

<*
 Colors a part of the range of a gauge (an alpha of 0: the success,
 warning and danger colors of the theme, one after the other). The arc
 takes the color of the band its value is in. Returns the index of the band.
*>
fn CInt Chart.add_band(self, double from, double to, float r, float g, float b, float a) @inline => c::r_chart_add_band((c::Rid)self, from, to, r, g, b, a);

fn void Chart.clear_bands(self) @inline => c::r_chart_clear_bands((c::Rid)self);

fn CInt Chart.get_band_count(self) @inline => c::r_chart_get_band_count((c::Rid)self);

<*
 The cells of a heatmap: `rows` x `columns` values, row after row,
 copied (NULL: all 0). NaN leaves a cell empty.
*>
fn void Chart.set_grid(self, CInt rows, CInt columns, float* values) @inline => c::r_chart_set_grid((c::Rid)self, rows, columns, values);

fn CInt Chart.get_row_count(self) @inline => c::r_chart_get_row_count((c::Rid)self);

fn CInt Chart.get_column_count(self) @inline => c::r_chart_get_column_count((c::Rid)self);

fn void Chart.set_cell(self, CInt row, CInt column, float value) @inline => c::r_chart_set_cell((c::Rid)self, row, column, value);

fn float Chart.get_cell(self, CInt row, CInt column) @inline => c::r_chart_get_cell((c::Rid)self, row, column);

<* The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left). *>
fn void Chart.set_row_labels(self, ZString labels) @inline => c::r_chart_set_row_labels((c::Rid)self, (char*)labels);

<* The names of the columns, separated by '|' (shown over them, as many as fit). *>
fn void Chart.set_column_labels(self, ZString labels) @inline => c::r_chart_set_column_labels((c::Rid)self, (char*)labels);

<* The name of a row or of a column, "" when it has none. *>
fn ZString Chart.get_row_label(self, CInt row) @inline => (ZString)c::r_chart_get_row_label((c::Rid)self, row);

fn ZString Chart.get_column_label(self, CInt column) @inline => (ZString)c::r_chart_get_column_label((c::Rid)self, column);

<* The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent). *>
fn void Chart.set_color_scale(self, float low_r, float low_g, float low_b, float low_a, float high_r, float high_g, float high_b, float high_a) @inline => c::r_chart_set_color_scale((c::Rid)self, low_r, low_g, low_b, low_a, high_r, high_g, high_b, high_a);

fn void Chart.set_cell_clicked_callback(self, ChartCellCallback callback, void* user_data) @inline => c::r_chart_set_cell_clicked_callback((c::Rid)self, (c::RChartCellCallback)callback, user_data);

<* The values of a sparkline, copied. NaN leaves a gap. *>
fn void Chart.set_values(self, float* values, CInt count) @inline => c::r_chart_set_values((c::Rid)self, values, count);

<* Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them). *>
fn void Chart.push_value(self, float value, CInt max_count) @inline => c::r_chart_push_value((c::Rid)self, value, max_count);

fn CInt Chart.get_value_count(self) @inline => c::r_chart_get_value_count((c::Rid)self);

fn float Chart.get_value_at(self, CInt index) @inline => c::r_chart_get_value_at((c::Rid)self, index);

<* Shades the area under the line of a sparkline (on by default). *>
fn void Chart.set_fill(self, CInt fill) @inline => c::r_chart_set_fill((c::Rid)self, fill);

<* A dot on the last value of a sparkline (on by default). *>
fn void Chart.set_marker(self, bool shown) @inline => c::r_chart_set_marker((c::Rid)self, (CInt)shown);

// ---- MapView

typedef MapView = inline Widget;

fn MapView map_view_create() @inline => (MapView)c::r_map_view_create();

<* Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps. *>
fn void MapView.set_center(self, double latitude, double longitude) @inline => c::r_map_view_set_center((c::Rid)self, latitude, longitude);

<* The place at the middle of the map (longitude from -180 to 180). *>
fn void MapView.get_center(self, double* latitude, double* longitude) @inline => c::r_map_view_get_center((c::Rid)self, latitude, longitude);

<* The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed. *>
fn void MapView.set_zoom(self, double zoom) @inline => c::r_map_view_set_zoom((c::Rid)self, zoom);

fn double MapView.get_zoom(self) @inline => c::r_map_view_get_zoom((c::Rid)self);

<* The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range. *>
fn void MapView.set_zoom_range(self, double min_zoom, double max_zoom) @inline => c::r_map_view_set_zoom_range((c::Rid)self, min_zoom, max_zoom);

fn void MapView.get_zoom_range(self, double* min_zoom, double* max_zoom) @inline => c::r_map_view_get_zoom_range((c::Rid)self, min_zoom, max_zoom);

<* Glides to a place and a zoom (at once when animations are off). *>
fn void MapView.animate_to(self, double latitude, double longitude, double zoom) @inline => c::r_map_view_animate_to((c::Rid)self, latitude, longitude, zoom);

<* The place at a point of the widget. *>
fn void MapView.screen_to_latlon(self, float x, float y, double* latitude, double* longitude) @inline => c::r_map_view_screen_to_latlon((c::Rid)self, x, y, latitude, longitude);

<* Where a place is in the widget (of the copies of the world side by side, the one nearest the middle). *>
fn void MapView.latlon_to_screen(self, double latitude, double longitude, float* x, float* y) @inline => c::r_map_view_latlon_to_screen((c::Rid)self, latitude, longitude, x, y);

<*
 Called once for each tile the map needs. Answer with
 Rmap_view_set_tile, Rmap_view_set_tile_data or Rmap_view_set_tile_failed,
 at once or later. Setting it forgets the tiles of the previous source.
*>
fn void MapView.set_tile_callback(self, MapTileCallback callback, void* user_data) @inline => c::r_map_view_set_tile_callback((c::Rid)self, (c::RMapTileCallback)callback, user_data);

<* Called when a tile asked for and not answered yet is no longer wanted (the user went elsewhere). Optional. *>
fn void MapView.set_tile_cancel_callback(self, MapTileCallback callback, void* user_data) @inline => c::r_map_view_set_tile_cancel_callback((c::Rid)self, (c::RMapTileCallback)callback, user_data);

<*
 The pixels of a tile: `width` x `height` RGBA8, tightly packed
 (they are copied; any size, shown at the tile size). Thread-safe: from
 another thread it is applied on the UI thread during the next frame.
*>
fn void MapView.set_tile(self, CInt z, CInt x, CInt y, char* rgba, CInt width, CInt height) @inline => c::r_map_view_set_tile((c::Rid)self, z, x, y, rgba, width, height);

<* A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe. *>
fn void MapView.set_tile_data(self, CInt z, CInt x, CInt y, void* data, usz data_size) @inline => c::r_map_view_set_tile_data((c::Rid)self, z, x, y, data, data_size);

<* There is no such tile: the coarser one stays shown in its place. Thread-safe. *>
fn void MapView.set_tile_failed(self, CInt z, CInt x, CInt y) @inline => c::r_map_view_set_tile_failed((c::Rid)self, z, x, y);

<*
 Reads the tiles from files instead of asking for them: a path
 where {z}, {x} and {y} are replaced ({-y}: the row counted from the
 south, as in TMS and MBTiles). The files are read and decoded on a
 worker thread; a missing file is a tile that failed. NULL or "": the
 tile callback again. Local files only.
*>
fn void MapView.set_tile_path(self, ZString path_template) @inline => c::r_map_view_set_tile_path((c::Rid)self, (char*)path_template);

fn ZString MapView.get_tile_path(self) @inline => (ZString)c::r_map_view_get_tile_path((c::Rid)self);

<* Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger. *>
fn void MapView.set_tile_size(self, CInt size) @inline => c::r_map_view_set_tile_size((c::Rid)self, size);

fn CInt MapView.get_tile_size(self) @inline => c::r_map_view_get_tile_size((c::Rid)self);

<* Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are always kept. *>
fn void MapView.set_cache_size(self, usz bytes) @inline => c::r_map_view_set_cache_size((c::Rid)self, bytes);

<* Memory the decoded tiles take now, in bytes. *>
fn usz MapView.get_cache_usage(self) @inline => c::r_map_view_get_cache_usage((c::Rid)self);

<* Forgets every tile (they are asked for again): the tiles of the source changed. *>
fn void MapView.clear_tiles(self) @inline => c::r_map_view_clear_tiles((c::Rid)self);

fn MapTileState MapView.get_tile_state(self, CInt z, CInt x, CInt y) @inline => (MapTileState)c::r_map_view_get_tile_state((c::Rid)self, z, x, y);

<* Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1. *>
fn CInt MapView.add_marker(self, double latitude, double longitude, ZString label) @inline => c::r_map_view_add_marker((c::Rid)self, latitude, longitude, (char*)label);

fn void MapView.remove_marker(self, CInt marker) @inline => c::r_map_view_remove_marker((c::Rid)self, marker);

fn void MapView.clear_markers(self) @inline => c::r_map_view_clear_markers((c::Rid)self);

fn CInt MapView.get_marker_count(self) @inline => c::r_map_view_get_marker_count((c::Rid)self);

fn void MapView.set_marker_position(self, CInt marker, double latitude, double longitude) @inline => c::r_map_view_set_marker_position((c::Rid)self, marker, latitude, longitude);

fn void MapView.set_marker_label(self, CInt marker, ZString label) @inline => c::r_map_view_set_marker_label((c::Rid)self, marker, (char*)label);

<* The color of a pin (by default the accent of the theme). *>
fn void MapView.set_marker_color(self, CInt marker, float r, float g, float b, float a) @inline => c::r_map_view_set_marker_color((c::Rid)self, marker, r, g, b, a);

fn void MapView.set_marker_clicked_callback(self, MapMarkerCallback callback, void* user_data) @inline => c::r_map_view_set_marker_clicked_callback((c::Rid)self, (c::RMapMarkerCallback)callback, user_data);

fn void MapView.set_view_changed_callback(self, MapViewCallback callback, void* user_data) @inline => c::r_map_view_set_view_changed_callback((c::Rid)self, (c::RMapViewCallback)callback, user_data);

<*
 A line written in the bottom right corner: the credit most tile
 licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
*>
fn void MapView.set_attribution(self, ZString text) @inline => c::r_map_view_set_attribution((c::Rid)self, (char*)text);

fn ZString MapView.get_attribution(self) @inline => (ZString)c::r_map_view_get_attribution((c::Rid)self);

// ---- Carousel

typedef Carousel = inline Widget;

fn Carousel carousel_create() @inline => (Carousel)c::r_carousel_create();

<*
 Shows a page, gliding to it when `animated` (and the animations
 are on), at once otherwise. The page changed callback is not called.
*>
fn void Carousel.set_page(self, CInt page, bool animated) @inline => c::r_carousel_set_page((c::Rid)self, page, (CInt)animated);

<* The page shown, -1 when the carousel has none. *>
fn CInt Carousel.get_page(self) @inline => c::r_carousel_get_page((c::Rid)self);

<* Its children. *>
fn CInt Carousel.get_page_count(self) @inline => c::r_carousel_get_page_count((c::Rid)self);

<* Glides to the next / previous page; nothing at the last / first one unless it loops. *>
fn void Carousel.next(self) @inline => c::r_carousel_next((c::Rid)self);

fn void Carousel.prev(self) @inline => c::r_carousel_prev((c::Rid)self);

<* R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE). *>
fn void Carousel.set_loop(self, CInt loop) @inline => c::r_carousel_set_loop((c::Rid)self, loop);

fn CInt Carousel.get_loop(self) @inline => c::r_carousel_get_loop((c::Rid)self);

<*
 Goes to the next page by itself every `seconds` (0: never, the
 default); after the last page it comes back to the first. It waits
 while the pointer is on the carousel, while the pages are dragged and
 while the keyboard is in it; a page chosen by the user starts the
 interval again.
*>
fn void Carousel.set_autoplay(self, double seconds) @inline => c::r_carousel_set_autoplay((c::Rid)self, seconds);

fn double Carousel.get_autoplay(self) @inline => c::r_carousel_get_autoplay((c::Rid)self);

<* The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE). *>
fn void Carousel.set_indicators_visible(self, bool visible) @inline => c::r_carousel_set_indicators_visible((c::Rid)self, (CInt)visible);

fn CInt Carousel.get_indicators_visible(self) @inline => c::r_carousel_get_indicators_visible((c::Rid)self);

<* The previous / next buttons shown while the pointer is on the carousel (default R_TRUE). *>
fn void Carousel.set_arrows_visible(self, bool visible) @inline => c::r_carousel_set_arrows_visible((c::Rid)self, (CInt)visible);

fn CInt Carousel.get_arrows_visible(self) @inline => c::r_carousel_get_arrows_visible((c::Rid)self);

<* R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other. *>
fn void Carousel.set_orientation(self, Orientation orientation) @inline => c::r_carousel_set_orientation((c::Rid)self, (c::ROrientation)orientation);

fn Orientation Carousel.get_orientation(self) @inline => (Orientation)c::r_carousel_get_orientation((c::Rid)self);

fn void Carousel.set_page_changed_callback(self, CarouselPageChangedCallback callback, void* user_data) @inline => c::r_carousel_set_page_changed_callback((c::Rid)self, (c::RCarouselPageChangedCallback)callback, user_data);

// ---- SystemWebView

typedef SystemWebView = inline Widget;

<* Returns R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system). *>
fn bool system_web_view_is_supported() @inline => c::r_system_web_view_is_supported() != 0;

fn SystemWebView system_web_view_create() @inline => (SystemWebView)c::r_system_web_view_create();

<* Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder. *>
fn void SystemWebView.load_url(self, ZString url) @inline => c::r_system_web_view_load_url((c::Rid)self, (char*)url);

<* Shows a file of the computer (an .html file, and what it refers to in its folder). *>
fn void SystemWebView.load_file(self, ZString path) @inline => c::r_system_web_view_load_file((c::Rid)self, (char*)path);

<* Shows HTML given as text. *>
fn void SystemWebView.load_html(self, ZString html, ZString base_url) @inline => c::r_system_web_view_load_html((c::Rid)self, (char*)html, (char*)base_url);

fn void SystemWebView.reload(self) @inline => c::r_system_web_view_reload((c::Rid)self);

fn void SystemWebView.stop(self) @inline => c::r_system_web_view_stop((c::Rid)self);

fn void SystemWebView.go_back(self) @inline => c::r_system_web_view_go_back((c::Rid)self);

fn void SystemWebView.go_forward(self) @inline => c::r_system_web_view_go_forward((c::Rid)self);

fn bool SystemWebView.can_go_back(self) @inline => c::r_system_web_view_can_go_back((c::Rid)self) != 0;

fn bool SystemWebView.can_go_forward(self) @inline => c::r_system_web_view_can_go_forward((c::Rid)self) != 0;

<* Returns The address of the page shown (the one asked for, where unsupported). Valid until it changes. *>
fn ZString SystemWebView.get_url(self) @inline => (ZString)c::r_system_web_view_get_url((c::Rid)self);

<* Returns The title of the page, "" when it has none. Valid until it changes. *>
fn ZString SystemWebView.get_title(self) @inline => (ZString)c::r_system_web_view_get_title((c::Rid)self);

fn bool SystemWebView.is_loading(self) @inline => c::r_system_web_view_is_loading((c::Rid)self) != 0;

<* Returns Why the last page could not be shown, or "" when all is well. *>
fn ZString SystemWebView.get_error(self) @inline => (ZString)c::r_system_web_view_get_error((c::Rid)self);

<*
 Runs JavaScript in the page; the value of its last statement is
 the result. If it is a promise, the result is what the promise
 resolves to. The callback (may be NULL) always comes later, never
 during this call.
*>
fn void SystemWebView.run_javascript(self, ZString script, SystemWebViewResultCallback callback, void* user_data) @inline => c::r_system_web_view_run_javascript((c::Rid)self, (char*)script, (c::RSystemWebViewResultCallback)callback, user_data);

fn void SystemWebView.set_message_callback(self, SystemWebViewMessageCallback callback, void* user_data) @inline => c::r_system_web_view_set_message_callback((c::Rid)self, (c::RSystemWebViewMessageCallback)callback, user_data);

<*
 Called when something happens in the page. The action of the
 widget (Rwidget_set_action, OnChanged in XML) is fired as well each
 time the address changes.
*>
fn void SystemWebView.set_event_callback(self, SystemWebViewEventCallback callback, void* user_data) @inline => c::r_system_web_view_set_event_callback((c::Rid)self, (c::RSystemWebViewEventCallback)callback, user_data);

<*
 The view of the system, to go further than these functions:
 a WKWebView* on macOS and iOS, an ICoreWebView2* on Windows (NULL
 until WebView2 has made the view, a moment after it is created). NULL
 where unsupported.
*>
fn void* SystemWebView.get_native_handle(self) @inline => c::r_system_web_view_get_native_handle((c::Rid)self);

// ---- DiffView

typedef DiffView = inline Widget;

fn DiffView diff_view_create() @inline => (DiffView)c::r_diff_view_create();

<* The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n". *>
fn void DiffView.set_texts(self, ZString left, ZString right) @inline => c::r_diff_view_set_texts((c::Rid)self, (char*)left, (char*)right);

<* Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code. *>
fn void DiffView.set_names(self, ZString left_name, ZString right_name) @inline => c::r_diff_view_set_names((c::Rid)self, (char*)left_name, (char*)right_name);

<*
 Compares two files. Their paths become the names unless names
 were given. @return R_FALSE when a file cannot be read (it is compared
 as empty).
*>
fn bool DiffView.load_files(self, ZString left_path, ZString right_path) @inline => c::r_diff_view_load_files((c::Rid)self, (char*)left_path, (char*)right_path) != 0;

<*
 Shows a patch (unified diff: the output of `git diff`, `diff -u`)
 instead of two texts: each file with its name, each hunk with its header.
 Returns R_FALSE when the text holds no hunk (nothing is shown).
*>
fn bool DiffView.set_patch(self, ZString patch) @inline => c::r_diff_view_set_patch((c::Rid)self, (char*)patch) != 0;

fn void DiffView.set_mode(self, DiffViewMode mode) @inline => c::r_diff_view_set_mode((c::Rid)self, (c::RDiffViewMode)mode);

fn DiffViewMode DiffView.get_mode(self) @inline => (DiffViewMode)c::r_diff_view_get_mode((c::Rid)self);

<*
 Unchanged lines shown around each change (3 by default); the
 others are folded. A negative number shows every line.
*>
fn void DiffView.set_context(self, CInt lines) @inline => c::r_diff_view_set_context((c::Rid)self, lines);

fn CInt DiffView.get_context(self) @inline => c::r_diff_view_get_context((c::Rid)self);

<* How lines are compared: RDiffFlags (0 by default). Not used by a patch. *>
fn void DiffView.set_flags(self, uint flags) @inline => c::r_diff_view_set_flags((c::Rid)self, flags);

fn uint DiffView.get_flags(self) @inline => c::r_diff_view_get_flags((c::Rid)self);

<* Marks the words that changed inside a changed line (default R_TRUE). *>
fn void DiffView.set_word_diff(self, bool enabled) @inline => c::r_diff_view_set_word_diff((c::Rid)self, (CInt)enabled);

<* Shows the numbers of the lines (default R_TRUE). *>
fn void DiffView.set_line_numbers(self, bool visible) @inline => c::r_diff_view_set_line_numbers((c::Rid)self, (CInt)visible);

<*
 Colors the code as the text editor does: a language name of
 Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
 NULL (default) to guess it from the extension of the names.
*>
fn void DiffView.set_language(self, ZString language) @inline => c::r_diff_view_set_language((c::Rid)self, (char*)language);

<* The number of changes: runs of lines removed and / or added. *>
fn CInt DiffView.get_change_count(self) @inline => c::r_diff_view_get_change_count((c::Rid)self);

<*
 Where a change is: its first line and its number of lines on
 each side (a count of 0: nothing on that side; the line is then the one
 after which the other side's lines go). @return R_FALSE when there is
 no such change.
*>
fn bool DiffView.get_change(self, CInt change, CInt* left_line, CInt* left_count, CInt* right_line, CInt* right_count) @inline => c::r_diff_view_get_change((c::Rid)self, change, left_line, left_count, right_line, right_count) != 0;

<* Scrolls to a change (from 0) and marks it as the current one. *>
fn void DiffView.go_to_change(self, CInt change) @inline => c::r_diff_view_go_to_change((c::Rid)self, change);

<* The current change, -1 before the first one is gone to. *>
fn CInt DiffView.get_current_change(self) @inline => c::r_diff_view_get_current_change((c::Rid)self);

<* Goes to the next / previous change. @return Its index, -1 when there is none. *>
fn CInt DiffView.next_change(self) @inline => c::r_diff_view_next_change((c::Rid)self);

fn CInt DiffView.prev_change(self) @inline => c::r_diff_view_prev_change((c::Rid)self);

<* The rows shown, folds, hunk headers and notes included. *>
fn CInt DiffView.get_row_count(self) @inline => c::r_diff_view_get_row_count((c::Rid)self);

<*
 What a row shows, and the numbers of its lines (0 for a side it
 has no line of). A fold gives the first line it hides on each side.
*>
fn DiffRowKind DiffView.get_row(self, CInt row, CInt* left_line, CInt* right_line) @inline => (DiffRowKind)c::r_diff_view_get_row((c::Rid)self, row, left_line, right_line);

<*
 The text of a row on one side (in unified mode the side does not
 matter for a line); a fold, a hunk, a file or a note give their label.
 Valid until the next call. "" when there is none.
*>
fn ZString DiffView.get_row_text(self, CInt row, DiffSide side) @inline => (ZString)c::r_diff_view_get_row_text((c::Rid)self, row, (c::RDiffSide)side);

<* Shows the lines of a fold. @return R_FALSE when the row is not a fold. *>
fn bool DiffView.expand(self, CInt row) @inline => c::r_diff_view_expand((c::Rid)self, row) != 0;

<* The first row at the top of the view; Rdiff_view_scroll_to_row brings one there. *>
fn CInt DiffView.get_first_visible_row(self) @inline => c::r_diff_view_get_first_visible_row((c::Rid)self);

fn void DiffView.scroll_to_row(self, CInt row) @inline => c::r_diff_view_scroll_to_row((c::Rid)self, row);

<*
 Attaches a short note to a line (a review comment, an error): a
 mark in the gutter and the text in a row under the line, which is never
 folded away. Several notes may go to one line.
*>
fn void DiffView.add_annotation(self, DiffSide side, CInt line, ZString text) @inline => c::r_diff_view_add_annotation((c::Rid)self, (c::RDiffSide)side, line, (char*)text);

fn void DiffView.clear_annotations(self) @inline => c::r_diff_view_clear_annotations((c::Rid)self);

<* The text selected by the user ("" when none), one line after another. *>
fn ZString DiffView.get_selected_text(self) @inline => (ZString)c::r_diff_view_get_selected_text((c::Rid)self);

<* Called when a line or its number is clicked (the action of the widget is fired too). *>
fn void DiffView.set_line_clicked_callback(self, DiffViewLineCallback callback, void* user_data) @inline => c::r_diff_view_set_line_clicked_callback((c::Rid)self, (c::RDiffViewLineCallback)callback, user_data);

// ---- MermaidView

typedef MermaidView = inline Widget;

fn MermaidView mermaid_view_create(ZString source) @inline => (MermaidView)c::r_mermaid_view_create((char*)source);

<* The text of the diagram (NULL: none). It is read and laid out again. *>
fn void MermaidView.set_source(self, ZString source) @inline => c::r_mermaid_view_set_source((c::Rid)self, (char*)source);

fn ZString MermaidView.get_source(self) @inline => (ZString)c::r_mermaid_view_get_source((c::Rid)self);

<* Reads the text of a file (a .mmd) as the diagram. @return R_FALSE when it cannot be read. *>
fn bool MermaidView.load_file(self, ZString path) @inline => c::r_mermaid_view_load_file((c::Rid)self, (char*)path) != 0;

<* The kind of diagram read; R_MERMAID_NONE for an empty text or an error. *>
fn MermaidKind MermaidView.get_kind(self) @inline => (MermaidKind)c::r_mermaid_view_get_kind((c::Rid)self);

<* The line (from 1) of the first error of the text; 0 when it was read. *>
fn CInt MermaidView.get_error_line(self) @inline => c::r_mermaid_view_get_error_line((c::Rid)self);

<* What the error is ("unknown statement \"foo\""); "" when none. *>
fn ZString MermaidView.get_error(self) @inline => (ZString)c::r_mermaid_view_get_error((c::Rid)self);

<* "flowchart with 12 nodes and 11 links": the accessible name of the view. *>
fn ZString MermaidView.get_summary(self) @inline => (ZString)c::r_mermaid_view_get_summary((c::Rid)self);

<*
 The nodes of a flowchart, state, class, ER or mindmap diagram,
 the participants of a sequence diagram, the tasks of a Gantt chart, the
 series of an XY chart, the periods of a timeline, the commits of a git
 graph, or the slices of a pie.
*>
fn CInt MermaidView.get_node_count(self) @inline => c::r_mermaid_view_get_node_count((c::Rid)self);

<*
 A node: its name in the text, its label, and its rectangle in the
 units of the diagram (Rmermaid_view_get_scale gives the size on screen).
 Any pointer may be NULL. The texts are valid until the source changes.
 Returns R_FALSE when `index` is out of range.
*>
fn bool MermaidView.get_node(self, CInt index, ZString* id, ZString* label, float* x, float* y, float* width, float* height) @inline => c::r_mermaid_view_get_node((c::Rid)self, index, (char**)id, (char**)label, x, y, width, height) != 0;

<* Links of a flowchart, state, class, ER or mindmap diagram, Gantt dependencies, git commit links, or sequence messages. *>
fn CInt MermaidView.get_edge_count(self) @inline => c::r_mermaid_view_get_edge_count((c::Rid)self);

<* The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label. *>
fn CInt MermaidView.get_edge(self, CInt index, CInt* from, CInt* to, ZString* label) @inline => c::r_mermaid_view_get_edge((c::Rid)self, index, from, to, (char**)label);

<* The size of the diagram in its own units (at the font size of the widget). *>
fn void MermaidView.get_diagram_size(self, float* width, float* height) @inline => c::r_mermaid_view_get_diagram_size((c::Rid)self, width, height);

fn void MermaidView.set_fit(self, MermaidFit fit) @inline => c::r_mermaid_view_set_fit((c::Rid)self, (c::RMermaidFit)fit);

fn MermaidFit MermaidView.get_fit(self) @inline => (MermaidFit)c::r_mermaid_view_get_fit((c::Rid)self);

<* A factor applied to the size of the diagram (1 by default; 0.25 to 8). *>
fn void MermaidView.set_zoom(self, float zoom) @inline => c::r_mermaid_view_set_zoom((c::Rid)self, zoom);

fn float MermaidView.get_zoom(self) @inline => c::r_mermaid_view_get_zoom((c::Rid)self);

<* The scale the diagram is drawn at: the zoom, and what the fit made of it. *>
fn float MermaidView.get_scale(self) @inline => c::r_mermaid_view_get_scale((c::Rid)self);

<*
 Writes the view as shown as a PNG file (the window is captured,
 Rwindow_capture). @return R_FALSE when the view is not in a shown
 window, the backend cannot capture, or the file cannot be written.
*>
fn bool MermaidView.save_png(self, ZString path) @inline => c::r_mermaid_view_save_png((c::Rid)self, (char*)path) != 0;

<* Writes the diagram as an SVG file, in the colors of the theme. *>
fn CInt MermaidView.save_svg(self, ZString path) @inline => c::r_mermaid_view_save_svg((c::Rid)self, (char*)path);

<*
 The diagram as an SVG document, to release with Rmemory_free.
 `size` receives its length in bytes, and may be NULL.
*>
fn ZString MermaidView.to_svg(self, usz* size) @inline => (ZString)c::r_mermaid_view_to_svg((c::Rid)self, size);

// ---- TreeTable

typedef TreeTable = inline Widget;

<* A new TreeTable (widget_create(WidgetType.TREE_TABLE)). *>
fn TreeTable tree_table_create() @inline => (TreeTable)c::r_widget_create(c::R_WIDGET_TREE_TABLE);

<*
 Adds a node at the end of the children of `parent` (0: the top
 level), with its cells separated by '|' as in Rtable_add_row (NULL:
 empty). @return The number naming the node (> 0), or 0 on error.
*>
fn CInt TreeTable.add_node(self, CInt parent, ZString cells) @inline => c::r_tree_table_add_node((c::Rid)self, parent, (char*)cells);

<* Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last). *>
fn CInt TreeTable.insert_node(self, CInt parent, CInt index, ZString cells) @inline => c::r_tree_table_insert_node((c::Rid)self, parent, index, (char*)cells);

<* Removes a node and every node under it. *>
fn void TreeTable.remove_node(self, CInt node) @inline => c::r_tree_table_remove_node((c::Rid)self, node);

<*
 Moves a node, with its subtree, among the children of `parent` at
 `index` (-1: last). A node cannot go under itself. @return R_TRUE when moved.
*>
fn bool TreeTable.move_node(self, CInt node, CInt parent, CInt index) @inline => c::r_tree_table_move_node((c::Rid)self, node, parent, index) != 0;

<* R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown. *>
fn bool TreeTable.is_node_valid(self, CInt node) @inline => c::r_tree_table_is_node_valid((c::Rid)self, node) != 0;

<* Stored nodes, shown or not (the root not counted). *>
fn CInt TreeTable.get_node_count(self) @inline => c::r_tree_table_get_node_count((c::Rid)self);

<* The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown. *>
fn CInt TreeTable.get_parent(self, CInt node) @inline => c::r_tree_table_get_parent((c::Rid)self, node);

<* Children of a node (0: the top-level nodes). Virtual: asks the application. *>
fn CInt TreeTable.get_child_count(self, CInt node) @inline => c::r_tree_table_get_child_count((c::Rid)self, node);

<* The child of a node at `index`, or 0. Virtual: asks the application. *>
fn CInt TreeTable.get_child(self, CInt node, CInt index) @inline => c::r_tree_table_get_child((c::Rid)self, node, index);

<* Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown. *>
fn CInt TreeTable.get_depth(self, CInt node) @inline => c::r_tree_table_get_depth((c::Rid)self, node);

<* The text of a cell of a stored node, shown or not. *>
fn void TreeTable.set_node_cell(self, CInt node, CInt column, ZString text) @inline => c::r_tree_table_set_node_cell((c::Rid)self, node, column, (char*)text);

<* The text of a cell of a node (virtual: asks the application). "" for none. *>
fn ZString TreeTable.get_node_cell(self, CInt node, CInt column) @inline => (ZString)c::r_tree_table_get_node_cell((c::Rid)self, node, column);

<* An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none. *>
fn void TreeTable.set_node_icon(self, CInt node, Id texture) @inline => c::r_tree_table_set_node_icon((c::Rid)self, node, (c::Rid)texture);

fn Id TreeTable.get_node_icon(self, CInt node) @inline => (Id)c::r_tree_table_get_node_icon((c::Rid)self, node);

<*
 A stored node shows a chevron before it has children
 (HasChildren="true"): opening it calls the expanded callback, where the
 application adds them (now, or later when they are loaded).
*>
fn void TreeTable.set_node_has_children(self, CInt node, CInt has_children) @inline => c::r_tree_table_set_node_has_children((c::Rid)self, node, has_children);

<* Opens or closes a node (a node inside a closed one keeps the state it is given). *>
fn void TreeTable.set_expanded(self, CInt node, bool expanded) @inline => c::r_tree_table_set_expanded((c::Rid)self, node, (CInt)expanded);

fn bool TreeTable.is_expanded(self, CInt node) @inline => c::r_tree_table_is_expanded((c::Rid)self, node) != 0;

<* Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it. *>
fn void TreeTable.expand_all(self, CInt node) @inline => c::r_tree_table_expand_all((c::Rid)self, node);

<* Closes a node and every node under it (0: the whole tree). *>
fn void TreeTable.collapse_all(self, CInt node) @inline => c::r_tree_table_collapse_all((c::Rid)self, node);

<* The node shown at a row, 0 for none. *>
fn CInt TreeTable.get_row_node(self, CInt row) @inline => c::r_tree_table_get_row_node((c::Rid)self, row);

<* The row a node is shown at, -1 when it is inside a closed node (or does not exist). *>
fn CInt TreeTable.get_node_row(self, CInt node) @inline => c::r_tree_table_get_node_row((c::Rid)self, node);

<* Opens the parents of a stored node and scrolls to it. *>
fn void TreeTable.reveal_node(self, CInt node) @inline => c::r_tree_table_reveal_node((c::Rid)self, node);

<* Reveals a node and makes it the selection (0: none); the selection callback is not called. *>
fn void TreeTable.select_node(self, CInt node) @inline => c::r_tree_table_select_node((c::Rid)self, node);

<* The node of the selected row (the last one clicked in multiple selection), 0 for none. *>
fn CInt TreeTable.get_selected_node(self) @inline => c::r_tree_table_get_selected_node((c::Rid)self);

<* Called when the user or the application opens or closes a node (lazy loading). *>
fn void TreeTable.set_expanded_callback(self, TreeTableExpandCallback callback, void* user_data) @inline => c::r_tree_table_set_expanded_callback((c::Rid)self, (c::RTreeTableExpandCallback)callback, user_data);

<*
 Makes the tree virtual: the stored nodes are removed and the
 application gives the tree with the callbacks, asked for the rows
 drawn only. `has_children` may be NULL (the count is asked then).
 `child_count` NULL makes the tree stored again, empty.
*>
fn void TreeTable.set_virtual(self, TreeTableChildCountCallback child_count, TreeTableChildCallback child, TreeTableHasChildrenCallback has_children, TreeTableNodeTextCallback cell_text, void* user_data) @inline => c::r_tree_table_set_virtual((c::Rid)self, (c::RTreeTableChildCountCallback)child_count, (c::RTreeTableChildCallback)child, (c::RTreeTableHasChildrenCallback)has_children, (c::RTreeTableNodeTextCallback)cell_text, user_data);

<* Virtual tree: the icons of the nodes. *>
fn void TreeTable.set_icon_callback(self, TreeTableNodeIconCallback callback, void* user_data) @inline => c::r_tree_table_set_icon_callback((c::Rid)self, (c::RTreeTableNodeIconCallback)callback, user_data);

<*
 Virtual tree: the children of `node` changed (0: anything, after a
 sort for instance). Their counts are asked again; the nodes that were
 open stay open, found again by their numbers.
*>
fn void TreeTable.refresh(self, CInt node) @inline => c::r_tree_table_refresh((c::Rid)self, node);

<* Vertical lines that join the children of a node (GuideLines="true"). *>
fn void TreeTable.set_guide_lines(self, bool visible) @inline => c::r_tree_table_set_guide_lines((c::Rid)self, (CInt)visible);

fn CInt TreeTable.get_guide_lines(self) @inline => c::r_tree_table_get_guide_lines((c::Rid)self);

<* Typing the first letters of a name goes to it (TypeSearch, on by default). *>
fn void TreeTable.set_type_search(self, bool enabled) @inline => c::r_tree_table_set_type_search((c::Rid)self, (CInt)enabled);

// ---- RichTextEditor

typedef RichTextEditor = inline Widget;

fn RichTextEditor rich_text_editor_create() @inline => (RichTextEditor)c::r_rich_text_editor_create();

<* Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown. *>
fn void RichTextEditor.set_markdown(self, ZString markdown) @inline => c::r_rich_text_editor_set_markdown((c::Rid)self, (char*)markdown);

<* The document as Markdown; set_markdown gives the same document back. Valid until the next call. *>
fn ZString RichTextEditor.get_markdown(self) @inline => (ZString)c::r_rich_text_editor_get_markdown((c::Rid)self);

<* Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html. *>
fn void RichTextEditor.set_html(self, ZString html) @inline => c::r_rich_text_editor_set_html((c::Rid)self, (char*)html);

<* The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call. *>
fn ZString RichTextEditor.get_html(self) @inline => (ZString)c::r_rich_text_editor_get_html((c::Rid)self);

<* Replaces the document with plain text: a paragraph per line. Clears the history. *>
fn void RichTextEditor.set_text(self, ZString text) @inline => c::r_rich_text_editor_set_text((c::Rid)self, (char*)text);

<* The text without its looks, a line per paragraph. Valid until the next call. *>
fn ZString RichTextEditor.get_text(self) @inline => (ZString)c::r_rich_text_editor_get_text((c::Rid)self);

<* Types plain text in place of the selection, as one step of the history (the changed callback is called). *>
fn void RichTextEditor.insert_text(self, ZString text) @inline => c::r_rich_text_editor_insert_text((c::Rid)self, (char*)text);

<* Puts HTML in place of the selection, as pasting it would (one step of the history). *>
fn void RichTextEditor.insert_html(self, ZString html) @inline => c::r_rich_text_editor_insert_html((c::Rid)self, (char*)html);

<* Puts Markdown in place of the selection (one step of the history). *>
fn void RichTextEditor.insert_markdown(self, ZString markdown) @inline => c::r_rich_text_editor_insert_markdown((c::Rid)self, (char*)markdown);

fn CInt RichTextEditor.get_paragraph_count(self) @inline => c::r_rich_text_editor_get_paragraph_count((c::Rid)self);

<* The text of a paragraph, without its looks. Valid until the next call. *>
fn ZString RichTextEditor.get_paragraph_text(self, CInt paragraph) @inline => (ZString)c::r_rich_text_editor_get_paragraph_text((c::Rid)self, paragraph);

fn RichTextBlock RichTextEditor.get_paragraph_block(self, CInt paragraph) @inline => (RichTextBlock)c::r_rich_text_editor_get_paragraph_block((c::Rid)self, paragraph);

<* How deep an item of a list is (0: not in another list). *>
fn CInt RichTextEditor.get_paragraph_indent(self, CInt paragraph) @inline => c::r_rich_text_editor_get_paragraph_indent((c::Rid)self, paragraph);

<* The looks (RRichTextStyle) of the character at `offset` of a paragraph. *>
fn uint RichTextEditor.get_style_at(self, CInt paragraph, CInt offset) @inline => c::r_rich_text_editor_get_style_at((c::Rid)self, paragraph, offset);

<* Selects from the anchor to the caret (equal: no selection, the caret there). *>
fn void RichTextEditor.set_selection(self, CInt anchor_paragraph, CInt anchor_offset, CInt caret_paragraph, CInt caret_offset) @inline => c::r_rich_text_editor_set_selection((c::Rid)self, anchor_paragraph, anchor_offset, caret_paragraph, caret_offset);

fn void RichTextEditor.get_selection(self, CInt* anchor_paragraph, CInt* anchor_offset, CInt* caret_paragraph, CInt* caret_offset) @inline => c::r_rich_text_editor_get_selection((c::Rid)self, anchor_paragraph, anchor_offset, caret_paragraph, caret_offset);

fn void RichTextEditor.select_all(self) @inline => c::r_rich_text_editor_select_all((c::Rid)self);

<* The selected text, without its looks. Valid until the next call. *>
fn ZString RichTextEditor.get_selected_text(self) @inline => (ZString)c::r_rich_text_editor_get_selected_text((c::Rid)self);

<*
 Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
 over the selection; with no selection, for what is typed next at the
 caret.
*>
fn void RichTextEditor.set_style(self, uint style, bool enabled) @inline => c::r_rich_text_editor_set_style((c::Rid)self, style, (CInt)enabled);

<* Turns a look off where all the selection has it, else on (Ctrl+B...). *>
fn void RichTextEditor.toggle_style(self, uint style) @inline => c::r_rich_text_editor_toggle_style((c::Rid)self, style);

<*
 The looks the whole selection has (with no selection: those
 that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
*>
fn uint RichTextEditor.get_style(self) @inline => c::r_rich_text_editor_get_style((c::Rid)self);

<* Makes the paragraphs of the selection of a kind. Lines of code lose their looks. *>
fn void RichTextEditor.set_block(self, RichTextBlock block) @inline => c::r_rich_text_editor_set_block((c::Rid)self, (c::RRichTextBlock)block);

<* The kind of the paragraph of the caret. *>
fn RichTextBlock RichTextEditor.get_block(self) @inline => (RichTextBlock)c::r_rich_text_editor_get_block((c::Rid)self);

<* Indents (`levels` > 0) or outdents the items of lists of the selection (Tab, Shift+Tab). *>
fn void RichTextEditor.indent(self, CInt levels) @inline => c::r_rich_text_editor_indent((c::Rid)self, levels);

<*
 Makes the selection a link to `url` (NULL or "": no link any
 more). With no selection: the link the caret is in; outside of any, the
 address is typed as a link.
*>
fn void RichTextEditor.set_link(self, ZString url) @inline => c::r_rich_text_editor_set_link((c::Rid)self, (char*)url);

<* The address of the link at the caret (or at the start of the selection), NULL when there is none. *>
fn ZString RichTextEditor.get_link(self) @inline => (ZString)c::r_rich_text_editor_get_link((c::Rid)self);

<* Opens the bar where the address of the link of the selection is typed (Ctrl+K). *>
fn void RichTextEditor.edit_link(self) @inline => c::r_rich_text_editor_edit_link((c::Rid)self);

fn CInt RichTextEditor.undo(self) @inline => c::r_rich_text_editor_undo((c::Rid)self);

fn CInt RichTextEditor.redo(self) @inline => c::r_rich_text_editor_redo((c::Rid)self);

fn bool RichTextEditor.can_undo(self) @inline => c::r_rich_text_editor_can_undo((c::Rid)self) != 0;

fn bool RichTextEditor.can_redo(self) @inline => c::r_rich_text_editor_can_redo((c::Rid)self) != 0;

fn void RichTextEditor.clear_history(self) @inline => c::r_rich_text_editor_clear_history((c::Rid)self);

<* The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly. *>
fn void RichTextEditor.set_read_only(self, bool read_only) @inline => c::r_rich_text_editor_set_read_only((c::Rid)self, (CInt)read_only);

fn bool RichTextEditor.is_read_only(self) @inline => c::r_rich_text_editor_is_read_only((c::Rid)self) != 0;

<* Text shown while the document is empty. XML: Placeholder. *>
fn void RichTextEditor.set_placeholder(self, ZString text) @inline => c::r_rich_text_editor_set_placeholder((c::Rid)self, (char*)text);

<* Shows or hides the toolbar (shown by default). XML: Toolbar. *>
fn void RichTextEditor.set_toolbar(self, bool visible) @inline => c::r_rich_text_editor_set_toolbar((c::Rid)self, (CInt)visible);

fn CInt RichTextEditor.get_toolbar(self) @inline => c::r_rich_text_editor_get_toolbar((c::Rid)self);

<* Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts. *>
fn void RichTextEditor.set_markdown_shortcuts(self, bool enabled) @inline => c::r_rich_text_editor_set_markdown_shortcuts((c::Rid)self, (CInt)enabled);

<* Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage. *>
fn void RichTextEditor.set_spell_check(self, bool enabled) @inline => c::r_rich_text_editor_set_spell_check((c::Rid)self, (CInt)enabled);

fn void RichTextEditor.set_spell_language(self, ZString language) @inline => c::r_rich_text_editor_set_spell_language((c::Rid)self, (char*)language);

<* The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize. *>
fn void RichTextEditor.set_font(self, Id font, float size) @inline => c::r_rich_text_editor_set_font((c::Rid)self, (c::Rid)font, size);

<* Scrolls so that the caret is seen. *>
fn void RichTextEditor.scroll_to_caret(self) @inline => c::r_rich_text_editor_scroll_to_caret((c::Rid)self);

fn void RichTextEditor.set_changed_callback(self, RichTextChangedCallback callback, void* user_data) @inline => c::r_rich_text_editor_set_changed_callback((c::Rid)self, (c::RRichTextChangedCallback)callback, user_data);

<* Called when the selection or the caret moved (to update a toolbar of the application). *>
fn void RichTextEditor.set_selection_callback(self, RichTextChangedCallback callback, void* user_data) @inline => c::r_rich_text_editor_set_selection_callback((c::Rid)self, (c::RRichTextChangedCallback)callback, user_data);

fn void RichTextEditor.set_link_callback(self, RichTextLinkCallback callback, void* user_data) @inline => c::r_rich_text_editor_set_link_callback((c::Rid)self, (c::RRichTextLinkCallback)callback, user_data);

// ---- VideoView

typedef VideoView = inline Widget;

<*
 VideoView: the picture of a media player, fitted in the widget as an
 Image (Rvideo_view_set_stretch), with controls over it when asked:
 play / pause, the time, a bar to go anywhere in it, the sound and its
 loudness, and full screen when the application handles it. The
 keyboard: Space or K plays and pauses, Left / Right go 5 seconds back
 and forth, Home / End to the start and the end, Up / Down change the
 loudness, M turns the sound off and on. A sound without picture shows
 its name. Where media cannot be played (Rmedia_is_supported) it shows
 why.

 The action of the widget (Rwidget_set_action, OnChanged in XML) is
 fired each time its state changes.
*>
fn VideoView video_view_create() @inline => (VideoView)c::r_video_view_create();

<* Returns Its player, for every Rmedia_player_* function (they also take the VideoView itself). *>
fn Id VideoView.get_player(self) @inline => (Id)c::r_video_view_get_player((c::Rid)self);

<* Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays. *>
fn CInt VideoView.load_file(self, ZString path) @inline => c::r_video_view_load_file((c::Rid)self, (char*)path);

fn CInt VideoView.load_url(self, ZString url) @inline => c::r_video_view_load_url((c::Rid)self, (char*)url);

<* R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE. *>
fn void VideoView.set_autoplay(self, CInt autoplay) @inline => c::r_video_view_set_autoplay((c::Rid)self, autoplay);

fn CInt VideoView.get_autoplay(self) @inline => c::r_video_view_get_autoplay((c::Rid)self);

<* How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it. *>
fn void VideoView.set_stretch(self, Stretch stretch) @inline => c::r_video_view_set_stretch((c::Rid)self, (c::RStretch)stretch);

fn Stretch VideoView.get_stretch(self) @inline => (Stretch)c::r_video_view_get_stretch((c::Rid)self);

<*
 R_TRUE shows the controls over the bottom of the picture (XML
 Controls): always while it does not play, while the pointer moves
 over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
*>
fn void VideoView.set_controls(self, bool shown) @inline => c::r_video_view_set_controls((c::Rid)self, (CInt)shown);

fn CInt VideoView.get_controls(self) @inline => c::r_video_view_get_controls((c::Rid)self);

<* Returns R_TRUE while the controls are shown (they hide while it plays). *>
fn bool VideoView.are_controls_visible(self) @inline => c::r_video_view_are_controls_visible((c::Rid)self) != 0;

<*
 The controls get a full screen button, which calls this with
 the state asked for: the application gives the view the room (hides
 what is around it, makes its window fill the screen) and the button
 shows the way back. NULL removes the button.
*>
fn void VideoView.set_fullscreen_callback(self, VideoViewFullscreenCallback callback, void* user_data) @inline => c::r_video_view_set_fullscreen_callback((c::Rid)self, (c::RVideoViewFullscreenCallback)callback, user_data);

<* The state the button shows (also set by its clicks). *>
fn void VideoView.set_fullscreen(self, CInt fullscreen) @inline => c::r_video_view_set_fullscreen((c::Rid)self, fullscreen);

fn bool VideoView.is_fullscreen(self) @inline => c::r_video_view_is_fullscreen((c::Rid)self) != 0;

// ---- LottieView

typedef LottieView = inline Widget;

<* A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file). *>
fn LottieView lottie_view_create() @inline => (LottieView)c::r_lottie_view_create();

<*
 Loads a Lottie file (.json) and plays it from its start unless
 autoplay is off. XML: Source (relative to the XML file).
 Returns R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
*>
fn bool LottieView.load_file(self, ZString path) @inline => c::r_lottie_view_load_file((c::Rid)self, (char*)path) != 0;

<* Loads a Lottie animation held in memory (the JSON text, `size` bytes). @return R_FALSE as Rlottie_view_load_file. *>
fn bool LottieView.load_data(self, void* data, usz size) @inline => c::r_lottie_view_load_data((c::Rid)self, data, size) != 0;

<* R_TRUE when the view holds an animation. *>
fn bool LottieView.is_loaded(self) @inline => c::r_lottie_view_is_loaded((c::Rid)self) != 0;

<* Returns Why the last load failed (with the byte of the JSON where it went wrong), or "". *>
fn ZString LottieView.get_error(self) @inline => (ZString)c::r_lottie_view_get_error((c::Rid)self);

<* Returns The name the file gives the animation ("nm"), or "". *>
fn ZString LottieView.get_name(self) @inline => (ZString)c::r_lottie_view_get_name((c::Rid)self);

<* Plays from the frame it is on (from the start of its segment again when it had completed). *>
fn void LottieView.play(self) @inline => c::r_lottie_view_play((c::Rid)self);

<* Stops on the frame it is on. *>
fn void LottieView.pause(self) @inline => c::r_lottie_view_pause((c::Rid)self);

<* Stops and goes back to the start of its segment (its end, played backwards). *>
fn void LottieView.stop(self) @inline => c::r_lottie_view_stop((c::Rid)self);

fn bool LottieView.is_playing(self) @inline => c::r_lottie_view_is_playing((c::Rid)self) != 0;

<* R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay. *>
fn void LottieView.set_autoplay(self, CInt autoplay) @inline => c::r_lottie_view_set_autoplay((c::Rid)self, autoplay);

<* Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame. *>
fn void LottieView.set_frame(self, double frame) @inline => c::r_lottie_view_set_frame((c::Rid)self, frame);

fn double LottieView.get_frame(self) @inline => c::r_lottie_view_get_frame((c::Rid)self);

<* Shows the frame at `progress` (0..1) of its segment. XML: Progress. *>
fn void LottieView.set_progress(self, double progress) @inline => c::r_lottie_view_set_progress((c::Rid)self, progress);

fn double LottieView.get_progress(self) @inline => c::r_lottie_view_get_progress((c::Rid)self);

<* R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop. *>
fn void LottieView.set_loop(self, CInt loop) @inline => c::r_lottie_view_set_loop((c::Rid)self, loop);

fn CInt LottieView.get_loop(self) @inline => c::r_lottie_view_get_loop((c::Rid)self);

<* Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed. *>
fn void LottieView.set_speed(self, float speed) @inline => c::r_lottie_view_set_speed((c::Rid)self, speed);

fn float LottieView.get_speed(self) @inline => c::r_lottie_view_get_speed((c::Rid)self);

<*
 Plays only the frames from `from_frame` to `to_frame` (an intro,
 then a loop of its middle). `to_frame` <= `from_frame` plays the whole
 animation again. XML: Segment="from, to".
*>
fn void LottieView.set_segment(self, double from_frame, double to_frame) @inline => c::r_lottie_view_set_segment((c::Rid)self, from_frame, to_frame);

fn void LottieView.get_segment(self, double* from_frame, double* to_frame) @inline => c::r_lottie_view_get_segment((c::Rid)self, from_frame, to_frame);

<* Returns The frames of the animation (its end frame); 0 without an animation. *>
fn double LottieView.get_frame_count(self) @inline => c::r_lottie_view_get_frame_count((c::Rid)self);

<* Returns The frames per second of the animation. *>
fn float LottieView.get_frame_rate(self) @inline => c::r_lottie_view_get_frame_rate((c::Rid)self);

<* Returns The seconds one play of the whole animation lasts at speed 1. *>
fn double LottieView.get_duration(self) @inline => c::r_lottie_view_get_duration((c::Rid)self);

<* The size of the animation, in its units (the size the view asks for unless it is given one). *>
fn void LottieView.get_size(self, float* width, float* height) @inline => c::r_lottie_view_get_size((c::Rid)self, width, height);

<* How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch. *>
fn void LottieView.set_stretch(self, Stretch stretch) @inline => c::r_lottie_view_set_stretch((c::Rid)self, (c::RStretch)stretch);

fn void LottieView.set_callback(self, LottieCallback callback, void* user_data) @inline => c::r_lottie_view_set_callback((c::Rid)self, (c::RLottieCallback)callback, user_data);

<*
 Draws a frame of its animation into tightly packed RGBA8 pixels,
 fitted in `width` x `height` (at most 4096 each), whatever the view
 shows: a texture of the application, a test.
 Returns The pixels, to release with Rpixels_free; NULL without an animation.
*>
fn char* LottieView.render(self, double frame, CInt width, CInt height) @inline => c::r_lottie_view_render((c::Rid)self, frame, width, height);

// ---- Window

typedef Window = inline Id;

fn void Window.get_frame_stats(self, FrameStats* stats) @inline => c::r_window_get_frame_stats((c::Rid)self, (c::RFrameStats*)stats);

<* Opens a top-level window. *>
fn Window window_create(ZString title, CInt width, CInt height, WindowFlags flags) @inline => (Window)c::r_window_create((char*)title, width, height, (c::Ruint)flags);

<* Closes a window and deletes its content widgets. *>
fn void Window.destroy(self) @inline => c::r_window_destroy((c::Rid)self);

fn bool Window.is_valid(self) @inline => c::r_window_is_valid((c::Rid)self) != 0;

<*
 Number of windows of the application: every window made with
 Rwindow_create or from XML that is not destroyed yet, the hidden ones,
 the splash screen, owned windows (Rwindow_set_owner), the floating
 windows of dock areas and a window Raven opened to show a dialog
 included. The window of an inspector (Rwindow_get_inspector) and the
 one that shows an island in the camera housing are not counted: they
 belong to their window. A window is no longer counted from the moment
 it starts to be destroyed (Rwindow_destroy, closed, or with its
 owner). Menus, lists and popups are inside their window
 (Rwindow_get_popup_count).
*>
alias window_get_count = c::r_window_get_count;

<*
 Returns The index-th window, from 0 to Rwindow_get_count() - 1, in the
 order they were created; R_INVALID_ID out of range. Destroying a window
 moves the ones after it down, and takes the windows it owns with it:
 to destroy several, read the handles first, then destroy the ones that
 are still valid (Rwindow_is_valid).
*>
fn Window window_get_at(CInt index) @inline => (Window)c::r_window_get_at(index);

<*
 Sets the root widget of the window. The window takes ownership of
 the widget; the previous content is deleted.
*>
fn void Window.set_content(self, Id widget) @inline => c::r_window_set_content((c::Rid)self, (c::Rid)widget);

fn Widget Window.get_content(self) @inline => (Widget)c::r_window_get_content((c::Rid)self);

fn void Window.set_title(self, ZString title) @inline => c::r_window_set_title((c::Rid)self, (char*)title);

fn ZString Window.get_title(self) @inline => (ZString)c::r_window_get_title((c::Rid)self);

fn void Window.set_size(self, CInt width, CInt height) @inline => c::r_window_set_size((c::Rid)self, width, height);

fn void Window.get_size(self, CInt* width, CInt* height) @inline => c::r_window_get_size((c::Rid)self, width, height);

<*
 The part of the window the system covers (status bar, notch,
 home indicator, navigation bar), in logical units. The content of the
 window is laid out inside it already. All 0 on desktop.
*>
fn void Window.get_safe_area(self, Insets* insets) @inline => c::r_window_get_safe_area((c::Rid)self, (c::RInsets*)insets);

<*
 The part of the window the on-screen keyboard covers (only
 `bottom` is set), in logical units; 0 when it is hidden or there is
 none (desktop). The content is laid out above it already, and the
 field that has the focus is scrolled into view above it, by the
 ScrollBoxes that hold it, when the keyboard comes or changes height,
 when the window turns, and when another field takes the focus.
*>
fn void Window.get_keyboard_area(self, Insets* insets) @inline => c::r_window_get_keyboard_area((c::Rid)self, (c::RInsets*)insets);

<* Called when the on-screen keyboard appears, changes height or goes away (mobile). NULL removes it. *>
fn void Window.set_keyboard_callback(self, KeyboardCallback callback, void* user_data) @inline => c::r_window_set_keyboard_callback((c::Rid)self, (c::RKeyboardCallback)callback, user_data);

<* No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away. *>
fn void Window.clear_focus(self) @inline => c::r_window_clear_focus((c::Rid)self);

fn void Window.set_back_callback(self, BackCallback callback, void* user_data) @inline => c::r_window_set_back_callback((c::Rid)self, (c::RBackCallback)callback, user_data);

<*
 R_TRUE while the application has somewhere to go back to (a page
 under the one shown). Android 13 and later ask for Back only while the
 window wants it (predictive back): at the root page the system handles
 Back itself and animates back to the home screen. Default R_FALSE.
*>
fn void Window.set_back_enabled(self, bool enabled) @inline => c::r_window_set_back_enabled((c::Rid)self, (CInt)enabled);

<* Returns R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so. *>
fn bool Window.wants_back(self) @inline => c::r_window_wants_back((c::Rid)self) != 0;

fn void Window.set_min_size(self, CInt width, CInt height) @inline => c::r_window_set_min_size((c::Rid)self, width, height);

fn void Window.set_position(self, CInt x, CInt y) @inline => c::r_window_set_position((c::Rid)self, x, y);

fn void Window.get_position(self, CInt* x, CInt* y) @inline => c::r_window_get_position((c::Rid)self, x, y);

<* Size of the drawable area in pixels. *>
fn void Window.get_framebuffer_size(self, CInt* width, CInt* height) @inline => c::r_window_get_framebuffer_size((c::Rid)self, width, height);

<* Returns Pixels per logical unit (monitor scale x global UI scale). *>
fn float Window.get_scale(self) @inline => c::r_window_get_scale((c::Rid)self);

fn void Window.show(self) @inline => c::r_window_show((c::Rid)self);

fn void Window.hide(self) @inline => c::r_window_hide((c::Rid)self);

<*
 Shows the window in front of the others with the keyboard, and
 makes the application the active one. Rwindow_show alone does not take
 the keyboard from another application (a prompt that appears while the
 user types elsewhere); this is for a window the user just asked for (a
 card opened from a tray icon). Where the system has no such request,
 the same as Rwindow_show.
*>
fn void Window.focus(self) @inline => c::r_window_focus((c::Rid)self);

fn void Window.maximize(self) @inline => c::r_window_maximize((c::Rid)self);

fn void Window.minimize(self) @inline => c::r_window_minimize((c::Rid)self);

fn void Window.restore(self) @inline => c::r_window_restore((c::Rid)self);

fn bool Window.is_maximized(self) @inline => c::r_window_is_maximized((c::Rid)self) != 0;

fn bool Window.is_minimized(self) @inline => c::r_window_is_minimized((c::Rid)self) != 0;

<* Returns R_TRUE while the window is the one the user is working in. *>
fn bool Window.is_active(self) @inline => c::r_window_is_active((c::Rid)self) != 0;

<*
 Asks to close the window, as the close button of its title bar
 does: the close callback is asked first and may refuse.
*>
fn void Window.close(self) @inline => c::r_window_close((c::Rid)self);

<*
 Custom headers. Call these from a mouse-down handler, while the left
 button is held: the window follows the pointer until the button is
 released (the widget does not receive the release). A
 R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
 it by themselves.
*>
fn void Window.begin_move(self) @inline => c::r_window_begin_move((c::Rid)self);

fn void Window.begin_resize(self, WindowEdge edge) @inline => c::r_window_begin_resize((c::Rid)self, (c::RWindowEdge)edge);

<*
 Icon of the window (title bar, task bar), from tightly packed
 RGBA8 pixels; NULL goes back to the default: on Windows the first icon
 of the executable, when it has one. Windows and X11.
*>
fn void Window.set_icon(self, char* rgba, CInt width, CInt height) @inline => c::r_window_set_icon((c::Rid)self, rgba, width, height);

fn void Window.set_clear_color(self, float r, float g, float b, float a) @inline => c::r_window_set_clear_color((c::Rid)self, r, g, b, a);

<*
 Image drawn behind the content, scaled to cover the window:
 what the glass of a glass theme looks through. R_INVALID_ID removes it.
*>
fn void Window.set_background(self, Id texture) @inline => c::r_window_set_background((c::Rid)self, (c::Rid)texture);

<*
 Chooses what shows behind a window created with
 R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
 R_BACKDROP_NONE the window is not cleared with its color and the
 wallpaper of the theme is not drawn: only what the widgets draw hides
 the screen. In XML: <Window Backdrop="Blur">.
 Returns R_TRUE when the window system does it; R_FALSE (the window
 then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
*>
fn bool Window.set_backdrop(self, Backdrop backdrop) @inline => c::r_window_set_backdrop((c::Rid)self, (c::RBackdrop)backdrop) != 0;

fn Backdrop Window.get_backdrop(self) @inline => (Backdrop)c::r_window_get_backdrop((c::Rid)self);

<*
 Gives the window a theme of its own, by name ("Dark",
 "WindowsLight", or a theme of Rtheme_load): everything inside it (its
 content, its island, its menus, lists and dialogs, its background) is
 drawn with that theme, while the other windows keep the one of the
 application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
 In XML: <Window Theme="...">.
 Returns R_FALSE, after reporting an error, when no theme has that name.
*>
fn void? Window.set_theme(self, ZString name)
{
	if (!c::r_window_set_theme((c::Rid)self, (char*)name)) return last_fault()~;
}

<* Returns Name of the theme the window is drawn with (the one of the application when it has none of its own). *>
fn ZString Window.get_theme(self) @inline => (ZString)c::r_window_get_theme((c::Rid)self);

<* Returns R_TRUE when the window has a theme of its own (Rwindow_set_theme). *>
fn bool Window.has_own_theme(self) @inline => c::r_window_has_own_theme((c::Rid)self) != 0;

<*
 Opacity of the whole window, its frame included, from 0 to 1:
 a window that fades, a tool that lets what is under it show.
 Returns R_FALSE when the window system cannot do it.
*>
fn bool Window.set_opacity(self, float opacity) @inline => c::r_window_set_opacity((c::Rid)self, opacity) != 0;

fn float Window.get_opacity(self) @inline => c::r_window_get_opacity((c::Rid)self);

<*
 Keeps the window above the other windows (splash screens, tools).
 Returns R_FALSE when the window system cannot do it.
*>
fn bool Window.set_topmost(self, bool topmost) @inline => c::r_window_set_topmost((c::Rid)self, (CInt)topmost) != 0;

<*
 Gives the window an owner (a tool window or an inspector of the
 main window): it stays above its owner, has no button of its own in the
 taskbar, is minimized and restored with it (where the window system
 does it: Windows, X11), and is destroyed with it (everywhere: Raven
 destroys the windows a window owns before the window). R_INVALID_ID
 gives the window back its independence.
 Returns R_FALSE when the window system cannot keep the window with its
 owner (it is still destroyed with it), or when the owner is not valid
 or is owned by the window (nothing is changed then).
*>
fn bool Window.set_owner(self, Id owner) @inline => c::r_window_set_owner((c::Rid)self, (c::Rid)owner) != 0;

<* Returns The owner of the window (Rwindow_set_owner), or R_INVALID_ID. *>
fn Id Window.get_owner(self) @inline => (Id)c::r_window_get_owner((c::Rid)self);

<*
 Picture in picture: the window becomes a small floating window
 that stays above the other windows, on every desktop (every space of
 macOS, over the applications in full screen too), in a corner of the
 work area of its monitor. It loses its title bar where the system
 allows: the empty parts of its content move it, its edges resize it,
 and its size keeps the proportions it was given. Leaving it gives back
 the size, place, frame and state the window had.

 Raven does not add a button to leave it: the content shows one, with
 the built-in action "window.picture_in_picture" (it goes in and out).
 Returns R_FALSE when the window system cannot keep a window above the
 others (Wayland): the window is left as it is.
*>
fn bool Window.set_picture_in_picture(self, bool enabled) @inline => c::r_window_set_picture_in_picture((c::Rid)self, (CInt)enabled) != 0;

fn bool Window.is_picture_in_picture(self) @inline => c::r_window_is_picture_in_picture((c::Rid)self) != 0;

<*
 Size (logical units) and corner of the window in picture in
 picture, for the next time it goes in (now, when it is in). 0, 0 (the
 default): 320 wide, with the proportions the content has when it goes
 in. The proportions of width / height are kept while the user resizes.
*>
fn void Window.set_picture_in_picture_layout(self, CInt width, CInt height, PictureInPictureCorner corner) @inline => c::r_window_set_picture_in_picture_layout((c::Rid)self, width, height, (c::RPictureInPictureCorner)corner);

<* Centers the window on the work area of its monitor (no task bar). *>
fn void Window.center(self) @inline => c::r_window_center((c::Rid)self);

<*
 Shows (R_TRUE) or hides (R_FALSE) the inspector of the window: a
 window beside it that lists its widgets as a tree, says what the
 selected one is (type, name, classes, place and size in the window,
 desired size, constraints, slot, visibility, state, style, action,
 children) and what the last frame cost (layout, paint and render
 times, widgets, instances, draw calls). The selected widget is
 outlined in the window, with its type and size. "Pick" selects the
 next widget clicked in the window (that click goes to the inspector
 only). It follows the window as it changes; closing it hides it, and
 it goes with the window. Nothing opens it but this function.
*>
fn void Window.set_inspector(self, bool shown) @inline => c::r_window_set_inspector((c::Rid)self, (CInt)shown);

fn bool Window.is_inspector_shown(self) @inline => c::r_window_is_inspector_shown((c::Rid)self) != 0;

<* Returns The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden. *>
fn Id Window.get_inspector(self) @inline => (Id)c::r_window_get_inspector((c::Rid)self);

<* Returns R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML). *>
fn bool Window.is_splash_screen(self) @inline => c::r_window_is_splash_screen((c::Rid)self) != 0;

<* Asks for a new frame even if no widget changed. Thread-safe. *>
fn void Window.request_redraw(self) @inline => c::r_window_request_redraw((c::Rid)self);

<* R_TRUE redraws the window every frame (games, live viewports). *>
fn void Window.set_continuous_redraw(self, bool enabled) @inline => c::r_window_set_continuous_redraw((c::Rid)self, (CInt)enabled);

fn void Window.set_close_callback(self, WindowCloseCallback callback, void* user_data) @inline => c::r_window_set_close_callback((c::Rid)self, (c::RWindowCloseCallback)callback, user_data);

fn void Window.set_resize_callback(self, WindowResizeCallback callback, void* user_data) @inline => c::r_window_set_resize_callback((c::Rid)self, (c::RWindowResizeCallback)callback, user_data);

<*
 Takes what is dropped on the window from other applications,
 where no widget takes it (Rwidget_set_drop_callback). NULL removes it.
*>
fn void Window.set_drop_callback(self, DropCallback callback, void* user_data) @inline => c::r_window_set_drop_callback((c::Rid)self, (c::RDropCallback)callback, user_data);

fn void Window.set_user_handle(self, void* handle) @inline => c::r_window_set_user_handle((c::Rid)self, handle);

fn void* Window.get_user_handle(self) @inline => c::r_window_get_user_handle((c::Rid)self);

<* Fills `native` with the OS handles of the window. *>
fn CInt Window.get_native_handle(self, NativeWindow* native) @inline => c::r_window_get_native_handle((c::Rid)self, (c::RNativeWindow*)native);

<*
 Reads back the last rendered frame as tightly packed RGBA8 pixels.
 Blocks until the frame is rendered. Free the result with Rpixels_free.
 The alpha is 255, except for a window that is seen through
 (R_WINDOW_TRANSPARENT): its pixels are then premultiplied by their
 alpha, as the window system receives them.
 Returns NULL when the backend cannot capture.
*>
fn char* Window.capture(self, CInt* width, CInt* height) @inline => c::r_window_capture((c::Rid)self, width, height);

<* Widget that has the keyboard focus in the window, or R_INVALID_ID. *>
fn Widget Window.get_focused_widget(self) @inline => (Widget)c::r_window_get_focused_widget((c::Rid)self);

<* Deepest widget under the cursor, or R_INVALID_ID. *>
fn Widget Window.get_hovered_widget(self) @inline => (Widget)c::r_window_get_hovered_widget((c::Rid)self);

fn void Window.get_mouse_position(self, float* x, float* y) @inline => c::r_window_get_mouse_position((c::Rid)self, x, y);

<*
 Inject input as if it came from the OS. Positions are in logical units.
 Useful for automated tests, replays and when Raven is driven by a host
 application.
*>
fn void Window.inject_mouse_move(self, float x, float y) @inline => c::r_window_inject_mouse_move((c::Rid)self, x, y);

fn void Window.inject_mouse_button(self, MouseButton button, bool pressed) @inline => c::r_window_inject_mouse_button((c::Rid)self, (c::RMouseButton)button, (CInt)pressed);

fn void Window.inject_mouse_wheel(self, float wheel_x, float wheel_y) @inline => c::r_window_inject_mouse_wheel((c::Rid)self, wheel_x, wheel_y);

fn void Window.inject_key(self, Key key, bool pressed, Modifier modifiers) @inline => c::r_window_inject_key((c::Rid)self, (c::RKey)key, (CInt)pressed, (c::Ruint)modifiers);

fn void Window.inject_text(self, ZString text) @inline => c::r_window_inject_text((c::Rid)self, (char*)text);

<*
 The text an input method is composing (preedit: Chinese,
 Japanese, Korean, dead keys), as the platforms send it. The focused
 TextInput, SpinBox or TextEditor shows it at its caret, underlined, in
 place of its selection, but it is not in its text and no changed
 callback runs. [selection_start, selection_end) are bytes of `text`:
 the part the input method works on (underlined thicker), or the caret
 when they are equal; -1 is the end of `text`. NULL or "" ends the
 composition without typing anything (cancel). The committed text comes
 through Rwindow_inject_text, which ends the composition too, and so
 does a change of focus. Ignored when the focus takes no text.
*>
fn void Window.inject_composition(self, ZString text, CInt selection_start, CInt selection_end) @inline => c::r_window_inject_composition((c::Rid)self, (char*)text, selection_start, selection_end);

<*
 A drag from another application moves over the window
 (`inside` R_TRUE) or leaves it.
 Returns R_TRUE when a drop at this position would be accepted.
*>
fn bool Window.inject_drag(self, float x, float y, bool inside) @inline => c::r_window_inject_drag((c::Rid)self, x, y, (CInt)inside) != 0;

<* Drops files and / or text at a position. Returns R_TRUE when a target took them. *>
fn CInt Window.inject_drop(self, float x, float y, ZString* paths, CInt path_count, ZString text) @inline => c::r_window_inject_drop((c::Rid)self, x, y, (char**)paths, path_count, (char*)text);

<*
 The end of the drag out of the window that the window system
 holds (Rdrag_begin_external), as it reports it: `operation` is what the
 target did (an RDragOperation). Returns R_FALSE when no such drag is in
 progress.
*>
fn CInt Window.inject_drag_end(self, DragOperation operation) @inline => c::r_window_inject_drag_end((c::Rid)self, (c::RDragOperation)operation);

<* Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it. *>
fn CInt Window.inject_back(self) @inline => c::r_window_inject_back((c::Rid)self);

<* R_TRUE while the key is held down in the window (cleared when the window loses the keyboard). *>
fn bool Window.is_key_down(self, Key key) @inline => c::r_window_is_key_down((c::Rid)self, (c::RKey)key) != 0;

<* R_TRUE while the mouse button is held down over (or captured by) the window. *>
fn bool Window.is_mouse_button_down(self, MouseButton button) @inline => c::r_window_is_mouse_button_down((c::Rid)self, (c::RMouseButton)button) != 0;

<* Modifiers (RModifier) of the last input event. *>
fn Modifier Window.get_modifiers(self) @inline => (Modifier)c::r_window_get_modifiers((c::Rid)self);

<* R_TRUE while the pointer is over the client area. *>
fn bool Window.is_mouse_inside(self) @inline => c::r_window_is_mouse_inside((c::Rid)self) != 0;

<* R_TRUE when the keyboard focus is in a text input, spin box or text editor. *>
fn bool Window.wants_text_input(self) @inline => c::r_window_wants_text_input((c::Rid)self) != 0;

<* The kind of the focused text input; R_FALSE when there is none. *>
fn CInt Window.get_text_input_info(self, TextInputInfo* info) @inline => c::r_window_get_text_input_info((c::Rid)self, (c::RTextInputInfo*)info);

<* Its text (UTF-8), valid until it changes; NULL when there is none. *>
fn ZString Window.get_text_input_text(self) @inline => (ZString)c::r_window_get_text_input_text((c::Rid)self);

<* Its selection: start == end is the caret. R_FALSE when there is none. *>
fn CInt Window.get_text_input_selection(self, CInt* start, CInt* end) @inline => c::r_window_get_text_input_selection((c::Rid)self, start, end);

<* Selects bytes [start, end) of it (end before start puts the caret at end). *>
fn CInt Window.set_text_input_selection(self, CInt start, CInt end) @inline => c::r_window_set_text_input_selection((c::Rid)self, start, end);

<*
 Replaces bytes [start, end) of it with `text` and puts the caret
 after it, as typing would (the changed callback runs; MaxLength
 applies). R_FALSE when there is none or it is read-only.
*>
fn CInt Window.replace_text_input(self, CInt start, CInt end, ZString text) @inline => c::r_window_replace_text_input((c::Rid)self, start, end, (char*)text);

<*
 The composition of the input method in progress (UTF-8, valid
 until it changes) and its selection in bytes; NULL when there is none.
 Any output pointer may be NULL.
*>
fn ZString Window.get_text_composition(self, CInt* selection_start, CInt* selection_end) @inline => (ZString)c::r_window_get_text_composition((c::Rid)self, selection_start, selection_end);

<* R_TRUE while a menu, list or dialog is open over the window. *>
fn bool Window.has_popup(self) @inline => c::r_window_has_popup((c::Rid)self) != 0;

<*
 Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
 Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
 outputs when there is no visible editable caret, the window is inactive, or focus changed
 since painting. Any output pointer may be NULL. While an input method
 composes, it is the caret inside the composition: where its candidate
 window goes.
*>
fn CInt Window.get_text_input_rect(self, CInt* x, CInt* y, CInt* width, CInt* height) @inline => c::r_window_get_text_input_rect((c::Rid)self, x, y, width, height);

<* Returns Number of open in-window popups (menus, combo lists, pickers), bottom to top. *>
fn CInt Window.get_popup_count(self) @inline => c::r_window_get_popup_count((c::Rid)self);

<* Returns Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range. *>
fn Id Window.get_popup(self, CInt index) @inline => (Id)c::r_window_get_popup((c::Rid)self, index);

<* R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE. *>
fn void Window.set_tab_navigation(self, bool enabled) @inline => c::r_window_set_tab_navigation((c::Rid)self, (CInt)enabled);

fn void Window.set_event_hook(self, WindowEventHook hook, void* user_data) @inline => c::r_window_set_event_hook((c::Rid)self, (c::RWindowEventHook)hook, user_data);

fn void Window.register_shortcut(self, Key key, Modifier modifiers, ZString action) @inline => c::r_window_register_shortcut((c::Rid)self, (c::RKey)key, (c::Ruint)modifiers, (char*)action);

fn void Window.unregister_shortcut(self, Key key, Modifier modifiers) @inline => c::r_window_unregister_shortcut((c::Rid)self, (c::RKey)key, (c::Ruint)modifiers);

<*
 Remembers the window under `key` (several windows take
 different keys): what was saved under that key is put back now, the
 size and place at once and the state of the widgets at the next
 layout, then the window is saved as it changes. NULL stops remembering
 it (what was saved stays). To see no jump from the default size,
 create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
 (XML does that for Remember="key").
*>
fn void Window.set_remember(self, ZString key) @inline => c::r_window_set_remember((c::Rid)self, (char*)key);

<* Returns The key given to Rwindow_set_remember, or NULL. *>
fn ZString Window.get_remember(self) @inline => (ZString)c::r_window_get_remember((c::Rid)self);

<*
 Saves the window and its widgets now and writes the file.
 Returns R_FALSE when the window is not remembered or the file cannot be written.
*>
fn bool Window.save_state(self) @inline => c::r_window_save_state((c::Rid)self) != 0;

<*
 Puts back what was saved for the window now (its widgets
 included): after the application has built content that was not there
 at Rwindow_set_remember. @return R_FALSE when nothing was saved for it.
*>
fn bool Window.restore_state(self) @inline => c::r_window_restore_state((c::Rid)self) != 0;

<* Settings of one window; NULL: it follows Rtouch_set_settings again. *>
fn void Window.set_touch_settings(self, TouchSettings* settings) @inline => c::r_window_set_touch_settings((c::Rid)self, (c::RTouchSettings*)settings);

<* The settings the window follows (its own, or those of the application). *>
fn void Window.get_touch_settings(self, TouchSettings* settings) @inline => c::r_window_get_touch_settings((c::Rid)self, (c::RTouchSettings*)settings);

<* Fingers on the window now. *>
fn CInt Window.get_touch_count(self) @inline => c::r_window_get_touch_count((c::Rid)self);

<* R_TRUE while a pen is near the screen over the window. *>
fn bool Window.is_pen_in_range(self) @inline => c::r_window_is_pen_in_range((c::Rid)self) != 0;

<* R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger). *>
fn bool Window.is_touch_active(self) @inline => c::r_window_is_touch_active((c::Rid)self) != 0;

<* A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`. *>
fn void Window.inject_touch(self, CInt id, TouchPhase phase, float x, float y) @inline => c::r_window_inject_touch((c::Rid)self, id, (c::RTouchPhase)phase, x, y);

<* A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton. *>
fn void Window.inject_pen(self, PenPhase phase, float x, float y, float pressure, float tilt_x, float tilt_y, PenButton buttons, bool eraser) @inline => c::r_window_inject_pen((c::Rid)self, (c::RPenPhase)phase, x, y, pressure, tilt_x, tilt_y, (c::Ruint)buttons, (CInt)eraser);

<*
 A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
 R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
 and `rotation_delta` (degrees, clockwise) what changed since the previous
 event, `pan_x`, `pan_y` how far the fingers moved since then.
*>
fn void Window.inject_trackpad_gesture(self, GestureKind kind, GesturePhase phase, float x, float y, float scale_delta, float rotation_delta, float pan_x, float pan_y, CInt fingers) @inline => c::r_window_inject_trackpad_gesture((c::Rid)self, (c::RGestureKind)kind, (c::RGesturePhase)phase, x, y, scale_delta, rotation_delta, pan_x, pan_y, fingers);

<*
 Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
 (logical units), the content following them. Sent as a precise wheel
 (REvent::wheel_precise) at the pointer.
*>
fn void Window.inject_trackpad_scroll(self, float dx, float dy) @inline => c::r_window_inject_trackpad_scroll((c::Rid)self, dx, dy);

<*
 The fingers that scrolled left the trackpad, on a system that
 leaves the inertia to the application (Wayland): flicked content keeps
 going (Touch.Inertia).
*>
fn void Window.inject_trackpad_scroll_end(self) @inline => c::r_window_inject_trackpad_scroll_end((c::Rid)self);

<*
 Advances the inertia of flicked content by `seconds` at once,
 and fires a long press that is due, without waiting (tests).
*>
fn void Window.advance_touch(self, double seconds) @inline => c::r_window_advance_touch((c::Rid)self, seconds);

<* Closes every open menu and popup of the window. *>
fn void Window.close_popups(self) @inline => c::r_window_close_popups((c::Rid)self);

<*
 Shows a widget (usually an island) floating at the top of a
 window, in the middle, above its content. The window takes ownership;
 the previous one is deleted. R_INVALID_ID removes it. The padding of
 its slot (Rslot_set_padding) is its distance from the top edge.
*>
fn void Window.set_island(self, Id widget) @inline => c::r_window_set_island((c::Rid)self, (c::Rid)widget);

fn Island Window.get_island(self) @inline => (Island)c::r_window_get_island((c::Rid)self);

<*
 A progress bar on the icon of the application: on the button of
 the window in the taskbar (Windows), on the icon in the Dock (macOS),
 on the launcher (Linux). There is one icon for the whole application in
 the Dock and the launchers: the last window that set it is shown.
 Returns R_FALSE where the system shows no progress.
*>
fn bool Window.set_taskbar_progress(self, TaskbarProgress state, float value) @inline => c::r_window_set_taskbar_progress((c::Rid)self, (c::RTaskbarProgress)state, value) != 0;

<*
 Asks the user to look at the window when it is not the active
 one: its taskbar button flashes (Windows), the icon bounces in the
 Dock (macOS), the window is marked urgent (X11, the launchers of
 Linux). `critical`: until the user comes to the window; otherwise a few
 times. Nothing happens when the window is already the active one.
*>
fn CInt Window.request_attention(self, CInt critical) @inline => c::r_window_request_attention((c::Rid)self, critical);

<* Returns R_TRUE while a dialog is shown in the window. *>
fn bool Window.has_dialog(self) @inline => c::r_window_has_dialog((c::Rid)self) != 0;

<*
 Creates a window from a document whose root element is <Window>.
 Returns The window, or R_INVALID_ID. Parse errors are reported with
         their line and column through the error callback (R_ERROR_XML).
*>
fn Window? window_create_from_xml(ZString xml, usz size)
{
	Id result = (Id)c::r_window_create_from_xml((char*)xml, size);
	if (result == INVALID_ID) return last_fault()~;
	return (Window)result;
}

fn Window? window_create_from_xml_file(ZString path)
{
	Id result = (Id)c::r_window_create_from_xml_file((char*)path);
	if (result == INVALID_ID) return last_fault()~;
	return (Window)result;
}

// ---- TreeItem

typedef TreeItem = inline Id;

<* Deletes an item and its descendants. *>
fn void TreeItem.destroy(self) @inline => c::r_tree_item_destroy((c::Rid)self);

fn bool TreeItem.is_valid(self) @inline => c::r_tree_item_is_valid((c::Rid)self) != 0;

fn void TreeItem.set_text(self, ZString text) @inline => c::r_tree_item_set_text((c::Rid)self, (char*)text);

fn ZString TreeItem.get_text(self) @inline => (ZString)c::r_tree_item_get_text((c::Rid)self);

fn void TreeItem.set_expanded(self, bool expanded) @inline => c::r_tree_item_set_expanded((c::Rid)self, (CInt)expanded);

fn bool TreeItem.is_expanded(self) @inline => c::r_tree_item_is_expanded((c::Rid)self) != 0;

fn void TreeItem.set_user_handle(self, void* handle) @inline => c::r_tree_item_set_user_handle((c::Rid)self, handle);

fn void* TreeItem.get_user_handle(self) @inline => c::r_tree_item_get_user_handle((c::Rid)self);

<* Returns The parent item, or R_INVALID_ID for a top-level item. *>
fn TreeItem TreeItem.get_parent(self) @inline => (TreeItem)c::r_tree_item_get_parent((c::Rid)self);

fn CInt TreeItem.get_child_count(self) @inline => c::r_tree_item_get_child_count((c::Rid)self);

fn TreeItem TreeItem.get_child(self, CInt index) @inline => (TreeItem)c::r_tree_item_get_child((c::Rid)self, index);

<*
 Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
 An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
*>
fn void TreeItem.set_icon(self, Id texture, float u0, float v0, float u1, float v1) @inline => c::r_tree_item_set_icon((c::Rid)self, (c::Rid)texture, u0, v0, u1, v1);

<* Color of the text of the item; alpha 0 goes back to the theme. *>
fn void TreeItem.set_text_color(self, float r, float g, float b, float a) @inline => c::r_tree_item_set_text_color((c::Rid)self, r, g, b, a);

fn void TreeItem.set_selected(self, bool selected) @inline => c::r_tree_item_set_selected((c::Rid)self, (CInt)selected);

fn bool TreeItem.is_selected(self) @inline => c::r_tree_item_is_selected((c::Rid)self) != 0;

// ---- Font

typedef Font = inline Id;

<*
 Creates a font from the content of a .ttf / .otf file.
 The buffer is copied. Glyphs are rasterized on demand, at the exact
 pixel size needed by each window scale, into a shared atlas.
 Returns R_INVALID_ID on failure.
*>
fn Font? font_create(ZString data, usz data_size)
{
	Id result = (Id)c::r_font_create((char*)data, data_size);
	if (result == INVALID_ID) return last_fault()~;
	return (Font)result;
}

fn Font? font_create_from_file(ZString path)
{
	Id result = (Id)c::r_font_create_from_file((char*)path);
	if (result == INVALID_ID) return last_fault()~;
	return (Font)result;
}

fn void Font.destroy(self) @inline => c::r_font_destroy((c::Rid)self);

fn bool Font.is_valid(self) @inline => c::r_font_is_valid((c::Rid)self) != 0;

<* Returns The font embedded in the library (Roboto, Latin and Latin Extended-A). *>
fn Font font_get_default() @inline => (Font)c::r_font_get_default();

<*
 Returns The fixed-width font embedded in the library (Roboto Mono, same
 characters), used by default by the text editors. In XML: Font="monospace".
*>
fn Font font_get_monospace() @inline => (Font)c::r_font_get_monospace();

<*
 Font used for the characters missing from `font` (symbols, icons,
 other scripts). Fallbacks can be chained.
*>
fn void Font.set_fallback(self, Id fallback) @inline => c::r_font_set_fallback((c::Rid)self, (c::Rid)fallback);

<*
 Gives a font the font to use for one of its styles: the bold
 file of the same family, its italic file. Formatted text (Markdown
 labels, the Markdown of the text editor) uses them.

 A font that was given none still has the three styles: Raven draws
 its glyphs thicker for bold and slanted for italic, keeping their
 advances, so that text does not move when its style changes.
*>
fn void Font.set_variant(self, FontStyle style, Id variant) @inline => c::r_font_set_variant((c::Rid)self, (c::RFontStyle)style, (c::Rid)variant);

<*
 Returns The font drawn for a style of `font`: the one given with
 Rfont_set_variant, else the one Raven derives from it (made on first
 use; it lives as long as `font` and cannot be deleted by itself).
 Usable wherever a font is: Rlabel_set_font, Rdraw_text...
*>
fn Id Font.get_variant(self, FontStyle style) @inline => (Id)c::r_font_get_variant((c::Rid)self, (c::RFontStyle)style);

<* Measures a UTF-8 string, in logical units, at scale 1. *>
fn void Font.measure_text(self, float size, ZString text, float* width, float* height) @inline => c::r_font_measure_text((c::Rid)self, size, (char*)text, width, height);

// ---- Texture

typedef Texture = inline Id;

<*
 Creates a texture from the content of an image file (PNG, JPEG,
 BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
 animated GIF or APNG keeps its frames: an Image showing it plays them.
 Returns R_INVALID_ID on failure.
*>
fn Texture? texture_create(ZString data, usz data_size)
{
	Id result = (Id)c::r_texture_create((char*)data, data_size);
	if (result == INVALID_ID) return last_fault()~;
	return (Texture)result;
}

<*
 Same as Rtexture_create, decoded on a worker thread. The handle
 is usable at once; widgets showing it draw nothing until it is ready.
 The buffer is copied.
*>
fn Texture texture_create_async(ZString data, usz data_size) @inline => (Texture)c::r_texture_create_async((char*)data, data_size);

<*
 Draws an SVG image (an icon) into a texture, at `scale` pixels per
 unit of the SVG. The widgets show it at the size the SVG gives, whatever
 the scale (Rtexture_get_density).

 0 or less: at the size it is shown. It is first drawn at a scale of 2;
 once painted, it is drawn again (on a worker thread) with as many pixels
 as the screen shows it with: the scale of the monitor of the window, an
 Image that stretches it, a zoom. It follows when the window moves to a
 screen of another density or the image grows, and comes down when it is
 shown much smaller (sides of at most 4096 pixels). Its width and height
 in pixels (Rtexture_get_size) change then; its size in logical units
 does not. Rtexture_create, Rtexture_create_from_file and the asynchronous
 ones read SVG files this way. Paths, fills, strokes and gradients are
 drawn; text, filters and masks are not.

 currentColor: an SVG painted only in currentColor (fill="currentColor",
 stroke="currentColor") is drawn in white, keeping its shape and its
 opacity, and the widgets that show it (Image, the icons of menu items,
 tabs, tree items, dock panels, tiles, nodes) tint it with the color of
 their text at draw time: it follows the theme, hover, pressed and
 disabled without being drawn again. Rdraw_image draws it in its tint
 color. In an SVG that also uses other colors, currentColor is black.
 See Rtexture_uses_current_color.
*>
fn Texture? texture_create_from_svg(ZString svg, usz svg_size, float scale)
{
	Id result = (Id)c::r_texture_create_from_svg((char*)svg, svg_size, scale);
	if (result == INVALID_ID) return last_fault()~;
	return (Texture)result;
}

<*
 R_TRUE when the texture is an SVG painted only in currentColor:
 white where it is painted, tinted with the color of the text by the
 widgets that show it (see Rtexture_create_from_svg).
*>
fn CInt Texture.uses_current_color(self) @inline => c::r_texture_uses_current_color((c::Rid)self);

<* Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise. *>
fn float Texture.get_density(self) @inline => c::r_texture_get_density((c::Rid)self);

fn Texture? texture_create_from_file(ZString path)
{
	Id result = (Id)c::r_texture_create_from_file((char*)path);
	if (result == INVALID_ID) return last_fault()~;
	return (Texture)result;
}

<* Reads and decodes the file on a worker thread. *>
fn Texture? texture_create_from_file_async(ZString path)
{
	Id result = (Id)c::r_texture_create_from_file_async((char*)path);
	if (result == INVALID_ID) return last_fault()~;
	return (Texture)result;
}

<*
 Downloads an http:// or https:// image and decodes it on a worker
 thread, as an Image whose Source is a URL does. The handle is usable at
 once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
 a texture that could not be downloaded is ready with a size of 0, and the
 failure is reported as a warning). Desktops download with WinHTTP or
 `curl`; iOS and Android through their platform. Android needs the INTERNET
 permission in the manifest; iOS refuses http:// unless Info.plist allows
 it (App Transport Security). Up to 32 MiB.
*>
fn Texture texture_create_from_url_async(ZString url) @inline => (Texture)c::r_texture_create_from_url_async((char*)url);

<* Creates a texture from tightly packed RGBA8 pixels (straight alpha). Its filter is R_FILTER_LINEAR. *>
fn Texture? texture_create_from_pixels(char* rgba, CInt width, CInt height)
{
	Id result = (Id)c::r_texture_create_from_pixels(rgba, width, height);
	if (result == INVALID_ID) return last_fault()~;
	return (Texture)result;
}

<*
 Replaces the pixels of a texture. The size may change. Use it to
 show frames produced on the CPU or read back from another renderer.
*>
fn void Texture.update(self, char* rgba, CInt width, CInt height) @inline => c::r_texture_update((c::Rid)self, rgba, width, height);

<* Returns R_TRUE once an asynchronous texture is decoded (or failed). *>
fn bool Texture.is_ready(self) @inline => c::r_texture_is_ready((c::Rid)self) != 0;

<* Blocks until an asynchronous texture is ready. *>
fn void Texture.wait(self) @inline => c::r_texture_wait((c::Rid)self);

fn void Texture.destroy(self) @inline => c::r_texture_destroy((c::Rid)self);

fn bool Texture.is_valid(self) @inline => c::r_texture_is_valid((c::Rid)self) != 0;

fn void Texture.get_size(self, CInt* width, CInt* height) @inline => c::r_texture_get_size((c::Rid)self, width, height);

<*
 How the texture is smoothed when it is scaled. The textures made
 from image files start with R_FILTER_MIPMAP, the others with
 R_FILTER_LINEAR.
*>
fn void Texture.set_filter(self, FilterType filter) @inline => c::r_texture_set_filter((c::Rid)self, (c::RFilterType)filter);

// ---- Timer

typedef Timer = inline Id;

<* Calls a function on the UI thread after `interval_seconds`. *>
fn Timer timer_create(double interval_seconds, bool repeat, TimerCallback callback, void* user_data) @inline => (Timer)c::r_timer_create(interval_seconds, (CInt)repeat, (c::RTimerCallback)callback, user_data);

fn void Timer.destroy(self) @inline => c::r_timer_destroy((c::Rid)self);

fn bool Timer.is_valid(self) @inline => c::r_timer_is_valid((c::Rid)self) != 0;

// ---- XmlDocument

typedef XmlDocument = inline Id;

<* A new document with one element. *>
fn XmlDocument xml_document_create(ZString root_tag) @inline => (XmlDocument)c::r_xml_document_create((char*)root_tag);

<*
 Reads a text into a document. Comments are kept.
 Returns The document, or R_INVALID_ID.
*>
fn XmlDocument? xml_document_parse(ZString xml, usz size, XmlError* error)
{
	Id result = (Id)c::r_xml_document_parse((char*)xml, size, (c::RXmlError*)error);
	if (result == INVALID_ID) return last_fault()~;
	return (XmlDocument)result;
}

<* Reads a file. The paths written in it are relative to its folder. *>
fn XmlDocument? xml_document_load(ZString path)
{
	Id result = (Id)c::r_xml_document_load((char*)path);
	if (result == INVALID_ID) return last_fault()~;
	return (XmlDocument)result;
}

<* Releases a document and its nodes. What was built from it lives on. *>
fn void XmlDocument.destroy(self) @inline => c::r_xml_document_destroy((c::Rid)self);

fn bool XmlDocument.is_valid(self) @inline => c::r_xml_document_is_valid((c::Rid)self) != 0;

fn Id XmlDocument.get_root(self) @inline => (Id)c::r_xml_document_get_root((c::Rid)self);

<*
 Writes the document as text, one element per line, indented
 with tabs. Rxml_node_get_line then says where each node was written.
 Returns The text, valid until the next call for this document or its destruction.
*>
fn ZString XmlDocument.to_string(self) @inline => (ZString)c::r_xml_document_to_string((c::Rid)self);

fn CInt XmlDocument.save(self, ZString path) @inline => c::r_xml_document_save((c::Rid)self, (char*)path);

<*
 Builds the widgets the document describes, as
 Rwidget_create_from_xml does. When the root is a <Window>, builds what
 the window would show (R_INVALID_ID when it is empty).
*>
fn Widget? XmlDocument.create_widget(self)
{
	Id result = (Id)c::r_xml_document_create_widget((c::Rid)self);
	if (result == INVALID_ID) return last_fault()~;
	return (Widget)result;
}

<* Builds the window the document describes, as Rwindow_create_from_xml does. *>
fn Window XmlDocument.create_window(self) @inline => (Window)c::r_xml_document_create_window((c::Rid)self);

// ---- XmlNode

typedef XmlNode = inline Id;

fn bool XmlNode.is_valid(self) @inline => c::r_xml_node_is_valid((c::Rid)self) != 0;

fn Id XmlNode.get_document(self) @inline => (Id)c::r_xml_node_get_document((c::Rid)self);

<* Returns The tag of an element, "" for a comment. *>
fn ZString XmlNode.get_tag(self) @inline => (ZString)c::r_xml_node_get_tag((c::Rid)self);

fn void XmlNode.set_tag(self, ZString tag) @inline => c::r_xml_node_set_tag((c::Rid)self, (char*)tag);

fn bool XmlNode.is_comment(self) @inline => c::r_xml_node_is_comment((c::Rid)self) != 0;

<* The text inside an element (<Label>this</Label>), or the text of a comment. *>
fn ZString XmlNode.get_text(self) @inline => (ZString)c::r_xml_node_get_text((c::Rid)self);

fn void XmlNode.set_text(self, ZString text) @inline => c::r_xml_node_set_text((c::Rid)self, (char*)text);

fn XmlNode XmlNode.get_parent(self) @inline => (XmlNode)c::r_xml_node_get_parent((c::Rid)self);

fn CInt XmlNode.get_child_count(self) @inline => c::r_xml_node_get_child_count((c::Rid)self);

fn XmlNode XmlNode.get_child(self, CInt index) @inline => (XmlNode)c::r_xml_node_get_child((c::Rid)self, index);

<* Returns The place of a node among the children of its parent; 0 for the root. *>
fn CInt XmlNode.get_index(self) @inline => c::r_xml_node_get_index((c::Rid)self);

<*
 Returns The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
         deeper than a document can be: 256 levels under the root, as
         when a text is read. The same holds for the functions below.
*>
fn XmlNode XmlNode.add_child(self, ZString tag, CInt index) @inline => (XmlNode)c::r_xml_node_add_child((c::Rid)self, (char*)tag, index);

fn Id XmlNode.add_comment(self, ZString text, CInt index) @inline => (Id)c::r_xml_node_add_comment((c::Rid)self, (char*)text, index);

<*
 Reads a piece of XML (one element and what it contains) and
 adds it: what a palette, a paste or a template inserts.
*>
fn Id XmlNode.add_xml(self, ZString xml, usz size, CInt index) @inline => (Id)c::r_xml_node_add_xml((c::Rid)self, (char*)xml, size, index);

<* Removes a node and what it contains. The root stays. *>
fn void XmlNode.remove(self) @inline => c::r_xml_node_remove((c::Rid)self);

<*
 Moves a node, with what it contains, under another parent of
 the same document or elsewhere under its own.
 Returns R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
*>
fn void? XmlNode.move(self, Id new_parent, CInt index)
{
	if (!c::r_xml_node_move((c::Rid)self, (c::Rid)new_parent, index)) return last_fault()~;
}

<* Copies a node and what it contains, right after it. Returns the copy. *>
fn Id XmlNode.duplicate(self) @inline => (Id)c::r_xml_node_duplicate((c::Rid)self);

<* The node as text. Valid until the next call for this document. *>
fn ZString XmlNode.to_string(self) @inline => (ZString)c::r_xml_node_to_string((c::Rid)self);

fn CInt XmlNode.get_attribute_count(self) @inline => c::r_xml_node_get_attribute_count((c::Rid)self);

fn ZString XmlNode.get_attribute_name(self, CInt index) @inline => (ZString)c::r_xml_node_get_attribute_name((c::Rid)self, index);

fn ZString XmlNode.get_attribute_value(self, CInt index) @inline => (ZString)c::r_xml_node_get_attribute_value((c::Rid)self, index);

<* Returns The value of an attribute (names are compared without case), or NULL when the node does not have it. *>
fn ZString XmlNode.get_attribute(self, ZString name) @inline => (ZString)c::r_xml_node_get_attribute((c::Rid)self, (char*)name);

<* Sets an attribute, added after the others when it is new. A NULL value removes it. *>
fn void XmlNode.set_attribute(self, ZString name, ZString value) @inline => c::r_xml_node_set_attribute((c::Rid)self, (char*)name, (char*)value);

<*
 Returns The line of the node, starting at 1, in the text the document
 was read from or last written to; 0 for a node added since.
*>
fn CInt XmlNode.get_line(self) @inline => c::r_xml_node_get_line((c::Rid)self);

<*
 Returns The widget (the window, for a <Window>) the node became the
 last time the document was built, or R_INVALID_ID: never built,
 destroyed since, or not a widget (an <Item>, a comment). A tag declared
 with <Widget> gives the widget it stands for.
*>
fn Widget XmlNode.get_widget(self) @inline => (Widget)c::r_xml_node_get_widget((c::Rid)self);

// ---- Tray

typedef Tray = inline Id;

<*
 Returns R_TRUE when the system shows tray icons: always on Windows and
 macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
 the desktop). An icon made where none runs yet appears when one starts.
*>
fn bool tray_is_supported() @inline => c::r_tray_is_supported() != 0;

<*
 Puts an icon of the application beside the clock. While one
 exists, the application goes on running when its last window closes
 (Ris_running): Rquit (or the action app.quit) ends it.
 Returns R_INVALID_ID where the system has none.
*>
fn Tray? tray_create()
{
	Id result = (Id)c::r_tray_create();
	if (result == INVALID_ID) return last_fault()~;
	return (Tray)result;
}

fn void Tray.destroy(self) @inline => c::r_tray_destroy((c::Rid)self);

fn bool Tray.is_valid(self) @inline => c::r_tray_is_valid((c::Rid)self) != 0;

<*
 The picture, from tightly packed RGBA8 pixels (straight alpha);
 the system scales it (16 to 32 pixels square fit everywhere). Copied.
*>
fn void Tray.set_icon(self, char* rgba, CInt width, CInt height) @inline => c::r_tray_set_icon((c::Rid)self, rgba, width, height);

<* The text shown when the pointer rests on the icon (and its title for the Linux panels). *>
fn void Tray.set_tooltip(self, ZString text) @inline => c::r_tray_set_tooltip((c::Rid)self, (char*)text);

<*
 The menu the system shows for the icon: on a right click
 (Windows, Linux), on a click (macOS). A MENU without a parent, whose
 MenuItems fire as when chosen in a window; what changes in it shows
 the next time it opens. R_INVALID_ID: none.
*>
fn void Tray.set_menu(self, Id menu) @inline => c::r_tray_set_menu((c::Rid)self, (c::Rid)menu);

<*
 Called on a click: the left button (activate), the right one
 when there is no menu, the middle one. On macOS an icon with a menu
 opens it instead.
*>
fn void Tray.set_clicked_callback(self, TrayClickedCallback callback, void* user_data) @inline => c::r_tray_set_clicked_callback((c::Rid)self, (c::RTrayClickedCallback)callback, user_data);

<*
 A short text shown beside the icon (macOS menu bar), drawn by the
 system in its own font and colors; the item widens to fit it. NULL or
 "": the icon alone. Systems that show no text there ignore it (the
 tooltip is the place for it).
*>
fn void Tray.set_title(self, ZString text) @inline => c::r_tray_set_title((c::Rid)self, (char*)text);

<*
 Where the icon is on the screen, in the units and coordinates of
 Rwindow_set_position (a window can then open just under it).
 Returns R_FALSE when the system does not tell (the outputs are then 0).
*>
fn bool Tray.get_rect(self, CInt* x, CInt* y, CInt* width, CInt* height) @inline => c::r_tray_get_rect((c::Rid)self, x, y, width, height) != 0;

// ---- Shader

typedef Shader = inline Id;

<*
 A shader from SPIR-V code (a fragment shader written with
 raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
 when the code is not SPIR-V; a backend that refuses it reports an error
 and the effect is drawn as a rectangle.
*>
fn Shader? shader_create(void* spirv, usz size, ShaderFlags flags)
{
	Id result = (Id)c::r_shader_create(spirv, size, (c::Ruint)flags);
	if (result == INVALID_ID) return last_fault()~;
	return (Shader)result;
}

<* The same, from a .spv file (UTF-8 path, relative to the current folder). *>
fn Shader? shader_create_from_file(ZString path, ShaderFlags flags)
{
	Id result = (Id)c::r_shader_create_from_file((char*)path, (c::Ruint)flags);
	if (result == INVALID_ID) return last_fault()~;
	return (Shader)result;
}

fn void Shader.destroy(self) @inline => c::r_shader_destroy((c::Rid)self);

fn bool Shader.is_valid(self) @inline => c::r_shader_is_valid((c::Rid)self) != 0;

fn ShaderFlags Shader.get_flags(self) @inline => (ShaderFlags)c::r_shader_get_flags((c::Rid)self);

<* White to white, no parameter, no texture, square corners, animated when the shader is. *>
fn void shader_look_init(ShaderLook* look) @inline => c::r_shader_look_init((c::RShaderLook*)look);

<* Fills a look with the defaults of the shader when it is a built-in effect (else Rshader_look_init). *>
fn void Shader.look_defaults(self, ShaderLook* look) @inline => c::r_shader_look_defaults((c::Rid)self, (c::RShaderLook*)look);

// ---- the other widget types

<* A new vbox widget (widget_create(WidgetType.VBOX)). *>
fn Panel vbox_create() @inline => (Panel)c::r_widget_create(c::R_WIDGET_VBOX);

<* A new hbox widget (widget_create(WidgetType.HBOX)). *>
fn Panel hbox_create() @inline => (Panel)c::r_widget_create(c::R_WIDGET_HBOX);

<* A new overlay widget (widget_create(WidgetType.OVERLAY)). *>
fn Widget overlay_create() @inline => (Widget)c::r_widget_create(c::R_WIDGET_OVERLAY);

<* A new wrap_box widget (widget_create(WidgetType.WRAP_BOX)). *>
fn Panel wrap_box_create() @inline => (Panel)c::r_widget_create(c::R_WIDGET_WRAP_BOX);

<* A new canvas widget (widget_create(WidgetType.CANVAS)). *>
fn Widget canvas_create() @inline => (Widget)c::r_widget_create(c::R_WIDGET_CANVAS);

// ---- Painter

<* Filled rectangle with rounded corners (radius 0 = sharp). *>
fn void Painter.rect(&self, float x, float y, float width, float height, float radius, float r, float g, float b, float a) @inline => c::r_draw_rect((c::RPainter*)self, x, y, width, height, radius, r, g, b, a);

<*
 Soft shadow or glow: a rounded rectangle blurred by `blur` logical units.
 Offset the rectangle for a drop shadow, or draw it under a shape for a glow.
 Nonpositive width, height or blur draws nothing. Uses the same primitive as Border shadows.
*>
fn void Painter.shadow(&self, float x, float y, float width, float height, float radius, float blur, float r, float g, float b, float a) @inline => c::r_draw_shadow((c::RPainter*)self, x, y, width, height, radius, blur, r, g, b, a);

<* Outline of a rounded rectangle, drawn inside its bounds. *>
fn void Painter.rect_outline(&self, float x, float y, float width, float height, float radius, float thickness, float r, float g, float b, float a) @inline => c::r_draw_rect_outline((c::RPainter*)self, x, y, width, height, radius, thickness, r, g, b, a);

fn void Painter.circle(&self, float center_x, float center_y, float radius, float r, float g, float b, float a) @inline => c::r_draw_circle((c::RPainter*)self, center_x, center_y, radius, r, g, b, a);

<* Anti-aliased line with round caps. *>
fn void Painter.line(&self, float x0, float y0, float x1, float y1, float thickness, float r, float g, float b, float a) @inline => c::r_draw_line((c::RPainter*)self, x0, y0, x1, y1, thickness, r, g, b, a);

<* Anti-aliased cubic Bezier curve from (x0, y0) to (x1, y1), pulled by two control points. *>
fn void Painter.curve(&self, float x0, float y0, float cx0, float cy0, float cx1, float cy1, float x1, float y1, float thickness, float r, float g, float b, float a) @inline => c::r_draw_curve((c::RPainter*)self, x0, y0, cx0, cy0, cx1, cy1, x1, y1, thickness, r, g, b, a);

fn void Painter.triangle(&self, float x0, float y0, float x1, float y1, float x2, float y2, float r, float g, float b, float a) @inline => c::r_draw_triangle((c::RPainter*)self, x0, y0, x1, y1, x2, y2, r, g, b, a);

<* Texture stretched to a rectangle and multiplied by a tint color. *>
fn void Painter.image(&self, Id texture, float x, float y, float width, float height, float r, float g, float b, float a) @inline => c::r_draw_image((c::RPainter*)self, (c::Rid)texture, x, y, width, height, r, g, b, a);

<* Draws UTF-8 text; (x, y) is the top-left corner of the first line. *>
fn void Painter.text(&self, Id font, float size, float x, float y, ZString text, float r, float g, float b, float a) @inline => c::r_draw_text((c::RPainter*)self, (c::Rid)font, size, x, y, (char*)text, r, g, b, a);

<*
 Rounded rectangle of glass. It shows what was drawn before it,
 frosted and bent along its rim, under a tint: (r, g, b) is the color of
 the tint and `a` its strength (0 = clear glass, 1 = opaque color).
 Works with any theme. Needs a backend that implements glass (the Vulkan
 backend does).
*>
fn void Painter.glass(&self, float x, float y, float width, float height, float radius, float r, float g, float b, float a) @inline => c::r_draw_glass((c::RPainter*)self, x, y, width, height, radius, r, g, b, a);

<*
 Animates a value from the paint callback of a custom widget.
 Moves the spring toward `target` by the time elapsed since the last
 frame and returns its value. While it moves, the window keeps drawing
 frames by itself. The first call puts the spring on its target.

     static RSpring size;                                  (zeroed)
     float s = Rdraw_spring(painter, &size, hovered ? 1.0f : 0.0f, R_MOTION_BOUNCY);
     Rdraw_circle(painter, cx, cy, 20.0f + 8.0f * s, ...);
*>
fn float Painter.spring(&self, Spring* spring, float target, Motion motion) @inline => c::r_draw_spring((c::RPainter*)self, (c::RSpring*)spring, target, (c::RMotion)motion);

<* Restricts the following draws to a rectangle, intersected with the current one. *>
fn void Painter.push_clip_rect(&self, float x, float y, float width, float height) @inline => c::r_draw_push_clip_rect((c::RPainter*)self, x, y, width, height);

fn void Painter.pop_clip_rect(&self) @inline => c::r_draw_pop_clip_rect((c::RPainter*)self);

<*
 From a paint callback: draws the effect over a rectangle of the
 widget (logical units, from its top left corner).
*>
fn void Painter.shader(&self, Id shader, float x, float y, float width, float height, ShaderLook* look) @inline => c::r_draw_shader((c::RPainter*)self, (c::Rid)shader, x, y, width, height, (c::RShaderLook*)look);

// ---- functions

<*
 Starts the library with default settings on the given backend.
 The calling thread becomes the UI thread.
 Returns R_TRUE on success. On failure, see Rerror_get_last.
*>
fn void? init(Backend backend)
{
	if (!c::r_init((c::RBackend)backend)) return last_fault()~;
}

<* Starts the library with explicit settings. *>
fn void? init_ex(InitDesc* desc)
{
	if (!c::r_init_ex((c::RInitDesc*)desc)) return last_fault()~;
}

<*
 Destroys every window, widget and resource, stops the worker and
 render threads and releases the backend.
*>
alias shutdown = c::r_shutdown;

fn bool is_initialized() @inline => c::r_is_initialized() != 0;

<* Returns The library version, e.g. "0.1.0". *>
fn ZString get_version() @inline => (ZString)c::r_get_version();

<*
 Replaces the allocator of Raven with the functions of the
 application (an engine allocator, a tracker...). NULL selects the
 allocator of Raven again. Must be called before Rinit, and before any
 other function that allocates. The functions are called from several
 threads; alloc must return memory aligned for any type (16 bytes).
*>
fn void set_allocator(Allocator* allocator) @inline => c::r_set_allocator((c::RAllocator*)allocator);

<*
 Returns An allocator that forwards to malloc, realloc and free of the C
 runtime: Rset_allocator(Rallocator_get_system()) is how memory tools
 that follow malloc (Valgrind, heap profilers) see the blocks of Raven.
 The environment variable RAVEN_ALLOCATOR=system does the same without
 recompiling, and it is the default in a build with AddressSanitizer.
*>
fn Allocator* allocator_get_system() @inline => (Allocator*)c::r_allocator_get_system();

<*
 Memory from the allocator of Raven (or from the one given to
 Rset_allocator), for the application: custom widgets, pixel buffers.
 Aligned on 16 bytes. Never returns NULL: running out of memory is a
 fatal error. Thread-safe.
*>
alias memory_alloc = c::r_memory_alloc;

<* Resizes a block, keeping its content. A NULL block is allocated. Thread-safe. *>
alias memory_realloc = c::r_memory_realloc;

<* Frees a block. NULL is ignored. Thread-safe. *>
alias memory_free = c::r_memory_free;

<* What the library holds right now. Thread-safe. *>
fn void memory_get_stats(MemoryStats* stats) @inline => c::r_memory_get_stats((c::RMemoryStats*)stats);

<*
 Walks the whole heap of Raven and verifies its structure.
 Returns R_FALSE when it is corrupted (a buffer overrun wrote over a block
 header). Slow: for tests and for hunting a bug. Thread-safe.
*>
fn bool memory_check() @inline => c::r_memory_check() != 0;

<* Returns to the OS the regions of the heap that hold nothing. Thread-safe. *>
alias memory_trim = c::r_memory_trim;

<*
 Produces one frame: processes the pending OS events without
 waiting, runs the posted tasks and the timers, then lays out, paints and
 submits every window that changed. A window in which nothing changed is
 not drawn again, so the call is cheap when the UI is idle.
 Returns R_FALSE once Rquit was called or the last window is closed.
*>
fn bool draw_frame() @inline => c::r_draw_frame() != 0;

<*
 Same as Rdraw_frame, but first sleeps until there is something to
 do: an OS event, a posted task, a timer, an animation, a pending redraw.
*>
fn bool wait_frame(double timeout_seconds) @inline => c::r_wait_frame(timeout_seconds) != 0;

<* Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe. *>
alias quit = c::r_quit;

<* Returns The code given to Rquit, 0 when the last window was closed. *>
alias get_exit_code = c::r_get_exit_code;

<* Returns R_FALSE once Rquit was called or every window is closed. *>
fn bool is_running() @inline => c::r_is_running() != 0;

<*
 Processes the pending OS events without producing a frame.
 Rdraw_frame does it already: only useful to keep the windows responsive
 during a long operation.
*>
alias poll_events = c::r_poll_events;

<*
 Sleeps until an OS event, a posted task, a timer or a pending
 redraw, and processes the OS events. Rwait_frame does it already.
*>
alias wait_events = c::r_wait_events;

fn void set_frame_callback(FrameCallback callback, void* user_data) @inline => c::r_set_frame_callback((c::RFrameCallback)callback, user_data);

<* Returns Seconds between the last two frames. *>
alias get_delta_time = c::r_get_delta_time;

<* Returns Seconds elapsed since Rinit, from a monotonic clock. Thread-safe. *>
alias get_time = c::r_get_time;

fn void set_app_event_callback(AppEventCallback callback, void* user_data) @inline => c::r_set_app_event_callback((c::RAppEventCallback)callback, user_data);

<* Returns R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background. *>
fn bool is_app_paused() @inline => c::r_is_app_paused() != 0;

<*
 Handles an RAppEvent as if the system had sent it: for tests,
 and for a host application (raven_host.h) that knows the lifecycle.
 UI thread.
*>
fn void inject_app_event(AppEvent event) @inline => c::r_inject_app_event((c::RAppEvent)event);

<*
 Scale of the whole interface, on top of the one of the monitor
 (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
*>
alias set_ui_scale = c::r_set_ui_scale;

<*
 R_TRUE: every frame waits for the vertical synchronization of the
 screen (no tearing, no wasted frames); R_FALSE: as fast as possible
 (RInitDesc.disable_vsync at start). Takes effect at the next frame.
*>
fn void set_vsync(bool enabled) @inline => c::r_set_vsync((CInt)enabled);

alias get_vsync = c::r_get_vsync;

alias get_ui_scale = c::r_get_ui_scale;

<*
 R_FALSE makes every change immediate: for users who ask for
 reduced motion (Raccessibility_set_reduce_motion), and for tests that
 read the state right after an input.
*>
fn void set_animations_enabled(bool enabled) @inline => c::r_set_animations_enabled((CInt)enabled);

alias get_animations_enabled = c::r_get_animations_enabled;

<* Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion. *>
alias set_animation_speed = c::r_set_animation_speed;

alias get_animation_speed = c::r_get_animation_speed;

<*
 When positive, each frame advances the animations by exactly this
 many seconds instead of the time really elapsed: frames rendered one by
 one for a video or a screenshot, deterministic tests. 0 follows the clock.
*>
alias set_animation_time_step = c::r_set_animation_time_step;

<*
 Queues a function to run on the UI thread during the next frame
 and wakes Rwait_frame. Thread-safe: this is how worker threads touch the UI.
*>
fn void task_post(TaskCallback task, void* user_data) @inline => c::r_task_post((c::RTaskCallback)task, user_data);

<* Runs a function on a worker thread of the job system. Thread-safe. *>
fn void task_run_async(TaskCallback task, void* user_data) @inline => c::r_task_run_async((c::RTaskCallback)task, user_data);

<*
 Splits [0, count) into ranges of at most `grain` items and runs them
 on the worker threads and the calling thread. Returns when all are done.
*>
fn void parallel_for(uint count, uint grain, ParallelRangeCallback function, void* user_data) @inline => c::r_parallel_for(count, grain, (c::RParallelRangeCallback)function, user_data);

<* Wakes Rwait_frame and Rwait_events from any thread. *>
alias wake_up = c::r_wake_up;

alias get_worker_thread_count = c::r_get_worker_thread_count;

fn bool is_ui_thread() @inline => c::r_is_ui_thread() != 0;

fn void action_bind(ZString name, ActionCallback callback, void* user_data) @inline => c::r_action_bind((char*)name, (c::RActionCallback)callback, user_data);

fn void action_unbind(ZString name) @inline => c::r_action_unbind((char*)name);

<*
 Fires an action as a widget would: the function bound to the
 name is called, or the default handler. What a tool bar button, a
 script or a test uses to do what a menu item does.
*>
fn void action_fire(ZString name, Id sender) @inline => c::r_action_fire((char*)name, (c::Rid)sender);

<* Receives every action that has no bound function and is not one of the built-in actions (e.g. a script bridge). *>
fn void action_set_default_handler(ActionCallback callback, void* user_data) @inline => c::r_action_set_default_handler((c::RActionCallback)callback, user_data);

fn CInt action_bind_with_parameters(ZString name, ZString signature, ActionParametersCallback callback, void* user_data) @inline => c::r_action_bind_with_parameters((char*)name, (char*)signature, (c::RActionParametersCallback)callback, user_data);

<* Returns The widget whose event fired the action, R_INVALID_ID when a script calls it. *>
fn Id action_get_sender(ActionContext* context) @inline => (Id)c::r_action_get_sender((c::RActionContext*)context);

fn ZString action_get_name(ActionContext* context) @inline => (ZString)c::r_action_get_name((c::RActionContext*)context);

<* Returns The number of arguments given: the parameters of the signature, fewer when an event gives fewer... never more. *>
fn CInt action_get_argument_count(ActionContext* context) @inline => c::r_action_get_argument_count((c::RActionContext*)context);

<* The arguments, by position from 0. A wrong index or type reports an error and gives 0, "" or R_FALSE. *>
fn double action_get_number(ActionContext* context, CInt index) @inline => c::r_action_get_number((c::RActionContext*)context, index);

<* Returns Valid until the function returns. *>
fn ZString action_get_string(ActionContext* context, CInt index) @inline => (ZString)c::r_action_get_string((c::RActionContext*)context, index);

fn CInt action_get_bool(ActionContext* context, CInt index) @inline => c::r_action_get_bool((c::RActionContext*)context, index);

<* The value returned to the script; of the type of the signature (what is set last counts). *>
fn void action_return_number(ActionContext* context, double value) @inline => c::r_action_return_number((c::RActionContext*)context, value);

fn void action_return_string(ActionContext* context, ZString value) @inline => c::r_action_return_string((c::RActionContext*)context, (char*)value);

fn void action_return_bool(ActionContext* context, CInt value) @inline => c::r_action_return_bool((c::RActionContext*)context, value);

<*
 The function failed: the script that called it stops with error
 RS205 and this message (the application goes on; so does the next event).
*>
fn void action_fail(ActionContext* context, ZString message) @inline => c::r_action_fail((c::RActionContext*)context, (char*)message);

<*
 The actions Raven knows by itself: an interface written in XML
 uses them with no C at all (OnClicked="app.quit").

   app.quit                          quits (Rquit(0))
   window.close, window.minimize,    the window of the widget
   window.maximize, window.restore   (maximize goes back when it already is)
   window.picture_in_picture         in and out of picture in picture
   island.expand, island.fold,       the island of that window
   island.toggle
   theme.dark, theme.light,          the look of Raven, dark or light
   theme.toggle
   theme:NAME                        Rtheme_use(NAME): a theme loaded or built in
   language:CODE                     Rlocale_set_language(CODE)
   open:ADDRESS                      Ropen_url (https:, mailto:, a file)
   copy:TEXT                         the text to the clipboard
   show:NAME, hide:NAME, toggle:NAME the widget named NAME in the window (hidden: Collapsed)
   enable:NAME, disable:NAME
   focus:NAME
   page:NAME=2, page:NAME=+1         what a Switcher, a TabView, a ComboBox or a ListView
                                     shows; +1 and -1 step, and go round

 A function bound to one of these names (Raction_bind) replaces it; the
 default handler receives the others only.
*>
fn void action_set_builtins(bool enabled) @inline => c::r_action_set_builtins((CInt)enabled);

<* Returns R_TRUE when the name is one of the built-in actions (Raction_set_builtins), whether they are on or not. *>
fn bool action_is_builtin(ZString name) @inline => c::r_action_is_builtin((char*)name) != 0;

<*
 Opens an address with the program the user has for it: a web
 page in the browser, a mailto: in the mail program, a file in its
 application. Returns at once. On iOS and Android the system opens it
 (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
 and Raven must be initialized and this be called on the UI thread.
 Returns R_FALSE when the OS could not be asked (nothing tells whether
 a program then really opened it).
*>
fn void? open_url(ZString url)
{
	if (!c::r_open_url((char*)url)) return last_fault()~;
}

fn void clipboard_set_text(ZString text) @inline => c::r_clipboard_set_text((char*)text);

<*
 Copies one content in two formats: `html` for the programs that
 paste formatting (word processors, chat, mail) and `text` for the
 others (editors, terminals). Each program takes the format it prefers.
 Where the window system has no clipboard formats, or `html` is NULL,
 it is Rclipboard_set_text(text).
*>
fn void clipboard_set_html(ZString text, ZString html) @inline => c::r_clipboard_set_html((char*)text, (char*)html);

<*
 Returns The clipboard text, or "" when empty. Valid until the next call.
 On iOS a read that does not follow a paste of the user (the Paste of a
 menu, a button, Command-V) shows the system's question "Allow Paste?",
 and on Android 12+ the system says that the application pasted: read it
 when the user pastes, not to look at it. Android lets only the
 application in front read it.
*>
fn ZString clipboard_get_text() @inline => (ZString)c::r_clipboard_get_text();

<*
 Returns R_TRUE when the clipboard holds text, without reading it (no
 question of the system on iOS): to enable a Paste button.
*>
fn bool clipboard_has_text() @inline => c::r_clipboard_has_text() != 0;

<*
 Replaces what the clipboard holds with one content in several
 formats (RDataItem): each program pastes the one it prefers.
 Returns R_TRUE when every format was put on the clipboard; R_FALSE when
 some could not be (a window system that only takes text: X11 and
 Wayland for now, where the text/plain item, if any, still is).
*>
fn bool clipboard_set_data(DataItem* items, CInt count) @inline => c::r_clipboard_set_data((c::RDataItem*)items, count) != 0;

<* Returns R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it. *>
fn bool clipboard_has_data(ZString mime) @inline => c::r_clipboard_has_data((char*)mime) != 0;

<*
 What the clipboard holds in one format, converted from the
 native one when needed (a bitmap given as image/png...).
 Returns The bytes, followed by a '\0' that `size` does not count, to
 release with Rmemory_free; NULL when the clipboard does not hold it.
*>
fn ZString clipboard_get_data(ZString mime, usz* size) @inline => (ZString)c::r_clipboard_get_data((char*)mime, size);

<*
 Copies a picture: RGBA8 pixels, straight alpha, rows `stride`
 bytes apart (0: width * 4). It goes on the clipboard as image/png
 (and as the bitmaps of the system), so that image editors, documents
 and mail paste it.
 Returns R_FALSE when it could not be put there.
*>
fn bool clipboard_set_image(char* rgba, CInt width, CInt height, CInt stride) @inline => c::r_clipboard_set_image(rgba, width, height, stride) != 0;

<* Returns R_TRUE when the clipboard holds a picture Rclipboard_get_image can read. *>
fn bool clipboard_has_image() @inline => c::r_clipboard_has_image() != 0;

<*
 The picture on the clipboard (copied from any program: PNG,
 TIFF, a bitmap...), as tightly packed RGBA8 pixels, straight alpha.
 Returns The pixels, to release with Rpixels_free; NULL when there is
 none (or no decoder: RAVEN_WITH_STB_IMAGE off).
*>
alias clipboard_get_image = c::r_clipboard_get_image;

<*
 Retrieves and clears the last recorded error.
 Returns R_NO_ERROR when nothing was recorded.
*>
fn Error error_get_last(ZString* detail, Severity* severity) @inline => (Error)c::r_error_get_last((char**)detail, (c::RSeverity*)severity);

fn ZString error_to_string(Error error) @inline => (ZString)c::r_error_to_string((c::RError)error);

fn ZString severity_to_string(Severity severity) @inline => (ZString)c::r_severity_to_string((c::RSeverity)severity);

fn void error_set_callback(ErrorCallback callback) @inline => c::r_error_set_callback((c::RErrorCallback)callback);

fn void set_device_reset_callback(DeviceResetCallback callback, void* user_data) @inline => c::r_set_device_reset_callback((c::RDeviceResetCallback)callback, user_data);

<*
 During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
 in target-local logical units (window-local for a window callback).
 Clipped to the target; zero width or height hides it without refusing
 the drop. Each callback starts with the default highlight again.
 Dimensions must be finite and nonnegative; coordinates must be finite.
*>
alias drop_set_highlight_rect = c::r_drop_set_highlight_rect;

<*
 Starts dragging `data` from `source` (call it while a mouse button
 is held, typically from a mouse-move event once the pointer has moved
 a few units). Until the button is released, the widgets with a drop
 callback (Rwidget_set_drop_callback) under the pointer receive
 R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
 `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
 refuses the drop there. Escape cancels. `label` follows the pointer.
 Returns R_FALSE when the widget is not in a window.
*>
fn bool drag_begin(Id source, ZString type, ZString data, ZString label) @inline => c::r_drag_begin((c::Rid)source, (char*)type, (char*)data, (char*)label) != 0;

<* R_TRUE while a drag started by Rdrag_begin is in progress in the window. *>
fn CInt drag_is_active(Id window) @inline => c::r_drag_is_active((c::Rid)window);

<* Type of the drag in progress, or NULL. *>
fn ZString drag_get_type(Id window) @inline => (ZString)c::r_drag_get_type((c::Rid)window);

<* Data of the drag in progress, or NULL. *>
fn ZString drag_get_data(Id window) @inline => (ZString)c::r_drag_get_data((c::Rid)window);

<* Ends the drag in progress without dropping (the target receives R_DROP_LEAVE). *>
fn void drag_cancel(Id window) @inline => c::r_drag_cancel((c::Rid)window);

<*
 Lets the user drag data out of the window, to another
 application: a picture into a document, files into the file manager,
 text into an editor. `items` is one content in several formats
 (RDataItem, copied): the target takes the one it prefers.
 `operations` is a bitmask of RDragOperation the target may do (0:
 R_DRAG_OPERATION_COPY).

 Call it as Rdrag_begin, while the mouse button is held (from a mouse
 move once the pointer has moved a few units). The window system then
 takes the drag at the next move of the pointer: it shows the picture
 that follows the pointer (Rdrag_set_image) and the cursor that tells
 what a drop there does; the button released, `callback` (may be NULL)
 is told what the target did.

 Called while a drag inside the application (Rdrag_begin) is in progress
 in the window of `source`, it gives that drag the data for outside:
 the drag stays inside the window, to its drop targets, and becomes a
 drag of the window system only when the pointer leaves the window.
 Brought back over a window of the application, it still comes to the
 drop targets with the type and data given to Rdrag_begin.

 Implemented on macOS and Windows; elsewhere it returns R_FALSE
 (Rdrag_external_supported).
 Returns R_FALSE when the widget is not in a window or the window
 system cannot drag out of its windows.
*>
fn bool drag_begin_external(Id source, DataItem* items, CInt count, uint operations, DragFinishedCallback callback, void* user_data) @inline => c::r_drag_begin_external((c::Rid)source, (c::RDataItem*)items, count, operations, (c::RDragFinishedCallback)callback, user_data) != 0;

<*
 The picture that follows the pointer during the drag given by
 Rdrag_begin_external (RGBA8 pixels, straight alpha, tightly packed,
 copied), held by the pointer at its center. Call it right after
 Rdrag_begin_external. Without it the system chooses: the picture
 dragged, the icons of the files, or a generic one.
*>
alias drag_set_image = c::r_drag_set_image;

<* R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external). *>
alias drag_external_supported = c::r_drag_external_supported;

<* R_TRUE from Rdrag_begin_external until its callback was called. *>
alias drag_external_is_active = c::r_drag_external_is_active;

<*
 The name of the application, as a reverse domain name
 ("com.example.notes"): the folder of its remembered state. May be
 called before Rinit. Without it, RInitDesc::app_name is used, else
 "raven". Characters other than letters, digits, '.', '-' and '_'
 become '_'.
*>
fn void app_set_id(ZString id) @inline => c::r_app_set_id((char*)id);

<* Returns The id given to Rapp_set_id, else RInitDesc::app_name, else "raven". *>
fn ZString app_get_id() @inline => (ZString)c::r_app_get_id();

<*
 Keeps a value of the application in the same file (the last
 file opened, a choice of the user): it is there at the next launch.
 NULL removes it. Written with the rest (Rstate_save to write now).
*>
fn void state_set_string(ZString key, ZString value) @inline => c::r_state_set_string((char*)key, (char*)value);

<* Returns The value kept under `key`, or `fallback`. Valid until that value changes. *>
fn ZString state_get_string(ZString key, ZString fallback) @inline => (ZString)c::r_state_get_string((char*)key, (char*)fallback);

<*
 Forgets everything remembered (windows, widgets and values); the
 file is emptied at the next save. A window still remembered is saved
 again when it changes or closes: Rwindow_set_remember(window, NULL)
 first for a next launch that starts from the defaults.
*>
alias state_clear = c::r_state_clear;

<* Writes what changed now. @return R_FALSE when the file cannot be written. *>
fn bool state_save() @inline => c::r_state_save() != 0;

<*
 The file of the remembered state. NULL (the default): state.ini
 in a folder named after Rapp_get_id in RAVEN_STATE_DIR when that
 variable is set, else in
   Windows   %APPDATA%
   macOS     ~/Library/Application Support (iOS: in the sandbox of the application)
   Linux     $XDG_STATE_HOME, else ~/.local/state
   Android   the internal storage of the application
   browsers  /persistent when the application mounted it (Rweb_mount_persistent): kept in IndexedDB
 A run driven by the environment (RAVEN_HEADLESS, RAVEN_SCRIPT...) has no
 file unless RAVEN_STATE_DIR is set or a path given here: it remembers in
 memory only, and Rstate_get_path gives "".
*>
fn void state_set_path(ZString path) @inline => c::r_state_set_path((char*)path);

<* Returns The file of the remembered state (it may not exist yet). *>
fn ZString state_get_path() @inline => (ZString)c::r_state_get_path();

<* Seconds a change has to settle before it is written. Default: 1. *>
alias state_set_save_delay = c::r_state_set_save_delay;

<* The settings every window follows, unless it has its own. *>
fn void touch_get_settings(TouchSettings* settings) @inline => c::r_touch_get_settings((c::RTouchSettings*)settings);

<* Changes them; NULL puts back the defaults. *>
fn void touch_set_settings(TouchSettings* settings) @inline => c::r_touch_set_settings((c::RTouchSettings*)settings);

<* The defaults, to start from. *>
fn void touch_get_default_settings(TouchSettings* settings) @inline => c::r_touch_get_default_settings((c::RTouchSettings*)settings);

<*
 Changes the look of the application. The theme file in use, if
 it names no look of its own, is laid again over the new one; colors
 and metrics changed with Rtheme_set_... are lost; what was given to
 widgets (Rwidget_set_color...) is kept.

   Rlook_set(R_LOOK_NATIVE_LIGHT);   the look of the platform, light

 Theme files that name no look (no Look attribute) follow it too, so a
 part of a window given one (Theme="paper.xml") changes with it.
*>
fn void look_set(Look look) @inline => c::r_look_set((c::RLook)look);

<* The look given to Rlook_set (R_LOOK_RAVEN_DARK at start). *>
fn Look look_get() @inline => (Look)c::r_look_get();

<* Deprecated: Rlook_set: a built-in theme is a look of Raven. *>
fn void theme_apply(Theme theme) @inline => c::r_theme_apply((c::RTheme)theme);

fn void theme_set_color(ColorRole role, float r, float g, float b, float a) @inline => c::r_theme_set_color((c::RColorRole)role, r, g, b, a);

fn void theme_get_color(ColorRole role, float* r, float* g, float* b, float* a) @inline => c::r_theme_get_color((c::RColorRole)role, r, g, b, a);

<*
 Changes a size of the theme in use. It lasts until the look or
 the theme is chosen again (Rlook_set, Rtheme_use), but not through a
 switch between light and dark made by Rtheme_follow_system.
*>
fn void theme_set_metric(Metric metric, float value) @inline => c::r_theme_set_metric((c::RMetric)metric, value);

fn float theme_get_metric(Metric metric) @inline => c::r_theme_get_metric((c::RMetric)metric);

<*
 Material of every widget that was not given one with
 Rwidget_set_material. Rtheme_apply sets it: solid for the flat
 themes, frosted glass for the glass themes.
*>
fn void theme_set_material(Material material) @inline => c::r_theme_set_material((c::RMaterial)material);

fn Material theme_get_material() @inline => (Material)c::r_theme_get_material();

<* Font used by widgets that have no font of their own. *>
fn void theme_set_font(Id font) @inline => c::r_theme_set_font((c::Rid)font);

fn Font theme_get_font() @inline => (Font)c::r_theme_get_font();

<*
 Sets the accent color and everything that follows from it: its
 hovered and pressed shades, the focus outline, the selection, the links.
*>
alias theme_set_accent = c::r_theme_set_accent;

<*
 Tells whether the theme is a dark one. It decides the tint of
 the glass, the colors of the code and which wallpaper the glass themes
 use. Rtheme_apply and the theme files set it.
*>
fn void theme_set_dark(bool dark) @inline => c::r_theme_set_dark((CInt)dark);

<* R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform does not tell (desktop today). *>
alias theme_get_system_dark = c::r_theme_get_system_dark;

<*
 Follows the dark or light mode of the system with the Raven look
 (R_LOOK_RAVEN_DARK / R_LOOK_RAVEN_LIGHT), now and when it changes.
 Off by default. Does nothing where the platform does not tell (desktop today).

 A switch is Rlook_set, except that the sizes given with
 Rtheme_set_metric stay. Colors and styles set with Rtheme_set_... are
 those of one mode and are lost; to keep colors, sizes and styles of
 the application through the switch, put them in a theme that names no
 look (Rtheme_load_from_memory, then Rtheme_use): it is laid over the
 new look.
*>
fn void theme_follow_system(bool enabled) @inline => c::r_theme_follow_system((CInt)enabled);

alias theme_is_dark = c::r_theme_is_dark;

<*
 Image drawn behind the content of the windows that have no
 background of their own, or R_INVALID_ID for none (the window color).
*>
fn void theme_set_wallpaper(Id texture) @inline => c::r_theme_set_wallpaper((c::Rid)texture);

fn Texture theme_get_wallpaper() @inline => (Texture)c::r_theme_get_wallpaper();

<*
 Gives a color to the widgets of a type and / or of a class,
 instead of the color of the theme.

 When several styles give the same value to a widget, the one with a
 type and a class wins over the one with a class, which wins over the
 one with a type; between equals, the last one set wins.
*>
fn void theme_set_style_color(ZString widget, ZString style_class, ColorRole role, float r, float g, float b, float a) @inline => c::r_theme_set_style_color((char*)widget, (char*)style_class, (c::RColorRole)role, r, g, b, a);

fn void theme_set_style_metric(ZString widget, ZString style_class, Metric metric, float value) @inline => c::r_theme_set_style_metric((char*)widget, (char*)style_class, (c::RMetric)metric, value);

<* R_MATERIAL_DEFAULT removes the material of the style. *>
fn void theme_set_style_material(ZString widget, ZString style_class, Material material) @inline => c::r_theme_set_style_material((char*)widget, (char*)style_class, (c::RMaterial)material);

<* Removes every style of the theme. Rtheme_apply and Rtheme_use do it too. *>
alias theme_clear_styles = c::r_theme_clear_styles;

<*
 Reads a theme file and keeps the theme under its name (the Name
 attribute, else the name of the file). It does not change the theme in
 use unless a theme of that name is the one in use.

 The file is watched like the interface files (Rxml_set_live_reload):
 saving it updates every widget that uses the theme.
 Returns The name of the theme, valid until Rshutdown, or NULL after
 reporting an error.
*>
fn ZString theme_load(ZString path) @inline => (ZString)c::r_theme_load((char*)path);

<* Same, from a text. `size` may be 0 for a null-terminated text. *>
fn ZString theme_load_from_memory(ZString xml, usz size) @inline => (ZString)c::r_theme_load_from_memory((char*)xml, size);

<*
 Makes a named theme the theme of the application: a theme
 given by Rtheme_load (laid over the look in use when it names no
 look), or the name of a look ("WindowsLight", "RavenDark"; the old
 "Dark", "Light", "GlassDark"... too), which is then Rlook_set.
 Values changed with Rtheme_set_... are lost.
 Returns R_FALSE, after reporting an error, when no theme has that name.
*>
fn void? theme_use(ZString name)
{
	if (!c::r_theme_use((char*)name)) return last_fault()~;
}

<* Name of the theme in use ("Dark" at start). *>
fn ZString theme_get_name() @inline => (ZString)c::r_theme_get_name();

<* Number of named themes, the four built-in ones included. *>
alias theme_get_count = c::r_theme_get_count;

<* Name of the index-th one, or NULL. *>
fn ZString theme_get_name_at(CInt index) @inline => (ZString)c::r_theme_get_name_at(index);

<*
 Writes the theme in use, with every change made since it was
 applied, as a theme file.
*>
fn CInt theme_save(ZString path, ZString name) @inline => c::r_theme_save((char*)path, (char*)name);

<* Releases pixels returned by Raven (Rimage_decode, Rwindow_capture). Thread-safe. *>
alias pixels_free = c::r_pixels_free;

<*
 An icon shipped with Raven, by its name: "search", "settings",
 "close"... (Ricon_get_name lists them; "raven:search" works too, as in
 XML: Source="raven:search"). The icons are the ones of Lucide (ISC
 License), 24 x 24 logical units, drawn with lines in currentColor: the
 widgets that show them tint them with the color of their text, so they
 follow the theme and the states (Rtexture_create_from_svg). Drawn at
 the density they are shown with, sharp on every screen.
 Returns A texture owned by Raven, made on first use and then shared
 (do not destroy it; if it was, the next call makes it again);
 R_INVALID_ID, with an error, when there is no icon of that name.
*>
fn Texture icon_get(ZString name) @inline => (Texture)c::r_icon_get((char*)name);

<* Returns The number of icons shipped with Raven. *>
alias icon_get_count = c::r_icon_get_count;

<* Returns The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out of range. *>
fn ZString icon_get_name(CInt index) @inline => (ZString)c::r_icon_get_name(index);

<* Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL. *>
fn void set_layout_direction(Direction direction) @inline => c::r_set_layout_direction((c::RDirection)direction);

<* The direction the windows use now: R_DIRECTION_LTR or _RTL. *>
fn Direction get_layout_direction() @inline => (Direction)c::r_get_layout_direction();

<*
 Draws a frame of a Lottie animation held in memory into tightly
 packed RGBA8 pixels, fitted in `width` x `height`, without a widget.
 Thread-safe.
 Returns The pixels, to release with Rpixels_free; NULL when the data is not a Lottie animation.
*>
alias lottie_render = c::r_lottie_render;

<*
 Reads what a Lottie animation held in memory is: its size, its
 frames per second and its frames. Each pointer may be NULL. Thread-safe.
 Returns R_FALSE when the data is not a Lottie animation.
*>
fn bool lottie_get_info(void* data, usz size, float* width, float* height, float* frame_rate, double* frame_count) @inline => c::r_lottie_get_info(data, size, width, height, frame_rate, frame_count) != 0;

<* R_TRUE when the system has a spell checker that Raven can use. *>
alias spell_is_supported = c::r_spell_is_supported;

<* The languages the checker has dictionaries for. *>
alias spell_get_language_count = c::r_spell_get_language_count;

fn ZString spell_get_language_at(CInt index) @inline => (ZString)c::r_spell_get_language_at(index);

<*
 The language used when a widget or a call gives none. NULL
 follows the locale again.
 Returns R_FALSE when the checker has no dictionary for it (the default
 of the system is then used).
*>
fn bool spell_set_language(ZString language) @inline => c::r_spell_set_language((char*)language) != 0;

<* The code of the language used by default, as the checker names it; "" when there is no checker. *>
fn ZString spell_get_language() @inline => (ZString)c::r_spell_get_language();

<*
 Checks a text. `language` NULL: the default.
 Returns The number of misspelled words, read with Rspell_get_misspelling.
*>
fn CInt spell_check(ZString text, ZString language) @inline => c::r_spell_check((char*)text, (char*)language);

<* A misspelled word found by the last Rspell_check: bytes [start, end) of its text. *>
alias spell_get_misspelling = c::r_spell_get_misspelling;

<* Returns The number of corrections for a word (best first), read with Rspell_get_suggestion. *>
fn CInt spell_suggest(ZString word, ZString language) @inline => c::r_spell_suggest((char*)word, (char*)language);

<* A correction found by the last Rspell_suggest; valid until the next call. *>
fn ZString spell_get_suggestion(CInt index) @inline => (ZString)c::r_spell_get_suggestion(index);

<* Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session). *>
fn void spell_learn(ZString word, ZString language) @inline => c::r_spell_learn((char*)word, (char*)language);

<* The word is no longer a misspelling, in every language, until the application quits. *>
fn void spell_ignore(ZString word) @inline => c::r_spell_ignore((char*)word);

<* R_TRUE when PDFium can be loaded (it is, the first time this is asked). *>
alias pdf_is_available = c::r_pdf_is_available;

<* Returns R_TRUE when the system can play media here (the framework is there). *>
fn bool media_is_supported() @inline => c::r_media_is_supported() != 0;

<* Returns The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none. *>
fn ZString media_get_backend_name() @inline => (ZString)c::r_media_get_backend_name();

<* A player with nothing loaded, for sound or for pictures drawn by the application. *>
fn Id media_player_create() @inline => (Id)c::r_media_player_create();

<* Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it). *>
fn void media_player_destroy(Id player) @inline => c::r_media_player_destroy((c::Rid)player);

<* Returns R_TRUE while the player exists (a sound of Rsound_play is gone once it ended). *>
fn bool media_player_is_valid(Id player) @inline => c::r_media_player_is_valid((c::Rid)player) != 0;

<*
 Opens a file; it is then paused at its start (R_MEDIA_LOADING,
 then R_MEDIA_PAUSED). What was loaded before is stopped.
 Returns R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
*>
fn bool media_player_load_file(Id player, ZString path) @inline => c::r_media_player_load_file((c::Rid)player, (char*)path) != 0;

<* Opens an address ("https://...", "file:///..."), where the system streams it. *>
fn CInt media_player_load_url(Id player, ZString url) @inline => c::r_media_player_load_url((c::Rid)player, (char*)url);

<* Stops and lets go of what is loaded (R_MEDIA_EMPTY). *>
fn void media_player_close(Id player) @inline => c::r_media_player_close((c::Rid)player);

<* Returns The file or address loaded, "" when none. *>
fn ZString media_player_get_source(Id player) @inline => (ZString)c::r_media_player_get_source((c::Rid)player);

<* Plays. While it loads, it plays as soon as it can; at its end, it starts again. *>
fn void media_player_play(Id player) @inline => c::r_media_player_play((c::Rid)player);

fn void media_player_pause(Id player) @inline => c::r_media_player_pause((c::Rid)player);

<* Pauses and goes back to the start. *>
fn void media_player_stop(Id player) @inline => c::r_media_player_stop((c::Rid)player);

<* Goes to a time, in seconds from the start (playing or paused, it stays so). *>
fn void media_player_seek(Id player, double seconds) @inline => c::r_media_player_seek((c::Rid)player, seconds);

fn MediaState media_player_get_state(Id player) @inline => (MediaState)c::r_media_player_get_state((c::Rid)player);

<* Returns Seconds from the start. *>
fn double media_player_get_position(Id player) @inline => c::r_media_player_get_position((c::Rid)player);

<* Returns Seconds; 0 while it loads, and for a live stream. *>
fn double media_player_get_duration(Id player) @inline => c::r_media_player_get_duration((c::Rid)player);

<* Returns R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels. *>
fn bool media_player_get_video_size(Id player, CInt* width, CInt* height) @inline => c::r_media_player_get_video_size((c::Rid)player, width, height) != 0;

fn CInt media_player_has_audio(Id player) @inline => c::r_media_player_has_audio((c::Rid)player);

<* Returns Why it cannot be played, "" when all is well. *>
fn ZString media_player_get_error(Id player) @inline => (ZString)c::r_media_player_get_error((c::Rid)player);

<* The loudness, 0 (silent) to 1 (as recorded, the default). *>
fn void media_player_set_volume(Id player, float volume) @inline => c::r_media_player_set_volume((c::Rid)player, volume);

fn float media_player_get_volume(Id player) @inline => c::r_media_player_get_volume((c::Rid)player);

fn void media_player_set_muted(Id player, CInt muted) @inline => c::r_media_player_set_muted((c::Rid)player, muted);

fn CInt media_player_is_muted(Id player) @inline => c::r_media_player_is_muted((c::Rid)player);

<* R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent). *>
fn void media_player_set_loop(Id player, CInt loop) @inline => c::r_media_player_set_loop((c::Rid)player, loop);

fn CInt media_player_get_loop(Id player) @inline => c::r_media_player_get_loop((c::Rid)player);

<* The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can). *>
fn void media_player_set_rate(Id player, float rate) @inline => c::r_media_player_set_rate((c::Rid)player, rate);

fn float media_player_get_rate(Id player) @inline => c::r_media_player_get_rate((c::Rid)player);

<*
 The picture of now, as a texture to draw (Rdraw_image, an
 Image): brought up to date by this call, so call it each time you
 draw, from the UI thread. The same texture all along, while the size of
 the picture stays the same. R_INVALID_ID before the first picture.
*>
fn Texture media_player_get_texture(Id player) @inline => (Texture)c::r_media_player_get_texture((c::Rid)player);

<* Returns The pictures taken from the stream since it was loaded (a measure of the frame rate, a test). *>
fn CInt media_player_get_frame_count(Id player) @inline => c::r_media_player_get_frame_count((c::Rid)player);

<* Called when the player changes; `player` is the player itself, even for the player of a VideoView. *>
fn void media_player_set_event_callback(Id player, MediaEventCallback callback, void* user_data) @inline => c::r_media_player_set_event_callback((c::Rid)player, (c::RMediaEventCallback)callback, user_data);

<*
 Plays a sound once, for the interface (a click, a chime), and
 forgets it: the player it makes deletes itself at the end, or on an
 error. Several play at once.
 Returns That player, valid until the sound ends (to stop it sooner);
 R_INVALID_ID when it cannot be played.
*>
fn Id sound_play(ZString path, float volume) @inline => (Id)c::r_sound_play((char*)path, volume);

<* Stops every sound of Rsound_play. *>
alias sound_stop_all = c::r_sound_stop_all;

fn Id pdf_document_create() @inline => (Id)c::r_pdf_document_create();

fn void pdf_document_delete(Id document) @inline => c::r_pdf_document_delete((c::Rid)document);

<* The information of the document, shown by readers (the title in their window). *>
fn void pdf_document_set_title(Id document, ZString title) @inline => c::r_pdf_document_set_title((c::Rid)document, (char*)title);

fn void pdf_document_set_author(Id document, ZString author) @inline => c::r_pdf_document_set_author((c::Rid)document, (char*)author);

fn void pdf_document_set_subject(Id document, ZString subject) @inline => c::r_pdf_document_set_subject((c::Rid)document, (char*)subject);

<* Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size. *>
fn CInt pdf_document_add_page(Id document, float width, float height) @inline => c::r_pdf_document_add_page((c::Rid)document, width, height);

fn CInt pdf_document_get_page_count(Id document) @inline => c::r_pdf_document_get_page_count((c::Rid)document);

fn void pdf_document_set_fill_color(Id document, float r, float g, float b, float a) @inline => c::r_pdf_document_set_fill_color((c::Rid)document, r, g, b, a);

fn void pdf_document_set_stroke_color(Id document, float r, float g, float b, float a) @inline => c::r_pdf_document_set_stroke_color((c::Rid)document, r, g, b, a);

<* Width of the lines and outlines, in points (default 1). *>
fn void pdf_document_set_line_width(Id document, float width) @inline => c::r_pdf_document_set_line_width((c::Rid)document, width);

<* A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint. *>
fn void pdf_document_draw_rect(Id document, float x, float y, float width, float height, float radius, uint paint) @inline => c::r_pdf_document_draw_rect((c::Rid)document, x, y, width, height, radius, paint);

<* The ellipse inside a rectangle. *>
fn void pdf_document_draw_ellipse(Id document, float x, float y, float width, float height, uint paint) @inline => c::r_pdf_document_draw_ellipse((c::Rid)document, x, y, width, height, paint);

<* A line in the stroke color. *>
fn void pdf_document_draw_line(Id document, float x1, float y1, float x2, float y2) @inline => c::r_pdf_document_draw_line((c::Rid)document, x1, y1, x2, y2);

<*
 Adds a TrueType font (.ttf) to the document (the data is
 copied, and embedded in the file). Returns its number for
 Rpdf_document_set_font, -1 when it is not a TrueType font.
*>
fn CInt pdf_document_add_font(Id document, ZString data, usz data_size) @inline => c::r_pdf_document_add_font((c::Rid)document, (char*)data, data_size);

fn CInt pdf_document_add_font_from_file(Id document, ZString path) @inline => c::r_pdf_document_add_font_from_file((c::Rid)document, (char*)path);

<* The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle. *>
fn void pdf_document_set_font(Id document, CInt font, float size, uint style) @inline => c::r_pdf_document_set_font((c::Rid)document, font, size, style);

<* Distance between two lines of text in the current font. *>
fn float pdf_document_get_line_height(Id document) @inline => c::r_pdf_document_get_line_height((c::Rid)document);

<* Width of a text in the current font, in points (of its widest line). *>
fn float pdf_document_measure_text(Id document, ZString text) @inline => c::r_pdf_document_measure_text((c::Rid)document, (char*)text);

<*
 Text in the fill color, the top of its first line at y ('\n'
 starts a line below). Returns its width.
*>
fn float pdf_document_draw_text(Id document, float x, float y, ZString text) @inline => c::r_pdf_document_draw_text((c::Rid)document, x, y, (char*)text);

<*
 Text wrapped at the spaces to fit `width`, each line placed by
 `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
 height it took.
*>
fn float pdf_document_draw_paragraph(Id document, float x, float y, float width, ZString text, HAlign align) @inline => c::r_pdf_document_draw_paragraph((c::Rid)document, x, y, width, (char*)text, (c::RHAlign)align);

<*
 A picture of RGBA8 pixels stretched over a rectangle. A width or
 height of 0 keeps the proportions of the picture; both 0: 96 pixels per inch.
*>
fn void pdf_document_draw_image(Id document, float x, float y, float width, float height, char* rgba, CInt pixels_width, CInt pixels_height) @inline => c::r_pdf_document_draw_image((c::Rid)document, x, y, width, height, rgba, pixels_width, pixels_height);

<*
 What a window shows (Rwindow_capture), as a picture: a report of
 the screen, a chart. A width and height of 0: the size it has on the
 screen. Returns R_FALSE when the window cannot be captured.
*>
fn CInt pdf_document_draw_window(Id document, Id window, float x, float y, float width, float height) @inline => c::r_pdf_document_draw_window((c::Rid)document, (c::Rid)window, x, y, width, height);

<* Writes the file. Returns R_FALSE when it cannot be written. *>
fn CInt pdf_document_save(Id document, ZString path) @inline => c::r_pdf_document_save((c::Rid)document, (char*)path);

<* The file in memory (followed by a '\0' not counted), to release with Rmemory_free; `size` receives its length. *>
fn ZString pdf_document_save_memory(Id document, usz* size) @inline => (ZString)c::r_pdf_document_save_memory((c::Rid)document, size);

<*
 Prints a PDF document with the print system: on macOS the print
 panel, on Windows the print dialog (the pages are drawn by PDFium, see
 PDF VIEW), on Linux and the other systems CUPS (lp or lpr) after a
 dialog of Raven that chooses the printer. It waits until the job is
 sent. `desc` may be NULL. Returns R_FALSE when cancelled or when it
 cannot print. Not in the browser.
*>
fn CInt pdf_print(PdfPrintDesc* desc, ZString data, usz data_size) @inline => c::r_pdf_print((c::RPdfPrintDesc*)desc, (char*)data, data_size);

fn CInt pdf_print_file(PdfPrintDesc* desc, ZString path) @inline => c::r_pdf_print_file((c::RPdfPrintDesc*)desc, (char*)path);

<* Prints a document written by the application. *>
fn CInt pdf_document_print(Id document, PdfPrintDesc* desc) @inline => c::r_pdf_document_print((c::Rid)document, (c::RPdfPrintDesc*)desc);

<*
 Declares a language, or replaces the one that has this name: to
 add words to a built-in language, read it with Rlanguage_get, change
 what you want and register it again. The strings are copied.
*>
fn CInt language_register(LanguageDesc* desc) @inline => c::r_language_register((c::RLanguageDesc*)desc);

<* Reads the description of a language. The strings belong to the library. Returns R_FALSE when it is unknown. *>
fn CInt language_get(ZString name, LanguageDesc* desc) @inline => c::r_language_get((char*)name, (c::RLanguageDesc*)desc);

alias language_get_count = c::r_language_get_count;

fn ZString language_get_name(CInt index) @inline => (ZString)c::r_language_get_name(index);

<* Returns The name of the language of a file, from its extension, or NULL. *>
fn ZString language_for_file(ZString path) @inline => (ZString)c::r_language_for_file((char*)path);

<*
 Color of a kind of token in the theme in use, instead of the
 one Raven picks for dark and for light themes. Theme files set them
 with <Syntax Keyword="#FF7AB2" String="..."/>.
*>
fn void theme_set_token_color(Token token, float r, float g, float b, float a) @inline => c::r_theme_set_token_color((c::RToken)token, r, g, b, a);

fn void theme_get_token_color(Token token, float* r, float* g, float* b, float* a) @inline => c::r_theme_get_token_color((c::RToken)token, r, g, b, a);

<* Back to the colors Raven picks. *>
alias theme_clear_token_colors = c::r_theme_clear_token_colors;

<*
 A short text on the icon of the application: a number of unread
 messages, "!". macOS: the badge of the Dock. Windows: a small round
 icon on the taskbar buttons of the windows, drawn from the text (one
 to three characters fit). Linux: a number only (the text is read as
 one; anything else shows nothing). NULL or "": no badge.
*>
fn CInt taskbar_set_badge(ZString text) @inline => c::r_taskbar_set_badge((char*)text);

<*
 The menu of the icon of the application in the Dock (macOS),
 above the entries of the system. A MENU without a parent: its
 MenuItems fire as when chosen in a window (clicked callback, action),
 and what changes in it shows the next time the menu opens.
 R_INVALID_ID: none. R_FALSE where the system has no such menu.
*>
fn CInt taskbar_set_menu(Id menu) @inline => c::r_taskbar_set_menu((c::Rid)menu);

<*
 The tasks of the jump list of Windows (right click on the button
 of the application in the taskbar, or on its tile in the Start menu).
 Choosing one starts the application again with its arguments: the
 application reads them as any other command line. count 0: none.
 R_FALSE where there is no jump list.
*>
fn CInt taskbar_set_jump_list(JumpTask* tasks, CInt count) @inline => c::r_taskbar_set_jump_list((c::RJumpTask*)tasks, count);

<* Red, green, blue (0..1) to hue (0..360), saturation, value (0..1). *>
alias color_rgb_to_hsv = c::r_color_rgb_to_hsv;

alias color_hsv_to_rgb = c::r_color_hsv_to_rgb;

<*
 The differences between two texts as a unified diff (the format
 of `diff -u` and `git diff`), with `context` unchanged lines around each
 change (3 is usual). `left_name` and `right_name` follow `---` and `+++`
 (NULL: "a" and "b"). `flags`: RDiffFlags. It touches nothing else of
 the library: it may be called from any thread.
 Returns The patch followed by a '\0' (an empty text when the texts are
 the same), to release with Rmemory_free; NULL when a text is NULL.
 `size` receives its length in bytes, and may be NULL.
*>
fn ZString diff_unified(ZString left, ZString right, ZString left_name, ZString right_name, CInt context, uint flags, usz* size) @inline => (ZString)c::r_diff_unified((char*)left, (char*)right, (char*)left_name, (char*)right_name, context, flags, size);

<* The number of changes (runs of lines removed and / or added) between two texts. Any thread. *>
fn CInt diff_count_changes(ZString left, ZString right, uint flags) @inline => c::r_diff_count_changes((char*)left, (char*)right, flags);

<*
 Reads a text without drawing it: what an editor checks as the
 user types. Callable from any thread.
 Returns The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
*>
fn MermaidKind mermaid_check(ZString source, CInt* error_line) @inline => (MermaidKind)c::r_mermaid_check((char*)source, error_line);

<*
 What the first error of a text is ("unknown statement \"foo\""),
 to release with Rmemory_free; NULL when the text has none. `size`
 receives its length in bytes, and may be NULL. Callable from any thread.
*>
fn ZString mermaid_check_message(ZString source, usz* size) @inline => (ZString)c::r_mermaid_check_message((char*)source, size);

<*
 Shows a widget as a dialog of a window. The window takes
 ownership of `content`: it is deleted when the dialog closes, so read
 what you need from it before, or in `closed`.
 The Escape key dismisses the dialog (result 0).
*>
fn void dialog_open(Id window, Id content, DialogClosedCallback closed, void* user_data) @inline => c::r_dialog_open((c::Rid)window, (c::Rid)content, (c::RDialogClosedCallback)closed, user_data);

<*
 Closes the dialog that contains a widget (the content itself or
 anything inside it: the button that was clicked).
*>
fn void dialog_close(Id widget, CInt result) @inline => c::r_dialog_close((c::Rid)widget, result);

<* Shows a dialog and waits until it closes. Returns its result. *>
fn CInt dialog_run(Id window, Id content) @inline => c::r_dialog_run((c::Rid)window, (c::Rid)content);

<*
 Shows a widget as a popup over the window, its top-left corner at
 x, y (window coordinates; moved to stay inside the window): a search box,
 a palette, a picker. Unlike a dialog it does not block the window: a click
 outside it, or Escape, closes it. The application keeps the content (it is
 not deleted on close) and can open it again. `closed` (may be NULL) is
 called when it closes, with the result given to Rpopup_close (0 when dismissed).
 The content draws its own background (a Border with a Background...).
*>
fn void popup_open(Id window, Id content, float x, float y, DialogClosedCallback closed, void* user_data) @inline => c::r_popup_open((c::Rid)window, (c::Rid)content, x, y, (c::RDialogClosedCallback)closed, user_data);

<* Closes the popup that contains a widget (the content or anything inside it). *>
fn void popup_close(Id widget, CInt result) @inline => c::r_popup_close((c::Rid)widget, result);

<* Returns R_TRUE while the widget is shown as a popup. *>
fn bool popup_is_open(Id content) @inline => c::r_popup_is_open((c::Rid)content) != 0;

<* Shows a message with buttons and waits for the answer. *>
fn MessageResult message_box(Id window, ZString title, ZString text, MessageButtons buttons) @inline => (MessageResult)c::r_message_box((c::Rid)window, (char*)title, (char*)text, (c::RMessageButtons)buttons);

<*
 Asks for a file to open.
 Returns The path (UTF-8), valid until the next file dialog, or NULL when the user cancelled.
*>
fn ZString file_dialog_open(FileDialogDesc* desc) @inline => (ZString)c::r_file_dialog_open((c::RFileDialogDesc*)desc);

<* Asks where to save a file. An existing file was confirmed by the user. *>
fn ZString file_dialog_save(FileDialogDesc* desc) @inline => (ZString)c::r_file_dialog_save((c::RFileDialogDesc*)desc);

<* Asks for a folder. *>
fn ZString file_dialog_select_folder(FileDialogDesc* desc) @inline => (ZString)c::r_file_dialog_select_folder((c::RFileDialogDesc*)desc);

<* What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE. *>
alias file_dialog_get_result_count = c::r_file_dialog_get_result_count;

fn ZString file_dialog_get_result(CInt index) @inline => (ZString)c::r_file_dialog_get_result(index);

<*
 Registers a file held in memory under a path: every file Raven
 reads (XML documents and their Include, Source and Font attributes,
 themes, textures, fonts, Rfile_read) is looked up here first, so that
 resources embedded in the executable need no file beside it. A relative
 path names the file as it is written in the XML once joined to the
 folder of the document that names it (Rxml_set_base_path for a
 document given as text), e.g. "ui/editor.xml". Paths compare with '/'
 and '\\' alike. Memory files are not watched for live reload. Call it
 after Rinit; Rshutdown forgets every file.
*>
fn CInt file_register_memory(ZString path, void* data, usz size, bool copy) @inline => c::r_file_register_memory((char*)path, data, size, (CInt)copy);

fn void file_unregister_memory(ZString path) @inline => c::r_file_unregister_memory((char*)path);

<* R_TRUE when `path` is a file registered with Rfile_register_memory. *>
fn CInt file_is_memory(ZString path) @inline => c::r_file_is_memory((char*)path);

<*
 Whole files, with UTF-8 paths on every platform.
 On Android and iOS, a relative path that names no file held in memory
 and no file on disk is read from the app's package (the APK's assets/,
 the bundle's resources), and so is every file Raven reads by its path.
 Returns Rfile_read: the content followed by a '\0', to release with
 Rmemory_free; NULL when the file cannot be read. `size` may be NULL.
*>
fn ZString file_read(ZString path, usz* size) @inline => (ZString)c::r_file_read((char*)path, size);

fn CInt file_write(ZString path, void* data, usz size) @inline => c::r_file_write((char*)path, data, size);

<* Returns R_TRUE when the system took the notification. *>
fn bool notification_show(ZString title, ZString body, NotificationUrgency urgency) @inline => c::r_notification_show((char*)title, (char*)body, (c::RNotificationUrgency)urgency) != 0;

<*
 R_FALSE when the system shows no notifications here (Rnotification_show then always uses
 the fallback): the null platform, no notification server on Linux, an executable outside of a
 bundle on macOS.
*>
alias notification_is_supported = c::r_notification_is_supported;

<* Called with the notifications the system could not show; NULL: none. *>
fn void notification_set_fallback(NotificationFallback callback, void* user_data) @inline => c::r_notification_set_fallback((c::RNotificationFallback)callback, user_data);

<*
 Called when the user clicks a notification of Rnotification_show
 (on the UI thread), as R_NOTIFICATION_ACTIVATED of
 Rnotification_set_callback, which also tells which one. NULL: none.
*>
fn void notification_set_clicked_callback(NotificationClickedCallback callback, void* user_data) @inline => c::r_notification_set_clicked_callback((c::RNotificationClickedCallback)callback, user_data);

<*
 Shows a notification described by `desc` (see RNotificationDesc).
 Returns R_TRUE when the system took it; R_FALSE when it went to the fallback (or nowhere).
*>
fn bool notification_show_desc(NotificationDesc* desc) @inline => c::r_notification_show_desc((c::RNotificationDesc*)desc) != 0;

<* Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called. *>
fn void notification_close(ZString tag) @inline => c::r_notification_close((char*)tag);

fn void notification_set_callback(NotificationCallback callback, void* user_data) @inline => c::r_notification_set_callback((c::RNotificationCallback)callback, user_data);

<*
 R_TRUE (the default): a click on a notification (not on one of
 its buttons) brings its window back before the callback is called:
 shown again if it was hidden or minimized, in front, with the keyboard.
 R_FALSE: the application does what it wants in the callback.
*>
fn void notification_set_bring_to_front(bool enabled) @inline => c::r_notification_set_bring_to_front((CInt)enabled);

<*
 A Toast that shows the notifications the system could not show,
 with their title, icon and buttons; a click on one, or on a button, is
 reported to Rnotification_set_callback as for the system's. Put it in
 an Overlay (Queue="Stack" shows several at once). It takes the place
 of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
*>
fn void notification_set_fallback_toast(Id toast) @inline => c::r_notification_set_fallback_toast((c::Rid)toast);

<* Whether the notifications of the system have that feature here (R_FALSE where there are none). *>
fn CInt notification_supports(NotificationFeature feature) @inline => c::r_notification_supports((c::RNotificationFeature)feature);

<*
 What the user answered, without asking. Cheap: the platform
 remembers it. On iOS the status of notifications is known shortly after
 the start (R_PERMISSION_NOT_ASKED until then).
*>
fn PermissionStatus permission_get_status(Permission permission) @inline => (PermissionStatus)c::r_permission_get_status((c::RPermission)permission);

<*
 Asks the user, with the question of the system, when the status
 is R_PERMISSION_NOT_ASKED or R_PERMISSION_DENIED; otherwise only answers
 with the status. Several requests for the same permission share one
 question. `callback` may be NULL.
*>
fn void permission_request(Permission permission, PermissionCallback callback, void* user_data) @inline => c::r_permission_request((c::RPermission)permission, (c::RPermissionCallback)callback, user_data);

<*
 Opens the page of the application in the Settings of the system,
 where the user changes what was refused for good (R_PERMISSION_BLOCKED).
 Returns R_FALSE when the platform has no such page.
*>
fn bool permission_open_settings() @inline => c::r_permission_open_settings() != 0;

<* Returns The name of a permission or a status ("camera", "granted"...), for logs. *>
fn ZString permission_to_string(Permission permission) @inline => (ZString)c::r_permission_to_string((c::RPermission)permission);

fn ZString permission_status_to_string(PermissionStatus status) @inline => (ZString)c::r_permission_status_to_string((c::RPermissionStatus)status);

<* Asks for one file to read (several with R_FILE_DIALOG_MULTIPLE). `desc` may be NULL. *>
fn void file_open_async(FileDialogDesc* desc, DeviceCallback callback, void* user_data) @inline => c::r_file_open_async((c::RFileDialogDesc*)desc, (c::RDeviceCallback)callback, user_data);

<*
 Saves `size` bytes (copied: `data` may be freed at once) as a
 file where the user chooses, proposed under `desc->file_name`. The
 callback gives the file as saved: its name, and its path on desktops.
*>
fn void file_save_async(FileDialogDesc* desc, void* data, usz size, DeviceCallback callback, void* user_data) @inline => c::r_file_save_async((c::RFileDialogDesc*)desc, data, size, (c::RDeviceCallback)callback, user_data);

<* Same as Rfile_save_async, for a file that already exists (a path Raven can read), copied where the user chooses. *>
fn void file_export_async(FileDialogDesc* desc, ZString path, DeviceCallback callback, void* user_data) @inline => c::r_file_export_async((c::RFileDialogDesc*)desc, (char*)path, (c::RDeviceCallback)callback, user_data);

<* Asks for a folder: desktops only for now (R_DEVICE_UNSUPPORTED on iOS and Android). *>
fn void file_select_folder_async(FileDialogDesc* desc, DeviceCallback callback, void* user_data) @inline => c::r_file_select_folder_async((c::RFileDialogDesc*)desc, (c::RDeviceCallback)callback, user_data);

<* Returns R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator). *>
fn bool camera_is_available() @inline => c::r_camera_is_available() != 0;

<*
 Shows the camera of the system to take one photo. It asks for
 R_PERMISSION_CAMERA first when needed (R_DEVICE_DENIED when refused).
 The photo is a JPEG file in the cache of the application, with its
 size in pixels, upright.
*>
fn void camera_take_photo(DeviceCallback callback, void* user_data) @inline => c::r_camera_take_photo((c::RDeviceCallback)callback, user_data);

<*
 Shows the photo picker of the system (desktops: a file dialog for
 images). No permission is needed: the application only sees what the
 user picks. Each photo is a file Raven can load (iOS: converted to JPEG
 when it is HEIC).
*>
fn void photo_pick(CInt max_count, DeviceCallback callback, void* user_data) @inline => c::r_photo_pick(max_count, (c::RDeviceCallback)callback, user_data);

<* Returns R_TRUE when the device can play haptics (a phone; never a desktop). *>
fn bool haptic_is_supported() @inline => c::r_haptic_is_supported() != 0;

<*
 A short vibration, as the controls of the system play when
 touched. Nothing happens where there are none, or when the user turned
 them off. @return R_TRUE when it was handed to the system.
*>
fn bool haptic_play(Haptic haptic) @inline => c::r_haptic_play((c::RHaptic)haptic) != 0;

<*
 Shows the share sheet of the system with a text and / or a file,
 to send them to another application (mail, chat, Files...). The
 callback says R_DEVICE_DONE once something was chosen (Android: once the
 sheet was shown; it does not tell more), R_DEVICE_CANCELLED when it was
 closed. R_DEVICE_UNSUPPORTED on desktops.
*>
fn void share_show(ShareDesc* desc, DeviceCallback callback, void* user_data) @inline => c::r_share_show((c::RShareDesc*)desc, (c::RDeviceCallback)callback, user_data);

<*
 Sets the function that gets the answers to requests made before
 a restart. Set it at the start, after Rinit: the answers waiting are
 then given to it, and those that come later too, on the UI thread at a
 later frame (never inside this call), each once. Until a callback is
 set they are kept (Android: also across further restarts, for a day).
 `callback` NULL keeps them again. Forgotten by Rshutdown.
*>
fn void device_set_restored_callback(DeviceRestoredCallback callback, void* user_data) @inline => c::r_device_set_restored_callback((c::RDeviceRestoredCallback)callback, user_data);

<* Pushes a spring away from its target (units per second): it bounces back. *>
fn void spring_kick(Spring* spring, float velocity) @inline => c::r_spring_kick((c::RSpring*)spring, velocity);

<* Puts a spring at rest on a value, without animation. *>
fn void spring_set(Spring* spring, float value) @inline => c::r_spring_set((c::RSpring*)spring, value);

<* A built-in effect, created the first time it is asked for. *>
fn Shader effect_get(Effect effect) @inline => (Shader)c::r_effect_get((c::REffect)effect);

<* A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID. *>
fn Shader effect_find(ZString name) @inline => (Shader)c::r_effect_find((char*)name);

fn ZString effect_get_name(Effect effect) @inline => (ZString)c::r_effect_get_name((c::REffect)effect);

<* Its colors and parameters when nothing else is given (Rshader_look_init uses them). *>
fn void effect_get_defaults(Effect effect, ShaderLook* look) @inline => c::r_effect_get_defaults((c::REffect)effect, (c::RShaderLook*)look);

<*
 A folder looked into after the one of the document (see above),
 and the first one for the documents given from memory. NULL or "": none.
*>
fn void xml_set_base_path(ZString path) @inline => c::r_xml_set_base_path((char*)path);

<*
 Turns auto-loading on or off (see above). It is on by default;
 the environment variable RAVEN_AUTO_LOAD=0 turns it off without
 rebuilding. Turned off, the register functions are the only way in;
 the places where paths are looked for stay the same.
*>
fn void xml_set_auto_load(bool enabled) @inline => c::r_xml_set_auto_load((CInt)enabled);

alias xml_get_auto_load = c::r_xml_get_auto_load;

<*
 Turns live reload on or off. It is on by default, except in
 the browser (Emscripten), where watching files would keep the page
 drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
 default without rebuilding. When off, files are never looked at again.
*>
fn void xml_set_live_reload(bool enabled) @inline => c::r_xml_set_live_reload((CInt)enabled);

alias xml_get_live_reload = c::r_xml_get_live_reload;

fn void xml_set_reload_callback(XmlReloadCallback callback, void* user_data) @inline => c::r_xml_set_reload_callback((c::RXmlReloadCallback)callback, user_data);

<*
 Looks at the files now, without waiting for the next look
 (there are five per second), even when live reload is off.
 Returns The number of files found changed.
*>
alias xml_check_files = c::r_xml_check_files;

<*
 Reads the <Widget Name="..."> declarations of a document (its
 root, or the children of a <Widgets> root) so that the tags they
 declare can be used in the documents loaded afterwards.
 Returns The number of tags declared.
*>
fn CInt xml_register_widgets(ZString xml, usz size) @inline => c::r_xml_register_widgets((char*)xml, size);

fn CInt xml_register_widgets_from_file(ZString path) @inline => c::r_xml_register_widgets_from_file((char*)path);

fn void xml_unregister_widget(ZString name) @inline => c::r_xml_unregister_widget((char*)name);

fn CInt xml_is_widget_registered(ZString name) @inline => c::r_xml_is_widget_registered((char*)name);

<* The declared tags, for tools that list them. *>
alias xml_get_registered_widget_count = c::r_xml_get_registered_widget_count;

fn ZString xml_get_registered_widget_name(CInt index) @inline => (ZString)c::r_xml_get_registered_widget_name(index);

<*
 Registers a tag (or replaces what it was registered with).
 Returns R_FALSE when the name is the one of a widget of Raven, or when too many tags are registered (64).
*>
fn void? xml_register_tag(ZString tag, XmlTagCreateCallback create, XmlTagAttributeCallback set_attribute, void* user_data)
{
	if (!c::r_xml_register_tag((char*)tag, (c::RXmlTagCreateCallback)create, (c::RXmlTagAttributeCallback)set_attribute, user_data)) return last_fault()~;
}

fn void xml_unregister_tag(ZString tag) @inline => c::r_xml_unregister_tag((char*)tag);

fn CInt xml_is_tag_registered(ZString tag) @inline => c::r_xml_is_tag_registered((char*)tag);

<*
 The path of a file named in a document: as the attributes
 Source of Raven read it, looked for where files are looked for (see
 Rxml_set_base_path): the folder of the document being loaded (while it
 loads) and its subfolders, the base path, the current folder, PATH.
 When no place holds it, the path it would have next to the document
 (else in the base path). For the attributes of the tags made by code
 that name files.
 Returns The path; valid until the next call.
*>
fn ZString xml_resolve_path(ZString path) @inline => (ZString)c::r_xml_resolve_path((char*)path);

<* The tags of the library, <Window> included. Those declared with <Widget> are listed by Rxml_get_registered_widget_name. *>
alias xml_get_tag_count = c::r_xml_get_tag_count;

fn ZString xml_get_tag_name(CInt index) @inline => (ZString)c::r_xml_get_tag_name(index);

<* Returns One line about a tag, "" when there is nothing to say. *>
fn ZString xml_get_tag_description(ZString tag) @inline => (ZString)c::r_xml_get_tag_description((char*)tag);

<* Returns 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2. *>
fn CInt xml_get_tag_children(ZString tag) @inline => c::r_xml_get_tag_children((char*)tag);

<*
 The attributes of a tag: its own first, then those every widget
 has, then those of its place in its parent. For a tag declared with
 <Widget>, its own are its parameters.
*>
fn CInt xml_get_attribute_count(ZString tag) @inline => c::r_xml_get_attribute_count((char*)tag);

fn CInt xml_get_attribute_info(ZString tag, CInt index, XmlAttributeInfo* info) @inline => c::r_xml_get_attribute_info((char*)tag, index, (c::RXmlAttributeInfo*)info);

<*
 Loads a script given as text (not an XML document): its
 functions become actions, its globals are initialized.
 Returns R_FALSE when it has an error (nothing of it is installed).
*>
fn bool script_load(ZString source, usz size, ZString name) @inline => c::r_script_load((char*)source, size, (char*)name) != 0;

<* The same from a file (.rvs). *>
fn CInt script_load_file(ZString path) @inline => c::r_script_load_file((char*)path);

<*
 Checks a script, or the scripts of an XML document and the
 functions its widgets name, without running anything nor building a
 widget. The diagnostics are reported as usual.
 Returns The number of errors.
*>
fn CInt script_check(ZString source, usz size, ZString name) @inline => c::r_script_check((char*)source, size, (char*)name);

<* Returns The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read. *>
fn CInt script_check_file(ZString path) @inline => c::r_script_check_file((char*)path);

<*
 Formats a script: one statement per line, blocks indented,
 spaces around operators; comments are kept.
 Returns The text, valid until the next call; NULL when the script has a
 syntax error (it is not changed).
*>
fn ZString script_format(ZString source, usz size, ZString indent) @inline => (ZString)c::r_script_format((char*)source, size, (char*)indent);

<* Removes every script function (their actions are unbound) and every global. Not while a script runs. *>
alias script_reset = c::r_script_reset;

<* Returns R_TRUE when a script function has that name. *>
fn bool script_has_function(ZString name) @inline => c::r_script_has_function((char*)name) != 0;

<*
 R_FALSE: the <Script> elements of the documents are read but not
 compiled nor run (a design tool that shows interfaces without running
 them). On by default.
*>
fn void script_set_enabled(bool enabled) @inline => c::r_script_set_enabled((CInt)enabled);

alias script_is_enabled = c::r_script_is_enabled;

<* The limits of the scripts. 0 keeps a value. *>
alias script_set_limits = c::r_script_set_limits;

fn void script_set_log_callback(ScriptLogCallback callback, void* user_data) @inline => c::r_script_set_log_callback((c::RScriptLogCallback)callback, user_data);

fn void script_set_diagnostic_callback(ScriptDiagnosticCallback callback, void* user_data) @inline => c::r_script_set_diagnostic_callback((c::RScriptDiagnosticCallback)callback, user_data);

<* Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an error. *>
fn CInt locale_load_csv(ZString path) @inline => c::r_locale_load_csv((char*)path);

<* Same, from text in memory (UTF-8). *>
fn CInt locale_load_csv_from_memory(ZString csv, usz size) @inline => c::r_locale_load_csv_from_memory((char*)csv, size);

<* Forgets every table. *>
alias locale_clear = c::r_locale_clear;

<* Adds or replaces one text of one language. *>
fn void locale_set_text(ZString language, ZString key, ZString text) @inline => c::r_locale_set_text((char*)language, (char*)key, (char*)text);

<* Number of languages in the tables, and their codes, in the order of the columns. *>
alias locale_get_language_count = c::r_locale_get_language_count;

fn ZString locale_get_language_at(CInt index) @inline => (ZString)c::r_locale_get_language_at(index);

<*
 Chooses the language: an exact code ("pt-BR"), or its first part
 ("pt") when the tables have no such column. Every widget that shows a key
 is updated, and the layout of the windows follows its direction (an
 Arabic, Hebrew, Persian or Urdu language is laid out from right to left,
 see Rset_layout_direction). Returns R_FALSE when no column matches (the
 language is set all the same: the texts fall back).
*>
fn CInt locale_set_language(ZString code) @inline => c::r_locale_set_language((char*)code);

fn ZString locale_get_language() @inline => (ZString)c::r_locale_get_language();

<* The language of the user, from the system ("fr-FR", "en-US"...). *>
fn ZString locale_get_system_language() @inline => (ZString)c::r_locale_get_system_language();

<* The language whose texts are shown when the current one has none (default: the first column). *>
fn void locale_set_fallback_language(ZString code) @inline => c::r_locale_set_fallback_language((char*)code);

<* R_TRUE when the language is written from right to left. *>
alias locale_is_rtl = c::r_locale_is_rtl;

<* Called after the language or the tables changed (the widgets are already updated). *>
fn void locale_set_changed_callback(LocaleChangedCallback callback, void* user_data) @inline => c::r_locale_set_changed_callback((c::RLocaleChangedCallback)callback, user_data);

<* The text of a key in the current language (see the fallbacks above). Never NULL. *>
fn ZString tr(ZString key) @inline => (ZString)c::r_tr((char*)key);

<* R_TRUE when the key has a text in the current language or the fallback one. *>
fn CInt tr_exists(ZString key) @inline => c::r_tr_exists((char*)key);

<*
 The text of a key with its {0} {1} ... replaced by the arguments
 (translators may put them in any order). "{{" is a brace.
*>
fn ZString tr_format(ZString key, ZString* args, CInt arg_count) @inline => (ZString)c::r_tr_format((char*)key, (char**)args, arg_count);

<*
 The plural form of a key for a count: the key followed by the CLDR
 category of the count in the current language (".zero", ".one", ".two",
 ".few", ".many", ".other"), else ".other", else the key itself. {n} is
 replaced by the count, written in the conventions of the language.
*>
fn ZString tr_plural(ZString key, CInt count) @inline => (ZString)c::r_tr_plural((char*)key, count);

<* A number written in the conventions of the language: decimal separator and digit grouping ("1 234,5" in French). *>
fn ZString locale_format_number(double value, CInt decimals) @inline => (ZString)c::r_locale_format_number(value, decimals);

<*
 Forces the clock of every time shown (a setting of the
 application): R_CLOCK_12_HOUR, R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default)
 to follow the locale. A TimePicker can still choose its own (Clock="24").
*>
fn void locale_set_clock(Clock clock) @inline => c::r_locale_set_clock((c::RClock)clock);

fn Clock locale_get_clock() @inline => (Clock)c::r_locale_get_clock();

<*
 R_TRUE when times are shown on 12 hours with AM and PM. With
 Rlocale_set_clock, what it forces; else, when the application chose a
 language (Rlocale_set_language), the usage of that language (from CLDR:
 en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most
 others 24); else the setting of the user on the system (Windows, macOS,
 the LC_TIME of Linux), or the usage of the language of the system.
*>
alias locale_uses_12_hour_clock = c::r_locale_uses_12_hour_clock;

<* "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the tables have them. Never NULL. *>
fn ZString locale_get_day_period(CInt pm) @inline => (ZString)c::r_locale_get_day_period(pm);

<* A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05". *>
fn ZString locale_format_time(CInt hour, CInt minute, CInt second, CInt show_seconds) @inline => (ZString)c::r_locale_format_time(hour, minute, second, show_seconds);

<*
 The zone of the system ("Europe/Paris"): the TZ variable, the
 link /etc/localtime, else what the system says; "UTC" when it says
 nothing. Valid until the next call.
*>
fn ZString timezone_get_system() @inline => (ZString)c::r_timezone_get_system();

<*
 The folder of the tz database (the files "Europe/Paris"...), or
 the packed tzdata file of Android, to read instead of the system's: for
 a database shipped with the application, or tests. It is then the only
 one read. NULL: the system's (or the TZDIR variable). Forgets the zones
 read so far.
*>
fn void timezone_set_directory(ZString path) @inline => c::r_timezone_set_directory((char*)path);

<*
 R_TRUE when the zone is known. Every function takes a name of
 the tz database, "UTC", a POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or
 NULL / "" for the zone of the system.
*>
fn CInt timezone_is_valid(ZString zone) @inline => c::r_timezone_is_valid((char*)zone);

<* The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone. *>
fn CInt timezone_to_local(ZString zone, double utc, CInt* year, CInt* month, CInt* day, CInt* hour, CInt* minute, CInt* second) @inline => c::r_timezone_to_local((char*)zone, utc, year, month, day, hour, minute, second);

<*
 The instant a date and time of a zone is. When the clocks go
 forward, the times they skip do not exist: such a time is moved forward
 by the length of the gap (02:30 becomes 03:30). When they go back, the
 times of the hour repeated happen twice: the first is taken (still in
 summer time). Rtimezone_count_local tells these cases apart.
*>
fn double timezone_from_local(ZString zone, CInt year, CInt month, CInt day, CInt hour, CInt minute, CInt second) @inline => c::r_timezone_from_local((char*)zone, year, month, day, hour, minute, second);

<* How many instants show this date and time in the zone: 1, 0 (skipped when the clocks went forward) or 2 (repeated when they went back). *>
fn CInt timezone_count_local(ZString zone, CInt year, CInt month, CInt day, CInt hour, CInt minute, CInt second) @inline => c::r_timezone_count_local((char*)zone, year, month, day, hour, minute, second);

<* Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New York in summer). *>
fn CInt timezone_get_offset(ZString zone, double utc) @inline => c::r_timezone_get_offset((char*)zone, utc);

<* R_TRUE when the zone is on summer (daylight saving) time at the instant. *>
fn CInt timezone_is_daylight_saving(ZString zone, double utc) @inline => c::r_timezone_is_daylight_saving((char*)zone, utc);

<* The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database has no name). *>
fn ZString timezone_get_abbreviation(ZString zone, double utc) @inline => (ZString)c::r_timezone_get_abbreviation((char*)zone, utc);

<* The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3" when it has no name. *>
fn ZString timezone_get_label(ZString zone, double utc) @inline => (ZString)c::r_timezone_get_label((char*)zone, utc);

<* Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text. *>
alias accessibility_set_text_scale = c::r_accessibility_set_text_scale;

alias accessibility_get_text_scale = c::r_accessibility_get_text_scale;

<*
 Themes of high contrast: black and white, yellow focus, thick
 borders (the dark one, or the light one when the theme in use is light).
 R_FALSE goes back to the theme used before.
*>
fn void accessibility_set_high_contrast(bool enabled) @inline => c::r_accessibility_set_high_contrast((CInt)enabled);

alias accessibility_get_high_contrast = c::r_accessibility_get_high_contrast;

<* R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker. *>
fn void accessibility_set_focus_always_visible(bool enabled) @inline => c::r_accessibility_set_focus_always_visible((CInt)enabled);

alias accessibility_get_focus_always_visible = c::r_accessibility_get_focus_always_visible;

<*
 Reduced motion, for the whole application: R_TRUE and nothing
 moves by itself. Changes are immediate (no spring, no slide, no bounce,
 no transition), and the effects (raven_shader.h) stand still; they still
 follow the pointer. Same as Rset_animations_enabled(R_FALSE).
*>
fn void accessibility_set_reduce_motion(bool enabled) @inline => c::r_accessibility_set_reduce_motion((CInt)enabled);

alias accessibility_get_reduce_motion = c::r_accessibility_get_reduce_motion;

<* A filter on the colors of the interface (pictures and viewports keep theirs). *>
fn void accessibility_set_color_filter(ColorFilter filter) @inline => c::r_accessibility_set_color_filter((c::RColorFilter)filter);

fn ColorFilter accessibility_get_color_filter() @inline => (ColorFilter)c::r_accessibility_get_color_filter();

fn void accessibility_get_system_settings(AccessibilitySettings* settings) @inline => c::r_accessibility_get_system_settings((c::RAccessibilitySettings*)settings);

<* Applies the settings of the system (text size, contrast, motion). *>
alias accessibility_follow_system = c::r_accessibility_follow_system;

<* Has a message read (a save that ended, an error). `assertive`: interrupts what is being read. *>
fn void accessibility_announce(ZString text, CInt assertive) @inline => c::r_accessibility_announce((char*)text, assertive);

<* R_TRUE when a screen reader is reading the windows of the application. *>
alias accessibility_is_screen_reader_active = c::r_accessibility_is_screen_reader_active;

<* Makes the next Rinit use the host platform. The structure is copied; NULL restores the default. *>
fn void host_platform_register(HostPlatformDesc* desc) @inline => c::r_host_platform_register((c::RHostPlatformDesc*)desc);

<* Returns R_TRUE while the running library uses the host platform. *>
fn bool host_platform_is_active() @inline => c::r_host_platform_is_active() != 0;

<* Size of a host window in pixels, and pixels per logical unit. *>
fn void host_window_set_size(Id window, CInt width, CInt height, float scale) @inline => c::r_host_window_set_size((c::Rid)window, width, height, scale);

<*
 What covers a host window on a phone or a tablet, in pixels: the
 safe area (status bar, notch, home indicator; NULL: none) and the height
 of the on-screen keyboard over its bottom (0: hidden). The content is laid
 out inside them (Rwindow_get_safe_area, Rwindow_get_keyboard_area).
*>
fn void host_window_set_insets(Id window, Insets* safe_area, CInt keyboard_height) @inline => c::r_host_window_set_insets((c::Rid)window, (c::RInsets*)safe_area, keyboard_height);

<*
 The application's system is in dark (R_TRUE) or light (R_FALSE)
 mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
 and Rtheme_follow_system follows it.
*>
fn void host_set_system_dark(bool dark) @inline => c::r_host_set_system_dark((CInt)dark);

fn void host_inject_mouse_move(Id window, CInt x, CInt y, Modifier modifiers) @inline => c::r_host_inject_mouse_move((c::Rid)window, x, y, (c::Ruint)modifiers);

fn void host_inject_mouse_button(Id window, CInt x, CInt y, MouseButton button, bool pressed, Modifier modifiers) @inline => c::r_host_inject_mouse_button((c::Rid)window, x, y, (c::RMouseButton)button, (CInt)pressed, (c::Ruint)modifiers);

fn void host_inject_mouse_wheel(Id window, float wheel_x, float wheel_y, Modifier modifiers) @inline => c::r_host_inject_mouse_wheel((c::Rid)window, wheel_x, wheel_y, (c::Ruint)modifiers);

<* The pointer left the window: hover states end. *>
fn void host_inject_mouse_leave(Id window) @inline => c::r_host_inject_mouse_leave((c::Rid)window);

fn void host_inject_key(Id window, Key key, bool pressed, Modifier modifiers, bool repeat) @inline => c::r_host_inject_key((c::Rid)window, (c::RKey)key, (CInt)pressed, (c::Ruint)modifiers, (CInt)repeat);

<* One typed Unicode code point. *>
fn void host_inject_text(Id window, uint codepoint) @inline => c::r_host_inject_text((c::Rid)window, codepoint);

<*
 The input method of the application's system composes `text`
 (preedit), with its selection in bytes (see Rwindow_inject_composition).
 NULL or "" cancels it; the committed text then comes through
 Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
 candidate window.
*>
fn void host_inject_composition(Id window, ZString text, CInt selection_start, CInt selection_end) @inline => c::r_host_inject_composition((c::Rid)window, (char*)text, selection_start, selection_end);

<* The window gained or lost the keyboard. Losing it closes popups and drops captures. *>
fn void host_inject_focus(Id window, CInt focused) @inline => c::r_host_inject_focus((c::Rid)window, focused);

<* The user asked to close the window (its close callback decides). *>
fn void host_inject_close(Id window) @inline => c::r_host_inject_close((c::Rid)window);

<*
 The user answered a permission_request (or the status changed
 by itself). The waiting Rpermission_request callbacks get it at the
 next frame. Any thread.
*>
fn void host_permission_answer(Permission permission, PermissionStatus status) @inline => c::r_host_permission_answer((c::RPermission)permission, (c::RPermissionStatus)status);

<*
 The end of a service_request: the files it gave (copied; paths
 Raven can read; size 0 is read from the file), at the next frame. Once
 per request. Any thread.
*>
fn void host_service_complete(uint request, DeviceResult result, PickedFile* files, CInt count) @inline => c::r_host_service_complete(request, (c::RDeviceResult)result, (c::RPickedFile*)files, count);

<*
 The answer to a request made before the application was started
 again (an embedder whose process the system ended while its screen was
 in front), for the Rdevice_set_restored_callback of the application:
 `service` is the kind of request it was (not R_HOST_SERVICE_SHARE); the
 files are copied. Kept until the application sets the callback, then
 given to it at a later frame. Any thread.
*>
fn void host_service_restored(HostService service, DeviceResult result, PickedFile* files, CInt count) @inline => c::r_host_service_restored((c::RHostService)service, (c::RDeviceResult)result, (c::RPickedFile*)files, count);

<*
 R_TRUE makes what is drawn depend only on what the test does:
 every frame advances the animations by 1/60 s (Rset_animation_time_step),
 and the carets of the text fields stay lit instead of blinking. R_FALSE
 gives the clock back (time step 0).
*>
fn void test_set_deterministic(bool enabled) @inline => c::r_test_set_deterministic((CInt)enabled);

alias test_is_deterministic = c::r_test_is_deterministic;

<*
 Media players (raven_controls.h, VIDEO AND SOUND) made from now
 on play a fake clip instead of their file: `duration` seconds of
 `width` x `height` pictures, `fps` per second, computed from the time
 (the red channel of the top-left pixel is the number of the picture,
 modulo 256), with a sound track. It plays on the clock of the
 animations, so with Rtest_set_deterministic each frame is 1/60 s of
 it. It opens at the first frame after the load; a source whose name
 contains "invalid" fails then, one that ends in .wav, .mp3, .m4a, .aac,
 .ogg or .flac has no picture. Rmedia_is_supported is then R_TRUE.
 A duration of 0 or less gives the media of the system back.
*>
alias test_set_fake_media = c::r_test_set_fake_media;

<*
 Returns What the goldens of this run are made with, "OS-backend":
 "macos-metal", "linux-vulkan", "windows-vulkan", "web-webgl"... and
 "null" with the null backend.
*>
fn ZString test_get_platform_tag() @inline => (ZString)c::r_test_get_platform_tag();

<*
 Finds a widget by name (Rwidget_set_name, Name="" in XML). The
 path may have several names separated by '/': "settings/ok" is the
 widget named "ok" inside the one named "settings". In a window, the
 open popups (menus, dialogs) are searched first, top first, then the
 content.
 Returns R_INVALID_ID when nothing has that name (no error is reported).
*>
fn Id test_find(Id scope, ZString path) @inline => (Id)c::r_test_find((c::Rid)scope, (char*)path);

<* Moves the mouse to the middle of the widget, presses and releases the left button. *>
fn CInt test_click(Id widget) @inline => c::r_test_click((c::Rid)widget);

<* Two clicks in a row on the middle of the widget, seen as a double click. *>
fn CInt test_double_click(Id widget) @inline => c::r_test_double_click((c::Rid)widget);

<* A click of the right button on the middle of the widget (a context menu). *>
fn CInt test_right_click(Id widget) @inline => c::r_test_right_click((c::Rid)widget);

<* Clicks at a position of a widget or a window. *>
fn CInt test_click_at(Id target, float x, float y, MouseButton button, CInt clicks, Modifier modifiers) @inline => c::r_test_click_at((c::Rid)target, x, y, (c::RMouseButton)button, clicks, (c::Ruint)modifiers);

<* Moves the mouse over the middle of the widget, without clicking. *>
fn CInt test_hover(Id widget) @inline => c::r_test_hover((c::Rid)widget);

<* Moves the mouse to a position of a widget or a window. *>
fn CInt test_hover_at(Id target, float x, float y) @inline => c::r_test_hover_at((c::Rid)target, x, y);

<*
 Presses the left button on the middle of the widget, moves by
 (dx, dy) in several steps, and releases: a slider, a splitter, a
 window dragged by a widget.
*>
fn CInt test_drag(Id widget, float dx, float dy) @inline => c::r_test_drag((c::Rid)widget, dx, dy);

<* Drags from the middle of one widget to the middle of another (drag and drop). *>
fn CInt test_drag_to(Id from, Id to) @inline => c::r_test_drag_to((c::Rid)from, (c::Rid)to);

<*
 Turns the mouse wheel over the middle of the widget: `wheel_y`
 notches (positive: toward the top, as a wheel turned away from the
 user), `wheel_x` notches sideways.
*>
fn CInt test_scroll(Id widget, float wheel_x, float wheel_y) @inline => c::r_test_scroll((c::Rid)widget, wheel_x, wheel_y);

<*
 Presses and releases a key, with RModifier held. A widget
 target gets the keyboard focus first; a window sends the key to what
 has the focus.
*>
fn CInt test_key(Id target, Key key, Modifier modifiers) @inline => c::r_test_key((c::Rid)target, (c::RKey)key, (c::Ruint)modifiers);

<*
 Types UTF-8 text as a keyboard would. A widget target gets the
 keyboard focus first. '\n', '\t' and '\b' are sent as the keys Enter,
 Tab and Backspace.
*>
fn CInt test_type_text(Id target, ZString text) @inline => c::r_test_type_text((c::Rid)target, (char*)text);

<* A finger touches the middle of the widget and leaves at once. *>
fn CInt test_tap(Id widget) @inline => c::r_test_tap((c::Rid)widget);

<*
 A finger put on the middle of the widget moves by (dx, dy) in
 `seconds`, and leaves: a fast swipe flicks a list, which then coasts
 (Rtest_settle lets it stop).
*>
fn CInt test_swipe(Id widget, float dx, float dy, double seconds) @inline => c::r_test_swipe((c::Rid)widget, dx, dy, seconds);

<* Produces `frames` frames (Rdraw_frame). @return R_FALSE once the application quits. *>
fn bool test_pump(CInt frames) @inline => c::r_test_pump(frames) != 0;

<*
 Returns R_TRUE when nothing waits for a frame: no posted task, no layout
 to do, nothing to paint, no animation, no layout spring, no inertia.
 Windows that redraw all the time (Rwindow_set_continuous_redraw, a
 realtime viewport) and the timers are not counted.
*>
fn bool test_is_idle() @inline => c::r_test_is_idle() != 0;

<*
 Produces frames until Rtest_is_idle, each advancing the
 animations by the time step (1/60 s unless Rset_animation_time_step
 gives another), for at most `max_seconds` of that time.
 Returns R_FALSE when it was still moving at the end.
*>
fn bool test_settle(double max_seconds) @inline => c::r_test_settle(max_seconds) != 0;

<*
 Returns What the user reads in the widget: the text of a field, else
 its label (as screen readers say it: the text of a Label, a Button, a
 Checkbox...). "" when it has none. Valid until the next call.
*>
fn ZString test_get_text(Id widget) @inline => (ZString)c::r_test_get_text((c::Rid)widget);

<*
 Returns R_TRUE when the widget can be seen: in a window, Visible with
 all that holds it, on the page a Switcher or a TabView shows, and laid
 out with a size.
*>
fn bool test_is_shown(Id widget) @inline => c::r_test_is_shown((c::Rid)widget) != 0;

<* Returns R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item. *>
fn bool test_is_checked(Id widget) @inline => c::r_test_is_checked((c::Rid)widget) != 0;

<*
 Captures a window, or the rectangle of one widget, and compares
 it with the PNG file `golden_path` (see the top of this file).
 Returns R_TRUE when the capture matches (or the golden was written
 because RAVEN_UPDATE_GOLDENS=1).
*>
fn bool test_expect_golden(Id target, ZString golden_path, GoldenOptions* options, GoldenResult* result) @inline => c::r_test_expect_golden((c::Rid)target, (char*)golden_path, (c::RGoldenOptions*)options, (c::RGoldenResult*)result) != 0;

<*
 Compares two RGBA8 images of the same size as Rtest_expect_golden
 does, without files.
 Returns The number of pixels farther apart than `channel_tolerance`;
 -1 when an image is missing.
*>
alias test_compare_pixels = c::r_test_compare_pixels;

<*
 The widgets as JSON, what a test, a script or an agent reads of
 the interface. Each widget gives its "type" (its XML tag), "name" and
 "path" (for Rtest_find) when it has a name, its accessibility "role",
 its "text" (Rtest_get_text), "label" and "value" when they differ,
 "bounds" [x, y, width, height] in logical units of its window,
 "shown", "enabled", and when they apply "focused", "checked",
 "selected", "expanded", "number"/"minimum"/"maximum", the rows of a
 list ("items") and its "children", in the order of the layout.
 Returns The JSON text, valid until the next call. "" on error.
*>
fn ZString test_dump_tree(Id target) @inline => (ZString)c::r_test_dump_tree((c::Rid)target);

<* Rtest_dump_tree written to a file ("-": the standard output). *>
fn CInt test_save_tree(Id target, ZString path) @inline => c::r_test_save_tree((c::Rid)target, (char*)path);

<*
 Captures a window, or the rectangle of a widget, into a PNG
 file. The null backend draws nothing: its picture is the clear color.
*>
fn CInt test_save_png(Id target, ZString path) @inline => c::r_test_save_png((c::Rid)target, (char*)path);

<*
 Runs a script of steps, one per line, as RAVEN_SCRIPT does (see
 "Driving any application headlessly" in README.md):

     click form/user
     type "ada"
     key Enter
     expect status text "Welcome, ada"
     snap after-login

 The frames are produced by the function (Rdraw_frame) until the script
 ends. A widget is named by its name or path, by "text:Sign in" (the
 first one shown that reads it), or a point of the window by "@x,y".
 Returns R_TRUE when every step was done and every check was true;
 R_FALSE otherwise, with the reason in Rtest_get_script_error.
*>
fn bool test_run_script(ZString script, ZString source_name) @inline => c::r_test_run_script((char*)script, (char*)source_name) != 0;

<* Returns Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when it passed. *>
fn ZString test_get_script_error() @inline => (ZString)c::r_test_get_script_error();

<*
 By default Raven creates its own VkInstance and VkDevice. To make Raven render
 with the device of the application (or of HRL), create the instance and the
 device with the extensions returned below, then pass them here.
*>
fn ZString[] vulkan_get_required_instance_extensions()
{
	c::Ruint count;
	ZString* result = (ZString*)c::r_vulkan_get_required_instance_extensions(&count);
	if (result == null) return {};
	return result[:count];
}

fn ZString[] vulkan_get_required_device_extensions()
{
	c::Ruint count;
	ZString* result = (ZString*)c::r_vulkan_get_required_device_extensions(&count);
	if (result == null) return {};
	return result[:count];
}

<* Makes Raven use an existing device. Raven does not destroy these objects. *>
alias vulkan_set_external_device = c::r_vulkan_set_external_device;

fn void vulkan_set_queue_lock_callbacks(VulkanQueueLockCallback lock, VulkanQueueLockCallback unlock, void* user_data) @inline => c::r_vulkan_set_queue_lock_callbacks((c::RVulkanQueueLockCallback)lock, (c::RVulkanQueueLockCallback)unlock, user_data);

<* Opaque VkInstance, or NULL before initialization / on another backend. *>
alias vulkan_get_instance = c::r_vulkan_get_instance;

<* Opaque VkPhysicalDevice. *>
alias vulkan_get_physical_device = c::r_vulkan_get_physical_device;

<* Opaque VkDevice. *>
alias vulkan_get_device = c::r_vulkan_get_device;

<* Opaque VkQueue used for rendering and presentation. *>
alias vulkan_get_graphics_queue = c::r_vulkan_get_graphics_queue;

alias vulkan_get_graphics_queue_family = c::r_vulkan_get_graphics_queue_family;

<*
 Behaves as if the GPU had answered VK_ERROR_DEVICE_LOST, to test
 how an application recovers (Rset_device_reset_callback). Raven
 recovers at the next frame by making a new device: every handle
 returned above changes. Does nothing with an external device
 (Rvulkan_set_external_device), whose loss the application handles.
*>
alias vulkan_simulate_device_lost = c::r_vulkan_simulate_device_lost;

<*
 Wraps an application image so that widgets (Image, Viewport) can show it.
 The image must be in VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL whenever Raven
 renders, and must outlive the texture. Raven does not destroy it: destroy it
 after Rtexture_destroy, which returns once Raven no longer uses the image.

 The values of the image are shown as they are (the UI is not color
 managed): use a UNORM view of an sRGB-encoded image. Alpha is honored, so
 clear the image with alpha 1 unless the viewport should be see-through.
*>
fn Texture vulkan_texture_create_from_image_view(ulong image_view, ulong sampler, CInt width, CInt height) @inline => (Texture)c::r_vulkan_texture_create_from_image_view(image_view, sampler, width, height);

<*
 Points an existing wrapped texture to another image view (after a resize).
 Returns once Raven no longer uses the previous view, which can then be destroyed.
*>
fn void vulkan_texture_set_image_view(Id texture, ulong image_view, ulong sampler, CInt width, CInt height) @inline => c::r_vulkan_texture_set_image_view((c::Rid)texture, image_view, sampler, width, height);

<*
 Creates an RGBA8 texture whose memory can be imported by another
 API or process (OpenGL GL_EXT_memory_object, another Vulkan device).
 Requires VK_KHR_external_memory_fd (POSIX) or _win32 (Windows).
 Returns R_INVALID_ID when the device cannot export memory.
*>
fn Texture? vulkan_texture_create_shared(CInt width, CInt height)
{
	Id result = (Id)c::r_vulkan_texture_create_shared(width, height);
	if (result == INVALID_ID) return last_fault()~;
	return (Texture)result;
}

<* Exports the memory of a shared texture. Each call returns a new handle. *>
fn void? vulkan_texture_get_shared_info(Id texture, SharedTextureInfo* info)
{
	if (!c::r_vulkan_texture_get_shared_info((c::Rid)texture, (c::RSharedTextureInfo*)info)) return last_fault()~;
}

<*
 Supplies the backend used by Rinit(R_BACKEND_CUSTOM).
 The table is copied. Must be called before Rinit.
*>
fn void backend_register(BackendVTable* vtable) @inline => c::r_backend_register((c::RBackendVTable*)vtable);

<*
 Tells Raven that the device of the backend was lost. Thread-safe:
 call it from the backend (render thread) when the API reports it. At the
 next frame Raven calls Shutdown and Init again, then remakes the
 surfaces, the textures and the shaders (see Rset_device_reset_callback).
 Until then RenderFrame may simply return.
*>
alias backend_device_lost = c::r_backend_device_lost;

<* Allocates a pixel buffer released by Rpixels_free. Thread-safe. *>
alias pixels_alloc = c::r_pixels_alloc;

<* The android_app given to android_main. Call before Rinit. *>
fn void android_set_app(AndroidApp* app) @inline @feat(ANDROID) => c::r_android_set_app((c::AndroidApp*)app);

<*
 Creates a WebGL effect from a GLSL ES function:
 vec4 raven_effect(RavenEffect fx) { return fx.color; }
 Do not include version/header directives. Raven supplies the effect ABI.
 Destroy with Rshader_destroy. SPIR-V is not accepted by WebGL.
*>
fn Shader web_shader_create(ZString source, ShaderFlags flags) @inline @feat(EMSCRIPTEN) => (Shader)c::r_web_shader_create((char*)source, (c::Ruint)flags);

<*
 Starts a browser animation-frame loop and returns immediately.
 The loop calls Rdraw_frame; when Raven quits it cancels itself and shuts down.
 Do not put Rshutdown after this call. Custom loops may call Rdraw_frame instead.
 The loop asks the browser for frames only while something is to be done
 (input, layout, redraws, animations, tasks, due timers): an idle page uses
 no CPU. Browser events, Raven API calls (also from JavaScript), timers and
 the completion of fetches and browser services wake it.
*>
fn void web_start() @inline @feat(EMSCRIPTEN) => c::r_web_start();

<*
 Rweb_start, with `shutdown` called in place of Rshutdown when the loop
 ends (the application frees its own state, then calls Rshutdown).
 NULL: Rshutdown.
*>
fn void web_start_ex(WebShutdownCallback shutdown) @inline @feat(EMSCRIPTEN) => c::r_web_start_ex((c::RWebShutdownCallback)shutdown);

<*
 Opens a browser file picker. A successful result is a path in /uploads.
 accept is a browser accept filter, e.g. ".xml,image/png". Maximum size: 32 MiB.
*>
fn void web_import_file(ZString accept, WebCallback callback, void* user_data) @inline @feat(EMSCRIPTEN) => c::r_web_import_file((char*)accept, (c::RWebCallback)callback, user_data);

<* Downloads a virtual filesystem file through the browser. Call from a gesture. *>
fn void? web_download_file(ZString path, ZString filename) @feat(EMSCRIPTEN)
{
	if (!c::r_web_download_file((char*)path, (char*)filename)) return last_fault()~;
}

<*
 Mounts /persistent with IDBFS and loads saved data asynchronously.
 Call once per library lifecycle, before reading persistent files.
*>
fn void web_mount_persistent(WebCallback callback, void* user_data) @inline @feat(EMSCRIPTEN) => c::r_web_mount_persistent((c::RWebCallback)callback, user_data);

<* Saves /persistent to IndexedDB asynchronously. Mount must have completed. *>
fn void web_sync_persistent(WebCallback callback, void* user_data) @inline @feat(EMSCRIPTEN) => c::r_web_sync_persistent((c::RWebCallback)callback, user_data);

<*
 Reads the browser clipboard asynchronously. May require a gesture/permission.
 On success result contains text and Raven's synchronous paste cache is updated.
*>
fn void web_read_clipboard(WebCallback callback, void* user_data) @inline @feat(EMSCRIPTEN) => c::r_web_read_clipboard((c::RWebCallback)callback, user_data);
