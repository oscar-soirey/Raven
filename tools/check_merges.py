#!/usr/bin/env python3
"""Find merges that dropped one side's changes to a file.

Looks at each merge commit in three ways, for the files both sides changed since
their merge base:

  - the merged file is exactly one side's version while the other side changed
    it differently: the other side's changes were lost (usually a conflict
    resolved by taking one side's whole file);
  - a conflict in the file was resolved with all the lines of one side and none
    of the other's;
  - git merges the file without a conflict, and the commit has that result
    with lines taken out and none added: the merge deleted something nobody
    had deleted.

    python tools/check_merges.py                 # merges of the last 50 commits of HEAD
    python tools/check_merges.py acd5b93..main   # merges in a range
    python tools/check_merges.py --pr 123        # the merge of PR #123
    python tools/check_merges.py --branch origin/main   # every merge of this branch that main does not have

The first three read the history of the branch itself (first parents). --branch
also reads the merges made inside a pull request: a conflict with main resolved
there reaches main with a clean merge, where nothing shows any more.

A merge that drops a file's changes on purpose says so in its message, one
line per file:

    Dropped-in-merge: path/of/the/file

Exits with 1 when something looks lost, 0 otherwise. Generated files (bindings/,
the schema of the VS Code extension) are left out: regenerate them rather than
merging them by hand. Needs git 2.38 or later (git merge-tree --write-tree).
"""
import argparse
import os
import re
import subprocess
import sys
import tempfile
from collections import Counter

GENERATED = ("bindings/", "tools/vscode-raven/src/schema.json")
TRAILER = "Dropped-in-merge:"


def run(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, encoding="utf-8", errors="replace", check=False)


def git(*args):
    result = run(*args)
    if result.returncode != 0:
        sys.exit("check_merges: git %s: %s" % (" ".join(args), result.stderr.strip()))
    return result.stdout.strip()


def changes(a, b):
    """{path: blob in b} of the files that differ between two trees (no renames; None: deleted)."""
    out = {}
    fields = git("diff-tree", "-r", "-z", "--no-renames", "--no-abbrev", a, b).split("\0")
    for info, path in zip(fields[0::2], fields[1::2]):
        blob = info.split()[3]
        out[path] = None if set(blob) == {"0"} else blob
    return out


def automatic(p1, p2):
    """The tree git makes of the two sides by itself, and the files in conflict in it."""
    result = run("merge-tree", "--write-tree", "--name-only", "--no-messages", "-z", p1, p2)
    if result.returncode not in (0, 1):
        sys.exit("check_merges: git merge-tree: " + result.stderr.strip())
    tree, *conflicts = [f for f in result.stdout.split("\0") if f.strip()]
    return tree, set(conflicts)


def lines(blob):
    if not blob:
        return []
    return run("cat-file", "blob", blob).stdout.splitlines()


def edits(before, after):
    """The lines a side added to the file and those it took out, without what says nothing (blank, braces)."""
    old, new = Counter(map(str.strip, before)), Counter(map(str.strip, after))
    def telling(counted):
        return Counter({l: n for l, n in counted.items() if any(c.isalnum() for c in l)})
    return telling(new - old), telling(old - new)


def undone(before, side, merged):
    """Whether something this side did to the file is not in the merged one."""
    added, removed = edits(before, side)
    was, now = Counter(map(str.strip, before)), Counter(map(str.strip, merged))
    return any(now[l] < was[l] + n for l, n in added.items()) or any(now[l] > was[l] - n for l, n in removed.items())


def hunks(ours, base, theirs):
    """The conflicts of a file: (lines of ours, of the base, of theirs) for each."""
    with tempfile.TemporaryDirectory() as folder:
        names = []
        for name, blob in (("ours", ours), ("base", base), ("theirs", theirs)):
            names.append(os.path.join(folder, name))
            with open(names[-1], "w", encoding="utf-8", newline="\n") as f:
                f.write("".join(l + "\n" for l in lines(blob)))
        text = run("merge-file", "-p", "--diff3", *names).stdout.splitlines()
    out, part = [], None
    for line in text:
        if line.startswith("<<<<<<< "):
            out.append(([], [], []))
            part = 0
        elif part == 0 and line.startswith("||||||| "):
            part = 1
        elif part == 1 and line == "=======":
            part = 2
        elif part == 2 and line.startswith(">>>>>>> "):
            part = None
        elif part is not None:
            out[-1][part].append(line)
    return out


