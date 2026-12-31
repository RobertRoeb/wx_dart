// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxGraphicsObject ----------------------

/// Base class for all classes around the [WxGraphicsContext] based
/// new drawing API

class WxGraphicsObject extends WxObject {
  WxGraphicsObject();

  // Needed for overriding WxGraphicsClasses in native and non-native ports
  WxGraphicsObject._defaultConstructor();
  bool ownsHandle = true;
}

// ------------------------- wxGraphicsBitmap ----------------------

/// Opaque object representing an image or bitmap optimized for GPU based drawing
/// with [WxGraphicsContext.drawBitmap]. These objects should be created
/// outside of a paint event handler.
/// 
/// See [WxGraphicsContext.createBitmap] and [WxGraphicsContext.createBitmapFromImage]
/// 
/// See also [WxGraphicsAnimation]
/// 
/// Example:
///```dart
/// final image = WxImage( 80, 120 );
/// image.initAlpha();
/// 
/// // do something with the image here
///
/// // create graphics context to build optimized graphics bitmaps
/// final gc = WxGraphicsContext();
///
/// // build WxGraphicsBitmap from image
///  final bitmap = gc.createBitmapFromImage( image );
///```

class WxGraphicsBitmap extends WxGraphicsObject {
  WxGraphicsBitmap( );

  WxBitmap? _bitmap;

  // Needed for overriding WxGraphicsClasses in native and non-native ports
  WxGraphicsBitmap._defaultConstructor() : super._defaultConstructor();
}

// ------------------------- wxGraphicsContext ----------------------

const int wxCOMPOSITION_INVALID = -1;
const int wxCOMPOSITION_CLEAR = 0;
const int wxCOMPOSITION_SOURCE = 1;
const int wxCOMPOSITION_OVER = 2;
const int wxCOMPOSITION_IN = 3;
const int wxCOMPOSITION_OUT = 4;
const int wxCOMPOSITION_ATOP = 5;
const int wxCOMPOSITION_DEST = 6;
const int wxCOMPOSITION_DEST_OVER = 7;
const int wxCOMPOSITION_DEST_IN = 8;
const int wxCOMPOSITION_DEST_OUT = 9;
const int wxCOMPOSITION_DEST_ATOP = 10;
const int wxCOMPOSITION_XOR = 11;
const int wxCOMPOSITION_ADD = 12;
const int wxCOMPOSITION_DIFF = 13;

