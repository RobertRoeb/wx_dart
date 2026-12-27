// ---------------------------------------------------------------------------
// Name:        ribbon_page.dart
// Name:        src/ribbon/page.cpp from wxWidgets
// Purpose:     Container for ribbon-bar-style interface panels
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- WxRibbonPageScrollButton ----------------------

// The scroll buttons must be real windows (and not drawn onto the page),
// so that they lie above the children of the page. They are therefore
// children of the ribbon bar and siblings of the page.
//
// Prerequisite: The constructor of [WxRibbonControl] optionally takes pos,
// size and style (C++: wxRibbonControl(parent, id, pos, size, style)).

/// Scroll button of a [WxRibbonPage], created by the page itself when the
/// panels do not fit. There is no need to use this class directly.
class WxRibbonPageScrollButton extends WxRibbonControl {
  WxRibbonPageScrollButton( WxRibbonPage sibling,
      { int id = wxID_ANY, WxPoint? pos, WxSize? size, int style = 0 } )
      : super( sibling.getParent()!, id, pos: pos, size: size, style: wxBORDER_NONE )
  {
    _sibling = sibling;
    _flags = (style & WxRibbonScrollButtonStyle.directionMask) |
        WxRibbonScrollButtonStyle.forPage;
    _bindEvents();
  }

  late final WxRibbonPage _sibling;
  late int _flags;

  // The names of the bind... methods are assumed and may need to be adjusted.
  void _bindEvents() {
    bindPaintEvent( _onPaint );
    bindEnterWindowEvent( _onMouseEnter );
    bindLeaveWindowEvent( _onMouseLeave );
    bindLeftDownEvent( _onMouseDown );
    bindLeftUpEvent( _onMouseUp );
  }

  void _onPaint( WxPaintEvent evt ) {
    final dc = WxPaintDC( this );
    final art = _art;
    if (art != null) {
      final size = getSize();
      art.drawScrollButton( dc, this, WxRect( 0, 0, size.width, size.height ), _flags );
    }
  }

  void _onMouseEnter( WxMouseEvent evt ) {
    _flags |= WxRibbonScrollButtonStyle.hovered;
    refresh();
  }

  void _onMouseLeave( WxMouseEvent evt ) {
    _flags &= ~WxRibbonScrollButtonStyle.hovered;
    _flags &= ~WxRibbonScrollButtonStyle.active;
    refresh();
  }

  void _onMouseDown( WxMouseEvent evt ) {
    _flags |= WxRibbonScrollButtonStyle.active;
    refresh();
  }

  void _onMouseUp( WxMouseEvent evt ) {
    if ((_flags & WxRibbonScrollButtonStyle.active) != 0) {
      _flags &= ~WxRibbonScrollButtonStyle.active;
      refresh();

      switch (_flags & WxRibbonScrollButtonStyle.directionMask) {
        case WxRibbonScrollButtonStyle.down:
        case WxRibbonScrollButtonStyle.right:
          _sibling.scrollSections( 1 );
          break;
        case WxRibbonScrollButtonStyle.up:
        case WxRibbonScrollButtonStyle.left:
          _sibling.scrollSections( -1 );
          break;
        default:
          break;
      }
    }
  }
}

// ------------------------------ WxRibbonPage -----------------------------

// Implementation notes:
// Container for ribbon-bar-style interface panels
//
// PORT STATUS: page.cpp completely ported (as of master, without accessibility).
//
// Deferred: accessibility (wxRibbonPageAccessible).

/// A page of a [WxRibbonBar]. Each page has a tab in the ribbon bar and contains
/// a row of [WxRibbonPanel]s.
///
/// The page is created with the ribbon bar as its parent and adds itself to it.
/// The first page becomes the active page. The panels are created with the page
/// as their parent.
///
/// If the panels do not fit, the page first makes them smaller and minimises
/// some of them (see [WxRibbonPanel]). If that is not enough, it shows scroll
/// buttons.
///
/// Example usage:
/// ```dart
/// final ribbon = WxRibbonBar( this );
/// final page = WxRibbonPage( ribbon, label: "View", icon: viewBundle );
/// final panel = WxRibbonPanel( page, label: "Appearance" );
/// ```
///
/// Panels
/// * [getPanelCount]
/// * [getPanel]
/// * [getPanelById]
/// * [dismissExpandedPanel]
///
/// Label and icon
/// * [setLabel]
/// * [getLabel]
/// * [getIcon]
/// * [getIconBundle]
///
/// Scrolling
/// * [scrollLines]
/// * [scrollPixels]
/// * [scrollSections]
class WxRibbonPage extends WxRibbonControl {
  /// Creates the page and adds it to the ribbon bar [parent].
  ///
  /// [label] is shown in the tab, [icon] in the tab if the ribbon has the
  /// style [WxRibbonBarOption.showPageIcons].
  WxRibbonPage( WxRibbonBar parent,
      { int id = wxID_ANY, String label = '', WxBitmapBundle? icon, int style = 0 } )
      : super( parent, id, style: wxBORDER_NONE )
  {
    _commonInit( parent, label, icon );
  }

