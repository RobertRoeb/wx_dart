// ---------------------------------------------------------------------------
// Name:        ribbon_art_flat.dart
// Name:        src/ribbon/art_msw_flat.cpp, src/ribbon/art_msw.cpp from wxWidgets
// Purpose:     Flat art provider for the ribbon interface
// Author:      Peter Cawley, wxWidgets team (C++ version)
// Copyright:   (c) Peter Cawley, wxWidgets team (C++ version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// Implementation notes:
// Flat art provider (C++: wxRibbonMSWFlatArtProvider).
//
// In wxDart there is only this art provider. It therefore combines the part of
// wxRibbonMSWArtProvider from which the flat provider inherits in C++ (fields,
// colour scheme, measuring methods, ...) with the overrides of the flat provider.
//
// PORT STATUS (part 1): fields, constructor, colour scheme, get/setColour,
// metrics, fonts, flags, clone and the arrow bitmaps (from SVG instead of XPM) are
// done, as are the drawing and measuring methods (parts 2 and 3).
//
// ASSUMPTIONS about wxDart (please check): WxPen(colour), WxBrush(colour),
// wxNORMAL_FONT, WxBitmapBundle.fromSVG(svg, size),
// WxColour.getRed/getGreen/getBlue, wxTheApp.isDark(),
// wxSYS_COLOUR_WINDOW (C++: 3DFACE, wxDart only has WINDOW) /HIGHLIGHT/HIGHLIGHTTEXT. The creation of colours, pens and
// brushes is bundled in _pen, _brush, _bundleFromRows.

/// The default art provider of [WxRibbonBar]: a flat look with light blue
/// colours in light mode and dark grey colours in dark mode.
///
/// The colours are derived from three colours, which can be changed with
/// [setColourScheme]. Single colours, fonts and sizes can be changed with
/// [setColour], [setFont] and [setMetric], using the constants of [WxRibbonArt].
///
/// Example usage:
/// ```dart
/// final art = WxRibbonFlatArtProvider();
/// art.setColourScheme( WxColour( 194, 216, 241 ), WxColour( 255, 223, 114 ), WxColour( 0, 0, 0 ) );
/// ribbon.setArtProvider( art );
/// ribbon.realize();
/// ```
class WxRibbonFlatArtProvider extends WxRibbonArtProvider {
  WxRibbonFlatArtProvider() {
    _flags = 0;
    _tabLabelFont = wxNORMAL_FONT;
    _buttonBarLabelFont = _tabLabelFont;
    _panelLabelFont = _tabLabelFont;

    final scheme = _getDefaultColourScheme();
    setColourScheme( scheme.primary, scheme.secondary, scheme.tertiary );

    _cachedTabSeparatorVisibility = -10.0;   // valid are 0..1
    _tabSeparationSize = 3;
    _pageBorderLeft = 2;
    _pageBorderTop = 1;
    _pageBorderRight = 2;
    _pageBorderBottom = 3;
    _panelXSeparationSize = 1;
    _panelYSeparationSize = 1;
    _toolGroupSeparationSize = 3;
    _galleryBitmapPaddingLeftSize = 4;
    _galleryBitmapPaddingRightSize = 4;
    _galleryBitmapPaddingTopSize = 4;
    _galleryBitmapPaddingBottomSize = 4;
    _toggleButtonOffset = 22;
    _helpButtonOffset = 22;
  }

  // ------------------------------ Fields ---------------------------------

  WxColour _buttonBarActiveBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _buttonBarActiveBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _buttonBarActiveBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _buttonBarActiveBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  WxPen _buttonBarActiveBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxColour _buttonBarActiveLabelColour = WxColour( 0, 0, 0 );
  WxColour _buttonBarHoverBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _buttonBarHoverBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _buttonBarHoverBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _buttonBarHoverBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  WxPen _buttonBarHoverBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxColour _buttonBarLabelColour = WxColour( 0, 0, 0 );
  WxColour _buttonBarLabelDisabledColour = WxColour( 0, 0, 0 );
  late WxFont _buttonBarLabelFont;
  WxBitmap? _cachedTabSeparator;
  double _cachedTabSeparatorVisibility = -10.0;   // valid are 0..1
  int _flags = 0;
  int _galleryBitmapPaddingBottomSize = 0;
  int _galleryBitmapPaddingLeftSize = 0;
  int _galleryBitmapPaddingRightSize = 0;
  int _galleryBitmapPaddingTopSize = 0;
  WxPen _galleryBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxColour _galleryButtonActiveBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _galleryButtonActiveBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxBrush _galleryButtonActiveBackgroundTopBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxColour _galleryButtonActiveFaceColour = WxColour( 0, 0, 0 );
  WxColour _galleryButtonBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _galleryButtonBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxBrush _galleryButtonBackgroundTopBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxColour _galleryButtonDisabledBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _galleryButtonDisabledBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxBrush _galleryButtonDisabledBackgroundTopBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxColour _galleryButtonDisabledFaceColour = WxColour( 0, 0, 0 );
  WxColour _galleryButtonFaceColour = WxColour( 0, 0, 0 );
  WxColour _galleryButtonHoverBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _galleryButtonHoverBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxBrush _galleryButtonHoverBackgroundTopBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxColour _galleryButtonHoverFaceColour = WxColour( 0, 0, 0 );
  final List<WxBitmapBundle?> _galleryDownBundle = List<WxBitmapBundle?>.filled( 4, null );
  final List<WxBitmapBundle?> _galleryExtensionBundle = List<WxBitmapBundle?>.filled( 4, null );
  WxBrush _galleryHoverBackgroundBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxPen _galleryItemBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  final List<WxBitmapBundle?> _galleryUpBundle = List<WxBitmapBundle?>.filled( 4, null );
  int _helpButtonOffset = 0;
  WxColour _pageBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _pageBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _pageBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _pageBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  int _pageBorderBottom = 0;
  int _pageBorderLeft = 0;
  WxPen _pageBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  int _pageBorderRight = 0;
  int _pageBorderTop = 0;
  WxColour _pageHoverBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _pageHoverBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _pageHoverBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _pageHoverBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  WxColour _pageToggleFaceColour = WxColour( 0, 0, 0 );
  WxColour _pageToggleHoverFaceColour = WxColour( 0, 0, 0 );
  WxColour _panelActiveBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _panelActiveBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _panelActiveBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _panelActiveBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  WxPen _panelBorderGradientPen = WxPen( WxColour( 0, 0, 0 ) );
  WxPen _panelBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxColour _panelButtonFaceColour = WxColour( 0, 0, 0 );
  WxColour _panelButtonHoverFaceColour = WxColour( 0, 0, 0 );
  final List<WxBitmapBundle?> _panelExtensionBundle = List<WxBitmapBundle?>.filled( 2, null );
  WxPen _panelHoverBorderGradientPen = WxPen( WxColour( 0, 0, 0 ) );
  WxPen _panelHoverBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxBrush _panelHoverButtonBackgroundBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxPen _panelHoverButtonBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxBrush _panelHoverLabelBackgroundBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxColour _panelHoverLabelColour = WxColour( 0, 0, 0 );
  WxBrush _panelLabelBackgroundBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxColour _panelLabelColour = WxColour( 0, 0, 0 );
  late WxFont _panelLabelFont;
  WxPen _panelMinimisedBorderGradientPen = WxPen( WxColour( 0, 0, 0 ) );
  WxPen _panelMinimisedBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxColour _panelMinimisedLabelColour = WxColour( 0, 0, 0 );
  int _panelXSeparationSize = 0;
  int _panelYSeparationSize = 0;
  WxColour _primarySchemeColour = WxColour( 0, 0, 0 );
  WxBrush _ribbonToggleBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxPen _ribbonTogglePen = WxPen( WxColour( 0, 0, 0 ) );
  WxColour _secondarySchemeColour = WxColour( 0, 0, 0 );
  WxColour _tabActiveBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _tabActiveBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _tabActiveLabelColour = WxColour( 0, 0, 0 );
  WxPen _tabBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxBrush _tabCtrlBackgroundBrush = WxBrush( WxColour( 0, 0, 0 ) );
  WxColour _tabHighlightColour = WxColour( 0, 0, 0 );
  WxColour _tabHighlightGradientColour = WxColour( 0, 0, 0 );
  WxColour _tabHighlightTopColour = WxColour( 0, 0, 0 );
  WxColour _tabHighlightTopGradientColour = WxColour( 0, 0, 0 );
  WxColour _tabHoverBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _tabHoverBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _tabHoverBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _tabHoverBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  WxColour _tabHoverLabelColour = WxColour( 0, 0, 0 );
  WxColour _tabLabelColour = WxColour( 0, 0, 0 );
  late WxFont _tabLabelFont;
  int _tabSeparationSize = 0;
  WxColour _tabSeparatorColour = WxColour( 0, 0, 0 );
  WxColour _tabSeparatorGradientColour = WxColour( 0, 0, 0 );
  WxColour _tertiarySchemeColour = WxColour( 0, 0, 0 );
  int _toggleButtonOffset = 0;
  WxColour _toolActiveBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _toolActiveBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _toolActiveBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _toolActiveBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  WxColour _toolBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _toolBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _toolBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _toolBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  WxColour _toolFaceColour = WxColour( 0, 0, 0 );
  int _toolGroupSeparationSize = 0;
  WxColour _toolHoverBackgroundColour = WxColour( 0, 0, 0 );
  WxColour _toolHoverBackgroundGradientColour = WxColour( 0, 0, 0 );
  WxColour _toolHoverBackgroundTopColour = WxColour( 0, 0, 0 );
  WxColour _toolHoverBackgroundTopGradientColour = WxColour( 0, 0, 0 );
  WxPen _toolbarBorderPen = WxPen( WxColour( 0, 0, 0 ) );
  WxBitmapBundle? _toolbarDropBundle;

  // ------------------------- Pixel images (instead of XPM) --------------------

  // 'x' marks a pixel in the foreground colour. The images are created as
  // SVG (wxDart cannot read XPM).
  static const List<String> _galleryUpRows =
      [ '     ', '  x  ', ' xxx ', 'xxxxx', '     ' ];
  static const List<String> _galleryDownRows =
      [ '     ', 'xxxxx', ' xxx ', '  x  ', '     ' ];
  static const List<String> _galleryLeftRows =
      [ '   x ', '  xx ', ' xxx ', '  xx ', '   x ' ];
  static const List<String> _galleryRightRows =
      [ ' x   ', ' xx  ', ' xxx ', ' xx  ', ' x   ' ];
  static const List<String> _galleryExtensionRows =
      [ 'xxxxx', '     ', 'xxxxx', ' xxx ', '  x  ' ];
  static const List<String> _panelExtensionRows =
      [ 'xxxxxx ', 'x      ', 'x      ', 'x  x  x', 'x   xxx', 'x   xxx', '   xxxx' ];

  static String _colourHex( WxColour c ) {
    String h( int v ) => v.toRadixString( 16 ).padLeft( 2, '0' );
    return '#${h( c.getRed() )}${h( c.getGreen() )}${h( c.getBlue() )}';
  }

  /// C++: wxBitmapBundle::FromBitmap(wxRibbonLoadPixmap(xpm, colour))
  static WxBitmapBundle _bundleFromRows( List<String> rows, WxColour colour ) {
    final h = rows.length;
    final w = rows[0].length;
    final sb = StringBuffer(
        '<svg xmlns="http://www.w3.org/2000/svg" width="$w" height="$h" '
        'viewBox="0 0 $w $h" shape-rendering="crispEdges" fill="${_colourHex( colour )}">' );
    for (int y = 0; y < h; ++y) {
      int x = 0;
      while (x < w) {
        if (rows[y][x] == 'x') {
          final x0 = x;
          while (x < w && rows[y][x] == 'x') {
            ++x;
          }
          sb.write( '<rect x="$x0" y="$y" width="${x - x0}" height="1"/>' );
        } else {
          ++x;
        }
      }
    }
    sb.write( '</svg>' );
    return WxBitmapBundle.fromSVG( sb.toString(), WxSize( w, h ) );
  }

  static WxPen _pen( WxColour colour ) => WxPen( colour );
  static WxBrush _brush( WxColour colour ) => WxBrush( colour );

  // ------------------------- Colour scheme ----------------------------------

  static ({WxColour primary, WxColour secondary, WxColour tertiary}) _getDefaultColourScheme() {
    if (_ribbonIsDark()) {
      return (
        primary: _ribbonSystemColour( wxSYS_COLOUR_WINDOW ),
        secondary: _ribbonSystemColour( wxSYS_COLOUR_HIGHLIGHT ),
        tertiary: _ribbonSystemColour( wxSYS_COLOUR_HIGHLIGHTTEXT ),
      );
    }
    return (
      primary: WxColour( 194, 216, 241 ),
      secondary: WxColour( 255, 223, 114 ),
      tertiary: WxColour( 0, 0, 0 ),
    );
  }

  @override
  void updateColoursFromSystem() {
    final scheme = _getDefaultColourScheme();
    setColourScheme( scheme.primary, scheme.secondary, scheme.tertiary );
  }

  @override
  ({WxColour primary, WxColour secondary, WxColour tertiary}) getColourScheme() => (
    primary: _primarySchemeColour,
    secondary: _secondarySchemeColour,
    tertiary: _tertiarySchemeColour,
  );

