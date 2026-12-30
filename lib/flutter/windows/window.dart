// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------ create a proxy render object to catch size ------

/// @nodoc

typedef OnWidgetSizeChange = void Function(Size contentSize);

/// @nodoc

class ReportSizeRenderObject extends RenderProxyBox {
  ReportSizeRenderObject(this.onSizeChange);
  final OnWidgetSizeChange onSizeChange;

  @override
  void performLayout() {
    super.performLayout();
    if (child == null) return;
    if (!child!.hasSize) return;
    if (child!.size.width.isNaN) return;
    if (child!.size.height.isNaN) return;
    if (child!.size.width.isInfinite) return;
    if (child!.size.height.isInfinite) return; 
    onSizeChange(child!.size);
  }
}

/// @nodoc

class ReportSize extends SingleChildRenderObjectWidget {
  final OnWidgetSizeChange onSizeChange;
  const ReportSize({
    super.key,
    required this.onSizeChange,
    required Widget child,
  }) : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) {
    return ReportSizeRenderObject(onSizeChange);
  }
}

// ------------ WxCustomPainter --------------

/// @nodoc

class WxCustomPainter extends CustomPainter {

  // repaints whenever the window's _repaintNotifier changes, also during
  // layout, without rebuilding the widget tree
  WxCustomPainter( this.window, this.context ) : super( repaint: window._repaintNotifier );

  final WxWindow window;
  final BuildContext context;

  @override
  void paint(Canvas canvas, Size size)
  {
    canvas.save();
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.clipRect(rect);
    window._canvas = canvas;
    // for bitmaps on whole pixels, see WxDC.drawBitmap()
    final box = context.findRenderObject();
    if (box is RenderBox && box.attached && box.hasSize) {
      final m = canvas.getTransform();
      window._screenOrigin = box.localToGlobal( Offset.zero ) - Offset( m[12], m[13] );
    }
    canvas.save();
    WxPaintEvent event = WxPaintEvent(window);
    window.processEvent(event);
    canvas.restore();
    window._canvas = null;
    window._screenOrigin = null;
    canvas.restore();
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}

// ------------------------- wxWindow ----------------------

const int wxCENTRE = 0x0001;
const int wxCENTER = wxCENTRE;
const int wxCENTER_FRAME = 0x0000;
const int wxCENTRE_ON_SCREEN = 0x0002;
const int wxCENTER_ON_SCREEN = wxCENTRE_ON_SCREEN;
const int wxHORIZONTAL = 0x0004;
const int wxVERTICAL = 0x0008;
const int wxBOTH = wxVERTICAL | wxHORIZONTAL;
const int wxORIENTATION_MASK = wxBOTH;
const int wxBORDER_DEFAULT = 0;
const int wxBORDER_NONE = 0x00200000;
const int wxBORDER_STATIC = 0x01000000;
const int wxBORDER_SIMPLE = 0x02000000;
const int wxBORDER_RAISED = 0x04000000;
const int wxBORDER_SUNKEN = 0x08000000;
const int wxBORDER_DOUBLE = 0x10000000;
const int wxBORDER_THEME = wxBORDER_DOUBLE;
const int wxBORDER_MASK = 0x1f200000;
const int wxDEFAULT_CONTROL_BORDER = wxBORDER_SUNKEN;
const int wxVSCROLL = 0x80000000;
const int wxHSCROLL = 0x40000000;
const int wxCAPTION = 0x20000000;
const int wxALWAYS_SHOW_SB = 0x00800000;
const int wxTRANSLUCENT_WINDOW = 0x00100000;
const int wxTAB_TRAVERSAL = 0x00080000;
const int wxWANTS_CHARS = 0x00040000;
const int wxPOPUP_WINDOW = 0x00020000;
const int wxFULL_REPAINT_ON_RESIZE = 0x00010000;

const int wxBG_STYLE_ERASE = 0;
const int wxBG_STYLE_SYSTEM = 1;
const int wxBG_STYLE_PAINT = 2;
const int wxBG_STYLE_TRANSPARENT = 3;

const int wxTOUCH_NONE = 0;
const int wxTOUCH_HORIZONTAL_PAN_GESTURE = 0x0001;
const int wxTOUCH_VERTICAL_PAN_GESTURE = 0x0002;
const int wxTOUCH_PAN_GESTURES = wxTOUCH_VERTICAL_PAN_GESTURE | wxTOUCH_HORIZONTAL_PAN_GESTURE;
const int wxTOUCH_ZOOM_GESTURE = 0x0004;
const int wxTOUCH_ROTATE_GESTURE = 0x0008;
const int wxTOUCH_PRESS_GESTURES = 0x0010;
const int wxTOUCH_ALL_GESTURES = 0x001f;
const int wxTOUCH_RAW_EVENTS = 0x0020;

/// Main window class from which all window classes derive.
/// 
/// Some functions have no meaning in derived classes such as the scrolling
/// code for simple controls with no scrollbars. You can use [WxWindow]
/// directly for a custom window if no scrolling is required:
/// 
/// Example:
///```dart
/// // Derive new class from WxWindow
/// class MyWindow extends WxWindow {
///   MyWindow( WxWindow parent, int id ) : super( parent, id, wxDefaultPosition, wxDefaultSize, 0 )
///   {
///     // Bind paint handler to the paint event
///     bindPaintEvent(onPaint);
/// 
///     // Bind to mouse motion event
///     bindMotionEvent( onMotion );
///   }
/// 
///   // define new mouse motion event handler
///   void onMotion( WxMouseEvent event )
///   {
///     final pos = event.getPosition();
///     // do something in reaction to mouse movement
///   }
/// 
///   // define a new paint event handler
///   void onPaint( WxPaintEvent event )
///   {
///     // create paint device context during paint event
///     final dc = WxPaintDC( this );
/// 
///     // set a black pen to draw
///     dc.setPen( wxBLACK_PEN );
/// 
///     // draw something
///     dc.drawLine( 10, 10, 100, 100 );
///   }
/// }
/// ```
/// 
/// # Request size
/// 
/// It is usually enough to call [setSize] or [setMinSize]
/// to set the size request for a given window. However, since
/// it is quite common in wxWidgets C++ and wxPython to override
/// [getMinSize], this sole function can be overridden in user
/// code to allow more complex size request calculation.
/// 
/// Other than [getMinSize] no other method of [WxWindow] can be
/// overridden - the code will not get called in wxDart Native.
/// 
/// # Constants
/// 
/// These are used in the context of centering windows on screen or on 
/// other windows
/// 
/// | constant | value (meaning) |
/// | -------- | -------- |
/// | wxCENTRE | 0x0001 |
/// | wxCENTER | wxCENTRE |
/// | wxCENTER_FRAME | 0x0000 |
/// | wxCENTRE_ON_SCREEN | 0x0002 |
/// | wxCENTER_ON_SCREEN | wxCENTRE_ON_SCREEN |
/// 
/// These are used in the context of the orientation of windows
/// or items in sizer
/// 
/// | constant | value (meaning) |
/// | -------- | -------- |
/// | wxHORIZONTAL | 0x0004 |
/// | wxVERTICAL | 0x0008 |
/// | wxBOTH | wxVERTICAL | wxHORIZONTAL |
/// | wxORIENTATION_MASK | wxBOTH |
/// 
/// These are window flags or styles for many windows. Not all flags
/// or styles are supported in all windows or in all ports. Some of
/// the flags can be combined with others (which is why we cannot
/// use an enum in Dart). 
/// 
/// Window style have to be specified at window creation (mostly in 
/// the constructor) and usually cannot be change later on, at least
/// on some ports of wxDart.
/// 
/// | constant | value (meaning) |
/// | -------- | -------- |
/// | wxBORDER_DEFAULT | 0 (leave the decision to the platform ) |
/// | wxBORDER_NONE | 0x00200000 |
/// | wxBORDER_STATIC | 0x01000000 |
/// | wxBORDER_SIMPLE | 0x02000000 |
/// | wxBORDER_RAISED | 0x04000000 |
/// | wxBORDER_SUNKEN | 0x08000000 |
/// | wxBORDER_DOUBLE | 0x10000000 |
/// | wxBORDER_THEME | wxBORDER_DOUBLE |
/// | wxBORDER_MASK | 0x1f200000 |
/// | wxDEFAULT_CONTROL_BORDER | wxBORDER_SUNKEN |
/// | wxVSCROLL | 0x80000000 (use this flag to only allow vertical scrolling) |
/// | wxHSCROLL | 0x40000000 |
/// | wxCAPTION | 0x20000000 (mostly relevant for frame and dialog) |
/// | wxALWAYS_SHOW_SB | 0x00800000 (always show scrollbar, not supported on many platforms anymore) |
/// | wxTRANSLUCENT_WINDOW | 0x00100000 (special flag of translucent windows on macOS using NSVisualEffect) |
/// | wxTAB_TRAVERSAL | 0x00080000 |
/// | wxWANTS_CHARS | 0x00040000 (catch tab traversing characters) |
/// | wxPOPUP_WINDOW | 0x00020000 (a borderless window on top, usually dismissed with click outside) |
/// | wxFULL_REPAINT_ON_RESIZE | 0x00010000 (Repaint whole window when resizing, not just the parts uncovered) |
///
/// Flags for use with [setBackgroundStyle()]. Currently, wxDart sets these flags itself in the background
/// so this is for information only. In wxDart the background is always drawn into the window buffer. You
/// can paint over it, e.g. with a gradient or pure white.
///
/// | constant | value (meaning) |
/// | -------- | -------- |
/// | wxBG_STYLE_ERASE | 0 (disabled in wxDart) |
/// | wxBG_STYLE_SYSTEM | 1 (disabled in wxDart) |
/// | wxBG_STYLE_PAINT | 2 (the default in wxDart|
/// | wxBG_STYLE_TRANSPARENT | 3 (chosen for translucent windows) |
///
/// Showing and enabling interface
/// * [show]
/// * [hide]
/// * [isShown]
/// * [enable]
/// * [disable]
/// * [isEnabled]
/// 
/// Refresh/update display
/// * [refresh]
/// * [freeze]
/// * [thaw]
/// 
/// Close/destroy/delete interface
/// * [dispose]
/// * [destroy]
/// 
/// Child window interface
/// * [getChildCount]
/// * [getChild]
/// * [getParent]
/// * [findWindow]
/// * [destroyChildren]
/// 
/// Reparent
/// * [reparent]
/// 
/// Position, sizing and hints
/// * [setSize]
/// * [setClientSize]
/// * [setMinSize]
/// * [getSize]
/// * [getMinSize]
/// * [setPosition]
/// * [getPosition]
/// * [setPositionAndSize]
/// * [getClientSize]
/// * [getVirtualSize]
/// * [setVirtualSize]
/// 
/// Mouse capture
/// * [captureMouse]
/// * [releaseMouse]
/// * [hasCapture]
/// 
/// Cursor 
/// * [setCursor]
/// * [getCursor]
/// 
/// Drag and drop (target)
/// * [setDropTarget]
/// 
/// Tooltip
/// * [setToolTip]
/// * [unsetToolTip]
/// * [getToolTipText]
/// 
/// Sizer
/// * [setSizer]
/// * [setSizerAndFit]
/// * [getSizer]
/// * [layout]
/// 
/// Focus
/// * [setFocus]
/// * [hasFocus]
/// * [acceptsFocusFromKeyboard]
/// * [acceptsFocus]
/// * [setCanFocus]
/// * [disableFocusFromKeyboard]
/// * [acceptsFocusRecursively]
/// * [isFocusable]
/// * [canAcceptFocusFromKeyboard]
/// * [canAcceptFocus]
/// 
/// Font and colour
/// * [setFont]
/// * [getTextExtent]
/// * [setForegroundColour]
/// * [getForegroundColour]
/// * [useForegroundColour]
/// * [setBackgroundColour]
/// * [getBackgroundColour]
/// * [useBackgroundColour]
/// 
/// # Events emitted
/// 
/// [Size](/wxdart/wxGetSizeEventType.html) event gets sent when the window changes size. |
/// | ----------------- |
/// | void bindSizeEvent( void function( [WxSizeEvent] event ) ) |
/// | void unbindSizeEvent() |
/// 
/// [Paint](/wxdart/wxGetPaintEventType.html) event gets sent when the window needs to be redrawn. |
/// | ----------------- |
/// | void bindPaintEvent( void function( [WxPaintEvent] event ) ) |
/// | void unbindPaintEvent() |
/// 
/// # Key events
/// 
/// [KeyDown](/wxdart/wxGetKeyDownEventType.html) event gets sent when the user hits a key. |
/// | ----------------- |
/// | void bindKeyDownEvent( void function( [WxKeyEvent] event ) ) |
/// | void unbindKeyDownEvent() |
/// 
/// [KeyUp](/wxdart/wxGetKeyUpEventType.html) event gets sent when the user releases a key. |
/// | ----------------- |
/// | void bindKeyUpEvent( void function( [WxKeyEvent] event ) ) |
/// | void unbindKeyUpEvent() |
/// 
/// [Char](/wxdart/wxGetCharEventType.html) event gets sent when a full character has been entered. |
/// | ----------------- |
/// | void bindCharEvent( void function( [WxKeyEvent] event ) ) |
/// | void unbindCharEvent() |
/// 
/// # Mouse events
/// 
/// [LeftDown](/wxdart/wxGetLeftDownEventType.html) event gets sent when the left mouse button has been pressed. |
/// | ----------------- |
/// | void bindLeftDownEvent( void function( [WxMouseEvent] event ) ) |
/// | void unbindLeftDownEvent() |
/// 
/// [LeftDClick](/wxdart/wxGetLeftDClickEventType.html) event gets sent when the left mouse button has been double pressed. |
/// | ----------------- |
/// | void bindLeftDClickEvent( void function( [WxMouseEvent] event ) ) |
/// | void unbindLeftDClickEvent() |
/// 
/// [LeftUp](/wxdart/wxGetLeftDownEventType.html) event gets sent when the left mouse button has been released. |
/// | ----------------- |
/// | void bindLeftUpEvent( void function( [WxMouseEvent] event ) ) |
/// | void unbindLeftUpEvent() |
/// 
/// Same for right (bindRightDownEvent()) and middle (bindMiddleDownEvent()) mouse button.
/// 
/// [Motion](/wxdart/wxGetMotionEventType.html) event gets sent when the mouse moves over window. |
/// | ----------------- |
/// | void bindMotionWindowEvent( void function( [WxMouseEvent] event ) ) |
/// | void unbindMotionWindowEvent() |
/// 
/// [MouseWheel](/wxdart/wxGetMouseWheelType.html) event gets sent when the mouse wheel has been scrolled |
/// | ----------------- |
/// | void bindMouseWheelEvent( void function( [WxMouseEvent] event ) ) |
/// | void unbindMouseWheelEvent() |
/// 
/// [EnterWindow](/wxdart/wxGetEnterWindowEventType.html) event gets sent when the mouse enters the window. |
/// | ----------------- |
/// | void bindEnterWindowEvent( void function( [WxMouseEvent] event ) ) |
/// | void unbindEnterWindowEvent() |
/// 
/// [LeaveWindow](/wxdart/wxGetLeaveWindowEventType.html) event gets sent when the mouse leaves the window. |
/// | ----------------- |
/// | void bindLeaveWindowEvent( void function( [WxMouseEvent] event ) ) |
/// | void unbindLeaveWindowEvent() |
/// 
/// # Focus events
/// 
/// [SetFocus](/wxdart/wxGetSetFocusEventType.html) event gets sent when the window received the focus. |
/// | ----------------- |
/// | void bindSetFocusEvent( void function( [WxFocusEvent] event ) ) |
/// | void unbindSetFocusEvent() |
/// 
/// [KillFocus](/wxdart/wxGetKillFocusEventType.html) event gets sent when the window lost the focus. |
/// | ----------------- |
/// | void bindKillFocusEvent( void function( [WxFocusEvent] event ) ) |
/// | void unbindKillFocusEvent() |
/// 
/// # System colour and display resolution changes
/// 
/// [SysColourChanged](/docs/wxdart/wxGetSysColourChangedEventType.html) event gets sent when themes or light/dark mode have changed. |
/// | ----------------- |
/// | void bindSysColourChangedEvent( void function( [WxSysColourChangedEvent] event ) ) |
/// | void unbindSysColourChangedEvent() |
/// 
/// [DPIChanged](/docs/wxdart/wxGetDPIChangedEventType.html) event gets sent when the screen resolution changes. Also when a window gets dragged between different monitors. |
/// | ----------------- |
/// | void bindDPIChangedEvent( void function( [WxDPIChangedEvent] event ) ) |
/// | void unbindDPIChangedEvent() |
/// 
/// # Idle event 
/// 
/// [Idle](/wxdart/wxGetIdleEventType.html) event gets sent when the system is idle. Good moment to update your UI. |
/// | ----------------- |
/// | void bindIdleEvent( void function( [WxIdleEvent] event ) ) |
/// | void unbindIdleEvent() |


class WxWindow extends WxEvtHandler {
  /// Creates a custom window with given parent, id, size and style
  WxWindow( this._parent, this._id, this._position, this._size, this._style )
  {
    if (_parent != null)
    {
      _parent!.addChild( this );
      if ((_position.x != -1) || (_position.y != -1))
      {
        if (_parent!._scrollOwnerWindow != null)
        {
          final xoff = _parent!._scrollOwnerWindow!.getDeviceOffsetX();
          final yoff = _parent!._scrollOwnerWindow!.getDeviceOffsetY();
          _position = WxPoint( _position.x + xoff, _position.y + yoff );
        }
      }
    }
    _initialSize = _size;

    if (_id == wxID_ANY) {
      _id = _wxNewControlId();
    }
  }

