// ---------------------------------------------------------------------------
// Name:        ribbon_bar.dart
// Name:        src/ribbon/bar.cpp from wxWidgets
// Purpose:     Top-level component of the ribbon-bar-style interface
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// Implementation notes:
// Top-level component of the ribbon-bar-style interface
//
// PORT STATUS: bar.cpp ported except for:
//
// * (Backstage: own design, see [WxRibbonBackstage] and [setBackstage])
// * Keytips (showKeyTips, doBuildKeyTipTargets, ...)
// * Keyboard navigation (onKeyDown, onPageKeyDown, focusPageItem, ...)
// * Accessibility (wxRibbonBarAccessible)
// * getButtonImageList (marked as deprecated in the header)
//
// These parts exist as empty stubs where other methods call them.
//
// ASSUMPTIONS: names of the bind... methods, setFocus(),
// getClientSize(), WxRibbonFlatArtProvider as default.

/// The ribbon bar is the top-level component of a ribbon-style user interface
/// as known from Microsoft Office and many other applications. It replaces the
/// menu bar and the tool bar of a classic application window.
///
/// The ribbon consists of several layers of windows:
///
/// * [WxRibbonBar] shows a row of tabs, one per page, and the active page below
/// * [WxRibbonPage] is one page with a row of panels
/// * [WxRibbonPanel] is a labelled group of related commands
/// * [WxRibbonButtonBar], [WxRibbonToolBar] or [WxRibbonGallery] go into a panel
///   and contain the actual commands. A panel usually contains exactly one of them.
///   Other controls can be put into a panel with a fixed size and a sizer, see
///   [WxRibbonPanel.setFixedClientSize].
///
/// All of these are created with their parent as the first parameter, in the
/// order page, panel, content. After the whole ribbon has been created, call
/// [realize] once, so that the ribbon calculates its layout. Then add the ribbon
/// to the sizer of the frame like any other window.
///
/// When the window gets too narrow for all panels, the ribbon first makes the
/// button bars and tool bars of the panels smaller (e.g. small buttons without a
/// label), then minimises whole panels to a single button. A click on such a
/// button shows the content of the panel in a popup. If even that is not enough,
/// the page gets scroll buttons.
///
/// In touch mode ([WxApp.isTouch]) a narrow window shows at most three tabs at
/// a time. If there are more, a button with one dot per group of tabs appears
/// at the right; it shows the next group. The dot of the current group is
/// larger. The active page stays the same until a tab is tapped.
///
/// The look is determined by an art provider. The default is
/// [WxRibbonFlatArtProvider], [WxRibbonMSOArtProvider] gives a look similar to
/// current versions of Microsoft Office. Both follow light and dark mode.
///
/// The ribbon is a generic control written in wxDart. It looks and behaves the
/// same in wxDart Flutter, wxDart Native and wxDart Web.
///
/// Example usage:
/// ```dart
/// class MyFrame extends WxFrame {
///   MyFrame() : super( null, -1, "Ribbon", size: WxSize( 900, 500 ) )
///   {
///     final ribbon = WxRibbonBar( this );
///
///     final home = WxRibbonPage( ribbon, label: "Home" );
///     final filePanel = WxRibbonPanel( home, label: "File" );
///     final fileTools = WxRibbonToolBar( filePanel );
///     fileTools.addTool( idNew, newBundle, helpString: "New document" );
///     fileTools.addTool( idOpen, openBundle, helpString: "Open document" );
///
///     final shapesPanel = WxRibbonPanel( home, label: "Shapes" );
///     final shapes = WxRibbonButtonBar( shapesPanel );
///     shapes.addButton( idCircle, "Circle", circleBundle );
///     shapes.addButton( idSquare, "Square", squareBundle );
///
///     // calculate the layout once everything has been added
///     ribbon.realize();
///
///     final sizer = WxBoxSizer( wxVERTICAL );
///     sizer.add( ribbon, flag: wxEXPAND );
///     sizer.add( WxPanel( this, -1 ), proportion: 1, flag: wxEXPAND );
///     setSizer( sizer );
///
///     // events from the ribbon reach the frame, like menu events
///     bindRibbonToolBarClickedEvent( (event) => onNew(), idNew );
///     bindRibbonButtonBarClickedEvent( (event) => onCircle(), idCircle );
///   }
/// }
/// ```
///
/// Pages
/// * [getPageCount]
/// * [getPage]
/// * [getPageById]
/// * [getPageNumber]
/// * [setActivePage]
/// * [setActivePageObject]
/// * [getActivePage]
/// * [showPage]
/// * [hidePage]
/// * [isPageShown]
/// * [addPageHighlight]
/// * [removePageHighlight]
/// * [isPageHighlighted]
/// * [deletePage]
/// * [clearPages]
///
/// Showing and hiding the panels
/// * [showPanels]
/// * [showPanelsMode]
/// * [hidePanels]
/// * [arePanelsShown]
/// * [getDisplayMode]
///
/// Layout and appearance
/// * [realize]
/// * [setArtProvider]
/// * [setTabCtrlMargins]
/// * [setWindowStyleFlag]
///
/// # Styles
///
/// The style is passed as `style` in the constructor and is a combination of
/// these flags:
///
/// | constant | meaning |
/// | -------- | -------- |
/// | WxRibbonBarOption.showPageLabels | Show the labels of the pages in the tabs |
/// | WxRibbonBarOption.showPageIcons | Show the icons of the pages in the tabs |
/// | WxRibbonBarOption.flowHorizontal | Panels are placed next to each other (default) |
/// | WxRibbonBarOption.flowVertical | Panels are placed below each other |
/// | WxRibbonBarOption.showPanelExtButtons | Show the extension buttons of panels that have one |
/// | WxRibbonBarOption.showPanelMinimiseButtons | Show minimise buttons on the panels |
/// | WxRibbonBarOption.alwaysShowTabs | Show the tabs even if there is only one page |
/// | WxRibbonBarOption.showToggleButton | Show a button that pins or minimises the panels |
/// | WxRibbonBarOption.showHelpButton | Show a help button |
/// | WxRibbonBarOption.defaultStyle | showPageLabels, showPanelExtButtons, showToggleButton and showHelpButton |
/// | WxRibbonBarOption.foldbarStyle | flowVertical, showPageIcons, showPanelExtButtons and showPanelMinimiseButtons |
///
/// # Events emitted
///
/// All ribbon events are command events: they are sent to the parent windows
/// as well and can therefore be bound in the frame.
///
/// [RibbonBarPageChanging](/wxdart/wxGetRibbonBarPageChangingEventType.html) event gets sent before the user changes the page, can be vetoed. |
/// | ----------------- |
/// | void bindRibbonBarPageChangingEvent( void function( [WxRibbonBarEvent] event ), int id ) |
/// | void unbindRibbonBarPageChangingEvent( int id ) |
///
/// [RibbonBarPageChanged](/wxdart/wxGetRibbonBarPageChangedEventType.html) event gets sent after the user has changed the page. |
/// | ----------------- |
/// | void bindRibbonBarPageChangedEvent( void function( [WxRibbonBarEvent] event ), int id ) |
/// | void unbindRibbonBarPageChangedEvent( int id ) |
///
/// [RibbonBarTabLeftDClick](/wxdart/wxGetRibbonBarTabLeftDClickEventType.html) event gets sent when a tab is double clicked. |
/// | ----------------- |
/// | void bindRibbonBarTabLeftDClickEvent( void function( [WxRibbonBarEvent] event ), int id ) |
/// | void unbindRibbonBarTabLeftDClickEvent( int id ) |
///
/// [RibbonBarTabMiddleDown](/wxdart/wxGetRibbonBarTabMiddleDownEventType.html) and
/// [RibbonBarTabMiddleUp](/wxdart/wxGetRibbonBarTabMiddleUpEventType.html) events get sent when the middle mouse button is pressed or released over a tab. |
/// | ----------------- |
/// | void bindRibbonBarTabMiddleDownEvent( void function( [WxRibbonBarEvent] event ), int id ) |
/// | void bindRibbonBarTabMiddleUpEvent( void function( [WxRibbonBarEvent] event ), int id ) |
///
/// [RibbonBarTabRightDown](/wxdart/wxGetRibbonBarTabRightDownEventType.html) and
/// [RibbonBarTabRightUp](/wxdart/wxGetRibbonBarTabRightUpEventType.html) events get sent when the right mouse button is pressed or released over a tab. |
/// | ----------------- |
/// | void bindRibbonBarTabRightDownEvent( void function( [WxRibbonBarEvent] event ), int id ) |
/// | void bindRibbonBarTabRightUpEvent( void function( [WxRibbonBarEvent] event ), int id ) |
///
/// [RibbonBarToggled](/wxdart/wxGetRibbonBarToggledEventType.html) event gets sent when the toggle button has pinned or minimised the panels. |
/// | ----------------- |
/// | void bindRibbonBarToggledEvent( void function( [WxRibbonBarEvent] event ), int id ) |
/// | void unbindRibbonBarToggledEvent( int id ) |
///
/// [RibbonBarHelpClick](/wxdart/wxGetRibbonBarHelpClickEventType.html) event gets sent when the help button has been clicked. |
/// | ----------------- |
/// | void bindRibbonBarHelpClickEvent( void function( [WxRibbonBarEvent] event ), int id ) |
/// | void unbindRibbonBarHelpClickEvent( int id ) |
class WxRibbonBar extends WxRibbonControl {
  /// Creates the ribbon bar as a child of [parent], usually a [WxFrame].
  ///
  /// [style] is a combination of [WxRibbonBarOption] flags.
  WxRibbonBar( WxWindow parent,
      { int id = wxID_ANY, WxPoint? pos, WxSize? size,
        int style = WxRibbonBarOption.defaultStyle } )
      : super( parent, id, pos: pos, size: size, style: wxBORDER_NONE | wxWANTS_CHARS )
  {
    _commonInit( style );
    _bindEvents();
  }

