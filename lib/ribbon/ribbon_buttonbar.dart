// ---------------------------------------------------------------------------
// Name:        ribbon_buttonbar.dart
// Name:        src/ribbon/buttonbar.cpp, include/wx/ribbon/buttonbar.h from wxWidgets
// Purpose:     Ribbon control similar to a tool bar
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

/// Size information of a button for one of the three size classes
class _WxRibbonButtonBarButtonSizeInfo {
  bool isSupported = false;
  WxSize size = WxSize( 0, 0 );
  WxRect normalRegion = WxRect( 0, 0, 0, 0 );
  WxRect dropdownRegion = WxRect( 0, 0, 0, 0 );
}

/// A button in a specific layout (position and size class)
class _WxRibbonButtonBarButtonInstance {
  _WxRibbonButtonBarButtonInstance( this.base )
      : position = WxPoint( 0, 0 ),
        size = WxRibbonButtonBarButtonState.small;

  _WxRibbonButtonBarButtonInstance._copy( _WxRibbonButtonBarButtonInstance o )
      : base = o.base,
        position = o.position,
        size = o.size;

  WxPoint position;
  final WxRibbonButtonBarButtonBase base;

  /// Size class: [WxRibbonButtonBarButtonState.small], .medium or .large
  int size;

  _WxRibbonButtonBarButtonInstance clone() => _WxRibbonButtonBarButtonInstance._copy( this );
}

// Implementation notes:
// A button of a [WxRibbonButtonBar]
//
// In C++ the class is only defined in buttonbar.cpp, from the outside it is used
// as an opaque pointer. Here the reading accessors are public, the
// writing ones only inside the library.
//
// DEVIATION: C++ stores the bitmap bundles in vectors of the bar and remembers
// indices. Here the button holds its bundles itself.

/// A button of a [WxRibbonButtonBar], returned by [WxRibbonButtonBar.addButton]
/// and similar methods. Use the methods of the button bar to change it.
class WxRibbonButtonBarButtonBase {
  WxRibbonButtonBarButtonBase._( this.id, this.label, this.kind, this.helpString );

  String label;
  String helpString;
  final List<int> textMinWidth = [ 0, 0, 0 ];

  WxBitmapBundle? bundleLarge;
  WxBitmapBundle? bundleSmall;
  WxBitmapBundle? bundleLargeDisabled;
  WxBitmapBundle? bundleSmallDisabled;

  final List<_WxRibbonButtonBarButtonSizeInfo> sizes =
      List.generate( 3, (_) => _WxRibbonButtonBarButtonSizeInfo() );
  int minSizeClass = WxRibbonButtonBarButtonState.small;
  int maxSizeClass = WxRibbonButtonBarButtonState.large;
  Object? clientData;
  final int id;
  final int kind;
  int state = 0;

  /// Returns the id of the button
  int getId() => id;
  /// Returns the label of the button
  String getLabel() => label;
  /// Returns the help string, shown as tool tip
  String getHelpString() => helpString;
  /// Returns the kind of the button, see [WxRibbonButtonKind]
  int getKind() => kind;
  /// Returns the state of the button, a combination of [WxRibbonButtonBarButtonState] flags
  int getState() => state;
  /// Returns the data associated with the button
  Object? getClientData() => clientData;

  _WxRibbonButtonBarButtonInstance _newInstance() => _WxRibbonButtonBarButtonInstance( this );

  int _getLargestSize() {
    if (sizes[WxRibbonButtonBarButtonState.large].isSupported &&
        maxSizeClass >= WxRibbonButtonBarButtonState.large) {
      return WxRibbonButtonBarButtonState.large;
    }
    if (sizes[WxRibbonButtonBarButtonState.medium].isSupported &&
        maxSizeClass >= WxRibbonButtonBarButtonState.medium) {
      return WxRibbonButtonBarButtonState.medium;
    }
    assert( sizes[WxRibbonButtonBarButtonState.small].isSupported );
    return WxRibbonButtonBarButtonState.small;
  }

  /// C++: GetSmallerSize(size*, n). [size] is an in/out parameter: even with ok == false
  /// the result contains the size already reached, because C++ has also already
  /// changed it then, and callers partly use it anyway.
  ({bool ok, int size}) _getSmallerSize( int size, [ int n = 1 ] ) {
    for (; n > 0; --n) {
      if (size == WxRibbonButtonBarButtonState.large) {
        if (sizes[WxRibbonButtonBarButtonState.medium].isSupported &&
            minSizeClass <= WxRibbonButtonBarButtonState.medium) {
          size = WxRibbonButtonBarButtonState.medium;
          continue;
        }
        // continue as with medium (fallthrough in C++)
      }
      if (size == WxRibbonButtonBarButtonState.large ||
          size == WxRibbonButtonBarButtonState.medium) {
        if (sizes[WxRibbonButtonBarButtonState.small].isSupported &&
            minSizeClass <= WxRibbonButtonBarButtonState.small) {
          size = WxRibbonButtonBarButtonState.small;
          continue;
        }
      }
      return (ok: false, size: size);
    }
    return (ok: true, size: size);
  }
}

class _WxRibbonButtonBarLayout {
  WxSize overallSize = WxSize( 0, 0 );
  List<_WxRibbonButtonBarButtonInstance> buttons = [];

  void calculateOverallSize() {
    int w = 0;
    int h = 0;
    for (final instance in buttons) {
      final size = instance.base.sizes[instance.size].size;
      final right = instance.position.x + size.width;
      final bottom = instance.position.y + size.height;
      if (right > w) w = right;
      if (bottom > h) h = bottom;
    }
    overallSize = WxSize( w, h );
  }

  _WxRibbonButtonBarButtonInstance? findSimilarInstance( _WxRibbonButtonBarButtonInstance? inst ) {
    if (inst == null) return null;
    return findInstanceForBase( inst.base );
  }

  _WxRibbonButtonBarButtonInstance? findInstanceForBase( WxRibbonButtonBarButtonBase? base ) {
    if (base == null) return null;
    for (final instance in buttons) {
      if (identical( instance.base, base )) return instance;
    }
    return null;
  }
}

// Implementation notes:
// Ribbon control similar to a toolbar, with large and small buttons
//
// PORT STATUS: buttonbar.cpp ported, with the following exceptions:
//
// * Accessibility (wxRibbonButtonBarAccessible)
// * updateWindowUI (button state via update UI events)
// * drawKeyTipsFor of the bar (keytips themselves are stored)
//
// DEVIATIONS from C++ (please check):
//  * Overloads of addButton/insertButton are combined into one method each with
//    optional parameters.
//  * Bundles live in the button (see [WxRibbonButtonBarButtonBase]).
//  * getButtonBitmap( button, large ) instead of getButtonBitmap( imageIndex, large ).
//  * If the small bitmap is missing, C++ derives a bundle from it on insertion.
//    Here it is requested on every draw via getBitmap( size ) of the large bundle
//    (see [_bitmapFor], via _ribbonBitmapForSize), because the bitmap does not have to be loaded
//    yet on insertion. Accordingly SetScaleFactor is omitted.
//
// ASSUMPTIONS about wxDart (please check): WxBitmapBundle.makeDisabled() and
// WxBitmap.setScaleFactor( double ).

