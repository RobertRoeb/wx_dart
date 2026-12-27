// ---------------------------------------------------------------------------
// Name:        ribbon_art_internal.dart
// Name:        include/wx/ribbon/art_internal.h, src/ribbon/art_internal.cpp
// Purpose:     Helper functions & classes used by ribbon art providers
// Author:      Peter Cawley (C++ version)
// Copyright:   (c) Peter Cawley (C++ version)
//              (c) 2026 <wxWidgets team> (Dart version)
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ---------------------------------------------------------------------------
// ASSUMPTIONS about wxDart (to be adjusted in this one place):
//  * WxColour(r, g, b), getRed(), getGreen(), getBlue()
//  * wxTheApp.isDark() (dark mode test)
//  * wxGetSystemSettings().selectLightDark( light, dark )
//  * wxGetSystemSettings().getColour(wxSYS_COLOUR_...)
// ---------------------------------------------------------------------------

bool _ribbonIsDark() => wxTheApp.isDark();

WxColour _ribbonSystemColour( int index ) => wxGetSystemSettings().getColour( index );

/// C++: wxSystemSettings::SelectLightDark
WxColour _ribbonSelectLightDark( WxColour light, WxColour dark ) =>
    wxGetSystemSettings().selectLightDark( light, dark );

/// Average of two colours (like the halved sums in SetColourScheme)
WxColour _ribbonAverageColour( WxColour a, WxColour b ) => WxColour(
    (a.getRed() + b.getRed()) ~/ 2,
    (a.getGreen() + b.getGreen()) ~/ 2,
    (a.getBlue() + b.getBlue()) ~/ 2 );

/// C++: wxGetContrastingFgColour (wx/private/colour.h).
///
/// ATTENTION: The source of colour.h was not available to me. This version is
/// an assumption: [fg] is kept if the contrast to [bg] is sufficient (WCAG ratio
/// 4.5), otherwise black or white with the better contrast is used.
/// Please check against the original function.
WxColour _getContrastingFgColour( WxColour fg, WxColour bg ) {
  double channel( int v ) {
    final c = v / 255.0;
    return c <= 0.03928 ? c / 12.92 : pow( (c + 0.055) / 1.055, 2.4 ).toDouble();
  }
  double lum( WxColour c ) =>
      0.2126 * channel( c.getRed() ) + 0.7152 * channel( c.getGreen() ) + 0.0722 * channel( c.getBlue() );
  double ratio( WxColour a, WxColour b ) {
    final la = lum( a ), lb = lum( b );
    return (max( la, lb ) + 0.05) / (min( la, lb ) + 0.05);
  }

  if (ratio( fg, bg ) >= 4.5) {
    return fg;
  }
  final black = WxColour( 0, 0, 0 );
  final white = WxColour( 255, 255, 255 );
  return ratio( black, bg ) >= ratio( white, bg ) ? black : white;
}

// ------------------------------ Colour functions ---------------------------

/// C++: wxRibbonInterpolateColour
WxColour _ribbonInterpolateColour( WxColour startColour, WxColour endColour,
    int position, int startPosition, int endPosition ) {
  if (position <= startPosition) {
    return startColour;
  }
  if (position >= endPosition) {
    return endColour;
  }
  position -= startPosition;
  endPosition -= startPosition;
  int r = endColour.getRed() - startColour.getRed();
  int g = endColour.getGreen() - startColour.getGreen();
  int b = endColour.getBlue() - startColour.getBlue();
  r = startColour.getRed()   + (((r * position * 100) ~/ endPosition) ~/ 100);
  g = startColour.getGreen() + (((g * position * 100) ~/ endPosition) ~/ 100);
  b = startColour.getBlue()  + (((b * position * 100) ~/ endPosition) ~/ 100);
  return WxColour( r, g, b );
}

/// C++: wxRibbonCanLabelBreakAtPosition
bool _ribbonCanLabelBreakAtPosition( String label, int pos ) => label[pos] == ' ';