  void _commonInit( int style ) {

    _flags = style;
    _tabMarginLeft = 50;
    _tabMarginRight = 20;
    if ((_flags & WxRibbonBarOption.showToggleButton) != 0) {
      _tabMarginRight += 20;
    }
    if ((_flags & WxRibbonBarOption.showHelpButton) != 0) {
      _tabMarginRight += 20;
    }
    _tabHeight = 20;   // first estimate

    if (_art == null) {
      // C++: wxRibbonDefaultArtProvider (platform dependent)
      setArtProvider( WxRibbonFlatArtProvider() );
    }

    // Backstage and keytips initialisation: deferred
  }

  // The names of the bind... methods are assumed and may need to be adjusted.
  void _bindEvents() {
    bindPaintEvent( _onPaint );
    bindSizeEvent( _onSize );
    bindMotionEvent( _onMouseMove );
    bindLeaveWindowEvent( _onMouseLeave );
    bindLeftDownEvent( _onMouseLeftDown );
    bindLeftUpEvent( _onMouseLeftUp );
    bindMiddleDownEvent( _onMouseMiddleDown );
    bindMiddleUpEvent( _onMouseMiddleUp );
    bindRightDownEvent( _onMouseRightDown );
    bindRightUpEvent( _onMouseRightUp );
    bindLeftDClickEvent( _onMouseDoubleClick );
    bindKillFocusEvent( _onKillFocus );
    bindDPIChangedEvent( _onDPIChanged );
    bindSysColourChangedEvent( _onSysColourChanged );
  }

  // ------------------------------ State --------------------------------

  final WxRibbonPageTabInfoArray _pages = [];

  WxRect _tabScrollLeftButtonRect = WxRect( 0, 0, 0, 0 );
  WxRect _tabScrollRightButtonRect = WxRect( 0, 0, 0, 0 );
  WxRect _toggleButtonRect = WxRect( 0, 0, 0, 0 );
  WxRect _helpButtonRect = WxRect( 0, 0, 0, 0 );

  int _flags = 0;
  int _tabsTotalWidthIdeal = 0;
  int _tabsTotalWidthMinimum = 0;
  int _tabMarginLeft = 0;
  int _tabMarginRight = 0;
  int _tabHeight = 0;
  int _tabScrollAmount = 0;
  int _currentPage = wxNOT_FOUND;
  int _currentHoveredPage = wxNOT_FOUND;
  int _tabScrollLeftButtonState = 0;
  int _tabScrollRightButtonState = 0;
  bool _tabScrollButtonsShown = false;

  // Groups of tabs in touch mode, see _layoutTabGroups()
  WxRect _tabGroupButtonRect = WxRect( 0, 0, 0, 0 );
  int _tabGroupCount = 1;
  int _tabGroup = 0;
  bool _tabGroupOfActivePage = true;
  bool _tabGroupButtonHovered = false;

  bool _arePanelsShown = true;
  bool _barHovered = false;
  bool _toggleButtonHovered = false;
  bool _helpButtonHovered = false;
  WxRibbonDisplayMode _ribbonState = WxRibbonDisplayMode.pinned;

  // Backstage
  WxRibbonBackstage? _backstage;
  String _backstageLabel = 'File';
  WxRect _backstageTabRect = WxRect( 0, 0, 0, 0 );
  bool _backstageHovered = false;

  // ----------------------- Helpers for WxRect (wx semantics) ----------------

  static bool _contains( WxRect r, int x, int y ) =>
      x >= r.x && y >= r.y && x < r.x + r.width && y < r.y + r.height;

  /// wxRect::GetRight() is x + width - 1
  static int _right( WxRect r ) => r.x + r.width - 1;

  static WxRect _withWidth( WxRect r, int width ) =>
      WxRect( r.x, r.y, width, r.height );

  /// The space left of the tabs: the margin, or the backstage tab and a small gap
  int get _marginLeft => _backstage == null
      ? _tabMarginLeft : _backstageTabRect.width + _art!.getMetric( WxRibbonArt.tabSeparationSize ) + 8;

  // --------------------------- Stubs (later) -----------------------------

  /// Hides the key tips of the keyboard access mode. Key tips are not
  /// implemented in wxDart yet, so this does nothing.
  void hideKeyTips() {}
  void _clearPageFocus() {}

  // --------------------------- Adding pages --------------------------

  /// Called by [WxRibbonPage] (C++: protected, friend)
  void _addPage( WxRibbonPage page ) {
    final info = WxRibbonPageTabInfo();
    info.page = page;
    info.active = false;
    info.hovered = false;
    info.highlight = false;
    info.shown = true;
    // info.rect is intentionally left untouched

    String label = '';
    if ((_flags & WxRibbonBarOption.showPageLabels) != 0) {
      label = page.getLabel();
    }
    WxBitmap? icon;
    if ((_flags & WxRibbonBarOption.showPageIcons) != 0) {
      icon = page.getIcon();
    }

    final dc = WxInfoDC( this );
    final w = _art!.getBarTabWidth( dc, this, label, icon );
    dc.dispose();
    info.idealWidth = w.ideal;
    info.smallBeginNeedSeparatorWidth = w.smallBeginNeedSeparator;
    info.smallMustHaveSeparatorWidth = w.smallMustHaveSeparator;
    info.minimumWidth = w.minimum;

    if (_pages.isEmpty) {
      _tabsTotalWidthIdeal = info.idealWidth;
      _tabsTotalWidthMinimum = info.minimumWidth;
    } else {
      final sep = _art!.getMetric( WxRibbonArt.tabSeparationSize );
      _tabsTotalWidthIdeal += sep + info.idealWidth;
      _tabsTotalWidthMinimum += sep + info.minimumWidth;
    }
    _pages.add( info );

    page.hide();   // most likely case: the new page is not active
    page.setArtProvider( _art! );

    // The page (and its panels) lie within the ribbon bar, so the bar gets
    // no leave event when the mouse moves from a tab down to the page. The
    // tab would stay hovered. Entering the page is therefore treated like
    // leaving the bar.
    page.bindEnterWindowEvent( (WxMouseEvent evt) {
      _onMouseLeave( evt );
      evt.skip();
    } );

    if (_pages.length == 1) {
      setActivePage( 0 );
    }
  }

  /// Closes the popup of a minimised panel of the active page, if one is open.
  ///
  /// Returns true if a popup was closed.
  bool dismissExpandedPanel() {
    if (_currentPage == wxNOT_FOUND) return false;
    return _pages[_currentPage].page!.dismissExpandedPanel();
  }

  // ----------------------------- Showing panels ----------------------------

