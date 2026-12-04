#!/usr/bin/env python3
"""Turns the icons of third_party/lucide/icons into src/resources/icons.c.

    python3 tools/embed_icons.py [lucide-static/icons]

With a folder of the lucide-static package, first copies the icons of ICONS
from it into third_party/lucide/icons (to update them). Then embeds them.

Every Lucide icon is the same <svg> element (24 x 24, no fill, a stroke of 2
in currentColor, round caps and joins) around a few shapes: only the shapes
are kept, without white space between them; Raven puts the <svg> element back
around them (src/render/icons.c). An icon whose <svg> element is not that one
stops the script.
"""
import os
import re
import shutil
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
FOLDER = os.path.join(ROOT, "third_party", "lucide", "icons")
TARGET = os.path.join(ROOT, "src", "resources", "icons.c")

# The name of the icon in Raven: the name of the file in Lucide.
ICONS = {
    "add": "plus",
    "arrow-down": "arrow-down",
    "arrow-left": "arrow-left",
    "arrow-right": "arrow-right",
    "arrow-up": "arrow-up",
    "bell": "bell",
    "calendar": "calendar",
    "check": "check",
    "check-circle": "circle-check",
    "chevron-down": "chevron-down",
    "chevron-left": "chevron-left",
    "chevron-right": "chevron-right",
    "chevron-up": "chevron-up",
    "clock": "clock",
    "close": "x",
    "copy": "copy",
    "cut": "scissors",
    "delete": "trash-2",
    "download": "download",
    "edit": "pencil",
    "error": "circle-x",
    "external-link": "external-link",
    "eye": "eye",
    "eye-off": "eye-off",
    "file": "file",
    "filter": "funnel",
    "folder": "folder",
    "heart": "heart",
    "help": "circle-help",
    "home": "house",
    "image": "image",
    "info": "info",
    "link": "link",
    "lock": "lock",
    "log-out": "log-out",
    "mail": "mail",
    "maximize": "maximize",
    "menu": "menu",
    "minimize": "minimize",
    "moon": "moon",
    "more-horizontal": "ellipsis",
    "more-vertical": "ellipsis-vertical",
    "open": "folder-open",
    "paste": "clipboard-paste",
    "pause": "pause",
    "play": "play",
    "print": "printer",
    "redo": "redo-2",
    "refresh": "refresh-cw",
    "remove": "minus",
    "save": "save",
    "search": "search",
    "settings": "settings",
    "share": "share-2",
    "sort": "arrow-up-down",
    "star": "star",
    "stop": "square",
    "sun": "sun",
    "undo": "undo-2",
    "unlock": "lock-open",
    "upload": "upload",
    "user": "user",
    "volume": "volume-2",
    "volume-off": "volume-x",
    "warning": "triangle-alert",
    "zoom-in": "zoom-in",
    "zoom-out": "zoom-out",
    "bold": "bold",
    "italic": "italic",
    "underline": "underline",
    "strikethrough": "strikethrough",
    "code": "code",
    "list": "list",
    "list-ordered": "list-ordered",
    "quote": "quote",
    "heading-1": "heading-1",
    "heading-2": "heading-2",
    "heading-3": "heading-3",
    "code-block": "square-code",
}

ROOT_ATTRIBUTES = {
    "xmlns": "http://www.w3.org/2000/svg", "width": "24", "height": "24", "viewBox": "0 0 24 24", "fill": "none",
    "stroke": "currentColor", "stroke-width": "2", "stroke-linecap": "round", "stroke-linejoin": "round",
}


def shapes_of(path):
    text = open(path, encoding="utf-8").read()
    match = re.search(r"<svg\b([^>]*)>(.*)</svg>", text, re.S)
    if not match:
        sys.exit("%s: no <svg> element" % path)
    attributes = dict(re.findall(r'([\w:-]+)="([^"]*)"', match.group(1)))
    attributes.pop("class", None)
    if attributes != ROOT_ATTRIBUTES:
        sys.exit("%s: the <svg> element is not the one of every Lucide icon: %s" % (path, attributes))
    body = match.group(2)
    if "<!--" in body or "<text" in body or "<image" in body or "url(" in body:
        sys.exit("%s: comments, text, images or gradients" % path)
    # one shape after the other, with one space between attributes
    body = re.sub(r"\s+", " ", body).strip()
    body = re.sub(r"\s*/>\s*", "/>", body)
    body = re.sub(r">\s+<", "><", body)
    if '"' in body.replace('="', "").replace('" ', "").replace('"/>', "").replace('">', ""):
        sys.exit("%s: unexpected quotes" % path)
    return body


def c_string(text):
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    if len(sys.argv) > 1:
        os.makedirs(FOLDER, exist_ok=True)
        for old in os.listdir(FOLDER):
            os.remove(os.path.join(FOLDER, old))
        for lucide in sorted(set(ICONS.values())):
            shutil.copy(os.path.join(sys.argv[1], lucide + ".svg"), os.path.join(FOLDER, lucide + ".svg"))
    names = sorted(ICONS)
    rows = []
    total = 0
    for name in names:
        body = shapes_of(os.path.join(FOLDER, ICONS[name] + ".svg"))
        total += len(body) + 1
        rows.append("\t{ %s, %s }," % (c_string(name), c_string(body)))
    with open(TARGET, "w", encoding="utf-8", newline="\n") as out:
        out.write("/**\n * Generated by tools/embed_icons.py - do not edit.\n"
                  " * Icons of Lucide (third_party/lucide), ISC License, partly MIT (Feather) - see third_party/lucide/LICENSE\n"
                  " * The shapes inside the <svg> element of each icon (%d icons, %d bytes), sorted by name.\n */\n\n" % (len(names), total))
        out.write('#include "../render/icons.h"\n\n')
        out.write("const rvn_icon_source_t rvn_icon_sources[] = {\n%s\n};\n\n" % "\n".join(rows))
        out.write("const int rvn_icon_source_count = %d;\n" % len(names))
    print("%d icons, %d bytes of shapes" % (len(names), total))


if __name__ == "__main__":
    main()