  // ------------------------------ State --------------------------------

  final List<WxRibbonControl> _collapseStack = [];
  WxBitmapBundle? _icon;
  WxSize _oldSize = WxSize( 0, 0 );

  // The scroll buttons are siblings of the page, not children (see above)
  WxRibbonPageScrollButton? _scrollLeftBtn;
  WxRibbonPageScrollButton? _scrollRightBtn;

  /// Replaces m_size_calc_array / m_size_calc_array_size (length = number of children)
  List<WxSize> _sizeCalcArray = [];
  int _scrollAmount = 0;
  int _scrollAmountLimit = 0;
  int _sizeInMajorAxisForChildren = 0;
  bool _scrollButtonsVisible = false;
  // Size in the minor axis of the last layout, see layout()
  int _lastMinorAxisSize = -1;

  void _commonInit( WxRibbonBar bar, String label, WxBitmapBundle? icon ) {
    setLabel( label );
    _icon = icon;
    _scrollLeftBtn = null;
    _scrollRightBtn = null;
    _sizeCalcArray = [];
    _scrollAmount = 0;
    _scrollButtonsVisible = false;

    _bindEvents();
    bar._addPage( this );
  }

  // The names of the bind... methods are assumed and may need to be adjusted.
  void _bindEvents() {
    bindPaintEvent( _onPaint );
    bindSizeEvent( _onSize );
    bindDPIChangedEvent( _onDPIChanged );
    bindSysColourChangedEvent( _onSysColourChanged );
  }

  // --------------------------- Art provider / icon ------------------------

  /// Sets the art provider, done by [WxRibbonBar.setArtProvider]
  @override
  void setArtProvider( WxRibbonArtProvider art ) {
    _art = art;

    _ribbonSetArtInChildren( this, art );

    // The scroll buttons are not children of the page, but use the same
    // art provider and therefore must be updated as well.
    _scrollLeftBtn?.setArtProvider( art );
    _scrollRightBtn?.setArtProvider( art );
  }

  /// Returns the icon in the size for the resolution of the window, or null
  WxBitmap? getIcon() => _icon?.getBitmapFor( this );

  /// Returns the icon as given in the constructor, or null
  WxBitmapBundle? getIconBundle() => _icon;

  // ------------------------------ Helpers ----------------------------------

  static int _sizeInOrientation( WxSize size, int orientation ) {
    if (orientation == wxHORIZONTAL) return size.width;
    if (orientation == wxVERTICAL) return size.height;
    if (orientation == wxBOTH) return size.width * size.height;
    return 0;
  }

  /// Returns [rect] enlarged by the scroll buttons, if they are shown.
  /// Used by art providers to draw the background below the scroll buttons.
  WxRect adjustRectToIncludeScrollButtons( WxRect rect ) {
    int x = rect.x, y = rect.y, width = rect.width, height = rect.height;

    if (_scrollButtonsVisible) {
      final left = _scrollLeftBtn;
      final right = _scrollRightBtn;
      if (getMajorAxis() == wxVERTICAL) {
        if (left != null) {
          y -= left.getSize().height;
          height += left.getSize().height;
        }
        if (right != null) {
          height += right.getSize().height;
        }
      } else {
        if (left != null) {
          x -= left.getSize().width;
          width += left.getSize().width;
        }
        if (right != null) {
          width += right.getSize().width;
        }
      }
    }
    return WxRect( x, y, width, height );
  }

  /// Returns the direction in which the panels are placed: wxHORIZONTAL or,
  /// with [WxRibbonBarOption.flowVertical], wxVERTICAL
  int getMajorAxis() {
    final art = _art;
    if (art != null && (art.flags & WxRibbonBarOption.flowVertical) != 0) {
      return wxVERTICAL;
    }
    return wxHORIZONTAL;
  }

  // -------------------------------- Paint ---------------------------------

  void _onPaint( WxPaintEvent evt ) {
    // The page only draws its background (the panels draw the foreground).
    final dc = WxPaintDC( this );
    final size = getSize();
    final rect = adjustRectToIncludeScrollButtons( WxRect( 0, 0, size.width, size.height ) );
    _art!.drawPageBackground( dc, this, rect );
  }

  // -------------------------------- Scrolling ------------------------------

