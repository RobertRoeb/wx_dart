// ---------------------------------------------------------------------------
// Name:        ribbon_art_mso.dart
// Name:        src/ribbon/art_mso.cpp from wxWidgets
// Purpose:     Microsoft Office 365 style art provider for ribbon interface
// Author:      wxWidgets team (C++ version)
// Copyright:   (c) wxWidgets team (C++ version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ---------------------------------------------------------------------------
// Art provider in the style of Microsoft Office (C++: wxRibbonMSOArtProvider).
//
// Deviations from C++:
//  * No wxGraphicsContext: rounded rectangles are drawn with
//    WxDC.drawRoundedRectangle (in C++ the fallback path for DCs that
//    do not support a graphics context). Rectangles without rounding are drawn
//    directly with rectangles, as in C++.
//  * No high contrast mode (only relevant on Windows) and no reading of the
//    Windows accent colour from the registry. The accent colour is the
//    selection colour of the system (C++: path for all other platforms).
//  * The appearance (light/dark) comes from wxTheApp.isDark().
//
// ASSUMPTIONS about wxDart (please check, each bundled in one place):
//  * WxReadOnlyDC.getContentScaleFactor() (see _msoContentScale)
//  * WxReadOnlyDC: fromDIP, getTextExtent, getFont/setFont
//  * WxDC: getPen/getBrush, getTextForeground, getBackgroundMode
//  * WxBrush.getColour(), WxBitmap.getLogicalWidth/getLogicalHeight/setScaleFactor
//  * wxTRANSPARENT_BRUSH
//  * WxTimer.withOwner( WxWindow ), start( milliseconds: ), stop(), notify() (hover animation)
//  * WxRibbonGallery.getDownButtonState/getExtensionButtonState
// ---------------------------------------------------------------------------

// ------------------------------- Glyphs ------------------------------------

/// The glyphs of the provider (C++: Glyph_...)
enum _WxRibbonGlyph {
  chevronUp, chevronDown, chevronLeft, chevronRight,
  more, launcher, pin, help,
}

const int _msoGlyphSize = 16;
const int _msoGlyphGridStep = 4;

/// "{colour}", "{width}" and "{offset}" are replaced when drawing.
String _msoGlyphSvg( String body ) =>
    "<svg xmlns='http://www.w3.org/2000/svg' width='16' height='16' "
    "viewBox='0 0 16 16'>"
    "<g fill='none' stroke='{colour}' stroke-width='{width}' "
    "stroke-linecap='round' stroke-linejoin='round' "
    "transform='translate({offset},{offset})'>"
    "$body"
    "</g></svg>";

final List<String> _msoGlyphSvgs = [
  // chevronUp
  _msoGlyphSvg( "<polyline points='4,10 8,6 12,10'/>" ),
  // chevronDown
  _msoGlyphSvg( "<polyline points='4,6 8,10 12,6'/>" ),
  // chevronLeft
  _msoGlyphSvg( "<polyline points='10,4 6,8 10,12'/>" ),
  // chevronRight
  _msoGlyphSvg( "<polyline points='6,4 10,8 6,12'/>" ),
  // more: a small chevron with a wider stroke above it
  _msoGlyphSvg( "<path d='M4,5 H12'/>"
      "<polyline points='5.25,7.5 8,10.25 10.75,7.5'/>" ),
  // launcher: a corner with an arrow to the opposite corner
  _msoGlyphSvg( "<polyline points='4,11 4,4 11,4'/>"
      "<path d='M7,7 L12,12'/>"
      "<polyline points='7,12 12,12 12,7'/>" ),
  // pin: a pushpin
  _msoGlyphSvg( "<polygon points='6,4 6,8 4,9.5 12,9.5 10,8 10,4'/>"
      "<path d='M8,9.5 V13.25'/>" ),
  // help: a question mark in a circle
  _msoGlyphSvg( "<circle cx='8' cy='8' r='7'/>"
      "<path d='M6.2,6.6 A1.8,1.8 0 1 1 8.9,8.1 "
      "C8.3,8.5 8,8.9 8,9.6 V9.9'/>"
      "<circle cx='8' cy='11.75' r='0.4' fill='{colour}'/>" ),
];

// ------------------------------- Colours ------------------------------------

/// Mixes [c2] with the proportion [weight] into [c1] (C++: Blend)
WxColour _msoBlend( WxColour c1, WxColour c2, double weight ) {
  int mix( int a, int b ) => (a + (b - a) * weight + 0.5).floor().clamp( 0, 255 );
  return WxColour( mix( c1.getRed(), c2.getRed() ),
      mix( c1.getGreen(), c2.getGreen() ),
      mix( c1.getBlue(), c2.getBlue() ) );
}

/// C++: wxColour::GetLuminance
double _msoLuminance( WxColour c ) =>
    (0.299 * c.getRed() + 0.587 * c.getGreen() + 0.114 * c.getBlue()) / 255.0;

const double _msoDarkColourLuminance = 0.5;

bool _msoIsDark( WxColour colour ) => _msoLuminance( colour ) < _msoDarkColourLuminance;

double _msoLuminanceDifference( WxColour c1, WxColour c2 ) =>
    (_msoLuminance( c1 ) - _msoLuminance( c2 )).abs();

/// Colour for light and dark appearance (0xRRGGBB)
class _WxRibbonSchemeColour {
  const _WxRibbonSchemeColour( this.light, this.dark );
  final int light;
  final int dark;

  WxColour forDark( bool isDark ) {
    final rgb = isDark ? dark : light;
    return WxColour( (rgb >> 16) & 0xff, (rgb >> 8) & 0xff, rgb & 0xff );
  }
}

const _msoDefaultBackgroundColour = _WxRibbonSchemeColour( 0xf3f3f3, 0x1f1f1f );
const _msoDefaultAccentColour = _WxRibbonSchemeColour( 0x185abd, 0x8ab4f8 );
const _msoDefaultTextColour = _WxRibbonSchemeColour( 0x242424, 0xffffff );

const double _msoMinTextLuminanceDifference = 0.4;
const double _msoMinAccentLuminanceDifference = 0.2;
const double _msoMinSystemAccentLuminanceDifference = 0.25;

/// Mixing ratio for light and dark appearance
class _WxRibbonMixRatio {
  const _WxRibbonMixRatio( this.light, this.dark );
  final double light;
  final double dark;

  double forDark( bool isDark ) => isDark ? dark : light;
}

const _msoMixCard = _WxRibbonMixRatio( 0.9, 0.045 );
const _msoMixHover = _WxRibbonMixRatio( 0.08, 0.12 );
const _msoMixPressed = _WxRibbonMixRatio( 0.16, 0.20 );
const _msoMixToggled = _WxRibbonMixRatio( 0.12, 0.16 );
const _msoMixToggledBorder = _WxRibbonMixRatio( 0.28, 0.32 );
const _msoMixSeparator = _WxRibbonMixRatio( 0.14, 0.20 );
const _msoMixGalleryBorder = _WxRibbonMixRatio( 0.21, 0.28 );
const _msoMixGalleryStrongBorder = _WxRibbonMixRatio( 0.72, 0.60 );
const _msoMixDisabledText = _WxRibbonMixRatio( 0.55, 0.55 );
const _msoMixTabHover = _WxRibbonMixRatio( 0.07, 0.10 );
const _msoMixTabHoverUnderline = _WxRibbonMixRatio( 0.30, 0.40 );
const _msoMixTabSeparator = _WxRibbonMixRatio( 0.25, 0.25 );
const _msoMixPageBorder = _WxRibbonMixRatio( 0.10, 0.12 );
const double _msoMixHalfway = 0.5;

/// The accent colour of the system, if it is usable on [background].
/// Outside Windows the selection colour usually follows the accent colour.
WxColour? _msoSystemAccentColour( WxColour background ) {
  final shade = _ribbonSystemColour( wxSYS_COLOUR_HIGHLIGHT );
  if (_msoLuminanceDifference( shade, background ) >= _msoMinSystemAccentLuminanceDifference) {
    return shade;
  }
  return null;
}

// ------------------------------- Fonts -------------------------------------

/// C++: wxFont::Scaled( scale )
WxFont _msoScaledFont( WxFont font, double scale ) => font.scaled( scale );

/// C++: SetWeight( wxFONTWEIGHT_SEMIBOLD ). A copy of [font], only with
/// weight 600. Creating a new font from getFamily() would lose the face of
/// the font: in wxDart Native the system font would become a serif font.
///
/// On Windows (wxDart Native) semibold is a family of its own, "Segoe UI
/// Semibold": GDI knows only regular and bold in "Segoe UI". Another font than
/// Segoe UI stays as it is there, as the weight 600 gave a wrong font.
WxFont _msoSemiboldFont( WxFont font ) {
  if (wxUsesNative() && wxIsMSW()) {
    if (font.getFaceName() != 'Segoe UI') return font;
    final semibold = font.clone();
    // (the font is invalid if there is no such family)
    if (!semibold.setFaceName( 'Segoe UI Semibold' )) return font;
    return semibold..setWeight( wxFONTWEIGHT_SEMIBOLD );
  }
  return font.clone()..setWeight( wxFONTWEIGHT_SEMIBOLD );
}

/// The font of a tab label: the active one bold, the others semibold (in C++
/// only the active one is semibold, but there the others looked too thin).
WxFont _msoTabFont( WxFont font, { required bool active } ) =>
    active ? font.bold() : _msoSemiboldFont( font );

/// C++: wxDC::GetContentScaleFactor(): pixels per logical unit of the
/// drawing surface (Flutter: devicePixelRatio, Native: 1.0 or the factor of the
/// wx port with DPI-independent pixels).
///
/// wxWidgets on Windows returns the DPI scale factor although a logical unit is
/// a pixel there. fromDIP() has scaled the sizes by it already, so it is taken
/// out again; where the pixels are DPI-independent fromDIP() changes nothing.
double _msoContentScale( WxReadOnlyDC dc ) =>
    dc.getContentScaleFactor() * 1000 / dc.fromDIP( 1000 );

// ------------------------------- Rectangles ---------------------------------

int _msoRight( WxRect r ) => r.x + r.width - 1;
int _msoBottom( WxRect r ) => r.y + r.height - 1;

/// Centre (y) and size of a chevron in its own line below a label that
/// ends at [labelBottom]: on the desktop small and directly below the
/// label, in touch mode larger (as far as the room allows: the chevron
/// takes up the middle half of the glyph) and centred in the room down to
/// [areaBottom] (exclusive).
({double y, double size}) _msoChevronBelowLabel( WxReadOnlyDC dc,
    int labelBottom, int areaBottom, int lineHeight ) {
  final room = areaBottom - labelBottom;
  final small = dc.fromDIP( _msoSmallGlyphSize );
  if (_msoTouch() && 2 * room > small) {
    final size = min( dc.fromDIP( _msoGlyphSize + _msoGlyphSize ~/ 2 ), 2 * room ).toDouble();
    return (y: labelBottom + room / 2.0, size: size);
  }
  return (y: labelBottom + lineHeight / 2.0, size: small.toDouble());
}
bool _msoIsEmptyRect( WxRect r ) => r.width <= 0 || r.height <= 0;

WxRect _msoDeflate( WxRect r, int dx, [int? dy] ) {
  dy ??= dx;
  return WxRect( r.x + dx, r.y + dy, r.width - 2 * dx, r.height - 2 * dy );
}

WxRect _msoOffset( WxRect r, int dx, int dy ) =>
    WxRect( r.x + dx, r.y + dy, r.width, r.height );

bool _msoSameRect( WxRect a, WxRect b ) =>
    a.x == b.x && a.y == b.y && a.width == b.width && a.height == b.height;

/// [inner] lies completely within [outer]
bool _msoContainsRect( WxRect outer, WxRect inner ) =>
    outer.x <= inner.x && outer.y <= inner.y &&
    inner.x + inner.width <= outer.x + outer.width &&
    inner.y + inner.height <= outer.y + outer.height;

bool _msoIntersects( WxRect a, WxRect b ) =>
    max( a.x, b.x ) < min( a.x + a.width, b.x + b.width ) &&
    max( a.y, b.y ) < min( a.y + a.height, b.y + b.height );

// ------------------------------- DC helpers ---------------------------------

/// Width in pixels of the lines that are 1 DIP thick: rounded down so that they
/// stay sharp (thicker only from 200 % scaling).
int _msoBorderWidth( WxReadOnlyDC dc ) => max( 1, dc.fromDIP( 1000 ) ~/ 1000 );

/// Width of the glyph lines in logical units (accurate to a tenth of a pixel)
double _msoLineWidth( WxReadOnlyDC dc ) => max( 1.0, dc.fromDIP( 10 ) / 10.0 );

void _msoFillRect( WxDC dc, WxRect rect, WxColour colour ) {
  final oldPen = dc.getPen();
  final oldBrush = dc.getBrush();
  dc.setPen( wxTRANSPARENT_PEN );
  dc.setBrush( WxBrush( colour ) );
  dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );
  dc.setPen( oldPen );
  dc.setBrush( oldBrush );
}

/// Vertical line, [_msoBorderWidth] pixels wide, at [x] from [y1] to [y2] (exclusive)
void _msoDrawVertLine( WxDC dc, int x, int y1, int y2, WxColour colour ) {
  _msoFillRect( dc, WxRect( x, y1, _msoBorderWidth( dc ), y2 - y1 ), colour );
}

/// Horizontal line, [_msoBorderWidth] pixels high, at [y] from [x1] to [x2] (exclusive)
void _msoDrawHorzLine( WxDC dc, int x1, int x2, int y, WxColour colour ) {
  _msoFillRect( dc, WxRect( x1, y, x2 - x1, _msoBorderWidth( dc ) ), colour );
}

/// Draws the separator line at the end of a panel
void _msoDrawPanelSeparator( WxDC dc, WxRect rect, bool vertical, WxColour colour ) {
  final width = _msoBorderWidth( dc );
  if (vertical) {
    final inset = dc.fromDIP( _msoPanelSeparatorInsetVertical );
    _msoDrawHorzLine( dc, rect.x + inset, _msoRight( rect ) - inset + 1,
        _msoBottom( rect ) - width + 1, colour );
  } else {
    final inset = dc.fromDIP( _msoPanelSeparatorInset );
    _msoDrawVertLine( dc, _msoRight( rect ) - width + 1,
        rect.y + inset, _msoBottom( rect ) - inset + 1, colour );
  }
}

/// Remembers font, text colour and background mode (C++: wxDCFontChanger,
/// wxDCTextColourChanger, wxDCTextBgModeChanger)
class _WxRibbonDcTextState {
  _WxRibbonDcTextState( this.dc )
      : _font = dc.getFont(),
        _foreground = dc.getTextForeground(),
        _mode = dc.getBackgroundMode();

