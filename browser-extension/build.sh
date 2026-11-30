#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "Building SherLock Browser Extension…"

rm -rf build/chrome build/firefox
mkdir -p build/chrome build/firefox

copy_common_files() {
	local target="$1"
	mkdir -p "$target/native"
	cp native/sherlock_native.py "$target/native/"
	cp ../node_modules/dompurify/dist/purify.min.js "$target/"
	cp -R icons popup.html popup.js content.js content.css background.js "$target/"
}

copy_common_files build/chrome
cp manifest.chrome.json build/chrome/manifest.json
copy_common_files build/firefox
cp manifest.firefox.json build/firefox/manifest.json

echo "Creating Chrome extension archive…"
cd build/chrome
zip -qr ../sherlock-chrome-extension.zip .
cd ../..

echo "Creating Firefox extension archive…"
cd build/firefox
zip -qr ../sherlock-firefox-extension.zip .
cd ../..

echo ""
echo "Build complete"
echo "   Chrome:  browser-extension/build/chrome/  (load as unpacked extension)"
echo "   Firefox: browser-extension/build/firefox/ (load as Temporary Add-on)"
echo "   Zips in: browser-extension/build/"
echo ""
echo "   Chrome extension ID (from manifest key): lcbgmkafanopplcefoapdfmhhjfoaamd"
echo "   Firefox add-on ID (from gecko.id):        sherlock@juls.com"