/// A ribbon control with buttons that have a bitmap and a label, as typically
/// used for the most important commands of a panel.
///
/// Each button can be shown in three size classes:
///
/// * large: large bitmap with the label below, one button per column
/// * medium: small bitmap with the label to the right, up to three per column
/// * small: only the small bitmap, up to three per column
///
/// The button bar calculates layouts from all buttons large to all buttons
/// small, and the panel chooses the largest one that fits. With
/// [setButtonMinSizeClass] and [setButtonMaxSizeClass] the size classes of single
/// buttons can be limited.
///
/// Each button has its own bitmap. The small bitmap is derived from the large
/// one, unless a small bitmap is given separately. All large bitmaps should
/// have the same size, all small ones as well.
///
/// There are four kinds of buttons:
///
/// * normal: sends a [RibbonButtonBarClicked](/wxdart/wxGetRibbonButtonBarClickedEventType.html) event
/// * dropdown: the whole button shows a dropdown arrow and sends a
///   [RibbonButtonBarDropdownClicked](/wxdart/wxGetRibbonButtonBarDropdownClickedEventType.html) event
/// * hybrid: the main part sends a clicked event, the arrow a dropdown event
/// * toggle: stays pressed until clicked again, [WxCommandEvent.getInt] tells
///   the new state
///
/// The button bar does not show a menu by itself after a dropdown event: call
/// [WxRibbonButtonBarEvent.popupMenu] in the event handler, which shows the menu
/// below the button.
///
/// Example usage:
/// ```dart
/// final shapes = WxRibbonButtonBar( shapesPanel );
/// shapes.addButton( idCircle, "Circle", circleBundle, helpString: "Draw a circle" );
/// shapes.addHybridButton( idTriangle, "Triangle", triangleBundle );
/// shapes.addDropdownButton( idPolygon, "Polygon", polygonBundle );
/// shapes.addToggleButton( idGrid, "Grid", gridBundle );
///
/// shapes.bindRibbonButtonBarClickedEvent( (event) => drawCircle(), idCircle );
/// shapes.bindRibbonButtonBarDropdownClickedEvent( (event) {
///   final menu = WxMenu();
///   menu.appendItem( idPentagon, "Pentagon" );
///   menu.appendItem( idHexagon, "Hexagon" );
///   event.popupMenu( menu );
/// }, idPolygon );
/// shapes.bindRibbonButtonBarClickedEvent( (event) {
///   showGrid( event.getInt() != 0 );
/// }, idGrid );
/// ```
///
/// Adding and removing buttons
/// * [addButton]
/// * [addDropdownButton]
/// * [addHybridButton]
/// * [addToggleButton]
/// * [insertButton]
/// * [insertDropdownButton]
/// * [insertHybridButton]
/// * [insertToggleButton]
/// * [deleteButton]
/// * [clearButtons]
/// * [realize]
///
/// Accessing buttons
/// * [getButtonCount]
/// * [getItem]
/// * [getItemById]
/// * [getItemId]
/// * [getItemRect]
/// * [getItemDropdownRect]
/// * [getActiveItem]
/// * [getHoveredItem]
/// * [setItemClientData]
/// * [getItemClientData]
///
/// Changing buttons
/// * [enableButton]
/// * [getButtonEnabled]
/// * [toggleButton]
/// * [setButtonIcon]
/// * [setButtonText]
/// * [setButtonTextMinWidth]
/// * [setButtonMinSizeClass]
/// * [setButtonMaxSizeClass]
/// * [setShowToolTipsForDisabled]
///
/// # Events emitted
///
/// [RibbonButtonBarClicked](/wxdart/wxGetRibbonButtonBarClickedEventType.html) event gets sent when a button (or the main part of a hybrid button) has been clicked. |
/// | ----------------- |
/// | void bindRibbonButtonBarClickedEvent( void function( [WxRibbonButtonBarEvent] event ), int id ) |
/// | void unbindRibbonButtonBarClickedEvent( int id ) |
///
/// [RibbonButtonBarDropdownClicked](/wxdart/wxGetRibbonButtonBarDropdownClickedEventType.html) event gets sent when the dropdown part of a button has been clicked. |
/// | ----------------- |
/// | void bindRibbonButtonBarDropdownClickedEvent( void function( [WxRibbonButtonBarEvent] event ), int id ) |
/// | void unbindRibbonButtonBarDropdownClickedEvent( int id ) |
class WxRibbonButtonBar extends WxRibbonControl {
  /// Creates the button bar in the panel [parent]
  WxRibbonButtonBar( WxWindow parent,
      { int id = wxID_ANY, WxPoint? pos, WxSize? size, int style = 0 } )
      : super( parent, id, pos: pos, size: size, style: wxBORDER_NONE )
  {
    _commonInit( style );
    _bindEvents();
  }

  // ------------------------------ State --------------------------------

  final List<_WxRibbonButtonBarLayout> _layouts = [];
  final List<WxRibbonButtonBarButtonBase> _buttons = [];
  _WxRibbonButtonBarButtonInstance? _hoveredButton;
  _WxRibbonButtonBarButtonInstance? _activeButton;
  WxRibbonButtonBarButtonBase? _focusedButton;

  WxPoint _layoutOffset = WxPoint( 0, 0 );
  WxSize _bitmapSizeLarge = WxSize( 32, 32 );
  WxSize _bitmapSizeSmall = WxSize( 16, 16 );
  int _currentLayout = 0;
  bool _layoutsValid = false;
  bool _lockActiveState = false;
  bool _showToolTipsForDisabled = false;
  bool _hasToolTip = false;

  // Keytips: always upper case, for case-insensitive comparison
  final Map<int, String> _keyTips = {};
  final Map<int, String> _dropdownKeyTips = {};

  // ------------------------------ Helpers ---------------------------------

  static bool _contains( WxRect r, WxPoint p ) =>
      p.x >= r.x && p.y >= r.y && p.x < r.x + r.width && p.y < r.y + r.height;
  static bool _isEmptyRect( WxRect r ) => r.width <= 0 || r.height <= 0;

  WxRect _buttonRect( _WxRibbonButtonBarButtonInstance instance ) {
    final size = instance.base.sizes[instance.size].size;
    return WxRect( _layoutOffset.x + instance.position.x,
        _layoutOffset.y + instance.position.y, size.width, size.height );
  }

  _WxRibbonButtonBarLayout get _current => _layouts[_currentLayout];

  // ------------------------------ Initialisation ------------------------

  void _commonInit( int style ) {
    _bitmapSizeLarge = WxSize( 32, 32 );
    _bitmapSizeSmall = WxSize( 16, 16 );

    final placeholder = _WxRibbonButtonBarLayout();
    placeholder.overallSize = WxSize( 20, 20 );
    _layouts.add( placeholder );
    _currentLayout = 0;
    _layoutOffset = WxPoint( 0, 0 );
    _hoveredButton = null;
    _activeButton = null;
    _lockActiveState = false;
    _showToolTipsForDisabled = false;

    final parent = getParent();
    if (_art == null && parent is WxRibbonControl) {
      _art = parent.artProvider;
    }
  }

