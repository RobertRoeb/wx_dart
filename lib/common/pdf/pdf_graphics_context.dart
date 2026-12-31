// -------------------------------------------------------------
// Purpose:     PDF output for wxDart - WxPDFGraphicsContext
// Author:      Robert Roebling
// Created:     25/11/2026
// Copyright:   (c) Robert Roebling
// Licence:     wxWindows licence 3.1
// -------------------------------------------------------------
//
// A WxGraphicsContext that writes PDF, written entirely in Dart.
//
// Design:
//  * Inherits only the interface of WxGraphicsContext. It is constructed
//    with _defaultConstructor(), so no native object is ever created, and
//    it overrides every method. nativeHandle is never used.
//    CAUTION: if the code generator adds a method to WxGraphicsContext,
//    it must be added here too, otherwise the inherited version would
//    call C++ with an invalid handle.
//  * User units are PDF points (1/72 inch), origin top left, y down - as
//    on screen. Use scale() for other units.
//  * Pages are written to the WxPDFOutput as soon as they are finished, so
//    memory use does not grow with the number of pages.
//  * Pen, brush and font are kept in Dart and written lazily right before
//    a drawing operation, only when they changed.
//
// Not yet implemented (TODO):
//  * composition modes other than wxCOMPOSITION_OVER
//  * resetClip() only removes clips set after the last pushState()

part of '../../wx_dart.dart';

class _WxPDFGradient {
  _WxPDFGradient.linear(double x1, double y1, double x2, double y2, this.stops)
      : radial = false,
        coords = [x1, y1, x2, y2];
  _WxPDFGradient.radial(double x1, double y1, double x2, double y2, double radius, this.stops)
      : radial = true,
        coords = [x1, y1, 0, x2, y2, radius];

  final bool radial;
  final List<double> coords;
  final List<(WxColour, double)> stops;

  static List<(WxColour, double)> stopsOf(WxGraphicsGradientStops stops) =>
      [for (final stop in stops._stops) (stop.colour, stop.position)];

  /// The opacity if all colours have the same, otherwise null
  double? get alpha {
    final first = _pdfAlpha(stops.first.$1);
    return stops.every((s) => _pdfAlpha(s.$1) == first) ? first : null;
  }

  /// The shading dictionary, of the colours or (as grey) of their opacity
  String shading({bool ofAlpha = false}) {
    String value(WxColour colour) => ofAlpha
        ? _pdfNum(_pdfAlpha(colour))
        : _pdfRGBA(colour).take(3).map((v) => _pdfNum(v / 255)).join(' ');
    // one function for each two neighbours, but none for a sharp edge
    final functions = <String>[];
    final bounds = <String>[];
    for (int i = 1; i < stops.length; i++) {
      final bound = _pdfNum(stops[i].$2);
      if (bound == (bounds.isEmpty ? '0' : bounds.last)) continue;
      functions.add('<< /FunctionType 2 /Domain [0 1] /N 1 '
          '/C0 [${value(stops[i - 1].$1)}] /C1 [${value(stops[i].$1)}] >>');
      bounds.add(bound);
    }
    bounds.removeLast();
    final function = functions.length == 1
        ? functions.single
        : '<< /FunctionType 3 /Domain [0 1] /Functions [${functions.join(' ')}] '
            '/Bounds [${bounds.join(' ')}] /Encode [${functions.map((_) => '0 1').join(' ')}] >>';
    return '<< /ShadingType ${radial ? 3 : 2} /ColorSpace /${ofAlpha ? 'DeviceGray' : 'DeviceRGB'} '
        '/Coords [${coords.map(_pdfNum).join(' ')}] /Function $function /Extend [true true] >>';
  }
}

class _WxPDFState {
  _WxPDFState();

  // pen
  bool penVisible = false;
  WxColour penColour = WxColour(0, 0, 0);
  double penWidth = 1.0;
  int penStyle = wxPENSTYLE_SOLID;
  int penCap = wxCAP_ROUND;
  int penJoin = wxJOIN_MITER;
  _WxPDFGradient? penGradient;

  // brush
  bool brushVisible = false;
  WxColour brushColour = WxColour(255, 255, 255);
  _WxPDFGradient? brushGradient;

  // text
  WxPDFFont font = WxPDFFont('Helvetica', 10);
  WxColour textColour = WxColour(0, 0, 0);

  // transformation relative to the page's base system (top left, y down)
  _WxPDFMatrix matrix = _WxPDFMatrix.identity;

  // number of entries in _pdfClipMatrices when this state was pushed
  int clipCount = 0;

  _WxPDFState copy() => _WxPDFState()
    ..penVisible = penVisible
    ..penColour = penColour
    ..penWidth = penWidth
    ..penStyle = penStyle
    ..penCap = penCap
    ..penJoin = penJoin
    ..penGradient = penGradient
    ..brushVisible = brushVisible
    ..brushColour = brushColour
    ..brushGradient = brushGradient
    ..font = font
    ..textColour = textColour
    ..matrix = matrix
    ..clipCount = clipCount;
}

