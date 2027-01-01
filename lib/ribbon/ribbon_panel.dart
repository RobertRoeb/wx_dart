// ---------------------------------------------------------------------------
// Name:        ribbon_panel.dart
// Name:        src/ribbon/panel.cpp from wxWidgets
// Purpose:     Ribbon-style container for a group of related tools / controls
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

/// Style flags for [WxRibbonPanel]
abstract final class WxRibbonPanelOption {
  static const int noAutoMinimise = 1 << 0;
  static const int extButton = 1 << 3;
  static const int minimiseButton = 1 << 4;
  static const int stretch = 1 << 5;
  static const int flexible = 1 << 6;
  static const int defaultStyle = 0;
}

// Implementation notes:
// Ribbon-style container for a group of related tools / controls
//
// PORT STATUS: panel.cpp ported, with the following exceptions:
//
// * Keytips and keyboard navigation: only the simple part (focus state,
//   hasFocusableItems, appendFocusableControls). onKeyDown and the
//   navigation in the popup are missing.
// * Accessibility (wxRibbonPanelAccessible)
//
// * Panels with a sizer are only supported together with setFixedClientSize():
//   In wxDart Flutter the minimum size of a sizer can only be determined when
//   building the widgets (no calcMin()). Instead, a panel with several children
//   and no sizer takes its size from the rectangle around the children, as
//   wxWindowBase::DoGetBestSize does for a window without sizer, and layout()
//   moves them into the client area as a block (_placeChildren). This works in
//   all ports, because it only needs absolute positions.
//
// ASSUMPTIONS about wxDart (please check): reparent(), clientToScreen(), fromDIP(),
// event binders for Enter/Leave/LeftDown/Motion (check arity).

/// A labelled group of related commands on a [WxRibbonPage].
///
/// A panel usually contains exactly one [WxRibbonButtonBar], [WxRibbonToolBar] or
/// [WxRibbonGallery], which fills the panel. The panel takes its size from that
/// control.
///
/// Other controls, e.g. a [WxTextCtrl], a [WxComboBox] or several small
/// [WxRibbonToolBar]s, can be put into a panel as well. Give them positions
/// relative to each other (and a size where the control has no natural size);
/// the panel takes the size of its content from the rectangle around them and
/// moves them into its client area as a block, centred, above the label. Use no
/// sizer for this.
///
/// Alternatively the panel gets a fixed size for its content
/// ([setFixedClientSize]) and a sizer that places the controls, as in a
/// [WxDialog]. The sizer covers the whole panel, so leave room for the label at
/// the bottom.
///
/// When there is not enough room on the page, the panel is minimised: it then
/// only shows its label and [minimisedIcon]. A click on it shows the content of
/// the panel in a popup below it. With [WxRibbonPanelOption.noAutoMinimise] the
/// panel is never minimised.
///
/// A panel can have an extension button in its label area, e.g. to open a
/// dialog with more options. A click on it sends a
/// [RibbonPanelExtButtonActivated](/wxdart/wxGetRibbonPanelExtButtonActivatedEventType.html) event.
///
/// Example usage with a button bar:
/// ```dart
/// final panel = WxRibbonPanel( page, label: "Shapes", minimisedIcon: shapesBundle,
///     style: WxRibbonPanelOption.extButton );
/// final shapes = WxRibbonButtonBar( panel );
/// shapes.addButton( idCircle, "Circle", circleBundle );
/// shapes.addButton( idSquare, "Square", squareBundle );
///
/// panel.bindRibbonPanelExtButtonActivatedEvent( (event) => showShapesDialog(), panel.getId() );
/// ```
///
/// Example usage with several controls (two rows):
/// ```dart
/// final fontPanel = WxRibbonPanel( page, label: "Font" );
/// final fontCombo = WxComboBox( fontPanel, -1, value: "Sans Serif",
///     pos: WxPoint( 0, 0 ), size: WxSize( 150, -1 ),
///     choices: [ "Sans Serif", "Serif", "Monospace" ] );
/// final styles = WxRibbonToolBar( fontPanel );
/// styles.setPosition( WxPoint( 0, 30 ) );
/// styles.addToggleTool( idBold, boldBundle );
/// styles.addToggleTool( idItalic, italicBundle );
/// ```
///
/// Example usage with a sizer and a fixed size:
/// ```dart
/// final fontPanel = WxRibbonPanel( page, label: "Font" );
/// fontPanel.setFixedClientSize( WxSize( 170, 50 ) );
/// final fontCombo = WxComboBox( fontPanel, -1, value: "Sans Serif",
///     choices: [ "Sans Serif", "Serif", "Monospace" ] );
/// final sizer = WxBoxSizer( wxVERTICAL );
/// sizer.addStretchSpacer();
/// sizer.add( fontCombo, flag: wxLEFT|wxRIGHT|wxEXPAND, border: 5 );
/// sizer.addStretchSpacer();
/// sizer.addSpacer( 20 );   // room for the label
/// fontPanel.setSizer( sizer );
/// ```
///
/// Size and content
/// * [setFixedClientSize]
/// * [getFixedClientSize]
/// * [getFlags]
///
/// Minimising
/// * [isMinimised]
/// * [canAutoMinimise]
/// * [isMinimisedAt]
/// * [getMinimisedIcon]
/// * [getMinimisedIconBundle]
/// * [setMinimisedIcon]
/// * [showExpanded]
/// * [hideExpanded]
/// * [getExpandedPanel]
///
/// Extension button
/// * [hasExtButton]
/// * [isExtButtonHovered]
/// * [doActivateExtButton]
///
/// # Styles
///
/// | constant | meaning |
/// | -------- | -------- |
/// | WxRibbonPanelOption.defaultStyle | No special behaviour |
/// | WxRibbonPanelOption.noAutoMinimise | Never minimise the panel |
/// | WxRibbonPanelOption.extButton | Show an extension button in the label area |
/// | WxRibbonPanelOption.minimiseButton | Show a minimise button |
/// | WxRibbonPanelOption.stretch | The panel takes the free space of the page |
/// | WxRibbonPanelOption.flexible | The content may change its shape, e.g. a tool bar with more rows |
///
/// # Events emitted
///
/// [RibbonPanelExtButtonActivated](/wxdart/wxGetRibbonPanelExtButtonActivatedEventType.html) event gets sent when the extension button has been clicked. |
/// | ----------------- |
/// | void bindRibbonPanelExtButtonActivatedEvent( void function( [WxRibbonPanelEvent] event ), int id ) |
/// | void unbindRibbonPanelExtButtonActivatedEvent( int id ) |
class WxRibbonPanel extends WxRibbonControl {
  /// Creates the panel on the page [parent].
  ///
  /// [label] is shown below the content, [minimisedIcon] when the panel is
  /// minimised. [style] is a combination of [WxRibbonPanelOption] flags.
  WxRibbonPanel( WxWindow parent,
      { int id = wxID_ANY, String label = '', WxBitmapBundle? minimisedIcon,
        WxPoint? pos, WxSize? size, int style = WxRibbonPanelOption.defaultStyle } )
      : super( parent, id, pos: pos, size: size, style: wxBORDER_NONE )
  {
    _commonInit( label, minimisedIcon, style );
    _bindEvents();
  }

