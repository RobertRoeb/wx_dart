// ---------------------------------------------------------------------------
// Name:        ribbon_gallery.dart
// Name:        src/ribbon/gallery.cpp, include/wx/ribbon/gallery.h from wxWidgets
// Purpose:     Ribbon control which displays a gallery of items to choose from
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// Implementation notes:
// An entry of a [WxRibbonGallery]
//
// In C++ the class is only defined in gallery.cpp, from the outside it is used as an
// opaque pointer. Here the reading accessors are public, the
// writing ones only inside the library.

/// An item of a [WxRibbonGallery], returned by [WxRibbonGallery.append]
class WxRibbonGalleryItem {
  WxRibbonGalleryItem._( this._id, this._bitmap );

  final int _id;
  final WxBitmapBundle _bitmap;
  String _label = '';
  Object? _clientData;
  WxRect _position = WxRect( 0, 0, 0, 0 );
  bool _isVisible = false;

  /// Returns the id of the item
  int getId() => _id;
  /// Returns the bitmap of the item as given in [WxRibbonGallery.append]
  WxBitmapBundle getBitmapBundle() => _bitmap;
  /// Returns the bitmap in the size for the resolution of [wnd]
  WxBitmap getBitmap( WxWindow wnd ) => _bitmap.getBitmapFor( wnd );
  /// Returns true if the item is currently visible in the gallery
  bool isVisible() => _isVisible;
  /// Returns the position of the item in the gallery
  WxRect getPosition() => _position;
  /// Returns the label of the item
  String getLabel() => _label;
  /// Returns the data associated with the item
  Object? getClientData() => _clientData;
}

/// Which rectangle is currently "active" with the mouse button pressed
///
/// C++ compares pointers to the rectangles for this (m_mouse_active_rect). Because
/// Layout() replaces the rectangles, the kind is remembered here instead.
enum _GalleryActiveRect { none, up, down, extension, item }

// Implementation notes:
// Ribbon control that shows a gallery of selectable entries
//
// PORT STATUS: gallery.cpp ported. Keyboard navigation is ported, but
// untested, since the rest (bar, keytips) is still missing. Deferred:
// accessibility and DoNotifySelectionChanged (accessibility only),
// drawKeyTipsFor of the bar, wxBG_STYLE_PAINT/erase background (not needed).
//
// ASSUMPTIONS about wxDart (please check):
//  * [WxBitmapBundle] has [getDefaultSize()] (size of the 1x bitmap). Until then
//    [_ribbonBundleSize] is used (ribbon_art_internal.dart).
//  * [WxInfoDC] as a replacement for wxMemoryDC when measuring.

/// A ribbon control that shows a row of items with a bitmap each, from which the
/// user can choose one, e.g. styles or colours. All bitmaps must have the same
/// size.
///
/// If not all items fit, the gallery shows buttons to scroll up and down. A
/// third button, the extension button, sends a
/// [Button](/wxdart/wxGetButtonEventType.html) event with the id of the gallery (as in wxWidgets),
/// e.g. to show all items in a larger popup.
///
/// Example usage:
/// ```dart
/// final gallery = WxRibbonGallery( stylePanel );
/// gallery.append( normalBundle, idNormal, label: "Normal" );
/// gallery.append( headingBundle, idHeading, label: "Heading" );
/// gallery.append( quoteBundle, idQuote, label: "Quote" );
///
/// gallery.bindRibbonGallerySelectedEvent( (event) {
///   applyStyle( event.getGalleryItem()!.getId() );
/// }, gallery.getId() );
/// ```
///
/// Items
/// * [append]
/// * [clear]
/// * [isEmpty]
/// * [getCount]
/// * [getItem]
/// * [setItemLabel]
/// * [getItemLabel]
/// * [setItemClientData]
/// * [getItemClientData]
///
/// Selection
/// * [setSelection]
/// * [getSelection]
/// * [getHoveredItem]
/// * [getActiveItem]
///
/// Scrolling
/// * [scrollLines]
/// * [scrollPixels]
/// * [ensureVisible]
///
/// # Events emitted
///
/// [RibbonGallerySelected](/wxdart/wxGetRibbonGallerySelectedEventType.html) event gets sent when the user has selected an item. |
/// | ----------------- |
/// | void bindRibbonGallerySelectedEvent( void function( [WxRibbonGalleryEvent] event ), int id ) |
/// | void unbindRibbonGallerySelectedEvent( int id ) |
///
/// [RibbonGalleryClicked](/wxdart/wxGetRibbonGalleryClickedEventType.html) event gets sent when an item has been clicked, even if it was already selected. |
/// | ----------------- |
/// | void bindRibbonGalleryClickedEvent( void function( [WxRibbonGalleryEvent] event ), int id ) |
/// | void unbindRibbonGalleryClickedEvent( int id ) |
///
/// [RibbonGalleryHoverChanged](/wxdart/wxGetRibbonGalleryHoverChangedEventType.html) event gets sent when the mouse moves to another item. |
/// | ----------------- |
/// | void bindRibbonGalleryHoverChangedEvent( void function( [WxRibbonGalleryEvent] event ), int id ) |
/// | void unbindRibbonGalleryHoverChangedEvent( int id ) |
///
/// [Button](/wxdart/wxGetButtonEventType.html) event gets sent when the extension button has been clicked. |
/// | ----------------- |
/// | void bindButtonEvent( void function( [WxCommandEvent] event ), int id ) |
/// | void unbindButtonEvent( int id ) |
class WxRibbonGallery extends WxRibbonControl {
  /// Creates the gallery in the panel [parent]
  WxRibbonGallery( WxWindow parent,
      { int id = wxID_ANY, WxPoint? pos, WxSize? size, int style = 0 } )
      : super( parent, id, pos: pos, size: size, style: wxBORDER_NONE )
  {
    _commonInit( style );
    _bindEvents();
  }

