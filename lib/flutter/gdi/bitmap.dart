// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxBitmap ----------------------

const int wxBITMAP_TYPE_BMP = 1;
const int wxBITMAP_TYPE_GIF = 13;
const int wxBITMAP_TYPE_PNG = 15;
const int wxBITMAP_TYPE_JPEG = 17;
const int wxBITMAP_TYPE_WEBP = 32;
const int wxBITMAP_TYPE_ANY = 50;

/// Represents a platform-dependent bitmap which is optimized for 
/// drawing directly into a window.
/// 
/// Creation of a [WxBitmap] is an asychronous operation in wxDart Flutter
/// but a synchronous operation in wxDart Native. That means that in wxDart
/// Flutter, the internal representation of
/// the bitmap will be built in the background and this will not interrupt
/// program flow. Indeed, if the bitmap is loaded from the web and
/// the connection goes down, the internal representation will never
/// be created. You can ignore that in you code: controls using
/// bitmaps and [WxDC.drawBitmap] know about asynchronous bitmap
/// creation and will get notified once the bitmap is fully built
/// and will then redraw themselves. 
/// 
/// You create a [WxBitmap] from a [WxImage], from RGBA data or directly
/// from a resource file or an SVG string. [updateRGBA] replaces the pixels of a
/// rectangle; there is no other way to change a [WxBitmap].
/// 
/// From a resource:
/// ```dart
///    // create bitmap from lib/assets/images/MyImage.png
///    final bitmap = WxBitmap.fromAsset( "images/MyImage.png", wxBITMAP_TYPE_PNG ); 
/// ```
/// 
/// If you want to get notified when a bitmap is fully built, use [waitUntilOk]
/// ```dart
///   bitmap.waitUntilOk().then( (ok) {
///     if (!ok) {
///        // something went wrong
///        return;
///     }
///   } );
/// ```
/// 
/// Build an bitmap from an image:
/// ```dart
///    final image = WxImage( 100, 100 );
///    for (int y = 0; y < 100; y++) {
///        for (int x = 0; x <100; x++) {
///          // set some pixels in image
///          image.setRGB(x, y, 20, 100, 100 );
///        }
///    }
///
///    // access image data directly
///    final data = image.getData();
///    for (int i = 0; i < 100*20*3; i++) {
///        data.setUint8(i, 255);
///    }
///
///    // create bitmap from WxImage
///    final bitmap = WxBitmap.fromImage( image ); 
/// ```
/// 
/// Alternatively, you can use a [WxMemoryDC] to create a [WxBitmap]
/// and draw into it.
/// 
/// ```dart
///  // draw something off-screen
///  final dc = WxMemoryDC(100, 100);
///  dc.setPen( wxTRANSPARENT_PEN );
///  dc.setPen( wxRED_PEN );
///  dc.drawCircle( 50, 50, 20 ); 
/// 
///  // create bitmap from WxMemoryDC
///  final bitmap = dc.getBitmap();
/// ```
/// 
/// Last not least, it is possible use dart::ui to draw off-screen and
/// create a [WxBitmap] from it in wxDart Flutter and wxDart Native:
/// ```dart
  ///Future<WxBitmap?> createBitmapFromUIPicture( ui.Picture picture, int width, int height ) async
  ///{
  ///  // create ui.Image from ui.Picture
  ///  final image = await picture.toImage(width, height);
  /// 
  ///  // convert ui.Image to WxBitmap
  ///  if (wxUsesFlutter()) {
  ///    return WxBitmap.fromUIImage( image );
  ///  } else {
  ///   final sizeRGBA = image.width * image.height * 4;
  ///   final byteData = await image.toByteData();
  ///   if (byteData == null) {
  ///     wxLogError( "Failed to convert ui.image" );
  ///     return null;
  ///   }
  ///   if (byteData!.lengthInBytes != sizeRGBA) {
  ///     wxLogError( "ui.image data not available as RGBA and cannot be converted to WxImage" );
  ///     return null;
  ///   }
  ///   final wximage = WxImage.fromRGBA( image.width, image.height, byteData.buffer.asUint8List() );
  ///   return WxBitmap.fromImage( wximage );
  /// }
