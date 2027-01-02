# Changes to wxDart Native for the code generator

Most of wxDart Native (`lib/native/*.dart` and the C++ bridge in
`/Users/robert/FlutterApps/wx_bridge/`) is generated. A change made by hand
is overwritten by the next generator run unless the generator is changed
too. Every change to wxDart Native is therefore listed here, until the
generator has been adapted (then mark it ☑).

Per entry: date, file, class and method, old and new code (or signature),
reason.

## Open

- ☐ 2027-01-02 — `wxAboutBox(info, [parent])`, new in all ports, with `WxAboutDialogInfo` and `wxGenericAboutBox()`
  (`lib/generic/about_dialog.dart`, pure Dart). Hand-written, nothing to do for the generator: `utils.cpp` (exported
  `wxDartAboutBox`) and `lib/native/utils.dart` (`wxAboutBox`).
  - Web and Flutter show `wxGenericAboutBox()` (`lib/common_non_native/misc/about_box.dart`), Native calls `wxAboutBox()`.
  - macOS: the bridge opens the about panel itself if name, version, copyright, description and developers are all there
    is. `wxAboutBox()` of wxWidgets gives it the description without a font, a colour and an alignment: Helvetica,
    aligned left, and black in dark mode, too.
  - The bridge has to be built again: Dart needs the new function at the start. Built and tested on macOS.
    **Not compiled on Windows and Linux.**

- ☐ 2027-01-01 — Code after an `await` (and in `then()`) goes on at once after an event handler. Hand-written,
  nothing to do for the generator: `core.cpp` (`wxDartApp::FilterEvent()`, exported
  `WxInstallDartAppWakeCallback`) and `lib/native/core.dart` (`_wxAppWakeCallback`).
  - Reason: Dart runs microtasks only after an event of its own, not after a handler called by wxWidgets. Such
    code waited until something else happened: an image pasted in Paint came after 27 s, with the next click.
  - wxWidgets calls `FilterEvent()` before it handles an event; Dart then starts an empty timer, one at a time.
    Left out are idle, update UI and paint events: an idle event would cause the next one.
  - Applications no longer need `Timer.run(() {})` for this. The bridge has to be built again: Dart needs the new function.
  - Built and tested on Windows. **Not compiled on macOS and Linux.**

- ☐ 2027-01-01 — `WxPopupTransientWindow`: the event PopupWindowDismiss is sent when wxWidgets has
  closed the popup (click elsewhere, focus lost, another window activated). Hand-written, nothing to do for
  the generator: `core.h`, `core.cpp`, `MyPopupTransientWindow::OnDismiss()` in place of `ProcessLeftDown()`.
  - Reason: wxMSW never calls `ProcessLeftDown()`. The ribbon did not learn that the popup of a minimised
    panel had gone, and its controls stayed in the hidden popup. In the other ports of wxWidgets
    it was called for clicks inside the popup, too, and not when the focus was lost.
  - The popup is closed already when the event comes: `veto()` has no effect in wxDart Native
    (in Web and Flutter it keeps the popup open).
  - Built and tested on Windows. **Not compiled on macOS and Linux**; to be tried there: choosing in
    the list of a ribbon gallery, and a click beside the popup of a minimised panel.

- ☐ 2026-12-31 — `WxGraphicsContext.setBrushWithLinearGradient(x1, y1, x2, y2, stops)`
  and `setBrushWithRadialGradient(startX, startY, endX, endY, radius, stops)`
  with the new class `WxGraphicsGradientStops` (`lib/common/graphics_gradient.dart`,
  pure Dart, all ports; `WxPDFGraphicsContext` has both too).
  - Hand-written, nothing to do for the generator: `utils.cpp` (exported
    `wxGraphicsContextSetBrushWithLinearGradient`,
    `wxGraphicsContextSetBrushWithRadialGradient`) and `lib/native/utils.dart`
    (bindings, extension `WxGraphicsContextGradients`). If they are generated one
    day as methods: as for the curves below, remove these and put `@override` in
    `common/pdf/pdf_graphics_context.dart`.
  - wxWidgets, Direct2D: `wxD2DRadialGradientBrushResourceHolder` uses the start
    as the centre of the circle, it should be the end (`x2`, `y2`), as with Cairo
    and Core Graphics. wxWidgets was not changed: `utils.cpp` exchanges the points
    on Windows. If wxWidgets is corrected, that `#ifdef __WXMSW__` has to go.
  - Built and tested on Windows (Direct2D). **Not compiled on macOS and Linux**:
    the bridge has to be built again there, together with the curves below.

- ☐ 2026-12-31 — `WxGraphicsContext.setPenWithRadialGradient(…, outerColour,
  innerColour, …)` has the colours the wrong way round in Native: the outer one
  is in the centre. Found, not changed. **Generated, the generator must be changed**:
  `gdi.cpp`, `wxGraphicsContextSetPenWithRadialGradient`:
  - old: `RadialGradient(startX,startY,endX,endY,radius,outerColour,innerColour)`
  - new: `RadialGradient(startX,startY,endX,endY,radius,innerColour,outerColour)`
  - Reason: wxWidgets takes the colour at the start first (`oColor`: origin,
    not outer). Web, Flutter and the PDF go by the names.

- ☐ 2026-12-31 — `WxGraphicsPath.addCurveToPoint(cx1, cy1, cx2, cy2, x, y)` and
  `addQuadCurveToPoint(cx, cy, x, y)`, as in wxWidgets. Web and Flutter have both.
  - Hand-written, nothing to do for the generator: `utils.cpp` (exported
    `wxGraphicsPathAddCurveToPoint` and `wxGraphicsPathAddQuadCurveToPoint`) and
    `lib/native/utils.dart` (their bindings and the extension
    `WxGraphicsPathCurves`).
  - Better in the long run: generate both as methods of `WxGraphicsPath`
    (`gdi.dart`, `gdi.cpp`). Then remove the two C++ functions, the bindings and the
    extension, and put `@override` in place of the two
    `// ignore: annotate_overrides` in `common/pdf/pdf_graphics_path.dart`. Until then the extension
    itself passes calls on to a `WxPDFGraphicsPath`, since methods of an
    extension are not virtual.
  - Built and tested on Windows (Direct2D). **Not compiled on macOS and
    Linux**: the bridge has to be built again there, wxDart Native does not
    start without the new functions.

- ☐ 2026-12-30 — no horizontal scrollbar in a `WxScrolledWindow` that has only
  `wxVSCROLL`, as in Web. Hand-written, nothing to do for the generator:
  `core.cpp`, class `MyScrolledWindow`.
  - `OnSize()`: `SetScrollbars( 0, 10, 0, …)` instead of `SetScrollbars( 10, 10, 0, …)`.
  - `ScrollPixels()` divided by the unit, which may now be 0: a direction
    without a unit keeps its position, and so does -1, as in Flutter.