  // ------------------------------ State --------------------------------

  final List<WxRibbonGalleryItem> _items = [];
  WxRibbonGalleryItem? _selectedItem;
  WxRibbonGalleryItem? _hoveredItem;
  WxRibbonGalleryItem? _activeItem;
  WxRibbonGalleryItem? _focusedItem;
  WxSize _bitmapSize = WxSize( 64, 32 );   // in DIP, as WxBitmapBundle.getDefaultSize()
  WxSize _bitmapPaddedSize = WxSize( 64, 32 );
  WxSize _myBestSize = WxSize( -1, -1 );
  WxRect _clientRect = WxRect( 0, 0, 0, 0 );
  WxRect _scrollUpButtonRect = WxRect( 0, 0, 0, 0 );
  WxRect _scrollDownButtonRect = WxRect( 0, 0, 0, 0 );
  WxRect _extensionButtonRect = WxRect( 0, 0, 0, 0 );
  _GalleryActiveRect _mouseActiveKind = _GalleryActiveRect.none;
  WxRibbonGalleryItem? _mouseActiveItem;     // only for _GalleryActiveRect.item
  int _scrollAmount = 0;
  int _scrollLimit = 0;
  int _itemsPerLine = 0;   // in the last layout()
  WxRibbonGalleryButtonState _upButtonState = WxRibbonGalleryButtonState.disabled;
  WxRibbonGalleryButtonState _downButtonState = WxRibbonGalleryButtonState.normal;
  WxRibbonGalleryButtonState _extensionButtonState = WxRibbonGalleryButtonState.normal;
  bool _hovered = false;

  /// true if the keyboard focus is on the extension button, not on an item
  bool _extensionFocused = false;

  /// Always upper case, for case-insensitive comparison
  String _keyTip = '';

  // ------------------------------ Helpers ---------------------------------

  static bool _isFullySpecified( WxSize s ) => s.width != -1 && s.height != -1;
  static bool _contains( WxRect r, WxPoint p ) =>
      p.x >= r.x && p.y >= r.y && p.x < r.x + r.width && p.y < r.y + r.height;
  static bool _isEmptyRect( WxRect r ) => r.width <= 0 || r.height <= 0;

  bool get _flowVertical =>
      _art != null && (_art!.flags & WxRibbonBarOption.flowVertical) != 0;

  // ------------------------------ Initialisation ------------------------

  void _commonInit( int style ) {
    _selectedItem = null;
    _hoveredItem = null;
    _activeItem = null;
    _scrollUpButtonRect = WxRect( 0, 0, 0, 0 );
    _scrollDownButtonRect = WxRect( 0, 0, 0, 0 );
    _extensionButtonRect = WxRect( 0, 0, 0, 0 );
    _mouseActiveKind = _GalleryActiveRect.none;
    _mouseActiveItem = null;
    _bitmapSize = WxSize( 64, 32 );
    _bitmapPaddedSize = WxSize( 64, 32 );
    _scrollAmount = 0;
    _scrollLimit = 0;
    _upButtonState = WxRibbonGalleryButtonState.disabled;
    _downButtonState = WxRibbonGalleryButtonState.normal;
    _extensionButtonState = WxRibbonGalleryButtonState.normal;
    _hovered = false;

    // Take over the art provider from the parent control (as with WxRibbonPanel)
    final parent = getParent();
    if (_art == null && parent is WxRibbonControl) {
      _art = parent.artProvider;
    }
  }

  void _bindEvents() {
    bindEnterWindowEvent( _onMouseEnter );
    bindLeaveWindowEvent( _onMouseLeave );
    bindLeftDownEvent( _onMouseDown );
    bindLeftUpEvent( _onMouseUp );
    bindLeftDClickEvent( _onMouseDClick );
    bindMotionEvent( _onMouseMove );
    bindMouseWheelEvent( _onMouseWheel );
    bindPaintEvent( _onPaint );
    bindSizeEvent( _onSize );
    bindDPIChangedEvent( _onDPIChanged );
    bindSysColourChangedEvent( _onSysColourChanged );
  }

  // ------------------------------ Items -------------------------------

