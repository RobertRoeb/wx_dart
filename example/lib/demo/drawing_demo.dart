
import 'dart:async';

import 'package:wx_dart/wx_dart.dart';
// import 'dart:ui' as ui;

// ------------------------- MyScalingWindow ----------------------

class MyScalingWindow extends WxWindow {
  MyScalingWindow( WxWindow parent, int style ) : super( parent, -1, wxDefaultPosition, WxSize( 200, 200), 0 )
  {
    wxLoadImageFromResource( "toucan.png", (image) async {
      _normal = WxBitmap.fromImage(image);
      refresh();
      await Future.delayed(Duration.zero);

      final small = image.scale( (image.getWidth() / 1.5).round(), (image.getHeight() / 1.5).round() );
      if (small != null) {
        _small = WxBitmap.fromImage( small );
        refresh();
      }
      await Future.delayed(Duration.zero);

      final mini = image.scale( image.getWidth() ~/ 2, image.getHeight() ~/ 2 );
      if (mini != null) {
        _mini = WxBitmap.fromImage( mini );
        refresh();
      }
      await Future.delayed(Duration.zero);

      final big = image.scale( (image.getWidth() * 2.5).round(), (image.getHeight() * 2.5).round(), quality: wxIMAGE_QUALITY_BILINEAR );
      if (big != null) {
        _big = WxBitmap.fromImage( big );
        refresh();
      }
    } );

    _svgBundle = WxBitmapBundle.fromSVGAsset('flutter.svg', WxSize(40,40) );
    _svg = _svgBundle.getBitmapFor(this);
    _bigSVG = _svgBundle.getBitmapForSize( this, WxSize(80,80) );

    _materialBundle = WxBitmapBundle.fromMaterialIcon( WxMaterialIcon.handshake, WxSize(40,40), colour: wxRED );
    _material = _materialBundle.getBitmapFor(this);
    _bigMaterial = _materialBundle.getBitmapForSize( this, WxSize(80,80) );

    _pngBundle = WxBitmapBundle.fromPNGAsset('wxWidgets.png' );
    _png = _pngBundle.getBitmapFor(this);
    _bigPNG = _pngBundle.getBitmapForSize( this, WxSize(80,80) );

    bindPaintEvent( onPaint );
  }

  WxBitmap? _normal;
  WxBitmap? _small;
  WxBitmap? _mini;
  WxBitmap? _big;

  late WxBitmapBundle _svgBundle;
  late WxBitmap _svg;
  late WxBitmap _bigSVG;

  late WxBitmapBundle _materialBundle;
  late WxBitmap _material;
  late WxBitmap _bigMaterial;

  late WxBitmapBundle _pngBundle;
  late WxBitmap _png;
  late WxBitmap _bigPNG;


  void onPaint( WxPaintEvent event )
  {
    final dc = WxPaintDC( this );

    if (_normal != null) {
      dc.drawBitmap( _normal!, 10, 10 );
    }
    if (_small != null) {
      dc.drawBitmap( _small!, 10, 80 );
    }
    if (_mini != null) {
      dc.drawBitmap( _mini!, 10, 130 );
    }
    if (_big != null) {
      dc.drawBitmap( _big!, 50, 10 );
    }

    dc.setPen(wxRED_PEN);
    dc.setBrush(wxTRANSPARENT_BRUSH);
    dc.drawBitmap(_svg, 190, 20);
    dc.drawRectangle(190, 100, 80, 80);
    dc.drawBitmap(_bigSVG, 190, 100);

    dc.drawBitmap(_material, 280, 20);
    dc.drawRectangle(280, 100, 80, 80);
    dc.drawBitmap(_bigMaterial, 280, 100);

    dc.drawBitmap(_png, 370, 20);
    dc.drawRectangle(370, 100, 80, 80);
    dc.drawBitmap(_bigPNG, 370, 100);
  }
}
// ------------------------- MyClippingWindow ----------------------

class MyClippingWindow extends WxScrolledWindow {
  MyClippingWindow( WxWindow parent, int style ) : super( parent, -1, pos: wxDefaultPosition, size: WxSize( 200, 200) )
  {
    setVirtualSize(WxSize(600,400));
    setScrollRate(10, 10);

    bindPaintEvent( onPaint );
  }