  final WxDC dc;
  final dynamic _font;
  final WxColour _foreground;
  final int _mode;

  void restore() {
    dc.setFont( _font );;
    dc.setTextForeground( _foreground );
    dc.setBackgroundMode( _mode );
  }
}

/// Draws filled and/or outlined (rounded) rectangles (C++: MSOPainter)
class _WxRibbonMsoPainter {
  _WxRibbonMsoPainter( this.dc, [this.highlightBorder] )
      : _borderWidth = _msoBorderWidth( dc );

  final WxDC dc;
  final WxColour? highlightBorder;
  final int _borderWidth;

  /// Highlight (hovered, pressed, ...)
  void highlight( WxRect rect, double radius, WxColour fill ) =>
      roundedRect( rect, radius, fill, highlightBorder );

  /// Fills and/or outlines a rectangle, null skips the part.
  void roundedRect( WxRect rect, double radius, WxColour? fill, [WxColour? border] ) {
    if (rect.width <= 0 || rect.height <= 0) {
      return;
    }

    final bw = _borderWidth;
    final oldPen = dc.getPen();
    final oldBrush = dc.getBrush();
    try {
      if (radius <= 0) {
        // Rectangles without rounding consist only of whole pixels.
        dc.setPen( wxTRANSPARENT_PEN );
        if (fill != null) {
          dc.setBrush( WxBrush( fill ) );
          dc.drawRectangle( rect.x, rect.y, rect.width, rect.height );
        }
        if (border != null) {
          // The border lies inside the rectangle.
          final bh = min( bw, rect.height );
          final bv = min( bw, rect.width );
          final inner = rect.height - 2 * bh;

          dc.setBrush( WxBrush( border ) );
          dc.drawRectangle( rect.x, rect.y, rect.width, bh );
          dc.drawRectangle( rect.x, _msoBottom( rect ) - bh + 1, rect.width, bh );
          if (inner > 0) {
            dc.drawRectangle( rect.x, rect.y + bh, bv, inner );
            dc.drawRectangle( _msoRight( rect ) - bv + 1, rect.y + bh, bv, inner );
          }
        }
        return;
      }

      dc.setPen( border != null ? WxPen( border, width: bw ) : wxTRANSPARENT_PEN );
      dc.setBrush( fill != null ? WxBrush( fill ) : wxTRANSPARENT_BRUSH );
      dc.drawRoundedRectangle( rect.x, rect.y, rect.width, rect.height, radius );
    } finally {
      dc.setPen( oldPen );
      dc.setBrush( oldBrush );
    }
  }
}

// ------------------------------- Sizes (DIP) ------------------------------

// Touch mode: see _ribbonTouch()
int get _msoBarButtonSize => _msoTouch() ? 44 : 24;
const int _msoBarButtonVertSpace = 2;

const int _msoTabTopPadding = 5;
const int _msoTabIdealHorzPadding = 20;
const int _msoTabSmallHorzPadding = 12;
const int _msoTabMinHorzPadding = 6;
const int _msoTabMinLabelWidth = 25;
const int _msoTabIconGap = 4;
const int _msoTabMinIconGap = 2;

const int _msoTabContentMargin = 2;
// Distance from the baseline of the tab label to the underline (modelled on
// a reference screenshot: 7 px, underline 2 px, 6 px to the window below)
const int _msoTabBaselineToUnderline = 7;
const int _msoTabUnderlineHeight = 2;
// Distance from the underline to the page below
const int _msoTabUnderlineBottomGap = 5;
const int _msoTabUnderlineHoverExtension = 9;

const int _msoTabCtrlHeightWithoutTabs = 2;

// Touch mode (wxTheApp.isTouch()): classic tabs instead of underlined labels,
// at least as large as a finger needs (see _ribbonTouchTarget).
const int _msoTouchTarget = _ribbonTouchTarget;
const int _msoTouchTabTopMargin = 4;
const int _msoTouchTabVertPadding = 12;
const int _msoTouchTabHorzPadding = 16;
const int _msoTouchTabRadius = 8;

/// All elements for fingers instead of a mouse
bool _msoTouch() => _ribbonTouch();

const int _msoPageCardInset = 3;
const int _msoPageCardRadius = 6;

const int _msoCornerRadius = 4;
const int _msoSmallCornerRadius = 2;

int get _msoScrollButtonSize => _msoTouch() ? 40 : 14;
const int _msoScrollButtonInset = 1;
const int _msoScrollButtonTabVertInset = 4;

// C++: 10. Slightly larger, because the chevrons otherwise look too small.
const int _msoSmallGlyphSize = 13;
const int _msoGlyphLineWidth = 1;

const int _msoPanelHorzPadding = 4;
const int _msoPanelTopPadding = 2;
const int _msoPanelLabelGap = 2;
const int _msoPanelBottomPadding = 2;
int get _msoPanelExtButtonSize => _msoTouch() ? 28 : 14;
const int _msoPanelSeparatorInset = 4;
const int _msoPanelSeparatorInsetVertical = 6;

const int _msoPanelPaddingPixels = 1;

const int _msoMinimisedPanelIconSize = 32;
const int _msoMinimisedPanelHighlightInset = 2;
const int _msoMinimisedPanelContentPadding = 4;
const int _msoMinimisedPanelPadding =
    _msoMinimisedPanelHighlightInset + _msoMinimisedPanelContentPadding;
const int _msoMinimisedPanelChevronGap = 4;

int get _msoGalleryButtonWidth => _msoTouch() ? _msoTouchTarget : 21;
const int _msoGalleryPadding = 2;
const int _msoGalleryButtonInset = 2;
const int _msoGalleryItemFrameWidth = 3;

int get _msoDropdownWidth => _msoTouch() ? 24 : 12;
const int _msoChevronExtraWidth = 12;

const int _msoLargeButtonTopPadding = 4;
const int _msoLargeButtonIconGap = 3;
const int _msoLargeButtonSidePadding = 5;
const int _msoLargeButtonBottomPadding = 3;
const int _msoLargeButtonChevronHorzOffset = 2;
const int _msoLargeButtonChevronVertOffset = 1;

const int _msoSmallButtonPadding = 4;
const int _msoSplitLineInset = 2;

const int _msoToolHighlightInset = 1;
const int _msoToolGroupSeparatorInset = 3;

const int _msoKeyTipHorzPadding = 4;
const int _msoKeyTipVertPadding = 1;
const int _msoKeyTipGap = 2;
const int _msoKeyTipRadius = 3;

const double _msoTabLabelFontScale = 1.1;
const double _msoPanelLabelFontScale = 8.0 / 9.0;

// ------------------------------- Texts -------------------------------------

/// Combining characters must not be separated from the character before them
bool _msoIsCombiningMark( int ch ) {
  const blocks = [
    [ 0x0300, 0x036f ],   // Combining Diacritical Marks
    [ 0x1ab0, 0x1aff ],   // Combining Diacritical Marks Extended
    [ 0x1dc0, 0x1dff ],   // Combining Diacritical Marks Supplement
    [ 0x20d0, 0x20ff ],   // Combining Diacritical Marks for Symbols
    [ 0xfe20, 0xfe2f ],   // Combining Half Marks
  ];
  for (final b in blocks) {
    if (ch >= b[0] && ch <= b[1]) {
      return true;
    }
  }
  return false;
}

/// How FitLabel() shortens texts that do not fit
enum _WxRibbonShorten { withEllipsis, truncate }

/// The text, shortened to [width] (C++: FitLabel)
String _msoFitLabel( WxReadOnlyDC dc, String label, int width,
    [_WxRibbonShorten how = _WxRibbonShorten.withEllipsis] ) {
  if (label.isEmpty || dc.getTextExtent( label ).x <= width) {
    return label;
  }

  const ellipsis = '…';
  String shorten( int len ) {
    // Do not separate characters from following combining characters and do not
    // split a surrogate pair in the middle.
    while (len > 0 && len < label.length) {
      final c = label.codeUnitAt( len );
      if (_msoIsCombiningMark( c ) || (c >= 0xdc00 && c <= 0xdfff)) {
        --len;
      } else {
        break;
      }
    }

    var shorter = label.substring( 0, len );
    if (how == _WxRibbonShorten.withEllipsis) {
      shorter = shorter.trimRight();
      shorter += ellipsis;
    }
    return shorter;
  }

  // Search for the longest fitting prefix (with ellipsis if requested)
  var lo = 0;
  var hi = label.length - 1;
  while (lo < hi) {
    final mid = (lo + hi + 1) ~/ 2;
    if (dc.getTextExtent( shorten( mid ) ).x <= width) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }

  return lo > 0 ? shorten( lo ) : '';
}

/// Text for measuring the height of a line: a capital letter with accent and a
/// letter with descender
const String _msoLineHeightSample = 'Čg';

/// Size of [text] in [font], without changing the font of the DC
WxSize _msoTextSize( WxReadOnlyDC dc, String text, WxFont font ) {
  final old = dc.getFont();
  dc.setFont( _wxControlFont( font ) );
  final ext = dc.getTextExtent( text );
  dc.setFont( old );;
  return WxSize( ext.x, ext.y );
}

int _msoLineHeight( WxReadOnlyDC dc, WxFont font ) =>
    _msoTextSize( dc, _msoLineHeightSample, font ).height;

/// Height of the part of large buttons below the icon: two lines are always
/// reserved for the label
int _msoLargeButtonLabelAreaHeight( WxReadOnlyDC dc, WxFont font ) =>
    2 * _msoLineHeight( dc, font ) + dc.fromDIP( _msoLargeButtonBottomPadding );

/// true if the window is a panel in the popup or lies within it
bool _msoIsInExpandedPanel( WxWindow? wnd ) {
  for (var win = wnd; win != null; win = win.getParent()) {
    if (win is WxRibbonPanel && win.getExpandedDummy() != null) {
      return true;
    }
  }
  return false;
}

/// true if [panel] is the last visible panel of its page
bool _msoIsLastPanel( WxRibbonPanel panel ) {
  final parent = panel.getParent();
  if (parent is! WxRibbonPage) {
    return true;
  }

  for (int i = parent.getChildCount() - 1; i >= 0; --i) {
    final child = parent.getChild( i );
    if (child is WxRibbonPanel && child.isShown()) {
      return identical( child, panel );
    }
  }
  return true;
}

/// The part of the target of a key tip in which the badge is placed: for hybrid buttons
/// and tools with their own key tip for the dropdown part this is the area without
/// that part, so that the two badges do not overlap.
WxRect _msoKeyTipArea( WxWindow? wnd, WxRect rect ) {
  WxRect? dropdown;
  if (wnd is WxRibbonButtonBar) {
    for (int n = 0; n < wnd.getButtonCount(); ++n) {
      final item = wnd.getItem( n );
      if (item == null) continue;
      final id = wnd.getItemId( item );
      if (_msoSameRect( wnd.getItemRect( id ), rect ) &&
          wnd.getDropdownKeyTip( id ).isNotEmpty) {
        dropdown = wnd.getItemDropdownRect( id );
        break;
      }
    }
  } else if (wnd is WxRibbonToolBar) {
    for (int n = 0; n < wnd.getToolCount(); ++n) {
      final tool = wnd.getToolByPos( n );
      if (tool == null) continue;
      final id = wnd.getToolId( tool );
      if (_msoSameRect( wnd.getToolRect( id ), rect ) &&
          wnd.getDropdownKeyTip( id ).isNotEmpty) {
        dropdown = wnd.getToolDropdownRect( id );
        break;
      }
    }
  }

  var area = WxRect( rect.x, rect.y, rect.width, rect.height );
  if (dropdown != null && !_msoIsEmptyRect( dropdown ) && !_msoSameRect( dropdown, rect )) {
    // The dropdown part lies below the main part (large buttons) or to the right of it.
    if (dropdown.y > rect.y) {
      area = WxRect( area.x, area.y, area.width, dropdown.y - rect.y );
    } else if (dropdown.x > rect.x) {
      area = WxRect( area.x, area.y, dropdown.x - rect.x, area.height );
    }
  }
  return area;
}

/// Rectangles of the buttons of a gallery and the remaining size for items
({WxSize size, WxRect up, WxRect down, WxRect extension}) _msoGalleryButtonRects(
    WxReadOnlyDC dc, bool vertical, WxSize size ) {
  final bw = dc.fromDIP( _msoGalleryButtonWidth );
  WxRect up, down, ext;
  if (vertical) {
    // Flow is vertical: buttons at the bottom
    up = WxRect( 0, size.height - bw, (size.width + 2) ~/ 3, bw );
    down = WxRect( _msoRight( up ) + 1, up.y, up.width, bw );
    ext = WxRect( _msoRight( down ) + 1, up.y, size.width - 2 * up.width, bw );
    size = WxSize( size.width, size.height - bw );
  } else {
    // Flow is horizontal: buttons on the right
    up = WxRect( size.width - bw, 0, bw, (size.height + 2) ~/ 3 );
    down = WxRect( up.x, _msoBottom( up ) + 1, bw, up.height );
    ext = WxRect( up.x, _msoBottom( down ) + 1, bw, size.height - 2 * up.height );
    size = WxSize( size.width - bw, size.height );
  }
  return (size: size, up: up, down: down, extension: ext);
}

// ------------------------------- Appearance --------------------------------

/// The appearance (C++: wxRibbonMSOArtProvider::Appearance)
enum WxRibbonMSOAppearance { light, dark }

/// Individually set colours for an appearance
class _WxRibbonAppearanceColours {
  WxColour? primary;
  WxColour? secondary;
  WxColour? tertiary;
  final Map<int, WxColour> colours = {};
}

// ------------------------------- Provider ----------------------------------

/// Animation of the underline under the tab the mouse is over, like in the
/// menu bar of wxDart Flutter: the underline grows in 10 steps of 10 ms.
class _WxRibbonMsoTabTimer extends WxTimer {
  _WxRibbonMsoTabTimer( this.window, this.provider ) : super.withOwner( window );

  final WxWindow window;
  final WxRibbonMSOArtProvider provider;

  @override
  void notify() {
    if (provider._hoverStep >= _msoTabHoverSteps) {
      stop();
      return;
    }
    provider._hoverStep++;
    window.refresh();
  }
}

/// Number of steps of the hover animation of the tab underline
const int _msoTabHoverSteps = 10;