/// C++: wxRibbonDrawParallelGradientLines
void _ribbonDrawParallelGradientLines( WxDC dc, int nlines, List<WxPoint> lineOrigins,
    int stepx, int stepy, int numsteps, int offsetX, int offsetY,
    WxColour startColour, WxColour endColour ) {
  final rd = endColour.getRed() - startColour.getRed();
  final gd = endColour.getGreen() - startColour.getGreen();
  final bd = endColour.getBlue() - startColour.getBlue();

  for (int step = 0; step < numsteps; ++step) {
    final r = startColour.getRed() + (((step * rd * 100) ~/ numsteps) ~/ 100);
    final g = startColour.getGreen() + (((step * gd * 100) ~/ numsteps) ~/ 100);
    final b = startColour.getBlue() + (((step * bd * 100) ~/ numsteps) ~/ 100);

    dc.setPen( WxPen( WxColour( r & 0xFF, g & 0xFF, b & 0xFF ) ) );

    for (int n = 0; n < nlines; ++n) {
      dc.drawLine( offsetX + lineOrigins[n].x, offsetY + lineOrigins[n].y,
          offsetX + lineOrigins[n].x + stepx, offsetY + lineOrigins[n].y + stepy );
    }

    offsetX += stepx;
    offsetY += stepy;
  }
}

/// C++: wxRibbonShiftLuminance
_WxRibbonHSLColour _ribbonShiftLuminance( _WxRibbonHSLColour colour, double amount ) {
  if (amount <= 1.0) {
    return colour.darker( colour.luminance * (1.0 - amount) );
  } else if (_ribbonIsDark()) {
    return colour.darker( colour.luminance * (amount - 1.0) );
  } else {
    return colour.lighter( (1.0 - colour.luminance) * (amount - 1.0) );
  }
}

/// C++: wxRibbonDrawKeyTip (default badge for keytips)
void _ribbonDrawKeyTip( WxDC dc, WxWindow? wnd, WxRect rect, String keytip, WxFont font ) {
  if (keytip.isEmpty) {
    return;
  }

  dc.setFont( _wxControlFont( font ) );   // ASSUMPTION: setFont(font) without colour
  final textSize = dc.getTextExtent( keytip );

  const paddingX = 3;
  const paddingY = 2;
  final badgeWidth = textSize.x + 2 * paddingX;
  final badgeHeight = textSize.y + 2 * paddingY;

  // Bottom centre in the rectangle if it fits. Otherwise (e.g. small
  // ext button of a panel) place it below the rectangle.
  int posX = rect.x + (rect.width - badgeWidth) ~/ 2;
  int posY;
  if (badgeHeight <= rect.height) {
    posY = rect.getBottom() - badgeHeight;
  } else {
    posY = rect.getBottom() + 2;
  }

  if (wnd != null) {
    final client = wnd.getClientSize();
    posX = max( 0, min( posX, client.x - badgeWidth ) );
    posY = max( 0, min( posY, client.y - badgeHeight ) );
  }

  // These colours correspond to other established ribbon implementations;
  // no system colour gives the same look.
  final badgeBg = _ribbonSelectLightDark( WxColour( 97, 97, 97 ), WxColour( 255, 214, 51 ) );
  final badgeFg = _ribbonSelectLightDark( WxColour( 255, 255, 255 ), WxColour( 0, 0, 0 ) );

  dc.setPen( WxPen( badgeBg ) );
  dc.setBrush( WxBrush( badgeBg ) );
  dc.drawRectangle( posX, posY, badgeWidth, badgeHeight );

  dc.setTextForeground( badgeFg );   // ASSUMPTION
  dc.drawText( keytip, posX + paddingX, posY + paddingY );
}

// ------------------------------- HSL colour -------------------------------

/// HSL colour for the colour scheme calculation of the art providers
/// (C++: wxRibbonHSLColour).
///
/// 0.0 <= hue < 360.0, 0.0 <= saturation <= 1.0, 0.0 <= luminance <= 1.0
class _WxRibbonHSLColour {
  _WxRibbonHSLColour( this.hue, this.saturation, this.luminance );