  @override
  void setColourScheme( WxColour primary, WxColour secondary, WxColour tertiary ) {
    _primarySchemeColour = primary;
    _secondarySchemeColour = secondary;
    _tertiarySchemeColour = tertiary;

    final primaryHsl = _WxRibbonHSLColour.fromColour( primary );
    final secondaryHsl = _WxRibbonHSLColour.fromColour( secondary );
    // tertiary is not used for anything

    // Map saturation of primary from [0, 1] to [.25, .75]
    bool primaryIsGray = false;
    // A higher threshold in dark mode prevents almost zero
    // saturation from being mapped to a visible hue
    final graySaturationThreshold = _ribbonIsDark() ? 0.05 : 0.01;
    if (primaryHsl.saturation <= graySaturationThreshold) {
      primaryIsGray = true;
    } else {
      primaryHsl.saturation = cos( primaryHsl.saturation * pi ) * -0.25 + 0.5;
    }

    // Map luminance of primary from [0, 1] to [.23, .83]
    primaryHsl.luminance = cos( primaryHsl.luminance * pi ) * -0.3 + 0.53;

    // Map saturation of secondary from [0, 1] to [0.16, 0.84]
    bool secondaryIsGray = false;
    if (secondaryHsl.saturation <= graySaturationThreshold) {
      secondaryIsGray = true;
    } else {
      secondaryHsl.saturation = cos( secondaryHsl.saturation * pi ) * -0.34 + 0.5;
    }

    // Map luminance of secondary from [0, 1] to [0.1, 0.9]
    secondaryHsl.luminance = cos( secondaryHsl.luminance * pi ) * -0.4 + 0.5;

    WxColour likePrimary( double h, double s, double l ) =>
        primaryHsl.shiftHue( h ).saturated( primaryIsGray ? 0.0 : s ).adjustLuminance( l ).toRGB();
    WxColour likeSecondary( double h, double s, double l ) =>
        secondaryHsl.shiftHue( h ).saturated( secondaryIsGray ? 0.0 : s ).adjustLuminance( l ).toRGB();

    // The following lines are generated from art_msw.cpp (SetColourScheme).
    _pageBorderPen = _pen( likePrimary(1.4, 0.00, -0.08) );
    _pageBackgroundTopColour = likePrimary(-0.1, -0.03, 0.12);
    _pageHoverBackgroundTopColour = likePrimary(-2.8, 0.27, 0.17);
    _pageBackgroundTopGradientColour = likePrimary(0.1, -0.10, 0.08);
    _pageHoverBackgroundTopGradientColour = likePrimary(3.2, 0.16, 0.13);
    _pageBackgroundColour = likePrimary(0.4, -0.09, 0.05);
    _pageHoverBackgroundColour = likePrimary(0.1, 0.19, 0.10);
    _pageBackgroundGradientColour = likePrimary(-3.2, 0.27, 0.10);
    _pageHoverBackgroundGradientColour = likePrimary(1.8, 0.01, 0.15);
    _tabActiveBackgroundColour = likePrimary(-0.1, -0.31, 0.16);
    _tabActiveBackgroundGradientColour = likePrimary(-0.1, -0.03, 0.12);
    _tabSeparatorColour = likePrimary(0.9, 0.24, 0.05);
    _tabCtrlBackgroundBrush = _brush( likePrimary(1.0, 0.39, 0.07) );
    _tabHoverBackgroundColour = likePrimary(1.3, 0.15, 0.10);
    _tabHoverBackgroundTopColour = likePrimary(1.4, 0.36, 0.08);
    _tabBorderPen = _pen( likePrimary(1.4, 0.03, -0.05) );
    _tabSeparatorGradientColour = likePrimary(1.7, -0.15, -0.18);
    _tabHoverBackgroundTopGradientColour = likePrimary(1.8, 0.34, 0.13);
    _tabLabelColour = likePrimary(4.3, 0.13, -0.49);
    _tabActiveLabelColour = _tabLabelColour;
    _tabHoverLabelColour = _tabLabelColour;
    _tabHoverBackgroundGradientColour = likeSecondary(-1.5, -0.34, 0.01);
    _panelMinimisedBorderGradientPen = _pen( likePrimary(-6.9, -0.17, -0.09) );
    _panelMinimisedBorderPen = _pen( likePrimary(-5.3, -0.24, -0.06) );
    _panelHoverBorderGradientPen = _pen( likePrimary(-5.2, -0.15, -0.06) );
    _panelBorderGradientPen = _pen( likePrimary(-5.2, -0.15, -0.06) );
    _panelHoverBorderPen = _pen( likePrimary(-2.8, -0.32, 0.02) );
    _panelBorderPen = _pen( likePrimary(-2.8, -0.32, 0.02) );
    _panelLabelBackgroundBrush = _brush( likePrimary(-1.5, 0.03, 0.05) );
    _panelActiveBackgroundGradientColour = likePrimary(0.5, 0.34, 0.05);
    _panelHoverLabelBackgroundBrush = _brush( likePrimary(1.0, 0.30, 0.09) );
    _panelActiveBackgroundTopGradientColour = likePrimary(1.4, -0.17, -0.13);
    _panelActiveBackgroundColour = likePrimary(1.6, -0.18, -0.18);
    _panelActiveBackgroundTopColour = likePrimary(1.7, -0.20, -0.03);
    _panelLabelColour = likePrimary(2.8, -0.14, -0.35);
    _panelHoverLabelColour = _panelLabelColour;
    _panelMinimisedLabelColour = _tabLabelColour;
    _panelHoverButtonBackgroundBrush = _brush( likeSecondary(-0.9, 0.16, -0.07) );
    _panelHoverButtonBorderPen = _pen( likeSecondary(-3.9, -0.16, -0.14) );
    setColour( WxRibbonArt.panelButtonFaceColour, likePrimary(1.4, -0.21, -0.23) );
    setColour( WxRibbonArt.panelButtonHoverFaceColour, likePrimary(1.5, -0.24, -0.29) );
    _ribbonToggleBrush = _brush( likeSecondary(-0.9, 0.16, -0.07) );
    _ribbonTogglePen = _pen( likeSecondary(-3.9, -0.16, -0.14) );
    setColour( WxRibbonArt.pageToggleFaceColour, likePrimary(1.7, -0.20, -0.15) );
    setColour( WxRibbonArt.pageToggleHoverFaceColour, likePrimary(1.8, -0.23, -0.21) );
    _galleryButtonDisabledBackgroundColour = likePrimary(-2.8, -0.46, 0.09);
    _galleryButtonDisabledBackgroundTopBrush = _brush( likePrimary(-2.8, -0.36, 0.15) );
    _galleryHoverBackgroundBrush = _brush( likePrimary(-0.8, 0.05, 0.15) );
    _galleryBorderPen = _pen( likePrimary(0.7, -0.02, 0.03) );
    _galleryButtonBackgroundTopBrush = _brush( likePrimary(0.8, 0.34, 0.13) );
    _galleryButtonBackgroundColour = likePrimary(1.3, 0.10, 0.08);
    setColour( WxRibbonArt.galleryButtonFaceColour, likePrimary(1.4, -0.21, -0.23) );
    setColour( WxRibbonArt.galleryButtonHoverFaceColour, likePrimary(1.5, -0.24, -0.29) );
    setColour( WxRibbonArt.galleryButtonActiveFaceColour, likePrimary(1.5, -0.24, -0.29) );
    setColour( WxRibbonArt.galleryButtonDisabledFaceColour, likePrimary(0.0, -1.0, 0.0) );
    _galleryButtonDisabledBackgroundGradientColour = likePrimary(1.5, -0.43, 0.12);
    _galleryButtonBackgroundGradientColour = likePrimary(1.7, 0.11, 0.09);
    _galleryItemBorderPen = _pen( likeSecondary(-3.9, -0.16, -0.14) );
    _galleryButtonHoverBackgroundColour = likeSecondary(-0.9, 0.16, -0.07);
    _galleryButtonHoverBackgroundGradientColour = likeSecondary(0.1, 0.12, 0.03);
    _galleryButtonHoverBackgroundTopBrush = _brush( likeSecondary(4.3, 0.16, 0.17) );
    _galleryButtonActiveBackgroundColour = likeSecondary(-9.9, 0.03, -0.22);
    _galleryButtonActiveBackgroundGradientColour = likeSecondary(-9.5, 0.14, -0.11);
    _galleryButtonActiveBackgroundTopBrush = _brush( likeSecondary(-9.0, 0.15, -0.08) );
    _buttonBarLabelColour = _tabLabelColour;
    _buttonBarLabelDisabledColour = _tabLabelColour;
    _buttonBarHoverBorderPen = _pen( likeSecondary(-6.2, -0.47, -0.14) );
    _buttonBarHoverBackgroundGradientColour = likeSecondary(-0.6, 0.16, 0.04);
    _buttonBarHoverBackgroundColour = likeSecondary(-0.2, 0.16, -0.10);
    _buttonBarHoverBackgroundTopGradientColour = likeSecondary(0.2, 0.16, 0.03);
    _buttonBarHoverBackgroundTopColour = likeSecondary(8.8, 0.16, 0.17);
    _buttonBarActiveBorderPen = _pen( likeSecondary(-6.2, -0.47, -0.25) );
    _buttonBarActiveBackgroundTopColour = likeSecondary(-8.4, 0.08, 0.06);
    _buttonBarActiveBackgroundTopGradientColour = likeSecondary(-9.7, 0.13, -0.07);
    _buttonBarActiveBackgroundColour = likeSecondary(-9.9, 0.14, -0.14);
    _buttonBarActiveBackgroundGradientColour = likeSecondary(-8.7, 0.17, -0.03);
    _buttonBarActiveLabelColour = _getContrastingFgColour( _buttonBarLabelColour, _buttonBarActiveBackgroundColour);
    _toolbarBorderPen = _pen( likePrimary(1.4, -0.21, -0.16) );
    setColour( WxRibbonArt.toolbarFaceColour, likePrimary(1.4, -0.17, -0.22) );
    _toolBackgroundTopColour = likePrimary(-1.9, -0.07, 0.06);
    _toolBackgroundTopGradientColour = likePrimary(1.4, 0.12, 0.08);
    _toolBackgroundColour = likePrimary(1.4, -0.09, 0.03);
    _toolBackgroundGradientColour = likePrimary(1.9, 0.11, 0.09);
    _toolHoverBackgroundTopColour = likeSecondary(3.4, 0.11, 0.16);
    _toolHoverBackgroundTopGradientColour = likeSecondary(-1.4, 0.04, 0.08);
    _toolHoverBackgroundColour = likeSecondary(-1.8, 0.16, -0.12);
    _toolHoverBackgroundGradientColour = likeSecondary(-2.6, 0.16, 0.05);
    _toolActiveBackgroundTopColour = likeSecondary(-9.9, -0.12, -0.09);
    _toolActiveBackgroundTopGradientColour = likeSecondary(-8.5, 0.16, -0.12);
    _toolActiveBackgroundColour = likeSecondary(-7.9, 0.16, -0.20);
    _toolActiveBackgroundGradientColour = likeSecondary(-6.6, 0.16, -0.10);

    // For highlighted pages a colour between the active and the hovered page is shown:
    _tabHighlightTopColour = _ribbonAverageColour( _tabActiveBackgroundColour, _tabHoverBackgroundTopColour );
    _tabHighlightTopGradientColour = _ribbonAverageColour( _tabActiveBackgroundGradientColour, _tabHoverBackgroundTopGradientColour );
    _tabHighlightColour = _ribbonAverageColour( _tabActiveBackgroundColour, _tabHoverBackgroundColour );
    _tabHighlightGradientColour = _ribbonAverageColour( _tabActiveBackgroundGradientColour, _tabHoverBackgroundGradientColour );

    // Invalidate cached tab separator
    _cachedTabSeparatorVisibility = -1.0;
  }

  // ------------------------------ Cloning ---------------------------------

  @override
  WxRibbonArtProvider clone() {
    final copy = WxRibbonFlatArtProvider();
    _cloneTo( copy );
    return copy;
  }

  void _cloneTo( WxRibbonFlatArtProvider copy ) {
    for (int i = 0; i < 4; ++i) {
      copy._galleryUpBundle[i] = _galleryUpBundle[i];
      copy._galleryDownBundle[i] = _galleryDownBundle[i];
      copy._galleryExtensionBundle[i] = _galleryExtensionBundle[i];
    }
    for (int i = 0; i < 2; ++i) {
      copy._panelExtensionBundle[i] = _panelExtensionBundle[i];
    }
    // As in the original (CloneTo) the following fields are copied:
    copy._toolbarDropBundle = _toolbarDropBundle;
    copy._primarySchemeColour = _primarySchemeColour;
    copy._secondarySchemeColour = _secondarySchemeColour;
    copy._tertiarySchemeColour = _tertiarySchemeColour;
    copy._pageToggleFaceColour = _pageToggleFaceColour;
    copy._pageToggleHoverFaceColour = _pageToggleHoverFaceColour;
    copy._buttonBarLabelColour = _buttonBarLabelColour;
    copy._buttonBarLabelDisabledColour = _buttonBarLabelDisabledColour;
    copy._buttonBarActiveLabelColour = _buttonBarActiveLabelColour;
    copy._tabLabelColour = _tabLabelColour;
    copy._tabActiveLabelColour = _tabActiveLabelColour;
    copy._tabHoverLabelColour = _tabHoverLabelColour;
    copy._tabSeparatorColour = _tabSeparatorColour;
    copy._tabSeparatorGradientColour = _tabSeparatorGradientColour;
    copy._tabActiveBackgroundColour = _tabActiveBackgroundColour;
    copy._tabActiveBackgroundGradientColour = _tabActiveBackgroundGradientColour;
    copy._tabHoverBackgroundColour = _tabHoverBackgroundColour;
    copy._tabHoverBackgroundGradientColour = _tabHoverBackgroundGradientColour;
    copy._tabHoverBackgroundTopColour = _tabHoverBackgroundTopColour;
    copy._tabHoverBackgroundTopGradientColour = _tabHoverBackgroundTopGradientColour;
    copy._panelLabelColour = _panelLabelColour;
    copy._panelHoverLabelColour = _panelHoverLabelColour;
    copy._panelMinimisedLabelColour = _panelMinimisedLabelColour;
    copy._panelButtonFaceColour = _panelButtonFaceColour;
    copy._panelButtonHoverFaceColour = _panelButtonHoverFaceColour;
    copy._panelActiveBackgroundColour = _panelActiveBackgroundColour;
    copy._panelActiveBackgroundGradientColour = _panelActiveBackgroundGradientColour;
    copy._panelActiveBackgroundTopColour = _panelActiveBackgroundTopColour;
    copy._panelActiveBackgroundTopGradientColour = _panelActiveBackgroundTopGradientColour;
    copy._pageBackgroundColour = _pageBackgroundColour;
    copy._pageBackgroundGradientColour = _pageBackgroundGradientColour;
    copy._pageBackgroundTopColour = _pageBackgroundTopColour;
    copy._pageBackgroundTopGradientColour = _pageBackgroundTopGradientColour;
    copy._pageHoverBackgroundColour = _pageHoverBackgroundColour;
    copy._pageHoverBackgroundGradientColour = _pageHoverBackgroundGradientColour;
    copy._pageHoverBackgroundTopColour = _pageHoverBackgroundTopColour;
    copy._pageHoverBackgroundTopGradientColour = _pageHoverBackgroundTopGradientColour;
    copy._buttonBarHoverBackgroundColour = _buttonBarHoverBackgroundColour;
    copy._buttonBarHoverBackgroundGradientColour = _buttonBarHoverBackgroundGradientColour;
    copy._buttonBarHoverBackgroundTopColour = _buttonBarHoverBackgroundTopColour;
    copy._buttonBarHoverBackgroundTopGradientColour = _buttonBarHoverBackgroundTopGradientColour;
    copy._buttonBarActiveBackgroundColour = _buttonBarActiveBackgroundColour;
    copy._buttonBarActiveBackgroundGradientColour = _buttonBarActiveBackgroundGradientColour;
    copy._buttonBarActiveBackgroundTopColour = _buttonBarActiveBackgroundTopColour;
    copy._buttonBarActiveBackgroundTopGradientColour = _buttonBarActiveBackgroundTopGradientColour;
    copy._galleryButtonBackgroundColour = _galleryButtonBackgroundColour;
    copy._galleryButtonBackgroundGradientColour = _galleryButtonBackgroundGradientColour;
    copy._galleryButtonHoverBackgroundColour = _galleryButtonHoverBackgroundColour;
    copy._galleryButtonHoverBackgroundGradientColour = _galleryButtonHoverBackgroundGradientColour;
    copy._galleryButtonActiveBackgroundColour = _galleryButtonActiveBackgroundColour;
    copy._galleryButtonActiveBackgroundGradientColour = _galleryButtonActiveBackgroundGradientColour;
    copy._galleryButtonDisabledBackgroundColour = _galleryButtonDisabledBackgroundColour;
    copy._galleryButtonDisabledBackgroundGradientColour = _galleryButtonDisabledBackgroundGradientColour;
    copy._galleryButtonFaceColour = _galleryButtonFaceColour;
    copy._galleryButtonHoverFaceColour = _galleryButtonHoverFaceColour;
    copy._galleryButtonActiveFaceColour = _galleryButtonActiveFaceColour;
    copy._galleryButtonDisabledFaceColour = _galleryButtonDisabledFaceColour;
    copy._tabHighlightTopColour = _tabHighlightTopColour;
    copy._tabHighlightTopGradientColour = _tabHighlightTopGradientColour;
    copy._tabHighlightColour = _tabHighlightColour;
    copy._tabHighlightGradientColour = _tabHighlightGradientColour;
    copy._tabCtrlBackgroundBrush = _tabCtrlBackgroundBrush;
    copy._panelLabelBackgroundBrush = _panelLabelBackgroundBrush;
    copy._panelHoverLabelBackgroundBrush = _panelHoverLabelBackgroundBrush;
    copy._panelHoverButtonBackgroundBrush = _panelHoverButtonBackgroundBrush;
    copy._galleryHoverBackgroundBrush = _galleryHoverBackgroundBrush;
    copy._galleryButtonBackgroundTopBrush = _galleryButtonBackgroundTopBrush;
    copy._galleryButtonHoverBackgroundTopBrush = _galleryButtonHoverBackgroundTopBrush;
    copy._galleryButtonActiveBackgroundTopBrush = _galleryButtonActiveBackgroundTopBrush;
    copy._galleryButtonDisabledBackgroundTopBrush = _galleryButtonDisabledBackgroundTopBrush;
    copy._ribbonToggleBrush = _ribbonToggleBrush;
    copy._tabLabelFont = _tabLabelFont;
    copy._buttonBarLabelFont = _buttonBarLabelFont;
    copy._panelLabelFont = _panelLabelFont;
    copy._pageBorderPen = _pageBorderPen;
    copy._panelBorderPen = _panelBorderPen;
    copy._panelBorderGradientPen = _panelBorderGradientPen;
    copy._panelHoverBorderPen = _panelHoverBorderPen;
    copy._panelHoverBorderGradientPen = _panelHoverBorderGradientPen;
    copy._panelMinimisedBorderPen = _panelMinimisedBorderPen;
    copy._panelMinimisedBorderGradientPen = _panelMinimisedBorderGradientPen;
    copy._panelHoverButtonBorderPen = _panelHoverButtonBorderPen;
    copy._tabBorderPen = _tabBorderPen;
    copy._galleryBorderPen = _galleryBorderPen;
    copy._buttonBarHoverBorderPen = _buttonBarHoverBorderPen;
    copy._buttonBarActiveBorderPen = _buttonBarActiveBorderPen;
    copy._galleryItemBorderPen = _galleryItemBorderPen;
    copy._toolbarBorderPen = _toolbarBorderPen;
    copy._ribbonTogglePen = _ribbonTogglePen;
    copy._flags = _flags;
    copy._tabSeparationSize = _tabSeparationSize;
    copy._pageBorderLeft = _pageBorderLeft;
    copy._pageBorderTop = _pageBorderTop;
    copy._pageBorderRight = _pageBorderRight;
    copy._pageBorderBottom = _pageBorderBottom;
    copy._panelXSeparationSize = _panelXSeparationSize;
    copy._panelYSeparationSize = _panelYSeparationSize;
    copy._galleryBitmapPaddingLeftSize = _galleryBitmapPaddingLeftSize;
    copy._galleryBitmapPaddingRightSize = _galleryBitmapPaddingRightSize;
    copy._galleryBitmapPaddingTopSize = _galleryBitmapPaddingTopSize;
    copy._galleryBitmapPaddingBottomSize = _galleryBitmapPaddingBottomSize;
  }

