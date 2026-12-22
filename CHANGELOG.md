# Changelog

What changed for programs that use Raven. Each pull request that changes the
API, or something a user sees, adds a line under **Unreleased**; a release
renames that section to its version and date, and its notes are written from it.

`### Breaking` names, in backquotes, every function, enum value and structure
that a program may have to be changed for: `tools/check_api.py` compares the
headers with those of the last release, and fails on a break that is not there.
See [the stability of the API](docs/API_STABILITY.md).

## Unreleased

### Added

- NodeGraph: groups around nodes (`Rnode_graph_add_group`, `<Group>`) and a
  minimap (`Rnode_graph_set_minimap`, `Minimap="true"`).
- TextEditor: regular expressions in the search (`R_SEARCH_REGEX`,
  `Rtext_editor_get_search_error`); XML and HTML fold by their elements.
- Label: a floating copy button on Markdown code blocks
  (`Rlabel_set_code_copy`, `CodeCopy`) (#329), and the address of a hovered
  Markdown link in the tooltip (#330).
- Mobile: the answers of requests made before Android restarted the
  application (`Rdevice_set_restored_callback`) (#301).
- The `web_browser` example.

### Fixed

- Widgets let go of a drag when the release of the button is lost (#323).
- A font size beyond the range of a float is refused (#324, #325).
- Vulkan: a swapchain is destroyed only after its presentations (#328).
- Web: a click in a window that has not drawn yet lands where it was made (#334).
- Windows: a click in the window takes the keyboard back from a WebView2 page.

## 0.3.1 - 2026-12-10

And before: see the [releases](https://github.com/oscar-soirey/Raven/releases).