  final GlobalKey _widgetKey = GlobalKey();
  GlobalKey _getWidgetKey() {
    return _widgetKey;
  }

  final List<WxWindow> _children = [];
  WxWindow? _parent;
  WxScrolledWindow? _scrollOwnerWindow;
  Canvas? _canvas;        // only valid during OnPaint();
  Offset? _screenOrigin;  // likewise, see WxDC.drawBitmap()

  List <WxEvtHandler>? _eventHandlers;

  WxPoint _position;
  // True from setPosition() & co. or reparent() until the window has been
  // built again, see getPosition()
  bool _positionSetSinceBuild = false;
  // True from setSize() & co. until the window has been built again: the
  // size Flutter laid out last is out of date, see getSize()
  bool _sizeSetSinceBuild = false;
  WxSize _size;
  late WxSize _initialSize;
  // The size set with setMinSize(), null if none was set. _initialSize is
  // also the size requested by setSize() & co. for the layout, which must
  // not change the minimum size (e.g. a ribbon gallery that its panel made
  // larger would not get smaller again).
  WxSize? _minSize;
  int _deviceOffsetX = 0;
  int _deviceOffsetY = 0;
  int _id;
  int _style;
  int _touchEventMask = 0;
  bool _hidden = false;
  bool _disabled = false;
  bool _frozen = false;
  bool _hasBeenBuiltWithinSizer = false;
  WxCursor ?_cursor;
  bool _captureMouse = false;
  WxSizer? _sizer;
  WxColour? _backgroundColour;
  WxColour? _foregroundColour;
  WxFont? _font;
  int _backgroundStyle = wxBG_STYLE_ERASE;
  bool _blockScrollEvents = false;
  WxSize _virtualSize = wxDefaultSize;
  Timer? _doubleClickTimer;
  bool _hasRecentlyClicked = false;
  // where and with which buttons the last click began (a double click
  // needs the second one near it, with the same button)
  Offset _lastClickPosition = Offset.zero;
  int _lastClickButtons = 0;
  // the buttons of the press, for the release (whose buttons are 0)
  int _pressedButtons = 0;
  bool _hasFocus2 = false; // 2 in order to avoid accidentally overriding it
  FocusNode? _focusNode;
  bool _focusPending = false;   // setFocus() was called before the focus node existed
  bool _disableAcceptsFocusFromKeyboard = false;
  bool _acceptsFocus = true;
  bool _lastButtonWasright = false;
  WxWindow? _sliverView;
  bool _hasSentWindowCreateEvent = false;
  int _centreOnParent = 0;
  WxDropTarget? _dropTarget;
  WxDropSource? _dropSource;
  DropzoneViewController? _dropZoneController;
  String? _tooltip;
  String _label = "";
  final ValueNotifier<int> _repaintNotifier = ValueNotifier<int>( 0 );

  /// Gets called before the window is destroyed and can be used to e.g.
  /// close a database or network connection or to stop a [WxTimer].
  /// 
  /// Does cleanup of the window and calls [dispose] on all child windows.
  /// 
  /// Don't forget to call super.dispose() when overriding.
  @override
  void dispose() {
    _doubleClickTimer?.cancel();
    _textInputConnection?.detach();
    // the children first: a focus node that goes hands the focus to one of
    // them, which could not give it back without its parent in the tree
    for (final child in _children) {
      child.dispose();
    }
    if (_focusNode != null) {
      _focusNode!.dispose();
    }
    super.dispose();
  }

  /// Deletes this window and removes it from the parent's child window list.
  /// 
  /// Will also call [dispose] on this window and from there all child windows.
  bool destroy() {
    if (_parent != null) {
      _parent!.removeChild(this);
    }
    dispose();
    return true;
  }

  /// Removes this window from its current parent and inserts
  /// it into [newParent]
  void reparent( WxWindow newParent ) {
    if (_parent != null) {
      _parent!.removeChild(this);
    }
    newParent.addChild( this );
    _parent = newParent;
    // (a position set before, not one a sizer gave it)
    _positionSetSinceBuild = _position.x != -1 || _position.y != -1;
    _setState();
  }

  /// Deletes all child windows
  bool destroyChildren() {
    while (_children.isNotEmpty) {
      _children.first.destroy();
    }
    return true;
  }

  /// Returns the number of child windows
  /// 
  /// see [getChild]
  int getChildCount( ) {
    return _children.length;
  }

  /// Returns the nth child window
  /// 
  /// see [getChildCount]
  WxWindow? getChild( int index ) {
    if (index< 0) return null;
    if (index >= _children.length) return null;
    return _children[index]; 
  }

  /// Returns window with given [id] or null if not found
  WxWindow? findWindow( int id )
  {
    if (getId() == id) {
      return this;
    }
    WxWindow? res;
    for (final child in _children) {
      if (child is WxNonOwnedWindow) continue;
      res = child.findWindow( id );
      if (res != null) {
        return res;
      }
    }
    return null;
  }

  /// Sets the label of control. This can be the main text, e.g.
  /// in a [WxButton] or name associated with the control in the
  /// context of accessibilty
  void setLabel( String label ) {
    _label = label;
    _setState();
  }

  /// Returns the current label
  String getLabel() {
    return _label;
  }

  /// Returns window size minus border and scrollbar size, of present
  WxSize getClientSize() {
    // TODO add border calculation
    return getSize();
  }
  /// Returns client area origin relative to window origin
  WxPoint getClientAreaOrigin() {
    // TODO add border calculation
    return WxPoint(0,0);
  }
  /// Returns rectangle of window's client area
  WxRect getClientRect() {
    WxSize size = getClientSize();
    return WxRect( 0, 0, size.x, size.y );
  }

  /// Returns minimal size as determined by the system and/or
  /// the initial size. 
  /// 
  /// It is usually enough to call [setSize] or [setMinSize]
  /// to set the size request for a given window. However, since
  /// it is quite common in wxWidgets C++ and wxPython to override
  /// [getMinSize], this sole function can be overridden in user
  /// code to allow more complex size request calculation.
  ///
  /// As in wxWidgets, [setSize] and [setPositionAndSize] do not change a
  /// minimum size set with [setMinSize]. Without one, the size set or
  /// passed to the constructor is returned.
  WxSize getMinSize() {
    return _minSize ?? _initialSize;
  }

  /// Returns the size the window would like to have, its natural size.
  ///
  /// wxDart Flutter knows the size of a window only after it has been
  /// built and laid out by Flutter. Before that, controls with a predictable
  /// size (one-line text entries, combo boxes, spin controls, choices,
  /// labels, check boxes and radio buttons) return the size that Flutter
  /// will give them, computed from their font and label, on the desktop
  /// and in touch mode (where the controls are larger). Other windows
  /// return -1 where the size is unknown.
  ///
  /// Do not override this method: override [getMinSize] instead.
  WxSize getBestSize() => _doGetBestSize();

  /// Size returned by [getBestSize]. Overridden by controls.
  WxSize _doGetBestSize() => wxDefaultSize;

  /// Returns the minimal size the window needs: for each direction, the
  /// size from [getMinSize] if one was given, else [getBestSize].
  ///
  /// Unlike in wxWidgets, the sizers of wxDart Flutter do not use this
  /// method but [getMinSize] only: Flutter lays out a window in its natural
  /// size itself, and the estimate of [getBestSize] may be a pixel off, so
  /// that a label in a box one pixel too narrow would wrap.
  ///
  /// Do not override this method: override [getMinSize] instead.
  WxSize getEffectiveMinSize() {
    final min = getMinSize();
    if (min.x != -1 && min.y != -1) return min;
    final best = getBestSize();
    return WxSize( min.x != -1 ? min.x : best.x,
                   min.y != -1 ? min.y : best.y );
  }

  /// Returns the current actual size, if known already.
  ///
  /// wxDart Flutter knows the actual size only once the window has been
  /// built. Before that (also for a window on a hidden page or notebook
  /// tab, which Flutter does not build), it returns the size set with
  /// [setSize] or [setPositionAndSize], as wxWidgets does, and -1 where
  /// no size was set. Likewise after [setSize] or [setPositionAndSize]
  /// until the window has been built again (a hidden window is not
  /// built): wxWidgets returns the new size at once, and code like the
  /// layout of a ribbon page depends on it.
  WxSize getSize() {
    if (_sizeSetSinceBuild) {
      return WxSize( _initialSize.x > 0 ? _initialSize.x : (_size.x >= 0 ? _size.x : _initialSize.x),
                     _initialSize.y > 0 ? _initialSize.y : (_size.y >= 0 ? _size.y : _initialSize.y) );
    }
    if (_size.x >= 0 && _size.y >= 0) return _size;
    return WxSize( _size.x >= 0 ? _size.x : _initialSize.x,
                   _size.y >= 0 ? _size.y : _initialSize.y );
  }

  /// Converts the [point] from local client coordinates
  /// to coordinates on screen.
  /// 
  /// Currently uses the top level FlutterView as the
  /// definition of screen in wxDart Flutter.
  /// 
  /// See [screenToClient].
  WxPoint clientToScreen( WxPoint point ) {
    WxPoint pos = point;
    WxWindow? current = this;
    while (current != null) {
      if (current is WxNonOwnedWindow) {
        // All frames are at 0,0 for now. WxDialog and
        // future WxMiniFrame and WxPopupWindow should
        // report position relative to the FlutterView.
        pos = WxPoint( pos.x + current.getPosition().x, pos.y + current.getPosition().y );
        break;
      }
      pos = WxPoint( pos.x + current.getPosition().x, pos.y + current.getPosition().y );
      current = current.getParent();
    }
    return pos;
  }

