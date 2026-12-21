// ---------------------------------------------------------------------------
// Name:        ribbon_backstage.dart
// Purpose:     Backstage view of the ribbon ("File" menu of Office): sidebar with
//              commands and pages, e.g. New, Open and a list of recent files
// Copyright:   (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// Implementation notes:
// Own design, there is no counterpart in wxWidgets C++ with the same API.
//
// ASSUMPTIONS about wxDart (please check):
//  * WxWindow.raise() brings the window above its siblings
//  * The key code of the Escape key is 27 (wxK_ESCAPE)
//  * WxWindow.getPosition(), getClientSize(), setPositionAndSize() as used
//    elsewhere in the ribbon

/// Finds the art provider for a window below a ribbon control
WxRibbonArtProvider? _ribbonFindArt( WxWindow? window ) {
  for (var w = window; w != null; w = w.getParent()) {
    if (w is WxRibbonControl && w.artProvider != null) return w.artProvider;
  }
  return null;
}

/// Finds the backstage that contains [window]
WxRibbonBackstage? _ribbonFindBackstage( WxWindow? window ) {
  for (var w = window; w != null; w = w.getParent()) {
    if (w is WxRibbonBackstage) return w;
  }
  return null;
}

// ------------------------------ Items ----------------------------------

/// An item in the sidebar of a [WxRibbonBackstage]
class WxRibbonBackstageItem {
  WxRibbonBackstageItem._( this.id, this.label, this.icon, this.page, this.closesBackstage )
      : separator = false;
  WxRibbonBackstageItem._separator()
      : id = wxID_ANY, label = '', icon = null, page = null,
        closesBackstage = false, separator = true;

  final int id;
  String label;
  WxBitmapBundle? icon;

  /// The window that is shown to the right of the sidebar if the item is selected.
  /// null: the item is a command and does not show a page.
  final WxWindow? page;

  /// Command items close the backstage after the event has been sent
  final bool closesBackstage;
  final bool separator;
  bool enabled = true;
  WxRect _rect = WxRect( 0, 0, 0, 0 );

  int getId() => id;
  String getLabel() => label;
  bool isEnabled() => enabled;
}

// ------------------------------ Backstage -------------------------------

/// The backstage view of a [WxRibbonBar], known as the "File" menu of Microsoft
/// Office. A special tab at the left of the tab row opens it. It covers the
/// ribbon pages and the content of the window and shows a sidebar with items:
///
/// * Items with a page show this page to the right of the sidebar, for
///   example "Open" with a [WxRibbonBackstageList] of recent files.
/// * Command items (without page) send an event and close the backstage, for
///   example "Save" or "Exit".
///
/// The pages are normal windows that must have the backstage as parent.
///
/// Example usage:
/// ```dart
/// final backstage = WxRibbonBackstage( ribbon );
/// final recent = WxRibbonBackstageList( backstage, title: "Recent files" );
/// recent.addEntry( "report.docx", subtitle: "/home/robert/Documents" );
/// backstage.addItem( idOpen, "Open", page: recent );
/// backstage.addSeparator();
/// backstage.addItem( idExit, "Exit" );
/// ribbon.setBackstage( backstage, label: "File" );
/// ribbon.realize();
///
/// bindRibbonBackstageItemClickedEvent( (event) => hideBackstage(), idExit );
/// bindRibbonBackstageListClickedEvent(
///     (event) => openFile( event.getEntry()!.subtitle ), recent.getId() );
/// ```
///
/// Items
/// * [addItem]
/// * [addSeparator]
/// * [enableItem]
/// * [selectItem]
/// * [getSelectedItem]
/// * [setSidebarWidth]
///
/// Showing
/// * [showBackstage]
/// * [hideBackstage]
///
/// # Events emitted
///
/// RibbonBackstageItemClicked is sent when an item is clicked, its id is the id of the item. |
/// | ----------------- |
/// | void bindRibbonBackstageItemClickedEvent( void function( [WxRibbonBackstageEvent] event ), int id ) |
///
/// RibbonBackstageOpened and RibbonBackstageClosed are sent when the backstage is shown or hidden. |
/// | ----------------- |
/// | void bindRibbonBackstageOpenedEvent( void function( [WxRibbonBackstageEvent] event ), int id ) |
/// | void bindRibbonBackstageClosedEvent( void function( [WxRibbonBackstageEvent] event ), int id ) |
class WxRibbonBackstage extends WxRibbonControl {
  /// Creates the backstage for [bar]. Pass it to [WxRibbonBar.setBackstage].
  /// Create it after the other children of the parent window of the ribbon, so
  /// that it is above them.
  WxRibbonBackstage( WxRibbonBar bar, { int id = wxID_ANY } )
      : super( bar.getParent()!, id, style: wxBORDER_NONE | wxWANTS_CHARS )
  {
    _bar = bar;
    _art = bar.artProvider;
    hide();
    bindPaintEvent( _onPaint );
    bindMotionEvent( _onMouseMove );
    bindLeaveWindowEvent( _onMouseLeave );
    bindLeftDownEvent( _onMouseDown );
    bindSizeEvent( _onSize );
    bindKeyDownEvent( _onKeyDown );
    bindSysColourChangedEvent( (WxSysColourChangedEvent evt) {
      evt.skip();
      refresh();
    } );

    // The backstage is not in a sizer, so it follows the window itself
    bar.getParent()!.bindSizeEvent( (WxSizeEvent evt) {
      if (isShown()) _reposition();
      evt.skip();
    } );
  }

