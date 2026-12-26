// ---------------------------------------------------------------------------
// Name:        ribbon_art.dart
// Name:        include/wx/ribbon/art.h from wxWidgets
// Purpose:     Art providers for ribbon-bar-style interface
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

/// Settings of the art provider:
/// * Metrics (...Size) belong to getMetric/setMetric
/// * ...Font to getFont/setFont,
/// * ...Colour to getColour/setColour.
abstract final class WxRibbonArt {
  static const int tabSeparationSize = 0;
  static const int pageBorderLeftSize = 1;
  static const int pageBorderTopSize = 2;
  static const int pageBorderRightSize = 3;
  static const int pageBorderBottomSize = 4;
  static const int panelXSeparationSize = 5;
  static const int panelYSeparationSize = 6;
  static const int toolGroupSeparationSize = 7;
  static const int galleryBitmapPaddingLeftSize = 8;
  static const int galleryBitmapPaddingRightSize = 9;
  static const int galleryBitmapPaddingTopSize = 10;
  static const int galleryBitmapPaddingBottomSize = 11;
  static const int panelLabelFont = 12;
  static const int buttonBarLabelFont = 13;
  static const int tabLabelFont = 14;
  static const int buttonBarLabelColour = 15;
  static const int buttonBarHoverBorderColour = 16;
  static const int buttonBarHoverBackgroundTopColour = 17;
  static const int buttonBarHoverBackgroundTopGradientColour = 18;
  static const int buttonBarHoverBackgroundColour = 19;
  static const int buttonBarHoverBackgroundGradientColour = 20;
  static const int buttonBarActiveBorderColour = 21;
  static const int buttonBarActiveBackgroundTopColour = 22;
  static const int buttonBarActiveBackgroundTopGradientColour = 23;
  static const int buttonBarActiveBackgroundColour = 24;
  static const int buttonBarActiveBackgroundGradientColour = 25;
  static const int galleryBorderColour = 26;
  static const int galleryHoverBackgroundColour = 27;
  static const int galleryButtonBackgroundColour = 28;
  static const int galleryButtonBackgroundGradientColour = 29;
  static const int galleryButtonBackgroundTopColour = 30;
  static const int galleryButtonFaceColour = 31;
  static const int galleryButtonHoverBackgroundColour = 32;
  static const int galleryButtonHoverBackgroundGradientColour = 33;
  static const int galleryButtonHoverBackgroundTopColour = 34;
  static const int galleryButtonHoverFaceColour = 35;
  static const int galleryButtonActiveBackgroundColour = 36;
  static const int galleryButtonActiveBackgroundGradientColour = 37;
  static const int galleryButtonActiveBackgroundTopColour = 38;
  static const int galleryButtonActiveFaceColour = 39;
  static const int galleryButtonDisabledBackgroundColour = 40;
  static const int galleryButtonDisabledBackgroundGradientColour = 41;
  static const int galleryButtonDisabledBackgroundTopColour = 42;
  static const int galleryButtonDisabledFaceColour = 43;
  static const int galleryItemBorderColour = 44;
  static const int tabLabelColour = 45;
  static const int tabActiveLabelColour = 46;
  static const int tabHoverLabelColour = 47;
  static const int tabSeparatorColour = 48;
  static const int tabSeparatorGradientColour = 49;
  static const int tabCtrlBackgroundColour = 50;
  static const int tabCtrlBackgroundGradientColour = 51;
  static const int tabHoverBackgroundTopColour = 52;
  static const int tabHoverBackgroundTopGradientColour = 53;
  static const int tabHoverBackgroundColour = 54;
  static const int tabHoverBackgroundGradientColour = 55;
  static const int tabActiveBackgroundTopColour = 56;
  static const int tabActiveBackgroundTopGradientColour = 57;
  static const int tabActiveBackgroundColour = 58;
  static const int tabActiveBackgroundGradientColour = 59;
  static const int tabBorderColour = 60;
  static const int panelBorderColour = 61;
  static const int panelBorderGradientColour = 62;
  static const int panelHoverBorderColour = 63;
  static const int panelHoverBorderGradientColour = 64;
  static const int panelMinimisedBorderColour = 65;
  static const int panelMinimisedBorderGradientColour = 66;
  static const int panelLabelBackgroundColour = 67;
  static const int panelLabelBackgroundGradientColour = 68;
  static const int panelLabelColour = 69;
  static const int panelHoverLabelBackgroundColour = 70;
  static const int panelHoverLabelBackgroundGradientColour = 71;
  static const int panelHoverLabelColour = 72;
  static const int panelMinimisedLabelColour = 73;
  static const int panelActiveBackgroundTopColour = 74;
  static const int panelActiveBackgroundTopGradientColour = 75;
  static const int panelActiveBackgroundColour = 76;
  static const int panelActiveBackgroundGradientColour = 77;
  static const int panelButtonFaceColour = 78;
  static const int panelButtonHoverFaceColour = 79;
  static const int pageToggleFaceColour = 80;
  static const int pageToggleHoverFaceColour = 81;
  static const int pageBorderColour = 82;
  static const int pageBackgroundTopColour = 83;
  static const int pageBackgroundTopGradientColour = 84;
  static const int pageBackgroundColour = 85;
  static const int pageBackgroundGradientColour = 86;
  static const int pageHoverBackgroundTopColour = 87;
  static const int pageHoverBackgroundTopGradientColour = 88;
  static const int pageHoverBackgroundColour = 89;
  static const int pageHoverBackgroundGradientColour = 90;
  static const int toolbarBorderColour = 91;
  static const int toolbarHoverBorderColour = 92;
  static const int toolbarFaceColour = 93;
  static const int toolBackgroundTopColour = 94;
  static const int toolBackgroundTopGradientColour = 95;
  static const int toolBackgroundColour = 96;
  static const int toolBackgroundGradientColour = 97;
  static const int toolHoverBackgroundTopColour = 98;
  static const int toolHoverBackgroundTopGradientColour = 99;
  static const int toolHoverBackgroundColour = 100;
  static const int toolHoverBackgroundGradientColour = 101;
  static const int toolActiveBackgroundTopColour = 102;
  static const int toolActiveBackgroundTopGradientColour = 103;
  static const int toolActiveBackgroundColour = 104;
  static const int toolActiveBackgroundGradientColour = 105;
  static const int buttonBarLabelDisabledColour = 106;
  static const int buttonBarLabelHighlightColour = 107;
  static const int buttonBarLabelHighlightGradientColour = 108;
  static const int buttonBarLabelHighlightTopColour = 109;
  static const int buttonBarLabelHighlightGradientTopColour = 110;
}