/// Internally, both wxWidgets and wxDart mostly use the original drawing API from
/// the [WxDC] (device context = drawing API) group of classes.
/// 
/// wxDart also supports a modern path based drawing API from the
/// [WxGraphicsContext] group of classes in both wxDart Native and wxDart Flutter.
/// It uses Direct2D under Windows, CoreGraphics on MacOS, Cairo on Linux and
/// Impeller when using the Flutter backend.
/// 
/// [WxGraphicsContext] uses _double_ values for coordinates, not _int_
/// values like [WxDC]
/// 
/// See [WxGraphicsBitmap], [WxGraphicsPath] and [WxGraphicsAnimation]  
/// 
/// See also [WxDC], [WxPaintDC]
/// 
/// ```dart
/// class MyGraphicsWindow extends WxScrolledWindow {
///   MyGraphicsWindow( WxWindow parent ) : super( parent, -1, pos: wxDefaultPosition, size: WxSize( 200, 200) )
///   {
///     // set virtual size
///     setVirtualSize(WxSize(600,400));
///     // and define scroll steps
///     setScrollRate(10, 10);
/// 
///     // bind to paint event
///     bindPaintEvent( onPaint );
///   }
/// 
///   void onPaint( WxPaintEvent event )
///   {
///     // create WxPaintDC
///     final dc = WxPaintDC( this );
/// 
///     // adapt it to scrolling
///     doPrepareDC(dc);
/// 
///     // create WxGraphicsContext from WxPaintDC
///     final gc = WxGraphicsContext.fromDC(dc);
/// 
///     // draw red rectangle in WxGraphicsContext
///     gc.setPen(wxRED_PEN);
///     gc.drawRectangle(2.0, 2.0, 48.0, 48.0 );
/// 
///     // draw black rectangle in WxPaintDC
///     dc.setPen(wxBLACK_PEN);
///     dc.drawRectangle(4, 4, 44, 4);
/// 
///     // still draws red in WxGraphicsContext
///     gc.drawRectangle(50.0, 2.0, 48.0, 48.0 );
///   }
/// }
/// ```
/// Creation
/// * [WxGraphicsContext.new]
/// * [WxGraphicsContext.fromDC]
/// * [WxGraphicsContext.fromMemoryDC]
/// 
/// Pen, brush, blend mode
/// * [setPen]
/// * [setPenWithConstantColour] (pen with width in double)
/// * [setPenWithLinearGradient]
/// * [setPenWithRadialGradient]
/// * [setBrushWithLinearGradient]
/// * [setBrushWithRadialGradient]
/// * [setBrush]
/// * [setCompositionMode]
/// 
/// States and transformations:
/// * [pushState]
/// * [popState]
/// * [rotate]
/// * [translate]
/// * [scale]
/// 
/// Clipping
/// * [clip]
/// * [resetClip] (not supported in wxDart Flutter)
/// 
/// Bitmap
/// * [createBitmap]
/// * [createBitmapFromImage]
/// * [drawBitmap]
/// 
/// Path:
/// * [createPath]
/// * [strokePath]
/// * [fillPath]
/// * [drawPath]
/// 
/// Drawing:
/// * [strokeLine]
/// * [strokeLines]
/// * [drawRectangle]
/// * [drawRoundedRectangle]
/// * [drawEllipse]
/// 
/// Text:
/// * [setFont]
/// * [getTextExtent]
/// * [drawText]

class WxGraphicsContext extends WxGraphicsObject {

  // Needed for overriding WxGraphicsClasses in native and non-native ports
  WxGraphicsContext._defaultConstructor() : super._defaultConstructor();

  /// Creates lightweight graphics context for measuring metric (of text) and
  /// for creating a [WxGraphicsBitmap] from a [WxBitmap] or a [WxImage] outside
  /// of a paint event handler.
  WxGraphicsContext()
  {
    _initGC();
  }

  /// Creates a graphics context from a [WxPaintDC] in a paint event handler
  WxGraphicsContext.fromDC( WxPaintDC dc )
  {
    _canvas = dc._canvas;
    _initGC();
    _owner = dc._window;
  }

  /// Creates a graphics context from a [WxMemoryDC]
  WxGraphicsContext.fromMemoryDC( WxMemoryDC dc )
  {
    _canvas = dc._canvas;
    _initGC();
  }

  void _initGC()
  {
    _penPaint = Paint();
    _penPaint.style = PaintingStyle.stroke;
    _penPaint.strokeCap = StrokeCap.round;
    _penPaint.strokeJoin = StrokeJoin.miter;
    _brushPaint = Paint();
    _brushPaint.style = PaintingStyle.fill;
    _bitmapPaint = Paint();
    _bitmapPaint.filterQuality = FilterQuality.medium;
    setBrush( wxTRANSPARENT_BRUSH );
    if (wxTheApp.isDark()) {
      _textColour = wxWHITE;
    }
  }

  Canvas? _canvas;
  WxWindow? _owner;
  late Paint _penPaint;
  late Paint _brushPaint;
  late Paint _bitmapPaint;
  WxPen _currentPen = wxBLACK_PEN;
  late WxBrush _currentBrush;
  WxFont? _font;
  WxColour _textColour = wxBLACK;

  /// Pushes current state to the stack. You can restore it with [popState].
  void pushState( ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    _canvas!.save();
  }

  /// Restores the current state of the grapics context from the stack
  /// 
  /// See [pushState]
  