  late final WxRibbonBar _bar;
  final List<WxRibbonBackstageItem> _items = [];
  int _selected = -1;
  int _hovered = -1;
  int _sidebarWidth = 200;

  // ------------------------------ Items -------------------------------

  /// Adds an item with the id [id] and the [label] to the sidebar.
  ///
  /// With [page] the item shows this window (a child of the backstage) when
  /// selected. Without [page] it is a command: it sends the event and closes
  /// the backstage (before the event is sent), unless [closesBackstage] is false.
  WxRibbonBackstageItem addItem( int id, String label,
      { WxBitmapBundle? icon, WxWindow? page, bool? closesBackstage } )
  {
    final item = WxRibbonBackstageItem._( id, label, icon, page,
        closesBackstage ?? (page == null) );
    _items.add( item );
    page?.hide();
    if (_selected < 0 && page != null) {
      _selected = _items.length - 1;
    }
    return item;
  }

  /// Adds a separator line to the sidebar
  void addSeparator() {
    _items.add( WxRibbonBackstageItem._separator() );
  }

  /// Returns the item with the id [id] or null
  WxRibbonBackstageItem? getItem( int id ) {
    for (final item in _items) {
      if (!item.separator && item.id == id) return item;
    }
    return null;
  }

  /// Enables or disables the item with the id [id]
  void enableItem( int id, [ bool enable = true ] ) {
    final item = getItem( id );
    if (item != null) {
      item.enabled = enable;
      refresh();
    }
  }

  /// Selects the item with the id [id] and shows its page. No event is sent.
  bool selectItem( int id ) {
    for (int i = 0; i < _items.length; ++i) {
      final item = _items[i];
      if (!item.separator && item.id == id && item.page != null && item.enabled) {
        _select( i );
        return true;
      }
    }
    return false;
  }

  /// Returns the id of the selected item, or wxID_ANY
  int getSelectedItem() => _selected < 0 ? wxID_ANY : _items[_selected].id;

  /// Sets the width of the sidebar (default 200). In touch mode
  /// ([WxApp.isTouch]) it takes at most a third of the backstage, so that
  /// the page keeps enough room on a phone; long labels are cut off.
  void setSidebarWidth( int width ) {
    _sidebarWidth = width;
    _layoutPages();
    refresh();
  }

  int getSidebarWidth() => _sidebarWidth;

  // The width in use, see [setSidebarWidth]
  int get _shownSidebarWidth => _ribbonTouch()
      ? min( _sidebarWidth, getSize().width ~/ 3 ) : _sidebarWidth;

  void _select( int index ) {
    _selected = index;
    for (int i = 0; i < _items.length; ++i) {
      _items[i].page?.show( show: i == index );
    }
    _layoutPages();
    refresh();
  }

  // ------------------------------ Showing -------------------------------

  /// Shows the backstage, like a click on its tab
  void showBackstage() => _bar.showBackstage();

  /// Hides the backstage
  void hideBackstage() => _bar.hideBackstage();

  // Called by the bar
  void _doOpen() {
    _reposition();
    if (_selected < 0) {
      for (int i = 0; i < _items.length; ++i) {
        if (_items[i].page != null && _items[i].enabled) { _selected = i; break; }
      }
    }
    for (int i = 0; i < _items.length; ++i) {
      _items[i].page?.show( show: i == _selected );
    }
    show();
    raise();
    setFocus();
    _fire( wxGetRibbonBackstageOpenedEventType(), getId() );
  }