  /// Shows or hides the panels below the tabs.
  ///
  /// * [WxRibbonDisplayMode.pinned]: the panels are always shown
  /// * [WxRibbonDisplayMode.minimized]: only the tabs are shown
  /// * [WxRibbonDisplayMode.expanded]: the panels are shown until the user
  ///   clicks elsewhere, as after a click on a tab in minimized mode
  void showPanelsMode( WxRibbonDisplayMode mode ) {
    switch (mode) {
      case WxRibbonDisplayMode.pinned:
      case WxRibbonDisplayMode.expanded:
        _arePanelsShown = true;
        break;
      case WxRibbonDisplayMode.minimized:
        _arePanelsShown = false;
        _clearPageFocus();
        break;
    }
    setMinSize( WxSize( getSize().width, doGetBestSize().height ) );
    realize();
    getParent()!.layout();
    _ribbonState = mode;
  }

  /// Shows the panels ([WxRibbonDisplayMode.pinned]) or hides them
  /// ([WxRibbonDisplayMode.minimized]), so that only the tabs are visible.
  void showPanels( [ bool show = true ] ) {
    showPanelsMode( show ? WxRibbonDisplayMode.pinned : WxRibbonDisplayMode.minimized );
  }

  /// Returns true if the panels are shown, false if only the tabs are visible
  bool arePanelsShown() => _arePanelsShown;
  /// Returns the current display mode, see [showPanelsMode]
  WxRibbonDisplayMode getDisplayMode() => _ribbonState;

  // ------------------------------ Window style ----------------------------

  /// Changes the [WxRibbonBarOption] flags. Call [realize] afterwards.
  @override
  void setWindowStyleFlag( int style ) {
    _flags = style;
    _art?.flags = style;
    // TODO: reset the focus on buttons that are no longer shown (keyboard navigation)
  }

  /// Returns the [WxRibbonBarOption] flags
  @override
  int getWindowStyleFlag() => _flags;

  // -------------------------------- Realize -------------------------------

  /// Calculates the layout of all pages, panels and their content.
  ///
  /// Call this once after the ribbon has been created completely, and again
  /// after pages, panels or tools have been added or removed, or the art
  /// provider has been changed.
  @override
  bool realize() {
    hideKeyTips();
    _realizeTouchMode();

    bool status = true;
    final dcTemp = WxInfoDC( this );
    final sep = _art!.getMetric( WxRibbonArt.tabSeparationSize );

    bool firstVisible = true;
    for (final info in _pages) {
      if (!info.shown) continue;

      _repositionPage( info.page! );
      if (!info.page!.realize()) {
        status = false;
      }

      String label = '';
      if ((_flags & WxRibbonBarOption.showPageLabels) != 0) {
        label = info.page!.getLabel();
      }
      WxBitmap? icon;
      if ((_flags & WxRibbonBarOption.showPageIcons) != 0) {
        icon = info.page!.getIcon();
      }

      final w = _art!.getBarTabWidth( dcTemp, this, label, icon );
      info.idealWidth = w.ideal;
      info.smallBeginNeedSeparatorWidth = w.smallBeginNeedSeparator;
      info.smallMustHaveSeparatorWidth = w.smallMustHaveSeparator;
      info.minimumWidth = w.minimum;

      if (firstVisible) {
        firstVisible = false;
        _tabsTotalWidthIdeal = info.idealWidth;
        _tabsTotalWidthMinimum = info.minimumWidth;
      } else {
        _tabsTotalWidthIdeal += sep + info.idealWidth;
        _tabsTotalWidthMinimum += sep + info.minimumWidth;
      }
    }

    _tabHeight = _art!.getTabCtrlHeight( dcTemp, this, _pages );
    dcTemp.dispose();
    _updateBackstageTab();

    _recalculateMinSize();
    recalculateTabSizes();
    refresh();

    return status;
  }

  // ------------------------------ Mouse hover ------------------------------

  void _onMouseMove( WxMouseEvent evt ) {
    final x = evt.getX();
    final y = evt.getY();

    int hoveredPage = wxNOT_FOUND;
    bool refreshTabs = false;

    if (y < _tabHeight) {
      // The mouse is probably still over the same tab
      if (_currentHoveredPage != wxNOT_FOUND &&
          _contains( _pages[_currentHoveredPage].rect, x, y )) {
        hoveredPage = _currentHoveredPage;

        // For scrollable tabs part of the tab rectangle is not valid
        if (_tabScrollButtonsShown) {
          if (x >= _tabScrollRightButtonRect.x || x < _right( _tabScrollLeftButtonRect )) {
            hoveredPage = wxNOT_FOUND;
          }
        }
      } else {
        hoveredPage = _hitTestTabs( evt.getPosition() );
      }
    }

    if (hoveredPage != _currentHoveredPage) {
      if (_currentHoveredPage != wxNOT_FOUND) {
        _pages[_currentHoveredPage].hovered = false;
      }
      _currentHoveredPage = hoveredPage;
      if (_currentHoveredPage != wxNOT_FOUND) {
        _pages[_currentHoveredPage].hovered = true;
      }
      refreshTabs = true;
    }

    if (_backstage != null) {
      final overBackstage = _contains( _backstageTabRect, x, y );
      if (overBackstage != _backstageHovered) {
        _backstageHovered = overBackstage;
        refreshTabs = true;
      }
    }

    final overGroupButton = _contains( _tabGroupButtonRect, x, y );
    if (overGroupButton != _tabGroupButtonHovered) {
      _tabGroupButtonHovered = overGroupButton;
      refreshTabs = true;
    }

    if (_tabScrollButtonsShown) {
      const hovered = WxRibbonScrollButtonStyle.hovered;

      if (_contains( _tabScrollLeftButtonRect, x, y )) {
        if ((_tabScrollLeftButtonState & hovered) != hovered) {
          _tabScrollLeftButtonState |= hovered;
          refreshTabs = true;
        }
      } else if ((_tabScrollLeftButtonState & hovered) != 0) {
        _tabScrollLeftButtonState &= ~hovered;
        refreshTabs = true;
      }

      if (_contains( _tabScrollRightButtonRect, x, y )) {
        if ((_tabScrollRightButtonState & hovered) != hovered) {
          _tabScrollRightButtonState |= hovered;
          refreshTabs = true;
        }
      } else if ((_tabScrollRightButtonState & hovered) != 0) {
        _tabScrollRightButtonState &= ~hovered;
        refreshTabs = true;
      }
    }

    if (refreshTabs) {
      _refreshTabBar();
    }

    if ((_flags & WxRibbonBarOption.showToggleButton) != 0) {
      _toggleButtonHovered = _hitTestRibbonButton(
          _toggleButtonRect, evt.getPosition(), _toggleButtonHovered );
    }
    if ((_flags & WxRibbonBarOption.showHelpButton) != 0) {
      _helpButtonHovered = _hitTestRibbonButton(
          _helpButtonRect, evt.getPosition(), _helpButtonHovered );
    }
  }

  void _onMouseLeave( WxMouseEvent evt ) {
    // The bar is usually at the top edge of the window; the mouse can leave the window
    // quickly and leave a tab in the hover state.
    const hovered = WxRibbonScrollButtonStyle.hovered;
    bool refreshTabs = false;

    if (_backstageHovered) {
      _backstageHovered = false;
      refreshTabs = true;
    }
    if (_tabGroupButtonHovered) {
      _tabGroupButtonHovered = false;
      refreshTabs = true;
    }
    if (_currentHoveredPage != wxNOT_FOUND) {
      _pages[_currentHoveredPage].hovered = false;
      _currentHoveredPage = wxNOT_FOUND;
      refreshTabs = true;
    }
    if ((_tabScrollLeftButtonState & hovered) != 0) {
      _tabScrollLeftButtonState &= ~hovered;
      refreshTabs = true;
    }
    if ((_tabScrollRightButtonState & hovered) != 0) {
      _tabScrollRightButtonState &= ~hovered;
      refreshTabs = true;
    }
    if (refreshTabs) {
      _refreshTabBar();
    }

    if (_toggleButtonHovered) {
      _barHovered = false;
      _toggleButtonHovered = false;
      refresh();
    }
    if (_helpButtonHovered) {
      _helpButtonHovered = false;
      _barHovered = false;
      refresh();
    }
  }

  // ----------------------------- Page management -------------------------

  /// Returns the page with the index [n] or null
  WxRibbonPage? getPage( int n ) {
    if (n < 0 || n >= _pages.length) return null;
    return _pages[n].page;
  }

