// -------------------------------------------------------------
// Purpose:     PDF output for wxDart - WxPDFGraphicsBitmap
// Author:      Robert Roebling
// Created:     25/11/2026
// Copyright:   (c) Robert Roebling
// Licence:     wxWindows licence 3.1
// -------------------------------------------------------------

part of '../../wx_dart.dart';

/// Bitmap for the PDF context. Holds a WxImage. When created from a
/// WxBitmap, the conversion to WxImage is done lazily and asynchronously
/// (WxBitmap.convertToImage() is async in wxDart), see [resolve].
///
/// The image is written into the PDF only once per document, even if it
/// is drawn on many pages.
///
/// Main interface
/// * [WxPDFGraphicsBitmap.fromImage]
/// * [WxPDFGraphicsBitmap.fromBitmap]
/// * [WxPDFGraphicsBitmap.fromJPEG]
/// * [width]
/// * [height]
///
/// Pixel data
/// * [image]
/// * [isResolved]
/// * [resolve]
class WxPDFGraphicsBitmap extends WxGraphicsBitmap {
  WxPDFGraphicsBitmap.fromImage(WxImage image)
      : _pdfImage = image,
        super._defaultConstructor() {
    ownsHandle = false;
  }

  WxPDFGraphicsBitmap.fromBitmap(WxBitmap bitmap)
      : _pdfBitmap = bitmap,
        super._defaultConstructor() {
    ownsHandle = false;
  }

  /// A JPEG image, which goes into the PDF as it is: the file stays small and
  /// nothing is lost or decoded. [data] is the whole JPEG file, [width] and
  /// [height] its size in pixels, [components] 1 for grey and 3 for colour
  /// images. JPEG files with four components (CMYK) are not supported here:
  /// use [WxPDFGraphicsBitmap.fromBitmap].
  ///
  /// ```dart
  /// gc.drawBitmap( WxPDFGraphicsBitmap.fromJPEG( data, 4000, 3000 ), 50, 50, 400, 300 );
  /// ```
  WxPDFGraphicsBitmap.fromJPEG(Uint8List data, int width, int height, { int components = 3 })
      : _pdfJPEG = (data: data, width: width, height: height, components: components),
        super._defaultConstructor() {
    ownsHandle = false;
  }

  WxImage? _pdfImage;
  ({Uint8List data, int width, int height, int components})? _pdfJPEG;
  WxBitmap? _pdfBitmap;

  // per document bookkeeping
  _WxPDFWriter? _pdfWriter;
  int _pdfObjectNumber = 0;
  String _pdfResourceName = '';
  bool _pdfWritten = false;

  WxImage? get image => _pdfImage;

  /// true if the pixel data is available synchronously
  bool get isResolved => _pdfImage != null || _pdfJPEG != null;

  Future<void> resolve() async {
    if (_pdfImage == null && _pdfBitmap != null) {
      _pdfImage = await _pdfBitmap!.convertToImage();
    }
  }

  int get width => _pdfJPEG?.width ?? _pdfImage?.getWidth() ?? _pdfBitmap?.getWidth() ?? 0;
  int get height => _pdfJPEG?.height ?? _pdfImage?.getHeight() ?? _pdfBitmap?.getHeight() ?? 0;

  void _pdfWrite(_WxPDFWriter w) {
    final jpeg = _pdfJPEG;
    if (jpeg != null) {
      w.streamObject(_pdfObjectNumber,
          '/Type /XObject /Subtype /Image /Width ${jpeg.width} /Height ${jpeg.height} '
          '/ColorSpace /${jpeg.components == 1 ? 'DeviceGray' : 'DeviceRGB'} /BitsPerComponent 8 /Filter /DCTDecode',
          jpeg.data, compress: false);
      _pdfWritten = true;
      return;
    }
    final img = _pdfImage;
    if (img == null || !img.isOk()) {
      wxLogError('WxPDFGraphicsBitmap: image data not available, writing placeholder. '
          'Call resolve() before endPage() or use WxPDFGraphicsContext.generate().');
      w.streamObject(_pdfObjectNumber,
          '/Type /XObject /Subtype /Image /Width 1 /Height 1 /ColorSpace /DeviceGray /BitsPerComponent 8',
          const [255]);
      _pdfWritten = true;
      return;
    }
    final width = img.getWidth();
    final height = img.getHeight();
    // copy: getData() may be a view on native memory
    final rgb = Uint8List.fromList(img.getData());
    String smask = '';
    if (img.hasAlpha()) {
      final alpha = img.getAlphaData();
      if (alpha != null) {
        final maskObj = w.allocate();
        w.streamObject(maskObj,
            '/Type /XObject /Subtype /Image /Width $width /Height $height /ColorSpace /DeviceGray /BitsPerComponent 8',
            Uint8List.fromList(alpha));
        smask = ' /SMask $maskObj 0 R';
      }
    }
    w.streamObject(_pdfObjectNumber,
        '/Type /XObject /Subtype /Image /Width $width /Height $height /ColorSpace /DeviceRGB /BitsPerComponent 8$smask',
        rgb);
    _pdfWritten = true;
  }
}