  /// Converts the [point] from screen coordinates
  /// to local client coordinates.
  /// 
  /// Currently uses the top level FlutterView as the
  /// definition of screen in wxDart Flutter.
  /// 
  /// See [clientToScreen].
  WxPoint screenToClient( WxPoint point ) {
    WxPoint pos = point;
    WxWindow? current = this;
    while (current != null) {
      if (current is WxNonOwnedWindow) {
        // All frames are at 0,0 for now. WxDialog and
        // future WxMiniFrame and WxPopupWindow should
        // report position relative to the FlutterView.
        pos = WxPoint( pos.x - current.getPosition().x, pos.y- current.getPosition().y );
        break;
      }
      pos = WxPoint( pos.x - current.getPosition().x, pos.y - current.getPosition().y );
      current = current.getParent();
    }
    return pos;
  }

  /// Converts client area size size to corresponding window size.
  /// In other words, the returned value is what would [getSize] 
  /// return if this window had client area of given size.
  WxSize clientToWindowSize( WxSize size ) {
    return size;
  }

  /// Converts window size size to corresponding client area size.
  /// In other words, the returned value is what would [getClientSize]
  /// return if this window had given window size.
  WxSize windowToClientSize( WxSize size ) {
    return size;
  }

  /// Sets the requested size of the control with -1 indicating that
  /// the control should calculate the dimension itself or do a guess.
  /// 
  /// see [setSize], [getMinSize]
  void setMinSize( WxSize size ) {
    _minSize = size;
    _initialSize = size;
    _setState();
  }

  /// Sets the requested size of the control with -1 indicating no change.
  /// 
  /// see [setMinSize]
  void setSize( WxSize size ) {
    if (size.x > 0) {
      _initialSize = WxSize( size.x, _initialSize.y );
    }
    if (size.y > 0) {
      _initialSize = WxSize( _initialSize.x, size.y );
    }
    _sizeSetSinceBuild = true;
    _setState();
  }

  /// Sets the requested client size of the control with -1 indicating
  /// no change, adding space for a border.
  /// 
  /// see [setSize], [setMinSize]
  void setClientSize( WxSize size ) {
    int borderSize = 0;
    if (hasFlag(wxSIMPLE_BORDER)) {
      borderSize = 1;
    }
    if (size.x > 0) {
      _initialSize = WxSize( size.x, _initialSize.y+2*borderSize );
    }
    if (size.y > 0) {
      _initialSize = WxSize( _initialSize.x+2*borderSize, size.y );
    }
    _setState();
  }

  /// Centres the window on its parent window in the given direction
  /// 
  /// [direction] can be either of wxHORIZONTAL, wxVERTICAL or wxBOTH
  void centreOnParent( { int direction = wxBOTH } ) {
    _centreOnParent = direction;
  }

  /// Centres the window on its parent, or on the screen for a top level
  /// window, in the given direction (as [centreOnParent])
  ///
  /// [direction] can be either of wxHORIZONTAL, wxVERTICAL or wxBOTH
  void centre( { int direction = wxBOTH } ) {
    centreOnParent( direction: direction );
  }

  /// Sets the virtual size to the minimal size of the sizer, so that a
  /// scrolled window can scroll over all of its content
  void fitInside() {
    final sizer = _sizer;
    if (sizer != null) {
      setVirtualSize( sizer.getMinSize() );
      layout();
    }
  }

  void _setSizeInternal( WxSize size ) 
  {
    if ((size.x == _size.x) && (size.y == _size.y)) return;
    if (size.x >= 0) {
      _size = WxSize( size.x, _size.y );
    } else {
      wxLogError( "_setSizeInternal called with negative width in ${(this).runtimeType}" );
      return;
    }
    if (size.y >= 0) {
      _size = WxSize( _size.x, size.y );
    } else {
      wxLogError( "_setSizeInternal called with negative height in ${(this).runtimeType}" );
      return;
    }
    if (((_eventHandlers != null) || (_onSizeFunc != null))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WxSizeEvent event = WxSizeEvent( _size, id: getId() );
        processEvent(event);
      } );
    }
    if (((_style & wxFULL_REPAINT_ON_RESIZE) != 0) &&
         ((_eventHandlers != null) || (_onPaintFunc != null))) {
      _repaintNotifier.value++;
    }
    // cause an immediate redraw
    if (_scrollOwnerWindow != null) {
      _repaintNotifier.value++;
    }  
  }

  /// Instructs control to recalculate its best size
  void invalidateBestSize() {
  }

  /// Returns current position relative to parent window
  WxPoint getPosition() {
    if (getParent() == null) {
      return WxPoint(-1, -1);
    }
    // Before the window has been built (or while it is not built), the
    // position set with setPosition() & co. is returned, as in wxWidgets.
    // It is wxDefaultPosition if none was set. The same after setPosition()
    // & co. or reparent() until the window has been built again: the render
    // object still has the position of the last layout (e.g. the controls
    // of a minimised ribbon panel, which are moved into its popup).
    if (_positionSetSinceBuild) {
      return _position;
    }
    final RenderObject? renderObject = _widgetKey.currentContext?.findRenderObject();
    if (renderObject == null) {
      return _position;
    }
    final RenderObject? renderParentObject = getParent()!._widgetKey.currentContext?.findRenderObject();
    if (renderParentObject == null) {
      return _position;
    }
    final RenderBox renderBox = renderObject as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero, ancestor: renderParentObject);
    if ((offset.dx.isNaN) || (offset.dx.isInfinite) || (offset.dy.isNaN) || (offset.dy.isInfinite)) {
      return _position;
    }
    return WxPoint( offset.dx.floor(), offset.dy.floor());
  }

  /// Sets the position and size of the window.
  /// 
  /// A value of -1 indicates default values if possible
  void setPositionAndSize( int x, int y, int width, int height ) {
    _position = WxPoint(x,y);
    _initialSize = WxSize(width, height);
    _positionSetSinceBuild = true;
    _sizeSetSinceBuild = true;
    _setState();
    // wxMoveEvent
  }

  /// Sets current position relative to parent window
  void setPosition( WxPoint pos ) {
    _position = pos;
    _positionSetSinceBuild = true;
    _setState();
    // wxMoveEvent
  }

  // True if this window is the target of a [WxScrolledWindow] with
  // [WxScrolledWindow.setPaintFixed]
  bool _paintsFixed() {
    final owner = _scrollOwnerWindow;
    return (owner is WxScrolledWindow) && owner._paintFixed;
  }

  /// Returns the virtual size set by a scrolled window or the 
  /// client size which ever is bigger
  WxSize getVirtualSize()
  {
    // wxWidgets reports bigger of clientSize or virtualSize
    final clientSize = getClientSize();

    // a) the virtual size was set using .setVirtualSize() or
    //    using .setScrollbars() 
    WxSize virtualSize = _virtualSize;

    if (_scrollOwnerWindow != null) {
      // b) or maybe, a WxScrolledWindow only used its sizers to
      //    extend and then we need to figure out the size ourselves
      // (before the scroll view has been built and laid out, the controllers
      // do not know it yet: then a) is all there is)
      bool isKnown( ScrollController controller ) =>
        controller.hasClients && controller.position.hasContentDimensions;

      if (_scrollOwnerWindow!._onlyVerticalScrolling() == false &&
          isKnown( _scrollOwnerWindow!._horizontalController )) {
        final hextent = _scrollOwnerWindow!._horizontalController.position.maxScrollExtent;
        if (!(hextent.isNaN) &&
            !(hextent.isInfinite)) {
          virtualSize = WxSize( hextent.round()+clientSize.x, virtualSize.y );
        }
      }
      if (isKnown( _scrollOwnerWindow!._verticalController )) {
        final vextent = _scrollOwnerWindow!._verticalController.position.maxScrollExtent;
        if (!(vextent.isNaN) &&
            !(vextent.isInfinite)) {
          virtualSize = WxSize( virtualSize.x, vextent.round()+clientSize.y );
        }
      }
    }
    return WxSize( max(clientSize.x,virtualSize.x), max(clientSize.y,virtualSize.y) ); 
  }

  /// Sets the virtual size of the client area in a scrolled window
  void setVirtualSize( WxSize size ) {
    if ((size.x == _virtualSize.x) && (size.y == _virtualSize.y)) return;
    _virtualSize = size;
    _setState();
  }

  /// Brings window to the front (among its window siblings)
  void raise()
  {
    if (_parent != null)
    {
      final children = _parent!._children;
      final index = children.indexOf(this);
      children.removeAt( index );
      children.add( this );
      _parent!._setState();
    }
  }

  /// Brings window to the back (among its window siblings)
  void lower()
  {
    if (_parent != null)
    {
      final children = _parent!._children;
      final index = children.indexOf(this);
      children.removeAt( index );
      children.insert( 0, this );
      _parent!._setState();
    }
  }

  /// Returns the area of the window that needs to get updated
  /// during a paint event handler. This will often return the
  /// entire client area.
  WxRect getUpdateClientRect() {
    WxSize size = getClientSize();
    return WxRect( 0, 0, size.x, size.y );
  }

  /// Apply the current DPI scale factor to [x]
  int fromDIP( int x ) {
    return x;
  }
  /// Apply the current DPI scale factor to [size]
  WxSize sizeFromDIP( WxSize size ) {
    return WxSize( size.x, size.y );
  }

  /// Returns the content scale factor relevant for producing high
  /// resolution bitmaps (e.g. 64x64) even if the logical scale on 
  /// screen is 32x32. Used internally by [WxBitmapBundle].
  /// 
  /// see [getDPIScaleFactor]
  double getContentScaleFactor( ) {
    return MediaQueryData.fromView(WidgetsBinding.instance.platformDispatcher.views.first).devicePixelRatio;
  }

  /// Returns the current DPI scale factor: the number of physical pixels
  /// of the screen per logical pixel. Bitmaps drawn by the application
  /// (e.g. in a [WxMemoryDC]) are sharp when made this many times larger
  /// with [WxBitmap.setScaleFactor]. When it changes (the window was moved
  /// to another monitor), all windows get a [WxDPIChangedEvent].
  ///
  /// In wxDart Flutter and wxDart Web this is the device pixel ratio, as in
  /// wxWidgets on macOS and GTK3, where it equals [getContentScaleFactor].
  /// In wxDart Native on Windows it is the DPI of the monitor divided by 96
  /// and the content scale factor is 1.
  ///
  /// See [getContentScaleFactor];
  double getDPIScaleFactor( ) {
    return getContentScaleFactor();
  }

  /// Sets the font of the window. This can have different effects in different
  /// controls. Be careful with different default font sizes on different platforms.
  ///
  /// The window keeps a copy: changing [font] afterwards
  /// (e.g. with [WxFont.makeLarger]) doesn't change the window.
  /// 
  /// see [getFont]
  void setFont( WxFont? font ) {
    _font = font?.clone();
    _setState();
  }

  /// Returns a copy of the font of the window (or of [wxNORMAL_FONT]).
  /// 
  /// Does not call [WxFont.clone] so be careful not to change the font
  /// in place, or call [WxFont.clone] in your code.
  /// 
  /// see [setFont]
  WxFont getFont() {
    return (_font ?? wxNORMAL_FONT);
  }

  /// Returns the size of [text] when using the font of the window
  /// (see [getFont]) as the window shows it: enlarged by
  /// [WxApp.getTextScale] like the text of controls (text drawn with a
  /// [WxDC] keeps the size of the font).
  WxSize getTextExtent( String text )
  {
    final font = getFont();
    TextPainter textPainter = TextPainter(
        text: TextSpan(text: text, style: _convertTextStyle(null, font)),
        strutStyle: _convertStrutStyle(font),
        textScaler: TextScaler.linear( wxTheApp.getTextScale() ),
        textDirection: TextDirection.ltr)
      ..layout(minWidth: 0, maxWidth: double.infinity);
    final returnValue = WxSize( textPainter.size.width.ceil(), textPainter.size.height.ceil() );
    textPainter.dispose();
    return returnValue;
  }

  /// Set the foreground colour of the window or control. This can have different
  /// meaning in different controls.
  void setForegroundColour( WxColour col ) {
    _foregroundColour = col;
    _setState();
  }
  /// Returns foreground colour
  WxColour getForegroundColour() {
    if (_foregroundColour == null) return wxTheApp.isDark() ? wxWHITE : wxBLACK;
    return _foregroundColour!;
  }
  /// Returns true if a specific, non-default, foreground colour has been
  /// specified.
  bool useForegroundColour( ) {
    return (_foregroundColour != null);
  }

  /// Set the background colour of the window or control. This can have different
  /// meaning in different controls.
  void setBackgroundColour( WxColour col ) {
    _backgroundColour = col;
    _setState();
  }
  /// Returns background colour
  WxColour getBackgroundColour() {
    if (_backgroundColour == null) return wxGetSystemSettings().getColour( wxSYS_COLOUR_WINDOW );
    return _backgroundColour!;
  }
  /// Returns true if a specific, non-default, foreground colour has been
  /// specified.
  bool useBackgroundColour( ) {
    return (_backgroundColour != null);
  }

/// Currently, wxDart sets these flags itself in the background so this is
/// for information only. In wxDart the background is always drawn into the window buffer. You
/// can paint over it, e.g. with a gradient or pure white.
///
/// | constant | value (meaning) |
/// | -------- | -------- |
/// | wxBG_STYLE_ERASE | 0 (disabled in wxDart) |
/// | wxBG_STYLE_SYSTEM | 1 (disabled in wxDart) |
/// | wxBG_STYLE_PAINT | 2 (the default in wxDart|
/// | wxBG_STYLE_TRANSPARENT | 3 (chosen for translucent windows) |
  void setBackgroundStyle( int style ) {
    _backgroundStyle = style;
  }

