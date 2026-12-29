// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxNonOwnedWindow ----------------------

/// Base class for [WxTopLevelWindow] and [WxPopupWindow]
/// 
/// Destroy/delete interface
/// * [destroy]
/// * [isBeingDeleted]

class WxNonOwnedWindow extends WxWindow {
  WxNonOwnedWindow( WxWindow? parent, int id, { WxPoint pos = wxDefaultPosition, WxSize size = wxDefaultSize, int style = 0 } ) 
    : super( parent, id, pos, size, style );
    
  /// Returns true if this toplevel window has been scheduled for deletion
  /// 
  /// Toplevel windows do not get deleted immediately. Howerever, using
  /// [isBeingDeleted] is not a safe way to test against the early 
  /// destruction of the underlying C++ window in wxDart Native. 
  /// Override [WxWindow.dispose] instead.
  bool isBeingDeleted() {
    return _isBeingDeleted;
  }

  bool _isBeingDeleted = false;
}

// ------------------------- wxTopLevelWindow ----------------------

const int wxFULLSCREEN_NOMENUBAR   = 0x0001;
const int wxFULLSCREEN_NOTOOLBAR   = 0x0002;
const int wxFULLSCREEN_NOSTATUSBAR = 0x0004;
const int wxFULLSCREEN_NOBORDER    = 0x0008;
const int wxFULLSCREEN_NOCAPTION   = 0x0010;
const int wxFULLSCREEN_ALL         = wxFULLSCREEN_NOMENUBAR | wxFULLSCREEN_NOTOOLBAR |
                                     wxFULLSCREEN_NOSTATUSBAR | wxFULLSCREEN_NOBORDER |
                                     wxFULLSCREEN_NOCAPTION;

const int wxUSER_ATTENTION_INFO = 1;
const int wxUSER_ATTENTION_ERROR = 2;

const int wxCONTENT_PROTECTION_NONE = 0;
const int wxCONTENT_PROTECTION_ENABLED = 1;

const int wxSTAY_ON_TOP = 0x8000;
const int wxICONIZE = 0x4000;
const int wxMINIMIZE = wxICONIZE;
const int wxMAXIMIZE = 0x2000;
const int wxCLOSE_BOX = 0x1000;
const int wxSYSTEM_MENU = 0x0800;
const int wxMINIMIZE_BOX = 0x0400;
const int wxMAXIMIZE_BOX = 0x0200;
const int wxTINY_CAPTION = 0x0080;
const int wxRESIZE_BORDER = 0x0040;

/// Base class for [WxDialog] and [WxFrame]
/// 
/// This class defined the interface of the window with the window manager.
/// Many of the functions in this class are not available in wxDart Flutter
/// and do not make sense on mobile devices or in a web browser.
/// 
/// Showing and destroy interface
/// * [show]
/// * [hide]
/// * [showFullScreen]
/// * [isFullScreen]
/// * [canSetTransparent]
/// * [setTransparent]
/// 
/// Close/destroy/delete interface
/// * [close]
/// * [destroy]
/// * [isBeingDeleted]
/// 
/// Window decorations
/// * [setTitle]
/// * [getTitle]
/// * [enableCloseButton]
/// * [enableMaximizeButton]
/// * [enableMinimizeButton]
/// * [enableFullScreenView]
/// 
///  Position, sizing and hints
/// * [setSize]
/// * [setPosition]
/// * [centreOnScreen]
/// * [getSize]
/// * [getPosition]
/// * [setMinSize]
/// * [setMaxSize]
/// 
/// Window manager interface:
/// * [raise]
/// * [lower]
/// * [maximize]
/// * [minimize]
/// * [restore]
/// * [isAlwaysMaximized]
/// * [requestUserAttention]
/// TODO 
/// * [iconize]
/// * [setIcons]
/// * [indicateModified]
/// 
/// ## flag constants
/// | constant | value  |
/// | -------- | -------- |
/// | wxSTAY_ON_TOP | 0x8000 |
/// | wxCLOSE_BOX | 0x1000 |
/// | wxSYSTEM_MENU | 0x0800 |
/// | wxMINIMIZE_BOX | 0x0400 |
/// | wxMAXIMIZE_BOX | 0x0200 |
/// | wxTINY_CAPTION | 0x0080 |
/// | wxRESIZE_BORDER | 0x0040 |