/// Art provider with a look similar to current versions of Microsoft Office:
/// light pages, tabs with an underline and rounded buttons, in light and dark
/// mode.
///
/// Example usage:
/// ```dart
/// ribbon.setArtProvider( WxRibbonMSOArtProvider() );
/// ribbon.realize();
/// ```
class WxRibbonMSOArtProvider extends WxRibbonFlatArtProvider {
  WxRibbonMSOArtProvider() {
    _tabLabelFont = _msoScaledFont( _tabLabelFont, _msoTabLabelFontScale );

    // The labels of the panels (groups) are smaller in Office than those of the buttons.
    _panelLabelFont = _msoScaledFont( _buttonBarLabelFont, _msoPanelLabelFontScale );

    _tabSeparationSize = 4;
    _pageBorderLeft = 6;
    _pageBorderTop = 1;
    _pageBorderRight = 6;
    _pageBorderBottom = 5;
    _panelXSeparationSize = 0;
    _panelYSeparationSize = 0;
    _toolGroupSeparationSize = 7;

    _tabCtrlHeight = 0;
    _dpiScale = 1.0;
    _useSystemAccent = true;

    final scheme = _getMSOColourScheme();
    setColourScheme( scheme.primary, scheme.secondary, scheme.tertiary );
  }

  // The initialisers run before the constructor of the base class, which already
  // calls setColourScheme().
  int _tabCtrlHeight = 0;
  double _dpiScale = 1.0;
  bool _useSystemAccent = true;
  WxColour? _highlightBorderColour;   // only set in high contrast mode (not supported)
  final Map<(int, int, int, int, int), WxBitmap> _glyphCache = {};

  // Hover animation of the tab underline
  WxRibbonPage? _hoverPage;
  int _hoverStep = _msoTabHoverSteps;
  _WxRibbonMsoTabTimer? _hoverTimer;

  /// Progress of the animation from 0 to 1 for the tab [page]. Starts the
  /// animation as soon as the mouse moves to a different tab.
  double _hoverProgress( WxWindow wnd, WxRibbonPage? page, bool hovered ) {
    if (!hovered) {
      if (identical( _hoverPage, page )) {
        _hoverPage = null;
        _hoverTimer?.stop();
      }
      return 0;
    }
    if (!identical( _hoverPage, page )) {
      _hoverPage = page;
      _hoverStep = 0;
      var timer = _hoverTimer;
      if (timer == null || !identical( timer.window, wnd )) {
        timer?.stop();
        timer = _WxRibbonMsoTabTimer( wnd, this );
        _hoverTimer = timer;
      }
      timer.start( milliseconds: 10 );
    }
    return _hoverStep / _msoTabHoverSteps;
  }
  final List<_WxRibbonAppearanceColours> _appearanceColours =
      [ _WxRibbonAppearanceColours(), _WxRibbonAppearanceColours() ];

  // ------------------------------ Appearance -----------------------------

  static WxRibbonMSOAppearance getSystemAppearance() =>
      _ribbonIsDark() ? WxRibbonMSOAppearance.dark : WxRibbonMSOAppearance.light;

  static bool isCurrentAppearance( WxRibbonMSOAppearance appearance ) =>
      appearance == getSystemAppearance();

  _WxRibbonAppearanceColours _customColours( WxRibbonMSOAppearance appearance ) =>
      _appearanceColours[appearance.index];

  ({WxColour primary, WxColour secondary, WxColour tertiary}) _getMSOColourScheme() {
    final appearance = getSystemAppearance();
    final custom = _customColours( appearance );
    final dark = appearance == WxRibbonMSOAppearance.dark;

    final primary = custom.primary ?? _msoDefaultBackgroundColour.forDark( dark );

    // The default colours for text and accent must match the background, which
    // can also be light in the dark appearance if it was customised.
    final darkBackground = _msoIsDark( primary );

    final tertiary = custom.tertiary ?? _msoDefaultTextColour.forDark( darkBackground );

    WxColour secondary;
    if (custom.secondary != null) {
      secondary = custom.secondary!;
    } else {
      secondary = _msoDefaultAccentColour.forDark( darkBackground );
      if (_useSystemAccent) {
        secondary = _msoSystemAccentColour( primary ) ?? secondary;
      }
    }

    return (primary: primary, secondary: secondary, tertiary: tertiary);
  }

  @override
  WxRibbonArtProvider clone() {
    final copy = WxRibbonMSOArtProvider();

    // First set the scheme, which sets the colours derived from it.
    // _cloneTo() afterwards copies individually customised colours.
    copy.setColourScheme( _primarySchemeColour, _secondarySchemeColour, _tertiarySchemeColour );
    _cloneTo( copy );

    // The tool colours and the gap between the tool groups are not copied by
    // _cloneTo().
    copy._toolFaceColour = _toolFaceColour;
    copy._toolBackgroundTopColour = _toolBackgroundTopColour;
    copy._toolBackgroundTopGradientColour = _toolBackgroundTopGradientColour;
    copy._toolBackgroundColour = _toolBackgroundColour;
    copy._toolBackgroundGradientColour = _toolBackgroundGradientColour;
    copy._toolHoverBackgroundTopColour = _toolHoverBackgroundTopColour;
    copy._toolHoverBackgroundTopGradientColour = _toolHoverBackgroundTopGradientColour;
    copy._toolHoverBackgroundColour = _toolHoverBackgroundColour;
    copy._toolHoverBackgroundGradientColour = _toolHoverBackgroundGradientColour;
    copy._toolActiveBackgroundTopColour = _toolActiveBackgroundTopColour;
    copy._toolActiveBackgroundTopGradientColour = _toolActiveBackgroundTopGradientColour;
    copy._toolActiveBackgroundColour = _toolActiveBackgroundColour;
    copy._toolActiveBackgroundGradientColour = _toolActiveBackgroundGradientColour;
    copy._toolGroupSeparationSize = _toolGroupSeparationSize;
    copy._tabCtrlHeight = _tabCtrlHeight;
    copy._dpiScale = _dpiScale;
    copy._useSystemAccent = _useSystemAccent;
    for (int i = 0; i < 2; ++i) {
      final from = _appearanceColours[i];
      final to = copy._appearanceColours[i];
      to.primary = from.primary;
      to.secondary = from.secondary;
      to.tertiary = from.tertiary;
      to.colours
        ..clear()
        ..addAll( from.colours );
    }
    return copy;
  }

  @override
  void updateColoursFromSystem() {
    final scheme = _getMSOColourScheme();
    setColourScheme( scheme.primary, scheme.secondary, scheme.tertiary );

    final appearance = getSystemAppearance();
    if (isCurrentAppearance( appearance )) {
      _customColours( appearance ).colours.forEach( (id, colour) => setColour( id, colour ) );
    }
  }

  @override
  int get flags => _flags;

  /// Does not call the base class: it changes the page margins when switching between
  /// horizontal and vertical flow in a way that only fits
  /// its own look, and recreates bitmaps that this class
  /// does not use.
  @override
  set flags( int flags ) {
    _flags = flags;
  }

  void useSystemAccentColour( bool use ) {
    _useSystemAccent = use;
    updateColoursFromSystem();
  }

  void setAppearanceColourScheme( WxRibbonMSOAppearance appearance,
      WxColour? primary, WxColour? secondary, WxColour? tertiary ) {
    final custom = _customColours( appearance );
    custom.primary = primary;
    custom.secondary = secondary;
    custom.tertiary = tertiary;

    if (isCurrentAppearance( appearance )) {
      updateColoursFromSystem();
    }
  }

  ({WxColour? primary, WxColour? secondary, WxColour? tertiary})
      getAppearanceColourScheme( WxRibbonMSOAppearance appearance ) {
    final custom = _customColours( appearance );
    return (primary: custom.primary, secondary: custom.secondary, tertiary: custom.tertiary);
  }

  /// [colour] == null removes the individual colour
  void setAppearanceColour( WxRibbonMSOAppearance appearance, int id, WxColour? colour ) {
    final colours = _customColours( appearance ).colours;

    if (colour != null) {
      colours[id] = colour;
      if (isCurrentAppearance( appearance )) {
        setColour( id, colour );
      }
    } else if (colours.remove( id ) != null && isCurrentAppearance( appearance )) {
      // The colour is recalculated from the scheme.
      updateColoursFromSystem();
    }
  }

  WxColour? getAppearanceColour( WxRibbonMSOAppearance appearance, int id ) =>
      _customColours( appearance ).colours[id];

  void resetAppearanceColours( WxRibbonMSOAppearance appearance ) {
    _appearanceColours[appearance.index] = _WxRibbonAppearanceColours();

    if (isCurrentAppearance( appearance )) {
      updateColoursFromSystem();
    }
  }

  // ------------------------------ Metrics -------------------------------

  /// true for the metrics that are sizes and therefore depend on the DPI
  static bool _isSizeMetric( int id ) {
    switch (id) {
      case WxRibbonArt.tabSeparationSize:
      case WxRibbonArt.pageBorderLeftSize:
      case WxRibbonArt.pageBorderTopSize:
      case WxRibbonArt.pageBorderRightSize:
      case WxRibbonArt.pageBorderBottomSize:
      case WxRibbonArt.panelXSeparationSize:
      case WxRibbonArt.panelYSeparationSize:
      case WxRibbonArt.toolGroupSeparationSize:
      case WxRibbonArt.galleryBitmapPaddingLeftSize:
      case WxRibbonArt.galleryBitmapPaddingRightSize:
      case WxRibbonArt.galleryBitmapPaddingTopSize:
      case WxRibbonArt.galleryBitmapPaddingBottomSize:
        return true;
    }
    return false;
  }

  /// getMetric() does not get a window for the DPI scaling. Therefore the provider
  /// remembers the scaling of the window that is currently being laid out.
  ///
  /// Panels in the popup share the provider with the ribbon bar, but are only
  /// visible briefly and must not change the scaling if the popup is on
  /// a display with a different DPI.
  void _updateDPIScale( WxReadOnlyDC dc, WxWindow? wnd ) {
    if (_msoIsInExpandedPanel( wnd )) {
      return;
    }

    final scale = dc.fromDIP( 1000 ) / 1000.0;
    if (scale != _dpiScale) {
      _dpiScale = scale;

      // The glyphs of the old size are no longer needed.
      _glyphCache.clear();
    }
  }

  @override
  int getMetric( int id ) {
    // The sizes are set and stored in DIP, but the ribbon controls
    // use the values as pixels.
    final value = super.getMetric( id );
    return _isSizeMetric( id ) ? (value * _dpiScale).round() : value;
  }

  int _barButtonSize() => (_msoBarButtonSize * _dpiScale).round();

  // ------------------------------ Glyphs --------------------------------

  /// Draws a glyph with its centre at ([cx], [cy]) and the size [size]
  /// (logical units)
  void _drawGlyph( WxDC dc, _WxRibbonGlyph glyph, double cx, double cy,
      double size, WxColour colour ) {
    // The size is in logical units, which only differ from pixels on ports with
    // DPI-independent pixels.
    final scale = _msoContentScale( dc );

    final pixels = (size * scale).round();
    if (pixels <= 0 || pixels > 0xfff) {
      return;
    }

    // All glyphs have the same line width, no matter how large they are. The
    // horizontal and vertical lines of some glyphs lie on a grid
    // that corresponds to whole pixels if the grid step in pixels is an integer.
    // Then the line width becomes a whole number of pixels, and lines
    // of odd width are shifted by half a pixel so that they cover whole
    // pixels and look sharp.
    final snap = (pixels * _msoGlyphGridStep) % _msoGlyphSize == 0 &&
        (glyph == _WxRibbonGlyph.more ||
            glyph == _WxRibbonGlyph.launcher ||
            glyph == _WxRibbonGlyph.pin);
    var linePixels = _msoLineWidth( dc ) * scale;
    var offsetPixels = 0.0;
    if (snap) {
      linePixels = max( 1, linePixels.round() ).toDouble();
      if (linePixels.toInt() % 2 != 0) {
        offsetPixels = 0.5;
      }
    }

    final rgb = (colour.getRed() << 16) | (colour.getGreen() << 8) | colour.getBlue();
    // A record, not bits packed into an int: in wxDart Web (JavaScript) an
    // int has only 53 bits and shifts work on 32 bits, so the glyph would be
    // lost from the key and different glyphs would share a bitmap.
    final key = (glyph.index, rgb, pixels, (scale * 100).round(), (linePixels * 100).round());

    var bitmap = _glyphCache[key];
    if (bitmap == null) {
      // Conversion from pixels to the units of the SVG images
      final units = _msoGlyphSize / pixels;

      final svg = _msoGlyphSvgs[glyph.index]
          .replaceAll( '{colour}', WxRibbonFlatArtProvider._colourHex( colour ) )
          .replaceAll( '{width}', (linePixels * units).toStringAsFixed( 3 ) )
          .replaceAll( '{offset}', (offsetPixels * units).toStringAsFixed( 3 ) );

      // In the Flutter port bitmaps are created asynchronously: isOk() is false at first,
      // and drawBitmap() draws them as soon as they are ready. Therefore do not check
      // isOk(), but put the bitmap into the cache immediately.
      // The default size of the bundle is the logical size: the Flutter port
      // calculates the scale factor of a bitmap that is not yet loaded from
      // pixel size / default size. With the SVG size (16) as default size the
      // glyph would be drawn too large and cut off on the right.
      final logical = max( 1, size.round() );
      final created = WxBitmapBundle.fromSVG( svg, WxSize( logical, logical ) )
          .getBitmap( WxSize( pixels, pixels ) );

      created.setScaleFactor( pixels / logical );
      _glyphCache[key] = created;
      bitmap = created;
    }

    // The logical size of the bitmap is [size], even while it is not yet ready.
    // Lines that are shifted by half a pixel, see above, move the centre of the
    // glyph by as much.
    final half = size / 2.0 + offsetPixels / scale;
    dc.drawBitmap( bitmap, (cx - half).round(), (cy - half).round() );
  }

  // ------------------------------ Colour scheme -----------------------------