/// Returns background style
  int getBackgroundStyle( ) {
    return _backgroundStyle;
  }

  void _setSliverView( WxWindow? sliverView ) {
    _sliverView = sliverView;
  }

  Widget _doBuildTooltip( BuildContext context, Widget child ) {
    if (_tooltip == null) return child;
    return Tooltip(
      message: _tooltip!,
      child: child,
    );
  }

  // Wraps the scroll view built by [scrollView] so that the content of a
  // scroll target without sizer is at least as big as the visible area,
  // see [_doBuildChildrenNoSizer]. [horizontal] tells if the scroll view
  // also scrolls horizontally.
  Widget _withViewportMinSize( bool horizontal, Widget content,
                               Widget Function(Widget content) scrollView )
  {
    if (_sizer != null) return scrollView(content);
    return LayoutBuilder( builder: (context, constraints) {
      return scrollView( ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: (horizontal && constraints.hasBoundedWidth) ? constraints.maxWidth : 0.0,
          minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0.0 ),
        child: content ) );
    } );
  }

  Widget _build( BuildContext context )
  {
    _hasBeenBuiltWithinSizer = true;
    Widget child = _doBuildChildrenWithOrWithoutSizer( context ); 

    if ((_dropSource != null) && (_dropSource!._isInDrag())) {
      child = _dropSource!._buildOverlay( context, child );
    }

    child = _doBuildSystemEventHandlers( context, child );

    if (_scrollOwnerWindow != null)
    {
      if (_scrollOwnerWindow!._onlyVerticalScrolling())
      {
        if (_sliverView != null)
        {
          child = 
            NotificationListener<ScrollMetricsNotification>(
              onNotification: _handleScrollMetricsNotification,
                child: NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child:
                    CustomScrollView(
                      slivers: [
                        _sliverView!._build( context ),
                        SliverToBoxAdapter(
                          child: SingleChildScrollView(
                            controller: _scrollOwnerWindow!._verticalController,
                            child: child )
                        )
                      ]
                    )
                ) 
              );
        }
        else
        {
          child = 
            NotificationListener<ScrollMetricsNotification>(
              onNotification: _handleScrollMetricsNotification,
                child: NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child:
                  Scrollbar(
                    controller: _scrollOwnerWindow!._verticalController,
                    scrollbarOrientation: ScrollbarOrientation.right,
                    interactive: true,
                    thumbVisibility: true,
                    trackVisibility: true,
                    child: _withViewportMinSize( false, child, (content) =>
                      SingleChildScrollView(
                        controller: _scrollOwnerWindow!._verticalController,
                        child: content
                    ) ) ) ) 
              );
        }
      }
      else
      {
        child = 
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _handleScrollMetricsNotification,
            child: NotificationListener<ScrollNotification>(
            onNotification: _handleScrollNotification,
            child:
              Scrollbar(
                controller: _scrollOwnerWindow!._verticalController,
                scrollbarOrientation: ScrollbarOrientation.right,
                interactive: true,
                thumbVisibility: true,
                trackVisibility: true,
                child: Scrollbar(
                  controller: _scrollOwnerWindow!._horizontalController,
                  scrollbarOrientation: ScrollbarOrientation.bottom,
                  interactive: true,
                  thumbVisibility: true,
                  trackVisibility: true,
                  child: _withViewportMinSize( true, child, (content) =>
                    SingleChildTwoDimensionalScrollView(
                    verticalController: _scrollOwnerWindow!._verticalController,
                    horizontalController: _scrollOwnerWindow!._horizontalController,
                    diagonalDragBehavior: DiagonalDragBehavior.free,
                      child: content
                  ) ) ) ) 
                  ) );
      }

      // WxScrolledWindow.setPaintFixed(): what the paint handler draws lies
      // behind the scroll view, has the size of the visible area and isn't
      // repainted when the content scrolls (both in their own layers)
      if (_paintsFixed() && ((_eventHandlers != null) || (_onPaintFunc != null))) {
        child = Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill( child: RepaintBoundary(
              child: CustomPaint( painter: WxCustomPainter(this, context) ) ) ),
            RepaintBoundary( child: child ),
          ] );
      }
    } 

    child = _doBuildDropZone( context, child );

    child = _doBuildBackgroundAndBorder( context, child );

    child = _doBuildMouseEventHandler(context, child);

    child = _doBuildRadioButtonGroup(context, child);

    return _doBuildSizeEventHandler( context, child );
  }

  Widget _doBuildDropZone( BuildContext context, Widget child )
  {
    if (!wxIsWeb()) return child;
    if (_dropTarget == null) return child;

    final object = _dropTarget!._dataObject;
    if (object.isSupported(WxDataFormat( wxDF_TEXT ))) {
      return Stack(
        children: [
          DropzoneView(
            operation: DragOperation.copy,
            mime: [ "text/plain"],
            onHover: () {
              if (!_dropTarget!._hasSentEnterEvent) {
                _dropTarget!._hasSentEnterEvent = true;
                final dropEvent = WxDropEvent( wxGetDropEnterEventType(), getId() );
                dropEvent.setEventObject( this );
                processEvent( dropEvent );
              }
              final dropEvent = WxDropEvent( wxGetDropDragOverEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
            },
            onLeave: () {
              final dropEvent = WxDropEvent( wxGetDropLeaveEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
              _dropTarget!._hasSentEnterEvent = false;
            },
            onDropString: (text) {
              final dropEvent = WxDropEvent( wxGetDropDropEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
              if (dropEvent.isAllowed()) {
                dropEvent.setEventType( wxGetDropDataEventType() );
                final sourceData = WxTextDataObject( text );
                _dropTarget!._receivedDataObject = sourceData;
                processEvent(dropEvent);
                _dropTarget!._receivedDataObject = null;
              }
            },
          ),
          child
        ],
      );
    } else 
    if (object.isSupported(WxDataFormat( wxDF_BITMAP ))) {
      return Stack(
        children: [
          DropzoneView(
            operation: DragOperation.copy,
            mime: [ "image/png", "image/jpeg"],
            onHover: () {
              if (!_dropTarget!._hasSentEnterEvent) {
                _dropTarget!._hasSentEnterEvent = true;
                final dropEvent = WxDropEvent( wxGetDropEnterEventType(), getId() );
                dropEvent.setEventObject( this );
                processEvent( dropEvent );
              }
              final dropEvent = WxDropEvent( wxGetDropDragOverEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
            },
            onLeave: () {
              final dropEvent = WxDropEvent( wxGetDropLeaveEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
              _dropTarget!._hasSentEnterEvent = false;
            },
            onCreated: (ctrl) {
              _dropZoneController = ctrl;
            },
            onDropFile: (fileinfo) {
              if (_dropZoneController == null) return;
              final dropEvent = WxDropEvent( wxGetDropDropEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
              if (dropEvent.isAllowed()) {
                _dropZoneController!.getFileData(fileinfo).then( (data) {
                  dropEvent.setEventType( wxGetDropDataEventType() );
                  final sourceData = WxBitmapDataObject._fromUint8List( data );
                  _dropTarget!._receivedDataObject = sourceData;
                  processEvent(dropEvent);
                  _dropTarget!._receivedDataObject = null;
                });
              }
            },
          ),
          child
        ],
      );
    } else
    if (object.isSupported(WxDataFormat( wxDF_FILENAME ))) {
      return Stack(
        children: [
          DropzoneView(
            operation: DragOperation.copy,
            onHover: () {
              if (!_dropTarget!._hasSentEnterEvent) {
                _dropTarget!._hasSentEnterEvent = true;
                final dropEvent = WxDropEvent( wxGetDropEnterEventType(), getId() );
                dropEvent.setEventObject( this );
                processEvent( dropEvent );
              }
              final dropEvent = WxDropEvent( wxGetDropDragOverEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
            },
            onLeave: () {
              final dropEvent = WxDropEvent( wxGetDropLeaveEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
              _dropTarget!._hasSentEnterEvent = false;
            },
            onCreated: (ctrl) {
              _dropZoneController = ctrl;
            },
            onDropFiles: (files) {
              final controller = _dropZoneController;
              if (controller == null || files == null || files.isEmpty) return;
              _dropTarget!._hasSentEnterEvent = false;
              final dropEvent = WxDropEvent( wxGetDropDropEventType(), getId() );
              dropEvent.setEventObject( this );
              processEvent( dropEvent );
              if (!dropEvent.isAllowed()) return;
              Future.wait( files.map( (file) async => (
                name: await controller.getFilename( file ),
                data: await controller.getFileData( file ) ) ) ).then( (contents) {
                  final target = _dropTarget;
                  if (target == null) return;
                  dropEvent.setEventType( wxGetDropDataEventType() );
                  final sourceData = WxFileDataObject();
                  for (final file in contents) {
                    sourceData.addFile( file.name );
                    sourceData._files.add( WxFileStoreFile( _WxMemoryFileStore( file.data ), '/${file.name}' ) );
                  }
                  target._receivedDataObject = sourceData;
                  processEvent( dropEvent );
                  target._receivedDataObject = null;
                }, onError: (Object error) => wxLogError( 'Could not read the dropped file: $error' ) );
            },
          ),
          child
        ],
      );
    }
    return child;
  }

  Widget _doBuildRadioButtonGroup( BuildContext context, Widget widget )
  {
    for (final child in _children)
    {
      if (child is WxRadioButton)
      {
        if (child.hasFlag(wxRB_GROUP ))
        {
          return  RadioGroup<int>( 
            groupValue: child._selection,
            onChanged: (value) {
              if (value != null)
              {
                child._selection = value;
                _setState();
                final subRadiobutton = child._getNthRadioButton( value );
                if (subRadiobutton != null)
                {
                  final event = WxCommandEvent( wxGetRadioButtonEventType(), subRadiobutton.getId() );
                  event.setEventObject(subRadiobutton);
                  event.setInt( 1 );
                  subRadiobutton.processEvent( event );
                }
              }
            },
            child: widget );
        }
      }
    }
    return widget;
  }

  bool _onlyVerticalScrolling()
  {
    if (hasFlag(wxVSCROLL) && !hasFlag(wxHSCROLL)) return true;
    /*
    if (this is WxScrolledWindow) {
      final target = (this as WxScrolledWindow)._scrollTargetWindow;
      if ((target._virtualSize.x >= 0) &&
          (target._virtualSize.x <= target.getClientSize().x)) {
        return true;
      }
    }
    */
    return false;
  }

  void scrollWindow( int dx, int dy )
  {
    if (_scrollOwnerWindow == null) {
        // Just move the window content
        _deviceOffsetX += dx; 
        _deviceOffsetY += dy;
        _setState();
        return;
    }

    if (_onlyVerticalScrolling()) 
    {
      _deviceOffsetX = 0; 
      _deviceOffsetY = 0;
      double voffset = _scrollOwnerWindow!._verticalController.offset + dy.toDouble();        
      _scrollOwnerWindow!._verticalController.jumpTo(voffset);
    }
    else
    {
      _deviceOffsetX = 0; 
      _deviceOffsetY = 0;
      double voffset = _scrollOwnerWindow!._verticalController.offset + dy.toDouble();
      double hoffset = _scrollOwnerWindow!._horizontalController.offset + dx.toDouble();        
      _scrollOwnerWindow!._verticalController.jumpTo(voffset);
      _scrollOwnerWindow!._horizontalController.jumpTo(hoffset);
    }
  }

  bool _isCoveredByChild( int x, int y )
  {
    final size = getSize();
    if ((size.x == -1) || (size.y == -1)) return false;
    if (_verticalScrollbarVisible()) {
      if (x > size.x - 15) {
        return true;
      }
    }
    if (_horizontalScrollbarVisible()) {
      if (y > size.y - 15) {
        return true;
      }
    }
    for (final WxWindow child in _children)
    {
      if (!child.isShown() || (child is WxNonOwnedWindow)) continue;
      final extent = WxRect.fromPositionAndSize( child.getPosition(), child.getSize() );
      if (extent.isEmpty()) continue;
      if (extent.contains(x, y)) {
        return true;
      }
    }
    return false;
  }

  bool _verticalScrollbarVisible()
  {
    if (_scrollOwnerWindow != null) {
      if (_scrollOwnerWindow!._verticalController.position.maxScrollExtent.isNaN) return false;
      if (_scrollOwnerWindow!._verticalController.position.maxScrollExtent.isInfinite) return false;
      return (_scrollOwnerWindow!._verticalController.position.maxScrollExtent).floor() > 0;
    }
    return false;
  }

  bool _horizontalScrollbarVisible()
  {
    if (_scrollOwnerWindow != null) {
      if (_scrollOwnerWindow!._onlyVerticalScrolling()) return false;
      if (_scrollOwnerWindow!._horizontalController.position.maxScrollExtent.isNaN) return false;
      if (_scrollOwnerWindow!._horizontalController.position.maxScrollExtent.isInfinite) return false;
      return (_scrollOwnerWindow!._horizontalController.position.maxScrollExtent).floor() > 0;
    }
    return false;
  }

/// Enable generation of gesture events
/// 
/// # Event mask constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxTOUCH_NONE | 0 |
/// | wxTOUCH_HORIZONTAL_PAN_GESTURE | 0x0001 |
/// | wxTOUCH_VERTICAL_PAN_GESTURE | 0x0002 |
/// | wxTOUCH_PAN_GESTURES | wxTOUCH_VERTICAL_PAN_GESTURE | wxTOUCH_HORIZONTAL_PAN_GESTURE |
/// | wxTOUCH_ZOOM_GESTURE | 0x0004 |
/// | wxTOUCH_ROTATE_GESTURE | 0x0008 |
/// | wxTOUCH_PRESS_GESTURES | 0x0010 |
/// | wxTOUCH_ALL_GESTURES | 0x001f |
/// | wxTOUCH_RAW_EVENTS | 0x0020 |

  void enableTouchEvents( int eventsMask ) {
    _touchEventMask = eventsMask;
    _setState();
  }

  static int gestureNone = 0;
  static int gesturePan = 1;
  static int gestureScale = 2;
  int _currentGesture = gestureNone;
  bool _isPanningAfterScaling = false;
  double _lastZoomGestureFactor = 1.0;
  WxPoint _lastPenGestureDelta = WxPoint.zero;
  double _accumulatedDeltaX = 0.0;
  double _accumulatedDeltaY = 0.0;

  Widget _doBuildMouseEventHandlerTouch( BuildContext context, Widget child )
  {
    child = GestureDetector( 
      onScaleStart: (ScaleStartDetails details)
      {
        // print("ScaleStartDetails, ${details.pointerCount}");

        // _currentScale = 1.0;
        if (details.pointerCount == 1) {
            _currentGesture = gesturePan;
            // Pan start
            final wxevent = WxPanGestureEvent(getId());
            wxevent.setEventObject( this );
            wxevent.setGestureStart();
            _lastPenGestureDelta = WxPoint.zero;
            _accumulatedDeltaX = 0.0;
            _accumulatedDeltaY = 0.0;
            wxevent.setDelta(_lastPenGestureDelta);
            if (_touchEventMask & wxTOUCH_PAN_GESTURES != 0) {
              processEvent( wxevent );
            }
        } else if (details.pointerCount == 2) {
            _currentGesture = gestureScale;
            // Scale start
            final wxevent = WxZoomGestureEvent(getId());
            wxevent.setEventObject( this );
            wxevent.setGestureStart();
            _lastZoomGestureFactor = 1.0;
            wxevent.setZoomFactor(_lastZoomGestureFactor);
            if (_touchEventMask & wxTOUCH_ZOOM_GESTURE != 0) {
              processEvent( wxevent );
            }
        } else {
            _currentGesture = gestureNone;
            // Nothing
        }
      },
      onScaleUpdate: (ScaleUpdateDetails details)
      {
        if (_currentGesture == gesturePan)
        {
          if (details.pointerCount != 1) {
            return;
          }
          // We are in a pan gesture
          if (_isPanningAfterScaling) {
            // skip first
            _isPanningAfterScaling = false;
            return;
          }
          _accumulatedDeltaX += details.focalPointDelta.dx;
          _accumulatedDeltaY += details.focalPointDelta.dy;
          final newPanGestureDelta = WxPoint( _accumulatedDeltaX.floor(), _accumulatedDeltaY.floor() );
          if ((newPanGestureDelta.x == _lastPenGestureDelta.x) && 
              (newPanGestureDelta.y == _lastPenGestureDelta.y)) {
                // no difference in rounded steps
                return;
          }
          final delta = WxPoint( newPanGestureDelta.x-_lastPenGestureDelta.x, newPanGestureDelta.y-_lastPenGestureDelta.y );
          _lastPenGestureDelta = WxPoint( _lastPenGestureDelta.x + delta.x, _lastPenGestureDelta.y + delta.y );
          final wxevent = WxPanGestureEvent(getId());
          wxevent.setEventObject( this );
          wxevent.setDelta(delta);
          if (_touchEventMask & wxTOUCH_PAN_GESTURES != 0) {
            processEvent( wxevent );
          }
        } 
        else if (_currentGesture == gestureScale)
        {
          if (details.pointerCount != 2) {
            return;
          }
          // We are in a scale gesture
          _lastZoomGestureFactor = details.scale;

          final wxevent = WxZoomGestureEvent(getId());
          wxevent.setEventObject( this );
          wxevent.setZoomFactor(_lastZoomGestureFactor);
          if (_touchEventMask & wxTOUCH_ZOOM_GESTURE != 0) {
            processEvent( wxevent );
          }
        }
      },
      onScaleEnd: (ScaleEndDetails details)
      {
        // WxFrame frame = wxTheApp.getTopWindow() as WxFrame;
        // frame.setStatusText("ScaleEndDetails, ${details.pointerCount}");

        if (_currentGesture == gesturePan)
        {
          // don't skip next pan
          _isPanningAfterScaling = false;

          final wxevent = WxPanGestureEvent(getId());
          wxevent.setEventObject( this );
          wxevent.setGestureEnd();
          if (_touchEventMask & wxTOUCH_PAN_GESTURES != 0) {
            processEvent( wxevent );
          }
        } else 
        if (_currentGesture == gestureScale)
        {
          // skip next pan
          _isPanningAfterScaling = true;

          final wxevent = WxZoomGestureEvent(getId());
          wxevent.setEventObject( this );
          wxevent.setGestureEnd();
          wxevent.setZoomFactor(_lastZoomGestureFactor);
          if (_touchEventMask & wxTOUCH_ZOOM_GESTURE != 0) {
            processEvent( wxevent );
          }
        } 
        else 
        {
          // How the hell did we get here?
          // print( "onScaleEnd, count ${details.pointerCount}" );
        }
        _currentGesture == gestureNone;
        _lastZoomGestureFactor = 1.0;
        _lastPenGestureDelta = WxPoint.zero;

      },
/*
      onTap: () {
      },
      onTapDown: (details)
      {
          if (_focusNode != null)
          {
              if (acceptsFocus() && (!_focusNode!.hasPrimaryFocus)) {
                
                for (int i = 0; i < _children.length; i++) {
                  final WxWindow child = _children[i];
                  if (!child.isShown()) continue;
                  if (child is WxNonOwnedWindow) continue;
                  if (child.hasFocus()) {
                    // try to steal the focus from the child widget
                    // print( "Steal focus from: " );
                    // child.printName();
                    final event = WxFocusEvent( wxGetKillFocusEventType(), child.getId() );
                    event.setEventObject( child );
                    child.processEvent( event );
                    // leave here, we cannot remove the focus from more then one
                    // child window and quite likely, that one will get deleted
                    break;
                  }
                }
                _focusNode!.requestFocus();
              }
          }

          final wxevent = WxMouseEvent( wxGetLeftDownEventType() );
          wxevent.setEventObject( this );
          wxevent.setX( details.localPosition.dx.floor() ); 
          wxevent.setY( details.localPosition.dy.floor() ); 
          processEvent( wxevent );
      },
      onTapUp: (details) {
          final wxevent = WxMouseEvent( wxGetLeftUpEventType() );
          wxevent.setEventObject( this );
          wxevent.setX( details.localPosition.dx.floor() ); 
          wxevent.setY( details.localPosition.dy.floor() ); 
          processEvent( wxevent );
      },
      onDoubleTap: () {
      },
      onDoubleTapDown: (details) {
          final wxevent = WxMouseEvent( wxGetLeftDClickEventType() );
          wxevent.setEventObject( this );
          wxevent.setX( details.localPosition.dx.floor() ); 
          wxevent.setY( details.localPosition.dy.floor() ); 
          processEvent( wxevent );
      },
      onTapMove: (details) {
          final wxevent = WxMouseEvent( wxGetMotionEventType() );
          wxevent.setEventObject( this );
          wxevent.setX( details.localPosition.dx.floor() ); 
          wxevent.setY( details.localPosition.dy.floor() ); 
          processEvent(wxevent);
      },
*/
      child: child
    );

    return child;
  }

  Widget _doBuildMouseEventHandler( BuildContext context, Widget child )
  {
      if (_touchEventMask != 0) {
        return _doBuildMouseEventHandlerTouch( context, child );
      }

      MouseCursor cursor = MouseCursor.defer;
      if (_cursor != null) {
        switch (_cursor!.getStockCursor()) {
          case wxCURSOR_HAND: 
            cursor = SystemMouseCursors.click;
            break;
          case wxCURSOR_NO_ENTRY: 
            cursor = SystemMouseCursors.forbidden;
            break;
          case wxCURSOR_IBEAM: 
            cursor = SystemMouseCursors.text;
            break;
          case wxCURSOR_MAGNIFIER: 
            cursor = SystemMouseCursors.zoomIn;
            break;
          case wxCURSOR_QUESTION_ARROW: 
            cursor = SystemMouseCursors.help;
            break;
          case wxCURSOR_CROSS: 
          case wxCURSOR_BULLSEYE: 
            cursor = SystemMouseCursors.precise;
            break;
          case wxCURSOR_WAIT: 
            cursor = SystemMouseCursors.wait;
            break;
          case wxCURSOR_WATCH: 
            cursor = SystemMouseCursors.progress;
            break;
          case wxCURSOR_SIZENS: 
            cursor = SystemMouseCursors.resizeUpDown;
            break;
          case wxCURSOR_SIZEWE: 
            cursor = SystemMouseCursors.resizeLeftRight;
            break;
          case wxCURSOR_SIZENWSE: 
            cursor = SystemMouseCursors.resizeUpLeftDownRight;
            break;
          case wxCURSOR_SIZENESW: 
            cursor = SystemMouseCursors.resizeUpLeftDownRight;
            break;
          case wxCURSOR_SIZING:
            cursor = SystemMouseCursors.resizeUpLeftDownRight;
            break;
          default:
            cursor = SystemMouseCursors.basic;
            break;
        }
      }

      child = Listener(
        behavior: HitTestBehavior.deferToChild,
        onPointerSignal: (event)
        {
          if (event is PointerScrollEvent)
          {
            final x = event.localPosition.dx.floor();
            final y = event.localPosition.dy.floor();
            if (_isCoveredByChild(x,y)) return;
            // Ignore horizontal for the moment
            final rotation = ((event.scrollDelta.dy + 30)/30).floor() * 120;
            final wxevent = WxMouseEvent( wxGetMouseWheelEventType() );
            wxevent.setEventObject( this );
            wxevent.setX( x ); 
            wxevent.setY( y ); 
            wxevent._wheelRotation = rotation;
            processEvent(wxevent);
          }
        },
        onPointerHover: (event)
        {
          final x = event.localPosition.dx.floor();
          final y = event.localPosition.dy.floor();
          if (_isCoveredByChild(x,y)) return;
          final wxevent = WxMouseEvent( wxGetMotionEventType() );
          wxevent.setEventObject( this );
          wxevent.setX( x ); 
          wxevent.setY( y ); 
          processEvent(wxevent);
        },
        onPointerMove: (event) {
          // The MouseRegion code in app.dart only catches the global mouse
          // position for hover events, not when a mouse button is pressed.
          // This code complements it for those cases, when a button is pressed.
          _globalMousePosition = WxPoint( event.position.dx.floor(), event.position.dy.floor() );

          final x = event.localPosition.dx.floor();
          final y = event.localPosition.dy.floor();
          if (_isCoveredByChild(x,y)) return;
          final wxevent = WxMouseEvent( wxGetMotionEventType() );
          wxevent.setEventObject( this );
          wxevent.setX( x ); 
          wxevent.setY( y ); 
          wxevent.setLeftDown( (event.buttons & kPrimaryMouseButton) != 0 );
          wxevent.setRightDown( (event.buttons & kSecondaryMouseButton) != 0 );
          wxevent.setMiddleDown( (event.buttons & kTertiaryButton) != 0 ); 
          processEvent(wxevent);
        },
        onPointerDown: (event)
        {
          final x = event.localPosition.dx.floor();
          final y = event.localPosition.dy.floor();
          if (_isCoveredByChild(x,y))
          {
            // print( "$_counter event eaten" );
            return;
          }

          if (_focusNode != null)
          {
              if (acceptsFocus() && (!_focusNode!.hasPrimaryFocus)) {
                
                for (int i = 0; i < _children.length; i++) {
                  final WxWindow child = _children[i];
                  if (!child.isShown()) continue;
                  if (child is WxNonOwnedWindow) continue;
                  if (child.hasFocus()) {
                    // try to steal the focus from the child widget
                    // print( "Steal focus from: " );
                    // child.printName();
                    final event = WxFocusEvent( wxGetKillFocusEventType(), child.getId() );
                    event.setEventObject( child );
                    child.processEvent( event );
                    // leave here, we cannot remove the focus from more then one
                    // child window and quite likely, that one will get deleted
                    break;
                  }
                }
                _focusNode!.requestFocus();
              }
          }

          final wxevent = WxMouseEvent( wxGetLeftDownEventType() );
          if ((event.buttons & kSecondaryMouseButton) != 0) {
            wxevent.setEventType(wxGetRightDownEventType());
          } else 
          if ((event.buttons & kTertiaryButton) != 0) {
            wxevent.setEventType(wxGetMiddleDownEventType());
          }
          // A double click: the second press within the time of a double
          // click, near the first (a few pixels with a mouse, as the
          // systems do; the slop of a double tap with a finger), with the
          // same button.
          final double slop = event.kind == PointerDeviceKind.mouse ? 4 : kDoubleTapSlop;
          final bool near = (event.localPosition - _lastClickPosition).distance <= slop &&
              event.buttons == _lastClickButtons;
          _pressedButtons = event.buttons;
          if (_hasRecentlyClicked && near) {
            _hasRecentlyClicked = false;
            _doubleClickTimer?.cancel();
            if (wxevent.getEventType() == wxGetLeftDownEventType()) {
              wxevent.setEventType(wxGetLeftDClickEventType());
            } else if (wxevent.getEventType() == wxGetRightDownEventType()) {
              wxevent.setEventType(wxGetRightDClickEventType());
            } else if (wxevent.getEventType() == wxGetMiddleDownEventType()) {
              wxevent.setEventType(wxGetMiddleDClickEventType());
            } 
          } else {
            _hasRecentlyClicked = true;
            _lastClickPosition = event.localPosition;
            _lastClickButtons = event.buttons;
            _doubleClickTimer?.cancel();
            _doubleClickTimer = Timer( const Duration(milliseconds: 500), () {
              _hasRecentlyClicked = false;
            });
          }

          wxevent.setEventObject( this );
          wxevent.setX( x ); 
          wxevent.setY( y ); 
          wxevent.setLeftDown( (event.buttons & kPrimaryMouseButton) != 0 );
          wxevent.setRightDown( (event.buttons & kSecondaryMouseButton) != 0 );
          wxevent.setMiddleDown( (event.buttons & kTertiaryButton) != 0 ); 
          if (_wxCommandKeyIsMeta() && wxevent.controlDown() && wxevent.leftDown())
          {
            // required for right mouse click on single button mice on Mac
            wxevent.setEventType(wxGetRightDownEventType());
            wxevent.setLeftDown(false);
            wxevent.setRightDown(true);
            _lastButtonWasright = true;
          } else {
            _lastButtonWasright = false;
          }
          processEvent(wxevent);
        },
        onPointerUp: (event)
        {
          final x = event.localPosition.dx.floor();
          final y = event.localPosition.dy.floor();
          if (_isCoveredByChild(x,y))
          {
            // print( "$_counter event eaten" );
            return;
          }
          // the buttons of a release are 0: the button is the one pressed
          final wxevent = WxMouseEvent( wxGetLeftUpEventType() );
          if ((_pressedButtons & kSecondaryMouseButton) != 0) {
            wxevent.setEventType(wxGetRightUpEventType());
          } else 
          if ((_pressedButtons & kTertiaryButton) != 0) {
            wxevent.setEventType(wxGetMiddleUpEventType());
          }
          _pressedButtons = 0;
          wxevent.setEventObject( this );
          wxevent.setX( x ); 
          wxevent.setY( y ); 

          if (_lastButtonWasright)
          {
            // required for right mouse click on single button mice on Mac
            wxevent.setEventType(wxGetRightUpEventType());
          }
          _lastButtonWasright = false;

          processEvent(wxevent);
        },
        child: 

       MouseRegion(
        cursor: cursor,
        opaque: true,
        onEnter: (event) {
          final wxevent = WxMouseEvent( wxGetEnterWindowEventType() );
          wxevent.setEventObject( this );
          wxevent.setX( event.localPosition.dx.floor() ); 
          wxevent.setY( event.localPosition.dy.floor() ); 
          wxevent.setLeftDown( (event.buttons & kPrimaryMouseButton) != 0 );
          wxevent.setRightDown( (event.buttons & kSecondaryMouseButton) != 0 );
          wxevent.setMiddleDown( (event.buttons & kTertiaryButton) != 0 );
          processEvent(wxevent);
        },
        onExit: (event) {
          final wxevent = WxMouseEvent( wxGetLeaveWindowEventType() );
          wxevent.setEventObject( this );
          wxevent.setX( event.localPosition.dx.floor() ); 
          wxevent.setY( event.localPosition.dy.floor() ); 
          wxevent.setLeftDown( (event.buttons & kPrimaryMouseButton) != 0 );
          wxevent.setRightDown( (event.buttons & kSecondaryMouseButton) != 0 );
          wxevent.setMiddleDown( (event.buttons & kTertiaryButton) != 0 ); 
          processEvent(wxevent);
        },
        child: child
      ) );

      return child;
  }

  /// Called when the window is built: after this frame, its render object
  /// has the position and size set, see [getPosition] and [getSize]
  void _builtWithPosition() {
    if (!_positionSetSinceBuild && !_sizeSetSinceBuild) return;
    WidgetsBinding.instance.addPostFrameCallback( (_) {
      _positionSetSinceBuild = false;
      _sizeSetSinceBuild = false;
    } );
  }

  Widget _doBuildSizeEventHandler( BuildContext context, Widget child )
  {
    _builtWithPosition();
    return ReportSize( 
      key: _widgetKey,
      child: child, 
      onSizeChange: (size) {
        // Update size immediately, but send size event deferred
        _setSizeInternal( WxSize(size.width.round(),size.height.round()) );

        // Send window creation event deferred
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // The window must have been created if it received a size
          // from the layout algorithm
          if (!_hasSentWindowCreateEvent) {
            _hasSentWindowCreateEvent = true;
            final event = WxWindowCreateEvent( this );
            event.setEventObject(this);
            processEvent(event);
          }
        } );
      } 
    );
  }

  WxWindow? _findAncestorWithPrimaryFocus( WxWindow current )
  {
    if (current._focusNode != null) {
      if (current._focusNode!.hasPrimaryFocus) {
        return current;
      }
    }
    for (final child in current._children) {
      final pf = _findAncestorWithPrimaryFocus( child );
      if (pf != null) return pf;
    }
    return null;
  }

  Widget _doBuildSystemEventHandlers( BuildContext context, Widget child )
  {
    // with fixed paint, the painting goes behind the scroll view, see _build()
    if (((_eventHandlers != null) || (_onPaintFunc != null)) && !_paintsFixed()) {
      child = CustomPaint( painter: WxCustomPainter(this, context), child: child );
    }

    if (acceptsFocus())
    {
      if (_focusNode == null) {
        _focusNode = FocusNode();
        if (_focusPending) {
          _focusPending = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_hasFocus2) {
              _focusNode?.requestFocus();
            }
          });
        }
      }
      final focusCtrl = Focus (
        focusNode: _focusNode,
        autofocus: false,
        onFocusChange: (enter) {
          if (enter) {
            _hasFocus2 = true;
            _textInputConnection?.attach();
            final event = WxFocusEvent( wxGetSetFocusEventType(), getId() );
            event.setEventObject( this );
            processEvent(event);
          } else {
            _hasFocus2 = false;
            _textInputConnection?.detach();
            final event = WxFocusEvent( wxGetKillFocusEventType(), getId() );
            event.setEventObject( this );
            processEvent(event);
          }
        },
        onKeyEvent: (node, event)
        {
          // handled by a wxEVT_CHAR_HOOK handler already, see _wxOnCharHookKey
          if (identical( event, _wxCharHookConsumed )) {
            return KeyEventResult.handled;
          }
          if (!_focusNode!.hasPrimaryFocus)
          {
            WxWindow? primaryFocus = _findAncestorWithPrimaryFocus(this);
            // A window whose own focus node has the primary focus got the key
            // event itself already (see below); only send it if the focus is
            // in a Flutter widget inside of the window (e.g. its text field).
            // Key up events must not become key down events.
            final alreadySent = primaryFocus?._focusNode?.hasPrimaryFocus ?? false;
            if (primaryFocus != null && !alreadySent && event is! KeyUpEvent)
            {
              final wxevent = WxKeyEvent(wxGetKeyDownEventType());
              wxevent.setEventObject(primaryFocus);
              wxevent.setKeyCode( _getKeyCodeFromKeyEvent( event ) );
              if (primaryFocus.processEvent(wxevent)) {
                return KeyEventResult.handled;
              }
            }
            if (this is WxDialog) {
              if (event.logicalKey == LogicalKeyboardKey.escape) {
                final wxevent = WxCommandEvent( wxGetButtonEventType(), wxID_CANCEL );
                wxevent.setEventObject( this );
                if (processEvent(wxevent)) {
                  return KeyEventResult.handled;
                }
              } else 
              if (event.logicalKey == LogicalKeyboardKey.enter) {
                if (primaryFocus != null) {
                  if (primaryFocus.hasFlag(wxTE_PROCESS_ENTER)) {
                    return KeyEventResult.ignored;
                  }
                }
                final wxevent = WxCommandEvent( wxGetButtonEventType(), wxID_OK );
                wxevent.setEventObject( this );
                if (processEvent(wxevent)) {
                  return KeyEventResult.handled;
                }
              }
            }
            return KeyEventResult.ignored;
          }
          // int unicodeKey = _getUnicodeFromKeyEvent ( event );
          // int rawKeyCode = _getRawKeyFromKeyEvent( event );
          if (event is KeyDownEvent)
          {
            final wxevent = WxKeyEvent(wxGetKeyDownEventType());
            wxevent.setEventObject(this);
            wxevent.setKeyCode( _getKeyCodeFromKeyEvent( event ) );
            if (processEvent(wxevent)) {
              return KeyEventResult.handled;
            }
            // the text arrives from the input method, see _WxTextInputConnection
            if (_isTextInputKey(event)) {
              return KeyEventResult.ignored;
            }
            wxevent.setEventType(wxGetCharEventType());
            wxevent._unicode = _getUnicodeFromKeyEvent( event );
            if (processEvent(wxevent)) {
              return KeyEventResult.handled;
            }
          } else 
          if (event is KeyUpEvent)
          {
            final wxevent = WxKeyEvent(wxGetKeyUpEventType());
            wxevent.setEventObject(this);
            wxevent.setKeyCode( _getKeyCodeFromKeyEvent( event ) );
            if (processEvent(wxevent)) {
              return KeyEventResult.handled;
            }
          } else 
          if (event is KeyRepeatEvent) {
            final wxevent = WxKeyEvent(wxGetKeyDownEventType());
            wxevent.setEventObject(this);
            wxevent.setKeyCode( _getKeyCodeFromKeyEvent( event ) );
            if (processEvent(wxevent)) {
              return KeyEventResult.handled;
            }
            if (_isTextInputKey(event)) {
              return KeyEventResult.ignored;
            }
          }
          // return event.logicalKey == LogicalKeyboardKey.tab ? KeyEventResult.ignored : KeyEventResult.handled;
          return KeyEventResult.ignored;
        },
        child: child
      );

      child = focusCtrl;
    }

    return child;
  }

  Widget _doBuildBackgroundAndBorder( BuildContext context, Widget child )
  {
    // _doBuildBackgroundAndBorder also gets called by WxControl
    child = _doBuildTooltip( context, child );
    
    if (_backgroundColour != null) {
      child = ColoredBox(color: 
      Color.fromARGB( _backgroundColour!.alpha, _backgroundColour!.red, 
                      _backgroundColour!.green, _backgroundColour!.blue), 
      child: child );
    }
    

    if ((_style & wxBORDER_SIMPLE) != 0) {
      child = DecoratedBox( 
        decoration: BoxDecoration(
           border: Border.all(
             width: 0.5,
             color: wxTheApp.isDark() ? Colors.grey : Colors.black,
             ) ),
        child: Padding(padding: EdgeInsetsGeometry.all(1), child: child ) );
    } else 
    if ((_style & wxBORDER_DOUBLE) != 0) {
      child = DecoratedBox( 
        decoration: BoxDecoration(
           border: Border.all( 
            width: 1.5,
            color: wxTheApp.isDark() ? Colors.grey : Colors.black,
             ) ),
        child: Padding(padding: EdgeInsetsGeometry.all(2), child: child ) );
    } 
    // do other borders ?

    if (_disabled) {
      child = AbsorbPointer(
        absorbing: true,
        child: Opacity(
          opacity: 0.4,
          child: child
      ) );
    }

    return child;
  }

  // [clientArea], if given (see WxFrame._buildClientArea), puts what fills
  // the client area into its place; windows placed by hand go over the result,
  // so that they can be placed over the status bar.
  Widget _doBuildChildrenWithOrWithoutSizer( BuildContext context, { Widget Function(Widget content)? clientArea } )
  {
    if (_sizer != null)
    {
      for (final child in _children) {
        child._hasBeenBuiltWithinSizer = false;
      }
      Widget finalWidget = _sizer!._build( context, this );
      if (clientArea != null) {
        finalWidget = clientArea( finalWidget );
      }

      List<WxWindow> floatingChildren = [];
      for (final child in _children) {
        if (child._hasBeenBuiltWithinSizer) continue;
        if (child._hidden) continue;
        if (child is WxNonOwnedWindow) continue;
        floatingChildren.add( child );
      }

      if (floatingChildren.isNotEmpty)
      {
        Stack stack = Stack( children: <Widget>[] );

        // add sizer widget first
        stack.children.add( 
          Positioned(
            top: 0,
            left: 0,
            bottom: 0,
            right: 0,
            child: finalWidget ) );

        // paint other windows over
        for (WxWindow child in floatingChildren)
        {
          if (!child.isShown()) continue;
          if (child is WxNonOwnedWindow) continue;
          WxPoint pos = child._position;  // don't use getPosition to avoid correction for scrolling
          WxSize childSize = child._initialSize;
          if (((childSize.x < 1) || (childSize.y < 1)) && (child is! WxControl) && (child._sizer == null)) {
            // Cannot place a custom window with size anywhere
            continue;
          }
          stack.children.add( 
            Positioned(
              top: pos.y.toDouble(),
              left: pos.x.toDouble(),
              width: childSize.x > 0 ? childSize.x.toDouble() : null,
              height: childSize.y > 0 ? childSize.y.toDouble() : null,
              child: child._build( context ) ) );
        }
        finalWidget = stack;
      }

      return finalWidget;
    } 
    else 
    {
      Widget finalWidget = _doBuildChildrenNoSizer(context, clientArea: clientArea);

      return finalWidget;
    }
  }

  Widget _doBuildChildrenNoSizer( BuildContext context, { Widget Function(Widget content)? clientArea } )
  {
    final clientSize = getClientSize();

    // If setVirtualSize() has been called but the client area
    // is bigger than that, then stretch out to the entire clien
    // area using -1 here and double.infinity further down.
    //
    // Not in the directions in which the target window of a scrolled
    // window scrolls: the scroll view doesn't bound them, so
    // double.infinity would make the content infinitely large (scrollable,
    // but without a scrollbar). There the content gets the size 0 and
    // _withViewportMinSize() makes it as big as the visible area.
    //
    // There also if it is just as large as the client area: the client size
    // is rounded (1501 for 1500.6 pixels, usual with a scaled display), and
    // content that is larger by a part of a pixel would get a scrollbar.
    final scrolledV = (_scrollOwnerWindow != null);
    final scrolledH = scrolledV && !_scrollOwnerWindow!._onlyVerticalScrolling();
    int vX = _virtualSize.x;
    if (clientSize.x > vX || (scrolledH && clientSize.x == vX)) vX = -1;
    int vY = _virtualSize.y;
    if (clientSize.y > vY || (scrolledV && clientSize.y == vY)) vY = -1;

    // an explicit size given overrides everything
    int width = max(vX,_initialSize.x);
    int height = max(vY,_initialSize.y);

    final double w = width > 0 ? width.toDouble() : (scrolledH ? 0.0 : double.infinity);
    final double h = height > 0 ? height.toDouble() : (scrolledV ? 0.0 : double.infinity);

    if (_children.isEmpty)
    {
      if (clientArea != null) {
        return clientArea( const SizedBox.expand() );
      }
      return SizedBox( width: w, height: h );
    }

    if (/* (this is WxPanel) || */(this is WxNonOwnedWindow))
    {
      int nonTLWs = 0;
      WxWindow? onlyChild;
      for (WxWindow child in _children) {
        if (child is WxNonOwnedWindow) continue;
        if (!child.isShown())
        {
          // If there are hidden windows, don't try this
          nonTLWs = 0;
          break;
        } 
        nonTLWs++;
        onlyChild = child;
        if (nonTLWs == 2) break;
      }
      if (nonTLWs == 1) {
        final content = onlyChild!._build(context);
        return clientArea != null ? clientArea( content ) : content;
      }
    }

    Stack stack = Stack( children: <Widget>[] );
    if (clientArea != null) {
      stack.children.add( Positioned.fill( child: clientArea( const SizedBox.expand() ) ) );
    }
    for (WxWindow child in _children)
    {
      if (!child.isShown()) continue;
      if (child is WxNonOwnedWindow) continue;
      WxPoint pos = child._position;  // don't use getPosition to avoid correction for scrolling
      WxSize childSize = child._initialSize;
      if (((childSize.x < 1) || (childSize.y < 1)) && (child is! WxControl) && (child._sizer == null)) {
        // Cannot place a custom window with size anywhere
        continue;
      }
      stack.children.add( 
        Positioned(
          top: pos.y.toDouble(),
          left: pos.x.toDouble(),
          width: childSize.x > 0 ? childSize.x.toDouble() : null,
          height: childSize.y > 0 ? childSize.y.toDouble() : null,
          child: child._build( context ) ) );
    }

    if (clientArea != null) {
      // not the size given to the constructor, which is that of the frame
      return SizedBox.expand( child: stack );
    }

    return SizedBox( width: w, height: h, child: stack );
  }

  /// Used internally in parallel to [WxIdleEvent]s.
  void onInternalIdle() {
  }
  void _updateTheme() {
  }

  /// Shows a popup menu at the given [pos] or next to the mouse cursor
  /// if no [pos] is given.
  /// 
  /// The menu entries will be updated using a [WxUpdateUIEvent] event
  /// before showing the actual menu.
  Future<bool> popupMenu( WxMenu menu, { WxPoint pos = wxDefaultPosition } ) async
  {
    BuildContext? context = _navigatorKey.currentContext;
    if (context == null) {
      wxLogError("No context to build popup menu" );
      return false;
    }

    menu.onInternalIdle();

    double x = pos.x.toDouble();
    double y = pos.y.toDouble();
    if (pos == wxDefaultPosition) {
      x = _globalMousePosition.x.toDouble();
      y = _globalMousePosition.y.toDouble();
    } else {
      final p = clientToScreen( pos );
      x = p.x.toDouble();
      y = p.y.toDouble();
    }

    final event = WxMenuEvent( wxGetMenuOpenEventType(), -1, menu: menu );
    event.setEventObject( menu ); 
    menu.processEvent(event);

    double right = MediaQuery.sizeOf(context).width - x;
    double bottom = MediaQuery.sizeOf(context).height - y;
    await showMenu( 
      position: RelativeRect.fromLTRB(x, y, right, bottom),
      context: context, 
      shadowColor: wxTheApp._getSeedColor(),
      popUpAnimationStyle: AnimationStyle(
        duration: Duration()
      ),
      items: menu._buildPopMenu(context, this ) );

    final event2 = WxMenuEvent( wxGetMenuCloseEventType(), -1, menu: menu );
    event2.setEventObject( menu ); 
    menu.processEvent(event2);

    return true;
  }

  /// Sets the window to have the [cursor] or fall back to the default one
  void setCursor( WxCursor? cursor ) {
    _cursor = cursor;
    _setState();
  }

  /// Returns current cursor or null, if default one is used
  WxCursor? getCursor() {
    return _cursor;
  }

  /// If any [WxSizer] has been associated with this window, perform a layout.
  /// 
  /// The window or dialog will perform a layout when initially shown, but
  /// when something changes _after_ the window was shown, then you need
  /// to call layout. In wxDart Flutter, the window layout will get updated
  /// automatically eventually but calling [layout] will do it immediatly.
  void layout() {
    _setState();
  }

  /// Associate [sizer] with this window
  void setSizer( WxSizer sizer ) {
    _sizer = sizer;
    sizer._setOwningWindow( this );
    sizer._testParentWindow();
  }

  /// Returns the [WxSizer] currently associated with this window, or null
  WxSizer? getSizer() {
    return _sizer;
  }

  /// Associate [sizer] with this window and resize it to make it fit the 
  /// minimal constraints of it. Under wxDart Flutter, the fitting is automatically
  /// achieved by the Flutter layout mechanism. 
  void setSizerAndFit( WxSizer sizer ) {
    _sizer = sizer;
  }

  /// Returns the parent of this window, or null, if this window does not have
  /// a parent window (only possible toplevel windows) 
  WxWindow? getParent() {
    return _parent;
  }

  List<WxWindow> _getChildren() {
    return _children;
  }

  /// Adds [child] to the list of child windows of this window  
  void addChild( WxWindow child ) {
    _children.add( child );
  }

  /// Removes the [child] window from the list of child windows of this window  
  void removeChild( WxWindow child ) {
    _children.remove( child );
  }

  /// Show or hide window (depending on [show])
  void show( { bool show = true } )
  {
    _hidden = !show;
    if (_children.isNotEmpty && (show==false) && (_scrollOwnerWindow != null))
    {
      // required to not make TwoDimensionalScrollView crash with this:
      // flutter: Null check operator used on a null value
      // flutter: #0      RenderObject.invokeLayoutCallback (package:flutter/src/rendering/object.dart:2893)
      // flutter: #1      RenderTwoDimensionalViewport.performLayout (package:flutter/src/widgets/two_dimensional_viewport.dart:1252)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _setState( ignoreOwnVisibility: true );
      });
      // a post frame callback alone does not cause a frame
      WidgetsBinding.instance.scheduleFrame();
    }
    else
    {
      _setState( ignoreOwnVisibility: true );
    }
  }

  /// Hide window
  void hide() {
    show( show: false );
  }

  /// Returns true if not hidden.
  /// 
  /// The window may still be hidden behind other windows or
  /// off-screen or not yet actually shown.
  bool isShown() {
    return !_hidden;
  }

  /// Returns true if enabled
  /// 
  /// see [enable] and [disable]
  bool isEnabled() {
    return !_disabled;
  }

  /// Enables the control (usually the default)
  /// 
  /// see [disable]
  void enable( { bool enable=true} ) {
    _disabled = !enable;
    _setState();
  }

  /// Disables the control (usually turn it grey)
  /// 
  /// see [enable]
  void disable() {
    enable( enable: false );
  }

  /// Refreshes window. If a batch of updates is happening, you
  /// may want to freeze and then thaw the window.
  /// 
  /// see [freeze] and [thaw]
  void refresh() {
    _repaintNotifier.value++;
  }

  /// Refreshes the given part of the window. Here, the whole window is repainted.
  /// 
  /// see [refresh]
  void refreshRect( WxRect rect ) {
    refresh();
  }

  ///
  /// Changes of a hidden window need no rebuild, except the change of its
  /// own visibility ([ignoreOwnVisibility], used by [show]): hiding a window
  /// must remove it from the screen.
  void _setState( { bool ignoreOwnVisibility = false } )
  {
    if (_frozen) return;

    bool hidden = !ignoreOwnVisibility && !isShown();
    WxWindow? current = this;
    while (!hidden && (current is! WxNonOwnedWindow)) {
      current = current!.getParent();
      if (current == null) break;
      hidden = !current.isShown();
    }
    if (hidden) return;

    wxTheApp._setState();
  }

  /// Stops updates to this window if a batch of updates occur
  /// 
  /// see [thaw]
  void freeze() {
    _frozen = true;
  }

  /// Updates window at the end of a batch of updates occur
  /// 
  /// see [freeze] and [isFrozen]
  void thaw() {
    _frozen = false;
    _setState();
  }

  /// Returns true if window doesn't update while in a batch
  /// of smaller updates
  /// 
  /// see [freeze] and [thaw]
  bool isFrozen() {
    return _frozen;
  }

  /// Returns true if window uses a backing store (double buffering against flicker)
  bool isRetained() {
    return true;
  }

  /// Returns ID of the window
  int getId() {
    return _id;
  }

  /// Sets the ID of the window
  void setId( int id ) {
    _id = id;
  }

  /// Captures mouse
  /// 
  /// see [releaseMouse] and [hasCapture]
  ///
  /// In wxDart Flutter the moves and the release of a pressed button go to
  /// the window where it was pressed anyway, also outside of it (Flutter
  /// sends all events of a pointer to the widgets it hit when it went
  /// down), which is what a capture is used for while dragging. 
  void captureMouse() {
    _captureMouse = true;
  }

  /// Releases mouse capture
  /// 
  /// see [captureMouse] and [hasCapture]
  void releaseMouse() {
    _captureMouse = false;
  }

  /// Returns true if mouse is being captured
  /// 
  /// see [captureMouse] and [releaseMouse]
  bool hasCapture() {
    return _captureMouse;
  }

  /// Tries to set the focus to this window/control
  void setFocus() {
    if (_focusNode != null) {
      if (!_hasFocus2) {
        _focusNode!.requestFocus();
      }
    } else {
      // Request focus before creation: done when the focus node has been
      // created, which may be later than the next frame (e.g. on a page
      // of a notebook that is not shown yet), see _doBuildSystemEventHandlers()
      _focusPending = true;
    }
  }

  /// Returns true if the window currently has the keyboard focus
  bool hasFocus() {
    return _hasFocus2;
  }

  /// Indicates if the control can receive the focus from keyboard. Cannot be overridden in wxDart yet.
  /// 
  /// Use [disableFocusFromKeyboard], [setCanFocus], [isFocusable] and [canAcceptFocus]
  bool acceptsFocusFromKeyboard() { 
    return acceptsFocus() && !_disableAcceptsFocusFromKeyboard;
  }

  /// Indicates if the control can receive the focus. Cannot be overridden in wxDart yet.
  /// 
  /// Use [setCanFocus], [isFocusable] and [canAcceptFocus]
  bool acceptsFocus() {
    return _acceptsFocus;
  }

  /// Indicate that this window or control cannot received the focus.
  /// 
  /// Use [acceptsFocus], [isFocusable] and [canAcceptFocus]
  void setCanFocus( bool canFocus ) {
    _acceptsFocus = canFocus;
  }

  void disableFocusFromKeyboard( ) {
    _disableAcceptsFocusFromKeyboard = true;
  }

  // ------------------------- text input ----------------------

  WxTextInputClient? _textInputClient;
  _WxTextInputConnection? _textInputConnection;

  /// Lets [client] receive the text input of the system (input methods,
  /// accent choosers, on-screen keyboards) while this window has the
  /// focus. Pass null to stop. See [WxTextInputClient].
  void setTextInputClient( WxTextInputClient? client ) {
    _textInputClient = client;
    if (client == null) {
      _textInputConnection?.detach();
      _textInputConnection = null;
    } else {
      _textInputConnection ??= _WxTextInputConnection( this );
      if (_hasFocus2) _textInputConnection!.attach();
    }
  }

  /// Returns the client set with [setTextInputClient]
  WxTextInputClient? getTextInputClient( ) => _textInputClient;

  /// Tells the system that the text, the selection or the position of
  /// the cursor of the [WxTextInputClient] changed.
  void updateTextInputState( ) {
    _textInputConnection?.sync();
  }

  /// Discards a running composition of the input method, e.g. after the
  /// whole text of the [WxTextInputClient] was replaced.
  void resetTextInput( ) {
    final connection = _textInputConnection;
    if (connection != null && connection.isAttached) {
      connection.detach();
      connection.attach();
    }
    _textInputClient?.endComposition();
  }

  /// Sends confirmed text as char events, as if it was typed
  void _sendTextAsChars( String text ) {
    for (final rune in text.runes) {
      final event = WxKeyEvent( wxGetCharEventType() );
      event.setId( getId() );
      event.setEventObject( this );
      event._unicode = rune;
      event._keyCode = rune < 0x10000 ? rune : WXK_NONE;
      processEvent( event );
    }
  }

  /// With a text input client, keys that produce text go to the input
  /// method (which may compose with them) instead of becoming char events
  bool _isTextInputKey( KeyEvent event ) {
    if (_textInputConnection == null || !_textInputConnection!.isAttached) return false;
    final character = event.character;
    if (character == null || character.isEmpty) return false;
    final c = character.runes.first;
    if (c < 32 || c == 127) return false;
    final keyboard = HardwareKeyboard.instance;
    return !keyboard.isControlPressed && !keyboard.isMetaPressed;
  }

  /// Not implemented in wxDart yet
  /// 
  bool acceptsFocusRecursively( ) {
    return true;
  }

  /// Returns true if this window/control can accept focus, is shown and is enabled
  bool isFocusable() {
    return acceptsFocus() && isShown() && isEnabled();
  }

  /// Returns true if this window/control can accept focus from keyboard navigation, is shown and is enabled
  bool canAcceptFocusFromKeyboard( ) {
    return acceptsFocusFromKeyboard() && isShown() && isEnabled();
  }

  /// Returns true if this window or one of its child windows can accept focus, is shown and is enabled
  bool canAcceptFocus( ) {
    return acceptsFocusRecursively() && isShown() && isEnabled();
  }

  void _sendFocusEvents( bool enter ) 
  {
    _setState();
          if (enter) {
            _hasFocus2 = true;
            _textInputConnection?.attach();
            final event = WxFocusEvent( wxGetSetFocusEventType(), getId() );
            event.setEventObject( this );
            processEvent(event);
          } else {
            _hasFocus2 = false;
            _textInputConnection?.detach();
            final event = WxFocusEvent( wxGetKillFocusEventType(), getId() );
            event.setEventObject( this );
            processEvent(event);
          }
  }

  /// Returns window style/flag
  /// 
  /// Same as [getWindowStyleFlag]
  int getWindowStyle() {
    return _style;
  }

  /// Returns window style/flag
  /// 
  /// Same as [getWindowStyle]
  int getWindowStyleFlag() {
    return _style;
  }

  /// Returns true if the window style/flag was set
  bool hasFlag( int flag ) {
    return _style & flag != 0;
  }

  /// Sets window style/flag. Many style can only be
  /// created in the constructor of a control and have no effect when set later.
  /// 
  /// Same as [setWindowStyle]
  void setWindowStyleFlag( int style ) {
    _style = style;
    _setState();
  }

  /// Same as [setWindowStyleFlag]
  void setWindowStyle( int style ) {
    _style = style;
    _setState();
  }

  /// Associates the given drop target to this window. This
  /// allows data to be dropped on this window from a drag and
  /// drop operation.
  /// 
  /// See [WxDropTarget]
  void setDropTarget( WxDropTarget? target ) {
    _dropTarget = target;
  }

  /// Sets the tooltip for the window
  /// 
  /// See [unsetToolTip]
  void setToolTip( String tip ) {
    _tooltip = tip;
    _setState();
  }

  /// Removes the tooltip from the window
  /// 
  /// See [setToolTip]
  void unsetToolTip( ) {
    _tooltip = null;
    _setState();
  }

  /// Returns the tooltip text
  /// 
  /// See [setToolTip]
  String getToolTipText( ) {
    return _tooltip ?? "";
  }


  void printChildren() {
    for (WxWindow child in _children) {
      child.printName();
    }
  }

  // internal -----------------------

  /// Returns the x device offset relevant for scrolling
  int getDeviceOffsetX() {
    return _deviceOffsetX;
  }
  /// Returns the y device offset relevant for scrolling
  int getDeviceOffsetY() {
    return _deviceOffsetY;
  }

  bool _handleScrollMetricsNotification(ScrollMetricsNotification notification) {
    // print( "ScrollMetricsNotification" );
    return false;
  }
  bool _handleScrollNotification(ScrollNotification notification) {
    if (_scrollOwnerWindow == null) return false;
    if (notification is ScrollEndNotification) {
      if (_blockScrollEvents) return false;
      // print( "End ScrollNotification" );
      _blockScrollEvents = true;
      _scrollOwnerWindow!._blockScrollEvents = true;

      /* int vPos = (_scrollOwnerWindow!.verticalController.offset / _pixelsPerUnitY).floor();
      _scrollOwnerWindow!.verticalController.jumpTo( (vPos*_pixelsPerUnitY).toDouble() );
      int hPos = (_scrollOwnerWindow!.horizontalController.offset / _pixelsPerUnitX).floor(); 
      _scrollOwnerWindow!.horizontalController.jumpTo( (hPos*_pixelsPerUnitX).toDouble() ); */

      _blockScrollEvents = false;
      _scrollOwnerWindow!._blockScrollEvents = false;
    }
    return false;
  }
}