  // ------------------------- Flags, metrics, fonts ----------------------

  @override
  int get flags => _flags;

  @override
  set flags( int flags ) {
    if (((flags ^ _flags) & WxRibbonBarOption.flowVertical) != 0) {
      if ((flags & WxRibbonBarOption.flowVertical) != 0) {
        _pageBorderLeft++;
        _pageBorderRight++;
        _pageBorderTop--;
        _pageBorderBottom--;
      } else {
        _pageBorderLeft--;
        _pageBorderRight--;
        _pageBorderTop++;
        _pageBorderBottom++;
      }
    }
    _flags = flags;

    // Some bitmaps have to be reloaded when the flags change
    for (final id in const [
      WxRibbonArt.galleryButtonFaceColour,
      WxRibbonArt.galleryButtonHoverFaceColour,
      WxRibbonArt.galleryButtonActiveFaceColour,
      WxRibbonArt.galleryButtonDisabledFaceColour,
      WxRibbonArt.panelButtonFaceColour,
      WxRibbonArt.panelButtonHoverFaceColour,
    ]) {
      setColour( id, getColour( id ) );
    }
  }

  @override
  int getMetric( int id ) {
    switch (id) {
      case WxRibbonArt.tabSeparationSize:
        return _tabSeparationSize;
      case WxRibbonArt.pageBorderLeftSize:
        return _pageBorderLeft;
      case WxRibbonArt.pageBorderTopSize:
        return _pageBorderTop;
      case WxRibbonArt.pageBorderRightSize:
        return _pageBorderRight;
      case WxRibbonArt.pageBorderBottomSize:
        return _pageBorderBottom;
      case WxRibbonArt.panelXSeparationSize:
        return _panelXSeparationSize;
      case WxRibbonArt.panelYSeparationSize:
        return _panelYSeparationSize;
      case WxRibbonArt.toolGroupSeparationSize:
        return _toolGroupSeparationSize;
      case WxRibbonArt.galleryBitmapPaddingLeftSize:
        return _galleryBitmapPaddingLeftSize;
      case WxRibbonArt.galleryBitmapPaddingRightSize:
        return _galleryBitmapPaddingRightSize;
      case WxRibbonArt.galleryBitmapPaddingTopSize:
        return _galleryBitmapPaddingTopSize;
      case WxRibbonArt.galleryBitmapPaddingBottomSize:
        return _galleryBitmapPaddingBottomSize;
      default:
        throw ArgumentError( 'Invalid metric id: $id' );
    }
  }

  @override
  void setMetric( int id, int newValue ) {
    switch (id) {
      case WxRibbonArt.tabSeparationSize:
        _tabSeparationSize = newValue;
        break;
      case WxRibbonArt.pageBorderLeftSize:
        _pageBorderLeft = newValue;
        break;
      case WxRibbonArt.pageBorderTopSize:
        _pageBorderTop = newValue;
        break;
      case WxRibbonArt.pageBorderRightSize:
        _pageBorderRight = newValue;
        break;
      case WxRibbonArt.pageBorderBottomSize:
        _pageBorderBottom = newValue;
        break;
      case WxRibbonArt.panelXSeparationSize:
        _panelXSeparationSize = newValue;
        break;
      case WxRibbonArt.panelYSeparationSize:
        _panelYSeparationSize = newValue;
        break;
      case WxRibbonArt.toolGroupSeparationSize:
        _toolGroupSeparationSize = newValue;
        break;
      case WxRibbonArt.galleryBitmapPaddingLeftSize:
        _galleryBitmapPaddingLeftSize = newValue;
        break;
      case WxRibbonArt.galleryBitmapPaddingRightSize:
        _galleryBitmapPaddingRightSize = newValue;
        break;
      case WxRibbonArt.galleryBitmapPaddingTopSize:
        _galleryBitmapPaddingTopSize = newValue;
        break;
      case WxRibbonArt.galleryBitmapPaddingBottomSize:
        _galleryBitmapPaddingBottomSize = newValue;
        break;
      default:
        throw ArgumentError( 'Invalid metric id: $id' );
    }
  }

  @override
  void setFont( int id, WxFont font ) {
    switch (id) {
      case WxRibbonArt.tabLabelFont:
        _tabLabelFont = font;
        break;
      case WxRibbonArt.buttonBarLabelFont:
        _buttonBarLabelFont = font;
        break;
      case WxRibbonArt.panelLabelFont:
        _panelLabelFont = font;
        break;
      default:
        throw ArgumentError( 'Invalid font id: $id' );
    }
  }

  @override
  WxFont getFont( int id ) {
    switch (id) {
      case WxRibbonArt.tabLabelFont:
        return _tabLabelFont;
      case WxRibbonArt.buttonBarLabelFont:
        return _buttonBarLabelFont;
      case WxRibbonArt.panelLabelFont:
        return _panelLabelFont;
      default:
        throw ArgumentError( 'Invalid font id: $id' );
    }
  }

  // ------------------------------ Colours ---------------------------------

  @override
  WxColour getColour( int id ) {
    switch (id) {
      case WxRibbonArt.buttonBarLabelColour:
        return _buttonBarLabelColour;
      case WxRibbonArt.buttonBarLabelDisabledColour:
        return _buttonBarLabelDisabledColour;
      case WxRibbonArt.buttonBarHoverBorderColour:
        return _buttonBarHoverBorderPen.getColour();
      case WxRibbonArt.buttonBarHoverBackgroundTopColour:
        return _buttonBarHoverBackgroundTopColour;
      case WxRibbonArt.buttonBarHoverBackgroundTopGradientColour:
        return _buttonBarHoverBackgroundTopGradientColour;
      case WxRibbonArt.buttonBarHoverBackgroundColour:
        return _buttonBarHoverBackgroundColour;
      case WxRibbonArt.buttonBarHoverBackgroundGradientColour:
        return _buttonBarHoverBackgroundGradientColour;
      case WxRibbonArt.buttonBarActiveBorderColour:
        return _buttonBarActiveBorderPen.getColour();
      case WxRibbonArt.buttonBarActiveBackgroundTopColour:
        return _buttonBarActiveBackgroundTopColour;
      case WxRibbonArt.buttonBarActiveBackgroundTopGradientColour:
        return _buttonBarActiveBackgroundTopGradientColour;
      case WxRibbonArt.buttonBarActiveBackgroundColour:
        return _buttonBarActiveBackgroundColour;
      case WxRibbonArt.buttonBarActiveBackgroundGradientColour:
        return _buttonBarActiveBackgroundGradientColour;
      case WxRibbonArt.galleryBorderColour:
        return _galleryBorderPen.getColour();
      case WxRibbonArt.galleryHoverBackgroundColour:
        return _galleryHoverBackgroundBrush.getColour();
      case WxRibbonArt.galleryButtonBackgroundColour:
        return _galleryButtonBackgroundColour;
      case WxRibbonArt.galleryButtonBackgroundGradientColour:
        return _galleryButtonBackgroundGradientColour;
      case WxRibbonArt.galleryButtonBackgroundTopColour:
        return _galleryButtonBackgroundTopBrush.getColour();
      case WxRibbonArt.galleryButtonFaceColour:
        return _galleryButtonFaceColour;
      case WxRibbonArt.galleryButtonHoverBackgroundColour:
        return _galleryButtonHoverBackgroundColour;
      case WxRibbonArt.galleryButtonHoverBackgroundGradientColour:
        return _galleryButtonHoverBackgroundGradientColour;
      case WxRibbonArt.galleryButtonHoverBackgroundTopColour:
        return _galleryButtonHoverBackgroundTopBrush.getColour();
      case WxRibbonArt.galleryButtonHoverFaceColour:
        return _galleryButtonHoverFaceColour;
      case WxRibbonArt.galleryButtonActiveBackgroundColour:
        return _galleryButtonActiveBackgroundColour;
      case WxRibbonArt.galleryButtonActiveBackgroundGradientColour:
        return _galleryButtonActiveBackgroundGradientColour;
      case WxRibbonArt.galleryButtonActiveBackgroundTopColour:
        return _galleryButtonBackgroundTopBrush.getColour();
      case WxRibbonArt.galleryButtonActiveFaceColour:
        return _galleryButtonActiveFaceColour;
      case WxRibbonArt.galleryButtonDisabledBackgroundColour:
        return _galleryButtonDisabledBackgroundColour;
      case WxRibbonArt.galleryButtonDisabledBackgroundGradientColour:
        return _galleryButtonDisabledBackgroundGradientColour;
      case WxRibbonArt.galleryButtonDisabledBackgroundTopColour:
        return _galleryButtonDisabledBackgroundTopBrush.getColour();
      case WxRibbonArt.galleryButtonDisabledFaceColour:
        return _galleryButtonDisabledFaceColour;
      case WxRibbonArt.galleryItemBorderColour:
        return _galleryItemBorderPen.getColour();
      case WxRibbonArt.tabCtrlBackgroundColour:
      case WxRibbonArt.tabCtrlBackgroundGradientColour:
        return _tabCtrlBackgroundBrush.getColour();
      case WxRibbonArt.tabLabelColour:
        return _tabLabelColour;
      case WxRibbonArt.tabActiveLabelColour:
        return _tabActiveLabelColour;
      case WxRibbonArt.tabHoverLabelColour:
        return _tabHoverLabelColour;
      case WxRibbonArt.tabSeparatorColour:
        return _tabSeparatorColour;
      case WxRibbonArt.tabSeparatorGradientColour:
        return _tabSeparatorGradientColour;
      case WxRibbonArt.tabActiveBackgroundTopColour:
      case WxRibbonArt.tabActiveBackgroundTopGradientColour:
        return wxBLACK;
      case WxRibbonArt.tabActiveBackgroundColour:
        return _tabActiveBackgroundColour;
      case WxRibbonArt.tabActiveBackgroundGradientColour:
        return _tabActiveBackgroundGradientColour;
      case WxRibbonArt.tabHoverBackgroundTopColour:
        return _tabHoverBackgroundTopColour;
      case WxRibbonArt.tabHoverBackgroundTopGradientColour:
        return _tabHoverBackgroundTopGradientColour;
      case WxRibbonArt.tabHoverBackgroundColour:
        return _tabHoverBackgroundColour;
      case WxRibbonArt.tabHoverBackgroundGradientColour:
        return _tabHoverBackgroundGradientColour;
      case WxRibbonArt.tabBorderColour:
        return _tabBorderPen.getColour();
      case WxRibbonArt.panelBorderColour:
        return _panelBorderPen.getColour();
      case WxRibbonArt.panelBorderGradientColour:
        return _panelBorderGradientPen.getColour();
      case WxRibbonArt.panelHoverBorderColour:
        return _panelHoverBorderPen.getColour();
      case WxRibbonArt.panelHoverBorderGradientColour:
        return _panelHoverBorderGradientPen.getColour();
      case WxRibbonArt.panelMinimisedBorderColour:
        return _panelMinimisedBorderPen.getColour();
      case WxRibbonArt.panelMinimisedBorderGradientColour:
        return _panelMinimisedBorderGradientPen.getColour();
      case WxRibbonArt.panelLabelBackgroundColour:
      case WxRibbonArt.panelLabelBackgroundGradientColour:
        return _panelLabelBackgroundBrush.getColour();
      case WxRibbonArt.panelLabelColour:
        return _panelLabelColour;
      case WxRibbonArt.panelMinimisedLabelColour:
        return _panelMinimisedLabelColour;
      case WxRibbonArt.panelHoverLabelBackgroundColour:
      case WxRibbonArt.panelHoverLabelBackgroundGradientColour:
        return _panelHoverLabelBackgroundBrush.getColour();
      case WxRibbonArt.panelHoverLabelColour:
        return _panelHoverLabelColour;
      case WxRibbonArt.panelActiveBackgroundTopColour:
        return _panelActiveBackgroundTopColour;
      case WxRibbonArt.panelActiveBackgroundTopGradientColour:
        return _panelActiveBackgroundTopGradientColour;
      case WxRibbonArt.panelActiveBackgroundColour:
        return _panelActiveBackgroundColour;
      case WxRibbonArt.panelActiveBackgroundGradientColour:
        return _panelActiveBackgroundGradientColour;
      case WxRibbonArt.panelButtonFaceColour:
        return _panelButtonFaceColour;
      case WxRibbonArt.panelButtonHoverFaceColour:
        return _panelButtonHoverFaceColour;
      case WxRibbonArt.pageBorderColour:
        return _pageBorderPen.getColour();
      case WxRibbonArt.pageBackgroundTopColour:
        return _pageBackgroundTopColour;
      case WxRibbonArt.pageBackgroundTopGradientColour:
        return _pageBackgroundTopGradientColour;
      case WxRibbonArt.pageBackgroundColour:
        return _pageBackgroundColour;
      case WxRibbonArt.pageBackgroundGradientColour:
        return _pageBackgroundGradientColour;
      case WxRibbonArt.pageHoverBackgroundTopColour:
        return _pageHoverBackgroundTopColour;
      case WxRibbonArt.pageHoverBackgroundTopGradientColour:
        return _pageHoverBackgroundTopGradientColour;
      case WxRibbonArt.pageHoverBackgroundColour:
        return _pageHoverBackgroundColour;
      case WxRibbonArt.pageHoverBackgroundGradientColour:
        return _pageHoverBackgroundGradientColour;
      case WxRibbonArt.toolbarBorderColour:
      case WxRibbonArt.toolbarHoverBorderColour:
        return _toolbarBorderPen.getColour();
      case WxRibbonArt.toolbarFaceColour:
        return _toolFaceColour;
      case WxRibbonArt.pageToggleFaceColour:
        return _pageToggleFaceColour;
      case WxRibbonArt.pageToggleHoverFaceColour:
        return _pageToggleHoverFaceColour;
      case WxRibbonArt.buttonBarLabelHighlightTopColour:
        return _tabHighlightTopColour;
      case WxRibbonArt.buttonBarLabelHighlightGradientTopColour:
        return _tabHighlightTopGradientColour;
      case WxRibbonArt.buttonBarLabelHighlightColour:
        return _tabHighlightColour;
      case WxRibbonArt.buttonBarLabelHighlightGradientColour:
        return _tabHighlightGradientColour;
      case WxRibbonArt.toolBackgroundTopColour:
        return _toolBackgroundTopColour;
      case WxRibbonArt.toolBackgroundTopGradientColour:
        return _toolBackgroundTopGradientColour;
      case WxRibbonArt.toolBackgroundColour:
        return _toolBackgroundColour;
      case WxRibbonArt.toolBackgroundGradientColour:
        return _toolBackgroundGradientColour;
      case WxRibbonArt.toolHoverBackgroundTopColour:
        return _toolHoverBackgroundTopColour;
      case WxRibbonArt.toolHoverBackgroundTopGradientColour:
        return _toolHoverBackgroundTopGradientColour;
      case WxRibbonArt.toolHoverBackgroundColour:
        return _toolHoverBackgroundColour;
      case WxRibbonArt.toolHoverBackgroundGradientColour:
        return _toolHoverBackgroundGradientColour;
      case WxRibbonArt.toolActiveBackgroundTopColour:
        return _toolActiveBackgroundTopColour;
      case WxRibbonArt.toolActiveBackgroundTopGradientColour:
        return _toolActiveBackgroundTopGradientColour;
      case WxRibbonArt.toolActiveBackgroundColour:
        return _toolActiveBackgroundColour;
      case WxRibbonArt.toolActiveBackgroundGradientColour:
        return _toolActiveBackgroundGradientColour;
      default:
        throw ArgumentError( 'Invalid colour id: $id' );
    }
  }