  /// Scrolls the panels by [lines] steps of 8 pixels, if the page shows scroll buttons
  bool scrollLines( int lines ) => scrollPixels( lines * 8 );

  /// Scrolls the panels by [pixels], if the page shows scroll buttons.
  ///
  /// Returns false if the page cannot scroll further in that direction.
  bool scrollPixels( int pixels ) {
    if (pixels < 0) {
      if (_scrollAmount == 0) return false;
      if (_scrollAmount < -pixels) pixels = -_scrollAmount;
    }
    else if (pixels > 0) {
      if (_scrollAmount == _scrollAmountLimit) return false;
      if (_scrollAmount + pixels > _scrollAmountLimit) {
        pixels = _scrollAmountLimit - _scrollAmount;
      }
    }
    else {
      return false;
    }

    _scrollAmount += pixels;

    final horizontal = getMajorAxis() == wxHORIZONTAL;
    for (final child in _ribbonChildren( this )) {
      final pos = child.getPosition();
      int x = pos.x, y = pos.y;
      if (horizontal) {
        x -= pixels;
      } else {
        y -= pixels;
      }
      child.setPosition( WxPoint( x, y ) );
    }

    if (_showScrollButtons()) {
      _doActualLayout();
    }

    refresh();
    return true;
  }

  /// Scrolls by one panel: [sections] is 1 (forward) or -1 (backward).
  /// A partially visible panel becomes fully visible first.
  bool scrollSections( int sections ) {
    // Currently only -1 and 1 are valid for left and right respectively.
    final scrollForward = sections >= 1;

    // If something is partially visible, scrolling is done so that it becomes
    // fully visible. Otherwise it scrolls to the next element. scrollPixels
    // is corrected if it would scroll too far.

    // At least as much as scrollLines(1):
    final minscroll = sections * 8;

    int pixels = 0;

    // The page edge at which elements appear
    int scrollpos = 0;

    final majorAxis = getMajorAxis();
    int gap = 0;
    final size = getSize();

    if (majorAxis == wxHORIZONTAL) {
      gap = _art!.getMetric( WxRibbonArt.panelXSeparationSize );
      if (scrollForward) {
        scrollpos = size.width - _art!.getMetric( WxRibbonArt.pageBorderRightSize );
      } else {
        scrollpos = _art!.getMetric( WxRibbonArt.pageBorderLeftSize );
      }
    } else {
      gap = _art!.getMetric( WxRibbonArt.panelYSeparationSize );
      if (scrollForward) {
        scrollpos = size.height - _art!.getMetric( WxRibbonArt.pageBorderBottomSize );
      } else {
        scrollpos = _art!.getMetric( WxRibbonArt.pageBorderTopSize );
      }
    }

    // Find the child that is partially visible or lies directly behind the scroll position
    final children = _ribbonChildren( this );
    final ordered = scrollForward ? children : children.reversed.toList();
    for (final child in ordered) {
      final childSize = child.getSize();
      final childPos = child.getPosition();

      int pos0, pos1;
      if (majorAxis == wxHORIZONTAL) {
        pos0 = childPos.x;
        pos1 = childPos.x + childSize.width + gap;
      } else {
        pos0 = childPos.y;
        pos1 = childPos.y + childSize.height + gap;
      }

      if (scrollpos >= pos0 && scrollpos <= pos1) {
        // This section is partially visible: scroll until it is fully visible
        if (scrollForward) {
          pixels += pos1 - scrollpos;
        } else {
          pixels += pos0 - scrollpos;
        }
        if (pixels.abs() >= minscroll.abs()) break;
      }

      if (scrollpos <= pos0 && scrollForward) {
        // This section is the next one: scroll the whole width
        pixels += pos1 - pos0;
        break;
      }

      if (scrollpos >= pos1 && !scrollForward) {
        pixels += pos0 - pos1;
        break;
      }
    }

    // Last safety check, should not be necessary, but does no harm
    if (pixels == 0) {
      pixels = minscroll;
    }
    if (pixels * minscroll < 0) {
      pixels = -pixels;
    }

    return scrollPixels( pixels );
  }

  // ------------------------------- Size ----------------------------------

  /// Sets position and size of the page and places the scroll buttons, if
  /// shown, next to it. Called by the ribbon bar.
  void setSizeWithScrollButtonAdjustment( int x, int y, int width, int height ) {
    if (_scrollButtonsVisible) {
      final left = _scrollLeftBtn;
      final right = _scrollRightBtn;
      if (getMajorAxis() == wxHORIZONTAL) {
        if (left != null) {
          final w = left.getSize().width;
          left.setPosition( WxPoint( x, y ) );
          x += w;
          width -= w;
        }
        if (right != null) {
          final w = right.getSize().width;
          width -= w;
          right.setPosition( WxPoint( x + width, y ) );
        }
      } else {
        if (left != null) {
          final h = left.getSize().height;
          left.setPosition( WxPoint( x, y ) );
          y += h;
          height -= h;
        }
        if (right != null) {
          final h = right.getSize().height;
          height -= h;
          right.setPosition( WxPoint( x, y + height ) );
        }
      }
    }

    if (width < 0) width = 0;
    if (height < 0) height = 0;

    setPositionAndSize( x, y, width, height );
  }