  /// Returns the page with the window [id] or null
  WxRibbonPage? getPageById( int id ) {
    for (final info in _pages) {
      if (info.page!.getId() == id) return info.page;
    }
    return null;
  }

  /// Returns the number of pages
  int getPageCount() => _pages.length;

  /// Returns true if the tab of the page with the index [page] is shown
  bool isPageShown( int page ) {
    if (page < 0 || page >= _pages.length) return false;
    return _pages[page].shown;
  }

  /// Shows or hides the tab of the page with the index [page]. Hidden pages
  /// can be used for contextual tabs. Call [realize] afterwards.
  void showPage( int page, [ bool show = true ] ) {
    if (page < 0 || page >= _pages.length) return;
    _pages[page].shown = show;
    hideKeyTips();
    if (!show && page == _currentPage) {
      _clearPageFocus();
    }
  }

  /// Hides the tab of the page with the index [page], see [showPage]
  void hidePage( int page ) => showPage( page, false );

  /// Returns true if the tab of the page with the index [page] is highlighted
  bool isPageHighlighted( int page ) {
    if (page < 0 || page >= _pages.length) return false;
    return _pages[page].highlight;
  }

  /// Highlights the tab of the page with the index [page], e.g. to point
  /// the user to a contextual page
  void addPageHighlight( int page, [ bool highlight = true ] ) {
    if (page < 0 || page >= _pages.length) return;
    _pages[page].highlight = highlight;
  }

  /// Removes the highlight of the tab of the page with the index [page]
  void removePageHighlight( int page ) => addPageHighlight( page, false );

  /// Deletes the page with the index [n] and its panels. If it was the
  /// active page, a neighbouring page becomes active.
  void deletePage( int n ) {
    if (n < 0 || n >= _pages.length) return;

    hideKeyTips();
    if (n == _currentPage) {
      _clearPageFocus();
    }

    final page = _pages[n].page!;
    // TODO: In C++ the page is destroyed deferred (ScheduleForDestruction),
    // because deletePage can be called from an event handler and
    // methods of the page still run afterwards. Use the corresponding wxDart counterpart.
    page.destroy();
    _pages.removeAt( n );

    if (_currentPage == n) {
      _currentPage = wxNOT_FOUND;
      if (_pages.isNotEmpty) {
        setActivePage( n < _pages.length - 1 ? n : _pages.length - 1 );
      }
    } else if (_currentPage > n) {
      _currentPage--;
    }

    // If the hovered page was the deleted one, there is none anymore...
    if (_currentHoveredPage == n) {
      _currentHoveredPage = wxNOT_FOUND;
    }
    // ...otherwise the pages behind it have moved down by one.
    else if (_currentHoveredPage > n) {
      _currentHoveredPage--;
    }
  }

  /// Deletes all pages
  void clearPages() {
    _clearPageFocus();
    for (final info in _pages) {
      info.page!.destroy();   // see TODO in deletePage
    }
    _pages.clear();
    realize();
    _currentPage = wxNOT_FOUND;
    _currentHoveredPage = wxNOT_FOUND;
    refresh();
  }

  /// Makes the page with the index [page] the active one. No events are sent.
  ///
  /// Returns false if there is no such page.
  bool setActivePage( int page ) {
    if (_currentPage == page) {
      return true;
    }
    if (page < 0 || page >= _pages.length) {
      return false;
    }

    _clearPageFocus();

    if (_currentPage != wxNOT_FOUND) {
      _pages[_currentPage].active = false;
      _pages[_currentPage].page!.hide();
    }

    _currentPage = page;
    _pages[page].active = true;
    _pages[page].shown = true;

    final wnd = _pages[page].page!;
    _repositionPage( wnd );
    wnd.layout();
    wnd.show();

    // Show the group of tabs with the active one
    _tabGroupOfActivePage = true;
    if (_tabGroupCount > 1) recalculateTabSizes();

    refresh();
    return true;
  }

  /// Makes [page] the active page. No events are sent.
  ///
  /// Returns false if [page] is not a page of this ribbon.
  bool setActivePageObject( WxRibbonPage page ) {
    for (int i = 0; i < _pages.length; ++i) {
      if (identical( _pages[i].page, page )) {
        return setActivePage( i );
      }
    }
    return false;
  }

  /// Returns the index of [page] or wxNOT_FOUND
  int getPageNumber( WxRibbonPage page ) {
    for (int i = 0; i < _pages.length; ++i) {
      if (identical( _pages[i].page, page )) return i;
    }
    return wxNOT_FOUND;
  }

  /// Returns the index of the active page (not the page itself) or wxNOT_FOUND
  int getActivePage() => _currentPage;

  /// Sets the space left and right of the tabs in pixels. The default
  /// leaves room for the toggle and help buttons on the right.
  void setTabCtrlMargins( int left, int right ) {
    _tabMarginLeft = left;
    _tabMarginRight = right;
    recalculateTabSizes();
  }

  // ------------------------- Calculating tab sizes -------------------------