  @override
  void setColour( int id, WxColour colour ) {
    switch (id) {
      case WxRibbonArt.buttonBarLabelColour:
        _buttonBarLabelColour = colour;
        break;
      case WxRibbonArt.buttonBarLabelDisabledColour:
        _buttonBarLabelDisabledColour = colour;
        break;
      case WxRibbonArt.buttonBarHoverBorderColour:
        _buttonBarHoverBorderPen = _pen( colour );
        break;
      case WxRibbonArt.buttonBarHoverBackgroundTopColour:
        _buttonBarHoverBackgroundTopColour = colour;
        break;
      case WxRibbonArt.buttonBarHoverBackgroundTopGradientColour:
        _buttonBarHoverBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.buttonBarHoverBackgroundColour:
        _buttonBarHoverBackgroundColour = colour;
        break;
      case WxRibbonArt.buttonBarHoverBackgroundGradientColour:
        _buttonBarHoverBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.buttonBarActiveBorderColour:
        _buttonBarActiveBorderPen = _pen( colour );
        break;
      case WxRibbonArt.buttonBarActiveBackgroundTopColour:
        _buttonBarActiveBackgroundTopColour = colour;
        break;
      case WxRibbonArt.buttonBarActiveBackgroundTopGradientColour:
        _buttonBarActiveBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.buttonBarActiveBackgroundColour:
        _buttonBarActiveBackgroundColour = colour;
        break;
      case WxRibbonArt.buttonBarActiveBackgroundGradientColour:
        _buttonBarActiveBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.galleryBorderColour:
        _galleryBorderPen = _pen( colour );
        break;
      case WxRibbonArt.galleryHoverBackgroundColour:
        _galleryHoverBackgroundBrush = _brush( colour );
        break;
      case WxRibbonArt.galleryButtonBackgroundColour:
        _galleryButtonBackgroundColour = colour;
        break;
      case WxRibbonArt.galleryButtonBackgroundGradientColour:
        _galleryButtonBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.galleryButtonBackgroundTopColour:
        _galleryButtonBackgroundTopBrush = _brush( colour );
        break;
      case WxRibbonArt.galleryButtonFaceColour:
        _galleryButtonFaceColour = colour;
        if ((_flags & WxRibbonBarOption.flowVertical) != 0)
        {
        _galleryUpBundle[0] = _bundleFromRows( _galleryLeftRows, colour );
        _galleryDownBundle[0] = _bundleFromRows( _galleryRightRows, colour );
        }
        else
        {
        _galleryUpBundle[0] = _bundleFromRows( _galleryUpRows, colour );
        _galleryDownBundle[0] = _bundleFromRows( _galleryDownRows, colour );
        }
        _galleryExtensionBundle[0] = _bundleFromRows( _galleryExtensionRows, colour );
        break;
      case WxRibbonArt.galleryButtonHoverBackgroundColour:
        _galleryButtonHoverBackgroundColour = colour;
        break;
      case WxRibbonArt.galleryButtonHoverBackgroundGradientColour:
        _galleryButtonHoverBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.galleryButtonHoverBackgroundTopColour:
        _galleryButtonHoverBackgroundTopBrush = _brush( colour );
        break;
      case WxRibbonArt.galleryButtonHoverFaceColour:
        _galleryButtonHoverFaceColour = colour;
        if ((_flags & WxRibbonBarOption.flowVertical) != 0)
        {
        _galleryUpBundle[1] = _bundleFromRows( _galleryLeftRows, colour );
        _galleryDownBundle[1] = _bundleFromRows( _galleryRightRows, colour );
        }
        else
        {
        _galleryUpBundle[1] = _bundleFromRows( _galleryUpRows, colour );
        _galleryDownBundle[1] = _bundleFromRows( _galleryDownRows, colour );
        }
        _galleryExtensionBundle[1] = _bundleFromRows( _galleryExtensionRows, colour );
        break;
      case WxRibbonArt.galleryButtonActiveBackgroundColour:
        _galleryButtonActiveBackgroundColour = colour;
        break;
      case WxRibbonArt.galleryButtonActiveBackgroundGradientColour:
        _galleryButtonActiveBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.galleryButtonActiveBackgroundTopColour:
        _galleryButtonActiveBackgroundTopBrush = _brush( colour );
        break;
      case WxRibbonArt.galleryButtonActiveFaceColour:
        _galleryButtonActiveFaceColour = colour;
        if ((_flags & WxRibbonBarOption.flowVertical) != 0)
        {
        _galleryUpBundle[2] = _bundleFromRows( _galleryLeftRows, colour );
        _galleryDownBundle[2] = _bundleFromRows( _galleryRightRows, colour );
        }
        else
        {
        _galleryUpBundle[2] = _bundleFromRows( _galleryUpRows, colour );
        _galleryDownBundle[2] = _bundleFromRows( _galleryDownRows, colour );
        }
        _galleryExtensionBundle[2] = _bundleFromRows( _galleryExtensionRows, colour );
        break;
      case WxRibbonArt.galleryButtonDisabledBackgroundColour:
        _galleryButtonDisabledBackgroundColour = colour;
        break;
      case WxRibbonArt.galleryButtonDisabledBackgroundGradientColour:
        _galleryButtonDisabledBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.galleryButtonDisabledBackgroundTopColour:
        _galleryButtonDisabledBackgroundTopBrush = _brush( colour );
        break;
      case WxRibbonArt.galleryButtonDisabledFaceColour:
        _galleryButtonDisabledFaceColour = colour;
        if ((_flags & WxRibbonBarOption.flowVertical) != 0)
        {
        _galleryUpBundle[3] = _bundleFromRows( _galleryLeftRows, colour );
        _galleryDownBundle[3] = _bundleFromRows( _galleryRightRows, colour );
        }
        else
        {
        _galleryUpBundle[3] = _bundleFromRows( _galleryUpRows, colour );
        _galleryDownBundle[3] = _bundleFromRows( _galleryDownRows, colour );
        }
        _galleryExtensionBundle[3] = _bundleFromRows( _galleryExtensionRows, colour );
        break;
      case WxRibbonArt.galleryItemBorderColour:
        _galleryItemBorderPen = _pen( colour );
        break;
      case WxRibbonArt.tabCtrlBackgroundColour:
      case WxRibbonArt.tabCtrlBackgroundGradientColour:
        _tabCtrlBackgroundBrush = _brush( colour );
        _cachedTabSeparatorVisibility = -1.0;
        break;
      case WxRibbonArt.tabLabelColour:
        _tabLabelColour = colour;
        break;
      case WxRibbonArt.tabActiveLabelColour:
        _tabActiveLabelColour = colour;
        break;
      case WxRibbonArt.tabHoverLabelColour:
        _tabHoverLabelColour = colour;
        break;
      case WxRibbonArt.tabSeparatorColour:
        _tabSeparatorColour = colour;
        _cachedTabSeparatorVisibility = -1.0;
        break;
      case WxRibbonArt.tabSeparatorGradientColour:
        _tabSeparatorGradientColour = colour;
        _cachedTabSeparatorVisibility = -1.0;
        break;
      case WxRibbonArt.tabActiveBackgroundTopColour:
      case WxRibbonArt.tabActiveBackgroundTopGradientColour:
        break;
      case WxRibbonArt.tabActiveBackgroundColour:
        _tabActiveBackgroundColour = colour;
        break;
      case WxRibbonArt.tabActiveBackgroundGradientColour:
        _tabActiveBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.tabHoverBackgroundTopColour:
        _tabHoverBackgroundTopColour = colour;
        break;
      case WxRibbonArt.tabHoverBackgroundTopGradientColour:
        _tabHoverBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.tabHoverBackgroundColour:
        _tabHoverBackgroundColour = colour;
        break;
      case WxRibbonArt.tabHoverBackgroundGradientColour:
        _tabHoverBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.tabBorderColour:
        _tabBorderPen = _pen( colour );
        break;
      case WxRibbonArt.panelBorderColour:
        _panelBorderPen = _pen( colour );
        break;
      case WxRibbonArt.panelBorderGradientColour:
        _panelBorderGradientPen = _pen( colour );
        break;
      case WxRibbonArt.panelHoverBorderColour:
        _panelHoverBorderPen = _pen( colour );
        break;
      case WxRibbonArt.panelHoverBorderGradientColour:
        _panelHoverBorderGradientPen = _pen( colour );
        break;
      case WxRibbonArt.panelMinimisedBorderColour:
        _panelMinimisedBorderPen = _pen( colour );
        break;
      case WxRibbonArt.panelMinimisedBorderGradientColour:
        _panelMinimisedBorderGradientPen = _pen( colour );
        break;
      case WxRibbonArt.panelLabelBackgroundColour:
      case WxRibbonArt.panelLabelBackgroundGradientColour:
        _panelLabelBackgroundBrush = _brush( colour );
        break;
      case WxRibbonArt.panelLabelColour:
        _panelLabelColour = colour;
        break;
      case WxRibbonArt.panelHoverLabelBackgroundColour:
      case WxRibbonArt.panelHoverLabelBackgroundGradientColour:
        _panelHoverLabelBackgroundBrush = _brush( colour );
        break;
      case WxRibbonArt.panelHoverLabelColour:
        _panelHoverLabelColour = colour;
        break;
      case WxRibbonArt.panelMinimisedLabelColour:
        _panelMinimisedLabelColour = colour;
        break;
      case WxRibbonArt.panelActiveBackgroundTopColour:
        _panelActiveBackgroundTopColour = colour;
        break;
      case WxRibbonArt.panelActiveBackgroundTopGradientColour:
        _panelActiveBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.panelActiveBackgroundColour:
        _panelActiveBackgroundColour = colour;
        break;
      case WxRibbonArt.panelActiveBackgroundGradientColour:
        _panelActiveBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.panelButtonFaceColour:
        _panelButtonFaceColour = colour;
        _panelExtensionBundle[0] = _bundleFromRows( _panelExtensionRows, colour );
        break;
      case WxRibbonArt.panelButtonHoverFaceColour:
        _panelButtonHoverFaceColour = colour;
        _panelExtensionBundle[1] = _bundleFromRows( _panelExtensionRows, colour );
        break;
      case WxRibbonArt.pageBorderColour:
        _pageBorderPen = _pen( colour );
        break;
      case WxRibbonArt.pageBackgroundTopColour:
        _pageBackgroundTopColour = colour;
        break;
      case WxRibbonArt.pageBackgroundTopGradientColour:
        _pageBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.pageBackgroundColour:
        _pageBackgroundColour = colour;
        break;
      case WxRibbonArt.pageBackgroundGradientColour:
        _pageBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.pageHoverBackgroundTopColour:
        _pageHoverBackgroundTopColour = colour;
        break;
      case WxRibbonArt.pageHoverBackgroundTopGradientColour:
        _pageHoverBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.pageHoverBackgroundColour:
        _pageHoverBackgroundColour = colour;
        break;
      case WxRibbonArt.pageHoverBackgroundGradientColour:
        _pageHoverBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.toolbarBorderColour:
      case WxRibbonArt.toolbarHoverBorderColour:
        _toolbarBorderPen = _pen( colour );
        break;
      case WxRibbonArt.toolbarFaceColour:
        _toolFaceColour = colour;
        _toolbarDropBundle = _bundleFromRows( _galleryDownRows, colour );
        break;
      case WxRibbonArt.pageToggleFaceColour:
        _pageToggleFaceColour = colour;
        break;
      case WxRibbonArt.pageToggleHoverFaceColour:
        _pageToggleHoverFaceColour = colour;
        break;
      case WxRibbonArt.buttonBarLabelHighlightTopColour:
        _tabHighlightTopColour = colour;
        break;
      case WxRibbonArt.buttonBarLabelHighlightGradientTopColour:
        _tabHighlightTopGradientColour = colour;
        break;
      case WxRibbonArt.buttonBarLabelHighlightColour:
        _tabHighlightColour = colour;
        break;
      case WxRibbonArt.buttonBarLabelHighlightGradientColour:
        _tabHighlightGradientColour = colour;
        break;
      case WxRibbonArt.toolBackgroundTopColour:
        _toolBackgroundTopColour = colour;
        break;
      case WxRibbonArt.toolBackgroundTopGradientColour:
        _toolBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.toolBackgroundColour:
        _toolBackgroundColour = colour;
        break;
      case WxRibbonArt.toolBackgroundGradientColour:
        _toolBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.toolHoverBackgroundTopColour:
        _toolHoverBackgroundTopColour = colour;
        break;
      case WxRibbonArt.toolHoverBackgroundTopGradientColour:
        _toolHoverBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.toolHoverBackgroundColour:
        _toolHoverBackgroundColour = colour;
        break;
      case WxRibbonArt.toolHoverBackgroundGradientColour:
        _toolHoverBackgroundGradientColour = colour;
        break;
      case WxRibbonArt.toolActiveBackgroundTopColour:
        _toolActiveBackgroundTopColour = colour;
        break;
      case WxRibbonArt.toolActiveBackgroundTopGradientColour:
        _toolActiveBackgroundTopGradientColour = colour;
        break;
      case WxRibbonArt.toolActiveBackgroundColour:
        _toolActiveBackgroundColour = colour;
        break;
      case WxRibbonArt.toolActiveBackgroundGradientColour:
        _toolActiveBackgroundGradientColour = colour;
        break;
      default:
        break;
    }
  }

  // ======================= Drawing methods (Flat) ===========================
  // Sources: art_msw_flat.cpp (overrides) and the parts inherited from wxRibbonMSWArtProvider
  // from art_msw.cpp (DrawTabCtrlBackground, DrawGalleryBackgroundCommon,
  // DrawMinimisedPanelCommon, DrawButtonBarButtonForeground, DrawToolGroupBackground,
  // DrawDropdownArrow, GetButtonBarLabelColour).
  //
  // Differences from C++:
  //  * no WxMemoryDC: drawTabSeparator draws directly (no bitmap cache)
  //  * DrawLines/DrawPolygon with offset: helpers _drawLinesAt/_drawPolygonAt
  //  * wxDCClipper: _withClip restores the previous clipping region
  //  * GetRight() = x+width-1, GetBottom() = y+height-1 as in wxRect

  static void _drawLinesAt( WxDC dc, List<WxPoint> pts, int ox, int oy ) {
    dc.drawLines( [ for (final p in pts) WxPoint( p.x + ox, p.y + oy ) ] );
  }

  static void _drawPolygonAt( WxDC dc, List<WxPoint> pts, int ox, int oy ) {
    dc.drawPolygon( pts, xOffset: ox, yOffset: oy );
  }

  /// wxDCClipper: clips to [rect] and restores the old region afterwards
  static void _withClip( WxDC dc, WxRect rect, void Function() draw ) {
    final old = dc.getClippingBox();
    dc.setClippingRegion( rect.x, rect.y, rect.width, rect.height );
    try {
      draw();
    } finally {
      dc.destroyClippingRegion();
      if (old != null) {
        dc.setClippingRegion( old.x, old.y, old.width, old.height );
      }
    }
  }

  /// Size of the toggle and help buttons in touch mode (they lie in the
  /// row of the tabs, which is [_ribbonTouchTarget] high)
  static const int _touchBarButton = _ribbonTouchTarget - 4;

  static WxPen _penW( WxColour colour, int width ) => WxPen( colour, width: width );

  static WxRect _copyRect( WxRect r ) => WxRect( r.x, r.y, r.width, r.height );

  // ------------------------------- Tabs ------------------------------------

