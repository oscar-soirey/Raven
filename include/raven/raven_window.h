/**
 * Raven
 * raven_window.h : OS windows, input enums and events.
 *
 * Raven creates and owns its windows (Win32, X11, Cocoa on macOS). Sizes and positions are in
 * logical units; multiply by Rwindow_get_scale to get pixels.
 */

#ifndef RAVEN_WINDOW_H
#define RAVEN_WINDOW_H

#include "raven_core.h"


typedef enum RWindowFlags{
	R_WINDOW_DEFAULT    = 0,
	R_WINDOW_NO_RESIZE  = (1 << 0),
	R_WINDOW_HIDDEN     = (1 << 1),
	R_WINDOW_BORDERLESS = (1 << 2),
	R_WINDOW_MAXIMIZED  = (1 << 3),
	/**
	 * No title bar from the OS: the content covers the whole window and
	 * draws its own header, with a R_WIDGET_HEADER_BAR (raven_shell.h) or
	 * with any widget given to Rwidget_set_window_drag. The window is still
	 * moved, resized, snapped and maximized by the OS, as it does for its own
	 * title bars.
	 */
	R_WINDOW_CUSTOM_HEADER = (1 << 4),
	/**
	 * The window can be seen through: where the application draws nothing
	 * opaque, what is behind the window on the screen shows (the desktop,
	 * the other applications), not a color of the application. Glass then
	 * looks at the screen itself. What the OS does to what shows through is
	 * chosen with Rwindow_set_backdrop. See RBackdrop for what each window
	 * system can do.
	 */
	R_WINDOW_TRANSPARENT = (1 << 5),
	/**
	 * A splash screen: shown while the application starts. No frame (it
	 * implies R_WINDOW_BORDERLESS and R_WINDOW_NO_RESIZE, and cancels
	 * R_WINDOW_MAXIMIZED and R_WINDOW_CUSTOM_HEADER), centered on the screen
	 * before it is first shown and again when its size changes, above the
	 * other windows, out of the taskbar and of Alt+Tab (Windows), of the
	 * Window menu and of Cmd+` (macOS), typed _NET_WM_WINDOW_TYPE_SPLASH on
	 * X11. Wayland gives it no place of its own: it is a window without frame
	 * there. The application destroys it once its main window is ready
	 * (creating the main window first keeps Ris_running true).
	 */
	R_WINDOW_SPLASH_SCREEN = (1 << 6),
	/**
	 * A tool window: out of the taskbar and of the window switchers where
	 * the window system can (Windows: WS_EX_TOOLWINDOW, X11: SKIP_TASKBAR
	 * and SKIP_PAGER, macOS: out of the Window menu and of Cmd+`).
	 */
	R_WINDOW_TOOL = (1 << 7),
	/**
	 * The pointer goes through the window to what is under it: clicks and
	 * moves reach the application behind it. Can also be changed with
	 * Rwindow_set_click_through.
	 */
	R_WINDOW_CLICK_THROUGH = (1 << 8),
	/**
	 * Showing or clicking the window does not activate it nor take the
	 * keyboard (an overlay, a floating toolbar). Can also be changed with
	 * Rwindow_set_no_activate.
	 */
	R_WINDOW_NO_ACTIVATE = (1 << 9),
	/**
	 * Kept out of the copies of the screen that the system takes (screenshots
	 * and recordings) where the window system can (Windows 10 2004+:
	 * WDA_EXCLUDEFROMCAPTURE, macOS: NSWindowSharingNone). Can also be
	 * changed with Rwindow_set_excluded_from_capture.
	 */
	R_WINDOW_EXCLUDE_CAPTURE = (1 << 10),
	/**
	 * Sizes, positions and the content use physical pixels: one logical unit
	 * is one screen pixel, without the scale of the monitor nor the UI scale
	 * (Rwindow_get_scale is 1). Meant for overlay windows that cover a region
	 * of the screen pixel for pixel, across monitors of different scale.
	 */
	R_WINDOW_PIXEL_EXACT = (1 << 11)
}RWindowFlags;

/** Where a window in picture in picture goes (Rwindow_set_picture_in_picture_layout). */
typedef enum RPictureInPictureCorner {
	R_PIP_BOTTOM_RIGHT = 0x0780,
	R_PIP_BOTTOM_LEFT,
	R_PIP_TOP_RIGHT,
	R_PIP_TOP_LEFT
} RPictureInPictureCorner;

/**
 * What is seen behind a window created with R_WINDOW_TRANSPARENT.
 *
 *   Windows 11          every value
 *   Windows 10          TRANSPARENT, BLUR, ACRYLIC (MICA gives ACRYLIC)
 *   macOS               TRANSPARENT; other backdrops fall back to transparency
 *   X11                 TRANSPARENT with any compositing manager; BLUR where
 *                       the compositor blurs on request (KWin; picom and
 *                       others with their own settings); ACRYLIC and MICA
 *                       give BLUR
 *   no compositor       nothing: the window stays opaque
 */
typedef enum RBackdrop{
	/** Opaque: the window color, or the wallpaper of the theme. */
	R_BACKDROP_NONE = 0x0400,
	/** The screen behind the window, as it is. */
	R_BACKDROP_TRANSPARENT,
	/** The screen behind the window, blurred by the OS. */
	R_BACKDROP_BLUR,
	/** Blurred, tinted and grained by the OS (the acrylic of Windows). */
	R_BACKDROP_ACRYLIC,
	/** A soft tint taken from the wallpaper of the desktop (the mica of Windows 11). */
	R_BACKDROP_MICA
}RBackdrop;

typedef enum RWindowSystem{
	R_WINDOW_SYSTEM_NONE = 0x0090,
	R_WINDOW_SYSTEM_WIN32,
	R_WINDOW_SYSTEM_X11,
	R_WINDOW_SYSTEM_WAYLAND,
	R_WINDOW_SYSTEM_COCOA,
    R_WINDOW_SYSTEM_EMSCRIPTEN,
	R_WINDOW_SYSTEM_ANDROID,
	R_WINDOW_SYSTEM_UIKIT
}RWindowSystem;

/**
 * Whether the state of a widget is remembered with the window it is in
 * (Rwidget_set_remember, Remember="..." in XML). See Rwindow_set_remember.
 */