abstract final class WxRibbonScrollButtonStyle {
  static const int left = 0, right = 1, up = 2, down = 3, directionMask = 3;
  static const int normal = 0, hovered = 4, active = 8, stateMask = 12;
  static const int forOther = 0, forTabs = 16, forPage = 32, forMask = 48;
}

abstract final class WxRibbonButtonKind {
  static const int normal = 1 << 0;
  static const int dropdown = 1 << 1;
  static const int hybrid = normal | dropdown;
  static const int toggle = 1 << 2;
}

abstract final class WxRibbonButtonBarButtonState {
  static const int small = 0 << 0, medium = 1 << 0, large = 2 << 0, sizeMask = 3 << 0;
  static const int normalHovered = 1 << 3, dropdownHovered = 1 << 4;
  static const int hoverMask = normalHovered | dropdownHovered;
  static const int normalActive = 1 << 5, dropdownActive = 1 << 6;
  static const int activeMask = normalActive | dropdownActive;
  static const int disabled = 1 << 7, toggled = 1 << 8;
  static const int stateMask = 0x1F8;
}

/// States of a tool in the ribbon toolbar (C++: wxRibbonToolBarToolState,
/// toolbar.h). Values checked against toolbar.h.
abstract final class WxRibbonToolBarToolState {
  static const int first = 1 << 0, last = 1 << 1, positionMask = first | last;
  static const int normalHovered = 1 << 3, dropdownHovered = 1 << 4;
  static const int hoverMask = normalHovered | dropdownHovered;
  static const int normalActive = 1 << 5, dropdownActive = 1 << 6;
  static const int activeMask = normalActive | dropdownActive;
  static const int disabled = 1 << 7, toggled = 1 << 8;
  static const int stateMask = 0x1F8;
}

/// States of an item of the sidebar of a [WxRibbonBackstage]
abstract final class WxRibbonBackstageItemState {
  static const int normal = 0, hovered = 1, selected = 2, disabled = 4;
}

/// The .index serves as index into the bitmap arrays, as in C++
enum WxRibbonGalleryButtonState { normal, hovered, active, disabled }