  void _bindEvents() {
    bindEnterWindowEvent( _onMouseEnter );
    bindLeaveWindowEvent( _onMouseLeave );
    bindMotionEvent( _onMouseMove );
    bindPaintEvent( _onPaint );
    bindSizeEvent( _onSize );
    bindLeftDownEvent( _onMouseDown );
    bindLeftDClickEvent( _onMouseDown );
    bindLeftUpEvent( _onMouseUp );
    bindDPIChangedEvent( _onDPIChanged );
    bindSysColourChangedEvent( _onSysColourChanged );
  }

  // ------------------------------ Adding buttons ---------------------

  /// Appends a button with the id [buttonId], the [label] and the large
  /// [bitmap].
  ///
  /// [bitmapSmall] is used for the medium and small size classes; without it,
  /// the small bitmap is derived from [bitmap]. Without [bitmapDisabled] and
  /// [bitmapSmallDisabled] the disabled bitmaps are derived from the normal
  /// ones. [kind] is one of [WxRibbonButtonKind], [helpString] is shown as tool tip.
  ///
  /// Call [WxRibbonBar.realize] after adding buttons.
  WxRibbonButtonBarButtonBase addButton( int buttonId, String label, WxBitmapBundle? bitmap,
      { WxBitmapBundle? bitmapSmall, WxBitmapBundle? bitmapDisabled,
        WxBitmapBundle? bitmapSmallDisabled, int kind = WxRibbonButtonKind.normal,
        String helpString = '' } )
  {
    return insertButton( _buttons.length, buttonId, label, bitmap,
        bitmapSmall: bitmapSmall, bitmapDisabled: bitmapDisabled,
        bitmapSmallDisabled: bitmapSmallDisabled, kind: kind, helpString: helpString );
  }

  /// Appends a button that only sends dropdown events, see [addButton]
  WxRibbonButtonBarButtonBase addDropdownButton( int buttonId, String label,
      WxBitmapBundle bitmap, { String helpString = '' } ) =>
      addButton( buttonId, label, bitmap, kind: WxRibbonButtonKind.dropdown, helpString: helpString );

  /// Appends a button with a main part and a dropdown part, see [addButton]
  WxRibbonButtonBarButtonBase addHybridButton( int buttonId, String label,
      WxBitmapBundle bitmap, { String helpString = '' } ) =>
      addButton( buttonId, label, bitmap, kind: WxRibbonButtonKind.hybrid, helpString: helpString );

  /// Appends a button that stays pressed until clicked again, see [addButton]
  WxRibbonButtonBarButtonBase addToggleButton( int buttonId, String label,
      WxBitmapBundle bitmap, { String helpString = '' } ) =>
      addButton( buttonId, label, bitmap, kind: WxRibbonButtonKind.toggle, helpString: helpString );

  /// Inserts a button at the position [pos], see [addButton]
  WxRibbonButtonBarButtonBase insertButton( int pos, int buttonId, String label,
      WxBitmapBundle? bitmap,
      { WxBitmapBundle? bitmapSmall, WxBitmapBundle? bitmapDisabled,
        WxBitmapBundle? bitmapSmallDisabled, int kind = WxRibbonButtonKind.normal,
        String helpString = '' } )
  {
    assert( bitmap != null || bitmapSmall != null );

    if (_buttons.isEmpty) {
      if (bitmap != null) {
        _bitmapSizeLarge = _ribbonBundleSize( bitmap, this );
        if (bitmapSmall == null) {
          _bitmapSizeSmall = WxSize(
              (_bitmapSizeLarge.width * 0.5).toInt(), (_bitmapSizeLarge.height * 0.5).toInt() );
        }
      }
      if (bitmapSmall != null) {
        _bitmapSizeSmall = _ribbonBundleSize( bitmapSmall, this );
        if (bitmap == null) {
          _bitmapSizeLarge = WxSize(
              (_bitmapSizeSmall.width * 2.0).toInt(), (_bitmapSizeSmall.height * 2.0).toInt() );
        }
      }
    }

    final base = WxRibbonButtonBarButtonBase._( buttonId, label, kind, helpString );
    base.bundleLarge = bitmap;
    base.bundleLargeDisabled = bitmapDisabled ?? bitmap?.makeDisabled();
    base.bundleSmall = bitmapSmall;                // null: derived from bundleLarge when drawing
    base.bundleSmallDisabled = bitmapSmallDisabled ?? bitmapSmall?.makeDisabled();
    base.state = 0;
    base.minSizeClass = WxRibbonButtonBarButtonState.small;
    base.maxSizeClass = WxRibbonButtonBarButtonState.large;

    final tempDc = WxInfoDC( this );
    _fetchButtonSizeInfo( base, WxRibbonButtonBarButtonState.small, tempDc );
    _fetchButtonSizeInfo( base, WxRibbonButtonBarButtonState.medium, tempDc );
    _fetchButtonSizeInfo( base, WxRibbonButtonBarButtonState.large, tempDc );
    tempDc.dispose();

    _buttons.insert( pos, base );
    _layoutsValid = false;
    return base;
  }

  /// Inserts a dropdown button at the position [pos], see [addButton]
  WxRibbonButtonBarButtonBase insertDropdownButton( int pos, int buttonId, String label,
      WxBitmapBundle bitmap, { String helpString = '' } ) =>
      insertButton( pos, buttonId, label, bitmap, kind: WxRibbonButtonKind.dropdown, helpString: helpString );

  /// Inserts a hybrid button at the position [pos], see [addButton]
  WxRibbonButtonBarButtonBase insertHybridButton( int pos, int buttonId, String label,
      WxBitmapBundle bitmap, { String helpString = '' } ) =>
      insertButton( pos, buttonId, label, bitmap, kind: WxRibbonButtonKind.hybrid, helpString: helpString );

  /// Inserts a toggle button at the position [pos], see [addButton]
  WxRibbonButtonBarButtonBase insertToggleButton( int pos, int buttonId, String label,
      WxBitmapBundle bitmap, { String helpString = '' } ) =>
      insertButton( pos, buttonId, label, bitmap, kind: WxRibbonButtonKind.toggle, helpString: helpString );

  void _fetchButtonSizeInfo( WxRibbonButtonBarButtonBase button, int size, WxReadOnlyDC dc ) {
    final info = button.sizes[size];
    final art = _art;
    if (art != null) {
      final bmpSizeLarge = WxSize( fromDIP( _bitmapSizeLarge.width ), fromDIP( _bitmapSizeLarge.height ) );
      final bmpSizeSmall = WxSize( fromDIP( _bitmapSizeSmall.width ), fromDIP( _bitmapSizeSmall.height ) );

      final r = art.getButtonBarButtonSize( dc, this, button.kind, size, button.label,
          button.textMinWidth[size], bmpSizeLarge, bmpSizeSmall );
      if (r != null) {
        info.isSupported = true;
        info.size = r.buttonSize;
        info.normalRegion = r.normalRegion;
        info.dropdownRegion = r.dropdownRegion;
      } else {
        info.isSupported = false;
      }
    } else {
      info.isSupported = false;
    }
  }

  void _fetchAllSizeInfo( WxRibbonButtonBarButtonBase base, WxReadOnlyDC dc ) {
    _fetchButtonSizeInfo( base, WxRibbonButtonBarButtonState.small, dc );
    _fetchButtonSizeInfo( base, WxRibbonButtonBarButtonState.medium, dc );
    _fetchButtonSizeInfo( base, WxRibbonButtonBarButtonState.large, dc );
  }

