# splines

Do the curves of `WxDC.drawSpline()` look the same in the three ports, and are
simple shapes (`drawLine()`, `drawRectangle()`, `drawCircle()` ...) at the same
position? The app draws the curves and shapes of `lib/cases.dart` into bitmaps,
the tools save and compare them.

```sh
tool/run.sh web               # builds, runs, saves to build/images/web
tool/run.sh flutter
tool/run.sh native
dart tool/compare.dart build/images
```

Run them one after the other, they share the build folder. Web needs Chrome or
Chromium (runs headless), Native the bridge library (`WXDART_LIB`, default in
`wx_bridge` next to the `wx_dart` folder).

`compare.dart` prints, against wxDart Native,

- the largest distance of each curve; 1 pixel comes from antialiasing
- by how much the left, top, right and bottom edges of each shape are off.
  Edges that are really off are marked `WRONG`.

and writes images to the same folder: `side_by_side.png`, `diff_<port>.png` and
`diff_shapes_<port>.png` (black: in both, red: only in this
port, blue: only in Native).

`reference/` holds the images of wxDart Native on macOS and on Linux (GTK), to
compare another system with them:

```sh
cp -R reference/native_macos build/images/
dart tool/compare.dart build/images native_macos native web flutter
```

## Linux

Needs Flutter with its Linux packages (clang, cmake, ninja-build, pkg-config,
libgtk-3-dev), Chrome or Chromium, and for Native `libwxdart.so`: build it with
the `Makefile` of the bridge (`make WX_CONFIG=/path/to/wx-config`) against
wxWidgets with GTK 3. Without a display, put `xvfb-run -a` before
`tool/run.sh flutter` and `tool/run.sh native`.

The images of wxDart Native from Linux (2026-12-25) agree with those from macOS:
all curves within 1 pixel, the edges of all 180 shapes. The images show one
difference: the filling of `drawEllipticArc()` with an odd pen width is half a
pixel lower and further right with GTK than on macOS. There it matches the
outline, so Web and Flutter do the same as GTK. Web and Flutter have
not been compared on Linux yet.

## Results (`screenshots/`)

Web and Flutter ran on macOS, `diff_web.png`, `diff_flutter.png` and
`diff_shapes_*.png` compare them with Native on Linux (2026-12-25).

After the corrections in Web and Flutter all curves are within 1 pixel. Of the
180 shapes these differ:

- `drawPoint()` with a transparent pen draws a point in Native (wxWidgets does
  so), but not in Web and Flutter.
- Flutter: a rectangle that is 1 unit wide, with a pen, is as high as asked
  for; in Native and Web half a pen width is missing at each end.

Not compared: `drawEllipticArc()` with different width and height (Native
scales the pen, too), dashed pens, text, bitmaps, WxGraphicsContext.