  @override
  void setColourScheme( WxColour primary, WxColour secondary, WxColour tertiary ) {
    _primarySchemeColour = primary;
    _secondarySchemeColour = secondary;
    _tertiarySchemeColour = tertiary;

    // The glyphs in the old colours are no longer needed.
    _glyphCache.clear();

    final background = primary;
    final dark = _msoIsDark( background );

    // The given proportion of the second colour is mixed into the first.
    WxColour mix( WxColour c1, WxColour c2, _WxRibbonMixRatio ratio ) =>
        _msoBlend( c1, c2, ratio.forDark( dark ) );

    // The page is shown as a slightly lighter "card" on the background.
    final card = mix( background, WxColour( 255, 255, 255 ), _msoMixCard );

    // The given text colour is only used if it is readable.
    var text = tertiary;
    if (_msoLuminanceDifference( text, card ) < _msoMinTextLuminanceDifference) {
      text = _msoDefaultTextColour.forDark( dark );
    }

    var accent = secondary;
    if (_msoLuminanceDifference( accent, card ) < _msoMinAccentLuminanceDifference) {
      accent = _msoDefaultAccentColour.forDark( dark );
    }

    final hover = mix( card, text, _msoMixHover );
    final pressed = mix( card, text, _msoMixPressed );
    final checked = mix( card, text, _msoMixToggled );
    final checkedBorder = mix( card, text, _msoMixToggledBorder );
    final separator = mix( card, text, _msoMixSeparator );
    final galleryBorder = mix( card, text, _msoMixGalleryBorder );
    final galleryStrongBorder = mix( card, text, _msoMixGalleryStrongBorder );
    final disabledText = mix( text, card, _msoMixDisabledText );
    _highlightBorderColour = null;

    // Tabs
    _tabCtrlBackgroundBrush = WxBrush( background );
    _tabLabelColour = text;
    _tabHoverLabelColour = text;
    _tabActiveLabelColour = text;
    _tabActiveBackgroundColour = background;
    _tabActiveBackgroundGradientColour = background;
    _tabHoverBackgroundColour = mix( background, text, _msoMixTabHover );
    // The gradient colour of the hover is the colour of the underline of the tab
    // under the mouse.
    _tabHoverBackgroundGradientColour = mix( background, text, _msoMixTabHoverUnderline );
    _tabHoverBackgroundTopColour = _tabHoverBackgroundColour;
    _tabHoverBackgroundTopGradientColour = _tabHoverBackgroundColour;
    // The highlight colour is the colour of the labels of highlighted tabs.
    _tabHighlightColour = accent;
    _tabHighlightGradientColour = accent;
    _tabHighlightTopColour = accent;
    _tabHighlightTopGradientColour = accent;
    _tabSeparatorColour = mix( background, text, _msoMixTabSeparator );
    _tabSeparatorGradientColour = _tabSeparatorColour;
    // The border colour of the tab is the colour of the underline of the active tab.
    _tabBorderPen = WxPen( accent );

    // Page
    _pageBackgroundColour = card;
    _pageBackgroundGradientColour = card;
    _pageBackgroundTopColour = card;
    _pageBackgroundTopGradientColour = card;
    _pageHoverBackgroundColour = card;
    _pageHoverBackgroundGradientColour = card;
    _pageHoverBackgroundTopColour = card;
    _pageHoverBackgroundTopGradientColour = card;
    _pageBorderPen = WxPen( mix( background, text, _msoMixPageBorder ) );

    // Panels
    _panelLabelColour = text;
    _panelHoverLabelColour = text;
    _panelMinimisedLabelColour = text;
    _panelLabelBackgroundBrush = WxBrush( card );
    _panelHoverLabelBackgroundBrush = WxBrush( card );
    _panelBorderPen = WxPen( separator );
    _panelBorderGradientPen = _panelBorderPen;
    _panelHoverBorderPen = _panelBorderPen;
    _panelHoverBorderGradientPen = _panelBorderPen;
    _panelMinimisedBorderPen = _panelBorderPen;
    _panelMinimisedBorderGradientPen = _panelBorderPen;
    _panelActiveBackgroundColour = pressed;
    _panelActiveBackgroundGradientColour = pressed;
    _panelActiveBackgroundTopColour = pressed;
    _panelActiveBackgroundTopGradientColour = pressed;
    _panelHoverButtonBackgroundBrush = WxBrush( hover );
    _panelHoverButtonBorderPen = WxPen( hover );
    setColour( WxRibbonArt.panelButtonFaceColour, text );
    setColour( WxRibbonArt.panelButtonHoverFaceColour, text );

    // Toggle and help button
    _ribbonToggleBrush = WxBrush( _tabHoverBackgroundColour );
    _ribbonTogglePen = WxPen( _tabHoverBackgroundColour );
    setColour( WxRibbonArt.pageToggleFaceColour, text );
    setColour( WxRibbonArt.pageToggleHoverFaceColour, text );

    // Button bars: the "active top" colour applies to toggle buttons.
    _buttonBarLabelColour = text;
    _buttonBarLabelDisabledColour = disabledText;
    _buttonBarActiveLabelColour = text;
    _buttonBarHoverBackgroundColour = hover;
    _buttonBarHoverBackgroundGradientColour = hover;
    _buttonBarHoverBackgroundTopColour = hover;
    _buttonBarHoverBackgroundTopGradientColour = hover;
    _buttonBarActiveBackgroundColour = pressed;
    _buttonBarActiveBackgroundGradientColour = pressed;
    _buttonBarActiveBackgroundTopColour = checked;
    _buttonBarActiveBackgroundTopGradientColour = checked;
    _buttonBarHoverBorderPen = WxPen( separator );
    _buttonBarActiveBorderPen = WxPen( checkedBorder );

    // Galleries: the border colour of the items applies, as in Office, also to the
    // border of the column with the scroll and extension buttons.
    _galleryBorderPen = WxPen( galleryBorder );
    _galleryHoverBackgroundBrush = WxBrush( card );
    _galleryItemBorderPen = WxPen( galleryStrongBorder );
    _galleryButtonBackgroundColour = card;
    _galleryButtonBackgroundGradientColour = card;
    _galleryButtonBackgroundTopBrush = WxBrush( card );
    _galleryButtonHoverBackgroundColour = hover;
    _galleryButtonHoverBackgroundGradientColour = hover;
    _galleryButtonHoverBackgroundTopBrush = WxBrush( hover );
    _galleryButtonActiveBackgroundColour = pressed;
    _galleryButtonActiveBackgroundGradientColour = pressed;
    _galleryButtonActiveBackgroundTopBrush = WxBrush( pressed );
    _galleryButtonDisabledBackgroundColour = card;
    _galleryButtonDisabledBackgroundGradientColour = card;
    _galleryButtonDisabledBackgroundTopBrush = WxBrush( card );
    setColour( WxRibbonArt.galleryButtonFaceColour, text );
    setColour( WxRibbonArt.galleryButtonHoverFaceColour, text );
    setColour( WxRibbonArt.galleryButtonActiveFaceColour, text );
    setColour( WxRibbonArt.galleryButtonDisabledFaceColour, disabledText );

    // Toolbars: the "top" colour applies to toggle tools.
    _toolbarBorderPen = WxPen( separator );
    setColour( WxRibbonArt.toolbarFaceColour, text );
    _toolBackgroundColour = card;
    _toolBackgroundGradientColour = card;
    _toolBackgroundTopColour = checked;
    _toolBackgroundTopGradientColour = checked;
    _toolHoverBackgroundColour = hover;
    _toolHoverBackgroundGradientColour = hover;
    _toolHoverBackgroundTopColour = hover;
    _toolHoverBackgroundTopGradientColour = hover;
    _toolActiveBackgroundColour = pressed;
    _toolActiveBackgroundGradientColour = pressed;
    _toolActiveBackgroundTopColour = pressed;
    _toolActiveBackgroundTopGradientColour = pressed;

    // Discard the remembered tab separator
    _cachedTabSeparatorVisibility = -10.0;
  }

  // ------------------------------ Tabs -----------------------------------

  /// Distance between the bottom edge of the label text and the underline: the
  /// distance from the baseline is fixed, the descent of the font (about 22 %
  /// of the line height) already belongs to the text height.
  int _msoTabUnderlineTopGap( WxReadOnlyDC dc ) {
    final descent = (_msoLineHeight( dc, _tabLabelFont ) * 0.22).round();
    return max( 0, dc.fromDIP( _msoTabBaselineToUnderline ) - descent );
  }

  @override
  int getTabCtrlHeight( WxReadOnlyDC dc, WxWindow wnd, List<WxRibbonPageTabInfo> pages ) {
    _updateDPIScale( dc, wnd );

    if (pages.length <= 1 && (_flags & WxRibbonBarOption.alwaysShowTabs) == 0) {
      _tabCtrlHeight = dc.fromDIP( _msoTabCtrlHeightWithoutTabs );
      return _tabCtrlHeight;
    }

    var textHeight = 0;
    var iconHeight = 0;

    if ((_flags & WxRibbonBarOption.showPageLabels) != 0) {
      textHeight = _msoLineHeight( dc, _tabLabelFont );
    }
    if ((_flags & WxRibbonBarOption.showPageIcons) != 0) {
      for (final info in pages) {
        final icon = info.page?.getIcon();
        if (icon != null && icon.isOk()) {
          iconHeight = max( iconHeight, icon.getLogicalHeight().round() );
        }
      }
    }

    if (_msoTouch()) {
      // Classic tabs that can be hit with a finger
      _tabCtrlHeight = dc.fromDIP( _msoTouchTabTopMargin ) + max( dc.fromDIP( _msoTouchTarget ),
          max( textHeight, iconHeight ) + 2 * dc.fromDIP( _msoTouchTabVertPadding ) );
    } else {
    // Do not waste space around the content and the underline, but make
    // sure that the toggle and help buttons fit into the row of the tabs.
    _tabCtrlHeight = max( textHeight, iconHeight ) +
        dc.fromDIP( _msoTabTopPadding ) +
        _msoTabUnderlineTopGap( dc ) +
        dc.fromDIP( _msoTabUnderlineHeight ) +
        dc.fromDIP( _msoTabUnderlineBottomGap );
    }
    if ((_flags & (WxRibbonBarOption.showToggleButton | WxRibbonBarOption.showHelpButton)) != 0) {
      _tabCtrlHeight = max( _tabCtrlHeight,
          _barButtonSize() + dc.fromDIP( _msoBarButtonVertSpace ) );
    }

    return _tabCtrlHeight;
  }

  @override
  ({int ideal, int smallBeginNeedSeparator, int smallMustHaveSeparator, int minimum})
      getBarTabWidth( WxReadOnlyDC dc, WxWindow wnd, String label, WxBitmap? bitmap ) {
    _updateDPIScale( dc, wnd );

    final hasBitmap = bitmap != null && bitmap.isOk();
    var width = 0;
    var minimum = 0;
    if ((_flags & WxRibbonBarOption.showPageLabels) != 0 && label.isNotEmpty) {
      // Measure with the text of the active tab, which is wider
      width += _msoTextSize( dc, label, _msoTabFont( _tabLabelFont, active: true ) ).width;
      minimum += min( dc.fromDIP( _msoTabMinLabelWidth ), width );
      if (hasBitmap) {
        width += dc.fromDIP( _msoTabIconGap );
        minimum += dc.fromDIP( _msoTabMinIconGap );
      }
    }
    if ((_flags & WxRibbonBarOption.showPageIcons) != 0 && hasBitmap) {
      width += bitmap.getLogicalWidth().round();
      minimum += bitmap.getLogicalWidth().round();
    }

    if (_msoTouch()) {
      // Never narrower than a finger: rather scroll the tabs
      final target = dc.fromDIP( _msoTouchTarget );
      final padded = max( target, width + 2 * dc.fromDIP( _msoTouchTabHorzPadding ) );
      return (
        ideal: padded,
        smallBeginNeedSeparator: padded,
        smallMustHaveSeparator: max( target, width + dc.fromDIP( _msoTabSmallHorzPadding ) ),
        minimum: max( target, minimum ),
      );
    }

    return (
      ideal: width + dc.fromDIP( _msoTabIdealHorzPadding ),
      smallBeginNeedSeparator: width + dc.fromDIP( _msoTabSmallHorzPadding ),
      smallMustHaveSeparator: width + dc.fromDIP( _msoTabMinHorzPadding ),
      minimum: minimum,
    );
  }

