// Raven for Zig.
//
// Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.
//
// The C API as it is. Enumerations are c_int with constants, structures are
// extern structs whose fields default to zero (`.{}` is the zeroed structure
// of C), texts are `?[*:0]const u8`: a Zig string literal passes as it is.
// Needs Zig 0.14 or later (tested up to 0.17).
//
//   const r = @import("raven.zig");
//
//   pub fn main() void {
//       _ = r.Rinit(r.R_BACKEND_DEFAULT);
//       const xml = "<Window Title='Hi'><Button Text='Quit' OnClicked='quit'/></Window>";
//       _ = r.Rwindow_create_from_xml(xml, xml.len);
//       r.Raction_bind("quit", quit, null);
//       while (r.Rwait_frame(-1.0) != 0) {}
//       r.Rshutdown();
//   }
//
//   fn quit(sender: r.Rid, action: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void {
//       _ = sender; _ = action; _ = user_data;
//       r.Rquit(0);
//   }
//
// In build.zig: exe.linkSystemLibrary("raven"); exe.linkLibC();
// (Zig can also read the C header itself: @cImport(@cInclude("Raven.h")).)

pub const Rid = u32;
pub const Ruint = u32;
pub const RAVEN_VERSION_MAJOR: c_int = 0;
pub const RAVEN_VERSION_MINOR: c_int = 3;
pub const RAVEN_VERSION_PATCH: c_int = 1;
pub const RAVEN_API_VERSION = "0.3";
pub const R_FALSE: c_int = 0;
pub const R_TRUE: c_int = 1;
pub const R_INVALID_ID: Rid = 0xFFFFFFFF;

pub const RActionContext = opaque {};
pub const RPainter = opaque {};

pub const RBackend = c_int;
/// The renderer of the platform: WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise.
pub const R_BACKEND_DEFAULT: RBackend = 0;
/// Built-in Vulkan renderer.
pub const R_BACKEND_VULKAN: RBackend = 1;
/// Renders nothing. Used for headless runs and unit tests.
pub const R_BACKEND_NULL: RBackend = 2;
/// Backend supplied with Rbackend_register (see raven_backend.h).
pub const R_BACKEND_CUSTOM: RBackend = 3;
/// Browser renderer (Emscripten, WebGL 2).
pub const R_BACKEND_WEBGL: RBackend = 4;
/// Built-in Metal renderer (macOS, iOS).
pub const R_BACKEND_METAL: RBackend = 5;

pub const RError = c_int;
pub const R_NO_ERROR: RError = 0x0070;
pub const R_ERROR_INVALID_ID: RError = 0x0071;
pub const R_ERROR_INVALID_ENUM: RError = 0x0072;
pub const R_ERROR_INVALID_VALUE: RError = 0x0073;
pub const R_ERROR_INVALID_OPERATION: RError = 0x0074;
pub const R_ERROR_BACKEND: RError = 0x0075;
pub const R_ERROR_PLATFORM: RError = 0x0076;
pub const R_ERROR_OUT_OF_MEMORY: RError = 0x0077;
pub const R_ERROR_INVALID_FILE_FORMAT: RError = 0x0078;
pub const R_ERROR_FILE_NOT_FOUND: RError = 0x0079;
pub const R_ERROR_XML: RError = 0x007A;
pub const R_ERROR_WRONG_THREAD: RError = 0x007B;
/// A diagnostic of Raven Script (raven_script.h): the text is the whole message, "error[RS102]: ...".
pub const R_ERROR_SCRIPT: RError = 0x007C;

pub const RSeverity = c_int;
pub const R_SEVERITY_WEAK_WARNING: RSeverity = 0x0080;
pub const R_SEVERITY_WARNING: RSeverity = 0x0081;
pub const R_SEVERITY_ERROR: RSeverity = 0x0082;
pub const R_SEVERITY_FATAL: RSeverity = 0x0083;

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
pub const RAppEvent = c_int;
/// The application is about to leave the front (home, app switcher, a call). Save the state now.
pub const R_APP_WILL_PAUSE: RAppEvent = 0x0B80;
/// The application is in the background: Raven has stopped drawing, and waited until the GPU was idle.
pub const R_APP_DID_PAUSE: RAppEvent = 0x0B81;
/// The application is coming back to the front: Raven draws again.
pub const R_APP_WILL_RESUME: RAppEvent = 0x0B82;
/// The application is in front and takes input again.
pub const R_APP_DID_RESUME: RAppEvent = 0x0B83;
/// The system is low on memory: free what can be made again. Raven then drops its own caches and trims its heap.
pub const R_APP_LOW_MEMORY: RAppEvent = 0x0B84;
/// The application is about to end (Android: the activity is finishing; its window is closed right after).
pub const R_APP_WILL_TERMINATE: RAppEvent = 0x0B85;

pub const RWindowFlags = c_int;
pub const R_WINDOW_DEFAULT: RWindowFlags = 0;
pub const R_WINDOW_NO_RESIZE: RWindowFlags = 1;
pub const R_WINDOW_HIDDEN: RWindowFlags = 2;
pub const R_WINDOW_BORDERLESS: RWindowFlags = 4;
pub const R_WINDOW_MAXIMIZED: RWindowFlags = 8;
/// No title bar from the OS: the content covers the whole window and
/// draws its own header, with a R_WIDGET_HEADER_BAR (raven_shell.h) or
/// with any widget given to Rwidget_set_window_drag. The window is still
/// moved, resized, snapped and maximized by the OS, as it does for its own
/// title bars.
pub const R_WINDOW_CUSTOM_HEADER: RWindowFlags = 0x0010;
/// The window can be seen through: where the application draws nothing
/// opaque, what is behind the window on the screen shows (the desktop,
/// the other applications), not a color of the application. Glass then
/// looks at the screen itself. What the OS does to what shows through is
/// chosen with Rwindow_set_backdrop. See RBackdrop for what each window
/// system can do.
pub const R_WINDOW_TRANSPARENT: RWindowFlags = 0x0020;
/// A splash screen: shown while the application starts. No frame (it
/// implies R_WINDOW_BORDERLESS and R_WINDOW_NO_RESIZE, and cancels
/// R_WINDOW_MAXIMIZED and R_WINDOW_CUSTOM_HEADER), centered on the screen
/// before it is first shown and again when its size changes, above the
/// other windows, out of the taskbar and of Alt+Tab (Windows), of the
/// Window menu and of Cmd+` (macOS), typed _NET_WM_WINDOW_TYPE_SPLASH on
/// X11. Wayland gives it no place of its own: it is a window without frame
/// there. The application destroys it once its main window is ready
/// (creating the main window first keeps Ris_running true).
pub const R_WINDOW_SPLASH_SCREEN: RWindowFlags = 0x0040;

/// Where a window in picture in picture goes (Rwindow_set_picture_in_picture_layout).
pub const RPictureInPictureCorner = c_int;
pub const R_PIP_BOTTOM_RIGHT: RPictureInPictureCorner = 0x0780;
pub const R_PIP_BOTTOM_LEFT: RPictureInPictureCorner = 0x0781;
pub const R_PIP_TOP_RIGHT: RPictureInPictureCorner = 0x0782;
pub const R_PIP_TOP_LEFT: RPictureInPictureCorner = 0x0783;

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
pub const RBackdrop = c_int;
/// Opaque: the window color, or the wallpaper of the theme.
pub const R_BACKDROP_NONE: RBackdrop = 0x0400;
/// The screen behind the window, as it is.
pub const R_BACKDROP_TRANSPARENT: RBackdrop = 0x0401;
/// The screen behind the window, blurred by the OS.
pub const R_BACKDROP_BLUR: RBackdrop = 0x0402;
/// Blurred, tinted and grained by the OS (the acrylic of Windows).
pub const R_BACKDROP_ACRYLIC: RBackdrop = 0x0403;
/// A soft tint taken from the wallpaper of the desktop (the mica of Windows 11).
pub const R_BACKDROP_MICA: RBackdrop = 0x0404;

pub const RWindowSystem = c_int;
pub const R_WINDOW_SYSTEM_NONE: RWindowSystem = 0x0090;
pub const R_WINDOW_SYSTEM_WIN32: RWindowSystem = 0x0091;
pub const R_WINDOW_SYSTEM_X11: RWindowSystem = 0x0092;
pub const R_WINDOW_SYSTEM_WAYLAND: RWindowSystem = 0x0093;
pub const R_WINDOW_SYSTEM_COCOA: RWindowSystem = 0x0094;
pub const R_WINDOW_SYSTEM_EMSCRIPTEN: RWindowSystem = 0x0095;
pub const R_WINDOW_SYSTEM_ANDROID: RWindowSystem = 0x0096;
pub const R_WINDOW_SYSTEM_UIKIT: RWindowSystem = 0x0097;

/// Whether the state of a widget is remembered with the window it is in
/// (Rwidget_set_remember, Remember="..." in XML). See Rwindow_set_remember.
pub const RRemember = c_int;
/// Named Splitters, TabViews, Switchers, Tables, TreeViews, Expanders and DockAreas are remembered; ScrollBoxes are not.
pub const R_REMEMBER_DEFAULT: RRemember = 0x0D10;
/// Remembered when it has a name, a ScrollBox (its scroll offset) too.
pub const R_REMEMBER_ALWAYS: RRemember = 0x0D11;
/// Neither the widget nor what it contains is remembered.
pub const R_REMEMBER_NEVER: RRemember = 0x0D12;

/// What a text input holds: on mobile it picks the on-screen keyboard (letters, @, digits...).
pub const RTextInputType = c_int;
pub const R_TEXT_INPUT_TYPE_TEXT: RTextInputType = 0x0B60;
pub const R_TEXT_INPUT_TYPE_EMAIL: RTextInputType = 0x0B61;
pub const R_TEXT_INPUT_TYPE_NUMBER: RTextInputType = 0x0B62;
/// Digits and a decimal separator.
pub const R_TEXT_INPUT_TYPE_DECIMAL: RTextInputType = 0x0B63;
pub const R_TEXT_INPUT_TYPE_PHONE: RTextInputType = 0x0B64;
pub const R_TEXT_INPUT_TYPE_URL: RTextInputType = 0x0B65;
pub const R_TEXT_INPUT_TYPE_SEARCH: RTextInputType = 0x0B66;

/// The label and meaning of the return key of the on-screen keyboard. Enter does the same on every key.
pub const RReturnKey = c_int;
pub const R_RETURN_KEY_DEFAULT: RReturnKey = 0x0B70;
pub const R_RETURN_KEY_DONE: RReturnKey = 0x0B71;
pub const R_RETURN_KEY_GO: RReturnKey = 0x0B72;
pub const R_RETURN_KEY_NEXT: RReturnKey = 0x0B73;
pub const R_RETURN_KEY_SEARCH: RReturnKey = 0x0B74;
pub const R_RETURN_KEY_SEND: RReturnKey = 0x0B75;

/// Edges and corners of a window, for Rwindow_begin_resize.
pub const RWindowEdge = c_int;
pub const R_EDGE_LEFT: RWindowEdge = 0x00D0;
pub const R_EDGE_RIGHT: RWindowEdge = 0x00D1;
pub const R_EDGE_TOP: RWindowEdge = 0x00D2;
pub const R_EDGE_BOTTOM: RWindowEdge = 0x00D3;
pub const R_EDGE_TOP_LEFT: RWindowEdge = 0x00D4;
pub const R_EDGE_TOP_RIGHT: RWindowEdge = 0x00D5;
pub const R_EDGE_BOTTOM_LEFT: RWindowEdge = 0x00D6;
pub const R_EDGE_BOTTOM_RIGHT: RWindowEdge = 0x00D7;

pub const RMouseButton = c_int;
pub const R_MOUSE_LEFT: RMouseButton = 0;
pub const R_MOUSE_RIGHT: RMouseButton = 1;
pub const R_MOUSE_MIDDLE: RMouseButton = 2;
pub const R_MOUSE_X1: RMouseButton = 3;
pub const R_MOUSE_X2: RMouseButton = 4;

pub const RModifier = c_int;
pub const R_MOD_SHIFT: RModifier = 1;
pub const R_MOD_CTRL: RModifier = 2;
pub const R_MOD_ALT: RModifier = 4;
pub const R_MOD_SUPER: RModifier = 8;

pub const RCursor = c_int;
pub const R_CURSOR_ARROW: RCursor = 0x00B0;
pub const R_CURSOR_IBEAM: RCursor = 0x00B1;
pub const R_CURSOR_HAND: RCursor = 0x00B2;
pub const R_CURSOR_CROSSHAIR: RCursor = 0x00B3;
pub const R_CURSOR_RESIZE_H: RCursor = 0x00B4;
pub const R_CURSOR_RESIZE_V: RCursor = 0x00B5;
pub const R_CURSOR_RESIZE_NWSE: RCursor = 0x00B6;
pub const R_CURSOR_RESIZE_NESW: RCursor = 0x00B7;
pub const R_CURSOR_MOVE: RCursor = 0x00B8;
pub const R_CURSOR_NOT_ALLOWED: RCursor = 0x00B9;
/// No pointer at all (a game that hides it). Windows; elsewhere the arrow.
pub const R_CURSOR_NONE: RCursor = 0x00BA;

/// Keyboard keys. Printable keys use their upper-case ASCII code.
pub const RKey = c_int;
pub const R_KEY_UNKNOWN: RKey = 0;
pub const R_KEY_SPACE: RKey = 0x0020;
pub const R_KEY_APOSTROPHE: RKey = 0x0027;
pub const R_KEY_COMMA: RKey = 0x002C;
pub const R_KEY_MINUS: RKey = 0x002D;
pub const R_KEY_PERIOD: RKey = 0x002E;
pub const R_KEY_SLASH: RKey = 0x002F;
pub const R_KEY_0: RKey = 0x0030;
pub const R_KEY_1: RKey = 0x0031;
pub const R_KEY_2: RKey = 0x0032;
pub const R_KEY_3: RKey = 0x0033;
pub const R_KEY_4: RKey = 0x0034;
pub const R_KEY_5: RKey = 0x0035;
pub const R_KEY_6: RKey = 0x0036;
pub const R_KEY_7: RKey = 0x0037;
pub const R_KEY_8: RKey = 0x0038;
pub const R_KEY_9: RKey = 0x0039;
pub const R_KEY_SEMICOLON: RKey = 0x003B;
pub const R_KEY_EQUAL: RKey = 0x003D;
pub const R_KEY_A: RKey = 0x0041;
pub const R_KEY_B: RKey = 0x0042;
pub const R_KEY_C: RKey = 0x0043;
pub const R_KEY_D: RKey = 0x0044;
pub const R_KEY_E: RKey = 0x0045;
pub const R_KEY_F: RKey = 0x0046;
pub const R_KEY_G: RKey = 0x0047;
pub const R_KEY_H: RKey = 0x0048;
pub const R_KEY_I: RKey = 0x0049;
pub const R_KEY_J: RKey = 0x004A;
pub const R_KEY_K: RKey = 0x004B;
pub const R_KEY_L: RKey = 0x004C;
pub const R_KEY_M: RKey = 0x004D;
pub const R_KEY_N: RKey = 0x004E;
pub const R_KEY_O: RKey = 0x004F;
pub const R_KEY_P: RKey = 0x0050;
pub const R_KEY_Q: RKey = 0x0051;
pub const R_KEY_R: RKey = 0x0052;
pub const R_KEY_S: RKey = 0x0053;
pub const R_KEY_T: RKey = 0x0054;
pub const R_KEY_U: RKey = 0x0055;
pub const R_KEY_V: RKey = 0x0056;
pub const R_KEY_W: RKey = 0x0057;
pub const R_KEY_X: RKey = 0x0058;
pub const R_KEY_Y: RKey = 0x0059;
pub const R_KEY_Z: RKey = 0x005A;
pub const R_KEY_LEFT_BRACKET: RKey = 0x005B;
pub const R_KEY_BACKSLASH: RKey = 0x005C;
pub const R_KEY_RIGHT_BRACKET: RKey = 0x005D;
pub const R_KEY_GRAVE: RKey = 0x0060;
pub const R_KEY_ESCAPE: RKey = 0x0100;
pub const R_KEY_ENTER: RKey = 0x0101;
pub const R_KEY_TAB: RKey = 0x0102;
pub const R_KEY_BACKSPACE: RKey = 0x0103;
pub const R_KEY_INSERT: RKey = 0x0104;
pub const R_KEY_DELETE: RKey = 0x0105;
pub const R_KEY_RIGHT: RKey = 0x0106;
pub const R_KEY_LEFT: RKey = 0x0107;
pub const R_KEY_DOWN: RKey = 0x0108;
pub const R_KEY_UP: RKey = 0x0109;
pub const R_KEY_PAGE_UP: RKey = 0x010A;
pub const R_KEY_PAGE_DOWN: RKey = 0x010B;
pub const R_KEY_HOME: RKey = 0x010C;
pub const R_KEY_END: RKey = 0x010D;
pub const R_KEY_CAPS_LOCK: RKey = 0x010E;
pub const R_KEY_PRINT_SCREEN: RKey = 0x010F;
pub const R_KEY_PAUSE: RKey = 0x0110;
pub const R_KEY_F1: RKey = 0x0111;
pub const R_KEY_F2: RKey = 0x0112;
pub const R_KEY_F3: RKey = 0x0113;
pub const R_KEY_F4: RKey = 0x0114;
pub const R_KEY_F5: RKey = 0x0115;
pub const R_KEY_F6: RKey = 0x0116;
pub const R_KEY_F7: RKey = 0x0117;
pub const R_KEY_F8: RKey = 0x0118;
pub const R_KEY_F9: RKey = 0x0119;
pub const R_KEY_F10: RKey = 0x011A;
pub const R_KEY_F11: RKey = 0x011B;
pub const R_KEY_F12: RKey = 0x011C;
pub const R_KEY_KP_0: RKey = 0x011D;
pub const R_KEY_KP_1: RKey = 0x011E;
pub const R_KEY_KP_2: RKey = 0x011F;
pub const R_KEY_KP_3: RKey = 0x0120;
pub const R_KEY_KP_4: RKey = 0x0121;
pub const R_KEY_KP_5: RKey = 0x0122;
pub const R_KEY_KP_6: RKey = 0x0123;
pub const R_KEY_KP_7: RKey = 0x0124;
pub const R_KEY_KP_8: RKey = 0x0125;
pub const R_KEY_KP_9: RKey = 0x0126;
pub const R_KEY_KP_DECIMAL: RKey = 0x0127;
pub const R_KEY_KP_DIVIDE: RKey = 0x0128;
pub const R_KEY_KP_MULTIPLY: RKey = 0x0129;
pub const R_KEY_KP_SUBTRACT: RKey = 0x012A;
pub const R_KEY_KP_ADD: RKey = 0x012B;
pub const R_KEY_KP_ENTER: RKey = 0x012C;
pub const R_KEY_LEFT_SHIFT: RKey = 0x012D;
pub const R_KEY_LEFT_CTRL: RKey = 0x012E;
pub const R_KEY_LEFT_ALT: RKey = 0x012F;
pub const R_KEY_LEFT_SUPER: RKey = 0x0130;
pub const R_KEY_RIGHT_SHIFT: RKey = 0x0131;
pub const R_KEY_RIGHT_CTRL: RKey = 0x0132;
pub const R_KEY_RIGHT_ALT: RKey = 0x0133;
pub const R_KEY_RIGHT_SUPER: RKey = 0x0134;
pub const R_KEY_MENU: RKey = 0x0135;
pub const R_KEY_COUNT: RKey = 0x0136;

pub const REventType = c_int;
pub const R_EVENT_NONE: REventType = 0x00C0;
pub const R_EVENT_MOUSE_MOVE: REventType = 0x00C1;
pub const R_EVENT_MOUSE_DOWN: REventType = 0x00C2;
pub const R_EVENT_MOUSE_UP: REventType = 0x00C3;
pub const R_EVENT_MOUSE_WHEEL: REventType = 0x00C4;
pub const R_EVENT_MOUSE_ENTER: REventType = 0x00C5;
pub const R_EVENT_MOUSE_LEAVE: REventType = 0x00C6;
pub const R_EVENT_KEY_DOWN: REventType = 0x00C7;
pub const R_EVENT_KEY_UP: REventType = 0x00C8;
/// A character was typed. `codepoint` holds the Unicode scalar value.
pub const R_EVENT_TEXT: REventType = 0x00C9;
pub const R_EVENT_FOCUS_GAINED: REventType = 0x00CA;
pub const R_EVENT_FOCUS_LOST: REventType = 0x00CB;

/// Moments of a drag coming from another application (files from the file manager, text...).
pub const RDropPhase = c_int;
/// The pointer came over the target.
pub const R_DROP_ENTER: RDropPhase = 0x00E0;
/// It moves over the target.
pub const R_DROP_MOVE: RDropPhase = 0x00E1;
/// It left the target without dropping.
pub const R_DROP_LEAVE: RDropPhase = 0x00E2;
/// The user dropped: `paths` and `text` hold what was dropped.
pub const R_DROP_DROPPED: RDropPhase = 0x00E3;

/// What the application that takes a drag does with it (Rdrag_begin_external): a bitmask of what is allowed, or the one done.
pub const RDragOperation = c_int;
/// Nothing was taken: dropped where nothing accepted it, or cancelled.
pub const R_DRAG_OPERATION_NONE: RDragOperation = 0;
/// The target made a copy: the source keeps its data.
pub const R_DRAG_OPERATION_COPY: RDragOperation = 1;
/// The target took the data: the source removes it (a file the file manager moved...).
pub const R_DRAG_OPERATION_MOVE: RDragOperation = 2;
/// The target made a link, an alias or a shortcut to it.
pub const R_DRAG_OPERATION_LINK: RDragOperation = 4;

/// What a finger does on a widget (Rwidget_set_touch_mode).
pub const RTouchMode = c_int;
/// The finger scrolls what scrolls under it, and is a mouse elsewhere (default).
pub const R_TOUCH_MODE_AUTO: RTouchMode = 0x0480;
/// A finger moving on the widget always scrolls what contains it, even over a control that drags.
pub const R_TOUCH_MODE_SCROLL: RTouchMode = 0x0481;
/// The finger is a mouse on the widget: pressing presses at once, moving drags, nothing scrolls.
pub const R_TOUCH_MODE_MOUSE: RTouchMode = 0x0482;
/// Fingers are ignored on the widget (only its touch callback sees them): a surface for the pen.
pub const R_TOUCH_MODE_NONE: RTouchMode = 0x0483;

pub const RTouchPhase = c_int;
/// A finger came down.
pub const R_TOUCH_DOWN: RTouchPhase = 0x0490;
pub const R_TOUCH_MOVE: RTouchPhase = 0x0491;
/// The finger was lifted.
pub const R_TOUCH_UP: RTouchPhase = 0x0492;
/// The system took the finger away (a gesture of its own, the window lost it): nothing must happen as for a lift.
pub const R_TOUCH_CANCEL: RTouchPhase = 0x0493;

pub const RPenPhase = c_int;
/// The tip touched the screen.
pub const R_PEN_DOWN: RPenPhase = 0x04A0;
/// The pen moves while touching.
pub const R_PEN_MOVE: RPenPhase = 0x04A1;
/// The tip left the screen.
pub const R_PEN_UP: RPenPhase = 0x04A2;
/// The pen moves near the screen without touching it.
pub const R_PEN_HOVER: RPenPhase = 0x04A3;
/// The pen went out of reach.
pub const R_PEN_LEAVE: RPenPhase = 0x04A4;

/// Buttons on the side of a pen (RPenEvent::buttons).
pub const RPenButton = c_int;
pub const R_PEN_BUTTON_BARREL: RPenButton = 1;
pub const R_PEN_BUTTON_BARREL2: RPenButton = 2;

pub const RGesturePhase = c_int;
/// A second finger came down (a touch screen), or the system recognized a gesture (a trackpad).
pub const R_GESTURE_BEGIN: RGesturePhase = 0x04B0;
pub const R_GESTURE_UPDATE: RGesturePhase = 0x04B1;
/// Fewer than two fingers remain, or the fingers left the trackpad (RGestureEvent::cancelled: the system took the gesture back).
pub const R_GESTURE_END: RGesturePhase = 0x04B2;

/// What the fingers of a gesture do (RGestureEvent::kind).
pub const RGestureKind = c_int;
/// Two fingers that pinch, turn and move together: scale, rotation and pan.
pub const R_GESTURE_PINCH: RGestureKind = 0x04C0;
/// Three or more fingers that move together on a trackpad: only the pan
/// (scale stays 1). By default, a swipe across goes back or forward.
pub const R_GESTURE_SWIPE: RGestureKind = 0x04C1;

/// Where the fingers of a gesture are (RGestureEvent::device).
pub const RGestureDevice = c_int;
/// On the screen: the library recognized the gesture.
pub const R_GESTURE_DEVICE_TOUCHSCREEN: RGestureDevice = 0x04D0;
/// On a trackpad: the system recognized the gesture; the fingers are not on the window (x, y is the pointer).
pub const R_GESTURE_DEVICE_TRACKPAD: RGestureDevice = 0x04D1;

/// The looks. Each one comes dark and light.
///
/// Raven's looks are the default; the ones of the platforms imitate them
/// closely (their shapes, colors, sizes, states and motion), without using
/// their widgets. The looks of the platforms are opaque, except macOS Glass
/// (macOS 26), whose bars, menus and floating surfaces are glass as on the
/// system; the glass materials themselves (Rtheme_set_material) belong to
/// the glass looks of Raven.
pub const RLook = c_int;
/// Raven, flat and dense, for tools. The look at start.
pub const R_LOOK_RAVEN_DARK: RLook = 0x00E0;
pub const R_LOOK_RAVEN_LIGHT: RLook = 0x00E1;
/// Raven in glass: controls are capsules of translucent glass that refract
/// and blur what is behind them, catch the light on their rim and react
/// to the pointer with short animations. Windows get a soft colored
/// background unless they have their own (Rwindow_set_background,
/// Rwindow_set_clear_color).
pub const R_LOOK_RAVEN_GLASS_DARK: RLook = 0x00E2;
pub const R_LOOK_RAVEN_GLASS_LIGHT: RLook = 0x00E3;
/// High contrast, for low vision: pure black and white, yellow (or blue)
/// focus and selection, thick borders, larger text (raven_accessibility.h,
/// Raccessibility_set_high_contrast).
pub const R_LOOK_RAVEN_HIGH_CONTRAST_DARK: RLook = 0x00E4;
pub const R_LOOK_RAVEN_HIGH_CONTRAST_LIGHT: RLook = 0x00E5;
/// Windows 11 (Fluent): its controls, its colors, the accent color the
/// user chose (on Windows), the Segoe UI font when the system has it, and
/// motion without bounce.
pub const R_LOOK_WINDOWS_DARK: RLook = 0x00E6;
pub const R_LOOK_WINDOWS_LIGHT: RLook = 0x00E7;
/// macOS (Sequoia, Aqua): its controls, its colors, the accent color the
/// user chose (on macOS), the San Francisco font when the system has it,
/// no change under the pointer, and selections in the accent color.
pub const R_LOOK_MACOS_DARK: RLook = 0x00E8;
pub const R_LOOK_MACOS_LIGHT: RLook = 0x00E9;
/// GNOME (libadwaita), the desktop of most Linux distributions: flat
/// rounded controls, the accent and the font of the desktop (on Linux).
pub const R_LOOK_GNOME_DARK: RLook = 0x00EA;
pub const R_LOOK_GNOME_LIGHT: RLook = 0x00EB;
/// The look of the platform the application runs on: Windows on Windows,
/// macOS on macOS (macOS Glass from macOS 26 on), GNOME on Linux and the
/// other systems.
pub const R_LOOK_NATIVE_DARK: RLook = 0x00EC;
pub const R_LOOK_NATIVE_LIGHT: RLook = 0x00ED;
/// macOS 26 (Tahoe, Liquid Glass): the controls of macOS, larger and
/// rounder, and glass where the system puts it, on what floats above the
/// content: header bars and their buttons, menus, drop-down lists,
/// tooltips, sheets; the knobs of sliders and switches turn into a lens
/// of clear glass while they are held. The content itself (fields, lists,
/// text) stays opaque. The accent color and the font of the system, on
/// macOS.
pub const R_LOOK_MACOS_GLASS_DARK: RLook = 0x00EE;
pub const R_LOOK_MACOS_GLASS_LIGHT: RLook = 0x00EF;

/// @deprecated The built-in themes of Raven 0.2, now looks: R_THEME_DARK is
/// R_LOOK_RAVEN_DARK and so on, and Rtheme_apply is Rlook_set.
pub const RTheme = c_int;
/// Flat, dense themes for tools.
pub const R_THEME_DARK: RTheme = 0x00E0;
pub const R_THEME_LIGHT: RTheme = 0x00E1;
/// Glass themes: controls are capsules of translucent glass that refract
/// and blur what is behind them, catch the light on their rim and react
/// to the pointer with short animations. Windows get a soft colored
/// background unless they have their own (Rwindow_set_background,
/// Rwindow_set_clear_color).
pub const R_THEME_GLASS_DARK: RTheme = 0x00E2;
pub const R_THEME_GLASS_LIGHT: RTheme = 0x00E3;
/// High contrast, for low vision: pure black and white, yellow (or blue)
/// focus and selection, thick borders, larger text (raven_accessibility.h,
/// Raccessibility_set_high_contrast).
pub const R_THEME_HIGH_CONTRAST_DARK: RTheme = 0x00E4;
pub const R_THEME_HIGH_CONTRAST_LIGHT: RTheme = 0x00E5;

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
pub const RMaterial = c_int;
/// Opaque: filled with the colors of the theme. The material of R_THEME_DARK and R_THEME_LIGHT.
pub const R_MATERIAL_SOLID: RMaterial = 0x02E0;
/// Clear glass: what is behind stays sharp enough to be recognized, strongly bent at the rim.
pub const R_MATERIAL_GLASS: RMaterial = 0x02E1;
/// Frosted glass: what is behind is blurred into soft colors. The material of the glass themes.
pub const R_MATERIAL_FROSTED_GLASS: RMaterial = 0x02E2;
/// Frosted glass colored by the accent color of the theme (or of the widget): for what must stand out.
pub const R_MATERIAL_TINTED_GLASS: RMaterial = 0x02E3;
/// Not a material: "the one of the theme". Removes the material given to a widget.
pub const R_MATERIAL_DEFAULT: RMaterial = 0x02E4;

/// Color roles. The comment lists the widgets reading each role.
pub const RColorRole = c_int;
/// Window clear color.
pub const R_COLOR_WINDOW: RColorRole = 0x0100;
/// Border background.
pub const R_COLOR_PANEL: RColorRole = 0x0101;
/// Border outline, list and input outlines.
pub const R_COLOR_BORDER: RColorRole = 0x0102;
/// Text. Inherited by the children of the widget it is set on.
pub const R_COLOR_TEXT: RColorRole = 0x0103;
pub const R_COLOR_TEXT_DISABLED: RColorRole = 0x0104;
pub const R_COLOR_TEXT_PLACEHOLDER: RColorRole = 0x0105;
/// Primary buttons, checked boxes, slider fill, progress fill.
pub const R_COLOR_ACCENT: RColorRole = 0x0106;
pub const R_COLOR_ACCENT_HOVERED: RColorRole = 0x0107;
pub const R_COLOR_ACCENT_PRESSED: RColorRole = 0x0108;
/// Text and marks drawn on top of the accent color.
pub const R_COLOR_ACCENT_TEXT: RColorRole = 0x0109;
/// Button, combo box, check box background.
pub const R_COLOR_CONTROL: RColorRole = 0x010A;
pub const R_COLOR_CONTROL_HOVERED: RColorRole = 0x010B;
pub const R_COLOR_CONTROL_PRESSED: RColorRole = 0x010C;
pub const R_COLOR_CONTROL_BORDER: RColorRole = 0x010D;
/// Text input, spin box, list and tree background.
pub const R_COLOR_INPUT: RColorRole = 0x010E;
/// Keyboard focus outline.
pub const R_COLOR_FOCUS: RColorRole = 0x010F;
/// Selected rows and selected text.
pub const R_COLOR_SELECTION: RColorRole = 0x0110;
pub const R_COLOR_ROW_HOVERED: RColorRole = 0x0111;
/// Slider track, progress background, scrollbar track.
pub const R_COLOR_TRACK: RColorRole = 0x0112;
/// Scrollbar thumb, slider handle.
pub const R_COLOR_HANDLE: RColorRole = 0x0113;
pub const R_COLOR_HANDLE_HOVERED: RColorRole = 0x0114;
pub const R_COLOR_SEPARATOR: RColorRole = 0x0115;
/// Menu bar, tab bar, expander header.
pub const R_COLOR_HEADER: RColorRole = 0x0116;
pub const R_COLOR_HEADER_HOVERED: RColorRole = 0x0117;
/// Active tab.
pub const R_COLOR_TAB_ACTIVE: RColorRole = 0x0118;
/// Menus, combo box lists.
pub const R_COLOR_POPUP: RColorRole = 0x0119;
pub const R_COLOR_POPUP_BORDER: RColorRole = 0x011A;
pub const R_COLOR_SHADOW: RColorRole = 0x011B;
pub const R_COLOR_TOOLTIP: RColorRole = 0x011C;
pub const R_COLOR_TOOLTIP_TEXT: RColorRole = 0x011D;
/// Track of a switch that is on.
pub const R_COLOR_SWITCH: RColorRole = 0x011E;
/// What went well, what needs attention, what is wrong or destroys something (markers, badges, classes).
pub const R_COLOR_SUCCESS: RColorRole = 0x011F;
pub const R_COLOR_WARNING: RColorRole = 0x0120;
pub const R_COLOR_DANGER: RColorRole = 0x0121;
/// Links of formatted text.
pub const R_COLOR_LINK: RColorRole = 0x0122;
/// Background of code in formatted text.
pub const R_COLOR_CODE: RColorRole = 0x0123;
/// The matches of a search in a text editor (usually see-through).
pub const R_COLOR_SEARCH_MATCH: RColorRole = 0x0124;
/// The selected match of a search in a text editor.
pub const R_COLOR_SEARCH_CURRENT: RColorRole = 0x0125;
/// Wavy underline of the misspelled words of a TextInput or a TextEditor (spell checking).
pub const R_COLOR_SPELLING: RColorRole = 0x0126;
/// Diff view: the background of an added line and of a removed line (see-through: the background shows).
pub const R_COLOR_DIFF_ADDED: RColorRole = 0x0127;
pub const R_COLOR_DIFF_REMOVED: RColorRole = 0x0128;
/// Diff view: the words that changed inside an added line and inside a removed line, over the color of the line.
pub const R_COLOR_DIFF_ADDED_WORD: RColorRole = 0x0129;
pub const R_COLOR_DIFF_REMOVED_WORD: RColorRole = 0x012A;

/// Sizes, in logical units.
pub const RMetric = c_int;
pub const R_METRIC_FONT_SIZE: RMetric = 0x0140;
pub const R_METRIC_CORNER_RADIUS: RMetric = 0x0141;
pub const R_METRIC_BORDER_WIDTH: RMetric = 0x0142;
/// Height of buttons, inputs, combo boxes, tabs, menu bars.
pub const R_METRIC_CONTROL_HEIGHT: RMetric = 0x0143;
/// Horizontal / vertical padding inside controls.
pub const R_METRIC_PADDING_X: RMetric = 0x0144;
pub const R_METRIC_PADDING_Y: RMetric = 0x0145;
/// Gap between an icon or a check mark and its text.
pub const R_METRIC_SPACING: RMetric = 0x0146;
pub const R_METRIC_SCROLLBAR_SIZE: RMetric = 0x0147;
/// Height of list, tree and menu rows.
pub const R_METRIC_ROW_HEIGHT: RMetric = 0x0148;
/// Indentation per tree level.
pub const R_METRIC_INDENT: RMetric = 0x0149;
pub const R_METRIC_SPLITTER_SIZE: RMetric = 0x014A;
pub const R_METRIC_CHECK_SIZE: RMetric = 0x014B;
pub const R_METRIC_SLIDER_HANDLE_SIZE: RMetric = 0x014C;
/// Corner radius of menus, drop-down lists and tooltips.
pub const R_METRIC_POPUP_RADIUS: RMetric = 0x014D;
/// The glass of the theme: each one multiplies what the material gives,
/// 1 = unchanged. Frost (how much is blurred), refraction (how far the rim
/// bends what is behind), saturation (of what is seen through), rim (the
/// light it catches) and shadow (the one it drops).
pub const R_METRIC_GLASS_FROST: RMetric = 0x014E;
pub const R_METRIC_GLASS_REFRACTION: RMetric = 0x014F;
pub const R_METRIC_GLASS_SATURATION: RMetric = 0x0150;
pub const R_METRIC_GLASS_RIM: RMetric = 0x0151;
pub const R_METRIC_GLASS_SHADOW: RMetric = 0x0152;
/// Radius of the blur of a BackgroundBlur that was not given one.
pub const R_METRIC_BLUR_RADIUS: RMetric = 0x0153;

/// The styles of a font (Rfont_get_variant).
pub const RFontStyle = c_int;
pub const R_FONT_REGULAR: RFontStyle = 0x0420;
pub const R_FONT_BOLD: RFontStyle = 0x0421;
pub const R_FONT_ITALIC: RFontStyle = 0x0422;
pub const R_FONT_BOLD_ITALIC: RFontStyle = 0x0423;

pub const RFilterType = c_int;
pub const R_FILTER_LINEAR: RFilterType = 0x02C0;
/// No smoothing: keeps pixel art sharp.
pub const R_FILTER_NEAREST: RFilterType = 0x02C1;
/// Smooth, with mipmaps: an image shown much smaller than its size stays
/// clean instead of shimmering, for a third more GPU memory. The default
/// of the textures made from image files (Rtexture_create...). Backends
/// without mipmaps treat it as R_FILTER_LINEAR.
pub const R_FILTER_MIPMAP: RFilterType = 0x02C2;

pub const RWidgetType = c_int;
/// Stacks children top to bottom. Slate: SVerticalBox.
pub const R_WIDGET_VBOX: RWidgetType = 0x0200;
/// Stacks children left to right. Slate: SHorizontalBox.
pub const R_WIDGET_HBOX: RWidgetType = 0x0201;
/// Rows and columns with spans and fill coefficients. Slate: SGridPanel.
pub const R_WIDGET_GRID: RWidgetType = 0x0202;
/// Grid whose cells all have the same size. Slate: SUniformGridPanel.
pub const R_WIDGET_UNIFORM_GRID: RWidgetType = 0x0203;
/// Draws children on top of each other. Slate: SOverlay.
pub const R_WIDGET_OVERLAY: RWidgetType = 0x0204;
/// One child with a background, an outline and inner padding. Slate: SBorder.
pub const R_WIDGET_BORDER: RWidgetType = 0x0205;
/// One child with size constraints or a fixed aspect ratio. Slate: SBox.
pub const R_WIDGET_SIZE_BOX: RWidgetType = 0x0206;
/// Empty space. Slate: SSpacer.
pub const R_WIDGET_SPACER: RWidgetType = 0x0207;
/// Scrollable stack of children. Slate: SScrollBox.
pub const R_WIDGET_SCROLL_BOX: RWidgetType = 0x0208;
/// Children separated by draggable handles. Slate: SSplitter.
pub const R_WIDGET_SPLITTER: RWidgetType = 0x0209;
/// Flows children and wraps to the next line. Slate: SWrapBox.
pub const R_WIDGET_WRAP_BOX: RWidgetType = 0x020A;
/// Children placed with anchors and offsets. Slate: SConstraintCanvas.
pub const R_WIDGET_CANVAS: RWidgetType = 0x020B;
/// Shows one child at a time. Slate: SWidgetSwitcher.
pub const R_WIDGET_SWITCHER: RWidgetType = 0x020C;
/// Tab bar + one page per child.
pub const R_WIDGET_TAB_VIEW: RWidgetType = 0x020D;
/// Collapsible header + one child. Slate: SExpandableArea.
pub const R_WIDGET_EXPANDER: RWidgetType = 0x020E;
pub const R_WIDGET_LABEL: RWidgetType = 0x020F;
pub const R_WIDGET_BUTTON: RWidgetType = 0x0210;
pub const R_WIDGET_CHECKBOX: RWidgetType = 0x0211;
pub const R_WIDGET_SLIDER: RWidgetType = 0x0212;
pub const R_WIDGET_PROGRESSBAR: RWidgetType = 0x0213;
pub const R_WIDGET_IMAGE: RWidgetType = 0x0214;
pub const R_WIDGET_TEXT_INPUT: RWidgetType = 0x0215;
pub const R_WIDGET_SPIN_BOX: RWidgetType = 0x0216;
pub const R_WIDGET_COMBO_BOX: RWidgetType = 0x0217;
pub const R_WIDGET_SEPARATOR: RWidgetType = 0x0218;
pub const R_WIDGET_LIST_VIEW: RWidgetType = 0x0219;
pub const R_WIDGET_TREE_VIEW: RWidgetType = 0x021A;
pub const R_WIDGET_MENU_BAR: RWidgetType = 0x021B;
pub const R_WIDGET_MENU: RWidgetType = 0x021C;
pub const R_WIDGET_MENU_ITEM: RWidgetType = 0x021D;
/// Area showing content rendered by the application.
pub const R_WIDGET_VIEWPORT: RWidgetType = 0x021E;
/// Widget painted and measured by application callbacks.
pub const R_WIDGET_CUSTOM: RWidgetType = 0x021F;
/// Multi-line text editor.
pub const R_WIDGET_TEXT_EDITOR: RWidgetType = 0x0220;
/// Title bar of a window with a custom header, holding any widget.
pub const R_WIDGET_HEADER_BAR: RWidgetType = 0x0221;
/// Panels docked side by side or behind tabs, that the user rearranges.
pub const R_WIDGET_DOCK_AREA: RWidgetType = 0x0222;
/// A capsule that unfolds into a panel, at the top of a window.
pub const R_WIDGET_ISLAND: RWidgetType = 0x0223;
/// Explorer of the files of the computer.
pub const R_WIDGET_FILE_BROWSER: RWidgetType = 0x0224;
/// One child over a blurred view of what is behind it.
pub const R_WIDGET_BACKGROUND_BLUR: RWidgetType = 0x0225;
/// Chooses a color: hue, saturation, value, opacity, by hand or by numbers.
pub const R_WIDGET_COLOR_PICKER: RWidgetType = 0x0226;
/// Tracks of clips and keys along a time ruler.
pub const R_WIDGET_TIMELINE: RWidgetType = 0x0227;
/// Nodes linked by wires, on a canvas that pans and zooms.
pub const R_WIDGET_NODE_GRAPH: RWidgetType = 0x0228;
/// Grid of tiles (an icon over a name), virtualized. Slate: STileView.
pub const R_WIDGET_TILE_VIEW: RWidgetType = 0x0229;
/// Blocks that snap into each other, in the style of Scratch.
pub const R_WIDGET_BLOCK_EDITOR: RWidgetType = 0x022A;
/// Rows of cells under columns that can be resized and sorted, virtualized.
pub const R_WIDGET_TABLE: RWidgetType = 0x022B;
/// A date, chosen in a calendar that drops down.
pub const R_WIDGET_DATE_PICKER: RWidgetType = 0x022C;
/// A time of the day: hours, minutes, optionally seconds.
pub const R_WIDGET_TIME_PICKER: RWidgetType = 0x022D;
/// A short message that rises for a few seconds, with an optional action ("Undo").
pub const R_WIDGET_TOAST: RWidgetType = 0x022E;
/// The path to the current place: links separated by chevrons.
pub const R_WIDGET_BREADCRUMB: RWidgetType = 0x022F;
/// A score shown and chosen with stars.
pub const R_WIDGET_RATING: RWidgetType = 0x0230;
/// Page numbers with previous and next.
pub const R_WIDGET_PAGINATION: RWidgetType = 0x0231;
/// Curves of X / Y data: legend, line styles, markers, log axes, a second X and Y axis, pan and zoom.
pub const R_WIDGET_PLOT: RWidgetType = 0x0232;
/// The pages of a PDF document, scrolled and zoomed (drawn by PDFium, loaded at run time).
pub const R_WIDGET_PDF_VIEW: RWidgetType = 0x0233;
/// The charts of dashboards: pie, donut, gauge, heatmap, sparkline (RChartKind).
pub const R_WIDGET_CHART: RWidgetType = 0x0234;
/// A map of slippy-map tiles given by the application (or read from files): panned, zoomed, with markers.
pub const R_WIDGET_MAP_VIEW: RWidgetType = 0x0235;
/// Pages shown one at a time and swiped (a page view), with dots and arrows.
pub const R_WIDGET_CAROUSEL: RWidgetType = 0x0236;
/// A web page shown by the engine of the system (WKWebView, WebView2) in a view kept over the widget.
pub const R_WIDGET_SYSTEM_WEB_VIEW: RWidgetType = 0x0237;
/// The differences between two texts or a patch: unified or side by side, folded, virtualized (raven_tools.h).
pub const R_WIDGET_DIFF_VIEW: RWidgetType = 0x0238;
/// A diagram written in Mermaid: flowchart, sequence, state, class, ER, Gantt, XYChart, timeline, gitGraph, mindmap, pie (raven_tools.h).
pub const R_WIDGET_MERMAID_VIEW: RWidgetType = 0x0239;
/// A Table whose rows nest (files and folders): a hierarchy with columns, stored or virtual (raven_controls.h).
pub const R_WIDGET_TREE_TABLE: RWidgetType = 0x023A;
/// Styled text edited: paragraphs, titles, lists, quotes, code; bold, italic, links; Markdown and HTML (raven_text_editor.h).
pub const R_WIDGET_RICH_TEXT_EDITOR: RWidgetType = 0x023B;
/// The picture of a media player, with controls (raven_controls.h, VIDEO AND SOUND).
pub const R_WIDGET_VIDEO_VIEW: RWidgetType = 0x023C;
/// A Lottie animation (Bodymovin JSON from After Effects or LottieFiles), played (raven_controls.h).
pub const R_WIDGET_LOTTIE_VIEW: RWidgetType = 0x023D;

pub const RHAlign = c_int;
pub const R_HALIGN_FILL: RHAlign = 0x0240;
pub const R_HALIGN_LEFT: RHAlign = 0x0241;
pub const R_HALIGN_CENTER: RHAlign = 0x0242;
pub const R_HALIGN_RIGHT: RHAlign = 0x0243;

pub const RVAlign = c_int;
pub const R_VALIGN_FILL: RVAlign = 0x0250;
pub const R_VALIGN_TOP: RVAlign = 0x0251;
pub const R_VALIGN_CENTER: RVAlign = 0x0252;
pub const R_VALIGN_BOTTOM: RVAlign = 0x0253;

pub const RVisibility = c_int;
/// Drawn and laid out.
pub const R_VISIBLE: RVisibility = 0x0260;
/// Not drawn, but still takes its space in the layout.
pub const R_HIDDEN: RVisibility = 0x0261;
/// Not drawn and takes no space.
pub const R_COLLAPSED: RVisibility = 0x0262;

/// How a widget arrives. A transition animates what the widget and its
/// children draw; the layout is not affected, the widget is in place from the
/// first frame for its neighbours and for the mouse.
pub const RTransition = c_int;
pub const R_TRANSITION_NONE: RTransition = 0x0300;
/// Becomes opaque.
pub const R_TRANSITION_FADE: RTransition = 0x0301;
/// Grows from a smaller size and bounces a little past its own.
pub const R_TRANSITION_POP: RTransition = 0x0302;
/// Shrinks from a larger size.
pub const R_TRANSITION_ZOOM: RTransition = 0x0303;
/// Flies in from below / above / the right / the left, and settles with a bounce.
pub const R_TRANSITION_FLY_UP: RTransition = 0x0304;
pub const R_TRANSITION_FLY_DOWN: RTransition = 0x0305;
pub const R_TRANSITION_FLY_LEFT: RTransition = 0x0306;
pub const R_TRANSITION_FLY_RIGHT: RTransition = 0x0307;
/// Falls from above, squashes on landing and wobbles.
pub const R_TRANSITION_DROP: RTransition = 0x0308;
/// Short slide from the right / from the left, without bounce: pages that replace one another.
pub const R_TRANSITION_SLIDE_LEFT: RTransition = 0x0309;
pub const R_TRANSITION_SLIDE_RIGHT: RTransition = 0x030A;

pub const ROrientation = c_int;
pub const R_HORIZONTAL: ROrientation = 0x0270;
pub const R_VERTICAL: ROrientation = 0x0271;

/// The looks of a R_WIDGET_BACKGROUND_BLUR. The first three are drawn by
/// Raven from what the window shows behind the widget; the last one is the
/// blur of the OS, which sees what is behind the window itself.
pub const RBlurStyle = c_int;
/// What is behind, out of focus, and nothing else (a Gaussian blur).
pub const R_BLUR_PLAIN: RBlurStyle = 0x0440;
/// Frosted: blurred, its colors a little stronger, under a veil of the
/// panel color of the theme, a fine grain and a hairline. The default.
pub const R_BLUR_FROSTED: RBlurStyle = 0x0441;
/// Glass: a slab that bends what is behind at its rim and catches the
/// light, as the glass materials do (RMaterial); the radius says how
/// frosted it is.
pub const R_BLUR_GLASS: RBlurStyle = 0x0442;
/// Native: the widget opens the window there, and what shows is what the
/// OS puts behind the window (Rwindow_set_backdrop: the blurred desktop,
/// acrylic, mica), under a light veil. It needs a window created with
/// R_WINDOW_TRANSPARENT that the OS could make see-through; anywhere
/// else it is drawn as R_BLUR_FROSTED. The radius is the one of the OS.
pub const R_BLUR_NATIVE: RBlurStyle = 0x0443;

pub const RDirection = c_int;
/// A widget: the direction of its parent (the default).
pub const R_DIRECTION_INHERIT: RDirection = 0;
pub const R_DIRECTION_LTR: RDirection = 0x0720;
pub const R_DIRECTION_RTL: RDirection = 0x0721;
/// The windows: the direction of the language.
pub const R_DIRECTION_AUTO: RDirection = 0x0722;

pub const RTextAlign = c_int;
pub const R_TEXT_ALIGN_LEFT: RTextAlign = 0x0280;
pub const R_TEXT_ALIGN_CENTER: RTextAlign = 0x0281;
pub const R_TEXT_ALIGN_RIGHT: RTextAlign = 0x0282;

pub const RToastKind = c_int;
/// A neutral message (the accent of the theme).
pub const R_TOAST_INFO: RToastKind = 0x04E0;
pub const R_TOAST_SUCCESS: RToastKind = 0x04E1;
pub const R_TOAST_WARNING: RToastKind = 0x04E2;
pub const R_TOAST_ERROR: RToastKind = 0x04E3;

/// What a Toast does with a message that comes while another one is shown.
pub const RToastQueue = c_int;
/// The new message takes the place of the one shown (the default).
pub const R_TOAST_REPLACE: RToastQueue = 0x0500;
/// The messages are shown one after the other, each for its own time.
pub const R_TOAST_SEQUENCE: RToastQueue = 0x0501;
/// Up to Rtoast_set_max_visible messages are shown at once, one above the other; the others wait.
pub const R_TOAST_STACK: RToastQueue = 0x0502;

pub const RButtonStyle = c_int;
/// Filled with R_COLOR_CONTROL.
pub const R_BUTTON_DEFAULT: RButtonStyle = 0x0290;
/// Filled with R_COLOR_ACCENT.
pub const R_BUTTON_PRIMARY: RButtonStyle = 0x0291;
/// No background until hovered (toolbars).
pub const R_BUTTON_FLAT: RButtonStyle = 0x0292;

pub const RCheckboxStyle = c_int;
pub const R_CHECKBOX_CHECK: RCheckboxStyle = 0x02A0;
/// Round mark. Checking one unchecks the other radio boxes of the same parent.
pub const R_CHECKBOX_RADIO: RCheckboxStyle = 0x02A1;
/// On / off switch.
pub const R_CHECKBOX_SWITCH: RCheckboxStyle = 0x02A2;

pub const RStretch = c_int;
/// Stretches the image to the widget, ignoring its aspect ratio.
pub const R_STRETCH_FILL: RStretch = 0x02B0;
/// Largest size that fits entirely, keeping the aspect ratio.
pub const R_STRETCH_FIT: RStretch = 0x02B1;
/// Smallest size that covers the widget, keeping the aspect ratio (cropped).
pub const R_STRETCH_COVER: RStretch = 0x02B2;
/// Original size, centered.
pub const R_STRETCH_NONE: RStretch = 0x02B3;

/// The axes of a Plot.
pub const RPlotAxis = c_int;
/// The horizontal axis under the data.
pub const R_PLOT_X: RPlotAxis = 0x0520;
/// The vertical axis on the left.
pub const R_PLOT_Y: RPlotAxis = 0x0521;
/// A second horizontal axis, over the data: shown when a series or a drag line uses it.
pub const R_PLOT_X2: RPlotAxis = 0x0522;
/// A second vertical axis, on the right: shown when a series or a drag line uses it.
pub const R_PLOT_Y2: RPlotAxis = 0x0523;

/// How a PdfView sizes its pages.
pub const RPdfFit = c_int;
/// The widest page fills the width of the view (default).
pub const R_PDF_FIT_WIDTH: RPdfFit = 0x05C0;
/// The largest page fits whole in the view.
pub const R_PDF_FIT_PAGE: RPdfFit = 0x05C1;
/// The zoom of Rpdf_view_set_zoom; zooming with the wheel or the keys switches to it.
pub const R_PDF_FIT_NONE: RPdfFit = 0x05C2;

/// What a PdfView holds.
pub const RPdfStatus = c_int;
/// No document.
pub const R_PDF_EMPTY: RPdfStatus = 0x05D0;
/// A document is shown.
pub const R_PDF_LOADED: RPdfStatus = 0x05D1;
/// The document needs a password, or the one given is wrong: load it again with one.
pub const R_PDF_NEEDS_PASSWORD: RPdfStatus = 0x05D2;
/// The file could not be read, or is not a PDF document.
pub const R_PDF_ERROR: RPdfStatus = 0x05D3;
/// The PDFium library was not found (see Rpdf_is_available).
pub const R_PDF_UNAVAILABLE: RPdfStatus = 0x05D4;

/// The fonts of a PDF document (Rpdf_document_set_font): those of Raven, then the ones added (2, 3...).
pub const RPdfFont = c_int;
/// Roboto, the font of the interface of Raven.
pub const R_PDF_FONT_SANS: RPdfFont = 0;
/// Roboto Mono.
pub const R_PDF_FONT_MONO: RPdfFont = 1;

/// How a shape of a PDF document is painted: a bitmask.
pub const RPdfPaint = c_int;
/// Filled with the fill color.
pub const R_PDF_FILL: RPdfPaint = 1;
/// Outlined with the stroke color and the line width.
pub const R_PDF_STROKE: RPdfPaint = 2;

/// A bitmask of styles of the text of a PDF document.
pub const RPdfTextStyle = c_int;
pub const R_PDF_TEXT_BOLD: RPdfTextStyle = 1;
pub const R_PDF_TEXT_ITALIC: RPdfTextStyle = 2;
pub const R_PDF_TEXT_UNDERLINE: RPdfTextStyle = 4;

pub const RPdfPrintFlags = c_int;
/// No dialog: printed at once on the printer named, else the default one.
pub const R_PDF_PRINT_NO_DIALOG: RPdfPrintFlags = 1;

/// Where a tile of a MapView stands (Rmap_view_get_tile_state).
pub const RMapTileState = c_int;
/// Not in the view's cache: never asked for, no longer wanted, or evicted.
pub const R_MAP_TILE_NONE: RMapTileState = 0x0600;
/// Asked for (the tile callback was called, or the file is being read): waiting for its pixels.
pub const R_MAP_TILE_PENDING: RMapTileState = 0x0601;
/// Its pixels are in the cache.
pub const R_MAP_TILE_LOADED: RMapTileState = 0x0602;
/// The application said it has none (Rmap_view_set_tile_failed), or its file could not be read.
pub const R_MAP_TILE_FAILED: RMapTileState = 0x0603;

/// How an axis of a Plot spreads its values.
pub const RPlotScale = c_int;
pub const R_PLOT_SCALE_LINEAR: RPlotScale = 0x0530;
/// Powers of ten at even distances; only values above zero are shown.
pub const R_PLOT_SCALE_LOG: RPlotScale = 0x0531;
/// Symmetric logarithm: linear between -t and t (Rplot_set_axis_linear_threshold,
/// 1 by default), logarithmic beyond on both sides: shows zero and the
/// negative values a logarithm cannot.
pub const R_PLOT_SCALE_SYMLOG: RPlotScale = 0x0532;

/// How the line of a series of a Plot is drawn.
pub const RPlotLine = c_int;
pub const R_PLOT_LINE_SOLID: RPlotLine = 0x0540;
pub const R_PLOT_LINE_DASHED: RPlotLine = 0x0541;
pub const R_PLOT_LINE_DOTTED: RPlotLine = 0x0542;
pub const R_PLOT_LINE_DASH_DOT: RPlotLine = 0x0543;
/// No line: only the markers (a scatter plot).
pub const R_PLOT_LINE_NONE: RPlotLine = 0x0544;

/// The mark drawn on each point of a series of a Plot.
pub const RPlotMarker = c_int;
pub const R_PLOT_MARKER_NONE: RPlotMarker = 0x0550;
pub const R_PLOT_MARKER_CIRCLE: RPlotMarker = 0x0551;
pub const R_PLOT_MARKER_SQUARE: RPlotMarker = 0x0552;
pub const R_PLOT_MARKER_DIAMOND: RPlotMarker = 0x0553;
pub const R_PLOT_MARKER_TRIANGLE_UP: RPlotMarker = 0x0554;
pub const R_PLOT_MARKER_TRIANGLE_DOWN: RPlotMarker = 0x0555;
pub const R_PLOT_MARKER_CROSS: RPlotMarker = 0x0556;
pub const R_PLOT_MARKER_PLUS: RPlotMarker = 0x0557;
pub const R_PLOT_MARKER_ASTERISK: RPlotMarker = 0x0558;

/// Where the legend of a Plot is.
pub const RPlotLegend = c_int;
pub const R_PLOT_LEGEND_HIDDEN: RPlotLegend = 0x0560;
pub const R_PLOT_LEGEND_TOP_LEFT: RPlotLegend = 0x0561;
pub const R_PLOT_LEGEND_TOP: RPlotLegend = 0x0562;
pub const R_PLOT_LEGEND_TOP_RIGHT: RPlotLegend = 0x0563;
pub const R_PLOT_LEGEND_RIGHT: RPlotLegend = 0x0564;
pub const R_PLOT_LEGEND_BOTTOM_RIGHT: RPlotLegend = 0x0565;
pub const R_PLOT_LEGEND_BOTTOM: RPlotLegend = 0x0566;
pub const R_PLOT_LEGEND_BOTTOM_LEFT: RPlotLegend = 0x0567;
pub const R_PLOT_LEGEND_LEFT: RPlotLegend = 0x0568;
/// To the right of the data, outside it.
pub const R_PLOT_LEGEND_OUTSIDE: RPlotLegend = 0x0569;

/// What a Chart draws.
pub const RChartKind = c_int;
/// Slices of a whole, as parts of a disc (the default).
pub const R_CHART_PIE: RChartKind = 0x0590;
/// Slices of a whole, as parts of a ring; its middle shows the total, or the slice under the pointer.
pub const R_CHART_DONUT: RChartKind = 0x0591;
/// One value within a range, on an arc; bands color parts of the range.
pub const R_CHART_GAUGE: RChartKind = 0x0592;
/// A grid of values, each cell colored from the low color to the high one.
pub const R_CHART_HEATMAP: RChartKind = 0x0593;
/// A small line of values without axes, to sit in a tile or a cell of a table.
pub const R_CHART_SPARKLINE: RChartKind = 0x0594;

/// What happens in a SystemWebView (Rsystem_web_view_set_event_callback).
pub const RSystemWebViewEvent = c_int;
/// The view shows another address (Rsystem_web_view_get_url).
pub const R_SYSTEM_WEB_VIEW_NAVIGATED: RSystemWebViewEvent = 0x0B90;
/// The title of the page changed (Rsystem_web_view_get_title).
pub const R_SYSTEM_WEB_VIEW_TITLE: RSystemWebViewEvent = 0x0B91;
/// A page starts loading.
pub const R_SYSTEM_WEB_VIEW_LOADING: RSystemWebViewEvent = 0x0B92;
/// The page and what it refers to are loaded.
pub const R_SYSTEM_WEB_VIEW_LOADED: RSystemWebViewEvent = 0x0B93;
/// The page could not be loaded, or the engine showing it stopped (Rsystem_web_view_get_error).
pub const R_SYSTEM_WEB_VIEW_FAILED: RSystemWebViewEvent = 0x0B94;

/// Where a media player is (Rmedia_player_get_state).
pub const RMediaState = c_int;
/// Nothing is loaded.
pub const R_MEDIA_EMPTY: RMediaState = 0x0CD0;
/// A file or an address is being opened: its duration and its size are not known yet.
pub const R_MEDIA_LOADING: RMediaState = 0x0CD1;
/// Loaded and still: paused, stopped, or loaded without being played.
pub const R_MEDIA_PAUSED: RMediaState = 0x0CD2;
pub const R_MEDIA_PLAYING: RMediaState = 0x0CD3;
/// It played to its end (without Loop); Rmedia_player_play starts it again.
pub const R_MEDIA_ENDED: RMediaState = 0x0CD4;
/// It cannot be played (Rmedia_player_get_error).
pub const R_MEDIA_ERROR: RMediaState = 0x0CD5;

/// What a media player tells (Rmedia_player_set_event_callback).
pub const RMediaEvent = c_int;
/// The state changed (Rmedia_player_get_state).
pub const R_MEDIA_EVENT_STATE: RMediaEvent = 0x0CD8;
/// It is opened: its duration, the size of its picture and its tracks are known.
pub const R_MEDIA_EVENT_LOADED: RMediaEvent = 0x0CD9;
/// The position moved: about four times a second while it plays, and after a seek.
pub const R_MEDIA_EVENT_TIME: RMediaEvent = 0x0CDA;
/// It played to its end. With Loop it starts again instead, and this is not sent.
pub const R_MEDIA_EVENT_ENDED: RMediaEvent = 0x0CDB;
/// It cannot be played: a missing file, a format the system does not read... (Rmedia_player_get_error).
pub const R_MEDIA_EVENT_ERROR: RMediaEvent = 0x0CDC;

/// What happened to the playback of a LottieView (RLottieCallback).
pub const RLottieEvent = c_int;
/// It played to the end of its segment (to its start, played backwards) and stopped there.
pub const R_LOTTIE_COMPLETE: RLottieEvent = 0x0E80;
/// It reached the end of its segment and starts it again (Loop).
pub const R_LOTTIE_LOOP: RLottieEvent = 0x0E81;

/// How the rows of a Table are selected (Rtable_set_selection_mode).
pub const RTableSelectionMode = c_int;
/// One row at a time (the default).
pub const R_TABLE_SELECTION_SINGLE: RTableSelectionMode = 0x0BC0;
/// Any number of rows: Ctrl/Cmd+click, Shift+click, Shift+arrows, Space, Ctrl/Cmd+A.
pub const R_TABLE_SELECTION_MULTIPLE: RTableSelectionMode = 0x0BC1;
/// The user selects nothing (the rows are only shown; cells may still be edited and checked).
pub const R_TABLE_SELECTION_NONE: RTableSelectionMode = 0x0BC2;

/// What the cells of a column show (Rtable_set_column_kind).
pub const RTableColumnKind = c_int;
/// Their text (the default).
pub const R_TABLE_COLUMN_TEXT: RTableColumnKind = 0x0BD0;
/// A check box, checked when the text is "1", "true" or "yes". The user
/// toggles it with a click or Space unless the column is made not
/// editable; the cell edited callback is then called with "1" or "0".
pub const R_TABLE_COLUMN_CHECK: RTableColumnKind = 0x0BD1;
/// A progress bar, from a number 0..1 or a percentage ("45%"); an empty cell shows nothing.
pub const R_TABLE_COLUMN_PROGRESS: RTableColumnKind = 0x0BD2;

/// What a DatePicker chooses (SelectionMode="Single|Range" in XML).
pub const RDateSelectionMode = c_int;
/// One date (the default): Rdate_picker_get_date.
pub const R_DATE_SELECTION_SINGLE: RDateSelectionMode = 0x0D00;
/// A first and a last day: Rdate_picker_get_selection.
pub const R_DATE_SELECTION_RANGE: RDateSelectionMode = 0x0D01;

/// Shorthands of Rtext_editor_set_language for two languages.
pub const RSyntax = c_int;
pub const R_SYNTAX_NONE: RSyntax = 0x0340;
pub const R_SYNTAX_XML: RSyntax = 0x0341;
pub const R_SYNTAX_C: RSyntax = 0x0342;

pub const RLanguageFlags = c_int;
/// Tags and attributes instead of code: XML, HTML. The words and the comments of the description are not used.
pub const R_LANGUAGE_MARKUP: RLanguageFlags = 1;
/// Selectors, properties and values: CSS.
pub const R_LANGUAGE_STYLE_SHEET: RLanguageFlags = 2;
/// A block comment may hold another one (Rust).
pub const R_LANGUAGE_NESTED_COMMENTS: RLanguageFlags = 4;
/// Between single quotes there is one character; any other single quote is not a text (C, Java, Rust).
pub const R_LANGUAGE_CHAR_LITERALS: RLanguageFlags = 8;
/// A line that ends with ':' indents the next one (Python).
pub const R_LANGUAGE_INDENT_ON_COLON: RLanguageFlags = 0x0010;
/// The words of the language are recognized whatever their case.
pub const R_LANGUAGE_IGNORE_CASE: RLanguageFlags = 0x0020;
/// Markup that holds JavaScript in script elements and CSS in style elements (HTML).
pub const R_LANGUAGE_EMBEDS: RLanguageFlags = 0x0040;
/// Formatted text written in Markdown: titles, strong and emphasized
/// text, code, links, lists. The editor shows the text as it is written,
/// marks included, with strong text in bold, emphasized text in italic
/// and titles in bold: what will be formatted is seen while typing.
pub const R_LANGUAGE_FORMATTED_TEXT: RLanguageFlags = 0x0080;

/// What a part of the text is, for the language of the editor (Rtext_editor_get_token).
pub const RToken = c_int;
pub const R_TOKEN_TEXT: RToken = 0x03A0;
pub const R_TOKEN_COMMENT: RToken = 0x03A1;
pub const R_TOKEN_STRING: RToken = 0x03A2;
pub const R_TOKEN_NUMBER: RToken = 0x03A3;
pub const R_TOKEN_KEYWORD: RToken = 0x03A4;
/// A type, or a name that is always there.
pub const R_TOKEN_TYPE: RToken = 0x03A5;
/// A name followed by an opening parenthesis.
pub const R_TOKEN_FUNCTION: RToken = 0x03A6;
/// The name of an element, in markup and in the selectors of a style sheet.
pub const R_TOKEN_TAG: RToken = 0x03A7;
/// The name of an attribute (markup), of a class or of a property (style sheets), of a key (JSON).
pub const R_TOKEN_ATTRIBUTE: RToken = 0x03A8;
pub const R_TOKEN_PUNCTUATION: RToken = 0x03A9;
/// A line for the preprocessor, an annotation, a declaration of a document.
pub const R_TOKEN_DIRECTIVE: RToken = 0x03AA;
/// Formatted text (the Markdown language): a title, strong text, emphasized text, a link.
pub const R_TOKEN_HEADING: RToken = 0x03AB;
pub const R_TOKEN_STRONG: RToken = 0x03AC;
pub const R_TOKEN_EMPHASIS: RToken = 0x03AD;
pub const R_TOKEN_LINK: RToken = 0x03AE;

/// Options of a search (Rtext_editor_set_search), a bitmask.
pub const RSearchFlags = c_int;
/// Upper and lower case differ. Without it the case is ignored, for the
/// letters of ASCII, Latin-1, the Latin letters of Unicode, Greek,
/// Cyrillic and Armenian.
pub const R_SEARCH_MATCH_CASE: RSearchFlags = 1;
/// A match is a whole word: "for" does not find the start of "format".
pub const R_SEARCH_WHOLE_WORD: RSearchFlags = 2;
/// The query is a regular expression: . [a-z] [^a-z] \d \w \s \b ^ $
/// (...) (?:...) a|b * + ? {n,m}, and lazy with a ? after. No back
/// reference inside the expression and no look-around: in exchange, the
/// time of a search only grows with the text, whatever the expression.
/// A match is never empty. In the replacement, $1 to $9 are the groups,
/// $0 the whole match, $$ a dollar, \n a line break, \t a tab.
pub const R_SEARCH_REGEX: RSearchFlags = 4;

/// What a marker says about the text it underlines.
pub const RMarkerKind = c_int;
pub const R_MARKER_ERROR: RMarkerKind = 0x0350;
pub const R_MARKER_WARNING: RMarkerKind = 0x0351;
pub const R_MARKER_INFO: RMarkerKind = 0x0352;

/// Looks of text: a bitmask.
pub const RRichTextStyle = c_int;
pub const R_RICH_TEXT_BOLD: RRichTextStyle = 1;
pub const R_RICH_TEXT_ITALIC: RRichTextStyle = 2;
pub const R_RICH_TEXT_UNDERLINE: RRichTextStyle = 4;
pub const R_RICH_TEXT_STRIKETHROUGH: RRichTextStyle = 8;
/// Inline code: a monospace font on a tile.
pub const R_RICH_TEXT_CODE: RRichTextStyle = 0x0010;
/// Only in what Rrich_text_editor_get_style returns: the text is a link (Rrich_text_editor_set_link sets it).
pub const R_RICH_TEXT_LINK: RRichTextStyle = 0x0020;

/// Kinds of paragraphs.
pub const RRichTextBlock = c_int;
pub const R_RICH_TEXT_PARAGRAPH: RRichTextBlock = 0x0CC0;
pub const R_RICH_TEXT_HEADING_1: RRichTextBlock = 0x0CC1;
pub const R_RICH_TEXT_HEADING_2: RRichTextBlock = 0x0CC2;
pub const R_RICH_TEXT_HEADING_3: RRichTextBlock = 0x0CC3;
/// An item of a bulleted list.
pub const R_RICH_TEXT_BULLET_LIST: RRichTextBlock = 0x0CC4;
/// An item of a numbered list: numbered 1, 2, 3... in its list and its level.
pub const R_RICH_TEXT_NUMBERED_LIST: RRichTextBlock = 0x0CC5;
pub const R_RICH_TEXT_QUOTE: RRichTextBlock = 0x0CC6;
/// A line of a block of code: monospace, kept as typed, no looks.
pub const R_RICH_TEXT_CODE_BLOCK: RRichTextBlock = 0x0CC7;

/// Buttons of a header bar.
pub const RHeaderButtons = c_int;
pub const R_HEADER_NO_BUTTONS: RHeaderButtons = 0;
pub const R_HEADER_CLOSE: RHeaderButtons = 1;
pub const R_HEADER_MINIMIZE: RHeaderButtons = 2;
pub const R_HEADER_MAXIMIZE: RHeaderButtons = 4;
pub const R_HEADER_ALL_BUTTONS: RHeaderButtons = 7;

/// A progress bar on the icon of the application (Rwindow_set_taskbar_progress).
pub const RTaskbarProgress = c_int;
pub const R_TASKBAR_PROGRESS_NONE: RTaskbarProgress = 0x07A0;
pub const R_TASKBAR_PROGRESS_NORMAL: RTaskbarProgress = 0x07A1;
/// Shown as paused (yellow on Windows).
pub const R_TASKBAR_PROGRESS_PAUSED: RTaskbarProgress = 0x07A2;
/// Shown as failed (red on Windows).
pub const R_TASKBAR_PROGRESS_ERROR: RTaskbarProgress = 0x07A3;
/// Something goes on, without knowing how far it is.
pub const R_TASKBAR_PROGRESS_INDETERMINATE: RTaskbarProgress = 0x07A4;

/// Where a panel goes in a dock area, relative to another panel or to the whole area.
pub const RDockSide = c_int;
pub const R_DOCK_LEFT: RDockSide = 0x0360;
pub const R_DOCK_RIGHT: RDockSide = 0x0361;
pub const R_DOCK_TOP: RDockSide = 0x0362;
pub const R_DOCK_BOTTOM: RDockSide = 0x0363;
/// Behind the same tabs as the other panel.
pub const R_DOCK_TAB: RDockSide = 0x0364;

pub const RDockFloatMode = c_int;
pub const R_DOCK_FLOAT_WINDOW: RDockFloatMode = 0;
pub const R_DOCK_FLOAT_IN_WINDOW: RDockFloatMode = 1;

pub const RVisualPreset = c_int;
/// The look of the theme of the window: its platform, dark or light.
pub const R_PRESET_AUTO: RVisualPreset = 0x0510;
/// Cards with soft shadows, few lines (follows dark or light).
pub const R_PRESET_MODERN: RVisualPreset = 0x0511;
/// Headers in gradients, a grid of lines, thick links that glow; pins of the type "exec" are arrows.
pub const R_PRESET_BLUEPRINT: RVisualPreset = 0x0512;
/// Compact nodes, flat headers in muted colors, thin links.
pub const R_PRESET_BLENDER: RVisualPreset = 0x0513;
/// Almost black, outlines and links of light.
pub const R_PRESET_NEON: RVisualPreset = 0x0514;

/// What an item of a timeline is.
pub const RTimelineItem = c_int;
pub const R_TIMELINE_NONE: RTimelineItem = 0x0460;
pub const R_TIMELINE_CLIP: RTimelineItem = 0x0461;
pub const R_TIMELINE_KEY: RTimelineItem = 0x0462;
pub const R_TIMELINE_MARKER: RTimelineItem = 0x0463;

pub const RBlockShape = c_int;
/// A step: snaps under another one, others snap under it.
pub const R_BLOCK_STATEMENT: RBlockShape = 0x0700;
/// Starts a script ("when the game starts"): nothing goes above it.
pub const R_BLOCK_HAT: RBlockShape = 0x0701;
/// Ends a script ("stop"): nothing goes under it.
pub const R_BLOCK_CAP: RBlockShape = 0x0702;
/// Wraps stacks in its mouths ("repeat", "if ... else").
pub const R_BLOCK_C: RBlockShape = 0x0703;
/// A rounded value that goes into a slot.
pub const R_BLOCK_REPORTER: RBlockShape = 0x0704;
/// A hexagonal condition that goes into a %b slot (or a %r one).
pub const R_BLOCK_BOOLEAN: RBlockShape = 0x0705;

pub const RBlockPlace = c_int;
pub const R_BLOCK_NEXT: RBlockPlace = 0x0710;
pub const R_BLOCK_BODY: RBlockPlace = 0x0711;
pub const R_BLOCK_INPUT: RBlockPlace = 0x0712;

pub const RDiffViewMode = c_int;
/// One column: the removed lines, then the added lines, between the lines kept.
pub const R_DIFF_VIEW_UNIFIED: RDiffViewMode = 0x0C50;
/// Two columns: the left text and the right text side by side, aligned.
pub const R_DIFF_VIEW_SPLIT: RDiffViewMode = 0x0C51;

pub const RDiffSide = c_int;
/// The text before (the old one, "a/", the lines removed).
pub const R_DIFF_LEFT: RDiffSide = 0x0C54;
/// The text after (the new one, "b/", the lines added).
pub const R_DIFF_RIGHT: RDiffSide = 0x0C55;

pub const RDiffRowKind = c_int;
/// A line that is on both sides.
pub const R_DIFF_ROW_SAME: RDiffRowKind = 0x0C58;
/// A line of the left text only.
pub const R_DIFF_ROW_REMOVED: RDiffRowKind = 0x0C59;
/// A line of the right text only.
pub const R_DIFF_ROW_ADDED: RDiffRowKind = 0x0C5A;
/// Split mode: a removed line facing the added line that replaces it.
pub const R_DIFF_ROW_CHANGED: RDiffRowKind = 0x0C5B;
/// Unchanged lines folded away ("12 unchanged lines"); Rdiff_view_expand shows them.
pub const R_DIFF_ROW_FOLD: RDiffRowKind = 0x0C5C;
/// A patch: the header of a hunk ("@@ -12,7 +12,8 @@ main").
pub const R_DIFF_ROW_HUNK: RDiffRowKind = 0x0C5D;
/// A patch: the names of a file.
pub const R_DIFF_ROW_FILE: RDiffRowKind = 0x0C5E;
/// A note attached to the line above it (Rdiff_view_add_annotation).
pub const R_DIFF_ROW_NOTE: RDiffRowKind = 0x0C5F;

/// How lines are compared (Rdiff_view_set_flags, Rdiff_unified).
pub const RDiffFlags = c_int;
/// Spaces and tabs at the end of a line (and a carriage return) do not count.
pub const R_DIFF_IGNORE_TRAILING_SPACE: RDiffFlags = 1;
/// No space or tab counts, wherever it is.
pub const R_DIFF_IGNORE_SPACE: RDiffFlags = 2;
/// Upper and lower case letters are the same (A to Z).
pub const R_DIFF_IGNORE_CASE: RDiffFlags = 4;

pub const RMermaidKind = c_int;
/// No diagram: the text is empty, or could not be read (Rmermaid_view_get_error).
pub const R_MERMAID_NONE: RMermaidKind = 0x0CF0;
pub const R_MERMAID_FLOWCHART: RMermaidKind = 0x0CF1;
pub const R_MERMAID_SEQUENCE: RMermaidKind = 0x0CF2;
pub const R_MERMAID_STATE: RMermaidKind = 0x0CF3;
pub const R_MERMAID_PIE: RMermaidKind = 0x0CF4;
pub const R_MERMAID_CLASS: RMermaidKind = 0x0CF5;
pub const R_MERMAID_ER: RMermaidKind = 0x0CF6;
pub const R_MERMAID_GANTT: RMermaidKind = 0x0CF7;
pub const R_MERMAID_XYCHART: RMermaidKind = 0x0E90;
pub const R_MERMAID_TIMELINE: RMermaidKind = 0x0E91;
pub const R_MERMAID_GITGRAPH: RMermaidKind = 0x0E92;
pub const R_MERMAID_MINDMAP: RMermaidKind = 0x0E93;

pub const RMermaidFit = c_int;
/// Scaled down to the width of the widget, never up (the default).
pub const R_MERMAID_FIT_WIDTH: RMermaidFit = 0x0CF8;
/// Its own size (times the zoom); put it in a ScrollBox to scroll.
pub const R_MERMAID_FIT_NONE: RMermaidFit = 0x0CF9;
/// Scaled up or down to fill the widget, its proportions kept.
pub const R_MERMAID_FIT_CONTAIN: RMermaidFit = 0x0CFA;

/// How much a notification of the system asks for attention (Rnotification_show).
pub const RNotificationUrgency = c_int;
/// No sound; may only go to the list of notifications.
pub const R_NOTIFICATION_LOW: RNotificationUrgency = 0x04F0;
pub const R_NOTIFICATION_NORMAL: RNotificationUrgency = 0x04F1;
/// Stays until the user dismisses it, where the system allows it.
pub const R_NOTIFICATION_CRITICAL: RNotificationUrgency = 0x04F2;

/// What happened to a notification (Rnotification_set_callback).
pub const RNotificationEvent = c_int;
/// The user clicked the notification itself (not one of its buttons).
pub const R_NOTIFICATION_ACTIVATED: RNotificationEvent = 0x0C20;
/// The user clicked one of its buttons: `action` is the id of that button.
pub const R_NOTIFICATION_ACTION_INVOKED: RNotificationEvent = 0x0C21;
/// It went away without being clicked: closed by the user, or its time ran out (where the system tells).
pub const R_NOTIFICATION_DISMISSED: RNotificationEvent = 0x0C22;

/// What the notifications of the system can do here (Rnotification_supports).
pub const RNotificationFeature = c_int;
/// Buttons (RNotificationDesc::actions).
pub const R_NOTIFICATION_FEATURE_ACTIONS: RNotificationFeature = 1;
/// A notification shown again with the same tag replaces the first one.
pub const R_NOTIFICATION_FEATURE_REPLACE: RNotificationFeature = 2;
/// Rnotification_close takes a notification away.
pub const R_NOTIFICATION_FEATURE_CLOSE: RNotificationFeature = 4;
/// An image beside the text (RNotificationDesc::icon).
pub const R_NOTIFICATION_FEATURE_ICON: RNotificationFeature = 8;
/// A click on the notification is reported (R_NOTIFICATION_ACTIVATED).
pub const R_NOTIFICATION_FEATURE_ACTIVATED: RNotificationFeature = 0x0010;
/// Its dismissal is reported (R_NOTIFICATION_DISMISSED).
pub const R_NOTIFICATION_FEATURE_DISMISSED: RNotificationFeature = 0x0020;

pub const RFileDialogFlags = c_int;
/// Several files can be chosen (Rfile_dialog_open): see Rfile_dialog_get_result.
pub const R_FILE_DIALOG_MULTIPLE: RFileDialogFlags = 1;
/// Never the dialog of the OS: the file browser of Raven, in a dialog of the parent window.
pub const R_FILE_DIALOG_RAVEN: RFileDialogFlags = 2;
pub const R_FILE_DIALOG_SHOW_HIDDEN: RFileDialogFlags = 4;

pub const RFileBrowserMode = c_int;
/// Choose an existing file.
pub const R_FILE_BROWSER_OPEN: RFileBrowserMode = 0x0380;
/// Choose where to save: a name is typed; an existing file must be confirmed.
pub const R_FILE_BROWSER_SAVE: RFileBrowserMode = 0x0381;
/// Choose a folder.
pub const R_FILE_BROWSER_FOLDER: RFileBrowserMode = 0x0382;

pub const RMessageButtons = c_int;
pub const R_MESSAGE_OK: RMessageButtons = 0x0390;
pub const R_MESSAGE_OK_CANCEL: RMessageButtons = 0x0391;
pub const R_MESSAGE_YES_NO: RMessageButtons = 0x0392;
pub const R_MESSAGE_YES_NO_CANCEL: RMessageButtons = 0x0393;

pub const RMessageResult = c_int;
/// Dismissed (Escape), or the Cancel button.
pub const R_MESSAGE_RESULT_CANCEL: RMessageResult = 0;
pub const R_MESSAGE_RESULT_OK: RMessageResult = 1;
pub const R_MESSAGE_RESULT_YES: RMessageResult = 2;
pub const R_MESSAGE_RESULT_NO: RMessageResult = 3;

/// What the application may be allowed to use (Rpermission_request).
pub const RPermission = c_int;
pub const R_PERMISSION_CAMERA: RPermission = 0x0C00;
/// Notifications of the system (Rnotification_show).
pub const R_PERMISSION_NOTIFICATIONS: RPermission = 0x0C01;
/// Reading the whole photo library. Rphoto_pick needs none: the system's picker gives only what the user chose.
pub const R_PERMISSION_PHOTOS: RPermission = 0x0C02;
pub const R_PERMISSION_MICROPHONE: RPermission = 0x0C03;
/// The location of the device while the application is in use.
pub const R_PERMISSION_LOCATION: RPermission = 0x0C04;

/// What the user answered, or would be asked (Rpermission_get_status).
pub const RPermissionStatus = c_int;
/// There is nothing to ask for here: the platform has no such permission,
/// or Raven cannot ask for it on this platform. Whether the service itself
/// exists is told by its own function (Rcamera_is_available,
/// Rnotification_is_supported).
pub const R_PERMISSION_UNSUPPORTED: RPermissionStatus = 0x0C10;
/// Not asked yet: Rpermission_request shows the question of the system.
pub const R_PERMISSION_NOT_ASKED: RPermissionStatus = 0x0C11;
/// Allowed (also where the system asks nothing: notifications on Windows and Linux).
pub const R_PERMISSION_GRANTED: RPermissionStatus = 0x0C12;
/// Allowed in part: some photos only (iOS, Android 14), quiet notifications (iOS provisional), the approximate location only.
pub const R_PERMISSION_LIMITED: RPermissionStatus = 0x0C13;
/// Refused, and the system may ask again (Android, after a first refusal).
pub const R_PERMISSION_DENIED: RPermissionStatus = 0x0C14;
/// Refused for good, or not the user's to give (parental controls, a
/// profile of the company): the system shows no question any more, only
/// its Settings can change it (Rpermission_open_settings).
pub const R_PERMISSION_BLOCKED: RPermissionStatus = 0x0C15;

/// How a request of a picker, the camera or a share sheet ended.
pub const RDeviceResult = c_int;
/// Done: the files were chosen, the photo taken, the file saved, the sheet shown.
pub const R_DEVICE_DONE: RDeviceResult = 0x0C20;
/// The user closed the screen of the system without choosing.
pub const R_DEVICE_CANCELLED: RDeviceResult = 0x0C21;
/// A permission it needs was refused (Rcamera_take_photo: the camera).
pub const R_DEVICE_DENIED: RDeviceResult = 0x0C22;
/// The platform does not have this service.
pub const R_DEVICE_UNSUPPORTED: RDeviceResult = 0x0C23;
/// Another screen of the system is still open: one at a time.
pub const R_DEVICE_BUSY: RDeviceResult = 0x0C24;
/// The system reported an error (also reported as an R_ERROR_PLATFORM warning).
pub const R_DEVICE_FAILED: RDeviceResult = 0x0C25;

/// A short vibration that answers a touch (Rhaptic_play).
pub const RHaptic = c_int;
/// Impacts: something touched, snapped, landed.
pub const R_HAPTIC_LIGHT: RHaptic = 0x0C30;
pub const R_HAPTIC_MEDIUM: RHaptic = 0x0C31;
pub const R_HAPTIC_HEAVY: RHaptic = 0x0C32;
/// The selection moved (a picker wheel, a switch, a segmented control).
pub const R_HAPTIC_SELECTION: RHaptic = 0x0C33;
/// The outcome of an action.
pub const R_HAPTIC_SUCCESS: RHaptic = 0x0C34;
pub const R_HAPTIC_WARNING: RHaptic = 0x0C35;
pub const R_HAPTIC_ERROR: RHaptic = 0x0C36;

/// Which request an answer given after a restart was for (Rdevice_set_restored_callback).
pub const RDeviceRequest = c_int;
/// Rfile_open_async.
pub const R_DEVICE_REQUEST_OPEN_FILES: RDeviceRequest = 0x0C50;
/// Rfile_save_async, Rfile_export_async.
pub const R_DEVICE_REQUEST_SAVE_FILE: RDeviceRequest = 0x0C51;
/// Rfile_select_folder_async.
pub const R_DEVICE_REQUEST_SELECT_FOLDER: RDeviceRequest = 0x0C52;
/// Rcamera_take_photo.
pub const R_DEVICE_REQUEST_TAKE_PHOTO: RDeviceRequest = 0x0C53;
/// Rphoto_pick.
pub const R_DEVICE_REQUEST_PICK_PHOTOS: RDeviceRequest = 0x0C54;

/// How a spring moves. Animations in Raven are springs, as on iOS: a value is
/// pulled toward its target and may run past it before settling, which is what
/// makes a control feel alive rather than mechanical.
pub const RMotion = c_int;
/// Fast, no bounce: hover, highlights.
pub const R_MOTION_SNAPPY: RMotion = 0x0320;
/// Slower, no bounce: scrolling, fades, sizes.
pub const R_MOTION_SMOOTH: RMotion = 0x0321;
/// Runs a little past the target and comes back: switches, popups, pressed buttons.
pub const R_MOTION_BOUNCY: RMotion = 0x0322;
/// Swings several times around the target: things that fly in or get dropped.
pub const R_MOTION_WOBBLY: RMotion = 0x0323;

/// The effects that come with Raven (Reffect_get).
pub const REffect = c_int;
/// Soft lights that drift slowly: color, color2; params: speed, scale, intensity, -. Animated.
pub const R_EFFECT_AURORA: REffect = 0x0B40;
/// A band of light that sweeps across (loading placeholders): color = base, color2 = light; params: speed, width, angle, -. Animated.
pub const R_EFFECT_SHIMMER: REffect = 0x0B41;
/// A glowing edge whose colors run around the shape: color, color2; params: speed, width, glow, -. Animated.
pub const R_EFFECT_NEON: REffect = 0x0B42;
/// Rings that ripple what is behind, like water (reads the backdrop): color = tint; params: speed, strength, density, center x (0..1). Animated.
pub const R_EFFECT_RIPPLE: REffect = 0x0B43;
/// Bands of color that flow into each other: color, color2; params: speed, scale, contrast, -. Animated.
pub const R_EFFECT_PLASMA: REffect = 0x0B44;
/// A gradient with the fine grain of film: color (top left) to color2 (bottom right); params: grain, angle, -, -. Animated grain.
pub const R_EFFECT_GRAIN: REffect = 0x0B45;
/// A soft light that follows a point: color = light, color2 = background; params: x, y (0..1), radius (0..1), -.
pub const R_EFFECT_SPOTLIGHT: REffect = 0x0B46;
/// Four colors blended across the surface, slowly moving: color, color2 and their mix; params: speed, -, -, -. Animated.
pub const R_EFFECT_MESH: REffect = 0x0B47;

/// Flags of Rshader_create.
pub const RShaderFlags = c_int;
/// The effect reads what is drawn behind it (raven_backdrop, raven_backdrop_blur).
pub const R_SHADER_BACKDROP: RShaderFlags = 1;
/// The effect changes with time: the window keeps drawing frames while it is shown.
pub const R_SHADER_ANIMATED: RShaderFlags = 2;

/// The kind of value an attribute takes.
pub const RXmlValueType = c_int;
pub const R_XML_TEXT: RXmlValueType = 0x03C0;
/// "true" or "false".
pub const R_XML_BOOL: RXmlValueType = 0x03C1;
pub const R_XML_NUMBER: RXmlValueType = 0x03C2;
/// One of the words of `choices`.
pub const R_XML_CHOICE: RXmlValueType = 0x03C3;
/// "#RGB", "#RRGGBB", "#RRGGBBAA", or a name: white, black, red, transparent...
pub const R_XML_COLOR: RXmlValueType = 0x03C4;
/// The name of an action (Raction_bind).
pub const R_XML_ACTION: RXmlValueType = 0x03C5;
/// The path of a file.
pub const R_XML_FILE: RXmlValueType = 0x03C6;
/// Several numbers separated by commas: "8,4", "0,0,1,1".
pub const R_XML_NUMBERS: RXmlValueType = 0x03C7;
/// Texts separated by '|': "One|Two|Three".
pub const R_XML_LIST: RXmlValueType = 0x03C8;

/// How the hours of a time are shown.
pub const RClock = c_int;
/// As the locale does (Rlocale_uses_12_hour_clock).
pub const R_CLOCK_AUTO: RClock = 0x0C30;
/// 1 to 12, with AM and PM.
pub const R_CLOCK_12_HOUR: RClock = 0x0C31;
/// 0 to 23.
pub const R_CLOCK_24_HOUR: RClock = 0x0C32;

pub const RColorFilter = c_int;
pub const R_COLOR_FILTER_NONE: RColorFilter = 0x0740;
/// Corrections: the colors that cannot be told apart are moved to colors that can.
pub const R_COLOR_FILTER_PROTANOPIA: RColorFilter = 0x0741;
pub const R_COLOR_FILTER_DEUTERANOPIA: RColorFilter = 0x0742;
pub const R_COLOR_FILTER_TRITANOPIA: RColorFilter = 0x0743;
pub const R_COLOR_FILTER_GRAYSCALE: RColorFilter = 0x0744;
pub const R_COLOR_FILTER_INVERT: RColorFilter = 0x0745;
/// Simulations, to see an interface as the color blind see it.
pub const R_COLOR_FILTER_SIMULATE_PROTANOPIA: RColorFilter = 0x0746;
pub const R_COLOR_FILTER_SIMULATE_DEUTERANOPIA: RColorFilter = 0x0747;
pub const R_COLOR_FILTER_SIMULATE_TRITANOPIA: RColorFilter = 0x0748;
pub const R_COLOR_FILTER_SIMULATE_ACHROMATOPSIA: RColorFilter = 0x0749;

pub const RAccessibleRole = c_int;
/// The role of the type of the widget (the default).
pub const R_ROLE_AUTO: RAccessibleRole = 0;
/// Not exposed: its children are seen as the children of its parent.
pub const R_ROLE_NONE: RAccessibleRole = 0x0760;
pub const R_ROLE_WINDOW: RAccessibleRole = 0x0761;
pub const R_ROLE_GROUP: RAccessibleRole = 0x0762;
pub const R_ROLE_TEXT: RAccessibleRole = 0x0763;
pub const R_ROLE_HEADING: RAccessibleRole = 0x0764;
pub const R_ROLE_LINK: RAccessibleRole = 0x0765;
pub const R_ROLE_BUTTON: RAccessibleRole = 0x0766;
pub const R_ROLE_TOGGLE_BUTTON: RAccessibleRole = 0x0767;
pub const R_ROLE_CHECKBOX: RAccessibleRole = 0x0768;
pub const R_ROLE_RADIO_BUTTON: RAccessibleRole = 0x0769;
pub const R_ROLE_SLIDER: RAccessibleRole = 0x076A;
pub const R_ROLE_PROGRESS_BAR: RAccessibleRole = 0x076B;
pub const R_ROLE_SPIN_BUTTON: RAccessibleRole = 0x076C;
pub const R_ROLE_TEXT_FIELD: RAccessibleRole = 0x076D;
pub const R_ROLE_DOCUMENT: RAccessibleRole = 0x076E;
pub const R_ROLE_COMBO_BOX: RAccessibleRole = 0x076F;
pub const R_ROLE_LIST: RAccessibleRole = 0x0770;
pub const R_ROLE_LIST_ITEM: RAccessibleRole = 0x0771;
pub const R_ROLE_TREE: RAccessibleRole = 0x0772;
pub const R_ROLE_TREE_ITEM: RAccessibleRole = 0x0773;
pub const R_ROLE_TABLE: RAccessibleRole = 0x0774;
pub const R_ROLE_MENU_BAR: RAccessibleRole = 0x0775;
pub const R_ROLE_MENU: RAccessibleRole = 0x0776;
pub const R_ROLE_MENU_ITEM: RAccessibleRole = 0x0777;
pub const R_ROLE_TAB_LIST: RAccessibleRole = 0x0778;
pub const R_ROLE_TAB: RAccessibleRole = 0x0779;
pub const R_ROLE_TAB_PANEL: RAccessibleRole = 0x077A;
pub const R_ROLE_TOOLBAR: RAccessibleRole = 0x077B;
pub const R_ROLE_STATUS_BAR: RAccessibleRole = 0x077C;
pub const R_ROLE_DIALOG: RAccessibleRole = 0x077D;
pub const R_ROLE_ALERT: RAccessibleRole = 0x077E;
pub const R_ROLE_IMAGE: RAccessibleRole = 0x077F;
pub const R_ROLE_CANVAS: RAccessibleRole = 0x0780;
pub const R_ROLE_SEPARATOR: RAccessibleRole = 0x0781;
pub const R_ROLE_SCROLL_BAR: RAccessibleRole = 0x0782;
pub const R_ROLE_PANE: RAccessibleRole = 0x0783;

/// What a request of a service of the device asks the application for (RHostServiceRequest).
pub const RHostService = c_int;
/// Files to read (Rfile_open_async): `filters`, `flags` (R_FILE_DIALOG_MULTIPLE).
pub const R_HOST_SERVICE_OPEN_FILES: RHostService = 0x0C40;
/// Save `data` / `size`, or the file `path` when data is NULL, as `file_name` (Rfile_save_async, Rfile_export_async).
pub const R_HOST_SERVICE_SAVE_FILE: RHostService = 0x0C41;
/// A folder (Rfile_select_folder_async).
pub const R_HOST_SERVICE_SELECT_FOLDER: RHostService = 0x0C42;
/// A photo from the camera (Rcamera_take_photo); camera permission already asked.
pub const R_HOST_SERVICE_TAKE_PHOTO: RHostService = 0x0C43;
/// Up to `max_count` photos (0: no limit) from the library (Rphoto_pick).
pub const R_HOST_SERVICE_PICK_PHOTOS: RHostService = 0x0C44;
/// The share sheet: `text` and / or the file `path` (`mime_type`), pointing at `anchor_*` (Rshare_show).
pub const R_HOST_SERVICE_SHARE: RHostService = 0x0C45;

pub const RGoldenStatus = c_int;
/// The capture matches the golden.
pub const R_GOLDEN_MATCH: RGoldenStatus = 0x0BA0;
/// RAVEN_UPDATE_GOLDENS=1: the capture was written as the golden.
pub const R_GOLDEN_UPDATED: RGoldenStatus = 0x0BA1;
/// Too many pixels differ: NAME.actual.png and NAME.diff.png were written.
pub const R_GOLDEN_MISMATCH: RGoldenStatus = 0x0BA2;
/// The capture and the golden do not have the same size: NAME.actual.png was written.
pub const R_GOLDEN_SIZE_MISMATCH: RGoldenStatus = 0x0BA3;
/// There is no golden yet: NAME.actual.png was written (run with RAVEN_UPDATE_GOLDENS=1 to keep it).
pub const R_GOLDEN_MISSING: RGoldenStatus = 0x0BA4;
/// The window could not be captured, or a file could not be read or written.
pub const R_GOLDEN_FAILED: RGoldenStatus = 0x0BA5;

/// Registers a function called once per frame, before the layout.
/// The body of your loop does the same job; the callback is also called
/// while the OS keeps the thread in a loop of its own (on Windows, while
/// the user moves or resizes a window), when your loop is not running.
pub const RFrameCallback = ?*const fn (delta_seconds: f64, user_data: ?*anyopaque) callconv(.c) void;
/// Registers a function called when the application changes state
/// (RAppEvent), on the UI thread, while the system waits for it: keep it
/// short. Between R_APP_DID_PAUSE and R_APP_WILL_RESUME Raven lays out but
/// draws nothing, animations stand still and Rwait_frame sleeps until an
/// event, a posted task or a timer: the timers of the application keep
/// running, so stop those that only drive drawing. Set it after Rinit;
/// NULL removes it.
pub const RAppEventCallback = ?*const fn (event: RAppEvent, user_data: ?*anyopaque) callconv(.c) void;
pub const RTaskCallback = ?*const fn (user_data: ?*anyopaque) callconv(.c) void;
pub const RParallelRangeCallback = ?*const fn (begin: u32, end: u32, user_data: ?*anyopaque) callconv(.c) void;
pub const RTimerCallback = ?*const fn (timer: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Actions connect widgets to application code by name. A widget carries an
/// action name (set from XML with OnClicked="file.save", or from C with
/// Rwidget_set_action); when its main event fires, the function bound to that
/// name is called. Names are resolved when the event fires, so actions can be
/// bound before or after the widgets are created.
pub const RActionCallback = ?*const fn (sender: Rid, action: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
pub const RActionParametersCallback = ?*const fn (context: ?*RActionContext, user_data: ?*anyopaque) callconv(.c) void;
/// Registers a function called whenever an error is raised.
/// The function may be registered before Rinit. It is called on the
/// thread that raised the error: errors of the renderer (and the messages
/// of the Vulkan validation layers) come from the render thread.
pub const RErrorCallback = ?*const fn (code: RError, severity: RSeverity, detail: ?[*:0]const u8) callconv(.c) void;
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
pub const RDeviceResetCallback = ?*const fn (user_data: ?*anyopaque) callconv(.c) void;
/// The on-screen keyboard appeared, changed height or went away: `height` in logical units, 0 when hidden.
pub const RKeyboardCallback = ?*const fn (window: Rid, visible: c_int, height: f32, user_data: ?*anyopaque) callconv(.c) void;
/// Called for a drop target (a widget, or a window: `target` is its
/// handle). Return R_TRUE to accept: while the pointer is over the target this
/// shows the "can drop here" cursor and highlights the target; for
/// R_DROP_DROPPED it tells the source that the data was taken.
pub const RDropCallback = ?*const fn (target: Rid, event: ?*const RDropEvent, user_data: ?*anyopaque) callconv(.c) c_int;
/// The end of a drag out of the window (Rdrag_begin_external):
/// `operation` is what the target did, R_DRAG_OPERATION_NONE when nothing
/// took it. Called once per drag, whatever ended it.
pub const RDragFinishedCallback = ?*const fn (source: Rid, operation: RDragOperation, user_data: ?*anyopaque) callconv(.c) void;
/// Called on Back when no popup or dialog of Raven is open. Return
/// R_TRUE when the application went back, R_FALSE when it had nowhere to
/// go (the system then does its default). NULL removes it.
pub const RBackCallback = ?*const fn (window: Rid, user_data: ?*anyopaque) callconv(.c) c_int;
/// Called when the user asks to close the window.
/// Return R_TRUE to let the window close, R_FALSE to keep it open.
pub const RWindowCloseCallback = ?*const fn (window: Rid, user_data: ?*anyopaque) callconv(.c) c_int;
/// Called after the window was resized. Sizes are in logical units.
pub const RWindowResizeCallback = ?*const fn (window: Rid, width: c_int, height: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Sees every input event of the window (mouse, wheel, keys, text)
/// before any widget, with `target` set to the widget under the pointer.
/// Returning R_TRUE consumes the event: the widgets do not get it. The
/// state read by Rwindow_is_key_down is updated either way.
pub const RWindowEventHook = ?*const fn (window: Rid, event: ?*const REvent, user_data: ?*anyopaque) callconv(.c) c_int;
/// Return R_TRUE to take the finger: the library then neither clicks nor scrolls with it.
pub const RTouchCallback = ?*const fn (widget: Rid, event: ?*const RTouchEvent, user_data: ?*anyopaque) callconv(.c) c_int;
/// Return R_TRUE (on R_PEN_DOWN) to take the stroke: the pen does not act as a mouse until it is lifted.
pub const RPenCallback = ?*const fn (widget: Rid, event: ?*const RPenEvent, user_data: ?*anyopaque) callconv(.c) c_int;
/// Return R_TRUE (on R_GESTURE_BEGIN) to take the gesture: nothing zooms, pans or navigates by itself.
pub const RGestureCallback = ?*const fn (widget: Rid, event: ?*const RGestureEvent, user_data: ?*anyopaque) callconv(.c) c_int;
/// Called once when the widget is gone: deleted by the application,
/// with its parent or its window, or by Rshutdown. The place to release
/// what belonged to it (a texture, a connection). The handle it receives
/// names nothing any more: it is only there to tell widgets apart.
/// Called on the UI thread, shortly after the deletion.
pub const RWidgetDestroyCallback = ?*const fn (widget: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Receives the input events of a widget before the widget itself.
/// Return R_TRUE to consume the event (the widget and its parents will
/// not see it), R_FALSE to let it continue.
pub const RWidgetEventCallback = ?*const fn (widget: Rid, event: ?*const REvent, user_data: ?*anyopaque) callconv(.c) c_int;
pub const RTabChangedCallback = ?*const fn (tab_view: Rid, index: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// The user closes a tab (its button, a middle click). Return R_TRUE
/// to delete its page now, R_FALSE to keep it (the application may ask to
/// save, then delete the page itself with Rwidget_destroy).
pub const RTabCloseCallback = ?*const fn (tab_view: Rid, index: c_int, content: Rid, user_data: ?*anyopaque) callconv(.c) c_int;
pub const RExpanderChangedCallback = ?*const fn (expander: Rid, expanded: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user clicks a link of a Markdown label.
///
/// Without a callback, a link written [Save](action:file.save) fires the
/// action "file.save" (Raction_bind), and http, https and mailto links
/// open in the browser or the mail program of the user (Ropen_url).
pub const RLabelLinkCallback = ?*const fn (label: Rid, url: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
pub const RButtonClickedCallback = ?*const fn (button: Rid, user_data: ?*anyopaque) callconv(.c) void;
pub const RCheckboxChangedCallback = ?*const fn (checkbox: Rid, checked: c_int, user_data: ?*anyopaque) callconv(.c) void;
pub const RSliderChangedCallback = ?*const fn (slider: Rid, value: f32, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the animation stops after its last play (at the next frame), before the action of the image.
pub const RImageFinishedCallback = ?*const fn (image: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Called at the next frame when the animation completes (then the
/// action of the view is fired) and each time it loops.
pub const RLottieCallback = ?*const fn (view: Rid, event: RLottieEvent, user_data: ?*anyopaque) callconv(.c) void;
pub const RTextChangedCallback = ?*const fn (text_input: Rid, text: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
pub const RSpinBoxChangedCallback = ?*const fn (spin_box: Rid, value: f64, user_data: ?*anyopaque) callconv(.c) void;
pub const RComboBoxChangedCallback = ?*const fn (combo_box: Rid, index: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called each time the user changes the text of an editable or searchable combo box.
pub const RComboBoxTextCallback = ?*const fn (combo_box: Rid, text: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
/// Virtual mode, for large or computed data: the list stores nothing and
/// asks for the text of the rows it draws. The returned string must stay
/// valid until the next call.
pub const RListItemTextCallback = ?*const fn (list_view: Rid, index: c_int, user_data: ?*anyopaque) callconv(.c) ?[*:0]const u8;
/// Colors the text of rows (a level, a verdict): the list asks for the color
/// of each row it draws, stored or virtual. Set r, g, b, a (0..1) and return
/// R_TRUE; R_FALSE (or alpha 0) keeps the color of the theme. The color is
/// kept on a selected or hovered row. NULL removes the callback.
pub const RListItemColorCallback = ?*const fn (list_view: Rid, index: c_int, r: ?*f32, g: ?*f32, b: ?*f32, a: ?*f32, user_data: ?*anyopaque) callconv(.c) c_int;
pub const RListEventCallback = ?*const fn (list_view: Rid, index: c_int, user_data: ?*anyopaque) callconv(.c) void;
pub const RTreeEventCallback = ?*const fn (tree_view: Rid, item: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Right click: `item` is the item under the pointer (selected
/// first), or R_INVALID_ID in the empty space; x, y in the window, for Rmenu_open.
pub const RTreeContextCallback = ?*const fn (tree_view: Rid, item: Rid, x: f32, y: f32, user_data: ?*anyopaque) callconv(.c) void;
pub const RMenuItemClickedCallback = ?*const fn (item: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Describes section `section`: when the sections are given (Rtile_view_set_sections,
/// `first` is read) and when its header is drawn (`text`, `detail`). UI thread.
pub const RTileSectionCallback = ?*const fn (tile_view: Rid, section: c_int, out: ?*RTileSection, user_data: ?*anyopaque) callconv(.c) void;
/// Fills `item` for tile `index`. Called on the UI thread, only for the tiles in view.
pub const RTileItemCallback = ?*const fn (tile_view: Rid, index: c_int, item: ?*RTileItem, user_data: ?*anyopaque) callconv(.c) void;
/// Selection change (`index`: the current tile, or -1) and activation (double click, Enter).
pub const RTileEventCallback = ?*const fn (tile_view: Rid, index: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Right click: the tile under the pointer (selected first), or -1 in the empty space; x, y in the window.
pub const RTileContextCallback = ?*const fn (tile_view: Rid, index: c_int, x: f32, y: f32, user_data: ?*anyopaque) callconv(.c) void;
/// The data of a drag, given by the application (paths of files...)
/// instead of the indices: the dragged tiles are the selected ones
/// (Rtile_view_get_selection). The text returned is copied; NULL keeps
/// the indices.
pub const RTileDragDataCallback = ?*const fn (tile_view: Rid, user_data: ?*anyopaque) callconv(.c) ?[*:0]const u8;
/// Virtual mode, for large or computed data: the table stores nothing and
/// asks for the texts of the cells it draws. The returned string must stay
/// valid until the next call.
pub const RTableCellTextCallback = ?*const fn (table: Rid, row: c_int, column: c_int, user_data: ?*anyopaque) callconv(.c) ?[*:0]const u8;
/// Colors the text of cells (a verdict, a state): the table asks for the
/// color of each cell it draws, stored or virtual (`row` is the index of the
/// order shown). Set r, g, b, a (0..1) and return R_TRUE; R_FALSE (or alpha 0)
/// keeps the color set with Rtable_set_cell_text_color, else the theme's.
/// The color is kept on a selected or hovered row. NULL removes the callback.
pub const RTableCellColorCallback = ?*const fn (table: Rid, row: c_int, column: c_int, r: ?*f32, g: ?*f32, b: ?*f32, a: ?*f32, user_data: ?*anyopaque) callconv(.c) c_int;
pub const RTableEventCallback = ?*const fn (table: Rid, row: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user clicks a header; `column` -1: not sorted.
pub const RTableSortCallback = ?*const fn (table: Rid, column: c_int, descending: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user keeps the text typed in a cell (Enter, Tab,
/// a click elsewhere). Return R_TRUE to accept it: a stored table then
/// keeps the text in the cell, unless the callback set the cell itself
/// (Rtable_set_cell, to keep "12.50" for "12.5"). A virtual table stores
/// nothing: the application keeps the text in its data. Return R_FALSE to
/// refuse it: after Enter or Tab the field stays open on the text, so the
/// user can correct it; after a click elsewhere the edit is dropped.
/// Without a callback, a stored table keeps every text.
pub const RTableCellEditedCallback = ?*const fn (table: Rid, row: c_int, column: c_int, text: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) c_int;
/// Called when a node opens (before its children are asked: they can be added or loaded then) or closes.
pub const RTreeTableExpandCallback = ?*const fn (tree_table: Rid, node: c_int, expanded: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Virtual tree: how many children `node` has (0: the top-level nodes).
pub const RTreeTableChildCountCallback = ?*const fn (tree_table: Rid, node: c_int, user_data: ?*anyopaque) callconv(.c) c_int;
/// Virtual tree: the child of `parent` at `index` (0 .. count - 1), a positive number naming it.
pub const RTreeTableChildCallback = ?*const fn (tree_table: Rid, parent: c_int, index: c_int, user_data: ?*anyopaque) callconv(.c) c_int;
/// Virtual tree: whether `node` has children (or may have: a folder not read yet), to draw its chevron.
pub const RTreeTableHasChildrenCallback = ?*const fn (tree_table: Rid, node: c_int, user_data: ?*anyopaque) callconv(.c) c_int;
/// Virtual tree: the text of a cell of `node`. NULL is "".
pub const RTreeTableNodeTextCallback = ?*const fn (tree_table: Rid, node: c_int, column: c_int, user_data: ?*anyopaque) callconv(.c) ?[*:0]const u8;
/// Virtual tree: the icon of `node` (a texture, Ricon_get("folder")), or R_INVALID_ID.
pub const RTreeTableNodeIconCallback = ?*const fn (tree_table: Rid, node: c_int, user_data: ?*anyopaque) callconv(.c) Rid;
/// Called when the user chooses a date. This also fires the action of the widget.
pub const RDateChangedCallback = ?*const fn (date_picker: Rid, year: c_int, month: c_int, day: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called once per range the user chooses (in the calendar or with a
/// preset), not on the first click. The changed callback is called then too,
/// with the first day, and the action of the widget is fired.
pub const RDateSelectionCallback = ?*const fn (date_picker: Rid, start_year: c_int, start_month: c_int, start_day: c_int, end_year: c_int, end_month: c_int, end_day: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user changes the time. This also fires the action of the widget.
pub const RTimeChangedCallback = ?*const fn (time_picker: Rid, hour: c_int, minute: c_int, second: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called by the button of a message, which then hides. This also fires the action of the widget.
pub const RToastCallback = ?*const fn (toast: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user clicks an item. This also fires the action of the widget.
pub const RBreadcrumbCallback = ?*const fn (breadcrumb: Rid, index: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user changes the score. This also fires the action of the widget.
pub const RRatingChangedCallback = ?*const fn (rating: Rid, value: f32, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user goes to another page. This also fires the action of the widget.
pub const RPageChangedCallback = ?*const fn (pagination: Rid, page: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user moves, zooms or fits the view (Rplot_get_axis_range tells where it is).
pub const RPlotViewCallback = ?*const fn (plot: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Called while the user drags a drag line. This also fires the action of the widget.
pub const RPlotDragLineCallback = ?*const fn (plot: Rid, line: c_int, value: f64, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user hides or shows a series from the legend.
pub const RPlotSeriesCallback = ?*const fn (plot: Rid, series: c_int, visible: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user clicks a slice; `selected` tells whether it is now the selected one.
pub const RChartSliceCallback = ?*const fn (chart: Rid, slice: c_int, selected: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user clicks a cell of a heatmap.
pub const RChartCellCallback = ?*const fn (chart: Rid, row: c_int, column: c_int, value: f32, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the current page changes as the user scrolls. This also fires the action of the widget.
pub const RPdfPageChangedCallback = ?*const fn (view: Rid, page: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user goes to another page (a swipe, the keys, a
/// dot, an arrow) and when the autoplay does. This also fires the action
/// of the widget.
pub const RCarouselPageChangedCallback = ?*const fn (carousel: Rid, page: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Asks the application for a tile (z, x, y), or tells it that a tile asked for is no longer wanted.
pub const RMapTileCallback = ?*const fn (map: Rid, z: c_int, x: c_int, y: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user clicks a marker.
pub const RMapMarkerCallback = ?*const fn (map: Rid, marker: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user moves or zooms the map (during a drag, at the
/// end of an animated zoom), with its new center and zoom. This also fires
/// the action of the widget.
pub const RMapViewCallback = ?*const fn (map: Rid, latitude: f64, longitude: f64, zoom: f64, user_data: ?*anyopaque) callconv(.c) void;
/// Receives the result of a script: `result` is its value written
/// as JSON ("42", "\"text\"", "{\"a\":1}", "null"), or NULL when the
/// script failed, `error` then telling why.
pub const RSystemWebViewResultCallback = ?*const fn (view: Rid, result: ?[*:0]const u8, error_: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
/// Receives what the page sends with `window.raven.postMessage(value)`.
pub const RSystemWebViewMessageCallback = ?*const fn (view: Rid, message: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
pub const RSystemWebViewEventCallback = ?*const fn (view: Rid, event: RSystemWebViewEvent, user_data: ?*anyopaque) callconv(.c) void;
pub const RMediaEventCallback = ?*const fn (player: Rid, event: RMediaEvent, user_data: ?*anyopaque) callconv(.c) void;
pub const RVideoViewFullscreenCallback = ?*const fn (view: Rid, fullscreen: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user zoomed (to zoom other editors the same, or to keep it for the next time).
pub const RTextEditorZoomCallback = ?*const fn (editor: Rid, zoom: f32, user_data: ?*anyopaque) callconv(.c) void;
/// Called each time the editor gathers its proposals, with the
/// start of the word being typed: add your own with
/// Rtext_editor_add_completion (the fields of a structure, the answers of
/// a language server...). They are listed before the others.
pub const RCompletionCallback = ?*const fn (editor: Rid, prefix: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
/// Called while the pointer moves over the text where no marker
/// is, with the position under it: the text returned (NULL or "" for
/// none) is shown as the tooltip, as a marker's message is (what a name
/// stands for, the value of a variable). The text must stay valid until
/// the next call.
pub const RTextEditorHoverCallback = ?*const fn (editor: Rid, line: c_int, column: c_int, user_data: ?*anyopaque) callconv(.c) ?[*:0]const u8;
/// Called after each change made by the user (typing, pasting,
/// undoing...) or by Rtext_editor_insert_text. The action of the widget
/// (OnChanged in XML) fires at the same time.
pub const RTextEditorChangedCallback = ?*const fn (editor: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Called after each change of the document (typing, pasting, undoing, formatting, the set functions). The action of the widget (OnChanged) fires too.
pub const RRichTextChangedCallback = ?*const fn (editor: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Called when a link is followed: Ctrl+click (Cmd+click), or a
/// click when the editor is read-only. Without a callback, a link
/// written action:name fires the action "name" and http, https and mailto
/// links open in the browser (Ropen_url).
pub const RRichTextLinkCallback = ?*const fn (editor: Rid, url: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the tray icon is clicked (Rtray_set_clicked_callback).
pub const RTrayClickedCallback = ?*const fn (tray: Rid, button: RMouseButton, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user closes a panel, before it is deleted.
/// Return R_FALSE to keep the panel.
pub const RDockCloseCallback = ?*const fn (area: Rid, panel: Rid, user_data: ?*anyopaque) callconv(.c) c_int;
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
pub const RDockFloatWindowCallback = ?*const fn (area: Rid, panel: Rid, window: Rid, floating_area: Rid, user_data: ?*anyopaque) callconv(.c) Rid;
/// Called after the user moved, resized, showed or closed a panel.
pub const RDockChangedCallback = ?*const fn (area: Rid, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user unfolds or folds the island. The action of the widget (OnChanged) fires too.
pub const RIslandChangedCallback = ?*const fn (island: Rid, expanded: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called each time the user changes the color: while dragging,
/// and when a code or a number is entered. The action of the widget
/// (OnChanged in XML) fires too.
pub const RColorChangedCallback = ?*const fn (picker: Rid, r: f32, g: f32, b: f32, a: f32, user_data: ?*anyopaque) callconv(.c) void;
/// The playhead moved: scrubbed by the user, or running by itself.
pub const RTimelineTimeCallback = ?*const fn (timeline: Rid, seconds: f64, user_data: ?*anyopaque) callconv(.c) void;
/// Something happened to an item; which thing depends on the function the callback was given to.
pub const RTimelineItemCallback = ?*const fn (timeline: Rid, item: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Asked when the user is about to link two pins that may be
/// linked: return R_FALSE to refuse (a loop, a rule of the application).
pub const RNodeGraphConnectCallback = ?*const fn (graph: Rid, output_pin: c_int, input_pin: c_int, user_data: ?*anyopaque) callconv(.c) c_int;
/// Something happened to a link or to a node; which thing depends on the function the callback was given to.
pub const RNodeGraphItemCallback = ?*const fn (graph: Rid, item: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Right click: `node` is the node under the pointer (selected first),
/// or 0 on the empty canvas; x, y are in the widget (Rnode_graph_to_canvas).
/// Without this callback the right button does nothing.
pub const RNodeGraphContextCallback = ?*const fn (graph: Rid, node: c_int, x: f32, y: f32, user_data: ?*anyopaque) callconv(.c) void;
/// Something happened at a point of the canvas: `item` depends on the
/// function the callback was given to; x, y are in canvas units (as node positions).
pub const RNodeGraphPointCallback = ?*const fn (graph: Rid, item: c_int, x: f32, y: f32, user_data: ?*anyopaque) callconv(.c) void;
/// A block changed (0: several, or one was deleted), or a script was clicked (its top block).
pub const RBlockEditorCallback = ?*const fn (editor: Rid, block: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Right click: on a block (0 on the canvas), at x, y in the widget.
pub const RBlockEditorContextCallback = ?*const fn (editor: Rid, block: c_int, x: f32, y: f32, user_data: ?*anyopaque) callconv(.c) void;
/// A line, or its number in the gutter, was clicked. `side` is the side
/// of the line clicked (in unified mode: the left side for a removed line
/// and for the left column of numbers, else the right side), `line` its
/// number on that side, from 1.
pub const RDiffViewLineCallback = ?*const fn (diff_view: Rid, side: RDiffSide, line: c_int, in_gutter: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when a dialog closes. `result` is the value given to Rdialog_close, 0 when dismissed.
pub const RDialogClosedCallback = ?*const fn (content: Rid, result: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called when the user chooses: a double click or Enter on a file,
/// the Open / Save button. `path` is the first chosen path; with several
/// files, read them with Rfile_browser_get_selection. The action of the
/// widget (OnActivated in XML) fires at the same time.
pub const RFileBrowserCallback = ?*const fn (browser: Rid, path: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
pub const RNotificationFallback = ?*const fn (title: ?[*:0]const u8, body: ?[*:0]const u8, urgency: RNotificationUrgency, user_data: ?*anyopaque) callconv(.c) void;
pub const RNotificationClickedCallback = ?*const fn (user_data: ?*anyopaque) callconv(.c) void;
/// Called on the UI thread when the user clicks a notification or
/// one of its buttons, or dismisses it. `tag` names the notification,
/// `action` is the id of the button for R_NOTIFICATION_ACTION_INVOKED, else NULL.
/// NULL: none.
pub const RNotificationCallback = ?*const fn (tag: ?[*:0]const u8, event: RNotificationEvent, action: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
/// The answer to Rpermission_request.
pub const RPermissionCallback = ?*const fn (permission: RPermission, status: RPermissionStatus, user_data: ?*anyopaque) callconv(.c) void;
/// The end of a request of a picker, the camera, a save or a share
/// sheet. `files` (count of them) are what it gave: none unless `result` is
/// R_DEVICE_DONE. Called on the UI thread, once.
pub const RDeviceCallback = ?*const fn (result: RDeviceResult, files: ?*const RPickedFile, count: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// The answer to a request made before the application was started
/// again (Rdevice_set_restored_callback): `request` tells which kind it was,
/// the rest is what its RDeviceCallback would have been given.
pub const RDeviceRestoredCallback = ?*const fn (request: RDeviceRequest, result: RDeviceResult, files: ?*const RPickedFile, count: c_int, user_data: ?*anyopaque) callconv(.c) void;
/// Called on the render thread each time the window is rendered.
/// State you bind (pipeline, descriptor sets, viewport, scissor) does not
/// need to be restored. NULL removes the callback.
pub const RViewportDrawCallback = ?*const fn (info: ?*const RViewportDrawInfo, user_data: ?*anyopaque) callconv(.c) void;
/// Called on the UI thread when the pixel size changes: resize your render target here.
pub const RViewportResizeCallback = ?*const fn (viewport: Rid, width: c_int, height: c_int, user_data: ?*anyopaque) callconv(.c) void;
pub const RPaintCallback = ?*const fn (widget: Rid, painter: ?*RPainter, width: f32, height: f32, user_data: ?*anyopaque) callconv(.c) void;
pub const RMeasureCallback = ?*const fn (widget: Rid, width: ?*f32, height: ?*f32, user_data: ?*anyopaque) callconv(.c) void;
/// Called each time a file was loaded again.
/// path The file given when the interface was created.
/// ok   R_FALSE when the file could not be used (the interface is unchanged).
///
/// Widgets that had to be built again have new handles: this is the
/// place to look them up again (Rwidget_find).
pub const RXmlReloadCallback = ?*const fn (path: ?[*:0]const u8, ok: c_int, user_data: ?*anyopaque) callconv(.c) void;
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
pub const RXmlTagCreateCallback = ?*const fn (tag: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) Rid;
pub const RXmlTagAttributeCallback = ?*const fn (widget: Rid, name: ?[*:0]const u8, value: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) c_int;
/// Where app.log writes: the standard output when NULL.
pub const RScriptLogCallback = ?*const fn (message: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
/// Receives the diagnostics of the scripts instead of the error
/// callback. `text` is the whole message, as the command line shows it;
/// `code` is its code ("RS102"); `line` and `column` start at 1 (0 when
/// the diagnostic has no place). NULL gives them back to the error callback.
pub const RScriptDiagnosticCallback = ?*const fn (severity: RSeverity, code: ?[*:0]const u8, file: ?[*:0]const u8, line: c_int, column: c_int, text: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
pub const RLocaleChangedCallback = ?*const fn (language: ?[*:0]const u8, user_data: ?*anyopaque) callconv(.c) void;
pub const RAccessiblePressCallback = ?*const fn (widget: Rid, user_data: ?*anyopaque) callconv(.c) void;

/// Optional settings for Rinit_ex. A zero-initialized structure selects the
/// default for every field, so new fields can be added without breaking code.
pub const RInitDesc = extern struct {
    /// Rendering backend. R_BACKEND_DEFAULT (0) selects WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise.
    backend: RBackend = 0,
    /// Application name reported to the graphics driver. May be NULL.
    app_name: ?[*:0]const u8 = null,
    /// Worker threads of the job system. 0 = one per spare CPU core, negative = none.
    worker_threads: c_int = 0,
    /// R_TRUE renders on the UI thread instead of a dedicated render thread.
    disable_render_thread: c_int = 0,
    /// R_TRUE presents without waiting for the vertical blank.
    disable_vsync: c_int = 0,
    /// R_TRUE enables the backend debug layer (Vulkan validation) when installed.
    enable_validation: c_int = 0,
    /// R_TRUE opens no OS window (null platform). Combine with R_BACKEND_NULL for tests.
    headless: c_int = 0,
    /// Global UI scale multiplier applied on top of the monitor scale. 0 = 1.0.
    ui_scale: f32 = 0,
};

/// Memory functions of the application, to replace the allocator of Raven. See Rset_allocator.
pub const RAllocator = extern struct {
    alloc: ?*const anyopaque = null,
    realloc: ?*const anyopaque = null,
    free: ?*const anyopaque = null,
    user_data: ?*anyopaque = null,
};

/// What the library holds. See Rmemory_get_stats.
pub const RMemoryStats = extern struct {
    /// Bytes in the blocks currently allocated. 0 with the allocator of the application.
    used_bytes: usize = 0,
    /// Highest value of used_bytes since the start.
    peak_bytes: usize = 0,
    /// Bytes taken from the OS: used_bytes, plus what is free in the heap.
    reserved_bytes: usize = 0,
    /// Blocks currently allocated. 0 after Rshutdown: anything else is a leak of the library.
    allocation_count: usize = 0,
    /// Allocations made since the start.
    total_allocations: u64 = 0,
};

/// Timings and counters of the last frame produced for a window.
pub const RFrameStats = extern struct {
    layout_ms: f64 = 0,
    paint_ms: f64 = 0,
    render_ms: f64 = 0,
    widget_count: u32 = 0,
    instance_count: u32 = 0,
    draw_call_count: u32 = 0,
    /// Glass: times the frame was copied and blurred to be seen through (0 without glass).
    backdrop_count: u32 = 0,
    paint_job_count: u32 = 0,
    frame_index: u64 = 0,
};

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
pub const RDataItem = extern struct {
    /// The format: a MIME type.
    mime: ?[*:0]const u8 = null,
    /// The bytes (copied by the function they are given to). Text is not followed by a '\0'.
    data: ?*const anyopaque = null,
    size: usize = 0,
};

/// Distances from the edges of a window, in logical units.
pub const RInsets = extern struct {
    top: f32 = 0,
    right: f32 = 0,
    bottom: f32 = 0,
    left: f32 = 0,
};

/// What the platform needs to know of the focused text input to set up the on-screen keyboard.
pub const RTextInputInfo = extern struct {
    type_: RTextInputType = 0,
    return_key: RReturnKey = 0,
    /// R_TRUE: the text is hidden (no suggestions, no autocorrection, no learning).
    password: c_int = 0,
    read_only: c_int = 0,
    /// Most characters accepted; 0 for no limit.
    max_length: c_int = 0,
};

/// Native handles of a window or of a native viewport.
///   Win32 : display = HINSTANCE, window = HWND
///   X11   : display = Display*,  window = Window (XID), visual = VisualID
///   Wayland: display = wl_display*, window = wl_surface* (Linux and BSD choose
///           Wayland or X11 when Rinit runs: check `system`)
///   Cocoa : display = NSWindow*, window = CAMetalLayer* for Vulkan presentation
///   Emscripten: window = opaque browser surface token (no OS window handle)
///   Android: window = ANativeWindow*
///   UIKit : display = UIWindow*, window = CAMetalLayer* for Vulkan presentation (iOS, iPadOS)
pub const RNativeWindow = extern struct {
    system: RWindowSystem = 0,
    display: ?*anyopaque = null,
    window: usize = 0,
    visual: usize = 0,
    /// R_TRUE when the window was created with R_WINDOW_TRANSPARENT and the
    /// window system gave it an alpha channel: what is presented in it must
    /// carry alpha (premultiplied), which a rendering backend asks for when
    /// it creates its surface.
    transparent: c_int = 0,
};

/// Input event delivered to a widget. Mouse and key events bubble from the
/// target widget to its parents until one of them handles the event.
pub const REvent = extern struct {
    type_: REventType = 0,
    window: Rid = 0,
    /// Widget the event was first sent to.
    target: Rid = 0,
    /// Cursor position in the window, in logical units.
    x: f32 = 0,
    /// Cursor position in the window, in logical units.
    y: f32 = 0,
    /// Cursor position relative to the widget receiving the event.
    local_x: f32 = 0,
    /// Cursor position relative to the widget receiving the event.
    local_y: f32 = 0,
    /// Mouse movement since the previous event (R_EVENT_MOUSE_MOVE).
    delta_x: f32 = 0,
    /// Mouse movement since the previous event (R_EVENT_MOUSE_MOVE).
    delta_y: f32 = 0,
    /// Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL).
    wheel_x: f32 = 0,
    /// Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL).
    wheel_y: f32 = 0,
    button: RMouseButton = 0,
    /// 1 = single click, 2 = double click, ... (R_EVENT_MOUSE_DOWN).
    clicks: c_int = 0,
    key: RKey = 0,
    /// Bitmask of RModifier.
    modifiers: u32 = 0,
    /// R_TRUE when the key event comes from auto-repeat.
    repeat: c_int = 0,
    codepoint: u32 = 0,
    /// R_EVENT_MOUSE_WHEEL: R_TRUE when the wheel comes from a trackpad (or a
    /// mouse that scrolls smoothly). wheel_x, wheel_y are then small fractions of
    /// a line, a line being 48 logical units the fingers moved: what follows the
    /// fingers moves 48 units per line, and a canvas pans rather than zooms.
    wheel_precise: c_int = 0,
};

/// What a drop target receives. The files and the text are only known when
/// the drop happens (R_DROP_DROPPED), and are valid during the callback.
pub const RDropEvent = extern struct {
    phase: RDropPhase = 0,
    window: Rid = 0,
    /// Pointer position in the window, and relative to the target widget.
    x: f32 = 0,
    /// Pointer position in the window, and relative to the target widget.
    y: f32 = 0,
    local_x: f32 = 0,
    local_y: f32 = 0,
    /// Dropped files and folders, as UTF-8 paths.
    paths: ?[*]const ?[*:0]const u8 = null,
    path_count: c_int = 0,
    /// Dropped text when it is not files, or NULL. For a drag inside the application: its data.
    text: ?[*:0]const u8 = null,
    /// Drag inside the application (Rdrag_begin): its type, else NULL. Set in every phase.
    drag_type: ?[*:0]const u8 = null,
    /// Widget the drag started from, or R_INVALID_ID.
    drag_source: Rid = 0,
};

/// How the library treats fingers and pens (Rtouch_set_settings, Rwindow_set_touch_settings).
pub const RTouchSettings = extern struct {
    /// R_TRUE (default): one finger drives the widgets as the mouse does: a tap clicks, a drag drags.
    mouse_emulation: c_int = 0,
    /// How far a finger moves (logical units) before a press becomes a drag or a scroll. Default 8.
    slop: f32 = 0,
    /// Seconds a finger rests before the press is a right click (the context menu); 0 turns it off. Default 0.5.
    long_press: f32 = 0,
    /// R_TRUE (default): flicked content keeps going and slows down.
    inertia: c_int = 0,
    /// How fast it slows down, in logical units per second per second. Default 2400.
    deceleration: f32 = 0,
    /// R_TRUE (default): two fingers pinch to zoom and pan.
    gestures: c_int = 0,
    /// R_TRUE (default): the pen drives the widgets as the mouse does (its barrel button: the right button).
    pen_mouse_emulation: c_int = 0,
    /// The pressure given to the application is the one of the pen to this power: 1 (default) as it is, below 1 softer, above 1 harder.
    pressure_curve: f32 = 0,
    /// Pressure (0..1, after the curve) the tip needs before it presses. Default 0.
    pressure_threshold: f32 = 0,
    /// R_TRUE (default): fingers are ignored while a pen is near the screen, and half a second after (the palm resting on it).
    palm_rejection: c_int = 0,
    /// R_TRUE (default): the pinch and the rotation of a trackpad zoom what zooms, as two fingers on the screen do.
    trackpad_gestures: c_int = 0,
    /// R_TRUE (default): three or more fingers swiped across a trackpad go back or forward (the side buttons of a mouse).
    swipe_navigation: c_int = 0,
    /// How far (logical units) the fingers of a swipe go across before it navigates. Default 120.
    swipe_distance: f32 = 0,
    /// Smallest height (logical units) of what a finger presses: buttons,
    /// fields, combo boxes, tabs and bars are at least this high, rows of
    /// lists, trees, tables and menus too, and so are check boxes, switches
    /// and sliders, whose box and handle grow to half of it. Whatever the
    /// theme or a widget asks for, 0 leaves the sizes as they are.
    /// Default 44 on iOS (Apple: 44 points), 48 on Android (Material: 48 dp),
    /// 0 elsewhere.
    min_touch_size: f32 = 0,
};

pub const RTouchEvent = extern struct {
    phase: RTouchPhase = 0,
    window: Rid = 0,
    /// Widget the finger came down on.
    target: Rid = 0,
    /// Number of the finger, the same from its down to its up.
    id: c_int = 0,
    /// Position in the window, and relative to the widget receiving the event.
    x: f32 = 0,
    /// Position in the window, and relative to the widget receiving the event.
    y: f32 = 0,
    local_x: f32 = 0,
    local_y: f32 = 0,
    /// 0..1; 1 when the screen does not tell.
    pressure: f32 = 0,
    /// Size of the contact, 0 when the screen does not tell.
    width: f32 = 0,
    /// Size of the contact, 0 when the screen does not tell.
    height: f32 = 0,
    /// Fingers on the window, this one included (0 after the last up).
    count: c_int = 0,
    /// Bitmask of RModifier.
    modifiers: u32 = 0,
};

pub const RPenEvent = extern struct {
    phase: RPenPhase = 0,
    window: Rid = 0,
    /// Widget under the pen; during a stroke, the one it started on.
    target: Rid = 0,
    x: f32 = 0,
    y: f32 = 0,
    local_x: f32 = 0,
    local_y: f32 = 0,
    /// 0..1, after the pressure curve; 0 while hovering.
    pressure: f32 = 0,
    /// As the pen gives it, 0..1.
    raw_pressure: f32 = 0,
    /// Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown.
    tilt_x: f32 = 0,
    /// Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown.
    tilt_y: f32 = 0,
    /// Rotation around its axis in degrees, 0..360 (when the pen tells).
    rotation: f32 = 0,
    /// R_TRUE when the eraser end touches (or the eraser button is held).
    eraser: c_int = 0,
    /// Bitmask of RPenButton.
    buttons: u32 = 0,
    modifiers: u32 = 0,
};

pub const RGestureEvent = extern struct {
    phase: RGesturePhase = 0,
    window: Rid = 0,
    /// Widget under the center of the fingers when the gesture began.
    target: Rid = 0,
    /// Center of the fingers, in the window and relative to the widget receiving the event.
    x: f32 = 0,
    /// Center of the fingers, in the window and relative to the widget receiving the event.
    y: f32 = 0,
    local_x: f32 = 0,
    local_y: f32 = 0,
    /// Distance between the fingers relative to when the gesture began (2 = twice as far apart).
    scale: f32 = 0,
    /// The same since the previous event: what a zoom multiplies by.
    scale_delta: f32 = 0,
    /// Movement of the center since the previous event.
    pan_x: f32 = 0,
    /// Movement of the center since the previous event.
    pan_y: f32 = 0,
    /// Turn of the fingers since the gesture began, in degrees, clockwise.
    rotation: f32 = 0,
    /// R_GESTURE_PINCH or R_GESTURE_SWIPE.
    kind: RGestureKind = 0,
    /// R_GESTURE_DEVICE_TOUCHSCREEN or R_GESTURE_DEVICE_TRACKPAD.
    device: RGestureDevice = 0,
    /// Fingers of the gesture (2 for a pinch, 3 or more for a swipe; 0 when the system does not tell).
    fingers: c_int = 0,
    /// Movement of the center since the gesture began.
    total_x: f32 = 0,
    /// Movement of the center since the gesture began.
    total_y: f32 = 0,
    /// The same turn as `rotation`, since the previous event.
    rotation_delta: f32 = 0,
    /// R_GESTURE_END: R_TRUE when the system took the gesture back (nothing must happen as for an end).
    cancelled: c_int = 0,
};

/// How a PDF document is printed. Every field may be left to zero.
pub const RPdfPrintDesc = extern struct {
    /// Window the print dialog belongs to (0 or R_INVALID_ID: none).
    window: Rid = 0,
    /// Name of the print job, shown in the queue of the printer. NULL: the title of the document or the name of the file.
    title: ?[*:0]const u8 = null,
    /// Name of the printer, as the system knows it. NULL: the one chosen in the dialog, else the default printer.
    printer: ?[*:0]const u8 = null,
    /// Copies to print (0: one); the dialog may change it.
    copies: c_int = 0,
    /// Bitmask of RPdfPrintFlags.
    flags: u32 = 0,
    /// Path of a file the job is written to instead of a printer. macOS: a
    /// PDF made by the print system; Windows: what the driver of the printer
    /// makes; elsewhere: the document itself.
    output: ?[*:0]const u8 = null,
    /// Password of a document protected by one.
    password: ?[*:0]const u8 = null,
};

/// What a tile shows, filled by the application when the tile is drawn.
pub const RTileItem = extern struct {
    /// Name under the icon (valid until the callback returns).
    text: ?[*:0]const u8 = null,
    /// Second line, dimmer, or NULL.
    detail: ?[*:0]const u8 = null,
    /// Small text at the top right of the tile, or NULL.
    badge: ?[*:0]const u8 = null,
    /// Icon texture (R_INVALID_ID: none), the region of it and its tint (white by default; an SVG in currentColor is also tinted with the color of the name).
    icon: Rid = 0,
    uv: [4]f32 = @splat(0),
    tint: [4]f32 = @splat(0),
    icon_radius: f32 = 0,
    /// Color of the name; alpha 0 = the theme.
    text_color: [4]f32 = @splat(0),
    /// Layout="Rows": a third line under the detail, dimmer, or NULL.
    note: ?[*:0]const u8 = null,
    /// Color of the detail line; alpha 0 = the theme (dimmer than the name).
    detail_color: [4]f32 = @splat(0),
};

/// A section of a tile view: its first tile, and what its header shows.
pub const RTileSection = extern struct {
    /// Index of the first tile of the section (read when the sections are given).
    first: c_int = 0,
    /// Title of the header (valid until the callback returns).
    text: ?[*:0]const u8 = null,
    /// Dimmer text after the title (a count...), or NULL.
    detail: ?[*:0]const u8 = null,
};

/// What the editor knows of a language. Every field but the name may be NULL.
/// Lists of words are separated by spaces.
pub const RLanguageDesc = extern struct {
    /// "Rust". Compared without case.
    name: ?[*:0]const u8 = null,
    /// Extensions of its files, separated by ';': "rs".
    extensions: ?[*:0]const u8 = null,
    /// Words of the language itself: if, while, return...
    keywords: ?[*:0]const u8 = null,
    /// Names of types and of what is always there: int, String, print...
    types: ?[*:0]const u8 = null,
    /// Values with a name: true, false, null...
    constants: ?[*:0]const u8 = null,
    /// What starts a comment that ends with its line: two slashes, a hash.
    line_comment: ?[*:0]const u8 = null,
    /// What opens and closes a comment that may span lines.
    block_comment_start: ?[*:0]const u8 = null,
    block_comment_end: ?[*:0]const u8 = null,
    /// Characters that open and close a text on one line: a double quote, a single quote.
    string_quotes: ?[*:0]const u8 = null,
    /// Marks of the texts that span lines, separated by spaces: three double
    /// quotes, a backquote. When what closes such a text is not what opens it,
    /// write both around three dots: R"(...)" . Nothing is escaped in those.
    multiline_strings: ?[*:0]const u8 = null,
    /// What starts a line for the preprocessor: "#".
    directive: ?[*:0]const u8 = null,
    /// What starts an annotation: "@" (@Override), or "#[" up to its closing bracket.
    annotation: ?[*:0]const u8 = null,
    /// Bitmask of RLanguageFlags.
    flags: u32 = 0,
    /// Markup with R_LANGUAGE_EMBEDS: the language of what is between
    /// <script> and </script> (the name of a language: "C", "Rust"...).
    /// NULL: JavaScript, as in HTML.
    script_language: ?[*:0]const u8 = null,
};

/// A task of the jump list of Windows (Rtaskbar_set_jump_list).
pub const RJumpTask = extern struct {
    /// What the list shows.
    title: ?[*:0]const u8 = null,
    /// The command line given to the application when it is chosen: it is started again with these arguments.
    arguments: ?[*:0]const u8 = null,
    /// The tooltip; NULL: none.
    description: ?[*:0]const u8 = null,
};

/// A button of a notification.
pub const RNotificationAction = extern struct {
    /// Given back to the callback ("reply", "snooze"); not empty, and not "default".
    id: ?[*:0]const u8 = null,
    /// Shown to the user ("Reply").
    label: ?[*:0]const u8 = null,
};

/// A notification for Rnotification_show_desc. `size` must be
/// sizeof(RNotificationDesc): the fields that later versions of Raven add
/// come after the others, and a smaller size tells Raven they were not
/// given. The other fields may be left to zero.
pub const RNotificationDesc = extern struct {
    /// sizeof(RNotificationDesc).
    size: u32 = 0,
    /// Names the notification: shown again with the same tag, it replaces the
    /// one still shown instead of adding another; Rnotification_close takes it
    /// away; the callback is given it. NULL or "": a tag of its own
    /// ("raven.1", "raven.2"...).
    tag: ?[*:0]const u8 = null,
    title: ?[*:0]const u8 = null,
    body: ?[*:0]const u8 = null,
    /// 0: R_NOTIFICATION_NORMAL.
    urgency: RNotificationUrgency = 0,
    /// An image file shown beside the text (PNG, JPEG, SVG...: what Raven reads), or NULL.
    icon: ?[*:0]const u8 = null,
    /// Up to 3 buttons, or NULL.
    actions: ?*const RNotificationAction = null,
    action_count: c_int = 0,
    /// The window brought back when the notification is clicked. R_INVALID_ID: the main window (the first one opened).
    window: Rid = 0,
};

/// A kind of file in a file dialog.
pub const RFileFilter = extern struct {
    /// Shown to the user: "Images".
    name: ?[*:0]const u8 = null,
    /// Patterns separated by ';': "*.png;*.jpg". "*" matches everything.
    patterns: ?[*:0]const u8 = null,
};

/// Every field may be left to zero.
pub const RFileDialogDesc = extern struct {
    /// Window the dialog belongs to. R_INVALID_ID: none (a window is opened when Raven needs one).
    parent: Rid = 0,
    /// NULL: "Open", "Save as"...
    title: ?[*:0]const u8 = null,
    /// Folder shown first. NULL: the one of the previous dialog, else the home of the user.
    directory: ?[*:0]const u8 = null,
    /// Name proposed to the user (save dialogs).
    file_name: ?[*:0]const u8 = null,
    filters: ?*const RFileFilter = null,
    filter_count: c_int = 0,
    /// Save dialogs: added to a name typed without extension ("xml").
    default_extension: ?[*:0]const u8 = null,
    /// Bitmask of RFileDialogFlags.
    flags: u32 = 0,
};

/// A file given by a service of the device. Valid during the callback only: copy what you keep.
pub const RPickedFile = extern struct {
    /// A path Raven and the C library can read (Rfile_read, textures, fonts,
    /// fopen). On iOS and Android a copy in the cache of the application.
    /// NULL for Rfile_save_async on iOS and Android: the file went where the
    /// user chose, which the application cannot write to again.
    path: ?[*:0]const u8 = null,
    /// The name the user saw ("IMG_0042.JPG"), to show.
    name: ?[*:0]const u8 = null,
    /// The MIME type when the system tells ("image/jpeg"), or NULL.
    mime_type: ?[*:0]const u8 = null,
    /// Bytes.
    size: u64 = 0,
    /// Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0.
    width: c_int = 0,
    /// Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0.
    height: c_int = 0,
};

/// What a share sheet offers to the other applications (Rshare_show). Every field may be left to zero, but not all of them.
pub const RShareDesc = extern struct {
    /// Text, or a link ("https://..."). May be NULL.
    text: ?[*:0]const u8 = null,
    /// A file to send (a path Raven can read), or NULL.
    path: ?[*:0]const u8 = null,
    /// Its MIME type ("image/png"); NULL: guessed from its extension.
    mime_type: ?[*:0]const u8 = null,
    /// The title of the sheet, where the system shows one (Android's chooser). May be NULL.
    title: ?[*:0]const u8 = null,
    /// The widget the sheet points at on a tablet (the button that shares). 0 or R_INVALID_ID: the middle of the window.
    anchor: Rid = 0,
};

/// Passed to the draw callback of a viewport. Sizes are in pixels.
pub const RViewportDrawInfo = extern struct {
    backend: RBackend = 0,
    viewport: Rid = 0,
    window: Rid = 0,
    /// Area of the viewport in the window framebuffer.
    x: c_int = 0,
    /// Area of the viewport in the window framebuffer.
    y: c_int = 0,
    /// Area of the viewport in the window framebuffer.
    width: c_int = 0,
    /// Area of the viewport in the window framebuffer.
    height: c_int = 0,
    /// Visible part of that area. Already set as the scissor rectangle.
    clip_x: c_int = 0,
    /// Visible part of that area. Already set as the scissor rectangle.
    clip_y: c_int = 0,
    /// Visible part of that area. Already set as the scissor rectangle.
    clip_width: c_int = 0,
    /// Visible part of that area. Already set as the scissor rectangle.
    clip_height: c_int = 0,
    framebuffer_width: c_int = 0,
    framebuffer_height: c_int = 0,
    frame_index: u64 = 0,
    /// Vulkan: VkCommandBuffer being recorded, inside the render pass.
    command_buffer: ?*anyopaque = null,
    /// Vulkan: VkRenderPass in use (one color attachment, no depth).
    render_pass: ?*anyopaque = null,
    /// Vulkan: VkFormat of the color attachment; Metal: MTLPixelFormat.
    color_format: u32 = 0,
    /// Metal: id<MTLRenderCommandEncoder> of the frame, inside its render pass (do not end it).
    metal_encoder: ?*anyopaque = null,
    /// Metal: id<MTLCommandBuffer> the encoder belongs to.
    metal_command_buffer: ?*anyopaque = null,
    /// Metal: id<MTLDevice> of the backend, to make pipeline states that match color_format.
    metal_device: ?*anyopaque = null,
};

/// State of one animated value. Zero-initialize it and keep it with the widget.
pub const RSpring = extern struct {
    value: f32 = 0,
    velocity: f32 = 0,
    started: c_int = 0,
};

/// How an effect is drawn. Start from Rshader_look_init.
pub const RShaderLook = extern struct {
    /// First and second color, 0..1, straight alpha.
    color: [4]f32 = @splat(0),
    color2: [4]f32 = @splat(0),
    /// Four numbers the effect reads as fx.params (their meaning is the effect's).
    params: [4]f32 = @splat(0),
    /// Radius of the corners, in logical units.
    radius: f32 = 0,
    /// Texture the effect reads with raven_texture(), or R_INVALID_ID.
    texture: Rid = 0,
    /// -1: animated when the shader is (R_SHADER_ANIMATED); R_TRUE / R_FALSE forces it.
    animate: c_int = 0,
    /// R_TRUE (the default): the effect knows where the pointer is (fx.pointer, fx.hover, fx.press).
    pointer: c_int = 0,
    /// How much the pointer is over it and how much it is pressed, 0..1, as
    /// the effect reads them (fx.hover, fx.press). -1 (the default): 1 while
    /// the pointer is in the rectangle, and while the left button is down
    /// there; a Border eases them itself. The rectangle is clipped to the
    /// visible painting area; overlaid siblings do not interrupt its hover.
    hover: f32 = 0,
    press: f32 = 0,
};

/// Where and why a text could not be read (Rxml_document_parse).
pub const RXmlError = extern struct {
    /// Both start at 1.
    line: c_int = 0,
    column: c_int = 0,
    message: [160]u8 = @splat(0),
};

/// One attribute of a tag (Rxml_get_attribute_info). The strings belong to the library.
pub const RXmlAttributeInfo = extern struct {
    name: ?[*:0]const u8 = null,
    type_: RXmlValueType = 0,
    /// R_XML_CHOICE: the words, separated by '|'. NULL otherwise.
    choices: ?[*:0]const u8 = null,
    /// What it belongs to: the tag itself ("Button"), "Widget" for what every widget has, "Slot" for the place in the parent.
    group: ?[*:0]const u8 = null,
    /// One line saying what it does.
    description: ?[*:0]const u8 = null,
};

/// What the system asks for.
pub const RAccessibilitySettings = extern struct {
    /// Size of the texts asked by the user (1 = normal).
    text_scale: f32 = 0,
    high_contrast: c_int = 0,
    reduce_motion: c_int = 0,
    /// R_TRUE when a screen reader is running.
    screen_reader: c_int = 0,
};

/// A request of a service of the device, valid during the call only. Fields that do not concern the service are zero.
pub const RHostServiceRequest = extern struct {
    /// Given back to Rhost_service_complete.
    id: u32 = 0,
    service: RHostService = 0,
    /// The window it is for (R_INVALID_ID: none).
    window: Rid = 0,
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    anchor_x: f32 = 0,
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    anchor_y: f32 = 0,
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    anchor_width: f32 = 0,
    /// What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    anchor_height: f32 = 0,
    title: ?[*:0]const u8 = null,
    filters: ?*const RFileFilter = null,
    filter_count: c_int = 0,
    /// Bitmask of RFileDialogFlags.
    flags: u32 = 0,
    file_name: ?[*:0]const u8 = null,
    default_extension: ?[*:0]const u8 = null,
    data: ?*const anyopaque = null,
    size: usize = 0,
    path: ?[*:0]const u8 = null,
    max_count: c_int = 0,
    text: ?[*:0]const u8 = null,
    mime_type: ?[*:0]const u8 = null,
    share_title: ?[*:0]const u8 = null,
};

pub const RHostPlatformDesc = extern struct {
    /// The pointer over `window` should look like `cursor`. May be NULL.
    set_cursor: ?*const anyopaque = null,
    /// Copies UTF-8 text to the clipboard of the application. NULL: the clipboard stays in the process.
    clipboard_set: ?*const anyopaque = null,
    /// The clipboard text, valid until the next call, or NULL. NULL: the clipboard stays in the process.
    clipboard_get: ?*const anyopaque = null,
    /// Raven has work to do (a timer, a posted task, a redraw): produce a frame soon. Thread-safe. May be NULL.
    wake: ?*const anyopaque = null,
    user_data: ?*anyopaque = null,
    /// An RPermissionStatus, without asking. NULL: as on desktops (notifications granted, the rest unsupported).
    permission_status: ?*const anyopaque = null,
    /// Ask the user (the status is not asked or denied); answer with Rhost_permission_answer.
    permission_request: ?*const anyopaque = null,
    /// A picker, the camera, a save or a share sheet; answer with Rhost_service_complete. NULL: the file dialogs of Raven, nothing else.
    service_request: ?*const anyopaque = null,
    /// R_TRUE: there is a camera (Rcamera_is_available) for R_HOST_SERVICE_TAKE_PHOTO.
    has_camera: c_int = 0,
    /// Ropen_url. Returns R_FALSE when it could not. NULL: as on desktops (`open`, `xdg-open`...).
    open_url: ?*const anyopaque = null,
    /// Rhaptic_play: an RHaptic. Returns R_TRUE when played.
    haptic: ?*const anyopaque = null,
    /// Downloads an http(s) URL (images from a URL): returns its content in a
    /// buffer from Rmemory_alloc and its size, or NULL. Called on worker
    /// threads, several at a time, and may block. NULL: as on desktops.
    download: ?*const anyopaque = null,
};

/// How Rtest_expect_golden compares. NULL options: a tolerance of 2 per channel and no different pixel.
pub const RGoldenOptions = extern struct {
    /// Largest difference on one channel (0..255) for which two pixels are still the same.
    channel_tolerance: c_int = 0,
    /// Share of the pixels (0..1) that may differ while the images still match.
    max_diff_ratio: f32 = 0,
    /// R_TRUE: the golden of this OS and backend, "button.png" read as "button.macos-metal.png" (Rtest_get_platform_tag).
    per_platform: c_int = 0,
    /// Folder of the .actual.png and .diff.png written on a mismatch. NULL: beside the golden.
    output_directory: ?[*:0]const u8 = null,
};

/// What Rtest_expect_golden found.
pub const RGoldenResult = extern struct {
    status: RGoldenStatus = 0,
    /// Size of the capture, in pixels.
    width: c_int = 0,
    /// Size of the capture, in pixels.
    height: c_int = 0,
    /// Pixels farther from the golden than the tolerance.
    differing_pixels: c_int = 0,
    /// Largest difference found on one channel (0..255).
    max_channel_difference: c_int = 0,
    /// The golden that was read or written (with the platform tag). Valid until the next call.
    golden_path: ?[*:0]const u8 = null,
    /// One line that says what happened, for the log of the test. Valid until the next call.
    message: ?[*:0]const u8 = null,
};

/// Starts the library with default settings on the given backend.
/// The calling thread becomes the UI thread.
/// Returns: R_TRUE on success. On failure, see Rerror_get_last.
pub extern fn Rinit(backend: RBackend) c_int;
/// Starts the library with explicit settings.
/// desc Settings, or NULL for the defaults.
pub extern fn Rinit_ex(desc: ?*const RInitDesc) c_int;
/// Destroys every window, widget and resource, stops the worker and
/// render threads and releases the backend.
pub extern fn Rshutdown() void;
pub extern fn Ris_initialized() c_int;
/// Returns: The library version, e.g. "0.1.0".
pub extern fn Rget_version() ?[*:0]const u8;
/// Replaces the allocator of Raven with the functions of the
/// application (an engine allocator, a tracker...). NULL selects the
/// allocator of Raven again. Must be called before Rinit, and before any
/// other function that allocates. The functions are called from several
/// threads; alloc must return memory aligned for any type (16 bytes).
pub extern fn Rset_allocator(allocator: ?*const RAllocator) void;
/// Returns: An allocator that forwards to malloc, realloc and free of the C
/// runtime: Rset_allocator(Rallocator_get_system()) is how memory tools
/// that follow malloc (Valgrind, heap profilers) see the blocks of Raven.
/// The environment variable RAVEN_ALLOCATOR=system does the same without
/// recompiling, and it is the default in a build with AddressSanitizer.
pub extern fn Rallocator_get_system() ?*const RAllocator;
/// Memory from the allocator of Raven (or from the one given to
/// Rset_allocator), for the application: custom widgets, pixel buffers.
/// Aligned on 16 bytes. Never returns NULL: running out of memory is a
/// fatal error. Thread-safe.
pub extern fn Rmemory_alloc(size: usize) ?*anyopaque;
/// Resizes a block, keeping its content. A NULL block is allocated. Thread-safe.
pub extern fn Rmemory_realloc(ptr: ?*anyopaque, size: usize) ?*anyopaque;
/// Frees a block. NULL is ignored. Thread-safe.
pub extern fn Rmemory_free(ptr: ?*anyopaque) void;
/// What the library holds right now. Thread-safe.
pub extern fn Rmemory_get_stats(stats: ?*RMemoryStats) void;
/// Walks the whole heap of Raven and verifies its structure.
/// Returns: R_FALSE when it is corrupted (a buffer overrun wrote over a block
/// header). Slow: for tests and for hunting a bug. Thread-safe.
pub extern fn Rmemory_check() c_int;
/// Returns to the OS the regions of the heap that hold nothing. Thread-safe.
pub extern fn Rmemory_trim() void;
/// Produces one frame: processes the pending OS events without
/// waiting, runs the posted tasks and the timers, then lays out, paints and
/// submits every window that changed. A window in which nothing changed is
/// not drawn again, so the call is cheap when the UI is idle.
/// Returns: R_FALSE once Rquit was called or the last window is closed.
pub extern fn Rdraw_frame() c_int;
/// Same as Rdraw_frame, but first sleeps until there is something to
/// do: an OS event, a posted task, a timer, an animation, a pending redraw.
/// timeout_seconds Longest sleep. Negative sleeps without limit, 0
/// does not sleep.
pub extern fn Rwait_frame(timeout_seconds: f64) c_int;
/// Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe.
pub extern fn Rquit(exit_code: c_int) void;
/// Returns: The code given to Rquit, 0 when the last window was closed.
pub extern fn Rget_exit_code() c_int;
/// Returns: R_FALSE once Rquit was called or every window is closed.
pub extern fn Ris_running() c_int;
/// Processes the pending OS events without producing a frame.
/// Rdraw_frame does it already: only useful to keep the windows responsive
/// during a long operation.
pub extern fn Rpoll_events() void;
/// Sleeps until an OS event, a posted task, a timer or a pending
/// redraw, and processes the OS events. Rwait_frame does it already.
/// timeout_seconds Maximum wait. Negative waits without limit.
pub extern fn Rwait_events(timeout_seconds: f64) void;
pub extern fn Rset_frame_callback(callback: RFrameCallback, user_data: ?*anyopaque) void;
/// Returns: Seconds between the last two frames.
pub extern fn Rget_delta_time() f64;
/// Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe.
pub extern fn Rget_time() f64;
pub extern fn Rset_app_event_callback(callback: RAppEventCallback, user_data: ?*anyopaque) void;
/// Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background.
pub extern fn Ris_app_paused() c_int;
/// Handles an RAppEvent as if the system had sent it: for tests,
/// and for a host application (raven_host.h) that knows the lifecycle.
/// UI thread.
pub extern fn Rinject_app_event(event: RAppEvent) void;
/// Scale of the whole interface, on top of the one of the monitor
/// (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
pub extern fn Rset_ui_scale(scale: f32) void;
/// R_TRUE: every frame waits for the vertical synchronization of the
/// screen (no tearing, no wasted frames); R_FALSE: as fast as possible
/// (RInitDesc.disable_vsync at start). Takes effect at the next frame.
pub extern fn Rset_vsync(enabled: c_int) void;
pub extern fn Rget_vsync() c_int;
pub extern fn Rget_ui_scale() f32;
/// R_FALSE makes every change immediate: for users who ask for
/// reduced motion (Raccessibility_set_reduce_motion), and for tests that
/// read the state right after an input.
pub extern fn Rset_animations_enabled(enabled: c_int) void;
pub extern fn Rget_animations_enabled() c_int;
/// Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion.
pub extern fn Rset_animation_speed(speed: f32) void;
pub extern fn Rget_animation_speed() f32;
/// When positive, each frame advances the animations by exactly this
/// many seconds instead of the time really elapsed: frames rendered one by
/// one for a video or a screenshot, deterministic tests. 0 follows the clock.
pub extern fn Rset_animation_time_step(seconds: f64) void;
/// Queues a function to run on the UI thread during the next frame
/// and wakes Rwait_frame. Thread-safe: this is how worker threads touch the UI.
pub extern fn Rtask_post(task: RTaskCallback, user_data: ?*anyopaque) void;
/// Runs a function on a worker thread of the job system. Thread-safe.
pub extern fn Rtask_run_async(task: RTaskCallback, user_data: ?*anyopaque) void;
/// Splits [0, count) into ranges of at most `grain` items and runs them
/// on the worker threads and the calling thread. Returns when all are done.
pub extern fn Rparallel_for(count: u32, grain: u32, function: RParallelRangeCallback, user_data: ?*anyopaque) void;
/// Wakes Rwait_frame and Rwait_events from any thread.
pub extern fn Rwake_up() void;
pub extern fn Rget_worker_thread_count() c_int;
pub extern fn Ris_ui_thread() c_int;
/// Calls a function on the UI thread after `interval_seconds`.
/// repeat R_TRUE to fire repeatedly, R_FALSE to fire once and delete itself.
pub extern fn Rtimer_create(interval_seconds: f64, repeat: c_int, callback: RTimerCallback, user_data: ?*anyopaque) Rid;
pub extern fn Rtimer_destroy(timer: Rid) void;
pub extern fn Rtimer_is_valid(timer: Rid) c_int;
pub extern fn Raction_bind(name: ?[*:0]const u8, callback: RActionCallback, user_data: ?*anyopaque) void;
pub extern fn Raction_unbind(name: ?[*:0]const u8) void;
/// Fires an action as a widget would: the function bound to the
/// name is called, or the default handler. What a tool bar button, a
/// script or a test uses to do what a menu item does.
/// sender Passed to the function; R_INVALID_ID when there is none.
pub extern fn Raction_fire(name: ?[*:0]const u8, sender: Rid) void;
/// Receives every action that has no bound function and is not one of the built-in actions (e.g. a script bridge).
pub extern fn Raction_set_default_handler(callback: RActionCallback, user_data: ?*anyopaque) void;
pub extern fn Raction_bind_with_parameters(name: ?[*:0]const u8, signature: ?[*:0]const u8, callback: RActionParametersCallback, user_data: ?*anyopaque) c_int;
/// Returns: The widget whose event fired the action, R_INVALID_ID when a script calls it.
pub extern fn Raction_get_sender(context: ?*RActionContext) Rid;
pub extern fn Raction_get_name(context: ?*RActionContext) ?[*:0]const u8;
/// Returns: The number of arguments given: the parameters of the signature, fewer when an event gives fewer... never more.
pub extern fn Raction_get_argument_count(context: ?*RActionContext) c_int;
/// The arguments, by position from 0. A wrong index or type reports an error and gives 0, "" or R_FALSE.
pub extern fn Raction_get_number(context: ?*RActionContext, index: c_int) f64;
/// Returns: Valid until the function returns.
pub extern fn Raction_get_string(context: ?*RActionContext, index: c_int) ?[*:0]const u8;
pub extern fn Raction_get_bool(context: ?*RActionContext, index: c_int) c_int;
/// The value returned to the script; of the type of the signature (what is set last counts).
pub extern fn Raction_return_number(context: ?*RActionContext, value: f64) void;
pub extern fn Raction_return_string(context: ?*RActionContext, value: ?[*:0]const u8) void;
pub extern fn Raction_return_bool(context: ?*RActionContext, value: c_int) void;
/// The function failed: the script that called it stops with error
/// RS205 and this message (the application goes on; so does the next event).
pub extern fn Raction_fail(context: ?*RActionContext, message: ?[*:0]const u8) void;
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
pub extern fn Raction_set_builtins(enabled: c_int) void;
/// Returns: R_TRUE when the name is one of the built-in actions (Raction_set_builtins), whether they are on or not.
pub extern fn Raction_is_builtin(name: ?[*:0]const u8) c_int;
/// Opens an address with the program the user has for it: a web
/// page in the browser, a mailto: in the mail program, a file in its
/// application. Returns at once. On iOS and Android the system opens it
/// (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
/// and Raven must be initialized and this be called on the UI thread.
/// Returns: R_FALSE when the OS could not be asked (nothing tells whether
/// a program then really opened it).
pub extern fn Ropen_url(url: ?[*:0]const u8) c_int;
pub extern fn Rclipboard_set_text(text: ?[*:0]const u8) void;
/// Copies one content in two formats: `html` for the programs that
/// paste formatting (word processors, chat, mail) and `text` for the
/// others (editors, terminals). Each program takes the format it prefers.
/// Where the window system has no clipboard formats, or `html` is NULL,
/// it is Rclipboard_set_text(text).
pub extern fn Rclipboard_set_html(text: ?[*:0]const u8, html: ?[*:0]const u8) void;
/// Returns: The clipboard text, or "" when empty. Valid until the next call.
/// On iOS a read that does not follow a paste of the user (the Paste of a
/// menu, a button, Command-V) shows the system's question "Allow Paste?",
/// and on Android 12+ the system says that the application pasted: read it
/// when the user pastes, not to look at it. Android lets only the
/// application in front read it.
pub extern fn Rclipboard_get_text() ?[*:0]const u8;
/// Returns: R_TRUE when the clipboard holds text, without reading it (no
/// question of the system on iOS): to enable a Paste button.
pub extern fn Rclipboard_has_text() c_int;
/// Replaces what the clipboard holds with one content in several
/// formats (RDataItem): each program pastes the one it prefers.
/// Returns: R_TRUE when every format was put on the clipboard; R_FALSE when
/// some could not be (a window system that only takes text: X11 and
/// Wayland for now, where the text/plain item, if any, still is).
pub extern fn Rclipboard_set_data(items: ?*const RDataItem, count: c_int) c_int;
/// Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it.
pub extern fn Rclipboard_has_data(mime: ?[*:0]const u8) c_int;
/// What the clipboard holds in one format, converted from the
/// native one when needed (a bitmap given as image/png...).
/// Returns: The bytes, followed by a '\0' that `size` does not count, to
/// release with Rmemory_free; NULL when the clipboard does not hold it.
pub extern fn Rclipboard_get_data(mime: ?[*:0]const u8, size: ?*usize) ?[*:0]u8;
/// Copies a picture: RGBA8 pixels, straight alpha, rows `stride`
/// bytes apart (0: width * 4). It goes on the clipboard as image/png
/// (and as the bitmaps of the system), so that image editors, documents
/// and mail paste it.
/// Returns: R_FALSE when it could not be put there.
pub extern fn Rclipboard_set_image(rgba: ?[*]const u8, width: c_int, height: c_int, stride: c_int) c_int;
/// Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read.
pub extern fn Rclipboard_has_image() c_int;
/// The picture on the clipboard (copied from any program: PNG,
/// TIFF, a bitmap...), as tightly packed RGBA8 pixels, straight alpha.
/// Returns: The pixels, to release with Rpixels_free; NULL when there is
/// none (or no decoder: RAVEN_WITH_STB_IMAGE off).
pub extern fn Rclipboard_get_image(width: ?*c_int, height: ?*c_int) ?[*]u8;
/// Retrieves and clears the last recorded error.
/// detail   Optional output: human-readable description.
/// severity Optional output: severity of the error.
/// Returns: R_NO_ERROR when nothing was recorded.
pub extern fn Rerror_get_last(detail: ?*?[*:0]const u8, severity: ?*RSeverity) RError;
pub extern fn Rerror_to_string(error_: RError) ?[*:0]const u8;
pub extern fn Rseverity_to_string(severity: RSeverity) ?[*:0]const u8;
pub extern fn Rerror_set_callback(callback: RErrorCallback) void;
pub extern fn Rset_device_reset_callback(callback: RDeviceResetCallback, user_data: ?*anyopaque) void;
pub extern fn Rwindow_get_frame_stats(window: Rid, stats: ?*RFrameStats) void;
/// Opens a top-level window.
/// width,height Client size in logical units.
/// flags        Bitmask of RWindowFlags.
pub extern fn Rwindow_create(title: ?[*:0]const u8, width: c_int, height: c_int, flags: u32) Rid;
/// Closes a window and deletes its content widgets.
pub extern fn Rwindow_destroy(window: Rid) void;
pub extern fn Rwindow_is_valid(window: Rid) c_int;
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
pub extern fn Rwindow_get_count() c_int;
/// Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the
/// order they were created; R_INVALID_ID out of range. Destroying a window
/// moves the ones after it down, and takes the windows it owns with it:
/// to destroy several, read the handles first, then destroy the ones that
/// are still valid (Rwindow_is_valid).
pub extern fn Rwindow_get_at(index: c_int) Rid;
/// Sets the root widget of the window. The window takes ownership of
/// the widget; the previous content is deleted.
pub extern fn Rwindow_set_content(window: Rid, widget: Rid) void;
pub extern fn Rwindow_get_content(window: Rid) Rid;
pub extern fn Rwindow_set_title(window: Rid, title: ?[*:0]const u8) void;
pub extern fn Rwindow_get_title(window: Rid) ?[*:0]const u8;
pub extern fn Rwindow_set_size(window: Rid, width: c_int, height: c_int) void;
pub extern fn Rwindow_get_size(window: Rid, width: ?*c_int, height: ?*c_int) void;
/// The part of the window the system covers (status bar, notch,
/// home indicator, navigation bar), in logical units. The content of the
/// window is laid out inside it already. All 0 on desktop.
pub extern fn Rwindow_get_safe_area(window: Rid, insets: ?*RInsets) void;
/// The part of the window the on-screen keyboard covers (only
/// `bottom` is set), in logical units; 0 when it is hidden or there is
/// none (desktop). The content is laid out above it already, and the
/// field that has the focus is scrolled into view above it, by the
/// ScrollBoxes that hold it, when the keyboard comes or changes height,
/// when the window turns, and when another field takes the focus.
pub extern fn Rwindow_get_keyboard_area(window: Rid, insets: ?*RInsets) void;
/// Called when the on-screen keyboard appears, changes height or goes away (mobile). NULL removes it.
pub extern fn Rwindow_set_keyboard_callback(window: Rid, callback: RKeyboardCallback, user_data: ?*anyopaque) void;
/// No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away.
pub extern fn Rwindow_clear_focus(window: Rid) void;
pub extern fn Rwindow_set_back_callback(window: Rid, callback: RBackCallback, user_data: ?*anyopaque) void;
/// R_TRUE while the application has somewhere to go back to (a page
/// under the one shown). Android 13 and later ask for Back only while the
/// window wants it (predictive back): at the root page the system handles
/// Back itself and animates back to the home screen. Default R_FALSE.
pub extern fn Rwindow_set_back_enabled(window: Rid, enabled: c_int) void;
/// Returns: R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so.
pub extern fn Rwindow_wants_back(window: Rid) c_int;
pub extern fn Rwindow_set_min_size(window: Rid, width: c_int, height: c_int) void;
pub extern fn Rwindow_set_position(window: Rid, x: c_int, y: c_int) void;
pub extern fn Rwindow_get_position(window: Rid, x: ?*c_int, y: ?*c_int) void;
/// Size of the drawable area in pixels.
pub extern fn Rwindow_get_framebuffer_size(window: Rid, width: ?*c_int, height: ?*c_int) void;
/// Returns: Pixels per logical unit (monitor scale x global UI scale).
pub extern fn Rwindow_get_scale(window: Rid) f32;
pub extern fn Rwindow_show(window: Rid) void;
pub extern fn Rwindow_hide(window: Rid) void;
/// Shows the window in front of the others with the keyboard, and
/// makes the application the active one. Rwindow_show alone does not take
/// the keyboard from another application (a prompt that appears while the
/// user types elsewhere); this is for a window the user just asked for (a
/// card opened from a tray icon). Where the system has no such request,
/// the same as Rwindow_show.
pub extern fn Rwindow_focus(window: Rid) void;
pub extern fn Rwindow_maximize(window: Rid) void;
pub extern fn Rwindow_minimize(window: Rid) void;
pub extern fn Rwindow_restore(window: Rid) void;
pub extern fn Rwindow_is_maximized(window: Rid) c_int;
pub extern fn Rwindow_is_minimized(window: Rid) c_int;
/// Returns: R_TRUE while the window is the one the user is working in.
pub extern fn Rwindow_is_active(window: Rid) c_int;
/// Asks to close the window, as the close button of its title bar
/// does: the close callback is asked first and may refuse.
pub extern fn Rwindow_close(window: Rid) void;
/// Custom headers. Call these from a mouse-down handler, while the left
/// button is held: the window follows the pointer until the button is
/// released (the widget does not receive the release). A
/// R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
/// it by themselves.
pub extern fn Rwindow_begin_move(window: Rid) void;
pub extern fn Rwindow_begin_resize(window: Rid, edge: RWindowEdge) void;
/// Icon of the window (title bar, task bar), from tightly packed
/// RGBA8 pixels; NULL goes back to the default: on Windows the first icon
/// of the executable, when it has one. Windows and X11.
pub extern fn Rwindow_set_icon(window: Rid, rgba: ?[*]const u8, width: c_int, height: c_int) void;
pub extern fn Rwindow_set_clear_color(window: Rid, r: f32, g: f32, b: f32, a: f32) void;
/// Image drawn behind the content, scaled to cover the window:
/// what the glass of a glass theme looks through. R_INVALID_ID removes it.
pub extern fn Rwindow_set_background(window: Rid, texture: Rid) void;
/// Chooses what shows behind a window created with
/// R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
/// R_BACKDROP_NONE the window is not cleared with its color and the
/// wallpaper of the theme is not drawn: only what the widgets draw hides
/// the screen. In XML: <Window Backdrop="Blur">.
/// Returns: R_TRUE when the window system does it; R_FALSE (the window
/// then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
pub extern fn Rwindow_set_backdrop(window: Rid, backdrop: RBackdrop) c_int;
pub extern fn Rwindow_get_backdrop(window: Rid) RBackdrop;
/// Gives the window a theme of its own, by name ("Dark",
/// "WindowsLight", or a theme of Rtheme_load): everything inside it (its
/// content, its island, its menus, lists and dialogs, its background) is
/// drawn with that theme, while the other windows keep the one of the
/// application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
/// In XML: <Window Theme="...">.
/// name NULL or "": the theme of the application again.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
pub extern fn Rwindow_set_theme(window: Rid, name: ?[*:0]const u8) c_int;
/// Returns: Name of the theme the window is drawn with (the one of the application when it has none of its own).
pub extern fn Rwindow_get_theme(window: Rid) ?[*:0]const u8;
/// Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme).
pub extern fn Rwindow_has_own_theme(window: Rid) c_int;
/// Opacity of the whole window, its frame included, from 0 to 1:
/// a window that fades, a tool that lets what is under it show.
/// Returns: R_FALSE when the window system cannot do it.
pub extern fn Rwindow_set_opacity(window: Rid, opacity: f32) c_int;
pub extern fn Rwindow_get_opacity(window: Rid) f32;
/// Keeps the window above the other windows (splash screens, tools).
/// Returns: R_FALSE when the window system cannot do it.
pub extern fn Rwindow_set_topmost(window: Rid, topmost: c_int) c_int;
/// Gives the window an owner (a tool window or an inspector of the
/// main window): it stays above its owner, has no button of its own in the
/// taskbar, is minimized and restored with it (where the window system
/// does it: Windows, X11), and is destroyed with it (everywhere: Raven
/// destroys the windows a window owns before the window). R_INVALID_ID
/// gives the window back its independence.
/// Returns: R_FALSE when the window system cannot keep the window with its
/// owner (it is still destroyed with it), or when the owner is not valid
/// or is owned by the window (nothing is changed then).
pub extern fn Rwindow_set_owner(window: Rid, owner: Rid) c_int;
/// Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID.
pub extern fn Rwindow_get_owner(window: Rid) Rid;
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
pub extern fn Rwindow_set_picture_in_picture(window: Rid, enabled: c_int) c_int;
pub extern fn Rwindow_is_picture_in_picture(window: Rid) c_int;
/// Size (logical units) and corner of the window in picture in
/// picture, for the next time it goes in (now, when it is in). 0, 0 (the
/// default): 320 wide, with the proportions the content has when it goes
/// in. The proportions of width / height are kept while the user resizes.
pub extern fn Rwindow_set_picture_in_picture_layout(window: Rid, width: c_int, height: c_int, corner: RPictureInPictureCorner) void;
/// Centers the window on the work area of its monitor (no task bar).
pub extern fn Rwindow_center(window: Rid) void;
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
pub extern fn Rwindow_set_inspector(window: Rid, shown: c_int) void;
pub extern fn Rwindow_is_inspector_shown(window: Rid) c_int;
/// Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden.
pub extern fn Rwindow_get_inspector(window: Rid) Rid;
/// Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML).
pub extern fn Rwindow_is_splash_screen(window: Rid) c_int;
/// Asks for a new frame even if no widget changed. Thread-safe.
pub extern fn Rwindow_request_redraw(window: Rid) void;
/// R_TRUE redraws the window every frame (games, live viewports).
pub extern fn Rwindow_set_continuous_redraw(window: Rid, enabled: c_int) void;
pub extern fn Rwindow_set_close_callback(window: Rid, callback: RWindowCloseCallback, user_data: ?*anyopaque) void;
pub extern fn Rwindow_set_resize_callback(window: Rid, callback: RWindowResizeCallback, user_data: ?*anyopaque) void;
/// Takes what is dropped on the window from other applications,
/// where no widget takes it (Rwidget_set_drop_callback). NULL removes it.
pub extern fn Rwindow_set_drop_callback(window: Rid, callback: RDropCallback, user_data: ?*anyopaque) void;
/// During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
/// in target-local logical units (window-local for a window callback).
/// Clipped to the target; zero width or height hides it without refusing
/// the drop. Each callback starts with the default highlight again.
/// Dimensions must be finite and nonnegative; coordinates must be finite.
pub extern fn Rdrop_set_highlight_rect(x: f32, y: f32, width: f32, height: f32) void;
pub extern fn Rwindow_set_user_handle(window: Rid, handle: ?*anyopaque) void;
pub extern fn Rwindow_get_user_handle(window: Rid) ?*anyopaque;
/// Fills `native` with the OS handles of the window.
pub extern fn Rwindow_get_native_handle(window: Rid, native: ?*RNativeWindow) c_int;
/// Reads back the last rendered frame as tightly packed RGBA8 pixels.
/// Blocks until the frame is rendered. Free the result with Rpixels_free.
/// The alpha is 255, except for a window that is seen through
/// (R_WINDOW_TRANSPARENT): its pixels are then premultiplied by their
/// alpha, as the window system receives them.
/// Returns: NULL when the backend cannot capture.
pub extern fn Rwindow_capture(window: Rid, width: ?*c_int, height: ?*c_int) ?[*]u8;
/// Widget that has the keyboard focus in the window, or R_INVALID_ID.
pub extern fn Rwindow_get_focused_widget(window: Rid) Rid;
/// Deepest widget under the cursor, or R_INVALID_ID.
pub extern fn Rwindow_get_hovered_widget(window: Rid) Rid;
pub extern fn Rwindow_get_mouse_position(window: Rid, x: ?*f32, y: ?*f32) void;
/// Inject input as if it came from the OS. Positions are in logical units.
/// Useful for automated tests, replays and when Raven is driven by a host
/// application.
pub extern fn Rwindow_inject_mouse_move(window: Rid, x: f32, y: f32) void;
pub extern fn Rwindow_inject_mouse_button(window: Rid, button: RMouseButton, pressed: c_int) void;
pub extern fn Rwindow_inject_mouse_wheel(window: Rid, wheel_x: f32, wheel_y: f32) void;
pub extern fn Rwindow_inject_key(window: Rid, key: RKey, pressed: c_int, modifiers: u32) void;
pub extern fn Rwindow_inject_text(window: Rid, text: ?[*:0]const u8) void;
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
pub extern fn Rwindow_inject_composition(window: Rid, text: ?[*:0]const u8, selection_start: c_int, selection_end: c_int) void;
/// A drag from another application moves over the window
/// (`inside` R_TRUE) or leaves it.
/// Returns: R_TRUE when a drop at this position would be accepted.
pub extern fn Rwindow_inject_drag(window: Rid, x: f32, y: f32, inside: c_int) c_int;
/// Drops files and / or text at a position. Returns R_TRUE when a target took them.
pub extern fn Rwindow_inject_drop(window: Rid, x: f32, y: f32, paths: ?[*]const ?[*:0]const u8, path_count: c_int, text: ?[*:0]const u8) c_int;
/// The end of the drag out of the window that the window system
/// holds (Rdrag_begin_external), as it reports it: `operation` is what the
/// target did (an RDragOperation). Returns R_FALSE when no such drag is in
/// progress.
pub extern fn Rwindow_inject_drag_end(window: Rid, operation: RDragOperation) c_int;
/// Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it.
pub extern fn Rwindow_inject_back(window: Rid) c_int;
/// R_TRUE while the key is held down in the window (cleared when the window loses the keyboard).
pub extern fn Rwindow_is_key_down(window: Rid, key: RKey) c_int;
/// R_TRUE while the mouse button is held down over (or captured by) the window.
pub extern fn Rwindow_is_mouse_button_down(window: Rid, button: RMouseButton) c_int;
/// Modifiers (RModifier) of the last input event.
pub extern fn Rwindow_get_modifiers(window: Rid) u32;
/// R_TRUE while the pointer is over the client area.
pub extern fn Rwindow_is_mouse_inside(window: Rid) c_int;
/// R_TRUE when the keyboard focus is in a text input, spin box or text editor.
pub extern fn Rwindow_wants_text_input(window: Rid) c_int;
/// The kind of the focused text input; R_FALSE when there is none.
pub extern fn Rwindow_get_text_input_info(window: Rid, info: ?*RTextInputInfo) c_int;
/// Its text (UTF-8), valid until it changes; NULL when there is none.
pub extern fn Rwindow_get_text_input_text(window: Rid) ?[*:0]const u8;
/// Its selection: start == end is the caret. R_FALSE when there is none.
pub extern fn Rwindow_get_text_input_selection(window: Rid, start: ?*c_int, end: ?*c_int) c_int;
/// Selects bytes [start, end) of it (end before start puts the caret at end).
pub extern fn Rwindow_set_text_input_selection(window: Rid, start: c_int, end: c_int) c_int;
/// Replaces bytes [start, end) of it with `text` and puts the caret
/// after it, as typing would (the changed callback runs; MaxLength
/// applies). R_FALSE when there is none or it is read-only.
pub extern fn Rwindow_replace_text_input(window: Rid, start: c_int, end: c_int, text: ?[*:0]const u8) c_int;
/// The composition of the input method in progress (UTF-8, valid
/// until it changes) and its selection in bytes; NULL when there is none.
/// Any output pointer may be NULL.
pub extern fn Rwindow_get_text_composition(window: Rid, selection_start: ?*c_int, selection_end: ?*c_int) ?[*:0]const u8;
/// R_TRUE while a menu, list or dialog is open over the window.
pub extern fn Rwindow_has_popup(window: Rid) c_int;
/// Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
/// Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
/// outputs when there is no visible editable caret, the window is inactive, or focus changed
/// since painting. Any output pointer may be NULL. While an input method
/// composes, it is the caret inside the composition: where its candidate
/// window goes.
pub extern fn Rwindow_get_text_input_rect(window: Rid, x: ?*c_int, y: ?*c_int, width: ?*c_int, height: ?*c_int) c_int;
/// Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top.
pub extern fn Rwindow_get_popup_count(window: Rid) c_int;
/// Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range.
pub extern fn Rwindow_get_popup(window: Rid, index: c_int) Rid;
/// R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE.
pub extern fn Rwindow_set_tab_navigation(window: Rid, enabled: c_int) void;
pub extern fn Rwindow_set_event_hook(window: Rid, hook: RWindowEventHook, user_data: ?*anyopaque) void;
/// Starts dragging `data` from `source` (call it while a mouse button
/// is held, typically from a mouse-move event once the pointer has moved
/// a few units). Until the button is released, the widgets with a drop
/// callback (Rwidget_set_drop_callback) under the pointer receive
/// R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
/// `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
/// refuses the drop there. Escape cancels. `label` follows the pointer.
/// Returns: R_FALSE when the widget is not in a window.
pub extern fn Rdrag_begin(source: Rid, type_: ?[*:0]const u8, data: ?[*:0]const u8, label: ?[*:0]const u8) c_int;
/// R_TRUE while a drag started by Rdrag_begin is in progress in the window.
pub extern fn Rdrag_is_active(window: Rid) c_int;
/// Type of the drag in progress, or NULL.
pub extern fn Rdrag_get_type(window: Rid) ?[*:0]const u8;
/// Data of the drag in progress, or NULL.
pub extern fn Rdrag_get_data(window: Rid) ?[*:0]const u8;
/// Ends the drag in progress without dropping (the target receives R_DROP_LEAVE).
pub extern fn Rdrag_cancel(window: Rid) void;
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
pub extern fn Rdrag_begin_external(source: Rid, items: ?*const RDataItem, count: c_int, operations: u32, callback: RDragFinishedCallback, user_data: ?*anyopaque) c_int;
/// The picture that follows the pointer during the drag given by
/// Rdrag_begin_external (RGBA8 pixels, straight alpha, tightly packed,
/// copied), held by the pointer at its center. Call it right after
/// Rdrag_begin_external. Without it the system chooses: the picture
/// dragged, the icons of the files, or a generic one.
pub extern fn Rdrag_set_image(rgba: ?[*]const u8, width: c_int, height: c_int) void;
/// R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external).
pub extern fn Rdrag_external_supported() c_int;
/// R_TRUE from Rdrag_begin_external until its callback was called.
pub extern fn Rdrag_external_is_active() c_int;
pub extern fn Rwindow_register_shortcut(window: Rid, key: RKey, modifiers: u32, action: ?[*:0]const u8) void;
pub extern fn Rwindow_unregister_shortcut(window: Rid, key: RKey, modifiers: u32) void;
/// The name of the application, as a reverse domain name
/// ("com.example.notes"): the folder of its remembered state. May be
/// called before Rinit. Without it, RInitDesc::app_name is used, else
/// "raven". Characters other than letters, digits, '.', '-' and '_'
/// become '_'.
pub extern fn Rapp_set_id(id: ?[*:0]const u8) void;
/// Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven".
pub extern fn Rapp_get_id() ?[*:0]const u8;
/// Remembers the window under `key` (several windows take
/// different keys): what was saved under that key is put back now, the
/// size and place at once and the state of the widgets at the next
/// layout, then the window is saved as it changes. NULL stops remembering
/// it (what was saved stays). To see no jump from the default size,
/// create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
/// (XML does that for Remember="key").
pub extern fn Rwindow_set_remember(window: Rid, key: ?[*:0]const u8) void;
/// Returns: The key given to Rwindow_set_remember, or NULL.
pub extern fn Rwindow_get_remember(window: Rid) ?[*:0]const u8;
/// Saves the window and its widgets now and writes the file.
/// Returns: R_FALSE when the window is not remembered or the file cannot be written.
pub extern fn Rwindow_save_state(window: Rid) c_int;
/// Puts back what was saved for the window now (its widgets
/// included): after the application has built content that was not there
/// at Rwindow_set_remember. Returns: R_FALSE when nothing was saved for it.
pub extern fn Rwindow_restore_state(window: Rid) c_int;
/// Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT.
pub extern fn Rwidget_set_remember(widget: Rid, mode: RRemember) void;
pub extern fn Rwidget_get_remember(widget: Rid) RRemember;
/// Keeps a value of the application in the same file (the last
/// file opened, a choice of the user): it is there at the next launch.
/// NULL removes it. Written with the rest (Rstate_save to write now).
pub extern fn Rstate_set_string(key: ?[*:0]const u8, value: ?[*:0]const u8) void;
/// Returns: The value kept under `key`, or `fallback`. Valid until that value changes.
pub extern fn Rstate_get_string(key: ?[*:0]const u8, fallback: ?[*:0]const u8) ?[*:0]const u8;
/// Forgets everything remembered (windows, widgets and values); the
/// file is emptied at the next save. A window still remembered is saved
/// again when it changes or closes: Rwindow_set_remember(window, NULL)
/// first for a next launch that starts from the defaults.
pub extern fn Rstate_clear() void;
/// Writes what changed now. Returns: R_FALSE when the file cannot be written.
pub extern fn Rstate_save() c_int;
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
pub extern fn Rstate_set_path(path: ?[*:0]const u8) void;
/// Returns: The file of the remembered state (it may not exist yet).
pub extern fn Rstate_get_path() ?[*:0]const u8;
/// Seconds a change has to settle before it is written. Default: 1.
pub extern fn Rstate_set_save_delay(seconds: f64) void;
/// The settings every window follows, unless it has its own.
pub extern fn Rtouch_get_settings(settings: ?*RTouchSettings) void;
/// Changes them; NULL puts back the defaults.
pub extern fn Rtouch_set_settings(settings: ?*const RTouchSettings) void;
/// The defaults, to start from.
pub extern fn Rtouch_get_default_settings(settings: ?*RTouchSettings) void;
/// Settings of one window; NULL: it follows Rtouch_set_settings again.
pub extern fn Rwindow_set_touch_settings(window: Rid, settings: ?*const RTouchSettings) void;
/// The settings the window follows (its own, or those of the application).
pub extern fn Rwindow_get_touch_settings(window: Rid, settings: ?*RTouchSettings) void;
/// What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says).
pub extern fn Rwidget_set_touch_mode(widget: Rid, mode: RTouchMode) void;
pub extern fn Rwidget_get_touch_mode(widget: Rid) RTouchMode;
/// R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE).
pub extern fn Rwidget_set_touch_gestures(widget: Rid, enabled: c_int) void;
pub extern fn Rwidget_get_touch_gestures(widget: Rid) c_int;
/// R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE).
pub extern fn Rwidget_set_pen_mouse(widget: Rid, enabled: c_int) void;
pub extern fn Rwidget_get_pen_mouse(widget: Rid) c_int;
pub extern fn Rwidget_set_touch_callback(widget: Rid, callback: RTouchCallback, user_data: ?*anyopaque) void;
pub extern fn Rwidget_set_pen_callback(widget: Rid, callback: RPenCallback, user_data: ?*anyopaque) void;
pub extern fn Rwidget_set_gesture_callback(widget: Rid, callback: RGestureCallback, user_data: ?*anyopaque) void;
/// Fingers on the window now.
pub extern fn Rwindow_get_touch_count(window: Rid) c_int;
/// R_TRUE while a pen is near the screen over the window.
pub extern fn Rwindow_is_pen_in_range(window: Rid) c_int;
/// R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger).
pub extern fn Rwindow_is_touch_active(window: Rid) c_int;
/// A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`.
pub extern fn Rwindow_inject_touch(window: Rid, id: c_int, phase: RTouchPhase, x: f32, y: f32) void;
/// A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton.
pub extern fn Rwindow_inject_pen(window: Rid, phase: RPenPhase, x: f32, y: f32, pressure: f32, tilt_x: f32, tilt_y: f32, buttons: u32, eraser: c_int) void;
/// A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
/// R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
/// and `rotation_delta` (degrees, clockwise) what changed since the previous
/// event, `pan_x`, `pan_y` how far the fingers moved since then.
pub extern fn Rwindow_inject_trackpad_gesture(window: Rid, kind: RGestureKind, phase: RGesturePhase, x: f32, y: f32, scale_delta: f32, rotation_delta: f32, pan_x: f32, pan_y: f32, fingers: c_int) void;
/// Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
/// (logical units), the content following them. Sent as a precise wheel
/// (REvent::wheel_precise) at the pointer.
pub extern fn Rwindow_inject_trackpad_scroll(window: Rid, dx: f32, dy: f32) void;
/// The fingers that scrolled left the trackpad, on a system that
/// leaves the inertia to the application (Wayland): flicked content keeps
/// going (Touch.Inertia).
pub extern fn Rwindow_inject_trackpad_scroll_end(window: Rid) void;
/// Advances the inertia of flicked content by `seconds` at once,
/// and fires a long press that is due, without waiting (tests).
pub extern fn Rwindow_advance_touch(window: Rid, seconds: f64) void;
/// Changes the look of the application. The theme file in use, if
/// it names no look of its own, is laid again over the new one; colors
/// and metrics changed with Rtheme_set_... are lost; what was given to
/// widgets (Rwidget_set_color...) is kept.
///
///   Rlook_set(R_LOOK_NATIVE_LIGHT);   the look of the platform, light
///
/// Theme files that name no look (no Look attribute) follow it too, so a
/// part of a window given one (Theme="paper.xml") changes with it.
pub extern fn Rlook_set(look: RLook) void;
/// The look given to Rlook_set (R_LOOK_RAVEN_DARK at start).
pub extern fn Rlook_get() RLook;
/// @deprecated Rlook_set: a built-in theme is a look of Raven.
pub extern fn Rtheme_apply(theme: RTheme) void;
pub extern fn Rtheme_set_color(role: RColorRole, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rtheme_get_color(role: RColorRole, r: ?*f32, g: ?*f32, b: ?*f32, a: ?*f32) void;
/// Changes a size of the theme in use. It lasts until the look or
/// the theme is chosen again (Rlook_set, Rtheme_use), but not through a
/// switch between light and dark made by Rtheme_follow_system.
pub extern fn Rtheme_set_metric(metric: RMetric, value: f32) void;
pub extern fn Rtheme_get_metric(metric: RMetric) f32;
/// Material of every widget that was not given one with
/// Rwidget_set_material. Rtheme_apply sets it: solid for the flat
/// themes, frosted glass for the glass themes.
pub extern fn Rtheme_set_material(material: RMaterial) void;
pub extern fn Rtheme_get_material() RMaterial;
/// Font used by widgets that have no font of their own.
pub extern fn Rtheme_set_font(font: Rid) void;
pub extern fn Rtheme_get_font() Rid;
/// Sets the accent color and everything that follows from it: its
/// hovered and pressed shades, the focus outline, the selection, the links.
pub extern fn Rtheme_set_accent(r: f32, g: f32, b: f32) void;
/// Tells whether the theme is a dark one. It decides the tint of
/// the glass, the colors of the code and which wallpaper the glass themes
/// use. Rtheme_apply and the theme files set it.
pub extern fn Rtheme_set_dark(dark: c_int) void;
/// R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform does not tell (desktop today).
pub extern fn Rtheme_get_system_dark() c_int;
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
pub extern fn Rtheme_follow_system(enabled: c_int) void;
pub extern fn Rtheme_is_dark() c_int;
/// Image drawn behind the content of the windows that have no
/// background of their own, or R_INVALID_ID for none (the window color).
pub extern fn Rtheme_set_wallpaper(texture: Rid) void;
pub extern fn Rtheme_get_wallpaper() Rid;
/// Gives a color to the widgets of a type and / or of a class,
/// instead of the color of the theme.
/// widget      Tag of a type of widget ("Button"), or NULL for every type.
/// style_class A class (Rwidget_set_class, Class="..."), or NULL
///                    for the widgets of the type whatever their classes.
///
/// When several styles give the same value to a widget, the one with a
/// type and a class wins over the one with a class, which wins over the
/// one with a type; between equals, the last one set wins.
pub extern fn Rtheme_set_style_color(widget: ?[*:0]const u8, style_class: ?[*:0]const u8, role: RColorRole, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rtheme_set_style_metric(widget: ?[*:0]const u8, style_class: ?[*:0]const u8, metric: RMetric, value: f32) void;
/// R_MATERIAL_DEFAULT removes the material of the style.
pub extern fn Rtheme_set_style_material(widget: ?[*:0]const u8, style_class: ?[*:0]const u8, material: RMaterial) void;
/// Removes every style of the theme. Rtheme_apply and Rtheme_use do it too.
pub extern fn Rtheme_clear_styles() void;
/// Reads a theme file and keeps the theme under its name (the Name
/// attribute, else the name of the file). It does not change the theme in
/// use unless a theme of that name is the one in use.
///
/// The file is watched like the interface files (Rxml_set_live_reload):
/// saving it updates every widget that uses the theme.
/// Returns: The name of the theme, valid until Rshutdown, or NULL after
/// reporting an error.
pub extern fn Rtheme_load(path: ?[*:0]const u8) ?[*:0]const u8;
/// Same, from a text. `size` may be 0 for a null-terminated text.
pub extern fn Rtheme_load_from_memory(xml: ?[*:0]const u8, size: usize) ?[*:0]const u8;
/// Makes a named theme the theme of the application: a theme
/// given by Rtheme_load (laid over the look in use when it names no
/// look), or the name of a look ("WindowsLight", "RavenDark"; the old
/// "Dark", "Light", "GlassDark"... too), which is then Rlook_set.
/// Values changed with Rtheme_set_... are lost.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
pub extern fn Rtheme_use(name: ?[*:0]const u8) c_int;
/// Name of the theme in use ("Dark" at start).
pub extern fn Rtheme_get_name() ?[*:0]const u8;
/// Number of named themes, the four built-in ones included.
pub extern fn Rtheme_get_count() c_int;
/// Name of the index-th one, or NULL.
pub extern fn Rtheme_get_name_at(index: c_int) ?[*:0]const u8;
/// Writes the theme in use, with every change made since it was
/// applied, as a theme file.
/// name Name given to the theme in the file; NULL keeps the current one.
pub extern fn Rtheme_save(path: ?[*:0]const u8, name: ?[*:0]const u8) c_int;
/// Creates a font from the content of a .ttf / .otf file.
/// The buffer is copied. Glyphs are rasterized on demand, at the exact
/// pixel size needed by each window scale, into a shared atlas.
/// Returns: R_INVALID_ID on failure.
pub extern fn Rfont_create(data: ?[*:0]const u8, data_size: usize) Rid;
pub extern fn Rfont_create_from_file(path: ?[*:0]const u8) Rid;
pub extern fn Rfont_destroy(font: Rid) void;
pub extern fn Rfont_is_valid(font: Rid) c_int;
/// Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A).
pub extern fn Rfont_get_default() Rid;
/// Returns: The fixed-width font embedded in the library (Roboto Mono, same
/// characters), used by default by the text editors. In XML: Font="monospace".
pub extern fn Rfont_get_monospace() Rid;
/// Font used for the characters missing from `font` (symbols, icons,
/// other scripts). Fallbacks can be chained.
pub extern fn Rfont_set_fallback(font: Rid, fallback: Rid) void;
/// Gives a font the font to use for one of its styles: the bold
/// file of the same family, its italic file. Formatted text (Markdown
/// labels, the Markdown of the text editor) uses them.
///
/// A font that was given none still has the three styles: Raven draws
/// its glyphs thicker for bold and slanted for italic, keeping their
/// advances, so that text does not move when its style changes.
/// variant R_INVALID_ID goes back to the style Raven derives.
pub extern fn Rfont_set_variant(font: Rid, style: RFontStyle, variant: Rid) void;
/// Returns: The font drawn for a style of `font`: the one given with
/// Rfont_set_variant, else the one Raven derives from it (made on first
/// use; it lives as long as `font` and cannot be deleted by itself).
/// Usable wherever a font is: Rlabel_set_font, Rdraw_text...
pub extern fn Rfont_get_variant(font: Rid, style: RFontStyle) Rid;
/// Measures a UTF-8 string, in logical units, at scale 1.
/// font R_INVALID_ID uses the theme font.
/// size Font size; 0 uses R_METRIC_FONT_SIZE.
pub extern fn Rfont_measure_text(font: Rid, size: f32, text: ?[*:0]const u8, width: ?*f32, height: ?*f32) void;
/// Creates a texture from the content of an image file (PNG, JPEG,
/// BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
/// animated GIF or APNG keeps its frames: an Image showing it plays them.
/// Returns: R_INVALID_ID on failure.
pub extern fn Rtexture_create(data: ?[*:0]const u8, data_size: usize) Rid;
/// Same as Rtexture_create, decoded on a worker thread. The handle
/// is usable at once; widgets showing it draw nothing until it is ready.
/// The buffer is copied.
pub extern fn Rtexture_create_async(data: ?[*:0]const u8, data_size: usize) Rid;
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
pub extern fn Rtexture_create_from_svg(svg: ?[*:0]const u8, svg_size: usize, scale: f32) Rid;
/// R_TRUE when the texture is an SVG painted only in currentColor:
/// white where it is painted, tinted with the color of the text by the
/// widgets that show it (see Rtexture_create_from_svg).
pub extern fn Rtexture_uses_current_color(texture: Rid) c_int;
/// Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise.
pub extern fn Rtexture_get_density(texture: Rid) f32;
pub extern fn Rtexture_create_from_file(path: ?[*:0]const u8) Rid;
/// Reads and decodes the file on a worker thread.
pub extern fn Rtexture_create_from_file_async(path: ?[*:0]const u8) Rid;
/// Downloads an http:// or https:// image and decodes it on a worker
/// thread, as an Image whose Source is a URL does. The handle is usable at
/// once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
/// a texture that could not be downloaded is ready with a size of 0, and the
/// failure is reported as a warning). Desktops download with WinHTTP or
/// `curl`; iOS and Android through their platform. Android needs the INTERNET
/// permission in the manifest; iOS refuses http:// unless Info.plist allows
/// it (App Transport Security). Up to 32 MiB.
pub extern fn Rtexture_create_from_url_async(url: ?[*:0]const u8) Rid;
/// Creates a texture from tightly packed RGBA8 pixels (straight alpha). Its filter is R_FILTER_LINEAR.
pub extern fn Rtexture_create_from_pixels(rgba: ?[*]const u8, width: c_int, height: c_int) Rid;
/// Replaces the pixels of a texture. The size may change. Use it to
/// show frames produced on the CPU or read back from another renderer.
pub extern fn Rtexture_update(texture: Rid, rgba: ?[*]const u8, width: c_int, height: c_int) void;
/// Decodes an image file held in memory (PNG, JPEG, BMP, TGA) into
/// tightly packed RGBA8 pixels, without making a texture: for pictures
/// that arrive one after the other and go to Rtexture_update. Thread-safe,
/// so that the decoding can be done away from the UI thread.
/// Returns: The pixels, to release with Rpixels_free; NULL when the data
/// is not an image Raven can read.
pub extern fn Rimage_decode(data: ?*const anyopaque, data_size: usize, width: ?*c_int, height: ?*c_int) ?[*]u8;
/// Reads what an image file in memory holds without keeping its
/// pixels: its size, its frames (1 for a still image, more for an animated
/// GIF or APNG) and how many times it plays (0: forever). Thread-safe.
/// Each pointer may be NULL.
/// Returns: R_FALSE when the data is not an image Raven can read.
pub extern fn Rimage_decode_info(data: ?*const anyopaque, data_size: usize, width: ?*c_int, height: ?*c_int, frame_count: ?*c_int, loop_count: ?*c_int) c_int;
/// Decodes one frame of an animated GIF or APNG into tightly packed
/// RGBA8 pixels, composed as it is shown (the frames before it drawn and
/// disposed of). Frame 0 of a still image is the image. Thread-safe.
/// delay Receives the seconds the frame is shown (0 for a still image); may be NULL.
/// Returns: The pixels, to release with Rpixels_free; NULL when the frame does not exist.
pub extern fn Rimage_decode_frame(data: ?*const anyopaque, data_size: usize, frame: c_int, width: ?*c_int, height: ?*c_int, delay: ?*f64) ?[*]u8;
/// Releases pixels returned by Raven (Rimage_decode, Rwindow_capture). Thread-safe.
pub extern fn Rpixels_free(pixels: ?[*]u8) void;
/// Encodes tightly packed RGBA8 pixels (what Rwindow_capture
/// returns) as a PNG file in memory. Thread-safe.
/// size Receives the number of bytes.
/// Returns: The bytes of the file, to release with Rpixels_free; NULL when
/// there are no pixels.
pub extern fn Rimage_encode_png(rgba: ?[*]const u8, width: c_int, height: c_int, size: ?*usize) ?[*]u8;
/// Writes tightly packed RGBA8 pixels to a PNG file: a screenshot
/// of Rwindow_capture, a picture made by the application. Thread-safe.
/// Returns: R_FALSE when the file cannot be written.
pub extern fn Rimage_save_png(path: ?[*:0]const u8, rgba: ?[*]const u8, width: c_int, height: c_int) c_int;
/// Returns: R_TRUE once an asynchronous texture is decoded (or failed).
pub extern fn Rtexture_is_ready(texture: Rid) c_int;
/// Blocks until an asynchronous texture is ready.
pub extern fn Rtexture_wait(texture: Rid) void;
pub extern fn Rtexture_destroy(texture: Rid) void;
pub extern fn Rtexture_is_valid(texture: Rid) c_int;
pub extern fn Rtexture_get_size(texture: Rid, width: ?*c_int, height: ?*c_int) void;
/// How the texture is smoothed when it is scaled. The textures made
/// from image files start with R_FILTER_MIPMAP, the others with
/// R_FILTER_LINEAR.
pub extern fn Rtexture_set_filter(texture: Rid, filter: RFilterType) void;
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
pub extern fn Ricon_get(name: ?[*:0]const u8) Rid;
/// Returns: The number of icons shipped with Raven.
pub extern fn Ricon_get_count() c_int;
/// Returns: The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out of range.
pub extern fn Ricon_get_name(index: c_int) ?[*:0]const u8;
/// Creates a widget. It is not shown until it is added to a parent
/// that belongs to a window (Rwidget_add_child, Rwindow_set_content).
pub extern fn Rwidget_create(type_: RWidgetType) Rid;
/// Deletes a widget and all its descendants.
pub extern fn Rwidget_destroy(widget: Rid) void;
pub extern fn Rwidget_is_valid(widget: Rid) c_int;
pub extern fn Rwidget_get_type(widget: Rid) RWidgetType;
/// Appends a child to a panel. The parent takes ownership.
/// A widget that already has a parent is moved.
/// Returns: `child`, so calls can be nested:
///         Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
///         R_INVALID_ID when the child replaced in a single-child container
///         had a destroy callback that destroyed the container or `child`;
///         `child`, when it is still there, is then not added.
pub extern fn Rwidget_add_child(parent: Rid, child: Rid) Rid;
pub extern fn Rwidget_insert_child(parent: Rid, child: Rid, index: c_int) Rid;
/// Detaches a child without deleting it. The caller owns it again.
pub extern fn Rwidget_remove_child(parent: Rid, child: Rid) void;
/// Deletes every child of a panel.
pub extern fn Rwidget_clear_children(parent: Rid) void;
pub extern fn Rwidget_get_parent(widget: Rid) Rid;
pub extern fn Rwidget_get_child_count(widget: Rid) c_int;
pub extern fn Rwidget_get_child(widget: Rid, index: c_int) Rid;
/// Returns: The window showing the widget, or R_INVALID_ID.
pub extern fn Rwidget_get_window(widget: Rid) Rid;
pub extern fn Rwidget_set_name(widget: Rid, name: ?[*:0]const u8) void;
pub extern fn Rwidget_get_name(widget: Rid) ?[*:0]const u8;
/// Finds a widget by name.
/// scope A window or a widget; the search covers its whole subtree.
/// Returns: R_INVALID_ID when no widget has that name.
pub extern fn Rwidget_find(scope: Rid, name: ?[*:0]const u8) Rid;
/// Space kept around the child, inside its slot. All panels.
pub extern fn Rslot_set_padding(child: Rid, left: f32, top: f32, right: f32, bottom: f32) void;
/// Alignment of the child inside its slot. Default: fill. All panels.
pub extern fn Rslot_set_halign(child: Rid, align_: RHAlign) void;
pub extern fn Rslot_set_valign(child: Rid, align_: RVAlign) void;
/// The slot takes the desired size of the child along the panel
/// direction (Slate AutoWidth / AutoHeight). This is the default.
/// VBox, HBox.
pub extern fn Rslot_set_auto(child: Rid) void;
/// The slot shares the space left by the auto slots, in proportion
/// to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
/// In a Splitter, the coefficient is the relative size of the pane.
pub extern fn Rslot_set_fill(child: Rid, coefficient: f32) void;
/// Upper bound of the slot along the panel direction. 0 = none. VBox, HBox.
pub extern fn Rslot_set_max_size(child: Rid, max_size: f32) void;
/// Cell of the child. Grid, UniformGrid.
pub extern fn Rslot_set_grid(child: Rid, column: c_int, row: c_int) void;
pub extern fn Rslot_set_grid_span(child: Rid, column_span: c_int, row_span: c_int) void;
/// Canvas placement. Anchors are fractions of the canvas size (0..1).
///   - anchors equal on an axis: the child is at anchor + position, with
///     the slot size (or its desired size when the slot size is <= 0);
///   - anchors different on an axis: the child stretches between them,
///     position and size are then the near and far margins.
/// Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
pub extern fn Rslot_set_anchors(child: Rid, min_x: f32, min_y: f32, max_x: f32, max_y: f32) void;
pub extern fn Rslot_set_position(child: Rid, x: f32, y: f32) void;
pub extern fn Rslot_set_size(child: Rid, width: f32, height: f32) void;
pub extern fn Rslot_set_alignment(child: Rid, x: f32, y: f32) void;
/// Title of the tab showing the child. TabView.
pub extern fn Rslot_set_title(child: Rid, title: ?[*:0]const u8) void;
pub extern fn Rwidget_set_visibility(widget: Rid, visibility: RVisibility) void;
pub extern fn Rwidget_get_visibility(widget: Rid) RVisibility;
/// A disabled widget ignores input and is drawn dimmed, with its descendants.
pub extern fn Rwidget_set_enabled(widget: Rid, enabled: c_int) void;
pub extern fn Rwidget_is_enabled(widget: Rid) c_int;
/// R_FALSE lets mouse events pass through the widget (not its children).
pub extern fn Rwidget_set_hit_testable(widget: Rid, hit_testable: c_int) void;
/// Opacity multiplier applied to the widget and its descendants (0..1).
pub extern fn Rwidget_set_opacity(widget: Rid, opacity: f32) void;
/// Gives the widget a transition that plays each time it appears:
/// when its window is first drawn, when it is added to a window that is
/// shown, and when it becomes visible again (Rwidget_set_visibility, a
/// tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
/// delay_seconds Time before it starts. Give growing delays to the
/// items of a group to make them arrive one after the other.
pub extern fn Rwidget_set_transition(widget: Rid, transition: RTransition, delay_seconds: f32) void;
/// Plays a transition once, now, whatever the widget was given with Rwidget_set_transition.
pub extern fn Rwidget_play_transition(widget: Rid, transition: RTransition, delay_seconds: f32) void;
/// R_TRUE clips the descendants to the bounds of the widget.
pub extern fn Rwidget_set_clipping(widget: Rid, clip: c_int) void;
/// Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
///  lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
pub extern fn Rwidget_set_tooltip(widget: Rid, text: ?[*:0]const u8) void;
/// Returns: The tooltip text of the widget, "" when it has none.
pub extern fn Rwidget_get_tooltip(widget: Rid) ?[*:0]const u8;
pub extern fn Rwidget_set_cursor(widget: Rid, cursor: RCursor) void;
/// Size constraints, in logical units. They apply to the desired size the
/// widget reports to its parent. A negative value removes the constraint
/// on that axis.
pub extern fn Rwidget_set_size(widget: Rid, width: f32, height: f32) void;
pub extern fn Rwidget_set_min_size(widget: Rid, width: f32, height: f32) void;
pub extern fn Rwidget_set_max_size(widget: Rid, width: f32, height: f32) void;
/// Bounds of the widget in its window, in logical units, after the last layout.
pub extern fn Rwidget_get_rect(widget: Rid, x: ?*f32, y: ?*f32, width: ?*f32, height: ?*f32) void;
pub extern fn Rwidget_get_desired_size(widget: Rid, width: ?*f32, height: ?*f32) void;
pub extern fn Rwidget_is_hovered(widget: Rid) c_int;
pub extern fn Rwidget_set_focusable(widget: Rid, focusable: c_int) void;
/// Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view).
pub extern fn Rwidget_focus(widget: Rid) void;
pub extern fn Rwidget_is_focused(widget: Rid) c_int;
pub extern fn Rwidget_set_user_handle(widget: Rid, handle: ?*anyopaque) void;
pub extern fn Rwidget_get_user_handle(widget: Rid) ?*anyopaque;
pub extern fn Rwidget_set_destroy_callback(widget: Rid, callback: RWidgetDestroyCallback, user_data: ?*anyopaque) void;
pub extern fn Rwidget_set_event_callback(widget: Rid, callback: RWidgetEventCallback, user_data: ?*anyopaque) void;
/// Name of the action fired by the main event of the widget: button
/// click, value change, text commit, item activation (see Raction_bind).
pub extern fn Rwidget_set_action(widget: Rid, action: ?[*:0]const u8) void;
pub extern fn Rwidget_get_action(widget: Rid) ?[*:0]const u8;
/// Makes the widget a target for what is dragged from other
/// applications: files from the file manager, text. It is highlighted
/// while a drop on it would be accepted. NULL removes the callback.
pub extern fn Rwidget_set_drop_callback(widget: Rid, callback: RDropCallback, user_data: ?*anyopaque) void;
/// In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
/// widget moves the window and a double click maximizes it, as a title bar
/// does. The buttons, fields and other controls inside it keep working.
/// In XML: WindowDrag="true".
pub extern fn Rwidget_set_window_drag(widget: Rid, enabled: c_int) void;
/// Deepest widget of a subtree under a point of its window, or R_INVALID_ID.
pub extern fn Rwidget_hit_test(root: Rid, x: f32, y: f32) Rid;
/// Deepest visible widget of a subtree under a point of its window,
/// whether it reacts to the pointer or not: a label, a panel, a disabled
/// button. What a design tool selects with a click.
pub extern fn Rwidget_pick(root: Rid, x: f32, y: f32) Rid;
/// Menu opened by a right click on the widget. The widget does not own it.
pub extern fn Rwidget_set_context_menu(widget: Rid, menu: Rid) void;
/// Asks for the widget to be laid out and painted again.
pub extern fn Rwidget_invalidate(widget: Rid) void;
/// Overrides a theme color for one widget. R_COLOR_TEXT is also
/// inherited by its descendants.
pub extern fn Rwidget_set_color(widget: Rid, role: RColorRole, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rwidget_clear_color(widget: Rid, role: RColorRole) void;
/// The color the widget is drawn with for a role: its own, else
/// the one of the styles of its theme that apply to it, else the one of
/// its theme. What a custom widget should draw itself with.
pub extern fn Rwidget_get_color(widget: Rid, role: RColorRole, r: ?*f32, g: ?*f32, b: ?*f32, a: ?*f32) void;
/// Gives one widget a material of its own, whatever the theme:
/// a solid button in a glass window, a panel of clear glass in a flat one.
/// A widget that draws no surface (a box, a label) gets one of this
/// material behind it: any widget can become a panel of glass.
/// In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
/// material R_MATERIAL_DEFAULT follows the theme again.
pub extern fn Rwidget_set_material(widget: Rid, material: RMaterial) void;
/// Returns: The material the widget is drawn with: its own, or the one of the theme.
pub extern fn Rwidget_get_material(widget: Rid) RMaterial;
/// Overrides a theme metric for one widget.
pub extern fn Rwidget_set_metric(widget: Rid, metric: RMetric, value: f32) void;
pub extern fn Rwidget_clear_metric(widget: Rid, metric: RMetric) void;
/// Returns: The metric the widget uses: its own, else the one of a style,
/// else the one of its theme; grown for larger text
/// (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
pub extern fn Rwidget_get_metric(widget: Rid, metric: RMetric) f32;
/// Classes of the widget, separated by spaces ("danger large"):
/// the styles of the theme made for these classes apply to it
/// (Rtheme_set_style_color, <Style Class="danger" .../> in a theme file).
/// In XML: Class="...". NULL or "" removes them.
pub extern fn Rwidget_set_class(widget: Rid, classes: ?[*:0]const u8) void;
/// Returns: The classes, "" when it has none. Valid until they change.
pub extern fn Rwidget_get_class(widget: Rid) ?[*:0]const u8;
pub extern fn Rwidget_add_class(widget: Rid, style_class: ?[*:0]const u8) void;
pub extern fn Rwidget_remove_class(widget: Rid, style_class: ?[*:0]const u8) void;
pub extern fn Rwidget_has_class(widget: Rid, style_class: ?[*:0]const u8) c_int;
/// Gives the widget and everything inside it a theme of their own,
/// by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
/// bar in a light window, a preview of another theme. Menus and lists
/// opened from inside follow. In XML: Theme="...".
/// name NULL or "" follows the parent (the application theme) again.
/// Returns: R_FALSE, after reporting an error, when no theme has that name.
pub extern fn Rwidget_set_theme(widget: Rid, name: ?[*:0]const u8) c_int;
/// Returns: Name of the theme the widget is drawn with.
pub extern fn Rwidget_get_theme(widget: Rid) ?[*:0]const u8;
/// Gives the widget and everything inside it a font, for the texts
/// that have none of their own (a label given Rlabel_set_font keeps its
/// own): a tool whose panels wear one font while the interface it shows
/// keeps the font of the application. Menus and lists opened from inside
/// follow.
/// font R_INVALID_ID: the font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
pub extern fn Rwidget_set_font(widget: Rid, font: Rid) void;
/// Returns: The font given to the widget itself, or R_INVALID_ID.
pub extern fn Rwidget_get_font(widget: Rid) Rid;
/// Gap inserted between neighbouring children.
pub extern fn Rpanel_set_spacing(panel: Rid, spacing: f32) void;
pub extern fn Rpanel_get_spacing(panel: Rid) f32;
/// Lets a column / row grow to take a share of the free space
/// (Slate FillColumn / FillRow). 0 sizes it to its content (default).
pub extern fn Rgrid_set_column_fill(grid: Rid, column: c_int, coefficient: f32) void;
pub extern fn Rgrid_set_row_fill(grid: Rid, row: c_int, coefficient: f32) void;
/// Places children automatically, left to right then top to bottom,
/// in the given number of columns. 0 uses the grid cell of each slot (default).
pub extern fn Runiform_grid_set_columns(grid: Rid, columns: c_int) void;
pub extern fn Runiform_grid_set_min_cell_size(grid: Rid, width: f32, height: f32) void;
/// Space between the outline and the child.
pub extern fn Rborder_set_padding(border: Rid, left: f32, top: f32, right: f32, bottom: f32) void;
/// Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background.
pub extern fn Rborder_set_background(border: Rid, r: f32, g: f32, b: f32, a: f32) void;
/// Outline width and color. Width 0 draws no outline (default).
pub extern fn Rborder_set_outline(border: Rid, width: f32, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rborder_set_corner_radius(border: Rid, top_left: f32, top_right: f32, bottom_right: f32, bottom_left: f32) void;
/// Soft drop shadow behind the border. Blur 0 disables it (default).
pub extern fn Rborder_set_shadow(border: Rid, blur: f32, offset_x: f32, offset_y: f32) void;
/// What the border is made of. R_MATERIAL_GLASS turns it into a
/// panel of glass tinted by its background color (the alpha of the color
/// is the strength of the tint): floating tool bars, side bars, cards.
pub extern fn Rborder_set_material(border: Rid, material: RMaterial) void;
/// Keeps the child at a fixed width / height ratio, as large as fits.
/// 0 disables it (default). The fixed, minimum and maximum sizes are set
/// with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
pub extern fn Rsize_box_set_aspect_ratio(size_box: Rid, ratio: f32) void;
pub extern fn Rspacer_set_size(spacer: Rid, width: f32, height: f32) void;
/// Direction in which children are stacked and scrolled. Default: R_VERTICAL.
pub extern fn Rscroll_box_set_orientation(scroll_box: Rid, orientation: ROrientation) void;
/// R_TRUE also scrolls across the stacking direction when the content is too large.
pub extern fn Rscroll_box_set_scroll_both(scroll_box: Rid, enabled: c_int) void;
pub extern fn Rscroll_box_set_offset(scroll_box: Rid, x: f32, y: f32) void;
pub extern fn Rscroll_box_get_offset(scroll_box: Rid, x: ?*f32, y: ?*f32) void;
pub extern fn Rscroll_box_scroll_to_end(scroll_box: Rid) void;
/// Scrolls every ScrollBox above the widget so that the widget is
/// visible. The library does it by itself for the focused widget when the
/// focus comes from Tab or Rwidget_focus, and for a text field above the
/// on-screen keyboard (Rwindow_get_keyboard_area).
pub extern fn Rwidget_scroll_into_view(widget: Rid) void;
/// R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them.
pub extern fn Rsplitter_set_orientation(splitter: Rid, orientation: ROrientation) void;
pub extern fn Rsplitter_set_min_pane_size(splitter: Rid, size: f32) void;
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
pub extern fn Rbackground_blur_create() Rid;
pub extern fn Rbackground_blur_set_style(blur: Rid, style: RBlurStyle) void;
pub extern fn Rbackground_blur_get_style(blur: Rid) RBlurStyle;
/// How far what is behind goes out of focus, in logical units:
/// 4 softens, 20 hides the details, 60 leaves only colors. A negative
/// value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
pub extern fn Rbackground_blur_set_radius(blur: Rid, radius: f32) void;
pub extern fn Rbackground_blur_get_radius(blur: Rid) f32;
/// Color laid over the blur; its alpha is how much of it. Without
/// one, R_BLUR_PLAIN has none and the other styles take theirs from the
/// theme (R_COLOR_PANEL).
pub extern fn Rbackground_blur_set_tint(blur: Rid, r: f32, g: f32, b: f32, a: f32) void;
/// Removes the tint given with Rbackground_blur_set_tint.
pub extern fn Rbackground_blur_clear_tint(blur: Rid) void;
/// Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style.
pub extern fn Rbackground_blur_set_saturation(blur: Rid, saturation: f32) void;
/// Fine grain over the blur, 0 = none .. 1. Negative = the one of the style.
pub extern fn Rbackground_blur_set_grain(blur: Rid, grain: f32) void;
pub extern fn Rbackground_blur_set_corner_radius(blur: Rid, top_left: f32, top_right: f32, bottom_right: f32, bottom_left: f32) void;
/// Space between the edge and the child.
pub extern fn Rbackground_blur_set_padding(blur: Rid, left: f32, top: f32, right: f32, bottom: f32) void;
/// Soft shadow under the panel; blur 0 = none (default).
pub extern fn Rbackground_blur_set_shadow(blur: Rid, shadow_blur: f32) void;
pub extern fn Rswitcher_set_index(switcher: Rid, index: c_int) void;
pub extern fn Rswitcher_get_index(switcher: Rid) c_int;
/// Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
/// Returns: The index of the new tab, or -1.
pub extern fn Rtab_view_add_tab(tab_view: Rid, title: ?[*:0]const u8, content: Rid) c_int;
pub extern fn Rtab_view_set_active(tab_view: Rid, index: c_int) void;
pub extern fn Rtab_view_get_active(tab_view: Rid) c_int;
pub extern fn Rtab_view_set_changed_callback(tab_view: Rid, callback: RTabChangedCallback, user_data: ?*anyopaque) void;
/// Documents mode: the major tabs of an application (the level,
/// then one tab per open asset, as in Unreal): tabs on the left with an
/// icon and a close button (a middle click closes too), shrinking when
/// they do not fit, no slide between pages. XML: Documents="true".
pub extern fn Rtab_view_set_documents(tab_view: Rid, documents: c_int) void;
pub extern fn Rtab_view_get_tab_count(tab_view: Rid) c_int;
/// The page of a tab, R_INVALID_ID if none.
pub extern fn Rtab_view_get_tab(tab_view: Rid, index: c_int) Rid;
/// Index of the tab of a page, -1 if none.
pub extern fn Rtab_view_find_tab(tab_view: Rid, content: Rid) c_int;
pub extern fn Rtab_view_set_tab_title(tab_view: Rid, content: Rid, title: ?[*:0]const u8) void;
/// Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon.
pub extern fn Rtab_view_set_tab_icon(tab_view: Rid, content: Rid, texture: Rid, u0: f32, v0: f32, u1: f32, v1: f32, tint: c_int) void;
/// R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default.
pub extern fn Rtab_view_set_tab_closable(tab_view: Rid, content: Rid, closable: c_int) void;
/// Shows the tab of a page (the changed callback is called).
pub extern fn Rtab_view_show_tab(tab_view: Rid, content: Rid) void;
pub extern fn Rtab_view_set_close_callback(tab_view: Rid, callback: RTabCloseCallback, user_data: ?*anyopaque) void;
pub extern fn Rexpander_set_title(expander: Rid, title: ?[*:0]const u8) void;
pub extern fn Rexpander_get_title(expander: Rid) ?[*:0]const u8;
pub extern fn Rexpander_set_expanded(expander: Rid, expanded: c_int) void;
pub extern fn Rexpander_is_expanded(expander: Rid) c_int;
pub extern fn Rexpander_set_changed_callback(expander: Rid, callback: RExpanderChangedCallback, user_data: ?*anyopaque) void;
/// Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL.
pub extern fn Rset_layout_direction(direction: RDirection) void;
/// The direction the windows use now: R_DIRECTION_LTR or _RTL.
pub extern fn Rget_layout_direction() RDirection;
/// Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL.
pub extern fn Rwidget_set_direction(widget: Rid, direction: RDirection) void;
/// The direction the widget is laid out in: R_DIRECTION_LTR or _RTL.
pub extern fn Rwidget_get_direction(widget: Rid) RDirection;
/// Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text.
pub extern fn Rlabel_create(text: ?[*:0]const u8) Rid;
/// Sets the text. '\n' starts a new line.
pub extern fn Rlabel_set_text(label: Rid, text: ?[*:0]const u8) void;
pub extern fn Rlabel_get_text(label: Rid) ?[*:0]const u8;
/// R_INVALID_ID uses the theme font.
pub extern fn Rlabel_set_font(label: Rid, font: Rid) void;
/// Font size in logical units. 0 uses R_METRIC_FONT_SIZE.
pub extern fn Rlabel_set_text_size(label: Rid, size: f32) void;
pub extern fn Rlabel_set_text_align(label: Rid, align_: RTextAlign) void;
/// R_TRUE wraps the text on the width given by the parent.
pub extern fn Rlabel_set_wrap(label: Rid, wrap: c_int) void;
/// Text color (R_COLOR_TEXT of this widget).
pub extern fn Rlabel_set_color(label: Rid, r: f32, g: f32, b: f32, a: f32) void;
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
pub extern fn Rlabel_set_markdown(label: Rid, enabled: c_int) void;
pub extern fn Rlabel_get_markdown(label: Rid) c_int;
/// Markdown: draws the blocks of code whose language is "mermaid"
/// as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
/// they are shown as code. A diagram wider than the label is scaled down.
pub extern fn Rlabel_set_mermaid(label: Rid, enabled: c_int) void;
pub extern fn Rlabel_get_mermaid(label: Rid) c_int;
/// Markdown: shows a floating copy button in the top-right corner
/// of fenced code blocks (on by default; CodeCopy="false" in XML turns it
/// off). Clicking it copies the raw code of the block to the clipboard.
pub extern fn Rlabel_set_code_copy(label: Rid, enabled: c_int) void;
pub extern fn Rlabel_get_code_copy(label: Rid) c_int;
pub extern fn Rlabel_set_link_callback(label: Rid, callback: RLabelLinkCallback, user_data: ?*anyopaque) void;
/// The text of a Markdown label without its marks, as a reader sees it. Valid until the next call.
pub extern fn Rlabel_get_plain_text(label: Rid) ?[*:0]const u8;
/// R_TRUE lets the user select the text of the label with the
/// mouse, as on a web page (Selectable="true" in XML): drag to select, a
/// double click selects a word, a triple click a paragraph, Shift + click
/// extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects
/// everything. A click elsewhere takes the selection away. Plain and
/// Markdown labels alike: a copy of a Markdown label is its text without
/// the marks, and its links are still clicked, not selected. The label
/// takes the mouse (what holds it no longer receives the clicks on it) and
/// the keyboard after a click; Tab passes it by. Default R_FALSE.
pub extern fn Rlabel_set_selectable(label: Rid, selectable: c_int) void;
pub extern fn Rlabel_get_selectable(label: Rid) c_int;
/// The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call.
pub extern fn Rlabel_get_selected_text(label: Rid) ?[*:0]const u8;
/// Selects the whole text of a selectable label.
pub extern fn Rlabel_select_all(label: Rid) void;
pub extern fn Rlabel_clear_selection(label: Rid) void;
/// Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text.
pub extern fn Rbutton_create(text: ?[*:0]const u8) Rid;
/// Sets the content of the button to a label. A button can instead
/// hold any single child widget (Rwidget_add_child), e.g. an HBox with an icon.
pub extern fn Rbutton_set_text(button: Rid, text: ?[*:0]const u8) void;
pub extern fn Rbutton_set_style(button: Rid, style: RButtonStyle) void;
pub extern fn Rbutton_set_clicked_callback(button: Rid, callback: RButtonClickedCallback, user_data: ?*anyopaque) void;
pub extern fn Rcheckbox_create(text: ?[*:0]const u8) Rid;
pub extern fn Rcheckbox_set_text(checkbox: Rid, text: ?[*:0]const u8) void;
pub extern fn Rcheckbox_get_text(checkbox: Rid) ?[*:0]const u8;
pub extern fn Rcheckbox_set_checked(checkbox: Rid, checked: c_int) void;
pub extern fn Rcheckbox_is_checked(checkbox: Rid) c_int;
pub extern fn Rcheckbox_set_style(checkbox: Rid, style: RCheckboxStyle) void;
pub extern fn Rcheckbox_set_changed_callback(checkbox: Rid, callback: RCheckboxChangedCallback, user_data: ?*anyopaque) void;
pub extern fn Rslider_set_range(slider: Rid, minimum: f32, maximum: f32) void;
pub extern fn Rslider_set_value(slider: Rid, value: f32) void;
pub extern fn Rslider_get_value(slider: Rid) f32;
/// The range given with Rslider_set_range and the step (NULL for what is not wanted).
pub extern fn Rslider_get_range(slider: Rid, minimum: ?*f32, maximum: ?*f32, step: ?*f32) void;
/// Snaps the value to multiples of `step`. 0 = continuous (default).
pub extern fn Rslider_set_step(slider: Rid, step: f32) void;
pub extern fn Rslider_set_orientation(slider: Rid, orientation: ROrientation) void;
pub extern fn Rslider_set_changed_callback(slider: Rid, callback: RSliderChangedCallback, user_data: ?*anyopaque) void;
/// Progress between 0 and 1.
pub extern fn Rprogress_bar_set_value(progress_bar: Rid, value: f32) void;
pub extern fn Rprogress_bar_get_value(progress_bar: Rid) f32;
pub extern fn Rimage_set_texture(image: Rid, texture: Rid) void;
/// Color the image is multiplied by (white by default). An SVG in
/// currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
/// the text around it until a tint is given; then in the tint. XML: Tint.
pub extern fn Rimage_set_tint_color(image: Rid, r: f32, g: f32, b: f32, a: f32) void;
/// R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText.
pub extern fn Rimage_set_tint_text(image: Rid, enabled: c_int) void;
pub extern fn Rimage_set_stretch(image: Rid, stretch: RStretch) void;
/// Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1.
pub extern fn Rimage_set_region(image: Rid, min_u: f32, min_v: f32, max_u: f32, max_v: f32) void;
pub extern fn Rimage_set_corner_radius(image: Rid, radius: f32) void;
/// R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more).
pub extern fn Rimage_is_animated(image: Rid) c_int;
/// Returns: The frames of its animation; 1 for a still image, 0 without a texture.
pub extern fn Rimage_get_frame_count(image: Rid) c_int;
/// Returns: The seconds one play of its animation lasts (0 for a still image).
pub extern fn Rimage_get_duration(image: Rid) f64;
/// Returns: The seconds a frame of its animation is shown (0 for a frame that does not exist).
pub extern fn Rimage_get_frame_delay(image: Rid, frame: c_int) f64;
/// Plays the animation from the frame it is on (from the first
/// again when it had finished). An Image plays as soon as it is given an
/// animated texture, unless XML says Animate="false".
pub extern fn Rimage_play(image: Rid) void;
/// Stops the animation on the frame it is on.
pub extern fn Rimage_pause(image: Rid) void;
/// Stops the animation and shows its first frame.
pub extern fn Rimage_stop(image: Rid) void;
pub extern fn Rimage_is_playing(image: Rid) c_int;
/// Shows a frame (from 0), playing on from it if it plays.
pub extern fn Rimage_set_frame(image: Rid, frame: c_int) void;
pub extern fn Rimage_get_frame(image: Rid) c_int;
/// How many times the animation plays before it stops on its last
/// frame: 0 forever, -1 what the file says (the default). XML: Loop
/// (a number; also Forever, Once).
pub extern fn Rimage_set_loop_count(image: Rid, count: c_int) void;
/// Returns: The plays of the animation (0: forever), the file's unless it was set.
pub extern fn Rimage_get_loop_count(image: Rid) c_int;
pub extern fn Rimage_set_finished_callback(image: Rid, callback: RImageFinishedCallback, user_data: ?*anyopaque) void;
/// A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file).
pub extern fn Rlottie_view_create() Rid;
/// Loads a Lottie file (.json) and plays it from its start unless
/// autoplay is off. XML: Source (relative to the XML file).
/// Returns: R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
pub extern fn Rlottie_view_load_file(view: Rid, path: ?[*:0]const u8) c_int;
/// Loads a Lottie animation held in memory (the JSON text, `size` bytes). Returns: R_FALSE as Rlottie_view_load_file.
pub extern fn Rlottie_view_load_data(view: Rid, data: ?*const anyopaque, size: usize) c_int;
/// R_TRUE when the view holds an animation.
pub extern fn Rlottie_view_is_loaded(view: Rid) c_int;
/// Returns: Why the last load failed (with the byte of the JSON where it went wrong), or "".
pub extern fn Rlottie_view_get_error(view: Rid) ?[*:0]const u8;
/// Returns: The name the file gives the animation ("nm"), or "".
pub extern fn Rlottie_view_get_name(view: Rid) ?[*:0]const u8;
/// Plays from the frame it is on (from the start of its segment again when it had completed).
pub extern fn Rlottie_view_play(view: Rid) void;
/// Stops on the frame it is on.
pub extern fn Rlottie_view_pause(view: Rid) void;
/// Stops and goes back to the start of its segment (its end, played backwards).
pub extern fn Rlottie_view_stop(view: Rid) void;
pub extern fn Rlottie_view_is_playing(view: Rid) c_int;
/// R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay.
pub extern fn Rlottie_view_set_autoplay(view: Rid, autoplay: c_int) void;
/// Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame.
pub extern fn Rlottie_view_set_frame(view: Rid, frame: f64) void;
pub extern fn Rlottie_view_get_frame(view: Rid) f64;
/// Shows the frame at `progress` (0..1) of its segment. XML: Progress.
pub extern fn Rlottie_view_set_progress(view: Rid, progress: f64) void;
pub extern fn Rlottie_view_get_progress(view: Rid) f64;
/// R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop.
pub extern fn Rlottie_view_set_loop(view: Rid, loop: c_int) void;
pub extern fn Rlottie_view_get_loop(view: Rid) c_int;
/// Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed.
pub extern fn Rlottie_view_set_speed(view: Rid, speed: f32) void;
pub extern fn Rlottie_view_get_speed(view: Rid) f32;
/// Plays only the frames from `from_frame` to `to_frame` (an intro,
/// then a loop of its middle). `to_frame` <= `from_frame` plays the whole
/// animation again. XML: Segment="from, to".
pub extern fn Rlottie_view_set_segment(view: Rid, from_frame: f64, to_frame: f64) void;
pub extern fn Rlottie_view_get_segment(view: Rid, from_frame: ?*f64, to_frame: ?*f64) void;
/// Returns: The frames of the animation (its end frame); 0 without an animation.
pub extern fn Rlottie_view_get_frame_count(view: Rid) f64;
/// Returns: The frames per second of the animation.
pub extern fn Rlottie_view_get_frame_rate(view: Rid) f32;
/// Returns: The seconds one play of the whole animation lasts at speed 1.
pub extern fn Rlottie_view_get_duration(view: Rid) f64;
/// The size of the animation, in its units (the size the view asks for unless it is given one).
pub extern fn Rlottie_view_get_size(view: Rid, width: ?*f32, height: ?*f32) void;
/// How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch.
pub extern fn Rlottie_view_set_stretch(view: Rid, stretch: RStretch) void;
pub extern fn Rlottie_view_set_callback(view: Rid, callback: RLottieCallback, user_data: ?*anyopaque) void;
/// Draws a frame of its animation into tightly packed RGBA8 pixels,
/// fitted in `width` x `height` (at most 4096 each), whatever the view
/// shows: a texture of the application, a test.
/// Returns: The pixels, to release with Rpixels_free; NULL without an animation.
pub extern fn Rlottie_view_render(view: Rid, frame: f64, width: c_int, height: c_int) ?[*]u8;
/// Draws a frame of a Lottie animation held in memory into tightly
/// packed RGBA8 pixels, fitted in `width` x `height`, without a widget.
/// Thread-safe.
/// Returns: The pixels, to release with Rpixels_free; NULL when the data is not a Lottie animation.
pub extern fn Rlottie_render(data: ?*const anyopaque, size: usize, frame: f64, width: c_int, height: c_int) ?[*]u8;
/// Reads what a Lottie animation held in memory is: its size, its
/// frames per second and its frames. Each pointer may be NULL. Thread-safe.
/// Returns: R_FALSE when the data is not a Lottie animation.
pub extern fn Rlottie_get_info(data: ?*const anyopaque, size: usize, width: ?*f32, height: ?*f32, frame_rate: ?*f32, frame_count: ?*f64) c_int;
pub extern fn Rtext_input_set_text(text_input: Rid, text: ?[*:0]const u8) void;
pub extern fn Rtext_input_get_text(text_input: Rid) ?[*:0]const u8;
/// Dimmed text shown while the input is empty.
pub extern fn Rtext_input_set_placeholder(text_input: Rid, text: ?[*:0]const u8) void;
pub extern fn Rtext_input_set_password(text_input: Rid, password: c_int) void;
pub extern fn Rtext_input_is_password(text_input: Rid) c_int;
pub extern fn Rtext_input_is_read_only(text_input: Rid) c_int;
pub extern fn Rtext_input_set_read_only(text_input: Rid, read_only: c_int) void;
/// Maximum number of characters. 0 = no limit (default).
pub extern fn Rtext_input_set_max_length(text_input: Rid, max_length: c_int) void;
pub extern fn Rtext_input_select_all(text_input: Rid) void;
/// What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT.
pub extern fn Rtext_input_set_input_type(text_input: Rid, type_: RTextInputType) void;
pub extern fn Rtext_input_get_input_type(text_input: Rid) RTextInputType;
/// The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT.
pub extern fn Rtext_input_set_return_key(text_input: Rid, key: RReturnKey) void;
pub extern fn Rtext_input_get_return_key(text_input: Rid) RReturnKey;
/// Called on every edit.
pub extern fn Rtext_input_set_changed_callback(text_input: Rid, callback: RTextChangedCallback, user_data: ?*anyopaque) void;
/// Called when Enter is pressed. This also fires the action of the widget.
pub extern fn Rtext_input_set_committed_callback(text_input: Rid, callback: RTextChangedCallback, user_data: ?*anyopaque) void;
/// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
/// a right click on one offers corrections (see SPELL CHECKING). Off by
/// default. A password is never checked.
pub extern fn Rtext_input_set_spell_check(text_input: Rid, enabled: c_int) void;
pub extern fn Rtext_input_get_spell_check(text_input: Rid) c_int;
/// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
pub extern fn Rtext_input_set_spell_language(text_input: Rid, language: ?[*:0]const u8) void;
/// R_TRUE when the system has a spell checker that Raven can use.
pub extern fn Rspell_is_supported() c_int;
/// The languages the checker has dictionaries for.
pub extern fn Rspell_get_language_count() c_int;
pub extern fn Rspell_get_language_at(index: c_int) ?[*:0]const u8;
/// The language used when a widget or a call gives none. NULL
/// follows the locale again.
/// Returns: R_FALSE when the checker has no dictionary for it (the default
/// of the system is then used).
pub extern fn Rspell_set_language(language: ?[*:0]const u8) c_int;
/// The code of the language used by default, as the checker names it; "" when there is no checker.
pub extern fn Rspell_get_language() ?[*:0]const u8;
/// Checks a text. `language` NULL: the default.
/// Returns: The number of misspelled words, read with Rspell_get_misspelling.
pub extern fn Rspell_check(text: ?[*:0]const u8, language: ?[*:0]const u8) c_int;
/// A misspelled word found by the last Rspell_check: bytes [start, end) of its text.
pub extern fn Rspell_get_misspelling(index: c_int, start: ?*c_int, end: ?*c_int) c_int;
/// Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion.
pub extern fn Rspell_suggest(word: ?[*:0]const u8, language: ?[*:0]const u8) c_int;
/// A correction found by the last Rspell_suggest; valid until the next call.
pub extern fn Rspell_get_suggestion(index: c_int) ?[*:0]const u8;
/// Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session).
pub extern fn Rspell_learn(word: ?[*:0]const u8, language: ?[*:0]const u8) void;
/// The word is no longer a misspelling, in every language, until the application quits.
pub extern fn Rspell_ignore(word: ?[*:0]const u8) void;
pub extern fn Rspin_box_set_range(spin_box: Rid, minimum: f64, maximum: f64) void;
pub extern fn Rspin_box_set_value(spin_box: Rid, value: f64) void;
pub extern fn Rspin_box_get_value(spin_box: Rid) f64;
/// The range and the step (NULL for what is not wanted).
pub extern fn Rspin_box_get_range(spin_box: Rid, minimum: ?*f64, maximum: ?*f64, step: ?*f64) void;
pub extern fn Rspin_box_set_step(spin_box: Rid, step: f64) void;
/// Digits shown after the decimal point. Default: 2.
pub extern fn Rspin_box_set_decimals(spin_box: Rid, decimals: c_int) void;
/// Step buttons in the looks of Raven too: a down button at the left
/// end and an up button at the right end, the value between them (XML
/// `Buttons="True"`). A click steps once; holding a button repeats its step.
/// The platform looks (Windows, GNOME, macOS) always draw their own buttons.
/// Default: R_FALSE (drag to scrub, arrows / wheel to step).
pub extern fn Rspin_box_set_buttons(spin_box: Rid, buttons: c_int) void;
pub extern fn Rspin_box_get_buttons(spin_box: Rid) c_int;
pub extern fn Rspin_box_set_changed_callback(spin_box: Rid, callback: RSpinBoxChangedCallback, user_data: ?*anyopaque) void;
/// Returns: The index of the new item.
pub extern fn Rcombo_box_add_item(combo_box: Rid, text: ?[*:0]const u8) c_int;
pub extern fn Rcombo_box_clear_items(combo_box: Rid) void;
pub extern fn Rcombo_box_get_item_count(combo_box: Rid) c_int;
pub extern fn Rcombo_box_get_item_text(combo_box: Rid, index: c_int) ?[*:0]const u8;
/// Selects an item. -1 selects nothing.
pub extern fn Rcombo_box_set_selected(combo_box: Rid, index: c_int) void;
pub extern fn Rcombo_box_get_selected(combo_box: Rid) c_int;
pub extern fn Rcombo_box_set_changed_callback(combo_box: Rid, callback: RComboBoxChangedCallback, user_data: ?*anyopaque) void;
/// R_TRUE: the combo box is a text field with its list: the user
/// may type a text that is not one of the items (Editable="true"). The text
/// is Rcombo_box_get_text; choosing an item puts its text there. A typed
/// text equal to an item selects it, any other selects nothing (-1).
pub extern fn Rcombo_box_set_editable(combo_box: Rid, editable: c_int) void;
pub extern fn Rcombo_box_is_editable(combo_box: Rid) c_int;
/// R_TRUE: typing in the combo box filters its list (Searchable="true"):
/// the items that contain what was typed, without regard to case or
/// accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
/// matches. Up and Down move in the list, Enter chooses, Escape closes it.
/// A searchable combo box that is not editable comes back to the item
/// chosen when nothing is.
pub extern fn Rcombo_box_set_searchable(combo_box: Rid, searchable: c_int) void;
pub extern fn Rcombo_box_is_searchable(combo_box: Rid) c_int;
/// The text shown: what was typed in an editable combo box, else the text of the selected item ("" for none).
pub extern fn Rcombo_box_get_text(combo_box: Rid) ?[*:0]const u8;
/// Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text.
pub extern fn Rcombo_box_set_text(combo_box: Rid, text: ?[*:0]const u8) void;
pub extern fn Rcombo_box_set_text_changed_callback(combo_box: Rid, callback: RComboBoxTextCallback, user_data: ?*anyopaque) void;
/// Opens (R_TRUE) or closes the list.
pub extern fn Rcombo_box_set_open(combo_box: Rid, open: c_int) void;
pub extern fn Rcombo_box_is_open(combo_box: Rid) c_int;
/// R_HORIZONTAL draws a horizontal line (default).
pub extern fn Rseparator_set_orientation(separator: Rid, orientation: ROrientation) void;
/// Returns: The index of the new item.
pub extern fn Rlist_view_add_item(list_view: Rid, text: ?[*:0]const u8) c_int;
pub extern fn Rlist_view_set_item_text(list_view: Rid, index: c_int, text: ?[*:0]const u8) void;
pub extern fn Rlist_view_get_item_text(list_view: Rid, index: c_int) ?[*:0]const u8;
pub extern fn Rlist_view_remove_item(list_view: Rid, index: c_int) void;
pub extern fn Rlist_view_clear_items(list_view: Rid) void;
pub extern fn Rlist_view_get_item_count(list_view: Rid) c_int;
pub extern fn Rlist_view_set_virtual_items(list_view: Rid, count: c_int, callback: RListItemTextCallback, user_data: ?*anyopaque) void;
pub extern fn Rlist_view_set_item_color_callback(list_view: Rid, callback: RListItemColorCallback, user_data: ?*anyopaque) void;
/// Selects a row. -1 selects nothing.
pub extern fn Rlist_view_set_selected(list_view: Rid, index: c_int) void;
pub extern fn Rlist_view_get_selected(list_view: Rid) c_int;
pub extern fn Rlist_view_scroll_to_item(list_view: Rid, index: c_int) void;
pub extern fn Rlist_view_set_selection_changed_callback(list_view: Rid, callback: RListEventCallback, user_data: ?*anyopaque) void;
/// Called on double click or Enter. This also fires the action of the widget.
pub extern fn Rlist_view_set_activated_callback(list_view: Rid, callback: RListEventCallback, user_data: ?*anyopaque) void;
/// Adds an item.
/// parent_item Item to add under, or R_INVALID_ID for a top-level item.
/// Returns: The handle of the new item.
pub extern fn Rtree_view_add_item(tree_view: Rid, parent_item: Rid, text: ?[*:0]const u8) Rid;
/// Deletes an item and its descendants.
pub extern fn Rtree_item_destroy(item: Rid) void;
pub extern fn Rtree_view_clear_items(tree_view: Rid) void;
pub extern fn Rtree_item_is_valid(item: Rid) c_int;
pub extern fn Rtree_item_set_text(item: Rid, text: ?[*:0]const u8) void;
pub extern fn Rtree_item_get_text(item: Rid) ?[*:0]const u8;
pub extern fn Rtree_item_set_expanded(item: Rid, expanded: c_int) void;
pub extern fn Rtree_item_is_expanded(item: Rid) c_int;
pub extern fn Rtree_item_set_user_handle(item: Rid, handle: ?*anyopaque) void;
pub extern fn Rtree_item_get_user_handle(item: Rid) ?*anyopaque;
/// Top-level items of a tree.
pub extern fn Rtree_view_get_item_count(tree_view: Rid) c_int;
pub extern fn Rtree_view_get_item(tree_view: Rid, index: c_int) Rid;
/// Returns: The parent item, or R_INVALID_ID for a top-level item.
pub extern fn Rtree_item_get_parent(item: Rid) Rid;
pub extern fn Rtree_item_get_child_count(item: Rid) c_int;
pub extern fn Rtree_item_get_child(item: Rid, index: c_int) Rid;
/// Selects an item. R_INVALID_ID selects nothing.
pub extern fn Rtree_view_set_selected_item(tree_view: Rid, item: Rid) void;
pub extern fn Rtree_view_get_selected_item(tree_view: Rid) Rid;
pub extern fn Rtree_view_set_selection_changed_callback(tree_view: Rid, callback: RTreeEventCallback, user_data: ?*anyopaque) void;
/// Called on double click or Enter. This also fires the action of the widget.
pub extern fn Rtree_view_set_activated_callback(tree_view: Rid, callback: RTreeEventCallback, user_data: ?*anyopaque) void;
/// Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
/// An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
pub extern fn Rtree_item_set_icon(item: Rid, texture: Rid, u0: f32, v0: f32, u1: f32, v1: f32) void;
/// Color of the text of the item; alpha 0 goes back to the theme.
pub extern fn Rtree_item_set_text_color(item: Rid, r: f32, g: f32, b: f32, a: f32) void;
/// Several items can be selected: Ctrl + click adds or removes one,
/// Shift + click selects a range. The selection callback receives the item
/// clicked last (the primary one, Rtree_view_get_selected_item).
pub extern fn Rtree_view_set_multi_select(tree_view: Rid, enabled: c_int) void;
pub extern fn Rtree_item_set_selected(item: Rid, selected: c_int) void;
pub extern fn Rtree_item_is_selected(item: Rid) c_int;
pub extern fn Rtree_view_clear_selection(tree_view: Rid) void;
/// Selected items, top to bottom.
pub extern fn Rtree_view_get_selection_count(tree_view: Rid) c_int;
pub extern fn Rtree_view_get_selection(tree_view: Rid, index: c_int) Rid;
pub extern fn Rtree_view_scroll_to_item(tree_view: Rid, item: Rid) void;
pub extern fn Rtree_view_set_context_callback(tree_view: Rid, callback: RTreeContextCallback, user_data: ?*anyopaque) void;
/// Items can be dragged: the selection is given to Rdrag_begin with
/// this type and, as data, the handles of the items in decimal separated
/// by spaces. NULL: no drag (default).
pub extern fn Rtree_view_set_drag_type(tree_view: Rid, type_: ?[*:0]const u8) void;
/// Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID.
pub extern fn Rtree_view_get_item_at(tree_view: Rid, local_x: f32, local_y: f32) Rid;
/// Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it.
pub extern fn Rtree_view_set_drop_highlight(tree_view: Rid, item: Rid, whole_tree: c_int) void;
/// The menu bar of the system. On macOS, the first MenuBar of a
/// window is shown in the bar at the top of the screen while the window is
/// the active one, after the menu of the application (About, Hide, Quit);
/// it then takes no room in the window. Its shortcuts are those of the
/// system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
/// drawn in the window. On by default; R_FALSE keeps it in the window
/// everywhere. In XML: <MenuBar Native="false">.
pub extern fn Rmenu_bar_set_native(menu_bar: Rid, native: c_int) void;
/// Returns: R_TRUE while the menu bar is shown by the system instead of the window.
pub extern fn Rmenu_bar_is_native(menu_bar: Rid) c_int;
/// Creates a menu inside a menu bar or as a sub-menu of another menu.
pub extern fn Rmenu_add_menu(menu_bar_or_menu: Rid, title: ?[*:0]const u8) Rid;
pub extern fn Rmenu_set_title(menu: Rid, title: ?[*:0]const u8) void;
pub extern fn Rmenu_add_item(menu: Rid, text: ?[*:0]const u8) Rid;
pub extern fn Rmenu_add_separator(menu: Rid) Rid;
/// A noninteractive caption row, skipped by keyboard navigation.
pub extern fn Rmenu_add_header(menu: Rid, text: ?[*:0]const u8) Rid;
/// A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars.
pub extern fn Rmenu_bar_add_divider(menu_bar: Rid) Rid;
/// Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars.
pub extern fn Rmenu_set_title_color(menu: Rid, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rmenu_item_set_text(item: Rid, text: ?[*:0]const u8) void;
pub extern fn Rmenu_item_get_text(item: Rid) ?[*:0]const u8;
/// Shows a shortcut next to the item and triggers the item when the
/// keys are pressed in the window of its menu bar.
pub extern fn Rmenu_item_set_shortcut(item: Rid, key: RKey, modifiers: u32) void;
/// Display-only shortcut hint; copied, never binds a key. Overrides
/// the formatted shortcut without changing its binding. NULL restores the
/// formatted shortcut; an empty string hides it. XML: ShortcutText.
pub extern fn Rmenu_item_set_shortcut_text(item: Rid, text: ?[*:0]const u8) void;
pub extern fn Rmenu_item_set_checkable(item: Rid, checkable: c_int) void;
pub extern fn Rmenu_item_set_checked(item: Rid, checked: c_int) void;
/// Icon drawn before the text of a menu item (after the check mark column).
/// texture R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture.
/// tint    R_TRUE: the texture is a mask drawn in the text color (monochrome icons).
///                An SVG in currentColor (Ricon_get) always is. XML: Icon.
pub extern fn Rmenu_item_set_icon(item: Rid, texture: Rid, u0: f32, v0: f32, u1: f32, v1: f32, tint: c_int) void;
pub extern fn Rmenu_item_is_checked(item: Rid) c_int;
pub extern fn Rmenu_item_set_clicked_callback(item: Rid, callback: RMenuItemClickedCallback, user_data: ?*anyopaque) void;
/// Opens a menu as a popup at a position of the window (logical units).
pub extern fn Rmenu_open(menu: Rid, window: Rid, x: f32, y: f32) void;
/// Closes every open menu and popup of the window.
pub extern fn Rwindow_close_popups(window: Rid) void;
/// Gives the tiles: `count` of them, described by `callback`. The selection is cleared.
pub extern fn Rtile_view_set_items(tile_view: Rid, count: c_int, callback: RTileItemCallback, user_data: ?*anyopaque) void;
/// Draws the tiles again (their description changed, not their number).
pub extern fn Rtile_view_refresh(tile_view: Rid) void;
pub extern fn Rtile_view_get_count(tile_view: Rid) c_int;
/// Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64.
pub extern fn Rtile_view_set_tile_size(tile_view: Rid, width: f32, height: f32, icon_size: f32) void;
pub extern fn Rtile_view_set_empty_text(tile_view: Rid, text: ?[*:0]const u8) void;
/// Layout="Rows": width of the box the icon is drawn in (its height is the
/// icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
pub extern fn Rtile_view_set_icon_width(tile_view: Rid, width: f32) void;
/// `count` sections, described by `callback`, all unfolded. Rtile_view_set_items removes them: give them after the tiles.
pub extern fn Rtile_view_set_sections(tile_view: Rid, count: c_int, callback: RTileSectionCallback, user_data: ?*anyopaque) void;
pub extern fn Rtile_view_get_section_count(tile_view: Rid) c_int;
/// The section of a tile, or -1 (before the first section).
pub extern fn Rtile_view_get_section_of(tile_view: Rid, index: c_int) c_int;
/// Folds or unfolds a section (the toggled callback is not called).
pub extern fn Rtile_view_set_section_folded(tile_view: Rid, section: c_int, folded: c_int) void;
pub extern fn Rtile_view_is_section_folded(tile_view: Rid, section: c_int) c_int;
/// The section whose header is at a point relative to the widget, or -1.
pub extern fn Rtile_view_get_section_at(tile_view: Rid, local_x: f32, local_y: f32) c_int;
/// Called when the user folds or unfolds a section (`index`: the section).
pub extern fn Rtile_view_set_section_toggled_callback(tile_view: Rid, callback: RTileEventCallback, user_data: ?*anyopaque) void;
pub extern fn Rtile_view_set_selected(tile_view: Rid, index: c_int, selected: c_int) void;
pub extern fn Rtile_view_is_selected(tile_view: Rid, index: c_int) c_int;
pub extern fn Rtile_view_clear_selection(tile_view: Rid) void;
pub extern fn Rtile_view_select_only(tile_view: Rid, index: c_int) void;
/// The tile clicked last, or -1.
pub extern fn Rtile_view_get_current(tile_view: Rid) c_int;
pub extern fn Rtile_view_get_selection_count(tile_view: Rid) c_int;
/// Index of the nth selected tile, in order.
pub extern fn Rtile_view_get_selection(tile_view: Rid, nth: c_int) c_int;
pub extern fn Rtile_view_scroll_to(tile_view: Rid, index: c_int) void;
/// Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1.
pub extern fn Rtile_view_get_item_at(tile_view: Rid, local_x: f32, local_y: f32) c_int;
/// Highlights the tile a drop would go to; -1 removes it.
pub extern fn Rtile_view_set_drop_highlight(tile_view: Rid, index: c_int) void;
/// Tiles can be dragged: the selected tiles are given to Rdrag_begin
/// with this type and, as data, their indices separated by spaces.
pub extern fn Rtile_view_set_drag_type(tile_view: Rid, type_: ?[*:0]const u8) void;
pub extern fn Rtile_view_set_drag_data_callback(tile_view: Rid, callback: RTileDragDataCallback, user_data: ?*anyopaque) void;
/// Tiles can be dragged out of the window, to other applications:
/// when the user starts dragging the selected tiles (`index` is the one
/// under the pointer), the callback gives their data by calling
/// Rdrag_begin_external (the pictures, the files they stand for...), and
/// Rdrag_set_image. With a drag type too (Rtile_view_set_drag_type), the
/// drag first goes to the drop targets of the window and only leaves it
/// with the pointer. NULL: the tiles stay in the application (default).
pub extern fn Rtile_view_set_drag_out_callback(tile_view: Rid, callback: RTileEventCallback, user_data: ?*anyopaque) void;
pub extern fn Rtile_view_set_selection_changed_callback(tile_view: Rid, callback: RTileEventCallback, user_data: ?*anyopaque) void;
pub extern fn Rtile_view_set_activated_callback(tile_view: Rid, callback: RTileEventCallback, user_data: ?*anyopaque) void;
pub extern fn Rtile_view_set_context_callback(tile_view: Rid, callback: RTileContextCallback, user_data: ?*anyopaque) void;
/// Adds a column.
/// width Width in logical units; 0 or less gives the default (120).
/// Returns: The index of the column. The stored rows get an empty cell in it.
pub extern fn Rtable_add_column(table: Rid, header: ?[*:0]const u8, width: f32) c_int;
pub extern fn Rtable_get_column_count(table: Rid) c_int;
/// Removes the columns and the stored rows.
pub extern fn Rtable_clear_columns(table: Rid) void;
pub extern fn Rtable_set_column_header(table: Rid, column: c_int, header: ?[*:0]const u8) void;
pub extern fn Rtable_get_column_header(table: Rid, column: c_int) ?[*:0]const u8;
pub extern fn Rtable_set_column_width(table: Rid, column: c_int, width: f32) void;
/// The width the column has on screen (a filling column takes more than its width).
pub extern fn Rtable_get_column_width(table: Rid, column: c_int) f32;
/// > 0: the column takes this share of the room the others leave; 0: its width only.
pub extern fn Rtable_set_column_fill(table: Rid, column: c_int, fill: f32) void;
/// R_FALSE: a click on the header does not sort (default R_TRUE).
pub extern fn Rtable_set_column_sortable(table: Rid, column: c_int, sortable: c_int) void;
/// Where the texts sit in the cells: 0 left, 0.5 center, 1 right.
pub extern fn Rtable_set_column_align(table: Rid, column: c_int, align_: f32) void;
/// Adds a row.
/// cells The texts of the cells, separated by '|' ("Ada|36|London"),
///              or NULL for an empty row; Rtable_set_cell gives a text holding a '|'.
/// Returns: The index of the row.
pub extern fn Rtable_add_row(table: Rid, cells: ?[*:0]const u8) c_int;
pub extern fn Rtable_set_cell(table: Rid, row: c_int, column: c_int, text: ?[*:0]const u8) void;
pub extern fn Rtable_get_cell(table: Rid, row: c_int, column: c_int) ?[*:0]const u8;
pub extern fn Rtable_remove_row(table: Rid, row: c_int) void;
pub extern fn Rtable_clear_rows(table: Rid) void;
pub extern fn Rtable_get_row_count(table: Rid) c_int;
pub extern fn Rtable_set_virtual_rows(table: Rid, count: c_int, callback: RTableCellTextCallback, user_data: ?*anyopaque) void;
pub extern fn Rtable_set_cell_color_callback(table: Rid, callback: RTableCellColorCallback, user_data: ?*anyopaque) void;
/// Stored rows: a fixed text color; column -1 colors the row; cells override it.
/// Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
pub extern fn Rtable_set_cell_text_color(table: Rid, row: c_int, column: c_int, r: f32, g: f32, b: f32, a: f32) void;
/// Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE).
pub extern fn Rtable_set_multi_select(table: Rid, enabled: c_int) void;
/// Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
/// Going to single keeps the selected row, going to none clears the selection.
pub extern fn Rtable_set_selection_mode(table: Rid, mode: RTableSelectionMode) void;
pub extern fn Rtable_get_selection_mode(table: Rid) RTableSelectionMode;
pub extern fn Rtable_set_row_selected(table: Rid, row: c_int, selected: c_int) void;
pub extern fn Rtable_is_row_selected(table: Rid, row: c_int) c_int;
/// Selects (`selected` R_TRUE) or deselects the rows first..last, both
/// included, keeping the others: multiple selection only (in single
/// selection, selecting a range selects `last`).
pub extern fn Rtable_select_range(table: Rid, first: c_int, last: c_int, selected: c_int) void;
/// Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes.
pub extern fn Rtable_select_all(table: Rid) void;
pub extern fn Rtable_clear_selection(table: Rid) void;
pub extern fn Rtable_get_selection_count(table: Rid) c_int;
/// Selected row at index, top to bottom; -1 outside the selection.
pub extern fn Rtable_get_selection(table: Rid, index: c_int) c_int;
/// The selection as runs of consecutive rows, top to bottom: the
/// fast way to go through a large selection (select all of a million rows
/// is one range).
pub extern fn Rtable_get_selection_range_count(table: Rid) c_int;
/// The rows first..last (both included) of a range of the selection. Returns: R_FALSE outside the ranges.
pub extern fn Rtable_get_selection_range(table: Rid, index: c_int, first: ?*c_int, last: ?*c_int) c_int;
/// Replaces the selection with one row. -1 selects nothing, including in multi-select mode.
pub extern fn Rtable_set_selected(table: Rid, row: c_int) void;
/// The selected row (-1: none). In multiple selection, the one
/// selected last, or else the first one; the selection changed callback
/// receives it.
pub extern fn Rtable_get_selected(table: Rid) c_int;
/// The row the keyboard is on: the selected row in single
/// selection; in multiple selection the row last clicked or reached with
/// the arrows, which Space toggles (it may be unselected). -1: none.
pub extern fn Rtable_get_current_row(table: Rid) c_int;
pub extern fn Rtable_scroll_to_row(table: Rid, row: c_int) void;
/// Sorts by a column (stored rows are moved); -1 shows no sorted column.
pub extern fn Rtable_sort(table: Rid, column: c_int, descending: c_int) void;
pub extern fn Rtable_get_sort_column(table: Rid) c_int;
pub extern fn Rtable_is_sort_descending(table: Rid) c_int;
pub extern fn Rtable_set_header_visible(table: Rid, visible: c_int) void;
pub extern fn Rtable_set_grid_lines(table: Rid, visible: c_int) void;
/// Every other row a little darker.
pub extern fn Rtable_set_striped(table: Rid, striped: c_int) void;
pub extern fn Rtable_set_selection_changed_callback(table: Rid, callback: RTableEventCallback, user_data: ?*anyopaque) void;
/// Called on double click or Enter. This also fires the action of the widget.
pub extern fn Rtable_set_activated_callback(table: Rid, callback: RTableEventCallback, user_data: ?*anyopaque) void;
pub extern fn Rtable_set_sort_callback(table: Rid, callback: RTableSortCallback, user_data: ?*anyopaque) void;
/// R_TRUE: the cells of the column are edited in place by the user (default R_FALSE).
pub extern fn Rtable_set_column_editable(table: Rid, column: c_int, editable: c_int) void;
pub extern fn Rtable_is_column_editable(table: Rid, column: c_int) c_int;
pub extern fn Rtable_set_cell_edited_callback(table: Rid, callback: RTableCellEditedCallback, user_data: ?*anyopaque) void;
/// Opens the editor on a cell, its text selected, as F2 does (the
/// row is selected and scrolled into view). Any column can be edited this
/// way, editable or not. Returns: R_TRUE when the editor is open.
pub extern fn Rtable_edit_cell(table: Rid, row: c_int, column: c_int) c_int;
pub extern fn Rtable_is_editing(table: Rid) c_int;
/// Closes the editor: `commit` R_TRUE keeps the text (through the
/// cell edited callback), R_FALSE forgets it. Returns: R_FALSE when the text
/// was refused (the editor then stays open), R_TRUE otherwise.
pub extern fn Rtable_end_edit(table: Rid, commit: c_int) c_int;
/// The first `count` columns stay in place when the table scrolls
/// sideways; a thin shadow marks where the others pass under them. 0 (the
/// default): every column scrolls.
pub extern fn Rtable_set_frozen_columns(table: Rid, count: c_int) void;
pub extern fn Rtable_get_frozen_columns(table: Rid) c_int;
/// Text (default), check box or progress bar: how the cells of the
/// column are drawn from their texts. A check column is made editable (the
/// user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
/// only) and centered. For anything else, a cell color callback and the
/// texts are what the table offers: it draws no other widget in its cells.
pub extern fn Rtable_set_column_kind(table: Rid, column: c_int, kind: RTableColumnKind) void;
pub extern fn Rtable_get_column_kind(table: Rid, column: c_int) RTableColumnKind;
/// A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked.
pub extern fn Rtable_is_cell_checked(table: Rid, row: c_int, column: c_int) c_int;
/// Stored rows: writes "1" or "0" in the cell (no callback is called).
pub extern fn Rtable_set_cell_checked(table: Rid, row: c_int, column: c_int, checked: c_int) void;
/// Adds a node at the end of the children of `parent` (0: the top
/// level), with its cells separated by '|' as in Rtable_add_row (NULL:
/// empty). Returns: The number naming the node (> 0), or 0 on error.
pub extern fn Rtree_table_add_node(tree_table: Rid, parent: c_int, cells: ?[*:0]const u8) c_int;
/// Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last).
pub extern fn Rtree_table_insert_node(tree_table: Rid, parent: c_int, index: c_int, cells: ?[*:0]const u8) c_int;
/// Removes a node and every node under it.
pub extern fn Rtree_table_remove_node(tree_table: Rid, node: c_int) void;
/// Moves a node, with its subtree, among the children of `parent` at
/// `index` (-1: last). A node cannot go under itself. Returns: R_TRUE when moved.
pub extern fn Rtree_table_move_node(tree_table: Rid, node: c_int, parent: c_int, index: c_int) c_int;
/// R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown.
pub extern fn Rtree_table_is_node_valid(tree_table: Rid, node: c_int) c_int;
/// Stored nodes, shown or not (the root not counted).
pub extern fn Rtree_table_get_node_count(tree_table: Rid) c_int;
/// The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown.
pub extern fn Rtree_table_get_parent(tree_table: Rid, node: c_int) c_int;
/// Children of a node (0: the top-level nodes). Virtual: asks the application.
pub extern fn Rtree_table_get_child_count(tree_table: Rid, node: c_int) c_int;
/// The child of a node at `index`, or 0. Virtual: asks the application.
pub extern fn Rtree_table_get_child(tree_table: Rid, node: c_int, index: c_int) c_int;
/// Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown.
pub extern fn Rtree_table_get_depth(tree_table: Rid, node: c_int) c_int;
/// The text of a cell of a stored node, shown or not.
pub extern fn Rtree_table_set_node_cell(tree_table: Rid, node: c_int, column: c_int, text: ?[*:0]const u8) void;
/// The text of a cell of a node (virtual: asks the application). "" for none.
pub extern fn Rtree_table_get_node_cell(tree_table: Rid, node: c_int, column: c_int) ?[*:0]const u8;
/// An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none.
pub extern fn Rtree_table_set_node_icon(tree_table: Rid, node: c_int, texture: Rid) void;
pub extern fn Rtree_table_get_node_icon(tree_table: Rid, node: c_int) Rid;
/// A stored node shows a chevron before it has children
/// (HasChildren="true"): opening it calls the expanded callback, where the
/// application adds them (now, or later when they are loaded).
pub extern fn Rtree_table_set_node_has_children(tree_table: Rid, node: c_int, has_children: c_int) void;
/// Opens or closes a node (a node inside a closed one keeps the state it is given).
pub extern fn Rtree_table_set_expanded(tree_table: Rid, node: c_int, expanded: c_int) void;
pub extern fn Rtree_table_is_expanded(tree_table: Rid, node: c_int) c_int;
/// Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it.
pub extern fn Rtree_table_expand_all(tree_table: Rid, node: c_int) void;
/// Closes a node and every node under it (0: the whole tree).
pub extern fn Rtree_table_collapse_all(tree_table: Rid, node: c_int) void;
/// The node shown at a row, 0 for none.
pub extern fn Rtree_table_get_row_node(tree_table: Rid, row: c_int) c_int;
/// The row a node is shown at, -1 when it is inside a closed node (or does not exist).
pub extern fn Rtree_table_get_node_row(tree_table: Rid, node: c_int) c_int;
/// Opens the parents of a stored node and scrolls to it.
pub extern fn Rtree_table_reveal_node(tree_table: Rid, node: c_int) void;
/// Reveals a node and makes it the selection (0: none); the selection callback is not called.
pub extern fn Rtree_table_select_node(tree_table: Rid, node: c_int) void;
/// The node of the selected row (the last one clicked in multiple selection), 0 for none.
pub extern fn Rtree_table_get_selected_node(tree_table: Rid) c_int;
/// Called when the user or the application opens or closes a node (lazy loading).
pub extern fn Rtree_table_set_expanded_callback(tree_table: Rid, callback: RTreeTableExpandCallback, user_data: ?*anyopaque) void;
/// Makes the tree virtual: the stored nodes are removed and the
/// application gives the tree with the callbacks, asked for the rows
/// drawn only. `has_children` may be NULL (the count is asked then).
/// `child_count` NULL makes the tree stored again, empty.
pub extern fn Rtree_table_set_virtual(tree_table: Rid, child_count: RTreeTableChildCountCallback, child: RTreeTableChildCallback, has_children: RTreeTableHasChildrenCallback, cell_text: RTreeTableNodeTextCallback, user_data: ?*anyopaque) void;
/// Virtual tree: the icons of the nodes.
pub extern fn Rtree_table_set_icon_callback(tree_table: Rid, callback: RTreeTableNodeIconCallback, user_data: ?*anyopaque) void;
/// Virtual tree: the children of `node` changed (0: anything, after a
/// sort for instance). Their counts are asked again; the nodes that were
/// open stay open, found again by their numbers.
pub extern fn Rtree_table_refresh(tree_table: Rid, node: c_int) void;
/// Vertical lines that join the children of a node (GuideLines="true").
pub extern fn Rtree_table_set_guide_lines(tree_table: Rid, visible: c_int) void;
pub extern fn Rtree_table_get_guide_lines(tree_table: Rid) c_int;
/// Typing the first letters of a name goes to it (TypeSearch, on by default).
pub extern fn Rtree_table_set_type_search(tree_table: Rid, enabled: c_int) void;
/// Sets the date (today when the picker is created). An invalid date is refused.
pub extern fn Rdate_picker_set_date(date_picker: Rid, year: c_int, month: c_int, day: c_int) void;
pub extern fn Rdate_picker_get_date(date_picker: Rid, year: ?*c_int, month: ?*c_int, day: ?*c_int) void;
/// The earliest and the latest dates that can be chosen; 0 for year leaves that side open.
pub extern fn Rdate_picker_set_range(date_picker: Rid, min_year: c_int, min_month: c_int, min_day: c_int, max_year: c_int, max_month: c_int, max_day: c_int) void;
/// 0 = Sunday (default), 1 = Monday...
pub extern fn Rdate_picker_set_first_day_of_week(date_picker: Rid, day: c_int) void;
/// How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
/// of the month), MMM (its first three letters), dddd (the name of the day),
/// ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
pub extern fn Rdate_picker_set_format(date_picker: Rid, format: ?[*:0]const u8) void;
/// The date as the field shows it (valid until the next call).
pub extern fn Rdate_picker_get_text(date_picker: Rid) ?[*:0]const u8;
/// Opens or closes the calendar.
pub extern fn Rdate_picker_set_open(date_picker: Rid, open: c_int) void;
pub extern fn Rdate_picker_is_open(date_picker: Rid) c_int;
pub extern fn Rdate_picker_set_changed_callback(date_picker: Rid, callback: RDateChangedCallback, user_data: ?*anyopaque) void;
/// The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML.
pub extern fn Rdate_picker_set_time_zone(date_picker: Rid, zone: ?[*:0]const u8) void;
pub extern fn Rdate_picker_get_time_zone(date_picker: Rid) ?[*:0]const u8;
/// Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker.
pub extern fn Rdate_picker_set_instant(date_picker: Rid, utc: f64) void;
/// The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to).
pub extern fn Rdate_picker_get_instant(date_picker: Rid) f64;
/// One date (default) or a range of two. In the range mode the field
/// shows "first – last" in the Format of the picker (the placeholder while
/// there is no range) and the calendar shows two months unless
/// Rdate_picker_set_month_count says another number.
pub extern fn Rdate_picker_set_selection_mode(date_picker: Rid, mode: RDateSelectionMode) void;
pub extern fn Rdate_picker_get_selection_mode(date_picker: Rid) RDateSelectionMode;
/// Sets the range (no callback is called): the ends are swapped if the
/// first is the later, and kept inside the bounds of Rdate_picker_set_range.
/// The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
pub extern fn Rdate_picker_set_selection(date_picker: Rid, start_year: c_int, start_month: c_int, start_day: c_int, end_year: c_int, end_month: c_int, end_day: c_int) void;
/// The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL.
pub extern fn Rdate_picker_get_selection(date_picker: Rid, start_year: ?*c_int, start_month: ?*c_int, start_day: ?*c_int, end_year: ?*c_int, end_month: ?*c_int, end_day: ?*c_int) c_int;
/// No range any more: the field shows its placeholder.
pub extern fn Rdate_picker_clear_selection(date_picker: Rid) void;
/// The range as instants of the time zone of the picker: the first
/// instant of the first day, and the first instant of the day after the
/// last one (an end excluded, so that the range holds its last day whole).
/// R_FALSE (and zeros) when there is no range.
pub extern fn Rdate_picker_get_selection_instants(date_picker: Rid, start_utc: ?*f64, end_utc: ?*f64) c_int;
pub extern fn Rdate_picker_set_selection_callback(date_picker: Rid, callback: RDateSelectionCallback, user_data: ?*anyopaque) void;
/// The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML.
pub extern fn Rdate_picker_set_month_count(date_picker: Rid, months: c_int) void;
/// The months the calendar shows (the default resolved).
pub extern fn Rdate_picker_get_month_count(date_picker: Rid) c_int;
/// The fewest and the most days a range chosen by the user can have,
/// both ends counted (2 days = 1 night); 0: no limit. The days that would
/// break them cannot be clicked as the second end. MinDays, MaxDays in XML.
pub extern fn Rdate_picker_set_selection_limits(date_picker: Rid, min_days: c_int, max_days: c_int) void;
/// Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder).
pub extern fn Rdate_picker_set_placeholder(date_picker: Rid, text: ?[*:0]const u8) void;
/// Adds a preset to the column at the left of the calendar: a click
/// chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
/// in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
pub extern fn Rdate_picker_add_preset(date_picker: Rid, label: ?[*:0]const u8, start_year: c_int, start_month: c_int, start_day: c_int, end_year: c_int, end_month: c_int, end_day: c_int) void;
pub extern fn Rdate_picker_clear_presets(date_picker: Rid) void;
pub extern fn Rdate_picker_get_preset_count(date_picker: Rid) c_int;
pub extern fn Rtime_picker_set_time(time_picker: Rid, hour: c_int, minute: c_int, second: c_int) void;
pub extern fn Rtime_picker_get_time(time_picker: Rid, hour: ?*c_int, minute: ?*c_int, second: ?*c_int) void;
pub extern fn Rtime_picker_set_seconds_visible(time_picker: Rid, visible: c_int) void;
/// Step of the minutes for the arrows and the wheel (default 1).
pub extern fn Rtime_picker_set_minute_step(time_picker: Rid, step: c_int) void;
pub extern fn Rtime_picker_set_changed_callback(time_picker: Rid, callback: RTimeChangedCallback, user_data: ?*anyopaque) void;
/// 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML.
pub extern fn Rtime_picker_set_clock(time_picker: Rid, clock: RClock) void;
pub extern fn Rtime_picker_get_clock(time_picker: Rid) RClock;
/// The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call).
pub extern fn Rtime_picker_get_text(time_picker: Rid) ?[*:0]const u8;
/// The time zone of the time ("America/New_York", see
/// Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
/// unknown zone is refused. TimeZone="..." in XML.
pub extern fn Rtime_picker_set_time_zone(time_picker: Rid, zone: ?[*:0]const u8) void;
/// The zone set, "" for none.
pub extern fn Rtime_picker_get_time_zone(time_picker: Rid) ?[*:0]const u8;
/// Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML.
pub extern fn Rtime_picker_set_time_zone_visible(time_picker: Rid, visible: c_int) void;
/// The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML.
pub extern fn Rtime_picker_set_date(time_picker: Rid, year: c_int, month: c_int, day: c_int) void;
pub extern fn Rtime_picker_get_date(time_picker: Rid, year: ?*c_int, month: ?*c_int, day: ?*c_int) void;
/// Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time.
pub extern fn Rtime_picker_set_instant(time_picker: Rid, utc: f64) void;
/// The instant the day and the time are in the zone. A time the
/// clocks skipped is moved forward, a time they repeated is the first
/// (see Rtimezone_from_local).
pub extern fn Rtime_picker_get_instant(time_picker: Rid) f64;
/// Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now.
pub extern fn Rtoast_show(toast: Rid, text: ?[*:0]const u8, seconds: f64) void;
/// Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is).
pub extern fn Rtoast_show_kind(toast: Rid, text: ?[*:0]const u8, kind: RToastKind, seconds: f64) void;
/// Hides the newest message shown; the next one waiting comes.
pub extern fn Rtoast_hide(toast: Rid) void;
/// Hides every message, and forgets those waiting.
pub extern fn Rtoast_clear(toast: Rid) void;
pub extern fn Rtoast_is_shown(toast: Rid) c_int;
/// Returns: The messages shown and waiting.
pub extern fn Rtoast_get_count(toast: Rid) c_int;
/// Returns: The newest message shown (the last one, once hidden; the clicked one in the action callback).
pub extern fn Rtoast_get_text(toast: Rid) ?[*:0]const u8;
pub extern fn Rtoast_set_queue(toast: Rid, queue: RToastQueue) void;
pub extern fn Rtoast_get_queue(toast: Rid) RToastQueue;
/// How many messages a R_TOAST_STACK shows at once (default 3).
pub extern fn Rtoast_set_max_visible(toast: Rid, count: c_int) void;
/// The kind of the next messages (and of the message shown, with R_TOAST_REPLACE).
pub extern fn Rtoast_set_kind(toast: Rid, kind: RToastKind) void;
/// A button at the end of the next messages ("Undo"); NULL or "" removes it.
pub extern fn Rtoast_set_action_text(toast: Rid, text: ?[*:0]const u8) void;
pub extern fn Rtoast_set_action_callback(toast: Rid, callback: RToastCallback, user_data: ?*anyopaque) void;
/// Replaces the items: their texts separated by '|'.
pub extern fn Rbreadcrumb_set_items(breadcrumb: Rid, items: ?[*:0]const u8) void;
/// Returns: The index of the new item, at the end.
pub extern fn Rbreadcrumb_add_item(breadcrumb: Rid, text: ?[*:0]const u8) c_int;
/// Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked.
pub extern fn Rbreadcrumb_truncate(breadcrumb: Rid, count: c_int) void;
pub extern fn Rbreadcrumb_get_item_count(breadcrumb: Rid) c_int;
pub extern fn Rbreadcrumb_get_item_text(breadcrumb: Rid, index: c_int) ?[*:0]const u8;
pub extern fn Rbreadcrumb_set_clicked_callback(breadcrumb: Rid, callback: RBreadcrumbCallback, user_data: ?*anyopaque) void;
/// The score, from 0 to the number of stars.
pub extern fn Rrating_set_value(rating: Rid, value: f32) void;
pub extern fn Rrating_get_value(rating: Rid) f32;
/// Number of stars (default 5, at most 20).
pub extern fn Rrating_set_max(rating: Rid, max: c_int) void;
pub extern fn Rrating_get_max(rating: Rid) c_int;
/// Half stars can be chosen (a whole star by default).
pub extern fn Rrating_set_allow_half(rating: Rid, allow: c_int) void;
/// Shown only, the user cannot change it.
pub extern fn Rrating_set_read_only(rating: Rid, read_only: c_int) void;
/// Size of a star (default 18).
pub extern fn Rrating_set_star_size(rating: Rid, size: f32) void;
pub extern fn Rrating_set_changed_callback(rating: Rid, callback: RRatingChangedCallback, user_data: ?*anyopaque) void;
pub extern fn Rpagination_set_page_count(pagination: Rid, count: c_int) void;
pub extern fn Rpagination_get_page_count(pagination: Rid) c_int;
pub extern fn Rpagination_set_page(pagination: Rid, page: c_int) void;
pub extern fn Rpagination_get_page(pagination: Rid) c_int;
/// Page numbers shown around the current one (default 1).
pub extern fn Rpagination_set_siblings(pagination: Rid, siblings: c_int) void;
pub extern fn Rpagination_set_changed_callback(pagination: Rid, callback: RPageChangedCallback, user_data: ?*anyopaque) void;
pub extern fn Rplot_set_title(plot: Rid, title: ?[*:0]const u8) void;
pub extern fn Rplot_get_title(plot: Rid) ?[*:0]const u8;
/// Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index.
pub extern fn Rplot_add_series(plot: Rid, name: ?[*:0]const u8) c_int;
pub extern fn Rplot_remove_series(plot: Rid, series: c_int) void;
/// Removes every series and every drag line.
pub extern fn Rplot_clear(plot: Rid) void;
pub extern fn Rplot_get_series_count(plot: Rid) c_int;
pub extern fn Rplot_set_series_name(plot: Rid, series: c_int, name: ?[*:0]const u8) void;
pub extern fn Rplot_get_series_name(plot: Rid, series: c_int) ?[*:0]const u8;
/// Replaces the points of a series with `count` points, copied.
/// x The X of the points, or NULL: 0, 1, 2...
/// y The Y of the points. NaN leaves a gap in the line.
pub extern fn Rplot_set_series_data(plot: Rid, series: c_int, x: ?[*]const f64, y: ?[*]const f64, count: c_int) void;
/// Adds points after those of a series (x NULL: numbered after the last one).
pub extern fn Rplot_append_series_data(plot: Rid, series: c_int, x: ?[*]const f64, y: ?[*]const f64, count: c_int) void;
/// Adds one point after those of a series.
pub extern fn Rplot_add_point(plot: Rid, series: c_int, x: f64, y: f64) void;
pub extern fn Rplot_clear_series_data(plot: Rid, series: c_int) void;
pub extern fn Rplot_get_point_count(plot: Rid, series: c_int) c_int;
/// One point of a series. Returns R_FALSE when there is no such point.
pub extern fn Rplot_get_point(plot: Rid, series: c_int, index: c_int, x: ?*f64, y: ?*f64) c_int;
/// Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default).
pub extern fn Rplot_set_series_max_points(plot: Rid, series: c_int, max: c_int) void;
/// The color of a series (by default the next one of a palette of ten).
pub extern fn Rplot_set_series_color(plot: Rid, series: c_int, r: f32, g: f32, b: f32, a: f32) void;
/// How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width).
pub extern fn Rplot_set_series_line(plot: Rid, series: c_int, line: RPlotLine, width: f32) void;
/// The mark on each point and its radius (default none, 4; size 0 keeps the size).
pub extern fn Rplot_set_series_marker(plot: Rid, series: c_int, marker: RPlotMarker, size: f32) void;
/// Filled markers (the default) or only their outline.
pub extern fn Rplot_set_series_marker_filled(plot: Rid, series: c_int, filled: c_int) void;
/// Draws the line in steps: along at the height of a point, then up or down to the next.
pub extern fn Rplot_set_series_step(plot: Rid, series: c_int, step: c_int) void;
/// Shades the area between the line and zero, at this opacity (0: none, the default).
pub extern fn Rplot_set_series_fill(plot: Rid, series: c_int, opacity: f32) void;
/// The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2.
pub extern fn Rplot_set_series_axes(plot: Rid, series: c_int, x_axis: RPlotAxis, y_axis: RPlotAxis) void;
/// Shows or hides a series (the user does it with a click on its name in the legend).
pub extern fn Rplot_set_series_visible(plot: Rid, series: c_int, visible: c_int) void;
pub extern fn Rplot_is_series_visible(plot: Rid, series: c_int) c_int;
/// The name written along an axis.
pub extern fn Rplot_set_axis_label(plot: Rid, axis: RPlotAxis, label: ?[*:0]const u8) void;
pub extern fn Rplot_get_axis_label(plot: Rid, axis: RPlotAxis) ?[*:0]const u8;
pub extern fn Rplot_set_axis_scale(plot: Rid, axis: RPlotAxis, scale: RPlotScale) void;
pub extern fn Rplot_get_axis_scale(plot: Rid, axis: RPlotAxis) RPlotScale;
/// R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1).
pub extern fn Rplot_set_axis_linear_threshold(plot: Rid, axis: RPlotAxis, threshold: f64) void;
/// Shows this range of an axis; the axis then stops following the data.
pub extern fn Rplot_set_axis_range(plot: Rid, axis: RPlotAxis, min: f64, max: f64) void;
/// The range an axis shows now (after the user moved or zoomed it).
pub extern fn Rplot_get_axis_range(plot: Rid, axis: RPlotAxis, min: ?*f64, max: ?*f64) void;
/// The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again).
pub extern fn Rplot_set_axis_auto_fit(plot: Rid, axis: RPlotAxis, auto_fit: c_int) void;
pub extern fn Rplot_is_axis_auto_fit(plot: Rid, axis: RPlotAxis) c_int;
/// How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks.
pub extern fn Rplot_set_axis_format(plot: Rid, axis: RPlotAxis, format: ?[*:0]const u8) void;
/// 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default).
pub extern fn Rplot_set_axis_visible(plot: Rid, axis: RPlotAxis, visible: c_int) void;
/// Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y).
pub extern fn Rplot_set_axis_grid(plot: Rid, axis: RPlotAxis, grid: c_int) void;
/// The values grow the other way (to the left, or down).
pub extern fn Rplot_set_axis_inverted(plot: Rid, axis: RPlotAxis, inverted: c_int) void;
/// The user cannot move or zoom this axis (the application still can).
pub extern fn Rplot_set_axis_locked(plot: Rid, axis: RPlotAxis, locked: c_int) void;
/// Fits every axis that is not locked to the data, and has them follow it again (what a double click does).
pub extern fn Rplot_fit(plot: Rid) void;
/// Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT).
pub extern fn Rplot_set_legend(plot: Rid, legend: RPlotLegend) void;
/// Lines across the data through the pointer.
pub extern fn Rplot_set_crosshair(plot: Rid, crosshair: c_int) void;
/// The coordinates of the pointer in a corner of the data (on by default).
pub extern fn Rplot_set_mouse_text(plot: Rid, shown: c_int) void;
/// The values of the point under the pointer, written next to it (on by default).
pub extern fn Rplot_set_tooltips(plot: Rid, shown: c_int) void;
/// Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data.
pub extern fn Rplot_get_mouse_position(plot: Rid, x: ?*f64, y: ?*f64) c_int;
/// Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner.
pub extern fn Rplot_data_to_point(plot: Rid, x: f64, y: f64, point_x: ?*f32, point_y: ?*f32) void;
/// The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner.
pub extern fn Rplot_point_to_data(plot: Rid, point_x: f32, point_y: f32, x: ?*f64, y: ?*f64) void;
/// Adds a line across the data that the user drags: vertical at an X
/// (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
/// Its value is written on it, after `label` (may be NULL). Returns its index.
pub extern fn Rplot_add_drag_line(plot: Rid, axis: RPlotAxis, value: f64, label: ?[*:0]const u8) c_int;
pub extern fn Rplot_remove_drag_line(plot: Rid, line: c_int) void;
pub extern fn Rplot_get_drag_line_count(plot: Rid) c_int;
pub extern fn Rplot_set_drag_line_value(plot: Rid, line: c_int, value: f64) void;
pub extern fn Rplot_get_drag_line_value(plot: Rid, line: c_int) f64;
/// The color of a drag line (by default the accent of the theme).
pub extern fn Rplot_set_drag_line_color(plot: Rid, line: c_int, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rplot_set_view_changed_callback(plot: Rid, callback: RPlotViewCallback, user_data: ?*anyopaque) void;
pub extern fn Rplot_set_drag_line_callback(plot: Rid, callback: RPlotDragLineCallback, user_data: ?*anyopaque) void;
pub extern fn Rplot_set_series_toggled_callback(plot: Rid, callback: RPlotSeriesCallback, user_data: ?*anyopaque) void;
/// A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie).
pub extern fn Rchart_create(kind: RChartKind) Rid;
pub extern fn Rchart_set_kind(chart: Rid, kind: RChartKind) void;
pub extern fn Rchart_get_kind(chart: Rid) RChartKind;
/// The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers).
pub extern fn Rchart_set_title(chart: Rid, title: ?[*:0]const u8) void;
pub extern fn Rchart_get_title(chart: Rid) ?[*:0]const u8;
/// How the values are written (the gauge, the middle of a donut, what
/// the pointer shows): a printf format for one double with its unit, "%.0f%%",
/// "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
pub extern fn Rchart_set_format(chart: Rid, format: ?[*:0]const u8) void;
/// The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent).
pub extern fn Rchart_set_color(chart: Rid, r: f32, g: f32, b: f32, a: f32) void;
/// The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default).
pub extern fn Rchart_set_legend(chart: Rid, shown: c_int) void;
/// Removes the slices, the bands, the grid and the values.
pub extern fn Rchart_clear(chart: Rid) void;
/// What is under the pointer: a slice, a point of a sparkline, or a
/// cell of a heatmap as row * columns + column; -1 for nothing.
pub extern fn Rchart_get_hovered(chart: Rid) c_int;
/// Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid.
pub extern fn Rchart_add_slice(chart: Rid, label: ?[*:0]const u8, value: f64) c_int;
pub extern fn Rchart_remove_slice(chart: Rid, slice: c_int) void;
pub extern fn Rchart_get_slice_count(chart: Rid) c_int;
pub extern fn Rchart_set_slice_value(chart: Rid, slice: c_int, value: f64) void;
pub extern fn Rchart_get_slice_value(chart: Rid, slice: c_int) f64;
pub extern fn Rchart_set_slice_label(chart: Rid, slice: c_int, label: ?[*:0]const u8) void;
pub extern fn Rchart_get_slice_label(chart: Rid, slice: c_int) ?[*:0]const u8;
/// The color of a slice; an alpha of 0 gives it back its color of the palette.
pub extern fn Rchart_set_slice_color(chart: Rid, slice: c_int, r: f32, g: f32, b: f32, a: f32) void;
/// The sum of the values of the slices.
pub extern fn Rchart_get_total(chart: Rid) f64;
/// The slice lifted as selected, or -1 for none (the user selects one with a click).
pub extern fn Rchart_set_selected(chart: Rid, slice: c_int) void;
pub extern fn Rchart_get_selected(chart: Rid) c_int;
/// The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62).
pub extern fn Rchart_set_hole(chart: Rid, ratio: f32) void;
/// What the middle of a donut shows when the pointer is not over a
/// slice: `text` in large (NULL or "": the total) over `caption` in small
/// (NULL or "": none).
pub extern fn Rchart_set_center_text(chart: Rid, text: ?[*:0]const u8, caption: ?[*:0]const u8) void;
pub extern fn Rchart_set_slice_clicked_callback(chart: Rid, callback: RChartSliceCallback, user_data: ?*anyopaque) void;
/// The range of a gauge (default 0 to 100), and a fixed range for the
/// colors of a heatmap and the height of a sparkline, which otherwise follow
/// their values. min == max goes back to these defaults.
pub extern fn Rchart_set_range(chart: Rid, min: f64, max: f64) void;
/// The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline).
pub extern fn Rchart_get_range(chart: Rid, min: ?*f64, max: ?*f64) void;
/// The value of a gauge, kept within its range when drawn.
pub extern fn Rchart_set_value(chart: Rid, value: f64) void;
pub extern fn Rchart_get_value(chart: Rid) f64;
/// Colors a part of the range of a gauge (an alpha of 0: the success,
/// warning and danger colors of the theme, one after the other). The arc
/// takes the color of the band its value is in. Returns the index of the band.
pub extern fn Rchart_add_band(chart: Rid, from: f64, to: f64, r: f32, g: f32, b: f32, a: f32) c_int;
pub extern fn Rchart_clear_bands(chart: Rid) void;
pub extern fn Rchart_get_band_count(chart: Rid) c_int;
/// The cells of a heatmap: `rows` x `columns` values, row after row,
/// copied (NULL: all 0). NaN leaves a cell empty.
pub extern fn Rchart_set_grid(chart: Rid, rows: c_int, columns: c_int, values: ?[*]const f32) void;
pub extern fn Rchart_get_row_count(chart: Rid) c_int;
pub extern fn Rchart_get_column_count(chart: Rid) c_int;
pub extern fn Rchart_set_cell(chart: Rid, row: c_int, column: c_int, value: f32) void;
pub extern fn Rchart_get_cell(chart: Rid, row: c_int, column: c_int) f32;
/// The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left).
pub extern fn Rchart_set_row_labels(chart: Rid, labels: ?[*:0]const u8) void;
/// The names of the columns, separated by '|' (shown over them, as many as fit).
pub extern fn Rchart_set_column_labels(chart: Rid, labels: ?[*:0]const u8) void;
/// The name of a row or of a column, "" when it has none.
pub extern fn Rchart_get_row_label(chart: Rid, row: c_int) ?[*:0]const u8;
pub extern fn Rchart_get_column_label(chart: Rid, column: c_int) ?[*:0]const u8;
/// The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent).
pub extern fn Rchart_set_color_scale(chart: Rid, low_r: f32, low_g: f32, low_b: f32, low_a: f32, high_r: f32, high_g: f32, high_b: f32, high_a: f32) void;
pub extern fn Rchart_set_cell_clicked_callback(chart: Rid, callback: RChartCellCallback, user_data: ?*anyopaque) void;
/// The values of a sparkline, copied. NaN leaves a gap.
pub extern fn Rchart_set_values(chart: Rid, values: ?[*]const f32, count: c_int) void;
/// Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them).
pub extern fn Rchart_push_value(chart: Rid, value: f32, max_count: c_int) void;
pub extern fn Rchart_get_value_count(chart: Rid) c_int;
pub extern fn Rchart_get_value_at(chart: Rid, index: c_int) f32;
/// Shades the area under the line of a sparkline (on by default).
pub extern fn Rchart_set_fill(chart: Rid, fill: c_int) void;
/// A dot on the last value of a sparkline (on by default).
pub extern fn Rchart_set_marker(chart: Rid, shown: c_int) void;
/// R_TRUE when PDFium can be loaded (it is, the first time this is asked).
pub extern fn Rpdf_is_available() c_int;
/// Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
/// cannot: Rpdf_view_get_status tells why (a password is needed, not a
/// PDF, no PDFium). The view then shows that instead of pages.
pub extern fn Rpdf_view_load_file(view: Rid, path: ?[*:0]const u8, password: ?[*:0]const u8) c_int;
/// Same as Rpdf_view_load_file, from bytes in memory (copied).
pub extern fn Rpdf_view_load_memory(view: Rid, data: ?[*:0]const u8, data_size: usize, password: ?[*:0]const u8) c_int;
/// Closes the document: the view is empty.
pub extern fn Rpdf_view_close(view: Rid) void;
pub extern fn Rpdf_view_get_status(view: Rid) RPdfStatus;
pub extern fn Rpdf_view_get_page_count(view: Rid) c_int;
/// Size of a page in points (1/72 inch), as it is shown (its rotation applied).
pub extern fn Rpdf_view_get_page_size(view: Rid, page: c_int, width: ?*f32, height: ?*f32) void;
/// Scrolls to the top of a page; it becomes the current page.
pub extern fn Rpdf_view_set_page(view: Rid, page: c_int) void;
/// The current page: the one a third down the view.
pub extern fn Rpdf_view_get_page(view: Rid) c_int;
/// A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE.
pub extern fn Rpdf_view_set_zoom(view: Rid, zoom: f32) void;
/// The zoom the pages show at, the one a fit gives included.
pub extern fn Rpdf_view_get_zoom(view: Rid) f32;
pub extern fn Rpdf_view_set_fit(view: Rid, fit: RPdfFit) void;
pub extern fn Rpdf_view_get_fit(view: Rid) RPdfFit;
/// The title of the document (its information), "" when it has none.
pub extern fn Rpdf_view_get_title(view: Rid) ?[*:0]const u8;
/// The text of a page (UTF-8), to search it or copy it. Valid until
/// the next call for this view.
pub extern fn Rpdf_view_get_page_text(view: Rid, page: c_int) ?[*:0]const u8;
pub extern fn Rpdf_view_set_page_changed_callback(view: Rid, callback: RPdfPageChangedCallback, user_data: ?*anyopaque) void;
pub extern fn Rcarousel_create() Rid;
/// Shows a page, gliding to it when `animated` (and the animations
/// are on), at once otherwise. The page changed callback is not called.
pub extern fn Rcarousel_set_page(carousel: Rid, page: c_int, animated: c_int) void;
/// The page shown, -1 when the carousel has none.
pub extern fn Rcarousel_get_page(carousel: Rid) c_int;
/// Its children.
pub extern fn Rcarousel_get_page_count(carousel: Rid) c_int;
/// Glides to the next / previous page; nothing at the last / first one unless it loops.
pub extern fn Rcarousel_next(carousel: Rid) void;
pub extern fn Rcarousel_prev(carousel: Rid) void;
/// R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE).
pub extern fn Rcarousel_set_loop(carousel: Rid, loop: c_int) void;
pub extern fn Rcarousel_get_loop(carousel: Rid) c_int;
/// Goes to the next page by itself every `seconds` (0: never, the
/// default); after the last page it comes back to the first. It waits
/// while the pointer is on the carousel, while the pages are dragged and
/// while the keyboard is in it; a page chosen by the user starts the
/// interval again.
pub extern fn Rcarousel_set_autoplay(carousel: Rid, seconds: f64) void;
pub extern fn Rcarousel_get_autoplay(carousel: Rid) f64;
/// The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE).
pub extern fn Rcarousel_set_indicators_visible(carousel: Rid, visible: c_int) void;
pub extern fn Rcarousel_get_indicators_visible(carousel: Rid) c_int;
/// The previous / next buttons shown while the pointer is on the carousel (default R_TRUE).
pub extern fn Rcarousel_set_arrows_visible(carousel: Rid, visible: c_int) void;
pub extern fn Rcarousel_get_arrows_visible(carousel: Rid) c_int;
/// R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other.
pub extern fn Rcarousel_set_orientation(carousel: Rid, orientation: ROrientation) void;
pub extern fn Rcarousel_get_orientation(carousel: Rid) ROrientation;
pub extern fn Rcarousel_set_page_changed_callback(carousel: Rid, callback: RCarouselPageChangedCallback, user_data: ?*anyopaque) void;
/// Prints the document shown (see Rpdf_print); the job is named after its title.
pub extern fn Rpdf_view_print(view: Rid, desc: ?*const RPdfPrintDesc) c_int;
pub extern fn Rmap_view_create() Rid;
/// Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps.
pub extern fn Rmap_view_set_center(map: Rid, latitude: f64, longitude: f64) void;
/// The place at the middle of the map (longitude from -180 to 180).
pub extern fn Rmap_view_get_center(map: Rid, latitude: ?*f64, longitude: ?*f64) void;
/// The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed.
pub extern fn Rmap_view_set_zoom(map: Rid, zoom: f64) void;
pub extern fn Rmap_view_get_zoom(map: Rid) f64;
/// The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range.
pub extern fn Rmap_view_set_zoom_range(map: Rid, min_zoom: f64, max_zoom: f64) void;
pub extern fn Rmap_view_get_zoom_range(map: Rid, min_zoom: ?*f64, max_zoom: ?*f64) void;
/// Glides to a place and a zoom (at once when animations are off).
pub extern fn Rmap_view_animate_to(map: Rid, latitude: f64, longitude: f64, zoom: f64) void;
/// The place at a point of the widget.
pub extern fn Rmap_view_screen_to_latlon(map: Rid, x: f32, y: f32, latitude: ?*f64, longitude: ?*f64) void;
/// Where a place is in the widget (of the copies of the world side by side, the one nearest the middle).
pub extern fn Rmap_view_latlon_to_screen(map: Rid, latitude: f64, longitude: f64, x: ?*f32, y: ?*f32) void;
/// Called once for each tile the map needs. Answer with
/// Rmap_view_set_tile, Rmap_view_set_tile_data or Rmap_view_set_tile_failed,
/// at once or later. Setting it forgets the tiles of the previous source.
pub extern fn Rmap_view_set_tile_callback(map: Rid, callback: RMapTileCallback, user_data: ?*anyopaque) void;
/// Called when a tile asked for and not answered yet is no longer wanted (the user went elsewhere). Optional.
pub extern fn Rmap_view_set_tile_cancel_callback(map: Rid, callback: RMapTileCallback, user_data: ?*anyopaque) void;
/// The pixels of a tile: `width` x `height` RGBA8, tightly packed
/// (they are copied; any size, shown at the tile size). Thread-safe: from
/// another thread it is applied on the UI thread during the next frame.
pub extern fn Rmap_view_set_tile(map: Rid, z: c_int, x: c_int, y: c_int, rgba: ?[*]const u8, width: c_int, height: c_int) void;
/// A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe.
pub extern fn Rmap_view_set_tile_data(map: Rid, z: c_int, x: c_int, y: c_int, data: ?*const anyopaque, data_size: usize) void;
/// There is no such tile: the coarser one stays shown in its place. Thread-safe.
pub extern fn Rmap_view_set_tile_failed(map: Rid, z: c_int, x: c_int, y: c_int) void;
/// Reads the tiles from files instead of asking for them: a path
/// where {z}, {x} and {y} are replaced ({-y}: the row counted from the
/// south, as in TMS and MBTiles). The files are read and decoded on a
/// worker thread; a missing file is a tile that failed. NULL or "": the
/// tile callback again. Local files only.
pub extern fn Rmap_view_set_tile_path(map: Rid, path_template: ?[*:0]const u8) void;
pub extern fn Rmap_view_get_tile_path(map: Rid) ?[*:0]const u8;
/// Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger.
pub extern fn Rmap_view_set_tile_size(map: Rid, size: c_int) void;
pub extern fn Rmap_view_get_tile_size(map: Rid) c_int;
/// Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are always kept.
pub extern fn Rmap_view_set_cache_size(map: Rid, bytes: usize) void;
/// Memory the decoded tiles take now, in bytes.
pub extern fn Rmap_view_get_cache_usage(map: Rid) usize;
/// Forgets every tile (they are asked for again): the tiles of the source changed.
pub extern fn Rmap_view_clear_tiles(map: Rid) void;
pub extern fn Rmap_view_get_tile_state(map: Rid, z: c_int, x: c_int, y: c_int) RMapTileState;
/// Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1.
pub extern fn Rmap_view_add_marker(map: Rid, latitude: f64, longitude: f64, label: ?[*:0]const u8) c_int;
pub extern fn Rmap_view_remove_marker(map: Rid, marker: c_int) void;
pub extern fn Rmap_view_clear_markers(map: Rid) void;
pub extern fn Rmap_view_get_marker_count(map: Rid) c_int;
pub extern fn Rmap_view_set_marker_position(map: Rid, marker: c_int, latitude: f64, longitude: f64) void;
pub extern fn Rmap_view_set_marker_label(map: Rid, marker: c_int, label: ?[*:0]const u8) void;
/// The color of a pin (by default the accent of the theme).
pub extern fn Rmap_view_set_marker_color(map: Rid, marker: c_int, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rmap_view_set_marker_clicked_callback(map: Rid, callback: RMapMarkerCallback, user_data: ?*anyopaque) void;
pub extern fn Rmap_view_set_view_changed_callback(map: Rid, callback: RMapViewCallback, user_data: ?*anyopaque) void;
/// A line written in the bottom right corner: the credit most tile
/// licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
pub extern fn Rmap_view_set_attribution(map: Rid, text: ?[*:0]const u8) void;
pub extern fn Rmap_view_get_attribution(map: Rid) ?[*:0]const u8;
/// Returns: R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system).
pub extern fn Rsystem_web_view_is_supported() c_int;
pub extern fn Rsystem_web_view_create() Rid;
/// Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder.
pub extern fn Rsystem_web_view_load_url(view: Rid, url: ?[*:0]const u8) void;
/// Shows a file of the computer (an .html file, and what it refers to in its folder).
pub extern fn Rsystem_web_view_load_file(view: Rid, path: ?[*:0]const u8) void;
/// Shows HTML given as text.
/// base_url Where the relative addresses of the text are looked
/// for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
pub extern fn Rsystem_web_view_load_html(view: Rid, html: ?[*:0]const u8, base_url: ?[*:0]const u8) void;
pub extern fn Rsystem_web_view_reload(view: Rid) void;
pub extern fn Rsystem_web_view_stop(view: Rid) void;
pub extern fn Rsystem_web_view_go_back(view: Rid) void;
pub extern fn Rsystem_web_view_go_forward(view: Rid) void;
pub extern fn Rsystem_web_view_can_go_back(view: Rid) c_int;
pub extern fn Rsystem_web_view_can_go_forward(view: Rid) c_int;
/// Returns: The address of the page shown (the one asked for, where unsupported). Valid until it changes.
pub extern fn Rsystem_web_view_get_url(view: Rid) ?[*:0]const u8;
/// Returns: The title of the page, "" when it has none. Valid until it changes.
pub extern fn Rsystem_web_view_get_title(view: Rid) ?[*:0]const u8;
pub extern fn Rsystem_web_view_is_loading(view: Rid) c_int;
/// Returns: Why the last page could not be shown, or "" when all is well.
pub extern fn Rsystem_web_view_get_error(view: Rid) ?[*:0]const u8;
/// Runs JavaScript in the page; the value of its last statement is
/// the result. If it is a promise, the result is what the promise
/// resolves to. The callback (may be NULL) always comes later, never
/// during this call.
pub extern fn Rsystem_web_view_run_javascript(view: Rid, script: ?[*:0]const u8, callback: RSystemWebViewResultCallback, user_data: ?*anyopaque) void;
pub extern fn Rsystem_web_view_set_message_callback(view: Rid, callback: RSystemWebViewMessageCallback, user_data: ?*anyopaque) void;
/// Called when something happens in the page. The action of the
/// widget (Rwidget_set_action, OnChanged in XML) is fired as well each
/// time the address changes.
pub extern fn Rsystem_web_view_set_event_callback(view: Rid, callback: RSystemWebViewEventCallback, user_data: ?*anyopaque) void;
/// The view of the system, to go further than these functions:
/// a WKWebView* on macOS and iOS, an ICoreWebView2* on Windows (NULL
/// until WebView2 has made the view, a moment after it is created). NULL
/// where unsupported.
pub extern fn Rsystem_web_view_get_native_handle(view: Rid) ?*anyopaque;
/// Returns: R_TRUE when the system can play media here (the framework is there).
pub extern fn Rmedia_is_supported() c_int;
/// Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none.
pub extern fn Rmedia_get_backend_name() ?[*:0]const u8;
/// A player with nothing loaded, for sound or for pictures drawn by the application.
pub extern fn Rmedia_player_create() Rid;
/// Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it).
pub extern fn Rmedia_player_destroy(player: Rid) void;
/// Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended).
pub extern fn Rmedia_player_is_valid(player: Rid) c_int;
/// Opens a file; it is then paused at its start (R_MEDIA_LOADING,
/// then R_MEDIA_PAUSED). What was loaded before is stopped.
/// Returns: R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
pub extern fn Rmedia_player_load_file(player: Rid, path: ?[*:0]const u8) c_int;
/// Opens an address ("https://...", "file:///..."), where the system streams it.
pub extern fn Rmedia_player_load_url(player: Rid, url: ?[*:0]const u8) c_int;
/// Stops and lets go of what is loaded (R_MEDIA_EMPTY).
pub extern fn Rmedia_player_close(player: Rid) void;
/// Returns: The file or address loaded, "" when none.
pub extern fn Rmedia_player_get_source(player: Rid) ?[*:0]const u8;
/// Plays. While it loads, it plays as soon as it can; at its end, it starts again.
pub extern fn Rmedia_player_play(player: Rid) void;
pub extern fn Rmedia_player_pause(player: Rid) void;
/// Pauses and goes back to the start.
pub extern fn Rmedia_player_stop(player: Rid) void;
/// Goes to a time, in seconds from the start (playing or paused, it stays so).
pub extern fn Rmedia_player_seek(player: Rid, seconds: f64) void;
pub extern fn Rmedia_player_get_state(player: Rid) RMediaState;
/// Returns: Seconds from the start.
pub extern fn Rmedia_player_get_position(player: Rid) f64;
/// Returns: Seconds; 0 while it loads, and for a live stream.
pub extern fn Rmedia_player_get_duration(player: Rid) f64;
/// Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels.
pub extern fn Rmedia_player_get_video_size(player: Rid, width: ?*c_int, height: ?*c_int) c_int;
pub extern fn Rmedia_player_has_audio(player: Rid) c_int;
/// Returns: Why it cannot be played, "" when all is well.
pub extern fn Rmedia_player_get_error(player: Rid) ?[*:0]const u8;
/// The loudness, 0 (silent) to 1 (as recorded, the default).
pub extern fn Rmedia_player_set_volume(player: Rid, volume: f32) void;
pub extern fn Rmedia_player_get_volume(player: Rid) f32;
pub extern fn Rmedia_player_set_muted(player: Rid, muted: c_int) void;
pub extern fn Rmedia_player_is_muted(player: Rid) c_int;
/// R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent).
pub extern fn Rmedia_player_set_loop(player: Rid, loop: c_int) void;
pub extern fn Rmedia_player_get_loop(player: Rid) c_int;
/// The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can).
pub extern fn Rmedia_player_set_rate(player: Rid, rate: f32) void;
pub extern fn Rmedia_player_get_rate(player: Rid) f32;
/// The picture of now, as a texture to draw (Rdraw_image, an
/// Image): brought up to date by this call, so call it each time you
/// draw, from the UI thread. The same texture all along, while the size of
/// the picture stays the same. R_INVALID_ID before the first picture.
pub extern fn Rmedia_player_get_texture(player: Rid) Rid;
/// Returns: The pictures taken from the stream since it was loaded (a measure of the frame rate, a test).
pub extern fn Rmedia_player_get_frame_count(player: Rid) c_int;
/// Called when the player changes; `player` is the player itself, even for the player of a VideoView.
pub extern fn Rmedia_player_set_event_callback(player: Rid, callback: RMediaEventCallback, user_data: ?*anyopaque) void;
/// Plays a sound once, for the interface (a click, a chime), and
/// forgets it: the player it makes deletes itself at the end, or on an
/// error. Several play at once.
/// volume 0 to 1.
/// Returns: That player, valid until the sound ends (to stop it sooner);
/// R_INVALID_ID when it cannot be played.
pub extern fn Rsound_play(path: ?[*:0]const u8, volume: f32) Rid;
/// Stops every sound of Rsound_play.
pub extern fn Rsound_stop_all() void;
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
pub extern fn Rvideo_view_create() Rid;
/// Returns: Its player, for every Rmedia_player_* function (they also take the VideoView itself).
pub extern fn Rvideo_view_get_player(view: Rid) Rid;
/// Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays.
pub extern fn Rvideo_view_load_file(view: Rid, path: ?[*:0]const u8) c_int;
pub extern fn Rvideo_view_load_url(view: Rid, url: ?[*:0]const u8) c_int;
/// R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE.
pub extern fn Rvideo_view_set_autoplay(view: Rid, autoplay: c_int) void;
pub extern fn Rvideo_view_get_autoplay(view: Rid) c_int;
/// How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it.
pub extern fn Rvideo_view_set_stretch(view: Rid, stretch: RStretch) void;
pub extern fn Rvideo_view_get_stretch(view: Rid) RStretch;
/// R_TRUE shows the controls over the bottom of the picture (XML
/// Controls): always while it does not play, while the pointer moves
/// over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
pub extern fn Rvideo_view_set_controls(view: Rid, shown: c_int) void;
pub extern fn Rvideo_view_get_controls(view: Rid) c_int;
/// Returns: R_TRUE while the controls are shown (they hide while it plays).
pub extern fn Rvideo_view_are_controls_visible(view: Rid) c_int;
/// The controls get a full screen button, which calls this with
/// the state asked for: the application gives the view the room (hides
/// what is around it, makes its window fill the screen) and the button
/// shows the way back. NULL removes the button.
pub extern fn Rvideo_view_set_fullscreen_callback(view: Rid, callback: RVideoViewFullscreenCallback, user_data: ?*anyopaque) void;
/// The state the button shows (also set by its clicks).
pub extern fn Rvideo_view_set_fullscreen(view: Rid, fullscreen: c_int) void;
pub extern fn Rvideo_view_is_fullscreen(view: Rid) c_int;
pub extern fn Rpdf_document_create() Rid;
pub extern fn Rpdf_document_delete(document: Rid) void;
/// The information of the document, shown by readers (the title in their window).
pub extern fn Rpdf_document_set_title(document: Rid, title: ?[*:0]const u8) void;
pub extern fn Rpdf_document_set_author(document: Rid, author: ?[*:0]const u8) void;
pub extern fn Rpdf_document_set_subject(document: Rid, subject: ?[*:0]const u8) void;
/// Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size.
pub extern fn Rpdf_document_add_page(document: Rid, width: f32, height: f32) c_int;
pub extern fn Rpdf_document_get_page_count(document: Rid) c_int;
pub extern fn Rpdf_document_set_fill_color(document: Rid, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rpdf_document_set_stroke_color(document: Rid, r: f32, g: f32, b: f32, a: f32) void;
/// Width of the lines and outlines, in points (default 1).
pub extern fn Rpdf_document_set_line_width(document: Rid, width: f32) void;
/// A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint.
pub extern fn Rpdf_document_draw_rect(document: Rid, x: f32, y: f32, width: f32, height: f32, radius: f32, paint: u32) void;
/// The ellipse inside a rectangle.
pub extern fn Rpdf_document_draw_ellipse(document: Rid, x: f32, y: f32, width: f32, height: f32, paint: u32) void;
/// A line in the stroke color.
pub extern fn Rpdf_document_draw_line(document: Rid, x1: f32, y1: f32, x2: f32, y2: f32) void;
/// Adds a TrueType font (.ttf) to the document (the data is
/// copied, and embedded in the file). Returns its number for
/// Rpdf_document_set_font, -1 when it is not a TrueType font.
pub extern fn Rpdf_document_add_font(document: Rid, data: ?[*:0]const u8, data_size: usize) c_int;
pub extern fn Rpdf_document_add_font_from_file(document: Rid, path: ?[*:0]const u8) c_int;
/// The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle.
pub extern fn Rpdf_document_set_font(document: Rid, font: c_int, size: f32, style: u32) void;
/// Distance between two lines of text in the current font.
pub extern fn Rpdf_document_get_line_height(document: Rid) f32;
/// Width of a text in the current font, in points (of its widest line).
pub extern fn Rpdf_document_measure_text(document: Rid, text: ?[*:0]const u8) f32;
/// Text in the fill color, the top of its first line at y ('\n'
/// starts a line below). Returns its width.
pub extern fn Rpdf_document_draw_text(document: Rid, x: f32, y: f32, text: ?[*:0]const u8) f32;
/// Text wrapped at the spaces to fit `width`, each line placed by
/// `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
/// height it took.
pub extern fn Rpdf_document_draw_paragraph(document: Rid, x: f32, y: f32, width: f32, text: ?[*:0]const u8, align_: RHAlign) f32;
/// A picture of RGBA8 pixels stretched over a rectangle. A width or
/// height of 0 keeps the proportions of the picture; both 0: 96 pixels per inch.
pub extern fn Rpdf_document_draw_image(document: Rid, x: f32, y: f32, width: f32, height: f32, rgba: ?[*]const u8, pixels_width: c_int, pixels_height: c_int) void;
/// What a window shows (Rwindow_capture), as a picture: a report of
/// the screen, a chart. A width and height of 0: the size it has on the
/// screen. Returns R_FALSE when the window cannot be captured.
pub extern fn Rpdf_document_draw_window(document: Rid, window: Rid, x: f32, y: f32, width: f32, height: f32) c_int;
/// Writes the file. Returns R_FALSE when it cannot be written.
pub extern fn Rpdf_document_save(document: Rid, path: ?[*:0]const u8) c_int;
/// The file in memory (followed by a '\0' not counted), to release with Rmemory_free; `size` receives its length.
pub extern fn Rpdf_document_save_memory(document: Rid, size: ?*usize) ?[*:0]u8;
/// Prints a PDF document with the print system: on macOS the print
/// panel, on Windows the print dialog (the pages are drawn by PDFium, see
/// PDF VIEW), on Linux and the other systems CUPS (lp or lpr) after a
/// dialog of Raven that chooses the printer. It waits until the job is
/// sent. `desc` may be NULL. Returns R_FALSE when cancelled or when it
/// cannot print. Not in the browser.
pub extern fn Rpdf_print(desc: ?*const RPdfPrintDesc, data: ?[*:0]const u8, data_size: usize) c_int;
pub extern fn Rpdf_print_file(desc: ?*const RPdfPrintDesc, path: ?[*:0]const u8) c_int;
/// Prints a document written by the application.
pub extern fn Rpdf_document_print(document: Rid, desc: ?*const RPdfPrintDesc) c_int;
/// text Initial content, or NULL.
pub extern fn Rtext_editor_create(text: ?[*:0]const u8) Rid;
/// Replaces the whole text. The history of undo is cleared; the changed callback is not called.
pub extern fn Rtext_editor_set_text(editor: Rid, text: ?[*:0]const u8) void;
/// Returns: The whole text, lines separated by '\n'. Valid until the next call or the next edit.
pub extern fn Rtext_editor_get_text(editor: Rid) ?[*:0]const u8;
/// Returns: The number of bytes of Rtext_editor_get_text.
pub extern fn Rtext_editor_get_length(editor: Rid) c_int;
pub extern fn Rtext_editor_get_line_count(editor: Rid) c_int;
/// Returns: One line, without its line break. Valid until the next edit. NULL when `line` is out of range.
pub extern fn Rtext_editor_get_line(editor: Rid, line: c_int) ?[*:0]const u8;
/// Types a text at the cursor, replacing the selection, as the user
/// would (at every cursor when there are several): it can be undone and
/// the changed callback is called.
pub extern fn Rtext_editor_insert_text(editor: Rid, text: ?[*:0]const u8) void;
pub extern fn Rtext_editor_set_cursor(editor: Rid, line: c_int, column: c_int) void;
pub extern fn Rtext_editor_get_cursor(editor: Rid, line: ?*c_int, column: ?*c_int) void;
/// Selects from one position to another; the cursor is on the second.
pub extern fn Rtext_editor_select(editor: Rid, from_line: c_int, from_column: c_int, to_line: c_int, to_column: c_int) void;
pub extern fn Rtext_editor_select_all(editor: Rid) void;
/// Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected.
pub extern fn Rtext_editor_get_selection(editor: Rid, from_line: ?*c_int, from_column: ?*c_int, to_line: ?*c_int, to_column: ?*c_int) c_int;
/// Returns: The selected text, "" when there is none. Valid until the next call or the next edit.
pub extern fn Rtext_editor_get_selected_text(editor: Rid) ?[*:0]const u8;
/// Scrolls so that a line is visible.
pub extern fn Rtext_editor_scroll_to_line(editor: Rid, line: c_int) void;
/// Adds a cursor (a caret) to the editor; the main cursor stays
/// the main one. A cursor over another one, or at the place of another
/// caret, becomes one with it. Rtext_editor_set_cursor,
/// Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
pub extern fn Rtext_editor_add_cursor(editor: Rid, line: c_int, column: c_int) void;
/// Adds a cursor that selects from one position to another (its caret on the second).
pub extern fn Rtext_editor_add_selection(editor: Rid, from_line: c_int, from_column: c_int, to_line: c_int, to_column: c_int) void;
/// Returns: The number of cursors, the main one included (1 at least).
pub extern fn Rtext_editor_get_cursor_count(editor: Rid) c_int;
/// A cursor by its index, in the order of the text (0 for the
/// first): its caret and the anchor of its selection (the same position
/// when nothing is selected). Returns R_FALSE when `index` is out of range.
pub extern fn Rtext_editor_get_cursor_at(editor: Rid, index: c_int, line: ?*c_int, column: ?*c_int, anchor_line: ?*c_int, anchor_column: ?*c_int) c_int;
/// Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at.
pub extern fn Rtext_editor_get_main_cursor(editor: Rid) c_int;
/// Back to the main cursor alone, as Escape does.
pub extern fn Rtext_editor_clear_cursors(editor: Rid) void;
/// What Ctrl+D does: with nothing selected, selects the word at
/// each caret; else adds a cursor on the next occurrence of the main
/// selection (with its case, a whole word when it was selected so) that no
/// cursor selects, going on from the start of the text. Returns R_FALSE
/// when there is none.
pub extern fn Rtext_editor_add_next_occurrence(editor: Rid) c_int;
/// What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number.
pub extern fn Rtext_editor_select_all_occurrences(editor: Rid) c_int;
/// Folds the region that starts at a line: the lines after it, up
/// to the one before the bracket that closes it (or to the last one more
/// indented), are hidden. When the line starts none, or it is folded
/// already, the nearest region around the line is folded. Cursors in it
/// go to the end of its first line. Returns R_FALSE when there is none.
/// Line numbers stay those of the text. Folds follow the lines when text
/// is added or removed elsewhere; editing a hidden line (or the line break
/// of the first line) unfolds its region, and so does a match of the
/// search or a cursor that goes into it.
pub extern fn Rtext_editor_fold(editor: Rid, line: c_int) c_int;
/// Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there.
pub extern fn Rtext_editor_unfold(editor: Rid, line: c_int) c_int;
/// Folds every region, those inside others too.
pub extern fn Rtext_editor_fold_all(editor: Rid) void;
pub extern fn Rtext_editor_unfold_all(editor: Rid) void;
/// Returns: R_TRUE when a folded region starts at this line.
pub extern fn Rtext_editor_is_folded(editor: Rid, line: c_int) c_int;
/// Returns: R_TRUE when the line is hidden in a folded region.
pub extern fn Rtext_editor_is_line_hidden(editor: Rid, line: c_int) c_int;
/// Returns: The last line of the region that starts at a line (folded or not), -1 when it starts none.
pub extern fn Rtext_editor_get_fold_end(editor: Rid, line: c_int) c_int;
/// R_FALSE unfolds everything and stops folding: no markers, and
/// Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
/// XML: Folding="false".
pub extern fn Rtext_editor_set_folding(editor: Rid, enabled: c_int) void;
pub extern fn Rtext_editor_get_folding(editor: Rid) c_int;
pub extern fn Rtext_editor_undo(editor: Rid) void;
pub extern fn Rtext_editor_redo(editor: Rid) void;
pub extern fn Rtext_editor_can_undo(editor: Rid) c_int;
pub extern fn Rtext_editor_can_redo(editor: Rid) c_int;
/// A read-only editor can still be scrolled, selected and copied.
pub extern fn Rtext_editor_set_read_only(editor: Rid, read_only: c_int) void;
/// Long lines continue on the next row instead of scrolling sideways. Off by default.
pub extern fn Rtext_editor_set_word_wrap(editor: Rid, enabled: c_int) void;
/// Shows the line numbers in a margin. Off by default.
pub extern fn Rtext_editor_set_line_numbers(editor: Rid, enabled: c_int) void;
/// Width of a tab, in spaces (4 by default).
pub extern fn Rtext_editor_set_tab_size(editor: Rid, spaces: c_int) void;
/// R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default.
pub extern fn Rtext_editor_set_tab_inserts_spaces(editor: Rid, enabled: c_int) void;
/// The same as Rtext_editor_set_language with "XML", "C" or NULL.
pub extern fn Rtext_editor_set_syntax(editor: Rid, syntax: RSyntax) void;
/// font R_INVALID_ID uses the font of the theme (or the fixed-width
/// font, with a language).
/// size 0 uses the font size of the theme.
pub extern fn Rtext_editor_set_font(editor: Rid, font: Rid, size: f32) void;
/// Text shown, dimmed, while the editor is empty.
pub extern fn Rtext_editor_set_placeholder(editor: Rid, text: ?[*:0]const u8) void;
/// Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
/// The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
/// Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
/// program, the top of the view stays and the zoom callback is not called.
/// XML: Zoom="1.25".
pub extern fn Rtext_editor_set_zoom(editor: Rid, zoom: f32) void;
pub extern fn Rtext_editor_get_zoom(editor: Rid) f32;
/// R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false".
pub extern fn Rtext_editor_set_zoomable(editor: Rid, zoomable: c_int) void;
pub extern fn Rtext_editor_set_zoom_callback(editor: Rid, callback: RTextEditorZoomCallback, user_data: ?*anyopaque) void;
/// Declares a language, or replaces the one that has this name: to
/// add words to a built-in language, read it with Rlanguage_get, change
/// what you want and register it again. The strings are copied.
pub extern fn Rlanguage_register(desc: ?*const RLanguageDesc) c_int;
/// Reads the description of a language. The strings belong to the library. Returns R_FALSE when it is unknown.
pub extern fn Rlanguage_get(name: ?[*:0]const u8, desc: ?*RLanguageDesc) c_int;
pub extern fn Rlanguage_get_count() c_int;
pub extern fn Rlanguage_get_name(index: c_int) ?[*:0]const u8;
/// Returns: The name of the language of a file, from its extension, or NULL.
pub extern fn Rlanguage_for_file(path: ?[*:0]const u8) ?[*:0]const u8;
/// Gives the editor a language, by name ("C++", "Python"...), by
/// another usual name ("cpp", "js") or by the extension of its files
/// ("rs"). NULL or "" removes it. An editor with a language uses the
/// fixed-width font unless it was given a font.
pub extern fn Rtext_editor_set_language(editor: Rid, name: ?[*:0]const u8) void;
/// Returns: The name of the language of the editor, or "".
pub extern fn Rtext_editor_get_language(editor: Rid) ?[*:0]const u8;
/// R_TRUE makes the editor an editor of Markdown (the "Markdown"
/// language; Markdown="true" in XML): the text stays as it is written,
/// and what it formats shows while typing, strong text in bold,
/// emphasized text in italic, titles in bold, code, links and marks in
/// their colors. A label with Rlabel_set_markdown shows the same text
/// formatted. R_FALSE removes the language.
pub extern fn Rtext_editor_set_markdown(editor: Rid, enabled: c_int) void;
pub extern fn Rtext_editor_get_markdown(editor: Rid) c_int;
/// Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
/// a right click on one offers corrections (see SPELL CHECKING in
/// raven_controls.h). Only the lines shown are checked, again when they
/// change. Off by default: it is meant for prose, not for code.
pub extern fn Rtext_editor_set_spell_check(editor: Rid, enabled: c_int) void;
pub extern fn Rtext_editor_get_spell_check(editor: Rid) c_int;
/// Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
pub extern fn Rtext_editor_set_spell_language(editor: Rid, language: ?[*:0]const u8) void;
/// What the language of the editor makes of the character at a
/// position: the colors come from it. R_TOKEN_TEXT without a language.
pub extern fn Rtext_editor_get_token(editor: Rid, line: c_int, column: c_int) RToken;
/// R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default.
pub extern fn Rtext_editor_set_completion(editor: Rid, enabled: c_int) void;
/// Proposes words for what is before the cursor, as Ctrl+Space does.
pub extern fn Rtext_editor_show_completions(editor: Rid) void;
pub extern fn Rtext_editor_is_completing(editor: Rid) c_int;
pub extern fn Rtext_editor_set_completion_callback(editor: Rid, callback: RCompletionCallback, user_data: ?*anyopaque) void;
/// Adds a proposal. Only from a completion callback. Proposals that
/// do not start with the prefix are left out; the others keep the order
/// they were added in.
/// detail A few words shown beside it ("function", "int"), or NULL.
pub extern fn Rtext_editor_add_completion(editor: Rid, text: ?[*:0]const u8, detail: ?[*:0]const u8) void;
/// Adds a proposal that writes another text than the one it shows
/// and is matched on: "Threshold", listed and filtered as such, that
/// writes "Threshold(" when chosen. Only from a completion callback.
/// insert What replaces the word being typed; NULL or "" is `text`.
pub extern fn Rtext_editor_add_completion_insert(editor: Rid, text: ?[*:0]const u8, detail: ?[*:0]const u8, insert: ?[*:0]const u8) void;
/// R_FALSE leaves the words of the language and the names of the
/// text out of the proposals: only the completion callback's are listed
/// (a language server that knows better). On by default.
pub extern fn Rtext_editor_set_completion_words(editor: Rid, enabled: c_int) void;
/// R_FALSE stops the editor from closing brackets and quotes and
/// from indenting after them. On by default; it only acts with a language.
pub extern fn Rtext_editor_set_auto_pairs(editor: Rid, enabled: c_int) void;
/// Underlines a part of a line and attaches a message to it, shown
/// when the pointer rests there: an error of a compiler, a warning.
/// Markers follow their line when text is added or removed above it, and
/// go away when their own line is edited.
/// to_column -1 for the end of the line.
pub extern fn Rtext_editor_add_marker(editor: Rid, line: c_int, from_column: c_int, to_column: c_int, kind: RMarkerKind, message: ?[*:0]const u8) void;
pub extern fn Rtext_editor_clear_markers(editor: Rid) void;
pub extern fn Rtext_editor_get_marker_count(editor: Rid) c_int;
pub extern fn Rtext_editor_set_hover_callback(editor: Rid, callback: RTextEditorHoverCallback, user_data: ?*anyopaque) void;
/// Sets what is searched for, with RSearchFlags, and shows every
/// match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
/// R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
/// break finds nothing. NULL or "" clears the search. The selection does
/// not move; Rtext_editor_find_next goes to a match.
pub extern fn Rtext_editor_set_search(editor: Rid, query: ?[*:0]const u8, flags: u32) void;
/// Returns: The text searched for, "" when there is none.
pub extern fn Rtext_editor_get_search(editor: Rid) ?[*:0]const u8;
/// Returns: The RSearchFlags of the search.
pub extern fn Rtext_editor_get_search_flags(editor: Rid) u32;
/// Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing.
pub extern fn Rtext_editor_get_search_error(editor: Rid) ?[*:0]const u8;
/// Selects the next match after the selection (or the cursor),
/// going on from the start of the text after its end, and scrolls to it.
/// Returns R_FALSE when the text has no match.
pub extern fn Rtext_editor_find_next(editor: Rid) c_int;
/// The same, toward the start: the match before the selection, from the end of the text after its start.
pub extern fn Rtext_editor_find_previous(editor: Rid) c_int;
/// Returns: The number of matches in the whole text. Counted once per change of the text or of the search.
pub extern fn Rtext_editor_get_match_count(editor: Rid) c_int;
/// Returns: The index of the selected match (0 for the first in the text), -1 when the selection is not a match.
pub extern fn Rtext_editor_get_match_index(editor: Rid) c_int;
/// Where a match is: its line and the columns of its first byte and
/// of the byte after it. Returns R_FALSE when `index` is out of range.
pub extern fn Rtext_editor_get_match(editor: Rid, index: c_int, line: ?*c_int, from_column: ?*c_int, to_column: ?*c_int) c_int;
/// Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range.
pub extern fn Rtext_editor_select_match(editor: Rid, index: c_int) c_int;
/// Replaces the selected match by `replacement` (where $1 is a
/// group of a regular expression: R_SEARCH_REGEX), as one step of the
/// history, then selects the next match. When the selection is not a
/// match, only selects the next one (the user sees what will be replaced).
/// Returns R_TRUE when something was replaced. As with
/// Rtext_editor_insert_text, the changed callback is called.
pub extern fn Rtext_editor_replace(editor: Rid, replacement: ?[*:0]const u8) c_int;
/// Replaces every match by `replacement`, as a single step of the
/// history (one undo puts them all back). Returns the number of matches
/// replaced.
pub extern fn Rtext_editor_replace_all(editor: Rid, replacement: ?[*:0]const u8) c_int;
/// Opens the find bar of the editor (Ctrl+F), with the row to
/// replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
/// Text selected on one line becomes the text searched for.
/// Its texts are English unless the locale has the keys Raven.Find,
/// Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
/// ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
/// Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
/// Raven.FindToggleReplace.
pub extern fn Rtext_editor_show_find(editor: Rid, replace: c_int) void;
/// Closes the find bar; the matches are no longer shown, F3 still goes to the next one.
pub extern fn Rtext_editor_hide_find(editor: Rid) void;
pub extern fn Rtext_editor_is_find_shown(editor: Rid) c_int;
/// R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
/// Cmd+G), which then go to the shortcuts of the window: for an
/// application with its own search, built on Rtext_editor_set_search. On
/// by default. XML: FindBar="false".
pub extern fn Rtext_editor_set_find_bar(editor: Rid, enabled: c_int) void;
/// Color of a kind of token in the theme in use, instead of the
/// one Raven picks for dark and for light themes. Theme files set them
/// with <Syntax Keyword="#FF7AB2" String="..."/>.
pub extern fn Rtheme_set_token_color(token: RToken, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rtheme_get_token_color(token: RToken, r: ?*f32, g: ?*f32, b: ?*f32, a: ?*f32) void;
/// Back to the colors Raven picks.
pub extern fn Rtheme_clear_token_colors() void;
pub extern fn Rtext_editor_set_changed_callback(editor: Rid, callback: RTextEditorChangedCallback, user_data: ?*anyopaque) void;
pub extern fn Rrich_text_editor_create() Rid;
/// Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown.
pub extern fn Rrich_text_editor_set_markdown(editor: Rid, markdown: ?[*:0]const u8) void;
/// The document as Markdown; set_markdown gives the same document back. Valid until the next call.
pub extern fn Rrich_text_editor_get_markdown(editor: Rid) ?[*:0]const u8;
/// Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html.
pub extern fn Rrich_text_editor_set_html(editor: Rid, html: ?[*:0]const u8) void;
/// The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call.
pub extern fn Rrich_text_editor_get_html(editor: Rid) ?[*:0]const u8;
/// Replaces the document with plain text: a paragraph per line. Clears the history.
pub extern fn Rrich_text_editor_set_text(editor: Rid, text: ?[*:0]const u8) void;
/// The text without its looks, a line per paragraph. Valid until the next call.
pub extern fn Rrich_text_editor_get_text(editor: Rid) ?[*:0]const u8;
/// Types plain text in place of the selection, as one step of the history (the changed callback is called).
pub extern fn Rrich_text_editor_insert_text(editor: Rid, text: ?[*:0]const u8) void;
/// Puts HTML in place of the selection, as pasting it would (one step of the history).
pub extern fn Rrich_text_editor_insert_html(editor: Rid, html: ?[*:0]const u8) void;
/// Puts Markdown in place of the selection (one step of the history).
pub extern fn Rrich_text_editor_insert_markdown(editor: Rid, markdown: ?[*:0]const u8) void;
pub extern fn Rrich_text_editor_get_paragraph_count(editor: Rid) c_int;
/// The text of a paragraph, without its looks. Valid until the next call.
pub extern fn Rrich_text_editor_get_paragraph_text(editor: Rid, paragraph: c_int) ?[*:0]const u8;
pub extern fn Rrich_text_editor_get_paragraph_block(editor: Rid, paragraph: c_int) RRichTextBlock;
/// How deep an item of a list is (0: not in another list).
pub extern fn Rrich_text_editor_get_paragraph_indent(editor: Rid, paragraph: c_int) c_int;
/// The looks (RRichTextStyle) of the character at `offset` of a paragraph.
pub extern fn Rrich_text_editor_get_style_at(editor: Rid, paragraph: c_int, offset: c_int) u32;
/// Selects from the anchor to the caret (equal: no selection, the caret there).
pub extern fn Rrich_text_editor_set_selection(editor: Rid, anchor_paragraph: c_int, anchor_offset: c_int, caret_paragraph: c_int, caret_offset: c_int) void;
pub extern fn Rrich_text_editor_get_selection(editor: Rid, anchor_paragraph: ?*c_int, anchor_offset: ?*c_int, caret_paragraph: ?*c_int, caret_offset: ?*c_int) void;
pub extern fn Rrich_text_editor_select_all(editor: Rid) void;
/// The selected text, without its looks. Valid until the next call.
pub extern fn Rrich_text_editor_get_selected_text(editor: Rid) ?[*:0]const u8;
/// Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
/// over the selection; with no selection, for what is typed next at the
/// caret.
pub extern fn Rrich_text_editor_set_style(editor: Rid, style: u32, enabled: c_int) void;
/// Turns a look off where all the selection has it, else on (Ctrl+B...).
pub extern fn Rrich_text_editor_toggle_style(editor: Rid, style: u32) void;
/// The looks the whole selection has (with no selection: those
/// that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
pub extern fn Rrich_text_editor_get_style(editor: Rid) u32;
/// Makes the paragraphs of the selection of a kind. Lines of code lose their looks.
pub extern fn Rrich_text_editor_set_block(editor: Rid, block: RRichTextBlock) void;
/// The kind of the paragraph of the caret.
pub extern fn Rrich_text_editor_get_block(editor: Rid) RRichTextBlock;
/// Indents (`levels` > 0) or outdents the items of lists of the selection (Tab, Shift+Tab).
pub extern fn Rrich_text_editor_indent(editor: Rid, levels: c_int) void;
/// Makes the selection a link to `url` (NULL or "": no link any
/// more). With no selection: the link the caret is in; outside of any, the
/// address is typed as a link.
pub extern fn Rrich_text_editor_set_link(editor: Rid, url: ?[*:0]const u8) void;
/// The address of the link at the caret (or at the start of the selection), NULL when there is none.
pub extern fn Rrich_text_editor_get_link(editor: Rid) ?[*:0]const u8;
/// Opens the bar where the address of the link of the selection is typed (Ctrl+K).
pub extern fn Rrich_text_editor_edit_link(editor: Rid) void;
pub extern fn Rrich_text_editor_undo(editor: Rid) c_int;
pub extern fn Rrich_text_editor_redo(editor: Rid) c_int;
pub extern fn Rrich_text_editor_can_undo(editor: Rid) c_int;
pub extern fn Rrich_text_editor_can_redo(editor: Rid) c_int;
pub extern fn Rrich_text_editor_clear_history(editor: Rid) void;
/// The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly.
pub extern fn Rrich_text_editor_set_read_only(editor: Rid, read_only: c_int) void;
pub extern fn Rrich_text_editor_is_read_only(editor: Rid) c_int;
/// Text shown while the document is empty. XML: Placeholder.
pub extern fn Rrich_text_editor_set_placeholder(editor: Rid, text: ?[*:0]const u8) void;
/// Shows or hides the toolbar (shown by default). XML: Toolbar.
pub extern fn Rrich_text_editor_set_toolbar(editor: Rid, visible: c_int) void;
pub extern fn Rrich_text_editor_get_toolbar(editor: Rid) c_int;
/// Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts.
pub extern fn Rrich_text_editor_set_markdown_shortcuts(editor: Rid, enabled: c_int) void;
/// Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage.
pub extern fn Rrich_text_editor_set_spell_check(editor: Rid, enabled: c_int) void;
pub extern fn Rrich_text_editor_set_spell_language(editor: Rid, language: ?[*:0]const u8) void;
/// The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize.
pub extern fn Rrich_text_editor_set_font(editor: Rid, font: Rid, size: f32) void;
/// Scrolls so that the caret is seen.
pub extern fn Rrich_text_editor_scroll_to_caret(editor: Rid) void;
pub extern fn Rrich_text_editor_set_changed_callback(editor: Rid, callback: RRichTextChangedCallback, user_data: ?*anyopaque) void;
/// Called when the selection or the caret moved (to update a toolbar of the application).
pub extern fn Rrich_text_editor_set_selection_callback(editor: Rid, callback: RRichTextChangedCallback, user_data: ?*anyopaque) void;
pub extern fn Rrich_text_editor_set_link_callback(editor: Rid, callback: RRichTextLinkCallback, user_data: ?*anyopaque) void;
/// title Text shown in the bar; NULL shows the title of the window.
pub extern fn Rheader_bar_create(title: ?[*:0]const u8) Rid;
/// title NULL shows the title of the window.
pub extern fn Rheader_bar_set_title(bar: Rid, title: ?[*:0]const u8) void;
/// buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a resizable window.
pub extern fn Rheader_bar_set_buttons(bar: Rid, buttons: u32) void;
/// side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows.
/// R_HALIGN_LEFT: three round colored buttons, as on macOS. Until it is
/// set, the side is the one of the system the program runs on (left on
/// macOS, right elsewhere), whatever the look.
pub extern fn Rheader_bar_set_button_side(bar: Rid, side: RHAlign) void;
/// align R_HALIGN_CENTER (default) or R_HALIGN_LEFT.
pub extern fn Rheader_bar_set_title_align(bar: Rid, align_: RHAlign) void;
/// R_TRUE: the title sits in a dark tab hanging from the top edge of
/// the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
pub extern fn Rheader_bar_set_title_notch(bar: Rid, notch: c_int) void;
/// R_FALSE removes the background of the bar: for a header that
/// floats above the content (in an Overlay) or sits inside a glass panel.
pub extern fn Rheader_bar_set_background(bar: Rid, enabled: c_int) void;
pub extern fn Rdock_area_create() Rid;
/// Adds a panel. The dock area takes ownership of the widget.
/// title    Text of its tab.
/// side     Where it goes.
/// relative A panel of the area to split or to share tabs with, or
///                 R_INVALID_ID for the whole area (with R_DOCK_TAB: the
///                 first group of tabs).
/// size     Part of the split space given to the new panel, 0..1
///                 (0 = a half, or a quarter along the whole area).
pub extern fn Rdock_area_add_panel(area: Rid, panel: Rid, title: ?[*:0]const u8, side: RDockSide, relative: Rid, size: f32) void;
/// Moves a panel of the area somewhere else in it.
pub extern fn Rdock_area_move_panel(area: Rid, panel: Rid, side: RDockSide, relative: Rid, size: f32) void;
/// Removes a panel and deletes it.
pub extern fn Rdock_area_close_panel(area: Rid, panel: Rid) void;
pub extern fn Rdock_area_set_panel_title(area: Rid, panel: Rid, title: ?[*:0]const u8) void;
/// Icon drawn before the title of the tab of a panel (and on the chip while it is dragged).
/// texture Texture of the icon, R_INVALID_ID removes it.
/// u0,v0,u1,v1 Region of the texture (0, 0, 1, 1 : all of it).
/// tint    R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
pub extern fn Rdock_area_set_panel_icon(area: Rid, panel: Rid, texture: Rid, u0: f32, v0: f32, u1: f32, v1: f32, tint: c_int) void;
/// R_FALSE removes the close button of the tab of a panel. Panels can be closed by default.
pub extern fn Rdock_area_set_panel_closable(area: Rid, panel: Rid, closable: c_int) void;
/// Takes a panel out of the arrangement without deleting it (a
/// window of an application closed from its menu). Its tab disappears
/// and its neighbours take its place; the area remembers where it was.
pub extern fn Rdock_area_hide_panel(area: Rid, panel: Rid) void;
/// Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden).
pub extern fn Rdock_area_open_panel(area: Rid, panel: Rid) void;
/// Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab.
pub extern fn Rdock_area_is_panel_open(area: Rid, panel: Rid) c_int;
/// R_TRUE: the close button of a tab hides its panel
/// (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
/// The close callback is asked first either way.
pub extern fn Rdock_area_set_close_hides(area: Rid, hides: c_int) void;
/// Brings the tab of a panel to the front.
pub extern fn Rdock_area_show_panel(area: Rid, panel: Rid) void;
/// Returns: R_TRUE when the panel is the one shown in its group of tabs.
pub extern fn Rdock_area_is_panel_shown(area: Rid, panel: Rid) c_int;
/// R_FALSE stops the user from moving the panels (the borders can still be dragged).
pub extern fn Rdock_area_set_movable(area: Rid, movable: c_int) void;
/// Describes how the panels are arranged, as a short text to keep
/// in a settings file. Panels are named by their widget name
/// (Rwidget_set_name): unnamed panels are not part of the description.
/// Returns: A string valid until the next call.
pub extern fn Rdock_area_save_layout(area: Rid) ?[*:0]const u8;
/// Arranges the panels as a saved description says. Panels of the
/// area that the description does not name keep a place; names it has
/// that match no panel are ignored in legacy descriptions. Versioned
/// descriptions with floating cards reject unknown or duplicate names.
/// Returns: R_FALSE when the text is not a layout (nothing is changed).
pub extern fn Rdock_area_load_layout(area: Rid, layout: ?[*:0]const u8) c_int;
pub extern fn Rdock_area_set_close_callback(area: Rid, callback: RDockCloseCallback, user_data: ?*anyopaque) void;
/// Tearing: a tab dragged out of the area takes its panel to a
/// window of its own (a floating area of the same family), and a tab
/// dragged from such a window over the area docks it back where it is
/// dropped. A double click on the tab of a floating window, or closing
/// that window, puts its panels back where they were. Dragging the only
/// tab of a floating window moves the window. R_TRUE by default; XML:
/// Tearable="false". The functions of this area that take a panel also
/// work on its panels that are in floating windows.
pub extern fn Rdock_area_set_tearable(area: Rid, tearable: c_int) void;
pub extern fn Rdock_area_is_tearable(area: Rid) c_int;
/// Default for future floats/tears; existing floating panels keep their mode.
pub extern fn Rdock_area_set_float_mode(area: Rid, mode: RDockFloatMode) void;
/// How the windows of torn-off panels are made (native windows,
/// R_DOCK_FLOAT_WINDOW; in-window cards are not windows).
/// flags    RWindowFlags they are created with: R_WINDOW_NO_RESIZE,
///                 R_WINDOW_BORDERLESS, R_WINDOW_CUSTOM_HEADER and
///                 R_WINDOW_TRANSPARENT (the others are ignored).
///                 R_WINDOW_DEFAULT by default.
/// callback May be NULL: the floating area is the whole window.
/// Dragging the only tab of such a window still moves it, and closing
/// it (its header bar's close button too) docks its panels back.
pub extern fn Rdock_area_set_float_window(area: Rid, flags: u32, callback: RDockFloatWindowCallback, user_data: ?*anyopaque) void;
/// Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y. Returns its containing window.
pub extern fn Rdock_area_float_panel(area: Rid, panel: Rid, x: c_int, y: c_int) Rid;
/// A floating panel goes back where it was in the area.
pub extern fn Rdock_area_dock_panel(area: Rid, panel: Rid) void;
/// The window a floating panel is in, R_INVALID_ID when it is docked in the area.
pub extern fn Rdock_area_get_panel_window(area: Rid, panel: Rid) Rid;
pub extern fn Rdock_area_set_changed_callback(area: Rid, callback: RDockChangedCallback, user_data: ?*anyopaque) void;
pub extern fn Risland_create() Rid;
/// Unfolds or folds the island. The changed callback is not called.
pub extern fn Risland_set_expanded(island: Rid, expanded: c_int) void;
pub extern fn Risland_is_expanded(island: Rid) c_int;
/// Unfolds the island, and folds it back by itself after a while:
/// to tell something to the user. It stays open while the pointer is on it.
pub extern fn Risland_expand_for(island: Rid, seconds: f64) void;
/// R_TRUE (default): the island unfolds under the pointer and folds back when it leaves.
pub extern fn Risland_set_expand_on_hover(island: Rid, enabled: c_int) void;
/// R_TRUE (default): a click on the island unfolds or folds it.
pub extern fn Risland_set_expand_on_click(island: Rid, enabled: c_int) void;
/// R_TRUE gives the island square upper corners: a notch that hangs
/// from the edge it touches, instead of a capsule that floats under it.
pub extern fn Risland_set_attached(island: Rid, attached: c_int) void;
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
pub extern fn Risland_set_notch(island: Rid, enabled: c_int) void;
pub extern fn Risland_get_notch(island: Rid) c_int;
/// R_TRUE while the island is in the camera housing of the screen.
pub extern fn Risland_is_in_notch(island: Rid) c_int;
pub extern fn Risland_set_changed_callback(island: Rid, callback: RIslandChangedCallback, user_data: ?*anyopaque) void;
/// Shows a widget (usually an island) floating at the top of a
/// window, in the middle, above its content. The window takes ownership;
/// the previous one is deleted. R_INVALID_ID removes it. The padding of
/// its slot (Rslot_set_padding) is its distance from the top edge.
pub extern fn Rwindow_set_island(window: Rid, widget: Rid) void;
pub extern fn Rwindow_get_island(window: Rid) Rid;
/// A progress bar on the icon of the application: on the button of
/// the window in the taskbar (Windows), on the icon in the Dock (macOS),
/// on the launcher (Linux). There is one icon for the whole application in
/// the Dock and the launchers: the last window that set it is shown.
/// value From 0 to 1 (not used by NONE and INDETERMINATE).
/// Returns: R_FALSE where the system shows no progress.
pub extern fn Rwindow_set_taskbar_progress(window: Rid, state: RTaskbarProgress, value: f32) c_int;
/// Asks the user to look at the window when it is not the active
/// one: its taskbar button flashes (Windows), the icon bounces in the
/// Dock (macOS), the window is marked urgent (X11, the launchers of
/// Linux). `critical`: until the user comes to the window; otherwise a few
/// times. Nothing happens when the window is already the active one.
pub extern fn Rwindow_request_attention(window: Rid, critical: c_int) c_int;
/// A short text on the icon of the application: a number of unread
/// messages, "!". macOS: the badge of the Dock. Windows: a small round
/// icon on the taskbar buttons of the windows, drawn from the text (one
/// to three characters fit). Linux: a number only (the text is read as
/// one; anything else shows nothing). NULL or "": no badge.
pub extern fn Rtaskbar_set_badge(text: ?[*:0]const u8) c_int;
/// The menu of the icon of the application in the Dock (macOS),
/// above the entries of the system. A MENU without a parent: its
/// MenuItems fire as when chosen in a window (clicked callback, action),
/// and what changes in it shows the next time the menu opens.
/// R_INVALID_ID: none. R_FALSE where the system has no such menu.
pub extern fn Rtaskbar_set_menu(menu: Rid) c_int;
/// The tasks of the jump list of Windows (right click on the button
/// of the application in the taskbar, or on its tile in the Start menu).
/// Choosing one starts the application again with its arguments: the
/// application reads them as any other command line. count 0: none.
/// R_FALSE where there is no jump list.
pub extern fn Rtaskbar_set_jump_list(tasks: ?*const RJumpTask, count: c_int) c_int;
/// Returns: R_TRUE when the system shows tray icons: always on Windows and
/// macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
/// the desktop). An icon made where none runs yet appears when one starts.
pub extern fn Rtray_is_supported() c_int;
/// Puts an icon of the application beside the clock. While one
/// exists, the application goes on running when its last window closes
/// (Ris_running): Rquit (or the action app.quit) ends it.
/// Returns: R_INVALID_ID where the system has none.
pub extern fn Rtray_create() Rid;
pub extern fn Rtray_destroy(tray: Rid) void;
pub extern fn Rtray_is_valid(tray: Rid) c_int;
/// The picture, from tightly packed RGBA8 pixels (straight alpha);
/// the system scales it (16 to 32 pixels square fit everywhere). Copied.
pub extern fn Rtray_set_icon(tray: Rid, rgba: ?[*]const u8, width: c_int, height: c_int) void;
/// The text shown when the pointer rests on the icon (and its title for the Linux panels).
pub extern fn Rtray_set_tooltip(tray: Rid, text: ?[*:0]const u8) void;
/// The menu the system shows for the icon: on a right click
/// (Windows, Linux), on a click (macOS). A MENU without a parent, whose
/// MenuItems fire as when chosen in a window; what changes in it shows
/// the next time it opens. R_INVALID_ID: none.
pub extern fn Rtray_set_menu(tray: Rid, menu: Rid) void;
/// Called on a click: the left button (activate), the right one
/// when there is no menu, the middle one. On macOS an icon with a menu
/// opens it instead.
pub extern fn Rtray_set_clicked_callback(tray: Rid, callback: RTrayClickedCallback, user_data: ?*anyopaque) void;
/// A short text shown beside the icon (macOS menu bar), drawn by the
/// system in its own font and colors; the item widens to fit it. NULL or
/// "": the icon alone. Systems that show no text there ignore it (the
/// tooltip is the place for it).
pub extern fn Rtray_set_title(tray: Rid, text: ?[*:0]const u8) void;
/// Where the icon is on the screen, in the units and coordinates of
/// Rwindow_set_position (a window can then open just under it).
/// Returns: R_FALSE when the system does not tell (the outputs are then 0).
pub extern fn Rtray_get_rect(tray: Rid, x: ?*c_int, y: ?*c_int, width: ?*c_int, height: ?*c_int) c_int;
pub extern fn Rcolor_picker_create() Rid;
/// Sets the color (0..1 each). The callback is not called.
pub extern fn Rcolor_picker_set_color(picker: Rid, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rcolor_picker_get_color(picker: Rid, r: ?*f32, g: ?*f32, b: ?*f32, a: ?*f32) void;
/// The same color as hue (0..360), saturation and value (0..1).
/// The picker remembers the hue of a gray and the saturation of black,
/// which red, green and blue cannot tell.
pub extern fn Rcolor_picker_set_hsv(picker: Rid, hue: f32, saturation: f32, value: f32) void;
pub extern fn Rcolor_picker_get_hsv(picker: Rid, hue: ?*f32, saturation: ?*f32, value: ?*f32) void;
/// Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
/// '#' may be left out) or one of the color names of the XML attributes.
/// A code without opacity leaves the opacity as it is.
/// Returns: R_FALSE when the text is not a color (the color is unchanged).
pub extern fn Rcolor_picker_set_hex(picker: Rid, text: ?[*:0]const u8) c_int;
/// Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes.
pub extern fn Rcolor_picker_get_hex(picker: Rid) ?[*:0]const u8;
/// R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque.
pub extern fn Rcolor_picker_set_alpha_enabled(picker: Rid, enabled: c_int) void;
/// The color shown next to the current one, to compare with what
/// was there before: clicking it comes back to it. Rcolor_picker_set_color
/// does not change it; a popup picker takes it when it opens.
pub extern fn Rcolor_picker_set_previous_color(picker: Rid, r: f32, g: f32, b: f32, a: f32) void;
/// Adds a color to the row of swatches: one click takes it.
pub extern fn Rcolor_picker_add_swatch(picker: Rid, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rcolor_picker_clear_swatches(picker: Rid) void;
pub extern fn Rcolor_picker_get_swatch_count(picker: Rid) c_int;
/// R_TRUE turns the widget into a swatch that opens the picker in a popup.
pub extern fn Rcolor_picker_set_popup(picker: Rid, popup: c_int) void;
/// R_TRUE hides the code and the numbers: only the square, the strips and the swatches.
pub extern fn Rcolor_picker_set_compact(picker: Rid, compact: c_int) void;
pub extern fn Rcolor_picker_set_changed_callback(picker: Rid, callback: RColorChangedCallback, user_data: ?*anyopaque) void;
/// Red, green, blue (0..1) to hue (0..360), saturation, value (0..1).
pub extern fn Rcolor_rgb_to_hsv(r: f32, g: f32, b: f32, hue: ?*f32, saturation: ?*f32, value: ?*f32) void;
pub extern fn Rcolor_hsv_to_rgb(hue: f32, saturation: f32, value: f32, r: ?*f32, g: ?*f32, b: ?*f32) void;
pub extern fn Rtimeline_create() Rid;
/// Length of the sequence. The view and the playhead stay within 0 .. duration.
pub extern fn Rtimeline_set_duration(timeline: Rid, seconds: f64) void;
pub extern fn Rtimeline_get_duration(timeline: Rid) f64;
/// Moves the playhead. The time callback is not called.
pub extern fn Rtimeline_set_time(timeline: Rid, seconds: f64) void;
pub extern fn Rtimeline_get_time(timeline: Rid) f64;
/// Frames per second. With a frame rate the ruler counts in
/// frames ("2:12" is second 2, frame 12) and everything snaps to frames;
/// 0 (default) counts in seconds and snaps to the marks of the ruler.
pub extern fn Rtimeline_set_frame_rate(timeline: Rid, frames_per_second: f64) void;
pub extern fn Rtimeline_get_frame_rate(timeline: Rid) f64;
/// R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move).
pub extern fn Rtimeline_set_snapping(timeline: Rid, enabled: c_int) void;
/// The part of the sequence that is shown. Zooming is showing less.
pub extern fn Rtimeline_set_view(timeline: Rid, start: f64, end: f64) void;
pub extern fn Rtimeline_get_view(timeline: Rid, start: ?*f64, end: ?*f64) void;
/// Makes the playhead run by itself, at the speed of the clock,
/// calling the time callback at each frame; at the end it stops, or
/// starts again with Rtimeline_set_loop.
pub extern fn Rtimeline_set_playing(timeline: Rid, playing: c_int) void;
pub extern fn Rtimeline_is_playing(timeline: Rid) c_int;
pub extern fn Rtimeline_set_loop(timeline: Rid, loop: c_int) void;
/// Width of the column of the names of the tracks. 0 (default): fits the longest name.
pub extern fn Rtimeline_set_header_width(timeline: Rid, width: f32) void;
/// Returns: The width of the column of the names, as laid out now.
pub extern fn Rtimeline_get_header_width(timeline: Rid) f32;
/// Height of the ruler of time (and of the markers' flags band). 0 (default): automatic.
pub extern fn Rtimeline_set_ruler_height(timeline: Rid, height: f32) void;
pub extern fn Rtimeline_get_ruler_height(timeline: Rid) f32;
/// Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic.
pub extern fn Rtimeline_set_default_track_height(timeline: Rid, height: f32) void;
pub extern fn Rtimeline_get_default_track_height(timeline: Rid) f32;
/// Returns: The track, or 0. Tracks are shown in the order they were added.
pub extern fn Rtimeline_add_track(timeline: Rid, name: ?[*:0]const u8) c_int;
/// Removes a track and everything on it.
pub extern fn Rtimeline_remove_track(timeline: Rid, track: c_int) void;
pub extern fn Rtimeline_get_track_count(timeline: Rid) c_int;
/// Returns: The index-th track from the top, or 0.
pub extern fn Rtimeline_get_track(timeline: Rid, index: c_int) c_int;
pub extern fn Rtimeline_set_track_name(timeline: Rid, track: c_int, name: ?[*:0]const u8) void;
pub extern fn Rtimeline_get_track_name(timeline: Rid, track: c_int) ?[*:0]const u8;
/// Color of the clips and keys of the track that have none of their own.
pub extern fn Rtimeline_set_track_color(timeline: Rid, track: c_int, r: f32, g: f32, b: f32) void;
/// Height of the track in logical units; 0 = the default.
pub extern fn Rtimeline_set_track_height(timeline: Rid, track: c_int, height: f32) void;
/// A locked track shows its items but does not let the user change them.
pub extern fn Rtimeline_set_track_locked(timeline: Rid, track: c_int, locked: c_int) void;
/// A muted track is drawn dimmed; what muting means is up to the application.
pub extern fn Rtimeline_set_track_muted(timeline: Rid, track: c_int, muted: c_int) void;
/// A property of the look of a track: "ClipStyle" (Solid,
/// Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
/// "KeySize", "ClipRadius", "Background" (its lane), or a part and a
/// property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
/// the one of the timeline.
/// Returns: R_FALSE when the name or the value is not one.
pub extern fn Rtimeline_set_track_style(timeline: Rid, track: c_int, property: ?[*:0]const u8, value: ?[*:0]const u8) c_int;
pub extern fn Rtimeline_is_track_muted(timeline: Rid, track: c_int) c_int;
/// Returns: The clip, or 0 when the track does not exist.
pub extern fn Rtimeline_add_clip(timeline: Rid, track: c_int, start: f64, length: f64, label: ?[*:0]const u8) c_int;
/// Returns: The key, or 0.
pub extern fn Rtimeline_add_key(timeline: Rid, track: c_int, time: f64) c_int;
/// A named moment of the whole sequence, shown on the ruler and across the tracks.
pub extern fn Rtimeline_add_marker(timeline: Rid, time: f64, label: ?[*:0]const u8) c_int;
pub extern fn Rtimeline_remove_item(timeline: Rid, item: c_int) void;
/// Removes every track, clip, key and marker.
pub extern fn Rtimeline_clear(timeline: Rid) void;
pub extern fn Rtimeline_get_item_type(timeline: Rid, item: c_int) RTimelineItem;
/// Returns: The track of a clip or of a key; 0 for a marker.
pub extern fn Rtimeline_get_item_track(timeline: Rid, item: c_int) c_int;
pub extern fn Rtimeline_get_item_start(timeline: Rid, item: c_int) f64;
/// Returns: The length of a clip; 0 for a key or a marker.
pub extern fn Rtimeline_get_item_length(timeline: Rid, item: c_int) f64;
/// Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep).
pub extern fn Rtimeline_set_item(timeline: Rid, item: c_int, track: c_int, start: f64, length: f64) void;
pub extern fn Rtimeline_set_item_label(timeline: Rid, item: c_int, label: ?[*:0]const u8) void;
pub extern fn Rtimeline_get_item_label(timeline: Rid, item: c_int) ?[*:0]const u8;
pub extern fn Rtimeline_set_item_color(timeline: Rid, item: c_int, r: f32, g: f32, b: f32) void;
/// A property of the look of one clip, key or marker: "Style"
/// (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
/// property of its part ("Background", "BorderColor", "Glow",
/// "CornerRadius", "Foreground" for its label...).
pub extern fn Rtimeline_set_item_style(timeline: Rid, item: c_int, property: ?[*:0]const u8, value: ?[*:0]const u8) c_int;
/// The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML).
pub extern fn Rtimeline_set_preset(timeline: Rid, preset: RVisualPreset) void;
pub extern fn Rtimeline_get_preset(timeline: Rid) RVisualPreset;
pub extern fn Rtimeline_get_item_count(timeline: Rid) c_int;
/// Returns: The index-th item, in the order they were added, or 0.
pub extern fn Rtimeline_get_item(timeline: Rid, index: c_int) c_int;
/// Selects an item, alone or (add) with the ones already selected.
pub extern fn Rtimeline_select(timeline: Rid, item: c_int, add: c_int) void;
pub extern fn Rtimeline_clear_selection(timeline: Rid) void;
pub extern fn Rtimeline_is_selected(timeline: Rid, item: c_int) c_int;
pub extern fn Rtimeline_get_selection_count(timeline: Rid) c_int;
pub extern fn Rtimeline_get_selected(timeline: Rid, index: c_int) c_int;
pub extern fn Rtimeline_set_time_callback(timeline: Rid, callback: RTimelineTimeCallback, user_data: ?*anyopaque) void;
/// Called for each item the user moved, stretched or retimed, as
/// it happens. The action of the widget (OnChanged in XML) fires once
/// per gesture, when the button is released.
pub extern fn Rtimeline_set_changed_callback(timeline: Rid, callback: RTimelineItemCallback, user_data: ?*anyopaque) void;
/// Called when the selection changed; `item` is the item just clicked, or 0.
pub extern fn Rtimeline_set_selection_callback(timeline: Rid, callback: RTimelineItemCallback, user_data: ?*anyopaque) void;
/// Called when an item is double-clicked.
pub extern fn Rtimeline_set_activated_callback(timeline: Rid, callback: RTimelineItemCallback, user_data: ?*anyopaque) void;
/// Called when the user deletes an item (the Delete key), before
/// it is removed: its values can still be read. Without this callback the
/// Delete key does nothing: the application decides what can be deleted.
pub extern fn Rtimeline_set_removed_callback(timeline: Rid, callback: RTimelineItemCallback, user_data: ?*anyopaque) void;
pub extern fn Rnode_graph_create() Rid;
/// x,y Top-left corner of the node, in the units of the canvas.
pub extern fn Rnode_graph_add_node(graph: Rid, title: ?[*:0]const u8, x: f32, y: f32) c_int;
/// Removes a node, its pins, their links, and the widget it holds.
pub extern fn Rnode_graph_remove_node(graph: Rid, node: c_int) void;
pub extern fn Rnode_graph_clear(graph: Rid) void;
pub extern fn Rnode_graph_get_node_count(graph: Rid) c_int;
pub extern fn Rnode_graph_get_node(graph: Rid, index: c_int) c_int;
pub extern fn Rnode_graph_set_node_title(graph: Rid, node: c_int, title: ?[*:0]const u8) void;
pub extern fn Rnode_graph_get_node_title(graph: Rid, node: c_int) ?[*:0]const u8;
pub extern fn Rnode_graph_set_node_position(graph: Rid, node: c_int, x: f32, y: f32) void;
pub extern fn Rnode_graph_get_node_position(graph: Rid, node: c_int, x: ?*f32, y: ?*f32) void;
/// Size of a node on the canvas: Raven works it out from its title, its pins and its content.
pub extern fn Rnode_graph_get_node_size(graph: Rid, node: c_int, width: ?*f32, height: ?*f32) void;
/// Color of the header of the node; without one it takes the accent color of the theme.
pub extern fn Rnode_graph_set_node_color(graph: Rid, node: c_int, r: f32, g: f32, b: f32) void;
/// A property of the look of one node: "HeaderStyle" (Solid,
/// Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
/// "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
/// "Icon" (an image file shown before its title), or a part and a property
/// ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
/// one of the graph.
/// Returns: R_FALSE when the name or the value is not one.
pub extern fn Rnode_graph_set_node_style(graph: Rid, node: c_int, property: ?[*:0]const u8, value: ?[*:0]const u8) c_int;
/// Puts a widget inside the node, under its pins: the graph owns
/// it from now on. R_INVALID_ID removes (and deletes) the one it had.
pub extern fn Rnode_graph_set_node_content(graph: Rid, node: c_int, widget: Rid) void;
pub extern fn Rnode_graph_get_node_content(graph: Rid, node: c_int) Rid;
/// Name of the node, the `Name` of its XML element: what
/// <Link From="name.pin"> and Rnode_graph_find_node look for. Not shown.
pub extern fn Rnode_graph_set_node_name(graph: Rid, node: c_int, name: ?[*:0]const u8) void;
pub extern fn Rnode_graph_get_node_name(graph: Rid, node: c_int) ?[*:0]const u8;
/// Returns: The node of that name, or 0.
pub extern fn Rnode_graph_find_node(graph: Rid, name: ?[*:0]const u8) c_int;
/// Value the application attaches to a node.
pub extern fn Rnode_graph_set_node_user_data(graph: Rid, node: c_int, user_data: ?*anyopaque) void;
pub extern fn Rnode_graph_get_node_user_data(graph: Rid, node: c_int) ?*anyopaque;
/// type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0.
pub extern fn Rnode_graph_add_input(graph: Rid, node: c_int, label: ?[*:0]const u8, type_: ?[*:0]const u8) c_int;
pub extern fn Rnode_graph_add_output(graph: Rid, node: c_int, label: ?[*:0]const u8, type_: ?[*:0]const u8) c_int;
pub extern fn Rnode_graph_remove_pin(graph: Rid, pin: c_int) void;
pub extern fn Rnode_graph_get_pin_node(graph: Rid, pin: c_int) c_int;
pub extern fn Rnode_graph_is_pin_output(graph: Rid, pin: c_int) c_int;
pub extern fn Rnode_graph_get_pin_label(graph: Rid, pin: c_int) ?[*:0]const u8;
pub extern fn Rnode_graph_get_pin_type(graph: Rid, pin: c_int) ?[*:0]const u8;
/// Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label.
pub extern fn Rnode_graph_set_pin_name(graph: Rid, pin: c_int, name: ?[*:0]const u8) void;
/// Returns: The pin of a node with that name (or label), or 0.
pub extern fn Rnode_graph_find_pin(graph: Rid, node: c_int, name: ?[*:0]const u8) c_int;
/// Where a pin is on the canvas (the middle of its dot).
pub extern fn Rnode_graph_get_pin_position(graph: Rid, pin: c_int, x: ?*f32, y: ?*f32) void;
/// Returns: The index-th input (or output) of a node, or 0.
pub extern fn Rnode_graph_get_input(graph: Rid, node: c_int, index: c_int) c_int;
pub extern fn Rnode_graph_get_output(graph: Rid, node: c_int, index: c_int) c_int;
/// Color of the pins of a type and of the links between them.
pub extern fn Rnode_graph_set_type_color(graph: Rid, type_: ?[*:0]const u8, r: f32, g: f32, b: f32) void;
/// A property of the pins of a type and of their links: "Shape"
/// (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
/// "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
pub extern fn Rnode_graph_set_type_style(graph: Rid, type_: ?[*:0]const u8, property: ?[*:0]const u8, value: ?[*:0]const u8) c_int;
/// The same for one pin ("Shape", "Size", "Glow", "Color").
pub extern fn Rnode_graph_set_pin_style(graph: Rid, pin: c_int, property: ?[*:0]const u8, value: ?[*:0]const u8) c_int;
/// Links an output to an input, as the user does by dragging.
/// The connect callback is not asked.
/// Returns: The link; 0 when the pins cannot be linked (two inputs, the
/// same node, different types).
pub extern fn Rnode_graph_connect(graph: Rid, output_pin: c_int, input_pin: c_int) c_int;
pub extern fn Rnode_graph_disconnect(graph: Rid, link: c_int) void;
pub extern fn Rnode_graph_get_link_count(graph: Rid) c_int;
pub extern fn Rnode_graph_get_link(graph: Rid, index: c_int) c_int;
pub extern fn Rnode_graph_get_link_output(graph: Rid, link: c_int) c_int;
pub extern fn Rnode_graph_get_link_input(graph: Rid, link: c_int) c_int;
/// Returns: The link that arrives at an input pin, or 0.
pub extern fn Rnode_graph_get_input_link(graph: Rid, input_pin: c_int) c_int;
/// Adds a group: a titled frame behind the nodes, to say what a part
/// of the graph is for. Dragged by its title, it takes along the nodes and
/// the groups that are whole inside it; its corner resizes it. x, y: its
/// top-left corner on the canvas. Returns its number (never that of a
/// node), or 0.
pub extern fn Rnode_graph_add_group(graph: Rid, title: ?[*:0]const u8, x: f32, y: f32, width: f32, height: f32) c_int;
/// Removes a group; what it holds stays.
pub extern fn Rnode_graph_remove_group(graph: Rid, group: c_int) void;
pub extern fn Rnode_graph_get_group_count(graph: Rid) c_int;
pub extern fn Rnode_graph_get_group(graph: Rid, index: c_int) c_int;
pub extern fn Rnode_graph_set_group_title(graph: Rid, group: c_int, title: ?[*:0]const u8) void;
pub extern fn Rnode_graph_get_group_title(graph: Rid, group: c_int) ?[*:0]const u8;
/// Moves or resizes a group alone: the nodes stay where they are.
pub extern fn Rnode_graph_set_group_rect(graph: Rid, group: c_int, x: f32, y: f32, width: f32, height: f32) void;
pub extern fn Rnode_graph_get_group_rect(graph: Rid, group: c_int, x: ?*f32, y: ?*f32, width: ?*f32, height: ?*f32) void;
/// Color of the frame and of its title; a negative component restores the color of the look.
pub extern fn Rnode_graph_set_group_color(graph: Rid, group: c_int, r: f32, g: f32, b: f32) void;
pub extern fn Rnode_graph_is_group_selected(graph: Rid, group: c_int) c_int;
/// The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group).
pub extern fn Rnode_graph_get_group_at(graph: Rid, x: f32, y: f32) c_int;
/// What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit).
pub extern fn Rnode_graph_set_view(graph: Rid, center_x: f32, center_y: f32, zoom: f32) void;
pub extern fn Rnode_graph_get_view(graph: Rid, center_x: ?*f32, center_y: ?*f32, zoom: ?*f32) void;
/// Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now.
pub extern fn Rnode_graph_to_canvas(graph: Rid, x: f32, y: f32, canvas_x: ?*f32, canvas_y: ?*f32) void;
pub extern fn Rnode_graph_from_canvas(graph: Rid, canvas_x: f32, canvas_y: f32, x: ?*f32, y: ?*f32) void;
/// Moves and zooms so that every node shows.
pub extern fn Rnode_graph_frame_all(graph: Rid) void;
/// R_FALSE hides the grid of dots (shown by default).
pub extern fn Rnode_graph_set_grid_visible(graph: Rid, visible: c_int) void;
/// R_TRUE shows the whole graph, small, in the bottom right corner
/// (Minimap="true" in XML; hidden by default): its nodes in their colors,
/// and a frame around what the widget shows. A press there brings the
/// view, a drag moves it. A graph too small for it does not show it.
pub extern fn Rnode_graph_set_minimap(graph: Rid, visible: c_int) void;
pub extern fn Rnode_graph_get_minimap(graph: Rid) c_int;
/// The pulses of light that run along the links, from output to
/// input. By default they run while the pointer is over the graph, and
/// the window rests the rest of the time. R_TRUE makes them run all the
/// time (the window then draws without pause); R_FALSE stops them.
pub extern fn Rnode_graph_set_flow_visible(graph: Rid, visible: c_int) void;
/// R_TRUE: the user can look but not move, link or delete.
pub extern fn Rnode_graph_set_read_only(graph: Rid, read_only: c_int) void;
/// The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML).
pub extern fn Rnode_graph_set_preset(graph: Rid, preset: RVisualPreset) void;
pub extern fn Rnode_graph_get_preset(graph: Rid) RVisualPreset;
pub extern fn Rnode_graph_select_node(graph: Rid, node: c_int, add: c_int) void;
pub extern fn Rnode_graph_clear_selection(graph: Rid) void;
pub extern fn Rnode_graph_is_node_selected(graph: Rid, node: c_int) c_int;
pub extern fn Rnode_graph_get_selection_count(graph: Rid) c_int;
pub extern fn Rnode_graph_get_selected_node(graph: Rid, index: c_int) c_int;
pub extern fn Rnode_graph_set_connect_callback(graph: Rid, callback: RNodeGraphConnectCallback, user_data: ?*anyopaque) void;
/// Called after the user made a link, and before a link the user removed goes (its pins can still be read).
pub extern fn Rnode_graph_set_linked_callback(graph: Rid, callback: RNodeGraphItemCallback, user_data: ?*anyopaque) void;
pub extern fn Rnode_graph_set_unlinked_callback(graph: Rid, callback: RNodeGraphItemCallback, user_data: ?*anyopaque) void;
/// Called for each node the user moved, when the button is released.
pub extern fn Rnode_graph_set_moved_callback(graph: Rid, callback: RNodeGraphItemCallback, user_data: ?*anyopaque) void;
/// Called when the selection changed; `item` is the node just clicked, or 0.
pub extern fn Rnode_graph_set_selection_callback(graph: Rid, callback: RNodeGraphItemCallback, user_data: ?*anyopaque) void;
/// Called when the user deletes a node (the Delete key), before
/// it is removed. Without this callback the Delete key only removes
/// links: the application decides whether nodes can be deleted.
pub extern fn Rnode_graph_set_removed_callback(graph: Rid, callback: RNodeGraphItemCallback, user_data: ?*anyopaque) void;
/// Called for each group the user moved or resized, when the button is released; the nodes that moved with it are told as usual.
pub extern fn Rnode_graph_set_group_changed_callback(graph: Rid, callback: RNodeGraphItemCallback, user_data: ?*anyopaque) void;
/// Called when the user deletes a selected group (the Delete key),
/// before it is removed. Without this callback the Delete key leaves the
/// groups.
pub extern fn Rnode_graph_set_group_removed_callback(graph: Rid, callback: RNodeGraphItemCallback, user_data: ?*anyopaque) void;
/// Called when the user double-clicks a node (to open what it stands for).
pub extern fn Rnode_graph_set_activated_callback(graph: Rid, callback: RNodeGraphItemCallback, user_data: ?*anyopaque) void;
pub extern fn Rnode_graph_set_context_callback(graph: Rid, callback: RNodeGraphContextCallback, user_data: ?*anyopaque) void;
/// Double click on the empty canvas (`item` 0): the application acts
/// there (a search to add a node...). Without this callback it frames all nodes.
pub extern fn Rnode_graph_set_canvas_activated_callback(graph: Rid, callback: RNodeGraphPointCallback, user_data: ?*anyopaque) void;
/// A wire the user pulled from a pin was released on nothing: `item` is
/// that pin, x, y where it was dropped (to offer a node to connect it to). The
/// wire draws back as usual.
pub extern fn Rnode_graph_set_wire_dropped_callback(graph: Rid, callback: RNodeGraphPointCallback, user_data: ?*anyopaque) void;
/// A pin was clicked, not dragged (`item` is the pin, x, y on the canvas):
/// the application may link in two clicks (Rnode_graph_set_pin_emphasis shows where
/// the second may go). With this callback such a click neither detaches the wire
/// of an input nor counts as a wire dropped on nothing.
pub extern fn Rnode_graph_set_pin_clicked_callback(graph: Rid, callback: RNodeGraphPointCallback, user_data: ?*anyopaque) void;
/// The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0.
pub extern fn Rnode_graph_get_node_at(graph: Rid, x: f32, y: f32) c_int;
/// The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin).
pub extern fn Rnode_graph_get_pin_at(graph: Rid, x: f32, y: f32) c_int;
/// The link under a point of the widget, or 0 (hidden links are never under it).
pub extern fn Rnode_graph_get_link_at(graph: Rid, x: f32, y: f32) c_int;
/// R_TRUE: this input keeps every link made to it (a state that several
/// transitions enter) instead of one. Pulling a wire from it starts a new one.
pub extern fn Rnode_graph_set_pin_multiple(graph: Rid, pin: c_int, multiple: c_int) void;
/// R_TRUE: the node is running (live debug) : a soft ring breathes around it.
pub extern fn Rnode_graph_set_node_active(graph: Rid, node: c_int, active: c_int) void;
/// Color of that ring (the success color of the theme by default).
pub extern fn Rnode_graph_set_node_active_color(graph: Rid, node: c_int, r: f32, g: f32, b: f32) void;
/// R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph).
pub extern fn Rnode_graph_set_node_deletable(graph: Rid, node: c_int, deletable: c_int) void;
/// Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph).
pub extern fn Rnode_graph_set_node_shown(graph: Rid, node: c_int) void;
/// The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output.
pub extern fn Rnode_graph_set_link_shown(graph: Rid, link: c_int) void;
/// An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it.
pub extern fn Rnode_graph_set_node_icon(graph: Rid, node: c_int, texture: Rid) void;
/// A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it.
pub extern fn Rnode_graph_set_node_badge(graph: Rid, node: c_int, text: ?[*:0]const u8) void;
/// A short text in a chip of the pin's color outside the node, beside the pin
/// (left of an input, right of an output): the name of what goes out or comes in
/// there, as a net label of a schematic. NULL or "" removes it.
pub extern fn Rnode_graph_set_pin_tag(graph: Rid, pin: c_int, text: ?[*:0]const u8) void;
/// R_TRUE: the link stays (its pins are linked, the application keeps
/// it) but is not drawn and not picked: its two ends are shown otherwise (pin
/// tags naming it, as the labels of a schematic stand for a wire).
pub extern fn Rnode_graph_set_link_hidden(graph: Rid, link: c_int, hidden: c_int) void;
/// How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
/// to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
pub extern fn Rnode_graph_set_pin_emphasis(graph: Rid, pin: c_int, emphasis: c_int) void;
/// The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin.
pub extern fn Rnode_graph_get_tag_at(graph: Rid, x: f32, y: f32) c_int;
/// R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
/// thicker edge) — every tag of one net lit while the pointer is on one of them.
pub extern fn Rnode_graph_set_pin_tag_lit(graph: Rid, pin: c_int, lit: c_int) void;
/// Pin labels wider than `width` (logical units) are cut short with an
/// ellipsis and the nodes are laid out with them so (compact ports); 0, the
/// default, shows every label whole.
pub extern fn Rnode_graph_set_pin_label_width(graph: Rid, width: f32) void;
pub extern fn Rnode_graph_get_pin_label_width(graph: Rid) f32;
/// Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color.
pub extern fn Rnode_graph_set_node_badge_color(graph: Rid, node: c_int, r: f32, g: f32, b: f32) void;
pub extern fn Rblock_editor_create() Rid;
/// A kind of block, and its block in the palette. Returns its index, -1 on an error.
pub extern fn Rblock_editor_add_kind(editor: Rid, name: ?[*:0]const u8, label: ?[*:0]const u8, shape: RBlockShape, category: ?[*:0]const u8) c_int;
/// Color of the blocks of a category (Raven picks one from its name otherwise).
pub extern fn Rblock_editor_set_category_color(editor: Rid, category: ?[*:0]const u8, r: f32, g: f32, b: f32) void;
pub extern fn Rblock_editor_set_palette_visible(editor: Rid, visible: c_int) void;
/// A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error.
pub extern fn Rblock_editor_add_block(editor: Rid, kind: ?[*:0]const u8, x: f32, y: f32) c_int;
/// Removes a block and everything that hangs under it.
pub extern fn Rblock_editor_remove_block(editor: Rid, block: c_int) void;
pub extern fn Rblock_editor_clear(editor: Rid) void;
/// Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there.
pub extern fn Rblock_editor_attach(editor: Rid, block: c_int, target: c_int, place: RBlockPlace, index: c_int) c_int;
/// Takes a block (with what is under it) out: a script of its own at x, y.
pub extern fn Rblock_editor_detach(editor: Rid, block: c_int, x: f32, y: f32) void;
pub extern fn Rblock_editor_get_script_count(editor: Rid) c_int;
/// The top block of a script.
pub extern fn Rblock_editor_get_script(editor: Rid, index: c_int) c_int;
pub extern fn Rblock_editor_get_kind(editor: Rid, block: c_int) ?[*:0]const u8;
/// The block under it, 0 if none.
pub extern fn Rblock_editor_get_next(editor: Rid, block: c_int) c_int;
pub extern fn Rblock_editor_get_mouth_count(editor: Rid, block: c_int) c_int;
/// The first block in a mouth of a C block, 0 if empty.
pub extern fn Rblock_editor_get_body(editor: Rid, block: c_int, mouth: c_int) c_int;
pub extern fn Rblock_editor_get_slot_count(editor: Rid, block: c_int) c_int;
/// The value block in a slot, 0 if the slot holds a typed value.
pub extern fn Rblock_editor_get_input(editor: Rid, block: c_int, slot: c_int) c_int;
/// The typed value of a slot.
pub extern fn Rblock_editor_get_value(editor: Rid, block: c_int, slot: c_int) ?[*:0]const u8;
pub extern fn Rblock_editor_set_value(editor: Rid, block: c_int, slot: c_int, value: ?[*:0]const u8) void;
/// Where a block hangs: the block it hangs from (0: the top of a script).
pub extern fn Rblock_editor_get_parent(editor: Rid, block: c_int, place: ?*RBlockPlace, index: ?*c_int) c_int;
pub extern fn Rblock_editor_get_position(editor: Rid, block: c_int, x: ?*f32, y: ?*f32) void;
/// R_TRUE: the block is running: a halo breathes around it.
pub extern fn Rblock_editor_set_block_glow(editor: Rid, block: c_int, glow: c_int) void;
/// Every script as text (valid until the next call).
pub extern fn Rblock_editor_save(editor: Rid) ?[*:0]const u8;
/// Replaces the scripts with those of a text from Rblock_editor_save.
pub extern fn Rblock_editor_load(editor: Rid, text: ?[*:0]const u8) c_int;
pub extern fn Rblock_editor_set_changed_callback(editor: Rid, callback: RBlockEditorCallback, user_data: ?*anyopaque) void;
pub extern fn Rblock_editor_set_clicked_callback(editor: Rid, callback: RBlockEditorCallback, user_data: ?*anyopaque) void;
pub extern fn Rblock_editor_set_context_callback(editor: Rid, callback: RBlockEditorContextCallback, user_data: ?*anyopaque) void;
/// The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in).
pub extern fn Rblock_editor_set_slot_options(editor: Rid, kind: ?[*:0]const u8, slot: c_int, options: ?[*:0]const u8) void;
/// R_FALSE: the kind is not in the palette (its blocks stay where they are).
pub extern fn Rblock_editor_set_kind_visible(editor: Rid, kind: ?[*:0]const u8, visible: c_int) void;
/// A new label for a kind (a function that takes one more input...).
/// The blocks of that kind keep the values of the slots that are still there.
pub extern fn Rblock_editor_set_kind_label(editor: Rid, kind: ?[*:0]const u8, label: ?[*:0]const u8) c_int;
/// R_FALSE: the user cannot delete the block (the entry of a function). Not saved.
pub extern fn Rblock_editor_set_block_deletable(editor: Rid, block: c_int, deletable: c_int) void;
pub extern fn Rblock_editor_get_selection_count(editor: Rid) c_int;
pub extern fn Rblock_editor_get_selected(editor: Rid, index: c_int) c_int;
/// Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears).
pub extern fn Rblock_editor_select(editor: Rid, block: c_int, add: c_int) void;
/// Pan (canvas units at the top left) and zoom.
pub extern fn Rblock_editor_get_view(editor: Rid, x: ?*f32, y: ?*f32, zoom: ?*f32) void;
pub extern fn Rblock_editor_set_view(editor: Rid, x: f32, y: f32, zoom: f32) void;
/// The differences between two texts as a unified diff (the format
/// of `diff -u` and `git diff`), with `context` unchanged lines around each
/// change (3 is usual). `left_name` and `right_name` follow `---` and `+++`
/// (NULL: "a" and "b"). `flags`: RDiffFlags. It touches nothing else of
/// the library: it may be called from any thread.
/// Returns: The patch followed by a '\0' (an empty text when the texts are
/// the same), to release with Rmemory_free; NULL when a text is NULL.
/// `size` receives its length in bytes, and may be NULL.
pub extern fn Rdiff_unified(left: ?[*:0]const u8, right: ?[*:0]const u8, left_name: ?[*:0]const u8, right_name: ?[*:0]const u8, context: c_int, flags: u32, size: ?*usize) ?[*:0]u8;
/// The number of changes (runs of lines removed and / or added) between two texts. Any thread.
pub extern fn Rdiff_count_changes(left: ?[*:0]const u8, right: ?[*:0]const u8, flags: u32) c_int;
pub extern fn Rdiff_view_create() Rid;
/// The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n".
pub extern fn Rdiff_view_set_texts(diff_view: Rid, left: ?[*:0]const u8, right: ?[*:0]const u8) void;
/// Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code.
pub extern fn Rdiff_view_set_names(diff_view: Rid, left_name: ?[*:0]const u8, right_name: ?[*:0]const u8) void;
/// Compares two files. Their paths become the names unless names
/// were given. Returns: R_FALSE when a file cannot be read (it is compared
/// as empty).
pub extern fn Rdiff_view_load_files(diff_view: Rid, left_path: ?[*:0]const u8, right_path: ?[*:0]const u8) c_int;
/// Shows a patch (unified diff: the output of `git diff`, `diff -u`)
/// instead of two texts: each file with its name, each hunk with its header.
/// Returns: R_FALSE when the text holds no hunk (nothing is shown).
pub extern fn Rdiff_view_set_patch(diff_view: Rid, patch: ?[*:0]const u8) c_int;
pub extern fn Rdiff_view_set_mode(diff_view: Rid, mode: RDiffViewMode) void;
pub extern fn Rdiff_view_get_mode(diff_view: Rid) RDiffViewMode;
/// Unchanged lines shown around each change (3 by default); the
/// others are folded. A negative number shows every line.
pub extern fn Rdiff_view_set_context(diff_view: Rid, lines: c_int) void;
pub extern fn Rdiff_view_get_context(diff_view: Rid) c_int;
/// How lines are compared: RDiffFlags (0 by default). Not used by a patch.
pub extern fn Rdiff_view_set_flags(diff_view: Rid, flags: u32) void;
pub extern fn Rdiff_view_get_flags(diff_view: Rid) u32;
/// Marks the words that changed inside a changed line (default R_TRUE).
pub extern fn Rdiff_view_set_word_diff(diff_view: Rid, enabled: c_int) void;
/// Shows the numbers of the lines (default R_TRUE).
pub extern fn Rdiff_view_set_line_numbers(diff_view: Rid, visible: c_int) void;
/// Colors the code as the text editor does: a language name of
/// Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
/// NULL (default) to guess it from the extension of the names.
pub extern fn Rdiff_view_set_language(diff_view: Rid, language: ?[*:0]const u8) void;
/// The number of changes: runs of lines removed and / or added.
pub extern fn Rdiff_view_get_change_count(diff_view: Rid) c_int;
/// Where a change is: its first line and its number of lines on
/// each side (a count of 0: nothing on that side; the line is then the one
/// after which the other side's lines go). Returns: R_FALSE when there is
/// no such change.
pub extern fn Rdiff_view_get_change(diff_view: Rid, change: c_int, left_line: ?*c_int, left_count: ?*c_int, right_line: ?*c_int, right_count: ?*c_int) c_int;
/// Scrolls to a change (from 0) and marks it as the current one.
pub extern fn Rdiff_view_go_to_change(diff_view: Rid, change: c_int) void;
/// The current change, -1 before the first one is gone to.
pub extern fn Rdiff_view_get_current_change(diff_view: Rid) c_int;
/// Goes to the next / previous change. Returns: Its index, -1 when there is none.
pub extern fn Rdiff_view_next_change(diff_view: Rid) c_int;
pub extern fn Rdiff_view_prev_change(diff_view: Rid) c_int;
/// The rows shown, folds, hunk headers and notes included.
pub extern fn Rdiff_view_get_row_count(diff_view: Rid) c_int;
/// What a row shows, and the numbers of its lines (0 for a side it
/// has no line of). A fold gives the first line it hides on each side.
pub extern fn Rdiff_view_get_row(diff_view: Rid, row: c_int, left_line: ?*c_int, right_line: ?*c_int) RDiffRowKind;
/// The text of a row on one side (in unified mode the side does not
/// matter for a line); a fold, a hunk, a file or a note give their label.
/// Valid until the next call. "" when there is none.
pub extern fn Rdiff_view_get_row_text(diff_view: Rid, row: c_int, side: RDiffSide) ?[*:0]const u8;
/// Shows the lines of a fold. Returns: R_FALSE when the row is not a fold.
pub extern fn Rdiff_view_expand(diff_view: Rid, row: c_int) c_int;
/// The first row at the top of the view; Rdiff_view_scroll_to_row brings one there.
pub extern fn Rdiff_view_get_first_visible_row(diff_view: Rid) c_int;
pub extern fn Rdiff_view_scroll_to_row(diff_view: Rid, row: c_int) void;
/// Attaches a short note to a line (a review comment, an error): a
/// mark in the gutter and the text in a row under the line, which is never
/// folded away. Several notes may go to one line.
pub extern fn Rdiff_view_add_annotation(diff_view: Rid, side: RDiffSide, line: c_int, text: ?[*:0]const u8) void;
pub extern fn Rdiff_view_clear_annotations(diff_view: Rid) void;
/// The text selected by the user ("" when none), one line after another.
pub extern fn Rdiff_view_get_selected_text(diff_view: Rid) ?[*:0]const u8;
/// Called when a line or its number is clicked (the action of the widget is fired too).
pub extern fn Rdiff_view_set_line_clicked_callback(diff_view: Rid, callback: RDiffViewLineCallback, user_data: ?*anyopaque) void;
pub extern fn Rmermaid_view_create(source: ?[*:0]const u8) Rid;
/// The text of the diagram (NULL: none). It is read and laid out again.
pub extern fn Rmermaid_view_set_source(view: Rid, source: ?[*:0]const u8) void;
pub extern fn Rmermaid_view_get_source(view: Rid) ?[*:0]const u8;
/// Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be read.
pub extern fn Rmermaid_view_load_file(view: Rid, path: ?[*:0]const u8) c_int;
/// The kind of diagram read; R_MERMAID_NONE for an empty text or an error.
pub extern fn Rmermaid_view_get_kind(view: Rid) RMermaidKind;
/// The line (from 1) of the first error of the text; 0 when it was read.
pub extern fn Rmermaid_view_get_error_line(view: Rid) c_int;
/// What the error is ("unknown statement \"foo\""); "" when none.
pub extern fn Rmermaid_view_get_error(view: Rid) ?[*:0]const u8;
/// "flowchart with 12 nodes and 11 links": the accessible name of the view.
pub extern fn Rmermaid_view_get_summary(view: Rid) ?[*:0]const u8;
/// The nodes of a flowchart, state, class, ER or mindmap diagram,
/// the participants of a sequence diagram, the tasks of a Gantt chart, the
/// series of an XY chart, the periods of a timeline, the commits of a git
/// graph, or the slices of a pie.
pub extern fn Rmermaid_view_get_node_count(view: Rid) c_int;
/// A node: its name in the text, its label, and its rectangle in the
/// units of the diagram (Rmermaid_view_get_scale gives the size on screen).
/// Any pointer may be NULL. The texts are valid until the source changes.
/// Returns: R_FALSE when `index` is out of range.
pub extern fn Rmermaid_view_get_node(view: Rid, index: c_int, id: ?*?[*:0]const u8, label: ?*?[*:0]const u8, x: ?*f32, y: ?*f32, width: ?*f32, height: ?*f32) c_int;
/// Links of a flowchart, state, class, ER or mindmap diagram, Gantt dependencies, git commit links, or sequence messages.
pub extern fn Rmermaid_view_get_edge_count(view: Rid) c_int;
/// The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label.
pub extern fn Rmermaid_view_get_edge(view: Rid, index: c_int, from: ?*c_int, to: ?*c_int, label: ?*?[*:0]const u8) c_int;
/// The size of the diagram in its own units (at the font size of the widget).
pub extern fn Rmermaid_view_get_diagram_size(view: Rid, width: ?*f32, height: ?*f32) void;
pub extern fn Rmermaid_view_set_fit(view: Rid, fit: RMermaidFit) void;
pub extern fn Rmermaid_view_get_fit(view: Rid) RMermaidFit;
/// A factor applied to the size of the diagram (1 by default; 0.25 to 8).
pub extern fn Rmermaid_view_set_zoom(view: Rid, zoom: f32) void;
pub extern fn Rmermaid_view_get_zoom(view: Rid) f32;
/// The scale the diagram is drawn at: the zoom, and what the fit made of it.
pub extern fn Rmermaid_view_get_scale(view: Rid) f32;
/// Writes the view as shown as a PNG file (the window is captured,
/// Rwindow_capture). Returns: R_FALSE when the view is not in a shown
/// window, the backend cannot capture, or the file cannot be written.
pub extern fn Rmermaid_view_save_png(view: Rid, path: ?[*:0]const u8) c_int;
/// Writes the diagram as an SVG file, in the colors of the theme.
pub extern fn Rmermaid_view_save_svg(view: Rid, path: ?[*:0]const u8) c_int;
/// The diagram as an SVG document, to release with Rmemory_free.
/// `size` receives its length in bytes, and may be NULL.
pub extern fn Rmermaid_view_to_svg(view: Rid, size: ?*usize) ?[*:0]u8;
/// Reads a text without drawing it: what an editor checks as the
/// user types. Callable from any thread.
/// error_line Receives the line of the first error (from 1), 0 when none; may be NULL.
/// Returns: The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
pub extern fn Rmermaid_check(source: ?[*:0]const u8, error_line: ?*c_int) RMermaidKind;
/// What the first error of a text is ("unknown statement \"foo\""),
/// to release with Rmemory_free; NULL when the text has none. `size`
/// receives its length in bytes, and may be NULL. Callable from any thread.
pub extern fn Rmermaid_check_message(source: ?[*:0]const u8, size: ?*usize) ?[*:0]u8;
/// Shows a widget as a dialog of a window. The window takes
/// ownership of `content`: it is deleted when the dialog closes, so read
/// what you need from it before, or in `closed`.
/// The Escape key dismisses the dialog (result 0).
pub extern fn Rdialog_open(window: Rid, content: Rid, closed: RDialogClosedCallback, user_data: ?*anyopaque) void;
/// Closes the dialog that contains a widget (the content itself or
/// anything inside it: the button that was clicked).
/// result Passed to the closed callback and returned by Rdialog_run.
pub extern fn Rdialog_close(widget: Rid, result: c_int) void;
/// Shows a dialog and waits until it closes. Returns its result.
pub extern fn Rdialog_run(window: Rid, content: Rid) c_int;
/// Shows a widget as a popup over the window, its top-left corner at
/// x, y (window coordinates; moved to stay inside the window): a search box,
/// a palette, a picker. Unlike a dialog it does not block the window: a click
/// outside it, or Escape, closes it. The application keeps the content (it is
/// not deleted on close) and can open it again. `closed` (may be NULL) is
/// called when it closes, with the result given to Rpopup_close (0 when dismissed).
/// The content draws its own background (a Border with a Background...).
pub extern fn Rpopup_open(window: Rid, content: Rid, x: f32, y: f32, closed: RDialogClosedCallback, user_data: ?*anyopaque) void;
/// Closes the popup that contains a widget (the content or anything inside it).
pub extern fn Rpopup_close(widget: Rid, result: c_int) void;
/// Returns: R_TRUE while the widget is shown as a popup.
pub extern fn Rpopup_is_open(content: Rid) c_int;
/// Returns: R_TRUE while a dialog is shown in the window.
pub extern fn Rwindow_has_dialog(window: Rid) c_int;
/// Shows a message with buttons and waits for the answer.
/// window R_INVALID_ID: the first window of the application.
/// title  May be NULL.
pub extern fn Rmessage_box(window: Rid, title: ?[*:0]const u8, text: ?[*:0]const u8, buttons: RMessageButtons) RMessageResult;
/// Asks for a file to open.
/// desc May be NULL.
/// Returns: The path (UTF-8), valid until the next file dialog, or NULL when the user cancelled.
pub extern fn Rfile_dialog_open(desc: ?*const RFileDialogDesc) ?[*:0]const u8;
/// Asks where to save a file. An existing file was confirmed by the user.
pub extern fn Rfile_dialog_save(desc: ?*const RFileDialogDesc) ?[*:0]const u8;
/// Asks for a folder.
pub extern fn Rfile_dialog_select_folder(desc: ?*const RFileDialogDesc) ?[*:0]const u8;
/// What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE.
pub extern fn Rfile_dialog_get_result_count() c_int;
pub extern fn Rfile_dialog_get_result(index: c_int) ?[*:0]const u8;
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
pub extern fn Rfile_register_memory(path: ?[*:0]const u8, data: ?*const anyopaque, size: usize, copy: c_int) c_int;
pub extern fn Rfile_unregister_memory(path: ?[*:0]const u8) void;
/// R_TRUE when `path` is a file registered with Rfile_register_memory.
pub extern fn Rfile_is_memory(path: ?[*:0]const u8) c_int;
/// Whole files, with UTF-8 paths on every platform.
/// On Android and iOS, a relative path that names no file held in memory
/// and no file on disk is read from the app's package (the APK's assets/,
/// the bundle's resources), and so is every file Raven reads by its path.
/// Returns: Rfile_read: the content followed by a '\0', to release with
/// Rmemory_free; NULL when the file cannot be read. `size` may be NULL.
pub extern fn Rfile_read(path: ?[*:0]const u8, size: ?*usize) ?[*:0]u8;
pub extern fn Rfile_write(path: ?[*:0]const u8, data: ?*const anyopaque, size: usize) c_int;
pub extern fn Rfile_browser_create() Rid;
pub extern fn Rfile_browser_set_mode(browser: Rid, mode: RFileBrowserMode) void;
/// Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read.
pub extern fn Rfile_browser_set_directory(browser: Rid, path: ?[*:0]const u8) c_int;
pub extern fn Rfile_browser_get_directory(browser: Rid) ?[*:0]const u8;
/// Reads the folder again.
pub extern fn Rfile_browser_refresh(browser: Rid) void;
/// Kinds of files the user chooses from; the first one is active. The strings are copied.
pub extern fn Rfile_browser_set_filters(browser: Rid, filters: ?*const RFileFilter, count: c_int) void;
pub extern fn Rfile_browser_set_show_hidden(browser: Rid, show: c_int) void;
/// R_TRUE lets several files be selected (Ctrl and Shift with a click).
pub extern fn Rfile_browser_set_multiple(browser: Rid, multiple: c_int) void;
/// R_FALSE hides the name field, the filter list and the buttons:
/// what remains is an explorer to put in a side panel. Shown by default.
pub extern fn Rfile_browser_set_controls_visible(browser: Rid, visible: c_int) void;
/// R_FALSE hides the list of places on the left.
pub extern fn Rfile_browser_set_places_visible(browser: Rid, visible: c_int) void;
/// Name typed in the name field (save mode).
pub extern fn Rfile_browser_set_file_name(browser: Rid, name: ?[*:0]const u8) void;
/// Added to a name typed without extension, in save mode.
pub extern fn Rfile_browser_set_default_extension(browser: Rid, extension: ?[*:0]const u8) void;
/// Paths of the selected entries. The strings are valid until the selection or the folder changes.
pub extern fn Rfile_browser_get_selection_count(browser: Rid) c_int;
pub extern fn Rfile_browser_get_selection(browser: Rid, index: c_int) ?[*:0]const u8;
/// Selects an entry of the folder by its name.
pub extern fn Rfile_browser_select(browser: Rid, name: ?[*:0]const u8) void;
pub extern fn Rfile_browser_set_accepted_callback(browser: Rid, callback: RFileBrowserCallback, user_data: ?*anyopaque) void;
/// Called by the Cancel button.
pub extern fn Rfile_browser_set_cancelled_callback(browser: Rid, callback: RFileBrowserCallback, user_data: ?*anyopaque) void;
/// Called when the selection changes; `path` is the entry under the cursor, or NULL.
pub extern fn Rfile_browser_set_selection_changed_callback(browser: Rid, callback: RFileBrowserCallback, user_data: ?*anyopaque) void;
/// Returns: R_TRUE when the system took the notification.
pub extern fn Rnotification_show(title: ?[*:0]const u8, body: ?[*:0]const u8, urgency: RNotificationUrgency) c_int;
/// R_FALSE when the system shows no notifications here (Rnotification_show then always uses
/// the fallback): the null platform, no notification server on Linux, an executable outside of a
/// bundle on macOS.
pub extern fn Rnotification_is_supported() c_int;
/// Called with the notifications the system could not show; NULL: none.
pub extern fn Rnotification_set_fallback(callback: RNotificationFallback, user_data: ?*anyopaque) void;
/// Called when the user clicks a notification of Rnotification_show
/// (on the UI thread), as R_NOTIFICATION_ACTIVATED of
/// Rnotification_set_callback, which also tells which one. NULL: none.
pub extern fn Rnotification_set_clicked_callback(callback: RNotificationClickedCallback, user_data: ?*anyopaque) void;
/// Shows a notification described by `desc` (see RNotificationDesc).
/// Returns: R_TRUE when the system took it; R_FALSE when it went to the fallback (or nowhere).
pub extern fn Rnotification_show_desc(desc: ?*const RNotificationDesc) c_int;
/// Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called.
pub extern fn Rnotification_close(tag: ?[*:0]const u8) void;
pub extern fn Rnotification_set_callback(callback: RNotificationCallback, user_data: ?*anyopaque) void;
/// R_TRUE (the default): a click on a notification (not on one of
/// its buttons) brings its window back before the callback is called:
/// shown again if it was hidden or minimized, in front, with the keyboard.
/// R_FALSE: the application does what it wants in the callback.
pub extern fn Rnotification_set_bring_to_front(enabled: c_int) void;
/// A Toast that shows the notifications the system could not show,
/// with their title, icon and buttons; a click on one, or on a button, is
/// reported to Rnotification_set_callback as for the system's. Put it in
/// an Overlay (Queue="Stack" shows several at once). It takes the place
/// of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
pub extern fn Rnotification_set_fallback_toast(toast: Rid) void;
/// Whether the notifications of the system have that feature here (R_FALSE where there are none).
pub extern fn Rnotification_supports(feature: RNotificationFeature) c_int;
/// What the user answered, without asking. Cheap: the platform
/// remembers it. On iOS the status of notifications is known shortly after
/// the start (R_PERMISSION_NOT_ASKED until then).
pub extern fn Rpermission_get_status(permission: RPermission) RPermissionStatus;
/// Asks the user, with the question of the system, when the status
/// is R_PERMISSION_NOT_ASKED or R_PERMISSION_DENIED; otherwise only answers
/// with the status. Several requests for the same permission share one
/// question. `callback` may be NULL.
pub extern fn Rpermission_request(permission: RPermission, callback: RPermissionCallback, user_data: ?*anyopaque) void;
/// Opens the page of the application in the Settings of the system,
/// where the user changes what was refused for good (R_PERMISSION_BLOCKED).
/// Returns: R_FALSE when the platform has no such page.
pub extern fn Rpermission_open_settings() c_int;
/// Returns: The name of a permission or a status ("camera", "granted"...), for logs.
pub extern fn Rpermission_to_string(permission: RPermission) ?[*:0]const u8;
pub extern fn Rpermission_status_to_string(status: RPermissionStatus) ?[*:0]const u8;
/// Asks for one file to read (several with R_FILE_DIALOG_MULTIPLE). `desc` may be NULL.
pub extern fn Rfile_open_async(desc: ?*const RFileDialogDesc, callback: RDeviceCallback, user_data: ?*anyopaque) void;
/// Saves `size` bytes (copied: `data` may be freed at once) as a
/// file where the user chooses, proposed under `desc->file_name`. The
/// callback gives the file as saved: its name, and its path on desktops.
pub extern fn Rfile_save_async(desc: ?*const RFileDialogDesc, data: ?*const anyopaque, size: usize, callback: RDeviceCallback, user_data: ?*anyopaque) void;
/// Same as Rfile_save_async, for a file that already exists (a path Raven can read), copied where the user chooses.
pub extern fn Rfile_export_async(desc: ?*const RFileDialogDesc, path: ?[*:0]const u8, callback: RDeviceCallback, user_data: ?*anyopaque) void;
/// Asks for a folder: desktops only for now (R_DEVICE_UNSUPPORTED on iOS and Android).
pub extern fn Rfile_select_folder_async(desc: ?*const RFileDialogDesc, callback: RDeviceCallback, user_data: ?*anyopaque) void;
/// Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator).
pub extern fn Rcamera_is_available() c_int;
/// Shows the camera of the system to take one photo. It asks for
/// R_PERMISSION_CAMERA first when needed (R_DEVICE_DENIED when refused).
/// The photo is a JPEG file in the cache of the application, with its
/// size in pixels, upright.
pub extern fn Rcamera_take_photo(callback: RDeviceCallback, user_data: ?*anyopaque) void;
/// Shows the photo picker of the system (desktops: a file dialog for
/// images). No permission is needed: the application only sees what the
/// user picks. Each photo is a file Raven can load (iOS: converted to JPEG
/// when it is HEIC).
/// max_count How many photos may be picked; 0: no limit.
pub extern fn Rphoto_pick(max_count: c_int, callback: RDeviceCallback, user_data: ?*anyopaque) void;
/// Returns: R_TRUE when the device can play haptics (a phone; never a desktop).
pub extern fn Rhaptic_is_supported() c_int;
/// A short vibration, as the controls of the system play when
/// touched. Nothing happens where there are none, or when the user turned
/// them off. Returns: R_TRUE when it was handed to the system.
pub extern fn Rhaptic_play(haptic: RHaptic) c_int;
/// Shows the share sheet of the system with a text and / or a file,
/// to send them to another application (mail, chat, Files...). The
/// callback says R_DEVICE_DONE once something was chosen (Android: once the
/// sheet was shown; it does not tell more), R_DEVICE_CANCELLED when it was
/// closed. R_DEVICE_UNSUPPORTED on desktops.
pub extern fn Rshare_show(desc: ?*const RShareDesc, callback: RDeviceCallback, user_data: ?*anyopaque) void;
/// Sets the function that gets the answers to requests made before
/// a restart. Set it at the start, after Rinit: the answers waiting are
/// then given to it, and those that come later too, on the UI thread at a
/// later frame (never inside this call), each once. Until a callback is
/// set they are kept (Android: also across further restarts, for a day).
/// `callback` NULL keeps them again. Forgotten by Rshutdown.
pub extern fn Rdevice_set_restored_callback(callback: RDeviceRestoredCallback, user_data: ?*anyopaque) void;
/// Shows a texture. R_INVALID_ID shows nothing.
pub extern fn Rviewport_set_texture(viewport: Rid, texture: Rid) void;
/// How the texture is fitted in the widget. Default: R_STRETCH_FILL.
pub extern fn Rviewport_set_stretch(viewport: Rid, stretch: RStretch) void;
/// R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up).
pub extern fn Rviewport_set_flip_y(viewport: Rid, flip: c_int) void;
pub extern fn Rviewport_set_draw_callback(viewport: Rid, callback: RViewportDrawCallback, user_data: ?*anyopaque) void;
/// Creates (or destroys) the native child window of the viewport.
/// The viewport must already be in a window.
/// Returns: R_TRUE on success.
pub extern fn Rviewport_set_native(viewport: Rid, enabled: c_int) c_int;
/// Fills `native` with the handles of the child window.
pub extern fn Rviewport_get_native_handle(viewport: Rid, native: ?*RNativeWindow) c_int;
/// Size of the viewport in pixels after the last layout.
pub extern fn Rviewport_get_pixel_size(viewport: Rid, width: ?*c_int, height: ?*c_int) void;
pub extern fn Rviewport_set_resize_callback(viewport: Rid, callback: RViewportResizeCallback, user_data: ?*anyopaque) void;
/// R_TRUE redraws the window every frame while the viewport is
/// visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
pub extern fn Rviewport_set_realtime(viewport: Rid, realtime: c_int) void;
pub extern fn Rcustom_set_paint_callback(widget: Rid, callback: RPaintCallback, user_data: ?*anyopaque) void;
/// Reports the desired size of the widget. Without it the widget asks for 0 x 0.
pub extern fn Rcustom_set_measure_callback(widget: Rid, callback: RMeasureCallback, user_data: ?*anyopaque) void;
/// Filled rectangle with rounded corners (radius 0 = sharp).
pub extern fn Rdraw_rect(painter: ?*RPainter, x: f32, y: f32, width: f32, height: f32, radius: f32, r: f32, g: f32, b: f32, a: f32) void;
/// Soft shadow or glow: a rounded rectangle blurred by `blur` logical units.
/// Offset the rectangle for a drop shadow, or draw it under a shape for a glow.
/// Nonpositive width, height or blur draws nothing. Uses the same primitive as Border shadows.
pub extern fn Rdraw_shadow(painter: ?*RPainter, x: f32, y: f32, width: f32, height: f32, radius: f32, blur: f32, r: f32, g: f32, b: f32, a: f32) void;
/// Outline of a rounded rectangle, drawn inside its bounds.
pub extern fn Rdraw_rect_outline(painter: ?*RPainter, x: f32, y: f32, width: f32, height: f32, radius: f32, thickness: f32, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rdraw_circle(painter: ?*RPainter, center_x: f32, center_y: f32, radius: f32, r: f32, g: f32, b: f32, a: f32) void;
/// Anti-aliased line with round caps.
pub extern fn Rdraw_line(painter: ?*RPainter, x0: f32, y0: f32, x1: f32, y1: f32, thickness: f32, r: f32, g: f32, b: f32, a: f32) void;
/// Anti-aliased cubic Bezier curve from (x0, y0) to (x1, y1), pulled by two control points.
pub extern fn Rdraw_curve(painter: ?*RPainter, x0: f32, y0: f32, cx0: f32, cy0: f32, cx1: f32, cy1: f32, x1: f32, y1: f32, thickness: f32, r: f32, g: f32, b: f32, a: f32) void;
pub extern fn Rdraw_triangle(painter: ?*RPainter, x0: f32, y0: f32, x1: f32, y1: f32, x2: f32, y2: f32, r: f32, g: f32, b: f32, a: f32) void;
/// Texture stretched to a rectangle and multiplied by a tint color.
pub extern fn Rdraw_image(painter: ?*RPainter, texture: Rid, x: f32, y: f32, width: f32, height: f32, r: f32, g: f32, b: f32, a: f32) void;
/// Draws UTF-8 text; (x, y) is the top-left corner of the first line.
/// font R_INVALID_ID uses the theme font.
/// size 0 uses R_METRIC_FONT_SIZE.
pub extern fn Rdraw_text(painter: ?*RPainter, font: Rid, size: f32, x: f32, y: f32, text: ?[*:0]const u8, r: f32, g: f32, b: f32, a: f32) void;
/// Rounded rectangle of glass. It shows what was drawn before it,
/// frosted and bent along its rim, under a tint: (r, g, b) is the color of
/// the tint and `a` its strength (0 = clear glass, 1 = opaque color).
/// Works with any theme. Needs a backend that implements glass (the Vulkan
/// backend does).
pub extern fn Rdraw_glass(painter: ?*RPainter, x: f32, y: f32, width: f32, height: f32, radius: f32, r: f32, g: f32, b: f32, a: f32) void;
/// Animates a value from the paint callback of a custom widget.
/// Moves the spring toward `target` by the time elapsed since the last
/// frame and returns its value. While it moves, the window keeps drawing
/// frames by itself. The first call puts the spring on its target.
///
///     static RSpring size;                                  (zeroed)
///     float s = Rdraw_spring(painter, &size, hovered ? 1.0f : 0.0f, R_MOTION_BOUNCY);
///     Rdraw_circle(painter, cx, cy, 20.0f + 8.0f * s, ...);
pub extern fn Rdraw_spring(painter: ?*RPainter, spring: ?*RSpring, target: f32, motion: RMotion) f32;
/// Pushes a spring away from its target (units per second): it bounces back.
pub extern fn Rspring_kick(spring: ?*RSpring, velocity: f32) void;
/// Puts a spring at rest on a value, without animation.
pub extern fn Rspring_set(spring: ?*RSpring, value: f32) void;
/// Restricts the following draws to a rectangle, intersected with the current one.
pub extern fn Rdraw_push_clip_rect(painter: ?*RPainter, x: f32, y: f32, width: f32, height: f32) void;
pub extern fn Rdraw_pop_clip_rect(painter: ?*RPainter) void;
/// A shader from SPIR-V code (a fragment shader written with
/// raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
/// when the code is not SPIR-V; a backend that refuses it reports an error
/// and the effect is drawn as a rectangle.
pub extern fn Rshader_create(spirv: ?*const anyopaque, size: usize, flags: u32) Rid;
/// The same, from a .spv file (UTF-8 path, relative to the current folder).
pub extern fn Rshader_create_from_file(path: ?[*:0]const u8, flags: u32) Rid;
pub extern fn Rshader_destroy(shader: Rid) void;
pub extern fn Rshader_is_valid(shader: Rid) c_int;
pub extern fn Rshader_get_flags(shader: Rid) u32;
/// A built-in effect, created the first time it is asked for.
pub extern fn Reffect_get(effect: REffect) Rid;
/// A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID.
pub extern fn Reffect_find(name: ?[*:0]const u8) Rid;
pub extern fn Reffect_get_name(effect: REffect) ?[*:0]const u8;
/// Its colors and parameters when nothing else is given (Rshader_look_init uses them).
pub extern fn Reffect_get_defaults(effect: REffect, look: ?*RShaderLook) void;
/// White to white, no parameter, no texture, square corners, animated when the shader is.
pub extern fn Rshader_look_init(look: ?*RShaderLook) void;
/// Fills a look with the defaults of the shader when it is a built-in effect (else Rshader_look_init).
pub extern fn Rshader_look_defaults(shader: Rid, look: ?*RShaderLook) void;
/// From a paint callback: draws the effect over a rectangle of the
/// widget (logical units, from its top left corner).
pub extern fn Rdraw_shader(painter: ?*RPainter, shader: Rid, x: f32, y: f32, width: f32, height: f32, look: ?*const RShaderLook) void;
/// The background of a border becomes an effect (its Background,
/// if any, is drawn under it; its child over it). R_INVALID_ID removes it.
/// XML: Effect="aurora" or Effect="file.spv", EffectColor, EffectColor2,
/// EffectParams="a,b,c,d", EffectAnimate, EffectBackdrop (for a file).
pub extern fn Rborder_set_effect(border: Rid, shader: Rid, look: ?*const RShaderLook) void;
pub extern fn Rborder_get_effect(border: Rid) Rid;
/// Creates a window from a document whose root element is <Window>.
/// xml  UTF-8 text. It does not need to be null-terminated.
/// size Size of the text in bytes.
/// Returns: The window, or R_INVALID_ID. Parse errors are reported with
///         their line and column through the error callback (R_ERROR_XML).
pub extern fn Rwindow_create_from_xml(xml: ?[*:0]const u8, size: usize) Rid;
pub extern fn Rwindow_create_from_xml_file(path: ?[*:0]const u8) Rid;
/// Creates a widget tree from a document whose root element is a
/// widget. The caller owns the returned widget until it is added to a parent.
pub extern fn Rwidget_create_from_xml(xml: ?[*:0]const u8, size: usize) Rid;
pub extern fn Rwidget_create_from_xml_file(path: ?[*:0]const u8) Rid;
/// A folder looked into after the one of the document (see above),
/// and the first one for the documents given from memory. NULL or "": none.
pub extern fn Rxml_set_base_path(path: ?[*:0]const u8) void;
/// Turns auto-loading on or off (see above). It is on by default;
/// the environment variable RAVEN_AUTO_LOAD=0 turns it off without
/// rebuilding. Turned off, the register functions are the only way in;
/// the places where paths are looked for stay the same.
pub extern fn Rxml_set_auto_load(enabled: c_int) void;
pub extern fn Rxml_get_auto_load() c_int;
/// Turns live reload on or off. It is on by default, except in
/// the browser (Emscripten), where watching files would keep the page
/// drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
/// default without rebuilding. When off, files are never looked at again.
pub extern fn Rxml_set_live_reload(enabled: c_int) void;
pub extern fn Rxml_get_live_reload() c_int;
pub extern fn Rxml_set_reload_callback(callback: RXmlReloadCallback, user_data: ?*anyopaque) void;
/// Looks at the files now, without waiting for the next look
/// (there are five per second), even when live reload is off.
/// Returns: The number of files found changed.
pub extern fn Rxml_check_files() c_int;
/// Reads the <Widget Name="..."> declarations of a document (its
/// root, or the children of a <Widgets> root) so that the tags they
/// declare can be used in the documents loaded afterwards.
/// Returns: The number of tags declared.
pub extern fn Rxml_register_widgets(xml: ?[*:0]const u8, size: usize) c_int;
pub extern fn Rxml_register_widgets_from_file(path: ?[*:0]const u8) c_int;
pub extern fn Rxml_unregister_widget(name: ?[*:0]const u8) void;
pub extern fn Rxml_is_widget_registered(name: ?[*:0]const u8) c_int;
/// The declared tags, for tools that list them.
pub extern fn Rxml_get_registered_widget_count() c_int;
pub extern fn Rxml_get_registered_widget_name(index: c_int) ?[*:0]const u8;
/// Registers a tag (or replaces what it was registered with).
/// Returns: R_FALSE when the name is the one of a widget of Raven, or when too many tags are registered (64).
pub extern fn Rxml_register_tag(tag: ?[*:0]const u8, create: RXmlTagCreateCallback, set_attribute: RXmlTagAttributeCallback, user_data: ?*anyopaque) c_int;
pub extern fn Rxml_unregister_tag(tag: ?[*:0]const u8) void;
pub extern fn Rxml_is_tag_registered(tag: ?[*:0]const u8) c_int;
/// The path of a file named in a document: as the attributes
/// Source of Raven read it, looked for where files are looked for (see
/// Rxml_set_base_path): the folder of the document being loaded (while it
/// loads) and its subfolders, the base path, the current folder, PATH.
/// When no place holds it, the path it would have next to the document
/// (else in the base path). For the attributes of the tags made by code
/// that name files.
/// Returns: The path; valid until the next call.
pub extern fn Rxml_resolve_path(path: ?[*:0]const u8) ?[*:0]const u8;
/// Sets a property from text, with the names and value syntax of the
/// XML attributes. Handy for scripting and data-driven tools.
/// Returns: R_TRUE when the attribute exists for this widget and the value is valid.
pub extern fn Rwidget_set_attribute(widget: Rid, name: ?[*:0]const u8, value: ?[*:0]const u8) c_int;
/// A new document with one element.
pub extern fn Rxml_document_create(root_tag: ?[*:0]const u8) Rid;
/// Reads a text into a document. Comments are kept.
/// error When not NULL, a mistake in the text is described there
/// and nothing is reported; when NULL it goes to the error callback.
/// Returns: The document, or R_INVALID_ID.
pub extern fn Rxml_document_parse(xml: ?[*:0]const u8, size: usize, error_: ?*RXmlError) Rid;
/// Reads a file. The paths written in it are relative to its folder.
pub extern fn Rxml_document_load(path: ?[*:0]const u8) Rid;
/// Releases a document and its nodes. What was built from it lives on.
pub extern fn Rxml_document_destroy(document: Rid) void;
pub extern fn Rxml_document_is_valid(document: Rid) c_int;
pub extern fn Rxml_document_get_root(document: Rid) Rid;
/// Writes the document as text, one element per line, indented
/// with tabs. Rxml_node_get_line then says where each node was written.
/// Returns: The text, valid until the next call for this document or its destruction.
pub extern fn Rxml_document_to_string(document: Rid) ?[*:0]const u8;
pub extern fn Rxml_document_save(document: Rid, path: ?[*:0]const u8) c_int;
/// Builds the widgets the document describes, as
/// Rwidget_create_from_xml does. When the root is a <Window>, builds what
/// the window would show (R_INVALID_ID when it is empty).
pub extern fn Rxml_document_create_widget(document: Rid) Rid;
/// Builds the window the document describes, as Rwindow_create_from_xml does.
pub extern fn Rxml_document_create_window(document: Rid) Rid;
pub extern fn Rxml_node_is_valid(node: Rid) c_int;
pub extern fn Rxml_node_get_document(node: Rid) Rid;
/// Returns: The tag of an element, "" for a comment.
pub extern fn Rxml_node_get_tag(node: Rid) ?[*:0]const u8;
pub extern fn Rxml_node_set_tag(node: Rid, tag: ?[*:0]const u8) void;
pub extern fn Rxml_node_is_comment(node: Rid) c_int;
/// The text inside an element (<Label>this</Label>), or the text of a comment.
pub extern fn Rxml_node_get_text(node: Rid) ?[*:0]const u8;
pub extern fn Rxml_node_set_text(node: Rid, text: ?[*:0]const u8) void;
pub extern fn Rxml_node_get_parent(node: Rid) Rid;
pub extern fn Rxml_node_get_child_count(node: Rid) c_int;
pub extern fn Rxml_node_get_child(node: Rid, index: c_int) Rid;
/// Returns: The place of a node among the children of its parent; 0 for the root.
pub extern fn Rxml_node_get_index(node: Rid) c_int;
/// index Where among the children; -1 for the end.
/// Returns: The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
///         deeper than a document can be: 256 levels under the root, as
///         when a text is read. The same holds for the functions below.
pub extern fn Rxml_node_add_child(parent: Rid, tag: ?[*:0]const u8, index: c_int) Rid;
pub extern fn Rxml_node_add_comment(parent: Rid, text: ?[*:0]const u8, index: c_int) Rid;
/// Reads a piece of XML (one element and what it contains) and
/// adds it: what a palette, a paste or a template inserts.
pub extern fn Rxml_node_add_xml(parent: Rid, xml: ?[*:0]const u8, size: usize, index: c_int) Rid;
/// Removes a node and what it contains. The root stays.
pub extern fn Rxml_node_remove(node: Rid) void;
/// Moves a node, with what it contains, under another parent of
/// the same document or elsewhere under its own.
/// index Where among the children of the new parent, counted once the node has left its place; -1 for the end.
/// Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
pub extern fn Rxml_node_move(node: Rid, new_parent: Rid, index: c_int) c_int;
/// Copies a node and what it contains, right after it. Returns the copy.
pub extern fn Rxml_node_duplicate(node: Rid) Rid;
/// The node as text. Valid until the next call for this document.
pub extern fn Rxml_node_to_string(node: Rid) ?[*:0]const u8;
pub extern fn Rxml_node_get_attribute_count(node: Rid) c_int;
pub extern fn Rxml_node_get_attribute_name(node: Rid, index: c_int) ?[*:0]const u8;
pub extern fn Rxml_node_get_attribute_value(node: Rid, index: c_int) ?[*:0]const u8;
/// Returns: The value of an attribute (names are compared without case), or NULL when the node does not have it.
pub extern fn Rxml_node_get_attribute(node: Rid, name: ?[*:0]const u8) ?[*:0]const u8;
/// Sets an attribute, added after the others when it is new. A NULL value removes it.
pub extern fn Rxml_node_set_attribute(node: Rid, name: ?[*:0]const u8, value: ?[*:0]const u8) void;
/// Returns: The line of the node, starting at 1, in the text the document
/// was read from or last written to; 0 for a node added since.
pub extern fn Rxml_node_get_line(node: Rid) c_int;
/// Returns: The widget (the window, for a <Window>) the node became the
/// last time the document was built, or R_INVALID_ID: never built,
/// destroyed since, or not a widget (an <Item>, a comment). A tag declared
/// with <Widget> gives the widget it stands for.
pub extern fn Rxml_node_get_widget(node: Rid) Rid;
/// Returns: The node a widget was built from, or R_INVALID_ID: not built
/// from a document, or the document is gone. The widgets inside a tag
/// declared with <Widget> all come from the node where the tag is used.
pub extern fn Rwidget_get_xml_node(widget: Rid) Rid;
/// The tags of the library, <Window> included. Those declared with <Widget> are listed by Rxml_get_registered_widget_name.
pub extern fn Rxml_get_tag_count() c_int;
pub extern fn Rxml_get_tag_name(index: c_int) ?[*:0]const u8;
/// Returns: One line about a tag, "" when there is nothing to say.
pub extern fn Rxml_get_tag_description(tag: ?[*:0]const u8) ?[*:0]const u8;
/// Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2.
pub extern fn Rxml_get_tag_children(tag: ?[*:0]const u8) c_int;
/// The attributes of a tag: its own first, then those every widget
/// has, then those of its place in its parent. For a tag declared with
/// <Widget>, its own are its parameters.
pub extern fn Rxml_get_attribute_count(tag: ?[*:0]const u8) c_int;
pub extern fn Rxml_get_attribute_info(tag: ?[*:0]const u8, index: c_int, info: ?*RXmlAttributeInfo) c_int;
/// Loads a script given as text (not an XML document): its
/// functions become actions, its globals are initialized.
/// name Names it in the diagnostics (a file name); may be NULL.
/// Returns: R_FALSE when it has an error (nothing of it is installed).
pub extern fn Rscript_load(source: ?[*:0]const u8, size: usize, name: ?[*:0]const u8) c_int;
/// The same from a file (.rvs).
pub extern fn Rscript_load_file(path: ?[*:0]const u8) c_int;
/// Checks a script, or the scripts of an XML document and the
/// functions its widgets name, without running anything nor building a
/// widget. The diagnostics are reported as usual.
/// source A script, or an XML document (text that starts with '<').
/// Returns: The number of errors.
pub extern fn Rscript_check(source: ?[*:0]const u8, size: usize, name: ?[*:0]const u8) c_int;
/// Returns: The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read.
pub extern fn Rscript_check_file(path: ?[*:0]const u8) c_int;
/// Formats a script: one statement per line, blocks indented,
/// spaces around operators; comments are kept.
/// indent One level of indentation; NULL for four spaces.
/// Returns: The text, valid until the next call; NULL when the script has a
/// syntax error (it is not changed).
pub extern fn Rscript_format(source: ?[*:0]const u8, size: usize, indent: ?[*:0]const u8) ?[*:0]const u8;
/// Removes every script function (their actions are unbound) and every global. Not while a script runs.
pub extern fn Rscript_reset() void;
/// Returns: R_TRUE when a script function has that name.
pub extern fn Rscript_has_function(name: ?[*:0]const u8) c_int;
/// R_FALSE: the <Script> elements of the documents are read but not
/// compiled nor run (a design tool that shows interfaces without running
/// them). On by default.
pub extern fn Rscript_set_enabled(enabled: c_int) void;
pub extern fn Rscript_is_enabled() c_int;
/// The limits of the scripts. 0 keeps a value.
/// max_instructions Instructions one invocation (an event) may run (10 000 000).
/// max_depth Calls nested (200).
/// max_memory Bytes of strings and arrays alive (64 MB).
pub extern fn Rscript_set_limits(max_instructions: u32, max_depth: c_int, max_memory: usize) void;
pub extern fn Rscript_set_log_callback(callback: RScriptLogCallback, user_data: ?*anyopaque) void;
pub extern fn Rscript_set_diagnostic_callback(callback: RScriptDiagnosticCallback, user_data: ?*anyopaque) void;
/// Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an error.
pub extern fn Rlocale_load_csv(path: ?[*:0]const u8) c_int;
/// Same, from text in memory (UTF-8).
pub extern fn Rlocale_load_csv_from_memory(csv: ?[*:0]const u8, size: usize) c_int;
/// Forgets every table.
pub extern fn Rlocale_clear() void;
/// Adds or replaces one text of one language.
pub extern fn Rlocale_set_text(language: ?[*:0]const u8, key: ?[*:0]const u8, text: ?[*:0]const u8) void;
/// Number of languages in the tables, and their codes, in the order of the columns.
pub extern fn Rlocale_get_language_count() c_int;
pub extern fn Rlocale_get_language_at(index: c_int) ?[*:0]const u8;
/// Chooses the language: an exact code ("pt-BR"), or its first part
/// ("pt") when the tables have no such column. Every widget that shows a key
/// is updated, and the layout of the windows follows its direction (an
/// Arabic, Hebrew, Persian or Urdu language is laid out from right to left,
/// see Rset_layout_direction). Returns R_FALSE when no column matches (the
/// language is set all the same: the texts fall back).
pub extern fn Rlocale_set_language(code: ?[*:0]const u8) c_int;
pub extern fn Rlocale_get_language() ?[*:0]const u8;
/// The language of the user, from the system ("fr-FR", "en-US"...).
pub extern fn Rlocale_get_system_language() ?[*:0]const u8;
/// The language whose texts are shown when the current one has none (default: the first column).
pub extern fn Rlocale_set_fallback_language(code: ?[*:0]const u8) void;
/// R_TRUE when the language is written from right to left.
pub extern fn Rlocale_is_rtl() c_int;
/// Called after the language or the tables changed (the widgets are already updated).
pub extern fn Rlocale_set_changed_callback(callback: RLocaleChangedCallback, user_data: ?*anyopaque) void;
/// The text of a key in the current language (see the fallbacks above). Never NULL.
pub extern fn Rtr(key: ?[*:0]const u8) ?[*:0]const u8;
/// R_TRUE when the key has a text in the current language or the fallback one.
pub extern fn Rtr_exists(key: ?[*:0]const u8) c_int;
/// The text of a key with its {0} {1} ... replaced by the arguments
/// (translators may put them in any order). "{{" is a brace.
pub extern fn Rtr_format(key: ?[*:0]const u8, args: ?[*]const ?[*:0]const u8, arg_count: c_int) ?[*:0]const u8;
/// The plural form of a key for a count: the key followed by the CLDR
/// category of the count in the current language (".zero", ".one", ".two",
/// ".few", ".many", ".other"), else ".other", else the key itself. {n} is
/// replaced by the count, written in the conventions of the language.
pub extern fn Rtr_plural(key: ?[*:0]const u8, count: c_int) ?[*:0]const u8;
/// Makes a widget show a key: an attribute ("Text", "Tooltip",
/// "Title", "Placeholder"... any attribute that takes a text) is set to the
/// translation now and every time the language changes. NULL or "" stops it.
/// Same as Rwidget_set_attribute(widget, attribute, "@key").
pub extern fn Rwidget_set_text_key(widget: Rid, attribute: ?[*:0]const u8, key: ?[*:0]const u8) void;
/// A number written in the conventions of the language: decimal separator and digit grouping ("1 234,5" in French).
pub extern fn Rlocale_format_number(value: f64, decimals: c_int) ?[*:0]const u8;
/// Forces the clock of every time shown (a setting of the
/// application): R_CLOCK_12_HOUR, R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default)
/// to follow the locale. A TimePicker can still choose its own (Clock="24").
pub extern fn Rlocale_set_clock(clock: RClock) void;
pub extern fn Rlocale_get_clock() RClock;
/// R_TRUE when times are shown on 12 hours with AM and PM. With
/// Rlocale_set_clock, what it forces; else, when the application chose a
/// language (Rlocale_set_language), the usage of that language (from CLDR:
/// en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most
/// others 24); else the setting of the user on the system (Windows, macOS,
/// the LC_TIME of Linux), or the usage of the language of the system.
pub extern fn Rlocale_uses_12_hour_clock() c_int;
/// "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the tables have them. Never NULL.
pub extern fn Rlocale_get_day_period(pm: c_int) ?[*:0]const u8;
/// A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05".
pub extern fn Rlocale_format_time(hour: c_int, minute: c_int, second: c_int, show_seconds: c_int) ?[*:0]const u8;
/// The zone of the system ("Europe/Paris"): the TZ variable, the
/// link /etc/localtime, else what the system says; "UTC" when it says
/// nothing. Valid until the next call.
pub extern fn Rtimezone_get_system() ?[*:0]const u8;
/// The folder of the tz database (the files "Europe/Paris"...), or
/// the packed tzdata file of Android, to read instead of the system's: for
/// a database shipped with the application, or tests. It is then the only
/// one read. NULL: the system's (or the TZDIR variable). Forgets the zones
/// read so far.
pub extern fn Rtimezone_set_directory(path: ?[*:0]const u8) void;
/// R_TRUE when the zone is known. Every function takes a name of
/// the tz database, "UTC", a POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or
/// NULL / "" for the zone of the system.
pub extern fn Rtimezone_is_valid(zone: ?[*:0]const u8) c_int;
/// The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone.
pub extern fn Rtimezone_to_local(zone: ?[*:0]const u8, utc: f64, year: ?*c_int, month: ?*c_int, day: ?*c_int, hour: ?*c_int, minute: ?*c_int, second: ?*c_int) c_int;
/// The instant a date and time of a zone is. When the clocks go
/// forward, the times they skip do not exist: such a time is moved forward
/// by the length of the gap (02:30 becomes 03:30). When they go back, the
/// times of the hour repeated happen twice: the first is taken (still in
/// summer time). Rtimezone_count_local tells these cases apart.
pub extern fn Rtimezone_from_local(zone: ?[*:0]const u8, year: c_int, month: c_int, day: c_int, hour: c_int, minute: c_int, second: c_int) f64;
/// How many instants show this date and time in the zone: 1, 0 (skipped when the clocks went forward) or 2 (repeated when they went back).
pub extern fn Rtimezone_count_local(zone: ?[*:0]const u8, year: c_int, month: c_int, day: c_int, hour: c_int, minute: c_int, second: c_int) c_int;
/// Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New York in summer).
pub extern fn Rtimezone_get_offset(zone: ?[*:0]const u8, utc: f64) c_int;
/// R_TRUE when the zone is on summer (daylight saving) time at the instant.
pub extern fn Rtimezone_is_daylight_saving(zone: ?[*:0]const u8, utc: f64) c_int;
/// The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database has no name).
pub extern fn Rtimezone_get_abbreviation(zone: ?[*:0]const u8, utc: f64) ?[*:0]const u8;
/// The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3" when it has no name.
pub extern fn Rtimezone_get_label(zone: ?[*:0]const u8, utc: f64) ?[*:0]const u8;
/// Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text.
pub extern fn Raccessibility_set_text_scale(scale: f32) void;
pub extern fn Raccessibility_get_text_scale() f32;
/// Themes of high contrast: black and white, yellow focus, thick
/// borders (the dark one, or the light one when the theme in use is light).
/// R_FALSE goes back to the theme used before.
pub extern fn Raccessibility_set_high_contrast(enabled: c_int) void;
pub extern fn Raccessibility_get_high_contrast() c_int;
/// R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker.
pub extern fn Raccessibility_set_focus_always_visible(enabled: c_int) void;
pub extern fn Raccessibility_get_focus_always_visible() c_int;
/// Reduced motion, for the whole application: R_TRUE and nothing
/// moves by itself. Changes are immediate (no spring, no slide, no bounce,
/// no transition), and the effects (raven_shader.h) stand still; they still
/// follow the pointer. Same as Rset_animations_enabled(R_FALSE).
pub extern fn Raccessibility_set_reduce_motion(enabled: c_int) void;
pub extern fn Raccessibility_get_reduce_motion() c_int;
/// A filter on the colors of the interface (pictures and viewports keep theirs).
pub extern fn Raccessibility_set_color_filter(filter: RColorFilter) void;
pub extern fn Raccessibility_get_color_filter() RColorFilter;
pub extern fn Raccessibility_get_system_settings(settings: ?*RAccessibilitySettings) void;
/// Applies the settings of the system (text size, contrast, motion).
pub extern fn Raccessibility_follow_system() void;
/// What the screen reader says of the widget; NULL: what it shows (or the label before it).
pub extern fn Rwidget_set_accessible_name(widget: Rid, name: ?[*:0]const u8) void;
/// The name the screen reader uses (given, or found). Valid until the next call.
pub extern fn Rwidget_get_accessible_name(widget: Rid) ?[*:0]const u8;
/// A longer explanation, read after the name.
pub extern fn Rwidget_set_accessible_description(widget: Rid, description: ?[*:0]const u8) void;
pub extern fn Rwidget_set_accessible_role(widget: Rid, role: RAccessibleRole) void;
/// The role the screen reader sees (given, or the one of the type).
pub extern fn Rwidget_get_accessible_role(widget: Rid) RAccessibleRole;
/// R_TRUE: hidden from screen readers, with what it contains (decoration).
pub extern fn Rwidget_set_accessible_hidden(widget: Rid, hidden: c_int) void;
/// The widget is named by another one (a label): its text is the name.
pub extern fn Rwidget_set_accessible_labelled_by(widget: Rid, label: Rid) void;
/// Explicit screen-reader press action, including for custom widgets.
/// NULL removes the override. Does not change pointer or keyboard handling.
/// Disabled widgets (including disabled ancestors) cannot be pressed.
pub extern fn Rwidget_set_accessible_action(widget: Rid, press: RAccessiblePressCallback, user_data: ?*anyopaque) void;
/// Override the checked state: 1 checked, 0 unchecked, -1 restores the
/// widget's default (not checkable for a custom widget). The application owns
/// this state; a press callback updates it when appropriate.
pub extern fn Rwidget_set_accessible_checked(widget: Rid, checked: c_int) void;
/// Has a message read (a save that ended, an error). `assertive`: interrupts what is being read.
pub extern fn Raccessibility_announce(text: ?[*:0]const u8, assertive: c_int) void;
/// R_TRUE when a screen reader is reading the windows of the application.
pub extern fn Raccessibility_is_screen_reader_active() c_int;
/// Makes the next Rinit use the host platform. The structure is copied; NULL restores the default.
pub extern fn Rhost_platform_register(desc: ?*const RHostPlatformDesc) void;
/// Returns: R_TRUE while the running library uses the host platform.
pub extern fn Rhost_platform_is_active() c_int;
/// Size of a host window in pixels, and pixels per logical unit.
pub extern fn Rhost_window_set_size(window: Rid, width: c_int, height: c_int, scale: f32) void;
/// What covers a host window on a phone or a tablet, in pixels: the
/// safe area (status bar, notch, home indicator; NULL: none) and the height
/// of the on-screen keyboard over its bottom (0: hidden). The content is laid
/// out inside them (Rwindow_get_safe_area, Rwindow_get_keyboard_area).
pub extern fn Rhost_window_set_insets(window: Rid, safe_area: ?*const RInsets, keyboard_height: c_int) void;
/// The application's system is in dark (R_TRUE) or light (R_FALSE)
/// mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
/// and Rtheme_follow_system follows it.
pub extern fn Rhost_set_system_dark(dark: c_int) void;
pub extern fn Rhost_inject_mouse_move(window: Rid, x: c_int, y: c_int, modifiers: u32) void;
pub extern fn Rhost_inject_mouse_button(window: Rid, x: c_int, y: c_int, button: RMouseButton, pressed: c_int, modifiers: u32) void;
pub extern fn Rhost_inject_mouse_wheel(window: Rid, wheel_x: f32, wheel_y: f32, modifiers: u32) void;
/// The pointer left the window: hover states end.
pub extern fn Rhost_inject_mouse_leave(window: Rid) void;
/// repeat R_TRUE for a key held down (auto-repeat).
pub extern fn Rhost_inject_key(window: Rid, key: RKey, pressed: c_int, modifiers: u32, repeat: c_int) void;
/// One typed Unicode code point.
pub extern fn Rhost_inject_text(window: Rid, codepoint: u32) void;
/// The input method of the application's system composes `text`
/// (preedit), with its selection in bytes (see Rwindow_inject_composition).
/// NULL or "" cancels it; the committed text then comes through
/// Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
/// candidate window.
pub extern fn Rhost_inject_composition(window: Rid, text: ?[*:0]const u8, selection_start: c_int, selection_end: c_int) void;
/// The window gained or lost the keyboard. Losing it closes popups and drops captures.
pub extern fn Rhost_inject_focus(window: Rid, focused: c_int) void;
/// The user asked to close the window (its close callback decides).
pub extern fn Rhost_inject_close(window: Rid) void;
/// The user answered a permission_request (or the status changed
/// by itself). The waiting Rpermission_request callbacks get it at the
/// next frame. Any thread.
pub extern fn Rhost_permission_answer(permission: RPermission, status: RPermissionStatus) void;
/// The end of a service_request: the files it gave (copied; paths
/// Raven can read; size 0 is read from the file), at the next frame. Once
/// per request. Any thread.
pub extern fn Rhost_service_complete(request: u32, result: RDeviceResult, files: ?*const RPickedFile, count: c_int) void;
/// The answer to a request made before the application was started
/// again (an embedder whose process the system ended while its screen was
/// in front), for the Rdevice_set_restored_callback of the application:
/// `service` is the kind of request it was (not R_HOST_SERVICE_SHARE); the
/// files are copied. Kept until the application sets the callback, then
/// given to it at a later frame. Any thread.
pub extern fn Rhost_service_restored(service: RHostService, result: RDeviceResult, files: ?*const RPickedFile, count: c_int) void;
/// R_TRUE makes what is drawn depend only on what the test does:
/// every frame advances the animations by 1/60 s (Rset_animation_time_step),
/// and the carets of the text fields stay lit instead of blinking. R_FALSE
/// gives the clock back (time step 0).
pub extern fn Rtest_set_deterministic(enabled: c_int) void;
pub extern fn Rtest_is_deterministic() c_int;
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
pub extern fn Rtest_set_fake_media(duration: f64, width: c_int, height: c_int, fps: f64) void;
/// Returns: What the goldens of this run are made with, "OS-backend":
/// "macos-metal", "linux-vulkan", "windows-vulkan", "web-webgl"... and
/// "null" with the null backend.
pub extern fn Rtest_get_platform_tag() ?[*:0]const u8;
/// Finds a widget by name (Rwidget_set_name, Name="" in XML). The
/// path may have several names separated by '/': "settings/ok" is the
/// widget named "ok" inside the one named "settings". In a window, the
/// open popups (menus, dialogs) are searched first, top first, then the
/// content.
/// scope A window or a widget.
/// Returns: R_INVALID_ID when nothing has that name (no error is reported).
pub extern fn Rtest_find(scope: Rid, path: ?[*:0]const u8) Rid;
/// Moves the mouse to the middle of the widget, presses and releases the left button.
pub extern fn Rtest_click(widget: Rid) c_int;
/// Two clicks in a row on the middle of the widget, seen as a double click.
pub extern fn Rtest_double_click(widget: Rid) c_int;
/// A click of the right button on the middle of the widget (a context menu).
pub extern fn Rtest_right_click(widget: Rid) c_int;
/// Clicks at a position of a widget or a window.
/// clicks 1 for a click, 2 for a double click, 3 for a triple click.
/// modifiers RModifier held during the clicks (R_MOD_SHIFT...).
pub extern fn Rtest_click_at(target: Rid, x: f32, y: f32, button: RMouseButton, clicks: c_int, modifiers: u32) c_int;
/// Moves the mouse over the middle of the widget, without clicking.
pub extern fn Rtest_hover(widget: Rid) c_int;
/// Moves the mouse to a position of a widget or a window.
pub extern fn Rtest_hover_at(target: Rid, x: f32, y: f32) c_int;
/// Presses the left button on the middle of the widget, moves by
/// (dx, dy) in several steps, and releases: a slider, a splitter, a
/// window dragged by a widget.
pub extern fn Rtest_drag(widget: Rid, dx: f32, dy: f32) c_int;
/// Drags from the middle of one widget to the middle of another (drag and drop).
pub extern fn Rtest_drag_to(from: Rid, to: Rid) c_int;
/// Turns the mouse wheel over the middle of the widget: `wheel_y`
/// notches (positive: toward the top, as a wheel turned away from the
/// user), `wheel_x` notches sideways.
pub extern fn Rtest_scroll(widget: Rid, wheel_x: f32, wheel_y: f32) c_int;
/// Presses and releases a key, with RModifier held. A widget
/// target gets the keyboard focus first; a window sends the key to what
/// has the focus.
pub extern fn Rtest_key(target: Rid, key: RKey, modifiers: u32) c_int;
/// Types UTF-8 text as a keyboard would. A widget target gets the
/// keyboard focus first. '\n', '\t' and '\b' are sent as the keys Enter,
/// Tab and Backspace.
pub extern fn Rtest_type_text(target: Rid, text: ?[*:0]const u8) c_int;
/// A finger touches the middle of the widget and leaves at once.
pub extern fn Rtest_tap(widget: Rid) c_int;
/// A finger put on the middle of the widget moves by (dx, dy) in
/// `seconds`, and leaves: a fast swipe flicks a list, which then coasts
/// (Rtest_settle lets it stop).
pub extern fn Rtest_swipe(widget: Rid, dx: f32, dy: f32, seconds: f64) c_int;
/// Produces `frames` frames (Rdraw_frame). Returns: R_FALSE once the application quits.
pub extern fn Rtest_pump(frames: c_int) c_int;
/// Returns: R_TRUE when nothing waits for a frame: no posted task, no layout
/// to do, nothing to paint, no animation, no layout spring, no inertia.
/// Windows that redraw all the time (Rwindow_set_continuous_redraw, a
/// realtime viewport) and the timers are not counted.
pub extern fn Rtest_is_idle() c_int;
/// Produces frames until Rtest_is_idle, each advancing the
/// animations by the time step (1/60 s unless Rset_animation_time_step
/// gives another), for at most `max_seconds` of that time.
/// Returns: R_FALSE when it was still moving at the end.
pub extern fn Rtest_settle(max_seconds: f64) c_int;
/// Returns: What the user reads in the widget: the text of a field, else
/// its label (as screen readers say it: the text of a Label, a Button, a
/// Checkbox...). "" when it has none. Valid until the next call.
pub extern fn Rtest_get_text(widget: Rid) ?[*:0]const u8;
/// Returns: R_TRUE when the widget can be seen: in a window, Visible with
/// all that holds it, on the page a Switcher or a TabView shows, and laid
/// out with a size.
pub extern fn Rtest_is_shown(widget: Rid) c_int;
/// Returns: R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item.
pub extern fn Rtest_is_checked(widget: Rid) c_int;
/// Captures a window, or the rectangle of one widget, and compares
/// it with the PNG file `golden_path` (see the top of this file).
/// target A window or a widget.
/// options NULL for the defaults.
/// result Receives the details; may be NULL.
/// Returns: R_TRUE when the capture matches (or the golden was written
/// because RAVEN_UPDATE_GOLDENS=1).
pub extern fn Rtest_expect_golden(target: Rid, golden_path: ?[*:0]const u8, options: ?*const RGoldenOptions, result: ?*RGoldenResult) c_int;
/// Compares two RGBA8 images of the same size as Rtest_expect_golden
/// does, without files.
/// diff_rgba When not NULL, receives width * height * 4 bytes: the
/// expected image faded, with the different pixels in red.
/// Returns: The number of pixels farther apart than `channel_tolerance`;
/// -1 when an image is missing.
pub extern fn Rtest_compare_pixels(actual: ?[*]const u8, expected: ?[*]const u8, width: c_int, height: c_int, channel_tolerance: c_int, max_channel_difference: ?*c_int, diff_rgba: ?[*]u8) c_int;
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
pub extern fn Rtest_dump_tree(target: Rid) ?[*:0]const u8;
/// Rtest_dump_tree written to a file ("-": the standard output).
pub extern fn Rtest_save_tree(target: Rid, path: ?[*:0]const u8) c_int;
/// Captures a window, or the rectangle of a widget, into a PNG
/// file. The null backend draws nothing: its picture is the clear color.
pub extern fn Rtest_save_png(target: Rid, path: ?[*:0]const u8) c_int;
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
pub extern fn Rtest_run_script(script: ?[*:0]const u8, source_name: ?[*:0]const u8) c_int;
/// Returns: Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when it passed.
pub extern fn Rtest_get_script_error() ?[*:0]const u8;