  void _doClose() {
    hide();
    _hovered = -1;
    _fire( wxGetRibbonBackstageClosedEventType(), getId() );
  }

  void _fire( int type, int id, [ int index = -1, WxRibbonBackstageListEntry? entry ] ) {
    final event = WxRibbonBackstageEvent( type, id, this, index, entry );
    event.setEventObject( this );
    processEvent( event );
  }

  // ------------------------------ Art provider --------------------------

  @override
  void setArtProvider( WxRibbonArtProvider art ) {
    _art = art;
    _ribbonSetArtInChildren( this, art );
    refresh();
  }

  // ------------------------------ Layout -------------------------------

  /// Covers everything below the tab row of the ribbon
  void _reposition() {
    final pos = _bar.getPosition();
    final y = pos.y + _bar.getTabHeight();
    final parentSize = getParent()!.getClientSize();
    final width = _bar.getSize().width;
    final height = max( 0, parentSize.height - y );
    setPositionAndSize( pos.x, y, width, height );
    _layoutPages();
  }

  void _layoutPages() {
    final size = getSize();
    final x = _shownSidebarWidth + 1;
    for (final item in _items) {
      item.page?.setPositionAndSize( x, 0, max( 0, size.width - x ), size.height );
    }
  }

  void _layoutItems( WxReadOnlyDC dc ) {
    final art = _art;
    if (art == null) return;
    final itemHeight = art.getBackstageItemHeight( dc, this );
    final separatorHeight = fromDIP( 13 );
    var y = fromDIP( 8 );
    for (final item in _items) {
      final h = item.separator ? separatorHeight : itemHeight;
      item._rect = WxRect( 0, y, _shownSidebarWidth, h );
      y += h;
    }
  }

  int _hitTest( WxPoint p ) {
    if (p.x < 0 || p.x >= _shownSidebarWidth) return -1;
    _layoutItems( WxInfoDC( this ) );
    for (int i = 0; i < _items.length; ++i) {
      final item = _items[i];
      if (item.separator) continue;
      final r = item._rect;
      if (p.y >= r.y && p.y < r.y + r.height) return i;
    }
    return -1;
  }

  // ------------------------------ Events -------------------------------

  void _onSize( WxSizeEvent evt ) {
    _layoutPages();
    refresh();
    evt.skip();
  }

  void _onPaint( WxPaintEvent evt ) {
    final dc = WxPaintDC( this );
    final art = _art;
    if (art == null) return;

    final size = getSize();
    art.drawBackstageBackground( dc, this, WxRect( 0, 0, size.width, size.height ), _shownSidebarWidth );
    _layoutItems( dc );

    for (int i = 0; i < _items.length; ++i) {
      final item = _items[i];
      if (item.separator) {
        final y = item._rect.y + item._rect.height ~/ 2;
        dc.setPen( WxPen( art.getColour( WxRibbonArt.pageBorderColour ) ) );
        dc.drawLine( fromDIP( 14 ), y, _shownSidebarWidth - fromDIP( 14 ), y );
        continue;
      }
      int state = WxRibbonBackstageItemState.normal;
      if (i == _selected) state |= WxRibbonBackstageItemState.selected;
      if (i == _hovered) state |= WxRibbonBackstageItemState.hovered;
      if (!item.enabled) state |= WxRibbonBackstageItemState.disabled;

      final icon = item.icon == null ? null
          : _ribbonBitmapForSize( item.icon!, this, item.icon!.getDefaultSize() );
      art.drawBackstageItem( dc, this, item._rect, item.label, icon, state );
    }
  }

  void _onMouseMove( WxMouseEvent evt ) {
    final hit = _hitTest( evt.getPosition() );
    if (hit != _hovered) {
      _hovered = hit;
      refresh();
    }
  }

  void _onMouseLeave( WxMouseEvent evt ) {
    if (_hovered != -1) {
      _hovered = -1;
      refresh();
    }
  }

  void _onMouseDown( WxMouseEvent evt ) {
    setFocus();
    final hit = _hitTest( evt.getPosition() );
    if (hit < 0) return;
    final item = _items[hit];
    if (!item.enabled) return;

    if (item.page != null) {
      _select( hit );
    }
    // Commands close the backstage first: the handler may destroy the window
    if (item.closesBackstage) hideBackstage();
    _fire( wxGetRibbonBackstageItemClickedEventType(), item.id );
  }

