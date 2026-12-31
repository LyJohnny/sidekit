#!/usr/bin/env bash
#
# Install a built Sidekit.app and open it. Called by build.sh.
#
# Usage: scripts/install-app.sh <built Sidekit.app> [folder]
#   folder defaults to /Applications, or ~/Applications when that isn't writable.
#
# The app was called "Capture +" before 2.1. A copy under the old name has the same
# bundle id, so both would run side by side; it is removed here, but only once the new
# app is in place and its signature checks out. If anything fails before that, the old
# app is left as it was.
set -euo pipefail

SRC="${1:?usage: scripts/install-app.sh <built Sidekit.app> [folder]}"
FOLDER="${2:-/Applications}"
[ -n "${2:-}" ] || [ -w "$FOLDER" ] || { FOLDER="$HOME/Applications"; mkdir -p "$FOLDER"; }
DEST="$FOLDER/Sidekit.app"
OLD="$FOLDER/Capture +.app"
STAGED="$FOLDER/.Sidekit-installing.app"

bundle_id() { /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null; }
ID=$(bundle_id "$SRC") || { echo "✗ Not an app: $SRC"; exit 1; }

# Running copies of the app, whatever they are called: "$1" is a method to call on each
# (terminate = a normal quit, forceTerminate), or processIdentifier to list them.
running() {
  osascript -l JavaScript -e 'function run(a) { ObjC.import("AppKit");
    return $.NSRunningApplication.runningApplicationsWithBundleIdentifier(a[0]).js.map(x => x[a[1]]).join(" ") }' "$ID" "$1"
}

# Copy next to the final place and check the copy before touching anything installed.
trap 'rm -rf "$STAGED"' EXIT
rm -rf "$STAGED"
cp -R "$SRC" "$STAGED"
codesign --verify --deep --strict "$STAGED" || { echo "✗ The copied app's signature is invalid; nothing was changed"; exit 1; }

# Quit normally (so a recording waiting to be saved gets filed); force it after 10 s.
running terminate >/dev/null
for _ in $(seq 50); do [ -z "$(running processIdentifier)" ] && break; sleep 0.2; done
if [ -n "$(running processIdentifier)" ]; then running forceTerminate >/dev/null; sleep 1; fi
[ -z "$(running processIdentifier)" ] || { echo "✗ Couldn't quit the running app; nothing was changed"; exit 1; }

rm -rf "$DEST"
mv "$STAGED" "$DEST"
codesign --verify --deep --strict "$DEST" || { echo "✗ $DEST has an invalid signature"; exit 1; }
echo "✓ Installed: $DEST"

if [ -d "$OLD" ] && [ "$(bundle_id "$OLD")" = "$ID" ]; then
  # Forget the old copy first, so links and the Safari extension resolve to the new one.
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
    -u "$OLD" 2>/dev/null || true
  rm -rf "$OLD"
  echo "✓ Removed the old copy: $OLD"
fi

open "$DEST" && echo "✓ Launched"