  void onPaint( WxPaintEvent event )
  {
    final dc = WxPaintDC( this );
    doPrepareDC(dc);

    final size = getClientSize();

    dc.setPen(wxRED_PEN);
    dc.setClippingRegion(5, 5, 50, size.y-10 );
    for (int i = 0; i < size.y; i += 4) {
      dc.drawLine(5, i, size.x-10, i);
    }
    dc.drawText("This is very long text", -10, 30 );
    dc.destroyClippingRegion();

    dc.setPen(wxBLUE_PEN);
    dc.setClippingRegion(65, 35, 50, size.y-30 );
    dc.setClippingRegion(65, 5, 50, 70 );
    for (int i = 0; i < size.y; i += 4) {
      dc.drawLine(5, i, size.x-10, i);
    }
    dc.drawText("This is very long text", -10+60, 30 );
    dc.destroyClippingRegion();

    dc.setUserScale(2.0, 1.0);
    dc.setPen(wxGREEN_PEN);
    dc.setClippingRegion(65, 35, 50, size.y-30 );
    dc.setClippingRegion(65, 5, 50, 70 );
    for (int i = 0; i < size.y; i += 4) {
      dc.drawLine(5, i, size.x-10, i);
    }
    dc.drawText("This is very long text", -10+60, 30 );
    dc.destroyClippingRegion();
  }

}

// ------------------------- MyGraphicsPathWindow ----------------------

class MyGraphicsPathWindow extends WxScrolledWindow {
  MyGraphicsPathWindow( WxWindow parent, int style ) : super( parent, -1, pos: wxDefaultPosition, size: WxSize( 200, 200) )
  {
    setVirtualSize(WxSize(600,400));
    setScrollRate(10, 10);

    bindPaintEvent( onPaint );
  }


  void onPaint( WxPaintEvent event )
  {
    final dc = WxPaintDC( this );
    doPrepareDC(dc);

    final gc = WxGraphicsContext.fromDC(dc);

    gc.setPen(wxRED_PEN);

    dc.drawRectangle(0,0, 100, 100);

    dc.drawRectangle(120,0, 2, 2);
    dc.drawRectangle(120,10, 3, 3);
    dc.drawRectangle(120,20, 4, 4);

    gc.drawRectangle(130,0, 2, 2);
    gc.drawRectangle(130,10, 3, 3);
    gc.drawRectangle(130,20, 4, 4);

    dc.drawRectangle(24,24, 53, 53);
    final path = gc.createPath();
        path.addCircle( 50.0, 50.0, 50.0 );
        path.moveTo(0.0, 50.0);
        path.addLineTo(100.0, 50.0);
        path.moveTo(50.0, 0.0);
        path.addLineTo(50.0, 100.0 );
        path.closeSubpath();
        path.addRectangle(25.0, 25.0, 50.0, 50.0); 
    gc.strokePath(path);    

    gc.pushState();

    // scale everything
    gc.scale(1.1,1.1);
    // translate right
    gc.translate(100,0);
    // rotate
    gc.rotate(0.1);

    // draw again
    // gc.setPen(wxGREEN_PEN);
    gc.setPenWithLinearGradient(0, 0, 100, 100, wxGREEN, wxBLUE, width: 2.5 ); 
    gc.strokePath(path);    

    final rect = gc.createPath();
      rect.moveTo(120, 20);
      rect.addLineTo(180, 20);
      rect.addLineTo(180, 80);
      rect.addLineTo(120, 80);
      rect.closeSubpath();
    gc.setPen(wxBLACK_PEN);
    gc.setBrush(wxGREY_BRUSH);
    gc.drawPath(rect);

    // a heart of cubic and a wave of quadratic Bézier curves
    final curves = gc.createPath();
      curves.moveTo(150, 40);
      curves.addCurveToPoint(150, 25, 130, 25, 130, 42);
      curves.addCurveToPoint(130, 55, 145, 62, 150, 72);
      curves.addCurveToPoint(155, 62, 170, 55, 170, 42);
      curves.addCurveToPoint(170, 25, 150, 25, 150, 40);
      curves.closeSubpath();
      curves.moveTo(120, 95);
      curves.addQuadCurveToPoint(135, 80, 150, 95);
      curves.addQuadCurveToPoint(165, 110, 180, 95);
    gc.setPen(wxRED_PEN);
    gc.setBrush(wxTRANSPARENT_BRUSH);
    gc.drawPath(curves);

    // gradients as brushes, with several colours
    final stops = WxGraphicsGradientStops( wxRED, wxBLUE );
      stops.add( wxYELLOW, 0.3 );
      stops.add( wxGREEN, 0.7 );
    gc.setPen(wxTRANSPARENT_PEN);
    gc.setBrushWithLinearGradient(120, 0, 180, 0, stops);
    gc.drawRectangle(120, 110, 60, 20);
    gc.setBrushWithRadialGradient(140, 150, 150, 160, 25, WxGraphicsGradientStops( wxWHITE, wxBLUE ));
    gc.drawEllipse(125, 135, 50, 50);
    
    gc.popState();

    // translate right
    gc.translate(200,0);
    // rotate
    gc.rotate(0.3);

    gc.setFont(WxFont.fromPixelSize( WxSize(0,15), weight: wxFONTWEIGHT_BOLD, family: wxFONTFAMILY_ROMAN  ), wxBLUE );
    gc.drawText("Rotated blue bold Roman text", 20, 20 );
  }
}