  void _onSize( WxSizeEvent evt ) {
    var newSize = evt.getSize();

    // C++: wxRibbonPage::DoSetSize remembers the last set size in the
    // flow direction (including the scroll buttons) for layout(). If a
    // size change makes the scroll buttons visible, the page is scaled
    // again; this can (MSW) lead to wrongly reported sizes. In wxDart
    // doSetSize() cannot be overridden, therefore it is done here, with
    // the size from the event.
    final left = _scrollLeftBtn;
    final right = _scrollRightBtn;
    if (getMajorAxis() == wxHORIZONTAL) {
      _sizeInMajorAxisForChildren = newSize.width;
      if (_scrollButtonsVisible) {
        if (left != null) _sizeInMajorAxisForChildren += left.getSize().width;
        if (right != null) _sizeInMajorAxisForChildren += right.getSize().width;
      }
    } else {
      _sizeInMajorAxisForChildren = newSize.height;
      if (_scrollButtonsVisible) {
        if (left != null) _sizeInMajorAxisForChildren += left.getSize().height;
        if (right != null) _sizeInMajorAxisForChildren += right.getSize().height;
      }
    }

    if (_art != null) {
      // C++: Refresh(true, &invalid_rect) with the area from
      // getPageBackgroundRedrawArea. wxDart has no partial refresh,
      // so the whole window is redrawn.
      refresh();
    }
    _oldSize = newSize;

    if (newSize.width > 0 && newSize.height > 0) {
      layout();
    } else {
      // Without an area no layout is needed
      newSize = WxSize( 0, 0 );
    }

    evt.skip();
  }

  void _onDPIChanged( WxDPIChangedEvent event ) {
    realize();
    event.skip();
  }

  void _onSysColourChanged( WxSysColourChangedEvent event ) {
    event.skip();
    _art?.updateColoursFromSystem();
    refresh();
  }

  // ------------------------------- Children ---------------------------------

  // C++: removeChild() is overridden and removes the child from the
  // collapse stack. In wxDart removeChild() cannot be overridden,
  // so removed panels are filtered out before the stack is used.
  void _pruneCollapseStack() {
    final children = _ribbonChildren( this );
    _collapseStack.removeWhere( (item) => !children.any( (c) => identical( c, item ) ) );
  }

  /// Realizes all panels and calculates the layout of the page
  @override
  bool realize() {
    bool status = true;

    _collapseStack.clear();

    for (final child in _ribbonChildren( this )) {
      if (child is! WxRibbonControl) continue;
      if (!child.realize()) {
        status = false;
      }
    }

    _populateSizeCalcArray( (WxWindow w) => w.getMinSize() );

    return _doActualLayout() && status;
  }

  /// C++ gets a pointer to a wxWindow member function here
  /// (GetMinSize or GetSize); in Dart a function is passed.
  void _populateSizeCalcArray( WxSize Function( WxWindow ) getSizeOf ) {
    final art = _art!;
    final size = getSize();
    final parentSize = WxSize(
        size.width - art.getMetric( WxRibbonArt.pageBorderLeftSize )
                   - art.getMetric( WxRibbonArt.pageBorderRightSize ),
        size.height - art.getMetric( WxRibbonArt.pageBorderTopSize )
                    - art.getMetric( WxRibbonArt.pageBorderBottomSize ) );

    final children = _ribbonChildren( this );
    if (_sizeCalcArray.length != children.length) {
      _sizeCalcArray = List<WxSize>.generate( children.length, (_) => WxSize( 0, 0 ) );
    }

    for (int i = 0; i < children.length; ++i) {
      final child = children[i];
      if (child is WxRibbonPanel && (child.getFlags() & WxRibbonPanelOption.flexible) != 0) {
        _sizeCalcArray[i] = child.getBestSizeForParentSize( parentSize );
      } else {
        _sizeCalcArray[i] = getSizeOf( child );
      }
    }
  }

