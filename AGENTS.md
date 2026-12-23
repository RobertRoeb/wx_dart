# Notes for AI coding assistants working with wxDart

This file is meant for AI assistants (Claude, Copilot, Cursor, ...) that
write or change code using wxDart, and for the humans instructing them.
Read it before writing wxDart code.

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
| `generic/`, `dataview/`, `ribbon/` | generic controls written in wxDart itself, e.g. `WxDataViewCtrl`, `WxRibbon`, `WxHeaderCtrl`, `WxRow`/`WxColumn` |

There are three separate packages on pub.dev, all generated from the single GitHub repository:
- `wx_dart` for the wxDart Flutter port
- `wx_dart_native` for the wxDart Native port bridging to wxWidgets
- `wx_dart_web` for the wxDart Web port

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

- Dart uses references everywhere, but this sometimes does not carry
  over from C++ so that a certain resource might be shared in wxDart
  Flutter and Web but automatically unshared in wxDart Native. This
  may affect WxFont, WxBitmap, WxMenuItem, WxToolbarItem and other 
  classes.
- All client data associated with any control is always stored in 
  Dart only, never transferred to C++ memory space (no waste)
- wxDart Flutter uses Flutter's own layout classes, and these are
  not activated by a call to WxWindow.layout(), but work by themselves.
  wxWindow.Layout() in wxWidgets is called by the size event handler,
  that means that if you override the size event handler and forget
  to call event.skip(), it will ruin the sizer based layout in wxDart Native,
  but not in wxDart Flutter  
- **Only `getMinSize()` may be overridden** in a class derived from a
  wxDart window. Other overrides of `WxWindow` methods are not called in
  wxDart Native. Use events instead.