typedef enum RRemember {
	/** Named Splitters, TabViews, Switchers, Tables, TreeViews, Expanders and DockAreas are remembered; ScrollBoxes are not. */
	R_REMEMBER_DEFAULT = 0x0D10,
	/** Remembered when it has a name, a ScrollBox (its scroll offset) too. */
	R_REMEMBER_ALWAYS,
	/** Neither the widget nor what it contains is remembered. */
	R_REMEMBER_NEVER
} RRemember;

/** Distances from the edges of a window, in logical units. */
typedef struct RInsets {
	float top, right, bottom, left;
} RInsets;

/** The on-screen keyboard appeared, changed height or went away: `height` in logical units, 0 when hidden. */
typedef void (*RKeyboardCallback)(Rid window, int visible, float height, void* user_data);

/** What a text input holds: on mobile it picks the on-screen keyboard (letters, @, digits...). */
typedef enum RTextInputType {
	R_TEXT_INPUT_TYPE_TEXT = 0x0B60,
	R_TEXT_INPUT_TYPE_EMAIL,
	R_TEXT_INPUT_TYPE_NUMBER,
	/** Digits and a decimal separator. */
	R_TEXT_INPUT_TYPE_DECIMAL,
	R_TEXT_INPUT_TYPE_PHONE,
	R_TEXT_INPUT_TYPE_URL,
	R_TEXT_INPUT_TYPE_SEARCH
} RTextInputType;

/** The label and meaning of the return key of the on-screen keyboard. Enter does the same on every key. */
typedef enum RReturnKey {
	R_RETURN_KEY_DEFAULT = 0x0B70,
	R_RETURN_KEY_DONE,
	R_RETURN_KEY_GO,
	R_RETURN_KEY_NEXT,
	R_RETURN_KEY_SEARCH,
	R_RETURN_KEY_SEND
} RReturnKey;

/** What the platform needs to know of the focused text input to set up the on-screen keyboard. */
typedef struct RTextInputInfo {
	RTextInputType type;
	RReturnKey return_key;
	/** R_TRUE: the text is hidden (no suggestions, no autocorrection, no learning). */
	int password;
	int read_only;
	/** Most characters accepted; 0 for no limit. */
	int max_length;
} RTextInputInfo;

/**
 * Native handles of a window or of a native viewport.
 *   Win32 : display = HINSTANCE, window = HWND
 *   X11   : display = Display*,  window = Window (XID), visual = VisualID
 *   Wayland: display = wl_display*, window = wl_surface* (Linux and BSD choose
 *           Wayland or X11 when Rinit runs: check `system`)
 *   Cocoa : display = NSWindow*, window = CAMetalLayer* for Vulkan presentation
 *   Emscripten: window = opaque browser surface token (no OS window handle)
 *   Android: window = ANativeWindow*
 *   UIKit : display = UIWindow*, window = CAMetalLayer* for Vulkan presentation (iOS, iPadOS)
 */
typedef struct RNativeWindow {
	RWindowSystem system;
	void* display;
	uintptr_t window;
	uintptr_t visual;
	/**
	 * R_TRUE when the window was created with R_WINDOW_TRANSPARENT and the
	 * window system gave it an alpha channel: what is presented in it must
	 * carry alpha (premultiplied), which a rendering backend asks for when
	 * it creates its surface.
	 */
	int transparent;
} RNativeWindow;

/** Edges and corners of a window, for Rwindow_begin_resize. */
typedef enum RWindowEdge{
	R_EDGE_LEFT = 0x00D0,
	R_EDGE_RIGHT,
	R_EDGE_TOP,
	R_EDGE_BOTTOM,
	R_EDGE_TOP_LEFT,
	R_EDGE_TOP_RIGHT,
	R_EDGE_BOTTOM_LEFT,
	R_EDGE_BOTTOM_RIGHT
}RWindowEdge;

typedef enum RMouseButton{
	R_MOUSE_LEFT = 0,
	R_MOUSE_RIGHT,
	R_MOUSE_MIDDLE,
	R_MOUSE_X1,
	R_MOUSE_X2
}RMouseButton;

typedef enum RModifier{
	R_MOD_SHIFT = (1 << 0),
	R_MOD_CTRL  = (1 << 1),
	R_MOD_ALT   = (1 << 2),
	R_MOD_SUPER = (1 << 3)
}RModifier;

typedef enum RCursor{
	R_CURSOR_ARROW = 0x00B0,
	R_CURSOR_IBEAM,
	R_CURSOR_HAND,
	R_CURSOR_CROSSHAIR,
	R_CURSOR_RESIZE_H,
	R_CURSOR_RESIZE_V,
	R_CURSOR_RESIZE_NWSE,
	R_CURSOR_RESIZE_NESW,
	R_CURSOR_MOVE,
	R_CURSOR_NOT_ALLOWED,
	/** No pointer at all (a game that hides it). Windows; elsewhere the arrow. */
	R_CURSOR_NONE
}RCursor;

