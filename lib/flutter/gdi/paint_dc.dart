// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxPaintDC ----------------------

/// Main device context (drawing class) for drawing into a window. The
/// interface is derived from [WxReadOnlyDC] and [WxDC].
/// 
/// All line drawing functions like [drawLine] draw using the current pen which
/// needs to be set using [setPen]. Functions like [drawRectangle] either use the
/// current pen or the the current brush to fill out shapes or both. Use [setBrush]
/// to set the filling style. Both [WxPen] and [WxBrush] have transparent variants
/// indicating that no drawing or no filling should take place.
/// 
/// This class can only be used in a paint event handler.
/// 
/// Here is an example of a how [WxPaintDC] is used.
/// 
/// Example usage:
///```dart
/// // Derive new class from WxWindow
/// class MyWindow extends WxWindow {
/// 
///   MyWindow( WxWindow parent, int id ) : super( parent, id, wxDefaultPosition, wxDefaultSize, 0 )
///   {
///     // Bind paint handler to the paint event
///     bindPaintEvent(onPaint);
///   }
/// 
///   // define a new paint event handler
///   void onPaint( WxPaintEvent event )
///   {
///     // create paint device context during paint event
///     final dc = WxPaintDC( this );
/// 
///     // set a black pen to draw
///     dc.setPen( wxBLACK_PEN );
/// 
///     // draw something
///     dc.drawLine( 10, 10, 100, 100 );
///   }
/// }
/// ```
/// 
/// It is important to note that the [WxPaintDC] acts in unscrolled window
/// coordinates and does not know anything about scrolling. Adapt the
/// coordinate system using [WxScrolledWindow.doPrepareDC] like this:
/// 
/// ```dart
/// // Derive new class from WxWindow
/// class MyWindow extends WxScrolledWindow {
///   MyWindow( super.parent, super.id )
///   {
///     // Create scroll area of 600x2000 pixel
///     setScrollbars(10, 10, 60, 200 );
/// 
///     // Bind paint handler to the paint event
///     bindPaintEvent(onPaint);
///   }
/// 
///   // define a new paint event handler
///   void onPaint( WxPaintEvent event )
///   {
///     // create paint device context during paint event
///     final dc = WxPaintDC( this );
/// 
///     // adjust for scrolling
///     doPrepareDC(dc);
/// 
///     // set a black pen to draw
///     dc.setPen( wxBLACK_PEN );
/// 
///     // draw a line
///     dc.drawLine( 10, 10, 100, 100 );
///   }
/// }
/// ```
/// 
/// Coordinate system and scaling interface;
/// * [setAxisOrientation]
/// * [setUserScale]
/// 
/// Style and colour interface:
/// * [setPen]
/// * [setBrush]
/// * [setFont]
/// * [setTextForeground]
/// * [setTextBackground] 
/// * [setBackgroundMode]
/// 
/// Text measurement:
/// * [getTextExtent]
/// * [getTextExtentEx]
/// * [getPartialTextExtents]
/// 
/// Drawing interface:
/// * [drawLine]
/// * [drawLinePts]
/// * [drawLines]
/// * [drawPolygon]
/// * [drawSpline]
/// * [drawRectangle]
/// * [drawRectangleRect]
/// * [drawRoundedRectangle]
/// * [drawRoundedRectangleRect]
/// * [drawBitmap]
/// * [drawText]
/// * [drawArc]
/// * [drawArcPts]
/// * [drawEllipticArc]
/// * [drawCircle]
/// * [gradientFillConcentric]
/// * [gradientFillConcentricWithCenter]
/// * [gradientFillLinear]
/// 
/// Clipping:
/// * [setClippingRegion]
/// * [destroyClippingRegion]
/// * [getClippingBox]
/// 
/// Device to logical mapping:
/// * [setDeviceOrigin]
/// * [getDeviceOrigin]
/// * [deviceToLogicalX]
/// * [deviceToLogicalXRel]
/// * [deviceToLogicalY]
/// * [deviceToLogicalYRel]
/// * [logicalToDeviceX]
/// * [logicalToDeviceXRel]
/// * [logicalToDeviceY]
/// * [logicalToDeviceYRel]

class WxPaintDC extends WxDC {
  WxPaintDC( this._window ) {
    if (_window._canvas != null) {
      _canvas = _window._canvas!;
      _screenOrigin = _window._screenOrigin;
      _screenPixelRatio = _window.getContentScaleFactor();
      if (_window._paintsFixed()) {
        // painted behind the scroll view in client coordinates
        _deviceLocalOriginX = 0;
        _deviceLocalOriginY = 0;
      } else if (_window._scrollOwnerWindow != null) {
        _deviceLocalOriginX = _window._scrollOwnerWindow!.getDeviceOffsetX();
        _deviceLocalOriginY = _window._scrollOwnerWindow!.getDeviceOffsetY();
      } else {
        _deviceLocalOriginX = _window.getDeviceOffsetX();
        _deviceLocalOriginY = _window.getDeviceOffsetY();
      }
      _recalcMatrix();
    } else {
      wxLogError( "No canvas to draw onto." );
    }
  }

  final WxWindow _window;

}