  void _onKeyDown( WxKeyEvent evt ) {
    if (evt.getKeyCode() == 27) {   // Escape
      hideBackstage();
    } else {
      evt.skip();
    }
  }
}

// ------------------------------ List -----------------------------------

/// An entry of a [WxRibbonBackstageList]
class WxRibbonBackstageListEntry {
  WxRibbonBackstageListEntry( this.title, { this.subtitle = '', this.icon, this.data } );

  /// First line, e.g. the name of the file
  String title;

  /// Second line, e.g. the path of the file
  String subtitle;
  WxBitmapBundle? icon;

  /// Any data of the application
  Object? data;
}

/// A page for the backstage: a heading and a list of entries with two lines
/// each, such as the recent files or templates for a new document. A click on
/// an entry sends a RibbonBackstageListClicked event and closes the backstage.
///
/// Entries
/// * [addEntry]
/// * [setEntries]
/// * [clear]
/// * [getEntries]
///
/// # Events emitted
///
/// RibbonBackstageListClicked is sent when an entry is clicked. |
/// | ----------------- |
/// | void bindRibbonBackstageListClickedEvent( void function( [WxRibbonBackstageEvent] event ), int id ) |
class WxRibbonBackstageList extends WxRibbonControl {
  /// Creates the list as a child of the backstage [parent]
  WxRibbonBackstageList( WxWindow parent,
      { int id = wxID_ANY, String title = '', this.closeOnClick = true } )
      : super( parent, id, style: wxBORDER_NONE )
  {
    _title = title;
    bindPaintEvent( _onPaint );
    bindMotionEvent( _onMouseMove );
    bindLeaveWindowEvent( _onMouseLeave );
    bindLeftDownEvent( _onMouseDown );
    bindMouseWheelEvent( _onMouseWheel );
  }

  late String _title;
  final List<WxRibbonBackstageListEntry> _entries = [];
  int _hovered = -1;
  int _scroll = 0;

  /// If true (default), the backstage is closed after a click
  bool closeOnClick;

  /// Adds an entry
  WxRibbonBackstageListEntry addEntry( String title,
      { String subtitle = '', WxBitmapBundle? icon, Object? data } )
  {
    final entry = WxRibbonBackstageListEntry( title, subtitle: subtitle, icon: icon, data: data );
    _entries.add( entry );
    refresh();
    return entry;
  }

  /// Replaces all entries
  void setEntries( List<WxRibbonBackstageListEntry> entries ) {
    _entries
      ..clear()
      ..addAll( entries );
    _hovered = -1;
    _scroll = 0;
    refresh();
  }

  /// Removes all entries
  void clear() => setEntries( [] );

  List<WxRibbonBackstageListEntry> getEntries() => List.unmodifiable( _entries );

  void setTitle( String title ) {
    _title = title;
    refresh();
  }

  // ------------------------------ Layout -------------------------------

  WxRibbonArtProvider? get _provider => _art ?? _ribbonFindArt( this );

  WxFont _titleFont( WxRibbonArtProvider art ) =>
      art.getFont( WxRibbonArt.tabLabelFont ).scaled( 1.6 );

  int get _margin => fromDIP( 24 );

  int _headerHeight( WxReadOnlyDC dc, WxRibbonArtProvider art ) {
    if (_title.isEmpty) return _margin;
    final old = dc.getFont();
    dc.setFont( _wxControlFont( _titleFont( art ) ) );
    final h = dc.getTextExtent( _title ).y;
    dc.setFont( old );;
    return _margin + h + fromDIP( 16 );
  }

  int _rowHeight( WxReadOnlyDC dc, WxRibbonArtProvider art ) {
    final old = dc.getFont();
    dc.setFont( _wxControlFont( art.getFont( WxRibbonArt.tabLabelFont ) ) );
    final line = dc.getTextExtent( 'Hg' ).y;
    dc.setFont( old );;
    return max( 2 * line + fromDIP( 18 ), fromDIP( _ribbonTouch() ? _ribbonTouchTarget : 56 ) );
  }

  WxRect _rowRect( int i, int header, int rowHeight ) {
    final size = getSize();
    return WxRect( _margin, header + i * rowHeight - _scroll,
        max( 0, size.width - 2 * _margin ), rowHeight );
  }