// ------------------------- MyGraphicsWindow ----------------------

class MyGraphicsWindow extends WxScrolledWindow {
  MyGraphicsWindow( WxWindow parent, int style, bool background ) : super( parent, -1, pos: wxDefaultPosition, size: WxSize( 200, 200) )
  {
    if (background) {
      setBackgroundColour( wxYELLOW );
    }

    setVirtualSize(WxSize(600,400));
    setScrollRate(10, 10);


    final image = WxImage( 80, 120 );
    image.initAlpha();
    for (int y = 0; y < 120; y++) {
        for (int x = 0; x < 80; x++) {
          // same colour everywhere
          image.setRGB(x, y, 100, 100, 255 );

          // increase transparency downwards
          image.setAlpha(x, y, 255 - y*2 );  
        }
    }

    // create bitmap from image
    bitmap = WxBitmap.fromImage( image ); 

    // create graphics context for build optimize graphics bitmaps
    final gc = WxGraphicsContext();

    // build WxGraphicsBitmap from image
    bitmapFromImage = gc.createBitmapFromImage( image );

    // build WxGraphicsBitmap from bitmap
    bitmapFromBitmap = gc.createBitmap( bitmap );

    // create throbber animation from resource
    _animation = WxGraphicsAnimation("throbber2.gif",gc);

    // create timer
    _timer = WxTimer.withOwner( this );
    // call refresh() for animation
    bindTimerEvent( (_) => refresh() );
    // start timer and let it fire every 100ms
    _timer.start( milliseconds: 100 );

/*
    // Paint something using dart::ui
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas( recorder );
    final paint = ui.Paint();
    paint.style = ui.PaintingStyle.fill;
    paint.color = ui.Color.fromARGB( 255, 255, 0, 0  );
    canvas.drawRect(ui.Rect.fromPoints( ui.Offset(5,5), ui.Offset(40,40)), paint );
    final picture = recorder.endRecording();

    // create a WxBitmap from it
    createBitmapFromUIPicture( picture, 50, 50 ).then( (bitmap) {
      _dartBitmap = bitmap;
      refresh();
    });
*/
    bindPaintEvent( onPaint );
  }

  @override
  void dispose() 
  {
    _timer.stop();
    super.dispose();
  }

  late WxTimer _timer;
  late WxBitmap bitmap;
       WxBitmap? _dartBitmap;
  late WxGraphicsBitmap bitmapFromImage;
  late WxGraphicsBitmap bitmapFromBitmap;
  late WxGraphicsAnimation _animation;