  void popState( ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    _canvas!.restore();
  }

  /// Rotates the current matrix by [angle] in radians
  void rotate( double angle ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    _canvas!.rotate(angle);
  }

  /// Rotates the current matrix by [x] and [y]
  void translate( double x, double y ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    _canvas!.translate(x,y);
  }

  /// Scales the current matrix by [xScale] and [yScale]
  void scale( double xScale, double yScale ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    _canvas!.scale(xScale,yScale);
  }

  /// Sets a clipping area to the specified rectangle
  /// 
  /// See [resetClip]
  void clip( double x, double y, double width, double height ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    _canvas!.clipRect( Rect.fromLTWH(x+.5,y+0.5,width+0.5,height+0.5) );
  }

  /// Resets clipping addRectangle. Not supported in wxDart Flutter - use [pushState] and [popState] instead.
  /// 
  /// See [clip]
  void resetClip( ) {
      wxLogError("Not supported in wxDart Flutter" );
  }

  /// Creates a GPU optimized representation of the bitmap for 
  /// drawing with [drawBitmap]
  /// 
  /// See [WxGraphicsBitmap], [createBitmapFromImage]
  WxGraphicsBitmap createBitmap( WxBitmap bitmap ) {
    final gb = WxGraphicsBitmap();
    gb._bitmap = bitmap;
    return gb;
  }

  /// Creates a GPU optimized representation of the image for 
  /// drawing with [drawBitmap]
  /// 
  /// See [WxGraphicsBitmap], [createBitmap]
  WxGraphicsBitmap createBitmapFromImage( WxImage image ) {
    final gb = WxGraphicsBitmap();
    gb._bitmap = WxBitmap.fromImage(image);
    return gb;
  }

  /// Draws [bitmap] at position [x],[y] with given dimensions
  /// 
  /// See [WxGraphicsBitmap]
  void drawBitmap( WxGraphicsBitmap bitmap, double x, double y, double width, double height )
  {
    if (bitmap._bitmap == null) return;
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    if (bitmap._bitmap!.isOk())
    {
      pushState();
      _canvas!.translate( x, y );
      _canvas!.scale( width / bitmap._bitmap!.getWidth(), height / bitmap._bitmap!.getHeight() );
      _canvas!.drawImage(bitmap._bitmap!._image!, Offset.zero, _bitmapPaint );
      popState();
    } else {
      if (_owner != null) {
        bitmap._bitmap!._addListener(_owner!);
      }
    }
  }

  /// Returns an empty path
  WxGraphicsPath createPath( ) {
    return WxGraphicsPath();
  }

  /// Draws the given [path] with the current pen
  void strokePath( WxGraphicsPath path ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    if (_currentPen.isNonTransparent()) {
      _canvas!.drawPath( path._path, _penPaint );
    }
  }

  /// Fills the given [path] with the current brush
  void fillPath( WxGraphicsPath path, { int fillStyle = wxODDEVEN_RULE } ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    path._path.fillType = _fillType( fillStyle );
    _canvas!.drawPath( path._path, _brushPaint );
  }

  PathFillType _fillType( int fillStyle ) =>
      fillStyle == wxWINDING_RULE ? PathFillType.nonZero : PathFillType.evenOdd;

  /// Fills the given [path] with the current brush and then
  /// stokes it with the current pen
  void drawPath( WxGraphicsPath path, { int fillStyle = wxODDEVEN_RULE } ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    if (_currentBrush.isNonTransparent()) {
      path._path.fillType = _fillType( fillStyle );
      _canvas!.drawPath( path._path, _brushPaint );
    }
    if (_currentPen.isNonTransparent()) {
      _canvas!.drawPath( path._path, _penPaint );
    }
  }

  /// Draws a polyline through [points] with the current pen
  void strokeLines( List<WxRealPoint> points ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    if (points.length < 2 || !_currentPen.isNonTransparent()) return;
    final path = Path();
    path.moveTo( points[0].x+0.5, points[0].y+0.5 );
    for (int i = 1; i < points.length; i++) {
      path.lineTo( points[i].x+0.5, points[i].y+0.5 );
    }
    _canvas!.drawPath( path, _penPaint );
  }

