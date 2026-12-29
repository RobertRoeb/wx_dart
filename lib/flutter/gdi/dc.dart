// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxDC ----------------------

const int wxODDEVEN_RULE = 1;
const int wxWINDING_RULE = 2;

/// Base class for [WxPaintDC] and [WxMemoryDC]. It defines the
/// standard 2D drawing interface.
/// 
/// All line drawing functions like [drawLine] draw using the current pen which
/// needs to be set using [setPen]. Functions like [drawRectangle] either use the
/// current pen or the the current brush to fill out shapes or both. Use [setBrush]
/// to set the filling style. Both [WxPen] and [WxBrush] have transparent variants
/// indicating that no drawing or no filling should take place.
/// 
/// wxDart currently uses the original drawing API from the wxDC
/// (device context = drawing API) group of classes.
/// 
/// wxDart also supports a modern path based drawing API from the
/// [WxGraphicsContext] group of classes in both wxDart Native and wxDart Flutter.
/// It uses Direct2D under Windows, CoreGraphics on MacOS, Cairo on Linux and
/// Impeller when using the Flutter backend.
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
/// * [drawRotatedText]
/// * [drawCircle]
/// * [drawEllipse]
/// * [drawEllipseRect]
/// * [drawArc]
/// * [drawArcPts]
/// * [drawEllipticArc]
/// * [gradientFillConcentric]
/// * [gradientFillConcentricWithCenter]
/// * [gradientFillLinear]
/// 
/// Clipping:
/// * [setClippingRegion]
/// * [setClippingRegionRect]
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

class WxDC extends WxReadOnlyDC {
  WxDC() {
    _penPaint = Paint();
    _penPaint.style = PaintingStyle.stroke;
    _penPaint.strokeCap = StrokeCap.round;
    _penPaint.strokeJoin = StrokeJoin.miter;
    _brushPaint = Paint();
    _brushPaint.style = PaintingStyle.fill;
    _bitmapPaint = Paint();
    _bitmapPaint.filterQuality = FilterQuality.medium;
    setBrush( wxWHITE_BRUSH );
    if (wxTheApp.isDark()) 
    {
      _currentTextForeground = wxWHITE;
      _currentTextBackground = wxGREY;
    }
  }

  late Canvas _canvas;
  late Paint _penPaint;
  late Paint _brushPaint;
  late Paint _bitmapPaint;
  WxPen _currentPen = wxBLACK_PEN;
  late WxBrush _currentBrush;
  WxColour _currentTextForeground = wxBLACK;
  WxColour _currentTextBackground = wxWHITE;
  int _backgroundMode = wxBRUSHSTYLE_TRANSPARENT;
  Rect? _clipBox;

  @override
  void _recalcMatrix()
  {
    super._recalcMatrix();
    _canvas.restore();
    _canvas.save();

    if (_clipBox != null) {
      _canvas.clipRect( _clipBox!, doAntiAlias: false );
    }

    // Since we use native scrolling in wxDart Flutter, deviceOrigin
    // and deviceLocalOrigin always become 0 - unless someone calls
    // WxWindow.scrollWindow() in a window that is not a WxScrolledWindow()
    _canvas.translate( (_deviceOriginX + _deviceLocalOriginX).toDouble(), (_deviceOriginY + _deviceLocalOriginY).toDouble());
    _canvas.scale(_scaleX*_signX, _scaleY*_signY );
  }

  /// Returns the current clipping box in logical coordiantes, or null
  WxRect? getClippingBox() 
  {
    if (_clipBox == null) return null;
    final x1 = deviceToLogicalX(_clipBox!.left.round() );
    final x2 = deviceToLogicalX(_clipBox!.right.round() );
    final y1 = deviceToLogicalY(_clipBox!.top.round() );
    final y2 = deviceToLogicalY(_clipBox!.bottom.round() );
    return WxRect( min(x1,x2), min(y1,y2), (x1-x2).abs(), (y1-y2).abs() );
  }

  /// Sets the clipping region for this device context to the intersection of the given region described
  /// by the parameters of this method and the previously set clipping region.
  /// 
  /// Clipping region should be given in logical coordinates.
  void setClippingRegion( int x, int y, int width, int height )
  {
    var box = Rect.fromPoints( 
      Offset( logicalToDeviceX(x).toDouble(), logicalToDeviceY(y).toDouble() ),
      Offset( logicalToDeviceX(x+width).toDouble(), logicalToDeviceY(y+height).toDouble() ),
    );
    final old = _clipBox;
    if (old != null) {
      box = box.intersect( old );
      if ((box.width <= 0) || (box.height <= 0)) {
        box = Rect.zero;
      }
    }
    _clipBox = box;
    _recalcMatrix();
  }