- ☐ 2026-12-29 — `WxBitmap.fromRGBA(width, height, rgba)` and
  `WxBitmap.updateRGBA(rect, rgba)`: a bitmap from RGBA data and new pixels for
  a rectangle of it, converted in C++ and without `WxImage`. Web and Flutter
  have both.
  - Hand-written, nothing to do for the generator: `utils.cpp`
    (`wxDartWriteRGBA()`, exported `wxBitmapConstructorFromRGBA` and
    `wxBitmapUpdateRGBA`) and `lib/native/utils.dart` (their bindings,
    `_wxCreateBitmapFromRGBA()` and the extension `WxBitmapUpdateRGBA`).
    The generator must not emit the two C++ functions as well.
  - **Generated, the generator must be changed**: `lib/native/gdi.dart`, class
    `WxBitmap`, a constructor before `WxBitmap.fromImage` (a constructor cannot
    be in an extension; entered by hand, with the consent of the user):
    ```dart
    // new
    WxBitmap.fromRGBA( int width, int height, Uint8List rgba ) : super._defaultConstructor() {
      nativeHandle = _wxCreateBitmapFromRGBA( width, height, rgba );
      attachFinalizer();
    }
    ```
    No change in `gdi.cpp`.
  - Reason: one changed line in an image of 4000 x 3000 pixels made its whole
    bitmap again. Windows (Athlon 3050U), 4000 x 3000: `fromImage` 85 ms,
    `fromRGBA` 47 ms, `updateRGBA` of 440 x 340 pixels 0.2 ms.
  - The colours are multiplied with alpha where `wxHAS_PREMULTIPLIED_ALPHA` is
    defined (Windows, macOS), not for GTK.
  - Tested on Windows (pixels read back; clipping at the edges; bitmaps without
    alpha and from `WxMemoryDC`). **Not compiled on macOS and Linux**: the
    bridge has to be built again there, wxDart Native does not start without
    the new functions.
  - Windows: `mingw32-make -f makefile.win BUILD=release SHARED=0 MONOLITHIC=1`.

- ☐ 2026-12-27 — `WxNonOwnedWindow.isBeingDeleted()` after the window has gone
  (after an `await`, in a timer or a callback) reads freed memory: it asks the
  C++ object. `dispose()` is called from the C++ destructor and can remember it.
  - **Generated, the generator must be changed**: `lib/native/windows.dart`,
    class `WxNonOwnedWindow`:
    ```dart
    // old
    bool isBeingDeleted( ) {
      return _wxNonOwnedWindowIsBeingDeleted( nativeHandle  );
    }
    // new
    bool _disposed = false;

    @override
    void dispose() {
      _disposed = true;
      super.dispose();
    }

    bool isBeingDeleted( ) {
      return _disposed || _wxNonOwnedWindowIsBeingDeleted( nativeHandle  );
    }
    ```
  - Web and Flutter keep a flag already. wxoffice does the same in its own
    windows until then (mixin `WoWindowGone` in `wo_shell`, to be removed).

- ☐ 2026-12-27 — `WxGraphicsContext` draws with Direct2D on Windows (was GDI+),
  GDI+ only if there is no Direct2D. macOS and Linux are unchanged.
  - Hand-written: `core.h`, `core.cpp`: `wxDartGetGraphicsRenderer()` and
    `wxDartSetGraphicsFont()`, which keeps up to 256 Direct2D fonts (key: font
    data, colour, DPI); `wxFontAddPrivateFont()` empties them.
  - **Generated, the generator must be changed**: `gdi.cpp`, `wxGraphicsContext`:
    ```cpp
    // wxGraphicsContextConstructor: old, new
    return wxGraphicsContext::Create();
    return wxDartGetGraphicsRenderer()->CreateMeasuringContext();
    // wxGraphicsContextConstructorFromDC: old, new
    return wxGraphicsContext::Create( *dc );
    #ifdef __WXMSW__
        // MyPaintDC is a wxAutoBufferedPaintDC, a memory DC
        return wxDartGetGraphicsRenderer()->CreateContext( *static_cast<const wxMemoryDC*>( reinterpret_cast<MyPaintDC*>( dc ) ) );
    #else
        return wxGraphicsContext::Create( *dc );
    #endif
    // wxGraphicsContextConstructorFromMemoryDC: old, new
    return wxGraphicsContext::Create( *dc );
    return wxDartGetGraphicsRenderer()->CreateContext( *dc );
    // wxGraphicsContextSetFont: old, new
    nativeHandle->SetFont( font == nullptr ? wxNullFont : *font, wxColour( ... ) );
    wxDartSetGraphicsFont( nativeHandle, font == nullptr ? wxNullFont : *font, wxColour( ... ) );
    ```
  - Reason: even distances between words and letters. Slower than GDI+ for
    text on an Athlon 3050U (a page: 16 to 21 ms instead of 8 to 12 ms); other
    graphics hardware not measured.
  - Difference: `wxCOMPOSITION_SOURCE` is not supported by Direct2D
    (`setCompositionMode()` returns false), as it was by GDI+.

- ☑ 2026-12-27 — Crash at the end on Windows, `core.cpp` and `utils.cpp`
  (both hand-written, no generator change; to be copied to the other machines).
  Every app crashed when it ended (0xC0000005, then 0xC000041D), and only the
  crash ended it: after `app.dispose()` the message loop of the Flutter runner
  was still running, with its window hidden. Three causes, one behind the other:
  - `WxAppDestructor`: `wxApp::CleanUp()` sets `wxTheApp` to null, but the
    `WH_GETMESSAGE` hook of wxWidgets (`wxIdleWakeUpModule`) stays installed,
    as wxDart never calls `wxEntryCleanup()`, and uses `wxTheApp` for every
    message. On Windows the app is therefore not deleted any more, and
    `wxApp::SetInstance( nativeHandle )` follows the clean-up.
  - `WxAppRun`: new `wxDartCloseFlutterWindow()`, posts `WM_CLOSE` to the
    window of the runner (class `FLUTTER_RUNNER_WIN32_WINDOW`), like
    `wxDartCloseFlutterWindows()` for GTK. `PostQuitMessage()` is not enough:
    the runner then crashes on `WM_PARENTNOTIFY` while it destroys its controller.
  - `wxGetNormalFont()`, `wxGetItalicFont()`, `wxGetSmallFont()` (all
    platforms): return a copy, `new wxFont( *wxNORMAL_FONT )`. They returned the
    stock font itself, which `WxFont.fromHandle()` owns, so it was deleted by
    wxWidgets and again by the finalizer (heap corruption, 0xC0000374).
  - Tested on Windows with wxoffice: start page closed 10 times, two documents
    opened and closed: exit code 0, no entry in the event log. Not tested:
    macOS, Linux (only the fonts change there).