/// ```
/// 
/// Once created, you draw the bitmap in a paint event handler: 
/// 
/// ```dart
///  class MyImageWindow extends WxWindow {
///  MyImageWindow( WxWindow parent, int style ) : super( parent, -1, wxDefaultPosition, WxSize( 200, 300), style )
///  {
///     // create image
///     final image = WxImage( 100, 200 );
///     image.initAlpha();
///     // draw something into the image..
///
///     // create bitmap from image
///     _bitmap = WxBitmap.fromImage( image ); 
///
///     bindPaintEvent( onPaint );
///   }
///
///   late WxBitmap _bitmap;
///
///   void onPaint( WxPaintEvent event )
///   {
///     final dc = WxPaintDC( this );
///     dc.drawBitmap( _bitmap, 10, 10 );
///   }
/// }
/// ```
/// 
/// When dealing with controls in wxDart, you usually will not
/// use [WxBitmap] objects, but [WxBitmapBundle] objects, which
/// can handle multiple resolutions using multple bitmaps.
/// 
/// # Image file format constants
/// * wxBITMAP_TYPE_BMP
/// * wxBITMAP_TYPE_GIF
/// * wxBITMAP_TYPE_PNG
/// * wxBITMAP_TYPE_JPEG
/// * wxBITMAP_TYPE_WEBP
/// * wxBITMAP_TYPE_ANY
/// 
/// Constructors
/// 
/// * [WxBitmap]
/// * [WxBitmap.fromSVG]
/// * [WxBitmap.fromMaterialIcon]
/// * [WxBitmap.fromAsset]
/// * [WxBitmap.fromSVGAsset]
/// * [WxBitmap.fromImage]
/// * [WxBitmap.fromUIImage]
/// 
/// Conversion
/// * [convertToImage]
/// 
/// Main interface
/// * [isOk]
/// * [waitUntilOk]
/// * [getWidth]
/// * [getHeight]
/// 
/// Scaling (for DPI) interface
/// * [getScaleFactor]
/// * [setScaleFactor]
/// * [getLogicalWidth]
/// * [getLogicalHeight]

class WxBitmap extends WxObject {

  /// Loads in image from a resource with the given format.
  /// 
  /// [path] is relative to [WxStandardPaths.getResourcesDir]
  /// 
  /// # Image file format constants
  /// * wxBITMAP_TYPE_BMP
  /// * wxBITMAP_TYPE_GIF
  /// * wxBITMAP_TYPE_PNG
  /// * wxBITMAP_TYPE_JPEG
  /// * wxBITMAP_TYPE_WEBP
  /// * wxBITMAP_TYPE_ANY
  /// 
  /// Example:
  /// ```dart
  ///    // create bitmap from lib/assets/images/MyImage.png
  ///    final bitmap = WxBitmap.fromAsset( "images/MyImage.png", wxBITMAP_TYPE_PNG ); 
  /// ```
  WxBitmap.fromAsset( String path, int format )
  {
    final resourcePath = "${wxGetStandardPaths().getResourcesDir()}/$path";
    _buildAsset(resourcePath,-1,-1).then( (image ) {
      _knownSize = WxSize( image.width, image.height );
      _image = image;
      _notify();
    } );
  }

  Future<ui.Image> _buildAsset(String path, int height, int width) async
  {
    final ByteData assetImageByteData = await rootBundle.load( path );
    final codec = await ui.instantiateImageCodec(
      assetImageByteData.buffer.asUint8List(),
      targetHeight: height == -1 ? null : height,
      targetWidth: width == -1 ? null : width,
    );
    return (await codec.getNextFrame()).image;
  }

  WxBitmap._fromUint8List( Uint8List pngData )
  {
    _buildFromUint8List(pngData).then( (image ) {
      _image = image;
      _notify();
    } );
  }

  Future<ui.Image> _buildFromUint8List( Uint8List data ) async
  {
    final codec = await ui.instantiateImageCodec( data );
    return (await codec.getNextFrame()).image;
  }

  // The final image, null until fully built
  ui.Image? _image;
  /// the image being built asynchronously, null when nothing is pending
  Future<ui.Image?>? _pendingImage;

  final List <WxWindow> _listeners = [];
  final List <WxBitmap> _derivedBitmaps = [];
  // needed to rebuild with new size, or disabled colour
  bool _isSVG = false;
  String _svg = "";
  // needed to building with new colour
  bool _isMaterialIcon = false;
  WxMaterialIcon _materialIcon = WxMaterialIcon.access_alarm;
  WxColour? _materialIconColour;
  WxSize _knownSize = WxSize.zero;
  double _scaleFactor = 1.0;
  bool _calcScaleFactorLater = false;
  bool _calcSizeLater = false;