  /// Deletes all items
  void clear() {
    _items.clear();

    _selectedItem = null;
    _hoveredItem = null;
    _activeItem = null;
    _focusedItem = null;
    _doClearExtensionFocus();

    // Pointed to the rectangle of a deleted item; the buttons remain valid
    if (_mouseActiveKind == _GalleryActiveRect.item) {
      _mouseActiveKind = _GalleryActiveRect.none;
      _mouseActiveItem = null;
    }
  }

  /// Returns true if the gallery has no items
  bool isEmpty() => _items.isEmpty;
  /// Returns the number of items
  int getCount() => _items.length;

  /// Returns the item at the position [n] or null
  WxRibbonGalleryItem? getItem( int n ) {
    if (n < 0 || n >= _items.length) return null;
    return _items[n];
  }

  /// Appends an item with the [bitmap] and the [id]. All bitmaps must have
  /// the same size. [label] is shown as tool tip, [clientData] can be any data
  /// associated with the item.
  WxRibbonGalleryItem append( WxBitmapBundle bitmap, int id,
      { String? label, Object? clientData } )
  {
    final size = _ribbonBundleSize( bitmap, this );
    if (_items.isEmpty) {
      _bitmapSize = size;
      _calculateMinSize();
    } else {
      assert( size.width == _bitmapSize.width && size.height == _bitmapSize.height,
          'Alle Bitmaps einer Galerie müssen gleich groß sein' );
    }

    final item = WxRibbonGalleryItem._( id, bitmap );
    if (label != null) item._label = label;
    if (clientData != null) item._clientData = clientData;
    _items.add( item );
    return item;
  }

  /// Associates any [data] with [item]
  void setItemClientData( WxRibbonGalleryItem item, Object? data ) {
    item._clientData = data;
  }

  /// Returns the data associated with [item]
  Object? getItemClientData( WxRibbonGalleryItem item ) => item._clientData;

  /// Sets the label of [item], shown as tool tip
  void setItemLabel( WxRibbonGalleryItem item, String label ) {
    item._label = label;
  }

  /// Returns the label of [item]
  String getItemLabel( WxRibbonGalleryItem item ) => item._label;

  /// Selects [item], or nothing with null. No event is sent.
  void setSelection( WxRibbonGalleryItem? item ) {
    if (!identical( item, _selectedItem )) {
      _selectedItem = item;
      refresh();
    }
  }

  /// Returns the selected item or null
  WxRibbonGalleryItem? getSelection() => _selectedItem;
  /// Returns the item under the mouse or null
  WxRibbonGalleryItem? getHoveredItem() => _hoveredItem;
  /// Returns the item on which the mouse button is pressed, or null
  WxRibbonGalleryItem? getActiveItem() => _activeItem;
  /// Returns the state of the button that scrolls up
  WxRibbonGalleryButtonState getUpButtonState() => _upButtonState;
  /// Returns the state of the button that scrolls down
  WxRibbonGalleryButtonState getDownButtonState() => _downButtonState;
  /// Returns the state of the extension button
  WxRibbonGalleryButtonState getExtensionButtonState() => _extensionButtonState;

  /// Returns true if the mouse is over the gallery
  bool isHovered() => _hovered;

  // KeyTips (access mode via keyboard)
  /// Sets the key tip of the gallery for the keyboard access mode
  void setKeyTip( String keytip ) { _keyTip = keytip.toUpperCase(); }
  /// Returns the key tip of the gallery
  String getKeyTip() => _keyTip;

  @override
  bool isSizingContinuous() => false;

  // ------------------------------ Mouse handling -------------------------

  void _onMouseEnter( WxMouseEvent evt ) {
    _hovered = true;
    if (_mouseActiveKind != _GalleryActiveRect.none && !evt.leftIsDown()) {
      _mouseActiveKind = _GalleryActiveRect.none;
      _mouseActiveItem = null;
      _activeItem = null;
    }
    refresh();
  }

  void _onMouseMove( WxMouseEvent evt ) {
    bool refreshNeeded = false;
    final WxPoint pos = evt.getPosition();

    final up = _testButtonHover( _scrollUpButtonRect, pos, _upButtonState, _GalleryActiveRect.up );
    if (up != _upButtonState) { _upButtonState = up; refreshNeeded = true; }
    final down = _testButtonHover( _scrollDownButtonRect, pos, _downButtonState, _GalleryActiveRect.down );
    if (down != _downButtonState) { _downButtonState = down; refreshNeeded = true; }
    final ext = _testButtonHover( _extensionButtonRect, pos, _extensionButtonState, _GalleryActiveRect.extension );
    if (ext != _extensionButtonState) { _extensionButtonState = ext; refreshNeeded = true; }

    WxRibbonGalleryItem? hoveredItem;
    WxRibbonGalleryItem? activeItem;
    if (_contains( _clientRect, pos )) {
      final p = _flowVertical
          ? WxPoint( pos.x + _scrollAmount, pos.y )
          : WxPoint( pos.x, pos.y + _scrollAmount );

      for (final item in _items) {
        if (!item._isVisible) continue;

        if (_contains( item._position, p )) {
          if (_mouseActiveKind == _GalleryActiveRect.item && identical( _mouseActiveItem, item )) {
            activeItem = item;
          }
          hoveredItem = item;
          break;
        }
      }
    }
    if (!identical( activeItem, _activeItem )) {
      _activeItem = activeItem;
      refreshNeeded = true;
    }
    if (!identical( hoveredItem, _hoveredItem )) {
      _hoveredItem = hoveredItem;
      final notification = WxRibbonGalleryEvent(
          wxGetRibbonGalleryHoverChangedEventType(), getId() );
      notification.setEventObject( this );
      notification.setGallery( this );
      notification.setGalleryItem( hoveredItem );
      processEvent( notification );
      refreshNeeded = true;
    }

    if (refreshNeeded) {
      refresh();
    }
  }