- ☑ 2026-12-27 — `core.dart`, `WxClass.dispose()` (hand-written, no generator
  change): was empty, now destroys the C++ object if it belongs to the Dart object:
  ```dart
  void dispose() {
    if (hasFinalizer) {
      forceNativeDestroy();
    }
  }
  ```
  - Reason: a `WxInfoDC` was only destroyed by its finalizer. Until the
    garbage collector ran, hundreds of window DCs stayed open, and Windows
    updates each of them whenever a window is moved or resized. This made
    resizing slow. `WxDataViewRenderer.getInfoDC()` created one per cell.
  - `forceNativeDestroy()` detaches the finalizer and clears `ownsHandle`, so
    the object is destroyed only once. Event handlers (windows, timers, the app)
    attach no finalizer and are not destroyed by `dispose()`.
  - The shared code (dataview, ribbon) calls `dispose()` for its DCs.
    The bridge is unchanged.

- ☑ 2026-12-26 — `core.dart`, `setupWxCore()` (hand-written, no generator
  change): the function pointer of `wxGetSmallFont` was assigned to
  `_wxGetNormalFont`.
  ```dart
  // old
  _wxGetNormalFont = wxGetSmallFontPtr.asFunction<_WxGetSmallFont>();
  // new
  _wxGetSmallFont = wxGetSmallFontPtr.asFunction<_WxGetSmallFont>();
  ```
  - Reason: `wxNORMAL_FONT` was the small font, on Windows Arial 8 pt instead
    of Segoe UI 9 pt (labels of the ribbon tabs), and `wxSMALL_FONT` was never
    initialised (LateInitializationError on first use).
  - The bridge is unchanged. Tested on Windows at 125 %; not tested on macOS
    and Linux, where texts in `wxNORMAL_FONT` also change their size.

- ☐ 2026-12-26 — `core.h`, `core.cpp`, `MyWindow::Raise()` (new override, only
  `__WXMSW__`; `core.cpp` also includes `wx/msw/wrapwin.h`). Not generated, no
  change of the generator and none in Dart. **Not compiled or tried on
  Windows yet**; `libwxdart.dll` must be built again, and the copy in
  `lib/native/wx_bridge/` updated (`core.h`, `core.cpp`).
  ```cpp
  // old: not overridden, wxWindow::Raise()
  // new
  virtual void Raise() override;   // sets WS_CLIPSIBLINGS on the siblings,
                                   // then wxWindow::Raise() and Refresh()
  ```
  - Reason: the backstage of the ribbon was hidden by the main window on
    Windows. wxMSW leaves out WS_CLIPSIBLINGS, so the document painted over
    the backstage although that had been raised. The order in which the
    windows are created does not matter for this.

- ☑ 2026-12-25 — `menus.dart`, `WxMenu` and `WxMenuItem`: added by the user in
  the generator, bridge built. The names and signatures of wxDart Native
  hold for all ports; Flutter and Web were adapted:
  ```dart
  void enableItem( int id, bool enable )      // was { bool enable = true }
  bool isEnabled( int id )
  void checkItem( int id, bool check )        // Web had check()
  bool isChecked( int id )
  void setItemLabel( int id, String label )   // Web had setLabel()
  String getLabel( int id )                   // "" if there is no such item
  // WxMenuItem
  void setItemLabel( String label )
  ```

- ☑ 2026-12-24 — `gdi.cpp`, `wxMemoryDCGetBitmap()`: must be generated
  again as `wxMemoryDC_getBitmap()`, and the library built, because the
  method in `gdi.dart` is `_getBitmap` now. Until then every wxDart Native
  app fails at the start ("Failed to lookup symbol 'wxMemoryDC_getBitmap'").
  ```cpp
  // old
  wxBitmap* wxMemoryDCGetBitmap( MyMemoryDC* nativeHandle  )
  // new
  wxBitmap* wxMemoryDC_getBitmap( MyMemoryDC* nativeHandle  )
  ```
  - Done by the user on 2026-12-24. Tested on macOS with the new library: all
    functions that `lib/native` looks up are in it, page picture of wxoffice
    identical, 300 in a row without a crash.
  - `lib/native/wx_bridge/gdi.cpp` is up to date.

- ☑ 2026-12-24 — `gdi.dart`, `WxMemoryDC`: `useFinalizer: true`. The C++
  object was never deleted and kept its bitmap for ever.
  ```dart
  WxMemoryDC( int width, int height, { bool hasAlpha = true } ) : super._defaultConstructor() {
    nativeHandle = _wxMemoryDCConstructor( width, height, hasAlpha );
    attachFinalizer();      // new
  }
  ```
  - Tested on macOS in a copy with page pictures of wxoffice (`heap` showed all
    `MyMemoryDC` alive before, none after): memory after 400 pictures 2909 MB
    before, 174 MB after.
  - Generated by the user on 2026-12-24, measured again with that code on
    macOS: 175 MB after 400 pictures, no `MyMemoryDC` left.
  - `WxVariant` and `WxVectorVariant` have no finalizer either (small, and
    hardly used in `lib/native`); all other objects without one are owned by
    C++ or destroyed after the paint event. Not tested.

- ☑ 2026-12-24 — `gdi.dart`, `WxMemoryDC.getBitmap()` and
  `WxGraphicsContext.fromMemoryDC()`: `getBitmap()` ends the graphics
  contexts that draw into the DC. The DC learns of them from
  `fromMemoryDC()`. In the bridge only the name of a function changes.
  - `WxGraphicsContext.fromMemoryDC()`, last line of the constructor
    (`fromDC()` stays as it is):
    ```dart
    // old
    _theGraphicsContext = this;
    // new
    dc._graphicsContexts.add( this );
    ```
  - `WxMemoryDC`: the generated `getBitmap()` becomes private (`_getBitmap`,
    C++ name `GetBitmap`), the public one is `pureDart` in the generator of
    the class:
    ```dart
    final List<WxGraphicsContext> _graphicsContexts = [];

    WxBitmap getBitmap( ) {
      for (final gc in _graphicsContexts) {
        gc.forceNativeDestroy();
      }
      _graphicsContexts.clear();
      return _getBitmap();
    }
    ```
  - Reason: outside of a paint event nobody destroys the graphics context
    before the garbage collection, but some platforms finish drawing only
    then (Direct2D: `EndDraw()` in the destructor), so the bitmap could be
    empty or incomplete.
  - Second reason: `_theGraphicsContext` belongs to the paint event. A
    `fromMemoryDC()` within a paint handler replaces the context of the
    window there, which is then not destroyed at the end of the event.
  - The graphics context must not be used after `getBitmap()`.
  - `flush()` stays in all three ports (Web and Flutter have it since
    2026-12-24, it does nothing there).
  - Generated by the user on 2026-12-24 (`gdi.dart`; for the bridge see
    above). Tested on macOS with a changed copy of the bridge: page picture
    of wxoffice identical to the one before, 300 in a row without a crash.
    Not tested: Windows (Direct2D), Linux.

