#!/usr/bin/env python3
"""What changed in the C API since a release, and whether it breaks programs.

    python tools/check_api.py v0.3.1            # the headers against those of a tag
    python tools/check_api.py                   # against the last tag v*
    python tools/check_api.py v0.3.1 --added    # the additions too

Breaking, so reported: a function removed or with another signature, an enum
value removed or with another number, a structure whose fields were removed,
moved or changed of type, or that grew without a size as its first field (a
program built before gives, or reads, the shorter one).

A break that is meant is written in CHANGELOG.md, above the section of that
release, under "### Breaking", with the name in backquotes (`Rfoo_bar`): it
is then listed, but no longer an error. Exits with 1 when there is one that is not.
"""
import argparse
import io
import os
import re
import subprocess
import sys
import tarfile
import tempfile

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "bindgen"))
import cparse  # noqa: E402


def git(*args):
    return subprocess.run(["git", "-C", ROOT, *args], capture_output=True, check=True).stdout


def headers_of(tag, folder):
    """The API of the headers of a tag."""
    with tarfile.open(fileobj=io.BytesIO(git("archive", tag, "include"))) as tar:
        tar.extractall(folder, filter="data") if hasattr(tarfile, "data_filter") else tar.extractall(folder)
    return cparse.parse(os.path.join(folder, "include"))


def signature(f):
    """Types only: the name of a parameter can change."""
    return "%s (%s)" % (f.ret, ", ".join(p.ctype for p in f.params))


def fields(s):
    return ["%s %s%s" % (f.ctype, f.name, "[%d]" % f.array if f.array else "") for f in s.fields]


def compare(old, new):
    """[(name, what)] of the breaks, [names] of the additions."""
    breaks, added = [], []
    for kind, a, b in (("function", old.functions, new.functions), ("callback type", old.callbacks, new.callbacks)):
        a, b = {f.name: f for f in a}, {f.name: f for f in b}
        added += [n for n in b if n not in a]
        for name, f in a.items():
            if name not in b:
                breaks.append((name, "%s removed" % kind))
            elif signature(f) != signature(b[name]):
                breaks.append((name, "%s changed: %s, was %s" % (kind, signature(b[name]), signature(f))))
    values = {n: v for e in new.enums for n, v, _ in e.items}
    before = {n: v for e in old.enums for n, v, _ in e.items}
    added += [n for n in values if n not in before]
    for name, value in before.items():
        if name not in values:
            breaks.append((name, "enum value removed"))
        elif values[name] != value:
            breaks.append((name, "enum value is %s, was %s" % (values[name], value)))
    structs = {s.name: s for s in new.structs}
    known = {s.name for s in old.structs}
    added += [n for n in structs if n not in known]
    for s in old.structs:
        if s.name not in structs:
            breaks.append((s.name, "structure removed"))
            continue
        a, b = fields(s), fields(structs[s.name])
        if b[:len(a)] != a:
            at = next(i for i, f in enumerate(a) if i >= len(b) or b[i] != f)
            breaks.append((s.name, "structure changed at %s (now %s)" % (a[at], b[at] if at < len(b) else "gone")))
        elif len(b) > len(a) and not (s.fields and s.fields[0].name == "size" and s.fields[0].ctype == "Ruint"):
            breaks.append((s.name, "structure without a size that grew: %s" % ", ".join(b[len(a):])))
    return breaks, added


def meant(changelog, tag):
    """The names given under "### Breaking" in the sections newer than the release `tag`."""
    try:
        with open(changelog, encoding="utf-8") as f:
            text = f.read()
    except FileNotFoundError:
        return set()
    version = tag.rsplit("/", 1)[-1].lstrip("v")
    newer = re.split(r"^## %s\b" % re.escape(version), text, maxsplit=1, flags=re.M)[0]
    parts = re.findall(r"^### Breaking\n(.*?)(?=^##|\Z)", newer, re.S | re.M)
    return {name for part in parts for name in re.findall(r"`(\w+)`", part)}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("tag", nargs="?", help="the release to compare with (default: the last tag v*)")
    parser.add_argument("--added", action="store_true", help="list what was added")
    args = parser.parse_args()
    tag = args.tag or git("describe", "--tags", "--abbrev=0", "--match", "v*").decode().strip()
    with tempfile.TemporaryDirectory() as folder:
        old = headers_of(tag, folder)
    breaks, added = compare(old, cparse.parse(os.path.join(ROOT, "include")))
    known = meant(os.path.join(ROOT, "CHANGELOG.md"), tag)
    errors = 0
    for name, what in breaks:
        errors += name not in known
        print("%s %s: %s" % ("meant: " if name in known else "BREAKS:", name, what))
    if args.added:
        for name in added:
            print("added:  %s" % name)
    print("API since %s: %d added, %d breaks, %d of them not in CHANGELOG.md" % (tag, len(added), len(breaks), errors))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
