# Notes for AI coding assistants working with wxDart

This file is meant for AI assistants (Claude, Copilot, Cursor, ...) that
write or change code using wxDart, and for the humans instructing them.
Read it before writing wxDart code.

For the full design overview (written for humans) see
https://wxdesigner-software.com/designoverview/ — this file only lists
what an assistant most often gets wrong.

## What wxDart is — and what it is not

wxDart is a Dart GUI library with the class and method names of
wxWidgets. It is **not wxPython** and **not the C++ API**. Do not write
wxPython code (`wx.Frame`, `wx.App`, `self.Bind(wx.EVT_BUTTON, ...)`) and
do not invent methods from wxPython or C++ that you have not seen in the
wxDart sources.

The same application code runs on three ports with an identical API:

| Port | How it works | Directory |
|------|--------------|-----------|
| wxDart Flutter | widgets built from Flutter (desktop, mobile, web) | `flutter/` |
| wxDart Native  | FFI to the real wxWidgets (C++) | `native/` |
| wxDart Web     | plain DOM/HTML canvas via `dart:js_interop`, small and fast to start; runtime in `web/wx_bridge/wxc.js` and `wxc.css` | `web/` |

Code shared by the ports:

| Directory | Used by |
|-----------|---------|
| `common/` | all three ports (geometry, colours, pens, brushes, PDF output) |
| `common_non_native/` | Flutter and Web (events, `bind...Event` methods) |
| `generic/`, `dataview/` | generic controls written in wxDart itself, e.g. `WxDataViewCtrl`, `WxHeaderCtrl`, `WxRow`/`WxColumn` |

The package on pub.dev is `wx_dart`. TODO: the `import` line(s) for
each port.

If the sources are available (e.g. in `~/.pub-cache` or a checkout of
this repository), look things up there instead of guessing.

## Naming and syntax

- Classes start with `Wx`: `WxFrame`, `WxPanel`, `WxButton`, `WxBoxSizer`.
- Methods are camelCase: `setSizer()`, `getClientSize()`, `setLabel()`.
- Constants keep the wxWidgets names: `wxID_OK`, `wxEXPAND`, `wxALL`,
  `wxST_WRAP`, `wxDV_NO_HEADER`.
- Constructors take the parent and id positionally, the rest mostly as
  named parameters:
  `WxFrame(null, -1, "Title", size: const WxSize(720, 640))`.
- Events are bound with typed `bind...Event` methods and a Dart closure,
  usually followed by the id:
  `button.bindButtonEvent((event) { ... }, button.getId());`
  `bindPaintEvent(onPaint);`, `bindSizeEvent((event) { ...; event.skip(); });`

A minimal application:

```dart
class MyFrame extends WxFrame {
  MyFrame() : super(null, -1, "Hello") {
    final panel = WxPanel(this, -1);
    final sizer = WxColumn();
    final button = WxButton(panel, -1, "Click me");
    sizer.add(button, flag: wxALL, border: 10);
    panel.setSizer(sizer);
    button.bindButtonEvent((_) {
      WxMessageDialog(this, "Hello world", caption: "Hello",
          style: wxOK | wxICON_INFORMATION).showModal(null);
    }, button.getId());
  }
}

class MyApp extends WxApp {
  @override
  bool onInit() {
    MyFrame().show();
    return true;
  }
}

void main() {
  final app = MyApp();
  app.run();
  app.dispose();
}
```

## Differences from wxWidgets that matter

- **Only `getMinSize()` may be overridden** in a class derived from a
  wxDart window. Other overrides of `WxWindow` methods are not called in
  wxDart Native. Use events instead.
- **No erase event.** Double buffering is built in; paint handlers start
  with a cleared background.
