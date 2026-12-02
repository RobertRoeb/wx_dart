// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';


// ------------------------- WxTextExtent ----------------------

/// Helper class as a return value of [WxReadOnlyDC.getTextExtentEx]

class WxTextExtent {
  const WxTextExtent( this.width, this.height, this.descent, this.externalLeading );
  final int width;
  final int height;
  final int descent;
  final int externalLeading;
}

// ------------------------- wxReadOnlyDC ----------------------

/// Base class for [WxDC], [WxPaintDC] and [WxInfoDC] 
/// 
/// Device contexts (DCs) define the 2D drawing API in wxDart

class WxReadOnlyDC extends WxObject {
  WxReadOnlyDC();

  WxFont? _font;
  double _signX = 1.0;
  double _signY = 1.0;
  double _scaleX = 1.0;
  double _scaleY = 1.0;
  double _userScaleX = 1.0;
  double _userScaleY = 1.0;
  double _logicalScaleX = 1.0;
  double _logicalScaleY = 1.0;
  int _logicalOriginX = 0;
  int _logicalOriginY = 0;
  int _deviceOriginX = 0;
  int _deviceOriginY = 0;
  int _deviceLocalOriginX = 0;
  int _deviceLocalOriginY = 0;
  double _contentScaleFactor = 1.0;

  /// Returns the content scale factor relevant for producing high
  /// resolution bitmaps (e.g. 64x64) even if the logical scale on 
  /// screen is 32x32. 
  /// 
  /// see [WxWindow.getDPIScaleFactor] and [WxWindow.getContentScaleFactor]
  double getContentScaleFactor( ) {
    return _contentScaleFactor;
  }

  /// Returns the current font
  WxFont getFont( ) {
    if (_font != null) {
      return _font!;
    }
    return wxNORMAL_FONT;
  }

  /// Converts from logical to device dependent pixels. This leaves
  /// the values unchanged everywhere except for wxDart Native on
  /// Windows where it gets scaled.
  int fromDIP( int value ) {
    return value;
  }

  /// Sets the font currently used in the device context
  void setFont( WxFont? font ) {
    _font = font;
  }

  TextPainter _layoutText( String text ) {
    return TextPainter(
        text: TextSpan(
            text: text, 
            style: _convertTextStyle(null, _font)), 
            strutStyle: _convertStrutStyle(_font),
            textDirection: TextDirection.ltr)
      ..layout(minWidth: 0, maxWidth: double.infinity);
  }

  /// Returns the size in pixels of [text] using the current font
  /// 
  /// See also [getTextExtentEx], [getPartialTextExtents]
  WxSize getTextExtent( String text )
  {
    final textPainter = _layoutText( text );
    final result = WxSize( textPainter.size.width.ceil(), textPainter.size.height.ceil() );
    textPainter.dispose();
    return result;
  }

  /// Returns the full metrics of [text] using the current font
  /// 
  /// See also [getTextExtent], [getPartialTextExtents]
  WxTextExtent getTextExtentEx( String text )
  {
    final textPainter = _layoutText( text );
    final baseline = textPainter.computeDistanceToActualBaseline( TextBaseline.alphabetic );
    final height = textPainter.size.height;
    final result = WxTextExtent( textPainter.size.width.ceil(), height.ceil(),
      (height - baseline).round(), 0 );
    textPainter.dispose();
    return result;
  }

  /// Returns for every character of [text] the width of the text up
  /// to the end and including that character
  /// 
  /// See also [getTextExtent], [getTextExtentEx]
  List<int> getPartialTextExtents( String text )
  {
    final result = <int> [];
    if (text.isEmpty) return result;
    final textPainter = _layoutText( text );
    int end = 0;
    for (final rune in text.runes) {
      end += rune > 0xFFFF ? 2 : 1;
      result.add( textPainter.getOffsetForCaret( TextPosition( offset: end), Rect.zero).dx.round() );
    }
    textPainter.dispose();
    return result;
  }

  void _recalcMatrix() {
    _scaleX = _userScaleX * _logicalScaleX;
    _scaleY = _userScaleY * _logicalScaleY;
  }