  /// Draws an ellipse in the rectangle [x],[y],[width],[height], filled with
  /// the current brush and outlined with the current pen
  void drawEllipse( double x, double y, double width, double height )
  {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    final rect = Rect.fromLTWH( x+0.5, y+0.5, width, height );
    if (_currentBrush.isNonTransparent()) {
      _canvas!.drawOval( rect, _brushPaint );
    }
    if (_currentPen.isNonTransparent()) {
      _canvas!.drawOval( rect, _penPaint );
    }
  }

  /// Draws a line from [x1],[y1] to [x2],[y2] with the current pen
  void strokeLine( double x1, double y1, double x2, double y2 ) {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    if (_currentPen.isNonTransparent()) {
      _canvas!.drawLine( 
        Offset( x1+0.5, y1+0.5 ), 
        Offset( x2+0.5, y2+0.5 ), 
        _penPaint);
    }
  }

  /// Draws a rectangle [x],[y] with the [width] and [height] using the
  /// current [WxPen] 
  void drawRectangle( double x, double y, double width, double height )
  {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    if (_currentBrush.isNonTransparent()) {
      _canvas!.drawRect( Rect.fromPoints(
          Offset( x+0.5, y+0.5 ),
          Offset( x+width+0.5, y+height+0.5 ) ),
      _brushPaint );
    }
    if (_currentPen.isNonTransparent()) {
      final path = Path();
      path.moveTo(x+0.5, y+0.5 );
      path.lineTo(x+0.5, y+height+0.5 );
      path.lineTo(x+width+0.5, y+height+0.5 );
      path.lineTo(x+width+0.5, y+0.5 );
      path.lineTo(x+0.5, y+0.5 );
      _canvas!.drawPath( path, _penPaint );
/*
      // this produces strange results for non-integer dimensions
      _canvas!.drawRect( Rect.fromPoints(
          Offset( x+0.5, y+0.5 ),
          Offset( x+width+0.5, y+height+0.5 ) ),
      _penPaint );
*/
    }
  }

  /// Draws a rounded rectangle from [x],[y] with the dimenssion [width],[height] and [radius] with the current pen
  void drawRoundedRectangle( double x, double y, double width, double height, double radius )
  {
    if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    if (_currentBrush.isNonTransparent())
    {
      final Rect rect = Rect.fromPoints(
          Offset( x+0.5, y+0.5 ),
          Offset( x+width+0.5, y+height+0.5 ) );
      final rrect = RRect.fromRectAndRadius( rect, Radius.circular(radius) );
      _canvas!.drawRRect( rrect, _brushPaint );
    }
    if (_currentPen.isNonTransparent())
    {
      final Rect rect = Rect.fromPoints(
          Offset( x+0.5, y+0.5 ),
          Offset( x+width+0.5, y+height+0.5 ) );
      final rrect = RRect.fromRectAndRadius( rect, Radius.circular(radius) );
      _canvas!.drawRRect( rrect, _penPaint );
    }
  }

  /// Sets the font currently and text colour
  void setFont( WxFont? font, WxColour colour ) {
    _font = font;
    _textColour = colour;
  }

  /// Returns the size in pixels of [text] using the current font
  WxSize getTextExtent( String text )
  {
    TextPainter textPainter = TextPainter(
        text: TextSpan(
            text: text, 
            style: _convertTextStyle(null, _font)), 
            strutStyle: _convertStrutStyle(_font),
            textDirection: TextDirection.ltr)
      ..layout(minWidth: 0, maxWidth: double.infinity);
    return WxSize( textPainter.size.width.floor(), textPainter.size.height.floor() );
  }