  // ------------------------------ State --------------------------------

  WxBitmapBundle? _minimisedIcon;
  WxBitmap? _minimisedIconResized;
  WxSize _smallestUnminimisedSize = WxSize( -1, -1 );
  WxSize _minimisedSize = WxSize( -1, -1 );

  /// Fixed size of the client area (see [setFixedClientSize]) or null
  WxSize? _fixedClientSize;
  int _preferredExpandDirection = wxSOUTH;
  WxRibbonPanel? _expandedDummy;
  WxRibbonPanel? _expandedPanel;
  int _flags = 0;
  bool _minimised = false;
  bool _hovered = false;
  bool _extButtonHovered = false;
  bool _itemFocused = false;     // true if the keyboard focus is on the item of this panel
  WxRect _extButtonRect = WxRect( 0, 0, 0, 0 );
  WxRibbonControl? _focusedControl;

  // Keytips: always upper case, for case-insensitive comparison
  String _extButtonKeyTip = '';
  String _keyTip = '';

  // ------------------------------ Helpers ---------------------------------

  static bool _isFullySpecified( WxSize s ) => s.width != -1 && s.height != -1;

  // wxRect semantics: GetRight() = x + width - 1, GetBottom() = y + height - 1
  static int _right( WxRect r ) => r.x + r.width - 1;
  static int _bottom( WxRect r ) => r.y + r.height - 1;
  static bool _containsRect( WxRect a, WxRect b ) =>
      a.x <= b.x && a.y <= b.y && b.x + b.width <= a.x + a.width && b.y + b.height <= a.y + a.height;
  static bool _intersects( WxRect a, WxRect b ) =>
      max( a.x, b.x ) < min( a.x + a.width, b.x + b.width ) &&
      max( a.y, b.y ) < min( a.y + a.height, b.y + b.height );

  // ------------------------------ Simple accessors ----------------------

  /// Returns the icon shown when the panel is minimised, in the size for the
  /// resolution of the window, or null
  WxBitmap? getMinimisedIcon() => _minimisedIcon?.getBitmapFor( this );
  /// Returns the icon shown when the panel is minimised, as given in the constructor
  WxBitmapBundle? getMinimisedIconBundle() => _minimisedIcon;

  /// Replaces the icon shown when the panel is minimised, e.g. for icons
  /// drawn in the colours of a light or dark appearance. Not in wxWidgets,
  /// where the icon can only be given to the constructor.
  void setMinimisedIcon( WxBitmapBundle? icon ) {
    _minimisedIcon = icon;
    _minimisedIconResized = icon?.getBitmapFor( this );
    if (_minimised) refresh();
  }

  /// Returns true if the panel is currently minimised
  bool isMinimised() => _minimised;
  /// Returns true if the mouse is over the panel or its content
  bool isHovered() => _hovered;
  /// Returns true if the mouse is over the extension button
  bool isExtButtonHovered() => _extButtonHovered;
  /// Returns the [WxRibbonPanelOption] flags
  int getFlags() => _flags;

  /// For the panel in the popup of a minimised panel: returns the minimised
  /// panel in the ribbon, otherwise null
  WxRibbonPanel? getExpandedDummy() => _expandedDummy;
  /// For a minimised panel whose popup is open: returns the panel in the
  /// popup, otherwise null
  WxRibbonPanel? getExpandedPanel() => _expandedPanel;

  /// Sets the key tip of the extension button for the keyboard access mode
  void setExtButtonKeyTip( String keytip ) { _extButtonKeyTip = keytip.toUpperCase(); }
  /// Returns the key tip of the extension button
  String getExtButtonKeyTip() => _extButtonKeyTip;
  /// Returns the rectangle of the extension button
  WxRect getExtButtonRect() => _extButtonRect;

  /// Sets the key tip of the minimised panel for the keyboard access mode
  void setKeyTip( String keytip ) { _keyTip = keytip.toUpperCase(); }
  /// Returns the key tip of the minimised panel
  String getKeyTip() => _keyTip;

  // ------------------------------ Initialisation ------------------------

  void _commonInit( String label, WxBitmapBundle? icon, int style ) {
    setLabel( label );

    _minimisedSize = WxSize( -1, -1 );             // unknown / none
    _smallestUnminimisedSize = WxSize( -1, -1 );   // unknown, for _isFullySpecified
    _preferredExpandDirection = wxSOUTH;
    _expandedDummy = null;
    _expandedPanel = null;
    _flags = style;
    _minimisedIcon = icon;
    _minimised = false;
    _hovered = false;
    _extButtonHovered = false;

    if (_art == null) {
      final parent = getParent();
      if (parent is WxRibbonControl) {
        _art = parent.artProvider;
      }
    }

    setMinSize( WxSize( 20, 20 ) );
  }

