// Package raven is Raven for Go.
//
// Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.
//
// Each C function whose parameters Go can express directly has a Go function:
// Rwindow_set_title is WindowSetTitle. The enumerations keep their C names
// (R_WIDGET_BUTTON). Texts are strings; a parameter the C function writes
// through is a result; the size that follows a text or bytes is not passed.
// An empty string is passed as an empty text, never as NULL: where the C API
// gives NULL a meaning there is a function of its own (XmlNodeRemoveAttribute).
//
// The functions that take a pointer to a structure, a void* or a C callback
// are left to cgo (they are listed at the end of this file). Three callbacks
// are bridged, which is what an interface described in XML needs:
// ActionBind, ErrorSetCallback and TimerStart.
//
//	raven.Init(raven.R_BACKEND_DEFAULT)
//	raven.WindowCreateFromXml(`<Window Title="Hi"><Button Text="Quit" OnClicked="quit"/></Window>`)
//	raven.ActionBind("quit", func(sender raven.ID, action string) { raven.Quit(0) })
//	for raven.WaitFrame(-1.0) != 0 {
//	}
//	raven.Shutdown()
//
// Raven belongs to the thread that started it: call runtime.LockOSThread()
// at the top of main.
//
// To build: CGO_CFLAGS="-I<raven>/include" CGO_LDFLAGS="-L<folder of the library>".
package raven

/*
#cgo LDFLAGS: -lraven
#include <stdlib.h>
#include <string.h>
#include <Raven.h>

static int raven_go_init_headless(void) {
	RInitDesc desc;
	memset(&desc, 0, sizeof(desc));
	desc.backend = R_BACKEND_NULL;
	desc.headless = 1;
	return Rinit_ex(&desc);
}

static const char* raven_go_file_dialog(int save, Rid parent, const char* title, const char* file_name) {
	RFileDialogDesc desc;
	memset(&desc, 0, sizeof(desc));
	desc.parent = parent;
	desc.title = title[0] ? title : NULL;
	desc.file_name = file_name[0] ? file_name : NULL;
	return save ? Rfile_dialog_save(&desc) : Rfile_dialog_open(&desc);
}
*/
import "C"

import "unsafe"

// ID is a handle: a window, a widget, a font...
type ID uint32

// R_INVALID_ID is the handle of nothing.
const R_INVALID_ID ID = 0xFFFFFFFF

// InitHeadless starts Raven without a window system and without a GPU (tests, tools).
func InitHeadless() bool {
	return C.raven_go_init_headless() != 0
}

// XmlDocumentParse reads a text into a document. When the text has a mistake
// the document is R_INVALID_ID and the mistake is described by the other results.
func XmlDocumentParse(xml string) (document ID, line int, column int, message string) {
	var failure C.RXmlError
	xml_ := C.CString(xml)
	defer C.free(unsafe.Pointer(xml_))
	document = ID(C.Rxml_document_parse(xml_, C.size_t(len(xml)), &failure))
	return document, int(failure.line), int(failure.column), C.GoString(&failure.message[0])
}

// FileDialogOpen asks for a file to open; "" when the user cancelled.
func FileDialogOpen(parent ID, title string) string {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	empty := C.CString("")
	defer C.free(unsafe.Pointer(empty))
	return C.GoString(C.raven_go_file_dialog(0, C.Rid(parent), title_, empty))
}

// FileDialogSave asks where to save a file; "" when the user cancelled.
func FileDialogSave(parent ID, title string, fileName string) string {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	name_ := C.CString(fileName)
	defer C.free(unsafe.Pointer(name_))
	return C.GoString(C.raven_go_file_dialog(1, C.Rid(parent), title_, name_))
}

// FileRead reads a whole file (paths are UTF-8 on every platform); nil when it cannot be read.
func FileRead(path string) []byte {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	var size C.size_t
	data := C.Rfile_read(path_, &size)
	if data == nil {
		return nil
	}
	defer C.Rmemory_free(unsafe.Pointer(data))
	return C.GoBytes(unsafe.Pointer(data), C.int(size))
}

// XmlNodeRemoveAttribute removes an attribute (Rxml_node_set_attribute with a NULL value).
func XmlNodeRemoveAttribute(node ID, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rxml_node_set_attribute(C.Rid(node), name_, nil)
}

type RBackend int32

const (
	R_BACKEND_DEFAULT RBackend = 0
	R_BACKEND_VULKAN  RBackend = 1
	R_BACKEND_NULL    RBackend = 2
	R_BACKEND_CUSTOM  RBackend = 3
	R_BACKEND_WEBGL   RBackend = 4
	R_BACKEND_METAL   RBackend = 5
)

type RError int32

const (
	R_NO_ERROR                  RError = 0x0070
	R_ERROR_INVALID_ID          RError = 0x0071
	R_ERROR_INVALID_ENUM        RError = 0x0072
	R_ERROR_INVALID_VALUE       RError = 0x0073
	R_ERROR_INVALID_OPERATION   RError = 0x0074
	R_ERROR_BACKEND             RError = 0x0075
	R_ERROR_PLATFORM            RError = 0x0076
	R_ERROR_OUT_OF_MEMORY       RError = 0x0077
	R_ERROR_INVALID_FILE_FORMAT RError = 0x0078
	R_ERROR_FILE_NOT_FOUND      RError = 0x0079
	R_ERROR_XML                 RError = 0x007A
	R_ERROR_WRONG_THREAD        RError = 0x007B
	R_ERROR_SCRIPT              RError = 0x007C
)

type RSeverity int32

const (
	R_SEVERITY_WEAK_WARNING RSeverity = 0x0080
	R_SEVERITY_WARNING      RSeverity = 0x0081
	R_SEVERITY_ERROR        RSeverity = 0x0082
	R_SEVERITY_FATAL        RSeverity = 0x0083
)

// RAppEvent: What the system does with the application, on iOS and Android (desktop systems send none of
// these). A pause is not always followed by R_APP_DID_PAUSE: pulling down the notifications (iOS) or a dialog
// of the system in front (Android) gives R_APP_WILL_PAUSE, then R_APP_DID_RESUME. At the start,
// R_APP_WILL_RESUME and R_APP_DID_RESUME may come too. leaving the front R_APP_WILL_PAUSE still seen: save
// what must not be lost in the background R_APP_DID_PAUSE not seen, no GPU work: Raven stops drawing coming
// back R_APP_WILL_RESUME Raven draws again in front again R_APP_DID_RESUME takes input again
type RAppEvent int32

const (
	R_APP_WILL_PAUSE     RAppEvent = 0x0B80
	R_APP_DID_PAUSE      RAppEvent = 0x0B81
	R_APP_WILL_RESUME    RAppEvent = 0x0B82
	R_APP_DID_RESUME     RAppEvent = 0x0B83
	R_APP_LOW_MEMORY     RAppEvent = 0x0B84
	R_APP_WILL_TERMINATE RAppEvent = 0x0B85
)

type RWindowFlags int32

const (
	R_WINDOW_DEFAULT       RWindowFlags = 0
	R_WINDOW_NO_RESIZE     RWindowFlags = 1
	R_WINDOW_HIDDEN        RWindowFlags = 2
	R_WINDOW_BORDERLESS    RWindowFlags = 4
	R_WINDOW_MAXIMIZED     RWindowFlags = 8
	R_WINDOW_CUSTOM_HEADER RWindowFlags = 0x0010
	R_WINDOW_TRANSPARENT   RWindowFlags = 0x0020
	R_WINDOW_SPLASH_SCREEN RWindowFlags = 0x0040
)

// RPictureInPictureCorner: Where a window in picture in picture goes (Rwindow_set_picture_in_picture_layout).
type RPictureInPictureCorner int32

const (
	R_PIP_BOTTOM_RIGHT RPictureInPictureCorner = 0x0780
	R_PIP_BOTTOM_LEFT  RPictureInPictureCorner = 0x0781
	R_PIP_TOP_RIGHT    RPictureInPictureCorner = 0x0782
	R_PIP_TOP_LEFT     RPictureInPictureCorner = 0x0783
)

// RBackdrop: What is seen behind a window created with R_WINDOW_TRANSPARENT. Windows 11 every value Windows
// 10 TRANSPARENT, BLUR, ACRYLIC (MICA gives ACRYLIC) macOS TRANSPARENT; other backdrops fall back to
// transparency X11 TRANSPARENT with any compositing manager; BLUR where the compositor blurs on request
// (KWin; picom and others with their own settings); ACRYLIC and MICA give BLUR no compositor nothing: the
// window stays opaque
type RBackdrop int32

const (
	R_BACKDROP_NONE        RBackdrop = 0x0400
	R_BACKDROP_TRANSPARENT RBackdrop = 0x0401
	R_BACKDROP_BLUR        RBackdrop = 0x0402
	R_BACKDROP_ACRYLIC     RBackdrop = 0x0403
	R_BACKDROP_MICA        RBackdrop = 0x0404
)

type RWindowSystem int32

const (
	R_WINDOW_SYSTEM_NONE       RWindowSystem = 0x0090
	R_WINDOW_SYSTEM_WIN32      RWindowSystem = 0x0091
	R_WINDOW_SYSTEM_X11        RWindowSystem = 0x0092
	R_WINDOW_SYSTEM_WAYLAND    RWindowSystem = 0x0093
	R_WINDOW_SYSTEM_COCOA      RWindowSystem = 0x0094
	R_WINDOW_SYSTEM_EMSCRIPTEN RWindowSystem = 0x0095
	R_WINDOW_SYSTEM_ANDROID    RWindowSystem = 0x0096
	R_WINDOW_SYSTEM_UIKIT      RWindowSystem = 0x0097
)

// RRemember: Whether the state of a widget is remembered with the window it is in (Rwidget_set_remember,
// Remember="..." in XML). See Rwindow_set_remember.
type RRemember int32

const (
	R_REMEMBER_DEFAULT RRemember = 0x0D10
	R_REMEMBER_ALWAYS  RRemember = 0x0D11
	R_REMEMBER_NEVER   RRemember = 0x0D12
)

// RTextInputType: What a text input holds: on mobile it picks the on-screen keyboard (letters, @, digits...).
type RTextInputType int32

const (
	R_TEXT_INPUT_TYPE_TEXT    RTextInputType = 0x0B60
	R_TEXT_INPUT_TYPE_EMAIL   RTextInputType = 0x0B61
	R_TEXT_INPUT_TYPE_NUMBER  RTextInputType = 0x0B62
	R_TEXT_INPUT_TYPE_DECIMAL RTextInputType = 0x0B63
	R_TEXT_INPUT_TYPE_PHONE   RTextInputType = 0x0B64
	R_TEXT_INPUT_TYPE_URL     RTextInputType = 0x0B65
	R_TEXT_INPUT_TYPE_SEARCH  RTextInputType = 0x0B66
)

// RReturnKey: The label and meaning of the return key of the on-screen keyboard. Enter does the same on every
// key.
type RReturnKey int32

const (
	R_RETURN_KEY_DEFAULT RReturnKey = 0x0B70
	R_RETURN_KEY_DONE    RReturnKey = 0x0B71
	R_RETURN_KEY_GO      RReturnKey = 0x0B72
	R_RETURN_KEY_NEXT    RReturnKey = 0x0B73
	R_RETURN_KEY_SEARCH  RReturnKey = 0x0B74
	R_RETURN_KEY_SEND    RReturnKey = 0x0B75
)

// RWindowEdge: Edges and corners of a window, for Rwindow_begin_resize.
type RWindowEdge int32

const (
	R_EDGE_LEFT         RWindowEdge = 0x00D0
	R_EDGE_RIGHT        RWindowEdge = 0x00D1
	R_EDGE_TOP          RWindowEdge = 0x00D2
	R_EDGE_BOTTOM       RWindowEdge = 0x00D3
	R_EDGE_TOP_LEFT     RWindowEdge = 0x00D4
	R_EDGE_TOP_RIGHT    RWindowEdge = 0x00D5
	R_EDGE_BOTTOM_LEFT  RWindowEdge = 0x00D6
	R_EDGE_BOTTOM_RIGHT RWindowEdge = 0x00D7
)

type RMouseButton int32

const (
	R_MOUSE_LEFT   RMouseButton = 0
	R_MOUSE_RIGHT  RMouseButton = 1
	R_MOUSE_MIDDLE RMouseButton = 2
	R_MOUSE_X1     RMouseButton = 3
	R_MOUSE_X2     RMouseButton = 4
)

type RModifier int32

const (
	R_MOD_SHIFT RModifier = 1
	R_MOD_CTRL  RModifier = 2
	R_MOD_ALT   RModifier = 4
	R_MOD_SUPER RModifier = 8
)

type RCursor int32

const (
	R_CURSOR_ARROW       RCursor = 0x00B0
	R_CURSOR_IBEAM       RCursor = 0x00B1
	R_CURSOR_HAND        RCursor = 0x00B2
	R_CURSOR_CROSSHAIR   RCursor = 0x00B3
	R_CURSOR_RESIZE_H    RCursor = 0x00B4
	R_CURSOR_RESIZE_V    RCursor = 0x00B5
	R_CURSOR_RESIZE_NWSE RCursor = 0x00B6
	R_CURSOR_RESIZE_NESW RCursor = 0x00B7
	R_CURSOR_MOVE        RCursor = 0x00B8
	R_CURSOR_NOT_ALLOWED RCursor = 0x00B9
	R_CURSOR_NONE        RCursor = 0x00BA
)

// RKey: Keyboard keys. Printable keys use their upper-case ASCII code.
type RKey int32

const (
	R_KEY_UNKNOWN       RKey = 0
	R_KEY_SPACE         RKey = 0x0020
	R_KEY_APOSTROPHE    RKey = 0x0027
	R_KEY_COMMA         RKey = 0x002C
	R_KEY_MINUS         RKey = 0x002D
	R_KEY_PERIOD        RKey = 0x002E
	R_KEY_SLASH         RKey = 0x002F
	R_KEY_0             RKey = 0x0030
	R_KEY_1             RKey = 0x0031
	R_KEY_2             RKey = 0x0032
	R_KEY_3             RKey = 0x0033
	R_KEY_4             RKey = 0x0034
	R_KEY_5             RKey = 0x0035
	R_KEY_6             RKey = 0x0036
	R_KEY_7             RKey = 0x0037
	R_KEY_8             RKey = 0x0038
	R_KEY_9             RKey = 0x0039
	R_KEY_SEMICOLON     RKey = 0x003B
	R_KEY_EQUAL         RKey = 0x003D
	R_KEY_A             RKey = 0x0041
	R_KEY_B             RKey = 0x0042
	R_KEY_C             RKey = 0x0043
	R_KEY_D             RKey = 0x0044
	R_KEY_E             RKey = 0x0045
	R_KEY_F             RKey = 0x0046
	R_KEY_G             RKey = 0x0047
	R_KEY_H             RKey = 0x0048
	R_KEY_I             RKey = 0x0049
	R_KEY_J             RKey = 0x004A
	R_KEY_K             RKey = 0x004B
	R_KEY_L             RKey = 0x004C
	R_KEY_M             RKey = 0x004D
	R_KEY_N             RKey = 0x004E
	R_KEY_O             RKey = 0x004F
	R_KEY_P             RKey = 0x0050
	R_KEY_Q             RKey = 0x0051
	R_KEY_R             RKey = 0x0052
	R_KEY_S             RKey = 0x0053
	R_KEY_T             RKey = 0x0054
	R_KEY_U             RKey = 0x0055
	R_KEY_V             RKey = 0x0056
	R_KEY_W             RKey = 0x0057
	R_KEY_X             RKey = 0x0058
	R_KEY_Y             RKey = 0x0059
	R_KEY_Z             RKey = 0x005A
	R_KEY_LEFT_BRACKET  RKey = 0x005B
	R_KEY_BACKSLASH     RKey = 0x005C
	R_KEY_RIGHT_BRACKET RKey = 0x005D
	R_KEY_GRAVE         RKey = 0x0060
	R_KEY_ESCAPE        RKey = 0x0100
	R_KEY_ENTER         RKey = 0x0101
	R_KEY_TAB           RKey = 0x0102
	R_KEY_BACKSPACE     RKey = 0x0103
	R_KEY_INSERT        RKey = 0x0104
	R_KEY_DELETE        RKey = 0x0105
	R_KEY_RIGHT         RKey = 0x0106
	R_KEY_LEFT          RKey = 0x0107
	R_KEY_DOWN          RKey = 0x0108
	R_KEY_UP            RKey = 0x0109
	R_KEY_PAGE_UP       RKey = 0x010A
	R_KEY_PAGE_DOWN     RKey = 0x010B
	R_KEY_HOME          RKey = 0x010C
	R_KEY_END           RKey = 0x010D
	R_KEY_CAPS_LOCK     RKey = 0x010E
	R_KEY_PRINT_SCREEN  RKey = 0x010F
	R_KEY_PAUSE         RKey = 0x0110
	R_KEY_F1            RKey = 0x0111
	R_KEY_F2            RKey = 0x0112
	R_KEY_F3            RKey = 0x0113
	R_KEY_F4            RKey = 0x0114
	R_KEY_F5            RKey = 0x0115
	R_KEY_F6            RKey = 0x0116
	R_KEY_F7            RKey = 0x0117
	R_KEY_F8            RKey = 0x0118
	R_KEY_F9            RKey = 0x0119
	R_KEY_F10           RKey = 0x011A
	R_KEY_F11           RKey = 0x011B
	R_KEY_F12           RKey = 0x011C
	R_KEY_KP_0          RKey = 0x011D
	R_KEY_KP_1          RKey = 0x011E
	R_KEY_KP_2          RKey = 0x011F
	R_KEY_KP_3          RKey = 0x0120
	R_KEY_KP_4          RKey = 0x0121
	R_KEY_KP_5          RKey = 0x0122
	R_KEY_KP_6          RKey = 0x0123
	R_KEY_KP_7          RKey = 0x0124
	R_KEY_KP_8          RKey = 0x0125
	R_KEY_KP_9          RKey = 0x0126
	R_KEY_KP_DECIMAL    RKey = 0x0127
	R_KEY_KP_DIVIDE     RKey = 0x0128
	R_KEY_KP_MULTIPLY   RKey = 0x0129
	R_KEY_KP_SUBTRACT   RKey = 0x012A
	R_KEY_KP_ADD        RKey = 0x012B
	R_KEY_KP_ENTER      RKey = 0x012C
	R_KEY_LEFT_SHIFT    RKey = 0x012D
	R_KEY_LEFT_CTRL     RKey = 0x012E
	R_KEY_LEFT_ALT      RKey = 0x012F
	R_KEY_LEFT_SUPER    RKey = 0x0130
	R_KEY_RIGHT_SHIFT   RKey = 0x0131
	R_KEY_RIGHT_CTRL    RKey = 0x0132
	R_KEY_RIGHT_ALT     RKey = 0x0133
	R_KEY_RIGHT_SUPER   RKey = 0x0134
	R_KEY_MENU          RKey = 0x0135
	R_KEY_COUNT         RKey = 0x0136
)

type REventType int32

const (
	R_EVENT_NONE         REventType = 0x00C0
	R_EVENT_MOUSE_MOVE   REventType = 0x00C1
	R_EVENT_MOUSE_DOWN   REventType = 0x00C2
	R_EVENT_MOUSE_UP     REventType = 0x00C3
	R_EVENT_MOUSE_WHEEL  REventType = 0x00C4
	R_EVENT_MOUSE_ENTER  REventType = 0x00C5
	R_EVENT_MOUSE_LEAVE  REventType = 0x00C6
	R_EVENT_KEY_DOWN     REventType = 0x00C7
	R_EVENT_KEY_UP       REventType = 0x00C8
	R_EVENT_TEXT         REventType = 0x00C9
	R_EVENT_FOCUS_GAINED REventType = 0x00CA
	R_EVENT_FOCUS_LOST   REventType = 0x00CB
)

// RDropPhase: Moments of a drag coming from another application (files from the file manager, text...).
type RDropPhase int32

const (
	R_DROP_ENTER   RDropPhase = 0x00E0
	R_DROP_MOVE    RDropPhase = 0x00E1
	R_DROP_LEAVE   RDropPhase = 0x00E2
	R_DROP_DROPPED RDropPhase = 0x00E3
)

// RDragOperation: What the application that takes a drag does with it (Rdrag_begin_external): a bitmask of
// what is allowed, or the one done.
type RDragOperation int32

const (
	R_DRAG_OPERATION_NONE RDragOperation = 0
	R_DRAG_OPERATION_COPY RDragOperation = 1
	R_DRAG_OPERATION_MOVE RDragOperation = 2
	R_DRAG_OPERATION_LINK RDragOperation = 4
)

// RTouchMode: What a finger does on a widget (Rwidget_set_touch_mode).
type RTouchMode int32

const (
	R_TOUCH_MODE_AUTO   RTouchMode = 0x0480
	R_TOUCH_MODE_SCROLL RTouchMode = 0x0481
	R_TOUCH_MODE_MOUSE  RTouchMode = 0x0482
	R_TOUCH_MODE_NONE   RTouchMode = 0x0483
)

type RTouchPhase int32

const (
	R_TOUCH_DOWN   RTouchPhase = 0x0490
	R_TOUCH_MOVE   RTouchPhase = 0x0491
	R_TOUCH_UP     RTouchPhase = 0x0492
	R_TOUCH_CANCEL RTouchPhase = 0x0493
)

type RPenPhase int32

const (
	R_PEN_DOWN  RPenPhase = 0x04A0
	R_PEN_MOVE  RPenPhase = 0x04A1
	R_PEN_UP    RPenPhase = 0x04A2
	R_PEN_HOVER RPenPhase = 0x04A3
	R_PEN_LEAVE RPenPhase = 0x04A4
)

// RPenButton: Buttons on the side of a pen (RPenEvent::buttons).
type RPenButton int32

const (
	R_PEN_BUTTON_BARREL  RPenButton = 1
	R_PEN_BUTTON_BARREL2 RPenButton = 2
)

type RGesturePhase int32

const (
	R_GESTURE_BEGIN  RGesturePhase = 0x04B0
	R_GESTURE_UPDATE RGesturePhase = 0x04B1
	R_GESTURE_END    RGesturePhase = 0x04B2
)

// RGestureKind: What the fingers of a gesture do (RGestureEvent::kind).
type RGestureKind int32

const (
	R_GESTURE_PINCH RGestureKind = 0x04C0
	R_GESTURE_SWIPE RGestureKind = 0x04C1
)

// RGestureDevice: Where the fingers of a gesture are (RGestureEvent::device).
type RGestureDevice int32

const (
	R_GESTURE_DEVICE_TOUCHSCREEN RGestureDevice = 0x04D0
	R_GESTURE_DEVICE_TRACKPAD    RGestureDevice = 0x04D1
)

// RLook: The looks. Each one comes dark and light. Raven's looks are the default; the ones of the platforms
// imitate them closely (their shapes, colors, sizes, states and motion), without using their widgets. The
// looks of the platforms are opaque, except macOS Glass (macOS 26), whose bars, menus and floating surfaces
// are glass as on the system; the glass materials themselves (Rtheme_set_material) belong to the glass looks
// of Raven.
type RLook int32

const (
	R_LOOK_RAVEN_DARK                RLook = 0x00E0
	R_LOOK_RAVEN_LIGHT               RLook = 0x00E1
	R_LOOK_RAVEN_GLASS_DARK          RLook = 0x00E2
	R_LOOK_RAVEN_GLASS_LIGHT         RLook = 0x00E3
	R_LOOK_RAVEN_HIGH_CONTRAST_DARK  RLook = 0x00E4
	R_LOOK_RAVEN_HIGH_CONTRAST_LIGHT RLook = 0x00E5
	R_LOOK_WINDOWS_DARK              RLook = 0x00E6
	R_LOOK_WINDOWS_LIGHT             RLook = 0x00E7
	R_LOOK_MACOS_DARK                RLook = 0x00E8
	R_LOOK_MACOS_LIGHT               RLook = 0x00E9
	R_LOOK_GNOME_DARK                RLook = 0x00EA
	R_LOOK_GNOME_LIGHT               RLook = 0x00EB
	R_LOOK_NATIVE_DARK               RLook = 0x00EC
	R_LOOK_NATIVE_LIGHT              RLook = 0x00ED
	R_LOOK_MACOS_GLASS_DARK          RLook = 0x00EE
	R_LOOK_MACOS_GLASS_LIGHT         RLook = 0x00EF
)

// RTheme: @deprecated The built-in themes of Raven 0.2, now looks: R_THEME_DARK is R_LOOK_RAVEN_DARK and so
// on, and Rtheme_apply is Rlook_set.
type RTheme int32

const (
	R_THEME_DARK                RTheme = 0x00E0
	R_THEME_LIGHT               RTheme = 0x00E1
	R_THEME_GLASS_DARK          RTheme = 0x00E2
	R_THEME_GLASS_LIGHT         RTheme = 0x00E3
	R_THEME_HIGH_CONTRAST_DARK  RTheme = 0x00E4
	R_THEME_HIGH_CONTRAST_LIGHT RTheme = 0x00E5
)

// RMaterial: What surfaces are made of, from the clearest to the most opaque. A theme has one material for
// everything (Rtheme_set_material); any widget can be given its own (Rwidget_set_material, Material="..." in
// XML). The three glasses share the same anatomy (a tint over what is behind, a rim that bends it and catches
// the light, a shadow) and differ by how much they let through. Within one material, surfaces are also told
// apart by their height above the window: bars lie flat, panels float a little, controls a little more, menus
// and dialogs highest; each level has a brighter rim and a deeper shadow than the one below.
type RMaterial int32

const (
	R_MATERIAL_SOLID         RMaterial = 0x02E0
	R_MATERIAL_GLASS         RMaterial = 0x02E1
	R_MATERIAL_FROSTED_GLASS RMaterial = 0x02E2
	R_MATERIAL_TINTED_GLASS  RMaterial = 0x02E3
	R_MATERIAL_DEFAULT       RMaterial = 0x02E4
)

// RColorRole: Color roles. The comment lists the widgets reading each role.
type RColorRole int32

const (
	R_COLOR_WINDOW            RColorRole = 0x0100
	R_COLOR_PANEL             RColorRole = 0x0101
	R_COLOR_BORDER            RColorRole = 0x0102
	R_COLOR_TEXT              RColorRole = 0x0103
	R_COLOR_TEXT_DISABLED     RColorRole = 0x0104
	R_COLOR_TEXT_PLACEHOLDER  RColorRole = 0x0105
	R_COLOR_ACCENT            RColorRole = 0x0106
	R_COLOR_ACCENT_HOVERED    RColorRole = 0x0107
	R_COLOR_ACCENT_PRESSED    RColorRole = 0x0108
	R_COLOR_ACCENT_TEXT       RColorRole = 0x0109
	R_COLOR_CONTROL           RColorRole = 0x010A
	R_COLOR_CONTROL_HOVERED   RColorRole = 0x010B
	R_COLOR_CONTROL_PRESSED   RColorRole = 0x010C
	R_COLOR_CONTROL_BORDER    RColorRole = 0x010D
	R_COLOR_INPUT             RColorRole = 0x010E
	R_COLOR_FOCUS             RColorRole = 0x010F
	R_COLOR_SELECTION         RColorRole = 0x0110
	R_COLOR_ROW_HOVERED       RColorRole = 0x0111
	R_COLOR_TRACK             RColorRole = 0x0112
	R_COLOR_HANDLE            RColorRole = 0x0113
	R_COLOR_HANDLE_HOVERED    RColorRole = 0x0114
	R_COLOR_SEPARATOR         RColorRole = 0x0115
	R_COLOR_HEADER            RColorRole = 0x0116
	R_COLOR_HEADER_HOVERED    RColorRole = 0x0117
	R_COLOR_TAB_ACTIVE        RColorRole = 0x0118
	R_COLOR_POPUP             RColorRole = 0x0119
	R_COLOR_POPUP_BORDER      RColorRole = 0x011A
	R_COLOR_SHADOW            RColorRole = 0x011B
	R_COLOR_TOOLTIP           RColorRole = 0x011C
	R_COLOR_TOOLTIP_TEXT      RColorRole = 0x011D
	R_COLOR_SWITCH            RColorRole = 0x011E
	R_COLOR_SUCCESS           RColorRole = 0x011F
	R_COLOR_WARNING           RColorRole = 0x0120
	R_COLOR_DANGER            RColorRole = 0x0121
	R_COLOR_LINK              RColorRole = 0x0122
	R_COLOR_CODE              RColorRole = 0x0123
	R_COLOR_SEARCH_MATCH      RColorRole = 0x0124
	R_COLOR_SEARCH_CURRENT    RColorRole = 0x0125
	R_COLOR_SPELLING          RColorRole = 0x0126
	R_COLOR_DIFF_ADDED        RColorRole = 0x0127
	R_COLOR_DIFF_REMOVED      RColorRole = 0x0128
	R_COLOR_DIFF_ADDED_WORD   RColorRole = 0x0129
	R_COLOR_DIFF_REMOVED_WORD RColorRole = 0x012A
)

// RMetric: Sizes, in logical units.
type RMetric int32

const (
	R_METRIC_FONT_SIZE          RMetric = 0x0140
	R_METRIC_CORNER_RADIUS      RMetric = 0x0141
	R_METRIC_BORDER_WIDTH       RMetric = 0x0142
	R_METRIC_CONTROL_HEIGHT     RMetric = 0x0143
	R_METRIC_PADDING_X          RMetric = 0x0144
	R_METRIC_PADDING_Y          RMetric = 0x0145
	R_METRIC_SPACING            RMetric = 0x0146
	R_METRIC_SCROLLBAR_SIZE     RMetric = 0x0147
	R_METRIC_ROW_HEIGHT         RMetric = 0x0148
	R_METRIC_INDENT             RMetric = 0x0149
	R_METRIC_SPLITTER_SIZE      RMetric = 0x014A
	R_METRIC_CHECK_SIZE         RMetric = 0x014B
	R_METRIC_SLIDER_HANDLE_SIZE RMetric = 0x014C
	R_METRIC_POPUP_RADIUS       RMetric = 0x014D
	R_METRIC_GLASS_FROST        RMetric = 0x014E
	R_METRIC_GLASS_REFRACTION   RMetric = 0x014F
	R_METRIC_GLASS_SATURATION   RMetric = 0x0150
	R_METRIC_GLASS_RIM          RMetric = 0x0151
	R_METRIC_GLASS_SHADOW       RMetric = 0x0152
	R_METRIC_BLUR_RADIUS        RMetric = 0x0153
)

// RFontStyle: The styles of a font (Rfont_get_variant).
type RFontStyle int32

const (
	R_FONT_REGULAR     RFontStyle = 0x0420
	R_FONT_BOLD        RFontStyle = 0x0421
	R_FONT_ITALIC      RFontStyle = 0x0422
	R_FONT_BOLD_ITALIC RFontStyle = 0x0423
)

type RFilterType int32

const (
	R_FILTER_LINEAR  RFilterType = 0x02C0
	R_FILTER_NEAREST RFilterType = 0x02C1
	R_FILTER_MIPMAP  RFilterType = 0x02C2
)

type RWidgetType int32

const (
	R_WIDGET_VBOX             RWidgetType = 0x0200
	R_WIDGET_HBOX             RWidgetType = 0x0201
	R_WIDGET_GRID             RWidgetType = 0x0202
	R_WIDGET_UNIFORM_GRID     RWidgetType = 0x0203
	R_WIDGET_OVERLAY          RWidgetType = 0x0204
	R_WIDGET_BORDER           RWidgetType = 0x0205
	R_WIDGET_SIZE_BOX         RWidgetType = 0x0206
	R_WIDGET_SPACER           RWidgetType = 0x0207
	R_WIDGET_SCROLL_BOX       RWidgetType = 0x0208
	R_WIDGET_SPLITTER         RWidgetType = 0x0209
	R_WIDGET_WRAP_BOX         RWidgetType = 0x020A
	R_WIDGET_CANVAS           RWidgetType = 0x020B
	R_WIDGET_SWITCHER         RWidgetType = 0x020C
	R_WIDGET_TAB_VIEW         RWidgetType = 0x020D
	R_WIDGET_EXPANDER         RWidgetType = 0x020E
	R_WIDGET_LABEL            RWidgetType = 0x020F
	R_WIDGET_BUTTON           RWidgetType = 0x0210
	R_WIDGET_CHECKBOX         RWidgetType = 0x0211
	R_WIDGET_SLIDER           RWidgetType = 0x0212
	R_WIDGET_PROGRESSBAR      RWidgetType = 0x0213
	R_WIDGET_IMAGE            RWidgetType = 0x0214
	R_WIDGET_TEXT_INPUT       RWidgetType = 0x0215
	R_WIDGET_SPIN_BOX         RWidgetType = 0x0216
	R_WIDGET_COMBO_BOX        RWidgetType = 0x0217
	R_WIDGET_SEPARATOR        RWidgetType = 0x0218
	R_WIDGET_LIST_VIEW        RWidgetType = 0x0219
	R_WIDGET_TREE_VIEW        RWidgetType = 0x021A
	R_WIDGET_MENU_BAR         RWidgetType = 0x021B
	R_WIDGET_MENU             RWidgetType = 0x021C
	R_WIDGET_MENU_ITEM        RWidgetType = 0x021D
	R_WIDGET_VIEWPORT         RWidgetType = 0x021E
	R_WIDGET_CUSTOM           RWidgetType = 0x021F
	R_WIDGET_TEXT_EDITOR      RWidgetType = 0x0220
	R_WIDGET_HEADER_BAR       RWidgetType = 0x0221
	R_WIDGET_DOCK_AREA        RWidgetType = 0x0222
	R_WIDGET_ISLAND           RWidgetType = 0x0223
	R_WIDGET_FILE_BROWSER     RWidgetType = 0x0224
	R_WIDGET_BACKGROUND_BLUR  RWidgetType = 0x0225
	R_WIDGET_COLOR_PICKER     RWidgetType = 0x0226
	R_WIDGET_TIMELINE         RWidgetType = 0x0227
	R_WIDGET_NODE_GRAPH       RWidgetType = 0x0228
	R_WIDGET_TILE_VIEW        RWidgetType = 0x0229
	R_WIDGET_BLOCK_EDITOR     RWidgetType = 0x022A
	R_WIDGET_TABLE            RWidgetType = 0x022B
	R_WIDGET_DATE_PICKER      RWidgetType = 0x022C
	R_WIDGET_TIME_PICKER      RWidgetType = 0x022D
	R_WIDGET_TOAST            RWidgetType = 0x022E
	R_WIDGET_BREADCRUMB       RWidgetType = 0x022F
	R_WIDGET_RATING           RWidgetType = 0x0230
	R_WIDGET_PAGINATION       RWidgetType = 0x0231
	R_WIDGET_PLOT             RWidgetType = 0x0232
	R_WIDGET_PDF_VIEW         RWidgetType = 0x0233
	R_WIDGET_CHART            RWidgetType = 0x0234
	R_WIDGET_MAP_VIEW         RWidgetType = 0x0235
	R_WIDGET_CAROUSEL         RWidgetType = 0x0236
	R_WIDGET_SYSTEM_WEB_VIEW  RWidgetType = 0x0237
	R_WIDGET_DIFF_VIEW        RWidgetType = 0x0238
	R_WIDGET_MERMAID_VIEW     RWidgetType = 0x0239
	R_WIDGET_TREE_TABLE       RWidgetType = 0x023A
	R_WIDGET_RICH_TEXT_EDITOR RWidgetType = 0x023B
	R_WIDGET_VIDEO_VIEW       RWidgetType = 0x023C
	R_WIDGET_LOTTIE_VIEW      RWidgetType = 0x023D
)

type RHAlign int32

const (
	R_HALIGN_FILL   RHAlign = 0x0240
	R_HALIGN_LEFT   RHAlign = 0x0241
	R_HALIGN_CENTER RHAlign = 0x0242
	R_HALIGN_RIGHT  RHAlign = 0x0243
)

type RVAlign int32

const (
	R_VALIGN_FILL   RVAlign = 0x0250
	R_VALIGN_TOP    RVAlign = 0x0251
	R_VALIGN_CENTER RVAlign = 0x0252
	R_VALIGN_BOTTOM RVAlign = 0x0253
)

type RVisibility int32

const (
	R_VISIBLE   RVisibility = 0x0260
	R_HIDDEN    RVisibility = 0x0261
	R_COLLAPSED RVisibility = 0x0262
)

// RTransition: How a widget arrives. A transition animates what the widget and its children draw; the layout
// is not affected, the widget is in place from the first frame for its neighbours and for the mouse.
type RTransition int32

const (
	R_TRANSITION_NONE        RTransition = 0x0300
	R_TRANSITION_FADE        RTransition = 0x0301
	R_TRANSITION_POP         RTransition = 0x0302
	R_TRANSITION_ZOOM        RTransition = 0x0303
	R_TRANSITION_FLY_UP      RTransition = 0x0304
	R_TRANSITION_FLY_DOWN    RTransition = 0x0305
	R_TRANSITION_FLY_LEFT    RTransition = 0x0306
	R_TRANSITION_FLY_RIGHT   RTransition = 0x0307
	R_TRANSITION_DROP        RTransition = 0x0308
	R_TRANSITION_SLIDE_LEFT  RTransition = 0x0309
	R_TRANSITION_SLIDE_RIGHT RTransition = 0x030A
)

type ROrientation int32

const (
	R_HORIZONTAL ROrientation = 0x0270
	R_VERTICAL   ROrientation = 0x0271
)

// RBlurStyle: The looks of a R_WIDGET_BACKGROUND_BLUR. The first three are drawn by Raven from what the
// window shows behind the widget; the last one is the blur of the OS, which sees what is behind the window
// itself.
type RBlurStyle int32

const (
	R_BLUR_PLAIN   RBlurStyle = 0x0440
	R_BLUR_FROSTED RBlurStyle = 0x0441
	R_BLUR_GLASS   RBlurStyle = 0x0442
	R_BLUR_NATIVE  RBlurStyle = 0x0443
)

type RDirection int32

const (
	R_DIRECTION_INHERIT RDirection = 0
	R_DIRECTION_LTR     RDirection = 0x0720
	R_DIRECTION_RTL     RDirection = 0x0721
	R_DIRECTION_AUTO    RDirection = 0x0722
)

type RTextAlign int32

const (
	R_TEXT_ALIGN_LEFT   RTextAlign = 0x0280
	R_TEXT_ALIGN_CENTER RTextAlign = 0x0281
	R_TEXT_ALIGN_RIGHT  RTextAlign = 0x0282
)

type RToastKind int32

const (
	R_TOAST_INFO    RToastKind = 0x04E0
	R_TOAST_SUCCESS RToastKind = 0x04E1
	R_TOAST_WARNING RToastKind = 0x04E2
	R_TOAST_ERROR   RToastKind = 0x04E3
)

// RToastQueue: What a Toast does with a message that comes while another one is shown.
type RToastQueue int32

const (
	R_TOAST_REPLACE  RToastQueue = 0x0500
	R_TOAST_SEQUENCE RToastQueue = 0x0501
	R_TOAST_STACK    RToastQueue = 0x0502
)

type RButtonStyle int32

const (
	R_BUTTON_DEFAULT RButtonStyle = 0x0290
	R_BUTTON_PRIMARY RButtonStyle = 0x0291
	R_BUTTON_FLAT    RButtonStyle = 0x0292
)

type RCheckboxStyle int32

const (
	R_CHECKBOX_CHECK  RCheckboxStyle = 0x02A0
	R_CHECKBOX_RADIO  RCheckboxStyle = 0x02A1
	R_CHECKBOX_SWITCH RCheckboxStyle = 0x02A2
)

type RStretch int32

const (
	R_STRETCH_FILL  RStretch = 0x02B0
	R_STRETCH_FIT   RStretch = 0x02B1
	R_STRETCH_COVER RStretch = 0x02B2
	R_STRETCH_NONE  RStretch = 0x02B3
)

// RPlotAxis: The axes of a Plot.
type RPlotAxis int32

const (
	R_PLOT_X  RPlotAxis = 0x0520
	R_PLOT_Y  RPlotAxis = 0x0521
	R_PLOT_X2 RPlotAxis = 0x0522
	R_PLOT_Y2 RPlotAxis = 0x0523
)

// RPdfFit: How a PdfView sizes its pages.
type RPdfFit int32

const (
	R_PDF_FIT_WIDTH RPdfFit = 0x05C0
	R_PDF_FIT_PAGE  RPdfFit = 0x05C1
	R_PDF_FIT_NONE  RPdfFit = 0x05C2
)

// RPdfStatus: What a PdfView holds.
type RPdfStatus int32

const (
	R_PDF_EMPTY          RPdfStatus = 0x05D0
	R_PDF_LOADED         RPdfStatus = 0x05D1
	R_PDF_NEEDS_PASSWORD RPdfStatus = 0x05D2
	R_PDF_ERROR          RPdfStatus = 0x05D3
	R_PDF_UNAVAILABLE    RPdfStatus = 0x05D4
)

// RPdfFont: The fonts of a PDF document (Rpdf_document_set_font): those of Raven, then the ones added (2,
// 3...).
type RPdfFont int32

const (
	R_PDF_FONT_SANS RPdfFont = 0
	R_PDF_FONT_MONO RPdfFont = 1
)

// RPdfPaint: How a shape of a PDF document is painted: a bitmask.
type RPdfPaint int32

const (
	R_PDF_FILL   RPdfPaint = 1
	R_PDF_STROKE RPdfPaint = 2
)

// RPdfTextStyle: A bitmask of styles of the text of a PDF document.
type RPdfTextStyle int32

const (
	R_PDF_TEXT_BOLD      RPdfTextStyle = 1
	R_PDF_TEXT_ITALIC    RPdfTextStyle = 2
	R_PDF_TEXT_UNDERLINE RPdfTextStyle = 4
)

type RPdfPrintFlags int32

const (
	R_PDF_PRINT_NO_DIALOG RPdfPrintFlags = 1
)

// RMapTileState: Where a tile of a MapView stands (Rmap_view_get_tile_state).
type RMapTileState int32

const (
	R_MAP_TILE_NONE    RMapTileState = 0x0600
	R_MAP_TILE_PENDING RMapTileState = 0x0601
	R_MAP_TILE_LOADED  RMapTileState = 0x0602
	R_MAP_TILE_FAILED  RMapTileState = 0x0603
)

// RPlotScale: How an axis of a Plot spreads its values.
type RPlotScale int32

const (
	R_PLOT_SCALE_LINEAR RPlotScale = 0x0530
	R_PLOT_SCALE_LOG    RPlotScale = 0x0531
	R_PLOT_SCALE_SYMLOG RPlotScale = 0x0532
)

// RPlotLine: How the line of a series of a Plot is drawn.
type RPlotLine int32

const (
	R_PLOT_LINE_SOLID    RPlotLine = 0x0540
	R_PLOT_LINE_DASHED   RPlotLine = 0x0541
	R_PLOT_LINE_DOTTED   RPlotLine = 0x0542
	R_PLOT_LINE_DASH_DOT RPlotLine = 0x0543
	R_PLOT_LINE_NONE     RPlotLine = 0x0544
)

// RPlotMarker: The mark drawn on each point of a series of a Plot.
type RPlotMarker int32

const (
	R_PLOT_MARKER_NONE          RPlotMarker = 0x0550
	R_PLOT_MARKER_CIRCLE        RPlotMarker = 0x0551
	R_PLOT_MARKER_SQUARE        RPlotMarker = 0x0552
	R_PLOT_MARKER_DIAMOND       RPlotMarker = 0x0553
	R_PLOT_MARKER_TRIANGLE_UP   RPlotMarker = 0x0554
	R_PLOT_MARKER_TRIANGLE_DOWN RPlotMarker = 0x0555
	R_PLOT_MARKER_CROSS         RPlotMarker = 0x0556
	R_PLOT_MARKER_PLUS          RPlotMarker = 0x0557
	R_PLOT_MARKER_ASTERISK      RPlotMarker = 0x0558
)

// RPlotLegend: Where the legend of a Plot is.
type RPlotLegend int32

const (
	R_PLOT_LEGEND_HIDDEN       RPlotLegend = 0x0560
	R_PLOT_LEGEND_TOP_LEFT     RPlotLegend = 0x0561
	R_PLOT_LEGEND_TOP          RPlotLegend = 0x0562
	R_PLOT_LEGEND_TOP_RIGHT    RPlotLegend = 0x0563
	R_PLOT_LEGEND_RIGHT        RPlotLegend = 0x0564
	R_PLOT_LEGEND_BOTTOM_RIGHT RPlotLegend = 0x0565
	R_PLOT_LEGEND_BOTTOM       RPlotLegend = 0x0566
	R_PLOT_LEGEND_BOTTOM_LEFT  RPlotLegend = 0x0567
	R_PLOT_LEGEND_LEFT         RPlotLegend = 0x0568
	R_PLOT_LEGEND_OUTSIDE      RPlotLegend = 0x0569
)

// RChartKind: What a Chart draws.
type RChartKind int32

const (
	R_CHART_PIE       RChartKind = 0x0590
	R_CHART_DONUT     RChartKind = 0x0591
	R_CHART_GAUGE     RChartKind = 0x0592
	R_CHART_HEATMAP   RChartKind = 0x0593
	R_CHART_SPARKLINE RChartKind = 0x0594
)

// RSystemWebViewEvent: What happens in a SystemWebView (Rsystem_web_view_set_event_callback).
type RSystemWebViewEvent int32

const (
	R_SYSTEM_WEB_VIEW_NAVIGATED RSystemWebViewEvent = 0x0B90
	R_SYSTEM_WEB_VIEW_TITLE     RSystemWebViewEvent = 0x0B91
	R_SYSTEM_WEB_VIEW_LOADING   RSystemWebViewEvent = 0x0B92
	R_SYSTEM_WEB_VIEW_LOADED    RSystemWebViewEvent = 0x0B93
	R_SYSTEM_WEB_VIEW_FAILED    RSystemWebViewEvent = 0x0B94
)

// RMediaState: Where a media player is (Rmedia_player_get_state).
type RMediaState int32

const (
	R_MEDIA_EMPTY   RMediaState = 0x0CD0
	R_MEDIA_LOADING RMediaState = 0x0CD1
	R_MEDIA_PAUSED  RMediaState = 0x0CD2
	R_MEDIA_PLAYING RMediaState = 0x0CD3
	R_MEDIA_ENDED   RMediaState = 0x0CD4
	R_MEDIA_ERROR   RMediaState = 0x0CD5
)

// RMediaEvent: What a media player tells (Rmedia_player_set_event_callback).
type RMediaEvent int32

const (
	R_MEDIA_EVENT_STATE  RMediaEvent = 0x0CD8
	R_MEDIA_EVENT_LOADED RMediaEvent = 0x0CD9
	R_MEDIA_EVENT_TIME   RMediaEvent = 0x0CDA
	R_MEDIA_EVENT_ENDED  RMediaEvent = 0x0CDB
	R_MEDIA_EVENT_ERROR  RMediaEvent = 0x0CDC
)

// RLottieEvent: What happened to the playback of a LottieView (RLottieCallback).
type RLottieEvent int32

const (
	R_LOTTIE_COMPLETE RLottieEvent = 0x0E80
	R_LOTTIE_LOOP     RLottieEvent = 0x0E81
)

// RTableSelectionMode: How the rows of a Table are selected (Rtable_set_selection_mode).
type RTableSelectionMode int32

const (
	R_TABLE_SELECTION_SINGLE   RTableSelectionMode = 0x0BC0
	R_TABLE_SELECTION_MULTIPLE RTableSelectionMode = 0x0BC1
	R_TABLE_SELECTION_NONE     RTableSelectionMode = 0x0BC2
)

// RTableColumnKind: What the cells of a column show (Rtable_set_column_kind).
type RTableColumnKind int32

const (
	R_TABLE_COLUMN_TEXT     RTableColumnKind = 0x0BD0
	R_TABLE_COLUMN_CHECK    RTableColumnKind = 0x0BD1
	R_TABLE_COLUMN_PROGRESS RTableColumnKind = 0x0BD2
)

// RDateSelectionMode: What a DatePicker chooses (SelectionMode="Single|Range" in XML).
type RDateSelectionMode int32

const (
	R_DATE_SELECTION_SINGLE RDateSelectionMode = 0x0D00
	R_DATE_SELECTION_RANGE  RDateSelectionMode = 0x0D01
)

// RSyntax: Shorthands of Rtext_editor_set_language for two languages.
type RSyntax int32

const (
	R_SYNTAX_NONE RSyntax = 0x0340
	R_SYNTAX_XML  RSyntax = 0x0341
	R_SYNTAX_C    RSyntax = 0x0342
)

type RLanguageFlags int32

const (
	R_LANGUAGE_MARKUP          RLanguageFlags = 1
	R_LANGUAGE_STYLE_SHEET     RLanguageFlags = 2
	R_LANGUAGE_NESTED_COMMENTS RLanguageFlags = 4
	R_LANGUAGE_CHAR_LITERALS   RLanguageFlags = 8
	R_LANGUAGE_INDENT_ON_COLON RLanguageFlags = 0x0010
	R_LANGUAGE_IGNORE_CASE     RLanguageFlags = 0x0020
	R_LANGUAGE_EMBEDS          RLanguageFlags = 0x0040
	R_LANGUAGE_FORMATTED_TEXT  RLanguageFlags = 0x0080
)

// RToken: What a part of the text is, for the language of the editor (Rtext_editor_get_token).
type RToken int32

const (
	R_TOKEN_TEXT        RToken = 0x03A0
	R_TOKEN_COMMENT     RToken = 0x03A1
	R_TOKEN_STRING      RToken = 0x03A2
	R_TOKEN_NUMBER      RToken = 0x03A3
	R_TOKEN_KEYWORD     RToken = 0x03A4
	R_TOKEN_TYPE        RToken = 0x03A5
	R_TOKEN_FUNCTION    RToken = 0x03A6
	R_TOKEN_TAG         RToken = 0x03A7
	R_TOKEN_ATTRIBUTE   RToken = 0x03A8
	R_TOKEN_PUNCTUATION RToken = 0x03A9
	R_TOKEN_DIRECTIVE   RToken = 0x03AA
	R_TOKEN_HEADING     RToken = 0x03AB
	R_TOKEN_STRONG      RToken = 0x03AC
	R_TOKEN_EMPHASIS    RToken = 0x03AD
	R_TOKEN_LINK        RToken = 0x03AE
)

// RSearchFlags: Options of a search (Rtext_editor_set_search), a bitmask.
type RSearchFlags int32

const (
	R_SEARCH_MATCH_CASE RSearchFlags = 1
	R_SEARCH_WHOLE_WORD RSearchFlags = 2
	R_SEARCH_REGEX      RSearchFlags = 4
)

// RMarkerKind: What a marker says about the text it underlines.
type RMarkerKind int32

const (
	R_MARKER_ERROR   RMarkerKind = 0x0350
	R_MARKER_WARNING RMarkerKind = 0x0351
	R_MARKER_INFO    RMarkerKind = 0x0352
)

// RRichTextStyle: Looks of text: a bitmask.
type RRichTextStyle int32

const (
	R_RICH_TEXT_BOLD          RRichTextStyle = 1
	R_RICH_TEXT_ITALIC        RRichTextStyle = 2
	R_RICH_TEXT_UNDERLINE     RRichTextStyle = 4
	R_RICH_TEXT_STRIKETHROUGH RRichTextStyle = 8
	R_RICH_TEXT_CODE          RRichTextStyle = 0x0010
	R_RICH_TEXT_LINK          RRichTextStyle = 0x0020
)

// RRichTextBlock: Kinds of paragraphs.
type RRichTextBlock int32

const (
	R_RICH_TEXT_PARAGRAPH     RRichTextBlock = 0x0CC0
	R_RICH_TEXT_HEADING_1     RRichTextBlock = 0x0CC1
	R_RICH_TEXT_HEADING_2     RRichTextBlock = 0x0CC2
	R_RICH_TEXT_HEADING_3     RRichTextBlock = 0x0CC3
	R_RICH_TEXT_BULLET_LIST   RRichTextBlock = 0x0CC4
	R_RICH_TEXT_NUMBERED_LIST RRichTextBlock = 0x0CC5
	R_RICH_TEXT_QUOTE         RRichTextBlock = 0x0CC6
	R_RICH_TEXT_CODE_BLOCK    RRichTextBlock = 0x0CC7
)

// RHeaderButtons: Buttons of a header bar.
type RHeaderButtons int32

const (
	R_HEADER_NO_BUTTONS  RHeaderButtons = 0
	R_HEADER_CLOSE       RHeaderButtons = 1
	R_HEADER_MINIMIZE    RHeaderButtons = 2
	R_HEADER_MAXIMIZE    RHeaderButtons = 4
	R_HEADER_ALL_BUTTONS RHeaderButtons = 7
)

// RTaskbarProgress: A progress bar on the icon of the application (Rwindow_set_taskbar_progress).
type RTaskbarProgress int32

const (
	R_TASKBAR_PROGRESS_NONE          RTaskbarProgress = 0x07A0
	R_TASKBAR_PROGRESS_NORMAL        RTaskbarProgress = 0x07A1
	R_TASKBAR_PROGRESS_PAUSED        RTaskbarProgress = 0x07A2
	R_TASKBAR_PROGRESS_ERROR         RTaskbarProgress = 0x07A3
	R_TASKBAR_PROGRESS_INDETERMINATE RTaskbarProgress = 0x07A4
)

// RDockSide: Where a panel goes in a dock area, relative to another panel or to the whole area.
type RDockSide int32

const (
	R_DOCK_LEFT   RDockSide = 0x0360
	R_DOCK_RIGHT  RDockSide = 0x0361
	R_DOCK_TOP    RDockSide = 0x0362
	R_DOCK_BOTTOM RDockSide = 0x0363
	R_DOCK_TAB    RDockSide = 0x0364
)

type RDockFloatMode int32

const (
	R_DOCK_FLOAT_WINDOW    RDockFloatMode = 0
	R_DOCK_FLOAT_IN_WINDOW RDockFloatMode = 1
)

type RVisualPreset int32

const (
	R_PRESET_AUTO      RVisualPreset = 0x0510
	R_PRESET_MODERN    RVisualPreset = 0x0511
	R_PRESET_BLUEPRINT RVisualPreset = 0x0512
	R_PRESET_BLENDER   RVisualPreset = 0x0513
	R_PRESET_NEON      RVisualPreset = 0x0514
)

// RTimelineItem: What an item of a timeline is.
type RTimelineItem int32

const (
	R_TIMELINE_NONE   RTimelineItem = 0x0460
	R_TIMELINE_CLIP   RTimelineItem = 0x0461
	R_TIMELINE_KEY    RTimelineItem = 0x0462
	R_TIMELINE_MARKER RTimelineItem = 0x0463
)

type RBlockShape int32

const (
	R_BLOCK_STATEMENT RBlockShape = 0x0700
	R_BLOCK_HAT       RBlockShape = 0x0701
	R_BLOCK_CAP       RBlockShape = 0x0702
	R_BLOCK_C         RBlockShape = 0x0703
	R_BLOCK_REPORTER  RBlockShape = 0x0704
	R_BLOCK_BOOLEAN   RBlockShape = 0x0705
)

type RBlockPlace int32

const (
	R_BLOCK_NEXT  RBlockPlace = 0x0710
	R_BLOCK_BODY  RBlockPlace = 0x0711
	R_BLOCK_INPUT RBlockPlace = 0x0712
)

type RDiffViewMode int32

const (
	R_DIFF_VIEW_UNIFIED RDiffViewMode = 0x0C50
	R_DIFF_VIEW_SPLIT   RDiffViewMode = 0x0C51
)

type RDiffSide int32

const (
	R_DIFF_LEFT  RDiffSide = 0x0C54
	R_DIFF_RIGHT RDiffSide = 0x0C55
)

type RDiffRowKind int32

const (
	R_DIFF_ROW_SAME    RDiffRowKind = 0x0C58
	R_DIFF_ROW_REMOVED RDiffRowKind = 0x0C59
	R_DIFF_ROW_ADDED   RDiffRowKind = 0x0C5A
	R_DIFF_ROW_CHANGED RDiffRowKind = 0x0C5B
	R_DIFF_ROW_FOLD    RDiffRowKind = 0x0C5C
	R_DIFF_ROW_HUNK    RDiffRowKind = 0x0C5D
	R_DIFF_ROW_FILE    RDiffRowKind = 0x0C5E
	R_DIFF_ROW_NOTE    RDiffRowKind = 0x0C5F
)

// RDiffFlags: How lines are compared (Rdiff_view_set_flags, Rdiff_unified).
type RDiffFlags int32

const (
	R_DIFF_IGNORE_TRAILING_SPACE RDiffFlags = 1
	R_DIFF_IGNORE_SPACE          RDiffFlags = 2
	R_DIFF_IGNORE_CASE           RDiffFlags = 4
)

type RMermaidKind int32

const (
	R_MERMAID_NONE      RMermaidKind = 0x0CF0
	R_MERMAID_FLOWCHART RMermaidKind = 0x0CF1
	R_MERMAID_SEQUENCE  RMermaidKind = 0x0CF2
	R_MERMAID_STATE     RMermaidKind = 0x0CF3
	R_MERMAID_PIE       RMermaidKind = 0x0CF4
	R_MERMAID_CLASS     RMermaidKind = 0x0CF5
	R_MERMAID_ER        RMermaidKind = 0x0CF6
	R_MERMAID_GANTT     RMermaidKind = 0x0CF7
	R_MERMAID_XYCHART   RMermaidKind = 0x0E90
	R_MERMAID_TIMELINE  RMermaidKind = 0x0E91
	R_MERMAID_GITGRAPH  RMermaidKind = 0x0E92
	R_MERMAID_MINDMAP   RMermaidKind = 0x0E93
)

type RMermaidFit int32

const (
	R_MERMAID_FIT_WIDTH   RMermaidFit = 0x0CF8
	R_MERMAID_FIT_NONE    RMermaidFit = 0x0CF9
	R_MERMAID_FIT_CONTAIN RMermaidFit = 0x0CFA
)

// RNotificationUrgency: How much a notification of the system asks for attention (Rnotification_show).
type RNotificationUrgency int32

const (
	R_NOTIFICATION_LOW      RNotificationUrgency = 0x04F0
	R_NOTIFICATION_NORMAL   RNotificationUrgency = 0x04F1
	R_NOTIFICATION_CRITICAL RNotificationUrgency = 0x04F2
)

// RNotificationEvent: What happened to a notification (Rnotification_set_callback).
type RNotificationEvent int32

const (
	R_NOTIFICATION_ACTIVATED      RNotificationEvent = 0x0C20
	R_NOTIFICATION_ACTION_INVOKED RNotificationEvent = 0x0C21
	R_NOTIFICATION_DISMISSED      RNotificationEvent = 0x0C22
)

// RNotificationFeature: What the notifications of the system can do here (Rnotification_supports).
type RNotificationFeature int32

const (
	R_NOTIFICATION_FEATURE_ACTIONS   RNotificationFeature = 1
	R_NOTIFICATION_FEATURE_REPLACE   RNotificationFeature = 2
	R_NOTIFICATION_FEATURE_CLOSE     RNotificationFeature = 4
	R_NOTIFICATION_FEATURE_ICON      RNotificationFeature = 8
	R_NOTIFICATION_FEATURE_ACTIVATED RNotificationFeature = 0x0010
	R_NOTIFICATION_FEATURE_DISMISSED RNotificationFeature = 0x0020
)

type RFileDialogFlags int32

const (
	R_FILE_DIALOG_MULTIPLE    RFileDialogFlags = 1
	R_FILE_DIALOG_RAVEN       RFileDialogFlags = 2
	R_FILE_DIALOG_SHOW_HIDDEN RFileDialogFlags = 4
)

type RFileBrowserMode int32

const (
	R_FILE_BROWSER_OPEN   RFileBrowserMode = 0x0380
	R_FILE_BROWSER_SAVE   RFileBrowserMode = 0x0381
	R_FILE_BROWSER_FOLDER RFileBrowserMode = 0x0382
)

type RMessageButtons int32

const (
	R_MESSAGE_OK            RMessageButtons = 0x0390
	R_MESSAGE_OK_CANCEL     RMessageButtons = 0x0391
	R_MESSAGE_YES_NO        RMessageButtons = 0x0392
	R_MESSAGE_YES_NO_CANCEL RMessageButtons = 0x0393
)

type RMessageResult int32

const (
	R_MESSAGE_RESULT_CANCEL RMessageResult = 0
	R_MESSAGE_RESULT_OK     RMessageResult = 1
	R_MESSAGE_RESULT_YES    RMessageResult = 2
	R_MESSAGE_RESULT_NO     RMessageResult = 3
)

// RPermission: What the application may be allowed to use (Rpermission_request).
type RPermission int32

const (
	R_PERMISSION_CAMERA        RPermission = 0x0C00
	R_PERMISSION_NOTIFICATIONS RPermission = 0x0C01
	R_PERMISSION_PHOTOS        RPermission = 0x0C02
	R_PERMISSION_MICROPHONE    RPermission = 0x0C03
	R_PERMISSION_LOCATION      RPermission = 0x0C04
)

// RPermissionStatus: What the user answered, or would be asked (Rpermission_get_status).
type RPermissionStatus int32

const (
	R_PERMISSION_UNSUPPORTED RPermissionStatus = 0x0C10
	R_PERMISSION_NOT_ASKED   RPermissionStatus = 0x0C11
	R_PERMISSION_GRANTED     RPermissionStatus = 0x0C12
	R_PERMISSION_LIMITED     RPermissionStatus = 0x0C13
	R_PERMISSION_DENIED      RPermissionStatus = 0x0C14
	R_PERMISSION_BLOCKED     RPermissionStatus = 0x0C15
)

// RDeviceResult: How a request of a picker, the camera or a share sheet ended.
type RDeviceResult int32

const (
	R_DEVICE_DONE        RDeviceResult = 0x0C20
	R_DEVICE_CANCELLED   RDeviceResult = 0x0C21
	R_DEVICE_DENIED      RDeviceResult = 0x0C22
	R_DEVICE_UNSUPPORTED RDeviceResult = 0x0C23
	R_DEVICE_BUSY        RDeviceResult = 0x0C24
	R_DEVICE_FAILED      RDeviceResult = 0x0C25
)

// RHaptic: A short vibration that answers a touch (Rhaptic_play).
type RHaptic int32

const (
	R_HAPTIC_LIGHT     RHaptic = 0x0C30
	R_HAPTIC_MEDIUM    RHaptic = 0x0C31
	R_HAPTIC_HEAVY     RHaptic = 0x0C32
	R_HAPTIC_SELECTION RHaptic = 0x0C33
	R_HAPTIC_SUCCESS   RHaptic = 0x0C34
	R_HAPTIC_WARNING   RHaptic = 0x0C35
	R_HAPTIC_ERROR     RHaptic = 0x0C36
)

// RDeviceRequest: Which request an answer given after a restart was for (Rdevice_set_restored_callback).
type RDeviceRequest int32

const (
	R_DEVICE_REQUEST_OPEN_FILES    RDeviceRequest = 0x0C50
	R_DEVICE_REQUEST_SAVE_FILE     RDeviceRequest = 0x0C51
	R_DEVICE_REQUEST_SELECT_FOLDER RDeviceRequest = 0x0C52
	R_DEVICE_REQUEST_TAKE_PHOTO    RDeviceRequest = 0x0C53
	R_DEVICE_REQUEST_PICK_PHOTOS   RDeviceRequest = 0x0C54
)

// RMotion: How a spring moves. Animations in Raven are springs, as on iOS: a value is pulled toward its
// target and may run past it before settling, which is what makes a control feel alive rather than
// mechanical.
type RMotion int32

const (
	R_MOTION_SNAPPY RMotion = 0x0320
	R_MOTION_SMOOTH RMotion = 0x0321
	R_MOTION_BOUNCY RMotion = 0x0322
	R_MOTION_WOBBLY RMotion = 0x0323
)

// REffect: The effects that come with Raven (Reffect_get).
type REffect int32

const (
	R_EFFECT_AURORA    REffect = 0x0B40
	R_EFFECT_SHIMMER   REffect = 0x0B41
	R_EFFECT_NEON      REffect = 0x0B42
	R_EFFECT_RIPPLE    REffect = 0x0B43
	R_EFFECT_PLASMA    REffect = 0x0B44
	R_EFFECT_GRAIN     REffect = 0x0B45
	R_EFFECT_SPOTLIGHT REffect = 0x0B46
	R_EFFECT_MESH      REffect = 0x0B47
)

// RShaderFlags: Flags of Rshader_create.
type RShaderFlags int32

const (
	R_SHADER_BACKDROP RShaderFlags = 1
	R_SHADER_ANIMATED RShaderFlags = 2
)

// RXmlValueType: The kind of value an attribute takes.
type RXmlValueType int32

const (
	R_XML_TEXT    RXmlValueType = 0x03C0
	R_XML_BOOL    RXmlValueType = 0x03C1
	R_XML_NUMBER  RXmlValueType = 0x03C2
	R_XML_CHOICE  RXmlValueType = 0x03C3
	R_XML_COLOR   RXmlValueType = 0x03C4
	R_XML_ACTION  RXmlValueType = 0x03C5
	R_XML_FILE    RXmlValueType = 0x03C6
	R_XML_NUMBERS RXmlValueType = 0x03C7
	R_XML_LIST    RXmlValueType = 0x03C8
)

// RClock: How the hours of a time are shown.
type RClock int32

const (
	R_CLOCK_AUTO    RClock = 0x0C30
	R_CLOCK_12_HOUR RClock = 0x0C31
	R_CLOCK_24_HOUR RClock = 0x0C32
)

type RColorFilter int32

const (
	R_COLOR_FILTER_NONE                   RColorFilter = 0x0740
	R_COLOR_FILTER_PROTANOPIA             RColorFilter = 0x0741
	R_COLOR_FILTER_DEUTERANOPIA           RColorFilter = 0x0742
	R_COLOR_FILTER_TRITANOPIA             RColorFilter = 0x0743
	R_COLOR_FILTER_GRAYSCALE              RColorFilter = 0x0744
	R_COLOR_FILTER_INVERT                 RColorFilter = 0x0745
	R_COLOR_FILTER_SIMULATE_PROTANOPIA    RColorFilter = 0x0746
	R_COLOR_FILTER_SIMULATE_DEUTERANOPIA  RColorFilter = 0x0747
	R_COLOR_FILTER_SIMULATE_TRITANOPIA    RColorFilter = 0x0748
	R_COLOR_FILTER_SIMULATE_ACHROMATOPSIA RColorFilter = 0x0749
)

type RAccessibleRole int32

const (
	R_ROLE_AUTO          RAccessibleRole = 0
	R_ROLE_NONE          RAccessibleRole = 0x0760
	R_ROLE_WINDOW        RAccessibleRole = 0x0761
	R_ROLE_GROUP         RAccessibleRole = 0x0762
	R_ROLE_TEXT          RAccessibleRole = 0x0763
	R_ROLE_HEADING       RAccessibleRole = 0x0764
	R_ROLE_LINK          RAccessibleRole = 0x0765
	R_ROLE_BUTTON        RAccessibleRole = 0x0766
	R_ROLE_TOGGLE_BUTTON RAccessibleRole = 0x0767
	R_ROLE_CHECKBOX      RAccessibleRole = 0x0768
	R_ROLE_RADIO_BUTTON  RAccessibleRole = 0x0769
	R_ROLE_SLIDER        RAccessibleRole = 0x076A
	R_ROLE_PROGRESS_BAR  RAccessibleRole = 0x076B
	R_ROLE_SPIN_BUTTON   RAccessibleRole = 0x076C
	R_ROLE_TEXT_FIELD    RAccessibleRole = 0x076D
	R_ROLE_DOCUMENT      RAccessibleRole = 0x076E
	R_ROLE_COMBO_BOX     RAccessibleRole = 0x076F
	R_ROLE_LIST          RAccessibleRole = 0x0770
	R_ROLE_LIST_ITEM     RAccessibleRole = 0x0771
	R_ROLE_TREE          RAccessibleRole = 0x0772
	R_ROLE_TREE_ITEM     RAccessibleRole = 0x0773
	R_ROLE_TABLE         RAccessibleRole = 0x0774
	R_ROLE_MENU_BAR      RAccessibleRole = 0x0775
	R_ROLE_MENU          RAccessibleRole = 0x0776
	R_ROLE_MENU_ITEM     RAccessibleRole = 0x0777
	R_ROLE_TAB_LIST      RAccessibleRole = 0x0778
	R_ROLE_TAB           RAccessibleRole = 0x0779
	R_ROLE_TAB_PANEL     RAccessibleRole = 0x077A
	R_ROLE_TOOLBAR       RAccessibleRole = 0x077B
	R_ROLE_STATUS_BAR    RAccessibleRole = 0x077C
	R_ROLE_DIALOG        RAccessibleRole = 0x077D
	R_ROLE_ALERT         RAccessibleRole = 0x077E
	R_ROLE_IMAGE         RAccessibleRole = 0x077F
	R_ROLE_CANVAS        RAccessibleRole = 0x0780
	R_ROLE_SEPARATOR     RAccessibleRole = 0x0781
	R_ROLE_SCROLL_BAR    RAccessibleRole = 0x0782
	R_ROLE_PANE          RAccessibleRole = 0x0783
)

// RHostService: What a request of a service of the device asks the application for (RHostServiceRequest).
type RHostService int32

const (
	R_HOST_SERVICE_OPEN_FILES    RHostService = 0x0C40
	R_HOST_SERVICE_SAVE_FILE     RHostService = 0x0C41
	R_HOST_SERVICE_SELECT_FOLDER RHostService = 0x0C42
	R_HOST_SERVICE_TAKE_PHOTO    RHostService = 0x0C43
	R_HOST_SERVICE_PICK_PHOTOS   RHostService = 0x0C44
	R_HOST_SERVICE_SHARE         RHostService = 0x0C45
)

type RGoldenStatus int32

const (
	R_GOLDEN_MATCH         RGoldenStatus = 0x0BA0
	R_GOLDEN_UPDATED       RGoldenStatus = 0x0BA1
	R_GOLDEN_MISMATCH      RGoldenStatus = 0x0BA2
	R_GOLDEN_SIZE_MISMATCH RGoldenStatus = 0x0BA3
	R_GOLDEN_MISSING       RGoldenStatus = 0x0BA4
	R_GOLDEN_FAILED        RGoldenStatus = 0x0BA5
)

// Init: Starts the library with default settings on the given backend. The calling thread becomes the UI
// thread. Returns: R_TRUE on success. On failure, see Rerror_get_last.
func Init(backend RBackend) int {
	return int(C.Rinit(C.RBackend(backend)))
}

// Shutdown: Destroys every window, widget and resource, stops the worker and render threads and releases the
// backend.
func Shutdown() {
	C.Rshutdown()
}

func IsInitialized() int {
	return int(C.Ris_initialized())
}

// GetVersion: Returns: The library version, e.g. "0.1.0".
func GetVersion() string {
	return C.GoString(C.Rget_version())
}

// MemoryCheck: Walks the whole heap of Raven and verifies its structure. Returns: R_FALSE when it is
// corrupted (a buffer overrun wrote over a block header). Slow: for tests and for hunting a bug. Thread-safe.
func MemoryCheck() int {
	return int(C.Rmemory_check())
}

// MemoryTrim: Returns to the OS the regions of the heap that hold nothing. Thread-safe.
func MemoryTrim() {
	C.Rmemory_trim()
}

// DrawFrame: Produces one frame: processes the pending OS events without waiting, runs the posted tasks and
// the timers, then lays out, paints and submits every window that changed. A window in which nothing changed
// is not drawn again, so the call is cheap when the UI is idle. Returns: R_FALSE once Rquit was called or the
// last window is closed.
func DrawFrame() int {
	return int(C.Rdraw_frame())
}

// WaitFrame: Same as Rdraw_frame, but first sleeps until there is something to do: an OS event, a posted
// task, a timer, an animation, a pending redraw. timeout_seconds Longest sleep. Negative sleeps without
// limit, 0 does not sleep.
func WaitFrame(timeout_seconds float64) int {
	return int(C.Rwait_frame(C.double(timeout_seconds)))
}

// Quit: Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe.
func Quit(exit_code int) {
	C.Rquit(C.int(exit_code))
}

// GetExitCode: Returns: The code given to Rquit, 0 when the last window was closed.
func GetExitCode() int {
	return int(C.Rget_exit_code())
}

// IsRunning: Returns: R_FALSE once Rquit was called or every window is closed.
func IsRunning() int {
	return int(C.Ris_running())
}

// PollEvents: Processes the pending OS events without producing a frame. Rdraw_frame does it already: only
// useful to keep the windows responsive during a long operation.
func PollEvents() {
	C.Rpoll_events()
}

// WaitEvents: Sleeps until an OS event, a posted task, a timer or a pending redraw, and processes the OS
// events. Rwait_frame does it already. timeout_seconds Maximum wait. Negative waits without limit.
func WaitEvents(timeout_seconds float64) {
	C.Rwait_events(C.double(timeout_seconds))
}

// GetDeltaTime: Returns: Seconds between the last two frames.
func GetDeltaTime() float64 {
	return float64(C.Rget_delta_time())
}

// GetTime: Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe.
func GetTime() float64 {
	return float64(C.Rget_time())
}

// IsAppPaused: Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the
// background.
func IsAppPaused() int {
	return int(C.Ris_app_paused())
}

// InjectAppEvent: Handles an RAppEvent as if the system had sent it: for tests, and for a host application
// (raven_host.h) that knows the lifecycle. UI thread.
func InjectAppEvent(event RAppEvent) {
	C.Rinject_app_event(C.RAppEvent(event))
}

// SetUiScale: Scale of the whole interface, on top of the one of the monitor (RInitDesc.ui_scale at start):
// every window is laid out again. 0.25 .. 4.
func SetUiScale(scale float32) {
	C.Rset_ui_scale(C.float(scale))
}

// SetVsync: R_TRUE: every frame waits for the vertical synchronization of the screen (no tearing, no wasted
// frames); R_FALSE: as fast as possible (RInitDesc.disable_vsync at start). Takes effect at the next frame.
func SetVsync(enabled int) {
	C.Rset_vsync(C.int(enabled))
}

func GetVsync() int {
	return int(C.Rget_vsync())
}

func GetUiScale() float32 {
	return float32(C.Rget_ui_scale())
}

// SetAnimationsEnabled: R_FALSE makes every change immediate: for users who ask for reduced motion
// (Raccessibility_set_reduce_motion), and for tests that read the state right after an input.
func SetAnimationsEnabled(enabled int) {
	C.Rset_animations_enabled(C.int(enabled))
}

func GetAnimationsEnabled() int {
	return int(C.Rget_animations_enabled())
}

// SetAnimationSpeed: Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion.
func SetAnimationSpeed(speed float32) {
	C.Rset_animation_speed(C.float(speed))
}

func GetAnimationSpeed() float32 {
	return float32(C.Rget_animation_speed())
}

// SetAnimationTimeStep: When positive, each frame advances the animations by exactly this many seconds
// instead of the time really elapsed: frames rendered one by one for a video or a screenshot, deterministic
// tests. 0 follows the clock.
func SetAnimationTimeStep(seconds float64) {
	C.Rset_animation_time_step(C.double(seconds))
}

// WakeUp: Wakes Rwait_frame and Rwait_events from any thread.
func WakeUp() {
	C.Rwake_up()
}

func GetWorkerThreadCount() int {
	return int(C.Rget_worker_thread_count())
}

func IsUiThread() int {
	return int(C.Ris_ui_thread())
}

func TimerDestroy(timer ID) {
	C.Rtimer_destroy(C.Rid(timer))
}

func TimerIsValid(timer ID) int {
	return int(C.Rtimer_is_valid(C.Rid(timer)))
}

func ActionUnbind(name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Raction_unbind(name_)
}

// ActionFire: Fires an action as a widget would: the function bound to the name is called, or the default
// handler. What a tool bar button, a script or a test uses to do what a menu item does. sender Passed to the
// function; R_INVALID_ID when there is none.
func ActionFire(name string, sender ID) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Raction_fire(name_, C.Rid(sender))
}

// ActionSetBuiltins: The actions Raven knows by itself: an interface written in XML uses them with no C at
// all (OnClicked="app.quit"). app.quit quits (Rquit(0)) window.close, window.minimize, the window of the
// widget window.maximize, window.restore (maximize goes back when it already is) window.picture_in_picture in
// and out of picture in picture island.expand, island.fold, the island of that window island.toggle
// theme.dark, theme.light, the look of Raven, dark or light theme.toggle theme:NAME Rtheme_use(NAME): a theme
// loaded or built in language:CODE Rlocale_set_language(CODE) open:ADDRESS Ropen_url (https:, mailto:, a
// file) copy:TEXT the text to the clipboard show:NAME, hide:NAME, toggle:NAME the widget named NAME in the
// window (hidden: Collapsed) enable:NAME, disable:NAME focus:NAME page:NAME=2, page:NAME=+1 what a Switcher,
// a TabView, a ComboBox or a ListView shows; +1 and -1 step, and go round A function bound to one of these
// names (Raction_bind) replaces it; the default handler receives the others only. enabled R_FALSE turns them
// all off: a design tool that shows interfaces without running them. On by default.
func ActionSetBuiltins(enabled int) {
	C.Raction_set_builtins(C.int(enabled))
}

// ActionIsBuiltin: Returns: R_TRUE when the name is one of the built-in actions (Raction_set_builtins),
// whether they are on or not.
func ActionIsBuiltin(name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Raction_is_builtin(name_))
}

// OpenUrl: Opens an address with the program the user has for it: a web page in the browser, a mailto: in the
// mail program, a file in its application. Returns at once. On iOS and Android the system opens it (a web
// page, a tel:, a mailto:; not a file: share it with Rshare_show), and Raven must be initialized and this be
// called on the UI thread. Returns: R_FALSE when the OS could not be asked (nothing tells whether a program
// then really opened it).
func OpenUrl(url string) int {
	url_ := C.CString(url)
	defer C.free(unsafe.Pointer(url_))
	return int(C.Ropen_url(url_))
}

func ClipboardSetText(text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rclipboard_set_text(text_)
}

// ClipboardSetHtml: Copies one content in two formats: `html` for the programs that paste formatting (word
// processors, chat, mail) and `text` for the others (editors, terminals). Each program takes the format it
// prefers. Where the window system has no clipboard formats, or `html` is NULL, it is
// Rclipboard_set_text(text).
func ClipboardSetHtml(text string, html string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	html_ := C.CString(html)
	defer C.free(unsafe.Pointer(html_))
	C.Rclipboard_set_html(text_, html_)
}

// ClipboardGetText: Returns: The clipboard text, or "" when empty. Valid until the next call. On iOS a read
// that does not follow a paste of the user (the Paste of a menu, a button, Command-V) shows the system's
// question "Allow Paste?", and on Android 12+ the system says that the application pasted: read it when the
// user pastes, not to look at it. Android lets only the application in front read it.
func ClipboardGetText() string {
	return C.GoString(C.Rclipboard_get_text())
}

// ClipboardHasText: Returns: R_TRUE when the clipboard holds text, without reading it (no question of the
// system on iOS): to enable a Paste button.
func ClipboardHasText() int {
	return int(C.Rclipboard_has_text())
}

// ClipboardHasData: Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven
// converts to it.
func ClipboardHasData(mime string) int {
	mime_ := C.CString(mime)
	defer C.free(unsafe.Pointer(mime_))
	return int(C.Rclipboard_has_data(mime_))
}

// ClipboardHasImage: Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read.
func ClipboardHasImage() int {
	return int(C.Rclipboard_has_image())
}

func ErrorToString(error_ RError) string {
	return C.GoString(C.Rerror_to_string(C.RError(error_)))
}

func SeverityToString(severity RSeverity) string {
	return C.GoString(C.Rseverity_to_string(C.RSeverity(severity)))
}

// WindowCreate: Opens a top-level window. width,height Client size in logical units. flags Bitmask of
// RWindowFlags.
func WindowCreate(title string, width int, height int, flags uint32) ID {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	return ID(C.Rwindow_create(title_, C.int(width), C.int(height), C.Ruint(flags)))
}

// WindowDestroy: Closes a window and deletes its content widgets.
func WindowDestroy(window ID) {
	C.Rwindow_destroy(C.Rid(window))
}

func WindowIsValid(window ID) int {
	return int(C.Rwindow_is_valid(C.Rid(window)))
}

// WindowGetCount: Number of windows of the application: every window made with Rwindow_create or from XML
// that is not destroyed yet, the hidden ones, the splash screen, owned windows (Rwindow_set_owner), the
// floating windows of dock areas and a window Raven opened to show a dialog included. The window of an
// inspector (Rwindow_get_inspector) and the one that shows an island in the camera housing are not counted:
// they belong to their window. A window is no longer counted from the moment it starts to be destroyed
// (Rwindow_destroy, closed, or with its owner). Menus, lists and popups are inside their window
// (Rwindow_get_popup_count).
func WindowGetCount() int {
	return int(C.Rwindow_get_count())
}

// WindowGetAt: Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the order they were
// created; R_INVALID_ID out of range. Destroying a window moves the ones after it down, and takes the windows
// it owns with it: to destroy several, read the handles first, then destroy the ones that are still valid
// (Rwindow_is_valid).
func WindowGetAt(index int) ID {
	return ID(C.Rwindow_get_at(C.int(index)))
}

// WindowSetContent: Sets the root widget of the window. The window takes ownership of the widget; the
// previous content is deleted.
func WindowSetContent(window ID, widget ID) {
	C.Rwindow_set_content(C.Rid(window), C.Rid(widget))
}

func WindowGetContent(window ID) ID {
	return ID(C.Rwindow_get_content(C.Rid(window)))
}

func WindowSetTitle(window ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rwindow_set_title(C.Rid(window), title_)
}

func WindowGetTitle(window ID) string {
	return C.GoString(C.Rwindow_get_title(C.Rid(window)))
}

func WindowSetSize(window ID, width int, height int) {
	C.Rwindow_set_size(C.Rid(window), C.int(width), C.int(height))
}

func WindowGetSize(window ID) (width int, height int) {
	var width_ C.int
	var height_ C.int
	C.Rwindow_get_size(C.Rid(window), &width_, &height_)
	width = int(width_)
	height = int(height_)
	return
}

// WindowClearFocus: No widget of the window has the keyboard focus any more: on mobile, the on-screen
// keyboard goes away.
func WindowClearFocus(window ID) {
	C.Rwindow_clear_focus(C.Rid(window))
}

// WindowSetBackEnabled: R_TRUE while the application has somewhere to go back to (a page under the one
// shown). Android 13 and later ask for Back only while the window wants it (predictive back): at the root
// page the system handles Back itself and animates back to the home screen. Default R_FALSE.
func WindowSetBackEnabled(window ID, enabled int) {
	C.Rwindow_set_back_enabled(C.Rid(window), C.int(enabled))
}

// WindowWantsBack: Returns: R_TRUE while Back would be taken: a popup or dialog is open, or
// Rwindow_set_back_enabled said so.
func WindowWantsBack(window ID) int {
	return int(C.Rwindow_wants_back(C.Rid(window)))
}

func WindowSetMinSize(window ID, width int, height int) {
	C.Rwindow_set_min_size(C.Rid(window), C.int(width), C.int(height))
}

func WindowSetPosition(window ID, x int, y int) {
	C.Rwindow_set_position(C.Rid(window), C.int(x), C.int(y))
}

func WindowGetPosition(window ID) (x int, y int) {
	var x_ C.int
	var y_ C.int
	C.Rwindow_get_position(C.Rid(window), &x_, &y_)
	x = int(x_)
	y = int(y_)
	return
}

// WindowGetFramebufferSize: Size of the drawable area in pixels.
func WindowGetFramebufferSize(window ID) (width int, height int) {
	var width_ C.int
	var height_ C.int
	C.Rwindow_get_framebuffer_size(C.Rid(window), &width_, &height_)
	width = int(width_)
	height = int(height_)
	return
}

// WindowGetScale: Returns: Pixels per logical unit (monitor scale x global UI scale).
func WindowGetScale(window ID) float32 {
	return float32(C.Rwindow_get_scale(C.Rid(window)))
}

func WindowShow(window ID) {
	C.Rwindow_show(C.Rid(window))
}

func WindowHide(window ID) {
	C.Rwindow_hide(C.Rid(window))
}

// WindowFocus: Shows the window in front of the others with the keyboard, and makes the application the
// active one. Rwindow_show alone does not take the keyboard from another application (a prompt that appears
// while the user types elsewhere); this is for a window the user just asked for (a card opened from a tray
// icon). Where the system has no such request, the same as Rwindow_show.
func WindowFocus(window ID) {
	C.Rwindow_focus(C.Rid(window))
}

func WindowMaximize(window ID) {
	C.Rwindow_maximize(C.Rid(window))
}

func WindowMinimize(window ID) {
	C.Rwindow_minimize(C.Rid(window))
}

func WindowRestore(window ID) {
	C.Rwindow_restore(C.Rid(window))
}

func WindowIsMaximized(window ID) int {
	return int(C.Rwindow_is_maximized(C.Rid(window)))
}

func WindowIsMinimized(window ID) int {
	return int(C.Rwindow_is_minimized(C.Rid(window)))
}

// WindowIsActive: Returns: R_TRUE while the window is the one the user is working in.
func WindowIsActive(window ID) int {
	return int(C.Rwindow_is_active(C.Rid(window)))
}

// WindowClose: Asks to close the window, as the close button of its title bar does: the close callback is
// asked first and may refuse.
func WindowClose(window ID) {
	C.Rwindow_close(C.Rid(window))
}

// WindowBeginMove: Custom headers. Call these from a mouse-down handler, while the left button is held: the
// window follows the pointer until the button is released (the widget does not receive the release). A
// R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do it by themselves.
func WindowBeginMove(window ID) {
	C.Rwindow_begin_move(C.Rid(window))
}

func WindowBeginResize(window ID, edge RWindowEdge) {
	C.Rwindow_begin_resize(C.Rid(window), C.RWindowEdge(edge))
}

func WindowSetClearColor(window ID, r float32, g float32, b float32, a float32) {
	C.Rwindow_set_clear_color(C.Rid(window), C.float(r), C.float(g), C.float(b), C.float(a))
}

// WindowSetBackground: Image drawn behind the content, scaled to cover the window: what the glass of a glass
// theme looks through. R_INVALID_ID removes it.
func WindowSetBackground(window ID, texture ID) {
	C.Rwindow_set_background(C.Rid(window), C.Rid(texture))
}

// WindowSetBackdrop: Chooses what shows behind a window created with R_WINDOW_TRANSPARENT (see RBackdrop).
// With anything but R_BACKDROP_NONE the window is not cleared with its color and the wallpaper of the theme
// is not drawn: only what the widgets draw hides the screen. In XML: <Window Backdrop="Blur">. Returns:
// R_TRUE when the window system does it; R_FALSE (the window then stays as it was) without
// R_WINDOW_TRANSPARENT, or when it cannot.
func WindowSetBackdrop(window ID, backdrop RBackdrop) int {
	return int(C.Rwindow_set_backdrop(C.Rid(window), C.RBackdrop(backdrop)))
}

func WindowGetBackdrop(window ID) RBackdrop {
	return RBackdrop(C.Rwindow_get_backdrop(C.Rid(window)))
}

// WindowSetTheme: Gives the window a theme of its own, by name ("Dark", "WindowsLight", or a theme of
// Rtheme_load): everything inside it (its content, its island, its menus, lists and dialogs, its background)
// is drawn with that theme, while the other windows keep the one of the application (Rtheme_use). A widget
// given Rwidget_set_theme keeps its own. In XML: <Window Theme="...">. name NULL or "": the theme of the
// application again. Returns: R_FALSE, after reporting an error, when no theme has that name.
func WindowSetTheme(window ID, name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rwindow_set_theme(C.Rid(window), name_))
}

// WindowGetTheme: Returns: Name of the theme the window is drawn with (the one of the application when it has
// none of its own).
func WindowGetTheme(window ID) string {
	return C.GoString(C.Rwindow_get_theme(C.Rid(window)))
}

// WindowHasOwnTheme: Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme).
func WindowHasOwnTheme(window ID) int {
	return int(C.Rwindow_has_own_theme(C.Rid(window)))
}

// WindowSetOpacity: Opacity of the whole window, its frame included, from 0 to 1: a window that fades, a tool
// that lets what is under it show. Returns: R_FALSE when the window system cannot do it.
func WindowSetOpacity(window ID, opacity float32) int {
	return int(C.Rwindow_set_opacity(C.Rid(window), C.float(opacity)))
}

func WindowGetOpacity(window ID) float32 {
	return float32(C.Rwindow_get_opacity(C.Rid(window)))
}

// WindowSetTopmost: Keeps the window above the other windows (splash screens, tools). Returns: R_FALSE when
// the window system cannot do it.
func WindowSetTopmost(window ID, topmost int) int {
	return int(C.Rwindow_set_topmost(C.Rid(window), C.int(topmost)))
}

// WindowSetOwner: Gives the window an owner (a tool window or an inspector of the main window): it stays
// above its owner, has no button of its own in the taskbar, is minimized and restored with it (where the
// window system does it: Windows, X11), and is destroyed with it (everywhere: Raven destroys the windows a
// window owns before the window). R_INVALID_ID gives the window back its independence. Returns: R_FALSE when
// the window system cannot keep the window with its owner (it is still destroyed with it), or when the owner
// is not valid or is owned by the window (nothing is changed then).
func WindowSetOwner(window ID, owner ID) int {
	return int(C.Rwindow_set_owner(C.Rid(window), C.Rid(owner)))
}

// WindowGetOwner: Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID.
func WindowGetOwner(window ID) ID {
	return ID(C.Rwindow_get_owner(C.Rid(window)))
}

// WindowSetPictureInPicture: Picture in picture: the window becomes a small floating window that stays above
// the other windows, on every desktop (every space of macOS, over the applications in full screen too), in a
// corner of the work area of its monitor. It loses its title bar where the system allows: the empty parts of
// its content move it, its edges resize it, and its size keeps the proportions it was given. Leaving it gives
// back the size, place, frame and state the window had. Raven does not add a button to leave it: the content
// shows one, with the built-in action "window.picture_in_picture" (it goes in and out). Returns: R_FALSE when
// the window system cannot keep a window above the others (Wayland): the window is left as it is.
func WindowSetPictureInPicture(window ID, enabled int) int {
	return int(C.Rwindow_set_picture_in_picture(C.Rid(window), C.int(enabled)))
}

func WindowIsPictureInPicture(window ID) int {
	return int(C.Rwindow_is_picture_in_picture(C.Rid(window)))
}

// WindowSetPictureInPictureLayout: Size (logical units) and corner of the window in picture in picture, for
// the next time it goes in (now, when it is in). 0, 0 (the default): 320 wide, with the proportions the
// content has when it goes in. The proportions of width / height are kept while the user resizes.
func WindowSetPictureInPictureLayout(window ID, width int, height int, corner RPictureInPictureCorner) {
	C.Rwindow_set_picture_in_picture_layout(C.Rid(window), C.int(width), C.int(height), C.RPictureInPictureCorner(corner))
}

// WindowCenter: Centers the window on the work area of its monitor (no task bar).
func WindowCenter(window ID) {
	C.Rwindow_center(C.Rid(window))
}

// WindowSetInspector: Shows (R_TRUE) or hides (R_FALSE) the inspector of the window: a window beside it that
// lists its widgets as a tree, says what the selected one is (type, name, classes, place and size in the
// window, desired size, constraints, slot, visibility, state, style, action, children) and what the last
// frame cost (layout, paint and render times, widgets, instances, draw calls). The selected widget is
// outlined in the window, with its type and size. "Pick" selects the next widget clicked in the window (that
// click goes to the inspector only). It follows the window as it changes; closing it hides it, and it goes
// with the window. Nothing opens it but this function.
func WindowSetInspector(window ID, shown int) {
	C.Rwindow_set_inspector(C.Rid(window), C.int(shown))
}

func WindowIsInspectorShown(window ID) int {
	return int(C.Rwindow_is_inspector_shown(C.Rid(window)))
}

// WindowGetInspector: Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it
// is hidden.
func WindowGetInspector(window ID) ID {
	return ID(C.Rwindow_get_inspector(C.Rid(window)))
}

// WindowIsSplashScreen: Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in
// XML).
func WindowIsSplashScreen(window ID) int {
	return int(C.Rwindow_is_splash_screen(C.Rid(window)))
}

// WindowRequestRedraw: Asks for a new frame even if no widget changed. Thread-safe.
func WindowRequestRedraw(window ID) {
	C.Rwindow_request_redraw(C.Rid(window))
}

// WindowSetContinuousRedraw: R_TRUE redraws the window every frame (games, live viewports).
func WindowSetContinuousRedraw(window ID, enabled int) {
	C.Rwindow_set_continuous_redraw(C.Rid(window), C.int(enabled))
}

// DropSetHighlightRect: During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight in target-local
// logical units (window-local for a window callback). Clipped to the target; zero width or height hides it
// without refusing the drop. Each callback starts with the default highlight again. Dimensions must be finite
// and nonnegative; coordinates must be finite.
func DropSetHighlightRect(x float32, y float32, width float32, height float32) {
	C.Rdrop_set_highlight_rect(C.float(x), C.float(y), C.float(width), C.float(height))
}

// WindowGetFocusedWidget: Widget that has the keyboard focus in the window, or R_INVALID_ID.
func WindowGetFocusedWidget(window ID) ID {
	return ID(C.Rwindow_get_focused_widget(C.Rid(window)))
}

// WindowGetHoveredWidget: Deepest widget under the cursor, or R_INVALID_ID.
func WindowGetHoveredWidget(window ID) ID {
	return ID(C.Rwindow_get_hovered_widget(C.Rid(window)))
}

func WindowGetMousePosition(window ID) (x float32, y float32) {
	var x_ C.float
	var y_ C.float
	C.Rwindow_get_mouse_position(C.Rid(window), &x_, &y_)
	x = float32(x_)
	y = float32(y_)
	return
}

// WindowInjectMouseMove: Inject input as if it came from the OS. Positions are in logical units. Useful for
// automated tests, replays and when Raven is driven by a host application.
func WindowInjectMouseMove(window ID, x float32, y float32) {
	C.Rwindow_inject_mouse_move(C.Rid(window), C.float(x), C.float(y))
}

func WindowInjectMouseButton(window ID, button RMouseButton, pressed int) {
	C.Rwindow_inject_mouse_button(C.Rid(window), C.RMouseButton(button), C.int(pressed))
}

func WindowInjectMouseWheel(window ID, wheel_x float32, wheel_y float32) {
	C.Rwindow_inject_mouse_wheel(C.Rid(window), C.float(wheel_x), C.float(wheel_y))
}

func WindowInjectKey(window ID, key RKey, pressed int, modifiers uint32) {
	C.Rwindow_inject_key(C.Rid(window), C.RKey(key), C.int(pressed), C.Ruint(modifiers))
}

func WindowInjectText(window ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rwindow_inject_text(C.Rid(window), text_)
}

// WindowInjectComposition: The text an input method is composing (preedit: Chinese, Japanese, Korean, dead
// keys), as the platforms send it. The focused TextInput, SpinBox or TextEditor shows it at its caret,
// underlined, in place of its selection, but it is not in its text and no changed callback runs.
// [selection_start, selection_end) are bytes of `text`: the part the input method works on (underlined
// thicker), or the caret when they are equal; -1 is the end of `text`. NULL or "" ends the composition
// without typing anything (cancel). The committed text comes through Rwindow_inject_text, which ends the
// composition too, and so does a change of focus. Ignored when the focus takes no text.
func WindowInjectComposition(window ID, text string, selection_start int, selection_end int) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rwindow_inject_composition(C.Rid(window), text_, C.int(selection_start), C.int(selection_end))
}

// WindowInjectDrag: A drag from another application moves over the window (`inside` R_TRUE) or leaves it.
// Returns: R_TRUE when a drop at this position would be accepted.
func WindowInjectDrag(window ID, x float32, y float32, inside int) int {
	return int(C.Rwindow_inject_drag(C.Rid(window), C.float(x), C.float(y), C.int(inside)))
}

// WindowInjectDragEnd: The end of the drag out of the window that the window system holds
// (Rdrag_begin_external), as it reports it: `operation` is what the target did (an RDragOperation). Returns
// R_FALSE when no such drag is in progress.
func WindowInjectDragEnd(window ID, operation RDragOperation) int {
	return int(C.Rwindow_inject_drag_end(C.Rid(window), C.RDragOperation(operation)))
}

// WindowInjectBack: Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something
// took it.
func WindowInjectBack(window ID) int {
	return int(C.Rwindow_inject_back(C.Rid(window)))
}

// WindowIsKeyDown: R_TRUE while the key is held down in the window (cleared when the window loses the
// keyboard).
func WindowIsKeyDown(window ID, key RKey) int {
	return int(C.Rwindow_is_key_down(C.Rid(window), C.RKey(key)))
}

// WindowIsMouseButtonDown: R_TRUE while the mouse button is held down over (or captured by) the window.
func WindowIsMouseButtonDown(window ID, button RMouseButton) int {
	return int(C.Rwindow_is_mouse_button_down(C.Rid(window), C.RMouseButton(button)))
}

// WindowGetModifiers: Modifiers (RModifier) of the last input event.
func WindowGetModifiers(window ID) uint32 {
	return uint32(C.Rwindow_get_modifiers(C.Rid(window)))
}

// WindowIsMouseInside: R_TRUE while the pointer is over the client area.
func WindowIsMouseInside(window ID) int {
	return int(C.Rwindow_is_mouse_inside(C.Rid(window)))
}

// WindowWantsTextInput: R_TRUE when the keyboard focus is in a text input, spin box or text editor.
func WindowWantsTextInput(window ID) int {
	return int(C.Rwindow_wants_text_input(C.Rid(window)))
}

// WindowGetTextInputText: Its text (UTF-8), valid until it changes; NULL when there is none.
func WindowGetTextInputText(window ID) string {
	return C.GoString(C.Rwindow_get_text_input_text(C.Rid(window)))
}

// WindowGetTextInputSelection: Its selection: start == end is the caret. R_FALSE when there is none.
func WindowGetTextInputSelection(window ID) (result int, start int, end int) {
	var start_ C.int
	var end_ C.int
	result = int(C.Rwindow_get_text_input_selection(C.Rid(window), &start_, &end_))
	start = int(start_)
	end = int(end_)
	return
}

// WindowSetTextInputSelection: Selects bytes [start, end) of it (end before start puts the caret at end).
func WindowSetTextInputSelection(window ID, start int, end int) int {
	return int(C.Rwindow_set_text_input_selection(C.Rid(window), C.int(start), C.int(end)))
}

// WindowReplaceTextInput: Replaces bytes [start, end) of it with `text` and puts the caret after it, as
// typing would (the changed callback runs; MaxLength applies). R_FALSE when there is none or it is read-only.
func WindowReplaceTextInput(window ID, start int, end int, text string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return int(C.Rwindow_replace_text_input(C.Rid(window), C.int(start), C.int(end), text_))
}

// WindowGetTextComposition: The composition of the input method in progress (UTF-8, valid until it changes)
// and its selection in bytes; NULL when there is none. Any output pointer may be NULL.
func WindowGetTextComposition(window ID) (result string, selection_start int, selection_end int) {
	var selection_start_ C.int
	var selection_end_ C.int
	result = C.GoString(C.Rwindow_get_text_composition(C.Rid(window), &selection_start_, &selection_end_))
	selection_start = int(selection_start_)
	selection_end = int(selection_end_)
	return
}

// WindowHasPopup: R_TRUE while a menu, list or dialog is open over the window.
func WindowHasPopup(window ID) int {
	return int(C.Rwindow_has_popup(C.Rid(window)))
}

// WindowGetTextInputRect: Last painted caret in window pixels (x, y, width, height), including scrolling and
// scale. Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the outputs when
// there is no visible editable caret, the window is inactive, or focus changed since painting. Any output
// pointer may be NULL. While an input method composes, it is the caret inside the composition: where its
// candidate window goes.
func WindowGetTextInputRect(window ID) (result int, x int, y int, width int, height int) {
	var x_ C.int
	var y_ C.int
	var width_ C.int
	var height_ C.int
	result = int(C.Rwindow_get_text_input_rect(C.Rid(window), &x_, &y_, &width_, &height_))
	x = int(x_)
	y = int(y_)
	width = int(width_)
	height = int(height_)
	return
}

// WindowGetPopupCount: Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top.
func WindowGetPopupCount(window ID) int {
	return int(C.Rwindow_get_popup_count(C.Rid(window)))
}

// WindowGetPopup: Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID
// out of range.
func WindowGetPopup(window ID, index int) ID {
	return ID(C.Rwindow_get_popup(C.Rid(window), C.int(index)))
}

// WindowSetTabNavigation: R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a
// shortcut). Default R_TRUE.
func WindowSetTabNavigation(window ID, enabled int) {
	C.Rwindow_set_tab_navigation(C.Rid(window), C.int(enabled))
}

// DragBegin: Starts dragging `data` from `source` (call it while a mouse button is held, typically from a
// mouse-move event once the pointer has moved a few units). Until the button is released, the widgets with a
// drop callback (Rwidget_set_drop_callback) under the pointer receive R_DROP_ENTER / MOVE / LEAVE and, on
// release, R_DROP_DROPPED, with `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
// refuses the drop there. Escape cancels. `label` follows the pointer. Returns: R_FALSE when the widget is
// not in a window.
func DragBegin(source ID, type_ string, data string, label string) int {
	type__ := C.CString(type_)
	defer C.free(unsafe.Pointer(type__))
	data_ := C.CString(data)
	defer C.free(unsafe.Pointer(data_))
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	return int(C.Rdrag_begin(C.Rid(source), type__, data_, label_))
}

// DragIsActive: R_TRUE while a drag started by Rdrag_begin is in progress in the window.
func DragIsActive(window ID) int {
	return int(C.Rdrag_is_active(C.Rid(window)))
}

// DragGetType: Type of the drag in progress, or NULL.
func DragGetType(window ID) string {
	return C.GoString(C.Rdrag_get_type(C.Rid(window)))
}

// DragGetData: Data of the drag in progress, or NULL.
func DragGetData(window ID) string {
	return C.GoString(C.Rdrag_get_data(C.Rid(window)))
}

// DragCancel: Ends the drag in progress without dropping (the target receives R_DROP_LEAVE).
func DragCancel(window ID) {
	C.Rdrag_cancel(C.Rid(window))
}

// DragExternalSupported: R_TRUE when the window system lets Raven drag data out of its windows
// (Rdrag_begin_external).
func DragExternalSupported() int {
	return int(C.Rdrag_external_supported())
}

// DragExternalIsActive: R_TRUE from Rdrag_begin_external until its callback was called.
func DragExternalIsActive() int {
	return int(C.Rdrag_external_is_active())
}

func WindowRegisterShortcut(window ID, key RKey, modifiers uint32, action string) {
	action_ := C.CString(action)
	defer C.free(unsafe.Pointer(action_))
	C.Rwindow_register_shortcut(C.Rid(window), C.RKey(key), C.Ruint(modifiers), action_)
}

func WindowUnregisterShortcut(window ID, key RKey, modifiers uint32) {
	C.Rwindow_unregister_shortcut(C.Rid(window), C.RKey(key), C.Ruint(modifiers))
}

// AppSetId: The name of the application, as a reverse domain name ("com.example.notes"): the folder of its
// remembered state. May be called before Rinit. Without it, RInitDesc::app_name is used, else "raven".
// Characters other than letters, digits, '.', '-' and '_' become '_'.
func AppSetId(id string) {
	id_ := C.CString(id)
	defer C.free(unsafe.Pointer(id_))
	C.Rapp_set_id(id_)
}

// AppGetId: Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven".
func AppGetId() string {
	return C.GoString(C.Rapp_get_id())
}

// WindowSetRemember: Remembers the window under `key` (several windows take different keys): what was saved
// under that key is put back now, the size and place at once and the state of the widgets at the next layout,
// then the window is saved as it changes. NULL stops remembering it (what was saved stays). To see no jump
// from the default size, create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show (XML does that
// for Remember="key").
func WindowSetRemember(window ID, key string) {
	key_ := C.CString(key)
	defer C.free(unsafe.Pointer(key_))
	C.Rwindow_set_remember(C.Rid(window), key_)
}

// WindowGetRemember: Returns: The key given to Rwindow_set_remember, or NULL.
func WindowGetRemember(window ID) string {
	return C.GoString(C.Rwindow_get_remember(C.Rid(window)))
}

// WindowSaveState: Saves the window and its widgets now and writes the file. Returns: R_FALSE when the window
// is not remembered or the file cannot be written.
func WindowSaveState(window ID) int {
	return int(C.Rwindow_save_state(C.Rid(window)))
}

// WindowRestoreState: Puts back what was saved for the window now (its widgets included): after the
// application has built content that was not there at Rwindow_set_remember. Returns: R_FALSE when nothing was
// saved for it.
func WindowRestoreState(window ID) int {
	return int(C.Rwindow_restore_state(C.Rid(window)))
}

// WidgetSetRemember: Whether a widget, and what it contains, is remembered with its window. Default:
// R_REMEMBER_DEFAULT.
func WidgetSetRemember(widget ID, mode RRemember) {
	C.Rwidget_set_remember(C.Rid(widget), C.RRemember(mode))
}

func WidgetGetRemember(widget ID) RRemember {
	return RRemember(C.Rwidget_get_remember(C.Rid(widget)))
}

// StateSetString: Keeps a value of the application in the same file (the last file opened, a choice of the
// user): it is there at the next launch. NULL removes it. Written with the rest (Rstate_save to write now).
func StateSetString(key string, value string) {
	key_ := C.CString(key)
	defer C.free(unsafe.Pointer(key_))
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	C.Rstate_set_string(key_, value_)
}

// StateGetString: Returns: The value kept under `key`, or `fallback`. Valid until that value changes.
func StateGetString(key string, fallback string) string {
	key_ := C.CString(key)
	defer C.free(unsafe.Pointer(key_))
	fallback_ := C.CString(fallback)
	defer C.free(unsafe.Pointer(fallback_))
	return C.GoString(C.Rstate_get_string(key_, fallback_))
}

// StateClear: Forgets everything remembered (windows, widgets and values); the file is emptied at the next
// save. A window still remembered is saved again when it changes or closes: Rwindow_set_remember(window,
// NULL) first for a next launch that starts from the defaults.
func StateClear() {
	C.Rstate_clear()
}

// StateSave: Writes what changed now. Returns: R_FALSE when the file cannot be written.
func StateSave() int {
	return int(C.Rstate_save())
}

// StateSetPath: The file of the remembered state. NULL (the default): state.ini in a folder named after
// Rapp_get_id in RAVEN_STATE_DIR when that variable is set, else in Windows %APPDATA% macOS
// ~/Library/Application Support (iOS: in the sandbox of the application) Linux $XDG_STATE_HOME, else
// ~/.local/state Android the internal storage of the application browsers /persistent when the application
// mounted it (Rweb_mount_persistent): kept in IndexedDB A run driven by the environment (RAVEN_HEADLESS,
// RAVEN_SCRIPT...) has no file unless RAVEN_STATE_DIR is set or a path given here: it remembers in memory
// only, and Rstate_get_path gives "".
func StateSetPath(path string) {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	C.Rstate_set_path(path_)
}

// StateGetPath: Returns: The file of the remembered state (it may not exist yet).
func StateGetPath() string {
	return C.GoString(C.Rstate_get_path())
}

// StateSetSaveDelay: Seconds a change has to settle before it is written. Default: 1.
func StateSetSaveDelay(seconds float64) {
	C.Rstate_set_save_delay(C.double(seconds))
}

// WidgetSetTouchMode: What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as
// its parent says).
func WidgetSetTouchMode(widget ID, mode RTouchMode) {
	C.Rwidget_set_touch_mode(C.Rid(widget), C.RTouchMode(mode))
}

func WidgetGetTouchMode(widget ID) RTouchMode {
	return RTouchMode(C.Rwidget_get_touch_mode(C.Rid(widget)))
}

// WidgetSetTouchGestures: R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget
// (default R_TRUE).
func WidgetSetTouchGestures(widget ID, enabled int) {
	C.Rwidget_set_touch_gestures(C.Rid(widget), C.int(enabled))
}

func WidgetGetTouchGestures(widget ID) int {
	return int(C.Rwidget_get_touch_gestures(C.Rid(widget)))
}

// WidgetSetPenMouse: R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen
// callback sees it (default R_TRUE).
func WidgetSetPenMouse(widget ID, enabled int) {
	C.Rwidget_set_pen_mouse(C.Rid(widget), C.int(enabled))
}

func WidgetGetPenMouse(widget ID) int {
	return int(C.Rwidget_get_pen_mouse(C.Rid(widget)))
}

// WindowGetTouchCount: Fingers on the window now.
func WindowGetTouchCount(window ID) int {
	return int(C.Rwindow_get_touch_count(C.Rid(window)))
}

// WindowIsPenInRange: R_TRUE while a pen is near the screen over the window.
func WindowIsPenInRange(window ID) int {
	return int(C.Rwindow_is_pen_in_range(C.Rid(window)))
}

// WindowIsTouchActive: R_TRUE when the pointer last used in the window was a finger (the interface may then
// be made larger).
func WindowIsTouchActive(window ID) int {
	return int(C.Rwindow_is_touch_active(C.Rid(window)))
}

// WindowInjectTouch: A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`.
func WindowInjectTouch(window ID, id int, phase RTouchPhase, x float32, y float32) {
	C.Rwindow_inject_touch(C.Rid(window), C.int(id), C.RTouchPhase(phase), C.float(x), C.float(y))
}

// WindowInjectPen: A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton.
func WindowInjectPen(window ID, phase RPenPhase, x float32, y float32, pressure float32, tilt_x float32, tilt_y float32, buttons uint32, eraser int) {
	C.Rwindow_inject_pen(C.Rid(window), C.RPenPhase(phase), C.float(x), C.float(y), C.float(pressure), C.float(tilt_x), C.float(tilt_y), C.Ruint(buttons), C.int(eraser))
}

// WindowInjectTrackpadGesture: A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
// R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta` and `rotation_delta`
// (degrees, clockwise) what changed since the previous event, `pan_x`, `pan_y` how far the fingers moved
// since then.
func WindowInjectTrackpadGesture(window ID, kind RGestureKind, phase RGesturePhase, x float32, y float32, scale_delta float32, rotation_delta float32, pan_x float32, pan_y float32, fingers int) {
	C.Rwindow_inject_trackpad_gesture(C.Rid(window), C.RGestureKind(kind), C.RGesturePhase(phase), C.float(x), C.float(y), C.float(scale_delta), C.float(rotation_delta), C.float(pan_x), C.float(pan_y), C.int(fingers))
}

// WindowInjectTrackpadScroll: Two fingers scrolling on a trackpad: (dx, dy) is how far they moved (logical
// units), the content following them. Sent as a precise wheel (REvent::wheel_precise) at the pointer.
func WindowInjectTrackpadScroll(window ID, dx float32, dy float32) {
	C.Rwindow_inject_trackpad_scroll(C.Rid(window), C.float(dx), C.float(dy))
}

// WindowInjectTrackpadScrollEnd: The fingers that scrolled left the trackpad, on a system that leaves the
// inertia to the application (Wayland): flicked content keeps going (Touch.Inertia).
func WindowInjectTrackpadScrollEnd(window ID) {
	C.Rwindow_inject_trackpad_scroll_end(C.Rid(window))
}

// WindowAdvanceTouch: Advances the inertia of flicked content by `seconds` at once, and fires a long press
// that is due, without waiting (tests).
func WindowAdvanceTouch(window ID, seconds float64) {
	C.Rwindow_advance_touch(C.Rid(window), C.double(seconds))
}

// LookSet: Changes the look of the application. The theme file in use, if it names no look of its own, is
// laid again over the new one; colors and metrics changed with Rtheme_set_... are lost; what was given to
// widgets (Rwidget_set_color...) is kept. Rlook_set(R_LOOK_NATIVE_LIGHT); the look of the platform, light
// Theme files that name no look (no Look attribute) follow it too, so a part of a window given one
// (Theme="paper.xml") changes with it.
func LookSet(look RLook) {
	C.Rlook_set(C.RLook(look))
}

// LookGet: The look given to Rlook_set (R_LOOK_RAVEN_DARK at start).
func LookGet() RLook {
	return RLook(C.Rlook_get())
}

// ThemeApply: @deprecated Rlook_set: a built-in theme is a look of Raven.
func ThemeApply(theme RTheme) {
	C.Rtheme_apply(C.RTheme(theme))
}

func ThemeSetColor(role RColorRole, r float32, g float32, b float32, a float32) {
	C.Rtheme_set_color(C.RColorRole(role), C.float(r), C.float(g), C.float(b), C.float(a))
}

func ThemeGetColor(role RColorRole) (r float32, g float32, b float32, a float32) {
	var r_ C.float
	var g_ C.float
	var b_ C.float
	var a_ C.float
	C.Rtheme_get_color(C.RColorRole(role), &r_, &g_, &b_, &a_)
	r = float32(r_)
	g = float32(g_)
	b = float32(b_)
	a = float32(a_)
	return
}

// ThemeSetMetric: Changes a size of the theme in use. It lasts until the look or the theme is chosen again
// (Rlook_set, Rtheme_use), but not through a switch between light and dark made by Rtheme_follow_system.
func ThemeSetMetric(metric RMetric, value float32) {
	C.Rtheme_set_metric(C.RMetric(metric), C.float(value))
}

func ThemeGetMetric(metric RMetric) float32 {
	return float32(C.Rtheme_get_metric(C.RMetric(metric)))
}

// ThemeSetMaterial: Material of every widget that was not given one with Rwidget_set_material. Rtheme_apply
// sets it: solid for the flat themes, frosted glass for the glass themes.
func ThemeSetMaterial(material RMaterial) {
	C.Rtheme_set_material(C.RMaterial(material))
}

func ThemeGetMaterial() RMaterial {
	return RMaterial(C.Rtheme_get_material())
}

// ThemeSetFont: Font used by widgets that have no font of their own.
func ThemeSetFont(font ID) {
	C.Rtheme_set_font(C.Rid(font))
}

func ThemeGetFont() ID {
	return ID(C.Rtheme_get_font())
}

// ThemeSetAccent: Sets the accent color and everything that follows from it: its hovered and pressed shades,
// the focus outline, the selection, the links.
func ThemeSetAccent(r float32, g float32, b float32) {
	C.Rtheme_set_accent(C.float(r), C.float(g), C.float(b))
}

// ThemeSetDark: Tells whether the theme is a dark one. It decides the tint of the glass, the colors of the
// code and which wallpaper the glass themes use. Rtheme_apply and the theme files set it.
func ThemeSetDark(dark int) {
	C.Rtheme_set_dark(C.int(dark))
}

// ThemeGetSystemDark: R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform
// does not tell (desktop today).
func ThemeGetSystemDark() int {
	return int(C.Rtheme_get_system_dark())
}

// ThemeFollowSystem: Follows the dark or light mode of the system with the Raven look (R_LOOK_RAVEN_DARK /
// R_LOOK_RAVEN_LIGHT), now and when it changes. Off by default. Does nothing where the platform does not tell
// (desktop today). A switch is Rlook_set, except that the sizes given with Rtheme_set_metric stay. Colors and
// styles set with Rtheme_set_... are those of one mode and are lost; to keep colors, sizes and styles of the
// application through the switch, put them in a theme that names no look (Rtheme_load_from_memory, then
// Rtheme_use): it is laid over the new look.
func ThemeFollowSystem(enabled int) {
	C.Rtheme_follow_system(C.int(enabled))
}

func ThemeIsDark() int {
	return int(C.Rtheme_is_dark())
}

// ThemeSetWallpaper: Image drawn behind the content of the windows that have no background of their own, or
// R_INVALID_ID for none (the window color).
func ThemeSetWallpaper(texture ID) {
	C.Rtheme_set_wallpaper(C.Rid(texture))
}

func ThemeGetWallpaper() ID {
	return ID(C.Rtheme_get_wallpaper())
}

// ThemeSetStyleColor: Gives a color to the widgets of a type and / or of a class, instead of the color of the
// theme. widget Tag of a type of widget ("Button"), or NULL for every type. style_class A class
// (Rwidget_set_class, Class="..."), or NULL for the widgets of the type whatever their classes. When several
// styles give the same value to a widget, the one with a type and a class wins over the one with a class,
// which wins over the one with a type; between equals, the last one set wins.
func ThemeSetStyleColor(widget string, style_class string, role RColorRole, r float32, g float32, b float32, a float32) {
	widget_ := C.CString(widget)
	defer C.free(unsafe.Pointer(widget_))
	style_class_ := C.CString(style_class)
	defer C.free(unsafe.Pointer(style_class_))
	C.Rtheme_set_style_color(widget_, style_class_, C.RColorRole(role), C.float(r), C.float(g), C.float(b), C.float(a))
}

func ThemeSetStyleMetric(widget string, style_class string, metric RMetric, value float32) {
	widget_ := C.CString(widget)
	defer C.free(unsafe.Pointer(widget_))
	style_class_ := C.CString(style_class)
	defer C.free(unsafe.Pointer(style_class_))
	C.Rtheme_set_style_metric(widget_, style_class_, C.RMetric(metric), C.float(value))
}

// ThemeSetStyleMaterial: R_MATERIAL_DEFAULT removes the material of the style.
func ThemeSetStyleMaterial(widget string, style_class string, material RMaterial) {
	widget_ := C.CString(widget)
	defer C.free(unsafe.Pointer(widget_))
	style_class_ := C.CString(style_class)
	defer C.free(unsafe.Pointer(style_class_))
	C.Rtheme_set_style_material(widget_, style_class_, C.RMaterial(material))
}

// ThemeClearStyles: Removes every style of the theme. Rtheme_apply and Rtheme_use do it too.
func ThemeClearStyles() {
	C.Rtheme_clear_styles()
}

// ThemeLoad: Reads a theme file and keeps the theme under its name (the Name attribute, else the name of the
// file). It does not change the theme in use unless a theme of that name is the one in use. The file is
// watched like the interface files (Rxml_set_live_reload): saving it updates every widget that uses the
// theme. Returns: The name of the theme, valid until Rshutdown, or NULL after reporting an error.
func ThemeLoad(path string) string {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return C.GoString(C.Rtheme_load(path_))
}

// ThemeLoadFromMemory: Same, from a text. `size` may be 0 for a null-terminated text.
func ThemeLoadFromMemory(xml string) string {
	xml_ := C.CString(xml)
	defer C.free(unsafe.Pointer(xml_))
	return C.GoString(C.Rtheme_load_from_memory(xml_, C.size_t(len(xml))))
}

// ThemeUse: Makes a named theme the theme of the application: a theme given by Rtheme_load (laid over the
// look in use when it names no look), or the name of a look ("WindowsLight", "RavenDark"; the old "Dark",
// "Light", "GlassDark"... too), which is then Rlook_set. Values changed with Rtheme_set_... are lost.
// Returns: R_FALSE, after reporting an error, when no theme has that name.
func ThemeUse(name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rtheme_use(name_))
}

// ThemeGetName: Name of the theme in use ("Dark" at start).
func ThemeGetName() string {
	return C.GoString(C.Rtheme_get_name())
}

// ThemeGetCount: Number of named themes, the four built-in ones included.
func ThemeGetCount() int {
	return int(C.Rtheme_get_count())
}

// ThemeGetNameAt: Name of the index-th one, or NULL.
func ThemeGetNameAt(index int) string {
	return C.GoString(C.Rtheme_get_name_at(C.int(index)))
}

// ThemeSave: Writes the theme in use, with every change made since it was applied, as a theme file. name Name
// given to the theme in the file; NULL keeps the current one.
func ThemeSave(path string, name string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rtheme_save(path_, name_))
}

// FontCreate: Creates a font from the content of a .ttf / .otf file. The buffer is copied. Glyphs are
// rasterized on demand, at the exact pixel size needed by each window scale, into a shared atlas. Returns:
// R_INVALID_ID on failure.
func FontCreate(data []byte) ID {
	var data_ *C.char
	if len(data) > 0 {
		data_ = (*C.char)(unsafe.Pointer(&data[0]))
	}
	return ID(C.Rfont_create(data_, C.size_t(len(data))))
}

func FontCreateFromFile(path string) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rfont_create_from_file(path_))
}

func FontDestroy(font ID) {
	C.Rfont_destroy(C.Rid(font))
}

func FontIsValid(font ID) int {
	return int(C.Rfont_is_valid(C.Rid(font)))
}

// FontGetDefault: Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A).
func FontGetDefault() ID {
	return ID(C.Rfont_get_default())
}

// FontGetMonospace: Returns: The fixed-width font embedded in the library (Roboto Mono, same characters),
// used by default by the text editors. In XML: Font="monospace".
func FontGetMonospace() ID {
	return ID(C.Rfont_get_monospace())
}

// FontSetFallback: Font used for the characters missing from `font` (symbols, icons, other scripts).
// Fallbacks can be chained.
func FontSetFallback(font ID, fallback ID) {
	C.Rfont_set_fallback(C.Rid(font), C.Rid(fallback))
}

// FontSetVariant: Gives a font the font to use for one of its styles: the bold file of the same family, its
// italic file. Formatted text (Markdown labels, the Markdown of the text editor) uses them. A font that was
// given none still has the three styles: Raven draws its glyphs thicker for bold and slanted for italic,
// keeping their advances, so that text does not move when its style changes. variant R_INVALID_ID goes back
// to the style Raven derives.
func FontSetVariant(font ID, style RFontStyle, variant ID) {
	C.Rfont_set_variant(C.Rid(font), C.RFontStyle(style), C.Rid(variant))
}

// FontGetVariant: Returns: The font drawn for a style of `font`: the one given with Rfont_set_variant, else
// the one Raven derives from it (made on first use; it lives as long as `font` and cannot be deleted by
// itself). Usable wherever a font is: Rlabel_set_font, Rdraw_text...
func FontGetVariant(font ID, style RFontStyle) ID {
	return ID(C.Rfont_get_variant(C.Rid(font), C.RFontStyle(style)))
}

// FontMeasureText: Measures a UTF-8 string, in logical units, at scale 1. font R_INVALID_ID uses the theme
// font. size Font size; 0 uses R_METRIC_FONT_SIZE.
func FontMeasureText(font ID, size float32, text string) (width float32, height float32) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	var width_ C.float
	var height_ C.float
	C.Rfont_measure_text(C.Rid(font), C.float(size), text_, &width_, &height_)
	width = float32(width_)
	height = float32(height_)
	return
}

// TextureCreate: Creates a texture from the content of an image file (PNG, JPEG, BMP, TGA, GIF, PSD, SVG).
// Decoding happens on the calling thread. An animated GIF or APNG keeps its frames: an Image showing it plays
// them. Returns: R_INVALID_ID on failure.
func TextureCreate(data []byte) ID {
	var data_ *C.char
	if len(data) > 0 {
		data_ = (*C.char)(unsafe.Pointer(&data[0]))
	}
	return ID(C.Rtexture_create(data_, C.size_t(len(data))))
}

// TextureCreateAsync: Same as Rtexture_create, decoded on a worker thread. The handle is usable at once;
// widgets showing it draw nothing until it is ready. The buffer is copied.
func TextureCreateAsync(data []byte) ID {
	var data_ *C.char
	if len(data) > 0 {
		data_ = (*C.char)(unsafe.Pointer(&data[0]))
	}
	return ID(C.Rtexture_create_async(data_, C.size_t(len(data))))
}

// TextureCreateFromSvg: Draws an SVG image (an icon) into a texture, at `scale` pixels per unit of the SVG.
// The widgets show it at the size the SVG gives, whatever the scale (Rtexture_get_density). 0 or less: at the
// size it is shown. It is first drawn at a scale of 2; once painted, it is drawn again (on a worker thread)
// with as many pixels as the screen shows it with: the scale of the monitor of the window, an Image that
// stretches it, a zoom. It follows when the window moves to a screen of another density or the image grows,
// and comes down when it is shown much smaller (sides of at most 4096 pixels). Its width and height in pixels
// (Rtexture_get_size) change then; its size in logical units does not. Rtexture_create,
// Rtexture_create_from_file and the asynchronous ones read SVG files this way. Paths, fills, strokes and
// gradients are drawn; text, filters and masks are not. currentColor: an SVG painted only in currentColor
// (fill="currentColor", stroke="currentColor") is drawn in white, keeping its shape and its opacity, and the
// widgets that show it (Image, the icons of menu items, tabs, tree items, dock panels, tiles, nodes) tint it
// with the color of their text at draw time: it follows the theme, hover, pressed and disabled without being
// drawn again. Rdraw_image draws it in its tint color. In an SVG that also uses other colors, currentColor is
// black. See Rtexture_uses_current_color.
func TextureCreateFromSvg(svg string, svg_size int, scale float32) ID {
	svg_ := C.CString(svg)
	defer C.free(unsafe.Pointer(svg_))
	return ID(C.Rtexture_create_from_svg(svg_, C.size_t(svg_size), C.float(scale)))
}

// TextureUsesCurrentColor: R_TRUE when the texture is an SVG painted only in currentColor: white where it is
// painted, tinted with the color of the text by the widgets that show it (see Rtexture_create_from_svg).
func TextureUsesCurrentColor(texture ID) int {
	return int(C.Rtexture_uses_current_color(C.Rid(texture)))
}

// TextureGetDensity: Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise.
func TextureGetDensity(texture ID) float32 {
	return float32(C.Rtexture_get_density(C.Rid(texture)))
}

func TextureCreateFromFile(path string) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rtexture_create_from_file(path_))
}

// TextureCreateFromFileAsync: Reads and decodes the file on a worker thread.
func TextureCreateFromFileAsync(path string) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rtexture_create_from_file_async(path_))
}

// TextureCreateFromUrlAsync: Downloads an http:// or https:// image and decodes it on a worker thread, as an
// Image whose Source is a URL does. The handle is usable at once: widgets showing it draw nothing until it is
// ready (Rtexture_is_ready; a texture that could not be downloaded is ready with a size of 0, and the failure
// is reported as a warning). Desktops download with WinHTTP or `curl`; iOS and Android through their
// platform. Android needs the INTERNET permission in the manifest; iOS refuses http:// unless Info.plist
// allows it (App Transport Security). Up to 32 MiB.
func TextureCreateFromUrlAsync(url string) ID {
	url_ := C.CString(url)
	defer C.free(unsafe.Pointer(url_))
	return ID(C.Rtexture_create_from_url_async(url_))
}

// ImageDecodeInfo: Reads what an image file in memory holds without keeping its pixels: its size, its frames
// (1 for a still image, more for an animated GIF or APNG) and how many times it plays (0: forever).
// Thread-safe. Each pointer may be NULL. Returns: R_FALSE when the data is not an image Raven can read.
func ImageDecodeInfo(data []byte) (result int, width int, height int, frame_count int, loop_count int) {
	var data_ unsafe.Pointer
	if len(data) > 0 {
		data_ = unsafe.Pointer(&data[0])
	}
	var width_ C.int
	var height_ C.int
	var frame_count_ C.int
	var loop_count_ C.int
	result = int(C.Rimage_decode_info(data_, C.size_t(len(data)), &width_, &height_, &frame_count_, &loop_count_))
	width = int(width_)
	height = int(height_)
	frame_count = int(frame_count_)
	loop_count = int(loop_count_)
	return
}

// TextureIsReady: Returns: R_TRUE once an asynchronous texture is decoded (or failed).
func TextureIsReady(texture ID) int {
	return int(C.Rtexture_is_ready(C.Rid(texture)))
}

// TextureWait: Blocks until an asynchronous texture is ready.
func TextureWait(texture ID) {
	C.Rtexture_wait(C.Rid(texture))
}

func TextureDestroy(texture ID) {
	C.Rtexture_destroy(C.Rid(texture))
}

func TextureIsValid(texture ID) int {
	return int(C.Rtexture_is_valid(C.Rid(texture)))
}

func TextureGetSize(texture ID) (width int, height int) {
	var width_ C.int
	var height_ C.int
	C.Rtexture_get_size(C.Rid(texture), &width_, &height_)
	width = int(width_)
	height = int(height_)
	return
}

// TextureSetFilter: How the texture is smoothed when it is scaled. The textures made from image files start
// with R_FILTER_MIPMAP, the others with R_FILTER_LINEAR.
func TextureSetFilter(texture ID, filter RFilterType) {
	C.Rtexture_set_filter(C.Rid(texture), C.RFilterType(filter))
}

// IconGet: An icon shipped with Raven, by its name: "search", "settings", "close"... (Ricon_get_name lists
// them; "raven:search" works too, as in XML: Source="raven:search"). The icons are the ones of Lucide (ISC
// License), 24 x 24 logical units, drawn with lines in currentColor: the widgets that show them tint them
// with the color of their text, so they follow the theme and the states (Rtexture_create_from_svg). Drawn at
// the density they are shown with, sharp on every screen. Returns: A texture owned by Raven, made on first
// use and then shared (do not destroy it; if it was, the next call makes it again); R_INVALID_ID, with an
// error, when there is no icon of that name.
func IconGet(name string) ID {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return ID(C.Ricon_get(name_))
}

// IconGetCount: Returns: The number of icons shipped with Raven.
func IconGetCount() int {
	return int(C.Ricon_get_count())
}

// IconGetName: Returns: The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out
// of range.
func IconGetName(index int) string {
	return C.GoString(C.Ricon_get_name(C.int(index)))
}

// WidgetCreate: Creates a widget. It is not shown until it is added to a parent that belongs to a window
// (Rwidget_add_child, Rwindow_set_content).
func WidgetCreate(type_ RWidgetType) ID {
	return ID(C.Rwidget_create(C.RWidgetType(type_)))
}

// WidgetDestroy: Deletes a widget and all its descendants.
func WidgetDestroy(widget ID) {
	C.Rwidget_destroy(C.Rid(widget))
}

func WidgetIsValid(widget ID) int {
	return int(C.Rwidget_is_valid(C.Rid(widget)))
}

func WidgetGetType(widget ID) RWidgetType {
	return RWidgetType(C.Rwidget_get_type(C.Rid(widget)))
}

// WidgetAddChild: Appends a child to a panel. The parent takes ownership. A widget that already has a parent
// is moved. Returns: `child`, so calls can be nested: Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
// R_INVALID_ID when the child replaced in a single-child container had a destroy callback that destroyed the
// container or `child`; `child`, when it is still there, is then not added.
func WidgetAddChild(parent ID, child ID) ID {
	return ID(C.Rwidget_add_child(C.Rid(parent), C.Rid(child)))
}

func WidgetInsertChild(parent ID, child ID, index int) ID {
	return ID(C.Rwidget_insert_child(C.Rid(parent), C.Rid(child), C.int(index)))
}

// WidgetRemoveChild: Detaches a child without deleting it. The caller owns it again.
func WidgetRemoveChild(parent ID, child ID) {
	C.Rwidget_remove_child(C.Rid(parent), C.Rid(child))
}

// WidgetClearChildren: Deletes every child of a panel.
func WidgetClearChildren(parent ID) {
	C.Rwidget_clear_children(C.Rid(parent))
}

func WidgetGetParent(widget ID) ID {
	return ID(C.Rwidget_get_parent(C.Rid(widget)))
}

func WidgetGetChildCount(widget ID) int {
	return int(C.Rwidget_get_child_count(C.Rid(widget)))
}

func WidgetGetChild(widget ID, index int) ID {
	return ID(C.Rwidget_get_child(C.Rid(widget), C.int(index)))
}

// WidgetGetWindow: Returns: The window showing the widget, or R_INVALID_ID.
func WidgetGetWindow(widget ID) ID {
	return ID(C.Rwidget_get_window(C.Rid(widget)))
}

func WidgetSetName(widget ID, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rwidget_set_name(C.Rid(widget), name_)
}

func WidgetGetName(widget ID) string {
	return C.GoString(C.Rwidget_get_name(C.Rid(widget)))
}

// WidgetFind: Finds a widget by name. scope A window or a widget; the search covers its whole subtree.
// Returns: R_INVALID_ID when no widget has that name.
func WidgetFind(scope ID, name string) ID {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return ID(C.Rwidget_find(C.Rid(scope), name_))
}

// SlotSetPadding: Space kept around the child, inside its slot. All panels.
func SlotSetPadding(child ID, left float32, top float32, right float32, bottom float32) {
	C.Rslot_set_padding(C.Rid(child), C.float(left), C.float(top), C.float(right), C.float(bottom))
}

// SlotSetHalign: Alignment of the child inside its slot. Default: fill. All panels.
func SlotSetHalign(child ID, align RHAlign) {
	C.Rslot_set_halign(C.Rid(child), C.RHAlign(align))
}

func SlotSetValign(child ID, align RVAlign) {
	C.Rslot_set_valign(C.Rid(child), C.RVAlign(align))
}

// SlotSetAuto: The slot takes the desired size of the child along the panel direction (Slate AutoWidth /
// AutoHeight). This is the default. VBox, HBox.
func SlotSetAuto(child ID) {
	C.Rslot_set_auto(C.Rid(child))
}

// SlotSetFill: The slot shares the space left by the auto slots, in proportion to `coefficient` (Slate
// FillWidth / FillHeight). VBox, HBox. In a Splitter, the coefficient is the relative size of the pane.
func SlotSetFill(child ID, coefficient float32) {
	C.Rslot_set_fill(C.Rid(child), C.float(coefficient))
}

// SlotSetMaxSize: Upper bound of the slot along the panel direction. 0 = none. VBox, HBox.
func SlotSetMaxSize(child ID, max_size float32) {
	C.Rslot_set_max_size(C.Rid(child), C.float(max_size))
}

// SlotSetGrid: Cell of the child. Grid, UniformGrid.
func SlotSetGrid(child ID, column int, row int) {
	C.Rslot_set_grid(C.Rid(child), C.int(column), C.int(row))
}

func SlotSetGridSpan(child ID, column_span int, row_span int) {
	C.Rslot_set_grid_span(C.Rid(child), C.int(column_span), C.int(row_span))
}

// SlotSetAnchors: Canvas placement. Anchors are fractions of the canvas size (0..1). - anchors equal on an
// axis: the child is at anchor + position, with the slot size (or its desired size when the slot size is <=
// 0); - anchors different on an axis: the child stretches between them, position and size are then the near
// and far margins. Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
func SlotSetAnchors(child ID, min_x float32, min_y float32, max_x float32, max_y float32) {
	C.Rslot_set_anchors(C.Rid(child), C.float(min_x), C.float(min_y), C.float(max_x), C.float(max_y))
}

func SlotSetPosition(child ID, x float32, y float32) {
	C.Rslot_set_position(C.Rid(child), C.float(x), C.float(y))
}

func SlotSetSize(child ID, width float32, height float32) {
	C.Rslot_set_size(C.Rid(child), C.float(width), C.float(height))
}

func SlotSetAlignment(child ID, x float32, y float32) {
	C.Rslot_set_alignment(C.Rid(child), C.float(x), C.float(y))
}

// SlotSetTitle: Title of the tab showing the child. TabView.
func SlotSetTitle(child ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rslot_set_title(C.Rid(child), title_)
}

func WidgetSetVisibility(widget ID, visibility RVisibility) {
	C.Rwidget_set_visibility(C.Rid(widget), C.RVisibility(visibility))
}

func WidgetGetVisibility(widget ID) RVisibility {
	return RVisibility(C.Rwidget_get_visibility(C.Rid(widget)))
}

// WidgetSetEnabled: A disabled widget ignores input and is drawn dimmed, with its descendants.
func WidgetSetEnabled(widget ID, enabled int) {
	C.Rwidget_set_enabled(C.Rid(widget), C.int(enabled))
}

func WidgetIsEnabled(widget ID) int {
	return int(C.Rwidget_is_enabled(C.Rid(widget)))
}

// WidgetSetHitTestable: R_FALSE lets mouse events pass through the widget (not its children).
func WidgetSetHitTestable(widget ID, hit_testable int) {
	C.Rwidget_set_hit_testable(C.Rid(widget), C.int(hit_testable))
}

// WidgetSetOpacity: Opacity multiplier applied to the widget and its descendants (0..1).
func WidgetSetOpacity(widget ID, opacity float32) {
	C.Rwidget_set_opacity(C.Rid(widget), C.float(opacity))
}

// WidgetSetTransition: Gives the widget a transition that plays each time it appears: when its window is
// first drawn, when it is added to a window that is shown, and when it becomes visible again
// (Rwidget_set_visibility, a tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
// delay_seconds Time before it starts. Give growing delays to the items of a group to make them arrive one
// after the other.
func WidgetSetTransition(widget ID, transition RTransition, delay_seconds float32) {
	C.Rwidget_set_transition(C.Rid(widget), C.RTransition(transition), C.float(delay_seconds))
}

// WidgetPlayTransition: Plays a transition once, now, whatever the widget was given with
// Rwidget_set_transition.
func WidgetPlayTransition(widget ID, transition RTransition, delay_seconds float32) {
	C.Rwidget_play_transition(C.Rid(widget), C.RTransition(transition), C.float(delay_seconds))
}

// WidgetSetClipping: R_TRUE clips the descendants to the bounds of the widget.
func WidgetSetClipping(widget ID, clip int) {
	C.Rwidget_set_clipping(C.Rid(widget), C.int(clip))
}

// WidgetSetTooltip: Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
// lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
func WidgetSetTooltip(widget ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rwidget_set_tooltip(C.Rid(widget), text_)
}

// WidgetGetTooltip: Returns: The tooltip text of the widget, "" when it has none.
func WidgetGetTooltip(widget ID) string {
	return C.GoString(C.Rwidget_get_tooltip(C.Rid(widget)))
}

func WidgetSetCursor(widget ID, cursor RCursor) {
	C.Rwidget_set_cursor(C.Rid(widget), C.RCursor(cursor))
}

// WidgetSetSize: Size constraints, in logical units. They apply to the desired size the widget reports to its
// parent. A negative value removes the constraint on that axis.
func WidgetSetSize(widget ID, width float32, height float32) {
	C.Rwidget_set_size(C.Rid(widget), C.float(width), C.float(height))
}

func WidgetSetMinSize(widget ID, width float32, height float32) {
	C.Rwidget_set_min_size(C.Rid(widget), C.float(width), C.float(height))
}

func WidgetSetMaxSize(widget ID, width float32, height float32) {
	C.Rwidget_set_max_size(C.Rid(widget), C.float(width), C.float(height))
}

// WidgetGetRect: Bounds of the widget in its window, in logical units, after the last layout.
func WidgetGetRect(widget ID) (x float32, y float32, width float32, height float32) {
	var x_ C.float
	var y_ C.float
	var width_ C.float
	var height_ C.float
	C.Rwidget_get_rect(C.Rid(widget), &x_, &y_, &width_, &height_)
	x = float32(x_)
	y = float32(y_)
	width = float32(width_)
	height = float32(height_)
	return
}

func WidgetGetDesiredSize(widget ID) (width float32, height float32) {
	var width_ C.float
	var height_ C.float
	C.Rwidget_get_desired_size(C.Rid(widget), &width_, &height_)
	width = float32(width_)
	height = float32(height_)
	return
}

func WidgetIsHovered(widget ID) int {
	return int(C.Rwidget_is_hovered(C.Rid(widget)))
}

func WidgetSetFocusable(widget ID, focusable int) {
	C.Rwidget_set_focusable(C.Rid(widget), C.int(focusable))
}

// WidgetFocus: Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view).
func WidgetFocus(widget ID) {
	C.Rwidget_focus(C.Rid(widget))
}

func WidgetIsFocused(widget ID) int {
	return int(C.Rwidget_is_focused(C.Rid(widget)))
}

// WidgetSetAction: Name of the action fired by the main event of the widget: button click, value change, text
// commit, item activation (see Raction_bind).
func WidgetSetAction(widget ID, action string) {
	action_ := C.CString(action)
	defer C.free(unsafe.Pointer(action_))
	C.Rwidget_set_action(C.Rid(widget), action_)
}

func WidgetGetAction(widget ID) string {
	return C.GoString(C.Rwidget_get_action(C.Rid(widget)))
}

// WidgetSetWindowDrag: In a window created with R_WINDOW_CUSTOM_HEADER: dragging the widget moves the window
// and a double click maximizes it, as a title bar does. The buttons, fields and other controls inside it keep
// working. In XML: WindowDrag="true".
func WidgetSetWindowDrag(widget ID, enabled int) {
	C.Rwidget_set_window_drag(C.Rid(widget), C.int(enabled))
}

// WidgetHitTest: Deepest widget of a subtree under a point of its window, or R_INVALID_ID.
func WidgetHitTest(root ID, x float32, y float32) ID {
	return ID(C.Rwidget_hit_test(C.Rid(root), C.float(x), C.float(y)))
}

// WidgetPick: Deepest visible widget of a subtree under a point of its window, whether it reacts to the
// pointer or not: a label, a panel, a disabled button. What a design tool selects with a click.
func WidgetPick(root ID, x float32, y float32) ID {
	return ID(C.Rwidget_pick(C.Rid(root), C.float(x), C.float(y)))
}

// WidgetSetContextMenu: Menu opened by a right click on the widget. The widget does not own it.
func WidgetSetContextMenu(widget ID, menu ID) {
	C.Rwidget_set_context_menu(C.Rid(widget), C.Rid(menu))
}

// WidgetInvalidate: Asks for the widget to be laid out and painted again.
func WidgetInvalidate(widget ID) {
	C.Rwidget_invalidate(C.Rid(widget))
}

// WidgetSetColor: Overrides a theme color for one widget. R_COLOR_TEXT is also inherited by its descendants.
func WidgetSetColor(widget ID, role RColorRole, r float32, g float32, b float32, a float32) {
	C.Rwidget_set_color(C.Rid(widget), C.RColorRole(role), C.float(r), C.float(g), C.float(b), C.float(a))
}

func WidgetClearColor(widget ID, role RColorRole) {
	C.Rwidget_clear_color(C.Rid(widget), C.RColorRole(role))
}

// WidgetGetColor: The color the widget is drawn with for a role: its own, else the one of the styles of its
// theme that apply to it, else the one of its theme. What a custom widget should draw itself with.
func WidgetGetColor(widget ID, role RColorRole) (r float32, g float32, b float32, a float32) {
	var r_ C.float
	var g_ C.float
	var b_ C.float
	var a_ C.float
	C.Rwidget_get_color(C.Rid(widget), C.RColorRole(role), &r_, &g_, &b_, &a_)
	r = float32(r_)
	g = float32(g_)
	b = float32(b_)
	a = float32(a_)
	return
}

// WidgetSetMaterial: Gives one widget a material of its own, whatever the theme: a solid button in a glass
// window, a panel of clear glass in a flat one. A widget that draws no surface (a box, a label) gets one of
// this material behind it: any widget can become a panel of glass. In XML: Material="Glass | FrostedGlass |
// TintedGlass | Solid". material R_MATERIAL_DEFAULT follows the theme again.
func WidgetSetMaterial(widget ID, material RMaterial) {
	C.Rwidget_set_material(C.Rid(widget), C.RMaterial(material))
}

// WidgetGetMaterial: Returns: The material the widget is drawn with: its own, or the one of the theme.
func WidgetGetMaterial(widget ID) RMaterial {
	return RMaterial(C.Rwidget_get_material(C.Rid(widget)))
}

// WidgetSetMetric: Overrides a theme metric for one widget.
func WidgetSetMetric(widget ID, metric RMetric, value float32) {
	C.Rwidget_set_metric(C.Rid(widget), C.RMetric(metric), C.float(value))
}

func WidgetClearMetric(widget ID, metric RMetric) {
	C.Rwidget_clear_metric(C.Rid(widget), C.RMetric(metric))
}

// WidgetGetMetric: Returns: The metric the widget uses: its own, else the one of a style, else the one of its
// theme; grown for larger text (Raccessibility_set_text_scale) and for a finger
// (RTouchSettings::min_touch_size).
func WidgetGetMetric(widget ID, metric RMetric) float32 {
	return float32(C.Rwidget_get_metric(C.Rid(widget), C.RMetric(metric)))
}

// WidgetSetClass: Classes of the widget, separated by spaces ("danger large"): the styles of the theme made
// for these classes apply to it (Rtheme_set_style_color, <Style Class="danger" .../> in a theme file). In
// XML: Class="...". NULL or "" removes them.
func WidgetSetClass(widget ID, classes string) {
	classes_ := C.CString(classes)
	defer C.free(unsafe.Pointer(classes_))
	C.Rwidget_set_class(C.Rid(widget), classes_)
}

// WidgetGetClass: Returns: The classes, "" when it has none. Valid until they change.
func WidgetGetClass(widget ID) string {
	return C.GoString(C.Rwidget_get_class(C.Rid(widget)))
}

func WidgetAddClass(widget ID, style_class string) {
	style_class_ := C.CString(style_class)
	defer C.free(unsafe.Pointer(style_class_))
	C.Rwidget_add_class(C.Rid(widget), style_class_)
}

func WidgetRemoveClass(widget ID, style_class string) {
	style_class_ := C.CString(style_class)
	defer C.free(unsafe.Pointer(style_class_))
	C.Rwidget_remove_class(C.Rid(widget), style_class_)
}

func WidgetHasClass(widget ID, style_class string) int {
	style_class_ := C.CString(style_class)
	defer C.free(unsafe.Pointer(style_class_))
	return int(C.Rwidget_has_class(C.Rid(widget), style_class_))
}

// WidgetSetTheme: Gives the widget and everything inside it a theme of their own, by name ("Dark",
// "GlassLight", or a theme of Rtheme_load): a dark side bar in a light window, a preview of another theme.
// Menus and lists opened from inside follow. In XML: Theme="...". name NULL or "" follows the parent (the
// application theme) again. Returns: R_FALSE, after reporting an error, when no theme has that name.
func WidgetSetTheme(widget ID, name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rwidget_set_theme(C.Rid(widget), name_))
}

// WidgetGetTheme: Returns: Name of the theme the widget is drawn with.
func WidgetGetTheme(widget ID) string {
	return C.GoString(C.Rwidget_get_theme(C.Rid(widget)))
}

// WidgetSetFont: Gives the widget and everything inside it a font, for the texts that have none of their own
// (a label given Rlabel_set_font keeps its own): a tool whose panels wear one font while the interface it
// shows keeps the font of the application. Menus and lists opened from inside follow. font R_INVALID_ID: the
// font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
func WidgetSetFont(widget ID, font ID) {
	C.Rwidget_set_font(C.Rid(widget), C.Rid(font))
}

// WidgetGetFont: Returns: The font given to the widget itself, or R_INVALID_ID.
func WidgetGetFont(widget ID) ID {
	return ID(C.Rwidget_get_font(C.Rid(widget)))
}

// PanelSetSpacing: Gap inserted between neighbouring children.
func PanelSetSpacing(panel ID, spacing float32) {
	C.Rpanel_set_spacing(C.Rid(panel), C.float(spacing))
}

func PanelGetSpacing(panel ID) float32 {
	return float32(C.Rpanel_get_spacing(C.Rid(panel)))
}

// GridSetColumnFill: Lets a column / row grow to take a share of the free space (Slate FillColumn / FillRow).
// 0 sizes it to its content (default).
func GridSetColumnFill(grid ID, column int, coefficient float32) {
	C.Rgrid_set_column_fill(C.Rid(grid), C.int(column), C.float(coefficient))
}

func GridSetRowFill(grid ID, row int, coefficient float32) {
	C.Rgrid_set_row_fill(C.Rid(grid), C.int(row), C.float(coefficient))
}

// UniformGridSetColumns: Places children automatically, left to right then top to bottom, in the given number
// of columns. 0 uses the grid cell of each slot (default).
func UniformGridSetColumns(grid ID, columns int) {
	C.Runiform_grid_set_columns(C.Rid(grid), C.int(columns))
}

func UniformGridSetMinCellSize(grid ID, width float32, height float32) {
	C.Runiform_grid_set_min_cell_size(C.Rid(grid), C.float(width), C.float(height))
}

// BorderSetPadding: Space between the outline and the child.
func BorderSetPadding(border ID, left float32, top float32, right float32, bottom float32) {
	C.Rborder_set_padding(C.Rid(border), C.float(left), C.float(top), C.float(right), C.float(bottom))
}

// BorderSetBackground: Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background.
func BorderSetBackground(border ID, r float32, g float32, b float32, a float32) {
	C.Rborder_set_background(C.Rid(border), C.float(r), C.float(g), C.float(b), C.float(a))
}

// BorderSetOutline: Outline width and color. Width 0 draws no outline (default).
func BorderSetOutline(border ID, width float32, r float32, g float32, b float32, a float32) {
	C.Rborder_set_outline(C.Rid(border), C.float(width), C.float(r), C.float(g), C.float(b), C.float(a))
}

func BorderSetCornerRadius(border ID, top_left float32, top_right float32, bottom_right float32, bottom_left float32) {
	C.Rborder_set_corner_radius(C.Rid(border), C.float(top_left), C.float(top_right), C.float(bottom_right), C.float(bottom_left))
}

// BorderSetShadow: Soft drop shadow behind the border. Blur 0 disables it (default).
func BorderSetShadow(border ID, blur float32, offset_x float32, offset_y float32) {
	C.Rborder_set_shadow(C.Rid(border), C.float(blur), C.float(offset_x), C.float(offset_y))
}

// BorderSetMaterial: What the border is made of. R_MATERIAL_GLASS turns it into a panel of glass tinted by
// its background color (the alpha of the color is the strength of the tint): floating tool bars, side bars,
// cards.
func BorderSetMaterial(border ID, material RMaterial) {
	C.Rborder_set_material(C.Rid(border), C.RMaterial(material))
}

// SizeBoxSetAspectRatio: Keeps the child at a fixed width / height ratio, as large as fits. 0 disables it
// (default). The fixed, minimum and maximum sizes are set with Rwidget_set_size, Rwidget_set_min_size and
// Rwidget_set_max_size.
func SizeBoxSetAspectRatio(size_box ID, ratio float32) {
	C.Rsize_box_set_aspect_ratio(C.Rid(size_box), C.float(ratio))
}

func SpacerSetSize(spacer ID, width float32, height float32) {
	C.Rspacer_set_size(C.Rid(spacer), C.float(width), C.float(height))
}

// ScrollBoxSetOrientation: Direction in which children are stacked and scrolled. Default: R_VERTICAL.
func ScrollBoxSetOrientation(scroll_box ID, orientation ROrientation) {
	C.Rscroll_box_set_orientation(C.Rid(scroll_box), C.ROrientation(orientation))
}

// ScrollBoxSetScrollBoth: R_TRUE also scrolls across the stacking direction when the content is too large.
func ScrollBoxSetScrollBoth(scroll_box ID, enabled int) {
	C.Rscroll_box_set_scroll_both(C.Rid(scroll_box), C.int(enabled))
}

func ScrollBoxSetOffset(scroll_box ID, x float32, y float32) {
	C.Rscroll_box_set_offset(C.Rid(scroll_box), C.float(x), C.float(y))
}

func ScrollBoxGetOffset(scroll_box ID) (x float32, y float32) {
	var x_ C.float
	var y_ C.float
	C.Rscroll_box_get_offset(C.Rid(scroll_box), &x_, &y_)
	x = float32(x_)
	y = float32(y_)
	return
}

func ScrollBoxScrollToEnd(scroll_box ID) {
	C.Rscroll_box_scroll_to_end(C.Rid(scroll_box))
}

// WidgetScrollIntoView: Scrolls every ScrollBox above the widget so that the widget is visible. The library
// does it by itself for the focused widget when the focus comes from Tab or Rwidget_focus, and for a text
// field above the on-screen keyboard (Rwindow_get_keyboard_area).
func WidgetScrollIntoView(widget ID) {
	C.Rwidget_scroll_into_view(C.Rid(widget))
}

// SplitterSetOrientation: R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them.
func SplitterSetOrientation(splitter ID, orientation ROrientation) {
	C.Rsplitter_set_orientation(C.Rid(splitter), C.ROrientation(orientation))
}

func SplitterSetMinPaneSize(splitter ID, size float32) {
	C.Rsplitter_set_min_pane_size(C.Rid(splitter), C.float(size))
}

// BackgroundBlurCreate: Creates a panel that shows what is behind it out of focus, with one child over it. In
// XML: <BackgroundBlur Style="Frosted" Radius="24" CornerRadius="18" Padding="16"> <Label>Over a blurred view
// of the window</Label> </BackgroundBlur> It works in any theme and with any material: it is not the glass of
// the glass themes (which bends and reflects), but the looks of RBlurStyle. Unlike the opacity of a widget,
// it does not let what is behind show sharp.
func BackgroundBlurCreate() ID {
	return ID(C.Rbackground_blur_create())
}

func BackgroundBlurSetStyle(blur ID, style RBlurStyle) {
	C.Rbackground_blur_set_style(C.Rid(blur), C.RBlurStyle(style))
}

func BackgroundBlurGetStyle(blur ID) RBlurStyle {
	return RBlurStyle(C.Rbackground_blur_get_style(C.Rid(blur)))
}

// BackgroundBlurSetRadius: How far what is behind goes out of focus, in logical units: 4 softens, 20 hides
// the details, 60 leaves only colors. A negative value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
func BackgroundBlurSetRadius(blur ID, radius float32) {
	C.Rbackground_blur_set_radius(C.Rid(blur), C.float(radius))
}

func BackgroundBlurGetRadius(blur ID) float32 {
	return float32(C.Rbackground_blur_get_radius(C.Rid(blur)))
}

// BackgroundBlurSetTint: Color laid over the blur; its alpha is how much of it. Without one, R_BLUR_PLAIN has
// none and the other styles take theirs from the theme (R_COLOR_PANEL).
func BackgroundBlurSetTint(blur ID, r float32, g float32, b float32, a float32) {
	C.Rbackground_blur_set_tint(C.Rid(blur), C.float(r), C.float(g), C.float(b), C.float(a))
}

// BackgroundBlurClearTint: Removes the tint given with Rbackground_blur_set_tint.
func BackgroundBlurClearTint(blur ID) {
	C.Rbackground_blur_clear_tint(C.Rid(blur))
}

// BackgroundBlurSetSaturation: Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid.
// Negative = the one of the style.
func BackgroundBlurSetSaturation(blur ID, saturation float32) {
	C.Rbackground_blur_set_saturation(C.Rid(blur), C.float(saturation))
}

// BackgroundBlurSetGrain: Fine grain over the blur, 0 = none .. 1. Negative = the one of the style.
func BackgroundBlurSetGrain(blur ID, grain float32) {
	C.Rbackground_blur_set_grain(C.Rid(blur), C.float(grain))
}

func BackgroundBlurSetCornerRadius(blur ID, top_left float32, top_right float32, bottom_right float32, bottom_left float32) {
	C.Rbackground_blur_set_corner_radius(C.Rid(blur), C.float(top_left), C.float(top_right), C.float(bottom_right), C.float(bottom_left))
}

// BackgroundBlurSetPadding: Space between the edge and the child.
func BackgroundBlurSetPadding(blur ID, left float32, top float32, right float32, bottom float32) {
	C.Rbackground_blur_set_padding(C.Rid(blur), C.float(left), C.float(top), C.float(right), C.float(bottom))
}

// BackgroundBlurSetShadow: Soft shadow under the panel; blur 0 = none (default).
func BackgroundBlurSetShadow(blur ID, shadow_blur float32) {
	C.Rbackground_blur_set_shadow(C.Rid(blur), C.float(shadow_blur))
}

func SwitcherSetIndex(switcher ID, index int) {
	C.Rswitcher_set_index(C.Rid(switcher), C.int(index))
}

func SwitcherGetIndex(switcher ID) int {
	return int(C.Rswitcher_get_index(C.Rid(switcher)))
}

// TabViewAddTab: Adds a page. Same as Rwidget_add_child followed by Rslot_set_title. Returns: The index of
// the new tab, or -1.
func TabViewAddTab(tab_view ID, title string, content ID) int {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	return int(C.Rtab_view_add_tab(C.Rid(tab_view), title_, C.Rid(content)))
}

func TabViewSetActive(tab_view ID, index int) {
	C.Rtab_view_set_active(C.Rid(tab_view), C.int(index))
}

func TabViewGetActive(tab_view ID) int {
	return int(C.Rtab_view_get_active(C.Rid(tab_view)))
}

// TabViewSetDocuments: Documents mode: the major tabs of an application (the level, then one tab per open
// asset, as in Unreal): tabs on the left with an icon and a close button (a middle click closes too),
// shrinking when they do not fit, no slide between pages. XML: Documents="true".
func TabViewSetDocuments(tab_view ID, documents int) {
	C.Rtab_view_set_documents(C.Rid(tab_view), C.int(documents))
}

func TabViewGetTabCount(tab_view ID) int {
	return int(C.Rtab_view_get_tab_count(C.Rid(tab_view)))
}

// TabViewGetTab: The page of a tab, R_INVALID_ID if none.
func TabViewGetTab(tab_view ID, index int) ID {
	return ID(C.Rtab_view_get_tab(C.Rid(tab_view), C.int(index)))
}

// TabViewFindTab: Index of the tab of a page, -1 if none.
func TabViewFindTab(tab_view ID, content ID) int {
	return int(C.Rtab_view_find_tab(C.Rid(tab_view), C.Rid(content)))
}

func TabViewSetTabTitle(tab_view ID, content ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rtab_view_set_tab_title(C.Rid(tab_view), C.Rid(content), title_)
}

// TabViewSetTabIcon: Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text
// color (always, for an SVG in currentColor). XML: Slot.Icon.
func TabViewSetTabIcon(tab_view ID, content ID, texture ID, u0 float32, v0 float32, u1 float32, v1 float32, tint int) {
	C.Rtab_view_set_tab_icon(C.Rid(tab_view), C.Rid(content), C.Rid(texture), C.float(u0), C.float(v0), C.float(u1), C.float(v1), C.int(tint))
}

// TabViewSetTabClosable: R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default.
func TabViewSetTabClosable(tab_view ID, content ID, closable int) {
	C.Rtab_view_set_tab_closable(C.Rid(tab_view), C.Rid(content), C.int(closable))
}

// TabViewShowTab: Shows the tab of a page (the changed callback is called).
func TabViewShowTab(tab_view ID, content ID) {
	C.Rtab_view_show_tab(C.Rid(tab_view), C.Rid(content))
}

func ExpanderSetTitle(expander ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rexpander_set_title(C.Rid(expander), title_)
}

func ExpanderGetTitle(expander ID) string {
	return C.GoString(C.Rexpander_get_title(C.Rid(expander)))
}

func ExpanderSetExpanded(expander ID, expanded int) {
	C.Rexpander_set_expanded(C.Rid(expander), C.int(expanded))
}

func ExpanderIsExpanded(expander ID) int {
	return int(C.Rexpander_is_expanded(C.Rid(expander)))
}

// SetLayoutDirection: Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL.
func SetLayoutDirection(direction RDirection) {
	C.Rset_layout_direction(C.RDirection(direction))
}

// GetLayoutDirection: The direction the windows use now: R_DIRECTION_LTR or _RTL.
func GetLayoutDirection() RDirection {
	return RDirection(C.Rget_layout_direction())
}

// WidgetSetDirection: Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL.
func WidgetSetDirection(widget ID, direction RDirection) {
	C.Rwidget_set_direction(C.Rid(widget), C.RDirection(direction))
}

// WidgetGetDirection: The direction the widget is laid out in: R_DIRECTION_LTR or _RTL.
func WidgetGetDirection(widget ID) RDirection {
	return RDirection(C.Rwidget_get_direction(C.Rid(widget)))
}

// LabelCreate: Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text.
func LabelCreate(text string) ID {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return ID(C.Rlabel_create(text_))
}

// LabelSetText: Sets the text. '\n' starts a new line.
func LabelSetText(label ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rlabel_set_text(C.Rid(label), text_)
}

func LabelGetText(label ID) string {
	return C.GoString(C.Rlabel_get_text(C.Rid(label)))
}

// LabelSetFont: R_INVALID_ID uses the theme font.
func LabelSetFont(label ID, font ID) {
	C.Rlabel_set_font(C.Rid(label), C.Rid(font))
}

// LabelSetTextSize: Font size in logical units. 0 uses R_METRIC_FONT_SIZE.
func LabelSetTextSize(label ID, size float32) {
	C.Rlabel_set_text_size(C.Rid(label), C.float(size))
}

func LabelSetTextAlign(label ID, align RTextAlign) {
	C.Rlabel_set_text_align(C.Rid(label), C.RTextAlign(align))
}

// LabelSetWrap: R_TRUE wraps the text on the width given by the parent.
func LabelSetWrap(label ID, wrap int) {
	C.Rlabel_set_wrap(C.Rid(label), C.int(wrap))
}

// LabelSetColor: Text color (R_COLOR_TEXT of this widget).
func LabelSetColor(label ID, r float32, g float32, b float32, a float32) {
	C.Rlabel_set_color(C.Rid(label), C.float(r), C.float(g), C.float(b), C.float(a))
}

// LabelSetMarkdown: R_TRUE reads the text as Markdown and shows it formatted (Markdown="true" in XML): #
// titles, **strong**, *emphasis*, `code`, ~~struck~~, [links](url), lists and lists in lists, - [x] task
// lists, > quotes, --- rules, | tables |, images alone on their line, and ``` blocks of code with the colors
// of their language (```c, ```python...: the languages of the text editor, raven_text_editor.h). The text
// wraps on the width of the label unless Rlabel_set_wrap said otherwise; put the label in a scroll box for a
// long document. Strong and emphasized text use the bold and italic of the font (Rfont_set_variant), which
// Raven derives from the font itself when it was given none. The colors come from the theme: R_COLOR_LINK,
// R_COLOR_CODE, R_COLOR_SEPARATOR, R_COLOR_ACCENT.
func LabelSetMarkdown(label ID, enabled int) {
	C.Rlabel_set_markdown(C.Rid(label), C.int(enabled))
}

func LabelGetMarkdown(label ID) int {
	return int(C.Rlabel_get_markdown(C.Rid(label)))
}

// LabelSetMermaid: Markdown: draws the blocks of code whose language is "mermaid" as diagrams (on by default;
// see MERMAID VIEW in raven_tools.h). Off, they are shown as code. A diagram wider than the label is scaled
// down.
func LabelSetMermaid(label ID, enabled int) {
	C.Rlabel_set_mermaid(C.Rid(label), C.int(enabled))
}

func LabelGetMermaid(label ID) int {
	return int(C.Rlabel_get_mermaid(C.Rid(label)))
}

// LabelSetCodeCopy: Markdown: shows a floating copy button in the top-right corner of fenced code blocks (on
// by default; CodeCopy="false" in XML turns it off). Clicking it copies the raw code of the block to the
// clipboard.
func LabelSetCodeCopy(label ID, enabled int) {
	C.Rlabel_set_code_copy(C.Rid(label), C.int(enabled))
}

func LabelGetCodeCopy(label ID) int {
	return int(C.Rlabel_get_code_copy(C.Rid(label)))
}

// LabelGetPlainText: The text of a Markdown label without its marks, as a reader sees it. Valid until the
// next call.
func LabelGetPlainText(label ID) string {
	return C.GoString(C.Rlabel_get_plain_text(C.Rid(label)))
}

// LabelSetSelectable: R_TRUE lets the user select the text of the label with the mouse, as on a web page
// (Selectable="true" in XML): drag to select, a double click selects a word, a triple click a paragraph,
// Shift + click extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects everything. A click
// elsewhere takes the selection away. Plain and Markdown labels alike: a copy of a Markdown label is its text
// without the marks, and its links are still clicked, not selected. The label takes the mouse (what holds it
// no longer receives the clicks on it) and the keyboard after a click; Tab passes it by. Default R_FALSE.
func LabelSetSelectable(label ID, selectable int) {
	C.Rlabel_set_selectable(C.Rid(label), C.int(selectable))
}

func LabelGetSelectable(label ID) int {
	return int(C.Rlabel_get_selectable(C.Rid(label)))
}

// LabelGetSelectedText: The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next
// call.
func LabelGetSelectedText(label ID) string {
	return C.GoString(C.Rlabel_get_selected_text(C.Rid(label)))
}

// LabelSelectAll: Selects the whole text of a selectable label.
func LabelSelectAll(label ID) {
	C.Rlabel_select_all(C.Rid(label))
}

func LabelClearSelection(label ID) {
	C.Rlabel_clear_selection(C.Rid(label))
}

// ButtonCreate: Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text.
func ButtonCreate(text string) ID {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return ID(C.Rbutton_create(text_))
}

// ButtonSetText: Sets the content of the button to a label. A button can instead hold any single child widget
// (Rwidget_add_child), e.g. an HBox with an icon.
func ButtonSetText(button ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rbutton_set_text(C.Rid(button), text_)
}

func ButtonSetStyle(button ID, style RButtonStyle) {
	C.Rbutton_set_style(C.Rid(button), C.RButtonStyle(style))
}

func CheckboxCreate(text string) ID {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return ID(C.Rcheckbox_create(text_))
}

func CheckboxSetText(checkbox ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rcheckbox_set_text(C.Rid(checkbox), text_)
}

func CheckboxGetText(checkbox ID) string {
	return C.GoString(C.Rcheckbox_get_text(C.Rid(checkbox)))
}

func CheckboxSetChecked(checkbox ID, checked int) {
	C.Rcheckbox_set_checked(C.Rid(checkbox), C.int(checked))
}

func CheckboxIsChecked(checkbox ID) int {
	return int(C.Rcheckbox_is_checked(C.Rid(checkbox)))
}

func CheckboxSetStyle(checkbox ID, style RCheckboxStyle) {
	C.Rcheckbox_set_style(C.Rid(checkbox), C.RCheckboxStyle(style))
}

func SliderSetRange(slider ID, minimum float32, maximum float32) {
	C.Rslider_set_range(C.Rid(slider), C.float(minimum), C.float(maximum))
}

func SliderSetValue(slider ID, value float32) {
	C.Rslider_set_value(C.Rid(slider), C.float(value))
}

func SliderGetValue(slider ID) float32 {
	return float32(C.Rslider_get_value(C.Rid(slider)))
}

// SliderGetRange: The range given with Rslider_set_range and the step (NULL for what is not wanted).
func SliderGetRange(slider ID) (minimum float32, maximum float32, step float32) {
	var minimum_ C.float
	var maximum_ C.float
	var step_ C.float
	C.Rslider_get_range(C.Rid(slider), &minimum_, &maximum_, &step_)
	minimum = float32(minimum_)
	maximum = float32(maximum_)
	step = float32(step_)
	return
}

// SliderSetStep: Snaps the value to multiples of `step`. 0 = continuous (default).
func SliderSetStep(slider ID, step float32) {
	C.Rslider_set_step(C.Rid(slider), C.float(step))
}

func SliderSetOrientation(slider ID, orientation ROrientation) {
	C.Rslider_set_orientation(C.Rid(slider), C.ROrientation(orientation))
}

// ProgressBarSetValue: Progress between 0 and 1.
func ProgressBarSetValue(progress_bar ID, value float32) {
	C.Rprogress_bar_set_value(C.Rid(progress_bar), C.float(value))
}

func ProgressBarGetValue(progress_bar ID) float32 {
	return float32(C.Rprogress_bar_get_value(C.Rid(progress_bar)))
}

func ImageSetTexture(image ID, texture ID) {
	C.Rimage_set_texture(C.Rid(image), C.Rid(texture))
}

// ImageSetTintColor: Color the image is multiplied by (white by default). An SVG in currentColor (Ricon_get,
// Rtexture_create_from_svg) is drawn in the color of the text around it until a tint is given; then in the
// tint. XML: Tint.
func ImageSetTintColor(image ID, r float32, g float32, b float32, a float32) {
	C.Rimage_set_tint_color(C.Rid(image), C.float(r), C.float(g), C.float(b), C.float(a))
}

// ImageSetTintText: R_TRUE: the image is tinted with the text color around it (white icons that follow the
// theme). XML: TintText.
func ImageSetTintText(image ID, enabled int) {
	C.Rimage_set_tint_text(C.Rid(image), C.int(enabled))
}

func ImageSetStretch(image ID, stretch RStretch) {
	C.Rimage_set_stretch(C.Rid(image), C.RStretch(stretch))
}

// ImageSetRegion: Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1.
func ImageSetRegion(image ID, min_u float32, min_v float32, max_u float32, max_v float32) {
	C.Rimage_set_region(C.Rid(image), C.float(min_u), C.float(min_v), C.float(max_u), C.float(max_v))
}

func ImageSetCornerRadius(image ID, radius float32) {
	C.Rimage_set_corner_radius(C.Rid(image), C.float(radius))
}

// ImageIsAnimated: R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more).
func ImageIsAnimated(image ID) int {
	return int(C.Rimage_is_animated(C.Rid(image)))
}

// ImageGetFrameCount: Returns: The frames of its animation; 1 for a still image, 0 without a texture.
func ImageGetFrameCount(image ID) int {
	return int(C.Rimage_get_frame_count(C.Rid(image)))
}

// ImageGetDuration: Returns: The seconds one play of its animation lasts (0 for a still image).
func ImageGetDuration(image ID) float64 {
	return float64(C.Rimage_get_duration(C.Rid(image)))
}

// ImageGetFrameDelay: Returns: The seconds a frame of its animation is shown (0 for a frame that does not
// exist).
func ImageGetFrameDelay(image ID, frame int) float64 {
	return float64(C.Rimage_get_frame_delay(C.Rid(image), C.int(frame)))
}

// ImagePlay: Plays the animation from the frame it is on (from the first again when it had finished). An
// Image plays as soon as it is given an animated texture, unless XML says Animate="false".
func ImagePlay(image ID) {
	C.Rimage_play(C.Rid(image))
}

// ImagePause: Stops the animation on the frame it is on.
func ImagePause(image ID) {
	C.Rimage_pause(C.Rid(image))
}

// ImageStop: Stops the animation and shows its first frame.
func ImageStop(image ID) {
	C.Rimage_stop(C.Rid(image))
}

func ImageIsPlaying(image ID) int {
	return int(C.Rimage_is_playing(C.Rid(image)))
}

// ImageSetFrame: Shows a frame (from 0), playing on from it if it plays.
func ImageSetFrame(image ID, frame int) {
	C.Rimage_set_frame(C.Rid(image), C.int(frame))
}

func ImageGetFrame(image ID) int {
	return int(C.Rimage_get_frame(C.Rid(image)))
}

// ImageSetLoopCount: How many times the animation plays before it stops on its last frame: 0 forever, -1 what
// the file says (the default). XML: Loop (a number; also Forever, Once).
func ImageSetLoopCount(image ID, count int) {
	C.Rimage_set_loop_count(C.Rid(image), C.int(count))
}

// ImageGetLoopCount: Returns: The plays of the animation (0: forever), the file's unless it was set.
func ImageGetLoopCount(image ID) int {
	return int(C.Rimage_get_loop_count(C.Rid(image)))
}

// LottieViewCreate: A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file).
func LottieViewCreate() ID {
	return ID(C.Rlottie_view_create())
}

// LottieViewLoadFile: Loads a Lottie file (.json) and plays it from its start unless autoplay is off. XML:
// Source (relative to the XML file). Returns: R_FALSE when it cannot be read or is not a Lottie animation
// (Rlottie_view_get_error); the view is then empty.
func LottieViewLoadFile(view ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rlottie_view_load_file(C.Rid(view), path_))
}

// LottieViewLoadData: Loads a Lottie animation held in memory (the JSON text, `size` bytes). Returns: R_FALSE
// as Rlottie_view_load_file.
func LottieViewLoadData(view ID, data []byte) int {
	var data_ unsafe.Pointer
	if len(data) > 0 {
		data_ = unsafe.Pointer(&data[0])
	}
	return int(C.Rlottie_view_load_data(C.Rid(view), data_, C.size_t(len(data))))
}

// LottieViewIsLoaded: R_TRUE when the view holds an animation.
func LottieViewIsLoaded(view ID) int {
	return int(C.Rlottie_view_is_loaded(C.Rid(view)))
}

// LottieViewGetError: Returns: Why the last load failed (with the byte of the JSON where it went wrong), or
// "".
func LottieViewGetError(view ID) string {
	return C.GoString(C.Rlottie_view_get_error(C.Rid(view)))
}

// LottieViewGetName: Returns: The name the file gives the animation ("nm"), or "".
func LottieViewGetName(view ID) string {
	return C.GoString(C.Rlottie_view_get_name(C.Rid(view)))
}

// LottieViewPlay: Plays from the frame it is on (from the start of its segment again when it had completed).
func LottieViewPlay(view ID) {
	C.Rlottie_view_play(C.Rid(view))
}

// LottieViewPause: Stops on the frame it is on.
func LottieViewPause(view ID) {
	C.Rlottie_view_pause(C.Rid(view))
}

// LottieViewStop: Stops and goes back to the start of its segment (its end, played backwards).
func LottieViewStop(view ID) {
	C.Rlottie_view_stop(C.Rid(view))
}

func LottieViewIsPlaying(view ID) int {
	return int(C.Rlottie_view_is_playing(C.Rid(view)))
}

// LottieViewSetAutoplay: R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML:
// AutoPlay.
func LottieViewSetAutoplay(view ID, autoplay int) {
	C.Rlottie_view_set_autoplay(C.Rid(view), C.int(autoplay))
}

// LottieViewSetFrame: Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on
// from it if it plays. XML: Frame.
func LottieViewSetFrame(view ID, frame float64) {
	C.Rlottie_view_set_frame(C.Rid(view), C.double(frame))
}

func LottieViewGetFrame(view ID) float64 {
	return float64(C.Rlottie_view_get_frame(C.Rid(view)))
}

// LottieViewSetProgress: Shows the frame at `progress` (0..1) of its segment. XML: Progress.
func LottieViewSetProgress(view ID, progress float64) {
	C.Rlottie_view_set_progress(C.Rid(view), C.double(progress))
}

func LottieViewGetProgress(view ID) float64 {
	return float64(C.Rlottie_view_get_progress(C.Rid(view)))
}

// LottieViewSetLoop: R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it
// stops there. XML: Loop.
func LottieViewSetLoop(view ID, loop int) {
	C.Rlottie_view_set_loop(C.Rid(view), C.int(loop))
}

func LottieViewGetLoop(view ID) int {
	return int(C.Rlottie_view_get_loop(C.Rid(view)))
}

// LottieViewSetSpeed: Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards).
// XML: Speed.
func LottieViewSetSpeed(view ID, speed float32) {
	C.Rlottie_view_set_speed(C.Rid(view), C.float(speed))
}

func LottieViewGetSpeed(view ID) float32 {
	return float32(C.Rlottie_view_get_speed(C.Rid(view)))
}

// LottieViewSetSegment: Plays only the frames from `from_frame` to `to_frame` (an intro, then a loop of its
// middle). `to_frame` <= `from_frame` plays the whole animation again. XML: Segment="from, to".
func LottieViewSetSegment(view ID, from_frame float64, to_frame float64) {
	C.Rlottie_view_set_segment(C.Rid(view), C.double(from_frame), C.double(to_frame))
}

func LottieViewGetSegment(view ID) (from_frame float64, to_frame float64) {
	var from_frame_ C.double
	var to_frame_ C.double
	C.Rlottie_view_get_segment(C.Rid(view), &from_frame_, &to_frame_)
	from_frame = float64(from_frame_)
	to_frame = float64(to_frame_)
	return
}

// LottieViewGetFrameCount: Returns: The frames of the animation (its end frame); 0 without an animation.
func LottieViewGetFrameCount(view ID) float64 {
	return float64(C.Rlottie_view_get_frame_count(C.Rid(view)))
}

// LottieViewGetFrameRate: Returns: The frames per second of the animation.
func LottieViewGetFrameRate(view ID) float32 {
	return float32(C.Rlottie_view_get_frame_rate(C.Rid(view)))
}

// LottieViewGetDuration: Returns: The seconds one play of the whole animation lasts at speed 1.
func LottieViewGetDuration(view ID) float64 {
	return float64(C.Rlottie_view_get_duration(C.Rid(view)))
}

// LottieViewGetSize: The size of the animation, in its units (the size the view asks for unless it is given
// one).
func LottieViewGetSize(view ID) (width float32, height float32) {
	var width_ C.float
	var height_ C.float
	C.Rlottie_view_get_size(C.Rid(view), &width_, &height_)
	width = float32(width_)
	height = float32(height_)
	return
}

// LottieViewSetStretch: How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch.
func LottieViewSetStretch(view ID, stretch RStretch) {
	C.Rlottie_view_set_stretch(C.Rid(view), C.RStretch(stretch))
}

// LottieGetInfo: Reads what a Lottie animation held in memory is: its size, its frames per second and its
// frames. Each pointer may be NULL. Thread-safe. Returns: R_FALSE when the data is not a Lottie animation.
func LottieGetInfo(data []byte) (result int, width float32, height float32, frame_rate float32, frame_count float64) {
	var data_ unsafe.Pointer
	if len(data) > 0 {
		data_ = unsafe.Pointer(&data[0])
	}
	var width_ C.float
	var height_ C.float
	var frame_rate_ C.float
	var frame_count_ C.double
	result = int(C.Rlottie_get_info(data_, C.size_t(len(data)), &width_, &height_, &frame_rate_, &frame_count_))
	width = float32(width_)
	height = float32(height_)
	frame_rate = float32(frame_rate_)
	frame_count = float64(frame_count_)
	return
}

func TextInputSetText(text_input ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtext_input_set_text(C.Rid(text_input), text_)
}

func TextInputGetText(text_input ID) string {
	return C.GoString(C.Rtext_input_get_text(C.Rid(text_input)))
}

// TextInputSetPlaceholder: Dimmed text shown while the input is empty.
func TextInputSetPlaceholder(text_input ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtext_input_set_placeholder(C.Rid(text_input), text_)
}

func TextInputSetPassword(text_input ID, password int) {
	C.Rtext_input_set_password(C.Rid(text_input), C.int(password))
}

func TextInputIsPassword(text_input ID) int {
	return int(C.Rtext_input_is_password(C.Rid(text_input)))
}

func TextInputIsReadOnly(text_input ID) int {
	return int(C.Rtext_input_is_read_only(C.Rid(text_input)))
}

func TextInputSetReadOnly(text_input ID, read_only int) {
	C.Rtext_input_set_read_only(C.Rid(text_input), C.int(read_only))
}

// TextInputSetMaxLength: Maximum number of characters. 0 = no limit (default).
func TextInputSetMaxLength(text_input ID, max_length int) {
	C.Rtext_input_set_max_length(C.Rid(text_input), C.int(max_length))
}

func TextInputSelectAll(text_input ID) {
	C.Rtext_input_select_all(C.Rid(text_input))
}

// TextInputSetInputType: What it holds: picks the on-screen keyboard on mobile. Default:
// R_TEXT_INPUT_TYPE_TEXT.
func TextInputSetInputType(text_input ID, type_ RTextInputType) {
	C.Rtext_input_set_input_type(C.Rid(text_input), C.RTextInputType(type_))
}

func TextInputGetInputType(text_input ID) RTextInputType {
	return RTextInputType(C.Rtext_input_get_input_type(C.Rid(text_input)))
}

// TextInputSetReturnKey: The return key of the on-screen keyboard (Done, Next, Search...). Default:
// R_RETURN_KEY_DEFAULT.
func TextInputSetReturnKey(text_input ID, key RReturnKey) {
	C.Rtext_input_set_return_key(C.Rid(text_input), C.RReturnKey(key))
}

func TextInputGetReturnKey(text_input ID) RReturnKey {
	return RReturnKey(C.Rtext_input_get_return_key(C.Rid(text_input)))
}

// TextInputSetSpellCheck: Underlines the misspelled words with a wavy line (R_COLOR_SPELLING); a right click
// on one offers corrections (see SPELL CHECKING). Off by default. A password is never checked.
func TextInputSetSpellCheck(text_input ID, enabled int) {
	C.Rtext_input_set_spell_check(C.Rid(text_input), C.int(enabled))
}

func TextInputGetSpellCheck(text_input ID) int {
	return int(C.Rtext_input_get_spell_check(C.Rid(text_input)))
}

// TextInputSetSpellLanguage: Language of the spell checking ("en_US", "fr"...). NULL: the default
// (Rspell_set_language).
func TextInputSetSpellLanguage(text_input ID, language string) {
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	C.Rtext_input_set_spell_language(C.Rid(text_input), language_)
}

// SpellIsSupported: R_TRUE when the system has a spell checker that Raven can use.
func SpellIsSupported() int {
	return int(C.Rspell_is_supported())
}

// SpellGetLanguageCount: The languages the checker has dictionaries for.
func SpellGetLanguageCount() int {
	return int(C.Rspell_get_language_count())
}

func SpellGetLanguageAt(index int) string {
	return C.GoString(C.Rspell_get_language_at(C.int(index)))
}

// SpellSetLanguage: The language used when a widget or a call gives none. NULL follows the locale again.
// Returns: R_FALSE when the checker has no dictionary for it (the default of the system is then used).
func SpellSetLanguage(language string) int {
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	return int(C.Rspell_set_language(language_))
}

// SpellGetLanguage: The code of the language used by default, as the checker names it; "" when there is no
// checker.
func SpellGetLanguage() string {
	return C.GoString(C.Rspell_get_language())
}

// SpellCheck: Checks a text. `language` NULL: the default. Returns: The number of misspelled words, read with
// Rspell_get_misspelling.
func SpellCheck(text string, language string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	return int(C.Rspell_check(text_, language_))
}

// SpellGetMisspelling: A misspelled word found by the last Rspell_check: bytes [start, end) of its text.
func SpellGetMisspelling(index int) (result int, start int, end int) {
	var start_ C.int
	var end_ C.int
	result = int(C.Rspell_get_misspelling(C.int(index), &start_, &end_))
	start = int(start_)
	end = int(end_)
	return
}

// SpellSuggest: Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion.
func SpellSuggest(word string, language string) int {
	word_ := C.CString(word)
	defer C.free(unsafe.Pointer(word_))
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	return int(C.Rspell_suggest(word_, language_))
}

// SpellGetSuggestion: A correction found by the last Rspell_suggest; valid until the next call.
func SpellGetSuggestion(index int) string {
	return C.GoString(C.Rspell_get_suggestion(C.int(index)))
}

// SpellLearn: Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the
// session).
func SpellLearn(word string, language string) {
	word_ := C.CString(word)
	defer C.free(unsafe.Pointer(word_))
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	C.Rspell_learn(word_, language_)
}

// SpellIgnore: The word is no longer a misspelling, in every language, until the application quits.
func SpellIgnore(word string) {
	word_ := C.CString(word)
	defer C.free(unsafe.Pointer(word_))
	C.Rspell_ignore(word_)
}

func SpinBoxSetRange(spin_box ID, minimum float64, maximum float64) {
	C.Rspin_box_set_range(C.Rid(spin_box), C.double(minimum), C.double(maximum))
}

func SpinBoxSetValue(spin_box ID, value float64) {
	C.Rspin_box_set_value(C.Rid(spin_box), C.double(value))
}

func SpinBoxGetValue(spin_box ID) float64 {
	return float64(C.Rspin_box_get_value(C.Rid(spin_box)))
}

// SpinBoxGetRange: The range and the step (NULL for what is not wanted).
func SpinBoxGetRange(spin_box ID) (minimum float64, maximum float64, step float64) {
	var minimum_ C.double
	var maximum_ C.double
	var step_ C.double
	C.Rspin_box_get_range(C.Rid(spin_box), &minimum_, &maximum_, &step_)
	minimum = float64(minimum_)
	maximum = float64(maximum_)
	step = float64(step_)
	return
}

func SpinBoxSetStep(spin_box ID, step float64) {
	C.Rspin_box_set_step(C.Rid(spin_box), C.double(step))
}

// SpinBoxSetDecimals: Digits shown after the decimal point. Default: 2.
func SpinBoxSetDecimals(spin_box ID, decimals int) {
	C.Rspin_box_set_decimals(C.Rid(spin_box), C.int(decimals))
}

// SpinBoxSetButtons: Step buttons in the looks of Raven too: a down button at the left end and an up button
// at the right end, the value between them (XML `Buttons="True"`). A click steps once; holding a button
// repeats its step. The platform looks (Windows, GNOME, macOS) always draw their own buttons. Default:
// R_FALSE (drag to scrub, arrows / wheel to step).
func SpinBoxSetButtons(spin_box ID, buttons int) {
	C.Rspin_box_set_buttons(C.Rid(spin_box), C.int(buttons))
}

func SpinBoxGetButtons(spin_box ID) int {
	return int(C.Rspin_box_get_buttons(C.Rid(spin_box)))
}

// ComboBoxAddItem: Returns: The index of the new item.
func ComboBoxAddItem(combo_box ID, text string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return int(C.Rcombo_box_add_item(C.Rid(combo_box), text_))
}

func ComboBoxClearItems(combo_box ID) {
	C.Rcombo_box_clear_items(C.Rid(combo_box))
}

func ComboBoxGetItemCount(combo_box ID) int {
	return int(C.Rcombo_box_get_item_count(C.Rid(combo_box)))
}

func ComboBoxGetItemText(combo_box ID, index int) string {
	return C.GoString(C.Rcombo_box_get_item_text(C.Rid(combo_box), C.int(index)))
}

// ComboBoxSetSelected: Selects an item. -1 selects nothing.
func ComboBoxSetSelected(combo_box ID, index int) {
	C.Rcombo_box_set_selected(C.Rid(combo_box), C.int(index))
}

func ComboBoxGetSelected(combo_box ID) int {
	return int(C.Rcombo_box_get_selected(C.Rid(combo_box)))
}

// ComboBoxSetEditable: R_TRUE: the combo box is a text field with its list: the user may type a text that is
// not one of the items (Editable="true"). The text is Rcombo_box_get_text; choosing an item puts its text
// there. A typed text equal to an item selects it, any other selects nothing (-1).
func ComboBoxSetEditable(combo_box ID, editable int) {
	C.Rcombo_box_set_editable(C.Rid(combo_box), C.int(editable))
}

func ComboBoxIsEditable(combo_box ID) int {
	return int(C.Rcombo_box_is_editable(C.Rid(combo_box)))
}

// ComboBoxSetSearchable: R_TRUE: typing in the combo box filters its list (Searchable="true"): the items that
// contain what was typed, without regard to case or accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or
// a row saying that nothing matches. Up and Down move in the list, Enter chooses, Escape closes it. A
// searchable combo box that is not editable comes back to the item chosen when nothing is.
func ComboBoxSetSearchable(combo_box ID, searchable int) {
	C.Rcombo_box_set_searchable(C.Rid(combo_box), C.int(searchable))
}

func ComboBoxIsSearchable(combo_box ID) int {
	return int(C.Rcombo_box_is_searchable(C.Rid(combo_box)))
}

// ComboBoxGetText: The text shown: what was typed in an editable combo box, else the text of the selected
// item ("" for none).
func ComboBoxGetText(combo_box ID) string {
	return C.GoString(C.Rcombo_box_get_text(C.Rid(combo_box)))
}

// ComboBoxSetText: Editable combo box: sets the text of the field (the item equal to it is selected);
// otherwise selects the item with this text.
func ComboBoxSetText(combo_box ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rcombo_box_set_text(C.Rid(combo_box), text_)
}

// ComboBoxSetOpen: Opens (R_TRUE) or closes the list.
func ComboBoxSetOpen(combo_box ID, open int) {
	C.Rcombo_box_set_open(C.Rid(combo_box), C.int(open))
}

func ComboBoxIsOpen(combo_box ID) int {
	return int(C.Rcombo_box_is_open(C.Rid(combo_box)))
}

// SeparatorSetOrientation: R_HORIZONTAL draws a horizontal line (default).
func SeparatorSetOrientation(separator ID, orientation ROrientation) {
	C.Rseparator_set_orientation(C.Rid(separator), C.ROrientation(orientation))
}

// ListViewAddItem: Returns: The index of the new item.
func ListViewAddItem(list_view ID, text string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return int(C.Rlist_view_add_item(C.Rid(list_view), text_))
}

func ListViewSetItemText(list_view ID, index int, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rlist_view_set_item_text(C.Rid(list_view), C.int(index), text_)
}

func ListViewGetItemText(list_view ID, index int) string {
	return C.GoString(C.Rlist_view_get_item_text(C.Rid(list_view), C.int(index)))
}

func ListViewRemoveItem(list_view ID, index int) {
	C.Rlist_view_remove_item(C.Rid(list_view), C.int(index))
}

func ListViewClearItems(list_view ID) {
	C.Rlist_view_clear_items(C.Rid(list_view))
}

func ListViewGetItemCount(list_view ID) int {
	return int(C.Rlist_view_get_item_count(C.Rid(list_view)))
}

// ListViewSetSelected: Selects a row. -1 selects nothing.
func ListViewSetSelected(list_view ID, index int) {
	C.Rlist_view_set_selected(C.Rid(list_view), C.int(index))
}

func ListViewGetSelected(list_view ID) int {
	return int(C.Rlist_view_get_selected(C.Rid(list_view)))
}

func ListViewScrollToItem(list_view ID, index int) {
	C.Rlist_view_scroll_to_item(C.Rid(list_view), C.int(index))
}

// TreeViewAddItem: Adds an item. parent_item Item to add under, or R_INVALID_ID for a top-level item.
// Returns: The handle of the new item.
func TreeViewAddItem(tree_view ID, parent_item ID, text string) ID {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return ID(C.Rtree_view_add_item(C.Rid(tree_view), C.Rid(parent_item), text_))
}

// TreeItemDestroy: Deletes an item and its descendants.
func TreeItemDestroy(item ID) {
	C.Rtree_item_destroy(C.Rid(item))
}

func TreeViewClearItems(tree_view ID) {
	C.Rtree_view_clear_items(C.Rid(tree_view))
}

func TreeItemIsValid(item ID) int {
	return int(C.Rtree_item_is_valid(C.Rid(item)))
}

func TreeItemSetText(item ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtree_item_set_text(C.Rid(item), text_)
}

func TreeItemGetText(item ID) string {
	return C.GoString(C.Rtree_item_get_text(C.Rid(item)))
}

func TreeItemSetExpanded(item ID, expanded int) {
	C.Rtree_item_set_expanded(C.Rid(item), C.int(expanded))
}

func TreeItemIsExpanded(item ID) int {
	return int(C.Rtree_item_is_expanded(C.Rid(item)))
}

// TreeViewGetItemCount: Top-level items of a tree.
func TreeViewGetItemCount(tree_view ID) int {
	return int(C.Rtree_view_get_item_count(C.Rid(tree_view)))
}

func TreeViewGetItem(tree_view ID, index int) ID {
	return ID(C.Rtree_view_get_item(C.Rid(tree_view), C.int(index)))
}

// TreeItemGetParent: Returns: The parent item, or R_INVALID_ID for a top-level item.
func TreeItemGetParent(item ID) ID {
	return ID(C.Rtree_item_get_parent(C.Rid(item)))
}

func TreeItemGetChildCount(item ID) int {
	return int(C.Rtree_item_get_child_count(C.Rid(item)))
}

func TreeItemGetChild(item ID, index int) ID {
	return ID(C.Rtree_item_get_child(C.Rid(item), C.int(index)))
}

// TreeViewSetSelectedItem: Selects an item. R_INVALID_ID selects nothing.
func TreeViewSetSelectedItem(tree_view ID, item ID) {
	C.Rtree_view_set_selected_item(C.Rid(tree_view), C.Rid(item))
}

func TreeViewGetSelectedItem(tree_view ID) ID {
	return ID(C.Rtree_view_get_selected_item(C.Rid(tree_view)))
}

// TreeItemSetIcon: Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID
// removes it. An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
func TreeItemSetIcon(item ID, texture ID, u0 float32, v0 float32, u1 float32, v1 float32) {
	C.Rtree_item_set_icon(C.Rid(item), C.Rid(texture), C.float(u0), C.float(v0), C.float(u1), C.float(v1))
}

// TreeItemSetTextColor: Color of the text of the item; alpha 0 goes back to the theme.
func TreeItemSetTextColor(item ID, r float32, g float32, b float32, a float32) {
	C.Rtree_item_set_text_color(C.Rid(item), C.float(r), C.float(g), C.float(b), C.float(a))
}

// TreeViewSetMultiSelect: Several items can be selected: Ctrl + click adds or removes one, Shift + click
// selects a range. The selection callback receives the item clicked last (the primary one,
// Rtree_view_get_selected_item).
func TreeViewSetMultiSelect(tree_view ID, enabled int) {
	C.Rtree_view_set_multi_select(C.Rid(tree_view), C.int(enabled))
}

func TreeItemSetSelected(item ID, selected int) {
	C.Rtree_item_set_selected(C.Rid(item), C.int(selected))
}

func TreeItemIsSelected(item ID) int {
	return int(C.Rtree_item_is_selected(C.Rid(item)))
}

func TreeViewClearSelection(tree_view ID) {
	C.Rtree_view_clear_selection(C.Rid(tree_view))
}

// TreeViewGetSelectionCount: Selected items, top to bottom.
func TreeViewGetSelectionCount(tree_view ID) int {
	return int(C.Rtree_view_get_selection_count(C.Rid(tree_view)))
}

func TreeViewGetSelection(tree_view ID, index int) ID {
	return ID(C.Rtree_view_get_selection(C.Rid(tree_view), C.int(index)))
}

func TreeViewScrollToItem(tree_view ID, item ID) {
	C.Rtree_view_scroll_to_item(C.Rid(tree_view), C.Rid(item))
}

// TreeViewSetDragType: Items can be dragged: the selection is given to Rdrag_begin with this type and, as
// data, the handles of the items in decimal separated by spaces. NULL: no drag (default).
func TreeViewSetDragType(tree_view ID, type_ string) {
	type__ := C.CString(type_)
	defer C.free(unsafe.Pointer(type__))
	C.Rtree_view_set_drag_type(C.Rid(tree_view), type__)
}

// TreeViewGetItemAt: Item at a point relative to the tree (drop callbacks give local_x, local_y), or
// R_INVALID_ID.
func TreeViewGetItemAt(tree_view ID, local_x float32, local_y float32) ID {
	return ID(C.Rtree_view_get_item_at(C.Rid(tree_view), C.float(local_x), C.float(local_y)))
}

// TreeViewSetDropHighlight: Highlights where a drop would go: an item, or the whole tree (`whole_tree`).
// R_INVALID_ID, 0 removes it.
func TreeViewSetDropHighlight(tree_view ID, item ID, whole_tree int) {
	C.Rtree_view_set_drop_highlight(C.Rid(tree_view), C.Rid(item), C.int(whole_tree))
}

// MenuBarSetNative: The menu bar of the system. On macOS, the first MenuBar of a window is shown in the bar
// at the top of the screen while the window is the active one, after the menu of the application (About,
// Hide, Quit); it then takes no room in the window. Its shortcuts are those of the system: R_MOD_SUPER is
// Command, R_MOD_CTRL is Control. Elsewhere it is drawn in the window. On by default; R_FALSE keeps it in the
// window everywhere. In XML: <MenuBar Native="false">.
func MenuBarSetNative(menu_bar ID, native int) {
	C.Rmenu_bar_set_native(C.Rid(menu_bar), C.int(native))
}

// MenuBarIsNative: Returns: R_TRUE while the menu bar is shown by the system instead of the window.
func MenuBarIsNative(menu_bar ID) int {
	return int(C.Rmenu_bar_is_native(C.Rid(menu_bar)))
}

// MenuAddMenu: Creates a menu inside a menu bar or as a sub-menu of another menu.
func MenuAddMenu(menu_bar_or_menu ID, title string) ID {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	return ID(C.Rmenu_add_menu(C.Rid(menu_bar_or_menu), title_))
}

func MenuSetTitle(menu ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rmenu_set_title(C.Rid(menu), title_)
}

func MenuAddItem(menu ID, text string) ID {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return ID(C.Rmenu_add_item(C.Rid(menu), text_))
}

func MenuAddSeparator(menu ID) ID {
	return ID(C.Rmenu_add_separator(C.Rid(menu)))
}

// MenuAddHeader: A noninteractive caption row, skipped by keyboard navigation.
func MenuAddHeader(menu ID, text string) ID {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return ID(C.Rmenu_add_header(C.Rid(menu), text_))
}

// MenuBarAddDivider: A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars.
func MenuBarAddDivider(menu_bar ID) ID {
	return ID(C.Rmenu_bar_add_divider(C.Rid(menu_bar)))
}

// MenuSetTitleColor: Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS
// bars.
func MenuSetTitleColor(menu ID, r float32, g float32, b float32, a float32) {
	C.Rmenu_set_title_color(C.Rid(menu), C.float(r), C.float(g), C.float(b), C.float(a))
}

func MenuItemSetText(item ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rmenu_item_set_text(C.Rid(item), text_)
}

func MenuItemGetText(item ID) string {
	return C.GoString(C.Rmenu_item_get_text(C.Rid(item)))
}

// MenuItemSetShortcut: Shows a shortcut next to the item and triggers the item when the keys are pressed in
// the window of its menu bar.
func MenuItemSetShortcut(item ID, key RKey, modifiers uint32) {
	C.Rmenu_item_set_shortcut(C.Rid(item), C.RKey(key), C.Ruint(modifiers))
}

// MenuItemSetShortcutText: Display-only shortcut hint; copied, never binds a key. Overrides the formatted
// shortcut without changing its binding. NULL restores the formatted shortcut; an empty string hides it. XML:
// ShortcutText.
func MenuItemSetShortcutText(item ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rmenu_item_set_shortcut_text(C.Rid(item), text_)
}

func MenuItemSetCheckable(item ID, checkable int) {
	C.Rmenu_item_set_checkable(C.Rid(item), C.int(checkable))
}

func MenuItemSetChecked(item ID, checked int) {
	C.Rmenu_item_set_checked(C.Rid(item), C.int(checked))
}

// MenuItemSetIcon: Icon drawn before the text of a menu item (after the check mark column). texture
// R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture. tint R_TRUE: the texture is a mask drawn
// in the text color (monochrome icons). An SVG in currentColor (Ricon_get) always is. XML: Icon.
func MenuItemSetIcon(item ID, texture ID, u0 float32, v0 float32, u1 float32, v1 float32, tint int) {
	C.Rmenu_item_set_icon(C.Rid(item), C.Rid(texture), C.float(u0), C.float(v0), C.float(u1), C.float(v1), C.int(tint))
}

func MenuItemIsChecked(item ID) int {
	return int(C.Rmenu_item_is_checked(C.Rid(item)))
}

// MenuOpen: Opens a menu as a popup at a position of the window (logical units).
func MenuOpen(menu ID, window ID, x float32, y float32) {
	C.Rmenu_open(C.Rid(menu), C.Rid(window), C.float(x), C.float(y))
}

// WindowClosePopups: Closes every open menu and popup of the window.
func WindowClosePopups(window ID) {
	C.Rwindow_close_popups(C.Rid(window))
}

// TileViewRefresh: Draws the tiles again (their description changed, not their number).
func TileViewRefresh(tile_view ID) {
	C.Rtile_view_refresh(C.Rid(tile_view))
}

func TileViewGetCount(tile_view ID) int {
	return int(C.Rtile_view_get_count(C.Rid(tile_view)))
}

// TileViewSetTileSize: Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64.
func TileViewSetTileSize(tile_view ID, width float32, height float32, icon_size float32) {
	C.Rtile_view_set_tile_size(C.Rid(tile_view), C.float(width), C.float(height), C.float(icon_size))
}

func TileViewSetEmptyText(tile_view ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtile_view_set_empty_text(C.Rid(tile_view), text_)
}

// TileViewSetIconWidth: Layout="Rows": width of the box the icon is drawn in (its height is the icon size),
// for icons that are not square; 0 = square (default). XML: IconWidth.
func TileViewSetIconWidth(tile_view ID, width float32) {
	C.Rtile_view_set_icon_width(C.Rid(tile_view), C.float(width))
}

func TileViewGetSectionCount(tile_view ID) int {
	return int(C.Rtile_view_get_section_count(C.Rid(tile_view)))
}

// TileViewGetSectionOf: The section of a tile, or -1 (before the first section).
func TileViewGetSectionOf(tile_view ID, index int) int {
	return int(C.Rtile_view_get_section_of(C.Rid(tile_view), C.int(index)))
}

// TileViewSetSectionFolded: Folds or unfolds a section (the toggled callback is not called).
func TileViewSetSectionFolded(tile_view ID, section int, folded int) {
	C.Rtile_view_set_section_folded(C.Rid(tile_view), C.int(section), C.int(folded))
}

func TileViewIsSectionFolded(tile_view ID, section int) int {
	return int(C.Rtile_view_is_section_folded(C.Rid(tile_view), C.int(section)))
}

// TileViewGetSectionAt: The section whose header is at a point relative to the widget, or -1.
func TileViewGetSectionAt(tile_view ID, local_x float32, local_y float32) int {
	return int(C.Rtile_view_get_section_at(C.Rid(tile_view), C.float(local_x), C.float(local_y)))
}

func TileViewSetSelected(tile_view ID, index int, selected int) {
	C.Rtile_view_set_selected(C.Rid(tile_view), C.int(index), C.int(selected))
}

func TileViewIsSelected(tile_view ID, index int) int {
	return int(C.Rtile_view_is_selected(C.Rid(tile_view), C.int(index)))
}

func TileViewClearSelection(tile_view ID) {
	C.Rtile_view_clear_selection(C.Rid(tile_view))
}

func TileViewSelectOnly(tile_view ID, index int) {
	C.Rtile_view_select_only(C.Rid(tile_view), C.int(index))
}

// TileViewGetCurrent: The tile clicked last, or -1.
func TileViewGetCurrent(tile_view ID) int {
	return int(C.Rtile_view_get_current(C.Rid(tile_view)))
}

func TileViewGetSelectionCount(tile_view ID) int {
	return int(C.Rtile_view_get_selection_count(C.Rid(tile_view)))
}

// TileViewGetSelection: Index of the nth selected tile, in order.
func TileViewGetSelection(tile_view ID, nth int) int {
	return int(C.Rtile_view_get_selection(C.Rid(tile_view), C.int(nth)))
}

func TileViewScrollTo(tile_view ID, index int) {
	C.Rtile_view_scroll_to(C.Rid(tile_view), C.int(index))
}

// TileViewGetItemAt: Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1.
func TileViewGetItemAt(tile_view ID, local_x float32, local_y float32) int {
	return int(C.Rtile_view_get_item_at(C.Rid(tile_view), C.float(local_x), C.float(local_y)))
}

// TileViewSetDropHighlight: Highlights the tile a drop would go to; -1 removes it.
func TileViewSetDropHighlight(tile_view ID, index int) {
	C.Rtile_view_set_drop_highlight(C.Rid(tile_view), C.int(index))
}

// TileViewSetDragType: Tiles can be dragged: the selected tiles are given to Rdrag_begin with this type and,
// as data, their indices separated by spaces.
func TileViewSetDragType(tile_view ID, type_ string) {
	type__ := C.CString(type_)
	defer C.free(unsafe.Pointer(type__))
	C.Rtile_view_set_drag_type(C.Rid(tile_view), type__)
}

// TableAddColumn: Adds a column. width Width in logical units; 0 or less gives the default (120). Returns:
// The index of the column. The stored rows get an empty cell in it.
func TableAddColumn(table ID, header string, width float32) int {
	header_ := C.CString(header)
	defer C.free(unsafe.Pointer(header_))
	return int(C.Rtable_add_column(C.Rid(table), header_, C.float(width)))
}

func TableGetColumnCount(table ID) int {
	return int(C.Rtable_get_column_count(C.Rid(table)))
}

// TableClearColumns: Removes the columns and the stored rows.
func TableClearColumns(table ID) {
	C.Rtable_clear_columns(C.Rid(table))
}

func TableSetColumnHeader(table ID, column int, header string) {
	header_ := C.CString(header)
	defer C.free(unsafe.Pointer(header_))
	C.Rtable_set_column_header(C.Rid(table), C.int(column), header_)
}

func TableGetColumnHeader(table ID, column int) string {
	return C.GoString(C.Rtable_get_column_header(C.Rid(table), C.int(column)))
}

func TableSetColumnWidth(table ID, column int, width float32) {
	C.Rtable_set_column_width(C.Rid(table), C.int(column), C.float(width))
}

// TableGetColumnWidth: The width the column has on screen (a filling column takes more than its width).
func TableGetColumnWidth(table ID, column int) float32 {
	return float32(C.Rtable_get_column_width(C.Rid(table), C.int(column)))
}

// TableSetColumnFill: > 0: the column takes this share of the room the others leave; 0: its width only.
func TableSetColumnFill(table ID, column int, fill float32) {
	C.Rtable_set_column_fill(C.Rid(table), C.int(column), C.float(fill))
}

// TableSetColumnSortable: R_FALSE: a click on the header does not sort (default R_TRUE).
func TableSetColumnSortable(table ID, column int, sortable int) {
	C.Rtable_set_column_sortable(C.Rid(table), C.int(column), C.int(sortable))
}

// TableSetColumnAlign: Where the texts sit in the cells: 0 left, 0.5 center, 1 right.
func TableSetColumnAlign(table ID, column int, align float32) {
	C.Rtable_set_column_align(C.Rid(table), C.int(column), C.float(align))
}

// TableAddRow: Adds a row. cells The texts of the cells, separated by '|' ("Ada|36|London"), or NULL for an
// empty row; Rtable_set_cell gives a text holding a '|'. Returns: The index of the row.
func TableAddRow(table ID, cells string) int {
	cells_ := C.CString(cells)
	defer C.free(unsafe.Pointer(cells_))
	return int(C.Rtable_add_row(C.Rid(table), cells_))
}

func TableSetCell(table ID, row int, column int, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtable_set_cell(C.Rid(table), C.int(row), C.int(column), text_)
}

func TableGetCell(table ID, row int, column int) string {
	return C.GoString(C.Rtable_get_cell(C.Rid(table), C.int(row), C.int(column)))
}

func TableRemoveRow(table ID, row int) {
	C.Rtable_remove_row(C.Rid(table), C.int(row))
}

func TableClearRows(table ID) {
	C.Rtable_clear_rows(C.Rid(table))
}

func TableGetRowCount(table ID) int {
	return int(C.Rtable_get_row_count(C.Rid(table)))
}

// TableSetCellTextColor: Stored rows: a fixed text color; column -1 colors the row; cells override it. Alpha
// 0 restores the inherited/theme color. A color from the cell color callback wins over it.
func TableSetCellTextColor(table ID, row int, column int, r float32, g float32, b float32, a float32) {
	C.Rtable_set_cell_text_color(C.Rid(table), C.int(row), C.int(column), C.float(r), C.float(g), C.float(b), C.float(a))
}

// TableSetMultiSelect: Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as
// Rtable_set_selection_mode(MULTIPLE or SINGLE).
func TableSetMultiSelect(table ID, enabled int) {
	C.Rtable_set_multi_select(C.Rid(table), C.int(enabled))
}

// TableSetSelectionMode: Single (default), multiple or no selection (SelectionMode="Multiple" in XML). Going
// to single keeps the selected row, going to none clears the selection.
func TableSetSelectionMode(table ID, mode RTableSelectionMode) {
	C.Rtable_set_selection_mode(C.Rid(table), C.RTableSelectionMode(mode))
}

func TableGetSelectionMode(table ID) RTableSelectionMode {
	return RTableSelectionMode(C.Rtable_get_selection_mode(C.Rid(table)))
}

func TableSetRowSelected(table ID, row int, selected int) {
	C.Rtable_set_row_selected(C.Rid(table), C.int(row), C.int(selected))
}

func TableIsRowSelected(table ID, row int) int {
	return int(C.Rtable_is_row_selected(C.Rid(table), C.int(row)))
}

// TableSelectRange: Selects (`selected` R_TRUE) or deselects the rows first..last, both included, keeping the
// others: multiple selection only (in single selection, selecting a range selects `last`).
func TableSelectRange(table ID, first int, last int, selected int) {
	C.Rtable_select_range(C.Rid(table), C.int(first), C.int(last), C.int(selected))
}

// TableSelectAll: Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes.
func TableSelectAll(table ID) {
	C.Rtable_select_all(C.Rid(table))
}

func TableClearSelection(table ID) {
	C.Rtable_clear_selection(C.Rid(table))
}

func TableGetSelectionCount(table ID) int {
	return int(C.Rtable_get_selection_count(C.Rid(table)))
}

// TableGetSelection: Selected row at index, top to bottom; -1 outside the selection.
func TableGetSelection(table ID, index int) int {
	return int(C.Rtable_get_selection(C.Rid(table), C.int(index)))
}

// TableGetSelectionRangeCount: The selection as runs of consecutive rows, top to bottom: the fast way to go
// through a large selection (select all of a million rows is one range).
func TableGetSelectionRangeCount(table ID) int {
	return int(C.Rtable_get_selection_range_count(C.Rid(table)))
}

// TableGetSelectionRange: The rows first..last (both included) of a range of the selection. Returns: R_FALSE
// outside the ranges.
func TableGetSelectionRange(table ID, index int) (result int, first int, last int) {
	var first_ C.int
	var last_ C.int
	result = int(C.Rtable_get_selection_range(C.Rid(table), C.int(index), &first_, &last_))
	first = int(first_)
	last = int(last_)
	return
}

// TableSetSelected: Replaces the selection with one row. -1 selects nothing, including in multi-select mode.
func TableSetSelected(table ID, row int) {
	C.Rtable_set_selected(C.Rid(table), C.int(row))
}

// TableGetSelected: The selected row (-1: none). In multiple selection, the one selected last, or else the
// first one; the selection changed callback receives it.
func TableGetSelected(table ID) int {
	return int(C.Rtable_get_selected(C.Rid(table)))
}

// TableGetCurrentRow: The row the keyboard is on: the selected row in single selection; in multiple selection
// the row last clicked or reached with the arrows, which Space toggles (it may be unselected). -1: none.
func TableGetCurrentRow(table ID) int {
	return int(C.Rtable_get_current_row(C.Rid(table)))
}

func TableScrollToRow(table ID, row int) {
	C.Rtable_scroll_to_row(C.Rid(table), C.int(row))
}

// TableSort: Sorts by a column (stored rows are moved); -1 shows no sorted column.
func TableSort(table ID, column int, descending int) {
	C.Rtable_sort(C.Rid(table), C.int(column), C.int(descending))
}

func TableGetSortColumn(table ID) int {
	return int(C.Rtable_get_sort_column(C.Rid(table)))
}

func TableIsSortDescending(table ID) int {
	return int(C.Rtable_is_sort_descending(C.Rid(table)))
}

func TableSetHeaderVisible(table ID, visible int) {
	C.Rtable_set_header_visible(C.Rid(table), C.int(visible))
}

func TableSetGridLines(table ID, visible int) {
	C.Rtable_set_grid_lines(C.Rid(table), C.int(visible))
}

// TableSetStriped: Every other row a little darker.
func TableSetStriped(table ID, striped int) {
	C.Rtable_set_striped(C.Rid(table), C.int(striped))
}

// TableSetColumnEditable: R_TRUE: the cells of the column are edited in place by the user (default R_FALSE).
func TableSetColumnEditable(table ID, column int, editable int) {
	C.Rtable_set_column_editable(C.Rid(table), C.int(column), C.int(editable))
}

func TableIsColumnEditable(table ID, column int) int {
	return int(C.Rtable_is_column_editable(C.Rid(table), C.int(column)))
}

// TableEditCell: Opens the editor on a cell, its text selected, as F2 does (the row is selected and scrolled
// into view). Any column can be edited this way, editable or not. Returns: R_TRUE when the editor is open.
func TableEditCell(table ID, row int, column int) int {
	return int(C.Rtable_edit_cell(C.Rid(table), C.int(row), C.int(column)))
}

func TableIsEditing(table ID) int {
	return int(C.Rtable_is_editing(C.Rid(table)))
}

// TableEndEdit: Closes the editor: `commit` R_TRUE keeps the text (through the cell edited callback), R_FALSE
// forgets it. Returns: R_FALSE when the text was refused (the editor then stays open), R_TRUE otherwise.
func TableEndEdit(table ID, commit int) int {
	return int(C.Rtable_end_edit(C.Rid(table), C.int(commit)))
}

// TableSetFrozenColumns: The first `count` columns stay in place when the table scrolls sideways; a thin
// shadow marks where the others pass under them. 0 (the default): every column scrolls.
func TableSetFrozenColumns(table ID, count int) {
	C.Rtable_set_frozen_columns(C.Rid(table), C.int(count))
}

func TableGetFrozenColumns(table ID) int {
	return int(C.Rtable_get_frozen_columns(C.Rid(table)))
}

// TableSetColumnKind: Text (default), check box or progress bar: how the cells of the column are drawn from
// their texts. A check column is made editable (the user toggles it; Rtable_set_column_editable(R_FALSE)
// after this shows it only) and centered. For anything else, a cell color callback and the texts are what the
// table offers: it draws no other widget in its cells.
func TableSetColumnKind(table ID, column int, kind RTableColumnKind) {
	C.Rtable_set_column_kind(C.Rid(table), C.int(column), C.RTableColumnKind(kind))
}

func TableGetColumnKind(table ID, column int) RTableColumnKind {
	return RTableColumnKind(C.Rtable_get_column_kind(C.Rid(table), C.int(column)))
}

// TableIsCellChecked: A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be
// asked.
func TableIsCellChecked(table ID, row int, column int) int {
	return int(C.Rtable_is_cell_checked(C.Rid(table), C.int(row), C.int(column)))
}

// TableSetCellChecked: Stored rows: writes "1" or "0" in the cell (no callback is called).
func TableSetCellChecked(table ID, row int, column int, checked int) {
	C.Rtable_set_cell_checked(C.Rid(table), C.int(row), C.int(column), C.int(checked))
}

// TreeTableAddNode: Adds a node at the end of the children of `parent` (0: the top level), with its cells
// separated by '|' as in Rtable_add_row (NULL: empty). Returns: The number naming the node (> 0), or 0 on
// error.
func TreeTableAddNode(tree_table ID, parent int, cells string) int {
	cells_ := C.CString(cells)
	defer C.free(unsafe.Pointer(cells_))
	return int(C.Rtree_table_add_node(C.Rid(tree_table), C.int(parent), cells_))
}

// TreeTableInsertNode: Adds a node among the children of `parent` at `index` (from 0; -1 or past the end:
// last).
func TreeTableInsertNode(tree_table ID, parent int, index int, cells string) int {
	cells_ := C.CString(cells)
	defer C.free(unsafe.Pointer(cells_))
	return int(C.Rtree_table_insert_node(C.Rid(tree_table), C.int(parent), C.int(index), cells_))
}

// TreeTableRemoveNode: Removes a node and every node under it.
func TreeTableRemoveNode(tree_table ID, node int) {
	C.Rtree_table_remove_node(C.Rid(tree_table), C.int(node))
}

// TreeTableMoveNode: Moves a node, with its subtree, among the children of `parent` at `index` (-1: last). A
// node cannot go under itself. Returns: R_TRUE when moved.
func TreeTableMoveNode(tree_table ID, node int, parent int, index int) int {
	return int(C.Rtree_table_move_node(C.Rid(tree_table), C.int(node), C.int(parent), C.int(index)))
}

// TreeTableIsNodeValid: R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded
// or shown.
func TreeTableIsNodeValid(tree_table ID, node int) int {
	return int(C.Rtree_table_is_node_valid(C.Rid(tree_table), C.int(node)))
}

// TreeTableGetNodeCount: Stored nodes, shown or not (the root not counted).
func TreeTableGetNodeCount(tree_table ID) int {
	return int(C.Rtree_table_get_node_count(C.Rid(tree_table)))
}

// TreeTableGetParent: The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or
// shown.
func TreeTableGetParent(tree_table ID, node int) int {
	return int(C.Rtree_table_get_parent(C.Rid(tree_table), C.int(node)))
}

// TreeTableGetChildCount: Children of a node (0: the top-level nodes). Virtual: asks the application.
func TreeTableGetChildCount(tree_table ID, node int) int {
	return int(C.Rtree_table_get_child_count(C.Rid(tree_table), C.int(node)))
}

// TreeTableGetChild: The child of a node at `index`, or 0. Virtual: asks the application.
func TreeTableGetChild(tree_table ID, node int, index int) int {
	return int(C.Rtree_table_get_child(C.Rid(tree_table), C.int(node), C.int(index)))
}

// TreeTableGetDepth: Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown.
func TreeTableGetDepth(tree_table ID, node int) int {
	return int(C.Rtree_table_get_depth(C.Rid(tree_table), C.int(node)))
}

// TreeTableSetNodeCell: The text of a cell of a stored node, shown or not.
func TreeTableSetNodeCell(tree_table ID, node int, column int, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtree_table_set_node_cell(C.Rid(tree_table), C.int(node), C.int(column), text_)
}

// TreeTableGetNodeCell: The text of a cell of a node (virtual: asks the application). "" for none.
func TreeTableGetNodeCell(tree_table ID, node int, column int) string {
	return C.GoString(C.Rtree_table_get_node_cell(C.Rid(tree_table), C.int(node), C.int(column)))
}

// TreeTableSetNodeIcon: An icon before the text of the first column (Ricon_get("folder"), any texture),
// R_INVALID_ID for none.
func TreeTableSetNodeIcon(tree_table ID, node int, texture ID) {
	C.Rtree_table_set_node_icon(C.Rid(tree_table), C.int(node), C.Rid(texture))
}

func TreeTableGetNodeIcon(tree_table ID, node int) ID {
	return ID(C.Rtree_table_get_node_icon(C.Rid(tree_table), C.int(node)))
}

// TreeTableSetNodeHasChildren: A stored node shows a chevron before it has children (HasChildren="true"):
// opening it calls the expanded callback, where the application adds them (now, or later when they are
// loaded).
func TreeTableSetNodeHasChildren(tree_table ID, node int, has_children int) {
	C.Rtree_table_set_node_has_children(C.Rid(tree_table), C.int(node), C.int(has_children))
}

// TreeTableSetExpanded: Opens or closes a node (a node inside a closed one keeps the state it is given).
func TreeTableSetExpanded(tree_table ID, node int, expanded int) {
	C.Rtree_table_set_expanded(C.Rid(tree_table), C.int(node), C.int(expanded))
}

func TreeTableIsExpanded(tree_table ID, node int) int {
	return int(C.Rtree_table_is_expanded(C.Rid(tree_table), C.int(node)))
}

// TreeTableExpandAll: Opens a node and every node under it (0: the whole tree). Virtual: asks for every node
// under it.
func TreeTableExpandAll(tree_table ID, node int) {
	C.Rtree_table_expand_all(C.Rid(tree_table), C.int(node))
}

// TreeTableCollapseAll: Closes a node and every node under it (0: the whole tree).
func TreeTableCollapseAll(tree_table ID, node int) {
	C.Rtree_table_collapse_all(C.Rid(tree_table), C.int(node))
}

// TreeTableGetRowNode: The node shown at a row, 0 for none.
func TreeTableGetRowNode(tree_table ID, row int) int {
	return int(C.Rtree_table_get_row_node(C.Rid(tree_table), C.int(row)))
}

// TreeTableGetNodeRow: The row a node is shown at, -1 when it is inside a closed node (or does not exist).
func TreeTableGetNodeRow(tree_table ID, node int) int {
	return int(C.Rtree_table_get_node_row(C.Rid(tree_table), C.int(node)))
}

// TreeTableRevealNode: Opens the parents of a stored node and scrolls to it.
func TreeTableRevealNode(tree_table ID, node int) {
	C.Rtree_table_reveal_node(C.Rid(tree_table), C.int(node))
}

// TreeTableSelectNode: Reveals a node and makes it the selection (0: none); the selection callback is not
// called.
func TreeTableSelectNode(tree_table ID, node int) {
	C.Rtree_table_select_node(C.Rid(tree_table), C.int(node))
}

// TreeTableGetSelectedNode: The node of the selected row (the last one clicked in multiple selection), 0 for
// none.
func TreeTableGetSelectedNode(tree_table ID) int {
	return int(C.Rtree_table_get_selected_node(C.Rid(tree_table)))
}

// TreeTableRefresh: Virtual tree: the children of `node` changed (0: anything, after a sort for instance).
// Their counts are asked again; the nodes that were open stay open, found again by their numbers.
func TreeTableRefresh(tree_table ID, node int) {
	C.Rtree_table_refresh(C.Rid(tree_table), C.int(node))
}

// TreeTableSetGuideLines: Vertical lines that join the children of a node (GuideLines="true").
func TreeTableSetGuideLines(tree_table ID, visible int) {
	C.Rtree_table_set_guide_lines(C.Rid(tree_table), C.int(visible))
}

func TreeTableGetGuideLines(tree_table ID) int {
	return int(C.Rtree_table_get_guide_lines(C.Rid(tree_table)))
}

// TreeTableSetTypeSearch: Typing the first letters of a name goes to it (TypeSearch, on by default).
func TreeTableSetTypeSearch(tree_table ID, enabled int) {
	C.Rtree_table_set_type_search(C.Rid(tree_table), C.int(enabled))
}

// DatePickerSetDate: Sets the date (today when the picker is created). An invalid date is refused.
func DatePickerSetDate(date_picker ID, year int, month int, day int) {
	C.Rdate_picker_set_date(C.Rid(date_picker), C.int(year), C.int(month), C.int(day))
}

func DatePickerGetDate(date_picker ID) (year int, month int, day int) {
	var year_ C.int
	var month_ C.int
	var day_ C.int
	C.Rdate_picker_get_date(C.Rid(date_picker), &year_, &month_, &day_)
	year = int(year_)
	month = int(month_)
	day = int(day_)
	return
}

// DatePickerSetRange: The earliest and the latest dates that can be chosen; 0 for year leaves that side open.
func DatePickerSetRange(date_picker ID, min_year int, min_month int, min_day int, max_year int, max_month int, max_day int) {
	C.Rdate_picker_set_range(C.Rid(date_picker), C.int(min_year), C.int(min_month), C.int(min_day), C.int(max_year), C.int(max_month), C.int(max_day))
}

// DatePickerSetFirstDayOfWeek: 0 = Sunday (default), 1 = Monday...
func DatePickerSetFirstDayOfWeek(date_picker ID, day int) {
	C.Rdate_picker_set_first_day_of_week(C.Rid(date_picker), C.int(day))
}

// DatePickerSetFormat: How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name of the month), MMM
// (its first three letters), dddd (the name of the day), ddd; anything else is kept. Default "YYYY-MM-DD"; "D
// MMMM YYYY" gives "3 November 2026".
func DatePickerSetFormat(date_picker ID, format string) {
	format_ := C.CString(format)
	defer C.free(unsafe.Pointer(format_))
	C.Rdate_picker_set_format(C.Rid(date_picker), format_)
}

// DatePickerGetText: The date as the field shows it (valid until the next call).
func DatePickerGetText(date_picker ID) string {
	return C.GoString(C.Rdate_picker_get_text(C.Rid(date_picker)))
}

// DatePickerSetOpen: Opens or closes the calendar.
func DatePickerSetOpen(date_picker ID, open int) {
	C.Rdate_picker_set_open(C.Rid(date_picker), C.int(open))
}

func DatePickerIsOpen(date_picker ID) int {
	return int(C.Rdate_picker_is_open(C.Rid(date_picker)))
}

// DatePickerSetTimeZone: The time zone of the date, for the instants below; NULL or "" (default): the zone of
// the system. TimeZone="..." in XML.
func DatePickerSetTimeZone(date_picker ID, zone string) {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	C.Rdate_picker_set_time_zone(C.Rid(date_picker), zone_)
}

func DatePickerGetTimeZone(date_picker ID) string {
	return C.GoString(C.Rdate_picker_get_time_zone(C.Rid(date_picker)))
}

// DatePickerSetInstant: Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker.
func DatePickerSetInstant(date_picker ID, utc float64) {
	C.Rdate_picker_set_instant(C.Rid(date_picker), C.double(utc))
}

// DatePickerGetInstant: The first instant of the date in the zone: its midnight (or, where the clocks skip
// midnight, the time they go to).
func DatePickerGetInstant(date_picker ID) float64 {
	return float64(C.Rdate_picker_get_instant(C.Rid(date_picker)))
}

// DatePickerSetSelectionMode: One date (default) or a range of two. In the range mode the field shows "first
// – last" in the Format of the picker (the placeholder while there is no range) and the calendar shows two
// months unless Rdate_picker_set_month_count says another number.
func DatePickerSetSelectionMode(date_picker ID, mode RDateSelectionMode) {
	C.Rdate_picker_set_selection_mode(C.Rid(date_picker), C.RDateSelectionMode(mode))
}

func DatePickerGetSelectionMode(date_picker ID) RDateSelectionMode {
	return RDateSelectionMode(C.Rdate_picker_get_selection_mode(C.Rid(date_picker)))
}

// DatePickerSetSelection: Sets the range (no callback is called): the ends are swapped if the first is the
// later, and kept inside the bounds of Rdate_picker_set_range. The date (Rdate_picker_get_date) becomes the
// first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
func DatePickerSetSelection(date_picker ID, start_year int, start_month int, start_day int, end_year int, end_month int, end_day int) {
	C.Rdate_picker_set_selection(C.Rid(date_picker), C.int(start_year), C.int(start_month), C.int(start_day), C.int(end_year), C.int(end_month), C.int(end_day))
}

// DatePickerGetSelection: The range, first and last day included; R_FALSE (and zeros) when there is none. Any
// pointer may be NULL.
func DatePickerGetSelection(date_picker ID) (result int, start_year int, start_month int, start_day int, end_year int, end_month int, end_day int) {
	var start_year_ C.int
	var start_month_ C.int
	var start_day_ C.int
	var end_year_ C.int
	var end_month_ C.int
	var end_day_ C.int
	result = int(C.Rdate_picker_get_selection(C.Rid(date_picker), &start_year_, &start_month_, &start_day_, &end_year_, &end_month_, &end_day_))
	start_year = int(start_year_)
	start_month = int(start_month_)
	start_day = int(start_day_)
	end_year = int(end_year_)
	end_month = int(end_month_)
	end_day = int(end_day_)
	return
}

// DatePickerClearSelection: No range any more: the field shows its placeholder.
func DatePickerClearSelection(date_picker ID) {
	C.Rdate_picker_clear_selection(C.Rid(date_picker))
}

// DatePickerGetSelectionInstants: The range as instants of the time zone of the picker: the first instant of
// the first day, and the first instant of the day after the last one (an end excluded, so that the range
// holds its last day whole). R_FALSE (and zeros) when there is no range.
func DatePickerGetSelectionInstants(date_picker ID) (result int, start_utc float64, end_utc float64) {
	var start_utc_ C.double
	var end_utc_ C.double
	result = int(C.Rdate_picker_get_selection_instants(C.Rid(date_picker), &start_utc_, &end_utc_))
	start_utc = float64(start_utc_)
	end_utc = float64(end_utc_)
	return
}

// DatePickerSetMonthCount: The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1
// for a date. Months="2" in XML.
func DatePickerSetMonthCount(date_picker ID, months int) {
	C.Rdate_picker_set_month_count(C.Rid(date_picker), C.int(months))
}

// DatePickerGetMonthCount: The months the calendar shows (the default resolved).
func DatePickerGetMonthCount(date_picker ID) int {
	return int(C.Rdate_picker_get_month_count(C.Rid(date_picker)))
}

// DatePickerSetSelectionLimits: The fewest and the most days a range chosen by the user can have, both ends
// counted (2 days = 1 night); 0: no limit. The days that would break them cannot be clicked as the second
// end. MinDays, MaxDays in XML.
func DatePickerSetSelectionLimits(date_picker ID, min_days int, max_days int) {
	C.Rdate_picker_set_selection_limits(C.Rid(date_picker), C.int(min_days), C.int(max_days))
}

// DatePickerSetPlaceholder: Shown, dimmed, while a range picker has no range; NULL: "Start date – End date"
// (Raven.DateRangePlaceholder).
func DatePickerSetPlaceholder(date_picker ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rdate_picker_set_placeholder(C.Rid(date_picker), text_)
}

// DatePickerAddPreset: Adds a preset to the column at the left of the calendar: a click chooses its range at
// once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth" in XML adds those computed from
// the day they are used (their names: Raven.DatePresetToday...).
func DatePickerAddPreset(date_picker ID, label string, start_year int, start_month int, start_day int, end_year int, end_month int, end_day int) {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	C.Rdate_picker_add_preset(C.Rid(date_picker), label_, C.int(start_year), C.int(start_month), C.int(start_day), C.int(end_year), C.int(end_month), C.int(end_day))
}

func DatePickerClearPresets(date_picker ID) {
	C.Rdate_picker_clear_presets(C.Rid(date_picker))
}

func DatePickerGetPresetCount(date_picker ID) int {
	return int(C.Rdate_picker_get_preset_count(C.Rid(date_picker)))
}

func TimePickerSetTime(time_picker ID, hour int, minute int, second int) {
	C.Rtime_picker_set_time(C.Rid(time_picker), C.int(hour), C.int(minute), C.int(second))
}

func TimePickerGetTime(time_picker ID) (hour int, minute int, second int) {
	var hour_ C.int
	var minute_ C.int
	var second_ C.int
	C.Rtime_picker_get_time(C.Rid(time_picker), &hour_, &minute_, &second_)
	hour = int(hour_)
	minute = int(minute_)
	second = int(second_)
	return
}

func TimePickerSetSecondsVisible(time_picker ID, visible int) {
	C.Rtime_picker_set_seconds_visible(C.Rid(time_picker), C.int(visible))
}

// TimePickerSetMinuteStep: Step of the minutes for the arrows and the wheel (default 1).
func TimePickerSetMinuteStep(time_picker ID, step int) {
	C.Rtime_picker_set_minute_step(C.Rid(time_picker), C.int(step))
}

// TimePickerSetClock: 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale.
// Clock="Auto|12|24" in XML.
func TimePickerSetClock(time_picker ID, clock RClock) {
	C.Rtime_picker_set_clock(C.Rid(time_picker), C.RClock(clock))
}

func TimePickerGetClock(time_picker ID) RClock {
	return RClock(C.Rtime_picker_get_clock(C.Rid(time_picker)))
}

// TimePickerGetText: The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown
// (valid until the next call).
func TimePickerGetText(time_picker ID) string {
	return C.GoString(C.Rtime_picker_get_text(C.Rid(time_picker)))
}

// TimePickerSetTimeZone: The time zone of the time ("America/New_York", see Rtimezone_is_valid); NULL or ""
// (default): the zone of the system. An unknown zone is refused. TimeZone="..." in XML.
func TimePickerSetTimeZone(time_picker ID, zone string) {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	C.Rtime_picker_set_time_zone(C.Rid(time_picker), zone_)
}

// TimePickerGetTimeZone: The zone set, "" for none.
func TimePickerGetTimeZone(time_picker ID) string {
	return C.GoString(C.Rtime_picker_get_time_zone(C.Rid(time_picker)))
}

// TimePickerSetTimeZoneVisible: Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true"
// in XML.
func TimePickerSetTimeZoneVisible(time_picker ID, visible int) {
	C.Rtime_picker_set_time_zone_visible(C.Rid(time_picker), C.int(visible))
}

// TimePickerSetDate: The day of the time, for its zone (month 1 to 12); year 0: today (default).
// Date="YYYY-MM-DD" in XML.
func TimePickerSetDate(time_picker ID, year int, month int, day int) {
	C.Rtime_picker_set_date(C.Rid(time_picker), C.int(year), C.int(month), C.int(day))
}

func TimePickerGetDate(time_picker ID) (year int, month int, day int) {
	var year_ C.int
	var month_ C.int
	var day_ C.int
	C.Rtime_picker_get_date(C.Rid(time_picker), &year_, &month_, &day_)
	year = int(year_)
	month = int(month_)
	day = int(day_)
	return
}

// TimePickerSetInstant: Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its
// time.
func TimePickerSetInstant(time_picker ID, utc float64) {
	C.Rtime_picker_set_instant(C.Rid(time_picker), C.double(utc))
}

// TimePickerGetInstant: The instant the day and the time are in the zone. A time the clocks skipped is moved
// forward, a time they repeated is the first (see Rtimezone_from_local).
func TimePickerGetInstant(time_picker ID) float64 {
	return float64(C.Rtime_picker_get_instant(C.Rid(time_picker)))
}

// ToastShow: Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now.
func ToastShow(toast ID, text string, seconds float64) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtoast_show(C.Rid(toast), text_, C.double(seconds))
}

// ToastShowKind: Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is).
func ToastShowKind(toast ID, text string, kind RToastKind, seconds float64) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtoast_show_kind(C.Rid(toast), text_, C.RToastKind(kind), C.double(seconds))
}

// ToastHide: Hides the newest message shown; the next one waiting comes.
func ToastHide(toast ID) {
	C.Rtoast_hide(C.Rid(toast))
}

// ToastClear: Hides every message, and forgets those waiting.
func ToastClear(toast ID) {
	C.Rtoast_clear(C.Rid(toast))
}

func ToastIsShown(toast ID) int {
	return int(C.Rtoast_is_shown(C.Rid(toast)))
}

// ToastGetCount: Returns: The messages shown and waiting.
func ToastGetCount(toast ID) int {
	return int(C.Rtoast_get_count(C.Rid(toast)))
}

// ToastGetText: Returns: The newest message shown (the last one, once hidden; the clicked one in the action
// callback).
func ToastGetText(toast ID) string {
	return C.GoString(C.Rtoast_get_text(C.Rid(toast)))
}

func ToastSetQueue(toast ID, queue RToastQueue) {
	C.Rtoast_set_queue(C.Rid(toast), C.RToastQueue(queue))
}

func ToastGetQueue(toast ID) RToastQueue {
	return RToastQueue(C.Rtoast_get_queue(C.Rid(toast)))
}

// ToastSetMaxVisible: How many messages a R_TOAST_STACK shows at once (default 3).
func ToastSetMaxVisible(toast ID, count int) {
	C.Rtoast_set_max_visible(C.Rid(toast), C.int(count))
}

// ToastSetKind: The kind of the next messages (and of the message shown, with R_TOAST_REPLACE).
func ToastSetKind(toast ID, kind RToastKind) {
	C.Rtoast_set_kind(C.Rid(toast), C.RToastKind(kind))
}

// ToastSetActionText: A button at the end of the next messages ("Undo"); NULL or "" removes it.
func ToastSetActionText(toast ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtoast_set_action_text(C.Rid(toast), text_)
}

// BreadcrumbSetItems: Replaces the items: their texts separated by '|'.
func BreadcrumbSetItems(breadcrumb ID, items string) {
	items_ := C.CString(items)
	defer C.free(unsafe.Pointer(items_))
	C.Rbreadcrumb_set_items(C.Rid(breadcrumb), items_)
}

// BreadcrumbAddItem: Returns: The index of the new item, at the end.
func BreadcrumbAddItem(breadcrumb ID, text string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return int(C.Rbreadcrumb_add_item(C.Rid(breadcrumb), text_))
}

// BreadcrumbTruncate: Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item
// clicked.
func BreadcrumbTruncate(breadcrumb ID, count int) {
	C.Rbreadcrumb_truncate(C.Rid(breadcrumb), C.int(count))
}

func BreadcrumbGetItemCount(breadcrumb ID) int {
	return int(C.Rbreadcrumb_get_item_count(C.Rid(breadcrumb)))
}

func BreadcrumbGetItemText(breadcrumb ID, index int) string {
	return C.GoString(C.Rbreadcrumb_get_item_text(C.Rid(breadcrumb), C.int(index)))
}

// RatingSetValue: The score, from 0 to the number of stars.
func RatingSetValue(rating ID, value float32) {
	C.Rrating_set_value(C.Rid(rating), C.float(value))
}

func RatingGetValue(rating ID) float32 {
	return float32(C.Rrating_get_value(C.Rid(rating)))
}

// RatingSetMax: Number of stars (default 5, at most 20).
func RatingSetMax(rating ID, max int) {
	C.Rrating_set_max(C.Rid(rating), C.int(max))
}

func RatingGetMax(rating ID) int {
	return int(C.Rrating_get_max(C.Rid(rating)))
}

// RatingSetAllowHalf: Half stars can be chosen (a whole star by default).
func RatingSetAllowHalf(rating ID, allow int) {
	C.Rrating_set_allow_half(C.Rid(rating), C.int(allow))
}

// RatingSetReadOnly: Shown only, the user cannot change it.
func RatingSetReadOnly(rating ID, read_only int) {
	C.Rrating_set_read_only(C.Rid(rating), C.int(read_only))
}

// RatingSetStarSize: Size of a star (default 18).
func RatingSetStarSize(rating ID, size float32) {
	C.Rrating_set_star_size(C.Rid(rating), C.float(size))
}

func PaginationSetPageCount(pagination ID, count int) {
	C.Rpagination_set_page_count(C.Rid(pagination), C.int(count))
}

func PaginationGetPageCount(pagination ID) int {
	return int(C.Rpagination_get_page_count(C.Rid(pagination)))
}

func PaginationSetPage(pagination ID, page int) {
	C.Rpagination_set_page(C.Rid(pagination), C.int(page))
}

func PaginationGetPage(pagination ID) int {
	return int(C.Rpagination_get_page(C.Rid(pagination)))
}

// PaginationSetSiblings: Page numbers shown around the current one (default 1).
func PaginationSetSiblings(pagination ID, siblings int) {
	C.Rpagination_set_siblings(C.Rid(pagination), C.int(siblings))
}

func PlotSetTitle(plot ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rplot_set_title(C.Rid(plot), title_)
}

func PlotGetTitle(plot ID) string {
	return C.GoString(C.Rplot_get_title(C.Rid(plot)))
}

// PlotAddSeries: Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index.
func PlotAddSeries(plot ID, name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rplot_add_series(C.Rid(plot), name_))
}

func PlotRemoveSeries(plot ID, series int) {
	C.Rplot_remove_series(C.Rid(plot), C.int(series))
}

// PlotClear: Removes every series and every drag line.
func PlotClear(plot ID) {
	C.Rplot_clear(C.Rid(plot))
}

func PlotGetSeriesCount(plot ID) int {
	return int(C.Rplot_get_series_count(C.Rid(plot)))
}

func PlotSetSeriesName(plot ID, series int, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rplot_set_series_name(C.Rid(plot), C.int(series), name_)
}

func PlotGetSeriesName(plot ID, series int) string {
	return C.GoString(C.Rplot_get_series_name(C.Rid(plot), C.int(series)))
}

// PlotSetSeriesData: Replaces the points of a series with `count` points, copied. x The X of the points, or
// NULL: 0, 1, 2... y The Y of the points. NaN leaves a gap in the line.
func PlotSetSeriesData(plot ID, series int, x []float64, y []float64, count int) {
	var x_ *C.double
	if len(x) > 0 {
		x_ = (*C.double)(unsafe.Pointer(&x[0]))
	}
	var y_ *C.double
	if len(y) > 0 {
		y_ = (*C.double)(unsafe.Pointer(&y[0]))
	}
	C.Rplot_set_series_data(C.Rid(plot), C.int(series), x_, y_, C.int(count))
}

// PlotAppendSeriesData: Adds points after those of a series (x NULL: numbered after the last one).
func PlotAppendSeriesData(plot ID, series int, x []float64, y []float64, count int) {
	var x_ *C.double
	if len(x) > 0 {
		x_ = (*C.double)(unsafe.Pointer(&x[0]))
	}
	var y_ *C.double
	if len(y) > 0 {
		y_ = (*C.double)(unsafe.Pointer(&y[0]))
	}
	C.Rplot_append_series_data(C.Rid(plot), C.int(series), x_, y_, C.int(count))
}

// PlotAddPoint: Adds one point after those of a series.
func PlotAddPoint(plot ID, series int, x float64, y float64) {
	C.Rplot_add_point(C.Rid(plot), C.int(series), C.double(x), C.double(y))
}

func PlotClearSeriesData(plot ID, series int) {
	C.Rplot_clear_series_data(C.Rid(plot), C.int(series))
}

func PlotGetPointCount(plot ID, series int) int {
	return int(C.Rplot_get_point_count(C.Rid(plot), C.int(series)))
}

// PlotGetPoint: One point of a series. Returns R_FALSE when there is no such point.
func PlotGetPoint(plot ID, series int, index int) (result int, x float64, y float64) {
	var x_ C.double
	var y_ C.double
	result = int(C.Rplot_get_point(C.Rid(plot), C.int(series), C.int(index), &x_, &y_))
	x = float64(x_)
	y = float64(y_)
	return
}

// PlotSetSeriesMaxPoints: Keeps only the last `max` points of a series, for data that streams in (0: all of
// them, the default).
func PlotSetSeriesMaxPoints(plot ID, series int, max int) {
	C.Rplot_set_series_max_points(C.Rid(plot), C.int(series), C.int(max))
}

// PlotSetSeriesColor: The color of a series (by default the next one of a palette of ten).
func PlotSetSeriesColor(plot ID, series int, r float32, g float32, b float32, a float32) {
	C.Rplot_set_series_color(C.Rid(plot), C.int(series), C.float(r), C.float(g), C.float(b), C.float(a))
}

// PlotSetSeriesLine: How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width).
func PlotSetSeriesLine(plot ID, series int, line RPlotLine, width float32) {
	C.Rplot_set_series_line(C.Rid(plot), C.int(series), C.RPlotLine(line), C.float(width))
}

// PlotSetSeriesMarker: The mark on each point and its radius (default none, 4; size 0 keeps the size).
func PlotSetSeriesMarker(plot ID, series int, marker RPlotMarker, size float32) {
	C.Rplot_set_series_marker(C.Rid(plot), C.int(series), C.RPlotMarker(marker), C.float(size))
}

// PlotSetSeriesMarkerFilled: Filled markers (the default) or only their outline.
func PlotSetSeriesMarkerFilled(plot ID, series int, filled int) {
	C.Rplot_set_series_marker_filled(C.Rid(plot), C.int(series), C.int(filled))
}

// PlotSetSeriesStep: Draws the line in steps: along at the height of a point, then up or down to the next.
func PlotSetSeriesStep(plot ID, series int, step int) {
	C.Rplot_set_series_step(C.Rid(plot), C.int(series), C.int(step))
}

// PlotSetSeriesFill: Shades the area between the line and zero, at this opacity (0: none, the default).
func PlotSetSeriesFill(plot ID, series int, opacity float32) {
	C.Rplot_set_series_fill(C.Rid(plot), C.int(series), C.float(opacity))
}

// PlotSetSeriesAxes: The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2.
func PlotSetSeriesAxes(plot ID, series int, x_axis RPlotAxis, y_axis RPlotAxis) {
	C.Rplot_set_series_axes(C.Rid(plot), C.int(series), C.RPlotAxis(x_axis), C.RPlotAxis(y_axis))
}

// PlotSetSeriesVisible: Shows or hides a series (the user does it with a click on its name in the legend).
func PlotSetSeriesVisible(plot ID, series int, visible int) {
	C.Rplot_set_series_visible(C.Rid(plot), C.int(series), C.int(visible))
}

func PlotIsSeriesVisible(plot ID, series int) int {
	return int(C.Rplot_is_series_visible(C.Rid(plot), C.int(series)))
}

// PlotSetAxisLabel: The name written along an axis.
func PlotSetAxisLabel(plot ID, axis RPlotAxis, label string) {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	C.Rplot_set_axis_label(C.Rid(plot), C.RPlotAxis(axis), label_)
}

func PlotGetAxisLabel(plot ID, axis RPlotAxis) string {
	return C.GoString(C.Rplot_get_axis_label(C.Rid(plot), C.RPlotAxis(axis)))
}

func PlotSetAxisScale(plot ID, axis RPlotAxis, scale RPlotScale) {
	C.Rplot_set_axis_scale(C.Rid(plot), C.RPlotAxis(axis), C.RPlotScale(scale))
}

func PlotGetAxisScale(plot ID, axis RPlotAxis) RPlotScale {
	return RPlotScale(C.Rplot_get_axis_scale(C.Rid(plot), C.RPlotAxis(axis)))
}

// PlotSetAxisLinearThreshold: R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default
// 1).
func PlotSetAxisLinearThreshold(plot ID, axis RPlotAxis, threshold float64) {
	C.Rplot_set_axis_linear_threshold(C.Rid(plot), C.RPlotAxis(axis), C.double(threshold))
}

// PlotSetAxisRange: Shows this range of an axis; the axis then stops following the data.
func PlotSetAxisRange(plot ID, axis RPlotAxis, min float64, max float64) {
	C.Rplot_set_axis_range(C.Rid(plot), C.RPlotAxis(axis), C.double(min), C.double(max))
}

// PlotGetAxisRange: The range an axis shows now (after the user moved or zoomed it).
func PlotGetAxisRange(plot ID, axis RPlotAxis) (min float64, max float64) {
	var min_ C.double
	var max_ C.double
	C.Rplot_get_axis_range(C.Rid(plot), C.RPlotAxis(axis), &min_, &max_)
	min = float64(min_)
	max = float64(max_)
	return
}

// PlotSetAxisAutoFit: The axis is fitted to the data whenever it changes (the default, until the view is
// moved; a double click turns it on again).
func PlotSetAxisAutoFit(plot ID, axis RPlotAxis, auto_fit int) {
	C.Rplot_set_axis_auto_fit(C.Rid(plot), C.RPlotAxis(axis), C.int(auto_fit))
}

func PlotIsAxisAutoFit(plot ID, axis RPlotAxis) int {
	return int(C.Rplot_is_axis_auto_fit(C.Rid(plot), C.RPlotAxis(axis)))
}

// PlotSetAxisFormat: How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"),
// NULL: chosen from the ticks.
func PlotSetAxisFormat(plot ID, axis RPlotAxis, format string) {
	format_ := C.CString(format)
	defer C.free(unsafe.Pointer(format_))
	C.Rplot_set_axis_format(C.Rid(plot), C.RPlotAxis(axis), format_)
}

// PlotSetAxisVisible: 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something
// uses them (the default).
func PlotSetAxisVisible(plot ID, axis RPlotAxis, visible int) {
	C.Rplot_set_axis_visible(C.Rid(plot), C.RPlotAxis(axis), C.int(visible))
}

// PlotSetAxisGrid: Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y).
func PlotSetAxisGrid(plot ID, axis RPlotAxis, grid int) {
	C.Rplot_set_axis_grid(C.Rid(plot), C.RPlotAxis(axis), C.int(grid))
}

// PlotSetAxisInverted: The values grow the other way (to the left, or down).
func PlotSetAxisInverted(plot ID, axis RPlotAxis, inverted int) {
	C.Rplot_set_axis_inverted(C.Rid(plot), C.RPlotAxis(axis), C.int(inverted))
}

// PlotSetAxisLocked: The user cannot move or zoom this axis (the application still can).
func PlotSetAxisLocked(plot ID, axis RPlotAxis, locked int) {
	C.Rplot_set_axis_locked(C.Rid(plot), C.RPlotAxis(axis), C.int(locked))
}

// PlotFit: Fits every axis that is not locked to the data, and has them follow it again (what a double click
// does).
func PlotFit(plot ID) {
	C.Rplot_fit(C.Rid(plot))
}

// PlotSetLegend: Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT).
func PlotSetLegend(plot ID, legend RPlotLegend) {
	C.Rplot_set_legend(C.Rid(plot), C.RPlotLegend(legend))
}

// PlotSetCrosshair: Lines across the data through the pointer.
func PlotSetCrosshair(plot ID, crosshair int) {
	C.Rplot_set_crosshair(C.Rid(plot), C.int(crosshair))
}

// PlotSetMouseText: The coordinates of the pointer in a corner of the data (on by default).
func PlotSetMouseText(plot ID, shown int) {
	C.Rplot_set_mouse_text(C.Rid(plot), C.int(shown))
}

// PlotSetTooltips: The values of the point under the pointer, written next to it (on by default).
func PlotSetTooltips(plot ID, shown int) {
	C.Rplot_set_tooltips(C.Rid(plot), C.int(shown))
}

// PlotGetMousePosition: Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it
// is over the data.
func PlotGetMousePosition(plot ID) (result int, x float64, y float64) {
	var x_ C.double
	var y_ C.double
	result = int(C.Rplot_get_mouse_position(C.Rid(plot), &x_, &y_))
	x = float64(x_)
	y = float64(y_)
	return
}

// PlotDataToPoint: Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its
// corner.
func PlotDataToPoint(plot ID, x float64, y float64) (point_x float32, point_y float32) {
	var point_x_ C.float
	var point_y_ C.float
	C.Rplot_data_to_point(C.Rid(plot), C.double(x), C.double(y), &point_x_, &point_y_)
	point_x = float32(point_x_)
	point_y = float32(point_y_)
	return
}

// PlotPointToData: The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner.
func PlotPointToData(plot ID, point_x float32, point_y float32) (x float64, y float64) {
	var x_ C.double
	var y_ C.double
	C.Rplot_point_to_data(C.Rid(plot), C.float(point_x), C.float(point_y), &x_, &y_)
	x = float64(x_)
	y = float64(y_)
	return
}

// PlotAddDragLine: Adds a line across the data that the user drags: vertical at an X (axis R_PLOT_X or
// R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2). Its value is written on it, after `label` (may be
// NULL). Returns its index.
func PlotAddDragLine(plot ID, axis RPlotAxis, value float64, label string) int {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	return int(C.Rplot_add_drag_line(C.Rid(plot), C.RPlotAxis(axis), C.double(value), label_))
}

func PlotRemoveDragLine(plot ID, line int) {
	C.Rplot_remove_drag_line(C.Rid(plot), C.int(line))
}

func PlotGetDragLineCount(plot ID) int {
	return int(C.Rplot_get_drag_line_count(C.Rid(plot)))
}

func PlotSetDragLineValue(plot ID, line int, value float64) {
	C.Rplot_set_drag_line_value(C.Rid(plot), C.int(line), C.double(value))
}

func PlotGetDragLineValue(plot ID, line int) float64 {
	return float64(C.Rplot_get_drag_line_value(C.Rid(plot), C.int(line)))
}

// PlotSetDragLineColor: The color of a drag line (by default the accent of the theme).
func PlotSetDragLineColor(plot ID, line int, r float32, g float32, b float32, a float32) {
	C.Rplot_set_drag_line_color(C.Rid(plot), C.int(line), C.float(r), C.float(g), C.float(b), C.float(a))
}

// ChartCreate: A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie).
func ChartCreate(kind RChartKind) ID {
	return ID(C.Rchart_create(C.RChartKind(kind)))
}

func ChartSetKind(chart ID, kind RChartKind) {
	C.Rchart_set_kind(C.Rid(chart), C.RChartKind(kind))
}

func ChartGetKind(chart ID) RChartKind {
	return RChartKind(C.Rchart_get_kind(C.Rid(chart)))
}

// ChartSetTitle: The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only
// tells it to screen readers).
func ChartSetTitle(chart ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rchart_set_title(C.Rid(chart), title_)
}

func ChartGetTitle(chart ID) string {
	return C.GoString(C.Rchart_get_title(C.Rid(chart)))
}

// ChartSetFormat: How the values are written (the gauge, the middle of a donut, what the pointer shows): a
// printf format for one double with its unit, "%.0f%%", "$%.2f". NULL: whole numbers as they are, others with
// up to two decimals.
func ChartSetFormat(chart ID, format string) {
	format_ := C.CString(format)
	defer C.free(unsafe.Pointer(format_))
	C.Rchart_set_format(C.Rid(chart), format_)
}

// ChartSetColor: The color of the arc of a gauge outside any band, and of the line of a sparkline (default:
// the accent).
func ChartSetColor(chart ID, r float32, g float32, b float32, a float32) {
	C.Rchart_set_color(C.Rid(chart), C.float(r), C.float(g), C.float(b), C.float(a))
}

// ChartSetLegend: The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown
// by default).
func ChartSetLegend(chart ID, shown int) {
	C.Rchart_set_legend(C.Rid(chart), C.int(shown))
}

// ChartClear: Removes the slices, the bands, the grid and the values.
func ChartClear(chart ID) {
	C.Rchart_clear(C.Rid(chart))
}

// ChartGetHovered: What is under the pointer: a slice, a point of a sparkline, or a cell of a heatmap as row
// * columns + column; -1 for nothing.
func ChartGetHovered(chart ID) int {
	return int(C.Rchart_get_hovered(C.Rid(chart)))
}

// ChartAddSlice: Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid.
func ChartAddSlice(chart ID, label string, value float64) int {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	return int(C.Rchart_add_slice(C.Rid(chart), label_, C.double(value)))
}

func ChartRemoveSlice(chart ID, slice int) {
	C.Rchart_remove_slice(C.Rid(chart), C.int(slice))
}

func ChartGetSliceCount(chart ID) int {
	return int(C.Rchart_get_slice_count(C.Rid(chart)))
}

func ChartSetSliceValue(chart ID, slice int, value float64) {
	C.Rchart_set_slice_value(C.Rid(chart), C.int(slice), C.double(value))
}

func ChartGetSliceValue(chart ID, slice int) float64 {
	return float64(C.Rchart_get_slice_value(C.Rid(chart), C.int(slice)))
}

func ChartSetSliceLabel(chart ID, slice int, label string) {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	C.Rchart_set_slice_label(C.Rid(chart), C.int(slice), label_)
}

func ChartGetSliceLabel(chart ID, slice int) string {
	return C.GoString(C.Rchart_get_slice_label(C.Rid(chart), C.int(slice)))
}

// ChartSetSliceColor: The color of a slice; an alpha of 0 gives it back its color of the palette.
func ChartSetSliceColor(chart ID, slice int, r float32, g float32, b float32, a float32) {
	C.Rchart_set_slice_color(C.Rid(chart), C.int(slice), C.float(r), C.float(g), C.float(b), C.float(a))
}

// ChartGetTotal: The sum of the values of the slices.
func ChartGetTotal(chart ID) float64 {
	return float64(C.Rchart_get_total(C.Rid(chart)))
}

// ChartSetSelected: The slice lifted as selected, or -1 for none (the user selects one with a click).
func ChartSetSelected(chart ID, slice int) {
	C.Rchart_set_selected(C.Rid(chart), C.int(slice))
}

func ChartGetSelected(chart ID) int {
	return int(C.Rchart_get_selected(C.Rid(chart)))
}

// ChartSetHole: The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62).
func ChartSetHole(chart ID, ratio float32) {
	C.Rchart_set_hole(C.Rid(chart), C.float(ratio))
}

// ChartSetCenterText: What the middle of a donut shows when the pointer is not over a slice: `text` in large
// (NULL or "": the total) over `caption` in small (NULL or "": none).
func ChartSetCenterText(chart ID, text string, caption string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	caption_ := C.CString(caption)
	defer C.free(unsafe.Pointer(caption_))
	C.Rchart_set_center_text(C.Rid(chart), text_, caption_)
}

// ChartSetRange: The range of a gauge (default 0 to 100), and a fixed range for the colors of a heatmap and
// the height of a sparkline, which otherwise follow their values. min == max goes back to these defaults.
func ChartSetRange(chart ID, min float64, max float64) {
	C.Rchart_set_range(C.Rid(chart), C.double(min), C.double(max))
}

// ChartGetRange: The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline).
func ChartGetRange(chart ID) (min float64, max float64) {
	var min_ C.double
	var max_ C.double
	C.Rchart_get_range(C.Rid(chart), &min_, &max_)
	min = float64(min_)
	max = float64(max_)
	return
}

// ChartSetValue: The value of a gauge, kept within its range when drawn.
func ChartSetValue(chart ID, value float64) {
	C.Rchart_set_value(C.Rid(chart), C.double(value))
}

func ChartGetValue(chart ID) float64 {
	return float64(C.Rchart_get_value(C.Rid(chart)))
}

// ChartAddBand: Colors a part of the range of a gauge (an alpha of 0: the success, warning and danger colors
// of the theme, one after the other). The arc takes the color of the band its value is in. Returns the index
// of the band.
func ChartAddBand(chart ID, from float64, to float64, r float32, g float32, b float32, a float32) int {
	return int(C.Rchart_add_band(C.Rid(chart), C.double(from), C.double(to), C.float(r), C.float(g), C.float(b), C.float(a)))
}

func ChartClearBands(chart ID) {
	C.Rchart_clear_bands(C.Rid(chart))
}

func ChartGetBandCount(chart ID) int {
	return int(C.Rchart_get_band_count(C.Rid(chart)))
}

// ChartSetGrid: The cells of a heatmap: `rows` x `columns` values, row after row, copied (NULL: all 0). NaN
// leaves a cell empty.
func ChartSetGrid(chart ID, rows int, columns int, values []float32) {
	var values_ *C.float
	if len(values) > 0 {
		values_ = (*C.float)(unsafe.Pointer(&values[0]))
	}
	C.Rchart_set_grid(C.Rid(chart), C.int(rows), C.int(columns), values_)
}

func ChartGetRowCount(chart ID) int {
	return int(C.Rchart_get_row_count(C.Rid(chart)))
}

func ChartGetColumnCount(chart ID) int {
	return int(C.Rchart_get_column_count(C.Rid(chart)))
}

func ChartSetCell(chart ID, row int, column int, value float32) {
	C.Rchart_set_cell(C.Rid(chart), C.int(row), C.int(column), C.float(value))
}

func ChartGetCell(chart ID, row int, column int) float32 {
	return float32(C.Rchart_get_cell(C.Rid(chart), C.int(row), C.int(column)))
}

// ChartSetRowLabels: The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left).
func ChartSetRowLabels(chart ID, labels string) {
	labels_ := C.CString(labels)
	defer C.free(unsafe.Pointer(labels_))
	C.Rchart_set_row_labels(C.Rid(chart), labels_)
}

// ChartSetColumnLabels: The names of the columns, separated by '|' (shown over them, as many as fit).
func ChartSetColumnLabels(chart ID, labels string) {
	labels_ := C.CString(labels)
	defer C.free(unsafe.Pointer(labels_))
	C.Rchart_set_column_labels(C.Rid(chart), labels_)
}

// ChartGetRowLabel: The name of a row or of a column, "" when it has none.
func ChartGetRowLabel(chart ID, row int) string {
	return C.GoString(C.Rchart_get_row_label(C.Rid(chart), C.int(row)))
}

func ChartGetColumnLabel(chart ID, column int) string {
	return C.GoString(C.Rchart_get_column_label(C.Rid(chart), C.int(column)))
}

// ChartSetColorScale: The colors of the lowest and of the highest values of a heatmap (default: a tint of the
// accent, the accent).
func ChartSetColorScale(chart ID, low_r float32, low_g float32, low_b float32, low_a float32, high_r float32, high_g float32, high_b float32, high_a float32) {
	C.Rchart_set_color_scale(C.Rid(chart), C.float(low_r), C.float(low_g), C.float(low_b), C.float(low_a), C.float(high_r), C.float(high_g), C.float(high_b), C.float(high_a))
}

// ChartSetValues: The values of a sparkline, copied. NaN leaves a gap.
func ChartSetValues(chart ID, values []float32, count int) {
	var values_ *C.float
	if len(values) > 0 {
		values_ = (*C.float)(unsafe.Pointer(&values[0]))
	}
	C.Rchart_set_values(C.Rid(chart), values_, C.int(count))
}

// ChartPushValue: Adds a value after the others, for live data; only the last `max_count` are kept (0: all of
// them).
func ChartPushValue(chart ID, value float32, max_count int) {
	C.Rchart_push_value(C.Rid(chart), C.float(value), C.int(max_count))
}

func ChartGetValueCount(chart ID) int {
	return int(C.Rchart_get_value_count(C.Rid(chart)))
}

func ChartGetValueAt(chart ID, index int) float32 {
	return float32(C.Rchart_get_value_at(C.Rid(chart), C.int(index)))
}

// ChartSetFill: Shades the area under the line of a sparkline (on by default).
func ChartSetFill(chart ID, fill int) {
	C.Rchart_set_fill(C.Rid(chart), C.int(fill))
}

// ChartSetMarker: A dot on the last value of a sparkline (on by default).
func ChartSetMarker(chart ID, shown int) {
	C.Rchart_set_marker(C.Rid(chart), C.int(shown))
}

// PdfIsAvailable: R_TRUE when PDFium can be loaded (it is, the first time this is asked).
func PdfIsAvailable() int {
	return int(C.Rpdf_is_available())
}

// PdfViewLoadFile: Shows a PDF file. `password` may be NULL. Returns R_FALSE when it cannot:
// Rpdf_view_get_status tells why (a password is needed, not a PDF, no PDFium). The view then shows that
// instead of pages.
func PdfViewLoadFile(view ID, path string, password string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	password_ := C.CString(password)
	defer C.free(unsafe.Pointer(password_))
	return int(C.Rpdf_view_load_file(C.Rid(view), path_, password_))
}

// PdfViewLoadMemory: Same as Rpdf_view_load_file, from bytes in memory (copied).
func PdfViewLoadMemory(view ID, data []byte, password string) int {
	var data_ *C.char
	if len(data) > 0 {
		data_ = (*C.char)(unsafe.Pointer(&data[0]))
	}
	password_ := C.CString(password)
	defer C.free(unsafe.Pointer(password_))
	return int(C.Rpdf_view_load_memory(C.Rid(view), data_, C.size_t(len(data)), password_))
}

// PdfViewClose: Closes the document: the view is empty.
func PdfViewClose(view ID) {
	C.Rpdf_view_close(C.Rid(view))
}

func PdfViewGetStatus(view ID) RPdfStatus {
	return RPdfStatus(C.Rpdf_view_get_status(C.Rid(view)))
}

func PdfViewGetPageCount(view ID) int {
	return int(C.Rpdf_view_get_page_count(C.Rid(view)))
}

// PdfViewGetPageSize: Size of a page in points (1/72 inch), as it is shown (its rotation applied).
func PdfViewGetPageSize(view ID, page int) (width float32, height float32) {
	var width_ C.float
	var height_ C.float
	C.Rpdf_view_get_page_size(C.Rid(view), C.int(page), &width_, &height_)
	width = float32(width_)
	height = float32(height_)
	return
}

// PdfViewSetPage: Scrolls to the top of a page; it becomes the current page.
func PdfViewSetPage(view ID, page int) {
	C.Rpdf_view_set_page(C.Rid(view), C.int(page))
}

// PdfViewGetPage: The current page: the one a third down the view.
func PdfViewGetPage(view ID) int {
	return int(C.Rpdf_view_get_page(C.Rid(view)))
}

// PdfViewSetZoom: A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE.
func PdfViewSetZoom(view ID, zoom float32) {
	C.Rpdf_view_set_zoom(C.Rid(view), C.float(zoom))
}

// PdfViewGetZoom: The zoom the pages show at, the one a fit gives included.
func PdfViewGetZoom(view ID) float32 {
	return float32(C.Rpdf_view_get_zoom(C.Rid(view)))
}

func PdfViewSetFit(view ID, fit RPdfFit) {
	C.Rpdf_view_set_fit(C.Rid(view), C.RPdfFit(fit))
}

func PdfViewGetFit(view ID) RPdfFit {
	return RPdfFit(C.Rpdf_view_get_fit(C.Rid(view)))
}

// PdfViewGetTitle: The title of the document (its information), "" when it has none.
func PdfViewGetTitle(view ID) string {
	return C.GoString(C.Rpdf_view_get_title(C.Rid(view)))
}

// PdfViewGetPageText: The text of a page (UTF-8), to search it or copy it. Valid until the next call for this
// view.
func PdfViewGetPageText(view ID, page int) string {
	return C.GoString(C.Rpdf_view_get_page_text(C.Rid(view), C.int(page)))
}

func CarouselCreate() ID {
	return ID(C.Rcarousel_create())
}

// CarouselSetPage: Shows a page, gliding to it when `animated` (and the animations are on), at once
// otherwise. The page changed callback is not called.
func CarouselSetPage(carousel ID, page int, animated int) {
	C.Rcarousel_set_page(C.Rid(carousel), C.int(page), C.int(animated))
}

// CarouselGetPage: The page shown, -1 when the carousel has none.
func CarouselGetPage(carousel ID) int {
	return int(C.Rcarousel_get_page(C.Rid(carousel)))
}

// CarouselGetPageCount: Its children.
func CarouselGetPageCount(carousel ID) int {
	return int(C.Rcarousel_get_page_count(C.Rid(carousel)))
}

// CarouselNext: Glides to the next / previous page; nothing at the last / first one unless it loops.
func CarouselNext(carousel ID) {
	C.Rcarousel_next(C.Rid(carousel))
}

func CarouselPrev(carousel ID) {
	C.Rcarousel_prev(C.Rid(carousel))
}

// CarouselSetLoop: R_TRUE: after the last page comes the first one, and before the first the last (default
// R_FALSE).
func CarouselSetLoop(carousel ID, loop int) {
	C.Rcarousel_set_loop(C.Rid(carousel), C.int(loop))
}

func CarouselGetLoop(carousel ID) int {
	return int(C.Rcarousel_get_loop(C.Rid(carousel)))
}

// CarouselSetAutoplay: Goes to the next page by itself every `seconds` (0: never, the default); after the
// last page it comes back to the first. It waits while the pointer is on the carousel, while the pages are
// dragged and while the keyboard is in it; a page chosen by the user starts the interval again.
func CarouselSetAutoplay(carousel ID, seconds float64) {
	C.Rcarousel_set_autoplay(C.Rid(carousel), C.double(seconds))
}

func CarouselGetAutoplay(carousel ID) float64 {
	return float64(C.Rcarousel_get_autoplay(C.Rid(carousel)))
}

// CarouselSetIndicatorsVisible: The dots along the bottom edge (the right edge when vertical), one per page
// (default R_TRUE).
func CarouselSetIndicatorsVisible(carousel ID, visible int) {
	C.Rcarousel_set_indicators_visible(C.Rid(carousel), C.int(visible))
}

func CarouselGetIndicatorsVisible(carousel ID) int {
	return int(C.Rcarousel_get_indicators_visible(C.Rid(carousel)))
}

// CarouselSetArrowsVisible: The previous / next buttons shown while the pointer is on the carousel (default
// R_TRUE).
func CarouselSetArrowsVisible(carousel ID, visible int) {
	C.Rcarousel_set_arrows_visible(C.Rid(carousel), C.int(visible))
}

func CarouselGetArrowsVisible(carousel ID) int {
	return int(C.Rcarousel_get_arrows_visible(C.Rid(carousel)))
}

// CarouselSetOrientation: R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other.
func CarouselSetOrientation(carousel ID, orientation ROrientation) {
	C.Rcarousel_set_orientation(C.Rid(carousel), C.ROrientation(orientation))
}

func CarouselGetOrientation(carousel ID) ROrientation {
	return ROrientation(C.Rcarousel_get_orientation(C.Rid(carousel)))
}

func MapViewCreate() ID {
	return ID(C.Rmap_view_create())
}

// MapViewSetCenter: Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps.
func MapViewSetCenter(map_ ID, latitude float64, longitude float64) {
	C.Rmap_view_set_center(C.Rid(map_), C.double(latitude), C.double(longitude))
}

// MapViewGetCenter: The place at the middle of the map (longitude from -180 to 180).
func MapViewGetCenter(map_ ID) (latitude float64, longitude float64) {
	var latitude_ C.double
	var longitude_ C.double
	C.Rmap_view_get_center(C.Rid(map_), &latitude_, &longitude_)
	latitude = float64(latitude_)
	longitude = float64(longitude_)
	return
}

// MapViewSetZoom: The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are
// allowed.
func MapViewSetZoom(map_ ID, zoom float64) {
	C.Rmap_view_set_zoom(C.Rid(map_), C.double(zoom))
}

func MapViewGetZoom(map_ ID) float64 {
	return float64(C.Rmap_view_get_zoom(C.Rid(map_)))
}

// MapViewSetZoomRange: The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for
// at whole zooms of this range.
func MapViewSetZoomRange(map_ ID, min_zoom float64, max_zoom float64) {
	C.Rmap_view_set_zoom_range(C.Rid(map_), C.double(min_zoom), C.double(max_zoom))
}

func MapViewGetZoomRange(map_ ID) (min_zoom float64, max_zoom float64) {
	var min_zoom_ C.double
	var max_zoom_ C.double
	C.Rmap_view_get_zoom_range(C.Rid(map_), &min_zoom_, &max_zoom_)
	min_zoom = float64(min_zoom_)
	max_zoom = float64(max_zoom_)
	return
}

// MapViewAnimateTo: Glides to a place and a zoom (at once when animations are off).
func MapViewAnimateTo(map_ ID, latitude float64, longitude float64, zoom float64) {
	C.Rmap_view_animate_to(C.Rid(map_), C.double(latitude), C.double(longitude), C.double(zoom))
}

// MapViewScreenToLatlon: The place at a point of the widget.
func MapViewScreenToLatlon(map_ ID, x float32, y float32) (latitude float64, longitude float64) {
	var latitude_ C.double
	var longitude_ C.double
	C.Rmap_view_screen_to_latlon(C.Rid(map_), C.float(x), C.float(y), &latitude_, &longitude_)
	latitude = float64(latitude_)
	longitude = float64(longitude_)
	return
}

// MapViewLatlonToScreen: Where a place is in the widget (of the copies of the world side by side, the one
// nearest the middle).
func MapViewLatlonToScreen(map_ ID, latitude float64, longitude float64) (x float32, y float32) {
	var x_ C.float
	var y_ C.float
	C.Rmap_view_latlon_to_screen(C.Rid(map_), C.double(latitude), C.double(longitude), &x_, &y_)
	x = float32(x_)
	y = float32(y_)
	return
}

// MapViewSetTileData: A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread.
// Thread-safe.
func MapViewSetTileData(map_ ID, z int, x int, y int, data []byte) {
	var data_ unsafe.Pointer
	if len(data) > 0 {
		data_ = unsafe.Pointer(&data[0])
	}
	C.Rmap_view_set_tile_data(C.Rid(map_), C.int(z), C.int(x), C.int(y), data_, C.size_t(len(data)))
}

// MapViewSetTileFailed: There is no such tile: the coarser one stays shown in its place. Thread-safe.
func MapViewSetTileFailed(map_ ID, z int, x int, y int) {
	C.Rmap_view_set_tile_failed(C.Rid(map_), C.int(z), C.int(x), C.int(y))
}

// MapViewSetTilePath: Reads the tiles from files instead of asking for them: a path where {z}, {x} and {y}
// are replaced ({-y}: the row counted from the south, as in TMS and MBTiles). The files are read and decoded
// on a worker thread; a missing file is a tile that failed. NULL or "": the tile callback again. Local files
// only.
func MapViewSetTilePath(map_ ID, path_template string) {
	path_template_ := C.CString(path_template)
	defer C.free(unsafe.Pointer(path_template_))
	C.Rmap_view_set_tile_path(C.Rid(map_), path_template_)
}

func MapViewGetTilePath(map_ ID) string {
	return C.GoString(C.Rmap_view_get_tile_path(C.Rid(map_)))
}

// MapViewSetTileSize: Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles
// show the map larger.
func MapViewSetTileSize(map_ ID, size int) {
	C.Rmap_view_set_tile_size(C.Rid(map_), C.int(size))
}

func MapViewGetTileSize(map_ ID) int {
	return int(C.Rmap_view_get_tile_size(C.Rid(map_)))
}

// MapViewSetCacheSize: Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are
// always kept.
func MapViewSetCacheSize(map_ ID, bytes int) {
	C.Rmap_view_set_cache_size(C.Rid(map_), C.size_t(bytes))
}

// MapViewGetCacheUsage: Memory the decoded tiles take now, in bytes.
func MapViewGetCacheUsage(map_ ID) int {
	return int(C.Rmap_view_get_cache_usage(C.Rid(map_)))
}

// MapViewClearTiles: Forgets every tile (they are asked for again): the tiles of the source changed.
func MapViewClearTiles(map_ ID) {
	C.Rmap_view_clear_tiles(C.Rid(map_))
}

func MapViewGetTileState(map_ ID, z int, x int, y int) RMapTileState {
	return RMapTileState(C.Rmap_view_get_tile_state(C.Rid(map_), C.int(z), C.int(x), C.int(y)))
}

// MapViewAddMarker: Adds a pin at a place, with a label written next to it (may be NULL). Returns its id
// (from 1), or -1.
func MapViewAddMarker(map_ ID, latitude float64, longitude float64, label string) int {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	return int(C.Rmap_view_add_marker(C.Rid(map_), C.double(latitude), C.double(longitude), label_))
}

func MapViewRemoveMarker(map_ ID, marker int) {
	C.Rmap_view_remove_marker(C.Rid(map_), C.int(marker))
}

func MapViewClearMarkers(map_ ID) {
	C.Rmap_view_clear_markers(C.Rid(map_))
}

func MapViewGetMarkerCount(map_ ID) int {
	return int(C.Rmap_view_get_marker_count(C.Rid(map_)))
}

func MapViewSetMarkerPosition(map_ ID, marker int, latitude float64, longitude float64) {
	C.Rmap_view_set_marker_position(C.Rid(map_), C.int(marker), C.double(latitude), C.double(longitude))
}

func MapViewSetMarkerLabel(map_ ID, marker int, label string) {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	C.Rmap_view_set_marker_label(C.Rid(map_), C.int(marker), label_)
}

// MapViewSetMarkerColor: The color of a pin (by default the accent of the theme).
func MapViewSetMarkerColor(map_ ID, marker int, r float32, g float32, b float32, a float32) {
	C.Rmap_view_set_marker_color(C.Rid(map_), C.int(marker), C.float(r), C.float(g), C.float(b), C.float(a))
}

// MapViewSetAttribution: A line written in the bottom right corner: the credit most tile licences ask for,
// such as "(c) OpenStreetMap contributors". NULL or "": none.
func MapViewSetAttribution(map_ ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rmap_view_set_attribution(C.Rid(map_), text_)
}

func MapViewGetAttribution(map_ ID) string {
	return C.GoString(C.Rmap_view_get_attribution(C.Rid(map_)))
}

// SystemWebViewIsSupported: Returns: R_TRUE when web views show pages here (the system has an engine Raven
// can embed, and Raven runs with a window system).
func SystemWebViewIsSupported() int {
	return int(C.Rsystem_web_view_is_supported())
}

func SystemWebViewCreate() ID {
	return ID(C.Rsystem_web_view_create())
}

// SystemWebViewLoadUrl: Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may
// read the files of its folder.
func SystemWebViewLoadUrl(view ID, url string) {
	url_ := C.CString(url)
	defer C.free(unsafe.Pointer(url_))
	C.Rsystem_web_view_load_url(C.Rid(view), url_)
}

// SystemWebViewLoadFile: Shows a file of the computer (an .html file, and what it refers to in its folder).
func SystemWebViewLoadFile(view ID, path string) {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	C.Rsystem_web_view_load_file(C.Rid(view), path_)
}

// SystemWebViewLoadHtml: Shows HTML given as text. base_url Where the relative addresses of the text are
// looked for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
func SystemWebViewLoadHtml(view ID, html string, base_url string) {
	html_ := C.CString(html)
	defer C.free(unsafe.Pointer(html_))
	base_url_ := C.CString(base_url)
	defer C.free(unsafe.Pointer(base_url_))
	C.Rsystem_web_view_load_html(C.Rid(view), html_, base_url_)
}

func SystemWebViewReload(view ID) {
	C.Rsystem_web_view_reload(C.Rid(view))
}

func SystemWebViewStop(view ID) {
	C.Rsystem_web_view_stop(C.Rid(view))
}

func SystemWebViewGoBack(view ID) {
	C.Rsystem_web_view_go_back(C.Rid(view))
}

func SystemWebViewGoForward(view ID) {
	C.Rsystem_web_view_go_forward(C.Rid(view))
}

func SystemWebViewCanGoBack(view ID) int {
	return int(C.Rsystem_web_view_can_go_back(C.Rid(view)))
}

func SystemWebViewCanGoForward(view ID) int {
	return int(C.Rsystem_web_view_can_go_forward(C.Rid(view)))
}

// SystemWebViewGetUrl: Returns: The address of the page shown (the one asked for, where unsupported). Valid
// until it changes.
func SystemWebViewGetUrl(view ID) string {
	return C.GoString(C.Rsystem_web_view_get_url(C.Rid(view)))
}

// SystemWebViewGetTitle: Returns: The title of the page, "" when it has none. Valid until it changes.
func SystemWebViewGetTitle(view ID) string {
	return C.GoString(C.Rsystem_web_view_get_title(C.Rid(view)))
}

func SystemWebViewIsLoading(view ID) int {
	return int(C.Rsystem_web_view_is_loading(C.Rid(view)))
}

// SystemWebViewGetError: Returns: Why the last page could not be shown, or "" when all is well.
func SystemWebViewGetError(view ID) string {
	return C.GoString(C.Rsystem_web_view_get_error(C.Rid(view)))
}

// MediaIsSupported: Returns: R_TRUE when the system can play media here (the framework is there).
func MediaIsSupported() int {
	return int(C.Rmedia_is_supported())
}

// MediaGetBackendName: Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; ""
// where none.
func MediaGetBackendName() string {
	return C.GoString(C.Rmedia_get_backend_name())
}

// MediaPlayerCreate: A player with nothing loaded, for sound or for pictures drawn by the application.
func MediaPlayerCreate() ID {
	return ID(C.Rmedia_player_create())
}

// MediaPlayerDestroy: Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes
// with it).
func MediaPlayerDestroy(player ID) {
	C.Rmedia_player_destroy(C.Rid(player))
}

// MediaPlayerIsValid: Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended).
func MediaPlayerIsValid(player ID) int {
	return int(C.Rmedia_player_is_valid(C.Rid(player)))
}

// MediaPlayerLoadFile: Opens a file; it is then paused at its start (R_MEDIA_LOADING, then R_MEDIA_PAUSED).
// What was loaded before is stopped. Returns: R_FALSE when it cannot even be opened (the state is then
// R_MEDIA_ERROR).
func MediaPlayerLoadFile(player ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rmedia_player_load_file(C.Rid(player), path_))
}

// MediaPlayerLoadUrl: Opens an address ("https://...", "file:///..."), where the system streams it.
func MediaPlayerLoadUrl(player ID, url string) int {
	url_ := C.CString(url)
	defer C.free(unsafe.Pointer(url_))
	return int(C.Rmedia_player_load_url(C.Rid(player), url_))
}

// MediaPlayerClose: Stops and lets go of what is loaded (R_MEDIA_EMPTY).
func MediaPlayerClose(player ID) {
	C.Rmedia_player_close(C.Rid(player))
}

// MediaPlayerGetSource: Returns: The file or address loaded, "" when none.
func MediaPlayerGetSource(player ID) string {
	return C.GoString(C.Rmedia_player_get_source(C.Rid(player)))
}

// MediaPlayerPlay: Plays. While it loads, it plays as soon as it can; at its end, it starts again.
func MediaPlayerPlay(player ID) {
	C.Rmedia_player_play(C.Rid(player))
}

func MediaPlayerPause(player ID) {
	C.Rmedia_player_pause(C.Rid(player))
}

// MediaPlayerStop: Pauses and goes back to the start.
func MediaPlayerStop(player ID) {
	C.Rmedia_player_stop(C.Rid(player))
}

// MediaPlayerSeek: Goes to a time, in seconds from the start (playing or paused, it stays so).
func MediaPlayerSeek(player ID, seconds float64) {
	C.Rmedia_player_seek(C.Rid(player), C.double(seconds))
}

func MediaPlayerGetState(player ID) RMediaState {
	return RMediaState(C.Rmedia_player_get_state(C.Rid(player)))
}

// MediaPlayerGetPosition: Returns: Seconds from the start.
func MediaPlayerGetPosition(player ID) float64 {
	return float64(C.Rmedia_player_get_position(C.Rid(player)))
}

// MediaPlayerGetDuration: Returns: Seconds; 0 while it loads, and for a live stream.
func MediaPlayerGetDuration(player ID) float64 {
	return float64(C.Rmedia_player_get_duration(C.Rid(player)))
}

// MediaPlayerGetVideoSize: Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive
// its size in pixels.
func MediaPlayerGetVideoSize(player ID) (result int, width int, height int) {
	var width_ C.int
	var height_ C.int
	result = int(C.Rmedia_player_get_video_size(C.Rid(player), &width_, &height_))
	width = int(width_)
	height = int(height_)
	return
}

func MediaPlayerHasAudio(player ID) int {
	return int(C.Rmedia_player_has_audio(C.Rid(player)))
}

// MediaPlayerGetError: Returns: Why it cannot be played, "" when all is well.
func MediaPlayerGetError(player ID) string {
	return C.GoString(C.Rmedia_player_get_error(C.Rid(player)))
}

// MediaPlayerSetVolume: The loudness, 0 (silent) to 1 (as recorded, the default).
func MediaPlayerSetVolume(player ID, volume float32) {
	C.Rmedia_player_set_volume(C.Rid(player), C.float(volume))
}

func MediaPlayerGetVolume(player ID) float32 {
	return float32(C.Rmedia_player_get_volume(C.Rid(player)))
}

func MediaPlayerSetMuted(player ID, muted int) {
	C.Rmedia_player_set_muted(C.Rid(player), C.int(muted))
}

func MediaPlayerIsMuted(player ID) int {
	return int(C.Rmedia_player_is_muted(C.Rid(player)))
}

// MediaPlayerSetLoop: R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent).
func MediaPlayerSetLoop(player ID, loop int) {
	C.Rmedia_player_set_loop(C.Rid(player), C.int(loop))
}

func MediaPlayerGetLoop(player ID) int {
	return int(C.Rmedia_player_get_loop(C.Rid(player)))
}

// MediaPlayerSetRate: The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system
// can).
func MediaPlayerSetRate(player ID, rate float32) {
	C.Rmedia_player_set_rate(C.Rid(player), C.float(rate))
}

func MediaPlayerGetRate(player ID) float32 {
	return float32(C.Rmedia_player_get_rate(C.Rid(player)))
}

// MediaPlayerGetTexture: The picture of now, as a texture to draw (Rdraw_image, an Image): brought up to date
// by this call, so call it each time you draw, from the UI thread. The same texture all along, while the size
// of the picture stays the same. R_INVALID_ID before the first picture.
func MediaPlayerGetTexture(player ID) ID {
	return ID(C.Rmedia_player_get_texture(C.Rid(player)))
}

// MediaPlayerGetFrameCount: Returns: The pictures taken from the stream since it was loaded (a measure of the
// frame rate, a test).
func MediaPlayerGetFrameCount(player ID) int {
	return int(C.Rmedia_player_get_frame_count(C.Rid(player)))
}

// SoundPlay: Plays a sound once, for the interface (a click, a chime), and forgets it: the player it makes
// deletes itself at the end, or on an error. Several play at once. volume 0 to 1. Returns: That player, valid
// until the sound ends (to stop it sooner); R_INVALID_ID when it cannot be played.
func SoundPlay(path string, volume float32) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rsound_play(path_, C.float(volume)))
}

// SoundStopAll: Stops every sound of Rsound_play.
func SoundStopAll() {
	C.Rsound_stop_all()
}

// VideoViewCreate: VideoView: the picture of a media player, fitted in the widget as an Image
// (Rvideo_view_set_stretch), with controls over it when asked: play / pause, the time, a bar to go anywhere
// in it, the sound and its loudness, and full screen when the application handles it. The keyboard: Space or
// K plays and pauses, Left / Right go 5 seconds back and forth, Home / End to the start and the end, Up /
// Down change the loudness, M turns the sound off and on. A sound without picture shows its name. Where media
// cannot be played (Rmedia_is_supported) it shows why. The action of the widget (Rwidget_set_action,
// OnChanged in XML) is fired each time its state changes.
func VideoViewCreate() ID {
	return ID(C.Rvideo_view_create())
}

// VideoViewGetPlayer: Returns: Its player, for every Rmedia_player_* function (they also take the VideoView
// itself).
func VideoViewGetPlayer(view ID) ID {
	return ID(C.Rvideo_view_get_player(C.Rid(view)))
}

// VideoViewLoadFile: Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it
// plays.
func VideoViewLoadFile(view ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rvideo_view_load_file(C.Rid(view), path_))
}

func VideoViewLoadUrl(view ID, url string) int {
	url_ := C.CString(url)
	defer C.free(unsafe.Pointer(url_))
	return int(C.Rvideo_view_load_url(C.Rid(view), url_))
}

// VideoViewSetAutoplay: R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE.
func VideoViewSetAutoplay(view ID, autoplay int) {
	C.Rvideo_view_set_autoplay(C.Rid(view), C.int(autoplay))
}

func VideoViewGetAutoplay(view ID) int {
	return int(C.Rvideo_view_get_autoplay(C.Rid(view)))
}

// VideoViewSetStretch: How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all
// of it.
func VideoViewSetStretch(view ID, stretch RStretch) {
	C.Rvideo_view_set_stretch(C.Rid(view), C.RStretch(stretch))
}

func VideoViewGetStretch(view ID) RStretch {
	return RStretch(C.Rvideo_view_get_stretch(C.Rid(view)))
}

// VideoViewSetControls: R_TRUE shows the controls over the bottom of the picture (XML Controls): always while
// it does not play, while the pointer moves over it or the keyboard uses them; they hide 3 seconds after.
// Default R_FALSE.
func VideoViewSetControls(view ID, shown int) {
	C.Rvideo_view_set_controls(C.Rid(view), C.int(shown))
}

func VideoViewGetControls(view ID) int {
	return int(C.Rvideo_view_get_controls(C.Rid(view)))
}

// VideoViewAreControlsVisible: Returns: R_TRUE while the controls are shown (they hide while it plays).
func VideoViewAreControlsVisible(view ID) int {
	return int(C.Rvideo_view_are_controls_visible(C.Rid(view)))
}

// VideoViewSetFullscreen: The state the button shows (also set by its clicks).
func VideoViewSetFullscreen(view ID, fullscreen int) {
	C.Rvideo_view_set_fullscreen(C.Rid(view), C.int(fullscreen))
}

func VideoViewIsFullscreen(view ID) int {
	return int(C.Rvideo_view_is_fullscreen(C.Rid(view)))
}

func PdfDocumentCreate() ID {
	return ID(C.Rpdf_document_create())
}

func PdfDocumentDelete(document ID) {
	C.Rpdf_document_delete(C.Rid(document))
}

// PdfDocumentSetTitle: The information of the document, shown by readers (the title in their window).
func PdfDocumentSetTitle(document ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rpdf_document_set_title(C.Rid(document), title_)
}

func PdfDocumentSetAuthor(document ID, author string) {
	author_ := C.CString(author)
	defer C.free(unsafe.Pointer(author_))
	C.Rpdf_document_set_author(C.Rid(document), author_)
}

func PdfDocumentSetSubject(document ID, subject string) {
	subject_ := C.CString(subject)
	defer C.free(unsafe.Pointer(subject_))
	C.Rpdf_document_set_subject(C.Rid(document), subject_)
}

// PdfDocumentAddPage: Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an
// invalid size.
func PdfDocumentAddPage(document ID, width float32, height float32) int {
	return int(C.Rpdf_document_add_page(C.Rid(document), C.float(width), C.float(height)))
}

func PdfDocumentGetPageCount(document ID) int {
	return int(C.Rpdf_document_get_page_count(C.Rid(document)))
}

func PdfDocumentSetFillColor(document ID, r float32, g float32, b float32, a float32) {
	C.Rpdf_document_set_fill_color(C.Rid(document), C.float(r), C.float(g), C.float(b), C.float(a))
}

func PdfDocumentSetStrokeColor(document ID, r float32, g float32, b float32, a float32) {
	C.Rpdf_document_set_stroke_color(C.Rid(document), C.float(r), C.float(g), C.float(b), C.float(a))
}

// PdfDocumentSetLineWidth: Width of the lines and outlines, in points (default 1).
func PdfDocumentSetLineWidth(document ID, width float32) {
	C.Rpdf_document_set_line_width(C.Rid(document), C.float(width))
}

// PdfDocumentDrawRect: A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint.
func PdfDocumentDrawRect(document ID, x float32, y float32, width float32, height float32, radius float32, paint uint32) {
	C.Rpdf_document_draw_rect(C.Rid(document), C.float(x), C.float(y), C.float(width), C.float(height), C.float(radius), C.Ruint(paint))
}

// PdfDocumentDrawEllipse: The ellipse inside a rectangle.
func PdfDocumentDrawEllipse(document ID, x float32, y float32, width float32, height float32, paint uint32) {
	C.Rpdf_document_draw_ellipse(C.Rid(document), C.float(x), C.float(y), C.float(width), C.float(height), C.Ruint(paint))
}

// PdfDocumentDrawLine: A line in the stroke color.
func PdfDocumentDrawLine(document ID, x1 float32, y1 float32, x2 float32, y2 float32) {
	C.Rpdf_document_draw_line(C.Rid(document), C.float(x1), C.float(y1), C.float(x2), C.float(y2))
}

// PdfDocumentAddFont: Adds a TrueType font (.ttf) to the document (the data is copied, and embedded in the
// file). Returns its number for Rpdf_document_set_font, -1 when it is not a TrueType font.
func PdfDocumentAddFont(document ID, data []byte) int {
	var data_ *C.char
	if len(data) > 0 {
		data_ = (*C.char)(unsafe.Pointer(&data[0]))
	}
	return int(C.Rpdf_document_add_font(C.Rid(document), data_, C.size_t(len(data))))
}

func PdfDocumentAddFontFromFile(document ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rpdf_document_add_font_from_file(C.Rid(document), path_))
}

// PdfDocumentSetFont: The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a
// size in points, a bitmask of RPdfTextStyle.
func PdfDocumentSetFont(document ID, font int, size float32, style uint32) {
	C.Rpdf_document_set_font(C.Rid(document), C.int(font), C.float(size), C.Ruint(style))
}

// PdfDocumentGetLineHeight: Distance between two lines of text in the current font.
func PdfDocumentGetLineHeight(document ID) float32 {
	return float32(C.Rpdf_document_get_line_height(C.Rid(document)))
}

// PdfDocumentMeasureText: Width of a text in the current font, in points (of its widest line).
func PdfDocumentMeasureText(document ID, text string) float32 {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return float32(C.Rpdf_document_measure_text(C.Rid(document), text_))
}

// PdfDocumentDrawText: Text in the fill color, the top of its first line at y ('\n' starts a line below).
// Returns its width.
func PdfDocumentDrawText(document ID, x float32, y float32, text string) float32 {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return float32(C.Rpdf_document_draw_text(C.Rid(document), C.float(x), C.float(y), text_))
}

// PdfDocumentDrawParagraph: Text wrapped at the spaces to fit `width`, each line placed by `align`
// (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the height it took.
func PdfDocumentDrawParagraph(document ID, x float32, y float32, width float32, text string, align RHAlign) float32 {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return float32(C.Rpdf_document_draw_paragraph(C.Rid(document), C.float(x), C.float(y), C.float(width), text_, C.RHAlign(align)))
}

// PdfDocumentDrawWindow: What a window shows (Rwindow_capture), as a picture: a report of the screen, a
// chart. A width and height of 0: the size it has on the screen. Returns R_FALSE when the window cannot be
// captured.
func PdfDocumentDrawWindow(document ID, window ID, x float32, y float32, width float32, height float32) int {
	return int(C.Rpdf_document_draw_window(C.Rid(document), C.Rid(window), C.float(x), C.float(y), C.float(width), C.float(height)))
}

// PdfDocumentSave: Writes the file. Returns R_FALSE when it cannot be written.
func PdfDocumentSave(document ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rpdf_document_save(C.Rid(document), path_))
}

// TextEditorCreate: text Initial content, or NULL.
func TextEditorCreate(text string) ID {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return ID(C.Rtext_editor_create(text_))
}

// TextEditorSetText: Replaces the whole text. The history of undo is cleared; the changed callback is not
// called.
func TextEditorSetText(editor ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtext_editor_set_text(C.Rid(editor), text_)
}

// TextEditorGetText: Returns: The whole text, lines separated by '\n'. Valid until the next call or the next
// edit.
func TextEditorGetText(editor ID) string {
	return C.GoString(C.Rtext_editor_get_text(C.Rid(editor)))
}

// TextEditorGetLength: Returns: The number of bytes of Rtext_editor_get_text.
func TextEditorGetLength(editor ID) int {
	return int(C.Rtext_editor_get_length(C.Rid(editor)))
}

func TextEditorGetLineCount(editor ID) int {
	return int(C.Rtext_editor_get_line_count(C.Rid(editor)))
}

// TextEditorGetLine: Returns: One line, without its line break. Valid until the next edit. NULL when `line`
// is out of range.
func TextEditorGetLine(editor ID, line int) string {
	return C.GoString(C.Rtext_editor_get_line(C.Rid(editor), C.int(line)))
}

// TextEditorInsertText: Types a text at the cursor, replacing the selection, as the user would (at every
// cursor when there are several): it can be undone and the changed callback is called.
func TextEditorInsertText(editor ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtext_editor_insert_text(C.Rid(editor), text_)
}

func TextEditorSetCursor(editor ID, line int, column int) {
	C.Rtext_editor_set_cursor(C.Rid(editor), C.int(line), C.int(column))
}

func TextEditorGetCursor(editor ID) (line int, column int) {
	var line_ C.int
	var column_ C.int
	C.Rtext_editor_get_cursor(C.Rid(editor), &line_, &column_)
	line = int(line_)
	column = int(column_)
	return
}

// TextEditorSelect: Selects from one position to another; the cursor is on the second.
func TextEditorSelect(editor ID, from_line int, from_column int, to_line int, to_column int) {
	C.Rtext_editor_select(C.Rid(editor), C.int(from_line), C.int(from_column), C.int(to_line), C.int(to_column))
}

func TextEditorSelectAll(editor ID) {
	C.Rtext_editor_select_all(C.Rid(editor))
}

// TextEditorGetSelection: Start and end of the selection, in the order of the text. Returns R_FALSE when
// nothing is selected.
func TextEditorGetSelection(editor ID) (result int, from_line int, from_column int, to_line int, to_column int) {
	var from_line_ C.int
	var from_column_ C.int
	var to_line_ C.int
	var to_column_ C.int
	result = int(C.Rtext_editor_get_selection(C.Rid(editor), &from_line_, &from_column_, &to_line_, &to_column_))
	from_line = int(from_line_)
	from_column = int(from_column_)
	to_line = int(to_line_)
	to_column = int(to_column_)
	return
}

// TextEditorGetSelectedText: Returns: The selected text, "" when there is none. Valid until the next call or
// the next edit.
func TextEditorGetSelectedText(editor ID) string {
	return C.GoString(C.Rtext_editor_get_selected_text(C.Rid(editor)))
}

// TextEditorScrollToLine: Scrolls so that a line is visible.
func TextEditorScrollToLine(editor ID, line int) {
	C.Rtext_editor_scroll_to_line(C.Rid(editor), C.int(line))
}

// TextEditorAddCursor: Adds a cursor (a caret) to the editor; the main cursor stays the main one. A cursor
// over another one, or at the place of another caret, becomes one with it. Rtext_editor_set_cursor,
// Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
func TextEditorAddCursor(editor ID, line int, column int) {
	C.Rtext_editor_add_cursor(C.Rid(editor), C.int(line), C.int(column))
}

// TextEditorAddSelection: Adds a cursor that selects from one position to another (its caret on the second).
func TextEditorAddSelection(editor ID, from_line int, from_column int, to_line int, to_column int) {
	C.Rtext_editor_add_selection(C.Rid(editor), C.int(from_line), C.int(from_column), C.int(to_line), C.int(to_column))
}

// TextEditorGetCursorCount: Returns: The number of cursors, the main one included (1 at least).
func TextEditorGetCursorCount(editor ID) int {
	return int(C.Rtext_editor_get_cursor_count(C.Rid(editor)))
}

// TextEditorGetCursorAt: A cursor by its index, in the order of the text (0 for the first): its caret and the
// anchor of its selection (the same position when nothing is selected). Returns R_FALSE when `index` is out
// of range.
func TextEditorGetCursorAt(editor ID, index int) (result int, line int, column int, anchor_line int, anchor_column int) {
	var line_ C.int
	var column_ C.int
	var anchor_line_ C.int
	var anchor_column_ C.int
	result = int(C.Rtext_editor_get_cursor_at(C.Rid(editor), C.int(index), &line_, &column_, &anchor_line_, &anchor_column_))
	line = int(line_)
	column = int(column_)
	anchor_line = int(anchor_line_)
	anchor_column = int(anchor_column_)
	return
}

// TextEditorGetMainCursor: Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at.
func TextEditorGetMainCursor(editor ID) int {
	return int(C.Rtext_editor_get_main_cursor(C.Rid(editor)))
}

// TextEditorClearCursors: Back to the main cursor alone, as Escape does.
func TextEditorClearCursors(editor ID) {
	C.Rtext_editor_clear_cursors(C.Rid(editor))
}

// TextEditorAddNextOccurrence: What Ctrl+D does: with nothing selected, selects the word at each caret; else
// adds a cursor on the next occurrence of the main selection (with its case, a whole word when it was
// selected so) that no cursor selects, going on from the start of the text. Returns R_FALSE when there is
// none.
func TextEditorAddNextOccurrence(editor ID) int {
	return int(C.Rtext_editor_add_next_occurrence(C.Rid(editor)))
}

// TextEditorSelectAllOccurrences: What Ctrl+Shift+L does: a cursor on every occurrence of the main selection
// (or of the word at the caret). Returns their number.
func TextEditorSelectAllOccurrences(editor ID) int {
	return int(C.Rtext_editor_select_all_occurrences(C.Rid(editor)))
}

// TextEditorFold: Folds the region that starts at a line: the lines after it, up to the one before the
// bracket that closes it (or to the last one more indented), are hidden. When the line starts none, or it is
// folded already, the nearest region around the line is folded. Cursors in it go to the end of its first
// line. Returns R_FALSE when there is none. Line numbers stay those of the text. Folds follow the lines when
// text is added or removed elsewhere; editing a hidden line (or the line break of the first line) unfolds its
// region, and so does a match of the search or a cursor that goes into it.
func TextEditorFold(editor ID, line int) int {
	return int(C.Rtext_editor_fold(C.Rid(editor), C.int(line)))
}

// TextEditorUnfold: Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing
// was folded there.
func TextEditorUnfold(editor ID, line int) int {
	return int(C.Rtext_editor_unfold(C.Rid(editor), C.int(line)))
}

// TextEditorFoldAll: Folds every region, those inside others too.
func TextEditorFoldAll(editor ID) {
	C.Rtext_editor_fold_all(C.Rid(editor))
}

func TextEditorUnfoldAll(editor ID) {
	C.Rtext_editor_unfold_all(C.Rid(editor))
}

// TextEditorIsFolded: Returns: R_TRUE when a folded region starts at this line.
func TextEditorIsFolded(editor ID, line int) int {
	return int(C.Rtext_editor_is_folded(C.Rid(editor), C.int(line)))
}

// TextEditorIsLineHidden: Returns: R_TRUE when the line is hidden in a folded region.
func TextEditorIsLineHidden(editor ID, line int) int {
	return int(C.Rtext_editor_is_line_hidden(C.Rid(editor), C.int(line)))
}

// TextEditorGetFoldEnd: Returns: The last line of the region that starts at a line (folded or not), -1 when
// it starts none.
func TextEditorGetFoldEnd(editor ID, line int) int {
	return int(C.Rtext_editor_get_fold_end(C.Rid(editor), C.int(line)))
}

// TextEditorSetFolding: R_FALSE unfolds everything and stops folding: no markers, and Ctrl+Shift+[ / ] go to
// the shortcuts of the window. On by default. XML: Folding="false".
func TextEditorSetFolding(editor ID, enabled int) {
	C.Rtext_editor_set_folding(C.Rid(editor), C.int(enabled))
}

func TextEditorGetFolding(editor ID) int {
	return int(C.Rtext_editor_get_folding(C.Rid(editor)))
}

func TextEditorUndo(editor ID) {
	C.Rtext_editor_undo(C.Rid(editor))
}

func TextEditorRedo(editor ID) {
	C.Rtext_editor_redo(C.Rid(editor))
}

func TextEditorCanUndo(editor ID) int {
	return int(C.Rtext_editor_can_undo(C.Rid(editor)))
}

func TextEditorCanRedo(editor ID) int {
	return int(C.Rtext_editor_can_redo(C.Rid(editor)))
}

// TextEditorSetReadOnly: A read-only editor can still be scrolled, selected and copied.
func TextEditorSetReadOnly(editor ID, read_only int) {
	C.Rtext_editor_set_read_only(C.Rid(editor), C.int(read_only))
}

// TextEditorSetWordWrap: Long lines continue on the next row instead of scrolling sideways. Off by default.
func TextEditorSetWordWrap(editor ID, enabled int) {
	C.Rtext_editor_set_word_wrap(C.Rid(editor), C.int(enabled))
}

// TextEditorSetLineNumbers: Shows the line numbers in a margin. Off by default.
func TextEditorSetLineNumbers(editor ID, enabled int) {
	C.Rtext_editor_set_line_numbers(C.Rid(editor), C.int(enabled))
}

// TextEditorSetTabSize: Width of a tab, in spaces (4 by default).
func TextEditorSetTabSize(editor ID, spaces int) {
	C.Rtext_editor_set_tab_size(C.Rid(editor), C.int(spaces))
}

// TextEditorSetTabInsertsSpaces: R_TRUE makes the Tab key insert spaces instead of a tab character. Off by
// default.
func TextEditorSetTabInsertsSpaces(editor ID, enabled int) {
	C.Rtext_editor_set_tab_inserts_spaces(C.Rid(editor), C.int(enabled))
}

// TextEditorSetSyntax: The same as Rtext_editor_set_language with "XML", "C" or NULL.
func TextEditorSetSyntax(editor ID, syntax RSyntax) {
	C.Rtext_editor_set_syntax(C.Rid(editor), C.RSyntax(syntax))
}

// TextEditorSetFont: font R_INVALID_ID uses the font of the theme (or the fixed-width font, with a language).
// size 0 uses the font size of the theme.
func TextEditorSetFont(editor ID, font ID, size float32) {
	C.Rtext_editor_set_font(C.Rid(editor), C.Rid(font), C.float(size))
}

// TextEditorSetPlaceholder: Text shown, dimmed, while the editor is empty.
func TextEditorSetPlaceholder(editor ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtext_editor_set_placeholder(C.Rid(editor), text_)
}

// TextEditorSetZoom: Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4). The user zooms with
// Ctrl + wheel (around the pointer), Ctrl + '+', Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included.
// Set by the program, the top of the view stays and the zoom callback is not called. XML: Zoom="1.25".
func TextEditorSetZoom(editor ID, zoom float32) {
	C.Rtext_editor_set_zoom(C.Rid(editor), C.float(zoom))
}

func TextEditorGetZoom(editor ID) float32 {
	return float32(C.Rtext_editor_get_zoom(C.Rid(editor)))
}

// TextEditorSetZoomable: R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default.
// XML: Zoomable="false".
func TextEditorSetZoomable(editor ID, zoomable int) {
	C.Rtext_editor_set_zoomable(C.Rid(editor), C.int(zoomable))
}

func LanguageGetCount() int {
	return int(C.Rlanguage_get_count())
}

func LanguageGetName(index int) string {
	return C.GoString(C.Rlanguage_get_name(C.int(index)))
}

// LanguageForFile: Returns: The name of the language of a file, from its extension, or NULL.
func LanguageForFile(path string) string {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return C.GoString(C.Rlanguage_for_file(path_))
}

// TextEditorSetLanguage: Gives the editor a language, by name ("C++", "Python"...), by another usual name
// ("cpp", "js") or by the extension of its files ("rs"). NULL or "" removes it. An editor with a language
// uses the fixed-width font unless it was given a font.
func TextEditorSetLanguage(editor ID, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rtext_editor_set_language(C.Rid(editor), name_)
}

// TextEditorGetLanguage: Returns: The name of the language of the editor, or "".
func TextEditorGetLanguage(editor ID) string {
	return C.GoString(C.Rtext_editor_get_language(C.Rid(editor)))
}

// TextEditorSetMarkdown: R_TRUE makes the editor an editor of Markdown (the "Markdown" language;
// Markdown="true" in XML): the text stays as it is written, and what it formats shows while typing, strong
// text in bold, emphasized text in italic, titles in bold, code, links and marks in their colors. A label
// with Rlabel_set_markdown shows the same text formatted. R_FALSE removes the language.
func TextEditorSetMarkdown(editor ID, enabled int) {
	C.Rtext_editor_set_markdown(C.Rid(editor), C.int(enabled))
}

func TextEditorGetMarkdown(editor ID) int {
	return int(C.Rtext_editor_get_markdown(C.Rid(editor)))
}

// TextEditorSetSpellCheck: Underlines the misspelled words with a wavy line (R_COLOR_SPELLING); a right click
// on one offers corrections (see SPELL CHECKING in raven_controls.h). Only the lines shown are checked, again
// when they change. Off by default: it is meant for prose, not for code.
func TextEditorSetSpellCheck(editor ID, enabled int) {
	C.Rtext_editor_set_spell_check(C.Rid(editor), C.int(enabled))
}

func TextEditorGetSpellCheck(editor ID) int {
	return int(C.Rtext_editor_get_spell_check(C.Rid(editor)))
}

// TextEditorSetSpellLanguage: Language of the spell checking ("en_US", "fr"...). NULL: the default
// (Rspell_set_language).
func TextEditorSetSpellLanguage(editor ID, language string) {
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	C.Rtext_editor_set_spell_language(C.Rid(editor), language_)
}

// TextEditorGetToken: What the language of the editor makes of the character at a position: the colors come
// from it. R_TOKEN_TEXT without a language.
func TextEditorGetToken(editor ID, line int, column int) RToken {
	return RToken(C.Rtext_editor_get_token(C.Rid(editor), C.int(line), C.int(column)))
}

// TextEditorSetCompletion: R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On
// by default.
func TextEditorSetCompletion(editor ID, enabled int) {
	C.Rtext_editor_set_completion(C.Rid(editor), C.int(enabled))
}

// TextEditorShowCompletions: Proposes words for what is before the cursor, as Ctrl+Space does.
func TextEditorShowCompletions(editor ID) {
	C.Rtext_editor_show_completions(C.Rid(editor))
}

func TextEditorIsCompleting(editor ID) int {
	return int(C.Rtext_editor_is_completing(C.Rid(editor)))
}

// TextEditorAddCompletion: Adds a proposal. Only from a completion callback. Proposals that do not start with
// the prefix are left out; the others keep the order they were added in. detail A few words shown beside it
// ("function", "int"), or NULL.
func TextEditorAddCompletion(editor ID, text string, detail string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	detail_ := C.CString(detail)
	defer C.free(unsafe.Pointer(detail_))
	C.Rtext_editor_add_completion(C.Rid(editor), text_, detail_)
}

// TextEditorAddCompletionInsert: Adds a proposal that writes another text than the one it shows and is
// matched on: "Threshold", listed and filtered as such, that writes "Threshold(" when chosen. Only from a
// completion callback. insert What replaces the word being typed; NULL or "" is `text`.
func TextEditorAddCompletionInsert(editor ID, text string, detail string, insert string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	detail_ := C.CString(detail)
	defer C.free(unsafe.Pointer(detail_))
	insert_ := C.CString(insert)
	defer C.free(unsafe.Pointer(insert_))
	C.Rtext_editor_add_completion_insert(C.Rid(editor), text_, detail_, insert_)
}

// TextEditorSetCompletionWords: R_FALSE leaves the words of the language and the names of the text out of the
// proposals: only the completion callback's are listed (a language server that knows better). On by default.
func TextEditorSetCompletionWords(editor ID, enabled int) {
	C.Rtext_editor_set_completion_words(C.Rid(editor), C.int(enabled))
}

// TextEditorSetAutoPairs: R_FALSE stops the editor from closing brackets and quotes and from indenting after
// them. On by default; it only acts with a language.
func TextEditorSetAutoPairs(editor ID, enabled int) {
	C.Rtext_editor_set_auto_pairs(C.Rid(editor), C.int(enabled))
}

// TextEditorAddMarker: Underlines a part of a line and attaches a message to it, shown when the pointer rests
// there: an error of a compiler, a warning. Markers follow their line when text is added or removed above it,
// and go away when their own line is edited. to_column -1 for the end of the line.
func TextEditorAddMarker(editor ID, line int, from_column int, to_column int, kind RMarkerKind, message string) {
	message_ := C.CString(message)
	defer C.free(unsafe.Pointer(message_))
	C.Rtext_editor_add_marker(C.Rid(editor), C.int(line), C.int(from_column), C.int(to_column), C.RMarkerKind(kind), message_)
}

func TextEditorClearMarkers(editor ID) {
	C.Rtext_editor_clear_markers(C.Rid(editor))
}

func TextEditorGetMarkerCount(editor ID) int {
	return int(C.Rtext_editor_get_marker_count(C.Rid(editor)))
}

// TextEditorSetSearch: Sets what is searched for, with RSearchFlags, and shows every match of the visible
// text (theme colors R_COLOR_SEARCH_MATCH and R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with
// a line break finds nothing. NULL or "" clears the search. The selection does not move;
// Rtext_editor_find_next goes to a match.
func TextEditorSetSearch(editor ID, query string, flags uint32) {
	query_ := C.CString(query)
	defer C.free(unsafe.Pointer(query_))
	C.Rtext_editor_set_search(C.Rid(editor), query_, C.Ruint(flags))
}

// TextEditorGetSearch: Returns: The text searched for, "" when there is none.
func TextEditorGetSearch(editor ID) string {
	return C.GoString(C.Rtext_editor_get_search(C.Rid(editor)))
}

// TextEditorGetSearchFlags: Returns: The RSearchFlags of the search.
func TextEditorGetSearchFlags(editor ID) uint32 {
	return uint32(C.Rtext_editor_get_search_flags(C.Rid(editor)))
}

// TextEditorGetSearchError: Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX),
// in English; "" when it is valid. An expression that is not valid finds nothing.
func TextEditorGetSearchError(editor ID) string {
	return C.GoString(C.Rtext_editor_get_search_error(C.Rid(editor)))
}

// TextEditorFindNext: Selects the next match after the selection (or the cursor), going on from the start of
// the text after its end, and scrolls to it. Returns R_FALSE when the text has no match.
func TextEditorFindNext(editor ID) int {
	return int(C.Rtext_editor_find_next(C.Rid(editor)))
}

// TextEditorFindPrevious: The same, toward the start: the match before the selection, from the end of the
// text after its start.
func TextEditorFindPrevious(editor ID) int {
	return int(C.Rtext_editor_find_previous(C.Rid(editor)))
}

// TextEditorGetMatchCount: Returns: The number of matches in the whole text. Counted once per change of the
// text or of the search.
func TextEditorGetMatchCount(editor ID) int {
	return int(C.Rtext_editor_get_match_count(C.Rid(editor)))
}

// TextEditorGetMatchIndex: Returns: The index of the selected match (0 for the first in the text), -1 when
// the selection is not a match.
func TextEditorGetMatchIndex(editor ID) int {
	return int(C.Rtext_editor_get_match_index(C.Rid(editor)))
}

// TextEditorGetMatch: Where a match is: its line and the columns of its first byte and of the byte after it.
// Returns R_FALSE when `index` is out of range.
func TextEditorGetMatch(editor ID, index int) (result int, line int, from_column int, to_column int) {
	var line_ C.int
	var from_column_ C.int
	var to_column_ C.int
	result = int(C.Rtext_editor_get_match(C.Rid(editor), C.int(index), &line_, &from_column_, &to_column_))
	line = int(line_)
	from_column = int(from_column_)
	to_column = int(to_column_)
	return
}

// TextEditorSelectMatch: Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out
// of range.
func TextEditorSelectMatch(editor ID, index int) int {
	return int(C.Rtext_editor_select_match(C.Rid(editor), C.int(index)))
}

// TextEditorReplace: Replaces the selected match by `replacement` (where $1 is a group of a regular
// expression: R_SEARCH_REGEX), as one step of the history, then selects the next match. When the selection is
// not a match, only selects the next one (the user sees what will be replaced). Returns R_TRUE when something
// was replaced. As with Rtext_editor_insert_text, the changed callback is called.
func TextEditorReplace(editor ID, replacement string) int {
	replacement_ := C.CString(replacement)
	defer C.free(unsafe.Pointer(replacement_))
	return int(C.Rtext_editor_replace(C.Rid(editor), replacement_))
}

// TextEditorReplaceAll: Replaces every match by `replacement`, as a single step of the history (one undo puts
// them all back). Returns the number of matches replaced.
func TextEditorReplaceAll(editor ID, replacement string) int {
	replacement_ := C.CString(replacement)
	defer C.free(unsafe.Pointer(replacement_))
	return int(C.Rtext_editor_replace_all(C.Rid(editor), replacement_))
}

// TextEditorShowFind: Opens the find bar of the editor (Ctrl+F), with the row to replace when `replace` is
// R_TRUE (Ctrl+H), and gives it the keyboard. Text selected on one line becomes the text searched for. Its
// texts are English unless the locale has the keys Raven.Find, Raven.Replace, Raven.ReplaceAll,
// Raven.FindNoResults, Raven.FindCount ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
// Raven.FindPrevious, Raven.FindNext, Raven.FindClose and Raven.FindToggleReplace.
func TextEditorShowFind(editor ID, replace int) {
	C.Rtext_editor_show_find(C.Rid(editor), C.int(replace))
}

// TextEditorHideFind: Closes the find bar; the matches are no longer shown, F3 still goes to the next one.
func TextEditorHideFind(editor ID) {
	C.Rtext_editor_hide_find(C.Rid(editor))
}

func TextEditorIsFindShown(editor ID) int {
	return int(C.Rtext_editor_is_find_shown(C.Rid(editor)))
}

// TextEditorSetFindBar: R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3, Cmd+G), which then go
// to the shortcuts of the window: for an application with its own search, built on Rtext_editor_set_search.
// On by default. XML: FindBar="false".
func TextEditorSetFindBar(editor ID, enabled int) {
	C.Rtext_editor_set_find_bar(C.Rid(editor), C.int(enabled))
}

// ThemeSetTokenColor: Color of a kind of token in the theme in use, instead of the one Raven picks for dark
// and for light themes. Theme files set them with <Syntax Keyword="#FF7AB2" String="..."/>.
func ThemeSetTokenColor(token RToken, r float32, g float32, b float32, a float32) {
	C.Rtheme_set_token_color(C.RToken(token), C.float(r), C.float(g), C.float(b), C.float(a))
}

func ThemeGetTokenColor(token RToken) (r float32, g float32, b float32, a float32) {
	var r_ C.float
	var g_ C.float
	var b_ C.float
	var a_ C.float
	C.Rtheme_get_token_color(C.RToken(token), &r_, &g_, &b_, &a_)
	r = float32(r_)
	g = float32(g_)
	b = float32(b_)
	a = float32(a_)
	return
}

// ThemeClearTokenColors: Back to the colors Raven picks.
func ThemeClearTokenColors() {
	C.Rtheme_clear_token_colors()
}

func RichTextEditorCreate() ID {
	return ID(C.Rrich_text_editor_create())
}

// RichTextEditorSetMarkdown: Replaces the document with Markdown (CommonMark: titles, lists, quotes, code,
// emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown.
func RichTextEditorSetMarkdown(editor ID, markdown string) {
	markdown_ := C.CString(markdown)
	defer C.free(unsafe.Pointer(markdown_))
	C.Rrich_text_editor_set_markdown(C.Rid(editor), markdown_)
}

// RichTextEditorGetMarkdown: The document as Markdown; set_markdown gives the same document back. Valid until
// the next call.
func RichTextEditorGetMarkdown(editor ID) string {
	return C.GoString(C.Rrich_text_editor_get_markdown(C.Rid(editor)))
}

// RichTextEditorSetHtml: Replaces the document with HTML, keeping what it can hold. Clears the history. XML:
// Html.
func RichTextEditorSetHtml(editor ID, html string) {
	html_ := C.CString(html)
	defer C.free(unsafe.Pointer(html_))
	C.Rrich_text_editor_set_html(C.Rid(editor), html_)
}

// RichTextEditorGetHtml: The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong,
// em, u, s, code, a). Valid until the next call.
func RichTextEditorGetHtml(editor ID) string {
	return C.GoString(C.Rrich_text_editor_get_html(C.Rid(editor)))
}

// RichTextEditorSetText: Replaces the document with plain text: a paragraph per line. Clears the history.
func RichTextEditorSetText(editor ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rrich_text_editor_set_text(C.Rid(editor), text_)
}

// RichTextEditorGetText: The text without its looks, a line per paragraph. Valid until the next call.
func RichTextEditorGetText(editor ID) string {
	return C.GoString(C.Rrich_text_editor_get_text(C.Rid(editor)))
}

// RichTextEditorInsertText: Types plain text in place of the selection, as one step of the history (the
// changed callback is called).
func RichTextEditorInsertText(editor ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rrich_text_editor_insert_text(C.Rid(editor), text_)
}

// RichTextEditorInsertHtml: Puts HTML in place of the selection, as pasting it would (one step of the
// history).
func RichTextEditorInsertHtml(editor ID, html string) {
	html_ := C.CString(html)
	defer C.free(unsafe.Pointer(html_))
	C.Rrich_text_editor_insert_html(C.Rid(editor), html_)
}

// RichTextEditorInsertMarkdown: Puts Markdown in place of the selection (one step of the history).
func RichTextEditorInsertMarkdown(editor ID, markdown string) {
	markdown_ := C.CString(markdown)
	defer C.free(unsafe.Pointer(markdown_))
	C.Rrich_text_editor_insert_markdown(C.Rid(editor), markdown_)
}

func RichTextEditorGetParagraphCount(editor ID) int {
	return int(C.Rrich_text_editor_get_paragraph_count(C.Rid(editor)))
}

// RichTextEditorGetParagraphText: The text of a paragraph, without its looks. Valid until the next call.
func RichTextEditorGetParagraphText(editor ID, paragraph int) string {
	return C.GoString(C.Rrich_text_editor_get_paragraph_text(C.Rid(editor), C.int(paragraph)))
}

func RichTextEditorGetParagraphBlock(editor ID, paragraph int) RRichTextBlock {
	return RRichTextBlock(C.Rrich_text_editor_get_paragraph_block(C.Rid(editor), C.int(paragraph)))
}

// RichTextEditorGetParagraphIndent: How deep an item of a list is (0: not in another list).
func RichTextEditorGetParagraphIndent(editor ID, paragraph int) int {
	return int(C.Rrich_text_editor_get_paragraph_indent(C.Rid(editor), C.int(paragraph)))
}

// RichTextEditorGetStyleAt: The looks (RRichTextStyle) of the character at `offset` of a paragraph.
func RichTextEditorGetStyleAt(editor ID, paragraph int, offset int) uint32 {
	return uint32(C.Rrich_text_editor_get_style_at(C.Rid(editor), C.int(paragraph), C.int(offset)))
}

// RichTextEditorSetSelection: Selects from the anchor to the caret (equal: no selection, the caret there).
func RichTextEditorSetSelection(editor ID, anchor_paragraph int, anchor_offset int, caret_paragraph int, caret_offset int) {
	C.Rrich_text_editor_set_selection(C.Rid(editor), C.int(anchor_paragraph), C.int(anchor_offset), C.int(caret_paragraph), C.int(caret_offset))
}

func RichTextEditorGetSelection(editor ID) (anchor_paragraph int, anchor_offset int, caret_paragraph int, caret_offset int) {
	var anchor_paragraph_ C.int
	var anchor_offset_ C.int
	var caret_paragraph_ C.int
	var caret_offset_ C.int
	C.Rrich_text_editor_get_selection(C.Rid(editor), &anchor_paragraph_, &anchor_offset_, &caret_paragraph_, &caret_offset_)
	anchor_paragraph = int(anchor_paragraph_)
	anchor_offset = int(anchor_offset_)
	caret_paragraph = int(caret_paragraph_)
	caret_offset = int(caret_offset_)
	return
}

func RichTextEditorSelectAll(editor ID) {
	C.Rrich_text_editor_select_all(C.Rid(editor))
}

// RichTextEditorGetSelectedText: The selected text, without its looks. Valid until the next call.
func RichTextEditorGetSelectedText(editor ID) string {
	return C.GoString(C.Rrich_text_editor_get_selected_text(C.Rid(editor)))
}

// RichTextEditorSetStyle: Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off over the selection;
// with no selection, for what is typed next at the caret.
func RichTextEditorSetStyle(editor ID, style uint32, enabled int) {
	C.Rrich_text_editor_set_style(C.Rid(editor), C.Ruint(style), C.int(enabled))
}

// RichTextEditorToggleStyle: Turns a look off where all the selection has it, else on (Ctrl+B...).
func RichTextEditorToggleStyle(editor ID, style uint32) {
	C.Rrich_text_editor_toggle_style(C.Rid(editor), C.Ruint(style))
}

// RichTextEditorGetStyle: The looks the whole selection has (with no selection: those that what is typed will
// have), R_RICH_TEXT_LINK when some of it is a link.
func RichTextEditorGetStyle(editor ID) uint32 {
	return uint32(C.Rrich_text_editor_get_style(C.Rid(editor)))
}

// RichTextEditorSetBlock: Makes the paragraphs of the selection of a kind. Lines of code lose their looks.
func RichTextEditorSetBlock(editor ID, block RRichTextBlock) {
	C.Rrich_text_editor_set_block(C.Rid(editor), C.RRichTextBlock(block))
}

// RichTextEditorGetBlock: The kind of the paragraph of the caret.
func RichTextEditorGetBlock(editor ID) RRichTextBlock {
	return RRichTextBlock(C.Rrich_text_editor_get_block(C.Rid(editor)))
}

// RichTextEditorIndent: Indents (`levels` > 0) or outdents the items of lists of the selection (Tab,
// Shift+Tab).
func RichTextEditorIndent(editor ID, levels int) {
	C.Rrich_text_editor_indent(C.Rid(editor), C.int(levels))
}

// RichTextEditorSetLink: Makes the selection a link to `url` (NULL or "": no link any more). With no
// selection: the link the caret is in; outside of any, the address is typed as a link.
func RichTextEditorSetLink(editor ID, url string) {
	url_ := C.CString(url)
	defer C.free(unsafe.Pointer(url_))
	C.Rrich_text_editor_set_link(C.Rid(editor), url_)
}

// RichTextEditorGetLink: The address of the link at the caret (or at the start of the selection), NULL when
// there is none.
func RichTextEditorGetLink(editor ID) string {
	return C.GoString(C.Rrich_text_editor_get_link(C.Rid(editor)))
}

// RichTextEditorEditLink: Opens the bar where the address of the link of the selection is typed (Ctrl+K).
func RichTextEditorEditLink(editor ID) {
	C.Rrich_text_editor_edit_link(C.Rid(editor))
}

func RichTextEditorUndo(editor ID) int {
	return int(C.Rrich_text_editor_undo(C.Rid(editor)))
}

func RichTextEditorRedo(editor ID) int {
	return int(C.Rrich_text_editor_redo(C.Rid(editor)))
}

func RichTextEditorCanUndo(editor ID) int {
	return int(C.Rrich_text_editor_can_undo(C.Rid(editor)))
}

func RichTextEditorCanRedo(editor ID) int {
	return int(C.Rrich_text_editor_can_redo(C.Rid(editor)))
}

func RichTextEditorClearHistory(editor ID) {
	C.Rrich_text_editor_clear_history(C.Rid(editor))
}

// RichTextEditorSetReadOnly: The text can be selected and copied, not changed; links follow on a plain click.
// XML: ReadOnly.
func RichTextEditorSetReadOnly(editor ID, read_only int) {
	C.Rrich_text_editor_set_read_only(C.Rid(editor), C.int(read_only))
}

func RichTextEditorIsReadOnly(editor ID) int {
	return int(C.Rrich_text_editor_is_read_only(C.Rid(editor)))
}

// RichTextEditorSetPlaceholder: Text shown while the document is empty. XML: Placeholder.
func RichTextEditorSetPlaceholder(editor ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rrich_text_editor_set_placeholder(C.Rid(editor), text_)
}

// RichTextEditorSetToolbar: Shows or hides the toolbar (shown by default). XML: Toolbar.
func RichTextEditorSetToolbar(editor ID, visible int) {
	C.Rrich_text_editor_set_toolbar(C.Rid(editor), C.int(visible))
}

func RichTextEditorGetToolbar(editor ID) int {
	return int(C.Rrich_text_editor_get_toolbar(C.Rid(editor)))
}

// RichTextEditorSetMarkdownShortcuts: Formats what is typed as Markdown ("# ", "- ", **bold**...), on by
// default. XML: MarkdownShortcuts.
func RichTextEditorSetMarkdownShortcuts(editor ID, enabled int) {
	C.Rrich_text_editor_set_markdown_shortcuts(C.Rid(editor), C.int(enabled))
}

// RichTextEditorSetSpellCheck: Underlines the misspelled words (off by default; widgets/spelling.c, as
// TextEditor). XML: SpellCheck, SpellLanguage.
func RichTextEditorSetSpellCheck(editor ID, enabled int) {
	C.Rrich_text_editor_set_spell_check(C.Rid(editor), C.int(enabled))
}

func RichTextEditorSetSpellLanguage(editor ID, language string) {
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	C.Rrich_text_editor_set_spell_language(C.Rid(editor), language_)
}

// RichTextEditorSetFont: The font of the text (titles are made from it, code is in the monospace font) and
// its size (0: the theme's). XML: Font, TextSize.
func RichTextEditorSetFont(editor ID, font ID, size float32) {
	C.Rrich_text_editor_set_font(C.Rid(editor), C.Rid(font), C.float(size))
}

// RichTextEditorScrollToCaret: Scrolls so that the caret is seen.
func RichTextEditorScrollToCaret(editor ID) {
	C.Rrich_text_editor_scroll_to_caret(C.Rid(editor))
}

// HeaderBarCreate: title Text shown in the bar; NULL shows the title of the window.
func HeaderBarCreate(title string) ID {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	return ID(C.Rheader_bar_create(title_))
}

// HeaderBarSetTitle: title NULL shows the title of the window.
func HeaderBarSetTitle(bar ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rheader_bar_set_title(C.Rid(bar), title_)
}

// HeaderBarSetButtons: buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a
// resizable window.
func HeaderBarSetButtons(bar ID, buttons uint32) {
	C.Rheader_bar_set_buttons(C.Rid(bar), C.Ruint(buttons))
}

// HeaderBarSetButtonSide: side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows. R_HALIGN_LEFT: three
// round colored buttons, as on macOS. Until it is set, the side is the one of the system the program runs on
// (left on macOS, right elsewhere), whatever the look.
func HeaderBarSetButtonSide(bar ID, side RHAlign) {
	C.Rheader_bar_set_button_side(C.Rid(bar), C.RHAlign(side))
}

// HeaderBarSetTitleAlign: align R_HALIGN_CENTER (default) or R_HALIGN_LEFT.
func HeaderBarSetTitleAlign(bar ID, align RHAlign) {
	C.Rheader_bar_set_title_align(C.Rid(bar), C.RHAlign(align))
}

// HeaderBarSetTitleNotch: R_TRUE: the title sits in a dark tab hanging from the top edge of the bar (slanted
// sides, round bottom corners). XML: TitleStyle="Notch".
func HeaderBarSetTitleNotch(bar ID, notch int) {
	C.Rheader_bar_set_title_notch(C.Rid(bar), C.int(notch))
}

// HeaderBarSetBackground: R_FALSE removes the background of the bar: for a header that floats above the
// content (in an Overlay) or sits inside a glass panel.
func HeaderBarSetBackground(bar ID, enabled int) {
	C.Rheader_bar_set_background(C.Rid(bar), C.int(enabled))
}

func DockAreaCreate() ID {
	return ID(C.Rdock_area_create())
}

// DockAreaAddPanel: Adds a panel. The dock area takes ownership of the widget. title Text of its tab. side
// Where it goes. relative A panel of the area to split or to share tabs with, or R_INVALID_ID for the whole
// area (with R_DOCK_TAB: the first group of tabs). size Part of the split space given to the new panel, 0..1
// (0 = a half, or a quarter along the whole area).
func DockAreaAddPanel(area ID, panel ID, title string, side RDockSide, relative ID, size float32) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rdock_area_add_panel(C.Rid(area), C.Rid(panel), title_, C.RDockSide(side), C.Rid(relative), C.float(size))
}

// DockAreaMovePanel: Moves a panel of the area somewhere else in it.
func DockAreaMovePanel(area ID, panel ID, side RDockSide, relative ID, size float32) {
	C.Rdock_area_move_panel(C.Rid(area), C.Rid(panel), C.RDockSide(side), C.Rid(relative), C.float(size))
}

// DockAreaClosePanel: Removes a panel and deletes it.
func DockAreaClosePanel(area ID, panel ID) {
	C.Rdock_area_close_panel(C.Rid(area), C.Rid(panel))
}

func DockAreaSetPanelTitle(area ID, panel ID, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rdock_area_set_panel_title(C.Rid(area), C.Rid(panel), title_)
}

// DockAreaSetPanelIcon: Icon drawn before the title of the tab of a panel (and on the chip while it is
// dragged). texture Texture of the icon, R_INVALID_ID removes it. u0,v0,u1,v1 Region of the texture (0, 0, 1,
// 1 : all of it). tint R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
func DockAreaSetPanelIcon(area ID, panel ID, texture ID, u0 float32, v0 float32, u1 float32, v1 float32, tint int) {
	C.Rdock_area_set_panel_icon(C.Rid(area), C.Rid(panel), C.Rid(texture), C.float(u0), C.float(v0), C.float(u1), C.float(v1), C.int(tint))
}

// DockAreaSetPanelClosable: R_FALSE removes the close button of the tab of a panel. Panels can be closed by
// default.
func DockAreaSetPanelClosable(area ID, panel ID, closable int) {
	C.Rdock_area_set_panel_closable(C.Rid(area), C.Rid(panel), C.int(closable))
}

// DockAreaHidePanel: Takes a panel out of the arrangement without deleting it (a window of an application
// closed from its menu). Its tab disappears and its neighbours take its place; the area remembers where it
// was.
func DockAreaHidePanel(area ID, panel ID) {
	C.Rdock_area_hide_panel(C.Rid(area), C.Rid(panel))
}

// DockAreaOpenPanel: Puts a hidden panel back where it was, and brings its tab to the front (also for a panel
// that is not hidden).
func DockAreaOpenPanel(area ID, panel ID) {
	C.Rdock_area_open_panel(C.Rid(area), C.Rid(panel))
}

// DockAreaIsPanelOpen: Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind
// another tab.
func DockAreaIsPanelOpen(area ID, panel ID) int {
	return int(C.Rdock_area_is_panel_open(C.Rid(area), C.Rid(panel)))
}

// DockAreaSetCloseHides: R_TRUE: the close button of a tab hides its panel (Rdock_area_hide_panel) instead of
// deleting it. XML: CloseHides="true". The close callback is asked first either way.
func DockAreaSetCloseHides(area ID, hides int) {
	C.Rdock_area_set_close_hides(C.Rid(area), C.int(hides))
}

// DockAreaShowPanel: Brings the tab of a panel to the front.
func DockAreaShowPanel(area ID, panel ID) {
	C.Rdock_area_show_panel(C.Rid(area), C.Rid(panel))
}

// DockAreaIsPanelShown: Returns: R_TRUE when the panel is the one shown in its group of tabs.
func DockAreaIsPanelShown(area ID, panel ID) int {
	return int(C.Rdock_area_is_panel_shown(C.Rid(area), C.Rid(panel)))
}

// DockAreaSetMovable: R_FALSE stops the user from moving the panels (the borders can still be dragged).
func DockAreaSetMovable(area ID, movable int) {
	C.Rdock_area_set_movable(C.Rid(area), C.int(movable))
}

// DockAreaSaveLayout: Describes how the panels are arranged, as a short text to keep in a settings file.
// Panels are named by their widget name (Rwidget_set_name): unnamed panels are not part of the description.
// Returns: A string valid until the next call.
func DockAreaSaveLayout(area ID) string {
	return C.GoString(C.Rdock_area_save_layout(C.Rid(area)))
}

// DockAreaLoadLayout: Arranges the panels as a saved description says. Panels of the area that the
// description does not name keep a place; names it has that match no panel are ignored in legacy
// descriptions. Versioned descriptions with floating cards reject unknown or duplicate names. Returns:
// R_FALSE when the text is not a layout (nothing is changed).
func DockAreaLoadLayout(area ID, layout string) int {
	layout_ := C.CString(layout)
	defer C.free(unsafe.Pointer(layout_))
	return int(C.Rdock_area_load_layout(C.Rid(area), layout_))
}

// DockAreaSetTearable: Tearing: a tab dragged out of the area takes its panel to a window of its own (a
// floating area of the same family), and a tab dragged from such a window over the area docks it back where
// it is dropped. A double click on the tab of a floating window, or closing that window, puts its panels back
// where they were. Dragging the only tab of a floating window moves the window. R_TRUE by default; XML:
// Tearable="false". The functions of this area that take a panel also work on its panels that are in floating
// windows.
func DockAreaSetTearable(area ID, tearable int) {
	C.Rdock_area_set_tearable(C.Rid(area), C.int(tearable))
}

func DockAreaIsTearable(area ID) int {
	return int(C.Rdock_area_is_tearable(C.Rid(area)))
}

// DockAreaSetFloatMode: Default for future floats/tears; existing floating panels keep their mode.
func DockAreaSetFloatMode(area ID, mode RDockFloatMode) {
	C.Rdock_area_set_float_mode(C.Rid(area), C.RDockFloatMode(mode))
}

// DockAreaFloatPanel: Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y.
// Returns its containing window.
func DockAreaFloatPanel(area ID, panel ID, x int, y int) ID {
	return ID(C.Rdock_area_float_panel(C.Rid(area), C.Rid(panel), C.int(x), C.int(y)))
}

// DockAreaDockPanel: A floating panel goes back where it was in the area.
func DockAreaDockPanel(area ID, panel ID) {
	C.Rdock_area_dock_panel(C.Rid(area), C.Rid(panel))
}

// DockAreaGetPanelWindow: The window a floating panel is in, R_INVALID_ID when it is docked in the area.
func DockAreaGetPanelWindow(area ID, panel ID) ID {
	return ID(C.Rdock_area_get_panel_window(C.Rid(area), C.Rid(panel)))
}

func IslandCreate() ID {
	return ID(C.Risland_create())
}

// IslandSetExpanded: Unfolds or folds the island. The changed callback is not called.
func IslandSetExpanded(island ID, expanded int) {
	C.Risland_set_expanded(C.Rid(island), C.int(expanded))
}

func IslandIsExpanded(island ID) int {
	return int(C.Risland_is_expanded(C.Rid(island)))
}

// IslandExpandFor: Unfolds the island, and folds it back by itself after a while: to tell something to the
// user. It stays open while the pointer is on it.
func IslandExpandFor(island ID, seconds float64) {
	C.Risland_expand_for(C.Rid(island), C.double(seconds))
}

// IslandSetExpandOnHover: R_TRUE (default): the island unfolds under the pointer and folds back when it
// leaves.
func IslandSetExpandOnHover(island ID, enabled int) {
	C.Risland_set_expand_on_hover(C.Rid(island), C.int(enabled))
}

// IslandSetExpandOnClick: R_TRUE (default): a click on the island unfolds or folds it.
func IslandSetExpandOnClick(island ID, enabled int) {
	C.Risland_set_expand_on_click(C.Rid(island), C.int(enabled))
}

// IslandSetAttached: R_TRUE gives the island square upper corners: a notch that hangs from the edge it
// touches, instead of a capsule that floats under it.
func IslandSetAttached(island ID, attached int) {
	C.Risland_set_attached(C.Rid(island), C.int(attached))
}

// IslandSetNotch: R_TRUE: on a screen with a camera housing at its top (the notch of a MacBook), the island
// of a window (Rwindow_set_island) lives in the housing itself, in a window of its own anchored to the
// screen: it stays there when the window is moved, and takes the mouse and the keyboard as usual. Folded, it
// is the housing grown into two ears: the first Spacer of its folded content becomes the room of the camera
// (what is before it shows on the left, what is after on the right). Unfolded, its content starts under the
// camera. It is in the housing while its window is the last one of the application the user worked in, is
// shown, and is on that screen; it goes back into its window otherwise, and on the window systems and screens
// without a housing (where nothing changes). XML: Notch="true".
func IslandSetNotch(island ID, enabled int) {
	C.Risland_set_notch(C.Rid(island), C.int(enabled))
}

func IslandGetNotch(island ID) int {
	return int(C.Risland_get_notch(C.Rid(island)))
}

// IslandIsInNotch: R_TRUE while the island is in the camera housing of the screen.
func IslandIsInNotch(island ID) int {
	return int(C.Risland_is_in_notch(C.Rid(island)))
}

// WindowSetIsland: Shows a widget (usually an island) floating at the top of a window, in the middle, above
// its content. The window takes ownership; the previous one is deleted. R_INVALID_ID removes it. The padding
// of its slot (Rslot_set_padding) is its distance from the top edge.
func WindowSetIsland(window ID, widget ID) {
	C.Rwindow_set_island(C.Rid(window), C.Rid(widget))
}

func WindowGetIsland(window ID) ID {
	return ID(C.Rwindow_get_island(C.Rid(window)))
}

// WindowSetTaskbarProgress: A progress bar on the icon of the application: on the button of the window in the
// taskbar (Windows), on the icon in the Dock (macOS), on the launcher (Linux). There is one icon for the
// whole application in the Dock and the launchers: the last window that set it is shown. value From 0 to 1
// (not used by NONE and INDETERMINATE). Returns: R_FALSE where the system shows no progress.
func WindowSetTaskbarProgress(window ID, state RTaskbarProgress, value float32) int {
	return int(C.Rwindow_set_taskbar_progress(C.Rid(window), C.RTaskbarProgress(state), C.float(value)))
}

// WindowRequestAttention: Asks the user to look at the window when it is not the active one: its taskbar
// button flashes (Windows), the icon bounces in the Dock (macOS), the window is marked urgent (X11, the
// launchers of Linux). `critical`: until the user comes to the window; otherwise a few times. Nothing happens
// when the window is already the active one.
func WindowRequestAttention(window ID, critical int) int {
	return int(C.Rwindow_request_attention(C.Rid(window), C.int(critical)))
}

// TaskbarSetBadge: A short text on the icon of the application: a number of unread messages, "!". macOS: the
// badge of the Dock. Windows: a small round icon on the taskbar buttons of the windows, drawn from the text
// (one to three characters fit). Linux: a number only (the text is read as one; anything else shows nothing).
// NULL or "": no badge.
func TaskbarSetBadge(text string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return int(C.Rtaskbar_set_badge(text_))
}

// TaskbarSetMenu: The menu of the icon of the application in the Dock (macOS), above the entries of the
// system. A MENU without a parent: its MenuItems fire as when chosen in a window (clicked callback, action),
// and what changes in it shows the next time the menu opens. R_INVALID_ID: none. R_FALSE where the system has
// no such menu.
func TaskbarSetMenu(menu ID) int {
	return int(C.Rtaskbar_set_menu(C.Rid(menu)))
}

// TrayIsSupported: Returns: R_TRUE when the system shows tray icons: always on Windows and macOS; on Linux,
// when a host of StatusNotifierItem runs (the panel of the desktop). An icon made where none runs yet appears
// when one starts.
func TrayIsSupported() int {
	return int(C.Rtray_is_supported())
}

// TrayCreate: Puts an icon of the application beside the clock. While one exists, the application goes on
// running when its last window closes (Ris_running): Rquit (or the action app.quit) ends it. Returns:
// R_INVALID_ID where the system has none.
func TrayCreate() ID {
	return ID(C.Rtray_create())
}

func TrayDestroy(tray ID) {
	C.Rtray_destroy(C.Rid(tray))
}

func TrayIsValid(tray ID) int {
	return int(C.Rtray_is_valid(C.Rid(tray)))
}

// TraySetTooltip: The text shown when the pointer rests on the icon (and its title for the Linux panels).
func TraySetTooltip(tray ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtray_set_tooltip(C.Rid(tray), text_)
}

// TraySetMenu: The menu the system shows for the icon: on a right click (Windows, Linux), on a click (macOS).
// A MENU without a parent, whose MenuItems fire as when chosen in a window; what changes in it shows the next
// time it opens. R_INVALID_ID: none.
func TraySetMenu(tray ID, menu ID) {
	C.Rtray_set_menu(C.Rid(tray), C.Rid(menu))
}

// TraySetTitle: A short text shown beside the icon (macOS menu bar), drawn by the system in its own font and
// colors; the item widens to fit it. NULL or "": the icon alone. Systems that show no text there ignore it
// (the tooltip is the place for it).
func TraySetTitle(tray ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rtray_set_title(C.Rid(tray), text_)
}

// TrayGetRect: Where the icon is on the screen, in the units and coordinates of Rwindow_set_position (a
// window can then open just under it). Returns: R_FALSE when the system does not tell (the outputs are then
// 0).
func TrayGetRect(tray ID) (result int, x int, y int, width int, height int) {
	var x_ C.int
	var y_ C.int
	var width_ C.int
	var height_ C.int
	result = int(C.Rtray_get_rect(C.Rid(tray), &x_, &y_, &width_, &height_))
	x = int(x_)
	y = int(y_)
	width = int(width_)
	height = int(height_)
	return
}

func ColorPickerCreate() ID {
	return ID(C.Rcolor_picker_create())
}

// ColorPickerSetColor: Sets the color (0..1 each). The callback is not called.
func ColorPickerSetColor(picker ID, r float32, g float32, b float32, a float32) {
	C.Rcolor_picker_set_color(C.Rid(picker), C.float(r), C.float(g), C.float(b), C.float(a))
}

func ColorPickerGetColor(picker ID) (r float32, g float32, b float32, a float32) {
	var r_ C.float
	var g_ C.float
	var b_ C.float
	var a_ C.float
	C.Rcolor_picker_get_color(C.Rid(picker), &r_, &g_, &b_, &a_)
	r = float32(r_)
	g = float32(g_)
	b = float32(b_)
	a = float32(a_)
	return
}

// ColorPickerSetHsv: The same color as hue (0..360), saturation and value (0..1). The picker remembers the
// hue of a gray and the saturation of black, which red, green and blue cannot tell.
func ColorPickerSetHsv(picker ID, hue float32, saturation float32, value float32) {
	C.Rcolor_picker_set_hsv(C.Rid(picker), C.float(hue), C.float(saturation), C.float(value))
}

func ColorPickerGetHsv(picker ID) (hue float32, saturation float32, value float32) {
	var hue_ C.float
	var saturation_ C.float
	var value_ C.float
	C.Rcolor_picker_get_hsv(C.Rid(picker), &hue_, &saturation_, &value_)
	hue = float32(hue_)
	saturation = float32(saturation_)
	value = float32(value_)
	return
}

// ColorPickerSetHex: Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the '#' may be left out) or
// one of the color names of the XML attributes. A code without opacity leaves the opacity as it is. Returns:
// R_FALSE when the text is not a color (the color is unchanged).
func ColorPickerSetHex(picker ID, text string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return int(C.Rcolor_picker_set_hex(C.Rid(picker), text_))
}

// ColorPickerGetHex: Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until
// the color changes.
func ColorPickerGetHex(picker ID) string {
	return C.GoString(C.Rcolor_picker_get_hex(C.Rid(picker)))
}

// ColorPickerSetAlphaEnabled: R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors
// are opaque.
func ColorPickerSetAlphaEnabled(picker ID, enabled int) {
	C.Rcolor_picker_set_alpha_enabled(C.Rid(picker), C.int(enabled))
}

// ColorPickerSetPreviousColor: The color shown next to the current one, to compare with what was there
// before: clicking it comes back to it. Rcolor_picker_set_color does not change it; a popup picker takes it
// when it opens.
func ColorPickerSetPreviousColor(picker ID, r float32, g float32, b float32, a float32) {
	C.Rcolor_picker_set_previous_color(C.Rid(picker), C.float(r), C.float(g), C.float(b), C.float(a))
}

// ColorPickerAddSwatch: Adds a color to the row of swatches: one click takes it.
func ColorPickerAddSwatch(picker ID, r float32, g float32, b float32, a float32) {
	C.Rcolor_picker_add_swatch(C.Rid(picker), C.float(r), C.float(g), C.float(b), C.float(a))
}

func ColorPickerClearSwatches(picker ID) {
	C.Rcolor_picker_clear_swatches(C.Rid(picker))
}

func ColorPickerGetSwatchCount(picker ID) int {
	return int(C.Rcolor_picker_get_swatch_count(C.Rid(picker)))
}

// ColorPickerSetPopup: R_TRUE turns the widget into a swatch that opens the picker in a popup.
func ColorPickerSetPopup(picker ID, popup int) {
	C.Rcolor_picker_set_popup(C.Rid(picker), C.int(popup))
}

// ColorPickerSetCompact: R_TRUE hides the code and the numbers: only the square, the strips and the swatches.
func ColorPickerSetCompact(picker ID, compact int) {
	C.Rcolor_picker_set_compact(C.Rid(picker), C.int(compact))
}

// ColorRgbToHsv: Red, green, blue (0..1) to hue (0..360), saturation, value (0..1).
func ColorRgbToHsv(r float32, g float32, b float32) (hue float32, saturation float32, value float32) {
	var hue_ C.float
	var saturation_ C.float
	var value_ C.float
	C.Rcolor_rgb_to_hsv(C.float(r), C.float(g), C.float(b), &hue_, &saturation_, &value_)
	hue = float32(hue_)
	saturation = float32(saturation_)
	value = float32(value_)
	return
}

func ColorHsvToRgb(hue float32, saturation float32, value float32) (r float32, g float32, b float32) {
	var r_ C.float
	var g_ C.float
	var b_ C.float
	C.Rcolor_hsv_to_rgb(C.float(hue), C.float(saturation), C.float(value), &r_, &g_, &b_)
	r = float32(r_)
	g = float32(g_)
	b = float32(b_)
	return
}

func TimelineCreate() ID {
	return ID(C.Rtimeline_create())
}

// TimelineSetDuration: Length of the sequence. The view and the playhead stay within 0 .. duration.
func TimelineSetDuration(timeline ID, seconds float64) {
	C.Rtimeline_set_duration(C.Rid(timeline), C.double(seconds))
}

func TimelineGetDuration(timeline ID) float64 {
	return float64(C.Rtimeline_get_duration(C.Rid(timeline)))
}

// TimelineSetTime: Moves the playhead. The time callback is not called.
func TimelineSetTime(timeline ID, seconds float64) {
	C.Rtimeline_set_time(C.Rid(timeline), C.double(seconds))
}

func TimelineGetTime(timeline ID) float64 {
	return float64(C.Rtimeline_get_time(C.Rid(timeline)))
}

// TimelineSetFrameRate: Frames per second. With a frame rate the ruler counts in frames ("2:12" is second 2,
// frame 12) and everything snaps to frames; 0 (default) counts in seconds and snaps to the marks of the
// ruler.
func TimelineSetFrameRate(timeline ID, frames_per_second float64) {
	C.Rtimeline_set_frame_rate(C.Rid(timeline), C.double(frames_per_second))
}

func TimelineGetFrameRate(timeline ID) float64 {
	return float64(C.Rtimeline_get_frame_rate(C.Rid(timeline)))
}

// TimelineSetSnapping: R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one
// move).
func TimelineSetSnapping(timeline ID, enabled int) {
	C.Rtimeline_set_snapping(C.Rid(timeline), C.int(enabled))
}

// TimelineSetView: The part of the sequence that is shown. Zooming is showing less.
func TimelineSetView(timeline ID, start float64, end float64) {
	C.Rtimeline_set_view(C.Rid(timeline), C.double(start), C.double(end))
}

func TimelineGetView(timeline ID) (start float64, end float64) {
	var start_ C.double
	var end_ C.double
	C.Rtimeline_get_view(C.Rid(timeline), &start_, &end_)
	start = float64(start_)
	end = float64(end_)
	return
}

// TimelineSetPlaying: Makes the playhead run by itself, at the speed of the clock, calling the time callback
// at each frame; at the end it stops, or starts again with Rtimeline_set_loop.
func TimelineSetPlaying(timeline ID, playing int) {
	C.Rtimeline_set_playing(C.Rid(timeline), C.int(playing))
}

func TimelineIsPlaying(timeline ID) int {
	return int(C.Rtimeline_is_playing(C.Rid(timeline)))
}

func TimelineSetLoop(timeline ID, loop int) {
	C.Rtimeline_set_loop(C.Rid(timeline), C.int(loop))
}

// TimelineSetHeaderWidth: Width of the column of the names of the tracks. 0 (default): fits the longest name.
func TimelineSetHeaderWidth(timeline ID, width float32) {
	C.Rtimeline_set_header_width(C.Rid(timeline), C.float(width))
}

// TimelineGetHeaderWidth: Returns: The width of the column of the names, as laid out now.
func TimelineGetHeaderWidth(timeline ID) float32 {
	return float32(C.Rtimeline_get_header_width(C.Rid(timeline)))
}

// TimelineSetRulerHeight: Height of the ruler of time (and of the markers' flags band). 0 (default):
// automatic.
func TimelineSetRulerHeight(timeline ID, height float32) {
	C.Rtimeline_set_ruler_height(C.Rid(timeline), C.float(height))
}

func TimelineGetRulerHeight(timeline ID) float32 {
	return float32(C.Rtimeline_get_ruler_height(C.Rid(timeline)))
}

// TimelineSetDefaultTrackHeight: Height of the tracks that have none of their own
// (Rtimeline_set_track_height). 0 (default): automatic.
func TimelineSetDefaultTrackHeight(timeline ID, height float32) {
	C.Rtimeline_set_default_track_height(C.Rid(timeline), C.float(height))
}

func TimelineGetDefaultTrackHeight(timeline ID) float32 {
	return float32(C.Rtimeline_get_default_track_height(C.Rid(timeline)))
}

// TimelineAddTrack: Returns: The track, or 0. Tracks are shown in the order they were added.
func TimelineAddTrack(timeline ID, name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rtimeline_add_track(C.Rid(timeline), name_))
}

// TimelineRemoveTrack: Removes a track and everything on it.
func TimelineRemoveTrack(timeline ID, track int) {
	C.Rtimeline_remove_track(C.Rid(timeline), C.int(track))
}

func TimelineGetTrackCount(timeline ID) int {
	return int(C.Rtimeline_get_track_count(C.Rid(timeline)))
}

// TimelineGetTrack: Returns: The index-th track from the top, or 0.
func TimelineGetTrack(timeline ID, index int) int {
	return int(C.Rtimeline_get_track(C.Rid(timeline), C.int(index)))
}

func TimelineSetTrackName(timeline ID, track int, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rtimeline_set_track_name(C.Rid(timeline), C.int(track), name_)
}

func TimelineGetTrackName(timeline ID, track int) string {
	return C.GoString(C.Rtimeline_get_track_name(C.Rid(timeline), C.int(track)))
}

// TimelineSetTrackColor: Color of the clips and keys of the track that have none of their own.
func TimelineSetTrackColor(timeline ID, track int, r float32, g float32, b float32) {
	C.Rtimeline_set_track_color(C.Rid(timeline), C.int(track), C.float(r), C.float(g), C.float(b))
}

// TimelineSetTrackHeight: Height of the track in logical units; 0 = the default.
func TimelineSetTrackHeight(timeline ID, track int, height float32) {
	C.Rtimeline_set_track_height(C.Rid(timeline), C.int(track), C.float(height))
}

// TimelineSetTrackLocked: A locked track shows its items but does not let the user change them.
func TimelineSetTrackLocked(timeline ID, track int, locked int) {
	C.Rtimeline_set_track_locked(C.Rid(timeline), C.int(track), C.int(locked))
}

// TimelineSetTrackMuted: A muted track is drawn dimmed; what muting means is up to the application.
func TimelineSetTrackMuted(timeline ID, track int, muted int) {
	C.Rtimeline_set_track_muted(C.Rid(timeline), C.int(track), C.int(muted))
}

// TimelineSetTrackStyle: A property of the look of a track: "ClipStyle" (Solid, Gradient, Tint, Outline),
// "KeyShape" (Diamond, Circle, Square...), "KeySize", "ClipRadius", "Background" (its lane), or a part and a
// property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back the one of the timeline. Returns:
// R_FALSE when the name or the value is not one.
func TimelineSetTrackStyle(timeline ID, track int, property string, value string) int {
	property_ := C.CString(property)
	defer C.free(unsafe.Pointer(property_))
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	return int(C.Rtimeline_set_track_style(C.Rid(timeline), C.int(track), property_, value_))
}

func TimelineIsTrackMuted(timeline ID, track int) int {
	return int(C.Rtimeline_is_track_muted(C.Rid(timeline), C.int(track)))
}

// TimelineAddClip: Returns: The clip, or 0 when the track does not exist.
func TimelineAddClip(timeline ID, track int, start float64, length float64, label string) int {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	return int(C.Rtimeline_add_clip(C.Rid(timeline), C.int(track), C.double(start), C.double(length), label_))
}

// TimelineAddKey: Returns: The key, or 0.
func TimelineAddKey(timeline ID, track int, time float64) int {
	return int(C.Rtimeline_add_key(C.Rid(timeline), C.int(track), C.double(time)))
}

// TimelineAddMarker: A named moment of the whole sequence, shown on the ruler and across the tracks.
func TimelineAddMarker(timeline ID, time float64, label string) int {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	return int(C.Rtimeline_add_marker(C.Rid(timeline), C.double(time), label_))
}

func TimelineRemoveItem(timeline ID, item int) {
	C.Rtimeline_remove_item(C.Rid(timeline), C.int(item))
}

// TimelineClear: Removes every track, clip, key and marker.
func TimelineClear(timeline ID) {
	C.Rtimeline_clear(C.Rid(timeline))
}

func TimelineGetItemType(timeline ID, item int) RTimelineItem {
	return RTimelineItem(C.Rtimeline_get_item_type(C.Rid(timeline), C.int(item)))
}

// TimelineGetItemTrack: Returns: The track of a clip or of a key; 0 for a marker.
func TimelineGetItemTrack(timeline ID, item int) int {
	return int(C.Rtimeline_get_item_track(C.Rid(timeline), C.int(item)))
}

func TimelineGetItemStart(timeline ID, item int) float64 {
	return float64(C.Rtimeline_get_item_start(C.Rid(timeline), C.int(item)))
}

// TimelineGetItemLength: Returns: The length of a clip; 0 for a key or a marker.
func TimelineGetItemLength(timeline ID, item int) float64 {
	return float64(C.Rtimeline_get_item_length(C.Rid(timeline), C.int(item)))
}

// TimelineSetItem: Moves an item: to another track (0 = keep), another start, another length (clips; negative
// = keep).
func TimelineSetItem(timeline ID, item int, track int, start float64, length float64) {
	C.Rtimeline_set_item(C.Rid(timeline), C.int(item), C.int(track), C.double(start), C.double(length))
}

func TimelineSetItemLabel(timeline ID, item int, label string) {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	C.Rtimeline_set_item_label(C.Rid(timeline), C.int(item), label_)
}

func TimelineGetItemLabel(timeline ID, item int) string {
	return C.GoString(C.Rtimeline_get_item_label(C.Rid(timeline), C.int(item)))
}

func TimelineSetItemColor(timeline ID, item int, r float32, g float32, b float32) {
	C.Rtimeline_set_item_color(C.Rid(timeline), C.int(item), C.float(r), C.float(g), C.float(b))
}

// TimelineSetItemStyle: A property of the look of one clip, key or marker: "Style" (Solid, Gradient, Tint,
// Outline: clips), "Shape" (keys), or any property of its part ("Background", "BorderColor", "Glow",
// "CornerRadius", "Foreground" for its label...).
func TimelineSetItemStyle(timeline ID, item int, property string, value string) int {
	property_ := C.CString(property)
	defer C.free(unsafe.Pointer(property_))
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	return int(C.Rtimeline_set_item_style(C.Rid(timeline), C.int(item), property_, value_))
}

// TimelineSetPreset: The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML).
func TimelineSetPreset(timeline ID, preset RVisualPreset) {
	C.Rtimeline_set_preset(C.Rid(timeline), C.RVisualPreset(preset))
}

func TimelineGetPreset(timeline ID) RVisualPreset {
	return RVisualPreset(C.Rtimeline_get_preset(C.Rid(timeline)))
}

func TimelineGetItemCount(timeline ID) int {
	return int(C.Rtimeline_get_item_count(C.Rid(timeline)))
}

// TimelineGetItem: Returns: The index-th item, in the order they were added, or 0.
func TimelineGetItem(timeline ID, index int) int {
	return int(C.Rtimeline_get_item(C.Rid(timeline), C.int(index)))
}

// TimelineSelect: Selects an item, alone or (add) with the ones already selected.
func TimelineSelect(timeline ID, item int, add int) {
	C.Rtimeline_select(C.Rid(timeline), C.int(item), C.int(add))
}

func TimelineClearSelection(timeline ID) {
	C.Rtimeline_clear_selection(C.Rid(timeline))
}

func TimelineIsSelected(timeline ID, item int) int {
	return int(C.Rtimeline_is_selected(C.Rid(timeline), C.int(item)))
}

func TimelineGetSelectionCount(timeline ID) int {
	return int(C.Rtimeline_get_selection_count(C.Rid(timeline)))
}

func TimelineGetSelected(timeline ID, index int) int {
	return int(C.Rtimeline_get_selected(C.Rid(timeline), C.int(index)))
}

func NodeGraphCreate() ID {
	return ID(C.Rnode_graph_create())
}

// NodeGraphAddNode: x,y Top-left corner of the node, in the units of the canvas.
func NodeGraphAddNode(graph ID, title string, x float32, y float32) int {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	return int(C.Rnode_graph_add_node(C.Rid(graph), title_, C.float(x), C.float(y)))
}

// NodeGraphRemoveNode: Removes a node, its pins, their links, and the widget it holds.
func NodeGraphRemoveNode(graph ID, node int) {
	C.Rnode_graph_remove_node(C.Rid(graph), C.int(node))
}

func NodeGraphClear(graph ID) {
	C.Rnode_graph_clear(C.Rid(graph))
}

func NodeGraphGetNodeCount(graph ID) int {
	return int(C.Rnode_graph_get_node_count(C.Rid(graph)))
}

func NodeGraphGetNode(graph ID, index int) int {
	return int(C.Rnode_graph_get_node(C.Rid(graph), C.int(index)))
}

func NodeGraphSetNodeTitle(graph ID, node int, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rnode_graph_set_node_title(C.Rid(graph), C.int(node), title_)
}

func NodeGraphGetNodeTitle(graph ID, node int) string {
	return C.GoString(C.Rnode_graph_get_node_title(C.Rid(graph), C.int(node)))
}

func NodeGraphSetNodePosition(graph ID, node int, x float32, y float32) {
	C.Rnode_graph_set_node_position(C.Rid(graph), C.int(node), C.float(x), C.float(y))
}

func NodeGraphGetNodePosition(graph ID, node int) (x float32, y float32) {
	var x_ C.float
	var y_ C.float
	C.Rnode_graph_get_node_position(C.Rid(graph), C.int(node), &x_, &y_)
	x = float32(x_)
	y = float32(y_)
	return
}

// NodeGraphGetNodeSize: Size of a node on the canvas: Raven works it out from its title, its pins and its
// content.
func NodeGraphGetNodeSize(graph ID, node int) (width float32, height float32) {
	var width_ C.float
	var height_ C.float
	C.Rnode_graph_get_node_size(C.Rid(graph), C.int(node), &width_, &height_)
	width = float32(width_)
	height = float32(height_)
	return
}

// NodeGraphSetNodeColor: Color of the header of the node; without one it takes the accent color of the theme.
func NodeGraphSetNodeColor(graph ID, node int, r float32, g float32, b float32) {
	C.Rnode_graph_set_node_color(C.Rid(graph), C.int(node), C.float(r), C.float(g), C.float(b))
}

// NodeGraphSetNodeStyle: A property of the look of one node: "HeaderStyle" (Solid, Gradient, Stripe, Tint,
// None), "HeaderColor", "TitleColor", "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
// "Icon" (an image file shown before its title), or a part and a property ("Header.Gradient",
// "Node.ShadowSize"). "" or "Default" gives back the one of the graph. Returns: R_FALSE when the name or the
// value is not one.
func NodeGraphSetNodeStyle(graph ID, node int, property string, value string) int {
	property_ := C.CString(property)
	defer C.free(unsafe.Pointer(property_))
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	return int(C.Rnode_graph_set_node_style(C.Rid(graph), C.int(node), property_, value_))
}

// NodeGraphSetNodeContent: Puts a widget inside the node, under its pins: the graph owns it from now on.
// R_INVALID_ID removes (and deletes) the one it had.
func NodeGraphSetNodeContent(graph ID, node int, widget ID) {
	C.Rnode_graph_set_node_content(C.Rid(graph), C.int(node), C.Rid(widget))
}

func NodeGraphGetNodeContent(graph ID, node int) ID {
	return ID(C.Rnode_graph_get_node_content(C.Rid(graph), C.int(node)))
}

// NodeGraphSetNodeName: Name of the node, the `Name` of its XML element: what <Link From="name.pin"> and
// Rnode_graph_find_node look for. Not shown.
func NodeGraphSetNodeName(graph ID, node int, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rnode_graph_set_node_name(C.Rid(graph), C.int(node), name_)
}

func NodeGraphGetNodeName(graph ID, node int) string {
	return C.GoString(C.Rnode_graph_get_node_name(C.Rid(graph), C.int(node)))
}

// NodeGraphFindNode: Returns: The node of that name, or 0.
func NodeGraphFindNode(graph ID, name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rnode_graph_find_node(C.Rid(graph), name_))
}

// NodeGraphAddInput: type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0.
func NodeGraphAddInput(graph ID, node int, label string, type_ string) int {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	type__ := C.CString(type_)
	defer C.free(unsafe.Pointer(type__))
	return int(C.Rnode_graph_add_input(C.Rid(graph), C.int(node), label_, type__))
}

func NodeGraphAddOutput(graph ID, node int, label string, type_ string) int {
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	type__ := C.CString(type_)
	defer C.free(unsafe.Pointer(type__))
	return int(C.Rnode_graph_add_output(C.Rid(graph), C.int(node), label_, type__))
}

func NodeGraphRemovePin(graph ID, pin int) {
	C.Rnode_graph_remove_pin(C.Rid(graph), C.int(pin))
}

func NodeGraphGetPinNode(graph ID, pin int) int {
	return int(C.Rnode_graph_get_pin_node(C.Rid(graph), C.int(pin)))
}

func NodeGraphIsPinOutput(graph ID, pin int) int {
	return int(C.Rnode_graph_is_pin_output(C.Rid(graph), C.int(pin)))
}

func NodeGraphGetPinLabel(graph ID, pin int) string {
	return C.GoString(C.Rnode_graph_get_pin_label(C.Rid(graph), C.int(pin)))
}

func NodeGraphGetPinType(graph ID, pin int) string {
	return C.GoString(C.Rnode_graph_get_pin_type(C.Rid(graph), C.int(pin)))
}

// NodeGraphSetPinName: Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one
// answers to its label.
func NodeGraphSetPinName(graph ID, pin int, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rnode_graph_set_pin_name(C.Rid(graph), C.int(pin), name_)
}

// NodeGraphFindPin: Returns: The pin of a node with that name (or label), or 0.
func NodeGraphFindPin(graph ID, node int, name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rnode_graph_find_pin(C.Rid(graph), C.int(node), name_))
}

// NodeGraphGetPinPosition: Where a pin is on the canvas (the middle of its dot).
func NodeGraphGetPinPosition(graph ID, pin int) (x float32, y float32) {
	var x_ C.float
	var y_ C.float
	C.Rnode_graph_get_pin_position(C.Rid(graph), C.int(pin), &x_, &y_)
	x = float32(x_)
	y = float32(y_)
	return
}

// NodeGraphGetInput: Returns: The index-th input (or output) of a node, or 0.
func NodeGraphGetInput(graph ID, node int, index int) int {
	return int(C.Rnode_graph_get_input(C.Rid(graph), C.int(node), C.int(index)))
}

func NodeGraphGetOutput(graph ID, node int, index int) int {
	return int(C.Rnode_graph_get_output(C.Rid(graph), C.int(node), C.int(index)))
}

// NodeGraphSetTypeColor: Color of the pins of a type and of the links between them.
func NodeGraphSetTypeColor(graph ID, type_ string, r float32, g float32, b float32) {
	type__ := C.CString(type_)
	defer C.free(unsafe.Pointer(type__))
	C.Rnode_graph_set_type_color(C.Rid(graph), type__, C.float(r), C.float(g), C.float(b))
}

// NodeGraphSetTypeStyle: A property of the pins of a type and of their links: "Shape" (Circle, Ring, Square,
// Diamond, Triangle, Arrow), "Size", "Glow", "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth",
// "LinkGlow".
func NodeGraphSetTypeStyle(graph ID, type_ string, property string, value string) int {
	type__ := C.CString(type_)
	defer C.free(unsafe.Pointer(type__))
	property_ := C.CString(property)
	defer C.free(unsafe.Pointer(property_))
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	return int(C.Rnode_graph_set_type_style(C.Rid(graph), type__, property_, value_))
}

// NodeGraphSetPinStyle: The same for one pin ("Shape", "Size", "Glow", "Color").
func NodeGraphSetPinStyle(graph ID, pin int, property string, value string) int {
	property_ := C.CString(property)
	defer C.free(unsafe.Pointer(property_))
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	return int(C.Rnode_graph_set_pin_style(C.Rid(graph), C.int(pin), property_, value_))
}

// NodeGraphConnect: Links an output to an input, as the user does by dragging. The connect callback is not
// asked. Returns: The link; 0 when the pins cannot be linked (two inputs, the same node, different types).
func NodeGraphConnect(graph ID, output_pin int, input_pin int) int {
	return int(C.Rnode_graph_connect(C.Rid(graph), C.int(output_pin), C.int(input_pin)))
}

func NodeGraphDisconnect(graph ID, link int) {
	C.Rnode_graph_disconnect(C.Rid(graph), C.int(link))
}

func NodeGraphGetLinkCount(graph ID) int {
	return int(C.Rnode_graph_get_link_count(C.Rid(graph)))
}

func NodeGraphGetLink(graph ID, index int) int {
	return int(C.Rnode_graph_get_link(C.Rid(graph), C.int(index)))
}

func NodeGraphGetLinkOutput(graph ID, link int) int {
	return int(C.Rnode_graph_get_link_output(C.Rid(graph), C.int(link)))
}

func NodeGraphGetLinkInput(graph ID, link int) int {
	return int(C.Rnode_graph_get_link_input(C.Rid(graph), C.int(link)))
}

// NodeGraphGetInputLink: Returns: The link that arrives at an input pin, or 0.
func NodeGraphGetInputLink(graph ID, input_pin int) int {
	return int(C.Rnode_graph_get_input_link(C.Rid(graph), C.int(input_pin)))
}

// NodeGraphAddGroup: Adds a group: a titled frame behind the nodes, to say what a part of the graph is for.
// Dragged by its title, it takes along the nodes and the groups that are whole inside it; its corner resizes
// it. x, y: its top-left corner on the canvas. Returns its number (never that of a node), or 0.
func NodeGraphAddGroup(graph ID, title string, x float32, y float32, width float32, height float32) int {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	return int(C.Rnode_graph_add_group(C.Rid(graph), title_, C.float(x), C.float(y), C.float(width), C.float(height)))
}

// NodeGraphRemoveGroup: Removes a group; what it holds stays.
func NodeGraphRemoveGroup(graph ID, group int) {
	C.Rnode_graph_remove_group(C.Rid(graph), C.int(group))
}

func NodeGraphGetGroupCount(graph ID) int {
	return int(C.Rnode_graph_get_group_count(C.Rid(graph)))
}

func NodeGraphGetGroup(graph ID, index int) int {
	return int(C.Rnode_graph_get_group(C.Rid(graph), C.int(index)))
}

func NodeGraphSetGroupTitle(graph ID, group int, title string) {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	C.Rnode_graph_set_group_title(C.Rid(graph), C.int(group), title_)
}

func NodeGraphGetGroupTitle(graph ID, group int) string {
	return C.GoString(C.Rnode_graph_get_group_title(C.Rid(graph), C.int(group)))
}

// NodeGraphSetGroupRect: Moves or resizes a group alone: the nodes stay where they are.
func NodeGraphSetGroupRect(graph ID, group int, x float32, y float32, width float32, height float32) {
	C.Rnode_graph_set_group_rect(C.Rid(graph), C.int(group), C.float(x), C.float(y), C.float(width), C.float(height))
}

func NodeGraphGetGroupRect(graph ID, group int) (x float32, y float32, width float32, height float32) {
	var x_ C.float
	var y_ C.float
	var width_ C.float
	var height_ C.float
	C.Rnode_graph_get_group_rect(C.Rid(graph), C.int(group), &x_, &y_, &width_, &height_)
	x = float32(x_)
	y = float32(y_)
	width = float32(width_)
	height = float32(height_)
	return
}

// NodeGraphSetGroupColor: Color of the frame and of its title; a negative component restores the color of the
// look.
func NodeGraphSetGroupColor(graph ID, group int, r float32, g float32, b float32) {
	C.Rnode_graph_set_group_color(C.Rid(graph), C.int(group), C.float(r), C.float(g), C.float(b))
}

func NodeGraphIsGroupSelected(graph ID, group int) int {
	return int(C.Rnode_graph_is_group_selected(C.Rid(graph), C.int(group)))
}

// NodeGraphGetGroupAt: The group under a point of the widget (x, y as in the events), the smallest of
// several, or 0 (a menu for a group).
func NodeGraphGetGroupAt(graph ID, x float32, y float32) int {
	return int(C.Rnode_graph_get_group_at(C.Rid(graph), C.float(x), C.float(y)))
}

// NodeGraphSetView: What the middle of the widget shows: a point of the canvas, and how large (1 = one unit
// per logical unit).
func NodeGraphSetView(graph ID, center_x float32, center_y float32, zoom float32) {
	C.Rnode_graph_set_view(C.Rid(graph), C.float(center_x), C.float(center_y), C.float(zoom))
}

func NodeGraphGetView(graph ID) (center_x float32, center_y float32, zoom float32) {
	var center_x_ C.float
	var center_y_ C.float
	var zoom_ C.float
	C.Rnode_graph_get_view(C.Rid(graph), &center_x_, &center_y_, &zoom_)
	center_x = float32(center_x_)
	center_y = float32(center_y_)
	zoom = float32(zoom_)
	return
}

// NodeGraphToCanvas: Converts a point of the widget (from its corner, as in the events) to the canvas, and
// back, with the view as it is shown now.
func NodeGraphToCanvas(graph ID, x float32, y float32) (canvas_x float32, canvas_y float32) {
	var canvas_x_ C.float
	var canvas_y_ C.float
	C.Rnode_graph_to_canvas(C.Rid(graph), C.float(x), C.float(y), &canvas_x_, &canvas_y_)
	canvas_x = float32(canvas_x_)
	canvas_y = float32(canvas_y_)
	return
}

func NodeGraphFromCanvas(graph ID, canvas_x float32, canvas_y float32) (x float32, y float32) {
	var x_ C.float
	var y_ C.float
	C.Rnode_graph_from_canvas(C.Rid(graph), C.float(canvas_x), C.float(canvas_y), &x_, &y_)
	x = float32(x_)
	y = float32(y_)
	return
}

// NodeGraphFrameAll: Moves and zooms so that every node shows.
func NodeGraphFrameAll(graph ID) {
	C.Rnode_graph_frame_all(C.Rid(graph))
}

// NodeGraphSetGridVisible: R_FALSE hides the grid of dots (shown by default).
func NodeGraphSetGridVisible(graph ID, visible int) {
	C.Rnode_graph_set_grid_visible(C.Rid(graph), C.int(visible))
}

// NodeGraphSetMinimap: R_TRUE shows the whole graph, small, in the bottom right corner (Minimap="true" in
// XML; hidden by default): its nodes in their colors, and a frame around what the widget shows. A press there
// brings the view, a drag moves it. A graph too small for it does not show it.
func NodeGraphSetMinimap(graph ID, visible int) {
	C.Rnode_graph_set_minimap(C.Rid(graph), C.int(visible))
}

func NodeGraphGetMinimap(graph ID) int {
	return int(C.Rnode_graph_get_minimap(C.Rid(graph)))
}

// NodeGraphSetFlowVisible: The pulses of light that run along the links, from output to input. By default
// they run while the pointer is over the graph, and the window rests the rest of the time. R_TRUE makes them
// run all the time (the window then draws without pause); R_FALSE stops them.
func NodeGraphSetFlowVisible(graph ID, visible int) {
	C.Rnode_graph_set_flow_visible(C.Rid(graph), C.int(visible))
}

// NodeGraphSetReadOnly: R_TRUE: the user can look but not move, link or delete.
func NodeGraphSetReadOnly(graph ID, read_only int) {
	C.Rnode_graph_set_read_only(C.Rid(graph), C.int(read_only))
}

// NodeGraphSetPreset: The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML).
func NodeGraphSetPreset(graph ID, preset RVisualPreset) {
	C.Rnode_graph_set_preset(C.Rid(graph), C.RVisualPreset(preset))
}

func NodeGraphGetPreset(graph ID) RVisualPreset {
	return RVisualPreset(C.Rnode_graph_get_preset(C.Rid(graph)))
}

func NodeGraphSelectNode(graph ID, node int, add int) {
	C.Rnode_graph_select_node(C.Rid(graph), C.int(node), C.int(add))
}

func NodeGraphClearSelection(graph ID) {
	C.Rnode_graph_clear_selection(C.Rid(graph))
}

func NodeGraphIsNodeSelected(graph ID, node int) int {
	return int(C.Rnode_graph_is_node_selected(C.Rid(graph), C.int(node)))
}

func NodeGraphGetSelectionCount(graph ID) int {
	return int(C.Rnode_graph_get_selection_count(C.Rid(graph)))
}

func NodeGraphGetSelectedNode(graph ID, index int) int {
	return int(C.Rnode_graph_get_selected_node(C.Rid(graph), C.int(index)))
}

// NodeGraphGetNodeAt: The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or
// 0.
func NodeGraphGetNodeAt(graph ID, x float32, y float32) int {
	return int(C.Rnode_graph_get_node_at(C.Rid(graph), C.float(x), C.float(y)))
}

// NodeGraphGetPinAt: The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag),
// or 0 (a menu for a pin).
func NodeGraphGetPinAt(graph ID, x float32, y float32) int {
	return int(C.Rnode_graph_get_pin_at(C.Rid(graph), C.float(x), C.float(y)))
}

// NodeGraphGetLinkAt: The link under a point of the widget, or 0 (hidden links are never under it).
func NodeGraphGetLinkAt(graph ID, x float32, y float32) int {
	return int(C.Rnode_graph_get_link_at(C.Rid(graph), C.float(x), C.float(y)))
}

// NodeGraphSetPinMultiple: R_TRUE: this input keeps every link made to it (a state that several transitions
// enter) instead of one. Pulling a wire from it starts a new one.
func NodeGraphSetPinMultiple(graph ID, pin int, multiple int) {
	C.Rnode_graph_set_pin_multiple(C.Rid(graph), C.int(pin), C.int(multiple))
}

// NodeGraphSetNodeActive: R_TRUE: the node is running (live debug) : a soft ring breathes around it.
func NodeGraphSetNodeActive(graph ID, node int, active int) {
	C.Rnode_graph_set_node_active(C.Rid(graph), C.int(node), C.int(active))
}

// NodeGraphSetNodeActiveColor: Color of that ring (the success color of the theme by default).
func NodeGraphSetNodeActiveColor(graph ID, node int, r float32, g float32, b float32) {
	C.Rnode_graph_set_node_active_color(C.Rid(graph), C.int(node), C.float(r), C.float(g), C.float(b))
}

// NodeGraphSetNodeDeletable: R_FALSE: the Delete key does not remove this node (the root of a tree, the
// output of a graph).
func NodeGraphSetNodeDeletable(graph ID, node int, deletable int) {
	C.Rnode_graph_set_node_deletable(C.Rid(graph), C.int(node), C.int(deletable))
}

// NodeGraphSetNodeShown: Shows a node at once, without the animation a node added to a shown graph pops in
// with (an application that rebuilds its graph).
func NodeGraphSetNodeShown(graph ID, node int) {
	C.Rnode_graph_set_node_shown(C.Rid(graph), C.int(node))
}

// NodeGraphSetLinkShown: The same for a link made with Rnode_graph_connect: drawn whole at once instead of
// growing from its output.
func NodeGraphSetLinkShown(graph ID, link int) {
	C.Rnode_graph_set_link_shown(C.Rid(graph), C.int(link))
}

// NodeGraphSetNodeIcon: An icon before the title: a texture of the application, shared by many nodes and not
// deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it.
func NodeGraphSetNodeIcon(graph ID, node int, texture ID) {
	C.Rnode_graph_set_node_icon(C.Rid(graph), C.int(node), C.Rid(texture))
}

// NodeGraphSetNodeBadge: A short text in a pill on the top right corner of the node ("1", "!"...); NULL or ""
// removes it.
func NodeGraphSetNodeBadge(graph ID, node int, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rnode_graph_set_node_badge(C.Rid(graph), C.int(node), text_)
}

// NodeGraphSetPinTag: A short text in a chip of the pin's color outside the node, beside the pin (left of an
// input, right of an output): the name of what goes out or comes in there, as a net label of a schematic.
// NULL or "" removes it.
func NodeGraphSetPinTag(graph ID, pin int, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rnode_graph_set_pin_tag(C.Rid(graph), C.int(pin), text_)
}

// NodeGraphSetLinkHidden: R_TRUE: the link stays (its pins are linked, the application keeps it) but is not
// drawn and not picked: its two ends are shown otherwise (pin tags naming it, as the labels of a schematic
// stand for a wire).
func NodeGraphSetLinkHidden(graph ID, link int, hidden int) {
	C.Rnode_graph_set_link_hidden(C.Rid(graph), C.int(link), C.int(hidden))
}

// NodeGraphSetPinEmphasis: How much a pin stands out, as while a wire is pulled: 1 shows it as a pin to go
// to, -1 steps it back, 0 as usual (an application that links in two clicks).
func NodeGraphSetPinEmphasis(graph ID, pin int, emphasis int) {
	C.Rnode_graph_set_pin_emphasis(C.Rid(graph), C.int(pin), C.int(emphasis))
}

// NodeGraphGetTagAt: The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the
// chip only, not the pin.
func NodeGraphGetTagAt(graph ID, x float32, y float32) int {
	return int(C.Rnode_graph_get_tag_at(C.Rid(graph), C.float(x), C.float(y)))
}

// NodeGraphSetPinTagLit: R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a thicker
// edge) — every tag of one net lit while the pointer is on one of them.
func NodeGraphSetPinTagLit(graph ID, pin int, lit int) {
	C.Rnode_graph_set_pin_tag_lit(C.Rid(graph), C.int(pin), C.int(lit))
}

// NodeGraphSetPinLabelWidth: Pin labels wider than `width` (logical units) are cut short with an ellipsis and
// the nodes are laid out with them so (compact ports); 0, the default, shows every label whole.
func NodeGraphSetPinLabelWidth(graph ID, width float32) {
	C.Rnode_graph_set_pin_label_width(C.Rid(graph), C.float(width))
}

func NodeGraphGetPinLabelWidth(graph ID) float32 {
	return float32(C.Rnode_graph_get_pin_label_width(C.Rid(graph)))
}

// NodeGraphSetNodeBadgeColor: Color of the badge pill of one node (Rnode_graph_set_node_badge); its text
// turns dark or light to suit it. A negative component restores the look's color.
func NodeGraphSetNodeBadgeColor(graph ID, node int, r float32, g float32, b float32) {
	C.Rnode_graph_set_node_badge_color(C.Rid(graph), C.int(node), C.float(r), C.float(g), C.float(b))
}

func BlockEditorCreate() ID {
	return ID(C.Rblock_editor_create())
}

// BlockEditorAddKind: A kind of block, and its block in the palette. Returns its index, -1 on an error.
func BlockEditorAddKind(editor ID, name string, label string, shape RBlockShape, category string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	category_ := C.CString(category)
	defer C.free(unsafe.Pointer(category_))
	return int(C.Rblock_editor_add_kind(C.Rid(editor), name_, label_, C.RBlockShape(shape), category_))
}

// BlockEditorSetCategoryColor: Color of the blocks of a category (Raven picks one from its name otherwise).
func BlockEditorSetCategoryColor(editor ID, category string, r float32, g float32, b float32) {
	category_ := C.CString(category)
	defer C.free(unsafe.Pointer(category_))
	C.Rblock_editor_set_category_color(C.Rid(editor), category_, C.float(r), C.float(g), C.float(b))
}

func BlockEditorSetPaletteVisible(editor ID, visible int) {
	C.Rblock_editor_set_palette_visible(C.Rid(editor), C.int(visible))
}

// BlockEditorAddBlock: A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on
// an error.
func BlockEditorAddBlock(editor ID, kind string, x float32, y float32) int {
	kind_ := C.CString(kind)
	defer C.free(unsafe.Pointer(kind_))
	return int(C.Rblock_editor_add_block(C.Rid(editor), kind_, C.float(x), C.float(y)))
}

// BlockEditorRemoveBlock: Removes a block and everything that hangs under it.
func BlockEditorRemoveBlock(editor ID, block int) {
	C.Rblock_editor_remove_block(C.Rid(editor), C.int(block))
}

func BlockEditorClear(editor ID) {
	C.Rblock_editor_clear(C.Rid(editor))
}

// BlockEditorAttach: Puts a block (with what is under it) at a place of another one. R_FALSE when it does not
// fit there.
func BlockEditorAttach(editor ID, block int, target int, place RBlockPlace, index int) int {
	return int(C.Rblock_editor_attach(C.Rid(editor), C.int(block), C.int(target), C.RBlockPlace(place), C.int(index)))
}

// BlockEditorDetach: Takes a block (with what is under it) out: a script of its own at x, y.
func BlockEditorDetach(editor ID, block int, x float32, y float32) {
	C.Rblock_editor_detach(C.Rid(editor), C.int(block), C.float(x), C.float(y))
}

func BlockEditorGetScriptCount(editor ID) int {
	return int(C.Rblock_editor_get_script_count(C.Rid(editor)))
}

// BlockEditorGetScript: The top block of a script.
func BlockEditorGetScript(editor ID, index int) int {
	return int(C.Rblock_editor_get_script(C.Rid(editor), C.int(index)))
}

func BlockEditorGetKind(editor ID, block int) string {
	return C.GoString(C.Rblock_editor_get_kind(C.Rid(editor), C.int(block)))
}

// BlockEditorGetNext: The block under it, 0 if none.
func BlockEditorGetNext(editor ID, block int) int {
	return int(C.Rblock_editor_get_next(C.Rid(editor), C.int(block)))
}

func BlockEditorGetMouthCount(editor ID, block int) int {
	return int(C.Rblock_editor_get_mouth_count(C.Rid(editor), C.int(block)))
}

// BlockEditorGetBody: The first block in a mouth of a C block, 0 if empty.
func BlockEditorGetBody(editor ID, block int, mouth int) int {
	return int(C.Rblock_editor_get_body(C.Rid(editor), C.int(block), C.int(mouth)))
}

func BlockEditorGetSlotCount(editor ID, block int) int {
	return int(C.Rblock_editor_get_slot_count(C.Rid(editor), C.int(block)))
}

// BlockEditorGetInput: The value block in a slot, 0 if the slot holds a typed value.
func BlockEditorGetInput(editor ID, block int, slot int) int {
	return int(C.Rblock_editor_get_input(C.Rid(editor), C.int(block), C.int(slot)))
}

// BlockEditorGetValue: The typed value of a slot.
func BlockEditorGetValue(editor ID, block int, slot int) string {
	return C.GoString(C.Rblock_editor_get_value(C.Rid(editor), C.int(block), C.int(slot)))
}

func BlockEditorSetValue(editor ID, block int, slot int, value string) {
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	C.Rblock_editor_set_value(C.Rid(editor), C.int(block), C.int(slot), value_)
}

// BlockEditorGetParent: Where a block hangs: the block it hangs from (0: the top of a script).
func BlockEditorGetParent(editor ID, block int) (result int, place RBlockPlace, index int) {
	var place_ C.RBlockPlace
	var index_ C.int
	result = int(C.Rblock_editor_get_parent(C.Rid(editor), C.int(block), &place_, &index_))
	place = RBlockPlace(place_)
	index = int(index_)
	return
}

func BlockEditorGetPosition(editor ID, block int) (x float32, y float32) {
	var x_ C.float
	var y_ C.float
	C.Rblock_editor_get_position(C.Rid(editor), C.int(block), &x_, &y_)
	x = float32(x_)
	y = float32(y_)
	return
}

// BlockEditorSetBlockGlow: R_TRUE: the block is running: a halo breathes around it.
func BlockEditorSetBlockGlow(editor ID, block int, glow int) {
	C.Rblock_editor_set_block_glow(C.Rid(editor), C.int(block), C.int(glow))
}

// BlockEditorSave: Every script as text (valid until the next call).
func BlockEditorSave(editor ID) string {
	return C.GoString(C.Rblock_editor_save(C.Rid(editor)))
}

// BlockEditorLoad: Replaces the scripts with those of a text from Rblock_editor_save.
func BlockEditorLoad(editor ID, text string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return int(C.Rblock_editor_load(C.Rid(editor), text_))
}

// BlockEditorSetSlotOptions: The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed
// in).
func BlockEditorSetSlotOptions(editor ID, kind string, slot int, options string) {
	kind_ := C.CString(kind)
	defer C.free(unsafe.Pointer(kind_))
	options_ := C.CString(options)
	defer C.free(unsafe.Pointer(options_))
	C.Rblock_editor_set_slot_options(C.Rid(editor), kind_, C.int(slot), options_)
}

// BlockEditorSetKindVisible: R_FALSE: the kind is not in the palette (its blocks stay where they are).
func BlockEditorSetKindVisible(editor ID, kind string, visible int) {
	kind_ := C.CString(kind)
	defer C.free(unsafe.Pointer(kind_))
	C.Rblock_editor_set_kind_visible(C.Rid(editor), kind_, C.int(visible))
}

// BlockEditorSetKindLabel: A new label for a kind (a function that takes one more input...). The blocks of
// that kind keep the values of the slots that are still there.
func BlockEditorSetKindLabel(editor ID, kind string, label string) int {
	kind_ := C.CString(kind)
	defer C.free(unsafe.Pointer(kind_))
	label_ := C.CString(label)
	defer C.free(unsafe.Pointer(label_))
	return int(C.Rblock_editor_set_kind_label(C.Rid(editor), kind_, label_))
}

// BlockEditorSetBlockDeletable: R_FALSE: the user cannot delete the block (the entry of a function). Not
// saved.
func BlockEditorSetBlockDeletable(editor ID, block int, deletable int) {
	C.Rblock_editor_set_block_deletable(C.Rid(editor), C.int(block), C.int(deletable))
}

func BlockEditorGetSelectionCount(editor ID) int {
	return int(C.Rblock_editor_get_selection_count(C.Rid(editor)))
}

func BlockEditorGetSelected(editor ID, index int) int {
	return int(C.Rblock_editor_get_selected(C.Rid(editor), C.int(index)))
}

// BlockEditorSelect: Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears).
func BlockEditorSelect(editor ID, block int, add int) {
	C.Rblock_editor_select(C.Rid(editor), C.int(block), C.int(add))
}

// BlockEditorGetView: Pan (canvas units at the top left) and zoom.
func BlockEditorGetView(editor ID) (x float32, y float32, zoom float32) {
	var x_ C.float
	var y_ C.float
	var zoom_ C.float
	C.Rblock_editor_get_view(C.Rid(editor), &x_, &y_, &zoom_)
	x = float32(x_)
	y = float32(y_)
	zoom = float32(zoom_)
	return
}

func BlockEditorSetView(editor ID, x float32, y float32, zoom float32) {
	C.Rblock_editor_set_view(C.Rid(editor), C.float(x), C.float(y), C.float(zoom))
}

// DiffCountChanges: The number of changes (runs of lines removed and / or added) between two texts. Any
// thread.
func DiffCountChanges(left string, right string, flags uint32) int {
	left_ := C.CString(left)
	defer C.free(unsafe.Pointer(left_))
	right_ := C.CString(right)
	defer C.free(unsafe.Pointer(right_))
	return int(C.Rdiff_count_changes(left_, right_, C.Ruint(flags)))
}

func DiffViewCreate() ID {
	return ID(C.Rdiff_view_create())
}

// DiffViewSetTexts: The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n".
func DiffViewSetTexts(diff_view ID, left string, right string) {
	left_ := C.CString(left)
	defer C.free(unsafe.Pointer(left_))
	right_ := C.CString(right)
	defer C.free(unsafe.Pointer(right_))
	C.Rdiff_view_set_texts(C.Rid(diff_view), left_, right_)
}

// DiffViewSetNames: Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their
// extension chooses the colors of the code.
func DiffViewSetNames(diff_view ID, left_name string, right_name string) {
	left_name_ := C.CString(left_name)
	defer C.free(unsafe.Pointer(left_name_))
	right_name_ := C.CString(right_name)
	defer C.free(unsafe.Pointer(right_name_))
	C.Rdiff_view_set_names(C.Rid(diff_view), left_name_, right_name_)
}

// DiffViewLoadFiles: Compares two files. Their paths become the names unless names were given. Returns:
// R_FALSE when a file cannot be read (it is compared as empty).
func DiffViewLoadFiles(diff_view ID, left_path string, right_path string) int {
	left_path_ := C.CString(left_path)
	defer C.free(unsafe.Pointer(left_path_))
	right_path_ := C.CString(right_path)
	defer C.free(unsafe.Pointer(right_path_))
	return int(C.Rdiff_view_load_files(C.Rid(diff_view), left_path_, right_path_))
}

// DiffViewSetPatch: Shows a patch (unified diff: the output of `git diff`, `diff -u`) instead of two texts:
// each file with its name, each hunk with its header. Returns: R_FALSE when the text holds no hunk (nothing
// is shown).
func DiffViewSetPatch(diff_view ID, patch string) int {
	patch_ := C.CString(patch)
	defer C.free(unsafe.Pointer(patch_))
	return int(C.Rdiff_view_set_patch(C.Rid(diff_view), patch_))
}

func DiffViewSetMode(diff_view ID, mode RDiffViewMode) {
	C.Rdiff_view_set_mode(C.Rid(diff_view), C.RDiffViewMode(mode))
}

func DiffViewGetMode(diff_view ID) RDiffViewMode {
	return RDiffViewMode(C.Rdiff_view_get_mode(C.Rid(diff_view)))
}

// DiffViewSetContext: Unchanged lines shown around each change (3 by default); the others are folded. A
// negative number shows every line.
func DiffViewSetContext(diff_view ID, lines int) {
	C.Rdiff_view_set_context(C.Rid(diff_view), C.int(lines))
}

func DiffViewGetContext(diff_view ID) int {
	return int(C.Rdiff_view_get_context(C.Rid(diff_view)))
}

// DiffViewSetFlags: How lines are compared: RDiffFlags (0 by default). Not used by a patch.
func DiffViewSetFlags(diff_view ID, flags uint32) {
	C.Rdiff_view_set_flags(C.Rid(diff_view), C.Ruint(flags))
}

func DiffViewGetFlags(diff_view ID) uint32 {
	return uint32(C.Rdiff_view_get_flags(C.Rid(diff_view)))
}

// DiffViewSetWordDiff: Marks the words that changed inside a changed line (default R_TRUE).
func DiffViewSetWordDiff(diff_view ID, enabled int) {
	C.Rdiff_view_set_word_diff(C.Rid(diff_view), C.int(enabled))
}

// DiffViewSetLineNumbers: Shows the numbers of the lines (default R_TRUE).
func DiffViewSetLineNumbers(diff_view ID, visible int) {
	C.Rdiff_view_set_line_numbers(C.Rid(diff_view), C.int(visible))
}

// DiffViewSetLanguage: Colors the code as the text editor does: a language name of Rlanguage_register ("C",
// "Python", "JSON"...), "None" for plain text, NULL (default) to guess it from the extension of the names.
func DiffViewSetLanguage(diff_view ID, language string) {
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	C.Rdiff_view_set_language(C.Rid(diff_view), language_)
}

// DiffViewGetChangeCount: The number of changes: runs of lines removed and / or added.
func DiffViewGetChangeCount(diff_view ID) int {
	return int(C.Rdiff_view_get_change_count(C.Rid(diff_view)))
}

// DiffViewGetChange: Where a change is: its first line and its number of lines on each side (a count of 0:
// nothing on that side; the line is then the one after which the other side's lines go). Returns: R_FALSE
// when there is no such change.
func DiffViewGetChange(diff_view ID, change int) (result int, left_line int, left_count int, right_line int, right_count int) {
	var left_line_ C.int
	var left_count_ C.int
	var right_line_ C.int
	var right_count_ C.int
	result = int(C.Rdiff_view_get_change(C.Rid(diff_view), C.int(change), &left_line_, &left_count_, &right_line_, &right_count_))
	left_line = int(left_line_)
	left_count = int(left_count_)
	right_line = int(right_line_)
	right_count = int(right_count_)
	return
}

// DiffViewGoToChange: Scrolls to a change (from 0) and marks it as the current one.
func DiffViewGoToChange(diff_view ID, change int) {
	C.Rdiff_view_go_to_change(C.Rid(diff_view), C.int(change))
}

// DiffViewGetCurrentChange: The current change, -1 before the first one is gone to.
func DiffViewGetCurrentChange(diff_view ID) int {
	return int(C.Rdiff_view_get_current_change(C.Rid(diff_view)))
}

// DiffViewNextChange: Goes to the next / previous change. Returns: Its index, -1 when there is none.
func DiffViewNextChange(diff_view ID) int {
	return int(C.Rdiff_view_next_change(C.Rid(diff_view)))
}

func DiffViewPrevChange(diff_view ID) int {
	return int(C.Rdiff_view_prev_change(C.Rid(diff_view)))
}

// DiffViewGetRowCount: The rows shown, folds, hunk headers and notes included.
func DiffViewGetRowCount(diff_view ID) int {
	return int(C.Rdiff_view_get_row_count(C.Rid(diff_view)))
}

// DiffViewGetRow: What a row shows, and the numbers of its lines (0 for a side it has no line of). A fold
// gives the first line it hides on each side.
func DiffViewGetRow(diff_view ID, row int) (result RDiffRowKind, left_line int, right_line int) {
	var left_line_ C.int
	var right_line_ C.int
	result = RDiffRowKind(C.Rdiff_view_get_row(C.Rid(diff_view), C.int(row), &left_line_, &right_line_))
	left_line = int(left_line_)
	right_line = int(right_line_)
	return
}

// DiffViewGetRowText: The text of a row on one side (in unified mode the side does not matter for a line); a
// fold, a hunk, a file or a note give their label. Valid until the next call. "" when there is none.
func DiffViewGetRowText(diff_view ID, row int, side RDiffSide) string {
	return C.GoString(C.Rdiff_view_get_row_text(C.Rid(diff_view), C.int(row), C.RDiffSide(side)))
}

// DiffViewExpand: Shows the lines of a fold. Returns: R_FALSE when the row is not a fold.
func DiffViewExpand(diff_view ID, row int) int {
	return int(C.Rdiff_view_expand(C.Rid(diff_view), C.int(row)))
}

// DiffViewGetFirstVisibleRow: The first row at the top of the view; Rdiff_view_scroll_to_row brings one
// there.
func DiffViewGetFirstVisibleRow(diff_view ID) int {
	return int(C.Rdiff_view_get_first_visible_row(C.Rid(diff_view)))
}

func DiffViewScrollToRow(diff_view ID, row int) {
	C.Rdiff_view_scroll_to_row(C.Rid(diff_view), C.int(row))
}

// DiffViewAddAnnotation: Attaches a short note to a line (a review comment, an error): a mark in the gutter
// and the text in a row under the line, which is never folded away. Several notes may go to one line.
func DiffViewAddAnnotation(diff_view ID, side RDiffSide, line int, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rdiff_view_add_annotation(C.Rid(diff_view), C.RDiffSide(side), C.int(line), text_)
}

func DiffViewClearAnnotations(diff_view ID) {
	C.Rdiff_view_clear_annotations(C.Rid(diff_view))
}

// DiffViewGetSelectedText: The text selected by the user ("" when none), one line after another.
func DiffViewGetSelectedText(diff_view ID) string {
	return C.GoString(C.Rdiff_view_get_selected_text(C.Rid(diff_view)))
}

func MermaidViewCreate(source string) ID {
	source_ := C.CString(source)
	defer C.free(unsafe.Pointer(source_))
	return ID(C.Rmermaid_view_create(source_))
}

// MermaidViewSetSource: The text of the diagram (NULL: none). It is read and laid out again.
func MermaidViewSetSource(view ID, source string) {
	source_ := C.CString(source)
	defer C.free(unsafe.Pointer(source_))
	C.Rmermaid_view_set_source(C.Rid(view), source_)
}

func MermaidViewGetSource(view ID) string {
	return C.GoString(C.Rmermaid_view_get_source(C.Rid(view)))
}

// MermaidViewLoadFile: Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be
// read.
func MermaidViewLoadFile(view ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rmermaid_view_load_file(C.Rid(view), path_))
}

// MermaidViewGetKind: The kind of diagram read; R_MERMAID_NONE for an empty text or an error.
func MermaidViewGetKind(view ID) RMermaidKind {
	return RMermaidKind(C.Rmermaid_view_get_kind(C.Rid(view)))
}

// MermaidViewGetErrorLine: The line (from 1) of the first error of the text; 0 when it was read.
func MermaidViewGetErrorLine(view ID) int {
	return int(C.Rmermaid_view_get_error_line(C.Rid(view)))
}

// MermaidViewGetError: What the error is ("unknown statement \"foo\""); "" when none.
func MermaidViewGetError(view ID) string {
	return C.GoString(C.Rmermaid_view_get_error(C.Rid(view)))
}

// MermaidViewGetSummary: "flowchart with 12 nodes and 11 links": the accessible name of the view.
func MermaidViewGetSummary(view ID) string {
	return C.GoString(C.Rmermaid_view_get_summary(C.Rid(view)))
}

// MermaidViewGetNodeCount: The nodes of a flowchart, state, class, ER or mindmap diagram, the participants of
// a sequence diagram, the tasks of a Gantt chart, the series of an XY chart, the periods of a timeline, the
// commits of a git graph, or the slices of a pie.
func MermaidViewGetNodeCount(view ID) int {
	return int(C.Rmermaid_view_get_node_count(C.Rid(view)))
}

// MermaidViewGetEdgeCount: Links of a flowchart, state, class, ER or mindmap diagram, Gantt dependencies, git
// commit links, or sequence messages.
func MermaidViewGetEdgeCount(view ID) int {
	return int(C.Rmermaid_view_get_edge_count(C.Rid(view)))
}

// MermaidViewGetDiagramSize: The size of the diagram in its own units (at the font size of the widget).
func MermaidViewGetDiagramSize(view ID) (width float32, height float32) {
	var width_ C.float
	var height_ C.float
	C.Rmermaid_view_get_diagram_size(C.Rid(view), &width_, &height_)
	width = float32(width_)
	height = float32(height_)
	return
}

func MermaidViewSetFit(view ID, fit RMermaidFit) {
	C.Rmermaid_view_set_fit(C.Rid(view), C.RMermaidFit(fit))
}

func MermaidViewGetFit(view ID) RMermaidFit {
	return RMermaidFit(C.Rmermaid_view_get_fit(C.Rid(view)))
}

// MermaidViewSetZoom: A factor applied to the size of the diagram (1 by default; 0.25 to 8).
func MermaidViewSetZoom(view ID, zoom float32) {
	C.Rmermaid_view_set_zoom(C.Rid(view), C.float(zoom))
}

func MermaidViewGetZoom(view ID) float32 {
	return float32(C.Rmermaid_view_get_zoom(C.Rid(view)))
}

// MermaidViewGetScale: The scale the diagram is drawn at: the zoom, and what the fit made of it.
func MermaidViewGetScale(view ID) float32 {
	return float32(C.Rmermaid_view_get_scale(C.Rid(view)))
}

// MermaidViewSavePng: Writes the view as shown as a PNG file (the window is captured, Rwindow_capture).
// Returns: R_FALSE when the view is not in a shown window, the backend cannot capture, or the file cannot be
// written.
func MermaidViewSavePng(view ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rmermaid_view_save_png(C.Rid(view), path_))
}

// MermaidViewSaveSvg: Writes the diagram as an SVG file, in the colors of the theme.
func MermaidViewSaveSvg(view ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rmermaid_view_save_svg(C.Rid(view), path_))
}

// MermaidCheck: Reads a text without drawing it: what an editor checks as the user types. Callable from any
// thread. error_line Receives the line of the first error (from 1), 0 when none; may be NULL. Returns: The
// kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
func MermaidCheck(source string) (result RMermaidKind, error_line int) {
	source_ := C.CString(source)
	defer C.free(unsafe.Pointer(source_))
	var error_line_ C.int
	result = RMermaidKind(C.Rmermaid_check(source_, &error_line_))
	error_line = int(error_line_)
	return
}

// DialogClose: Closes the dialog that contains a widget (the content itself or anything inside it: the button
// that was clicked). result Passed to the closed callback and returned by Rdialog_run.
func DialogClose(widget ID, result int) {
	C.Rdialog_close(C.Rid(widget), C.int(result))
}

// DialogRun: Shows a dialog and waits until it closes. Returns its result.
func DialogRun(window ID, content ID) int {
	return int(C.Rdialog_run(C.Rid(window), C.Rid(content)))
}

// PopupClose: Closes the popup that contains a widget (the content or anything inside it).
func PopupClose(widget ID, result int) {
	C.Rpopup_close(C.Rid(widget), C.int(result))
}

// PopupIsOpen: Returns: R_TRUE while the widget is shown as a popup.
func PopupIsOpen(content ID) int {
	return int(C.Rpopup_is_open(C.Rid(content)))
}

// WindowHasDialog: Returns: R_TRUE while a dialog is shown in the window.
func WindowHasDialog(window ID) int {
	return int(C.Rwindow_has_dialog(C.Rid(window)))
}

// MessageBox: Shows a message with buttons and waits for the answer. window R_INVALID_ID: the first window of
// the application. title May be NULL.
func MessageBox(window ID, title string, text string, buttons RMessageButtons) RMessageResult {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return RMessageResult(C.Rmessage_box(C.Rid(window), title_, text_, C.RMessageButtons(buttons)))
}

// FileDialogGetResultCount: What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE.
func FileDialogGetResultCount() int {
	return int(C.Rfile_dialog_get_result_count())
}

func FileDialogGetResult(index int) string {
	return C.GoString(C.Rfile_dialog_get_result(C.int(index)))
}

// FileRegisterMemory: Registers a file held in memory under a path: every file Raven reads (XML documents and
// their Include, Source and Font attributes, themes, textures, fonts, Rfile_read) is looked up here first, so
// that resources embedded in the executable need no file beside it. A relative path names the file as it is
// written in the XML once joined to the folder of the document that names it (Rxml_set_base_path for a
// document given as text), e.g. "ui/editor.xml". Paths compare with '/' and '\\' alike. Memory files are not
// watched for live reload. Call it after Rinit; Rshutdown forgets every file. copy R_TRUE: Raven keeps a
// copy; R_FALSE: `data` must outlive Raven (static data).
func FileRegisterMemory(path string, data []byte, copy_ int) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	var data_ unsafe.Pointer
	if len(data) > 0 {
		data_ = unsafe.Pointer(&data[0])
	}
	return int(C.Rfile_register_memory(path_, data_, C.size_t(len(data)), C.int(copy_)))
}

func FileUnregisterMemory(path string) {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	C.Rfile_unregister_memory(path_)
}

// FileIsMemory: R_TRUE when `path` is a file registered with Rfile_register_memory.
func FileIsMemory(path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rfile_is_memory(path_))
}

func FileWrite(path string, data []byte) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	var data_ unsafe.Pointer
	if len(data) > 0 {
		data_ = unsafe.Pointer(&data[0])
	}
	return int(C.Rfile_write(path_, data_, C.size_t(len(data))))
}

func FileBrowserCreate() ID {
	return ID(C.Rfile_browser_create())
}

func FileBrowserSetMode(browser ID, mode RFileBrowserMode) {
	C.Rfile_browser_set_mode(C.Rid(browser), C.RFileBrowserMode(mode))
}

// FileBrowserSetDirectory: Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be
// read.
func FileBrowserSetDirectory(browser ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rfile_browser_set_directory(C.Rid(browser), path_))
}

func FileBrowserGetDirectory(browser ID) string {
	return C.GoString(C.Rfile_browser_get_directory(C.Rid(browser)))
}

// FileBrowserRefresh: Reads the folder again.
func FileBrowserRefresh(browser ID) {
	C.Rfile_browser_refresh(C.Rid(browser))
}

func FileBrowserSetShowHidden(browser ID, show int) {
	C.Rfile_browser_set_show_hidden(C.Rid(browser), C.int(show))
}

// FileBrowserSetMultiple: R_TRUE lets several files be selected (Ctrl and Shift with a click).
func FileBrowserSetMultiple(browser ID, multiple int) {
	C.Rfile_browser_set_multiple(C.Rid(browser), C.int(multiple))
}

// FileBrowserSetControlsVisible: R_FALSE hides the name field, the filter list and the buttons: what remains
// is an explorer to put in a side panel. Shown by default.
func FileBrowserSetControlsVisible(browser ID, visible int) {
	C.Rfile_browser_set_controls_visible(C.Rid(browser), C.int(visible))
}

// FileBrowserSetPlacesVisible: R_FALSE hides the list of places on the left.
func FileBrowserSetPlacesVisible(browser ID, visible int) {
	C.Rfile_browser_set_places_visible(C.Rid(browser), C.int(visible))
}

// FileBrowserSetFileName: Name typed in the name field (save mode).
func FileBrowserSetFileName(browser ID, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rfile_browser_set_file_name(C.Rid(browser), name_)
}

// FileBrowserSetDefaultExtension: Added to a name typed without extension, in save mode.
func FileBrowserSetDefaultExtension(browser ID, extension string) {
	extension_ := C.CString(extension)
	defer C.free(unsafe.Pointer(extension_))
	C.Rfile_browser_set_default_extension(C.Rid(browser), extension_)
}

// FileBrowserGetSelectionCount: Paths of the selected entries. The strings are valid until the selection or
// the folder changes.
func FileBrowserGetSelectionCount(browser ID) int {
	return int(C.Rfile_browser_get_selection_count(C.Rid(browser)))
}

func FileBrowserGetSelection(browser ID, index int) string {
	return C.GoString(C.Rfile_browser_get_selection(C.Rid(browser), C.int(index)))
}

// FileBrowserSelect: Selects an entry of the folder by its name.
func FileBrowserSelect(browser ID, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rfile_browser_select(C.Rid(browser), name_)
}

// NotificationShow: Returns: R_TRUE when the system took the notification.
func NotificationShow(title string, body string, urgency RNotificationUrgency) int {
	title_ := C.CString(title)
	defer C.free(unsafe.Pointer(title_))
	body_ := C.CString(body)
	defer C.free(unsafe.Pointer(body_))
	return int(C.Rnotification_show(title_, body_, C.RNotificationUrgency(urgency)))
}

// NotificationIsSupported: R_FALSE when the system shows no notifications here (Rnotification_show then
// always uses the fallback): the null platform, no notification server on Linux, an executable outside of a
// bundle on macOS.
func NotificationIsSupported() int {
	return int(C.Rnotification_is_supported())
}

// NotificationClose: Takes away the notification of that tag, shown by the system or by the fallback toast.
// The callback is not called.
func NotificationClose(tag string) {
	tag_ := C.CString(tag)
	defer C.free(unsafe.Pointer(tag_))
	C.Rnotification_close(tag_)
}

// NotificationSetBringToFront: R_TRUE (the default): a click on a notification (not on one of its buttons)
// brings its window back before the callback is called: shown again if it was hidden or minimized, in front,
// with the keyboard. R_FALSE: the application does what it wants in the callback.
func NotificationSetBringToFront(enabled int) {
	C.Rnotification_set_bring_to_front(C.int(enabled))
}

// NotificationSetFallbackToast: A Toast that shows the notifications the system could not show, with their
// title, icon and buttons; a click on one, or on a button, is reported to Rnotification_set_callback as for
// the system's. Put it in an Overlay (Queue="Stack" shows several at once). It takes the place of the
// fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
func NotificationSetFallbackToast(toast ID) {
	C.Rnotification_set_fallback_toast(C.Rid(toast))
}

// NotificationSupports: Whether the notifications of the system have that feature here (R_FALSE where there
// are none).
func NotificationSupports(feature RNotificationFeature) int {
	return int(C.Rnotification_supports(C.RNotificationFeature(feature)))
}

// PermissionGetStatus: What the user answered, without asking. Cheap: the platform remembers it. On iOS the
// status of notifications is known shortly after the start (R_PERMISSION_NOT_ASKED until then).
func PermissionGetStatus(permission RPermission) RPermissionStatus {
	return RPermissionStatus(C.Rpermission_get_status(C.RPermission(permission)))
}

// PermissionOpenSettings: Opens the page of the application in the Settings of the system, where the user
// changes what was refused for good (R_PERMISSION_BLOCKED). Returns: R_FALSE when the platform has no such
// page.
func PermissionOpenSettings() int {
	return int(C.Rpermission_open_settings())
}

// PermissionToString: Returns: The name of a permission or a status ("camera", "granted"...), for logs.
func PermissionToString(permission RPermission) string {
	return C.GoString(C.Rpermission_to_string(C.RPermission(permission)))
}

func PermissionStatusToString(status RPermissionStatus) string {
	return C.GoString(C.Rpermission_status_to_string(C.RPermissionStatus(status)))
}

// CameraIsAvailable: Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the
// iOS Simulator).
func CameraIsAvailable() int {
	return int(C.Rcamera_is_available())
}

// HapticIsSupported: Returns: R_TRUE when the device can play haptics (a phone; never a desktop).
func HapticIsSupported() int {
	return int(C.Rhaptic_is_supported())
}

// HapticPlay: A short vibration, as the controls of the system play when touched. Nothing happens where there
// are none, or when the user turned them off. Returns: R_TRUE when it was handed to the system.
func HapticPlay(haptic RHaptic) int {
	return int(C.Rhaptic_play(C.RHaptic(haptic)))
}

// ViewportSetTexture: Shows a texture. R_INVALID_ID shows nothing.
func ViewportSetTexture(viewport ID, texture ID) {
	C.Rviewport_set_texture(C.Rid(viewport), C.Rid(texture))
}

// ViewportSetStretch: How the texture is fitted in the widget. Default: R_STRETCH_FILL.
func ViewportSetStretch(viewport ID, stretch RStretch) {
	C.Rviewport_set_stretch(C.Rid(viewport), C.RStretch(stretch))
}

// ViewportSetFlipY: R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up).
func ViewportSetFlipY(viewport ID, flip int) {
	C.Rviewport_set_flip_y(C.Rid(viewport), C.int(flip))
}

// ViewportSetNative: Creates (or destroys) the native child window of the viewport. The viewport must already
// be in a window. Returns: R_TRUE on success.
func ViewportSetNative(viewport ID, enabled int) int {
	return int(C.Rviewport_set_native(C.Rid(viewport), C.int(enabled)))
}

// ViewportGetPixelSize: Size of the viewport in pixels after the last layout.
func ViewportGetPixelSize(viewport ID) (width int, height int) {
	var width_ C.int
	var height_ C.int
	C.Rviewport_get_pixel_size(C.Rid(viewport), &width_, &height_)
	width = int(width_)
	height = int(height_)
	return
}

// ViewportSetRealtime: R_TRUE redraws the window every frame while the viewport is visible (game view).
// R_FALSE redraws only on Rwidget_invalidate (default).
func ViewportSetRealtime(viewport ID, realtime int) {
	C.Rviewport_set_realtime(C.Rid(viewport), C.int(realtime))
}

// ShaderCreate: A shader from SPIR-V code (a fragment shader written with raven_effect.glsl, as in a .spv
// file): `size` bytes, copied. R_INVALID_ID when the code is not SPIR-V; a backend that refuses it reports an
// error and the effect is drawn as a rectangle.
func ShaderCreate(spirv []byte, flags uint32) ID {
	var spirv_ unsafe.Pointer
	if len(spirv) > 0 {
		spirv_ = unsafe.Pointer(&spirv[0])
	}
	return ID(C.Rshader_create(spirv_, C.size_t(len(spirv)), C.Ruint(flags)))
}

// ShaderCreateFromFile: The same, from a .spv file (UTF-8 path, relative to the current folder).
func ShaderCreateFromFile(path string, flags uint32) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rshader_create_from_file(path_, C.Ruint(flags)))
}

func ShaderDestroy(shader ID) {
	C.Rshader_destroy(C.Rid(shader))
}

func ShaderIsValid(shader ID) int {
	return int(C.Rshader_is_valid(C.Rid(shader)))
}

func ShaderGetFlags(shader ID) uint32 {
	return uint32(C.Rshader_get_flags(C.Rid(shader)))
}

// EffectGet: A built-in effect, created the first time it is asked for.
func EffectGet(effect REffect) ID {
	return ID(C.Reffect_get(C.REffect(effect)))
}

// EffectFind: A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain",
// "spotlight", "mesh"), or R_INVALID_ID.
func EffectFind(name string) ID {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return ID(C.Reffect_find(name_))
}

func EffectGetName(effect REffect) string {
	return C.GoString(C.Reffect_get_name(C.REffect(effect)))
}

func BorderGetEffect(border ID) ID {
	return ID(C.Rborder_get_effect(C.Rid(border)))
}

// WindowCreateFromXml: Creates a window from a document whose root element is <Window>. xml UTF-8 text. It
// does not need to be null-terminated. size Size of the text in bytes. Returns: The window, or R_INVALID_ID.
// Parse errors are reported with their line and column through the error callback (R_ERROR_XML).
func WindowCreateFromXml(xml string) ID {
	xml_ := C.CString(xml)
	defer C.free(unsafe.Pointer(xml_))
	return ID(C.Rwindow_create_from_xml(xml_, C.size_t(len(xml))))
}

func WindowCreateFromXmlFile(path string) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rwindow_create_from_xml_file(path_))
}

// WidgetCreateFromXml: Creates a widget tree from a document whose root element is a widget. The caller owns
// the returned widget until it is added to a parent.
func WidgetCreateFromXml(xml string) ID {
	xml_ := C.CString(xml)
	defer C.free(unsafe.Pointer(xml_))
	return ID(C.Rwidget_create_from_xml(xml_, C.size_t(len(xml))))
}

func WidgetCreateFromXmlFile(path string) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rwidget_create_from_xml_file(path_))
}

// XmlSetBasePath: A folder looked into after the one of the document (see above), and the first one for the
// documents given from memory. NULL or "": none.
func XmlSetBasePath(path string) {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	C.Rxml_set_base_path(path_)
}

// XmlSetAutoLoad: Turns auto-loading on or off (see above). It is on by default; the environment variable
// RAVEN_AUTO_LOAD=0 turns it off without rebuilding. Turned off, the register functions are the only way in;
// the places where paths are looked for stay the same.
func XmlSetAutoLoad(enabled int) {
	C.Rxml_set_auto_load(C.int(enabled))
}

func XmlGetAutoLoad() int {
	return int(C.Rxml_get_auto_load())
}

// XmlSetLiveReload: Turns live reload on or off. It is on by default, except in the browser (Emscripten),
// where watching files would keep the page drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes
// the default without rebuilding. When off, files are never looked at again.
func XmlSetLiveReload(enabled int) {
	C.Rxml_set_live_reload(C.int(enabled))
}

func XmlGetLiveReload() int {
	return int(C.Rxml_get_live_reload())
}

// XmlCheckFiles: Looks at the files now, without waiting for the next look (there are five per second), even
// when live reload is off. Returns: The number of files found changed.
func XmlCheckFiles() int {
	return int(C.Rxml_check_files())
}

// XmlRegisterWidgets: Reads the <Widget Name="..."> declarations of a document (its root, or the children of
// a <Widgets> root) so that the tags they declare can be used in the documents loaded afterwards. Returns:
// The number of tags declared.
func XmlRegisterWidgets(xml string) int {
	xml_ := C.CString(xml)
	defer C.free(unsafe.Pointer(xml_))
	return int(C.Rxml_register_widgets(xml_, C.size_t(len(xml))))
}

func XmlRegisterWidgetsFromFile(path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rxml_register_widgets_from_file(path_))
}

func XmlUnregisterWidget(name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rxml_unregister_widget(name_)
}

func XmlIsWidgetRegistered(name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rxml_is_widget_registered(name_))
}

// XmlGetRegisteredWidgetCount: The declared tags, for tools that list them.
func XmlGetRegisteredWidgetCount() int {
	return int(C.Rxml_get_registered_widget_count())
}

func XmlGetRegisteredWidgetName(index int) string {
	return C.GoString(C.Rxml_get_registered_widget_name(C.int(index)))
}

func XmlUnregisterTag(tag string) {
	tag_ := C.CString(tag)
	defer C.free(unsafe.Pointer(tag_))
	C.Rxml_unregister_tag(tag_)
}

func XmlIsTagRegistered(tag string) int {
	tag_ := C.CString(tag)
	defer C.free(unsafe.Pointer(tag_))
	return int(C.Rxml_is_tag_registered(tag_))
}

// XmlResolvePath: The path of a file named in a document: as the attributes Source of Raven read it, looked
// for where files are looked for (see Rxml_set_base_path): the folder of the document being loaded (while it
// loads) and its subfolders, the base path, the current folder, PATH. When no place holds it, the path it
// would have next to the document (else in the base path). For the attributes of the tags made by code that
// name files. Returns: The path; valid until the next call.
func XmlResolvePath(path string) string {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return C.GoString(C.Rxml_resolve_path(path_))
}

// WidgetSetAttribute: Sets a property from text, with the names and value syntax of the XML attributes. Handy
// for scripting and data-driven tools. Returns: R_TRUE when the attribute exists for this widget and the
// value is valid.
func WidgetSetAttribute(widget ID, name string, value string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	return int(C.Rwidget_set_attribute(C.Rid(widget), name_, value_))
}

// XmlDocumentCreate: A new document with one element.
func XmlDocumentCreate(root_tag string) ID {
	root_tag_ := C.CString(root_tag)
	defer C.free(unsafe.Pointer(root_tag_))
	return ID(C.Rxml_document_create(root_tag_))
}

// XmlDocumentLoad: Reads a file. The paths written in it are relative to its folder.
func XmlDocumentLoad(path string) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rxml_document_load(path_))
}

// XmlDocumentDestroy: Releases a document and its nodes. What was built from it lives on.
func XmlDocumentDestroy(document ID) {
	C.Rxml_document_destroy(C.Rid(document))
}

func XmlDocumentIsValid(document ID) int {
	return int(C.Rxml_document_is_valid(C.Rid(document)))
}

func XmlDocumentGetRoot(document ID) ID {
	return ID(C.Rxml_document_get_root(C.Rid(document)))
}

// XmlDocumentToString: Writes the document as text, one element per line, indented with tabs.
// Rxml_node_get_line then says where each node was written. Returns: The text, valid until the next call for
// this document or its destruction.
func XmlDocumentToString(document ID) string {
	return C.GoString(C.Rxml_document_to_string(C.Rid(document)))
}

func XmlDocumentSave(document ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rxml_document_save(C.Rid(document), path_))
}

// XmlDocumentCreateWidget: Builds the widgets the document describes, as Rwidget_create_from_xml does. When
// the root is a <Window>, builds what the window would show (R_INVALID_ID when it is empty).
func XmlDocumentCreateWidget(document ID) ID {
	return ID(C.Rxml_document_create_widget(C.Rid(document)))
}

// XmlDocumentCreateWindow: Builds the window the document describes, as Rwindow_create_from_xml does.
func XmlDocumentCreateWindow(document ID) ID {
	return ID(C.Rxml_document_create_window(C.Rid(document)))
}

func XmlNodeIsValid(node ID) int {
	return int(C.Rxml_node_is_valid(C.Rid(node)))
}

func XmlNodeGetDocument(node ID) ID {
	return ID(C.Rxml_node_get_document(C.Rid(node)))
}

// XmlNodeGetTag: Returns: The tag of an element, "" for a comment.
func XmlNodeGetTag(node ID) string {
	return C.GoString(C.Rxml_node_get_tag(C.Rid(node)))
}

func XmlNodeSetTag(node ID, tag string) {
	tag_ := C.CString(tag)
	defer C.free(unsafe.Pointer(tag_))
	C.Rxml_node_set_tag(C.Rid(node), tag_)
}

func XmlNodeIsComment(node ID) int {
	return int(C.Rxml_node_is_comment(C.Rid(node)))
}

// XmlNodeGetText: The text inside an element (<Label>this</Label>), or the text of a comment.
func XmlNodeGetText(node ID) string {
	return C.GoString(C.Rxml_node_get_text(C.Rid(node)))
}

func XmlNodeSetText(node ID, text string) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rxml_node_set_text(C.Rid(node), text_)
}

func XmlNodeGetParent(node ID) ID {
	return ID(C.Rxml_node_get_parent(C.Rid(node)))
}

func XmlNodeGetChildCount(node ID) int {
	return int(C.Rxml_node_get_child_count(C.Rid(node)))
}

func XmlNodeGetChild(node ID, index int) ID {
	return ID(C.Rxml_node_get_child(C.Rid(node), C.int(index)))
}

// XmlNodeGetIndex: Returns: The place of a node among the children of its parent; 0 for the root.
func XmlNodeGetIndex(node ID) int {
	return int(C.Rxml_node_get_index(C.Rid(node)))
}

// XmlNodeAddChild: index Where among the children; -1 for the end. Returns: The new node; R_INVALID_ID
// (R_ERROR_XML) when it would be nested deeper than a document can be: 256 levels under the root, as when a
// text is read. The same holds for the functions below.
func XmlNodeAddChild(parent ID, tag string, index int) ID {
	tag_ := C.CString(tag)
	defer C.free(unsafe.Pointer(tag_))
	return ID(C.Rxml_node_add_child(C.Rid(parent), tag_, C.int(index)))
}

func XmlNodeAddComment(parent ID, text string, index int) ID {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return ID(C.Rxml_node_add_comment(C.Rid(parent), text_, C.int(index)))
}

// XmlNodeAddXml: Reads a piece of XML (one element and what it contains) and adds it: what a palette, a paste
// or a template inserts.
func XmlNodeAddXml(parent ID, xml string, index int) ID {
	xml_ := C.CString(xml)
	defer C.free(unsafe.Pointer(xml_))
	return ID(C.Rxml_node_add_xml(C.Rid(parent), xml_, C.size_t(len(xml)), C.int(index)))
}

// XmlNodeRemove: Removes a node and what it contains. The root stays.
func XmlNodeRemove(node ID) {
	C.Rxml_node_remove(C.Rid(node))
}

// XmlNodeMove: Moves a node, with what it contains, under another parent of the same document or elsewhere
// under its own. index Where among the children of the new parent, counted once the node has left its place;
// -1 for the end. Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a
// place too deep).
func XmlNodeMove(node ID, new_parent ID, index int) int {
	return int(C.Rxml_node_move(C.Rid(node), C.Rid(new_parent), C.int(index)))
}

// XmlNodeDuplicate: Copies a node and what it contains, right after it. Returns the copy.
func XmlNodeDuplicate(node ID) ID {
	return ID(C.Rxml_node_duplicate(C.Rid(node)))
}

// XmlNodeToString: The node as text. Valid until the next call for this document.
func XmlNodeToString(node ID) string {
	return C.GoString(C.Rxml_node_to_string(C.Rid(node)))
}

func XmlNodeGetAttributeCount(node ID) int {
	return int(C.Rxml_node_get_attribute_count(C.Rid(node)))
}

func XmlNodeGetAttributeName(node ID, index int) string {
	return C.GoString(C.Rxml_node_get_attribute_name(C.Rid(node), C.int(index)))
}

func XmlNodeGetAttributeValue(node ID, index int) string {
	return C.GoString(C.Rxml_node_get_attribute_value(C.Rid(node), C.int(index)))
}

// XmlNodeGetAttribute: Returns: The value of an attribute (names are compared without case), or NULL when the
// node does not have it.
func XmlNodeGetAttribute(node ID, name string) string {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return C.GoString(C.Rxml_node_get_attribute(C.Rid(node), name_))
}

// XmlNodeSetAttribute: Sets an attribute, added after the others when it is new. A NULL value removes it.
func XmlNodeSetAttribute(node ID, name string, value string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	value_ := C.CString(value)
	defer C.free(unsafe.Pointer(value_))
	C.Rxml_node_set_attribute(C.Rid(node), name_, value_)
}

// XmlNodeGetLine: Returns: The line of the node, starting at 1, in the text the document was read from or
// last written to; 0 for a node added since.
func XmlNodeGetLine(node ID) int {
	return int(C.Rxml_node_get_line(C.Rid(node)))
}

// XmlNodeGetWidget: Returns: The widget (the window, for a <Window>) the node became the last time the
// document was built, or R_INVALID_ID: never built, destroyed since, or not a widget (an <Item>, a comment).
// A tag declared with <Widget> gives the widget it stands for.
func XmlNodeGetWidget(node ID) ID {
	return ID(C.Rxml_node_get_widget(C.Rid(node)))
}

// WidgetGetXmlNode: Returns: The node a widget was built from, or R_INVALID_ID: not built from a document, or
// the document is gone. The widgets inside a tag declared with <Widget> all come from the node where the tag
// is used.
func WidgetGetXmlNode(widget ID) ID {
	return ID(C.Rwidget_get_xml_node(C.Rid(widget)))
}

// XmlGetTagCount: The tags of the library, <Window> included. Those declared with <Widget> are listed by
// Rxml_get_registered_widget_name.
func XmlGetTagCount() int {
	return int(C.Rxml_get_tag_count())
}

func XmlGetTagName(index int) string {
	return C.GoString(C.Rxml_get_tag_name(C.int(index)))
}

// XmlGetTagDescription: Returns: One line about a tag, "" when there is nothing to say.
func XmlGetTagDescription(tag string) string {
	tag_ := C.CString(tag)
	defer C.free(unsafe.Pointer(tag_))
	return C.GoString(C.Rxml_get_tag_description(tag_))
}

// XmlGetTagChildren: Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags
// give 2.
func XmlGetTagChildren(tag string) int {
	tag_ := C.CString(tag)
	defer C.free(unsafe.Pointer(tag_))
	return int(C.Rxml_get_tag_children(tag_))
}

// XmlGetAttributeCount: The attributes of a tag: its own first, then those every widget has, then those of
// its place in its parent. For a tag declared with <Widget>, its own are its parameters.
func XmlGetAttributeCount(tag string) int {
	tag_ := C.CString(tag)
	defer C.free(unsafe.Pointer(tag_))
	return int(C.Rxml_get_attribute_count(tag_))
}

// ScriptLoad: Loads a script given as text (not an XML document): its functions become actions, its globals
// are initialized. name Names it in the diagnostics (a file name); may be NULL. Returns: R_FALSE when it has
// an error (nothing of it is installed).
func ScriptLoad(source string, name string) int {
	source_ := C.CString(source)
	defer C.free(unsafe.Pointer(source_))
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rscript_load(source_, C.size_t(len(source)), name_))
}

// ScriptLoadFile: The same from a file (.rvs).
func ScriptLoadFile(path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rscript_load_file(path_))
}

// ScriptCheck: Checks a script, or the scripts of an XML document and the functions its widgets name, without
// running anything nor building a widget. The diagnostics are reported as usual. source A script, or an XML
// document (text that starts with '<'). Returns: The number of errors.
func ScriptCheck(source string, name string) int {
	source_ := C.CString(source)
	defer C.free(unsafe.Pointer(source_))
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rscript_check(source_, C.size_t(len(source)), name_))
}

// ScriptCheckFile: Returns: The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read.
func ScriptCheckFile(path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rscript_check_file(path_))
}

// ScriptFormat: Formats a script: one statement per line, blocks indented, spaces around operators; comments
// are kept. indent One level of indentation; NULL for four spaces. Returns: The text, valid until the next
// call; NULL when the script has a syntax error (it is not changed).
func ScriptFormat(source string, indent string) string {
	source_ := C.CString(source)
	defer C.free(unsafe.Pointer(source_))
	indent_ := C.CString(indent)
	defer C.free(unsafe.Pointer(indent_))
	return C.GoString(C.Rscript_format(source_, C.size_t(len(source)), indent_))
}

// ScriptReset: Removes every script function (their actions are unbound) and every global. Not while a script
// runs.
func ScriptReset() {
	C.Rscript_reset()
}

// ScriptHasFunction: Returns: R_TRUE when a script function has that name.
func ScriptHasFunction(name string) int {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	return int(C.Rscript_has_function(name_))
}

// ScriptSetEnabled: R_FALSE: the <Script> elements of the documents are read but not compiled nor run (a
// design tool that shows interfaces without running them). On by default.
func ScriptSetEnabled(enabled int) {
	C.Rscript_set_enabled(C.int(enabled))
}

func ScriptIsEnabled() int {
	return int(C.Rscript_is_enabled())
}

// ScriptSetLimits: The limits of the scripts. 0 keeps a value. max_instructions Instructions one invocation
// (an event) may run (10 000 000). max_depth Calls nested (200). max_memory Bytes of strings and arrays alive
// (64 MB).
func ScriptSetLimits(max_instructions uint32, max_depth int, max_memory int) {
	C.Rscript_set_limits(C.Ruint(max_instructions), C.int(max_depth), C.size_t(max_memory))
}

// LocaleLoadCsv: Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an
// error.
func LocaleLoadCsv(path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rlocale_load_csv(path_))
}

// LocaleLoadCsvFromMemory: Same, from text in memory (UTF-8).
func LocaleLoadCsvFromMemory(csv string) int {
	csv_ := C.CString(csv)
	defer C.free(unsafe.Pointer(csv_))
	return int(C.Rlocale_load_csv_from_memory(csv_, C.size_t(len(csv))))
}

// LocaleClear: Forgets every table.
func LocaleClear() {
	C.Rlocale_clear()
}

// LocaleSetText: Adds or replaces one text of one language.
func LocaleSetText(language string, key string, text string) {
	language_ := C.CString(language)
	defer C.free(unsafe.Pointer(language_))
	key_ := C.CString(key)
	defer C.free(unsafe.Pointer(key_))
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rlocale_set_text(language_, key_, text_)
}

// LocaleGetLanguageCount: Number of languages in the tables, and their codes, in the order of the columns.
func LocaleGetLanguageCount() int {
	return int(C.Rlocale_get_language_count())
}

func LocaleGetLanguageAt(index int) string {
	return C.GoString(C.Rlocale_get_language_at(C.int(index)))
}

// LocaleSetLanguage: Chooses the language: an exact code ("pt-BR"), or its first part ("pt") when the tables
// have no such column. Every widget that shows a key is updated, and the layout of the windows follows its
// direction (an Arabic, Hebrew, Persian or Urdu language is laid out from right to left, see
// Rset_layout_direction). Returns R_FALSE when no column matches (the language is set all the same: the texts
// fall back).
func LocaleSetLanguage(code string) int {
	code_ := C.CString(code)
	defer C.free(unsafe.Pointer(code_))
	return int(C.Rlocale_set_language(code_))
}

func LocaleGetLanguage() string {
	return C.GoString(C.Rlocale_get_language())
}

// LocaleGetSystemLanguage: The language of the user, from the system ("fr-FR", "en-US"...).
func LocaleGetSystemLanguage() string {
	return C.GoString(C.Rlocale_get_system_language())
}

// LocaleSetFallbackLanguage: The language whose texts are shown when the current one has none (default: the
// first column).
func LocaleSetFallbackLanguage(code string) {
	code_ := C.CString(code)
	defer C.free(unsafe.Pointer(code_))
	C.Rlocale_set_fallback_language(code_)
}

// LocaleIsRtl: R_TRUE when the language is written from right to left.
func LocaleIsRtl() int {
	return int(C.Rlocale_is_rtl())
}

// Tr: The text of a key in the current language (see the fallbacks above). Never NULL.
func Tr(key string) string {
	key_ := C.CString(key)
	defer C.free(unsafe.Pointer(key_))
	return C.GoString(C.Rtr(key_))
}

// TrExists: R_TRUE when the key has a text in the current language or the fallback one.
func TrExists(key string) int {
	key_ := C.CString(key)
	defer C.free(unsafe.Pointer(key_))
	return int(C.Rtr_exists(key_))
}

// TrPlural: The plural form of a key for a count: the key followed by the CLDR category of the count in the
// current language (".zero", ".one", ".two", ".few", ".many", ".other"), else ".other", else the key itself.
// {n} is replaced by the count, written in the conventions of the language.
func TrPlural(key string, count int) string {
	key_ := C.CString(key)
	defer C.free(unsafe.Pointer(key_))
	return C.GoString(C.Rtr_plural(key_, C.int(count)))
}

// WidgetSetTextKey: Makes a widget show a key: an attribute ("Text", "Tooltip", "Title", "Placeholder"... any
// attribute that takes a text) is set to the translation now and every time the language changes. NULL or ""
// stops it. Same as Rwidget_set_attribute(widget, attribute, "@key").
func WidgetSetTextKey(widget ID, attribute string, key string) {
	attribute_ := C.CString(attribute)
	defer C.free(unsafe.Pointer(attribute_))
	key_ := C.CString(key)
	defer C.free(unsafe.Pointer(key_))
	C.Rwidget_set_text_key(C.Rid(widget), attribute_, key_)
}

// LocaleFormatNumber: A number written in the conventions of the language: decimal separator and digit
// grouping ("1 234,5" in French).
func LocaleFormatNumber(value float64, decimals int) string {
	return C.GoString(C.Rlocale_format_number(C.double(value), C.int(decimals)))
}

// LocaleSetClock: Forces the clock of every time shown (a setting of the application): R_CLOCK_12_HOUR,
// R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default) to follow the locale. A TimePicker can still choose its own
// (Clock="24").
func LocaleSetClock(clock RClock) {
	C.Rlocale_set_clock(C.RClock(clock))
}

func LocaleGetClock() RClock {
	return RClock(C.Rlocale_get_clock())
}

// LocaleUses12HourClock: R_TRUE when times are shown on 12 hours with AM and PM. With Rlocale_set_clock, what
// it forces; else, when the application chose a language (Rlocale_set_language), the usage of that language
// (from CLDR: en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most others 24); else the
// setting of the user on the system (Windows, macOS, the LC_TIME of Linux), or the usage of the language of
// the system.
func LocaleUses12HourClock() int {
	return int(C.Rlocale_uses_12_hour_clock())
}

// LocaleGetDayPeriod: "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the
// tables have them. Never NULL.
func LocaleGetDayPeriod(pm int) string {
	return C.GoString(C.Rlocale_get_day_period(C.int(pm)))
}

// LocaleFormatTime: A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05".
func LocaleFormatTime(hour int, minute int, second int, show_seconds int) string {
	return C.GoString(C.Rlocale_format_time(C.int(hour), C.int(minute), C.int(second), C.int(show_seconds)))
}

// TimezoneGetSystem: The zone of the system ("Europe/Paris"): the TZ variable, the link /etc/localtime, else
// what the system says; "UTC" when it says nothing. Valid until the next call.
func TimezoneGetSystem() string {
	return C.GoString(C.Rtimezone_get_system())
}

// TimezoneSetDirectory: The folder of the tz database (the files "Europe/Paris"...), or the packed tzdata
// file of Android, to read instead of the system's: for a database shipped with the application, or tests. It
// is then the only one read. NULL: the system's (or the TZDIR variable). Forgets the zones read so far.
func TimezoneSetDirectory(path string) {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	C.Rtimezone_set_directory(path_)
}

// TimezoneIsValid: R_TRUE when the zone is known. Every function takes a name of the tz database, "UTC", a
// POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or NULL / "" for the zone of the system.
func TimezoneIsValid(zone string) int {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	return int(C.Rtimezone_is_valid(zone_))
}

// TimezoneToLocal: The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone.
func TimezoneToLocal(zone string, utc float64) (result int, year int, month int, day int, hour int, minute int, second int) {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	var year_ C.int
	var month_ C.int
	var day_ C.int
	var hour_ C.int
	var minute_ C.int
	var second_ C.int
	result = int(C.Rtimezone_to_local(zone_, C.double(utc), &year_, &month_, &day_, &hour_, &minute_, &second_))
	year = int(year_)
	month = int(month_)
	day = int(day_)
	hour = int(hour_)
	minute = int(minute_)
	second = int(second_)
	return
}

// TimezoneFromLocal: The instant a date and time of a zone is. When the clocks go forward, the times they
// skip do not exist: such a time is moved forward by the length of the gap (02:30 becomes 03:30). When they
// go back, the times of the hour repeated happen twice: the first is taken (still in summer time).
// Rtimezone_count_local tells these cases apart.
func TimezoneFromLocal(zone string, year int, month int, day int, hour int, minute int, second int) float64 {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	return float64(C.Rtimezone_from_local(zone_, C.int(year), C.int(month), C.int(day), C.int(hour), C.int(minute), C.int(second)))
}

// TimezoneCountLocal: How many instants show this date and time in the zone: 1, 0 (skipped when the clocks
// went forward) or 2 (repeated when they went back).
func TimezoneCountLocal(zone string, year int, month int, day int, hour int, minute int, second int) int {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	return int(C.Rtimezone_count_local(zone_, C.int(year), C.int(month), C.int(day), C.int(hour), C.int(minute), C.int(second)))
}

// TimezoneGetOffset: Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New
// York in summer).
func TimezoneGetOffset(zone string, utc float64) int {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	return int(C.Rtimezone_get_offset(zone_, C.double(utc)))
}

// TimezoneIsDaylightSaving: R_TRUE when the zone is on summer (daylight saving) time at the instant.
func TimezoneIsDaylightSaving(zone string, utc float64) int {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	return int(C.Rtimezone_is_daylight_saving(zone_, C.double(utc)))
}

// TimezoneGetAbbreviation: The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database
// has no name).
func TimezoneGetAbbreviation(zone string, utc float64) string {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	return C.GoString(C.Rtimezone_get_abbreviation(zone_, C.double(utc)))
}

// TimezoneGetLabel: The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3"
// when it has no name.
func TimezoneGetLabel(zone string, utc float64) string {
	zone_ := C.CString(zone)
	defer C.free(unsafe.Pointer(zone_))
	return C.GoString(C.Rtimezone_get_label(zone_, C.double(utc)))
}

// AccessibilitySetTextScale: Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text.
func AccessibilitySetTextScale(scale float32) {
	C.Raccessibility_set_text_scale(C.float(scale))
}

func AccessibilityGetTextScale() float32 {
	return float32(C.Raccessibility_get_text_scale())
}

// AccessibilitySetHighContrast: Themes of high contrast: black and white, yellow focus, thick borders (the
// dark one, or the light one when the theme in use is light). R_FALSE goes back to the theme used before.
func AccessibilitySetHighContrast(enabled int) {
	C.Raccessibility_set_high_contrast(C.int(enabled))
}

func AccessibilityGetHighContrast() int {
	return int(C.Raccessibility_get_high_contrast())
}

// AccessibilitySetFocusAlwaysVisible: R_TRUE: the focus ring is always shown (not only after the keyboard was
// used), and thicker.
func AccessibilitySetFocusAlwaysVisible(enabled int) {
	C.Raccessibility_set_focus_always_visible(C.int(enabled))
}

func AccessibilityGetFocusAlwaysVisible() int {
	return int(C.Raccessibility_get_focus_always_visible())
}

// AccessibilitySetReduceMotion: Reduced motion, for the whole application: R_TRUE and nothing moves by
// itself. Changes are immediate (no spring, no slide, no bounce, no transition), and the effects
// (raven_shader.h) stand still; they still follow the pointer. Same as Rset_animations_enabled(R_FALSE).
func AccessibilitySetReduceMotion(enabled int) {
	C.Raccessibility_set_reduce_motion(C.int(enabled))
}

func AccessibilityGetReduceMotion() int {
	return int(C.Raccessibility_get_reduce_motion())
}

// AccessibilitySetColorFilter: A filter on the colors of the interface (pictures and viewports keep theirs).
func AccessibilitySetColorFilter(filter RColorFilter) {
	C.Raccessibility_set_color_filter(C.RColorFilter(filter))
}

func AccessibilityGetColorFilter() RColorFilter {
	return RColorFilter(C.Raccessibility_get_color_filter())
}

// AccessibilityFollowSystem: Applies the settings of the system (text size, contrast, motion).
func AccessibilityFollowSystem() {
	C.Raccessibility_follow_system()
}

// WidgetSetAccessibleName: What the screen reader says of the widget; NULL: what it shows (or the label
// before it).
func WidgetSetAccessibleName(widget ID, name string) {
	name_ := C.CString(name)
	defer C.free(unsafe.Pointer(name_))
	C.Rwidget_set_accessible_name(C.Rid(widget), name_)
}

// WidgetGetAccessibleName: The name the screen reader uses (given, or found). Valid until the next call.
func WidgetGetAccessibleName(widget ID) string {
	return C.GoString(C.Rwidget_get_accessible_name(C.Rid(widget)))
}

// WidgetSetAccessibleDescription: A longer explanation, read after the name.
func WidgetSetAccessibleDescription(widget ID, description string) {
	description_ := C.CString(description)
	defer C.free(unsafe.Pointer(description_))
	C.Rwidget_set_accessible_description(C.Rid(widget), description_)
}

func WidgetSetAccessibleRole(widget ID, role RAccessibleRole) {
	C.Rwidget_set_accessible_role(C.Rid(widget), C.RAccessibleRole(role))
}

// WidgetGetAccessibleRole: The role the screen reader sees (given, or the one of the type).
func WidgetGetAccessibleRole(widget ID) RAccessibleRole {
	return RAccessibleRole(C.Rwidget_get_accessible_role(C.Rid(widget)))
}

// WidgetSetAccessibleHidden: R_TRUE: hidden from screen readers, with what it contains (decoration).
func WidgetSetAccessibleHidden(widget ID, hidden int) {
	C.Rwidget_set_accessible_hidden(C.Rid(widget), C.int(hidden))
}

// WidgetSetAccessibleLabelledBy: The widget is named by another one (a label): its text is the name.
func WidgetSetAccessibleLabelledBy(widget ID, label ID) {
	C.Rwidget_set_accessible_labelled_by(C.Rid(widget), C.Rid(label))
}

// WidgetSetAccessibleChecked: Override the checked state: 1 checked, 0 unchecked, -1 restores the widget's
// default (not checkable for a custom widget). The application owns this state; a press callback updates it
// when appropriate.
func WidgetSetAccessibleChecked(widget ID, checked int) {
	C.Rwidget_set_accessible_checked(C.Rid(widget), C.int(checked))
}

// AccessibilityAnnounce: Has a message read (a save that ended, an error). `assertive`: interrupts what is
// being read.
func AccessibilityAnnounce(text string, assertive int) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Raccessibility_announce(text_, C.int(assertive))
}

// AccessibilityIsScreenReaderActive: R_TRUE when a screen reader is reading the windows of the application.
func AccessibilityIsScreenReaderActive() int {
	return int(C.Raccessibility_is_screen_reader_active())
}

// HostPlatformIsActive: Returns: R_TRUE while the running library uses the host platform.
func HostPlatformIsActive() int {
	return int(C.Rhost_platform_is_active())
}

// HostWindowSetSize: Size of a host window in pixels, and pixels per logical unit.
func HostWindowSetSize(window ID, width int, height int, scale float32) {
	C.Rhost_window_set_size(C.Rid(window), C.int(width), C.int(height), C.float(scale))
}

// HostSetSystemDark: The application's system is in dark (R_TRUE) or light (R_FALSE) mode, -1 when it does
// not tell (the default): Rtheme_get_system_dark, and Rtheme_follow_system follows it.
func HostSetSystemDark(dark int) {
	C.Rhost_set_system_dark(C.int(dark))
}

func HostInjectMouseMove(window ID, x int, y int, modifiers uint32) {
	C.Rhost_inject_mouse_move(C.Rid(window), C.int(x), C.int(y), C.Ruint(modifiers))
}

func HostInjectMouseButton(window ID, x int, y int, button RMouseButton, pressed int, modifiers uint32) {
	C.Rhost_inject_mouse_button(C.Rid(window), C.int(x), C.int(y), C.RMouseButton(button), C.int(pressed), C.Ruint(modifiers))
}

func HostInjectMouseWheel(window ID, wheel_x float32, wheel_y float32, modifiers uint32) {
	C.Rhost_inject_mouse_wheel(C.Rid(window), C.float(wheel_x), C.float(wheel_y), C.Ruint(modifiers))
}

// HostInjectMouseLeave: The pointer left the window: hover states end.
func HostInjectMouseLeave(window ID) {
	C.Rhost_inject_mouse_leave(C.Rid(window))
}

// HostInjectKey: repeat R_TRUE for a key held down (auto-repeat).
func HostInjectKey(window ID, key RKey, pressed int, modifiers uint32, repeat int) {
	C.Rhost_inject_key(C.Rid(window), C.RKey(key), C.int(pressed), C.Ruint(modifiers), C.int(repeat))
}

// HostInjectText: One typed Unicode code point.
func HostInjectText(window ID, codepoint uint32) {
	C.Rhost_inject_text(C.Rid(window), C.Ruint(codepoint))
}

// HostInjectComposition: The input method of the application's system composes `text` (preedit), with its
// selection in bytes (see Rwindow_inject_composition). NULL or "" cancels it; the committed text then comes
// through Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the candidate window.
func HostInjectComposition(window ID, text string, selection_start int, selection_end int) {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	C.Rhost_inject_composition(C.Rid(window), text_, C.int(selection_start), C.int(selection_end))
}

// HostInjectFocus: The window gained or lost the keyboard. Losing it closes popups and drops captures.
func HostInjectFocus(window ID, focused int) {
	C.Rhost_inject_focus(C.Rid(window), C.int(focused))
}

// HostInjectClose: The user asked to close the window (its close callback decides).
func HostInjectClose(window ID) {
	C.Rhost_inject_close(C.Rid(window))
}

// HostPermissionAnswer: The user answered a permission_request (or the status changed by itself). The waiting
// Rpermission_request callbacks get it at the next frame. Any thread.
func HostPermissionAnswer(permission RPermission, status RPermissionStatus) {
	C.Rhost_permission_answer(C.RPermission(permission), C.RPermissionStatus(status))
}

// TestSetDeterministic: R_TRUE makes what is drawn depend only on what the test does: every frame advances
// the animations by 1/60 s (Rset_animation_time_step), and the carets of the text fields stay lit instead of
// blinking. R_FALSE gives the clock back (time step 0).
func TestSetDeterministic(enabled int) {
	C.Rtest_set_deterministic(C.int(enabled))
}

func TestIsDeterministic() int {
	return int(C.Rtest_is_deterministic())
}

// TestSetFakeMedia: Media players (raven_controls.h, VIDEO AND SOUND) made from now on play a fake clip
// instead of their file: `duration` seconds of `width` x `height` pictures, `fps` per second, computed from
// the time (the red channel of the top-left pixel is the number of the picture, modulo 256), with a sound
// track. It plays on the clock of the animations, so with Rtest_set_deterministic each frame is 1/60 s of it.
// It opens at the first frame after the load; a source whose name contains "invalid" fails then, one that
// ends in .wav, .mp3, .m4a, .aac, .ogg or .flac has no picture. Rmedia_is_supported is then R_TRUE. A
// duration of 0 or less gives the media of the system back.
func TestSetFakeMedia(duration float64, width int, height int, fps float64) {
	C.Rtest_set_fake_media(C.double(duration), C.int(width), C.int(height), C.double(fps))
}

// TestGetPlatformTag: Returns: What the goldens of this run are made with, "OS-backend": "macos-metal",
// "linux-vulkan", "windows-vulkan", "web-webgl"... and "null" with the null backend.
func TestGetPlatformTag() string {
	return C.GoString(C.Rtest_get_platform_tag())
}

// TestFind: Finds a widget by name (Rwidget_set_name, Name="" in XML). The path may have several names
// separated by '/': "settings/ok" is the widget named "ok" inside the one named "settings". In a window, the
// open popups (menus, dialogs) are searched first, top first, then the content. scope A window or a widget.
// Returns: R_INVALID_ID when nothing has that name (no error is reported).
func TestFind(scope ID, path string) ID {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return ID(C.Rtest_find(C.Rid(scope), path_))
}

// TestClick: Moves the mouse to the middle of the widget, presses and releases the left button.
func TestClick(widget ID) int {
	return int(C.Rtest_click(C.Rid(widget)))
}

// TestDoubleClick: Two clicks in a row on the middle of the widget, seen as a double click.
func TestDoubleClick(widget ID) int {
	return int(C.Rtest_double_click(C.Rid(widget)))
}

// TestRightClick: A click of the right button on the middle of the widget (a context menu).
func TestRightClick(widget ID) int {
	return int(C.Rtest_right_click(C.Rid(widget)))
}

// TestClickAt: Clicks at a position of a widget or a window. clicks 1 for a click, 2 for a double click, 3
// for a triple click. modifiers RModifier held during the clicks (R_MOD_SHIFT...).
func TestClickAt(target ID, x float32, y float32, button RMouseButton, clicks int, modifiers uint32) int {
	return int(C.Rtest_click_at(C.Rid(target), C.float(x), C.float(y), C.RMouseButton(button), C.int(clicks), C.Ruint(modifiers)))
}

// TestHover: Moves the mouse over the middle of the widget, without clicking.
func TestHover(widget ID) int {
	return int(C.Rtest_hover(C.Rid(widget)))
}

// TestHoverAt: Moves the mouse to a position of a widget or a window.
func TestHoverAt(target ID, x float32, y float32) int {
	return int(C.Rtest_hover_at(C.Rid(target), C.float(x), C.float(y)))
}

// TestDrag: Presses the left button on the middle of the widget, moves by (dx, dy) in several steps, and
// releases: a slider, a splitter, a window dragged by a widget.
func TestDrag(widget ID, dx float32, dy float32) int {
	return int(C.Rtest_drag(C.Rid(widget), C.float(dx), C.float(dy)))
}

// TestDragTo: Drags from the middle of one widget to the middle of another (drag and drop).
func TestDragTo(from ID, to ID) int {
	return int(C.Rtest_drag_to(C.Rid(from), C.Rid(to)))
}

// TestScroll: Turns the mouse wheel over the middle of the widget: `wheel_y` notches (positive: toward the
// top, as a wheel turned away from the user), `wheel_x` notches sideways.
func TestScroll(widget ID, wheel_x float32, wheel_y float32) int {
	return int(C.Rtest_scroll(C.Rid(widget), C.float(wheel_x), C.float(wheel_y)))
}

// TestKey: Presses and releases a key, with RModifier held. A widget target gets the keyboard focus first; a
// window sends the key to what has the focus.
func TestKey(target ID, key RKey, modifiers uint32) int {
	return int(C.Rtest_key(C.Rid(target), C.RKey(key), C.Ruint(modifiers)))
}

// TestTypeText: Types UTF-8 text as a keyboard would. A widget target gets the keyboard focus first. '\n',
// '\t' and '\b' are sent as the keys Enter, Tab and Backspace.
func TestTypeText(target ID, text string) int {
	text_ := C.CString(text)
	defer C.free(unsafe.Pointer(text_))
	return int(C.Rtest_type_text(C.Rid(target), text_))
}

// TestTap: A finger touches the middle of the widget and leaves at once.
func TestTap(widget ID) int {
	return int(C.Rtest_tap(C.Rid(widget)))
}

// TestSwipe: A finger put on the middle of the widget moves by (dx, dy) in `seconds`, and leaves: a fast
// swipe flicks a list, which then coasts (Rtest_settle lets it stop).
func TestSwipe(widget ID, dx float32, dy float32, seconds float64) int {
	return int(C.Rtest_swipe(C.Rid(widget), C.float(dx), C.float(dy), C.double(seconds)))
}

// TestPump: Produces `frames` frames (Rdraw_frame). Returns: R_FALSE once the application quits.
func TestPump(frames int) int {
	return int(C.Rtest_pump(C.int(frames)))
}

// TestIsIdle: Returns: R_TRUE when nothing waits for a frame: no posted task, no layout to do, nothing to
// paint, no animation, no layout spring, no inertia. Windows that redraw all the time
// (Rwindow_set_continuous_redraw, a realtime viewport) and the timers are not counted.
func TestIsIdle() int {
	return int(C.Rtest_is_idle())
}

// TestSettle: Produces frames until Rtest_is_idle, each advancing the animations by the time step (1/60 s
// unless Rset_animation_time_step gives another), for at most `max_seconds` of that time. Returns: R_FALSE
// when it was still moving at the end.
func TestSettle(max_seconds float64) int {
	return int(C.Rtest_settle(C.double(max_seconds)))
}

// TestGetText: Returns: What the user reads in the widget: the text of a field, else its label (as screen
// readers say it: the text of a Label, a Button, a Checkbox...). "" when it has none. Valid until the next
// call.
func TestGetText(widget ID) string {
	return C.GoString(C.Rtest_get_text(C.Rid(widget)))
}

// TestIsShown: Returns: R_TRUE when the widget can be seen: in a window, Visible with all that holds it, on
// the page a Switcher or a TabView shows, and laid out with a size.
func TestIsShown(widget ID) int {
	return int(C.Rtest_is_shown(C.Rid(widget)))
}

// TestIsChecked: Returns: R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item.
func TestIsChecked(widget ID) int {
	return int(C.Rtest_is_checked(C.Rid(widget)))
}

// TestDumpTree: The widgets as JSON, what a test, a script or an agent reads of the interface. Each widget
// gives its "type" (its XML tag), "name" and "path" (for Rtest_find) when it has a name, its accessibility
// "role", its "text" (Rtest_get_text), "label" and "value" when they differ, "bounds" [x, y, width, height]
// in logical units of its window, "shown", "enabled", and when they apply "focused", "checked", "selected",
// "expanded", "number"/"minimum"/"maximum", the rows of a list ("items") and its "children", in the order of
// the layout. target A window or a widget; R_INVALID_ID for every window of the application: {"raven":
// version, "backend": tag, "windows": [...]}, each with its "title", "size", "scale", "content", "popups".
// Returns: The JSON text, valid until the next call. "" on error.
func TestDumpTree(target ID) string {
	return C.GoString(C.Rtest_dump_tree(C.Rid(target)))
}

// TestSaveTree: Rtest_dump_tree written to a file ("-": the standard output).
func TestSaveTree(target ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rtest_save_tree(C.Rid(target), path_))
}

// TestSavePng: Captures a window, or the rectangle of a widget, into a PNG file. The null backend draws
// nothing: its picture is the clear color.
func TestSavePng(target ID, path string) int {
	path_ := C.CString(path)
	defer C.free(unsafe.Pointer(path_))
	return int(C.Rtest_save_png(C.Rid(target), path_))
}

// TestRunScript: Runs a script of steps, one per line, as RAVEN_SCRIPT does (see "Driving any application
// headlessly" in README.md): click form/user type "ada" key Enter expect status text "Welcome, ada" snap
// after-login The frames are produced by the function (Rdraw_frame) until the script ends. A widget is named
// by its name or path, by "text:Sign in" (the first one shown that reads it), or a point of the window by
// "@x,y". script The text of the script. source_name The name its messages give it ("login.script"); may be
// NULL. Returns: R_TRUE when every step was done and every check was true; R_FALSE otherwise, with the reason
// in Rtest_get_script_error.
func TestRunScript(script string, source_name string) int {
	script_ := C.CString(script)
	defer C.free(unsafe.Pointer(script_))
	source_name_ := C.CString(source_name)
	defer C.free(unsafe.Pointer(source_name_))
	return int(C.Rtest_run_script(script_, source_name_))
}

// TestGetScriptError: Returns: Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when
// it passed.
func TestGetScriptError() string {
	return C.GoString(C.Rtest_get_script_error())
}

// Left to cgo (a pointer to a structure, a void* or a C callback among the parameters):
// Rinit_ex, Rset_allocator, Rallocator_get_system, Rmemory_alloc, Rmemory_realloc, Rmemory_free
// Rmemory_get_stats, Rset_frame_callback, Rset_app_event_callback, Rtask_post, Rtask_run_async
// Rparallel_for, Rtimer_create, Raction_bind, Raction_set_default_handler, Raction_bind_with_parameters
// Raction_get_sender, Raction_get_name, Raction_get_argument_count, Raction_get_number, Raction_get_string
// Raction_get_bool, Raction_return_number, Raction_return_string, Raction_return_bool, Raction_fail
// Rclipboard_set_data, Rclipboard_get_data, Rclipboard_set_image, Rclipboard_get_image, Rerror_get_last
// Rerror_set_callback, Rset_device_reset_callback, Rwindow_get_frame_stats, Rwindow_get_safe_area
// Rwindow_get_keyboard_area, Rwindow_set_keyboard_callback, Rwindow_set_back_callback, Rwindow_set_icon
// Rwindow_set_close_callback, Rwindow_set_resize_callback, Rwindow_set_drop_callback
// Rwindow_set_user_handle, Rwindow_get_user_handle, Rwindow_get_native_handle, Rwindow_capture
// Rwindow_inject_drop, Rwindow_get_text_input_info, Rwindow_set_event_hook, Rdrag_begin_external
// Rdrag_set_image, Rtouch_get_settings, Rtouch_set_settings, Rtouch_get_default_settings
// Rwindow_set_touch_settings, Rwindow_get_touch_settings, Rwidget_set_touch_callback
// Rwidget_set_pen_callback, Rwidget_set_gesture_callback, Rtexture_create_from_pixels, Rtexture_update
// Rimage_decode, Rimage_decode_frame, Rpixels_free, Rimage_encode_png, Rimage_save_png
// Rwidget_set_user_handle, Rwidget_get_user_handle, Rwidget_set_destroy_callback, Rwidget_set_event_callback
// Rwidget_set_drop_callback, Rtab_view_set_changed_callback, Rtab_view_set_close_callback
// Rexpander_set_changed_callback, Rlabel_set_link_callback, Rbutton_set_clicked_callback
// Rcheckbox_set_changed_callback, Rslider_set_changed_callback, Rimage_set_finished_callback
// Rlottie_view_set_callback, Rlottie_view_render, Rlottie_render, Rtext_input_set_changed_callback
// Rtext_input_set_committed_callback, Rspin_box_set_changed_callback, Rcombo_box_set_changed_callback
// Rcombo_box_set_text_changed_callback, Rlist_view_set_virtual_items, Rlist_view_set_item_color_callback
// Rlist_view_set_selection_changed_callback, Rlist_view_set_activated_callback, Rtree_item_set_user_handle
// Rtree_item_get_user_handle, Rtree_view_set_selection_changed_callback, Rtree_view_set_activated_callback
// Rtree_view_set_context_callback, Rmenu_item_set_clicked_callback, Rtile_view_set_items
// Rtile_view_set_sections, Rtile_view_set_section_toggled_callback, Rtile_view_set_drag_data_callback
// Rtile_view_set_drag_out_callback, Rtile_view_set_selection_changed_callback
// Rtile_view_set_activated_callback, Rtile_view_set_context_callback, Rtable_set_virtual_rows
// Rtable_set_cell_color_callback, Rtable_set_selection_changed_callback, Rtable_set_activated_callback
// Rtable_set_sort_callback, Rtable_set_cell_edited_callback, Rtree_table_set_expanded_callback
// Rtree_table_set_virtual, Rtree_table_set_icon_callback, Rdate_picker_set_changed_callback
// Rdate_picker_set_selection_callback, Rtime_picker_set_changed_callback, Rtoast_set_action_callback
// Rbreadcrumb_set_clicked_callback, Rrating_set_changed_callback, Rpagination_set_changed_callback
// Rplot_set_view_changed_callback, Rplot_set_drag_line_callback, Rplot_set_series_toggled_callback
// Rchart_set_slice_clicked_callback, Rchart_set_cell_clicked_callback, Rpdf_view_set_page_changed_callback
// Rcarousel_set_page_changed_callback, Rpdf_view_print, Rmap_view_set_tile_callback
// Rmap_view_set_tile_cancel_callback, Rmap_view_set_tile, Rmap_view_set_marker_clicked_callback
// Rmap_view_set_view_changed_callback, Rsystem_web_view_run_javascript
// Rsystem_web_view_set_message_callback, Rsystem_web_view_set_event_callback
// Rsystem_web_view_get_native_handle, Rmedia_player_set_event_callback, Rvideo_view_set_fullscreen_callback
// Rpdf_document_draw_image, Rpdf_document_save_memory, Rpdf_print, Rpdf_print_file, Rpdf_document_print
// Rtext_editor_set_zoom_callback, Rlanguage_register, Rlanguage_get, Rtext_editor_set_completion_callback
// Rtext_editor_set_hover_callback, Rtext_editor_set_changed_callback, Rrich_text_editor_set_changed_callback
// Rrich_text_editor_set_selection_callback, Rrich_text_editor_set_link_callback
// Rdock_area_set_close_callback, Rdock_area_set_float_window, Rdock_area_set_changed_callback
// Risland_set_changed_callback, Rtaskbar_set_jump_list, Rtray_set_icon, Rtray_set_clicked_callback
// Rcolor_picker_set_changed_callback, Rtimeline_set_time_callback, Rtimeline_set_changed_callback
// Rtimeline_set_selection_callback, Rtimeline_set_activated_callback, Rtimeline_set_removed_callback
// Rnode_graph_set_node_user_data, Rnode_graph_get_node_user_data, Rnode_graph_set_connect_callback
// Rnode_graph_set_linked_callback, Rnode_graph_set_unlinked_callback, Rnode_graph_set_moved_callback
// Rnode_graph_set_selection_callback, Rnode_graph_set_removed_callback
// Rnode_graph_set_group_changed_callback, Rnode_graph_set_group_removed_callback
// Rnode_graph_set_activated_callback, Rnode_graph_set_context_callback
// Rnode_graph_set_canvas_activated_callback, Rnode_graph_set_wire_dropped_callback
// Rnode_graph_set_pin_clicked_callback, Rblock_editor_set_changed_callback
// Rblock_editor_set_clicked_callback, Rblock_editor_set_context_callback, Rdiff_unified
// Rdiff_view_set_line_clicked_callback, Rmermaid_view_get_node, Rmermaid_view_get_edge, Rmermaid_view_to_svg
// Rmermaid_check_message, Rdialog_open, Rpopup_open, Rfile_dialog_open, Rfile_dialog_save
// Rfile_dialog_select_folder, Rfile_read, Rfile_browser_set_filters, Rfile_browser_set_accepted_callback
// Rfile_browser_set_cancelled_callback, Rfile_browser_set_selection_changed_callback
// Rnotification_set_fallback, Rnotification_set_clicked_callback, Rnotification_show_desc
// Rnotification_set_callback, Rpermission_request, Rfile_open_async, Rfile_save_async, Rfile_export_async
// Rfile_select_folder_async, Rcamera_take_photo, Rphoto_pick, Rshare_show, Rdevice_set_restored_callback
// Rviewport_set_draw_callback, Rviewport_get_native_handle, Rviewport_set_resize_callback
// Rcustom_set_paint_callback, Rcustom_set_measure_callback, Rdraw_rect, Rdraw_shadow, Rdraw_rect_outline
// Rdraw_circle, Rdraw_line, Rdraw_curve, Rdraw_triangle, Rdraw_image, Rdraw_text, Rdraw_glass, Rdraw_spring
// Rspring_kick, Rspring_set, Rdraw_push_clip_rect, Rdraw_pop_clip_rect, Reffect_get_defaults
// Rshader_look_init, Rshader_look_defaults, Rdraw_shader, Rborder_set_effect, Rxml_set_reload_callback
// Rxml_register_tag, Rxml_document_parse, Rxml_get_attribute_info, Rscript_set_log_callback
// Rscript_set_diagnostic_callback, Rlocale_set_changed_callback, Rtr_format
// Raccessibility_get_system_settings, Rwidget_set_accessible_action, Rhost_platform_register
// Rhost_window_set_insets, Rhost_service_complete, Rhost_service_restored, Rtest_expect_golden
// Rtest_compare_pixels