def words(text):
    return Counter(re.findall(r"\w+", "\n".join(text)))


def lost_hunks(ours, base, theirs, merged):
    """Conflicts where all that one side wrote is in the merged file, and nothing of what the other did."""
    now = set(map(str.strip, lines(merged)))
    kept = words(lines(merged))

    def gone(written, side):
        """No line as it was, nor laid out otherwise: some of its words are missing from the file."""
        counted = words(lines(side))
        return not written & now and any(kept[w] < counted[w] for w in words(written))

    lost = []
    for a, o, b in hunks(ours, base, theirs):
        a, b = set(edits(o, a)[0]), set(edits(o, b)[0])
        a, b = a - b, b - a
        if a and b and b <= now and gone(a, ours):
            lost.append(("the branch merged into", sorted(a)))
        elif a and b and a <= now and gone(b, theirs):
            lost.append(("the merged branch", sorted(b)))
    return lost


def check(merge):
    parents = git("log", "-1", "--format=%P", merge).split()
    if len(parents) != 2:
        return []
    p1, p2 = parents
    base = run("merge-base", p1, p2).stdout.strip()
    if not base:
        return []
    ours, theirs = changes(base, p1), changes(base, p2)
    both = {p for p in ours.keys() & theirs.keys() if ours[p] != theirs[p]}
    if not both:
        return []
    tree, conflicts = automatic(p1, p2)
    by_hand = changes(tree, merge)     # what the commit has that git alone would not
    lost = []
    for path in sorted(both & by_hand.keys()):
        merged = by_hand[path]
        before = run("rev-parse", "-q", "--verify", base + ":" + path).stdout.strip()
        if merged == ours[path]:
            if undone(lines(before), lines(theirs[path]), lines(merged)):
                lost.append((path, "all the changes of the merged branch lost"))
        elif merged == theirs[path]:
            if undone(lines(before), lines(ours[path]), lines(merged)):
                lost.append((path, "all the changes of the branch merged into lost"))
        elif path in conflicts:
            for side, gone in lost_hunks(ours[path], before, theirs[path], merged):
                lost.append((path, "a conflict without the lines of %s: %s%s" % (
                    side, gone[0][:70], " (and %d more)" % (len(gone) - 1) if len(gone) > 1 else "")))
        elif merged:
            stat = git("diff", "--numstat", "--no-renames", tree, merge, "--", path).split()
            if stat[0] == "0" and stat[1] not in ("0", "-"):
                lost.append((path, "%s lines deleted by the merge itself (there was no conflict)" % stat[1]))
    message = git("log", "-1", "--format=%B", merge).splitlines()
    meant = {line[len(TRAILER):].strip() for line in message if line.startswith(TRAILER)}
    return [(p, what) for p, what in lost if p not in meant]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("range", nargs="?", default="HEAD~50..HEAD", help="revision range (default HEAD~50..HEAD)")
    ap.add_argument("--pr", type=int, help="only the merge of this pull request")
    ap.add_argument("--branch", metavar="BASE", help="every merge of HEAD that BASE does not have, those inside pull requests too")
    ap.add_argument("--all", action="store_true", help="include the generated files")
    args = ap.parse_args()

    if args.branch:
        merges = git("rev-list", "--merges", args.branch + "..HEAD").splitlines()
    else:
        merges = git("rev-list", "--merges", "--first-parent", args.range).splitlines()
    found = False
    for merge in merges:
        subject = git("log", "-1", "--format=%s", merge)
        if args.pr and f"#{args.pr} " not in subject + " ":
            continue
        lost = [(p, what) for p, what in check(merge) if args.all or not p.startswith(GENERATED)]
        if not lost:
            continue
        found = True
        print(f"{merge[:9]} {subject}")
        for path, what in lost:
            print(f"    {path}: {what}")
    if found:
        print(f"\nBring the lost changes back, or say they are meant in the merge's message ({TRAILER} <path>).")
    else:
        print(f"{len(merges)} merges read: none dropped one side's changes.")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