  // ------------------------------ Accessors -------------------------------

  /// Associates any [data] with the button [item]
  void setItemClientData( WxRibbonButtonBarButtonBase item, Object? data ) {
    item.clientData = data;
  }

  /// Returns the data associated with the button [item]
  Object? getItemClientData( WxRibbonButtonBarButtonBase item ) => item.clientData;

  /// Returns the number of buttons
  int getButtonCount() => _buttons.length;

  /// Returns the button at the position [n] or null
  WxRibbonButtonBarButtonBase? getItem( int n ) {
    assert( n >= 0 && n < _buttons.length, 'wxRibbonButtonBar item\'s index is out of bound' );
    if (n < 0 || n >= _buttons.length) return null;
    return _buttons[n];
  }

  /// Returns the button with the id [buttonId] or null
  WxRibbonButtonBarButtonBase? getItemById( int buttonId ) {
    for (final button in _buttons) {
      if (button.id == buttonId) return button;
    }
    return null;
  }

  /// Returns the id of the button [item]
  int getItemId( WxRibbonButtonBarButtonBase item ) => item.id;

  /// Returns the rectangle of the button with the id [buttonId] in the
  /// current layout, an empty rectangle if there is no such button
  WxRect getItemRect( int buttonId ) {
    for (final instance in _current.buttons) {
      if (instance.base.id == buttonId) return _buttonRect( instance );
    }
    return WxRect( 0, 0, 0, 0 );
  }

  /// Returns the rectangle of the dropdown part of the button with the id
  /// [buttonId], an empty rectangle if it has none
  WxRect getItemDropdownRect( int buttonId ) {
    for (final instance in _current.buttons) {
      final button = instance.base;
      if (button.id == buttonId) {
        final size = button.sizes[instance.size];
        if (_isEmptyRect( size.dropdownRegion )) return WxRect( 0, 0, 0, 0 );

        final d = size.dropdownRegion;
        return WxRect( d.x + _layoutOffset.x + instance.position.x,
            d.y + _layoutOffset.y + instance.position.y, d.width, d.height );
      }
    }
    return WxRect( 0, 0, 0, 0 );
  }

  /// Returns the button that is currently pressed, or null
  WxRibbonButtonBarButtonBase? getActiveItem() => _activeButton?.base;
  /// Returns the button under the mouse, or null
  WxRibbonButtonBarButtonBase? getHoveredItem() => _hoveredButton?.base;

  /// Shows the tool tips of disabled buttons as well, if [show] is true
  void setShowToolTipsForDisabled( bool show ) { _showToolTipsForDisabled = show; }
  /// Returns true if the tool tips of disabled buttons are shown
  bool getShowToolTipsForDisabled() => _showToolTipsForDisabled;

  /// Returns the large or small bitmap of [button] for the resolution of the
  /// window, null if there is none
  WxBitmap? getButtonBitmap( WxRibbonButtonBarButtonBase button, bool large ) =>
      _bitmapFor( button, large, false );

  // Keytips (access mode via keyboard)
  /// Sets the key tip of the button for the keyboard access mode
  void setKeyTip( int buttonId, String keytip ) {
    if (keytip.isEmpty) {
      _keyTips.remove( buttonId );
    } else {
      _keyTips[buttonId] = keytip.toUpperCase();
    }
  }

  /// Returns the key tip of the button
  String getKeyTip( int buttonId ) => _keyTips[buttonId] ?? '';

  /// Sets the key tip of the dropdown part of a hybrid button
  void setDropdownKeyTip( int buttonId, String keytip ) {
    if (keytip.isEmpty) {
      _dropdownKeyTips.remove( buttonId );
    } else {
      _dropdownKeyTips[buttonId] = keytip.toUpperCase();
    }
  }

  /// Returns the key tip of the dropdown part of a hybrid button
  String getDropdownKeyTip( int buttonId ) => _dropdownKeyTips[buttonId] ?? '';

  // ------------------------------ Changing buttons -------------------------

  /// Calculates the layouts of the buttons. Done by [WxRibbonBar.realize].
  @override
  bool realize() {
    if (!_layoutsValid) {
      _makeLayouts();
      _layoutsValid = true;
    }
    return true;
  }

  /// Deletes all buttons
  void clearButtons() {
    _layoutsValid = false;
    _buttons.clear();
    _keyTips.clear();
    _dropdownKeyTips.clear();
    _hoveredButton = null;
    _activeButton = null;
    _focusedButton = null;
    realize();
  }

  /// Deletes the button with the id [buttonId].
  ///
  /// Returns false if there is no such button.
  bool deleteButton( int buttonId ) {
    for (int i = 0; i < _buttons.length; ++i) {
      final button = _buttons[i];
      if (button.id == buttonId) {
        _layoutsValid = false;
        _buttons.removeAt( i );
        if (_hoveredButton != null && identical( _hoveredButton!.base, button )) {
          _hoveredButton = null;
        }
        if (_activeButton != null && identical( _activeButton!.base, button )) {
          _activeButton = null;
        }
        if (identical( _focusedButton, button )) _focusedButton = null;
        _keyTips.remove( buttonId );
        _dropdownKeyTips.remove( buttonId );
        realize();
        refresh();
        return true;
      }
    }
    return false;
  }

  /// Enables or disables the button with the id [buttonId]
  void enableButton( int buttonId, [ bool enable = true ] ) {
    for (final button in _buttons) {
      if (button.id == buttonId) {
        if (enable) {
          if ((button.state & WxRibbonButtonBarButtonState.disabled) != 0) {
            button.state &= ~WxRibbonButtonBarButtonState.disabled;
            refresh();
          }
        } else {
          if ((button.state & WxRibbonButtonBarButtonState.disabled) == 0) {
            button.state |= WxRibbonButtonBarButtonState.disabled;
            refresh();
          }
        }
        return;
      }
    }
  }

  /// Returns true if the button with the id [buttonId] is enabled
  bool getButtonEnabled( int buttonId ) {
    for (final button in _buttons) {
      if (button.id == buttonId) {
        return (button.state & WxRibbonButtonBarButtonState.disabled) == 0;
      }
    }
    return false;
  }

  /// Sets the state of the toggle button with the id [buttonId]
  void toggleButton( int buttonId, bool checked ) {
    for (final button in _buttons) {
      if (button.id == buttonId) {
        if (checked) {
          if ((button.state & WxRibbonButtonBarButtonState.toggled) == 0) {
            button.state |= WxRibbonButtonBarButtonState.toggled;
            refresh();
          }
        } else {
          if ((button.state & WxRibbonButtonBarButtonState.toggled) != 0) {
            button.state &= ~WxRibbonButtonBarButtonState.toggled;
            refresh();
          }
        }
        return;
      }
    }
  }