  /// Draws a [text] at [x],[y] with the current pen
  void drawText( String text, double x, double y )
  {
      if (_canvas == null) {
      wxLogError("No valid canvas for graphics context" );
      return;
    }
    final textPainter = _textPainterCache.get( text, _font, _textColour );

    Offset offset = Offset( x+0.5, y+0.5 );
    textPainter.paint(_canvas!, offset);    
}

/// Sets the composition mode for drawing operations
/// 
/// ## Mode constants
/// | constant | meaning |
/// | -------- | -------- |
/// | wxCOMPOSITION_CLEAR | 0 |
/// | wxCOMPOSITION_SOURCE | 1 |
/// | wxCOMPOSITION_OVER | 2 |
/// | wxCOMPOSITION_IN | 3 |
/// | wxCOMPOSITION_OUT | 4 |
/// | wxCOMPOSITION_ATOP | 5 |
/// | wxCOMPOSITION_DEST | 6 |
/// | wxCOMPOSITION_DEST_OVER | 7 |
/// | wxCOMPOSITION_DEST_IN | 8 |
/// | wxCOMPOSITION_DEST_OUT | 9 |
/// | wxCOMPOSITION_DEST_ATOP | 10 |
/// | wxCOMPOSITION_XOR | 11 |
/// | wxCOMPOSITION_ADD | 12 |
/// | wxCOMPOSITION_DIFF | 13 |
  bool setCompositionMode( int mode )
  {
    BlendMode blendMode;
    switch (mode) {
      case wxCOMPOSITION_CLEAR: blendMode = BlendMode.clear; break;
      case wxCOMPOSITION_SOURCE: blendMode = BlendMode.src; break;
      case wxCOMPOSITION_OVER: blendMode = BlendMode.srcOver; break;
      case wxCOMPOSITION_IN: blendMode = BlendMode.srcIn; break;
      case wxCOMPOSITION_OUT: blendMode = BlendMode.srcOut; break;
      case wxCOMPOSITION_ATOP: blendMode = BlendMode.srcATop; break;
      case wxCOMPOSITION_DEST: blendMode = BlendMode.dst; break;
      case wxCOMPOSITION_DEST_OVER: blendMode = BlendMode.dstOver; break;
      case wxCOMPOSITION_DEST_IN: blendMode = BlendMode.dstIn; break;
      case wxCOMPOSITION_DEST_OUT: blendMode = BlendMode.dstOut; break;
      case wxCOMPOSITION_DEST_ATOP: blendMode = BlendMode.dstATop; break;
      case wxCOMPOSITION_XOR: blendMode = BlendMode.xor; break;
      case wxCOMPOSITION_ADD: blendMode = BlendMode.plus; break;
      case wxCOMPOSITION_DIFF: blendMode = BlendMode.difference; break;
      default: return false;
    }
    _penPaint.blendMode = blendMode;
    _brushPaint.blendMode = blendMode;
    _bitmapPaint.blendMode = blendMode;
    return true;
  }

  /// Sets current [WxPen] for all drawing operations. Set it to [wxTRANSPARENT_PEN]
  /// to not draw anything
  /// 
  /// See [WxDC.setPen]
  void setPen( WxPen pen )
  {
    _penPaint.shader = null;
    _currentPen = pen;
    _penPaint.color = Color.fromARGB(pen.colour.alpha, pen.colour.red, 
       pen.colour.green, pen.colour.blue);
    _penPaint.strokeWidth = pen.width.toDouble();
    switch (pen.capStyle) {
      case wxCAP_BUTT: 
        _penPaint.strokeCap = StrokeCap.butt;
        break;
      case wxCAP_PROJECTING: 
        _penPaint.strokeCap = StrokeCap.square;
        break;
      default:
        _penPaint.strokeCap = StrokeCap.round;
    }
    switch (pen.joinStyle) {
      case wxJOIN_MITER: 
        _penPaint.strokeJoin = StrokeJoin.miter;
        break;
      case wxJOIN_BEVEL: 
        _penPaint.strokeJoin = StrokeJoin.bevel;
        break;
      default:
        _penPaint.strokeJoin = StrokeJoin.round;
    }
  }

