#!/usr/bin/env bash
# Builds build/cloudroot.apk. Needs Godot 4.8 with export templates, Java 17+, and an Android SDK (ANDROID_HOME).
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?set ANDROID_HOME to an Android SDK with build-tools and platform-tools}"
JAVA="${JAVA_HOME:-$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")}"
tools/get-voice.sh
mkdir -p build "$HOME/.config/godot"
touch build/.gdignore
CONF="$HOME/.config/godot/editor_settings-4.8.tres"
[ -f "$CONF" ] || printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n' > "$CONF"
sed -i '/^export\/android\/\(android\|java\)_sdk_path/d' "$CONF"
printf 'export/android/android_sdk_path = "%s"\nexport/android/java_sdk_path = "%s"\n' "$ANDROID_HOME" "$JAVA" >> "$CONF"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-$PWD/android-test.keystore}"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="${GODOT_ANDROID_KEYSTORE_RELEASE_USER:-cloudroot}"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:-cloudroot}"
godot --headless --import
godot --headless --export-release Android build/cloudroot.apk
test -s build/cloudroot.apk
# Without these two the updater cannot fetch or install anything, and the export does not complain about a misspelt one.
python3 - <<'PY'
import sys, zipfile
raw = zipfile.ZipFile("build/cloudroot.apk").read("AndroidManifest.xml")
for p in ("INTERNET", "REQUEST_INSTALL_PACKAGES"):
    name = "android.permission." + p
    if name.encode("utf-16le") not in raw and name.encode() not in raw: sys.exit("missing from the manifest: " + name)
PY