  // Sets the image once [future] completes. A newer build replaces an
  // older one that has not finished yet.
  void _setImageAsync( Future<ui.Image> future )
  {
    _image = null;
    late final Future<ui.Image?> pending;
    pending = future.then<ui.Image?>((image) {
      if (identical(_pendingImage, pending))
      {
        _image = image;
        _pendingImage = null;
        _notify();
      }
      return image;
    }, onError: (Object e) {
      if (identical(_pendingImage, pending)) _pendingImage = null;
      wxLogError("WxBitmap: building the bitmap failed: $e");
      return null;
    });
    _pendingImage = pending;
  }
  
  /// Returns the scale factor of this bitmap.
  /// 
  /// Scale factor is 1 by default, but can be greater to indicate that
  /// the size of bitmap in logical, DPI-independent pixels is smaller
  /// than its actual size in physical pixels. Bitmaps with scale factor
  /// greater than 1 must be used in high DPI to appear sharp on the screen.
  double getScaleFactor() {
    return _scaleFactor;
  }

  /// Sets the scale factor. This is very, very rarely needed.
  void setScaleFactor( double scale ) {
    _scaleFactor = scale;
    _calcScaleFactorLater = false;
  }

  /// Returns the width of the bitmap in logical pixels.
  /// 
  /// For the platforms using DPI-independent pixels (such as wxOSX or wxGTK 3)
  /// this function returns the physical size of the bitmap, as returned by [getWidth],
  /// divided by its scale factor.
  /// 
  /// see [getScaleFactor]
  double getLogicalWidth() {
    return getWidth() / _scaleFactor;
  }

  /// Returns the height of the bitmap in logical pixels.
  /// 
  /// For the platforms using DPI-independent pixels (such as wxOSX or wxGTK 3)
  /// this function returns the physical size of the bitmap, as returned by [getHeight],
  /// divided by its scale factor.
  /// 
  /// see [getScaleFactor]
  double getLogicalHeight() {
    return getHeight() / _scaleFactor;
  }

  /// Creates a bitmap from an Dart::UI image. This constructor is not implemented
  /// in wxDart Native. 
  /// 
  /// To construct a [WxBitmap] from a Dart::UI image in wxDart Native, convert it
  /// to RGBA data, then use [WxImage.fromRGBA] and create the bitmap using [WxBitmap.fromImage]
  /// 
  /// ```dart
  /// Future<WxBitmap?> createBitmapFromUIImage( ui.Image image ) async
  /// {
  ///   if (wxUsesFlutter()) {
  ///     return WxBitmap.fromUIImage( image );
  ///   } else {
  ///     final sizeRGBA = image.width * image.height * 4;
  ///    final byteData = await image.toByteData();
  ///    if (byteData == null) {
  ///      wxLogError( "Failed to convert ui.image" );
  ///      return null;
  ///   }
  ///   if (byteData!.lengthInBytes != sizeRGBA) {
  ///     wxLogError( "ui.image data not available as RGBA and cannot be converted to WxImage" );
  ///     return null;
  ///   }
  ///   final wximage = WxImage.fromRGBA( image.width, image.height, byteData.buffer.asUint8List() );
  ///   return WxBitmap.fromImage( wximage );
  /// }
  /// ```
  WxBitmap.fromUIImage( ui.Image image ) 
  {
    final width = image.width;
    final height = image.height;
    _knownSize = WxSize( width, height );
    _image = image;
  }

  /// Creates a bitmap from an [WxImage]
  WxBitmap.fromImage( WxImage image ) {
    _buildWxImage( image );
  }

  /// Creates a bitmap from RGBA data: 4 bytes per pixel, row by row, the
  /// colours not multiplied with alpha.
  ///
  /// This is faster than the way through [WxImage.fromRGBA] and [WxBitmap.fromImage].
  WxBitmap.fromRGBA( int width, int height, Uint8List rgba )
  {
    if (width <= 0 || height <= 0 || rgba.length < width * height * 4) {
      wxLogError( "WxBitmap: not enough RGBA data for ${width}x$height" );
      return;
    }
    _knownSize = WxSize( width, height );
    _setImageAsync( _buildImage( rgba, width, height ) );
  }