  /// Returns the new state (equal to the old one if nothing changes)
  WxRibbonGalleryButtonState _testButtonHover( WxRect rect, WxPoint pos,
      WxRibbonGalleryButtonState state, _GalleryActiveRect which )
  {
    if (state == WxRibbonGalleryButtonState.disabled) return state;

    if (_contains( rect, pos )) {
      return _mouseActiveKind == which
          ? WxRibbonGalleryButtonState.active
          : WxRibbonGalleryButtonState.hovered;
    }
    return WxRibbonGalleryButtonState.normal;
  }

  void _onMouseLeave( WxMouseEvent evt ) {
    _hovered = false;
    _activeItem = null;
    if (_upButtonState != WxRibbonGalleryButtonState.disabled) {
      _upButtonState = WxRibbonGalleryButtonState.normal;
    }
    if (_downButtonState != WxRibbonGalleryButtonState.disabled) {
      _downButtonState = WxRibbonGalleryButtonState.normal;
    }
    if (_extensionButtonState != WxRibbonGalleryButtonState.disabled) {
      _extensionButtonState = WxRibbonGalleryButtonState.normal;
    }
    if (_hoveredItem != null) {
      _hoveredItem = null;
      final notification = WxRibbonGalleryEvent(
          wxGetRibbonGalleryHoverChangedEventType(), getId() );
      notification.setEventObject( this );
      notification.setGallery( this );
      processEvent( notification );
    }
    refresh();
  }

  void _onMouseDown( WxMouseEvent evt ) {
    dismissKeyTips();

    final WxPoint pos = evt.getPosition();
    _mouseActiveKind = _GalleryActiveRect.none;
    _mouseActiveItem = null;
    if (_contains( _clientRect, pos )) {
      final p = _flowVertical
          ? WxPoint( pos.x + _scrollAmount, pos.y )
          : WxPoint( pos.x, pos.y + _scrollAmount );
      for (final item in _items) {
        if (!item._isVisible) continue;

        if (_contains( item._position, p )) {
          _activeItem = item;
          _mouseActiveKind = _GalleryActiveRect.item;
          _mouseActiveItem = item;
          break;
        }
      }
    } else if (_contains( _scrollUpButtonRect, pos )) {
      if (_upButtonState != WxRibbonGalleryButtonState.disabled) {
        _mouseActiveKind = _GalleryActiveRect.up;
        _upButtonState = WxRibbonGalleryButtonState.active;
      }
    } else if (_contains( _scrollDownButtonRect, pos )) {
      if (_downButtonState != WxRibbonGalleryButtonState.disabled) {
        _mouseActiveKind = _GalleryActiveRect.down;
        _downButtonState = WxRibbonGalleryButtonState.active;
      }
    } else if (_contains( _extensionButtonRect, pos )) {
      if (_extensionButtonState != WxRibbonGalleryButtonState.disabled) {
        _mouseActiveKind = _GalleryActiveRect.extension;
        _extensionButtonState = WxRibbonGalleryButtonState.active;
      }
    }
    if (_mouseActiveKind != _GalleryActiveRect.none) {
      refresh();
    }
  }

  WxRect? _mouseActiveRect() {
    switch (_mouseActiveKind) {
      case _GalleryActiveRect.up: return _scrollUpButtonRect;
      case _GalleryActiveRect.down: return _scrollDownButtonRect;
      case _GalleryActiveRect.extension: return _extensionButtonRect;
      case _GalleryActiveRect.item: return _mouseActiveItem?._position;
      case _GalleryActiveRect.none: return null;
    }
  }

  void _onMouseUp( WxMouseEvent evt ) {
    final activeRect = _mouseActiveRect();
    if (_mouseActiveKind != _GalleryActiveRect.none) {
      WxPoint pos = evt.getPosition();
      if (_activeItem != null) {
        pos = _flowVertical
            ? WxPoint( pos.x + _scrollAmount, pos.y )
            : WxPoint( pos.x, pos.y + _scrollAmount );
      }
      if (activeRect != null && _contains( activeRect, pos )) {
        switch (_mouseActiveKind) {
          case _GalleryActiveRect.up:
            _upButtonState = WxRibbonGalleryButtonState.hovered;
            scrollLines( -1 );
            break;
          case _GalleryActiveRect.down:
            _downButtonState = WxRibbonGalleryButtonState.hovered;
            scrollLines( 1 );
            break;
          case _GalleryActiveRect.extension:
            _extensionButtonState = WxRibbonGalleryButtonState.hovered;
            _doActivateExtensionButton();
            break;
          case _GalleryActiveRect.item:
            if (_activeItem != null) _doActivateItem( _activeItem! );
            break;
          case _GalleryActiveRect.none:
            break;
        }
      }
      _mouseActiveKind = _GalleryActiveRect.none;
      _mouseActiveItem = null;
      _activeItem = null;
      refresh();
    }
  }