- ☑ 2026-12-24 — `utils.dart` (hand-written, no generator change): new
  extension `WxFileDataObjectStoreFiles` with
  `List<WxFileStoreFile> getStoreFiles()` for `WxFileDataObject`.
  ```dart
  return getFilenames().map( WxLocalFileStore.fileOf ).toList();
  ```
  - Reason: a dropped file is read in the same way in all ports (in a browser
    there is no path); wxoffice opens files dropped on its start page.
  - Web and Flutter have it as a method (`misc/data_object.dart`).
  - Only analyzed, not run.

- ☑ 2026-12-23 — `core.cpp` (hand-written, no generator change):
  `MyDropTarget::OnDragOver()` and `MyDropTarget::OnData()` give the
  suggested result to the event and return the result of the event, so that
  a handler can change it with `setResult()`.
  ```cpp
  // old
  HandleWindowEvent( event );
  return defResult;
  // new
  event.SetResult( defResult );      // before HandleWindowEvent()
  HandleWindowEvent( event );
  return event.GetResult();
  ```
  - Reason: on macOS wxWidgets suggests wxDragMove for data of other
    programs, which then may delete their text. A target that only copies
    sets `wxDRAG_RESULT_COPY`, one that refuses `wxDRAG_RESULT_NONE`
    (wxoffice M9.2). A handler that sets nothing sees no difference.
  - Web and Flutter do the same (`drop_target.dart`, `drop_source.dart`).
  - `lib/native/wx_bridge/core.cpp` is still the old version.
  - Tested on macOS; not tested: Windows, Linux.

- ☐ 2026-12-23 — optional, `wxTopLevelWindowSetIcons()` (`windows.cpp`):
  keep the alpha channel instead of making a mask of it, for smooth edges.
  The documentation of `wxIcon::CopyFromBitmap()` asks for a mask on
  Windows, but `wxBitmapToIconOrCursor()` (`src/msw/bitmap.cpp`) takes the
  alpha channel if there is one. Only a bitmap with neither needs help:
  wxWidgets makes light grey transparent there (the present code does not
  avoid that either). Read in the sources, not tested on Windows; the
  present code works according to the documentation.
  ```cpp
  wxIconBundle bundle;
  for (int size : { 16, 24, 32, 48, 64 }) {
      wxBitmap bitmap = icons->GetBitmap( wxSize(size,size) );
      if (!bitmap.IsOk()) continue;
      if (!bitmap.HasAlpha() && bitmap.GetMask() == nullptr) {
          wxImage image = bitmap.ConvertToImage();
          image.InitAlpha();      // opaque
          bitmap = wxBitmap( image );
      }
      wxIcon icon;
      icon.CopyFromBitmap( bitmap );
      bundle.AddIcon( icon );
  }
  nativeHandle->SetIcons( bundle );
  ```

- ☑ 2026-12-23 — `utils.dart` (hand-written, no generator change): new
  function `Future<WxBitmap?> wxLoadBitmapFromData( Uint8List data )`, after
  `wxLoadRGBAFromResource()`. Decodes an image file in memory (PNG, JPEG,
  GIF, BMP); null if it cannot. It writes a temporary file and reads it with
  `WxImage.fromFile( path, wxBITMAP_TYPE_ANY )`, as there is no binding for
  `wxInputStream`.
  - Reason: the pictures of a document (wxoffice M9.5). Web and Flutter have
    it too (`web/gdi/bitmap.dart`, `flutter/core/funcs.dart`).
  - Tested on macOS; not tested: Windows, Linux.

- ☑ 2026-12-23 — crash: a drop target on a `WxPanel` (and any other class
  than `WxWindow` itself). `MyDropTarget::m_window` is set only in
  `MyWindow::SetDropTarget()` (`core.cpp`); for the other classes it stays
  null, and `MyDropTarget::OnEnter()` crashes (SIGSEGV) as soon as something
  is dragged over the window. Found with `samples/data_objects`.
  - Generator, `windows.dart`, `genWindow`:
    ```dart
    genWindow.methods.add( Method('setDropTarget',[ Parameter('wxDropTarget', 'target', useNativeHandle: true, canBeNull: true) ],
      cFullLine: 'if (target != nullptr) ((MyDropTarget*) target)->m_window = nativeHandle;\n'
                 '    nativeHandle->SetDropTarget( target );' ));
    ```
  - Only `windows.cpp` changes. `MyWindow::SetDropTarget()` is then not
    needed any more, but does no harm.
  - Done by the user on 2026-12-23. Tested with the built bridge on macOS:
    drag and drop between two `WxPanel`s works with a composite.