  /// Places the panels in the current size of the page
  @override
  bool layout() {
    if (_ribbonChildren( this ).isEmpty) {
      return true;
    }
    // Deviation from C++: the sizes of the panels in the major axis depend
    // on the size in the minor axis (a minimised panel can only be expanded
    // if its content fits in the height of the page). If that changed, e.g.
    // when the ribbon becomes higher in touch mode, the current sizes are
    // no longer a valid start: begin with the minimum sizes, as realize()
    // does, and not with the current sizes, which C++ keeps.
    final size = getSize();
    final minorAxisSize = getMajorAxis() == wxHORIZONTAL ? size.height : size.width;
    if (minorAxisSize != _lastMinorAxisSize && _lastMinorAxisSize != -1) {
      _collapseStack.clear();
      _populateSizeCalcArray( (WxWindow w) => w.getMinSize() );
    } else {
      _populateSizeCalcArray( (WxWindow w) => w.getSize() );
    }
    return _doActualLayout();
  }

  bool _doActualLayout() {
    final art = _art!;
    int originX = art.getMetric( WxRibbonArt.pageBorderLeftSize );
    int originY = art.getMetric( WxRibbonArt.pageBorderTopSize );
    final majorAxis = getMajorAxis();
    final horizontal = majorAxis == wxHORIZONTAL;

    int gap;
    int minorAxisSize;
    int availableSpace;

    if (horizontal) {
      gap = art.getMetric( WxRibbonArt.panelXSeparationSize );
      minorAxisSize = getSize().height - originY - art.getMetric( WxRibbonArt.pageBorderBottomSize );
      availableSpace = _sizeInMajorAxisForChildren - art.getMetric( WxRibbonArt.pageBorderRightSize ) - originX;
    } else {
      gap = art.getMetric( WxRibbonArt.panelYSeparationSize );
      minorAxisSize = getSize().width - originX - art.getMetric( WxRibbonArt.pageBorderRightSize );
      availableSpace = _sizeInMajorAxisForChildren - art.getMetric( WxRibbonArt.pageBorderBottomSize ) - originY;
    }
    if (minorAxisSize < 0) minorAxisSize = 0;
    _lastMinorAxisSize = horizontal ? getSize().height : getSize().width;

    for (int i = 0; i < _sizeCalcArray.length; ++i) {
      final s = _sizeCalcArray[i];
      if (horizontal) {
        availableSpace -= s.width;
        _sizeCalcArray[i] = WxSize( s.width, minorAxisSize );
      } else {
        availableSpace -= s.height;
        _sizeCalcArray[i] = WxSize( minorAxisSize, s.height );
      }
      if (i != 0) availableSpace -= gap;
    }

    bool todoHideScrollButtons = false;
    bool todoShowScrollButtons = false;

    if (availableSpace >= 0) {
      if (_scrollButtonsVisible) todoHideScrollButtons = true;
      if (availableSpace > 0) _expandPanels( majorAxis, availableSpace );
    }
    else {
      if (_scrollButtonsVisible) {
        // Scroll buttons are already visible: shrinking further is not possible
        _scrollAmountLimit = -availableSpace;
        if (_scrollAmount > _scrollAmountLimit) {
          _scrollAmount = _scrollAmountLimit;
          todoShowScrollButtons = true;
        }
      }
      else {
        final sizeBefore = _sizeOfPanels( majorAxis );
        if (!_collapsePanels( majorAxis, -availableSpace )) {
          _scrollAmount = 0;
          _scrollAmountLimit = -availableSpace;
          todoShowScrollButtons = true;
        }
        else {
          // Deviation from C++: collapsing the largest panel (often to its
          // minimised size) may free much more space than needed, which C++
          // leaves empty. Give the rest to panels that fit in it again.
          final leftOver = availableSpace + sizeBefore - _sizeOfPanels( majorAxis );
          if (leftOver > 0) _expandPanels( majorAxis, leftOver );
        }
      }
    }

    if (_scrollButtonsVisible) {
      if (horizontal) {
        originX -= _scrollAmount;
        if (_scrollLeftBtn != null) originX -= _scrollLeftBtn!.getSize().width;
      } else {
        originY -= _scrollAmount;
        if (_scrollLeftBtn != null) originY -= _scrollLeftBtn!.getSize().height;
      }
    }

    final children = _ribbonChildren( this );
    for (int i = 0; i < children.length; ++i) {
      final child = children[i];
      final w = _sizeCalcArray[i].width;
      final h = _sizeCalcArray[i].height;

      child.setPositionAndSize( originX, originY, w, h );

      if (horizontal) {
        originX += w + (child.isShown() ? gap : 0);
      } else {
        originY += h + (child.isShown() ? gap : 0);
      }
    }

    if (todoShowScrollButtons) {
      _showScrollButtons();
    } else if (todoHideScrollButtons) {
      _hideScrollButtons();
    } else if (_scrollButtonsVisible) {
      _showScrollButtons();
    }

    refresh();
    return true;
  }