/** Keyboard keys. Printable keys use their upper-case ASCII code. */
typedef enum RKey{
	R_KEY_UNKNOWN = 0,
	R_KEY_SPACE = 32,
	R_KEY_APOSTROPHE = 39,
	R_KEY_COMMA = 44,
	R_KEY_MINUS = 45,
	R_KEY_PERIOD = 46,
	R_KEY_SLASH = 47,
	R_KEY_0 = 48, R_KEY_1, R_KEY_2, R_KEY_3, R_KEY_4,
	R_KEY_5, R_KEY_6, R_KEY_7, R_KEY_8, R_KEY_9,
	R_KEY_SEMICOLON = 59,
	R_KEY_EQUAL = 61,
	R_KEY_A = 65, R_KEY_B, R_KEY_C, R_KEY_D, R_KEY_E, R_KEY_F,
	R_KEY_G, R_KEY_H, R_KEY_I, R_KEY_J, R_KEY_K, R_KEY_L,
	R_KEY_M, R_KEY_N, R_KEY_O, R_KEY_P, R_KEY_Q, R_KEY_R,
	R_KEY_S, R_KEY_T, R_KEY_U, R_KEY_V, R_KEY_W, R_KEY_X,
	R_KEY_Y, R_KEY_Z,
	R_KEY_LEFT_BRACKET = 91,
	R_KEY_BACKSLASH = 92,
	R_KEY_RIGHT_BRACKET = 93,
	R_KEY_GRAVE = 96,

	R_KEY_ESCAPE = 256,
	R_KEY_ENTER,
	R_KEY_TAB,
	R_KEY_BACKSPACE,
	R_KEY_INSERT,
	R_KEY_DELETE,
	R_KEY_RIGHT,
	R_KEY_LEFT,
	R_KEY_DOWN,
	R_KEY_UP,
	R_KEY_PAGE_UP,
	R_KEY_PAGE_DOWN,
	R_KEY_HOME,
	R_KEY_END,
	R_KEY_CAPS_LOCK,
	R_KEY_PRINT_SCREEN,
	R_KEY_PAUSE,
	R_KEY_F1, R_KEY_F2, R_KEY_F3, R_KEY_F4, R_KEY_F5, R_KEY_F6,
	R_KEY_F7, R_KEY_F8, R_KEY_F9, R_KEY_F10, R_KEY_F11, R_KEY_F12,
	R_KEY_KP_0, R_KEY_KP_1, R_KEY_KP_2, R_KEY_KP_3, R_KEY_KP_4,
	R_KEY_KP_5, R_KEY_KP_6, R_KEY_KP_7, R_KEY_KP_8, R_KEY_KP_9,
	R_KEY_KP_DECIMAL,
	R_KEY_KP_DIVIDE,
	R_KEY_KP_MULTIPLY,
	R_KEY_KP_SUBTRACT,
	R_KEY_KP_ADD,
	R_KEY_KP_ENTER,
	R_KEY_LEFT_SHIFT,
	R_KEY_LEFT_CTRL,
	R_KEY_LEFT_ALT,
	R_KEY_LEFT_SUPER,
	R_KEY_RIGHT_SHIFT,
	R_KEY_RIGHT_CTRL,
	R_KEY_RIGHT_ALT,
	R_KEY_RIGHT_SUPER,
	R_KEY_MENU,
	R_KEY_COUNT
}RKey;

typedef enum REventType{
	R_EVENT_NONE = 0x00C0,
	R_EVENT_MOUSE_MOVE,
	R_EVENT_MOUSE_DOWN,
	R_EVENT_MOUSE_UP,
	R_EVENT_MOUSE_WHEEL,
	R_EVENT_MOUSE_ENTER,
	R_EVENT_MOUSE_LEAVE,
	R_EVENT_KEY_DOWN,
	R_EVENT_KEY_UP,
	/** A character was typed. `codepoint` holds the Unicode scalar value. */
	R_EVENT_TEXT,
	R_EVENT_FOCUS_GAINED,
	R_EVENT_FOCUS_LOST
}REventType;

/**
 * Input event delivered to a widget. Mouse and key events bubble from the
 * target widget to its parents until one of them handles the event.
 */
typedef struct REvent {
	REventType type;
	Rid window;
	/** Widget the event was first sent to. */
	Rid target;
	/** Cursor position in the window, in logical units. */
	float x, y;
	/** Cursor position relative to the widget receiving the event. */
	float local_x, local_y;
	/** Mouse movement since the previous event (R_EVENT_MOUSE_MOVE). */
	float delta_x, delta_y;
	/** Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL). */
	float wheel_x, wheel_y;
	RMouseButton button;
	/** 1 = single click, 2 = double click, ... (R_EVENT_MOUSE_DOWN). */
	int clicks;
	RKey key;
	/** Bitmask of RModifier. */
	Ruint modifiers;
	/** R_TRUE when the key event comes from auto-repeat. */
	int repeat;
	Ruint codepoint;
	/**
	 * R_EVENT_MOUSE_WHEEL: R_TRUE when the wheel comes from a trackpad (or a
	 * mouse that scrolls smoothly). wheel_x, wheel_y are then small fractions of
	 * a line, a line being 48 logical units the fingers moved: what follows the
	 * fingers moves 48 units per line, and a canvas pans rather than zooms.
	 */
	int wheel_precise;
} REvent;

/** Moments of a drag coming from another application (files from the file manager, text...). */
typedef enum RDropPhase{
	/** The pointer came over the target. */
	R_DROP_ENTER = 0x00E0,
	/** It moves over the target. */
	R_DROP_MOVE,
	/** It left the target without dropping. */
	R_DROP_LEAVE,
	/** The user dropped: `paths` and `text` hold what was dropped. */
	R_DROP_DROPPED
}RDropPhase;

/**
 * What a drop target receives. The files and the text are only known when
 * the drop happens (R_DROP_DROPPED), and are valid during the callback.
 */
typedef struct RDropEvent {
	RDropPhase phase;
	Rid window;
	/** Pointer position in the window, and relative to the target widget. */
	float x, y;
	float local_x, local_y;
	/** Dropped files and folders, as UTF-8 paths. */
	const char* const* paths;
	int path_count;
	/** Dropped text when it is not files, or NULL. For a drag inside the application: its data. */
	const char* text;
	/** Drag inside the application (Rdrag_begin): its type, else NULL. Set in every phase. */
	const char* drag_type;
	/** Widget the drag started from, or R_INVALID_ID. */
	Rid drag_source;
} RDropEvent;

/**
 * @brief Called for a drop target (a widget, or a window: `target` is its
 * handle). Return R_TRUE to accept: while the pointer is over the target this
 * shows the "can drop here" cursor and highlights the target; for
 * R_DROP_DROPPED it tells the source that the data was taken.
 */
typedef int (*RDropCallback)(Rid target, const RDropEvent* event, void* user_data);

/** What the application that takes a drag does with it (Rdrag_begin_external): a bitmask of what is allowed, or the one done. */
typedef enum RDragOperation{
	/** Nothing was taken: dropped where nothing accepted it, or cancelled. */
	R_DRAG_OPERATION_NONE = 0,
	/** The target made a copy: the source keeps its data. */
	R_DRAG_OPERATION_COPY = (1 << 0),
	/** The target took the data: the source removes it (a file the file manager moved...). */
	R_DRAG_OPERATION_MOVE = (1 << 1),
	/** The target made a link, an alias or a shortcut to it. */
	R_DRAG_OPERATION_LINK = (1 << 2)
}RDragOperation;

/**
 * @brief The end of a drag out of the window (Rdrag_begin_external):
 * `operation` is what the target did, R_DRAG_OPERATION_NONE when nothing
 * took it. Called once per drag, whatever ended it.
 */
typedef void (*RDragFinishedCallback)(Rid source, RDragOperation operation, void* user_data);