  /// Replaces the pixels of [rect] (in pixels of the bitmap) with [rgba]: 4 bytes
  /// per pixel, row by row, the colours not multiplied with alpha.
  ///
  /// [rgba] has rect.width * rect.height pixels. The alpha values replace those
  /// of the bitmap, nothing is blended. The part of [rect] outside of the bitmap
  /// is left out.
  ///
  /// Use this to show a small change in a large image without making its
  /// bitmap again. Windows that draw the bitmap have to be refreshed,
  /// and a control that shows it has to be given the bitmap again:
  /// ```dart
  ///   bitmap.updateRGBA( WxRect( 10, 10, 32, 32 ), pixels );
  ///   window.refresh();
  /// ```
  ///
  /// In wxDart Native, a bitmap without alpha channel (24 bits per pixel, e.g.
  /// from a [WxImage] without alpha) keeps the colours and ignores alpha.
  ///
  /// If the bitmap has not been built yet, it is changed once it is.
  ///
  /// wxDart Flutter draws a new image from the old one and the new pixels on
  /// the GPU. This is fast, but needs the memory of both for a moment. With
  /// Skia instead of Impeller, and in a browser, the bitmap shows the change a
  /// moment later; a window that has drawn it until then with
  /// [WxDC.drawBitmap] is refreshed.
  void updateRGBA( WxRect rect, Uint8List rgba )
  {
    if (rect.width <= 0 || rect.height <= 0) return;
    if (rgba.length < rect.width * rect.height * 4) {
      wxLogError( "WxBitmap.updateRGBA: not enough RGBA data for ${rect.width}x${rect.height}" );
      return;
    }
    final pixels = _premultiplied( rgba, rect.width * rect.height * 4 );
    if (_image == null) {
      _waitingUpdates.add( (rect, pixels) );
      return;
    }
    if (_applyUpdate( rect, pixels )) _notify();
  }

  // Changes the image and returns true, or starts to do so
  bool _applyUpdate( WxRect rect, Uint8List pixels )
  {
    final patch = _runningUpdates == null ? _decodeSync( rect, pixels ) : null;
    if (patch != null) {
      _drawPatch( rect, patch );
      return true;
    }
    // one after the other, in the order of the calls
    final previous = _runningUpdates ?? Future<void>.value();
    late final Future<void> running;
    running = previous.then( (_) async {
      final decoded = Completer<ui.Image>();
      ui.decodeImageFromPixels( pixels, rect.width, rect.height, ui.PixelFormat.rgba8888, decoded.complete );
      final patch = await decoded.future;
      if (_image != null) _drawPatch( rect, patch );
      if (identical( _runningUpdates, running )) _runningUpdates = null;
      _notify();
    } );
    _runningUpdates = running;
    return false;
  }

  Future<void>? _runningUpdates;
  static bool _canDecodeSync = !kIsWeb;

  // null if the renderer cannot do it: only Impeller can, not Skia or a browser
  static ui.Image? _decodeSync( WxRect rect, Uint8List pixels )
  {
    if (!_canDecodeSync) return null;
    try {
      return ui.decodeImageFromPixelsSync( pixels, rect.width, rect.height, ui.PixelFormat.rgba8888 );
    } catch (_) {
      _canDecodeSync = false;
      return null;
    }
  }

  // updateRGBA() before the image was there, with premultiplied pixels
  final List<(WxRect, Uint8List)> _waitingUpdates = [];
  // made by _drawPatch(), so nobody else has it
  ui.Image? _patchedImage;

  // dart:ui wants the colours multiplied with alpha. Always a copy.
  static Uint8List _premultiplied( Uint8List rgba, int length )
  {
    final result = Uint8List( length );
    result.setRange( 0, length, rgba );
    for (int i = 3; i < length; i += 4) {
      final alpha = result[i];
      if (alpha == 255) continue;
      result[i-3] = (result[i-3] * alpha + 127) ~/ 255;
      result[i-2] = (result[i-2] * alpha + 127) ~/ 255;
      result[i-1] = (result[i-1] * alpha + 127) ~/ 255;
    }
    return result;
  }