- The only other places where overriding is allowed is WxApp.onInit()
  and WxApp.onExit() as well as WxTimer.notify()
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
  Also, WxBitmap.isOk() may indicate that the bitmap has not loaded yet,
  but you should use it for drawing with WxDC.drawBitmap() nonetheless.
  That way, the control gets informed that once the bitmap has been loaded,
  it needs to redraw.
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
- [Ribbon with MS Office Online look](https://raw.githubusercontent.com/RobertRoeb/wx_dart/refs/heads/main/gallery/ribbon/lib/main.dart): (`WxRibbonBar` with different tabs)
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

## Nomenclature

Overall, wxDart uses the exact API and nomenclature of the wxWidgets C++ GUI library. Since Dart demands that all class names start with a capital letter, all wxDart related classes use the capitalized prefix "Wx": 
* wxWindow becomes [WxWindow](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxWindow-class.html)
* wxBitmap becomes [WxBitmap](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxBitmap-class.html)

All primitive types are matched to their respective equivalents in Dart, so 
* wxString is mapped to String
* bool remains bool
* double remains double
* all integer types are mapped to int
* wxArrayInt is mapped to List\<int\>
* wxArrayString is mapped to List\<String\>
* wxClientDataObject and wxTreeItemData are mapped to dynamic
* wxVariant is mapped to dynamic (not actually used yet)
* wxVector\<wxVariant\> is mapped to List (not actually used yet)
* wxPointList is mapped to List\<WxPoint\>

All constants and enums are mapped to "const int" with a non-capitalized prefix "wx". That - unfortunately - loses 
run-time type checking, but this cannot be avoided since wxWidgets uses enumns with concrete values.
* wxALIGN_RIGHT stays wxALIGN_RIGHT
* *wxBLUE becomes wxBLUE
* *wxBLUE_PEN becomes wxBLUE_PEN
* *wxNORMAL_FONT becomes wxNORMAL_FONT
* wxID_OK stays wxID_OK
* xxx::NO_IMAGE becomes wxNO_IMAGE
* wxNullCursor becomes null
* wxNullBitmap becomes null
* wxNullFont becomes null
* wxDefaultPosition and wxDefaultSize remain the same
* wxTheApp stays wxTheApp

Some factory creators have become global functions (this might change):
* wxStandardPaths::Get() becomes wxGetStandardPaths()
* wxRendererNative::Get() becomes wxGetRendererNative()
* wxSystemSettings::Get() becomes wxGetSystemSettings()

The wxWidgets logging functions have been mapped to
* wxLogError( String text );
* wxLogWarning( String text );
* wxLogMessage( String text );
* wxLogStatus( WxFrame frame, String text );
* setLogTarget( WxTextCtrl? textCtrl );

## WxPoint and WxSize are final (constant)

[WxPoint](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxPoint-class.html) and 
[WxSize](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxSize-class.html)
are implemented as const classes, so their values cannot be changed. This allows the
use of wxDefaultPosition and wxDefaultSize in constructors as it is widely done in wxWidgets. 

[WxRect](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxRect-class.html), 
however, is not a constant class and can be used and changed like its C++ counterpart.
A noteworthy difference - valid for all of wxDart - is that Dart does reference counting for
every instance of every class. Use WxRect.fromRect() to create a deep copy. 

## Virtual functions and requesting size

It is usually enough to call
[WxWindow.setSize()](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxWindow/setSize.html) or
[WxWindow.setMinSize()](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxWindow/setMinSize.html)
to set the size request for a given window. However, since
it is quite common in wxWidgets C++ and wxPython to override
[WxWindow.getMinSize()](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxWindow/getMinSize.html), 
this sole function can be overridden in user code to allow more complex
size request calculation.
 
Other than WxWindow.getMinSize() no other method of WxWindow can be
overridden - the code will not get called in wxDart Native.

## Derived wxWindow and wxSizer classes

wxDart Native, wxDart Flutter and wxDart Web allow defining 'generic' classes,
i.e. classes written in pure wxDart. 
The entire [WxDataViewCtrl](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxDataViewCtrl-class.html)
group of classes is inplemented in pure wxDart, including its
events, the data models, the header controls and the main control.

Such generic controls can then be used in all three ports - 
like it is done with wxDataViewCtrl.

Likewise, wxDart allows the creation of generic sizers by composing existing ones. The
[WxTileSizer](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxTileSizer-class.html)
is a simple example of this and works with both wxDart Native and wxDart Flutter.

## Double buffering and background erasure

The wxWidgets C++ library was created many years ago when double buffering of window 
content to avoid flicker was an expensive operation. In particular the Windows port
still can show redraw flicker when not using a double buffering mechanism. 

wxDart hides this and provides built-in double buffering on all platforms (Windows, macOS,
Linux and Flutter). As a consequence of that, wxDart does not need a separate event or
function to clear the background (like it is done in the C++ library with the wxEraseEvent).

When drawing in an paint event handler, the background (i.e. the backing store) gets
automatically cleared to the window background. This may be a single colour or a more
complex background depending on the system, user setting, dark vs. light mode and the
particular window. You can overwrite this with e.g. pure white, a colour gradient or a 
bitmap in the paint handler.

## 2D and 3D drawing support

wxDart (and wxWidgets) use the original drawing API from the [WxDC](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxDC-class.html)
(= device context) group of classes and they use the GDI backend under
Windows which provides fastest drawing for simple geometries and text.

wxDart (and wxWidgets) also support a path based drawing API through the
[WxGraphicsContext](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxGraphicsContext-class.html)
group of classes. They use the Direct2D backend under Windows, CoreGraphics on MacOS, Cairo on
Linux and Impellar when using the Flutter backend and make best use of the system's GPU.

The [WxGLCanvas](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxGLCanvas-class.html) 
supports OpenGL (ES) through the native OpenGL API in wxDart Native
and using the flutter_angle project in wxDart Flutter. flutter_angle uses 
the ANGLE library on desktop platforms, OpenGL ES on mobile platforms and
WebGL on the Web. For maximum portability, a core OpenGL 4.1 (for macOS)
and OpenGL ES 3.1 and WebGL 2 API should be used.

wxDart works with the Dart version of [ThreeJS](https://pub.dev/packages/three_js)
on all platforms. wxDart Native uses its own renderer (which in turn uses wxGLContext)
and currently needs to use its own file loaders using synchronous file loading (see below).

## Printing

wxDart does not have built-in support for printing, however it now supports PDF output via a 
[WxPDFGraphicsContext](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxPDFGraphicsContext-class.html). 
Without further steps it uses the standard fonts of PDF, which only cover Western European
languages. For other characters embed TrueType fonts: read them with `WxPDFTrueTypeFont.parse()`
(e.g. from `wxLoadBytesFromResource()`) and pass them to `registerFont()`; a `WxFont` with that
face name then uses them.

You can export, share or save the PDF output (like any file output) on all
platforms using [wxExportDocument](https://pub.dev/documentation/wx_dart/latest/wx_dart/wxExportDocument.html).

## Resources or assets

Flutter and wxWidgets have the notion of assets or resources, i.e. files that will be used
by the application during execution, such as image files or HTML text. Flutter loads assets
asynchronously - potentially from a web server when using the Web variant - while wxWidgets
loads them directly. wxDart either hides this difference on the level of controls or
uses callbacks (which might get called sooner or later) in the 
[wxLoadImageFromResource](https://pub.dev/documentation/wx_dart/latest/wx_dart/wxLoadImageFromResource.html) and 
[wxLoadStringFromResource](https://pub.dev/documentation/wx_dart/latest/wx_dart/wxLoadStringFromResource.html)
functions.

Since version 0.9.11, resources loading occurs asynchronously on all platforms and also
wxDart Native support Flutter asset system.

In wxDart, resource or asset files need to be in the lib/assets directory and the
Flutter build system needs to be informed about them by adding them to the project's
pubspec.yaml file. If README.md and flutter.svg need to be used, they have to be
declared in the pubspec.yaml file of your project like this:

```yaml
  # To add assets to your application, add an assets section, like this:
  assets:
     - lib/assets/README.md
     - lib/assets/flutter.png
```

Such code is then needed to load the text file:

```dart
  void loadReadMe()
  {
    wxLoadStringFromResource( "README.md", (text) {
      // here is the text
      final readme = text;
    } );
  }
```
and likewise for an image

```dart
  void loadReadMe()
  {
    wxLoadImageFromResource( "flutter.png", (image) {
      // here is the WxImage
      final flutterImage = image;
    } );
  }
```

## Layout mechanism based on sizer class hierarchy

The system for laying out windows or controls on screen in wxWidgets is based on so called sizers deriving from the
[WxSizer](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxSizer-class.html)
base class (see [wxSizer overview](https://docs.wxwidgets.org/3.3/overview_sizer.html)).
The most often used sizers are wxBoxSizer, wxFlexGridSizer and wxStaticBoxSizer. Flutter
has its own, very similar system where e.g. a [Row](https://api.flutter.dev/flutter/widgets/Row-class.html)
corresponds to a [wxBoxSizer(wxHORIZONTAL)](https://docs.wxwidgets.org/3.3/classwx_box_sizer.html) in wxWidgets.

Therefore, all wxDart sizer classes have been implemented to internally use the corresponding Flutter classes
in wxDart Flutter, whereas they use the C++ wxSizer classes in wxDart Native. Both wxDart Flutter and wxDart
Native lay out the controls automatically when the parent (e.g. a dialog) is shown on screen.

When a layout is changed _after_ the parent window has been shown on screen (e.g. by adding a control or by
changing text with a different length) you need to call WxDialog.layout() or WxWindow.layout() which will
call the layout algorithm in wxDart.

## Using sizers within a scrolled window

On the desktop, sizers are typically used to determine the size of dialog window, which usually
do not use scrolling. On mobile devices with limited space, but also on desktop interfaces, the
classical modal dialog is use less frequently now and vertical scrolling is used to layout
controls. 

Therefore, [WxScrolledWindow](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxScrolledWindow-class.html) 
in both wxDart Flutter and wxDart Native has been adapted to
re-size the scrolling area (virtual area) to the size the sizers ask for and enable vertical
scrolling automatically. This is slightly different from the semantics in the C++ library,
but very convenient.

## WxBitmapBundle

Like the wxWidgets C++ library, wxDart supports resolution independent bitmaps through the
[WxBitmapBundle](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxBitmapBundle-class.html)
interface, i.e. a concrete [WxBitmap](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxBitmap-class.html) 
can be constructed from e.g. two different PNG files (16x16 and 32x32)
or from a single SVG file (which gets scaled to whatever resolution is needed).

## WxBitmapBundle.fromMaterialIcon()

wxDart Flutter and wxDart Native have built-in support for more than 2000 scalable icons from 
Google's Material icon set. The data is included automatically in wxDart Native and is part of
wxDart Flutter as well.

## Dark/Light mode and accent colour

Both wxDart Native and wxDart Flutter support dark and light modes. wxDart Flutter and wxDart Web additionally
support setting an accent colour programmatically to use a specfic main branding colour in your application.
The default is light blue.

## Event classes

[C++ event handling overview](https://docs.wxwidgets.org/3.3/overview_events.html)

A key feature of the wxDart event handling system is that it allows you to override
a base class behaviour as the derived class's event handler will be called first.
If you want the base class to then execute its original code, you need to call
WxEvent.skip(). This is particularly important when overriding the 
[WxSizeEvent](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxSizeEvent-class.html)
handler from the base class.

wxDart implements the "bind" interface of the wxWidgets event handling in both wxDart Native
and wxDart Flutter. System events like 
[WxPaintEvent](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxPaintEvent-class.html), 
[WxKeyEvent](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxKeyEvent-class.html) and 
[WxMouseEvent](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxMouseEvent-class.html)
are only sent to the actual window where they occur. All events deriving from
[WxCommandEvent](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxCommandEvent-class.html)
are propagated to their parent windows (if not intercepted before) until they finally reach a
top-level window such as [WxDialog](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxDialog-class.html)
or a [WxFrame](https://pub.dev/documentation/wx_dart/latest/wx_dart/WxFrame-class.html). 

One usage case for propagating events up to parent windows is that you might want to design
a dialog in an external GUI builder, then load the controls into
your dialog and react to events in that parent dialog. But propagation of command events to
parent windows is useful in many other situations.

When intercepting command events in parent windows, such as a WxDialog, a unique
id has to be assigned to the control and then used in the call to bind().

```dart
const int idTextCtrl = 300;

final dialog = WxDialog( parent, -1, "Dialog", size: WxSize( 500,600) );
final textctrl = WxTextCtrl( dialog, idTextCtrl );
dialog.bindTextEvent( (event) {
    // do something
},idTextCtrl);
```

If the event is intercepted in the control itself, then the default id of -1 is fine.

```dart
final textctrl = WxTextCtrl( parent, -1 );
textctrl.bindTextEvent( (event) {
    // do something
},-1);
```

Command events are typically sent from a control when the user e.g. clicked on a button,
entered text in a text field or chose an item in a tree control. 
Command events are not be sent by controls when they are changed
programmatically. There are two noteworthy exceptions in the wxWidgets C++
library (WxNotebook.setSelection() and WxTextCtrl.setValue()) but they have been 
changed in wxDart Native and wxDart Flutter.