class WxTopLevelWindow extends WxNonOwnedWindow {
  /// Creates a toplevel window. Don't use this class directly, use [WxFrame] or [WxDialog] instead.
  WxTopLevelWindow( super._parent, super._id, this._title, { super.pos = wxDefaultPosition, super.size = wxDefaultSize, super.style = wxDEFAULT_FRAME_STYLE } )
  {
    _topLevelWindows.add( this );

    _isTouch = wxTheApp.isTouch();
  }

  /// Sends a [WxSysColourChangedEvent] to this window and to all its
  /// children (not to other top level windows), as wxWidgets does when the
  /// system colours change. Every window gets its own event, whether or not
  /// a handler of a parent skipped it.
  void _sendSysColourChangedEvent()
  {
    final event = WxSysColourChangedEvent( id: getId() );
    event.setEventObject( this );
    processEvent( event );
    _recursiveSendSysColourChangedEvent( this );
  }

  // sends a WxDPIChangedEvent to this window and all its children (not to
  // other top level windows); the DPI is 96 times the device pixel ratio
  void _sendDPIChangedEvent( double oldRatio, double newRatio )
  {
    final oldDPI = (96 * oldRatio).round();
    final newDPI = (96 * newRatio).round();
    void send( WxWindow window ) {
      final event = WxDPIChangedEvent( id: window.getId() );
      event._oldDPI = WxSize( oldDPI, oldDPI );
      event._newDPI = WxSize( newDPI, newDPI );
      event.setEventObject( window );
      window.processEvent( event );
      for (final child in window._getChildren()) {
        if (child is WxTopLevelWindow) continue;
        send( child );
      }
    }
    send( this );
    refresh();
  }

  void _recursiveSendSysColourChangedEvent( WxWindow current )
  {
    for (final child in current._getChildren()) {
      if (child is WxTopLevelWindow) continue;
      final event = WxSysColourChangedEvent( id: child.getId() );
      event.setEventObject( child );
      child.processEvent( event );
      _recursiveSendSysColourChangedEvent( child );
    }
  }

  /// Used internally
  @override
  void onInternalIdle()
  {
    super.onInternalIdle();
    if (wxTheApp.isTouch() != _isTouch)
    {
      _isTouch = wxTheApp.isTouch();
      _sendSysColourChangedEvent();
    }
  }

  String _title;
  bool _hasBeenPushed = false;
  ModalRoute<Object?>? _route;  // the page of a frame but the main one, or that of a modal dialog
  bool _hasRequestedMoreIdleEvents = false;
  bool _isTouch = false;
  bool _isFullScreen = false;
  int _fullScreenFlags = 0;
  static bool _hasSentInitialIdleEvent = false;
  WxPopupWindow? _popup; 

