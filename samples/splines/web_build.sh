#!/bin/sh
# Builds splines for wxDart Web into build/html.
# Usage: ./web_build.sh [-O0|-O1|-O2|-O3|-O4]   (default -O2)
set -e
cd "$(dirname "$0")"
WXDART=../..
OPT=${1:--O2}
mkdir -p build/html
cp web_html/index.html build/html/
cp $WXDART/lib/web/wx_bridge/wxc.css build/html/
cp $WXDART/lib/web/wx_bridge/wxc.js build/html/
dart compile js $OPT -o build/html/main.dart.js lib/main.dart
echo "Done: build/html/index.html"
