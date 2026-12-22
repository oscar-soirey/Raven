# The stability of the API

What a program can count on when it moves to a newer Raven. The API is the
headers of `include/`, and the bindings generated from them; `src/` is not.

## Versions

| | Before 1.0 | From 1.0 |
|---|---|---|
| Patch (0.3.**1**) | nothing breaks | nothing breaks |
| Minor (0.**4**.0) | may break, each break listed in the [changelog](../CHANGELOG.md) | only adds; may deprecate |
| Major (**2**.0.0) | | may remove what was deprecated |

**Breaking** is: a function or a callback type removed, or with other types;
an enum value removed or renumbered; a structure whose fields are removed,
moved or of another type, or one without a size that grows. **Not breaking**: a
new function, a new enum value (give a `switch` a `default`), another name for
a parameter, the look of a widget, the text of an error.

## Deprecating a name

1. The new name is added, and the old one keeps working: it calls the new one.
2. The comment of the old one starts with `@deprecated` and says what to use
   instead. The generated bindings carry it.
3. The changelog names both under `### Deprecated`.
4. The old name stays for at least one minor version before 1.0, and until the
   next major version from 1.0. Its removal is listed under `### Breaking`.

Deprecated today: `Rtheme_apply` and `RTheme` (use `Rlook_set` and `RLook`).

## Checking

```
python3 tools/check_api.py             # against the last release
python3 tools/check_api.py v0.3.1 --added
```

CI runs it on each pull request. A break that is meant is accepted once the
changelog names it.