  /// Shows window, or hides it if [show] is false.
  @override
  void show( { bool show = true } ) {
    // The main window is the Flutter window itself. Every other top level
    // window, with or without a parent, is shown as a page above it, as in
    // wxDart Web (there is one window on the screen).
    if (theTLW == this) {
      super.show( show: show );
      return;
    }

    if (show) {
      BuildContext? parentContext = _navigatorKey.currentContext;
      if (parentContext != null) {
        _hasBeenPushed = true;
        Navigator.push(parentContext, _route = MaterialPageRoute<void>(
           builder: (BuildContext context) => PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              WxCloseEvent event = WxCloseEvent( wxGetCloseWindowEventType(), id: getId() );
              event.setEventObject(this);
              event.setCanVeto(true);
              if (!processEvent(event)) {
                destroy();
              }
            },
            child: _build(context) ) )
           );
      }
    } else {
      BuildContext? parentContext = _navigatorKey.currentContext;
      if (parentContext != null) {
        _isBeingDeleted = true;
        Navigator.pop(parentContext);
        _hasBeenPushed = false;
        _parent?._children.remove(this);
      }
    }
    _hidden = !show;
    _setState();
  }

  /// Hide window
  @override
  void hide() {
    show( show: false );
  }

  bool _isDesktop() {
    if (wxIsWeb()) return false;
    return wxIsLinux() || wxIsMac() || wxIsMSW();
  }

  /// Sets the title of the window, usually displayed above the window.
  void setTitle( String title ) {
    _title = title;
    _setState();
    if (_isDesktop()) {
      // Does not exist yet
      // DesktopWindow.setTitle();
    }
  }

  /// Returns the title of the window
  String getTitle() {
    return _title;
  }

  /// Destroys the window and removes it from the list of child
  /// windows from the parent window, if any.
  /// 
  /// Deletion may occur in a deferred way, not immediately.
  @override
  bool destroy()
  {
    _isBeingDeleted = true;
    // WxFileDialog doesn't use push(), or the dialog was
    // created and never shown.
    if (_hasBeenPushed) {
      if (theTLW != this) {
        BuildContext? parentContext = _navigatorKey.currentContext;
        if (parentContext != null) {
          Navigator.pop(parentContext);
          _hasBeenPushed = false;
          final route = _route;
          if (route != null) {
            // The page is still built while it moves out: its windows (focus
            // nodes etc.) are needed until then
            _route = null;
            _topLevelWindows.remove( this );
            _parent?.removeChild( this );
            route.completed.then( (_) => dispose() );
            return true;
          }
        }
      } else {
        SystemNavigator.pop();
        _hasBeenPushed = false;
      }
    }
    _topLevelWindows.remove( this );

    return super.destroy();
  }

  /// Requests to close the window by sending a [WxCloseEvent]. If [force]
  /// is true, the close handler cannot veto it.
  ///
  /// Returns true if the event was handled and not vetoed, false if a
  /// handler vetoed it. Without a close handler the window is destroyed and
  /// the result is true. A handler may also keep the window (e.g. hide it):
  /// true does not guarantee that it was destroyed, use [destroy] for that.
  bool close( [bool force = false] )
  {
    WxCloseEvent event = WxCloseEvent( wxGetCloseWindowEventType(), id: getId() );
    event.setEventObject(this);
    event.setCanVeto(!force);
    if (processEvent(event)) {
      return !(event.canVeto() && event.getVeto());
    }
    destroy();
    return true;
  }

  /// Returns the position of the window on screen. The returned position
  // is relative to the top lever FlutterView in wxDart Flutter.
  @override
  WxPoint getPosition() {
    final RenderObject? renderObject = _widgetKey.currentContext?.findRenderObject();
    if (renderObject == null) {
      return WxPoint(-1, -1);
    }
    final RenderBox renderBox = renderObject as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    if ((offset.dx.isNaN) || (offset.dx.isInfinite) || (offset.dy.isNaN) || (offset.dy.isInfinite)) {
      return WxPoint(-1, -1);
    }
    return WxPoint( offset.dx.floor(), offset.dy.floor());
  }

  // Set the position of the window on screen. This is unsupported
  // in wxDart Flutter.
  @override
  void setPosition( WxPoint pos ) {
  }

  /// Brings window to the top (among its window siblings)
  @override
  void raise()
  {
  }

  /// Brings window to the back (among its window siblings)
  @override
  void lower()
  {
  }

  /// Instructs window manager to set minimum size of toplevel window.
  /// 
  /// This will not have any effect on mobile devices and the web.
  @override
  void setMinSize( WxSize minSize )
  {
    if ((theTLW == this) && _isDesktop()) {
      DesktopWindow.setMinWindowSize(Size(minSize.x.toDouble(), minSize.y.toDouble()));
    }
  }

  /// Instructs window manager to set maximum size of toplevel window.
  /// 
  /// This will not have any effect on mobile devices and the web.
  void setMaxSize( WxSize maxSize )
  {
    if ((theTLW == this) && _isDesktop()) {
      DesktopWindow.setMaxWindowSize(Size(maxSize.x.toDouble(), maxSize.y.toDouble()));
    }
  }

  /// Set the size of the window on screen. 
  /// 
  /// This will not have any effect on mobile devices and the web.
  @override
  void setSize( WxSize size )
  {
    if ((theTLW == this) && _isDesktop()) {
      DesktopWindow.setWindowSize(Size(size.x.toDouble(), size.y.toDouble()));
    }
  }

  /// Returns true if window supports transparency
  /// 
  /// see [setTransparent]
  bool canSetTransparent( ) {
    return false;
  }

  /// Makes window transparent with the given [alpha] value if it 
  /// supports transparency
  void setTransparent( int alpha ) {
  }

  /// wxDart Native: centre window on screen
  /// 
  /// See also [centreOnParent]
  void centreOnScreen( int direction ) {
  }

  /// Maximizes window
  /// 
  /// Not supported in wxDart Flutter
  void maximize() 
  {
  }

  /// Minimizes window
  /// 
  /// Not supported in wxDart Flutter
  void minimize() 
  {
  }

  /// wxDart Native: restores window if it was iconized or maximized
  /// 
  /// Not supported in wxDart Flutter
  void restore() 
  {
  }

  /// Returns true if this window is expected to be always maximized, 
  /// either due to platform policy or due to local policy regarding particular class.
  bool isAlwaysMaximized() {
    return true;
  }