  /// Calculates the positions and widths of the tabs. Called by the ribbon
  /// itself when its size changes.
  void recalculateTabSizes() {
    final numtabs = _pages.length;
    if (numtabs == 0) return;
    if (_ribbonTouch() && _layoutTabGroups()) return;
    // All tabs are shown, e.g. after a phone was turned to landscape. Turned
    // back, it shows the group with the active tab.
    _tabGroupCount = 1;
    _tabGroup = 0;
    _tabGroupOfActivePage = true;
    _tabGroupButtonRect = WxRect( 0, 0, 0, 0 );

    int width = getSize().width - _marginLeft - _tabMarginRight;
    final tabsep = _art!.getMetric( WxRibbonArt.tabSeparationSize );
    int x = _marginLeft;
    const int y = 0;

    if (width >= _tabsTotalWidthIdeal) {
      // Simple case: everything in ideal width
      for (final info in _pages) {
        if (!info.shown) continue;
        info.rect = WxRect( x, y, info.idealWidth, _tabHeight );
        x += info.idealWidth + tabsep;
      }
      _tabScrollButtonsShown = false;
      _tabScrollLeftButtonRect = _withWidth( _tabScrollLeftButtonRect, 0 );
      _tabScrollRightButtonRect = _withWidth( _tabScrollRightButtonRect, 0 );
    }
    else if (width < _tabsTotalWidthMinimum) {
      // Simple case: everything in minimum width, with scroll buttons
      for (final info in _pages) {
        if (!info.shown) continue;
        info.rect = WxRect( x, y, info.minimumWidth, _tabHeight );
        x += info.minimumWidth + tabsep;
      }

      if (!_tabScrollButtonsShown) {
        _tabScrollLeftButtonState = WxRibbonScrollButtonStyle.normal;
        _tabScrollRightButtonState = WxRibbonScrollButtonStyle.normal;
        _tabScrollButtonsShown = true;
      }

      {
        final tempDc = WxInfoDC( this );

        // Attention: as in the original, the old width of the right button is still used here
        int rightButtonPos = getClientSize().width - _tabMarginRight - _tabScrollRightButtonRect.width;
        if (rightButtonPos < _marginLeft) {
          rightButtonPos = _marginLeft;
        }

        final leftWidth = _art!.getScrollButtonMinimumSize( tempDc, this,
            WxRibbonScrollButtonStyle.left | WxRibbonScrollButtonStyle.normal |
            WxRibbonScrollButtonStyle.forTabs ).width;
        _tabScrollLeftButtonRect = WxRect( _marginLeft, 0, leftWidth, _tabHeight );

        final rightWidth = _art!.getScrollButtonMinimumSize( tempDc, this,
            WxRibbonScrollButtonStyle.right | WxRibbonScrollButtonStyle.normal |
            WxRibbonScrollButtonStyle.forTabs ).width;
        _tabScrollRightButtonRect = WxRect( rightButtonPos, 0, rightWidth, _tabHeight );
        tempDc.dispose();
      }

      if (_tabScrollAmount == 0) {
        _tabScrollLeftButtonRect = _withWidth( _tabScrollLeftButtonRect, 0 );
      }
      else if (_tabScrollAmount + width >= _tabsTotalWidthMinimum) {
        _tabScrollAmount = _tabsTotalWidthMinimum - width;
        final r = _tabScrollRightButtonRect;
        _tabScrollRightButtonRect = WxRect( r.x + r.width, r.y, 0, r.height );
      }

      for (final info in _pages) {
        if (!info.shown) continue;
        final r = info.rect;
        info.rect = WxRect( r.x - _tabScrollAmount, r.y, r.width, r.height );
      }
    }
    else {
      _tabScrollButtonsShown = false;
      _tabScrollLeftButtonRect = _withWidth( _tabScrollLeftButtonRect, 0 );
      _tabScrollRightButtonRect = _withWidth( _tabScrollRightButtonRect, 0 );

      // Complex case: minimum <= width < ideal
      //
      // Strategy:
      // 1) Shrink all tabs evenly from ideal to small_must_have_separator
      // 2) Shrink the largest tab by 1 pixel at a time until all are equally wide (or minimal)
      // 3) Shrink all tabs evenly to their minimum width

      const int intMax = 0x7fffffff;
      int smallestTabWidth = intMax;
      int totalSmallWidth = tabsep * (numtabs - 1);

      for (final info in _pages) {
        if (!info.shown) continue;
        if (info.smallMustHaveSeparatorWidth < smallestTabWidth) {
          smallestTabWidth = info.smallMustHaveSeparatorWidth;
        }
        totalSmallWidth += info.smallMustHaveSeparatorWidth;
      }

      if (width >= totalSmallWidth) {
        // (1)
        int totalDelta = _tabsTotalWidthIdeal - totalSmallWidth;
        totalSmallWidth -= tabsep * (numtabs - 1);
        width -= tabsep * (numtabs - 1);

        for (final info in _pages) {
          if (!info.shown) continue;

          final delta = info.idealWidth - info.smallMustHaveSeparatorWidth;
          int w = info.smallMustHaveSeparatorWidth;
          if (totalDelta != 0) {
            w += delta * (width - totalSmallWidth) ~/ totalDelta;
          }
          info.rect = WxRect( x, y, w, _tabHeight );

          x += w + tabsep;
          totalDelta -= delta;
          totalSmallWidth -= info.smallMustHaveSeparatorWidth;
          width -= w;
        }
      }
      else {
        totalSmallWidth = tabsep * (numtabs - 1);
        for (final info in _pages) {
          if (!info.shown) continue;
          if (info.minimumWidth < smallestTabWidth) {
            totalSmallWidth += smallestTabWidth;
          } else {
            totalSmallWidth += info.minimumWidth;
          }
        }

        if (width >= totalSmallWidth) {
          // (2) The pages are sorted ascending by small_must_have_separator_width
          // (all pages, also hidden ones, as in the original).
          final order = List<int>.generate( numtabs, (i) => i );
          order.sort( (a, b) => _pages[a].smallMustHaveSeparatorWidth
              .compareTo( _pages[b].smallMustHaveSeparatorWidth ) );

          final newWidth = List<int>.filled( numtabs, 0 );
          width -= tabsep * (numtabs - 1);

          for (int i = 0; i < numtabs; ++i) {
            final index = order[i];
            final info = _pages[index];
            if (!info.shown) continue;

            if (info.smallMustHaveSeparatorWidth * (numtabs - i) <= width) {
              newWidth[index] = info.smallMustHaveSeparatorWidth;
            } else {
              newWidth[index] = width ~/ (numtabs - i);
            }
            width -= newWidth[index];
          }

          for (int i = 0; i < numtabs; ++i) {
            final info = _pages[i];
            if (!info.shown) continue;
            info.rect = WxRect( x, y, newWidth[i], _tabHeight );
            x += newWidth[i] + tabsep;
          }
        }
        else {
          // (3)
          totalSmallWidth = (smallestTabWidth + tabsep) * numtabs - tabsep;
          int totalDelta = totalSmallWidth - _tabsTotalWidthMinimum;
          totalSmallWidth = _tabsTotalWidthMinimum - tabsep * (numtabs - 1);
          width -= tabsep * (numtabs - 1);

          for (final info in _pages) {
            if (!info.shown) continue;

            final delta = smallestTabWidth - info.minimumWidth;
            int w = info.minimumWidth;
            if (totalDelta != 0) {
              w += delta * (width - totalSmallWidth) ~/ totalDelta;
            }
            info.rect = WxRect( x, y, w, _tabHeight );

            x += w + tabsep;
            totalDelta -= delta;
            totalSmallWidth -= info.minimumWidth;
            width -= w;
          }
        }
      }
    }
  }

  // ---------------------------- Groups of tabs -----------------------------

  /// The most tabs shown at a time on a narrow touch screen
  static const int _maxTabsInGroup = 3;

  /// Touch windows narrower than this (in DIPs) always show groups of tabs
  static const int _narrowWidth = 600;

  /// wxDart addition: the tabs of a narrow window in touch mode, in groups of
  /// at most [_maxTabsInGroup], fewer if their labels would be cut off. The
  /// tabs of the other groups get an empty rectangle. Returns false if all
  /// tabs can be shown as usual.
  bool _layoutTabGroups() {
    final tabs = [ for (final info in _pages) if (info.shown) info ];
    if (tabs.isEmpty) return false;

    final size = getSize();
    final bar = WxRect( 0, 0, size.width, size.height );
    final sep = _art!.getMetric( WxRibbonArt.tabSeparationSize );

    // The buttons at the right are larger than the margin in touch mode
    int right = size.width;
    if ((_flags & WxRibbonBarOption.showToggleButton) != 0) {
      final r = _art!.getBarToggleButtonArea( bar );
      if (r.width > 0) right = min( right, r.x );
    }
    if ((_flags & WxRibbonBarOption.showHelpButton) != 0) {
      final r = _art!.getRibbonHelpButtonArea( bar );
      if (r.width > 0) right = min( right, r.x );
    }

    int ideal = sep * (tabs.length - 1);
    for (final info in tabs) {
      ideal += info.idealWidth;
    }
    final narrow = size.width < fromDIP( _narrowWidth );
    if (ideal <= right - _marginLeft && !(narrow && tabs.length > _maxTabsInGroup)) {
      return false;
    }

    final buttonWidth = fromDIP( _ribbonTouchTarget );
    final available = max( 0, right - _marginLeft - buttonWidth );

    // At this width a label is not cut off yet
    final List<List<WxRibbonPageTabInfo>> groups = [];
    int used = 0;
    for (final info in tabs) {
      final width = info.smallMustHaveSeparatorWidth;
      if (groups.isEmpty || groups.last.length == _maxTabsInGroup || used + sep + width > available) {
        groups.add( [ info ] );
        used = width;
      } else {
        groups.last.add( info );
        used += sep + width;
      }
    }

    _tabGroupCount = groups.length;
    if (_tabGroupOfActivePage) {
      final group = groups.indexWhere( (g) => g.any( (info) => info.active ) );
      if (group >= 0) _tabGroup = group;
      _tabGroupOfActivePage = false;
    }
    _tabGroup = min( _tabGroup, _tabGroupCount - 1 );
    _tabGroupButtonRect = _tabGroupCount == 1 ? WxRect( 0, 0, 0, 0 )
        : WxRect( right - buttonWidth, 0, buttonWidth, _tabHeight );

    // No scroll buttons
    _tabScrollButtonsShown = false;
    _tabScrollAmount = 0;
    _tabScrollLeftButtonRect = _withWidth( _tabScrollLeftButtonRect, 0 );
    _tabScrollRightButtonRect = _withWidth( _tabScrollRightButtonRect, 0 );

    for (final info in _pages) {
      info.rect = WxRect( 0, 0, 0, 0 );
    }
    final group = groups[_tabGroup];
    int spare = available - sep * (group.length - 1);
    for (final info in group) {
      spare -= info.smallMustHaveSeparatorWidth;
    }
    int x = _marginLeft;
    for (int i = 0; i < group.length; ++i) {
      final info = group[i];
      final small = info.smallMustHaveSeparatorWidth;
      final extra = max( 0, min( info.idealWidth - small, spare ~/ (group.length - i) ) );
      spare -= extra;
      final width = min( small + extra, available );
      info.rect = WxRect( x, 0, width, _tabHeight );
      x += width + sep;
    }
    return true;
  }

  /// Shows the next group of tabs, after the last one the first
  void _showNextTabGroup() {
    if (_currentHoveredPage != wxNOT_FOUND) {
      _pages[_currentHoveredPage].hovered = false;
      _currentHoveredPage = wxNOT_FOUND;
    }
    _tabGroup = (_tabGroup + 1) % _tabGroupCount;
    recalculateTabSizes();
    _refreshTabBar();
  }