  void onPaint( WxPaintEvent event )
  {
    final dc = WxPaintDC( this );
    doPrepareDC(dc);

    final gc = WxGraphicsContext.fromDC(dc);

    gc.setPen(wxRED_PEN);
    gc.drawRectangle(2, 2, 48, 48 );

    dc.setPen(wxBLACK_PEN);
    dc.drawRectangle(4, 4, 44, 4);

    // still draws red
    gc.drawRectangle(50, 2, 48, 48 );

    if (_dartBitmap != null) {
      dc.drawText("bitmap from dart::ui", 180, 2 );
      dc.drawBitmap( _dartBitmap!, 220, 20 );
    }

    dc.drawText("dc.drawBitmap", 20, 100 );
    dc.drawBitmap(bitmap, 20, 50 );

    // still draws red around
    gc.drawRectangle(19, 49, 82, 122 );

    dc.setBrush(wxTRANSPARENT_BRUSH);
    dc.drawRectangle(21, 51, 78, 118 );

    dc.drawText("gc.drawBitmap", 120, 100 );
    gc.drawBitmap(bitmapFromImage, 120, 50, 80, 120 );

    gc.pushState();

    // scale everything
    gc.scale(1.1,1.1);
    // translate right
    gc.translate(100,0);
    // rotate
    gc.rotate(0.1);

    gc.drawBitmap(bitmapFromImage, 120, 50, 80, 120 );

    gc.popState();
    
    dc.drawText("rotated + scaled", 220, 100 );

    dc.drawText("rotated back", 350, 100 );

    gc.pushState();
    // translate right
    gc.translate(200,0);
    gc.rotate(-0.1);

    // draw again, but not scaled
    gc.drawBitmap(bitmapFromBitmap, 120, 50, 80, 120 );
    gc.popState();

    // draw animation
    final windowWidth = getSize().x;
    final size = _animation.getSize();
    final millis = DateTime.now().millisecondsSinceEpoch;
    _animation.draw(gc, windowWidth-70, 20, size.x.toDouble(), size.y.toDouble(), millis );
  }

/*
  Future<WxBitmap?> createBitmapFromUIPicture( ui.Picture picture, int width, int height ) async
  {
    final image = await picture.toImage(width, height);

    if (wxUsesFlutter()) {
       return WxBitmap.fromUIImage( image );
    } else {
      final sizeRGBA = image.width * image.height * 4;
      final byteData = await image.toByteData();
      if (byteData == null) {
        wxLogError( "Failed to convert ui.image" );
        return null;
      }
      if (byteData.lengthInBytes != sizeRGBA) {
        wxLogError( "ui.image data not available as RGBA and cannot be converted to WxImage" );
        return null;
      }
      final wximage = WxImage.fromRGBA( image.width, image.height, byteData.buffer.asUint8List() );
      return WxBitmap.fromImage( wximage );
    }
  }
*/
}

// ------------------------- MyLinesWindow ----------------------

class MyLinesWindow extends WxWindow {
  MyLinesWindow( WxWindow parent, int style, bool background ) : super( parent, -1, wxDefaultPosition, WxSize( 200, 100), style )
  {
    if (background) {
      setBackgroundColour( wxYELLOW );
    }

    bindPaintEvent( onPaint );

    bindSetFocusEvent( (_) {
      eventMessage = "OnSetFocus";
      refresh();
    } );
    bindKillFocusEvent( (_) {
      eventMessage = "OnKillFocus";
      refresh();
    } );

    bindKeyDownEvent( (event) {
      eventMessage = "OnKeyDown";
      refresh();
    });
    bindKeyUpEvent( (event) {
      eventMessage = "OnKeyUp";
      refresh();
    });
  }

  void onPaint( WxPaintEvent event )
  {
    final dc = WxPaintDC( this );
    dc.setPen( wxBLACK_PEN );
    dc.drawLine( 10, 10, 200, 10 );
    dc.setPen(WxPen(wxBLUE, width: 3 ));
    dc.drawLine( 10, 10, 200, 30 );
    dc.setPen(WxPen(wxRED, width: 5 ));
    dc.drawLine( 10, 10, 200, 50 );

    dc.gradientFillLinear(WxRect(250, 10, 100, 100), wxGREEN, wxBLUE );
    dc.gradientFillConcentric(WxRect(351, 10, 100, 100), wxGREEN, wxBLUE );

    dc.drawText( "Event received: $eventMessage", 10, 80 );

    final gc = WxGraphicsContext.fromDC(dc);

    gc.setPen(wxRED_PEN);
    gc.setBrush(wxTRANSPARENT_BRUSH);
    gc.drawRectangle(10, 50, 20, 20 );
    gc.drawRectangle(40, 50, 20.5, 20.5 );
    gc.drawRectangle(70.5, 50.5, 20, 20 );
    gc.drawRectangle(100.5, 50.5, 20.5, 20.5 );

  }

  String eventMessage = "Click here and press a key";
}

// ------------------------- MyShapesWindow ----------------------