/// Base class of all art providers (C++: wxRibbonArtProvider, abstract)
///
/// Out parameters from C++ are records. The measuring methods take [WxReadOnlyDC],
/// the drawing methods [WxDC].
///
/// NOTE: [WxRibbonGallery] and [WxRibbonGalleryItem] (gallery.h) were not yet
/// ported, until then their definition is needed so the file
/// compiles.
abstract class WxRibbonArtProvider {
  WxRibbonArtProvider clone();

  int get flags;
  set flags( int value );

  int getMetric( int id );
  void setMetric( int id, int newValue );
  void setFont( int id, WxFont font );
  WxFont getFont( int id );
  WxColour getColour( int id );
  void setColour( int id, WxColour colour );

  ({WxColour primary, WxColour secondary, WxColour tertiary}) getColourScheme();
  void setColourScheme( WxColour primary, WxColour secondary, WxColour tertiary );

  /// Called when the system colours change; default: do nothing
  void updateColoursFromSystem() {}

  // --- Drawing ---
  void drawTabCtrlBackground( WxDC dc, WxWindow wnd, WxRect rect );
  void drawTab( WxDC dc, WxWindow wnd, WxRibbonPageTabInfo tab );
  void drawTabSeparator( WxDC dc, WxWindow wnd, WxRect rect, double visibility );
  void drawPageBackground( WxDC dc, WxWindow wnd, WxRect rect );
  void drawScrollButton( WxDC dc, WxWindow wnd, WxRect rect, int style );
  void drawPanelBackground( WxDC dc, WxRibbonPanel wnd, WxRect rect );
  void drawGalleryBackground( WxDC dc, WxRibbonGallery wnd, WxRect rect );
  void drawGalleryItemBackground( WxDC dc, WxRibbonGallery wnd, WxRect rect, WxRibbonGalleryItem item );
  void drawMinimisedPanel( WxDC dc, WxRibbonPanel wnd, WxRect rect, WxBitmap? bitmap );
  void drawButtonBarBackground( WxDC dc, WxWindow wnd, WxRect rect );
  void drawButtonBarButton( WxDC dc, WxWindow wnd, WxRect rect, int kind, int state,
      String label, WxBitmap? bitmapLarge, WxBitmap? bitmapSmall );
  void drawToolBarBackground( WxDC dc, WxWindow wnd, WxRect rect );
  void drawToolGroupBackground( WxDC dc, WxWindow wnd, WxRect rect );
  void drawTool( WxDC dc, WxWindow wnd, WxRect rect, WxBitmap bitmap, int kind, int state );
  void drawToggleButton( WxDC dc, WxRibbonBar wnd, WxRect rect, WxRibbonDisplayMode mode );
  void drawHelpButton( WxDC dc, WxRibbonBar wnd, WxRect rect );

  /// Draws the button that shows the next group of tabs in touch mode: one dot
  /// for each of the [count] groups, that of the [current] one is larger.
  /// wxDart addition, not abstract: it uses the colours of the provider.
  void drawTabGroupButton( WxDC dc, WxRibbonBar wnd, WxRect rect, int count, int current, bool hovered ) {
    final background = getColour( WxRibbonArt.tabCtrlBackgroundColour );
    final foreground = getColour( WxRibbonArt.tabLabelColour );
    final other = hovered ? foreground : _ribbonAverageColour( foreground, background );
    final small = wnd.fromDIP( 2 );
    final large = wnd.fromDIP( 4 );
    final gap = min( wnd.fromDIP( 12 ), (rect.width - 2 * large) ~/ max( 1, count - 1 ) );
    final y = rect.y + rect.height ~/ 2;
    int x = rect.x + (rect.width - (count - 1) * gap) ~/ 2;
    dc.setPen( wxTRANSPARENT_PEN );
    for (int i = 0; i < count; ++i) {
      dc.setBrush( WxBrush( i == current ? foreground : other ) );
      dc.drawCircle( x, y, i == current ? large : small );
      x += gap;
    }
  }

  /// Not abstract: false = not implemented, the caller then draws a default keytip
  bool drawKeyTip( WxDC dc, WxWindow wnd, WxRect rect, String keytip ) => false;


  // --- Backstage ---
  //
  // These methods are not abstract: all art providers get a working
  // backstage that uses the colours of the provider. A provider can override
  // them to give the backstage a different look.