/// helper functions

// ------------------------- wxEVT_CHAR_HOOK ----------------------

// The last key event that a wxEVT_CHAR_HOOK handler handled; the focus
// handlers of the windows ignore it then.
KeyEvent? _wxCharHookConsumed;
bool _wxCharHookInstalled = false;

/// Sends wxEVT_CHAR_HOOK for every key press, before the key down event.
/// As in wxDart Web it goes to the top level window of the window with the
/// focus (event object: that window), or to the top level window in front
/// if no window has the focus (key events reach a window only through its
/// focus node in Flutter, so shortcuts would not work without a focus).
/// A handler that does not skip the event ends its processing. Installed
/// once by WxApp.
void _wxInstallCharHook() {
  if (_wxCharHookInstalled) return;
  _wxCharHookInstalled = true;
  HardwareKeyboard.instance.addHandler( _wxOnCharHookKey );
}

// the deepest window in [win] whose focus node has the focus
WxWindow? _wxFindFocusedIn( WxWindow win ) {
  if (!(win._focusNode?.hasFocus ?? false) && win._focusNode != null) return null;
  for (final child in win._children) {
    final found = _wxFindFocusedIn( child );
    if (found != null) return found;
  }
  return (win._focusNode?.hasFocus ?? false) ? win : null;
}