  void _doActivateItem( WxRibbonGalleryItem item ) {
    if (!identical( _selectedItem, item )) {
      _selectedItem = item;
      final notification = WxRibbonGalleryEvent(
          wxGetRibbonGallerySelectedEventType(), getId() );
      notification.setEventObject( this );
      notification.setGallery( this );
      notification.setGalleryItem( _selectedItem );
      processEvent( notification );
    }

    final notification = WxRibbonGalleryEvent(
        wxGetRibbonGalleryClickedEventType(), getId() );
    notification.setEventObject( this );
    notification.setGallery( this );
    notification.setGalleryItem( _selectedItem );
    processEvent( notification );
  }

  void _doActivateExtensionButton() {
    final notification = WxCommandEvent( wxGetButtonEventType(), getId() );
    notification.setEventObject( this );
    processEvent( notification );
  }

  /// The mouse wheel scrolls the gallery line by line. Positive rotation (away
  /// from the user) means up, as in wxWidgets.
  void _onMouseWheel( WxMouseEvent evt ) {
    if (evt.getWheelAxis() != wxMOUSE_WHEEL_VERTICAL) {
      evt.skip();
      return;
    }

    final delta = evt.getWheelDelta();
    int lines = delta == 0 ? 0 : -(evt.getWheelRotation() ~/ delta);
    if (lines == 0 && evt.getWheelRotation() != 0) {
      lines = evt.getWheelRotation() > 0 ? -1 : 1;
    }

    if (lines != 0 && scrollLines( lines )) {
      refresh();
    } else {
      evt.skip();
    }
  }

  void _onMouseDClick( WxMouseEvent evt ) {
    // The second click of a double click is treated as a click like the first.
    // This is useful when scrolling through the gallery.
    _onMouseDown( evt );
    _onMouseUp( evt );
  }

  // ------------------------------ Keyboard -------------------------------

  bool _doFocusItemFrom( int pos, int step ) {
    final count = _items.length;
    for (int i = pos; i >= 0 && i < count; i += step) {
      final item = _items[i];
      if (!item._isVisible) continue;

      _doClearExtensionFocus();
      _focusedItem = item;

      // Scroll the item into the visible area if necessary
      if (_art != null) {
        final rect = item._position;
        final c = _clientRect;
        if (_flowVertical) {
          final left = rect.x - _scrollAmount;
          final right = rect.x + rect.width - 1 - _scrollAmount;
          if (left < c.x) {
            scrollPixels( left - c.x );
          } else if (right > c.x + c.width - 1) {
            scrollPixels( right - (c.x + c.width - 1) );
          }
        } else {
          final top = rect.y - _scrollAmount;
          final bottom = rect.y + rect.height - 1 - _scrollAmount;
          if (top < c.y) {
            scrollPixels( top - c.y );
          } else if (bottom > c.y + c.height - 1) {
            scrollPixels( bottom - (c.y + c.height - 1) );
          }
        }
      }

      refresh();
      return true;
    }
    return false;
  }

  int _doGetFocusedItemIndex() {
    if (_focusedItem == null) return -1;
    return _items.indexWhere( (item) => identical( item, _focusedItem ) );
  }

  bool _doFocusExtensionButton() {
    if (_isEmptyRect( _extensionButtonRect ) ||
        _extensionButtonState == WxRibbonGalleryButtonState.disabled) {
      return false;
    }

    _focusedItem = null;
    _extensionFocused = true;
    // The art providers draw the button according to its state, i.e. as hovered
    _extensionButtonState = WxRibbonGalleryButtonState.hovered;
    refresh();
    return true;
  }

  void _doClearExtensionFocus() {
    if (_extensionFocused) {
      _extensionFocused = false;
      if (_extensionButtonState == WxRibbonGalleryButtonState.hovered) {
        _extensionButtonState = WxRibbonGalleryButtonState.normal;
      }
    }
  }

  @override
  bool hasFocusableItems() {
    if (!_isEmptyRect( _extensionButtonRect ) &&
        _extensionButtonState != WxRibbonGalleryButtonState.disabled) {
      return true;
    }
    return _items.any( (item) => item._isVisible );
  }

  @override
  bool focusFirstItem() => _doFocusItemFrom( 0, 1 ) || _doFocusExtensionButton();

  @override
  bool focusLastItem() =>
      _doFocusExtensionButton() || _doFocusItemFrom( _items.length - 1, -1 );