/// A [WxGraphicsContext] that writes a PDF, in all ports and without any
/// other library. Code that draws on the screen with a [WxGraphicsContext]
/// draws into a PDF, too.
///
/// Coordinates are points (1/72 inch) from the top left corner of the page,
/// y goes down as on the screen. An A4 page is about 595 x 842 points.
///
/// [generate] makes the whole document and calls a function for every page.
/// This writes one A4 page with "Hello World", a rectangle and, centred at
/// the bottom, the page number:
///
/// ```dart
/// Future<Uint8List> createHelloWorldPDF() async
/// {
///   const pageCount = 1;
///   final out = WxPDFUint8ListOutput();
///   final pdf = WxPDFGraphicsContext( out, title: "Hello World" );
///
///   await pdf.generate(
///     pageCount: pageCount,
///     renderPage: (gc, page) {
///       // text: x and y are its top left corner
///       gc.setPDFFont( WxPDFFont.std( size: 24, bold: true ), wxBLACK );
///       gc.drawText( "Hello World", 72, 72 );
///
///       // a rectangle: the pen draws the outline, the brush fills it
///       gc.setPen( WxPen( WxColour( 0, 70, 160 ), width: 2 ) );
///       gc.setBrush( WxBrush( WxColour( 220, 235, 255 ) ) );
///       gc.drawRectangle( 72, 120, 200, 100 );
///
///       // the page number: pages are counted from 0
///       final text = "Page ${page + 1} of $pageCount";
///       gc.setPDFFont( WxPDFFont.std( size: 10 ), wxBLACK );
///       final extent = gc.getPreciseTextExtent( text );
///       gc.drawText( text, (gc.pageWidth - extent.width) / 2, gc.pageHeight - 50 );
///     }
///   );
///
///   return out.result;
/// }
/// ```
///
/// With a higher `pageCount`, the function is called for every page: use
/// `page` to decide what to draw. Pen, brush, font and transformations
/// start anew on each page.
///
/// Save or share the result with [wxExportDocument]:
///
/// ```dart
/// final Uint8List data = await createHelloWorldPDF();
/// await wxExportDocument( this, data, "hello.pdf", mimeType: "application/pdf" );
/// ```
///
/// For other units, scale the context. All that follows is in millimetres,
/// also the width of the pen and the size of the font:
///
/// ```dart
/// gc.scale( 72 / 25.4, 72 / 25.4 );
/// gc.setPenWithConstantColour( wxBLACK, width: 0.5 );
/// gc.drawRectangle( 20, 20, 100, 50 );
/// ```
///
/// The standard fonts have the characters of Western European languages.
/// See [WxPDFTrueTypeFont] and [registerFont] for embedding others.
///
/// Main interface
/// * [WxPDFGraphicsContext.new]
/// * [generate]
/// * [close]
/// * [output]
///
/// Document information
/// * [title]
/// * [author]
/// * [subject]
/// * [creator]
///
/// Pages
/// * [paperSize]
/// * [startDoc]
/// * [startPage]
/// * [endPage]
/// * [endDoc]
/// * [pageCount]
/// * [pageWidth]
/// * [pageHeight]
///
/// Fonts
/// * [setPDFFont]
/// * [pdfFont]
/// * [setFont]
/// * [registerFont]
/// * [registerFallbackFont]
///
/// Text
/// * [drawText]
/// * [drawTextWithOffsets]
/// * [getTextExtent]
/// * [getPreciseTextExtent]
///
/// Pen (outlines)
/// * [setPen]
/// * [setPenWithConstantColour]
/// * [setPenWithLinearGradient]
/// * [setPenWithRadialGradient]
///
/// Brush (fillings)
/// * [setBrush]
/// * [setBrushWithLinearGradient]
/// * [setBrushWithRadialGradient]
///
/// Shapes
/// * [drawRectangle]
/// * [drawRoundedRectangle]
/// * [drawEllipse]
/// * [strokeLine]
/// * [strokeLines]
///
/// Paths
/// * [createPath]
/// * [strokePath]
/// * [fillPath]
/// * [drawPath]
///
/// Bitmaps
/// * [createBitmap]
/// * [createBitmapFromImage]
/// * [drawBitmap]
///
/// Transformation and clipping
/// * [translate]
/// * [scale]
/// * [rotate]
/// * [clip]
/// * [resetClip]
/// * [pushState]
/// * [popState]
class WxPDFGraphicsContext extends WxGraphicsContext {
  /// [deflate] compresses the streams of the PDF (page contents, images,
  /// fonts). Without it the PDF is valid but larger, often several times.
  ///
  /// wxDart Native and wxDart Flutter (not on the web) can use zlib from
  /// dart:io (wxDart Native also offers `wxPDFDeflate` for this):
  ///
  /// ```dart
  /// import 'dart:io';
  ///
  /// final gc = WxPDFGraphicsContext( out, deflate: (data) => zlib.encode(data) );
  /// ```
  ///
  /// dart:io does not exist in the browser. In wxDart Web (and in all
  /// ports alike) the pure Dart package
  /// [archive](https://pub.dev/packages/archive) can compress. Only the
  /// encoder that is used ends up in the compiled app:
  ///
  /// ```dart
  /// import 'package:archive/archive.dart';
  ///
  /// final gc = WxPDFGraphicsContext( out, deflate: (data) => ZLibEncoder().encode(data) );
  /// ```
  WxPDFGraphicsContext(
    WxPDFOutput output, {
    this.paperSize = WxPDFPaperSize.a4,
    this.title = '',
    this.author = '',
    this.subject = '',
    this.creator = 'wxDart',
    List<int> Function(List<int> data)? deflate,
  })  : _pdfWriter = _WxPDFWriter(output, deflate),
        super._defaultConstructor() {
    ownsHandle = false;
  }

  /// Default page size, used when startPage() is called with 0, 0.
  WxPDFPaperSize paperSize;
  String title;
  String author;
  String subject;
  String creator;

  final _WxPDFWriter _pdfWriter;
  WxPDFOutput get output => _pdfWriter.output;

  // document state
  bool _pdfDocStarted = false;
  bool _pdfDocEnded = false;
  int _pdfCatalogObj = 0;
  int _pdfPagesObj = 0;
  int _pdfInfoObj = 0;
  final List<int> _pdfPageObjs = [];
  // The keys are the base font name of a standard font, or the
  // WxPDFTrueTypeFont of an embedded one
  final Map<Object, int> _pdfFontObjs = {}; // -> object
  final Map<Object, String> _pdfFontRes = {}; // -> /F1
  final Map<WxPDFTrueTypeFont, _WxPDFEmbeddedFont> _pdfEmbeddedFonts = {};
  // set with registerFont()
  final List<({String faceName, bool bold, bool italic, WxPDFTrueTypeFont font})> _pdfRegisteredFonts = [];
  final List<WxPDFTrueTypeFont> _pdfFallbackFonts = []; // registerFallbackFont()
  final Map<String, int> _pdfGStateObjs = {}; // /GS1 -> object
  final Map<String, String> _pdfGStateRes = {}; // "CA 0.5" -> /GS1
  final Map<String, String> _pdfGStateDicts = {}; // /GS1 -> dictionary
  final Map<String, (String, int)> _pdfPatterns = {}; // dictionary -> /P1, object
  final Map<String, String> _pdfMasks = {}; // see _pdfMask
  int _pdfImageCount = 0;

  // page state
  bool _pdfInPage = false;
  double _pdfPageWidth = 0;
  double _pdfPageHeight = 0;
  StringBuffer _pdfContent = StringBuffer();
  final Set<Object> _pdfPageFonts = {};
  final Set<String> _pdfPageGStates = {};
  final Set<(String, int)> _pdfPagePatterns = {};
  final List<WxPDFGraphicsBitmap> _pdfPageImages = [];
  bool _pdfPageUsesAlpha = false;

  // graphics state
  _WxPDFState _pdfState = _WxPDFState();
  final List<_WxPDFState> _pdfStateStack = [];
  final List<_WxPDFMatrix> _pdfClipMatrices = [];
  // what has been written to the content stream (null = unknown)
  String? _pdfEmittedStroke;
  String? _pdfEmittedFill;

  int get pageCount => _pdfPageObjs.length;
  double get pageWidth => _pdfPageWidth;
  double get pageHeight => _pdfPageHeight;

  // ------------------------------------------------------------------
  // asynchronous driver
  // ------------------------------------------------------------------

