# Raven XML reference

A window, or any part of one, can be described in XML and loaded with

```c
Rid window = Rwindow_create_from_xml_file("editor.xml");   /* <Window> root  */
Rid panel  = Rwidget_create_from_xml(text, strlen(text)); /* any widget root */
```

The XML is only a way to *build* the tree: once loaded, the widgets are
ordinary handles. Find them with `Rwidget_find(window, "name")` and use the
C API on them. Anything the XML can express can also be done from C, and one
attribute can be set at run time with `Rwidget_set_attribute(widget, "Text", "Hello")`.

```xml
<Window Title="Tool" Width="800" Height="500">
    <Shortcut Keys="Ctrl+S" Action="file.save"/>
    <VBox Spacing="8" Slot.Padding="12">
        <Label TextSize="18">Settings</Label>
        <HBox Spacing="8">
            <TextInput Name="path" Placeholder="Folder..." Slot.Fill="1"/>
            <Button Text="Save" Style="Primary" OnClicked="file.save"/>
        </HBox>
        <ListView Name="files" Slot.Fill="1"/>
    </VBox>
</Window>
```

## Rules

- Tags are widget types. Tag and attribute names are not case sensitive.
- The parser handles elements, attributes, text, comments, CDATA, the five
  predefined entities (`&amp; &lt; &gt; &quot; &apos;`) and numeric character
  references. Files are UTF-8. There is no DTD or namespace.
- `<` and `&` are written `&lt;` and `&amp;` inside attribute values, as XML
  requires: `If="{Count &lt; 3}"`.
- The text inside an element is its `Text` attribute: `<Label>Hello</Label>`
  is `<Label Text="Hello"/>`.
- Children are created first, then the attributes of the parent are applied,
  so `Selected="1"` or `ActiveTab="2"` can refer to children.
- An unknown tag or attribute, or an invalid value, raises a warning through
  the error callback (with line and column) and loading continues.