// Called by HardwareKeyboard before the focus system gets the event (which
// it gets whatever this returns, hence _wxCharHookConsumed)
bool _wxOnCharHookKey( KeyEvent event ) {
  if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
  WxTopLevelWindow? tlw;
  WxWindow? target;
  for (int i = _topLevelWindows.length-1; i >= 0; i--) {
    final current = _topLevelWindows[i];
    if (!current.isShown()) continue;
    final focused = _wxFindFocusedIn( current );
    if (focused != null) {
      tlw = current;
      target = focused;
      break;
    }
    if (tlw == null) {
      tlw = current;
      target = current;
    }
  }
  if (tlw == null || target == null) return false;
  final hook = WxKeyEvent( wxGetCharHookEventType() );
  hook.setEventObject( target );
  hook.setId( target.getId() );
  hook.setKeyCode( _getKeyCodeFromKeyEvent( event ) );
  hook._unicode = _getUnicodeFromKeyEvent( event );
  if (tlw.processEvent( hook )) {
    _wxCharHookConsumed = event;
    return true;
  }
  return false;
}

int _getUnicodeFromKeyEvent ( KeyEvent event ) 
{
  final character = event.character;
  if (character == null || character.isEmpty) return 0;
  return character.runes.first;
}

// The keys of the digits, by what they are on a US keyboard.
final Map<PhysicalKeyboardKey, int> _wxDigitKeys = {
  PhysicalKeyboardKey.digit0: 48, PhysicalKeyboardKey.digit1: 49, PhysicalKeyboardKey.digit2: 50,
  PhysicalKeyboardKey.digit3: 51, PhysicalKeyboardKey.digit4: 52, PhysicalKeyboardKey.digit5: 53,
  PhysicalKeyboardKey.digit6: 54, PhysicalKeyboardKey.digit7: 55, PhysicalKeyboardKey.digit8: 56,
  PhysicalKeyboardKey.digit9: 57,
};