  /// Set the orientation of the axis.
  /// 
  /// The default in wxDart is the origin in the top left corner
  /// of a window.
  void setAxisOrientation( bool xLeftRight, bool yBottomUp ) {
    _signX = (xLeftRight ?  1 : -1);
    _signY = (yBottomUp  ? -1 :  1);
    _recalcMatrix();
  }

  /// Sets the device context origin. 
  /// 
  /// This is used internally by [WxScrolledWindow] to account
  /// for scrolling offsets.
  /// 
  /// See [WxPaintDC] on how draw in a [WxScrolledWindow].
  
  void setDeviceOrigin( int x, int y ) {
    _deviceOriginX = x;
    _deviceOriginY = y;
    _recalcMatrix();
  }
  
  /// Gets the device context origin. 
  /// 
  /// This is used internally by [WxScrolledWindow] to account
  /// for scrolling offsets.
  WxPoint getDeviceOrigin() {
    return WxPoint( _deviceOriginX, _deviceOriginY );
  }

  /// Scale the output of the device context. On most platforms
  /// the scaling is done by the GPU and as such very efficient.
  void setUserScale( double xScale, double yScale ) {
    _userScaleX = xScale;
    _userScaleY = yScale;
    _recalcMatrix();
  }

  /// @nodoc
  void setLogicalScale( double x, double y ) {
    _logicalScaleX = x;
    _logicalScaleY = y;
    _recalcMatrix();
  }

  /// Conversion between logical and device. Used internally.
  int deviceToLogicalX( int x ) {
    return (((x - _deviceOriginX - _deviceLocalOriginX) * _signX) / _scaleX ).round() + _logicalOriginX ;
  }

  /// Conversion between logical and device. Used internally.
  int deviceToLogicalXRel( int x ) {
    return (x / (_scaleX* _signX) ).round();
  }

  /// Conversion between logical and device. Used internally.
  int deviceToLogicalY( int y ) {
    return (((y - _deviceOriginY - _deviceLocalOriginY) * _signY) / _scaleY ).round() + _logicalOriginY ;
  }

  /// Conversion between logical and device. Used internally.
  int deviceToLogicalYRel( int y ) {
    return (y / (_scaleY* _signY) ).round();
  }

  /// Conversion between logical and device. Used internally.
  int logicalToDeviceX( int x ) {
    return ( ((x - _logicalOriginX) * _signX) * _scaleX).round() + _deviceOriginX + _deviceLocalOriginX;
  }

  /// Conversion between logical and device. Used internally.
  int logicalToDeviceXRel( int x ) {
    return (x * _scaleX * _signX).round();
  }

  /// Conversion between logical and device. Used internally.
  int logicalToDeviceY( int y ) {
    return ( ((y - _logicalOriginY) * _signY) * _scaleY).round() + _deviceOriginY + _deviceLocalOriginY;
  }

  /// Conversion between logical and device. Used internally.
  int logicalToDeviceYRel( int y ) {
    return (y * _scaleY * _signY).round();
  }
}

// ------------------------- wxReadOnlyDC ----------------------

/// Implements a light weight device context for querying metrics only.
/// Typically used to call [WxDC.setFont] and [WxDC.getTextExtent].
/// 
/// Main interface:
/// * [setFont]
/// * [getTextExtent]
/// * [getTextExtentEx]
/// * [getPartialTextExtents]
/// 
/// Example:
/// ```dart
/// // Derive new class from WxWindow
/// class MyWindow extends WxWindow {
///   MyWindow( WxWindow parent, int id ) : super( parent, id, wxDefaultPosition, wxDefaultSize, 0 )
///   {
///     final dc = WxInfoDC( this );
///     final size = dc.getTextExtent( "Hello" );
///   }
/// }
/// ```

class WxInfoDC extends WxReadOnlyDC {

  /// Create a information DC for the given [window]
  WxInfoDC( this.window ) {
    _contentScaleFactor = window.getContentScaleFactor();
      if (window._scrollOwnerWindow != null) {
        _deviceLocalOriginX = window._scrollOwnerWindow!.getDeviceOffsetX();
        _deviceLocalOriginY = window._scrollOwnerWindow!.getDeviceOffsetY();
      }
  }

  final WxWindow window;
}
