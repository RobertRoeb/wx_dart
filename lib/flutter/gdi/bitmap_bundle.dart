// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxBitmapBundle ----------------------

/// Contains representations of the same bitmap in different resolutions.
/// 
/// You can create a bitmap bundle from several, typically two, bitmaps
/// with different sizes/resolutions.
/// 
/// More easily, it can also be constructed from an SVG which then gets scaled 
/// to the required bitmap size.
/// 
/// Notably, a [WxBitmapBundle] can be passed to many controls in wxDart to allow them
/// to select the best available bitmap to be shown depending on the display
/// resolution of the current monitor.
/// 
/// Example with single bitmap:
/// ```dart
///  // create bitmap bundle from lib/assets/images/MyImage.png
///  final bitmap = WxBitmapBundle.fromPNGAsset( "images/MyImage.png" ); 
/// 
///  final myButton = WxBitmapButton( parent, -1, bitmap );
///  myButton.bindButtonEvent((_)
///  {
///    // actually start something!
///  }, -1);
/// ```
/// 
/// Example with Material icon:
/// ```dart
///  // create bitmap bundle from Material icon
///  final bitmap = WxBitmapBundle.fromMaterialIcon( WxMaterialIcon.home, WxSize(32,32), colour: wxRED );
/// 
///  final myButton = WxBitmapButton( parent, -1, bitmap );
///  myButton.bindButtonEvent((_)
///  {
///    // actually start something!
///  }, -1);
/// ```

class WxBitmapBundle extends WxClass {

  /// Creates a bitmap bundle from a single bitmap.
  WxBitmapBundle( WxBitmap bitmap )  {
    _bitmap = bitmap;
  }

  /// Creates a bitmap bundle from a PNG.
  /// 
  /// [path] is relative to [WxStandardPaths.getResourcesDir]
  /// 
  /// Example:
  /// ```dart
  /// // create bitmap bundle from lib/assets/images/MyImage.png
  /// final bitmap = WxBitmapBundle.fromPNGAsset( "images/MyImage.png" ); 
  /// ```
  WxBitmapBundle.fromPNGAsset( String path )  {
    // this will automatically look for scaled images like /2.0x/image.png
    _bitmap = WxBitmap.fromAsset(path, wxBITMAP_TYPE_PNG );
  }

  /// Creates a bitmap bundle from a JPEG image.
  /// 
  /// [path] is relative to [WxStandardPaths.getResourcesDir]
  /// 
  /// Example:
  /// ```dart
  /// // create bitmap bundle from lib/assets/images/MyImage.jpg
  /// final bitmap = WxBitmapBundle.fromJPEGAsset( "images/MyImage.jpg" ); 
  /// ```
  WxBitmapBundle.fromJPEGAsset( String path )  {
    // this will automatically look for scaled images like /2.0x/image.jpg, ???
    _bitmap = WxBitmap.fromAsset(path, wxBITMAP_TYPE_JPEG );
  }

  /// Creates a bitmap bundle from an SVG image with the 
  /// size given in [sizeDef].
  /// 
  /// [path] is relative to [WxStandardPaths.getResourcesDir]
  /// 
  /// Example:
  /// ```dart
  /// // create bitmap bundle from lib/assets/images/MyImage.svg
  /// final bitmap = WxBitmapBundle.fromSVGAsset( "images/MyImage.svg", WxSize(20,20) ); 
  /// ```
  WxBitmapBundle.fromSVGAsset( String path, WxSize sizeDef )  {
    _isSVG = true;
    _defaultSize = sizeDef;
    // create default bitmap
    _bitmap = WxBitmap.fromSVGAsset( path, sizeDef.x, sizeDef.y );

    final resourcePath = "${wxGetStandardPaths().getResourcesDir()}/$path";
    // Load SVG string and make this bundle and SVG bundle
    rootBundle.loadString(resourcePath).then( (svg) {
      _svg = svg;
    } );
  }

  /// Creates a bitmap bundle from one of more than 2000 included Material icons. If
  /// no colour is given, the icon will have the accent colour of the app in 
  /// wxDart Flutter and will be grey in wxDart Native. Some platforms enforce
  /// colours in bitmaps in [WxToolBar] or e.g. in [WxNavigationCtrl].
  WxBitmapBundle.fromMaterialIcon( WxMaterialIcon icon, WxSize size, { WxColour? colour } )
  {
    _bitmap = WxBitmap.fromMaterialIcon(icon, size, colour );
  }

  /// Creates a bitmap bundle from an SVG string
  WxBitmapBundle.fromSVG( String svg, WxSize sizeDef )  {
    _isSVG = true;
    _svg = svg;
    _defaultSize = sizeDef;
    _bitmap = WxBitmap.fromSVG( svg, sizeDef.x, sizeDef.y );
  }

  /// Creates a bitmap bundle from a single [WxBitmap]
  WxBitmapBundle.fromBitmap( WxBitmap bitmap ) {
    _bitmap = bitmap;
  }

  /// Creates a bitmap bundle from two bitmaps. A control or some
  /// other code would later pick the right one based on DPI.
  WxBitmapBundle.fromBitmaps( WxBitmap bitmap1, WxBitmap bitmap2 )  {
    _bitmap = bitmap1;
    _bigBitmap = bitmap2;
  }

  /// Creates a bitmap bundle from a single [WxImage]
  WxBitmapBundle.fromImage( WxImage image ) {
    _bitmap = WxBitmap.fromImage( image );
  }

