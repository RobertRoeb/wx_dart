// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

/// [WxTopLevelWindow] that floats above other windows and usually displays
/// information or options. Different from [WxFrame] or [WxDialog], a
/// [WxPopupWindow] usually does not have any window decorations like
/// title bars or close buttons.
/// 
/// 
/// # Constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxPU_CONTAINS_CONTROLS | 0x0001 |

const int wxPU_CONTAINS_CONTROLS = 0x0001;

class WxPopupWindow extends WxNonOwnedWindow {

  /// Create the window
  WxPopupWindow( WxWindow parent, { int flags = wxBORDER_NONE } ) : super( parent, -1, style: flags ) {
    _controller = OverlayPortalController();
  }

  WxPoint _origin = wxDefaultPosition;
  WxSize _sizeOfParent = WxSize.zero;

  /// Positions the window on screen
  void position( WxPoint origin, WxSize size ) {
    _origin = origin;
    _sizeOfParent = size;
  }

  late OverlayPortalController _controller;

  // The window in whose page the popup is shown: the one it belongs to. That
  // need not be the main window, whose page is covered by those of the others.
  WxTopLevelWindow get _owner {
    WxWindow? window = getParent();
    while (window != null) {
      if (window is WxTopLevelWindow) return window;
      window = window.getParent();
    }
    return theTLW!;
  }

  @override
  void show( { bool show = true } ) {
    _hidden = !show;
    if (show) {
      _owner._popup = this;
      _controller.show();
      _setState();
    } else {
      final owner = _owner;
      if (owner._popup == this) owner._popup = null;
      _controller.hide();
      _setState( ignoreOwnVisibility: true );
    }
  }  

  Widget _buildOverlay(BuildContext context, Widget child)
  {
    final bkColor = wxGetSystemSettings().getColour( wxSYS_COLOUR_WINDOW );
    Widget finalWidget = OverlayPortal(
        controller: _controller!,
        child: child,
        overlayChildBuilder: (BuildContext context) {
          final size = getMinSize();
          return Positioned(
            left: (_origin.x + _sizeOfParent.x).toDouble(),
            top: (_origin.y + _sizeOfParent.y).toDouble(),
            width: size.x == -1 ? null : size.x.toDouble(),
            height: size.y == -1 ? null : size.y.toDouble(),
            child:
              Material(
                child:
                  Container(
                    color: Color( bkColor.getRGBA() ),
                    child: _doBuildChildrenWithOrWithoutSizer( context )
                ) )
          );
        }
    );

    finalWidget = _doBuildSizeEventHandler(context, finalWidget );

    return finalWidget;
  }
}

// ------------------------- wxPopupTransientWindow ----------------------

/// [WxPopupTransientWindow] is a specialized [WxPopupWindow] that gets
/// dismissed if the user clicks or taps outside of it. This can be vetoed.
/// 
/// Example usage:
///```dart
/// class MyWindow extends WxWindow {
///   MyWindow( WxWindow parent, int id ) : super( parent, id, wxDefaultPosition, wxDefaultSize, 0 )
///   {
///     _popup = WxPopupTransientWindow(this);
/// 
///     // Put a panel with two texts inside
///     final panel = WxPanel( _popup, -1 );
///     panel.setBackgroundColour(wxGREEN);
///     final sizer = WxColumn();
///     sizer.add( WxStaticText( panel, -1, "This is a wonderful WxTransientPopupwindow" ) );
///     sizer.add( WxStaticText( panel, -1, "Second line" ) );
///     panel.setSizerAndFit(sizer);
/// 
///     // Set size to the size of the content
///     _popup.setSize( panel.getSize() );
///   }
/// 
///   late WxPopupTransientWindow _popup;
/// 
///   void onSomeEvent( WxCommandEvent event )
///   {
///      // Position the popup at the right bottom corner
///      // of this window
///      WxPoint pos = clientToScreen( WxPoint(0,0) );
///      _popup.position( pos, getSize() );
/// 
///      // Show it - it will get dismissed by clicking
///      // or tapping outside of it
///      _popup.popup(null);
///   }
/// }
/// ```
/// 
/// # Events emitted
/// [PopupWindowDismiss](/wxdart/wxGetPopupWindowDismissEventType.html) event gets sent when the user clicks or taps outside of it. `veto()` keeps it open; not in wxDart Native, where it is closed already |
/// | ----------------- |
/// | void bindPopupWindowDismissEvent( void function( WxNotifyEvent event ), int id ) |
/// | void unbindPopupWindowDismissEvent() |

class WxPopupTransientWindow extends WxPopupWindow {
  WxPopupTransientWindow( super.parent, { super.flags } );

  /// Shows the window and gives focus to [focus] if any
  void popup( WxWindow? focus ) {
    show();
    if (focus != null) {
      focus.setFocus();
    }
  }

  /// Dismisses the window
  void dismiss( ) {
    hide();
  }

  // While shown, Escape dismisses the popup like a click outside of it (as
  // in wxDart Web), wherever the keyboard focus is
  bool _escapeHandlerAdded = false;

  @override
  void show( { bool show = true } ) {
    super.show( show: show );
    if (show && !_escapeHandlerAdded) {
      HardwareKeyboard.instance.addHandler( _onKey );
      _escapeHandlerAdded = true;
    } else if (!show && _escapeHandlerAdded) {
      HardwareKeyboard.instance.removeHandler( _onKey );
      _escapeHandlerAdded = false;
    }
  }

  @override
  bool destroy() {
    if (_escapeHandlerAdded) {
      HardwareKeyboard.instance.removeHandler( _onKey );
      _escapeHandlerAdded = false;
    }
    return super.destroy();
  }

  bool _onKey( KeyEvent key ) {
    if (key is! KeyDownEvent || key.logicalKey != LogicalKeyboardKey.escape) return false;
    final event = WxNotifyEvent( wxGetPopupWindowDismissEventType(), getId() );
    processEvent( event );
    if (event.isAllowed()) {
      dismiss();
    }
    return true;
  }

  @override 
  Widget _buildOverlay(BuildContext context, Widget child)
  {
    final bkColor = wxGetSystemSettings().getColour( wxSYS_COLOUR_WINDOW );
    Widget finalWidget = OverlayPortal(
        controller: _controller,
        child: child,
        overlayChildBuilder: (BuildContext context) {
          final size = getMinSize();
          return 
            Positioned(
              left: (_origin.x + _sizeOfParent.x).toDouble(),
              top: (_origin.y + _sizeOfParent.y).toDouble(),
              width: size.x == -1 ? null : size.x.toDouble(),
              height: size.y == -1 ? null : size.y.toDouble(),
              child:
                Material(
                  child:
                  TapRegion(
                    onTapOutside: (event) {
                      final event = WxNotifyEvent( wxGetPopupWindowDismissEventType(), getId() );
                      processEvent( event );
                      if (event.isAllowed()) {
                        dismiss();
                      }
                    },
                    child: 
                      Container(
                        color: Color( bkColor.getRGBA() ),
                        child: _doBuildChildrenWithOrWithoutSizer( context )
                    )
                  )
            ) );
        }
    );

    finalWidget = _doBuildSizeEventHandler(context, finalWidget );

    return finalWidget;
  }
}