  // An ui.Image cannot be changed: draws a new one from it and [patch]
  void _drawPatch( WxRect rect, ui.Image patch )
  {
    final old = _image!;
    final replace = Paint()..blendMode = BlendMode.src;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas( recorder );
    canvas.drawImage( old, Offset.zero, replace );
    canvas.drawImage( patch, Offset( rect.x.toDouble(), rect.y.toDouble() ), replace );
    final picture = recorder.endRecording();
    _image = picture.toImageSync( old.width, old.height );
    picture.dispose();
    patch.dispose();
    if (identical( old, _patchedImage )) old.dispose();
    _patchedImage = _image;
  }

  void _applyWaitingUpdates()
  {
    if (_image == null || _waitingUpdates.isEmpty) return;
    final updates = List.of( _waitingUpdates );
    _waitingUpdates.clear();
    for (final (rect, pixels) in updates) {
      _applyUpdate( rect, pixels );
    }
  }

  WxBitmap._withNewSizeAndScale( WxBitmap bitmap, int width, int height, double scale )
  {
    _knownSize = WxSize( width, height );
    _scaleFactor = scale;
    _calcScaleFactorLater = false;
    _calcSizeLater = false;
    if (bitmap.isOk()) {
      _buildDerived( bitmap );
      return;
    }
    bitmap._addDerivedBitmap(this);
  }

  WxBitmap._withNewSize( WxBitmap bitmap, int width, int height )
  {
    _knownSize = WxSize( width, height );
    if (bitmap.isOk()) {
      // fully loaded, calc scale now
      _scaleFactor = height / bitmap.getHeight();
      _buildDerived( bitmap );
      return;
    }
    // figure out the scale factor once we have
    // the size of the original bitmap  
    _calcScaleFactorLater = true;
    _calcSizeLater = true;
    bitmap._addDerivedBitmap(this);
  }

  /// A greyed copy of [source] (see [WxBitmapBundle.makeDisabled]) with
  /// the same size and scale factor, made when [source] has been built
  /// and again when it is rebuilt (e.g. a themed material icon).
  WxBitmap._disabled( WxBitmap source )
  {
    _greyedFrom = true;
    _knownSize = source._knownSize;
    _scaleFactor = source._scaleFactor;
    source._addDerivedBitmap( this );
    if (source.isOk()) {
      _buildGreyed( source );
    }
  }

  bool _greyedFrom = false;

  // As wxBitmap::MakeDisabled() in wxWidgets (wxImage::ConvertToGreyscale):
  // every pixel becomes its luminance, alpha is kept. The picture is turned into
  // an image synchronously (toImageSync), so that the copy is ready as soon
  // as its source is; this is meant for icons, not for large images.
  void _buildGreyed( WxBitmap source )
  {
    final image = source._image;
    if (image == null) return;
    _knownSize = source._knownSize;
    _scaleFactor = source._scaleFactor;
    const r = 0.299, g = 0.587, b = 0.114, add = 0.0;
    final paint = Paint()
      ..colorFilter = const ColorFilter.matrix( <double>[
        r, g, b, 0, add,
        r, g, b, 0, add,
        r, g, b, 0, add,
        0, 0, 0, 1, 0,
      ] );
    final recorder = ui.PictureRecorder();
    Canvas( recorder ).drawImage( image, Offset.zero, paint );
    final picture = recorder.endRecording();
    _image = picture.toImageSync( image.width, image.height );
    picture.dispose();
    _pendingImage = null;
    _notify();
  }

  void _buildDerived( WxBitmap original ) async
  {
    if (_greyedFrom) {
      _buildGreyed( original );
      return;
    }
    // The size follows from the ratio of the heights, also if a scale
    // factor was set with setScaleFactor() in the meantime (that one is kept)
    final ratio = _knownSize.y / original.getHeight();
    if (_calcScaleFactorLater) {
      _scaleFactor = ratio;
      _calcScaleFactorLater = false;
    }
    if (_calcSizeLater) {
      _knownSize = WxSize( 
          (original._knownSize.x*ratio).round(), 
          (original._knownSize.y*ratio).round() );
      _calcSizeLater = false;
    }

    if (original._isSVG) {
      _svg = original._svg;
      _isSVG = true;
      _setImageAsync( _buildSVG() );
      return;
    }

    if (original._isMaterialIcon) {
      _materialIcon = original._materialIcon;
      _isMaterialIcon = true;
      _materialIconColour = original._materialIconColour;
      _buildFromMaterialIcon();
      return;
    }

    if (original._image == null) {
      wxLogError( "Cannot derive image. Original not fully built." );
      return;
    }
    final image = original._image!;
    final byteData = await image.toByteData();
    if (byteData == null) {
      wxLogError( "Failed to retrieve RGBA data from image" );
      return;
    }
    // convert to WxImage
    final wximage = WxImage.fromRGBA( image.width, image.height, byteData.buffer.asUint8List() );
    // scale
    final scaled = wximage.scale( _knownSize.x, _knownSize.y );
    if (scaled == null) {
      wxLogError( "Failed to scale image" );
      return;
    }
    // create ui.image from it
    _buildWxImage( scaled );
  }