  /// This methods is called by controls to pick the right
  /// bitmap if two (or more) are bitmaps are available.
  /// 
  /// Picks bitmap based on [WxWindow.getDPIScaleFactor] from [window]
  WxBitmap getBitmapFor( WxWindow window )
  {
    final enabled = _enabled;
    if (enabled != null) return _greyed( enabled.getBitmapFor( window ) );
    // as in wxWidgets (and wxDart Web): the DPI scale factor alone, which is
    // the device pixel ratio in wxDart Flutter
    final scale = window.getDPIScaleFactor();
    // an SVG is drawn for every scale (as in wxWidgets), also for 125%: a
    // bitmap made for 100% would be enlarged and look blurred
    if (_isSVG && (scale != 1.0)) {
      final size = WxSize( (_defaultSize.x*scale).round(), (_defaultSize.y*scale).round() );
      return _derivedBitmap( size.x, size.y, scale );
    }
    if ((scale > 1.25) && (_bigBitmap != null)) {
      return _bigBitmap!;
    }
    return _bitmap;
  }

  /// Bitmaps derived from [_bitmap] by pixel size and scale factor (null:
  /// derived from the height). All of them are kept: a control may ask
  /// for several sizes (e.g. large and small ribbon buttons from one
  /// bundle) on every paint, and a new bitmap is only ready asynchronously.
  final Map<(int, int, double?), WxBitmap> _derived = {};

  WxBitmap _derivedBitmap( int width, int height, double? scale ) {
    return _derived[(width, height, scale)] ??= (scale == null)
        ? WxBitmap._withNewSize( _bitmap, width, height )
        : WxBitmap._withNewSizeAndScale( _bitmap, width, height, scale );
  }

  /// Returns bitmap for given size taking the window's DPI into
  /// account. While [getBitmap] is essentially an internal 
  /// method needed when the DPI changes, this will create a
  /// bitmap with a smaller size on screen. [dipSize] is the 
  /// logical size, not the size in pixels
  WxBitmap getBitmapForSize( WxWindow window, WxSize dipSize )
  {
    final enabled = _enabled;
    if (enabled != null) return _greyed( enabled.getBitmapForSize( window, dipSize ) );
    final sz = WxSize( window.fromDIP( dipSize.width ),
                         window.fromDIP( dipSize.height ) );
    final scale = sz.height / dipSize.height;

    // original size and scale
    if ((sz.x == _bitmap.getWidth()) && (sz.y == _bitmap.getHeight()) && (_bitmap.getScaleFactor() == scale)) {
      return _bitmap;
    }

    // the second bitmap of fromBitmaps()
    if (_bigBitmap != null) {
      if ((_bigBitmap!.getWidth() == sz.x) && (_bigBitmap!.getHeight() == sz.y) && (_bigBitmap!.getScaleFactor() == scale)) {
        return _bigBitmap!;
      }
    }

    // We know size AND scale
    return _derivedBitmap( sz.x, sz.y, scale );
  }

  /// Returns bitmap of the specified size, creating a new bitmap if necessary.
  /// It also calculates the scaling factor of the new bitmap based on the 
  /// height ratio.
  ///
  /// For a given size, the bitmap is not the one of the bundle itself, but
  /// a copy kept by the bundle: as with a wxBitmap in wxWidgets, which is
  /// copied when changed, the caller may change it (e.g. with
  /// [WxBitmap.setScaleFactor]) without changing the bundle.
  WxBitmap getBitmap( WxSize size )
  {
    final enabled = _enabled;
    if (enabled != null) return _greyed( enabled.getBitmap( size ) );
    if (size == wxDefaultSize) {
      return _bitmap;
    }
    final sz = size;

    // the second bitmap of fromBitmaps()
    if (_bigBitmap != null) {
      if ((_bigBitmap!.getWidth() == sz.x) && (_bigBitmap!.getHeight() == sz.y)) {
        return _bigBitmap!;
      }
    }

    // We know the new pixel size, figure out the scale
    return _derivedBitmap( sz.x, sz.y, null );
  }

  /// Returns the size of the unscaled smallest bitmap (at 100% DPI)
  WxSize getDefaultSize( ) {
    final enabled = _enabled;
    if (enabled != null) return enabled.getDefaultSize();
    // the size at 100% DPI, as in wxWidgets: for a bitmap with a scale
    // factor its size in pixels divided by the scale factor
    return WxSize( _bitmap.getLogicalWidth().round(), _bitmap.getLogicalHeight().round() );
  }

  /// Creates a new bitmap bundle with greyed out bitmaps, as
  /// wxBitmapBundle::MakeDisabled() does in wxWidgets (greyscale)
  WxBitmapBundle makeDisabled( ) {
    final original = _enabled ?? this;
    final bundle = WxBitmapBundle( WxBitmap._disabled( original._bitmap ) );
    bundle._enabled = original;
    return bundle;
  }

  // for a bundle from makeDisabled(): the original bundle and the greyed
  // copies of its bitmaps
  WxBitmapBundle? _enabled;
  final Map<WxBitmap, WxBitmap> _greyedCopies = Map.identity();

  WxBitmap _greyed( WxBitmap bitmap ) =>
      _greyedCopies[bitmap] ??= WxBitmap._disabled( bitmap );

  late WxBitmap _bitmap;
  WxBitmap? _bigBitmap;
  bool _isSVG = false;
  String _svg = "";
  WxSize _defaultSize = WxSize.zero;
}