- ☑ 2026-12-23 — `misc.dart` / `misc.cpp`: new classes
  `WxCustomDataObject`, `WxHTMLDataObject` and `WxDataObjectComposite`, new
  `WxDataFormat.fromId( String id )` and `WxDataObject.getPreferredFormat()`,
  and a bug fix in `WxDataObject.setData()`. Web and Flutter have all of
  them. Done on 2026-12-23: generator, `misc.dart`, `misc.cpp`, bridge.
  Still open: `MyTextDataObject` for Linux (below).
  - Reason: custom formats and several formats at once, for the clipboard
    and drag and drop (wxoffice M9).
  - Generator, `misc.dart`, `wxDataFormat` (before its `getId`):
    ```dart
    dataformat.namedConstructors.add( Method( 'fromId', [Parameter('String', 'id')] ) );
    ```
  - `wxDataObject`, in `dataObjectGetFormat`: a `Uint8List` can be a view of
    a larger buffer, then the old line gives the wrong size.
    ```dart
    // old: final size = data.buffer.lengthInBytes;
    final size = data.lengthInBytes;
    ```
  - `wxDataObject`, with the other methods:
    ```dart
    dataobject.methods.add( Method("getPreferredFormat",
      [Parameter('int', 'direction', castTo: 'wxDataObject::Direction', def: 'wxDATAOBJECT_DIR_GET')],
      returnValue: 'wxDataFormat', returnValueFromReference: true ) );
    ```
  - After `generators.add( bitmapdataobject );`:
    ```dart
    ClassGenerator customdataobject = ClassGenerator( 'wxCustomDataObject', 'wxDataObject', false, useFinalizer: true, hasDefaultConstructor: false );
    customdataobject.constructor.parameters.add( Parameter('wxDataFormat', 'format', useNativeHandle: true, byReference: true ) );
    customdataobject.pureDart = '''
    void setCustomData( Uint8List data ) {
      setData( getFormat(), data );
    }

    Uint8List getCustomData( ) {
      return getData( getFormat() ) ?? Uint8List( 0 );
    }
    ''';
    customdataobject.methods.add( Method("getFormat", [], returnValue: 'wxDataFormat', returnValueFromReference: true ) );
    customdataobject.methods.add( Method("getSize", [], returnValue: 'int') );
    generators.add( customdataobject );

    ClassGenerator htmldataobject = ClassGenerator( 'wxHTMLDataObject', 'wxDataObject', false, useFinalizer: true, hasDefaultConstructor: false );
    htmldataobject.constructor.parameters.add( Parameter('String', 'html') );
    htmldataobject.methods.add( Method("setHTML", [Parameter('String', 'html')]) );
    htmldataobject.methods.add( Method("getHTML", [], returnValue: 'String') );
    generators.add( htmldataobject );

    ClassGenerator dataobjectcomposite = ClassGenerator( 'wxDataObjectComposite', 'wxDataObject', false, useFinalizer: true, hasDefaultConstructor: false );
    dataobjectcomposite.pureDart = '''
    final List<WxDataObject> _objects = [];

    void add( WxDataObject object, { bool preferred = false } ) {
      _objects.add( object );
      _add( object, preferred );
    }

    WxDataObject? getObject( WxDataFormat format, { int direction = wxDATAOBJECT_DIR_GET } ) {
      for (final object in _objects) {
        if (object.isSupported( format, direction: direction )) return object;
      }
      return null;
    }
    ''';
    dataobjectcomposite.methods.add( Method("_add", 
      [Parameter('wxDataObject', 'object', useNativeHandle: true ), Parameter('bool', 'preferred')],
      cFullLine: 'wxDataObjectSimple *simple = dynamic_cast<wxDataObjectSimple*>( object );\n'
                 '    wxCHECK_RET( simple, "only simple data objects can be added" );\n'
                 '    nativeHandle->Add( simple, preferred );' ) );
    dataobjectcomposite.methods.add( Method("getReceivedFormat", [], returnValue: 'wxDataFormat', returnValueFromReference: true ) );
    generators.add( dataobjectcomposite );
    ```
  - `getObject()` is `pureDart` with a list of the added objects, so that it
    returns the very Dart object that was added and not a new wrapper.
  - Linux needs a change by hand in `core.h` / `core.cpp` as well: there
    `MyTextDataObject` derives from `wxDataObject`, and
    `wxDataObjectComposite::Add()` takes only a `wxDataObjectSimple*`
    (`_add` shows an assert and the text is missing):
    ```cpp
    // core.h, in #ifdef __WXGTK__
    class MyTextDataObject : public wxDataObjectSimple
    // core.cpp
    MyTextDataObject::MyTextDataObject( const wxString &text ) : wxDataObjectSimple() {
        m_text = text;
        m_format = wxDataFormat( wxDF_TEXT );
        m_format.SetId( "text/plain;charset=utf-8");
        SetFormat( m_format );   // new: the composite asks GetFormat(), which is not virtual
    }
    ```
  - Ownership as in wxWidgets: `add()`, `WxDropTarget` and
    `WxClipboard.setData()` take over the C++ object. An object must not be
    passed twice, e.g. to two composites, and an added object must not be
    used once the composite is gone. No finalizer runs at present, so
    nothing is deleted twice.
  - Tried with copies of the generator and of the bridge: without the
    changes the generator gives exactly the present files, with them only
    these parts differ. Bridge built and called from Dart through FFI on
    macOS: formats, contents, `getObject()`, `getReceivedFormat()`, all
    right. Tested with the built bridge on macOS: the system
    clipboard (custom, HTML, bitmap, text, between two processes, HTML and
    text from another program) and, with the entry above, drag and drop.
    Not tried: Linux (the change of `MyTextDataObject` is not compiled),
    Windows.
  - Afterwards `samples/data_objects` runs in Native, too.

- ☐ 2026-12-23 — `lib/native/utils.dart` (hand-written, so nothing has to
  be done): new `extension WxFrameBackHeader on WxFrame { void
  enableBackHeader( { bool enable = true } ) {} }`, at the end of the file.
  - Reason: `WxFrame.enableBackHeader()` is new in all ports. It turns off
    the header with the back arrow of secondary frames in wxDart Web;
    Native has no such header, so it does nothing.
  - It is an extension because `WxFrame` is in the generated `windows.dart`.
    To have it in the class, add it to `WxFrame` as `pureDart` in the
    generator and remove the extension.

- ☑ 2026-12-23 — `WxStatusBar.setFieldsCount()`: the signature differed from
  Web and Flutter. Done by the user on 2026-12-23 in the generator,
  `windows.dart`, `windows.cpp` and the bridge, together with the
  protection for `setStatusWidths` called directly (below).
  - old: `void setFieldsCount( int count )`
  - new: `void setFieldsCount( { int count = 1, List<int>? widths } )`
  - Generator, `windows.dart`: the public method as `pureDart`, the wrapper
    private (as `_showModalSync`). The list goes through the existing
    `setStatusWidths` (`wxArrayInt` → `Pointer<Int32>`):
    ```dart
    // replaces: statusbar.methods.add( Method( "setFieldsCount", [Parameter('int', 'count' )] ) );
    statusbar.pureDart = '''
      void setFieldsCount( { int count = 1, List<int>? widths } ) {
        _setFieldsCount( count );
        if (widths != null) {
          setStatusWidths( List<int>.generate( getFieldsCount(), (i) => i < widths.length ? widths[i] : -1 ) );
        }
      }
    ''';
    statusbar.methods.add( Method( "_setFieldsCount", cName: 'SetFieldsCount', [Parameter('int', 'count' )] ) );
    ```
  - Why the list is filled up with -1: `wxStatusBarBase::SetStatusWidths()`
    reads one width per field, whatever `n` is (only an assert), so a
    shorter list is read beyond its end. Web and Flutter use -1 for the
    missing widths, too.
  - Recommended with it, the same protection for `setStatusWidths` called
    directly (`WxStatusBar`):
    ```dart
    cFullLine: 'wxCHECK_RET( widths_number == nativeHandle->GetFieldsCount(), "field number mismatch" );\n'
               '    nativeHandle->SetStatusWidths( widths_number, widths_ints );',
    ```
    `WxFrame.setStatusWidths` has the same problem (there the count is
    `nativeHandle->GetStatusBar()->GetFieldsCount()`, with a check that
    there is a status bar).
  - Do not rename `setStatusWidths`: `writeBeforeCpp()` in
    `class_generator.dart` leaves out the `wxArrayInt` loop only for this
    name; under another one the loop moves `widths_ints` before the call.
  - The exported function is now `wxStatusBar_setFieldsCount`: build the
    bridge again and use it together with the new `windows.dart`.
  - Native apps that call `setFieldsCount( 3 )` need
    `setFieldsCount( count: 3 )`.
  - Tried with a copy of the generator: only the status bar parts change,
    the Dart code has no analyzer errors, and the generated C functions
    give widths -2, 100, -1 in a small wxWidgets program (macOS). Not
    tried from Dart through FFI.