class MyShapesWindow extends WxWindow {
  MyShapesWindow( WxWindow parent, int style ) : super( parent, -1, wxDefaultPosition, WxSize( 200, 300), style )
  {
    bindPaintEvent( onPaint );
  }

  void onPaint( WxPaintEvent event )
  {
      final dc = WxPaintDC( this );

      dc.setPen( wxRED_PEN );
      dc.drawLine( -1,5, -1,25 );
      dc.setPen( WxPen( wxBLUE, capStyle: wxCAP_BUTT ) );
      dc.drawLine( 0,5, 0,25 );
      dc.setPen( WxPen( wxBLUE, capStyle: wxCAP_PROJECTING ) );
      dc.drawLine( 1,5, 1,25 );
      dc.setPen( WxPen( wxBLUE, capStyle: wxCAP_ROUND ) );
      dc.drawLine( 3,5, 3,25 );

      dc.setPen( wxTRANSPARENT_PEN);
      dc.setBrush( wxYELLOW_BRUSH );
      dc.drawRectangle( 5, 5, 20, 21 );

      dc.setPen( wxBLUE_PEN );
      dc.drawRectangle( 5, 12, 20, 13 );
      dc.setPen( wxBLUE_PEN );
      dc.drawRectangle( 25, 12, 20, 13 );


      dc.setBrush( wxTRANSPARENT_BRUSH );
      dc.setPen( wxBLACK_PEN);

      dc.drawCircle( 50, 50, 20 );
      dc.drawRoundedRectangle( 100, 10, 100, 100, 20 );
      dc.drawEllipticArc( 50, 200, 100, 50, -45, 270 );

      // strange API
      dc.drawArc( 0, 150, 70, 120, 50, 150 );

      dc.setBrush( wxYELLOW_BRUSH );

      dc.drawCircle(250, 50, 20 );
      dc.drawRoundedRectangle( 300, 10, 100, 100, 20 );
      dc.drawEllipticArc(250, 200, 100, 50, -45, 270 );

      // strange API
      dc.drawArc(150, 150, 220, 120, 200, 150 );

      // Lines
      final List<WxPoint> points1 = [];
        points1.add( WxPoint( 375, 50 ) );
        points1.add( WxPoint( 400, 100 ) );
        points1.add( WxPoint( 375, 150 ) );
        points1.add( WxPoint( 350, 200 ) );
        points1.add( WxPoint( 375, 250 ) );
      dc.setPen( wxBLUE_PEN );
      dc.drawLines(points1);

      final List<WxPoint> points2 = [];
        points2.add( WxPoint( 400, 50 ) );
        points2.add( WxPoint( 425, 100 ) );
        points2.add( WxPoint( 400, 150 ) );
        points2.add( WxPoint( 375, 200 ) );
        points2.add( WxPoint( 400, 250 ) );
      dc.setPen( wxRED_PEN );
      dc.drawSpline(points2);

      // Polygon
      final List<WxPoint> points3 = [];
        points3.add( WxPoint( 170, 240 ) );
        points3.add( WxPoint( 220, 220 ) );
        points3.add( WxPoint( 220, 280 ) );
        points3.add( WxPoint( 170, 260 ) );
      dc.setBrush( wxYELLOW_BRUSH );
      dc.drawPolygon(points3);

  }
}

// ------------------------- MyFontWindow ----------------------

