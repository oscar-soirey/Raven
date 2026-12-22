# Looks and themes

How a widget is drawn comes from two layers:

- a **look**: the shapes of the controls, how they show their states, how
  they move, and the colors, sizes and font that go with them. Raven has its
  own (flat, glass, high contrast) and looks that imitate the platforms
  (Windows 11, macOS, GNOME). One look for the application: `Rlook_set`.
- a **theme**, laid over the look: about forty **colors** (roles, not
  widgets: "accent", "panel", "text"...), twenty **metrics** (font size,
  corner radius, height of a control...), a **material** (solid or one of the
  three kinds of glass), a **font**, the colors of **code**, and **styles**:
  values for one type of widget, for a class, or for both; for a **part** of
  a widget (the thumb of a slider) in some **states** (hovered, pressed...).

The rest of this page is how to choose a look and how to write themes.
`examples/themes` shows all of it, and its files can be edited while it runs.
A theme can also be a [style sheet](#style-sheets), with the syntax of CSS
(`examples/style_sheets`), and the library comes with
[five of them](#ready-made-style-sheets).

![The themes example](images/themes.png)

*`examples/themes`: the theme `ocean.xml` for the application, a card that
keeps the theme `paper.xml`, another one in dark glass; on the right, a
Markdown label and a Markdown editor.*

## Looks

```c
Rlook_set(R_LOOK_WINDOWS_LIGHT);   /* Windows 11, light                           */
Rlook_set(R_LOOK_NATIVE_DARK);     /* the look of the platform the program runs on */
RLook look = Rlook_get();
```

| Look | |
|---|---|
| `R_LOOK_RAVEN_DARK`, `R_LOOK_RAVEN_LIGHT` | Raven, flat and dense, for tools. The look at start |
| `R_LOOK_RAVEN_GLASS_DARK`, `R_LOOK_RAVEN_GLASS_LIGHT` | Raven in glass: translucent capsules that refract what is behind them |
| `R_LOOK_RAVEN_HIGH_CONTRAST_DARK`, `..._LIGHT` | black and white, thick borders, larger text (`Raccessibility_set_high_contrast`) |
| `R_LOOK_WINDOWS_DARK`, `R_LOOK_WINDOWS_LIGHT` | Windows 11 (Fluent) |
| `R_LOOK_MACOS_DARK`, `R_LOOK_MACOS_LIGHT` | macOS Sequoia (Aqua) |
| `R_LOOK_MACOS_GLASS_DARK`, `R_LOOK_MACOS_GLASS_LIGHT` | macOS 26 Tahoe (Liquid Glass) |
| `R_LOOK_GNOME_DARK`, `R_LOOK_GNOME_LIGHT` | GNOME (libadwaita), the desktop of most Linux distributions |
| `R_LOOK_NATIVE_DARK`, `R_LOOK_NATIVE_LIGHT` | Windows on Windows, macOS on macOS (macOS Glass from macOS 26 on), GNOME on Linux and the other systems |

The look of Windows imitates WinUI closely, without using it: the controls
of Windows 11 (buttons with their darker bottom edge, check boxes, radio
buttons, switches, fields with their line of the accent, combo boxes, number
boxes with their buttons, sliders, thin progress bars, scrollbars that widen
under the pointer, menus and flyouts, tabs, lists and trees with the pill of
the selection, tooltips, expanders, the buttons of the title bar), their
colors and sizes, and motion without bounce. On Windows it also takes from
the system:

- the **accent color** the user chose (its shades, as Windows 11 uses them),
- the **font**, Segoe UI, and the icons of Segoe Fluent Icons (Segoe MDL2
  Assets on Windows 10) for the chevrons, check marks and window buttons,
- **reduced motion**, when animations are turned off in the settings.

(The font and the accent come from the system the program runs on only: the
look of Windows shown on a Mac keeps the font of Raven and its own blue.)

The look of **macOS** imitates AppKit (Sequoia): white push buttons with a
hairline and a little shadow, the default button in the accent, small check
boxes and radio buttons, `NSSwitch`, fields with a ring of the accent around
them, pop-up buttons with their two arrows on a square of the accent,
steppers, segmented controls for the tabs, tables whose selection is the
accent, menus whose entry under the pointer is the accent, overlay
scrollbars, disclosure triangles, the traffic lights on the left of the
title bar. Nothing changes under the pointer, as on the Mac. On macOS it
takes the accent color of the System Settings, San Francisco, and reduced
motion.

The look of **macOS Glass** is the one of macOS 26 (Tahoe), with Liquid
Glass. The controls are those of macOS, larger (24 high) and rounder, without
the lines of Aqua: push buttons on a soft shadow, the default button a plain
accent, fields as round as the buttons, a capsule for the segmented control
of the tabs, rows of lists and of menus with rounder corners. Glass is where
the system puts it, on what floats above the content: header bars and the
buttons on them (capsules of glass, the primary one tinted with the accent),
menus, drop-down lists, tooltips and sheets. The knobs of sliders and
switches are white capsules that turn into a lens of clear glass while they
are held. The content itself (fields, lists, text, the buttons of a form)
stays opaque, as Apple asks. `R_LOOK_NATIVE_...` gives it on macOS 26 and
later, and the look of Sequoia before. Its names in theme files:
`MacOSGlassDark`, `MacOSGlassLight` (and `Tahoe`, `LiquidGlass`).

The sizes are measured on the system (Apple publishes none but the corners
of windows): a theme file can correct any of them (`<Metrics CornerRadius="10"/>`).

The look of **GNOME** imitates libadwaita: flat rounded controls of the color
of the text seen through, the suggested action in the accent, entries with
a ring of the accent inside them, round check boxes and switches,
`AdwToggleGroup` for the tabs, boxed lists, popover menus with large
corners, round window buttons on a grey header bar. On Linux it takes the
accent color of GNOME 47 and later (`accent-color`), the font of the desktop
and its size (`font-name`, found with fontconfig), and "Reduce Animation".
It needs no library: these settings are read with `gsettings` and
`fc-match` when they are there.

The looks of the platforms are opaque, but for the glass macOS Glass draws
where macOS puts it: the materials belong to the looks of Raven.
`Rtheme_set_material` and `Material="..."` in a theme file are ignored there
(with a warning); a material given to one widget (`Rwidget_set_material`,
`Material=` in the interface) is still honored.

`Rtheme_apply(R_THEME_DARK)` and the other `R_THEME_...` of Raven 0.2 still
work: they are the looks of Raven (`R_THEME_DARK` is `R_LOOK_RAVEN_DARK`).
They replace the theme file in use; `Rlook_set` keeps it (see below).

## From C

```c
Rlook_set(R_LOOK_RAVEN_DARK);                              /* a look                                    */
Rtheme_set_accent(0.13f, 0.83f, 0.93f);                    /* the accent and every shade that follows   */
Rtheme_set_color(R_COLOR_PANEL, 0.07f, 0.10f, 0.17f, 1);   /* one color                                 */
Rtheme_set_metric(R_METRIC_CORNER_RADIUS, 10);             /* one metric                                */
Rtheme_set_material(R_MATERIAL_FROSTED_GLASS);             /* what surfaces are made of                 */
```

`Rtheme_set_accent` derives the hovered and pressed shades, the focus
outline, the selection and the links from one color. `Rtheme_set_dark`
tells whether the theme is a dark one (it decides the tint of glass, the
default colors of code and the wallpaper of the glass themes).

For one widget and what it contains: `Rwidget_set_color`,
`Rwidget_set_metric`, `Rwidget_set_material`, or in XML `Color.Accent="#F00"`,
`Metric.CornerRadius="4"`, `Material="Glass"`.

## Styles and classes

A style gives values to the widgets of a type, of a class, or of both:

```c
Rtheme_set_style_metric("Button", NULL, R_METRIC_CORNER_RADIUS, 16);          /* every button         */
Rtheme_set_style_color(NULL, "danger", R_COLOR_ACCENT, 0.98f, 0.44f, 0.52f, 1); /* the class "danger" */
Rtheme_set_style_color("Label", "eyebrow", R_COLOR_TEXT, 0.13f, 0.83f, 0.93f, 1);
Rtheme_set_style_material(NULL, "card", R_MATERIAL_TINTED_GLASS);
```

A widget has any number of classes, separated by spaces: `Class="card
danger"` in XML, `Rwidget_set_class`, `Rwidget_add_class`,
`Rwidget_remove_class`, `Rwidget_has_class` in C. Changing the classes of a
widget changes its look at once, which makes them a simple way to show a
state (`Rwidget_add_class(field, "invalid")`).

When several styles give the same value to a widget, a style with a type and
a class wins over one with a class, which wins over one with a type; between
equals, the last one set wins. What was given to the widget itself
(`Rwidget_set_color`, `Color.*`) wins over every style.

Colors and metrics are inherited by what a widget contains only when they
are set on the widget (`Rwidget_set_color`); a style applies to the widgets
it names, not to their children, except the color of text, which every
widget takes from the nearest ancestor that has one.

## Theme files

```xml
<Theme Name="Ocean" Look="RavenDark" Accent="#22D3EE" CornerRadius="10">
    <Colors Window="#0B1220" Panel="#111A2C" Text="#DCE7F5" Separator="#FFFFFF1A"/>
    <Metrics ControlHeight="32" Spacing="8"/>
    <Glass Frost="0.8" Refraction="1.2" Saturation="1.1" Rim="1" Shadow="1"/>
    <Syntax Keyword="#7DD3FC" String="#86EFAC" Comment="#64748B" Heading="#22D3EE"/>

    <Style Widget="Button" CornerRadius="16"/>
    <Style Class="danger" Accent="#FB7185" AccentHovered="#FDA4AF" AccentPressed="#E11D48"/>
    <Style Class="card" Panel="#1B2742" CornerRadius="18" Material="Solid"/>
    <Style Widget="Label" Class="eyebrow" Text="#22D3EE" FontSize="12"/>
</Theme>
```

| On `<Theme>` | |
|---|---|
| `Name` | the name the theme is kept under (default: the name of the file) |
| `Look` | the look it starts from, and imposes: `RavenDark`, `RavenLight`, `RavenGlassDark`, `RavenGlassLight`, `RavenHighContrastDark`, `RavenHighContrastLight`, `WindowsDark`, `WindowsLight`, `MacOSDark`, `MacOSLight`, `MacOSGlassDark`, `MacOSGlassLight`, `GnomeDark`, `GnomeLight`, `NativeDark`, `NativeLight` (the names of Raven 0.2 work too: `Dark`, `GlassLight`...). Without `Look` (nor `Base`), the theme is laid over the look in use and **follows it**: `Rlook_set` reads it again over the new look |
| `Base` | the theme it starts from: a theme loaded before, or a look by its old name (`Dark`, `Light`, `GlassDark`, `GlassLight`). Kept for Raven 0.2; `Look` is the new name |
| `Motion` | `Springy` (Raven: things bounce and squash) or `Smooth` (the platforms: short transitions that settle at once). Each look has its own |
| `Accent` | the accent color, and the shades derived from it |
| `Material` | `Solid`, `Glass`, `FrostedGlass`, `TintedGlass` |
| `Dark` | `true` / `false`, when the base does not say it right |
| `Font` | a font file, relative to the theme file |
| `Wallpaper` | what is behind the content of the windows (what glass refracts): an image file, `Dark` or `Light` (the soft ones of the glass themes), colors to blend (`"#1E3A8A,#7C3AED,#0F766E"`), or `None` |
| any color or metric | `Panel="#111A2C"`, `CornerRadius="10"`: the same as inside `<Colors>` and `<Metrics>` |

| Element | |
|---|---|
| `<Colors>` | one attribute per role: `Window Panel Border Text TextDisabled TextPlaceholder Accent AccentHovered AccentPressed AccentText Control ControlHovered ControlPressed ControlBorder Input Focus Selection RowHovered Track Handle HandleHovered Separator Header HeaderHovered TabActive Popup PopupBorder Shadow Tooltip TooltipText Switch Success Warning Danger Link Code SearchMatch SearchCurrent Spelling DiffAdded DiffRemoved DiffAddedWord DiffRemovedWord` |
| `<Metrics>` | `FontSize CornerRadius BorderWidth ControlHeight PaddingX PaddingY Spacing ScrollbarSize RowHeight Indent SplitterSize CheckSize SliderHandleSize PopupRadius BlurRadius` |
| `<Glass>` | `Frost Refraction Saturation Rim Shadow`: multipliers of what the glass of the theme does (1 = as designed, 0 = none) |
| `<Syntax>` | colors of code in the text editor: `Comment String Number Keyword Type Function Tag Attribute Punctuation Directive Heading Strong Emphasis Link` |
| `<Style Widget="..." Class="..." Part="..." State="...">` | colors, metrics and `Material` for the widgets of that type and / or class; properties of a part of them, in some states (below) |

## Parts and states

A style can reach a part of a widget, in some states, and give it
properties. It is how a theme changes the look of a control without code:

```xml
<Theme Name="Tweaks" Accent="#E8590C">
    <!-- buttons of the class "danger": red, white text, darker when pressed -->
    <Style Widget="Button" Class="danger" Background="#C42B1C" Foreground="#FFFFFF"/>
    <Style Widget="Button" Class="danger" State="Pressed" Background="#A12317"/>
    <!-- the core of the thumb of the sliders grows under the pointer -->
    <Style Widget="Slider" Part="Knob" State="Hovered" Size="16"/>
    <!-- switches that are on: green -->
    <Style Widget="Checkbox" Part="Track" State="Checked" Background="#2F9E44" BorderColor="#2F9E44"/>
    <!-- the pill of the selected rows, everywhere -->
    <Style Part="Indicator" Background="#2F9E44"/>
</Theme>
```

| Property | |
|---|---|
| `Background` | the color it is filled with (`None`: nothing) |
| `Foreground` (or `Text`) | its text, marks and glyphs |
| `BorderColor`, `BorderWidth` | its outline |
| `BorderTopColor`, `BorderBottomColor`, `BorderBottomWidth` | its top and bottom edges, when they differ (the controls of Windows have a darker bottom edge; a focused field, a thicker line of the accent) |
| `CornerRadius` | its corners |
| `Size` | the size of a part that has one of its own: a knob, a dot, a pill |
| `Opacity` | 0..1 |
| `ShadowColor`, `ShadowSize` | the shadow it drops (popups, `Border`: the `Shadow` of the element comes before `ShadowSize`) |
| `Shape` | the form of a part that can take several: `Circle`, `Ring`, `Square`, `Diamond`, `Triangle`, `Arrow` (pins, keys), `Bezier`, `Straight`, `Step`, `Angled` (links), `Dots`, `Lines`, `Cross` (grids), `Solid`, `Gradient`, `Stripe`, `Tint`, `Outline` (headers of nodes, clips), `None` |
| `Glow` | light of its color around it, 0..1 (`Label`, `Border`, and the pins, links, nodes, clips and keys of node graphs and timelines) |
| `Gradient` | the color it fades to (a header of a node, a clip of the `Gradient` form) |

| `Part` | of | |
|---|---|---|
| (none) | every widget | the widget itself |
| `Box`, `Mark` | Checkbox | a check box and its check mark |
| `Radio`, `Dot` | Checkbox (`Style="Radio"`) | a radio button and its dot |
| `Track`, `Knob` | Checkbox (`Style="Switch"`) | a switch and its knob |
| `Track`, `Fill`, `Thumb`, `Knob` | Slider | the rail, what fills it, the thumb, its core (Windows) |
| `Track`, `Fill` | ProgressBar | |
| `Arrow` | ComboBox, SpinBox, TreeView, Expander | the chevrons, and the buttons of a spin box |
| `Popup`, `Item`, `Indicator` | ComboBox, Menu, MenuBar, ListView, TreeView | the flyout, its rows, the pill of the selected one |
| `Tab`, `Indicator`, `Header` | TabView | the tabs, the pill of the active one, the bar |
| `Header` | Expander | its header |
| `Scrollbar`, `ScrollThumb` | everything that scrolls | |
| `Tooltip` | every widget | its tooltip |
| `CaptionButton`, `CloseButton` | HeaderBar | the buttons of the window |
| `Focus` | every widget | the ring of the keyboard focus |
| `Grid`, `Node`, `Header`, `Pin`, `Link`, `Indicator` | NodeGraph | the grid of the canvas, a node, its header, a pin, a link, the badge of a node (the widget itself: the canvas) |
| `Ruler`, `Header`, `Track`, `Grid`, `Clip`, `Key`, `Marker`, `Playhead` | Timeline | the ruler, the column of the names of the tracks, a track (`Background`: every other one; `BorderColor`: the line under it), the lines of time, a clip, a key, a marker, the playhead |

The NodeGraph and the Timeline start from a look of their own (`Preset`:
`Auto`, which follows the theme, `Modern`, `Blueprint`, `Blender`, `Neon`);
the styles are laid over it, then their attributes (`Link.Shape="Step"`),
then what is given to one of their items (raven_tools.h). Nodes, links,
clips and keys take the states `Hovered` and `Selected`.

`State` lists states that must all hold: `Hovered`, `Pressed`, `Focused`,
`Disabled`, `Checked` (a check box, a switch, a radio button that is on),
`Selected` (a row, a tab), `Open` (a combo box, an expander, a menu), and
the styles of a button: `Primary`, `Flat`.

The look gives each part its values in each state; the styles that match are
laid over them, from the least specific to the most specific: a type counts
1, a class or a state counts 2 (as in CSS); between equals, the last one
written wins. Hovered and pressed are eased: a color given to `Hovered`
fades in as the ones of the look do.

Without `Part` nor `State`, a style also gives colors and metrics to the
widgets it names (`Accent`, `CornerRadius`...: the metrics keep their
meaning); with a `Part` or a `State`, it only gives properties.

Parts and states are read from theme files; in C, a theme can be given as a
text (`Rtheme_load_from_memory`).

A mistake in a file (an unknown role, a color that is not one) is reported
with its line and the rest of the file is used.

```c
const char* name = Rtheme_load("themes/ocean.xml");   /* "Ocean": kept under its name, not applied   */
Rtheme_use("Ocean");                                   /* the theme of the application                */
Rtheme_save("my-theme.xml", "Mine");                   /* the theme in use, with what was changed     */
```

`Rtheme_get_count` and `Rtheme_get_name_at` list the themes, the six
built-in ones of Raven 0.2 included. `Rtheme_use` also takes the name of a
look (`"WindowsDark"`), which then replaces the theme in use.

## Style sheets

A theme can be written with the syntax of CSS instead of XML. It is the same
theme (the same roles, metrics, parts and states, the same functions to load
it), with two things more: variables, and rules that depend on what a widget
is in.

```css
/* harbor.css */
:root {
    name: "Harbor";
    look: raven-dark;
    --deep: hsl(218 42% 15%);
    --coral: #FF7A59;

    accent: var(--coral);
    window: #0E1726;
    panel: var(--deep);
    border-radius: 8px;
}

.card { background: var(--deep); border: 1px solid #FFFFFF17; border-radius: 14px; }
.card:hover { border-color: var(--coral); }
.danger { accent-color: #E5486B; }

.sidebar ListView { background: transparent; border-width: 0; }
.toolbar > Button { border-radius: 15px; }
Slider:hover::part(thumb) { background: #FFFFFF; }
#volume { accent-color: #4FC3F7; }
```

```c
Rtheme_load("harbor.css");  Rtheme_use("Harbor");      /* or Theme="harbor.css" in XML */
```

![One interface in the five ready-made style sheets, and in one of its own](images/style_sheets.png)

*`examples/style_sheets`: one interface in the five ready-made style sheets,
and in `harbor.css`.*

`Rtheme_load` and `Rtheme_load_from_memory` tell the two formats apart by
the first character: `<` begins XML, anything else is a style sheet (a file
named `.xml` is always XML). Sheets are watched like the other files. A
mistake is reported with its line and only what is wrong is left out: a
declaration, or one selector of a list.

### Selectors

| | |
|---|---|
| `Button` | the widgets of a type, by the names of the XML tags |
| `.card`, `.card.wide` | a class, several classes (all of them) |
| `#save` | the widget of that `Name` |
| `*` | every widget |
| `:hover` `:active` (`:pressed`) `:focus` `:disabled` `:checked` `:selected` `:open` `:primary` `:flat` | the [states](#parts-and-states); several must all hold |
| `::part(thumb)` | a part of the widget, by the names of the table above, in lower case with dashes: `scroll-thumb`, `caption-button` |
| `.sidebar Button` | a button anywhere inside a widget of the class `sidebar` |
| `.toolbar > Button` | a button right under it (mind the `HBox` in between: `.toolbar > HBox > Button`) |
| `Label, .title` | either |

The most specific rule wins, as in CSS: names count first, then classes and
states, then types, those of the ancestors included; between equals, the last
one written. What was given to the widget itself wins over every rule.

A state or a part is read on the last element only (`.card:hover Label` is
refused), and there is no `+`, `~`, `[attribute]` nor `:not()`. A menu, a
drop-down list or a tooltip is not inside the widget that opens it: it takes
the theme of that widget, but the rules about ancestors do not reach it.

### Values

- Colors: `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`, `rgb()`, `rgba()`, `hsl()`,
  `hsla()` (with commas or spaces), `transparent`, and the few names Raven
  knows (`white`, `black`, `gray`, `red`...: its own shades).
- Numbers: `8` or `8px`, in logical units. No other unit; `%` for `opacity`,
  `glow` and `glass-...`.
- Variables: `--name: value;` in `:root`, anywhere in the file, then
  `var(--name)` or `var(--name, fallback)`. They are only read in `:root`.

### Properties

| In a rule | |
|---|---|
| `background`, `background-color` | what the widget is filled with, whichever role it takes it from (`Input` for a list, `Panel` for a `Border`, the part itself for a button). Containers that draw nothing (`VBox`, `Label`...) have none |
| `color` | its text, and the text of what it contains |
| `border: 1px solid #FFF`, `border-color`, `border-width` | its outline (`solid` only; `none`) |
| `border-top-color`, `border-bottom-color`, `border-bottom-width` | those edges |
| `border-radius` | its corners |
| `box-shadow: 0 4px 12px #0008` | the blur and the color of its shadow; the offsets are not used, Raven places the shadow itself. `none` |
| `opacity` | 0..1, or a percentage |
| `outline-color` | the ring of the keyboard focus |
| `accent-color` | the accent, with the shades that follow from it (hovered, pressed, text on it, switch) |
| `font-size` | the size of the text |
| `material` | `solid`, `glass`, `frosted-glass`, `tinted-glass` |
| `size`, `shape`, `glow`, `gradient` | the other [properties of parts](#parts-and-states) |
| any role or metric, with dashes | `panel`, `control-hovered`, `row-hovered`, `control-height`, `padding-x`... as in `<Style>` |

With a state or a part, only what a part has: `background`, `color`,
`border-...`, `border-radius`, `box-shadow`, `opacity`, `size`, `shape`,
`glow`, `gradient`.

`Button { background: ... }` also reaches the primary buttons. To change the
others only, give the roles they are painted with: `Button { control: ...;
control-hovered: ... }`.

| In `:root` | |
|---|---|
| `name` | the name of the theme (default: the name of the file) |
| `look`, `base` | what it starts from: `raven-dark`, `windows-light`... Without them, the theme follows the look in use |
| `color-scheme` | `dark` or `light`, when the look does not say it right |
| `accent` (`accent-color`) | the accent and its shades |
| `background`, `color`, `border-color`, `outline-color` | the roles `window`, `text`, `border`, `focus` |
| any role or metric, with dashes | `panel`, `tab-active`, `font-size`, `border-radius`, `control-height`, `glass-frost`... |
| `syntax-keyword`, `syntax-string`... | the colors of code |
| `material`, `motion` | `frosted-glass`...; `springy` or `smooth` |
| `font`, `font-family` | a font file, `url("fonts/Inter.ttf")`, or `monospace` (the theme of the application only) |
| `wallpaper` | as in XML |

There are no layout properties (`margin`, `width`, `display`...): what is
where stays in the interface. At-rules (`@media`), nested rules and
`!important` are not read either. Each of these is reported.

### Ready-made style sheets

Five sheets come with the library, for a whole application or for a part of
it. They are used by their names:

```c
Rtheme_use("Graphite");
```

```xml
<Window Theme="Vellum"> ... <Border Theme="Phosphor"> ... </Border> </Window>
```

| Name | |
|---|---|
| `Graphite` | dark and dense, thin lines, almost square: editors, consoles, inspectors |
| `Atelier` | white panels on a gray canvas, fields without outlines: drawing and layout |
| `Lounge` | a deep colored sidebar, a white page, round and roomy: conversations |
| `Phosphor` | green lines on black, in a fixed-width font: terminals, monitoring |
| `Vellum` | warm paper, large text, hardly any line: notes, reading |

They know the same classes, so that an interface that uses them can go from
one to the other: `window` (the ground of a part of a window that has a theme
of its own), `sidebar`, `toolbar`, `card` (on a `Border`), `title`, `muted`
(on a `Label`), `danger` (on a `Button`).

`Rtheme_get_style_sheet_count` and `Rtheme_get_style_sheet_name` list them.
Their sources are in `src/widget/sheets`, a good start for a sheet of your
own; a theme loaded under the same name takes the place of the one of the
library. After changing one, `python3 tools/embed_sheets.py` puts it into the
library.

### Selectors in XML

An XML theme can use the same selectors, and `accent-color`:

```xml
<Style Selector=".toolbar > HBox > Button:hover" Background="#FFFFFF14"/>
<Style Selector="#delete" AccentColor="#E5486B"/>
```

`Rtheme_save` writes XML, whatever the theme was read from: the rules of a
sheet are kept as `Selector`, its variables as their values. The theme editor
opens and writes XML themes only.

## A theme for a part of the window

```xml
<Border Theme="Paper" Padding="18"> ... </Border>        <!-- a theme by name          -->
<Border Theme="themes/paper.xml"> ... </Border>          <!-- or straight from a file  -->
```

`Rwidget_set_theme(widget, "Paper")` does the same from C. The widget and
everything inside it use that theme, whatever the theme of the application
becomes; popups and menus opened from there wear it too. The island of a
window uses this: it is always dark, as the notch of a phone is, unless it
is told `Theme="Default"`.

## A theme for one window

```xml
<Window Theme="Ocean" ...>                                <!-- or Theme="themes/ocean.xml" -->
```

`Rwindow_set_theme(window, "Ocean")` does the same from C (`NULL`: the
theme of the application again; `Rwindow_get_theme` and
`Rwindow_has_own_theme` tell which one it wears). Everything the window
shows wears it: its content, its island, its menus, lists, tooltips and
dialogs, its background and the material the system puts behind it. The
other windows keep the theme of the application: `<Window Theme>` no longer
changes it (it used to call `Rtheme_use`). A widget given a theme
of its own keeps it, and the theme of the application can still change:
the window keeps its own. To change the theme of the whole application,
`Rtheme_use`.

## Files that are loaded again when they change

Theme files, like the interface files, are watched while the application
runs: save the file and every widget that uses the theme follows.
`Rxml_set_live_reload(R_FALSE)` (or the environment variable
`RAVEN_LIVE_RELOAD=0`) turns it off for a shipped application;
`Rxml_set_reload_callback` tells when a file was loaded again, and
`Rxml_check_files()` checks now instead of at the next tick (five times a
second). A file with a mistake changes nothing.

## The theme editor

`raven_theme_editor [theme.xml]` (built with the tools, `tools/theme_editor/`)
makes theme files by looking at them. On the left, everything a theme holds;
on the right, a preview built of real widgets (controls, an application, code,
lists, a dialog) drawn with the theme as it is being made, and alive: hover,
type and drag in it.

- **Theme**: the name, the look it starts from, dark or light, the material,
  the motion, the accent (with swatches), the font and the wallpaper. *Generate
  the palette* works out the 43 colors and the syntax colors from the accent:
  surfaces tinted with its hue (*Tint*), as far apart as *Depth* says, text
  that reads, matching states and status colors. *Surprise me* tries another
  accent.
- **Colors**, **Sizes**, **Code**: each color role, metric, glass multiplier
  and syntax color, with the value the look gives shown until one is set, and
  `×` to go back to it. A filter finds a color by name or use.
- **Styles**: the `<Style>` rules, typed as in the file, with *Add a rule* for
  the common ones; a mistake shows under the text and the preview keeps the
  last good theme.
- **Check**: the contrast of the pairs of colors people read (text on the
  window, on buttons, on the accent, selected rows, tooltips, links...),
  measured as WCAG 2 does: AA, AAA, low or failing. *Fix* changes the
  lightness of the color in front as little as it takes; *Fix every pair*
  does it everywhere but on the accent, which stays as chosen.
- **XML**: the file as it will be saved, which can be edited by hand and
  applied. *Copy as C* gives the theme as a C string with the two calls that
  load and use it, for an application that ships no theme file.

*Saved version*, above the preview, shows the theme as it was last opened or
saved, to compare with the changes.

Undo and redo cover every change (`Ctrl+Z`, `Ctrl+Y`); `F7` opens the preview
in a window of its own, with the wallpaper of the theme; *File > New from a
look* starts again from any look; *Open* reads any theme file, the ones of
`examples/themes` included. Behind the preview, *Behind* shows the window
color, a gradient (what glass shows best) or a checkerboard.

It works with the public API only: the theme being edited is written as a
file, loaded with `Rtheme_load_from_memory` under a name of its own and given
to the preview with `Rwidget_set_theme`; loading it again under the same name
changes it in place, so the preview follows while the editor keeps its own
look. What a theme inherits from its look is read from a theme that names only
the look, with `Rwidget_get_color` and `Rwidget_get_metric`.

## What a widget author needs to know

Widgets read the theme through `rvn_widget_color(widget, role)` and
`rvn_widget_metric(widget, metric)`: what was set on the widget, else what
the styles of its theme give it, else its theme (its own, the one of an
ancestor, or the one of the application). The match of the styles for a
widget is computed once and kept until the styles or its classes change; when
a theme in memory has selectors about names or ancestors, also until its name,
its parent, or the classes or the name of an ancestor change
(`rvn_widget_classes_changed` and the functions next to it). Without such a
selector nothing walks the tree.
From outside the library, `Rwidget_get_color` and `Rwidget_get_metric` give
the same answer to custom widgets.

A widget is drawn in parts (`src/widget/look.c`). For each part and its
states, it asks `rvn_part_look` (or `rvn_part_look_eased`, which blends the
states with the springs of the widget) for a `rvn_part_look_t`: a function of
the widget gives the base of its look (from the colors and metrics of the
theme, and from `rvn_widget_family`: the shapes of Raven or of Windows),
then the styles of the theme for that part are laid over it.
`rvn_paint_part` draws the result. `src/widgets/common.c` holds the colors of
Fluent that are not color roles (`rvn_fluent`) and the looks the widgets of
Windows share (buttons, fields, flyouts, rows); `src/widgets/platform_looks.c`
those of macOS and GNOME, and the `rvn_platform_...` functions that pick the
one of the platform of a widget.