  /// Replaces the bitmaps of the button with the id [buttonId]. Only bitmaps
  /// that the button already has are replaced.
  void setButtonIcon( int buttonId, WxBitmapBundle? bitmap,
      { WxBitmapBundle? bitmapSmall, WxBitmapBundle? bitmapDisabled,
        WxBitmapBundle? bitmapSmallDisabled } )
  {
    final base = getItemById( buttonId );
    if (base == null) return;

    // As in C++ only existing bitmaps are replaced, and only where the
    // button already has a bitmap of this kind.
    if (bitmap != null && base.bundleLarge != null) {
      base.bundleLarge = bitmap;
      base.bundleLargeDisabled = bitmapDisabled ?? bitmap.makeDisabled();
    }

    if (bitmapSmall != null && base.bundleSmall != null) {
      base.bundleSmall = bitmapSmall;
      base.bundleSmallDisabled = bitmapSmallDisabled ?? bitmapSmall.makeDisabled();
    } else if (bitmap != null && bitmapSmall == null) {
      // No own small bitmap: it is derived from the new large one again
      base.bundleSmall = null;
      base.bundleSmallDisabled = null;
    }

    refresh();
  }

  /// Changes the label of the button with the id [buttonId]. Call
  /// [WxRibbonBar.realize] afterwards, since the size can change.
  void setButtonText( int buttonId, String label ) {
    final base = getItemById( buttonId );
    if (base == null) return;
    base.label = label;

    final dc = WxInfoDC( this );
    _fetchAllSizeInfo( base, dc );
    dc.dispose();
    _layoutsValid = false;
    refresh();
  }

  /// Sets the minimum width of the label of the button with the id
  /// [buttonId] in the medium and large size classes, in pixels
  void setButtonTextMinWidthValues( int buttonId, int minWidthMedium, int minWidthLarge ) {
    final base = getItemById( buttonId );
    if (base == null) return;
    base.textMinWidth[0] = 0;
    base.textMinWidth[1] = minWidthMedium;
    base.textMinWidth[2] = minWidthLarge;
    final dc = WxInfoDC( this );
    _fetchAllSizeInfo( base, dc );
    dc.dispose();
    _layoutsValid = false;
  }

  /// Sets the minimum width of the label of the button with the id
  /// [buttonId] to the width of [label]. This keeps the size of the button
  /// when its label is changed later to texts not longer than [label].
  void setButtonTextMinWidth( int buttonId, String label ) {
    final base = getItemById( buttonId );
    final art = _art;
    if (base == null || art == null) return;
    final tempDc = WxInfoDC( this );
    base.textMinWidth[WxRibbonButtonBarButtonState.medium] =
        art.getButtonBarButtonTextWidth( tempDc, label, base.kind, WxRibbonButtonBarButtonState.medium );
    base.textMinWidth[WxRibbonButtonBarButtonState.large] =
        art.getButtonBarButtonTextWidth( tempDc, label, base.kind, WxRibbonButtonBarButtonState.large );

    _fetchAllSizeInfo( base, tempDc );
    tempDc.dispose();
    _layoutsValid = false;
  }

  /// Sets the smallest size class of the button with the id [buttonId],
  /// [WxRibbonButtonBarButtonState.small], .medium or .large
  void setButtonMinSizeClass( int buttonId, int minSizeClass ) {
    final base = getItemById( buttonId );
    if (base == null) return;
    if (base.maxSizeClass < minSizeClass) {
      assert( false, 'Button minimum size is larger than maximum size' );
      return;
    }
    base.minSizeClass = minSizeClass;
    _layoutsValid = false;
  }

  /// Sets the largest size class of the button with the id [buttonId],
  /// [WxRibbonButtonBarButtonState.small], .medium or .large
  void setButtonMaxSizeClass( int buttonId, int maxSizeClass ) {
    final base = getItemById( buttonId );
    if (base == null) return;
    if (base.minSizeClass > maxSizeClass) {
      assert( false, 'Button maximum size is smaller than minimum size' );
      return;
    }
    base.maxSizeClass = maxSizeClass;
    _layoutsValid = false;
  }

  /// Sets the art provider, done by the panel
  @override
  void setArtProvider( WxRibbonArtProvider art ) {
    if (identical( art, _art )) return;

    super.setArtProvider( art );

    final tempDc = WxInfoDC( this );
    for (final base in _buttons) {
      _fetchAllSizeInfo( base, tempDc );
    }
    tempDc.dispose();

    _layoutsValid = false;
    realize();
  }

  /// Does what a click on [button] does: sends a clicked event, or a
  /// dropdown event if [dropdown] is true or the button is a dropdown button.
  /// Toggle buttons change their state.
  void activateButton( WxRibbonButtonBarButtonBase button, { bool dropdown = false } ) {
    if ((button.state & WxRibbonButtonBarButtonState.disabled) != 0) return;

    final eventType = (dropdown || button.kind == WxRibbonButtonKind.dropdown)
        ? wxGetRibbonButtonBarDropdownClickedEventType()
        : wxGetRibbonButtonBarClickedEventType();

    final notification = WxRibbonButtonBarEvent( eventType, button.id );
    if (!dropdown && button.kind == WxRibbonButtonKind.toggle) {
      button.state ^= WxRibbonButtonBarButtonState.toggled;
      notification.setInt( button.state & WxRibbonButtonBarButtonState.toggled );
    }
    notification.setEventObject( this );
    notification.setBar( this );
    notification.setButton( button );

    // popupMenu() positions the menu relative to _activeButton, so it is also set
    // here, otherwise a menu opened via keytip appears at the cursor.
    if (_activeButton == null || !identical( _activeButton!.base, button )) {
      _activeButton = _current.findInstanceForBase( button );
    }

    // Remember the id, not the instance: realize() can rebuild the layout in the middle of the
    // handler and invalidate the instance.
    final oldActiveId = _activeButton?.base.id ?? wxID_ANY;

    // onMouseMove() should not change the active state while a handler
    // runs a nested event loop, e.g. for a popup menu.
    _lockActiveState = true;
    processEvent( notification );
    _lockActiveState = false;

    // Determine again from the id instead of trusting _activeButton
    _activeButton = null;
    if (oldActiveId != wxID_ANY) {
      final oldActiveBase = getItemById( oldActiveId );
      if (oldActiveBase != null) {
        _activeButton = _current.findInstanceForBase( oldActiveBase );
      }
    }

    final panel = getParent();
    if (panel is WxRibbonPanel) {
      panel.hideIfExpanded();
    }

    refresh();
  }

  // ------------------------------ Size ----------------------------------

  /// Returns false: the button bar only has the sizes of its layouts
  @override
  bool isSizingContinuous() => false;

  /// Returns the size of the smallest layout
  @override
  WxSize getMinSize() => _layouts.last.overallSize;

  /// Returns the size of the largest layout
  @override
  WxSize doGetBestSize() => _layouts.first.overallSize;

  @override
  WxSize doGetNextSmallerSize( int direction, WxSize relativeTo ) {
    WxSize result = relativeTo;
    for (final layout in _layouts) {
      final size = layout.overallSize;
      if (direction == wxHORIZONTAL) {
        if (size.width < result.width && size.height <= result.height) {
          result = WxSize( size.width, result.height );
        } else {
          continue;
        }
      } else if (direction == wxVERTICAL) {
        if (size.width <= result.width && size.height < result.height) {
          result = WxSize( result.width, size.height );
        } else {
          continue;
        }
      } else if (direction == wxBOTH) {
        if (size.width < result.width && size.height < result.height) {
          result = size;
        } else {
          continue;
        }
      }
      break;
    }
    return result;
  }