  int _hitTest( WxPoint p ) {
    final art = _provider;
    if (art == null) return -1;
    final dc = WxInfoDC( this );
    final header = _headerHeight( dc, art );
    final rowHeight = _rowHeight( dc, art );
    if (p.y < header || p.x < _margin || p.x >= getSize().width - _margin) return -1;
    final i = (p.y - header + _scroll) ~/ rowHeight;
    return i >= 0 && i < _entries.length ? i : -1;
  }

  // ------------------------------ Events -------------------------------

  void _onPaint( WxPaintEvent evt ) {
    final dc = WxPaintDC( this );
    final art = _provider;
    if (art == null) return;

    final size = getSize();
    final background = art.getColour( WxRibbonArt.pageBackgroundColour );
    dc.setPen( WxPen( background ) );
    dc.setBrush( WxBrush( background ) );
    dc.drawRectangle( 0, 0, size.width, size.height );

    final textColour = art.getColour( WxRibbonArt.tabLabelColour );
    final dimmed = _ribbonAverageColour( textColour, background );

    final header = _headerHeight( dc, art );
    final rowHeight = _rowHeight( dc, art );

    // Entries (clipped, so that they do not draw over the heading)
    dc.setClippingRegion( 0, header, size.width, max( 0, size.height - header ) );
    final font = art.getFont( WxRibbonArt.tabLabelFont );
    for (int i = 0; i < _entries.length; ++i) {
      final rect = _rowRect( i, header, rowHeight );
      if (rect.y + rect.height < header || rect.y > size.height) continue;

      if (i == _hovered) {
        final hover = art.getColour( WxRibbonArt.buttonBarHoverBackgroundColour );
        dc.setPen( WxPen( hover ) );
        dc.setBrush( WxBrush( hover ) );
        dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );
      }

      final entry = _entries[i];
      var x = rect.x + fromDIP( 12 );
      if (entry.icon != null) {
        final icon = _ribbonBitmapForSize( entry.icon!, this, entry.icon!.getDefaultSize() );
        if (_ribbonBitmapReady( dc, icon )) {
          dc.drawBitmap( icon, x, rect.y + (rect.height - icon.getLogicalHeight().round()) ~/ 2 );
        }
        x += entry.icon!.getDefaultSize().width + fromDIP( 12 );
      }

      dc.setFont( _wxControlFont( font ) );
      final lineHeight = dc.getTextExtent( 'Hg' ).y;
      final hasSub = entry.subtitle.isNotEmpty;
      final top = rect.y + (rect.height - (hasSub ? 2 * lineHeight : lineHeight)) ~/ 2;
      dc.setTextForeground( textColour );
      dc.drawText( entry.title, x, top );
      if (hasSub) {
        dc.setTextForeground( dimmed );
        dc.drawText( entry.subtitle, x, top + lineHeight );
      }
    }
    dc.destroyClippingRegion();

    if (_title.isNotEmpty) {
      dc.setFont( _wxControlFont( _titleFont( art ) ) );
      dc.setTextForeground( textColour );
      dc.drawText( _title, _margin, _margin );
    }
  }

  void _onMouseMove( WxMouseEvent evt ) {
    final hit = _hitTest( evt.getPosition() );
    if (hit != _hovered) {
      _hovered = hit;
      refresh();
    }
  }

  void _onMouseLeave( WxMouseEvent evt ) {
    if (_hovered != -1) {
      _hovered = -1;
      refresh();
    }
  }

  void _onMouseWheel( WxMouseEvent evt ) {
    final art = _provider;
    if (art == null) return;
    final dc = WxInfoDC( this );
    final rowHeight = _rowHeight( dc, art );
    final header = _headerHeight( dc, art );
    final limit = max( 0, header + _entries.length * rowHeight + _margin - getSize().height );
    final delta = evt.getWheelDelta();
    final lines = delta == 0 ? 0 : evt.getWheelRotation() ~/ delta;
    _scroll = (_scroll - lines * rowHeight ~/ 2).clamp( 0, limit ).toInt();
    refresh();
  }

  void _onMouseDown( WxMouseEvent evt ) {
    final hit = _hitTest( evt.getPosition() );
    if (hit < 0) return;

    final backstage = _ribbonFindBackstage( this );
    final event = WxRibbonBackstageEvent( wxGetRibbonBackstageListClickedEventType(),
        getId(), backstage, hit, _entries[hit] );
    event.setEventObject( this );
    // Close first: the handler may open a file and destroy windows
    if (closeOnClick) backstage?.hideBackstage();
    processEvent( event );
  }
}