  factory _WxRibbonHSLColour.fromColour( WxColour col ) {
    final red = col.getRed() / 255.0;
    final green = col.getGreen() / 255.0;
    final blue = col.getBlue() / 255.0;
    final minV = min( red, min( green, blue ) );
    final maxV = max( red, max( green, blue ) );
    final luminance = 0.5 * (maxV + minV);
    double hue = 0;
    double saturation = 0;
    if (minV != maxV) {
      if (luminance <= 0.5) {
        saturation = (maxV - minV) / (maxV + minV);
      } else {
        saturation = (maxV - minV) / (2.0 - (maxV + minV));
      }

      if (maxV == red) {
        hue = 60.0 * (green - blue) / (maxV - minV);
        if (hue < 0) {
          hue += 360.0;
        }
      } else if (maxV == green) {
        hue = 60.0 * (blue - red) / (maxV - minV);
        hue += 120.0;
      } else {   // maxV == blue
        hue = 60.0 * (red - green) / (maxV - minV);
        hue += 240.0;
      }
    }
    return _WxRibbonHSLColour( hue, saturation, luminance );
  }

  double hue;
  double saturation;
  double luminance;

  WxColour toRGB() {
    final h = hue - (hue / 360.0).floor() * 360.0;
    final s = saturation.clamp( 0.0, 1.0 ).toDouble();
    final l = luminance.clamp( 0.0, 1.0 ).toDouble();

    double red, blue, green;
    if (s == 0) {
      // Grey
      red = blue = green = l;
    } else {
      final tmp2 = (l < 0.5) ? l * (1.0 + s) : (l + s) - (l * s);
      final tmp1 = 2.0 * l - tmp2;

      double channel( double t ) {
        if (t > 360) t -= 360.0;
        if (t < 60) return tmp1 + (tmp2 - tmp1) * t / 60.0;
        if (t < 180) return tmp2;
        if (t < 240) return tmp1 + (tmp2 - tmp1) * (240.0 - t) / 60.0;
        return tmp1;
      }

      red = channel( h + 120.0 );
      green = channel( h );
      blue = channel( h + 240.0 );
    }
    // C++: static_cast<unsigned char>(x * 255.0f), i.e. truncating, not rounding
    return WxColour( (red * 255.0).toInt(), (green * 255.0).toInt(), (blue * 255.0).toInt() );
  }

  /// Darker in dark mode, lighter in light mode
  _WxRibbonHSLColour adjustLuminance( double delta ) =>
      _ribbonIsDark() ? darker( delta ) : lighter( delta );

  _WxRibbonHSLColour darker( double delta ) => lighter( -delta );
  _WxRibbonHSLColour lighter( double delta ) =>
      _WxRibbonHSLColour( hue, saturation, luminance + delta );
  _WxRibbonHSLColour saturated( double delta ) =>
      _WxRibbonHSLColour( hue, saturation + delta, luminance );
  _WxRibbonHSLColour desaturated( double delta ) => saturated( -delta );
  _WxRibbonHSLColour shiftHue( double delta ) =>
      _WxRibbonHSLColour( hue + delta, saturation, luminance );
}

/// True if [bitmap] can be drawn. In wxDart Flutter and wxDart Web bitmaps
/// are built asynchronously: a bitmap that isn't ready yet is not drawn, but
/// the window has to be repainted once it is. drawBitmap() of a bitmap that
/// isn't ready does exactly that (it remembers the window), so it is called
/// here in that case. Only possible with a [WxDC] during painting.
bool _ribbonBitmapReady( WxReadOnlyDC dc, WxBitmap? bitmap ) {
  if (bitmap == null) return false;
  if (bitmap.isOk()) return true;
  if (dc is WxDC) {
    dc.drawBitmap( bitmap, 0, 0 );   // draws nothing, repaints when ready
  }
  return false;
}

