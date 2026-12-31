# Raven development plan

What comes next for Raven, by priority. Each item says why it matters and
roughly what it takes. `[x]` is done, `[~]` started, `[ ]` to do. The list
is a plan, not a promise: issues and pull requests can change the order.

## Done in 0.2.2

- [x] **Table widget** (`R_WIDGET_TABLE`, `<Table>`): columns that are resized
  (double click on an edge fits the column) and sorted, filling columns,
  stored or virtual rows, striped rows, grid lines, keyboard, wheel,
  touch, screen readers, designer.
- [x] **SVG images**: nanosvg (zlib) in `third_party/`; any image path
  accepts an `.svg`, drawn at 2 pixels per unit and shown at its own size
  (`Rtexture_get_density`); `Rtexture_create_from_svg` for another scale.
  Damaged files are tamed before drawing (fuzzed under AddressSanitizer).
- [x] **Notifications of the system** (`Rnotification_show`): Windows
  (notification area, shown as a toast), macOS (Notification Center, inside
  a bundle), Linux / BSD (`org.freedesktop.Notifications`, libdbus loaded at
  run time); a fallback for the application elsewhere.
- [x] **Dispersion of glass**: the rim of glass splits what it bends into a
  spectrum of seven wavelengths (it was a red / blue offset), on clear and
  frosted glass, and faintly on the edges of `BackgroundBlur`.
- [x] **SVG at the size it is shown**: drawn again for the density of the
  screen, a stretched `Image` or a zoom, on a worker thread.
- [x] **Toast queue**: messages one after the other (`Queue="Sequence"`) or
  stacked (`Queue="Stack"`), each with its kind, button and time.
- [x] **Inspector** (`Rwindow_set_inspector`): the tree of the widgets of a
  window, what the selected one is, the cost of the frame, picking.
- [x] **`test_web` no longer flaky**: a page drawn before the screencast
  started, or a picture of another size arriving late, made it wait for a
  picture that never came; the view now asks the browser for one.
- [x] **Looks of the node graph and of the timeline**: `Auto` (the theme
  and its platform), `Modern`, `Blueprint`, `Blender`, `Neon`; every part
  (nodes, headers, pins, links, grid, clips, keys, playhead...) styled by
  the theme, the attributes of the widget or one item; forms of links
  (Bezier, Straight, Step, Angled), of pins and keys, gradients, glow, icons
  on nodes. The studio switches between them.
- [x] **Small widgets**: `DatePicker` (calendar popup, range, first day of the
  week, formats, translated names), `TimePicker`, `Toast`, `Breadcrumb`,
  `Rating`, `Pagination`.

## 1. Before 1.0: the API that cannot change afterwards

- [ ] **ABI of the structures.** Give every public structure passed by
  pointer (`RInitDesc`, `RWindowDesc`, `RFileDialogDesc`, `RTileItem`...) a
  `size` (or `version`) first field, so that fields can be added without
  breaking applications built against an older Raven.
- [ ] **Naming review.** One pass over the 1000+ functions: getters
  `_get_` / `_is_`, plural / singular, `_set_..._callback` everywhere, the
  same parameter names for the same things. Done once, before 1.0.
- [ ] **Lifetime of returned pointers.** Document, function by function,
  how long a returned `const char*` stays valid (until the next call, until
  the widget changes, until it is destroyed), and make the rule uniform
  where possible.
- [ ] **Deprecation policy.** How a name is retired (an alias kept for one
  minor version, a warning in the error callback).
- [ ] **CHANGELOG.md** kept with each pull request, from which the release
  notes are written.

## 2. Reliability

- [x] **Tests on Windows and macOS in CI.** The headless tests run on
  `ubuntu-latest`, `macos-latest` and `windows-latest` (Visual C++), with the
  platform tests the runners have a desktop for: `test_cocoa_input` (AppKit)
  and `test_win32_backdrop` (DWM).