#ifdef __cplusplus
extern "C" {
#endif

	/* ============================================================================
	 *  WINDOWS
	 * ============================================================================ */

	/**
	 * @brief Opens a top-level window.
	 * @param width,height Client size in logical units.
	 * @param flags        Bitmask of RWindowFlags.
	 */
	RAVEN_API Rid Rwindow_create(const char* title, int width, int height, Ruint flags);

	/** @brief Closes a window and deletes its content widgets. */
	RAVEN_API void Rwindow_destroy(Rid window);
	RAVEN_API int Rwindow_is_valid(Rid window);
	/**
	 * @brief Number of windows of the application: every window made with
	 * Rwindow_create or from XML that is not destroyed yet, the hidden ones,
	 * the splash screen, owned windows (Rwindow_set_owner), the floating
	 * windows of dock areas and a window Raven opened to show a dialog
	 * included. The window of an inspector (Rwindow_get_inspector) and the
	 * one that shows an island in the camera housing are not counted: they
	 * belong to their window. A window is no longer counted from the moment
	 * it starts to be destroyed (Rwindow_destroy, closed, or with its
	 * owner). Menus, lists and popups are inside their window
	 * (Rwindow_get_popup_count).
	 */
	RAVEN_API int Rwindow_get_count(void);
	/**
	 * @return The index-th window, from 0 to Rwindow_get_count() - 1, in the
	 * order they were created; R_INVALID_ID out of range. Destroying a window
	 * moves the ones after it down, and takes the windows it owns with it:
	 * to destroy several, read the handles first, then destroy the ones that
	 * are still valid (Rwindow_is_valid).
	 */
	RAVEN_API Rid Rwindow_get_at(int index);

	/**
	 * @brief Sets the root widget of the window. The window takes ownership of
	 * the widget; the previous content is deleted.
	 */
	RAVEN_API void Rwindow_set_content(Rid window, Rid widget);
	RAVEN_API Rid Rwindow_get_content(Rid window);

	RAVEN_API void Rwindow_set_title(Rid window, const char* title);
	RAVEN_API const char* Rwindow_get_title(Rid window);
	RAVEN_API void Rwindow_set_size(Rid window, int width, int height);
	RAVEN_API void Rwindow_get_size(Rid window, int* width, int* height);
	/**
	 * @brief The part of the window the system covers (status bar, notch,
	 * home indicator, navigation bar), in logical units. The content of the
	 * window is laid out inside it already. All 0 on desktop.
	 */
	RAVEN_API void Rwindow_get_safe_area(Rid window, RInsets* insets);
	/**
	 * @brief The part of the window the on-screen keyboard covers (only
	 * `bottom` is set), in logical units; 0 when it is hidden or there is
	 * none (desktop). The content is laid out above it already, and the
	 * field that has the focus is scrolled into view above it, by the
	 * ScrollBoxes that hold it, when the keyboard comes or changes height,
	 * when the window turns, and when another field takes the focus.
	 */
	RAVEN_API void Rwindow_get_keyboard_area(Rid window, RInsets* insets);
	/** @brief Called when the on-screen keyboard appears, changes height or goes away (mobile). NULL removes it. */
	RAVEN_API void Rwindow_set_keyboard_callback(Rid window, RKeyboardCallback callback, void* user_data);
	/** @brief No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away. */
	RAVEN_API void Rwindow_clear_focus(Rid window);

	/**
	 * Back: the back button and the back gesture of Android (not a key: it is
	 * never sent as R_KEY_ESCAPE). Raven takes it first to close the top
	 * popup or dialog, as Escape does; then the back callback of the window
	 * goes back a page. When neither takes it the system does its default
	 * (Android: it leaves the application).
	 */

	/**
	 * @brief Called on Back when no popup or dialog of Raven is open. Return
	 * R_TRUE when the application went back, R_FALSE when it had nowhere to
	 * go (the system then does its default). NULL removes it.
	 */
	typedef int (*RBackCallback)(Rid window, void* user_data);
	RAVEN_API void Rwindow_set_back_callback(Rid window, RBackCallback callback, void* user_data);
	/**
	 * @brief R_TRUE while the application has somewhere to go back to (a page
	 * under the one shown). Android 13 and later ask for Back only while the
	 * window wants it (predictive back): at the root page the system handles
	 * Back itself and animates back to the home screen. Default R_FALSE.
	 */
	RAVEN_API void Rwindow_set_back_enabled(Rid window, int enabled);
	/** @return R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so. */
	RAVEN_API int Rwindow_wants_back(Rid window);
	RAVEN_API void Rwindow_set_min_size(Rid window, int width, int height);
	RAVEN_API void Rwindow_set_position(Rid window, int x, int y);
	RAVEN_API void Rwindow_get_position(Rid window, int* x, int* y);
	/** @brief Size of the drawable area in pixels. */
	RAVEN_API void Rwindow_get_framebuffer_size(Rid window, int* width, int* height);
	/** @return Pixels per logical unit (monitor scale x global UI scale). */
	RAVEN_API float Rwindow_get_scale(Rid window);

	RAVEN_API void Rwindow_show(Rid window);
	RAVEN_API void Rwindow_hide(Rid window);
	/**
	 * @brief Shows the window in front of the others with the keyboard, and
	 * makes the application the active one. Rwindow_show alone does not take
	 * the keyboard from another application (a prompt that appears while the
	 * user types elsewhere); this is for a window the user just asked for (a
	 * card opened from a tray icon). Where the system has no such request,
	 * the same as Rwindow_show.
	 */
	RAVEN_API void Rwindow_focus(Rid window);
	RAVEN_API void Rwindow_maximize(Rid window);
	RAVEN_API void Rwindow_minimize(Rid window);
	RAVEN_API void Rwindow_restore(Rid window);
	RAVEN_API int Rwindow_is_maximized(Rid window);
	RAVEN_API int Rwindow_is_minimized(Rid window);
	/** @return R_TRUE while the window is the one the user is working in. */
	RAVEN_API int Rwindow_is_active(Rid window);

	/**
	 * @brief Asks to close the window, as the close button of its title bar
	 * does: the close callback is asked first and may refuse.
	 */
	RAVEN_API void Rwindow_close(Rid window);

	/**
	 * Custom headers. Call these from a mouse-down handler, while the left
	 * button is held: the window follows the pointer until the button is
	 * released (the widget does not receive the release). A
	 * R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
	 * it by themselves.
	 */
	RAVEN_API void Rwindow_begin_move(Rid window);
	RAVEN_API void Rwindow_begin_resize(Rid window, RWindowEdge edge);

	/**
	 * @brief Color behind the content. By default it is the theme color
	 * R_COLOR_WINDOW (and, with a glass theme, the wallpaper of the theme).
	 */
	/**
	 * @brief Icon of the window (title bar, task bar), from tightly packed
	 * RGBA8 pixels; NULL goes back to the default: on Windows the first icon
	 * of the executable, when it has one. Windows and X11.
	 */
	RAVEN_API void Rwindow_set_icon(Rid window, const uint8_t* rgba, int width, int height);
	RAVEN_API void Rwindow_set_clear_color(Rid window, float r, float g, float b, float a);
	/**
	 * @brief Image drawn behind the content, scaled to cover the window:
	 * what the glass of a glass theme looks through. R_INVALID_ID removes it.
	 */
	RAVEN_API void Rwindow_set_background(Rid window, Rid texture);

	/**
	 * @brief Chooses what shows behind a window created with
	 * R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
	 * R_BACKDROP_NONE the window is not cleared with its color and the
	 * wallpaper of the theme is not drawn: only what the widgets draw hides
	 * the screen. In XML: <Window Backdrop="Blur">.
	 * @return R_TRUE when the window system does it; R_FALSE (the window
	 * then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
	 */
	RAVEN_API int Rwindow_set_backdrop(Rid window, RBackdrop backdrop);
	RAVEN_API RBackdrop Rwindow_get_backdrop(Rid window);

	/**
	 * @brief Gives the window a theme of its own, by name ("Dark",
	 * "WindowsLight", or a theme of Rtheme_load): everything inside it (its
	 * content, its island, its menus, lists and dialogs, its background) is
	 * drawn with that theme, while the other windows keep the one of the
	 * application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
	 * In XML: <Window Theme="...">.
	 * @param name NULL or "": the theme of the application again.
	 * @return R_FALSE, after reporting an error, when no theme has that name.
	 */
	RAVEN_API int Rwindow_set_theme(Rid window, const char* name);
	/** @return Name of the theme the window is drawn with (the one of the application when it has none of its own). */
	RAVEN_API const char* Rwindow_get_theme(Rid window);
	/** @return R_TRUE when the window has a theme of its own (Rwindow_set_theme). */
	RAVEN_API int Rwindow_has_own_theme(Rid window);
	/**
	 * @brief Opacity of the whole window, its frame included, from 0 to 1:
	 * a window that fades, a tool that lets what is under it show.
	 * @return R_FALSE when the window system cannot do it.
	 */
	RAVEN_API int Rwindow_set_opacity(Rid window, float opacity);
	RAVEN_API float Rwindow_get_opacity(Rid window);

	/**
	 * @brief Keeps the window above the other windows (splash screens, tools).
	 * @return R_FALSE when the window system cannot do it.
	 */
	RAVEN_API int Rwindow_set_topmost(Rid window, int topmost);

	/**
	 * @brief The pointer goes through the window to what is under it
	 * (R_WINDOW_CLICK_THROUGH). @return R_FALSE when the window system cannot.
	 */
	RAVEN_API int Rwindow_set_click_through(Rid window, int enabled);
	RAVEN_API int Rwindow_get_click_through(Rid window);
	/**
	 * @brief Showing or clicking the window does not activate it nor take the
	 * keyboard (R_WINDOW_NO_ACTIVATE). The window must have been created with
	 * R_WINDOW_NO_ACTIVATE where the window system needs a panel (macOS).
	 * @return R_FALSE when the window system cannot.
	 */
	RAVEN_API int Rwindow_set_no_activate(Rid window, int enabled);
	RAVEN_API int Rwindow_get_no_activate(Rid window);
	/**
	 * @brief Keeps the window out of screenshots and recordings taken by the
	 * system, where the window system can (R_WINDOW_EXCLUDE_CAPTURE).
	 * @return R_FALSE when the window system cannot.
	 */
	RAVEN_API int Rwindow_set_excluded_from_capture(Rid window, int excluded);
	RAVEN_API int Rwindow_get_excluded_from_capture(Rid window);

	/**
	 * @brief Gives the window an owner (a tool window or an inspector of the
	 * main window): it stays above its owner, has no button of its own in the
	 * taskbar, is minimized and restored with it (where the window system
	 * does it: Windows, X11), and is destroyed with it (everywhere: Raven
	 * destroys the windows a window owns before the window). R_INVALID_ID
	 * gives the window back its independence.
	 * @return R_FALSE when the window system cannot keep the window with its
	 * owner (it is still destroyed with it), or when the owner is not valid
	 * or is owned by the window (nothing is changed then).
	 */
	RAVEN_API int Rwindow_set_owner(Rid window, Rid owner);
	/** @return The owner of the window (Rwindow_set_owner), or R_INVALID_ID. */
	RAVEN_API Rid Rwindow_get_owner(Rid window);

	/**
	 * @brief Picture in picture: the window becomes a small floating window
	 * that stays above the other windows, on every desktop (every space of
	 * macOS, over the applications in full screen too), in a corner of the
	 * work area of its monitor. It loses its title bar where the system
	 * allows: the empty parts of its content move it, its edges resize it,
	 * and its size keeps the proportions it was given. Leaving it gives back
	 * the size, place, frame and state the window had.
	 *
	 * Raven does not add a button to leave it: the content shows one, with
	 * the built-in action "window.picture_in_picture" (it goes in and out).
	 * @return R_FALSE when the window system cannot keep a window above the
	 * others (Wayland): the window is left as it is.
	 */
	RAVEN_API int Rwindow_set_picture_in_picture(Rid window, int enabled);
	RAVEN_API int Rwindow_is_picture_in_picture(Rid window);
	/**
	 * @brief Size (logical units) and corner of the window in picture in
	 * picture, for the next time it goes in (now, when it is in). 0, 0 (the
	 * default): 320 wide, with the proportions the content has when it goes
	 * in. The proportions of width / height are kept while the user resizes.
	 */
	RAVEN_API void Rwindow_set_picture_in_picture_layout(Rid window, int width, int height, RPictureInPictureCorner corner);

	/** @brief Centers the window on the work area of its monitor (no task bar). */
	RAVEN_API void Rwindow_center(Rid window);
	/**
	 * @brief Shows (R_TRUE) or hides (R_FALSE) the inspector of the window: a
	 * window beside it that lists its widgets as a tree, says what the
	 * selected one is (type, name, classes, place and size in the window,
	 * desired size, constraints, slot, visibility, state, style, action,
	 * children) and what the last frame cost (layout, paint and render
	 * times, widgets, instances, draw calls). The selected widget is
	 * outlined in the window, with its type and size. "Pick" selects the
	 * next widget clicked in the window (that click goes to the inspector
	 * only). It follows the window as it changes; closing it hides it, and
	 * it goes with the window. Nothing opens it but this function.
	 */
	RAVEN_API void Rwindow_set_inspector(Rid window, int shown);
	RAVEN_API int Rwindow_is_inspector_shown(Rid window);
	/** @return The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden. */
	RAVEN_API Rid Rwindow_get_inspector(Rid window);

	/** @return R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML). */
	RAVEN_API int Rwindow_is_splash_screen(Rid window);

	/** @brief Asks for a new frame even if no widget changed. Thread-safe. */
	RAVEN_API void Rwindow_request_redraw(Rid window);

	/** @brief R_TRUE redraws the window every frame (games, live viewports). */
	RAVEN_API void Rwindow_set_continuous_redraw(Rid window, int enabled);

	/**
	 * @brief Called when the user asks to close the window.
	 * Return R_TRUE to let the window close, R_FALSE to keep it open.
	 */
	typedef int (*RWindowCloseCallback)(Rid window, void* user_data);
	RAVEN_API void Rwindow_set_close_callback(Rid window, RWindowCloseCallback callback, void* user_data);

	/** @brief Called after the window was resized. Sizes are in logical units. */
	typedef void (*RWindowResizeCallback)(Rid window, int width, int height, void* user_data);
	RAVEN_API void Rwindow_set_resize_callback(Rid window, RWindowResizeCallback callback, void* user_data);

	/**
	 * @brief Takes what is dropped on the window from other applications,
	 * where no widget takes it (Rwidget_set_drop_callback). NULL removes it.
	 */
	RAVEN_API void Rwindow_set_drop_callback(Rid window, RDropCallback callback, void* user_data);
	/**
	 * @brief During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
	 * in target-local logical units (window-local for a window callback).
	 * Clipped to the target; zero width or height hides it without refusing
	 * the drop. Each callback starts with the default highlight again.
	 * Dimensions must be finite and nonnegative; coordinates must be finite.
	 */
	RAVEN_API void Rdrop_set_highlight_rect(float x, float y, float width, float height);

	RAVEN_API void Rwindow_set_user_handle(Rid window, void* handle);
	RAVEN_API void* Rwindow_get_user_handle(Rid window);

	/** @brief Fills `native` with the OS handles of the window. */
	RAVEN_API int Rwindow_get_native_handle(Rid window, RNativeWindow* native);

	/**
	 * @brief Reads back the last rendered frame as tightly packed RGBA8 pixels.
	 * Blocks until the frame is rendered. Free the result with Rpixels_free.
	 * The alpha is 255, except for a window that is seen through
	 * (R_WINDOW_TRANSPARENT): its pixels are then premultiplied by their
	 * alpha, as the window system receives them.
	 * @return NULL when the backend cannot capture.
	 */
	RAVEN_API uint8_t* Rwindow_capture(Rid window, int* width, int* height);


	/* ============================================================================
	 *  INPUT STATE & SYNTHETIC INPUT
	 * ============================================================================ */

	/** @brief Widget that has the keyboard focus in the window, or R_INVALID_ID. */
	RAVEN_API Rid Rwindow_get_focused_widget(Rid window);
	/** @brief Deepest widget under the cursor, or R_INVALID_ID. */
	RAVEN_API Rid Rwindow_get_hovered_widget(Rid window);
	RAVEN_API void Rwindow_get_mouse_position(Rid window, float* x, float* y);

	/**
	 * Inject input as if it came from the OS. Positions are in logical units.
	 * Useful for automated tests, replays and when Raven is driven by a host
	 * application.
	 */
	RAVEN_API void Rwindow_inject_mouse_move(Rid window, float x, float y);
	RAVEN_API void Rwindow_inject_mouse_button(Rid window, RMouseButton button, int pressed);
	RAVEN_API void Rwindow_inject_mouse_wheel(Rid window, float wheel_x, float wheel_y);
	RAVEN_API void Rwindow_inject_key(Rid window, RKey key, int pressed, Ruint modifiers);
	RAVEN_API void Rwindow_inject_text(Rid window, const char* text);
	/**
	 * @brief The text an input method is composing (preedit: Chinese,
	 * Japanese, Korean, dead keys), as the platforms send it. The focused
	 * TextInput, SpinBox or TextEditor shows it at its caret, underlined, in
	 * place of its selection, but it is not in its text and no changed
	 * callback runs. [selection_start, selection_end) are bytes of `text`:
	 * the part the input method works on (underlined thicker), or the caret
	 * when they are equal; -1 is the end of `text`. NULL or "" ends the
	 * composition without typing anything (cancel). The committed text comes
	 * through Rwindow_inject_text, which ends the composition too, and so
	 * does a change of focus. Ignored when the focus takes no text.
	 */
	RAVEN_API void Rwindow_inject_composition(Rid window, const char* text, int selection_start, int selection_end);
	/**
	 * @brief A drag from another application moves over the window
	 * (`inside` R_TRUE) or leaves it.
	 * @return R_TRUE when a drop at this position would be accepted.
	 */
	RAVEN_API int Rwindow_inject_drag(Rid window, float x, float y, int inside);
	/** @brief Drops files and / or text at a position. Returns R_TRUE when a target took them. */
	RAVEN_API int Rwindow_inject_drop(Rid window, float x, float y, const char* const* paths, int path_count, const char* text);
	/**
	 * @brief The end of the drag out of the window that the window system
	 * holds (Rdrag_begin_external), as it reports it: `operation` is what the
	 * target did (an RDragOperation). Returns R_FALSE when no such drag is in
	 * progress.
	 */
	RAVEN_API int Rwindow_inject_drag_end(Rid window, RDragOperation operation);
	/** @brief Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it. */
	RAVEN_API int Rwindow_inject_back(Rid window);

	/**
	 * @brief Registers a keyboard shortcut active while the window has focus and
	 * no widget handled the key.
	 * @param action Name of the action to fire (see Raction_bind).
	 */
	/* ---- raw input state (polling, as games and editors need it) ---- */

	/** @brief R_TRUE while the key is held down in the window (cleared when the window loses the keyboard). */
	RAVEN_API int Rwindow_is_key_down(Rid window, RKey key);
	/** @brief R_TRUE while the mouse button is held down over (or captured by) the window. */
	RAVEN_API int Rwindow_is_mouse_button_down(Rid window, RMouseButton button);
	/** @brief Modifiers (RModifier) of the last input event. */
	RAVEN_API Ruint Rwindow_get_modifiers(Rid window);
	/** @brief R_TRUE while the pointer is over the client area. */
	RAVEN_API int Rwindow_is_mouse_inside(Rid window);
	/** @brief R_TRUE when the keyboard focus is in a text input, spin box or text editor. */
	RAVEN_API int Rwindow_wants_text_input(Rid window);
	/*
	 * The focused text input, for the text services of the system (the
	 * on-screen keyboard of Android and iOS: suggestions, autocorrection,
	 * composition). Only a TextInput answers for now: R_FALSE / NULL for a
	 * SpinBox, a TextEditor or no focus, where the platform falls back to
	 * key and text events. Offsets are in bytes of the UTF-8 text, on
	 * character boundaries.
	 */
	/** @brief The kind of the focused text input; R_FALSE when there is none. */
	RAVEN_API int Rwindow_get_text_input_info(Rid window, RTextInputInfo* info);
	/** @brief Its text (UTF-8), valid until it changes; NULL when there is none. */
	RAVEN_API const char* Rwindow_get_text_input_text(Rid window);
	/** @brief Its selection: start == end is the caret. R_FALSE when there is none. */
	RAVEN_API int Rwindow_get_text_input_selection(Rid window, int* start, int* end);
	/** @brief Selects bytes [start, end) of it (end before start puts the caret at end). */
	RAVEN_API int Rwindow_set_text_input_selection(Rid window, int start, int end);
	/**
	 * @brief Replaces bytes [start, end) of it with `text` and puts the caret
	 * after it, as typing would (the changed callback runs; MaxLength
	 * applies). R_FALSE when there is none or it is read-only.
	 */
	RAVEN_API int Rwindow_replace_text_input(Rid window, int start, int end, const char* text);
	/**
	 * @brief The composition of the input method in progress (UTF-8, valid
	 * until it changes) and its selection in bytes; NULL when there is none.
	 * Any output pointer may be NULL.
	 */
	RAVEN_API const char* Rwindow_get_text_composition(Rid window, int* selection_start, int* selection_end);
	/** @brief R_TRUE while a menu, list or dialog is open over the window. */
	RAVEN_API int Rwindow_has_popup(Rid window);
	/**
	 * Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
	 * Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
	 * outputs when there is no visible editable caret, the window is inactive, or focus changed
	 * since painting. Any output pointer may be NULL. While an input method
	 * composes, it is the caret inside the composition: where its candidate
	 * window goes.
	 */
	RAVEN_API int Rwindow_get_text_input_rect(Rid window, int* x, int* y, int* width, int* height);
	/** @return Number of open in-window popups (menus, combo lists, pickers), bottom to top. */
	RAVEN_API int Rwindow_get_popup_count(Rid window);
	/** @return Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range. */
	RAVEN_API Rid Rwindow_get_popup(Rid window, int index);

	/** @brief R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE. */
	RAVEN_API void Rwindow_set_tab_navigation(Rid window, int enabled);

	/**
	 * @brief Sees every input event of the window (mouse, wheel, keys, text)
	 * before any widget, with `target` set to the widget under the pointer.
	 * Returning R_TRUE consumes the event: the widgets do not get it. The
	 * state read by Rwindow_is_key_down is updated either way.
	 */
	typedef int (*RWindowEventHook)(Rid window, const REvent* event, void* user_data);
	RAVEN_API void Rwindow_set_event_hook(Rid window, RWindowEventHook hook, void* user_data);

	/* ---- drag and drop inside the application ---- */

	/**
	 * @brief Starts dragging `data` from `source` (call it while a mouse button
	 * is held, typically from a mouse-move event once the pointer has moved
	 * a few units). Until the button is released, the widgets with a drop
	 * callback (Rwidget_set_drop_callback) under the pointer receive
	 * R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
	 * `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
	 * refuses the drop there. Escape cancels. `label` follows the pointer.
	 * @return R_FALSE when the widget is not in a window.
	 */
	RAVEN_API int Rdrag_begin(Rid source, const char* type, const char* data, const char* label);
	/** @brief R_TRUE while a drag started by Rdrag_begin is in progress in the window. */
	RAVEN_API int Rdrag_is_active(Rid window);
	/** @brief Type of the drag in progress, or NULL. */
	RAVEN_API const char* Rdrag_get_type(Rid window);
	/** @brief Data of the drag in progress, or NULL. */
	RAVEN_API const char* Rdrag_get_data(Rid window);
	/** @brief Ends the drag in progress without dropping (the target receives R_DROP_LEAVE). */
	RAVEN_API void Rdrag_cancel(Rid window);

	/* ---- dragging out of the window, to other applications ---- */

	/**
	 * @brief Lets the user drag data out of the window, to another
	 * application: a picture into a document, files into the file manager,
	 * text into an editor. `items` is one content in several formats
	 * (RDataItem, copied): the target takes the one it prefers.
	 * `operations` is a bitmask of RDragOperation the target may do (0:
	 * R_DRAG_OPERATION_COPY).
	 *
	 * Call it as Rdrag_begin, while the mouse button is held (from a mouse
	 * move once the pointer has moved a few units). The window system then
	 * takes the drag at the next move of the pointer: it shows the picture
	 * that follows the pointer (Rdrag_set_image) and the cursor that tells
	 * what a drop there does; the button released, `callback` (may be NULL)
	 * is told what the target did.
	 *
	 * Called while a drag inside the application (Rdrag_begin) is in progress
	 * in the window of `source`, it gives that drag the data for outside:
	 * the drag stays inside the window, to its drop targets, and becomes a
	 * drag of the window system only when the pointer leaves the window.
	 * Brought back over a window of the application, it still comes to the
	 * drop targets with the type and data given to Rdrag_begin.
	 *
	 * Implemented on macOS and Windows; elsewhere it returns R_FALSE
	 * (Rdrag_external_supported).
	 * @return R_FALSE when the widget is not in a window or the window
	 * system cannot drag out of its windows.
	 */
	RAVEN_API int Rdrag_begin_external(Rid source, const RDataItem* items, int count, Ruint operations,
		RDragFinishedCallback callback, void* user_data);
	/**
	 * @brief The picture that follows the pointer during the drag given by
	 * Rdrag_begin_external (RGBA8 pixels, straight alpha, tightly packed,
	 * copied), held by the pointer at its center. Call it right after
	 * Rdrag_begin_external. Without it the system chooses: the picture
	 * dragged, the icons of the files, or a generic one.
	 */
	RAVEN_API void Rdrag_set_image(const uint8_t* rgba, int width, int height);
	/** @brief R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external). */
	RAVEN_API int Rdrag_external_supported(void);
	/** @brief R_TRUE from Rdrag_begin_external until its callback was called. */
	RAVEN_API int Rdrag_external_is_active(void);

	RAVEN_API void Rwindow_register_shortcut(Rid window, RKey key, Ruint modifiers, const char* action);
	RAVEN_API void Rwindow_unregister_shortcut(Rid window, RKey key, Ruint modifiers);

	/* ============================================================================
	 *  REMEMBERING WINDOWS AND LAYOUT
	 * ============================================================================
	 *
	 * A window given a key with Rwindow_set_remember (Remember="main" on the
	 * <Window> in XML) comes back at the next launch as the user left it: its
	 * size, its place and its monitor, maximized or not, and the state of the
	 * named widgets inside it (the panes of Splitters, the arrangement of a
	 * DockArea, the tab of a TabView, the page of a Switcher, the column
	 * widths and the sort of a Table, the nodes open in a TreeView, Expanders;
	 * ScrollBoxes with R_REMEMBER_ALWAYS). Widgets are found again by the path
	 * of their names (Rwidget_set_name) from the window: unnamed ones are not
	 * remembered.
	 *
	 * The state is written to one file per application (see Rstate_get_path),
	 * after a change has settled (Rstate_set_save_delay), when the window
	 * closes and at Rshutdown. A file that cannot be read, or that was written
	 * by a later version of Raven, is reported and ignored, never fatal.
	 *
	 *   - A window that was on a monitor that is gone, or that would be off
	 *     the screen, is put back on the work area of a monitor (made smaller
	 *     when it does not fit there).
	 *   - A maximized window comes back maximized, and its normal size is kept
	 *     for when it is restored. A minimized window comes back as it was
	 *     before it was minimized.
	 *   - Wayland does not let applications place their windows: the size and
	 *     the maximized state come back, not the place. Phones, tablets and
	 *     browsers have no window geometry: only the state of the widgets.
	 */

	/**
	 * @brief The name of the application, as a reverse domain name
	 * ("com.example.notes"): the folder of its remembered state. May be
	 * called before Rinit. Without it, RInitDesc::app_name is used, else
	 * "raven". Characters other than letters, digits, '.', '-' and '_'
	 * become '_'.
	 */
	RAVEN_API void Rapp_set_id(const char* id);
	/** @return The id given to Rapp_set_id, else RInitDesc::app_name, else "raven". */
	RAVEN_API const char* Rapp_get_id(void);

	/**
	 * @brief Remembers the window under `key` (several windows take
	 * different keys): what was saved under that key is put back now, the
	 * size and place at once and the state of the widgets at the next
	 * layout, then the window is saved as it changes. NULL stops remembering
	 * it (what was saved stays). To see no jump from the default size,
	 * create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
	 * (XML does that for Remember="key").
	 */
	RAVEN_API void Rwindow_set_remember(Rid window, const char* key);
	/** @return The key given to Rwindow_set_remember, or NULL. */
	RAVEN_API const char* Rwindow_get_remember(Rid window);
	/**
	 * @brief Saves the window and its widgets now and writes the file.
	 * @return R_FALSE when the window is not remembered or the file cannot be written.
	 */
	RAVEN_API int Rwindow_save_state(Rid window);
	/**
	 * @brief Puts back what was saved for the window now (its widgets
	 * included): after the application has built content that was not there
	 * at Rwindow_set_remember. @return R_FALSE when nothing was saved for it.
	 */
	RAVEN_API int Rwindow_restore_state(Rid window);
	/** @brief Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT. */
	RAVEN_API void Rwidget_set_remember(Rid widget, RRemember mode);
	RAVEN_API RRemember Rwidget_get_remember(Rid widget);

	/**
	 * @brief Keeps a value of the application in the same file (the last
	 * file opened, a choice of the user): it is there at the next launch.
	 * NULL removes it. Written with the rest (Rstate_save to write now).
	 */
	RAVEN_API void Rstate_set_string(const char* key, const char* value);
	/** @return The value kept under `key`, or `fallback`. Valid until that value changes. */
	RAVEN_API const char* Rstate_get_string(const char* key, const char* fallback);
	/**
	 * @brief Forgets everything remembered (windows, widgets and values); the
	 * file is emptied at the next save. A window still remembered is saved
	 * again when it changes or closes: Rwindow_set_remember(window, NULL)
	 * first for a next launch that starts from the defaults.
	 */
	RAVEN_API void Rstate_clear(void);
	/** @brief Writes what changed now. @return R_FALSE when the file cannot be written. */
	RAVEN_API int Rstate_save(void);
	/**
	 * @brief The file of the remembered state. NULL (the default): state.ini
	 * in a folder named after Rapp_get_id in RAVEN_STATE_DIR when that
	 * variable is set, else in
	 *   Windows   %APPDATA%
	 *   macOS     ~/Library/Application Support (iOS: in the sandbox of the application)
	 *   Linux     $XDG_STATE_HOME, else ~/.local/state
	 *   Android   the internal storage of the application
	 *   browsers  /persistent when the application mounted it (Rweb_mount_persistent): kept in IndexedDB
	 * A run driven by the environment (RAVEN_HEADLESS, RAVEN_SCRIPT...) has no
	 * file unless RAVEN_STATE_DIR is set or a path given here: it remembers in
	 * memory only, and Rstate_get_path gives "".
	 */
	RAVEN_API void Rstate_set_path(const char* path);
	/** @return The file of the remembered state (it may not exist yet). */
	RAVEN_API const char* Rstate_get_path(void);
	/** @brief Seconds a change has to settle before it is written. Default: 1. */
	RAVEN_API void Rstate_set_save_delay(double seconds);

#ifdef __cplusplus
} /* extern "C" */
#endif

#endif /* RAVEN_WINDOW_H */