  void _buildWxImage( WxImage wximage )
  {
    final width = wximage.getWidth();
    final height = wximage.getHeight();
    _knownSize = WxSize( width, height );
    final rgba = Uint8List.fromList( List.filled(width * height * 4, 255) );
    final bitmapByteData = rgba.buffer.asByteData();
    final imageByteData = wximage.getData().buffer.asByteData();
    int bitmapOffset = 0;
    int imageOffset = 0;
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        bitmapByteData.setUint8( bitmapOffset, imageByteData.getUint8( imageOffset ));
        bitmapOffset++;
        imageOffset++;
        bitmapByteData.setUint8( bitmapOffset, imageByteData.getUint8( imageOffset ));
        bitmapOffset++;
        imageOffset++;
        bitmapByteData.setUint8( bitmapOffset, imageByteData.getUint8( imageOffset ));
        bitmapOffset++;
        imageOffset++;
        // jump over alpha
        bitmapOffset++;
      }
    }
    if (wximage.getAlphaData() != null)
    {
      final alphaByteData = wximage.getAlphaData()!.buffer.asByteData();
      int bitmapOffset = 3;
      int alphaOffset = 0;
      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          bitmapByteData.setUint8( bitmapOffset, alphaByteData.getUint8( alphaOffset ));
          bitmapOffset += 4;
          alphaOffset++;
        }
      }
    }

    _setImageAsync( _buildImage(rgba,width,height) );
  }

  void _notify() {
    _applyWaitingUpdates();
    // notify owning classes to redraw
    for (final listener in _listeners) {
      listener._setState();
    }
    // notify derived bitmaps to build
    for (final bitmap in _derivedBitmaps) {
      bitmap._buildDerived( this );
      }
  }

  /// Creates a bitmap with a given size. This is actually
  /// not supported on all platforms.
  WxBitmap( int width, int height, { int depth = 24 } )
  {
    _knownSize = WxSize( width, height );
    final rgba = Uint8List( width * height * 4 );
    final ByteData byteData = rgba.buffer.asByteData();
    for (int i = 0; i < width*height; i++) {
      byteData.setUint8(  i*4 + 3, 255 ); // fully opaque
    }
    _setImageAsync( _buildImage(rgba,width,height) );
  }

  void _addListener( WxWindow window ) {
    if (!_listeners.contains(window)) {
      _listeners.add( window );
    }
  }

  void _addDerivedBitmap( WxBitmap bitmap ) {
    if (!_derivedBitmaps.contains(bitmap)) {
      _derivedBitmaps.add( bitmap );
    }
  }

  /// Creates a bitmap from an SVG image with the 
  /// size given in [width] and [height].
  /// 
  /// [path] is relative to [WxStandardPaths.getResourcesDir]
  WxBitmap.fromSVGAsset( String path, int width, int height )
  {
    _knownSize = WxSize( width, height );
    _isSVG = true;
    final resourcePath = "${wxGetStandardPaths().getResourcesDir()}/$path";

    _setImageAsync( _buildSVGAsset(resourcePath,width,height) );
  }

  Future<ui.Image> _buildSVGAsset( String path, int width, int height ) async
  {
    _svg = await rootBundle.loadString(path);

    final PictureInfo pictureInfo = await vg.loadPicture(
       SvgStringLoader(_svg),
      null,
    );
    return _renderSVGPicture( pictureInfo, width, height );
  }

  // Renders the picture of a loaded SVG scaled from its own size
  // (width/height or viewBox of the SVG) to [width] x [height] pixels.
  Future<ui.Image> _renderSVGPicture( PictureInfo pictureInfo, int width, int height ) async
  {
    final svgSize = pictureInfo.size;
    // fall back to no scaling if the SVG does not tell its size
    final scaleX = (svgSize.width > 0) ? width / svgSize.width : 1.0;
    final scaleY = (svgSize.height > 0) ? height / svgSize.height : 1.0;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale( scaleX, scaleY );
    canvas.drawPicture( pictureInfo.picture );
    final picture = recorder.endRecording();
    final image = await picture.toImage( width, height );
    picture.dispose();
    pictureInfo.picture.dispose();
    return image;
  }

  /// Creates a bitmap from one of more than 2000 included Material icons. If
  /// no colour is given, the icon will have the accent colour of the app in 
  /// wxDart Flutter and will be grey in wxDart Native. 
  WxBitmap.fromMaterialIcon( WxMaterialIcon icon, WxSize size, WxColour? colour  )
  {
    _knownSize = size;
    // needed to recreate when updating theme
    _isMaterialIcon = true;
    _materialIcon = icon;
    _materialIconColour = colour;
    _buildFromMaterialIcon();
  }

  void _updateTheme() {
    if (!_isMaterialIcon) return;
    if (_materialIconColour != null) return; // doesn't use theme colour
    _buildFromMaterialIcon();
  }

  void _buildFromMaterialIcon()
  {
    final icondata = wxMaterialArtIdFromId( _materialIcon );

    final recorder = ui.PictureRecorder();
    Canvas canvas = Canvas( recorder );

    final paint = Paint();
    paint.style = PaintingStyle.fill;
    // This non-sense code was required to trigger
    // the recorder as otherwise the image will remain 
    // blank on Linux.
    /*
    if (wxTheApp.isDark()) {
      paint.color = Colors.black;
    } else {
      paint.color = Colors.white;
    }
    canvas.drawRect(Rect.fromPoints(Offset(5,5), Offset(6,6)), paint );
    */

    // All of this should be handled by WxBitmapBundle
    // this code is based on an explanation from Dan Field
    // canvas.save();
    // final dpr = MediaQueryData.fromView(WidgetsBinding.instance.platformDispatcher.views.first).devicePixelRatio;
    // double dpr = 1.0;
    // canvas.scale( dpr );
    // print( "DPR ${(dpr*100).floor()}" );
    
    TextPainter textPainter = TextPainter(textDirection: TextDirection.rtl);
    textPainter.text = TextSpan(  
      text: String.fromCharCode(icondata.codePoint),
            style: TextStyle(
              fontSize: _knownSize.y.toDouble(),
              color: ( _materialIconColour == null) 
                     ? wxTheApp._getSeedColor() 
                     : Color.fromARGB( _materialIconColour!.alpha, _materialIconColour!.red, _materialIconColour!.green, _materialIconColour!.blue ),
              fontFamily: icondata.fontFamily)
              );
    textPainter.layout();
    textPainter.paint(canvas, Offset(0.0,0.0));
    // canvas.restore();
    final picture = recorder.endRecording();
    textPainter.dispose();

    _image = null;
    _setImageAsync( _buildPicture(picture, _knownSize.x, _knownSize.y ) );
  } 

  WxBitmap._fromPicture( ui.Picture picture, int width, int height )
  {
    _knownSize = WxSize( width, height );
    _setImageAsync( _buildPicture(picture, width, height ) );
  }

  Future<ui.Image> _buildPicture( ui.Picture picture, int width, int height ) async
  {
    final image = await picture.toImage(width, height);
    return image;
  }

  /// Creates a bitmap from an SVG string with the 
  /// size given in [width] and [height].
  WxBitmap.fromSVG( String svg, int width, int height )
  {
    _knownSize = WxSize( width, height );
    _isSVG = true;
    _svg = svg;
    _setImageAsync( _buildSVG() );
  }

  Future<ui.Image> _buildSVG() async
  {
    final PictureInfo pictureInfo = await vg.loadPicture(
      SvgStringLoader(_svg),
      null,
      clipViewbox: false, 
    );

    return _renderSVGPicture( pictureInfo, _knownSize.x, _knownSize.y );
  }

  Future<ui.Image> _buildImage( Uint8List rgba, int width, int height ) async
  {
    final Completer<ui.Image> imageCompleter = Completer();

    final imageDataSize = 122 + (width * height * 4);
    final Uint8List imageData = Uint8List( imageDataSize );
    final ByteData byteData = imageData.buffer.asByteData();
    byteData.setUint8(  0x0,  0x42 );
    byteData.setUint8(  0x1,  0x4d );
    byteData.setInt32(  0x2,  imageDataSize, Endian.little );
    byteData.setInt32(  0xa,  122, Endian.little );
    byteData.setUint32( 0xe,  108, Endian.little );
    byteData.setUint32( 0x12, width, Endian.little );
    byteData.setUint32( 0x16, -height, Endian.little );
    byteData.setUint16( 0x1a, 1, Endian.little );
    byteData.setUint32( 0x1c, 32, Endian.little );
    byteData.setUint32( 0x1e, 3, Endian.little );
    byteData.setUint32( 0x22, (width * height * 4), Endian.little );
    byteData.setUint32( 0x36, 0x000000ff, Endian.little );
    byteData.setUint32( 0x3a, 0x0000ff00, Endian.little );
    byteData.setUint32( 0x3e, 0x00ff0000, Endian.little );
    byteData.setUint32( 0x42, 0xff000000, Endian.little );
    imageData.setRange( 122, imageDataSize, rgba );

    ui.decodeImageFromList(imageData, (ui.Image img) {
      imageCompleter.complete(img);
    });
    return imageCompleter.future;
  }

  /// Converts the bitmap to a [WxImage] (including its alpha channel)
  /// 
  /// This is asynchronous in all ports of wxDart. Since [WxBitmap] in
  /// wxDart Flutter may not have been fully built yet, the conversion
  /// may not be possible and the function will return null.
  /// 
  /// ```dart
  /// final image = await bitmap.convertToImage();
  /// ```
  Future<WxImage?> convertToImage() async
  {
    ui.Image? image = _image;
    if (image == null) {
      if (_pendingImage != null) {
        image = await _pendingImage!.timeout(Duration(milliseconds: 1000), onTimeout: () => null);
      }
    }
    if (image != null) {
      await _runningUpdates;
      image = _image ?? image; // with the changes of updateRGBA()
    }
    if (image == null)
    {
      wxLogError( "WxBitmap.convertToImage: the bitmap is not complete yet." );
      return null;
    }
    final byteData = await image.toByteData( format: ui.ImageByteFormat.rawStraightRgba );
    if (byteData == null) {
      wxLogError( "WxBitmap.convertToImage: failed to read the pixels." );
      return null;
    }
    return WxImage.fromRGBA( image.width, image.height, byteData.buffer.asUint8List() );
  }

  /// Waits until the bitmap has been loaded, at most [maxMillis]
  /// milliseconds. Returns [isOk] afterwards.
  ///
  /// Bitmaps are loaded or built asynchronously in wxDart Web (assets,
  /// URLs) and wxDart Flutter (also bitmaps from a WxMemoryDC); in
  /// wxDart Native this returns immediately. 
  Future<bool> waitUntilOk({int maxMillis = 2000}) async
  {
    if (_image != null) {
      await _runningUpdates?.timeout(Duration(milliseconds: maxMillis), onTimeout: () {});
      return true;
    }
    final pending = _pendingImage;
    if (pending == null) return false;
    await pending.timeout(Duration(milliseconds: maxMillis), onTimeout: () => null);
    return _image != null;
  }

  /// Returns true if the bitmap is valid.
  /// 
  /// Note that bitmaps are created or loaded asynchronously in
  /// wxDart Flutter and [isOk] will return false until
  /// the bitmap is complete
  bool isOk() { 
    return _image != null;
  }

  /// Returns the width of the bitmap if known already
  /// 
  /// return -1 if width is (not yet) known
  int getWidth() {
    if (_knownSize != WxSize.zero) {
      return _knownSize.x;
    }

    if (!isOk()) {
      return -1;
    }
    return _image!.width;
  }

  /// Returns the height of the bitmap if known already
  /// 
  /// return -1 if height is (not yet) known
  int getHeight() {
    if (_knownSize != WxSize.zero) {
      return _knownSize.y;
    }

    if (!isOk()) {
      return -1;
    }
    return _image!.height;
  }
} 