  @override
  void drawTabCtrlBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    dc.setPen( wxTRANSPARENT_PEN );
    dc.setBrush( _tabCtrlBackgroundBrush );
    dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );

    dc.setPen( _pageBorderPen );
    if (rect.width > 6) {
      dc.drawLine( rect.x + 3, rect.y + rect.height - 1,
          rect.x + rect.width - 3, rect.y + rect.height - 1 );
    } else {
      dc.drawLine( rect.x, rect.y + rect.height - 1,
          rect.x + rect.width, rect.y + rect.height - 1 );
    }
  }

  @override
  void drawTab( WxDC dc, WxWindow wnd, WxRibbonPageTabInfo tab ) {
    final tr = tab.rect;
    if (tr.height <= 2) {
      return;
    }

    if (tab.active || tab.hovered || tab.highlight) {
      WxColour? bgColour;
      int heightDec = 3;
      if (tab.active) {
        bgColour = _tabActiveBackgroundColour;
        heightDec = 2;
      } else if (tab.hovered) {
        bgColour = _tabHoverBackgroundColour;
      } else if (tab.highlight) {
        bgColour = _tabHighlightColour;
      }
      final bw = tr.width - 4;
      final bh = tr.height - heightDec;
      if (bgColour != null && bw > 0 && bh > 0) {
        dc.setPen( wxTRANSPARENT_PEN );
        dc.setBrush( WxBrush( bgColour ) );
        dc.drawRectangle( tr.x + 2, tr.y + 2, bw, bh );
      }

      final borderPoints = [
        WxPoint( 1, tr.height - 2 ),
        WxPoint( 1, 3 ),
        WxPoint( 3, 1 ),
        WxPoint( tr.width - 4, 1 ),
        WxPoint( tr.width - 2, 3 ),
        WxPoint( tr.width - 2, tr.height - 1 ),
      ];
      dc.setPen( _tabBorderPen );
      _drawLinesAt( dc, borderPoints, tr.x, tr.y );

      if (tab.active) {
        // Give the tab an outward curved border at the bottom
        dc.drawPoint( tr.x, tr.y + tr.height - 2 );
        dc.drawPoint( tr.x + tr.width - 1, tr.y + tr.height - 2 );

        dc.setPen( WxPen( _tabActiveBackgroundColour ) );

        dc.drawPoint( tr.x + 1, tr.y + tr.height - 2 );
        dc.drawPoint( tr.x + tr.width - 2, tr.y + tr.height - 2 );
        dc.drawPoint( tr.x + 1, tr.y + tr.height - 1 );
        dc.drawPoint( tr.x, tr.y + tr.height - 1 );
        dc.drawPoint( tr.x + tr.width - 2, tr.y + tr.height - 1 );
        dc.drawPoint( tr.x + tr.width - 1, tr.y + tr.height - 1 );
      }
    }

    final page = tab.page;
    if (page == null) {
      return;
    }

    if ((_flags & WxRibbonBarOption.showPageIcons) != 0) {
      final icon = page.getIcon();
      if (_ribbonBitmapReady( dc, icon )) {
        int x = tr.x + 4;
        if ((_flags & WxRibbonBarOption.showPageLabels) == 0) {
          x = tr.x + (tr.width - _bmpW( icon )) ~/ 2;
        }
        dc.drawBitmap( icon!, x, tr.y + 1 + (tr.height - 1 - _bmpH( icon )) ~/ 2 );
      }
    }
    if ((_flags & WxRibbonBarOption.showPageLabels) != 0) {
      final label = page.getLabel();
      if (label.isNotEmpty) {
        dc.setFont( _wxControlFont( _tabLabelFont ) );

        if (tab.active) {
          dc.setTextForeground( _tabActiveLabelColour );
        } else if (tab.hovered) {
          dc.setTextForeground( _tabHoverLabelColour );
        } else {
          dc.setTextForeground( _tabLabelColour );
        }

        dc.setBackgroundMode( wxBRUSHSTYLE_TRANSPARENT );

        final ext = dc.getTextExtent( label );
        final textWidth = ext.x;
        final textHeight = ext.y;
        int width = tr.width - 5;
        int x = tr.x + 3;
        if ((_flags & WxRibbonBarOption.showPageIcons) != 0) {
          final icon = page.getIcon();
          if (_ribbonBitmapReady( dc, icon )) {
            final iconWidth = _bmpW( icon );
            x += 3 + iconWidth;
            width -= 3 + iconWidth;
          }
        }
        final y = tr.y + (tr.height - textHeight) ~/ 2;

        if (width <= textWidth) {
          _withClip( dc, WxRect( x, tr.y, width, tr.height ), () {
            dc.drawText( label, x, y );
          } );
        } else {
          dc.drawText( label, x + (width - textWidth) ~/ 2 + 1, y );
        }
      }
    }
  }

  @override
  void drawTabSeparator( WxDC dc, WxWindow wnd, WxRect rect, double visibility ) {
    if (visibility <= 0.0) {
      return;
    }
    if (visibility > 1.0) {
      visibility = 1.0;
    }

    // C++ draws into a cached bitmap (wxMemoryDC) and copies it. Here
    // it is drawn directly, the result is the same.
    drawTabCtrlBackground( dc, wnd, rect );

    final x = rect.x + rect.width ~/ 2;
    final bg = _tabCtrlBackgroundBrush.colour;
    int mix( int sep, int back ) => (sep * visibility + back * (1.0 - visibility) + 0.5).toInt() & 0xFF;
    final r = mix( _tabSeparatorColour.getRed(), bg.getRed() );
    final g = mix( _tabSeparatorColour.getGreen(), bg.getGreen() );
    final b = mix( _tabSeparatorColour.getBlue(), bg.getBlue() );

    dc.setPen( WxPen( WxColour( r, g, b ) ) );
    dc.drawLine( x, rect.y, x, rect.y + rect.height - 1 );
  }

  // --------------------------- Page background ---------------------------

  /// C++: DrawPartialPageBackground(dc, wnd, rect, allow_hovered)
  void drawPartialPageBackground( WxDC dc, WxWindow wnd, WxRect rect,
      { bool allowHovered = true } ) {
    // Assumption: wnd is a child of a ribbon page. A hovered panel
    // in between changes the background.
    var offset = wnd.getPosition();
    WxRibbonPage? page;
    WxWindow? parent = wnd.getParent();
    WxRibbonPanel? panel = wnd is WxRibbonPanel ? wnd : null;
    bool hovered = false;

    if (panel != null) {
      hovered = allowHovered && panel.isHovered();
      final dummy = panel.getExpandedDummy();
      if (dummy != null) {
        offset = dummy.getPosition();
        parent = dummy.getParent();
      }
    }
    for (; parent != null; parent = parent.getParent()) {
      if (panel == null) {
        if (parent is WxRibbonPanel) {
          panel = parent;
          hovered = allowHovered && panel.isHovered();
          final dummy = panel.getExpandedDummy();
          if (dummy != null) {
            parent = dummy;
          }
        }
      }
      if (parent is WxRibbonPage) {
        page = parent;
        break;
      }
      final pp = parent!.getPosition();
      offset = WxPoint( offset.x + pp.x, offset.y + pp.y );
    }
    if (page != null) {
      _drawPartialPageBackgroundPage( dc, wnd, rect, page, offset, hovered );
      return;
    }

    // No page found: fill with white brush
    dc.setBrush( wxWHITE_BRUSH );
    dc.setPen( wxTRANSPARENT_PEN );
    dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );
  }

  /// C++: DrawPartialPageBackground(dc, wnd, r, page, offset, hovered)
  void _drawPartialPageBackgroundPage( WxDC dc, WxWindow wnd, WxRect r,
      WxRibbonPage page, WxPoint offset, bool hovered ) {
    WxRect background;

    if (wnd.getSizer() != null && !identical( wnd.getParent(), page )) {
      final ps = wnd.getParent()!.getSize();
      background = WxRect( 0, 0, ps.x, ps.y );
      offset = WxPoint( 0, 0 );
    } else {
      final ps = page.getSize();
      background = page.adjustRectToIncludeScrollButtons( WxRect( 0, 0, ps.x, ps.y ) );
      background = WxRect( background.x, background.y, background.width, background.height - 2 );
    }
    final paintX = r.x + offset.x;
    final paintY = r.y + offset.y;

    // Limit vertically to the background only, but allow the full width,
    // because expanded panels can be wider than the page.
    int rx = paintX, ry = paintY, rw = r.width, rh = r.height;
    if (ry < background.y) {
      rh -= (background.y - ry);
      ry = background.y;
    }
    final bgBottom = background.y + background.height - 1;
    if (ry + rh - 1 > bgBottom) {
      rh = bgBottom - ry + 1;
    }
    rx -= offset.x;
    ry -= offset.y;

    if (rw > 0 && rh > 0) {
      final bgColour = hovered ? _pageHoverBackgroundColour : _pageBackgroundColour;
      dc.setPen( wxTRANSPARENT_PEN );
      dc.setBrush( WxBrush( bgColour ) );
      dc.drawRectangle( rx, ry, rw, rh );
    }
  }

  @override
  void drawPageBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    dc.setPen( wxTRANSPARENT_PEN );
    dc.setBrush( _tabCtrlBackgroundBrush );

    // Borders left, right and bottom
    dc.drawRectangle( rect.x, rect.y, 2, rect.height );
    dc.drawRectangle( rect.x + rect.width - 2, rect.y, 2, rect.height );
    dc.drawRectangle( rect.x, rect.y + rect.height - 2, rect.width, 2 );

    final bw = rect.width - 4;
    final bh = rect.height - 2;
    if (bw > 0 && bh > 0) {
      dc.setBrush( WxBrush( _pageBackgroundColour ) );
      dc.drawRectangle( rect.x + 2, rect.y, bw, bh );
    }

    final borderPoints = [
      WxPoint( 2, 0 ),
      WxPoint( 1, 1 ),
      WxPoint( 1, rect.height - 4 ),
      WxPoint( 3, rect.height - 2 ),
      WxPoint( rect.width - 4, rect.height - 2 ),
      WxPoint( rect.width - 2, rect.height - 4 ),
      WxPoint( rect.width - 2, 1 ),
      WxPoint( rect.width - 4, -1 ),
    ];
    dc.setPen( _pageBorderPen );
    _drawLinesAt( dc, borderPoints, rect.x, rect.y );
  }

  // ---------------------------- Scroll buttons -----------------------------

  @override
  void drawScrollButton( WxDC dc, WxWindow wnd, WxRect rect_, int style ) {
    var rect = _copyRect( rect_ );
    final dir = style & WxRibbonScrollButtonStyle.directionMask;

    if ((style & WxRibbonScrollButtonStyle.forMask) == WxRibbonScrollButtonStyle.forPage) {
      dc.setPen( wxTRANSPARENT_PEN );
      dc.setBrush( _tabCtrlBackgroundBrush );
      dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );
      dc.setClippingRegion( rect.x, rect.y, rect.width, rect.height );
      switch (dir) {
        case WxRibbonScrollButtonStyle.left:
          rect = WxRect( rect.x + 1, rect.y - 1, rect.width - 1, rect.height );
          break;
        case WxRibbonScrollButtonStyle.right:
          rect = WxRect( rect.x, rect.y - 1, rect.width - 1, rect.height );
          break;
        case WxRibbonScrollButtonStyle.up:
          rect = WxRect( rect.x + 1, rect.y - 1, rect.width - 2, rect.height + 1 );
          break;
        case WxRibbonScrollButtonStyle.down:
          rect = WxRect( rect.x + 1, rect.y, rect.width - 2, rect.height - 1 );
          break;
      }
    }

    {
      final bw = rect.width - 2;
      final bh = rect.height - 2;
      if (bw > 0 && bh > 0) {
        dc.setPen( wxTRANSPARENT_PEN );
        dc.setBrush( WxBrush( _pageBackgroundColour ) );
        dc.drawRectangle( rect.x + 1, rect.y + 1, bw, bh );
      }
    }

    {
      List<WxPoint> bp;
      switch (dir) {
        case WxRibbonScrollButtonStyle.left:
          bp = [
            WxPoint( 2, 0 ), WxPoint( rect.width - 1, 0 ),
            WxPoint( rect.width - 1, rect.height - 1 ), WxPoint( 2, rect.height - 1 ),
            WxPoint( 0, rect.height - 3 ), WxPoint( 0, 2 ),
          ];
          break;
        case WxRibbonScrollButtonStyle.right:
          bp = [
            WxPoint( 0, 0 ), WxPoint( rect.width - 3, 0 ),
            WxPoint( rect.width - 1, 2 ), WxPoint( rect.width - 1, rect.height - 3 ),
            WxPoint( rect.width - 3, rect.height - 1 ), WxPoint( 0, rect.height - 1 ),
          ];
          break;
        case WxRibbonScrollButtonStyle.up:
          bp = [
            WxPoint( 2, 0 ), WxPoint( rect.width - 3, 0 ),
            WxPoint( rect.width - 1, 2 ), WxPoint( rect.width - 1, rect.height - 1 ),
            WxPoint( 0, rect.height - 1 ), WxPoint( 0, 2 ),
          ];
          break;
        default:   // down
          bp = [
            WxPoint( 0, 0 ), WxPoint( rect.width - 1, 0 ),
            WxPoint( rect.width - 1, rect.height - 3 ), WxPoint( rect.width - 3, rect.height - 1 ),
            WxPoint( 2, rect.height - 1 ), WxPoint( 0, rect.height - 3 ),
          ];
      }
      bp.add( bp[0] );

      dc.setPen( _pageBorderPen );
      _drawLinesAt( dc, bp, rect.x, rect.y );
    }

    {
      // NB: The code for hover/active is provisional in C++
      final active = (style & WxRibbonScrollButtonStyle.active) != 0 ? 1 : 0;
      List<WxPoint> ap;
      switch (dir) {
        case WxRibbonScrollButtonStyle.left:
          {
            final p0 = WxPoint( rect.width ~/ 2 - 2, rect.height ~/ 2 + active );
            ap = [ p0, WxPoint( p0.x + 3, p0.y - 3 ), WxPoint( p0.x + 3, p0.y + 3 ) ];
          }
          break;
        case WxRibbonScrollButtonStyle.right:
          {
            final p0 = WxPoint( rect.width ~/ 2 + 2, rect.height ~/ 2 + active );
            ap = [ p0, WxPoint( p0.x - 3, p0.y - 3 ), WxPoint( p0.x - 3, p0.y + 3 ) ];
          }
          break;
        case WxRibbonScrollButtonStyle.up:
          {
            final p0 = WxPoint( rect.width ~/ 2, rect.height ~/ 2 - 2 + active );
            ap = [ p0, WxPoint( p0.x + 3, p0.y + 3 ), WxPoint( p0.x - 3, p0.y + 3 ) ];
          }
          break;
        default:   // down
          {
            final p0 = WxPoint( rect.width ~/ 2, rect.height ~/ 2 + 2 + active );
            ap = [ p0, WxPoint( p0.x - 3, p0.y - 3 ), WxPoint( p0.x + 3, p0.y - 3 ) ];
          }
      }

      dc.setPen( wxTRANSPARENT_PEN );
      dc.setBrush( WxBrush( (style & WxRibbonScrollButtonStyle.hovered) != 0
          ? _tabActiveBackgroundColour : _tabLabelColour ) );
      _drawPolygonAt( dc, ap, rect.x, rect.y );
    }
  }

  // ------------------------------ Panels -----------------------------------

  /// C++: DrawDropdownArrow
  void _drawDropdownArrow( WxDC dc, int x, int y, WxColour colour ) {
    // twice as large for fingers, with the same centre
    final pts = _ribbonTouch()
        ? [ WxPoint( 1, 4 ), WxPoint( -5, -2 ), WxPoint( 7, -2 ) ]
        : [ WxPoint( 1, 2 ), WxPoint( -2, -1 ), WxPoint( 4, -1 ) ];
    dc.setPen( wxTRANSPARENT_PEN );
    dc.setBrush( WxBrush( colour ) );
    _drawPolygonAt( dc, pts, x, y );
  }

  @override
  void drawPanelBackground( WxDC dc, WxRibbonPanel wnd, WxRect rect ) {
    drawPartialPageBackground( dc, wnd, rect, allowHovered: false );

    final trueRect = _removePanelPadding( rect );
    final hasExtButton = wnd.hasExtButton();

    int labelHeight;
    {
      dc.setFont( _wxControlFont( _panelLabelFont ) );
      dc.setPen( wxTRANSPARENT_PEN );
      if (wnd.isHovered()) {
        dc.setBrush( _panelHoverLabelBackgroundBrush );
        dc.setTextForeground( _panelHoverLabelColour );
      } else {
        dc.setBrush( _panelLabelBackgroundBrush );
        dc.setTextForeground( _panelLabelColour );
      }

      String label = wnd.getLabel();
      bool clipLabel = false;
      var labelSize = dc.getTextExtent( label );

      final lrHeight = labelSize.y + 2;
      var labelRect = WxRect( trueRect.x + 1, trueRect.y + trueRect.height - 1 - lrHeight,
          trueRect.width - 2, lrHeight );
      labelHeight = lrHeight;
      final labelBgRect = _copyRect( labelRect );

      if (hasExtButton) {
        labelRect = WxRect( labelRect.x, labelRect.y, labelRect.width - 13, labelRect.height );
      }

      if (labelSize.x > labelRect.width) {
        // Is there enough room for 3 letters and "..."?
        String newLabel = '${label.substring( 0, min( 3, label.length ) )}...';
        labelSize = dc.getTextExtent( newLabel );
        if (labelSize.x > labelRect.width) {
          // Not enough room: show the whole label and only clip
          clipLabel = true;
        } else {
          // Room for some letters and "...": as many as possible
          for (int len = label.length - 1; len >= 3; --len) {
            newLabel = '${label.substring( 0, len )}...';
            labelSize = dc.getTextExtent( newLabel );
            if (labelSize.x <= labelRect.width) {
              label = newLabel;
              break;
            }
          }
        }
      }

      dc.drawRectangle( labelBgRect.x, labelBgRect.y, labelBgRect.width, labelBgRect.height );
      if (clipLabel) {
        final lr = labelRect;
        final ls = labelSize;
        _withClip( dc, lr, () {
          dc.drawText( label, lr.x, lr.y + (lr.height - ls.y) ~/ 2 );
        } );
      } else {
        dc.drawText( label, labelRect.x + (labelRect.width - labelSize.x) ~/ 2,
            labelRect.y + (labelRect.height - labelSize.y) ~/ 2 );
      }

      if (hasExtButton) {
        final right = labelRect.x + labelRect.width - 1;
        final bottom = labelRect.y + labelRect.height - 1;
        if (wnd.isExtButtonHovered()) {
          dc.setPen( _panelHoverButtonBorderPen );
          dc.setBrush( _panelHoverButtonBackgroundBrush );
          dc.drawRoundedRectangle( right, bottom - 13, 13, 13, 1.0 );
          dc.drawBitmap( _panelExtensionBundle[1]!.getBitmapFor( wnd ), right + 3, bottom - 10 );
        } else {
          dc.drawBitmap( _panelExtensionBundle[0]!.getBitmapFor( wnd ), right + 3, bottom - 10 );
        }
      }
    }

    if (wnd.isHovered()) {
      final cw = trueRect.width - 2;
      final ch = trueRect.height - 2 - labelHeight;
      if (cw > 0 && ch > 0) {
        drawPartialPageBackground( dc, wnd,
            WxRect( trueRect.x + 1, trueRect.y + 1, cw, ch ) );
      }
    }

    if (!wnd.isHovered()) {
      drawPanelBorder( dc, trueRect, _panelBorderPen, _panelBorderGradientPen );
    } else {
      drawPanelBorder( dc, trueRect, _panelHoverBorderPen, _panelHoverBorderGradientPen );
    }
  }

  /// C++: DrawPanelBorder (Flat: only the primary pen)
  void drawPanelBorder( WxDC dc, WxRect rect, WxPen primary, WxPen secondary ) {
    final pts = [
      WxPoint( 2, 0 ),
      WxPoint( rect.width - 3, 0 ),
      WxPoint( rect.width - 1, 2 ),
      WxPoint( rect.width - 1, rect.height - 3 ),
      WxPoint( rect.width - 3, rect.height - 1 ),
      WxPoint( 2, rect.height - 1 ),
      WxPoint( 0, rect.height - 3 ),
      WxPoint( 0, 2 ),
      WxPoint( 2, 0 ),
    ];
    dc.setPen( primary );
    _drawLinesAt( dc, pts, rect.x, rect.y );
  }

  @override
  void drawMinimisedPanel( WxDC dc, WxRibbonPanel wnd, WxRect rect, WxBitmap? bitmap ) {
    drawPartialPageBackground( dc, wnd, rect, allowHovered: false );

    final trueRect = _removePanelPadding( rect );

    if (wnd.getExpandedPanel() != null) {
      final cw = trueRect.width - 2;
      final ch = (trueRect.y + trueRect.height) - (trueRect.y + 1);
      if (cw > 0 && ch > 0) {
        dc.setPen( wxTRANSPARENT_PEN );
        dc.setBrush( WxBrush( _panelActiveBackgroundColour ) );
        dc.drawRectangle( trueRect.x + 1, trueRect.y + 1, cw, ch );
      }
    } else if (wnd.isHovered()) {
      final cw = trueRect.width - 2;
      final ch = trueRect.height - 2;
      if (cw > 0 && ch > 0) {
        drawPartialPageBackground( dc, wnd,
            WxRect( trueRect.x + 1, trueRect.y + 1, cw, ch ), allowHovered: true );
      }
    }

    final preview = _drawMinimisedPanelCommon( dc, wnd, trueRect );

    dc.setBrush( _panelHoverLabelBackgroundBrush );
    dc.setPen( wxTRANSPARENT_PEN );
    dc.drawRectangle( preview.x + 1, preview.y + preview.height - 8, preview.width - 2, 7 );

    {
      final fw = preview.width - 2;
      final fh = preview.height - 9;   // C++: y += 1, height -= 9
      if (fw > 0 && fh > 0) {
        dc.setPen( wxTRANSPARENT_PEN );
        dc.setBrush( WxBrush( _pageHoverBackgroundColour ) );
        dc.drawRectangle( preview.x + 1, preview.y + 1, fw, fh );
      }
    }

    if (_ribbonBitmapReady( dc, bitmap )) {
      dc.drawBitmap( bitmap!,
          preview.x + (preview.width - _bmpW( bitmap )) ~/ 2,
          preview.y + (preview.height - 7 - _bmpH( bitmap )) ~/ 2 );
    }

    if (!wnd.isHovered()) {
      drawPanelBorder( dc, preview, _panelBorderPen, _panelBorderGradientPen );
    } else {
      drawPanelBorder( dc, preview, _panelHoverBorderPen, _panelHoverBorderGradientPen );
    }

    drawPanelBorder( dc, trueRect, _panelMinimisedBorderPen, _panelMinimisedBorderGradientPen );
  }

  /// C++: DrawMinimisedPanelCommon, returns the preview rectangle
  WxRect _drawMinimisedPanelCommon( WxDC dc, WxRibbonPanel wnd, WxRect trueRect ) {
    final vertical = (_flags & WxRibbonBarOption.flowVertical) != 0;
    int px, py;
    if (vertical) {
      px = trueRect.x + 4;
      py = trueRect.y + (trueRect.height - 32) ~/ 2;
    } else {
      px = trueRect.x + (trueRect.width - 32) ~/ 2;
      py = trueRect.y + 4;
    }
    final preview = WxRect( px, py, 32, 32 );

    dc.setFont( _wxControlFont( _panelLabelFont ) );
    final ext = dc.getTextExtent( wnd.getLabel() );
    final labelWidth = ext.x;
    final labelHeight = ext.y;

    int xpos = trueRect.x + (trueRect.width - labelWidth + 1) ~/ 2;
    int ypos = preview.y + preview.height + 5;

    if (vertical) {
      xpos = preview.x + preview.width + 5;
      ypos = trueRect.y + (trueRect.height - labelHeight) ~/ 2;
    }

    dc.setTextForeground( _panelMinimisedLabelColour );
    dc.drawText( wnd.getLabel(), xpos, ypos );

    // twice as large for fingers
    final a = _ribbonTouch() ? 6 : 3;
    List<WxPoint> arrow;
    if (vertical) {
      xpos += labelWidth;
      final p0 = WxPoint( xpos + 2 + a, ypos + labelHeight ~/ 2 );
      arrow = [ p0, WxPoint( p0.x - a, p0.y + a ), WxPoint( p0.x - a, p0.y - a ) ];
    } else {
      ypos += labelHeight;
      final p0 = WxPoint( trueRect.width ~/ 2, ypos + 2 + a );
      arrow = [ p0, WxPoint( p0.x - a, p0.y - a ), WxPoint( p0.x + a, p0.y - a ) ];
    }

    dc.setPen( wxTRANSPARENT_PEN );
    dc.setBrush( WxBrush( _panelMinimisedLabelColour ) );
    _drawPolygonAt( dc, arrow, trueRect.x, trueRect.y );

    return preview;
  }

  // ------------------------------- Gallery ---------------------------------

  @override
  void drawGalleryBackground( WxDC dc, WxRibbonGallery wnd, WxRect rect ) {
    drawPartialPageBackground( dc, wnd, rect );

    if (wnd.isHovered()) {
      dc.setPen( wxTRANSPARENT_PEN );
      dc.setBrush( _galleryHoverBackgroundBrush );
      if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
        dc.drawRectangle( rect.x + 1, rect.y + 1, rect.width - 2, rect.height - (_galleryButtonSize + 1) );
      } else {
        dc.drawRectangle( rect.x + 1, rect.y + 1, rect.width - (_galleryButtonSize + 1), rect.height - 2 );
      }
    }

    dc.setPen( _galleryBorderPen );
    // Outline
    dc.drawLine( rect.x + 1, rect.y, rect.x + rect.width - 1, rect.y );
    dc.drawLine( rect.x, rect.y + 1, rect.x, rect.y + rect.height - 1 );
    dc.drawLine( rect.x + 1, rect.y + rect.height - 1, rect.x + rect.width - 1,
        rect.y + rect.height - 1 );
    dc.drawLine( rect.x + rect.width - 1, rect.y + 1, rect.x + rect.width - 1,
        rect.y + rect.height - 1 );

    _drawGalleryBackgroundCommon( dc, wnd, rect );
  }

  /// C++: DrawGalleryBackgroundCommon
  void _drawGalleryBackgroundCommon( WxDC dc, WxRibbonGallery wnd, WxRect rect ) {
    WxRect upBtn, downBtn, extBtn;

    if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
      // Separator line between items and buttons
      dc.drawLine( rect.x, rect.y + rect.height - _galleryButtonSize, rect.x + rect.width,
          rect.y + rect.height - _galleryButtonSize );

      upBtn = WxRect( rect.x, rect.y + rect.height - _galleryButtonSize, rect.width ~/ 3, _galleryButtonSize );

      downBtn = WxRect( upBtn.x + upBtn.width, upBtn.y, upBtn.width, upBtn.height );
      dc.drawLine( downBtn.x, downBtn.y, downBtn.x, downBtn.y + downBtn.height - 1 );

      extBtn = WxRect( downBtn.x + downBtn.width, upBtn.y,
          rect.width - upBtn.width - downBtn.width - 1, upBtn.height );
      dc.drawLine( extBtn.x, extBtn.y, extBtn.x, extBtn.y + extBtn.height - 1 );
    } else {
      dc.drawLine( rect.x + rect.width - _galleryButtonSize, rect.y, rect.x + rect.width - _galleryButtonSize,
          rect.y + rect.height );

      upBtn = WxRect( rect.x + rect.width - _galleryButtonSize, rect.y, _galleryButtonSize, rect.height ~/ 3 );

      downBtn = WxRect( upBtn.x, upBtn.y + upBtn.height, upBtn.width, upBtn.height );
      dc.drawLine( downBtn.x, downBtn.y, downBtn.x + downBtn.width - 1, downBtn.y );

      extBtn = WxRect( upBtn.x, downBtn.y + downBtn.height, upBtn.width,
          rect.height - upBtn.height - downBtn.height - 1 );
      dc.drawLine( extBtn.x, extBtn.y, extBtn.x + extBtn.width - 1, extBtn.y );
    }

    drawGalleryButton( dc, upBtn, wnd.getUpButtonState(), _galleryUpBundle, wnd );
    drawGalleryButton( dc, downBtn, wnd.getDownButtonState(), _galleryDownBundle, wnd );
    drawGalleryButton( dc, extBtn, wnd.getExtensionButtonState(), _galleryExtensionBundle, wnd );
  }

  /// C++: DrawGalleryButton (Flat). [bundles] are the four states.
  void drawGalleryButton( WxDC dc, WxRect rect, WxRibbonGalleryButtonState state,
      List<WxBitmapBundle?> bundles, WxWindow wnd ) {
    final WxColour btnColour;
    switch (state) {
      case WxRibbonGalleryButtonState.normal:
        btnColour = _galleryButtonBackgroundColour;
        break;
      case WxRibbonGalleryButtonState.hovered:
        btnColour = _galleryButtonHoverBackgroundColour;
        break;
      case WxRibbonGalleryButtonState.active:
        btnColour = _galleryButtonActiveBackgroundColour;
        break;
      case WxRibbonGalleryButtonState.disabled:
        btnColour = _galleryButtonDisabledBackgroundColour;
        break;
    }
    final btnBitmap = bundles[state.index]!.getBitmapFor( wnd );

    int x = rect.x + 1;
    int y = rect.y + 1;
    int w, h;
    if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
      w = rect.width - 1;
      h = rect.height - 2;
    } else {
      w = rect.width - 2;
      h = rect.height - 1;
    }

    dc.setPen( wxTRANSPARENT_PEN );
    dc.setBrush( WxBrush( btnColour ) );
    dc.drawRectangle( x, y, w, h );

    if (_ribbonTouch()) {
      // the arrows of the bitmaps are too small for fingers
      _drawTouchGalleryGlyph( dc, x + w ~/ 2, y + h ~/ 2, state, bundles );
    } else {
    dc.drawBitmap( btnBitmap, x + w ~/ 2 - 2, y + (h ~/ 2) - 2 );
    }
  }

  /// Width of the column with the gallery buttons (height if the flow is vertical)
  int get _galleryButtonSize => _ribbonTouch() ? _ribbonTouchTarget : 15;

  /// The arrow of a gallery button in touch mode, three times as large as the bitmap
  void _drawTouchGalleryGlyph( WxDC dc, int cx, int cy, WxRibbonGalleryButtonState state,
      List<WxBitmapBundle?> bundles ) {
    final WxColour colour;
    switch (state) {
      case WxRibbonGalleryButtonState.normal: colour = _galleryButtonFaceColour; break;
      case WxRibbonGalleryButtonState.hovered: colour = _galleryButtonHoverFaceColour; break;
      case WxRibbonGalleryButtonState.active: colour = _galleryButtonActiveFaceColour; break;
      case WxRibbonGalleryButtonState.disabled: colour = _galleryButtonDisabledFaceColour; break;
    }
    final vertical = (_flags & WxRibbonBarOption.flowVertical) != 0;
    const a = 6;
    List<WxPoint> pts;
    if (identical( bundles, _galleryUpBundle )) {
      pts = vertical
          ? [ WxPoint( cx - a ~/ 2, cy ), WxPoint( cx + a ~/ 2, cy - a ), WxPoint( cx + a ~/ 2, cy + a ) ]
          : [ WxPoint( cx, cy - a ~/ 2 ), WxPoint( cx - a, cy + a ~/ 2 ), WxPoint( cx + a, cy + a ~/ 2 ) ];
    } else {
      pts = vertical
          ? [ WxPoint( cx + a ~/ 2, cy ), WxPoint( cx - a ~/ 2, cy - a ), WxPoint( cx - a ~/ 2, cy + a ) ]
          : [ WxPoint( cx, cy + a ~/ 2 ), WxPoint( cx - a, cy - a ~/ 2 ), WxPoint( cx + a, cy - a ~/ 2 ) ];
    }
    dc.setPen( wxTRANSPARENT_PEN );
    dc.setBrush( WxBrush( colour ) );
    if (identical( bundles, _galleryExtensionBundle )) {
      // arrow with a bar above it
      final shifted = [ for (final p in pts) WxPoint( p.x, p.y + 2 ) ];
      dc.drawPolygon( shifted );
      dc.drawRectangle( cx - a, cy - a ~/ 2 - 3, 2 * a + 1, 2 );
    } else {
      dc.drawPolygon( pts );
    }
  }

  @override
  void drawGalleryItemBackground( WxDC dc, WxRibbonGallery wnd, WxRect rect,
      WxRibbonGalleryItem item ) {
    if (!identical( wnd.getHoveredItem(), item ) && !identical( wnd.getActiveItem(), item ) &&
        !identical( wnd.getSelection(), item )) {
      return;
    }

    dc.setPen( _galleryItemBorderPen );
    dc.drawLine( rect.x + 1, rect.y, rect.x + rect.width - 1, rect.y );
    dc.drawLine( rect.x, rect.y + 1, rect.x, rect.y + rect.height - 1 );
    dc.drawLine( rect.x + 1, rect.y + rect.height - 1, rect.x + rect.width - 1,
        rect.y + rect.height - 1 );
    dc.drawLine( rect.x + rect.width - 1, rect.y + 1, rect.x + rect.width - 1,
        rect.y + rect.height - 1 );

    final WxColour bgColour = (identical( wnd.getActiveItem(), item ) ||
            identical( wnd.getSelection(), item ))
        ? _galleryButtonActiveBackgroundColour
        : _galleryButtonHoverBackgroundColour;

    final iw = rect.width - 2;
    final ih = rect.height - 2;
    if (iw > 0 && ih > 0) {
      dc.setPen( wxTRANSPARENT_PEN );
      dc.setBrush( WxBrush( bgColour ) );
      dc.drawRectangle( rect.x + 1, rect.y + 1, iw, ih );
    }
  }

  // ------------------------------ ButtonBar --------------------------------

  @override
  void drawButtonBarBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    drawPartialPageBackground( dc, wnd, rect, allowHovered: true );
  }

  /// C++: GetButtonBarLabelColour
  WxColour _getButtonBarLabelColour( int state ) {
    if ((state & WxRibbonButtonBarButtonState.disabled) != 0) {
      return _buttonBarLabelDisabledColour;
    }
    if ((state & WxRibbonButtonBarButtonState.activeMask) != 0) {
      return _buttonBarActiveLabelColour;
    }
    return _buttonBarLabelColour;
  }

  @override
  void drawButtonBarButton( WxDC dc, WxWindow wnd, WxRect rect, int kind, int state,
      String label, WxBitmap? bitmapLarge, WxBitmap? bitmapSmall ) {
    if (kind == WxRibbonButtonKind.toggle) {
      kind = WxRibbonButtonKind.normal;
      if ((state & WxRibbonButtonBarButtonState.toggled) != 0) {
        state ^= WxRibbonButtonBarButtonState.activeMask;
      }
    }

    if ((state & (WxRibbonButtonBarButtonState.hoverMask |
        WxRibbonButtonBarButtonState.activeMask)) != 0) {
      final active = (state & WxRibbonButtonBarButtonState.activeMask) != 0;
      dc.setPen( active ? _buttonBarActiveBorderPen : _buttonBarHoverBorderPen );

      var bg = WxRect( rect.x + 1, rect.y + 1, rect.width - 2, rect.height - 2 );

      if (kind == WxRibbonButtonKind.hybrid) {
        final sz = state & WxRibbonButtonBarButtonState.sizeMask;
        final normalHovered = (state & WxRibbonButtonBarButtonState.normalHovered) != 0;
        if (sz == WxRibbonButtonBarButtonState.large) {
          final yBorder = rect.y + _bmpH( bitmapLarge ) + 4;
          WxRect partialBg;
          if (normalHovered) {
            // SetBottom(yBorder - 1): height = yBorder - y
            partialBg = WxRect( rect.x, rect.y, rect.width, yBorder - rect.y );
          } else {
            partialBg = WxRect( rect.x, yBorder + 1, rect.width,
                rect.height - (yBorder - rect.y + 1) );
          }
          dc.drawLine( rect.x, yBorder, rect.x + rect.width, yBorder );
          bg = _intersectRect( bg, partialBg );
        } else if (sz == WxRibbonButtonBarButtonState.medium ||
            sz == WxRibbonButtonBarButtonState.small) {
          int arrowWidth = 9;
          if (normalHovered) {
            bg = WxRect( bg.x, bg.y, bg.width - arrowWidth, bg.height );
            dc.drawLine( bg.x + bg.width, rect.y, bg.x + bg.width, rect.y + rect.height );
          } else {
            --arrowWidth;
            bg = WxRect( bg.x + bg.width - arrowWidth, bg.y, arrowWidth, bg.height );
            dc.drawLine( bg.x - 1, rect.y, bg.x - 1, rect.y + rect.height );
          }
        }
      }

      final bgColour = active ? _buttonBarActiveBackgroundColour : _buttonBarHoverBackgroundColour;

      if (bg.width > 0 && bg.height > 0) {
        dc.setPen( wxTRANSPARENT_PEN );
        dc.setBrush( WxBrush( bgColour ) );
        dc.drawRectangle( bg.x, bg.y, bg.width, bg.height );
      }

      final borderPoints = [
        WxPoint( 2, 0 ),
        WxPoint( rect.width - 3, 0 ),
        WxPoint( rect.width - 1, 2 ),
        WxPoint( rect.width - 1, rect.height - 3 ),
        WxPoint( rect.width - 3, rect.height - 1 ),
        WxPoint( 2, rect.height - 1 ),
        WxPoint( 0, rect.height - 3 ),
        WxPoint( 0, 2 ),
        WxPoint( 2, 0 ),
      ];

      dc.setPen( active ? _buttonBarActiveBorderPen : _buttonBarHoverBorderPen );
      _drawLinesAt( dc, borderPoints, rect.x, rect.y );
    }

    dc.setFont( _wxControlFont( _buttonBarLabelFont ) );
    dc.setTextForeground( _getButtonBarLabelColour( state ) );
    _drawButtonBarButtonForeground( dc, rect, kind, state, label, bitmapLarge, bitmapSmall );
  }

  /// C++: DrawButtonBarButtonForeground
  void _drawButtonBarButtonForeground( WxDC dc, WxRect rect, int kind, int state,
      String label, WxBitmap? bitmapLarge, WxBitmap? bitmapSmall ) {
    final arrowColour = _getButtonBarLabelColour( state );

    switch (state & WxRibbonButtonBarButtonState.sizeMask) {
      case WxRibbonButtonBarButtonState.large:
        {
          const padding = 2;
          _drawBmp( dc, bitmapLarge,
              rect.x + (rect.width - _bmpW( bitmapLarge )) ~/ 2, rect.y + padding );
          int ypos = rect.y + padding + _bmpH( bitmapLarge ) + padding;
          final arrowWidth = kind == WxRibbonButtonKind.normal ? 0 : _arrowWidth;
          var ext = dc.getTextExtent( label );
          if (ext.x + 2 * padding <= rect.width) {
            dc.drawText( label, rect.x + (rect.width - ext.x) ~/ 2, ypos );
            if (arrowWidth != 0) {
              _drawDropdownArrow( dc, rect.x + rect.width ~/ 2,
                  ypos + (ext.y * 3) ~/ 2, arrowColour );
            }
          } else {
            int breaki = label.length;
            do {
              --breaki;
              if (_ribbonCanLabelBreakAtPosition( label, breaki )) {
                final labelTop = label.substring( 0, breaki );
                ext = dc.getTextExtent( labelTop );
                if (ext.x + 2 * padding <= rect.width) {
                  dc.drawText( labelTop, rect.x + (rect.width - ext.x) ~/ 2, ypos );
                  ypos += ext.y;
                  final labelBottom = label.substring( breaki + 1 );
                  ext = dc.getTextExtent( labelBottom );
                  final lw = ext.x + arrowWidth;
                  final iX = rect.x + (rect.width - lw) ~/ 2;
                  dc.drawText( labelBottom, iX, ypos );
                  if (arrowWidth != 0) {
                    _drawDropdownArrow( dc, iX + lw - arrowWidth + arrowWidth ~/ 2 - 2,
                        ypos + ext.y ~/ 2 + 1, arrowColour );
                  }
                  break;
                }
              }
            } while (breaki > 0);
          }
        }
        break;
      case WxRibbonButtonBarButtonState.medium:
        {
          int xCursor = rect.x + 2;
          _drawBmp( dc, bitmapSmall, xCursor,
              rect.y + (rect.height - _bmpH( bitmapSmall )) ~/ 2 );
          xCursor += _bmpW( bitmapSmall ) + 2;
          final ext = dc.getTextExtent( label );
          dc.drawText( label, xCursor, rect.y + (rect.height - ext.y) ~/ 2 );
          xCursor += ext.x + 3;
          if (kind != WxRibbonButtonKind.normal) {
            _drawDropdownArrow( dc, xCursor, rect.y + rect.height ~/ 2, arrowColour );
          }
        }
        break;
      case WxRibbonButtonBarButtonState.small:
        {
          int availWidth = rect.width;
          if (kind != WxRibbonButtonKind.normal) {
            availWidth -= _dropWidth;
            _drawDropdownArrow( dc, rect.x + availWidth + _dropWidth ~/ 2, rect.y + rect.height ~/ 2,
                arrowColour );
          }
          final xCursor = rect.x + (availWidth - _bmpW( bitmapSmall )) ~/ 2;
          _drawBmp( dc, bitmapSmall, xCursor,
              rect.y + (rect.height - _bmpH( bitmapSmall )) ~/ 2 );
        }
        break;
      default:
        break;
    }
  }

  // ------------------------------- ToolBar ---------------------------------

  @override
  void drawToolBarBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    drawPartialPageBackground( dc, wnd, rect );
  }

  @override
  void drawToolGroupBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    dc.setPen( _toolbarBorderPen );
    final outline = [
      WxPoint( 2, 0 ),
      WxPoint( rect.width - 3, 0 ),
      WxPoint( rect.width - 1, 2 ),
      WxPoint( rect.width - 1, rect.height - 3 ),
      WxPoint( rect.width - 3, rect.height - 1 ),
      WxPoint( 2, rect.height - 1 ),
      WxPoint( 0, rect.height - 3 ),
      WxPoint( 0, 2 ),
      WxPoint( 2, 0 ),
    ];
    _drawLinesAt( dc, outline, rect.x, rect.y );
  }

  @override
  void drawTool( WxDC dc, WxWindow wnd, WxRect rect, WxBitmap bitmap, int kind, int state ) {
    if (kind == WxRibbonButtonKind.toggle) {
      if ((state & WxRibbonToolBarToolState.toggled) != 0) {
        state ^= WxRibbonToolBarToolState.activeMask;
      }
    }

    // Deflate(1)
    var bg = WxRect( rect.x + 1, rect.y + 1, rect.width - 2, rect.height - 2 );
    if ((state & WxRibbonToolBarToolState.last) == 0) {
      bg = WxRect( bg.x, bg.y, bg.width + 1, bg.height );
    }
    final isSplitHybrid = kind == WxRibbonButtonKind.hybrid &&
        (state & (WxRibbonToolBarToolState.hoverMask | WxRibbonToolBarToolState.activeMask)) != 0;

    // Background: a single solid fill
    WxColour bgColour = _toolBackgroundColour;
    if ((state & WxRibbonToolBarToolState.activeMask) != 0) {
      bgColour = _toolActiveBackgroundColour;
    } else if ((state & WxRibbonToolBarToolState.hoverMask) != 0) {
      bgColour = _toolHoverBackgroundColour;
    }

    dc.setPen( wxTRANSPARENT_PEN );
    dc.setBrush( WxBrush( bgColour ) );
    dc.drawRectangle( bg.x, bg.y, bg.width, bg.height );

    if (isSplitHybrid) {
      WxRect nonrect;
      if ((state & (WxRibbonToolBarToolState.dropdownHovered |
          WxRibbonToolBarToolState.dropdownActive)) != 0) {
        nonrect = WxRect( bg.x, bg.y, bg.width - _dropWidth, bg.height );
      } else {
        nonrect = WxRect( bg.x + bg.width - _dropWidth, bg.y, _dropWidth, bg.height );
      }
      dc.setPen( wxTRANSPARENT_PEN );
      dc.setBrush( WxBrush( _toolHoverBackgroundTopColour ) );
      dc.drawRectangle( nonrect.x, nonrect.y, nonrect.width, nonrect.height );
    }

    // Border
    dc.setPen( _toolbarBorderPen );
    if ((state & WxRibbonToolBarToolState.first) != 0) {
      dc.drawPoint( rect.x + 1, rect.y + 1 );
      dc.drawPoint( rect.x + 1, rect.y + rect.height - 2 );
    } else {
      dc.drawLine( rect.x, rect.y + 1, rect.x, rect.y + rect.height - 1 );
    }

    if ((state & WxRibbonToolBarToolState.last) != 0) {
      dc.drawPoint( rect.x + rect.width - 2, rect.y + 1 );
      dc.drawPoint( rect.x + rect.width - 2, rect.y + rect.height - 2 );
    }

    // Foreground
    int availWidth = bg.width;
    if ((kind & WxRibbonButtonKind.dropdown) != 0) {
      availWidth -= _dropWidth;
      if (isSplitHybrid) {
        dc.drawLine( rect.x + availWidth + 1, rect.y,
            rect.x + availWidth + 1, rect.y + rect.height );
      }
      if (_ribbonTouch()) {
        // the arrow of the bitmap is too small for fingers
        _drawDropdownArrow( dc, bg.x + availWidth + _dropWidth ~/ 2 - 1, bg.y + bg.height ~/ 2,
            _toolFaceColour );
      } else {
      dc.drawBitmap( _toolbarDropBundle!.getBitmapFor( wnd ),
          bg.x + availWidth + 2, bg.y + (bg.height ~/ 2) - 2 );
      }
    }
    dc.drawBitmap( bitmap, bg.x + (availWidth - _bmpW( bitmap )) ~/ 2,
        bg.y + (bg.height - _bmpH( bitmap )) ~/ 2 );
  }

  // ------------------------- Toggle and help button -----------------------

  @override
  void drawToggleButton( WxDC dc, WxRibbonBar wnd, WxRect rect, WxRibbonDisplayMode mode ) {
    dc.destroyClippingRegion();
    dc.setClippingRegion( rect.x, rect.y, rect.width, rect.height );
    rect = _ribbonTouchGlyphRect( rect, 20 );

    final isHovered = wnd.isToggleButtonHovered();
    if (isHovered) {
      dc.setPen( _ribbonTogglePen );
      dc.setBrush( _ribbonToggleBrush );
      dc.drawRoundedRectangle( rect.x, rect.y, 20, 20, 1.0 );
    }

    final faceColour = isHovered ? _pageToggleHoverFaceColour : _pageToggleFaceColour;
    dc.setPen( _penW( faceColour, 2 ) );
    dc.setBrush( WxBrush( faceColour ) );

    final cx = rect.x + 10;

    switch (mode) {
      case WxRibbonDisplayMode.pinned:
        dc.drawLine( cx - 3, rect.y + 13, cx, rect.y + 10 );
        dc.drawLine( cx, rect.y + 10, cx + 3, rect.y + 13 );
        dc.drawLine( cx - 3, rect.y + 9, cx, rect.y + 6 );
        dc.drawLine( cx, rect.y + 6, cx + 3, rect.y + 9 );
        break;
      case WxRibbonDisplayMode.minimized:
        dc.drawLine( cx - 3, rect.y + 7, cx, rect.y + 10 );
        dc.drawLine( cx, rect.y + 10, cx + 3, rect.y + 7 );
        dc.drawLine( cx - 3, rect.y + 11, cx, rect.y + 14 );
        dc.drawLine( cx, rect.y + 14, cx + 3, rect.y + 11 );
        break;
      case WxRibbonDisplayMode.expanded:
        {
          final x = rect.x + 4;
          final y = rect.y + 10;
          dc.drawLine( x + 2, y, x + 6, y );
          dc.drawPolygon( [ WxPoint( x + 6, y ), WxPoint( x + 14, y - 3 ), WxPoint( x + 14, y + 3 ) ] );
          dc.drawPolygon( [ WxPoint( x + 8, y - 3 ), WxPoint( x + 12, y ), WxPoint( x + 8, y + 3 ) ] );
        }
        break;
    }
  }

  @override
  void drawHelpButton( WxDC dc, WxRibbonBar wnd, WxRect rect ) {
    dc.destroyClippingRegion();
    dc.setClippingRegion( rect.x, rect.y, rect.width, rect.height );
    rect = _ribbonTouchGlyphRect( rect, 20 );

    final isHovered = wnd.isHelpButtonHovered();
    if (isHovered) {
      dc.setPen( _ribbonTogglePen );
      dc.setBrush( _ribbonToggleBrush );
      dc.drawRoundedRectangle( rect.x, rect.y, 20, 20, 1.0 );
    }

    dc.setFont( _wxControlFont( _tabLabelFont ) );
    dc.setTextForeground( isHovered ? _pageToggleHoverFaceColour : _pageToggleFaceColour );
    const label = '?';
    final sz = dc.getTextExtent( label );
    dc.drawText( label, rect.x + (20 - sz.x) ~/ 2, rect.y + (20 - sz.y) ~/ 2 );
  }

  /// C++: wxRibbonMSWArtProvider::DrawKeyTip (uses the tab font)
  @override
  bool drawKeyTip( WxDC dc, WxWindow wnd, WxRect rect, String keytip ) {
    _ribbonDrawKeyTip( dc, wnd, rect, keytip, _tabLabelFont );
    return true;
  }

  // ======================= Measuring methods (art_msw.cpp) =======================
  // The flat provider does not override any of them, they come unchanged from
  // wxRibbonMSWArtProvider.

  // ASSUMPTION: WxBitmap has getWidth()/getHeight() (C++: GetLogicalWidth/Height).
  // null (no bitmap) counts as size 0, as in C++ for an invalid bitmap
  /// Logical size (pixels / scaleFactor), C++: GetScaledWidth()
  static int _bmpW( WxBitmap? b ) => b == null ? 0 : max( 0, b.getLogicalWidth().round() );
  static int _bmpH( WxBitmap? b ) => b == null ? 0 : max( 0, b.getLogicalHeight().round() );
  static void _drawBmp( WxDC dc, WxBitmap? b, int x, int y ) {
    if (_ribbonBitmapReady( dc, b )) dc.drawBitmap( b!, x, y );
  }

  static WxRect _unionRect( WxRect a, WxRect b ) {
    final x1 = min( a.x, b.x ), y1 = min( a.y, b.y );
    final x2 = max( a.x + a.width, b.x + b.width );
    final y2 = max( a.y + a.height, b.y + b.height );
    return WxRect( x1, y1, x2 - x1, y2 - y1 );
  }

  static WxRect _intersectRect( WxRect a, WxRect b ) {
    final x1 = max( a.x, b.x ), y1 = max( a.y, b.y );
    final x2 = min( a.x + a.width, b.x + b.width );
    final y2 = min( a.y + a.height, b.y + b.height );
    if (x2 <= x1 || y2 <= y1) return WxRect( 0, 0, 0, 0 );
    return WxRect( x1, y1, x2 - x1, y2 - y1 );
  }

  @override
  ({int ideal, int smallBeginNeedSeparator, int smallMustHaveSeparator, int minimum})
      getBarTabWidth( WxReadOnlyDC dc, WxWindow wnd, String label, WxBitmap? bitmap ) {
    int width = 0;
    int minW = 0;
    // getWidth() instead of isOk(): the size is known before the asynchronous build
    final bitmapOk = bitmap != null && bitmap.getWidth() > 0;
    if ((_flags & WxRibbonBarOption.showPageLabels) != 0 && label.isNotEmpty) {
      dc.setFont( _wxControlFont( _tabLabelFont ) );
      width += dc.getTextExtent( label ).x;
      minW += min( 25, width );   // enough for a few characters
      if (bitmapOk) {
        // Gap between text and bitmap
        width += 4;
        minW += 2;
      }
    }
    if ((_flags & WxRibbonBarOption.showPageIcons) != 0 && bitmapOk) {
      width += _bmpW( bitmap! );
      minW += _bmpW( bitmap );
    }
    if (_ribbonTouch()) {
      // Never narrower than a finger: rather scroll the tabs
      const t = _ribbonTouchTarget;
      return (
        ideal: max( t, width + 32 ),
        smallBeginNeedSeparator: max( t, width + 24 ),
        smallMustHaveSeparator: max( t, width + 12 ),
        minimum: max( t, minW ),
      );
    }
    return (
      ideal: width + 30,
      smallBeginNeedSeparator: width + 20,
      smallMustHaveSeparator: width + 10,
      minimum: minW,
    );
  }

  @override
  int getTabCtrlHeight( WxReadOnlyDC dc, WxWindow wnd, List<WxRibbonPageTabInfo> pages ) {
    int textHeight = 0;
    int iconHeight = 0;

    if (pages.length <= 1 && (_flags & WxRibbonBarOption.alwaysShowTabs) == 0) {
      // A single tab is not shown. Two pixels for border/gap
      // are still needed.
      return 2;
    }

    if ((_flags & WxRibbonBarOption.showPageLabels) != 0) {
      dc.setFont( _wxControlFont( _tabLabelFont ) );
      textHeight = dc.getTextExtent( 'ABCDEFXj' ).y + 10;
    }
    if ((_flags & WxRibbonBarOption.showPageIcons) != 0) {
      for (final info in pages) {
        final icon = info.page!.getIcon();
        if (icon != null && icon.getHeight() > 0) {
          iconHeight = max( iconHeight, _bmpH( icon ) + 4 );
        }
      }
    }
    if (_ribbonTouch()) {
      // Large enough for fingers, and for the toggle and help buttons
      return max( _ribbonTouchTarget, max( textHeight, iconHeight ) + 12 );
    }
    return max( textHeight, iconHeight );
  }

  @override
  WxSize getScrollButtonMinimumSize( WxReadOnlyDC dc, WxWindow wnd, int style ) =>
      _ribbonTouch() ? const WxSize( 40, 40 ) : const WxSize( 12, 12 );

  /// Width of the dropdown part of buttons and tools
  int get _dropWidth => _ribbonTouch() ? 20 : 8;

  /// Room for the dropdown arrow behind the label of a large button
  int get _arrowWidth => _ribbonTouch() ? 14 : 8;

  @override
  ({WxSize size, WxPoint clientOffset}) getPanelSize(
      WxReadOnlyDC dc, WxRibbonPanel wnd, WxSize clientSize ) {
    dc.setFont( _wxControlFont( _panelLabelFont ) );
    final labelSize = dc.getTextExtent( wnd.getLabel() );
    final vertical = (_flags & WxRibbonBarOption.flowVertical) != 0;

    int w = clientSize.x;
    int h = clientSize.y + labelSize.y;
    if (vertical) {
      w += 4;
      h += 8;
    } else {
      w += 6;
      h += 6;
    }
    return (
      size: WxSize( w, h ),
      clientOffset: vertical ? WxPoint( 2, 3 ) : WxPoint( 3, 2 ),
    );
  }

  @override
  ({WxSize size, WxPoint clientOffset}) getPanelClientSize(
      WxReadOnlyDC dc, WxRibbonPanel wnd, WxSize size ) {
    dc.setFont( _wxControlFont( _panelLabelFont ) );
    final labelSize = dc.getTextExtent( wnd.getLabel() );
    final vertical = (_flags & WxRibbonBarOption.flowVertical) != 0;

    int w = size.x;
    int h = size.y - labelSize.y;
    if (vertical) {
      w -= 4;
      h -= 8;
    } else {
      w -= 6;
      h -= 6;
    }
    if (w < 0) w = 0;
    if (h < 0) h = 0;
    return (
      size: WxSize( w, h ),
      clientOffset: vertical ? WxPoint( 2, 3 ) : WxPoint( 3, 2 ),
    );
  }

  @override
  WxRect getPanelExtButtonArea( WxReadOnlyDC dc, WxRibbonPanel wnd, WxRect rect ) {
    final r = _removePanelPadding( rect );
    // C++: GetRight() = x + width - 1, GetBottom() = y + height - 1
    return WxRect( r.x + r.width - 1 - 13, r.y + r.height - 1 - 13, 13, 13 );
  }

  /// C++: RemovePanelPadding (returns a copy, does not change [rect])
  WxRect _removePanelPadding( WxRect rect ) {
    if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
      return WxRect( rect.x, rect.y + 1, rect.width, rect.height - 2 );
    }
    return WxRect( rect.x + 1, rect.y, rect.width - 2, rect.height );
  }

  @override
  WxSize getGallerySize( WxReadOnlyDC dc, WxRibbonGallery wnd, WxSize clientSize ) {
    int w = clientSize.x + 2;   // Gap left / top
    int h = clientSize.y + 1;
    if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
      w += 1;                   // Gap right / bottom
      h += _galleryButtonSize + 1;
    } else {
      w += _galleryButtonSize + 1;
      h += 1;
    }
    return WxSize( w, h );
  }

  @override
  ({WxSize size, WxPoint clientOffset, WxRect scrollUpButton,
    WxRect scrollDownButton, WxRect extensionButton})
      getGalleryClientSize( WxReadOnlyDC dc, WxRibbonGallery wnd, WxSize size ) {
    WxRect scrollUp, scrollDown, extension;
    int w = size.x;
    int h = size.y;
    if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
      // Flow is vertical: buttons at the bottom
      final upW = (size.x + 2) ~/ 3;
      scrollUp = WxRect( 0, size.y - _galleryButtonSize, upW, _galleryButtonSize );
      scrollDown = WxRect( scrollUp.x + scrollUp.width, scrollUp.y, upW, _galleryButtonSize );
      extension = WxRect( scrollDown.x + scrollDown.width, scrollDown.y,
          size.x - scrollUp.width - scrollDown.width, _galleryButtonSize );
      w -= 1;
      h -= _galleryButtonSize + 1;
      w -= 2;
      h -= 1;
    } else {
      // Flow is horizontal: buttons on the right
      final upH = (size.y + 2) ~/ 3;
      scrollUp = WxRect( size.x - _galleryButtonSize, 0, _galleryButtonSize, upH );
      scrollDown = WxRect( scrollUp.x, scrollUp.y + scrollUp.height, _galleryButtonSize, upH );
      extension = WxRect( scrollDown.x, scrollDown.y + scrollDown.height, _galleryButtonSize,
          size.y - scrollUp.height - scrollDown.height );
      w -= _galleryButtonSize + 1;
      h -= 1;
      w -= 2;
      h -= 1;
    }
    return (
      size: WxSize( w, h ),
      clientOffset: WxPoint( 2, 1 ),
      scrollUpButton: scrollUp,
      scrollDownButton: scrollDown,
      extensionButton: extension,
    );
  }

  @override
  WxRect getPageBackgroundRedrawArea( WxReadOnlyDC dc, WxRibbonPage wnd,
      WxSize pageOldSize, WxSize pageNewSize ) {
    final pageRect = WxRect( 0, 0, pageNewSize.x, pageNewSize.y );
    WxRect newRect, oldRect;

    if (pageNewSize.x != pageOldSize.x) {
      if (pageNewSize.y != pageOldSize.y) {
        // Width and height changed: redraw everything
        return pageRect;
      }
      // Only the width changed: redraw the right side
      const rightEdgeWidth = 4;
      newRect = WxRect( pageNewSize.x - rightEdgeWidth, 0, rightEdgeWidth, pageNewSize.y );
      oldRect = WxRect( pageOldSize.x - rightEdgeWidth, 0, rightEdgeWidth, pageOldSize.y );
    } else {
      if (pageNewSize.y == pageOldSize.y) {
        // Nothing changed (should never happen)
        return WxRect( 0, 0, 0, 0 );
      }
      // Height changed: redraw everything (the background gradient is vertical)
      return pageRect;
    }
    return _intersectRect( _unionRect( newRect, oldRect ), pageRect );
  }

  @override
  ({WxSize buttonSize, WxRect normalRegion, WxRect dropdownRegion})?
      getButtonBarButtonSize( WxReadOnlyDC dc, WxWindow wnd, int kind, int size,
          String label, int textMinWidth, WxSize bitmapSizeLarge, WxSize bitmapSizeSmall ) {
    final dropButtonWidth = _dropWidth;
    dc.setFont( _wxControlFont( _buttonBarLabelFont ) );
    final r = _getButtonBarButtonSize( dc, kind, size, label, textMinWidth,
        bitmapSizeLarge, bitmapSizeSmall, dropButtonWidth );
    if (!_ribbonTouch()) return r;
    return _ribbonTouchButton( r, _ribbonTouchTarget,
        (size & WxRibbonButtonBarButtonState.sizeMask) != WxRibbonButtonBarButtonState.medium );
  }

  ({WxSize buttonSize, WxRect normalRegion, WxRect dropdownRegion})
      _getButtonBarButtonSize( WxReadOnlyDC dc, int kind, int size,
          String label, int textMinWidth, WxSize bitmapSizeLarge, WxSize bitmapSizeSmall,
          int dropButtonWidth ) {

    // Small bitmap, no label (also used by MEDIUM)
    ({WxSize buttonSize, WxRect normalRegion, WxRect dropdownRegion}) small() {
      WxSize bs = WxSize( bitmapSizeSmall.x + 6, bitmapSizeSmall.y + 4 );
      WxRect normal = WxRect( 0, 0, 0, 0 );
      WxRect drop = WxRect( 0, 0, 0, 0 );
      if (kind == WxRibbonButtonKind.normal || kind == WxRibbonButtonKind.toggle) {
        normal = WxRect( 0, 0, bs.x, bs.y );
      } else if (kind == WxRibbonButtonKind.dropdown) {
        bs = WxSize( bs.x + dropButtonWidth, bs.y );
        drop = WxRect( 0, 0, bs.x, bs.y );
      } else if (kind == WxRibbonButtonKind.hybrid) {
        normal = WxRect( 0, 0, bs.x, bs.y );
        drop = WxRect( bs.x, 0, dropButtonWidth, bs.y );
        bs = WxSize( bs.x + dropButtonWidth, bs.y );
      }
      return (buttonSize: bs, normalRegion: normal, dropdownRegion: drop);
    }

    switch (size & WxRibbonButtonBarButtonState.sizeMask) {
      case WxRibbonButtonBarButtonState.small:
        return small();

      case WxRibbonButtonBarButtonState.medium:
        {
          // Small bitmap, label next to it
          final s = small();
          int textSize = dc.getTextExtent( label ).x;
          if (textSize < textMinWidth) textSize = textMinWidth;
          final bs = WxSize( s.buttonSize.x + textSize, s.buttonSize.y );
          WxRect normal = s.normalRegion;
          WxRect drop = s.dropdownRegion;
          if (kind == WxRibbonButtonKind.dropdown) {
            drop = WxRect( drop.x, drop.y, drop.width + textSize, drop.height );
          } else if (kind == WxRibbonButtonKind.hybrid) {
            drop = WxRect( drop.x + textSize, drop.y, drop.width, drop.height );
            normal = WxRect( normal.x, normal.y, normal.width + textSize, normal.height );
          } else if (kind == WxRibbonButtonKind.normal || kind == WxRibbonButtonKind.toggle) {
            normal = WxRect( normal.x, normal.y, normal.width + textSize, normal.height );
          }
          return (buttonSize: bs, normalRegion: normal, dropdownRegion: drop);
        }

      case WxRibbonButtonBarButtonState.large:
        {
          // Large bitmap, label below (possibly split over two lines)
          int iconW = bitmapSizeLarge.x + 4;
          int iconH = bitmapSizeLarge.y + 4;
          final ext = dc.getTextExtent( label );
          int bestWidth = ext.x;
          int labelHeight = ext.y;
          if (bestWidth < textMinWidth) bestWidth = textMinWidth;
          int lastLineExtraWidth = 0;
          if (kind != WxRibbonButtonKind.normal && kind != WxRibbonButtonKind.toggle) {
            lastLineExtraWidth += _arrowWidth;
          }
          for (int i = 0; i < label.length; ++i) {
            if (_ribbonCanLabelBreakAtPosition( label, i )) {
              final width = max(
                  dc.getTextExtent( label.substring( 0, i ) ).x,
                  dc.getTextExtent( label.substring( i + 1 ) ).x + lastLineExtraWidth );
              if (bestWidth < textMinWidth) bestWidth = textMinWidth;
              if (width < bestWidth) bestWidth = width;
            }
          }
          labelHeight *= 2;   // always assume two lines (uniform height)
          iconW = max( iconW, bestWidth ) + 6;
          iconH = iconH + labelHeight;
          WxRect normal = WxRect( 0, 0, 0, 0 );
          WxRect drop = WxRect( 0, 0, 0, 0 );
          if (kind == WxRibbonButtonKind.dropdown) {
            drop = WxRect( 0, 0, iconW, iconH );
          } else if (kind == WxRibbonButtonKind.hybrid) {
            final nh = iconH - (2 + labelHeight);
            normal = WxRect( 0, 0, iconW, nh );
            drop = WxRect( 0, nh, iconW, iconH - nh );
          } else if (kind == WxRibbonButtonKind.normal || kind == WxRibbonButtonKind.toggle) {
            normal = WxRect( 0, 0, iconW, iconH );
          }
          return (buttonSize: WxSize( iconW, iconH ), normalRegion: normal, dropdownRegion: drop);
        }
    }
    return (buttonSize: WxSize( 0, 0 ), normalRegion: WxRect( 0, 0, 0, 0 ),
        dropdownRegion: WxRect( 0, 0, 0, 0 ));
  }

  @override
  int getButtonBarButtonTextWidth( WxReadOnlyDC dc, String label, int kind, int size ) {
    int bestWidth = 0;
    dc.setFont( _wxControlFont( _buttonBarLabelFont ) );

    final sz = size & WxRibbonButtonBarButtonState.sizeMask;
    if (sz == WxRibbonButtonBarButtonState.large) {
      bestWidth = dc.getTextExtent( label ).x;
      int lastLineExtraWidth = 0;
      if (kind != WxRibbonButtonKind.normal && kind != WxRibbonButtonKind.toggle) {
        lastLineExtraWidth += 8;
      }
      for (int i = 0; i < label.length; ++i) {
        if (_ribbonCanLabelBreakAtPosition( label, i )) {
          final width = max(
              dc.getTextExtent( label.substring( 0, i ) ).x,
              dc.getTextExtent( label.substring( i + 1 ) ).x + lastLineExtraWidth );
          if (width < bestWidth) bestWidth = width;
        }
      }
    } else if (sz == WxRibbonButtonBarButtonState.medium) {
      bestWidth = dc.getTextExtent( label ).x;
    }
    return bestWidth;
  }

  @override
  ({WxSize size, WxSize desiredBitmapSize, int expandedPanelDirection})
      getMinimisedPanelMinimumSize( WxReadOnlyDC dc, WxRibbonPanel wnd ) {
    final vertical = (_flags & WxRibbonBarOption.flowVertical) != 0;
    const baseX = 42, baseY = 42;

    dc.setFont( _wxControlFont( _panelLabelFont ) );
    final ext = dc.getTextExtent( wnd.getLabel() );
    int lx = ext.x + 2 + 6;   // +2: difference between this DC and a paint DC; +6: gap for
    int ly = (ext.y + 2) * 2; // second line for the dropdown button

    return (
      size: vertical
          ? WxSize( baseX + lx, max( baseY, ly ) )   // Label next to the icon
          : WxSize( max( baseX, lx ), baseY + ly ),  // Label below the icon
      desiredBitmapSize: WxSize( 16, 16 ),
      expandedPanelDirection: vertical ? wxEAST : wxSOUTH,
    );
  }

  @override
  ({WxSize size, WxRect dropdownRegion}) getToolSize( WxReadOnlyDC dc, WxWindow wnd,
      WxSize bitmapSize, int kind, bool isFirst, bool isLast ) {
    int w = bitmapSize.x + 7;
    int h = bitmapSize.y + 6;
    if (isLast) w += 1;
    WxRect drop = WxRect( 0, 0, 0, 0 );
    if ((kind & WxRibbonButtonKind.dropdown) != 0) {
      w += _dropWidth;
      if (kind == WxRibbonButtonKind.dropdown) {
        drop = WxRect( 0, 0, w, h );
      } else {
        drop = WxRect( w - _dropWidth, 0, _dropWidth, h );
      }
    }
    final result = (size: WxSize( w, h ), dropdownRegion: drop);
    return _ribbonTouch() ? _ribbonTouchTool( result, _ribbonTouchTarget ) : result;
  }

  @override
  WxRect getBarToggleButtonArea( WxRect rect ) {
    if (_ribbonTouch()) {
      final n = (_flags & WxRibbonBarOption.showHelpButton) != 0 ? 2 : 1;
      return WxRect( rect.width - n * (_touchBarButton + 2), 2, _touchBarButton, _touchBarButton );
    }
    final out = WxRect( rect.width - _toggleButtonOffset, 2, 20, 20 );
    if (_toggleButtonOffset == 22 && _helpButtonOffset == 22) {
      _helpButtonOffset += 22;
    }
    return out;
  }

  @override
  WxRect getRibbonHelpButtonArea( WxRect rect ) {
    if (_ribbonTouch()) {
      return WxRect( rect.width - (_touchBarButton + 2), 2, _touchBarButton, _touchBarButton );
    }
    final out = WxRect( rect.width - _helpButtonOffset, 2, 20, 20 );
    if (_toggleButtonOffset == 22 && _helpButtonOffset == 22) {
      _toggleButtonOffset += 22;
    }
    return out;
  }
}
