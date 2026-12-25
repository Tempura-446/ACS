#!/usr/bin/env bash
# Fetches the NobodyWho plugin (EUPL-1.2), which runs the optional language model. Its libraries are too big for git.
set -euo pipefail
cd "$(dirname "$0")/.."
V=v14.0.0
SUM=d41a140c9294a0ee2b1cfb108f64e8ffce890c9ac89b6df63fe3b767af6e984e
TO=addons/nobodywho
[ "$(cat $TO/.version 2>/dev/null)" = "$V" ] && exit 0
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --retry 3 -o "$TMP/p.zip" "https://github.com/nobodywho-ooo/nobodywho/releases/download/nobodywho-godot-$V/nobodywho-godot-nobodywho-godot-$V.zip"
echo "$SUM  $TMP/p.zip" | sha256sum -c -
mkdir -p "$TO"
unzip -qoj "$TMP/p.zip" 'bin/addons/nobodywho/*x86_64-unknown-linux*' 'bin/addons/nobodywho/*aarch64-linux-android*' bin/addons/nobodywho/LICENSE bin/addons/nobodywho/icon.svg bin/addons/nobodywho/nobodywho.gdextension -d "$TO"
echo "$V" > "$TO/.version"