- [x] **Tests of interfaces** (`raven_testing.h`): widgets found by name
  and driven through the input path of the window system (click, double
  click, drag, wheel, keys, text, tap, swipe), frames until nothing moves,
  golden PNG images with a tolerance, `.actual.png` / `.diff.png` on a
  mismatch, `RAVEN_UPDATE_GOLDENS=1` to write them; a PNG writer of its own.
- [x] **Any application driven headlessly** (`RAVEN_HEADLESS`,
  `RAVEN_SCRIPT`, `RAVEN_SNAP`, `RAVEN_TREE`, `RAVEN_FILM`), without a change
  of its code: the tree of the windows as JSON, scripts of steps with checks
  and an exit code, PNG pictures and films; `Rtest_dump_tree`,
  `Rtest_run_script` for the tests.
- [x] **A release that a widget does not see** (#323): the hook of the window
  kept it, or a drag started. Scrollbars, sliders, splitters, color pickers,
  tables, maps, text fields, buttons and check boxes let go
  (`rvn_widget_has_mouse`), and the designer no longer drags an element when
  the scrollbar of its palette or of its tree is pressed.
- [x] The same check in the widgets with drags of their own: timeline, node
  graph, plot (as Escape: the drag is undone), carousel, block editor, text
  editor, rich text, diff view, spin box, tile view, dock area, file browser,
  header bar, label. No test of their own yet: carousel, tile view, dock area,
  file browser, header bar.
- [ ] **Merges that lose code.** `main` did not build from 19 to 22 December
  2026: a conflict of #329 was resolved with one side only. The branch
  `ci/merge-queue` has a check (`tools/check_merges.py`) and the merge queue
  (#274): merge it, and protect `main` with the CI.
- [x] **Vulkan: semaphores destroyed while a presentation used them** (#328):
  the queue is waited for before a swapchain or a window goes. Not yet: a test
  that runs with the validation layers in CI.
- [x] **A font size beyond a float** (#324): refused in XML, clamped when drawn (#325).
- [ ] **Win32 event queue.** The queue of events gathered while Windows runs
  its modal loops (moving, resizing) has a fixed size; make it grow, and
  test it with injected bursts.
- [ ] **`.gitattributes`**: `* text=auto`, `*.c`, `*.h` `eol=lf` (or `crlf`),
  binary files marked, so that line endings stop changing with the machine.
- [x] **Fuzzing in CI.** libFuzzer targets (`tests/fuzz`, `RAVEN_BUILD_FUZZERS`)
  for the XML parser and loader, fonts (TrueType, CFF, COLR, sbix,
  collections), SVG, images (stb_image, GIF and APNG animations), Lottie, the PNG
  encoder in a round trip, unified diffs and Raven Script, run on each pull
  request; the inputs that crashed are kept as tests of every build. CI also
  runs every test under AddressSanitizer, UBSan and LeakSanitizer (Linux), and
  with the shared library on the three systems.
- [ ] **Reference documentation generated** from the headers
  (`docs/reference.html` is updated by hand; about twenty functions are
  missing from it). `tools/bindgen/cparse.py` already reads every comment.

## 3. Missing features

### Text

- [x] **Input methods on Windows and macOS** (Chinese, Japanese, Korean):
  `NSTextInputClient` on macOS, IMM32 on Windows. The composition is drawn
  in the field, underlined (`Rwindow_inject_composition`), and the
  candidate window is placed at the caret (`Rwindow_get_text_input_rect`).
- [x] **Input methods on Linux**: `text-input-v3` on Wayland, XIM on the
  spot on X11 (the composition drawn in the field, the candidates at the
  caret), the input method's own window where it cannot.
- [ ] TSF on Windows (IMM32 is used).
- [x] Text editor: search and replace (find bar, match case, whole word,
  replace all as one undo step).
- [x] Text editor: several cursors (Alt+click, Ctrl+D, Ctrl+Shift+L, column
  selection; one undo step per edit) and code folding (brackets and
  indentation, markers in the margin, works with word wrap).
- [x] Text editor: regular expressions in the search and groups in the
  replacement (`R_SEARCH_REGEX`, the `.*` button), with an engine of Raven's
  (`core/regex.c`) whose time only grows with the text; fuzzed.
- [x] Text editor: XML and HTML fold by their elements (`<div>` to `</div>`),
  whatever the indentation.
- [ ] Text editor: a language server client.
- [ ] Full OpenType shaping (Indic scripts, kerning).
- [x] **Spell checking** in `TextInput` and `TextEditor` (`SpellCheck="true"`,
  `Rspell_*`): the checker of the system (NSSpellChecker, the spell checker
  of Windows, Enchant / Hunspell), wavy underlines, a menu of corrections.
- [ ] Spell checking on iOS (`UITextChecker`), Android
  (`TextServicesManager`) and the web; reporting misspellings to screen readers.

### Widgets

- [x] Diff view: two texts or a patch, unified or side by side, folds,
  words that changed, notes on lines, virtualized.
- [x] Tree table (`R_WIDGET_TREE_TABLE`, `<TreeTable>`): a Table whose rows
  nest, with every feature of the table (columns, kinds, editing, frozen
  columns, ranges of selected rows), sorting within each folder, icons,
  guide lines, stored nodes or a virtual tree of any size, lazy loading.
  Not yet: dragging rows to move nodes.
- [x] Rich text editor: paragraphs, titles, nested lists, quotes, code;
  bold, italic, underline, strikethrough, inline code, links; a toolbar;
  Markdown typed is formatted; Markdown in and out, HTML out and pasted in.
- [ ] Rich text editor: images, tables, colors of text and highlights, a
  caret that moves visually in right-to-left text.
- [x] Table: several selected rows (`SelectionMode="Multiple"`, kept as
  ranges: a million virtual rows cost nothing), cells that are edited in place
  (`Rtable_set_column_editable`, `Rtable_set_cell_edited_callback`), frozen
  first columns (`Rtable_set_frozen_columns`), and cells drawn as a check box
  or a progress bar (`Rtable_set_column_kind`). Other widgets in cells are
  not planned: the table draws its cells itself.
- [x] ComboBox: editable (any text) and searchable (typing filters the list,
  without regard to case or accents).
- [x] Date picker: a range of two dates (`SelectionMode="Range"`: two
  clicks, the range to come under the pointer, two months side by side,
  `MinDays` / `MaxDays`, presets, the keyboard, the range as instants of its
  zone). Also a 12-hour clock with
  AM and PM where the locale uses one (`Clock="Auto|12|24"`,
  `Rlocale_uses_12_hour_clock`), and time zones (`Rtimezone_*`, the tz
  database of the system, `TimeZone` and `ShowTimeZone` on the pickers).
- [x] Notifications: actions (buttons), a click that brings the window
  back, replacing a notification, an icon (`Rnotification_show_desc`,
  `Rnotification_close`, `Rnotification_set_callback`, the fallback toast).
  Not yet: buttons on Windows (WinRT toasts), xdg-activation on Wayland.
- [x] Node graph: a minimap (`Minimap="true"`, `Rnode_graph_set_minimap`) and
  groups (`<Group>`, `Rnode_graph_add_group`): titled frames that take along
  what is inside, resized by their corner.
- [ ] Node graph: knots on links, the title of a group typed in place, undo (to
  design with the application, which owns what the nodes stand for).
- [ ] Timeline: nested tracks, curves between keys.
- [x] Markdown: Mermaid diagrams drawn natively (flowchart, sequence, state,
  class, entity-relationship, Gantt, XYChart, timeline, gitGraph, mindmap, pie)
  in ```mermaid blocks and in a `MermaidView`, with a layered layout, theme
  colors, SVG and PNG export.
- [ ] Markdown: images from the network, HTML, footnotes.

### Images

- [x] SVG icons tinted with the theme (`currentColor`), with a set of icons
  shipped with Raven: 67 icons of Lucide (`Ricon_get`, `raven:search` in
  XML), drawn in white and tinted with the text color of the widget.
- [x] Animated images (GIF, APNG): an `Image` plays them on the clock of the
  animations, only while it is painted; play / pause / stop / seek, loop
  count, a callback at the end; `Animate` and `Loop` in XML. Raven's own GIF
  decoder, APNG frames through stb_image; frames composed on demand into one
  canvas (fuzzed under AddressSanitizer).
- [x] Lottie animations (`LottieView`): Bodymovin JSON read by Raven and drawn
  by the rasterizer of the SVG icons at the size shown; shapes, gradients,
  trim paths, repeaters, masks, track mattes, parents, precompositions, eased
  and spatial keyframes; play / pause / seek / segment / speed / loop on the
  clock of the animations, a callback; `Rlottie_render` for pixels (fuzzed).
- [ ] Lottie: text and image layers, effects, expressions, blend modes, merge
  paths, star roundness, feathered masks.

### Windows and system

- [x] Dragging from a Raven window to another application (files, pictures,
  text, formats of the application) on macOS and Windows; pictures and
  formats of the application on the clipboard.
- [ ] The same on X11 and Wayland; files made on demand when dropped (file promises).
- [ ] Glass over a native child window.
- [x] Embedding the system web view: `SystemWebView`, WKWebView on macOS
  (and iOS), WebKit opened at run time.
- [x] The system web view on Windows: Microsoft Edge WebView2, its runtime
  found at run time (no SDK, nothing linked).
- [ ] The system web view on Linux (WebKitGTK) and Android
  (`android.webkit.WebView`).
- [x] Windows that come back as they were left (`Remember="main"`,
  `Rwindow_set_remember`): size, place, monitor (pulled back onto a work area
  when it is gone), maximized, and the named splitters, dock layouts, tabs,
  table columns and sort, open tree nodes inside; values of the application
  (`Rstate_set_string`) in the same versioned file, written atomically.
- [ ] The same: the monitors of X11 one by one (RandR), full screen once Raven
  windows have it.
- [x] Video and sound with the media framework of the system: `VideoView`
  (controls, keyboard, screen readers), media players and `Rsound_play`, on
  AVFoundation (macOS, iOS), Media Foundation (Windows) and GStreamer (Linux),
  each loaded at run time.
- [ ] Video and sound in the browser (an HTML `<video>`) and on Android
  (`MediaPlayer`); pictures drawn without a copy (IOSurface on Metal).

### Rendering

- [x] A Metal backend for macOS and iOS (`R_BACKEND_METAL`, the default
  there; Vulkan through MoltenVK can still be asked for).
- [ ] A GPU memory sub-allocator; presenting several windows in one call.
- [x] WebAssembly: Raven in a web page (Emscripten platform, WebGL 2
  backend; docs/emscripten.md), drawing only when something changes.
- [ ] A WebGPU backend for the browser.

## 4. From `idee.txt`

- [ ] A demo in the look of iOS Safari (glass bars, tab overview).
- [ ] Glassy icons: icons drawn through the glass material.
- [ ] Audio: a small mixer for the sounds of the interface (clicks,
  notifications), optional.

## 5. Trackpad gestures (after 0.2.1)

- [ ] Rotation on Windows (Direct Manipulation) and on Wayland
  (`pointer-gestures` `rotate` events of version 2+).
- [ ] Swipes of three fingers for back / forward where the system leaves
  them to applications.
- [ ] Smart zoom (double tap with two fingers) on macOS.
- [ ] Momentum curves that match each system exactly.

## 6. For the people who use Raven

- [~] **Packages**: done: a `pkg-config` file (`raven.pc`) beside the CMake
  config, both tested from an installed prefix (`package_pkgconfig`,
  `package_cmake`); a Homebrew formula, a vcpkg port and a Conan recipe
  (`raven-gui`, [packaging/](packaging/README.md)), each tested from a
  working tree, their versions set by `set_version.py`. Left: submitting them
  (homebrew-core or a tap, the vcpkg registry, Conan Center) after the first
  release that has them.
- [ ] **CONTRIBUTING.md**, issue and pull request templates, a code of
  conduct.
- [ ] **Transparency about how Raven is made** (issue #1, "AI disclosure"):
  a short section in the README.
- [ ] More examples: a file manager, a settings window, a data browser with
  the table, a dashboard.
