/**
 * Raven for D: the C API as it is.
 *
 * Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.
 *
 * The same names as in C. Enumerations are `int` with constants, as in C;
 * structures start zeroed (`RInitDesc desc;` is `RInitDesc desc = {0};`); texts are
 * `const(char)*`: a string literal passes as it is (it ends with a zero), any
 * other string through `toStringz`. Callbacks are `extern(C)` functions.
 *
 * The module `raven` imports this one, with helpers for texts and delegates.
 */
module raven.c;

extern (C):

/// A handle: every object of the library is one.
alias Rid = uint;
/// An unsigned number of the API (flags, codepoints).
alias Ruint = uint;

enum int RAVEN_VERSION_MAJOR = 0;
enum int RAVEN_VERSION_MINOR = 3;
enum int RAVEN_VERSION_PATCH = 1;
enum string RAVEN_API_VERSION = "0.3";
enum int R_FALSE = 0;
enum int R_TRUE = 1;
enum Rid R_INVALID_ID = 0xFFFFFFFF;

/// An object of the library seen through a pointer only.
struct RActionContext;

/// An object of the library seen through a pointer only.
struct RPainter;

alias RBackend = int;
enum : RBackend
{
    /// The renderer of the platform: WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise.
    R_BACKEND_DEFAULT = 0,
    /// Built-in Vulkan renderer.
    R_BACKEND_VULKAN = 1,
    /// Renders nothing. Used for headless runs and unit tests.
    R_BACKEND_NULL = 2,
    /// Backend supplied with Rbackend_register (see raven_backend.h).
    R_BACKEND_CUSTOM = 3,
    /// Browser renderer (Emscripten, WebGL 2).
    R_BACKEND_WEBGL = 4,
    /// Built-in Metal renderer (macOS, iOS).
    R_BACKEND_METAL = 5,
}

alias RError = int;
enum : RError
{
    R_NO_ERROR = 0x0070,
    R_ERROR_INVALID_ID = 0x0071,
    R_ERROR_INVALID_ENUM = 0x0072,
    R_ERROR_INVALID_VALUE = 0x0073,
    R_ERROR_INVALID_OPERATION = 0x0074,
    R_ERROR_BACKEND = 0x0075,
    R_ERROR_PLATFORM = 0x0076,
    R_ERROR_OUT_OF_MEMORY = 0x0077,
    R_ERROR_INVALID_FILE_FORMAT = 0x0078,
    R_ERROR_FILE_NOT_FOUND = 0x0079,
    R_ERROR_XML = 0x007A,
    R_ERROR_WRONG_THREAD = 0x007B,
    /// A diagnostic of Raven Script (raven_script.h): the text is the whole message, "error[RS102]: ...".
    R_ERROR_SCRIPT = 0x007C,
}

alias RSeverity = int;
enum : RSeverity
{
    R_SEVERITY_WEAK_WARNING = 0x0080,
    R_SEVERITY_WARNING = 0x0081,
    R_SEVERITY_ERROR = 0x0082,
    R_SEVERITY_FATAL = 0x0083,
}

/// What the system does with the application, on iOS and Android (desktop
/// systems send none of these). A pause is not always followed by
/// R_APP_DID_PAUSE: pulling down the notifications (iOS) or a dialog of the
/// system in front (Android) gives R_APP_WILL_PAUSE, then R_APP_DID_RESUME.
/// At the start, R_APP_WILL_RESUME and R_APP_DID_RESUME may come too.
///
///   leaving the front   R_APP_WILL_PAUSE    still seen: save what must not be lost
///   in the background   R_APP_DID_PAUSE     not seen, no GPU work: Raven stops drawing
///   coming back         R_APP_WILL_RESUME   Raven draws again
///   in front again      R_APP_DID_RESUME    takes input again
alias RAppEvent = int;
enum : RAppEvent
{
    /// The application is about to leave the front (home, app switcher, a call). Save the state now.
    R_APP_WILL_PAUSE = 0x0B80,
    /// The application is in the background: Raven has stopped drawing, and waited until the GPU was idle.
    R_APP_DID_PAUSE = 0x0B81,
    /// The application is coming back to the front: Raven draws again.
    R_APP_WILL_RESUME = 0x0B82,
    /// The application is in front and takes input again.
    R_APP_DID_RESUME = 0x0B83,
    /// The system is low on memory: free what can be made again. Raven then drops its own caches and trims its heap.
    R_APP_LOW_MEMORY = 0x0B84,
    /// The application is about to end (Android: the activity is finishing; its window is closed right after).
    R_APP_WILL_TERMINATE = 0x0B85,
}

alias RWindowFlags = int;
enum : RWindowFlags
{
    R_WINDOW_DEFAULT = 0,
    R_WINDOW_NO_RESIZE = 1,
    R_WINDOW_HIDDEN = 2,
    R_WINDOW_BORDERLESS = 4,
    R_WINDOW_MAXIMIZED = 8,
    /// No title bar from the OS: the content covers the whole window and
    /// draws its own header, with a R_WIDGET_HEADER_BAR (raven_shell.h) or
    /// with any widget given to Rwidget_set_window_drag. The window is still
    /// moved, resized, snapped and maximized by the OS, as it does for its own
    /// title bars.
    R_WINDOW_CUSTOM_HEADER = 0x0010,
    /// The window can be seen through: where the application draws nothing
    /// opaque, what is behind the window on the screen shows (the desktop,
    /// the other applications), not a color of the application. Glass then
    /// looks at the screen itself. What the OS does to what shows through is
    /// chosen with Rwindow_set_backdrop. See RBackdrop for what each window
    /// system can do.
    R_WINDOW_TRANSPARENT = 0x0020,
    /// A splash screen: shown while the application starts. No frame (it
    /// implies R_WINDOW_BORDERLESS and R_WINDOW_NO_RESIZE, and cancels
    /// R_WINDOW_MAXIMIZED and R_WINDOW_CUSTOM_HEADER), centered on the screen
    /// before it is first shown and again when its size changes, above the
    /// other windows, out of the taskbar and of Alt+Tab (Windows), of the
    /// Window menu and of Cmd+` (macOS), typed _NET_WM_WINDOW_TYPE_SPLASH on
    /// X11. Wayland gives it no place of its own: it is a window without frame
    /// there. The application destroys it once its main window is ready
    /// (creating the main window first keeps Ris_running true).
    R_WINDOW_SPLASH_SCREEN = 0x0040,
}

/// Where a window in picture in picture goes (Rwindow_set_picture_in_picture_layout).
alias RPictureInPictureCorner = int;
enum : RPictureInPictureCorner
{
    R_PIP_BOTTOM_RIGHT = 0x0780,
    R_PIP_BOTTOM_LEFT = 0x0781,
    R_PIP_TOP_RIGHT = 0x0782,
    R_PIP_TOP_LEFT = 0x0783,
}

/// What is seen behind a window created with R_WINDOW_TRANSPARENT.
///
///   Windows 11          every value
///   Windows 10          TRANSPARENT, BLUR, ACRYLIC (MICA gives ACRYLIC)
///   macOS               TRANSPARENT; other backdrops fall back to transparency
///   X11                 TRANSPARENT with any compositing manager; BLUR where
///                       the compositor blurs on request (KWin; picom and
///                       others with their own settings); ACRYLIC and MICA
///                       give BLUR
///   no compositor       nothing: the window stays opaque
alias RBackdrop = int;
enum : RBackdrop
{
    /// Opaque: the window color, or the wallpaper of the theme.
    R_BACKDROP_NONE = 0x0400,
    /// The screen behind the window, as it is.
    R_BACKDROP_TRANSPARENT = 0x0401,
    /// The screen behind the window, blurred by the OS.
    R_BACKDROP_BLUR = 0x0402,
    /// Blurred, tinted and grained by the OS (the acrylic of Windows).
    R_BACKDROP_ACRYLIC = 0x0403,
    /// A soft tint taken from the wallpaper of the desktop (the mica of Windows 11).
    R_BACKDROP_MICA = 0x0404,
}

alias RWindowSystem = int;
enum : RWindowSystem
{
    R_WINDOW_SYSTEM_NONE = 0x0090,
    R_WINDOW_SYSTEM_WIN32 = 0x0091,
    R_WINDOW_SYSTEM_X11 = 0x0092,
    R_WINDOW_SYSTEM_WAYLAND = 0x0093,
    R_WINDOW_SYSTEM_COCOA = 0x0094,
    R_WINDOW_SYSTEM_EMSCRIPTEN = 0x0095,
    R_WINDOW_SYSTEM_ANDROID = 0x0096,
    R_WINDOW_SYSTEM_UIKIT = 0x0097,
}

/// Whether the state of a widget is remembered with the window it is in
/// (Rwidget_set_remember, Remember="..." in XML). See Rwindow_set_remember.
alias RRemember = int;
enum : RRemember
{
    /// Named Splitters, TabViews, Switchers, Tables, TreeViews, Expanders and DockAreas are remembered; ScrollBoxes are not.
    R_REMEMBER_DEFAULT = 0x0D10,
    /// Remembered when it has a name, a ScrollBox (its scroll offset) too.
    R_REMEMBER_ALWAYS = 0x0D11,
    /// Neither the widget nor what it contains is remembered.
    R_REMEMBER_NEVER = 0x0D12,
}

/// What a text input holds: on mobile it picks the on-screen keyboard (letters, @, digits...).
alias RTextInputType = int;
enum : RTextInputType
{
    R_TEXT_INPUT_TYPE_TEXT = 0x0B60,
    R_TEXT_INPUT_TYPE_EMAIL = 0x0B61,
    R_TEXT_INPUT_TYPE_NUMBER = 0x0B62,
    /// Digits and a decimal separator.
    R_TEXT_INPUT_TYPE_DECIMAL = 0x0B63,
    R_TEXT_INPUT_TYPE_PHONE = 0x0B64,
    R_TEXT_INPUT_TYPE_URL = 0x0B65,
    R_TEXT_INPUT_TYPE_SEARCH = 0x0B66,
}

/// The label and meaning of the return key of the on-screen keyboard. Enter does the same on every key.
alias RReturnKey = int;
enum : RReturnKey
{
    R_RETURN_KEY_DEFAULT = 0x0B70,
    R_RETURN_KEY_DONE = 0x0B71,
    R_RETURN_KEY_GO = 0x0B72,
    R_RETURN_KEY_NEXT = 0x0B73,
    R_RETURN_KEY_SEARCH = 0x0B74,
    R_RETURN_KEY_SEND = 0x0B75,
}

/// Edges and corners of a window, for Rwindow_begin_resize.
alias RWindowEdge = int;
enum : RWindowEdge
{
    R_EDGE_LEFT = 0x00D0,
    R_EDGE_RIGHT = 0x00D1,
    R_EDGE_TOP = 0x00D2,
    R_EDGE_BOTTOM = 0x00D3,
    R_EDGE_TOP_LEFT = 0x00D4,
    R_EDGE_TOP_RIGHT = 0x00D5,
    R_EDGE_BOTTOM_LEFT = 0x00D6,
    R_EDGE_BOTTOM_RIGHT = 0x00D7,
}

alias RMouseButton = int;
enum : RMouseButton
{
    R_MOUSE_LEFT = 0,
    R_MOUSE_RIGHT = 1,
    R_MOUSE_MIDDLE = 2,
    R_MOUSE_X1 = 3,
    R_MOUSE_X2 = 4,
}

alias RModifier = int;
enum : RModifier
{
    R_MOD_SHIFT = 1,
    R_MOD_CTRL = 2,
    R_MOD_ALT = 4,
    R_MOD_SUPER = 8,
}

alias RCursor = int;
enum : RCursor
{
    R_CURSOR_ARROW = 0x00B0,
    R_CURSOR_IBEAM = 0x00B1,
    R_CURSOR_HAND = 0x00B2,
    R_CURSOR_CROSSHAIR = 0x00B3,
    R_CURSOR_RESIZE_H = 0x00B4,
    R_CURSOR_RESIZE_V = 0x00B5,
    R_CURSOR_RESIZE_NWSE = 0x00B6,
    R_CURSOR_RESIZE_NESW = 0x00B7,
    R_CURSOR_MOVE = 0x00B8,
    R_CURSOR_NOT_ALLOWED = 0x00B9,
    /// No pointer at all (a game that hides it). Windows; elsewhere the arrow.
    R_CURSOR_NONE = 0x00BA,
}

/// Keyboard keys. Printable keys use their upper-case ASCII code.
alias RKey = int;
enum : RKey
{
    R_KEY_UNKNOWN = 0,
    R_KEY_SPACE = 0x0020,
    R_KEY_APOSTROPHE = 0x0027,
    R_KEY_COMMA = 0x002C,
    R_KEY_MINUS = 0x002D,
    R_KEY_PERIOD = 0x002E,
    R_KEY_SLASH = 0x002F,
    R_KEY_0 = 0x0030,
    R_KEY_1 = 0x0031,
    R_KEY_2 = 0x0032,
    R_KEY_3 = 0x0033,
    R_KEY_4 = 0x0034,
    R_KEY_5 = 0x0035,
    R_KEY_6 = 0x0036,
    R_KEY_7 = 0x0037,
    R_KEY_8 = 0x0038,
    R_KEY_9 = 0x0039,
    R_KEY_SEMICOLON = 0x003B,
    R_KEY_EQUAL = 0x003D,
    R_KEY_A = 0x0041,
    R_KEY_B = 0x0042,
    R_KEY_C = 0x0043,
    R_KEY_D = 0x0044,
    R_KEY_E = 0x0045,
    R_KEY_F = 0x0046,
    R_KEY_G = 0x0047,
    R_KEY_H = 0x0048,
    R_KEY_I = 0x0049,
    R_KEY_J = 0x004A,
    R_KEY_K = 0x004B,
    R_KEY_L = 0x004C,
    R_KEY_M = 0x004D,
    R_KEY_N = 0x004E,
    R_KEY_O = 0x004F,
    R_KEY_P = 0x0050,
    R_KEY_Q = 0x0051,
    R_KEY_R = 0x0052,
    R_KEY_S = 0x0053,
    R_KEY_T = 0x0054,
    R_KEY_U = 0x0055,
    R_KEY_V = 0x0056,
    R_KEY_W = 0x0057,
    R_KEY_X = 0x0058,
    R_KEY_Y = 0x0059,
    R_KEY_Z = 0x005A,
    R_KEY_LEFT_BRACKET = 0x005B,
    R_KEY_BACKSLASH = 0x005C,
    R_KEY_RIGHT_BRACKET = 0x005D,
    R_KEY_GRAVE = 0x0060,
    R_KEY_ESCAPE = 0x0100,
    R_KEY_ENTER = 0x0101,
    R_KEY_TAB = 0x0102,
    R_KEY_BACKSPACE = 0x0103,
    R_KEY_INSERT = 0x0104,
    R_KEY_DELETE = 0x0105,
    R_KEY_RIGHT = 0x0106,
    R_KEY_LEFT = 0x0107,
    R_KEY_DOWN = 0x0108,
    R_KEY_UP = 0x0109,
    R_KEY_PAGE_UP = 0x010A,
    R_KEY_PAGE_DOWN = 0x010B,
    R_KEY_HOME = 0x010C,
    R_KEY_END = 0x010D,
    R_KEY_CAPS_LOCK = 0x010E,
    R_KEY_PRINT_SCREEN = 0x010F,
    R_KEY_PAUSE = 0x0110,
    R_KEY_F1 = 0x0111,
    R_KEY_F2 = 0x0112,
    R_KEY_F3 = 0x0113,
    R_KEY_F4 = 0x0114,
    R_KEY_F5 = 0x0115,
    R_KEY_F6 = 0x0116,
    R_KEY_F7 = 0x0117,
    R_KEY_F8 = 0x0118,
    R_KEY_F9 = 0x0119,
    R_KEY_F10 = 0x011A,
    R_KEY_F11 = 0x011B,
    R_KEY_F12 = 0x011C,
    R_KEY_KP_0 = 0x011D,
    R_KEY_KP_1 = 0x011E,
    R_KEY_KP_2 = 0x011F,
    R_KEY_KP_3 = 0x0120,
    R_KEY_KP_4 = 0x0121,
    R_KEY_KP_5 = 0x0122,
    R_KEY_KP_6 = 0x0123,
    R_KEY_KP_7 = 0x0124,
    R_KEY_KP_8 = 0x0125,
    R_KEY_KP_9 = 0x0126,
    R_KEY_KP_DECIMAL = 0x0127,
    R_KEY_KP_DIVIDE = 0x0128,
    R_KEY_KP_MULTIPLY = 0x0129,
    R_KEY_KP_SUBTRACT = 0x012A,
    R_KEY_KP_ADD = 0x012B,
    R_KEY_KP_ENTER = 0x012C,
    R_KEY_LEFT_SHIFT = 0x012D,
    R_KEY_LEFT_CTRL = 0x012E,
    R_KEY_LEFT_ALT = 0x012F,
    R_KEY_LEFT_SUPER = 0x0130,
    R_KEY_RIGHT_SHIFT = 0x0131,
    R_KEY_RIGHT_CTRL = 0x0132,
    R_KEY_RIGHT_ALT = 0x0133,
    R_KEY_RIGHT_SUPER = 0x0134,
    R_KEY_MENU = 0x0135,
    R_KEY_COUNT = 0x0136,
}

alias REventType = int;
enum : REventType
{
    R_EVENT_NONE = 0x00C0,
    R_EVENT_MOUSE_MOVE = 0x00C1,
    R_EVENT_MOUSE_DOWN = 0x00C2,
    R_EVENT_MOUSE_UP = 0x00C3,
    R_EVENT_MOUSE_WHEEL = 0x00C4,
    R_EVENT_MOUSE_ENTER = 0x00C5,
    R_EVENT_MOUSE_LEAVE = 0x00C6,
    R_EVENT_KEY_DOWN = 0x00C7,
    R_EVENT_KEY_UP = 0x00C8,
    /// A character was typed. `codepoint` holds the Unicode scalar value.
    R_EVENT_TEXT = 0x00C9,
    R_EVENT_FOCUS_GAINED = 0x00CA,
    R_EVENT_FOCUS_LOST = 0x00CB,
}

/// Moments of a drag coming from another application (files from the file manager, text...).
alias RDropPhase = int;
enum : RDropPhase
{
    /// The pointer came over the target.
    R_DROP_ENTER = 0x00E0,
    /// It moves over the target.
    R_DROP_MOVE = 0x00E1,
    /// It left the target without dropping.
    R_DROP_LEAVE = 0x00E2,
    /// The user dropped: `paths` and `text` hold what was dropped.
    R_DROP_DROPPED = 0x00E3,
}

/// What the application that takes a drag does with it (Rdrag_begin_external): a bitmask of what is allowed, or the one done.
alias RDragOperation = int;
enum : RDragOperation
{
    /// Nothing was taken: dropped where nothing accepted it, or cancelled.
    R_DRAG_OPERATION_NONE = 0,
    /// The target made a copy: the source keeps its data.
    R_DRAG_OPERATION_COPY = 1,
    /// The target took the data: the source removes it (a file the file manager moved...).
    R_DRAG_OPERATION_MOVE = 2,
    /// The target made a link, an alias or a shortcut to it.
    R_DRAG_OPERATION_LINK = 4,
}

/// What a finger does on a widget (Rwidget_set_touch_mode).
alias RTouchMode = int;
enum : RTouchMode
{
    /// The finger scrolls what scrolls under it, and is a mouse elsewhere (default).
    R_TOUCH_MODE_AUTO = 0x0480,
    /// A finger moving on the widget always scrolls what contains it, even over a control that drags.
    R_TOUCH_MODE_SCROLL = 0x0481,
    /// The finger is a mouse on the widget: pressing presses at once, moving drags, nothing scrolls.
    R_TOUCH_MODE_MOUSE = 0x0482,
    /// Fingers are ignored on the widget (only its touch callback sees them): a surface for the pen.
    R_TOUCH_MODE_NONE = 0x0483,
}

alias RTouchPhase = int;
enum : RTouchPhase
{
    /// A finger came down.
    R_TOUCH_DOWN = 0x0490,
    R_TOUCH_MOVE = 0x0491,
    /// The finger was lifted.
    R_TOUCH_UP = 0x0492,
    /// The system took the finger away (a gesture of its own, the window lost it): nothing must happen as for a lift.
    R_TOUCH_CANCEL = 0x0493,
}

alias RPenPhase = int;
enum : RPenPhase
{
    /// The tip touched the screen.
    R_PEN_DOWN = 0x04A0,
    /// The pen moves while touching.
    R_PEN_MOVE = 0x04A1,
    /// The tip left the screen.
    R_PEN_UP = 0x04A2,
    /// The pen moves near the screen without touching it.
    R_PEN_HOVER = 0x04A3,
    /// The pen went out of reach.
    R_PEN_LEAVE = 0x04A4,
}

/// Buttons on the side of a pen (RPenEvent::buttons).
alias RPenButton = int;
enum : RPenButton
{
    R_PEN_BUTTON_BARREL = 1,
    R_PEN_BUTTON_BARREL2 = 2,
}

alias RGesturePhase = int;
enum : RGesturePhase
{
    /// A second finger came down (a touch screen), or the system recognized a gesture (a trackpad).
    R_GESTURE_BEGIN = 0x04B0,
    R_GESTURE_UPDATE = 0x04B1,
    /// Fewer than two fingers remain, or the fingers left the trackpad (RGestureEvent::cancelled: the system took the gesture back).
    R_GESTURE_END = 0x04B2,
}

/// What the fingers of a gesture do (RGestureEvent::kind).
alias RGestureKind = int;
enum : RGestureKind
{
    /// Two fingers that pinch, turn and move together: scale, rotation and pan.
    R_GESTURE_PINCH = 0x04C0,
    /// Three or more fingers that move together on a trackpad: only the pan
    /// (scale stays 1). By default, a swipe across goes back or forward.
    R_GESTURE_SWIPE = 0x04C1,
}

/// Where the fingers of a gesture are (RGestureEvent::device).
alias RGestureDevice = int;
enum : RGestureDevice
{
    /// On the screen: the library recognized the gesture.
    R_GESTURE_DEVICE_TOUCHSCREEN = 0x04D0,
    /// On a trackpad: the system recognized the gesture; the fingers are not on the window (x, y is the pointer).
    R_GESTURE_DEVICE_TRACKPAD = 0x04D1,
}

/// The looks. Each one comes dark and light.
///
/// Raven's looks are the default; the ones of the platforms imitate them
/// closely (their shapes, colors, sizes, states and motion), without using
/// their widgets. The looks of the platforms are opaque, except macOS Glass
/// (macOS 26), whose bars, menus and floating surfaces are glass as on the
/// system; the glass materials themselves (Rtheme_set_material) belong to
/// the glass looks of Raven.
alias RLook = int;
enum : RLook
{
    /// Raven, flat and dense, for tools. The look at start.
    R_LOOK_RAVEN_DARK = 0x00E0,
    R_LOOK_RAVEN_LIGHT = 0x00E1,
    /// Raven in glass: controls are capsules of translucent glass that refract
    /// and blur what is behind them, catch the light on their rim and react
    /// to the pointer with short animations. Windows get a soft colored
    /// background unless they have their own (Rwindow_set_background,
    /// Rwindow_set_clear_color).
    R_LOOK_RAVEN_GLASS_DARK = 0x00E2,
    R_LOOK_RAVEN_GLASS_LIGHT = 0x00E3,
    /// High contrast, for low vision: pure black and white, yellow (or blue)
    /// focus and selection, thick borders, larger text (raven_accessibility.h,
    /// Raccessibility_set_high_contrast).
    R_LOOK_RAVEN_HIGH_CONTRAST_DARK = 0x00E4,
    R_LOOK_RAVEN_HIGH_CONTRAST_LIGHT = 0x00E5,
    /// Windows 11 (Fluent): its controls, its colors, the accent color the
    /// user chose (on Windows), the Segoe UI font when the system has it, and
    /// motion without bounce.
    R_LOOK_WINDOWS_DARK = 0x00E6,
    R_LOOK_WINDOWS_LIGHT = 0x00E7,
    /// macOS (Sequoia, Aqua): its controls, its colors, the accent color the
    /// user chose (on macOS), the San Francisco font when the system has it,
    /// no change under the pointer, and selections in the accent color.
    R_LOOK_MACOS_DARK = 0x00E8,
    R_LOOK_MACOS_LIGHT = 0x00E9,
    /// GNOME (libadwaita), the desktop of most Linux distributions: flat
    /// rounded controls, the accent and the font of the desktop (on Linux).
    R_LOOK_GNOME_DARK = 0x00EA,
    R_LOOK_GNOME_LIGHT = 0x00EB,
    /// The look of the platform the application runs on: Windows on Windows,
    /// macOS on macOS (macOS Glass from macOS 26 on), GNOME on Linux and the
    /// other systems.
    R_LOOK_NATIVE_DARK = 0x00EC,
    R_LOOK_NATIVE_LIGHT = 0x00ED,
    /// macOS 26 (Tahoe, Liquid Glass): the controls of macOS, larger and
    /// rounder, and glass where the system puts it, on what floats above the
    /// content: header bars and their buttons, menus, drop-down lists,
    /// tooltips, sheets; the knobs of sliders and switches turn into a lens
    /// of clear glass while they are held. The content itself (fields, lists,
    /// text) stays opaque. The accent color and the font of the system, on
    /// macOS.
    R_LOOK_MACOS_GLASS_DARK = 0x00EE,
    R_LOOK_MACOS_GLASS_LIGHT = 0x00EF,
}

/// @deprecated The built-in themes of Raven 0.2, now looks: R_THEME_DARK is
/// R_LOOK_RAVEN_DARK and so on, and Rtheme_apply is Rlook_set.
alias RTheme = int;
enum : RTheme
{
    /// Flat, dense themes for tools.
    R_THEME_DARK = 0x00E0,
    R_THEME_LIGHT = 0x00E1,
    /// Glass themes: controls are capsules of translucent glass that refract
    /// and blur what is behind them, catch the light on their rim and react
    /// to the pointer with short animations. Windows get a soft colored
    /// background unless they have their own (Rwindow_set_background,
    /// Rwindow_set_clear_color).
    R_THEME_GLASS_DARK = 0x00E2,
    R_THEME_GLASS_LIGHT = 0x00E3,
    /// High contrast, for low vision: pure black and white, yellow (or blue)
    /// focus and selection, thick borders, larger text (raven_accessibility.h,
    /// Raccessibility_set_high_contrast).
    R_THEME_HIGH_CONTRAST_DARK = 0x00E4,
    R_THEME_HIGH_CONTRAST_LIGHT = 0x00E5,
}

/// What surfaces are made of, from the clearest to the most opaque. A theme
/// has one material for everything (Rtheme_set_material); any widget can be
/// given its own (Rwidget_set_material, Material="..." in XML).
///
/// The three glasses share the same anatomy (a tint over what is behind, a
/// rim that bends it and catches the light, a shadow) and differ by how much
/// they let through. Within one material, surfaces are also told apart by
/// their height above the window: bars lie flat, panels float a little,
/// controls a little more, menus and dialogs highest; each level has a
/// brighter rim and a deeper shadow than the one below.
alias RMaterial = int;
enum : RMaterial
{
    /// Opaque: filled with the colors of the theme. The material of R_THEME_DARK and R_THEME_LIGHT.
    R_MATERIAL_SOLID = 0x02E0,
    /// Clear glass: what is behind stays sharp enough to be recognized, strongly bent at the rim.
    R_MATERIAL_GLASS = 0x02E1,
    /// Frosted glass: what is behind is blurred into soft colors. The material of the glass themes.
    R_MATERIAL_FROSTED_GLASS = 0x02E2,
    /// Frosted glass colored by the accent color of the theme (or of the widget): for what must stand out.
    R_MATERIAL_TINTED_GLASS = 0x02E3,
    /// Not a material: "the one of the theme". Removes the material given to a widget.
    R_MATERIAL_DEFAULT = 0x02E4,
}

/// Color roles. The comment lists the widgets reading each role.
alias RColorRole = int;
enum : RColorRole
{
    /// Window clear color.
    R_COLOR_WINDOW = 0x0100,
    /// Border background.
    R_COLOR_PANEL = 0x0101,
    /// Border outline, list and input outlines.
    R_COLOR_BORDER = 0x0102,
    /// Text. Inherited by the children of the widget it is set on.
    R_COLOR_TEXT = 0x0103,
    R_COLOR_TEXT_DISABLED = 0x0104,
    R_COLOR_TEXT_PLACEHOLDER = 0x0105,
    /// Primary buttons, checked boxes, slider fill, progress fill.
    R_COLOR_ACCENT = 0x0106,
    R_COLOR_ACCENT_HOVERED = 0x0107,
    R_COLOR_ACCENT_PRESSED = 0x0108,
    /// Text and marks drawn on top of the accent color.
    R_COLOR_ACCENT_TEXT = 0x0109,
    /// Button, combo box, check box background.
    R_COLOR_CONTROL = 0x010A,
    R_COLOR_CONTROL_HOVERED = 0x010B,
    R_COLOR_CONTROL_PRESSED = 0x010C,
    R_COLOR_CONTROL_BORDER = 0x010D,
    /// Text input, spin box, list and tree background.
    R_COLOR_INPUT = 0x010E,
    /// Keyboard focus outline.
    R_COLOR_FOCUS = 0x010F,
    /// Selected rows and selected text.
    R_COLOR_SELECTION = 0x0110,
    R_COLOR_ROW_HOVERED = 0x0111,
    /// Slider track, progress background, scrollbar track.
    R_COLOR_TRACK = 0x0112,
    /// Scrollbar thumb, slider handle.
    R_COLOR_HANDLE = 0x0113,
    R_COLOR_HANDLE_HOVERED = 0x0114,
    R_COLOR_SEPARATOR = 0x0115,
    /// Menu bar, tab bar, expander header.
    R_COLOR_HEADER = 0x0116,
    R_COLOR_HEADER_HOVERED = 0x0117,
    /// Active tab.
    R_COLOR_TAB_ACTIVE = 0x0118,
    /// Menus, combo box lists.
    R_COLOR_POPUP = 0x0119,
    R_COLOR_POPUP_BORDER = 0x011A,
    R_COLOR_SHADOW = 0x011B,
    R_COLOR_TOOLTIP = 0x011C,
    R_COLOR_TOOLTIP_TEXT = 0x011D,
    /// Track of a switch that is on.
    R_COLOR_SWITCH = 0x011E,
    /// What went well, what needs attention, what is wrong or destroys something (markers, badges, classes).
    R_COLOR_SUCCESS = 0x011F,
    R_COLOR_WARNING = 0x0120,
    R_COLOR_DANGER = 0x0121,
    /// Links of formatted text.
    R_COLOR_LINK = 0x0122,
    /// Background of code in formatted text.
    R_COLOR_CODE = 0x0123,
    /// The matches of a search in a text editor (usually see-through).
    R_COLOR_SEARCH_MATCH = 0x0124,
    /// The selected match of a search in a text editor.
    R_COLOR_SEARCH_CURRENT = 0x0125,
    /// Wavy underline of the misspelled words of a TextInput or a TextEditor (spell checking).
    R_COLOR_SPELLING = 0x0126,
    /// Diff view: the background of an added line and of a removed line (see-through: the background shows).
    R_COLOR_DIFF_ADDED = 0x0127,
    R_COLOR_DIFF_REMOVED = 0x0128,
    /// Diff view: the words that changed inside an added line and inside a removed line, over the color of the line.
    R_COLOR_DIFF_ADDED_WORD = 0x0129,
    R_COLOR_DIFF_REMOVED_WORD = 0x012A,
}

/// Sizes, in logical units.
alias RMetric = int;
enum : RMetric
{
    R_METRIC_FONT_SIZE = 0x0140,
    R_METRIC_CORNER_RADIUS = 0x0141,
    R_METRIC_BORDER_WIDTH = 0x0142,
    /// Height of buttons, inputs, combo boxes, tabs, menu bars.
    R_METRIC_CONTROL_HEIGHT = 0x0143,
    /// Horizontal / vertical padding inside controls.
    R_METRIC_PADDING_X = 0x0144,
    R_METRIC_PADDING_Y = 0x0145,
    /// Gap between an icon or a check mark and its text.
    R_METRIC_SPACING = 0x0146,
    R_METRIC_SCROLLBAR_SIZE = 0x0147,
    /// Height of list, tree and menu rows.
    R_METRIC_ROW_HEIGHT = 0x0148,
    /// Indentation per tree level.
    R_METRIC_INDENT = 0x0149,
    R_METRIC_SPLITTER_SIZE = 0x014A,
    R_METRIC_CHECK_SIZE = 0x014B,
    R_METRIC_SLIDER_HANDLE_SIZE = 0x014C,
    /// Corner radius of menus, drop-down lists and tooltips.
    R_METRIC_POPUP_RADIUS = 0x014D,
    /// The glass of the theme: each one multiplies what the material gives,
    /// 1 = unchanged. Frost (how much is blurred), refraction (how far the rim
    /// bends what is behind), saturation (of what is seen through), rim (the
    /// light it catches) and shadow (the one it drops).
    R_METRIC_GLASS_FROST = 0x014E,
    R_METRIC_GLASS_REFRACTION = 0x014F,
    R_METRIC_GLASS_SATURATION = 0x0150,
    R_METRIC_GLASS_RIM = 0x0151,
    R_METRIC_GLASS_SHADOW = 0x0152,
    /// Radius of the blur of a BackgroundBlur that was not given one.
    R_METRIC_BLUR_RADIUS = 0x0153,
}

/// The styles of a font (Rfont_get_variant).
alias RFontStyle = int;
enum : RFontStyle
{
    R_FONT_REGULAR = 0x0420,
    R_FONT_BOLD = 0x0421,
    R_FONT_ITALIC = 0x0422,
    R_FONT_BOLD_ITALIC = 0x0423,
}

alias RFilterType = int;
enum : RFilterType
{
    R_FILTER_LINEAR = 0x02C0,
    /// No smoothing: keeps pixel art sharp.
    R_FILTER_NEAREST = 0x02C1,
    /// Smooth, with mipmaps: an image shown much smaller than its size stays
    /// clean instead of shimmering, for a third more GPU memory. The default
    /// of the textures made from image files (Rtexture_create...). Backends
    /// without mipmaps treat it as R_FILTER_LINEAR.
    R_FILTER_MIPMAP = 0x02C2,
}

alias RWidgetType = int;
enum : RWidgetType
{
    /// Stacks children top to bottom. Slate: SVerticalBox.
    R_WIDGET_VBOX = 0x0200,
    /// Stacks children left to right. Slate: SHorizontalBox.
    R_WIDGET_HBOX = 0x0201,
    /// Rows and columns with spans and fill coefficients. Slate: SGridPanel.
    R_WIDGET_GRID = 0x0202,
    /// Grid whose cells all have the same size. Slate: SUniformGridPanel.
    R_WIDGET_UNIFORM_GRID = 0x0203,
    /// Draws children on top of each other. Slate: SOverlay.
    R_WIDGET_OVERLAY = 0x0204,
    /// One child with a background, an outline and inner padding. Slate: SBorder.
    R_WIDGET_BORDER = 0x0205,
    /// One child with size constraints or a fixed aspect ratio. Slate: SBox.
    R_WIDGET_SIZE_BOX = 0x0206,
    /// Empty space. Slate: SSpacer.
    R_WIDGET_SPACER = 0x0207,
    /// Scrollable stack of children. Slate: SScrollBox.
    R_WIDGET_SCROLL_BOX = 0x0208,
    /// Children separated by draggable handles. Slate: SSplitter.
    R_WIDGET_SPLITTER = 0x0209,
    /// Flows children and wraps to the next line. Slate: SWrapBox.
    R_WIDGET_WRAP_BOX = 0x020A,
    /// Children placed with anchors and offsets. Slate: SConstraintCanvas.
    R_WIDGET_CANVAS = 0x020B,
    /// Shows one child at a time. Slate: SWidgetSwitcher.
    R_WIDGET_SWITCHER = 0x020C,
    /// Tab bar + one page per child.
    R_WIDGET_TAB_VIEW = 0x020D,
    /// Collapsible header + one child. Slate: SExpandableArea.
    R_WIDGET_EXPANDER = 0x020E,
    R_WIDGET_LABEL = 0x020F,
    R_WIDGET_BUTTON = 0x0210,
    R_WIDGET_CHECKBOX = 0x0211,
    R_WIDGET_SLIDER = 0x0212,
    R_WIDGET_PROGRESSBAR = 0x0213,
    R_WIDGET_IMAGE = 0x0214,
    R_WIDGET_TEXT_INPUT = 0x0215,
    R_WIDGET_SPIN_BOX = 0x0216,
    R_WIDGET_COMBO_BOX = 0x0217,
    R_WIDGET_SEPARATOR = 0x0218,
    R_WIDGET_LIST_VIEW = 0x0219,
    R_WIDGET_TREE_VIEW = 0x021A,
    R_WIDGET_MENU_BAR = 0x021B,
    R_WIDGET_MENU = 0x021C,
    R_WIDGET_MENU_ITEM = 0x021D,
    /// Area showing content rendered by the application.
    R_WIDGET_VIEWPORT = 0x021E,
    /// Widget painted and measured by application callbacks.
    R_WIDGET_CUSTOM = 0x021F,
    /// Multi-line text editor.
    R_WIDGET_TEXT_EDITOR = 0x0220,
    /// Title bar of a window with a custom header, holding any widget.
    R_WIDGET_HEADER_BAR = 0x0221,
    /// Panels docked side by side or behind tabs, that the user rearranges.
    R_WIDGET_DOCK_AREA = 0x0222,
    /// A capsule that unfolds into a panel, at the top of a window.
    R_WIDGET_ISLAND = 0x0223,
    /// Explorer of the files of the computer.
    R_WIDGET_FILE_BROWSER = 0x0224,
    /// One child over a blurred view of what is behind it.
    R_WIDGET_BACKGROUND_BLUR = 0x0225,
    /// Chooses a color: hue, saturation, value, opacity, by hand or by numbers.
    R_WIDGET_COLOR_PICKER = 0x0226,
    /// Tracks of clips and keys along a time ruler.
    R_WIDGET_TIMELINE = 0x0227,
    /// Nodes linked by wires, on a canvas that pans and zooms.
    R_WIDGET_NODE_GRAPH = 0x0228,
    /// Grid of tiles (an icon over a name), virtualized. Slate: STileView.
    R_WIDGET_TILE_VIEW = 0x0229,
    /// Blocks that snap into each other, in the style of Scratch.
    R_WIDGET_BLOCK_EDITOR = 0x022A,
    /// Rows of cells under columns that can be resized and sorted, virtualized.
    R_WIDGET_TABLE = 0x022B,
    /// A date, chosen in a calendar that drops down.
    R_WIDGET_DATE_PICKER = 0x022C,
    /// A time of the day: hours, minutes, optionally seconds.
    R_WIDGET_TIME_PICKER = 0x022D,
    /// A short message that rises for a few seconds, with an optional action ("Undo").
    R_WIDGET_TOAST = 0x022E,
    /// The path to the current place: links separated by chevrons.
    R_WIDGET_BREADCRUMB = 0x022F,
    /// A score shown and chosen with stars.
    R_WIDGET_RATING = 0x0230,
    /// Page numbers with previous and next.
    R_WIDGET_PAGINATION = 0x0231,
    /// Curves of X / Y data: legend, line styles, markers, log axes, a second X and Y axis, pan and zoom.
    R_WIDGET_PLOT = 0x0232,
    /// The pages of a PDF document, scrolled and zoomed (drawn by PDFium, loaded at run time).
    R_WIDGET_PDF_VIEW = 0x0233,
    /// The charts of dashboards: pie, donut, gauge, heatmap, sparkline (RChartKind).
    R_WIDGET_CHART = 0x0234,
    /// A map of slippy-map tiles given by the application (or read from files): panned, zoomed, with markers.
    R_WIDGET_MAP_VIEW = 0x0235,
    /// Pages shown one at a time and swiped (a page view), with dots and arrows.
    R_WIDGET_CAROUSEL = 0x0236,
    /// A web page shown by the engine of the system (WKWebView, WebView2) in a view kept over the widget.
    R_WIDGET_SYSTEM_WEB_VIEW = 0x0237,
    /// The differences between two texts or a patch: unified or side by side, folded, virtualized (raven_tools.h).
    R_WIDGET_DIFF_VIEW = 0x0238,
    /// A diagram written in Mermaid: flowchart, sequence, state, class, ER, Gantt, XYChart, timeline, gitGraph, mindmap, pie (raven_tools.h).
    R_WIDGET_MERMAID_VIEW = 0x0239,
    /// A Table whose rows nest (files and folders): a hierarchy with columns, stored or virtual (raven_controls.h).
    R_WIDGET_TREE_TABLE = 0x023A,
    /// Styled text edited: paragraphs, titles, lists, quotes, code; bold, italic, links; Markdown and HTML (raven_text_editor.h).
    R_WIDGET_RICH_TEXT_EDITOR = 0x023B,
    /// The picture of a media player, with controls (raven_controls.h, VIDEO AND SOUND).
    R_WIDGET_VIDEO_VIEW = 0x023C,
    /// A Lottie animation (Bodymovin JSON from After Effects or LottieFiles), played (raven_controls.h).
    R_WIDGET_LOTTIE_VIEW = 0x023D,
}

alias RHAlign = int;
enum : RHAlign
{
    R_HALIGN_FILL = 0x0240,
    R_HALIGN_LEFT = 0x0241,
    R_HALIGN_CENTER = 0x0242,
    R_HALIGN_RIGHT = 0x0243,
}

alias RVAlign = int;
enum : RVAlign
{
    R_VALIGN_FILL = 0x0250,
    R_VALIGN_TOP = 0x0251,
    R_VALIGN_CENTER = 0x0252,
    R_VALIGN_BOTTOM = 0x0253,
}

alias RVisibility = int;
enum : RVisibility
{
    /// Drawn and laid out.
    R_VISIBLE = 0x0260,
    /// Not drawn, but still takes its space in the layout.
    R_HIDDEN = 0x0261,
    /// Not drawn and takes no space.
    R_COLLAPSED = 0x0262,
}

/// How a widget arrives. A transition animates what the widget and its
/// children draw; the layout is not affected, the widget is in place from the
/// first frame for its neighbours and for the mouse.
alias RTransition = int;
enum : RTransition
{
    R_TRANSITION_NONE = 0x0300,
    /// Becomes opaque.
    R_TRANSITION_FADE = 0x0301,
    /// Grows from a smaller size and bounces a little past its own.
    R_TRANSITION_POP = 0x0302,
    /// Shrinks from a larger size.
    R_TRANSITION_ZOOM = 0x0303,
    /// Flies in from below / above / the right / the left, and settles with a bounce.
    R_TRANSITION_FLY_UP = 0x0304,
    R_TRANSITION_FLY_DOWN = 0x0305,
    R_TRANSITION_FLY_LEFT = 0x0306,
    R_TRANSITION_FLY_RIGHT = 0x0307,
    /// Falls from above, squashes on landing and wobbles.
    R_TRANSITION_DROP = 0x0308,
    /// Short slide from the right / from the left, without bounce: pages that replace one another.
    R_TRANSITION_SLIDE_LEFT = 0x0309,
    R_TRANSITION_SLIDE_RIGHT = 0x030A,
}

alias ROrientation = int;
enum : ROrientation
{
    R_HORIZONTAL = 0x0270,
    R_VERTICAL = 0x0271,
}

/// The looks of a R_WIDGET_BACKGROUND_BLUR. The first three are drawn by
/// Raven from what the window shows behind the widget; the last one is the
/// blur of the OS, which sees what is behind the window itself.
alias RBlurStyle = int;
enum : RBlurStyle
{
    /// What is behind, out of focus, and nothing else (a Gaussian blur).
    R_BLUR_PLAIN = 0x0440,
    /// Frosted: blurred, its colors a little stronger, under a veil of the
    /// panel color of the theme, a fine grain and a hairline. The default.
    R_BLUR_FROSTED = 0x0441,
    /// Glass: a slab that bends what is behind at its rim and catches the
    /// light, as the glass materials do (RMaterial); the radius says how
    /// frosted it is.
    R_BLUR_GLASS = 0x0442,
    /// Native: the widget opens the window there, and what shows is what the
    /// OS puts behind the window (Rwindow_set_backdrop: the blurred desktop,
    /// acrylic, mica), under a light veil. It needs a window created with
    /// R_WINDOW_TRANSPARENT that the OS could make see-through; anywhere
    /// else it is drawn as R_BLUR_FROSTED. The radius is the one of the OS.
    R_BLUR_NATIVE = 0x0443,
}

alias RDirection = int;
enum : RDirection
{
    /// A widget: the direction of its parent (the default).
    R_DIRECTION_INHERIT = 0,
    R_DIRECTION_LTR = 0x0720,
    R_DIRECTION_RTL = 0x0721,
    /// The windows: the direction of the language.
    R_DIRECTION_AUTO = 0x0722,
}

alias RTextAlign = int;
enum : RTextAlign
{
    R_TEXT_ALIGN_LEFT = 0x0280,
    R_TEXT_ALIGN_CENTER = 0x0281,
    R_TEXT_ALIGN_RIGHT = 0x0282,
}

alias RToastKind = int;
enum : RToastKind
{
    /// A neutral message (the accent of the theme).
    R_TOAST_INFO = 0x04E0,
    R_TOAST_SUCCESS = 0x04E1,
    R_TOAST_WARNING = 0x04E2,
    R_TOAST_ERROR = 0x04E3,
}

/// What a Toast does with a message that comes while another one is shown.
alias RToastQueue = int;
enum : RToastQueue
{
    /// The new message takes the place of the one shown (the default).
    R_TOAST_REPLACE = 0x0500,
    /// The messages are shown one after the other, each for its own time.
    R_TOAST_SEQUENCE = 0x0501,
    /// Up to Rtoast_set_max_visible messages are shown at once, one above the other; the others wait.
    R_TOAST_STACK = 0x0502,
}

alias RButtonStyle = int;
enum : RButtonStyle
{
    /// Filled with R_COLOR_CONTROL.
    R_BUTTON_DEFAULT = 0x0290,
    /// Filled with R_COLOR_ACCENT.
    R_BUTTON_PRIMARY = 0x0291,
    /// No background until hovered (toolbars).
    R_BUTTON_FLAT = 0x0292,
}

alias RCheckboxStyle = int;
enum : RCheckboxStyle
{
    R_CHECKBOX_CHECK = 0x02A0,
    /// Round mark. Checking one unchecks the other radio boxes of the same parent.
    R_CHECKBOX_RADIO = 0x02A1,
    /// On / off switch.
    R_CHECKBOX_SWITCH = 0x02A2,
}

alias RStretch = int;
enum : RStretch
{
    /// Stretches the image to the widget, ignoring its aspect ratio.
    R_STRETCH_FILL = 0x02B0,
    /// Largest size that fits entirely, keeping the aspect ratio.
    R_STRETCH_FIT = 0x02B1,
    /// Smallest size that covers the widget, keeping the aspect ratio (cropped).
    R_STRETCH_COVER = 0x02B2,
    /// Original size, centered.
    R_STRETCH_NONE = 0x02B3,
}

/// The axes of a Plot.
alias RPlotAxis = int;
enum : RPlotAxis
{
    /// The horizontal axis under the data.
    R_PLOT_X = 0x0520,
    /// The vertical axis on the left.
    R_PLOT_Y = 0x0521,
    /// A second horizontal axis, over the data: shown when a series or a drag line uses it.
    R_PLOT_X2 = 0x0522,
    /// A second vertical axis, on the right: shown when a series or a drag line uses it.
    R_PLOT_Y2 = 0x0523,
}

/// How a PdfView sizes its pages.
alias RPdfFit = int;
enum : RPdfFit
{
    /// The widest page fills the width of the view (default).
    R_PDF_FIT_WIDTH = 0x05C0,
    /// The largest page fits whole in the view.
    R_PDF_FIT_PAGE = 0x05C1,
    /// The zoom of Rpdf_view_set_zoom; zooming with the wheel or the keys switches to it.
    R_PDF_FIT_NONE = 0x05C2,
}

/// What a PdfView holds.
alias RPdfStatus = int;
enum : RPdfStatus
{
    /// No document.
    R_PDF_EMPTY = 0x05D0,
    /// A document is shown.
    R_PDF_LOADED = 0x05D1,
    /// The document needs a password, or the one given is wrong: load it again with one.
    R_PDF_NEEDS_PASSWORD = 0x05D2,
    /// The file could not be read, or is not a PDF document.
    R_PDF_ERROR = 0x05D3,
    /// The PDFium library was not found (see Rpdf_is_available).
    R_PDF_UNAVAILABLE = 0x05D4,
}

/// The fonts of a PDF document (Rpdf_document_set_font): those of Raven, then the ones added (2, 3...).
alias RPdfFont = int;
enum : RPdfFont
{
    /// Roboto, the font of the interface of Raven.
    R_PDF_FONT_SANS = 0,
    /// Roboto Mono.
    R_PDF_FONT_MONO = 1,
}

/// How a shape of a PDF document is painted: a bitmask.
alias RPdfPaint = int;
enum : RPdfPaint
{
    /// Filled with the fill color.
    R_PDF_FILL = 1,
    /// Outlined with the stroke color and the line width.
    R_PDF_STROKE = 2,
}

/// A bitmask of styles of the text of a PDF document.
alias RPdfTextStyle = int;
enum : RPdfTextStyle
{
    R_PDF_TEXT_BOLD = 1,
    R_PDF_TEXT_ITALIC = 2,
    R_PDF_TEXT_UNDERLINE = 4,
}

alias RPdfPrintFlags = int;
enum : RPdfPrintFlags
{
    /// No dialog: printed at once on the printer named, else the default one.
    R_PDF_PRINT_NO_DIALOG = 1,
}

/// Where a tile of a MapView stands (Rmap_view_get_tile_state).
alias RMapTileState = int;
enum : RMapTileState
{
    /// Not in the view's cache: never asked for, no longer wanted, or evicted.
    R_MAP_TILE_NONE = 0x0600,
    /// Asked for (the tile callback was called, or the file is being read): waiting for its pixels.
    R_MAP_TILE_PENDING = 0x0601,
    /// Its pixels are in the cache.
    R_MAP_TILE_LOADED = 0x0602,
    /// The application said it has none (Rmap_view_set_tile_failed), or its file could not be read.
    R_MAP_TILE_FAILED = 0x0603,
}

/// How an axis of a Plot spreads its values.
alias RPlotScale = int;
enum : RPlotScale
{
    R_PLOT_SCALE_LINEAR = 0x0530,
    /// Powers of ten at even distances; only values above zero are shown.
    R_PLOT_SCALE_LOG = 0x0531,
    /// Symmetric logarithm: linear between -t and t (Rplot_set_axis_linear_threshold,
    /// 1 by default), logarithmic beyond on both sides: shows zero and the
    /// negative values a logarithm cannot.
    R_PLOT_SCALE_SYMLOG = 0x0532,
}

/// How the line of a series of a Plot is drawn.
alias RPlotLine = int;
enum : RPlotLine
{
    R_PLOT_LINE_SOLID = 0x0540,
    R_PLOT_LINE_DASHED = 0x0541,
    R_PLOT_LINE_DOTTED = 0x0542,
    R_PLOT_LINE_DASH_DOT = 0x0543,
    /// No line: only the markers (a scatter plot).
    R_PLOT_LINE_NONE = 0x0544,
}

/// The mark drawn on each point of a series of a Plot.
alias RPlotMarker = int;
enum : RPlotMarker
{
    R_PLOT_MARKER_NONE = 0x0550,
    R_PLOT_MARKER_CIRCLE = 0x0551,
    R_PLOT_MARKER_SQUARE = 0x0552,
    R_PLOT_MARKER_DIAMOND = 0x0553,
    R_PLOT_MARKER_TRIANGLE_UP = 0x0554,
    R_PLOT_MARKER_TRIANGLE_DOWN = 0x0555,
    R_PLOT_MARKER_CROSS = 0x0556,
    R_PLOT_MARKER_PLUS = 0x0557,
    R_PLOT_MARKER_ASTERISK = 0x0558,
}

/// Where the legend of a Plot is.
alias RPlotLegend = int;
enum : RPlotLegend
{
    R_PLOT_LEGEND_HIDDEN = 0x0560,
    R_PLOT_LEGEND_TOP_LEFT = 0x0561,
    R_PLOT_LEGEND_TOP = 0x0562,
    R_PLOT_LEGEND_TOP_RIGHT = 0x0563,
    R_PLOT_LEGEND_RIGHT = 0x0564,
    R_PLOT_LEGEND_BOTTOM_RIGHT = 0x0565,
    R_PLOT_LEGEND_BOTTOM = 0x0566,
    R_PLOT_LEGEND_BOTTOM_LEFT = 0x0567,
    R_PLOT_LEGEND_LEFT = 0x0568,
    /// To the right of the data, outside it.
    R_PLOT_LEGEND_OUTSIDE = 0x0569,
}

/// What a Chart draws.
alias RChartKind = int;
enum : RChartKind
{
    /// Slices of a whole, as parts of a disc (the default).
    R_CHART_PIE = 0x0590,
    /// Slices of a whole, as parts of a ring; its middle shows the total, or the slice under the pointer.
    R_CHART_DONUT = 0x0591,
    /// One value within a range, on an arc; bands color parts of the range.
    R_CHART_GAUGE = 0x0592,
    /// A grid of values, each cell colored from the low color to the high one.
    R_CHART_HEATMAP = 0x0593,
    /// A small line of values without axes, to sit in a tile or a cell of a table.
    R_CHART_SPARKLINE = 0x0594,
}

/// What happens in a SystemWebView (Rsystem_web_view_set_event_callback).
alias RSystemWebViewEvent = int;
enum : RSystemWebViewEvent
{
    /// The view shows another address (Rsystem_web_view_get_url).
    R_SYSTEM_WEB_VIEW_NAVIGATED = 0x0B90,
    /// The title of the page changed (Rsystem_web_view_get_title).
    R_SYSTEM_WEB_VIEW_TITLE = 0x0B91,
    /// A page starts loading.
    R_SYSTEM_WEB_VIEW_LOADING = 0x0B92,
    /// The page and what it refers to are loaded.
    R_SYSTEM_WEB_VIEW_LOADED = 0x0B93,
    /// The page could not be loaded, or the engine showing it stopped (Rsystem_web_view_get_error).
    R_SYSTEM_WEB_VIEW_FAILED = 0x0B94,
}

/// Where a media player is (Rmedia_player_get_state).
alias RMediaState = int;
enum : RMediaState
{
    /// Nothing is loaded.
    R_MEDIA_EMPTY = 0x0CD0,
    /// A file or an address is being opened: its duration and its size are not known yet.
    R_MEDIA_LOADING = 0x0CD1,
    /// Loaded and still: paused, stopped, or loaded without being played.
    R_MEDIA_PAUSED = 0x0CD2,
    R_MEDIA_PLAYING = 0x0CD3,
    /// It played to its end (without Loop); Rmedia_player_play starts it again.
    R_MEDIA_ENDED = 0x0CD4,
    /// It cannot be played (Rmedia_player_get_error).
    R_MEDIA_ERROR = 0x0CD5,
}

/// What a media player tells (Rmedia_player_set_event_callback).
alias RMediaEvent = int;
enum : RMediaEvent
{
    /// The state changed (Rmedia_player_get_state).
    R_MEDIA_EVENT_STATE = 0x0CD8,
    /// It is opened: its duration, the size of its picture and its tracks are known.
    R_MEDIA_EVENT_LOADED = 0x0CD9,
    /// The position moved: about four times a second while it plays, and after a seek.
    R_MEDIA_EVENT_TIME = 0x0CDA,
    /// It played to its end. With Loop it starts again instead, and this is not sent.
    R_MEDIA_EVENT_ENDED = 0x0CDB,
    /// It cannot be played: a missing file, a format the system does not read... (Rmedia_player_get_error).
    R_MEDIA_EVENT_ERROR = 0x0CDC,
}

/// What happened to the playback of a LottieView (RLottieCallback).
alias RLottieEvent = int;
enum : RLottieEvent
{
    /// It played to the end of its segment (to its start, played backwards) and stopped there.
    R_LOTTIE_COMPLETE = 0x0E80,
    /// It reached the end of its segment and starts it again (Loop).
    R_LOTTIE_LOOP = 0x0E81,
}

/// How the rows of a Table are selected (Rtable_set_selection_mode).
alias RTableSelectionMode = int;
enum : RTableSelectionMode
{
    /// One row at a time (the default).
    R_TABLE_SELECTION_SINGLE = 0x0BC0,
    /// Any number of rows: Ctrl/Cmd+click, Shift+click, Shift+arrows, Space, Ctrl/Cmd+A.
    R_TABLE_SELECTION_MULTIPLE = 0x0BC1,
    /// The user selects nothing (the rows are only shown; cells may still be edited and checked).
    R_TABLE_SELECTION_NONE = 0x0BC2,
}

/// What the cells of a column show (Rtable_set_column_kind).
alias RTableColumnKind = int;
enum : RTableColumnKind
{
    /// Their text (the default).
    R_TABLE_COLUMN_TEXT = 0x0BD0,
    /// A check box, checked when the text is "1", "true" or "yes". The user
    /// toggles it with a click or Space unless the column is made not
    /// editable; the cell edited callback is then called with "1" or "0".
    R_TABLE_COLUMN_CHECK = 0x0BD1,
    /// A progress bar, from a number 0..1 or a percentage ("45%"); an empty cell shows nothing.
    R_TABLE_COLUMN_PROGRESS = 0x0BD2,
}

/// What a DatePicker chooses (SelectionMode="Single|Range" in XML).
alias RDateSelectionMode = int;
enum : RDateSelectionMode
{
    /// One date (the default): Rdate_picker_get_date.
    R_DATE_SELECTION_SINGLE = 0x0D00,
    /// A first and a last day: Rdate_picker_get_selection.
    R_DATE_SELECTION_RANGE = 0x0D01,
}

/// Shorthands of Rtext_editor_set_language for two languages.
alias RSyntax = int;
enum : RSyntax
{
    R_SYNTAX_NONE = 0x0340,
    R_SYNTAX_XML = 0x0341,
    R_SYNTAX_C = 0x0342,
}

alias RLanguageFlags = int;
enum : RLanguageFlags
{
    /// Tags and attributes instead of code: XML, HTML. The words and the comments of the description are not used.
    R_LANGUAGE_MARKUP = 1,
    /// Selectors, properties and values: CSS.
    R_LANGUAGE_STYLE_SHEET = 2,
    /// A block comment may hold another one (Rust).
    R_LANGUAGE_NESTED_COMMENTS = 4,
    /// Between single quotes there is one character; any other single quote is not a text (C, Java, Rust).
    R_LANGUAGE_CHAR_LITERALS = 8,
    /// A line that ends with ':' indents the next one (Python).
    R_LANGUAGE_INDENT_ON_COLON = 0x0010,
    /// The words of the language are recognized whatever their case.
    R_LANGUAGE_IGNORE_CASE = 0x0020,
    /// Markup that holds JavaScript in script elements and CSS in style elements (HTML).
    R_LANGUAGE_EMBEDS = 0x0040,
    /// Formatted text written in Markdown: titles, strong and emphasized
    /// text, code, links, lists. The editor shows the text as it is written,
    /// marks included, with strong text in bold, emphasized text in italic
    /// and titles in bold: what will be formatted is seen while typing.
    R_LANGUAGE_FORMATTED_TEXT = 0x0080,
}

/// What a part of the text is, for the language of the editor (Rtext_editor_get_token).
alias RToken = int;
enum : RToken
{
    R_TOKEN_TEXT = 0x03A0,
    R_TOKEN_COMMENT = 0x03A1,
    R_TOKEN_STRING = 0x03A2,
    R_TOKEN_NUMBER = 0x03A3,
    R_TOKEN_KEYWORD = 0x03A4,
    /// A type, or a name that is always there.
    R_TOKEN_TYPE = 0x03A5,
    /// A name followed by an opening parenthesis.
    R_TOKEN_FUNCTION = 0x03A6,
    /// The name of an element, in markup and in the selectors of a style sheet.
    R_TOKEN_TAG = 0x03A7,
    /// The name of an attribute (markup), of a class or of a property (style sheets), of a key (JSON).
    R_TOKEN_ATTRIBUTE = 0x03A8,
    R_TOKEN_PUNCTUATION = 0x03A9,
    /// A line for the preprocessor, an annotation, a declaration of a document.
    R_TOKEN_DIRECTIVE = 0x03AA,
    /// Formatted text (the Markdown language): a title, strong text, emphasized text, a link.
    R_TOKEN_HEADING = 0x03AB,
    R_TOKEN_STRONG = 0x03AC,
    R_TOKEN_EMPHASIS = 0x03AD,
    R_TOKEN_LINK = 0x03AE,
}

/// Options of a search (Rtext_editor_set_search), a bitmask.
alias RSearchFlags = int;
enum : RSearchFlags
{
    /// Upper and lower case differ. Without it the case is ignored, for the
    /// letters of ASCII, Latin-1, the Latin letters of Unicode, Greek,
    /// Cyrillic and Armenian.
    R_SEARCH_MATCH_CASE = 1,
    /// A match is a whole word: "for" does not find the start of "format".
    R_SEARCH_WHOLE_WORD = 2,
    /// The query is a regular expression: . [a-z] [^a-z] \d \w \s \b ^ $
    /// (...) (?:...) a|b * + ? {n,m}, and lazy with a ? after. No back
    /// reference inside the expression and no look-around: in exchange, the
    /// time of a search only grows with the text, whatever the expression.
    /// A match is never empty. In the replacement, $1 to $9 are the groups,
    /// $0 the whole match, $$ a dollar, \n a line break, \t a tab.
    R_SEARCH_REGEX = 4,
}

/// What a marker says about the text it underlines.
alias RMarkerKind = int;
enum : RMarkerKind
{
    R_MARKER_ERROR = 0x0350,
    R_MARKER_WARNING = 0x0351,
    R_MARKER_INFO = 0x0352,
}

/// Looks of text: a bitmask.
alias RRichTextStyle = int;
enum : RRichTextStyle
{
    R_RICH_TEXT_BOLD = 1,
    R_RICH_TEXT_ITALIC = 2,
    R_RICH_TEXT_UNDERLINE = 4,
    R_RICH_TEXT_STRIKETHROUGH = 8,
    /// Inline code: a monospace font on a tile.
    R_RICH_TEXT_CODE = 0x0010,
    /// Only in what Rrich_text_editor_get_style returns: the text is a link (Rrich_text_editor_set_link sets it).
    R_RICH_TEXT_LINK = 0x0020,
}

/// Kinds of paragraphs.
alias RRichTextBlock = int;
enum : RRichTextBlock
{
    R_RICH_TEXT_PARAGRAPH = 0x0CC0,
    R_RICH_TEXT_HEADING_1 = 0x0CC1,
    R_RICH_TEXT_HEADING_2 = 0x0CC2,
    R_RICH_TEXT_HEADING_3 = 0x0CC3,
    /// An item of a bulleted list.
    R_RICH_TEXT_BULLET_LIST = 0x0CC4,
    /// An item of a numbered list: numbered 1, 2, 3... in its list and its level.
    R_RICH_TEXT_NUMBERED_LIST = 0x0CC5,
    R_RICH_TEXT_QUOTE = 0x0CC6,
    /// A line of a block of code: monospace, kept as typed, no looks.
    R_RICH_TEXT_CODE_BLOCK = 0x0CC7,
}

/// Buttons of a header bar.
alias RHeaderButtons = int;
enum : RHeaderButtons
{
    R_HEADER_NO_BUTTONS = 0,
    R_HEADER_CLOSE = 1,
    R_HEADER_MINIMIZE = 2,
    R_HEADER_MAXIMIZE = 4,
    R_HEADER_ALL_BUTTONS = 7,
}

/// A progress bar on the icon of the application (Rwindow_set_taskbar_progress).
alias RTaskbarProgress = int;
enum : RTaskbarProgress
{
    R_TASKBAR_PROGRESS_NONE = 0x07A0,
    R_TASKBAR_PROGRESS_NORMAL = 0x07A1,
    /// Shown as paused (yellow on Windows).
    R_TASKBAR_PROGRESS_PAUSED = 0x07A2,
    /// Shown as failed (red on Windows).
    R_TASKBAR_PROGRESS_ERROR = 0x07A3,
    /// Something goes on, without knowing how far it is.
    R_TASKBAR_PROGRESS_INDETERMINATE = 0x07A4,
}

/// Where a panel goes in a dock area, relative to another panel or to the whole area.
alias RDockSide = int;
enum : RDockSide
{
    R_DOCK_LEFT = 0x0360,
    R_DOCK_RIGHT = 0x0361,
    R_DOCK_TOP = 0x0362,
    R_DOCK_BOTTOM = 0x0363,
    /// Behind the same tabs as the other panel.
    R_DOCK_TAB = 0x0364,
}

alias RDockFloatMode = int;
enum : RDockFloatMode
{
    R_DOCK_FLOAT_WINDOW = 0,
    R_DOCK_FLOAT_IN_WINDOW = 1,
}

alias RVisualPreset = int;
enum : RVisualPreset
{
    /// The look of the theme of the window: its platform, dark or light.
    R_PRESET_AUTO = 0x0510,
    /// Cards with soft shadows, few lines (follows dark or light).
    R_PRESET_MODERN = 0x0511,
    /// Headers in gradients, a grid of lines, thick links that glow; pins of the type "exec" are arrows.
    R_PRESET_BLUEPRINT = 0x0512,
    /// Compact nodes, flat headers in muted colors, thin links.
    R_PRESET_BLENDER = 0x0513,
    /// Almost black, outlines and links of light.
    R_PRESET_NEON = 0x0514,
}

/// What an item of a timeline is.
alias RTimelineItem = int;
enum : RTimelineItem
{
    R_TIMELINE_NONE = 0x0460,
    R_TIMELINE_CLIP = 0x0461,
    R_TIMELINE_KEY = 0x0462,
    R_TIMELINE_MARKER = 0x0463,
}

alias RBlockShape = int;
enum : RBlockShape
{
    /// A step: snaps under another one, others snap under it.
    R_BLOCK_STATEMENT = 0x0700,
    /// Starts a script ("when the game starts"): nothing goes above it.
    R_BLOCK_HAT = 0x0701,
    /// Ends a script ("stop"): nothing goes under it.
    R_BLOCK_CAP = 0x0702,
    /// Wraps stacks in its mouths ("repeat", "if ... else").
    R_BLOCK_C = 0x0703,
    /// A rounded value that goes into a slot.
    R_BLOCK_REPORTER = 0x0704,
    /// A hexagonal condition that goes into a %b slot (or a %r one).
    R_BLOCK_BOOLEAN = 0x0705,
}

alias RBlockPlace = int;
enum : RBlockPlace
{
    R_BLOCK_NEXT = 0x0710,
    R_BLOCK_BODY = 0x0711,
    R_BLOCK_INPUT = 0x0712,
}

alias RDiffViewMode = int;
enum : RDiffViewMode
{
    /// One column: the removed lines, then the added lines, between the lines kept.
    R_DIFF_VIEW_UNIFIED = 0x0C50,
    /// Two columns: the left text and the right text side by side, aligned.
    R_DIFF_VIEW_SPLIT = 0x0C51,
}

alias RDiffSide = int;
enum : RDiffSide
{
    /// The text before (the old one, "a/", the lines removed).
    R_DIFF_LEFT = 0x0C54,
    /// The text after (the new one, "b/", the lines added).
    R_DIFF_RIGHT = 0x0C55,
}

alias RDiffRowKind = int;
enum : RDiffRowKind
{
    /// A line that is on both sides.
    R_DIFF_ROW_SAME = 0x0C58,
    /// A line of the left text only.
    R_DIFF_ROW_REMOVED = 0x0C59,
    /// A line of the right text only.
    R_DIFF_ROW_ADDED = 0x0C5A,
    /// Split mode: a removed line facing the added line that replaces it.
    R_DIFF_ROW_CHANGED = 0x0C5B,
    /// Unchanged lines folded away ("12 unchanged lines"); Rdiff_view_expand shows them.
    R_DIFF_ROW_FOLD = 0x0C5C,
    /// A patch: the header of a hunk ("@@ -12,7 +12,8 @@ main").
    R_DIFF_ROW_HUNK = 0x0C5D,
    /// A patch: the names of a file.
    R_DIFF_ROW_FILE = 0x0C5E,
    /// A note attached to the line above it (Rdiff_view_add_annotation).
    R_DIFF_ROW_NOTE = 0x0C5F,
}

/// How lines are compared (Rdiff_view_set_flags, Rdiff_unified).
alias RDiffFlags = int;
enum : RDiffFlags
{
    /// Spaces and tabs at the end of a line (and a carriage return) do not count.
    R_DIFF_IGNORE_TRAILING_SPACE = 1,
    /// No space or tab counts, wherever it is.
    R_DIFF_IGNORE_SPACE = 2,
    /// Upper and lower case letters are the same (A to Z).
    R_DIFF_IGNORE_CASE = 4,
}

alias RMermaidKind = int;
enum : RMermaidKind
{
    /// No diagram: the text is empty, or could not be read (Rmermaid_view_get_error).
    R_MERMAID_NONE = 0x0CF0,
    R_MERMAID_FLOWCHART = 0x0CF1,
    R_MERMAID_SEQUENCE = 0x0CF2,
    R_MERMAID_STATE = 0x0CF3,
    R_MERMAID_PIE = 0x0CF4,
    R_MERMAID_CLASS = 0x0CF5,
    R_MERMAID_ER = 0x0CF6,
    R_MERMAID_GANTT = 0x0CF7,
    R_MERMAID_XYCHART = 0x0E90,
    R_MERMAID_TIMELINE = 0x0E91,
    R_MERMAID_GITGRAPH = 0x0E92,
    R_MERMAID_MINDMAP = 0x0E93,
}

alias RMermaidFit = int;
enum : RMermaidFit
{
    /// Scaled down to the width of the widget, never up (the default).
    R_MERMAID_FIT_WIDTH = 0x0CF8,
    /// Its own size (times the zoom); put it in a ScrollBox to scroll.
    R_MERMAID_FIT_NONE = 0x0CF9,
    /// Scaled up or down to fill the widget, its proportions kept.
    R_MERMAID_FIT_CONTAIN = 0x0CFA,
}

/// How much a notification of the system asks for attention (Rnotification_show).
alias RNotificationUrgency = int;
enum : RNotificationUrgency
{
    /// No sound; may only go to the list of notifications.
    R_NOTIFICATION_LOW = 0x04F0,
    R_NOTIFICATION_NORMAL = 0x04F1,
    /// Stays until the user dismisses it, where the system allows it.
    R_NOTIFICATION_CRITICAL = 0x04F2,
}

/// What happened to a notification (Rnotification_set_callback).
alias RNotificationEvent = int;
enum : RNotificationEvent
{
    /// The user clicked the notification itself (not one of its buttons).
    R_NOTIFICATION_ACTIVATED = 0x0C20,
    /// The user clicked one of its buttons: `action` is the id of that button.
    R_NOTIFICATION_ACTION_INVOKED = 0x0C21,
    /// It went away without being clicked: closed by the user, or its time ran out (where the system tells).
    R_NOTIFICATION_DISMISSED = 0x0C22,
}

/// What the notifications of the system can do here (Rnotification_supports).
alias RNotificationFeature = int;
enum : RNotificationFeature
{
    /// Buttons (RNotificationDesc::actions).
    R_NOTIFICATION_FEATURE_ACTIONS = 1,
    /// A notification shown again with the same tag replaces the first one.
    R_NOTIFICATION_FEATURE_REPLACE = 2,
    /// Rnotification_close takes a notification away.
    R_NOTIFICATION_FEATURE_CLOSE = 4,
    /// An image beside the text (RNotificationDesc::icon).
    R_NOTIFICATION_FEATURE_ICON = 8,
    /// A click on the notification is reported (R_NOTIFICATION_ACTIVATED).
    R_NOTIFICATION_FEATURE_ACTIVATED = 0x0010,
    /// Its dismissal is reported (R_NOTIFICATION_DISMISSED).
    R_NOTIFICATION_FEATURE_DISMISSED = 0x0020,
}

alias RFileDialogFlags = int;
enum : RFileDialogFlags
{
    /// Several files can be chosen (Rfile_dialog_open): see Rfile_dialog_get_result.
    R_FILE_DIALOG_MULTIPLE = 1,
    /// Never the dialog of the OS: the file browser of Raven, in a dialog of the parent window.
    R_FILE_DIALOG_RAVEN = 2,
    R_FILE_DIALOG_SHOW_HIDDEN = 4,
}

alias RFileBrowserMode = int;
enum : RFileBrowserMode
{
    /// Choose an existing file.
    R_FILE_BROWSER_OPEN = 0x0380,
    /// Choose where to save: a name is typed; an existing file must be confirmed.
    R_FILE_BROWSER_SAVE = 0x0381,
    /// Choose a folder.
    R_FILE_BROWSER_FOLDER = 0x0382,
}

alias RMessageButtons = int;
enum : RMessageButtons
{
    R_MESSAGE_OK = 0x0390,
    R_MESSAGE_OK_CANCEL = 0x0391,
    R_MESSAGE_YES_NO = 0x0392,
    R_MESSAGE_YES_NO_CANCEL = 0x0393,
}

alias RMessageResult = int;
enum : RMessageResult
{
    /// Dismissed (Escape), or the Cancel button.
    R_MESSAGE_RESULT_CANCEL = 0,
    R_MESSAGE_RESULT_OK = 1,
    R_MESSAGE_RESULT_YES = 2,
    R_MESSAGE_RESULT_NO = 3,
}

/// What the application may be allowed to use (Rpermission_request).
alias RPermission = int;
enum : RPermission
{
    R_PERMISSION_CAMERA = 0x0C00,
    /// Notifications of the system (Rnotification_show).
    R_PERMISSION_NOTIFICATIONS = 0x0C01,
    /// Reading the whole photo library. Rphoto_pick needs none: the system's picker gives only what the user chose.
    R_PERMISSION_PHOTOS = 0x0C02,
    R_PERMISSION_MICROPHONE = 0x0C03,
    /// The location of the device while the application is in use.
    R_PERMISSION_LOCATION = 0x0C04,
}

/// What the user answered, or would be asked (Rpermission_get_status).
alias RPermissionStatus = int;
enum : RPermissionStatus
{
    /// There is nothing to ask for here: the platform has no such permission,
    /// or Raven cannot ask for it on this platform. Whether the service itself
    /// exists is told by its own function (Rcamera_is_available,
    /// Rnotification_is_supported).
    R_PERMISSION_UNSUPPORTED = 0x0C10,
    /// Not asked yet: Rpermission_request shows the question of the system.
    R_PERMISSION_NOT_ASKED = 0x0C11,
    /// Allowed (also where the system asks nothing: notifications on Windows and Linux).
    R_PERMISSION_GRANTED = 0x0C12,
    /// Allowed in part: some photos only (iOS, Android 14), quiet notifications (iOS provisional), the approximate location only.
    R_PERMISSION_LIMITED = 0x0C13,
    /// Refused, and the system may ask again (Android, after a first refusal).
    R_PERMISSION_DENIED = 0x0C14,
    /// Refused for good, or not the user's to give (parental controls, a
    /// profile of the company): the system shows no question any more, only
    /// its Settings can change it (Rpermission_open_settings).
    R_PERMISSION_BLOCKED = 0x0C15,
}

/// How a request of a picker, the camera or a share sheet ended.
alias RDeviceResult = int;
enum : RDeviceResult
{
    /// Done: the files were chosen, the photo taken, the file saved, the sheet shown.
    R_DEVICE_DONE = 0x0C20,
    /// The user closed the screen of the system without choosing.
    R_DEVICE_CANCELLED = 0x0C21,
    /// A permission it needs was refused (Rcamera_take_photo: the camera).
    R_DEVICE_DENIED = 0x0C22,
    /// The platform does not have this service.
    R_DEVICE_UNSUPPORTED = 0x0C23,
    /// Another screen of the system is still open: one at a time.
    R_DEVICE_BUSY = 0x0C24,
    /// The system reported an error (also reported as an R_ERROR_PLATFORM warning).
    R_DEVICE_FAILED = 0x0C25,
}

/// A short vibration that answers a touch (Rhaptic_play).
alias RHaptic = int;
enum : RHaptic
{
    /// Impacts: something touched, snapped, landed.
    R_HAPTIC_LIGHT = 0x0C30,
    R_HAPTIC_MEDIUM = 0x0C31,
    R_HAPTIC_HEAVY = 0x0C32,
    /// The selection moved (a picker wheel, a switch, a segmented control).
    R_HAPTIC_SELECTION = 0x0C33,
    /// The outcome of an action.
    R_HAPTIC_SUCCESS = 0x0C34,
    R_HAPTIC_WARNING = 0x0C35,
    R_HAPTIC_ERROR = 0x0C36,
}

/// Which request an answer given after a restart was for (Rdevice_set_restored_callback).
alias RDeviceRequest = int;
enum : RDeviceRequest
{
    /// Rfile_open_async.
    R_DEVICE_REQUEST_OPEN_FILES = 0x0C50,
    /// Rfile_save_async, Rfile_export_async.
    R_DEVICE_REQUEST_SAVE_FILE = 0x0C51,
    /// Rfile_select_folder_async.
    R_DEVICE_REQUEST_SELECT_FOLDER = 0x0C52,
    /// Rcamera_take_photo.
    R_DEVICE_REQUEST_TAKE_PHOTO = 0x0C53,
    /// Rphoto_pick.
    R_DEVICE_REQUEST_PICK_PHOTOS = 0x0C54,
}

/// How a spring moves. Animations in Raven are springs, as on iOS: a value is
/// pulled toward its target and may run past it before settling, which is what
/// makes a control feel alive rather than mechanical.
alias RMotion = int;
enum : RMotion
{
    /// Fast, no bounce: hover, highlights.
    R_MOTION_SNAPPY = 0x0320,
    /// Slower, no bounce: scrolling, fades, sizes.
    R_MOTION_SMOOTH = 0x0321,
    /// Runs a little past the target and comes back: switches, popups, pressed buttons.
    R_MOTION_BOUNCY = 0x0322,
    /// Swings several times around the target: things that fly in or get dropped.
    R_MOTION_WOBBLY = 0x0323,
}

/// The effects that come with Raven (Reffect_get).
alias REffect = int;
enum : REffect
{
    /// Soft lights that drift slowly: color, color2; params: speed, scale, intensity, -. Animated.
    R_EFFECT_AURORA = 0x0B40,
    /// A band of light that sweeps across (loading placeholders): color = base, color2 = light; params: speed, width, angle, -. Animated.
    R_EFFECT_SHIMMER = 0x0B41,
    /// A glowing edge whose colors run around the shape: color, color2; params: speed, width, glow, -. Animated.
    R_EFFECT_NEON = 0x0B42,
    /// Rings that ripple what is behind, like water (reads the backdrop): color = tint; params: speed, strength, density, center x (0..1). Animated.
    R_EFFECT_RIPPLE = 0x0B43,
    /// Bands of color that flow into each other: color, color2; params: speed, scale, contrast, -. Animated.
    R_EFFECT_PLASMA = 0x0B44,
    /// A gradient with the fine grain of film: color (top left) to color2 (bottom right); params: grain, angle, -, -. Animated grain.
    R_EFFECT_GRAIN = 0x0B45,
    /// A soft light that follows a point: color = light, color2 = background; params: x, y (0..1), radius (0..1), -.
    R_EFFECT_SPOTLIGHT = 0x0B46,
    /// Four colors blended across the surface, slowly moving: color, color2 and their mix; params: speed, -, -, -. Animated.
    R_EFFECT_MESH = 0x0B47,
}

/// Flags of Rshader_create.
alias RShaderFlags = int;
enum : RShaderFlags
{
    /// The effect reads what is drawn behind it (raven_backdrop, raven_backdrop_blur).
    R_SHADER_BACKDROP = 1,
    /// The effect changes with time: the window keeps drawing frames while it is shown.
    R_SHADER_ANIMATED = 2,
}

/// The kind of value an attribute takes.
alias RXmlValueType = int;
enum : RXmlValueType
{
    R_XML_TEXT = 0x03C0,
    /// "true" or "false".
    R_XML_BOOL = 0x03C1,
    R_XML_NUMBER = 0x03C2,
    /// One of the words of `choices`.
    R_XML_CHOICE = 0x03C3,
    /// "#RGB", "#RRGGBB", "#RRGGBBAA", or a name: white, black, red, transparent...
    R_XML_COLOR = 0x03C4,
    /// The name of an action (Raction_bind).
    R_XML_ACTION = 0x03C5,
    /// The path of a file.
    R_XML_FILE = 0x03C6,
    /// Several numbers separated by commas: "8,4", "0,0,1,1".
    R_XML_NUMBERS = 0x03C7,
    /// Texts separated by '|': "One|Two|Three".
    R_XML_LIST = 0x03C8,
}

/// How the hours of a time are shown.
alias RClock = int;
enum : RClock
{
    /// As the locale does (Rlocale_uses_12_hour_clock).
    R_CLOCK_AUTO = 0x0C30,
    /// 1 to 12, with AM and PM.
    R_CLOCK_12_HOUR = 0x0C31,
    /// 0 to 23.
    R_CLOCK_24_HOUR = 0x0C32,
}

alias RColorFilter = int;
enum : RColorFilter
{
    R_COLOR_FILTER_NONE = 0x0740,
    /// Corrections: the colors that cannot be told apart are moved to colors that can.
    R_COLOR_FILTER_PROTANOPIA = 0x0741,
    R_COLOR_FILTER_DEUTERANOPIA = 0x0742,
    R_COLOR_FILTER_TRITANOPIA = 0x0743,
    R_COLOR_FILTER_GRAYSCALE = 0x0744,
    R_COLOR_FILTER_INVERT = 0x0745,
    /// Simulations, to see an interface as the color blind see it.
    R_COLOR_FILTER_SIMULATE_PROTANOPIA = 0x0746,
    R_COLOR_FILTER_SIMULATE_DEUTERANOPIA = 0x0747,
    R_COLOR_FILTER_SIMULATE_TRITANOPIA = 0x0748,
    R_COLOR_FILTER_SIMULATE_ACHROMATOPSIA = 0x0749,
}

alias RAccessibleRole = int;
enum : RAccessibleRole
{
    /// The role of the type of the widget (the default).
    R_ROLE_AUTO = 0,
    /// Not exposed: its children are seen as the children of its parent.
    R_ROLE_NONE = 0x0760,
    R_ROLE_WINDOW = 0x0761,
    R_ROLE_GROUP = 0x0762,
    R_ROLE_TEXT = 0x0763,
    R_ROLE_HEADING = 0x0764,
    R_ROLE_LINK = 0x0765,
    R_ROLE_BUTTON = 0x0766,
    R_ROLE_TOGGLE_BUTTON = 0x0767,
    R_ROLE_CHECKBOX = 0x0768,
    R_ROLE_RADIO_BUTTON = 0x0769,
    R_ROLE_SLIDER = 0x076A,
    R_ROLE_PROGRESS_BAR = 0x076B,
    R_ROLE_SPIN_BUTTON = 0x076C,
    R_ROLE_TEXT_FIELD = 0x076D,
    R_ROLE_DOCUMENT = 0x076E,
    R_ROLE_COMBO_BOX = 0x076F,
    R_ROLE_LIST = 0x0770,
    R_ROLE_LIST_ITEM = 0x0771,
    R_ROLE_TREE = 0x0772,
    R_ROLE_TREE_ITEM = 0x0773,
    R_ROLE_TABLE = 0x0774,
    R_ROLE_MENU_BAR = 0x0775,
    R_ROLE_MENU = 0x0776,
    R_ROLE_MENU_ITEM = 0x0777,
    R_ROLE_TAB_LIST = 0x0778,
    R_ROLE_TAB = 0x0779,
    R_ROLE_TAB_PANEL = 0x077A,
    R_ROLE_TOOLBAR = 0x077B,
    R_ROLE_STATUS_BAR = 0x077C,
    R_ROLE_DIALOG = 0x077D,
    R_ROLE_ALERT = 0x077E,
    R_ROLE_IMAGE = 0x077F,
    R_ROLE_CANVAS = 0x0780,
    R_ROLE_SEPARATOR = 0x0781,
    R_ROLE_SCROLL_BAR = 0x0782,
    R_ROLE_PANE = 0x0783,
}

/// What a request of a service of the device asks the application for (RHostServiceRequest).
alias RHostService = int;
enum : RHostService
{
    /// Files to read (Rfile_open_async): `filters`, `flags` (R_FILE_DIALOG_MULTIPLE).
    R_HOST_SERVICE_OPEN_FILES = 0x0C40,
    /// Save `data` / `size`, or the file `path` when data is NULL, as `file_name` (Rfile_save_async, Rfile_export_async).
    R_HOST_SERVICE_SAVE_FILE = 0x0C41,
    /// A folder (Rfile_select_folder_async).
    R_HOST_SERVICE_SELECT_FOLDER = 0x0C42,
    /// A photo from the camera (Rcamera_take_photo); camera permission already asked.
    R_HOST_SERVICE_TAKE_PHOTO = 0x0C43,
    /// Up to `max_count` photos (0: no limit) from the library (Rphoto_pick).
    R_HOST_SERVICE_PICK_PHOTOS = 0x0C44,
    /// The share sheet: `text` and / or the file `path` (`mime_type`), pointing at `anchor_*` (Rshare_show).
    R_HOST_SERVICE_SHARE = 0x0C45,
}

alias RGoldenStatus = int;
enum : RGoldenStatus
{
    /// The capture matches the golden.
    R_GOLDEN_MATCH = 0x0BA0,
    /// RAVEN_UPDATE_GOLDENS=1: the capture was written as the golden.
    R_GOLDEN_UPDATED = 0x0BA1,
    /// Too many pixels differ: NAME.actual.png and NAME.diff.png were written.
    R_GOLDEN_MISMATCH = 0x0BA2,
    /// The capture and the golden do not have the same size: NAME.actual.png was written.
    R_GOLDEN_SIZE_MISMATCH = 0x0BA3,
    /// There is no golden yet: NAME.actual.png was written (run with RAVEN_UPDATE_GOLDENS=1 to keep it).
    R_GOLDEN_MISSING = 0x0BA4,
    /// The window could not be captured, or a file could not be read or written.
    R_GOLDEN_FAILED = 0x0BA5,
}

/// Registers a function called once per frame, before the layout.
/// The body of your loop does the same job; the callback is also called
/// while the OS keeps the thread in a loop of its own (on Windows, while
/// the user moves or resizes a window), when your loop is not running.
alias RFrameCallback = extern (C) void function(double delta_seconds, void* user_data);
/// Registers a function called when the application changes state
/// (RAppEvent), on the UI thread, while the system waits for it: keep it
/// short. Between R_APP_DID_PAUSE and R_APP_WILL_RESUME Raven lays out but
/// draws nothing, animations stand still and Rwait_frame sleeps until an
/// event, a posted task or a timer: the timers of the application keep
/// running, so stop those that only drive drawing. Set it after Rinit;
/// NULL removes it.
alias RAppEventCallback = extern (C) void function(RAppEvent event, void* user_data);
alias RTaskCallback = extern (C) void function(void* user_data);
alias RParallelRangeCallback = extern (C) void function(uint begin, uint end, void* user_data);
alias RTimerCallback = extern (C) void function(Rid timer, void* user_data);
/// Actions connect widgets to application code by name. A widget carries an
/// action name (set from XML with OnClicked="file.save", or from C with
/// Rwidget_set_action); when its main event fires, the function bound to that
/// name is called. Names are resolved when the event fires, so actions can be
/// bound before or after the widgets are created.
alias RActionCallback = extern (C) void function(Rid sender, const(char)* action, void* user_data);
alias RActionParametersCallback = extern (C) void function(RActionContext* context, void* user_data);
/// Registers a function called whenever an error is raised.
/// The function may be registered before Rinit. It is called on the
/// thread that raised the error: errors of the renderer (and the messages
/// of the Vulkan validation layers) come from the render thread.
alias RErrorCallback = extern (C) void function(RError code, RSeverity severity, const(char)* detail);
/// Registers a function called after Raven recovered from the loss
/// of the GPU device (a driver reset or update, a GPU removed, a long sleep).
///
/// Raven then starts the backend again and remakes what it can by itself:
/// the surfaces of the windows, the fonts, the shaders, the textures made
/// from image files and the small textures (up to 256 x 256). The pixels of
/// the larger textures made from pixels are lost: the textures keep their
/// handle and size but are transparent until Rtexture_update fills them
/// again, which is what this function is for. Textures that wrap objects of
/// the backend (raven_vulkan.h) must be made again, and the Vulkan handles
/// returned by Rvulkan_get_device... have changed.
///
/// Called on the UI thread, during Rdraw_frame / Rwait_frame. Set it after
/// Rinit; NULL removes it.
alias RDeviceResetCallback = extern (C) void function(void* user_data);
/// The on-screen keyboard appeared, changed height or went away: `height` in logical units, 0 when hidden.
alias RKeyboardCallback = extern (C) void function(Rid window, int visible, float height, void* user_data);
/// Called for a drop target (a widget, or a window: `target` is its
/// handle). Return R_TRUE to accept: while the pointer is over the target this
/// shows the "can drop here" cursor and highlights the target; for
/// R_DROP_DROPPED it tells the source that the data was taken.
alias RDropCallback = extern (C) int function(Rid target, const(RDropEvent)* event, void* user_data);
/// The end of a drag out of the window (Rdrag_begin_external):
/// `operation` is what the target did, R_DRAG_OPERATION_NONE when nothing
/// took it. Called once per drag, whatever ended it.
alias RDragFinishedCallback = extern (C) void function(Rid source, RDragOperation operation, void* user_data);
/// Called on Back when no popup or dialog of Raven is open. Return
/// R_TRUE when the application went back, R_FALSE when it had nowhere to
/// go (the system then does its default). NULL removes it.
alias RBackCallback = extern (C) int function(Rid window, void* user_data);
/// Called when the user asks to close the window.
/// Return R_TRUE to let the window close, R_FALSE to keep it open.
alias RWindowCloseCallback = extern (C) int function(Rid window, void* user_data);
/// Called after the window was resized. Sizes are in logical units.
alias RWindowResizeCallback = extern (C) void function(Rid window, int width, int height, void* user_data);
/// Sees every input event of the window (mouse, wheel, keys, text)
/// before any widget, with `target` set to the widget under the pointer.
/// Returning R_TRUE consumes the event: the widgets do not get it. The
/// state read by Rwindow_is_key_down is updated either way.
alias RWindowEventHook = extern (C) int function(Rid window, const(REvent)* event, void* user_data);
/// Return R_TRUE to take the finger: the library then neither clicks nor scrolls with it.
alias RTouchCallback = extern (C) int function(Rid widget, const(RTouchEvent)* event, void* user_data);
/// Return R_TRUE (on R_PEN_DOWN) to take the stroke: the pen does not act as a mouse until it is lifted.
alias RPenCallback = extern (C) int function(Rid widget, const(RPenEvent)* event, void* user_data);
/// Return R_TRUE (on R_GESTURE_BEGIN) to take the gesture: nothing zooms, pans or navigates by itself.
alias RGestureCallback = extern (C) int function(Rid widget, const(RGestureEvent)* event, void* user_data);
/// Called once when the widget is gone: deleted by the application,
/// with its parent or its window, or by Rshutdown. The place to release
/// what belonged to it (a texture, a connection). The handle it receives
/// names nothing any more: it is only there to tell widgets apart.
/// Called on the UI thread, shortly after the deletion.
alias RWidgetDestroyCallback = extern (C) void function(Rid widget, void* user_data);
/// Receives the input events of a widget before the widget itself.
/// Return R_TRUE to consume the event (the widget and its parents will
/// not see it), R_FALSE to let it continue.
alias RWidgetEventCallback = extern (C) int function(Rid widget, const(REvent)* event, void* user_data);
alias RTabChangedCallback = extern (C) void function(Rid tab_view, int index, void* user_data);
/// The user closes a tab (its button, a middle click). Return R_TRUE
/// to delete its page now, R_FALSE to keep it (the application may ask to
/// save, then delete the page itself with Rwidget_destroy).
alias RTabCloseCallback = extern (C) int function(Rid tab_view, int index, Rid content, void* user_data);
alias RExpanderChangedCallback = extern (C) void function(Rid expander, int expanded, void* user_data);
/// Called when the user clicks a link of a Markdown label.
///
/// Without a callback, a link written [Save](action:file.save) fires the
/// action "file.save" (Raction_bind), and http, https and mailto links
/// open in the browser or the mail program of the user (Ropen_url).
alias RLabelLinkCallback = extern (C) void function(Rid label, const(char)* url, void* user_data);
alias RButtonClickedCallback = extern (C) void function(Rid button, void* user_data);
alias RCheckboxChangedCallback = extern (C) void function(Rid checkbox, int checked, void* user_data);
alias RSliderChangedCallback = extern (C) void function(Rid slider, float value, void* user_data);
/// Called when the animation stops after its last play (at the next frame), before the action of the image.
alias RImageFinishedCallback = extern (C) void function(Rid image, void* user_data);
/// Called at the next frame when the animation completes (then the
/// action of the view is fired) and each time it loops.
alias RLottieCallback = extern (C) void function(Rid view, RLottieEvent event, void* user_data);
alias RTextChangedCallback = extern (C) void function(Rid text_input, const(char)* text, void* user_data);
alias RSpinBoxChangedCallback = extern (C) void function(Rid spin_box, double value, void* user_data);
alias RComboBoxChangedCallback = extern (C) void function(Rid combo_box, int index, void* user_data);
/// Called each time the user changes the text of an editable or searchable combo box.
alias RComboBoxTextCallback = extern (C) void function(Rid combo_box, const(char)* text, void* user_data);
/// Virtual mode, for large or computed data: the list stores nothing and
/// asks for the text of the rows it draws. The returned string must stay
/// valid until the next call.
alias RListItemTextCallback = extern (C) const(char)* function(Rid list_view, int index, void* user_data);
/// Colors the text of rows (a level, a verdict): the list asks for the color
/// of each row it draws, stored or virtual. Set r, g, b, a (0..1) and return
/// R_TRUE; R_FALSE (or alpha 0) keeps the color of the theme. The color is
/// kept on a selected or hovered row. NULL removes the callback.
alias RListItemColorCallback = extern (C) int function(Rid list_view, int index, float* r, float* g, float* b, float* a, void* user_data);
alias RListEventCallback = extern (C) void function(Rid list_view, int index, void* user_data);
alias RTreeEventCallback = extern (C) void function(Rid tree_view, Rid item, void* user_data);
/// Right click: `item` is the item under the pointer (selected
/// first), or R_INVALID_ID in the empty space; x, y in the window, for Rmenu_open.
alias RTreeContextCallback = extern (C) void function(Rid tree_view, Rid item, float x, float y, void* user_data);
alias RMenuItemClickedCallback = extern (C) void function(Rid item, void* user_data);
/// Describes section `section`: when the sections are given (Rtile_view_set_sections,
/// `first` is read) and when its header is drawn (`text`, `detail`). UI thread.
alias RTileSectionCallback = extern (C) void function(Rid tile_view, int section, RTileSection* out_, void* user_data);
/// Fills `item` for tile `index`. Called on the UI thread, only for the tiles in view.
alias RTileItemCallback = extern (C) void function(Rid tile_view, int index, RTileItem* item, void* user_data);
/// Selection change (`index`: the current tile, or -1) and activation (double click, Enter).
alias RTileEventCallback = extern (C) void function(Rid tile_view, int index, void* user_data);
/// Right click: the tile under the pointer (selected first), or -1 in the empty space; x, y in the window.
alias RTileContextCallback = extern (C) void function(Rid tile_view, int index, float x, float y, void* user_data);
/// The data of a drag, given by the application (paths of files...)
/// instead of the indices: the dragged tiles are the selected ones
/// (Rtile_view_get_selection). The text returned is copied; NULL keeps
/// the indices.
alias RTileDragDataCallback = extern (C) const(char)* function(Rid tile_view, void* user_data);
/// Virtual mode, for large or computed data: the table stores nothing and
/// asks for the texts of the cells it draws. The returned string must stay
/// valid until the next call.
alias RTableCellTextCallback = extern (C) const(char)* function(Rid table, int row, int column, void* user_data);
/// Colors the text of cells (a verdict, a state): the table asks for the
/// color of each cell it draws, stored or virtual (`row` is the index of the
/// order shown). Set r, g, b, a (0..1) and return R_TRUE; R_FALSE (or alpha 0)
/// keeps the color set with Rtable_set_cell_text_color, else the theme's.
/// The color is kept on a selected or hovered row. NULL removes the callback.
alias RTableCellColorCallback = extern (C) int function(Rid table, int row, int column, float* r, float* g, float* b, float* a, void* user_data);
alias RTableEventCallback = extern (C) void function(Rid table, int row, void* user_data);
/// Called when the user clicks a header; `column` -1: not sorted.
alias RTableSortCallback = extern (C) void function(Rid table, int column, int descending, void* user_data);
/// Called when the user keeps the text typed in a cell (Enter, Tab,
/// a click elsewhere). Return R_TRUE to accept it: a stored table then
/// keeps the text in the cell, unless the callback set the cell itself
/// (Rtable_set_cell, to keep "12.50" for "12.5"). A virtual table stores
/// nothing: the application keeps the text in its data. Return R_FALSE to
/// refuse it: after Enter or Tab the field stays open on the text, so the
/// user can correct it; after a click elsewhere the edit is dropped.
/// Without a callback, a stored table keeps every text.
alias RTableCellEditedCallback = extern (C) int function(Rid table, int row, int column, const(char)* text, void* user_data);
/// Called when a node opens (before its children are asked: they can be added or loaded then) or closes.
alias RTreeTableExpandCallback = extern (C) void function(Rid tree_table, int node, int expanded, void* user_data);
/// Virtual tree: how many children `node` has (0: the top-level nodes).
alias RTreeTableChildCountCallback = extern (C) int function(Rid tree_table, int node, void* user_data);
/// Virtual tree: the child of `parent` at `index` (0 .. count - 1), a positive number naming it.
alias RTreeTableChildCallback = extern (C) int function(Rid tree_table, int parent, int index, void* user_data);
/// Virtual tree: whether `node` has children (or may have: a folder not read yet), to draw its chevron.
alias RTreeTableHasChildrenCallback = extern (C) int function(Rid tree_table, int node, void* user_data);
/// Virtual tree: the text of a cell of `node`. NULL is "".
alias RTreeTableNodeTextCallback = extern (C) const(char)* function(Rid tree_table, int node, int column, void* user_data);
/// Virtual tree: the icon of `node` (a texture, Ricon_get("folder")), or R_INVALID_ID.
alias RTreeTableNodeIconCallback = extern (C) Rid function(Rid tree_table, int node, void* user_data);
/// Called when the user chooses a date. This also fires the action of the widget.
alias RDateChangedCallback = extern (C) void function(Rid date_picker, int year, int month, int day, void* user_data);
/// Called once per range the user chooses (in the calendar or with a
/// preset), not on the first click. The changed callback is called then too,
/// with the first day, and the action of the widget is fired.
alias RDateSelectionCallback = extern (C) void function(Rid date_picker, int start_year, int start_month, int start_day, int end_year, int end_month, int end_day, void* user_data);
/// Called when the user changes the time. This also fires the action of the widget.
alias RTimeChangedCallback = extern (C) void function(Rid time_picker, int hour, int minute, int second, void* user_data);
/// Called by the button of a message, which then hides. This also fires the action of the widget.
alias RToastCallback = extern (C) void function(Rid toast, void* user_data);
/// Called when the user clicks an item. This also fires the action of the widget.
alias RBreadcrumbCallback = extern (C) void function(Rid breadcrumb, int index, void* user_data);
/// Called when the user changes the score. This also fires the action of the widget.
alias RRatingChangedCallback = extern (C) void function(Rid rating, float value, void* user_data);
/// Called when the user goes to another page. This also fires the action of the widget.
alias RPageChangedCallback = extern (C) void function(Rid pagination, int page, void* user_data);
/// Called when the user moves, zooms or fits the view (Rplot_get_axis_range tells where it is).
alias RPlotViewCallback = extern (C) void function(Rid plot, void* user_data);
/// Called while the user drags a drag line. This also fires the action of the widget.
alias RPlotDragLineCallback = extern (C) void function(Rid plot, int line, double value, void* user_data);
/// Called when the user hides or shows a series from the legend.
alias RPlotSeriesCallback = extern (C) void function(Rid plot, int series, int visible, void* user_data);
/// Called when the user clicks a slice; `selected` tells whether it is now the selected one.
alias RChartSliceCallback = extern (C) void function(Rid chart, int slice, int selected, void* user_data);
/// Called when the user clicks a cell of a heatmap.
alias RChartCellCallback = extern (C) void function(Rid chart, int row, int column, float value, void* user_data);
/// Called when the current page changes as the user scrolls. This also fires the action of the widget.
alias RPdfPageChangedCallback = extern (C) void function(Rid view, int page, void* user_data);
/// Called when the user goes to another page (a swipe, the keys, a
/// dot, an arrow) and when the autoplay does. This also fires the action
/// of the widget.
alias RCarouselPageChangedCallback = extern (C) void function(Rid carousel, int page, void* user_data);
/// Asks the application for a tile (z, x, y), or tells it that a tile asked for is no longer wanted.
alias RMapTileCallback = extern (C) void function(Rid map, int z, int x, int y, void* user_data);
/// Called when the user clicks a marker.
alias RMapMarkerCallback = extern (C) void function(Rid map, int marker, void* user_data);
/// Called when the user moves or zooms the map (during a drag, at the
/// end of an animated zoom), with its new center and zoom. This also fires
/// the action of the widget.
alias RMapViewCallback = extern (C) void function(Rid map, double latitude, double longitude, double zoom, void* user_data);
/// Receives the result of a script: `result` is its value written
/// as JSON ("42", "\"text\"", "{\"a\":1}", "null"), or NULL when the
/// script failed, `error` then telling why.
alias RSystemWebViewResultCallback = extern (C) void function(Rid view, const(char)* result, const(char)* error, void* user_data);
/// Receives what the page sends with `window.raven.postMessage(value)`.
alias RSystemWebViewMessageCallback = extern (C) void function(Rid view, const(char)* message, void* user_data);
alias RSystemWebViewEventCallback = extern (C) void function(Rid view, RSystemWebViewEvent event, void* user_data);
alias RMediaEventCallback = extern (C) void function(Rid player, RMediaEvent event, void* user_data);
alias RVideoViewFullscreenCallback = extern (C) void function(Rid view, int fullscreen, void* user_data);
/// Called when the user zoomed (to zoom other editors the same, or to keep it for the next time).
alias RTextEditorZoomCallback = extern (C) void function(Rid editor, float zoom, void* user_data);
/// Called each time the editor gathers its proposals, with the
/// start of the word being typed: add your own with
/// Rtext_editor_add_completion (the fields of a structure, the answers of
/// a language server...). They are listed before the others.
alias RCompletionCallback = extern (C) void function(Rid editor, const(char)* prefix, void* user_data);
/// Called while the pointer moves over the text where no marker
/// is, with the position under it: the text returned (NULL or "" for
/// none) is shown as the tooltip, as a marker's message is (what a name
/// stands for, the value of a variable). The text must stay valid until
/// the next call.
alias RTextEditorHoverCallback = extern (C) const(char)* function(Rid editor, int line, int column, void* user_data);
/// Called after each change made by the user (typing, pasting,
/// undoing...) or by Rtext_editor_insert_text. The action of the widget
/// (OnChanged in XML) fires at the same time.
alias RTextEditorChangedCallback = extern (C) void function(Rid editor, void* user_data);
/// Called after each change of the document (typing, pasting, undoing, formatting, the set functions). The action of the widget (OnChanged) fires too.
alias RRichTextChangedCallback = extern (C) void function(Rid editor, void* user_data);
/// Called when a link is followed: Ctrl+click (Cmd+click), or a
/// click when the editor is read-only. Without a callback, a link
/// written action:name fires the action "name" and http, https and mailto
/// links open in the browser (Ropen_url).
alias RRichTextLinkCallback = extern (C) void function(Rid editor, const(char)* url, void* user_data);
/// Called when the tray icon is clicked (Rtray_set_clicked_callback).
alias RTrayClickedCallback = extern (C) void function(Rid tray, RMouseButton button, void* user_data);
/// Called when the user closes a panel, before it is deleted.
/// Return R_FALSE to keep the panel.
alias RDockCloseCallback = extern (C) int function(Rid area, Rid panel, void* user_data);
/// Called when a panel leaves for a window of its own, once the
/// window and its floating area are made, before the panel goes there and
/// before anything is drawn.
/// area          The area the panel belongs to (its home).
/// panel         The panel that leaves.
/// window        The new window.
/// floating_area The dock area of the new window.
/// Returns: The content of the window: a widget that holds floating_area
/// (a VBox with a header bar above it, for a window made with
/// R_WINDOW_CUSTOM_HEADER), or R_INVALID_ID for floating_area itself.
alias RDockFloatWindowCallback = extern (C) Rid function(Rid area, Rid panel, Rid window, Rid floating_area, void* user_data);
/// Called after the user moved, resized, showed or closed a panel.
alias RDockChangedCallback = extern (C) void function(Rid area, void* user_data);
/// Called when the user unfolds or folds the island. The action of the widget (OnChanged) fires too.
alias RIslandChangedCallback = extern (C) void function(Rid island, int expanded, void* user_data);
/// Called each time the user changes the color: while dragging,
/// and when a code or a number is entered. The action of the widget
/// (OnChanged in XML) fires too.
alias RColorChangedCallback = extern (C) void function(Rid picker, float r, float g, float b, float a, void* user_data);
/// The playhead moved: scrubbed by the user, or running by itself.
alias RTimelineTimeCallback = extern (C) void function(Rid timeline, double seconds, void* user_data);
/// Something happened to an item; which thing depends on the function the callback was given to.
alias RTimelineItemCallback = extern (C) void function(Rid timeline, int item, void* user_data);
/// Asked when the user is about to link two pins that may be
/// linked: return R_FALSE to refuse (a loop, a rule of the application).
alias RNodeGraphConnectCallback = extern (C) int function(Rid graph, int output_pin, int input_pin, void* user_data);
/// Something happened to a link or to a node; which thing depends on the function the callback was given to.
alias RNodeGraphItemCallback = extern (C) void function(Rid graph, int item, void* user_data);
/// Right click: `node` is the node under the pointer (selected first),
/// or 0 on the empty canvas; x, y are in the widget (Rnode_graph_to_canvas).
/// Without this callback the right button does nothing.
alias RNodeGraphContextCallback = extern (C) void function(Rid graph, int node, float x, float y, void* user_data);
/// Something happened at a point of the canvas: `item` depends on the
/// function the callback was given to; x, y are in canvas units (as node positions).
alias RNodeGraphPointCallback = extern (C) void function(Rid graph, int item, float x, float y, void* user_data);
/// A block changed (0: several, or one was deleted), or a script was clicked (its top block).
alias RBlockEditorCallback = extern (C) void function(Rid editor, int block, void* user_data);
/// Right click: on a block (0 on the canvas), at x, y in the widget.
alias RBlockEditorContextCallback = extern (C) void function(Rid editor, int block, float x, float y, void* user_data);
/// A line, or its number in the gutter, was clicked. `side` is the side
/// of the line clicked (in unified mode: the left side for a removed line
/// and for the left column of numbers, else the right side), `line` its
/// number on that side, from 1.
alias RDiffViewLineCallback = extern (C) void function(Rid diff_view, RDiffSide side, int line, int in_gutter, void* user_data);
/// Called when a dialog closes. `result` is the value given to Rdialog_close, 0 when dismissed.
alias RDialogClosedCallback = extern (C) void function(Rid content, int result, void* user_data);
/// Called when the user chooses: a double click or Enter on a file,
/// the Open / Save button. `path` is the first chosen path; with several
/// files, read them with Rfile_browser_get_selection. The action of the
/// widget (OnActivated in XML) fires at the same time.
alias RFileBrowserCallback = extern (C) void function(Rid browser, const(char)* path, void* user_data);
alias RNotificationFallback = extern (C) void function(const(char)* title, const(char)* body_, RNotificationUrgency urgency, void* user_data);
alias RNotificationClickedCallback = extern (C) void function(void* user_data);
/// Called on the UI thread when the user clicks a notification or
/// one of its buttons, or dismisses it. `tag` names the notification,
/// `action` is the id of the button for R_NOTIFICATION_ACTION_INVOKED, else NULL.
/// NULL: none.
alias RNotificationCallback = extern (C) void function(const(char)* tag, RNotificationEvent event, const(char)* action, void* user_data);
/// The answer to Rpermission_request.
alias RPermissionCallback = extern (C) void function(RPermission permission, RPermissionStatus status, void* user_data);
/// The end of a request of a picker, the camera, a save or a share
/// sheet. `files` (count of them) are what it gave: none unless `result` is
/// R_DEVICE_DONE. Called on the UI thread, once.
alias RDeviceCallback = extern (C) void function(RDeviceResult result, const(RPickedFile)* files, int count, void* user_data);
/// The answer to a request made before the application was started
/// again (Rdevice_set_restored_callback): `request` tells which kind it was,
/// the rest is what its RDeviceCallback would have been given.
alias RDeviceRestoredCallback = extern (C) void function(RDeviceRequest request, RDeviceResult result, const(RPickedFile)* files, int count, void* user_data);
/// Called on the render thread each time the window is rendered.
/// State you bind (pipeline, descriptor sets, viewport, scissor) does not
/// need to be restored. NULL removes the callback.
alias RViewportDrawCallback = extern (C) void function(const(RViewportDrawInfo)* info, void* user_data);
/// Called on the UI thread when the pixel size changes: resize your render target here.
alias RViewportResizeCallback = extern (C) void function(Rid viewport, int width, int height, void* user_data);
alias RPaintCallback = extern (C) void function(Rid widget, RPainter* painter, float width, float height, void* user_data);
alias RMeasureCallback = extern (C) void function(Rid widget, float* width, float* height, void* user_data);
/// Called each time a file was loaded again.
/// path The file given when the interface was created.
/// ok   R_FALSE when the file could not be used (the interface is unchanged).
///
/// Widgets that had to be built again have new handles: this is the
/// place to look them up again (Rwidget_find).
alias RXmlReloadCallback = extern (C) void function(const(char)* path, int ok, void* user_data);
/// Tags made by code. A library or an application that builds a widget of
/// its own (a R_WIDGET_CUSTOM with its callbacks, or an assembly of
/// widgets) can give it a tag: documents then write <MyWidget .../> as
/// they write <Button/>.
///
/// `create` makes the widget and returns it. `set_attribute` (may be
/// NULL) receives the attributes of the element before Raven looks at
/// them: it returns R_TRUE for those it understands, R_FALSE to leave
/// them to the widget (Name, Width, Slot..., and what its type knows).
/// Rwidget_set_attribute goes through it too.
alias RXmlTagCreateCallback = extern (C) Rid function(const(char)* tag, void* user_data);
alias RXmlTagAttributeCallback = extern (C) int function(Rid widget, const(char)* name, const(char)* value, void* user_data);
/// Where app.log writes: the standard output when NULL.
alias RScriptLogCallback = extern (C) void function(const(char)* message, void* user_data);
/// Receives the diagnostics of the scripts instead of the error
/// callback. `text` is the whole message, as the command line shows it;
/// `code` is its code ("RS102"); `line` and `column` start at 1 (0 when
/// the diagnostic has no place). NULL gives them back to the error callback.
alias RScriptDiagnosticCallback = extern (C) void function(RSeverity severity, const(char)* code, const(char)* file, int line, int column, const(char)* text, void* user_data);
alias RLocaleChangedCallback = extern (C) void function(const(char)* language, void* user_data);
alias RAccessiblePressCallback = extern (C) void function(Rid widget, void* user_data);

/// Optional settings for Rinit_ex. A zero-initialized structure selects the
/// default for every field, so new fields can be added without breaking code.
struct RInitDesc
{
    /// Rendering backend. R_BACKEND_DEFAULT (0) selects WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise.
    RBackend backend = 0;
    /// Application name reported to the graphics driver. May be NULL.
    const(char)* app_name = null;
    /// Worker threads of the job system. 0 = one per spare CPU core, negative = none.
    int worker_threads = 0;
    /// R_TRUE renders on the UI thread instead of a dedicated render thread.
    int disable_render_thread = 0;
    /// R_TRUE presents without waiting for the vertical blank.
    int disable_vsync = 0;
    /// R_TRUE enables the backend debug layer (Vulkan validation) when installed.
    int enable_validation = 0;
    /// R_TRUE opens no OS window (null platform). Combine with R_BACKEND_NULL for tests.
    int headless = 0;
    /// Global UI scale multiplier applied on top of the monitor scale. 0 = 1.0.
    float ui_scale = 0;
}

/// Memory functions of the application, to replace the allocator of Raven. See Rset_allocator.
struct RAllocator
{
    void* alloc = null;
    void* realloc = null;
    void* free = null;
    void* user_data = null;
}

/// What the library holds. See Rmemory_get_stats.
struct RMemoryStats
{
    /// Bytes in the blocks currently allocated. 0 with the allocator of the application.
    size_t used_bytes = 0;
    /// Highest value of used_bytes since the start.
    size_t peak_bytes = 0;
    /// Bytes taken from the OS: used_bytes, plus what is free in the heap.
    size_t reserved_bytes = 0;
    /// Blocks currently allocated. 0 after Rshutdown: anything else is a leak of the library.
    size_t allocation_count = 0;
    /// Allocations made since the start.
    ulong total_allocations = 0;
}

/// Timings and counters of the last frame produced for a window.
struct RFrameStats
{
    double layout_ms = 0;
    double paint_ms = 0;
    double render_ms = 0;
    uint widget_count = 0;
    uint instance_count = 0;
    uint draw_call_count = 0;
    /// Glass: times the frame was copied and blurred to be seen through (0 without glass).
    uint backdrop_count = 0;
    uint paint_job_count = 0;
    ulong frame_index = 0;
}

/// One format of something given to the other applications: put on
/// the clipboard (Rclipboard_set_data) or dragged out of a window
/// (Rdrag_begin_external). The program that receives it takes the format
/// it prefers.
///
/// `mime` names the format. Raven gives these their native names on each
/// system (and converts them), so that every program understands them:
///
///   text/plain      UTF-8 text
///   text/html       HTML (UTF-8)
///   image/png       a PNG file (Rimage_encode_png); on Windows it is also
///                   given as a bitmap (CF_DIBV5), on macOS also as TIFF
///   text/uri-list   files, as file:// URLs, one per line: the file
///                   manager copies or moves them, the other programs
///                   open them
///   text/rtf, image/jpeg, image/tiff, image/gif, application/pdf,
///   application/json, text/csv, image/svg+xml
///
/// Any other name is a format of the application ("application/x-myapp-node"):
/// passed as it is, and read back by the programs that know it (other
/// instances of the application).
struct RDataItem
{
    /// The format: a MIME type.
    const(char)* mime = null;
    /// The bytes (copied by the function they are given to). Text is not followed by a '\0'.
    const(void)* data = null;
    size_t size = 0;
}

/// Distances from the edges of a window, in logical units.
struct RInsets
{
    float top = 0;
    float right = 0;
    float bottom = 0;
    float left = 0;
}

/// What the platform needs to know of the focused text input to set up the on-screen keyboard.
struct RTextInputInfo
{
    RTextInputType type = 0;
    RReturnKey return_key = 0;
    /// R_TRUE: the text is hidden (no suggestions, no autocorrection, no learning).
    int password = 0;
    int read_only = 0;
    /// Most characters accepted; 0 for no limit.
    int max_length = 0;
}

/// Native handles of a window or of a native viewport.
///   Win32 : display = HINSTANCE, window = HWND
///   X11   : display = Display*,  window = Window (XID), visual = VisualID
///   Wayland: display = wl_display*, window = wl_surface* (Linux and BSD choose
///           Wayland or X11 when Rinit runs: check `system`)
///   Cocoa : display = NSWindow*, window = CAMetalLayer* for Vulkan presentation
///   Emscripten: window = opaque browser surface token (no OS window handle)
///   Android: window = ANativeWindow*
///   UIKit : display = UIWindow*, window = CAMetalLayer* for Vulkan presentation (iOS, iPadOS)
struct RNativeWindow
{
    RWindowSystem system = 0;
    void* display = null;
    size_t window = 0;
    size_t visual = 0;
    /// R_TRUE when the window was created with R_WINDOW_TRANSPARENT and the
    /// window system gave it an alpha channel: what is presented in it must
    /// carry alpha (premultiplied), which a rendering backend asks for when
    /// it creates its surface.
    int transparent = 0;
}

/// Input event delivered to a widget. Mouse and key events bubble from the
/// target widget to its parents until one of them handles the event.
struct REvent
{
    REventType type = 0;
    Rid window = 0;
    /// Widget the event was first sent to.
    Rid target = 0;
    /// Cursor position in the window, in logical units.
    float x = 0;
    /// Cursor position in the window, in logical units.
    float y = 0;
    /// Cursor position relative to the widget receiving the event.
    float local_x = 0;
    /// Cursor position relative to the widget receiving the event.
    float local_y = 0;
    /// Mouse movement since the previous event (R_EVENT_MOUSE_MOVE).
    float delta_x = 0;
    /// Mouse movement since the previous event (R_EVENT_MOUSE_MOVE).
    float delta_y = 0;
    /// Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL).
    float wheel_x = 0;
    /// Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL).
    float wheel_y = 0;
    RMouseButton button = 0;
    /// 1 = single click, 2 = double click, ... (R_EVENT_MOUSE_DOWN).
    int clicks = 0;
    RKey key = 0;
    /// Bitmask of RModifier.
    uint modifiers = 0;
    /// R_TRUE when the key event comes from auto-repeat.
    int repeat = 0;
    uint codepoint = 0;
    /// R_EVENT_MOUSE_WHEEL: R_TRUE when the wheel comes from a trackpad (or a
    /// mouse that scrolls smoothly). wheel_x, wheel_y are then small fractions of
    /// a line, a line being 48 logical units the fingers moved: what follows the
    /// fingers moves 48 units per line, and a canvas pans rather than zooms.
    int wheel_precise = 0;
}

/// What a drop target receives. The files and the text are only known when
/// the drop happens (R_DROP_DROPPED), and are valid during the callback.
struct RDropEvent
{
    RDropPhase phase = 0;
    Rid window = 0;
    /// Pointer position in the window, and relative to the target widget.
    float x = 0;
    /// Pointer position in the window, and relative to the target widget.
    float y = 0;
    float local_x = 0;
    float local_y = 0;
    /// Dropped files and folders, as UTF-8 paths.
    const(char*)* paths = null;
    int path_count = 0;
    /// Dropped text when it is not files, or NULL. For a drag inside the application: its data.
    const(char)* text = null;
    /// Drag inside the application (Rdrag_begin): its type, else NULL. Set in every phase.
    const(char)* drag_type = null;
    /// Widget the drag started from, or R_INVALID_ID.
    Rid drag_source = 0;
}

/// How the library treats fingers and pens (Rtouch_set_settings, Rwindow_set_touch_settings).
struct RTouchSettings
{
    /// R_TRUE (default): one finger drives the widgets as the mouse does: a tap clicks, a drag drags.
    int mouse_emulation = 0;
    /// How far a finger moves (logical units) before a press becomes a drag or a scroll. Default 8.
    float slop = 0;
    /// Seconds a finger rests before the press is a right click (the context menu); 0 turns it off. Default 0.5.
    float long_press = 0;
    /// R_TRUE (default): flicked content keeps going and slows down.
    int inertia = 0;
    /// How fast it slows down, in logical units per second per second. Default 2400.
    float deceleration = 0;
    /// R_TRUE (default): two fingers pinch to zoom and pan.
    int gestures = 0;
    /// R_TRUE (default): the pen drives the widgets as the mouse does (its barrel button: the right button).
    int pen_mouse_emulation = 0;
    /// The pressure given to the application is the one of the pen to this power: 1 (default) as it is, below 1 softer, above 1 harder.
    float pressure_curve = 0;
    /// Pressure (0..1, after the curve) the tip needs before it presses. Default 0.
    float pressure_threshold = 0;
    /// R_TRUE (default): fingers are ignored while a pen is near the screen, and half a second after (the palm resting on it).
    int palm_rejection = 0;
    /// R_TRUE (default): the pinch and the rotation of a trackpad zoom what zooms, as two fingers on the screen do.
    int trackpad_gestures = 0;
    /// R_TRUE (default): three or more fingers swiped across a trackpad go back or forward (the side buttons of a mouse).
    int swipe_navigation = 0;
    /// How far (logical units) the fingers of a swipe go across before it navigates. Default 120.
    float swipe_distance = 0;
    /// Smallest height (logical units) of what a finger presses: buttons,
    /// fields, combo boxes, tabs and bars are at least this high, rows of
    /// lists, trees, tables and menus too, and so are check boxes, switches
    /// and sliders, whose box and handle grow to half of it. Whatever the
    /// theme or a widget asks for, 0 leaves the sizes as they are.
    /// Default 44 on iOS (Apple: 44 points), 48 on Android (Material: 48 dp),
    /// 0 elsewhere.
    float min_touch_size = 0;
}

struct RTouchEvent
{
    RTouchPhase phase = 0;
    Rid window = 0;
    /// Widget the finger came down on.
    Rid target = 0;
    /// Number of the finger, the same from its down to its up.
    int id = 0;
    /// Position in the window, and relative to the widget receiving the event.
    float x = 0;
    /// Position in the window, and relative to the widget receiving the event.
    float y = 0;
    float local_x = 0;
    float local_y = 0;
    /// 0..1; 1 when the screen does not tell.
    float pressure = 0;
    /// Size of the contact, 0 when the screen does not tell.
    float width = 0;
    /// Size of the contact, 0 when the screen does not tell.
    float height = 0;
    /// Fingers on the window, this one included (0 after the last up).
    int count = 0;
    /// Bitmask of RModifier.
    uint modifiers = 0;
}

struct RPenEvent
{
    RPenPhase phase = 0;
    Rid window = 0;
    /// Widget under the pen; during a stroke, the one it started on.
    Rid target = 0;
    float x = 0;
    float y = 0;
    float local_x = 0;
    float local_y = 0;
    /// 0..1, after the pressure curve; 0 while hovering.
    float pressure = 0;
    /// As the pen gives it, 0..1.
    float raw_pressure = 0;
    /// Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown.
    float tilt_x = 0;
    /// Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown.
    float tilt_y = 0;
    /// Rotation around its axis in degrees, 0..360 (when the pen tells).
    float rotation = 0;
    /// R_TRUE when the eraser end touches (or the eraser button is held).
    int eraser = 0;
    /// Bitmask of RPenButton.
    uint buttons = 0;
    uint modifiers = 0;
}

struct RGestureEvent
{
    RGesturePhase phase = 0;
    Rid window = 0;
    /// Widget under the center of the fingers when the gesture began.
    Rid target = 0;
    /// Center of the fingers, in the window and relative to the widget receiving the event.
    float x = 0;
    /// Center of the fingers, in the window and relative to the widget receiving the event.
    float y = 0;
    float local_x = 0;
    float local_y = 0;
    /// Distance between the fingers relative to when the gesture began (2 = twice as far apart).
    float scale = 0;
    /// The same since the previous event: what a zoom multiplies by.
    float scale_delta = 0;
    /// Movement of the center since the previous event.
    float pan_x = 0;
    /// Movement of the center since the previous event.
    float pan_y = 0;
    /// Turn of the fingers since the gesture began, in degrees, clockwise.
    float rotation = 0;
    /// R_GESTURE_PINCH or R_GESTURE_SWIPE.
    RGestureKind kind = 0;
    /// R_GESTURE_DEVICE_TOUCHSCREEN or R_GESTURE_DEVICE_TRACKPAD.
    RGestureDevice device = 0;
    /// Fingers of the gesture (2 for a pinch, 3 or more for a swipe; 0 when the system does not tell).
    int fingers = 0;
    /// Movement of the center since the gesture began.
    float total_x = 0;
    /// Movement of the center since the gesture began.
    float total_y = 0;
    /// The same turn as `rotation`, since the previous event.
    float rotation_delta = 0;
    /// R_GESTURE_END: R_TRUE when the system took the gesture back (nothing must happen as for an end).
    int cancelled = 0;
}

/// How a PDF document is printed. Every field may be left to zero.
struct RPdfPrintDesc
{
    /// Window the print dialog belongs to (0 or R_INVALID_ID: none).
    Rid window = 0;
    /// Name of the print job, shown in the queue of the printer. NULL: the title of the document or the name of the file.
    const(char)* title = null;
    /// Name of the printer, as the system knows it. NULL: the one chosen in the dialog, else the default printer.
    const(char)* printer = null;
    /// Copies to print (0: one); the dialog may change it.
    int copies = 0;
    /// Bitmask of RPdfPrintFlags.
    uint flags = 0;
    /// Path of a file the job is written to instead of a printer. macOS: a
    /// PDF made by the print system; Windows: what the driver of the printer
    /// makes; elsewhere: the document itself.
    const(char)* output = null;
    /// Password of a document protected by one.
    const(char)* password = null;
}

/// What a tile shows, filled by the application when the tile is drawn.
struct RTileItem
{
    /// Name under the icon (valid until the callback returns).
    const(char)* text = null;
    /// Second line, dimmer, or NULL.
    const(char)* detail = null;
    /// Small text at the top right of the tile, or NULL.
    const(char)* badge = null;
    /// Icon texture (R_INVALID_ID: none), the region of it and its tint (white by default; an SVG in currentColor is also tinted with the color of the name).
    Rid icon = 0;
    float[4] uv = 0;
    float[4] tint = 0;
    float icon_radius = 0;
    /// Color of the name; alpha 0 = the theme.
    float[4] text_color = 0;
    /// Layout="Rows": a third line under the detail, dimmer, or NULL.
    const(char)* note = null;
    /// Color of the detail line; alpha 0 = the theme (dimmer than the name).
    float[4] detail_color = 0;
}

/// A section of a tile view: its first tile, and what its header shows.
struct RTileSection
{
    /// Index of the first tile of the section (read when the sections are given).
    int first = 0;
    /// Title of the header (valid until the callback returns).
    const(char)* text = null;
    /// Dimmer text after the title (a count...), or NULL.
    const(char)* detail = null;
}

/// What the editor knows of a language. Every field but the name may be NULL.
/// Lists of words are separated by spaces.
struct RLanguageDesc
{
    /// "Rust". Compared without case.
    const(char)* name = null;
    /// Extensions of its files, separated by ';': "rs".
    const(char)* extensions = null;
    /// Words of the language itself: if, while, return...
    const(char)* keywords = null;
    /// Names of types and of what is always there: int, String, print...
    const(char)* types = null;
    /// Values with a name: true, false, null...
    const(char)* constants = null;
    /// What starts a comment that ends with its line: two slashes, a hash.
    const(char)* line_comment = null;
    /// What opens and closes a comment that may span lines.
    const(char)* block_comment_start = null;
    const(char)* block_comment_end = null;
    /// Characters that open and close a text on one line: a double quote, a single quote.
    const(char)* string_quotes = null;
    /// Marks of the texts that span lines, separated by spaces: three double
    /// quotes, a backquote. When what closes such a text is not what opens it,
    /// write both around three dots: R"(...)" . Nothing is escaped in those.
    const(char)* multiline_strings = null;
    /// What starts a line for the preprocessor: "#".
    const(char)* directive = null;
    /// What starts an annotation: "@" (@Override), or "#[" up to its closing bracket.
    const(char)* annotation = null;
    /// Bitmask of RLanguageFlags.
    uint flags = 0;
    /// Markup with R_LANGUAGE_EMBEDS: the language of what is between
    /// <script> and </script> (the name of a language: "C", "Rust"...).
    /// NULL: JavaScript, as in HTML.
    const(char)* script_language = null;
}

/// A task of the jump list of Windows (Rtaskbar_set_jump_list).
struct RJumpTask
{
    /// What the list shows.
    const(char)* title = null;
    /// The command line given to the application when it is chosen: it is started again with these arguments.
    const(char)* arguments = null;
    /// The tooltip; NULL: none.
    const(char)* description = null;
}

/// A button of a notification.
struct RNotificationAction
{
    /// Given back to the callback ("reply", "snooze"); not empty, and not "default".
    const(char)* id = null;
    /// Shown to the user ("Reply").
    const(char)* label = null;
}

/// A notification for Rnotification_show_desc. `size` must be
/// sizeof(RNotificationDesc): the fields that later versions of Raven add
/// come after the others, and a smaller size tells Raven they were not
/// given. The other fields may be left to zero.
struct RNotificationDesc
{
    /// sizeof(RNotificationDesc).
    uint size = 0;
    /// Names the notification: shown again with the same tag, it replaces the
    /// one still shown instead of adding another; Rnotification_close takes it
    /// away; the callback is given it. NULL or "": a tag of its own
    /// ("raven.1", "raven.2"...).
    const(char)* tag = null;
    const(char)* title = null;
    const(char)* body_ = null;
    /// 0: R_NOTIFICATION_NORMAL.
    RNotificationUrgency urgency = 0;
    /// An image file shown beside the text (PNG, JPEG, SVG...: what Raven reads), or NULL.
    const(char)* icon = null;
    /// Up to 3 buttons, or NULL.
    const(RNotificationAction)* actions = null;
    int action_count = 0;
    /// The window brought back when the notification is clicked. R_INVALID_ID: the main window (the first one opened).
    Rid window = 0;
}

/// A kind of file in a file dialog.
struct RFileFilter
{
    /// Shown to the user: "Images".
    const(char)* name = null;
    /// Patterns separated by ';': "*.png;*.jpg". "*" matches everything.
    const(char)* patterns = null;
}

/// Every field may be left to zero.
struct RFileDialogDesc
{
    /// Window the dialog belongs to. R_INVALID_ID: none (a window is opened when Raven needs one).
    Rid parent = 0;
    /// NULL: "Open", "Save as"...
    const(char)* title = null;
    /// Folder shown first. NULL: the one of the previous dialog, else the home of the user.
    const(char)* directory = null;
    /// Name proposed to the user (save dialogs).
    const(char)* file_name = null;
    const(RFileFilter)* filters = null;
    int filter_count = 0;
    /// Save dialogs: added to a name typed without extension ("xml").
    const(char)* default_extension = null;
    /// Bitmask of RFileDialogFlags.
    uint flags = 0;
}

/// A file given by a service of the device. Valid during the callback only: copy what you keep.
struct RPickedFile
{
    /// A path Raven and the C library can read (Rfile_read, textures, fonts,
    /// fopen). On iOS and Android a copy in the cache of the application.
    /// NULL for Rfile_save_async on iOS and Android: the file went where the
    /// user chose, which the application cannot write to again.
    const(char)* path = null;
    /// The name the user saw ("IMG_0042.JPG"), to show.
    const(char)* name = null;
    /// The MIME type when the system tells ("image/jpeg"), or NULL.
    const(char)* mime_type = null;
    /// Bytes.
    ulong size = 0;
    /// Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0.
    int width = 0;
    /// Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0.
    int height = 0;
}

/// What a share sheet offers to the other applications (Rshare_show). Every field may be left to zero, but not all of them.
struct RShareDesc
{
    /// Text, or a link ("https://..."). May be NULL.
    const(char)* text = null;
    /// A file to send (a path Raven can read), or NULL.
    const(char)* path = null;
    /// Its MIME type ("image/png"); NULL: guessed from its extension.
    const(char)* mime_type = null;
    /// The title of the sheet, where the system shows one (Android's chooser). May be NULL.
    const(char)* title = null;
    /// The widget the sheet points at on a tablet (the button that shares). 0 or R_INVALID_ID: the middle of the window.
    Rid anchor = 0;
}

/// Passed to the draw callback of a viewport. Sizes are in pixels.
struct RViewportDrawInfo
{
    RBackend backend = 0;
    Rid viewport = 0;
    Rid window = 0;
    /// Area of the viewport in the window framebuffer.
    int x = 0;
    /// Area of the viewport in the window framebuffer.
    int y = 0;
    /// Area of the viewport in the window framebuffer.
    int width = 0;
    /// Area of the viewport in the window framebuffer.
    int height = 0;
    /// Visible part of that area. Already set as the scissor rectangle.
    int clip_x = 0;
    /// Visible part of that area. Already set as the scissor rectangle.
    int clip_y = 0;
    /// Visible part of that area. Already set as the scissor rectangle.
    int clip_width = 0;
    /// Visible part of that area. Already set as the scissor rectangle.
    int clip_height = 0;
    int framebuffer_width = 0;
    int framebuffer_height = 0;
    ulong frame_index = 0;
    /// Vulkan: VkCommandBuffer being recorded, inside the render pass.
    void* command_buffer = null;
    /// Vulkan: VkRenderPass in use (one color attachment, no depth).
    void* render_pass = null;
    /// Vulkan: VkFormat of the color attachment; Metal: MTLPixelFormat.
    uint color_format = 0;
    /// Metal: id<MTLRenderCommandEncoder> of the frame, inside its render pass (do not end it).
    void* metal_encoder = null;
    /// Metal: id<MTLCommandBuffer> the encoder belongs to.
    void* metal_command_buffer = null;
    /// Metal: id<MTLDevice> of the backend, to make pipeline states that match color_format.
    void* metal_device = null;
}

/// State of one animated value. Zero-initialize it and keep it with the widget.
struct RSpring
{
    float value = 0;
    float velocity = 0;
    int started = 0;
}

/// How an effect is drawn. Start from Rshader_look_init.
struct RShaderLook
{
    /// First and second color, 0..1, straight alpha.
    float[4] color = 0;
    float[4] color2 = 0;
    /// Four numbers the effect reads as fx.params (their meaning is the effect's).
    float[4] params = 0;
    /// Radius of the corners, in logical units.
    float radius = 0;
    /// Texture the effect reads with raven_texture(), or R_INVALID_ID.
    Rid texture = 0;
    /// -1: animated when the shader is (R_SHADER_ANIMATED); R_TRUE / R_FALSE forces it.
    int animate = 0;
    /// R_TRUE (the default): the effect knows where the pointer is (fx.pointer, fx.hover, fx.press).
    int pointer = 0;
    /// How much the pointer is over it and how much it is pressed, 0..1, as
    /// the effect reads them (fx.hover, fx.press). -1 (the default): 1 while
    /// the pointer is in the rectangle, and while the left button is down
    /// there; a Border eases them itself. The rectangle is clipped to the
    /// visible painting area; overlaid siblings do not interrupt its hover.
    float hover = 0;
    float press = 0;
}

/// Where and why a text could not be read (Rxml_document_parse).
struct RXmlError
{
    /// Both start at 1.
    int line = 0;
    int column = 0;
    char[160] message = 0;
}

/// One attribute of a tag (Rxml_get_attribute_info). The strings belong to the library.
struct RXmlAttributeInfo
{
    const(char)* name = null;
    RXmlValueType type = 0;
    /// R_XML_CHOICE: the words, separated by '|'. NULL otherwise.
    const(char)* choices = null;
    /// What it belongs to: the tag itself ("Button"), "Widget" for what every widget has, "Slot" for the place in the parent.
    const(char)* group = null;
    /// One line saying what it does.
    const(char)* description = null;
}

/// What the system asks for.
struct RAccessibilitySettings
{
    /// Size of the texts asked by the user (1 = normal).
    float text_scale = 0;
    int high_contrast = 0;
    int reduce_motion = 0;
    /// R_TRUE when a screen reader is running.
    int screen_reader = 0;
}

/// A request of a service of the device, valid during the call only. Fields that do not concern the service are zero.
struct RHostServiceRequest
{
    /// Given back to Rhost_service_complete.
    uint id = 0;
    RHostService service = 0;
    /// The window it is for (R_INVALID_ID: none).
    Rid window = 0;
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    float anchor_x = 0;
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    float anchor_y = 0;
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    float anchor_width = 0;
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    float anchor_height = 0;
    const(char)* title = null;
    const(RFileFilter)* filters = null;
    int filter_count = 0;
    /// Bitmask of RFileDialogFlags.
    uint flags = 0;
    const(char)* file_name = null;
    const(char)* default_extension = null;
    const(void)* data = null;
    size_t size = 0;
    const(char)* path = null;
    int max_count = 0;
    const(char)* text = null;
    const(char)* mime_type = null;
    const(char)* share_title = null;
}

struct RHostPlatformDesc
{
    /// The pointer over `window` should look like `cursor`. May be NULL.
    void* set_cursor = null;
    /// Copies UTF-8 text to the clipboard of the application. NULL: the clipboard stays in the process.
    void* clipboard_set = null;
    /// The clipboard text, valid until the next call, or NULL. NULL: the clipboard stays in the process.
    void* clipboard_get = null;
    /// Raven has work to do (a timer, a posted task, a redraw): produce a frame soon. Thread-safe. May be NULL.
    void* wake = null;
    void* user_data = null;
    /// An RPermissionStatus, without asking. NULL: as on desktops (notifications granted, the rest unsupported).
    void* permission_status = null;
    /// Ask the user (the status is not asked or denied); answer with Rhost_permission_answer.
    void* permission_request = null;
    /// A picker, the camera, a save or a share sheet; answer with Rhost_service_complete. NULL: the file dialogs of Raven, nothing else.
    void* service_request = null;
    /// R_TRUE: there is a camera (Rcamera_is_available) for R_HOST_SERVICE_TAKE_PHOTO.
    int has_camera = 0;
    /// Ropen_url. Returns R_FALSE when it could not. NULL: as on desktops (`open`, `xdg-open`...).
    void* open_url = null;
    /// Rhaptic_play: an RHaptic. Returns R_TRUE when played.
    void* haptic = null;
    /// Downloads an http(s) URL (images from a URL): returns its content in a
    /// buffer from Rmemory_alloc and its size, or NULL. Called on worker
    /// threads, several at a time, and may block. NULL: as on desktops.
    void* download = null;
}

/// How Rtest_expect_golden compares. NULL options: a tolerance of 2 per channel and no different pixel.
struct RGoldenOptions
{
    /// Largest difference on one channel (0..255) for which two pixels are still the same.
    int channel_tolerance = 0;
    /// Share of the pixels (0..1) that may differ while the images still match.
    float max_diff_ratio = 0;
    /// R_TRUE: the golden of this OS and backend, "button.png" read as "button.macos-metal.png" (Rtest_get_platform_tag).
    int per_platform = 0;
    /// Folder of the .actual.png and .diff.png written on a mismatch. NULL: beside the golden.
    const(char)* output_directory = null;
}

/// What Rtest_expect_golden found.
struct RGoldenResult
{
    RGoldenStatus status = 0;
    /// Size of the capture, in pixels.
    int width = 0;
    /// Size of the capture, in pixels.
    int height = 0;
    /// Pixels farther from the golden than the tolerance.
    int differing_pixels = 0;
    /// Largest difference found on one channel (0..255).
    int max_channel_difference = 0;
    /// The golden that was read or written (with the platform tag). Valid until the next call.
    const(char)* golden_path = null;
    /// One line that says what happened, for the log of the test. Valid until the next call.
    const(char)* message = null;
}

/// Starts the library with default settings on the given backend.
/// The calling thread becomes the UI thread.
/// Returns: R_TRUE on success. On failure, see Rerror_get_last.
int Rinit(RBackend backend);
/// Starts the library with explicit settings.
/// desc Settings, or NULL for the defaults.
int Rinit_ex(const(RInitDesc)* desc);
/// Destroys every window, widget and resource, stops the worker and
/// render threads and releases the backend.
void Rshutdown();
int Ris_initialized();
/// Returns: The library version, e.g. "0.1.0".
const(char)* Rget_version();
/// Replaces the allocator of Raven with the functions of the
/// application (an engine allocator, a tracker...). NULL selects the
/// allocator of Raven again. Must be called before Rinit, and before any
/// other function that allocates. The functions are called from several
/// threads; alloc must return memory aligned for any type (16 bytes).
void Rset_allocator(const(RAllocator)* allocator);
/// Returns: An allocator that forwards to malloc, realloc and free of the C
/// runtime: Rset_allocator(Rallocator_get_system()) is how memory tools
/// that follow malloc (Valgrind, heap profilers) see the blocks of Raven.
/// The environment variable RAVEN_ALLOCATOR=system does the same without
/// recompiling, and it is the default in a build with AddressSanitizer.
const(RAllocator)* Rallocator_get_system();
/// Memory from the allocator of Raven (or from the one given to
/// Rset_allocator), for the application: custom widgets, pixel buffers.
/// Aligned on 16 bytes. Never returns NULL: running out of memory is a
/// fatal error. Thread-safe.
void* Rmemory_alloc(size_t size);
/// Resizes a block, keeping its content. A NULL block is allocated. Thread-safe.
void* Rmemory_realloc(void* ptr, size_t size);
/// Frees a block. NULL is ignored. Thread-safe.
void Rmemory_free(void* ptr);
/// What the library holds right now. Thread-safe.
void Rmemory_get_stats(RMemoryStats* stats);
/// Walks the whole heap of Raven and verifies its structure.
/// Returns: R_FALSE when it is corrupted (a buffer overrun wrote over a block
/// header). Slow: for tests and for hunting a bug. Thread-safe.
int Rmemory_check();
/// Returns to the OS the regions of the heap that hold nothing. Thread-safe.
void Rmemory_trim();
/// Produces one frame: processes the pending OS events without
/// waiting, runs the posted tasks and the timers, then lays out, paints and
/// submits every window that changed. A window in which nothing changed is
/// not drawn again, so the call is cheap when the UI is idle.
/// Returns: R_FALSE once Rquit was called or the last window is closed.
int Rdraw_frame();
/// Same as Rdraw_frame, but first sleeps until there is something to
/// do: an OS event, a posted task, a timer, an animation, a pending redraw.
/// timeout_seconds Longest sleep. Negative sleeps without limit, 0
/// does not sleep.
int Rwait_frame(double timeout_seconds);
/// Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe.
void Rquit(int exit_code);
/// Returns: The code given to Rquit, 0 when the last window was closed.
int Rget_exit_code();
/// Returns: R_FALSE once Rquit was called or every window is closed.
int Ris_running();
/// Processes the pending OS events without producing a frame.
/// Rdraw_frame does it already: only useful to keep the windows responsive
/// during a long operation.
void Rpoll_events();
/// Sleeps until an OS event, a posted task, a timer or a pending
/// redraw, and processes the OS events. Rwait_frame does it already.
/// timeout_seconds Maximum wait. Negative waits without limit.
void Rwait_events(double timeout_seconds);
void Rset_frame_callback(RFrameCallback callback, void* user_data);
/// Returns: Seconds between the last two frames.
double Rget_delta_time();
/// Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe.
double Rget_time();
void Rset_app_event_callback(RAppEventCallback callback, void* user_data);
/// Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background.
int Ris_app_paused();
/// Handles an RAppEvent as if the system had sent it: for tests,
/// and for a host application (raven_host.h) that knows the lifecycle.
/// UI thread.
void Rinject_app_event(RAppEvent event);
/// Scale of the whole interface, on top of the one of the monitor
/// (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
void Rset_ui_scale(float scale);
/// R_TRUE: every frame waits for the vertical synchronization of the
/// screen (no tearing, no wasted frames); R_FALSE: as fast as possible
/// (RInitDesc.disable_vsync at start). Takes effect at the next frame.
void Rset_vsync(int enabled);
int Rget_vsync();
float Rget_ui_scale();
/// R_FALSE makes every change immediate: for users who ask for
/// reduced motion (Raccessibility_set_reduce_motion), and for tests that
/// read the state right after an input.
void Rset_animations_enabled(int enabled);
int Rget_animations_enabled();
/// Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion.
void Rset_animation_speed(float speed);
float Rget_animation_speed();
/// When positive, each frame advances the animations by exactly this
/// many seconds instead of the time really elapsed: frames rendered one by
/// one for a video or a screenshot, deterministic tests. 0 follows the clock.
void Rset_animation_time_step(double seconds);
/// Queues a function to run on the UI thread during the next frame
/// and wakes Rwait_frame. Thread-safe: this is how worker threads touch the UI.
void Rtask_post(RTaskCallback task, void* user_data);
/// Runs a function on a worker thread of the job system. Thread-safe.
void Rtask_run_async(RTaskCallback task, void* user_data);
/// Splits [0, count) into ranges of at most `grain` items and runs them
/// on the worker threads and the calling thread. Returns when all are done.
void Rparallel_for(uint count, uint grain, RParallelRangeCallback function_, void* user_data);
/// Wakes Rwait_frame and Rwait_events from any thread.
void Rwake_up();
int Rget_worker_thread_count();
int Ris_ui_thread();
/// Calls a function on the UI thread after `interval_seconds`.
/// repeat R_TRUE to fire repeatedly, R_FALSE to fire once and delete itself.
Rid Rtimer_create(double interval_seconds, int repeat, RTimerCallback callback, void* user_data);
void Rtimer_destroy(Rid timer);
int Rtimer_is_valid(Rid timer);
void Raction_bind(const(char)* name, RActionCallback callback, void* user_data);
void Raction_unbind(const(char)* name);
/// Fires an action as a widget would: the function bound to the
/// name is called, or the default handler. What a tool bar button, a
/// script or a test uses to do what a menu item does.
/// sender Passed to the function; R_INVALID_ID when there is none.
void Raction_fire(const(char)* name, Rid sender);
/// Receives every action that has no bound function and is not one of the built-in actions (e.g. a script bridge).
void Raction_set_default_handler(RActionCallback callback, void* user_data);
int Raction_bind_with_parameters(const(char)* name, const(char)* signature, RActionParametersCallback callback, void* user_data);
/// Returns: The widget whose event fired the action, R_INVALID_ID when a script calls it.
Rid Raction_get_sender(RActionContext* context);
const(char)* Raction_get_name(RActionContext* context);
/// Returns: The number of arguments given: the parameters of the signature, fewer when an event gives fewer... never more.
int Raction_get_argument_count(RActionContext* context);
/// The arguments, by position from 0. A wrong index or type reports an error and gives 0, "" or R_FALSE.
double Raction_get_number(RActionContext* context, int index);
/// Returns: Valid until the function returns.
const(char)* Raction_get_string(RActionContext* context, int index);
int Raction_get_bool(RActionContext* context, int index);
/// The value returned to the script; of the type of the signature (what is set last counts).
void Raction_return_number(RActionContext* context, double value);
void Raction_return_string(RActionContext* context, const(char)* value);
void Raction_return_bool(RActionContext* context, int value);
/// The function failed: the script that called it stops with error
/// RS205 and this message (the application goes on; so does the next event).
void Raction_fail(RActionContext* context, const(char)* message);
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
void Raction_set_builtins(int enabled);
/// Returns: R_TRUE when the name is one of the built-in actions (Raction_set_builtins), whether they are on or not.
int Raction_is_builtin(const(char)* name);
/// Opens an address with the program the user has for it: a web
/// page in the browser, a mailto: in the mail program, a file in its
/// application. Returns at once. On iOS and Android the system opens it
/// (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
/// and Raven must be initialized and this be called on the UI thread.
/// Returns: R_FALSE when the OS could not be asked (nothing tells whether
/// a program then really opened it).
int Ropen_url(const(char)* url);
void Rclipboard_set_text(const(char)* text);
/// Copies one content in two formats: `html` for the programs that
/// paste formatting (word processors, chat, mail) and `text` for the
/// others (editors, terminals). Each program takes the format it prefers.
/// Where the window system has no clipboard formats, or `html` is NULL,
/// it is Rclipboard_set_text(text).
void Rclipboard_set_html(const(char)* text, const(char)* html);
/// Returns: The clipboard text, or "" when empty. Valid until the next call.
/// On iOS a read that does not follow a paste of the user (the Paste of a
/// menu, a button, Command-V) shows the system's question "Allow Paste?",
/// and on Android 12+ the system says that the application pasted: read it
/// when the user pastes, not to look at it. Android lets only the
/// application in front read it.
const(char)* Rclipboard_get_text();
/// Returns: R_TRUE when the clipboard holds text, without reading it (no
/// question of the system on iOS): to enable a Paste button.
int Rclipboard_has_text();
/// Replaces what the clipboard holds with one content in several
/// formats (RDataItem): each program pastes the one it prefers.
/// Returns: R_TRUE when every format was put on the clipboard; R_FALSE when
/// some could not be (a window system that only takes text: X11 and
/// Wayland for now, where the text/plain item, if any, still is).
int Rclipboard_set_data(const(RDataItem)* items, int count);
/// Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it.
int Rclipboard_has_data(const(char)* mime);
/// What the clipboard holds in one format, converted from the
/// native one when needed (a bitmap given as image/png...).
/// Returns: The bytes, followed by a '\0' that `size` does not count, to
/// release with Rmemory_free; NULL when the clipboard does not hold it.
char* Rclipboard_get_data(const(char)* mime, size_t* size);
/// Copies a picture: RGBA8 pixels, straight alpha, rows `stride`
/// bytes apart (0: width * 4). It goes on the clipboard as image/png
/// (and as the bitmaps of the system), so that image editors, documents
/// and mail paste it.
/// Returns: R_FALSE when it could not be put there.
int Rclipboard_set_image(const(ubyte)* rgba, int width, int height, int stride);
/// Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read.
int Rclipboard_has_image();
/// The picture on the clipboard (copied from any program: PNG,
/// TIFF, a bitmap...), as tightly packed RGBA8 pixels, straight alpha.
/// Returns: The pixels, to release with Rpixels_free; NULL when there is
/// none (or no decoder: RAVEN_WITH_STB_IMAGE off).
ubyte* Rclipboard_get_image(int* width, int* height);
/// Retrieves and clears the last recorded error.
/// detail   Optional output: human-readable description.
/// severity Optional output: severity of the error.
/// Returns: R_NO_ERROR when nothing was recorded.
RError Rerror_get_last(const(char)** detail, RSeverity* severity);
const(char)* Rerror_to_string(RError error);
const(char)* Rseverity_to_string(RSeverity severity);
void Rerror_set_callback(RErrorCallback callback);
void Rset_device_reset_callback(RDeviceResetCallback callback, void* user_data);
void Rwindow_get_frame_stats(Rid window, RFrameStats* stats);
/// Opens a top-level window.
/// width,height Client size in logical units.
/// flags        Bitmask of RWindowFlags.
Rid Rwindow_create(const(char)* title, int width, int height, uint flags);
/// Closes a window and deletes its content widgets.
void Rwindow_destroy(Rid window);
int Rwindow_is_valid(Rid window);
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
int Rwindow_get_count();
/// Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the
/// order they were created; R_INVALID_ID out of range. Destroying a window
/// moves the ones after it down, and takes the windows it owns with it:
/// to destroy several, read the handles first, then destroy the ones that
/// are still valid (Rwindow_is_valid).
Rid Rwindow_get_at(int index);
/// Sets the root widget of the window. The window takes ownership of
/// the widget; the previous content is deleted.
void Rwindow_set_content(Rid window, Rid widget);
Rid Rwindow_get_content(Rid window);
void Rwindow_set_title(Rid window, const(char)* title);
const(char)* Rwindow_get_title(Rid window);
void Rwindow_set_size(Rid window, int width, int height);
void Rwindow_get_size(Rid window, int* width, int* height);
/// The part of the window the system covers (status bar, notch,
/// home indicator, navigation bar), in logical units. The content of the
/// window is laid out inside it already. All 0 on desktop.
void Rwindow_get_safe_area(Rid window, RInsets* insets);
/// The part of the window the on-screen keyboard covers (only
/// `bottom` is set), in logical units; 0 when it is hidden or there is
/// none (desktop). The content is laid out above it already, and the
/// field that has the focus is scrolled into view above it, by the
/// ScrollBoxes that hold it, when the keyboard comes or changes height,
/// when the window turns, and when another field takes the focus.
void Rwindow_get_keyboard_area(Rid window, RInsets* insets);
/// Called when the on-screen keyboard appears, changes height or goes away (mobile). NULL removes it.
void Rwindow_set_keyboard_callback(Rid window, RKeyboardCallback callback, void* user_data);
/// No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away.
void Rwindow_clear_focus(Rid window);
void Rwindow_set_back_callback(Rid window, RBackCallback callback, void* user_data);
/// R_TRUE while the application has somewhere to go back to (a page
/// under the one shown). Android 13 and later ask for Back only while the
/// window wants it (predictive back): at the root page the system handles
/// Back itself and animates back to the home screen. Default R_FALSE.
void Rwindow_set_back_enabled(Rid window, int enabled);
/// Returns: R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so.
int Rwindow_wants_back(Rid window);
void Rwindow_set_min_size(Rid window, int width, int height);
void Rwindow_set_position(Rid window, int x, int y);
void Rwindow_get_position(Rid window, int* x, int* y);
/// Size of the drawable area in pixels.
void Rwindow_get_framebuffer_size(Rid window, int* width, int* height);
/// Returns: Pixels per logical unit (monitor scale x global UI scale).
float Rwindow_get_scale(Rid window);
void Rwindow_show(Rid window);
void Rwindow_hide(Rid window);
/// Shows the window in front of the others with the keyboard, and
/// makes the application the active one. Rwindow_show alone does not take
/// the keyboard from another application (a prompt that appears while the
/// user types elsewhere); this is for a window the user just asked for (a
/// card opened from a tray icon). Where the system has no such request,
/// the same as Rwindow_show.
void Rwindow_focus(Rid window);
void Rwindow_maximize(Rid window);
void Rwindow_minimize(Rid window);
void Rwindow_restore(Rid window);
int Rwindow_is_maximized(Rid window);
int Rwindow_is_minimized(Rid window);
/// Returns: R_TRUE while the window is the one the user is working in.
int Rwindow_is_active(Rid window);
/// Asks to close the window, as the close button of its title bar
/// does: the close callback is asked first and may refuse.
void Rwindow_close(Rid window);
/// Custom headers. Call these from a mouse-down handler, while the left
/// button is held: the window follows the pointer until the button is
/// released (the widget does not receive the release). A
/// R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
/// it by themselves.
void Rwindow_begin_move(Rid window);
void Rwindow_begin_resize(Rid window, RWindowEdge edge);
/// Icon of the window (title bar, task bar), from tightly packed
/// RGBA8 pixels; NULL goes back to the default: on Windows the first icon
/// of the executable, when it has one. Windows and X11.
void Rwindow_set_icon(Rid window, const(ubyte)* rgba, int width, int height);
void Rwindow_set_clear_color(Rid window, float r, float g, float b, float a);
/// Image drawn behind the content, scaled to cover the window:
/// what the glass of a glass theme looks through. R_INVALID_ID removes it.
void Rwindow_set_background(Rid window, Rid texture);
/// Chooses what shows behind a window created with
/// R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
/// R_BACKDROP_NONE the window is not cleared with its color and the
/// wallpaper of the theme is not drawn: only what the widgets draw hides
/// the screen. In XML: <Window Backdrop="Blur">.
/// Returns: R_TRUE when the window system does it; R_FALSE (the window
/// then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
int Rwindow_set_backdrop(Rid window, RBackdrop backdrop);
RBackdrop Rwindow_get_backdrop(Rid window);
/// Gives the window a theme of its own, by name ("Dark",
/// "WindowsLight", or a theme of Rtheme_load): everything inside it (its
/// content, its island, its menus, lists and dialogs, its background) is
/// drawn with that theme, while the other windows keep the one of the
/// application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
/// In XML: <Window Theme="...">.
/// name NULL or "": the theme of the application again.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
int Rwindow_set_theme(Rid window, const(char)* name);
/// Returns: Name of the theme the window is drawn with (the one of the application when it has none of its own).
const(char)* Rwindow_get_theme(Rid window);
/// Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme).
int Rwindow_has_own_theme(Rid window);
/// Opacity of the whole window, its frame included, from 0 to 1:
/// a window that fades, a tool that lets what is under it show.
/// Returns: R_FALSE when the window system cannot do it.
int Rwindow_set_opacity(Rid window, float opacity);
float Rwindow_get_opacity(Rid window);
/// Keeps the window above the other windows (splash screens, tools).
/// Returns: R_FALSE when the window system cannot do it.
int Rwindow_set_topmost(Rid window, int topmost);
/// Gives the window an owner (a tool window or an inspector of the
/// main window): it stays above its owner, has no button of its own in the
/// taskbar, is minimized and restored with it (where the window system
/// does it: Windows, X11), and is destroyed with it (everywhere: Raven
/// destroys the windows a window owns before the window). R_INVALID_ID
/// gives the window back its independence.
/// Returns: R_FALSE when the window system cannot keep the window with its
/// owner (it is still destroyed with it), or when the owner is not valid
/// or is owned by the window (nothing is changed then).
int Rwindow_set_owner(Rid window, Rid owner);
/// Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID.
Rid Rwindow_get_owner(Rid window);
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
int Rwindow_set_picture_in_picture(Rid window, int enabled);
int Rwindow_is_picture_in_picture(Rid window);
/// Size (logical units) and corner of the window in picture in
/// picture, for the next time it goes in (now, when it is in). 0, 0 (the
/// default): 320 wide, with the proportions the content has when it goes
/// in. The proportions of width / height are kept while the user resizes.
void Rwindow_set_picture_in_picture_layout(Rid window, int width, int height, RPictureInPictureCorner corner);
/// Centers the window on the work area of its monitor (no task bar).
void Rwindow_center(Rid window);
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
void Rwindow_set_inspector(Rid window, int shown);
int Rwindow_is_inspector_shown(Rid window);
/// Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden.
Rid Rwindow_get_inspector(Rid window);
/// Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML).
int Rwindow_is_splash_screen(Rid window);
/// Asks for a new frame even if no widget changed. Thread-safe.
void Rwindow_request_redraw(Rid window);
/// R_TRUE redraws the window every frame (games, live viewports).
void Rwindow_set_continuous_redraw(Rid window, int enabled);
void Rwindow_set_close_callback(Rid window, RWindowCloseCallback callback, void* user_data);
void Rwindow_set_resize_callback(Rid window, RWindowResizeCallback callback, void* user_data);
/// Takes what is dropped on the window from other applications,
/// where no widget takes it (Rwidget_set_drop_callback). NULL removes it.
void Rwindow_set_drop_callback(Rid window, RDropCallback callback, void* user_data);
/// During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
/// in target-local logical units (window-local for a window callback).
/// Clipped to the target; zero width or height hides it without refusing
/// the drop. Each callback starts with the default highlight again.
/// Dimensions must be finite and nonnegative; coordinates must be finite.
void Rdrop_set_highlight_rect(float x, float y, float width, float height);
void Rwindow_set_user_handle(Rid window, void* handle);
void* Rwindow_get_user_handle(Rid window);
/// Fills `native` with the OS handles of the window.
int Rwindow_get_native_handle(Rid window, RNativeWindow* native);
/// Reads back the last rendered frame as tightly packed RGBA8 pixels.
/// Blocks until the frame is rendered. Free the result with Rpixels_free.
/// The alpha is 255, except for a window that is seen through
/// (R_WINDOW_TRANSPARENT): its pixels are then premultiplied by their
/// alpha, as the window system receives them.
/// Returns: NULL when the backend cannot capture.
ubyte* Rwindow_capture(Rid window, int* width, int* height);
/// Widget that has the keyboard focus in the window, or R_INVALID_ID.
Rid Rwindow_get_focused_widget(Rid window);
/// Deepest widget under the cursor, or R_INVALID_ID.
Rid Rwindow_get_hovered_widget(Rid window);
void Rwindow_get_mouse_position(Rid window, float* x, float* y);
/// Inject input as if it came from the OS. Positions are in logical units.
/// Useful for automated tests, replays and when Raven is driven by a host
/// application.
void Rwindow_inject_mouse_move(Rid window, float x, float y);
void Rwindow_inject_mouse_button(Rid window, RMouseButton button, int pressed);
void Rwindow_inject_mouse_wheel(Rid window, float wheel_x, float wheel_y);
void Rwindow_inject_key(Rid window, RKey key, int pressed, uint modifiers);
void Rwindow_inject_text(Rid window, const(char)* text);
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
void Rwindow_inject_composition(Rid window, const(char)* text, int selection_start, int selection_end);
/// A drag from another application moves over the window
/// (`inside` R_TRUE) or leaves it.
/// Returns: R_TRUE when a drop at this position would be accepted.
int Rwindow_inject_drag(Rid window, float x, float y, int inside);
/// Drops files and / or text at a position. Returns R_TRUE when a target took them.
int Rwindow_inject_drop(Rid window, float x, float y, const(char*)* paths, int path_count, const(char)* text);
/// The end of the drag out of the window that the window system
/// holds (Rdrag_begin_external), as it reports it: `operation` is what the
/// target did (an RDragOperation). Returns R_FALSE when no such drag is in
/// progress.
int Rwindow_inject_drag_end(Rid window, RDragOperation operation);
/// Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it.
int Rwindow_inject_back(Rid window);
/// R_TRUE while the key is held down in the window (cleared when the window loses the keyboard).
int Rwindow_is_key_down(Rid window, RKey key);
/// R_TRUE while the mouse button is held down over (or captured by) the window.
int Rwindow_is_mouse_button_down(Rid window, RMouseButton button);
/// Modifiers (RModifier) of the last input event.
uint Rwindow_get_modifiers(Rid window);
/// R_TRUE while the pointer is over the client area.
int Rwindow_is_mouse_inside(Rid window);
/// R_TRUE when the keyboard focus is in a text input, spin box or text editor.
int Rwindow_wants_text_input(Rid window);
/// The kind of the focused text input; R_FALSE when there is none.
int Rwindow_get_text_input_info(Rid window, RTextInputInfo* info);
/// Its text (UTF-8), valid until it changes; NULL when there is none.
const(char)* Rwindow_get_text_input_text(Rid window);
/// Its selection: start == end is the caret. R_FALSE when there is none.
int Rwindow_get_text_input_selection(Rid window, int* start, int* end);
/// Selects bytes [start, end) of it (end before start puts the caret at end).
int Rwindow_set_text_input_selection(Rid window, int start, int end);
/// Replaces bytes [start, end) of it with `text` and puts the caret
/// after it, as typing would (the changed callback runs; MaxLength
/// applies). R_FALSE when there is none or it is read-only.
int Rwindow_replace_text_input(Rid window, int start, int end, const(char)* text);
/// The composition of the input method in progress (UTF-8, valid
/// until it changes) and its selection in bytes; NULL when there is none.
/// Any output pointer may be NULL.
const(char)* Rwindow_get_text_composition(Rid window, int* selection_start, int* selection_end);
/// R_TRUE while a menu, list or dialog is open over the window.
int Rwindow_has_popup(Rid window);
/// Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
/// Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
/// outputs when there is no visible editable caret, the window is inactive, or focus changed
/// since painting. Any output pointer may be NULL. While an input method
/// composes, it is the caret inside the composition: where its candidate
/// window goes.
int Rwindow_get_text_input_rect(Rid window, int* x, int* y, int* width, int* height);
/// Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top.
int Rwindow_get_popup_count(Rid window);
/// Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range.
Rid Rwindow_get_popup(Rid window, int index);
/// R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE.
void Rwindow_set_tab_navigation(Rid window, int enabled);
void Rwindow_set_event_hook(Rid window, RWindowEventHook hook, void* user_data);
/// Starts dragging `data` from `source` (call it while a mouse button
/// is held, typically from a mouse-move event once the pointer has moved
/// a few units). Until the button is released, the widgets with a drop
/// callback (Rwidget_set_drop_callback) under the pointer receive
/// R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
/// `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
/// refuses the drop there. Escape cancels. `label` follows the pointer.
/// Returns: R_FALSE when the widget is not in a window.
int Rdrag_begin(Rid source, const(char)* type, const(char)* data, const(char)* label);
/// R_TRUE while a drag started by Rdrag_begin is in progress in the window.
int Rdrag_is_active(Rid window);
/// Type of the drag in progress, or NULL.
const(char)* Rdrag_get_type(Rid window);
/// Data of the drag in progress, or NULL.
const(char)* Rdrag_get_data(Rid window);
/// Ends the drag in progress without dropping (the target receives R_DROP_LEAVE).
void Rdrag_cancel(Rid window);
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
int Rdrag_begin_external(Rid source, const(RDataItem)* items, int count, uint operations, RDragFinishedCallback callback, void* user_data);
/// The picture that follows the pointer during the drag given by
/// Rdrag_begin_external (RGBA8 pixels, straight alpha, tightly packed,
/// copied), held by the pointer at its center. Call it right after
/// Rdrag_begin_external. Without it the system chooses: the picture
/// dragged, the icons of the files, or a generic one.
void Rdrag_set_image(const(ubyte)* rgba, int width, int height);
/// R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external).
int Rdrag_external_supported();
/// R_TRUE from Rdrag_begin_external until its callback was called.
int Rdrag_external_is_active();
void Rwindow_register_shortcut(Rid window, RKey key, uint modifiers, const(char)* action);
void Rwindow_unregister_shortcut(Rid window, RKey key, uint modifiers);
/// The name of the application, as a reverse domain name
/// ("com.example.notes"): the folder of its remembered state. May be
/// called before Rinit. Without it, RInitDesc::app_name is used, else
/// "raven". Characters other than letters, digits, '.', '-' and '_'
/// become '_'.
void Rapp_set_id(const(char)* id);
/// Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven".
const(char)* Rapp_get_id();
/// Remembers the window under `key` (several windows take
/// different keys): what was saved under that key is put back now, the
/// size and place at once and the state of the widgets at the next
/// layout, then the window is saved as it changes. NULL stops remembering
/// it (what was saved stays). To see no jump from the default size,
/// create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
/// (XML does that for Remember="key").
void Rwindow_set_remember(Rid window, const(char)* key);
/// Returns: The key given to Rwindow_set_remember, or NULL.
const(char)* Rwindow_get_remember(Rid window);
/// Saves the window and its widgets now and writes the file.
/// Returns: R_FALSE when the window is not remembered or the file cannot be written.
int Rwindow_save_state(Rid window);
/// Puts back what was saved for the window now (its widgets
/// included): after the application has built content that was not there
/// at Rwindow_set_remember. Returns: R_FALSE when nothing was saved for it.
int Rwindow_restore_state(Rid window);
/// Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT.
void Rwidget_set_remember(Rid widget, RRemember mode);
RRemember Rwidget_get_remember(Rid widget);
/// Keeps a value of the application in the same file (the last
/// file opened, a choice of the user): it is there at the next launch.
/// NULL removes it. Written with the rest (Rstate_save to write now).
void Rstate_set_string(const(char)* key, const(char)* value);
/// Returns: The value kept under `key`, or `fallback`. Valid until that value changes.
const(char)* Rstate_get_string(const(char)* key, const(char)* fallback);
/// Forgets everything remembered (windows, widgets and values); the
/// file is emptied at the next save. A window still remembered is saved
/// again when it changes or closes: Rwindow_set_remember(window, NULL)
/// first for a next launch that starts from the defaults.
void Rstate_clear();
/// Writes what changed now. Returns: R_FALSE when the file cannot be written.
int Rstate_save();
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
void Rstate_set_path(const(char)* path);
/// Returns: The file of the remembered state (it may not exist yet).
const(char)* Rstate_get_path();
/// Seconds a change has to settle before it is written. Default: 1.
void Rstate_set_save_delay(double seconds);
/// The settings every window follows, unless it has its own.
void Rtouch_get_settings(RTouchSettings* settings);
/// Changes them; NULL puts back the defaults.
void Rtouch_set_settings(const(RTouchSettings)* settings);
/// The defaults, to start from.
void Rtouch_get_default_settings(RTouchSettings* settings);
/// Settings of one window; NULL: it follows Rtouch_set_settings again.
void Rwindow_set_touch_settings(Rid window, const(RTouchSettings)* settings);
/// The settings the window follows (its own, or those of the application).
void Rwindow_get_touch_settings(Rid window, RTouchSettings* settings);
/// What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says).
void Rwidget_set_touch_mode(Rid widget, RTouchMode mode);
RTouchMode Rwidget_get_touch_mode(Rid widget);
/// R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE).
void Rwidget_set_touch_gestures(Rid widget, int enabled);
int Rwidget_get_touch_gestures(Rid widget);
/// R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE).
void Rwidget_set_pen_mouse(Rid widget, int enabled);
int Rwidget_get_pen_mouse(Rid widget);
void Rwidget_set_touch_callback(Rid widget, RTouchCallback callback, void* user_data);
void Rwidget_set_pen_callback(Rid widget, RPenCallback callback, void* user_data);
void Rwidget_set_gesture_callback(Rid widget, RGestureCallback callback, void* user_data);
/// Fingers on the window now.
int Rwindow_get_touch_count(Rid window);
/// R_TRUE while a pen is near the screen over the window.
int Rwindow_is_pen_in_range(Rid window);
/// R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger).
int Rwindow_is_touch_active(Rid window);
/// A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`.
void Rwindow_inject_touch(Rid window, int id, RTouchPhase phase, float x, float y);
/// A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton.
void Rwindow_inject_pen(Rid window, RPenPhase phase, float x, float y, float pressure, float tilt_x, float tilt_y, uint buttons, int eraser);
/// A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
/// R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
/// and `rotation_delta` (degrees, clockwise) what changed since the previous
/// event, `pan_x`, `pan_y` how far the fingers moved since then.
void Rwindow_inject_trackpad_gesture(Rid window, RGestureKind kind, RGesturePhase phase, float x, float y, float scale_delta, float rotation_delta, float pan_x, float pan_y, int fingers);
/// Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
/// (logical units), the content following them. Sent as a precise wheel
/// (REvent::wheel_precise) at the pointer.
void Rwindow_inject_trackpad_scroll(Rid window, float dx, float dy);
/// The fingers that scrolled left the trackpad, on a system that
/// leaves the inertia to the application (Wayland): flicked content keeps
/// going (Touch.Inertia).
void Rwindow_inject_trackpad_scroll_end(Rid window);
/// Advances the inertia of flicked content by `seconds` at once,
/// and fires a long press that is due, without waiting (tests).
void Rwindow_advance_touch(Rid window, double seconds);
/// Changes the look of the application. The theme file in use, if
/// it names no look of its own, is laid again over the new one; colors
/// and metrics changed with Rtheme_set_... are lost; what was given to
/// widgets (Rwidget_set_color...) is kept.
///
///   Rlook_set(R_LOOK_NATIVE_LIGHT);   the look of the platform, light
///
/// Theme files that name no look (no Look attribute) follow it too, so a
/// part of a window given one (Theme="paper.xml") changes with it.
void Rlook_set(RLook look);
/// The look given to Rlook_set (R_LOOK_RAVEN_DARK at start).
RLook Rlook_get();
/// @deprecated Rlook_set: a built-in theme is a look of Raven.
void Rtheme_apply(RTheme theme);
void Rtheme_set_color(RColorRole role, float r, float g, float b, float a);
void Rtheme_get_color(RColorRole role, float* r, float* g, float* b, float* a);
/// Changes a size of the theme in use. It lasts until the look or
/// the theme is chosen again (Rlook_set, Rtheme_use), but not through a
/// switch between light and dark made by Rtheme_follow_system.
void Rtheme_set_metric(RMetric metric, float value);
float Rtheme_get_metric(RMetric metric);
/// Material of every widget that was not given one with
/// Rwidget_set_material. Rtheme_apply sets it: solid for the flat
/// themes, frosted glass for the glass themes.
void Rtheme_set_material(RMaterial material);
RMaterial Rtheme_get_material();
/// Font used by widgets that have no font of their own.
void Rtheme_set_font(Rid font);
Rid Rtheme_get_font();
/// Sets the accent color and everything that follows from it: its
/// hovered and pressed shades, the focus outline, the selection, the links.
void Rtheme_set_accent(float r, float g, float b);
/// Tells whether the theme is a dark one. It decides the tint of
/// the glass, the colors of the code and which wallpaper the glass themes
/// use. Rtheme_apply and the theme files set it.
void Rtheme_set_dark(int dark);
/// R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform does not tell (desktop today).
int Rtheme_get_system_dark();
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
void Rtheme_follow_system(int enabled);
int Rtheme_is_dark();
/// Image drawn behind the content of the windows that have no
/// background of their own, or R_INVALID_ID for none (the window color).
void Rtheme_set_wallpaper(Rid texture);
Rid Rtheme_get_wallpaper();
/// Gives a color to the widgets of a type and / or of a class,
/// instead of the color of the theme.
/// widget      Tag of a type of widget ("Button"), or NULL for every type.
/// style_class A class (Rwidget_set_class, Class="..."), or NULL
///                    for the widgets of the type whatever their classes.
///
/// When several styles give the same value to a widget, the one with a
/// type and a class wins over the one with a class, which wins over the
/// one with a type; between equals, the last one set wins.
void Rtheme_set_style_color(const(char)* widget, const(char)* style_class, RColorRole role, float r, float g, float b, float a);
void Rtheme_set_style_metric(const(char)* widget, const(char)* style_class, RMetric metric, float value);
/// R_MATERIAL_DEFAULT removes the material of the style.
void Rtheme_set_style_material(const(char)* widget, const(char)* style_class, RMaterial material);
/// Removes every style of the theme. Rtheme_apply and Rtheme_use do it too.
void Rtheme_clear_styles();
/// Reads a theme file and keeps the theme under its name (the Name
/// attribute, else the name of the file). It does not change the theme in
/// use unless a theme of that name is the one in use.
///
/// The file is watched like the interface files (Rxml_set_live_reload):
/// saving it updates every widget that uses the theme.
/// Returns: The name of the theme, valid until Rshutdown, or NULL after
/// reporting an error.
const(char)* Rtheme_load(const(char)* path);
/// Same, from a text. `size` may be 0 for a null-terminated text.
const(char)* Rtheme_load_from_memory(const(char)* xml, size_t size);
/// Makes a named theme the theme of the application: a theme
/// given by Rtheme_load (laid over the look in use when it names no
/// look), or the name of a look ("WindowsLight", "RavenDark"; the old
/// "Dark", "Light", "GlassDark"... too), which is then Rlook_set.
/// Values changed with Rtheme_set_... are lost.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
int Rtheme_use(const(char)* name);
/// Name of the theme in use ("Dark" at start).
const(char)* Rtheme_get_name();
/// Number of named themes, the four built-in ones included.
int Rtheme_get_count();
/// Name of the index-th one, or NULL.
const(char)* Rtheme_get_name_at(int index);
/// Writes the theme in use, with every change made since it was
/// applied, as a theme file.
/// name Name given to the theme in the file; NULL keeps the current one.
int Rtheme_save(const(char)* path, const(char)* name);
/// Creates a font from the content of a .ttf / .otf file.
/// The buffer is copied. Glyphs are rasterized on demand, at the exact
/// pixel size needed by each window scale, into a shared atlas.
/// Returns: R_INVALID_ID on failure.
Rid Rfont_create(const(char)* data, size_t data_size);
Rid Rfont_create_from_file(const(char)* path);
void Rfont_destroy(Rid font);
int Rfont_is_valid(Rid font);
/// Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A).
Rid Rfont_get_default();
/// Returns: The fixed-width font embedded in the library (Roboto Mono, same
/// characters), used by default by the text editors. In XML: Font="monospace".
Rid Rfont_get_monospace();
/// Font used for the characters missing from `font` (symbols, icons,
/// other scripts). Fallbacks can be chained.
void Rfont_set_fallback(Rid font, Rid fallback);
/// Gives a font the font to use for one of its styles: the bold
/// file of the same family, its italic file. Formatted text (Markdown
/// labels, the Markdown of the text editor) uses them.
///
/// A font that was given none still has the three styles: Raven draws
/// its glyphs thicker for bold and slanted for italic, keeping their
/// advances, so that text does not move when its style changes.
/// variant R_INVALID_ID goes back to the style Raven derives.
void Rfont_set_variant(Rid font, RFontStyle style, Rid variant);
/// Returns: The font drawn for a style of `font`: the one given with
/// Rfont_set_variant, else the one Raven derives from it (made on first
/// use; it lives as long as `font` and cannot be deleted by itself).
/// Usable wherever a font is: Rlabel_set_font, Rdraw_text...
Rid Rfont_get_variant(Rid font, RFontStyle style);
/// Measures a UTF-8 string, in logical units, at scale 1.
/// font R_INVALID_ID uses the theme font.
/// size Font size; 0 uses R_METRIC_FONT_SIZE.
void Rfont_measure_text(Rid font, float size, const(char)* text, float* width, float* height);
/// Creates a texture from the content of an image file (PNG, JPEG,
/// BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
/// animated GIF or APNG keeps its frames: an Image showing it plays them.
/// Returns: R_INVALID_ID on failure.
Rid Rtexture_create(const(char)* data, size_t data_size);
/// Same as Rtexture_create, decoded on a worker thread. The handle
/// is usable at once; widgets showing it draw nothing until it is ready.
/// The buffer is copied.
Rid Rtexture_create_async(const(char)* data, size_t data_size);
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
Rid Rtexture_create_from_svg(const(char)* svg, size_t svg_size, float scale);
/// R_TRUE when the texture is an SVG painted only in currentColor:
/// white where it is painted, tinted with the color of the text by the
/// widgets that show it (see Rtexture_create_from_svg).
int Rtexture_uses_current_color(Rid texture);
/// Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise.
float Rtexture_get_density(Rid texture);
Rid Rtexture_create_from_file(const(char)* path);
/// Reads and decodes the file on a worker thread.
Rid Rtexture_create_from_file_async(const(char)* path);
/// Downloads an http:// or https:// image and decodes it on a worker
/// thread, as an Image whose Source is a URL does. The handle is usable at
/// once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
/// a texture that could not be downloaded is ready with a size of 0, and the
/// failure is reported as a warning). Desktops download with WinHTTP or
/// `curl`; iOS and Android through their platform. Android needs the INTERNET
/// permission in the manifest; iOS refuses http:// unless Info.plist allows
/// it (App Transport Security). Up to 32 MiB.
Rid Rtexture_create_from_url_async(const(char)* url);
/// Creates a texture from tightly packed RGBA8 pixels (straight alpha). Its filter is R_FILTER_LINEAR.
Rid Rtexture_create_from_pixels(const(ubyte)* rgba, int width, int height);
/// Replaces the pixels of a texture. The size may change. Use it to
/// show frames produced on the CPU or read back from another renderer.
void Rtexture_update(Rid texture, const(ubyte)* rgba, int width, int height);
/// Decodes an image file held in memory (PNG, JPEG, BMP, TGA) into
/// tightly packed RGBA8 pixels, without making a texture: for pictures
/// that arrive one after the other and go to Rtexture_update. Thread-safe,
/// so that the decoding can be done away from the UI thread.
/// Returns: The pixels, to release with Rpixels_free; NULL when the data
/// is not an image Raven can read.
ubyte* Rimage_decode(const(void)* data, size_t data_size, int* width, int* height);
/// Reads what an image file in memory holds without keeping its
/// pixels: its size, its frames (1 for a still image, more for an animated
/// GIF or APNG) and how many times it plays (0: forever). Thread-safe.
/// Each pointer may be NULL.
/// Returns: R_FALSE when the data is not an image Raven can read.
int Rimage_decode_info(const(void)* data, size_t data_size, int* width, int* height, int* frame_count, int* loop_count);
/// Decodes one frame of an animated GIF or APNG into tightly packed
/// RGBA8 pixels, composed as it is shown (the frames before it drawn and
/// disposed of). Frame 0 of a still image is the image. Thread-safe.
/// delay Receives the seconds the frame is shown (0 for a still image); may be NULL.
/// Returns: The pixels, to release with Rpixels_free; NULL when the frame does not exist.
ubyte* Rimage_decode_frame(const(void)* data, size_t data_size, int frame, int* width, int* height, double* delay);
/// Releases pixels returned by Raven (Rimage_decode, Rwindow_capture). Thread-safe.
void Rpixels_free(ubyte* pixels);
/// Encodes tightly packed RGBA8 pixels (what Rwindow_capture
/// returns) as a PNG file in memory. Thread-safe.
/// size Receives the number of bytes.
/// Returns: The bytes of the file, to release with Rpixels_free; NULL when
/// there are no pixels.
ubyte* Rimage_encode_png(const(ubyte)* rgba, int width, int height, size_t* size);
/// Writes tightly packed RGBA8 pixels to a PNG file: a screenshot
/// of Rwindow_capture, a picture made by the application. Thread-safe.
/// Returns: R_FALSE when the file cannot be written.
int Rimage_save_png(const(char)* path, const(ubyte)* rgba, int width, int height);
/// Returns: R_TRUE once an asynchronous texture is decoded (or failed).
int Rtexture_is_ready(Rid texture);
/// Blocks until an asynchronous texture is ready.
void Rtexture_wait(Rid texture);
void Rtexture_destroy(Rid texture);
int Rtexture_is_valid(Rid texture);
void Rtexture_get_size(Rid texture, int* width, int* height);
/// How the texture is smoothed when it is scaled. The textures made
/// from image files start with R_FILTER_MIPMAP, the others with
/// R_FILTER_LINEAR.
void Rtexture_set_filter(Rid texture, RFilterType filter);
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
Rid Ricon_get(const(char)* name);
/// Returns: The number of icons shipped with Raven.
int Ricon_get_count();
/// Returns: The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out of range.
const(char)* Ricon_get_name(int index);
/// Creates a widget. It is not shown until it is added to a parent
/// that belongs to a window (Rwidget_add_child, Rwindow_set_content).
Rid Rwidget_create(RWidgetType type);
/// Deletes a widget and all its descendants.
void Rwidget_destroy(Rid widget);
int Rwidget_is_valid(Rid widget);
RWidgetType Rwidget_get_type(Rid widget);
/// Appends a child to a panel. The parent takes ownership.
/// A widget that already has a parent is moved.
/// Returns: `child`, so calls can be nested:
///         Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
///         R_INVALID_ID when the child replaced in a single-child container
///         had a destroy callback that destroyed the container or `child`;
///         `child`, when it is still there, is then not added.
Rid Rwidget_add_child(Rid parent, Rid child);
Rid Rwidget_insert_child(Rid parent, Rid child, int index);
/// Detaches a child without deleting it. The caller owns it again.
void Rwidget_remove_child(Rid parent, Rid child);
/// Deletes every child of a panel.
void Rwidget_clear_children(Rid parent);
Rid Rwidget_get_parent(Rid widget);
int Rwidget_get_child_count(Rid widget);
Rid Rwidget_get_child(Rid widget, int index);
/// Returns: The window showing the widget, or R_INVALID_ID.
Rid Rwidget_get_window(Rid widget);
void Rwidget_set_name(Rid widget, const(char)* name);
const(char)* Rwidget_get_name(Rid widget);
/// Finds a widget by name.
/// scope A window or a widget; the search covers its whole subtree.
/// Returns: R_INVALID_ID when no widget has that name.
Rid Rwidget_find(Rid scope_, const(char)* name);
/// Space kept around the child, inside its slot. All panels.
void Rslot_set_padding(Rid child, float left, float top, float right, float bottom);
/// Alignment of the child inside its slot. Default: fill. All panels.
void Rslot_set_halign(Rid child, RHAlign align_);
void Rslot_set_valign(Rid child, RVAlign align_);
/// The slot takes the desired size of the child along the panel
/// direction (Slate AutoWidth / AutoHeight). This is the default.
/// VBox, HBox.
void Rslot_set_auto(Rid child);
/// The slot shares the space left by the auto slots, in proportion
/// to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
/// In a Splitter, the coefficient is the relative size of the pane.
void Rslot_set_fill(Rid child, float coefficient);
/// Upper bound of the slot along the panel direction. 0 = none. VBox, HBox.
void Rslot_set_max_size(Rid child, float max_size);
/// Cell of the child. Grid, UniformGrid.
void Rslot_set_grid(Rid child, int column, int row);
void Rslot_set_grid_span(Rid child, int column_span, int row_span);
/// Canvas placement. Anchors are fractions of the canvas size (0..1).
///   - anchors equal on an axis: the child is at anchor + position, with
///     the slot size (or its desired size when the slot size is <= 0);
///   - anchors different on an axis: the child stretches between them,
///     position and size are then the near and far margins.
/// Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
void Rslot_set_anchors(Rid child, float min_x, float min_y, float max_x, float max_y);
void Rslot_set_position(Rid child, float x, float y);
void Rslot_set_size(Rid child, float width, float height);
void Rslot_set_alignment(Rid child, float x, float y);
/// Title of the tab showing the child. TabView.
void Rslot_set_title(Rid child, const(char)* title);
void Rwidget_set_visibility(Rid widget, RVisibility visibility);
RVisibility Rwidget_get_visibility(Rid widget);
/// A disabled widget ignores input and is drawn dimmed, with its descendants.
void Rwidget_set_enabled(Rid widget, int enabled);
int Rwidget_is_enabled(Rid widget);
/// R_FALSE lets mouse events pass through the widget (not its children).
void Rwidget_set_hit_testable(Rid widget, int hit_testable);
/// Opacity multiplier applied to the widget and its descendants (0..1).
void Rwidget_set_opacity(Rid widget, float opacity);
/// Gives the widget a transition that plays each time it appears:
/// when its window is first drawn, when it is added to a window that is
/// shown, and when it becomes visible again (Rwidget_set_visibility, a
/// tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
/// delay_seconds Time before it starts. Give growing delays to the
/// items of a group to make them arrive one after the other.
void Rwidget_set_transition(Rid widget, RTransition transition, float delay_seconds);
/// Plays a transition once, now, whatever the widget was given with Rwidget_set_transition.
void Rwidget_play_transition(Rid widget, RTransition transition, float delay_seconds);
/// R_TRUE clips the descendants to the bounds of the widget.
void Rwidget_set_clipping(Rid widget, int clip);
/// Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
///  lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
void Rwidget_set_tooltip(Rid widget, const(char)* text);
/// Returns: The tooltip text of the widget, "" when it has none.
const(char)* Rwidget_get_tooltip(Rid widget);
void Rwidget_set_cursor(Rid widget, RCursor cursor);
/// Size constraints, in logical units. They apply to the desired size the
/// widget reports to its parent. A negative value removes the constraint
/// on that axis.
void Rwidget_set_size(Rid widget, float width, float height);
void Rwidget_set_min_size(Rid widget, float width, float height);
void Rwidget_set_max_size(Rid widget, float width, float height);
/// Bounds of the widget in its window, in logical units, after the last layout.
void Rwidget_get_rect(Rid widget, float* x, float* y, float* width, float* height);
void Rwidget_get_desired_size(Rid widget, float* width, float* height);
int Rwidget_is_hovered(Rid widget);
void Rwidget_set_focusable(Rid widget, int focusable);
/// Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view).
void Rwidget_focus(Rid widget);
int Rwidget_is_focused(Rid widget);
void Rwidget_set_user_handle(Rid widget, void* handle);
void* Rwidget_get_user_handle(Rid widget);
void Rwidget_set_destroy_callback(Rid widget, RWidgetDestroyCallback callback, void* user_data);
void Rwidget_set_event_callback(Rid widget, RWidgetEventCallback callback, void* user_data);
/// Name of the action fired by the main event of the widget: button
/// click, value change, text commit, item activation (see Raction_bind).
void Rwidget_set_action(Rid widget, const(char)* action);
const(char)* Rwidget_get_action(Rid widget);
/// Makes the widget a target for what is dragged from other
/// applications: files from the file manager, text. It is highlighted
/// while a drop on it would be accepted. NULL removes the callback.
void Rwidget_set_drop_callback(Rid widget, RDropCallback callback, void* user_data);
/// In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
/// widget moves the window and a double click maximizes it, as a title bar
/// does. The buttons, fields and other controls inside it keep working.
/// In XML: WindowDrag="true".
void Rwidget_set_window_drag(Rid widget, int enabled);
/// Deepest widget of a subtree under a point of its window, or R_INVALID_ID.
Rid Rwidget_hit_test(Rid root, float x, float y);
/// Deepest visible widget of a subtree under a point of its window,
/// whether it reacts to the pointer or not: a label, a panel, a disabled
/// button. What a design tool selects with a click.
Rid Rwidget_pick(Rid root, float x, float y);
/// Menu opened by a right click on the widget. The widget does not own it.
void Rwidget_set_context_menu(Rid widget, Rid menu);
/// Asks for the widget to be laid out and painted again.
void Rwidget_invalidate(Rid widget);
/// Overrides a theme color for one widget. R_COLOR_TEXT is also
/// inherited by its descendants.
void Rwidget_set_color(Rid widget, RColorRole role, float r, float g, float b, float a);
void Rwidget_clear_color(Rid widget, RColorRole role);
/// The color the widget is drawn with for a role: its own, else
/// the one of the styles of its theme that apply to it, else the one of
/// its theme. What a custom widget should draw itself with.
void Rwidget_get_color(Rid widget, RColorRole role, float* r, float* g, float* b, float* a);
/// Gives one widget a material of its own, whatever the theme:
/// a solid button in a glass window, a panel of clear glass in a flat one.
/// A widget that draws no surface (a box, a label) gets one of this
/// material behind it: any widget can become a panel of glass.
/// In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
/// material R_MATERIAL_DEFAULT follows the theme again.
void Rwidget_set_material(Rid widget, RMaterial material);
/// Returns: The material the widget is drawn with: its own, or the one of the theme.
RMaterial Rwidget_get_material(Rid widget);
/// Overrides a theme metric for one widget.
void Rwidget_set_metric(Rid widget, RMetric metric, float value);
void Rwidget_clear_metric(Rid widget, RMetric metric);
/// Returns: The metric the widget uses: its own, else the one of a style,
/// else the one of its theme; grown for larger text
/// (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
float Rwidget_get_metric(Rid widget, RMetric metric);
/// Classes of the widget, separated by spaces ("danger large"):
/// the styles of the theme made for these classes apply to it
/// (Rtheme_set_style_color, <Style Class="danger" .../> in a theme file).
/// In XML: Class="...". NULL or "" removes them.
void Rwidget_set_class(Rid widget, const(char)* classes);
/// Returns: The classes, "" when it has none. Valid until they change.
const(char)* Rwidget_get_class(Rid widget);
void Rwidget_add_class(Rid widget, const(char)* style_class);
void Rwidget_remove_class(Rid widget, const(char)* style_class);
int Rwidget_has_class(Rid widget, const(char)* style_class);
/// Gives the widget and everything inside it a theme of their own,
/// by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
/// bar in a light window, a preview of another theme. Menus and lists
/// opened from inside follow. In XML: Theme="...".
/// name NULL or "" follows the parent (the application theme) again.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
int Rwidget_set_theme(Rid widget, const(char)* name);
/// Returns: Name of the theme the widget is drawn with.
const(char)* Rwidget_get_theme(Rid widget);
/// Gives the widget and everything inside it a font, for the texts
/// that have none of their own (a label given Rlabel_set_font keeps its
/// own): a tool whose panels wear one font while the interface it shows
/// keeps the font of the application. Menus and lists opened from inside
/// follow.
/// font R_INVALID_ID: the font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
void Rwidget_set_font(Rid widget, Rid font);
/// Returns: The font given to the widget itself, or R_INVALID_ID.
Rid Rwidget_get_font(Rid widget);
/// Gap inserted between neighbouring children.
void Rpanel_set_spacing(Rid panel, float spacing);
float Rpanel_get_spacing(Rid panel);
/// Lets a column / row grow to take a share of the free space
/// (Slate FillColumn / FillRow). 0 sizes it to its content (default).
void Rgrid_set_column_fill(Rid grid, int column, float coefficient);
void Rgrid_set_row_fill(Rid grid, int row, float coefficient);
/// Places children automatically, left to right then top to bottom,
/// in the given number of columns. 0 uses the grid cell of each slot (default).
void Runiform_grid_set_columns(Rid grid, int columns);
void Runiform_grid_set_min_cell_size(Rid grid, float width, float height);
/// Space between the outline and the child.
void Rborder_set_padding(Rid border, float left, float top, float right, float bottom);
/// Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background.
void Rborder_set_background(Rid border, float r, float g, float b, float a);
/// Outline width and color. Width 0 draws no outline (default).
void Rborder_set_outline(Rid border, float width, float r, float g, float b, float a);
void Rborder_set_corner_radius(Rid border, float top_left, float top_right, float bottom_right, float bottom_left);
/// Soft drop shadow behind the border. Blur 0 disables it (default).
void Rborder_set_shadow(Rid border, float blur, float offset_x, float offset_y);
/// What the border is made of. R_MATERIAL_GLASS turns it into a
/// panel of glass tinted by its background color (the alpha of the color
/// is the strength of the tint): floating tool bars, side bars, cards.
void Rborder_set_material(Rid border, RMaterial material);
/// Keeps the child at a fixed width / height ratio, as large as fits.
/// 0 disables it (default). The fixed, minimum and maximum sizes are set
/// with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
void Rsize_box_set_aspect_ratio(Rid size_box, float ratio);
void Rspacer_set_size(Rid spacer, float width, float height);
/// Direction in which children are stacked and scrolled. Default: R_VERTICAL.
void Rscroll_box_set_orientation(Rid scroll_box, ROrientation orientation);
/// R_TRUE also scrolls across the stacking direction when the content is too large.
void Rscroll_box_set_scroll_both(Rid scroll_box, int enabled);
void Rscroll_box_set_offset(Rid scroll_box, float x, float y);
void Rscroll_box_get_offset(Rid scroll_box, float* x, float* y);
void Rscroll_box_scroll_to_end(Rid scroll_box);
/// Scrolls every ScrollBox above the widget so that the widget is
/// visible. The library does it by itself for the focused widget when the
/// focus comes from Tab or Rwidget_focus, and for a text field above the
/// on-screen keyboard (Rwindow_get_keyboard_area).
void Rwidget_scroll_into_view(Rid widget);
/// R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them.
void Rsplitter_set_orientation(Rid splitter, ROrientation orientation);
void Rsplitter_set_min_pane_size(Rid splitter, float size);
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
Rid Rbackground_blur_create();
void Rbackground_blur_set_style(Rid blur, RBlurStyle style);
RBlurStyle Rbackground_blur_get_style(Rid blur);
/// How far what is behind goes out of focus, in logical units:
/// 4 softens, 20 hides the details, 60 leaves only colors. A negative
/// value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
void Rbackground_blur_set_radius(Rid blur, float radius);
float Rbackground_blur_get_radius(Rid blur);
/// Color laid over the blur; its alpha is how much of it. Without
/// one, R_BLUR_PLAIN has none and the other styles take theirs from the
/// theme (R_COLOR_PANEL).
void Rbackground_blur_set_tint(Rid blur, float r, float g, float b, float a);
/// Removes the tint given with Rbackground_blur_set_tint.
void Rbackground_blur_clear_tint(Rid blur);
/// Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style.
void Rbackground_blur_set_saturation(Rid blur, float saturation);
/// Fine grain over the blur, 0 = none .. 1. Negative = the one of the style.
void Rbackground_blur_set_grain(Rid blur, float grain);
void Rbackground_blur_set_corner_radius(Rid blur, float top_left, float top_right, float bottom_right, float bottom_left);
/// Space between the edge and the child.
void Rbackground_blur_set_padding(Rid blur, float left, float top, float right, float bottom);
/// Soft shadow under the panel; blur 0 = none (default).
void Rbackground_blur_set_shadow(Rid blur, float shadow_blur);
void Rswitcher_set_index(Rid switcher, int index);
int Rswitcher_get_index(Rid switcher);
/// Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
/// Returns: The index of the new tab, or -1.
int Rtab_view_add_tab(Rid tab_view, const(char)* title, Rid content);
void Rtab_view_set_active(Rid tab_view, int index);
int Rtab_view_get_active(Rid tab_view);
void Rtab_view_set_changed_callback(Rid tab_view, RTabChangedCallback callback, void* user_data);
/// Documents mode: the major tabs of an application (the level,
/// then one tab per open asset, as in Unreal): tabs on the left with an
/// icon and a close button (a middle click closes too), shrinking when
/// they do not fit, no slide between pages. XML: Documents="true".
void Rtab_view_set_documents(Rid tab_view, int documents);
int Rtab_view_get_tab_count(Rid tab_view);
/// The page of a tab, R_INVALID_ID if none.
Rid Rtab_view_get_tab(Rid tab_view, int index);
/// Index of the tab of a page, -1 if none.
int Rtab_view_find_tab(Rid tab_view, Rid content);
void Rtab_view_set_tab_title(Rid tab_view, Rid content, const(char)* title);
/// Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon.
void Rtab_view_set_tab_icon(Rid tab_view, Rid content, Rid texture, float u0, float v0, float u1, float v1, int tint);
/// R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default.
void Rtab_view_set_tab_closable(Rid tab_view, Rid content, int closable);
/// Shows the tab of a page (the changed callback is called).
void Rtab_view_show_tab(Rid tab_view, Rid content);
void Rtab_view_set_close_callback(Rid tab_view, RTabCloseCallback callback, void* user_data);
void Rexpander_set_title(Rid expander, const(char)* title);
const(char)* Rexpander_get_title(Rid expander);
void Rexpander_set_expanded(Rid expander, int expanded);
int Rexpander_is_expanded(Rid expander);
void Rexpander_set_changed_callback(Rid expander, RExpanderChangedCallback callback, void* user_data);
/// Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL.
void Rset_layout_direction(RDirection direction);
/// The direction the windows use now: R_DIRECTION_LTR or _RTL.
RDirection Rget_layout_direction();
/// Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL.
void Rwidget_set_direction(Rid widget, RDirection direction);
/// The direction the widget is laid out in: R_DIRECTION_LTR or _RTL.
RDirection Rwidget_get_direction(Rid widget);
/// Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text.
Rid Rlabel_create(const(char)* text);
/// Sets the text. '\n' starts a new line.
void Rlabel_set_text(Rid label, const(char)* text);
const(char)* Rlabel_get_text(Rid label);
/// R_INVALID_ID uses the theme font.
void Rlabel_set_font(Rid label, Rid font);
/// Font size in logical units. 0 uses R_METRIC_FONT_SIZE.
void Rlabel_set_text_size(Rid label, float size);
void Rlabel_set_text_align(Rid label, RTextAlign align_);
/// R_TRUE wraps the text on the width given by the parent.
void Rlabel_set_wrap(Rid label, int wrap);
/// Text color (R_COLOR_TEXT of this widget).
void Rlabel_set_color(Rid label, float r, float g, float b, float a);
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
void Rlabel_set_markdown(Rid label, int enabled);
int Rlabel_get_markdown(Rid label);
/// Markdown: draws the blocks of code whose language is "mermaid"
/// as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
/// they are shown as code. A diagram wider than the label is scaled down.
void Rlabel_set_mermaid(Rid label, int enabled);
int Rlabel_get_mermaid(Rid label);
/// Markdown: shows a floating copy button in the top-right corner
/// of fenced code blocks (on by default; CodeCopy="false" in XML turns it
/// off). Clicking it copies the raw code of the block to the clipboard.
void Rlabel_set_code_copy(Rid label, int enabled);
int Rlabel_get_code_copy(Rid label);
void Rlabel_set_link_callback(Rid label, RLabelLinkCallback callback, void* user_data);
/// The text of a Markdown label without its marks, as a reader sees it. Valid until the next call.
const(char)* Rlabel_get_plain_text(Rid label);
/// R_TRUE lets the user select the text of the label with the
/// mouse, as on a web page (Selectable="true" in XML): drag to select, a
/// double click selects a word, a triple click a paragraph, Shift + click
/// extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects
/// everything. A click elsewhere takes the selection away. Plain and
/// Markdown labels alike: a copy of a Markdown label is its text without
/// the marks, and its links are still clicked, not selected. The label
/// takes the mouse (what holds it no longer receives the clicks on it) and
/// the keyboard after a click; Tab passes it by. Default R_FALSE.
void Rlabel_set_selectable(Rid label, int selectable);
int Rlabel_get_selectable(Rid label);
/// The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call.
const(char)* Rlabel_get_selected_text(Rid label);
/// Selects the whole text of a selectable label.
void Rlabel_select_all(Rid label);
void Rlabel_clear_selection(Rid label);
/// Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text.
Rid Rbutton_create(const(char)* text);
/// Sets the content of the button to a label. A button can instead
/// hold any single child widget (Rwidget_add_child), e.g. an HBox with an icon.
void Rbutton_set_text(Rid button, const(char)* text);
void Rbutton_set_style(Rid button, RButtonStyle style);
void Rbutton_set_clicked_callback(Rid button, RButtonClickedCallback callback, void* user_data);
Rid Rcheckbox_create(const(char)* text);
void Rcheckbox_set_text(Rid checkbox, const(char)* text);
const(char)* Rcheckbox_get_text(Rid checkbox);
void Rcheckbox_set_checked(Rid checkbox, int checked);
int Rcheckbox_is_checked(Rid checkbox);
void Rcheckbox_set_style(Rid checkbox, RCheckboxStyle style);
void Rcheckbox_set_changed_callback(Rid checkbox, RCheckboxChangedCallback callback, void* user_data);
void Rslider_set_range(Rid slider, float minimum, float maximum);
void Rslider_set_value(Rid slider, float value);
float Rslider_get_value(Rid slider);
/// The range given with Rslider_set_range and the step (NULL for what is not wanted).
void Rslider_get_range(Rid slider, float* minimum, float* maximum, float* step);
/// Snaps the value to multiples of `step`. 0 = continuous (default).
void Rslider_set_step(Rid slider, float step);
void Rslider_set_orientation(Rid slider, ROrientation orientation);
void Rslider_set_changed_callback(Rid slider, RSliderChangedCallback callback, void* user_data);
/// Progress between 0 and 1.
void Rprogress_bar_set_value(Rid progress_bar, float value);
float Rprogress_bar_get_value(Rid progress_bar);
void Rimage_set_texture(Rid image, Rid texture);
/// Color the image is multiplied by (white by default). An SVG in
/// currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
/// the text around it until a tint is given; then in the tint. XML: Tint.
void Rimage_set_tint_color(Rid image, float r, float g, float b, float a);
/// R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText.
void Rimage_set_tint_text(Rid image, int enabled);
void Rimage_set_stretch(Rid image, RStretch stretch);
/// Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1.
void Rimage_set_region(Rid image, float min_u, float min_v, float max_u, float max_v);
void Rimage_set_corner_radius(Rid image, float radius);
/// R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more).
int Rimage_is_animated(Rid image);
/// Returns: The frames of its animation; 1 for a still image, 0 without a texture.
int Rimage_get_frame_count(Rid image);
/// Returns: The seconds one play of its animation lasts (0 for a still image).
double Rimage_get_duration(Rid image);
/// Returns: The seconds a frame of its animation is shown (0 for a frame that does not exist).
double Rimage_get_frame_delay(Rid image, int frame);
/// Plays the animation from the frame it is on (from the first
/// again when it had finished). An Image plays as soon as it is given an
/// animated texture, unless XML says Animate="false".
void Rimage_play(Rid image);
/// Stops the animation on the frame it is on.
void Rimage_pause(Rid image);
/// Stops the animation and shows its first frame.
void Rimage_stop(Rid image);
int Rimage_is_playing(Rid image);
/// Shows a frame (from 0), playing on from it if it plays.
void Rimage_set_frame(Rid image, int frame);
int Rimage_get_frame(Rid image);
/// How many times the animation plays before it stops on its last
/// frame: 0 forever, -1 what the file says (the default). XML: Loop
/// (a number; also Forever, Once).
void Rimage_set_loop_count(Rid image, int count);
/// Returns: The plays of the animation (0: forever), the file's unless it was set.
int Rimage_get_loop_count(Rid image);
void Rimage_set_finished_callback(Rid image, RImageFinishedCallback callback, void* user_data);
/// A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file).
Rid Rlottie_view_create();
/// Loads a Lottie file (.json) and plays it from its start unless
/// autoplay is off. XML: Source (relative to the XML file).
/// Returns: R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
int Rlottie_view_load_file(Rid view, const(char)* path);
/// Loads a Lottie animation held in memory (the JSON text, `size` bytes). Returns: R_FALSE as Rlottie_view_load_file.
int Rlottie_view_load_data(Rid view, const(void)* data, size_t size);
/// R_TRUE when the view holds an animation.
int Rlottie_view_is_loaded(Rid view);
/// Returns: Why the last load failed (with the byte of the JSON where it went wrong), or "".
const(char)* Rlottie_view_get_error(Rid view);
/// Returns: The name the file gives the animation ("nm"), or "".
const(char)* Rlottie_view_get_name(Rid view);
/// Plays from the frame it is on (from the start of its segment again when it had completed).
void Rlottie_view_play(Rid view);
/// Stops on the frame it is on.
void Rlottie_view_pause(Rid view);
/// Stops and goes back to the start of its segment (its end, played backwards).
void Rlottie_view_stop(Rid view);
int Rlottie_view_is_playing(Rid view);
/// R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay.
void Rlottie_view_set_autoplay(Rid view, int autoplay);
/// Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame.
void Rlottie_view_set_frame(Rid view, double frame);
double Rlottie_view_get_frame(Rid view);
/// Shows the frame at `progress` (0..1) of its segment. XML: Progress.
void Rlottie_view_set_progress(Rid view, double progress);
double Rlottie_view_get_progress(Rid view);
/// R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop.
void Rlottie_view_set_loop(Rid view, int loop);
int Rlottie_view_get_loop(Rid view);
/// Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed.
void Rlottie_view_set_speed(Rid view, float speed);
float Rlottie_view_get_speed(Rid view);
/// Plays only the frames from `from_frame` to `to_frame` (an intro,
/// then a loop of its middle). `to_frame` <= `from_frame` plays the whole
/// animation again. XML: Segment="from, to".
void Rlottie_view_set_segment(Rid view, double from_frame, double to_frame);
void Rlottie_view_get_segment(Rid view, double* from_frame, double* to_frame);
/// Returns: The frames of the animation (its end frame); 0 without an animation.
double Rlottie_view_get_frame_count(Rid view);
/// Returns: The frames per second of the animation.
float Rlottie_view_get_frame_rate(Rid view);
/// Returns: The seconds one play of the whole animation lasts at speed 1.
double Rlottie_view_get_duration(Rid view);
/// The size of the animation, in its units (the size the view asks for unless it is given one).
void Rlottie_view_get_size(Rid view, float* width, float* height);
/// How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch.
void Rlottie_view_set_stretch(Rid view, RStretch stretch);
void Rlottie_view_set_callback(Rid view, RLottieCallback callback, void* user_data);
/// Draws a frame of its animation into tightly packed RGBA8 pixels,
/// fitted in `width` x `height` (at most 4096 each), whatever the view
/// shows: a texture of the application, a test.
/// Returns: The pixels, to release with Rpixels_free; NULL without an animation.
ubyte* Rlottie_view_render(Rid view, double frame, int width, int height);
/// Draws a frame of a Lottie animation held in memory into tightly
/// packed RGBA8 pixels, fitted in `width` x `height`, without a widget.
/// Thread-safe.
/// Returns: The pixels, to release with Rpixels_free; NULL when the data is not a Lottie animation.
ubyte* Rlottie_render(const(void)* data, size_t size, double frame, int width, int height);
/// Reads what a Lottie animation held in memory is: its size, its
/// frames per second and its frames. Each pointer may be NULL. Thread-safe.
/// Returns: R_FALSE when the data is not a Lottie animation.
int Rlottie_get_info(const(void)* data, size_t size, float* width, float* height, float* frame_rate, double* frame_count);
void Rtext_input_set_text(Rid text_input, const(char)* text);
const(char)* Rtext_input_get_text(Rid text_input);
/// Dimmed text shown while the input is empty.
void Rtext_input_set_placeholder(Rid text_input, const(char)* text);
void Rtext_input_set_password(Rid text_input, int password);
int Rtext_input_is_password(Rid text_input);
int Rtext_input_is_read_only(Rid text_input);
void Rtext_input_set_read_only(Rid text_input, int read_only);
/// Maximum number of characters. 0 = no limit (default).
void Rtext_input_set_max_length(Rid text_input, int max_length);
void Rtext_input_select_all(Rid text_input);
/// What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT.
void Rtext_input_set_input_type(Rid text_input, RTextInputType type);
RTextInputType Rtext_input_get_input_type(Rid text_input);
/// The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT.
void Rtext_input_set_return_key(Rid text_input, RReturnKey key);
RReturnKey Rtext_input_get_return_key(Rid text_input);
/// Called on every edit.
void Rtext_input_set_changed_callback(Rid text_input, RTextChangedCallback callback, void* user_data);
/// Called when Enter is pressed. This also fires the action of the widget.
void Rtext_input_set_committed_callback(Rid text_input, RTextChangedCallback callback, void* user_data);
/// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
/// a right click on one offers corrections (see SPELL CHECKING). Off by
/// default. A password is never checked.
void Rtext_input_set_spell_check(Rid text_input, int enabled);
int Rtext_input_get_spell_check(Rid text_input);
/// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
void Rtext_input_set_spell_language(Rid text_input, const(char)* language);
/// R_TRUE when the system has a spell checker that Raven can use.
int Rspell_is_supported();
/// The languages the checker has dictionaries for.
int Rspell_get_language_count();
const(char)* Rspell_get_language_at(int index);
/// The language used when a widget or a call gives none. NULL
/// follows the locale again.
/// Returns: R_FALSE when the checker has no dictionary for it (the default
/// of the system is then used).
int Rspell_set_language(const(char)* language);
/// The code of the language used by default, as the checker names it; "" when there is no checker.
const(char)* Rspell_get_language();
/// Checks a text. `language` NULL: the default.
/// Returns: The number of misspelled words, read with Rspell_get_misspelling.
int Rspell_check(const(char)* text, const(char)* language);
/// A misspelled word found by the last Rspell_check: bytes [start, end) of its text.
int Rspell_get_misspelling(int index, int* start, int* end);
/// Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion.
int Rspell_suggest(const(char)* word, const(char)* language);
/// A correction found by the last Rspell_suggest; valid until the next call.
const(char)* Rspell_get_suggestion(int index);
/// Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session).
void Rspell_learn(const(char)* word, const(char)* language);
/// The word is no longer a misspelling, in every language, until the application quits.
void Rspell_ignore(const(char)* word);
void Rspin_box_set_range(Rid spin_box, double minimum, double maximum);
void Rspin_box_set_value(Rid spin_box, double value);
double Rspin_box_get_value(Rid spin_box);
/// The range and the step (NULL for what is not wanted).
void Rspin_box_get_range(Rid spin_box, double* minimum, double* maximum, double* step);
void Rspin_box_set_step(Rid spin_box, double step);
/// Digits shown after the decimal point. Default: 2.
void Rspin_box_set_decimals(Rid spin_box, int decimals);
/// Step buttons in the looks of Raven too: a down button at the left
/// end and an up button at the right end, the value between them (XML
/// `Buttons="True"`). A click steps once; holding a button repeats its step.
/// The platform looks (Windows, GNOME, macOS) always draw their own buttons.
/// Default: R_FALSE (drag to scrub, arrows / wheel to step).
void Rspin_box_set_buttons(Rid spin_box, int buttons);
int Rspin_box_get_buttons(Rid spin_box);
void Rspin_box_set_changed_callback(Rid spin_box, RSpinBoxChangedCallback callback, void* user_data);
/// Returns: The index of the new item.
int Rcombo_box_add_item(Rid combo_box, const(char)* text);
void Rcombo_box_clear_items(Rid combo_box);
int Rcombo_box_get_item_count(Rid combo_box);
const(char)* Rcombo_box_get_item_text(Rid combo_box, int index);
/// Selects an item. -1 selects nothing.
void Rcombo_box_set_selected(Rid combo_box, int index);
int Rcombo_box_get_selected(Rid combo_box);
void Rcombo_box_set_changed_callback(Rid combo_box, RComboBoxChangedCallback callback, void* user_data);
/// R_TRUE: the combo box is a text field with its list: the user
/// may type a text that is not one of the items (Editable="true"). The text
/// is Rcombo_box_get_text; choosing an item puts its text there. A typed
/// text equal to an item selects it, any other selects nothing (-1).
void Rcombo_box_set_editable(Rid combo_box, int editable);
int Rcombo_box_is_editable(Rid combo_box);
/// R_TRUE: typing in the combo box filters its list (Searchable="true"):
/// the items that contain what was typed, without regard to case or
/// accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
/// matches. Up and Down move in the list, Enter chooses, Escape closes it.
/// A searchable combo box that is not editable comes back to the item
/// chosen when nothing is.
void Rcombo_box_set_searchable(Rid combo_box, int searchable);
int Rcombo_box_is_searchable(Rid combo_box);
/// The text shown: what was typed in an editable combo box, else the text of the selected item ("" for none).
const(char)* Rcombo_box_get_text(Rid combo_box);
/// Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text.
void Rcombo_box_set_text(Rid combo_box, const(char)* text);
void Rcombo_box_set_text_changed_callback(Rid combo_box, RComboBoxTextCallback callback, void* user_data);
/// Opens (R_TRUE) or closes the list.
void Rcombo_box_set_open(Rid combo_box, int open);
int Rcombo_box_is_open(Rid combo_box);
/// R_HORIZONTAL draws a horizontal line (default).
void Rseparator_set_orientation(Rid separator, ROrientation orientation);
/// Returns: The index of the new item.
int Rlist_view_add_item(Rid list_view, const(char)* text);
void Rlist_view_set_item_text(Rid list_view, int index, const(char)* text);
const(char)* Rlist_view_get_item_text(Rid list_view, int index);
void Rlist_view_remove_item(Rid list_view, int index);
void Rlist_view_clear_items(Rid list_view);
int Rlist_view_get_item_count(Rid list_view);
void Rlist_view_set_virtual_items(Rid list_view, int count, RListItemTextCallback callback, void* user_data);
void Rlist_view_set_item_color_callback(Rid list_view, RListItemColorCallback callback, void* user_data);
/// Selects a row. -1 selects nothing.
void Rlist_view_set_selected(Rid list_view, int index);
int Rlist_view_get_selected(Rid list_view);
void Rlist_view_scroll_to_item(Rid list_view, int index);
void Rlist_view_set_selection_changed_callback(Rid list_view, RListEventCallback callback, void* user_data);
/// Called on double click or Enter. This also fires the action of the widget.
void Rlist_view_set_activated_callback(Rid list_view, RListEventCallback callback, void* user_data);
/// Adds an item.
/// parent_item Item to add under, or R_INVALID_ID for a top-level item.
/// Returns: The handle of the new item.
Rid Rtree_view_add_item(Rid tree_view, Rid parent_item, const(char)* text);
/// Deletes an item and its descendants.
void Rtree_item_destroy(Rid item);
void Rtree_view_clear_items(Rid tree_view);
int Rtree_item_is_valid(Rid item);
void Rtree_item_set_text(Rid item, const(char)* text);
const(char)* Rtree_item_get_text(Rid item);
void Rtree_item_set_expanded(Rid item, int expanded);
int Rtree_item_is_expanded(Rid item);
void Rtree_item_set_user_handle(Rid item, void* handle);
void* Rtree_item_get_user_handle(Rid item);
/// Top-level items of a tree.
int Rtree_view_get_item_count(Rid tree_view);
Rid Rtree_view_get_item(Rid tree_view, int index);
/// Returns: The parent item, or R_INVALID_ID for a top-level item.
Rid Rtree_item_get_parent(Rid item);
int Rtree_item_get_child_count(Rid item);
Rid Rtree_item_get_child(Rid item, int index);
/// Selects an item. R_INVALID_ID selects nothing.
void Rtree_view_set_selected_item(Rid tree_view, Rid item);
Rid Rtree_view_get_selected_item(Rid tree_view);
void Rtree_view_set_selection_changed_callback(Rid tree_view, RTreeEventCallback callback, void* user_data);
/// Called on double click or Enter. This also fires the action of the widget.
void Rtree_view_set_activated_callback(Rid tree_view, RTreeEventCallback callback, void* user_data);
/// Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
/// An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
void Rtree_item_set_icon(Rid item, Rid texture, float u0, float v0, float u1, float v1);
/// Color of the text of the item; alpha 0 goes back to the theme.
void Rtree_item_set_text_color(Rid item, float r, float g, float b, float a);
/// Several items can be selected: Ctrl + click adds or removes one,
/// Shift + click selects a range. The selection callback receives the item
/// clicked last (the primary one, Rtree_view_get_selected_item).
void Rtree_view_set_multi_select(Rid tree_view, int enabled);
void Rtree_item_set_selected(Rid item, int selected);
int Rtree_item_is_selected(Rid item);
void Rtree_view_clear_selection(Rid tree_view);
/// Selected items, top to bottom.
int Rtree_view_get_selection_count(Rid tree_view);
Rid Rtree_view_get_selection(Rid tree_view, int index);
void Rtree_view_scroll_to_item(Rid tree_view, Rid item);
void Rtree_view_set_context_callback(Rid tree_view, RTreeContextCallback callback, void* user_data);
/// Items can be dragged: the selection is given to Rdrag_begin with
/// this type and, as data, the handles of the items in decimal separated
/// by spaces. NULL: no drag (default).
void Rtree_view_set_drag_type(Rid tree_view, const(char)* type);
/// Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID.
Rid Rtree_view_get_item_at(Rid tree_view, float local_x, float local_y);
/// Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it.
void Rtree_view_set_drop_highlight(Rid tree_view, Rid item, int whole_tree);
/// The menu bar of the system. On macOS, the first MenuBar of a
/// window is shown in the bar at the top of the screen while the window is
/// the active one, after the menu of the application (About, Hide, Quit);
/// it then takes no room in the window. Its shortcuts are those of the
/// system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
/// drawn in the window. On by default; R_FALSE keeps it in the window
/// everywhere. In XML: <MenuBar Native="false">.
void Rmenu_bar_set_native(Rid menu_bar, int native);
/// Returns: R_TRUE while the menu bar is shown by the system instead of the window.
int Rmenu_bar_is_native(Rid menu_bar);
/// Creates a menu inside a menu bar or as a sub-menu of another menu.
Rid Rmenu_add_menu(Rid menu_bar_or_menu, const(char)* title);
void Rmenu_set_title(Rid menu, const(char)* title);
Rid Rmenu_add_item(Rid menu, const(char)* text);
Rid Rmenu_add_separator(Rid menu);
/// A noninteractive caption row, skipped by keyboard navigation.
Rid Rmenu_add_header(Rid menu, const(char)* text);
/// A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars.
Rid Rmenu_bar_add_divider(Rid menu_bar);
/// Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars.
void Rmenu_set_title_color(Rid menu, float r, float g, float b, float a);
void Rmenu_item_set_text(Rid item, const(char)* text);
const(char)* Rmenu_item_get_text(Rid item);
/// Shows a shortcut next to the item and triggers the item when the
/// keys are pressed in the window of its menu bar.
void Rmenu_item_set_shortcut(Rid item, RKey key, uint modifiers);
/// Display-only shortcut hint; copied, never binds a key. Overrides
/// the formatted shortcut without changing its binding. NULL restores the
/// formatted shortcut; an empty string hides it. XML: ShortcutText.
void Rmenu_item_set_shortcut_text(Rid item, const(char)* text);
void Rmenu_item_set_checkable(Rid item, int checkable);
void Rmenu_item_set_checked(Rid item, int checked);
/// Icon drawn before the text of a menu item (after the check mark column).
/// texture R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture.
/// tint    R_TRUE: the texture is a mask drawn in the text color (monochrome icons).
///                An SVG in currentColor (Ricon_get) always is. XML: Icon.
void Rmenu_item_set_icon(Rid item, Rid texture, float u0, float v0, float u1, float v1, int tint);
int Rmenu_item_is_checked(Rid item);
void Rmenu_item_set_clicked_callback(Rid item, RMenuItemClickedCallback callback, void* user_data);
/// Opens a menu as a popup at a position of the window (logical units).
void Rmenu_open(Rid menu, Rid window, float x, float y);
/// Closes every open menu and popup of the window.
void Rwindow_close_popups(Rid window);
/// Gives the tiles: `count` of them, described by `callback`. The selection is cleared.
void Rtile_view_set_items(Rid tile_view, int count, RTileItemCallback callback, void* user_data);
/// Draws the tiles again (their description changed, not their number).
void Rtile_view_refresh(Rid tile_view);
int Rtile_view_get_count(Rid tile_view);
/// Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64.
void Rtile_view_set_tile_size(Rid tile_view, float width, float height, float icon_size);
void Rtile_view_set_empty_text(Rid tile_view, const(char)* text);
/// Layout="Rows": width of the box the icon is drawn in (its height is the
/// icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
void Rtile_view_set_icon_width(Rid tile_view, float width);
/// `count` sections, described by `callback`, all unfolded. Rtile_view_set_items removes them: give them after the tiles.
void Rtile_view_set_sections(Rid tile_view, int count, RTileSectionCallback callback, void* user_data);
int Rtile_view_get_section_count(Rid tile_view);
/// The section of a tile, or -1 (before the first section).
int Rtile_view_get_section_of(Rid tile_view, int index);
/// Folds or unfolds a section (the toggled callback is not called).
void Rtile_view_set_section_folded(Rid tile_view, int section, int folded);
int Rtile_view_is_section_folded(Rid tile_view, int section);
/// The section whose header is at a point relative to the widget, or -1.
int Rtile_view_get_section_at(Rid tile_view, float local_x, float local_y);
/// Called when the user folds or unfolds a section (`index`: the section).
void Rtile_view_set_section_toggled_callback(Rid tile_view, RTileEventCallback callback, void* user_data);
void Rtile_view_set_selected(Rid tile_view, int index, int selected);
int Rtile_view_is_selected(Rid tile_view, int index);
void Rtile_view_clear_selection(Rid tile_view);
void Rtile_view_select_only(Rid tile_view, int index);
/// The tile clicked last, or -1.
int Rtile_view_get_current(Rid tile_view);
int Rtile_view_get_selection_count(Rid tile_view);
/// Index of the nth selected tile, in order.
int Rtile_view_get_selection(Rid tile_view, int nth);
void Rtile_view_scroll_to(Rid tile_view, int index);
/// Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1.
int Rtile_view_get_item_at(Rid tile_view, float local_x, float local_y);
/// Highlights the tile a drop would go to; -1 removes it.
void Rtile_view_set_drop_highlight(Rid tile_view, int index);
/// Tiles can be dragged: the selected tiles are given to Rdrag_begin
/// with this type and, as data, their indices separated by spaces.
void Rtile_view_set_drag_type(Rid tile_view, const(char)* type);
void Rtile_view_set_drag_data_callback(Rid tile_view, RTileDragDataCallback callback, void* user_data);
/// Tiles can be dragged out of the window, to other applications:
/// when the user starts dragging the selected tiles (`index` is the one
/// under the pointer), the callback gives their data by calling
/// Rdrag_begin_external (the pictures, the files they stand for...), and
/// Rdrag_set_image. With a drag type too (Rtile_view_set_drag_type), the
/// drag first goes to the drop targets of the window and only leaves it
/// with the pointer. NULL: the tiles stay in the application (default).
void Rtile_view_set_drag_out_callback(Rid tile_view, RTileEventCallback callback, void* user_data);
void Rtile_view_set_selection_changed_callback(Rid tile_view, RTileEventCallback callback, void* user_data);
void Rtile_view_set_activated_callback(Rid tile_view, RTileEventCallback callback, void* user_data);
void Rtile_view_set_context_callback(Rid tile_view, RTileContextCallback callback, void* user_data);
/// Adds a column.
/// width Width in logical units; 0 or less gives the default (120).
/// Returns: The index of the column. The stored rows get an empty cell in it.
int Rtable_add_column(Rid table, const(char)* header, float width);
int Rtable_get_column_count(Rid table);
/// Removes the columns and the stored rows.
void Rtable_clear_columns(Rid table);
void Rtable_set_column_header(Rid table, int column, const(char)* header);
const(char)* Rtable_get_column_header(Rid table, int column);
void Rtable_set_column_width(Rid table, int column, float width);
/// The width the column has on screen (a filling column takes more than its width).
float Rtable_get_column_width(Rid table, int column);
/// > 0: the column takes this share of the room the others leave; 0: its width only.
void Rtable_set_column_fill(Rid table, int column, float fill);
/// R_FALSE: a click on the header does not sort (default R_TRUE).
void Rtable_set_column_sortable(Rid table, int column, int sortable);
/// Where the texts sit in the cells: 0 left, 0.5 center, 1 right.
void Rtable_set_column_align(Rid table, int column, float align_);
/// Adds a row.
/// cells The texts of the cells, separated by '|' ("Ada|36|London"),
///              or NULL for an empty row; Rtable_set_cell gives a text holding a '|'.
/// Returns: The index of the row.
int Rtable_add_row(Rid table, const(char)* cells);
void Rtable_set_cell(Rid table, int row, int column, const(char)* text);
const(char)* Rtable_get_cell(Rid table, int row, int column);
void Rtable_remove_row(Rid table, int row);
void Rtable_clear_rows(Rid table);
int Rtable_get_row_count(Rid table);
void Rtable_set_virtual_rows(Rid table, int count, RTableCellTextCallback callback, void* user_data);
void Rtable_set_cell_color_callback(Rid table, RTableCellColorCallback callback, void* user_data);
/// Stored rows: a fixed text color; column -1 colors the row; cells override it.
/// Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
void Rtable_set_cell_text_color(Rid table, int row, int column, float r, float g, float b, float a);
/// Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE).
void Rtable_set_multi_select(Rid table, int enabled);
/// Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
/// Going to single keeps the selected row, going to none clears the selection.
void Rtable_set_selection_mode(Rid table, RTableSelectionMode mode);
RTableSelectionMode Rtable_get_selection_mode(Rid table);
void Rtable_set_row_selected(Rid table, int row, int selected);
int Rtable_is_row_selected(Rid table, int row);
/// Selects (`selected` R_TRUE) or deselects the rows first..last, both
/// included, keeping the others: multiple selection only (in single
/// selection, selecting a range selects `last`).
void Rtable_select_range(Rid table, int first, int last, int selected);
/// Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes.
void Rtable_select_all(Rid table);
void Rtable_clear_selection(Rid table);
int Rtable_get_selection_count(Rid table);
/// Selected row at index, top to bottom; -1 outside the selection.
int Rtable_get_selection(Rid table, int index);
/// The selection as runs of consecutive rows, top to bottom: the
/// fast way to go through a large selection (select all of a million rows
/// is one range).
int Rtable_get_selection_range_count(Rid table);
/// The rows first..last (both included) of a range of the selection. Returns: R_FALSE outside the ranges.
int Rtable_get_selection_range(Rid table, int index, int* first, int* last);
/// Replaces the selection with one row. -1 selects nothing, including in multi-select mode.
void Rtable_set_selected(Rid table, int row);
/// The selected row (-1: none). In multiple selection, the one
/// selected last, or else the first one; the selection changed callback
/// receives it.
int Rtable_get_selected(Rid table);
/// The row the keyboard is on: the selected row in single
/// selection; in multiple selection the row last clicked or reached with
/// the arrows, which Space toggles (it may be unselected). -1: none.
int Rtable_get_current_row(Rid table);
void Rtable_scroll_to_row(Rid table, int row);
/// Sorts by a column (stored rows are moved); -1 shows no sorted column.
void Rtable_sort(Rid table, int column, int descending);
int Rtable_get_sort_column(Rid table);
int Rtable_is_sort_descending(Rid table);
void Rtable_set_header_visible(Rid table, int visible);
void Rtable_set_grid_lines(Rid table, int visible);
/// Every other row a little darker.
void Rtable_set_striped(Rid table, int striped);
void Rtable_set_selection_changed_callback(Rid table, RTableEventCallback callback, void* user_data);
/// Called on double click or Enter. This also fires the action of the widget.
void Rtable_set_activated_callback(Rid table, RTableEventCallback callback, void* user_data);
void Rtable_set_sort_callback(Rid table, RTableSortCallback callback, void* user_data);
/// R_TRUE: the cells of the column are edited in place by the user (default R_FALSE).
void Rtable_set_column_editable(Rid table, int column, int editable);
int Rtable_is_column_editable(Rid table, int column);
void Rtable_set_cell_edited_callback(Rid table, RTableCellEditedCallback callback, void* user_data);
/// Opens the editor on a cell, its text selected, as F2 does (the
/// row is selected and scrolled into view). Any column can be edited this
/// way, editable or not. Returns: R_TRUE when the editor is open.
int Rtable_edit_cell(Rid table, int row, int column);
int Rtable_is_editing(Rid table);
/// Closes the editor: `commit` R_TRUE keeps the text (through the
/// cell edited callback), R_FALSE forgets it. Returns: R_FALSE when the text
/// was refused (the editor then stays open), R_TRUE otherwise.
int Rtable_end_edit(Rid table, int commit);
/// The first `count` columns stay in place when the table scrolls
/// sideways; a thin shadow marks where the others pass under them. 0 (the
/// default): every column scrolls.
void Rtable_set_frozen_columns(Rid table, int count);
int Rtable_get_frozen_columns(Rid table);
/// Text (default), check box or progress bar: how the cells of the
/// column are drawn from their texts. A check column is made editable (the
/// user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
/// only) and centered. For anything else, a cell color callback and the
/// texts are what the table offers: it draws no other widget in its cells.
void Rtable_set_column_kind(Rid table, int column, RTableColumnKind kind);
RTableColumnKind Rtable_get_column_kind(Rid table, int column);
/// A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked.
int Rtable_is_cell_checked(Rid table, int row, int column);
/// Stored rows: writes "1" or "0" in the cell (no callback is called).
void Rtable_set_cell_checked(Rid table, int row, int column, int checked);
/// Adds a node at the end of the children of `parent` (0: the top
/// level), with its cells separated by '|' as in Rtable_add_row (NULL:
/// empty). Returns: The number naming the node (> 0), or 0 on error.
int Rtree_table_add_node(Rid tree_table, int parent, const(char)* cells);
/// Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last).
int Rtree_table_insert_node(Rid tree_table, int parent, int index, const(char)* cells);
/// Removes a node and every node under it.
void Rtree_table_remove_node(Rid tree_table, int node);
/// Moves a node, with its subtree, among the children of `parent` at
/// `index` (-1: last). A node cannot go under itself. Returns: R_TRUE when moved.
int Rtree_table_move_node(Rid tree_table, int node, int parent, int index);
/// R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown.
int Rtree_table_is_node_valid(Rid tree_table, int node);
/// Stored nodes, shown or not (the root not counted).
int Rtree_table_get_node_count(Rid tree_table);
/// The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown.
int Rtree_table_get_parent(Rid tree_table, int node);
/// Children of a node (0: the top-level nodes). Virtual: asks the application.
int Rtree_table_get_child_count(Rid tree_table, int node);
/// The child of a node at `index`, or 0. Virtual: asks the application.
int Rtree_table_get_child(Rid tree_table, int node, int index);
/// Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown.
int Rtree_table_get_depth(Rid tree_table, int node);
/// The text of a cell of a stored node, shown or not.
void Rtree_table_set_node_cell(Rid tree_table, int node, int column, const(char)* text);
/// The text of a cell of a node (virtual: asks the application). "" for none.
const(char)* Rtree_table_get_node_cell(Rid tree_table, int node, int column);
/// An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none.
void Rtree_table_set_node_icon(Rid tree_table, int node, Rid texture);
Rid Rtree_table_get_node_icon(Rid tree_table, int node);
/// A stored node shows a chevron before it has children
/// (HasChildren="true"): opening it calls the expanded callback, where the
/// application adds them (now, or later when they are loaded).
void Rtree_table_set_node_has_children(Rid tree_table, int node, int has_children);
/// Opens or closes a node (a node inside a closed one keeps the state it is given).
void Rtree_table_set_expanded(Rid tree_table, int node, int expanded);
int Rtree_table_is_expanded(Rid tree_table, int node);
/// Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it.
void Rtree_table_expand_all(Rid tree_table, int node);
/// Closes a node and every node under it (0: the whole tree).
void Rtree_table_collapse_all(Rid tree_table, int node);
/// The node shown at a row, 0 for none.
int Rtree_table_get_row_node(Rid tree_table, int row);
/// The row a node is shown at, -1 when it is inside a closed node (or does not exist).
int Rtree_table_get_node_row(Rid tree_table, int node);
/// Opens the parents of a stored node and scrolls to it.
void Rtree_table_reveal_node(Rid tree_table, int node);
/// Reveals a node and makes it the selection (0: none); the selection callback is not called.
void Rtree_table_select_node(Rid tree_table, int node);
/// The node of the selected row (the last one clicked in multiple selection), 0 for none.
int Rtree_table_get_selected_node(Rid tree_table);
/// Called when the user or the application opens or closes a node (lazy loading).
void Rtree_table_set_expanded_callback(Rid tree_table, RTreeTableExpandCallback callback, void* user_data);
/// Makes the tree virtual: the stored nodes are removed and the
/// application gives the tree with the callbacks, asked for the rows
/// drawn only. `has_children` may be NULL (the count is asked then).
/// `child_count` NULL makes the tree stored again, empty.
void Rtree_table_set_virtual(Rid tree_table, RTreeTableChildCountCallback child_count, RTreeTableChildCallback child, RTreeTableHasChildrenCallback has_children, RTreeTableNodeTextCallback cell_text, void* user_data);
/// Virtual tree: the icons of the nodes.
void Rtree_table_set_icon_callback(Rid tree_table, RTreeTableNodeIconCallback callback, void* user_data);
/// Virtual tree: the children of `node` changed (0: anything, after a
/// sort for instance). Their counts are asked again; the nodes that were
/// open stay open, found again by their numbers.
void Rtree_table_refresh(Rid tree_table, int node);
/// Vertical lines that join the children of a node (GuideLines="true").
void Rtree_table_set_guide_lines(Rid tree_table, int visible);
int Rtree_table_get_guide_lines(Rid tree_table);
/// Typing the first letters of a name goes to it (TypeSearch, on by default).
void Rtree_table_set_type_search(Rid tree_table, int enabled);
/// Sets the date (today when the picker is created). An invalid date is refused.
void Rdate_picker_set_date(Rid date_picker, int year, int month, int day);
void Rdate_picker_get_date(Rid date_picker, int* year, int* month, int* day);
/// The earliest and the latest dates that can be chosen; 0 for year leaves that side open.
void Rdate_picker_set_range(Rid date_picker, int min_year, int min_month, int min_day, int max_year, int max_month, int max_day);
/// 0 = Sunday (default), 1 = Monday...
void Rdate_picker_set_first_day_of_week(Rid date_picker, int day);
/// How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
/// of the month), MMM (its first three letters), dddd (the name of the day),
/// ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
void Rdate_picker_set_format(Rid date_picker, const(char)* format);
/// The date as the field shows it (valid until the next call).
const(char)* Rdate_picker_get_text(Rid date_picker);
/// Opens or closes the calendar.
void Rdate_picker_set_open(Rid date_picker, int open);
int Rdate_picker_is_open(Rid date_picker);
void Rdate_picker_set_changed_callback(Rid date_picker, RDateChangedCallback callback, void* user_data);
/// The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML.
void Rdate_picker_set_time_zone(Rid date_picker, const(char)* zone);
const(char)* Rdate_picker_get_time_zone(Rid date_picker);
/// Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker.
void Rdate_picker_set_instant(Rid date_picker, double utc);
/// The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to).
double Rdate_picker_get_instant(Rid date_picker);
/// One date (default) or a range of two. In the range mode the field
/// shows "first – last" in the Format of the picker (the placeholder while
/// there is no range) and the calendar shows two months unless
/// Rdate_picker_set_month_count says another number.
void Rdate_picker_set_selection_mode(Rid date_picker, RDateSelectionMode mode);
RDateSelectionMode Rdate_picker_get_selection_mode(Rid date_picker);
/// Sets the range (no callback is called): the ends are swapped if the
/// first is the later, and kept inside the bounds of Rdate_picker_set_range.
/// The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
void Rdate_picker_set_selection(Rid date_picker, int start_year, int start_month, int start_day, int end_year, int end_month, int end_day);
/// The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL.
int Rdate_picker_get_selection(Rid date_picker, int* start_year, int* start_month, int* start_day, int* end_year, int* end_month, int* end_day);
/// No range any more: the field shows its placeholder.
void Rdate_picker_clear_selection(Rid date_picker);
/// The range as instants of the time zone of the picker: the first
/// instant of the first day, and the first instant of the day after the
/// last one (an end excluded, so that the range holds its last day whole).
/// R_FALSE (and zeros) when there is no range.
int Rdate_picker_get_selection_instants(Rid date_picker, double* start_utc, double* end_utc);
void Rdate_picker_set_selection_callback(Rid date_picker, RDateSelectionCallback callback, void* user_data);
/// The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML.
void Rdate_picker_set_month_count(Rid date_picker, int months);
/// The months the calendar shows (the default resolved).
int Rdate_picker_get_month_count(Rid date_picker);
/// The fewest and the most days a range chosen by the user can have,
/// both ends counted (2 days = 1 night); 0: no limit. The days that would
/// break them cannot be clicked as the second end. MinDays, MaxDays in XML.
void Rdate_picker_set_selection_limits(Rid date_picker, int min_days, int max_days);
/// Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder).
void Rdate_picker_set_placeholder(Rid date_picker, const(char)* text);
/// Adds a preset to the column at the left of the calendar: a click
/// chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
/// in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
void Rdate_picker_add_preset(Rid date_picker, const(char)* label, int start_year, int start_month, int start_day, int end_year, int end_month, int end_day);
void Rdate_picker_clear_presets(Rid date_picker);
int Rdate_picker_get_preset_count(Rid date_picker);
void Rtime_picker_set_time(Rid time_picker, int hour, int minute, int second);
void Rtime_picker_get_time(Rid time_picker, int* hour, int* minute, int* second);
void Rtime_picker_set_seconds_visible(Rid time_picker, int visible);
/// Step of the minutes for the arrows and the wheel (default 1).
void Rtime_picker_set_minute_step(Rid time_picker, int step);
void Rtime_picker_set_changed_callback(Rid time_picker, RTimeChangedCallback callback, void* user_data);
/// 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML.
void Rtime_picker_set_clock(Rid time_picker, RClock clock);
RClock Rtime_picker_get_clock(Rid time_picker);
/// The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call).
const(char)* Rtime_picker_get_text(Rid time_picker);
/// The time zone of the time ("America/New_York", see
/// Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
/// unknown zone is refused. TimeZone="..." in XML.
void Rtime_picker_set_time_zone(Rid time_picker, const(char)* zone);
/// The zone set, "" for none.
const(char)* Rtime_picker_get_time_zone(Rid time_picker);
/// Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML.
void Rtime_picker_set_time_zone_visible(Rid time_picker, int visible);
/// The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML.
void Rtime_picker_set_date(Rid time_picker, int year, int month, int day);
void Rtime_picker_get_date(Rid time_picker, int* year, int* month, int* day);
/// Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time.
void Rtime_picker_set_instant(Rid time_picker, double utc);
/// The instant the day and the time are in the zone. A time the
/// clocks skipped is moved forward, a time they repeated is the first
/// (see Rtimezone_from_local).
double Rtime_picker_get_instant(Rid time_picker);
/// Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now.
void Rtoast_show(Rid toast, const(char)* text, double seconds);
/// Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is).
void Rtoast_show_kind(Rid toast, const(char)* text, RToastKind kind, double seconds);
/// Hides the newest message shown; the next one waiting comes.
void Rtoast_hide(Rid toast);
/// Hides every message, and forgets those waiting.
void Rtoast_clear(Rid toast);
int Rtoast_is_shown(Rid toast);
/// Returns: The messages shown and waiting.
int Rtoast_get_count(Rid toast);
/// Returns: The newest message shown (the last one, once hidden; the clicked one in the action callback).
const(char)* Rtoast_get_text(Rid toast);
void Rtoast_set_queue(Rid toast, RToastQueue queue);
RToastQueue Rtoast_get_queue(Rid toast);
/// How many messages a R_TOAST_STACK shows at once (default 3).
void Rtoast_set_max_visible(Rid toast, int count);
/// The kind of the next messages (and of the message shown, with R_TOAST_REPLACE).
void Rtoast_set_kind(Rid toast, RToastKind kind);
/// A button at the end of the next messages ("Undo"); NULL or "" removes it.
void Rtoast_set_action_text(Rid toast, const(char)* text);
void Rtoast_set_action_callback(Rid toast, RToastCallback callback, void* user_data);
/// Replaces the items: their texts separated by '|'.
void Rbreadcrumb_set_items(Rid breadcrumb, const(char)* items);
/// Returns: The index of the new item, at the end.
int Rbreadcrumb_add_item(Rid breadcrumb, const(char)* text);
/// Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked.
void Rbreadcrumb_truncate(Rid breadcrumb, int count);
int Rbreadcrumb_get_item_count(Rid breadcrumb);
const(char)* Rbreadcrumb_get_item_text(Rid breadcrumb, int index);
void Rbreadcrumb_set_clicked_callback(Rid breadcrumb, RBreadcrumbCallback callback, void* user_data);
/// The score, from 0 to the number of stars.
void Rrating_set_value(Rid rating, float value);
float Rrating_get_value(Rid rating);
/// Number of stars (default 5, at most 20).
void Rrating_set_max(Rid rating, int max);
int Rrating_get_max(Rid rating);
/// Half stars can be chosen (a whole star by default).
void Rrating_set_allow_half(Rid rating, int allow);
/// Shown only, the user cannot change it.
void Rrating_set_read_only(Rid rating, int read_only);
/// Size of a star (default 18).
void Rrating_set_star_size(Rid rating, float size);
void Rrating_set_changed_callback(Rid rating, RRatingChangedCallback callback, void* user_data);
void Rpagination_set_page_count(Rid pagination, int count);
int Rpagination_get_page_count(Rid pagination);
void Rpagination_set_page(Rid pagination, int page);
int Rpagination_get_page(Rid pagination);
/// Page numbers shown around the current one (default 1).
void Rpagination_set_siblings(Rid pagination, int siblings);
void Rpagination_set_changed_callback(Rid pagination, RPageChangedCallback callback, void* user_data);
void Rplot_set_title(Rid plot, const(char)* title);
const(char)* Rplot_get_title(Rid plot);
/// Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index.
int Rplot_add_series(Rid plot, const(char)* name);
void Rplot_remove_series(Rid plot, int series);
/// Removes every series and every drag line.
void Rplot_clear(Rid plot);
int Rplot_get_series_count(Rid plot);
void Rplot_set_series_name(Rid plot, int series, const(char)* name);
const(char)* Rplot_get_series_name(Rid plot, int series);
/// Replaces the points of a series with `count` points, copied.
/// x The X of the points, or NULL: 0, 1, 2...
/// y The Y of the points. NaN leaves a gap in the line.
void Rplot_set_series_data(Rid plot, int series, const(double)* x, const(double)* y, int count);
/// Adds points after those of a series (x NULL: numbered after the last one).
void Rplot_append_series_data(Rid plot, int series, const(double)* x, const(double)* y, int count);
/// Adds one point after those of a series.
void Rplot_add_point(Rid plot, int series, double x, double y);
void Rplot_clear_series_data(Rid plot, int series);
int Rplot_get_point_count(Rid plot, int series);
/// One point of a series. Returns R_FALSE when there is no such point.
int Rplot_get_point(Rid plot, int series, int index, double* x, double* y);
/// Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default).
void Rplot_set_series_max_points(Rid plot, int series, int max);
/// The color of a series (by default the next one of a palette of ten).
void Rplot_set_series_color(Rid plot, int series, float r, float g, float b, float a);
/// How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width).
void Rplot_set_series_line(Rid plot, int series, RPlotLine line, float width);
/// The mark on each point and its radius (default none, 4; size 0 keeps the size).
void Rplot_set_series_marker(Rid plot, int series, RPlotMarker marker, float size);
/// Filled markers (the default) or only their outline.
void Rplot_set_series_marker_filled(Rid plot, int series, int filled);
/// Draws the line in steps: along at the height of a point, then up or down to the next.
void Rplot_set_series_step(Rid plot, int series, int step);
/// Shades the area between the line and zero, at this opacity (0: none, the default).
void Rplot_set_series_fill(Rid plot, int series, float opacity);
/// The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2.
void Rplot_set_series_axes(Rid plot, int series, RPlotAxis x_axis, RPlotAxis y_axis);
/// Shows or hides a series (the user does it with a click on its name in the legend).
void Rplot_set_series_visible(Rid plot, int series, int visible);
int Rplot_is_series_visible(Rid plot, int series);
/// The name written along an axis.
void Rplot_set_axis_label(Rid plot, RPlotAxis axis, const(char)* label);
const(char)* Rplot_get_axis_label(Rid plot, RPlotAxis axis);
void Rplot_set_axis_scale(Rid plot, RPlotAxis axis, RPlotScale scale);
RPlotScale Rplot_get_axis_scale(Rid plot, RPlotAxis axis);
/// R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1).
void Rplot_set_axis_linear_threshold(Rid plot, RPlotAxis axis, double threshold);
/// Shows this range of an axis; the axis then stops following the data.
void Rplot_set_axis_range(Rid plot, RPlotAxis axis, double min, double max);
/// The range an axis shows now (after the user moved or zoomed it).
void Rplot_get_axis_range(Rid plot, RPlotAxis axis, double* min, double* max);
/// The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again).
void Rplot_set_axis_auto_fit(Rid plot, RPlotAxis axis, int auto_fit);
int Rplot_is_axis_auto_fit(Rid plot, RPlotAxis axis);
/// How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks.
void Rplot_set_axis_format(Rid plot, RPlotAxis axis, const(char)* format);
/// 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default).
void Rplot_set_axis_visible(Rid plot, RPlotAxis axis, int visible);
/// Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y).
void Rplot_set_axis_grid(Rid plot, RPlotAxis axis, int grid);
/// The values grow the other way (to the left, or down).
void Rplot_set_axis_inverted(Rid plot, RPlotAxis axis, int inverted);
/// The user cannot move or zoom this axis (the application still can).
void Rplot_set_axis_locked(Rid plot, RPlotAxis axis, int locked);
/// Fits every axis that is not locked to the data, and has them follow it again (what a double click does).
void Rplot_fit(Rid plot);
/// Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT).
void Rplot_set_legend(Rid plot, RPlotLegend legend);
/// Lines across the data through the pointer.
void Rplot_set_crosshair(Rid plot, int crosshair);
/// The coordinates of the pointer in a corner of the data (on by default).
void Rplot_set_mouse_text(Rid plot, int shown);
/// The values of the point under the pointer, written next to it (on by default).
void Rplot_set_tooltips(Rid plot, int shown);
/// Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data.
int Rplot_get_mouse_position(Rid plot, double* x, double* y);
/// Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner.
void Rplot_data_to_point(Rid plot, double x, double y, float* point_x, float* point_y);
/// The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner.
void Rplot_point_to_data(Rid plot, float point_x, float point_y, double* x, double* y);
/// Adds a line across the data that the user drags: vertical at an X
/// (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
/// Its value is written on it, after `label` (may be NULL). Returns its index.
int Rplot_add_drag_line(Rid plot, RPlotAxis axis, double value, const(char)* label);
void Rplot_remove_drag_line(Rid plot, int line);
int Rplot_get_drag_line_count(Rid plot);
void Rplot_set_drag_line_value(Rid plot, int line, double value);
double Rplot_get_drag_line_value(Rid plot, int line);
/// The color of a drag line (by default the accent of the theme).
void Rplot_set_drag_line_color(Rid plot, int line, float r, float g, float b, float a);
void Rplot_set_view_changed_callback(Rid plot, RPlotViewCallback callback, void* user_data);
void Rplot_set_drag_line_callback(Rid plot, RPlotDragLineCallback callback, void* user_data);
void Rplot_set_series_toggled_callback(Rid plot, RPlotSeriesCallback callback, void* user_data);
/// A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie).
Rid Rchart_create(RChartKind kind);
void Rchart_set_kind(Rid chart, RChartKind kind);
RChartKind Rchart_get_kind(Rid chart);
/// The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers).
void Rchart_set_title(Rid chart, const(char)* title);
const(char)* Rchart_get_title(Rid chart);
/// How the values are written (the gauge, the middle of a donut, what
/// the pointer shows): a printf format for one double with its unit, "%.0f%%",
/// "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
void Rchart_set_format(Rid chart, const(char)* format);
/// The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent).
void Rchart_set_color(Rid chart, float r, float g, float b, float a);
/// The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default).
void Rchart_set_legend(Rid chart, int shown);
/// Removes the slices, the bands, the grid and the values.
void Rchart_clear(Rid chart);
/// What is under the pointer: a slice, a point of a sparkline, or a
/// cell of a heatmap as row * columns + column; -1 for nothing.
int Rchart_get_hovered(Rid chart);
/// Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid.
int Rchart_add_slice(Rid chart, const(char)* label, double value);
void Rchart_remove_slice(Rid chart, int slice);
int Rchart_get_slice_count(Rid chart);
void Rchart_set_slice_value(Rid chart, int slice, double value);
double Rchart_get_slice_value(Rid chart, int slice);
void Rchart_set_slice_label(Rid chart, int slice, const(char)* label);
const(char)* Rchart_get_slice_label(Rid chart, int slice);
/// The color of a slice; an alpha of 0 gives it back its color of the palette.
void Rchart_set_slice_color(Rid chart, int slice, float r, float g, float b, float a);
/// The sum of the values of the slices.
double Rchart_get_total(Rid chart);
/// The slice lifted as selected, or -1 for none (the user selects one with a click).
void Rchart_set_selected(Rid chart, int slice);
int Rchart_get_selected(Rid chart);
/// The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62).
void Rchart_set_hole(Rid chart, float ratio);
/// What the middle of a donut shows when the pointer is not over a
/// slice: `text` in large (NULL or "": the total) over `caption` in small
/// (NULL or "": none).
void Rchart_set_center_text(Rid chart, const(char)* text, const(char)* caption);
void Rchart_set_slice_clicked_callback(Rid chart, RChartSliceCallback callback, void* user_data);
/// The range of a gauge (default 0 to 100), and a fixed range for the
/// colors of a heatmap and the height of a sparkline, which otherwise follow
/// their values. min == max goes back to these defaults.
void Rchart_set_range(Rid chart, double min, double max);
/// The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline).
void Rchart_get_range(Rid chart, double* min, double* max);
/// The value of a gauge, kept within its range when drawn.
void Rchart_set_value(Rid chart, double value);
double Rchart_get_value(Rid chart);
/// Colors a part of the range of a gauge (an alpha of 0: the success,
/// warning and danger colors of the theme, one after the other). The arc
/// takes the color of the band its value is in. Returns the index of the band.
int Rchart_add_band(Rid chart, double from, double to, float r, float g, float b, float a);
void Rchart_clear_bands(Rid chart);
int Rchart_get_band_count(Rid chart);
/// The cells of a heatmap: `rows` x `columns` values, row after row,
/// copied (NULL: all 0). NaN leaves a cell empty.
void Rchart_set_grid(Rid chart, int rows, int columns, const(float)* values);
int Rchart_get_row_count(Rid chart);
int Rchart_get_column_count(Rid chart);
void Rchart_set_cell(Rid chart, int row, int column, float value);
float Rchart_get_cell(Rid chart, int row, int column);
/// The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left).
void Rchart_set_row_labels(Rid chart, const(char)* labels);
/// The names of the columns, separated by '|' (shown over them, as many as fit).
void Rchart_set_column_labels(Rid chart, const(char)* labels);
/// The name of a row or of a column, "" when it has none.
const(char)* Rchart_get_row_label(Rid chart, int row);
const(char)* Rchart_get_column_label(Rid chart, int column);
/// The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent).
void Rchart_set_color_scale(Rid chart, float low_r, float low_g, float low_b, float low_a, float high_r, float high_g, float high_b, float high_a);
void Rchart_set_cell_clicked_callback(Rid chart, RChartCellCallback callback, void* user_data);
/// The values of a sparkline, copied. NaN leaves a gap.
void Rchart_set_values(Rid chart, const(float)* values, int count);
/// Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them).
void Rchart_push_value(Rid chart, float value, int max_count);
int Rchart_get_value_count(Rid chart);
float Rchart_get_value_at(Rid chart, int index);
/// Shades the area under the line of a sparkline (on by default).
void Rchart_set_fill(Rid chart, int fill);
/// A dot on the last value of a sparkline (on by default).
void Rchart_set_marker(Rid chart, int shown);
/// R_TRUE when PDFium can be loaded (it is, the first time this is asked).
int Rpdf_is_available();
/// Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
/// cannot: Rpdf_view_get_status tells why (a password is needed, not a
/// PDF, no PDFium). The view then shows that instead of pages.
int Rpdf_view_load_file(Rid view, const(char)* path, const(char)* password);
/// Same as Rpdf_view_load_file, from bytes in memory (copied).
int Rpdf_view_load_memory(Rid view, const(char)* data, size_t data_size, const(char)* password);
/// Closes the document: the view is empty.
void Rpdf_view_close(Rid view);
RPdfStatus Rpdf_view_get_status(Rid view);
int Rpdf_view_get_page_count(Rid view);
/// Size of a page in points (1/72 inch), as it is shown (its rotation applied).
void Rpdf_view_get_page_size(Rid view, int page, float* width, float* height);
/// Scrolls to the top of a page; it becomes the current page.
void Rpdf_view_set_page(Rid view, int page);
/// The current page: the one a third down the view.
int Rpdf_view_get_page(Rid view);
/// A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE.
void Rpdf_view_set_zoom(Rid view, float zoom);
/// The zoom the pages show at, the one a fit gives included.
float Rpdf_view_get_zoom(Rid view);
void Rpdf_view_set_fit(Rid view, RPdfFit fit);
RPdfFit Rpdf_view_get_fit(Rid view);
/// The title of the document (its information), "" when it has none.
const(char)* Rpdf_view_get_title(Rid view);
/// The text of a page (UTF-8), to search it or copy it. Valid until
/// the next call for this view.
const(char)* Rpdf_view_get_page_text(Rid view, int page);
void Rpdf_view_set_page_changed_callback(Rid view, RPdfPageChangedCallback callback, void* user_data);
Rid Rcarousel_create();
/// Shows a page, gliding to it when `animated` (and the animations
/// are on), at once otherwise. The page changed callback is not called.
void Rcarousel_set_page(Rid carousel, int page, int animated);
/// The page shown, -1 when the carousel has none.
int Rcarousel_get_page(Rid carousel);
/// Its children.
int Rcarousel_get_page_count(Rid carousel);
/// Glides to the next / previous page; nothing at the last / first one unless it loops.
void Rcarousel_next(Rid carousel);
void Rcarousel_prev(Rid carousel);
/// R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE).
void Rcarousel_set_loop(Rid carousel, int loop);
int Rcarousel_get_loop(Rid carousel);
/// Goes to the next page by itself every `seconds` (0: never, the
/// default); after the last page it comes back to the first. It waits
/// while the pointer is on the carousel, while the pages are dragged and
/// while the keyboard is in it; a page chosen by the user starts the
/// interval again.
void Rcarousel_set_autoplay(Rid carousel, double seconds);
double Rcarousel_get_autoplay(Rid carousel);
/// The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE).
void Rcarousel_set_indicators_visible(Rid carousel, int visible);
int Rcarousel_get_indicators_visible(Rid carousel);
/// The previous / next buttons shown while the pointer is on the carousel (default R_TRUE).
void Rcarousel_set_arrows_visible(Rid carousel, int visible);
int Rcarousel_get_arrows_visible(Rid carousel);
/// R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other.
void Rcarousel_set_orientation(Rid carousel, ROrientation orientation);
ROrientation Rcarousel_get_orientation(Rid carousel);
void Rcarousel_set_page_changed_callback(Rid carousel, RCarouselPageChangedCallback callback, void* user_data);
/// Prints the document shown (see Rpdf_print); the job is named after its title.
int Rpdf_view_print(Rid view, const(RPdfPrintDesc)* desc);
Rid Rmap_view_create();
/// Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps.
void Rmap_view_set_center(Rid map, double latitude, double longitude);
/// The place at the middle of the map (longitude from -180 to 180).
void Rmap_view_get_center(Rid map, double* latitude, double* longitude);
/// The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed.
void Rmap_view_set_zoom(Rid map, double zoom);
double Rmap_view_get_zoom(Rid map);
/// The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range.
void Rmap_view_set_zoom_range(Rid map, double min_zoom, double max_zoom);
void Rmap_view_get_zoom_range(Rid map, double* min_zoom, double* max_zoom);
/// Glides to a place and a zoom (at once when animations are off).
void Rmap_view_animate_to(Rid map, double latitude, double longitude, double zoom);
/// The place at a point of the widget.
void Rmap_view_screen_to_latlon(Rid map, float x, float y, double* latitude, double* longitude);
/// Where a place is in the widget (of the copies of the world side by side, the one nearest the middle).
void Rmap_view_latlon_to_screen(Rid map, double latitude, double longitude, float* x, float* y);
/// Called once for each tile the map needs. Answer with
/// Rmap_view_set_tile, Rmap_view_set_tile_data or Rmap_view_set_tile_failed,
/// at once or later. Setting it forgets the tiles of the previous source.
void Rmap_view_set_tile_callback(Rid map, RMapTileCallback callback, void* user_data);
/// Called when a tile asked for and not answered yet is no longer wanted (the user went elsewhere). Optional.
void Rmap_view_set_tile_cancel_callback(Rid map, RMapTileCallback callback, void* user_data);
/// The pixels of a tile: `width` x `height` RGBA8, tightly packed
/// (they are copied; any size, shown at the tile size). Thread-safe: from
/// another thread it is applied on the UI thread during the next frame.
void Rmap_view_set_tile(Rid map, int z, int x, int y, const(ubyte)* rgba, int width, int height);
/// A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe.
void Rmap_view_set_tile_data(Rid map, int z, int x, int y, const(void)* data, size_t data_size);
/// There is no such tile: the coarser one stays shown in its place. Thread-safe.
void Rmap_view_set_tile_failed(Rid map, int z, int x, int y);
/// Reads the tiles from files instead of asking for them: a path
/// where {z}, {x} and {y} are replaced ({-y}: the row counted from the
/// south, as in TMS and MBTiles). The files are read and decoded on a
/// worker thread; a missing file is a tile that failed. NULL or "": the
/// tile callback again. Local files only.
void Rmap_view_set_tile_path(Rid map, const(char)* path_template);
const(char)* Rmap_view_get_tile_path(Rid map);
/// Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger.
void Rmap_view_set_tile_size(Rid map, int size);
int Rmap_view_get_tile_size(Rid map);
/// Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are always kept.
void Rmap_view_set_cache_size(Rid map, size_t bytes);
/// Memory the decoded tiles take now, in bytes.
size_t Rmap_view_get_cache_usage(Rid map);
/// Forgets every tile (they are asked for again): the tiles of the source changed.
void Rmap_view_clear_tiles(Rid map);
RMapTileState Rmap_view_get_tile_state(Rid map, int z, int x, int y);
/// Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1.
int Rmap_view_add_marker(Rid map, double latitude, double longitude, const(char)* label);
void Rmap_view_remove_marker(Rid map, int marker);
void Rmap_view_clear_markers(Rid map);
int Rmap_view_get_marker_count(Rid map);
void Rmap_view_set_marker_position(Rid map, int marker, double latitude, double longitude);
void Rmap_view_set_marker_label(Rid map, int marker, const(char)* label);
/// The color of a pin (by default the accent of the theme).
void Rmap_view_set_marker_color(Rid map, int marker, float r, float g, float b, float a);
void Rmap_view_set_marker_clicked_callback(Rid map, RMapMarkerCallback callback, void* user_data);
void Rmap_view_set_view_changed_callback(Rid map, RMapViewCallback callback, void* user_data);
/// A line written in the bottom right corner: the credit most tile
/// licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
void Rmap_view_set_attribution(Rid map, const(char)* text);
const(char)* Rmap_view_get_attribution(Rid map);
/// Returns: R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system).
int Rsystem_web_view_is_supported();
Rid Rsystem_web_view_create();
/// Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder.
void Rsystem_web_view_load_url(Rid view, const(char)* url);
/// Shows a file of the computer (an .html file, and what it refers to in its folder).
void Rsystem_web_view_load_file(Rid view, const(char)* path);
/// Shows HTML given as text.
/// base_url Where the relative addresses of the text are looked
/// for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
void Rsystem_web_view_load_html(Rid view, const(char)* html, const(char)* base_url);
void Rsystem_web_view_reload(Rid view);
void Rsystem_web_view_stop(Rid view);
void Rsystem_web_view_go_back(Rid view);
void Rsystem_web_view_go_forward(Rid view);
int Rsystem_web_view_can_go_back(Rid view);
int Rsystem_web_view_can_go_forward(Rid view);
/// Returns: The address of the page shown (the one asked for, where unsupported). Valid until it changes.
const(char)* Rsystem_web_view_get_url(Rid view);
/// Returns: The title of the page, "" when it has none. Valid until it changes.
const(char)* Rsystem_web_view_get_title(Rid view);
int Rsystem_web_view_is_loading(Rid view);
/// Returns: Why the last page could not be shown, or "" when all is well.
const(char)* Rsystem_web_view_get_error(Rid view);
/// Runs JavaScript in the page; the value of its last statement is
/// the result. If it is a promise, the result is what the promise
/// resolves to. The callback (may be NULL) always comes later, never
/// during this call.
void Rsystem_web_view_run_javascript(Rid view, const(char)* script, RSystemWebViewResultCallback callback, void* user_data);
void Rsystem_web_view_set_message_callback(Rid view, RSystemWebViewMessageCallback callback, void* user_data);
/// Called when something happens in the page. The action of the
/// widget (Rwidget_set_action, OnChanged in XML) is fired as well each
/// time the address changes.
void Rsystem_web_view_set_event_callback(Rid view, RSystemWebViewEventCallback callback, void* user_data);
/// The view of the system, to go further than these functions:
/// a WKWebView* on macOS and iOS, an ICoreWebView2* on Windows (NULL
/// until WebView2 has made the view, a moment after it is created). NULL
/// where unsupported.
void* Rsystem_web_view_get_native_handle(Rid view);
/// Returns: R_TRUE when the system can play media here (the framework is there).
int Rmedia_is_supported();
/// Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none.
const(char)* Rmedia_get_backend_name();
/// A player with nothing loaded, for sound or for pictures drawn by the application.
Rid Rmedia_player_create();
/// Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it).
void Rmedia_player_destroy(Rid player);
/// Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended).
int Rmedia_player_is_valid(Rid player);
/// Opens a file; it is then paused at its start (R_MEDIA_LOADING,
/// then R_MEDIA_PAUSED). What was loaded before is stopped.
/// Returns: R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
int Rmedia_player_load_file(Rid player, const(char)* path);
/// Opens an address ("https://...", "file:///..."), where the system streams it.
int Rmedia_player_load_url(Rid player, const(char)* url);
/// Stops and lets go of what is loaded (R_MEDIA_EMPTY).
void Rmedia_player_close(Rid player);
/// Returns: The file or address loaded, "" when none.
const(char)* Rmedia_player_get_source(Rid player);
/// Plays. While it loads, it plays as soon as it can; at its end, it starts again.
void Rmedia_player_play(Rid player);
void Rmedia_player_pause(Rid player);
/// Pauses and goes back to the start.
void Rmedia_player_stop(Rid player);
/// Goes to a time, in seconds from the start (playing or paused, it stays so).
void Rmedia_player_seek(Rid player, double seconds);
RMediaState Rmedia_player_get_state(Rid player);
/// Returns: Seconds from the start.
double Rmedia_player_get_position(Rid player);
/// Returns: Seconds; 0 while it loads, and for a live stream.
double Rmedia_player_get_duration(Rid player);
/// Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels.
int Rmedia_player_get_video_size(Rid player, int* width, int* height);
int Rmedia_player_has_audio(Rid player);
/// Returns: Why it cannot be played, "" when all is well.
const(char)* Rmedia_player_get_error(Rid player);
/// The loudness, 0 (silent) to 1 (as recorded, the default).
void Rmedia_player_set_volume(Rid player, float volume);
float Rmedia_player_get_volume(Rid player);
void Rmedia_player_set_muted(Rid player, int muted);
int Rmedia_player_is_muted(Rid player);
/// R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent).
void Rmedia_player_set_loop(Rid player, int loop);
int Rmedia_player_get_loop(Rid player);
/// The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can).
void Rmedia_player_set_rate(Rid player, float rate);
float Rmedia_player_get_rate(Rid player);
/// The picture of now, as a texture to draw (Rdraw_image, an
/// Image): brought up to date by this call, so call it each time you
/// draw, from the UI thread. The same texture all along, while the size of
/// the picture stays the same. R_INVALID_ID before the first picture.
Rid Rmedia_player_get_texture(Rid player);
/// Returns: The pictures taken from the stream since it was loaded (a measure of the frame rate, a test).
int Rmedia_player_get_frame_count(Rid player);
/// Called when the player changes; `player` is the player itself, even for the player of a VideoView.
void Rmedia_player_set_event_callback(Rid player, RMediaEventCallback callback, void* user_data);
/// Plays a sound once, for the interface (a click, a chime), and
/// forgets it: the player it makes deletes itself at the end, or on an
/// error. Several play at once.
/// volume 0 to 1.
/// Returns: That player, valid until the sound ends (to stop it sooner);
/// R_INVALID_ID when it cannot be played.
Rid Rsound_play(const(char)* path, float volume);
/// Stops every sound of Rsound_play.
void Rsound_stop_all();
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
Rid Rvideo_view_create();
/// Returns: Its player, for every Rmedia_player_* function (they also take the VideoView itself).
Rid Rvideo_view_get_player(Rid view);
/// Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays.
int Rvideo_view_load_file(Rid view, const(char)* path);
int Rvideo_view_load_url(Rid view, const(char)* url);
/// R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE.
void Rvideo_view_set_autoplay(Rid view, int autoplay);
int Rvideo_view_get_autoplay(Rid view);
/// How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it.
void Rvideo_view_set_stretch(Rid view, RStretch stretch);
RStretch Rvideo_view_get_stretch(Rid view);
/// R_TRUE shows the controls over the bottom of the picture (XML
/// Controls): always while it does not play, while the pointer moves
/// over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
void Rvideo_view_set_controls(Rid view, int shown);
int Rvideo_view_get_controls(Rid view);
/// Returns: R_TRUE while the controls are shown (they hide while it plays).
int Rvideo_view_are_controls_visible(Rid view);
/// The controls get a full screen button, which calls this with
/// the state asked for: the application gives the view the room (hides
/// what is around it, makes its window fill the screen) and the button
/// shows the way back. NULL removes the button.
void Rvideo_view_set_fullscreen_callback(Rid view, RVideoViewFullscreenCallback callback, void* user_data);
/// The state the button shows (also set by its clicks).
void Rvideo_view_set_fullscreen(Rid view, int fullscreen);
int Rvideo_view_is_fullscreen(Rid view);
Rid Rpdf_document_create();
void Rpdf_document_delete(Rid document);
/// The information of the document, shown by readers (the title in their window).
void Rpdf_document_set_title(Rid document, const(char)* title);
void Rpdf_document_set_author(Rid document, const(char)* author);
void Rpdf_document_set_subject(Rid document, const(char)* subject);
/// Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size.
int Rpdf_document_add_page(Rid document, float width, float height);
int Rpdf_document_get_page_count(Rid document);
void Rpdf_document_set_fill_color(Rid document, float r, float g, float b, float a);
void Rpdf_document_set_stroke_color(Rid document, float r, float g, float b, float a);
/// Width of the lines and outlines, in points (default 1).
void Rpdf_document_set_line_width(Rid document, float width);
/// A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint.
void Rpdf_document_draw_rect(Rid document, float x, float y, float width, float height, float radius, uint paint);
/// The ellipse inside a rectangle.
void Rpdf_document_draw_ellipse(Rid document, float x, float y, float width, float height, uint paint);
/// A line in the stroke color.
void Rpdf_document_draw_line(Rid document, float x1, float y1, float x2, float y2);
/// Adds a TrueType font (.ttf) to the document (the data is
/// copied, and embedded in the file). Returns its number for
/// Rpdf_document_set_font, -1 when it is not a TrueType font.
int Rpdf_document_add_font(Rid document, const(char)* data, size_t data_size);
int Rpdf_document_add_font_from_file(Rid document, const(char)* path);
/// The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle.
void Rpdf_document_set_font(Rid document, int font, float size, uint style);
/// Distance between two lines of text in the current font.
float Rpdf_document_get_line_height(Rid document);
/// Width of a text in the current font, in points (of its widest line).
float Rpdf_document_measure_text(Rid document, const(char)* text);
/// Text in the fill color, the top of its first line at y ('\n'
/// starts a line below). Returns its width.
float Rpdf_document_draw_text(Rid document, float x, float y, const(char)* text);
/// Text wrapped at the spaces to fit `width`, each line placed by
/// `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
/// height it took.
float Rpdf_document_draw_paragraph(Rid document, float x, float y, float width, const(char)* text, RHAlign align_);
/// A picture of RGBA8 pixels stretched over a rectangle. A width or
/// height of 0 keeps the proportions of the picture; both 0: 96 pixels per inch.
void Rpdf_document_draw_image(Rid document, float x, float y, float width, float height, const(ubyte)* rgba, int pixels_width, int pixels_height);
/// What a window shows (Rwindow_capture), as a picture: a report of
/// the screen, a chart. A width and height of 0: the size it has on the
/// screen. Returns R_FALSE when the window cannot be captured.
int Rpdf_document_draw_window(Rid document, Rid window, float x, float y, float width, float height);
/// Writes the file. Returns R_FALSE when it cannot be written.
int Rpdf_document_save(Rid document, const(char)* path);
/// The file in memory (followed by a '\0' not counted), to release with Rmemory_free; `size` receives its length.
char* Rpdf_document_save_memory(Rid document, size_t* size);
/// Prints a PDF document with the print system: on macOS the print
/// panel, on Windows the print dialog (the pages are drawn by PDFium, see
/// PDF VIEW), on Linux and the other systems CUPS (lp or lpr) after a
/// dialog of Raven that chooses the printer. It waits until the job is
/// sent. `desc` may be NULL. Returns R_FALSE when cancelled or when it
/// cannot print. Not in the browser.
int Rpdf_print(const(RPdfPrintDesc)* desc, const(char)* data, size_t data_size);
int Rpdf_print_file(const(RPdfPrintDesc)* desc, const(char)* path);
/// Prints a document written by the application.
int Rpdf_document_print(Rid document, const(RPdfPrintDesc)* desc);
/// text Initial content, or NULL.
Rid Rtext_editor_create(const(char)* text);
/// Replaces the whole text. The history of undo is cleared; the changed callback is not called.
void Rtext_editor_set_text(Rid editor, const(char)* text);
/// Returns: The whole text, lines separated by '\n'. Valid until the next call or the next edit.
const(char)* Rtext_editor_get_text(Rid editor);
/// Returns: The number of bytes of Rtext_editor_get_text.
int Rtext_editor_get_length(Rid editor);
int Rtext_editor_get_line_count(Rid editor);
/// Returns: One line, without its line break. Valid until the next edit. NULL when `line` is out of range.
const(char)* Rtext_editor_get_line(Rid editor, int line);
/// Types a text at the cursor, replacing the selection, as the user
/// would (at every cursor when there are several): it can be undone and
/// the changed callback is called.
void Rtext_editor_insert_text(Rid editor, const(char)* text);
void Rtext_editor_set_cursor(Rid editor, int line, int column);
void Rtext_editor_get_cursor(Rid editor, int* line, int* column);
/// Selects from one position to another; the cursor is on the second.
void Rtext_editor_select(Rid editor, int from_line, int from_column, int to_line, int to_column);
void Rtext_editor_select_all(Rid editor);
/// Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected.
int Rtext_editor_get_selection(Rid editor, int* from_line, int* from_column, int* to_line, int* to_column);
/// Returns: The selected text, "" when there is none. Valid until the next call or the next edit.
const(char)* Rtext_editor_get_selected_text(Rid editor);
/// Scrolls so that a line is visible.
void Rtext_editor_scroll_to_line(Rid editor, int line);
/// Adds a cursor (a caret) to the editor; the main cursor stays
/// the main one. A cursor over another one, or at the place of another
/// caret, becomes one with it. Rtext_editor_set_cursor,
/// Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
void Rtext_editor_add_cursor(Rid editor, int line, int column);
/// Adds a cursor that selects from one position to another (its caret on the second).
void Rtext_editor_add_selection(Rid editor, int from_line, int from_column, int to_line, int to_column);
/// Returns: The number of cursors, the main one included (1 at least).
int Rtext_editor_get_cursor_count(Rid editor);
/// A cursor by its index, in the order of the text (0 for the
/// first): its caret and the anchor of its selection (the same position
/// when nothing is selected). Returns R_FALSE when `index` is out of range.
int Rtext_editor_get_cursor_at(Rid editor, int index, int* line, int* column, int* anchor_line, int* anchor_column);
/// Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at.
int Rtext_editor_get_main_cursor(Rid editor);
/// Back to the main cursor alone, as Escape does.
void Rtext_editor_clear_cursors(Rid editor);
/// What Ctrl+D does: with nothing selected, selects the word at
/// each caret; else adds a cursor on the next occurrence of the main
/// selection (with its case, a whole word when it was selected so) that no
/// cursor selects, going on from the start of the text. Returns R_FALSE
/// when there is none.
int Rtext_editor_add_next_occurrence(Rid editor);
/// What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number.
int Rtext_editor_select_all_occurrences(Rid editor);
/// Folds the region that starts at a line: the lines after it, up
/// to the one before the bracket that closes it (or to the last one more
/// indented), are hidden. When the line starts none, or it is folded
/// already, the nearest region around the line is folded. Cursors in it
/// go to the end of its first line. Returns R_FALSE when there is none.
/// Line numbers stay those of the text. Folds follow the lines when text
/// is added or removed elsewhere; editing a hidden line (or the line break
/// of the first line) unfolds its region, and so does a match of the
/// search or a cursor that goes into it.
int Rtext_editor_fold(Rid editor, int line);
/// Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there.
int Rtext_editor_unfold(Rid editor, int line);
/// Folds every region, those inside others too.
void Rtext_editor_fold_all(Rid editor);
void Rtext_editor_unfold_all(Rid editor);
/// Returns: R_TRUE when a folded region starts at this line.
int Rtext_editor_is_folded(Rid editor, int line);
/// Returns: R_TRUE when the line is hidden in a folded region.
int Rtext_editor_is_line_hidden(Rid editor, int line);
/// Returns: The last line of the region that starts at a line (folded or not), -1 when it starts none.
int Rtext_editor_get_fold_end(Rid editor, int line);
/// R_FALSE unfolds everything and stops folding: no markers, and
/// Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
/// XML: Folding="false".
void Rtext_editor_set_folding(Rid editor, int enabled);
int Rtext_editor_get_folding(Rid editor);
void Rtext_editor_undo(Rid editor);
void Rtext_editor_redo(Rid editor);
int Rtext_editor_can_undo(Rid editor);
int Rtext_editor_can_redo(Rid editor);
/// A read-only editor can still be scrolled, selected and copied.
void Rtext_editor_set_read_only(Rid editor, int read_only);
/// Long lines continue on the next row instead of scrolling sideways. Off by default.
void Rtext_editor_set_word_wrap(Rid editor, int enabled);
/// Shows the line numbers in a margin. Off by default.
void Rtext_editor_set_line_numbers(Rid editor, int enabled);
/// Width of a tab, in spaces (4 by default).
void Rtext_editor_set_tab_size(Rid editor, int spaces);
/// R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default.
void Rtext_editor_set_tab_inserts_spaces(Rid editor, int enabled);
/// The same as Rtext_editor_set_language with "XML", "C" or NULL.
void Rtext_editor_set_syntax(Rid editor, RSyntax syntax);
/// font R_INVALID_ID uses the font of the theme (or the fixed-width
/// font, with a language).
/// size 0 uses the font size of the theme.
void Rtext_editor_set_font(Rid editor, Rid font, float size);
/// Text shown, dimmed, while the editor is empty.
void Rtext_editor_set_placeholder(Rid editor, const(char)* text);
/// Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
/// The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
/// Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
/// program, the top of the view stays and the zoom callback is not called.
/// XML: Zoom="1.25".
void Rtext_editor_set_zoom(Rid editor, float zoom);
float Rtext_editor_get_zoom(Rid editor);
/// R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false".
void Rtext_editor_set_zoomable(Rid editor, int zoomable);
void Rtext_editor_set_zoom_callback(Rid editor, RTextEditorZoomCallback callback, void* user_data);
/// Declares a language, or replaces the one that has this name: to
/// add words to a built-in language, read it with Rlanguage_get, change
/// what you want and register it again. The strings are copied.
int Rlanguage_register(const(RLanguageDesc)* desc);
/// Reads the description of a language. The strings belong to the library. Returns R_FALSE when it is unknown.
int Rlanguage_get(const(char)* name, RLanguageDesc* desc);
int Rlanguage_get_count();
const(char)* Rlanguage_get_name(int index);
/// Returns: The name of the language of a file, from its extension, or NULL.
const(char)* Rlanguage_for_file(const(char)* path);
/// Gives the editor a language, by name ("C++", "Python"...), by
/// another usual name ("cpp", "js") or by the extension of its files
/// ("rs"). NULL or "" removes it. An editor with a language uses the
/// fixed-width font unless it was given a font.
void Rtext_editor_set_language(Rid editor, const(char)* name);
/// Returns: The name of the language of the editor, or "".
const(char)* Rtext_editor_get_language(Rid editor);
/// R_TRUE makes the editor an editor of Markdown (the "Markdown"
/// language; Markdown="true" in XML): the text stays as it is written,
/// and what it formats shows while typing, strong text in bold,
/// emphasized text in italic, titles in bold, code, links and marks in
/// their colors. A label with Rlabel_set_markdown shows the same text
/// formatted. R_FALSE removes the language.
void Rtext_editor_set_markdown(Rid editor, int enabled);
int Rtext_editor_get_markdown(Rid editor);
/// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
/// a right click on one offers corrections (see SPELL CHECKING in
/// raven_controls.h). Only the lines shown are checked, again when they
/// change. Off by default: it is meant for prose, not for code.
void Rtext_editor_set_spell_check(Rid editor, int enabled);
int Rtext_editor_get_spell_check(Rid editor);
/// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
void Rtext_editor_set_spell_language(Rid editor, const(char)* language);
/// What the language of the editor makes of the character at a
/// position: the colors come from it. R_TOKEN_TEXT without a language.
RToken Rtext_editor_get_token(Rid editor, int line, int column);
/// R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default.
void Rtext_editor_set_completion(Rid editor, int enabled);
/// Proposes words for what is before the cursor, as Ctrl+Space does.
void Rtext_editor_show_completions(Rid editor);
int Rtext_editor_is_completing(Rid editor);
void Rtext_editor_set_completion_callback(Rid editor, RCompletionCallback callback, void* user_data);
/// Adds a proposal. Only from a completion callback. Proposals that
/// do not start with the prefix are left out; the others keep the order
/// they were added in.
/// detail A few words shown beside it ("function", "int"), or NULL.
void Rtext_editor_add_completion(Rid editor, const(char)* text, const(char)* detail);
/// Adds a proposal that writes another text than the one it shows
/// and is matched on: "Threshold", listed and filtered as such, that
/// writes "Threshold(" when chosen. Only from a completion callback.
/// insert What replaces the word being typed; NULL or "" is `text`.
void Rtext_editor_add_completion_insert(Rid editor, const(char)* text, const(char)* detail, const(char)* insert);
/// R_FALSE leaves the words of the language and the names of the
/// text out of the proposals: only the completion callback's are listed
/// (a language server that knows better). On by default.
void Rtext_editor_set_completion_words(Rid editor, int enabled);
/// R_FALSE stops the editor from closing brackets and quotes and
/// from indenting after them. On by default; it only acts with a language.
void Rtext_editor_set_auto_pairs(Rid editor, int enabled);
/// Underlines a part of a line and attaches a message to it, shown
/// when the pointer rests there: an error of a compiler, a warning.
/// Markers follow their line when text is added or removed above it, and
/// go away when their own line is edited.
/// to_column -1 for the end of the line.
void Rtext_editor_add_marker(Rid editor, int line, int from_column, int to_column, RMarkerKind kind, const(char)* message);
void Rtext_editor_clear_markers(Rid editor);
int Rtext_editor_get_marker_count(Rid editor);
void Rtext_editor_set_hover_callback(Rid editor, RTextEditorHoverCallback callback, void* user_data);
/// Sets what is searched for, with RSearchFlags, and shows every
/// match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
/// R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
/// break finds nothing. NULL or "" clears the search. The selection does
/// not move; Rtext_editor_find_next goes to a match.
void Rtext_editor_set_search(Rid editor, const(char)* query, uint flags);
/// Returns: The text searched for, "" when there is none.
const(char)* Rtext_editor_get_search(Rid editor);
/// Returns: The RSearchFlags of the search.
uint Rtext_editor_get_search_flags(Rid editor);
/// Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing.
const(char)* Rtext_editor_get_search_error(Rid editor);
/// Selects the next match after the selection (or the cursor),
/// going on from the start of the text after its end, and scrolls to it.
/// Returns R_FALSE when the text has no match.
int Rtext_editor_find_next(Rid editor);
/// The same, toward the start: the match before the selection, from the end of the text after its start.
int Rtext_editor_find_previous(Rid editor);
/// Returns: The number of matches in the whole text. Counted once per change of the text or of the search.
int Rtext_editor_get_match_count(Rid editor);
/// Returns: The index of the selected match (0 for the first in the text), -1 when the selection is not a match.
int Rtext_editor_get_match_index(Rid editor);
/// Where a match is: its line and the columns of its first byte and
/// of the byte after it. Returns R_FALSE when `index` is out of range.
int Rtext_editor_get_match(Rid editor, int index, int* line, int* from_column, int* to_column);
/// Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range.
int Rtext_editor_select_match(Rid editor, int index);
/// Replaces the selected match by `replacement` (where $1 is a
/// group of a regular expression: R_SEARCH_REGEX), as one step of the
/// history, then selects the next match. When the selection is not a
/// match, only selects the next one (the user sees what will be replaced).
/// Returns R_TRUE when something was replaced. As with
/// Rtext_editor_insert_text, the changed callback is called.
int Rtext_editor_replace(Rid editor, const(char)* replacement);
/// Replaces every match by `replacement`, as a single step of the
/// history (one undo puts them all back). Returns the number of matches
/// replaced.
int Rtext_editor_replace_all(Rid editor, const(char)* replacement);
/// Opens the find bar of the editor (Ctrl+F), with the row to
/// replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
/// Text selected on one line becomes the text searched for.
/// Its texts are English unless the locale has the keys Raven.Find,
/// Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
/// ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
/// Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
/// Raven.FindToggleReplace.
void Rtext_editor_show_find(Rid editor, int replace);
/// Closes the find bar; the matches are no longer shown, F3 still goes to the next one.
void Rtext_editor_hide_find(Rid editor);
int Rtext_editor_is_find_shown(Rid editor);
/// R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
/// Cmd+G), which then go to the shortcuts of the window: for an
/// application with its own search, built on Rtext_editor_set_search. On
/// by default. XML: FindBar="false".
void Rtext_editor_set_find_bar(Rid editor, int enabled);
/// Color of a kind of token in the theme in use, instead of the
/// one Raven picks for dark and for light themes. Theme files set them
/// with <Syntax Keyword="#FF7AB2" String="..."/>.
void Rtheme_set_token_color(RToken token, float r, float g, float b, float a);
void Rtheme_get_token_color(RToken token, float* r, float* g, float* b, float* a);
/// Back to the colors Raven picks.
void Rtheme_clear_token_colors();
void Rtext_editor_set_changed_callback(Rid editor, RTextEditorChangedCallback callback, void* user_data);
Rid Rrich_text_editor_create();
/// Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown.
void Rrich_text_editor_set_markdown(Rid editor, const(char)* markdown);
/// The document as Markdown; set_markdown gives the same document back. Valid until the next call.
const(char)* Rrich_text_editor_get_markdown(Rid editor);
/// Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html.
void Rrich_text_editor_set_html(Rid editor, const(char)* html);
/// The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call.
const(char)* Rrich_text_editor_get_html(Rid editor);
/// Replaces the document with plain text: a paragraph per line. Clears the history.
void Rrich_text_editor_set_text(Rid editor, const(char)* text);
/// The text without its looks, a line per paragraph. Valid until the next call.
const(char)* Rrich_text_editor_get_text(Rid editor);
/// Types plain text in place of the selection, as one step of the history (the changed callback is called).
void Rrich_text_editor_insert_text(Rid editor, const(char)* text);
/// Puts HTML in place of the selection, as pasting it would (one step of the history).
void Rrich_text_editor_insert_html(Rid editor, const(char)* html);
/// Puts Markdown in place of the selection (one step of the history).
void Rrich_text_editor_insert_markdown(Rid editor, const(char)* markdown);
int Rrich_text_editor_get_paragraph_count(Rid editor);
/// The text of a paragraph, without its looks. Valid until the next call.
const(char)* Rrich_text_editor_get_paragraph_text(Rid editor, int paragraph);
RRichTextBlock Rrich_text_editor_get_paragraph_block(Rid editor, int paragraph);
/// How deep an item of a list is (0: not in another list).
int Rrich_text_editor_get_paragraph_indent(Rid editor, int paragraph);
/// The looks (RRichTextStyle) of the character at `offset` of a paragraph.
uint Rrich_text_editor_get_style_at(Rid editor, int paragraph, int offset);
/// Selects from the anchor to the caret (equal: no selection, the caret there).
void Rrich_text_editor_set_selection(Rid editor, int anchor_paragraph, int anchor_offset, int caret_paragraph, int caret_offset);
void Rrich_text_editor_get_selection(Rid editor, int* anchor_paragraph, int* anchor_offset, int* caret_paragraph, int* caret_offset);
void Rrich_text_editor_select_all(Rid editor);
/// The selected text, without its looks. Valid until the next call.
const(char)* Rrich_text_editor_get_selected_text(Rid editor);
/// Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
/// over the selection; with no selection, for what is typed next at the
/// caret.
void Rrich_text_editor_set_style(Rid editor, uint style, int enabled);
/// Turns a look off where all the selection has it, else on (Ctrl+B...).
void Rrich_text_editor_toggle_style(Rid editor, uint style);
/// The looks the whole selection has (with no selection: those
/// that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
uint Rrich_text_editor_get_style(Rid editor);
/// Makes the paragraphs of the selection of a kind. Lines of code lose their looks.
void Rrich_text_editor_set_block(Rid editor, RRichTextBlock block);
/// The kind of the paragraph of the caret.
RRichTextBlock Rrich_text_editor_get_block(Rid editor);
/// Indents (`levels` > 0) or outdents the items of lists of the selection (Tab, Shift+Tab).
void Rrich_text_editor_indent(Rid editor, int levels);
/// Makes the selection a link to `url` (NULL or "": no link any
/// more). With no selection: the link the caret is in; outside of any, the
/// address is typed as a link.
void Rrich_text_editor_set_link(Rid editor, const(char)* url);
/// The address of the link at the caret (or at the start of the selection), NULL when there is none.
const(char)* Rrich_text_editor_get_link(Rid editor);
/// Opens the bar where the address of the link of the selection is typed (Ctrl+K).
void Rrich_text_editor_edit_link(Rid editor);
int Rrich_text_editor_undo(Rid editor);
int Rrich_text_editor_redo(Rid editor);
int Rrich_text_editor_can_undo(Rid editor);
int Rrich_text_editor_can_redo(Rid editor);
void Rrich_text_editor_clear_history(Rid editor);
/// The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly.
void Rrich_text_editor_set_read_only(Rid editor, int read_only);
int Rrich_text_editor_is_read_only(Rid editor);
/// Text shown while the document is empty. XML: Placeholder.
void Rrich_text_editor_set_placeholder(Rid editor, const(char)* text);
/// Shows or hides the toolbar (shown by default). XML: Toolbar.
void Rrich_text_editor_set_toolbar(Rid editor, int visible);
int Rrich_text_editor_get_toolbar(Rid editor);
/// Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts.
void Rrich_text_editor_set_markdown_shortcuts(Rid editor, int enabled);
/// Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage.
void Rrich_text_editor_set_spell_check(Rid editor, int enabled);
void Rrich_text_editor_set_spell_language(Rid editor, const(char)* language);
/// The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize.
void Rrich_text_editor_set_font(Rid editor, Rid font, float size);
/// Scrolls so that the caret is seen.
void Rrich_text_editor_scroll_to_caret(Rid editor);
void Rrich_text_editor_set_changed_callback(Rid editor, RRichTextChangedCallback callback, void* user_data);
/// Called when the selection or the caret moved (to update a toolbar of the application).
void Rrich_text_editor_set_selection_callback(Rid editor, RRichTextChangedCallback callback, void* user_data);
void Rrich_text_editor_set_link_callback(Rid editor, RRichTextLinkCallback callback, void* user_data);
/// title Text shown in the bar; NULL shows the title of the window.
Rid Rheader_bar_create(const(char)* title);
/// title NULL shows the title of the window.
void Rheader_bar_set_title(Rid bar, const(char)* title);
/// buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a resizable window.
void Rheader_bar_set_buttons(Rid bar, uint buttons);
/// side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows.
/// R_HALIGN_LEFT: three round colored buttons, as on macOS. Until it is
/// set, the side is the one of the system the program runs on (left on
/// macOS, right elsewhere), whatever the look.
void Rheader_bar_set_button_side(Rid bar, RHAlign side);
/// align R_HALIGN_CENTER (default) or R_HALIGN_LEFT.
void Rheader_bar_set_title_align(Rid bar, RHAlign align_);
/// R_TRUE: the title sits in a dark tab hanging from the top edge of
/// the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
void Rheader_bar_set_title_notch(Rid bar, int notch);
/// R_FALSE removes the background of the bar: for a header that
/// floats above the content (in an Overlay) or sits inside a glass panel.
void Rheader_bar_set_background(Rid bar, int enabled);
Rid Rdock_area_create();
/// Adds a panel. The dock area takes ownership of the widget.
/// title    Text of its tab.
/// side     Where it goes.
/// relative A panel of the area to split or to share tabs with, or
///                 R_INVALID_ID for the whole area (with R_DOCK_TAB: the
///                 first group of tabs).
/// size     Part of the split space given to the new panel, 0..1
///                 (0 = a half, or a quarter along the whole area).
void Rdock_area_add_panel(Rid area, Rid panel, const(char)* title, RDockSide side, Rid relative, float size);
/// Moves a panel of the area somewhere else in it.
void Rdock_area_move_panel(Rid area, Rid panel, RDockSide side, Rid relative, float size);
/// Removes a panel and deletes it.
void Rdock_area_close_panel(Rid area, Rid panel);
void Rdock_area_set_panel_title(Rid area, Rid panel, const(char)* title);
/// Icon drawn before the title of the tab of a panel (and on the chip while it is dragged).
/// texture Texture of the icon, R_INVALID_ID removes it.
/// u0,v0,u1,v1 Region of the texture (0, 0, 1, 1 : all of it).
/// tint    R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
void Rdock_area_set_panel_icon(Rid area, Rid panel, Rid texture, float u0, float v0, float u1, float v1, int tint);
/// R_FALSE removes the close button of the tab of a panel. Panels can be closed by default.
void Rdock_area_set_panel_closable(Rid area, Rid panel, int closable);
/// Takes a panel out of the arrangement without deleting it (a
/// window of an application closed from its menu). Its tab disappears
/// and its neighbours take its place; the area remembers where it was.
void Rdock_area_hide_panel(Rid area, Rid panel);
/// Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden).
void Rdock_area_open_panel(Rid area, Rid panel);
/// Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab.
int Rdock_area_is_panel_open(Rid area, Rid panel);
/// R_TRUE: the close button of a tab hides its panel
/// (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
/// The close callback is asked first either way.
void Rdock_area_set_close_hides(Rid area, int hides);
/// Brings the tab of a panel to the front.
void Rdock_area_show_panel(Rid area, Rid panel);
/// Returns: R_TRUE when the panel is the one shown in its group of tabs.
int Rdock_area_is_panel_shown(Rid area, Rid panel);
/// R_FALSE stops the user from moving the panels (the borders can still be dragged).
void Rdock_area_set_movable(Rid area, int movable);
/// Describes how the panels are arranged, as a short text to keep
/// in a settings file. Panels are named by their widget name
/// (Rwidget_set_name): unnamed panels are not part of the description.
/// Returns: A string valid until the next call.
const(char)* Rdock_area_save_layout(Rid area);
/// Arranges the panels as a saved description says. Panels of the
/// area that the description does not name keep a place; names it has
/// that match no panel are ignored in legacy descriptions. Versioned
/// descriptions with floating cards reject unknown or duplicate names.
/// Returns: R_FALSE when the text is not a layout (nothing is changed).
int Rdock_area_load_layout(Rid area, const(char)* layout);
void Rdock_area_set_close_callback(Rid area, RDockCloseCallback callback, void* user_data);
/// Tearing: a tab dragged out of the area takes its panel to a
/// window of its own (a floating area of the same family), and a tab
/// dragged from such a window over the area docks it back where it is
/// dropped. A double click on the tab of a floating window, or closing
/// that window, puts its panels back where they were. Dragging the only
/// tab of a floating window moves the window. R_TRUE by default; XML:
/// Tearable="false". The functions of this area that take a panel also
/// work on its panels that are in floating windows.
void Rdock_area_set_tearable(Rid area, int tearable);
int Rdock_area_is_tearable(Rid area);
/// Default for future floats/tears; existing floating panels keep their mode.
void Rdock_area_set_float_mode(Rid area, RDockFloatMode mode);
/// How the windows of torn-off panels are made (native windows,
/// R_DOCK_FLOAT_WINDOW; in-window cards are not windows).
/// flags    RWindowFlags they are created with: R_WINDOW_NO_RESIZE,
///                 R_WINDOW_BORDERLESS, R_WINDOW_CUSTOM_HEADER and
///                 R_WINDOW_TRANSPARENT (the others are ignored).
///                 R_WINDOW_DEFAULT by default.
/// callback May be NULL: the floating area is the whole window.
/// Dragging the only tab of such a window still moves it, and closing
/// it (its header bar's close button too) docks its panels back.
void Rdock_area_set_float_window(Rid area, uint flags, RDockFloatWindowCallback callback, void* user_data);
/// Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y. Returns its containing window.
Rid Rdock_area_float_panel(Rid area, Rid panel, int x, int y);
/// A floating panel goes back where it was in the area.
void Rdock_area_dock_panel(Rid area, Rid panel);
/// The window a floating panel is in, R_INVALID_ID when it is docked in the area.
Rid Rdock_area_get_panel_window(Rid area, Rid panel);
void Rdock_area_set_changed_callback(Rid area, RDockChangedCallback callback, void* user_data);
Rid Risland_create();
/// Unfolds or folds the island. The changed callback is not called.
void Risland_set_expanded(Rid island, int expanded);
int Risland_is_expanded(Rid island);
/// Unfolds the island, and folds it back by itself after a while:
/// to tell something to the user. It stays open while the pointer is on it.
void Risland_expand_for(Rid island, double seconds);
/// R_TRUE (default): the island unfolds under the pointer and folds back when it leaves.
void Risland_set_expand_on_hover(Rid island, int enabled);
/// R_TRUE (default): a click on the island unfolds or folds it.
void Risland_set_expand_on_click(Rid island, int enabled);
/// R_TRUE gives the island square upper corners: a notch that hangs
/// from the edge it touches, instead of a capsule that floats under it.
void Risland_set_attached(Rid island, int attached);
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
void Risland_set_notch(Rid island, int enabled);
int Risland_get_notch(Rid island);
/// R_TRUE while the island is in the camera housing of the screen.
int Risland_is_in_notch(Rid island);
void Risland_set_changed_callback(Rid island, RIslandChangedCallback callback, void* user_data);
/// Shows a widget (usually an island) floating at the top of a
/// window, in the middle, above its content. The window takes ownership;
/// the previous one is deleted. R_INVALID_ID removes it. The padding of
/// its slot (Rslot_set_padding) is its distance from the top edge.
void Rwindow_set_island(Rid window, Rid widget);
Rid Rwindow_get_island(Rid window);
/// A progress bar on the icon of the application: on the button of
/// the window in the taskbar (Windows), on the icon in the Dock (macOS),
/// on the launcher (Linux). There is one icon for the whole application in
/// the Dock and the launchers: the last window that set it is shown.
/// value From 0 to 1 (not used by NONE and INDETERMINATE).
/// Returns: R_FALSE where the system shows no progress.
int Rwindow_set_taskbar_progress(Rid window, RTaskbarProgress state, float value);
/// Asks the user to look at the window when it is not the active
/// one: its taskbar button flashes (Windows), the icon bounces in the
/// Dock (macOS), the window is marked urgent (X11, the launchers of
/// Linux). `critical`: until the user comes to the window; otherwise a few
/// times. Nothing happens when the window is already the active one.
int Rwindow_request_attention(Rid window, int critical);
/// A short text on the icon of the application: a number of unread
/// messages, "!". macOS: the badge of the Dock. Windows: a small round
/// icon on the taskbar buttons of the windows, drawn from the text (one
/// to three characters fit). Linux: a number only (the text is read as
/// one; anything else shows nothing). NULL or "": no badge.
int Rtaskbar_set_badge(const(char)* text);
/// The menu of the icon of the application in the Dock (macOS),
/// above the entries of the system. A MENU without a parent: its
/// MenuItems fire as when chosen in a window (clicked callback, action),
/// and what changes in it shows the next time the menu opens.
/// R_INVALID_ID: none. R_FALSE where the system has no such menu.
int Rtaskbar_set_menu(Rid menu);
/// The tasks of the jump list of Windows (right click on the button
/// of the application in the taskbar, or on its tile in the Start menu).
/// Choosing one starts the application again with its arguments: the
/// application reads them as any other command line. count 0: none.
/// R_FALSE where there is no jump list.
int Rtaskbar_set_jump_list(const(RJumpTask)* tasks, int count);
/// Returns: R_TRUE when the system shows tray icons: always on Windows and
/// macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
/// the desktop). An icon made where none runs yet appears when one starts.
int Rtray_is_supported();
/// Puts an icon of the application beside the clock. While one
/// exists, the application goes on running when its last window closes
/// (Ris_running): Rquit (or the action app.quit) ends it.
/// Returns: R_INVALID_ID where the system has none.
Rid Rtray_create();
void Rtray_destroy(Rid tray);
int Rtray_is_valid(Rid tray);
/// The picture, from tightly packed RGBA8 pixels (straight alpha);
/// the system scales it (16 to 32 pixels square fit everywhere). Copied.
void Rtray_set_icon(Rid tray, const(ubyte)* rgba, int width, int height);
/// The text shown when the pointer rests on the icon (and its title for the Linux panels).
void Rtray_set_tooltip(Rid tray, const(char)* text);
/// The menu the system shows for the icon: on a right click
/// (Windows, Linux), on a click (macOS). A MENU without a parent, whose
/// MenuItems fire as when chosen in a window; what changes in it shows
/// the next time it opens. R_INVALID_ID: none.
void Rtray_set_menu(Rid tray, Rid menu);
/// Called on a click: the left button (activate), the right one
/// when there is no menu, the middle one. On macOS an icon with a menu
/// opens it instead.
void Rtray_set_clicked_callback(Rid tray, RTrayClickedCallback callback, void* user_data);
/// A short text shown beside the icon (macOS menu bar), drawn by the
/// system in its own font and colors; the item widens to fit it. NULL or
/// "": the icon alone. Systems that show no text there ignore it (the
/// tooltip is the place for it).
void Rtray_set_title(Rid tray, const(char)* text);
/// Where the icon is on the screen, in the units and coordinates of
/// Rwindow_set_position (a window can then open just under it).
/// Returns: R_FALSE when the system does not tell (the outputs are then 0).
int Rtray_get_rect(Rid tray, int* x, int* y, int* width, int* height);
Rid Rcolor_picker_create();
/// Sets the color (0..1 each). The callback is not called.
void Rcolor_picker_set_color(Rid picker, float r, float g, float b, float a);
void Rcolor_picker_get_color(Rid picker, float* r, float* g, float* b, float* a);
/// The same color as hue (0..360), saturation and value (0..1).
/// The picker remembers the hue of a gray and the saturation of black,
/// which red, green and blue cannot tell.
void Rcolor_picker_set_hsv(Rid picker, float hue, float saturation, float value);
void Rcolor_picker_get_hsv(Rid picker, float* hue, float* saturation, float* value);
/// Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
/// '#' may be left out) or one of the color names of the XML attributes.
/// A code without opacity leaves the opacity as it is.
/// Returns: R_FALSE when the text is not a color (the color is unchanged).
int Rcolor_picker_set_hex(Rid picker, const(char)* text);
/// Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes.
const(char)* Rcolor_picker_get_hex(Rid picker);
/// R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque.
void Rcolor_picker_set_alpha_enabled(Rid picker, int enabled);
/// The color shown next to the current one, to compare with what
/// was there before: clicking it comes back to it. Rcolor_picker_set_color
/// does not change it; a popup picker takes it when it opens.
void Rcolor_picker_set_previous_color(Rid picker, float r, float g, float b, float a);
/// Adds a color to the row of swatches: one click takes it.
void Rcolor_picker_add_swatch(Rid picker, float r, float g, float b, float a);
void Rcolor_picker_clear_swatches(Rid picker);
int Rcolor_picker_get_swatch_count(Rid picker);
/// R_TRUE turns the widget into a swatch that opens the picker in a popup.
void Rcolor_picker_set_popup(Rid picker, int popup);
/// R_TRUE hides the code and the numbers: only the square, the strips and the swatches.
void Rcolor_picker_set_compact(Rid picker, int compact);
void Rcolor_picker_set_changed_callback(Rid picker, RColorChangedCallback callback, void* user_data);
/// Red, green, blue (0..1) to hue (0..360), saturation, value (0..1).
void Rcolor_rgb_to_hsv(float r, float g, float b, float* hue, float* saturation, float* value);
void Rcolor_hsv_to_rgb(float hue, float saturation, float value, float* r, float* g, float* b);
Rid Rtimeline_create();
/// Length of the sequence. The view and the playhead stay within 0 .. duration.
void Rtimeline_set_duration(Rid timeline, double seconds);
double Rtimeline_get_duration(Rid timeline);
/// Moves the playhead. The time callback is not called.
void Rtimeline_set_time(Rid timeline, double seconds);
double Rtimeline_get_time(Rid timeline);
/// Frames per second. With a frame rate the ruler counts in
/// frames ("2:12" is second 2, frame 12) and everything snaps to frames;
/// 0 (default) counts in seconds and snaps to the marks of the ruler.
void Rtimeline_set_frame_rate(Rid timeline, double frames_per_second);
double Rtimeline_get_frame_rate(Rid timeline);
/// R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move).
void Rtimeline_set_snapping(Rid timeline, int enabled);
/// The part of the sequence that is shown. Zooming is showing less.
void Rtimeline_set_view(Rid timeline, double start, double end);
void Rtimeline_get_view(Rid timeline, double* start, double* end);
/// Makes the playhead run by itself, at the speed of the clock,
/// calling the time callback at each frame; at the end it stops, or
/// starts again with Rtimeline_set_loop.
void Rtimeline_set_playing(Rid timeline, int playing);
int Rtimeline_is_playing(Rid timeline);
void Rtimeline_set_loop(Rid timeline, int loop);
/// Width of the column of the names of the tracks. 0 (default): fits the longest name.
void Rtimeline_set_header_width(Rid timeline, float width);
/// Returns: The width of the column of the names, as laid out now.
float Rtimeline_get_header_width(Rid timeline);
/// Height of the ruler of time (and of the markers' flags band). 0 (default): automatic.
void Rtimeline_set_ruler_height(Rid timeline, float height);
float Rtimeline_get_ruler_height(Rid timeline);
/// Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic.
void Rtimeline_set_default_track_height(Rid timeline, float height);
float Rtimeline_get_default_track_height(Rid timeline);
/// Returns: The track, or 0. Tracks are shown in the order they were added.
int Rtimeline_add_track(Rid timeline, const(char)* name);
/// Removes a track and everything on it.
void Rtimeline_remove_track(Rid timeline, int track);
int Rtimeline_get_track_count(Rid timeline);
/// Returns: The index-th track from the top, or 0.
int Rtimeline_get_track(Rid timeline, int index);
void Rtimeline_set_track_name(Rid timeline, int track, const(char)* name);
const(char)* Rtimeline_get_track_name(Rid timeline, int track);
/// Color of the clips and keys of the track that have none of their own.
void Rtimeline_set_track_color(Rid timeline, int track, float r, float g, float b);
/// Height of the track in logical units; 0 = the default.
void Rtimeline_set_track_height(Rid timeline, int track, float height);
/// A locked track shows its items but does not let the user change them.
void Rtimeline_set_track_locked(Rid timeline, int track, int locked);
/// A muted track is drawn dimmed; what muting means is up to the application.
void Rtimeline_set_track_muted(Rid timeline, int track, int muted);
/// A property of the look of a track: "ClipStyle" (Solid,
/// Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
/// "KeySize", "ClipRadius", "Background" (its lane), or a part and a
/// property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
/// the one of the timeline.
/// Returns: R_FALSE when the name or the value is not one.
int Rtimeline_set_track_style(Rid timeline, int track, const(char)* property, const(char)* value);
int Rtimeline_is_track_muted(Rid timeline, int track);
/// Returns: The clip, or 0 when the track does not exist.
int Rtimeline_add_clip(Rid timeline, int track, double start, double length, const(char)* label);
/// Returns: The key, or 0.
int Rtimeline_add_key(Rid timeline, int track, double time);
/// A named moment of the whole sequence, shown on the ruler and across the tracks.
int Rtimeline_add_marker(Rid timeline, double time, const(char)* label);
void Rtimeline_remove_item(Rid timeline, int item);
/// Removes every track, clip, key and marker.
void Rtimeline_clear(Rid timeline);
RTimelineItem Rtimeline_get_item_type(Rid timeline, int item);
/// Returns: The track of a clip or of a key; 0 for a marker.
int Rtimeline_get_item_track(Rid timeline, int item);
double Rtimeline_get_item_start(Rid timeline, int item);
/// Returns: The length of a clip; 0 for a key or a marker.
double Rtimeline_get_item_length(Rid timeline, int item);
/// Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep).
void Rtimeline_set_item(Rid timeline, int item, int track, double start, double length);
void Rtimeline_set_item_label(Rid timeline, int item, const(char)* label);
const(char)* Rtimeline_get_item_label(Rid timeline, int item);
void Rtimeline_set_item_color(Rid timeline, int item, float r, float g, float b);
/// A property of the look of one clip, key or marker: "Style"
/// (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
/// property of its part ("Background", "BorderColor", "Glow",
/// "CornerRadius", "Foreground" for its label...).
int Rtimeline_set_item_style(Rid timeline, int item, const(char)* property, const(char)* value);
/// The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML).
void Rtimeline_set_preset(Rid timeline, RVisualPreset preset);
RVisualPreset Rtimeline_get_preset(Rid timeline);
int Rtimeline_get_item_count(Rid timeline);
/// Returns: The index-th item, in the order they were added, or 0.
int Rtimeline_get_item(Rid timeline, int index);
/// Selects an item, alone or (add) with the ones already selected.
void Rtimeline_select(Rid timeline, int item, int add);
void Rtimeline_clear_selection(Rid timeline);
int Rtimeline_is_selected(Rid timeline, int item);
int Rtimeline_get_selection_count(Rid timeline);
int Rtimeline_get_selected(Rid timeline, int index);
void Rtimeline_set_time_callback(Rid timeline, RTimelineTimeCallback callback, void* user_data);
/// Called for each item the user moved, stretched or retimed, as
/// it happens. The action of the widget (OnChanged in XML) fires once
/// per gesture, when the button is released.
void Rtimeline_set_changed_callback(Rid timeline, RTimelineItemCallback callback, void* user_data);
/// Called when the selection changed; `item` is the item just clicked, or 0.
void Rtimeline_set_selection_callback(Rid timeline, RTimelineItemCallback callback, void* user_data);
/// Called when an item is double-clicked.
void Rtimeline_set_activated_callback(Rid timeline, RTimelineItemCallback callback, void* user_data);
/// Called when the user deletes an item (the Delete key), before
/// it is removed: its values can still be read. Without this callback the
/// Delete key does nothing: the application decides what can be deleted.
void Rtimeline_set_removed_callback(Rid timeline, RTimelineItemCallback callback, void* user_data);
Rid Rnode_graph_create();
/// x,y Top-left corner of the node, in the units of the canvas.
int Rnode_graph_add_node(Rid graph, const(char)* title, float x, float y);
/// Removes a node, its pins, their links, and the widget it holds.
void Rnode_graph_remove_node(Rid graph, int node);
void Rnode_graph_clear(Rid graph);
int Rnode_graph_get_node_count(Rid graph);
int Rnode_graph_get_node(Rid graph, int index);
void Rnode_graph_set_node_title(Rid graph, int node, const(char)* title);
const(char)* Rnode_graph_get_node_title(Rid graph, int node);
void Rnode_graph_set_node_position(Rid graph, int node, float x, float y);
void Rnode_graph_get_node_position(Rid graph, int node, float* x, float* y);
/// Size of a node on the canvas: Raven works it out from its title, its pins and its content.
void Rnode_graph_get_node_size(Rid graph, int node, float* width, float* height);
/// Color of the header of the node; without one it takes the accent color of the theme.
void Rnode_graph_set_node_color(Rid graph, int node, float r, float g, float b);
/// A property of the look of one node: "HeaderStyle" (Solid,
/// Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
/// "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
/// "Icon" (an image file shown before its title), or a part and a property
/// ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
/// one of the graph.
/// Returns: R_FALSE when the name or the value is not one.
int Rnode_graph_set_node_style(Rid graph, int node, const(char)* property, const(char)* value);
/// Puts a widget inside the node, under its pins: the graph owns
/// it from now on. R_INVALID_ID removes (and deletes) the one it had.
void Rnode_graph_set_node_content(Rid graph, int node, Rid widget);
Rid Rnode_graph_get_node_content(Rid graph, int node);
/// Name of the node, the `Name` of its XML element: what
/// <Link From="name.pin"> and Rnode_graph_find_node look for. Not shown.
void Rnode_graph_set_node_name(Rid graph, int node, const(char)* name);
const(char)* Rnode_graph_get_node_name(Rid graph, int node);
/// Returns: The node of that name, or 0.
int Rnode_graph_find_node(Rid graph, const(char)* name);
/// Value the application attaches to a node.
void Rnode_graph_set_node_user_data(Rid graph, int node, void* user_data);
void* Rnode_graph_get_node_user_data(Rid graph, int node);
/// type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0.
int Rnode_graph_add_input(Rid graph, int node, const(char)* label, const(char)* type);
int Rnode_graph_add_output(Rid graph, int node, const(char)* label, const(char)* type);
void Rnode_graph_remove_pin(Rid graph, int pin);
int Rnode_graph_get_pin_node(Rid graph, int pin);
int Rnode_graph_is_pin_output(Rid graph, int pin);
const(char)* Rnode_graph_get_pin_label(Rid graph, int pin);
const(char)* Rnode_graph_get_pin_type(Rid graph, int pin);
/// Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label.
void Rnode_graph_set_pin_name(Rid graph, int pin, const(char)* name);
/// Returns: The pin of a node with that name (or label), or 0.
int Rnode_graph_find_pin(Rid graph, int node, const(char)* name);
/// Where a pin is on the canvas (the middle of its dot).
void Rnode_graph_get_pin_position(Rid graph, int pin, float* x, float* y);
/// Returns: The index-th input (or output) of a node, or 0.
int Rnode_graph_get_input(Rid graph, int node, int index);
int Rnode_graph_get_output(Rid graph, int node, int index);
/// Color of the pins of a type and of the links between them.
void Rnode_graph_set_type_color(Rid graph, const(char)* type, float r, float g, float b);
/// A property of the pins of a type and of their links: "Shape"
/// (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
/// "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
int Rnode_graph_set_type_style(Rid graph, const(char)* type, const(char)* property, const(char)* value);
/// The same for one pin ("Shape", "Size", "Glow", "Color").
int Rnode_graph_set_pin_style(Rid graph, int pin, const(char)* property, const(char)* value);
/// Links an output to an input, as the user does by dragging.
/// The connect callback is not asked.
/// Returns: The link; 0 when the pins cannot be linked (two inputs, the
/// same node, different types).
int Rnode_graph_connect(Rid graph, int output_pin, int input_pin);
void Rnode_graph_disconnect(Rid graph, int link);
int Rnode_graph_get_link_count(Rid graph);
int Rnode_graph_get_link(Rid graph, int index);
int Rnode_graph_get_link_output(Rid graph, int link);
int Rnode_graph_get_link_input(Rid graph, int link);
/// Returns: The link that arrives at an input pin, or 0.
int Rnode_graph_get_input_link(Rid graph, int input_pin);
/// Adds a group: a titled frame behind the nodes, to say what a part
/// of the graph is for. Dragged by its title, it takes along the nodes and
/// the groups that are whole inside it; its corner resizes it. x, y: its
/// top-left corner on the canvas. Returns its number (never that of a
/// node), or 0.
int Rnode_graph_add_group(Rid graph, const(char)* title, float x, float y, float width, float height);
/// Removes a group; what it holds stays.
void Rnode_graph_remove_group(Rid graph, int group);
int Rnode_graph_get_group_count(Rid graph);
int Rnode_graph_get_group(Rid graph, int index);
void Rnode_graph_set_group_title(Rid graph, int group, const(char)* title);
const(char)* Rnode_graph_get_group_title(Rid graph, int group);
/// Moves or resizes a group alone: the nodes stay where they are.
void Rnode_graph_set_group_rect(Rid graph, int group, float x, float y, float width, float height);
void Rnode_graph_get_group_rect(Rid graph, int group, float* x, float* y, float* width, float* height);
/// Color of the frame and of its title; a negative component restores the color of the look.
void Rnode_graph_set_group_color(Rid graph, int group, float r, float g, float b);
int Rnode_graph_is_group_selected(Rid graph, int group);
/// The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group).
int Rnode_graph_get_group_at(Rid graph, float x, float y);
/// What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit).
void Rnode_graph_set_view(Rid graph, float center_x, float center_y, float zoom);
void Rnode_graph_get_view(Rid graph, float* center_x, float* center_y, float* zoom);
/// Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now.
void Rnode_graph_to_canvas(Rid graph, float x, float y, float* canvas_x, float* canvas_y);
void Rnode_graph_from_canvas(Rid graph, float canvas_x, float canvas_y, float* x, float* y);
/// Moves and zooms so that every node shows.
void Rnode_graph_frame_all(Rid graph);
/// R_FALSE hides the grid of dots (shown by default).
void Rnode_graph_set_grid_visible(Rid graph, int visible);
/// R_TRUE shows the whole graph, small, in the bottom right corner
/// (Minimap="true" in XML; hidden by default): its nodes in their colors,
/// and a frame around what the widget shows. A press there brings the
/// view, a drag moves it. A graph too small for it does not show it.
void Rnode_graph_set_minimap(Rid graph, int visible);
int Rnode_graph_get_minimap(Rid graph);
/// The pulses of light that run along the links, from output to
/// input. By default they run while the pointer is over the graph, and
/// the window rests the rest of the time. R_TRUE makes them run all the
/// time (the window then draws without pause); R_FALSE stops them.
void Rnode_graph_set_flow_visible(Rid graph, int visible);
/// R_TRUE: the user can look but not move, link or delete.
void Rnode_graph_set_read_only(Rid graph, int read_only);
/// The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML).
void Rnode_graph_set_preset(Rid graph, RVisualPreset preset);
RVisualPreset Rnode_graph_get_preset(Rid graph);
void Rnode_graph_select_node(Rid graph, int node, int add);
void Rnode_graph_clear_selection(Rid graph);
int Rnode_graph_is_node_selected(Rid graph, int node);
int Rnode_graph_get_selection_count(Rid graph);
int Rnode_graph_get_selected_node(Rid graph, int index);
void Rnode_graph_set_connect_callback(Rid graph, RNodeGraphConnectCallback callback, void* user_data);
/// Called after the user made a link, and before a link the user removed goes (its pins can still be read).
void Rnode_graph_set_linked_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data);
void Rnode_graph_set_unlinked_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data);
/// Called for each node the user moved, when the button is released.
void Rnode_graph_set_moved_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data);
/// Called when the selection changed; `item` is the node just clicked, or 0.
void Rnode_graph_set_selection_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data);
/// Called when the user deletes a node (the Delete key), before
/// it is removed. Without this callback the Delete key only removes
/// links: the application decides whether nodes can be deleted.
void Rnode_graph_set_removed_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data);
/// Called for each group the user moved or resized, when the button is released; the nodes that moved with it are told as usual.
void Rnode_graph_set_group_changed_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data);
/// Called when the user deletes a selected group (the Delete key),
/// before it is removed. Without this callback the Delete key leaves the
/// groups.
void Rnode_graph_set_group_removed_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data);
/// Called when the user double-clicks a node (to open what it stands for).
void Rnode_graph_set_activated_callback(Rid graph, RNodeGraphItemCallback callback, void* user_data);
void Rnode_graph_set_context_callback(Rid graph, RNodeGraphContextCallback callback, void* user_data);
/// Double click on the empty canvas (`item` 0): the application acts
/// there (a search to add a node...). Without this callback it frames all nodes.
void Rnode_graph_set_canvas_activated_callback(Rid graph, RNodeGraphPointCallback callback, void* user_data);
/// A wire the user pulled from a pin was released on nothing: `item` is
/// that pin, x, y where it was dropped (to offer a node to connect it to). The
/// wire draws back as usual.
void Rnode_graph_set_wire_dropped_callback(Rid graph, RNodeGraphPointCallback callback, void* user_data);
/// A pin was clicked, not dragged (`item` is the pin, x, y on the canvas):
/// the application may link in two clicks (Rnode_graph_set_pin_emphasis shows where
/// the second may go). With this callback such a click neither detaches the wire
/// of an input nor counts as a wire dropped on nothing.
void Rnode_graph_set_pin_clicked_callback(Rid graph, RNodeGraphPointCallback callback, void* user_data);
/// The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0.
int Rnode_graph_get_node_at(Rid graph, float x, float y);
/// The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin).
int Rnode_graph_get_pin_at(Rid graph, float x, float y);
/// The link under a point of the widget, or 0 (hidden links are never under it).
int Rnode_graph_get_link_at(Rid graph, float x, float y);
/// R_TRUE: this input keeps every link made to it (a state that several
/// transitions enter) instead of one. Pulling a wire from it starts a new one.
void Rnode_graph_set_pin_multiple(Rid graph, int pin, int multiple);
/// R_TRUE: the node is running (live debug) : a soft ring breathes around it.
void Rnode_graph_set_node_active(Rid graph, int node, int active);
/// Color of that ring (the success color of the theme by default).
void Rnode_graph_set_node_active_color(Rid graph, int node, float r, float g, float b);
/// R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph).
void Rnode_graph_set_node_deletable(Rid graph, int node, int deletable);
/// Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph).
void Rnode_graph_set_node_shown(Rid graph, int node);
/// The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output.
void Rnode_graph_set_link_shown(Rid graph, int link);
/// An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it.
void Rnode_graph_set_node_icon(Rid graph, int node, Rid texture);
/// A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it.
void Rnode_graph_set_node_badge(Rid graph, int node, const(char)* text);
/// A short text in a chip of the pin's color outside the node, beside the pin
/// (left of an input, right of an output): the name of what goes out or comes in
/// there, as a net label of a schematic. NULL or "" removes it.
void Rnode_graph_set_pin_tag(Rid graph, int pin, const(char)* text);
/// R_TRUE: the link stays (its pins are linked, the application keeps
/// it) but is not drawn and not picked: its two ends are shown otherwise (pin
/// tags naming it, as the labels of a schematic stand for a wire).
void Rnode_graph_set_link_hidden(Rid graph, int link, int hidden);
/// How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
/// to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
void Rnode_graph_set_pin_emphasis(Rid graph, int pin, int emphasis);
/// The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin.
int Rnode_graph_get_tag_at(Rid graph, float x, float y);
/// R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
/// thicker edge) — every tag of one net lit while the pointer is on one of them.
void Rnode_graph_set_pin_tag_lit(Rid graph, int pin, int lit);
/// Pin labels wider than `width` (logical units) are cut short with an
/// ellipsis and the nodes are laid out with them so (compact ports); 0, the
/// default, shows every label whole.
void Rnode_graph_set_pin_label_width(Rid graph, float width);
float Rnode_graph_get_pin_label_width(Rid graph);
/// Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color.
void Rnode_graph_set_node_badge_color(Rid graph, int node, float r, float g, float b);
Rid Rblock_editor_create();
/// A kind of block, and its block in the palette. Returns its index, -1 on an error.
int Rblock_editor_add_kind(Rid editor, const(char)* name, const(char)* label, RBlockShape shape, const(char)* category);
/// Color of the blocks of a category (Raven picks one from its name otherwise).
void Rblock_editor_set_category_color(Rid editor, const(char)* category, float r, float g, float b);
void Rblock_editor_set_palette_visible(Rid editor, int visible);
/// A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error.
int Rblock_editor_add_block(Rid editor, const(char)* kind, float x, float y);
/// Removes a block and everything that hangs under it.
void Rblock_editor_remove_block(Rid editor, int block);
void Rblock_editor_clear(Rid editor);
/// Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there.
int Rblock_editor_attach(Rid editor, int block, int target, RBlockPlace place, int index);
/// Takes a block (with what is under it) out: a script of its own at x, y.
void Rblock_editor_detach(Rid editor, int block, float x, float y);
int Rblock_editor_get_script_count(Rid editor);
/// The top block of a script.
int Rblock_editor_get_script(Rid editor, int index);
const(char)* Rblock_editor_get_kind(Rid editor, int block);
/// The block under it, 0 if none.
int Rblock_editor_get_next(Rid editor, int block);
int Rblock_editor_get_mouth_count(Rid editor, int block);
/// The first block in a mouth of a C block, 0 if empty.
int Rblock_editor_get_body(Rid editor, int block, int mouth);
int Rblock_editor_get_slot_count(Rid editor, int block);
/// The value block in a slot, 0 if the slot holds a typed value.
int Rblock_editor_get_input(Rid editor, int block, int slot);
/// The typed value of a slot.
const(char)* Rblock_editor_get_value(Rid editor, int block, int slot);
void Rblock_editor_set_value(Rid editor, int block, int slot, const(char)* value);
/// Where a block hangs: the block it hangs from (0: the top of a script).
int Rblock_editor_get_parent(Rid editor, int block, RBlockPlace* place, int* index);
void Rblock_editor_get_position(Rid editor, int block, float* x, float* y);
/// R_TRUE: the block is running: a halo breathes around it.
void Rblock_editor_set_block_glow(Rid editor, int block, int glow);
/// Every script as text (valid until the next call).
const(char)* Rblock_editor_save(Rid editor);
/// Replaces the scripts with those of a text from Rblock_editor_save.
int Rblock_editor_load(Rid editor, const(char)* text);
void Rblock_editor_set_changed_callback(Rid editor, RBlockEditorCallback callback, void* user_data);
void Rblock_editor_set_clicked_callback(Rid editor, RBlockEditorCallback callback, void* user_data);
void Rblock_editor_set_context_callback(Rid editor, RBlockEditorContextCallback callback, void* user_data);
/// The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in).
void Rblock_editor_set_slot_options(Rid editor, const(char)* kind, int slot, const(char)* options);
/// R_FALSE: the kind is not in the palette (its blocks stay where they are).
void Rblock_editor_set_kind_visible(Rid editor, const(char)* kind, int visible);
/// A new label for a kind (a function that takes one more input...).
/// The blocks of that kind keep the values of the slots that are still there.
int Rblock_editor_set_kind_label(Rid editor, const(char)* kind, const(char)* label);
/// R_FALSE: the user cannot delete the block (the entry of a function). Not saved.
void Rblock_editor_set_block_deletable(Rid editor, int block, int deletable);
int Rblock_editor_get_selection_count(Rid editor);
int Rblock_editor_get_selected(Rid editor, int index);
/// Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears).
void Rblock_editor_select(Rid editor, int block, int add);
/// Pan (canvas units at the top left) and zoom.
void Rblock_editor_get_view(Rid editor, float* x, float* y, float* zoom);
void Rblock_editor_set_view(Rid editor, float x, float y, float zoom);
/// The differences between two texts as a unified diff (the format
/// of `diff -u` and `git diff`), with `context` unchanged lines around each
/// change (3 is usual). `left_name` and `right_name` follow `---` and `+++`
/// (NULL: "a" and "b"). `flags`: RDiffFlags. It touches nothing else of
/// the library: it may be called from any thread.
/// Returns: The patch followed by a '\0' (an empty text when the texts are
/// the same), to release with Rmemory_free; NULL when a text is NULL.
/// `size` receives its length in bytes, and may be NULL.
char* Rdiff_unified(const(char)* left, const(char)* right, const(char)* left_name, const(char)* right_name, int context, uint flags, size_t* size);
/// The number of changes (runs of lines removed and / or added) between two texts. Any thread.
int Rdiff_count_changes(const(char)* left, const(char)* right, uint flags);
Rid Rdiff_view_create();
/// The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n".
void Rdiff_view_set_texts(Rid diff_view, const(char)* left, const(char)* right);
/// Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code.
void Rdiff_view_set_names(Rid diff_view, const(char)* left_name, const(char)* right_name);
/// Compares two files. Their paths become the names unless names
/// were given. Returns: R_FALSE when a file cannot be read (it is compared
/// as empty).
int Rdiff_view_load_files(Rid diff_view, const(char)* left_path, const(char)* right_path);
/// Shows a patch (unified diff: the output of `git diff`, `diff -u`)
/// instead of two texts: each file with its name, each hunk with its header.
/// Returns: R_FALSE when the text holds no hunk (nothing is shown).
int Rdiff_view_set_patch(Rid diff_view, const(char)* patch);
void Rdiff_view_set_mode(Rid diff_view, RDiffViewMode mode);
RDiffViewMode Rdiff_view_get_mode(Rid diff_view);
/// Unchanged lines shown around each change (3 by default); the
/// others are folded. A negative number shows every line.
void Rdiff_view_set_context(Rid diff_view, int lines);
int Rdiff_view_get_context(Rid diff_view);
/// How lines are compared: RDiffFlags (0 by default). Not used by a patch.
void Rdiff_view_set_flags(Rid diff_view, uint flags);
uint Rdiff_view_get_flags(Rid diff_view);
/// Marks the words that changed inside a changed line (default R_TRUE).
void Rdiff_view_set_word_diff(Rid diff_view, int enabled);
/// Shows the numbers of the lines (default R_TRUE).
void Rdiff_view_set_line_numbers(Rid diff_view, int visible);
/// Colors the code as the text editor does: a language name of
/// Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
/// NULL (default) to guess it from the extension of the names.
void Rdiff_view_set_language(Rid diff_view, const(char)* language);
/// The number of changes: runs of lines removed and / or added.
int Rdiff_view_get_change_count(Rid diff_view);
/// Where a change is: its first line and its number of lines on
/// each side (a count of 0: nothing on that side; the line is then the one
/// after which the other side's lines go). Returns: R_FALSE when there is
/// no such change.
int Rdiff_view_get_change(Rid diff_view, int change, int* left_line, int* left_count, int* right_line, int* right_count);
/// Scrolls to a change (from 0) and marks it as the current one.
void Rdiff_view_go_to_change(Rid diff_view, int change);
/// The current change, -1 before the first one is gone to.
int Rdiff_view_get_current_change(Rid diff_view);
/// Goes to the next / previous change. Returns: Its index, -1 when there is none.
int Rdiff_view_next_change(Rid diff_view);
int Rdiff_view_prev_change(Rid diff_view);
/// The rows shown, folds, hunk headers and notes included.
int Rdiff_view_get_row_count(Rid diff_view);
/// What a row shows, and the numbers of its lines (0 for a side it
/// has no line of). A fold gives the first line it hides on each side.
RDiffRowKind Rdiff_view_get_row(Rid diff_view, int row, int* left_line, int* right_line);
/// The text of a row on one side (in unified mode the side does not
/// matter for a line); a fold, a hunk, a file or a note give their label.
/// Valid until the next call. "" when there is none.
const(char)* Rdiff_view_get_row_text(Rid diff_view, int row, RDiffSide side);
/// Shows the lines of a fold. Returns: R_FALSE when the row is not a fold.
int Rdiff_view_expand(Rid diff_view, int row);
/// The first row at the top of the view; Rdiff_view_scroll_to_row brings one there.
int Rdiff_view_get_first_visible_row(Rid diff_view);
void Rdiff_view_scroll_to_row(Rid diff_view, int row);
/// Attaches a short note to a line (a review comment, an error): a
/// mark in the gutter and the text in a row under the line, which is never
/// folded away. Several notes may go to one line.
void Rdiff_view_add_annotation(Rid diff_view, RDiffSide side, int line, const(char)* text);
void Rdiff_view_clear_annotations(Rid diff_view);
/// The text selected by the user ("" when none), one line after another.
const(char)* Rdiff_view_get_selected_text(Rid diff_view);
/// Called when a line or its number is clicked (the action of the widget is fired too).
void Rdiff_view_set_line_clicked_callback(Rid diff_view, RDiffViewLineCallback callback, void* user_data);
Rid Rmermaid_view_create(const(char)* source);
/// The text of the diagram (NULL: none). It is read and laid out again.
void Rmermaid_view_set_source(Rid view, const(char)* source);
const(char)* Rmermaid_view_get_source(Rid view);
/// Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be read.
int Rmermaid_view_load_file(Rid view, const(char)* path);
/// The kind of diagram read; R_MERMAID_NONE for an empty text or an error.
RMermaidKind Rmermaid_view_get_kind(Rid view);
/// The line (from 1) of the first error of the text; 0 when it was read.
int Rmermaid_view_get_error_line(Rid view);
/// What the error is ("unknown statement \"foo\""); "" when none.
const(char)* Rmermaid_view_get_error(Rid view);
/// "flowchart with 12 nodes and 11 links": the accessible name of the view.
const(char)* Rmermaid_view_get_summary(Rid view);
/// The nodes of a flowchart, state, class, ER or mindmap diagram,
/// the participants of a sequence diagram, the tasks of a Gantt chart, the
/// series of an XY chart, the periods of a timeline, the commits of a git
/// graph, or the slices of a pie.
int Rmermaid_view_get_node_count(Rid view);
/// A node: its name in the text, its label, and its rectangle in the
/// units of the diagram (Rmermaid_view_get_scale gives the size on screen).
/// Any pointer may be NULL. The texts are valid until the source changes.
/// Returns: R_FALSE when `index` is out of range.
int Rmermaid_view_get_node(Rid view, int index, const(char)** id, const(char)** label, float* x, float* y, float* width, float* height);
/// Links of a flowchart, state, class, ER or mindmap diagram, Gantt dependencies, git commit links, or sequence messages.
int Rmermaid_view_get_edge_count(Rid view);
/// The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label.
int Rmermaid_view_get_edge(Rid view, int index, int* from, int* to, const(char)** label);
/// The size of the diagram in its own units (at the font size of the widget).
void Rmermaid_view_get_diagram_size(Rid view, float* width, float* height);
void Rmermaid_view_set_fit(Rid view, RMermaidFit fit);
RMermaidFit Rmermaid_view_get_fit(Rid view);
/// A factor applied to the size of the diagram (1 by default; 0.25 to 8).
void Rmermaid_view_set_zoom(Rid view, float zoom);
float Rmermaid_view_get_zoom(Rid view);
/// The scale the diagram is drawn at: the zoom, and what the fit made of it.
float Rmermaid_view_get_scale(Rid view);
/// Writes the view as shown as a PNG file (the window is captured,
/// Rwindow_capture). Returns: R_FALSE when the view is not in a shown
/// window, the backend cannot capture, or the file cannot be written.
int Rmermaid_view_save_png(Rid view, const(char)* path);
/// Writes the diagram as an SVG file, in the colors of the theme.
int Rmermaid_view_save_svg(Rid view, const(char)* path);
/// The diagram as an SVG document, to release with Rmemory_free.
/// `size` receives its length in bytes, and may be NULL.
char* Rmermaid_view_to_svg(Rid view, size_t* size);
/// Reads a text without drawing it: what an editor checks as the
/// user types. Callable from any thread.
/// error_line Receives the line of the first error (from 1), 0 when none; may be NULL.
/// Returns: The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
RMermaidKind Rmermaid_check(const(char)* source, int* error_line);
/// What the first error of a text is ("unknown statement \"foo\""),
/// to release with Rmemory_free; NULL when the text has none. `size`
/// receives its length in bytes, and may be NULL. Callable from any thread.
char* Rmermaid_check_message(const(char)* source, size_t* size);
/// Shows a widget as a dialog of a window. The window takes
/// ownership of `content`: it is deleted when the dialog closes, so read
/// what you need from it before, or in `closed`.
/// The Escape key dismisses the dialog (result 0).
void Rdialog_open(Rid window, Rid content, RDialogClosedCallback closed, void* user_data);
/// Closes the dialog that contains a widget (the content itself or
/// anything inside it: the button that was clicked).
/// result Passed to the closed callback and returned by Rdialog_run.
void Rdialog_close(Rid widget, int result);
/// Shows a dialog and waits until it closes. Returns its result.
int Rdialog_run(Rid window, Rid content);
/// Shows a widget as a popup over the window, its top-left corner at
/// x, y (window coordinates; moved to stay inside the window): a search box,
/// a palette, a picker. Unlike a dialog it does not block the window: a click
/// outside it, or Escape, closes it. The application keeps the content (it is
/// not deleted on close) and can open it again. `closed` (may be NULL) is
/// called when it closes, with the result given to Rpopup_close (0 when dismissed).
/// The content draws its own background (a Border with a Background...).
void Rpopup_open(Rid window, Rid content, float x, float y, RDialogClosedCallback closed, void* user_data);
/// Closes the popup that contains a widget (the content or anything inside it).
void Rpopup_close(Rid widget, int result);
/// Returns: R_TRUE while the widget is shown as a popup.
int Rpopup_is_open(Rid content);
/// Returns: R_TRUE while a dialog is shown in the window.
int Rwindow_has_dialog(Rid window);
/// Shows a message with buttons and waits for the answer.
/// window R_INVALID_ID: the first window of the application.
/// title  May be NULL.
RMessageResult Rmessage_box(Rid window, const(char)* title, const(char)* text, RMessageButtons buttons);
/// Asks for a file to open.
/// desc May be NULL.
/// Returns: The path (UTF-8), valid until the next file dialog, or NULL when the user cancelled.
const(char)* Rfile_dialog_open(const(RFileDialogDesc)* desc);
/// Asks where to save a file. An existing file was confirmed by the user.
const(char)* Rfile_dialog_save(const(RFileDialogDesc)* desc);
/// Asks for a folder.
const(char)* Rfile_dialog_select_folder(const(RFileDialogDesc)* desc);
/// What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE.
int Rfile_dialog_get_result_count();
const(char)* Rfile_dialog_get_result(int index);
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
int Rfile_register_memory(const(char)* path, const(void)* data, size_t size, int copy);
void Rfile_unregister_memory(const(char)* path);
/// R_TRUE when `path` is a file registered with Rfile_register_memory.
int Rfile_is_memory(const(char)* path);
/// Whole files, with UTF-8 paths on every platform.
/// On Android and iOS, a relative path that names no file held in memory
/// and no file on disk is read from the app's package (the APK's assets/,
/// the bundle's resources), and so is every file Raven reads by its path.
/// Returns: Rfile_read: the content followed by a '\0', to release with
/// Rmemory_free; NULL when the file cannot be read. `size` may be NULL.
char* Rfile_read(const(char)* path, size_t* size);
int Rfile_write(const(char)* path, const(void)* data, size_t size);
Rid Rfile_browser_create();
void Rfile_browser_set_mode(Rid browser, RFileBrowserMode mode);
/// Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read.
int Rfile_browser_set_directory(Rid browser, const(char)* path);
const(char)* Rfile_browser_get_directory(Rid browser);
/// Reads the folder again.
void Rfile_browser_refresh(Rid browser);
/// Kinds of files the user chooses from; the first one is active. The strings are copied.
void Rfile_browser_set_filters(Rid browser, const(RFileFilter)* filters, int count);
void Rfile_browser_set_show_hidden(Rid browser, int show);
/// R_TRUE lets several files be selected (Ctrl and Shift with a click).
void Rfile_browser_set_multiple(Rid browser, int multiple);
/// R_FALSE hides the name field, the filter list and the buttons:
/// what remains is an explorer to put in a side panel. Shown by default.
void Rfile_browser_set_controls_visible(Rid browser, int visible);
/// R_FALSE hides the list of places on the left.
void Rfile_browser_set_places_visible(Rid browser, int visible);
/// Name typed in the name field (save mode).
void Rfile_browser_set_file_name(Rid browser, const(char)* name);
/// Added to a name typed without extension, in save mode.
void Rfile_browser_set_default_extension(Rid browser, const(char)* extension);
/// Paths of the selected entries. The strings are valid until the selection or the folder changes.
int Rfile_browser_get_selection_count(Rid browser);
const(char)* Rfile_browser_get_selection(Rid browser, int index);
/// Selects an entry of the folder by its name.
void Rfile_browser_select(Rid browser, const(char)* name);
void Rfile_browser_set_accepted_callback(Rid browser, RFileBrowserCallback callback, void* user_data);
/// Called by the Cancel button.
void Rfile_browser_set_cancelled_callback(Rid browser, RFileBrowserCallback callback, void* user_data);
/// Called when the selection changes; `path` is the entry under the cursor, or NULL.
void Rfile_browser_set_selection_changed_callback(Rid browser, RFileBrowserCallback callback, void* user_data);
/// Returns: R_TRUE when the system took the notification.
int Rnotification_show(const(char)* title, const(char)* body_, RNotificationUrgency urgency);
/// R_FALSE when the system shows no notifications here (Rnotification_show then always uses
/// the fallback): the null platform, no notification server on Linux, an executable outside of a
/// bundle on macOS.
int Rnotification_is_supported();
/// Called with the notifications the system could not show; NULL: none.
void Rnotification_set_fallback(RNotificationFallback callback, void* user_data);
/// Called when the user clicks a notification of Rnotification_show
/// (on the UI thread), as R_NOTIFICATION_ACTIVATED of
/// Rnotification_set_callback, which also tells which one. NULL: none.
void Rnotification_set_clicked_callback(RNotificationClickedCallback callback, void* user_data);
/// Shows a notification described by `desc` (see RNotificationDesc).
/// Returns: R_TRUE when the system took it; R_FALSE when it went to the fallback (or nowhere).
int Rnotification_show_desc(const(RNotificationDesc)* desc);
/// Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called.
void Rnotification_close(const(char)* tag);
void Rnotification_set_callback(RNotificationCallback callback, void* user_data);
/// R_TRUE (the default): a click on a notification (not on one of
/// its buttons) brings its window back before the callback is called:
/// shown again if it was hidden or minimized, in front, with the keyboard.
/// R_FALSE: the application does what it wants in the callback.
void Rnotification_set_bring_to_front(int enabled);
/// A Toast that shows the notifications the system could not show,
/// with their title, icon and buttons; a click on one, or on a button, is
/// reported to Rnotification_set_callback as for the system's. Put it in
/// an Overlay (Queue="Stack" shows several at once). It takes the place
/// of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
void Rnotification_set_fallback_toast(Rid toast);
/// Whether the notifications of the system have that feature here (R_FALSE where there are none).
int Rnotification_supports(RNotificationFeature feature);
/// What the user answered, without asking. Cheap: the platform
/// remembers it. On iOS the status of notifications is known shortly after
/// the start (R_PERMISSION_NOT_ASKED until then).
RPermissionStatus Rpermission_get_status(RPermission permission);
/// Asks the user, with the question of the system, when the status
/// is R_PERMISSION_NOT_ASKED or R_PERMISSION_DENIED; otherwise only answers
/// with the status. Several requests for the same permission share one
/// question. `callback` may be NULL.
void Rpermission_request(RPermission permission, RPermissionCallback callback, void* user_data);
/// Opens the page of the application in the Settings of the system,
/// where the user changes what was refused for good (R_PERMISSION_BLOCKED).
/// Returns: R_FALSE when the platform has no such page.
int Rpermission_open_settings();
/// Returns: The name of a permission or a status ("camera", "granted"...), for logs.
const(char)* Rpermission_to_string(RPermission permission);
const(char)* Rpermission_status_to_string(RPermissionStatus status);
/// Asks for one file to read (several with R_FILE_DIALOG_MULTIPLE). `desc` may be NULL.
void Rfile_open_async(const(RFileDialogDesc)* desc, RDeviceCallback callback, void* user_data);
/// Saves `size` bytes (copied: `data` may be freed at once) as a
/// file where the user chooses, proposed under `desc->file_name`. The
/// callback gives the file as saved: its name, and its path on desktops.
void Rfile_save_async(const(RFileDialogDesc)* desc, const(void)* data, size_t size, RDeviceCallback callback, void* user_data);
/// Same as Rfile_save_async, for a file that already exists (a path Raven can read), copied where the user chooses.
void Rfile_export_async(const(RFileDialogDesc)* desc, const(char)* path, RDeviceCallback callback, void* user_data);
/// Asks for a folder: desktops only for now (R_DEVICE_UNSUPPORTED on iOS and Android).
void Rfile_select_folder_async(const(RFileDialogDesc)* desc, RDeviceCallback callback, void* user_data);
/// Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator).
int Rcamera_is_available();
/// Shows the camera of the system to take one photo. It asks for
/// R_PERMISSION_CAMERA first when needed (R_DEVICE_DENIED when refused).
/// The photo is a JPEG file in the cache of the application, with its
/// size in pixels, upright.
void Rcamera_take_photo(RDeviceCallback callback, void* user_data);
/// Shows the photo picker of the system (desktops: a file dialog for
/// images). No permission is needed: the application only sees what the
/// user picks. Each photo is a file Raven can load (iOS: converted to JPEG
/// when it is HEIC).
/// max_count How many photos may be picked; 0: no limit.
void Rphoto_pick(int max_count, RDeviceCallback callback, void* user_data);
/// Returns: R_TRUE when the device can play haptics (a phone; never a desktop).
int Rhaptic_is_supported();
/// A short vibration, as the controls of the system play when
/// touched. Nothing happens where there are none, or when the user turned
/// them off. Returns: R_TRUE when it was handed to the system.
int Rhaptic_play(RHaptic haptic);
/// Shows the share sheet of the system with a text and / or a file,
/// to send them to another application (mail, chat, Files...). The
/// callback says R_DEVICE_DONE once something was chosen (Android: once the
/// sheet was shown; it does not tell more), R_DEVICE_CANCELLED when it was
/// closed. R_DEVICE_UNSUPPORTED on desktops.
void Rshare_show(const(RShareDesc)* desc, RDeviceCallback callback, void* user_data);
/// Sets the function that gets the answers to requests made before
/// a restart. Set it at the start, after Rinit: the answers waiting are
/// then given to it, and those that come later too, on the UI thread at a
/// later frame (never inside this call), each once. Until a callback is
/// set they are kept (Android: also across further restarts, for a day).
/// `callback` NULL keeps them again. Forgotten by Rshutdown.
void Rdevice_set_restored_callback(RDeviceRestoredCallback callback, void* user_data);
/// Shows a texture. R_INVALID_ID shows nothing.
void Rviewport_set_texture(Rid viewport, Rid texture);
/// How the texture is fitted in the widget. Default: R_STRETCH_FILL.
void Rviewport_set_stretch(Rid viewport, RStretch stretch);
/// R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up).
void Rviewport_set_flip_y(Rid viewport, int flip);
void Rviewport_set_draw_callback(Rid viewport, RViewportDrawCallback callback, void* user_data);
/// Creates (or destroys) the native child window of the viewport.
/// The viewport must already be in a window.
/// Returns: R_TRUE on success.
int Rviewport_set_native(Rid viewport, int enabled);
/// Fills `native` with the handles of the child window.
int Rviewport_get_native_handle(Rid viewport, RNativeWindow* native);
/// Size of the viewport in pixels after the last layout.
void Rviewport_get_pixel_size(Rid viewport, int* width, int* height);
void Rviewport_set_resize_callback(Rid viewport, RViewportResizeCallback callback, void* user_data);
/// R_TRUE redraws the window every frame while the viewport is
/// visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
void Rviewport_set_realtime(Rid viewport, int realtime);
void Rcustom_set_paint_callback(Rid widget, RPaintCallback callback, void* user_data);
/// Reports the desired size of the widget. Without it the widget asks for 0 x 0.
void Rcustom_set_measure_callback(Rid widget, RMeasureCallback callback, void* user_data);
/// Filled rectangle with rounded corners (radius 0 = sharp).
void Rdraw_rect(RPainter* painter, float x, float y, float width, float height, float radius, float r, float g, float b, float a);
/// Soft shadow or glow: a rounded rectangle blurred by `blur` logical units.
/// Offset the rectangle for a drop shadow, or draw it under a shape for a glow.
/// Nonpositive width, height or blur draws nothing. Uses the same primitive as Border shadows.
void Rdraw_shadow(RPainter* painter, float x, float y, float width, float height, float radius, float blur, float r, float g, float b, float a);
/// Outline of a rounded rectangle, drawn inside its bounds.
void Rdraw_rect_outline(RPainter* painter, float x, float y, float width, float height, float radius, float thickness, float r, float g, float b, float a);
void Rdraw_circle(RPainter* painter, float center_x, float center_y, float radius, float r, float g, float b, float a);
/// Anti-aliased line with round caps.
void Rdraw_line(RPainter* painter, float x0, float y0, float x1, float y1, float thickness, float r, float g, float b, float a);
/// Anti-aliased cubic Bezier curve from (x0, y0) to (x1, y1), pulled by two control points.
void Rdraw_curve(RPainter* painter, float x0, float y0, float cx0, float cy0, float cx1, float cy1, float x1, float y1, float thickness, float r, float g, float b, float a);
void Rdraw_triangle(RPainter* painter, float x0, float y0, float x1, float y1, float x2, float y2, float r, float g, float b, float a);
/// Texture stretched to a rectangle and multiplied by a tint color.
void Rdraw_image(RPainter* painter, Rid texture, float x, float y, float width, float height, float r, float g, float b, float a);
/// Draws UTF-8 text; (x, y) is the top-left corner of the first line.
/// font R_INVALID_ID uses the theme font.
/// size 0 uses R_METRIC_FONT_SIZE.
void Rdraw_text(RPainter* painter, Rid font, float size, float x, float y, const(char)* text, float r, float g, float b, float a);
/// Rounded rectangle of glass. It shows what was drawn before it,
/// frosted and bent along its rim, under a tint: (r, g, b) is the color of
/// the tint and `a` its strength (0 = clear glass, 1 = opaque color).
/// Works with any theme. Needs a backend that implements glass (the Vulkan
/// backend does).
void Rdraw_glass(RPainter* painter, float x, float y, float width, float height, float radius, float r, float g, float b, float a);
/// Animates a value from the paint callback of a custom widget.
/// Moves the spring toward `target` by the time elapsed since the last
/// frame and returns its value. While it moves, the window keeps drawing
/// frames by itself. The first call puts the spring on its target.
///
///     static RSpring size;                                  (zeroed)
///     float s = Rdraw_spring(painter, &size, hovered ? 1.0f : 0.0f, R_MOTION_BOUNCY);
///     Rdraw_circle(painter, cx, cy, 20.0f + 8.0f * s, ...);
float Rdraw_spring(RPainter* painter, RSpring* spring, float target, RMotion motion);
/// Pushes a spring away from its target (units per second): it bounces back.
void Rspring_kick(RSpring* spring, float velocity);
/// Puts a spring at rest on a value, without animation.
void Rspring_set(RSpring* spring, float value);
/// Restricts the following draws to a rectangle, intersected with the current one.
void Rdraw_push_clip_rect(RPainter* painter, float x, float y, float width, float height);
void Rdraw_pop_clip_rect(RPainter* painter);
/// A shader from SPIR-V code (a fragment shader written with
/// raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
/// when the code is not SPIR-V; a backend that refuses it reports an error
/// and the effect is drawn as a rectangle.
Rid Rshader_create(const(void)* spirv, size_t size, uint flags);
/// The same, from a .spv file (UTF-8 path, relative to the current folder).
Rid Rshader_create_from_file(const(char)* path, uint flags);
void Rshader_destroy(Rid shader);
int Rshader_is_valid(Rid shader);
uint Rshader_get_flags(Rid shader);
/// A built-in effect, created the first time it is asked for.
Rid Reffect_get(REffect effect);
/// A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID.
Rid Reffect_find(const(char)* name);
const(char)* Reffect_get_name(REffect effect);
/// Its colors and parameters when nothing else is given (Rshader_look_init uses them).
void Reffect_get_defaults(REffect effect, RShaderLook* look);
/// White to white, no parameter, no texture, square corners, animated when the shader is.
void Rshader_look_init(RShaderLook* look);
/// Fills a look with the defaults of the shader when it is a built-in effect (else Rshader_look_init).
void Rshader_look_defaults(Rid shader, RShaderLook* look);
/// From a paint callback: draws the effect over a rectangle of the
/// widget (logical units, from its top left corner).
void Rdraw_shader(RPainter* painter, Rid shader, float x, float y, float width, float height, const(RShaderLook)* look);
/// The background of a border becomes an effect (its Background,
/// if any, is drawn under it; its child over it). R_INVALID_ID removes it.
/// XML: Effect="aurora" or Effect="file.spv", EffectColor, EffectColor2,
/// EffectParams="a,b,c,d", EffectAnimate, EffectBackdrop (for a file).
void Rborder_set_effect(Rid border, Rid shader, const(RShaderLook)* look);
Rid Rborder_get_effect(Rid border);
/// Creates a window from a document whose root element is <Window>.
/// xml  UTF-8 text. It does not need to be null-terminated.
/// size Size of the text in bytes.
/// Returns: The window, or R_INVALID_ID. Parse errors are reported with
///         their line and column through the error callback (R_ERROR_XML).
Rid Rwindow_create_from_xml(const(char)* xml, size_t size);
Rid Rwindow_create_from_xml_file(const(char)* path);
/// Creates a widget tree from a document whose root element is a
/// widget. The caller owns the returned widget until it is added to a parent.
Rid Rwidget_create_from_xml(const(char)* xml, size_t size);
Rid Rwidget_create_from_xml_file(const(char)* path);
/// A folder looked into after the one of the document (see above),
/// and the first one for the documents given from memory. NULL or "": none.
void Rxml_set_base_path(const(char)* path);
/// Turns auto-loading on or off (see above). It is on by default;
/// the environment variable RAVEN_AUTO_LOAD=0 turns it off without
/// rebuilding. Turned off, the register functions are the only way in;
/// the places where paths are looked for stay the same.
void Rxml_set_auto_load(int enabled);
int Rxml_get_auto_load();
/// Turns live reload on or off. It is on by default, except in
/// the browser (Emscripten), where watching files would keep the page
/// drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
/// default without rebuilding. When off, files are never looked at again.
void Rxml_set_live_reload(int enabled);
int Rxml_get_live_reload();
void Rxml_set_reload_callback(RXmlReloadCallback callback, void* user_data);
/// Looks at the files now, without waiting for the next look
/// (there are five per second), even when live reload is off.
/// Returns: The number of files found changed.
int Rxml_check_files();
/// Reads the <Widget Name="..."> declarations of a document (its
/// root, or the children of a <Widgets> root) so that the tags they
/// declare can be used in the documents loaded afterwards.
/// Returns: The number of tags declared.
int Rxml_register_widgets(const(char)* xml, size_t size);
int Rxml_register_widgets_from_file(const(char)* path);
void Rxml_unregister_widget(const(char)* name);
int Rxml_is_widget_registered(const(char)* name);
/// The declared tags, for tools that list them.
int Rxml_get_registered_widget_count();
const(char)* Rxml_get_registered_widget_name(int index);
/// Registers a tag (or replaces what it was registered with).
/// Returns: R_FALSE when the name is the one of a widget of Raven, or when too many tags are registered (64).
int Rxml_register_tag(const(char)* tag, RXmlTagCreateCallback create, RXmlTagAttributeCallback set_attribute, void* user_data);
void Rxml_unregister_tag(const(char)* tag);
int Rxml_is_tag_registered(const(char)* tag);
/// The path of a file named in a document: as the attributes
/// Source of Raven read it, looked for where files are looked for (see
/// Rxml_set_base_path): the folder of the document being loaded (while it
/// loads) and its subfolders, the base path, the current folder, PATH.
/// When no place holds it, the path it would have next to the document
/// (else in the base path). For the attributes of the tags made by code
/// that name files.
/// Returns: The path; valid until the next call.
const(char)* Rxml_resolve_path(const(char)* path);
/// Sets a property from text, with the names and value syntax of the
/// XML attributes. Handy for scripting and data-driven tools.
/// Returns: R_TRUE when the attribute exists for this widget and the value is valid.
int Rwidget_set_attribute(Rid widget, const(char)* name, const(char)* value);
/// A new document with one element.
Rid Rxml_document_create(const(char)* root_tag);
/// Reads a text into a document. Comments are kept.
/// error When not NULL, a mistake in the text is described there
/// and nothing is reported; when NULL it goes to the error callback.
/// Returns: The document, or R_INVALID_ID.
Rid Rxml_document_parse(const(char)* xml, size_t size, RXmlError* error);
/// Reads a file. The paths written in it are relative to its folder.
Rid Rxml_document_load(const(char)* path);
/// Releases a document and its nodes. What was built from it lives on.
void Rxml_document_destroy(Rid document);
int Rxml_document_is_valid(Rid document);
Rid Rxml_document_get_root(Rid document);
/// Writes the document as text, one element per line, indented
/// with tabs. Rxml_node_get_line then says where each node was written.
/// Returns: The text, valid until the next call for this document or its destruction.
const(char)* Rxml_document_to_string(Rid document);
int Rxml_document_save(Rid document, const(char)* path);
/// Builds the widgets the document describes, as
/// Rwidget_create_from_xml does. When the root is a <Window>, builds what
/// the window would show (R_INVALID_ID when it is empty).
Rid Rxml_document_create_widget(Rid document);
/// Builds the window the document describes, as Rwindow_create_from_xml does.
Rid Rxml_document_create_window(Rid document);
int Rxml_node_is_valid(Rid node);
Rid Rxml_node_get_document(Rid node);
/// Returns: The tag of an element, "" for a comment.
const(char)* Rxml_node_get_tag(Rid node);
void Rxml_node_set_tag(Rid node, const(char)* tag);
int Rxml_node_is_comment(Rid node);
/// The text inside an element (<Label>this</Label>), or the text of a comment.
const(char)* Rxml_node_get_text(Rid node);
void Rxml_node_set_text(Rid node, const(char)* text);
Rid Rxml_node_get_parent(Rid node);
int Rxml_node_get_child_count(Rid node);
Rid Rxml_node_get_child(Rid node, int index);
/// Returns: The place of a node among the children of its parent; 0 for the root.
int Rxml_node_get_index(Rid node);
/// index Where among the children; -1 for the end.
/// Returns: The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
///         deeper than a document can be: 256 levels under the root, as
///         when a text is read. The same holds for the functions below.
Rid Rxml_node_add_child(Rid parent, const(char)* tag, int index);
Rid Rxml_node_add_comment(Rid parent, const(char)* text, int index);
/// Reads a piece of XML (one element and what it contains) and
/// adds it: what a palette, a paste or a template inserts.
Rid Rxml_node_add_xml(Rid parent, const(char)* xml, size_t size, int index);
/// Removes a node and what it contains. The root stays.
void Rxml_node_remove(Rid node);
/// Moves a node, with what it contains, under another parent of
/// the same document or elsewhere under its own.
/// index Where among the children of the new parent, counted once the node has left its place; -1 for the end.
/// Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
int Rxml_node_move(Rid node, Rid new_parent, int index);
/// Copies a node and what it contains, right after it. Returns the copy.
Rid Rxml_node_duplicate(Rid node);
/// The node as text. Valid until the next call for this document.
const(char)* Rxml_node_to_string(Rid node);
int Rxml_node_get_attribute_count(Rid node);
const(char)* Rxml_node_get_attribute_name(Rid node, int index);
const(char)* Rxml_node_get_attribute_value(Rid node, int index);
/// Returns: The value of an attribute (names are compared without case), or NULL when the node does not have it.
const(char)* Rxml_node_get_attribute(Rid node, const(char)* name);
/// Sets an attribute, added after the others when it is new. A NULL value removes it.
void Rxml_node_set_attribute(Rid node, const(char)* name, const(char)* value);
/// Returns: The line of the node, starting at 1, in the text the document
/// was read from or last written to; 0 for a node added since.
int Rxml_node_get_line(Rid node);
/// Returns: The widget (the window, for a <Window>) the node became the
/// last time the document was built, or R_INVALID_ID: never built,
/// destroyed since, or not a widget (an <Item>, a comment). A tag declared
/// with <Widget> gives the widget it stands for.
Rid Rxml_node_get_widget(Rid node);
/// Returns: The node a widget was built from, or R_INVALID_ID: not built
/// from a document, or the document is gone. The widgets inside a tag
/// declared with <Widget> all come from the node where the tag is used.
Rid Rwidget_get_xml_node(Rid widget);
/// The tags of the library, <Window> included. Those declared with <Widget> are listed by Rxml_get_registered_widget_name.
int Rxml_get_tag_count();
const(char)* Rxml_get_tag_name(int index);
/// Returns: One line about a tag, "" when there is nothing to say.
const(char)* Rxml_get_tag_description(const(char)* tag);
/// Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2.
int Rxml_get_tag_children(const(char)* tag);
/// The attributes of a tag: its own first, then those every widget
/// has, then those of its place in its parent. For a tag declared with
/// <Widget>, its own are its parameters.
int Rxml_get_attribute_count(const(char)* tag);
int Rxml_get_attribute_info(const(char)* tag, int index, RXmlAttributeInfo* info);
/// Loads a script given as text (not an XML document): its
/// functions become actions, its globals are initialized.
/// name Names it in the diagnostics (a file name); may be NULL.
/// Returns: R_FALSE when it has an error (nothing of it is installed).
int Rscript_load(const(char)* source, size_t size, const(char)* name);
/// The same from a file (.rvs).
int Rscript_load_file(const(char)* path);
/// Checks a script, or the scripts of an XML document and the
/// functions its widgets name, without running anything nor building a
/// widget. The diagnostics are reported as usual.
/// source A script, or an XML document (text that starts with '<').
/// Returns: The number of errors.
int Rscript_check(const(char)* source, size_t size, const(char)* name);
/// Returns: The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read.
int Rscript_check_file(const(char)* path);
/// Formats a script: one statement per line, blocks indented,
/// spaces around operators; comments are kept.
/// indent One level of indentation; NULL for four spaces.
/// Returns: The text, valid until the next call; NULL when the script has a
/// syntax error (it is not changed).
const(char)* Rscript_format(const(char)* source, size_t size, const(char)* indent);
/// Removes every script function (their actions are unbound) and every global. Not while a script runs.
void Rscript_reset();
/// Returns: R_TRUE when a script function has that name.
int Rscript_has_function(const(char)* name);
/// R_FALSE: the <Script> elements of the documents are read but not
/// compiled nor run (a design tool that shows interfaces without running
/// them). On by default.
void Rscript_set_enabled(int enabled);
int Rscript_is_enabled();
/// The limits of the scripts. 0 keeps a value.
/// max_instructions Instructions one invocation (an event) may run (10 000 000).
/// max_depth Calls nested (200).
/// max_memory Bytes of strings and arrays alive (64 MB).
void Rscript_set_limits(uint max_instructions, int max_depth, size_t max_memory);
void Rscript_set_log_callback(RScriptLogCallback callback, void* user_data);
void Rscript_set_diagnostic_callback(RScriptDiagnosticCallback callback, void* user_data);
/// Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an error.
int Rlocale_load_csv(const(char)* path);
/// Same, from text in memory (UTF-8).
int Rlocale_load_csv_from_memory(const(char)* csv, size_t size);
/// Forgets every table.
void Rlocale_clear();
/// Adds or replaces one text of one language.
void Rlocale_set_text(const(char)* language, const(char)* key, const(char)* text);
/// Number of languages in the tables, and their codes, in the order of the columns.
int Rlocale_get_language_count();
const(char)* Rlocale_get_language_at(int index);
/// Chooses the language: an exact code ("pt-BR"), or its first part
/// ("pt") when the tables have no such column. Every widget that shows a key
/// is updated, and the layout of the windows follows its direction (an
/// Arabic, Hebrew, Persian or Urdu language is laid out from right to left,
/// see Rset_layout_direction). Returns R_FALSE when no column matches (the
/// language is set all the same: the texts fall back).
int Rlocale_set_language(const(char)* code);
const(char)* Rlocale_get_language();
/// The language of the user, from the system ("fr-FR", "en-US"...).
const(char)* Rlocale_get_system_language();
/// The language whose texts are shown when the current one has none (default: the first column).
void Rlocale_set_fallback_language(const(char)* code);
/// R_TRUE when the language is written from right to left.
int Rlocale_is_rtl();
/// Called after the language or the tables changed (the widgets are already updated).
void Rlocale_set_changed_callback(RLocaleChangedCallback callback, void* user_data);
/// The text of a key in the current language (see the fallbacks above). Never NULL.
const(char)* Rtr(const(char)* key);
/// R_TRUE when the key has a text in the current language or the fallback one.
int Rtr_exists(const(char)* key);
/// The text of a key with its {0} {1} ... replaced by the arguments
/// (translators may put them in any order). "{{" is a brace.
const(char)* Rtr_format(const(char)* key, const(char*)* args, int arg_count);
/// The plural form of a key for a count: the key followed by the CLDR
/// category of the count in the current language (".zero", ".one", ".two",
/// ".few", ".many", ".other"), else ".other", else the key itself. {n} is
/// replaced by the count, written in the conventions of the language.
const(char)* Rtr_plural(const(char)* key, int count);
/// Makes a widget show a key: an attribute ("Text", "Tooltip",
/// "Title", "Placeholder"... any attribute that takes a text) is set to the
/// translation now and every time the language changes. NULL or "" stops it.
/// Same as Rwidget_set_attribute(widget, attribute, "@key").
void Rwidget_set_text_key(Rid widget, const(char)* attribute, const(char)* key);
/// A number written in the conventions of the language: decimal separator and digit grouping ("1 234,5" in French).
const(char)* Rlocale_format_number(double value, int decimals);
/// Forces the clock of every time shown (a setting of the
/// application): R_CLOCK_12_HOUR, R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default)
/// to follow the locale. A TimePicker can still choose its own (Clock="24").
void Rlocale_set_clock(RClock clock);
RClock Rlocale_get_clock();
/// R_TRUE when times are shown on 12 hours with AM and PM. With
/// Rlocale_set_clock, what it forces; else, when the application chose a
/// language (Rlocale_set_language), the usage of that language (from CLDR:
/// en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most
/// others 24); else the setting of the user on the system (Windows, macOS,
/// the LC_TIME of Linux), or the usage of the language of the system.
int Rlocale_uses_12_hour_clock();
/// "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the tables have them. Never NULL.
const(char)* Rlocale_get_day_period(int pm);
/// A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05".
const(char)* Rlocale_format_time(int hour, int minute, int second, int show_seconds);
/// The zone of the system ("Europe/Paris"): the TZ variable, the
/// link /etc/localtime, else what the system says; "UTC" when it says
/// nothing. Valid until the next call.
const(char)* Rtimezone_get_system();
/// The folder of the tz database (the files "Europe/Paris"...), or
/// the packed tzdata file of Android, to read instead of the system's: for
/// a database shipped with the application, or tests. It is then the only
/// one read. NULL: the system's (or the TZDIR variable). Forgets the zones
/// read so far.
void Rtimezone_set_directory(const(char)* path);
/// R_TRUE when the zone is known. Every function takes a name of
/// the tz database, "UTC", a POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or
/// NULL / "" for the zone of the system.
int Rtimezone_is_valid(const(char)* zone);
/// The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone.
int Rtimezone_to_local(const(char)* zone, double utc, int* year, int* month, int* day, int* hour, int* minute, int* second);
/// The instant a date and time of a zone is. When the clocks go
/// forward, the times they skip do not exist: such a time is moved forward
/// by the length of the gap (02:30 becomes 03:30). When they go back, the
/// times of the hour repeated happen twice: the first is taken (still in
/// summer time). Rtimezone_count_local tells these cases apart.
double Rtimezone_from_local(const(char)* zone, int year, int month, int day, int hour, int minute, int second);
/// How many instants show this date and time in the zone: 1, 0 (skipped when the clocks went forward) or 2 (repeated when they went back).
int Rtimezone_count_local(const(char)* zone, int year, int month, int day, int hour, int minute, int second);
/// Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New York in summer).
int Rtimezone_get_offset(const(char)* zone, double utc);
/// R_TRUE when the zone is on summer (daylight saving) time at the instant.
int Rtimezone_is_daylight_saving(const(char)* zone, double utc);
/// The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database has no name).
const(char)* Rtimezone_get_abbreviation(const(char)* zone, double utc);
/// The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3" when it has no name.
const(char)* Rtimezone_get_label(const(char)* zone, double utc);
/// Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text.
void Raccessibility_set_text_scale(float scale);
float Raccessibility_get_text_scale();
/// Themes of high contrast: black and white, yellow focus, thick
/// borders (the dark one, or the light one when the theme in use is light).
/// R_FALSE goes back to the theme used before.
void Raccessibility_set_high_contrast(int enabled);
int Raccessibility_get_high_contrast();
/// R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker.
void Raccessibility_set_focus_always_visible(int enabled);
int Raccessibility_get_focus_always_visible();
/// Reduced motion, for the whole application: R_TRUE and nothing
/// moves by itself. Changes are immediate (no spring, no slide, no bounce,
/// no transition), and the effects (raven_shader.h) stand still; they still
/// follow the pointer. Same as Rset_animations_enabled(R_FALSE).
void Raccessibility_set_reduce_motion(int enabled);
int Raccessibility_get_reduce_motion();
/// A filter on the colors of the interface (pictures and viewports keep theirs).
void Raccessibility_set_color_filter(RColorFilter filter);
RColorFilter Raccessibility_get_color_filter();
void Raccessibility_get_system_settings(RAccessibilitySettings* settings);
/// Applies the settings of the system (text size, contrast, motion).
void Raccessibility_follow_system();
/// What the screen reader says of the widget; NULL: what it shows (or the label before it).
void Rwidget_set_accessible_name(Rid widget, const(char)* name);
/// The name the screen reader uses (given, or found). Valid until the next call.
const(char)* Rwidget_get_accessible_name(Rid widget);
/// A longer explanation, read after the name.
void Rwidget_set_accessible_description(Rid widget, const(char)* description);
void Rwidget_set_accessible_role(Rid widget, RAccessibleRole role);
/// The role the screen reader sees (given, or the one of the type).
RAccessibleRole Rwidget_get_accessible_role(Rid widget);
/// R_TRUE: hidden from screen readers, with what it contains (decoration).
void Rwidget_set_accessible_hidden(Rid widget, int hidden);
/// The widget is named by another one (a label): its text is the name.
void Rwidget_set_accessible_labelled_by(Rid widget, Rid label);
/// Explicit screen-reader press action, including for custom widgets.
/// NULL removes the override. Does not change pointer or keyboard handling.
/// Disabled widgets (including disabled ancestors) cannot be pressed.
void Rwidget_set_accessible_action(Rid widget, RAccessiblePressCallback press, void* user_data);
/// Override the checked state: 1 checked, 0 unchecked, -1 restores the
/// widget's default (not checkable for a custom widget). The application owns
/// this state; a press callback updates it when appropriate.
void Rwidget_set_accessible_checked(Rid widget, int checked);
/// Has a message read (a save that ended, an error). `assertive`: interrupts what is being read.
void Raccessibility_announce(const(char)* text, int assertive);
/// R_TRUE when a screen reader is reading the windows of the application.
int Raccessibility_is_screen_reader_active();
/// Makes the next Rinit use the host platform. The structure is copied; NULL restores the default.
void Rhost_platform_register(const(RHostPlatformDesc)* desc);
/// Returns: R_TRUE while the running library uses the host platform.
int Rhost_platform_is_active();
/// Size of a host window in pixels, and pixels per logical unit.
void Rhost_window_set_size(Rid window, int width, int height, float scale);
/// What covers a host window on a phone or a tablet, in pixels: the
/// safe area (status bar, notch, home indicator; NULL: none) and the height
/// of the on-screen keyboard over its bottom (0: hidden). The content is laid
/// out inside them (Rwindow_get_safe_area, Rwindow_get_keyboard_area).
void Rhost_window_set_insets(Rid window, const(RInsets)* safe_area, int keyboard_height);
/// The application's system is in dark (R_TRUE) or light (R_FALSE)
/// mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
/// and Rtheme_follow_system follows it.
void Rhost_set_system_dark(int dark);
void Rhost_inject_mouse_move(Rid window, int x, int y, uint modifiers);
void Rhost_inject_mouse_button(Rid window, int x, int y, RMouseButton button, int pressed, uint modifiers);
void Rhost_inject_mouse_wheel(Rid window, float wheel_x, float wheel_y, uint modifiers);
/// The pointer left the window: hover states end.
void Rhost_inject_mouse_leave(Rid window);
/// repeat R_TRUE for a key held down (auto-repeat).
void Rhost_inject_key(Rid window, RKey key, int pressed, uint modifiers, int repeat);
/// One typed Unicode code point.
void Rhost_inject_text(Rid window, uint codepoint);
/// The input method of the application's system composes `text`
/// (preedit), with its selection in bytes (see Rwindow_inject_composition).
/// NULL or "" cancels it; the committed text then comes through
/// Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
/// candidate window.
void Rhost_inject_composition(Rid window, const(char)* text, int selection_start, int selection_end);
/// The window gained or lost the keyboard. Losing it closes popups and drops captures.
void Rhost_inject_focus(Rid window, int focused);
/// The user asked to close the window (its close callback decides).
void Rhost_inject_close(Rid window);
/// The user answered a permission_request (or the status changed
/// by itself). The waiting Rpermission_request callbacks get it at the
/// next frame. Any thread.
void Rhost_permission_answer(RPermission permission, RPermissionStatus status);
/// The end of a service_request: the files it gave (copied; paths
/// Raven can read; size 0 is read from the file), at the next frame. Once
/// per request. Any thread.
void Rhost_service_complete(uint request, RDeviceResult result, const(RPickedFile)* files, int count);
/// The answer to a request made before the application was started
/// again (an embedder whose process the system ended while its screen was
/// in front), for the Rdevice_set_restored_callback of the application:
/// `service` is the kind of request it was (not R_HOST_SERVICE_SHARE); the
/// files are copied. Kept until the application sets the callback, then
/// given to it at a later frame. Any thread.
void Rhost_service_restored(RHostService service, RDeviceResult result, const(RPickedFile)* files, int count);
/// R_TRUE makes what is drawn depend only on what the test does:
/// every frame advances the animations by 1/60 s (Rset_animation_time_step),
/// and the carets of the text fields stay lit instead of blinking. R_FALSE
/// gives the clock back (time step 0).
void Rtest_set_deterministic(int enabled);
int Rtest_is_deterministic();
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
void Rtest_set_fake_media(double duration, int width, int height, double fps);
/// Returns: What the goldens of this run are made with, "OS-backend":
/// "macos-metal", "linux-vulkan", "windows-vulkan", "web-webgl"... and
/// "null" with the null backend.
const(char)* Rtest_get_platform_tag();
/// Finds a widget by name (Rwidget_set_name, Name="" in XML). The
/// path may have several names separated by '/': "settings/ok" is the
/// widget named "ok" inside the one named "settings". In a window, the
/// open popups (menus, dialogs) are searched first, top first, then the
/// content.
/// scope A window or a widget.
/// Returns: R_INVALID_ID when nothing has that name (no error is reported).
Rid Rtest_find(Rid scope_, const(char)* path);
/// Moves the mouse to the middle of the widget, presses and releases the left button.
int Rtest_click(Rid widget);
/// Two clicks in a row on the middle of the widget, seen as a double click.
int Rtest_double_click(Rid widget);
/// A click of the right button on the middle of the widget (a context menu).
int Rtest_right_click(Rid widget);
/// Clicks at a position of a widget or a window.
/// clicks 1 for a click, 2 for a double click, 3 for a triple click.
/// modifiers RModifier held during the clicks (R_MOD_SHIFT...).
int Rtest_click_at(Rid target, float x, float y, RMouseButton button, int clicks, uint modifiers);
/// Moves the mouse over the middle of the widget, without clicking.
int Rtest_hover(Rid widget);
/// Moves the mouse to a position of a widget or a window.
int Rtest_hover_at(Rid target, float x, float y);
/// Presses the left button on the middle of the widget, moves by
/// (dx, dy) in several steps, and releases: a slider, a splitter, a
/// window dragged by a widget.
int Rtest_drag(Rid widget, float dx, float dy);
/// Drags from the middle of one widget to the middle of another (drag and drop).
int Rtest_drag_to(Rid from, Rid to);
/// Turns the mouse wheel over the middle of the widget: `wheel_y`
/// notches (positive: toward the top, as a wheel turned away from the
/// user), `wheel_x` notches sideways.
int Rtest_scroll(Rid widget, float wheel_x, float wheel_y);
/// Presses and releases a key, with RModifier held. A widget
/// target gets the keyboard focus first; a window sends the key to what
/// has the focus.
int Rtest_key(Rid target, RKey key, uint modifiers);
/// Types UTF-8 text as a keyboard would. A widget target gets the
/// keyboard focus first. '\n', '\t' and '\b' are sent as the keys Enter,
/// Tab and Backspace.
int Rtest_type_text(Rid target, const(char)* text);
/// A finger touches the middle of the widget and leaves at once.
int Rtest_tap(Rid widget);
/// A finger put on the middle of the widget moves by (dx, dy) in
/// `seconds`, and leaves: a fast swipe flicks a list, which then coasts
/// (Rtest_settle lets it stop).
int Rtest_swipe(Rid widget, float dx, float dy, double seconds);
/// Produces `frames` frames (Rdraw_frame). Returns: R_FALSE once the application quits.
int Rtest_pump(int frames);
/// Returns: R_TRUE when nothing waits for a frame: no posted task, no layout
/// to do, nothing to paint, no animation, no layout spring, no inertia.
/// Windows that redraw all the time (Rwindow_set_continuous_redraw, a
/// realtime viewport) and the timers are not counted.
int Rtest_is_idle();
/// Produces frames until Rtest_is_idle, each advancing the
/// animations by the time step (1/60 s unless Rset_animation_time_step
/// gives another), for at most `max_seconds` of that time.
/// Returns: R_FALSE when it was still moving at the end.
int Rtest_settle(double max_seconds);
/// Returns: What the user reads in the widget: the text of a field, else
/// its label (as screen readers say it: the text of a Label, a Button, a
/// Checkbox...). "" when it has none. Valid until the next call.
const(char)* Rtest_get_text(Rid widget);
/// Returns: R_TRUE when the widget can be seen: in a window, Visible with
/// all that holds it, on the page a Switcher or a TabView shows, and laid
/// out with a size.
int Rtest_is_shown(Rid widget);
/// Returns: R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item.
int Rtest_is_checked(Rid widget);
/// Captures a window, or the rectangle of one widget, and compares
/// it with the PNG file `golden_path` (see the top of this file).
/// target A window or a widget.
/// options NULL for the defaults.
/// result Receives the details; may be NULL.
/// Returns: R_TRUE when the capture matches (or the golden was written
/// because RAVEN_UPDATE_GOLDENS=1).
int Rtest_expect_golden(Rid target, const(char)* golden_path, const(RGoldenOptions)* options, RGoldenResult* result);
/// Compares two RGBA8 images of the same size as Rtest_expect_golden
/// does, without files.
/// diff_rgba When not NULL, receives width * height * 4 bytes: the
/// expected image faded, with the different pixels in red.
/// Returns: The number of pixels farther apart than `channel_tolerance`;
/// -1 when an image is missing.
int Rtest_compare_pixels(const(ubyte)* actual, const(ubyte)* expected, int width, int height, int channel_tolerance, int* max_channel_difference, ubyte* diff_rgba);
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
const(char)* Rtest_dump_tree(Rid target);
/// Rtest_dump_tree written to a file ("-": the standard output).
int Rtest_save_tree(Rid target, const(char)* path);
/// Captures a window, or the rectangle of a widget, into a PNG
/// file. The null backend draws nothing: its picture is the clear color.
int Rtest_save_png(Rid target, const(char)* path);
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
int Rtest_run_script(const(char)* script, const(char)* source_name);
/// Returns: Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when it passed.
const(char)* Rtest_get_script_error();