  // ------------------------------ Art provider ----------------------------

  /// Sets the art provider that draws the ribbon, e.g. [WxRibbonFlatArtProvider]
  /// or [WxRibbonMSOArtProvider]. It is passed on to all pages and panels.
  ///
  /// Call [realize] afterwards, since the sizes can change.
  @override
  void setArtProvider( WxRibbonArtProvider art ) {
    if (identical( art, _art )) {
      return;
    }

    // The old provider is disposed of by the garbage collector (C++: delete old)
    _art = art;
    art.flags = _flags;

    for (final info in _pages) {
      final page = info.page!;
      if (!identical( page.artProvider, art )) {
        page.setArtProvider( art );
      }
    }

    _backstage?.setArtProvider( art );
  }

  // ------------------------------ Panels ---------------------------------

  /// Hides the panels, so that only the tabs are visible ([WxRibbonDisplayMode.minimized])
  void hidePanels() => showPanelsMode( WxRibbonDisplayMode.minimized );

  /// Hides the panels again if they are only shown temporarily
  /// ([WxRibbonDisplayMode.expanded])
  void hideIfExpanded() {
    if (_ribbonState == WxRibbonDisplayMode.expanded) {
      hidePanels();
    }
  }

  // ------------------------------ Backstage -------------------------------

  /// Sets the backstage that opens with a click on a special tab at the left
  /// of the tab row, labelled [label] (usually "File"). null removes it.
  /// Call [realize] afterwards.
  void setBackstage( WxRibbonBackstage? backstage, { String label = 'File' } ) {
    if (!identical( _backstage, backstage ) && isBackstageShown()) {
      hideBackstage();
    }
    _backstage = backstage;
    _backstageLabel = label;
    _backstageHovered = false;
    backstage?.setArtProvider( _art! );
    _updateBackstageTab();
    recalculateTabSizes();
    refresh();
  }

  /// Returns the backstage or null
  WxRibbonBackstage? getBackstage() => _backstage;

  /// Returns true if the backstage is currently shown
  bool isBackstageShown() => _backstage != null && _backstage!.isShown();

  /// Shows the backstage over the pages of the ribbon
  void showBackstage() {
    final backstage = _backstage;
    if (backstage == null || backstage.isShown()) return;
    hideKeyTips();
    dismissExpandedPanel();
    backstage._doOpen();
    refresh();
  }

  /// Hides the backstage
  void hideBackstage() {
    final backstage = _backstage;
    if (backstage == null || !backstage.isShown()) return;
    backstage._doClose();
    refresh();
  }

  /// Returns the height of the row of tabs
  int getTabHeight() => _tabHeight;

  void _updateBackstageTab() {
    if (_backstage == null) {
      _backstageTabRect = WxRect( 0, 0, 0, 0 );
      return;
    }
    final dc = WxInfoDC( this );
    final width = _art!.getBackstageTabWidth( dc, this, _backstageLabel );
    dc.dispose();
    _backstageTabRect = WxRect( 0, 0, width, _tabHeight );
  }

  /// Returns true if the mouse is over the toggle button
  bool isToggleButtonHovered() => _toggleButtonHovered;
  /// Returns true if the mouse is over the help button
  bool isHelpButtonHovered() => _helpButtonHovered;

  // ------------------------------ Size ----------------------------------

  void _repositionPage( WxRibbonPage page ) {
    final size = getSize();
    page.setSizeWithScrollButtonAdjustment( 0, _tabHeight, size.width, size.height - _tabHeight );
  }

  void _recalculateMinSize() {
    int minX = wxDefaultCoord;
    int minY = wxDefaultCoord;
    final numtabs = _pages.length;
    if (numtabs != 0) {
      final first = _pages[0].page!.getMinSize();
      minX = first.width;
      minY = first.height;

      for (int i = 1; i < numtabs; ++i) {
        final info = _pages[i];
        if (!info.shown) continue;
        final pageMin = info.page!.getMinSize();

        minX = max( minX, pageMin.width );
        minY = max( minY, pageMin.height );
      }
    }
    if (minY != wxDefaultCoord) {
      // TODO (as in the original): What is best if the minimum height is not
      // given? Set it to the tab minimum or leave it open?
      minY += _tabHeight;
    }

    // C++ sets m_minWidth/m_minHeight directly
    setMinSize( WxSize( minX, _arePanelsShown ? minY : _tabHeight ) );
  }

  /// Returns the preferred size: the tabs plus the best size of the active page
  @override
  WxSize doGetBestSize() {
    int bestX = 0;
    int bestY = 0;
    if (_currentPage != wxNOT_FOUND) {
      final best = _pages[_currentPage].page!.getBestSize();
      bestX = best.width;
      bestY = best.height;
    }
    if (bestY == wxDefaultCoord) {
      bestY = _tabHeight;
    } else {
      bestY += _tabHeight;
    }
    if (!_arePanelsShown) {
      bestY = _tabHeight;
    }
    return WxSize( bestX, bestY );
  }

  // -------------------------------- Paint --------------------------------

  void _refreshTabBar() {
    // C++: Refresh(false, &tab_rect). wxDart has no partial refresh,
    // so the whole window is redrawn.
    refresh();
  }

  void _doEraseBackground( WxDC dc ) {
    final size = getSize();
    _art!.drawTabCtrlBackground( dc, this, WxRect( 0, 0, size.width, _tabHeight ) );
  }

  void _onPaint( WxPaintEvent evt ) {
    final dc = WxPaintDC( this );

    // The check of the update region (nothing to do in the tab area) is omitted,
    // because wxDart always draws the whole window.

    _doEraseBackground( dc );

    final size = getSize();
    final art = _art!;

    if ((_flags & WxRibbonBarOption.showHelpButton) != 0) {
      _helpButtonRect = art.getRibbonHelpButtonArea( WxRect( 0, 0, size.width, size.height ) );
    }
    if ((_flags & WxRibbonBarOption.showToggleButton) != 0) {
      _toggleButtonRect = art.getBarToggleButtonArea( WxRect( 0, 0, size.width, size.height ) );
    }

    final numtabs = _pages.length;
    double sepVisibility = 0.0;
    bool drawSep = false;
    final clientWidth = getClientSize().width;
    int tabsX = _marginLeft;
    int tabsWidth = clientWidth - _marginLeft - _tabMarginRight;
    if (_tabScrollButtonsShown) {
      tabsX += _tabScrollLeftButtonRect.width;
      tabsWidth -= _tabScrollLeftButtonRect.width + _tabScrollRightButtonRect.width;
    }
    final tabsRect = WxRect( tabsX, 0, tabsWidth, _tabHeight );

    final backstageOpen = isBackstageShown();
    if (_backstage != null && _backstageTabRect.width > 0) {
      final r = _backstageTabRect;
      dc.destroyClippingRegion();
      dc.setClippingRegion( r.x, r.y, r.width, r.height );
      art.drawBackstageTab( dc, this, r, _backstageLabel, _backstageHovered, backstageOpen );
    }

    for (int i = 0; i < numtabs; ++i) {
      final info = _pages[i];
      if (!info.shown || info.rect.width == 0) continue;

      dc.destroyClippingRegion();
      if (_tabScrollButtonsShown) {
        if (!_intersects( tabsRect, info.rect )) continue;
        dc.setClippingRegion( tabsRect.x, tabsRect.y, tabsRect.width, tabsRect.height );
      }
      // As in wxWidgets the second region intersects with the first
      dc.setClippingRegion( info.rect.x, info.rect.y, info.rect.width, info.rect.height );
      // While the backstage is open, no page tab is shown as active
      final wasActive = info.active;
      if (backstageOpen) info.active = false;
      art.drawTab( dc, this, info );
      info.active = wasActive;

      if (_tabGroupCount == 1 && info.rect.width < info.smallBeginNeedSeparatorWidth) {
        drawSep = true;
        if (info.rect.width < info.smallMustHaveSeparatorWidth) {
          sepVisibility += 1.0;
        } else {
          sepVisibility += (info.smallBeginNeedSeparatorWidth - info.rect.width) /
              (info.smallBeginNeedSeparatorWidth - info.smallMustHaveSeparatorWidth);
        }
      }
    }

    if (drawSep) {
      final first = _pages[0].rect;
      final sepWidth = art.getMetric( WxRibbonArt.tabSeparationSize );
      sepVisibility /= numtabs;
      for (int i = 0; i < numtabs - 1; ++i) {
        final info = _pages[i];
        if (!info.shown) continue;
        final rect = WxRect( info.rect.x + info.rect.width, first.y, sepWidth, first.height );

        if (_tabScrollButtonsShown && !_intersects( tabsRect, rect )) {
          continue;
        }

        dc.destroyClippingRegion();
        dc.setClippingRegion( rect.x, rect.y, rect.width, rect.height );
        art.drawTabSeparator( dc, this, rect, sepVisibility );
      }
    }

    // Focus rectangle of the active page and the bar buttons (keyboard navigation): deferred

    if (_tabScrollButtonsShown) {
      if (_tabScrollLeftButtonRect.width != 0) {
        dc.destroyClippingRegion();
        dc.setClippingRegion( _tabScrollLeftButtonRect.x, _tabScrollLeftButtonRect.y, _tabScrollLeftButtonRect.width, _tabScrollLeftButtonRect.height );
        art.drawScrollButton( dc, this, _tabScrollLeftButtonRect,
            WxRibbonScrollButtonStyle.left | _tabScrollLeftButtonState |
            WxRibbonScrollButtonStyle.forTabs );
      }
      if (_tabScrollRightButtonRect.width != 0) {
        dc.destroyClippingRegion();
        dc.setClippingRegion( _tabScrollRightButtonRect.x, _tabScrollRightButtonRect.y, _tabScrollRightButtonRect.width, _tabScrollRightButtonRect.height );
        art.drawScrollButton( dc, this, _tabScrollRightButtonRect,
            WxRibbonScrollButtonStyle.right | _tabScrollRightButtonState |
            WxRibbonScrollButtonStyle.forTabs );
      }
    }

    if (_tabGroupButtonRect.width != 0) {
      final r = _tabGroupButtonRect;
      dc.destroyClippingRegion();
      dc.setClippingRegion( r.x, r.y, r.width, r.height );
      art.drawTabGroupButton( dc, this, r, _tabGroupCount, _tabGroup, _tabGroupButtonHovered );
    }

    if ((_flags & WxRibbonBarOption.showHelpButton) != 0) {
      art.drawHelpButton( dc, this, _helpButtonRect );
    }
    if ((_flags & WxRibbonBarOption.showToggleButton) != 0) {
      art.drawToggleButton( dc, this, _toggleButtonRect, _ribbonState );
    }

    // The buttons at the top leave a clipping region set. So that it does not
    // remain on the canvas, it is removed here.
    dc.destroyClippingRegion();

    // Keytips (drawKeyTipsFor): deferred
  }