  @override
  bool focusNextItem( bool forward ) {
    final lastItem = _items.length - 1;

    if (_extensionFocused) {
      return !forward && _doFocusItemFrom( lastItem, -1 );
    }

    final current = _doGetFocusedItemIndex();
    if (current == -1) {
      return forward ? focusFirstItem() : focusLastItem();
    }

    final step = forward ? 1 : -1;
    if (_doFocusItemFrom( current + step, step )) return true;

    // The extension button comes after the last item
    return forward && _doFocusExtensionButton();
  }

  @override
  bool focusItemInDirection( int direction ) {
    if (direction != wxUP && direction != wxDOWN) return false;

    if (_extensionFocused) {
      return direction == wxUP && _doFocusItemFrom( _items.length - 1, -1 );
    }

    final current = _doGetFocusedItemIndex();
    if (current == -1) return false;

    // Find the next item in the row above or below, preferably in
    // the same column
    final from = _items[current]._position;
    final rowY = from.y +
        (direction == wxUP ? -_bitmapPaddedSize.height : _bitmapPaddedSize.height);

    int best = -1;
    int bestDistance = 0;
    for (int i = 0; i < _items.length; ++i) {
      final item = _items[i];
      if (!item._isVisible || item._position.y != rowY) continue;

      final distance = (item._position.x - from.x).abs();
      if (best == -1 || distance < bestDistance) {
        best = i;
        bestDistance = distance;
      }
    }

    return best != -1 && _doFocusItemFrom( best, 1 );
  }

  @override
  void clearFocusedItem() {
    if (_focusedItem != null || _extensionFocused) {
      _focusedItem = null;
      _doClearExtensionFocus();
      refresh();
    }
  }

  @override
  void activateFocusedItem( {bool dropdown = false} ) {
    // There is no dropdown, so nothing to open
    if (dropdown) return;

    if (_extensionFocused) {
      _doActivateExtensionButton();
    } else if (_focusedItem != null) {
      _doActivateItem( _focusedItem! );
    } else {
      return;
    }

    refresh();
  }

  // ------------------------------ Scrolling -------------------------------

  /// Scrolls by [lines] rows (or columns) of items.
  ///
  /// Returns false if the gallery cannot scroll further in that direction.
  bool scrollLines( int lines ) {
    if (_scrollLimit == 0 || _art == null) return false;

    return scrollPixels( lines * _getScrollLineSize() );
  }

  int _getScrollLineSize() {
    if (_art == null) return 32;

    return _flowVertical ? _bitmapPaddedSize.width : _bitmapPaddedSize.height;
  }

  /// Scrolls by [pixels].
  ///
  /// Returns false if the gallery cannot scroll further in that direction.
  bool scrollPixels( int pixels ) {
    if (_scrollLimit == 0 || _art == null) return false;

    if (pixels < 0) {
      if (_scrollAmount > 0) {
        _scrollAmount += pixels;
        if (_scrollAmount <= 0) {
          _scrollAmount = 0;
          _upButtonState = WxRibbonGalleryButtonState.disabled;
        } else if (_upButtonState == WxRibbonGalleryButtonState.disabled) {
          _upButtonState = WxRibbonGalleryButtonState.normal;
        }
        if (_downButtonState == WxRibbonGalleryButtonState.disabled) {
          _downButtonState = WxRibbonGalleryButtonState.normal;
        }
        return true;
      }
    } else if (pixels > 0) {
      if (_scrollAmount < _scrollLimit) {
        _scrollAmount += pixels;
        if (_scrollAmount >= _scrollLimit) {
          _scrollAmount = _scrollLimit;
          _downButtonState = WxRibbonGalleryButtonState.disabled;
        } else if (_downButtonState == WxRibbonGalleryButtonState.disabled) {
          _downButtonState = WxRibbonGalleryButtonState.normal;
        }
        if (_upButtonState == WxRibbonGalleryButtonState.disabled) {
          _upButtonState = WxRibbonGalleryButtonState.normal;
        }
        return true;
      }
    }
    return false;
  }

  /// Scrolls so that [item] is visible
  void ensureVisible( WxRibbonGalleryItem? item ) {
    if (item == null || !item._isVisible || isEmpty() || _art == null) return;

    if (_flowVertical) {
      final x = item._position.x;
      final baseX = _items.first._position.x;
      final delta = x - baseX - _scrollAmount;
      scrollLines( delta ~/ _bitmapPaddedSize.width );
    } else {
      final y = item._position.y;
      final baseY = _items.first._position.y;
      final delta = y - baseY - _scrollAmount;
      scrollLines( delta ~/ _bitmapPaddedSize.height );
    }
  }

  // ------------------------------ Paint ----------------------------------