  /// Same as setClippingRegion, but with [WxRect] as the parameter
  void setClippingRegionRect( WxRect rect ) {
    setClippingRegion( rect.x, rect.y, rect.width, rect.height );
  }

  /// Destroys the current clipping region so that none of the DC is clipped.
  void destroyClippingRegion( )
  {
    if (_clipBox == null) return;
    _clipBox = null;
    _recalcMatrix();
  }

  // Offset of lines and outlines, as in wxDart Native: odd line widths are
  // drawn on pixel centres, even ones between the pixels
  double _penOffset() {
    if (!_currentPen.isNonTransparent()) return 0.0;
    return (_currentPen.width <= 0) || _currentPen.width.isOdd ? 0.5 : 0.0;
  }

  /// Draws a line form [x1],[y1] to [x2],[y2] using the current [WxPen]
  void drawLine( int x1, int y1, int x2, int y2 )
  {
    if (_currentPen.isNonTransparent()) {
      final o = _penOffset();
      _canvas.drawLine( Offset( x1+o, y1+o ), Offset( x2+o, y2+o ), _penPaint);
    }
  }

  /// Draws a line form [p1] to [p2] using the current [WxPen]
  void drawLinePts( WxPoint p1, WxPoint p2 ) {
    drawLine( p1.x, p1.y, p2.x, p2.y );
  }

  /// Draws lines connecting the [points] using the current [WxPen]
  void drawLines( List<WxPoint> points )
  {
    if (_currentPen.isNonTransparent()) {
      final o = _penOffset();
      for (int i = 0; i < points.length-1; i++)
      {
        final x1 = points[i].x;
        final y1 = points[i].y;
        final x2 = points[i+1].x;
        final y2 = points[i+1].y;
        _canvas.drawLine( 
          Offset( x1+o, y1+o ), 
          Offset( x2+o, y2+o ), 
          _penPaint);
      }
    }
  }

  /// Draws a polygon
  /// 
  /// ## Constants
  /// | constant | meaning |
  /// | -------- | -------- |
  /// | wxODDEVEN_RULE | 1 |
  /// | wxWINDING_RULE | 2 |
  void drawPolygon( List<WxPoint> points, { int xOffset = 0, int yOffset = 0, int fillStyle = wxODDEVEN_RULE } )
  {
    if (points.length < 2) return;

    final o = _penOffset();
    final path = Path();
    path.moveTo( (points[0].x + xOffset)+o, (points[0].y + yOffset)+o ); 
    for (int i = 1; i < points.length; i++) {
      path.lineTo( (points[i].x + xOffset)+o, (points[i].y + yOffset)+o ); 
    }
    path.close();

    if (_currentBrush.isNonTransparent()) {
      _canvas.drawPath(path, _brushPaint);
    }
    if (_currentPen.isNonTransparent()) {
      _canvas.drawPath(path, _penPaint);
    }
  }

  /// Draws a spline connecting the [points] using the current [WxPen]
  void drawSpline( List<WxPoint> points )
  {
    if (points.length < 2) return;
    if (_currentPen.isNonTransparent())
    {
      // as wxGCDCImpl::DoDrawSpline: straight to the middle of the first two
      // points, a quadratic curve from middle to middle, straight to the last point
      final o = _penOffset();
      final path = Path();
      path.moveTo( points[0].x+o, points[0].y+o );
      path.lineTo( (points[0].x + points[1].x) / 2 + o, (points[0].y + points[1].y) / 2 + o );
      for (int i = 1; i < points.length-1; i++) {
        path.quadraticBezierTo( points[i].x+o, points[i].y+o,
          (points[i].x + points[i+1].x) / 2 + o, (points[i].y + points[i+1].y) / 2 + o );
      }
      path.lineTo( points.last.x+o, points.last.y+o );
      _canvas.drawPath( path, _penPaint );
    }
  }