- ☐ 2026-12-22 — `lib/native/utils.dart` (hand-written, so nothing for the
  generator): new `void wxLoadBytesFromResource( String filename, void
  Function( Uint8List data ) returnBytes, { String subdir = "" } )`, next
  to `wxLoadStringFromResource()`; it looks in the same places (the
  resources directory, then the assets of the Flutter bundle) and reads
  the file with `readAsBytes()`. New in all three ports, for binary
  resources such as font files (wxoffice: text in WoPaint). Bridge
  unchanged.

- ☑ 2026-12-20 — `WxClipboard.getDataAsync()`: Web and Flutter can read
  the system clipboard only asynchronously, so all ports have
  `Future<bool> getDataAsync(WxDataObject data)`. Added by the user to the
  generated `WxClipboard` in `misc.dart` (body
  `return Future<bool>.value( getData( data ) );`); the temporary extension
  in `utils.dart` is gone. The generated `WxClipboard` (`misc.dart`,
  `misc.cpp`) and `wxGetClipboard()` (`utils.dart`, `utils.cpp`) are the
  user's generator output of 2026-12-20, not committed yet.

- ☐ 2026-12-20 — `lib/native/core.dart` (hand-written, so nothing for the
  generator; listed for completeness): new method `WxApp.usesCommandKey()`,
  after `getTextScale()`:
  `bool usesCommandKey() { return wxIsMac() || wxIsIOS(); }`. Same method in
  Web (the platform of the browser: Mac, iPhone, iPad) and Flutter (macOS,
  iOS, also in a browser). Tells whether shortcuts use the Command key, e.g.
  to show "⌘B" instead of "Ctrl+B"; `wxIsMac()` is false in a browser.

- ☐ 2026-12-20 — `lib/native/core.dart` (hand-written, so nothing for the
  generator; listed for completeness): new method `WxApp.getTextScale()`,
  after `isTouch()`:
  `double getTextScale() { return 1.0; }`. Same method in Web (the touch
  enlargement of the text of controls, 15/13 on finger devices) and
  Flutter (the text scaler of the system). wxDart Native leaves the text
  size to the system. Replaces the top-level `wxGetFontScale()` that was
  added to the hand-written `utils.dart` earlier the same day and is
  removed again.

- ☐ 2026-12-19 — Objects returned by value are never deleted (memory
  leak, large for images). For these functions the bridge returns a copy
  made with `new`, but the Dart side wraps it with `fromHandle`, which
  sets `ownsHandle = false` and attaches no finalizer, so the C++ object
  (with all pixels of an image) is never deleted:

  | Bridge function | Dart method | Class |
  | --------------- | ----------- | ----- |
  | `wxImageCopy` (gdi.cpp) | `WxImage.copy()` | `WxImage` |
  | `wxImageGetSubImage` | `WxImage.getSubImage()` | `WxImage` |
  | `wxImageScale` | `WxImage.scale()` | `WxImage` |
  | `wxBitmap_convertToImageSync` | `WxBitmap.convertToImage()` | `WxImage` |
  | `wxAnimationGetFrame` | `WxAnimation.getFrame()` | `WxImage` |
  | `wxDataFormatArrayGetFormat` (misc.cpp) | `WxDataFormatArray.getFormat()` | `WxDataFormat` |

  `WxFont`, `WxBitmap` and the like are reference counted in wxWidgets and
  windows are managed by wxWidgets, so their handling is right. `wxImage`
  and `wxDataFormat` are neither, and wxDart never receives a pointer or
  reference to one that wxWidgets keeps: the six methods above are the
  only callers of `WxImage.fromHandle` and `WxDataFormat.fromHandle`, the
  six bridge functions are the only ones that return these types, and all
  of them return a copy made with `new` (`wxImage`/`wxDataFormat` are
  returned by value in wxWidgets; `wxDataFormatArray::GetFormat` in
  `core.cpp` too). Nothing else creates a `WxImage` or `WxDataFormat` from
  a handle (no events, no casts, nothing in `core.cpp`). Fix in the
  generator: `fromHandle` of these two classes owns the object, as
  `WxFont.fromHandle` does:
  ```dart
    WxImage.fromHandle( Pointer handle ) : super._defaultConstructor() {
      nativeHandle = handle;
      attachFinalizer();
    }
  ```
  Found by matching every non-constructor bridge function that returns
  `new` (21) with its Dart caller; the other 15 are wrapped with a
  finalizer. (`wxSystemSettingsGet` returns `new`, but as a singleton.)
- ☐ 2026-12-19 — More strings passed to the bridge without being freed
  (each call leaks the string), hand-written or generated outside classes:
  - `utils.dart`: `wxLogError`, `wxLogWarning`, `wxLogMessage`,
    `wxLogStatus`, `wxLogDebug` (`text.toNativeUtf8()` directly in the
    call), `wxLaunchDefaultBrowser` (`url`). Fix:
    ```dart
    void wxLogError( String text ) {
      final textUtf8 = text.toNativeUtf8();
      _wxLogError( textUtf8 );
      malloc.free( textUtf8 );
    }
    ```
  - `glcontext.dart`, `transformFeedbackVaryings`: the strings in
    `varyingsPtr` are never freed (only the array): free each
    `varyingsPtr[i]` before `calloc.free(varyingsPtr)`.
    **Fixed 2026-12-20** (hand-written file, nothing for the generator):
    - old:
      ```dart
        int i = 0;
        for(final varying in varyings) {
          varyingsPtr[i] = varying.toNativeUtf8().cast<Int8>();
          i = i + 1;
        }
        glTransformFeedbackVaryings(program.getId(), count, varyingsPtr, bufferMode);
        calloc.free(varyingsPtr);
        return;
      ```
    - new:
      ```dart
        for (int i = 0; i < varyings.length; i++) {
          varyingsPtr[i] = varyings[i].toNativeUtf8().cast<Int8>();
        }
        glTransformFeedbackVaryings(program.getId(), varyings.length, varyingsPtr, bufferMode);
        for (int i = 0; i < varyings.length; i++) {
          malloc.free(varyingsPtr[i]);
        }
        calloc.free(varyingsPtr);
      ```
    - Also passes `varyings.length` instead of `count` to GL: a `count`
      larger than the list made GL read past the array. The parameter
      `count` stays (same signature in all ports) but is ignored.
  Checked and fine: the string lists of `WxRadioBox`, `WxChoice`,
  `WxListBox`, … (every element is freed), strings returned by the bridge
  (`wxStringToBuffer`, freed after `toDartString()` everywhere), and
  `malloc`/`calloc` buffers in the generated code (all freed).

