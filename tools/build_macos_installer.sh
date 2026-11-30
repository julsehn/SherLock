#!/bin/sh
# Genera un instal·lador .pkg per a SherLock.app.
#
# Ús: tools/build_macos_installer.sh <SherLock.app> <sortida.pkg>
#
# L'aplicació es signa ad-hoc perquè macOS la pugui executar. El .pkg no porta
# signatura de desenvolupador; Gatekeeper el pot bloquejar en un altre Mac.
#
# El paquet instal·la SherLock.app a /Applications.

set -eu

if [ "$#" -ne 2 ]; then
    printf 'Ús: %s <SherLock.app> <sortida.pkg>\n' "$0" >&2
    exit 64
fi

APP_BUNDLE="$1"
OUTPUT_PKG="$2"

if [ ! -d "$APP_BUNDLE" ]; then
    printf 'No existeix el bundle de l’aplicació: %s\n' "$APP_BUNDLE" >&2
    exit 1
fi

INFO_PLIST="$APP_BUNDLE/Contents/Info.plist"
if [ ! -f "$INFO_PLIST" ]; then
    printf 'El bundle no té Contents/Info.plist: %s\n' "$APP_BUNDLE" >&2
    exit 1
fi

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$INFO_PLIST" 2>/dev/null || true)"
[ -n "$VERSION" ] || VERSION="0.1.0"

BUNDLE_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$INFO_PLIST" 2>/dev/null || true)"
[ -n "$BUNDLE_ID" ] || BUNDLE_ID="com.juls.sherlock"

printf 'Signant l’aplicació ad-hoc...\n'
xattr -cr "$APP_BUNDLE" 2>/dev/null || true
codesign --force --deep --sign - "$APP_BUNDLE"
codesign --verify --deep --strict --verbose=2 "$APP_BUNDLE"

STAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/sherlock-pkg.XXXXXX")"
cleanup() {
    rm -rf "$STAGE_DIR"
}
trap cleanup EXIT HUP INT TERM

ROOT_DIR="$STAGE_DIR/root"
mkdir -p "$ROOT_DIR/Applications"
ditto --norsrc --noextattr --noqtn "$APP_BUNDLE" "$ROOT_DIR/Applications/SherLock.app"
codesign --verify --deep --strict "$ROOT_DIR/Applications/SherLock.app"

find "$ROOT_DIR" -name '._*' -delete
if command -v dot_clean >/dev/null 2>&1; then
    dot_clean -m "$ROOT_DIR" >/dev/null 2>&1 || true
fi

COMPONENT_PKG="$STAGE_DIR/SherLock-component.pkg"
pkgbuild --root "$ROOT_DIR" \
    --identifier "$BUNDLE_ID" \
    --version "$VERSION" \
    --install-location / \
    --ownership recommended \
    "$COMPONENT_PKG"

OUTPUT_DIR="$(dirname "$OUTPUT_PKG")"
mkdir -p "$OUTPUT_DIR"
TEMP_OUTPUT="$OUTPUT_DIR/$(basename "$OUTPUT_PKG").tmp.$$"

productbuild --package "$COMPONENT_PKG" "$TEMP_OUTPUT"

if ! pkgutil --payload-files "$TEMP_OUTPUT" | grep -F 'Applications/SherLock.app/Contents/MacOS/sherlock' >/dev/null; then
    rm -f "$TEMP_OUTPUT"
    printf 'El paquet generat no conté SherLock.app.\n' >&2
    exit 1
fi

mv -f "$TEMP_OUTPUT" "$OUTPUT_PKG"
printf '\n✅ Instal·lador creat: %s\n' "$OUTPUT_PKG"
printf '   Versió: %s\n' "$VERSION"
printf '   Identificador: %s\n' "$BUNDLE_ID"