  /// Draws a rectangle with a concentric colour gradient starting from the center of the rectangle 
  void gradientFillConcentric( WxRect rect, WxColour initialColour, WxColour destColour )
  {
    gradientFillConcentricWithCenter( rect, initialColour, destColour, WxPoint( rect.x+(rect.width~/2), rect.y+(rect.height~/2 ) ));
  }

  /// Draws a rectangle with a concentric colour gradient starting from the [center]
  void gradientFillConcentricWithCenter( WxRect rect, WxColour initialColour, 
                        WxColour destColour, WxPoint center  )
  {
    final x1 = rect.x.toDouble();
    final y1 = rect.y.toDouble();
    final x2 = (rect.x+rect.width).toDouble();
    final y2 = (rect.y+rect.height).toDouble();
    _brushPaint.shader = ui.Gradient.radial
    (
        Offset( center.x.toDouble(), center.y.toDouble()),
        max(rect.width,rect.height) / 2,
        [
         Color.fromARGB(initialColour.alpha, initialColour.red, initialColour.green, initialColour.blue),
         Color.fromARGB(destColour.alpha, destColour.red, destColour.green, destColour.blue),
        ],
      );
      _canvas.drawRect( Rect.fromPoints(
          Offset( x1, y1 ),
          Offset( x2, y2 ) ),
        _brushPaint );      

    _brushPaint.shader = null;
  }

  /// Draws a rectangle with a linear colour gradient 
  void gradientFillLinear( WxRect rect, WxColour initialColour, WxColour destColour,
                            { int nDirection = wxRIGHT } )
  {
    final x1 = rect.x.toDouble();
    final y1 = rect.y.toDouble();
    final x2 = (rect.x+rect.width).toDouble();
    final y2 = (rect.y+rect.height).toDouble();
    _brushPaint.shader = ui.Gradient.linear
    (
        (nDirection == wxRIGHT) || (nDirection == wxDOWN) 
         ? Offset(x1, y1)
         : Offset(x2, y2),
        (nDirection == wxRIGHT) || (nDirection == wxDOWN) 
         ? Offset( (nDirection == wxRIGHT) ? x2 : x1, (nDirection == wxDOWN) ? y2 : y1 )
         : Offset( (nDirection == wxLEFT) ? x1 : x2, (nDirection == wxUP) ? y1 : y2 ),
        [
         Color.fromARGB(initialColour.alpha, initialColour.red, initialColour.green, initialColour.blue),
         Color.fromARGB(destColour.alpha, destColour.red, destColour.green, destColour.blue),
        ],
        [0.0, 1.0],
      );
      _canvas.drawRect( Rect.fromPoints(
          Offset( x1, y1 ),
          Offset( x2, y2 ) ),
        _brushPaint );      

    _brushPaint.shader = null;
  }

  /// Draws a rectangle [x],[y] with the [width] and [height] using the
  /// current [WxPen] and filled out using the current [WxBrush]
  /// 
  /// Use [wxTRANSPARENT_PEN] to not draw the outline or
  /// [wxTRANSPARENT_BRUSH] to not fill the interior.
  
  void drawRectangle( int x, int y, int width, int height ) {
    if (width == 0 || height == 0) return;
    if (width < 0) { width = -width; x -= width; }
    if (height < 0) { height = -height; y -= height; }
    if (_currentPen.isNonTransparent()) {
      // the outline is centered on the edge, as in wxGCDCImpl::DoDrawRectangle
      width--;
      height--;
    }
    if (_currentBrush.isNonTransparent()) {
      _canvas.drawRect( Rect.fromLTWH( x.toDouble(), y.toDouble(), width.toDouble(), height.toDouble() ), _brushPaint );
    }
    if (_currentPen.isNonTransparent()) {
      final o = _penOffset();
      _canvas.drawRect( Rect.fromLTWH( x+o, y+o, width.toDouble(), height.toDouble() ), _penPaint );
    }
  }

  /// Same as [drawRectangle] using a [WxRect]
  void drawRectangleRect( WxRect rect ) {
    drawRectangle( rect.x, rect.y, rect.width, rect.height );
  }

