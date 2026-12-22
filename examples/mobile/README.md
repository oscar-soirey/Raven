# Raven on iOS and Android (experimental)

One UI written in C, `shared/showcase.c` with its layout in
`shared/assets/showcase.xml`, run by two small apps:

| Folder | What it is |
|---|---|
| `shared/` | The showcase: a bottom tab bar with List (1,000 rows and a detail page), Controls (counter, switch, slider, progress, dialog, toast), Glass (blur over a picture), Form (text fields with keyboard types) and Device (permissions, camera, pickers, haptics, links, sharing, clipboard, an image from the network) |
| `shared/assets/` | The files the app reads at run time: the layout and the picture |
| `ios/` | The iOS app: `src/main.m` (UIKit scene, `CADisplayLink` that drives `Rdraw_frame`), `Info.plist`, `build.sh` |
| `android/` | The Android app: `main.c` (`android_main`, NativeActivity), `AndroidManifest.xml`, `build.sh`, `smoke.sh` |
| `ios-swift/` | Another iOS app, in Swift: a label and a button, with the Swift binding over Raven.xcframework (see [Swift](#swift)) |
| `desktop/` | The same UI in a desktop window (`raven_mobile`, built with the other examples): to work on it without a phone; `raven_mobile --check` runs the Device tab without a window |

Both build scripts compile Raven itself with CMake, then the app by hand, so no
Xcode project and no Gradle are needed. The Android script builds Raven's AAR
and makes the APK from it; the iOS script can link Raven.xcframework instead of
its own build (see [Packaging](#packaging)).

## Files of the app

On Android and iOS a relative path that names no file held in memory
(`Rfile_register_memory`) and no file on disk is read from the app's package:
the APK's `assets/` folder (through the `AAssetManager`) or the resources of
the iOS bundle (`[NSBundle mainBundle].resourcePath`). It works for every file
Raven reads: `Rwidget_create_from_xml_file("showcase.xml")`, `Source="photo.png"`,
`Font="fonts/..."`, `Rtexture_create_from_file`, `Rfont_create_from_file`,
`Rfile_read`, themes and translation tables. Paths inside a document are relative
to its folder, as on a desktop. The package is read-only, is not watched for live
reload, and its folders are not listed, so the automatic loading of widget
declarations and translation tables found beside a document does not look into it
(register them by name instead).

Both build scripts put `shared/assets/` into the package (`aapt2 link -A` on
Android, a copy into `Hello.app` on iOS), with the font of the titles copied from
`tools/designer/fonts` into `fonts/`.

| iOS Simulator | | | Android (Xiaomi 15T) | Android emulator |
|---|---|---|---|---|
| ![The list on iOS](screenshots/ios-list.png) | ![Glass on iOS](screenshots/ios-glass.png) | ![Keyboard suggestions on iOS](screenshots/ios-keyboard-suggestions.png) | ![Gboard suggestions on Android](screenshots/android-keyboard-suggestions.png) | ![Glass on Android](screenshots/android-glass.png) |

## The Device tab and what the apps declare

The Device tab calls the services of `raven_device.h`: the status of the camera,
notification and location permissions and a button to ask for each (the
location itself is not read: Raven has no API for it), a notification,
the Settings of the app, taking a photo and picking one from the library (shown
with its size), picking a file (its name and size, the picture when it is one)
and saving a small text file, the seven haptics, opening Raven's page, the
share sheet (with the last photo), copy and paste, and an image downloaded
from `https://raw.githubusercontent.com/...` (Raven's logo). Every answer comes
later, in a callback, and shows in the line under the title. Where the platform
does not have a service yet, its button answers "not supported here (yet)".

On a desktop (`raven_mobile`) the file buttons use the file dialogs, the image
is downloaded with `curl` (WinHTTP on Windows), Open and Copy / Paste work, and
the camera, the share sheet and the haptics are not supported.

What the apps declare for it, so that the platforms can implement the services
without touching them:

| | Android (`AndroidManifest.xml`) | iOS (`Info.plist`) |
|---|---|---|
| Images from `https://` | `INTERNET` (granted at install, no question) | nothing (`http://` would need `NSAppTransportSecurity`) |
| Camera | `CAMERA` (asked at run time; once declared, the camera app may only be used when granted), `uses-feature android.hardware.camera.any` not required, `<queries>` for `IMAGE_CAPTURE` | `NSCameraUsageDescription` |
| Photo library | nothing (the photo picker) | nothing (`PHPickerViewController`); `NSPhotoLibraryUsageDescription` for `R_PERMISSION_PHOTOS`, `NSPhotoLibraryAddUsageDescription` for "Save Image" in the share sheet |
| Notifications | `POST_NOTIFICATIONS` (asked at run time, Android 13+) | nothing |
| Location | `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` (asked at run time; the user may allow the approximate location only: limited) | `NSLocationWhenInUseUsageDescription` |
| Haptics | `VIBRATE` (granted at install) | nothing |
| Files, open URL, share, clipboard | nothing | nothing |
| Raven's Java | `raven.android.RavenRequestActivity` (asks for permissions, receives the answers of the pickers and the camera) and `raven.android.RavenFileProvider` (authority `<package>.raven.files`: files for other apps) | |

The full list of what each service needs, and how the platforms implement
them, is in `docs/device-services.md`.

This is an early stage port: see the platform sources
(`src/platform/uikit/uikit_platform.m`, `src/platform/android/`) and grep for
`SHORTCUT` for the places that are known to be simplified.

## Text selected with a finger

The Form tab has fields and a Message (a `TextEditor`) to try it on. A long
press selects the word under the finger (keep the finger down and move it to
select more), a double tap selects a word, the handles at both ends move the
selection, and the edit menu of the system offers Cut, Copy, Paste and Select
All. A tap places the caret: on iOS the caret itself can then be dragged, on
Android its drop (which goes after a few seconds) can; a tap on the caret (iOS)
or on its drop (Android) shows Paste and Select All.

How it is split:

- The core (`src/widget/text_touch.c`) decides what a finger does to text
  and draws the selection and its handles in the look of the system: a bar
  with a dot at each end on iOS, drops on Android. Neither system draws
  handles for a view that is not its own text view (UIKit only with
  `UITextInteraction`, whose gestures would take every touch of Raven's
  single view and which needs the text and its geometry from the system's
  side; Android only in `TextView`).
- The menu is the system's: `UIEditMenuInteraction` on iOS 16+
  (`UIMenuController` on iOS 15), a floating `ActionMode` on Android, through
  `edit_menu_show` of the platform. Its entries come back as the keys of the
  widget (Ctrl+X, C, V, A): Raven's clipboard, the undo of the widget, its
  changed callbacks.
- Nothing of it runs where the platform has no edit menu (the desktops): a
  finger there is still a mouse and a long press a right click.

## iOS (Simulator)

Needs Xcode with an iOS Simulator runtime, CMake and Ninja. Raven draws with
Metal (`-DRAVEN_BACKEND_VULKAN=OFF`): MoltenVK is not needed.

Boot a simulator, then `cd ios && ./build.sh run`. `UDID=<id>` picks another
one than the booted simulator.

The simulator treats the Mac's keyboard as a hardware keyboard by default and
then shows no on-screen keyboard: turn "Connect Hardware Keyboard" off in the
Simulator to see it.

Testing hooks in `src/main.m`, set at launch with `SIMCTL_CHILD_` in front:
`RAVEN_ROTATE=landscape,portrait` (with `RAVEN_ROTATE_EVERY=<seconds>`)
rotates the scene, `RAVEN_DISMISS=<seconds>` closes the keyboard from outside
Raven, `RAVEN_MEMORY_WARNING=<seconds>` posts UIKit's memory warning.
`RAVEN_DEVICE_TEST=photos,export,clipboard,location,haptic` (with
`RAVEN_DEVICE_TEST_AFTER=<seconds>`) runs services without a tap: asks for the
photo library, exports `photo.png` with `Rfile_export_async`, checks
`Rclipboard_has_text` (no "Allow Paste" question), asks for the location,
reads `Rhaptic_is_supported`, and logs the answers. The Simulator's questions
can be answered from the command line too:
`xcrun simctl privacy booted grant location dev.raven.ios.hello`. `RAVEN_DEVICE_LOG=1` makes the platform log
what it asks of the system (`Raven device: ...`): the haptics play nothing in
the Simulator, the log shows they were asked.

The Device tab in the Simulator: there is no camera (`Rcamera_is_available`
is false, "Take a photo" answers "not supported here"); the photo picker
shows the Simulator's sample photos (the HEIC one comes as a JPEG); files are
saved to and picked from "On My iPhone"; `xcrun simctl privacy <udid> reset all
dev.raven.ios.hello` forgets the answers about the camera and the photos, and
uninstalling the app those about notifications. The Settings button opens
the Settings app at its first page in the iOS 26 Simulator, not at the app's
page.

`XCFRAMEWORK=1 ./build.sh run` links the simulator slice of
`Raven.xcframework` (built first by `tools/mobile/build-xcframework.sh`) instead
of the script's own CMake build; `XCFRAMEWORK=<path>` uses a given one.

### A real iPhone or iPad

`./build.sh device` builds `Hello.app` for `ios-arm64` (the `iphoneos` SDK, CMake
build in `build-ios-device`). It compiles
and links; it has not run on a device yet, because that needs an Apple
developer account:

1. A signing identity (`security find-identity -v -p codesigning`, made by
   Xcode from the account) and a provisioning profile (`.mobileprovision`) that
   allows the bundle id and the device. With a free account, let Xcode make
   one for a bundle id of your own and pass it as `BUNDLE_ID`.
2. `SIGN_IDENTITY="Apple Development: ..." PROFILE=<profile> BUNDLE_ID=<id>
   ./build.sh device` signs the app with the entitlements of the
   profile.
3. `DEVICE=<id of xcrun devicectl list devices> ... ./build.sh device run`
   installs and launches it (`xcrun devicectl`), with the device in developer
   mode.

Steps 2 and 3 are written but untested.

## Android

Needs the Android SDK with an NDK, build tools and a platform (API 29 or
later), a JDK (for `javac` and `d8`), CMake and Ninja. The script takes the
newest NDK, build tools and platform it finds in `$ANDROID_HOME` (default
`~/Library/Android/sdk`); `ANDROID_NDK`, `ANDROID_BUILD_TOOLS` and
`ANDROID_JAR` override them.

`cd android && ./build.sh install` builds `raven-hello.apk` (arm64-v8a,
signed with a debug key made on the first build) and starts it on the device
`adb` sees (`ANDROID_SERIAL` picks one). `ABI=x86_64 ./build.sh` builds it for
the emulator of an x86_64 computer instead. `./smoke.sh` (what CI runs on an
emulator) installs and launches the APK, then checks that the app keeps
running and that the screen is not blank, and prints the app's log when not.
Just after a cold boot the system may take the screen from the app (a
launcher "not responding" dialog, the activity stopped as it starts): the
script waits for the system to settle, and when the app is not in front after
the launch, prints why (the focused window, the system's events about the app)
and launches it once more. A crash, or a second launch that fails too, fails
the test.

The script builds Raven as `libraven.so` and its AAR with CMake
(`RAVEN_BUILD_SHARED=ON`, target `raven_aar`), then makes the APK from it: the
app's `libravenhello.so` (`main.c`, the showcase and `native_app_glue`) links
the AAR's `libraven.so`, both go into `lib/arm64-v8a/`, and `classes.dex` is
Raven's Java part as CMake dexed it.

Raven's Java part, the `InputConnection` of the on-screen keyboard and the
`AccessibilityNodeProvider` that TalkBack reads (`src/platform/android/java`),
is in the APK's `classes.dex`. Without it Raven falls back to key events (no
suggestions, ASCII only) and has no screen reader.

An emulator whose device has a hardware keyboard (`hw.keyboard=yes`) only
shows Gboard's small toolbar, not the full keyboard.

### Answers after a restart

Android may end the app while the camera or a picker is in front; the
showcase sets `Rdevice_set_restored_callback` at its start and shows such
an answer as a normal one, on the Device tab, with "after a restart" in the
line under the title. To see it, open the system's screen from the Device
tab, end the app's process while that screen is in front, then finish there:

    adb shell am kill dev.raven.hello     # only ends a process in the background
    adb shell pidof dev.raven.hello       # nothing: it is gone

- "Take a photo": in the camera app, take the photo, run the two commands
  before confirming it, then confirm (the check mark).
- "Pick a file", "Save a text file": run them while the document picker is
  open, then pick or save there.
- "Pick a photo": open the picker, run them, then pick a photo (and tap
  "Done" when it asks for one); on a tablet see below. The emulator's
  library may be empty: push a picture with
  `adb push picture.jpg /sdcard/Pictures/` and `adb shell am broadcast -a
  android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/picture.jpg`.

Android starts the app again and gives it the answer: the log shows
`stored for after the restart`, then `answer after a restart`
(`adb logcat -s Raven RavenHello`).

On a tablet the photo picker is a sheet over the app, which stays visible and
is not ended by `am kill`: press Home while the picker is open, run the two
commands, then come back to the app (`adb shell am start -n
dev.raven.hello/android.app.NativeActivity` brings its task back with the
picker on top) and pick there.

## Packaging

Raven for app developers, made from the same sources: an AAR for Android and
an xcframework for iOS. Both are experimental.

### Android: the Java part and the AAR

With the NDK toolchain, CMake also compiles Raven's Java part
(`src/platform/android/java`) with `javac` and `d8`: the target `raven_java`,
built by default, leaves `<build>/android/classes.jar` and
`<build>/android/classes.dex`. It takes the SDK from `ANDROID_HOME`,
`ANDROID_SDK_ROOT` or the SDK that holds the NDK, its newest build tools and
platform, and `javac` from `JAVA_HOME` or the `PATH`; `RAVEN_ANDROID_SDK`,
`RAVEN_ANDROID_BUILD_TOOLS` and `RAVEN_ANDROID_JAR` override them. When a tool
is missing, CMake warns and skips the Java part and the AAR (libraven still
builds); `-DRAVEN_ANDROID_JAVA=OFF` skips them without the warning.
`libraven.so` is linked for 16 KB pages (`-z max-page-size=16384`).

`cmake --build <build> --target raven_aar` (with `-DRAVEN_BUILD_SHARED=ON`)
packs `<build>/raven-<version>-<abi>.aar` for the ABI of that build, and

    tools/mobile/build-android-aar.sh [abi ...]    # default: arm64-v8a x86_64

builds one per ABI and merges them into `build-aar/raven-<version>.aar`:

```
raven-0.2.3.aar
├── AndroidManifest.xml          package raven.android, minSdk 29
├── classes.jar                  Raven's Java part
├── proguard.txt                 R8 keeps what libraven.so calls by name
├── R.txt                        empty (no resources)
├── jni/
│   ├── arm64-v8a/libraven.so
│   └── x86_64/libraven.so
└── prefab/                      the same libraries with the headers
    ├── prefab.json
    └── modules/raven/
        ├── module.json
        ├── include/             Raven.h, raven/
        └── libs/android.<abi>/  abi.json, libraven.so
```

A Gradle app (not tried here: no Gradle in this setup) adds the AAR and
builds its own native code, the `android_main` with `native_app_glue`,
against it with prefab:

```kotlin
// app/build.gradle.kts
android {
    defaultConfig { minSdk = 29 }
    buildFeatures { prefab = true }
    externalNativeBuild { cmake { path = file("src/main/cpp/CMakeLists.txt") } }
}
dependencies { implementation(files("libs/raven-0.2.3.aar")) }
```

```cmake
# src/main/cpp/CMakeLists.txt
find_package(raven REQUIRED CONFIG)
add_library(app SHARED main.c ${ANDROID_NDK}/sources/android/native_app_glue/android_native_app_glue.c)
target_include_directories(app PRIVATE ${ANDROID_NDK}/sources/android/native_app_glue)
target_link_libraries(app raven::raven android log)
target_link_options(app PRIVATE -uANativeActivity_onCreate)
```

The manifest declares `android.app.NativeActivity` with
`<meta-data android:name="android.app.lib_name" android:value="app" />`, as
`android/AndroidManifest.xml` does. Gradle packs `libraven.so` from the AAR's
`jni/` next to `libapp.so`, the dynamic linker finds it there when
NativeActivity loads `libapp.so`, and `classes.jar` goes into the app's dex
with the consumer rules applied. Without Gradle, do what `android/build.sh`
does: link with `-lraven` against the AAR's `libraven.so`, put both libraries
in the APK's `lib/<abi>/` and dex `classes.jar` (or take CMake's
`classes.dex`).

GameActivity is not supported yet: Raven is written against the NDK's
`android_native_app_glue` (`struct android_app`, `onInputEvent`), and
GameActivity brings its own glue with another `android_app`.

### iOS: Raven.xcframework

    tools/mobile/build-xcframework.sh [output folder]    # default: build-xcframework

builds `libraven.a` for devices and for the Simulator with CMake and joins them
with `xcodebuild -create-xcframework` (`CONFIG`, `MIN_IOS`, default 15.0, and
`SIM_ARCHS`, default `arm64;x86_64`, change the build):

```
Raven.xcframework
├── Info.plist
├── ios-arm64/
│   ├── libraven.a
│   └── Headers/                 Raven.h, raven/, module.modulemap (module Raven)
└── ios-arm64_x86_64-simulator/
    ├── libraven.a               arm64 + x86_64
    └── Headers/
```

In Xcode, add `Raven.xcframework` to the target (Frameworks, Libraries, and
Embedded Content: "Do Not Embed", it is a static library), and link the
system frameworks Raven uses: Foundation, CoreFoundation, UIKit, QuartzCore,
Metal, CoreText, CoreGraphics, and for the services of the device
(`raven_device.h`) AVFoundation, Photos, PhotosUI, UniformTypeIdentifiers,
UserNotifications, ImageIO, CoreLocation (the module map links them, and `libobjc`, by
itself for `import Raven` and `@import Raven;`). C and Objective-C include `<Raven.h>` (or `@import Raven;`),
Swift does `import Raven`. Raven draws with Metal, so nothing else is
embedded (no MoltenVK). The app's resources (layouts, pictures, fonts) go into
its bundle, as `ios/build.sh` does.

Raven's minimum is iOS 15 (the UIKit platform checks for the iOS 17 API it
uses, `registerForTraitChanges`, and falls back to `traitCollectionDidChange:`;
it builds without availability warnings at `MIN_IOS=15.0`, but has only run
on iOS 26 Simulators here). The showcase itself (`ios/build.sh`, its
`Info.plist`) asks for iOS 17. A Swift package (`binaryTarget`) is not made yet.

## Swift

`ios-swift/` is an iOS app written in Swift: `src/App.swift` is the app
delegate and the scene delegate of `ios/src/main.m` (Raven started when the
scene connects, a `CADisplayLink` that calls `Rwait_frame(-1)`), and a window
in XML with a label and a button whose closure (`actionBind`) changes the
label. It uses the Swift binding (`bindings/swift`) over `Raven.xcframework`:

    cd ios-swift && ./build.sh run     # the booted simulator; UDID=<id> picks one

The script builds the xcframework (`tools/mobile/build-xcframework.sh`;
`XCFRAMEWORK=<path>` takes a built one), then, with `swiftc` and no Xcode
project:

1. compiles `bindings/swift/Sources/Raven/Raven.swift` as the Swift part of the
   xcframework's module `Raven` (`-module-name Raven -import-underlying-module
   -I <slice>/Headers`): the binding's helpers are written over CRaven, the
   C module of its Swift package, and use the C module named like them when
   CRaven is not there;
2. compiles `src/App.swift` with that module (`import Raven` gives the C API
   and the helpers) and links `libraven.a`; the module map of the xcframework
   links the system frameworks;
3. makes `HelloSwift.app` (`dev.raven.ios.swift`) with `Info.plist`.

`rvn_uikit_set_display_link` has no public header yet (a SHORTCUT of the UIKit
platform): `src/Bridge.h` declares it for Swift (`-import-objc-header`).

Testing hook: `SIMCTL_CHILD_RAVEN_TAPS=<n>` taps the button `n` times with
`Rtest_tap`, from 2 seconds after the launch, and logs the label. A change made
outside a frame of Raven (here the taps, sent from `DispatchQueue.main`; also a
UIKit callback or a notification of the app) does not restart the paused
display link by itself: the hook calls `Rwake_up()` after it.

| iOS Simulator, Swift | after three taps | dark |
|---|---|---|
| ![The Swift app on iOS](screenshots/ios-swift-launch.png) | ![After three taps](screenshots/ios-swift-tapped.png) | ![Dark](screenshots/ios-swift-dark.png) |

Simulator only so far: the device slice is the same xcframework
(`ios-arm64`, `-target arm64-apple-ios17.0`), not tried.

## Java and Kotlin

`bindings/java` does not run on Android. It is written over the Foreign
Function & Memory API of Java 22 (`java.lang.foreign`: `Linker`,
`MemorySegment`, `Arena`, upcalls for the callbacks), which Android does not
have: no `android.jar` from API 31 to 36.1 holds a class of
`java.lang.foreign` (the libraries of Android follow Java 17, without it), so
`R.java` does not compile against it and its classes would not load. It is the
same for Kotlin, which would call the same class.

What a Java binding for Android needs:

- **JNI.** A generator in `tools/bindgen` (beside `gen_lua.py` and
  `gen_napi.py`, which write the C glue of Lua and Node-API) writing a C file
  of `JNIEXPORT` functions, one per function of the API (texts as `String`,
  arrays of one element for the values written through pointers, structures
  copied in and out, the callbacks kept as global references and called on
  Raven's thread), and a Java class of `native` methods with the surface of
  `raven.R`. The same binding would then also run on any desktop JDK (8 or
  later) and could be tested there by `ctest`.
- **An entry on Raven's thread.** Raven runs on the thread of
  `android_main` (NativeActivity, `native_app_glue`; `Randroid_set_app` before
  `Rinit`), not on the main thread of Java. The binding's native library would
  bring that `android_main`: it attaches its thread to the VM and calls a
  static method of the app's class (named in the manifest), which then calls
  `raven.R` from that thread.
- **Packaging.** The JNI library and the class go into the AAR next to
  `libraven.so` and Raven's Java part.

Its size, by the generators of the same kind: about 2,000 to 2,500 lines of
Python (`gen_lua.py` is 2,139 and writes 35,832 lines of C), giving some
35,000 to 45,000 lines of C and a Java class of the size of `R.java`, plus
about 200 lines for the entry and the packaging.