  /// Shows or hides the page and its scroll buttons. Done by the ribbon bar
  /// when the active page changes.
  @override
  void show( { bool show = true } ) {
    _scrollLeftBtn?.show( show: show );
    _scrollRightBtn?.show( show: show );
    super.show( show: show );
  }

  // ---------------------------- Scroll buttons ----------------------------

  void _hideScrollButtons() {
    _scrollAmount = 0;
    _scrollAmountLimit = 0;
    _showScrollButtons();
  }

  /// Returns true if a button was created or destroyed
  /// (the page then has to be repositioned by the bar)
  bool _showScrollButtons() {
    bool showLeft = true;
    bool showRight = true;
    bool reposition = false;

    if (_scrollAmount == 0) {
      showLeft = false;
    }
    if (_scrollAmount >= _scrollAmountLimit) {
      showRight = false;
      _scrollAmount = _scrollAmountLimit;
    }

    _scrollButtonsVisible = showLeft || showRight;

    if (showLeft) {
      final tempDc = WxInfoDC( this );
      WxSize size;
      int direction;

      if (getMajorAxis() == wxHORIZONTAL) {
        direction = WxRibbonScrollButtonStyle.left;
        size = _art!.getScrollButtonMinimumSize( tempDc, getParent()!, direction );
        size = WxSize( size.width, getSize().height );
      } else {
        direction = WxRibbonScrollButtonStyle.up;
        size = _art!.getScrollButtonMinimumSize( tempDc, getParent()!, direction );
        size = WxSize( getSize().width, size.height );
      }
      tempDc.dispose();

      if (_scrollLeftBtn != null) {
        _scrollLeftBtn!.setSize( size );
      } else {
        _scrollLeftBtn = WxRibbonPageScrollButton( this,
            id: wxID_ANY, pos: getPosition(), size: size, style: direction );
        reposition = true;
      }

      if (!isShown()) {
        _scrollLeftBtn!.hide();
      }
    }
    else {
      if (_scrollLeftBtn != null) {
        _scrollLeftBtn!.destroy();
        _scrollLeftBtn = null;
        reposition = true;
      }
    }

    if (showRight) {
      final tempDc = WxInfoDC( this );
      WxSize size;
      int direction;

      if (getMajorAxis() == wxHORIZONTAL) {
        direction = WxRibbonScrollButtonStyle.right;
        size = _art!.getScrollButtonMinimumSize( tempDc, getParent()!, direction );
        size = WxSize( size.width, getSize().height );
      } else {
        direction = WxRibbonScrollButtonStyle.down;
        size = _art!.getScrollButtonMinimumSize( tempDc, getParent()!, direction );
        size = WxSize( getSize().width, size.height );
      }
      tempDc.dispose();

      final pos = getPosition();
      final mySize = getSize();
      final initialPos = WxPoint( pos.x + mySize.width - size.width,
                                  pos.y + mySize.height - size.height );

      if (_scrollRightBtn != null) {
        _scrollRightBtn!.setSize( size );
      } else {
        _scrollRightBtn = WxRibbonPageScrollButton( this,
            id: wxID_ANY, pos: initialPos, size: size, style: direction );
        reposition = true;
      }

      if (!isShown()) {
        _scrollRightBtn!.hide();
      }
    }
    else {
      if (_scrollRightBtn != null) {
        _scrollRightBtn!.destroy();
        _scrollRightBtn = null;
        reposition = true;
      }
    }

    if (reposition) {
      (getParent() as WxRibbonBar)._repositionPage( this );
    }

    return reposition;
  }

  // ------------------------- Enlarging panels ----------------------------

  /// Sum of the sizes of the shown panels in [direction] (in [_sizeCalcArray])
  int _sizeOfPanels( int direction ) {
    int sum = 0;
    final children = _ribbonChildren( this );
    for (int i = 0; i < children.length && i < _sizeCalcArray.length; ++i) {
      if (children[i].isShown()) sum += _sizeInOrientation( _sizeCalcArray[i], direction );
    }
    return sum;
  }