  // The position [x],[y] moved to the next whole pixel of the screen. With
  // a scale factor such as 125% most logical positions lie between two
  // pixels, where a bitmap would be blurred. Unchanged when not painting on
  // the screen or if the drawing is scaled or rotated.
  Offset _onPixel( int x, int y )
  {
    final pos = Offset( x.toDouble(), y.toDouble() );
    final origin = _screenOrigin;
    if (origin == null) return pos;
    final m = _canvas.getTransform();
    if (m[0] != 1.0 || m[5] != 1.0 || m[1] != 0.0 || m[4] != 0.0) return pos;
    final ratio = _screenPixelRatio;
    double snap( double v ) => (v * ratio).roundToDouble() / ratio - v;
    return pos.translate( snap( origin.dx + m[12] + x ), snap( origin.dy + m[13] + y ) );
  }

  // Where the origin of the canvas (without its transformation) is in the
  // view, in logical pixels, and pixels per logical pixel; see [_onPixel]
  Offset? _screenOrigin;
  double _screenPixelRatio = 1.0;

  /// Draws a [WxBitmap] at [x],[y].
  /// 
  /// Position and image will be scaled according to [WxReadOnlyDC.setUserScale].
  void drawBitmap( WxBitmap bitmap, int x, int y )
  {
    if (bitmap.isOk()) {
      final image = bitmap._image!;
      if (bitmap.getScaleFactor() == 1.0) {
        _canvas.drawImage(image, _onPixel( x, y ), _bitmapPaint );
      } else {
        final scale = bitmap.getScaleFactor();
        final pos = _onPixel( x, y );
        _canvas.drawImageRect(image, 
          Rect.fromLTWH( 0, 0, image.width.toDouble(), image.height.toDouble() ),
          Rect.fromLTWH( pos.dx, pos.dy, image.width / scale, image.height / scale ),
         _bitmapPaint );
      }
    }
    // not ready, or WxBitmap.updateRGBA() is still at work
    if (!bitmap.isOk() || bitmap._runningUpdates != null) {
      if ((this) is WxPaintDC) {
        final paintdc = this as WxPaintDC;
        bitmap._addListener(paintdc._window);
      }
    }
  }