- ☐ 2026-12-19 — Generator: string parameters are not freed in methods
  that return a value (memory leak). The generator emits
  `malloc.free( xUtf8 )` only in `void` methods; in a method that returns
  something it returns before freeing:
  ```dart
    int findString( String string, { bool caseSensitive = false } ) {
      final stringUtf8 = string.toNativeUtf8();
      return _wxListBoxFindString( nativeHandle, stringUtf8, caseSensitive );
    }
    WxMenuItem appendItem( int id, String item, { String help = "" } ) {
      final itemUtf8 = item.toNativeUtf8();
      final helpUtf8 = help.toNativeUtf8();
      final returnedNativeHandle = _wxMenuAppendItem( nativeHandle, id, itemUtf8, helpUtf8 );
      return WxMenuItem.fromHandle( returnedNativeHandle );
    }
  ```
  Fix in the generator: keep the result in a local, free, then return:
  ```dart
    int findString( String string, { bool caseSensitive = false } ) {
      final stringUtf8 = string.toNativeUtf8();
      final result = _wxListBoxFindString( nativeHandle, stringUtf8, caseSensitive );
      malloc.free( stringUtf8 );
      return result;
    }
    WxMenuItem appendItem( int id, String item, { String help = "" } ) {
      final itemUtf8 = item.toNativeUtf8();
      final helpUtf8 = help.toNativeUtf8();
      final returnedNativeHandle = _wxMenuAppendItem( nativeHandle, id, itemUtf8, helpUtf8 );
      malloc.free( itemUtf8 );
      malloc.free( helpUtf8 );
      return WxMenuItem.fromHandle( returnedNativeHandle );
    }
  ```
  Affected as of 2026-12-19 (45 strings in 32 methods, found by a script
  that looks for a `toNativeUtf8()` without a matching free in the same
  method):
  - `books.dart`: `addPage`, `insertPage`, `addSubPage`, `insertSubPage`
  - `controls.dart`: `isType`, `findString` (3×: lines 1206, 1406, 1744)
  - `controls2.dart`: `findString`
  - `gdi.dart`: `WxFont.setFaceName`
  - `glcontext.dart`: `doSomething`
  - `menus.dart`: `append`, `insert` (menu bar); `appendItem`,
    `appendCheckItem`, `appendRadioItem`, `appendSubMenu`, `insertItem`,
    `insertCheckItem`, `insertRadioItem`, `insertSubMenu` (both strings each)
  - `misc.dart`: `useLocaleName`, `compareStrings` (both strings)
  - `windows.dart`: `addTool`, `insertTool`, `addCheckTool`,
    `addRadioTool` (label and short help each), `addControl`,
    `insertControl`, `createTextSizer`, `createAppBar`,
    `createFloatingActionButton`
  Not leaks: the hand-written GL methods in `glcontext.dart` that free with
  `calloc.free` (same `free` as `malloc` in package:ffi).
- ☐ 2026-12-19 — Crash at the end on Linux (suspected), `core.cpp`,
  `WxAppRun`. **Prepared, not tested** (no Linux here; the GTK code was
  only syntax-checked with stub declarations; macOS builds unchanged).
  Crashes at the end of wxDart Native apps were also seen on Linux, not
  easy to reproduce. Suspicion, same pattern as Quit on macOS: after
  `wxTheApp->OnRun()` returned, `WxAppRun` closed the Flutter GTK windows
  with `gtk_window_close()` while still inside the native call from Dart;
  if that destroys the `FlView` and shuts down the Flutter engine at once,
  Dart aborts in `Dart_EnterIsolate`. Check with a backtrace
  (`coredumpctl gdb`): `Dart_EnterIsolate` / `DartIsolate::Shutdown` above
  `WxAppRun` → `gtk_window_close` confirms it.
  Change (hand-written code, no generator change): the loop moved
  unchanged into `static gboolean wxDartCloseFlutterWindows(gpointer)`
  (returns `G_SOURCE_REMOVE`), placed after `#include "gtk/gtk.h"`;
  `WxAppRun` now only calls `g_idle_add( wxDartCloseFlutterWindows,
  nullptr )`, so the windows are closed by the runner's GTK main loop
  after Dart has left `WxAppRun`.
  To test: build on Linux, quit apps many times (close button, menu
  Exit); an app must still end (the Flutter window is still closed, only
  later).

- ☐ **2026-12-19 — `lib/native/books.dart`, `WxFileDialog.getStoreFile()`
  and `getStoreFiles()`** (new, Dart only, no bridge change): the chosen
  file as a `WxFileStoreFile`, to read and write it in the same way in all
  ports (wxDart Web: the picked file / a download; Flutter and Native: the
  local file). Used by wxoffice (M1.6, File → Open, Save, Save as).
  - new, after `getPath()`:
    ```dart
    WxFileStoreFile? getStoreFile() {
      final path = getPath();
      return path.isEmpty ? null : WxLocalFileStore.fileOf( path );
    }

    List<WxFileStoreFile> getStoreFiles() {
      final file = getStoreFile();
      return file == null ? [] : [ file ];
    }
    ```
  - `WxLocalFileStore.fileOf(path)` is new in the shared
    `lib/common_web/file_store_*.dart` (not Native-specific).
  - Generator: emit the two methods for wxFileDialog (hand-written Dart, as
    for `showModal`). With `wxFileDialog::GetPaths()` generated,
    `getStoreFiles()` should map all paths (wxFD_MULTIPLE); Web and Flutter
    also have `getPaths()`, `getFilename()`, `getFilenames()`,
    `getDirectory()` and `getWildcard()`, which Native lacks so far (API
    rule: please generate them too).

- ☐ **2026-12-17 — `lib/native/windows.dart`, `WxWindow.close`**: parameter
  `force` made optional, as in wxWidgets (`Close(bool force = false)`) and in
  wxDart Web and Flutter.
  - old: `bool close( bool force ) {`
  - new: `bool close( [bool force = false] ) {`
  - body unchanged: `return _wxWindowClose( nativeHandle, force );`
  - Generator: emit C++ default arguments of `bool` parameters as optional
    positional Dart parameters with the same default (this probably affects
    other methods with default arguments as well).

- ☑ **2026-12-19 — `lib/native/utils.dart`, `WxUILocale` and
  `wxGetUILocale()`** (new): a placeholder in Dart only (the "C" locale,
  `useDefault()` returns false), so that wxoffice builds. wxDart Web and
  Flutter have the real class (`lib/common_non_native/misc/ui_locale.dart`).
  - Replace by the generated class (generator text agreed on 2026-12-19:
    `ClassGenerator('wxUILocale', ...)` with useDefault, useLocaleName,
    isSet, getSystemLocaleTag (`GetSystemLocaleId().GetTag`), isSupported,
    isDefault, getName, getLocaleTag (`GetLocaleId().GetTag`), getInfo,
    getLocalizedName, getLayoutDirection, compareStrings and the constants
    `wxLOCALE_*`, `wxMEASUREMENT_*`, `wxLayout_*`, `wxCompare_*`).
  - By hand: `wxUILocaleGet()` in `utils.cpp`
    (`const_cast<wxUILocale*>(&wxUILocale::GetCurrent())`),
    `wxGetUILocale()` in `utils.dart`, and `usesMetricSystem()`
    (`wxMeasurementSystem` is an `enum class`: map each value, as in
    `WxAppSetAppearance`).
  - Then delete the placeholder.
  - Done by the user on 2026-12-19 (generated in `misc.cpp`/`misc.dart`,
    getter in `utils.cpp`/`utils.dart`).