  @override
  WxSize doGetNextLargerSize( int direction, WxSize relativeTo ) {
    WxSize result = relativeTo;
    for (int i = _layouts.length - 1; i >= 0; --i) {
      final size = _layouts[i].overallSize;
      if (direction == wxHORIZONTAL) {
        if (size.width > result.width && size.height <= result.height) {
          result = WxSize( size.width, result.height );
        } else {
          continue;
        }
      } else if (direction == wxVERTICAL) {
        if (size.width <= result.width && size.height > result.height) {
          result = WxSize( result.width, size.height );
        } else {
          continue;
        }
      } else if (direction == wxBOTH) {
        if (size.width > result.width && size.height > result.height) {
          result = size;
        } else {
          continue;
        }
      }
      break;
    }
    return result;
  }

  void _onSize( WxSizeEvent evt ) {
    final newSize = evt.getSize();
    final layoutCount = _layouts.length;
    _currentLayout = layoutCount - 1;
    for (int i = 0; i < layoutCount; ++i) {
      final layoutSize = _layouts[i].overallSize;
      if (layoutSize.width <= newSize.width && layoutSize.height <= newSize.height) {
        _layoutOffset = WxPoint( (newSize.width - layoutSize.width) ~/ 2,
            (newSize.height - layoutSize.height) ~/ 2 );
        _currentLayout = i;
        break;
      }
    }
    // Both pointed into the previous layout, so reassign them, otherwise they keep
    // an outdated position and size.
    _hoveredButton = _current.findSimilarInstance( _hoveredButton );
    _activeButton = _current.findSimilarInstance( _activeButton );
    refresh();
  }

  void _onDPIChanged( WxDPIChangedEvent evt ) {
    _recalculateSizes();
    evt.skip();
  }

  /// Recalculates all button sizes (new DPI, touch mode switched), then
  /// rebuilds the layouts
  void _recalculateSizes() {
    final tempDc = WxInfoDC( this );
    for (final base in _buttons) {
      _fetchAllSizeInfo( base, tempDc );
    }
    tempDc.dispose();

    _layoutsValid = false;
    realize();
    refresh();
  }

  void _onSysColourChanged( WxSysColourChangedEvent evt ) {
    evt.skip();
    _art?.updateColoursFromSystem();
    refresh();
  }

  // ------------------------------ Layouts --------------------------------

  void _makeLayouts() {
    final art = _art;
    if (_layoutsValid || art == null) return;

    // Discard existing layouts
    final hovered = _hoveredButton;
    if (hovered != null) {
      hovered.base.state &= ~WxRibbonButtonBarButtonState.hoverMask;
      _hoveredButton = null;
    }
    final active = _activeButton;
    if (active != null) {
      active.base.state &= ~WxRibbonButtonBarButtonState.activeMask;
      _activeButton = null;
    }
    _layouts.clear();

    final btnCount = _buttons.length;

    // Determine available height:
    // 1 large button or, if there is none, 3 medium or small ones.
    // Deviation from C++: in touch mode only 2, since a small button is then
    // as high as a finger needs (48 DIPs), and 3 of them would make the
    // ribbon twice as high; 2 rows are as high as a tool bar with 2 rows.
    final stackedRows = _ribbonTouch() ? 2 : 3;
    int availableHeight = 0;
    bool largeButtonFound = false;
    for (final button in _buttons) {
      final sizeClass = button._getLargestSize();
      availableHeight = max( availableHeight, button.sizes[sizeClass].size.height );
      if (sizeClass == WxRibbonButtonBarButtonState.large) {
        largeButtonFound = true;
      }
    }
    if (!largeButtonFound) availableHeight *= stackedRows;

    int stackedWidth = 0;
    {
      // Best layout: all buttons large and horizontally next to each other,
      // small buttons small and stacked vertically
      final layout = _WxRibbonButtonBarLayout();
      int cursorX = 0;
      int cursorY = 0;
      for (final button in _buttons) {
        final instance = button._newInstance();
        instance.position = WxPoint( cursorX, cursorY );
        instance.size = button._getLargestSize();
        final size = button.sizes[instance.size].size;

        if (instance.size < WxRibbonButtonBarButtonState.large) {
          stackedWidth = max( stackedWidth, size.width );
          if (cursorY + size.height >= availableHeight) {
            cursorY = 0;
            cursorX += stackedWidth;
            stackedWidth = 0;
          } else {
            cursorY += size.height;
          }
        } else {
          if (cursorY != 0) {
            cursorY = 0;
            cursorX += stackedWidth;
            stackedWidth = 0;
            instance.position = WxPoint( cursorX, cursorY );
          }
          cursorX += size.width;
        }
        layout.buttons.add( instance );
      }
      layout.calculateOverallSize();
      _layouts.add( layout );
    }
    if (btnCount >= 2) {
      // Collapse the right buttons and stack them vertically, if they are not
      // already small. If that is not possible because of "minSizeClass", it is tried
      // again from the second button from the right, etc.
      int iLast = btnCount;
      while (iLast > 0) {
        --iLast;
        final collapsedTo = _tryCollapseLayout(
            _layouts.last, iLast, WxRibbonButtonBarButtonState.medium );
        if (collapsedTo != null) iLast = collapsedTo;
      }

      iLast = btnCount;
      while (iLast > 0) {
        --iLast;
        final collapsedTo = _tryCollapseLayout(
            _layouts.last, iLast, WxRibbonButtonBarButtonState.small );
        if (collapsedTo != null) iLast = collapsedTo;
      }
    }

    // Fewer buttons can produce fewer layouts than before, so limit
    if (_currentLayout >= _layouts.length) {
      _currentLayout = _layouts.length - 1;
    }
  }