class MyFontWindow extends WxWindow {
  MyFontWindow( WxWindow parent, int style ) : super( parent, -1, wxDefaultPosition, WxSize( 200, 300), style )
  {
    bindPaintEvent( (_) {
      final dc = WxPaintDC( this );

      dc.setTextForeground( wxRED );
      dc.drawText("Hello in red.", 10, 0 );

      dc.setTextForeground( wxBLUE );
      dc.setFont( WxFont.fromPixelSize( WxSize(0,15), weight: wxFONTWEIGHT_BOLD, family: wxFONTFAMILY_ROMAN  ) );
      dc.drawText("Hello in blue bold roman.", 10, 30 );

      dc.setTextForeground( wxGREY );
      dc.setFont( WxFont.fromPixelSize(WxSize(0,15), style: wxFONTSTYLE_ITALIC) );
      dc.setBackgroundMode(wxBRUSHSTYLE_SOLID);
      dc.setTextBackground(wxYELLOW);
      dc.drawText("Hello in grey italic.", 10, 60 );

      dc.setBackgroundMode(wxBRUSHSTYLE_TRANSPARENT);
      int x = 130;
      int y = 10;
      dc.setBrush( wxTRANSPARENT_BRUSH );
      dc.setPen( wxBLACK_PEN);

      for (int pointSize = 6; pointSize <= 18; pointSize++)
      {
          final font = WxFont( pointSize.toDouble() );
          dc.setFont( font );
          final size = dc.getTextExtent("Hello" );
          dc.drawRectangle(x, y, size.getWidth(), size.getHeight() );
          dc.drawText( "Hello at size $pointSize, w: ${size.getWidth()} h: ${size.getHeight()}", x, y );
          y += size.y + 5;
      }

      y += 5;
      final extent = dc.getTextExtentEx("Hello");
      dc.drawText("Hello", x, y );
      dc.setPen(wxBLUE_PEN);
      dc.setBrush(wxTRANSPARENT_BRUSH);
      dc.drawRectangle(x, y, extent.width, extent.height );
      dc.setPen(wxRED_PEN);
      dc.drawRectangle(x, y, extent.width, extent.height+extent.descent );

      x += 70;
      final extents = dc.getPartialTextExtents("Hello");
      dc.drawText("Hello", x, y );
      dc.setPen(wxBLUE_PEN);
      for (int letter in extents) {
        dc.drawRectangle(x, y, letter, extent.height );
      }
    } );
  }
}

// ------------------------- MyImageWindow ----------------------

class MyImageWindow extends WxWindow {
  MyImageWindow( WxWindow parent, int style ) : super( parent, -1, wxDefaultPosition, WxSize( 200, 300), style )
  {
    final image = WxImage( 100, 200 );
    image.initAlpha();
    for (int y = 5; y < 195; y++) {
        for (int x = 5; x < 95; x++) {
          image.setRGB(x, y, 50+y, 100, 100 );
          image.setAlpha(x, y, 50+y );
        }
    }

    // make top 20 rows white
    final data = image.getData();
    for (int i = 0; i < 100*20*3; i++) {
        data[i] = 255;
    }
    bitmap = WxBitmap.fromImage( image ); 

    final dc = WxMemoryDC(100, 100);

    dc.setPen( wxTRANSPARENT_PEN );

    dc.setBrush( wxRED_BRUSH );
    dc.drawRectangle(-10, -10, 120, 120 );  // this is too big, but only 1 pixel will be on the bitmap
    dc.setBrush( wxLIGHT_GREY_BRUSH );
    dc.drawRectangle(1,1, 98, 98 ); 

    dc.setPen( wxRED_PEN );
    dc.setBrush( wxTRANSPARENT_BRUSH );
    for (int i = 0; i < 10; i++) {
      dc.drawCircle( 50+i, 40+i*5, 10+i*2 ); 
    }
    dc.setTextForeground(wxBLACK);
    dc.setFont(wxNORMAL_FONT);
    dc.drawText("WxMemoryDC", 10, 10 );
    memBitmap = dc.getBitmap();

    icon1 = WxBitmap.fromMaterialIcon( WxMaterialIcon.add_home_work, WxSize(15,15), wxRED );
    icon2 = WxBitmap.fromMaterialIcon( WxMaterialIcon.add_home_work, WxSize(21,21), wxRED );
    icon3 = WxBitmap.fromMaterialIcon( WxMaterialIcon.add_home_work, WxSize(25,25), wxRED );
    icon4 = WxBitmap.fromMaterialIcon( WxMaterialIcon.add_home_work, WxSize(32,32), wxRED );
    icon5 = WxBitmap.fromMaterialIcon( WxMaterialIcon.add_home_work, WxSize(41,41), wxRED );

    icon6 = WxBitmap.fromMaterialIcon( WxMaterialIcon.garage, WxSize(15,15), wxGREY );
    icon7 = WxBitmap.fromMaterialIcon( WxMaterialIcon.garage, WxSize(21,21), wxGREY );
    icon8 = WxBitmap.fromMaterialIcon( WxMaterialIcon.garage, WxSize(25,25), wxGREY );
    icon9 = WxBitmap.fromMaterialIcon( WxMaterialIcon.garage, WxSize(32,32), wxGREY );
    icon10 = WxBitmap.fromMaterialIcon( WxMaterialIcon.garage, WxSize(41,41), wxGREY );

    icon11 = WxBitmap.fromMaterialIcon( WxMaterialIcon.data_exploration, WxSize(15,15), wxBLUE );
    icon12 = WxBitmap.fromMaterialIcon( WxMaterialIcon.data_exploration, WxSize(21,21), wxBLUE );
    icon13 = WxBitmap.fromMaterialIcon( WxMaterialIcon.data_exploration, WxSize(25,25), wxBLUE );
    icon14 = WxBitmap.fromMaterialIcon( WxMaterialIcon.data_exploration, WxSize(32,32), wxBLUE );
    icon15 = WxBitmap.fromMaterialIcon( WxMaterialIcon.data_exploration, WxSize(41,41), wxBLUE );

    wxLoadImageFromResource( "toucan.png", (image) {
      _toucan = WxBitmap.fromImage(image);
    });


    bindPaintEvent( onPaint );
  }

