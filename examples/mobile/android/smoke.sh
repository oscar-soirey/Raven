#!/bin/sh
# Smoke test of the showcase APK on the device or emulator adb sees (ANDROID_SERIAL picks
# one; CI: the android-emulator job): installs raven-hello.apk (./build.sh), launches it,
# waits, then checks that the app is still running, in front, and drawing: a screenshot
# with more than 50 colors (a blank or black screen has only a few). Prints the app's log
# when a check fails.
# Just after a cold boot the system may take the screen from the app (a launcher that does
# not answer yet and its "not responding" dialog, or the activity stopped as soon as it
# starts): the test waits for the system to settle first, and when the app is not in front
# after the wait, prints why and launches it once more; it fails when the second launch
# fails too.
# Usage: ./smoke.sh [apk]
# WAIT=<seconds> after the launch (default 20); SCREENSHOT=<png> (default
# android-smoke.png in the current directory) is kept for a look.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
APK=${1:-$HERE/raven-hello.apk}
WAIT=${WAIT:-20}
SCREENSHOT=${SCREENSHOT:-android-smoke.png}
PKG=dev.raven.hello
RAW=${TMPDIR:-/tmp}/raven-smoke-$$.raw
trap 'rm -f "$RAW"' EXIT

fail() {
	echo "smoke: $*" >&2
	echo "--- logcat (Raven, RavenShowcase, RavenHello, crashes)"
	adb logcat -d -s Raven RavenShowcase RavenHello AndroidRuntime:E DEBUG:* libc:F || true
	exit 1
}

focus() {
	adb shell dumpsys window | grep mCurrentFocus | tr -d '\r' || true
}

# who has the screen, and what the system did to the app (paused, stopped, destroyed,
# an application not responding)
system_state() {
	echo "--- focus"
	focus
	adb shell dumpsys activity activities | grep -E 'ResumedActivity' | tr -d '\r' || true
	echo "--- system events (the app's activity and focus, ANRs, crashes)"
	adb logcat -d -b events | grep -E "wm_[a-z_]*: .*$PKG|input_focus|am_anr|am_crash" | tail -n 30 || true
	adb logcat -d -b system | grep -E 'ANR in|not responding' | tail -n 10 || true
}

# settled: booted, and a window in front that is not a dialog of the system
settle() {
	i=0
	while [ $i -lt 90 ]; do
		if [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; then
			case "$(focus)" in
				*"Not Responding"*|*"isn't responding"*)
					# (a dialog shown before the setting below took effect)
					adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS >/dev/null || true ;;
				*=null*|"") ;;
				*) return 0 ;;
			esac
		fi
		perl -e 'sleep 1'
		i=$((i + 1))
	done
	echo "smoke: the system did not settle in 90 s"
	system_state
}

in_front() {
	focus | grep -q "$PKG"
}

launch() {
	adb shell am force-stop "$PKG"
	adb shell am start -W -n "$PKG/android.app.NativeActivity"
	perl -e "sleep $WAIT"
}

# still running (a crash is not retried), and in front (and so the screenshot shows the
# app, nothing else)
check() {
	PID=$(adb shell pidof "$PKG" | tr -d '\r')
	[ -n "$PID" ] || fail "$PKG is not running"
	in_front
}

adb wait-for-device
# (the system's own "not responding" and "keeps stopping" dialogs are not shown: a slow
# launcher just after the boot would cover the app; the app's own crash still ends it)
adb shell settings put global hide_error_dialogs 1
settle
adb install -r "$APK"
adb logcat -b all -c || true
launch
if ! check; then
	echo "smoke: $PKG is not in front after the launch, launching it again"
	system_state
	settle
	launch
	check || {
		system_state
		fail "$PKG is not in front"
	}
fi
echo "running: pid $PID"

# and drawing: the raw frame (width, height, format, [color space], RGBA pixels)
adb exec-out screencap -p > "$SCREENSHOT"
adb exec-out screencap > "$RAW"
python3 - "$RAW" <<'EOF' || fail "the screen is blank"
import struct, sys
b = open(sys.argv[1], "rb").read()
w, h, fmt = struct.unpack("<3I", b[:12])
o = len(b) - w * h * 4
if fmt != 1 or o not in (12, 16):
    sys.exit("unexpected screencap: %dx%d, format %d, %d bytes" % (w, h, fmt, len(b)))
n = len({b[i:i + 3] for i in range(o, len(b), 4 * 97)})
print("screen %dx%d, colors: %d" % (w, h, n))
sys.exit(0 if n > 50 else 1)
EOF
echo "smoke: OK ($SCREENSHOT)"