  void _onPaint( WxPaintEvent evt ) {
    final dc = WxPaintDC( this );
    final art = _art;
    if (art == null) return;

    final size = getSize();
    art.drawGalleryBackground( dc, this, WxRect( 0, 0, size.width, size.height ) );

    final paddingTop = art.getMetric( WxRibbonArt.galleryBitmapPaddingTopSize );
    final paddingLeft = art.getMetric( WxRibbonArt.galleryBitmapPaddingLeftSize );

    dc.setClippingRegion( _clientRect.x, _clientRect.y, _clientRect.width, _clientRect.height );

    final offsetVertical = !_flowVertical;
    for (final item in _items) {
      if (!item._isVisible) continue;

      final pos = item._position;
      WxRect offsetPos = offsetVertical
          ? WxRect( pos.x, pos.y - _scrollAmount, pos.width, pos.height )
          : WxRect( pos.x - _scrollAmount, pos.y, pos.width, pos.height );
      art.drawGalleryItemBackground( dc, this, offsetPos, item );

      // Resolve bitmap for the current DPI
      final bmp = item.getBitmap( this );
      if (_ribbonBitmapReady( dc, bmp )) {
        dc.drawBitmap( bmp, offsetPos.x + paddingLeft, offsetPos.y + paddingTop );
      }

      if (identical( item, _focusedItem )) {
        final d = fromDIP( 2 );
        offsetPos = WxRect( offsetPos.x + d, offsetPos.y + d,
            offsetPos.width - 2 * d, offsetPos.height - 2 * d );
        wxGetRendererNative().drawFocusRect( this, dc, offsetPos );
      }
    }

    dc.destroyClippingRegion();

    if (_extensionFocused) {
      final d = fromDIP( 1 );
      final r = _extensionButtonRect;
      wxGetRendererNative().drawFocusRect( this, dc,
          WxRect( r.x + d, r.y + d, r.width - 2 * d, r.height - 2 * d ) );
    }

    // Keytips (bar.drawKeyTipsFor): deferred
  }

  void _onSize( WxSizeEvent evt ) {
    layout();
    refresh();   // wxDart Flutter only redraws on demand
  }

  void _onDPIChanged( WxDPIChangedEvent evt ) {
    realize();
    evt.skip();
  }

  void _onSysColourChanged( WxSysColourChangedEvent evt ) {
    evt.skip();
    _art?.updateColoursFromSystem();
    refresh();
  }

  // ------------------------------ Size / layout -------------------------

  void _calculateMinSize() {
    final art = _art;
    if (art == null || !_isFullySpecified( _bitmapSize )) {
      setMinSize( WxSize( 20, 20 ) );
    } else {
      // the size in which the bitmaps are drawn
      final bitmapSize = _items.isEmpty
          ? sizeFromDIP( _bitmapSize )
          : _ribbonBundleSizeIn( _items.first._bitmap, this );
      _bitmapPaddedSize = WxSize(
          bitmapSize.width +
              art.getMetric( WxRibbonArt.galleryBitmapPaddingLeftSize ) +
              art.getMetric( WxRibbonArt.galleryBitmapPaddingRightSize ),
          bitmapSize.height +
              art.getMetric( WxRibbonArt.galleryBitmapPaddingTopSize ) +
              art.getMetric( WxRibbonArt.galleryBitmapPaddingBottomSize ) );

      final dc = WxInfoDC( this );
      setMinSize( art.getGallerySize( dc, this, _bitmapPaddedSize ) );

      // The best size shows several items
      _myBestSize = art.getGallerySize( dc, this,
          WxSize( _bitmapPaddedSize.width * 3, _bitmapPaddedSize.height ) );
      dc.dispose();
    }
  }

  @override
  bool realize() {
    _calculateMinSize();
    return layout();
  }