- **Command events propagate** to the parents up to the top-level window
  (bind them on the dialog or frame with the control's id). Paint, key
  and mouse events go only to their own window. Programmatic changes such
  as `setValue()` or `setSelection()` do not send command events.
- **Resources load asynchronously:** `wxLoadStringFromResource(name,
  (text) { ... })`, `wxLoadImageFromResource(name, (image) { ... })`;
  assets live in `lib/assets` and are declared in `pubspec.yaml`.
- **`WxScrolledWindow` with a sizer** sizes its virtual area to fit the
  sizer and scrolls by itself, unlike in C++.
- **No `wxNullBitmap`, `wxNullFont` etc.**: use `null`.
  `wxDefaultPosition` and `wxDefaultSize` exist. `WxPoint` and `WxSize`
  are immutable; `WxRect` is mutable (copy with `WxRect.fromRect()`).

- **Modal dialogs do not block.** `showModal()` takes a callback,
  `showModal((int retCode, dynamic data) { ... })`, or `null`. It returns
  `wxID_OK`, `wxID_YES` etc. (not `wxOK`/`wxYES`), as in wxWidgets.
- **Every `WxDialog` needs a sizer or a fixed size.** wxDart Flutter does
  not know the sizes of child windows otherwise.
- **`WxStaticText` wraps only with `wxST_WRAP`.** The default style is 0,
  and without `wxST_WRAP` the text expands horizontally. There is no
  `wxST_NOWRAP`. `wxST_SELECTABLE` makes the text selectable.
  `setHeadingLevel(1..6)` marks a text as a heading (HTML `<h1>`... in
  wxDart Web, semantics in Flutter); `WxFont.heading(level)` gives the
  matching font.
- **Proportion in a scrolled direction is ignored.** In a window with
  `wxVSCROLL`, items with `proportion > 0` in a vertical sizer get
  proportion 0 (with a warning) in all ports.
- **Bitmaps can be asynchronous.** `WxBitmap.convertToImage()` returns
  `Future<WxImage?>` in all ports, `null` if the conversion fails.
- **Clean up in `dispose()`.** `WxWindow.dispose()` is called before a
  window is destroyed. Override it to stop `WxTimer`s, animations etc.;
  forgetting this crashes wxDart Native.
- **Fonts are copied.** `setFont()` stores a copy and `getFont()` returns
  one: changing the font object afterwards does not change the window.
- **Port checks**, where behaviour really has to differ:
  `wxUsesFlutter()`, `wxUsesNative()`, `wxUsesHTML()`, `wxIsWeb()`. Use them sparingly.
  The goal of wxDart is identical behaviour.

## Sizers

- `WxRow()` and `WxColumn()` are horizontal and vertical `WxBoxSizer`s.
- `add(window, proportion: 1, flag: wxEXPAND | wxALL, border: 8)`,
  `addSizer(sizer, ...)`, `addSpacer(n)`, `addStretchSpacer()`.
- Layout is computed from minimum sizes as in wxWidgets; set a size with
  `size:` in the constructor or `setMinSize()`.
- In wxDart Flutter, items with a proportion share the available space purely according to their proportions; their minimum size is not reserved first. Controls with a fixed natural height, such as a single-line `WxTextCtrl` or a `WxComboBox`, should therefore get proportion 0.

## Examples

Complete, runnable examples (English UI and comments):

- [Pizzeria app](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/gallery/pizzeria/lib/main.dart): (scrolled page, wrapped texts,
  headings, PDF menu)
- [Car market place app](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/gallery/cars/lib/main.dart): (`WxDataViewCtrl` with a virtual
  list model, collapsible pane, dialogs, PDF data sheet)
- [Example with controls](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/controls_demo.dart)
- [Example with drawing code](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/drawing_demo.dart)
- [Example with Drag and Drop](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/focus_demo.dart)
- [Example with OpenGL](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/gl_demo.dart)
- [Example with WxTreeCtrl, WxDataViewCtrl and WxSplitterWindow](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/splitter_demo.dart)
- [Example with WxTextCtrl and logging](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/logging_demo.dart)
- [Example with Gesture events and zooming](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/gesture_demo.dart)
- [Example with different dialogs](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/dialogs_demo.dart)
- [Example with WxDataViewListCtrl](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/demo/dataview_demo.dart)
- [Example with WxFrame, WxAdaptiveFrame and WxDataViewBook](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/example/lib/main.dart)



## When unsure

Look up the class in the sources of the port you are targeting, and
check that the method exists in all three ports before using it. If the
user reports that something behaves differently in one port, that is
usually a bug in wxDart, not something to work around in the
application.