  /// Returns the new value for "last_button" (C++ out parameter) if
  /// a new layout was added, otherwise null.
  int? _tryCollapseLayout( _WxRibbonButtonBarLayout original, int firstBtn, int targetSize ) {
    final btnCount = _buttons.length;
    int btnI;
    int usedHeight = 0;
    int usedWidth = 0;
    int originalColumnWidth = 0;
    int availableWidth = 0;
    final availableHeight = original.overallSize.height;

    // Search the range of buttons from the right that is to be collapsed
    // into a column of small buttons
    for (btnI = firstBtn + 1; btnI > 0; /* Dekrement im Schleifenkörper */) {
      --btnI;
      final button = _buttons[btnI];
      final largeSizeClass = button._getLargestSize();
      final largeSize = button.sizes[largeSizeClass].size;
      int tAvailableWidth = availableWidth;

      originalColumnWidth = max( originalColumnWidth, largeSize.width );

      // Top button of the column: add column width to the available width
      if (original.buttons[btnI].position.y == 0) {
        tAvailableWidth += originalColumnWidth;
        originalColumnWidth = 0;
      }

      int smallSizeClass = largeSizeClass;
      if (largeSizeClass > targetSize) {
        final r = button._getSmallerSize( smallSizeClass, smallSizeClass - targetSize );
        smallSizeClass = r.size;
        if (!r.ok) {
          // Large button that cannot shrink: end the search
          ++btnI;
          break;
        }
      }
      final smallSize = button.sizes[smallSizeClass].size;
      final tUsedHeight = usedHeight + smallSize.height;
      final tUsedWidth = max( usedWidth, smallSize.width );

      // Height is full: end the search
      if (tUsedHeight > availableHeight) {
        ++btnI;
        break;
      } else {
        usedHeight = tUsedHeight;
        usedWidth = tUsedWidth;
        availableWidth = tAvailableWidth;
      }
    }

    // Deviation from C++: the range has to consist of whole columns of the
    // original layout. If it starts below the top of a column, the new
    // column would get the x position of that column and cover the buttons
    // above it (seen with 3 small buttons in 2 rows in touch mode: the
    // second one was drawn over the first); if it ends above the bottom of
    // a column, the buttons below would be moved. So start at the next
    // column and calculate the sizes of the range again.
    if (firstBtn + 1 < btnCount && original.buttons[firstBtn + 1].position.y != 0) {
      return null;
    }
    if (btnI <= firstBtn && original.buttons[btnI].position.y != 0) {
      while (btnI <= firstBtn && original.buttons[btnI].position.y != 0) {
        ++btnI;
      }
      if (btnI > firstBtn) return null;
      usedHeight = 0;
      usedWidth = 0;
      availableWidth = 0;
      originalColumnWidth = 0;
      for (int i = firstBtn; i >= btnI; --i) {
        final button = _buttons[i];
        final largeSizeClass = button._getLargestSize();
        originalColumnWidth = max( originalColumnWidth, button.sizes[largeSizeClass].size.width );
        if (original.buttons[i].position.y == 0) {
          availableWidth += originalColumnWidth;
          originalColumnWidth = 0;
        }
        int smallSizeClass = largeSizeClass;
        if (largeSizeClass > targetSize) {
          smallSizeClass = button._getSmallerSize( smallSizeClass, smallSizeClass - targetSize ).size;
        }
        final smallSize = button.sizes[smallSizeClass].size;
        usedHeight += smallSize.height;
        usedWidth = max( usedWidth, smallSize.width );
      }
    }

    // Layout became wider than before or no suitable button found: abort
    if (btnI >= firstBtn || usedWidth >= availableWidth) {
      return null;
    }
    final lastButton = btnI;

    final layout = _WxRibbonButtonBarLayout();
    layout.buttons = original.buttons.map( (b) => b.clone() ).toList();
    int cursorX = layout.buttons[btnI].position.x;
    int cursorY = 0;
    for (; btnI <= firstBtn; ++btnI) {
      final instance = layout.buttons[btnI];
      if (instance.size > targetSize) {
        instance.size = instance.base._getSmallerSize( instance.size, instance.size - targetSize ).size;
      }
      instance.position = WxPoint( cursorX, cursorY );
      cursorY += instance.base.sizes[instance.size].size.height;
    }

    final xAdjust = availableWidth - usedWidth;

    // Adjust the x coordinates of the buttons to the right of the shrunk column
    for (; btnI < btnCount; ++btnI) {
      final instance = layout.buttons[btnI];
      instance.position = WxPoint( instance.position.x - xAdjust, instance.position.y );
    }

    layout.calculateOverallSize();

    // Plausibility check
    if (layout.overallSize.width >= original.overallSize.width ||
        layout.overallSize.height > original.overallSize.height) {
      assert( false, 'Layout collapse resulted in increased size' );
      return null;
    }

    // If the height is not kept (i.e. smaller), the minimum size
    // of the button bar drops and the original layout could (in some cases)
    // no longer be used. If neither "minSizeClass" nor "maxSizeClass"
    // are set, this is only necessary if the first button takes part in the
    // collapsing. With small, medium and large buttons and min/max classes it
    // always makes sense, however.
    layout.overallSize = WxSize( layout.overallSize.width, original.overallSize.height );

    _layouts.add( layout );
    return lastButton;
  }

  // ------------------------------ Paint ----------------------------------

  /// Bitmap of the button in the size of the size class, for the current DPI.
  /// null if the button has no bitmap of this kind.
  ///
  /// If the button has no small bitmap of its own, it is derived from the
  /// large one as in C++: the large bundle supplies the bitmap in the small
  /// size. This happens on every call and not on insertion, because the
  /// bitmap does not have to be loaded yet on insertion.
  ///
  /// See [_ribbonBitmapForSize] (ASSUMPTION: WxBitmap.setScaleFactor).
  WxBitmap? _bitmapFor( WxRibbonButtonBarButtonBase base, bool large, bool disabled ) {
    final WxBitmapBundle? normal;
    final WxBitmapBundle? dis;
    if (large) {
      normal = base.bundleLarge;
      dis = base.bundleLargeDisabled;
    } else if (base.bundleSmall != null) {
      normal = base.bundleSmall;
      dis = base.bundleSmallDisabled;
    } else {
      normal = base.bundleLarge;
      dis = base.bundleLargeDisabled;
    }
    final bundle = disabled ? (dis ?? normal) : normal;
    if (bundle == null) return null;

    return _ribbonBitmapForSize( bundle, this, large ? _bitmapSizeLarge : _bitmapSizeSmall );
  }

  void _onPaint( WxPaintEvent evt ) {
    final dc = WxPaintDC( this );
    final art = _art;
    if (art == null) return;

    final size = getSize();
    art.drawButtonBarBackground( dc, this, WxRect( 0, 0, size.width, size.height ) );

    final layout = _current;

    for (final button in layout.buttons) {
      final base = button.base;
      WxRect rect = _buttonRect( button );

      final disabled = (base.state & WxRibbonButtonBarButtonState.disabled) != 0;

      // Resolve bundles to bitmaps for the current DPI in the target size.
      // Depending on the size class the art provider only needs one of the two:
      // large -> the large one, small/medium -> the small one. Only what is needed is
      // requested (otherwise both sizes would be derived from the same bundle).
      final isLarge = button.size == WxRibbonButtonBarButtonState.large;
      final bitmap = isLarge ? _bitmapFor( base, true, disabled ) : null;
      final bitmapSmall = isLarge ? null : _bitmapFor( base, false, disabled );

      // Show the element with keyboard focus as hovered and mark it additionally
      int state = base.state | button.size;
      final focused = identical( base, _focusedButton );
      if (focused) {
        state |= (base.kind == WxRibbonButtonKind.dropdown)
            ? WxRibbonButtonBarButtonState.dropdownHovered
            : WxRibbonButtonBarButtonState.normalHovered;
      }

      art.drawButtonBarButton( dc, this, rect, base.kind, state, base.label,
          bitmap, bitmapSmall );

      if (focused) {
        final d = fromDIP( 2 );
        rect = WxRect( rect.x + d, rect.y + d, rect.width - 2 * d, rect.height - 2 * d );
        wxGetRendererNative().drawFocusRect( this, dc, rect );
      }
    }

    // Keytips (bar.drawKeyTipsFor): deferred
  }

  // ------------------------------ Mouse -----------------------------------