  void _onSize( WxSizeEvent evt ) {
    hideKeyTips();
    _checkTouchMode();

    recalculateTabSizes();
    if (_currentPage != wxNOT_FOUND) {
      _repositionPage( _pages[_currentPage].page! );
    }
    _refreshTabBar();
    if (isBackstageShown()) _backstage!._reposition();

    evt.skip();
  }

  void _onDPIChanged( WxDPIChangedEvent event ) {
    // Recalculate tab sizes for the new DPI
    recalculateTabSizes();

    // Realize all pages so that their layout is updated
    for (final info in _pages) {
      info.page!.realize();
    }

    // Reposition the current page
    if (_currentPage != wxNOT_FOUND) {
      _repositionPage( _pages[_currentPage].page! );
    }

    refresh();
    event.skip();
  }

  void _onSysColourChanged( WxSysColourChangedEvent event ) {
    event.skip();
    _art?.updateColoursFromSystem();
    refresh();
    _backstage?.refresh();
    _checkTouchMode();
  }

  // ------------------------------ Touch mode ------------------------------

  /// Touch mode ([WxApp.isTouch]) of the last [realize], null before
  bool? _realizedForTouch;

  /// wxDart addition: the art providers make everything larger in touch
  /// mode (see _ribbonTouch()). If the mode changed since the last
  /// [realize], e.g. because the browser window became narrower than 700
  /// pixels, all sizes are calculated again and the parent is laid out.
  /// Checked when the size changes and in the WxSysColourChangedEvent,
  /// which wxDart Flutter sends when the touch mode changes.
  void _checkTouchMode() {
    final realized = _realizedForTouch;
    if (realized == null || realized == _ribbonTouch()) return;
    realize();
    getParent()?.layout();
  }

  /// Part of [realize]: if the touch mode changed since the last realize,
  /// the controls calculate their sizes again (whoever calls realize first,
  /// the bar itself or the application).
  void _realizeTouchMode() {
    final touch = _ribbonTouch();
    final realized = _realizedForTouch;
    _realizedForTouch = touch;
    if (realized == null || realized == touch) return;
    // An open popup of a minimised panel has the size and position of the
    // old mode, and the panel may not be minimised any more: close it.
    for (final child in _ribbonChildren( this )) {
      if (child is WxRibbonPage) child.dismissExpandedPanel();
    }
    _ribbonRecalculateSizes( this );
    final backstage = _backstage;
    if (backstage != null) _ribbonRecalculateSizes( backstage );
  }

  // ---------------------------- Hit tests ---------------------------------

  /// Returns the index of the tab at [position] or wxNOT_FOUND.
  /// (C++ returns the pointer to the tab info and the index via out parameter;
  /// the tab info is _pages[index] here.)
  int _hitTestTabs( WxPoint position ) {
    int tabsX = _marginLeft;
    int tabsWidth = getClientSize().width - _marginLeft - _tabMarginRight;
    if (_tabScrollButtonsShown) {
      tabsX += _tabScrollLeftButtonRect.width;
      tabsWidth -= _tabScrollLeftButtonRect.width + _tabScrollRightButtonRect.width;
    }
    final tabsRect = WxRect( tabsX, 0, tabsWidth, _tabHeight );
    if (_contains( tabsRect, position.x, position.y )) {
      for (int i = 0; i < _pages.length; ++i) {
        final info = _pages[i];
        if (!info.shown) continue;
        if (_contains( info.rect, position.x, position.y )) {
          return i;
        }
      }
    }
    return wxNOT_FOUND;
  }

  /// Returns the new hover state of the button (C++: reference parameter)
  bool _hitTestRibbonButton( WxRect rect, WxPoint position, bool hoverFlag ) {
    bool hovered = false;
    if (position.x >= 0 && position.y >= 0) {
      final size = getSize();
      if (position.x < size.width && position.y < size.height) {
        hovered = true;
      }
    }
    if (hovered) {
      final toggleButtonHovered = _contains( rect, position.x, position.y );

      if (hovered != _barHovered || toggleButtonHovered != hoverFlag) {
        _barHovered = hovered;
        hoverFlag = toggleButtonHovered;
        refresh();
      }
    }
    return hoverFlag;
  }

  static bool _intersects( WxRect a, WxRect b ) =>
      max( a.x, b.x ) < min( a.x + a.width, b.x + b.width ) &&
      max( a.y, b.y ) < min( a.y + a.height, b.y + b.height );

  // ------------------------------ Mouse clicks ------------------------------

  void _onMouseLeftDown( WxMouseEvent evt ) {
    hideKeyTips();

    final clickPos = evt.getPosition();
    if (_backstage != null && _contains( _backstageTabRect, clickPos.x, clickPos.y )) {
      if (isBackstageShown()) {
        hideBackstage();
      } else {
        showBackstage();
      }
      return;
    }
    // A click on the ribbon closes the backstage and then acts as usual
    hideBackstage();

    if (_contains( _tabGroupButtonRect, clickPos.x, clickPos.y )) {
      _showNextTabGroup();
      return;
    }

    final index = _hitTestTabs( evt.getPosition() );
    final tabHit = index != wxNOT_FOUND;
    setFocus();

    if (tabHit) {
      if (_ribbonState == WxRibbonDisplayMode.minimized) {
        showPanelsMode( WxRibbonDisplayMode.expanded );
      }
      else if (index == _currentPage && _ribbonState == WxRibbonDisplayMode.expanded) {
        hidePanels();
      }
    }
    else {
      if (_ribbonState == WxRibbonDisplayMode.expanded) {
        hidePanels();
      }
    }

    if (tabHit && index != _currentPage) {
      final query = WxRibbonBarEvent(
          wxGetRibbonBarPageChangingEventType(), getId(), _pages[index].page );
      query.setEventObject( this );
      processEvent( query );
      if (query.isAllowed()) {
        setActivePageObject( query.getPage()! );

        final notification = WxRibbonBarEvent(
            wxGetRibbonBarPageChangedEventType(), getId(), _pages[_currentPage].page );
        notification.setEventObject( this );
        processEvent( notification );
      }
    }
    else if (!tabHit) {
      final pos = evt.getPosition();
      if (_contains( _tabScrollLeftButtonRect, pos.x, pos.y )) {
        _tabScrollLeftButtonState |=
            WxRibbonScrollButtonStyle.active | WxRibbonScrollButtonStyle.hovered;
        _refreshTabBar();
      }
      else if (_contains( _tabScrollRightButtonRect, pos.x, pos.y )) {
        _tabScrollRightButtonState |=
            WxRibbonScrollButtonStyle.active | WxRibbonScrollButtonStyle.hovered;
        _refreshTabBar();
      }
    }

    final position = evt.getPosition();

    if (position.x >= 0 && position.y >= 0) {
      final size = getSize();
      if (position.x < size.width && position.y < size.height) {
        if (_contains( _toggleButtonRect, position.x, position.y )) {
          doActivateToggleButton();
        }
        if (_contains( _helpButtonRect, position.x, position.y )) {
          doActivateHelpButton();
        }
      }
    }
  }