  /// Sets current pen to given values for all drawing operations. Same as 
  /// [setPen] but using a double for defining the width
  void setPenWithConstantColour( WxColour colour, { double width = 1.0, int style = wxPENSTYLE_SOLID, int cap = wxCAP_ROUND, int join = wxJOIN_MITER } )
  {
    _penPaint.shader = null;
    _penPaint.color = Color.fromARGB(colour.alpha, colour.red, 
       colour.green, colour.blue);
    _penPaint.strokeWidth = width;
    switch (cap) {
      case wxCAP_BUTT: 
        _penPaint.strokeCap = StrokeCap.butt;
        break;
      case wxCAP_PROJECTING: 
        _penPaint.strokeCap = StrokeCap.square;
        break;
      default:
        _penPaint.strokeCap = StrokeCap.round;
    }
    switch (join) {
      case wxJOIN_MITER: 
        _penPaint.strokeJoin = StrokeJoin.miter;
        break;
      case wxJOIN_BEVEL: 
        _penPaint.strokeJoin = StrokeJoin.bevel;
        break;
      default:
        _penPaint.strokeJoin = StrokeJoin.round;
    }
    _currentPen  = WxPen( colour, width: width.round(), style: style );
  }

  /// Sets current pen to have a linear colour gradient with the given values for all drawing operations.
  void setPenWithLinearGradient( double x1, double y1, double x2, double y2, WxColour colour1, WxColour colour2, { double width = 1.0, int style = wxPENSTYLE_SOLID, int cap = wxCAP_ROUND, int join = wxJOIN_MITER } )
  {
    _penPaint.color = const Color(0xFF000000); // its opacity applies to the shader
    _penPaint.shader = ui.Gradient.linear
    (
        Offset(x1, y1),
        Offset(x2, y2),
        [
         Color.fromARGB(colour1.alpha, colour1.red, colour1.green, colour1.blue),
         Color.fromARGB(colour2.alpha, colour2.red, colour2.green, colour2.blue),
        ],
        [0.0, 1.0],
      );
    _penPaint.strokeWidth = width;
    switch (cap) {
      case wxCAP_BUTT: 
        _penPaint.strokeCap = StrokeCap.butt;
        break;
      case wxCAP_PROJECTING: 
        _penPaint.strokeCap = StrokeCap.square;
        break;
      default:
        _penPaint.strokeCap = StrokeCap.round;
    }
    switch (join) {
      case wxJOIN_MITER: 
        _penPaint.strokeJoin = StrokeJoin.miter;
        break;
      case wxJOIN_BEVEL: 
        _penPaint.strokeJoin = StrokeJoin.bevel;
        break;
      default:
        _penPaint.strokeJoin = StrokeJoin.round;
    }
    _currentPen  = WxPen( colour1, width: width.round(), style: style );
  }

  /// Sets current pen to have a radial colour gradient with the given values for all drawing operations.
  void setPenWithRadialGradient( double startX, double startY, double endX, double endY, double radius, WxColour outerColour, WxColour innerColour, { double width = 1.0, int style = wxPENSTYLE_SOLID, int cap = wxCAP_ROUND, int join = wxJOIN_MITER } )
  {
    final centre = Offset( endX, endY );
    final start = Offset( startX, startY );
    _penPaint.color = const Color(0xFF000000); // its opacity applies to the shader
    _penPaint.shader = ui.Gradient.radial
    (
        centre,
        radius,
        [
         Color.fromARGB(innerColour.alpha, innerColour.red, innerColour.green, innerColour.blue),
         Color.fromARGB(outerColour.alpha, outerColour.red, outerColour.green, outerColour.blue),
        ],
        [0.0, 1.0],
        TileMode.clamp,
        null,
        start == centre ? null : start,
      );
    _penPaint.strokeWidth = width;
    switch (cap) {
      case wxCAP_BUTT: 
        _penPaint.strokeCap = StrokeCap.butt;
        break;
      case wxCAP_PROJECTING: 
        _penPaint.strokeCap = StrokeCap.square;
        break;
      default:
        _penPaint.strokeCap = StrokeCap.round;
    }
    switch (join) {
      case wxJOIN_MITER: 
        _penPaint.strokeJoin = StrokeJoin.miter;
        break;
      case wxJOIN_BEVEL: 
        _penPaint.strokeJoin = StrokeJoin.bevel;
        break;
      default:
        _penPaint.strokeJoin = StrokeJoin.round;
    }
    _currentPen  = WxPen( innerColour, width: width.round(), style: style );
  }