  /// Width of the tab that opens the backstage ("File"), including its padding.
  /// wxDart addition: in touch mode ([WxApp.isTouch]) the tab shows a
  /// "hamburger" symbol instead of the label, to save room on small screens.
  int getBackstageTabWidth( WxReadOnlyDC dc, WxWindow wnd, String label ) {
    if (_ribbonTouch()) return wnd.fromDIP( _ribbonTouchTarget );
    final old = dc.getFont();
    dc.setFont( _wxControlFont( _msoTabFont( getFont( WxRibbonArt.tabLabelFont ), active: true ) ) );
    final width = dc.getTextExtent( label ).x;
    dc.setFont( old );;
    return width + 2 * wnd.fromDIP( 18 );
  }

  /// Draws the tab that opens the backstage: filled with the accent colour
  /// of the ribbon, darker while the backstage is open. In touch mode it
  /// shows a "hamburger" symbol instead of [label].
  void drawBackstageTab( WxDC dc, WxWindow wnd, WxRect rect, String label,
      bool hovered, bool open )
  {
    var fill = getColour( WxRibbonArt.tabBorderColour );
    final white = WxColour( 255, 255, 255 );
    final black = WxColour( 0, 0, 0 );
    if (open) {
      fill = _ribbonAverageColour( fill, black );
    } else if (hovered) {
      fill = _ribbonAverageColour( fill, white );
    }
    dc.setPen( WxPen( fill ) );
    dc.setBrush( WxBrush( fill ) );
    dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );

    final foreground = _getContrastingFgColour( white, fill );
    if (_ribbonTouch()) {
      // three bars instead of the label
      final barWidth = wnd.fromDIP( 18 );
      final barHeight = max( 1, wnd.fromDIP( 2 ) );
      final gap = wnd.fromDIP( 5 );
      final x = rect.x + (rect.width - barWidth) ~/ 2;
      var y = rect.y + (rect.height - 3 * barHeight - 2 * gap) ~/ 2;
      dc.setPen( WxPen( foreground ) );
      dc.setBrush( WxBrush( foreground ) );
      for (int i = 0; i < 3; ++i) {
        dc.drawRectangle( x, y, barWidth, barHeight );
        y += barHeight + gap;
      }
      return;
    }
    dc.setFont( _wxControlFont( _msoTabFont( getFont( WxRibbonArt.tabLabelFont ), active: true ) ) );
    dc.setTextForeground( foreground );
    final ext = dc.getTextExtent( label );
    dc.drawText( label, rect.x + (rect.width - ext.x) ~/ 2,
        rect.y + (rect.height - ext.y) ~/ 2 );
  }

  /// Draws the background of the backstage: the sidebar of the width
  /// [sidebarWidth] on the left, the content area next to it.
  void drawBackstageBackground( WxDC dc, WxWindow wnd, WxRect rect, int sidebarWidth ) {
    final content = getColour( WxRibbonArt.pageBackgroundColour );
    final sidebar = getColour( WxRibbonArt.tabCtrlBackgroundColour );
    dc.setPen( WxPen( content ) );
    dc.setBrush( WxBrush( content ) );
    dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );

    dc.setPen( WxPen( sidebar ) );
    dc.setBrush( WxBrush( sidebar ) );
    dc.drawRectangle( rect.x, rect.y, sidebarWidth, rect.height );

    dc.setPen( WxPen( getColour( WxRibbonArt.pageBorderColour ) ) );
    dc.drawLine( rect.x + sidebarWidth, rect.y, rect.x + sidebarWidth, rect.y + rect.height );
  }

  /// Height of an item in the sidebar of the backstage
  int getBackstageItemHeight( WxReadOnlyDC dc, WxWindow wnd ) {
    final old = dc.getFont();
    dc.setFont( _wxControlFont( getFont( WxRibbonArt.tabLabelFont ) ) );
    final textHeight = dc.getTextExtent( 'Hg' ).y;
    dc.setFont( old );;
    return max( textHeight + 2 * wnd.fromDIP( 10 ), wnd.fromDIP( _ribbonTouch() ? _ribbonTouchTarget : 36 ) );
  }

  /// Draws an item of the sidebar (or a row of a list, [label] empty):
  /// [state] is a combination of [WxRibbonBackstageItemState] flags.
  void drawBackstageItem( WxDC dc, WxWindow wnd, WxRect rect, String label,
      WxBitmap? icon, int state )
  {
    final selected = (state & WxRibbonBackstageItemState.selected) != 0;
    final hovered = (state & WxRibbonBackstageItemState.hovered) != 0;
    final disabled = (state & WxRibbonBackstageItemState.disabled) != 0;

    var background = getColour( WxRibbonArt.tabCtrlBackgroundColour );
    if (selected) {
      background = getColour( WxRibbonArt.buttonBarActiveBackgroundColour );
    } else if (hovered && !disabled) {
      background = getColour( WxRibbonArt.buttonBarHoverBackgroundColour );
    }
    if (selected || (hovered && !disabled)) {
      dc.setPen( WxPen( background ) );
      dc.setBrush( WxBrush( background ) );
      dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );
    }
    if (selected) {
      // Accent bar at the left edge
      final accent = getColour( WxRibbonArt.tabBorderColour );
      dc.setPen( WxPen( accent ) );
      dc.setBrush( WxBrush( accent ) );
      dc.drawRectangle( rect.x, rect.y, wnd.fromDIP( 3 ), rect.height );
    }

    if (label.isEmpty) return;

    final pad = wnd.fromDIP( 14 );
    var x = rect.x + pad;
    if (icon != null && _ribbonBitmapReady( dc, icon )) {
      final h = icon.getLogicalHeight().round();
      dc.drawBitmap( icon, x, rect.y + (rect.height - h) ~/ 2 );
      x += icon.getLogicalWidth().round() + wnd.fromDIP( 10 );
    }
    final textColour = getColour( WxRibbonArt.tabLabelColour );
    dc.setFont( _wxControlFont( getFont( WxRibbonArt.tabLabelFont ) ) );
    dc.setTextForeground( disabled
        ? _ribbonAverageColour( textColour, background ) : textColour );
    final ext = dc.getTextExtent( label );
    dc.drawText( label, x, rect.y + (rect.height - ext.y) ~/ 2 );
  }

  // --- Measuring / geometry ---
  ({int ideal, int smallBeginNeedSeparator, int smallMustHaveSeparator, int minimum})
      getBarTabWidth( WxReadOnlyDC dc, WxWindow wnd, String label, WxBitmap? bitmap );
  int getTabCtrlHeight( WxReadOnlyDC dc, WxWindow wnd, List<WxRibbonPageTabInfo> pages );
  WxSize getScrollButtonMinimumSize( WxReadOnlyDC dc, WxWindow wnd, int style );
  ({WxSize size, WxPoint clientOffset}) getPanelSize( WxReadOnlyDC dc, WxRibbonPanel wnd, WxSize clientSize );
  ({WxSize size, WxPoint clientOffset}) getPanelClientSize( WxReadOnlyDC dc, WxRibbonPanel wnd, WxSize size );
  WxRect getPanelExtButtonArea( WxReadOnlyDC dc, WxRibbonPanel wnd, WxRect rect );
  WxSize getGallerySize( WxReadOnlyDC dc, WxRibbonGallery wnd, WxSize clientSize );
  ({WxSize size, WxPoint clientOffset, WxRect scrollUpButton,
    WxRect scrollDownButton, WxRect extensionButton})
      getGalleryClientSize( WxReadOnlyDC dc, WxRibbonGallery wnd, WxSize size );
  WxRect getPageBackgroundRedrawArea( WxReadOnlyDC dc, WxRibbonPage wnd, WxSize pageOldSize, WxSize pageNewSize );

  /// null corresponds to false in C++ (there is no size for this size class)
  ({WxSize buttonSize, WxRect normalRegion, WxRect dropdownRegion})?
      getButtonBarButtonSize( WxReadOnlyDC dc, WxWindow wnd, int kind, int size,
          String label, int textMinWidth, WxSize bitmapSizeLarge, WxSize bitmapSizeSmall );
  int getButtonBarButtonTextWidth( WxReadOnlyDC dc, String label, int kind, int size );
  ({WxSize size, WxSize desiredBitmapSize, int expandedPanelDirection})
      getMinimisedPanelMinimumSize( WxReadOnlyDC dc, WxRibbonPanel wnd );
  ({WxSize size, WxRect dropdownRegion}) getToolSize( WxReadOnlyDC dc, WxWindow wnd,
      WxSize bitmapSize, int kind, bool isFirst, bool isLast );
  WxRect getBarToggleButtonArea( WxRect rect );
  WxRect getRibbonHelpButtonArea( WxRect rect );
}