/// Request to go into or leave fullscreen mode. Depending on the flags used,
/// this will hide menu, toolbar and titlebar- on contrast to [maximize].
/// 
/// ## flag constants
/// | constant | value (meaning) |
/// | -------- | -------- |
/// | wxFULLSCREEN_NOMENUBAR | 0x0001 |
/// | wxFULLSCREEN_NOTOOLBAR | 0x0002 |
/// | wxFULLSCREEN_NOSTATUSBAR | 0x0004 |
/// | wxFULLSCREEN_NOBORDER | 0x0008 |
/// | wxFULLSCREEN_NOCAPTION | 0x0010 |
/// | wxFULLSCREEN_ALL | all of them |
  void showFullScreen( { bool enable = true, int flags = wxFULLSCREEN_ALL } )
  {
    if ((theTLW == this) && _isDesktop()) {
      DesktopWindow.setFullScreen( enable );
      _isFullScreen = true;
      _fullScreenFlags = enable ? flags : 0;
    }
  }

  /// Returns true is the window is in full screen
  bool isFullScreen()
  {
    return _isFullScreen;
  }

  /// wxDart Native: request user attention
  void requestUserAttention( { int flags = wxUSER_ATTENTION_INFO } )
  {
    if ((theTLW == this) && _isDesktop()) {
      DesktopWindow.focus();
    }
  }

  /// Lets the window indicate that the content has been modified and needs to be saved.
  /// This is currently only supported on macOS under wxDart Native
  void indicateModified( bool modified ) {
  }

  /// Sets the icons representing the window in the task manager on Windows
  void setIcons( WxBitmapBundle icons ) {
  }

/// wxDart Native: enables fullscreen window button on macOS
/// 
/// ## flag constants
/// | constant | value (meaning) |
/// | -------- | -------- |
/// | wxFULLSCREEN_NOMENUBAR | 0x0001 |
/// | wxFULLSCREEN_NOTOOLBAR | 0x0002 |
/// | wxFULLSCREEN_NOSTATUSBAR | 0x0004 |
/// | wxFULLSCREEN_NOBORDER | 0x0008 |
/// | wxFULLSCREEN_NOCAPTION | 0x0010 |
/// | wxFULLSCREEN_ALL | all of them |
  bool enableFullScreenView( { bool enable = true, int flags = wxFULLSCREEN_ALL } )
  {
    return false;
  }

  /// wxDart Native: enables or disables close button
  bool enableCloseButton( bool enable ) {
    return false;
  }

  /// wxDart Native: enables or disables maximize button
  bool enableMaximizeButton( bool enable ) {
    return false;
  }

  /// wxDart Native: enables or disables minimize button
  bool enableMinimizeButton( bool enable ) {
    return false;
  }

  /// Returns button that gets triggered if ENTER is hit
  /// or null if unknown
  WxWindow? getDefaultItem( ) {
    return null;
  }

  Widget _buildTLW( BuildContext context, Widget child ) {
    if (!_hasSentInitialIdleEvent) {
      _hasSentInitialIdleEvent = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _callRecursiveOnInternalIdle( this );
        } );
    }

    Widget finalWidget = IdleDetector(
      onIdle: () {
        _hasRequestedMoreIdleEvents = false;
        _callRecursiveOnInternalIdle( this );
        if (_hasRequestedMoreIdleEvents) {
          // TODO, we cannot do this forever
          _hasRequestedMoreIdleEvents = false;
          _callRecursiveOnInternalIdle( this );
        }
      },
      idleTime: Duration(milliseconds: 0), 
      child: child );

    if (_popup != null) {
      finalWidget = _popup!._buildOverlay(context, finalWidget);
    }

    return finalWidget;
  }

  void _callRecursiveOnInternalIdle( WxWindow window )
  {
    for (final child in window._getChildren()) {
      if (child is! WxTopLevelWindow) {
        _callRecursiveOnInternalIdle(child);
      }
    }
    window.onInternalIdle();
    final event = WxIdleEvent( id: getId() );
    event.setEventObject( window );
    window.processEvent(event);
    if (event.moreRequested()) {
      _hasRequestedMoreIdleEvents = true;
    }
  }
}