  /// Makes sure that everything drawn so far has reached the bitmap or
  /// window, e.g. before [WxMemoryDC.getBitmap].
  ///
  /// Needed in wxDart Native, where some platforms collect what is drawn;
  /// does nothing in wxDart Web and Flutter.
  void flush() {}

  /// Sets current [WxBrush] for all drawing operations. Set it to [wxTRANSPARENT_BRUSH]
  /// to not paint anything
  /// 
  /// See [WxDC.setBrush]
  void setBrush( WxBrush brush ) {
    _currentBrush = brush;
    _brushPaint.shader = null;
    _brushPaint.color = Color.fromARGB( brush.colour.alpha, brush.colour.red, 
      brush.colour.green, brush.colour.blue );
  }

  /// Sets the current brush to a linear gradient from [x1],[y1] to [x2],[y2]
  /// with the colours of [stops]. Beyond these points it goes on with the first
  /// and the last colour. If both are the same, the last colour is used for
  /// everything.
  ///
  /// The points are in the coordinates that are used for drawing. [setBrush]
  /// sets a brush of a single colour again.
  ///
  /// See [WxGraphicsGradientStops]
  void setBrushWithLinearGradient( double x1, double y1, double x2, double y2, WxGraphicsGradientStops stops ) {
    if (x1 == x2 && y1 == y2) {
      setBrush( WxBrush( stops.getEndColour() ) );
      return;
    }
    final (colours, positions) = _convertStops( stops );
    _setBrushShader( ui.Gradient.linear( Offset(x1+0.5, y1+0.5), Offset(x2+0.5, y2+0.5), colours, positions ) );
  }

  /// Sets the current brush to a radial gradient, which begins at
  /// [startX],[startY] and ends on the circle around [endX],[endY] with the
  /// given [radius]. Outside of the circle it goes on with the last colour of
  /// [stops].
  ///
  /// The start has to be inside of the circle, usually it is the centre. If
  /// the [radius] is 0, the last colour is used for everything.
  ///
  /// See [WxGraphicsGradientStops]
  void setBrushWithRadialGradient( double startX, double startY, double endX, double endY, double radius, WxGraphicsGradientStops stops ) {
    if (radius <= 0) {
      setBrush( WxBrush( stops.getEndColour() ) );
      return;
    }
    final (colours, positions) = _convertStops( stops );
    final centre = Offset( endX+0.5, endY+0.5 );
    final start = Offset( startX+0.5, startY+0.5 );
    _setBrushShader( ui.Gradient.radial( centre, radius, colours, positions, TileMode.clamp, null, start == centre ? null : start ) );
  }

  void _setBrushShader( ui.Gradient shader ) {
    _currentBrush = wxBLACK_BRUSH;
    _brushPaint.color = const Color(0xFF000000); // its opacity applies to the shader
    _brushPaint.shader = shader;
  }

  (List<Color>, List<double>) _convertStops( WxGraphicsGradientStops stops ) => (
    [ for (final stop in stops._stops)
        Color.fromARGB( stop.colour.alpha, stop.colour.red, stop.colour.green, stop.colour.blue ) ],
    [ for (final stop in stops._stops) stop.position ],
  );
}