  /// Distributes [maximumAmount] pixels of additional space over the panels.
  bool _expandPanels( int direction, int maximumAmount ) {
    bool expandedSomething = false;
    // Panels whose next larger size does not fit any more
    final tooLarge = <WxRibbonPanel>{};

    while (maximumAmount > 0) {
      int smallestSize = 0x7fffffff;   // INT_MAX
      WxRibbonPanel? smallestPanel;
      int smallestPanelIndex = -1;

      final children = _ribbonChildren( this );
      for (int i = 0; i < children.length; ++i) {
        final panel = children[i];
        if (panel is! WxRibbonPanel || !panel.isShown() || tooLarge.contains( panel )) {
          continue;
        }

        final panelSize = _sizeCalcArray[i];

        if ((panel.getFlags() & WxRibbonPanelOption.flexible) != 0) {
          // Do not change flexible panels: their size has already been calculated.
        }
        else if (panel.isSizingContinuous()) {
          final size = _sizeInOrientation( panelSize, direction );
          if (size < smallestSize) {
            smallestSize = size;
            smallestPanel = panel;
            smallestPanelIndex = i;
          }
        }
        else {
          final size = _sizeInOrientation( panelSize, direction );
          if (size < smallestSize) {
            final larger = panel.getNextLargerSize( direction, panelSize );
            if (larger != panelSize &&
                _sizeInOrientation( larger, direction ) > size) {
              smallestSize = size;
              smallestPanel = panel;
              smallestPanelIndex = i;
            }
          }
        }
      }

      if (smallestPanel != null) {
        final current = _sizeCalcArray[smallestPanelIndex];

        if (smallestPanel.isSizingContinuous()) {
          int amount = maximumAmount;
          if (amount > 32) {
            // For large growth: enlarge this panel a bit and redistribute the
            // rest (it can go to this panel again).
            amount = 32;
          }
          int w = current.width;
          int h = current.height;
          if ((direction & wxHORIZONTAL) != 0) w += amount;
          if ((direction & wxVERTICAL) != 0) h += amount;
          _sizeCalcArray[smallestPanelIndex] = WxSize( w, h );

          maximumAmount -= amount;
          _collapseStack.add( smallestPanel );
          expandedSomething = true;
        }
        else {
          final larger = smallestPanel.getNextLargerSize( direction, current );
          final delta = WxSize( larger.width - current.width, larger.height - current.height );
          if (_sizeInOrientation( delta, direction ) <= maximumAmount) {
            _sizeCalcArray[smallestPanelIndex] = larger;
            maximumAmount -= _sizeInOrientation( delta, direction );

            _collapseStack.add( smallestPanel );
            expandedSomething = true;
          }
          else {
            // Deviation from C++, which stops here: a larger panel may
            // still fit, e.g. when the smallest one is minimised and its
            // next size is the whole panel.
            tooLarge.add( smallestPanel );
          }
        }
      }
      else {
        break;
      }
    }

    return expandedSomething;
  }

  // ------------------------- Shrinking panels ---------------------------

  /// Shrinks panels by at least [minimumAmount] pixels.
  /// Returns true if that succeeded.
  bool _collapsePanels( int direction, int minimumAmount ) {
    while (minimumAmount > 0) {
      WxRibbonPanel? largestPanel;
      int largestPanelIndex = -1;
      final children = _ribbonChildren( this );

      _pruneCollapseStack();
      if (_collapseStack.isNotEmpty) {
        // For a more consistent layout, first shrink the panels
        // that were enlarged last.
        final last = _collapseStack.removeLast();
        largestPanel = last is WxRibbonPanel ? last : null;
        for (int i = 0; i < children.length; ++i) {
          final panel = children[i];
          if (identical( panel, largestPanel ) && panel.isShown()) {
            largestPanelIndex = i;
            break;
          }
        }
      }
      else {
        int largestSize = 0;
        for (int i = 0; i < children.length; ++i) {
          final panel = children[i];
          if (panel is! WxRibbonPanel || !panel.isShown()) {
            continue;
          }
          final panelSize = _sizeCalcArray[i];
          final size = _sizeInOrientation( panelSize, direction );

          if (panel.isSizingContinuous()) {
            if (size > largestSize) {
              largestSize = size;
              largestPanel = panel;
              largestPanelIndex = i;
            }
          }
          else {
            if (size > largestSize) {
              final smaller = panel.getNextSmallerSize( direction, panelSize );
              if (smaller != panelSize &&
                  _sizeInOrientation( smaller, direction ) < size) {
                largestSize = size;
                largestPanel = panel;
                largestPanelIndex = i;
              }
            }
          }
        }
      }

      if (largestPanel != null && largestPanelIndex >= 0) {
        final current = _sizeCalcArray[largestPanelIndex];

        if (largestPanel.isSizingContinuous()) {
          int amount = minimumAmount;
          if (amount > 32) {
            // For large shrinking: shrink this panel a bit and
            // redistribute the rest (it can go to this panel again).
            amount = 32;
          }
          int w = current.width;
          int h = current.height;
          if ((direction & wxHORIZONTAL) != 0) w -= amount;
          if ((direction & wxVERTICAL) != 0) h -= amount;
          _sizeCalcArray[largestPanelIndex] = WxSize( w, h );
          minimumAmount -= amount;
        }
        else {
          final smaller = largestPanel.getNextSmallerSize( direction, current );
          final delta = WxSize( current.width - smaller.width, current.height - smaller.height );
          _sizeCalcArray[largestPanelIndex] = smaller;
          minimumAmount -= _sizeInOrientation( delta, direction );
        }
      }
      else {
        break;
      }
    }

    return minimumAmount <= 0;
  }