  void _onMouseMove( WxMouseEvent evt ) {
    final cursor = evt.getPosition();
    _WxRibbonButtonBarButtonInstance? newHovered;
    _WxRibbonButtonBarButtonInstance? tooltipButton;
    int newHoveredState = 0;

    for (final instance in _current.buttons) {
      final size = instance.base.sizes[instance.size];
      final btnRect = _buttonRect( instance );
      if (_contains( btnRect, cursor )) {
        if ((instance.base.state & WxRibbonButtonBarButtonState.disabled) == 0) {
          tooltipButton = instance;
          newHovered = instance;
          newHoveredState = instance.base.state;
          newHoveredState &= ~WxRibbonButtonBarButtonState.hoverMask;
          final offset = WxPoint( cursor.x - btnRect.x, cursor.y - btnRect.y );
          if (_contains( size.normalRegion, offset )) {
            newHoveredState |= WxRibbonButtonBarButtonState.normalHovered;
          }
          if (_contains( size.dropdownRegion, offset )) {
            newHoveredState |= WxRibbonButtonBarButtonState.dropdownHovered;
          }
          break;
        } else if (_showToolTipsForDisabled) {
          tooltipButton = instance;
        }
      }
    }

    if (tooltipButton == null && _hasToolTip) {
      unsetToolTip();
      _hasToolTip = false;
    }
    if (tooltipButton != null) {
      // ATTENTION: as in C++ the size class (instance.size) is checked against
      // dropdownActive here, not the state. The condition is therefore always
      // true. Presumably base.state was meant.
      if (!identical( tooltipButton, _hoveredButton ) &&
          (tooltipButton.size & WxRibbonButtonBarButtonState.dropdownActive) == 0) {
        setToolTip( tooltipButton.base.helpString );
        _hasToolTip = true;
      }
    }

    final hovered = _hoveredButton;
    if (!identical( newHovered, hovered ) ||
        (hovered != null && newHoveredState != hovered.base.state)) {
      if (hovered != null) {
        hovered.base.state &= ~WxRibbonButtonBarButtonState.hoverMask;
      }
      _hoveredButton = newHovered;
      if (newHovered != null) {
        newHovered.base.state = newHoveredState;
      }
      refresh();
    }

    final active = _activeButton;
    if (active != null && !_lockActiveState) {
      int newActiveState = active.base.state;
      newActiveState &= ~WxRibbonButtonBarButtonState.activeMask;
      final size = active.base.sizes[active.size];
      final btnRect = _buttonRect( active );
      if (_contains( btnRect, cursor )) {
        final offset = WxPoint( cursor.x - btnRect.x, cursor.y - btnRect.y );
        if (_contains( size.normalRegion, offset )) {
          newActiveState |= WxRibbonButtonBarButtonState.normalActive;
        }
        if (_contains( size.dropdownRegion, offset )) {
          newActiveState |= WxRibbonButtonBarButtonState.dropdownActive;
        }
      }
      if (newActiveState != active.base.state) {
        active.base.state = newActiveState;
        refresh();
      }
    }
  }

  void _onMouseDown( WxMouseEvent evt ) {
    dismissKeyTips();

    final cursor = evt.getPosition();
    _activeButton = null;

    for (final instance in _current.buttons) {
      final size = instance.base.sizes[instance.size];
      final btnRect = _buttonRect( instance );
      if (_contains( btnRect, cursor )) {
        if ((instance.base.state & WxRibbonButtonBarButtonState.disabled) == 0) {
          _activeButton = instance;
          final offset = WxPoint( cursor.x - btnRect.x, cursor.y - btnRect.y );
          int state = 0;
          if (_contains( size.normalRegion, offset )) {
            state = WxRibbonButtonBarButtonState.normalActive;
          } else if (_contains( size.dropdownRegion, offset )) {
            state = WxRibbonButtonBarButtonState.dropdownActive;
            if (_hasToolTip) {
              unsetToolTip();
              _hasToolTip = false;
            }
          }
          instance.base.state |= state;
          refresh();
          break;
        }
      }
    }
  }

  void _onMouseUp( WxMouseEvent evt ) {
    final cursor = evt.getPosition();

    final active = _activeButton;
    if (active != null) {
      final size = active.base.sizes[active.size];
      final btnRect = _buttonRect( active );
      if (_contains( btnRect, cursor )) {
        final offset = WxPoint( cursor.x - btnRect.x, cursor.y - btnRect.y );
        if (_contains( size.normalRegion, offset )) {
          activateButton( active.base );
        } else if (_contains( size.dropdownRegion, offset )) {
          activateButton( active.base, dropdown: true );
        }

        final stillActive = _activeButton;   // may have been set to null by the event handler
        if (stillActive != null) {
          stillActive.base.state &= ~WxRibbonButtonBarButtonState.activeMask;
          _activeButton = null;
        }
        refresh();
      }
    }
  }

  void _onMouseEnter( WxMouseEvent evt ) {
    final active = _activeButton;
    if (active != null && !evt.leftIsDown()) {
      active.base.state &= ~WxRibbonButtonBarButtonState.activeMask;
      _activeButton = null;
    }
  }

  void _onMouseLeave( WxMouseEvent evt ) {
    bool repaint = false;
    final hovered = _hoveredButton;
    if (hovered != null) {
      hovered.base.state &= ~WxRibbonButtonBarButtonState.hoverMask;
      _hoveredButton = null;
      repaint = true;
    }
    final active = _activeButton;
    if (active != null && !_lockActiveState) {
      active.base.state &= ~WxRibbonButtonBarButtonState.activeMask;
      repaint = true;
    }
    if (repaint) refresh();
  }

  // ------------------------------ Keyboard -------------------------------

  bool _doFocusButtonFrom( int pos, int step ) {
    final buttons = _current.buttons;
    final count = buttons.length;
    for (int i = pos; i >= 0 && i < count; i += step) {
      final base = buttons[i].base;
      if ((base.state & WxRibbonButtonBarButtonState.disabled) != 0) continue;

      _focusedButton = base;
      refresh();
      return true;
    }
    return false;
  }

  int _doGetFocusedButtonIndex() {
    if (_focusedButton == null) return -1;

    final buttons = _current.buttons;
    for (int i = 0; i < buttons.length; ++i) {
      if (identical( buttons[i].base, _focusedButton )) return i;
    }
    return -1;
  }

  @override
  bool hasFocusableItems() {
    return _current.buttons.any(
        (b) => (b.base.state & WxRibbonButtonBarButtonState.disabled) == 0 );
  }

  @override
  bool focusFirstItem() => _doFocusButtonFrom( 0, 1 );

  @override
  bool focusLastItem() => _doFocusButtonFrom( _current.buttons.length - 1, -1 );

  @override
  bool focusNextItem( bool forward ) {
    final current = _doGetFocusedButtonIndex();
    if (current == -1) {
      return forward ? focusFirstItem() : focusLastItem();
    }

    final step = forward ? 1 : -1;
    return _doFocusButtonFrom( current + step, step );
  }

  @override
  void clearFocusedItem() {
    if (_focusedButton != null) {
      _focusedButton = null;
      refresh();
    }
  }

  @override
  void activateFocusedItem( {bool dropdown = false} ) {
    final button = _focusedButton;
    if (button == null) return;

    if (dropdown) {
      // Only buttons with a dropdown have something to open
      if (button.kind != WxRibbonButtonKind.dropdown &&
          button.kind != WxRibbonButtonKind.hybrid) {
        return;
      }
    }

    activateButton( button, dropdown: dropdown );
  }
}
