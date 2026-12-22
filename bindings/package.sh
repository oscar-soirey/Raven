#!/usr/bin/env bash
# ---------------------------------------------------------------------------
#  Raven - bindings/package.sh
#  Makes the packages that hold the library itself, with the library of every
#  platform: the wheels (PyPI), Raven.Gui (NuGet), the jar (Maven). It
#  publishes nothing. The CI makes them with it, then installs and runs them
#  on the three systems (jobs bindings and bindings-test of build.yml).
#
#    bindings/package.sh --windows DIR --linux DIR --macos DIR [--out DIR]
#
#  Each DIR is a shared build of Raven, installed or unzipped from a release.
#  All three are needed: a package without one of them installs well, and
#  fails when the program starts (#316). For Linux, a library built on an old
#  system (the CI: glibc 2.28), else it does not load on the others.
#
#  Needs Python, the .NET SDK, and Maven with a JDK 22 or later. --only pypi,
#  nuget or maven makes one of them. Result: dist/bindings/pypi, nuget, maven.
#  bindings\package.bat makes the other packages too, on Windows.
# ---------------------------------------------------------------------------
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(dirname "$here")"
out="$root/dist/bindings"
windows="" linux="" macos="" only=""

while [ $# -gt 0 ]; do
	case "$1" in
		--windows) windows="$2"; shift 2 ;;
		--linux)   linux="$2"; shift 2 ;;
		--macos)   macos="$2"; shift 2 ;;
		--out)     out="$2"; shift 2 ;;
		--only)    only="$2"; shift 2 ;;
		*) sed -n '2,22p' "$0" >&2; exit 1 ;;
	esac
done
for name in windows linux macos; do
	[ -n "${!name}" ] || { echo "[package] --$name is missing" >&2; exit 1; }
done

# library <Raven package> <path>...: the first that is there
library() {
	local prefix="$1" path
	shift
	for path in "$@"; do
		if [ -f "$prefix/$path" ]; then echo "$prefix/$path"; return; fi
	done
	echo "[package] no $1 in $prefix (it must be a shared build of Raven)" >&2
	return 1
}
dll="$(library "$windows" bin/raven.dll)"
so="$(library "$linux" lib/libraven.so lib64/libraven.so)"
dylib="$(library "$macos" lib/libraven.dylib)"

# natives <folder> <windows> <linux> <macos>: the libraries, in the folders a package gives them
natives() {
	rm -rf "${1:?}/$2" "${1:?}/$3" "${1:?}/$4"
	mkdir -p "$1/$2" "$1/$3" "$1/$4"
	cp -L "$dll" "$1/$2/raven.dll"
	cp -L "$so" "$1/$3/libraven.so"
	cp -L "$dylib" "$1/$4/libraven.dylib"
}
wanted() { [ -z "$only" ] || [ "$only" = "$1" ]; }

if wanted pypi; then
	rm -rf "$out/pypi"
	for prefix in "$windows" "$linux" "$macos"; do
		python3 "$here/python/build_wheel.py" --prefix "$prefix" --out "$out/pypi"
	done
fi
if wanted nuget; then
	rm -rf "$out/nuget"
	natives "$here/csharp/native" win-x64 linux-x64 osx
	dotnet pack "$here/csharp/Raven.Gui.csproj" -c Release -o "$out/nuget" --nologo
fi
if wanted maven; then
	rm -rf "$out/maven"
	natives "$here/java/src/main/resources/raven/native" windows-x64 linux-x64 macos
	mvn -B -q -f "$here/java/pom.xml" clean package
	mkdir -p "$out/maven"
	cp "$here"/java/target/raven-gui-*.jar "$out/maven/"
fi
find "$out" -type f