  // ------------------------------- Panels ---------------------------------

  /// Returns the panel with the index [n] or null
  WxRibbonPanel? getPanel( int n ) {
    int currentPanelIndex = 0;
    for (final child in _ribbonChildren( this )) {
      if (child is WxRibbonPanel) {
        if (n == currentPanelIndex) return child;
        ++currentPanelIndex;
      }
    }
    return null;
  }

  /// Returns the panel with the window [id] or null
  WxRibbonPanel? getPanelById( int id ) {
    for (final child in _ribbonChildren( this )) {
      if (child is WxRibbonPanel && child.getId() == id) return child;
    }
    return null;
  }

  /// Returns the number of panels
  int getPanelCount() {
    int panelCount = 0;
    for (final child in _ribbonChildren( this )) {
      if (child is WxRibbonPanel) ++panelCount;
    }
    return panelCount;
  }

  /// Closes the popup of a minimised panel of this page, if one is open.
  ///
  /// Returns true if a popup was closed.
  bool dismissExpandedPanel() {
    for (final child in _ribbonChildren( this )) {
      if (child is! WxRibbonPanel || !child.isShown()) {
        continue;
      }
      if (child.getExpandedPanel() != null) {
        return child.hideExpanded();
      }
    }
    return false;
  }

  /// Hides the panels of the ribbon bar again if they are only shown
  /// temporarily, see [WxRibbonBar.hideIfExpanded]
  void hideIfExpanded() {
    (getParent() as WxRibbonBar).hideIfExpanded();
  }

  // ------------------------------ Sizes ----------------------------------

  /// Returns the minimum size: the minimum size of the panels in the
  /// direction across the flow of the panels
  @override
  WxSize getMinSize() {
    int minX = wxDefaultCoord;
    int minY = wxDefaultCoord;

    for (final child in _ribbonChildren( this )) {
      final childMin = child.getMinSize();
      minX = max( minX, childMin.width );
      minY = max( minY, childMin.height );
    }

    final art = _art!;
    if (getMajorAxis() == wxHORIZONTAL) {
      minX = wxDefaultCoord;
      if (minY != wxDefaultCoord) {
        minY += art.getMetric( WxRibbonArt.pageBorderTopSize ) +
                art.getMetric( WxRibbonArt.pageBorderBottomSize );
      }
    }
    else {
      if (minX != wxDefaultCoord) {
        minX += art.getMetric( WxRibbonArt.pageBorderLeftSize ) +
                art.getMetric( WxRibbonArt.pageBorderRightSize );
      }
      minY = wxDefaultCoord;
    }

    return WxSize( minX, minY );
  }

  /// Returns the preferred size: all panels in their preferred size
  @override
  WxSize doGetBestSize() {
    final art = _art!;
    int bestX = 0;
    int bestY = 0;
    int count = 0;

    if (getMajorAxis() == wxHORIZONTAL) {
      bestY = wxDefaultCoord;

      for (final child in _ribbonChildren( this )) {
        final childBest = _ribbonBestSize( child );

        if (childBest.width != wxDefaultCoord) {
          bestX += childBest.width;
        }
        bestY = max( bestY, childBest.height );

        ++count;
      }

      if (count > 1) {
        bestX += (count - 1) * art.getMetric( WxRibbonArt.panelXSeparationSize );
      }
    }
    else {
      bestX = wxDefaultCoord;

      for (final child in _ribbonChildren( this )) {
        final childBest = _ribbonBestSize( child );

        bestX = max( bestX, childBest.width );
        if (childBest.height != wxDefaultCoord) {
          bestY += childBest.height;
        }

        ++count;
      }

      if (count > 1) {
        bestY += (count - 1) * art.getMetric( WxRibbonArt.panelYSeparationSize );
      }
    }

    if (bestX != wxDefaultCoord) {
      bestX += art.getMetric( WxRibbonArt.pageBorderLeftSize ) +
               art.getMetric( WxRibbonArt.pageBorderRightSize );
    }
    if (bestY != wxDefaultCoord) {
      bestY += art.getMetric( WxRibbonArt.pageBorderTopSize ) +
               art.getMetric( WxRibbonArt.pageBorderBottomSize );
    }
    return WxSize( bestX, bestY );
  }
}