  @override
  bool layout() {
    final art = _art;
    if (art == null) return false;

    final dc = WxInfoDC( this );
    final r = art.getGalleryClientSize( dc, this, getSize() );
    dc.dispose();
    var origin = r.clientOffset;
    var clientSize = r.size;
    _scrollUpButtonRect = r.scrollUpButton;
    _scrollDownButtonRect = r.scrollDownButton;
    _extensionButtonRect = r.extensionButton;

    final itemCount = _items.length;
    final vertical = (art.flags & WxRibbonBarOption.flowVertical) != 0;
    final pw = _bitmapPaddedSize.width;
    final ph = _bitmapPaddedSize.height;

    // Not in C++: the gallery often gets more room than its rows need (the
    // panel is as high as the page). Show only whole rows (columns) and
    // centre them, instead of a cut-off row at the bottom.
    if (vertical) {
      if (pw > 0 && clientSize.width > pw) {
        final used = (clientSize.width ~/ pw) * pw;
        origin = WxPoint( origin.x + (clientSize.width - used) ~/ 2, origin.y );
        clientSize = WxSize( used, clientSize.height );
      }
    } else if (ph > 0 && clientSize.height > ph) {
      final used = (clientSize.height ~/ ph) * ph;
      origin = WxPoint( origin.x, origin.y + (clientSize.height - used) ~/ 2 );
      clientSize = WxSize( clientSize.width, used );
    }
    _clientRect = WxRect( origin.x, origin.y, clientSize.width, clientSize.height );

    int xCursor = 0;
    int yCursor = 0;
    int i;
    for (i = 0; i < itemCount; ++i) {
      final item = _items[i];
      item._isVisible = true;
      if (vertical) {
        if (yCursor + ph > clientSize.height) {
          if (yCursor == 0) break;
          yCursor = 0;
          xCursor += pw;
        }
        item._position = WxRect( origin.x + xCursor, origin.y + yCursor, pw, ph );
        yCursor += ph;
      } else {
        if (xCursor + pw > clientSize.width) {
          if (xCursor == 0) break;
          xCursor = 0;
          yCursor += ph;
        }
        item._position = WxRect( origin.x + xCursor, origin.y + yCursor, pw, ph );
        xCursor += pw;
      }
    }
    for (; i < itemCount; ++i) {
      _items[i]._isVisible = false;
    }
    _scrollLimit = vertical ? xCursor : yCursor;

    // Not in C++: with another number of items per row (the ribbon got its
    // width, the window was resized) the selected item is in another row.
    // The scroll position of the old rows would hide it.
    final perLine = pw > 0 && ph > 0
        ? (vertical ? clientSize.height ~/ ph : clientSize.width ~/ pw) : 0;
    if (perLine != _itemsPerLine) {
      _itemsPerLine = perLine;
      final selected = _selectedItem;
      if (selected != null && selected._isVisible) {
        _scrollAmount = vertical
            ? selected._position.x - origin.x : selected._position.y - origin.y;
      }
    }

    if (_scrollAmount >= _scrollLimit) {
      _scrollAmount = _scrollLimit;
      _downButtonState = WxRibbonGalleryButtonState.disabled;
    } else if (_downButtonState == WxRibbonGalleryButtonState.disabled) {
      _downButtonState = WxRibbonGalleryButtonState.normal;
    }

    if (_scrollAmount <= 0) {
      _scrollAmount = 0;
      _upButtonState = WxRibbonGalleryButtonState.disabled;
    } else if (_upButtonState == WxRibbonGalleryButtonState.disabled) {
      _upButtonState = WxRibbonGalleryButtonState.normal;
    }

    return true;
  }

  @override
  WxSize doGetBestSize() => _myBestSize;

  @override
  WxSize doGetNextSmallerSize( int direction, WxSize relativeTo ) {
    final art = _art;
    if (art == null) return relativeTo;

    final dc = WxInfoDC( this );
    final c = art.getGalleryClientSize( dc, this, relativeTo ).size;
    dc.dispose();
    int cw = c.width;
    int ch = c.height;
    if (direction == wxHORIZONTAL) {
      cw -= 1;
    } else if (direction == wxVERTICAL) {
      ch -= 1;
    } else if (direction == wxBOTH) {
      cw -= 1;
      ch -= 1;
    }
    if (cw < 0 || ch < 0) return relativeTo;

    cw = (cw ~/ _bitmapPaddedSize.width) * _bitmapPaddedSize.width;
    ch = (ch ~/ _bitmapPaddedSize.height) * _bitmapPaddedSize.height;

    final sizeDc = WxInfoDC( this );
    WxSize size = art.getGallerySize( sizeDc, this, WxSize( cw, ch ) );
    sizeDc.dispose();
    final minimum = getMinSize();

    if (size.width < minimum.width || size.height < minimum.height) {
      return relativeTo;
    }

    if (direction == wxHORIZONTAL) {
      size = WxSize( size.width, relativeTo.height );
    } else if (direction == wxVERTICAL) {
      size = WxSize( relativeTo.width, size.height );
    }

    return size;
  }

  @override
  WxSize doGetNextLargerSize( int direction, WxSize relativeTo ) {
    final art = _art;
    if (art == null) return relativeTo;

    final dc = WxInfoDC( this );
    final c = art.getGalleryClientSize( dc, this, relativeTo ).size;
    dc.dispose();
    int cw = c.width;
    int ch = c.height;

    // Do not enlarge if the given size can already show all items
    final nitems = (cw ~/ _bitmapPaddedSize.width) * (ch ~/ _bitmapPaddedSize.height);
    if (nitems >= _items.length) return relativeTo;

    if (direction == wxHORIZONTAL) {
      cw += _bitmapPaddedSize.width;
    } else if (direction == wxVERTICAL) {
      ch += _bitmapPaddedSize.height;
    } else if (direction == wxBOTH) {
      cw += _bitmapPaddedSize.width;
      ch += _bitmapPaddedSize.height;
    }

    cw = (cw ~/ _bitmapPaddedSize.width) * _bitmapPaddedSize.width;
    ch = (ch ~/ _bitmapPaddedSize.height) * _bitmapPaddedSize.height;

    final sizeDc = WxInfoDC( this );
    WxSize size = art.getGallerySize( sizeDc, this, WxSize( cw, ch ) );
    sizeDc.dispose();
    final minimum = getMinSize();

    if (size.width < minimum.width || size.height < minimum.height) {
      return relativeTo;
    }

    if (direction == wxHORIZONTAL) {
      size = WxSize( size.width, relativeTo.height );
    } else if (direction == wxVERTICAL) {
      size = WxSize( relativeTo.width, size.height );
    }

    return size;
  }
}