/// Logical size of a bitmap bundle (C++: wxBitmapBundle::GetDefaultSize).
WxSize _ribbonBundleSize( WxBitmapBundle bundle, WxWindow window ) =>
    bundle.getDefaultSize();

/// The size in which a bitmap of [bundle] appears in [window]
/// (C++: wxBitmapBundle::GetPreferredLogicalSizeFor). In wxDart Native on
/// Windows this is the default size times the DPI scale factor, elsewhere
/// the default size.
WxSize _ribbonBundleSizeIn( WxBitmapBundle bundle, WxWindow window ) =>
    window.sizeFromDIP( bundle.getDefaultSize() );

/// Bitmap from [bundle] for the logical size [dipSize] (in DIP) in the window
/// [window] (C++: bundle.GetBitmap( ToPhys( FromDIP( size ) ) ) followed by
/// SetScaleFactor( phys / logical ), see wxRibbonButtonBar::InsertButton).
///
/// The pixel size is dipSize * DPI factor, the scaleFactor is
/// pixels / dipSize. So the bitmap occupies exactly dipSize when drawing,
/// even if the bundle has a different default size (for example a
/// small icon derived from the large bundle).
///
/// ASSUMPTION: WxBitmap.setScaleFactor( double ) and WxWindow.getContentScaleFactor() exist.
WxBitmap _ribbonBitmapForSize( WxBitmapBundle bundle, WxWindow window, WxSize dipSize ) {
  // fromDIP() returns drawing surface units, the content factor converts them
  // to pixels (Flutter: devicePixelRatio, fromDIP() is the identity there).
  final scale = window.getContentScaleFactor();
  if (scale <= 1.0) {
    // No high resolution screen: pixel size = logical size. Here the bundle knows
    // size AND factor and renders SVGs in exactly this size (without the
    // detour via getBitmap(), which derives the size from the default size).
    return bundle.getBitmapForSize( window, dipSize );
  }
  final logical = WxSize( window.fromDIP( dipSize.width ), window.fromDIP( dipSize.height ) );
  final phys = WxSize( (logical.width * scale).round(), (logical.height * scale).round() );
  final bitmap = bundle.getBitmap( phys );
  bitmap.setScaleFactor( phys.height / logical.height );
  return bitmap;
}

/// Child windows of [window] as a list (C++: GetChildren()). In wxDart Native
/// the children live in C++, so there is only getChildCount()/getChild().
/// The list is a snapshot: fetch it again after destroy() of a child.
List<WxWindow> _ribbonChildren( WxWindow window ) {
  final children = <WxWindow>[];
  final count = window.getChildCount();
  for (int i = 0; i < count; i++) {
    final child = window.getChild( i );
    if (child != null) children.add( child );
  }
  return children;
}

/// Passes [art] on to the ribbon controls below [window]: a ribbon control
/// passes it on itself in [WxRibbonControl.setArtProvider], ordinary windows
/// in between are searched (C++ only looks at the direct children). Popups
/// and other non-owned windows are left out, their owners handle them.
void _ribbonSetArtInChildren( WxWindow window, WxRibbonArtProvider art ) {
  for (final child in _ribbonChildren( window )) {
    if (child is WxRibbonControl) {
      child.setArtProvider( art );
    } else if (child is! WxNonOwnedWindow) {
      _ribbonSetArtInChildren( child, art );
    }
  }
}

/// Makes the ribbon controls below [window] calculate their sizes again,
/// e.g. after the touch mode changed. The caller realizes the bar afterwards.
void _ribbonRecalculateSizes( WxWindow window ) {
  for (final child in _ribbonChildren( window )) {
    if (child is WxRibbonButtonBar) {
      child._recalculateSizes();
    } else if (child is WxRibbonToolBar || child is WxRibbonGallery) {
      (child as WxRibbonControl).realize();
    }
    if (child is! WxNonOwnedWindow) _ribbonRecalculateSizes( child );
  }
}