- ☑ **2026-12-19 — `wx_bridge/core.cpp`**: `wxAPPEARANCE_RESULT_CANNOT_CHANGE`
  is 0 in the bridge, 2 in Dart (all ports) and in wxWidgets
  (`Failure, Ok, CannotChange`).
  - old: `const int wxAPPEARANCE_RESULT_CANNOT_CHANGE = 0;`
  - new: `const int wxAPPEARANCE_RESULT_CANNOT_CHANGE = 2;`
  - Fixed by the user on 2026-12-19 (also in the copy `lib/native/wx_bridge/`).

- ☑ **2026-12-19 — `WxStaticBitmap.setBitmap()`** (new in Native; Web and
  Flutter have it): replaces the bitmap, as `wxStaticBitmap::SetBitmap(const
  wxBitmapBundle&)` (Native uses `wxGenericStaticBitmap`, which has it too).
  Needed by wxoffice to draw its icons again when the appearance changes
  between light and dark.
  - Generated by the user on 2026-12-19: `Method('setBitmap', [Parameter('wxBitmapBundle', 'bitmap', useNativeHandle: true, byReference: true)])`.

## Done

- ☑ 2026-12-19 — `WxFont.addPrivateFont()` / `loadPrivateFont()`: generated
  by the user (methods in `WxFont`, `gdi.dart`; lookup of
  `wxFontAddPrivateFont` in `setupWxUtils()`, `utils.dart`); the C
  function `wxFontAddPrivateFont` is hand-written in `core.cpp` (Core Text
  on macOS, `wxFont::AddPrivateFont` elsewhere). Tested with wxoffice on
  macOS: Liberation, Carlito and Caladea from the assets drawn by face
  name, Quit without crash. Not tested: Windows, Linux. The copy in
  `lib/native/wx_bridge/core.cpp` is not updated yet.

- ☑ 2026-12-19 — Crash on Quit (macOS), `core.cpp`, `wxDartApp`.
  Cmd+Q, Quit from the Dock or an Apple Event `quit` crashed every wxDart
  Native app (`SIGABRT` in `Dart_EnterIsolate` from
  `flutter::DartIsolate::Shutdown()`). Cause: `WxAppConstructor` sets
  `wxApp::sm_isEmbedded` only after `wxEntryStart()`, so wxWidgets has
  already made its `wxNSAppController` the delegate of `NSApp`. Its
  `applicationShouldTerminate:` answers "now", `NSApp` posts
  `NSApplicationWillTerminate`, and the Flutter engine shuts down its
  isolate while Dart is still running inside `WxAppRun` → `wxApp::OnRun()`.
  Closing the last window was never affected (the main loop ends, Dart
  returns, the app ends normally).
  Fix (hand-written code, no generator change): `wxDartApp` overrides the
  existing virtual `OSXOnShouldTerminate()`: it closes all top level
  windows with `Close(false)` (vetoable, so "unsaved changes?" still works;
  stops at the first veto) and returns `false`, i.e. the termination is
  cancelled and the app ends through the normal path when the last window
  is gone.
  ```cpp
  #ifdef __WXOSX__
      virtual bool OSXOnShouldTerminate() {
          wxWindowList windows( wxTopLevelWindows );
          for (wxWindowList::const_iterator i = windows.begin(); i != windows.end(); ++i) {
              wxWindow *win = *i;
              if (wxTopLevelWindows.Find( win ) && !win->IsBeingDeleted()) {
                  if (!win->Close( false ))
                      break;
              }
          }
          return false;
      }
  #endif
  ```
  Tested with wxoffice on macOS: Cmd+Q ×5, Apple Event quit ×2, Cmd+Q with
  three windows ×3, close button: no crash (before: 3 of 3 crashed). Not
  tested: a veto on Quit (wxoffice has no unsaved-changes prompt yet).
  Windows and Linux are not affected by this code (`#ifdef __WXOSX__`);
  for Linux see the open entry "Crash at the end on Linux".
  The copy in `lib/native/wx_bridge/core.cpp` is not updated yet.

- ☑ 2026-12-19 — `WxFont` face name: generated by the user (constructors
  with `faceName`, `getFaceName()`, `setFaceName()`; bridge `gdi.cpp`).
  Tested with wxoffice on macOS (the compare document of M2.5 drawn in
  Carlito/Calibri). Two remarks for the generator, still open:
  - `wxFontConstructor` passes `faceName` to `wxFontInfo::FaceName()` as
    `const char*`, which converts with the current locale, not UTF-8;
    `wxString::FromUTF8(faceName)` as in the other functions.
  - `setFaceName` returns `void`; wxWidgets, Web and Flutter return
    `bool` (API rule: identical signatures).

- ☑ **2026-12-19 — key events in `events.cpp`** (wxEVT_KEY_DOWN,
  wxEVT_KEY_UP, wxEVT_CHAR, wxEVT_CHAR_HOOK): shortcuts of wxoffice (char
  hook on the frame) failed with "Handle does not exist in
  wxKeyEventHandlerList" as soon as the focus was on a child window,
  because `OnKeyEvent()` passed `event.GetEventObject()` (the focused
  window) instead of the handler the callback was bound to. Fixed in the
  generator on 2026-12-19: the key events bind with
  `new wxTargetEventHandlerHolder( nativeHandle )` and `wxID_ANY`, and
  `OnKeyEvent()` passes `holder->GetTargetEvtHandler()`, like the command
  events. The Dart workaround in `wxKeyEventCallback()` is removed.
  Checked in wxoffice (macOS): Cmd+O, also after closing the Open dialog,
  and Cmd+O, Cmd+B, Cmd+A and typing with the focus in the font combo box.

- ☑ **2026-12-18 — `WxWindow.getBestSize()` and
  `WxWindow.getEffectiveMinSize()`**: wrappers of `wxWindow::GetBestSize()`
  and `wxWindow::GetEffectiveMinSize()`, both returning `WxSize`, not
  overridable from Dart (no VM event). wxDart Web has both, wxDart Flutter
  has them since 2026-12-18. Needed by the shared ribbon code
  (`lib/ribbon/ribbon_panel.dart`, `_ribbonBestSize`/`_ribbonMinSize` in
  `ribbon_art_internal.dart`): added to the generator on
  2026-12-18 (`windows.cpp`, `lib/native/windows.dart`).