  @override
  void drawTabCtrlBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    _msoFillRect( dc, rect, _tabCtrlBackgroundBrush.getColour() );
  }

  @override
  void drawTab( WxDC dc, WxWindow wnd, WxRibbonPageTabInfo tab ) {
    if (tab.rect.height <= dc.fromDIP( _msoTabCtrlHeightWithoutTabs )) {
      return;
    }

    // The tabs never have a background: the labels of highlighted tabs
    // use the accent colour, and the active tab and the tab under the mouse
    // get an underline.
    final page = tab.page;
    if (page == null) {
      return;
    }

    // The underline lies at the bottom edge of the tab, directly above the page, and
    // the content is centred in the space above it. This normally has exactly
    // the height of the content, but can be larger, for example for the toggle button.
    final underlineHeight = dc.fromDIP( _msoTabUnderlineHeight );
    final underlineY = _msoBottom( tab.rect ) + 1 -
        dc.fromDIP( _msoTabUnderlineBottomGap ) - underlineHeight;
    final contentTop = tab.rect.y + dc.fromDIP( _msoTabTopPadding );
    final contentHeight = underlineY - _msoTabUnderlineTopGap( dc ) - contentTop;

    WxBitmap? icon;
    if ((_flags & WxRibbonBarOption.showPageIcons) != 0) {
      icon = page.getIcon();
      if (!_ribbonBitmapReady( dc, icon )) icon = null;
    }

    var label = '';
    if ((_flags & WxRibbonBarOption.showPageLabels) != 0) {
      label = page.getLabel();
    }

    if (_msoTouch()) {
      _drawTouchTab( dc, wnd, tab, page, icon, label );
      return;
    }

    final saved = _WxRibbonDcTextState( dc );
    try {
      dc.setFont( _wxControlFont( _msoTabFont( _tabLabelFont, active: tab.active ) ) );

      var textWidth = 0;
      var textHeight = 0;
      if (label.isNotEmpty) {
        final ext = dc.getTextExtent( label );
        textWidth = ext.x;
        textHeight = ext.y;
      }

      var contentWidth = textWidth;
      if (icon != null) {
        contentWidth += icon.getLogicalWidth().round();
        if (label.isNotEmpty) {
          contentWidth += dc.fromDIP( _msoTabIconGap );
        }
      }

      final available = tab.rect.width - dc.fromDIP( 2 * _msoTabContentMargin );
      var x = tab.rect.x + (tab.rect.width - min( contentWidth, available )) ~/ 2;

      if (icon != null) {
        dc.drawBitmap( icon, x,
            contentTop + (contentHeight - icon.getLogicalHeight().round()) ~/ 2 );
        x += icon.getLogicalWidth().round() + dc.fromDIP( _msoTabIconGap );
      }

      if (label.isNotEmpty) {
        WxColour colour;
        if (tab.highlight) {
          colour = _tabHighlightColour;
        } else if (tab.active) {
          colour = _tabActiveLabelColour;
        } else if (tab.hovered) {
          colour = _tabHoverLabelColour;
        } else {
          colour = _tabLabelColour;
        }

        dc.setTextForeground( colour );
        dc.setBackgroundMode( wxBRUSHSTYLE_TRANSPARENT );

        final y = contentTop + (contentHeight - textHeight) ~/ 2;
        final space = _msoRight( tab.rect ) - x - dc.fromDIP( _msoTabContentMargin );
        if (space < textWidth) {
          // Not enough room when the tabs are compressed: as in Office show as many
          // whole characters as fit, without ellipsis.
          dc.drawText( _msoFitLabel( dc, label, space, _WxRibbonShorten.truncate ), x, y );
        } else {
          dc.drawText( label, x, y );
        }
      }

      // The active tab is underlined with the accent colour, the tab under the
      // mouse with a grey line. As in Office the underline of the
      // active tab under the mouse becomes longer, almost as wide as the tab.
      if (!tab.hovered) {
        _hoverProgress( wnd, page, false );   // Reset animation
      }
      if (tab.active || tab.hovered) {
        // The underline under the mouse grows from the centre outwards: the active
        // tab from its normal width to the extended one, another tab from
        // the width minus the extension to its full width.
        final progress = _hoverProgress( wnd, page, tab.hovered );
        final extension = 2 * dc.fromDIP( _msoTabUnderlineHoverExtension );
        var width = contentWidth;
        if (tab.hovered) {
          width = tab.active
              ? contentWidth + (extension * progress).round()
              : contentWidth - (extension * (1 - progress)).round();
        }
        width = min( width, available );
        if (width <= 0) {
          width = tab.rect.width ~/ 2;
        }

        final underline = WxRect( tab.rect.x + (tab.rect.width - width) ~/ 2,
            underlineY, width, underlineHeight );

        _WxRibbonMsoPainter( dc, _highlightBorderColour ).roundedRect(
            underline, underlineHeight / 2.0,
            tab.active ? _tabBorderPen.getColour() : _tabHoverBackgroundGradientColour );
      }
    } finally {
      saved.restore();
    }
  }

  /// A classic tab for touch mode: no hover effect and no underline, the
  /// active tab has the colour of the page and merges with it (see
  /// [drawPageBackground]).
  void _drawTouchTab( WxDC dc, WxWindow wnd, WxRibbonPageTabInfo tab, WxRibbonPage page,
      WxBitmap? icon, String label ) {
    _hoverProgress( wnd, page, false );   // no hover animation without a mouse

    final top = tab.rect.y + dc.fromDIP( _msoTouchTabTopMargin );
    final bottom = _msoBottom( tab.rect );
    if (tab.active) {
      // Rounded at the top only: the lower corners lie below the tab and are clipped
      final radius = dc.fromDIP( _msoTouchTabRadius );
      final shape = WxRect( tab.rect.x, top, tab.rect.width, bottom + 1 - top + radius + 2 );
      WxRibbonFlatArtProvider._withClip( dc, WxRect( tab.rect.x, top, tab.rect.width, bottom + 1 - top ), () {
        _WxRibbonMsoPainter( dc ).roundedRect( shape, radius.toDouble(),
            _pageBackgroundColour, _pageBorderPen.getColour() );
      } );
    }

    final saved = _WxRibbonDcTextState( dc );
    try {
      dc.setFont( _wxControlFont( _msoTabFont( _tabLabelFont, active: tab.active ) ) );
      var textWidth = 0;
      var textHeight = 0;
      if (label.isNotEmpty) {
        final ext = dc.getTextExtent( label );
        textWidth = ext.x;
        textHeight = ext.y;
      }
      var contentWidth = textWidth;
      if (icon != null) {
        contentWidth += icon.getLogicalWidth().round();
        if (label.isNotEmpty) contentWidth += dc.fromDIP( _msoTabIconGap );
      }
      final available = tab.rect.width - dc.fromDIP( 2 * _msoTabContentMargin );
      var x = tab.rect.x + (tab.rect.width - min( contentWidth, available )) ~/ 2;
      final height = bottom + 1 - top;

      if (icon != null) {
        dc.drawBitmap( icon, x, top + (height - icon.getLogicalHeight().round()) ~/ 2 );
        x += icon.getLogicalWidth().round() + dc.fromDIP( _msoTabIconGap );
      }
      if (label.isNotEmpty) {
        final colour = tab.highlight ? _tabHighlightColour
            : (tab.active ? _tabActiveLabelColour : _tabLabelColour);
        dc.setTextForeground( colour );
        dc.setBackgroundMode( wxBRUSHSTYLE_TRANSPARENT );
        final y = top + (height - textHeight) ~/ 2;
        final space = _msoRight( tab.rect ) - x - dc.fromDIP( _msoTabContentMargin );
        dc.drawText( space < textWidth ? _msoFitLabel( dc, label, space, _WxRibbonShorten.truncate ) : label, x, y );
      }
    } finally {
      saved.restore();
    }
  }

  /// In touch mode, the top border of the page card is left out under the
  /// active tab, so that tab and page form one shape.
  void _openCardUnderActiveTab( WxDC dc, WxWindow wnd ) {
    if (wnd is! WxRibbonPage) return;
    final bar = wnd.getParent();
    if (bar is! WxRibbonBar) return;
    final current = bar._currentPage;
    if (current < 0 || current >= bar._pages.length) return;
    final info = bar._pages[current];
    if (info.page != wnd) return;
    final border = _msoBorderWidth( dc );
    final x = info.rect.x - wnd.getPosition().x + border;
    final width = info.rect.width - 2 * border;
    if (width > 0) {
      _msoFillRect( dc, WxRect( x, 0, width, border ), _pageBackgroundColour );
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

    final x = rect.x + rect.width ~/ 2 - (_msoBorderWidth( dc ) - 1) ~/ 2;
    _msoDrawVertLine( dc, x, rect.y + rect.height ~/ 4, rect.y + (rect.height * 3) ~/ 4,
        _msoBlend( _tabCtrlBackgroundBrush.getColour(), _tabSeparatorColour, visibility ) );
  }

  // ------------------------------ Page ----------------------------------

  @override
  void drawPageBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    _msoFillRect( dc, rect, _tabCtrlBackgroundBrush.getColour() );

    _WxRibbonMsoPainter( dc, _highlightBorderColour ).roundedRect(
        _getPageCardRect( dc, rect ), dc.fromDIP( _msoPageCardRadius ).toDouble(),
        _pageBackgroundColour, _pageBorderPen.getColour() );

    if (_msoTouch()) {
      _openCardUnderActiveTab( dc, wnd );
    }
  }

  /// The rectangle of the "card" that represents the page
  WxRect _getPageCardRect( WxReadOnlyDC dc, WxRect pageRect ) {
    final inset = dc.fromDIP( _msoPageCardInset );
    return WxRect( pageRect.x + inset, pageRect.y,
        pageRect.width - 2 * inset, pageRect.height - inset );
  }

  @override
  WxRect getPageBackgroundRedrawArea( WxReadOnlyDC dc, WxRibbonPage wnd,
      WxSize pageOldSize, WxSize pageNewSize ) {
    // If only the width or the height changes, only the part at the
    // right or bottom edge of the card changes, including its rounded corners.
    final band = dc.fromDIP( _msoPageCardInset ) + dc.fromDIP( _msoPageCardRadius ) + 1;
    if (pageOldSize.height == pageNewSize.height) {
      final x = max( 0, min( pageOldSize.width, pageNewSize.width ) - band );
      return WxRect( x, 0, pageNewSize.width - x, pageNewSize.height );
    }
    if (pageOldSize.width == pageNewSize.width) {
      final y = max( 0, min( pageOldSize.height, pageNewSize.height ) - band );
      return WxRect( 0, y, pageNewSize.width, pageNewSize.height - y );
    }

    return WxRect( 0, 0, pageNewSize.width, pageNewSize.height );
  }

  /// Draws the part of the page background, including the border of the card,
  /// that lies under the window (C++: FillPageBackground)
  void _fillPageBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    // Find the page the window lies in, and its offset in it.
    WxRibbonPage? page;
    var ox = 0, oy = 0;
    for (WxWindow? win = wnd; win != null; win = win.getParent()) {
      if (win is WxRibbonPage) {
        page = win;
        break;
      }
      final pos = win.getPosition();
      ox += pos.x;
      oy += pos.y;
    }

    if (page == null) {
      // This happens with expanded panels in the popup.
      _msoFillRect( dc, rect, _pageBackgroundColour );
      return;
    }

    // Normally the part under the window only shows the colour of the card, but
    // windows can extend beyond the card, for example panels that are taller
    // than the page.
    final size = page.getSize();
    var pageRect = page.adjustRectToIncludeScrollButtons( WxRect( 0, 0, size.width, size.height ) );
    pageRect = _msoOffset( pageRect, -ox, -oy );

    // Most windows lie completely within the card and only need its colour,
    // then the whole page does not have to be drawn. This is only necessary for
    // windows at the edge of the card or beyond it or on one of its
    // rounded corners (with one pixel of margin for anti-aliasing).
    final card = _getPageCardRect( dc, pageRect );
    final interior = _msoDeflate( card, _msoBorderWidth( dc ) );
    if (_msoContainsRect( interior, rect )) {
      final corner = dc.fromDIP( _msoPageCardRadius ) + 1;
      final right = _msoRight( card ) - corner + 1;
      final bottom = _msoBottom( card ) - corner + 1;
      if (!_msoIntersects( rect, WxRect( card.x, card.y, corner, corner ) ) &&
          !_msoIntersects( rect, WxRect( right, card.y, corner, corner ) ) &&
          !_msoIntersects( rect, WxRect( card.x, bottom, corner, corner ) ) &&
          !_msoIntersects( rect, WxRect( right, bottom, corner, corner ) )) {
        _msoFillRect( dc, rect, _pageBackgroundColour );
        return;
      }
    }

    WxRibbonFlatArtProvider._withClip( dc, rect, () {
      drawPageBackground( dc, page!, pageRect );
    } );
  }

  @override
  void drawScrollButton( WxDC dc, WxWindow wnd, WxRect rect, int style ) {
    final forTabs = (style & WxRibbonScrollButtonStyle.forMask) == WxRibbonScrollButtonStyle.forTabs;

    _msoFillRect( dc, rect,
        forTabs ? _tabCtrlBackgroundBrush.getColour() : _pageBackgroundColour );

    WxColour? background;
    if ((style & WxRibbonScrollButtonStyle.active) != 0) {
      background = _buttonBarActiveBackgroundColour;
    } else if ((style & WxRibbonScrollButtonStyle.hovered) != 0) {
      background = forTabs ? _tabHoverBackgroundColour : _buttonBarHoverBackgroundColour;
    }

    final painter = _WxRibbonMsoPainter( dc, _highlightBorderColour );
    if (forTabs) {
      if (background != null) {
        final bg = _msoDeflate( rect, dc.fromDIP( _msoScrollButtonInset ),
            dc.fromDIP( _msoScrollButtonTabVertInset ) );
        painter.highlight( bg, dc.fromDIP( _msoCornerRadius ).toDouble(), background );
      }
    } else {
      final bg = _msoDeflate( rect, dc.fromDIP( _msoScrollButtonInset ) );
      painter.roundedRect( bg, dc.fromDIP( _msoCornerRadius ).toDouble(),
          background ?? _pageBackgroundColour, _pageBorderPen.getColour() );
    }

    _WxRibbonGlyph glyph;
    switch (style & WxRibbonScrollButtonStyle.directionMask) {
      case WxRibbonScrollButtonStyle.left:
        glyph = _WxRibbonGlyph.chevronLeft;
        break;
      case WxRibbonScrollButtonStyle.right:
        glyph = _WxRibbonGlyph.chevronRight;
        break;
      case WxRibbonScrollButtonStyle.up:
        glyph = _WxRibbonGlyph.chevronUp;
        break;
      default:
        glyph = _WxRibbonGlyph.chevronDown;
        break;
    }

    _drawGlyph( dc, glyph, rect.x + rect.width / 2.0, rect.y + rect.height / 2.0,
        dc.fromDIP( _msoGlyphSize ).toDouble(), _tabLabelColour );
  }

  @override
  WxSize getScrollButtonMinimumSize( WxReadOnlyDC dc, WxWindow wnd, int style ) {
    _updateDPIScale( dc, wnd );

    final s = dc.fromDIP( _msoScrollButtonSize );
    return WxSize( s, s );
  }

  // ------------------------------ Panels ---------------------------------

  ({WxSize size, WxPoint offset}) _getPanelDecorationSize( WxReadOnlyDC dc ) {
    final labelHeight = _msoLineHeight( dc, _panelLabelFont );

    final horz = dc.fromDIP( _msoPanelHorzPadding );
    final top = dc.fromDIP( _msoPanelTopPadding );
    final bottom = dc.fromDIP( _msoPanelLabelGap ) + labelHeight +
        dc.fromDIP( _msoPanelBottomPadding );

    // 1 pixel of panel padding on both sides of the major axis (see
    // _removePanelPadding) and the separator line
    final extra = 2 * _msoPanelPaddingPixels + _msoBorderWidth( dc );
    var width = 2 * horz;
    var height = top + bottom;
    var ox = horz;
    var oy = top;
    if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
      height += extra;
      oy += _msoPanelPaddingPixels;
    } else {
      width += extra;
      ox += _msoPanelPaddingPixels;
    }

    return (size: WxSize( width, height ), offset: WxPoint( ox, oy ));
  }

  @override
  ({WxSize size, WxPoint clientOffset}) getPanelSize(
      WxReadOnlyDC dc, WxRibbonPanel wnd, WxSize clientSize ) {
    _updateDPIScale( dc, wnd );

    final d = _getPanelDecorationSize( dc );
    return (
      size: WxSize( clientSize.width + d.size.width, clientSize.height + d.size.height ),
      clientOffset: d.offset,
    );
  }

  @override
  ({WxSize size, WxPoint clientOffset}) getPanelClientSize(
      WxReadOnlyDC dc, WxRibbonPanel wnd, WxSize size ) {
    _updateDPIScale( dc, wnd );

    final d = _getPanelDecorationSize( dc );
    return (
      size: WxSize( max( 0, size.width - d.size.width ), max( 0, size.height - d.size.height ) ),
      clientOffset: d.offset,
    );
  }

  /// The rectangles of the label and the extension button of a panel
  ({WxRect label, WxRect ext, bool hasSeparator}) _getPanelLabelLayout(
      WxReadOnlyDC dc, WxRibbonPanel wnd, WxRect rect ) {
    var trueRect = _removePanelPadding( rect );

    final separator = wnd.getExpandedDummy() == null && !_msoIsLastPanel( wnd );

    // Room for the separator line (always reserved for consistency)
    if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
      trueRect = WxRect( trueRect.x, trueRect.y, trueRect.width,
          trueRect.height - _msoBorderWidth( dc ) );
    } else {
      trueRect = WxRect( trueRect.x, trueRect.y,
          trueRect.width - _msoBorderWidth( dc ), trueRect.height );
    }

    final labelHeight = _msoLineHeight( dc, _panelLabelFont );
    final horz = dc.fromDIP( _msoPanelHorzPadding );

    var label = WxRect( trueRect.x + horz,
        _msoBottom( trueRect ) - dc.fromDIP( _msoPanelBottomPadding ) - labelHeight + 1,
        trueRect.width - 2 * horz, labelHeight );

    var ext = WxRect( 0, 0, 0, 0 );
    if (wnd.hasExtButton()) {
      final size = max( dc.fromDIP( _msoPanelExtButtonSize ), labelHeight );
      ext = WxRect( _msoRight( label ) - size + 1 + horz ~/ 2,
          label.y + (labelHeight - size) ~/ 2, size, size );

      // The label stays centred if room is reserved on both sides.
      label = _msoDeflate( label, size, 0 );
    }

    return (label: label, ext: ext, hasSeparator: separator);
  }

  @override
  WxRect getPanelExtButtonArea( WxReadOnlyDC dc, WxRibbonPanel wnd, WxRect rect ) =>
      _getPanelLabelLayout( dc, wnd, rect ).ext;

  @override
  void drawPanelBackground( WxDC dc, WxRibbonPanel wnd, WxRect rect ) {
    _fillPageBackground( dc, wnd, rect );

    final painter = _WxRibbonMsoPainter( dc, _highlightBorderColour );
    if (wnd.getExpandedDummy() != null) {
      // An expanded panel is in its own popup and gets a border.
      painter.roundedRect( rect, 0, null, _pageBorderPen.getColour() );
    }

    final saved = _WxRibbonDcTextState( dc );
    try {
      // Choose the font of the label before the layout that measures the label with it
      dc.setFont( _wxControlFont( _panelLabelFont ) );

      final layout = _getPanelLabelLayout( dc, wnd, rect );

      // The controls in a disabled panel draw themselves as
      // disabled, but its label and the extension button have to be
      // drawn like that here.
      final enabled = wnd.isEnabled();

      // Label
      dc.setTextForeground( !enabled
          ? _buttonBarLabelDisabledColour
          : wnd.isHovered() ? _panelHoverLabelColour : _panelLabelColour );
      dc.setBackgroundMode( wxBRUSHSTYLE_TRANSPARENT );
      final label = _msoFitLabel( dc, wnd.getLabel(), layout.label.width );
      if (label.isNotEmpty) {
        final ext = dc.getTextExtent( label );
        dc.drawText( label,
            layout.label.x + (layout.label.width - ext.x) ~/ 2,
            layout.label.y + (layout.label.height - ext.y) ~/ 2 );
      }

      // Extension button ("dialog launcher")
      final extRect = layout.ext;
      if (!_msoIsEmptyRect( extRect )) {
        final hovered = enabled && wnd.isExtButtonHovered();

        if (hovered) {
          painter.highlight( extRect, dc.fromDIP( _msoSmallCornerRadius ).toDouble(),
              _panelHoverButtonBackgroundBrush.getColour() );
        }

        _drawGlyph( dc, _WxRibbonGlyph.launcher,
            extRect.x + extRect.width / 2.0, extRect.y + extRect.height / 2.0,
            dc.fromDIP( _msoGlyphSize ).toDouble(),
            !enabled ? _galleryButtonDisabledFaceColour
                : hovered ? _panelButtonHoverFaceColour : _panelButtonFaceColour );
      }

      // Separator line between this and the next panel
      if (layout.hasSeparator) {
        _msoDrawPanelSeparator( dc, _removePanelPadding( rect ),
            (_flags & WxRibbonBarOption.flowVertical) != 0, _panelBorderPen.getColour() );
      }
    } finally {
      saved.restore();
    }
  }

  @override
  ({WxSize size, WxSize desiredBitmapSize, int expandedPanelDirection})
      getMinimisedPanelMinimumSize( WxReadOnlyDC dc, WxRibbonPanel wnd ) {
    _updateDPIScale( dc, wnd );

    final vertical = (_flags & WxRibbonBarOption.flowVertical) != 0;

    // The room for the icon is 32 DIP high like the icons of collapsed groups
    // in Office. The panel currently does not use this size, but the
    // preferred size of its icon, which is centred in the room.
    final iconSize = dc.fromDIP( _msoMinimisedPanelIconSize );

    final labelSize = _msoTextSize( dc, wnd.getLabel(), _buttonBarLabelFont );
    final lineHeight = _msoLineHeight( dc, _buttonBarLabelFont );
    final pad = dc.fromDIP( _msoMinimisedPanelPadding );

    WxSize size;
    if (vertical) {
      // Icon, label and chevron in one row
      size = WxSize( iconSize + labelSize.width + dc.fromDIP( _msoChevronExtraWidth ) + 3 * pad,
          iconSize + 2 * pad );
    } else {
      // Icon, label and chevron in one column
      size = WxSize(
          max( iconSize, labelSize.width ) + 2 * pad +
              2 * _msoPanelPaddingPixels + _msoBorderWidth( dc ),
          iconSize + 2 * lineHeight + 3 * pad );
    }

    return (
      size: size,
      desiredBitmapSize: WxSize( iconSize, iconSize ),
      expandedPanelDirection: vertical ? wxEAST : wxSOUTH,
    );
  }

  // greyed icons of disabled minimised panels, by icon bundle
  final Expando<WxBitmapBundle> _disabledIcons = Expando<WxBitmapBundle>();

  @override
  void drawMinimisedPanel( WxDC dc, WxRibbonPanel wnd, WxRect rect, WxBitmap? bitmap ) {
    _fillPageBackground( dc, wnd, rect );

    final trueRect = _removePanelPadding( rect );

    final vertical = (_flags & WxRibbonBarOption.flowVertical) != 0;
    final hasSeparator = !_msoIsLastPanel( wnd );

    var button = trueRect;
    if (vertical) {
      button = WxRect( button.x, button.y, button.width, button.height - _msoBorderWidth( dc ) );
    } else {
      button = WxRect( button.x, button.y, button.width - _msoBorderWidth( dc ), button.height );
    }
    button = _msoDeflate( button, dc.fromDIP( _msoMinimisedPanelHighlightInset ) );

    final enabled = wnd.isEnabled();
    if (enabled && (wnd.getExpandedPanel() != null || wnd.isHovered())) {
      _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight(
          button, dc.fromDIP( _msoCornerRadius ).toDouble(),
          wnd.getExpandedPanel() != null
              ? _panelActiveBackgroundColour
              : _buttonBarHoverBackgroundColour );
    }

    final labelColour = enabled ? _panelMinimisedLabelColour : _buttonBarLabelDisabledColour;

    // Disabled panels show their icon greyed (C++: wxBitmap::MakeDisabled).
    // The greyed bundle is made once per icon bundle.
    var icon = bitmap;
    final iconBundle = wnd.getMinimisedIconBundle();
    if (!enabled && iconBundle != null) {
      icon = (_disabledIcons[iconBundle] ??= iconBundle.makeDisabled()).getBitmapFor( wnd );
    }
    final iconBitmap = _ribbonBitmapReady( dc, icon ) ? icon : null;

    final saved = _WxRibbonDcTextState( dc );
    try {
      dc.setFont( _wxControlFont( _buttonBarLabelFont ) );
      dc.setTextForeground( labelColour );
      dc.setBackgroundMode( wxBRUSHSTYLE_TRANSPARENT );

      // This must match getMinimisedPanelMinimumSize(). All panels use
      // the same room so that their labels stay aligned.
      final icon = dc.fromDIP( _msoMinimisedPanelIconSize );
      final pad = dc.fromDIP( _msoMinimisedPanelContentPadding );
      final lineHeight = _msoLineHeight( dc, _buttonBarLabelFont );

      final glyphSize = dc.fromDIP( _msoSmallGlyphSize ).toDouble();

      if (vertical) {
        final iconX = button.x + pad;
        if (iconBitmap != null) {
          dc.drawBitmap( iconBitmap,
              iconX + (icon - iconBitmap.getLogicalWidth().round()) ~/ 2,
              button.y + (button.height - iconBitmap.getLogicalHeight().round()) ~/ 2 );
        }

        final x = iconX + icon + pad;
        final label = _msoFitLabel( dc, wnd.getLabel(),
            _msoRight( button ) - x - dc.fromDIP( _msoChevronExtraWidth ) );
        final labelSize = dc.getTextExtent( label );
        dc.drawText( label, x, button.y + (button.height - labelSize.y) ~/ 2 );

        _drawGlyph( dc, _WxRibbonGlyph.chevronRight,
            x + labelSize.x + dc.fromDIP( _msoMinimisedPanelChevronGap ) + glyphSize / 4,
            button.y + button.height / 2.0, glyphSize, labelColour );
      } else {
        final iconY = button.y + pad;
        if (iconBitmap != null) {
          dc.drawBitmap( iconBitmap,
              button.x + (button.width - iconBitmap.getLogicalWidth().round()) ~/ 2,
              iconY + (icon - iconBitmap.getLogicalHeight().round()) ~/ 2 );
        }

        final y = iconY + icon + pad;
        final label = _msoFitLabel( dc, wnd.getLabel(), button.width - 2 * pad );
        final labelSize = dc.getTextExtent( label );
        dc.drawText( label, button.x + (button.width - labelSize.x) ~/ 2, y );

        final c = _msoChevronBelowLabel( dc, y + lineHeight, _msoBottom( button ) + 1 - pad, lineHeight );
        _drawGlyph( dc, _WxRibbonGlyph.chevronDown,
            button.x + button.width / 2.0, c.y, c.size, labelColour );
      }
    } finally {
      saved.restore();
    }

    if (hasSeparator) {
      _msoDrawPanelSeparator( dc, trueRect, vertical, _panelBorderPen.getColour() );
    }
  }

  // ------------------------------ Galleries ------------------------------

  @override
  void drawGalleryBackground( WxDC dc, WxRibbonGallery wnd, WxRect rect ) {
    _fillPageBackground( dc, wnd, rect );

    final radius = dc.fromDIP( _msoCornerRadius ).toDouble();
    _WxRibbonMsoPainter( dc, _highlightBorderColour ).roundedRect(
        rect, radius, _pageBackgroundColour, _galleryBorderPen.getColour() );

    // The same rectangles for the buttons as the gallery uses for hit testing
    final vertical = (_flags & WxRibbonBarOption.flowVertical) != 0;
    final rects = _msoGalleryButtonRects( dc, vertical, WxSize( rect.width, rect.height ) );
    final upBtn = _msoOffset( rects.up, rect.x, rect.y );
    final downBtn = _msoOffset( rects.down, rect.x, rect.y );
    final extBtn = _msoOffset( rects.extension, rect.x, rect.y );

    // The column with the buttons only has rounded corners on the outside. Therefore the
    // rounded rectangle is drawn beyond it and clipped.
    final r = radius.round();
    WxRect buttons, buttonsOutline;
    if (vertical) {
      buttons = WxRect( rect.x, upBtn.y, rect.width, _msoBottom( rect ) - upBtn.y + 1 );
      buttonsOutline = WxRect( buttons.x, buttons.y - r, buttons.width, buttons.height + r );
    } else {
      buttons = WxRect( upBtn.x, rect.y, _msoRight( rect ) - upBtn.x + 1, rect.height );
      buttonsOutline = WxRect( buttons.x - r, buttons.y, buttons.width + r, buttons.height );
    }

    WxRibbonFlatArtProvider._withClip( dc, buttons, () {
      _WxRibbonMsoPainter( dc, _highlightBorderColour ).roundedRect(
          buttonsOutline, radius, null, _galleryItemBorderPen.getColour() );
    } );

    // A thin line separates the items from the buttons (the clipped outline
    // above has no edge on that side)
    if (vertical) {
      _msoDrawHorzLine( dc, rect.x, _msoRight( rect ) + 1, buttons.y,
          _galleryItemBorderPen.getColour() );
    } else {
      _msoDrawVertLine( dc, buttons.x, rect.y, _msoBottom( rect ) + 1,
          _galleryItemBorderPen.getColour() );
    }

    _drawGalleryGlyphButton( dc, upBtn, wnd.getUpButtonState(),
        vertical ? _WxRibbonGlyph.chevronLeft : _WxRibbonGlyph.chevronUp );
    _drawGalleryGlyphButton( dc, downBtn, wnd.getDownButtonState(),
        vertical ? _WxRibbonGlyph.chevronRight : _WxRibbonGlyph.chevronDown );
    _drawGalleryGlyphButton( dc, extBtn, wnd.getExtensionButtonState(),
        _WxRibbonGlyph.more );
  }

  @override
  WxSize getGallerySize( WxReadOnlyDC dc, WxRibbonGallery wnd, WxSize clientSize ) {
    _updateDPIScale( dc, wnd );

    // Padding on all sides so that the items stay inside the rounded border,
    // and the column with the buttons
    final pad = dc.fromDIP( _msoGalleryPadding );
    var w = clientSize.width + 2 * pad;
    var h = clientSize.height + 2 * pad;
    if ((_flags & WxRibbonBarOption.flowVertical) != 0) {
      h += dc.fromDIP( _msoGalleryButtonWidth );
    } else {
      w += dc.fromDIP( _msoGalleryButtonWidth );
    }
    return WxSize( w, h );
  }

  @override
  ({WxSize size, WxPoint clientOffset, WxRect scrollUpButton,
    WxRect scrollDownButton, WxRect extensionButton})
      getGalleryClientSize( WxReadOnlyDC dc, WxRibbonGallery wnd, WxSize size ) {
    _updateDPIScale( dc, wnd );

    final rects = _msoGalleryButtonRects(
        dc, (_flags & WxRibbonBarOption.flowVertical) != 0, size );

    final pad = dc.fromDIP( _msoGalleryPadding );
    return (
      size: WxSize( max( 0, rects.size.width - 2 * pad ), max( 0, rects.size.height - 2 * pad ) ),
      clientOffset: WxPoint( pad, pad ),
      scrollUpButton: rects.up,
      scrollDownButton: rects.down,
      extensionButton: rects.extension,
    );
  }

  void _drawGalleryGlyphButton( WxDC dc, WxRect rect,
      WxRibbonGalleryButtonState state, _WxRibbonGlyph glyph ) {
    WxColour? background;
    WxColour face;
    switch (state) {
      case WxRibbonGalleryButtonState.normal:
        face = _galleryButtonFaceColour;
        break;
      case WxRibbonGalleryButtonState.hovered:
        background = _galleryButtonHoverBackgroundColour;
        face = _galleryButtonHoverFaceColour;
        break;
      case WxRibbonGalleryButtonState.active:
        background = _galleryButtonActiveBackgroundColour;
        face = _galleryButtonActiveFaceColour;
        break;
      case WxRibbonGalleryButtonState.disabled:
        face = _galleryButtonDisabledFaceColour;
        break;
    }

    rect = _msoDeflate( rect, dc.fromDIP( _msoGalleryButtonInset ) );

    if (background != null) {
      _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight(
          rect, dc.fromDIP( _msoSmallCornerRadius ).toDouble(), background );
    }

    // The glyphs only take up the middle half of their square. They become
    // smaller if the button does not have enough room for them.
    final size = min(
        _msoTouch()
            ? dc.fromDIP( _msoGlyphSize + _msoGlyphSize ~/ 2 ).toDouble()   // larger for fingers
            : glyph == _WxRibbonGlyph.more
            ? dc.fromDIP( _msoGlyphSize ).toDouble()
            : dc.fromDIP( _msoSmallGlyphSize ).toDouble(),
        2.0 * (min( rect.width, rect.height ) - 2) );

    _drawGlyph( dc, glyph, rect.x + rect.width / 2.0, rect.y + rect.height / 2.0, size, face );
  }

  @override
  void drawGalleryItemBackground( WxDC dc, WxRibbonGallery wnd, WxRect rect,
      WxRibbonGalleryItem item ) {
    final selected = identical( wnd.getActiveItem(), item ) ||
        identical( wnd.getSelection(), item );
    final enabled = wnd.isEnabled();
    final hovered = enabled && identical( wnd.getHoveredItem(), item );
    if (!selected && !hovered) {
      return;
    }

    // As in Office the items are marked with a thick inner border that
    // is outlined for the selected item. The border must fit into the padding of the
    // bitmap so that it does not cover the bitmap of the item.
    final painter = _WxRibbonMsoPainter( dc, _highlightBorderColour );
    final frame = selected && hovered
        ? _galleryButtonActiveBackgroundColour
        : _galleryButtonHoverBackgroundColour;
    if (selected) {
      painter.roundedRect( rect, 0, frame,
          enabled ? _galleryItemBorderPen.getColour() : _galleryButtonDisabledFaceColour );
    } else {
      painter.highlight( rect, 0, frame );
    }

    final padding = min(
        min( getMetric( WxRibbonArt.galleryBitmapPaddingLeftSize ),
            getMetric( WxRibbonArt.galleryBitmapPaddingRightSize ) ),
        min( getMetric( WxRibbonArt.galleryBitmapPaddingTopSize ),
            getMetric( WxRibbonArt.galleryBitmapPaddingBottomSize ) ) );
    final inside = _msoDeflate( rect,
        max( 1, min( dc.fromDIP( _msoGalleryItemFrameWidth ), padding ) ) );
    painter.roundedRect( inside, 0, _pageBackgroundColour );
  }

  // ------------------------------ Button bars ----------------------------

  @override
  void drawButtonBarBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    _fillPageBackground( dc, wnd, rect );
  }

  @override
  ({WxSize buttonSize, WxRect normalRegion, WxRect dropdownRegion})?
      getButtonBarButtonSize( WxReadOnlyDC dc, WxWindow wnd, int kind, int size,
          String label, int textMinWidth, WxSize bitmapSizeLarge, WxSize bitmapSizeSmall ) {
    _updateDPIScale( dc, wnd );

    final dropWidth = dc.fromDIP( _msoDropdownWidth );
    final pad = dc.fromDIP( _msoSmallButtonPadding );
    final empty = WxRect( 0, 0, 0, 0 );

    WxSize buttonSize;
    WxRect normalRegion, dropdownRegion;

    switch (size & WxRibbonButtonBarButtonState.sizeMask) {
      case WxRibbonButtonBarButtonState.small:
      case WxRibbonButtonBarButtonState.medium:
        {
          // Small bitmap, possibly with the label to the right of it
          var mainWidth = bitmapSizeSmall.width + 2 * pad;
          final mainHeight = bitmapSizeSmall.height + 2 * pad;
          if ((size & WxRibbonButtonBarButtonState.sizeMask) ==
              WxRibbonButtonBarButtonState.medium) {
            var textSize = _msoTextSize( dc, label, _buttonBarLabelFont ).width;
            if (textSize < textMinWidth) {
              textSize = textMinWidth;
            }
            mainWidth += textSize + pad;
          }
          final main = WxSize( mainWidth, mainHeight );

          switch (kind) {
            case WxRibbonButtonKind.dropdown:
              buttonSize = WxSize( main.width + dropWidth, main.height );
              normalRegion = empty;
              dropdownRegion = WxRect( 0, 0, buttonSize.width, buttonSize.height );
              break;
            case WxRibbonButtonKind.hybrid:
              buttonSize = WxSize( main.width + dropWidth, main.height );
              normalRegion = WxRect( 0, 0, main.width, main.height );
              dropdownRegion = WxRect( main.width, 0, dropWidth, main.height );
              break;
            default:   // normal, toggle
              buttonSize = main;
              normalRegion = WxRect( 0, 0, main.width, main.height );
              dropdownRegion = empty;
              break;
          }
        }
        break;

      default:
        {
          // Large bitmap with the label below (possibly split over 2 lines)
          final bestWidth = getButtonBarButtonTextWidth( dc, label, kind, size );

          final width = max( bitmapSizeLarge.width, max( bestWidth, textMinWidth ) ) +
              2 * dc.fromDIP( _msoLargeButtonSidePadding );
          final topHeight = dc.fromDIP( _msoLargeButtonTopPadding ) +
              bitmapSizeLarge.height + dc.fromDIP( _msoLargeButtonIconGap );

          buttonSize = WxSize( width,
              topHeight + _msoLargeButtonLabelAreaHeight( dc, _buttonBarLabelFont ) );

          switch (kind) {
            case WxRibbonButtonKind.dropdown:
              normalRegion = empty;
              dropdownRegion = WxRect( 0, 0, buttonSize.width, buttonSize.height );
              break;
            case WxRibbonButtonKind.hybrid:
              normalRegion = WxRect( 0, 0, width, topHeight );
              dropdownRegion = WxRect( 0, topHeight, width, buttonSize.height - topHeight );
              break;
            default:   // normal, toggle
              normalRegion = WxRect( 0, 0, buttonSize.width, buttonSize.height );
              dropdownRegion = empty;
              break;
          }
        }
        break;
    }

    final result = (buttonSize: buttonSize, normalRegion: normalRegion, dropdownRegion: dropdownRegion);
    if (!_msoTouch()) return result;
    return _ribbonTouchButton( result, dc.fromDIP( _msoTouchTarget ),
        (size & WxRibbonButtonBarButtonState.sizeMask) != WxRibbonButtonBarButtonState.medium );
  }

  @override
  int getButtonBarButtonTextWidth( WxReadOnlyDC dc, String label, int kind, int size ) {
    int textWidth( String text ) => _msoTextSize( dc, text, _buttonBarLabelFont ).width;

    switch (size & WxRibbonButtonBarButtonState.sizeMask) {
      case WxRibbonButtonBarButtonState.large:
        {
          var bestWidth = textWidth( label );
          final lastLineExtraWidth =
              kind == WxRibbonButtonKind.normal || kind == WxRibbonButtonKind.toggle
                  ? 0
                  : dc.fromDIP( _msoChevronExtraWidth );
          for (int i = 0; i < label.length; ++i) {
            if (_ribbonCanLabelBreakAtPosition( label, i )) {
              final width = max( textWidth( label.substring( 0, i ) ),
                  textWidth( label.substring( i + 1 ) ) + lastLineExtraWidth );
              if (width < bestWidth) {
                bestWidth = width;
              }
            }
          }
          return bestWidth;
        }

      case WxRibbonButtonBarButtonState.medium:
        return textWidth( label );
    }

    return 0;
  }

  @override
  void drawButtonBarButton( WxDC dc, WxWindow wnd, WxRect rect, int kind, int state,
      String label, WxBitmap? bitmapLarge, WxBitmap? bitmapSmall ) {
    if (kind == WxRibbonButtonKind.toggle) {
      kind = WxRibbonButtonKind.normal;
    }

    // Disabled buttons do not react to the mouse and are not highlighted.
    final disabled = (state & WxRibbonButtonBarButtonState.disabled) != 0;
    final toggled = (state & WxRibbonButtonBarButtonState.toggled) != 0;
    final hovered = !disabled && (state & WxRibbonButtonBarButtonState.hoverMask) != 0;
    final active = !disabled && (state & WxRibbonButtonBarButtonState.activeMask) != 0;
    final radius = dc.fromDIP( _msoCornerRadius ).toDouble();

    if (toggled) {
      var background = _buttonBarActiveBackgroundTopColour;
      if (active) {
        background = _buttonBarActiveBackgroundColour;
      } else if (hovered) {
        background = _msoBlend( background, _buttonBarActiveBackgroundColour, _msoMixHalfway );
      }

      _WxRibbonMsoPainter( dc, _highlightBorderColour ).roundedRect(
          rect, radius, background, _buttonBarActiveBorderPen.getColour() );
    } else if (hovered || active) {
      final highlight = active ? _buttonBarActiveBackgroundColour : _buttonBarHoverBackgroundColour;

      if (kind == WxRibbonButtonKind.hybrid) {
        // Determine the part under the mouse
        var normalPart = rect;
        var dropdownPart = rect;
        final large = (state & WxRibbonButtonBarButtonState.sizeMask) ==
            WxRibbonButtonBarButtonState.large;
        if (large) {
          // The normal part lies above the label area, as in getButtonBarButtonSize()
          final h = rect.height - _msoLargeButtonLabelAreaHeight( dc, _buttonBarLabelFont );
          normalPart = WxRect( rect.x, rect.y, rect.width, h );
          dropdownPart = WxRect( rect.x, rect.y + h, rect.width, rect.height - h );
        } else {
          final w = rect.width - dc.fromDIP( _msoDropdownWidth );
          normalPart = WxRect( rect.x, rect.y, w, rect.height );
          dropdownPart = WxRect( rect.x + w, rect.y, rect.width - w, rect.height );
        }

        final normalHighlighted = (state & (WxRibbonButtonBarButtonState.normalHovered |
            WxRibbonButtonBarButtonState.normalActive)) != 0;

        _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight( rect, radius,
            _msoBlend( _pageBackgroundColour, _buttonBarHoverBackgroundColour, _msoMixHalfway ) );
        WxRibbonFlatArtProvider._withClip( dc, normalHighlighted ? normalPart : dropdownPart, () {
          _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight( rect, radius, highlight );
        } );

        final line = _buttonBarHoverBorderPen.getColour();
        final inset = dc.fromDIP( _msoSplitLineInset );
        if (large) {
          _msoDrawHorzLine( dc, rect.x + inset, _msoRight( rect ) - inset + 1,
              dropdownPart.y, line );
        } else {
          _msoDrawVertLine( dc, dropdownPart.x, rect.y + inset,
              _msoBottom( rect ) - inset + 1, line );
        }
      } else {
        _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight( rect, radius, highlight );
      }
    }

    _drawButtonBarButtonContent( dc, rect, kind, state, label, bitmapLarge, bitmapSmall );
  }

  void _drawButtonBarButtonContent( WxDC dc, WxRect rect, int kind, int state,
      String label, WxBitmap? bitmapLarge, WxBitmap? bitmapSmall ) {
    final colour = _getButtonBarLabelColour( state );
    final hasArrow = kind != WxRibbonButtonKind.normal;

    final saved = _WxRibbonDcTextState( dc );
    try {
      dc.setFont( _wxControlFont( _buttonBarLabelFont ) );
      dc.setTextForeground( colour );
      dc.setBackgroundMode( wxBRUSHSTYLE_TRANSPARENT );

      // The chevron is drawn at the end after the whole text.
      double chevronX = 0, chevronY = 0;
      var chevronSize = dc.fromDIP( _msoSmallGlyphSize ).toDouble();
      var drawChevron = false;

      if ((state & WxRibbonButtonBarButtonState.sizeMask) ==
          WxRibbonButtonBarButtonState.large) {
        final top = rect.y + dc.fromDIP( _msoLargeButtonTopPadding );
        var iconHeight = 0;
        if (_ribbonBitmapReady( dc, bitmapLarge )) {
          dc.drawBitmap( bitmapLarge!,
              rect.x + (rect.width - bitmapLarge.getLogicalWidth().round()) ~/ 2, top );
          iconHeight = bitmapLarge.getLogicalHeight().round();
        }

        var ypos = top + iconHeight + dc.fromDIP( _msoLargeButtonIconGap );
        final avail = rect.width - 2 * dc.fromDIP( _msoLargeButtonSidePadding );
        final labelHeight = _msoLineHeight( dc, _buttonBarLabelFont );

        // the bottom of the room for a chevron in its own line
        final chevronAreaBottom = _msoBottom( rect ) + 1 - dc.fromDIP( _msoLargeButtonTopPadding );

        var ext = dc.getTextExtent( label );
        if (ext.x <= avail) {
          dc.drawText( label, rect.x + (rect.width - ext.x) ~/ 2, ypos );
          if (hasArrow) {
            // Chevron in its own line below the label
            final c = _msoChevronBelowLabel( dc, ypos + labelHeight, chevronAreaBottom, labelHeight );
            chevronX = rect.x + rect.width / 2.0;
            chevronY = c.y;
            chevronSize = c.size;
            drawChevron = true;
          }
        } else {
          // Find the last position at which the label can be wrapped
          // so that the first line fits.
          var drawn = false;
          for (int breaki = label.length; breaki > 0;) {
            --breaki;
            if (!_ribbonCanLabelBreakAtPosition( label, breaki )) {
              continue;
            }

            final labelTop = label.substring( 0, breaki );
            ext = dc.getTextExtent( labelTop );
            if (ext.x > avail) {
              continue;
            }

            dc.drawText( labelTop, rect.x + (rect.width - ext.x) ~/ 2, ypos );
            ypos += labelHeight;

            final arrowWidth = hasArrow ? dc.fromDIP( _msoChevronExtraWidth ) : 0;
            final labelBottom = _msoFitLabel( dc, label.substring( breaki + 1 ), avail - arrowWidth );
            ext = dc.getTextExtent( labelBottom );
            final lineWidth = ext.x + arrowWidth;

            final x = rect.x + (rect.width - lineWidth) ~/ 2;
            dc.drawText( labelBottom, x, ypos );
            if (hasArrow) {
              chevronX = x + lineWidth - dc.fromDIP( _msoChevronExtraWidth ) / 2.0 +
                  dc.fromDIP( _msoLargeButtonChevronHorzOffset );
              chevronY = ypos + ext.y / 2.0 + dc.fromDIP( _msoLargeButtonChevronVertOffset );
              drawChevron = true;
            }

            drawn = true;
            break;
          }

          if (!drawn) {
            // The label cannot be wrapped so that the first line fits:
            // show as much as fits into one line.
            final fitted = _msoFitLabel( dc, label, avail );
            ext = dc.getTextExtent( fitted );
            dc.drawText( fitted, rect.x + (rect.width - ext.x) ~/ 2, ypos );
            if (hasArrow) {
              final c = _msoChevronBelowLabel( dc, ypos + labelHeight, chevronAreaBottom, labelHeight );
              chevronX = rect.x + rect.width / 2.0;
              chevronY = c.y;
              chevronSize = c.size;
              drawChevron = true;
            }
          }
        }
      } else {
        final pad = dc.fromDIP( _msoSmallButtonPadding );
        var availWidth = rect.width;
        if (hasArrow) {
          availWidth -= dc.fromDIP( _msoDropdownWidth );
          chevronX = _msoRight( rect ) + 1 - dc.fromDIP( _msoDropdownWidth ) / 2.0;
          chevronY = rect.y + rect.height / 2.0;
          drawChevron = true;
        }

        final small = _ribbonBitmapReady( dc, bitmapSmall ) ? bitmapSmall : null;
        final smallWidth = small?.getLogicalWidth().round() ?? 0;
        final smallHeight = small?.getLogicalHeight().round() ?? 0;

        if ((state & WxRibbonButtonBarButtonState.sizeMask) ==
            WxRibbonButtonBarButtonState.medium) {
          var x = rect.x + pad;
          if (small != null) {
            dc.drawBitmap( small, x, rect.y + (rect.height - smallHeight) ~/ 2 );
          }
          x += smallWidth + pad;

          final fitted = _msoFitLabel( dc, label, rect.x + availWidth - pad - x );
          final ext = dc.getTextExtent( fitted );
          dc.drawText( fitted, x, rect.y + (rect.height - ext.y) ~/ 2 );
        } else if (small != null) {
          dc.drawBitmap( small,
              rect.x + (availWidth - smallWidth) ~/ 2,
              rect.y + (rect.height - smallHeight) ~/ 2 );
        }
      }

      if (drawChevron) {
        _drawGlyph( dc, _WxRibbonGlyph.chevronDown, chevronX, chevronY, chevronSize, colour );
      }
    } finally {
      saved.restore();
    }
  }

  // ------------------------------ Toolbars -------------------------------

  @override
  void drawToolBarBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    _fillPageBackground( dc, wnd, rect );
  }

  @override
  void drawToolGroupBackground( WxDC dc, WxWindow wnd, WxRect rect ) {
    // Groups have no border, but are separated from the preceding group in
    // the same row by a vertical line in the middle of the gap.
    // The first group of each row is at the beginning of the row at 0, because
    // WxRibbonToolBar uses no padding, and therefore has no gap before it.
    final separation = getMetric( WxRibbonArt.toolGroupSeparationSize );
    if (rect.x <= separation) {
      return;
    }

    final x = rect.x - (separation + _msoBorderWidth( dc )) ~/ 2;
    final inset = dc.fromDIP( _msoToolGroupSeparatorInset );
    _msoDrawVertLine( dc, x, rect.y + inset, _msoBottom( rect ) - inset + 1,
        _toolbarBorderPen.getColour() );
  }

  @override
  ({WxSize size, WxRect dropdownRegion}) getToolSize( WxReadOnlyDC dc, WxWindow wnd,
      WxSize bitmapSize, int kind, bool isFirst, bool isLast ) {
    _updateDPIScale( dc, wnd );

    final pad = dc.fromDIP( _msoSmallButtonPadding );
    var w = bitmapSize.width + 2 * pad;
    final h = bitmapSize.height + 2 * pad;
    var dropdown = WxRect( 0, 0, 0, 0 );

    if ((kind & WxRibbonButtonKind.dropdown) != 0) {
      final dropWidth = dc.fromDIP( _msoDropdownWidth );
      w += dropWidth;
      if (kind == WxRibbonButtonKind.dropdown) {
        dropdown = WxRect( 0, 0, w, h );
      } else {
        dropdown = WxRect( w - dropWidth, 0, dropWidth, h );
      }
    }

    final result = (size: WxSize( w, h ), dropdownRegion: dropdown);
    return _msoTouch() ? _ribbonTouchTool( result, dc.fromDIP( _msoTouchTarget ) ) : result;
  }

  @override
  void drawTool( WxDC dc, WxWindow wnd, WxRect rect, WxBitmap bitmap, int kind, int state ) {
    // Disabled tools do not react to the mouse and are not highlighted.
    final disabled = (state & WxRibbonToolBarToolState.disabled) != 0;
    final toggled = kind == WxRibbonButtonKind.toggle &&
        (state & WxRibbonToolBarToolState.toggled) != 0;
    final hovered = !disabled && (state & WxRibbonToolBarToolState.hoverMask) != 0;
    final active = !disabled && (state & WxRibbonToolBarToolState.activeMask) != 0;
    final radius = dc.fromDIP( _msoCornerRadius ).toDouble();
    final dropWidth = dc.fromDIP( _msoDropdownWidth );

    final bgRect = _msoDeflate( rect, dc.fromDIP( _msoToolHighlightInset ) );

    if (toggled) {
      var background = _toolBackgroundTopColour;
      if (active) {
        background = _toolActiveBackgroundColour;
      } else if (hovered) {
        background = _msoBlend( background, _toolActiveBackgroundColour, _msoMixHalfway );
      }

      _WxRibbonMsoPainter( dc, _highlightBorderColour ).roundedRect(
          bgRect, radius, background, _buttonBarActiveBorderPen.getColour() );
    } else if (hovered || active) {
      final highlight = active ? _toolActiveBackgroundColour : _toolHoverBackgroundColour;

      if (kind == WxRibbonButtonKind.hybrid) {
        final normalPart = WxRect( bgRect.x, bgRect.y, bgRect.width - dropWidth, bgRect.height );
        final dropdownPart = WxRect( bgRect.x + normalPart.width, bgRect.y, dropWidth, bgRect.height );

        final dropdownHighlighted = (state & (WxRibbonToolBarToolState.dropdownHovered |
            WxRibbonToolBarToolState.dropdownActive)) != 0;

        _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight( bgRect, radius,
            _msoBlend( _pageBackgroundColour, _toolHoverBackgroundColour, _msoMixHalfway ) );
        WxRibbonFlatArtProvider._withClip( dc, dropdownHighlighted ? dropdownPart : normalPart, () {
          _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight( bgRect, radius, highlight );
        } );

        final inset = dc.fromDIP( _msoSplitLineInset );
        _msoDrawVertLine( dc, dropdownPart.x, bgRect.y + inset,
            _msoBottom( bgRect ) - inset + 1, _toolbarBorderPen.getColour() );
      } else {
        _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight( bgRect, radius, highlight );
      }
    }

    var availWidth = rect.width;
    if ((kind & WxRibbonButtonKind.dropdown) != 0) {
      availWidth -= dropWidth;

      _drawGlyph( dc, _WxRibbonGlyph.chevronDown,
          rect.x + availWidth + dropWidth / 2.0, rect.y + rect.height / 2.0,
          dc.fromDIP( _msoSmallGlyphSize ).toDouble(),
          disabled ? _buttonBarLabelDisabledColour : _toolFaceColour );
    }

    dc.drawBitmap( bitmap,
        rect.x + (availWidth - bitmap.getLogicalWidth().round()) ~/ 2,
        rect.y + (rect.height - bitmap.getLogicalHeight().round()) ~/ 2 );
  }

  // ------------------------- Toggle and help button --------------------

  @override
  WxRect getBarToggleButtonArea( WxRect rect ) {
    // If the tabs are not shown, there is no room for the button.
    final size = _barButtonSize();
    if (_tabCtrlHeight < size) {
      return WxRect( 0, 0, 0, 0 );
    }

    final margin = size ~/ 4;
    var x = rect.width - margin - size;
    if ((_flags & WxRibbonBarOption.showHelpButton) != 0) {
      x -= size + margin ~/ 2;
    }

    return WxRect( x, (_tabCtrlHeight - size) ~/ 2, size, size );
  }

  @override
  WxRect getRibbonHelpButtonArea( WxRect rect ) {
    // If the tabs are not shown, there is no room for the button.
    final size = _barButtonSize();
    if (_tabCtrlHeight < size) {
      return WxRect( 0, 0, 0, 0 );
    }

    final margin = size ~/ 4;
    return WxRect( rect.width - margin - size, (_tabCtrlHeight - size) ~/ 2, size, size );
  }

  @override
  void drawToggleButton( WxDC dc, WxRibbonBar wnd, WxRect rect, WxRibbonDisplayMode mode ) {
    if (_msoIsEmptyRect( rect )) {
      return;
    }

    // WxRibbonBar does not reset the clipping region after drawing the tabs,
    // it can still be set to the last tab and must be reset as with the
    // other providers, instead of being combined with the rectangle of the
    // button.
    dc.destroyClippingRegion();
    WxRibbonFlatArtProvider._withClip( dc, rect, () {
      _msoFillRect( dc, rect, _tabCtrlBackgroundBrush.getColour() );

      final hovered = wnd.isToggleButtonHovered();
      if (hovered) {
        _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight(
            rect, dc.fromDIP( _msoCornerRadius ).toDouble(), _ribbonToggleBrush.getColour() );
      }

      _WxRibbonGlyph glyph;
      switch (mode) {
        case WxRibbonDisplayMode.pinned:
          // Collapse the ribbon
          glyph = _WxRibbonGlyph.chevronUp;
          break;
        case WxRibbonDisplayMode.minimized:
          // Expand the ribbon
          glyph = _WxRibbonGlyph.chevronDown;
          break;
        case WxRibbonDisplayMode.expanded:
          // Pin the ribbon
          glyph = _WxRibbonGlyph.pin;
          break;
      }

      _drawGlyph( dc, glyph, rect.x + rect.width / 2.0, rect.y + rect.height / 2.0,
          dc.fromDIP( _msoGlyphSize ).toDouble(),
          hovered ? _pageToggleHoverFaceColour : _pageToggleFaceColour );
    } );
  }

  @override
  void drawHelpButton( WxDC dc, WxRibbonBar wnd, WxRect rect ) {
    if (_msoIsEmptyRect( rect )) {
      return;
    }

    // See comment in drawToggleButton()
    dc.destroyClippingRegion();
    WxRibbonFlatArtProvider._withClip( dc, rect, () {
      _msoFillRect( dc, rect, _tabCtrlBackgroundBrush.getColour() );

      final hovered = wnd.isHelpButtonHovered();
      if (hovered) {
        _WxRibbonMsoPainter( dc, _highlightBorderColour ).highlight(
            rect, dc.fromDIP( _msoCornerRadius ).toDouble(), _ribbonToggleBrush.getColour() );
      }

      _drawGlyph( dc, _WxRibbonGlyph.help, rect.x + rect.width / 2.0, rect.y + rect.height / 2.0,
          dc.fromDIP( _msoGlyphSize ).toDouble(),
          hovered ? _pageToggleHoverFaceColour : _pageToggleFaceColour );
    } );
  }

  // ------------------------------ Key tips -------------------------------

  @override
  bool drawKeyTip( WxDC dc, WxWindow wnd, WxRect rect, String keytip ) {
    if (keytip.isEmpty) {
      return true;
    }

    final area = _msoKeyTipArea( wnd, rect );

    final saved = _WxRibbonDcTextState( dc );
    try {
      // Use the normal font size for the key tips, not the larger one of the tabs
      dc.setFont( _wxControlFont( _buttonBarLabelFont ) );
      final textSize = dc.getTextExtent( keytip );

      // The badges of single narrow characters should not look too thin.
      final badgeHeight = textSize.y + 2 * dc.fromDIP( _msoKeyTipVertPadding );
      final badgeWidth = max( textSize.x + 2 * dc.fromDIP( _msoKeyTipHorzPadding ), badgeHeight );

      // Office places the badges of large controls in the middle of their bottom edge,
      // while for small buttons and tools, which are wide and low, they are centred on
      // the icon on their left side. The badges of the narrow
      // dropdown parts of hybrid buttons and tools with their own key tip are
      // wider than these parts and start slightly after their left edge, so that
      // they do not cover or touch the badge of the main part. Because the badges
      // are drawn in the window that contains the target, they stay in the target if
      // possible and only otherwise go below it, for example for the small
      // extension buttons of the panels.
      final inButtons = wnd is WxRibbonButtonBar || wnd is WxRibbonToolBar;
      int x;
      if (inButtons && area.width >= 2 * area.height) {
        x = area.x + (area.height - badgeWidth) ~/ 2;
      } else if (4 * area.width < 3 * area.height) {
        x = area.x + dc.fromDIP( _msoKeyTipGap );
      } else {
        x = area.x + (area.width - badgeWidth) ~/ 2;
      }

      int y;
      if (badgeHeight <= area.height) {
        y = _msoBottom( area ) + 1 - badgeHeight;
      } else {
        y = _msoBottom( area ) + 1 + dc.fromDIP( _msoKeyTipGap );
      }

      final client = wnd.getClientSize();
      x = max( 0, min( x, client.width - badgeWidth ) );
      y = max( 0, min( y, client.height - badgeHeight ) );

      final badge = WxRect( x, y, badgeWidth, badgeHeight );

      // The inverted colours of the page are readable in all colour schemes.
      _WxRibbonMsoPainter( dc ).roundedRect(
          badge, dc.fromDIP( _msoKeyTipRadius ).toDouble(), _buttonBarLabelColour );

      dc.setBackgroundMode( wxBRUSHSTYLE_TRANSPARENT );
      dc.setTextForeground( _pageBackgroundColour );
      dc.drawText( keytip,
          badge.x + (badge.width - textSize.x) ~/ 2,
          badge.y + (badge.height - textSize.y) ~/ 2 );
    } finally {
      saved.restore();
    }

    return true;
  }
}