int _getKeyCodeFromKeyEvent( KeyEvent event )
{
  // The digit of a shortcut such as Ctrl+Shift+8. As in wxWidgets the key code
  // is that of the key without Shift, whereas some platforms report what it
  // would type ('*' or '(', depending on the keyboard layout).
  final keyboard = HardwareKeyboard.instance;
  if (keyboard.isShiftPressed && !keyboard.isAltPressed && (keyboard.isControlPressed || keyboard.isMetaPressed)) {
    final digit = _wxDigitKeys[event.physicalKey];
    if (digit != null) return digit;
  }
  switch (event.logicalKey)
  {
    case LogicalKeyboardKey.arrowUp:          return WXK_UP;
    case LogicalKeyboardKey.arrowDown:        return WXK_DOWN;
    case LogicalKeyboardKey.arrowRight:       return WXK_RIGHT;
    case LogicalKeyboardKey.arrowLeft:        return WXK_LEFT;
    case LogicalKeyboardKey.space:            return WXK_SPACE;
    case LogicalKeyboardKey.enter:            return WXK_RETURN;
    case LogicalKeyboardKey.numpadEnter:      return WXK_RETURN;
    case LogicalKeyboardKey.home:             return WXK_HOME;
    case LogicalKeyboardKey.end:              return WXK_END;
    case LogicalKeyboardKey.pageUp:           return WXK_PAGEUP;
    case LogicalKeyboardKey.pageDown:         return WXK_PAGEDOWN;
    case LogicalKeyboardKey.add:              return WXK_PLUS;
    case LogicalKeyboardKey.minus:            return WXK_MINUS;
    case LogicalKeyboardKey.escape:           return WXK_ESCAPE;
    case LogicalKeyboardKey.backspace:        return WXK_BACK;
    case LogicalKeyboardKey.f1:               return WXK_F1;
    case LogicalKeyboardKey.f2:               return WXK_F2;
    case LogicalKeyboardKey.f3:               return WXK_F3;
    case LogicalKeyboardKey.f4:               return WXK_F4;
    case LogicalKeyboardKey.f5:               return WXK_F5;
    case LogicalKeyboardKey.f6:               return WXK_F6;
    case LogicalKeyboardKey.f7:               return WXK_F7;
    case LogicalKeyboardKey.f8:               return WXK_F8;
    case LogicalKeyboardKey.f9:               return WXK_F9;
    case LogicalKeyboardKey.f10:              return WXK_F10;
    case LogicalKeyboardKey.f11:              return WXK_F11;
    case LogicalKeyboardKey.f12:              return WXK_F12;

    case LogicalKeyboardKey.tab:              return WXK_TAB;
    case LogicalKeyboardKey.delete:           return WXK_DELETE;
    case LogicalKeyboardKey.insert:           return WXK_INSERT;

    case LogicalKeyboardKey.alt:              return WXK_ALT;
    case LogicalKeyboardKey.shift:            return WXK_SHIFT;
    case LogicalKeyboardKey.control:          return WXK_CONTROL;

    case LogicalKeyboardKey.exclamation:      return WXK_EXCLAMATION;
    case LogicalKeyboardKey.numberSign:       return WXK_NUMBER_SIGN;
    case LogicalKeyboardKey.dollar:           return WXK_DOLLAR;
    case LogicalKeyboardKey.percent:          return WXK_PERCENT;
    case LogicalKeyboardKey.ampersand:        return WXK_AMPERSAND;
    case LogicalKeyboardKey.asterisk:         return WXK_ASTERISK;
    case LogicalKeyboardKey.quoteSingle:      return WXK_SINGLE_QUOTE;
    case LogicalKeyboardKey.slash:            return WXK_SLASH;
    case LogicalKeyboardKey.backslash:        return WXK_BACKSLASH;
    case LogicalKeyboardKey.braceLeft:        return 123;
    case LogicalKeyboardKey.braceRight:       return 125;
    case LogicalKeyboardKey.tilde:            return WXK_TILDE;
    case LogicalKeyboardKey.bracketLeft:      return 91;
    case LogicalKeyboardKey.bracketRight:     return 93;

    case LogicalKeyboardKey.comma:            return WXK_COMMA;
    case LogicalKeyboardKey.question:         return WXK_QUESTION;
    case LogicalKeyboardKey.quote:            return WXK_DOUBLE_QUOTE;
    case LogicalKeyboardKey.period:           return WXK_PERIOD;
    case LogicalKeyboardKey.colon:            return WXK_COLON;
    case LogicalKeyboardKey.semicolon:        return WXK_SEMICOLON;
    case LogicalKeyboardKey.at:               return WXK_AT;
    case LogicalKeyboardKey.tilde:            return WXK_TILDE;
    case LogicalKeyboardKey.equal:            return WXK_EQUAL;
    case LogicalKeyboardKey.less:             return WXK_LESS;
    case LogicalKeyboardKey.greater:          return WXK_GREATER;

    // case LogicalKeyboardKey.divide:           return 47;
    case LogicalKeyboardKey.digit0:           return 48;
    case LogicalKeyboardKey.digit1:           return 49;
    case LogicalKeyboardKey.digit2:           return 50;
    case LogicalKeyboardKey.digit3:           return 51;
    case LogicalKeyboardKey.digit4:           return 52;
    case LogicalKeyboardKey.digit5:           return 53;
    case LogicalKeyboardKey.digit6:           return 54;
    case LogicalKeyboardKey.digit7:           return 55;
    case LogicalKeyboardKey.digit8:           return 56;
    case LogicalKeyboardKey.digit9:           return 57;
    case LogicalKeyboardKey.colon:            return 58;
    case LogicalKeyboardKey.semicolon:        return 59;
    case LogicalKeyboardKey.less:             return 60;
    case LogicalKeyboardKey.equal:            return 61;
    case LogicalKeyboardKey.greater:          return 62;
    case LogicalKeyboardKey.question:         return 63;
    case LogicalKeyboardKey.at:               return 64;

    case LogicalKeyboardKey.keyA:             return 65;
    case LogicalKeyboardKey.keyB:             return 66;
    case LogicalKeyboardKey.keyC:             return 67;
    case LogicalKeyboardKey.keyD:             return 68;
    case LogicalKeyboardKey.keyE:             return 69;
    case LogicalKeyboardKey.keyF:             return 70;
    case LogicalKeyboardKey.keyG:             return 71;
    case LogicalKeyboardKey.keyH:             return 72;
    case LogicalKeyboardKey.keyI:             return 73;
    case LogicalKeyboardKey.keyJ:             return 74;
    case LogicalKeyboardKey.keyK:             return 75;
    case LogicalKeyboardKey.keyL:             return 76;
    case LogicalKeyboardKey.keyM:             return 77;
    case LogicalKeyboardKey.keyN:             return 78;
    case LogicalKeyboardKey.keyO:             return 79;
    case LogicalKeyboardKey.keyP:             return 80;
    case LogicalKeyboardKey.keyQ:             return 81;
    case LogicalKeyboardKey.keyR:             return 82;
    case LogicalKeyboardKey.keyS:             return 83;
    case LogicalKeyboardKey.keyT:             return 84;
    case LogicalKeyboardKey.keyU:             return 85;
    case LogicalKeyboardKey.keyV:             return 86;
    case LogicalKeyboardKey.keyW:             return 87;
    case LogicalKeyboardKey.keyX:             return 88;
    case LogicalKeyboardKey.keyY:             return 89;
    case LogicalKeyboardKey.keyZ:             return 90;

  }
  return WXK_NONE;
}

int _getRawKeyFromKeyEvent( KeyEvent event )
{
  int raw = _getKeyCodeFromKeyEvent(event);
  return raw;
}