  /// Generates a complete document. [renderPage] is called for every page
  /// (page index from 0 to pageCount - 1, like [paperSizeForPage]) between
  /// startPage() and endPage(). [onProgress] counts the pages written so far
  /// (1 after the first page), for "page 1 of 3". Between pages
  /// control returns to the event loop, so the UI stays responsive and
  /// [onProgress] can update a progress dialog ("printed page 1 of 399").
  ///
  /// Returns false if cancelled via [isCancelled]; the PDF is then still
  /// valid and contains the pages written so far.
  ///
  /// Three pages, of which the second is in landscape format:
  ///
  /// ```dart
  /// bool cancelled = false;   // set to true by a button
  ///
  /// final completed = await pdf.generate(
  ///   pageCount: 3,
  ///   paperSizeForPage: (page) => page == 1 ? WxPDFPaperSize.a4.landscape : WxPDFPaperSize.a4,
  ///   renderPage: (gc, page) {
  ///     gc.setPDFFont( WxPDFFont.std( size: 12 ), wxBLACK );
  ///     gc.drawText( "Page ${page + 1}", 72, 72 );
  ///   },
  ///   onProgress: (progress) => setStatusText( progress.message ),
  ///   isCancelled: () => cancelled,
  /// );
  /// ```
  Future<bool> generate({
    required int pageCount,
    required FutureOr<void> Function(WxPDFGraphicsContext gc, int page) renderPage,
    void Function(WxPDFProgress progress)? onProgress,
    bool Function()? isCancelled,
    WxPDFPaperSize Function(int page)? paperSizeForPage,
  }) async {
    startDoc(title);
    bool completed = true;
    for (int page = 0; page < pageCount; page++) {
      if (isCancelled != null && isCancelled()) {
        completed = false;
        break;
      }
      final paper = paperSizeForPage?.call(page) ?? paperSize;
      startPage(paper.width, paper.height);
      await renderPage(this, page);
      for (final bitmap in _pdfPageImages) {
        await bitmap.resolve();
      }
      endPage();
      onProgress?.call(WxPDFProgress(page + 1, pageCount));
      await output.flush();
      // Let the event loop run (repaint progress dialog, handle cancel
      // button). Not Duration.zero: in wxDart Flutter on macOS mouse clicks
      // would only arrive after the last page.
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    await close();
    return completed;
  }

  /// Ends the document (if not yet done) and closes the output.
  Future<void> close() async {
    if (_pdfDocStarted && !_pdfDocEnded) endDoc();
    await output.close();
  }

  // ------------------------------------------------------------------
  // document and pages
  // ------------------------------------------------------------------

  @override
  void startDoc(String message) {
    if (_pdfDocStarted) return;
    _pdfDocStarted = true;
    if (title.isEmpty) title = message;
    _pdfWriter.header();
    _pdfCatalogObj = _pdfWriter.allocate();
    _pdfPagesObj = _pdfWriter.allocate();
    _pdfInfoObj = _pdfWriter.allocate();
  }

  @override
  void endDoc() {
    if (!_pdfDocStarted) startDoc(title);
    if (_pdfDocEnded) return;
    if (_pdfInPage) endPage();
    final w = _pdfWriter;
    if (_pdfPageObjs.isEmpty) {
      // a PDF needs at least one page
      startPage(0, 0);
      endPage();
    }
    _pdfFontObjs.forEach((key, obj) {
      final embedded = _pdfEmbeddedFonts[key];
      if (embedded != null) {
        embedded.write(w, obj);
        return;
      }
      w.object(obj, '<< /Type /Font /Subtype /Type1 /BaseFont /$key /Encoding /WinAnsiEncoding >>');
    });
    _pdfGStateObjs.forEach((res, obj) {
      w.object(obj, '<< /Type /ExtGState ${_pdfGStateDicts[res]} >>');
    });
    final kids = _pdfPageObjs.map((o) => '$o 0 R').join(' ');
    w.object(_pdfPagesObj, '<< /Type /Pages /Kids [$kids] /Count ${_pdfPageObjs.length} >>');
    w.object(_pdfCatalogObj, '<< /Type /Catalog /Pages $_pdfPagesObj 0 R >>');
    final info = StringBuffer('<< /Producer ${_pdfTextString('wxDart PDF')}');
    if (title.isNotEmpty) info.write(' /Title ${_pdfTextString(title)}');
    if (author.isNotEmpty) info.write(' /Author ${_pdfTextString(author)}');
    if (subject.isNotEmpty) info.write(' /Subject ${_pdfTextString(subject)}');
    if (creator.isNotEmpty) info.write(' /Creator ${_pdfTextString(creator)}');
    info.write(' /CreationDate ${_pdfDate(DateTime.now())} >>');
    w.object(_pdfInfoObj, info.toString());
    w.trailer(_pdfCatalogObj, _pdfInfoObj);
    _pdfDocEnded = true;
  }

  /// Width and height in points; 0, 0 means [paperSize].
  ///
  /// Only needed without [generate], e.g. if the number of pages is not
  /// known before:
  ///
  /// ```dart
  /// final pdf = WxPDFGraphicsContext( out );
  /// pdf.startDoc( "Hello World" );
  /// pdf.startPage( 0, 0 );
  /// pdf.drawText( "Hello World", 72, 72 );
  /// pdf.endPage();
  /// await pdf.close();   // also ends the document
  /// ```
  @override
  void startPage(double width, double height) {
    if (!_pdfDocStarted) startDoc(title);
    if (_pdfInPage) endPage();
    _pdfInPage = true;
    _pdfPageWidth = width > 0 ? width : paperSize.width;
    _pdfPageHeight = height > 0 ? height : paperSize.height;
    _pdfContent = StringBuffer();
    _pdfPageFonts.clear();
    _pdfPageGStates.clear();
    _pdfPagePatterns.clear();
    _pdfPageImages.clear();
    _pdfPageUsesAlpha = false;
    _pdfState = _WxPDFState();
    _pdfStateStack.clear();
    _pdfClipMatrices.clear();
    _pdfEmittedStroke = null;
    _pdfEmittedFill = null;
    // base system: origin top left, y axis down
    _pdfContent.write('1 0 0 -1 0 ${_pdfNum(_pdfPageHeight)} cm\n');
  }

  @override
  void endPage() {
    if (!_pdfInPage) return;
    _pdfInPage = false;
    // balance q/Q
    final open = _pdfClipMatrices.length + _pdfStateStack.length;
    for (int i = 0; i < open; i++) {
      _pdfContent.write('Q\n');
    }
    final w = _pdfWriter;

    for (final bitmap in _pdfPageImages) {
      if (!bitmap._pdfWritten) bitmap._pdfWrite(w);
    }

    final contentObj = w.allocate();
    w.streamObject(contentObj, '', latin1.encode(_pdfContent.toString()));

    final res = StringBuffer('<< /ProcSet [/PDF /Text /ImageB /ImageC]');
    if (_pdfPageFonts.isNotEmpty) {
      res.write(' /Font <<');
      for (final key in _pdfPageFonts) {
        res.write(' /${_pdfFontRes[key]} ${_pdfFontObjs[key]} 0 R');
      }
      res.write(' >>');
    }
    if (_pdfPageImages.isNotEmpty) {
      res.write(' /XObject <<');
      for (final bitmap in _pdfPageImages) {
        res.write(' /${bitmap._pdfResourceName} ${bitmap._pdfObjectNumber} 0 R');
      }
      res.write(' >>');
    }
    if (_pdfPageGStates.isNotEmpty) {
      res.write(' /ExtGState <<');
      for (final gs in _pdfPageGStates) {
        res.write(' /$gs ${_pdfGStateObjs[gs]} 0 R');
      }
      res.write(' >>');
    }
    if (_pdfPagePatterns.isNotEmpty) {
      res.write(' /Pattern <<');
      for (final (name, obj) in _pdfPagePatterns) {
        res.write(' /$name $obj 0 R');
      }
      res.write(' >>');
    }
    res.write(' >>');

    final pageObj = w.allocate();
    w.object(pageObj,
        '<< /Type /Page /Parent $_pdfPagesObj 0 R /MediaBox [0 0 ${_pdfNum(_pdfPageWidth)} ${_pdfNum(_pdfPageHeight)}] '
        '/Resources $res /Contents $contentObj 0 R >>');
    _pdfPageObjs.add(pageObj);
    _pdfContent = StringBuffer();
  }

  @override
  void flush() {
    // Nothing to do: pages are written in endPage(). Use generate() or
    // output.flush() for flushing a file.
  }

  // ------------------------------------------------------------------
  // pen, brush, font
  // ------------------------------------------------------------------

  @override
  void setFont(WxFont? font, WxColour colour) {
    _pdfState.font = font == null ? WxPDFFont('Helvetica', 10) : _pdfFontFor(font);
    _pdfState.textColour = colour;
  }

  /// Embeds [font] for every [WxFont] with this face name that is set with
  /// [setFont]. Call it once per font file, before drawing:
  ///
  /// ```dart
  /// gc.registerFont( regular );   // "Liberation Serif"
  /// gc.registerFont( bold );      // the same family, bold
  /// ...
  /// gc.setFont( WxFont( 12, faceName: "Liberation Serif", weight: wxFONTWEIGHT_BOLD ), wxBLACK );
  /// ```
  ///
  /// [faceName], [bold] and [italic] are taken from the font if not given. Set
  /// [faceName] to use the font in place of another one, e.g. "Arial" for
  /// Liberation Sans. If a style is not registered, the closest one of the
  /// family is used (it is not made bold or slanted). A [WxFont] with
  /// another or no face name uses the standard fonts.
  void registerFont(WxPDFTrueTypeFont font, {String? faceName, bool? bold, bool? italic}) {
    final entry = (
      faceName: (faceName ?? font.familyName).toLowerCase(),
      bold: bold ?? font.isBold,
      italic: italic ?? font.isItalic,
      font: font,
    );
    _pdfRegisteredFonts.removeWhere((e) =>
        e.faceName == entry.faceName && e.bold == entry.bold && e.italic == entry.italic);
    _pdfRegisteredFonts.add(entry);
  }

  /// Uses [font] for characters that the font set with [setFont] lacks, be
  /// it a registered or a standard font (which writes them as '?'). Call it
  /// for every font to use, in the order they are to be asked; fonts of the
  /// same family in other styles count as one, the closest style is taken.
  /// Only the characters used are embedded, nothing if there are none.
  ///
  /// ```dart
  /// gc.registerFallbackFont( dejaVuSans );      // symbols
  /// gc.registerFallbackFont( dejaVuSansBold );  // for bold text
  /// ```
  ///
  /// With [setPDFFont], see [WxPDFFont.fallbacks].
  void registerFallbackFont(WxPDFTrueTypeFont font) {
    if (!_pdfFallbackFonts.contains(font)) _pdfFallbackFonts.add(font);
  }

  List<WxPDFTrueTypeFont> _pdfFallbacksFor(bool bold, bool italic) {
    int score(WxPDFTrueTypeFont f) => (f.isBold == bold ? 2 : 0) + (f.isItalic == italic ? 1 : 0);
    final best = <String, WxPDFTrueTypeFont>{}; // keeps the order
    for (final f in _pdfFallbackFonts) {
      final family = f.familyName.toLowerCase();
      final known = best[family];
      if (known == null || score(f) > score(known)) best[family] = f;
    }
    return best.values.toList();
  }

  WxPDFFont _pdfFontFor(WxFont font) {
    final fallbacks = _pdfFallbackFonts.isEmpty
        ? const <WxPDFTrueTypeFont>[]
        : _pdfFallbacksFor(font.getWeight() >= wxFONTWEIGHT_SEMIBOLD, font.getStyle() != wxFONTSTYLE_NORMAL);
    if (_pdfRegisteredFonts.isNotEmpty) {
      final faceName = font.getFaceName().toLowerCase();
      final bold = font.getWeight() >= wxFONTWEIGHT_SEMIBOLD;
      final italic = font.getStyle() != wxFONTSTYLE_NORMAL;
      WxPDFTrueTypeFont? best;
      int bestScore = -1;
      for (final e in _pdfRegisteredFonts) {
        if (e.faceName != faceName) continue;
        final score = (e.bold == bold ? 2 : 0) + (e.italic == italic ? 1 : 0);
        if (score > bestScore) {
          bestScore = score;
          best = e.font;
        }
      }
      if (best != null) return WxPDFFont.trueType(best, font.getPointSize().toDouble(), fallbacks: fallbacks);
    }
    return WxPDFFont(_wxPDFStdFontNameFor(font), font.getPointSize().toDouble(), fallbacks: fallbacks);
  }

  /// Sets one of the standard fonts or an embedded font directly, no WxFont
  /// (and no native code) needed.
  void setPDFFont(WxPDFFont font, WxColour colour) {
    _pdfState.font = font;
    _pdfState.textColour = colour;
  }

  WxPDFFont get pdfFont => _pdfState.font;

  @override
  WxSize getTextExtent(String text) {
    final e = getPreciseTextExtent(text);
    return WxSize(e.width.ceil(), e.height.ceil());
  }

  /// Unrounded text extent in user units. Lines are separated by '\n'.
  ({double width, double height, double descent}) getPreciseTextExtent(String text) {
    final font = _pdfState.font;
    final lines = text.split('\n');
    double width = 0;
    for (final line in lines) {
      width = max(width, font.lineWidth(line));
    }
    return (width: width, height: lines.length * font.lineHeight, descent: font.descent);
  }

  @override
  void setPen(WxPen pen) {
    final s = _pdfState;
    s.penVisible = pen.style != wxPENSTYLE_TRANSPARENT;
    s.penColour = pen.colour;
    s.penWidth = pen.width.toDouble();
    s.penStyle = pen.style;
    s.penCap = pen.capStyle;
    s.penJoin = pen.joinStyle;
    s.penGradient = null;
  }

  @override
  void setPenWithConstantColour(WxColour colour,
      {double width = 1.0, int style = wxPENSTYLE_SOLID, int cap = wxCAP_ROUND, int join = wxJOIN_MITER}) {
    final s = _pdfState;
    s.penVisible = style != wxPENSTYLE_TRANSPARENT;
    s.penColour = colour;
    s.penWidth = width;
    s.penStyle = style;
    s.penCap = cap;
    s.penJoin = join;
    s.penGradient = null;
  }

  @override
  void setPenWithLinearGradient(double x1, double y1, double x2, double y2, WxColour colour1, WxColour colour2,
      {double width = 1.0, int style = wxPENSTYLE_SOLID, int cap = wxCAP_ROUND, int join = wxJOIN_MITER}) {
    setPenWithConstantColour(colour1, width: width, style: style, cap: cap, join: join);
    _pdfState.penGradient = _WxPDFGradient.linear(x1, y1, x2, y2, [(colour1, 0), (colour2, 1)]);
  }

  @override
  void setPenWithRadialGradient(double startX, double startY, double endX, double endY, double radius,
      WxColour outerColour, WxColour innerColour,
      {double width = 1.0, int style = wxPENSTYLE_SOLID, int cap = wxCAP_ROUND, int join = wxJOIN_MITER}) {
    setPenWithConstantColour(innerColour, width: width, style: style, cap: cap, join: join);
    _pdfState.penGradient =
        _WxPDFGradient.radial(startX, startY, endX, endY, radius, [(innerColour, 0), (outerColour, 1)]);
  }

  @override
  void setBrush(WxBrush brush) {
    _pdfState.brushVisible = brush.style != wxBRUSHSTYLE_TRANSPARENT;
    _pdfState.brushColour = brush.colour;
    _pdfState.brushGradient = null;
    // TODO: hatch brush styles as tiling patterns
  }

  // (Without @override, as the curves of WxPDFGraphicsPath: in wxDart Native
  // these two are in an extension of WxGraphicsContext.)

  // ignore: annotate_overrides
  void setBrushWithLinearGradient(double x1, double y1, double x2, double y2, WxGraphicsGradientStops stops) {
    setBrush(WxBrush(stops.getEndColour()));
    if (x1 == x2 && y1 == y2) return;
    _pdfState.brushGradient = _WxPDFGradient.linear(x1, y1, x2, y2, _WxPDFGradient.stopsOf(stops));
  }

  // ignore: annotate_overrides
  void setBrushWithRadialGradient(
      double startX, double startY, double endX, double endY, double radius, WxGraphicsGradientStops stops) {
    setBrush(WxBrush(stops.getEndColour()));
    if (radius <= 0) return;
    _pdfState.brushGradient =
        _WxPDFGradient.radial(startX, startY, endX, endY, radius, _WxPDFGradient.stopsOf(stops));
  }

  @override
  bool setCompositionMode(int mode) {
    // PDF's default blend mode /Normal is wxCOMPOSITION_OVER.
    // TODO: some modes map to PDF blend modes, the Porter-Duff ones do not.
    return mode == wxCOMPOSITION_OVER;
  }

  // ------------------------------------------------------------------
  // bitmaps and paths
  // ------------------------------------------------------------------

  @override
  WxPDFGraphicsBitmap createBitmap(WxBitmap bitmap) => WxPDFGraphicsBitmap.fromBitmap(bitmap);

  @override
  WxPDFGraphicsBitmap createBitmapFromImage(WxImage image) => WxPDFGraphicsBitmap.fromImage(image);

  @override
  WxPDFGraphicsPath createPath() => WxPDFGraphicsPath();

  // ------------------------------------------------------------------
  // clipping, state, transformation
  // ------------------------------------------------------------------

  @override
  void clip(double x, double y, double width, double height) {
    if (!_pdfCheckPage('clip')) return;
    _pdfClipMatrices.add(_pdfState.matrix);
    _pdfContent.write('q ${_pdfNum(x)} ${_pdfNum(y)} ${_pdfNum(width)} ${_pdfNum(height)} re W n\n');
  }

  /// Removes all clip regions set since the last pushState() (PDF cannot
  /// remove a clip region other than by restoring a saved state).
  @override
  void resetClip() {
    if (!_pdfCheckPage('resetClip')) return;
    final base = _pdfState.clipCount;
    if (_pdfClipMatrices.length <= base) return;
    final matrixAtClip = _pdfClipMatrices[base];
    for (int i = _pdfClipMatrices.length; i > base; i--) {
      _pdfContent.write('Q\n');
    }
    _pdfClipMatrices.removeRange(base, _pdfClipMatrices.length);
    _pdfStateLost();
    // re-establish the transformation that was set after the first clip
    final delta = _pdfState.matrix.times(matrixAtClip.inverted());
    if (!delta.isIdentity) _pdfContent.write(delta.toPdf());
  }

  @override
  void pushState() {
    if (!_pdfCheckPage('pushState')) return;
    _pdfContent.write('q\n');
    _pdfStateStack.add(_pdfState);
    _pdfState = _pdfState.copy()..clipCount = _pdfClipMatrices.length;
  }

  @override
  void popState() {
    if (!_pdfCheckPage('popState')) return;
    if (_pdfStateStack.isEmpty) {
      wxLogError('WxPDFGraphicsContext.popState() without pushState()');
      return;
    }
    final base = _pdfState.clipCount;
    for (int i = _pdfClipMatrices.length; i > base; i--) {
      _pdfContent.write('Q\n');
    }
    _pdfClipMatrices.removeRange(base, _pdfClipMatrices.length);
    _pdfContent.write('Q\n');
    _pdfState = _pdfStateStack.removeLast();
    _pdfStateLost();
  }

  @override
  void rotate(double angle) {
    final c = cos(angle), s = sin(angle);
    _pdfConcat(_WxPDFMatrix(c, s, -s, c, 0, 0));
  }

  @override
  void translate(double x, double y) => _pdfConcat(_WxPDFMatrix(1, 0, 0, 1, x, y));

  @override
  void scale(double xScale, double yScale) => _pdfConcat(_WxPDFMatrix(xScale, 0, 0, yScale, 0, 0));

  void _pdfConcat(_WxPDFMatrix m) {
    if (!_pdfCheckPage('transform')) return;
    _pdfState.matrix = m.times(_pdfState.matrix);
    _pdfContent.write(m.toPdf());
  }

  // ------------------------------------------------------------------
  // drawing
  // ------------------------------------------------------------------

  @override
  void strokePath(WxGraphicsPath path) {
    final p = _pdfCheckPath(path, 'strokePath');
    if (p == null || !_pdfState.penVisible) return;
    _pdfStroke(p.pdfOperators);
  }

  @override
  void fillPath(WxGraphicsPath path, { int fillStyle = wxODDEVEN_RULE }) {
    final p = _pdfCheckPath(path, 'fillPath');
    if (p == null || !_pdfState.brushVisible) return;
    _pdfFill(p.pdfOperators, fillStyle);
  }

  @override
  void drawPath(WxGraphicsPath path, { int fillStyle = wxODDEVEN_RULE }) {
    final p = _pdfCheckPath(path, 'drawPath');
    if (p == null) return;
    _pdfPaint(p._pdfOps.toString(), fillStyle: fillStyle);
  }

  @override
  void strokeLine(double x1, double y1, double x2, double y2) {
    if (!_pdfCheckPage('strokeLine') || !_pdfState.penVisible) return;
    _pdfStroke('${_pdfNum(x1)} ${_pdfNum(y1)} m ${_pdfNum(x2)} ${_pdfNum(y2)} l ');
  }

  @override
  void strokeLines(List<WxRealPoint> lines) {
    if (!_pdfCheckPage('strokeLines') || !_pdfState.penVisible || lines.length < 2) return;
    final sb = StringBuffer('${_pdfNum(lines[0].x)} ${_pdfNum(lines[0].y)} m\n');
    for (int i = 1; i < lines.length; i++) {
      sb.write('${_pdfNum(lines[i].x)} ${_pdfNum(lines[i].y)} l\n');
    }
    _pdfStroke(sb.toString());
  }

  @override
  void drawEllipse(double x, double y, double width, double height) {
    final p = WxPDFGraphicsPath()..addEllipse(x, y, width, height);
    if (_pdfCheckPage('drawEllipse')) _pdfPaint(p.pdfOperators);
  }

  @override
  void drawRectangle(double x, double y, double width, double height) {
    if (_pdfCheckPage('drawRectangle')) {
      _pdfPaint('${_pdfNum(x)} ${_pdfNum(y)} ${_pdfNum(width)} ${_pdfNum(height)} re\n');
    }
  }

  @override
  void drawRoundedRectangle(double x, double y, double width, double height, double radius) {
    final p = WxPDFGraphicsPath()..addRoundedRectangle(x, y, width, height, radius);
    if (_pdfCheckPage('drawRoundedRectangle')) _pdfPaint(p.pdfOperators);
  }

  @override
  void drawBitmap(WxGraphicsBitmap bitmap, double x, double y, double width, double height) {
    if (!_pdfCheckPage('drawBitmap')) return;
    if (bitmap is! WxPDFGraphicsBitmap) {
      wxLogError('WxPDFGraphicsContext.drawBitmap: bitmap was not created by a WxPDFGraphicsContext');
      return;
    }
    if (!identical(bitmap._pdfWriter, _pdfWriter)) {
      // first use in this document
      bitmap._pdfWriter = _pdfWriter;
      bitmap._pdfObjectNumber = _pdfWriter.allocate();
      bitmap._pdfResourceName = 'Im${++_pdfImageCount}';
      bitmap._pdfWritten = false;
    }
    if (!_pdfPageImages.contains(bitmap)) _pdfPageImages.add(bitmap);
    // map the image's unit square so that its first row is at the top (y)
    _pdfContent.write('q ${_pdfNum(width)} 0 0 ${_pdfNum(-height)} ${_pdfNum(x)} ${_pdfNum(y + height)} cm '
        '/${bitmap._pdfResourceName} Do Q\n');
  }

  /// (x, y) is the top left corner of the text, as in wx. '\n' starts a new line.
  @override
  void drawText(String text, double x, double y) {
    if (!_pdfCheckPage('drawText') || text.isEmpty) return;
    final font = _pdfState.font;
    if ((font.trueTypeFont != null && text.runes.any(_WxPDFMarks.isMark)) ||
        text.split('\n').any((line) => font._pdfSplit(line) != null)) {
      // accents are placed on their letters, or there are several fonts
      var top = y;
      for (final line in text.split('\n')) {
        drawTextWithOffsets(line, x, top, const []);
        top += font.lineHeight;
      }
      return;
    }
    final sb = StringBuffer(_pdfBeginText(font));
    var baseline = y + font.ascent;
    for (final line in text.split('\n')) {
      if (line.isNotEmpty) {
        // the text matrix flips y back, otherwise glyphs would be upside down
        sb.write('1 0 0 -1 ${_pdfNum(x)} ${_pdfNum(baseline)} Tm ${_pdfEncode(font, line)} Tj\n');
      }
      baseline += font.lineHeight;
    }
    sb.write('ET\n');
    _pdfContent.write(sb);
  }

  /// Draws a line of text with every character at the position given by the
  /// caller, for kerning, character spacing or a layout computed elsewhere.
  ///
  /// (x, y) is the top left corner as in [drawText]. [offsets] has the
  /// distance from [x] for every character (code point, not UTF-16 unit; if
  /// there are fewer, the rest follows with the widths of the font). [scale]
  /// stretches the characters horizontally, not the offsets.
  ///
  /// Combining accents (U+0300 to U+036F) are placed on the letter before
  /// them, whatever their offset, if the font is a [WxPDFTrueTypeFont] that
  /// has them.
  ///
  /// Characters the font lacks come from its [WxPDFFont.fallbacks], on the
  /// same baseline.
  ///
  /// The text stays one piece in the PDF (one per font), so that it can be searched and
  /// copied as with [drawText].
  ///
  /// ```dart
  /// gc.drawTextWithOffsets( "AVA", 50, 50, [0, 7.5, 14.8] );
  /// ```
  void drawTextWithOffsets(String text, double x, double y, List<double> offsets, {double scale = 1}) {
    if (!_pdfCheckPage('drawTextWithOffsets') || text.isEmpty || scale <= 0) return;
    final font = _pdfState.font;
    if (font.size <= 0) return;
    final split = font._pdfSplit(text);
    if (split != null) {
      _pdfDrawSplit(split, x, y + font.ascent, offsets, scale);
      _pdfState.font = font;
      return;
    }
    // pieces with the widths of the font, moves in between in 1/1000 of the
    // font size (positive: to the left)
    final pieces = StringBuffer();
    final piece = StringBuffer();
    bool moved = false;
    double position = 0;
    void flush() {
      if (piece.isEmpty) return;
      pieces.write(_pdfEncode(font, piece.toString()));
      piece.clear();
    }

    void moveTo(double x) {
      final move = (x - position) * 1000 / (font.size * scale);
      if (move.abs() < 0.5) return;
      flush();
      pieces.write(' ${_pdfNum(-move)} ');
      moved = true;
      position = x;
    }

    final trueType = font.trueTypeFont;
    final codePoints = text.runes.toList();
    _WxPDFMarks? marks; // for the accents of the last letter
    double letter = 0; // its position
    for (int index = 0; index < codePoints.length; index++) {
      final cp = codePoints[index];
      final character = String.fromCharCode(cp);
      final width = font.lineWidth(character) * scale;
      if (trueType != null && _WxPDFMarks.isMark(cp)) {
        // an accent goes on its letter; the text goes on behind the letter
        final place = marks?.place(cp);
        if (place != null) {
          final next = position;
          final unit = font.size / trueType.unitsPerEm;
          moveTo(letter + place.$1 * unit * scale);
          flush();
          final rise = _pdfNum(place.$2 * unit);
          moved = true;
          if (rise == '0') {
            pieces.write(_pdfEncode(font, character));
          } else {
            pieces.write('] TJ $rise Ts [${_pdfEncode(font, character)}] TJ 0 Ts [');
          }
          position += width;
          moveTo(next);
          continue;
        }
      }
      if (index < offsets.length) moveTo(offsets[index]);
      if (trueType != null && !_WxPDFMarks.isMark(cp)) {
        marks = null;
        if (index + 1 < codePoints.length && _WxPDFMarks.isMark(codePoints[index + 1])) {
          letter = position;
          int glyph = trueType.glyphOf(cp);
          if (cp == 0x69 || cp == 0x6A) {
            // i and j lose their dot under an accent
            bool above = false;
            for (int k = index + 1; k < codePoints.length && _WxPDFMarks.isMark(codePoints[k]); k++) {
              if (_WxPDFMarks.isAbove(codePoints[k])) above = true;
            }
            final dotless = trueType.glyphOf(cp == 0x69 ? 0x131 : 0x237);
            if (above && dotless != 0) {
              glyph = dotless;
              flush();
              pieces.write(_pdfEncode(font, character, dotless: true));
              moved = true;
            } else {
              piece.write(character);
            }
          } else {
            piece.write(character);
          }
          marks = _WxPDFMarks(trueType, glyph);
          position += width;
          continue;
        }
      }
      piece.write(character);
      position += width;
    }
    flush();
    final sb = StringBuffer(_pdfBeginText(font));
    if (scale != 1) sb.write('${_pdfNum(scale * 100)} Tz ');
    sb.write('1 0 0 -1 ${_pdfNum(x)} ${_pdfNum(y + font.ascent)} Tm ');
    sb.write(moved ? '[$pieces] TJ\n' : '$pieces Tj\n');
    if (scale != 1) sb.write('100 Tz\n');
    sb.write('ET\n');
    _pdfContent.write(sb);
  }

  // Draws pieces of a line in different fonts next to each other.
  void _pdfDrawSplit(List<(String, WxPDFFont)> pieces, double x, double baseline, List<double> offsets, double scale) {
    double position = 0;
    int index = 0; // of the first character of the piece
    for (final (piece, font) in pieces) {
      final codePoints = piece.runes.toList();
      final start = index < offsets.length ? offsets[index] : position;
      final own = [
        for (int i = index; i < min(index + codePoints.length, offsets.length); i++) offsets[i] - start,
      ];
      _pdfState.font = font;
      drawTextWithOffsets(piece, x + start, baseline - font.ascent, own, scale: scale);
      // what has no offset follows with the widths of the fonts; accents
      // have no width, whatever their offset
      int last = own.isEmpty ? 0 : own.length - 1;
      while (last > 0 && _WxPDFMarks.isMark(codePoints[last])) {
        last--;
      }
      final rest = codePoints.sublist(last).where((cp) => !_WxPDFMarks.isMark(cp));
      position = start +
          (own.isEmpty ? 0 : own[last]) +
          font.lineWidth(String.fromCharCodes(rest)) * scale;
      index += codePoints.length;
    }
  }

  String _pdfBeginText(WxPDFFont font) {
    _pdfApplyTextColour();
    return 'BT /${_pdfUseFont(font.trueTypeFont ?? font.name)} ${_pdfNum(font.size)} Tf\n';
  }

  String _pdfEncode(WxPDFFont font, String text, {bool dotless = false}) {
    final trueType = font.trueTypeFont;
    if (trueType == null) return font.encodeLiteral(text);
    return _pdfEmbeddedFonts
        .putIfAbsent(trueType, () => _WxPDFEmbeddedFont(trueType, _pdfEmbeddedFonts.length))
        .encode(text, dotless: dotless);
  }

  // ------------------------------------------------------------------
  // internals
  // ------------------------------------------------------------------

  bool _pdfCheckPage(String what) {
    if (_pdfInPage) return true;
    wxLogError('WxPDFGraphicsContext.$what called outside of startPage()/endPage()');
    return false;
  }

  WxPDFGraphicsPath? _pdfCheckPath(WxGraphicsPath path, String what) {
    if (!_pdfCheckPage(what)) return null;
    if (path is! WxPDFGraphicsPath) {
      wxLogError('WxPDFGraphicsContext.$what: path was not created by a WxPDFGraphicsContext');
      return null;
    }
    return path;
  }

  /// Fill and/or stroke a path given as PDF operators, like wxGraphicsContext::DrawPath.
  void _pdfPaint(String ops, { int fillStyle = wxODDEVEN_RULE }) {
    final fill = _pdfState.brushVisible;
    final stroke = _pdfState.penVisible;
    if (!fill && !stroke) return;
    if (fill && _pdfState.brushGradient != null || stroke && _pdfState.penGradient != null) {
      // each with its own mask
      if (fill) _pdfFill(ops, fillStyle);
      if (stroke) _pdfStroke(ops);
      return;
    }
    if (fill) _pdfApplyFill();
    if (stroke) _pdfApplyStroke();
    _pdfContent.write(ops);
    final rule = fillStyle == wxWINDING_RULE ? '' : '*';
    _pdfContent.write(fill && stroke ? 'B$rule\n' : (fill ? 'f$rule\n' : 'S\n'));
  }

  void _pdfFill(String ops, int fillStyle) {
    _pdfWithMask(_pdfState.brushGradient, () {
      _pdfApplyFill();
      _pdfContent.write(ops);
      _pdfContent.write(fillStyle == wxWINDING_RULE ? 'f\n' : 'f*\n');
    });
  }

  void _pdfStroke(String ops) {
    _pdfWithMask(_pdfState.penGradient, () {
      _pdfApplyStroke();
      _pdfContent.write(ops);
      _pdfContent.write('S\n');
    });
  }

  /// Runs [draw] with the opacity of [gradient] as a soft mask, if its colours
  /// differ in it: a shading has no opacity of its own.
  void _pdfWithMask(_WxPDFGradient? gradient, void Function() draw) {
    if (gradient == null || gradient.alpha != null) {
      draw();
      return;
    }
    final stroke = _pdfEmittedStroke, fill = _pdfEmittedFill;
    _pdfContent.write('q\n/${_pdfMask(gradient)} gs\n');
    draw();
    _pdfContent.write('Q\n');
    _pdfEmittedStroke = stroke;
    _pdfEmittedFill = fill;
  }

  /// The ExtGState with the soft mask of [gradient], valid with the current
  /// transformation. The mask covers the page.
  String _pdfMask(_WxPDFGradient gradient) {
    final inverse = _pdfPageMatrix.inverted();
    double left = double.infinity, top = double.infinity, right = -double.infinity, bottom = -double.infinity;
    for (final (x, y) in [(0.0, 0.0), (_pdfPageWidth, 0.0), (0.0, _pdfPageHeight), (_pdfPageWidth, _pdfPageHeight)]) {
      final px = x * inverse.a + y * inverse.c + inverse.e;
      final py = x * inverse.b + y * inverse.d + inverse.f;
      left = min(left, px);
      top = min(top, py);
      right = max(right, px);
      bottom = max(bottom, py);
    }
    final form = '/Type /XObject /Subtype /Form '
        '/BBox [${_pdfNum(left)} ${_pdfNum(top)} ${_pdfNum(right)} ${_pdfNum(bottom)}] '
        '/Group << /S /Transparency /CS /DeviceGray >> '
        '/Resources << /Shading << /Sh ${gradient.shading(ofAlpha: true)} >> >>';
    final dict = _pdfMasks.putIfAbsent(form, () {
      final obj = _pdfWriter.allocate();
      _pdfWriter.streamObject(obj, form, latin1.encode('/Sh sh'));
      return '/SMask << /Type /Mask /S /Luminosity /G $obj 0 R >>';
    });
    return _pdfUseGState(dict);
  }

  /// From the current coordinates to those of the page (origin bottom left)
  _WxPDFMatrix get _pdfPageMatrix => _pdfState.matrix.times(_WxPDFMatrix(1, 0, 0, -1, 0, _pdfPageHeight));

  /// The operators for a gradient as the colour, [space] and [op] are cs and
  /// scn or CS and SCN. A pattern does not follow the transformation, so there
  /// is one for every transformation it is used with.
  String _pdfPatternOps(_WxPDFGradient gradient, String space, String op) {
    final m = _pdfPageMatrix;
    final dict = '<< /Type /Pattern /PatternType 2 '
        '/Matrix [${[m.a, m.b, m.c, m.d, m.e, m.f].map(_pdfNum).join(' ')}] /Shading ${gradient.shading()} >>';
    final pattern = _pdfPatterns.putIfAbsent(dict, () {
      final obj = _pdfWriter.allocate();
      _pdfWriter.object(obj, dict);
      return ('P${_pdfPatterns.length + 1}', obj);
    });
    _pdfPagePatterns.add(pattern);
    return '/Pattern $space /${pattern.$1} $op\n';
  }

  /// After Q the graphics state in the PDF is no longer what we wrote last.
  void _pdfStateLost() {
    _pdfEmittedStroke = null;
    _pdfEmittedFill = null;
  }

  void _pdfApplyStroke() {
    final s = _pdfState;
    final gradient = s.penGradient;
    final sb = StringBuffer(
        gradient == null ? _pdfColourOps(s.penColour, 'RG') : _pdfPatternOps(gradient, 'CS', 'SCN'));
    sb.write('${_pdfNum(s.penWidth)} w ');
    sb.write(switch (s.penCap) { wxCAP_BUTT => '0', wxCAP_PROJECTING => '2', _ => '1' });
    sb.write(' J ');
    sb.write(switch (s.penJoin) { wxJOIN_ROUND => '1', wxJOIN_BEVEL => '2', _ => '0' });
    sb.write(' j ');
    sb.write(_pdfDash(s.penStyle, s.penWidth));
    sb.write(' d\n');
    sb.write(_pdfAlphaOps('CA', gradient == null ? _pdfAlpha(s.penColour) : gradient.alpha ?? 1));
    final ops = sb.toString();
    if (ops != _pdfEmittedStroke) {
      _pdfContent.write(ops);
      _pdfEmittedStroke = ops;
    }
  }

  void _pdfApplyFill() {
    final gradient = _pdfState.brushGradient;
    if (gradient == null) {
      _pdfApplyFillColour(_pdfState.brushColour);
    } else {
      _pdfApplyFillOps(_pdfPatternOps(gradient, 'cs', 'scn') + _pdfAlphaOps('ca', gradient.alpha ?? 1));
    }
  }

  void _pdfApplyTextColour() => _pdfApplyFillColour(_pdfState.textColour);

  void _pdfApplyFillColour(WxColour colour) {
    _pdfApplyFillOps(_pdfColourOps(colour, 'rg') + _pdfAlphaOps('ca', _pdfAlpha(colour)));
  }

  void _pdfApplyFillOps(String ops) {
    if (ops != _pdfEmittedFill) {
      _pdfContent.write(ops);
      _pdfEmittedFill = ops;
    }
  }

  String _pdfDash(int style, double width) {
    final u = max(width, 1.0);
    String arr(List<double> l) => '[${l.map((v) => _pdfNum(v * u)).join(' ')}] 0';
    switch (style) {
      case wxPENSTYLE_DOT:
        return arr([1, 2]);
      case wxPENSTYLE_LONG_DASH:
        return arr([8, 4]);
      case wxPENSTYLE_SHORT_DASH:
        return arr([4, 4]);
      case wxPENSTYLE_DOT_DASH:
        return arr([8, 3, 1, 3]);
      default:
        return '[] 0';
    }
  }

  /// Opacity needs an ExtGState resource. Only written once a page uses
  /// transparency, so opaque documents stay free of them.
  String _pdfAlphaOps(String key, double alpha) {
    if (alpha >= 1.0 && !_pdfPageUsesAlpha) return '';
    _pdfPageUsesAlpha = true;
    return '/${_pdfUseGState('/$key ${_pdfNum(alpha)}')} gs\n';
  }

  /// The name of the ExtGState resource with the entries [dict]
  String _pdfUseGState(String dict) {
    var res = _pdfGStateRes[dict];
    if (res == null) {
      res = 'GS${_pdfGStateRes.length + 1}';
      _pdfGStateRes[dict] = res;
      _pdfGStateDicts[res] = dict;
      _pdfGStateObjs[res] = _pdfWriter.allocate();
    }
    _pdfPageGStates.add(res);
    return res;
  }

  String _pdfUseFont(Object key) {
    var res = _pdfFontRes[key];
    if (res == null) {
      res = 'F${_pdfFontRes.length + 1}';
      _pdfFontRes[key] = res;
      _pdfFontObjs[key] = _pdfWriter.allocate();
    }
    _pdfPageFonts.add(key);
    return res;
  }
}