  /// Draws a rectangle [x],[y] with the [width] and [height] using the
  /// current [WxPen] and filled out using the current [WxBrush].
  /// 
  /// The corners will be rounded with the given [radius].
  /// 
  /// Use [wxTRANSPARENT_PEN] to not draw the outline or
  /// [wxTRANSPARENT_BRUSH] to not fill the interior.
  void drawRoundedRectangle( int x, int y, int width, int height, double radius )
  {
    if (width == 0 || height == 0) return;
    if (width < 0) { width = -width; x -= width; }
    if (height < 0) { height = -height; y -= height; }
    if (radius < 0) radius = -radius * min( width, height );
    if (_currentPen.isNonTransparent()) {
      width--;
      height--;
    }
    final o = _penOffset();
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH( x+o, y+o, width.toDouble(), height.toDouble() ), Radius.circular(radius) );
    if (_currentBrush.isNonTransparent()) {
      _canvas.drawRRect( rrect, _brushPaint );
    }
    if (_currentPen.isNonTransparent()) {
      _canvas.drawRRect( rrect, _penPaint );
    }
  }

  /// Same as [drawRoundedRectangle] using a [WxRect] 
  void drawRoundedRectangleRect( WxRect rect, double radius ) {
    drawRoundedRectangle( rect.x, rect.y, rect.width, rect.height, radius );
  }

  /// Draws [text] at [x],[y] using the current [WxFont] and text
  /// foreground colour
  /// 
  /// Draws a solid background with the current text background colour
  /// if background mode is [wxBRUSHSTYLE_SOLID]
  /// 
  /// See [setTextForeground], [setTextBackground] and [setBackgroundMode]

  void drawText( String text, int x, int y )
  {
    final textPainter = _textPainterCache.get( text, _font, _currentTextForeground );

    if (_backgroundMode == wxBRUSHSTYLE_SOLID) {
      final width = textPainter.size.width;
      final height = textPainter.size.height;
      final oldColor = _brushPaint.color;
      _brushPaint.color = Color.fromARGB( _currentTextBackground.alpha, 
        _currentTextBackground.red, _currentTextBackground.green, _currentTextBackground.blue );
      _canvas.drawRect( Rect.fromPoints(
          Offset( x.toDouble(), y.toDouble() ),
          Offset( x+width, y+height ) ),  /// TODO 1+1?
        _brushPaint );  
      _brushPaint.color = oldColor;
    }

    Offset offset = Offset( x+0.5, y+0.5 );
    textPainter.paint(_canvas, offset);
  }

  /// Draws [text] at [x],[y] rotated by [angle] degrees counter-clockwise
  /// around [x],[y] (the top left corner of the text) using the current
  /// [WxFont] and text foreground colour, as in wxWidgets.
  /// 
  /// Draws a solid background with the current text background colour
  /// if background mode is [wxBRUSHSTYLE_SOLID]
  void drawRotatedText( String text, int x, int y, double angle )
  {
    _canvas.save();
    _canvas.translate( x.toDouble(), y.toDouble() );
    _canvas.rotate( -angle / 180 * pi );
    drawText( text, 0, 0 );
    _canvas.restore();
  }

  /// Draws an ellipse with the given dimensions using the
  /// current [WxPen] and filled out using the current [WxBrush]
  /// 
  /// Use [wxTRANSPARENT_PEN] to not draw the outline or
  /// [wxTRANSPARENT_BRUSH] to not fill the interior.
  void drawEllipse( int x, int y, int width, int height ) {
    // not one pixel smaller with a pen, unlike drawRectangle(), as in wxGCDCImpl::DoDrawEllipse
    final o = _penOffset();
    final rect = Rect.fromPoints( Offset( x+o, y+o ), Offset( x+width+o, y+height+o ) );
    if (_currentBrush.isNonTransparent()) {
      _canvas.drawOval( rect, _brushPaint );
    }
    if (_currentPen.isNonTransparent()) {
      _canvas.drawOval( rect, _penPaint );
    }
  }

  /// Draws an ellipse specified by [rect]
  /// 
  /// See [drawEllipse]
  void drawEllipseRect( WxRect rect ) {
    drawEllipse( rect.x, rect.y, rect.width, rect.height );
  }

  /// Draws an elliptic arc centered around [x],[y] with [width] and [height] and
  /// with [start] and [end] angles in degrees using the
  /// current [WxPen] and filled out using the current [WxBrush].
  /// 
  /// Use [wxTRANSPARENT_PEN] to not draw the outline or
  /// [wxTRANSPARENT_BRUSH] to not fill the interior.
  void drawEllipticArc( int x, int y, int width, int height, double start, double end )
  {
    // the filling moves with the outline, as in wxGTK (not in wxOSX)
    final o = _penOffset();
    final rect = Rect.fromLTWH( x + width~/2 - width/2 + o, y + height~/2 - height/2 + o, width.toDouble(), height.toDouble() );
    // always counter-clockwise from start to end; the full ellipse if they are the same
    double sweep = (end-start) % 360;
    if (sweep == 0) sweep = 360;
    if (_currentBrush.isNonTransparent()) {
      _canvas.drawArc( rect, start /-180*pi, sweep /-180*pi, true, _brushPaint );
    }
    if (_currentPen.isNonTransparent()) {
      _canvas.drawArc( rect, start /-180*pi, sweep /-180*pi, false, _penPaint );
    }
  }

  /// Draws an arc from [x1],[y1] to [x2],[y2] where [cx],[cy] is the center.
  /// 
  /// Crazy. Use [drawEllipticArc] instead.
  void drawArc( int x1, int y1, int x2, int y2, int cx, int cy )
  {
    int xx1 = x1;
    int yy1 = y1;
    int xx2 = x2;
    int yy2 = y2;
    int xxc = cx;
    int yyc = cy;
    int dx = xx1 - xxc;
    int dy = yy1 - yyc;
    double radius = sqrt((dx*dx+dy*dy).toDouble());
    int radiusInt = radius.floor();
    double radius1, radius2;

    if (xx1 == xx2 && yy1 == yy2)
    {
        radius1 = 0.0;
        radius2 = 2*pi;
    }
    else if ( radius < 0.01 )
    {
        radius1 =
        radius2 = 0.0;
    }
    else
    {
        radius1 = (xx1 - xxc == 0) ?
            (yy1 - yyc < 0) ? pi/2 : pi/-2 :
            -atan2((yy1-yyc), (xx1-xxc));
        radius2 = (xx2 - xxc == 0) ?
            (yy2 - yyc < 0) ? pi/2 : pi/-2 :
            -atan2((yy2-yyc), (xx2-xxc));
    }
    final start = -radius1;
    // always counter-clockwise from the first to the second point
    double sweep = radius1 - radius2;
    if (sweep > 0) sweep -= 2*pi;

    final o = _penOffset();
    final rect = Rect.fromCircle( center: Offset( xxc+o, yyc+o ), radius: radiusInt.toDouble() );
    if (_currentBrush.isNonTransparent())
    {
      _canvas.drawArc( rect, start, sweep, true, _brushPaint );
    }
    if (_currentPen.isNonTransparent())
    {
      // with a brush, the outline includes the lines to the center, but not for a full circle
      _canvas.drawArc( rect, start, sweep, _currentBrush.isNonTransparent() && (x1 != x2 || y1 != y2), _penPaint );
    }
  }

  /// Same as [drawArc]
  void drawArcPts( WxPoint p1, WxPoint p2, WxPoint center ) {
    drawArc( p1.x, p1.y, p2.x, p2.y, center.x, center.y );
  }

  /// Draws circle with given [radius] around [x],[y] using the
  /// current [WxPen] and filled out using the current [WxBrush].
  /// 
  /// Use [wxTRANSPARENT_PEN] to not draw the outline or
  /// [wxTRANSPARENT_BRUSH] to not fill the interior.
  void drawCircle( int x, int y, int radius ) {
    final o = _penOffset();
    final Offset centre = Offset( x+o, y+o );
    if (_currentBrush.isNonTransparent()) {
      _canvas.drawCircle( centre, radius.toDouble(), _brushPaint );
    }
    if (_currentPen.isNonTransparent()) {
      _canvas.drawCircle( centre, radius.toDouble(), _penPaint );
    }
  }

  /// Same as [drawCircle] using [pt] as the center.
  void drawCirclePt( WxPoint pt, int radius ) {
    drawCircle( pt.x, pt.y, radius );
  }

  void drawPoint( int x, int y ) {
    if (_currentPen.isNonTransparent()) {
      // one pixel, whatever the width of the pen and the scale
      _canvas.drawRect( Rect.fromLTWH( x.toDouble(), y.toDouble(), 1/_scaleX.abs(), 1/_scaleY.abs() ),
        Paint()..color = _penPaint.color );
    }
  }

  void drawPointPt( WxPoint pt ) {
    drawPoint( pt.x, pt.y );
  }

  /// Sets the colour of text to be drawn with [drawText]
  void setTextForeground( WxColour colour ) {
    _currentTextForeground = colour;
  }

  /// Returns text foreground colour
  WxColour getTextForeground( ) {
    return _currentTextForeground;
  }

  /// Sets text foreground colour. Call [setBackgroundMode] to actually
  /// make use if of the text background when calling [drawText].
  void setTextBackground( WxColour colour ) {
    _currentTextBackground = colour;
  }

  /// Returns current text background
  WxColour getTextBackground( ) {
    return _currentTextBackground; 
  }

  /// Sets the text background mode. If the background mode is
  /// wxBRUSHSTYLE_SOLID, [drawText] will use the colour set with
  /// [setTextBackground] to draw background. 
  /// 
  /// The default is wxBRUSHSTYLE_TRANSPARENT (drawing no background behind text)
  /// 
  /// ## List of brush styles
  /// | Style | value |
  /// | -------- | -------- |
  /// |   wxBRUSHSTYLE_INVALID      |  -1 | 
  /// |   wxBRUSHSTYLE_SOLID        |  100 | 
  /// |   wxBRUSHSTYLE_TRANSPARENT  |  106 | 
  void setBackgroundMode( int mode ) {
    _backgroundMode = mode; 
  }

  /// Returns the current background mode. See [setBackgroundMode]
  int getBackgroundMode() {
    return _backgroundMode;
  }

  /// Sets current [WxPen] for all drawing operations. Set it to [wxTRANSPARENT_PEN]
  /// to not draw any outlines when drawing shapes.
  void setPen( WxPen pen ) {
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

  /// Returns currently used [WxPen]
  WxPen getPen( ) {
    return _currentPen;
  }

  /// Sets current [WxBrush] for all drawing operations. Set it to [wxTRANSPARENT_BRUSH]
  /// to not paint any interior when drawing shapes.
  void setBrush( WxBrush brush ) {
    _currentBrush = brush;
    _brushPaint.color = Color.fromARGB( brush.colour.alpha, brush.colour.red, 
      brush.colour.green, brush.colour.blue );
  }

  /// Returs currently used [WxBrush]
  WxBrush getBrush( ) {
    return _currentBrush;
  }
}