/// Preferred size of any window: [WxRibbonControl.getBestSize], otherwise
/// the effective minimum size, which respects a size set for the window.
WxSize _ribbonBestSize( WxWindow window ) =>
    window is WxRibbonControl ? window.getBestSize() : window.getEffectiveMinSize();

/// Minimum size of any window: [WxRibbonControl.getMinSize] (computed by
/// the ribbon control), otherwise the effective minimum size, i.e. the
/// size set for the window or its best size (C++: GetEffectiveMinSize).
WxSize _ribbonMinSize( WxWindow window ) =>
    window is WxRibbonControl ? window.getMinSize() : window.getEffectiveMinSize();

/// Topmost window of the parent chain of [window] (C++: wxGetTopLevelParent).
WxWindow _ribbonTopLevel( WxWindow window ) {
  var top = window;
  var parent = top.getParent();
  while (parent != null) {
    top = parent;
    parent = top.getParent();
  }
  return top;
}

// ---------------------------------------------------------------------------
// Touch mode
// ---------------------------------------------------------------------------

/// True if the ribbon is operated with fingers (see [WxApp.isTouch]): the
/// art providers then make all elements at least [_ribbonTouchTarget] large.
bool _ribbonTouch() => wxTheApp.isTouch();

/// The minimum size of an element that is hit with a finger (in DIPs).
/// This is kMinInteractiveDimension of Flutter.
const int _ribbonTouchTarget = 48;

/// Enlarges a button of a [WxRibbonButtonBar] to [target] pixels in touch
/// mode: the height always, the width if [growWidth] (small and large
/// buttons; medium buttons are wide enough because of their label). The
/// extra width goes to the normal part of a hybrid button.
({WxSize buttonSize, WxRect normalRegion, WxRect dropdownRegion}) _ribbonTouchButton(
    ({WxSize buttonSize, WxRect normalRegion, WxRect dropdownRegion}) r,
    int target, bool growWidth ) {
  final size = r.buttonSize;
  final dh = max( 0, target - size.y );
  final dw = growWidth ? max( 0, target - size.x ) : 0;
  if (dh == 0 && dw == 0) return r;
  WxRect grow( WxRect rect, int dx, int extraWidth ) {
    if (rect.width <= 0 || rect.height <= 0) return rect;
    // regions that span the whole height grow with the button
    final h = (rect.y == 0 && rect.height == size.y) ? rect.height + dh : rect.height;
    return WxRect( rect.x + dx, rect.y, rect.width + extraWidth, h );
  }
  final normal = r.normalRegion;
  final drop = r.dropdownRegion;
  final dropOnly = normal.width <= 0;
  return (
    buttonSize: WxSize( size.x + dw, size.y + dh ),
    normalRegion: grow( normal, 0, dw ),
    dropdownRegion: dropOnly ? grow( drop, 0, dw ) : grow( drop, dw, 0 ),
  );
}

/// The same for a tool of a [WxRibbonToolBar]
({WxSize size, WxRect dropdownRegion}) _ribbonTouchTool(
    ({WxSize size, WxRect dropdownRegion}) r, int target ) {
  final size = r.size;
  final dh = max( 0, target - size.y );
  final dw = max( 0, target - size.x );
  if (dh == 0 && dw == 0) return r;
  var drop = r.dropdownRegion;
  if (drop.width > 0) {
    drop = (drop.x == 0 && drop.width == size.x)
        ? WxRect( 0, 0, size.x + dw, size.y + dh )                       // dropdown only
        : WxRect( drop.x + dw, drop.y, drop.width, drop.height + dh );   // hybrid
  }
  return (size: WxSize( size.x + dw, size.y + dh ), dropdownRegion: drop);
}

/// In touch mode, the glyph of a small button (designed for [glyph] pixels)
/// is drawn in the centre of its larger area.
WxRect _ribbonTouchGlyphRect( WxRect area, int glyph ) {
  if (area.width <= glyph && area.height <= glyph) return area;
  return WxRect( area.x + (area.width - glyph) ~/ 2, area.y + (area.height - glyph) ~/ 2, glyph, glyph );
}
