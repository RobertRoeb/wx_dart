#!/bin/sh
# Builds splines for one port, runs it and saves its images (macOS and Linux):
#   tool/run.sh web|flutter|native [folder, default build/images]
# Then: dart tool/compare.dart build/images
#
# CHROME: the browser for Web, if it is not found
# WXDART_LIB: the bridge library for Native (default: ../wx_bridge next to wx_dart)
set -e
cd "$(dirname "$0")/.."
PORT=$1
OUT=${2:-build/images}/$PORT
case $PORT in web|flutter|native) ;; *) sed -n '2,8p' tool/run.sh; exit 1;; esac
mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)
rm -f "$OUT"/*.ppm
MAC=; [ "$(uname)" = Darwin ] && MAC=1

if [ $PORT = web ]; then
  rm -f pubspec_overrides.yaml
  flutter pub get > /dev/null
  ./web_build.sh
  if [ -z "$CHROME" ]; then
    for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" google-chrome chromium chromium-browser; do
      command -v "$c" > /dev/null && CHROME=$c && break
    done
  fi
  [ -n "$CHROME" ] || { echo "no Chrome found, set CHROME"; exit 1; }
  dart tool/serve.dart "$OUT" & SERVER=$!
  sleep 2
  PROFILE=$(mktemp -d)
  "$CHROME" --headless --disable-gpu --no-first-run --user-data-dir="$PROFILE" --window-size=1000,800 \
    http://localhost:8716/ > "$PROFILE/log" 2>&1 & BROWSER=$!
  wait $SERVER && RESULT=0 || RESULT=1
  kill $BROWSER 2> /dev/null || true
  exit $RESULT
fi

printf 'dependency_overrides:\n  wx_dart:\n    path: ../../ports/%s\n' $PORT > pubspec_overrides.yaml
trap 'rm -f pubspec_overrides.yaml' EXIT
flutter pub get > /dev/null
if [ $MAC ]; then
  APP=build/macos/Build/Products/Release/splines.app
  LIB=$APP/Contents/Frameworks/libwxdart.dylib
  EXE=$APP/Contents/MacOS/splines
  rm -f $LIB
  flutter build macos
else
  flutter build linux
  APP=$(ls -d build/linux/*/release/bundle | head -1)
  LIB=$APP/libwxdart.so
  EXE=$APP/splines
  rm -f "$LIB"
fi
[ $PORT = native ] && cp "${WXDART_LIB:-../../../wx_bridge/$(basename $LIB)}" "$LIB"
EXE=$PWD/$EXE
[ $MAC ] || cd "$(dirname "$LIB")" # DynamicLibrary.open('./libwxdart.so')
SPLINES_OUT=$OUT "$EXE" & APPID=$!
i=0
while [ ! -f "$OUT/shapes.ppm" ] && [ $i -lt 60 ]; do sleep 0.5; i=$((i + 1)); done
sleep 1
kill $APPID 2> /dev/null || true
[ -f "$OUT/shapes.ppm" ] && echo "saved to $OUT"
