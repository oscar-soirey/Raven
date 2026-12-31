{-# LANGUAGE PatternSynonyms, DerivingStrategies, GeneralizedNewtypeDeriving #-}
{-# OPTIONS_GHC -Wno-missing-pattern-synonym-signatures -Wno-unused-imports #-}

-- | Raven for Haskell: the C API as it is.
--
-- Generated from the C headers by tools/bindgen (Raven 0.3): do not edit.
--
-- Every function of C is here, its first letter lowered (@Rwindow_create@ is
-- 'rwindow_create'), with the types of "Foreign.C": texts are 'CString', pointers
-- 'Ptr'. Enumerations are newtypes over 'CInt' whose values keep the names of C
-- ('R_BACKEND_NULL' is a pattern). Structures are records with a 'Storable'
-- instance; their fields are named after the structure (@rXmlError_line@), and
-- @rXmlError@ is the zeroed structure. A callback of type @RXxxCallback@ is made
-- of a Haskell function by @mkRXxxCallback@.
--
-- The module "Raven" re-exports this one, with helpers for texts and closures.
module Raven.C where

import Data.Bits (Bits)
import Data.Word (Word8, Word32, Word64)
import Foreign.C.String (CString)
import Foreign.C.Types
import Foreign.Marshal.Array (peekArray, pokeArray)
import Foreign.Ptr
import Foreign.Storable

-- | A handle: every object of the library is one.
type Rid = Word32

-- | An unsigned number of the API (flags, codepoints).
type Ruint = Word32

pattern RAVEN_VERSION_MAJOR :: CInt
pattern RAVEN_VERSION_MAJOR = 0
pattern RAVEN_VERSION_MINOR :: CInt
pattern RAVEN_VERSION_MINOR = 3
pattern RAVEN_VERSION_PATCH :: CInt
pattern RAVEN_VERSION_PATCH = 1
rAVEN_API_VERSION :: String
rAVEN_API_VERSION = "0.3"
pattern R_FALSE :: CInt
pattern R_FALSE = 0
pattern R_TRUE :: CInt
pattern R_TRUE = 1
pattern R_INVALID_ID :: Rid
pattern R_INVALID_ID = 0xFFFFFFFF

-- | An object of the library seen through a pointer only.
data RActionContext

-- | An object of the library seen through a pointer only.
data RPainter

newtype RBackend = RBackend CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The renderer of the platform: WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise.
pattern R_BACKEND_DEFAULT :: RBackend
pattern R_BACKEND_DEFAULT = RBackend 0
-- | Built-in Vulkan renderer.
pattern R_BACKEND_VULKAN :: RBackend
pattern R_BACKEND_VULKAN = RBackend 1
-- | Renders nothing. Used for headless runs and unit tests.
pattern R_BACKEND_NULL :: RBackend
pattern R_BACKEND_NULL = RBackend 2
-- | Backend supplied with Rbackend_register (see raven_backend.h).
pattern R_BACKEND_CUSTOM :: RBackend
pattern R_BACKEND_CUSTOM = RBackend 3
-- | Browser renderer (Emscripten, WebGL 2).
pattern R_BACKEND_WEBGL :: RBackend
pattern R_BACKEND_WEBGL = RBackend 4
-- | Built-in Metal renderer (macOS, iOS).
pattern R_BACKEND_METAL :: RBackend
pattern R_BACKEND_METAL = RBackend 5

newtype RError = RError CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_NO_ERROR :: RError
pattern R_NO_ERROR = RError 112
pattern R_ERROR_INVALID_ID :: RError
pattern R_ERROR_INVALID_ID = RError 113
pattern R_ERROR_INVALID_ENUM :: RError
pattern R_ERROR_INVALID_ENUM = RError 114
pattern R_ERROR_INVALID_VALUE :: RError
pattern R_ERROR_INVALID_VALUE = RError 115
pattern R_ERROR_INVALID_OPERATION :: RError
pattern R_ERROR_INVALID_OPERATION = RError 116
pattern R_ERROR_BACKEND :: RError
pattern R_ERROR_BACKEND = RError 117
pattern R_ERROR_PLATFORM :: RError
pattern R_ERROR_PLATFORM = RError 118
pattern R_ERROR_OUT_OF_MEMORY :: RError
pattern R_ERROR_OUT_OF_MEMORY = RError 119
pattern R_ERROR_INVALID_FILE_FORMAT :: RError
pattern R_ERROR_INVALID_FILE_FORMAT = RError 120
pattern R_ERROR_FILE_NOT_FOUND :: RError
pattern R_ERROR_FILE_NOT_FOUND = RError 121
pattern R_ERROR_XML :: RError
pattern R_ERROR_XML = RError 122
pattern R_ERROR_WRONG_THREAD :: RError
pattern R_ERROR_WRONG_THREAD = RError 123
-- | A diagnostic of Raven Script (raven_script.h): the text is the whole message, "error[RS102]: ...".
pattern R_ERROR_SCRIPT :: RError
pattern R_ERROR_SCRIPT = RError 124

newtype RSeverity = RSeverity CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_SEVERITY_WEAK_WARNING :: RSeverity
pattern R_SEVERITY_WEAK_WARNING = RSeverity 128
pattern R_SEVERITY_WARNING :: RSeverity
pattern R_SEVERITY_WARNING = RSeverity 129
pattern R_SEVERITY_ERROR :: RSeverity
pattern R_SEVERITY_ERROR = RSeverity 130
pattern R_SEVERITY_FATAL :: RSeverity
pattern R_SEVERITY_FATAL = RSeverity 131

-- | What the system does with the application, on iOS and Android (desktop
-- systems send none of these). A pause is not always followed by
-- R_APP_DID_PAUSE: pulling down the notifications (iOS) or a dialog of the
-- system in front (Android) gives R_APP_WILL_PAUSE, then R_APP_DID_RESUME.
-- At the start, R_APP_WILL_RESUME and R_APP_DID_RESUME may come too.
--
--   leaving the front   R_APP_WILL_PAUSE    still seen: save what must not be lost
--   in the background   R_APP_DID_PAUSE     not seen, no GPU work: Raven stops drawing
--   coming back         R_APP_WILL_RESUME   Raven draws again
--   in front again      R_APP_DID_RESUME    takes input again
newtype RAppEvent = RAppEvent CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The application is about to leave the front (home, app switcher, a call). Save the state now.
pattern R_APP_WILL_PAUSE :: RAppEvent
pattern R_APP_WILL_PAUSE = RAppEvent 2944
-- | The application is in the background: Raven has stopped drawing, and waited until the GPU was idle.
pattern R_APP_DID_PAUSE :: RAppEvent
pattern R_APP_DID_PAUSE = RAppEvent 2945
-- | The application is coming back to the front: Raven draws again.
pattern R_APP_WILL_RESUME :: RAppEvent
pattern R_APP_WILL_RESUME = RAppEvent 2946
-- | The application is in front and takes input again.
pattern R_APP_DID_RESUME :: RAppEvent
pattern R_APP_DID_RESUME = RAppEvent 2947
-- | The system is low on memory: free what can be made again. Raven then drops its own caches and trims its heap.
pattern R_APP_LOW_MEMORY :: RAppEvent
pattern R_APP_LOW_MEMORY = RAppEvent 2948
-- | The application is about to end (Android: the activity is finishing; its window is closed right after).
pattern R_APP_WILL_TERMINATE :: RAppEvent
pattern R_APP_WILL_TERMINATE = RAppEvent 2949

newtype RWindowFlags = RWindowFlags CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_WINDOW_DEFAULT :: RWindowFlags
pattern R_WINDOW_DEFAULT = RWindowFlags 0
pattern R_WINDOW_NO_RESIZE :: RWindowFlags
pattern R_WINDOW_NO_RESIZE = RWindowFlags 1
pattern R_WINDOW_HIDDEN :: RWindowFlags
pattern R_WINDOW_HIDDEN = RWindowFlags 2
pattern R_WINDOW_BORDERLESS :: RWindowFlags
pattern R_WINDOW_BORDERLESS = RWindowFlags 4
pattern R_WINDOW_MAXIMIZED :: RWindowFlags
pattern R_WINDOW_MAXIMIZED = RWindowFlags 8
-- | No title bar from the OS: the content covers the whole window and
-- draws its own header, with a R_WIDGET_HEADER_BAR (raven_shell.h) or
-- with any widget given to Rwidget_set_window_drag. The window is still
-- moved, resized, snapped and maximized by the OS, as it does for its own
-- title bars.
pattern R_WINDOW_CUSTOM_HEADER :: RWindowFlags
pattern R_WINDOW_CUSTOM_HEADER = RWindowFlags 16
-- | The window can be seen through: where the application draws nothing
-- opaque, what is behind the window on the screen shows (the desktop,
-- the other applications), not a color of the application. Glass then
-- looks at the screen itself. What the OS does to what shows through is
-- chosen with Rwindow_set_backdrop. See RBackdrop for what each window
-- system can do.
pattern R_WINDOW_TRANSPARENT :: RWindowFlags
pattern R_WINDOW_TRANSPARENT = RWindowFlags 32
-- | A splash screen: shown while the application starts. No frame (it
-- implies R_WINDOW_BORDERLESS and R_WINDOW_NO_RESIZE, and cancels
-- R_WINDOW_MAXIMIZED and R_WINDOW_CUSTOM_HEADER), centered on the screen
-- before it is first shown and again when its size changes, above the
-- other windows, out of the taskbar and of Alt+Tab (Windows), of the
-- Window menu and of Cmd+` (macOS), typed _NET_WM_WINDOW_TYPE_SPLASH on
-- X11. Wayland gives it no place of its own: it is a window without frame
-- there. The application destroys it once its main window is ready
-- (creating the main window first keeps Ris_running true).
pattern R_WINDOW_SPLASH_SCREEN :: RWindowFlags
pattern R_WINDOW_SPLASH_SCREEN = RWindowFlags 64

-- | Where a window in picture in picture goes (Rwindow_set_picture_in_picture_layout).
newtype RPictureInPictureCorner = RPictureInPictureCorner CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_PIP_BOTTOM_RIGHT :: RPictureInPictureCorner
pattern R_PIP_BOTTOM_RIGHT = RPictureInPictureCorner 1920
pattern R_PIP_BOTTOM_LEFT :: RPictureInPictureCorner
pattern R_PIP_BOTTOM_LEFT = RPictureInPictureCorner 1921
pattern R_PIP_TOP_RIGHT :: RPictureInPictureCorner
pattern R_PIP_TOP_RIGHT = RPictureInPictureCorner 1922
pattern R_PIP_TOP_LEFT :: RPictureInPictureCorner
pattern R_PIP_TOP_LEFT = RPictureInPictureCorner 1923

-- | What is seen behind a window created with R_WINDOW_TRANSPARENT.
--
--   Windows 11          every value
--   Windows 10          TRANSPARENT, BLUR, ACRYLIC (MICA gives ACRYLIC)
--   macOS               TRANSPARENT; other backdrops fall back to transparency
--   X11                 TRANSPARENT with any compositing manager; BLUR where
--                       the compositor blurs on request (KWin; picom and
--                       others with their own settings); ACRYLIC and MICA
--                       give BLUR
--   no compositor       nothing: the window stays opaque
newtype RBackdrop = RBackdrop CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Opaque: the window color, or the wallpaper of the theme.
pattern R_BACKDROP_NONE :: RBackdrop
pattern R_BACKDROP_NONE = RBackdrop 1024
-- | The screen behind the window, as it is.
pattern R_BACKDROP_TRANSPARENT :: RBackdrop
pattern R_BACKDROP_TRANSPARENT = RBackdrop 1025
-- | The screen behind the window, blurred by the OS.
pattern R_BACKDROP_BLUR :: RBackdrop
pattern R_BACKDROP_BLUR = RBackdrop 1026
-- | Blurred, tinted and grained by the OS (the acrylic of Windows).
pattern R_BACKDROP_ACRYLIC :: RBackdrop
pattern R_BACKDROP_ACRYLIC = RBackdrop 1027
-- | A soft tint taken from the wallpaper of the desktop (the mica of Windows 11).
pattern R_BACKDROP_MICA :: RBackdrop
pattern R_BACKDROP_MICA = RBackdrop 1028

newtype RWindowSystem = RWindowSystem CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_WINDOW_SYSTEM_NONE :: RWindowSystem
pattern R_WINDOW_SYSTEM_NONE = RWindowSystem 144
pattern R_WINDOW_SYSTEM_WIN32 :: RWindowSystem
pattern R_WINDOW_SYSTEM_WIN32 = RWindowSystem 145
pattern R_WINDOW_SYSTEM_X11 :: RWindowSystem
pattern R_WINDOW_SYSTEM_X11 = RWindowSystem 146
pattern R_WINDOW_SYSTEM_WAYLAND :: RWindowSystem
pattern R_WINDOW_SYSTEM_WAYLAND = RWindowSystem 147
pattern R_WINDOW_SYSTEM_COCOA :: RWindowSystem
pattern R_WINDOW_SYSTEM_COCOA = RWindowSystem 148
pattern R_WINDOW_SYSTEM_EMSCRIPTEN :: RWindowSystem
pattern R_WINDOW_SYSTEM_EMSCRIPTEN = RWindowSystem 149
pattern R_WINDOW_SYSTEM_ANDROID :: RWindowSystem
pattern R_WINDOW_SYSTEM_ANDROID = RWindowSystem 150
pattern R_WINDOW_SYSTEM_UIKIT :: RWindowSystem
pattern R_WINDOW_SYSTEM_UIKIT = RWindowSystem 151

-- | Whether the state of a widget is remembered with the window it is in
-- (Rwidget_set_remember, Remember="..." in XML). See Rwindow_set_remember.
newtype RRemember = RRemember CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Named Splitters, TabViews, Switchers, Tables, TreeViews, Expanders and DockAreas are remembered; ScrollBoxes are not.
pattern R_REMEMBER_DEFAULT :: RRemember
pattern R_REMEMBER_DEFAULT = RRemember 3344
-- | Remembered when it has a name, a ScrollBox (its scroll offset) too.
pattern R_REMEMBER_ALWAYS :: RRemember
pattern R_REMEMBER_ALWAYS = RRemember 3345
-- | Neither the widget nor what it contains is remembered.
pattern R_REMEMBER_NEVER :: RRemember
pattern R_REMEMBER_NEVER = RRemember 3346

-- | What a text input holds: on mobile it picks the on-screen keyboard (letters, @, digits...).
newtype RTextInputType = RTextInputType CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_TEXT_INPUT_TYPE_TEXT :: RTextInputType
pattern R_TEXT_INPUT_TYPE_TEXT = RTextInputType 2912
pattern R_TEXT_INPUT_TYPE_EMAIL :: RTextInputType
pattern R_TEXT_INPUT_TYPE_EMAIL = RTextInputType 2913
pattern R_TEXT_INPUT_TYPE_NUMBER :: RTextInputType
pattern R_TEXT_INPUT_TYPE_NUMBER = RTextInputType 2914
-- | Digits and a decimal separator.
pattern R_TEXT_INPUT_TYPE_DECIMAL :: RTextInputType
pattern R_TEXT_INPUT_TYPE_DECIMAL = RTextInputType 2915
pattern R_TEXT_INPUT_TYPE_PHONE :: RTextInputType
pattern R_TEXT_INPUT_TYPE_PHONE = RTextInputType 2916
pattern R_TEXT_INPUT_TYPE_URL :: RTextInputType
pattern R_TEXT_INPUT_TYPE_URL = RTextInputType 2917
pattern R_TEXT_INPUT_TYPE_SEARCH :: RTextInputType
pattern R_TEXT_INPUT_TYPE_SEARCH = RTextInputType 2918

-- | The label and meaning of the return key of the on-screen keyboard. Enter does the same on every key.
newtype RReturnKey = RReturnKey CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_RETURN_KEY_DEFAULT :: RReturnKey
pattern R_RETURN_KEY_DEFAULT = RReturnKey 2928
pattern R_RETURN_KEY_DONE :: RReturnKey
pattern R_RETURN_KEY_DONE = RReturnKey 2929
pattern R_RETURN_KEY_GO :: RReturnKey
pattern R_RETURN_KEY_GO = RReturnKey 2930
pattern R_RETURN_KEY_NEXT :: RReturnKey
pattern R_RETURN_KEY_NEXT = RReturnKey 2931
pattern R_RETURN_KEY_SEARCH :: RReturnKey
pattern R_RETURN_KEY_SEARCH = RReturnKey 2932
pattern R_RETURN_KEY_SEND :: RReturnKey
pattern R_RETURN_KEY_SEND = RReturnKey 2933

-- | Edges and corners of a window, for Rwindow_begin_resize.
newtype RWindowEdge = RWindowEdge CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_EDGE_LEFT :: RWindowEdge
pattern R_EDGE_LEFT = RWindowEdge 208
pattern R_EDGE_RIGHT :: RWindowEdge
pattern R_EDGE_RIGHT = RWindowEdge 209
pattern R_EDGE_TOP :: RWindowEdge
pattern R_EDGE_TOP = RWindowEdge 210
pattern R_EDGE_BOTTOM :: RWindowEdge
pattern R_EDGE_BOTTOM = RWindowEdge 211
pattern R_EDGE_TOP_LEFT :: RWindowEdge
pattern R_EDGE_TOP_LEFT = RWindowEdge 212
pattern R_EDGE_TOP_RIGHT :: RWindowEdge
pattern R_EDGE_TOP_RIGHT = RWindowEdge 213
pattern R_EDGE_BOTTOM_LEFT :: RWindowEdge
pattern R_EDGE_BOTTOM_LEFT = RWindowEdge 214
pattern R_EDGE_BOTTOM_RIGHT :: RWindowEdge
pattern R_EDGE_BOTTOM_RIGHT = RWindowEdge 215

newtype RMouseButton = RMouseButton CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_MOUSE_LEFT :: RMouseButton
pattern R_MOUSE_LEFT = RMouseButton 0
pattern R_MOUSE_RIGHT :: RMouseButton
pattern R_MOUSE_RIGHT = RMouseButton 1
pattern R_MOUSE_MIDDLE :: RMouseButton
pattern R_MOUSE_MIDDLE = RMouseButton 2
pattern R_MOUSE_X1 :: RMouseButton
pattern R_MOUSE_X1 = RMouseButton 3
pattern R_MOUSE_X2 :: RMouseButton
pattern R_MOUSE_X2 = RMouseButton 4

newtype RModifier = RModifier CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_MOD_SHIFT :: RModifier
pattern R_MOD_SHIFT = RModifier 1
pattern R_MOD_CTRL :: RModifier
pattern R_MOD_CTRL = RModifier 2
pattern R_MOD_ALT :: RModifier
pattern R_MOD_ALT = RModifier 4
pattern R_MOD_SUPER :: RModifier
pattern R_MOD_SUPER = RModifier 8

newtype RCursor = RCursor CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_CURSOR_ARROW :: RCursor
pattern R_CURSOR_ARROW = RCursor 176
pattern R_CURSOR_IBEAM :: RCursor
pattern R_CURSOR_IBEAM = RCursor 177
pattern R_CURSOR_HAND :: RCursor
pattern R_CURSOR_HAND = RCursor 178
pattern R_CURSOR_CROSSHAIR :: RCursor
pattern R_CURSOR_CROSSHAIR = RCursor 179
pattern R_CURSOR_RESIZE_H :: RCursor
pattern R_CURSOR_RESIZE_H = RCursor 180
pattern R_CURSOR_RESIZE_V :: RCursor
pattern R_CURSOR_RESIZE_V = RCursor 181
pattern R_CURSOR_RESIZE_NWSE :: RCursor
pattern R_CURSOR_RESIZE_NWSE = RCursor 182
pattern R_CURSOR_RESIZE_NESW :: RCursor
pattern R_CURSOR_RESIZE_NESW = RCursor 183
pattern R_CURSOR_MOVE :: RCursor
pattern R_CURSOR_MOVE = RCursor 184
pattern R_CURSOR_NOT_ALLOWED :: RCursor
pattern R_CURSOR_NOT_ALLOWED = RCursor 185
-- | No pointer at all (a game that hides it). Windows; elsewhere the arrow.
pattern R_CURSOR_NONE :: RCursor
pattern R_CURSOR_NONE = RCursor 186

-- | Keyboard keys. Printable keys use their upper-case ASCII code.
newtype RKey = RKey CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_KEY_UNKNOWN :: RKey
pattern R_KEY_UNKNOWN = RKey 0
pattern R_KEY_SPACE :: RKey
pattern R_KEY_SPACE = RKey 32
pattern R_KEY_APOSTROPHE :: RKey
pattern R_KEY_APOSTROPHE = RKey 39
pattern R_KEY_COMMA :: RKey
pattern R_KEY_COMMA = RKey 44
pattern R_KEY_MINUS :: RKey
pattern R_KEY_MINUS = RKey 45
pattern R_KEY_PERIOD :: RKey
pattern R_KEY_PERIOD = RKey 46
pattern R_KEY_SLASH :: RKey
pattern R_KEY_SLASH = RKey 47
pattern R_KEY_0 :: RKey
pattern R_KEY_0 = RKey 48
pattern R_KEY_1 :: RKey
pattern R_KEY_1 = RKey 49
pattern R_KEY_2 :: RKey
pattern R_KEY_2 = RKey 50
pattern R_KEY_3 :: RKey
pattern R_KEY_3 = RKey 51
pattern R_KEY_4 :: RKey
pattern R_KEY_4 = RKey 52
pattern R_KEY_5 :: RKey
pattern R_KEY_5 = RKey 53
pattern R_KEY_6 :: RKey
pattern R_KEY_6 = RKey 54
pattern R_KEY_7 :: RKey
pattern R_KEY_7 = RKey 55
pattern R_KEY_8 :: RKey
pattern R_KEY_8 = RKey 56
pattern R_KEY_9 :: RKey
pattern R_KEY_9 = RKey 57
pattern R_KEY_SEMICOLON :: RKey
pattern R_KEY_SEMICOLON = RKey 59
pattern R_KEY_EQUAL :: RKey
pattern R_KEY_EQUAL = RKey 61
pattern R_KEY_A :: RKey
pattern R_KEY_A = RKey 65
pattern R_KEY_B :: RKey
pattern R_KEY_B = RKey 66
pattern R_KEY_C :: RKey
pattern R_KEY_C = RKey 67
pattern R_KEY_D :: RKey
pattern R_KEY_D = RKey 68
pattern R_KEY_E :: RKey
pattern R_KEY_E = RKey 69
pattern R_KEY_F :: RKey
pattern R_KEY_F = RKey 70
pattern R_KEY_G :: RKey
pattern R_KEY_G = RKey 71
pattern R_KEY_H :: RKey
pattern R_KEY_H = RKey 72
pattern R_KEY_I :: RKey
pattern R_KEY_I = RKey 73
pattern R_KEY_J :: RKey
pattern R_KEY_J = RKey 74
pattern R_KEY_K :: RKey
pattern R_KEY_K = RKey 75
pattern R_KEY_L :: RKey
pattern R_KEY_L = RKey 76
pattern R_KEY_M :: RKey
pattern R_KEY_M = RKey 77
pattern R_KEY_N :: RKey
pattern R_KEY_N = RKey 78
pattern R_KEY_O :: RKey
pattern R_KEY_O = RKey 79
pattern R_KEY_P :: RKey
pattern R_KEY_P = RKey 80
pattern R_KEY_Q :: RKey
pattern R_KEY_Q = RKey 81
pattern R_KEY_R :: RKey
pattern R_KEY_R = RKey 82
pattern R_KEY_S :: RKey
pattern R_KEY_S = RKey 83
pattern R_KEY_T :: RKey
pattern R_KEY_T = RKey 84
pattern R_KEY_U :: RKey
pattern R_KEY_U = RKey 85
pattern R_KEY_V :: RKey
pattern R_KEY_V = RKey 86
pattern R_KEY_W :: RKey
pattern R_KEY_W = RKey 87
pattern R_KEY_X :: RKey
pattern R_KEY_X = RKey 88
pattern R_KEY_Y :: RKey
pattern R_KEY_Y = RKey 89
pattern R_KEY_Z :: RKey
pattern R_KEY_Z = RKey 90
pattern R_KEY_LEFT_BRACKET :: RKey
pattern R_KEY_LEFT_BRACKET = RKey 91
pattern R_KEY_BACKSLASH :: RKey
pattern R_KEY_BACKSLASH = RKey 92
pattern R_KEY_RIGHT_BRACKET :: RKey
pattern R_KEY_RIGHT_BRACKET = RKey 93
pattern R_KEY_GRAVE :: RKey
pattern R_KEY_GRAVE = RKey 96
pattern R_KEY_ESCAPE :: RKey
pattern R_KEY_ESCAPE = RKey 256
pattern R_KEY_ENTER :: RKey
pattern R_KEY_ENTER = RKey 257
pattern R_KEY_TAB :: RKey
pattern R_KEY_TAB = RKey 258
pattern R_KEY_BACKSPACE :: RKey
pattern R_KEY_BACKSPACE = RKey 259
pattern R_KEY_INSERT :: RKey
pattern R_KEY_INSERT = RKey 260
pattern R_KEY_DELETE :: RKey
pattern R_KEY_DELETE = RKey 261
pattern R_KEY_RIGHT :: RKey
pattern R_KEY_RIGHT = RKey 262
pattern R_KEY_LEFT :: RKey
pattern R_KEY_LEFT = RKey 263
pattern R_KEY_DOWN :: RKey
pattern R_KEY_DOWN = RKey 264
pattern R_KEY_UP :: RKey
pattern R_KEY_UP = RKey 265
pattern R_KEY_PAGE_UP :: RKey
pattern R_KEY_PAGE_UP = RKey 266
pattern R_KEY_PAGE_DOWN :: RKey
pattern R_KEY_PAGE_DOWN = RKey 267
pattern R_KEY_HOME :: RKey
pattern R_KEY_HOME = RKey 268
pattern R_KEY_END :: RKey
pattern R_KEY_END = RKey 269
pattern R_KEY_CAPS_LOCK :: RKey
pattern R_KEY_CAPS_LOCK = RKey 270
pattern R_KEY_PRINT_SCREEN :: RKey
pattern R_KEY_PRINT_SCREEN = RKey 271
pattern R_KEY_PAUSE :: RKey
pattern R_KEY_PAUSE = RKey 272
pattern R_KEY_F1 :: RKey
pattern R_KEY_F1 = RKey 273
pattern R_KEY_F2 :: RKey
pattern R_KEY_F2 = RKey 274
pattern R_KEY_F3 :: RKey
pattern R_KEY_F3 = RKey 275
pattern R_KEY_F4 :: RKey
pattern R_KEY_F4 = RKey 276
pattern R_KEY_F5 :: RKey
pattern R_KEY_F5 = RKey 277
pattern R_KEY_F6 :: RKey
pattern R_KEY_F6 = RKey 278
pattern R_KEY_F7 :: RKey
pattern R_KEY_F7 = RKey 279
pattern R_KEY_F8 :: RKey
pattern R_KEY_F8 = RKey 280
pattern R_KEY_F9 :: RKey
pattern R_KEY_F9 = RKey 281
pattern R_KEY_F10 :: RKey
pattern R_KEY_F10 = RKey 282
pattern R_KEY_F11 :: RKey
pattern R_KEY_F11 = RKey 283
pattern R_KEY_F12 :: RKey
pattern R_KEY_F12 = RKey 284
pattern R_KEY_KP_0 :: RKey
pattern R_KEY_KP_0 = RKey 285
pattern R_KEY_KP_1 :: RKey
pattern R_KEY_KP_1 = RKey 286
pattern R_KEY_KP_2 :: RKey
pattern R_KEY_KP_2 = RKey 287
pattern R_KEY_KP_3 :: RKey
pattern R_KEY_KP_3 = RKey 288
pattern R_KEY_KP_4 :: RKey
pattern R_KEY_KP_4 = RKey 289
pattern R_KEY_KP_5 :: RKey
pattern R_KEY_KP_5 = RKey 290
pattern R_KEY_KP_6 :: RKey
pattern R_KEY_KP_6 = RKey 291
pattern R_KEY_KP_7 :: RKey
pattern R_KEY_KP_7 = RKey 292
pattern R_KEY_KP_8 :: RKey
pattern R_KEY_KP_8 = RKey 293
pattern R_KEY_KP_9 :: RKey
pattern R_KEY_KP_9 = RKey 294
pattern R_KEY_KP_DECIMAL :: RKey
pattern R_KEY_KP_DECIMAL = RKey 295
pattern R_KEY_KP_DIVIDE :: RKey
pattern R_KEY_KP_DIVIDE = RKey 296
pattern R_KEY_KP_MULTIPLY :: RKey
pattern R_KEY_KP_MULTIPLY = RKey 297
pattern R_KEY_KP_SUBTRACT :: RKey
pattern R_KEY_KP_SUBTRACT = RKey 298
pattern R_KEY_KP_ADD :: RKey
pattern R_KEY_KP_ADD = RKey 299
pattern R_KEY_KP_ENTER :: RKey
pattern R_KEY_KP_ENTER = RKey 300
pattern R_KEY_LEFT_SHIFT :: RKey
pattern R_KEY_LEFT_SHIFT = RKey 301
pattern R_KEY_LEFT_CTRL :: RKey
pattern R_KEY_LEFT_CTRL = RKey 302
pattern R_KEY_LEFT_ALT :: RKey
pattern R_KEY_LEFT_ALT = RKey 303
pattern R_KEY_LEFT_SUPER :: RKey
pattern R_KEY_LEFT_SUPER = RKey 304
pattern R_KEY_RIGHT_SHIFT :: RKey
pattern R_KEY_RIGHT_SHIFT = RKey 305
pattern R_KEY_RIGHT_CTRL :: RKey
pattern R_KEY_RIGHT_CTRL = RKey 306
pattern R_KEY_RIGHT_ALT :: RKey
pattern R_KEY_RIGHT_ALT = RKey 307
pattern R_KEY_RIGHT_SUPER :: RKey
pattern R_KEY_RIGHT_SUPER = RKey 308
pattern R_KEY_MENU :: RKey
pattern R_KEY_MENU = RKey 309
pattern R_KEY_COUNT :: RKey
pattern R_KEY_COUNT = RKey 310

newtype REventType = REventType CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_EVENT_NONE :: REventType
pattern R_EVENT_NONE = REventType 192
pattern R_EVENT_MOUSE_MOVE :: REventType
pattern R_EVENT_MOUSE_MOVE = REventType 193
pattern R_EVENT_MOUSE_DOWN :: REventType
pattern R_EVENT_MOUSE_DOWN = REventType 194
pattern R_EVENT_MOUSE_UP :: REventType
pattern R_EVENT_MOUSE_UP = REventType 195
pattern R_EVENT_MOUSE_WHEEL :: REventType
pattern R_EVENT_MOUSE_WHEEL = REventType 196
pattern R_EVENT_MOUSE_ENTER :: REventType
pattern R_EVENT_MOUSE_ENTER = REventType 197
pattern R_EVENT_MOUSE_LEAVE :: REventType
pattern R_EVENT_MOUSE_LEAVE = REventType 198
pattern R_EVENT_KEY_DOWN :: REventType
pattern R_EVENT_KEY_DOWN = REventType 199
pattern R_EVENT_KEY_UP :: REventType
pattern R_EVENT_KEY_UP = REventType 200
-- | A character was typed. `codepoint` holds the Unicode scalar value.
pattern R_EVENT_TEXT :: REventType
pattern R_EVENT_TEXT = REventType 201
pattern R_EVENT_FOCUS_GAINED :: REventType
pattern R_EVENT_FOCUS_GAINED = REventType 202
pattern R_EVENT_FOCUS_LOST :: REventType
pattern R_EVENT_FOCUS_LOST = REventType 203

-- | Moments of a drag coming from another application (files from the file manager, text...).
newtype RDropPhase = RDropPhase CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The pointer came over the target.
pattern R_DROP_ENTER :: RDropPhase
pattern R_DROP_ENTER = RDropPhase 224
-- | It moves over the target.
pattern R_DROP_MOVE :: RDropPhase
pattern R_DROP_MOVE = RDropPhase 225
-- | It left the target without dropping.
pattern R_DROP_LEAVE :: RDropPhase
pattern R_DROP_LEAVE = RDropPhase 226
-- | The user dropped: `paths` and `text` hold what was dropped.
pattern R_DROP_DROPPED :: RDropPhase
pattern R_DROP_DROPPED = RDropPhase 227

-- | What the application that takes a drag does with it (Rdrag_begin_external): a bitmask of what is allowed, or the one done.
newtype RDragOperation = RDragOperation CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Nothing was taken: dropped where nothing accepted it, or cancelled.
pattern R_DRAG_OPERATION_NONE :: RDragOperation
pattern R_DRAG_OPERATION_NONE = RDragOperation 0
-- | The target made a copy: the source keeps its data.
pattern R_DRAG_OPERATION_COPY :: RDragOperation
pattern R_DRAG_OPERATION_COPY = RDragOperation 1
-- | The target took the data: the source removes it (a file the file manager moved...).
pattern R_DRAG_OPERATION_MOVE :: RDragOperation
pattern R_DRAG_OPERATION_MOVE = RDragOperation 2
-- | The target made a link, an alias or a shortcut to it.
pattern R_DRAG_OPERATION_LINK :: RDragOperation
pattern R_DRAG_OPERATION_LINK = RDragOperation 4

-- | What a finger does on a widget (Rwidget_set_touch_mode).
newtype RTouchMode = RTouchMode CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The finger scrolls what scrolls under it, and is a mouse elsewhere (default).
pattern R_TOUCH_MODE_AUTO :: RTouchMode
pattern R_TOUCH_MODE_AUTO = RTouchMode 1152
-- | A finger moving on the widget always scrolls what contains it, even over a control that drags.
pattern R_TOUCH_MODE_SCROLL :: RTouchMode
pattern R_TOUCH_MODE_SCROLL = RTouchMode 1153
-- | The finger is a mouse on the widget: pressing presses at once, moving drags, nothing scrolls.
pattern R_TOUCH_MODE_MOUSE :: RTouchMode
pattern R_TOUCH_MODE_MOUSE = RTouchMode 1154
-- | Fingers are ignored on the widget (only its touch callback sees them): a surface for the pen.
pattern R_TOUCH_MODE_NONE :: RTouchMode
pattern R_TOUCH_MODE_NONE = RTouchMode 1155

newtype RTouchPhase = RTouchPhase CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | A finger came down.
pattern R_TOUCH_DOWN :: RTouchPhase
pattern R_TOUCH_DOWN = RTouchPhase 1168
pattern R_TOUCH_MOVE :: RTouchPhase
pattern R_TOUCH_MOVE = RTouchPhase 1169
-- | The finger was lifted.
pattern R_TOUCH_UP :: RTouchPhase
pattern R_TOUCH_UP = RTouchPhase 1170
-- | The system took the finger away (a gesture of its own, the window lost it): nothing must happen as for a lift.
pattern R_TOUCH_CANCEL :: RTouchPhase
pattern R_TOUCH_CANCEL = RTouchPhase 1171

newtype RPenPhase = RPenPhase CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The tip touched the screen.
pattern R_PEN_DOWN :: RPenPhase
pattern R_PEN_DOWN = RPenPhase 1184
-- | The pen moves while touching.
pattern R_PEN_MOVE :: RPenPhase
pattern R_PEN_MOVE = RPenPhase 1185
-- | The tip left the screen.
pattern R_PEN_UP :: RPenPhase
pattern R_PEN_UP = RPenPhase 1186
-- | The pen moves near the screen without touching it.
pattern R_PEN_HOVER :: RPenPhase
pattern R_PEN_HOVER = RPenPhase 1187
-- | The pen went out of reach.
pattern R_PEN_LEAVE :: RPenPhase
pattern R_PEN_LEAVE = RPenPhase 1188

-- | Buttons on the side of a pen (RPenEvent::buttons).
newtype RPenButton = RPenButton CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_PEN_BUTTON_BARREL :: RPenButton
pattern R_PEN_BUTTON_BARREL = RPenButton 1
pattern R_PEN_BUTTON_BARREL2 :: RPenButton
pattern R_PEN_BUTTON_BARREL2 = RPenButton 2

newtype RGesturePhase = RGesturePhase CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | A second finger came down (a touch screen), or the system recognized a gesture (a trackpad).
pattern R_GESTURE_BEGIN :: RGesturePhase
pattern R_GESTURE_BEGIN = RGesturePhase 1200
pattern R_GESTURE_UPDATE :: RGesturePhase
pattern R_GESTURE_UPDATE = RGesturePhase 1201
-- | Fewer than two fingers remain, or the fingers left the trackpad (RGestureEvent::cancelled: the system took the gesture back).
pattern R_GESTURE_END :: RGesturePhase
pattern R_GESTURE_END = RGesturePhase 1202

-- | What the fingers of a gesture do (RGestureEvent::kind).
newtype RGestureKind = RGestureKind CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Two fingers that pinch, turn and move together: scale, rotation and pan.
pattern R_GESTURE_PINCH :: RGestureKind
pattern R_GESTURE_PINCH = RGestureKind 1216
-- | Three or more fingers that move together on a trackpad: only the pan
-- (scale stays 1). By default, a swipe across goes back or forward.
pattern R_GESTURE_SWIPE :: RGestureKind
pattern R_GESTURE_SWIPE = RGestureKind 1217

-- | Where the fingers of a gesture are (RGestureEvent::device).
newtype RGestureDevice = RGestureDevice CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | On the screen: the library recognized the gesture.
pattern R_GESTURE_DEVICE_TOUCHSCREEN :: RGestureDevice
pattern R_GESTURE_DEVICE_TOUCHSCREEN = RGestureDevice 1232
-- | On a trackpad: the system recognized the gesture; the fingers are not on the window (x, y is the pointer).
pattern R_GESTURE_DEVICE_TRACKPAD :: RGestureDevice
pattern R_GESTURE_DEVICE_TRACKPAD = RGestureDevice 1233

-- | The looks. Each one comes dark and light.
--
-- Raven's looks are the default; the ones of the platforms imitate them
-- closely (their shapes, colors, sizes, states and motion), without using
-- their widgets. The looks of the platforms are opaque, except macOS Glass
-- (macOS 26), whose bars, menus and floating surfaces are glass as on the
-- system; the glass materials themselves (Rtheme_set_material) belong to
-- the glass looks of Raven.
newtype RLook = RLook CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Raven, flat and dense, for tools. The look at start.
pattern R_LOOK_RAVEN_DARK :: RLook
pattern R_LOOK_RAVEN_DARK = RLook 224
pattern R_LOOK_RAVEN_LIGHT :: RLook
pattern R_LOOK_RAVEN_LIGHT = RLook 225
-- | Raven in glass: controls are capsules of translucent glass that refract
-- and blur what is behind them, catch the light on their rim and react
-- to the pointer with short animations. Windows get a soft colored
-- background unless they have their own (Rwindow_set_background,
-- Rwindow_set_clear_color).
pattern R_LOOK_RAVEN_GLASS_DARK :: RLook
pattern R_LOOK_RAVEN_GLASS_DARK = RLook 226
pattern R_LOOK_RAVEN_GLASS_LIGHT :: RLook
pattern R_LOOK_RAVEN_GLASS_LIGHT = RLook 227
-- | High contrast, for low vision: pure black and white, yellow (or blue)
-- focus and selection, thick borders, larger text (raven_accessibility.h,
-- Raccessibility_set_high_contrast).
pattern R_LOOK_RAVEN_HIGH_CONTRAST_DARK :: RLook
pattern R_LOOK_RAVEN_HIGH_CONTRAST_DARK = RLook 228
pattern R_LOOK_RAVEN_HIGH_CONTRAST_LIGHT :: RLook
pattern R_LOOK_RAVEN_HIGH_CONTRAST_LIGHT = RLook 229
-- | Windows 11 (Fluent): its controls, its colors, the accent color the
-- user chose (on Windows), the Segoe UI font when the system has it, and
-- motion without bounce.
pattern R_LOOK_WINDOWS_DARK :: RLook
pattern R_LOOK_WINDOWS_DARK = RLook 230
pattern R_LOOK_WINDOWS_LIGHT :: RLook
pattern R_LOOK_WINDOWS_LIGHT = RLook 231
-- | macOS (Sequoia, Aqua): its controls, its colors, the accent color the
-- user chose (on macOS), the San Francisco font when the system has it,
-- no change under the pointer, and selections in the accent color.
pattern R_LOOK_MACOS_DARK :: RLook
pattern R_LOOK_MACOS_DARK = RLook 232
pattern R_LOOK_MACOS_LIGHT :: RLook
pattern R_LOOK_MACOS_LIGHT = RLook 233
-- | GNOME (libadwaita), the desktop of most Linux distributions: flat
-- rounded controls, the accent and the font of the desktop (on Linux).
pattern R_LOOK_GNOME_DARK :: RLook
pattern R_LOOK_GNOME_DARK = RLook 234
pattern R_LOOK_GNOME_LIGHT :: RLook
pattern R_LOOK_GNOME_LIGHT = RLook 235
-- | The look of the platform the application runs on: Windows on Windows,
-- macOS on macOS (macOS Glass from macOS 26 on), GNOME on Linux and the
-- other systems.
pattern R_LOOK_NATIVE_DARK :: RLook
pattern R_LOOK_NATIVE_DARK = RLook 236
pattern R_LOOK_NATIVE_LIGHT :: RLook
pattern R_LOOK_NATIVE_LIGHT = RLook 237
-- | macOS 26 (Tahoe, Liquid Glass): the controls of macOS, larger and
-- rounder, and glass where the system puts it, on what floats above the
-- content: header bars and their buttons, menus, drop-down lists,
-- tooltips, sheets; the knobs of sliders and switches turn into a lens
-- of clear glass while they are held. The content itself (fields, lists,
-- text) stays opaque. The accent color and the font of the system, on
-- macOS.
pattern R_LOOK_MACOS_GLASS_DARK :: RLook
pattern R_LOOK_MACOS_GLASS_DARK = RLook 238
pattern R_LOOK_MACOS_GLASS_LIGHT :: RLook
pattern R_LOOK_MACOS_GLASS_LIGHT = RLook 239

-- | @deprecated The built-in themes of Raven 0.2, now looks: R_THEME_DARK is
-- R_LOOK_RAVEN_DARK and so on, and Rtheme_apply is Rlook_set.
newtype RTheme = RTheme CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Flat, dense themes for tools.
pattern R_THEME_DARK :: RTheme
pattern R_THEME_DARK = RTheme 224
pattern R_THEME_LIGHT :: RTheme
pattern R_THEME_LIGHT = RTheme 225
-- | Glass themes: controls are capsules of translucent glass that refract
-- and blur what is behind them, catch the light on their rim and react
-- to the pointer with short animations. Windows get a soft colored
-- background unless they have their own (Rwindow_set_background,
-- Rwindow_set_clear_color).
pattern R_THEME_GLASS_DARK :: RTheme
pattern R_THEME_GLASS_DARK = RTheme 226
pattern R_THEME_GLASS_LIGHT :: RTheme
pattern R_THEME_GLASS_LIGHT = RTheme 227
-- | High contrast, for low vision: pure black and white, yellow (or blue)
-- focus and selection, thick borders, larger text (raven_accessibility.h,
-- Raccessibility_set_high_contrast).
pattern R_THEME_HIGH_CONTRAST_DARK :: RTheme
pattern R_THEME_HIGH_CONTRAST_DARK = RTheme 228
pattern R_THEME_HIGH_CONTRAST_LIGHT :: RTheme
pattern R_THEME_HIGH_CONTRAST_LIGHT = RTheme 229

-- | What surfaces are made of, from the clearest to the most opaque. A theme
-- has one material for everything (Rtheme_set_material); any widget can be
-- given its own (Rwidget_set_material, Material="..." in XML).
--
-- The three glasses share the same anatomy (a tint over what is behind, a
-- rim that bends it and catches the light, a shadow) and differ by how much
-- they let through. Within one material, surfaces are also told apart by
-- their height above the window: bars lie flat, panels float a little,
-- controls a little more, menus and dialogs highest; each level has a
-- brighter rim and a deeper shadow than the one below.
newtype RMaterial = RMaterial CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Opaque: filled with the colors of the theme. The material of R_THEME_DARK and R_THEME_LIGHT.
pattern R_MATERIAL_SOLID :: RMaterial
pattern R_MATERIAL_SOLID = RMaterial 736
-- | Clear glass: what is behind stays sharp enough to be recognized, strongly bent at the rim.
pattern R_MATERIAL_GLASS :: RMaterial
pattern R_MATERIAL_GLASS = RMaterial 737
-- | Frosted glass: what is behind is blurred into soft colors. The material of the glass themes.
pattern R_MATERIAL_FROSTED_GLASS :: RMaterial
pattern R_MATERIAL_FROSTED_GLASS = RMaterial 738
-- | Frosted glass colored by the accent color of the theme (or of the widget): for what must stand out.
pattern R_MATERIAL_TINTED_GLASS :: RMaterial
pattern R_MATERIAL_TINTED_GLASS = RMaterial 739
-- | Not a material: "the one of the theme". Removes the material given to a widget.
pattern R_MATERIAL_DEFAULT :: RMaterial
pattern R_MATERIAL_DEFAULT = RMaterial 740

-- | Color roles. The comment lists the widgets reading each role.
newtype RColorRole = RColorRole CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Window clear color.
pattern R_COLOR_WINDOW :: RColorRole
pattern R_COLOR_WINDOW = RColorRole 256
-- | Border background.
pattern R_COLOR_PANEL :: RColorRole
pattern R_COLOR_PANEL = RColorRole 257
-- | Border outline, list and input outlines.
pattern R_COLOR_BORDER :: RColorRole
pattern R_COLOR_BORDER = RColorRole 258
-- | Text. Inherited by the children of the widget it is set on.
pattern R_COLOR_TEXT :: RColorRole
pattern R_COLOR_TEXT = RColorRole 259
pattern R_COLOR_TEXT_DISABLED :: RColorRole
pattern R_COLOR_TEXT_DISABLED = RColorRole 260
pattern R_COLOR_TEXT_PLACEHOLDER :: RColorRole
pattern R_COLOR_TEXT_PLACEHOLDER = RColorRole 261
-- | Primary buttons, checked boxes, slider fill, progress fill.
pattern R_COLOR_ACCENT :: RColorRole
pattern R_COLOR_ACCENT = RColorRole 262
pattern R_COLOR_ACCENT_HOVERED :: RColorRole
pattern R_COLOR_ACCENT_HOVERED = RColorRole 263
pattern R_COLOR_ACCENT_PRESSED :: RColorRole
pattern R_COLOR_ACCENT_PRESSED = RColorRole 264
-- | Text and marks drawn on top of the accent color.
pattern R_COLOR_ACCENT_TEXT :: RColorRole
pattern R_COLOR_ACCENT_TEXT = RColorRole 265
-- | Button, combo box, check box background.
pattern R_COLOR_CONTROL :: RColorRole
pattern R_COLOR_CONTROL = RColorRole 266
pattern R_COLOR_CONTROL_HOVERED :: RColorRole
pattern R_COLOR_CONTROL_HOVERED = RColorRole 267
pattern R_COLOR_CONTROL_PRESSED :: RColorRole
pattern R_COLOR_CONTROL_PRESSED = RColorRole 268
pattern R_COLOR_CONTROL_BORDER :: RColorRole
pattern R_COLOR_CONTROL_BORDER = RColorRole 269
-- | Text input, spin box, list and tree background.
pattern R_COLOR_INPUT :: RColorRole
pattern R_COLOR_INPUT = RColorRole 270
-- | Keyboard focus outline.
pattern R_COLOR_FOCUS :: RColorRole
pattern R_COLOR_FOCUS = RColorRole 271
-- | Selected rows and selected text.
pattern R_COLOR_SELECTION :: RColorRole
pattern R_COLOR_SELECTION = RColorRole 272
pattern R_COLOR_ROW_HOVERED :: RColorRole
pattern R_COLOR_ROW_HOVERED = RColorRole 273
-- | Slider track, progress background, scrollbar track.
pattern R_COLOR_TRACK :: RColorRole
pattern R_COLOR_TRACK = RColorRole 274
-- | Scrollbar thumb, slider handle.
pattern R_COLOR_HANDLE :: RColorRole
pattern R_COLOR_HANDLE = RColorRole 275
pattern R_COLOR_HANDLE_HOVERED :: RColorRole
pattern R_COLOR_HANDLE_HOVERED = RColorRole 276
pattern R_COLOR_SEPARATOR :: RColorRole
pattern R_COLOR_SEPARATOR = RColorRole 277
-- | Menu bar, tab bar, expander header.
pattern R_COLOR_HEADER :: RColorRole
pattern R_COLOR_HEADER = RColorRole 278
pattern R_COLOR_HEADER_HOVERED :: RColorRole
pattern R_COLOR_HEADER_HOVERED = RColorRole 279
-- | Active tab.
pattern R_COLOR_TAB_ACTIVE :: RColorRole
pattern R_COLOR_TAB_ACTIVE = RColorRole 280
-- | Menus, combo box lists.
pattern R_COLOR_POPUP :: RColorRole
pattern R_COLOR_POPUP = RColorRole 281
pattern R_COLOR_POPUP_BORDER :: RColorRole
pattern R_COLOR_POPUP_BORDER = RColorRole 282
pattern R_COLOR_SHADOW :: RColorRole
pattern R_COLOR_SHADOW = RColorRole 283
pattern R_COLOR_TOOLTIP :: RColorRole
pattern R_COLOR_TOOLTIP = RColorRole 284
pattern R_COLOR_TOOLTIP_TEXT :: RColorRole
pattern R_COLOR_TOOLTIP_TEXT = RColorRole 285
-- | Track of a switch that is on.
pattern R_COLOR_SWITCH :: RColorRole
pattern R_COLOR_SWITCH = RColorRole 286
-- | What went well, what needs attention, what is wrong or destroys something (markers, badges, classes).
pattern R_COLOR_SUCCESS :: RColorRole
pattern R_COLOR_SUCCESS = RColorRole 287
pattern R_COLOR_WARNING :: RColorRole
pattern R_COLOR_WARNING = RColorRole 288
pattern R_COLOR_DANGER :: RColorRole
pattern R_COLOR_DANGER = RColorRole 289
-- | Links of formatted text.
pattern R_COLOR_LINK :: RColorRole
pattern R_COLOR_LINK = RColorRole 290
-- | Background of code in formatted text.
pattern R_COLOR_CODE :: RColorRole
pattern R_COLOR_CODE = RColorRole 291
-- | The matches of a search in a text editor (usually see-through).
pattern R_COLOR_SEARCH_MATCH :: RColorRole
pattern R_COLOR_SEARCH_MATCH = RColorRole 292
-- | The selected match of a search in a text editor.
pattern R_COLOR_SEARCH_CURRENT :: RColorRole
pattern R_COLOR_SEARCH_CURRENT = RColorRole 293
-- | Wavy underline of the misspelled words of a TextInput or a TextEditor (spell checking).
pattern R_COLOR_SPELLING :: RColorRole
pattern R_COLOR_SPELLING = RColorRole 294
-- | Diff view: the background of an added line and of a removed line (see-through: the background shows).
pattern R_COLOR_DIFF_ADDED :: RColorRole
pattern R_COLOR_DIFF_ADDED = RColorRole 295
pattern R_COLOR_DIFF_REMOVED :: RColorRole
pattern R_COLOR_DIFF_REMOVED = RColorRole 296
-- | Diff view: the words that changed inside an added line and inside a removed line, over the color of the line.
pattern R_COLOR_DIFF_ADDED_WORD :: RColorRole
pattern R_COLOR_DIFF_ADDED_WORD = RColorRole 297
pattern R_COLOR_DIFF_REMOVED_WORD :: RColorRole
pattern R_COLOR_DIFF_REMOVED_WORD = RColorRole 298

-- | Sizes, in logical units.
newtype RMetric = RMetric CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_METRIC_FONT_SIZE :: RMetric
pattern R_METRIC_FONT_SIZE = RMetric 320
pattern R_METRIC_CORNER_RADIUS :: RMetric
pattern R_METRIC_CORNER_RADIUS = RMetric 321
pattern R_METRIC_BORDER_WIDTH :: RMetric
pattern R_METRIC_BORDER_WIDTH = RMetric 322
-- | Height of buttons, inputs, combo boxes, tabs, menu bars.
pattern R_METRIC_CONTROL_HEIGHT :: RMetric
pattern R_METRIC_CONTROL_HEIGHT = RMetric 323
-- | Horizontal / vertical padding inside controls.
pattern R_METRIC_PADDING_X :: RMetric
pattern R_METRIC_PADDING_X = RMetric 324
pattern R_METRIC_PADDING_Y :: RMetric
pattern R_METRIC_PADDING_Y = RMetric 325
-- | Gap between an icon or a check mark and its text.
pattern R_METRIC_SPACING :: RMetric
pattern R_METRIC_SPACING = RMetric 326
pattern R_METRIC_SCROLLBAR_SIZE :: RMetric
pattern R_METRIC_SCROLLBAR_SIZE = RMetric 327
-- | Height of list, tree and menu rows.
pattern R_METRIC_ROW_HEIGHT :: RMetric
pattern R_METRIC_ROW_HEIGHT = RMetric 328
-- | Indentation per tree level.
pattern R_METRIC_INDENT :: RMetric
pattern R_METRIC_INDENT = RMetric 329
pattern R_METRIC_SPLITTER_SIZE :: RMetric
pattern R_METRIC_SPLITTER_SIZE = RMetric 330
pattern R_METRIC_CHECK_SIZE :: RMetric
pattern R_METRIC_CHECK_SIZE = RMetric 331
pattern R_METRIC_SLIDER_HANDLE_SIZE :: RMetric
pattern R_METRIC_SLIDER_HANDLE_SIZE = RMetric 332
-- | Corner radius of menus, drop-down lists and tooltips.
pattern R_METRIC_POPUP_RADIUS :: RMetric
pattern R_METRIC_POPUP_RADIUS = RMetric 333
-- | The glass of the theme: each one multiplies what the material gives,
-- 1 = unchanged. Frost (how much is blurred), refraction (how far the rim
-- bends what is behind), saturation (of what is seen through), rim (the
-- light it catches) and shadow (the one it drops).
pattern R_METRIC_GLASS_FROST :: RMetric
pattern R_METRIC_GLASS_FROST = RMetric 334
pattern R_METRIC_GLASS_REFRACTION :: RMetric
pattern R_METRIC_GLASS_REFRACTION = RMetric 335
pattern R_METRIC_GLASS_SATURATION :: RMetric
pattern R_METRIC_GLASS_SATURATION = RMetric 336
pattern R_METRIC_GLASS_RIM :: RMetric
pattern R_METRIC_GLASS_RIM = RMetric 337
pattern R_METRIC_GLASS_SHADOW :: RMetric
pattern R_METRIC_GLASS_SHADOW = RMetric 338
-- | Radius of the blur of a BackgroundBlur that was not given one.
pattern R_METRIC_BLUR_RADIUS :: RMetric
pattern R_METRIC_BLUR_RADIUS = RMetric 339

-- | The styles of a font (Rfont_get_variant).
newtype RFontStyle = RFontStyle CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_FONT_REGULAR :: RFontStyle
pattern R_FONT_REGULAR = RFontStyle 1056
pattern R_FONT_BOLD :: RFontStyle
pattern R_FONT_BOLD = RFontStyle 1057
pattern R_FONT_ITALIC :: RFontStyle
pattern R_FONT_ITALIC = RFontStyle 1058
pattern R_FONT_BOLD_ITALIC :: RFontStyle
pattern R_FONT_BOLD_ITALIC = RFontStyle 1059

newtype RFilterType = RFilterType CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_FILTER_LINEAR :: RFilterType
pattern R_FILTER_LINEAR = RFilterType 704
-- | No smoothing: keeps pixel art sharp.
pattern R_FILTER_NEAREST :: RFilterType
pattern R_FILTER_NEAREST = RFilterType 705
-- | Smooth, with mipmaps: an image shown much smaller than its size stays
-- clean instead of shimmering, for a third more GPU memory. The default
-- of the textures made from image files (Rtexture_create...). Backends
-- without mipmaps treat it as R_FILTER_LINEAR.
pattern R_FILTER_MIPMAP :: RFilterType
pattern R_FILTER_MIPMAP = RFilterType 706

newtype RWidgetType = RWidgetType CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Stacks children top to bottom. Slate: SVerticalBox.
pattern R_WIDGET_VBOX :: RWidgetType
pattern R_WIDGET_VBOX = RWidgetType 512
-- | Stacks children left to right. Slate: SHorizontalBox.
pattern R_WIDGET_HBOX :: RWidgetType
pattern R_WIDGET_HBOX = RWidgetType 513
-- | Rows and columns with spans and fill coefficients. Slate: SGridPanel.
pattern R_WIDGET_GRID :: RWidgetType
pattern R_WIDGET_GRID = RWidgetType 514
-- | Grid whose cells all have the same size. Slate: SUniformGridPanel.
pattern R_WIDGET_UNIFORM_GRID :: RWidgetType
pattern R_WIDGET_UNIFORM_GRID = RWidgetType 515
-- | Draws children on top of each other. Slate: SOverlay.
pattern R_WIDGET_OVERLAY :: RWidgetType
pattern R_WIDGET_OVERLAY = RWidgetType 516
-- | One child with a background, an outline and inner padding. Slate: SBorder.
pattern R_WIDGET_BORDER :: RWidgetType
pattern R_WIDGET_BORDER = RWidgetType 517
-- | One child with size constraints or a fixed aspect ratio. Slate: SBox.
pattern R_WIDGET_SIZE_BOX :: RWidgetType
pattern R_WIDGET_SIZE_BOX = RWidgetType 518
-- | Empty space. Slate: SSpacer.
pattern R_WIDGET_SPACER :: RWidgetType
pattern R_WIDGET_SPACER = RWidgetType 519
-- | Scrollable stack of children. Slate: SScrollBox.
pattern R_WIDGET_SCROLL_BOX :: RWidgetType
pattern R_WIDGET_SCROLL_BOX = RWidgetType 520
-- | Children separated by draggable handles. Slate: SSplitter.
pattern R_WIDGET_SPLITTER :: RWidgetType
pattern R_WIDGET_SPLITTER = RWidgetType 521
-- | Flows children and wraps to the next line. Slate: SWrapBox.
pattern R_WIDGET_WRAP_BOX :: RWidgetType
pattern R_WIDGET_WRAP_BOX = RWidgetType 522
-- | Children placed with anchors and offsets. Slate: SConstraintCanvas.
pattern R_WIDGET_CANVAS :: RWidgetType
pattern R_WIDGET_CANVAS = RWidgetType 523
-- | Shows one child at a time. Slate: SWidgetSwitcher.
pattern R_WIDGET_SWITCHER :: RWidgetType
pattern R_WIDGET_SWITCHER = RWidgetType 524
-- | Tab bar + one page per child.
pattern R_WIDGET_TAB_VIEW :: RWidgetType
pattern R_WIDGET_TAB_VIEW = RWidgetType 525
-- | Collapsible header + one child. Slate: SExpandableArea.
pattern R_WIDGET_EXPANDER :: RWidgetType
pattern R_WIDGET_EXPANDER = RWidgetType 526
pattern R_WIDGET_LABEL :: RWidgetType
pattern R_WIDGET_LABEL = RWidgetType 527
pattern R_WIDGET_BUTTON :: RWidgetType
pattern R_WIDGET_BUTTON = RWidgetType 528
pattern R_WIDGET_CHECKBOX :: RWidgetType
pattern R_WIDGET_CHECKBOX = RWidgetType 529
pattern R_WIDGET_SLIDER :: RWidgetType
pattern R_WIDGET_SLIDER = RWidgetType 530
pattern R_WIDGET_PROGRESSBAR :: RWidgetType
pattern R_WIDGET_PROGRESSBAR = RWidgetType 531
pattern R_WIDGET_IMAGE :: RWidgetType
pattern R_WIDGET_IMAGE = RWidgetType 532
pattern R_WIDGET_TEXT_INPUT :: RWidgetType
pattern R_WIDGET_TEXT_INPUT = RWidgetType 533
pattern R_WIDGET_SPIN_BOX :: RWidgetType
pattern R_WIDGET_SPIN_BOX = RWidgetType 534
pattern R_WIDGET_COMBO_BOX :: RWidgetType
pattern R_WIDGET_COMBO_BOX = RWidgetType 535
pattern R_WIDGET_SEPARATOR :: RWidgetType
pattern R_WIDGET_SEPARATOR = RWidgetType 536
pattern R_WIDGET_LIST_VIEW :: RWidgetType
pattern R_WIDGET_LIST_VIEW = RWidgetType 537
pattern R_WIDGET_TREE_VIEW :: RWidgetType
pattern R_WIDGET_TREE_VIEW = RWidgetType 538
pattern R_WIDGET_MENU_BAR :: RWidgetType
pattern R_WIDGET_MENU_BAR = RWidgetType 539
pattern R_WIDGET_MENU :: RWidgetType
pattern R_WIDGET_MENU = RWidgetType 540
pattern R_WIDGET_MENU_ITEM :: RWidgetType
pattern R_WIDGET_MENU_ITEM = RWidgetType 541
-- | Area showing content rendered by the application.
pattern R_WIDGET_VIEWPORT :: RWidgetType
pattern R_WIDGET_VIEWPORT = RWidgetType 542
-- | Widget painted and measured by application callbacks.
pattern R_WIDGET_CUSTOM :: RWidgetType
pattern R_WIDGET_CUSTOM = RWidgetType 543
-- | Multi-line text editor.
pattern R_WIDGET_TEXT_EDITOR :: RWidgetType
pattern R_WIDGET_TEXT_EDITOR = RWidgetType 544
-- | Title bar of a window with a custom header, holding any widget.
pattern R_WIDGET_HEADER_BAR :: RWidgetType
pattern R_WIDGET_HEADER_BAR = RWidgetType 545
-- | Panels docked side by side or behind tabs, that the user rearranges.
pattern R_WIDGET_DOCK_AREA :: RWidgetType
pattern R_WIDGET_DOCK_AREA = RWidgetType 546
-- | A capsule that unfolds into a panel, at the top of a window.
pattern R_WIDGET_ISLAND :: RWidgetType
pattern R_WIDGET_ISLAND = RWidgetType 547
-- | Explorer of the files of the computer.
pattern R_WIDGET_FILE_BROWSER :: RWidgetType
pattern R_WIDGET_FILE_BROWSER = RWidgetType 548
-- | One child over a blurred view of what is behind it.
pattern R_WIDGET_BACKGROUND_BLUR :: RWidgetType
pattern R_WIDGET_BACKGROUND_BLUR = RWidgetType 549
-- | Chooses a color: hue, saturation, value, opacity, by hand or by numbers.
pattern R_WIDGET_COLOR_PICKER :: RWidgetType
pattern R_WIDGET_COLOR_PICKER = RWidgetType 550
-- | Tracks of clips and keys along a time ruler.
pattern R_WIDGET_TIMELINE :: RWidgetType
pattern R_WIDGET_TIMELINE = RWidgetType 551
-- | Nodes linked by wires, on a canvas that pans and zooms.
pattern R_WIDGET_NODE_GRAPH :: RWidgetType
pattern R_WIDGET_NODE_GRAPH = RWidgetType 552
-- | Grid of tiles (an icon over a name), virtualized. Slate: STileView.
pattern R_WIDGET_TILE_VIEW :: RWidgetType
pattern R_WIDGET_TILE_VIEW = RWidgetType 553
-- | Blocks that snap into each other, in the style of Scratch.
pattern R_WIDGET_BLOCK_EDITOR :: RWidgetType
pattern R_WIDGET_BLOCK_EDITOR = RWidgetType 554
-- | Rows of cells under columns that can be resized and sorted, virtualized.
pattern R_WIDGET_TABLE :: RWidgetType
pattern R_WIDGET_TABLE = RWidgetType 555
-- | A date, chosen in a calendar that drops down.
pattern R_WIDGET_DATE_PICKER :: RWidgetType
pattern R_WIDGET_DATE_PICKER = RWidgetType 556
-- | A time of the day: hours, minutes, optionally seconds.
pattern R_WIDGET_TIME_PICKER :: RWidgetType
pattern R_WIDGET_TIME_PICKER = RWidgetType 557
-- | A short message that rises for a few seconds, with an optional action ("Undo").
pattern R_WIDGET_TOAST :: RWidgetType
pattern R_WIDGET_TOAST = RWidgetType 558
-- | The path to the current place: links separated by chevrons.
pattern R_WIDGET_BREADCRUMB :: RWidgetType
pattern R_WIDGET_BREADCRUMB = RWidgetType 559
-- | A score shown and chosen with stars.
pattern R_WIDGET_RATING :: RWidgetType
pattern R_WIDGET_RATING = RWidgetType 560
-- | Page numbers with previous and next.
pattern R_WIDGET_PAGINATION :: RWidgetType
pattern R_WIDGET_PAGINATION = RWidgetType 561
-- | Curves of X / Y data: legend, line styles, markers, log axes, a second X and Y axis, pan and zoom.
pattern R_WIDGET_PLOT :: RWidgetType
pattern R_WIDGET_PLOT = RWidgetType 562
-- | The pages of a PDF document, scrolled and zoomed (drawn by PDFium, loaded at run time).
pattern R_WIDGET_PDF_VIEW :: RWidgetType
pattern R_WIDGET_PDF_VIEW = RWidgetType 563
-- | The charts of dashboards: pie, donut, gauge, heatmap, sparkline (RChartKind).
pattern R_WIDGET_CHART :: RWidgetType
pattern R_WIDGET_CHART = RWidgetType 564
-- | A map of slippy-map tiles given by the application (or read from files): panned, zoomed, with markers.
pattern R_WIDGET_MAP_VIEW :: RWidgetType
pattern R_WIDGET_MAP_VIEW = RWidgetType 565
-- | Pages shown one at a time and swiped (a page view), with dots and arrows.
pattern R_WIDGET_CAROUSEL :: RWidgetType
pattern R_WIDGET_CAROUSEL = RWidgetType 566
-- | A web page shown by the engine of the system (WKWebView, WebView2) in a view kept over the widget.
pattern R_WIDGET_SYSTEM_WEB_VIEW :: RWidgetType
pattern R_WIDGET_SYSTEM_WEB_VIEW = RWidgetType 567
-- | The differences between two texts or a patch: unified or side by side, folded, virtualized (raven_tools.h).
pattern R_WIDGET_DIFF_VIEW :: RWidgetType
pattern R_WIDGET_DIFF_VIEW = RWidgetType 568
-- | A diagram written in Mermaid: flowchart, sequence, state, class, ER, Gantt, XYChart, timeline, gitGraph, mindmap, pie (raven_tools.h).
pattern R_WIDGET_MERMAID_VIEW :: RWidgetType
pattern R_WIDGET_MERMAID_VIEW = RWidgetType 569
-- | A Table whose rows nest (files and folders): a hierarchy with columns, stored or virtual (raven_controls.h).
pattern R_WIDGET_TREE_TABLE :: RWidgetType
pattern R_WIDGET_TREE_TABLE = RWidgetType 570
-- | Styled text edited: paragraphs, titles, lists, quotes, code; bold, italic, links; Markdown and HTML (raven_text_editor.h).
pattern R_WIDGET_RICH_TEXT_EDITOR :: RWidgetType
pattern R_WIDGET_RICH_TEXT_EDITOR = RWidgetType 571
-- | The picture of a media player, with controls (raven_controls.h, VIDEO AND SOUND).
pattern R_WIDGET_VIDEO_VIEW :: RWidgetType
pattern R_WIDGET_VIDEO_VIEW = RWidgetType 572
-- | A Lottie animation (Bodymovin JSON from After Effects or LottieFiles), played (raven_controls.h).
pattern R_WIDGET_LOTTIE_VIEW :: RWidgetType
pattern R_WIDGET_LOTTIE_VIEW = RWidgetType 573

newtype RHAlign = RHAlign CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_HALIGN_FILL :: RHAlign
pattern R_HALIGN_FILL = RHAlign 576
pattern R_HALIGN_LEFT :: RHAlign
pattern R_HALIGN_LEFT = RHAlign 577
pattern R_HALIGN_CENTER :: RHAlign
pattern R_HALIGN_CENTER = RHAlign 578
pattern R_HALIGN_RIGHT :: RHAlign
pattern R_HALIGN_RIGHT = RHAlign 579

newtype RVAlign = RVAlign CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_VALIGN_FILL :: RVAlign
pattern R_VALIGN_FILL = RVAlign 592
pattern R_VALIGN_TOP :: RVAlign
pattern R_VALIGN_TOP = RVAlign 593
pattern R_VALIGN_CENTER :: RVAlign
pattern R_VALIGN_CENTER = RVAlign 594
pattern R_VALIGN_BOTTOM :: RVAlign
pattern R_VALIGN_BOTTOM = RVAlign 595

newtype RVisibility = RVisibility CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Drawn and laid out.
pattern R_VISIBLE :: RVisibility
pattern R_VISIBLE = RVisibility 608
-- | Not drawn, but still takes its space in the layout.
pattern R_HIDDEN :: RVisibility
pattern R_HIDDEN = RVisibility 609
-- | Not drawn and takes no space.
pattern R_COLLAPSED :: RVisibility
pattern R_COLLAPSED = RVisibility 610

-- | How a widget arrives. A transition animates what the widget and its
-- children draw; the layout is not affected, the widget is in place from the
-- first frame for its neighbours and for the mouse.
newtype RTransition = RTransition CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_TRANSITION_NONE :: RTransition
pattern R_TRANSITION_NONE = RTransition 768
-- | Becomes opaque.
pattern R_TRANSITION_FADE :: RTransition
pattern R_TRANSITION_FADE = RTransition 769
-- | Grows from a smaller size and bounces a little past its own.
pattern R_TRANSITION_POP :: RTransition
pattern R_TRANSITION_POP = RTransition 770
-- | Shrinks from a larger size.
pattern R_TRANSITION_ZOOM :: RTransition
pattern R_TRANSITION_ZOOM = RTransition 771
-- | Flies in from below / above / the right / the left, and settles with a bounce.
pattern R_TRANSITION_FLY_UP :: RTransition
pattern R_TRANSITION_FLY_UP = RTransition 772
pattern R_TRANSITION_FLY_DOWN :: RTransition
pattern R_TRANSITION_FLY_DOWN = RTransition 773
pattern R_TRANSITION_FLY_LEFT :: RTransition
pattern R_TRANSITION_FLY_LEFT = RTransition 774
pattern R_TRANSITION_FLY_RIGHT :: RTransition
pattern R_TRANSITION_FLY_RIGHT = RTransition 775
-- | Falls from above, squashes on landing and wobbles.
pattern R_TRANSITION_DROP :: RTransition
pattern R_TRANSITION_DROP = RTransition 776
-- | Short slide from the right / from the left, without bounce: pages that replace one another.
pattern R_TRANSITION_SLIDE_LEFT :: RTransition
pattern R_TRANSITION_SLIDE_LEFT = RTransition 777
pattern R_TRANSITION_SLIDE_RIGHT :: RTransition
pattern R_TRANSITION_SLIDE_RIGHT = RTransition 778

newtype ROrientation = ROrientation CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_HORIZONTAL :: ROrientation
pattern R_HORIZONTAL = ROrientation 624
pattern R_VERTICAL :: ROrientation
pattern R_VERTICAL = ROrientation 625

-- | The looks of a R_WIDGET_BACKGROUND_BLUR. The first three are drawn by
-- Raven from what the window shows behind the widget; the last one is the
-- blur of the OS, which sees what is behind the window itself.
newtype RBlurStyle = RBlurStyle CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | What is behind, out of focus, and nothing else (a Gaussian blur).
pattern R_BLUR_PLAIN :: RBlurStyle
pattern R_BLUR_PLAIN = RBlurStyle 1088
-- | Frosted: blurred, its colors a little stronger, under a veil of the
-- panel color of the theme, a fine grain and a hairline. The default.
pattern R_BLUR_FROSTED :: RBlurStyle
pattern R_BLUR_FROSTED = RBlurStyle 1089
-- | Glass: a slab that bends what is behind at its rim and catches the
-- light, as the glass materials do (RMaterial); the radius says how
-- frosted it is.
pattern R_BLUR_GLASS :: RBlurStyle
pattern R_BLUR_GLASS = RBlurStyle 1090
-- | Native: the widget opens the window there, and what shows is what the
-- OS puts behind the window (Rwindow_set_backdrop: the blurred desktop,
-- acrylic, mica), under a light veil. It needs a window created with
-- R_WINDOW_TRANSPARENT that the OS could make see-through; anywhere
-- else it is drawn as R_BLUR_FROSTED. The radius is the one of the OS.
pattern R_BLUR_NATIVE :: RBlurStyle
pattern R_BLUR_NATIVE = RBlurStyle 1091

newtype RDirection = RDirection CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | A widget: the direction of its parent (the default).
pattern R_DIRECTION_INHERIT :: RDirection
pattern R_DIRECTION_INHERIT = RDirection 0
pattern R_DIRECTION_LTR :: RDirection
pattern R_DIRECTION_LTR = RDirection 1824
pattern R_DIRECTION_RTL :: RDirection
pattern R_DIRECTION_RTL = RDirection 1825
-- | The windows: the direction of the language.
pattern R_DIRECTION_AUTO :: RDirection
pattern R_DIRECTION_AUTO = RDirection 1826

newtype RTextAlign = RTextAlign CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_TEXT_ALIGN_LEFT :: RTextAlign
pattern R_TEXT_ALIGN_LEFT = RTextAlign 640
pattern R_TEXT_ALIGN_CENTER :: RTextAlign
pattern R_TEXT_ALIGN_CENTER = RTextAlign 641
pattern R_TEXT_ALIGN_RIGHT :: RTextAlign
pattern R_TEXT_ALIGN_RIGHT = RTextAlign 642

newtype RToastKind = RToastKind CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | A neutral message (the accent of the theme).
pattern R_TOAST_INFO :: RToastKind
pattern R_TOAST_INFO = RToastKind 1248
pattern R_TOAST_SUCCESS :: RToastKind
pattern R_TOAST_SUCCESS = RToastKind 1249
pattern R_TOAST_WARNING :: RToastKind
pattern R_TOAST_WARNING = RToastKind 1250
pattern R_TOAST_ERROR :: RToastKind
pattern R_TOAST_ERROR = RToastKind 1251

-- | What a Toast does with a message that comes while another one is shown.
newtype RToastQueue = RToastQueue CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The new message takes the place of the one shown (the default).
pattern R_TOAST_REPLACE :: RToastQueue
pattern R_TOAST_REPLACE = RToastQueue 1280
-- | The messages are shown one after the other, each for its own time.
pattern R_TOAST_SEQUENCE :: RToastQueue
pattern R_TOAST_SEQUENCE = RToastQueue 1281
-- | Up to Rtoast_set_max_visible messages are shown at once, one above the other; the others wait.
pattern R_TOAST_STACK :: RToastQueue
pattern R_TOAST_STACK = RToastQueue 1282

newtype RButtonStyle = RButtonStyle CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Filled with R_COLOR_CONTROL.
pattern R_BUTTON_DEFAULT :: RButtonStyle
pattern R_BUTTON_DEFAULT = RButtonStyle 656
-- | Filled with R_COLOR_ACCENT.
pattern R_BUTTON_PRIMARY :: RButtonStyle
pattern R_BUTTON_PRIMARY = RButtonStyle 657
-- | No background until hovered (toolbars).
pattern R_BUTTON_FLAT :: RButtonStyle
pattern R_BUTTON_FLAT = RButtonStyle 658

newtype RCheckboxStyle = RCheckboxStyle CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_CHECKBOX_CHECK :: RCheckboxStyle
pattern R_CHECKBOX_CHECK = RCheckboxStyle 672
-- | Round mark. Checking one unchecks the other radio boxes of the same parent.
pattern R_CHECKBOX_RADIO :: RCheckboxStyle
pattern R_CHECKBOX_RADIO = RCheckboxStyle 673
-- | On / off switch.
pattern R_CHECKBOX_SWITCH :: RCheckboxStyle
pattern R_CHECKBOX_SWITCH = RCheckboxStyle 674

newtype RStretch = RStretch CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Stretches the image to the widget, ignoring its aspect ratio.
pattern R_STRETCH_FILL :: RStretch
pattern R_STRETCH_FILL = RStretch 688
-- | Largest size that fits entirely, keeping the aspect ratio.
pattern R_STRETCH_FIT :: RStretch
pattern R_STRETCH_FIT = RStretch 689
-- | Smallest size that covers the widget, keeping the aspect ratio (cropped).
pattern R_STRETCH_COVER :: RStretch
pattern R_STRETCH_COVER = RStretch 690
-- | Original size, centered.
pattern R_STRETCH_NONE :: RStretch
pattern R_STRETCH_NONE = RStretch 691

-- | The axes of a Plot.
newtype RPlotAxis = RPlotAxis CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The horizontal axis under the data.
pattern R_PLOT_X :: RPlotAxis
pattern R_PLOT_X = RPlotAxis 1312
-- | The vertical axis on the left.
pattern R_PLOT_Y :: RPlotAxis
pattern R_PLOT_Y = RPlotAxis 1313
-- | A second horizontal axis, over the data: shown when a series or a drag line uses it.
pattern R_PLOT_X2 :: RPlotAxis
pattern R_PLOT_X2 = RPlotAxis 1314
-- | A second vertical axis, on the right: shown when a series or a drag line uses it.
pattern R_PLOT_Y2 :: RPlotAxis
pattern R_PLOT_Y2 = RPlotAxis 1315

-- | How a PdfView sizes its pages.
newtype RPdfFit = RPdfFit CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The widest page fills the width of the view (default).
pattern R_PDF_FIT_WIDTH :: RPdfFit
pattern R_PDF_FIT_WIDTH = RPdfFit 1472
-- | The largest page fits whole in the view.
pattern R_PDF_FIT_PAGE :: RPdfFit
pattern R_PDF_FIT_PAGE = RPdfFit 1473
-- | The zoom of Rpdf_view_set_zoom; zooming with the wheel or the keys switches to it.
pattern R_PDF_FIT_NONE :: RPdfFit
pattern R_PDF_FIT_NONE = RPdfFit 1474

-- | What a PdfView holds.
newtype RPdfStatus = RPdfStatus CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | No document.
pattern R_PDF_EMPTY :: RPdfStatus
pattern R_PDF_EMPTY = RPdfStatus 1488
-- | A document is shown.
pattern R_PDF_LOADED :: RPdfStatus
pattern R_PDF_LOADED = RPdfStatus 1489
-- | The document needs a password, or the one given is wrong: load it again with one.
pattern R_PDF_NEEDS_PASSWORD :: RPdfStatus
pattern R_PDF_NEEDS_PASSWORD = RPdfStatus 1490
-- | The file could not be read, or is not a PDF document.
pattern R_PDF_ERROR :: RPdfStatus
pattern R_PDF_ERROR = RPdfStatus 1491
-- | The PDFium library was not found (see Rpdf_is_available).
pattern R_PDF_UNAVAILABLE :: RPdfStatus
pattern R_PDF_UNAVAILABLE = RPdfStatus 1492

-- | The fonts of a PDF document (Rpdf_document_set_font): those of Raven, then the ones added (2, 3...).
newtype RPdfFont = RPdfFont CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Roboto, the font of the interface of Raven.
pattern R_PDF_FONT_SANS :: RPdfFont
pattern R_PDF_FONT_SANS = RPdfFont 0
-- | Roboto Mono.
pattern R_PDF_FONT_MONO :: RPdfFont
pattern R_PDF_FONT_MONO = RPdfFont 1

-- | How a shape of a PDF document is painted: a bitmask.
newtype RPdfPaint = RPdfPaint CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Filled with the fill color.
pattern R_PDF_FILL :: RPdfPaint
pattern R_PDF_FILL = RPdfPaint 1
-- | Outlined with the stroke color and the line width.
pattern R_PDF_STROKE :: RPdfPaint
pattern R_PDF_STROKE = RPdfPaint 2

-- | A bitmask of styles of the text of a PDF document.
newtype RPdfTextStyle = RPdfTextStyle CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_PDF_TEXT_BOLD :: RPdfTextStyle
pattern R_PDF_TEXT_BOLD = RPdfTextStyle 1
pattern R_PDF_TEXT_ITALIC :: RPdfTextStyle
pattern R_PDF_TEXT_ITALIC = RPdfTextStyle 2
pattern R_PDF_TEXT_UNDERLINE :: RPdfTextStyle
pattern R_PDF_TEXT_UNDERLINE = RPdfTextStyle 4

newtype RPdfPrintFlags = RPdfPrintFlags CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | No dialog: printed at once on the printer named, else the default one.
pattern R_PDF_PRINT_NO_DIALOG :: RPdfPrintFlags
pattern R_PDF_PRINT_NO_DIALOG = RPdfPrintFlags 1

-- | Where a tile of a MapView stands (Rmap_view_get_tile_state).
newtype RMapTileState = RMapTileState CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Not in the view's cache: never asked for, no longer wanted, or evicted.
pattern R_MAP_TILE_NONE :: RMapTileState
pattern R_MAP_TILE_NONE = RMapTileState 1536
-- | Asked for (the tile callback was called, or the file is being read): waiting for its pixels.
pattern R_MAP_TILE_PENDING :: RMapTileState
pattern R_MAP_TILE_PENDING = RMapTileState 1537
-- | Its pixels are in the cache.
pattern R_MAP_TILE_LOADED :: RMapTileState
pattern R_MAP_TILE_LOADED = RMapTileState 1538
-- | The application said it has none (Rmap_view_set_tile_failed), or its file could not be read.
pattern R_MAP_TILE_FAILED :: RMapTileState
pattern R_MAP_TILE_FAILED = RMapTileState 1539

-- | How an axis of a Plot spreads its values.
newtype RPlotScale = RPlotScale CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_PLOT_SCALE_LINEAR :: RPlotScale
pattern R_PLOT_SCALE_LINEAR = RPlotScale 1328
-- | Powers of ten at even distances; only values above zero are shown.
pattern R_PLOT_SCALE_LOG :: RPlotScale
pattern R_PLOT_SCALE_LOG = RPlotScale 1329
-- | Symmetric logarithm: linear between -t and t (Rplot_set_axis_linear_threshold,
-- 1 by default), logarithmic beyond on both sides: shows zero and the
-- negative values a logarithm cannot.
pattern R_PLOT_SCALE_SYMLOG :: RPlotScale
pattern R_PLOT_SCALE_SYMLOG = RPlotScale 1330

-- | How the line of a series of a Plot is drawn.
newtype RPlotLine = RPlotLine CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_PLOT_LINE_SOLID :: RPlotLine
pattern R_PLOT_LINE_SOLID = RPlotLine 1344
pattern R_PLOT_LINE_DASHED :: RPlotLine
pattern R_PLOT_LINE_DASHED = RPlotLine 1345
pattern R_PLOT_LINE_DOTTED :: RPlotLine
pattern R_PLOT_LINE_DOTTED = RPlotLine 1346
pattern R_PLOT_LINE_DASH_DOT :: RPlotLine
pattern R_PLOT_LINE_DASH_DOT = RPlotLine 1347
-- | No line: only the markers (a scatter plot).
pattern R_PLOT_LINE_NONE :: RPlotLine
pattern R_PLOT_LINE_NONE = RPlotLine 1348

-- | The mark drawn on each point of a series of a Plot.
newtype RPlotMarker = RPlotMarker CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_PLOT_MARKER_NONE :: RPlotMarker
pattern R_PLOT_MARKER_NONE = RPlotMarker 1360
pattern R_PLOT_MARKER_CIRCLE :: RPlotMarker
pattern R_PLOT_MARKER_CIRCLE = RPlotMarker 1361
pattern R_PLOT_MARKER_SQUARE :: RPlotMarker
pattern R_PLOT_MARKER_SQUARE = RPlotMarker 1362
pattern R_PLOT_MARKER_DIAMOND :: RPlotMarker
pattern R_PLOT_MARKER_DIAMOND = RPlotMarker 1363
pattern R_PLOT_MARKER_TRIANGLE_UP :: RPlotMarker
pattern R_PLOT_MARKER_TRIANGLE_UP = RPlotMarker 1364
pattern R_PLOT_MARKER_TRIANGLE_DOWN :: RPlotMarker
pattern R_PLOT_MARKER_TRIANGLE_DOWN = RPlotMarker 1365
pattern R_PLOT_MARKER_CROSS :: RPlotMarker
pattern R_PLOT_MARKER_CROSS = RPlotMarker 1366
pattern R_PLOT_MARKER_PLUS :: RPlotMarker
pattern R_PLOT_MARKER_PLUS = RPlotMarker 1367
pattern R_PLOT_MARKER_ASTERISK :: RPlotMarker
pattern R_PLOT_MARKER_ASTERISK = RPlotMarker 1368

-- | Where the legend of a Plot is.
newtype RPlotLegend = RPlotLegend CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_PLOT_LEGEND_HIDDEN :: RPlotLegend
pattern R_PLOT_LEGEND_HIDDEN = RPlotLegend 1376
pattern R_PLOT_LEGEND_TOP_LEFT :: RPlotLegend
pattern R_PLOT_LEGEND_TOP_LEFT = RPlotLegend 1377
pattern R_PLOT_LEGEND_TOP :: RPlotLegend
pattern R_PLOT_LEGEND_TOP = RPlotLegend 1378
pattern R_PLOT_LEGEND_TOP_RIGHT :: RPlotLegend
pattern R_PLOT_LEGEND_TOP_RIGHT = RPlotLegend 1379
pattern R_PLOT_LEGEND_RIGHT :: RPlotLegend
pattern R_PLOT_LEGEND_RIGHT = RPlotLegend 1380
pattern R_PLOT_LEGEND_BOTTOM_RIGHT :: RPlotLegend
pattern R_PLOT_LEGEND_BOTTOM_RIGHT = RPlotLegend 1381
pattern R_PLOT_LEGEND_BOTTOM :: RPlotLegend
pattern R_PLOT_LEGEND_BOTTOM = RPlotLegend 1382
pattern R_PLOT_LEGEND_BOTTOM_LEFT :: RPlotLegend
pattern R_PLOT_LEGEND_BOTTOM_LEFT = RPlotLegend 1383
pattern R_PLOT_LEGEND_LEFT :: RPlotLegend
pattern R_PLOT_LEGEND_LEFT = RPlotLegend 1384
-- | To the right of the data, outside it.
pattern R_PLOT_LEGEND_OUTSIDE :: RPlotLegend
pattern R_PLOT_LEGEND_OUTSIDE = RPlotLegend 1385

-- | What a Chart draws.
newtype RChartKind = RChartKind CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Slices of a whole, as parts of a disc (the default).
pattern R_CHART_PIE :: RChartKind
pattern R_CHART_PIE = RChartKind 1424
-- | Slices of a whole, as parts of a ring; its middle shows the total, or the slice under the pointer.
pattern R_CHART_DONUT :: RChartKind
pattern R_CHART_DONUT = RChartKind 1425
-- | One value within a range, on an arc; bands color parts of the range.
pattern R_CHART_GAUGE :: RChartKind
pattern R_CHART_GAUGE = RChartKind 1426
-- | A grid of values, each cell colored from the low color to the high one.
pattern R_CHART_HEATMAP :: RChartKind
pattern R_CHART_HEATMAP = RChartKind 1427
-- | A small line of values without axes, to sit in a tile or a cell of a table.
pattern R_CHART_SPARKLINE :: RChartKind
pattern R_CHART_SPARKLINE = RChartKind 1428

-- | What happens in a SystemWebView (Rsystem_web_view_set_event_callback).
newtype RSystemWebViewEvent = RSystemWebViewEvent CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The view shows another address (Rsystem_web_view_get_url).
pattern R_SYSTEM_WEB_VIEW_NAVIGATED :: RSystemWebViewEvent
pattern R_SYSTEM_WEB_VIEW_NAVIGATED = RSystemWebViewEvent 2960
-- | The title of the page changed (Rsystem_web_view_get_title).
pattern R_SYSTEM_WEB_VIEW_TITLE :: RSystemWebViewEvent
pattern R_SYSTEM_WEB_VIEW_TITLE = RSystemWebViewEvent 2961
-- | A page starts loading.
pattern R_SYSTEM_WEB_VIEW_LOADING :: RSystemWebViewEvent
pattern R_SYSTEM_WEB_VIEW_LOADING = RSystemWebViewEvent 2962
-- | The page and what it refers to are loaded.
pattern R_SYSTEM_WEB_VIEW_LOADED :: RSystemWebViewEvent
pattern R_SYSTEM_WEB_VIEW_LOADED = RSystemWebViewEvent 2963
-- | The page could not be loaded, or the engine showing it stopped (Rsystem_web_view_get_error).
pattern R_SYSTEM_WEB_VIEW_FAILED :: RSystemWebViewEvent
pattern R_SYSTEM_WEB_VIEW_FAILED = RSystemWebViewEvent 2964

-- | Where a media player is (Rmedia_player_get_state).
newtype RMediaState = RMediaState CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Nothing is loaded.
pattern R_MEDIA_EMPTY :: RMediaState
pattern R_MEDIA_EMPTY = RMediaState 3280
-- | A file or an address is being opened: its duration and its size are not known yet.
pattern R_MEDIA_LOADING :: RMediaState
pattern R_MEDIA_LOADING = RMediaState 3281
-- | Loaded and still: paused, stopped, or loaded without being played.
pattern R_MEDIA_PAUSED :: RMediaState
pattern R_MEDIA_PAUSED = RMediaState 3282
pattern R_MEDIA_PLAYING :: RMediaState
pattern R_MEDIA_PLAYING = RMediaState 3283
-- | It played to its end (without Loop); Rmedia_player_play starts it again.
pattern R_MEDIA_ENDED :: RMediaState
pattern R_MEDIA_ENDED = RMediaState 3284
-- | It cannot be played (Rmedia_player_get_error).
pattern R_MEDIA_ERROR :: RMediaState
pattern R_MEDIA_ERROR = RMediaState 3285

-- | What a media player tells (Rmedia_player_set_event_callback).
newtype RMediaEvent = RMediaEvent CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The state changed (Rmedia_player_get_state).
pattern R_MEDIA_EVENT_STATE :: RMediaEvent
pattern R_MEDIA_EVENT_STATE = RMediaEvent 3288
-- | It is opened: its duration, the size of its picture and its tracks are known.
pattern R_MEDIA_EVENT_LOADED :: RMediaEvent
pattern R_MEDIA_EVENT_LOADED = RMediaEvent 3289
-- | The position moved: about four times a second while it plays, and after a seek.
pattern R_MEDIA_EVENT_TIME :: RMediaEvent
pattern R_MEDIA_EVENT_TIME = RMediaEvent 3290
-- | It played to its end. With Loop it starts again instead, and this is not sent.
pattern R_MEDIA_EVENT_ENDED :: RMediaEvent
pattern R_MEDIA_EVENT_ENDED = RMediaEvent 3291
-- | It cannot be played: a missing file, a format the system does not read... (Rmedia_player_get_error).
pattern R_MEDIA_EVENT_ERROR :: RMediaEvent
pattern R_MEDIA_EVENT_ERROR = RMediaEvent 3292

-- | What happened to the playback of a LottieView (RLottieCallback).
newtype RLottieEvent = RLottieEvent CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | It played to the end of its segment (to its start, played backwards) and stopped there.
pattern R_LOTTIE_COMPLETE :: RLottieEvent
pattern R_LOTTIE_COMPLETE = RLottieEvent 3712
-- | It reached the end of its segment and starts it again (Loop).
pattern R_LOTTIE_LOOP :: RLottieEvent
pattern R_LOTTIE_LOOP = RLottieEvent 3713

-- | How the rows of a Table are selected (Rtable_set_selection_mode).
newtype RTableSelectionMode = RTableSelectionMode CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | One row at a time (the default).
pattern R_TABLE_SELECTION_SINGLE :: RTableSelectionMode
pattern R_TABLE_SELECTION_SINGLE = RTableSelectionMode 3008
-- | Any number of rows: Ctrl/Cmd+click, Shift+click, Shift+arrows, Space, Ctrl/Cmd+A.
pattern R_TABLE_SELECTION_MULTIPLE :: RTableSelectionMode
pattern R_TABLE_SELECTION_MULTIPLE = RTableSelectionMode 3009
-- | The user selects nothing (the rows are only shown; cells may still be edited and checked).
pattern R_TABLE_SELECTION_NONE :: RTableSelectionMode
pattern R_TABLE_SELECTION_NONE = RTableSelectionMode 3010

-- | What the cells of a column show (Rtable_set_column_kind).
newtype RTableColumnKind = RTableColumnKind CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Their text (the default).
pattern R_TABLE_COLUMN_TEXT :: RTableColumnKind
pattern R_TABLE_COLUMN_TEXT = RTableColumnKind 3024
-- | A check box, checked when the text is "1", "true" or "yes". The user
-- toggles it with a click or Space unless the column is made not
-- editable; the cell edited callback is then called with "1" or "0".
pattern R_TABLE_COLUMN_CHECK :: RTableColumnKind
pattern R_TABLE_COLUMN_CHECK = RTableColumnKind 3025
-- | A progress bar, from a number 0..1 or a percentage ("45%"); an empty cell shows nothing.
pattern R_TABLE_COLUMN_PROGRESS :: RTableColumnKind
pattern R_TABLE_COLUMN_PROGRESS = RTableColumnKind 3026

-- | What a DatePicker chooses (SelectionMode="Single|Range" in XML).
newtype RDateSelectionMode = RDateSelectionMode CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | One date (the default): Rdate_picker_get_date.
pattern R_DATE_SELECTION_SINGLE :: RDateSelectionMode
pattern R_DATE_SELECTION_SINGLE = RDateSelectionMode 3328
-- | A first and a last day: Rdate_picker_get_selection.
pattern R_DATE_SELECTION_RANGE :: RDateSelectionMode
pattern R_DATE_SELECTION_RANGE = RDateSelectionMode 3329

-- | Shorthands of Rtext_editor_set_language for two languages.
newtype RSyntax = RSyntax CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_SYNTAX_NONE :: RSyntax
pattern R_SYNTAX_NONE = RSyntax 832
pattern R_SYNTAX_XML :: RSyntax
pattern R_SYNTAX_XML = RSyntax 833
pattern R_SYNTAX_C :: RSyntax
pattern R_SYNTAX_C = RSyntax 834

newtype RLanguageFlags = RLanguageFlags CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Tags and attributes instead of code: XML, HTML. The words and the comments of the description are not used.
pattern R_LANGUAGE_MARKUP :: RLanguageFlags
pattern R_LANGUAGE_MARKUP = RLanguageFlags 1
-- | Selectors, properties and values: CSS.
pattern R_LANGUAGE_STYLE_SHEET :: RLanguageFlags
pattern R_LANGUAGE_STYLE_SHEET = RLanguageFlags 2
-- | A block comment may hold another one (Rust).
pattern R_LANGUAGE_NESTED_COMMENTS :: RLanguageFlags
pattern R_LANGUAGE_NESTED_COMMENTS = RLanguageFlags 4
-- | Between single quotes there is one character; any other single quote is not a text (C, Java, Rust).
pattern R_LANGUAGE_CHAR_LITERALS :: RLanguageFlags
pattern R_LANGUAGE_CHAR_LITERALS = RLanguageFlags 8
-- | A line that ends with ':' indents the next one (Python).
pattern R_LANGUAGE_INDENT_ON_COLON :: RLanguageFlags
pattern R_LANGUAGE_INDENT_ON_COLON = RLanguageFlags 16
-- | The words of the language are recognized whatever their case.
pattern R_LANGUAGE_IGNORE_CASE :: RLanguageFlags
pattern R_LANGUAGE_IGNORE_CASE = RLanguageFlags 32
-- | Markup that holds JavaScript in script elements and CSS in style elements (HTML).
pattern R_LANGUAGE_EMBEDS :: RLanguageFlags
pattern R_LANGUAGE_EMBEDS = RLanguageFlags 64
-- | Formatted text written in Markdown: titles, strong and emphasized
-- text, code, links, lists. The editor shows the text as it is written,
-- marks included, with strong text in bold, emphasized text in italic
-- and titles in bold: what will be formatted is seen while typing.
pattern R_LANGUAGE_FORMATTED_TEXT :: RLanguageFlags
pattern R_LANGUAGE_FORMATTED_TEXT = RLanguageFlags 128

-- | What a part of the text is, for the language of the editor (Rtext_editor_get_token).
newtype RToken = RToken CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_TOKEN_TEXT :: RToken
pattern R_TOKEN_TEXT = RToken 928
pattern R_TOKEN_COMMENT :: RToken
pattern R_TOKEN_COMMENT = RToken 929
pattern R_TOKEN_STRING :: RToken
pattern R_TOKEN_STRING = RToken 930
pattern R_TOKEN_NUMBER :: RToken
pattern R_TOKEN_NUMBER = RToken 931
pattern R_TOKEN_KEYWORD :: RToken
pattern R_TOKEN_KEYWORD = RToken 932
-- | A type, or a name that is always there.
pattern R_TOKEN_TYPE :: RToken
pattern R_TOKEN_TYPE = RToken 933
-- | A name followed by an opening parenthesis.
pattern R_TOKEN_FUNCTION :: RToken
pattern R_TOKEN_FUNCTION = RToken 934
-- | The name of an element, in markup and in the selectors of a style sheet.
pattern R_TOKEN_TAG :: RToken
pattern R_TOKEN_TAG = RToken 935
-- | The name of an attribute (markup), of a class or of a property (style sheets), of a key (JSON).
pattern R_TOKEN_ATTRIBUTE :: RToken
pattern R_TOKEN_ATTRIBUTE = RToken 936
pattern R_TOKEN_PUNCTUATION :: RToken
pattern R_TOKEN_PUNCTUATION = RToken 937
-- | A line for the preprocessor, an annotation, a declaration of a document.
pattern R_TOKEN_DIRECTIVE :: RToken
pattern R_TOKEN_DIRECTIVE = RToken 938
-- | Formatted text (the Markdown language): a title, strong text, emphasized text, a link.
pattern R_TOKEN_HEADING :: RToken
pattern R_TOKEN_HEADING = RToken 939
pattern R_TOKEN_STRONG :: RToken
pattern R_TOKEN_STRONG = RToken 940
pattern R_TOKEN_EMPHASIS :: RToken
pattern R_TOKEN_EMPHASIS = RToken 941
pattern R_TOKEN_LINK :: RToken
pattern R_TOKEN_LINK = RToken 942

-- | Options of a search (Rtext_editor_set_search), a bitmask.
newtype RSearchFlags = RSearchFlags CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Upper and lower case differ. Without it the case is ignored, for the
-- letters of ASCII, Latin-1, the Latin letters of Unicode, Greek,
-- Cyrillic and Armenian.
pattern R_SEARCH_MATCH_CASE :: RSearchFlags
pattern R_SEARCH_MATCH_CASE = RSearchFlags 1
-- | A match is a whole word: "for" does not find the start of "format".
pattern R_SEARCH_WHOLE_WORD :: RSearchFlags
pattern R_SEARCH_WHOLE_WORD = RSearchFlags 2
-- | The query is a regular expression: . [a-z] [^a-z] \d \w \s \b ^ $
-- (...) (?:...) a|b * + ? {n,m}, and lazy with a ? after. No back
-- reference inside the expression and no look-around: in exchange, the
-- time of a search only grows with the text, whatever the expression.
-- A match is never empty. In the replacement, $1 to $9 are the groups,
-- $0 the whole match, $$ a dollar, \n a line break, \t a tab.
pattern R_SEARCH_REGEX :: RSearchFlags
pattern R_SEARCH_REGEX = RSearchFlags 4

-- | What a marker says about the text it underlines.
newtype RMarkerKind = RMarkerKind CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_MARKER_ERROR :: RMarkerKind
pattern R_MARKER_ERROR = RMarkerKind 848
pattern R_MARKER_WARNING :: RMarkerKind
pattern R_MARKER_WARNING = RMarkerKind 849
pattern R_MARKER_INFO :: RMarkerKind
pattern R_MARKER_INFO = RMarkerKind 850

-- | Looks of text: a bitmask.
newtype RRichTextStyle = RRichTextStyle CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_RICH_TEXT_BOLD :: RRichTextStyle
pattern R_RICH_TEXT_BOLD = RRichTextStyle 1
pattern R_RICH_TEXT_ITALIC :: RRichTextStyle
pattern R_RICH_TEXT_ITALIC = RRichTextStyle 2
pattern R_RICH_TEXT_UNDERLINE :: RRichTextStyle
pattern R_RICH_TEXT_UNDERLINE = RRichTextStyle 4
pattern R_RICH_TEXT_STRIKETHROUGH :: RRichTextStyle
pattern R_RICH_TEXT_STRIKETHROUGH = RRichTextStyle 8
-- | Inline code: a monospace font on a tile.
pattern R_RICH_TEXT_CODE :: RRichTextStyle
pattern R_RICH_TEXT_CODE = RRichTextStyle 16
-- | Only in what Rrich_text_editor_get_style returns: the text is a link (Rrich_text_editor_set_link sets it).
pattern R_RICH_TEXT_LINK :: RRichTextStyle
pattern R_RICH_TEXT_LINK = RRichTextStyle 32

-- | Kinds of paragraphs.
newtype RRichTextBlock = RRichTextBlock CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_RICH_TEXT_PARAGRAPH :: RRichTextBlock
pattern R_RICH_TEXT_PARAGRAPH = RRichTextBlock 3264
pattern R_RICH_TEXT_HEADING_1 :: RRichTextBlock
pattern R_RICH_TEXT_HEADING_1 = RRichTextBlock 3265
pattern R_RICH_TEXT_HEADING_2 :: RRichTextBlock
pattern R_RICH_TEXT_HEADING_2 = RRichTextBlock 3266
pattern R_RICH_TEXT_HEADING_3 :: RRichTextBlock
pattern R_RICH_TEXT_HEADING_3 = RRichTextBlock 3267
-- | An item of a bulleted list.
pattern R_RICH_TEXT_BULLET_LIST :: RRichTextBlock
pattern R_RICH_TEXT_BULLET_LIST = RRichTextBlock 3268
-- | An item of a numbered list: numbered 1, 2, 3... in its list and its level.
pattern R_RICH_TEXT_NUMBERED_LIST :: RRichTextBlock
pattern R_RICH_TEXT_NUMBERED_LIST = RRichTextBlock 3269
pattern R_RICH_TEXT_QUOTE :: RRichTextBlock
pattern R_RICH_TEXT_QUOTE = RRichTextBlock 3270
-- | A line of a block of code: monospace, kept as typed, no looks.
pattern R_RICH_TEXT_CODE_BLOCK :: RRichTextBlock
pattern R_RICH_TEXT_CODE_BLOCK = RRichTextBlock 3271

-- | Buttons of a header bar.
newtype RHeaderButtons = RHeaderButtons CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_HEADER_NO_BUTTONS :: RHeaderButtons
pattern R_HEADER_NO_BUTTONS = RHeaderButtons 0
pattern R_HEADER_CLOSE :: RHeaderButtons
pattern R_HEADER_CLOSE = RHeaderButtons 1
pattern R_HEADER_MINIMIZE :: RHeaderButtons
pattern R_HEADER_MINIMIZE = RHeaderButtons 2
pattern R_HEADER_MAXIMIZE :: RHeaderButtons
pattern R_HEADER_MAXIMIZE = RHeaderButtons 4
pattern R_HEADER_ALL_BUTTONS :: RHeaderButtons
pattern R_HEADER_ALL_BUTTONS = RHeaderButtons 7

-- | A progress bar on the icon of the application (Rwindow_set_taskbar_progress).
newtype RTaskbarProgress = RTaskbarProgress CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_TASKBAR_PROGRESS_NONE :: RTaskbarProgress
pattern R_TASKBAR_PROGRESS_NONE = RTaskbarProgress 1952
pattern R_TASKBAR_PROGRESS_NORMAL :: RTaskbarProgress
pattern R_TASKBAR_PROGRESS_NORMAL = RTaskbarProgress 1953
-- | Shown as paused (yellow on Windows).
pattern R_TASKBAR_PROGRESS_PAUSED :: RTaskbarProgress
pattern R_TASKBAR_PROGRESS_PAUSED = RTaskbarProgress 1954
-- | Shown as failed (red on Windows).
pattern R_TASKBAR_PROGRESS_ERROR :: RTaskbarProgress
pattern R_TASKBAR_PROGRESS_ERROR = RTaskbarProgress 1955
-- | Something goes on, without knowing how far it is.
pattern R_TASKBAR_PROGRESS_INDETERMINATE :: RTaskbarProgress
pattern R_TASKBAR_PROGRESS_INDETERMINATE = RTaskbarProgress 1956

-- | Where a panel goes in a dock area, relative to another panel or to the whole area.
newtype RDockSide = RDockSide CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_DOCK_LEFT :: RDockSide
pattern R_DOCK_LEFT = RDockSide 864
pattern R_DOCK_RIGHT :: RDockSide
pattern R_DOCK_RIGHT = RDockSide 865
pattern R_DOCK_TOP :: RDockSide
pattern R_DOCK_TOP = RDockSide 866
pattern R_DOCK_BOTTOM :: RDockSide
pattern R_DOCK_BOTTOM = RDockSide 867
-- | Behind the same tabs as the other panel.
pattern R_DOCK_TAB :: RDockSide
pattern R_DOCK_TAB = RDockSide 868

newtype RDockFloatMode = RDockFloatMode CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_DOCK_FLOAT_WINDOW :: RDockFloatMode
pattern R_DOCK_FLOAT_WINDOW = RDockFloatMode 0
pattern R_DOCK_FLOAT_IN_WINDOW :: RDockFloatMode
pattern R_DOCK_FLOAT_IN_WINDOW = RDockFloatMode 1

newtype RVisualPreset = RVisualPreset CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The look of the theme of the window: its platform, dark or light.
pattern R_PRESET_AUTO :: RVisualPreset
pattern R_PRESET_AUTO = RVisualPreset 1296
-- | Cards with soft shadows, few lines (follows dark or light).
pattern R_PRESET_MODERN :: RVisualPreset
pattern R_PRESET_MODERN = RVisualPreset 1297
-- | Headers in gradients, a grid of lines, thick links that glow; pins of the type "exec" are arrows.
pattern R_PRESET_BLUEPRINT :: RVisualPreset
pattern R_PRESET_BLUEPRINT = RVisualPreset 1298
-- | Compact nodes, flat headers in muted colors, thin links.
pattern R_PRESET_BLENDER :: RVisualPreset
pattern R_PRESET_BLENDER = RVisualPreset 1299
-- | Almost black, outlines and links of light.
pattern R_PRESET_NEON :: RVisualPreset
pattern R_PRESET_NEON = RVisualPreset 1300

-- | What an item of a timeline is.
newtype RTimelineItem = RTimelineItem CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_TIMELINE_NONE :: RTimelineItem
pattern R_TIMELINE_NONE = RTimelineItem 1120
pattern R_TIMELINE_CLIP :: RTimelineItem
pattern R_TIMELINE_CLIP = RTimelineItem 1121
pattern R_TIMELINE_KEY :: RTimelineItem
pattern R_TIMELINE_KEY = RTimelineItem 1122
pattern R_TIMELINE_MARKER :: RTimelineItem
pattern R_TIMELINE_MARKER = RTimelineItem 1123

newtype RBlockShape = RBlockShape CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | A step: snaps under another one, others snap under it.
pattern R_BLOCK_STATEMENT :: RBlockShape
pattern R_BLOCK_STATEMENT = RBlockShape 1792
-- | Starts a script ("when the game starts"): nothing goes above it.
pattern R_BLOCK_HAT :: RBlockShape
pattern R_BLOCK_HAT = RBlockShape 1793
-- | Ends a script ("stop"): nothing goes under it.
pattern R_BLOCK_CAP :: RBlockShape
pattern R_BLOCK_CAP = RBlockShape 1794
-- | Wraps stacks in its mouths ("repeat", "if ... else").
pattern R_BLOCK_C :: RBlockShape
pattern R_BLOCK_C = RBlockShape 1795
-- | A rounded value that goes into a slot.
pattern R_BLOCK_REPORTER :: RBlockShape
pattern R_BLOCK_REPORTER = RBlockShape 1796
-- | A hexagonal condition that goes into a %b slot (or a %r one).
pattern R_BLOCK_BOOLEAN :: RBlockShape
pattern R_BLOCK_BOOLEAN = RBlockShape 1797

newtype RBlockPlace = RBlockPlace CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_BLOCK_NEXT :: RBlockPlace
pattern R_BLOCK_NEXT = RBlockPlace 1808
pattern R_BLOCK_BODY :: RBlockPlace
pattern R_BLOCK_BODY = RBlockPlace 1809
pattern R_BLOCK_INPUT :: RBlockPlace
pattern R_BLOCK_INPUT = RBlockPlace 1810

newtype RDiffViewMode = RDiffViewMode CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | One column: the removed lines, then the added lines, between the lines kept.
pattern R_DIFF_VIEW_UNIFIED :: RDiffViewMode
pattern R_DIFF_VIEW_UNIFIED = RDiffViewMode 3152
-- | Two columns: the left text and the right text side by side, aligned.
pattern R_DIFF_VIEW_SPLIT :: RDiffViewMode
pattern R_DIFF_VIEW_SPLIT = RDiffViewMode 3153

newtype RDiffSide = RDiffSide CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The text before (the old one, "a/", the lines removed).
pattern R_DIFF_LEFT :: RDiffSide
pattern R_DIFF_LEFT = RDiffSide 3156
-- | The text after (the new one, "b/", the lines added).
pattern R_DIFF_RIGHT :: RDiffSide
pattern R_DIFF_RIGHT = RDiffSide 3157

newtype RDiffRowKind = RDiffRowKind CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | A line that is on both sides.
pattern R_DIFF_ROW_SAME :: RDiffRowKind
pattern R_DIFF_ROW_SAME = RDiffRowKind 3160
-- | A line of the left text only.
pattern R_DIFF_ROW_REMOVED :: RDiffRowKind
pattern R_DIFF_ROW_REMOVED = RDiffRowKind 3161
-- | A line of the right text only.
pattern R_DIFF_ROW_ADDED :: RDiffRowKind
pattern R_DIFF_ROW_ADDED = RDiffRowKind 3162
-- | Split mode: a removed line facing the added line that replaces it.
pattern R_DIFF_ROW_CHANGED :: RDiffRowKind
pattern R_DIFF_ROW_CHANGED = RDiffRowKind 3163
-- | Unchanged lines folded away ("12 unchanged lines"); Rdiff_view_expand shows them.
pattern R_DIFF_ROW_FOLD :: RDiffRowKind
pattern R_DIFF_ROW_FOLD = RDiffRowKind 3164
-- | A patch: the header of a hunk ("@@ -12,7 +12,8 @@ main").
pattern R_DIFF_ROW_HUNK :: RDiffRowKind
pattern R_DIFF_ROW_HUNK = RDiffRowKind 3165
-- | A patch: the names of a file.
pattern R_DIFF_ROW_FILE :: RDiffRowKind
pattern R_DIFF_ROW_FILE = RDiffRowKind 3166
-- | A note attached to the line above it (Rdiff_view_add_annotation).
pattern R_DIFF_ROW_NOTE :: RDiffRowKind
pattern R_DIFF_ROW_NOTE = RDiffRowKind 3167

-- | How lines are compared (Rdiff_view_set_flags, Rdiff_unified).
newtype RDiffFlags = RDiffFlags CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Spaces and tabs at the end of a line (and a carriage return) do not count.
pattern R_DIFF_IGNORE_TRAILING_SPACE :: RDiffFlags
pattern R_DIFF_IGNORE_TRAILING_SPACE = RDiffFlags 1
-- | No space or tab counts, wherever it is.
pattern R_DIFF_IGNORE_SPACE :: RDiffFlags
pattern R_DIFF_IGNORE_SPACE = RDiffFlags 2
-- | Upper and lower case letters are the same (A to Z).
pattern R_DIFF_IGNORE_CASE :: RDiffFlags
pattern R_DIFF_IGNORE_CASE = RDiffFlags 4

newtype RMermaidKind = RMermaidKind CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | No diagram: the text is empty, or could not be read (Rmermaid_view_get_error).
pattern R_MERMAID_NONE :: RMermaidKind
pattern R_MERMAID_NONE = RMermaidKind 3312
pattern R_MERMAID_FLOWCHART :: RMermaidKind
pattern R_MERMAID_FLOWCHART = RMermaidKind 3313
pattern R_MERMAID_SEQUENCE :: RMermaidKind
pattern R_MERMAID_SEQUENCE = RMermaidKind 3314
pattern R_MERMAID_STATE :: RMermaidKind
pattern R_MERMAID_STATE = RMermaidKind 3315
pattern R_MERMAID_PIE :: RMermaidKind
pattern R_MERMAID_PIE = RMermaidKind 3316
pattern R_MERMAID_CLASS :: RMermaidKind
pattern R_MERMAID_CLASS = RMermaidKind 3317
pattern R_MERMAID_ER :: RMermaidKind
pattern R_MERMAID_ER = RMermaidKind 3318
pattern R_MERMAID_GANTT :: RMermaidKind
pattern R_MERMAID_GANTT = RMermaidKind 3319
pattern R_MERMAID_XYCHART :: RMermaidKind
pattern R_MERMAID_XYCHART = RMermaidKind 3728
pattern R_MERMAID_TIMELINE :: RMermaidKind
pattern R_MERMAID_TIMELINE = RMermaidKind 3729
pattern R_MERMAID_GITGRAPH :: RMermaidKind
pattern R_MERMAID_GITGRAPH = RMermaidKind 3730
pattern R_MERMAID_MINDMAP :: RMermaidKind
pattern R_MERMAID_MINDMAP = RMermaidKind 3731

newtype RMermaidFit = RMermaidFit CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Scaled down to the width of the widget, never up (the default).
pattern R_MERMAID_FIT_WIDTH :: RMermaidFit
pattern R_MERMAID_FIT_WIDTH = RMermaidFit 3320
-- | Its own size (times the zoom); put it in a ScrollBox to scroll.
pattern R_MERMAID_FIT_NONE :: RMermaidFit
pattern R_MERMAID_FIT_NONE = RMermaidFit 3321
-- | Scaled up or down to fill the widget, its proportions kept.
pattern R_MERMAID_FIT_CONTAIN :: RMermaidFit
pattern R_MERMAID_FIT_CONTAIN = RMermaidFit 3322

-- | How much a notification of the system asks for attention (Rnotification_show).
newtype RNotificationUrgency = RNotificationUrgency CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | No sound; may only go to the list of notifications.
pattern R_NOTIFICATION_LOW :: RNotificationUrgency
pattern R_NOTIFICATION_LOW = RNotificationUrgency 1264
pattern R_NOTIFICATION_NORMAL :: RNotificationUrgency
pattern R_NOTIFICATION_NORMAL = RNotificationUrgency 1265
-- | Stays until the user dismisses it, where the system allows it.
pattern R_NOTIFICATION_CRITICAL :: RNotificationUrgency
pattern R_NOTIFICATION_CRITICAL = RNotificationUrgency 1266

-- | What happened to a notification (Rnotification_set_callback).
newtype RNotificationEvent = RNotificationEvent CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The user clicked the notification itself (not one of its buttons).
pattern R_NOTIFICATION_ACTIVATED :: RNotificationEvent
pattern R_NOTIFICATION_ACTIVATED = RNotificationEvent 3104
-- | The user clicked one of its buttons: `action` is the id of that button.
pattern R_NOTIFICATION_ACTION_INVOKED :: RNotificationEvent
pattern R_NOTIFICATION_ACTION_INVOKED = RNotificationEvent 3105
-- | It went away without being clicked: closed by the user, or its time ran out (where the system tells).
pattern R_NOTIFICATION_DISMISSED :: RNotificationEvent
pattern R_NOTIFICATION_DISMISSED = RNotificationEvent 3106

-- | What the notifications of the system can do here (Rnotification_supports).
newtype RNotificationFeature = RNotificationFeature CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Buttons (RNotificationDesc::actions).
pattern R_NOTIFICATION_FEATURE_ACTIONS :: RNotificationFeature
pattern R_NOTIFICATION_FEATURE_ACTIONS = RNotificationFeature 1
-- | A notification shown again with the same tag replaces the first one.
pattern R_NOTIFICATION_FEATURE_REPLACE :: RNotificationFeature
pattern R_NOTIFICATION_FEATURE_REPLACE = RNotificationFeature 2
-- | Rnotification_close takes a notification away.
pattern R_NOTIFICATION_FEATURE_CLOSE :: RNotificationFeature
pattern R_NOTIFICATION_FEATURE_CLOSE = RNotificationFeature 4
-- | An image beside the text (RNotificationDesc::icon).
pattern R_NOTIFICATION_FEATURE_ICON :: RNotificationFeature
pattern R_NOTIFICATION_FEATURE_ICON = RNotificationFeature 8
-- | A click on the notification is reported (R_NOTIFICATION_ACTIVATED).
pattern R_NOTIFICATION_FEATURE_ACTIVATED :: RNotificationFeature
pattern R_NOTIFICATION_FEATURE_ACTIVATED = RNotificationFeature 16
-- | Its dismissal is reported (R_NOTIFICATION_DISMISSED).
pattern R_NOTIFICATION_FEATURE_DISMISSED :: RNotificationFeature
pattern R_NOTIFICATION_FEATURE_DISMISSED = RNotificationFeature 32

newtype RFileDialogFlags = RFileDialogFlags CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Several files can be chosen (Rfile_dialog_open): see Rfile_dialog_get_result.
pattern R_FILE_DIALOG_MULTIPLE :: RFileDialogFlags
pattern R_FILE_DIALOG_MULTIPLE = RFileDialogFlags 1
-- | Never the dialog of the OS: the file browser of Raven, in a dialog of the parent window.
pattern R_FILE_DIALOG_RAVEN :: RFileDialogFlags
pattern R_FILE_DIALOG_RAVEN = RFileDialogFlags 2
pattern R_FILE_DIALOG_SHOW_HIDDEN :: RFileDialogFlags
pattern R_FILE_DIALOG_SHOW_HIDDEN = RFileDialogFlags 4

newtype RFileBrowserMode = RFileBrowserMode CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Choose an existing file.
pattern R_FILE_BROWSER_OPEN :: RFileBrowserMode
pattern R_FILE_BROWSER_OPEN = RFileBrowserMode 896
-- | Choose where to save: a name is typed; an existing file must be confirmed.
pattern R_FILE_BROWSER_SAVE :: RFileBrowserMode
pattern R_FILE_BROWSER_SAVE = RFileBrowserMode 897
-- | Choose a folder.
pattern R_FILE_BROWSER_FOLDER :: RFileBrowserMode
pattern R_FILE_BROWSER_FOLDER = RFileBrowserMode 898

newtype RMessageButtons = RMessageButtons CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_MESSAGE_OK :: RMessageButtons
pattern R_MESSAGE_OK = RMessageButtons 912
pattern R_MESSAGE_OK_CANCEL :: RMessageButtons
pattern R_MESSAGE_OK_CANCEL = RMessageButtons 913
pattern R_MESSAGE_YES_NO :: RMessageButtons
pattern R_MESSAGE_YES_NO = RMessageButtons 914
pattern R_MESSAGE_YES_NO_CANCEL :: RMessageButtons
pattern R_MESSAGE_YES_NO_CANCEL = RMessageButtons 915

newtype RMessageResult = RMessageResult CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Dismissed (Escape), or the Cancel button.
pattern R_MESSAGE_RESULT_CANCEL :: RMessageResult
pattern R_MESSAGE_RESULT_CANCEL = RMessageResult 0
pattern R_MESSAGE_RESULT_OK :: RMessageResult
pattern R_MESSAGE_RESULT_OK = RMessageResult 1
pattern R_MESSAGE_RESULT_YES :: RMessageResult
pattern R_MESSAGE_RESULT_YES = RMessageResult 2
pattern R_MESSAGE_RESULT_NO :: RMessageResult
pattern R_MESSAGE_RESULT_NO = RMessageResult 3

-- | What the application may be allowed to use (Rpermission_request).
newtype RPermission = RPermission CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_PERMISSION_CAMERA :: RPermission
pattern R_PERMISSION_CAMERA = RPermission 3072
-- | Notifications of the system (Rnotification_show).
pattern R_PERMISSION_NOTIFICATIONS :: RPermission
pattern R_PERMISSION_NOTIFICATIONS = RPermission 3073
-- | Reading the whole photo library. Rphoto_pick needs none: the system's picker gives only what the user chose.
pattern R_PERMISSION_PHOTOS :: RPermission
pattern R_PERMISSION_PHOTOS = RPermission 3074
pattern R_PERMISSION_MICROPHONE :: RPermission
pattern R_PERMISSION_MICROPHONE = RPermission 3075
-- | The location of the device while the application is in use.
pattern R_PERMISSION_LOCATION :: RPermission
pattern R_PERMISSION_LOCATION = RPermission 3076

-- | What the user answered, or would be asked (Rpermission_get_status).
newtype RPermissionStatus = RPermissionStatus CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | There is nothing to ask for here: the platform has no such permission,
-- or Raven cannot ask for it on this platform. Whether the service itself
-- exists is told by its own function (Rcamera_is_available,
-- Rnotification_is_supported).
pattern R_PERMISSION_UNSUPPORTED :: RPermissionStatus
pattern R_PERMISSION_UNSUPPORTED = RPermissionStatus 3088
-- | Not asked yet: Rpermission_request shows the question of the system.
pattern R_PERMISSION_NOT_ASKED :: RPermissionStatus
pattern R_PERMISSION_NOT_ASKED = RPermissionStatus 3089
-- | Allowed (also where the system asks nothing: notifications on Windows and Linux).
pattern R_PERMISSION_GRANTED :: RPermissionStatus
pattern R_PERMISSION_GRANTED = RPermissionStatus 3090
-- | Allowed in part: some photos only (iOS, Android 14), quiet notifications (iOS provisional), the approximate location only.
pattern R_PERMISSION_LIMITED :: RPermissionStatus
pattern R_PERMISSION_LIMITED = RPermissionStatus 3091
-- | Refused, and the system may ask again (Android, after a first refusal).
pattern R_PERMISSION_DENIED :: RPermissionStatus
pattern R_PERMISSION_DENIED = RPermissionStatus 3092
-- | Refused for good, or not the user's to give (parental controls, a
-- profile of the company): the system shows no question any more, only
-- its Settings can change it (Rpermission_open_settings).
pattern R_PERMISSION_BLOCKED :: RPermissionStatus
pattern R_PERMISSION_BLOCKED = RPermissionStatus 3093

-- | How a request of a picker, the camera or a share sheet ended.
newtype RDeviceResult = RDeviceResult CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Done: the files were chosen, the photo taken, the file saved, the sheet shown.
pattern R_DEVICE_DONE :: RDeviceResult
pattern R_DEVICE_DONE = RDeviceResult 3104
-- | The user closed the screen of the system without choosing.
pattern R_DEVICE_CANCELLED :: RDeviceResult
pattern R_DEVICE_CANCELLED = RDeviceResult 3105
-- | A permission it needs was refused (Rcamera_take_photo: the camera).
pattern R_DEVICE_DENIED :: RDeviceResult
pattern R_DEVICE_DENIED = RDeviceResult 3106
-- | The platform does not have this service.
pattern R_DEVICE_UNSUPPORTED :: RDeviceResult
pattern R_DEVICE_UNSUPPORTED = RDeviceResult 3107
-- | Another screen of the system is still open: one at a time.
pattern R_DEVICE_BUSY :: RDeviceResult
pattern R_DEVICE_BUSY = RDeviceResult 3108
-- | The system reported an error (also reported as an R_ERROR_PLATFORM warning).
pattern R_DEVICE_FAILED :: RDeviceResult
pattern R_DEVICE_FAILED = RDeviceResult 3109

-- | A short vibration that answers a touch (Rhaptic_play).
newtype RHaptic = RHaptic CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Impacts: something touched, snapped, landed.
pattern R_HAPTIC_LIGHT :: RHaptic
pattern R_HAPTIC_LIGHT = RHaptic 3120
pattern R_HAPTIC_MEDIUM :: RHaptic
pattern R_HAPTIC_MEDIUM = RHaptic 3121
pattern R_HAPTIC_HEAVY :: RHaptic
pattern R_HAPTIC_HEAVY = RHaptic 3122
-- | The selection moved (a picker wheel, a switch, a segmented control).
pattern R_HAPTIC_SELECTION :: RHaptic
pattern R_HAPTIC_SELECTION = RHaptic 3123
-- | The outcome of an action.
pattern R_HAPTIC_SUCCESS :: RHaptic
pattern R_HAPTIC_SUCCESS = RHaptic 3124
pattern R_HAPTIC_WARNING :: RHaptic
pattern R_HAPTIC_WARNING = RHaptic 3125
pattern R_HAPTIC_ERROR :: RHaptic
pattern R_HAPTIC_ERROR = RHaptic 3126

-- | Which request an answer given after a restart was for (Rdevice_set_restored_callback).
newtype RDeviceRequest = RDeviceRequest CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Rfile_open_async.
pattern R_DEVICE_REQUEST_OPEN_FILES :: RDeviceRequest
pattern R_DEVICE_REQUEST_OPEN_FILES = RDeviceRequest 3152
-- | Rfile_save_async, Rfile_export_async.
pattern R_DEVICE_REQUEST_SAVE_FILE :: RDeviceRequest
pattern R_DEVICE_REQUEST_SAVE_FILE = RDeviceRequest 3153
-- | Rfile_select_folder_async.
pattern R_DEVICE_REQUEST_SELECT_FOLDER :: RDeviceRequest
pattern R_DEVICE_REQUEST_SELECT_FOLDER = RDeviceRequest 3154
-- | Rcamera_take_photo.
pattern R_DEVICE_REQUEST_TAKE_PHOTO :: RDeviceRequest
pattern R_DEVICE_REQUEST_TAKE_PHOTO = RDeviceRequest 3155
-- | Rphoto_pick.
pattern R_DEVICE_REQUEST_PICK_PHOTOS :: RDeviceRequest
pattern R_DEVICE_REQUEST_PICK_PHOTOS = RDeviceRequest 3156

-- | How a spring moves. Animations in Raven are springs, as on iOS: a value is
-- pulled toward its target and may run past it before settling, which is what
-- makes a control feel alive rather than mechanical.
newtype RMotion = RMotion CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Fast, no bounce: hover, highlights.
pattern R_MOTION_SNAPPY :: RMotion
pattern R_MOTION_SNAPPY = RMotion 800
-- | Slower, no bounce: scrolling, fades, sizes.
pattern R_MOTION_SMOOTH :: RMotion
pattern R_MOTION_SMOOTH = RMotion 801
-- | Runs a little past the target and comes back: switches, popups, pressed buttons.
pattern R_MOTION_BOUNCY :: RMotion
pattern R_MOTION_BOUNCY = RMotion 802
-- | Swings several times around the target: things that fly in or get dropped.
pattern R_MOTION_WOBBLY :: RMotion
pattern R_MOTION_WOBBLY = RMotion 803

-- | The effects that come with Raven (Reffect_get).
newtype REffect = REffect CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Soft lights that drift slowly: color, color2; params: speed, scale, intensity, -. Animated.
pattern R_EFFECT_AURORA :: REffect
pattern R_EFFECT_AURORA = REffect 2880
-- | A band of light that sweeps across (loading placeholders): color = base, color2 = light; params: speed, width, angle, -. Animated.
pattern R_EFFECT_SHIMMER :: REffect
pattern R_EFFECT_SHIMMER = REffect 2881
-- | A glowing edge whose colors run around the shape: color, color2; params: speed, width, glow, -. Animated.
pattern R_EFFECT_NEON :: REffect
pattern R_EFFECT_NEON = REffect 2882
-- | Rings that ripple what is behind, like water (reads the backdrop): color = tint; params: speed, strength, density, center x (0..1). Animated.
pattern R_EFFECT_RIPPLE :: REffect
pattern R_EFFECT_RIPPLE = REffect 2883
-- | Bands of color that flow into each other: color, color2; params: speed, scale, contrast, -. Animated.
pattern R_EFFECT_PLASMA :: REffect
pattern R_EFFECT_PLASMA = REffect 2884
-- | A gradient with the fine grain of film: color (top left) to color2 (bottom right); params: grain, angle, -, -. Animated grain.
pattern R_EFFECT_GRAIN :: REffect
pattern R_EFFECT_GRAIN = REffect 2885
-- | A soft light that follows a point: color = light, color2 = background; params: x, y (0..1), radius (0..1), -.
pattern R_EFFECT_SPOTLIGHT :: REffect
pattern R_EFFECT_SPOTLIGHT = REffect 2886
-- | Four colors blended across the surface, slowly moving: color, color2 and their mix; params: speed, -, -, -. Animated.
pattern R_EFFECT_MESH :: REffect
pattern R_EFFECT_MESH = REffect 2887

-- | Flags of Rshader_create.
newtype RShaderFlags = RShaderFlags CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The effect reads what is drawn behind it (raven_backdrop, raven_backdrop_blur).
pattern R_SHADER_BACKDROP :: RShaderFlags
pattern R_SHADER_BACKDROP = RShaderFlags 1
-- | The effect changes with time: the window keeps drawing frames while it is shown.
pattern R_SHADER_ANIMATED :: RShaderFlags
pattern R_SHADER_ANIMATED = RShaderFlags 2

-- | The kind of value an attribute takes.
newtype RXmlValueType = RXmlValueType CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_XML_TEXT :: RXmlValueType
pattern R_XML_TEXT = RXmlValueType 960
-- | "true" or "false".
pattern R_XML_BOOL :: RXmlValueType
pattern R_XML_BOOL = RXmlValueType 961
pattern R_XML_NUMBER :: RXmlValueType
pattern R_XML_NUMBER = RXmlValueType 962
-- | One of the words of `choices`.
pattern R_XML_CHOICE :: RXmlValueType
pattern R_XML_CHOICE = RXmlValueType 963
-- | "#RGB", "#RRGGBB", "#RRGGBBAA", or a name: white, black, red, transparent...
pattern R_XML_COLOR :: RXmlValueType
pattern R_XML_COLOR = RXmlValueType 964
-- | The name of an action (Raction_bind).
pattern R_XML_ACTION :: RXmlValueType
pattern R_XML_ACTION = RXmlValueType 965
-- | The path of a file.
pattern R_XML_FILE :: RXmlValueType
pattern R_XML_FILE = RXmlValueType 966
-- | Several numbers separated by commas: "8,4", "0,0,1,1".
pattern R_XML_NUMBERS :: RXmlValueType
pattern R_XML_NUMBERS = RXmlValueType 967
-- | Texts separated by '|': "One|Two|Three".
pattern R_XML_LIST :: RXmlValueType
pattern R_XML_LIST = RXmlValueType 968

-- | How the hours of a time are shown.
newtype RClock = RClock CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | As the locale does (Rlocale_uses_12_hour_clock).
pattern R_CLOCK_AUTO :: RClock
pattern R_CLOCK_AUTO = RClock 3120
-- | 1 to 12, with AM and PM.
pattern R_CLOCK_12_HOUR :: RClock
pattern R_CLOCK_12_HOUR = RClock 3121
-- | 0 to 23.
pattern R_CLOCK_24_HOUR :: RClock
pattern R_CLOCK_24_HOUR = RClock 3122

newtype RColorFilter = RColorFilter CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

pattern R_COLOR_FILTER_NONE :: RColorFilter
pattern R_COLOR_FILTER_NONE = RColorFilter 1856
-- | Corrections: the colors that cannot be told apart are moved to colors that can.
pattern R_COLOR_FILTER_PROTANOPIA :: RColorFilter
pattern R_COLOR_FILTER_PROTANOPIA = RColorFilter 1857
pattern R_COLOR_FILTER_DEUTERANOPIA :: RColorFilter
pattern R_COLOR_FILTER_DEUTERANOPIA = RColorFilter 1858
pattern R_COLOR_FILTER_TRITANOPIA :: RColorFilter
pattern R_COLOR_FILTER_TRITANOPIA = RColorFilter 1859
pattern R_COLOR_FILTER_GRAYSCALE :: RColorFilter
pattern R_COLOR_FILTER_GRAYSCALE = RColorFilter 1860
pattern R_COLOR_FILTER_INVERT :: RColorFilter
pattern R_COLOR_FILTER_INVERT = RColorFilter 1861
-- | Simulations, to see an interface as the color blind see it.
pattern R_COLOR_FILTER_SIMULATE_PROTANOPIA :: RColorFilter
pattern R_COLOR_FILTER_SIMULATE_PROTANOPIA = RColorFilter 1862
pattern R_COLOR_FILTER_SIMULATE_DEUTERANOPIA :: RColorFilter
pattern R_COLOR_FILTER_SIMULATE_DEUTERANOPIA = RColorFilter 1863
pattern R_COLOR_FILTER_SIMULATE_TRITANOPIA :: RColorFilter
pattern R_COLOR_FILTER_SIMULATE_TRITANOPIA = RColorFilter 1864
pattern R_COLOR_FILTER_SIMULATE_ACHROMATOPSIA :: RColorFilter
pattern R_COLOR_FILTER_SIMULATE_ACHROMATOPSIA = RColorFilter 1865

newtype RAccessibleRole = RAccessibleRole CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The role of the type of the widget (the default).
pattern R_ROLE_AUTO :: RAccessibleRole
pattern R_ROLE_AUTO = RAccessibleRole 0
-- | Not exposed: its children are seen as the children of its parent.
pattern R_ROLE_NONE :: RAccessibleRole
pattern R_ROLE_NONE = RAccessibleRole 1888
pattern R_ROLE_WINDOW :: RAccessibleRole
pattern R_ROLE_WINDOW = RAccessibleRole 1889
pattern R_ROLE_GROUP :: RAccessibleRole
pattern R_ROLE_GROUP = RAccessibleRole 1890
pattern R_ROLE_TEXT :: RAccessibleRole
pattern R_ROLE_TEXT = RAccessibleRole 1891
pattern R_ROLE_HEADING :: RAccessibleRole
pattern R_ROLE_HEADING = RAccessibleRole 1892
pattern R_ROLE_LINK :: RAccessibleRole
pattern R_ROLE_LINK = RAccessibleRole 1893
pattern R_ROLE_BUTTON :: RAccessibleRole
pattern R_ROLE_BUTTON = RAccessibleRole 1894
pattern R_ROLE_TOGGLE_BUTTON :: RAccessibleRole
pattern R_ROLE_TOGGLE_BUTTON = RAccessibleRole 1895
pattern R_ROLE_CHECKBOX :: RAccessibleRole
pattern R_ROLE_CHECKBOX = RAccessibleRole 1896
pattern R_ROLE_RADIO_BUTTON :: RAccessibleRole
pattern R_ROLE_RADIO_BUTTON = RAccessibleRole 1897
pattern R_ROLE_SLIDER :: RAccessibleRole
pattern R_ROLE_SLIDER = RAccessibleRole 1898
pattern R_ROLE_PROGRESS_BAR :: RAccessibleRole
pattern R_ROLE_PROGRESS_BAR = RAccessibleRole 1899
pattern R_ROLE_SPIN_BUTTON :: RAccessibleRole
pattern R_ROLE_SPIN_BUTTON = RAccessibleRole 1900
pattern R_ROLE_TEXT_FIELD :: RAccessibleRole
pattern R_ROLE_TEXT_FIELD = RAccessibleRole 1901
pattern R_ROLE_DOCUMENT :: RAccessibleRole
pattern R_ROLE_DOCUMENT = RAccessibleRole 1902
pattern R_ROLE_COMBO_BOX :: RAccessibleRole
pattern R_ROLE_COMBO_BOX = RAccessibleRole 1903
pattern R_ROLE_LIST :: RAccessibleRole
pattern R_ROLE_LIST = RAccessibleRole 1904
pattern R_ROLE_LIST_ITEM :: RAccessibleRole
pattern R_ROLE_LIST_ITEM = RAccessibleRole 1905
pattern R_ROLE_TREE :: RAccessibleRole
pattern R_ROLE_TREE = RAccessibleRole 1906
pattern R_ROLE_TREE_ITEM :: RAccessibleRole
pattern R_ROLE_TREE_ITEM = RAccessibleRole 1907
pattern R_ROLE_TABLE :: RAccessibleRole
pattern R_ROLE_TABLE = RAccessibleRole 1908
pattern R_ROLE_MENU_BAR :: RAccessibleRole
pattern R_ROLE_MENU_BAR = RAccessibleRole 1909
pattern R_ROLE_MENU :: RAccessibleRole
pattern R_ROLE_MENU = RAccessibleRole 1910
pattern R_ROLE_MENU_ITEM :: RAccessibleRole
pattern R_ROLE_MENU_ITEM = RAccessibleRole 1911
pattern R_ROLE_TAB_LIST :: RAccessibleRole
pattern R_ROLE_TAB_LIST = RAccessibleRole 1912
pattern R_ROLE_TAB :: RAccessibleRole
pattern R_ROLE_TAB = RAccessibleRole 1913
pattern R_ROLE_TAB_PANEL :: RAccessibleRole
pattern R_ROLE_TAB_PANEL = RAccessibleRole 1914
pattern R_ROLE_TOOLBAR :: RAccessibleRole
pattern R_ROLE_TOOLBAR = RAccessibleRole 1915
pattern R_ROLE_STATUS_BAR :: RAccessibleRole
pattern R_ROLE_STATUS_BAR = RAccessibleRole 1916
pattern R_ROLE_DIALOG :: RAccessibleRole
pattern R_ROLE_DIALOG = RAccessibleRole 1917
pattern R_ROLE_ALERT :: RAccessibleRole
pattern R_ROLE_ALERT = RAccessibleRole 1918
pattern R_ROLE_IMAGE :: RAccessibleRole
pattern R_ROLE_IMAGE = RAccessibleRole 1919
pattern R_ROLE_CANVAS :: RAccessibleRole
pattern R_ROLE_CANVAS = RAccessibleRole 1920
pattern R_ROLE_SEPARATOR :: RAccessibleRole
pattern R_ROLE_SEPARATOR = RAccessibleRole 1921
pattern R_ROLE_SCROLL_BAR :: RAccessibleRole
pattern R_ROLE_SCROLL_BAR = RAccessibleRole 1922
pattern R_ROLE_PANE :: RAccessibleRole
pattern R_ROLE_PANE = RAccessibleRole 1923

-- | What a request of a service of the device asks the application for (RHostServiceRequest).
newtype RHostService = RHostService CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | Files to read (Rfile_open_async): `filters`, `flags` (R_FILE_DIALOG_MULTIPLE).
pattern R_HOST_SERVICE_OPEN_FILES :: RHostService
pattern R_HOST_SERVICE_OPEN_FILES = RHostService 3136
-- | Save `data` / `size`, or the file `path` when data is NULL, as `file_name` (Rfile_save_async, Rfile_export_async).
pattern R_HOST_SERVICE_SAVE_FILE :: RHostService
pattern R_HOST_SERVICE_SAVE_FILE = RHostService 3137
-- | A folder (Rfile_select_folder_async).
pattern R_HOST_SERVICE_SELECT_FOLDER :: RHostService
pattern R_HOST_SERVICE_SELECT_FOLDER = RHostService 3138
-- | A photo from the camera (Rcamera_take_photo); camera permission already asked.
pattern R_HOST_SERVICE_TAKE_PHOTO :: RHostService
pattern R_HOST_SERVICE_TAKE_PHOTO = RHostService 3139
-- | Up to `max_count` photos (0: no limit) from the library (Rphoto_pick).
pattern R_HOST_SERVICE_PICK_PHOTOS :: RHostService
pattern R_HOST_SERVICE_PICK_PHOTOS = RHostService 3140
-- | The share sheet: `text` and / or the file `path` (`mime_type`), pointing at `anchor_*` (Rshare_show).
pattern R_HOST_SERVICE_SHARE :: RHostService
pattern R_HOST_SERVICE_SHARE = RHostService 3141

newtype RGoldenStatus = RGoldenStatus CInt
    deriving newtype (Eq, Ord, Show, Num, Bits, Storable)

-- | The capture matches the golden.
pattern R_GOLDEN_MATCH :: RGoldenStatus
pattern R_GOLDEN_MATCH = RGoldenStatus 2976
-- | RAVEN_UPDATE_GOLDENS=1: the capture was written as the golden.
pattern R_GOLDEN_UPDATED :: RGoldenStatus
pattern R_GOLDEN_UPDATED = RGoldenStatus 2977
-- | Too many pixels differ: NAME.actual.png and NAME.diff.png were written.
pattern R_GOLDEN_MISMATCH :: RGoldenStatus
pattern R_GOLDEN_MISMATCH = RGoldenStatus 2978
-- | The capture and the golden do not have the same size: NAME.actual.png was written.
pattern R_GOLDEN_SIZE_MISMATCH :: RGoldenStatus
pattern R_GOLDEN_SIZE_MISMATCH = RGoldenStatus 2979
-- | There is no golden yet: NAME.actual.png was written (run with RAVEN_UPDATE_GOLDENS=1 to keep it).
pattern R_GOLDEN_MISSING :: RGoldenStatus
pattern R_GOLDEN_MISSING = RGoldenStatus 2980
-- | The window could not be captured, or a file could not be read or written.
pattern R_GOLDEN_FAILED :: RGoldenStatus
pattern R_GOLDEN_FAILED = RGoldenStatus 2981

-- | Registers a function called once per frame, before the layout.
-- The body of your loop does the same job; the callback is also called
-- while the OS keeps the thread in a loop of its own (on Windows, while
-- the user moves or resizes a window), when your loop is not running.
type RFrameCallback = FunPtr (CDouble -> Ptr () -> IO ())

-- | Makes a 'RFrameCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRFrameCallback :: (CDouble -> Ptr () -> IO ()) -> IO RFrameCallback

-- | Registers a function called when the application changes state
-- (RAppEvent), on the UI thread, while the system waits for it: keep it
-- short. Between R_APP_DID_PAUSE and R_APP_WILL_RESUME Raven lays out but
-- draws nothing, animations stand still and Rwait_frame sleeps until an
-- event, a posted task or a timer: the timers of the application keep
-- running, so stop those that only drive drawing. Set it after Rinit;
-- NULL removes it.
type RAppEventCallback = FunPtr (RAppEvent -> Ptr () -> IO ())

-- | Makes a 'RAppEventCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRAppEventCallback :: (RAppEvent -> Ptr () -> IO ()) -> IO RAppEventCallback

type RTaskCallback = FunPtr (Ptr () -> IO ())

-- | Makes a 'RTaskCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTaskCallback :: (Ptr () -> IO ()) -> IO RTaskCallback

type RParallelRangeCallback = FunPtr (Word32 -> Word32 -> Ptr () -> IO ())

-- | Makes a 'RParallelRangeCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRParallelRangeCallback :: (Word32 -> Word32 -> Ptr () -> IO ()) -> IO RParallelRangeCallback

type RTimerCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RTimerCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTimerCallback :: (Rid -> Ptr () -> IO ()) -> IO RTimerCallback

-- | Actions connect widgets to application code by name. A widget carries an
-- action name (set from XML with OnClicked="file.save", or from C with
-- Rwidget_set_action); when its main event fires, the function bound to that
-- name is called. Names are resolved when the event fires, so actions can be
-- bound before or after the widgets are created.
type RActionCallback = FunPtr (Rid -> CString -> Ptr () -> IO ())

-- | Makes a 'RActionCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRActionCallback :: (Rid -> CString -> Ptr () -> IO ()) -> IO RActionCallback

type RActionParametersCallback = FunPtr (Ptr RActionContext -> Ptr () -> IO ())

-- | Makes a 'RActionParametersCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRActionParametersCallback :: (Ptr RActionContext -> Ptr () -> IO ()) -> IO RActionParametersCallback

-- | Registers a function called whenever an error is raised.
-- The function may be registered before Rinit. It is called on the
-- thread that raised the error: errors of the renderer (and the messages
-- of the Vulkan validation layers) come from the render thread.
type RErrorCallback = FunPtr (RError -> RSeverity -> CString -> IO ())

-- | Makes a 'RErrorCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRErrorCallback :: (RError -> RSeverity -> CString -> IO ()) -> IO RErrorCallback

-- | Registers a function called after Raven recovered from the loss
-- of the GPU device (a driver reset or update, a GPU removed, a long sleep).
--
-- Raven then starts the backend again and remakes what it can by itself:
-- the surfaces of the windows, the fonts, the shaders, the textures made
-- from image files and the small textures (up to 256 x 256). The pixels of
-- the larger textures made from pixels are lost: the textures keep their
-- handle and size but are transparent until Rtexture_update fills them
-- again, which is what this function is for. Textures that wrap objects of
-- the backend (raven_vulkan.h) must be made again, and the Vulkan handles
-- returned by Rvulkan_get_device... have changed.
--
-- Called on the UI thread, during Rdraw_frame / Rwait_frame. Set it after
-- Rinit; NULL removes it.
type RDeviceResetCallback = FunPtr (Ptr () -> IO ())

-- | Makes a 'RDeviceResetCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDeviceResetCallback :: (Ptr () -> IO ()) -> IO RDeviceResetCallback

-- | The on-screen keyboard appeared, changed height or went away: `height` in logical units, 0 when hidden.
type RKeyboardCallback = FunPtr (Rid -> CInt -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RKeyboardCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRKeyboardCallback :: (Rid -> CInt -> CFloat -> Ptr () -> IO ()) -> IO RKeyboardCallback

-- | Called for a drop target (a widget, or a window: `target` is its
-- handle). Return R_TRUE to accept: while the pointer is over the target this
-- shows the "can drop here" cursor and highlights the target; for
-- R_DROP_DROPPED it tells the source that the data was taken.
type RDropCallback = FunPtr (Rid -> Ptr RDropEvent -> Ptr () -> IO CInt)

-- | Makes a 'RDropCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDropCallback :: (Rid -> Ptr RDropEvent -> Ptr () -> IO CInt) -> IO RDropCallback

-- | The end of a drag out of the window (Rdrag_begin_external):
-- `operation` is what the target did, R_DRAG_OPERATION_NONE when nothing
-- took it. Called once per drag, whatever ended it.
type RDragFinishedCallback = FunPtr (Rid -> RDragOperation -> Ptr () -> IO ())

-- | Makes a 'RDragFinishedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDragFinishedCallback :: (Rid -> RDragOperation -> Ptr () -> IO ()) -> IO RDragFinishedCallback

-- | Called on Back when no popup or dialog of Raven is open. Return
-- R_TRUE when the application went back, R_FALSE when it had nowhere to
-- go (the system then does its default). NULL removes it.
type RBackCallback = FunPtr (Rid -> Ptr () -> IO CInt)

-- | Makes a 'RBackCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRBackCallback :: (Rid -> Ptr () -> IO CInt) -> IO RBackCallback

-- | Called when the user asks to close the window.
-- Return R_TRUE to let the window close, R_FALSE to keep it open.
type RWindowCloseCallback = FunPtr (Rid -> Ptr () -> IO CInt)

-- | Makes a 'RWindowCloseCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRWindowCloseCallback :: (Rid -> Ptr () -> IO CInt) -> IO RWindowCloseCallback

-- | Called after the window was resized. Sizes are in logical units.
type RWindowResizeCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RWindowResizeCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRWindowResizeCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO ()) -> IO RWindowResizeCallback

-- | Sees every input event of the window (mouse, wheel, keys, text)
-- before any widget, with `target` set to the widget under the pointer.
-- Returning R_TRUE consumes the event: the widgets do not get it. The
-- state read by Rwindow_is_key_down is updated either way.
type RWindowEventHook = FunPtr (Rid -> Ptr REvent -> Ptr () -> IO CInt)

-- | Makes a 'RWindowEventHook' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRWindowEventHook :: (Rid -> Ptr REvent -> Ptr () -> IO CInt) -> IO RWindowEventHook

-- | Return R_TRUE to take the finger: the library then neither clicks nor scrolls with it.
type RTouchCallback = FunPtr (Rid -> Ptr RTouchEvent -> Ptr () -> IO CInt)

-- | Makes a 'RTouchCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTouchCallback :: (Rid -> Ptr RTouchEvent -> Ptr () -> IO CInt) -> IO RTouchCallback

-- | Return R_TRUE (on R_PEN_DOWN) to take the stroke: the pen does not act as a mouse until it is lifted.
type RPenCallback = FunPtr (Rid -> Ptr RPenEvent -> Ptr () -> IO CInt)

-- | Makes a 'RPenCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRPenCallback :: (Rid -> Ptr RPenEvent -> Ptr () -> IO CInt) -> IO RPenCallback

-- | Return R_TRUE (on R_GESTURE_BEGIN) to take the gesture: nothing zooms, pans or navigates by itself.
type RGestureCallback = FunPtr (Rid -> Ptr RGestureEvent -> Ptr () -> IO CInt)

-- | Makes a 'RGestureCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRGestureCallback :: (Rid -> Ptr RGestureEvent -> Ptr () -> IO CInt) -> IO RGestureCallback

-- | Called once when the widget is gone: deleted by the application,
-- with its parent or its window, or by Rshutdown. The place to release
-- what belonged to it (a texture, a connection). The handle it receives
-- names nothing any more: it is only there to tell widgets apart.
-- Called on the UI thread, shortly after the deletion.
type RWidgetDestroyCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RWidgetDestroyCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRWidgetDestroyCallback :: (Rid -> Ptr () -> IO ()) -> IO RWidgetDestroyCallback

-- | Receives the input events of a widget before the widget itself.
-- Return R_TRUE to consume the event (the widget and its parents will
-- not see it), R_FALSE to let it continue.
type RWidgetEventCallback = FunPtr (Rid -> Ptr REvent -> Ptr () -> IO CInt)

-- | Makes a 'RWidgetEventCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRWidgetEventCallback :: (Rid -> Ptr REvent -> Ptr () -> IO CInt) -> IO RWidgetEventCallback

type RTabChangedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RTabChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTabChangedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RTabChangedCallback

-- | The user closes a tab (its button, a middle click). Return R_TRUE
-- to delete its page now, R_FALSE to keep it (the application may ask to
-- save, then delete the page itself with Rwidget_destroy).
type RTabCloseCallback = FunPtr (Rid -> CInt -> Rid -> Ptr () -> IO CInt)

-- | Makes a 'RTabCloseCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTabCloseCallback :: (Rid -> CInt -> Rid -> Ptr () -> IO CInt) -> IO RTabCloseCallback

type RExpanderChangedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RExpanderChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRExpanderChangedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RExpanderChangedCallback

-- | Called when the user clicks a link of a Markdown label.
--
-- Without a callback, a link written [Save](action:file.save) fires the
-- action "file.save" (Raction_bind), and http, https and mailto links
-- open in the browser or the mail program of the user (Ropen_url).
type RLabelLinkCallback = FunPtr (Rid -> CString -> Ptr () -> IO ())

-- | Makes a 'RLabelLinkCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRLabelLinkCallback :: (Rid -> CString -> Ptr () -> IO ()) -> IO RLabelLinkCallback

type RButtonClickedCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RButtonClickedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRButtonClickedCallback :: (Rid -> Ptr () -> IO ()) -> IO RButtonClickedCallback

type RCheckboxChangedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RCheckboxChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRCheckboxChangedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RCheckboxChangedCallback

type RSliderChangedCallback = FunPtr (Rid -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RSliderChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRSliderChangedCallback :: (Rid -> CFloat -> Ptr () -> IO ()) -> IO RSliderChangedCallback

-- | Called when the animation stops after its last play (at the next frame), before the action of the image.
type RImageFinishedCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RImageFinishedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRImageFinishedCallback :: (Rid -> Ptr () -> IO ()) -> IO RImageFinishedCallback

-- | Called at the next frame when the animation completes (then the
-- action of the view is fired) and each time it loops.
type RLottieCallback = FunPtr (Rid -> RLottieEvent -> Ptr () -> IO ())

-- | Makes a 'RLottieCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRLottieCallback :: (Rid -> RLottieEvent -> Ptr () -> IO ()) -> IO RLottieCallback

type RTextChangedCallback = FunPtr (Rid -> CString -> Ptr () -> IO ())

-- | Makes a 'RTextChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTextChangedCallback :: (Rid -> CString -> Ptr () -> IO ()) -> IO RTextChangedCallback

type RSpinBoxChangedCallback = FunPtr (Rid -> CDouble -> Ptr () -> IO ())

-- | Makes a 'RSpinBoxChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRSpinBoxChangedCallback :: (Rid -> CDouble -> Ptr () -> IO ()) -> IO RSpinBoxChangedCallback

type RComboBoxChangedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RComboBoxChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRComboBoxChangedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RComboBoxChangedCallback

-- | Called each time the user changes the text of an editable or searchable combo box.
type RComboBoxTextCallback = FunPtr (Rid -> CString -> Ptr () -> IO ())

-- | Makes a 'RComboBoxTextCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRComboBoxTextCallback :: (Rid -> CString -> Ptr () -> IO ()) -> IO RComboBoxTextCallback

-- | Virtual mode, for large or computed data: the list stores nothing and
-- asks for the text of the rows it draws. The returned string must stay
-- valid until the next call.
type RListItemTextCallback = FunPtr (Rid -> CInt -> Ptr () -> IO CString)

-- | Makes a 'RListItemTextCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRListItemTextCallback :: (Rid -> CInt -> Ptr () -> IO CString) -> IO RListItemTextCallback

-- | Colors the text of rows (a level, a verdict): the list asks for the color
-- of each row it draws, stored or virtual. Set r, g, b, a (0..1) and return
-- R_TRUE; R_FALSE (or alpha 0) keeps the color of the theme. The color is
-- kept on a selected or hovered row. NULL removes the callback.
type RListItemColorCallback = FunPtr (Rid -> CInt -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr () -> IO CInt)

-- | Makes a 'RListItemColorCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRListItemColorCallback :: (Rid -> CInt -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr () -> IO CInt) -> IO RListItemColorCallback

type RListEventCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RListEventCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRListEventCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RListEventCallback

type RTreeEventCallback = FunPtr (Rid -> Rid -> Ptr () -> IO ())

-- | Makes a 'RTreeEventCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTreeEventCallback :: (Rid -> Rid -> Ptr () -> IO ()) -> IO RTreeEventCallback

-- | Right click: `item` is the item under the pointer (selected
-- first), or R_INVALID_ID in the empty space; x, y in the window, for Rmenu_open.
type RTreeContextCallback = FunPtr (Rid -> Rid -> CFloat -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RTreeContextCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTreeContextCallback :: (Rid -> Rid -> CFloat -> CFloat -> Ptr () -> IO ()) -> IO RTreeContextCallback

type RMenuItemClickedCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RMenuItemClickedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRMenuItemClickedCallback :: (Rid -> Ptr () -> IO ()) -> IO RMenuItemClickedCallback

-- | Describes section `section`: when the sections are given (Rtile_view_set_sections,
-- `first` is read) and when its header is drawn (`text`, `detail`). UI thread.
type RTileSectionCallback = FunPtr (Rid -> CInt -> Ptr RTileSection -> Ptr () -> IO ())

-- | Makes a 'RTileSectionCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTileSectionCallback :: (Rid -> CInt -> Ptr RTileSection -> Ptr () -> IO ()) -> IO RTileSectionCallback

-- | Fills `item` for tile `index`. Called on the UI thread, only for the tiles in view.
type RTileItemCallback = FunPtr (Rid -> CInt -> Ptr RTileItem -> Ptr () -> IO ())

-- | Makes a 'RTileItemCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTileItemCallback :: (Rid -> CInt -> Ptr RTileItem -> Ptr () -> IO ()) -> IO RTileItemCallback

-- | Selection change (`index`: the current tile, or -1) and activation (double click, Enter).
type RTileEventCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RTileEventCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTileEventCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RTileEventCallback

-- | Right click: the tile under the pointer (selected first), or -1 in the empty space; x, y in the window.
type RTileContextCallback = FunPtr (Rid -> CInt -> CFloat -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RTileContextCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTileContextCallback :: (Rid -> CInt -> CFloat -> CFloat -> Ptr () -> IO ()) -> IO RTileContextCallback

-- | The data of a drag, given by the application (paths of files...)
-- instead of the indices: the dragged tiles are the selected ones
-- (Rtile_view_get_selection). The text returned is copied; NULL keeps
-- the indices.
type RTileDragDataCallback = FunPtr (Rid -> Ptr () -> IO CString)

-- | Makes a 'RTileDragDataCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTileDragDataCallback :: (Rid -> Ptr () -> IO CString) -> IO RTileDragDataCallback

-- | Virtual mode, for large or computed data: the table stores nothing and
-- asks for the texts of the cells it draws. The returned string must stay
-- valid until the next call.
type RTableCellTextCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO CString)

-- | Makes a 'RTableCellTextCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTableCellTextCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO CString) -> IO RTableCellTextCallback

-- | Colors the text of cells (a verdict, a state): the table asks for the
-- color of each cell it draws, stored or virtual (`row` is the index of the
-- order shown). Set r, g, b, a (0..1) and return R_TRUE; R_FALSE (or alpha 0)
-- keeps the color set with Rtable_set_cell_text_color, else the theme's.
-- The color is kept on a selected or hovered row. NULL removes the callback.
type RTableCellColorCallback = FunPtr (Rid -> CInt -> CInt -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr () -> IO CInt)

-- | Makes a 'RTableCellColorCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTableCellColorCallback :: (Rid -> CInt -> CInt -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr () -> IO CInt) -> IO RTableCellColorCallback

type RTableEventCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RTableEventCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTableEventCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RTableEventCallback

-- | Called when the user clicks a header; `column` -1: not sorted.
type RTableSortCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RTableSortCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTableSortCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO ()) -> IO RTableSortCallback

-- | Called when the user keeps the text typed in a cell (Enter, Tab,
-- a click elsewhere). Return R_TRUE to accept it: a stored table then
-- keeps the text in the cell, unless the callback set the cell itself
-- (Rtable_set_cell, to keep "12.50" for "12.5"). A virtual table stores
-- nothing: the application keeps the text in its data. Return R_FALSE to
-- refuse it: after Enter or Tab the field stays open on the text, so the
-- user can correct it; after a click elsewhere the edit is dropped.
-- Without a callback, a stored table keeps every text.
type RTableCellEditedCallback = FunPtr (Rid -> CInt -> CInt -> CString -> Ptr () -> IO CInt)

-- | Makes a 'RTableCellEditedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTableCellEditedCallback :: (Rid -> CInt -> CInt -> CString -> Ptr () -> IO CInt) -> IO RTableCellEditedCallback

-- | Called when a node opens (before its children are asked: they can be added or loaded then) or closes.
type RTreeTableExpandCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RTreeTableExpandCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTreeTableExpandCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO ()) -> IO RTreeTableExpandCallback

-- | Virtual tree: how many children `node` has (0: the top-level nodes).
type RTreeTableChildCountCallback = FunPtr (Rid -> CInt -> Ptr () -> IO CInt)

-- | Makes a 'RTreeTableChildCountCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTreeTableChildCountCallback :: (Rid -> CInt -> Ptr () -> IO CInt) -> IO RTreeTableChildCountCallback

-- | Virtual tree: the child of `parent` at `index` (0 .. count - 1), a positive number naming it.
type RTreeTableChildCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO CInt)

-- | Makes a 'RTreeTableChildCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTreeTableChildCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO CInt) -> IO RTreeTableChildCallback

-- | Virtual tree: whether `node` has children (or may have: a folder not read yet), to draw its chevron.
type RTreeTableHasChildrenCallback = FunPtr (Rid -> CInt -> Ptr () -> IO CInt)

-- | Makes a 'RTreeTableHasChildrenCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTreeTableHasChildrenCallback :: (Rid -> CInt -> Ptr () -> IO CInt) -> IO RTreeTableHasChildrenCallback

-- | Virtual tree: the text of a cell of `node`. NULL is "".
type RTreeTableNodeTextCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO CString)

-- | Makes a 'RTreeTableNodeTextCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTreeTableNodeTextCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO CString) -> IO RTreeTableNodeTextCallback

-- | Virtual tree: the icon of `node` (a texture, Ricon_get("folder")), or R_INVALID_ID.
type RTreeTableNodeIconCallback = FunPtr (Rid -> CInt -> Ptr () -> IO Rid)

-- | Makes a 'RTreeTableNodeIconCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTreeTableNodeIconCallback :: (Rid -> CInt -> Ptr () -> IO Rid) -> IO RTreeTableNodeIconCallback

-- | Called when the user chooses a date. This also fires the action of the widget.
type RDateChangedCallback = FunPtr (Rid -> CInt -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RDateChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDateChangedCallback :: (Rid -> CInt -> CInt -> CInt -> Ptr () -> IO ()) -> IO RDateChangedCallback

-- | Called once per range the user chooses (in the calendar or with a
-- preset), not on the first click. The changed callback is called then too,
-- with the first day, and the action of the widget is fired.
type RDateSelectionCallback = FunPtr (Rid -> CInt -> CInt -> CInt -> CInt -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RDateSelectionCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDateSelectionCallback :: (Rid -> CInt -> CInt -> CInt -> CInt -> CInt -> CInt -> Ptr () -> IO ()) -> IO RDateSelectionCallback

-- | Called when the user changes the time. This also fires the action of the widget.
type RTimeChangedCallback = FunPtr (Rid -> CInt -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RTimeChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTimeChangedCallback :: (Rid -> CInt -> CInt -> CInt -> Ptr () -> IO ()) -> IO RTimeChangedCallback

-- | Called by the button of a message, which then hides. This also fires the action of the widget.
type RToastCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RToastCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRToastCallback :: (Rid -> Ptr () -> IO ()) -> IO RToastCallback

-- | Called when the user clicks an item. This also fires the action of the widget.
type RBreadcrumbCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RBreadcrumbCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRBreadcrumbCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RBreadcrumbCallback

-- | Called when the user changes the score. This also fires the action of the widget.
type RRatingChangedCallback = FunPtr (Rid -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RRatingChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRRatingChangedCallback :: (Rid -> CFloat -> Ptr () -> IO ()) -> IO RRatingChangedCallback

-- | Called when the user goes to another page. This also fires the action of the widget.
type RPageChangedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RPageChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRPageChangedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RPageChangedCallback

-- | Called when the user moves, zooms or fits the view (Rplot_get_axis_range tells where it is).
type RPlotViewCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RPlotViewCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRPlotViewCallback :: (Rid -> Ptr () -> IO ()) -> IO RPlotViewCallback

-- | Called while the user drags a drag line. This also fires the action of the widget.
type RPlotDragLineCallback = FunPtr (Rid -> CInt -> CDouble -> Ptr () -> IO ())

-- | Makes a 'RPlotDragLineCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRPlotDragLineCallback :: (Rid -> CInt -> CDouble -> Ptr () -> IO ()) -> IO RPlotDragLineCallback

-- | Called when the user hides or shows a series from the legend.
type RPlotSeriesCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RPlotSeriesCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRPlotSeriesCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO ()) -> IO RPlotSeriesCallback

-- | Called when the user clicks a slice; `selected` tells whether it is now the selected one.
type RChartSliceCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RChartSliceCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRChartSliceCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO ()) -> IO RChartSliceCallback

-- | Called when the user clicks a cell of a heatmap.
type RChartCellCallback = FunPtr (Rid -> CInt -> CInt -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RChartCellCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRChartCellCallback :: (Rid -> CInt -> CInt -> CFloat -> Ptr () -> IO ()) -> IO RChartCellCallback

-- | Called when the current page changes as the user scrolls. This also fires the action of the widget.
type RPdfPageChangedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RPdfPageChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRPdfPageChangedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RPdfPageChangedCallback

-- | Called when the user goes to another page (a swipe, the keys, a
-- dot, an arrow) and when the autoplay does. This also fires the action
-- of the widget.
type RCarouselPageChangedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RCarouselPageChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRCarouselPageChangedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RCarouselPageChangedCallback

-- | Asks the application for a tile (z, x, y), or tells it that a tile asked for is no longer wanted.
type RMapTileCallback = FunPtr (Rid -> CInt -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RMapTileCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRMapTileCallback :: (Rid -> CInt -> CInt -> CInt -> Ptr () -> IO ()) -> IO RMapTileCallback

-- | Called when the user clicks a marker.
type RMapMarkerCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RMapMarkerCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRMapMarkerCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RMapMarkerCallback

-- | Called when the user moves or zooms the map (during a drag, at the
-- end of an animated zoom), with its new center and zoom. This also fires
-- the action of the widget.
type RMapViewCallback = FunPtr (Rid -> CDouble -> CDouble -> CDouble -> Ptr () -> IO ())

-- | Makes a 'RMapViewCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRMapViewCallback :: (Rid -> CDouble -> CDouble -> CDouble -> Ptr () -> IO ()) -> IO RMapViewCallback

-- | Receives the result of a script: `result` is its value written
-- as JSON ("42", "\"text\"", "{\"a\":1}", "null"), or NULL when the
-- script failed, `error` then telling why.
type RSystemWebViewResultCallback = FunPtr (Rid -> CString -> CString -> Ptr () -> IO ())

-- | Makes a 'RSystemWebViewResultCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRSystemWebViewResultCallback :: (Rid -> CString -> CString -> Ptr () -> IO ()) -> IO RSystemWebViewResultCallback

-- | Receives what the page sends with `window.raven.postMessage(value)`.
type RSystemWebViewMessageCallback = FunPtr (Rid -> CString -> Ptr () -> IO ())

-- | Makes a 'RSystemWebViewMessageCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRSystemWebViewMessageCallback :: (Rid -> CString -> Ptr () -> IO ()) -> IO RSystemWebViewMessageCallback

type RSystemWebViewEventCallback = FunPtr (Rid -> RSystemWebViewEvent -> Ptr () -> IO ())

-- | Makes a 'RSystemWebViewEventCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRSystemWebViewEventCallback :: (Rid -> RSystemWebViewEvent -> Ptr () -> IO ()) -> IO RSystemWebViewEventCallback

type RMediaEventCallback = FunPtr (Rid -> RMediaEvent -> Ptr () -> IO ())

-- | Makes a 'RMediaEventCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRMediaEventCallback :: (Rid -> RMediaEvent -> Ptr () -> IO ()) -> IO RMediaEventCallback

type RVideoViewFullscreenCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RVideoViewFullscreenCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRVideoViewFullscreenCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RVideoViewFullscreenCallback

-- | Called when the user zoomed (to zoom other editors the same, or to keep it for the next time).
type RTextEditorZoomCallback = FunPtr (Rid -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RTextEditorZoomCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTextEditorZoomCallback :: (Rid -> CFloat -> Ptr () -> IO ()) -> IO RTextEditorZoomCallback

-- | Called each time the editor gathers its proposals, with the
-- start of the word being typed: add your own with
-- Rtext_editor_add_completion (the fields of a structure, the answers of
-- a language server...). They are listed before the others.
type RCompletionCallback = FunPtr (Rid -> CString -> Ptr () -> IO ())

-- | Makes a 'RCompletionCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRCompletionCallback :: (Rid -> CString -> Ptr () -> IO ()) -> IO RCompletionCallback

-- | Called while the pointer moves over the text where no marker
-- is, with the position under it: the text returned (NULL or "" for
-- none) is shown as the tooltip, as a marker's message is (what a name
-- stands for, the value of a variable). The text must stay valid until
-- the next call.
type RTextEditorHoverCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO CString)

-- | Makes a 'RTextEditorHoverCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTextEditorHoverCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO CString) -> IO RTextEditorHoverCallback

-- | Called after each change made by the user (typing, pasting,
-- undoing...) or by Rtext_editor_insert_text. The action of the widget
-- (OnChanged in XML) fires at the same time.
type RTextEditorChangedCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RTextEditorChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTextEditorChangedCallback :: (Rid -> Ptr () -> IO ()) -> IO RTextEditorChangedCallback

-- | Called after each change of the document (typing, pasting, undoing, formatting, the set functions). The action of the widget (OnChanged) fires too.
type RRichTextChangedCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RRichTextChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRRichTextChangedCallback :: (Rid -> Ptr () -> IO ()) -> IO RRichTextChangedCallback

-- | Called when a link is followed: Ctrl+click (Cmd+click), or a
-- click when the editor is read-only. Without a callback, a link
-- written action:name fires the action "name" and http, https and mailto
-- links open in the browser (Ropen_url).
type RRichTextLinkCallback = FunPtr (Rid -> CString -> Ptr () -> IO ())

-- | Makes a 'RRichTextLinkCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRRichTextLinkCallback :: (Rid -> CString -> Ptr () -> IO ()) -> IO RRichTextLinkCallback

-- | Called when the tray icon is clicked (Rtray_set_clicked_callback).
type RTrayClickedCallback = FunPtr (Rid -> RMouseButton -> Ptr () -> IO ())

-- | Makes a 'RTrayClickedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTrayClickedCallback :: (Rid -> RMouseButton -> Ptr () -> IO ()) -> IO RTrayClickedCallback

-- | Called when the user closes a panel, before it is deleted.
-- Return R_FALSE to keep the panel.
type RDockCloseCallback = FunPtr (Rid -> Rid -> Ptr () -> IO CInt)

-- | Makes a 'RDockCloseCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDockCloseCallback :: (Rid -> Rid -> Ptr () -> IO CInt) -> IO RDockCloseCallback

-- | Called when a panel leaves for a window of its own, once the
-- window and its floating area are made, before the panel goes there and
-- before anything is drawn.
-- area          The area the panel belongs to (its home).
-- panel         The panel that leaves.
-- window        The new window.
-- floating_area The dock area of the new window.
-- Returns: The content of the window: a widget that holds floating_area
-- (a VBox with a header bar above it, for a window made with
-- R_WINDOW_CUSTOM_HEADER), or R_INVALID_ID for floating_area itself.
type RDockFloatWindowCallback = FunPtr (Rid -> Rid -> Rid -> Rid -> Ptr () -> IO Rid)

-- | Makes a 'RDockFloatWindowCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDockFloatWindowCallback :: (Rid -> Rid -> Rid -> Rid -> Ptr () -> IO Rid) -> IO RDockFloatWindowCallback

-- | Called after the user moved, resized, showed or closed a panel.
type RDockChangedCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RDockChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDockChangedCallback :: (Rid -> Ptr () -> IO ()) -> IO RDockChangedCallback

-- | Called when the user unfolds or folds the island. The action of the widget (OnChanged) fires too.
type RIslandChangedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RIslandChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRIslandChangedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RIslandChangedCallback

-- | Called each time the user changes the color: while dragging,
-- and when a code or a number is entered. The action of the widget
-- (OnChanged in XML) fires too.
type RColorChangedCallback = FunPtr (Rid -> CFloat -> CFloat -> CFloat -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RColorChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRColorChangedCallback :: (Rid -> CFloat -> CFloat -> CFloat -> CFloat -> Ptr () -> IO ()) -> IO RColorChangedCallback

-- | The playhead moved: scrubbed by the user, or running by itself.
type RTimelineTimeCallback = FunPtr (Rid -> CDouble -> Ptr () -> IO ())

-- | Makes a 'RTimelineTimeCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTimelineTimeCallback :: (Rid -> CDouble -> Ptr () -> IO ()) -> IO RTimelineTimeCallback

-- | Something happened to an item; which thing depends on the function the callback was given to.
type RTimelineItemCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RTimelineItemCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRTimelineItemCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RTimelineItemCallback

-- | Asked when the user is about to link two pins that may be
-- linked: return R_FALSE to refuse (a loop, a rule of the application).
type RNodeGraphConnectCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO CInt)

-- | Makes a 'RNodeGraphConnectCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRNodeGraphConnectCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO CInt) -> IO RNodeGraphConnectCallback

-- | Something happened to a link or to a node; which thing depends on the function the callback was given to.
type RNodeGraphItemCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RNodeGraphItemCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRNodeGraphItemCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RNodeGraphItemCallback

-- | Right click: `node` is the node under the pointer (selected first),
-- or 0 on the empty canvas; x, y are in the widget (Rnode_graph_to_canvas).
-- Without this callback the right button does nothing.
type RNodeGraphContextCallback = FunPtr (Rid -> CInt -> CFloat -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RNodeGraphContextCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRNodeGraphContextCallback :: (Rid -> CInt -> CFloat -> CFloat -> Ptr () -> IO ()) -> IO RNodeGraphContextCallback

-- | Something happened at a point of the canvas: `item` depends on the
-- function the callback was given to; x, y are in canvas units (as node positions).
type RNodeGraphPointCallback = FunPtr (Rid -> CInt -> CFloat -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RNodeGraphPointCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRNodeGraphPointCallback :: (Rid -> CInt -> CFloat -> CFloat -> Ptr () -> IO ()) -> IO RNodeGraphPointCallback

-- | A block changed (0: several, or one was deleted), or a script was clicked (its top block).
type RBlockEditorCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RBlockEditorCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRBlockEditorCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RBlockEditorCallback

-- | Right click: on a block (0 on the canvas), at x, y in the widget.
type RBlockEditorContextCallback = FunPtr (Rid -> CInt -> CFloat -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RBlockEditorContextCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRBlockEditorContextCallback :: (Rid -> CInt -> CFloat -> CFloat -> Ptr () -> IO ()) -> IO RBlockEditorContextCallback

-- | A line, or its number in the gutter, was clicked. `side` is the side
-- of the line clicked (in unified mode: the left side for a removed line
-- and for the left column of numbers, else the right side), `line` its
-- number on that side, from 1.
type RDiffViewLineCallback = FunPtr (Rid -> RDiffSide -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RDiffViewLineCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDiffViewLineCallback :: (Rid -> RDiffSide -> CInt -> CInt -> Ptr () -> IO ()) -> IO RDiffViewLineCallback

-- | Called when a dialog closes. `result` is the value given to Rdialog_close, 0 when dismissed.
type RDialogClosedCallback = FunPtr (Rid -> CInt -> Ptr () -> IO ())

-- | Makes a 'RDialogClosedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDialogClosedCallback :: (Rid -> CInt -> Ptr () -> IO ()) -> IO RDialogClosedCallback

-- | Called when the user chooses: a double click or Enter on a file,
-- the Open / Save button. `path` is the first chosen path; with several
-- files, read them with Rfile_browser_get_selection. The action of the
-- widget (OnActivated in XML) fires at the same time.
type RFileBrowserCallback = FunPtr (Rid -> CString -> Ptr () -> IO ())

-- | Makes a 'RFileBrowserCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRFileBrowserCallback :: (Rid -> CString -> Ptr () -> IO ()) -> IO RFileBrowserCallback

type RNotificationFallback = FunPtr (CString -> CString -> RNotificationUrgency -> Ptr () -> IO ())

-- | Makes a 'RNotificationFallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRNotificationFallback :: (CString -> CString -> RNotificationUrgency -> Ptr () -> IO ()) -> IO RNotificationFallback

type RNotificationClickedCallback = FunPtr (Ptr () -> IO ())

-- | Makes a 'RNotificationClickedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRNotificationClickedCallback :: (Ptr () -> IO ()) -> IO RNotificationClickedCallback

-- | Called on the UI thread when the user clicks a notification or
-- one of its buttons, or dismisses it. `tag` names the notification,
-- `action` is the id of the button for R_NOTIFICATION_ACTION_INVOKED, else NULL.
-- NULL: none.
type RNotificationCallback = FunPtr (CString -> RNotificationEvent -> CString -> Ptr () -> IO ())

-- | Makes a 'RNotificationCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRNotificationCallback :: (CString -> RNotificationEvent -> CString -> Ptr () -> IO ()) -> IO RNotificationCallback

-- | The answer to Rpermission_request.
type RPermissionCallback = FunPtr (RPermission -> RPermissionStatus -> Ptr () -> IO ())

-- | Makes a 'RPermissionCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRPermissionCallback :: (RPermission -> RPermissionStatus -> Ptr () -> IO ()) -> IO RPermissionCallback

-- | The end of a request of a picker, the camera, a save or a share
-- sheet. `files` (count of them) are what it gave: none unless `result` is
-- R_DEVICE_DONE. Called on the UI thread, once.
type RDeviceCallback = FunPtr (RDeviceResult -> Ptr RPickedFile -> CInt -> Ptr () -> IO ())

-- | Makes a 'RDeviceCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDeviceCallback :: (RDeviceResult -> Ptr RPickedFile -> CInt -> Ptr () -> IO ()) -> IO RDeviceCallback

-- | The answer to a request made before the application was started
-- again (Rdevice_set_restored_callback): `request` tells which kind it was,
-- the rest is what its RDeviceCallback would have been given.
type RDeviceRestoredCallback = FunPtr (RDeviceRequest -> RDeviceResult -> Ptr RPickedFile -> CInt -> Ptr () -> IO ())

-- | Makes a 'RDeviceRestoredCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRDeviceRestoredCallback :: (RDeviceRequest -> RDeviceResult -> Ptr RPickedFile -> CInt -> Ptr () -> IO ()) -> IO RDeviceRestoredCallback

-- | Called on the render thread each time the window is rendered.
-- State you bind (pipeline, descriptor sets, viewport, scissor) does not
-- need to be restored. NULL removes the callback.
type RViewportDrawCallback = FunPtr (Ptr RViewportDrawInfo -> Ptr () -> IO ())

-- | Makes a 'RViewportDrawCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRViewportDrawCallback :: (Ptr RViewportDrawInfo -> Ptr () -> IO ()) -> IO RViewportDrawCallback

-- | Called on the UI thread when the pixel size changes: resize your render target here.
type RViewportResizeCallback = FunPtr (Rid -> CInt -> CInt -> Ptr () -> IO ())

-- | Makes a 'RViewportResizeCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRViewportResizeCallback :: (Rid -> CInt -> CInt -> Ptr () -> IO ()) -> IO RViewportResizeCallback

type RPaintCallback = FunPtr (Rid -> Ptr RPainter -> CFloat -> CFloat -> Ptr () -> IO ())

-- | Makes a 'RPaintCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRPaintCallback :: (Rid -> Ptr RPainter -> CFloat -> CFloat -> Ptr () -> IO ()) -> IO RPaintCallback

type RMeasureCallback = FunPtr (Rid -> Ptr CFloat -> Ptr CFloat -> Ptr () -> IO ())

-- | Makes a 'RMeasureCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRMeasureCallback :: (Rid -> Ptr CFloat -> Ptr CFloat -> Ptr () -> IO ()) -> IO RMeasureCallback

-- | Called each time a file was loaded again.
-- path The file given when the interface was created.
-- ok   R_FALSE when the file could not be used (the interface is unchanged).
--
-- Widgets that had to be built again have new handles: this is the
-- place to look them up again (Rwidget_find).
type RXmlReloadCallback = FunPtr (CString -> CInt -> Ptr () -> IO ())

-- | Makes a 'RXmlReloadCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRXmlReloadCallback :: (CString -> CInt -> Ptr () -> IO ()) -> IO RXmlReloadCallback

-- | Tags made by code. A library or an application that builds a widget of
-- its own (a R_WIDGET_CUSTOM with its callbacks, or an assembly of
-- widgets) can give it a tag: documents then write <MyWidget .../> as
-- they write <Button/>.
--
-- `create` makes the widget and returns it. `set_attribute` (may be
-- NULL) receives the attributes of the element before Raven looks at
-- them: it returns R_TRUE for those it understands, R_FALSE to leave
-- them to the widget (Name, Width, Slot..., and what its type knows).
-- Rwidget_set_attribute goes through it too.
type RXmlTagCreateCallback = FunPtr (CString -> Ptr () -> IO Rid)

-- | Makes a 'RXmlTagCreateCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRXmlTagCreateCallback :: (CString -> Ptr () -> IO Rid) -> IO RXmlTagCreateCallback

type RXmlTagAttributeCallback = FunPtr (Rid -> CString -> CString -> Ptr () -> IO CInt)

-- | Makes a 'RXmlTagAttributeCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRXmlTagAttributeCallback :: (Rid -> CString -> CString -> Ptr () -> IO CInt) -> IO RXmlTagAttributeCallback

-- | Where app.log writes: the standard output when NULL.
type RScriptLogCallback = FunPtr (CString -> Ptr () -> IO ())

-- | Makes a 'RScriptLogCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRScriptLogCallback :: (CString -> Ptr () -> IO ()) -> IO RScriptLogCallback

-- | Receives the diagnostics of the scripts instead of the error
-- callback. `text` is the whole message, as the command line shows it;
-- `code` is its code ("RS102"); `line` and `column` start at 1 (0 when
-- the diagnostic has no place). NULL gives them back to the error callback.
type RScriptDiagnosticCallback = FunPtr (RSeverity -> CString -> CString -> CInt -> CInt -> CString -> Ptr () -> IO ())

-- | Makes a 'RScriptDiagnosticCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRScriptDiagnosticCallback :: (RSeverity -> CString -> CString -> CInt -> CInt -> CString -> Ptr () -> IO ()) -> IO RScriptDiagnosticCallback

type RLocaleChangedCallback = FunPtr (CString -> Ptr () -> IO ())

-- | Makes a 'RLocaleChangedCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRLocaleChangedCallback :: (CString -> Ptr () -> IO ()) -> IO RLocaleChangedCallback

type RAccessiblePressCallback = FunPtr (Rid -> Ptr () -> IO ())

-- | Makes a 'RAccessiblePressCallback' of a Haskell function; free it with 'freeHaskellFunPtr' once the library
-- no longer calls it.
foreign import ccall "wrapper" mkRAccessiblePressCallback :: (Rid -> Ptr () -> IO ()) -> IO RAccessiblePressCallback

-- | Optional settings for Rinit_ex. A zero-initialized structure selects the
-- default for every field, so new fields can be added without breaking code.
data RInitDesc = RInitDesc
    { rInitDesc_backend :: RBackend
      -- ^ Rendering backend. R_BACKEND_DEFAULT (0) selects WebGL in browser builds, Metal on macOS and iOS when it is compiled, Vulkan otherwise.
    , rInitDesc_app_name :: CString
      -- ^ Application name reported to the graphics driver. May be NULL.
    , rInitDesc_worker_threads :: CInt
      -- ^ Worker threads of the job system. 0 = one per spare CPU core, negative = none.
    , rInitDesc_disable_render_thread :: CInt
      -- ^ R_TRUE renders on the UI thread instead of a dedicated render thread.
    , rInitDesc_disable_vsync :: CInt
      -- ^ R_TRUE presents without waiting for the vertical blank.
    , rInitDesc_enable_validation :: CInt
      -- ^ R_TRUE enables the backend debug layer (Vulkan validation) when installed.
    , rInitDesc_headless :: CInt
      -- ^ R_TRUE opens no OS window (null platform). Combine with R_BACKEND_NULL for tests.
    , rInitDesc_ui_scale :: CFloat
      -- ^ Global UI scale multiplier applied on top of the monitor scale. 0 = 1.0.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RInitDesc x = {0};@ is in C).
rInitDesc :: RInitDesc
rInitDesc = RInitDesc (0) (nullPtr) (0) (0) (0) (0) (0) (0)

instance Storable RInitDesc where
    sizeOf _ = 40
    alignment _ = 8
    peek p = RInitDesc
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 36
    poke p v = do
        pokeByteOff p 0 (rInitDesc_backend v)
        pokeByteOff p 8 (rInitDesc_app_name v)
        pokeByteOff p 16 (rInitDesc_worker_threads v)
        pokeByteOff p 20 (rInitDesc_disable_render_thread v)
        pokeByteOff p 24 (rInitDesc_disable_vsync v)
        pokeByteOff p 28 (rInitDesc_enable_validation v)
        pokeByteOff p 32 (rInitDesc_headless v)
        pokeByteOff p 36 (rInitDesc_ui_scale v)

-- | Memory functions of the application, to replace the allocator of Raven. See Rset_allocator.
data RAllocator = RAllocator
    { rAllocator_alloc :: FunPtr ()
    , rAllocator_realloc :: FunPtr ()
    , rAllocator_free :: FunPtr ()
    , rAllocator_user_data :: Ptr ()
    } deriving (Eq, Show)

-- | The zeroed structure (what @RAllocator x = {0};@ is in C).
rAllocator :: RAllocator
rAllocator = RAllocator (nullFunPtr) (nullFunPtr) (nullFunPtr) (nullPtr)

instance Storable RAllocator where
    sizeOf _ = 32
    alignment _ = 8
    peek p = RAllocator
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
    poke p v = do
        pokeByteOff p 0 (rAllocator_alloc v)
        pokeByteOff p 8 (rAllocator_realloc v)
        pokeByteOff p 16 (rAllocator_free v)
        pokeByteOff p 24 (rAllocator_user_data v)

-- | What the library holds. See Rmemory_get_stats.
data RMemoryStats = RMemoryStats
    { rMemoryStats_used_bytes :: CSize
      -- ^ Bytes in the blocks currently allocated. 0 with the allocator of the application.
    , rMemoryStats_peak_bytes :: CSize
      -- ^ Highest value of used_bytes since the start.
    , rMemoryStats_reserved_bytes :: CSize
      -- ^ Bytes taken from the OS: used_bytes, plus what is free in the heap.
    , rMemoryStats_allocation_count :: CSize
      -- ^ Blocks currently allocated. 0 after Rshutdown: anything else is a leak of the library.
    , rMemoryStats_total_allocations :: Word64
      -- ^ Allocations made since the start.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RMemoryStats x = {0};@ is in C).
rMemoryStats :: RMemoryStats
rMemoryStats = RMemoryStats (0) (0) (0) (0) (0)

instance Storable RMemoryStats where
    sizeOf _ = 40
    alignment _ = 8
    peek p = RMemoryStats
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
    poke p v = do
        pokeByteOff p 0 (rMemoryStats_used_bytes v)
        pokeByteOff p 8 (rMemoryStats_peak_bytes v)
        pokeByteOff p 16 (rMemoryStats_reserved_bytes v)
        pokeByteOff p 24 (rMemoryStats_allocation_count v)
        pokeByteOff p 32 (rMemoryStats_total_allocations v)

-- | Timings and counters of the last frame produced for a window.
data RFrameStats = RFrameStats
    { rFrameStats_layout_ms :: CDouble
    , rFrameStats_paint_ms :: CDouble
    , rFrameStats_render_ms :: CDouble
    , rFrameStats_widget_count :: Word32
    , rFrameStats_instance_count :: Word32
    , rFrameStats_draw_call_count :: Word32
    , rFrameStats_backdrop_count :: Word32
      -- ^ Glass: times the frame was copied and blurred to be seen through (0 without glass).
    , rFrameStats_paint_job_count :: Word32
    , rFrameStats_frame_index :: Word64
    } deriving (Eq, Show)

-- | The zeroed structure (what @RFrameStats x = {0};@ is in C).
rFrameStats :: RFrameStats
rFrameStats = RFrameStats (0) (0) (0) (0) (0) (0) (0) (0) (0)

instance Storable RFrameStats where
    sizeOf _ = 56
    alignment _ = 8
    peek p = RFrameStats
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 36
        <*> peekByteOff p 40
        <*> peekByteOff p 48
    poke p v = do
        pokeByteOff p 0 (rFrameStats_layout_ms v)
        pokeByteOff p 8 (rFrameStats_paint_ms v)
        pokeByteOff p 16 (rFrameStats_render_ms v)
        pokeByteOff p 24 (rFrameStats_widget_count v)
        pokeByteOff p 28 (rFrameStats_instance_count v)
        pokeByteOff p 32 (rFrameStats_draw_call_count v)
        pokeByteOff p 36 (rFrameStats_backdrop_count v)
        pokeByteOff p 40 (rFrameStats_paint_job_count v)
        pokeByteOff p 48 (rFrameStats_frame_index v)

-- | One format of something given to the other applications: put on
-- the clipboard (Rclipboard_set_data) or dragged out of a window
-- (Rdrag_begin_external). The program that receives it takes the format
-- it prefers.
--
-- `mime` names the format. Raven gives these their native names on each
-- system (and converts them), so that every program understands them:
--
--   text/plain      UTF-8 text
--   text/html       HTML (UTF-8)
--   image/png       a PNG file (Rimage_encode_png); on Windows it is also
--                   given as a bitmap (CF_DIBV5), on macOS also as TIFF
--   text/uri-list   files, as file:// URLs, one per line: the file
--                   manager copies or moves them, the other programs
--                   open them
--   text/rtf, image/jpeg, image/tiff, image/gif, application/pdf,
--   application/json, text/csv, image/svg+xml
--
-- Any other name is a format of the application ("application/x-myapp-node"):
-- passed as it is, and read back by the programs that know it (other
-- instances of the application).
data RDataItem = RDataItem
    { rDataItem_mime :: CString
      -- ^ The format: a MIME type.
    , rDataItem_data :: Ptr ()
      -- ^ The bytes (copied by the function they are given to). Text is not followed by a '\0'.
    , rDataItem_size :: CSize
    } deriving (Eq, Show)

-- | The zeroed structure (what @RDataItem x = {0};@ is in C).
rDataItem :: RDataItem
rDataItem = RDataItem (nullPtr) (nullPtr) (0)

instance Storable RDataItem where
    sizeOf _ = 24
    alignment _ = 8
    peek p = RDataItem
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
    poke p v = do
        pokeByteOff p 0 (rDataItem_mime v)
        pokeByteOff p 8 (rDataItem_data v)
        pokeByteOff p 16 (rDataItem_size v)

-- | Distances from the edges of a window, in logical units.
data RInsets = RInsets
    { rInsets_top :: CFloat
    , rInsets_right :: CFloat
    , rInsets_bottom :: CFloat
    , rInsets_left :: CFloat
    } deriving (Eq, Show)

-- | The zeroed structure (what @RInsets x = {0};@ is in C).
rInsets :: RInsets
rInsets = RInsets (0) (0) (0) (0)

instance Storable RInsets where
    sizeOf _ = 16
    alignment _ = 4
    peek p = RInsets
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
    poke p v = do
        pokeByteOff p 0 (rInsets_top v)
        pokeByteOff p 4 (rInsets_right v)
        pokeByteOff p 8 (rInsets_bottom v)
        pokeByteOff p 12 (rInsets_left v)

-- | What the platform needs to know of the focused text input to set up the on-screen keyboard.
data RTextInputInfo = RTextInputInfo
    { rTextInputInfo_type :: RTextInputType
    , rTextInputInfo_return_key :: RReturnKey
    , rTextInputInfo_password :: CInt
      -- ^ R_TRUE: the text is hidden (no suggestions, no autocorrection, no learning).
    , rTextInputInfo_read_only :: CInt
    , rTextInputInfo_max_length :: CInt
      -- ^ Most characters accepted; 0 for no limit.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RTextInputInfo x = {0};@ is in C).
rTextInputInfo :: RTextInputInfo
rTextInputInfo = RTextInputInfo (0) (0) (0) (0) (0)

instance Storable RTextInputInfo where
    sizeOf _ = 20
    alignment _ = 4
    peek p = RTextInputInfo
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
    poke p v = do
        pokeByteOff p 0 (rTextInputInfo_type v)
        pokeByteOff p 4 (rTextInputInfo_return_key v)
        pokeByteOff p 8 (rTextInputInfo_password v)
        pokeByteOff p 12 (rTextInputInfo_read_only v)
        pokeByteOff p 16 (rTextInputInfo_max_length v)

-- | Native handles of a window or of a native viewport.
--   Win32 : display = HINSTANCE, window = HWND
--   X11   : display = Display*,  window = Window (XID), visual = VisualID
--   Wayland: display = wl_display*, window = wl_surface* (Linux and BSD choose
--           Wayland or X11 when Rinit runs: check `system`)
--   Cocoa : display = NSWindow*, window = CAMetalLayer* for Vulkan presentation
--   Emscripten: window = opaque browser surface token (no OS window handle)
--   Android: window = ANativeWindow*
--   UIKit : display = UIWindow*, window = CAMetalLayer* for Vulkan presentation (iOS, iPadOS)
data RNativeWindow = RNativeWindow
    { rNativeWindow_system :: RWindowSystem
    , rNativeWindow_display :: Ptr ()
    , rNativeWindow_window :: WordPtr
    , rNativeWindow_visual :: WordPtr
    , rNativeWindow_transparent :: CInt
      -- ^ R_TRUE when the window was created with R_WINDOW_TRANSPARENT and the
      -- window system gave it an alpha channel: what is presented in it must
      -- carry alpha (premultiplied), which a rendering backend asks for when
      -- it creates its surface.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RNativeWindow x = {0};@ is in C).
rNativeWindow :: RNativeWindow
rNativeWindow = RNativeWindow (0) (nullPtr) (0) (0) (0)

instance Storable RNativeWindow where
    sizeOf _ = 40
    alignment _ = 8
    peek p = RNativeWindow
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
    poke p v = do
        pokeByteOff p 0 (rNativeWindow_system v)
        pokeByteOff p 8 (rNativeWindow_display v)
        pokeByteOff p 16 (rNativeWindow_window v)
        pokeByteOff p 24 (rNativeWindow_visual v)
        pokeByteOff p 32 (rNativeWindow_transparent v)

-- | Input event delivered to a widget. Mouse and key events bubble from the
-- target widget to its parents until one of them handles the event.
data REvent = REvent
    { rEvent_type :: REventType
    , rEvent_window :: Rid
    , rEvent_target :: Rid
      -- ^ Widget the event was first sent to.
    , rEvent_x :: CFloat
      -- ^ Cursor position in the window, in logical units.
    , rEvent_y :: CFloat
      -- ^ Cursor position in the window, in logical units.
    , rEvent_local_x :: CFloat
      -- ^ Cursor position relative to the widget receiving the event.
    , rEvent_local_y :: CFloat
      -- ^ Cursor position relative to the widget receiving the event.
    , rEvent_delta_x :: CFloat
      -- ^ Mouse movement since the previous event (R_EVENT_MOUSE_MOVE).
    , rEvent_delta_y :: CFloat
      -- ^ Mouse movement since the previous event (R_EVENT_MOUSE_MOVE).
    , rEvent_wheel_x :: CFloat
      -- ^ Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL).
    , rEvent_wheel_y :: CFloat
      -- ^ Scroll amount in lines, positive = up / left (R_EVENT_MOUSE_WHEEL).
    , rEvent_button :: RMouseButton
    , rEvent_clicks :: CInt
      -- ^ 1 = single click, 2 = double click, ... (R_EVENT_MOUSE_DOWN).
    , rEvent_key :: RKey
    , rEvent_modifiers :: Word32
      -- ^ Bitmask of RModifier.
    , rEvent_repeat :: CInt
      -- ^ R_TRUE when the key event comes from auto-repeat.
    , rEvent_codepoint :: Word32
    , rEvent_wheel_precise :: CInt
      -- ^ R_EVENT_MOUSE_WHEEL: R_TRUE when the wheel comes from a trackpad (or a
      -- mouse that scrolls smoothly). wheel_x, wheel_y are then small fractions of
      -- a line, a line being 48 logical units the fingers moved: what follows the
      -- fingers moves 48 units per line, and a canvas pans rather than zooms.
    } deriving (Eq, Show)

-- | The zeroed structure (what @REvent x = {0};@ is in C).
rEvent :: REvent
rEvent = REvent (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0)

instance Storable REvent where
    sizeOf _ = 72
    alignment _ = 4
    peek p = REvent
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 36
        <*> peekByteOff p 40
        <*> peekByteOff p 44
        <*> peekByteOff p 48
        <*> peekByteOff p 52
        <*> peekByteOff p 56
        <*> peekByteOff p 60
        <*> peekByteOff p 64
        <*> peekByteOff p 68
    poke p v = do
        pokeByteOff p 0 (rEvent_type v)
        pokeByteOff p 4 (rEvent_window v)
        pokeByteOff p 8 (rEvent_target v)
        pokeByteOff p 12 (rEvent_x v)
        pokeByteOff p 16 (rEvent_y v)
        pokeByteOff p 20 (rEvent_local_x v)
        pokeByteOff p 24 (rEvent_local_y v)
        pokeByteOff p 28 (rEvent_delta_x v)
        pokeByteOff p 32 (rEvent_delta_y v)
        pokeByteOff p 36 (rEvent_wheel_x v)
        pokeByteOff p 40 (rEvent_wheel_y v)
        pokeByteOff p 44 (rEvent_button v)
        pokeByteOff p 48 (rEvent_clicks v)
        pokeByteOff p 52 (rEvent_key v)
        pokeByteOff p 56 (rEvent_modifiers v)
        pokeByteOff p 60 (rEvent_repeat v)
        pokeByteOff p 64 (rEvent_codepoint v)
        pokeByteOff p 68 (rEvent_wheel_precise v)

-- | What a drop target receives. The files and the text are only known when
-- the drop happens (R_DROP_DROPPED), and are valid during the callback.
data RDropEvent = RDropEvent
    { rDropEvent_phase :: RDropPhase
    , rDropEvent_window :: Rid
    , rDropEvent_x :: CFloat
      -- ^ Pointer position in the window, and relative to the target widget.
    , rDropEvent_y :: CFloat
      -- ^ Pointer position in the window, and relative to the target widget.
    , rDropEvent_local_x :: CFloat
    , rDropEvent_local_y :: CFloat
    , rDropEvent_paths :: Ptr CString
      -- ^ Dropped files and folders, as UTF-8 paths.
    , rDropEvent_path_count :: CInt
    , rDropEvent_text :: CString
      -- ^ Dropped text when it is not files, or NULL. For a drag inside the application: its data.
    , rDropEvent_drag_type :: CString
      -- ^ Drag inside the application (Rdrag_begin): its type, else NULL. Set in every phase.
    , rDropEvent_drag_source :: Rid
      -- ^ Widget the drag started from, or R_INVALID_ID.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RDropEvent x = {0};@ is in C).
rDropEvent :: RDropEvent
rDropEvent = RDropEvent (0) (0) (0) (0) (0) (0) (nullPtr) (0) (nullPtr) (nullPtr) (0)

instance Storable RDropEvent where
    sizeOf _ = 64
    alignment _ = 8
    peek p = RDropEvent
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 32
        <*> peekByteOff p 40
        <*> peekByteOff p 48
        <*> peekByteOff p 56
    poke p v = do
        pokeByteOff p 0 (rDropEvent_phase v)
        pokeByteOff p 4 (rDropEvent_window v)
        pokeByteOff p 8 (rDropEvent_x v)
        pokeByteOff p 12 (rDropEvent_y v)
        pokeByteOff p 16 (rDropEvent_local_x v)
        pokeByteOff p 20 (rDropEvent_local_y v)
        pokeByteOff p 24 (rDropEvent_paths v)
        pokeByteOff p 32 (rDropEvent_path_count v)
        pokeByteOff p 40 (rDropEvent_text v)
        pokeByteOff p 48 (rDropEvent_drag_type v)
        pokeByteOff p 56 (rDropEvent_drag_source v)

-- | How the library treats fingers and pens (Rtouch_set_settings, Rwindow_set_touch_settings).
data RTouchSettings = RTouchSettings
    { rTouchSettings_mouse_emulation :: CInt
      -- ^ R_TRUE (default): one finger drives the widgets as the mouse does: a tap clicks, a drag drags.
    , rTouchSettings_slop :: CFloat
      -- ^ How far a finger moves (logical units) before a press becomes a drag or a scroll. Default 8.
    , rTouchSettings_long_press :: CFloat
      -- ^ Seconds a finger rests before the press is a right click (the context menu); 0 turns it off. Default 0.5.
    , rTouchSettings_inertia :: CInt
      -- ^ R_TRUE (default): flicked content keeps going and slows down.
    , rTouchSettings_deceleration :: CFloat
      -- ^ How fast it slows down, in logical units per second per second. Default 2400.
    , rTouchSettings_gestures :: CInt
      -- ^ R_TRUE (default): two fingers pinch to zoom and pan.
    , rTouchSettings_pen_mouse_emulation :: CInt
      -- ^ R_TRUE (default): the pen drives the widgets as the mouse does (its barrel button: the right button).
    , rTouchSettings_pressure_curve :: CFloat
      -- ^ The pressure given to the application is the one of the pen to this power: 1 (default) as it is, below 1 softer, above 1 harder.
    , rTouchSettings_pressure_threshold :: CFloat
      -- ^ Pressure (0..1, after the curve) the tip needs before it presses. Default 0.
    , rTouchSettings_palm_rejection :: CInt
      -- ^ R_TRUE (default): fingers are ignored while a pen is near the screen, and half a second after (the palm resting on it).
    , rTouchSettings_trackpad_gestures :: CInt
      -- ^ R_TRUE (default): the pinch and the rotation of a trackpad zoom what zooms, as two fingers on the screen do.
    , rTouchSettings_swipe_navigation :: CInt
      -- ^ R_TRUE (default): three or more fingers swiped across a trackpad go back or forward (the side buttons of a mouse).
    , rTouchSettings_swipe_distance :: CFloat
      -- ^ How far (logical units) the fingers of a swipe go across before it navigates. Default 120.
    , rTouchSettings_min_touch_size :: CFloat
      -- ^ Smallest height (logical units) of what a finger presses: buttons,
      -- fields, combo boxes, tabs and bars are at least this high, rows of
      -- lists, trees, tables and menus too, and so are check boxes, switches
      -- and sliders, whose box and handle grow to half of it. Whatever the
      -- theme or a widget asks for, 0 leaves the sizes as they are.
      -- Default 44 on iOS (Apple: 44 points), 48 on Android (Material: 48 dp),
      -- 0 elsewhere.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RTouchSettings x = {0};@ is in C).
rTouchSettings :: RTouchSettings
rTouchSettings = RTouchSettings (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0)

instance Storable RTouchSettings where
    sizeOf _ = 56
    alignment _ = 4
    peek p = RTouchSettings
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 36
        <*> peekByteOff p 40
        <*> peekByteOff p 44
        <*> peekByteOff p 48
        <*> peekByteOff p 52
    poke p v = do
        pokeByteOff p 0 (rTouchSettings_mouse_emulation v)
        pokeByteOff p 4 (rTouchSettings_slop v)
        pokeByteOff p 8 (rTouchSettings_long_press v)
        pokeByteOff p 12 (rTouchSettings_inertia v)
        pokeByteOff p 16 (rTouchSettings_deceleration v)
        pokeByteOff p 20 (rTouchSettings_gestures v)
        pokeByteOff p 24 (rTouchSettings_pen_mouse_emulation v)
        pokeByteOff p 28 (rTouchSettings_pressure_curve v)
        pokeByteOff p 32 (rTouchSettings_pressure_threshold v)
        pokeByteOff p 36 (rTouchSettings_palm_rejection v)
        pokeByteOff p 40 (rTouchSettings_trackpad_gestures v)
        pokeByteOff p 44 (rTouchSettings_swipe_navigation v)
        pokeByteOff p 48 (rTouchSettings_swipe_distance v)
        pokeByteOff p 52 (rTouchSettings_min_touch_size v)

data RTouchEvent = RTouchEvent
    { rTouchEvent_phase :: RTouchPhase
    , rTouchEvent_window :: Rid
    , rTouchEvent_target :: Rid
      -- ^ Widget the finger came down on.
    , rTouchEvent_id :: CInt
      -- ^ Number of the finger, the same from its down to its up.
    , rTouchEvent_x :: CFloat
      -- ^ Position in the window, and relative to the widget receiving the event.
    , rTouchEvent_y :: CFloat
      -- ^ Position in the window, and relative to the widget receiving the event.
    , rTouchEvent_local_x :: CFloat
    , rTouchEvent_local_y :: CFloat
    , rTouchEvent_pressure :: CFloat
      -- ^ 0..1; 1 when the screen does not tell.
    , rTouchEvent_width :: CFloat
      -- ^ Size of the contact, 0 when the screen does not tell.
    , rTouchEvent_height :: CFloat
      -- ^ Size of the contact, 0 when the screen does not tell.
    , rTouchEvent_count :: CInt
      -- ^ Fingers on the window, this one included (0 after the last up).
    , rTouchEvent_modifiers :: Word32
      -- ^ Bitmask of RModifier.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RTouchEvent x = {0};@ is in C).
rTouchEvent :: RTouchEvent
rTouchEvent = RTouchEvent (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0)

instance Storable RTouchEvent where
    sizeOf _ = 52
    alignment _ = 4
    peek p = RTouchEvent
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 36
        <*> peekByteOff p 40
        <*> peekByteOff p 44
        <*> peekByteOff p 48
    poke p v = do
        pokeByteOff p 0 (rTouchEvent_phase v)
        pokeByteOff p 4 (rTouchEvent_window v)
        pokeByteOff p 8 (rTouchEvent_target v)
        pokeByteOff p 12 (rTouchEvent_id v)
        pokeByteOff p 16 (rTouchEvent_x v)
        pokeByteOff p 20 (rTouchEvent_y v)
        pokeByteOff p 24 (rTouchEvent_local_x v)
        pokeByteOff p 28 (rTouchEvent_local_y v)
        pokeByteOff p 32 (rTouchEvent_pressure v)
        pokeByteOff p 36 (rTouchEvent_width v)
        pokeByteOff p 40 (rTouchEvent_height v)
        pokeByteOff p 44 (rTouchEvent_count v)
        pokeByteOff p 48 (rTouchEvent_modifiers v)

data RPenEvent = RPenEvent
    { rPenEvent_phase :: RPenPhase
    , rPenEvent_window :: Rid
    , rPenEvent_target :: Rid
      -- ^ Widget under the pen; during a stroke, the one it started on.
    , rPenEvent_x :: CFloat
    , rPenEvent_y :: CFloat
    , rPenEvent_local_x :: CFloat
    , rPenEvent_local_y :: CFloat
    , rPenEvent_pressure :: CFloat
      -- ^ 0..1, after the pressure curve; 0 while hovering.
    , rPenEvent_raw_pressure :: CFloat
      -- ^ As the pen gives it, 0..1.
    , rPenEvent_tilt_x :: CFloat
      -- ^ Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown.
    , rPenEvent_tilt_y :: CFloat
      -- ^ Tilt of the pen in degrees, -90..90, toward the right and toward the user; 0 when upright or unknown.
    , rPenEvent_rotation :: CFloat
      -- ^ Rotation around its axis in degrees, 0..360 (when the pen tells).
    , rPenEvent_eraser :: CInt
      -- ^ R_TRUE when the eraser end touches (or the eraser button is held).
    , rPenEvent_buttons :: Word32
      -- ^ Bitmask of RPenButton.
    , rPenEvent_modifiers :: Word32
    } deriving (Eq, Show)

-- | The zeroed structure (what @RPenEvent x = {0};@ is in C).
rPenEvent :: RPenEvent
rPenEvent = RPenEvent (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0)

instance Storable RPenEvent where
    sizeOf _ = 60
    alignment _ = 4
    peek p = RPenEvent
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 36
        <*> peekByteOff p 40
        <*> peekByteOff p 44
        <*> peekByteOff p 48
        <*> peekByteOff p 52
        <*> peekByteOff p 56
    poke p v = do
        pokeByteOff p 0 (rPenEvent_phase v)
        pokeByteOff p 4 (rPenEvent_window v)
        pokeByteOff p 8 (rPenEvent_target v)
        pokeByteOff p 12 (rPenEvent_x v)
        pokeByteOff p 16 (rPenEvent_y v)
        pokeByteOff p 20 (rPenEvent_local_x v)
        pokeByteOff p 24 (rPenEvent_local_y v)
        pokeByteOff p 28 (rPenEvent_pressure v)
        pokeByteOff p 32 (rPenEvent_raw_pressure v)
        pokeByteOff p 36 (rPenEvent_tilt_x v)
        pokeByteOff p 40 (rPenEvent_tilt_y v)
        pokeByteOff p 44 (rPenEvent_rotation v)
        pokeByteOff p 48 (rPenEvent_eraser v)
        pokeByteOff p 52 (rPenEvent_buttons v)
        pokeByteOff p 56 (rPenEvent_modifiers v)

data RGestureEvent = RGestureEvent
    { rGestureEvent_phase :: RGesturePhase
    , rGestureEvent_window :: Rid
    , rGestureEvent_target :: Rid
      -- ^ Widget under the center of the fingers when the gesture began.
    , rGestureEvent_x :: CFloat
      -- ^ Center of the fingers, in the window and relative to the widget receiving the event.
    , rGestureEvent_y :: CFloat
      -- ^ Center of the fingers, in the window and relative to the widget receiving the event.
    , rGestureEvent_local_x :: CFloat
    , rGestureEvent_local_y :: CFloat
    , rGestureEvent_scale :: CFloat
      -- ^ Distance between the fingers relative to when the gesture began (2 = twice as far apart).
    , rGestureEvent_scale_delta :: CFloat
      -- ^ The same since the previous event: what a zoom multiplies by.
    , rGestureEvent_pan_x :: CFloat
      -- ^ Movement of the center since the previous event.
    , rGestureEvent_pan_y :: CFloat
      -- ^ Movement of the center since the previous event.
    , rGestureEvent_rotation :: CFloat
      -- ^ Turn of the fingers since the gesture began, in degrees, clockwise.
    , rGestureEvent_kind :: RGestureKind
      -- ^ R_GESTURE_PINCH or R_GESTURE_SWIPE.
    , rGestureEvent_device :: RGestureDevice
      -- ^ R_GESTURE_DEVICE_TOUCHSCREEN or R_GESTURE_DEVICE_TRACKPAD.
    , rGestureEvent_fingers :: CInt
      -- ^ Fingers of the gesture (2 for a pinch, 3 or more for a swipe; 0 when the system does not tell).
    , rGestureEvent_total_x :: CFloat
      -- ^ Movement of the center since the gesture began.
    , rGestureEvent_total_y :: CFloat
      -- ^ Movement of the center since the gesture began.
    , rGestureEvent_rotation_delta :: CFloat
      -- ^ The same turn as `rotation`, since the previous event.
    , rGestureEvent_cancelled :: CInt
      -- ^ R_GESTURE_END: R_TRUE when the system took the gesture back (nothing must happen as for an end).
    } deriving (Eq, Show)

-- | The zeroed structure (what @RGestureEvent x = {0};@ is in C).
rGestureEvent :: RGestureEvent
rGestureEvent = RGestureEvent (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0)

instance Storable RGestureEvent where
    sizeOf _ = 76
    alignment _ = 4
    peek p = RGestureEvent
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 36
        <*> peekByteOff p 40
        <*> peekByteOff p 44
        <*> peekByteOff p 48
        <*> peekByteOff p 52
        <*> peekByteOff p 56
        <*> peekByteOff p 60
        <*> peekByteOff p 64
        <*> peekByteOff p 68
        <*> peekByteOff p 72
    poke p v = do
        pokeByteOff p 0 (rGestureEvent_phase v)
        pokeByteOff p 4 (rGestureEvent_window v)
        pokeByteOff p 8 (rGestureEvent_target v)
        pokeByteOff p 12 (rGestureEvent_x v)
        pokeByteOff p 16 (rGestureEvent_y v)
        pokeByteOff p 20 (rGestureEvent_local_x v)
        pokeByteOff p 24 (rGestureEvent_local_y v)
        pokeByteOff p 28 (rGestureEvent_scale v)
        pokeByteOff p 32 (rGestureEvent_scale_delta v)
        pokeByteOff p 36 (rGestureEvent_pan_x v)
        pokeByteOff p 40 (rGestureEvent_pan_y v)
        pokeByteOff p 44 (rGestureEvent_rotation v)
        pokeByteOff p 48 (rGestureEvent_kind v)
        pokeByteOff p 52 (rGestureEvent_device v)
        pokeByteOff p 56 (rGestureEvent_fingers v)
        pokeByteOff p 60 (rGestureEvent_total_x v)
        pokeByteOff p 64 (rGestureEvent_total_y v)
        pokeByteOff p 68 (rGestureEvent_rotation_delta v)
        pokeByteOff p 72 (rGestureEvent_cancelled v)

-- | How a PDF document is printed. Every field may be left to zero.
data RPdfPrintDesc = RPdfPrintDesc
    { rPdfPrintDesc_window :: Rid
      -- ^ Window the print dialog belongs to (0 or R_INVALID_ID: none).
    , rPdfPrintDesc_title :: CString
      -- ^ Name of the print job, shown in the queue of the printer. NULL: the title of the document or the name of the file.
    , rPdfPrintDesc_printer :: CString
      -- ^ Name of the printer, as the system knows it. NULL: the one chosen in the dialog, else the default printer.
    , rPdfPrintDesc_copies :: CInt
      -- ^ Copies to print (0: one); the dialog may change it.
    , rPdfPrintDesc_flags :: Word32
      -- ^ Bitmask of RPdfPrintFlags.
    , rPdfPrintDesc_output :: CString
      -- ^ Path of a file the job is written to instead of a printer. macOS: a
      -- PDF made by the print system; Windows: what the driver of the printer
      -- makes; elsewhere: the document itself.
    , rPdfPrintDesc_password :: CString
      -- ^ Password of a document protected by one.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RPdfPrintDesc x = {0};@ is in C).
rPdfPrintDesc :: RPdfPrintDesc
rPdfPrintDesc = RPdfPrintDesc (0) (nullPtr) (nullPtr) (0) (0) (nullPtr) (nullPtr)

instance Storable RPdfPrintDesc where
    sizeOf _ = 48
    alignment _ = 8
    peek p = RPdfPrintDesc
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 40
    poke p v = do
        pokeByteOff p 0 (rPdfPrintDesc_window v)
        pokeByteOff p 8 (rPdfPrintDesc_title v)
        pokeByteOff p 16 (rPdfPrintDesc_printer v)
        pokeByteOff p 24 (rPdfPrintDesc_copies v)
        pokeByteOff p 28 (rPdfPrintDesc_flags v)
        pokeByteOff p 32 (rPdfPrintDesc_output v)
        pokeByteOff p 40 (rPdfPrintDesc_password v)

-- | What a tile shows, filled by the application when the tile is drawn.
data RTileItem = RTileItem
    { rTileItem_text :: CString
      -- ^ Name under the icon (valid until the callback returns).
    , rTileItem_detail :: CString
      -- ^ Second line, dimmer, or NULL.
    , rTileItem_badge :: CString
      -- ^ Small text at the top right of the tile, or NULL.
    , rTileItem_icon :: Rid
      -- ^ Icon texture (R_INVALID_ID: none), the region of it and its tint (white by default; an SVG in currentColor is also tinted with the color of the name).
    , rTileItem_uv :: [CFloat]
    , rTileItem_tint :: [CFloat]
    , rTileItem_icon_radius :: CFloat
    , rTileItem_text_color :: [CFloat]
      -- ^ Color of the name; alpha 0 = the theme.
    , rTileItem_note :: CString
      -- ^ Layout="Rows": a third line under the detail, dimmer, or NULL.
    , rTileItem_detail_color :: [CFloat]
      -- ^ Color of the detail line; alpha 0 = the theme (dimmer than the name).
    } deriving (Eq, Show)

-- | The zeroed structure (what @RTileItem x = {0};@ is in C).
rTileItem :: RTileItem
rTileItem = RTileItem (nullPtr) (nullPtr) (nullPtr) (0) (replicate 4 0) (replicate 4 0) (0) (replicate 4 0) (nullPtr) (replicate 4 0)

instance Storable RTileItem where
    sizeOf _ = 104
    alignment _ = 8
    peek p = RTileItem
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekArray 4 (p `plusPtr` 28)
        <*> peekArray 4 (p `plusPtr` 44)
        <*> peekByteOff p 60
        <*> peekArray 4 (p `plusPtr` 64)
        <*> peekByteOff p 80
        <*> peekArray 4 (p `plusPtr` 88)
    poke p v = do
        pokeByteOff p 0 (rTileItem_text v)
        pokeByteOff p 8 (rTileItem_detail v)
        pokeByteOff p 16 (rTileItem_badge v)
        pokeByteOff p 24 (rTileItem_icon v)
        pokeArray (p `plusPtr` 28) (take 4 (rTileItem_uv v ++ repeat 0))
        pokeArray (p `plusPtr` 44) (take 4 (rTileItem_tint v ++ repeat 0))
        pokeByteOff p 60 (rTileItem_icon_radius v)
        pokeArray (p `plusPtr` 64) (take 4 (rTileItem_text_color v ++ repeat 0))
        pokeByteOff p 80 (rTileItem_note v)
        pokeArray (p `plusPtr` 88) (take 4 (rTileItem_detail_color v ++ repeat 0))

-- | A section of a tile view: its first tile, and what its header shows.
data RTileSection = RTileSection
    { rTileSection_first :: CInt
      -- ^ Index of the first tile of the section (read when the sections are given).
    , rTileSection_text :: CString
      -- ^ Title of the header (valid until the callback returns).
    , rTileSection_detail :: CString
      -- ^ Dimmer text after the title (a count...), or NULL.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RTileSection x = {0};@ is in C).
rTileSection :: RTileSection
rTileSection = RTileSection (0) (nullPtr) (nullPtr)

instance Storable RTileSection where
    sizeOf _ = 24
    alignment _ = 8
    peek p = RTileSection
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
    poke p v = do
        pokeByteOff p 0 (rTileSection_first v)
        pokeByteOff p 8 (rTileSection_text v)
        pokeByteOff p 16 (rTileSection_detail v)

-- | What the editor knows of a language. Every field but the name may be NULL.
-- Lists of words are separated by spaces.
data RLanguageDesc = RLanguageDesc
    { rLanguageDesc_name :: CString
      -- ^ "Rust". Compared without case.
    , rLanguageDesc_extensions :: CString
      -- ^ Extensions of its files, separated by ';': "rs".
    , rLanguageDesc_keywords :: CString
      -- ^ Words of the language itself: if, while, return...
    , rLanguageDesc_types :: CString
      -- ^ Names of types and of what is always there: int, String, print...
    , rLanguageDesc_constants :: CString
      -- ^ Values with a name: true, false, null...
    , rLanguageDesc_line_comment :: CString
      -- ^ What starts a comment that ends with its line: two slashes, a hash.
    , rLanguageDesc_block_comment_start :: CString
      -- ^ What opens and closes a comment that may span lines.
    , rLanguageDesc_block_comment_end :: CString
    , rLanguageDesc_string_quotes :: CString
      -- ^ Characters that open and close a text on one line: a double quote, a single quote.
    , rLanguageDesc_multiline_strings :: CString
      -- ^ Marks of the texts that span lines, separated by spaces: three double
      -- quotes, a backquote. When what closes such a text is not what opens it,
      -- write both around three dots: R"(...)" . Nothing is escaped in those.
    , rLanguageDesc_directive :: CString
      -- ^ What starts a line for the preprocessor: "#".
    , rLanguageDesc_annotation :: CString
      -- ^ What starts an annotation: "@" (@Override), or "#[" up to its closing bracket.
    , rLanguageDesc_flags :: Word32
      -- ^ Bitmask of RLanguageFlags.
    , rLanguageDesc_script_language :: CString
      -- ^ Markup with R_LANGUAGE_EMBEDS: the language of what is between
      -- <script> and </script> (the name of a language: "C", "Rust"...).
      -- NULL: JavaScript, as in HTML.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RLanguageDesc x = {0};@ is in C).
rLanguageDesc :: RLanguageDesc
rLanguageDesc = RLanguageDesc (nullPtr) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (0) (nullPtr)

instance Storable RLanguageDesc where
    sizeOf _ = 112
    alignment _ = 8
    peek p = RLanguageDesc
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
        <*> peekByteOff p 40
        <*> peekByteOff p 48
        <*> peekByteOff p 56
        <*> peekByteOff p 64
        <*> peekByteOff p 72
        <*> peekByteOff p 80
        <*> peekByteOff p 88
        <*> peekByteOff p 96
        <*> peekByteOff p 104
    poke p v = do
        pokeByteOff p 0 (rLanguageDesc_name v)
        pokeByteOff p 8 (rLanguageDesc_extensions v)
        pokeByteOff p 16 (rLanguageDesc_keywords v)
        pokeByteOff p 24 (rLanguageDesc_types v)
        pokeByteOff p 32 (rLanguageDesc_constants v)
        pokeByteOff p 40 (rLanguageDesc_line_comment v)
        pokeByteOff p 48 (rLanguageDesc_block_comment_start v)
        pokeByteOff p 56 (rLanguageDesc_block_comment_end v)
        pokeByteOff p 64 (rLanguageDesc_string_quotes v)
        pokeByteOff p 72 (rLanguageDesc_multiline_strings v)
        pokeByteOff p 80 (rLanguageDesc_directive v)
        pokeByteOff p 88 (rLanguageDesc_annotation v)
        pokeByteOff p 96 (rLanguageDesc_flags v)
        pokeByteOff p 104 (rLanguageDesc_script_language v)

-- | A task of the jump list of Windows (Rtaskbar_set_jump_list).
data RJumpTask = RJumpTask
    { rJumpTask_title :: CString
      -- ^ What the list shows.
    , rJumpTask_arguments :: CString
      -- ^ The command line given to the application when it is chosen: it is started again with these arguments.
    , rJumpTask_description :: CString
      -- ^ The tooltip; NULL: none.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RJumpTask x = {0};@ is in C).
rJumpTask :: RJumpTask
rJumpTask = RJumpTask (nullPtr) (nullPtr) (nullPtr)

instance Storable RJumpTask where
    sizeOf _ = 24
    alignment _ = 8
    peek p = RJumpTask
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
    poke p v = do
        pokeByteOff p 0 (rJumpTask_title v)
        pokeByteOff p 8 (rJumpTask_arguments v)
        pokeByteOff p 16 (rJumpTask_description v)

-- | A button of a notification.
data RNotificationAction = RNotificationAction
    { rNotificationAction_id :: CString
      -- ^ Given back to the callback ("reply", "snooze"); not empty, and not "default".
    , rNotificationAction_label :: CString
      -- ^ Shown to the user ("Reply").
    } deriving (Eq, Show)

-- | The zeroed structure (what @RNotificationAction x = {0};@ is in C).
rNotificationAction :: RNotificationAction
rNotificationAction = RNotificationAction (nullPtr) (nullPtr)

instance Storable RNotificationAction where
    sizeOf _ = 16
    alignment _ = 8
    peek p = RNotificationAction
        <$> peekByteOff p 0
        <*> peekByteOff p 8
    poke p v = do
        pokeByteOff p 0 (rNotificationAction_id v)
        pokeByteOff p 8 (rNotificationAction_label v)

-- | A notification for Rnotification_show_desc. `size` must be
-- sizeof(RNotificationDesc): the fields that later versions of Raven add
-- come after the others, and a smaller size tells Raven they were not
-- given. The other fields may be left to zero.
data RNotificationDesc = RNotificationDesc
    { rNotificationDesc_size :: Word32
      -- ^ sizeof(RNotificationDesc).
    , rNotificationDesc_tag :: CString
      -- ^ Names the notification: shown again with the same tag, it replaces the
      -- one still shown instead of adding another; Rnotification_close takes it
      -- away; the callback is given it. NULL or "": a tag of its own
      -- ("raven.1", "raven.2"...).
    , rNotificationDesc_title :: CString
    , rNotificationDesc_body :: CString
    , rNotificationDesc_urgency :: RNotificationUrgency
      -- ^ 0: R_NOTIFICATION_NORMAL.
    , rNotificationDesc_icon :: CString
      -- ^ An image file shown beside the text (PNG, JPEG, SVG...: what Raven reads), or NULL.
    , rNotificationDesc_actions :: Ptr RNotificationAction
      -- ^ Up to 3 buttons, or NULL.
    , rNotificationDesc_action_count :: CInt
    , rNotificationDesc_window :: Rid
      -- ^ The window brought back when the notification is clicked. R_INVALID_ID: the main window (the first one opened).
    } deriving (Eq, Show)

-- | The zeroed structure (what @RNotificationDesc x = {0};@ is in C).
rNotificationDesc :: RNotificationDesc
rNotificationDesc = RNotificationDesc (0) (nullPtr) (nullPtr) (nullPtr) (0) (nullPtr) (nullPtr) (0) (0)

instance Storable RNotificationDesc where
    sizeOf _ = 64
    alignment _ = 8
    peek p = RNotificationDesc
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
        <*> peekByteOff p 40
        <*> peekByteOff p 48
        <*> peekByteOff p 56
        <*> peekByteOff p 60
    poke p v = do
        pokeByteOff p 0 (rNotificationDesc_size v)
        pokeByteOff p 8 (rNotificationDesc_tag v)
        pokeByteOff p 16 (rNotificationDesc_title v)
        pokeByteOff p 24 (rNotificationDesc_body v)
        pokeByteOff p 32 (rNotificationDesc_urgency v)
        pokeByteOff p 40 (rNotificationDesc_icon v)
        pokeByteOff p 48 (rNotificationDesc_actions v)
        pokeByteOff p 56 (rNotificationDesc_action_count v)
        pokeByteOff p 60 (rNotificationDesc_window v)

-- | A kind of file in a file dialog.
data RFileFilter = RFileFilter
    { rFileFilter_name :: CString
      -- ^ Shown to the user: "Images".
    , rFileFilter_patterns :: CString
      -- ^ Patterns separated by ';': "*.png;*.jpg". "*" matches everything.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RFileFilter x = {0};@ is in C).
rFileFilter :: RFileFilter
rFileFilter = RFileFilter (nullPtr) (nullPtr)

instance Storable RFileFilter where
    sizeOf _ = 16
    alignment _ = 8
    peek p = RFileFilter
        <$> peekByteOff p 0
        <*> peekByteOff p 8
    poke p v = do
        pokeByteOff p 0 (rFileFilter_name v)
        pokeByteOff p 8 (rFileFilter_patterns v)

-- | Every field may be left to zero.
data RFileDialogDesc = RFileDialogDesc
    { rFileDialogDesc_parent :: Rid
      -- ^ Window the dialog belongs to. R_INVALID_ID: none (a window is opened when Raven needs one).
    , rFileDialogDesc_title :: CString
      -- ^ NULL: "Open", "Save as"...
    , rFileDialogDesc_directory :: CString
      -- ^ Folder shown first. NULL: the one of the previous dialog, else the home of the user.
    , rFileDialogDesc_file_name :: CString
      -- ^ Name proposed to the user (save dialogs).
    , rFileDialogDesc_filters :: Ptr RFileFilter
    , rFileDialogDesc_filter_count :: CInt
    , rFileDialogDesc_default_extension :: CString
      -- ^ Save dialogs: added to a name typed without extension ("xml").
    , rFileDialogDesc_flags :: Word32
      -- ^ Bitmask of RFileDialogFlags.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RFileDialogDesc x = {0};@ is in C).
rFileDialogDesc :: RFileDialogDesc
rFileDialogDesc = RFileDialogDesc (0) (nullPtr) (nullPtr) (nullPtr) (nullPtr) (0) (nullPtr) (0)

instance Storable RFileDialogDesc where
    sizeOf _ = 64
    alignment _ = 8
    peek p = RFileDialogDesc
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
        <*> peekByteOff p 40
        <*> peekByteOff p 48
        <*> peekByteOff p 56
    poke p v = do
        pokeByteOff p 0 (rFileDialogDesc_parent v)
        pokeByteOff p 8 (rFileDialogDesc_title v)
        pokeByteOff p 16 (rFileDialogDesc_directory v)
        pokeByteOff p 24 (rFileDialogDesc_file_name v)
        pokeByteOff p 32 (rFileDialogDesc_filters v)
        pokeByteOff p 40 (rFileDialogDesc_filter_count v)
        pokeByteOff p 48 (rFileDialogDesc_default_extension v)
        pokeByteOff p 56 (rFileDialogDesc_flags v)

-- | A file given by a service of the device. Valid during the callback only: copy what you keep.
data RPickedFile = RPickedFile
    { rPickedFile_path :: CString
      -- ^ A path Raven and the C library can read (Rfile_read, textures, fonts,
      -- fopen). On iOS and Android a copy in the cache of the application.
      -- NULL for Rfile_save_async on iOS and Android: the file went where the
      -- user chose, which the application cannot write to again.
    , rPickedFile_name :: CString
      -- ^ The name the user saw ("IMG_0042.JPG"), to show.
    , rPickedFile_mime_type :: CString
      -- ^ The MIME type when the system tells ("image/jpeg"), or NULL.
    , rPickedFile_size :: Word64
      -- ^ Bytes.
    , rPickedFile_width :: CInt
      -- ^ Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0.
    , rPickedFile_height :: CInt
      -- ^ Pixels of a photo (Rcamera_take_photo, Rphoto_pick) when known, else 0.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RPickedFile x = {0};@ is in C).
rPickedFile :: RPickedFile
rPickedFile = RPickedFile (nullPtr) (nullPtr) (nullPtr) (0) (0) (0)

instance Storable RPickedFile where
    sizeOf _ = 40
    alignment _ = 8
    peek p = RPickedFile
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
        <*> peekByteOff p 36
    poke p v = do
        pokeByteOff p 0 (rPickedFile_path v)
        pokeByteOff p 8 (rPickedFile_name v)
        pokeByteOff p 16 (rPickedFile_mime_type v)
        pokeByteOff p 24 (rPickedFile_size v)
        pokeByteOff p 32 (rPickedFile_width v)
        pokeByteOff p 36 (rPickedFile_height v)

-- | What a share sheet offers to the other applications (Rshare_show). Every field may be left to zero, but not all of them.
data RShareDesc = RShareDesc
    { rShareDesc_text :: CString
      -- ^ Text, or a link ("https://..."). May be NULL.
    , rShareDesc_path :: CString
      -- ^ A file to send (a path Raven can read), or NULL.
    , rShareDesc_mime_type :: CString
      -- ^ Its MIME type ("image/png"); NULL: guessed from its extension.
    , rShareDesc_title :: CString
      -- ^ The title of the sheet, where the system shows one (Android's chooser). May be NULL.
    , rShareDesc_anchor :: Rid
      -- ^ The widget the sheet points at on a tablet (the button that shares). 0 or R_INVALID_ID: the middle of the window.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RShareDesc x = {0};@ is in C).
rShareDesc :: RShareDesc
rShareDesc = RShareDesc (nullPtr) (nullPtr) (nullPtr) (nullPtr) (0)

instance Storable RShareDesc where
    sizeOf _ = 40
    alignment _ = 8
    peek p = RShareDesc
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
    poke p v = do
        pokeByteOff p 0 (rShareDesc_text v)
        pokeByteOff p 8 (rShareDesc_path v)
        pokeByteOff p 16 (rShareDesc_mime_type v)
        pokeByteOff p 24 (rShareDesc_title v)
        pokeByteOff p 32 (rShareDesc_anchor v)

-- | Passed to the draw callback of a viewport. Sizes are in pixels.
data RViewportDrawInfo = RViewportDrawInfo
    { rViewportDrawInfo_backend :: RBackend
    , rViewportDrawInfo_viewport :: Rid
    , rViewportDrawInfo_window :: Rid
    , rViewportDrawInfo_x :: CInt
      -- ^ Area of the viewport in the window framebuffer.
    , rViewportDrawInfo_y :: CInt
      -- ^ Area of the viewport in the window framebuffer.
    , rViewportDrawInfo_width :: CInt
      -- ^ Area of the viewport in the window framebuffer.
    , rViewportDrawInfo_height :: CInt
      -- ^ Area of the viewport in the window framebuffer.
    , rViewportDrawInfo_clip_x :: CInt
      -- ^ Visible part of that area. Already set as the scissor rectangle.
    , rViewportDrawInfo_clip_y :: CInt
      -- ^ Visible part of that area. Already set as the scissor rectangle.
    , rViewportDrawInfo_clip_width :: CInt
      -- ^ Visible part of that area. Already set as the scissor rectangle.
    , rViewportDrawInfo_clip_height :: CInt
      -- ^ Visible part of that area. Already set as the scissor rectangle.
    , rViewportDrawInfo_framebuffer_width :: CInt
    , rViewportDrawInfo_framebuffer_height :: CInt
    , rViewportDrawInfo_frame_index :: Word64
    , rViewportDrawInfo_command_buffer :: Ptr ()
      -- ^ Vulkan: VkCommandBuffer being recorded, inside the render pass.
    , rViewportDrawInfo_render_pass :: Ptr ()
      -- ^ Vulkan: VkRenderPass in use (one color attachment, no depth).
    , rViewportDrawInfo_color_format :: Word32
      -- ^ Vulkan: VkFormat of the color attachment; Metal: MTLPixelFormat.
    , rViewportDrawInfo_metal_encoder :: Ptr ()
      -- ^ Metal: id<MTLRenderCommandEncoder> of the frame, inside its render pass (do not end it).
    , rViewportDrawInfo_metal_command_buffer :: Ptr ()
      -- ^ Metal: id<MTLCommandBuffer> the encoder belongs to.
    , rViewportDrawInfo_metal_device :: Ptr ()
      -- ^ Metal: id<MTLDevice> of the backend, to make pipeline states that match color_format.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RViewportDrawInfo x = {0};@ is in C).
rViewportDrawInfo :: RViewportDrawInfo
rViewportDrawInfo = RViewportDrawInfo (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (0) (nullPtr) (nullPtr) (0) (nullPtr) (nullPtr) (nullPtr)

instance Storable RViewportDrawInfo where
    sizeOf _ = 112
    alignment _ = 8
    peek p = RViewportDrawInfo
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 28
        <*> peekByteOff p 32
        <*> peekByteOff p 36
        <*> peekByteOff p 40
        <*> peekByteOff p 44
        <*> peekByteOff p 48
        <*> peekByteOff p 56
        <*> peekByteOff p 64
        <*> peekByteOff p 72
        <*> peekByteOff p 80
        <*> peekByteOff p 88
        <*> peekByteOff p 96
        <*> peekByteOff p 104
    poke p v = do
        pokeByteOff p 0 (rViewportDrawInfo_backend v)
        pokeByteOff p 4 (rViewportDrawInfo_viewport v)
        pokeByteOff p 8 (rViewportDrawInfo_window v)
        pokeByteOff p 12 (rViewportDrawInfo_x v)
        pokeByteOff p 16 (rViewportDrawInfo_y v)
        pokeByteOff p 20 (rViewportDrawInfo_width v)
        pokeByteOff p 24 (rViewportDrawInfo_height v)
        pokeByteOff p 28 (rViewportDrawInfo_clip_x v)
        pokeByteOff p 32 (rViewportDrawInfo_clip_y v)
        pokeByteOff p 36 (rViewportDrawInfo_clip_width v)
        pokeByteOff p 40 (rViewportDrawInfo_clip_height v)
        pokeByteOff p 44 (rViewportDrawInfo_framebuffer_width v)
        pokeByteOff p 48 (rViewportDrawInfo_framebuffer_height v)
        pokeByteOff p 56 (rViewportDrawInfo_frame_index v)
        pokeByteOff p 64 (rViewportDrawInfo_command_buffer v)
        pokeByteOff p 72 (rViewportDrawInfo_render_pass v)
        pokeByteOff p 80 (rViewportDrawInfo_color_format v)
        pokeByteOff p 88 (rViewportDrawInfo_metal_encoder v)
        pokeByteOff p 96 (rViewportDrawInfo_metal_command_buffer v)
        pokeByteOff p 104 (rViewportDrawInfo_metal_device v)

-- | State of one animated value. Zero-initialize it and keep it with the widget.
data RSpring = RSpring
    { rSpring_value :: CFloat
    , rSpring_velocity :: CFloat
    , rSpring_started :: CInt
    } deriving (Eq, Show)

-- | The zeroed structure (what @RSpring x = {0};@ is in C).
rSpring :: RSpring
rSpring = RSpring (0) (0) (0)

instance Storable RSpring where
    sizeOf _ = 12
    alignment _ = 4
    peek p = RSpring
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
    poke p v = do
        pokeByteOff p 0 (rSpring_value v)
        pokeByteOff p 4 (rSpring_velocity v)
        pokeByteOff p 8 (rSpring_started v)

-- | How an effect is drawn. Start from Rshader_look_init.
data RShaderLook = RShaderLook
    { rShaderLook_color :: [CFloat]
      -- ^ First and second color, 0..1, straight alpha.
    , rShaderLook_color2 :: [CFloat]
    , rShaderLook_params :: [CFloat]
      -- ^ Four numbers the effect reads as fx.params (their meaning is the effect's).
    , rShaderLook_radius :: CFloat
      -- ^ Radius of the corners, in logical units.
    , rShaderLook_texture :: Rid
      -- ^ Texture the effect reads with raven_texture(), or R_INVALID_ID.
    , rShaderLook_animate :: CInt
      -- ^ -1: animated when the shader is (R_SHADER_ANIMATED); R_TRUE / R_FALSE forces it.
    , rShaderLook_pointer :: CInt
      -- ^ R_TRUE (the default): the effect knows where the pointer is (fx.pointer, fx.hover, fx.press).
    , rShaderLook_hover :: CFloat
      -- ^ How much the pointer is over it and how much it is pressed, 0..1, as
      -- the effect reads them (fx.hover, fx.press). -1 (the default): 1 while
      -- the pointer is in the rectangle, and while the left button is down
      -- there; a Border eases them itself. The rectangle is clipped to the
      -- visible painting area; overlaid siblings do not interrupt its hover.
    , rShaderLook_press :: CFloat
    } deriving (Eq, Show)

-- | The zeroed structure (what @RShaderLook x = {0};@ is in C).
rShaderLook :: RShaderLook
rShaderLook = RShaderLook (replicate 4 0) (replicate 4 0) (replicate 4 0) (0) (0) (0) (0) (0) (0)

instance Storable RShaderLook where
    sizeOf _ = 72
    alignment _ = 4
    peek p = RShaderLook
        <$> peekArray 4 (p `plusPtr` 0)
        <*> peekArray 4 (p `plusPtr` 16)
        <*> peekArray 4 (p `plusPtr` 32)
        <*> peekByteOff p 48
        <*> peekByteOff p 52
        <*> peekByteOff p 56
        <*> peekByteOff p 60
        <*> peekByteOff p 64
        <*> peekByteOff p 68
    poke p v = do
        pokeArray (p `plusPtr` 0) (take 4 (rShaderLook_color v ++ repeat 0))
        pokeArray (p `plusPtr` 16) (take 4 (rShaderLook_color2 v ++ repeat 0))
        pokeArray (p `plusPtr` 32) (take 4 (rShaderLook_params v ++ repeat 0))
        pokeByteOff p 48 (rShaderLook_radius v)
        pokeByteOff p 52 (rShaderLook_texture v)
        pokeByteOff p 56 (rShaderLook_animate v)
        pokeByteOff p 60 (rShaderLook_pointer v)
        pokeByteOff p 64 (rShaderLook_hover v)
        pokeByteOff p 68 (rShaderLook_press v)

-- | Where and why a text could not be read (Rxml_document_parse).
data RXmlError = RXmlError
    { rXmlError_line :: CInt
      -- ^ Both start at 1.
    , rXmlError_column :: CInt
    , rXmlError_message :: [CChar]
    } deriving (Eq, Show)

-- | The zeroed structure (what @RXmlError x = {0};@ is in C).
rXmlError :: RXmlError
rXmlError = RXmlError (0) (0) (replicate 160 0)

instance Storable RXmlError where
    sizeOf _ = 168
    alignment _ = 4
    peek p = RXmlError
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekArray 160 (p `plusPtr` 8)
    poke p v = do
        pokeByteOff p 0 (rXmlError_line v)
        pokeByteOff p 4 (rXmlError_column v)
        pokeArray (p `plusPtr` 8) (take 160 (rXmlError_message v ++ repeat 0))

-- | One attribute of a tag (Rxml_get_attribute_info). The strings belong to the library.
data RXmlAttributeInfo = RXmlAttributeInfo
    { rXmlAttributeInfo_name :: CString
    , rXmlAttributeInfo_type :: RXmlValueType
    , rXmlAttributeInfo_choices :: CString
      -- ^ R_XML_CHOICE: the words, separated by '|'. NULL otherwise.
    , rXmlAttributeInfo_group :: CString
      -- ^ What it belongs to: the tag itself ("Button"), "Widget" for what every widget has, "Slot" for the place in the parent.
    , rXmlAttributeInfo_description :: CString
      -- ^ One line saying what it does.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RXmlAttributeInfo x = {0};@ is in C).
rXmlAttributeInfo :: RXmlAttributeInfo
rXmlAttributeInfo = RXmlAttributeInfo (nullPtr) (0) (nullPtr) (nullPtr) (nullPtr)

instance Storable RXmlAttributeInfo where
    sizeOf _ = 40
    alignment _ = 8
    peek p = RXmlAttributeInfo
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
    poke p v = do
        pokeByteOff p 0 (rXmlAttributeInfo_name v)
        pokeByteOff p 8 (rXmlAttributeInfo_type v)
        pokeByteOff p 16 (rXmlAttributeInfo_choices v)
        pokeByteOff p 24 (rXmlAttributeInfo_group v)
        pokeByteOff p 32 (rXmlAttributeInfo_description v)

-- | What the system asks for.
data RAccessibilitySettings = RAccessibilitySettings
    { rAccessibilitySettings_text_scale :: CFloat
      -- ^ Size of the texts asked by the user (1 = normal).
    , rAccessibilitySettings_high_contrast :: CInt
    , rAccessibilitySettings_reduce_motion :: CInt
    , rAccessibilitySettings_screen_reader :: CInt
      -- ^ R_TRUE when a screen reader is running.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RAccessibilitySettings x = {0};@ is in C).
rAccessibilitySettings :: RAccessibilitySettings
rAccessibilitySettings = RAccessibilitySettings (0) (0) (0) (0)

instance Storable RAccessibilitySettings where
    sizeOf _ = 16
    alignment _ = 4
    peek p = RAccessibilitySettings
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
    poke p v = do
        pokeByteOff p 0 (rAccessibilitySettings_text_scale v)
        pokeByteOff p 4 (rAccessibilitySettings_high_contrast v)
        pokeByteOff p 8 (rAccessibilitySettings_reduce_motion v)
        pokeByteOff p 12 (rAccessibilitySettings_screen_reader v)

-- | A request of a service of the device, valid during the call only. Fields that do not concern the service are zero.
data RHostServiceRequest = RHostServiceRequest
    { rHostServiceRequest_id :: Word32
      -- ^ Given back to Rhost_service_complete.
    , rHostServiceRequest_service :: RHostService
    , rHostServiceRequest_window :: Rid
      -- ^ The window it is for (R_INVALID_ID: none).
    , rHostServiceRequest_anchor_x :: CFloat
      -- ^ What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    , rHostServiceRequest_anchor_y :: CFloat
      -- ^ What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    , rHostServiceRequest_anchor_width :: CFloat
      -- ^ What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    , rHostServiceRequest_anchor_height :: CFloat
      -- ^ What it points at (a share sheet on a tablet), in pixels of the window; width 0: the middle of the window.
    , rHostServiceRequest_title :: CString
    , rHostServiceRequest_filters :: Ptr RFileFilter
    , rHostServiceRequest_filter_count :: CInt
    , rHostServiceRequest_flags :: Word32
      -- ^ Bitmask of RFileDialogFlags.
    , rHostServiceRequest_file_name :: CString
    , rHostServiceRequest_default_extension :: CString
    , rHostServiceRequest_data :: Ptr ()
    , rHostServiceRequest_size :: CSize
    , rHostServiceRequest_path :: CString
    , rHostServiceRequest_max_count :: CInt
    , rHostServiceRequest_text :: CString
    , rHostServiceRequest_mime_type :: CString
    , rHostServiceRequest_share_title :: CString
    } deriving (Eq, Show)

-- | The zeroed structure (what @RHostServiceRequest x = {0};@ is in C).
rHostServiceRequest :: RHostServiceRequest
rHostServiceRequest = RHostServiceRequest (0) (0) (0) (0) (0) (0) (0) (nullPtr) (nullPtr) (0) (0) (nullPtr) (nullPtr) (nullPtr) (0) (nullPtr) (0) (nullPtr) (nullPtr) (nullPtr)

instance Storable RHostServiceRequest where
    sizeOf _ = 128
    alignment _ = 8
    peek p = RHostServiceRequest
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 20
        <*> peekByteOff p 24
        <*> peekByteOff p 32
        <*> peekByteOff p 40
        <*> peekByteOff p 48
        <*> peekByteOff p 52
        <*> peekByteOff p 56
        <*> peekByteOff p 64
        <*> peekByteOff p 72
        <*> peekByteOff p 80
        <*> peekByteOff p 88
        <*> peekByteOff p 96
        <*> peekByteOff p 104
        <*> peekByteOff p 112
        <*> peekByteOff p 120
    poke p v = do
        pokeByteOff p 0 (rHostServiceRequest_id v)
        pokeByteOff p 4 (rHostServiceRequest_service v)
        pokeByteOff p 8 (rHostServiceRequest_window v)
        pokeByteOff p 12 (rHostServiceRequest_anchor_x v)
        pokeByteOff p 16 (rHostServiceRequest_anchor_y v)
        pokeByteOff p 20 (rHostServiceRequest_anchor_width v)
        pokeByteOff p 24 (rHostServiceRequest_anchor_height v)
        pokeByteOff p 32 (rHostServiceRequest_title v)
        pokeByteOff p 40 (rHostServiceRequest_filters v)
        pokeByteOff p 48 (rHostServiceRequest_filter_count v)
        pokeByteOff p 52 (rHostServiceRequest_flags v)
        pokeByteOff p 56 (rHostServiceRequest_file_name v)
        pokeByteOff p 64 (rHostServiceRequest_default_extension v)
        pokeByteOff p 72 (rHostServiceRequest_data v)
        pokeByteOff p 80 (rHostServiceRequest_size v)
        pokeByteOff p 88 (rHostServiceRequest_path v)
        pokeByteOff p 96 (rHostServiceRequest_max_count v)
        pokeByteOff p 104 (rHostServiceRequest_text v)
        pokeByteOff p 112 (rHostServiceRequest_mime_type v)
        pokeByteOff p 120 (rHostServiceRequest_share_title v)

data RHostPlatformDesc = RHostPlatformDesc
    { rHostPlatformDesc_set_cursor :: FunPtr ()
      -- ^ The pointer over `window` should look like `cursor`. May be NULL.
    , rHostPlatformDesc_clipboard_set :: FunPtr ()
      -- ^ Copies UTF-8 text to the clipboard of the application. NULL: the clipboard stays in the process.
    , rHostPlatformDesc_clipboard_get :: FunPtr ()
      -- ^ The clipboard text, valid until the next call, or NULL. NULL: the clipboard stays in the process.
    , rHostPlatformDesc_wake :: FunPtr ()
      -- ^ Raven has work to do (a timer, a posted task, a redraw): produce a frame soon. Thread-safe. May be NULL.
    , rHostPlatformDesc_user_data :: Ptr ()
    , rHostPlatformDesc_permission_status :: FunPtr ()
      -- ^ An RPermissionStatus, without asking. NULL: as on desktops (notifications granted, the rest unsupported).
    , rHostPlatformDesc_permission_request :: FunPtr ()
      -- ^ Ask the user (the status is not asked or denied); answer with Rhost_permission_answer.
    , rHostPlatformDesc_service_request :: FunPtr ()
      -- ^ A picker, the camera, a save or a share sheet; answer with Rhost_service_complete. NULL: the file dialogs of Raven, nothing else.
    , rHostPlatformDesc_has_camera :: CInt
      -- ^ R_TRUE: there is a camera (Rcamera_is_available) for R_HOST_SERVICE_TAKE_PHOTO.
    , rHostPlatformDesc_open_url :: FunPtr ()
      -- ^ Ropen_url. Returns R_FALSE when it could not. NULL: as on desktops (`open`, `xdg-open`...).
    , rHostPlatformDesc_haptic :: FunPtr ()
      -- ^ Rhaptic_play: an RHaptic. Returns R_TRUE when played.
    , rHostPlatformDesc_download :: FunPtr ()
      -- ^ Downloads an http(s) URL (images from a URL): returns its content in a
      -- buffer from Rmemory_alloc and its size, or NULL. Called on worker
      -- threads, several at a time, and may block. NULL: as on desktops.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RHostPlatformDesc x = {0};@ is in C).
rHostPlatformDesc :: RHostPlatformDesc
rHostPlatformDesc = RHostPlatformDesc (nullFunPtr) (nullFunPtr) (nullFunPtr) (nullFunPtr) (nullPtr) (nullFunPtr) (nullFunPtr) (nullFunPtr) (0) (nullFunPtr) (nullFunPtr) (nullFunPtr)

instance Storable RHostPlatformDesc where
    sizeOf _ = 96
    alignment _ = 8
    peek p = RHostPlatformDesc
        <$> peekByteOff p 0
        <*> peekByteOff p 8
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
        <*> peekByteOff p 40
        <*> peekByteOff p 48
        <*> peekByteOff p 56
        <*> peekByteOff p 64
        <*> peekByteOff p 72
        <*> peekByteOff p 80
        <*> peekByteOff p 88
    poke p v = do
        pokeByteOff p 0 (rHostPlatformDesc_set_cursor v)
        pokeByteOff p 8 (rHostPlatformDesc_clipboard_set v)
        pokeByteOff p 16 (rHostPlatformDesc_clipboard_get v)
        pokeByteOff p 24 (rHostPlatformDesc_wake v)
        pokeByteOff p 32 (rHostPlatformDesc_user_data v)
        pokeByteOff p 40 (rHostPlatformDesc_permission_status v)
        pokeByteOff p 48 (rHostPlatformDesc_permission_request v)
        pokeByteOff p 56 (rHostPlatformDesc_service_request v)
        pokeByteOff p 64 (rHostPlatformDesc_has_camera v)
        pokeByteOff p 72 (rHostPlatformDesc_open_url v)
        pokeByteOff p 80 (rHostPlatformDesc_haptic v)
        pokeByteOff p 88 (rHostPlatformDesc_download v)

-- | How Rtest_expect_golden compares. NULL options: a tolerance of 2 per channel and no different pixel.
data RGoldenOptions = RGoldenOptions
    { rGoldenOptions_channel_tolerance :: CInt
      -- ^ Largest difference on one channel (0..255) for which two pixels are still the same.
    , rGoldenOptions_max_diff_ratio :: CFloat
      -- ^ Share of the pixels (0..1) that may differ while the images still match.
    , rGoldenOptions_per_platform :: CInt
      -- ^ R_TRUE: the golden of this OS and backend, "button.png" read as "button.macos-metal.png" (Rtest_get_platform_tag).
    , rGoldenOptions_output_directory :: CString
      -- ^ Folder of the .actual.png and .diff.png written on a mismatch. NULL: beside the golden.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RGoldenOptions x = {0};@ is in C).
rGoldenOptions :: RGoldenOptions
rGoldenOptions = RGoldenOptions (0) (0) (0) (nullPtr)

instance Storable RGoldenOptions where
    sizeOf _ = 24
    alignment _ = 8
    peek p = RGoldenOptions
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 16
    poke p v = do
        pokeByteOff p 0 (rGoldenOptions_channel_tolerance v)
        pokeByteOff p 4 (rGoldenOptions_max_diff_ratio v)
        pokeByteOff p 8 (rGoldenOptions_per_platform v)
        pokeByteOff p 16 (rGoldenOptions_output_directory v)

-- | What Rtest_expect_golden found.
data RGoldenResult = RGoldenResult
    { rGoldenResult_status :: RGoldenStatus
    , rGoldenResult_width :: CInt
      -- ^ Size of the capture, in pixels.
    , rGoldenResult_height :: CInt
      -- ^ Size of the capture, in pixels.
    , rGoldenResult_differing_pixels :: CInt
      -- ^ Pixels farther from the golden than the tolerance.
    , rGoldenResult_max_channel_difference :: CInt
      -- ^ Largest difference found on one channel (0..255).
    , rGoldenResult_golden_path :: CString
      -- ^ The golden that was read or written (with the platform tag). Valid until the next call.
    , rGoldenResult_message :: CString
      -- ^ One line that says what happened, for the log of the test. Valid until the next call.
    } deriving (Eq, Show)

-- | The zeroed structure (what @RGoldenResult x = {0};@ is in C).
rGoldenResult :: RGoldenResult
rGoldenResult = RGoldenResult (0) (0) (0) (0) (0) (nullPtr) (nullPtr)

instance Storable RGoldenResult where
    sizeOf _ = 40
    alignment _ = 8
    peek p = RGoldenResult
        <$> peekByteOff p 0
        <*> peekByteOff p 4
        <*> peekByteOff p 8
        <*> peekByteOff p 12
        <*> peekByteOff p 16
        <*> peekByteOff p 24
        <*> peekByteOff p 32
    poke p v = do
        pokeByteOff p 0 (rGoldenResult_status v)
        pokeByteOff p 4 (rGoldenResult_width v)
        pokeByteOff p 8 (rGoldenResult_height v)
        pokeByteOff p 12 (rGoldenResult_differing_pixels v)
        pokeByteOff p 16 (rGoldenResult_max_channel_difference v)
        pokeByteOff p 24 (rGoldenResult_golden_path v)
        pokeByteOff p 32 (rGoldenResult_message v)

-- | Starts the library with default settings on the given backend.
-- The calling thread becomes the UI thread.
-- Returns: R_TRUE on success. On failure, see Rerror_get_last.
foreign import ccall safe "Rinit" rinit :: RBackend -> IO CInt

-- | Starts the library with explicit settings.
-- desc Settings, or NULL for the defaults.
foreign import ccall safe "Rinit_ex" rinit_ex :: Ptr RInitDesc -> IO CInt

-- | Destroys every window, widget and resource, stops the worker and
-- render threads and releases the backend.
foreign import ccall safe "Rshutdown" rshutdown :: IO ()

foreign import ccall safe "Ris_initialized" ris_initialized :: IO CInt

-- | Returns: The library version, e.g. "0.1.0".
foreign import ccall safe "Rget_version" rget_version :: IO CString

-- | Replaces the allocator of Raven with the functions of the
-- application (an engine allocator, a tracker...). NULL selects the
-- allocator of Raven again. Must be called before Rinit, and before any
-- other function that allocates. The functions are called from several
-- threads; alloc must return memory aligned for any type (16 bytes).
foreign import ccall safe "Rset_allocator" rset_allocator :: Ptr RAllocator -> IO ()

-- | Returns: An allocator that forwards to malloc, realloc and free of the C
-- runtime: Rset_allocator(Rallocator_get_system()) is how memory tools
-- that follow malloc (Valgrind, heap profilers) see the blocks of Raven.
-- The environment variable RAVEN_ALLOCATOR=system does the same without
-- recompiling, and it is the default in a build with AddressSanitizer.
foreign import ccall safe "Rallocator_get_system" rallocator_get_system :: IO (Ptr RAllocator)

-- | Memory from the allocator of Raven (or from the one given to
-- Rset_allocator), for the application: custom widgets, pixel buffers.
-- Aligned on 16 bytes. Never returns NULL: running out of memory is a
-- fatal error. Thread-safe.
foreign import ccall safe "Rmemory_alloc" rmemory_alloc :: CSize -> IO (Ptr ())

-- | Resizes a block, keeping its content. A NULL block is allocated. Thread-safe.
foreign import ccall safe "Rmemory_realloc" rmemory_realloc :: Ptr () -> CSize -> IO (Ptr ())

-- | Frees a block. NULL is ignored. Thread-safe.
foreign import ccall safe "Rmemory_free" rmemory_free :: Ptr () -> IO ()

-- | What the library holds right now. Thread-safe.
foreign import ccall safe "Rmemory_get_stats" rmemory_get_stats :: Ptr RMemoryStats -> IO ()

-- | Walks the whole heap of Raven and verifies its structure.
-- Returns: R_FALSE when it is corrupted (a buffer overrun wrote over a block
-- header). Slow: for tests and for hunting a bug. Thread-safe.
foreign import ccall safe "Rmemory_check" rmemory_check :: IO CInt

-- | Returns to the OS the regions of the heap that hold nothing. Thread-safe.
foreign import ccall safe "Rmemory_trim" rmemory_trim :: IO ()

-- | Produces one frame: processes the pending OS events without
-- waiting, runs the posted tasks and the timers, then lays out, paints and
-- submits every window that changed. A window in which nothing changed is
-- not drawn again, so the call is cheap when the UI is idle.
-- Returns: R_FALSE once Rquit was called or the last window is closed.
foreign import ccall safe "Rdraw_frame" rdraw_frame :: IO CInt

-- | Same as Rdraw_frame, but first sleeps until there is something to
-- do: an OS event, a posted task, a timer, an animation, a pending redraw.
-- timeout_seconds Longest sleep. Negative sleeps without limit, 0
-- does not sleep.
foreign import ccall safe "Rwait_frame" rwait_frame :: CDouble -> IO CInt

-- | Makes Rdraw_frame and Rwait_frame return R_FALSE. Thread-safe.
foreign import ccall safe "Rquit" rquit :: CInt -> IO ()

-- | Returns: The code given to Rquit, 0 when the last window was closed.
foreign import ccall safe "Rget_exit_code" rget_exit_code :: IO CInt

-- | Returns: R_FALSE once Rquit was called or every window is closed.
foreign import ccall safe "Ris_running" ris_running :: IO CInt

-- | Processes the pending OS events without producing a frame.
-- Rdraw_frame does it already: only useful to keep the windows responsive
-- during a long operation.
foreign import ccall safe "Rpoll_events" rpoll_events :: IO ()

-- | Sleeps until an OS event, a posted task, a timer or a pending
-- redraw, and processes the OS events. Rwait_frame does it already.
-- timeout_seconds Maximum wait. Negative waits without limit.
foreign import ccall safe "Rwait_events" rwait_events :: CDouble -> IO ()

foreign import ccall safe "Rset_frame_callback" rset_frame_callback :: RFrameCallback -> Ptr () -> IO ()

-- | Returns: Seconds between the last two frames.
foreign import ccall safe "Rget_delta_time" rget_delta_time :: IO CDouble

-- | Returns: Seconds elapsed since Rinit, from a monotonic clock. Thread-safe.
foreign import ccall safe "Rget_time" rget_time :: IO CDouble

foreign import ccall safe "Rset_app_event_callback" rset_app_event_callback :: RAppEventCallback -> Ptr () -> IO ()

-- | Returns: R_TRUE between R_APP_DID_PAUSE and R_APP_WILL_RESUME: the application is in the background.
foreign import ccall safe "Ris_app_paused" ris_app_paused :: IO CInt

-- | Handles an RAppEvent as if the system had sent it: for tests,
-- and for a host application (raven_host.h) that knows the lifecycle.
-- UI thread.
foreign import ccall safe "Rinject_app_event" rinject_app_event :: RAppEvent -> IO ()

-- | Scale of the whole interface, on top of the one of the monitor
-- (RInitDesc.ui_scale at start): every window is laid out again. 0.25 .. 4.
foreign import ccall safe "Rset_ui_scale" rset_ui_scale :: CFloat -> IO ()

-- | R_TRUE: every frame waits for the vertical synchronization of the
-- screen (no tearing, no wasted frames); R_FALSE: as fast as possible
-- (RInitDesc.disable_vsync at start). Takes effect at the next frame.
foreign import ccall safe "Rset_vsync" rset_vsync :: CInt -> IO ()

foreign import ccall safe "Rget_vsync" rget_vsync :: IO CInt

foreign import ccall safe "Rget_ui_scale" rget_ui_scale :: IO CFloat

-- | R_FALSE makes every change immediate: for users who ask for
-- reduced motion (Raccessibility_set_reduce_motion), and for tests that
-- read the state right after an input.
foreign import ccall safe "Rset_animations_enabled" rset_animations_enabled :: CInt -> IO ()

foreign import ccall safe "Rget_animations_enabled" rget_animations_enabled :: IO CInt

-- | Multiplies the speed of every animation. 1 is the default, 0.25 a slow motion.
foreign import ccall safe "Rset_animation_speed" rset_animation_speed :: CFloat -> IO ()

foreign import ccall safe "Rget_animation_speed" rget_animation_speed :: IO CFloat

-- | When positive, each frame advances the animations by exactly this
-- many seconds instead of the time really elapsed: frames rendered one by
-- one for a video or a screenshot, deterministic tests. 0 follows the clock.
foreign import ccall safe "Rset_animation_time_step" rset_animation_time_step :: CDouble -> IO ()

-- | Queues a function to run on the UI thread during the next frame
-- and wakes Rwait_frame. Thread-safe: this is how worker threads touch the UI.
foreign import ccall safe "Rtask_post" rtask_post :: RTaskCallback -> Ptr () -> IO ()

-- | Runs a function on a worker thread of the job system. Thread-safe.
foreign import ccall safe "Rtask_run_async" rtask_run_async :: RTaskCallback -> Ptr () -> IO ()

-- | Splits [0, count) into ranges of at most `grain` items and runs them
-- on the worker threads and the calling thread. Returns when all are done.
foreign import ccall safe "Rparallel_for" rparallel_for :: Word32 -> Word32 -> RParallelRangeCallback -> Ptr () -> IO ()

-- | Wakes Rwait_frame and Rwait_events from any thread.
foreign import ccall safe "Rwake_up" rwake_up :: IO ()

foreign import ccall safe "Rget_worker_thread_count" rget_worker_thread_count :: IO CInt

foreign import ccall safe "Ris_ui_thread" ris_ui_thread :: IO CInt

-- | Calls a function on the UI thread after `interval_seconds`.
-- repeat R_TRUE to fire repeatedly, R_FALSE to fire once and delete itself.
foreign import ccall safe "Rtimer_create" rtimer_create :: CDouble -> CInt -> RTimerCallback -> Ptr () -> IO Rid

foreign import ccall safe "Rtimer_destroy" rtimer_destroy :: Rid -> IO ()

foreign import ccall safe "Rtimer_is_valid" rtimer_is_valid :: Rid -> IO CInt

foreign import ccall safe "Raction_bind" raction_bind :: CString -> RActionCallback -> Ptr () -> IO ()

foreign import ccall safe "Raction_unbind" raction_unbind :: CString -> IO ()

-- | Fires an action as a widget would: the function bound to the
-- name is called, or the default handler. What a tool bar button, a
-- script or a test uses to do what a menu item does.
-- sender Passed to the function; R_INVALID_ID when there is none.
foreign import ccall safe "Raction_fire" raction_fire :: CString -> Rid -> IO ()

-- | Receives every action that has no bound function and is not one of the built-in actions (e.g. a script bridge).
foreign import ccall safe "Raction_set_default_handler" raction_set_default_handler :: RActionCallback -> Ptr () -> IO ()

foreign import ccall safe "Raction_bind_with_parameters" raction_bind_with_parameters :: CString -> CString -> RActionParametersCallback -> Ptr () -> IO CInt

-- | Returns: The widget whose event fired the action, R_INVALID_ID when a script calls it.
foreign import ccall safe "Raction_get_sender" raction_get_sender :: Ptr RActionContext -> IO Rid

foreign import ccall safe "Raction_get_name" raction_get_name :: Ptr RActionContext -> IO CString

-- | Returns: The number of arguments given: the parameters of the signature, fewer when an event gives fewer... never more.
foreign import ccall safe "Raction_get_argument_count" raction_get_argument_count :: Ptr RActionContext -> IO CInt

-- | The arguments, by position from 0. A wrong index or type reports an error and gives 0, "" or R_FALSE.
foreign import ccall safe "Raction_get_number" raction_get_number :: Ptr RActionContext -> CInt -> IO CDouble

-- | Returns: Valid until the function returns.
foreign import ccall safe "Raction_get_string" raction_get_string :: Ptr RActionContext -> CInt -> IO CString

foreign import ccall safe "Raction_get_bool" raction_get_bool :: Ptr RActionContext -> CInt -> IO CInt

-- | The value returned to the script; of the type of the signature (what is set last counts).
foreign import ccall safe "Raction_return_number" raction_return_number :: Ptr RActionContext -> CDouble -> IO ()

foreign import ccall safe "Raction_return_string" raction_return_string :: Ptr RActionContext -> CString -> IO ()

foreign import ccall safe "Raction_return_bool" raction_return_bool :: Ptr RActionContext -> CInt -> IO ()

-- | The function failed: the script that called it stops with error
-- RS205 and this message (the application goes on; so does the next event).
foreign import ccall safe "Raction_fail" raction_fail :: Ptr RActionContext -> CString -> IO ()

-- | The actions Raven knows by itself: an interface written in XML
-- uses them with no C at all (OnClicked="app.quit").
--
--   app.quit                          quits (Rquit(0))
--   window.close, window.minimize,    the window of the widget
--   window.maximize, window.restore   (maximize goes back when it already is)
--   window.picture_in_picture         in and out of picture in picture
--   island.expand, island.fold,       the island of that window
--   island.toggle
--   theme.dark, theme.light,          the look of Raven, dark or light
--   theme.toggle
--   theme:NAME                        Rtheme_use(NAME): a theme loaded or built in
--   language:CODE                     Rlocale_set_language(CODE)
--   open:ADDRESS                      Ropen_url (https:, mailto:, a file)
--   copy:TEXT                         the text to the clipboard
--   show:NAME, hide:NAME, toggle:NAME the widget named NAME in the window (hidden: Collapsed)
--   enable:NAME, disable:NAME
--   focus:NAME
--   page:NAME=2, page:NAME=+1         what a Switcher, a TabView, a ComboBox or a ListView
--                                     shows; +1 and -1 step, and go round
--
-- A function bound to one of these names (Raction_bind) replaces it; the
-- default handler receives the others only.
-- enabled R_FALSE turns them all off: a design tool that shows
-- interfaces without running them. On by default.
foreign import ccall safe "Raction_set_builtins" raction_set_builtins :: CInt -> IO ()

-- | Returns: R_TRUE when the name is one of the built-in actions (Raction_set_builtins), whether they are on or not.
foreign import ccall safe "Raction_is_builtin" raction_is_builtin :: CString -> IO CInt

-- | Opens an address with the program the user has for it: a web
-- page in the browser, a mailto: in the mail program, a file in its
-- application. Returns at once. On iOS and Android the system opens it
-- (a web page, a tel:, a mailto:; not a file: share it with Rshare_show),
-- and Raven must be initialized and this be called on the UI thread.
-- Returns: R_FALSE when the OS could not be asked (nothing tells whether
-- a program then really opened it).
foreign import ccall safe "Ropen_url" ropen_url :: CString -> IO CInt

foreign import ccall safe "Rclipboard_set_text" rclipboard_set_text :: CString -> IO ()

-- | Copies one content in two formats: `html` for the programs that
-- paste formatting (word processors, chat, mail) and `text` for the
-- others (editors, terminals). Each program takes the format it prefers.
-- Where the window system has no clipboard formats, or `html` is NULL,
-- it is Rclipboard_set_text(text).
foreign import ccall safe "Rclipboard_set_html" rclipboard_set_html :: CString -> CString -> IO ()

-- | Returns: The clipboard text, or "" when empty. Valid until the next call.
-- On iOS a read that does not follow a paste of the user (the Paste of a
-- menu, a button, Command-V) shows the system's question "Allow Paste?",
-- and on Android 12+ the system says that the application pasted: read it
-- when the user pastes, not to look at it. Android lets only the
-- application in front read it.
foreign import ccall safe "Rclipboard_get_text" rclipboard_get_text :: IO CString

-- | Returns: R_TRUE when the clipboard holds text, without reading it (no
-- question of the system on iOS): to enable a Paste button.
foreign import ccall safe "Rclipboard_has_text" rclipboard_has_text :: IO CInt

-- | Replaces what the clipboard holds with one content in several
-- formats (RDataItem): each program pastes the one it prefers.
-- Returns: R_TRUE when every format was put on the clipboard; R_FALSE when
-- some could not be (a window system that only takes text: X11 and
-- Wayland for now, where the text/plain item, if any, still is).
foreign import ccall safe "Rclipboard_set_data" rclipboard_set_data :: Ptr RDataItem -> CInt -> IO CInt

-- | Returns: R_TRUE when the clipboard holds this format (Rclipboard_set_data), or one Raven converts to it.
foreign import ccall safe "Rclipboard_has_data" rclipboard_has_data :: CString -> IO CInt

-- | What the clipboard holds in one format, converted from the
-- native one when needed (a bitmap given as image/png...).
-- Returns: The bytes, followed by a '\0' that `size` does not count, to
-- release with Rmemory_free; NULL when the clipboard does not hold it.
foreign import ccall safe "Rclipboard_get_data" rclipboard_get_data :: CString -> Ptr CSize -> IO CString

-- | Copies a picture: RGBA8 pixels, straight alpha, rows `stride`
-- bytes apart (0: width * 4). It goes on the clipboard as image/png
-- (and as the bitmaps of the system), so that image editors, documents
-- and mail paste it.
-- Returns: R_FALSE when it could not be put there.
foreign import ccall safe "Rclipboard_set_image" rclipboard_set_image :: Ptr Word8 -> CInt -> CInt -> CInt -> IO CInt

-- | Returns: R_TRUE when the clipboard holds a picture Rclipboard_get_image can read.
foreign import ccall safe "Rclipboard_has_image" rclipboard_has_image :: IO CInt

-- | The picture on the clipboard (copied from any program: PNG,
-- TIFF, a bitmap...), as tightly packed RGBA8 pixels, straight alpha.
-- Returns: The pixels, to release with Rpixels_free; NULL when there is
-- none (or no decoder: RAVEN_WITH_STB_IMAGE off).
foreign import ccall safe "Rclipboard_get_image" rclipboard_get_image :: Ptr CInt -> Ptr CInt -> IO (Ptr Word8)

-- | Retrieves and clears the last recorded error.
-- detail   Optional output: human-readable description.
-- severity Optional output: severity of the error.
-- Returns: R_NO_ERROR when nothing was recorded.
foreign import ccall safe "Rerror_get_last" rerror_get_last :: Ptr CString -> Ptr RSeverity -> IO RError

foreign import ccall safe "Rerror_to_string" rerror_to_string :: RError -> IO CString

foreign import ccall safe "Rseverity_to_string" rseverity_to_string :: RSeverity -> IO CString

foreign import ccall safe "Rerror_set_callback" rerror_set_callback :: RErrorCallback -> IO ()

foreign import ccall safe "Rset_device_reset_callback" rset_device_reset_callback :: RDeviceResetCallback -> Ptr () -> IO ()

foreign import ccall safe "Rwindow_get_frame_stats" rwindow_get_frame_stats :: Rid -> Ptr RFrameStats -> IO ()

-- | Opens a top-level window.
-- width,height Client size in logical units.
-- flags        Bitmask of RWindowFlags.
foreign import ccall safe "Rwindow_create" rwindow_create :: CString -> CInt -> CInt -> Word32 -> IO Rid

-- | Closes a window and deletes its content widgets.
foreign import ccall safe "Rwindow_destroy" rwindow_destroy :: Rid -> IO ()

foreign import ccall safe "Rwindow_is_valid" rwindow_is_valid :: Rid -> IO CInt

-- | Number of windows of the application: every window made with
-- Rwindow_create or from XML that is not destroyed yet, the hidden ones,
-- the splash screen, owned windows (Rwindow_set_owner), the floating
-- windows of dock areas and a window Raven opened to show a dialog
-- included. The window of an inspector (Rwindow_get_inspector) and the
-- one that shows an island in the camera housing are not counted: they
-- belong to their window. A window is no longer counted from the moment
-- it starts to be destroyed (Rwindow_destroy, closed, or with its
-- owner). Menus, lists and popups are inside their window
-- (Rwindow_get_popup_count).
foreign import ccall safe "Rwindow_get_count" rwindow_get_count :: IO CInt

-- | Returns: The index-th window, from 0 to Rwindow_get_count() - 1, in the
-- order they were created; R_INVALID_ID out of range. Destroying a window
-- moves the ones after it down, and takes the windows it owns with it:
-- to destroy several, read the handles first, then destroy the ones that
-- are still valid (Rwindow_is_valid).
foreign import ccall safe "Rwindow_get_at" rwindow_get_at :: CInt -> IO Rid

-- | Sets the root widget of the window. The window takes ownership of
-- the widget; the previous content is deleted.
foreign import ccall safe "Rwindow_set_content" rwindow_set_content :: Rid -> Rid -> IO ()

foreign import ccall safe "Rwindow_get_content" rwindow_get_content :: Rid -> IO Rid

foreign import ccall safe "Rwindow_set_title" rwindow_set_title :: Rid -> CString -> IO ()

foreign import ccall safe "Rwindow_get_title" rwindow_get_title :: Rid -> IO CString

foreign import ccall safe "Rwindow_set_size" rwindow_set_size :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rwindow_get_size" rwindow_get_size :: Rid -> Ptr CInt -> Ptr CInt -> IO ()

-- | The part of the window the system covers (status bar, notch,
-- home indicator, navigation bar), in logical units. The content of the
-- window is laid out inside it already. All 0 on desktop.
foreign import ccall safe "Rwindow_get_safe_area" rwindow_get_safe_area :: Rid -> Ptr RInsets -> IO ()

-- | The part of the window the on-screen keyboard covers (only
-- `bottom` is set), in logical units; 0 when it is hidden or there is
-- none (desktop). The content is laid out above it already, and the
-- field that has the focus is scrolled into view above it, by the
-- ScrollBoxes that hold it, when the keyboard comes or changes height,
-- when the window turns, and when another field takes the focus.
foreign import ccall safe "Rwindow_get_keyboard_area" rwindow_get_keyboard_area :: Rid -> Ptr RInsets -> IO ()

-- | Called when the on-screen keyboard appears, changes height or goes away (mobile). NULL removes it.
foreign import ccall safe "Rwindow_set_keyboard_callback" rwindow_set_keyboard_callback :: Rid -> RKeyboardCallback -> Ptr () -> IO ()

-- | No widget of the window has the keyboard focus any more: on mobile, the on-screen keyboard goes away.
foreign import ccall safe "Rwindow_clear_focus" rwindow_clear_focus :: Rid -> IO ()

foreign import ccall safe "Rwindow_set_back_callback" rwindow_set_back_callback :: Rid -> RBackCallback -> Ptr () -> IO ()

-- | R_TRUE while the application has somewhere to go back to (a page
-- under the one shown). Android 13 and later ask for Back only while the
-- window wants it (predictive back): at the root page the system handles
-- Back itself and animates back to the home screen. Default R_FALSE.
foreign import ccall safe "Rwindow_set_back_enabled" rwindow_set_back_enabled :: Rid -> CInt -> IO ()

-- | Returns: R_TRUE while Back would be taken: a popup or dialog is open, or Rwindow_set_back_enabled said so.
foreign import ccall safe "Rwindow_wants_back" rwindow_wants_back :: Rid -> IO CInt

foreign import ccall safe "Rwindow_set_min_size" rwindow_set_min_size :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rwindow_set_position" rwindow_set_position :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rwindow_get_position" rwindow_get_position :: Rid -> Ptr CInt -> Ptr CInt -> IO ()

-- | Size of the drawable area in pixels.
foreign import ccall safe "Rwindow_get_framebuffer_size" rwindow_get_framebuffer_size :: Rid -> Ptr CInt -> Ptr CInt -> IO ()

-- | Returns: Pixels per logical unit (monitor scale x global UI scale).
foreign import ccall safe "Rwindow_get_scale" rwindow_get_scale :: Rid -> IO CFloat

foreign import ccall safe "Rwindow_show" rwindow_show :: Rid -> IO ()

foreign import ccall safe "Rwindow_hide" rwindow_hide :: Rid -> IO ()

-- | Shows the window in front of the others with the keyboard, and
-- makes the application the active one. Rwindow_show alone does not take
-- the keyboard from another application (a prompt that appears while the
-- user types elsewhere); this is for a window the user just asked for (a
-- card opened from a tray icon). Where the system has no such request,
-- the same as Rwindow_show.
foreign import ccall safe "Rwindow_focus" rwindow_focus :: Rid -> IO ()

foreign import ccall safe "Rwindow_maximize" rwindow_maximize :: Rid -> IO ()

foreign import ccall safe "Rwindow_minimize" rwindow_minimize :: Rid -> IO ()

foreign import ccall safe "Rwindow_restore" rwindow_restore :: Rid -> IO ()

foreign import ccall safe "Rwindow_is_maximized" rwindow_is_maximized :: Rid -> IO CInt

foreign import ccall safe "Rwindow_is_minimized" rwindow_is_minimized :: Rid -> IO CInt

-- | Returns: R_TRUE while the window is the one the user is working in.
foreign import ccall safe "Rwindow_is_active" rwindow_is_active :: Rid -> IO CInt

-- | Asks to close the window, as the close button of its title bar
-- does: the close callback is asked first and may refuse.
foreign import ccall safe "Rwindow_close" rwindow_close :: Rid -> IO ()

-- | Custom headers. Call these from a mouse-down handler, while the left
-- button is held: the window follows the pointer until the button is
-- released (the widget does not receive the release). A
-- R_WIDGET_HEADER_BAR and the widgets given to Rwidget_set_window_drag do
-- it by themselves.
foreign import ccall safe "Rwindow_begin_move" rwindow_begin_move :: Rid -> IO ()

foreign import ccall safe "Rwindow_begin_resize" rwindow_begin_resize :: Rid -> RWindowEdge -> IO ()

-- | Icon of the window (title bar, task bar), from tightly packed
-- RGBA8 pixels; NULL goes back to the default: on Windows the first icon
-- of the executable, when it has one. Windows and X11.
foreign import ccall safe "Rwindow_set_icon" rwindow_set_icon :: Rid -> Ptr Word8 -> CInt -> CInt -> IO ()

foreign import ccall safe "Rwindow_set_clear_color" rwindow_set_clear_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Image drawn behind the content, scaled to cover the window:
-- what the glass of a glass theme looks through. R_INVALID_ID removes it.
foreign import ccall safe "Rwindow_set_background" rwindow_set_background :: Rid -> Rid -> IO ()

-- | Chooses what shows behind a window created with
-- R_WINDOW_TRANSPARENT (see RBackdrop). With anything but
-- R_BACKDROP_NONE the window is not cleared with its color and the
-- wallpaper of the theme is not drawn: only what the widgets draw hides
-- the screen. In XML: <Window Backdrop="Blur">.
-- Returns: R_TRUE when the window system does it; R_FALSE (the window
-- then stays as it was) without R_WINDOW_TRANSPARENT, or when it cannot.
foreign import ccall safe "Rwindow_set_backdrop" rwindow_set_backdrop :: Rid -> RBackdrop -> IO CInt

foreign import ccall safe "Rwindow_get_backdrop" rwindow_get_backdrop :: Rid -> IO RBackdrop

-- | Gives the window a theme of its own, by name ("Dark",
-- "WindowsLight", or a theme of Rtheme_load): everything inside it (its
-- content, its island, its menus, lists and dialogs, its background) is
-- drawn with that theme, while the other windows keep the one of the
-- application (Rtheme_use). A widget given Rwidget_set_theme keeps its own.
-- In XML: <Window Theme="...">.
-- name NULL or "": the theme of the application again.
-- Returns: R_FALSE, after reporting an error, when no theme has that name.
foreign import ccall safe "Rwindow_set_theme" rwindow_set_theme :: Rid -> CString -> IO CInt

-- | Returns: Name of the theme the window is drawn with (the one of the application when it has none of its own).
foreign import ccall safe "Rwindow_get_theme" rwindow_get_theme :: Rid -> IO CString

-- | Returns: R_TRUE when the window has a theme of its own (Rwindow_set_theme).
foreign import ccall safe "Rwindow_has_own_theme" rwindow_has_own_theme :: Rid -> IO CInt

-- | Opacity of the whole window, its frame included, from 0 to 1:
-- a window that fades, a tool that lets what is under it show.
-- Returns: R_FALSE when the window system cannot do it.
foreign import ccall safe "Rwindow_set_opacity" rwindow_set_opacity :: Rid -> CFloat -> IO CInt

foreign import ccall safe "Rwindow_get_opacity" rwindow_get_opacity :: Rid -> IO CFloat

-- | Keeps the window above the other windows (splash screens, tools).
-- Returns: R_FALSE when the window system cannot do it.
foreign import ccall safe "Rwindow_set_topmost" rwindow_set_topmost :: Rid -> CInt -> IO CInt

-- | Gives the window an owner (a tool window or an inspector of the
-- main window): it stays above its owner, has no button of its own in the
-- taskbar, is minimized and restored with it (where the window system
-- does it: Windows, X11), and is destroyed with it (everywhere: Raven
-- destroys the windows a window owns before the window). R_INVALID_ID
-- gives the window back its independence.
-- Returns: R_FALSE when the window system cannot keep the window with its
-- owner (it is still destroyed with it), or when the owner is not valid
-- or is owned by the window (nothing is changed then).
foreign import ccall safe "Rwindow_set_owner" rwindow_set_owner :: Rid -> Rid -> IO CInt

-- | Returns: The owner of the window (Rwindow_set_owner), or R_INVALID_ID.
foreign import ccall safe "Rwindow_get_owner" rwindow_get_owner :: Rid -> IO Rid

-- | Picture in picture: the window becomes a small floating window
-- that stays above the other windows, on every desktop (every space of
-- macOS, over the applications in full screen too), in a corner of the
-- work area of its monitor. It loses its title bar where the system
-- allows: the empty parts of its content move it, its edges resize it,
-- and its size keeps the proportions it was given. Leaving it gives back
-- the size, place, frame and state the window had.
--
-- Raven does not add a button to leave it: the content shows one, with
-- the built-in action "window.picture_in_picture" (it goes in and out).
-- Returns: R_FALSE when the window system cannot keep a window above the
-- others (Wayland): the window is left as it is.
foreign import ccall safe "Rwindow_set_picture_in_picture" rwindow_set_picture_in_picture :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rwindow_is_picture_in_picture" rwindow_is_picture_in_picture :: Rid -> IO CInt

-- | Size (logical units) and corner of the window in picture in
-- picture, for the next time it goes in (now, when it is in). 0, 0 (the
-- default): 320 wide, with the proportions the content has when it goes
-- in. The proportions of width / height are kept while the user resizes.
foreign import ccall safe "Rwindow_set_picture_in_picture_layout" rwindow_set_picture_in_picture_layout :: Rid -> CInt -> CInt -> RPictureInPictureCorner -> IO ()

-- | Centers the window on the work area of its monitor (no task bar).
foreign import ccall safe "Rwindow_center" rwindow_center :: Rid -> IO ()

-- | Shows (R_TRUE) or hides (R_FALSE) the inspector of the window: a
-- window beside it that lists its widgets as a tree, says what the
-- selected one is (type, name, classes, place and size in the window,
-- desired size, constraints, slot, visibility, state, style, action,
-- children) and what the last frame cost (layout, paint and render
-- times, widgets, instances, draw calls). The selected widget is
-- outlined in the window, with its type and size. "Pick" selects the
-- next widget clicked in the window (that click goes to the inspector
-- only). It follows the window as it changes; closing it hides it, and
-- it goes with the window. Nothing opens it but this function.
foreign import ccall safe "Rwindow_set_inspector" rwindow_set_inspector :: Rid -> CInt -> IO ()

foreign import ccall safe "Rwindow_is_inspector_shown" rwindow_is_inspector_shown :: Rid -> IO CInt

-- | Returns: The window of the inspector of a window (to place it), or R_INVALID_ID when it is hidden.
foreign import ccall safe "Rwindow_get_inspector" rwindow_get_inspector :: Rid -> IO Rid

-- | Returns: R_TRUE for a window created with R_WINDOW_SPLASH_SCREEN (IsSplashScreen in XML).
foreign import ccall safe "Rwindow_is_splash_screen" rwindow_is_splash_screen :: Rid -> IO CInt

-- | Asks for a new frame even if no widget changed. Thread-safe.
foreign import ccall safe "Rwindow_request_redraw" rwindow_request_redraw :: Rid -> IO ()

-- | R_TRUE redraws the window every frame (games, live viewports).
foreign import ccall safe "Rwindow_set_continuous_redraw" rwindow_set_continuous_redraw :: Rid -> CInt -> IO ()

foreign import ccall safe "Rwindow_set_close_callback" rwindow_set_close_callback :: Rid -> RWindowCloseCallback -> Ptr () -> IO ()

foreign import ccall safe "Rwindow_set_resize_callback" rwindow_set_resize_callback :: Rid -> RWindowResizeCallback -> Ptr () -> IO ()

-- | Takes what is dropped on the window from other applications,
-- where no widget takes it (Rwidget_set_drop_callback). NULL removes it.
foreign import ccall safe "Rwindow_set_drop_callback" rwindow_set_drop_callback :: Rid -> RDropCallback -> Ptr () -> IO ()

-- | During R_DROP_ENTER / R_DROP_MOVE only: choose Raven's highlight
-- in target-local logical units (window-local for a window callback).
-- Clipped to the target; zero width or height hides it without refusing
-- the drop. Each callback starts with the default highlight again.
-- Dimensions must be finite and nonnegative; coordinates must be finite.
foreign import ccall safe "Rdrop_set_highlight_rect" rdrop_set_highlight_rect :: CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rwindow_set_user_handle" rwindow_set_user_handle :: Rid -> Ptr () -> IO ()

foreign import ccall safe "Rwindow_get_user_handle" rwindow_get_user_handle :: Rid -> IO (Ptr ())

-- | Fills `native` with the OS handles of the window.
foreign import ccall safe "Rwindow_get_native_handle" rwindow_get_native_handle :: Rid -> Ptr RNativeWindow -> IO CInt

-- | Reads back the last rendered frame as tightly packed RGBA8 pixels.
-- Blocks until the frame is rendered. Free the result with Rpixels_free.
-- The alpha is 255, except for a window that is seen through
-- (R_WINDOW_TRANSPARENT): its pixels are then premultiplied by their
-- alpha, as the window system receives them.
-- Returns: NULL when the backend cannot capture.
foreign import ccall safe "Rwindow_capture" rwindow_capture :: Rid -> Ptr CInt -> Ptr CInt -> IO (Ptr Word8)

-- | Widget that has the keyboard focus in the window, or R_INVALID_ID.
foreign import ccall safe "Rwindow_get_focused_widget" rwindow_get_focused_widget :: Rid -> IO Rid

-- | Deepest widget under the cursor, or R_INVALID_ID.
foreign import ccall safe "Rwindow_get_hovered_widget" rwindow_get_hovered_widget :: Rid -> IO Rid

foreign import ccall safe "Rwindow_get_mouse_position" rwindow_get_mouse_position :: Rid -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Inject input as if it came from the OS. Positions are in logical units.
-- Useful for automated tests, replays and when Raven is driven by a host
-- application.
foreign import ccall safe "Rwindow_inject_mouse_move" rwindow_inject_mouse_move :: Rid -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rwindow_inject_mouse_button" rwindow_inject_mouse_button :: Rid -> RMouseButton -> CInt -> IO ()

foreign import ccall safe "Rwindow_inject_mouse_wheel" rwindow_inject_mouse_wheel :: Rid -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rwindow_inject_key" rwindow_inject_key :: Rid -> RKey -> CInt -> Word32 -> IO ()

foreign import ccall safe "Rwindow_inject_text" rwindow_inject_text :: Rid -> CString -> IO ()

-- | The text an input method is composing (preedit: Chinese,
-- Japanese, Korean, dead keys), as the platforms send it. The focused
-- TextInput, SpinBox or TextEditor shows it at its caret, underlined, in
-- place of its selection, but it is not in its text and no changed
-- callback runs. [selection_start, selection_end) are bytes of `text`:
-- the part the input method works on (underlined thicker), or the caret
-- when they are equal; -1 is the end of `text`. NULL or "" ends the
-- composition without typing anything (cancel). The committed text comes
-- through Rwindow_inject_text, which ends the composition too, and so
-- does a change of focus. Ignored when the focus takes no text.
foreign import ccall safe "Rwindow_inject_composition" rwindow_inject_composition :: Rid -> CString -> CInt -> CInt -> IO ()

-- | A drag from another application moves over the window
-- (`inside` R_TRUE) or leaves it.
-- Returns: R_TRUE when a drop at this position would be accepted.
foreign import ccall safe "Rwindow_inject_drag" rwindow_inject_drag :: Rid -> CFloat -> CFloat -> CInt -> IO CInt

-- | Drops files and / or text at a position. Returns R_TRUE when a target took them.
foreign import ccall safe "Rwindow_inject_drop" rwindow_inject_drop :: Rid -> CFloat -> CFloat -> Ptr CString -> CInt -> CString -> IO CInt

-- | The end of the drag out of the window that the window system
-- holds (Rdrag_begin_external), as it reports it: `operation` is what the
-- target did (an RDragOperation). Returns R_FALSE when no such drag is in
-- progress.
foreign import ccall safe "Rwindow_inject_drag_end" rwindow_inject_drag_end :: Rid -> RDragOperation -> IO CInt

-- | Back, as the system sends it (Rwindow_set_back_callback). Returns R_TRUE when something took it.
foreign import ccall safe "Rwindow_inject_back" rwindow_inject_back :: Rid -> IO CInt

-- | R_TRUE while the key is held down in the window (cleared when the window loses the keyboard).
foreign import ccall safe "Rwindow_is_key_down" rwindow_is_key_down :: Rid -> RKey -> IO CInt

-- | R_TRUE while the mouse button is held down over (or captured by) the window.
foreign import ccall safe "Rwindow_is_mouse_button_down" rwindow_is_mouse_button_down :: Rid -> RMouseButton -> IO CInt

-- | Modifiers (RModifier) of the last input event.
foreign import ccall safe "Rwindow_get_modifiers" rwindow_get_modifiers :: Rid -> IO Word32

-- | R_TRUE while the pointer is over the client area.
foreign import ccall safe "Rwindow_is_mouse_inside" rwindow_is_mouse_inside :: Rid -> IO CInt

-- | R_TRUE when the keyboard focus is in a text input, spin box or text editor.
foreign import ccall safe "Rwindow_wants_text_input" rwindow_wants_text_input :: Rid -> IO CInt

-- | The kind of the focused text input; R_FALSE when there is none.
foreign import ccall safe "Rwindow_get_text_input_info" rwindow_get_text_input_info :: Rid -> Ptr RTextInputInfo -> IO CInt

-- | Its text (UTF-8), valid until it changes; NULL when there is none.
foreign import ccall safe "Rwindow_get_text_input_text" rwindow_get_text_input_text :: Rid -> IO CString

-- | Its selection: start == end is the caret. R_FALSE when there is none.
foreign import ccall safe "Rwindow_get_text_input_selection" rwindow_get_text_input_selection :: Rid -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Selects bytes [start, end) of it (end before start puts the caret at end).
foreign import ccall safe "Rwindow_set_text_input_selection" rwindow_set_text_input_selection :: Rid -> CInt -> CInt -> IO CInt

-- | Replaces bytes [start, end) of it with `text` and puts the caret
-- after it, as typing would (the changed callback runs; MaxLength
-- applies). R_FALSE when there is none or it is read-only.
foreign import ccall safe "Rwindow_replace_text_input" rwindow_replace_text_input :: Rid -> CInt -> CInt -> CString -> IO CInt

-- | The composition of the input method in progress (UTF-8, valid
-- until it changes) and its selection in bytes; NULL when there is none.
-- Any output pointer may be NULL.
foreign import ccall safe "Rwindow_get_text_composition" rwindow_get_text_composition :: Rid -> Ptr CInt -> Ptr CInt -> IO CString

-- | R_TRUE while a menu, list or dialog is open over the window.
foreign import ccall safe "Rwindow_has_popup" rwindow_has_popup :: Rid -> IO CInt

-- | Last painted caret in window pixels (x, y, width, height), including scrolling and scale.
-- Call after Rdraw_frame. Independent of the blink phase. Returns R_FALSE and zeros the
-- outputs when there is no visible editable caret, the window is inactive, or focus changed
-- since painting. Any output pointer may be NULL. While an input method
-- composes, it is the caret inside the composition: where its candidate
-- window goes.
foreign import ccall safe "Rwindow_get_text_input_rect" rwindow_get_text_input_rect :: Rid -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Returns: Number of open in-window popups (menus, combo lists, pickers), bottom to top.
foreign import ccall safe "Rwindow_get_popup_count" rwindow_get_popup_count :: Rid -> IO CInt

-- | Returns: Root widget of popup `index`, whose rect is in window coordinates; R_INVALID_ID out of range.
foreign import ccall safe "Rwindow_get_popup" rwindow_get_popup :: Rid -> CInt -> IO Rid

-- | R_FALSE: Tab no longer moves the keyboard focus (the application uses it as a shortcut). Default R_TRUE.
foreign import ccall safe "Rwindow_set_tab_navigation" rwindow_set_tab_navigation :: Rid -> CInt -> IO ()

foreign import ccall safe "Rwindow_set_event_hook" rwindow_set_event_hook :: Rid -> RWindowEventHook -> Ptr () -> IO ()

-- | Starts dragging `data` from `source` (call it while a mouse button
-- is held, typically from a mouse-move event once the pointer has moved
-- a few units). Until the button is released, the widgets with a drop
-- callback (Rwidget_set_drop_callback) under the pointer receive
-- R_DROP_ENTER / MOVE / LEAVE and, on release, R_DROP_DROPPED, with
-- `drag_type` set and `text` = `data`. Returning R_FALSE from the callback
-- refuses the drop there. Escape cancels. `label` follows the pointer.
-- Returns: R_FALSE when the widget is not in a window.
foreign import ccall safe "Rdrag_begin" rdrag_begin :: Rid -> CString -> CString -> CString -> IO CInt

-- | R_TRUE while a drag started by Rdrag_begin is in progress in the window.
foreign import ccall safe "Rdrag_is_active" rdrag_is_active :: Rid -> IO CInt

-- | Type of the drag in progress, or NULL.
foreign import ccall safe "Rdrag_get_type" rdrag_get_type :: Rid -> IO CString

-- | Data of the drag in progress, or NULL.
foreign import ccall safe "Rdrag_get_data" rdrag_get_data :: Rid -> IO CString

-- | Ends the drag in progress without dropping (the target receives R_DROP_LEAVE).
foreign import ccall safe "Rdrag_cancel" rdrag_cancel :: Rid -> IO ()

-- | Lets the user drag data out of the window, to another
-- application: a picture into a document, files into the file manager,
-- text into an editor. `items` is one content in several formats
-- (RDataItem, copied): the target takes the one it prefers.
-- `operations` is a bitmask of RDragOperation the target may do (0:
-- R_DRAG_OPERATION_COPY).
--
-- Call it as Rdrag_begin, while the mouse button is held (from a mouse
-- move once the pointer has moved a few units). The window system then
-- takes the drag at the next move of the pointer: it shows the picture
-- that follows the pointer (Rdrag_set_image) and the cursor that tells
-- what a drop there does; the button released, `callback` (may be NULL)
-- is told what the target did.
--
-- Called while a drag inside the application (Rdrag_begin) is in progress
-- in the window of `source`, it gives that drag the data for outside:
-- the drag stays inside the window, to its drop targets, and becomes a
-- drag of the window system only when the pointer leaves the window.
-- Brought back over a window of the application, it still comes to the
-- drop targets with the type and data given to Rdrag_begin.
--
-- Implemented on macOS and Windows; elsewhere it returns R_FALSE
-- (Rdrag_external_supported).
-- Returns: R_FALSE when the widget is not in a window or the window
-- system cannot drag out of its windows.
foreign import ccall safe "Rdrag_begin_external" rdrag_begin_external :: Rid -> Ptr RDataItem -> CInt -> Word32 -> RDragFinishedCallback -> Ptr () -> IO CInt

-- | The picture that follows the pointer during the drag given by
-- Rdrag_begin_external (RGBA8 pixels, straight alpha, tightly packed,
-- copied), held by the pointer at its center. Call it right after
-- Rdrag_begin_external. Without it the system chooses: the picture
-- dragged, the icons of the files, or a generic one.
foreign import ccall safe "Rdrag_set_image" rdrag_set_image :: Ptr Word8 -> CInt -> CInt -> IO ()

-- | R_TRUE when the window system lets Raven drag data out of its windows (Rdrag_begin_external).
foreign import ccall safe "Rdrag_external_supported" rdrag_external_supported :: IO CInt

-- | R_TRUE from Rdrag_begin_external until its callback was called.
foreign import ccall safe "Rdrag_external_is_active" rdrag_external_is_active :: IO CInt

foreign import ccall safe "Rwindow_register_shortcut" rwindow_register_shortcut :: Rid -> RKey -> Word32 -> CString -> IO ()

foreign import ccall safe "Rwindow_unregister_shortcut" rwindow_unregister_shortcut :: Rid -> RKey -> Word32 -> IO ()

-- | The name of the application, as a reverse domain name
-- ("com.example.notes"): the folder of its remembered state. May be
-- called before Rinit. Without it, RInitDesc::app_name is used, else
-- "raven". Characters other than letters, digits, '.', '-' and '_'
-- become '_'.
foreign import ccall safe "Rapp_set_id" rapp_set_id :: CString -> IO ()

-- | Returns: The id given to Rapp_set_id, else RInitDesc::app_name, else "raven".
foreign import ccall safe "Rapp_get_id" rapp_get_id :: IO CString

-- | Remembers the window under `key` (several windows take
-- different keys): what was saved under that key is put back now, the
-- size and place at once and the state of the widgets at the next
-- layout, then the window is saved as it changes. NULL stops remembering
-- it (what was saved stays). To see no jump from the default size,
-- create the window with R_WINDOW_HIDDEN, call this, then Rwindow_show
-- (XML does that for Remember="key").
foreign import ccall safe "Rwindow_set_remember" rwindow_set_remember :: Rid -> CString -> IO ()

-- | Returns: The key given to Rwindow_set_remember, or NULL.
foreign import ccall safe "Rwindow_get_remember" rwindow_get_remember :: Rid -> IO CString

-- | Saves the window and its widgets now and writes the file.
-- Returns: R_FALSE when the window is not remembered or the file cannot be written.
foreign import ccall safe "Rwindow_save_state" rwindow_save_state :: Rid -> IO CInt

-- | Puts back what was saved for the window now (its widgets
-- included): after the application has built content that was not there
-- at Rwindow_set_remember. Returns: R_FALSE when nothing was saved for it.
foreign import ccall safe "Rwindow_restore_state" rwindow_restore_state :: Rid -> IO CInt

-- | Whether a widget, and what it contains, is remembered with its window. Default: R_REMEMBER_DEFAULT.
foreign import ccall safe "Rwidget_set_remember" rwidget_set_remember :: Rid -> RRemember -> IO ()

foreign import ccall safe "Rwidget_get_remember" rwidget_get_remember :: Rid -> IO RRemember

-- | Keeps a value of the application in the same file (the last
-- file opened, a choice of the user): it is there at the next launch.
-- NULL removes it. Written with the rest (Rstate_save to write now).
foreign import ccall safe "Rstate_set_string" rstate_set_string :: CString -> CString -> IO ()

-- | Returns: The value kept under `key`, or `fallback`. Valid until that value changes.
foreign import ccall safe "Rstate_get_string" rstate_get_string :: CString -> CString -> IO CString

-- | Forgets everything remembered (windows, widgets and values); the
-- file is emptied at the next save. A window still remembered is saved
-- again when it changes or closes: Rwindow_set_remember(window, NULL)
-- first for a next launch that starts from the defaults.
foreign import ccall safe "Rstate_clear" rstate_clear :: IO ()

-- | Writes what changed now. Returns: R_FALSE when the file cannot be written.
foreign import ccall safe "Rstate_save" rstate_save :: IO CInt

-- | The file of the remembered state. NULL (the default): state.ini
-- in a folder named after Rapp_get_id in RAVEN_STATE_DIR when that
-- variable is set, else in
--   Windows   %APPDATA%
--   macOS     ~/Library/Application Support (iOS: in the sandbox of the application)
--   Linux     $XDG_STATE_HOME, else ~/.local/state
--   Android   the internal storage of the application
--   browsers  /persistent when the application mounted it (Rweb_mount_persistent): kept in IndexedDB
-- A run driven by the environment (RAVEN_HEADLESS, RAVEN_SCRIPT...) has no
-- file unless RAVEN_STATE_DIR is set or a path given here: it remembers in
-- memory only, and Rstate_get_path gives "".
foreign import ccall safe "Rstate_set_path" rstate_set_path :: CString -> IO ()

-- | Returns: The file of the remembered state (it may not exist yet).
foreign import ccall safe "Rstate_get_path" rstate_get_path :: IO CString

-- | Seconds a change has to settle before it is written. Default: 1.
foreign import ccall safe "Rstate_set_save_delay" rstate_set_save_delay :: CDouble -> IO ()

-- | The settings every window follows, unless it has its own.
foreign import ccall safe "Rtouch_get_settings" rtouch_get_settings :: Ptr RTouchSettings -> IO ()

-- | Changes them; NULL puts back the defaults.
foreign import ccall safe "Rtouch_set_settings" rtouch_set_settings :: Ptr RTouchSettings -> IO ()

-- | The defaults, to start from.
foreign import ccall safe "Rtouch_get_default_settings" rtouch_get_default_settings :: Ptr RTouchSettings -> IO ()

-- | Settings of one window; NULL: it follows Rtouch_set_settings again.
foreign import ccall safe "Rwindow_set_touch_settings" rwindow_set_touch_settings :: Rid -> Ptr RTouchSettings -> IO ()

-- | The settings the window follows (its own, or those of the application).
foreign import ccall safe "Rwindow_get_touch_settings" rwindow_get_touch_settings :: Rid -> Ptr RTouchSettings -> IO ()

-- | What a finger does on the widget and what it contains (default R_TOUCH_MODE_AUTO: as its parent says).
foreign import ccall safe "Rwidget_set_touch_mode" rwidget_set_touch_mode :: Rid -> RTouchMode -> IO ()

foreign import ccall safe "Rwidget_get_touch_mode" rwidget_get_touch_mode :: Rid -> IO RTouchMode

-- | R_FALSE: two fingers (on the screen or a trackpad) neither zoom nor pan the widget (default R_TRUE).
foreign import ccall safe "Rwidget_set_touch_gestures" rwidget_set_touch_gestures :: Rid -> CInt -> IO ()

foreign import ccall safe "Rwidget_get_touch_gestures" rwidget_get_touch_gestures :: Rid -> IO CInt

-- | R_FALSE: the pen is not a mouse on the widget and what it contains; only its pen callback sees it (default R_TRUE).
foreign import ccall safe "Rwidget_set_pen_mouse" rwidget_set_pen_mouse :: Rid -> CInt -> IO ()

foreign import ccall safe "Rwidget_get_pen_mouse" rwidget_get_pen_mouse :: Rid -> IO CInt

foreign import ccall safe "Rwidget_set_touch_callback" rwidget_set_touch_callback :: Rid -> RTouchCallback -> Ptr () -> IO ()

foreign import ccall safe "Rwidget_set_pen_callback" rwidget_set_pen_callback :: Rid -> RPenCallback -> Ptr () -> IO ()

foreign import ccall safe "Rwidget_set_gesture_callback" rwidget_set_gesture_callback :: Rid -> RGestureCallback -> Ptr () -> IO ()

-- | Fingers on the window now.
foreign import ccall safe "Rwindow_get_touch_count" rwindow_get_touch_count :: Rid -> IO CInt

-- | R_TRUE while a pen is near the screen over the window.
foreign import ccall safe "Rwindow_is_pen_in_range" rwindow_is_pen_in_range :: Rid -> IO CInt

-- | R_TRUE when the pointer last used in the window was a finger (the interface may then be made larger).
foreign import ccall safe "Rwindow_is_touch_active" rwindow_is_touch_active :: Rid -> IO CInt

-- | A finger: R_TOUCH_DOWN, then R_TOUCH_MOVE..., then R_TOUCH_UP, with the same `id`.
foreign import ccall safe "Rwindow_inject_touch" rwindow_inject_touch :: Rid -> CInt -> RTouchPhase -> CFloat -> CFloat -> IO ()

-- | A pen: `pressure` 0..1 as the pen would give it, `buttons` a bitmask of RPenButton.
foreign import ccall safe "Rwindow_inject_pen" rwindow_inject_pen :: Rid -> RPenPhase -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> Word32 -> CInt -> IO ()

-- | A gesture of a trackpad, as the system recognizes it: R_GESTURE_BEGIN,
-- R_GESTURE_UPDATE..., then R_GESTURE_END. (x, y) is the pointer, `scale_delta`
-- and `rotation_delta` (degrees, clockwise) what changed since the previous
-- event, `pan_x`, `pan_y` how far the fingers moved since then.
foreign import ccall safe "Rwindow_inject_trackpad_gesture" rwindow_inject_trackpad_gesture :: Rid -> RGestureKind -> RGesturePhase -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CInt -> IO ()

-- | Two fingers scrolling on a trackpad: (dx, dy) is how far they moved
-- (logical units), the content following them. Sent as a precise wheel
-- (REvent::wheel_precise) at the pointer.
foreign import ccall safe "Rwindow_inject_trackpad_scroll" rwindow_inject_trackpad_scroll :: Rid -> CFloat -> CFloat -> IO ()

-- | The fingers that scrolled left the trackpad, on a system that
-- leaves the inertia to the application (Wayland): flicked content keeps
-- going (Touch.Inertia).
foreign import ccall safe "Rwindow_inject_trackpad_scroll_end" rwindow_inject_trackpad_scroll_end :: Rid -> IO ()

-- | Advances the inertia of flicked content by `seconds` at once,
-- and fires a long press that is due, without waiting (tests).
foreign import ccall safe "Rwindow_advance_touch" rwindow_advance_touch :: Rid -> CDouble -> IO ()

-- | Changes the look of the application. The theme file in use, if
-- it names no look of its own, is laid again over the new one; colors
-- and metrics changed with Rtheme_set_... are lost; what was given to
-- widgets (Rwidget_set_color...) is kept.
--
--   Rlook_set(R_LOOK_NATIVE_LIGHT);   the look of the platform, light
--
-- Theme files that name no look (no Look attribute) follow it too, so a
-- part of a window given one (Theme="paper.xml") changes with it.
foreign import ccall safe "Rlook_set" rlook_set :: RLook -> IO ()

-- | The look given to Rlook_set (R_LOOK_RAVEN_DARK at start).
foreign import ccall safe "Rlook_get" rlook_get :: IO RLook

-- | @deprecated Rlook_set: a built-in theme is a look of Raven.
foreign import ccall safe "Rtheme_apply" rtheme_apply :: RTheme -> IO ()

foreign import ccall safe "Rtheme_set_color" rtheme_set_color :: RColorRole -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rtheme_get_color" rtheme_get_color :: RColorRole -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Changes a size of the theme in use. It lasts until the look or
-- the theme is chosen again (Rlook_set, Rtheme_use), but not through a
-- switch between light and dark made by Rtheme_follow_system.
foreign import ccall safe "Rtheme_set_metric" rtheme_set_metric :: RMetric -> CFloat -> IO ()

foreign import ccall safe "Rtheme_get_metric" rtheme_get_metric :: RMetric -> IO CFloat

-- | Material of every widget that was not given one with
-- Rwidget_set_material. Rtheme_apply sets it: solid for the flat
-- themes, frosted glass for the glass themes.
foreign import ccall safe "Rtheme_set_material" rtheme_set_material :: RMaterial -> IO ()

foreign import ccall safe "Rtheme_get_material" rtheme_get_material :: IO RMaterial

-- | Font used by widgets that have no font of their own.
foreign import ccall safe "Rtheme_set_font" rtheme_set_font :: Rid -> IO ()

foreign import ccall safe "Rtheme_get_font" rtheme_get_font :: IO Rid

-- | Sets the accent color and everything that follows from it: its
-- hovered and pressed shades, the focus outline, the selection, the links.
foreign import ccall safe "Rtheme_set_accent" rtheme_set_accent :: CFloat -> CFloat -> CFloat -> IO ()

-- | Tells whether the theme is a dark one. It decides the tint of
-- the glass, the colors of the code and which wallpaper the glass themes
-- use. Rtheme_apply and the theme files set it.
foreign import ccall safe "Rtheme_set_dark" rtheme_set_dark :: CInt -> IO ()

-- | R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform does not tell (desktop today).
foreign import ccall safe "Rtheme_get_system_dark" rtheme_get_system_dark :: IO CInt

-- | Follows the dark or light mode of the system with the Raven look
-- (R_LOOK_RAVEN_DARK / R_LOOK_RAVEN_LIGHT), now and when it changes.
-- Off by default. Does nothing where the platform does not tell (desktop today).
--
-- A switch is Rlook_set, except that the sizes given with
-- Rtheme_set_metric stay. Colors and styles set with Rtheme_set_... are
-- those of one mode and are lost; to keep colors, sizes and styles of
-- the application through the switch, put them in a theme that names no
-- look (Rtheme_load_from_memory, then Rtheme_use): it is laid over the
-- new look.
foreign import ccall safe "Rtheme_follow_system" rtheme_follow_system :: CInt -> IO ()

foreign import ccall safe "Rtheme_is_dark" rtheme_is_dark :: IO CInt

-- | Image drawn behind the content of the windows that have no
-- background of their own, or R_INVALID_ID for none (the window color).
foreign import ccall safe "Rtheme_set_wallpaper" rtheme_set_wallpaper :: Rid -> IO ()

foreign import ccall safe "Rtheme_get_wallpaper" rtheme_get_wallpaper :: IO Rid

-- | Gives a color to the widgets of a type and / or of a class,
-- instead of the color of the theme.
-- widget      Tag of a type of widget ("Button"), or NULL for every type.
-- style_class A class (Rwidget_set_class, Class="..."), or NULL
--                    for the widgets of the type whatever their classes.
--
-- When several styles give the same value to a widget, the one with a
-- type and a class wins over the one with a class, which wins over the
-- one with a type; between equals, the last one set wins.
foreign import ccall safe "Rtheme_set_style_color" rtheme_set_style_color :: CString -> CString -> RColorRole -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rtheme_set_style_metric" rtheme_set_style_metric :: CString -> CString -> RMetric -> CFloat -> IO ()

-- | R_MATERIAL_DEFAULT removes the material of the style.
foreign import ccall safe "Rtheme_set_style_material" rtheme_set_style_material :: CString -> CString -> RMaterial -> IO ()

-- | Removes every style of the theme. Rtheme_apply and Rtheme_use do it too.
foreign import ccall safe "Rtheme_clear_styles" rtheme_clear_styles :: IO ()

-- | Reads a theme file and keeps the theme under its name (the Name
-- attribute, else the name of the file). It does not change the theme in
-- use unless a theme of that name is the one in use.
--
-- The file is watched like the interface files (Rxml_set_live_reload):
-- saving it updates every widget that uses the theme.
-- Returns: The name of the theme, valid until Rshutdown, or NULL after
-- reporting an error.
foreign import ccall safe "Rtheme_load" rtheme_load :: CString -> IO CString

-- | Same, from a text. `size` may be 0 for a null-terminated text.
foreign import ccall safe "Rtheme_load_from_memory" rtheme_load_from_memory :: CString -> CSize -> IO CString

-- | Makes a named theme the theme of the application: a theme
-- given by Rtheme_load (laid over the look in use when it names no
-- look), or the name of a look ("WindowsLight", "RavenDark"; the old
-- "Dark", "Light", "GlassDark"... too), which is then Rlook_set.
-- Values changed with Rtheme_set_... are lost.
-- Returns: R_FALSE, after reporting an error, when no theme has that name.
foreign import ccall safe "Rtheme_use" rtheme_use :: CString -> IO CInt

-- | Name of the theme in use ("Dark" at start).
foreign import ccall safe "Rtheme_get_name" rtheme_get_name :: IO CString

-- | Number of named themes, the four built-in ones included.
foreign import ccall safe "Rtheme_get_count" rtheme_get_count :: IO CInt

-- | Name of the index-th one, or NULL.
foreign import ccall safe "Rtheme_get_name_at" rtheme_get_name_at :: CInt -> IO CString

-- | Writes the theme in use, with every change made since it was
-- applied, as a theme file.
-- name Name given to the theme in the file; NULL keeps the current one.
foreign import ccall safe "Rtheme_save" rtheme_save :: CString -> CString -> IO CInt

-- | Creates a font from the content of a .ttf / .otf file.
-- The buffer is copied. Glyphs are rasterized on demand, at the exact
-- pixel size needed by each window scale, into a shared atlas.
-- Returns: R_INVALID_ID on failure.
foreign import ccall safe "Rfont_create" rfont_create :: CString -> CSize -> IO Rid

foreign import ccall safe "Rfont_create_from_file" rfont_create_from_file :: CString -> IO Rid

foreign import ccall safe "Rfont_destroy" rfont_destroy :: Rid -> IO ()

foreign import ccall safe "Rfont_is_valid" rfont_is_valid :: Rid -> IO CInt

-- | Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A).
foreign import ccall safe "Rfont_get_default" rfont_get_default :: IO Rid

-- | Returns: The fixed-width font embedded in the library (Roboto Mono, same
-- characters), used by default by the text editors. In XML: Font="monospace".
foreign import ccall safe "Rfont_get_monospace" rfont_get_monospace :: IO Rid

-- | Font used for the characters missing from `font` (symbols, icons,
-- other scripts). Fallbacks can be chained.
foreign import ccall safe "Rfont_set_fallback" rfont_set_fallback :: Rid -> Rid -> IO ()

-- | Gives a font the font to use for one of its styles: the bold
-- file of the same family, its italic file. Formatted text (Markdown
-- labels, the Markdown of the text editor) uses them.
--
-- A font that was given none still has the three styles: Raven draws
-- its glyphs thicker for bold and slanted for italic, keeping their
-- advances, so that text does not move when its style changes.
-- variant R_INVALID_ID goes back to the style Raven derives.
foreign import ccall safe "Rfont_set_variant" rfont_set_variant :: Rid -> RFontStyle -> Rid -> IO ()

-- | Returns: The font drawn for a style of `font`: the one given with
-- Rfont_set_variant, else the one Raven derives from it (made on first
-- use; it lives as long as `font` and cannot be deleted by itself).
-- Usable wherever a font is: Rlabel_set_font, Rdraw_text...
foreign import ccall safe "Rfont_get_variant" rfont_get_variant :: Rid -> RFontStyle -> IO Rid

-- | Measures a UTF-8 string, in logical units, at scale 1.
-- font R_INVALID_ID uses the theme font.
-- size Font size; 0 uses R_METRIC_FONT_SIZE.
foreign import ccall safe "Rfont_measure_text" rfont_measure_text :: Rid -> CFloat -> CString -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Creates a texture from the content of an image file (PNG, JPEG,
-- BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
-- animated GIF or APNG keeps its frames: an Image showing it plays them.
-- Returns: R_INVALID_ID on failure.
foreign import ccall safe "Rtexture_create" rtexture_create :: CString -> CSize -> IO Rid

-- | Same as Rtexture_create, decoded on a worker thread. The handle
-- is usable at once; widgets showing it draw nothing until it is ready.
-- The buffer is copied.
foreign import ccall safe "Rtexture_create_async" rtexture_create_async :: CString -> CSize -> IO Rid

-- | Draws an SVG image (an icon) into a texture, at `scale` pixels per
-- unit of the SVG. The widgets show it at the size the SVG gives, whatever
-- the scale (Rtexture_get_density).
--
-- 0 or less: at the size it is shown. It is first drawn at a scale of 2;
-- once painted, it is drawn again (on a worker thread) with as many pixels
-- as the screen shows it with: the scale of the monitor of the window, an
-- Image that stretches it, a zoom. It follows when the window moves to a
-- screen of another density or the image grows, and comes down when it is
-- shown much smaller (sides of at most 4096 pixels). Its width and height
-- in pixels (Rtexture_get_size) change then; its size in logical units
-- does not. Rtexture_create, Rtexture_create_from_file and the asynchronous
-- ones read SVG files this way. Paths, fills, strokes and gradients are
-- drawn; text, filters and masks are not.
--
-- currentColor: an SVG painted only in currentColor (fill="currentColor",
-- stroke="currentColor") is drawn in white, keeping its shape and its
-- opacity, and the widgets that show it (Image, the icons of menu items,
-- tabs, tree items, dock panels, tiles, nodes) tint it with the color of
-- their text at draw time: it follows the theme, hover, pressed and
-- disabled without being drawn again. Rdraw_image draws it in its tint
-- color. In an SVG that also uses other colors, currentColor is black.
-- See Rtexture_uses_current_color.
foreign import ccall safe "Rtexture_create_from_svg" rtexture_create_from_svg :: CString -> CSize -> CFloat -> IO Rid

-- | R_TRUE when the texture is an SVG painted only in currentColor:
-- white where it is painted, tinted with the color of the text by the
-- widgets that show it (see Rtexture_create_from_svg).
foreign import ccall safe "Rtexture_uses_current_color" rtexture_uses_current_color :: Rid -> IO CInt

-- | Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise.
foreign import ccall safe "Rtexture_get_density" rtexture_get_density :: Rid -> IO CFloat

foreign import ccall safe "Rtexture_create_from_file" rtexture_create_from_file :: CString -> IO Rid

-- | Reads and decodes the file on a worker thread.
foreign import ccall safe "Rtexture_create_from_file_async" rtexture_create_from_file_async :: CString -> IO Rid

-- | Downloads an http:// or https:// image and decodes it on a worker
-- thread, as an Image whose Source is a URL does. The handle is usable at
-- once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
-- a texture that could not be downloaded is ready with a size of 0, and the
-- failure is reported as a warning). Desktops download with WinHTTP or
-- `curl`; iOS and Android through their platform. Android needs the INTERNET
-- permission in the manifest; iOS refuses http:// unless Info.plist allows
-- it (App Transport Security). Up to 32 MiB.
foreign import ccall safe "Rtexture_create_from_url_async" rtexture_create_from_url_async :: CString -> IO Rid

-- | Creates a texture from tightly packed RGBA8 pixels (straight alpha). Its filter is R_FILTER_LINEAR.
foreign import ccall safe "Rtexture_create_from_pixels" rtexture_create_from_pixels :: Ptr Word8 -> CInt -> CInt -> IO Rid

-- | Replaces the pixels of a texture. The size may change. Use it to
-- show frames produced on the CPU or read back from another renderer.
foreign import ccall safe "Rtexture_update" rtexture_update :: Rid -> Ptr Word8 -> CInt -> CInt -> IO ()

-- | Decodes an image file held in memory (PNG, JPEG, BMP, TGA) into
-- tightly packed RGBA8 pixels, without making a texture: for pictures
-- that arrive one after the other and go to Rtexture_update. Thread-safe,
-- so that the decoding can be done away from the UI thread.
-- Returns: The pixels, to release with Rpixels_free; NULL when the data
-- is not an image Raven can read.
foreign import ccall safe "Rimage_decode" rimage_decode :: Ptr () -> CSize -> Ptr CInt -> Ptr CInt -> IO (Ptr Word8)

-- | Reads what an image file in memory holds without keeping its
-- pixels: its size, its frames (1 for a still image, more for an animated
-- GIF or APNG) and how many times it plays (0: forever). Thread-safe.
-- Each pointer may be NULL.
-- Returns: R_FALSE when the data is not an image Raven can read.
foreign import ccall safe "Rimage_decode_info" rimage_decode_info :: Ptr () -> CSize -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Decodes one frame of an animated GIF or APNG into tightly packed
-- RGBA8 pixels, composed as it is shown (the frames before it drawn and
-- disposed of). Frame 0 of a still image is the image. Thread-safe.
-- delay Receives the seconds the frame is shown (0 for a still image); may be NULL.
-- Returns: The pixels, to release with Rpixels_free; NULL when the frame does not exist.
foreign import ccall safe "Rimage_decode_frame" rimage_decode_frame :: Ptr () -> CSize -> CInt -> Ptr CInt -> Ptr CInt -> Ptr CDouble -> IO (Ptr Word8)

-- | Releases pixels returned by Raven (Rimage_decode, Rwindow_capture). Thread-safe.
foreign import ccall safe "Rpixels_free" rpixels_free :: Ptr Word8 -> IO ()

-- | Encodes tightly packed RGBA8 pixels (what Rwindow_capture
-- returns) as a PNG file in memory. Thread-safe.
-- size Receives the number of bytes.
-- Returns: The bytes of the file, to release with Rpixels_free; NULL when
-- there are no pixels.
foreign import ccall safe "Rimage_encode_png" rimage_encode_png :: Ptr Word8 -> CInt -> CInt -> Ptr CSize -> IO (Ptr Word8)

-- | Writes tightly packed RGBA8 pixels to a PNG file: a screenshot
-- of Rwindow_capture, a picture made by the application. Thread-safe.
-- Returns: R_FALSE when the file cannot be written.
foreign import ccall safe "Rimage_save_png" rimage_save_png :: CString -> Ptr Word8 -> CInt -> CInt -> IO CInt

-- | Returns: R_TRUE once an asynchronous texture is decoded (or failed).
foreign import ccall safe "Rtexture_is_ready" rtexture_is_ready :: Rid -> IO CInt

-- | Blocks until an asynchronous texture is ready.
foreign import ccall safe "Rtexture_wait" rtexture_wait :: Rid -> IO ()

foreign import ccall safe "Rtexture_destroy" rtexture_destroy :: Rid -> IO ()

foreign import ccall safe "Rtexture_is_valid" rtexture_is_valid :: Rid -> IO CInt

foreign import ccall safe "Rtexture_get_size" rtexture_get_size :: Rid -> Ptr CInt -> Ptr CInt -> IO ()

-- | How the texture is smoothed when it is scaled. The textures made
-- from image files start with R_FILTER_MIPMAP, the others with
-- R_FILTER_LINEAR.
foreign import ccall safe "Rtexture_set_filter" rtexture_set_filter :: Rid -> RFilterType -> IO ()

-- | An icon shipped with Raven, by its name: "search", "settings",
-- "close"... (Ricon_get_name lists them; "raven:search" works too, as in
-- XML: Source="raven:search"). The icons are the ones of Lucide (ISC
-- License), 24 x 24 logical units, drawn with lines in currentColor: the
-- widgets that show them tint them with the color of their text, so they
-- follow the theme and the states (Rtexture_create_from_svg). Drawn at
-- the density they are shown with, sharp on every screen.
-- Returns: A texture owned by Raven, made on first use and then shared
-- (do not destroy it; if it was, the next call makes it again);
-- R_INVALID_ID, with an error, when there is no icon of that name.
foreign import ccall safe "Ricon_get" ricon_get :: CString -> IO Rid

-- | Returns: The number of icons shipped with Raven.
foreign import ccall safe "Ricon_get_count" ricon_get_count :: IO CInt

-- | Returns: The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out of range.
foreign import ccall safe "Ricon_get_name" ricon_get_name :: CInt -> IO CString

-- | Creates a widget. It is not shown until it is added to a parent
-- that belongs to a window (Rwidget_add_child, Rwindow_set_content).
foreign import ccall safe "Rwidget_create" rwidget_create :: RWidgetType -> IO Rid

-- | Deletes a widget and all its descendants.
foreign import ccall safe "Rwidget_destroy" rwidget_destroy :: Rid -> IO ()

foreign import ccall safe "Rwidget_is_valid" rwidget_is_valid :: Rid -> IO CInt

foreign import ccall safe "Rwidget_get_type" rwidget_get_type :: Rid -> IO RWidgetType

-- | Appends a child to a panel. The parent takes ownership.
-- A widget that already has a parent is moved.
-- Returns: `child`, so calls can be nested:
--         Rid ok = Rwidget_add_child(row, Rbutton_create("OK"));
--         R_INVALID_ID when the child replaced in a single-child container
--         had a destroy callback that destroyed the container or `child`;
--         `child`, when it is still there, is then not added.
foreign import ccall safe "Rwidget_add_child" rwidget_add_child :: Rid -> Rid -> IO Rid

foreign import ccall safe "Rwidget_insert_child" rwidget_insert_child :: Rid -> Rid -> CInt -> IO Rid

-- | Detaches a child without deleting it. The caller owns it again.
foreign import ccall safe "Rwidget_remove_child" rwidget_remove_child :: Rid -> Rid -> IO ()

-- | Deletes every child of a panel.
foreign import ccall safe "Rwidget_clear_children" rwidget_clear_children :: Rid -> IO ()

foreign import ccall safe "Rwidget_get_parent" rwidget_get_parent :: Rid -> IO Rid

foreign import ccall safe "Rwidget_get_child_count" rwidget_get_child_count :: Rid -> IO CInt

foreign import ccall safe "Rwidget_get_child" rwidget_get_child :: Rid -> CInt -> IO Rid

-- | Returns: The window showing the widget, or R_INVALID_ID.
foreign import ccall safe "Rwidget_get_window" rwidget_get_window :: Rid -> IO Rid

foreign import ccall safe "Rwidget_set_name" rwidget_set_name :: Rid -> CString -> IO ()

foreign import ccall safe "Rwidget_get_name" rwidget_get_name :: Rid -> IO CString

-- | Finds a widget by name.
-- scope A window or a widget; the search covers its whole subtree.
-- Returns: R_INVALID_ID when no widget has that name.
foreign import ccall safe "Rwidget_find" rwidget_find :: Rid -> CString -> IO Rid

-- | Space kept around the child, inside its slot. All panels.
foreign import ccall safe "Rslot_set_padding" rslot_set_padding :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Alignment of the child inside its slot. Default: fill. All panels.
foreign import ccall safe "Rslot_set_halign" rslot_set_halign :: Rid -> RHAlign -> IO ()

foreign import ccall safe "Rslot_set_valign" rslot_set_valign :: Rid -> RVAlign -> IO ()

-- | The slot takes the desired size of the child along the panel
-- direction (Slate AutoWidth / AutoHeight). This is the default.
-- VBox, HBox.
foreign import ccall safe "Rslot_set_auto" rslot_set_auto :: Rid -> IO ()

-- | The slot shares the space left by the auto slots, in proportion
-- to `coefficient` (Slate FillWidth / FillHeight). VBox, HBox.
-- In a Splitter, the coefficient is the relative size of the pane.
foreign import ccall safe "Rslot_set_fill" rslot_set_fill :: Rid -> CFloat -> IO ()

-- | Upper bound of the slot along the panel direction. 0 = none. VBox, HBox.
foreign import ccall safe "Rslot_set_max_size" rslot_set_max_size :: Rid -> CFloat -> IO ()

-- | Cell of the child. Grid, UniformGrid.
foreign import ccall safe "Rslot_set_grid" rslot_set_grid :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rslot_set_grid_span" rslot_set_grid_span :: Rid -> CInt -> CInt -> IO ()

-- | Canvas placement. Anchors are fractions of the canvas size (0..1).
--   - anchors equal on an axis: the child is at anchor + position, with
--     the slot size (or its desired size when the slot size is <= 0);
--   - anchors different on an axis: the child stretches between them,
--     position and size are then the near and far margins.
-- Alignment is the pivot of the child (0,0 = top-left, 0.5,0.5 = center).
foreign import ccall safe "Rslot_set_anchors" rslot_set_anchors :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rslot_set_position" rslot_set_position :: Rid -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rslot_set_size" rslot_set_size :: Rid -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rslot_set_alignment" rslot_set_alignment :: Rid -> CFloat -> CFloat -> IO ()

-- | Title of the tab showing the child. TabView.
foreign import ccall safe "Rslot_set_title" rslot_set_title :: Rid -> CString -> IO ()

foreign import ccall safe "Rwidget_set_visibility" rwidget_set_visibility :: Rid -> RVisibility -> IO ()

foreign import ccall safe "Rwidget_get_visibility" rwidget_get_visibility :: Rid -> IO RVisibility

-- | A disabled widget ignores input and is drawn dimmed, with its descendants.
foreign import ccall safe "Rwidget_set_enabled" rwidget_set_enabled :: Rid -> CInt -> IO ()

foreign import ccall safe "Rwidget_is_enabled" rwidget_is_enabled :: Rid -> IO CInt

-- | R_FALSE lets mouse events pass through the widget (not its children).
foreign import ccall safe "Rwidget_set_hit_testable" rwidget_set_hit_testable :: Rid -> CInt -> IO ()

-- | Opacity multiplier applied to the widget and its descendants (0..1).
foreign import ccall safe "Rwidget_set_opacity" rwidget_set_opacity :: Rid -> CFloat -> IO ()

-- | Gives the widget a transition that plays each time it appears:
-- when its window is first drawn, when it is added to a window that is
-- shown, and when it becomes visible again (Rwidget_set_visibility, a
-- tab or a switcher showing it). In XML: Appear="FlyUp" AppearDelay="0.1".
-- delay_seconds Time before it starts. Give growing delays to the
-- items of a group to make them arrive one after the other.
foreign import ccall safe "Rwidget_set_transition" rwidget_set_transition :: Rid -> RTransition -> CFloat -> IO ()

-- | Plays a transition once, now, whatever the widget was given with Rwidget_set_transition.
foreign import ccall safe "Rwidget_play_transition" rwidget_play_transition :: Rid -> RTransition -> CFloat -> IO ()

-- | R_TRUE clips the descendants to the bounds of the widget.
foreign import ccall safe "Rwidget_set_clipping" rwidget_set_clipping :: Rid -> CInt -> IO ()

-- | Text shown when the cursor rests on the widget. NULL removes it. A label, which otherwise
--  lets the mouse through, takes the hover while it has a tooltip (events it does not use still bubble).
foreign import ccall safe "Rwidget_set_tooltip" rwidget_set_tooltip :: Rid -> CString -> IO ()

-- | Returns: The tooltip text of the widget, "" when it has none.
foreign import ccall safe "Rwidget_get_tooltip" rwidget_get_tooltip :: Rid -> IO CString

foreign import ccall safe "Rwidget_set_cursor" rwidget_set_cursor :: Rid -> RCursor -> IO ()

-- | Size constraints, in logical units. They apply to the desired size the
-- widget reports to its parent. A negative value removes the constraint
-- on that axis.
foreign import ccall safe "Rwidget_set_size" rwidget_set_size :: Rid -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rwidget_set_min_size" rwidget_set_min_size :: Rid -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rwidget_set_max_size" rwidget_set_max_size :: Rid -> CFloat -> CFloat -> IO ()

-- | Bounds of the widget in its window, in logical units, after the last layout.
foreign import ccall safe "Rwidget_get_rect" rwidget_get_rect :: Rid -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

foreign import ccall safe "Rwidget_get_desired_size" rwidget_get_desired_size :: Rid -> Ptr CFloat -> Ptr CFloat -> IO ()

foreign import ccall safe "Rwidget_is_hovered" rwidget_is_hovered :: Rid -> IO CInt

foreign import ccall safe "Rwidget_set_focusable" rwidget_set_focusable :: Rid -> CInt -> IO ()

-- | Gives the keyboard focus to the widget, and scrolls it into view (Rwidget_scroll_into_view).
foreign import ccall safe "Rwidget_focus" rwidget_focus :: Rid -> IO ()

foreign import ccall safe "Rwidget_is_focused" rwidget_is_focused :: Rid -> IO CInt

foreign import ccall safe "Rwidget_set_user_handle" rwidget_set_user_handle :: Rid -> Ptr () -> IO ()

foreign import ccall safe "Rwidget_get_user_handle" rwidget_get_user_handle :: Rid -> IO (Ptr ())

foreign import ccall safe "Rwidget_set_destroy_callback" rwidget_set_destroy_callback :: Rid -> RWidgetDestroyCallback -> Ptr () -> IO ()

foreign import ccall safe "Rwidget_set_event_callback" rwidget_set_event_callback :: Rid -> RWidgetEventCallback -> Ptr () -> IO ()

-- | Name of the action fired by the main event of the widget: button
-- click, value change, text commit, item activation (see Raction_bind).
foreign import ccall safe "Rwidget_set_action" rwidget_set_action :: Rid -> CString -> IO ()

foreign import ccall safe "Rwidget_get_action" rwidget_get_action :: Rid -> IO CString

-- | Makes the widget a target for what is dragged from other
-- applications: files from the file manager, text. It is highlighted
-- while a drop on it would be accepted. NULL removes the callback.
foreign import ccall safe "Rwidget_set_drop_callback" rwidget_set_drop_callback :: Rid -> RDropCallback -> Ptr () -> IO ()

-- | In a window created with R_WINDOW_CUSTOM_HEADER: dragging the
-- widget moves the window and a double click maximizes it, as a title bar
-- does. The buttons, fields and other controls inside it keep working.
-- In XML: WindowDrag="true".
foreign import ccall safe "Rwidget_set_window_drag" rwidget_set_window_drag :: Rid -> CInt -> IO ()

-- | Deepest widget of a subtree under a point of its window, or R_INVALID_ID.
foreign import ccall safe "Rwidget_hit_test" rwidget_hit_test :: Rid -> CFloat -> CFloat -> IO Rid

-- | Deepest visible widget of a subtree under a point of its window,
-- whether it reacts to the pointer or not: a label, a panel, a disabled
-- button. What a design tool selects with a click.
foreign import ccall safe "Rwidget_pick" rwidget_pick :: Rid -> CFloat -> CFloat -> IO Rid

-- | Menu opened by a right click on the widget. The widget does not own it.
foreign import ccall safe "Rwidget_set_context_menu" rwidget_set_context_menu :: Rid -> Rid -> IO ()

-- | Asks for the widget to be laid out and painted again.
foreign import ccall safe "Rwidget_invalidate" rwidget_invalidate :: Rid -> IO ()

-- | Overrides a theme color for one widget. R_COLOR_TEXT is also
-- inherited by its descendants.
foreign import ccall safe "Rwidget_set_color" rwidget_set_color :: Rid -> RColorRole -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rwidget_clear_color" rwidget_clear_color :: Rid -> RColorRole -> IO ()

-- | The color the widget is drawn with for a role: its own, else
-- the one of the styles of its theme that apply to it, else the one of
-- its theme. What a custom widget should draw itself with.
foreign import ccall safe "Rwidget_get_color" rwidget_get_color :: Rid -> RColorRole -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Gives one widget a material of its own, whatever the theme:
-- a solid button in a glass window, a panel of clear glass in a flat one.
-- A widget that draws no surface (a box, a label) gets one of this
-- material behind it: any widget can become a panel of glass.
-- In XML: Material="Glass | FrostedGlass | TintedGlass | Solid".
-- material R_MATERIAL_DEFAULT follows the theme again.
foreign import ccall safe "Rwidget_set_material" rwidget_set_material :: Rid -> RMaterial -> IO ()

-- | Returns: The material the widget is drawn with: its own, or the one of the theme.
foreign import ccall safe "Rwidget_get_material" rwidget_get_material :: Rid -> IO RMaterial

-- | Overrides a theme metric for one widget.
foreign import ccall safe "Rwidget_set_metric" rwidget_set_metric :: Rid -> RMetric -> CFloat -> IO ()

foreign import ccall safe "Rwidget_clear_metric" rwidget_clear_metric :: Rid -> RMetric -> IO ()

-- | Returns: The metric the widget uses: its own, else the one of a style,
-- else the one of its theme; grown for larger text
-- (Raccessibility_set_text_scale) and for a finger (RTouchSettings::min_touch_size).
foreign import ccall safe "Rwidget_get_metric" rwidget_get_metric :: Rid -> RMetric -> IO CFloat

-- | Classes of the widget, separated by spaces ("danger large"):
-- the styles of the theme made for these classes apply to it
-- (Rtheme_set_style_color, <Style Class="danger" .../> in a theme file).
-- In XML: Class="...". NULL or "" removes them.
foreign import ccall safe "Rwidget_set_class" rwidget_set_class :: Rid -> CString -> IO ()

-- | Returns: The classes, "" when it has none. Valid until they change.
foreign import ccall safe "Rwidget_get_class" rwidget_get_class :: Rid -> IO CString

foreign import ccall safe "Rwidget_add_class" rwidget_add_class :: Rid -> CString -> IO ()

foreign import ccall safe "Rwidget_remove_class" rwidget_remove_class :: Rid -> CString -> IO ()

foreign import ccall safe "Rwidget_has_class" rwidget_has_class :: Rid -> CString -> IO CInt

-- | Gives the widget and everything inside it a theme of their own,
-- by name ("Dark", "GlassLight", or a theme of Rtheme_load): a dark side
-- bar in a light window, a preview of another theme. Menus and lists
-- opened from inside follow. In XML: Theme="...".
-- name NULL or "" follows the parent (the application theme) again.
-- Returns: R_FALSE, after reporting an error, when no theme has that name.
foreign import ccall safe "Rwidget_set_theme" rwidget_set_theme :: Rid -> CString -> IO CInt

-- | Returns: Name of the theme the widget is drawn with.
foreign import ccall safe "Rwidget_get_theme" rwidget_get_theme :: Rid -> IO CString

-- | Gives the widget and everything inside it a font, for the texts
-- that have none of their own (a label given Rlabel_set_font keeps its
-- own): a tool whose panels wear one font while the interface it shows
-- keeps the font of the application. Menus and lists opened from inside
-- follow.
-- font R_INVALID_ID: the font of the parent (in the end, the one of the theme, Rtheme_set_font) again.
foreign import ccall safe "Rwidget_set_font" rwidget_set_font :: Rid -> Rid -> IO ()

-- | Returns: The font given to the widget itself, or R_INVALID_ID.
foreign import ccall safe "Rwidget_get_font" rwidget_get_font :: Rid -> IO Rid

-- | Gap inserted between neighbouring children.
foreign import ccall safe "Rpanel_set_spacing" rpanel_set_spacing :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rpanel_get_spacing" rpanel_get_spacing :: Rid -> IO CFloat

-- | Lets a column / row grow to take a share of the free space
-- (Slate FillColumn / FillRow). 0 sizes it to its content (default).
foreign import ccall safe "Rgrid_set_column_fill" rgrid_set_column_fill :: Rid -> CInt -> CFloat -> IO ()

foreign import ccall safe "Rgrid_set_row_fill" rgrid_set_row_fill :: Rid -> CInt -> CFloat -> IO ()

-- | Places children automatically, left to right then top to bottom,
-- in the given number of columns. 0 uses the grid cell of each slot (default).
foreign import ccall safe "Runiform_grid_set_columns" runiform_grid_set_columns :: Rid -> CInt -> IO ()

foreign import ccall safe "Runiform_grid_set_min_cell_size" runiform_grid_set_min_cell_size :: Rid -> CFloat -> CFloat -> IO ()

-- | Space between the outline and the child.
foreign import ccall safe "Rborder_set_padding" rborder_set_padding :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Background color (R_COLOR_PANEL of this widget). Alpha 0 draws no background.
foreign import ccall safe "Rborder_set_background" rborder_set_background :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Outline width and color. Width 0 draws no outline (default).
foreign import ccall safe "Rborder_set_outline" rborder_set_outline :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rborder_set_corner_radius" rborder_set_corner_radius :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Soft drop shadow behind the border. Blur 0 disables it (default).
foreign import ccall safe "Rborder_set_shadow" rborder_set_shadow :: Rid -> CFloat -> CFloat -> CFloat -> IO ()

-- | What the border is made of. R_MATERIAL_GLASS turns it into a
-- panel of glass tinted by its background color (the alpha of the color
-- is the strength of the tint): floating tool bars, side bars, cards.
foreign import ccall safe "Rborder_set_material" rborder_set_material :: Rid -> RMaterial -> IO ()

-- | Keeps the child at a fixed width / height ratio, as large as fits.
-- 0 disables it (default). The fixed, minimum and maximum sizes are set
-- with Rwidget_set_size, Rwidget_set_min_size and Rwidget_set_max_size.
foreign import ccall safe "Rsize_box_set_aspect_ratio" rsize_box_set_aspect_ratio :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rspacer_set_size" rspacer_set_size :: Rid -> CFloat -> CFloat -> IO ()

-- | Direction in which children are stacked and scrolled. Default: R_VERTICAL.
foreign import ccall safe "Rscroll_box_set_orientation" rscroll_box_set_orientation :: Rid -> ROrientation -> IO ()

-- | R_TRUE also scrolls across the stacking direction when the content is too large.
foreign import ccall safe "Rscroll_box_set_scroll_both" rscroll_box_set_scroll_both :: Rid -> CInt -> IO ()

foreign import ccall safe "Rscroll_box_set_offset" rscroll_box_set_offset :: Rid -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rscroll_box_get_offset" rscroll_box_get_offset :: Rid -> Ptr CFloat -> Ptr CFloat -> IO ()

foreign import ccall safe "Rscroll_box_scroll_to_end" rscroll_box_scroll_to_end :: Rid -> IO ()

-- | Scrolls every ScrollBox above the widget so that the widget is
-- visible. The library does it by itself for the focused widget when the
-- focus comes from Tab or Rwidget_focus, and for a text field above the
-- on-screen keyboard (Rwindow_get_keyboard_area).
foreign import ccall safe "Rwidget_scroll_into_view" rwidget_scroll_into_view :: Rid -> IO ()

-- | R_HORIZONTAL puts the panes side by side (default), R_VERTICAL stacks them.
foreign import ccall safe "Rsplitter_set_orientation" rsplitter_set_orientation :: Rid -> ROrientation -> IO ()

foreign import ccall safe "Rsplitter_set_min_pane_size" rsplitter_set_min_pane_size :: Rid -> CFloat -> IO ()

-- | Creates a panel that shows what is behind it out of focus,
-- with one child over it. In XML:
--
--   <BackgroundBlur Style="Frosted" Radius="24" CornerRadius="18" Padding="16">
--       <Label>Over a blurred view of the window</Label>
--   </BackgroundBlur>
--
-- It works in any theme and with any material: it is not the glass of
-- the glass themes (which bends and reflects), but the looks of
-- RBlurStyle. Unlike the opacity of a widget, it does not let what is
-- behind show sharp.
foreign import ccall safe "Rbackground_blur_create" rbackground_blur_create :: IO Rid

foreign import ccall safe "Rbackground_blur_set_style" rbackground_blur_set_style :: Rid -> RBlurStyle -> IO ()

foreign import ccall safe "Rbackground_blur_get_style" rbackground_blur_get_style :: Rid -> IO RBlurStyle

-- | How far what is behind goes out of focus, in logical units:
-- 4 softens, 20 hides the details, 60 leaves only colors. A negative
-- value (the default) uses R_METRIC_BLUR_RADIUS of the theme.
foreign import ccall safe "Rbackground_blur_set_radius" rbackground_blur_set_radius :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rbackground_blur_get_radius" rbackground_blur_get_radius :: Rid -> IO CFloat

-- | Color laid over the blur; its alpha is how much of it. Without
-- one, R_BLUR_PLAIN has none and the other styles take theirs from the
-- theme (R_COLOR_PANEL).
foreign import ccall safe "Rbackground_blur_set_tint" rbackground_blur_set_tint :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Removes the tint given with Rbackground_blur_set_tint.
foreign import ccall safe "Rbackground_blur_clear_tint" rbackground_blur_clear_tint :: Rid -> IO ()

-- | Saturation of what is seen through: 1 = as it is, 0 = gray, 1.5 = vivid. Negative = the one of the style.
foreign import ccall safe "Rbackground_blur_set_saturation" rbackground_blur_set_saturation :: Rid -> CFloat -> IO ()

-- | Fine grain over the blur, 0 = none .. 1. Negative = the one of the style.
foreign import ccall safe "Rbackground_blur_set_grain" rbackground_blur_set_grain :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rbackground_blur_set_corner_radius" rbackground_blur_set_corner_radius :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Space between the edge and the child.
foreign import ccall safe "Rbackground_blur_set_padding" rbackground_blur_set_padding :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Soft shadow under the panel; blur 0 = none (default).
foreign import ccall safe "Rbackground_blur_set_shadow" rbackground_blur_set_shadow :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rswitcher_set_index" rswitcher_set_index :: Rid -> CInt -> IO ()

foreign import ccall safe "Rswitcher_get_index" rswitcher_get_index :: Rid -> IO CInt

-- | Adds a page. Same as Rwidget_add_child followed by Rslot_set_title.
-- Returns: The index of the new tab, or -1.
foreign import ccall safe "Rtab_view_add_tab" rtab_view_add_tab :: Rid -> CString -> Rid -> IO CInt

foreign import ccall safe "Rtab_view_set_active" rtab_view_set_active :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtab_view_get_active" rtab_view_get_active :: Rid -> IO CInt

foreign import ccall safe "Rtab_view_set_changed_callback" rtab_view_set_changed_callback :: Rid -> RTabChangedCallback -> Ptr () -> IO ()

-- | Documents mode: the major tabs of an application (the level,
-- then one tab per open asset, as in Unreal): tabs on the left with an
-- icon and a close button (a middle click closes too), shrinking when
-- they do not fit, no slide between pages. XML: Documents="true".
foreign import ccall safe "Rtab_view_set_documents" rtab_view_set_documents :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtab_view_get_tab_count" rtab_view_get_tab_count :: Rid -> IO CInt

-- | The page of a tab, R_INVALID_ID if none.
foreign import ccall safe "Rtab_view_get_tab" rtab_view_get_tab :: Rid -> CInt -> IO Rid

-- | Index of the tab of a page, -1 if none.
foreign import ccall safe "Rtab_view_find_tab" rtab_view_find_tab :: Rid -> Rid -> IO CInt

foreign import ccall safe "Rtab_view_set_tab_title" rtab_view_set_tab_title :: Rid -> Rid -> CString -> IO ()

-- | Icon before the title (documents). R_INVALID_ID removes it; tint: a mask in the text color (always, for an SVG in currentColor). XML: Slot.Icon.
foreign import ccall safe "Rtab_view_set_tab_icon" rtab_view_set_tab_icon :: Rid -> Rid -> Rid -> CFloat -> CFloat -> CFloat -> CFloat -> CInt -> IO ()

-- | R_FALSE: no close button (documents ; the level tab). Tabs can be closed by default.
foreign import ccall safe "Rtab_view_set_tab_closable" rtab_view_set_tab_closable :: Rid -> Rid -> CInt -> IO ()

-- | Shows the tab of a page (the changed callback is called).
foreign import ccall safe "Rtab_view_show_tab" rtab_view_show_tab :: Rid -> Rid -> IO ()

foreign import ccall safe "Rtab_view_set_close_callback" rtab_view_set_close_callback :: Rid -> RTabCloseCallback -> Ptr () -> IO ()

foreign import ccall safe "Rexpander_set_title" rexpander_set_title :: Rid -> CString -> IO ()

foreign import ccall safe "Rexpander_get_title" rexpander_get_title :: Rid -> IO CString

foreign import ccall safe "Rexpander_set_expanded" rexpander_set_expanded :: Rid -> CInt -> IO ()

foreign import ccall safe "Rexpander_is_expanded" rexpander_is_expanded :: Rid -> IO CInt

foreign import ccall safe "Rexpander_set_changed_callback" rexpander_set_changed_callback :: Rid -> RExpanderChangedCallback -> Ptr () -> IO ()

-- | Direction of every window: R_DIRECTION_AUTO (the default), _LTR or _RTL.
foreign import ccall safe "Rset_layout_direction" rset_layout_direction :: RDirection -> IO ()

-- | The direction the windows use now: R_DIRECTION_LTR or _RTL.
foreign import ccall safe "Rget_layout_direction" rget_layout_direction :: IO RDirection

-- | Direction of a part of a window: R_DIRECTION_INHERIT, _LTR or _RTL.
foreign import ccall safe "Rwidget_set_direction" rwidget_set_direction :: Rid -> RDirection -> IO ()

-- | The direction the widget is laid out in: R_DIRECTION_LTR or _RTL.
foreign import ccall safe "Rwidget_get_direction" rwidget_get_direction :: Rid -> IO RDirection

-- | Shortcut for Rwidget_create(R_WIDGET_LABEL) + Rlabel_set_text.
foreign import ccall safe "Rlabel_create" rlabel_create :: CString -> IO Rid

-- | Sets the text. '\n' starts a new line.
foreign import ccall safe "Rlabel_set_text" rlabel_set_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rlabel_get_text" rlabel_get_text :: Rid -> IO CString

-- | R_INVALID_ID uses the theme font.
foreign import ccall safe "Rlabel_set_font" rlabel_set_font :: Rid -> Rid -> IO ()

-- | Font size in logical units. 0 uses R_METRIC_FONT_SIZE.
foreign import ccall safe "Rlabel_set_text_size" rlabel_set_text_size :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rlabel_set_text_align" rlabel_set_text_align :: Rid -> RTextAlign -> IO ()

-- | R_TRUE wraps the text on the width given by the parent.
foreign import ccall safe "Rlabel_set_wrap" rlabel_set_wrap :: Rid -> CInt -> IO ()

-- | Text color (R_COLOR_TEXT of this widget).
foreign import ccall safe "Rlabel_set_color" rlabel_set_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | R_TRUE reads the text as Markdown and shows it formatted
-- (Markdown="true" in XML):
--
--   # titles, **strong**, *emphasis*, `code`, ~~struck~~, [links](url),
--   lists and lists in lists, - [x] task lists, > quotes, --- rules,
--   | tables |, images alone on their line, and ``` blocks of code with
--   the colors of their language (```c, ```python...: the languages of
--   the text editor, raven_text_editor.h).
--
-- The text wraps on the width of the label unless Rlabel_set_wrap said
-- otherwise; put the label in a scroll box for a long document. Strong
-- and emphasized text use the bold and italic of the font
-- (Rfont_set_variant), which Raven derives from the font itself when it
-- was given none. The colors come from the theme: R_COLOR_LINK,
-- R_COLOR_CODE, R_COLOR_SEPARATOR, R_COLOR_ACCENT.
foreign import ccall safe "Rlabel_set_markdown" rlabel_set_markdown :: Rid -> CInt -> IO ()

foreign import ccall safe "Rlabel_get_markdown" rlabel_get_markdown :: Rid -> IO CInt

-- | Markdown: draws the blocks of code whose language is "mermaid"
-- as diagrams (on by default; see MERMAID VIEW in raven_tools.h). Off,
-- they are shown as code. A diagram wider than the label is scaled down.
foreign import ccall safe "Rlabel_set_mermaid" rlabel_set_mermaid :: Rid -> CInt -> IO ()

foreign import ccall safe "Rlabel_get_mermaid" rlabel_get_mermaid :: Rid -> IO CInt

-- | Markdown: shows a floating copy button in the top-right corner
-- of fenced code blocks (on by default; CodeCopy="false" in XML turns it
-- off). Clicking it copies the raw code of the block to the clipboard.
foreign import ccall safe "Rlabel_set_code_copy" rlabel_set_code_copy :: Rid -> CInt -> IO ()

foreign import ccall safe "Rlabel_get_code_copy" rlabel_get_code_copy :: Rid -> IO CInt

foreign import ccall safe "Rlabel_set_link_callback" rlabel_set_link_callback :: Rid -> RLabelLinkCallback -> Ptr () -> IO ()

-- | The text of a Markdown label without its marks, as a reader sees it. Valid until the next call.
foreign import ccall safe "Rlabel_get_plain_text" rlabel_get_plain_text :: Rid -> IO CString

-- | R_TRUE lets the user select the text of the label with the
-- mouse, as on a web page (Selectable="true" in XML): drag to select, a
-- double click selects a word, a triple click a paragraph, Shift + click
-- extends the selection; then Ctrl+C (Cmd+C) copies it and Ctrl+A selects
-- everything. A click elsewhere takes the selection away. Plain and
-- Markdown labels alike: a copy of a Markdown label is its text without
-- the marks, and its links are still clicked, not selected. The label
-- takes the mouse (what holds it no longer receives the clicks on it) and
-- the keyboard after a click; Tab passes it by. Default R_FALSE.
foreign import ccall safe "Rlabel_set_selectable" rlabel_set_selectable :: Rid -> CInt -> IO ()

foreign import ccall safe "Rlabel_get_selectable" rlabel_get_selectable :: Rid -> IO CInt

-- | The text selected, as Ctrl+C copies it ("" when nothing is). Valid until the next call.
foreign import ccall safe "Rlabel_get_selected_text" rlabel_get_selected_text :: Rid -> IO CString

-- | Selects the whole text of a selectable label.
foreign import ccall safe "Rlabel_select_all" rlabel_select_all :: Rid -> IO ()

foreign import ccall safe "Rlabel_clear_selection" rlabel_clear_selection :: Rid -> IO ()

-- | Shortcut for Rwidget_create(R_WIDGET_BUTTON) + Rbutton_set_text.
foreign import ccall safe "Rbutton_create" rbutton_create :: CString -> IO Rid

-- | Sets the content of the button to a label. A button can instead
-- hold any single child widget (Rwidget_add_child), e.g. an HBox with an icon.
foreign import ccall safe "Rbutton_set_text" rbutton_set_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rbutton_set_style" rbutton_set_style :: Rid -> RButtonStyle -> IO ()

foreign import ccall safe "Rbutton_set_clicked_callback" rbutton_set_clicked_callback :: Rid -> RButtonClickedCallback -> Ptr () -> IO ()

foreign import ccall safe "Rcheckbox_create" rcheckbox_create :: CString -> IO Rid

foreign import ccall safe "Rcheckbox_set_text" rcheckbox_set_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rcheckbox_get_text" rcheckbox_get_text :: Rid -> IO CString

foreign import ccall safe "Rcheckbox_set_checked" rcheckbox_set_checked :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcheckbox_is_checked" rcheckbox_is_checked :: Rid -> IO CInt

foreign import ccall safe "Rcheckbox_set_style" rcheckbox_set_style :: Rid -> RCheckboxStyle -> IO ()

foreign import ccall safe "Rcheckbox_set_changed_callback" rcheckbox_set_changed_callback :: Rid -> RCheckboxChangedCallback -> Ptr () -> IO ()

foreign import ccall safe "Rslider_set_range" rslider_set_range :: Rid -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rslider_set_value" rslider_set_value :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rslider_get_value" rslider_get_value :: Rid -> IO CFloat

-- | The range given with Rslider_set_range and the step (NULL for what is not wanted).
foreign import ccall safe "Rslider_get_range" rslider_get_range :: Rid -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Snaps the value to multiples of `step`. 0 = continuous (default).
foreign import ccall safe "Rslider_set_step" rslider_set_step :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rslider_set_orientation" rslider_set_orientation :: Rid -> ROrientation -> IO ()

foreign import ccall safe "Rslider_set_changed_callback" rslider_set_changed_callback :: Rid -> RSliderChangedCallback -> Ptr () -> IO ()

-- | Progress between 0 and 1.
foreign import ccall safe "Rprogress_bar_set_value" rprogress_bar_set_value :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rprogress_bar_get_value" rprogress_bar_get_value :: Rid -> IO CFloat

foreign import ccall safe "Rimage_set_texture" rimage_set_texture :: Rid -> Rid -> IO ()

-- | Color the image is multiplied by (white by default). An SVG in
-- currentColor (Ricon_get, Rtexture_create_from_svg) is drawn in the color of
-- the text around it until a tint is given; then in the tint. XML: Tint.
foreign import ccall safe "Rimage_set_tint_color" rimage_set_tint_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | R_TRUE: the image is tinted with the text color around it (white icons that follow the theme). XML: TintText.
foreign import ccall safe "Rimage_set_tint_text" rimage_set_tint_text :: Rid -> CInt -> IO ()

foreign import ccall safe "Rimage_set_stretch" rimage_set_stretch :: Rid -> RStretch -> IO ()

-- | Part of the texture to show, in UV coordinates. Default: 0, 0, 1, 1.
foreign import ccall safe "Rimage_set_region" rimage_set_region :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rimage_set_corner_radius" rimage_set_corner_radius :: Rid -> CFloat -> IO ()

-- | R_TRUE when the texture of the image is an animated GIF or APNG (two frames or more).
foreign import ccall safe "Rimage_is_animated" rimage_is_animated :: Rid -> IO CInt

-- | Returns: The frames of its animation; 1 for a still image, 0 without a texture.
foreign import ccall safe "Rimage_get_frame_count" rimage_get_frame_count :: Rid -> IO CInt

-- | Returns: The seconds one play of its animation lasts (0 for a still image).
foreign import ccall safe "Rimage_get_duration" rimage_get_duration :: Rid -> IO CDouble

-- | Returns: The seconds a frame of its animation is shown (0 for a frame that does not exist).
foreign import ccall safe "Rimage_get_frame_delay" rimage_get_frame_delay :: Rid -> CInt -> IO CDouble

-- | Plays the animation from the frame it is on (from the first
-- again when it had finished). An Image plays as soon as it is given an
-- animated texture, unless XML says Animate="false".
foreign import ccall safe "Rimage_play" rimage_play :: Rid -> IO ()

-- | Stops the animation on the frame it is on.
foreign import ccall safe "Rimage_pause" rimage_pause :: Rid -> IO ()

-- | Stops the animation and shows its first frame.
foreign import ccall safe "Rimage_stop" rimage_stop :: Rid -> IO ()

foreign import ccall safe "Rimage_is_playing" rimage_is_playing :: Rid -> IO CInt

-- | Shows a frame (from 0), playing on from it if it plays.
foreign import ccall safe "Rimage_set_frame" rimage_set_frame :: Rid -> CInt -> IO ()

foreign import ccall safe "Rimage_get_frame" rimage_get_frame :: Rid -> IO CInt

-- | How many times the animation plays before it stops on its last
-- frame: 0 forever, -1 what the file says (the default). XML: Loop
-- (a number; also Forever, Once).
foreign import ccall safe "Rimage_set_loop_count" rimage_set_loop_count :: Rid -> CInt -> IO ()

-- | Returns: The plays of the animation (0: forever), the file's unless it was set.
foreign import ccall safe "Rimage_get_loop_count" rimage_get_loop_count :: Rid -> IO CInt

foreign import ccall safe "Rimage_set_finished_callback" rimage_set_finished_callback :: Rid -> RImageFinishedCallback -> Ptr () -> IO ()

-- | A LottieView with no animation; it plays the one it is given (Rlottie_view_load_file).
foreign import ccall safe "Rlottie_view_create" rlottie_view_create :: IO Rid

-- | Loads a Lottie file (.json) and plays it from its start unless
-- autoplay is off. XML: Source (relative to the XML file).
-- Returns: R_FALSE when it cannot be read or is not a Lottie animation (Rlottie_view_get_error); the view is then empty.
foreign import ccall safe "Rlottie_view_load_file" rlottie_view_load_file :: Rid -> CString -> IO CInt

-- | Loads a Lottie animation held in memory (the JSON text, `size` bytes). Returns: R_FALSE as Rlottie_view_load_file.
foreign import ccall safe "Rlottie_view_load_data" rlottie_view_load_data :: Rid -> Ptr () -> CSize -> IO CInt

-- | R_TRUE when the view holds an animation.
foreign import ccall safe "Rlottie_view_is_loaded" rlottie_view_is_loaded :: Rid -> IO CInt

-- | Returns: Why the last load failed (with the byte of the JSON where it went wrong), or "".
foreign import ccall safe "Rlottie_view_get_error" rlottie_view_get_error :: Rid -> IO CString

-- | Returns: The name the file gives the animation ("nm"), or "".
foreign import ccall safe "Rlottie_view_get_name" rlottie_view_get_name :: Rid -> IO CString

-- | Plays from the frame it is on (from the start of its segment again when it had completed).
foreign import ccall safe "Rlottie_view_play" rlottie_view_play :: Rid -> IO ()

-- | Stops on the frame it is on.
foreign import ccall safe "Rlottie_view_pause" rlottie_view_pause :: Rid -> IO ()

-- | Stops and goes back to the start of its segment (its end, played backwards).
foreign import ccall safe "Rlottie_view_stop" rlottie_view_stop :: Rid -> IO ()

foreign import ccall safe "Rlottie_view_is_playing" rlottie_view_is_playing :: Rid -> IO CInt

-- | R_FALSE: an animation loaded waits for Rlottie_view_play (default R_TRUE). XML: AutoPlay.
foreign import ccall safe "Rlottie_view_set_autoplay" rlottie_view_set_autoplay :: Rid -> CInt -> IO ()

-- | Shows a frame (from 0 to Rlottie_view_get_frame_count; fractions allowed), playing on from it if it plays. XML: Frame.
foreign import ccall safe "Rlottie_view_set_frame" rlottie_view_set_frame :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rlottie_view_get_frame" rlottie_view_get_frame :: Rid -> IO CDouble

-- | Shows the frame at `progress` (0..1) of its segment. XML: Progress.
foreign import ccall safe "Rlottie_view_set_progress" rlottie_view_set_progress :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rlottie_view_get_progress" rlottie_view_get_progress :: Rid -> IO CDouble

-- | R_TRUE (the default): it starts its segment again when it reaches its end; R_FALSE: it stops there. XML: Loop.
foreign import ccall safe "Rlottie_view_set_loop" rlottie_view_set_loop :: Rid -> CInt -> IO ()

foreign import ccall safe "Rlottie_view_get_loop" rlottie_view_get_loop :: Rid -> IO CInt

-- | Speed of the playback (1: as the file says, 2: twice as fast, negative: backwards). XML: Speed.
foreign import ccall safe "Rlottie_view_set_speed" rlottie_view_set_speed :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rlottie_view_get_speed" rlottie_view_get_speed :: Rid -> IO CFloat

-- | Plays only the frames from `from_frame` to `to_frame` (an intro,
-- then a loop of its middle). `to_frame` <= `from_frame` plays the whole
-- animation again. XML: Segment="from, to".
foreign import ccall safe "Rlottie_view_set_segment" rlottie_view_set_segment :: Rid -> CDouble -> CDouble -> IO ()

foreign import ccall safe "Rlottie_view_get_segment" rlottie_view_get_segment :: Rid -> Ptr CDouble -> Ptr CDouble -> IO ()

-- | Returns: The frames of the animation (its end frame); 0 without an animation.
foreign import ccall safe "Rlottie_view_get_frame_count" rlottie_view_get_frame_count :: Rid -> IO CDouble

-- | Returns: The frames per second of the animation.
foreign import ccall safe "Rlottie_view_get_frame_rate" rlottie_view_get_frame_rate :: Rid -> IO CFloat

-- | Returns: The seconds one play of the whole animation lasts at speed 1.
foreign import ccall safe "Rlottie_view_get_duration" rlottie_view_get_duration :: Rid -> IO CDouble

-- | The size of the animation, in its units (the size the view asks for unless it is given one).
foreign import ccall safe "Rlottie_view_get_size" rlottie_view_get_size :: Rid -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | How the animation fits the view (default R_STRETCH_FIT), as an Image. XML: Stretch.
foreign import ccall safe "Rlottie_view_set_stretch" rlottie_view_set_stretch :: Rid -> RStretch -> IO ()

foreign import ccall safe "Rlottie_view_set_callback" rlottie_view_set_callback :: Rid -> RLottieCallback -> Ptr () -> IO ()

-- | Draws a frame of its animation into tightly packed RGBA8 pixels,
-- fitted in `width` x `height` (at most 4096 each), whatever the view
-- shows: a texture of the application, a test.
-- Returns: The pixels, to release with Rpixels_free; NULL without an animation.
foreign import ccall safe "Rlottie_view_render" rlottie_view_render :: Rid -> CDouble -> CInt -> CInt -> IO (Ptr Word8)

-- | Draws a frame of a Lottie animation held in memory into tightly
-- packed RGBA8 pixels, fitted in `width` x `height`, without a widget.
-- Thread-safe.
-- Returns: The pixels, to release with Rpixels_free; NULL when the data is not a Lottie animation.
foreign import ccall safe "Rlottie_render" rlottie_render :: Ptr () -> CSize -> CDouble -> CInt -> CInt -> IO (Ptr Word8)

-- | Reads what a Lottie animation held in memory is: its size, its
-- frames per second and its frames. Each pointer may be NULL. Thread-safe.
-- Returns: R_FALSE when the data is not a Lottie animation.
foreign import ccall safe "Rlottie_get_info" rlottie_get_info :: Ptr () -> CSize -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CDouble -> IO CInt

foreign import ccall safe "Rtext_input_set_text" rtext_input_set_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rtext_input_get_text" rtext_input_get_text :: Rid -> IO CString

-- | Dimmed text shown while the input is empty.
foreign import ccall safe "Rtext_input_set_placeholder" rtext_input_set_placeholder :: Rid -> CString -> IO ()

foreign import ccall safe "Rtext_input_set_password" rtext_input_set_password :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtext_input_is_password" rtext_input_is_password :: Rid -> IO CInt

foreign import ccall safe "Rtext_input_is_read_only" rtext_input_is_read_only :: Rid -> IO CInt

foreign import ccall safe "Rtext_input_set_read_only" rtext_input_set_read_only :: Rid -> CInt -> IO ()

-- | Maximum number of characters. 0 = no limit (default).
foreign import ccall safe "Rtext_input_set_max_length" rtext_input_set_max_length :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtext_input_select_all" rtext_input_select_all :: Rid -> IO ()

-- | What it holds: picks the on-screen keyboard on mobile. Default: R_TEXT_INPUT_TYPE_TEXT.
foreign import ccall safe "Rtext_input_set_input_type" rtext_input_set_input_type :: Rid -> RTextInputType -> IO ()

foreign import ccall safe "Rtext_input_get_input_type" rtext_input_get_input_type :: Rid -> IO RTextInputType

-- | The return key of the on-screen keyboard (Done, Next, Search...). Default: R_RETURN_KEY_DEFAULT.
foreign import ccall safe "Rtext_input_set_return_key" rtext_input_set_return_key :: Rid -> RReturnKey -> IO ()

foreign import ccall safe "Rtext_input_get_return_key" rtext_input_get_return_key :: Rid -> IO RReturnKey

-- | Called on every edit.
foreign import ccall safe "Rtext_input_set_changed_callback" rtext_input_set_changed_callback :: Rid -> RTextChangedCallback -> Ptr () -> IO ()

-- | Called when Enter is pressed. This also fires the action of the widget.
foreign import ccall safe "Rtext_input_set_committed_callback" rtext_input_set_committed_callback :: Rid -> RTextChangedCallback -> Ptr () -> IO ()

-- | Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
-- a right click on one offers corrections (see SPELL CHECKING). Off by
-- default. A password is never checked.
foreign import ccall safe "Rtext_input_set_spell_check" rtext_input_set_spell_check :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtext_input_get_spell_check" rtext_input_get_spell_check :: Rid -> IO CInt

-- | Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
foreign import ccall safe "Rtext_input_set_spell_language" rtext_input_set_spell_language :: Rid -> CString -> IO ()

-- | R_TRUE when the system has a spell checker that Raven can use.
foreign import ccall safe "Rspell_is_supported" rspell_is_supported :: IO CInt

-- | The languages the checker has dictionaries for.
foreign import ccall safe "Rspell_get_language_count" rspell_get_language_count :: IO CInt

foreign import ccall safe "Rspell_get_language_at" rspell_get_language_at :: CInt -> IO CString

-- | The language used when a widget or a call gives none. NULL
-- follows the locale again.
-- Returns: R_FALSE when the checker has no dictionary for it (the default
-- of the system is then used).
foreign import ccall safe "Rspell_set_language" rspell_set_language :: CString -> IO CInt

-- | The code of the language used by default, as the checker names it; "" when there is no checker.
foreign import ccall safe "Rspell_get_language" rspell_get_language :: IO CString

-- | Checks a text. `language` NULL: the default.
-- Returns: The number of misspelled words, read with Rspell_get_misspelling.
foreign import ccall safe "Rspell_check" rspell_check :: CString -> CString -> IO CInt

-- | A misspelled word found by the last Rspell_check: bytes [start, end) of its text.
foreign import ccall safe "Rspell_get_misspelling" rspell_get_misspelling :: CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Returns: The number of corrections for a word (best first), read with Rspell_get_suggestion.
foreign import ccall safe "Rspell_suggest" rspell_suggest :: CString -> CString -> IO CInt

-- | A correction found by the last Rspell_suggest; valid until the next call.
foreign import ccall safe "Rspell_get_suggestion" rspell_get_suggestion :: CInt -> IO CString

-- | Adds a word to the dictionary of the user, which the system keeps (with Hunspell alone: for the session).
foreign import ccall safe "Rspell_learn" rspell_learn :: CString -> CString -> IO ()

-- | The word is no longer a misspelling, in every language, until the application quits.
foreign import ccall safe "Rspell_ignore" rspell_ignore :: CString -> IO ()

foreign import ccall safe "Rspin_box_set_range" rspin_box_set_range :: Rid -> CDouble -> CDouble -> IO ()

foreign import ccall safe "Rspin_box_set_value" rspin_box_set_value :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rspin_box_get_value" rspin_box_get_value :: Rid -> IO CDouble

-- | The range and the step (NULL for what is not wanted).
foreign import ccall safe "Rspin_box_get_range" rspin_box_get_range :: Rid -> Ptr CDouble -> Ptr CDouble -> Ptr CDouble -> IO ()

foreign import ccall safe "Rspin_box_set_step" rspin_box_set_step :: Rid -> CDouble -> IO ()

-- | Digits shown after the decimal point. Default: 2.
foreign import ccall safe "Rspin_box_set_decimals" rspin_box_set_decimals :: Rid -> CInt -> IO ()

-- | Step buttons in the looks of Raven too: a down button at the left
-- end and an up button at the right end, the value between them (XML
-- `Buttons="True"`). A click steps once; holding a button repeats its step.
-- The platform looks (Windows, GNOME, macOS) always draw their own buttons.
-- Default: R_FALSE (drag to scrub, arrows / wheel to step).
foreign import ccall safe "Rspin_box_set_buttons" rspin_box_set_buttons :: Rid -> CInt -> IO ()

foreign import ccall safe "Rspin_box_get_buttons" rspin_box_get_buttons :: Rid -> IO CInt

foreign import ccall safe "Rspin_box_set_changed_callback" rspin_box_set_changed_callback :: Rid -> RSpinBoxChangedCallback -> Ptr () -> IO ()

-- | Returns: The index of the new item.
foreign import ccall safe "Rcombo_box_add_item" rcombo_box_add_item :: Rid -> CString -> IO CInt

foreign import ccall safe "Rcombo_box_clear_items" rcombo_box_clear_items :: Rid -> IO ()

foreign import ccall safe "Rcombo_box_get_item_count" rcombo_box_get_item_count :: Rid -> IO CInt

foreign import ccall safe "Rcombo_box_get_item_text" rcombo_box_get_item_text :: Rid -> CInt -> IO CString

-- | Selects an item. -1 selects nothing.
foreign import ccall safe "Rcombo_box_set_selected" rcombo_box_set_selected :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcombo_box_get_selected" rcombo_box_get_selected :: Rid -> IO CInt

foreign import ccall safe "Rcombo_box_set_changed_callback" rcombo_box_set_changed_callback :: Rid -> RComboBoxChangedCallback -> Ptr () -> IO ()

-- | R_TRUE: the combo box is a text field with its list: the user
-- may type a text that is not one of the items (Editable="true"). The text
-- is Rcombo_box_get_text; choosing an item puts its text there. A typed
-- text equal to an item selects it, any other selects nothing (-1).
foreign import ccall safe "Rcombo_box_set_editable" rcombo_box_set_editable :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcombo_box_is_editable" rcombo_box_is_editable :: Rid -> IO CInt

-- | R_TRUE: typing in the combo box filters its list (Searchable="true"):
-- the items that contain what was typed, without regard to case or
-- accents ("zoe" finds "Zoë", "sao" finds "São Paulo"), or a row saying that nothing
-- matches. Up and Down move in the list, Enter chooses, Escape closes it.
-- A searchable combo box that is not editable comes back to the item
-- chosen when nothing is.
foreign import ccall safe "Rcombo_box_set_searchable" rcombo_box_set_searchable :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcombo_box_is_searchable" rcombo_box_is_searchable :: Rid -> IO CInt

-- | The text shown: what was typed in an editable combo box, else the text of the selected item ("" for none).
foreign import ccall safe "Rcombo_box_get_text" rcombo_box_get_text :: Rid -> IO CString

-- | Editable combo box: sets the text of the field (the item equal to it is selected); otherwise selects the item with this text.
foreign import ccall safe "Rcombo_box_set_text" rcombo_box_set_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rcombo_box_set_text_changed_callback" rcombo_box_set_text_changed_callback :: Rid -> RComboBoxTextCallback -> Ptr () -> IO ()

-- | Opens (R_TRUE) or closes the list.
foreign import ccall safe "Rcombo_box_set_open" rcombo_box_set_open :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcombo_box_is_open" rcombo_box_is_open :: Rid -> IO CInt

-- | R_HORIZONTAL draws a horizontal line (default).
foreign import ccall safe "Rseparator_set_orientation" rseparator_set_orientation :: Rid -> ROrientation -> IO ()

-- | Returns: The index of the new item.
foreign import ccall safe "Rlist_view_add_item" rlist_view_add_item :: Rid -> CString -> IO CInt

foreign import ccall safe "Rlist_view_set_item_text" rlist_view_set_item_text :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rlist_view_get_item_text" rlist_view_get_item_text :: Rid -> CInt -> IO CString

foreign import ccall safe "Rlist_view_remove_item" rlist_view_remove_item :: Rid -> CInt -> IO ()

foreign import ccall safe "Rlist_view_clear_items" rlist_view_clear_items :: Rid -> IO ()

foreign import ccall safe "Rlist_view_get_item_count" rlist_view_get_item_count :: Rid -> IO CInt

foreign import ccall safe "Rlist_view_set_virtual_items" rlist_view_set_virtual_items :: Rid -> CInt -> RListItemTextCallback -> Ptr () -> IO ()

foreign import ccall safe "Rlist_view_set_item_color_callback" rlist_view_set_item_color_callback :: Rid -> RListItemColorCallback -> Ptr () -> IO ()

-- | Selects a row. -1 selects nothing.
foreign import ccall safe "Rlist_view_set_selected" rlist_view_set_selected :: Rid -> CInt -> IO ()

foreign import ccall safe "Rlist_view_get_selected" rlist_view_get_selected :: Rid -> IO CInt

foreign import ccall safe "Rlist_view_scroll_to_item" rlist_view_scroll_to_item :: Rid -> CInt -> IO ()

foreign import ccall safe "Rlist_view_set_selection_changed_callback" rlist_view_set_selection_changed_callback :: Rid -> RListEventCallback -> Ptr () -> IO ()

-- | Called on double click or Enter. This also fires the action of the widget.
foreign import ccall safe "Rlist_view_set_activated_callback" rlist_view_set_activated_callback :: Rid -> RListEventCallback -> Ptr () -> IO ()

-- | Adds an item.
-- parent_item Item to add under, or R_INVALID_ID for a top-level item.
-- Returns: The handle of the new item.
foreign import ccall safe "Rtree_view_add_item" rtree_view_add_item :: Rid -> Rid -> CString -> IO Rid

-- | Deletes an item and its descendants.
foreign import ccall safe "Rtree_item_destroy" rtree_item_destroy :: Rid -> IO ()

foreign import ccall safe "Rtree_view_clear_items" rtree_view_clear_items :: Rid -> IO ()

foreign import ccall safe "Rtree_item_is_valid" rtree_item_is_valid :: Rid -> IO CInt

foreign import ccall safe "Rtree_item_set_text" rtree_item_set_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rtree_item_get_text" rtree_item_get_text :: Rid -> IO CString

foreign import ccall safe "Rtree_item_set_expanded" rtree_item_set_expanded :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtree_item_is_expanded" rtree_item_is_expanded :: Rid -> IO CInt

foreign import ccall safe "Rtree_item_set_user_handle" rtree_item_set_user_handle :: Rid -> Ptr () -> IO ()

foreign import ccall safe "Rtree_item_get_user_handle" rtree_item_get_user_handle :: Rid -> IO (Ptr ())

-- | Top-level items of a tree.
foreign import ccall safe "Rtree_view_get_item_count" rtree_view_get_item_count :: Rid -> IO CInt

foreign import ccall safe "Rtree_view_get_item" rtree_view_get_item :: Rid -> CInt -> IO Rid

-- | Returns: The parent item, or R_INVALID_ID for a top-level item.
foreign import ccall safe "Rtree_item_get_parent" rtree_item_get_parent :: Rid -> IO Rid

foreign import ccall safe "Rtree_item_get_child_count" rtree_item_get_child_count :: Rid -> IO CInt

foreign import ccall safe "Rtree_item_get_child" rtree_item_get_child :: Rid -> CInt -> IO Rid

-- | Selects an item. R_INVALID_ID selects nothing.
foreign import ccall safe "Rtree_view_set_selected_item" rtree_view_set_selected_item :: Rid -> Rid -> IO ()

foreign import ccall safe "Rtree_view_get_selected_item" rtree_view_get_selected_item :: Rid -> IO Rid

foreign import ccall safe "Rtree_view_set_selection_changed_callback" rtree_view_set_selection_changed_callback :: Rid -> RTreeEventCallback -> Ptr () -> IO ()

-- | Called on double click or Enter. This also fires the action of the widget.
foreign import ccall safe "Rtree_view_set_activated_callback" rtree_view_set_activated_callback :: Rid -> RTreeEventCallback -> Ptr () -> IO ()

-- | Icon drawn before the text of the item (a region u0,v0,u1,v1 of the texture). R_INVALID_ID removes it.
-- An SVG in currentColor (Ricon_get) takes the color of the text. XML: Icon on an Item.
foreign import ccall safe "Rtree_item_set_icon" rtree_item_set_icon :: Rid -> Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Color of the text of the item; alpha 0 goes back to the theme.
foreign import ccall safe "Rtree_item_set_text_color" rtree_item_set_text_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Several items can be selected: Ctrl + click adds or removes one,
-- Shift + click selects a range. The selection callback receives the item
-- clicked last (the primary one, Rtree_view_get_selected_item).
foreign import ccall safe "Rtree_view_set_multi_select" rtree_view_set_multi_select :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtree_item_set_selected" rtree_item_set_selected :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtree_item_is_selected" rtree_item_is_selected :: Rid -> IO CInt

foreign import ccall safe "Rtree_view_clear_selection" rtree_view_clear_selection :: Rid -> IO ()

-- | Selected items, top to bottom.
foreign import ccall safe "Rtree_view_get_selection_count" rtree_view_get_selection_count :: Rid -> IO CInt

foreign import ccall safe "Rtree_view_get_selection" rtree_view_get_selection :: Rid -> CInt -> IO Rid

foreign import ccall safe "Rtree_view_scroll_to_item" rtree_view_scroll_to_item :: Rid -> Rid -> IO ()

foreign import ccall safe "Rtree_view_set_context_callback" rtree_view_set_context_callback :: Rid -> RTreeContextCallback -> Ptr () -> IO ()

-- | Items can be dragged: the selection is given to Rdrag_begin with
-- this type and, as data, the handles of the items in decimal separated
-- by spaces. NULL: no drag (default).
foreign import ccall safe "Rtree_view_set_drag_type" rtree_view_set_drag_type :: Rid -> CString -> IO ()

-- | Item at a point relative to the tree (drop callbacks give local_x, local_y), or R_INVALID_ID.
foreign import ccall safe "Rtree_view_get_item_at" rtree_view_get_item_at :: Rid -> CFloat -> CFloat -> IO Rid

-- | Highlights where a drop would go: an item, or the whole tree (`whole_tree`). R_INVALID_ID, 0 removes it.
foreign import ccall safe "Rtree_view_set_drop_highlight" rtree_view_set_drop_highlight :: Rid -> Rid -> CInt -> IO ()

-- | The menu bar of the system. On macOS, the first MenuBar of a
-- window is shown in the bar at the top of the screen while the window is
-- the active one, after the menu of the application (About, Hide, Quit);
-- it then takes no room in the window. Its shortcuts are those of the
-- system: R_MOD_SUPER is Command, R_MOD_CTRL is Control. Elsewhere it is
-- drawn in the window. On by default; R_FALSE keeps it in the window
-- everywhere. In XML: <MenuBar Native="false">.
foreign import ccall safe "Rmenu_bar_set_native" rmenu_bar_set_native :: Rid -> CInt -> IO ()

-- | Returns: R_TRUE while the menu bar is shown by the system instead of the window.
foreign import ccall safe "Rmenu_bar_is_native" rmenu_bar_is_native :: Rid -> IO CInt

-- | Creates a menu inside a menu bar or as a sub-menu of another menu.
foreign import ccall safe "Rmenu_add_menu" rmenu_add_menu :: Rid -> CString -> IO Rid

foreign import ccall safe "Rmenu_set_title" rmenu_set_title :: Rid -> CString -> IO ()

foreign import ccall safe "Rmenu_add_item" rmenu_add_item :: Rid -> CString -> IO Rid

foreign import ccall safe "Rmenu_add_separator" rmenu_add_separator :: Rid -> IO Rid

-- | A noninteractive caption row, skipped by keyboard navigation.
foreign import ccall safe "Rmenu_add_header" rmenu_add_header :: Rid -> CString -> IO Rid

-- | A vertical divider between titles of an in-window MenuBar. Ignored by native macOS bars.
foreign import ccall safe "Rmenu_bar_add_divider" rmenu_bar_add_divider :: Rid -> IO Rid

-- | Title color in an in-window bar; alpha 0 restores the theme. Ignored by native macOS bars.
foreign import ccall safe "Rmenu_set_title_color" rmenu_set_title_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rmenu_item_set_text" rmenu_item_set_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rmenu_item_get_text" rmenu_item_get_text :: Rid -> IO CString

-- | Shows a shortcut next to the item and triggers the item when the
-- keys are pressed in the window of its menu bar.
foreign import ccall safe "Rmenu_item_set_shortcut" rmenu_item_set_shortcut :: Rid -> RKey -> Word32 -> IO ()

-- | Display-only shortcut hint; copied, never binds a key. Overrides
-- the formatted shortcut without changing its binding. NULL restores the
-- formatted shortcut; an empty string hides it. XML: ShortcutText.
foreign import ccall safe "Rmenu_item_set_shortcut_text" rmenu_item_set_shortcut_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rmenu_item_set_checkable" rmenu_item_set_checkable :: Rid -> CInt -> IO ()

foreign import ccall safe "Rmenu_item_set_checked" rmenu_item_set_checked :: Rid -> CInt -> IO ()

-- | Icon drawn before the text of a menu item (after the check mark column).
-- texture R_INVALID_ID removes it. u0, v0, u1, v1 : region of the texture.
-- tint    R_TRUE: the texture is a mask drawn in the text color (monochrome icons).
--                An SVG in currentColor (Ricon_get) always is. XML: Icon.
foreign import ccall safe "Rmenu_item_set_icon" rmenu_item_set_icon :: Rid -> Rid -> CFloat -> CFloat -> CFloat -> CFloat -> CInt -> IO ()

foreign import ccall safe "Rmenu_item_is_checked" rmenu_item_is_checked :: Rid -> IO CInt

foreign import ccall safe "Rmenu_item_set_clicked_callback" rmenu_item_set_clicked_callback :: Rid -> RMenuItemClickedCallback -> Ptr () -> IO ()

-- | Opens a menu as a popup at a position of the window (logical units).
foreign import ccall safe "Rmenu_open" rmenu_open :: Rid -> Rid -> CFloat -> CFloat -> IO ()

-- | Closes every open menu and popup of the window.
foreign import ccall safe "Rwindow_close_popups" rwindow_close_popups :: Rid -> IO ()

-- | Gives the tiles: `count` of them, described by `callback`. The selection is cleared.
foreign import ccall safe "Rtile_view_set_items" rtile_view_set_items :: Rid -> CInt -> RTileItemCallback -> Ptr () -> IO ()

-- | Draws the tiles again (their description changed, not their number).
foreign import ccall safe "Rtile_view_refresh" rtile_view_refresh :: Rid -> IO ()

foreign import ccall safe "Rtile_view_get_count" rtile_view_get_count :: Rid -> IO CInt

-- | Size of a tile (its name included) and of its icon. Default 112 x 112, icon 64.
foreign import ccall safe "Rtile_view_set_tile_size" rtile_view_set_tile_size :: Rid -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rtile_view_set_empty_text" rtile_view_set_empty_text :: Rid -> CString -> IO ()

-- | Layout="Rows": width of the box the icon is drawn in (its height is the
-- icon size), for icons that are not square; 0 = square (default). XML: IconWidth.
foreign import ccall safe "Rtile_view_set_icon_width" rtile_view_set_icon_width :: Rid -> CFloat -> IO ()

-- | `count` sections, described by `callback`, all unfolded. Rtile_view_set_items removes them: give them after the tiles.
foreign import ccall safe "Rtile_view_set_sections" rtile_view_set_sections :: Rid -> CInt -> RTileSectionCallback -> Ptr () -> IO ()

foreign import ccall safe "Rtile_view_get_section_count" rtile_view_get_section_count :: Rid -> IO CInt

-- | The section of a tile, or -1 (before the first section).
foreign import ccall safe "Rtile_view_get_section_of" rtile_view_get_section_of :: Rid -> CInt -> IO CInt

-- | Folds or unfolds a section (the toggled callback is not called).
foreign import ccall safe "Rtile_view_set_section_folded" rtile_view_set_section_folded :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtile_view_is_section_folded" rtile_view_is_section_folded :: Rid -> CInt -> IO CInt

-- | The section whose header is at a point relative to the widget, or -1.
foreign import ccall safe "Rtile_view_get_section_at" rtile_view_get_section_at :: Rid -> CFloat -> CFloat -> IO CInt

-- | Called when the user folds or unfolds a section (`index`: the section).
foreign import ccall safe "Rtile_view_set_section_toggled_callback" rtile_view_set_section_toggled_callback :: Rid -> RTileEventCallback -> Ptr () -> IO ()

foreign import ccall safe "Rtile_view_set_selected" rtile_view_set_selected :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtile_view_is_selected" rtile_view_is_selected :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rtile_view_clear_selection" rtile_view_clear_selection :: Rid -> IO ()

foreign import ccall safe "Rtile_view_select_only" rtile_view_select_only :: Rid -> CInt -> IO ()

-- | The tile clicked last, or -1.
foreign import ccall safe "Rtile_view_get_current" rtile_view_get_current :: Rid -> IO CInt

foreign import ccall safe "Rtile_view_get_selection_count" rtile_view_get_selection_count :: Rid -> IO CInt

-- | Index of the nth selected tile, in order.
foreign import ccall safe "Rtile_view_get_selection" rtile_view_get_selection :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rtile_view_scroll_to" rtile_view_scroll_to :: Rid -> CInt -> IO ()

-- | Tile at a point relative to the widget (drop callbacks give local_x, local_y), or -1.
foreign import ccall safe "Rtile_view_get_item_at" rtile_view_get_item_at :: Rid -> CFloat -> CFloat -> IO CInt

-- | Highlights the tile a drop would go to; -1 removes it.
foreign import ccall safe "Rtile_view_set_drop_highlight" rtile_view_set_drop_highlight :: Rid -> CInt -> IO ()

-- | Tiles can be dragged: the selected tiles are given to Rdrag_begin
-- with this type and, as data, their indices separated by spaces.
foreign import ccall safe "Rtile_view_set_drag_type" rtile_view_set_drag_type :: Rid -> CString -> IO ()

foreign import ccall safe "Rtile_view_set_drag_data_callback" rtile_view_set_drag_data_callback :: Rid -> RTileDragDataCallback -> Ptr () -> IO ()

-- | Tiles can be dragged out of the window, to other applications:
-- when the user starts dragging the selected tiles (`index` is the one
-- under the pointer), the callback gives their data by calling
-- Rdrag_begin_external (the pictures, the files they stand for...), and
-- Rdrag_set_image. With a drag type too (Rtile_view_set_drag_type), the
-- drag first goes to the drop targets of the window and only leaves it
-- with the pointer. NULL: the tiles stay in the application (default).
foreign import ccall safe "Rtile_view_set_drag_out_callback" rtile_view_set_drag_out_callback :: Rid -> RTileEventCallback -> Ptr () -> IO ()

foreign import ccall safe "Rtile_view_set_selection_changed_callback" rtile_view_set_selection_changed_callback :: Rid -> RTileEventCallback -> Ptr () -> IO ()

foreign import ccall safe "Rtile_view_set_activated_callback" rtile_view_set_activated_callback :: Rid -> RTileEventCallback -> Ptr () -> IO ()

foreign import ccall safe "Rtile_view_set_context_callback" rtile_view_set_context_callback :: Rid -> RTileContextCallback -> Ptr () -> IO ()

-- | Adds a column.
-- width Width in logical units; 0 or less gives the default (120).
-- Returns: The index of the column. The stored rows get an empty cell in it.
foreign import ccall safe "Rtable_add_column" rtable_add_column :: Rid -> CString -> CFloat -> IO CInt

foreign import ccall safe "Rtable_get_column_count" rtable_get_column_count :: Rid -> IO CInt

-- | Removes the columns and the stored rows.
foreign import ccall safe "Rtable_clear_columns" rtable_clear_columns :: Rid -> IO ()

foreign import ccall safe "Rtable_set_column_header" rtable_set_column_header :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rtable_get_column_header" rtable_get_column_header :: Rid -> CInt -> IO CString

foreign import ccall safe "Rtable_set_column_width" rtable_set_column_width :: Rid -> CInt -> CFloat -> IO ()

-- | The width the column has on screen (a filling column takes more than its width).
foreign import ccall safe "Rtable_get_column_width" rtable_get_column_width :: Rid -> CInt -> IO CFloat

-- | > 0: the column takes this share of the room the others leave; 0: its width only.
foreign import ccall safe "Rtable_set_column_fill" rtable_set_column_fill :: Rid -> CInt -> CFloat -> IO ()

-- | R_FALSE: a click on the header does not sort (default R_TRUE).
foreign import ccall safe "Rtable_set_column_sortable" rtable_set_column_sortable :: Rid -> CInt -> CInt -> IO ()

-- | Where the texts sit in the cells: 0 left, 0.5 center, 1 right.
foreign import ccall safe "Rtable_set_column_align" rtable_set_column_align :: Rid -> CInt -> CFloat -> IO ()

-- | Adds a row.
-- cells The texts of the cells, separated by '|' ("Ada|36|London"),
--              or NULL for an empty row; Rtable_set_cell gives a text holding a '|'.
-- Returns: The index of the row.
foreign import ccall safe "Rtable_add_row" rtable_add_row :: Rid -> CString -> IO CInt

foreign import ccall safe "Rtable_set_cell" rtable_set_cell :: Rid -> CInt -> CInt -> CString -> IO ()

foreign import ccall safe "Rtable_get_cell" rtable_get_cell :: Rid -> CInt -> CInt -> IO CString

foreign import ccall safe "Rtable_remove_row" rtable_remove_row :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtable_clear_rows" rtable_clear_rows :: Rid -> IO ()

foreign import ccall safe "Rtable_get_row_count" rtable_get_row_count :: Rid -> IO CInt

foreign import ccall safe "Rtable_set_virtual_rows" rtable_set_virtual_rows :: Rid -> CInt -> RTableCellTextCallback -> Ptr () -> IO ()

foreign import ccall safe "Rtable_set_cell_color_callback" rtable_set_cell_color_callback :: Rid -> RTableCellColorCallback -> Ptr () -> IO ()

-- | Stored rows: a fixed text color; column -1 colors the row; cells override it.
-- Alpha 0 restores the inherited/theme color. A color from the cell color callback wins over it.
foreign import ccall safe "Rtable_set_cell_text_color" rtable_set_cell_text_color :: Rid -> CInt -> CInt -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Opt into Ctrl/Cmd toggles and Shift ranges; single selection is the default. Same as Rtable_set_selection_mode(MULTIPLE or SINGLE).
foreign import ccall safe "Rtable_set_multi_select" rtable_set_multi_select :: Rid -> CInt -> IO ()

-- | Single (default), multiple or no selection (SelectionMode="Multiple" in XML).
-- Going to single keeps the selected row, going to none clears the selection.
foreign import ccall safe "Rtable_set_selection_mode" rtable_set_selection_mode :: Rid -> RTableSelectionMode -> IO ()

foreign import ccall safe "Rtable_get_selection_mode" rtable_get_selection_mode :: Rid -> IO RTableSelectionMode

foreign import ccall safe "Rtable_set_row_selected" rtable_set_row_selected :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtable_is_row_selected" rtable_is_row_selected :: Rid -> CInt -> IO CInt

-- | Selects (`selected` R_TRUE) or deselects the rows first..last, both
-- included, keeping the others: multiple selection only (in single
-- selection, selecting a range selects `last`).
foreign import ccall safe "Rtable_select_range" rtable_select_range :: Rid -> CInt -> CInt -> CInt -> IO ()

-- | Multiple selection: selects every row (Ctrl/Cmd+A). Nothing in the other modes.
foreign import ccall safe "Rtable_select_all" rtable_select_all :: Rid -> IO ()

foreign import ccall safe "Rtable_clear_selection" rtable_clear_selection :: Rid -> IO ()

foreign import ccall safe "Rtable_get_selection_count" rtable_get_selection_count :: Rid -> IO CInt

-- | Selected row at index, top to bottom; -1 outside the selection.
foreign import ccall safe "Rtable_get_selection" rtable_get_selection :: Rid -> CInt -> IO CInt

-- | The selection as runs of consecutive rows, top to bottom: the
-- fast way to go through a large selection (select all of a million rows
-- is one range).
foreign import ccall safe "Rtable_get_selection_range_count" rtable_get_selection_range_count :: Rid -> IO CInt

-- | The rows first..last (both included) of a range of the selection. Returns: R_FALSE outside the ranges.
foreign import ccall safe "Rtable_get_selection_range" rtable_get_selection_range :: Rid -> CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Replaces the selection with one row. -1 selects nothing, including in multi-select mode.
foreign import ccall safe "Rtable_set_selected" rtable_set_selected :: Rid -> CInt -> IO ()

-- | The selected row (-1: none). In multiple selection, the one
-- selected last, or else the first one; the selection changed callback
-- receives it.
foreign import ccall safe "Rtable_get_selected" rtable_get_selected :: Rid -> IO CInt

-- | The row the keyboard is on: the selected row in single
-- selection; in multiple selection the row last clicked or reached with
-- the arrows, which Space toggles (it may be unselected). -1: none.
foreign import ccall safe "Rtable_get_current_row" rtable_get_current_row :: Rid -> IO CInt

foreign import ccall safe "Rtable_scroll_to_row" rtable_scroll_to_row :: Rid -> CInt -> IO ()

-- | Sorts by a column (stored rows are moved); -1 shows no sorted column.
foreign import ccall safe "Rtable_sort" rtable_sort :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtable_get_sort_column" rtable_get_sort_column :: Rid -> IO CInt

foreign import ccall safe "Rtable_is_sort_descending" rtable_is_sort_descending :: Rid -> IO CInt

foreign import ccall safe "Rtable_set_header_visible" rtable_set_header_visible :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtable_set_grid_lines" rtable_set_grid_lines :: Rid -> CInt -> IO ()

-- | Every other row a little darker.
foreign import ccall safe "Rtable_set_striped" rtable_set_striped :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtable_set_selection_changed_callback" rtable_set_selection_changed_callback :: Rid -> RTableEventCallback -> Ptr () -> IO ()

-- | Called on double click or Enter. This also fires the action of the widget.
foreign import ccall safe "Rtable_set_activated_callback" rtable_set_activated_callback :: Rid -> RTableEventCallback -> Ptr () -> IO ()

foreign import ccall safe "Rtable_set_sort_callback" rtable_set_sort_callback :: Rid -> RTableSortCallback -> Ptr () -> IO ()

-- | R_TRUE: the cells of the column are edited in place by the user (default R_FALSE).
foreign import ccall safe "Rtable_set_column_editable" rtable_set_column_editable :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtable_is_column_editable" rtable_is_column_editable :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rtable_set_cell_edited_callback" rtable_set_cell_edited_callback :: Rid -> RTableCellEditedCallback -> Ptr () -> IO ()

-- | Opens the editor on a cell, its text selected, as F2 does (the
-- row is selected and scrolled into view). Any column can be edited this
-- way, editable or not. Returns: R_TRUE when the editor is open.
foreign import ccall safe "Rtable_edit_cell" rtable_edit_cell :: Rid -> CInt -> CInt -> IO CInt

foreign import ccall safe "Rtable_is_editing" rtable_is_editing :: Rid -> IO CInt

-- | Closes the editor: `commit` R_TRUE keeps the text (through the
-- cell edited callback), R_FALSE forgets it. Returns: R_FALSE when the text
-- was refused (the editor then stays open), R_TRUE otherwise.
foreign import ccall safe "Rtable_end_edit" rtable_end_edit :: Rid -> CInt -> IO CInt

-- | The first `count` columns stay in place when the table scrolls
-- sideways; a thin shadow marks where the others pass under them. 0 (the
-- default): every column scrolls.
foreign import ccall safe "Rtable_set_frozen_columns" rtable_set_frozen_columns :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtable_get_frozen_columns" rtable_get_frozen_columns :: Rid -> IO CInt

-- | Text (default), check box or progress bar: how the cells of the
-- column are drawn from their texts. A check column is made editable (the
-- user toggles it; Rtable_set_column_editable(R_FALSE) after this shows it
-- only) and centered. For anything else, a cell color callback and the
-- texts are what the table offers: it draws no other widget in its cells.
foreign import ccall safe "Rtable_set_column_kind" rtable_set_column_kind :: Rid -> CInt -> RTableColumnKind -> IO ()

foreign import ccall safe "Rtable_get_column_kind" rtable_get_column_kind :: Rid -> CInt -> IO RTableColumnKind

-- | A cell of a check column: R_TRUE when its text is "1", "true" or "yes". Any cell can be asked.
foreign import ccall safe "Rtable_is_cell_checked" rtable_is_cell_checked :: Rid -> CInt -> CInt -> IO CInt

-- | Stored rows: writes "1" or "0" in the cell (no callback is called).
foreign import ccall safe "Rtable_set_cell_checked" rtable_set_cell_checked :: Rid -> CInt -> CInt -> CInt -> IO ()

-- | Adds a node at the end of the children of `parent` (0: the top
-- level), with its cells separated by '|' as in Rtable_add_row (NULL:
-- empty). Returns: The number naming the node (> 0), or 0 on error.
foreign import ccall safe "Rtree_table_add_node" rtree_table_add_node :: Rid -> CInt -> CString -> IO CInt

-- | Adds a node among the children of `parent` at `index` (from 0; -1 or past the end: last).
foreign import ccall safe "Rtree_table_insert_node" rtree_table_insert_node :: Rid -> CInt -> CInt -> CString -> IO CInt

-- | Removes a node and every node under it.
foreign import ccall safe "Rtree_table_remove_node" rtree_table_remove_node :: Rid -> CInt -> IO ()

-- | Moves a node, with its subtree, among the children of `parent` at
-- `index` (-1: last). A node cannot go under itself. Returns: R_TRUE when moved.
foreign import ccall safe "Rtree_table_move_node" rtree_table_move_node :: Rid -> CInt -> CInt -> CInt -> IO CInt

-- | R_TRUE for a node of the tree table (0, the root, included). Virtual: a node expanded or shown.
foreign import ccall safe "Rtree_table_is_node_valid" rtree_table_is_node_valid :: Rid -> CInt -> IO CInt

-- | Stored nodes, shown or not (the root not counted).
foreign import ccall safe "Rtree_table_get_node_count" rtree_table_get_node_count :: Rid -> IO CInt

-- | The parent of a node (0 at the top level), -1 for none. Virtual: of a node expanded or shown.
foreign import ccall safe "Rtree_table_get_parent" rtree_table_get_parent :: Rid -> CInt -> IO CInt

-- | Children of a node (0: the top-level nodes). Virtual: asks the application.
foreign import ccall safe "Rtree_table_get_child_count" rtree_table_get_child_count :: Rid -> CInt -> IO CInt

-- | The child of a node at `index`, or 0. Virtual: asks the application.
foreign import ccall safe "Rtree_table_get_child" rtree_table_get_child :: Rid -> CInt -> CInt -> IO CInt

-- | Level of a node: 0 at the top, -1 for none. Virtual: of a node expanded or shown.
foreign import ccall safe "Rtree_table_get_depth" rtree_table_get_depth :: Rid -> CInt -> IO CInt

-- | The text of a cell of a stored node, shown or not.
foreign import ccall safe "Rtree_table_set_node_cell" rtree_table_set_node_cell :: Rid -> CInt -> CInt -> CString -> IO ()

-- | The text of a cell of a node (virtual: asks the application). "" for none.
foreign import ccall safe "Rtree_table_get_node_cell" rtree_table_get_node_cell :: Rid -> CInt -> CInt -> IO CString

-- | An icon before the text of the first column (Ricon_get("folder"), any texture), R_INVALID_ID for none.
foreign import ccall safe "Rtree_table_set_node_icon" rtree_table_set_node_icon :: Rid -> CInt -> Rid -> IO ()

foreign import ccall safe "Rtree_table_get_node_icon" rtree_table_get_node_icon :: Rid -> CInt -> IO Rid

-- | A stored node shows a chevron before it has children
-- (HasChildren="true"): opening it calls the expanded callback, where the
-- application adds them (now, or later when they are loaded).
foreign import ccall safe "Rtree_table_set_node_has_children" rtree_table_set_node_has_children :: Rid -> CInt -> CInt -> IO ()

-- | Opens or closes a node (a node inside a closed one keeps the state it is given).
foreign import ccall safe "Rtree_table_set_expanded" rtree_table_set_expanded :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtree_table_is_expanded" rtree_table_is_expanded :: Rid -> CInt -> IO CInt

-- | Opens a node and every node under it (0: the whole tree). Virtual: asks for every node under it.
foreign import ccall safe "Rtree_table_expand_all" rtree_table_expand_all :: Rid -> CInt -> IO ()

-- | Closes a node and every node under it (0: the whole tree).
foreign import ccall safe "Rtree_table_collapse_all" rtree_table_collapse_all :: Rid -> CInt -> IO ()

-- | The node shown at a row, 0 for none.
foreign import ccall safe "Rtree_table_get_row_node" rtree_table_get_row_node :: Rid -> CInt -> IO CInt

-- | The row a node is shown at, -1 when it is inside a closed node (or does not exist).
foreign import ccall safe "Rtree_table_get_node_row" rtree_table_get_node_row :: Rid -> CInt -> IO CInt

-- | Opens the parents of a stored node and scrolls to it.
foreign import ccall safe "Rtree_table_reveal_node" rtree_table_reveal_node :: Rid -> CInt -> IO ()

-- | Reveals a node and makes it the selection (0: none); the selection callback is not called.
foreign import ccall safe "Rtree_table_select_node" rtree_table_select_node :: Rid -> CInt -> IO ()

-- | The node of the selected row (the last one clicked in multiple selection), 0 for none.
foreign import ccall safe "Rtree_table_get_selected_node" rtree_table_get_selected_node :: Rid -> IO CInt

-- | Called when the user or the application opens or closes a node (lazy loading).
foreign import ccall safe "Rtree_table_set_expanded_callback" rtree_table_set_expanded_callback :: Rid -> RTreeTableExpandCallback -> Ptr () -> IO ()

-- | Makes the tree virtual: the stored nodes are removed and the
-- application gives the tree with the callbacks, asked for the rows
-- drawn only. `has_children` may be NULL (the count is asked then).
-- `child_count` NULL makes the tree stored again, empty.
foreign import ccall safe "Rtree_table_set_virtual" rtree_table_set_virtual :: Rid -> RTreeTableChildCountCallback -> RTreeTableChildCallback -> RTreeTableHasChildrenCallback -> RTreeTableNodeTextCallback -> Ptr () -> IO ()

-- | Virtual tree: the icons of the nodes.
foreign import ccall safe "Rtree_table_set_icon_callback" rtree_table_set_icon_callback :: Rid -> RTreeTableNodeIconCallback -> Ptr () -> IO ()

-- | Virtual tree: the children of `node` changed (0: anything, after a
-- sort for instance). Their counts are asked again; the nodes that were
-- open stay open, found again by their numbers.
foreign import ccall safe "Rtree_table_refresh" rtree_table_refresh :: Rid -> CInt -> IO ()

-- | Vertical lines that join the children of a node (GuideLines="true").
foreign import ccall safe "Rtree_table_set_guide_lines" rtree_table_set_guide_lines :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtree_table_get_guide_lines" rtree_table_get_guide_lines :: Rid -> IO CInt

-- | Typing the first letters of a name goes to it (TypeSearch, on by default).
foreign import ccall safe "Rtree_table_set_type_search" rtree_table_set_type_search :: Rid -> CInt -> IO ()

-- | Sets the date (today when the picker is created). An invalid date is refused.
foreign import ccall safe "Rdate_picker_set_date" rdate_picker_set_date :: Rid -> CInt -> CInt -> CInt -> IO ()

foreign import ccall safe "Rdate_picker_get_date" rdate_picker_get_date :: Rid -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO ()

-- | The earliest and the latest dates that can be chosen; 0 for year leaves that side open.
foreign import ccall safe "Rdate_picker_set_range" rdate_picker_set_range :: Rid -> CInt -> CInt -> CInt -> CInt -> CInt -> CInt -> IO ()

-- | 0 = Sunday (default), 1 = Monday...
foreign import ccall safe "Rdate_picker_set_first_day_of_week" rdate_picker_set_first_day_of_week :: Rid -> CInt -> IO ()

-- | How the field writes the date: YYYY, MM, M, DD, D, MMMM (the name
-- of the month), MMM (its first three letters), dddd (the name of the day),
-- ddd; anything else is kept. Default "YYYY-MM-DD"; "D MMMM YYYY" gives "3 November 2026".
foreign import ccall safe "Rdate_picker_set_format" rdate_picker_set_format :: Rid -> CString -> IO ()

-- | The date as the field shows it (valid until the next call).
foreign import ccall safe "Rdate_picker_get_text" rdate_picker_get_text :: Rid -> IO CString

-- | Opens or closes the calendar.
foreign import ccall safe "Rdate_picker_set_open" rdate_picker_set_open :: Rid -> CInt -> IO ()

foreign import ccall safe "Rdate_picker_is_open" rdate_picker_is_open :: Rid -> IO CInt

foreign import ccall safe "Rdate_picker_set_changed_callback" rdate_picker_set_changed_callback :: Rid -> RDateChangedCallback -> Ptr () -> IO ()

-- | The time zone of the date, for the instants below; NULL or "" (default): the zone of the system. TimeZone="..." in XML.
foreign import ccall safe "Rdate_picker_set_time_zone" rdate_picker_set_time_zone :: Rid -> CString -> IO ()

foreign import ccall safe "Rdate_picker_get_time_zone" rdate_picker_get_time_zone :: Rid -> IO CString

-- | Shows the date an instant (seconds since 1970, UTC) has in the zone of the picker.
foreign import ccall safe "Rdate_picker_set_instant" rdate_picker_set_instant :: Rid -> CDouble -> IO ()

-- | The first instant of the date in the zone: its midnight (or, where the clocks skip midnight, the time they go to).
foreign import ccall safe "Rdate_picker_get_instant" rdate_picker_get_instant :: Rid -> IO CDouble

-- | One date (default) or a range of two. In the range mode the field
-- shows "first – last" in the Format of the picker (the placeholder while
-- there is no range) and the calendar shows two months unless
-- Rdate_picker_set_month_count says another number.
foreign import ccall safe "Rdate_picker_set_selection_mode" rdate_picker_set_selection_mode :: Rid -> RDateSelectionMode -> IO ()

foreign import ccall safe "Rdate_picker_get_selection_mode" rdate_picker_get_selection_mode :: Rid -> IO RDateSelectionMode

-- | Sets the range (no callback is called): the ends are swapped if the
-- first is the later, and kept inside the bounds of Rdate_picker_set_range.
-- The date (Rdate_picker_get_date) becomes the first day. Selection="YYYY-MM-DD/YYYY-MM-DD" in XML.
foreign import ccall safe "Rdate_picker_set_selection" rdate_picker_set_selection :: Rid -> CInt -> CInt -> CInt -> CInt -> CInt -> CInt -> IO ()

-- | The range, first and last day included; R_FALSE (and zeros) when there is none. Any pointer may be NULL.
foreign import ccall safe "Rdate_picker_get_selection" rdate_picker_get_selection :: Rid -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | No range any more: the field shows its placeholder.
foreign import ccall safe "Rdate_picker_clear_selection" rdate_picker_clear_selection :: Rid -> IO ()

-- | The range as instants of the time zone of the picker: the first
-- instant of the first day, and the first instant of the day after the
-- last one (an end excluded, so that the range holds its last day whole).
-- R_FALSE (and zeros) when there is no range.
foreign import ccall safe "Rdate_picker_get_selection_instants" rdate_picker_get_selection_instants :: Rid -> Ptr CDouble -> Ptr CDouble -> IO CInt

foreign import ccall safe "Rdate_picker_set_selection_callback" rdate_picker_set_selection_callback :: Rid -> RDateSelectionCallback -> Ptr () -> IO ()

-- | The months the calendar shows side by side, 1 to 3; 0 (default): 2 for a range, 1 for a date. Months="2" in XML.
foreign import ccall safe "Rdate_picker_set_month_count" rdate_picker_set_month_count :: Rid -> CInt -> IO ()

-- | The months the calendar shows (the default resolved).
foreign import ccall safe "Rdate_picker_get_month_count" rdate_picker_get_month_count :: Rid -> IO CInt

-- | The fewest and the most days a range chosen by the user can have,
-- both ends counted (2 days = 1 night); 0: no limit. The days that would
-- break them cannot be clicked as the second end. MinDays, MaxDays in XML.
foreign import ccall safe "Rdate_picker_set_selection_limits" rdate_picker_set_selection_limits :: Rid -> CInt -> CInt -> IO ()

-- | Shown, dimmed, while a range picker has no range; NULL: "Start date – End date" (Raven.DateRangePlaceholder).
foreign import ccall safe "Rdate_picker_set_placeholder" rdate_picker_set_placeholder :: Rid -> CString -> IO ()

-- | Adds a preset to the column at the left of the calendar: a click
-- chooses its range at once. Presets="Today|Yesterday|Last7Days|Last30Days|ThisMonth|LastMonth"
-- in XML adds those computed from the day they are used (their names: Raven.DatePresetToday...).
foreign import ccall safe "Rdate_picker_add_preset" rdate_picker_add_preset :: Rid -> CString -> CInt -> CInt -> CInt -> CInt -> CInt -> CInt -> IO ()

foreign import ccall safe "Rdate_picker_clear_presets" rdate_picker_clear_presets :: Rid -> IO ()

foreign import ccall safe "Rdate_picker_get_preset_count" rdate_picker_get_preset_count :: Rid -> IO CInt

foreign import ccall safe "Rtime_picker_set_time" rtime_picker_set_time :: Rid -> CInt -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtime_picker_get_time" rtime_picker_get_time :: Rid -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO ()

foreign import ccall safe "Rtime_picker_set_seconds_visible" rtime_picker_set_seconds_visible :: Rid -> CInt -> IO ()

-- | Step of the minutes for the arrows and the wheel (default 1).
foreign import ccall safe "Rtime_picker_set_minute_step" rtime_picker_set_minute_step :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtime_picker_set_changed_callback" rtime_picker_set_changed_callback :: Rid -> RTimeChangedCallback -> Ptr () -> IO ()

-- | 12 or 24 hours for this picker; R_CLOCK_AUTO (default): the clock of the locale. Clock="Auto|12|24" in XML.
foreign import ccall safe "Rtime_picker_set_clock" rtime_picker_set_clock :: Rid -> RClock -> IO ()

foreign import ccall safe "Rtime_picker_get_clock" rtime_picker_get_clock :: Rid -> IO RClock

-- | The time as the field shows it: "3:05 PM", "15:05", with the zone when it is shown (valid until the next call).
foreign import ccall safe "Rtime_picker_get_text" rtime_picker_get_text :: Rid -> IO CString

-- | The time zone of the time ("America/New_York", see
-- Rtimezone_is_valid); NULL or "" (default): the zone of the system. An
-- unknown zone is refused. TimeZone="..." in XML.
foreign import ccall safe "Rtime_picker_set_time_zone" rtime_picker_set_time_zone :: Rid -> CString -> IO ()

-- | The zone set, "" for none.
foreign import ccall safe "Rtime_picker_get_time_zone" rtime_picker_get_time_zone :: Rid -> IO CString

-- | Writes the zone after the time ("EST", "CET", "UTC+3"). ShowTimeZone="true" in XML.
foreign import ccall safe "Rtime_picker_set_time_zone_visible" rtime_picker_set_time_zone_visible :: Rid -> CInt -> IO ()

-- | The day of the time, for its zone (month 1 to 12); year 0: today (default). Date="YYYY-MM-DD" in XML.
foreign import ccall safe "Rtime_picker_set_date" rtime_picker_set_date :: Rid -> CInt -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtime_picker_get_date" rtime_picker_get_date :: Rid -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO ()

-- | Shows an instant (seconds since 1970, UTC) in the zone of the picker: its day and its time.
foreign import ccall safe "Rtime_picker_set_instant" rtime_picker_set_instant :: Rid -> CDouble -> IO ()

-- | The instant the day and the time are in the zone. A time the
-- clocks skipped is moved forward, a time they repeated is the first
-- (see Rtimezone_from_local).
foreign import ccall safe "Rtime_picker_get_instant" rtime_picker_get_instant :: Rid -> IO CDouble

-- | Shows a message for `seconds` (0 or less: until Rtoast_hide), with the kind and button set now.
foreign import ccall safe "Rtoast_show" rtoast_show :: Rid -> CString -> CDouble -> IO ()

-- | Same, with a kind of its own (the kind set by Rtoast_set_kind is left as it is).
foreign import ccall safe "Rtoast_show_kind" rtoast_show_kind :: Rid -> CString -> RToastKind -> CDouble -> IO ()

-- | Hides the newest message shown; the next one waiting comes.
foreign import ccall safe "Rtoast_hide" rtoast_hide :: Rid -> IO ()

-- | Hides every message, and forgets those waiting.
foreign import ccall safe "Rtoast_clear" rtoast_clear :: Rid -> IO ()

foreign import ccall safe "Rtoast_is_shown" rtoast_is_shown :: Rid -> IO CInt

-- | Returns: The messages shown and waiting.
foreign import ccall safe "Rtoast_get_count" rtoast_get_count :: Rid -> IO CInt

-- | Returns: The newest message shown (the last one, once hidden; the clicked one in the action callback).
foreign import ccall safe "Rtoast_get_text" rtoast_get_text :: Rid -> IO CString

foreign import ccall safe "Rtoast_set_queue" rtoast_set_queue :: Rid -> RToastQueue -> IO ()

foreign import ccall safe "Rtoast_get_queue" rtoast_get_queue :: Rid -> IO RToastQueue

-- | How many messages a R_TOAST_STACK shows at once (default 3).
foreign import ccall safe "Rtoast_set_max_visible" rtoast_set_max_visible :: Rid -> CInt -> IO ()

-- | The kind of the next messages (and of the message shown, with R_TOAST_REPLACE).
foreign import ccall safe "Rtoast_set_kind" rtoast_set_kind :: Rid -> RToastKind -> IO ()

-- | A button at the end of the next messages ("Undo"); NULL or "" removes it.
foreign import ccall safe "Rtoast_set_action_text" rtoast_set_action_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rtoast_set_action_callback" rtoast_set_action_callback :: Rid -> RToastCallback -> Ptr () -> IO ()

-- | Replaces the items: their texts separated by '|'.
foreign import ccall safe "Rbreadcrumb_set_items" rbreadcrumb_set_items :: Rid -> CString -> IO ()

-- | Returns: The index of the new item, at the end.
foreign import ccall safe "Rbreadcrumb_add_item" rbreadcrumb_add_item :: Rid -> CString -> IO CInt

-- | Keeps the first `count` items: Rbreadcrumb_truncate(b, index + 1) goes back to the item clicked.
foreign import ccall safe "Rbreadcrumb_truncate" rbreadcrumb_truncate :: Rid -> CInt -> IO ()

foreign import ccall safe "Rbreadcrumb_get_item_count" rbreadcrumb_get_item_count :: Rid -> IO CInt

foreign import ccall safe "Rbreadcrumb_get_item_text" rbreadcrumb_get_item_text :: Rid -> CInt -> IO CString

foreign import ccall safe "Rbreadcrumb_set_clicked_callback" rbreadcrumb_set_clicked_callback :: Rid -> RBreadcrumbCallback -> Ptr () -> IO ()

-- | The score, from 0 to the number of stars.
foreign import ccall safe "Rrating_set_value" rrating_set_value :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rrating_get_value" rrating_get_value :: Rid -> IO CFloat

-- | Number of stars (default 5, at most 20).
foreign import ccall safe "Rrating_set_max" rrating_set_max :: Rid -> CInt -> IO ()

foreign import ccall safe "Rrating_get_max" rrating_get_max :: Rid -> IO CInt

-- | Half stars can be chosen (a whole star by default).
foreign import ccall safe "Rrating_set_allow_half" rrating_set_allow_half :: Rid -> CInt -> IO ()

-- | Shown only, the user cannot change it.
foreign import ccall safe "Rrating_set_read_only" rrating_set_read_only :: Rid -> CInt -> IO ()

-- | Size of a star (default 18).
foreign import ccall safe "Rrating_set_star_size" rrating_set_star_size :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rrating_set_changed_callback" rrating_set_changed_callback :: Rid -> RRatingChangedCallback -> Ptr () -> IO ()

foreign import ccall safe "Rpagination_set_page_count" rpagination_set_page_count :: Rid -> CInt -> IO ()

foreign import ccall safe "Rpagination_get_page_count" rpagination_get_page_count :: Rid -> IO CInt

foreign import ccall safe "Rpagination_set_page" rpagination_set_page :: Rid -> CInt -> IO ()

foreign import ccall safe "Rpagination_get_page" rpagination_get_page :: Rid -> IO CInt

-- | Page numbers shown around the current one (default 1).
foreign import ccall safe "Rpagination_set_siblings" rpagination_set_siblings :: Rid -> CInt -> IO ()

foreign import ccall safe "Rpagination_set_changed_callback" rpagination_set_changed_callback :: Rid -> RPageChangedCallback -> Ptr () -> IO ()

foreign import ccall safe "Rplot_set_title" rplot_set_title :: Rid -> CString -> IO ()

foreign import ccall safe "Rplot_get_title" rplot_get_title :: Rid -> IO CString

-- | Adds a series (its name in the legend; NULL or "": not in the legend). Returns its index.
foreign import ccall safe "Rplot_add_series" rplot_add_series :: Rid -> CString -> IO CInt

foreign import ccall safe "Rplot_remove_series" rplot_remove_series :: Rid -> CInt -> IO ()

-- | Removes every series and every drag line.
foreign import ccall safe "Rplot_clear" rplot_clear :: Rid -> IO ()

foreign import ccall safe "Rplot_get_series_count" rplot_get_series_count :: Rid -> IO CInt

foreign import ccall safe "Rplot_set_series_name" rplot_set_series_name :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rplot_get_series_name" rplot_get_series_name :: Rid -> CInt -> IO CString

-- | Replaces the points of a series with `count` points, copied.
-- x The X of the points, or NULL: 0, 1, 2...
-- y The Y of the points. NaN leaves a gap in the line.
foreign import ccall safe "Rplot_set_series_data" rplot_set_series_data :: Rid -> CInt -> Ptr CDouble -> Ptr CDouble -> CInt -> IO ()

-- | Adds points after those of a series (x NULL: numbered after the last one).
foreign import ccall safe "Rplot_append_series_data" rplot_append_series_data :: Rid -> CInt -> Ptr CDouble -> Ptr CDouble -> CInt -> IO ()

-- | Adds one point after those of a series.
foreign import ccall safe "Rplot_add_point" rplot_add_point :: Rid -> CInt -> CDouble -> CDouble -> IO ()

foreign import ccall safe "Rplot_clear_series_data" rplot_clear_series_data :: Rid -> CInt -> IO ()

foreign import ccall safe "Rplot_get_point_count" rplot_get_point_count :: Rid -> CInt -> IO CInt

-- | One point of a series. Returns R_FALSE when there is no such point.
foreign import ccall safe "Rplot_get_point" rplot_get_point :: Rid -> CInt -> CInt -> Ptr CDouble -> Ptr CDouble -> IO CInt

-- | Keeps only the last `max` points of a series, for data that streams in (0: all of them, the default).
foreign import ccall safe "Rplot_set_series_max_points" rplot_set_series_max_points :: Rid -> CInt -> CInt -> IO ()

-- | The color of a series (by default the next one of a palette of ten).
foreign import ccall safe "Rplot_set_series_color" rplot_set_series_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | How the line is drawn and how wide (default solid, 1.75; width 0 keeps the width).
foreign import ccall safe "Rplot_set_series_line" rplot_set_series_line :: Rid -> CInt -> RPlotLine -> CFloat -> IO ()

-- | The mark on each point and its radius (default none, 4; size 0 keeps the size).
foreign import ccall safe "Rplot_set_series_marker" rplot_set_series_marker :: Rid -> CInt -> RPlotMarker -> CFloat -> IO ()

-- | Filled markers (the default) or only their outline.
foreign import ccall safe "Rplot_set_series_marker_filled" rplot_set_series_marker_filled :: Rid -> CInt -> CInt -> IO ()

-- | Draws the line in steps: along at the height of a point, then up or down to the next.
foreign import ccall safe "Rplot_set_series_step" rplot_set_series_step :: Rid -> CInt -> CInt -> IO ()

-- | Shades the area between the line and zero, at this opacity (0: none, the default).
foreign import ccall safe "Rplot_set_series_fill" rplot_set_series_fill :: Rid -> CInt -> CFloat -> IO ()

-- | The axes a series is drawn against: R_PLOT_X or R_PLOT_X2, R_PLOT_Y or R_PLOT_Y2.
foreign import ccall safe "Rplot_set_series_axes" rplot_set_series_axes :: Rid -> CInt -> RPlotAxis -> RPlotAxis -> IO ()

-- | Shows or hides a series (the user does it with a click on its name in the legend).
foreign import ccall safe "Rplot_set_series_visible" rplot_set_series_visible :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rplot_is_series_visible" rplot_is_series_visible :: Rid -> CInt -> IO CInt

-- | The name written along an axis.
foreign import ccall safe "Rplot_set_axis_label" rplot_set_axis_label :: Rid -> RPlotAxis -> CString -> IO ()

foreign import ccall safe "Rplot_get_axis_label" rplot_get_axis_label :: Rid -> RPlotAxis -> IO CString

foreign import ccall safe "Rplot_set_axis_scale" rplot_set_axis_scale :: Rid -> RPlotAxis -> RPlotScale -> IO ()

foreign import ccall safe "Rplot_get_axis_scale" rplot_get_axis_scale :: Rid -> RPlotAxis -> IO RPlotScale

-- | R_PLOT_SCALE_SYMLOG: the axis is linear from -threshold to threshold (default 1).
foreign import ccall safe "Rplot_set_axis_linear_threshold" rplot_set_axis_linear_threshold :: Rid -> RPlotAxis -> CDouble -> IO ()

-- | Shows this range of an axis; the axis then stops following the data.
foreign import ccall safe "Rplot_set_axis_range" rplot_set_axis_range :: Rid -> RPlotAxis -> CDouble -> CDouble -> IO ()

-- | The range an axis shows now (after the user moved or zoomed it).
foreign import ccall safe "Rplot_get_axis_range" rplot_get_axis_range :: Rid -> RPlotAxis -> Ptr CDouble -> Ptr CDouble -> IO ()

-- | The axis is fitted to the data whenever it changes (the default, until the view is moved; a double click turns it on again).
foreign import ccall safe "Rplot_set_axis_auto_fit" rplot_set_axis_auto_fit :: Rid -> RPlotAxis -> CInt -> IO ()

foreign import ccall safe "Rplot_is_axis_auto_fit" rplot_is_axis_auto_fit :: Rid -> RPlotAxis -> IO CInt

-- | How the labels of an axis are written: a printf format for one double ("%.1f s", "%g"), NULL: chosen from the ticks.
foreign import ccall safe "Rplot_set_axis_format" rplot_set_axis_format :: Rid -> RPlotAxis -> CString -> IO ()

-- | 1: shown, 0: hidden, -1: R_PLOT_X and R_PLOT_Y always, the second axes when something uses them (the default).
foreign import ccall safe "Rplot_set_axis_visible" rplot_set_axis_visible :: Rid -> RPlotAxis -> CInt -> IO ()

-- | Lines across the data at the ticks of an axis (on for R_PLOT_X and R_PLOT_Y).
foreign import ccall safe "Rplot_set_axis_grid" rplot_set_axis_grid :: Rid -> RPlotAxis -> CInt -> IO ()

-- | The values grow the other way (to the left, or down).
foreign import ccall safe "Rplot_set_axis_inverted" rplot_set_axis_inverted :: Rid -> RPlotAxis -> CInt -> IO ()

-- | The user cannot move or zoom this axis (the application still can).
foreign import ccall safe "Rplot_set_axis_locked" rplot_set_axis_locked :: Rid -> RPlotAxis -> CInt -> IO ()

-- | Fits every axis that is not locked to the data, and has them follow it again (what a double click does).
foreign import ccall safe "Rplot_fit" rplot_fit :: Rid -> IO ()

-- | Where the legend is (default R_PLOT_LEGEND_TOP_RIGHT).
foreign import ccall safe "Rplot_set_legend" rplot_set_legend :: Rid -> RPlotLegend -> IO ()

-- | Lines across the data through the pointer.
foreign import ccall safe "Rplot_set_crosshair" rplot_set_crosshair :: Rid -> CInt -> IO ()

-- | The coordinates of the pointer in a corner of the data (on by default).
foreign import ccall safe "Rplot_set_mouse_text" rplot_set_mouse_text :: Rid -> CInt -> IO ()

-- | The values of the point under the pointer, written next to it (on by default).
foreign import ccall safe "Rplot_set_tooltips" rplot_set_tooltips :: Rid -> CInt -> IO ()

-- | Where the pointer is, in the units of R_PLOT_X and R_PLOT_Y. Returns R_TRUE when it is over the data.
foreign import ccall safe "Rplot_get_mouse_position" rplot_get_mouse_position :: Rid -> Ptr CDouble -> Ptr CDouble -> IO CInt

-- | Where a point of the data (R_PLOT_X, R_PLOT_Y) is in the widget, in logical units from its corner.
foreign import ccall safe "Rplot_data_to_point" rplot_data_to_point :: Rid -> CDouble -> CDouble -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | The data (R_PLOT_X, R_PLOT_Y) at a point of the widget, in logical units from its corner.
foreign import ccall safe "Rplot_point_to_data" rplot_point_to_data :: Rid -> CFloat -> CFloat -> Ptr CDouble -> Ptr CDouble -> IO ()

-- | Adds a line across the data that the user drags: vertical at an X
-- (axis R_PLOT_X or R_PLOT_X2), horizontal at a Y (R_PLOT_Y or R_PLOT_Y2).
-- Its value is written on it, after `label` (may be NULL). Returns its index.
foreign import ccall safe "Rplot_add_drag_line" rplot_add_drag_line :: Rid -> RPlotAxis -> CDouble -> CString -> IO CInt

foreign import ccall safe "Rplot_remove_drag_line" rplot_remove_drag_line :: Rid -> CInt -> IO ()

foreign import ccall safe "Rplot_get_drag_line_count" rplot_get_drag_line_count :: Rid -> IO CInt

foreign import ccall safe "Rplot_set_drag_line_value" rplot_set_drag_line_value :: Rid -> CInt -> CDouble -> IO ()

foreign import ccall safe "Rplot_get_drag_line_value" rplot_get_drag_line_value :: Rid -> CInt -> IO CDouble

-- | The color of a drag line (by default the accent of the theme).
foreign import ccall safe "Rplot_set_drag_line_color" rplot_set_drag_line_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rplot_set_view_changed_callback" rplot_set_view_changed_callback :: Rid -> RPlotViewCallback -> Ptr () -> IO ()

foreign import ccall safe "Rplot_set_drag_line_callback" rplot_set_drag_line_callback :: Rid -> RPlotDragLineCallback -> Ptr () -> IO ()

foreign import ccall safe "Rplot_set_series_toggled_callback" rplot_set_series_toggled_callback :: Rid -> RPlotSeriesCallback -> Ptr () -> IO ()

-- | A chart of a kind (Rwidget_create(R_WIDGET_CHART) makes a pie).
foreign import ccall safe "Rchart_create" rchart_create :: RChartKind -> IO Rid

foreign import ccall safe "Rchart_set_kind" rchart_set_kind :: Rid -> RChartKind -> IO ()

foreign import ccall safe "Rchart_get_kind" rchart_get_kind :: Rid -> IO RChartKind

-- | The title over a pie, a donut or a heatmap, under the value of a gauge (a sparkline only tells it to screen readers).
foreign import ccall safe "Rchart_set_title" rchart_set_title :: Rid -> CString -> IO ()

foreign import ccall safe "Rchart_get_title" rchart_get_title :: Rid -> IO CString

-- | How the values are written (the gauge, the middle of a donut, what
-- the pointer shows): a printf format for one double with its unit, "%.0f%%",
-- "$%.2f". NULL: whole numbers as they are, others with up to two decimals.
foreign import ccall safe "Rchart_set_format" rchart_set_format :: Rid -> CString -> IO ()

-- | The color of the arc of a gauge outside any band, and of the line of a sparkline (default: the accent).
foreign import ccall safe "Rchart_set_color" rchart_set_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | The legend: the slices beside a pie or a donut, the scale of colors under a heatmap (shown by default).
foreign import ccall safe "Rchart_set_legend" rchart_set_legend :: Rid -> CInt -> IO ()

-- | Removes the slices, the bands, the grid and the values.
foreign import ccall safe "Rchart_clear" rchart_clear :: Rid -> IO ()

-- | What is under the pointer: a slice, a point of a sparkline, or a
-- cell of a heatmap as row * columns + column; -1 for nothing.
foreign import ccall safe "Rchart_get_hovered" rchart_get_hovered :: Rid -> IO CInt

-- | Adds a slice (a value of 0 or more). Returns its index, -1 when the value is not valid.
foreign import ccall safe "Rchart_add_slice" rchart_add_slice :: Rid -> CString -> CDouble -> IO CInt

foreign import ccall safe "Rchart_remove_slice" rchart_remove_slice :: Rid -> CInt -> IO ()

foreign import ccall safe "Rchart_get_slice_count" rchart_get_slice_count :: Rid -> IO CInt

foreign import ccall safe "Rchart_set_slice_value" rchart_set_slice_value :: Rid -> CInt -> CDouble -> IO ()

foreign import ccall safe "Rchart_get_slice_value" rchart_get_slice_value :: Rid -> CInt -> IO CDouble

foreign import ccall safe "Rchart_set_slice_label" rchart_set_slice_label :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rchart_get_slice_label" rchart_get_slice_label :: Rid -> CInt -> IO CString

-- | The color of a slice; an alpha of 0 gives it back its color of the palette.
foreign import ccall safe "Rchart_set_slice_color" rchart_set_slice_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | The sum of the values of the slices.
foreign import ccall safe "Rchart_get_total" rchart_get_total :: Rid -> IO CDouble

-- | The slice lifted as selected, or -1 for none (the user selects one with a click).
foreign import ccall safe "Rchart_set_selected" rchart_set_selected :: Rid -> CInt -> IO ()

foreign import ccall safe "Rchart_get_selected" rchart_get_selected :: Rid -> IO CInt

-- | The hole of a donut, as a part of its radius, from 0.2 to 0.9 (default 0.62).
foreign import ccall safe "Rchart_set_hole" rchart_set_hole :: Rid -> CFloat -> IO ()

-- | What the middle of a donut shows when the pointer is not over a
-- slice: `text` in large (NULL or "": the total) over `caption` in small
-- (NULL or "": none).
foreign import ccall safe "Rchart_set_center_text" rchart_set_center_text :: Rid -> CString -> CString -> IO ()

foreign import ccall safe "Rchart_set_slice_clicked_callback" rchart_set_slice_clicked_callback :: Rid -> RChartSliceCallback -> Ptr () -> IO ()

-- | The range of a gauge (default 0 to 100), and a fixed range for the
-- colors of a heatmap and the height of a sparkline, which otherwise follow
-- their values. min == max goes back to these defaults.
foreign import ccall safe "Rchart_set_range" rchart_set_range :: Rid -> CDouble -> CDouble -> IO ()

-- | The range in use now (a gauge's, or the one of the values of a heatmap or a sparkline).
foreign import ccall safe "Rchart_get_range" rchart_get_range :: Rid -> Ptr CDouble -> Ptr CDouble -> IO ()

-- | The value of a gauge, kept within its range when drawn.
foreign import ccall safe "Rchart_set_value" rchart_set_value :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rchart_get_value" rchart_get_value :: Rid -> IO CDouble

-- | Colors a part of the range of a gauge (an alpha of 0: the success,
-- warning and danger colors of the theme, one after the other). The arc
-- takes the color of the band its value is in. Returns the index of the band.
foreign import ccall safe "Rchart_add_band" rchart_add_band :: Rid -> CDouble -> CDouble -> CFloat -> CFloat -> CFloat -> CFloat -> IO CInt

foreign import ccall safe "Rchart_clear_bands" rchart_clear_bands :: Rid -> IO ()

foreign import ccall safe "Rchart_get_band_count" rchart_get_band_count :: Rid -> IO CInt

-- | The cells of a heatmap: `rows` x `columns` values, row after row,
-- copied (NULL: all 0). NaN leaves a cell empty.
foreign import ccall safe "Rchart_set_grid" rchart_set_grid :: Rid -> CInt -> CInt -> Ptr CFloat -> IO ()

foreign import ccall safe "Rchart_get_row_count" rchart_get_row_count :: Rid -> IO CInt

foreign import ccall safe "Rchart_get_column_count" rchart_get_column_count :: Rid -> IO CInt

foreign import ccall safe "Rchart_set_cell" rchart_set_cell :: Rid -> CInt -> CInt -> CFloat -> IO ()

foreign import ccall safe "Rchart_get_cell" rchart_get_cell :: Rid -> CInt -> CInt -> IO CFloat

-- | The names of the rows, separated by '|': "Mon|Tue|Wed" (shown at their left).
foreign import ccall safe "Rchart_set_row_labels" rchart_set_row_labels :: Rid -> CString -> IO ()

-- | The names of the columns, separated by '|' (shown over them, as many as fit).
foreign import ccall safe "Rchart_set_column_labels" rchart_set_column_labels :: Rid -> CString -> IO ()

-- | The name of a row or of a column, "" when it has none.
foreign import ccall safe "Rchart_get_row_label" rchart_get_row_label :: Rid -> CInt -> IO CString

foreign import ccall safe "Rchart_get_column_label" rchart_get_column_label :: Rid -> CInt -> IO CString

-- | The colors of the lowest and of the highest values of a heatmap (default: a tint of the accent, the accent).
foreign import ccall safe "Rchart_set_color_scale" rchart_set_color_scale :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rchart_set_cell_clicked_callback" rchart_set_cell_clicked_callback :: Rid -> RChartCellCallback -> Ptr () -> IO ()

-- | The values of a sparkline, copied. NaN leaves a gap.
foreign import ccall safe "Rchart_set_values" rchart_set_values :: Rid -> Ptr CFloat -> CInt -> IO ()

-- | Adds a value after the others, for live data; only the last `max_count` are kept (0: all of them).
foreign import ccall safe "Rchart_push_value" rchart_push_value :: Rid -> CFloat -> CInt -> IO ()

foreign import ccall safe "Rchart_get_value_count" rchart_get_value_count :: Rid -> IO CInt

foreign import ccall safe "Rchart_get_value_at" rchart_get_value_at :: Rid -> CInt -> IO CFloat

-- | Shades the area under the line of a sparkline (on by default).
foreign import ccall safe "Rchart_set_fill" rchart_set_fill :: Rid -> CInt -> IO ()

-- | A dot on the last value of a sparkline (on by default).
foreign import ccall safe "Rchart_set_marker" rchart_set_marker :: Rid -> CInt -> IO ()

-- | R_TRUE when PDFium can be loaded (it is, the first time this is asked).
foreign import ccall safe "Rpdf_is_available" rpdf_is_available :: IO CInt

-- | Shows a PDF file. `password` may be NULL. Returns R_FALSE when it
-- cannot: Rpdf_view_get_status tells why (a password is needed, not a
-- PDF, no PDFium). The view then shows that instead of pages.
foreign import ccall safe "Rpdf_view_load_file" rpdf_view_load_file :: Rid -> CString -> CString -> IO CInt

-- | Same as Rpdf_view_load_file, from bytes in memory (copied).
foreign import ccall safe "Rpdf_view_load_memory" rpdf_view_load_memory :: Rid -> CString -> CSize -> CString -> IO CInt

-- | Closes the document: the view is empty.
foreign import ccall safe "Rpdf_view_close" rpdf_view_close :: Rid -> IO ()

foreign import ccall safe "Rpdf_view_get_status" rpdf_view_get_status :: Rid -> IO RPdfStatus

foreign import ccall safe "Rpdf_view_get_page_count" rpdf_view_get_page_count :: Rid -> IO CInt

-- | Size of a page in points (1/72 inch), as it is shown (its rotation applied).
foreign import ccall safe "Rpdf_view_get_page_size" rpdf_view_get_page_size :: Rid -> CInt -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Scrolls to the top of a page; it becomes the current page.
foreign import ccall safe "Rpdf_view_set_page" rpdf_view_set_page :: Rid -> CInt -> IO ()

-- | The current page: the one a third down the view.
foreign import ccall safe "Rpdf_view_get_page" rpdf_view_get_page :: Rid -> IO CInt

-- | A zoom of its own (1: the printed size): the fit becomes R_PDF_FIT_NONE.
foreign import ccall safe "Rpdf_view_set_zoom" rpdf_view_set_zoom :: Rid -> CFloat -> IO ()

-- | The zoom the pages show at, the one a fit gives included.
foreign import ccall safe "Rpdf_view_get_zoom" rpdf_view_get_zoom :: Rid -> IO CFloat

foreign import ccall safe "Rpdf_view_set_fit" rpdf_view_set_fit :: Rid -> RPdfFit -> IO ()

foreign import ccall safe "Rpdf_view_get_fit" rpdf_view_get_fit :: Rid -> IO RPdfFit

-- | The title of the document (its information), "" when it has none.
foreign import ccall safe "Rpdf_view_get_title" rpdf_view_get_title :: Rid -> IO CString

-- | The text of a page (UTF-8), to search it or copy it. Valid until
-- the next call for this view.
foreign import ccall safe "Rpdf_view_get_page_text" rpdf_view_get_page_text :: Rid -> CInt -> IO CString

foreign import ccall safe "Rpdf_view_set_page_changed_callback" rpdf_view_set_page_changed_callback :: Rid -> RPdfPageChangedCallback -> Ptr () -> IO ()

foreign import ccall safe "Rcarousel_create" rcarousel_create :: IO Rid

-- | Shows a page, gliding to it when `animated` (and the animations
-- are on), at once otherwise. The page changed callback is not called.
foreign import ccall safe "Rcarousel_set_page" rcarousel_set_page :: Rid -> CInt -> CInt -> IO ()

-- | The page shown, -1 when the carousel has none.
foreign import ccall safe "Rcarousel_get_page" rcarousel_get_page :: Rid -> IO CInt

-- | Its children.
foreign import ccall safe "Rcarousel_get_page_count" rcarousel_get_page_count :: Rid -> IO CInt

-- | Glides to the next / previous page; nothing at the last / first one unless it loops.
foreign import ccall safe "Rcarousel_next" rcarousel_next :: Rid -> IO ()

foreign import ccall safe "Rcarousel_prev" rcarousel_prev :: Rid -> IO ()

-- | R_TRUE: after the last page comes the first one, and before the first the last (default R_FALSE).
foreign import ccall safe "Rcarousel_set_loop" rcarousel_set_loop :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcarousel_get_loop" rcarousel_get_loop :: Rid -> IO CInt

-- | Goes to the next page by itself every `seconds` (0: never, the
-- default); after the last page it comes back to the first. It waits
-- while the pointer is on the carousel, while the pages are dragged and
-- while the keyboard is in it; a page chosen by the user starts the
-- interval again.
foreign import ccall safe "Rcarousel_set_autoplay" rcarousel_set_autoplay :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rcarousel_get_autoplay" rcarousel_get_autoplay :: Rid -> IO CDouble

-- | The dots along the bottom edge (the right edge when vertical), one per page (default R_TRUE).
foreign import ccall safe "Rcarousel_set_indicators_visible" rcarousel_set_indicators_visible :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcarousel_get_indicators_visible" rcarousel_get_indicators_visible :: Rid -> IO CInt

-- | The previous / next buttons shown while the pointer is on the carousel (default R_TRUE).
foreign import ccall safe "Rcarousel_set_arrows_visible" rcarousel_set_arrows_visible :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcarousel_get_arrows_visible" rcarousel_get_arrows_visible :: Rid -> IO CInt

-- | R_HORIZONTAL: the pages side by side (default); R_VERTICAL: one above the other.
foreign import ccall safe "Rcarousel_set_orientation" rcarousel_set_orientation :: Rid -> ROrientation -> IO ()

foreign import ccall safe "Rcarousel_get_orientation" rcarousel_get_orientation :: Rid -> IO ROrientation

foreign import ccall safe "Rcarousel_set_page_changed_callback" rcarousel_set_page_changed_callback :: Rid -> RCarouselPageChangedCallback -> Ptr () -> IO ()

-- | Prints the document shown (see Rpdf_print); the job is named after its title.
foreign import ccall safe "Rpdf_view_print" rpdf_view_print :: Rid -> Ptr RPdfPrintDesc -> IO CInt

foreign import ccall safe "Rmap_view_create" rmap_view_create :: IO Rid

-- | Centers the map on a place. The latitude is held within +/-85.0511; the longitude wraps.
foreign import ccall safe "Rmap_view_set_center" rmap_view_set_center :: Rid -> CDouble -> CDouble -> IO ()

-- | The place at the middle of the map (longitude from -180 to 180).
foreign import ccall safe "Rmap_view_get_center" rmap_view_get_center :: Rid -> Ptr CDouble -> Ptr CDouble -> IO ()

-- | The zoom: 0 shows the whole world in one tile, each step doubles the scale. Fractions are allowed.
foreign import ccall safe "Rmap_view_set_zoom" rmap_view_set_zoom :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rmap_view_get_zoom" rmap_view_get_zoom :: Rid -> IO CDouble

-- | The zooms the user can reach (default 0 to 19, at most 0 to 24). Tiles are asked for at whole zooms of this range.
foreign import ccall safe "Rmap_view_set_zoom_range" rmap_view_set_zoom_range :: Rid -> CDouble -> CDouble -> IO ()

foreign import ccall safe "Rmap_view_get_zoom_range" rmap_view_get_zoom_range :: Rid -> Ptr CDouble -> Ptr CDouble -> IO ()

-- | Glides to a place and a zoom (at once when animations are off).
foreign import ccall safe "Rmap_view_animate_to" rmap_view_animate_to :: Rid -> CDouble -> CDouble -> CDouble -> IO ()

-- | The place at a point of the widget.
foreign import ccall safe "Rmap_view_screen_to_latlon" rmap_view_screen_to_latlon :: Rid -> CFloat -> CFloat -> Ptr CDouble -> Ptr CDouble -> IO ()

-- | Where a place is in the widget (of the copies of the world side by side, the one nearest the middle).
foreign import ccall safe "Rmap_view_latlon_to_screen" rmap_view_latlon_to_screen :: Rid -> CDouble -> CDouble -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Called once for each tile the map needs. Answer with
-- Rmap_view_set_tile, Rmap_view_set_tile_data or Rmap_view_set_tile_failed,
-- at once or later. Setting it forgets the tiles of the previous source.
foreign import ccall safe "Rmap_view_set_tile_callback" rmap_view_set_tile_callback :: Rid -> RMapTileCallback -> Ptr () -> IO ()

-- | Called when a tile asked for and not answered yet is no longer wanted (the user went elsewhere). Optional.
foreign import ccall safe "Rmap_view_set_tile_cancel_callback" rmap_view_set_tile_cancel_callback :: Rid -> RMapTileCallback -> Ptr () -> IO ()

-- | The pixels of a tile: `width` x `height` RGBA8, tightly packed
-- (they are copied; any size, shown at the tile size). Thread-safe: from
-- another thread it is applied on the UI thread during the next frame.
foreign import ccall safe "Rmap_view_set_tile" rmap_view_set_tile :: Rid -> CInt -> CInt -> CInt -> Ptr Word8 -> CInt -> CInt -> IO ()

-- | A tile as the bytes of an image file (PNG, JPEG...), decoded on the calling thread. Thread-safe.
foreign import ccall safe "Rmap_view_set_tile_data" rmap_view_set_tile_data :: Rid -> CInt -> CInt -> CInt -> Ptr () -> CSize -> IO ()

-- | There is no such tile: the coarser one stays shown in its place. Thread-safe.
foreign import ccall safe "Rmap_view_set_tile_failed" rmap_view_set_tile_failed :: Rid -> CInt -> CInt -> CInt -> IO ()

-- | Reads the tiles from files instead of asking for them: a path
-- where {z}, {x} and {y} are replaced ({-y}: the row counted from the
-- south, as in TMS and MBTiles). The files are read and decoded on a
-- worker thread; a missing file is a tile that failed. NULL or "": the
-- tile callback again. Local files only.
foreign import ccall safe "Rmap_view_set_tile_path" rmap_view_set_tile_path :: Rid -> CString -> IO ()

foreign import ccall safe "Rmap_view_get_tile_path" rmap_view_get_tile_path :: Rid -> IO CString

-- | Logical size of a tile at a whole zoom (default 256, from 16 to 1024): larger tiles show the map larger.
foreign import ccall safe "Rmap_view_set_tile_size" rmap_view_set_tile_size :: Rid -> CInt -> IO ()

foreign import ccall safe "Rmap_view_get_tile_size" rmap_view_get_tile_size :: Rid -> IO CInt

-- | Memory the decoded tiles may take, in bytes (default 64 MiB). The tiles on screen are always kept.
foreign import ccall safe "Rmap_view_set_cache_size" rmap_view_set_cache_size :: Rid -> CSize -> IO ()

-- | Memory the decoded tiles take now, in bytes.
foreign import ccall safe "Rmap_view_get_cache_usage" rmap_view_get_cache_usage :: Rid -> IO CSize

-- | Forgets every tile (they are asked for again): the tiles of the source changed.
foreign import ccall safe "Rmap_view_clear_tiles" rmap_view_clear_tiles :: Rid -> IO ()

foreign import ccall safe "Rmap_view_get_tile_state" rmap_view_get_tile_state :: Rid -> CInt -> CInt -> CInt -> IO RMapTileState

-- | Adds a pin at a place, with a label written next to it (may be NULL). Returns its id (from 1), or -1.
foreign import ccall safe "Rmap_view_add_marker" rmap_view_add_marker :: Rid -> CDouble -> CDouble -> CString -> IO CInt

foreign import ccall safe "Rmap_view_remove_marker" rmap_view_remove_marker :: Rid -> CInt -> IO ()

foreign import ccall safe "Rmap_view_clear_markers" rmap_view_clear_markers :: Rid -> IO ()

foreign import ccall safe "Rmap_view_get_marker_count" rmap_view_get_marker_count :: Rid -> IO CInt

foreign import ccall safe "Rmap_view_set_marker_position" rmap_view_set_marker_position :: Rid -> CInt -> CDouble -> CDouble -> IO ()

foreign import ccall safe "Rmap_view_set_marker_label" rmap_view_set_marker_label :: Rid -> CInt -> CString -> IO ()

-- | The color of a pin (by default the accent of the theme).
foreign import ccall safe "Rmap_view_set_marker_color" rmap_view_set_marker_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rmap_view_set_marker_clicked_callback" rmap_view_set_marker_clicked_callback :: Rid -> RMapMarkerCallback -> Ptr () -> IO ()

foreign import ccall safe "Rmap_view_set_view_changed_callback" rmap_view_set_view_changed_callback :: Rid -> RMapViewCallback -> Ptr () -> IO ()

-- | A line written in the bottom right corner: the credit most tile
-- licences ask for, such as "(c) OpenStreetMap contributors". NULL or "": none.
foreign import ccall safe "Rmap_view_set_attribution" rmap_view_set_attribution :: Rid -> CString -> IO ()

foreign import ccall safe "Rmap_view_get_attribution" rmap_view_get_attribution :: Rid -> IO CString

-- | Returns: R_TRUE when web views show pages here (the system has an engine Raven can embed, and Raven runs with a window system).
foreign import ccall safe "Rsystem_web_view_is_supported" rsystem_web_view_is_supported :: IO CInt

foreign import ccall safe "Rsystem_web_view_create" rsystem_web_view_create :: IO Rid

-- | Goes to an address ("https://...", "file:///...", "about:blank"). A file: address may read the files of its folder.
foreign import ccall safe "Rsystem_web_view_load_url" rsystem_web_view_load_url :: Rid -> CString -> IO ()

-- | Shows a file of the computer (an .html file, and what it refers to in its folder).
foreign import ccall safe "Rsystem_web_view_load_file" rsystem_web_view_load_file :: Rid -> CString -> IO ()

-- | Shows HTML given as text.
-- base_url Where the relative addresses of the text are looked
-- for ("file:///Users/me/app/pages/", "https://example.org/"), or NULL.
foreign import ccall safe "Rsystem_web_view_load_html" rsystem_web_view_load_html :: Rid -> CString -> CString -> IO ()

foreign import ccall safe "Rsystem_web_view_reload" rsystem_web_view_reload :: Rid -> IO ()

foreign import ccall safe "Rsystem_web_view_stop" rsystem_web_view_stop :: Rid -> IO ()

foreign import ccall safe "Rsystem_web_view_go_back" rsystem_web_view_go_back :: Rid -> IO ()

foreign import ccall safe "Rsystem_web_view_go_forward" rsystem_web_view_go_forward :: Rid -> IO ()

foreign import ccall safe "Rsystem_web_view_can_go_back" rsystem_web_view_can_go_back :: Rid -> IO CInt

foreign import ccall safe "Rsystem_web_view_can_go_forward" rsystem_web_view_can_go_forward :: Rid -> IO CInt

-- | Returns: The address of the page shown (the one asked for, where unsupported). Valid until it changes.
foreign import ccall safe "Rsystem_web_view_get_url" rsystem_web_view_get_url :: Rid -> IO CString

-- | Returns: The title of the page, "" when it has none. Valid until it changes.
foreign import ccall safe "Rsystem_web_view_get_title" rsystem_web_view_get_title :: Rid -> IO CString

foreign import ccall safe "Rsystem_web_view_is_loading" rsystem_web_view_is_loading :: Rid -> IO CInt

-- | Returns: Why the last page could not be shown, or "" when all is well.
foreign import ccall safe "Rsystem_web_view_get_error" rsystem_web_view_get_error :: Rid -> IO CString

-- | Runs JavaScript in the page; the value of its last statement is
-- the result. If it is a promise, the result is what the promise
-- resolves to. The callback (may be NULL) always comes later, never
-- during this call.
foreign import ccall safe "Rsystem_web_view_run_javascript" rsystem_web_view_run_javascript :: Rid -> CString -> RSystemWebViewResultCallback -> Ptr () -> IO ()

foreign import ccall safe "Rsystem_web_view_set_message_callback" rsystem_web_view_set_message_callback :: Rid -> RSystemWebViewMessageCallback -> Ptr () -> IO ()

-- | Called when something happens in the page. The action of the
-- widget (Rwidget_set_action, OnChanged in XML) is fired as well each
-- time the address changes.
foreign import ccall safe "Rsystem_web_view_set_event_callback" rsystem_web_view_set_event_callback :: Rid -> RSystemWebViewEventCallback -> Ptr () -> IO ()

-- | The view of the system, to go further than these functions:
-- a WKWebView* on macOS and iOS, an ICoreWebView2* on Windows (NULL
-- until WebView2 has made the view, a moment after it is created). NULL
-- where unsupported.
foreign import ccall safe "Rsystem_web_view_get_native_handle" rsystem_web_view_get_native_handle :: Rid -> IO (Ptr ())

-- | Returns: R_TRUE when the system can play media here (the framework is there).
foreign import ccall safe "Rmedia_is_supported" rmedia_is_supported :: IO CInt

-- | Returns: The framework that plays: "AVFoundation", "Media Foundation", "GStreamer"; "" where none.
foreign import ccall safe "Rmedia_get_backend_name" rmedia_get_backend_name :: IO CString

-- | A player with nothing loaded, for sound or for pictures drawn by the application.
foreign import ccall safe "Rmedia_player_create" rmedia_player_create :: IO Rid

-- | Stops and deletes a player made by Rmedia_player_create (the one of a VideoView goes with it).
foreign import ccall safe "Rmedia_player_destroy" rmedia_player_destroy :: Rid -> IO ()

-- | Returns: R_TRUE while the player exists (a sound of Rsound_play is gone once it ended).
foreign import ccall safe "Rmedia_player_is_valid" rmedia_player_is_valid :: Rid -> IO CInt

-- | Opens a file; it is then paused at its start (R_MEDIA_LOADING,
-- then R_MEDIA_PAUSED). What was loaded before is stopped.
-- Returns: R_FALSE when it cannot even be opened (the state is then R_MEDIA_ERROR).
foreign import ccall safe "Rmedia_player_load_file" rmedia_player_load_file :: Rid -> CString -> IO CInt

-- | Opens an address ("https://...", "file:///..."), where the system streams it.
foreign import ccall safe "Rmedia_player_load_url" rmedia_player_load_url :: Rid -> CString -> IO CInt

-- | Stops and lets go of what is loaded (R_MEDIA_EMPTY).
foreign import ccall safe "Rmedia_player_close" rmedia_player_close :: Rid -> IO ()

-- | Returns: The file or address loaded, "" when none.
foreign import ccall safe "Rmedia_player_get_source" rmedia_player_get_source :: Rid -> IO CString

-- | Plays. While it loads, it plays as soon as it can; at its end, it starts again.
foreign import ccall safe "Rmedia_player_play" rmedia_player_play :: Rid -> IO ()

foreign import ccall safe "Rmedia_player_pause" rmedia_player_pause :: Rid -> IO ()

-- | Pauses and goes back to the start.
foreign import ccall safe "Rmedia_player_stop" rmedia_player_stop :: Rid -> IO ()

-- | Goes to a time, in seconds from the start (playing or paused, it stays so).
foreign import ccall safe "Rmedia_player_seek" rmedia_player_seek :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rmedia_player_get_state" rmedia_player_get_state :: Rid -> IO RMediaState

-- | Returns: Seconds from the start.
foreign import ccall safe "Rmedia_player_get_position" rmedia_player_get_position :: Rid -> IO CDouble

-- | Returns: Seconds; 0 while it loads, and for a live stream.
foreign import ccall safe "Rmedia_player_get_duration" rmedia_player_get_duration :: Rid -> IO CDouble

-- | Returns: R_TRUE when it has a picture; `width` and `height` (may be NULL) receive its size in pixels.
foreign import ccall safe "Rmedia_player_get_video_size" rmedia_player_get_video_size :: Rid -> Ptr CInt -> Ptr CInt -> IO CInt

foreign import ccall safe "Rmedia_player_has_audio" rmedia_player_has_audio :: Rid -> IO CInt

-- | Returns: Why it cannot be played, "" when all is well.
foreign import ccall safe "Rmedia_player_get_error" rmedia_player_get_error :: Rid -> IO CString

-- | The loudness, 0 (silent) to 1 (as recorded, the default).
foreign import ccall safe "Rmedia_player_set_volume" rmedia_player_set_volume :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rmedia_player_get_volume" rmedia_player_get_volume :: Rid -> IO CFloat

foreign import ccall safe "Rmedia_player_set_muted" rmedia_player_set_muted :: Rid -> CInt -> IO ()

foreign import ccall safe "Rmedia_player_is_muted" rmedia_player_is_muted :: Rid -> IO CInt

-- | R_TRUE: at its end it starts again (R_MEDIA_EVENT_ENDED is not sent).
foreign import ccall safe "Rmedia_player_set_loop" rmedia_player_set_loop :: Rid -> CInt -> IO ()

foreign import ccall safe "Rmedia_player_get_loop" rmedia_player_get_loop :: Rid -> IO CInt

-- | The speed: 1 normal, 0.5 half, 2 twice (0.25 to 4; the sound follows where the system can).
foreign import ccall safe "Rmedia_player_set_rate" rmedia_player_set_rate :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rmedia_player_get_rate" rmedia_player_get_rate :: Rid -> IO CFloat

-- | The picture of now, as a texture to draw (Rdraw_image, an
-- Image): brought up to date by this call, so call it each time you
-- draw, from the UI thread. The same texture all along, while the size of
-- the picture stays the same. R_INVALID_ID before the first picture.
foreign import ccall safe "Rmedia_player_get_texture" rmedia_player_get_texture :: Rid -> IO Rid

-- | Returns: The pictures taken from the stream since it was loaded (a measure of the frame rate, a test).
foreign import ccall safe "Rmedia_player_get_frame_count" rmedia_player_get_frame_count :: Rid -> IO CInt

-- | Called when the player changes; `player` is the player itself, even for the player of a VideoView.
foreign import ccall safe "Rmedia_player_set_event_callback" rmedia_player_set_event_callback :: Rid -> RMediaEventCallback -> Ptr () -> IO ()

-- | Plays a sound once, for the interface (a click, a chime), and
-- forgets it: the player it makes deletes itself at the end, or on an
-- error. Several play at once.
-- volume 0 to 1.
-- Returns: That player, valid until the sound ends (to stop it sooner);
-- R_INVALID_ID when it cannot be played.
foreign import ccall safe "Rsound_play" rsound_play :: CString -> CFloat -> IO Rid

-- | Stops every sound of Rsound_play.
foreign import ccall safe "Rsound_stop_all" rsound_stop_all :: IO ()

-- | VideoView: the picture of a media player, fitted in the widget as an
-- Image (Rvideo_view_set_stretch), with controls over it when asked:
-- play / pause, the time, a bar to go anywhere in it, the sound and its
-- loudness, and full screen when the application handles it. The
-- keyboard: Space or K plays and pauses, Left / Right go 5 seconds back
-- and forth, Home / End to the start and the end, Up / Down change the
-- loudness, M turns the sound off and on. A sound without picture shows
-- its name. Where media cannot be played (Rmedia_is_supported) it shows
-- why.
--
-- The action of the widget (Rwidget_set_action, OnChanged in XML) is
-- fired each time its state changes.
foreign import ccall safe "Rvideo_view_create" rvideo_view_create :: IO Rid

-- | Returns: Its player, for every Rmedia_player_* function (they also take the VideoView itself).
foreign import ccall safe "Rvideo_view_get_player" rvideo_view_get_player :: Rid -> IO Rid

-- | Shortcuts for Rmedia_player_load_file / _load_url on its player; with AutoPlay, it plays.
foreign import ccall safe "Rvideo_view_load_file" rvideo_view_load_file :: Rid -> CString -> IO CInt

foreign import ccall safe "Rvideo_view_load_url" rvideo_view_load_url :: Rid -> CString -> IO CInt

-- | R_TRUE: what is loaded plays at once (XML AutoPlay). Default R_FALSE.
foreign import ccall safe "Rvideo_view_set_autoplay" rvideo_view_set_autoplay :: Rid -> CInt -> IO ()

foreign import ccall safe "Rvideo_view_get_autoplay" rvideo_view_get_autoplay :: Rid -> IO CInt

-- | How the picture fills the widget, as an Image: R_STRETCH_FIT (the default) keeps all of it.
foreign import ccall safe "Rvideo_view_set_stretch" rvideo_view_set_stretch :: Rid -> RStretch -> IO ()

foreign import ccall safe "Rvideo_view_get_stretch" rvideo_view_get_stretch :: Rid -> IO RStretch

-- | R_TRUE shows the controls over the bottom of the picture (XML
-- Controls): always while it does not play, while the pointer moves
-- over it or the keyboard uses them; they hide 3 seconds after. Default R_FALSE.
foreign import ccall safe "Rvideo_view_set_controls" rvideo_view_set_controls :: Rid -> CInt -> IO ()

foreign import ccall safe "Rvideo_view_get_controls" rvideo_view_get_controls :: Rid -> IO CInt

-- | Returns: R_TRUE while the controls are shown (they hide while it plays).
foreign import ccall safe "Rvideo_view_are_controls_visible" rvideo_view_are_controls_visible :: Rid -> IO CInt

-- | The controls get a full screen button, which calls this with
-- the state asked for: the application gives the view the room (hides
-- what is around it, makes its window fill the screen) and the button
-- shows the way back. NULL removes the button.
foreign import ccall safe "Rvideo_view_set_fullscreen_callback" rvideo_view_set_fullscreen_callback :: Rid -> RVideoViewFullscreenCallback -> Ptr () -> IO ()

-- | The state the button shows (also set by its clicks).
foreign import ccall safe "Rvideo_view_set_fullscreen" rvideo_view_set_fullscreen :: Rid -> CInt -> IO ()

foreign import ccall safe "Rvideo_view_is_fullscreen" rvideo_view_is_fullscreen :: Rid -> IO CInt

foreign import ccall safe "Rpdf_document_create" rpdf_document_create :: IO Rid

foreign import ccall safe "Rpdf_document_delete" rpdf_document_delete :: Rid -> IO ()

-- | The information of the document, shown by readers (the title in their window).
foreign import ccall safe "Rpdf_document_set_title" rpdf_document_set_title :: Rid -> CString -> IO ()

foreign import ccall safe "Rpdf_document_set_author" rpdf_document_set_author :: Rid -> CString -> IO ()

foreign import ccall safe "Rpdf_document_set_subject" rpdf_document_set_subject :: Rid -> CString -> IO ()

-- | Adds a page of a size in points; drawing goes to it. Returns its index, -1 for an invalid size.
foreign import ccall safe "Rpdf_document_add_page" rpdf_document_add_page :: Rid -> CFloat -> CFloat -> IO CInt

foreign import ccall safe "Rpdf_document_get_page_count" rpdf_document_get_page_count :: Rid -> IO CInt

foreign import ccall safe "Rpdf_document_set_fill_color" rpdf_document_set_fill_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rpdf_document_set_stroke_color" rpdf_document_set_stroke_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Width of the lines and outlines, in points (default 1).
foreign import ccall safe "Rpdf_document_set_line_width" rpdf_document_set_line_width :: Rid -> CFloat -> IO ()

-- | A rectangle, its corners rounded by `radius`; `paint` is a bitmask of RPdfPaint.
foreign import ccall safe "Rpdf_document_draw_rect" rpdf_document_draw_rect :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> Word32 -> IO ()

-- | The ellipse inside a rectangle.
foreign import ccall safe "Rpdf_document_draw_ellipse" rpdf_document_draw_ellipse :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> Word32 -> IO ()

-- | A line in the stroke color.
foreign import ccall safe "Rpdf_document_draw_line" rpdf_document_draw_line :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Adds a TrueType font (.ttf) to the document (the data is
-- copied, and embedded in the file). Returns its number for
-- Rpdf_document_set_font, -1 when it is not a TrueType font.
foreign import ccall safe "Rpdf_document_add_font" rpdf_document_add_font :: Rid -> CString -> CSize -> IO CInt

foreign import ccall safe "Rpdf_document_add_font_from_file" rpdf_document_add_font_from_file :: Rid -> CString -> IO CInt

-- | The font of the text drawn next: an RPdfFont or a number of Rpdf_document_add_font, a size in points, a bitmask of RPdfTextStyle.
foreign import ccall safe "Rpdf_document_set_font" rpdf_document_set_font :: Rid -> CInt -> CFloat -> Word32 -> IO ()

-- | Distance between two lines of text in the current font.
foreign import ccall safe "Rpdf_document_get_line_height" rpdf_document_get_line_height :: Rid -> IO CFloat

-- | Width of a text in the current font, in points (of its widest line).
foreign import ccall safe "Rpdf_document_measure_text" rpdf_document_measure_text :: Rid -> CString -> IO CFloat

-- | Text in the fill color, the top of its first line at y ('\n'
-- starts a line below). Returns its width.
foreign import ccall safe "Rpdf_document_draw_text" rpdf_document_draw_text :: Rid -> CFloat -> CFloat -> CString -> IO CFloat

-- | Text wrapped at the spaces to fit `width`, each line placed by
-- `align` (R_HALIGN_LEFT, R_HALIGN_CENTER or R_HALIGN_RIGHT). Returns the
-- height it took.
foreign import ccall safe "Rpdf_document_draw_paragraph" rpdf_document_draw_paragraph :: Rid -> CFloat -> CFloat -> CFloat -> CString -> RHAlign -> IO CFloat

-- | A picture of RGBA8 pixels stretched over a rectangle. A width or
-- height of 0 keeps the proportions of the picture; both 0: 96 pixels per inch.
foreign import ccall safe "Rpdf_document_draw_image" rpdf_document_draw_image :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> Ptr Word8 -> CInt -> CInt -> IO ()

-- | What a window shows (Rwindow_capture), as a picture: a report of
-- the screen, a chart. A width and height of 0: the size it has on the
-- screen. Returns R_FALSE when the window cannot be captured.
foreign import ccall safe "Rpdf_document_draw_window" rpdf_document_draw_window :: Rid -> Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO CInt

-- | Writes the file. Returns R_FALSE when it cannot be written.
foreign import ccall safe "Rpdf_document_save" rpdf_document_save :: Rid -> CString -> IO CInt

-- | The file in memory (followed by a '\0' not counted), to release with Rmemory_free; `size` receives its length.
foreign import ccall safe "Rpdf_document_save_memory" rpdf_document_save_memory :: Rid -> Ptr CSize -> IO CString

-- | Prints a PDF document with the print system: on macOS the print
-- panel, on Windows the print dialog (the pages are drawn by PDFium, see
-- PDF VIEW), on Linux and the other systems CUPS (lp or lpr) after a
-- dialog of Raven that chooses the printer. It waits until the job is
-- sent. `desc` may be NULL. Returns R_FALSE when cancelled or when it
-- cannot print. Not in the browser.
foreign import ccall safe "Rpdf_print" rpdf_print :: Ptr RPdfPrintDesc -> CString -> CSize -> IO CInt

foreign import ccall safe "Rpdf_print_file" rpdf_print_file :: Ptr RPdfPrintDesc -> CString -> IO CInt

-- | Prints a document written by the application.
foreign import ccall safe "Rpdf_document_print" rpdf_document_print :: Rid -> Ptr RPdfPrintDesc -> IO CInt

-- | text Initial content, or NULL.
foreign import ccall safe "Rtext_editor_create" rtext_editor_create :: CString -> IO Rid

-- | Replaces the whole text. The history of undo is cleared; the changed callback is not called.
foreign import ccall safe "Rtext_editor_set_text" rtext_editor_set_text :: Rid -> CString -> IO ()

-- | Returns: The whole text, lines separated by '\n'. Valid until the next call or the next edit.
foreign import ccall safe "Rtext_editor_get_text" rtext_editor_get_text :: Rid -> IO CString

-- | Returns: The number of bytes of Rtext_editor_get_text.
foreign import ccall safe "Rtext_editor_get_length" rtext_editor_get_length :: Rid -> IO CInt

foreign import ccall safe "Rtext_editor_get_line_count" rtext_editor_get_line_count :: Rid -> IO CInt

-- | Returns: One line, without its line break. Valid until the next edit. NULL when `line` is out of range.
foreign import ccall safe "Rtext_editor_get_line" rtext_editor_get_line :: Rid -> CInt -> IO CString

-- | Types a text at the cursor, replacing the selection, as the user
-- would (at every cursor when there are several): it can be undone and
-- the changed callback is called.
foreign import ccall safe "Rtext_editor_insert_text" rtext_editor_insert_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rtext_editor_set_cursor" rtext_editor_set_cursor :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtext_editor_get_cursor" rtext_editor_get_cursor :: Rid -> Ptr CInt -> Ptr CInt -> IO ()

-- | Selects from one position to another; the cursor is on the second.
foreign import ccall safe "Rtext_editor_select" rtext_editor_select :: Rid -> CInt -> CInt -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtext_editor_select_all" rtext_editor_select_all :: Rid -> IO ()

-- | Start and end of the selection, in the order of the text. Returns R_FALSE when nothing is selected.
foreign import ccall safe "Rtext_editor_get_selection" rtext_editor_get_selection :: Rid -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Returns: The selected text, "" when there is none. Valid until the next call or the next edit.
foreign import ccall safe "Rtext_editor_get_selected_text" rtext_editor_get_selected_text :: Rid -> IO CString

-- | Scrolls so that a line is visible.
foreign import ccall safe "Rtext_editor_scroll_to_line" rtext_editor_scroll_to_line :: Rid -> CInt -> IO ()

-- | Adds a cursor (a caret) to the editor; the main cursor stays
-- the main one. A cursor over another one, or at the place of another
-- caret, becomes one with it. Rtext_editor_set_cursor,
-- Rtext_editor_select and Rtext_editor_set_text go back to one cursor.
foreign import ccall safe "Rtext_editor_add_cursor" rtext_editor_add_cursor :: Rid -> CInt -> CInt -> IO ()

-- | Adds a cursor that selects from one position to another (its caret on the second).
foreign import ccall safe "Rtext_editor_add_selection" rtext_editor_add_selection :: Rid -> CInt -> CInt -> CInt -> CInt -> IO ()

-- | Returns: The number of cursors, the main one included (1 at least).
foreign import ccall safe "Rtext_editor_get_cursor_count" rtext_editor_get_cursor_count :: Rid -> IO CInt

-- | A cursor by its index, in the order of the text (0 for the
-- first): its caret and the anchor of its selection (the same position
-- when nothing is selected). Returns R_FALSE when `index` is out of range.
foreign import ccall safe "Rtext_editor_get_cursor_at" rtext_editor_get_cursor_at :: Rid -> CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Returns: The index of the main cursor, in the order of Rtext_editor_get_cursor_at.
foreign import ccall safe "Rtext_editor_get_main_cursor" rtext_editor_get_main_cursor :: Rid -> IO CInt

-- | Back to the main cursor alone, as Escape does.
foreign import ccall safe "Rtext_editor_clear_cursors" rtext_editor_clear_cursors :: Rid -> IO ()

-- | What Ctrl+D does: with nothing selected, selects the word at
-- each caret; else adds a cursor on the next occurrence of the main
-- selection (with its case, a whole word when it was selected so) that no
-- cursor selects, going on from the start of the text. Returns R_FALSE
-- when there is none.
foreign import ccall safe "Rtext_editor_add_next_occurrence" rtext_editor_add_next_occurrence :: Rid -> IO CInt

-- | What Ctrl+Shift+L does: a cursor on every occurrence of the main selection (or of the word at the caret). Returns their number.
foreign import ccall safe "Rtext_editor_select_all_occurrences" rtext_editor_select_all_occurrences :: Rid -> IO CInt

-- | Folds the region that starts at a line: the lines after it, up
-- to the one before the bracket that closes it (or to the last one more
-- indented), are hidden. When the line starts none, or it is folded
-- already, the nearest region around the line is folded. Cursors in it
-- go to the end of its first line. Returns R_FALSE when there is none.
-- Line numbers stay those of the text. Folds follow the lines when text
-- is added or removed elsewhere; editing a hidden line (or the line break
-- of the first line) unfolds its region, and so does a match of the
-- search or a cursor that goes into it.
foreign import ccall safe "Rtext_editor_fold" rtext_editor_fold :: Rid -> CInt -> IO CInt

-- | Unfolds the region that starts at a line, or what hides it. Returns R_FALSE when nothing was folded there.
foreign import ccall safe "Rtext_editor_unfold" rtext_editor_unfold :: Rid -> CInt -> IO CInt

-- | Folds every region, those inside others too.
foreign import ccall safe "Rtext_editor_fold_all" rtext_editor_fold_all :: Rid -> IO ()

foreign import ccall safe "Rtext_editor_unfold_all" rtext_editor_unfold_all :: Rid -> IO ()

-- | Returns: R_TRUE when a folded region starts at this line.
foreign import ccall safe "Rtext_editor_is_folded" rtext_editor_is_folded :: Rid -> CInt -> IO CInt

-- | Returns: R_TRUE when the line is hidden in a folded region.
foreign import ccall safe "Rtext_editor_is_line_hidden" rtext_editor_is_line_hidden :: Rid -> CInt -> IO CInt

-- | Returns: The last line of the region that starts at a line (folded or not), -1 when it starts none.
foreign import ccall safe "Rtext_editor_get_fold_end" rtext_editor_get_fold_end :: Rid -> CInt -> IO CInt

-- | R_FALSE unfolds everything and stops folding: no markers, and
-- Ctrl+Shift+[ / ] go to the shortcuts of the window. On by default.
-- XML: Folding="false".
foreign import ccall safe "Rtext_editor_set_folding" rtext_editor_set_folding :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtext_editor_get_folding" rtext_editor_get_folding :: Rid -> IO CInt

foreign import ccall safe "Rtext_editor_undo" rtext_editor_undo :: Rid -> IO ()

foreign import ccall safe "Rtext_editor_redo" rtext_editor_redo :: Rid -> IO ()

foreign import ccall safe "Rtext_editor_can_undo" rtext_editor_can_undo :: Rid -> IO CInt

foreign import ccall safe "Rtext_editor_can_redo" rtext_editor_can_redo :: Rid -> IO CInt

-- | A read-only editor can still be scrolled, selected and copied.
foreign import ccall safe "Rtext_editor_set_read_only" rtext_editor_set_read_only :: Rid -> CInt -> IO ()

-- | Long lines continue on the next row instead of scrolling sideways. Off by default.
foreign import ccall safe "Rtext_editor_set_word_wrap" rtext_editor_set_word_wrap :: Rid -> CInt -> IO ()

-- | Shows the line numbers in a margin. Off by default.
foreign import ccall safe "Rtext_editor_set_line_numbers" rtext_editor_set_line_numbers :: Rid -> CInt -> IO ()

-- | Width of a tab, in spaces (4 by default).
foreign import ccall safe "Rtext_editor_set_tab_size" rtext_editor_set_tab_size :: Rid -> CInt -> IO ()

-- | R_TRUE makes the Tab key insert spaces instead of a tab character. Off by default.
foreign import ccall safe "Rtext_editor_set_tab_inserts_spaces" rtext_editor_set_tab_inserts_spaces :: Rid -> CInt -> IO ()

-- | The same as Rtext_editor_set_language with "XML", "C" or NULL.
foreign import ccall safe "Rtext_editor_set_syntax" rtext_editor_set_syntax :: Rid -> RSyntax -> IO ()

-- | font R_INVALID_ID uses the font of the theme (or the fixed-width
-- font, with a language).
-- size 0 uses the font size of the theme.
foreign import ccall safe "Rtext_editor_set_font" rtext_editor_set_font :: Rid -> Rid -> CFloat -> IO ()

-- | Text shown, dimmed, while the editor is empty.
foreign import ccall safe "Rtext_editor_set_placeholder" rtext_editor_set_placeholder :: Rid -> CString -> IO ()

-- | Zoom of the text: a factor of its font size, 1 = 100 % (0.5 .. 4).
-- The user zooms with Ctrl + wheel (around the pointer), Ctrl + '+',
-- Ctrl + '-' and Ctrl + 0 (back to 100 %), keypad included. Set by the
-- program, the top of the view stays and the zoom callback is not called.
-- XML: Zoom="1.25".
foreign import ccall safe "Rtext_editor_set_zoom" rtext_editor_set_zoom :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rtext_editor_get_zoom" rtext_editor_get_zoom :: Rid -> IO CFloat

-- | R_FALSE: Ctrl + wheel and the keys do not zoom (the wheel scrolls). On by default. XML: Zoomable="false".
foreign import ccall safe "Rtext_editor_set_zoomable" rtext_editor_set_zoomable :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtext_editor_set_zoom_callback" rtext_editor_set_zoom_callback :: Rid -> RTextEditorZoomCallback -> Ptr () -> IO ()

-- | Declares a language, or replaces the one that has this name: to
-- add words to a built-in language, read it with Rlanguage_get, change
-- what you want and register it again. The strings are copied.
foreign import ccall safe "Rlanguage_register" rlanguage_register :: Ptr RLanguageDesc -> IO CInt

-- | Reads the description of a language. The strings belong to the library. Returns R_FALSE when it is unknown.
foreign import ccall safe "Rlanguage_get" rlanguage_get :: CString -> Ptr RLanguageDesc -> IO CInt

foreign import ccall safe "Rlanguage_get_count" rlanguage_get_count :: IO CInt

foreign import ccall safe "Rlanguage_get_name" rlanguage_get_name :: CInt -> IO CString

-- | Returns: The name of the language of a file, from its extension, or NULL.
foreign import ccall safe "Rlanguage_for_file" rlanguage_for_file :: CString -> IO CString

-- | Gives the editor a language, by name ("C++", "Python"...), by
-- another usual name ("cpp", "js") or by the extension of its files
-- ("rs"). NULL or "" removes it. An editor with a language uses the
-- fixed-width font unless it was given a font.
foreign import ccall safe "Rtext_editor_set_language" rtext_editor_set_language :: Rid -> CString -> IO ()

-- | Returns: The name of the language of the editor, or "".
foreign import ccall safe "Rtext_editor_get_language" rtext_editor_get_language :: Rid -> IO CString

-- | R_TRUE makes the editor an editor of Markdown (the "Markdown"
-- language; Markdown="true" in XML): the text stays as it is written,
-- and what it formats shows while typing, strong text in bold,
-- emphasized text in italic, titles in bold, code, links and marks in
-- their colors. A label with Rlabel_set_markdown shows the same text
-- formatted. R_FALSE removes the language.
foreign import ccall safe "Rtext_editor_set_markdown" rtext_editor_set_markdown :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtext_editor_get_markdown" rtext_editor_get_markdown :: Rid -> IO CInt

-- | Underlines the misspelled words with a wavy line (R_COLOR_SPELLING);
-- a right click on one offers corrections (see SPELL CHECKING in
-- raven_controls.h). Only the lines shown are checked, again when they
-- change. Off by default: it is meant for prose, not for code.
foreign import ccall safe "Rtext_editor_set_spell_check" rtext_editor_set_spell_check :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtext_editor_get_spell_check" rtext_editor_get_spell_check :: Rid -> IO CInt

-- | Language of the spell checking ("en_US", "fr"...). NULL: the default (Rspell_set_language).
foreign import ccall safe "Rtext_editor_set_spell_language" rtext_editor_set_spell_language :: Rid -> CString -> IO ()

-- | What the language of the editor makes of the character at a
-- position: the colors come from it. R_TOKEN_TEXT without a language.
foreign import ccall safe "Rtext_editor_get_token" rtext_editor_get_token :: Rid -> CInt -> CInt -> IO RToken

-- | R_FALSE stops the editor from proposing words by itself; Ctrl+Space still does. On by default.
foreign import ccall safe "Rtext_editor_set_completion" rtext_editor_set_completion :: Rid -> CInt -> IO ()

-- | Proposes words for what is before the cursor, as Ctrl+Space does.
foreign import ccall safe "Rtext_editor_show_completions" rtext_editor_show_completions :: Rid -> IO ()

foreign import ccall safe "Rtext_editor_is_completing" rtext_editor_is_completing :: Rid -> IO CInt

foreign import ccall safe "Rtext_editor_set_completion_callback" rtext_editor_set_completion_callback :: Rid -> RCompletionCallback -> Ptr () -> IO ()

-- | Adds a proposal. Only from a completion callback. Proposals that
-- do not start with the prefix are left out; the others keep the order
-- they were added in.
-- detail A few words shown beside it ("function", "int"), or NULL.
foreign import ccall safe "Rtext_editor_add_completion" rtext_editor_add_completion :: Rid -> CString -> CString -> IO ()

-- | Adds a proposal that writes another text than the one it shows
-- and is matched on: "Threshold", listed and filtered as such, that
-- writes "Threshold(" when chosen. Only from a completion callback.
-- insert What replaces the word being typed; NULL or "" is `text`.
foreign import ccall safe "Rtext_editor_add_completion_insert" rtext_editor_add_completion_insert :: Rid -> CString -> CString -> CString -> IO ()

-- | R_FALSE leaves the words of the language and the names of the
-- text out of the proposals: only the completion callback's are listed
-- (a language server that knows better). On by default.
foreign import ccall safe "Rtext_editor_set_completion_words" rtext_editor_set_completion_words :: Rid -> CInt -> IO ()

-- | R_FALSE stops the editor from closing brackets and quotes and
-- from indenting after them. On by default; it only acts with a language.
foreign import ccall safe "Rtext_editor_set_auto_pairs" rtext_editor_set_auto_pairs :: Rid -> CInt -> IO ()

-- | Underlines a part of a line and attaches a message to it, shown
-- when the pointer rests there: an error of a compiler, a warning.
-- Markers follow their line when text is added or removed above it, and
-- go away when their own line is edited.
-- to_column -1 for the end of the line.
foreign import ccall safe "Rtext_editor_add_marker" rtext_editor_add_marker :: Rid -> CInt -> CInt -> CInt -> RMarkerKind -> CString -> IO ()

foreign import ccall safe "Rtext_editor_clear_markers" rtext_editor_clear_markers :: Rid -> IO ()

foreign import ccall safe "Rtext_editor_get_marker_count" rtext_editor_get_marker_count :: Rid -> IO CInt

foreign import ccall safe "Rtext_editor_set_hover_callback" rtext_editor_set_hover_callback :: Rid -> RTextEditorHoverCallback -> Ptr () -> IO ()

-- | Sets what is searched for, with RSearchFlags, and shows every
-- match of the visible text (theme colors R_COLOR_SEARCH_MATCH and
-- R_COLOR_SEARCH_CURRENT). A match lies on one line: a query with a line
-- break finds nothing. NULL or "" clears the search. The selection does
-- not move; Rtext_editor_find_next goes to a match.
foreign import ccall safe "Rtext_editor_set_search" rtext_editor_set_search :: Rid -> CString -> Word32 -> IO ()

-- | Returns: The text searched for, "" when there is none.
foreign import ccall safe "Rtext_editor_get_search" rtext_editor_get_search :: Rid -> IO CString

-- | Returns: The RSearchFlags of the search.
foreign import ccall safe "Rtext_editor_get_search_flags" rtext_editor_get_search_flags :: Rid -> IO Word32

-- | Returns: What is wrong with the regular expression searched for (R_SEARCH_REGEX), in English; "" when it is valid. An expression that is not valid finds nothing.
foreign import ccall safe "Rtext_editor_get_search_error" rtext_editor_get_search_error :: Rid -> IO CString

-- | Selects the next match after the selection (or the cursor),
-- going on from the start of the text after its end, and scrolls to it.
-- Returns R_FALSE when the text has no match.
foreign import ccall safe "Rtext_editor_find_next" rtext_editor_find_next :: Rid -> IO CInt

-- | The same, toward the start: the match before the selection, from the end of the text after its start.
foreign import ccall safe "Rtext_editor_find_previous" rtext_editor_find_previous :: Rid -> IO CInt

-- | Returns: The number of matches in the whole text. Counted once per change of the text or of the search.
foreign import ccall safe "Rtext_editor_get_match_count" rtext_editor_get_match_count :: Rid -> IO CInt

-- | Returns: The index of the selected match (0 for the first in the text), -1 when the selection is not a match.
foreign import ccall safe "Rtext_editor_get_match_index" rtext_editor_get_match_index :: Rid -> IO CInt

-- | Where a match is: its line and the columns of its first byte and
-- of the byte after it. Returns R_FALSE when `index` is out of range.
foreign import ccall safe "Rtext_editor_get_match" rtext_editor_get_match :: Rid -> CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Selects a match by its index and scrolls to it. Returns R_FALSE when `index` is out of range.
foreign import ccall safe "Rtext_editor_select_match" rtext_editor_select_match :: Rid -> CInt -> IO CInt

-- | Replaces the selected match by `replacement` (where $1 is a
-- group of a regular expression: R_SEARCH_REGEX), as one step of the
-- history, then selects the next match. When the selection is not a
-- match, only selects the next one (the user sees what will be replaced).
-- Returns R_TRUE when something was replaced. As with
-- Rtext_editor_insert_text, the changed callback is called.
foreign import ccall safe "Rtext_editor_replace" rtext_editor_replace :: Rid -> CString -> IO CInt

-- | Replaces every match by `replacement`, as a single step of the
-- history (one undo puts them all back). Returns the number of matches
-- replaced.
foreign import ccall safe "Rtext_editor_replace_all" rtext_editor_replace_all :: Rid -> CString -> IO CInt

-- | Opens the find bar of the editor (Ctrl+F), with the row to
-- replace when `replace` is R_TRUE (Ctrl+H), and gives it the keyboard.
-- Text selected on one line becomes the text searched for.
-- Its texts are English unless the locale has the keys Raven.Find,
-- Raven.Replace, Raven.ReplaceAll, Raven.FindNoResults, Raven.FindCount
-- ("{0} of {1}"), Raven.FindMatchCase, Raven.FindWholeWord,
-- Raven.FindPrevious, Raven.FindNext, Raven.FindClose and
-- Raven.FindToggleReplace.
foreign import ccall safe "Rtext_editor_show_find" rtext_editor_show_find :: Rid -> CInt -> IO ()

-- | Closes the find bar; the matches are no longer shown, F3 still goes to the next one.
foreign import ccall safe "Rtext_editor_hide_find" rtext_editor_hide_find :: Rid -> IO ()

foreign import ccall safe "Rtext_editor_is_find_shown" rtext_editor_is_find_shown :: Rid -> IO CInt

-- | R_FALSE removes the find bar and its keys (Ctrl+F, Ctrl+H, F3,
-- Cmd+G), which then go to the shortcuts of the window: for an
-- application with its own search, built on Rtext_editor_set_search. On
-- by default. XML: FindBar="false".
foreign import ccall safe "Rtext_editor_set_find_bar" rtext_editor_set_find_bar :: Rid -> CInt -> IO ()

-- | Color of a kind of token in the theme in use, instead of the
-- one Raven picks for dark and for light themes. Theme files set them
-- with <Syntax Keyword="#FF7AB2" String="..."/>.
foreign import ccall safe "Rtheme_set_token_color" rtheme_set_token_color :: RToken -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rtheme_get_token_color" rtheme_get_token_color :: RToken -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Back to the colors Raven picks.
foreign import ccall safe "Rtheme_clear_token_colors" rtheme_clear_token_colors :: IO ()

foreign import ccall safe "Rtext_editor_set_changed_callback" rtext_editor_set_changed_callback :: Rid -> RTextEditorChangedCallback -> Ptr () -> IO ()

foreign import ccall safe "Rrich_text_editor_create" rrich_text_editor_create :: IO Rid

-- | Replaces the document with Markdown (CommonMark: titles, lists, quotes, code, emphasis, links; <u> for underlined). Clears the history. XML: the text inside the element, or Markdown.
foreign import ccall safe "Rrich_text_editor_set_markdown" rrich_text_editor_set_markdown :: Rid -> CString -> IO ()

-- | The document as Markdown; set_markdown gives the same document back. Valid until the next call.
foreign import ccall safe "Rrich_text_editor_get_markdown" rrich_text_editor_get_markdown :: Rid -> IO CString

-- | Replaces the document with HTML, keeping what it can hold. Clears the history. XML: Html.
foreign import ccall safe "Rrich_text_editor_set_html" rrich_text_editor_set_html :: Rid -> CString -> IO ()

-- | The document as HTML (a fragment: h1-h3, p, ul / ol / li, blockquote, pre, strong, em, u, s, code, a). Valid until the next call.
foreign import ccall safe "Rrich_text_editor_get_html" rrich_text_editor_get_html :: Rid -> IO CString

-- | Replaces the document with plain text: a paragraph per line. Clears the history.
foreign import ccall safe "Rrich_text_editor_set_text" rrich_text_editor_set_text :: Rid -> CString -> IO ()

-- | The text without its looks, a line per paragraph. Valid until the next call.
foreign import ccall safe "Rrich_text_editor_get_text" rrich_text_editor_get_text :: Rid -> IO CString

-- | Types plain text in place of the selection, as one step of the history (the changed callback is called).
foreign import ccall safe "Rrich_text_editor_insert_text" rrich_text_editor_insert_text :: Rid -> CString -> IO ()

-- | Puts HTML in place of the selection, as pasting it would (one step of the history).
foreign import ccall safe "Rrich_text_editor_insert_html" rrich_text_editor_insert_html :: Rid -> CString -> IO ()

-- | Puts Markdown in place of the selection (one step of the history).
foreign import ccall safe "Rrich_text_editor_insert_markdown" rrich_text_editor_insert_markdown :: Rid -> CString -> IO ()

foreign import ccall safe "Rrich_text_editor_get_paragraph_count" rrich_text_editor_get_paragraph_count :: Rid -> IO CInt

-- | The text of a paragraph, without its looks. Valid until the next call.
foreign import ccall safe "Rrich_text_editor_get_paragraph_text" rrich_text_editor_get_paragraph_text :: Rid -> CInt -> IO CString

foreign import ccall safe "Rrich_text_editor_get_paragraph_block" rrich_text_editor_get_paragraph_block :: Rid -> CInt -> IO RRichTextBlock

-- | How deep an item of a list is (0: not in another list).
foreign import ccall safe "Rrich_text_editor_get_paragraph_indent" rrich_text_editor_get_paragraph_indent :: Rid -> CInt -> IO CInt

-- | The looks (RRichTextStyle) of the character at `offset` of a paragraph.
foreign import ccall safe "Rrich_text_editor_get_style_at" rrich_text_editor_get_style_at :: Rid -> CInt -> CInt -> IO Word32

-- | Selects from the anchor to the caret (equal: no selection, the caret there).
foreign import ccall safe "Rrich_text_editor_set_selection" rrich_text_editor_set_selection :: Rid -> CInt -> CInt -> CInt -> CInt -> IO ()

foreign import ccall safe "Rrich_text_editor_get_selection" rrich_text_editor_get_selection :: Rid -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO ()

foreign import ccall safe "Rrich_text_editor_select_all" rrich_text_editor_select_all :: Rid -> IO ()

-- | The selected text, without its looks. Valid until the next call.
foreign import ccall safe "Rrich_text_editor_get_selected_text" rrich_text_editor_get_selected_text :: Rid -> IO CString

-- | Turns looks (RRichTextStyle, R_RICH_TEXT_LINK aside) on or off
-- over the selection; with no selection, for what is typed next at the
-- caret.
foreign import ccall safe "Rrich_text_editor_set_style" rrich_text_editor_set_style :: Rid -> Word32 -> CInt -> IO ()

-- | Turns a look off where all the selection has it, else on (Ctrl+B...).
foreign import ccall safe "Rrich_text_editor_toggle_style" rrich_text_editor_toggle_style :: Rid -> Word32 -> IO ()

-- | The looks the whole selection has (with no selection: those
-- that what is typed will have), R_RICH_TEXT_LINK when some of it is a link.
foreign import ccall safe "Rrich_text_editor_get_style" rrich_text_editor_get_style :: Rid -> IO Word32

-- | Makes the paragraphs of the selection of a kind. Lines of code lose their looks.
foreign import ccall safe "Rrich_text_editor_set_block" rrich_text_editor_set_block :: Rid -> RRichTextBlock -> IO ()

-- | The kind of the paragraph of the caret.
foreign import ccall safe "Rrich_text_editor_get_block" rrich_text_editor_get_block :: Rid -> IO RRichTextBlock

-- | Indents (`levels` > 0) or outdents the items of lists of the selection (Tab, Shift+Tab).
foreign import ccall safe "Rrich_text_editor_indent" rrich_text_editor_indent :: Rid -> CInt -> IO ()

-- | Makes the selection a link to `url` (NULL or "": no link any
-- more). With no selection: the link the caret is in; outside of any, the
-- address is typed as a link.
foreign import ccall safe "Rrich_text_editor_set_link" rrich_text_editor_set_link :: Rid -> CString -> IO ()

-- | The address of the link at the caret (or at the start of the selection), NULL when there is none.
foreign import ccall safe "Rrich_text_editor_get_link" rrich_text_editor_get_link :: Rid -> IO CString

-- | Opens the bar where the address of the link of the selection is typed (Ctrl+K).
foreign import ccall safe "Rrich_text_editor_edit_link" rrich_text_editor_edit_link :: Rid -> IO ()

foreign import ccall safe "Rrich_text_editor_undo" rrich_text_editor_undo :: Rid -> IO CInt

foreign import ccall safe "Rrich_text_editor_redo" rrich_text_editor_redo :: Rid -> IO CInt

foreign import ccall safe "Rrich_text_editor_can_undo" rrich_text_editor_can_undo :: Rid -> IO CInt

foreign import ccall safe "Rrich_text_editor_can_redo" rrich_text_editor_can_redo :: Rid -> IO CInt

foreign import ccall safe "Rrich_text_editor_clear_history" rrich_text_editor_clear_history :: Rid -> IO ()

-- | The text can be selected and copied, not changed; links follow on a plain click. XML: ReadOnly.
foreign import ccall safe "Rrich_text_editor_set_read_only" rrich_text_editor_set_read_only :: Rid -> CInt -> IO ()

foreign import ccall safe "Rrich_text_editor_is_read_only" rrich_text_editor_is_read_only :: Rid -> IO CInt

-- | Text shown while the document is empty. XML: Placeholder.
foreign import ccall safe "Rrich_text_editor_set_placeholder" rrich_text_editor_set_placeholder :: Rid -> CString -> IO ()

-- | Shows or hides the toolbar (shown by default). XML: Toolbar.
foreign import ccall safe "Rrich_text_editor_set_toolbar" rrich_text_editor_set_toolbar :: Rid -> CInt -> IO ()

foreign import ccall safe "Rrich_text_editor_get_toolbar" rrich_text_editor_get_toolbar :: Rid -> IO CInt

-- | Formats what is typed as Markdown ("# ", "- ", **bold**...), on by default. XML: MarkdownShortcuts.
foreign import ccall safe "Rrich_text_editor_set_markdown_shortcuts" rrich_text_editor_set_markdown_shortcuts :: Rid -> CInt -> IO ()

-- | Underlines the misspelled words (off by default; widgets/spelling.c, as TextEditor). XML: SpellCheck, SpellLanguage.
foreign import ccall safe "Rrich_text_editor_set_spell_check" rrich_text_editor_set_spell_check :: Rid -> CInt -> IO ()

foreign import ccall safe "Rrich_text_editor_set_spell_language" rrich_text_editor_set_spell_language :: Rid -> CString -> IO ()

-- | The font of the text (titles are made from it, code is in the monospace font) and its size (0: the theme's). XML: Font, TextSize.
foreign import ccall safe "Rrich_text_editor_set_font" rrich_text_editor_set_font :: Rid -> Rid -> CFloat -> IO ()

-- | Scrolls so that the caret is seen.
foreign import ccall safe "Rrich_text_editor_scroll_to_caret" rrich_text_editor_scroll_to_caret :: Rid -> IO ()

foreign import ccall safe "Rrich_text_editor_set_changed_callback" rrich_text_editor_set_changed_callback :: Rid -> RRichTextChangedCallback -> Ptr () -> IO ()

-- | Called when the selection or the caret moved (to update a toolbar of the application).
foreign import ccall safe "Rrich_text_editor_set_selection_callback" rrich_text_editor_set_selection_callback :: Rid -> RRichTextChangedCallback -> Ptr () -> IO ()

foreign import ccall safe "Rrich_text_editor_set_link_callback" rrich_text_editor_set_link_callback :: Rid -> RRichTextLinkCallback -> Ptr () -> IO ()

-- | title Text shown in the bar; NULL shows the title of the window.
foreign import ccall safe "Rheader_bar_create" rheader_bar_create :: CString -> IO Rid

-- | title NULL shows the title of the window.
foreign import ccall safe "Rheader_bar_set_title" rheader_bar_set_title :: Rid -> CString -> IO ()

-- | buttons Bitmask of RHeaderButtons. All by default; the maximize button only shows on a resizable window.
foreign import ccall safe "Rheader_bar_set_buttons" rheader_bar_set_buttons :: Rid -> Word32 -> IO ()

-- | side R_HALIGN_RIGHT: minimize, maximize, close, as on Windows.
-- R_HALIGN_LEFT: three round colored buttons, as on macOS. Until it is
-- set, the side is the one of the system the program runs on (left on
-- macOS, right elsewhere), whatever the look.
foreign import ccall safe "Rheader_bar_set_button_side" rheader_bar_set_button_side :: Rid -> RHAlign -> IO ()

-- | align R_HALIGN_CENTER (default) or R_HALIGN_LEFT.
foreign import ccall safe "Rheader_bar_set_title_align" rheader_bar_set_title_align :: Rid -> RHAlign -> IO ()

-- | R_TRUE: the title sits in a dark tab hanging from the top edge of
-- the bar (slanted sides, round bottom corners). XML: TitleStyle="Notch".
foreign import ccall safe "Rheader_bar_set_title_notch" rheader_bar_set_title_notch :: Rid -> CInt -> IO ()

-- | R_FALSE removes the background of the bar: for a header that
-- floats above the content (in an Overlay) or sits inside a glass panel.
foreign import ccall safe "Rheader_bar_set_background" rheader_bar_set_background :: Rid -> CInt -> IO ()

foreign import ccall safe "Rdock_area_create" rdock_area_create :: IO Rid

-- | Adds a panel. The dock area takes ownership of the widget.
-- title    Text of its tab.
-- side     Where it goes.
-- relative A panel of the area to split or to share tabs with, or
--                 R_INVALID_ID for the whole area (with R_DOCK_TAB: the
--                 first group of tabs).
-- size     Part of the split space given to the new panel, 0..1
--                 (0 = a half, or a quarter along the whole area).
foreign import ccall safe "Rdock_area_add_panel" rdock_area_add_panel :: Rid -> Rid -> CString -> RDockSide -> Rid -> CFloat -> IO ()

-- | Moves a panel of the area somewhere else in it.
foreign import ccall safe "Rdock_area_move_panel" rdock_area_move_panel :: Rid -> Rid -> RDockSide -> Rid -> CFloat -> IO ()

-- | Removes a panel and deletes it.
foreign import ccall safe "Rdock_area_close_panel" rdock_area_close_panel :: Rid -> Rid -> IO ()

foreign import ccall safe "Rdock_area_set_panel_title" rdock_area_set_panel_title :: Rid -> Rid -> CString -> IO ()

-- | Icon drawn before the title of the tab of a panel (and on the chip while it is dragged).
-- texture Texture of the icon, R_INVALID_ID removes it.
-- u0,v0,u1,v1 Region of the texture (0, 0, 1, 1 : all of it).
-- tint    R_TRUE: the texture is a mask drawn in the text color of the tab (monochrome icons).
foreign import ccall safe "Rdock_area_set_panel_icon" rdock_area_set_panel_icon :: Rid -> Rid -> Rid -> CFloat -> CFloat -> CFloat -> CFloat -> CInt -> IO ()

-- | R_FALSE removes the close button of the tab of a panel. Panels can be closed by default.
foreign import ccall safe "Rdock_area_set_panel_closable" rdock_area_set_panel_closable :: Rid -> Rid -> CInt -> IO ()

-- | Takes a panel out of the arrangement without deleting it (a
-- window of an application closed from its menu). Its tab disappears
-- and its neighbours take its place; the area remembers where it was.
foreign import ccall safe "Rdock_area_hide_panel" rdock_area_hide_panel :: Rid -> Rid -> IO ()

-- | Puts a hidden panel back where it was, and brings its tab to the front (also for a panel that is not hidden).
foreign import ccall safe "Rdock_area_open_panel" rdock_area_open_panel :: Rid -> Rid -> IO ()

-- | Returns: R_TRUE when the panel is in the arrangement (not hidden), shown or behind another tab.
foreign import ccall safe "Rdock_area_is_panel_open" rdock_area_is_panel_open :: Rid -> Rid -> IO CInt

-- | R_TRUE: the close button of a tab hides its panel
-- (Rdock_area_hide_panel) instead of deleting it. XML: CloseHides="true".
-- The close callback is asked first either way.
foreign import ccall safe "Rdock_area_set_close_hides" rdock_area_set_close_hides :: Rid -> CInt -> IO ()

-- | Brings the tab of a panel to the front.
foreign import ccall safe "Rdock_area_show_panel" rdock_area_show_panel :: Rid -> Rid -> IO ()

-- | Returns: R_TRUE when the panel is the one shown in its group of tabs.
foreign import ccall safe "Rdock_area_is_panel_shown" rdock_area_is_panel_shown :: Rid -> Rid -> IO CInt

-- | R_FALSE stops the user from moving the panels (the borders can still be dragged).
foreign import ccall safe "Rdock_area_set_movable" rdock_area_set_movable :: Rid -> CInt -> IO ()

-- | Describes how the panels are arranged, as a short text to keep
-- in a settings file. Panels are named by their widget name
-- (Rwidget_set_name): unnamed panels are not part of the description.
-- Returns: A string valid until the next call.
foreign import ccall safe "Rdock_area_save_layout" rdock_area_save_layout :: Rid -> IO CString

-- | Arranges the panels as a saved description says. Panels of the
-- area that the description does not name keep a place; names it has
-- that match no panel are ignored in legacy descriptions. Versioned
-- descriptions with floating cards reject unknown or duplicate names.
-- Returns: R_FALSE when the text is not a layout (nothing is changed).
foreign import ccall safe "Rdock_area_load_layout" rdock_area_load_layout :: Rid -> CString -> IO CInt

foreign import ccall safe "Rdock_area_set_close_callback" rdock_area_set_close_callback :: Rid -> RDockCloseCallback -> Ptr () -> IO ()

-- | Tearing: a tab dragged out of the area takes its panel to a
-- window of its own (a floating area of the same family), and a tab
-- dragged from such a window over the area docks it back where it is
-- dropped. A double click on the tab of a floating window, or closing
-- that window, puts its panels back where they were. Dragging the only
-- tab of a floating window moves the window. R_TRUE by default; XML:
-- Tearable="false". The functions of this area that take a panel also
-- work on its panels that are in floating windows.
foreign import ccall safe "Rdock_area_set_tearable" rdock_area_set_tearable :: Rid -> CInt -> IO ()

foreign import ccall safe "Rdock_area_is_tearable" rdock_area_is_tearable :: Rid -> IO CInt

-- | Default for future floats/tears; existing floating panels keep their mode.
foreign import ccall safe "Rdock_area_set_float_mode" rdock_area_set_float_mode :: Rid -> RDockFloatMode -> IO ()

-- | How the windows of torn-off panels are made (native windows,
-- R_DOCK_FLOAT_WINDOW; in-window cards are not windows).
-- flags    RWindowFlags they are created with: R_WINDOW_NO_RESIZE,
--                 R_WINDOW_BORDERLESS, R_WINDOW_CUSTOM_HEADER and
--                 R_WINDOW_TRANSPARENT (the others are ignored).
--                 R_WINDOW_DEFAULT by default.
-- callback May be NULL: the floating area is the whole window.
-- Dragging the only tab of such a window still moves it, and closing
-- it (its header bar's close button too) docks its panels back.
foreign import ccall safe "Rdock_area_set_float_window" rdock_area_set_float_window :: Rid -> Word32 -> RDockFloatWindowCallback -> Ptr () -> IO ()

-- | Floats a panel. Native mode: screen x/y; in-window mode: window-local logical x/y. Returns its containing window.
foreign import ccall safe "Rdock_area_float_panel" rdock_area_float_panel :: Rid -> Rid -> CInt -> CInt -> IO Rid

-- | A floating panel goes back where it was in the area.
foreign import ccall safe "Rdock_area_dock_panel" rdock_area_dock_panel :: Rid -> Rid -> IO ()

-- | The window a floating panel is in, R_INVALID_ID when it is docked in the area.
foreign import ccall safe "Rdock_area_get_panel_window" rdock_area_get_panel_window :: Rid -> Rid -> IO Rid

foreign import ccall safe "Rdock_area_set_changed_callback" rdock_area_set_changed_callback :: Rid -> RDockChangedCallback -> Ptr () -> IO ()

foreign import ccall safe "Risland_create" risland_create :: IO Rid

-- | Unfolds or folds the island. The changed callback is not called.
foreign import ccall safe "Risland_set_expanded" risland_set_expanded :: Rid -> CInt -> IO ()

foreign import ccall safe "Risland_is_expanded" risland_is_expanded :: Rid -> IO CInt

-- | Unfolds the island, and folds it back by itself after a while:
-- to tell something to the user. It stays open while the pointer is on it.
foreign import ccall safe "Risland_expand_for" risland_expand_for :: Rid -> CDouble -> IO ()

-- | R_TRUE (default): the island unfolds under the pointer and folds back when it leaves.
foreign import ccall safe "Risland_set_expand_on_hover" risland_set_expand_on_hover :: Rid -> CInt -> IO ()

-- | R_TRUE (default): a click on the island unfolds or folds it.
foreign import ccall safe "Risland_set_expand_on_click" risland_set_expand_on_click :: Rid -> CInt -> IO ()

-- | R_TRUE gives the island square upper corners: a notch that hangs
-- from the edge it touches, instead of a capsule that floats under it.
foreign import ccall safe "Risland_set_attached" risland_set_attached :: Rid -> CInt -> IO ()

-- | R_TRUE: on a screen with a camera housing at its top (the notch
-- of a MacBook), the island of a window (Rwindow_set_island) lives in the
-- housing itself, in a window of its own anchored to the screen: it stays
-- there when the window is moved, and takes the mouse and the keyboard as
-- usual. Folded, it is the housing grown into two ears: the first Spacer
-- of its folded content becomes the room of the camera (what is before
-- it shows on the left, what is after on the right). Unfolded, its
-- content starts under the camera.
--
-- It is in the housing while its window is the last one of the
-- application the user worked in, is shown, and is on that screen; it
-- goes back into its window otherwise, and on the window systems and
-- screens without a housing (where nothing changes). XML: Notch="true".
foreign import ccall safe "Risland_set_notch" risland_set_notch :: Rid -> CInt -> IO ()

foreign import ccall safe "Risland_get_notch" risland_get_notch :: Rid -> IO CInt

-- | R_TRUE while the island is in the camera housing of the screen.
foreign import ccall safe "Risland_is_in_notch" risland_is_in_notch :: Rid -> IO CInt

foreign import ccall safe "Risland_set_changed_callback" risland_set_changed_callback :: Rid -> RIslandChangedCallback -> Ptr () -> IO ()

-- | Shows a widget (usually an island) floating at the top of a
-- window, in the middle, above its content. The window takes ownership;
-- the previous one is deleted. R_INVALID_ID removes it. The padding of
-- its slot (Rslot_set_padding) is its distance from the top edge.
foreign import ccall safe "Rwindow_set_island" rwindow_set_island :: Rid -> Rid -> IO ()

foreign import ccall safe "Rwindow_get_island" rwindow_get_island :: Rid -> IO Rid

-- | A progress bar on the icon of the application: on the button of
-- the window in the taskbar (Windows), on the icon in the Dock (macOS),
-- on the launcher (Linux). There is one icon for the whole application in
-- the Dock and the launchers: the last window that set it is shown.
-- value From 0 to 1 (not used by NONE and INDETERMINATE).
-- Returns: R_FALSE where the system shows no progress.
foreign import ccall safe "Rwindow_set_taskbar_progress" rwindow_set_taskbar_progress :: Rid -> RTaskbarProgress -> CFloat -> IO CInt

-- | Asks the user to look at the window when it is not the active
-- one: its taskbar button flashes (Windows), the icon bounces in the
-- Dock (macOS), the window is marked urgent (X11, the launchers of
-- Linux). `critical`: until the user comes to the window; otherwise a few
-- times. Nothing happens when the window is already the active one.
foreign import ccall safe "Rwindow_request_attention" rwindow_request_attention :: Rid -> CInt -> IO CInt

-- | A short text on the icon of the application: a number of unread
-- messages, "!". macOS: the badge of the Dock. Windows: a small round
-- icon on the taskbar buttons of the windows, drawn from the text (one
-- to three characters fit). Linux: a number only (the text is read as
-- one; anything else shows nothing). NULL or "": no badge.
foreign import ccall safe "Rtaskbar_set_badge" rtaskbar_set_badge :: CString -> IO CInt

-- | The menu of the icon of the application in the Dock (macOS),
-- above the entries of the system. A MENU without a parent: its
-- MenuItems fire as when chosen in a window (clicked callback, action),
-- and what changes in it shows the next time the menu opens.
-- R_INVALID_ID: none. R_FALSE where the system has no such menu.
foreign import ccall safe "Rtaskbar_set_menu" rtaskbar_set_menu :: Rid -> IO CInt

-- | The tasks of the jump list of Windows (right click on the button
-- of the application in the taskbar, or on its tile in the Start menu).
-- Choosing one starts the application again with its arguments: the
-- application reads them as any other command line. count 0: none.
-- R_FALSE where there is no jump list.
foreign import ccall safe "Rtaskbar_set_jump_list" rtaskbar_set_jump_list :: Ptr RJumpTask -> CInt -> IO CInt

-- | Returns: R_TRUE when the system shows tray icons: always on Windows and
-- macOS; on Linux, when a host of StatusNotifierItem runs (the panel of
-- the desktop). An icon made where none runs yet appears when one starts.
foreign import ccall safe "Rtray_is_supported" rtray_is_supported :: IO CInt

-- | Puts an icon of the application beside the clock. While one
-- exists, the application goes on running when its last window closes
-- (Ris_running): Rquit (or the action app.quit) ends it.
-- Returns: R_INVALID_ID where the system has none.
foreign import ccall safe "Rtray_create" rtray_create :: IO Rid

foreign import ccall safe "Rtray_destroy" rtray_destroy :: Rid -> IO ()

foreign import ccall safe "Rtray_is_valid" rtray_is_valid :: Rid -> IO CInt

-- | The picture, from tightly packed RGBA8 pixels (straight alpha);
-- the system scales it (16 to 32 pixels square fit everywhere). Copied.
foreign import ccall safe "Rtray_set_icon" rtray_set_icon :: Rid -> Ptr Word8 -> CInt -> CInt -> IO ()

-- | The text shown when the pointer rests on the icon (and its title for the Linux panels).
foreign import ccall safe "Rtray_set_tooltip" rtray_set_tooltip :: Rid -> CString -> IO ()

-- | The menu the system shows for the icon: on a right click
-- (Windows, Linux), on a click (macOS). A MENU without a parent, whose
-- MenuItems fire as when chosen in a window; what changes in it shows
-- the next time it opens. R_INVALID_ID: none.
foreign import ccall safe "Rtray_set_menu" rtray_set_menu :: Rid -> Rid -> IO ()

-- | Called on a click: the left button (activate), the right one
-- when there is no menu, the middle one. On macOS an icon with a menu
-- opens it instead.
foreign import ccall safe "Rtray_set_clicked_callback" rtray_set_clicked_callback :: Rid -> RTrayClickedCallback -> Ptr () -> IO ()

-- | A short text shown beside the icon (macOS menu bar), drawn by the
-- system in its own font and colors; the item widens to fit it. NULL or
-- "": the icon alone. Systems that show no text there ignore it (the
-- tooltip is the place for it).
foreign import ccall safe "Rtray_set_title" rtray_set_title :: Rid -> CString -> IO ()

-- | Where the icon is on the screen, in the units and coordinates of
-- Rwindow_set_position (a window can then open just under it).
-- Returns: R_FALSE when the system does not tell (the outputs are then 0).
foreign import ccall safe "Rtray_get_rect" rtray_get_rect :: Rid -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

foreign import ccall safe "Rcolor_picker_create" rcolor_picker_create :: IO Rid

-- | Sets the color (0..1 each). The callback is not called.
foreign import ccall safe "Rcolor_picker_set_color" rcolor_picker_set_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rcolor_picker_get_color" rcolor_picker_get_color :: Rid -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | The same color as hue (0..360), saturation and value (0..1).
-- The picker remembers the hue of a gray and the saturation of black,
-- which red, green and blue cannot tell.
foreign import ccall safe "Rcolor_picker_set_hsv" rcolor_picker_set_hsv :: Rid -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rcolor_picker_get_hsv" rcolor_picker_get_hsv :: Rid -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Sets the color from text: "#RGB", "#RRGGBB", "#RRGGBBAA" (the
-- '#' may be left out) or one of the color names of the XML attributes.
-- A code without opacity leaves the opacity as it is.
-- Returns: R_FALSE when the text is not a color (the color is unchanged).
foreign import ccall safe "Rcolor_picker_set_hex" rcolor_picker_set_hex :: Rid -> CString -> IO CInt

-- | Returns: "#RRGGBB", or "#RRGGBBAA" when the opacity is shown and not full. Valid until the color changes.
foreign import ccall safe "Rcolor_picker_get_hex" rcolor_picker_get_hex :: Rid -> IO CString

-- | R_TRUE (default) shows the opacity strip and the fourth number. R_FALSE: colors are opaque.
foreign import ccall safe "Rcolor_picker_set_alpha_enabled" rcolor_picker_set_alpha_enabled :: Rid -> CInt -> IO ()

-- | The color shown next to the current one, to compare with what
-- was there before: clicking it comes back to it. Rcolor_picker_set_color
-- does not change it; a popup picker takes it when it opens.
foreign import ccall safe "Rcolor_picker_set_previous_color" rcolor_picker_set_previous_color :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Adds a color to the row of swatches: one click takes it.
foreign import ccall safe "Rcolor_picker_add_swatch" rcolor_picker_add_swatch :: Rid -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rcolor_picker_clear_swatches" rcolor_picker_clear_swatches :: Rid -> IO ()

foreign import ccall safe "Rcolor_picker_get_swatch_count" rcolor_picker_get_swatch_count :: Rid -> IO CInt

-- | R_TRUE turns the widget into a swatch that opens the picker in a popup.
foreign import ccall safe "Rcolor_picker_set_popup" rcolor_picker_set_popup :: Rid -> CInt -> IO ()

-- | R_TRUE hides the code and the numbers: only the square, the strips and the swatches.
foreign import ccall safe "Rcolor_picker_set_compact" rcolor_picker_set_compact :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcolor_picker_set_changed_callback" rcolor_picker_set_changed_callback :: Rid -> RColorChangedCallback -> Ptr () -> IO ()

-- | Red, green, blue (0..1) to hue (0..360), saturation, value (0..1).
foreign import ccall safe "Rcolor_rgb_to_hsv" rcolor_rgb_to_hsv :: CFloat -> CFloat -> CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

foreign import ccall safe "Rcolor_hsv_to_rgb" rcolor_hsv_to_rgb :: CFloat -> CFloat -> CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

foreign import ccall safe "Rtimeline_create" rtimeline_create :: IO Rid

-- | Length of the sequence. The view and the playhead stay within 0 .. duration.
foreign import ccall safe "Rtimeline_set_duration" rtimeline_set_duration :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rtimeline_get_duration" rtimeline_get_duration :: Rid -> IO CDouble

-- | Moves the playhead. The time callback is not called.
foreign import ccall safe "Rtimeline_set_time" rtimeline_set_time :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rtimeline_get_time" rtimeline_get_time :: Rid -> IO CDouble

-- | Frames per second. With a frame rate the ruler counts in
-- frames ("2:12" is second 2, frame 12) and everything snaps to frames;
-- 0 (default) counts in seconds and snaps to the marks of the ruler.
foreign import ccall safe "Rtimeline_set_frame_rate" rtimeline_set_frame_rate :: Rid -> CDouble -> IO ()

foreign import ccall safe "Rtimeline_get_frame_rate" rtimeline_get_frame_rate :: Rid -> IO CDouble

-- | R_FALSE lets items be placed anywhere (holding Alt while dragging does it for one move).
foreign import ccall safe "Rtimeline_set_snapping" rtimeline_set_snapping :: Rid -> CInt -> IO ()

-- | The part of the sequence that is shown. Zooming is showing less.
foreign import ccall safe "Rtimeline_set_view" rtimeline_set_view :: Rid -> CDouble -> CDouble -> IO ()

foreign import ccall safe "Rtimeline_get_view" rtimeline_get_view :: Rid -> Ptr CDouble -> Ptr CDouble -> IO ()

-- | Makes the playhead run by itself, at the speed of the clock,
-- calling the time callback at each frame; at the end it stops, or
-- starts again with Rtimeline_set_loop.
foreign import ccall safe "Rtimeline_set_playing" rtimeline_set_playing :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtimeline_is_playing" rtimeline_is_playing :: Rid -> IO CInt

foreign import ccall safe "Rtimeline_set_loop" rtimeline_set_loop :: Rid -> CInt -> IO ()

-- | Width of the column of the names of the tracks. 0 (default): fits the longest name.
foreign import ccall safe "Rtimeline_set_header_width" rtimeline_set_header_width :: Rid -> CFloat -> IO ()

-- | Returns: The width of the column of the names, as laid out now.
foreign import ccall safe "Rtimeline_get_header_width" rtimeline_get_header_width :: Rid -> IO CFloat

-- | Height of the ruler of time (and of the markers' flags band). 0 (default): automatic.
foreign import ccall safe "Rtimeline_set_ruler_height" rtimeline_set_ruler_height :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rtimeline_get_ruler_height" rtimeline_get_ruler_height :: Rid -> IO CFloat

-- | Height of the tracks that have none of their own (Rtimeline_set_track_height). 0 (default): automatic.
foreign import ccall safe "Rtimeline_set_default_track_height" rtimeline_set_default_track_height :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rtimeline_get_default_track_height" rtimeline_get_default_track_height :: Rid -> IO CFloat

-- | Returns: The track, or 0. Tracks are shown in the order they were added.
foreign import ccall safe "Rtimeline_add_track" rtimeline_add_track :: Rid -> CString -> IO CInt

-- | Removes a track and everything on it.
foreign import ccall safe "Rtimeline_remove_track" rtimeline_remove_track :: Rid -> CInt -> IO ()

foreign import ccall safe "Rtimeline_get_track_count" rtimeline_get_track_count :: Rid -> IO CInt

-- | Returns: The index-th track from the top, or 0.
foreign import ccall safe "Rtimeline_get_track" rtimeline_get_track :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rtimeline_set_track_name" rtimeline_set_track_name :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rtimeline_get_track_name" rtimeline_get_track_name :: Rid -> CInt -> IO CString

-- | Color of the clips and keys of the track that have none of their own.
foreign import ccall safe "Rtimeline_set_track_color" rtimeline_set_track_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> IO ()

-- | Height of the track in logical units; 0 = the default.
foreign import ccall safe "Rtimeline_set_track_height" rtimeline_set_track_height :: Rid -> CInt -> CFloat -> IO ()

-- | A locked track shows its items but does not let the user change them.
foreign import ccall safe "Rtimeline_set_track_locked" rtimeline_set_track_locked :: Rid -> CInt -> CInt -> IO ()

-- | A muted track is drawn dimmed; what muting means is up to the application.
foreign import ccall safe "Rtimeline_set_track_muted" rtimeline_set_track_muted :: Rid -> CInt -> CInt -> IO ()

-- | A property of the look of a track: "ClipStyle" (Solid,
-- Gradient, Tint, Outline), "KeyShape" (Diamond, Circle, Square...),
-- "KeySize", "ClipRadius", "Background" (its lane), or a part and a
-- property ("Clip.Glow", "Key.BorderColor"). "" or "Default" gives back
-- the one of the timeline.
-- Returns: R_FALSE when the name or the value is not one.
foreign import ccall safe "Rtimeline_set_track_style" rtimeline_set_track_style :: Rid -> CInt -> CString -> CString -> IO CInt

foreign import ccall safe "Rtimeline_is_track_muted" rtimeline_is_track_muted :: Rid -> CInt -> IO CInt

-- | Returns: The clip, or 0 when the track does not exist.
foreign import ccall safe "Rtimeline_add_clip" rtimeline_add_clip :: Rid -> CInt -> CDouble -> CDouble -> CString -> IO CInt

-- | Returns: The key, or 0.
foreign import ccall safe "Rtimeline_add_key" rtimeline_add_key :: Rid -> CInt -> CDouble -> IO CInt

-- | A named moment of the whole sequence, shown on the ruler and across the tracks.
foreign import ccall safe "Rtimeline_add_marker" rtimeline_add_marker :: Rid -> CDouble -> CString -> IO CInt

foreign import ccall safe "Rtimeline_remove_item" rtimeline_remove_item :: Rid -> CInt -> IO ()

-- | Removes every track, clip, key and marker.
foreign import ccall safe "Rtimeline_clear" rtimeline_clear :: Rid -> IO ()

foreign import ccall safe "Rtimeline_get_item_type" rtimeline_get_item_type :: Rid -> CInt -> IO RTimelineItem

-- | Returns: The track of a clip or of a key; 0 for a marker.
foreign import ccall safe "Rtimeline_get_item_track" rtimeline_get_item_track :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rtimeline_get_item_start" rtimeline_get_item_start :: Rid -> CInt -> IO CDouble

-- | Returns: The length of a clip; 0 for a key or a marker.
foreign import ccall safe "Rtimeline_get_item_length" rtimeline_get_item_length :: Rid -> CInt -> IO CDouble

-- | Moves an item: to another track (0 = keep), another start, another length (clips; negative = keep).
foreign import ccall safe "Rtimeline_set_item" rtimeline_set_item :: Rid -> CInt -> CInt -> CDouble -> CDouble -> IO ()

foreign import ccall safe "Rtimeline_set_item_label" rtimeline_set_item_label :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rtimeline_get_item_label" rtimeline_get_item_label :: Rid -> CInt -> IO CString

foreign import ccall safe "Rtimeline_set_item_color" rtimeline_set_item_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> IO ()

-- | A property of the look of one clip, key or marker: "Style"
-- (Solid, Gradient, Tint, Outline: clips), "Shape" (keys), or any
-- property of its part ("Background", "BorderColor", "Glow",
-- "CornerRadius", "Foreground" for its label...).
foreign import ccall safe "Rtimeline_set_item_style" rtimeline_set_item_style :: Rid -> CInt -> CString -> CString -> IO CInt

-- | The look the timeline starts from (R_PRESET_AUTO by default; Preset="..." in XML).
foreign import ccall safe "Rtimeline_set_preset" rtimeline_set_preset :: Rid -> RVisualPreset -> IO ()

foreign import ccall safe "Rtimeline_get_preset" rtimeline_get_preset :: Rid -> IO RVisualPreset

foreign import ccall safe "Rtimeline_get_item_count" rtimeline_get_item_count :: Rid -> IO CInt

-- | Returns: The index-th item, in the order they were added, or 0.
foreign import ccall safe "Rtimeline_get_item" rtimeline_get_item :: Rid -> CInt -> IO CInt

-- | Selects an item, alone or (add) with the ones already selected.
foreign import ccall safe "Rtimeline_select" rtimeline_select :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rtimeline_clear_selection" rtimeline_clear_selection :: Rid -> IO ()

foreign import ccall safe "Rtimeline_is_selected" rtimeline_is_selected :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rtimeline_get_selection_count" rtimeline_get_selection_count :: Rid -> IO CInt

foreign import ccall safe "Rtimeline_get_selected" rtimeline_get_selected :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rtimeline_set_time_callback" rtimeline_set_time_callback :: Rid -> RTimelineTimeCallback -> Ptr () -> IO ()

-- | Called for each item the user moved, stretched or retimed, as
-- it happens. The action of the widget (OnChanged in XML) fires once
-- per gesture, when the button is released.
foreign import ccall safe "Rtimeline_set_changed_callback" rtimeline_set_changed_callback :: Rid -> RTimelineItemCallback -> Ptr () -> IO ()

-- | Called when the selection changed; `item` is the item just clicked, or 0.
foreign import ccall safe "Rtimeline_set_selection_callback" rtimeline_set_selection_callback :: Rid -> RTimelineItemCallback -> Ptr () -> IO ()

-- | Called when an item is double-clicked.
foreign import ccall safe "Rtimeline_set_activated_callback" rtimeline_set_activated_callback :: Rid -> RTimelineItemCallback -> Ptr () -> IO ()

-- | Called when the user deletes an item (the Delete key), before
-- it is removed: its values can still be read. Without this callback the
-- Delete key does nothing: the application decides what can be deleted.
foreign import ccall safe "Rtimeline_set_removed_callback" rtimeline_set_removed_callback :: Rid -> RTimelineItemCallback -> Ptr () -> IO ()

foreign import ccall safe "Rnode_graph_create" rnode_graph_create :: IO Rid

-- | x,y Top-left corner of the node, in the units of the canvas.
foreign import ccall safe "Rnode_graph_add_node" rnode_graph_add_node :: Rid -> CString -> CFloat -> CFloat -> IO CInt

-- | Removes a node, its pins, their links, and the widget it holds.
foreign import ccall safe "Rnode_graph_remove_node" rnode_graph_remove_node :: Rid -> CInt -> IO ()

foreign import ccall safe "Rnode_graph_clear" rnode_graph_clear :: Rid -> IO ()

foreign import ccall safe "Rnode_graph_get_node_count" rnode_graph_get_node_count :: Rid -> IO CInt

foreign import ccall safe "Rnode_graph_get_node" rnode_graph_get_node :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_set_node_title" rnode_graph_set_node_title :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rnode_graph_get_node_title" rnode_graph_get_node_title :: Rid -> CInt -> IO CString

foreign import ccall safe "Rnode_graph_set_node_position" rnode_graph_set_node_position :: Rid -> CInt -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rnode_graph_get_node_position" rnode_graph_get_node_position :: Rid -> CInt -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Size of a node on the canvas: Raven works it out from its title, its pins and its content.
foreign import ccall safe "Rnode_graph_get_node_size" rnode_graph_get_node_size :: Rid -> CInt -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Color of the header of the node; without one it takes the accent color of the theme.
foreign import ccall safe "Rnode_graph_set_node_color" rnode_graph_set_node_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> IO ()

-- | A property of the look of one node: "HeaderStyle" (Solid,
-- Gradient, Stripe, Tint, None), "HeaderColor", "TitleColor",
-- "Background", "BorderColor", "BorderWidth", "CornerRadius", "Glow",
-- "Icon" (an image file shown before its title), or a part and a property
-- ("Header.Gradient", "Node.ShadowSize"). "" or "Default" gives back the
-- one of the graph.
-- Returns: R_FALSE when the name or the value is not one.
foreign import ccall safe "Rnode_graph_set_node_style" rnode_graph_set_node_style :: Rid -> CInt -> CString -> CString -> IO CInt

-- | Puts a widget inside the node, under its pins: the graph owns
-- it from now on. R_INVALID_ID removes (and deletes) the one it had.
foreign import ccall safe "Rnode_graph_set_node_content" rnode_graph_set_node_content :: Rid -> CInt -> Rid -> IO ()

foreign import ccall safe "Rnode_graph_get_node_content" rnode_graph_get_node_content :: Rid -> CInt -> IO Rid

-- | Name of the node, the `Name` of its XML element: what
-- <Link From="name.pin"> and Rnode_graph_find_node look for. Not shown.
foreign import ccall safe "Rnode_graph_set_node_name" rnode_graph_set_node_name :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rnode_graph_get_node_name" rnode_graph_get_node_name :: Rid -> CInt -> IO CString

-- | Returns: The node of that name, or 0.
foreign import ccall safe "Rnode_graph_find_node" rnode_graph_find_node :: Rid -> CString -> IO CInt

-- | Value the application attaches to a node.
foreign import ccall safe "Rnode_graph_set_node_user_data" rnode_graph_set_node_user_data :: Rid -> CInt -> Ptr () -> IO ()

foreign import ccall safe "Rnode_graph_get_node_user_data" rnode_graph_get_node_user_data :: Rid -> CInt -> IO (Ptr ())

-- | type Free text, or NULL for a pin that links to any type. Returns: The pin, or 0.
foreign import ccall safe "Rnode_graph_add_input" rnode_graph_add_input :: Rid -> CInt -> CString -> CString -> IO CInt

foreign import ccall safe "Rnode_graph_add_output" rnode_graph_add_output :: Rid -> CInt -> CString -> CString -> IO CInt

foreign import ccall safe "Rnode_graph_remove_pin" rnode_graph_remove_pin :: Rid -> CInt -> IO ()

foreign import ccall safe "Rnode_graph_get_pin_node" rnode_graph_get_pin_node :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_is_pin_output" rnode_graph_is_pin_output :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_get_pin_label" rnode_graph_get_pin_label :: Rid -> CInt -> IO CString

foreign import ccall safe "Rnode_graph_get_pin_type" rnode_graph_get_pin_type :: Rid -> CInt -> IO CString

-- | Name of the pin for Rnode_graph_find_pin and for the links of XML; a pin without one answers to its label.
foreign import ccall safe "Rnode_graph_set_pin_name" rnode_graph_set_pin_name :: Rid -> CInt -> CString -> IO ()

-- | Returns: The pin of a node with that name (or label), or 0.
foreign import ccall safe "Rnode_graph_find_pin" rnode_graph_find_pin :: Rid -> CInt -> CString -> IO CInt

-- | Where a pin is on the canvas (the middle of its dot).
foreign import ccall safe "Rnode_graph_get_pin_position" rnode_graph_get_pin_position :: Rid -> CInt -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Returns: The index-th input (or output) of a node, or 0.
foreign import ccall safe "Rnode_graph_get_input" rnode_graph_get_input :: Rid -> CInt -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_get_output" rnode_graph_get_output :: Rid -> CInt -> CInt -> IO CInt

-- | Color of the pins of a type and of the links between them.
foreign import ccall safe "Rnode_graph_set_type_color" rnode_graph_set_type_color :: Rid -> CString -> CFloat -> CFloat -> CFloat -> IO ()

-- | A property of the pins of a type and of their links: "Shape"
-- (Circle, Ring, Square, Diamond, Triangle, Arrow), "Size", "Glow",
-- "LinkShape" (Bezier, Straight, Step, Angled), "LinkWidth", "LinkGlow".
foreign import ccall safe "Rnode_graph_set_type_style" rnode_graph_set_type_style :: Rid -> CString -> CString -> CString -> IO CInt

-- | The same for one pin ("Shape", "Size", "Glow", "Color").
foreign import ccall safe "Rnode_graph_set_pin_style" rnode_graph_set_pin_style :: Rid -> CInt -> CString -> CString -> IO CInt

-- | Links an output to an input, as the user does by dragging.
-- The connect callback is not asked.
-- Returns: The link; 0 when the pins cannot be linked (two inputs, the
-- same node, different types).
foreign import ccall safe "Rnode_graph_connect" rnode_graph_connect :: Rid -> CInt -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_disconnect" rnode_graph_disconnect :: Rid -> CInt -> IO ()

foreign import ccall safe "Rnode_graph_get_link_count" rnode_graph_get_link_count :: Rid -> IO CInt

foreign import ccall safe "Rnode_graph_get_link" rnode_graph_get_link :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_get_link_output" rnode_graph_get_link_output :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_get_link_input" rnode_graph_get_link_input :: Rid -> CInt -> IO CInt

-- | Returns: The link that arrives at an input pin, or 0.
foreign import ccall safe "Rnode_graph_get_input_link" rnode_graph_get_input_link :: Rid -> CInt -> IO CInt

-- | Adds a group: a titled frame behind the nodes, to say what a part
-- of the graph is for. Dragged by its title, it takes along the nodes and
-- the groups that are whole inside it; its corner resizes it. x, y: its
-- top-left corner on the canvas. Returns its number (never that of a
-- node), or 0.
foreign import ccall safe "Rnode_graph_add_group" rnode_graph_add_group :: Rid -> CString -> CFloat -> CFloat -> CFloat -> CFloat -> IO CInt

-- | Removes a group; what it holds stays.
foreign import ccall safe "Rnode_graph_remove_group" rnode_graph_remove_group :: Rid -> CInt -> IO ()

foreign import ccall safe "Rnode_graph_get_group_count" rnode_graph_get_group_count :: Rid -> IO CInt

foreign import ccall safe "Rnode_graph_get_group" rnode_graph_get_group :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_set_group_title" rnode_graph_set_group_title :: Rid -> CInt -> CString -> IO ()

foreign import ccall safe "Rnode_graph_get_group_title" rnode_graph_get_group_title :: Rid -> CInt -> IO CString

-- | Moves or resizes a group alone: the nodes stay where they are.
foreign import ccall safe "Rnode_graph_set_group_rect" rnode_graph_set_group_rect :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rnode_graph_get_group_rect" rnode_graph_get_group_rect :: Rid -> CInt -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Color of the frame and of its title; a negative component restores the color of the look.
foreign import ccall safe "Rnode_graph_set_group_color" rnode_graph_set_group_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rnode_graph_is_group_selected" rnode_graph_is_group_selected :: Rid -> CInt -> IO CInt

-- | The group under a point of the widget (x, y as in the events), the smallest of several, or 0 (a menu for a group).
foreign import ccall safe "Rnode_graph_get_group_at" rnode_graph_get_group_at :: Rid -> CFloat -> CFloat -> IO CInt

-- | What the middle of the widget shows: a point of the canvas, and how large (1 = one unit per logical unit).
foreign import ccall safe "Rnode_graph_set_view" rnode_graph_set_view :: Rid -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rnode_graph_get_view" rnode_graph_get_view :: Rid -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Converts a point of the widget (from its corner, as in the events) to the canvas, and back, with the view as it is shown now.
foreign import ccall safe "Rnode_graph_to_canvas" rnode_graph_to_canvas :: Rid -> CFloat -> CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

foreign import ccall safe "Rnode_graph_from_canvas" rnode_graph_from_canvas :: Rid -> CFloat -> CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | Moves and zooms so that every node shows.
foreign import ccall safe "Rnode_graph_frame_all" rnode_graph_frame_all :: Rid -> IO ()

-- | R_FALSE hides the grid of dots (shown by default).
foreign import ccall safe "Rnode_graph_set_grid_visible" rnode_graph_set_grid_visible :: Rid -> CInt -> IO ()

-- | R_TRUE shows the whole graph, small, in the bottom right corner
-- (Minimap="true" in XML; hidden by default): its nodes in their colors,
-- and a frame around what the widget shows. A press there brings the
-- view, a drag moves it. A graph too small for it does not show it.
foreign import ccall safe "Rnode_graph_set_minimap" rnode_graph_set_minimap :: Rid -> CInt -> IO ()

foreign import ccall safe "Rnode_graph_get_minimap" rnode_graph_get_minimap :: Rid -> IO CInt

-- | The pulses of light that run along the links, from output to
-- input. By default they run while the pointer is over the graph, and
-- the window rests the rest of the time. R_TRUE makes them run all the
-- time (the window then draws without pause); R_FALSE stops them.
foreign import ccall safe "Rnode_graph_set_flow_visible" rnode_graph_set_flow_visible :: Rid -> CInt -> IO ()

-- | R_TRUE: the user can look but not move, link or delete.
foreign import ccall safe "Rnode_graph_set_read_only" rnode_graph_set_read_only :: Rid -> CInt -> IO ()

-- | The look the graph starts from (R_PRESET_AUTO by default; Preset="..." in XML).
foreign import ccall safe "Rnode_graph_set_preset" rnode_graph_set_preset :: Rid -> RVisualPreset -> IO ()

foreign import ccall safe "Rnode_graph_get_preset" rnode_graph_get_preset :: Rid -> IO RVisualPreset

foreign import ccall safe "Rnode_graph_select_node" rnode_graph_select_node :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rnode_graph_clear_selection" rnode_graph_clear_selection :: Rid -> IO ()

foreign import ccall safe "Rnode_graph_is_node_selected" rnode_graph_is_node_selected :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_get_selection_count" rnode_graph_get_selection_count :: Rid -> IO CInt

foreign import ccall safe "Rnode_graph_get_selected_node" rnode_graph_get_selected_node :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rnode_graph_set_connect_callback" rnode_graph_set_connect_callback :: Rid -> RNodeGraphConnectCallback -> Ptr () -> IO ()

-- | Called after the user made a link, and before a link the user removed goes (its pins can still be read).
foreign import ccall safe "Rnode_graph_set_linked_callback" rnode_graph_set_linked_callback :: Rid -> RNodeGraphItemCallback -> Ptr () -> IO ()

foreign import ccall safe "Rnode_graph_set_unlinked_callback" rnode_graph_set_unlinked_callback :: Rid -> RNodeGraphItemCallback -> Ptr () -> IO ()

-- | Called for each node the user moved, when the button is released.
foreign import ccall safe "Rnode_graph_set_moved_callback" rnode_graph_set_moved_callback :: Rid -> RNodeGraphItemCallback -> Ptr () -> IO ()

-- | Called when the selection changed; `item` is the node just clicked, or 0.
foreign import ccall safe "Rnode_graph_set_selection_callback" rnode_graph_set_selection_callback :: Rid -> RNodeGraphItemCallback -> Ptr () -> IO ()

-- | Called when the user deletes a node (the Delete key), before
-- it is removed. Without this callback the Delete key only removes
-- links: the application decides whether nodes can be deleted.
foreign import ccall safe "Rnode_graph_set_removed_callback" rnode_graph_set_removed_callback :: Rid -> RNodeGraphItemCallback -> Ptr () -> IO ()

-- | Called for each group the user moved or resized, when the button is released; the nodes that moved with it are told as usual.
foreign import ccall safe "Rnode_graph_set_group_changed_callback" rnode_graph_set_group_changed_callback :: Rid -> RNodeGraphItemCallback -> Ptr () -> IO ()

-- | Called when the user deletes a selected group (the Delete key),
-- before it is removed. Without this callback the Delete key leaves the
-- groups.
foreign import ccall safe "Rnode_graph_set_group_removed_callback" rnode_graph_set_group_removed_callback :: Rid -> RNodeGraphItemCallback -> Ptr () -> IO ()

-- | Called when the user double-clicks a node (to open what it stands for).
foreign import ccall safe "Rnode_graph_set_activated_callback" rnode_graph_set_activated_callback :: Rid -> RNodeGraphItemCallback -> Ptr () -> IO ()

foreign import ccall safe "Rnode_graph_set_context_callback" rnode_graph_set_context_callback :: Rid -> RNodeGraphContextCallback -> Ptr () -> IO ()

-- | Double click on the empty canvas (`item` 0): the application acts
-- there (a search to add a node...). Without this callback it frames all nodes.
foreign import ccall safe "Rnode_graph_set_canvas_activated_callback" rnode_graph_set_canvas_activated_callback :: Rid -> RNodeGraphPointCallback -> Ptr () -> IO ()

-- | A wire the user pulled from a pin was released on nothing: `item` is
-- that pin, x, y where it was dropped (to offer a node to connect it to). The
-- wire draws back as usual.
foreign import ccall safe "Rnode_graph_set_wire_dropped_callback" rnode_graph_set_wire_dropped_callback :: Rid -> RNodeGraphPointCallback -> Ptr () -> IO ()

-- | A pin was clicked, not dragged (`item` is the pin, x, y on the canvas):
-- the application may link in two clicks (Rnode_graph_set_pin_emphasis shows where
-- the second may go). With this callback such a click neither detaches the wire
-- of an input nor counts as a wire dropped on nothing.
foreign import ccall safe "Rnode_graph_set_pin_clicked_callback" rnode_graph_set_pin_clicked_callback :: Rid -> RNodeGraphPointCallback -> Ptr () -> IO ()

-- | The node under a point of the widget (x, y as in the events: Rnode_graph_to_canvas), or 0.
foreign import ccall safe "Rnode_graph_get_node_at" rnode_graph_get_node_at :: Rid -> CFloat -> CFloat -> IO CInt

-- | The pin near a point of the widget (or whose tag is under it: Rnode_graph_set_pin_tag), or 0 (a menu for a pin).
foreign import ccall safe "Rnode_graph_get_pin_at" rnode_graph_get_pin_at :: Rid -> CFloat -> CFloat -> IO CInt

-- | The link under a point of the widget, or 0 (hidden links are never under it).
foreign import ccall safe "Rnode_graph_get_link_at" rnode_graph_get_link_at :: Rid -> CFloat -> CFloat -> IO CInt

-- | R_TRUE: this input keeps every link made to it (a state that several
-- transitions enter) instead of one. Pulling a wire from it starts a new one.
foreign import ccall safe "Rnode_graph_set_pin_multiple" rnode_graph_set_pin_multiple :: Rid -> CInt -> CInt -> IO ()

-- | R_TRUE: the node is running (live debug) : a soft ring breathes around it.
foreign import ccall safe "Rnode_graph_set_node_active" rnode_graph_set_node_active :: Rid -> CInt -> CInt -> IO ()

-- | Color of that ring (the success color of the theme by default).
foreign import ccall safe "Rnode_graph_set_node_active_color" rnode_graph_set_node_active_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> IO ()

-- | R_FALSE: the Delete key does not remove this node (the root of a tree, the output of a graph).
foreign import ccall safe "Rnode_graph_set_node_deletable" rnode_graph_set_node_deletable :: Rid -> CInt -> CInt -> IO ()

-- | Shows a node at once, without the animation a node added to a shown graph pops in with (an application that rebuilds its graph).
foreign import ccall safe "Rnode_graph_set_node_shown" rnode_graph_set_node_shown :: Rid -> CInt -> IO ()

-- | The same for a link made with Rnode_graph_connect: drawn whole at once instead of growing from its output.
foreign import ccall safe "Rnode_graph_set_link_shown" rnode_graph_set_link_shown :: Rid -> CInt -> IO ()

-- | An icon before the title: a texture of the application, shared by many nodes and not deleted with them (the "Icon" style loads one per node from a file). R_INVALID_ID removes it.
foreign import ccall safe "Rnode_graph_set_node_icon" rnode_graph_set_node_icon :: Rid -> CInt -> Rid -> IO ()

-- | A short text in a pill on the top right corner of the node ("1", "!"...); NULL or "" removes it.
foreign import ccall safe "Rnode_graph_set_node_badge" rnode_graph_set_node_badge :: Rid -> CInt -> CString -> IO ()

-- | A short text in a chip of the pin's color outside the node, beside the pin
-- (left of an input, right of an output): the name of what goes out or comes in
-- there, as a net label of a schematic. NULL or "" removes it.
foreign import ccall safe "Rnode_graph_set_pin_tag" rnode_graph_set_pin_tag :: Rid -> CInt -> CString -> IO ()

-- | R_TRUE: the link stays (its pins are linked, the application keeps
-- it) but is not drawn and not picked: its two ends are shown otherwise (pin
-- tags naming it, as the labels of a schematic stand for a wire).
foreign import ccall safe "Rnode_graph_set_link_hidden" rnode_graph_set_link_hidden :: Rid -> CInt -> CInt -> IO ()

-- | How much a pin stands out, as while a wire is pulled: 1 shows it as a pin
-- to go to, -1 steps it back, 0 as usual (an application that links in two clicks).
foreign import ccall safe "Rnode_graph_set_pin_emphasis" rnode_graph_set_pin_emphasis :: Rid -> CInt -> CInt -> IO ()

-- | The pin whose tag (Rnode_graph_set_pin_tag) is under a point of the widget, or 0: the chip only, not the pin.
foreign import ccall safe "Rnode_graph_get_tag_at" rnode_graph_get_tag_at :: Rid -> CFloat -> CFloat -> IO CInt

-- | R_TRUE: the pin's tag is drawn as under the pointer (a stronger fill, a
-- thicker edge) — every tag of one net lit while the pointer is on one of them.
foreign import ccall safe "Rnode_graph_set_pin_tag_lit" rnode_graph_set_pin_tag_lit :: Rid -> CInt -> CInt -> IO ()

-- | Pin labels wider than `width` (logical units) are cut short with an
-- ellipsis and the nodes are laid out with them so (compact ports); 0, the
-- default, shows every label whole.
foreign import ccall safe "Rnode_graph_set_pin_label_width" rnode_graph_set_pin_label_width :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rnode_graph_get_pin_label_width" rnode_graph_get_pin_label_width :: Rid -> IO CFloat

-- | Color of the badge pill of one node (Rnode_graph_set_node_badge); its text turns dark or light to suit it. A negative component restores the look's color.
foreign import ccall safe "Rnode_graph_set_node_badge_color" rnode_graph_set_node_badge_color :: Rid -> CInt -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rblock_editor_create" rblock_editor_create :: IO Rid

-- | A kind of block, and its block in the palette. Returns its index, -1 on an error.
foreign import ccall safe "Rblock_editor_add_kind" rblock_editor_add_kind :: Rid -> CString -> CString -> RBlockShape -> CString -> IO CInt

-- | Color of the blocks of a category (Raven picks one from its name otherwise).
foreign import ccall safe "Rblock_editor_set_category_color" rblock_editor_set_category_color :: Rid -> CString -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rblock_editor_set_palette_visible" rblock_editor_set_palette_visible :: Rid -> CInt -> IO ()

-- | A new block, the top of a script of its own at x, y (canvas units). Returns it, 0 on an error.
foreign import ccall safe "Rblock_editor_add_block" rblock_editor_add_block :: Rid -> CString -> CFloat -> CFloat -> IO CInt

-- | Removes a block and everything that hangs under it.
foreign import ccall safe "Rblock_editor_remove_block" rblock_editor_remove_block :: Rid -> CInt -> IO ()

foreign import ccall safe "Rblock_editor_clear" rblock_editor_clear :: Rid -> IO ()

-- | Puts a block (with what is under it) at a place of another one. R_FALSE when it does not fit there.
foreign import ccall safe "Rblock_editor_attach" rblock_editor_attach :: Rid -> CInt -> CInt -> RBlockPlace -> CInt -> IO CInt

-- | Takes a block (with what is under it) out: a script of its own at x, y.
foreign import ccall safe "Rblock_editor_detach" rblock_editor_detach :: Rid -> CInt -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rblock_editor_get_script_count" rblock_editor_get_script_count :: Rid -> IO CInt

-- | The top block of a script.
foreign import ccall safe "Rblock_editor_get_script" rblock_editor_get_script :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rblock_editor_get_kind" rblock_editor_get_kind :: Rid -> CInt -> IO CString

-- | The block under it, 0 if none.
foreign import ccall safe "Rblock_editor_get_next" rblock_editor_get_next :: Rid -> CInt -> IO CInt

foreign import ccall safe "Rblock_editor_get_mouth_count" rblock_editor_get_mouth_count :: Rid -> CInt -> IO CInt

-- | The first block in a mouth of a C block, 0 if empty.
foreign import ccall safe "Rblock_editor_get_body" rblock_editor_get_body :: Rid -> CInt -> CInt -> IO CInt

foreign import ccall safe "Rblock_editor_get_slot_count" rblock_editor_get_slot_count :: Rid -> CInt -> IO CInt

-- | The value block in a slot, 0 if the slot holds a typed value.
foreign import ccall safe "Rblock_editor_get_input" rblock_editor_get_input :: Rid -> CInt -> CInt -> IO CInt

-- | The typed value of a slot.
foreign import ccall safe "Rblock_editor_get_value" rblock_editor_get_value :: Rid -> CInt -> CInt -> IO CString

foreign import ccall safe "Rblock_editor_set_value" rblock_editor_set_value :: Rid -> CInt -> CInt -> CString -> IO ()

-- | Where a block hangs: the block it hangs from (0: the top of a script).
foreign import ccall safe "Rblock_editor_get_parent" rblock_editor_get_parent :: Rid -> CInt -> Ptr RBlockPlace -> Ptr CInt -> IO CInt

foreign import ccall safe "Rblock_editor_get_position" rblock_editor_get_position :: Rid -> CInt -> Ptr CFloat -> Ptr CFloat -> IO ()

-- | R_TRUE: the block is running: a halo breathes around it.
foreign import ccall safe "Rblock_editor_set_block_glow" rblock_editor_set_block_glow :: Rid -> CInt -> CInt -> IO ()

-- | Every script as text (valid until the next call).
foreign import ccall safe "Rblock_editor_save" rblock_editor_save :: Rid -> IO CString

-- | Replaces the scripts with those of a text from Rblock_editor_save.
foreign import ccall safe "Rblock_editor_load" rblock_editor_load :: Rid -> CString -> IO CInt

foreign import ccall safe "Rblock_editor_set_changed_callback" rblock_editor_set_changed_callback :: Rid -> RBlockEditorCallback -> Ptr () -> IO ()

foreign import ccall safe "Rblock_editor_set_clicked_callback" rblock_editor_set_clicked_callback :: Rid -> RBlockEditorCallback -> Ptr () -> IO ()

foreign import ccall safe "Rblock_editor_set_context_callback" rblock_editor_set_context_callback :: Rid -> RBlockEditorContextCallback -> Ptr () -> IO ()

-- | The choices of a %m slot of a kind, separated by '\n' ("" : the slot is typed in).
foreign import ccall safe "Rblock_editor_set_slot_options" rblock_editor_set_slot_options :: Rid -> CString -> CInt -> CString -> IO ()

-- | R_FALSE: the kind is not in the palette (its blocks stay where they are).
foreign import ccall safe "Rblock_editor_set_kind_visible" rblock_editor_set_kind_visible :: Rid -> CString -> CInt -> IO ()

-- | A new label for a kind (a function that takes one more input...).
-- The blocks of that kind keep the values of the slots that are still there.
foreign import ccall safe "Rblock_editor_set_kind_label" rblock_editor_set_kind_label :: Rid -> CString -> CString -> IO CInt

-- | R_FALSE: the user cannot delete the block (the entry of a function). Not saved.
foreign import ccall safe "Rblock_editor_set_block_deletable" rblock_editor_set_block_deletable :: Rid -> CInt -> CInt -> IO ()

foreign import ccall safe "Rblock_editor_get_selection_count" rblock_editor_get_selection_count :: Rid -> IO CInt

foreign import ccall safe "Rblock_editor_get_selected" rblock_editor_get_selected :: Rid -> CInt -> IO CInt

-- | Selects a block (add: R_FALSE clears the selection first ; block 0 : only clears).
foreign import ccall safe "Rblock_editor_select" rblock_editor_select :: Rid -> CInt -> CInt -> IO ()

-- | Pan (canvas units at the top left) and zoom.
foreign import ccall safe "Rblock_editor_get_view" rblock_editor_get_view :: Rid -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO ()

foreign import ccall safe "Rblock_editor_set_view" rblock_editor_set_view :: Rid -> CFloat -> CFloat -> CFloat -> IO ()

-- | The differences between two texts as a unified diff (the format
-- of `diff -u` and `git diff`), with `context` unchanged lines around each
-- change (3 is usual). `left_name` and `right_name` follow `---` and `+++`
-- (NULL: "a" and "b"). `flags`: RDiffFlags. It touches nothing else of
-- the library: it may be called from any thread.
-- Returns: The patch followed by a '\0' (an empty text when the texts are
-- the same), to release with Rmemory_free; NULL when a text is NULL.
-- `size` receives its length in bytes, and may be NULL.
foreign import ccall safe "Rdiff_unified" rdiff_unified :: CString -> CString -> CString -> CString -> CInt -> Word32 -> Ptr CSize -> IO CString

-- | The number of changes (runs of lines removed and / or added) between two texts. Any thread.
foreign import ccall safe "Rdiff_count_changes" rdiff_count_changes :: CString -> CString -> Word32 -> IO CInt

foreign import ccall safe "Rdiff_view_create" rdiff_view_create :: IO Rid

-- | The two texts to compare (NULL: empty). Lines end with "\n" or "\r\n".
foreign import ccall safe "Rdiff_view_set_texts" rdiff_view_set_texts :: Rid -> CString -> CString -> IO ()

-- | Names shown over the two sides (file names, "Before" / "After"); NULL: none. Their extension chooses the colors of the code.
foreign import ccall safe "Rdiff_view_set_names" rdiff_view_set_names :: Rid -> CString -> CString -> IO ()

-- | Compares two files. Their paths become the names unless names
-- were given. Returns: R_FALSE when a file cannot be read (it is compared
-- as empty).
foreign import ccall safe "Rdiff_view_load_files" rdiff_view_load_files :: Rid -> CString -> CString -> IO CInt

-- | Shows a patch (unified diff: the output of `git diff`, `diff -u`)
-- instead of two texts: each file with its name, each hunk with its header.
-- Returns: R_FALSE when the text holds no hunk (nothing is shown).
foreign import ccall safe "Rdiff_view_set_patch" rdiff_view_set_patch :: Rid -> CString -> IO CInt

foreign import ccall safe "Rdiff_view_set_mode" rdiff_view_set_mode :: Rid -> RDiffViewMode -> IO ()

foreign import ccall safe "Rdiff_view_get_mode" rdiff_view_get_mode :: Rid -> IO RDiffViewMode

-- | Unchanged lines shown around each change (3 by default); the
-- others are folded. A negative number shows every line.
foreign import ccall safe "Rdiff_view_set_context" rdiff_view_set_context :: Rid -> CInt -> IO ()

foreign import ccall safe "Rdiff_view_get_context" rdiff_view_get_context :: Rid -> IO CInt

-- | How lines are compared: RDiffFlags (0 by default). Not used by a patch.
foreign import ccall safe "Rdiff_view_set_flags" rdiff_view_set_flags :: Rid -> Word32 -> IO ()

foreign import ccall safe "Rdiff_view_get_flags" rdiff_view_get_flags :: Rid -> IO Word32

-- | Marks the words that changed inside a changed line (default R_TRUE).
foreign import ccall safe "Rdiff_view_set_word_diff" rdiff_view_set_word_diff :: Rid -> CInt -> IO ()

-- | Shows the numbers of the lines (default R_TRUE).
foreign import ccall safe "Rdiff_view_set_line_numbers" rdiff_view_set_line_numbers :: Rid -> CInt -> IO ()

-- | Colors the code as the text editor does: a language name of
-- Rlanguage_register ("C", "Python", "JSON"...), "None" for plain text,
-- NULL (default) to guess it from the extension of the names.
foreign import ccall safe "Rdiff_view_set_language" rdiff_view_set_language :: Rid -> CString -> IO ()

-- | The number of changes: runs of lines removed and / or added.
foreign import ccall safe "Rdiff_view_get_change_count" rdiff_view_get_change_count :: Rid -> IO CInt

-- | Where a change is: its first line and its number of lines on
-- each side (a count of 0: nothing on that side; the line is then the one
-- after which the other side's lines go). Returns: R_FALSE when there is
-- no such change.
foreign import ccall safe "Rdiff_view_get_change" rdiff_view_get_change :: Rid -> CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | Scrolls to a change (from 0) and marks it as the current one.
foreign import ccall safe "Rdiff_view_go_to_change" rdiff_view_go_to_change :: Rid -> CInt -> IO ()

-- | The current change, -1 before the first one is gone to.
foreign import ccall safe "Rdiff_view_get_current_change" rdiff_view_get_current_change :: Rid -> IO CInt

-- | Goes to the next / previous change. Returns: Its index, -1 when there is none.
foreign import ccall safe "Rdiff_view_next_change" rdiff_view_next_change :: Rid -> IO CInt

foreign import ccall safe "Rdiff_view_prev_change" rdiff_view_prev_change :: Rid -> IO CInt

-- | The rows shown, folds, hunk headers and notes included.
foreign import ccall safe "Rdiff_view_get_row_count" rdiff_view_get_row_count :: Rid -> IO CInt

-- | What a row shows, and the numbers of its lines (0 for a side it
-- has no line of). A fold gives the first line it hides on each side.
foreign import ccall safe "Rdiff_view_get_row" rdiff_view_get_row :: Rid -> CInt -> Ptr CInt -> Ptr CInt -> IO RDiffRowKind

-- | The text of a row on one side (in unified mode the side does not
-- matter for a line); a fold, a hunk, a file or a note give their label.
-- Valid until the next call. "" when there is none.
foreign import ccall safe "Rdiff_view_get_row_text" rdiff_view_get_row_text :: Rid -> CInt -> RDiffSide -> IO CString

-- | Shows the lines of a fold. Returns: R_FALSE when the row is not a fold.
foreign import ccall safe "Rdiff_view_expand" rdiff_view_expand :: Rid -> CInt -> IO CInt

-- | The first row at the top of the view; Rdiff_view_scroll_to_row brings one there.
foreign import ccall safe "Rdiff_view_get_first_visible_row" rdiff_view_get_first_visible_row :: Rid -> IO CInt

foreign import ccall safe "Rdiff_view_scroll_to_row" rdiff_view_scroll_to_row :: Rid -> CInt -> IO ()

-- | Attaches a short note to a line (a review comment, an error): a
-- mark in the gutter and the text in a row under the line, which is never
-- folded away. Several notes may go to one line.
foreign import ccall safe "Rdiff_view_add_annotation" rdiff_view_add_annotation :: Rid -> RDiffSide -> CInt -> CString -> IO ()

foreign import ccall safe "Rdiff_view_clear_annotations" rdiff_view_clear_annotations :: Rid -> IO ()

-- | The text selected by the user ("" when none), one line after another.
foreign import ccall safe "Rdiff_view_get_selected_text" rdiff_view_get_selected_text :: Rid -> IO CString

-- | Called when a line or its number is clicked (the action of the widget is fired too).
foreign import ccall safe "Rdiff_view_set_line_clicked_callback" rdiff_view_set_line_clicked_callback :: Rid -> RDiffViewLineCallback -> Ptr () -> IO ()

foreign import ccall safe "Rmermaid_view_create" rmermaid_view_create :: CString -> IO Rid

-- | The text of the diagram (NULL: none). It is read and laid out again.
foreign import ccall safe "Rmermaid_view_set_source" rmermaid_view_set_source :: Rid -> CString -> IO ()

foreign import ccall safe "Rmermaid_view_get_source" rmermaid_view_get_source :: Rid -> IO CString

-- | Reads the text of a file (a .mmd) as the diagram. Returns: R_FALSE when it cannot be read.
foreign import ccall safe "Rmermaid_view_load_file" rmermaid_view_load_file :: Rid -> CString -> IO CInt

-- | The kind of diagram read; R_MERMAID_NONE for an empty text or an error.
foreign import ccall safe "Rmermaid_view_get_kind" rmermaid_view_get_kind :: Rid -> IO RMermaidKind

-- | The line (from 1) of the first error of the text; 0 when it was read.
foreign import ccall safe "Rmermaid_view_get_error_line" rmermaid_view_get_error_line :: Rid -> IO CInt

-- | What the error is ("unknown statement \"foo\""); "" when none.
foreign import ccall safe "Rmermaid_view_get_error" rmermaid_view_get_error :: Rid -> IO CString

-- | "flowchart with 12 nodes and 11 links": the accessible name of the view.
foreign import ccall safe "Rmermaid_view_get_summary" rmermaid_view_get_summary :: Rid -> IO CString

-- | The nodes of a flowchart, state, class, ER or mindmap diagram,
-- the participants of a sequence diagram, the tasks of a Gantt chart, the
-- series of an XY chart, the periods of a timeline, the commits of a git
-- graph, or the slices of a pie.
foreign import ccall safe "Rmermaid_view_get_node_count" rmermaid_view_get_node_count :: Rid -> IO CInt

-- | A node: its name in the text, its label, and its rectangle in the
-- units of the diagram (Rmermaid_view_get_scale gives the size on screen).
-- Any pointer may be NULL. The texts are valid until the source changes.
-- Returns: R_FALSE when `index` is out of range.
foreign import ccall safe "Rmermaid_view_get_node" rmermaid_view_get_node :: Rid -> CInt -> Ptr CString -> Ptr CString -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> Ptr CFloat -> IO CInt

-- | Links of a flowchart, state, class, ER or mindmap diagram, Gantt dependencies, git commit links, or sequence messages.
foreign import ccall safe "Rmermaid_view_get_edge_count" rmermaid_view_get_edge_count :: Rid -> IO CInt

-- | The nodes a link goes from and to (indices of Rmermaid_view_get_node), and its label.
foreign import ccall safe "Rmermaid_view_get_edge" rmermaid_view_get_edge :: Rid -> CInt -> Ptr CInt -> Ptr CInt -> Ptr CString -> IO CInt

-- | The size of the diagram in its own units (at the font size of the widget).
foreign import ccall safe "Rmermaid_view_get_diagram_size" rmermaid_view_get_diagram_size :: Rid -> Ptr CFloat -> Ptr CFloat -> IO ()

foreign import ccall safe "Rmermaid_view_set_fit" rmermaid_view_set_fit :: Rid -> RMermaidFit -> IO ()

foreign import ccall safe "Rmermaid_view_get_fit" rmermaid_view_get_fit :: Rid -> IO RMermaidFit

-- | A factor applied to the size of the diagram (1 by default; 0.25 to 8).
foreign import ccall safe "Rmermaid_view_set_zoom" rmermaid_view_set_zoom :: Rid -> CFloat -> IO ()

foreign import ccall safe "Rmermaid_view_get_zoom" rmermaid_view_get_zoom :: Rid -> IO CFloat

-- | The scale the diagram is drawn at: the zoom, and what the fit made of it.
foreign import ccall safe "Rmermaid_view_get_scale" rmermaid_view_get_scale :: Rid -> IO CFloat

-- | Writes the view as shown as a PNG file (the window is captured,
-- Rwindow_capture). Returns: R_FALSE when the view is not in a shown
-- window, the backend cannot capture, or the file cannot be written.
foreign import ccall safe "Rmermaid_view_save_png" rmermaid_view_save_png :: Rid -> CString -> IO CInt

-- | Writes the diagram as an SVG file, in the colors of the theme.
foreign import ccall safe "Rmermaid_view_save_svg" rmermaid_view_save_svg :: Rid -> CString -> IO CInt

-- | The diagram as an SVG document, to release with Rmemory_free.
-- `size` receives its length in bytes, and may be NULL.
foreign import ccall safe "Rmermaid_view_to_svg" rmermaid_view_to_svg :: Rid -> Ptr CSize -> IO CString

-- | Reads a text without drawing it: what an editor checks as the
-- user types. Callable from any thread.
-- error_line Receives the line of the first error (from 1), 0 when none; may be NULL.
-- Returns: The kind of diagram; R_MERMAID_NONE when the text is empty or has an error.
foreign import ccall safe "Rmermaid_check" rmermaid_check :: CString -> Ptr CInt -> IO RMermaidKind

-- | What the first error of a text is ("unknown statement \"foo\""),
-- to release with Rmemory_free; NULL when the text has none. `size`
-- receives its length in bytes, and may be NULL. Callable from any thread.
foreign import ccall safe "Rmermaid_check_message" rmermaid_check_message :: CString -> Ptr CSize -> IO CString

-- | Shows a widget as a dialog of a window. The window takes
-- ownership of `content`: it is deleted when the dialog closes, so read
-- what you need from it before, or in `closed`.
-- The Escape key dismisses the dialog (result 0).
foreign import ccall safe "Rdialog_open" rdialog_open :: Rid -> Rid -> RDialogClosedCallback -> Ptr () -> IO ()

-- | Closes the dialog that contains a widget (the content itself or
-- anything inside it: the button that was clicked).
-- result Passed to the closed callback and returned by Rdialog_run.
foreign import ccall safe "Rdialog_close" rdialog_close :: Rid -> CInt -> IO ()

-- | Shows a dialog and waits until it closes. Returns its result.
foreign import ccall safe "Rdialog_run" rdialog_run :: Rid -> Rid -> IO CInt

-- | Shows a widget as a popup over the window, its top-left corner at
-- x, y (window coordinates; moved to stay inside the window): a search box,
-- a palette, a picker. Unlike a dialog it does not block the window: a click
-- outside it, or Escape, closes it. The application keeps the content (it is
-- not deleted on close) and can open it again. `closed` (may be NULL) is
-- called when it closes, with the result given to Rpopup_close (0 when dismissed).
-- The content draws its own background (a Border with a Background...).
foreign import ccall safe "Rpopup_open" rpopup_open :: Rid -> Rid -> CFloat -> CFloat -> RDialogClosedCallback -> Ptr () -> IO ()

-- | Closes the popup that contains a widget (the content or anything inside it).
foreign import ccall safe "Rpopup_close" rpopup_close :: Rid -> CInt -> IO ()

-- | Returns: R_TRUE while the widget is shown as a popup.
foreign import ccall safe "Rpopup_is_open" rpopup_is_open :: Rid -> IO CInt

-- | Returns: R_TRUE while a dialog is shown in the window.
foreign import ccall safe "Rwindow_has_dialog" rwindow_has_dialog :: Rid -> IO CInt

-- | Shows a message with buttons and waits for the answer.
-- window R_INVALID_ID: the first window of the application.
-- title  May be NULL.
foreign import ccall safe "Rmessage_box" rmessage_box :: Rid -> CString -> CString -> RMessageButtons -> IO RMessageResult

-- | Asks for a file to open.
-- desc May be NULL.
-- Returns: The path (UTF-8), valid until the next file dialog, or NULL when the user cancelled.
foreign import ccall safe "Rfile_dialog_open" rfile_dialog_open :: Ptr RFileDialogDesc -> IO CString

-- | Asks where to save a file. An existing file was confirmed by the user.
foreign import ccall safe "Rfile_dialog_save" rfile_dialog_save :: Ptr RFileDialogDesc -> IO CString

-- | Asks for a folder.
foreign import ccall safe "Rfile_dialog_select_folder" rfile_dialog_select_folder :: Ptr RFileDialogDesc -> IO CString

-- | What the last file dialog returned: several paths with R_FILE_DIALOG_MULTIPLE.
foreign import ccall safe "Rfile_dialog_get_result_count" rfile_dialog_get_result_count :: IO CInt

foreign import ccall safe "Rfile_dialog_get_result" rfile_dialog_get_result :: CInt -> IO CString

-- | Registers a file held in memory under a path: every file Raven
-- reads (XML documents and their Include, Source and Font attributes,
-- themes, textures, fonts, Rfile_read) is looked up here first, so that
-- resources embedded in the executable need no file beside it. A relative
-- path names the file as it is written in the XML once joined to the
-- folder of the document that names it (Rxml_set_base_path for a
-- document given as text), e.g. "ui/editor.xml". Paths compare with '/'
-- and '\\' alike. Memory files are not watched for live reload. Call it
-- after Rinit; Rshutdown forgets every file.
-- copy R_TRUE: Raven keeps a copy; R_FALSE: `data` must outlive Raven (static data).
foreign import ccall safe "Rfile_register_memory" rfile_register_memory :: CString -> Ptr () -> CSize -> CInt -> IO CInt

foreign import ccall safe "Rfile_unregister_memory" rfile_unregister_memory :: CString -> IO ()

-- | R_TRUE when `path` is a file registered with Rfile_register_memory.
foreign import ccall safe "Rfile_is_memory" rfile_is_memory :: CString -> IO CInt

-- | Whole files, with UTF-8 paths on every platform.
-- On Android and iOS, a relative path that names no file held in memory
-- and no file on disk is read from the app's package (the APK's assets/,
-- the bundle's resources), and so is every file Raven reads by its path.
-- Returns: Rfile_read: the content followed by a '\0', to release with
-- Rmemory_free; NULL when the file cannot be read. `size` may be NULL.
foreign import ccall safe "Rfile_read" rfile_read :: CString -> Ptr CSize -> IO CString

foreign import ccall safe "Rfile_write" rfile_write :: CString -> Ptr () -> CSize -> IO CInt

foreign import ccall safe "Rfile_browser_create" rfile_browser_create :: IO Rid

foreign import ccall safe "Rfile_browser_set_mode" rfile_browser_set_mode :: Rid -> RFileBrowserMode -> IO ()

-- | Shows a folder. "~" is the home of the user. Returns R_FALSE when it cannot be read.
foreign import ccall safe "Rfile_browser_set_directory" rfile_browser_set_directory :: Rid -> CString -> IO CInt

foreign import ccall safe "Rfile_browser_get_directory" rfile_browser_get_directory :: Rid -> IO CString

-- | Reads the folder again.
foreign import ccall safe "Rfile_browser_refresh" rfile_browser_refresh :: Rid -> IO ()

-- | Kinds of files the user chooses from; the first one is active. The strings are copied.
foreign import ccall safe "Rfile_browser_set_filters" rfile_browser_set_filters :: Rid -> Ptr RFileFilter -> CInt -> IO ()

foreign import ccall safe "Rfile_browser_set_show_hidden" rfile_browser_set_show_hidden :: Rid -> CInt -> IO ()

-- | R_TRUE lets several files be selected (Ctrl and Shift with a click).
foreign import ccall safe "Rfile_browser_set_multiple" rfile_browser_set_multiple :: Rid -> CInt -> IO ()

-- | R_FALSE hides the name field, the filter list and the buttons:
-- what remains is an explorer to put in a side panel. Shown by default.
foreign import ccall safe "Rfile_browser_set_controls_visible" rfile_browser_set_controls_visible :: Rid -> CInt -> IO ()

-- | R_FALSE hides the list of places on the left.
foreign import ccall safe "Rfile_browser_set_places_visible" rfile_browser_set_places_visible :: Rid -> CInt -> IO ()

-- | Name typed in the name field (save mode).
foreign import ccall safe "Rfile_browser_set_file_name" rfile_browser_set_file_name :: Rid -> CString -> IO ()

-- | Added to a name typed without extension, in save mode.
foreign import ccall safe "Rfile_browser_set_default_extension" rfile_browser_set_default_extension :: Rid -> CString -> IO ()

-- | Paths of the selected entries. The strings are valid until the selection or the folder changes.
foreign import ccall safe "Rfile_browser_get_selection_count" rfile_browser_get_selection_count :: Rid -> IO CInt

foreign import ccall safe "Rfile_browser_get_selection" rfile_browser_get_selection :: Rid -> CInt -> IO CString

-- | Selects an entry of the folder by its name.
foreign import ccall safe "Rfile_browser_select" rfile_browser_select :: Rid -> CString -> IO ()

foreign import ccall safe "Rfile_browser_set_accepted_callback" rfile_browser_set_accepted_callback :: Rid -> RFileBrowserCallback -> Ptr () -> IO ()

-- | Called by the Cancel button.
foreign import ccall safe "Rfile_browser_set_cancelled_callback" rfile_browser_set_cancelled_callback :: Rid -> RFileBrowserCallback -> Ptr () -> IO ()

-- | Called when the selection changes; `path` is the entry under the cursor, or NULL.
foreign import ccall safe "Rfile_browser_set_selection_changed_callback" rfile_browser_set_selection_changed_callback :: Rid -> RFileBrowserCallback -> Ptr () -> IO ()

-- | Returns: R_TRUE when the system took the notification.
foreign import ccall safe "Rnotification_show" rnotification_show :: CString -> CString -> RNotificationUrgency -> IO CInt

-- | R_FALSE when the system shows no notifications here (Rnotification_show then always uses
-- the fallback): the null platform, no notification server on Linux, an executable outside of a
-- bundle on macOS.
foreign import ccall safe "Rnotification_is_supported" rnotification_is_supported :: IO CInt

-- | Called with the notifications the system could not show; NULL: none.
foreign import ccall safe "Rnotification_set_fallback" rnotification_set_fallback :: RNotificationFallback -> Ptr () -> IO ()

-- | Called when the user clicks a notification of Rnotification_show
-- (on the UI thread), as R_NOTIFICATION_ACTIVATED of
-- Rnotification_set_callback, which also tells which one. NULL: none.
foreign import ccall safe "Rnotification_set_clicked_callback" rnotification_set_clicked_callback :: RNotificationClickedCallback -> Ptr () -> IO ()

-- | Shows a notification described by `desc` (see RNotificationDesc).
-- Returns: R_TRUE when the system took it; R_FALSE when it went to the fallback (or nowhere).
foreign import ccall safe "Rnotification_show_desc" rnotification_show_desc :: Ptr RNotificationDesc -> IO CInt

-- | Takes away the notification of that tag, shown by the system or by the fallback toast. The callback is not called.
foreign import ccall safe "Rnotification_close" rnotification_close :: CString -> IO ()

foreign import ccall safe "Rnotification_set_callback" rnotification_set_callback :: RNotificationCallback -> Ptr () -> IO ()

-- | R_TRUE (the default): a click on a notification (not on one of
-- its buttons) brings its window back before the callback is called:
-- shown again if it was hidden or minimized, in front, with the keyboard.
-- R_FALSE: the application does what it wants in the callback.
foreign import ccall safe "Rnotification_set_bring_to_front" rnotification_set_bring_to_front :: CInt -> IO ()

-- | A Toast that shows the notifications the system could not show,
-- with their title, icon and buttons; a click on one, or on a button, is
-- reported to Rnotification_set_callback as for the system's. Put it in
-- an Overlay (Queue="Stack" shows several at once). It takes the place
-- of the fallback callback (Rnotification_set_fallback). R_INVALID_ID: none.
foreign import ccall safe "Rnotification_set_fallback_toast" rnotification_set_fallback_toast :: Rid -> IO ()

-- | Whether the notifications of the system have that feature here (R_FALSE where there are none).
foreign import ccall safe "Rnotification_supports" rnotification_supports :: RNotificationFeature -> IO CInt

-- | What the user answered, without asking. Cheap: the platform
-- remembers it. On iOS the status of notifications is known shortly after
-- the start (R_PERMISSION_NOT_ASKED until then).
foreign import ccall safe "Rpermission_get_status" rpermission_get_status :: RPermission -> IO RPermissionStatus

-- | Asks the user, with the question of the system, when the status
-- is R_PERMISSION_NOT_ASKED or R_PERMISSION_DENIED; otherwise only answers
-- with the status. Several requests for the same permission share one
-- question. `callback` may be NULL.
foreign import ccall safe "Rpermission_request" rpermission_request :: RPermission -> RPermissionCallback -> Ptr () -> IO ()

-- | Opens the page of the application in the Settings of the system,
-- where the user changes what was refused for good (R_PERMISSION_BLOCKED).
-- Returns: R_FALSE when the platform has no such page.
foreign import ccall safe "Rpermission_open_settings" rpermission_open_settings :: IO CInt

-- | Returns: The name of a permission or a status ("camera", "granted"...), for logs.
foreign import ccall safe "Rpermission_to_string" rpermission_to_string :: RPermission -> IO CString

foreign import ccall safe "Rpermission_status_to_string" rpermission_status_to_string :: RPermissionStatus -> IO CString

-- | Asks for one file to read (several with R_FILE_DIALOG_MULTIPLE). `desc` may be NULL.
foreign import ccall safe "Rfile_open_async" rfile_open_async :: Ptr RFileDialogDesc -> RDeviceCallback -> Ptr () -> IO ()

-- | Saves `size` bytes (copied: `data` may be freed at once) as a
-- file where the user chooses, proposed under `desc->file_name`. The
-- callback gives the file as saved: its name, and its path on desktops.
foreign import ccall safe "Rfile_save_async" rfile_save_async :: Ptr RFileDialogDesc -> Ptr () -> CSize -> RDeviceCallback -> Ptr () -> IO ()

-- | Same as Rfile_save_async, for a file that already exists (a path Raven can read), copied where the user chooses.
foreign import ccall safe "Rfile_export_async" rfile_export_async :: Ptr RFileDialogDesc -> CString -> RDeviceCallback -> Ptr () -> IO ()

-- | Asks for a folder: desktops only for now (R_DEVICE_UNSUPPORTED on iOS and Android).
foreign import ccall safe "Rfile_select_folder_async" rfile_select_folder_async :: Ptr RFileDialogDesc -> RDeviceCallback -> Ptr () -> IO ()

-- | Returns: R_TRUE when Rcamera_take_photo can show a camera (none on desktops, nor in the iOS Simulator).
foreign import ccall safe "Rcamera_is_available" rcamera_is_available :: IO CInt

-- | Shows the camera of the system to take one photo. It asks for
-- R_PERMISSION_CAMERA first when needed (R_DEVICE_DENIED when refused).
-- The photo is a JPEG file in the cache of the application, with its
-- size in pixels, upright.
foreign import ccall safe "Rcamera_take_photo" rcamera_take_photo :: RDeviceCallback -> Ptr () -> IO ()

-- | Shows the photo picker of the system (desktops: a file dialog for
-- images). No permission is needed: the application only sees what the
-- user picks. Each photo is a file Raven can load (iOS: converted to JPEG
-- when it is HEIC).
-- max_count How many photos may be picked; 0: no limit.
foreign import ccall safe "Rphoto_pick" rphoto_pick :: CInt -> RDeviceCallback -> Ptr () -> IO ()

-- | Returns: R_TRUE when the device can play haptics (a phone; never a desktop).
foreign import ccall safe "Rhaptic_is_supported" rhaptic_is_supported :: IO CInt

-- | A short vibration, as the controls of the system play when
-- touched. Nothing happens where there are none, or when the user turned
-- them off. Returns: R_TRUE when it was handed to the system.
foreign import ccall safe "Rhaptic_play" rhaptic_play :: RHaptic -> IO CInt

-- | Shows the share sheet of the system with a text and / or a file,
-- to send them to another application (mail, chat, Files...). The
-- callback says R_DEVICE_DONE once something was chosen (Android: once the
-- sheet was shown; it does not tell more), R_DEVICE_CANCELLED when it was
-- closed. R_DEVICE_UNSUPPORTED on desktops.
foreign import ccall safe "Rshare_show" rshare_show :: Ptr RShareDesc -> RDeviceCallback -> Ptr () -> IO ()

-- | Sets the function that gets the answers to requests made before
-- a restart. Set it at the start, after Rinit: the answers waiting are
-- then given to it, and those that come later too, on the UI thread at a
-- later frame (never inside this call), each once. Until a callback is
-- set they are kept (Android: also across further restarts, for a day).
-- `callback` NULL keeps them again. Forgotten by Rshutdown.
foreign import ccall safe "Rdevice_set_restored_callback" rdevice_set_restored_callback :: RDeviceRestoredCallback -> Ptr () -> IO ()

-- | Shows a texture. R_INVALID_ID shows nothing.
foreign import ccall safe "Rviewport_set_texture" rviewport_set_texture :: Rid -> Rid -> IO ()

-- | How the texture is fitted in the widget. Default: R_STRETCH_FILL.
foreign import ccall safe "Rviewport_set_stretch" rviewport_set_stretch :: Rid -> RStretch -> IO ()

-- | R_TRUE flips the texture vertically (OpenGL framebuffers are bottom-up).
foreign import ccall safe "Rviewport_set_flip_y" rviewport_set_flip_y :: Rid -> CInt -> IO ()

foreign import ccall safe "Rviewport_set_draw_callback" rviewport_set_draw_callback :: Rid -> RViewportDrawCallback -> Ptr () -> IO ()

-- | Creates (or destroys) the native child window of the viewport.
-- The viewport must already be in a window.
-- Returns: R_TRUE on success.
foreign import ccall safe "Rviewport_set_native" rviewport_set_native :: Rid -> CInt -> IO CInt

-- | Fills `native` with the handles of the child window.
foreign import ccall safe "Rviewport_get_native_handle" rviewport_get_native_handle :: Rid -> Ptr RNativeWindow -> IO CInt

-- | Size of the viewport in pixels after the last layout.
foreign import ccall safe "Rviewport_get_pixel_size" rviewport_get_pixel_size :: Rid -> Ptr CInt -> Ptr CInt -> IO ()

foreign import ccall safe "Rviewport_set_resize_callback" rviewport_set_resize_callback :: Rid -> RViewportResizeCallback -> Ptr () -> IO ()

-- | R_TRUE redraws the window every frame while the viewport is
-- visible (game view). R_FALSE redraws only on Rwidget_invalidate (default).
foreign import ccall safe "Rviewport_set_realtime" rviewport_set_realtime :: Rid -> CInt -> IO ()

foreign import ccall safe "Rcustom_set_paint_callback" rcustom_set_paint_callback :: Rid -> RPaintCallback -> Ptr () -> IO ()

-- | Reports the desired size of the widget. Without it the widget asks for 0 x 0.
foreign import ccall safe "Rcustom_set_measure_callback" rcustom_set_measure_callback :: Rid -> RMeasureCallback -> Ptr () -> IO ()

-- | Filled rectangle with rounded corners (radius 0 = sharp).
foreign import ccall safe "Rdraw_rect" rdraw_rect :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Soft shadow or glow: a rounded rectangle blurred by `blur` logical units.
-- Offset the rectangle for a drop shadow, or draw it under a shape for a glow.
-- Nonpositive width, height or blur draws nothing. Uses the same primitive as Border shadows.
foreign import ccall safe "Rdraw_shadow" rdraw_shadow :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Outline of a rounded rectangle, drawn inside its bounds.
foreign import ccall safe "Rdraw_rect_outline" rdraw_rect_outline :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rdraw_circle" rdraw_circle :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Anti-aliased line with round caps.
foreign import ccall safe "Rdraw_line" rdraw_line :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Anti-aliased cubic Bezier curve from (x0, y0) to (x1, y1), pulled by two control points.
foreign import ccall safe "Rdraw_curve" rdraw_curve :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rdraw_triangle" rdraw_triangle :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Texture stretched to a rectangle and multiplied by a tint color.
foreign import ccall safe "Rdraw_image" rdraw_image :: Ptr RPainter -> Rid -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Draws UTF-8 text; (x, y) is the top-left corner of the first line.
-- font R_INVALID_ID uses the theme font.
-- size 0 uses R_METRIC_FONT_SIZE.
foreign import ccall safe "Rdraw_text" rdraw_text :: Ptr RPainter -> Rid -> CFloat -> CFloat -> CFloat -> CString -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Rounded rectangle of glass. It shows what was drawn before it,
-- frosted and bent along its rim, under a tint: (r, g, b) is the color of
-- the tint and `a` its strength (0 = clear glass, 1 = opaque color).
-- Works with any theme. Needs a backend that implements glass (the Vulkan
-- backend does).
foreign import ccall safe "Rdraw_glass" rdraw_glass :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

-- | Animates a value from the paint callback of a custom widget.
-- Moves the spring toward `target` by the time elapsed since the last
-- frame and returns its value. While it moves, the window keeps drawing
-- frames by itself. The first call puts the spring on its target.
--
--     static RSpring size;                                  (zeroed)
--     float s = Rdraw_spring(painter, &size, hovered ? 1.0f : 0.0f, R_MOTION_BOUNCY);
--     Rdraw_circle(painter, cx, cy, 20.0f + 8.0f * s, ...);
foreign import ccall safe "Rdraw_spring" rdraw_spring :: Ptr RPainter -> Ptr RSpring -> CFloat -> RMotion -> IO CFloat

-- | Pushes a spring away from its target (units per second): it bounces back.
foreign import ccall safe "Rspring_kick" rspring_kick :: Ptr RSpring -> CFloat -> IO ()

-- | Puts a spring at rest on a value, without animation.
foreign import ccall safe "Rspring_set" rspring_set :: Ptr RSpring -> CFloat -> IO ()

-- | Restricts the following draws to a rectangle, intersected with the current one.
foreign import ccall safe "Rdraw_push_clip_rect" rdraw_push_clip_rect :: Ptr RPainter -> CFloat -> CFloat -> CFloat -> CFloat -> IO ()

foreign import ccall safe "Rdraw_pop_clip_rect" rdraw_pop_clip_rect :: Ptr RPainter -> IO ()

-- | A shader from SPIR-V code (a fragment shader written with
-- raven_effect.glsl, as in a .spv file): `size` bytes, copied. R_INVALID_ID
-- when the code is not SPIR-V; a backend that refuses it reports an error
-- and the effect is drawn as a rectangle.
foreign import ccall safe "Rshader_create" rshader_create :: Ptr () -> CSize -> Word32 -> IO Rid

-- | The same, from a .spv file (UTF-8 path, relative to the current folder).
foreign import ccall safe "Rshader_create_from_file" rshader_create_from_file :: CString -> Word32 -> IO Rid

foreign import ccall safe "Rshader_destroy" rshader_destroy :: Rid -> IO ()

foreign import ccall safe "Rshader_is_valid" rshader_is_valid :: Rid -> IO CInt

foreign import ccall safe "Rshader_get_flags" rshader_get_flags :: Rid -> IO Word32

-- | A built-in effect, created the first time it is asked for.
foreign import ccall safe "Reffect_get" reffect_get :: REffect -> IO Rid

-- | A built-in effect by its name ("aurora", "shimmer", "neon", "ripple", "plasma", "grain", "spotlight", "mesh"), or R_INVALID_ID.
foreign import ccall safe "Reffect_find" reffect_find :: CString -> IO Rid

foreign import ccall safe "Reffect_get_name" reffect_get_name :: REffect -> IO CString

-- | Its colors and parameters when nothing else is given (Rshader_look_init uses them).
foreign import ccall safe "Reffect_get_defaults" reffect_get_defaults :: REffect -> Ptr RShaderLook -> IO ()

-- | White to white, no parameter, no texture, square corners, animated when the shader is.
foreign import ccall safe "Rshader_look_init" rshader_look_init :: Ptr RShaderLook -> IO ()

-- | Fills a look with the defaults of the shader when it is a built-in effect (else Rshader_look_init).
foreign import ccall safe "Rshader_look_defaults" rshader_look_defaults :: Rid -> Ptr RShaderLook -> IO ()

-- | From a paint callback: draws the effect over a rectangle of the
-- widget (logical units, from its top left corner).
foreign import ccall safe "Rdraw_shader" rdraw_shader :: Ptr RPainter -> Rid -> CFloat -> CFloat -> CFloat -> CFloat -> Ptr RShaderLook -> IO ()

-- | The background of a border becomes an effect (its Background,
-- if any, is drawn under it; its child over it). R_INVALID_ID removes it.
-- XML: Effect="aurora" or Effect="file.spv", EffectColor, EffectColor2,
-- EffectParams="a,b,c,d", EffectAnimate, EffectBackdrop (for a file).
foreign import ccall safe "Rborder_set_effect" rborder_set_effect :: Rid -> Rid -> Ptr RShaderLook -> IO ()

foreign import ccall safe "Rborder_get_effect" rborder_get_effect :: Rid -> IO Rid

-- | Creates a window from a document whose root element is <Window>.
-- xml  UTF-8 text. It does not need to be null-terminated.
-- size Size of the text in bytes.
-- Returns: The window, or R_INVALID_ID. Parse errors are reported with
--         their line and column through the error callback (R_ERROR_XML).
foreign import ccall safe "Rwindow_create_from_xml" rwindow_create_from_xml :: CString -> CSize -> IO Rid

foreign import ccall safe "Rwindow_create_from_xml_file" rwindow_create_from_xml_file :: CString -> IO Rid

-- | Creates a widget tree from a document whose root element is a
-- widget. The caller owns the returned widget until it is added to a parent.
foreign import ccall safe "Rwidget_create_from_xml" rwidget_create_from_xml :: CString -> CSize -> IO Rid

foreign import ccall safe "Rwidget_create_from_xml_file" rwidget_create_from_xml_file :: CString -> IO Rid

-- | A folder looked into after the one of the document (see above),
-- and the first one for the documents given from memory. NULL or "": none.
foreign import ccall safe "Rxml_set_base_path" rxml_set_base_path :: CString -> IO ()

-- | Turns auto-loading on or off (see above). It is on by default;
-- the environment variable RAVEN_AUTO_LOAD=0 turns it off without
-- rebuilding. Turned off, the register functions are the only way in;
-- the places where paths are looked for stay the same.
foreign import ccall safe "Rxml_set_auto_load" rxml_set_auto_load :: CInt -> IO ()

foreign import ccall safe "Rxml_get_auto_load" rxml_get_auto_load :: IO CInt

-- | Turns live reload on or off. It is on by default, except in
-- the browser (Emscripten), where watching files would keep the page
-- drawing; the environment variable RAVEN_LIVE_RELOAD=0 or 1 changes the
-- default without rebuilding. When off, files are never looked at again.
foreign import ccall safe "Rxml_set_live_reload" rxml_set_live_reload :: CInt -> IO ()

foreign import ccall safe "Rxml_get_live_reload" rxml_get_live_reload :: IO CInt

foreign import ccall safe "Rxml_set_reload_callback" rxml_set_reload_callback :: RXmlReloadCallback -> Ptr () -> IO ()

-- | Looks at the files now, without waiting for the next look
-- (there are five per second), even when live reload is off.
-- Returns: The number of files found changed.
foreign import ccall safe "Rxml_check_files" rxml_check_files :: IO CInt

-- | Reads the <Widget Name="..."> declarations of a document (its
-- root, or the children of a <Widgets> root) so that the tags they
-- declare can be used in the documents loaded afterwards.
-- Returns: The number of tags declared.
foreign import ccall safe "Rxml_register_widgets" rxml_register_widgets :: CString -> CSize -> IO CInt

foreign import ccall safe "Rxml_register_widgets_from_file" rxml_register_widgets_from_file :: CString -> IO CInt

foreign import ccall safe "Rxml_unregister_widget" rxml_unregister_widget :: CString -> IO ()

foreign import ccall safe "Rxml_is_widget_registered" rxml_is_widget_registered :: CString -> IO CInt

-- | The declared tags, for tools that list them.
foreign import ccall safe "Rxml_get_registered_widget_count" rxml_get_registered_widget_count :: IO CInt

foreign import ccall safe "Rxml_get_registered_widget_name" rxml_get_registered_widget_name :: CInt -> IO CString

-- | Registers a tag (or replaces what it was registered with).
-- Returns: R_FALSE when the name is the one of a widget of Raven, or when too many tags are registered (64).
foreign import ccall safe "Rxml_register_tag" rxml_register_tag :: CString -> RXmlTagCreateCallback -> RXmlTagAttributeCallback -> Ptr () -> IO CInt

foreign import ccall safe "Rxml_unregister_tag" rxml_unregister_tag :: CString -> IO ()

foreign import ccall safe "Rxml_is_tag_registered" rxml_is_tag_registered :: CString -> IO CInt

-- | The path of a file named in a document: as the attributes
-- Source of Raven read it, looked for where files are looked for (see
-- Rxml_set_base_path): the folder of the document being loaded (while it
-- loads) and its subfolders, the base path, the current folder, PATH.
-- When no place holds it, the path it would have next to the document
-- (else in the base path). For the attributes of the tags made by code
-- that name files.
-- Returns: The path; valid until the next call.
foreign import ccall safe "Rxml_resolve_path" rxml_resolve_path :: CString -> IO CString

-- | Sets a property from text, with the names and value syntax of the
-- XML attributes. Handy for scripting and data-driven tools.
-- Returns: R_TRUE when the attribute exists for this widget and the value is valid.
foreign import ccall safe "Rwidget_set_attribute" rwidget_set_attribute :: Rid -> CString -> CString -> IO CInt

-- | A new document with one element.
foreign import ccall safe "Rxml_document_create" rxml_document_create :: CString -> IO Rid

-- | Reads a text into a document. Comments are kept.
-- error When not NULL, a mistake in the text is described there
-- and nothing is reported; when NULL it goes to the error callback.
-- Returns: The document, or R_INVALID_ID.
foreign import ccall safe "Rxml_document_parse" rxml_document_parse :: CString -> CSize -> Ptr RXmlError -> IO Rid

-- | Reads a file. The paths written in it are relative to its folder.
foreign import ccall safe "Rxml_document_load" rxml_document_load :: CString -> IO Rid

-- | Releases a document and its nodes. What was built from it lives on.
foreign import ccall safe "Rxml_document_destroy" rxml_document_destroy :: Rid -> IO ()

foreign import ccall safe "Rxml_document_is_valid" rxml_document_is_valid :: Rid -> IO CInt

foreign import ccall safe "Rxml_document_get_root" rxml_document_get_root :: Rid -> IO Rid

-- | Writes the document as text, one element per line, indented
-- with tabs. Rxml_node_get_line then says where each node was written.
-- Returns: The text, valid until the next call for this document or its destruction.
foreign import ccall safe "Rxml_document_to_string" rxml_document_to_string :: Rid -> IO CString

foreign import ccall safe "Rxml_document_save" rxml_document_save :: Rid -> CString -> IO CInt

-- | Builds the widgets the document describes, as
-- Rwidget_create_from_xml does. When the root is a <Window>, builds what
-- the window would show (R_INVALID_ID when it is empty).
foreign import ccall safe "Rxml_document_create_widget" rxml_document_create_widget :: Rid -> IO Rid

-- | Builds the window the document describes, as Rwindow_create_from_xml does.
foreign import ccall safe "Rxml_document_create_window" rxml_document_create_window :: Rid -> IO Rid

foreign import ccall safe "Rxml_node_is_valid" rxml_node_is_valid :: Rid -> IO CInt

foreign import ccall safe "Rxml_node_get_document" rxml_node_get_document :: Rid -> IO Rid

-- | Returns: The tag of an element, "" for a comment.
foreign import ccall safe "Rxml_node_get_tag" rxml_node_get_tag :: Rid -> IO CString

foreign import ccall safe "Rxml_node_set_tag" rxml_node_set_tag :: Rid -> CString -> IO ()

foreign import ccall safe "Rxml_node_is_comment" rxml_node_is_comment :: Rid -> IO CInt

-- | The text inside an element (<Label>this</Label>), or the text of a comment.
foreign import ccall safe "Rxml_node_get_text" rxml_node_get_text :: Rid -> IO CString

foreign import ccall safe "Rxml_node_set_text" rxml_node_set_text :: Rid -> CString -> IO ()

foreign import ccall safe "Rxml_node_get_parent" rxml_node_get_parent :: Rid -> IO Rid

foreign import ccall safe "Rxml_node_get_child_count" rxml_node_get_child_count :: Rid -> IO CInt

foreign import ccall safe "Rxml_node_get_child" rxml_node_get_child :: Rid -> CInt -> IO Rid

-- | Returns: The place of a node among the children of its parent; 0 for the root.
foreign import ccall safe "Rxml_node_get_index" rxml_node_get_index :: Rid -> IO CInt

-- | index Where among the children; -1 for the end.
-- Returns: The new node; R_INVALID_ID (R_ERROR_XML) when it would be nested
--         deeper than a document can be: 256 levels under the root, as
--         when a text is read. The same holds for the functions below.
foreign import ccall safe "Rxml_node_add_child" rxml_node_add_child :: Rid -> CString -> CInt -> IO Rid

foreign import ccall safe "Rxml_node_add_comment" rxml_node_add_comment :: Rid -> CString -> CInt -> IO Rid

-- | Reads a piece of XML (one element and what it contains) and
-- adds it: what a palette, a paste or a template inserts.
foreign import ccall safe "Rxml_node_add_xml" rxml_node_add_xml :: Rid -> CString -> CSize -> CInt -> IO Rid

-- | Removes a node and what it contains. The root stays.
foreign import ccall safe "Rxml_node_remove" rxml_node_remove :: Rid -> IO ()

-- | Moves a node, with what it contains, under another parent of
-- the same document or elsewhere under its own.
-- index Where among the children of the new parent, counted once the node has left its place; -1 for the end.
-- Returns: R_FALSE when it cannot be done (the root, a parent that is inside the node, or a place too deep).
foreign import ccall safe "Rxml_node_move" rxml_node_move :: Rid -> Rid -> CInt -> IO CInt

-- | Copies a node and what it contains, right after it. Returns the copy.
foreign import ccall safe "Rxml_node_duplicate" rxml_node_duplicate :: Rid -> IO Rid

-- | The node as text. Valid until the next call for this document.
foreign import ccall safe "Rxml_node_to_string" rxml_node_to_string :: Rid -> IO CString

foreign import ccall safe "Rxml_node_get_attribute_count" rxml_node_get_attribute_count :: Rid -> IO CInt

foreign import ccall safe "Rxml_node_get_attribute_name" rxml_node_get_attribute_name :: Rid -> CInt -> IO CString

foreign import ccall safe "Rxml_node_get_attribute_value" rxml_node_get_attribute_value :: Rid -> CInt -> IO CString

-- | Returns: The value of an attribute (names are compared without case), or NULL when the node does not have it.
foreign import ccall safe "Rxml_node_get_attribute" rxml_node_get_attribute :: Rid -> CString -> IO CString

-- | Sets an attribute, added after the others when it is new. A NULL value removes it.
foreign import ccall safe "Rxml_node_set_attribute" rxml_node_set_attribute :: Rid -> CString -> CString -> IO ()

-- | Returns: The line of the node, starting at 1, in the text the document
-- was read from or last written to; 0 for a node added since.
foreign import ccall safe "Rxml_node_get_line" rxml_node_get_line :: Rid -> IO CInt

-- | Returns: The widget (the window, for a <Window>) the node became the
-- last time the document was built, or R_INVALID_ID: never built,
-- destroyed since, or not a widget (an <Item>, a comment). A tag declared
-- with <Widget> gives the widget it stands for.
foreign import ccall safe "Rxml_node_get_widget" rxml_node_get_widget :: Rid -> IO Rid

-- | Returns: The node a widget was built from, or R_INVALID_ID: not built
-- from a document, or the document is gone. The widgets inside a tag
-- declared with <Widget> all come from the node where the tag is used.
foreign import ccall safe "Rwidget_get_xml_node" rwidget_get_xml_node :: Rid -> IO Rid

-- | The tags of the library, <Window> included. Those declared with <Widget> are listed by Rxml_get_registered_widget_name.
foreign import ccall safe "Rxml_get_tag_count" rxml_get_tag_count :: IO CInt

foreign import ccall safe "Rxml_get_tag_name" rxml_get_tag_name :: CInt -> IO CString

-- | Returns: One line about a tag, "" when there is nothing to say.
foreign import ccall safe "Rxml_get_tag_description" rxml_get_tag_description :: CString -> IO CString

-- | Returns: 0: no child widget; 1: a single one; 2: any number. Declared and unknown tags give 2.
foreign import ccall safe "Rxml_get_tag_children" rxml_get_tag_children :: CString -> IO CInt

-- | The attributes of a tag: its own first, then those every widget
-- has, then those of its place in its parent. For a tag declared with
-- <Widget>, its own are its parameters.
foreign import ccall safe "Rxml_get_attribute_count" rxml_get_attribute_count :: CString -> IO CInt

foreign import ccall safe "Rxml_get_attribute_info" rxml_get_attribute_info :: CString -> CInt -> Ptr RXmlAttributeInfo -> IO CInt

-- | Loads a script given as text (not an XML document): its
-- functions become actions, its globals are initialized.
-- name Names it in the diagnostics (a file name); may be NULL.
-- Returns: R_FALSE when it has an error (nothing of it is installed).
foreign import ccall safe "Rscript_load" rscript_load :: CString -> CSize -> CString -> IO CInt

-- | The same from a file (.rvs).
foreign import ccall safe "Rscript_load_file" rscript_load_file :: CString -> IO CInt

-- | Checks a script, or the scripts of an XML document and the
-- functions its widgets name, without running anything nor building a
-- widget. The diagnostics are reported as usual.
-- source A script, or an XML document (text that starts with '<').
-- Returns: The number of errors.
foreign import ccall safe "Rscript_check" rscript_check :: CString -> CSize -> CString -> IO CInt

-- | Returns: The number of errors in the file (a .rvs or an .xml), -1 when it cannot be read.
foreign import ccall safe "Rscript_check_file" rscript_check_file :: CString -> IO CInt

-- | Formats a script: one statement per line, blocks indented,
-- spaces around operators; comments are kept.
-- indent One level of indentation; NULL for four spaces.
-- Returns: The text, valid until the next call; NULL when the script has a
-- syntax error (it is not changed).
foreign import ccall safe "Rscript_format" rscript_format :: CString -> CSize -> CString -> IO CString

-- | Removes every script function (their actions are unbound) and every global. Not while a script runs.
foreign import ccall safe "Rscript_reset" rscript_reset :: IO ()

-- | Returns: R_TRUE when a script function has that name.
foreign import ccall safe "Rscript_has_function" rscript_has_function :: CString -> IO CInt

-- | R_FALSE: the <Script> elements of the documents are read but not
-- compiled nor run (a design tool that shows interfaces without running
-- them). On by default.
foreign import ccall safe "Rscript_set_enabled" rscript_set_enabled :: CInt -> IO ()

foreign import ccall safe "Rscript_is_enabled" rscript_is_enabled :: IO CInt

-- | The limits of the scripts. 0 keeps a value.
-- max_instructions Instructions one invocation (an event) may run (10 000 000).
-- max_depth Calls nested (200).
-- max_memory Bytes of strings and arrays alive (64 MB).
foreign import ccall safe "Rscript_set_limits" rscript_set_limits :: Word32 -> CInt -> CSize -> IO ()

foreign import ccall safe "Rscript_set_log_callback" rscript_set_log_callback :: RScriptLogCallback -> Ptr () -> IO ()

foreign import ccall safe "Rscript_set_diagnostic_callback" rscript_set_diagnostic_callback :: RScriptDiagnosticCallback -> Ptr () -> IO ()

-- | Loads a CSV table of translations from a file. Returns the number of keys read, -1 on an error.
foreign import ccall safe "Rlocale_load_csv" rlocale_load_csv :: CString -> IO CInt

-- | Same, from text in memory (UTF-8).
foreign import ccall safe "Rlocale_load_csv_from_memory" rlocale_load_csv_from_memory :: CString -> CSize -> IO CInt

-- | Forgets every table.
foreign import ccall safe "Rlocale_clear" rlocale_clear :: IO ()

-- | Adds or replaces one text of one language.
foreign import ccall safe "Rlocale_set_text" rlocale_set_text :: CString -> CString -> CString -> IO ()

-- | Number of languages in the tables, and their codes, in the order of the columns.
foreign import ccall safe "Rlocale_get_language_count" rlocale_get_language_count :: IO CInt

foreign import ccall safe "Rlocale_get_language_at" rlocale_get_language_at :: CInt -> IO CString

-- | Chooses the language: an exact code ("pt-BR"), or its first part
-- ("pt") when the tables have no such column. Every widget that shows a key
-- is updated, and the layout of the windows follows its direction (an
-- Arabic, Hebrew, Persian or Urdu language is laid out from right to left,
-- see Rset_layout_direction). Returns R_FALSE when no column matches (the
-- language is set all the same: the texts fall back).
foreign import ccall safe "Rlocale_set_language" rlocale_set_language :: CString -> IO CInt

foreign import ccall safe "Rlocale_get_language" rlocale_get_language :: IO CString

-- | The language of the user, from the system ("fr-FR", "en-US"...).
foreign import ccall safe "Rlocale_get_system_language" rlocale_get_system_language :: IO CString

-- | The language whose texts are shown when the current one has none (default: the first column).
foreign import ccall safe "Rlocale_set_fallback_language" rlocale_set_fallback_language :: CString -> IO ()

-- | R_TRUE when the language is written from right to left.
foreign import ccall safe "Rlocale_is_rtl" rlocale_is_rtl :: IO CInt

-- | Called after the language or the tables changed (the widgets are already updated).
foreign import ccall safe "Rlocale_set_changed_callback" rlocale_set_changed_callback :: RLocaleChangedCallback -> Ptr () -> IO ()

-- | The text of a key in the current language (see the fallbacks above). Never NULL.
foreign import ccall safe "Rtr" rtr :: CString -> IO CString

-- | R_TRUE when the key has a text in the current language or the fallback one.
foreign import ccall safe "Rtr_exists" rtr_exists :: CString -> IO CInt

-- | The text of a key with its {0} {1} ... replaced by the arguments
-- (translators may put them in any order). "{{" is a brace.
foreign import ccall safe "Rtr_format" rtr_format :: CString -> Ptr CString -> CInt -> IO CString

-- | The plural form of a key for a count: the key followed by the CLDR
-- category of the count in the current language (".zero", ".one", ".two",
-- ".few", ".many", ".other"), else ".other", else the key itself. {n} is
-- replaced by the count, written in the conventions of the language.
foreign import ccall safe "Rtr_plural" rtr_plural :: CString -> CInt -> IO CString

-- | Makes a widget show a key: an attribute ("Text", "Tooltip",
-- "Title", "Placeholder"... any attribute that takes a text) is set to the
-- translation now and every time the language changes. NULL or "" stops it.
-- Same as Rwidget_set_attribute(widget, attribute, "@key").
foreign import ccall safe "Rwidget_set_text_key" rwidget_set_text_key :: Rid -> CString -> CString -> IO ()

-- | A number written in the conventions of the language: decimal separator and digit grouping ("1 234,5" in French).
foreign import ccall safe "Rlocale_format_number" rlocale_format_number :: CDouble -> CInt -> IO CString

-- | Forces the clock of every time shown (a setting of the
-- application): R_CLOCK_12_HOUR, R_CLOCK_24_HOUR, or R_CLOCK_AUTO (default)
-- to follow the locale. A TimePicker can still choose its own (Clock="24").
foreign import ccall safe "Rlocale_set_clock" rlocale_set_clock :: RClock -> IO ()

foreign import ccall safe "Rlocale_get_clock" rlocale_get_clock :: IO RClock

-- | R_TRUE when times are shown on 12 hours with AM and PM. With
-- Rlocale_set_clock, what it forces; else, when the application chose a
-- language (Rlocale_set_language), the usage of that language (from CLDR:
-- en-US, en-CA, en-AU, en-IN, hi, ar, ko, zh-TW, fil... use 12 hours, most
-- others 24); else the setting of the user on the system (Windows, macOS,
-- the LC_TIME of Linux), or the usage of the language of the system.
foreign import ccall safe "Rlocale_uses_12_hour_clock" rlocale_uses_12_hour_clock :: IO CInt

-- | "AM" (pm = R_FALSE) or "PM" in the language: the keys Raven.AM / Raven.PM when the tables have them. Never NULL.
foreign import ccall safe "Rlocale_get_day_period" rlocale_get_day_period :: CInt -> IO CString

-- | A time of the day (hour 0 to 23) as the locale writes it: "3:05 PM", "15:05", "오후 3:05".
foreign import ccall safe "Rlocale_format_time" rlocale_format_time :: CInt -> CInt -> CInt -> CInt -> IO CString

-- | The zone of the system ("Europe/Paris"): the TZ variable, the
-- link /etc/localtime, else what the system says; "UTC" when it says
-- nothing. Valid until the next call.
foreign import ccall safe "Rtimezone_get_system" rtimezone_get_system :: IO CString

-- | The folder of the tz database (the files "Europe/Paris"...), or
-- the packed tzdata file of Android, to read instead of the system's: for
-- a database shipped with the application, or tests. It is then the only
-- one read. NULL: the system's (or the TZDIR variable). Forgets the zones
-- read so far.
foreign import ccall safe "Rtimezone_set_directory" rtimezone_set_directory :: CString -> IO ()

-- | R_TRUE when the zone is known. Every function takes a name of
-- the tz database, "UTC", a POSIX TZ rule ("EST5EDT,M3.2.0,M11.1.0"), or
-- NULL / "" for the zone of the system.
foreign import ccall safe "Rtimezone_is_valid" rtimezone_is_valid :: CString -> IO CInt

-- | The date and time an instant shows in a zone (month 1 to 12). R_FALSE for an unknown zone.
foreign import ccall safe "Rtimezone_to_local" rtimezone_to_local :: CString -> CDouble -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> Ptr CInt -> IO CInt

-- | The instant a date and time of a zone is. When the clocks go
-- forward, the times they skip do not exist: such a time is moved forward
-- by the length of the gap (02:30 becomes 03:30). When they go back, the
-- times of the hour repeated happen twice: the first is taken (still in
-- summer time). Rtimezone_count_local tells these cases apart.
foreign import ccall safe "Rtimezone_from_local" rtimezone_from_local :: CString -> CInt -> CInt -> CInt -> CInt -> CInt -> CInt -> IO CDouble

-- | How many instants show this date and time in the zone: 1, 0 (skipped when the clocks went forward) or 2 (repeated when they went back).
foreign import ccall safe "Rtimezone_count_local" rtimezone_count_local :: CString -> CInt -> CInt -> CInt -> CInt -> CInt -> CInt -> IO CInt

-- | Seconds the zone is ahead of UTC at an instant (3600 in Paris in winter, -14400 in New York in summer).
foreign import ccall safe "Rtimezone_get_offset" rtimezone_get_offset :: CString -> CDouble -> IO CInt

-- | R_TRUE when the zone is on summer (daylight saving) time at the instant.
foreign import ccall safe "Rtimezone_is_daylight_saving" rtimezone_is_daylight_saving :: CString -> CDouble -> IO CInt

-- | The abbreviation of the zone at an instant ("CET", "EDT"; "+03" where the database has no name).
foreign import ccall safe "Rtimezone_get_abbreviation" rtimezone_get_abbreviation :: CString -> CDouble -> IO CString

-- | The zone at an instant, to show: "CET, UTC+1", "EDT, UTC-4", "IST, UTC+5:30", "UTC+3" when it has no name.
foreign import ccall safe "Rtimezone_get_label" rtimezone_get_label :: CString -> CDouble -> IO CString

-- | Size of every text, 1 = as designed (0.5 to 4). Controls grow with their text.
foreign import ccall safe "Raccessibility_set_text_scale" raccessibility_set_text_scale :: CFloat -> IO ()

foreign import ccall safe "Raccessibility_get_text_scale" raccessibility_get_text_scale :: IO CFloat

-- | Themes of high contrast: black and white, yellow focus, thick
-- borders (the dark one, or the light one when the theme in use is light).
-- R_FALSE goes back to the theme used before.
foreign import ccall safe "Raccessibility_set_high_contrast" raccessibility_set_high_contrast :: CInt -> IO ()

foreign import ccall safe "Raccessibility_get_high_contrast" raccessibility_get_high_contrast :: IO CInt

-- | R_TRUE: the focus ring is always shown (not only after the keyboard was used), and thicker.
foreign import ccall safe "Raccessibility_set_focus_always_visible" raccessibility_set_focus_always_visible :: CInt -> IO ()

foreign import ccall safe "Raccessibility_get_focus_always_visible" raccessibility_get_focus_always_visible :: IO CInt

-- | Reduced motion, for the whole application: R_TRUE and nothing
-- moves by itself. Changes are immediate (no spring, no slide, no bounce,
-- no transition), and the effects (raven_shader.h) stand still; they still
-- follow the pointer. Same as Rset_animations_enabled(R_FALSE).
foreign import ccall safe "Raccessibility_set_reduce_motion" raccessibility_set_reduce_motion :: CInt -> IO ()

foreign import ccall safe "Raccessibility_get_reduce_motion" raccessibility_get_reduce_motion :: IO CInt

-- | A filter on the colors of the interface (pictures and viewports keep theirs).
foreign import ccall safe "Raccessibility_set_color_filter" raccessibility_set_color_filter :: RColorFilter -> IO ()

foreign import ccall safe "Raccessibility_get_color_filter" raccessibility_get_color_filter :: IO RColorFilter

foreign import ccall safe "Raccessibility_get_system_settings" raccessibility_get_system_settings :: Ptr RAccessibilitySettings -> IO ()

-- | Applies the settings of the system (text size, contrast, motion).
foreign import ccall safe "Raccessibility_follow_system" raccessibility_follow_system :: IO ()

-- | What the screen reader says of the widget; NULL: what it shows (or the label before it).
foreign import ccall safe "Rwidget_set_accessible_name" rwidget_set_accessible_name :: Rid -> CString -> IO ()

-- | The name the screen reader uses (given, or found). Valid until the next call.
foreign import ccall safe "Rwidget_get_accessible_name" rwidget_get_accessible_name :: Rid -> IO CString

-- | A longer explanation, read after the name.
foreign import ccall safe "Rwidget_set_accessible_description" rwidget_set_accessible_description :: Rid -> CString -> IO ()

foreign import ccall safe "Rwidget_set_accessible_role" rwidget_set_accessible_role :: Rid -> RAccessibleRole -> IO ()

-- | The role the screen reader sees (given, or the one of the type).
foreign import ccall safe "Rwidget_get_accessible_role" rwidget_get_accessible_role :: Rid -> IO RAccessibleRole

-- | R_TRUE: hidden from screen readers, with what it contains (decoration).
foreign import ccall safe "Rwidget_set_accessible_hidden" rwidget_set_accessible_hidden :: Rid -> CInt -> IO ()

-- | The widget is named by another one (a label): its text is the name.
foreign import ccall safe "Rwidget_set_accessible_labelled_by" rwidget_set_accessible_labelled_by :: Rid -> Rid -> IO ()

-- | Explicit screen-reader press action, including for custom widgets.
-- NULL removes the override. Does not change pointer or keyboard handling.
-- Disabled widgets (including disabled ancestors) cannot be pressed.
foreign import ccall safe "Rwidget_set_accessible_action" rwidget_set_accessible_action :: Rid -> RAccessiblePressCallback -> Ptr () -> IO ()

-- | Override the checked state: 1 checked, 0 unchecked, -1 restores the
-- widget's default (not checkable for a custom widget). The application owns
-- this state; a press callback updates it when appropriate.
foreign import ccall safe "Rwidget_set_accessible_checked" rwidget_set_accessible_checked :: Rid -> CInt -> IO ()

-- | Has a message read (a save that ended, an error). `assertive`: interrupts what is being read.
foreign import ccall safe "Raccessibility_announce" raccessibility_announce :: CString -> CInt -> IO ()

-- | R_TRUE when a screen reader is reading the windows of the application.
foreign import ccall safe "Raccessibility_is_screen_reader_active" raccessibility_is_screen_reader_active :: IO CInt

-- | Makes the next Rinit use the host platform. The structure is copied; NULL restores the default.
foreign import ccall safe "Rhost_platform_register" rhost_platform_register :: Ptr RHostPlatformDesc -> IO ()

-- | Returns: R_TRUE while the running library uses the host platform.
foreign import ccall safe "Rhost_platform_is_active" rhost_platform_is_active :: IO CInt

-- | Size of a host window in pixels, and pixels per logical unit.
foreign import ccall safe "Rhost_window_set_size" rhost_window_set_size :: Rid -> CInt -> CInt -> CFloat -> IO ()

-- | What covers a host window on a phone or a tablet, in pixels: the
-- safe area (status bar, notch, home indicator; NULL: none) and the height
-- of the on-screen keyboard over its bottom (0: hidden). The content is laid
-- out inside them (Rwindow_get_safe_area, Rwindow_get_keyboard_area).
foreign import ccall safe "Rhost_window_set_insets" rhost_window_set_insets :: Rid -> Ptr RInsets -> CInt -> IO ()

-- | The application's system is in dark (R_TRUE) or light (R_FALSE)
-- mode, -1 when it does not tell (the default): Rtheme_get_system_dark,
-- and Rtheme_follow_system follows it.
foreign import ccall safe "Rhost_set_system_dark" rhost_set_system_dark :: CInt -> IO ()

foreign import ccall safe "Rhost_inject_mouse_move" rhost_inject_mouse_move :: Rid -> CInt -> CInt -> Word32 -> IO ()

foreign import ccall safe "Rhost_inject_mouse_button" rhost_inject_mouse_button :: Rid -> CInt -> CInt -> RMouseButton -> CInt -> Word32 -> IO ()

foreign import ccall safe "Rhost_inject_mouse_wheel" rhost_inject_mouse_wheel :: Rid -> CFloat -> CFloat -> Word32 -> IO ()

-- | The pointer left the window: hover states end.
foreign import ccall safe "Rhost_inject_mouse_leave" rhost_inject_mouse_leave :: Rid -> IO ()

-- | repeat R_TRUE for a key held down (auto-repeat).
foreign import ccall safe "Rhost_inject_key" rhost_inject_key :: Rid -> RKey -> CInt -> Word32 -> CInt -> IO ()

-- | One typed Unicode code point.
foreign import ccall safe "Rhost_inject_text" rhost_inject_text :: Rid -> Word32 -> IO ()

-- | The input method of the application's system composes `text`
-- (preedit), with its selection in bytes (see Rwindow_inject_composition).
-- NULL or "" cancels it; the committed text then comes through
-- Rhost_inject_text. Rwindow_get_text_input_rect tells where to put the
-- candidate window.
foreign import ccall safe "Rhost_inject_composition" rhost_inject_composition :: Rid -> CString -> CInt -> CInt -> IO ()

-- | The window gained or lost the keyboard. Losing it closes popups and drops captures.
foreign import ccall safe "Rhost_inject_focus" rhost_inject_focus :: Rid -> CInt -> IO ()

-- | The user asked to close the window (its close callback decides).
foreign import ccall safe "Rhost_inject_close" rhost_inject_close :: Rid -> IO ()

-- | The user answered a permission_request (or the status changed
-- by itself). The waiting Rpermission_request callbacks get it at the
-- next frame. Any thread.
foreign import ccall safe "Rhost_permission_answer" rhost_permission_answer :: RPermission -> RPermissionStatus -> IO ()

-- | The end of a service_request: the files it gave (copied; paths
-- Raven can read; size 0 is read from the file), at the next frame. Once
-- per request. Any thread.
foreign import ccall safe "Rhost_service_complete" rhost_service_complete :: Word32 -> RDeviceResult -> Ptr RPickedFile -> CInt -> IO ()

-- | The answer to a request made before the application was started
-- again (an embedder whose process the system ended while its screen was
-- in front), for the Rdevice_set_restored_callback of the application:
-- `service` is the kind of request it was (not R_HOST_SERVICE_SHARE); the
-- files are copied. Kept until the application sets the callback, then
-- given to it at a later frame. Any thread.
foreign import ccall safe "Rhost_service_restored" rhost_service_restored :: RHostService -> RDeviceResult -> Ptr RPickedFile -> CInt -> IO ()

-- | R_TRUE makes what is drawn depend only on what the test does:
-- every frame advances the animations by 1/60 s (Rset_animation_time_step),
-- and the carets of the text fields stay lit instead of blinking. R_FALSE
-- gives the clock back (time step 0).
foreign import ccall safe "Rtest_set_deterministic" rtest_set_deterministic :: CInt -> IO ()

foreign import ccall safe "Rtest_is_deterministic" rtest_is_deterministic :: IO CInt

-- | Media players (raven_controls.h, VIDEO AND SOUND) made from now
-- on play a fake clip instead of their file: `duration` seconds of
-- `width` x `height` pictures, `fps` per second, computed from the time
-- (the red channel of the top-left pixel is the number of the picture,
-- modulo 256), with a sound track. It plays on the clock of the
-- animations, so with Rtest_set_deterministic each frame is 1/60 s of
-- it. It opens at the first frame after the load; a source whose name
-- contains "invalid" fails then, one that ends in .wav, .mp3, .m4a, .aac,
-- .ogg or .flac has no picture. Rmedia_is_supported is then R_TRUE.
-- A duration of 0 or less gives the media of the system back.
foreign import ccall safe "Rtest_set_fake_media" rtest_set_fake_media :: CDouble -> CInt -> CInt -> CDouble -> IO ()

-- | Returns: What the goldens of this run are made with, "OS-backend":
-- "macos-metal", "linux-vulkan", "windows-vulkan", "web-webgl"... and
-- "null" with the null backend.
foreign import ccall safe "Rtest_get_platform_tag" rtest_get_platform_tag :: IO CString

-- | Finds a widget by name (Rwidget_set_name, Name="" in XML). The
-- path may have several names separated by '/': "settings/ok" is the
-- widget named "ok" inside the one named "settings". In a window, the
-- open popups (menus, dialogs) are searched first, top first, then the
-- content.
-- scope A window or a widget.
-- Returns: R_INVALID_ID when nothing has that name (no error is reported).
foreign import ccall safe "Rtest_find" rtest_find :: Rid -> CString -> IO Rid

-- | Moves the mouse to the middle of the widget, presses and releases the left button.
foreign import ccall safe "Rtest_click" rtest_click :: Rid -> IO CInt

-- | Two clicks in a row on the middle of the widget, seen as a double click.
foreign import ccall safe "Rtest_double_click" rtest_double_click :: Rid -> IO CInt

-- | A click of the right button on the middle of the widget (a context menu).
foreign import ccall safe "Rtest_right_click" rtest_right_click :: Rid -> IO CInt

-- | Clicks at a position of a widget or a window.
-- clicks 1 for a click, 2 for a double click, 3 for a triple click.
-- modifiers RModifier held during the clicks (R_MOD_SHIFT...).
foreign import ccall safe "Rtest_click_at" rtest_click_at :: Rid -> CFloat -> CFloat -> RMouseButton -> CInt -> Word32 -> IO CInt

-- | Moves the mouse over the middle of the widget, without clicking.
foreign import ccall safe "Rtest_hover" rtest_hover :: Rid -> IO CInt

-- | Moves the mouse to a position of a widget or a window.
foreign import ccall safe "Rtest_hover_at" rtest_hover_at :: Rid -> CFloat -> CFloat -> IO CInt

-- | Presses the left button on the middle of the widget, moves by
-- (dx, dy) in several steps, and releases: a slider, a splitter, a
-- window dragged by a widget.
foreign import ccall safe "Rtest_drag" rtest_drag :: Rid -> CFloat -> CFloat -> IO CInt

-- | Drags from the middle of one widget to the middle of another (drag and drop).
foreign import ccall safe "Rtest_drag_to" rtest_drag_to :: Rid -> Rid -> IO CInt

-- | Turns the mouse wheel over the middle of the widget: `wheel_y`
-- notches (positive: toward the top, as a wheel turned away from the
-- user), `wheel_x` notches sideways.
foreign import ccall safe "Rtest_scroll" rtest_scroll :: Rid -> CFloat -> CFloat -> IO CInt

-- | Presses and releases a key, with RModifier held. A widget
-- target gets the keyboard focus first; a window sends the key to what
-- has the focus.
foreign import ccall safe "Rtest_key" rtest_key :: Rid -> RKey -> Word32 -> IO CInt

-- | Types UTF-8 text as a keyboard would. A widget target gets the
-- keyboard focus first. '\n', '\t' and '\b' are sent as the keys Enter,
-- Tab and Backspace.
foreign import ccall safe "Rtest_type_text" rtest_type_text :: Rid -> CString -> IO CInt

-- | A finger touches the middle of the widget and leaves at once.
foreign import ccall safe "Rtest_tap" rtest_tap :: Rid -> IO CInt

-- | A finger put on the middle of the widget moves by (dx, dy) in
-- `seconds`, and leaves: a fast swipe flicks a list, which then coasts
-- (Rtest_settle lets it stop).
foreign import ccall safe "Rtest_swipe" rtest_swipe :: Rid -> CFloat -> CFloat -> CDouble -> IO CInt

-- | Produces `frames` frames (Rdraw_frame). Returns: R_FALSE once the application quits.
foreign import ccall safe "Rtest_pump" rtest_pump :: CInt -> IO CInt

-- | Returns: R_TRUE when nothing waits for a frame: no posted task, no layout
-- to do, nothing to paint, no animation, no layout spring, no inertia.
-- Windows that redraw all the time (Rwindow_set_continuous_redraw, a
-- realtime viewport) and the timers are not counted.
foreign import ccall safe "Rtest_is_idle" rtest_is_idle :: IO CInt

-- | Produces frames until Rtest_is_idle, each advancing the
-- animations by the time step (1/60 s unless Rset_animation_time_step
-- gives another), for at most `max_seconds` of that time.
-- Returns: R_FALSE when it was still moving at the end.
foreign import ccall safe "Rtest_settle" rtest_settle :: CDouble -> IO CInt

-- | Returns: What the user reads in the widget: the text of a field, else
-- its label (as screen readers say it: the text of a Label, a Button, a
-- Checkbox...). "" when it has none. Valid until the next call.
foreign import ccall safe "Rtest_get_text" rtest_get_text :: Rid -> IO CString

-- | Returns: R_TRUE when the widget can be seen: in a window, Visible with
-- all that holds it, on the page a Switcher or a TabView shows, and laid
-- out with a size.
foreign import ccall safe "Rtest_is_shown" rtest_is_shown :: Rid -> IO CInt

-- | Returns: R_TRUE for a checked Checkbox, Switch, RadioButton, toggle Button or menu item.
foreign import ccall safe "Rtest_is_checked" rtest_is_checked :: Rid -> IO CInt

-- | Captures a window, or the rectangle of one widget, and compares
-- it with the PNG file `golden_path` (see the top of this file).
-- target A window or a widget.
-- options NULL for the defaults.
-- result Receives the details; may be NULL.
-- Returns: R_TRUE when the capture matches (or the golden was written
-- because RAVEN_UPDATE_GOLDENS=1).
foreign import ccall safe "Rtest_expect_golden" rtest_expect_golden :: Rid -> CString -> Ptr RGoldenOptions -> Ptr RGoldenResult -> IO CInt

-- | Compares two RGBA8 images of the same size as Rtest_expect_golden
-- does, without files.
-- diff_rgba When not NULL, receives width * height * 4 bytes: the
-- expected image faded, with the different pixels in red.
-- Returns: The number of pixels farther apart than `channel_tolerance`;
-- -1 when an image is missing.
foreign import ccall safe "Rtest_compare_pixels" rtest_compare_pixels :: Ptr Word8 -> Ptr Word8 -> CInt -> CInt -> CInt -> Ptr CInt -> Ptr Word8 -> IO CInt

-- | The widgets as JSON, what a test, a script or an agent reads of
-- the interface. Each widget gives its "type" (its XML tag), "name" and
-- "path" (for Rtest_find) when it has a name, its accessibility "role",
-- its "text" (Rtest_get_text), "label" and "value" when they differ,
-- "bounds" [x, y, width, height] in logical units of its window,
-- "shown", "enabled", and when they apply "focused", "checked",
-- "selected", "expanded", "number"/"minimum"/"maximum", the rows of a
-- list ("items") and its "children", in the order of the layout.
-- target A window or a widget; R_INVALID_ID for every window of
-- the application: {"raven": version, "backend": tag, "windows": [...]},
-- each with its "title", "size", "scale", "content", "popups".
-- Returns: The JSON text, valid until the next call. "" on error.
foreign import ccall safe "Rtest_dump_tree" rtest_dump_tree :: Rid -> IO CString

-- | Rtest_dump_tree written to a file ("-": the standard output).
foreign import ccall safe "Rtest_save_tree" rtest_save_tree :: Rid -> CString -> IO CInt

-- | Captures a window, or the rectangle of a widget, into a PNG
-- file. The null backend draws nothing: its picture is the clear color.
foreign import ccall safe "Rtest_save_png" rtest_save_png :: Rid -> CString -> IO CInt

-- | Runs a script of steps, one per line, as RAVEN_SCRIPT does (see
-- "Driving any application headlessly" in README.md):
--
--     click form/user
--     type "ada"
--     key Enter
--     expect status text "Welcome, ada"
--     snap after-login
--
-- The frames are produced by the function (Rdraw_frame) until the script
-- ends. A widget is named by its name or path, by "text:Sign in" (the
-- first one shown that reads it), or a point of the window by "@x,y".
-- script The text of the script.
-- source_name The name its messages give it ("login.script"); may be NULL.
-- Returns: R_TRUE when every step was done and every check was true;
-- R_FALSE otherwise, with the reason in Rtest_get_script_error.
foreign import ccall safe "Rtest_run_script" rtest_run_script :: CString -> CString -> IO CInt

-- | Returns: Why the last Rtest_run_script failed ("login.script:4: expect: ..."), "" when it passed.
foreign import ccall safe "Rtest_get_script_error" rtest_get_script_error :: IO CString
