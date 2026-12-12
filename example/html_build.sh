#!/bin/sh
# Builds the example wxDart Web (the HTML5 port)
# ../../lib
#
echo "Creating wx_dart_web folders..."
set -e
mkdir -p build
mkdir -p build/html
mkdir -p build/html/icons
mkdir -p build/html/assets
echo "Copying wx_dart_web files..."
cp web_html/favicon.png build/html/
cp web_html/*.html build/html/
cp web_html/icons/*.png build/html/icons/
cp ../lib/web/wx_bridge/wxc.css build/html/
cp ../lib/web/wx_bridge/wxc.js build/html/
cp -r lib/assets build/html/
echo "Compiling sample..."
dart compile js -O2 -o build/html/main.dart.js lib/main.dart
echo "Done."