  void _onMouseLeftUp( WxMouseEvent evt ) {
    if (!_tabScrollButtonsShown) {
      return;
    }

    int amount = 0;
    if ((_tabScrollLeftButtonState & WxRibbonScrollButtonStyle.active) != 0) {
      amount = -1;
    }
    else if ((_tabScrollRightButtonState & WxRibbonScrollButtonStyle.active) != 0) {
      amount = 1;
    }
    if (amount != 0) {
      _tabScrollLeftButtonState &= ~WxRibbonScrollButtonStyle.active;
      _tabScrollRightButtonState &= ~WxRibbonScrollButtonStyle.active;
      scrollTabBar( amount * 8 );
    }
  }

  void _onMouseMiddleDown( WxMouseEvent evt ) {
    hideKeyTips();
    _doMouseButtonCommon( evt, wxGetRibbonBarTabMiddleDownEventType() );
  }

  void _onMouseMiddleUp( WxMouseEvent evt ) {
    _doMouseButtonCommon( evt, wxGetRibbonBarTabMiddleUpEventType() );
  }

  void _onMouseRightDown( WxMouseEvent evt ) {
    hideKeyTips();
    _doMouseButtonCommon( evt, wxGetRibbonBarTabRightDownEventType() );
  }

  void _onMouseRightUp( WxMouseEvent evt ) {
    _doMouseButtonCommon( evt, wxGetRibbonBarTabRightUpEventType() );
  }

  void _onMouseDoubleClick( WxMouseEvent evt ) {
    final clickPos = evt.getPosition();
    if (_backstage != null && _contains( _backstageTabRect, clickPos.x, clickPos.y )) {
      return;
    }
    if (_contains( _tabGroupButtonRect, clickPos.x, clickPos.y )) {
      // Two quick taps show two groups further. In wxDart Web the second tap
      // also sent a left down event.
      if (!wxIsWeb()) _showNextTabGroup();
      return;
    }

    final index = _hitTestTabs( evt.getPosition() );
    setFocus();
    if (index != wxNOT_FOUND && index == _currentPage) {
      if (_ribbonState == WxRibbonDisplayMode.pinned) {
        hidePanels();
      } else {
        showPanelsMode( WxRibbonDisplayMode.pinned );
      }
    }
  }

  void _doMouseButtonCommon( WxMouseEvent evt, int tabEventType ) {
    final index = _hitTestTabs( evt.getPosition() );
    if (index != wxNOT_FOUND) {
      final notification = WxRibbonBarEvent( tabEventType, getId(), _pages[index].page );
      notification.setEventObject( this );
      processEvent( notification );
    }
  }

  void _onKillFocus( WxFocusEvent evt ) {
    hideKeyTips();

    _clearPageFocus();
    // m_focusedButton = BarButton_None: keyboard navigation deferred
    _refreshTabBar();
    hideIfExpanded();
  }

  /// Does what a click on the toggle button does: pins or minimises the
  /// panels and sends a [RibbonBarToggled](/wxdart/wxGetRibbonBarToggledEventType.html) event
  void doActivateToggleButton() {
    showPanelsMode( arePanelsShown()
        ? WxRibbonDisplayMode.minimized : WxRibbonDisplayMode.pinned );
    final event = WxRibbonBarEvent( wxGetRibbonBarToggledEventType(), getId() );
    event.setEventObject( this );
    processEvent( event );
  }

  /// Does what a click on the help button does: sends a
  /// [RibbonBarHelpClick](/wxdart/wxGetRibbonBarHelpClickEventType.html) event
  void doActivateHelpButton() {
    final event = WxRibbonBarEvent( wxGetRibbonBarHelpClickEventType(), getId() );
    event.setEventObject( this );
    processEvent( event );
  }

  /// Changes the active page like a click on its tab: sends a
  /// [RibbonBarPageChanging](/wxdart/wxGetRibbonBarPageChangingEventType.html) event, which can be vetoed,
  /// and then a [RibbonBarPageChanged](/wxdart/wxGetRibbonBarPageChangedEventType.html) event.
  ///
  /// Returns true if the page has been changed.
  bool doChangeActivePage( int page ) {
    if (page < 0 || page >= _pages.length || page == _currentPage) {
      return false;
    }

    final query = WxRibbonBarEvent(
        wxGetRibbonBarPageChangingEventType(), getId(), _pages[page].page );
    query.setEventObject( this );
    processEvent( query );
    if (!query.isAllowed()) {
      return false;
    }

    // The handler may have removed pages, including this one
    if (!setActivePageObject( query.getPage()! ) || _currentPage == wxNOT_FOUND) {
      return false;
    }

    final notification = WxRibbonBarEvent(
        wxGetRibbonBarPageChangedEventType(), getId(), _pages[_currentPage].page );
    notification.setEventObject( this );
    processEvent( notification );
    return true;
  }

  // ------------------------------ Scrolling --------------------------------

  /// Scrolls the tabs by [amount] pixels if they do not fit into the ribbon
  void scrollTabBar( int amount ) {
    bool showLeft = true;
    bool showRight = true;
    final available = getClientSize().width - _marginLeft - _tabMarginRight;

    if (_tabScrollAmount + amount <= 0) {
      amount = -_tabScrollAmount;
      showLeft = false;
    }
    else if (_tabScrollAmount + amount + available >= _tabsTotalWidthMinimum) {
      amount = _tabsTotalWidthMinimum - _tabScrollAmount - available;
      showRight = false;
    }
    if (amount == 0) {
      return;
    }
    _tabScrollAmount += amount;

    for (final info in _pages) {
      if (!info.shown) continue;
      final r = info.rect;
      info.rect = WxRect( r.x - amount, r.y, r.width, r.height );
    }

    if (showRight != (_tabScrollRightButtonRect.width != 0) ||
        showLeft != (_tabScrollLeftButtonRect.width != 0)) {
      final tempDc = WxInfoDC( this );
      if (showLeft) {
        final w = _art!.getScrollButtonMinimumSize( tempDc, this,
            WxRibbonScrollButtonStyle.left | WxRibbonScrollButtonStyle.normal |
            WxRibbonScrollButtonStyle.forTabs ).width;
        _tabScrollLeftButtonRect = _withWidth( _tabScrollLeftButtonRect, w );
      } else {
        _tabScrollLeftButtonRect = _withWidth( _tabScrollLeftButtonRect, 0 );
      }

      if (showRight) {
        if (_tabScrollRightButtonRect.width == 0) {
          final r = _tabScrollRightButtonRect;
          final w = _art!.getScrollButtonMinimumSize( tempDc, this,
              WxRibbonScrollButtonStyle.right | WxRibbonScrollButtonStyle.normal |
              WxRibbonScrollButtonStyle.forTabs ).width;
          _tabScrollRightButtonRect = WxRect( r.x - w, r.y, w, r.height );
        }
      }
      else {
        if (_tabScrollRightButtonRect.width != 0) {
          final r = _tabScrollRightButtonRect;
          _tabScrollRightButtonRect = WxRect( r.x + r.width, r.y, 0, r.height );
        }
      }
      tempDc.dispose();
    }

    _refreshTabBar();
  }
}