- Paths (`Source`, `Font`, `<Include>`, `<Strings>`...) are looked for next
  to the XML file and in its subfolders, then in `Rxml_set_base_path`, the
  current folder and the folders of `PATH` (see
  [Where files are looked for](#where-files-are-looked-for)). A file is
  loaded once and shared by every widget that names it.
- An image can be one of the icons shipped with Raven: `raven:` and its name
  (`Source="raven:search"`, `Icon="raven:save"`; `Ricon_get_name` lists
  them). Icons, and SVGs painted only in `currentColor`, are drawn in the
  color of the text of the widget that shows them.

## Value types

| Type | Syntax |
|---|---|
| number | `12`, `0.5`, `-3` (always with a dot, whatever the locale) |
| boolean | `true` / `false`, `yes` / `no`, `1` / `0` |
| color | `#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA`, or a name: `transparent white black red green blue yellow orange cyan magenta gray` |
| margin | `8` (all sides), `8,4` (horizontal, vertical), `1,2,3,4` (left, top, right, bottom) |
| shortcut | `Ctrl+S`, `Ctrl+Shift+Z`, `F5`, `Alt+Enter`. Modifiers: `Ctrl`, `Shift`, `Alt`, `Super`. Keys: a letter, a digit, `F1`..`F12`, `Space Escape Enter Tab Backspace Insert Delete Left Right Up Down PageUp PageDown Home End` |

Lengths are in logical units: they are multiplied by the scale of the monitor.

## `<Window>`

Only as the root, with `Rwindow_create_from_xml[File]`. It has one child
widget, the content, optionally an `<Island>` that floats at its top, and any
number of `<Shortcut>` and `<Widget>` declarations.

| Attribute | Value |
|---|---|
| `Title` | text |
| `Width`, `Height` | client size (default 800 x 600) |
| `MinWidth`, `MinHeight` | smallest size the user can give the window |
| `Resizable` | boolean (default true) |
| `Borderless`, `Maximized`, `Hidden` | boolean |
| `IsSplashScreen` | boolean: a splash screen (`R_WINDOW_SPLASH_SCREEN`). No frame and a fixed size, centered on the screen before it shows (and again when its size changes), above the other windows, out of the taskbar and of Alt+Tab (Windows), of the Window menu (macOS), typed as a splash for the window manager (X11). On Wayland, a window without frame |
| `ClearColor` | color behind the content (default: the theme color `Window`) |
| `Background` | path of an image drawn behind the content, scaled to cover the window. With a glass theme it replaces the wallpaper of the theme |
| `CustomHeader` | boolean: no title bar from the system; a `HeaderBar` in the content replaces it (see below). The window keeps its shadow, its resizing edges and its snapping |
| `Transparent` | boolean: the window can be seen through. Where nothing is drawn, what is behind the window on the screen shows. Needs a window system that composes windows (Windows 10 and 11; X11 with a compositor) |
| `Backdrop` | what the system does to what shows through a `Transparent` window: `Transparent` (nothing), `Blur`, `Acrylic`, `Mica` (Windows 11), `None`. Giving it implies `Transparent` |
| `Remember` | a key (`main`): the window comes back at the next launch as the user left it (`Rwindow_set_remember`): its size, place, monitor and maximized state, and the state of its named widgets (see `Remember` on widgets below and [Remembering windows and layout](../README.md#remembering-windows-and-layout)). The window is created hidden, put back, then shown (unless `Hidden`). Several windows take different keys; `false` remembers nothing |
| `Theme` | the theme of this window only (`Rwindow_set_theme`): a name (a look: `RavenDark`, `WindowsLight`, `MacOSDark`, `GnomeLight`, `NativeDark`..., the old `Dark`, `Light`, `GlassDark`, `GlassLight`; or one given by `Rtheme_load`) or a theme file, named from the document. Its content, island, menus, dialogs and background wear it; the other windows keep the theme of the application (`Rtheme_use`), which it no longer changes. `Default` or nothing: the theme of the application. See [THEMES.md](THEMES.md) |

`<Shortcut Keys="Ctrl+S" Action="file.save"/>` fires an action when the keys
are pressed anywhere in the window.

Fingers, pens and trackpads work without anything written (see `raven_touch.h`);
these attributes change how, for the window (`Rwindow_set_touch_settings`):

| Attribute | Value |
|---|---|
| `Touch.MouseEmulation` | boolean (default true): a finger drives the widgets as the mouse does, a tap clicks, a drag drags |
| `Touch.Slop` | how far a finger moves before a press becomes a drag or a scroll (default 8) |
| `Touch.LongPress` | seconds a finger rests before the press is a right click, the context menu; 0 turns it off (default 0.5) |
| `Touch.Inertia` | boolean (default true): flicked content keeps going and slows down |
| `Touch.Deceleration` | how fast it slows down, units per second per second (default 2400) |
| `Touch.Gestures` | boolean (default true): two fingers pinch to zoom and pan |
| `Touch.PalmRejection` | boolean (default true): fingers are ignored while a pen is near the screen |
| `Touch.MinSize` | smallest height of what a finger presses: controls and rows are at least this high, check boxes and slider handles half of it; 0 leaves the sizes of the theme (default 44 on iOS, 48 on Android, 0 elsewhere) |
| `Pen.MouseEmulation` | boolean (default true): the pen drives the widgets as the mouse does; its barrel button is the right button |
| `Pen.PressureCurve` | the pressure given to the application is the one of the pen to this power: 1 as it is, below 1 softer, above 1 harder |
| `Pen.PressureThreshold` | pressure, 0 to 1, the tip needs before it presses (default 0) |
| `Trackpad.Gestures` | boolean (default true): the pinch and the rotation of a trackpad zoom what zooms, as two fingers on the screen do |
| `Trackpad.SwipeNavigation` | boolean (default true): three or more fingers swiped across a trackpad go back or forward, as the side buttons of a mouse |
| `Trackpad.SwipeDistance` | how far the fingers of a swipe go across before it navigates (default 120) |

## Attributes of every widget

| Attribute | Value |
|---|---|
| `Name` (or `Id`) | name for `Rwidget_find` |
| `Width`, `Height` | fixed size, overrides the size the widget asks for |
| `MinWidth`, `MinHeight`, `MaxWidth`, `MaxHeight` | limits of the size the widget asks for |
| `Visibility` | `Visible`, `Hidden` (keeps its place), `Collapsed` (takes no place) |
| `Enabled` | boolean; a disabled widget disables its children |
| `Opacity` | 0..1, applies to the children too |
| `Clip` | boolean: children are clipped to the bounds of the widget |
| `HitTestable` | boolean: false lets the mouse through to what is behind |
| `Focusable` | boolean |
| `Tooltip` | text shown when the cursor rests on the widget |
| `Material` | what the surface of the widget, and of what it contains, is made of: `Solid`, `Glass` (clear), `FrostedGlass`, `TintedGlass`, or `Default` (the material of the theme) |
| `Class` | style classes, separated by spaces: the styles of the theme that name one of them apply to the widget (`Class="card danger"`) |
| `Theme` | the theme of the widget and of what it contains: a name or a theme file; `Default` goes back to what is around |
| `Appear` | transition played each time the widget appears: `None Fade Pop Zoom FlyUp FlyDown FlyLeft FlyRight Drop SlideLeft SlideRight` |
| `AppearDelay` | seconds before the transition starts; growing delays make a group arrive one after the other |
| `WindowDrag` | boolean: in a window with `CustomHeader`, dragging the widget moves the window |
| `Cursor` | `Arrow IBeam Hand Crosshair ResizeH ResizeV ResizeNWSE ResizeNESW Move NotAllowed` |
| `Action`, `OnClicked`, `OnChanged`, `OnCommitted`, `OnActivated` | name of the action fired by the main event of the widget (see below) |
| `Color.<Role>` | overrides a theme color for this widget, e.g. `Color.Accent="#E5484D"` |
| `Metric.<Name>` | overrides a theme metric for this widget, e.g. `Metric.CornerRadius="0"` |
| `Remember` | in a window with `Remember="key"`: `Default` (a named `Splitter`, `DockArea`, `TabView`, `Switcher`, `Table`, `TreeView` or `Expander` comes back as it was left), `Always` or `true` (a named `ScrollBox` keeps its offset too), `Never` or `false` (neither the widget nor what it contains is remembered). Widgets are found again by the path of their names from the window (`Rwidget_set_remember`) |

Color roles: `Window Panel Border Text TextDisabled TextPlaceholder Accent
AccentHovered AccentPressed AccentText Control ControlHovered ControlPressed
ControlBorder Input Focus Selection RowHovered Track Handle HandleHovered
Separator Header HeaderHovered TabActive Popup PopupBorder Shadow Tooltip
TooltipText Switch Success Warning Danger Link Code SearchMatch SearchCurrent`.
`Color.Text` is inherited by the children.

Metrics: `FontSize CornerRadius BorderWidth ControlHeight PaddingX PaddingY
Spacing ScrollbarSize RowHeight Indent SplitterSize CheckSize SliderHandleSize
PopupRadius`.

With a glass theme (`Rtheme_apply(R_THEME_GLASS_DARK)` or
`R_THEME_GLASS_LIGHT`, see the README) the same tags and attributes describe
glass controls. The alpha of a color is then the strength of the tint of the
glass: `Color.Control="#FF375F60"` is a pink glass button, `#FF375F` an opaque
one.

### Actions

A widget has one action name; the five `On...` spellings are synonyms kept
for readability. The action fires on the main event of the widget:

| Widget | Fires when |
|---|---|
| Button, MenuItem | clicked |
| Checkbox, Slider, SpinBox, ComboBox, TabView, Expander | the value changes |
| TextInput | Enter is pressed |
| ListView, TreeView, Table, TreeTable | a row is activated (double click or Enter) |

```c
static void on_save(Rid sender, const char* action, void* user_data) { ... }
Raction_bind("file.save", on_save, NULL);
/* or one function for everything that has no binding of its own */
Raction_set_default_handler(on_any_action, NULL);
```

#### Actions written in the document: `<Script>`

The functions of the actions can be written in the document itself, in
Raven Script (a small typed language with the syntax of TypeScript). A
`<Script>` holds code (raw text up to `</Script>`: `<` and `&&` are written
as they are) or names a file with `Src`; it is not a widget.

```xml
<Window Title="Counter">
    <Script>
        let counter: number = 0;
        fn app.increment() {
            counter += 1;
            ui.setText("counter", counter.toString());
        }
        fn app.volume(value: number) {
            app.log("Volume: " + value.toString());
        }
    </Script>
    <Script Src="scripts/more.rvs"/>
    <VBox>
        <Label Name="counter" Text="0"/>
        <Button Text="+1" OnClicked="app.increment"/>
        <Slider OnChanged="app.volume"/>
    </VBox>
</Window>
```

The event gives its function arguments (the value of a Slider, the state of a
Checkbox, the text of a TextInput...); a function whose parameters do not fit
its widget is reported when the document loads. `OnClicked="app.quit()"` is
the same as `OnClicked="app.quit"`. The whole language: [SCRIPT.md](SCRIPT.md).

#### Actions that need no C

Some names are actions of Raven itself: an interface written in XML quits,
closes its window, shows a panel, turns a page or changes its theme with no
line of C. They apply when no function is bound to the name (`Raction_bind`
replaces one); the default handler only receives the other names. A name of a
widget (`show:details`) is looked up in the window of the widget that fires it.

| Action | What it does |
|---|---|
| `app.quit` | quits (`Rquit(0)`) |
| `window.close`, `window.minimize`, `window.restore` | the window of the widget |
| `window.maximize` | maximizes it; restores it when it already is |
| `island.expand`, `island.fold`, `island.toggle` | the island of the window |
| `theme.dark`, `theme.light`, `theme.toggle` | the look of Raven, dark or light |
| `theme:NAME` | `Rtheme_use(NAME)`: built in, or loaded with `Rtheme_load` |
| `language:CODE` | the language of the translations |
| `open:ADDRESS` | opens a web page, a `mailto:`, a file |
| `copy:TEXT` | the text to the clipboard |
| `show:NAME`, `hide:NAME`, `toggle:NAME` | the widget named NAME (hidden: `Collapsed`) |
| `enable:NAME`, `disable:NAME`, `focus:NAME` | the widget named NAME |
| `page:NAME=2`, `page:NAME=+1`, `page:NAME=-1` | what a Switcher, TabView, ComboBox or ListView shows; the steps go round |

```xml
<Button Text="Next" Style="Primary" OnClicked="page:steps=+1"/>
<Button Text="Help" Style="Flat" OnClicked="toggle:help"/>
<Shortcut Keys="Ctrl+Q" Action="app.quit"/>
```

`Raction_set_builtins(R_FALSE)` turns them off (the designer does: its
preview shows an interface without running it); `Raction_is_builtin(name)`
tells whether a name is one of them.

Callbacks set from C work alongside actions and cover the other events:
every keystroke of a text input (`Rtext_input_set_changed_callback`), the
selection of a list or tree (`Rlist_view_set_selection_changed_callback`,
`Rtree_view_set_selection_changed_callback`), raw input (`Rwidget_set_event_callback`).

### Fingers, pens and trackpads

| Attribute | Value |
|---|---|
| `Touch.Mode` | `Auto` (default: a finger scrolls what scrolls, and is a mouse elsewhere), `Scroll` (it always scrolls what contains the widget), `Mouse` (it is a mouse: pressing presses at once, nothing scrolls), `None` (fingers are ignored: a surface for the pen) |
| `Touch.Gestures` | boolean (default true): `false`, two fingers, on the screen or a trackpad, neither zoom nor pan the widget |
| `Pen.Mouse` | boolean (default true): `false`, the pen is not a mouse on the widget; only its pen callback (`Rwidget_set_pen_callback`) sees it |

The mode and `Pen.Mouse` are inherited by what the widget contains.

## Slot attributes

A slot belongs to the child and is read by its parent panel (Slate). Each
panel uses the attributes that make sense for it.

| Attribute | Value | Used by |
|---|---|---|
| `Slot.Padding` | margin around the child | every panel, and the window for its content |
| `Slot.HAlign` | `Fill` (default), `Left`, `Center`, `Right` | VBox, Grid, Overlay, Border, SizeBox, ScrollBox, Switcher, window content |
| `Slot.VAlign` | `Fill` (default), `Top`, `Center`, `Bottom` | HBox, Grid, Overlay, Border, SizeBox, ScrollBox, Switcher, window content |
| `Slot.Fill` | number: share of the free space along the panel (`1` = one share). Without it the child gets the size it asks for | VBox, HBox; pane size in Splitter |
| `Slot.Auto` | `true`: back to the size the child asks for | VBox, HBox |
| `Slot.MaxSize` | limit of a filling child along the panel | VBox, HBox |
| `Slot.Column`, `Slot.Row` | cell, from 0 | Grid |
| `Slot.ColumnSpan`, `Slot.RowSpan` | number of cells covered (default 1) | Grid |
| `Slot.Anchors` | `x,y` pins to a point of the parent, `minX,minY,maxX,maxY` stretches between two; fractions 0..1 | Canvas |
| `Slot.Position` | `x,y` offset from the anchor | Canvas |
| `Slot.Size` | `width,height` (when the anchors do not stretch) | Canvas |
| `Slot.Alignment` | `x,y` pivot of the child, 0..1 (`0.5,0.5` centers it on its position) | Canvas |
| `Slot.Title` | text of the tab | TabView, DockArea |
| `Slot.Icon` | icon before the title of the tab: an image, or an icon of Raven (`raven:folder`) | TabView with `Documents="true"`, DockArea |
| `Slot.Dock` | `Left`, `Right`, `Top`, `Bottom`: the side the panel takes; `Tab`: a tab beside the panel named by `Slot.DockTo` | DockArea |
| `Slot.DockTo` | name of the panel it is placed against; without it, the whole area | DockArea |
| `Slot.DockSize` | share of the place it is cut from, 0..1 (0: a half, or a quarter of the whole area) | DockArea |
| `Slot.Closable` | `false` removes the close button of its tab | DockArea |

## Panels

| Tag (aliases) | Children | Attributes |
|---|---|---|
| `VBox` (`VerticalBox`) | stacked top to bottom | `Spacing`, [`Searchable`](#search) |
| `HBox` (`HorizontalBox`) | left to right | `Spacing`, [`Searchable`](#search) |
| `Grid` (`GridPanel`) | placed by `Slot.Column` / `Slot.Row` | `Spacing`; `Columns`, `Rows`: one entry per track, `auto` or a fill share, e.g. `Columns="auto,1,2"` |
| `UniformGrid` (`UniformGridPanel`) | cells of equal size, filled row by row | `Columns` (children fill rows of this many cells; 0 = each child goes to its `Slot.Column` / `Slot.Row`), `MinCellSize` (`size` or `width,height`), `Spacing` |
| `Overlay` | stacked on top of each other, last on top | |
| `Border` | one child, with a background | `Padding`, `Background`, `BorderColor`, `BorderWidth`, `CornerRadius` (`r` or `topLeft,topRight,bottomRight,bottomLeft`), `Shadow` (`blur` or `blur,offsetX,offsetY`), `Material` (`Solid`, or `Glass`: a panel that blurs and refracts what is behind it, tinted by `Background` when given) |
| `SizeBox` (`Box`) | one child with a forced size (`Width`, `Height`...) | `AspectRatio` (width / height) |
| `Spacer` | none: empty space | `Width`, `Height`, or `Slot.Fill` |
| `ScrollBox` | scrolled content | `Orientation` (`Vertical` default), `ScrollBoth`, `Spacing`, [`Searchable`](#search) |
| `Splitter` | panes separated by draggable handles | `Orientation` (`Horizontal` = side by side, default), `MinPaneSize` |
| `WrapBox` | left to right, wrapping to the next line | `Spacing`, [`Searchable`](#search) |
| `Canvas` (`CanvasPanel`) | free placement with anchors | |
| `Switcher` (`WidgetSwitcher`) | shows one child at a time | `Index` |
| `TabView` (`Tabs`) | one tab per child (`Slot.Title`) | `ActiveTab` |
| `Expander` (`ExpandableArea`) | one child under a collapsible header | `Title`, `Expanded` |
| `DockArea` | each child is a panel with a tab, moved by the user (see the slot attributes); the first child fills the area, the others are placed around it | `Movable` (`false`: the panels stay where they are), `Layout` (an arrangement saved with `Rdock_area_save_layout`) |
| `HeaderBar` (`TitleBar`) | the title bar of a window with `CustomHeader`: children are packed from the left, those with `Slot.HAlign="Right"` from the right, before the window buttons | `Title` (default: the title of the window), `Buttons` (`All`, `None`, or a list: `Close,Minimize,Maximize`), `ButtonSide` (`Right` or `Left`), `TitleAlign` (`Center` or `Left`), `Background` (`false`: no surface) |
| `BackgroundBlur` | one child, over a panel that shows what is behind it out of focus | `Style`: `Plain` (only blurred), `Frosted` (a veil and a fine grain, default), `Glass` (bent at its rim, as the glass material), `Native` (opens the window so that the system blurs the desktop behind it; in a window that is not seen through, the same as `Frosted`); `Radius` (0 = the theme), `Tint`, `Saturation`, `Grain` (0..1), `Shadow`, `Padding`, `CornerRadius` |
| `Island` (`Notch`, `DynamicIsland`) | first child: folded; second child: unfolded. As a child of `<Window>`, beside the content, it floats at the top of the window (`Slot.Padding` is its distance from the edge) | `Expanded`, `ExpandOnHover` (default true), `ExpandOnClick` (default true), `Attached` (square upper corners: a notch) |

## Controls

| Tag (aliases) | Attributes |
|---|---|
| `Label` (`Text`, `TextBlock`) | `Text`, `TextSize` (or `FontSize`), `Font` (path of a .ttf), `TextAlign` (`Left Center Right`), `Wrap`, `Color`, `Markdown` (`true`: the text is Markdown, see below), `Selectable` (`true`: the mouse selects the text and Ctrl+C copies it, as on a web page), `Mermaid` (`false`: the ```` ```mermaid ```` blocks of the Markdown are shown as code, not drawn as diagrams), `CodeCopy` (`false`: the fenced code blocks of the Markdown have no floating copy button) |
| `Button` | `Text`, `Style` (`Default`, `Primary`, `Flat`) |
| `Checkbox` (`CheckBox`) | `Text`, `Checked`, `Style` (`Check`, `Radio`, `Switch`). Radio boxes of the same parent are exclusive |
| `Slider` | `Min`, `Max`, `Value`, `Step`, `Orientation` |
| `ProgressBar` | `Value` (0..1) |
| `SpinBox` | `Min`, `Max`, `Value`, `Step`, `Decimals`, `Buttons` (step buttons in the looks of Raven too) |
| `TextInput` (`TextBox`, `EditableText`) | `Text`, `Placeholder`, `Password`, `ReadOnly`, `MaxLength`, `SpellCheck` (`true`: misspelled words underlined, corrections on a right click; off by default), `SpellLanguage` (`en_US`, `fr`...; none: the language of the application) |
| `ComboBox` | `Selected` (index), items as children `<Item Text="..."/>` or `Items="A|B|C"`, `Editable` (any text can be typed; `Text`), `Searchable` (typing filters the list) |
| `SearchBar` (`SearchBox`) | a search field that filters a list or a box elsewhere in the window: `For` (its `Name`), `Placeholder`, `Text`; see [Search](#search) |
| `DatePicker` | `Date` (`YYYY-MM-DD` or `Today`), `Min`, `Max`, `FirstDayOfWeek` (`Sunday Monday Saturday` or 0 to 6), `Format` (`D MMMM YYYY`...), `TimeZone` (of `Rdate_picker_get_instant`), `SelectionMode` (`Single`; `Range`: a first and a last day), `Selection` (the range, `2026-03-12/2026-03-18`), `Months` (shown side by side, 1 to 3; default 2 for a range), `MinDays`, `MaxDays` (length of a range chosen, both ends counted), `Placeholder` (while there is no range), `Presets` (`Today Yesterday Last7Days Last30Days ThisMonth LastMonth`, separated by `\|`), `OnChanged` (a date, or a whole range) |
| `TimePicker` | `Time` (`HH:MM` or `HH:MM:SS`, on 24 hours), `ShowSeconds`, `MinuteStep`, `Clock` (`Auto`: as the locale does; `12`: 1 to 12 with AM and PM; `24`), `TimeZone` (`America/New_York`, `Europe/Paris`; empty: the zone of the system), `ShowTimeZone` (writes the zone after the time: `EST`, `CET`, `UTC+3`), `Date` (the day of the time, for its zone; `Today` by default), `OnChanged` |
| `ListView` | `Selected`, items as children `<Item>` or `Items="A|B|C"` (large lists: `Rlist_view_set_virtual_items`); [`Searchable`](#search) |
| `Table` | `Columns="A|B"` or `<Column Header Width Fill Sortable Align Editable Kind/>` children (`Kind="Check"`: a check box the user toggles, from "1"/"0"; `Kind="Progress"`: a bar from 0..1 or "45%"), `<Row>a|b</Row>` children, `Selected`, `SelectionMode` (`Single`, `Multiple`, `None`), `MultiSelect`, `SortColumn`, `SortDescending`, `ShowHeader`, `GridLines`, `Striped`, `FrozenColumns` (the first columns stay while the others scroll); [`Searchable`](#search) |
| `TreeView` | nested `<Item Text="..." Expanded="true" Icon="raven:folder">` children; [`Searchable`](#search) |
| `TreeTable` (`TreeGrid`) | a `Table` whose rows nest: the `Table` attributes and `<Column>` children, then nested `<Row Cells="a|b" Icon="raven:folder" Expanded="true" HasChildren="true">` children (`<Item>` is the same, `<Cell>` children for texts holding a '\|'), `GuideLines`, `TypeSearch` (default true); sorting sorts the children of each node, the hierarchy stays; [`Searchable`](#search) |
| `Image` | `Source` (path of an image, or an icon of Raven: `raven:search`; an animated GIF or APNG plays), `Tint`, `Stretch` (`Fill Fit Cover None`), `Region` (`u0,v0,u1,v1`), `CornerRadius`, `Animate` (`false`: an animation stays on its first frame until `Rimage_play`), `Loop` (times it plays, `0` for forever; default: what the file says). Its action fires when an animation stops after its last play |
| `Separator` | `Orientation` (`Horizontal` line by default) |
| `MenuBar` | `<Menu>` children; `Native` (`false`: drawn in the window on macOS too, instead of the menu bar of the system) |
| `Menu` | `Text`; children `<MenuItem>`, `<Separator/>` and nested `<Menu>` |
| `MenuItem` | `Text`, `Shortcut`, `Checkable`, `Checked`, `Icon` (an image, or an icon of Raven: `raven:save`) |
| `Viewport` | `Source` (image shown until the application sets a texture), `Stretch`, `FlipY`, `Realtime` |
| `SystemWebView` | `Url` (the address shown), `Source` (an .html file, found next to the document), `Html` (a page given as text) and `BaseUrl` (where its relative addresses are looked for), `OnChanged` (the view shows another address). The page is shown by the web engine of the system (WKWebView on macOS and iOS, WebView2 on Windows) in a view kept over the widget; where there is none, a message takes its place |
| `VideoView` (`Video`, `VideoPlayer`) | `Source` (a video or sound file, found next to the document), `Url` (an address the system streams), `AutoPlay`, `Loop`, `Muted`, `Volume` (0 to 1), `Rate` (1 normal), `Controls` (play / pause, the time, a bar to go anywhere, the sound, over the picture), `Stretch` (as `Image`, `Fit` by default), `OnChanged` (it starts or stops playing, ends or fails). Played by the media framework of the system (AVFoundation, Media Foundation, GStreamer); where there is none, a message takes the place of the picture |
| `Custom` | drawn by the application: `Rcustom_set_paint_callback` |
| `TextEditor` (`TextArea`) | `Text` (or the text inside the element), `Language` (`C`, `C++`, `C#`, `Java`, `JavaScript`, `TypeScript`, `Python`, `Rust`, `Zig`, `GLSL`, `JSON`, `CSS`, `XML`, `HTML`, one declared with `Rlanguage_register`, or `None`), `LineNumbers`, `Wrap`, `ReadOnly`, `Placeholder`, `TabSize`, `TabSpaces`, `Completion` (`false`: proposes words only on Ctrl+Space), `AutoPairs` (`false`: does not close brackets and quotes), `TextSize`, `Font`, `Markdown` (`true`: the same as `Language="Markdown"`: the text stays as typed, styled in place), `SpellCheck`, `SpellLanguage` (as on `TextInput`; only the lines shown are checked), `FindBar` (`false`: no find bar, and Ctrl+F, Ctrl+H, F3 go to the shortcuts of the window), `Search` (the text searched for: its matches are highlighted), `Folding` (`false`: no folding, and Ctrl+Shift+[ / ] go to the shortcuts of the window) |
| `MermaidView` (`Mermaid`) | `Text` (the diagram in the language of Mermaid, or the text inside the element, best in a `<![CDATA[ ]]>` section), `Source` (a .mmd file), `Fit` (`Width`: scaled down to the width, the default; `None`: its own size; `Contain`: scaled to fill), `Zoom` |
| `RichTextEditor` (`RichText`, `RichTextBox`) | `Text` (or the text inside the element) and `Markdown`: the document in Markdown; `Html`, `PlainText`, `Placeholder`, `ReadOnly`, `Toolbar` (`false` hides the toolbar), `MarkdownShortcuts` (`false`: "# ", "- ", `**bold**`... stay as typed), `SpellCheck`, `SpellLanguage`, `TextSize`, `Font`, `OnChanged` |
| `DiffView` (`DiffViewer`) | `LeftSource`, `RightSource` (files compared), `Left`, `Right` (texts, or `<Left>` / `<Right>` elements), `LeftName`, `RightName`, `Patch` (a unified diff, or a `<Patch>` element), `PatchSource`, `Mode` (`Unified`, `Split`), `Context` (lines around each change, `All` or -1 for every line), `IgnoreWhitespace` (`None`, `Trailing`, `All`), `IgnoreCase`, `WordDiff`, `LineNumbers`, `Language` (as `TextEditor`; guessed from the names by default), `OnClicked` (a line or its number was clicked) |
| `FileBrowser` | `Directory`, `Mode` (`Open`, `Save`, `Folder`), `Filter` (`*.png;*.jpg`), `FileName`, `DefaultExtension`, `ShowHidden`, `Multiple`, `Controls` (`false` hides the name, the filter and the buttons), `Places` (`false` hides the list of places) |

A `MenuItem` shortcut works without any `<Shortcut>` element: the window
looks for it in its menus when the keys are pressed.

### Search

`ListView`, `TreeView`, `Table`, `TreeTable`, `TileView` and the panels
`VBox`, `HBox`, `WrapBox` and `ScrollBox` have a search field above their
content with:

| Attribute | |
|---|---|
| `Searchable` | `true`: what is typed in the field filters the rows, the tiles or the children |
| `SearchPlaceholder` | text of the empty field, also its name for a screen reader (default: "Search", translated with `Raven.Search`) |

```xml
<TreeView Searchable="true" SearchPlaceholder="Find a file">...</TreeView>

<HBox><SearchBar For="books" Placeholder="Title, author..."/></HBox>
<Table Name="books">...</Table>
```

Case and accents do not count, and several words must all be there, in any
order and any column. A `SearchBar` does the same from a toolbar: `For` names
what it filters, which needs no `Searchable` of its own, and may be loaded
later. The functions are `Rwidget_set_searchable`, `Rwidget_set_search_text`
and those beside them in `raven_widget.h`.

## Tools

| Tag | Attributes and elements |
|---|---|
| `ColorPicker` | `Color`, `Previous` (the color shown beside it, to compare), `Alpha` (`false`: no opacity), `Popup` (`true`: a swatch that opens the picker), `Compact` (`true`: no code, no numbers), `Numbers` (`RGB` or `HSV`), `Swatches` (`"#FF453A, #0A84FF, white"`), `OnChanged` |
| `Timeline` | `Duration` (seconds), `Time`, `FrameRate` (0: none), `Snapping`, `ViewStart`, `ViewEnd`, `Loop`, `Playing`, `HeaderWidth` (0: fits the names), `TrackHeight` (0: follows the theme), `RulerHeight` (0: follows the theme), `OnChanged`; its look (below): `Preset`, `ClipStyle`, `ClipRadius`, `KeyShape`, `KeySize`, `GridStyle`, `PlayheadColor`, `PlayheadWidth`, and any part with a dot (`Clip.Glow`, `Ruler.Background`). Contains `<Track>` and `<Marker>` elements |
| `<Track>` | `Name`, `Color`, `Height`, `Locked`, `Muted`; `ClipStyle`, `KeyShape`, `KeySize`, `Background` (its lane), `Clip.X`, `Key.X`. Contains `<Clip>` and `<Key>` elements |
| `<Clip>` | `Start`, `Length` or `End`, `Label` (or the text of the element), `Color`, `Selected`; `Style` (`Solid`, `Gradient`, `Tint`, `Outline`) and the properties of the part `Clip` (`Glow`, `BorderColor`, `CornerRadius`, `Foreground`...) |
| `<Key>` | `Time`, `Label`, `Color`; `Shape` and the properties of the part `Key` |
| `<Marker>` | `Time`, `Label`, `Color`: a flag on the ruler; the properties of the part `Marker` |
| `NodeGraph` | `Zoom`, `CenterX`, `CenterY`, `Grid` (`false`: no dots), `Minimap` (`true`: the whole graph, small, in a corner), `Flow` (`Auto`: the pulses along the links run while the pointer is over the graph; `true`: always; `false`: never), `ReadOnly`, `FrameAll` (`true`: starts with every node in view), `OnChanged`; its look (below): `Preset`, `LinkShape`, `LinkWidth`, `LinkGlow`, `PinShape`, `PinSize`, `GridStyle`, `GridSize`, `NodeRadius`, `HeaderStyle`, `HeaderHeight`, and any part with a dot (`Link.Glow`, `Node.ShadowSize`, `Header.Gradient`). Contains `<Node>`, `<Link>`, `<Type>` and `<Group>` elements |
| `<Node>` | `Name` (for the links and `Rnode_graph_find_node`), `Title`, `X`, `Y`, `Color` (of its header), `Selected`; `HeaderStyle`, `HeaderColor`, `HeaderGradient`, `TitleColor`, `Icon` (an image before the title), `Background`, `BorderColor`, `BorderWidth`, `CornerRadius`, `Glow`. Contains `<Input>` and `<Output>` elements, and any widgets: they are shown inside the node (several are stacked) |
| `<Group>` | `Title`, `X`, `Y`, `Width`, `Height`, `Color`: a titled frame behind the nodes; dragged by its title, it takes along what is whole inside it |
| `<Input>`, `<Output>` | `Name`, `Label`, `Type` (free text; pins of different types do not link, a pin without a type links to any); `Shape`, `Size`, `Color`, `Glow`, `LinkShape`, `LinkWidth`, `LinkColor` |
| `<Link>` | `From="node.output"`, `To="node.input"`, after the nodes it links |
| `<Type>` | `Name`, `Color`: the color of the pins of a type and of their links (without it, Raven picks one from the name); `Shape`, `Size`, `Glow`, `LinkShape`, `LinkWidth`, `LinkGlow` |

**Looks.** `Preset` is the look the graph or the timeline starts from:
`Auto` (the theme of the window and its platform), `Modern`, `Blueprint`,
`Blender`, `Neon`. The styles of the theme are laid over it
(`<Style Widget="NodeGraph" Part="Link" Shape="Step"/>`, see
[THEMES.md](THEMES.md#parts-and-states)), then the attributes of the widget,
then those of an item. `Part.Property` names any part and any property:
`Grid.Shape="Lines"`, `Pin.Glow="0.8"`, `Clip.Gradient="#102030"`.

```xml
<NodeGraph Name="graph">
    <Type Name="number" Color="#64D2FF"/>
    <Node Name="noise" Title="Noise" X="40" Y="60" Color="#FF9F0A">
        <Output Name="value" Label="Value" Type="number"/>
        <Slider Value="0.4" Width="150"/>
    </Node>
    <Node Name="blend" Title="Blend" X="320" Y="90">
        <Input Name="a" Label="A" Type="number"/>
    </Node>
    <Link From="noise.value" To="blend.a"/>
</NodeGraph>

<Timeline Duration="12" FrameRate="24">
    <Track Name="Camera" Color="#0A84FF">
        <Clip Start="0" Length="3.5" Label="Wide shot"/>
        <Key Time="6"/>
    </Track>
    <Marker Time="4" Label="Intro"/>
</Timeline>
```

## Markdown

`Markdown="true"` on a `Label` renders its text: headings (`#` to `######`),
**strong**, *emphasis*, ~~struck~~, `code`, links, lists (bulleted, numbered,
nested, with check boxes), quotes, code blocks (colored when they name a
language of the text editor), tables, rules, line breaks and images. Images on
a line of their own use the usual `![description](path)` syntax; `path` can be
relative to the XML file or an `http://` / `https://` URL. Remote images load
asynchronously (requires `curl` on macOS/Linux and WinHTTP on Windows). Inside
an XML element the text may be indented with the document; `<![CDATA[ ... ]]>`
avoids escaping `<` and `&`.

A link `[text](https://...)` opens in the browser of the system;
`[text](action:name)` fires the action `name`; `Rlabel_set_link_callback`
receives them all instead. Bold and italic are drawn from the regular font
unless the application gives real ones (`Rfont_set_variant`).

On a `TextEditor`, the same flag keeps the text as typed and styles it where
it stands (headings larger in color, strong and emphasis in bold and italic,
code and links in their colors).

## Where files are looked for

A relative path written in a document is looked for, in this order:

1. the folder of the XML file, then its subfolders, the closest first
   (8 levels at most; hidden folders and `node_modules` are skipped);
2. the base path, `Rxml_set_base_path` (the first place for a document given
   from memory);
3. the current folder;
4. the folders of the `PATH` environment variable, in their order.

The first place that holds the file wins; a file held in memory
(`Rfile_register_memory`) counts. An absolute path or a URL is used as it is.

The same places give what a document needs without any register call
(auto-loading, on by default):

- **translation tables**: the `*.csv` files whose first column is `key`, as
  `Rlocale_load_csv` would load them;
- **declared tags**: the `*.xml` files whose root is `<Widgets>` or
  `<Widget>`, as `Rxml_register_widgets_from_file` would read them.

Those of `PATH`, of the current folder and of the base path are loaded before
the first document; those of the folder of a file and of its subfolders before
the file is built (and again when it is reloaded, for the files added since).
Each file is loaded once, from the farthest place to the closest, so that the
closest wins when two give the same key or the same tag. Finally, a tag that
still names nothing, `<Card/>`, is looked for as the file `Card.xml`.

```
app/
  main.xml            <VBox><Card Title="@greeting"/></VBox>
  strings.csv         key,en,fr / greeting,Hello,Bonjour
  widgets/cards.xml   <Widgets><Widget Name="Card" ...>...</Widgets>
  icons/logo.png      <Image Source="logo.png"/> finds it here
```

`Rwindow_create_from_xml_file("app/main.xml")` is enough: no
`Rlocale_load_csv`, no `Rxml_register_widgets_from_file`. Those functions
keep working, for files kept anywhere else. `Rxml_set_auto_load(R_FALSE)`, or
the environment variable `RAVEN_AUTO_LOAD=0`, turns auto-loading off; the
places where paths are looked for stay the same.

## Files that are loaded again when they change

A window or a widget created from a file (`Rwindow_create_from_xml_file`,
`Rwidget_create_from_xml_file`), the files it includes, the files of declared
tags (`Rxml_register_widgets_from_file`) and the theme files are watched
while the application runs. When one is saved, the interface follows:

- an element whose attributes changed keeps its widget (its handle, its
  callbacks, its state: scroll, text typed, selection) and receives the new
  values;
- elements are matched by `Name`, else by content, else by position among
  those of the same tag; new ones are built, those that are gone are deleted;
- a widget that manages its own content (`ComboBox`, `Timeline`, `NodeGraph`,
  menus...) is built again when the elements inside it change;
- a file with a mistake changes nothing, and the error is reported.

`Rxml_set_reload_callback` tells after each reload (the place to look widgets
up again with `Rwidget_find`); `Rxml_set_live_reload(R_FALSE)`, or the
environment variable `RAVEN_LIVE_RELOAD=0`, turns the watching off. Documents
given as text (`Rwindow_create_from_xml`) are not files and are not watched.

## Tags made by code

A library or an application can give a tag to a widget it builds itself:

```c
static Rid make_gauge(const char* tag, void* user) { return Rwidget_create(R_WIDGET_CUSTOM); /* + callbacks */ }
static int gauge_attribute(Rid widget, const char* name, const char* value, void* user) {
    if (strcmp(name, "Level") != 0) return R_FALSE;      /* not mine: Raven handles Name, Width, Slot... */
    /* ... */
    return R_TRUE;
}
Rxml_register_tag("Gauge", make_gauge, gauge_attribute, NULL);      /* then: <Gauge Level="0.7" Width="120"/> */
```

`<WebView>` of the optional library `raven_web` is such a tag: see
[WEB.md](WEB.md). (`<SystemWebView>`, the web engine of the system, is a tag
of Raven itself.)

## Declaring tags

A document can declare its own tags. A `<Widget>` names a piece of interface,
with parameters, and is then used like any widget of the library:

```xml
<Widget Name="Field" Label="Name" Hint="" Wide="false">
    <HBox Spacing="8">
        <Label Text="{Label}:" Width="{Wide ? 140 : 90}"/>
        <TextInput Placeholder="{Hint}" Slot.Fill="1"/>
        <Children/>
    </HBox>
</Widget>

<Field Label="Email" Hint="you@example.com" Name="email"/>
<Field Label="Password" Wide="true"><Button Text="Show"/></Field>
```

- The attributes of `<Widget>` other than `Name` are its **parameters**, with
  their default values. It contains exactly one element: what the tag stands for.
- Inside it, `{...}` is computed and replaced by its value. `{{` and `}}`
  write a brace.
- Where the tag is used, the attributes that are parameters give their
  values; the others (`Name`, `Slot.Fill`, `OnClicked`, `Material`...) go to
  the element the tag stands for. The text inside the tag is its `Text`.
- `<Children/>` is replaced by the children given where the tag is used;
  `<Children Name="footer"/>` by those marked `Into="footer"`.
- A declaration is known from the moment it is read until the library shuts
  down, in every document loaded afterwards. Declaring a name again replaces
  it. It cannot take the name of a tag of the library.
- A tag can use the tags declared before it, but not itself.

| Element or attribute | |
|---|---|
| `<Widget Name="..." Param="default" ...>` | declares a tag |
| `<Widgets>` | the root of a file that only holds declarations |
| `<Children/>`, `<Children Name="x"/>` | where the children given to the tag go |
| `Into="x"` | on a child given to a tag: goes to `<Children Name="x"/>` |
| `If="..."` | on any element: kept when the value is true |
| `<If Test="...">` | keeps what it contains when the test is true |
| `<Repeat Count="3" Var="i">` | repeats what it contains; `{i}` is 0, 1, 2 |
| `<ForEach Items="a\|b\|c" Var="x" Index="n" Separator="\|">` | repeats for each text of a list; `{x}` is the text, `{n}` its index |
| `<Include Source="file.xml"/>` | brings in another file: its declarations, and its element if it has one |

Expressions: numbers, texts between single quotes, parameters and variables;
`+ - * / %` (`+` joins texts), `== != < <= > >=`, `&& || !`, `a ? b : c`,
parentheses; `min(a, b)`, `max(a, b)`, `round`, `floor`, `ceil`, `abs`,
`len(text)`, `upper`, `lower`, `empty(text)`, `default(value, fallback)`;
`{Instance}` is a number that differs for each use of a tag (to build unique
names). False is `false`, `0` and the empty text. `{...}` is only
computed inside a `<Widget>`, a `<Repeat>` or a `<ForEach>`: elsewhere braces
are ordinary characters.

From C: `Rxml_register_widgets(text, size)` and
`Rxml_register_widgets_from_file(path)` read declarations ahead of the
documents that use them; `Rxml_get_registered_widget_name` lists them.
`examples/components` shows all of this.

## Documents and tools

`Rxml_document_parse` reads a text into a tree of nodes that can be changed,
written back (`Rxml_document_to_string`, comments kept) and built
(`Rxml_document_create_widget`, `Rxml_document_create_window`). A widget built
from a document knows its node (`Rwidget_get_xml_node`) and a node its widget
(`Rxml_node_get_widget`). `Rxml_get_tag_name`, `Rxml_get_attribute_count` and
`Rxml_get_attribute_info` list the tags of the library and, for each, its
attributes with the kind of value they take: the tables of this page as data.
The designer (`raven_designer`) is built on these functions.

## A complete example

`examples/editor/editor.xml` is a full editor layout: menu bar, tool bar,
nested splitters, tree, tabs with a viewport and a custom widget, a property
grid and a log.