  // The names of the bind... methods are assumed and may need to be adjusted.
  void _bindEvents() {
    bindEnterWindowEvent( _onMouseEnter );
    bindLeaveWindowEvent( _onMouseLeave );
    bindMotionEvent( _onMotion );
    bindLeftDownEvent( _onMouseClick );
    bindSizeEvent( _onSize );
    bindPaintEvent( _onPaint );
    bindDPIChangedEvent( _onDPIChanged );
    bindSysColourChangedEvent( _onSysColourChanged );
    // OnKeyDown (navigation in the popup): deferred
  }

  /// Destroys the panel and closes its popup, if open
  @override
  bool destroy() {
    final expanded = _expandedPanel;
    if (expanded != null) {
      _expandedPanel = null;               // against double call
      expanded._expandedDummy = null;      // no dangling back references
      final popup = expanded.getParent();
      if (popup is WxPopupTransientWindow) {
        popup.dismiss();
      }
      popup?.destroy();
    }
    return super.destroy();
  }

  /// Sets the art provider, done by the page
  @override
  void setArtProvider( WxRibbonArtProvider art ) {
    _art = art;
    _ribbonSetArtInChildren( this, art );
    _expandedPanel?.setArtProvider( art );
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

  // ------------------------------ Hover -----------------------------------

  void _onMouseEnter( WxMouseEvent evt ) {
    _testPositionForHover( evt.getPosition() );
  }

  void _onMouseEnterChild( WxMouseEvent evt ) {
    final child = evt.getEventObject();
    if (child is WxWindow) {
      final p = evt.getPosition();
      final cp = child.getPosition();
      _testPositionForHover( WxPoint( p.x + cp.x, p.y + cp.y ) );
    }
    evt.skip();
  }

  void _onMouseLeave( WxMouseEvent evt ) {
    // A finger leaves the panel where it was lifted, that is inside of it:
    // without a mouse, leaving always ends the hover.
    _testPositionForHover( _ribbonTouch() ? const WxPoint( -1, -1 ) : evt.getPosition() );
  }

  void _onMouseLeaveChild( WxMouseEvent evt ) {
    final child = evt.getEventObject();
    if (_ribbonTouch()) {
      _testPositionForHover( const WxPoint( -1, -1 ) );
    } else if (child is WxWindow) {
      final p = evt.getPosition();
      final cp = child.getPosition();
      _testPositionForHover( WxPoint( p.x + cp.x, p.y + cp.y ) );
    }
    evt.skip();
  }

  void _onMotion( WxMouseEvent evt ) {
    _testPositionForHover( evt.getPosition() );
  }

  void _testPositionForHover( WxPoint pos ) {
    bool hovered = false;
    bool extButtonHovered = false;
    if (pos.x >= 0 && pos.y >= 0) {
      final size = getSize();
      if (pos.x < size.width && pos.y < size.height) {
        hovered = true;
      }
    }
    if (hovered) {
      if (hasExtButton()) {
        final r = _extButtonRect;
        extButtonHovered = pos.x >= r.x && pos.y >= r.y &&
            pos.x < r.x + r.width && pos.y < r.y + r.height;
      } else {
        extButtonHovered = false;
      }
    }
    if (hovered != _hovered || extButtonHovered != _extButtonHovered) {
      _hovered = hovered;
      _extButtonHovered = extButtonHovered;
      refresh();
    }
  }

  // ------------------------------ Children ---------------------------------

  // C++: addChild()/removeChild() are overridden. In wxDart they cannot be
  // overridden. Instead realize() binds the hover events to all
  // children that are not yet bound ([_attachChildHover]), and before
  // moving a child to another panel they are unbound again
  // ([_detachChildHover]).
  final List<WxWindow> _hoverChildren = [];

  void _attachChildHover( WxWindow child ) {
    if (_hoverChildren.any( (c) => identical( c, child ) )) return;
    _hoverChildren.add( child );

    // Enter/Leave events only apply to the window itself, not to children.
    // But the panel should be "hovered" as long as the mouse pointer is inside
    // its bounds, therefore the events are also bound to the children.
    child.bindEnterWindowEvent( _onMouseEnterChild );
    child.bindLeaveWindowEvent( _onMouseLeaveChild );
  }

  void _detachChildHover( WxWindow child ) {
    if (!_hoverChildren.any( (c) => identical( c, child ) )) return;
    _hoverChildren.removeWhere( (c) => identical( c, child ) );

    // ATTENTION: unbind...Event() removes the last bound handler of this
    // event type, not specifically ours. This is only correct as long as nobody
    // else binds to this child after the binding.
    child.unbindEnterWindowEvent();
    child.unbindLeaveWindowEvent();
  }

  /// Returns true if the panel shows an extension button: it has the
  /// style [WxRibbonPanelOption.extButton] and the ribbon bar the style
  /// [WxRibbonBarOption.showPanelExtButtons]
  bool hasExtButton() {
    final bar = getAncestorRibbonBar();
    if (bar == null) return false;
    return (_flags & WxRibbonPanelOption.extButton) != 0 &&
        (bar.getWindowStyleFlag() & WxRibbonBarOption.showPanelExtButtons) != 0;
  }

  // ------------------------------ Size ----------------------------------

  /// C++: wxRibbonPanel::DoSetSize checks here whether the panel would be minimised
  /// at the new size, and shows or hides the children. OnSize with Layout()
  /// follows (AutoLayout is always true).
  ///
  /// In wxDart doSetSize() cannot be overridden. So both are in the
  /// size handler: first the minimisation check, then the layout. The
  /// C++ comment on DoSetSize (MSW reports GetSize() immediately, the event comes
  /// delayed) does not apply to wxDart as long as the size event delivers the current
  /// size: [WxSizeEvent.getSize] is used here instead of getSize().
  void _onSize( WxSizeEvent evt ) {
    final size = evt.getSize();

    final minimised = (_flags & WxRibbonPanelOption.noAutoMinimise) == 0 &&
        isMinimisedAt( size );   // would the panel be minimised at this size?
    if (minimised != _minimised) {
      _minimised = minimised;
      // TODO (as in the original): use the list of children hidden by the user
      for (final child in _ribbonChildren( this )) {
        child.show( show: !minimised );
      }
      refresh();

      // There is room again while the popup is open (e.g. the window was
      // maximised with the keyboard): the content comes back from it. Later,
      // as the page is being laid out now.
      if (!minimised && _expandedPanel != null) {
        Timer.run( () {
          if (!_minimised && _expandedPanel != null) hideExpanded();
        } );
      }
    }

    layout();
    evt.skip();
  }

  /// Returns true if the panel would be minimised in the size [atSize]
  bool isMinimisedAt( WxSize atSize ) {
    if (!_isFullySpecified( _minimisedSize )) {
      return false;
    }

    return (atSize.width < _minimisedSize.width &&
            atSize.height < _minimisedSize.height) ||
        atSize.width < _smallestUnminimisedSize.width ||
        atSize.height < _smallestUnminimisedSize.height;
  }

  /// Sets a fixed size for the content of the panel (without border and label).
  ///
  /// With a fixed size the panel does not take its size from a single
  /// child or the rectangle around several children, but is exactly as large
  /// as specified here, never smaller and never larger. If there is not enough room for it in the ribbon, the panel is minimised
  /// (like any other panel). The children are arranged by a sizer, which is
  /// set with [setSizer]. See the second example of [WxRibbonPanel].
  ///
  /// With null the size is determined from the children again.
  /// [WxRibbonBar.realize] must be called afterwards.
  void setFixedClientSize( WxSize? size ) {
    _fixedClientSize = size;
  }

  /// Returns the size set with [setFixedClientSize], otherwise null
  WxSize? getFixedClientSize() => _fixedClientSize;

  /// True if the content has a size of its own that does not come from a
  /// single ribbon child: a size set with [setFixedClientSize], or several
  /// children (see [_childrenBoundingRect])
  bool get _hasFixedContent =>
      _fixedClientSize != null || _ribbonChildren( this ).length > 1;

  /// Size of the content: the fixed client size or the size of the
  /// rectangle around several children
  WxSize _contentClientSize() {
    final fixed = _fixedClientSize;
    if (fixed != null) {
      return fixed;
    }
    final rect = _childrenBoundingRect();
    return WxSize( rect.width, rect.height );
  }

  /// Panel size for the content size
  WxSize _fixedPanelSize() {
    final dc = WxInfoDC( this );
    final size = _art!.getPanelSize( dc, this, _contentClientSize() ).size;
    dc.dispose();
    return size;
  }

  /// Size of a child in a panel with several children: its minimum size for
  /// ribbon controls (tool bars, button bars), otherwise the larger one of
  /// its size and its effective minimum size (wxDart Flutter knows the size
  /// only after the child has been built, and estimates it before)
  static WxSize _childContentSize( WxWindow child ) {
    if (child is WxRibbonControl) {
      return child.getMinSize();
    }
    final size = child.getSize();
    final minSize = child.getEffectiveMinSize();
    return WxSize( max( 0, max( size.width, minSize.width ) ),
                   max( 0, max( size.height, minSize.height ) ) );
  }

  /// Rectangle around all children, in the positions they have relative to
  /// each other. Hidden children count as well: a minimised panel hides its
  /// children, but needs the size of its content.
  ///
  /// wxWidgets takes the best size of a window with several children and
  /// no sizer from the rectangle around them (wxWindowBase::DoGetBestSize).
  /// The panel does the same, but without the space between the client
  /// origin and the first child: [layout] moves the children into the
  /// client area of the panel, so the rectangle has to stay the same
  /// when the children are moved.
  WxRect _childrenBoundingRect() {
    int left = 0, top = 0, right = 0, bottom = 0;
    bool first = true;
    for (final child in _ribbonChildren( this )) {
      final pos = child.getPosition();
      final size = _childContentSize( child );
      if (first) {
        left = pos.x;
        top = pos.y;
        right = pos.x + size.width;
        bottom = pos.y + size.height;
        first = false;
      } else {
        left = min( left, pos.x );
        top = min( top, pos.y );
        right = max( right, pos.x + size.width );
        bottom = max( bottom, pos.y + size.height );
      }
    }
    return WxRect( left, top, right - left, bottom - top );
  }

  /// Moves several children (no sizer) into the client area: the rectangle
  /// around them is centred in it, the children keep their positions
  /// relative to each other. Ribbon controls get their minimum size.
  void _placeChildren( WxPoint clientOffset, WxSize clientSize ) {
    final rect = _childrenBoundingRect();
    final int freeX = clientSize.width > rect.width ? (clientSize.width - rect.width) ~/ 2 : 0;
    final int freeY = clientSize.height > rect.height ? (clientSize.height - rect.height) ~/ 2 : 0;
    final int dx = clientOffset.x + freeX - rect.x;
    final int dy = clientOffset.y + freeY - rect.y;
    for (final child in _ribbonChildren( this )) {
      final pos = child.getPosition();
      if (child is WxRibbonControl) {
        final size = child.getMinSize();
        child.setPositionAndSize( pos.x + dx, pos.y + dy, size.width, size.height );
      } else if (dx != 0 || dy != 0) {
        child.setPosition( WxPoint( pos.x + dx, pos.y + dy ) );
      }
    }
  }

  /// Returns true if the panel can be minimised: it has no
  /// [WxRibbonPanelOption.noAutoMinimise] style and a minimised size makes sense
  bool canAutoMinimise() {
    return (_flags & WxRibbonPanelOption.noAutoMinimise) == 0 &&
        _isFullySpecified( _minimisedSize );
  }

  // -------------------------------- Paint --------------------------------

  void _onPaint( WxPaintEvent evt ) {
    final dc = WxPaintDC( this );
    final art = _art;
    if (art == null) return;

    final size = getSize();
    final rect = WxRect( 0, 0, size.width, size.height );

    if (isMinimised()) {
      art.drawMinimisedPanel( dc, this, rect, _minimisedIconResized );
    } else {
      art.drawPanelBackground( dc, this, rect );
    }

    if (_itemFocused) {
      var focusRect = isMinimised() ? rect : _extButtonRect;
      if (isMinimised()) {
        final d = fromDIP( 3 );
        focusRect = WxRect( focusRect.x + d, focusRect.y + d,
            focusRect.width - 2 * d, focusRect.height - 2 * d );
      }
      if (focusRect.width > 0 && focusRect.height > 0) {
        wxGetRendererNative().drawFocusRect( this, dc, focusRect );
      }
    }

    // Keytips (bar.drawKeyTipsFor) are deferred
  }

  // ----------------------------- Size logic -----------------------------

  /// Returns true if the panel can take any size, only with [WxRibbonPanelOption.stretch]
  @override
  bool isSizingContinuous() {
    // A panel never scales continuously, even if all children do, because
    // it would look out of place next to non-continuous panels.
    //
    // wxRIBBON_PANEL_STRETCH allows the panel to fill the whole page
    // (e.g. a style list that should use the free space).
    return (_flags & WxRibbonPanelOption.stretch) != 0;
  }

  /// Returns the preferred size of the panel if the page has the size [parentSize]
  @override
  WxSize getBestSizeForParentSize( WxSize parentSize ) {
    if (!isShown()) {
      return WxSize( 0, 0 );
    }
    if (_hasFixedContent) {
      return _fixedPanelSize();
    }
    final children = _ribbonChildren( this );
    if (children.length == 1) {
      final win = children.first;
      if (win is WxRibbonControl) {
        final dc = WxInfoDC( this );
        final clientParentSize = _art!.getPanelClientSize( dc, this, parentSize ).size;
        final childSize = win.getBestSizeForParentSize( clientParentSize );
        final size = _art!.getPanelSize( dc, this, childSize ).size;
        dc.dispose();
        return size;
      }
    }
    return getSize();
  }

  @override
  WxSize doGetNextSmallerSize( int direction, WxSize relativeTo ) {
    final expanded = _expandedPanel;
    if (expanded != null) {
      // The next size depends on the children currently in the expanded panel
      return expanded.doGetNextSmallerSize( direction, relativeTo );
    }

    if (_hasFixedContent && _art != null) {
      // Fixed size or several children: the only smaller size is the minimised one
      if (canAutoMinimise()) {
        int w = _minimisedSize.width;
        int h = _minimisedSize.height;
        if (direction == wxHORIZONTAL) {
          h = relativeTo.height;
        } else if (direction == wxVERTICAL) {
          w = relativeTo.width;
        }
        return WxSize( w, h );
      }
      return relativeTo;
    }

    final art = _art;
    if (art != null) {
      final dc = WxInfoDC( this );
      final childRelative = art.getPanelClientSize( dc, this, relativeTo ).size;
      dc.dispose();
      WxSize smaller = WxSize( -1, -1 );
      bool minimise = false;

      if (_ribbonChildren( this ).length == 1) {
        // Simple (and more common) case: a single ribbon child
        final child = _ribbonChildren( this ).first;
        if (child is WxRibbonControl) {
          smaller = child.getNextSmallerSize( direction, childRelative );
          minimise = smaller == childRelative;
        }
      }

      if (minimise) {
        if (canAutoMinimise()) {
          int w = _minimisedSize.width;
          int h = _minimisedSize.height;
          if (direction == wxHORIZONTAL) {
            h = relativeTo.height;
          } else if (direction == wxVERTICAL) {
            w = relativeTo.width;
          }
          return WxSize( w, h );
        } else {
          return relativeTo;
        }
      }
      else if (_isFullySpecified( smaller )) {   // Fallback, if not (sizer / one child)
        final sizeDc = WxInfoDC( this );
        final size = art.getPanelSize( sizeDc, this, smaller ).size;
        sizeDc.dispose();
        return size;
      }
    }

    // Fallback: shrink by 20 % (or to the minimum size if larger)
    int curX = relativeTo.width;
    int curY = relativeTo.height;
    final minimum = getMinSize();
    if ((direction & wxHORIZONTAL) != 0) {
      curX = (curX * 4) ~/ 5;
      if (curX < minimum.width) {
        curX = minimum.width;
      }
    }
    if ((direction & wxVERTICAL) != 0) {
      curY = (curY * 4) ~/ 5;
      if (curY < minimum.height) {
        curY = minimum.height;
      }
    }
    return WxSize( curX, curY );
  }

  @override
  WxSize doGetNextLargerSize( int direction, WxSize relativeTo ) {
    final expanded = _expandedPanel;
    if (expanded != null) {
      // The next size depends on the children currently in the expanded panel
      return expanded.doGetNextLargerSize( direction, relativeTo );
    }

    if (isMinimisedAt( relativeTo )) {
      final current = relativeTo;
      final minSize = getMinNotMinimisedSize();
      if (direction == wxHORIZONTAL) {
        if (minSize.width > current.width && minSize.height == current.height) {
          return minSize;
        }
      } else if (direction == wxVERTICAL) {
        if (minSize.width == current.width && minSize.height > current.height) {
          return minSize;
        }
      } else if (direction == wxBOTH) {
        if (minSize.width > current.width && minSize.height > current.height) {
          return minSize;
        }
      }
    }

    if (_hasFixedContent) {
      // Fixed size (or several children): if the panel is minimised, the fixed size is the next
      // larger one. The height may be larger than the fixed height, because the page
      // gives all panels the same height (the sizer centres the content). There is
      // nothing larger than the fixed size.
      if (isMinimisedAt( relativeTo )) {
        final fixed = _fixedPanelSize();
        final w = ((direction & wxHORIZONTAL) != 0) ? fixed.width : relativeTo.width;
        final h = ((direction & wxVERTICAL) != 0) ? fixed.height : relativeTo.height;
        if (w > relativeTo.width || h > relativeTo.height) {
          return WxSize( max( w, relativeTo.width ), max( h, relativeTo.height ) );
        }
      }
      return relativeTo;
    }

    final art = _art;
    if (art != null) {
      final dc = WxInfoDC( this );
      final childRelative = art.getPanelClientSize( dc, this, relativeTo ).size;
      dc.dispose();
      WxSize larger = WxSize( -1, -1 );

      if (_ribbonChildren( this ).length == 1) {
        // Simple (and more common) case: a single ribbon child
        final child = _ribbonChildren( this ).first;
        if (child is WxRibbonControl) {
          larger = child.getNextLargerSize( direction, childRelative );
        }
      }

      if (_isFullySpecified( larger )) {   // Fallback, if not (sizer / one child)
        if (larger == childRelative) {
          return relativeTo;
        } else {
          final sizeDc = WxInfoDC( this );
          final size = art.getPanelSize( sizeDc, this, larger ).size;
          sizeDc.dispose();
          return size;
        }
      }
    }

    // Fallback: enlarge by 25 % (corresponds to a previous or later
    // shrinking by 20 %). Because of rounding errors this is not exactly
    // reversible; see comment in the original.
    int curX = relativeTo.width;
    int curY = relativeTo.height;
    if ((direction & wxHORIZONTAL) != 0) {
      curX = (curX * 5 + 3) ~/ 4;
    }
    if ((direction & wxVERTICAL) != 0) {
      curY = (curY * 5 + 3) ~/ 4;
    }
    return WxSize( curX, curY );
  }

  /// Returns the minimum size: the size of the minimised panel if it can be
  /// minimised, otherwise the minimum size of its content
  @override
  WxSize getMinSize() {
    if (!isShown()) {
      return WxSize( 0, 0 );
    }
    final expanded = _expandedPanel;
    if (expanded != null) {
      // The minimum size depends on the children currently in the expanded panel
      return expanded.getMinSize();
    }

    if (canAutoMinimise()) {
      return _minimisedSize;
    } else {
      return getMinNotMinimisedSize();
    }
  }

  /// Returns the minimum size of the panel without minimising it
  WxSize getMinNotMinimisedSize() {
    if (!isShown()) {
      return WxSize( 0, 0 );
    }
    if (_hasFixedContent) {
      return _fixedPanelSize();
    }
    if (_ribbonChildren( this ).length == 1) {
      // A single child fills the whole panel
      final child = _ribbonChildren( this ).first;
      final dc = WxInfoDC( this );
      final size = _art!.getPanelSize( dc, this, _ribbonMinSize( child ) ).size;
      dc.dispose();
      return size;
    }

    return super.getMinSize();
  }

  /// Returns the preferred size: the content in its preferred size plus border and label
  @override
  WxSize doGetBestSize() {
    if (_hasFixedContent) {
      return _fixedPanelSize();
    }
    if (_ribbonChildren( this ).length == 1) {
      // A single child fills the whole panel
      final child = _ribbonChildren( this ).first;
      final dc = WxInfoDC( this );
      final size = _art!.getPanelSize( dc, this, _ribbonBestSize( child ) ).size;
      dc.dispose();
      return size;
    }

    return super.doGetBestSize();
  }

  // --------------------------- Realize / Layout --------------------------

  /// Realizes the content and calculates the sizes of the panel
  @override
  bool realize() {
    bool status = true;

    // Bind hover events to new children (C++: addChild)
    final current = _ribbonChildren( this );
    _hoverChildren.removeWhere( (c) => !current.any( (k) => identical( k, c ) ) );
    for (final child in current) {
      _attachChildHover( child );
    }

    for (final child in _ribbonChildren( this )) {
      if (child is! WxRibbonControl) {
        continue;
      }
      if (!child.realize()) {
        status = false;
      }
    }

    WxSize minimumChildrenSize = WxSize( 0, 0 );

    // Reset before the calculation, because the old value
    // (if any) must not be used there.
    _smallestUnminimisedSize = WxSize( -1, -1 );

    if (_hasFixedContent) {
      minimumChildrenSize = _contentClientSize();
    } else if (_ribbonChildren( this ).length == 1) {
      minimumChildrenSize = _ribbonMinSize( _ribbonChildren( this ).first );
    }

    final art = _art;
    if (art != null) {
      final tempDc = WxInfoDC( this );

      _smallestUnminimisedSize = art.getPanelSize( tempDc, this, minimumChildrenSize ).size;

      final panelMinSize = getMinNotMinimisedSize();
      final m = art.getMinimisedPanelMinimumSize( tempDc, this );
      tempDc.dispose();
      _minimisedSize = m.size;
      _preferredExpandDirection = m.expandedPanelDirection;
      // C++: GetBitmap(GetPreferredBitmapSizeFor(this)), i.e. the bitmap matching this
      // window (DPI). The desired size from the art provider
      // is not used there either.
      _minimisedIconResized = _minimisedIcon?.getBitmapFor( this );
      if (_minimisedSize.width > panelMinSize.width &&
          _minimisedSize.height > panelMinSize.height) {
        // A minimised size that is above the minimum size of the children is pointless.
        _minimisedSize = WxSize( -1, -1 );
      }
      else {
        if ((art.flags & WxRibbonBarOption.flowVertical) != 0) {
          _minimisedSize = WxSize( panelMinSize.width, _minimisedSize.height );
        } else {
          _minimisedSize = WxSize( _minimisedSize.width, panelMinSize.height );
        }
      }
    }
    else {
      _minimisedSize = WxSize( -1, -1 );
    }

    return layout() && status;
  }

  /// Places the content in the current size of the panel
  @override
  bool layout() {
    if (isMinimised()) {
      // In the minimised state all children are invisible
      return true;
    }

    // Determine the client size of the panel
    final size = getSize();
    final dc = WxInfoDC( this );
    final client = _art!.getPanelClientSize( dc, this, size );
    dc.dispose();
    final position = client.clientOffset;
    final clientSize = client.size;

    final children = _ribbonChildren( this );
    if (_fixedClientSize != null && getSizer() != null) {
      // Fixed size: the children are arranged by the sizer of the panel (like in a
      // WxDialog). wxDart Web lays out sizers in layout(), which this method
      // overrides, so the base class has to do it.
      super.layout();
    } else if (children.length == 1) {
      // A single child fills the whole panel
      final child = children.first;
      child.setPositionAndSize( position.x, position.y, clientSize.width, clientSize.height );
    } else if (children.length > 1) {
      // Several children without sizer: moved into the client area as a block
      _placeChildren( position, clientSize );
    }

    if (hasExtButton()) {
      final buttonDc = WxInfoDC( this );
      _extButtonRect = _art!.getPanelExtButtonArea( buttonDc, this, WxRect( 0, 0, size.width, size.height ) );
      buttonDc.dispose();
    }

    return true;
  }

  // ------------------------------ Clicks ---------------------------------

  void _onMouseClick( WxMouseEvent evt ) {
    dismissKeyTips();

    if (isMinimised()) {
      if (_expandedPanel != null) {
        hideExpanded();
      } else {
        showExpanded();
      }
    }
    else if (isExtButtonHovered()) {
      doActivateExtButton();
    }
  }

  /// Does what a click on the extension button does: sends a
  /// [RibbonPanelExtButtonActivated](/wxdart/wxGetRibbonPanelExtButtonActivatedEventType.html) event
  void doActivateExtButton() {
    final notification = WxRibbonPanelEvent(
        wxGetRibbonPanelExtButtonActivatedEventType(), getId(), this );
    notification.setEventObject( this );
    processEvent( notification );
  }

  // ------------------------- Keyboard focus (simple part) ---------------

  @override
  bool hasFocusableItems() => isMinimised() || hasExtButton();

  @override
  bool focusFirstItem() {
    if (!hasFocusableItems()) return false;
    _itemFocused = true;
    refresh();
    return true;
  }

  @override
  bool focusLastItem() => focusFirstItem();

  @override
  void clearFocusedItem() {
    if (_itemFocused) {
      _itemFocused = false;
      refresh();
    }
  }

  /// Appends the controls of this panel that can be reached with the
  /// keyboard to [controls]
  void appendFocusableControls( List<WxRibbonControl> controls ) {
    if (isMinimised()) {
      // The children are all hidden, the panel is the only item.
      controls.add( this );
      return;
    }

    for (final child in _ribbonChildren( this )) {
      if (child is WxRibbonControl && child.isShown() && child.hasFocusableItems()) {
        controls.add( child );
      }
    }

    // The extension button is at the end, behind the content of the panel.
    if (hasExtButton()) {
      controls.add( this );
    }
  }

  @override
  void activateFocusedItem( {bool dropdown = false} ) {
    if (dropdown || !_itemFocused) return;

    if (isMinimised()) {
      if (_expandedPanel != null) {
        hideExpanded();
      } else {
        showExpanded();
        // TODO (keyboard navigation): set focus to the first item in the popup
        // (FocusFirstItemIn from control.cpp)
      }
    }
    else if (hasExtButton()) {
      doActivateExtButton();
    }
  }

  // ------------------------------ Expanded panel ---------------------

  /// Shows the content of a minimised panel in a popup below it, as after a
  /// click on the minimised panel.
  ///
  /// Returns false if the panel is not minimised or the popup is already open.
  bool showExpanded() {
    if (!isMinimised()) {
      return false;
    }
    if (_expandedDummy != null || _expandedPanel != null) {
      return false;
    }

    var size = getBestSize();

    // Special case for flexible panel layout, where getBestSize does not work
    if ((getFlags() & WxRibbonPanelOption.flexible) != 0) {
      size = getBestSizeForParentSize( WxSize( 400, 1000 ) );
    }

    final screenPos = clientToScreen( WxPoint( 0, 0 ) );
    final mySize = getSize();
    final posRect = _getExpandedPosition(
        WxRect( screenPos.x, screenPos.y, mySize.width, mySize.height ),
        size, _preferredExpandDirection );

    // A top-level window that contains the expanded panel
    // The popup needs a parent (otherwise a crash in both ports). It is attached
    // to the top-level window, not to the panel: otherwise it would be a child of this panel
    // and would be counted when counting the children (one child fills the panel).
    // wxPU_CONTAINS_CONTROLS: on Windows, native controls in it (a combo box)
    // get the focus only with this flag.
    final container = WxPopupTransientWindow( _ribbonTopLevel( this ),
        flags: wxBORDER_NONE | wxPU_CONTAINS_CONTROLS );
    // WxPopupWindow.position(origin, size) sets left/top to origin + size.
    // Therefore the target position is passed here as origin and a zero size.
    // ATTENTION: The overlay works in coordinates of the app window, not of the screen.
    container.position( WxPoint( posRect.x, posRect.y ), WxSize( 0, 0 ) );
    container.setSize( size );

    final expanded = WxRibbonPanel( container,
        label: getLabel(), minimisedIcon: _minimisedIcon,
        pos: WxPoint( 0, 0 ), size: size, style: _flags );
    _expandedPanel = expanded;

    expanded.setArtProvider( _art! );
    expanded._expandedDummy = this;
    expanded._extButtonKeyTip = _extButtonKeyTip;
    expanded._keyTip = _keyTip;

    // Move all children to the new panel.
    // Conceptually it would be simpler to reparent the whole panel into the
    // container and insert a new panel here. But then, when resetting, the panel
    // would be at a different position in the children list of the
    // page and would get a new position.
    // Note: no iterators, because the behaviour when emptying the
    // container during iteration is undefined.
    while (_ribbonChildren( this ).isNotEmpty) {
      final child = _ribbonChildren( this ).first;
      _detachChildHover( child );
      child.reparent( expanded );
      child.show();
    }

    expanded.realize();
    refresh();

    // A click next to the popup closes it: WxPopupTransientWindow does that
    // itself and sends the dismiss event for it. Focus events are not needed.
    container.bindPopupWindowDismissEvent( (WxNotifyEvent event) {
      if (_expandedPanel == null) {
        return;   // already closed via _onMouseClick
      }
      // The click next to the popup is consumed by the popup and does not arrive anywhere
      // else (not even at the minimised panel).
      hideExpanded( dismissed: true );
    }, container.getId() );

    container.popup( null );

    return true;
  }

  /// Closes the popup of a minimised panel and moves its content back.
  ///
  /// Returns false if no popup was open.
  bool hideExpanded( {bool dismissed = false} ) {
    final dummy = _expandedDummy;
    if (dummy == null) {
      final expanded = _expandedPanel;
      if (expanded != null) {
        return expanded.hideExpanded( dismissed: dismissed );
      } else {
        return false;
      }
    }

    // Already (or just now) collapsed: the popup may only be destroyed once
    // (in C++ a double Destroy() is an error). The dummy only refers
    // to this panel as long as the popup is still open.
    if (!identical( dummy._expandedPanel, this )) {
      return false;
    }

    // The children keep the state of the item that had the keyboard focus.
    _focusedControl?.clearFocusedItem();
    clearFocusedItem();

    // Keep keytips set during the expansion.
    dummy._extButtonKeyTip = _extButtonKeyTip;
    dummy._keyTip = _keyTip;

    // Move the children back to the original panel
    // (note as above: no iterators)
    while (_ribbonChildren( this ).isNotEmpty) {
      final child = _ribbonChildren( this ).first;
      _detachChildHover( child );
      child.reparent( dummy );
      // C++ hides the children here and shows them only when the panel
      // changes from minimised to not minimised (in its size handler). If
      // that change happened while the popup was open (e.g. the window
      // became wider), the children would stay hidden: show them if the
      // panel is not minimised any more.
      child.show( show: !dummy.isMinimised() );
    }

    dummy._expandedPanel = null;
    dummy.realize();
    dummy.refresh();
    // C++: GetParent()->Destroy(). dismiss() only hides the popup and does not
    // destroy it. It is destroyed once (the popup takes this panel with it);
    // wxDart runs the destroy() of the popup like C++ only in the next idle.
    final parent = getParent();
    if (parent is WxPopupTransientWindow && !dismissed) {
      parent.dismiss();
    }
    parent?.destroy();

    return true;
  }

  // ------------------------------ Position -------------------------------

  /// Determines the position of the expanded panel (in screen coordinates).
  ///
  /// Strategy:
  /// 1) Determine the primary position based on the desired direction
  /// 2) Move the position so that it lies entirely within one display
  ///    (with one monitor within the display area, with several, without
  ///    spreading it over more than one display)
  /// 2.1) Move along the primary axis
  /// 2.2) Move along the secondary axis
  ///
  /// Without WxDisplay: only the area (0, 0, wxSYS_SCREEN_X, wxSYS_SCREEN_Y)
  /// is taken into account. A panel on another monitor (native backend)
  /// therefore stays at the calculated position without being moved.
  static WxRect _getExpandedPosition( WxRect panel, WxSize expandedSize, int direction ) {
    int posX;
    int posY;
    bool primaryX = false;
    int secondaryX = 0;
    int secondaryY = 0;

    if (direction == wxNORTH) {
      posX = panel.x + (panel.width - expandedSize.width) ~/ 2;
      posY = panel.y - expandedSize.height;
      primaryX = true;
      secondaryY = 1;
    }
    else if (direction == wxEAST) {
      posX = _right( panel );
      posY = panel.y + (panel.height - expandedSize.height) ~/ 2;
      secondaryX = -1;
    }
    else if (direction == wxSOUTH) {
      posX = panel.x + (panel.width - expandedSize.width) ~/ 2;
      posY = _bottom( panel );
      primaryX = true;
      secondaryY = -1;
    }
    else {   // wxWEST and everything else
      posX = panel.x - expandedSize.width;
      posY = panel.y + (panel.height - expandedSize.height) ~/ 2;
      secondaryX = 1;
    }
    final expanded = WxRect( posX, posY, expandedSize.width, expandedSize.height );

    var best = expanded;
    int bestDistance = 0x7fffffff;   // INT_MAX

    // wxDart has no WxDisplay (Flutter runs in a single window).
    // The only "display" is the screen size from WxSystemSettings.
    // If it is unknown (0), the position is not adjusted.
    final settings = wxGetSystemSettings();
    final screenWidth = settings.getMetric( wxSYS_SCREEN_X );
    final screenHeight = settings.getMetric( wxSYS_SCREEN_Y );
    if (screenWidth <= 0 || screenHeight <= 0) {
      return expanded;
    }
    final displays = <WxRect>[ WxRect( 0, 0, screenWidth, screenHeight ) ];

    for (final display in displays) {
      if (_containsRect( display, expanded )) {
        return expanded;
      }
      else if (_intersects( display, expanded )) {
        int newX = expanded.x;
        int newY = expanded.y;
        int distance = 0;

        if (primaryX) {
          if (_right( expanded ) > _right( display )) {
            distance = _right( expanded ) - _right( display );
            newX -= distance;
          }
          else if (expanded.x < display.x) {
            distance = display.x - expanded.x;
            newX += distance;
          }
        }
        else {
          if (_bottom( expanded ) > _bottom( display )) {
            distance = _bottom( expanded ) - _bottom( display );
            newY -= distance;
          }
          else if (expanded.y < display.y) {
            distance = display.y - expanded.y;
            newY += distance;
          }
        }

        var newRect = WxRect( newX, newY, expanded.width, expanded.height );
        if (!_containsRect( display, newRect )) {
          // Moving along the primary axis was not enough:
          // now try the secondary axis.
          final dx = secondaryX * (panel.width + expandedSize.width);
          final dy = secondaryY * (panel.height + expandedSize.height);
          newRect = WxRect( newRect.x + dx, newRect.y + dy, newRect.width, newRect.height );

          // Squaring makes secondary moves more expensive (and also prevents
          // negative costs)
          distance += dx * dx + dy * dy;
        }
        if (_containsRect( display, newRect ) && distance < bestDistance) {
          best = newRect;
          bestDistance = distance;
        }
      }
    }

    return best;
  }

  /// Hides the panels of the ribbon bar again if they are only shown
  /// temporarily, see [WxRibbonBar.hideIfExpanded]
  void hideIfExpanded() {
    final containingPage = getParent();
    if (containingPage is WxRibbonPage) {
      containingPage.hideIfExpanded();
    }
  }
}