  WxBitmap? _toucan;
  late WxBitmap bitmap,memBitmap;
  late WxBitmap icon1,icon2,icon3,icon4,icon5;
  late WxBitmap icon6,icon7,icon8,icon9,icon10;
  late WxBitmap icon11,icon12,icon13,icon14,icon15;

  void onPaint( WxPaintEvent event )
  {
    final dc = WxPaintDC( this );

    dc.drawBitmap(bitmap, 10, 10);
    dc.drawBitmap(memBitmap, 120, 10);

    dc.drawBitmap(icon1, 200, 80 );
    dc.drawBitmap(icon2, 200, 120 );
    dc.drawBitmap(icon3, 200, 160 );
    dc.drawBitmap(icon4, 200, 200 );
    dc.drawBitmap(icon5, 200, 250 );

    dc.drawBitmap(icon6, 250, 80 );
    dc.drawBitmap(icon7, 250, 120 );
    dc.drawBitmap(icon8, 250, 160 );
    dc.drawBitmap(icon9, 250, 200 );
    dc.drawBitmap(icon10, 250, 250 );

    dc.drawBitmap(icon11, 300, 80 );
    dc.drawBitmap(icon12, 300, 120 );
    dc.drawBitmap(icon13, 300, 160 );
    dc.drawBitmap(icon14, 300, 200 );
    dc.drawBitmap(icon15, 300, 250 );

    if (_toucan != null) {
      dc.drawBitmap(_toucan!, getSize().x - 120, 50);
    }
  }
}

// ------------------------- MyImageWindow ----------------------

class MyScrollAndMouseWindow extends WxScrolledWindow
{
  MyScrollAndMouseWindow( WxWindow parent, bool useSetVirtualSize ) : super( parent, -1, size: WxSize( 300, 150), style: wxBORDER_SIMPLE )
  {
      WxStaticText( this, -1, "Move the mouse over the rectangle or click somewhere", pos: WxPoint( 10, 10 ) );

      final mouseInfo = WxStaticText( this, -1, "WxMouseEvents:", pos: WxPoint( 10, 30 ) );

      // these should be the same
      if (useSetVirtualSize) {
        setVirtualSize( WxSize(500,300) );
        setScrollRate(10, 10);
      } else {
        setScrollbars( 10, 10, 50, 30 );
      }

      bindScrollWinEvent( (event) {
        //print( "Pos: ${event.getPosition()}, Offset: ${event.getPixelOffset()}" );
        event.skip();
      } );

      bindPaintEvent( onPaint );
      bindMotionEvent( onMotion );
      bindEnterWindowEvent( (event) {
        mouseInfo.setLabel('Entered window!');
      });
      bindLeaveWindowEvent( (event) {
        mouseInfo.setLabel('Left window!');
      });
      bindLeftDownEvent( (event) {
        mouseInfo.setLabel("Left mouse down at ${event.getX()},${event.getY()}, Left is down?: ${event.leftIsDown()}");
      });
      bindRightDownEvent( (event) {
        mouseInfo.setLabel("Right mouse down at ${event.getX()},${event.getY()}, Right is down?: ${event.rightIsDown()}");
      });
      bindLeftDClickEvent( (event) {
        mouseInfo.setLabel("Left double click at ${event.getX()},${event.getY()}, Left is down?: ${event.leftIsDown()}");
      });
      bindRightDClickEvent( (event) {
        mouseInfo.setLabel("Right double click at ${event.getX()},${event.getY()}, Right is down?: ${event.rightIsDown()}");
      });
  }

  void onMotion( WxMouseEvent event )
  {
    final pos = calcUnscrolledPosition(event.getPosition());
    
    if (( pos.x > 10) && (pos.y > 50) &&
        ( pos.x < 210) && (pos.y < 250)) {
      setCursor( WxCursor(wxCURSOR_CROSS) );
    } else {
      setCursor( null );
    }
  }

  void onPaint( WxPaintEvent event )
  {
    WxPaintDC dc = WxPaintDC( this );
    doPrepareDC( dc );

    dc.setBrush( wxLIGHT_GREY_BRUSH );
    dc.drawRectangle(10, 50, 200, 200 );
  }
}

// ------------------------- MyAnimationWindow ----------------------

class MyAnimationWindow extends WxWindow {
  MyAnimationWindow( WxWindow parent ) : super( parent, -1, wxDefaultPosition, WxSize( 200, 150), 0 )
  {
      bindPaintEvent( onPaint );

      final startButton = WxButton(this, -1, "Go!", pos: WxPoint(10,80) );
      final animation = WxUIAnimation((value) {
        _animatedNumber = (200 * value).floor();
        refresh();
      }, 3000 );
      startButton.bindButtonEvent( (_) => animation.start(), -1) ;
  }

  int _animatedNumber = 0;

  void onPaint( WxPaintEvent event )
  {
    WxPaintDC dc = WxPaintDC( this );

    dc.setBrush( wxLIGHT_GREY_BRUSH );
    dc.drawCircle(30+_animatedNumber, 30, 20);

    dc.setBrush( WxBrush( WxColour(50+_animatedNumber, 50+_animatedNumber, 255)) );
    dc.drawRectangle(200, 10, 100, 100 );
  }
}

// ------------------------- MyDrawingWindow ----------------------

class MyDrawingWindow extends WxScrolledWindow {
  MyDrawingWindow( WxWindow parent ) : super( parent, -1, style: wxVSCROLL )
  {
    final mainSizer = WxBoxSizer( wxVERTICAL );
    setSizer( mainSizer );

    late WxStaticBoxSizer sbs;

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "Scaling and WxBitmapBundle" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyScalingWindow(sbs.getStaticBox(), wxSIMPLE_BORDER ), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "Simple lines, no background" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5  );
    sbs.add( MyLinesWindow(sbs.getStaticBox(), 0, false), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "Simple lines on yellow background" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5  );
    sbs.add( MyLinesWindow(sbs.getStaticBox(), 0, true), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "Simple lines, wxBORDER_SIMPLE" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyLinesWindow(sbs.getStaticBox(), wxSIMPLE_BORDER, true), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "Clipping regions" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyClippingWindow(sbs.getStaticBox(), wxSIMPLE_BORDER ), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "WxGraphicsBitmap" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyGraphicsWindow(sbs.getStaticBox(), wxSIMPLE_BORDER, true), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "WxGraphicsPath" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyGraphicsPathWindow(sbs.getStaticBox(), wxSIMPLE_BORDER ), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "Filled and unfilled shapes" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyShapesWindow(sbs.getStaticBox(), wxSIMPLE_BORDER ), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "Fonts" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyFontWindow(sbs.getStaticBox(), wxSIMPLE_BORDER ), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "wxImage with alpha channel and Material Icons" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyImageWindow(sbs.getStaticBox(), wxSIMPLE_BORDER ), flag: wxEXPAND|wxALL, border: 5 );

    sbs = WxStaticBoxSizer(wxVERTICAL, this, "WxScrolledWindow using setVirtualSize()" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyScrollAndMouseWindow(sbs.getStaticBox(), true ), flag: /*wxEXPAND|*/wxALL, border: 5 );
    
    sbs = WxStaticBoxSizer(wxVERTICAL, this, "WxScrolledWindow using setScrollbars()" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyScrollAndMouseWindow(sbs.getStaticBox(), false ), flag: /*wxEXPAND|*/wxALL, border: 5 );
    
    sbs = WxStaticBoxSizer(wxVERTICAL, this, "WxUIAnimation" );
    mainSizer.addSizer(sbs, flag: wxEXPAND|wxALL, border: 5 );
    sbs.add( MyAnimationWindow(sbs.getStaticBox() ), flag: wxEXPAND|wxALL, border: 5 );
  }
}
