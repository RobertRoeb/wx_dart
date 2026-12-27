// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxFont ----------------------

final wxNORMAL_FONT = WxFont( 13 );
final wxSMALL_FONT = WxFont( 12 );
final wxITALIC_FONT = WxFont( 13, style: wxFONTSTYLE_ITALIC );

// ------------------------- font conversion ----------------------

  FontWeight _convertFontWeight( int weight ) {
    switch (weight) {
      case 100: return FontWeight.w100;
      case 200: return FontWeight.w200;
      case 300: return FontWeight.w300;
      case 400: return FontWeight.normal;
      case 500: return FontWeight.w500;
      case 600: return FontWeight.w600;
      case 700: return FontWeight.bold;
      case 800: return FontWeight.w800;
      case 900: return FontWeight.w900;
      default:
    }
    return FontWeight.normal;
  }

  List<String> _convertFontFamily( int family ) {
    List<String> ret = [];

    if (wxIsMac())
    {
      switch (family) {
        case wxFONTFAMILY_ROMAN:
        case wxFONTFAMILY_SCRIPT:
          ret.add( "Times" );
          ret.add( "Palatino" );
          ret.add( "Times New Roman" );
          ret.add( "Liberation Serif" );
          break;

        case wxFONTFAMILY_SWISS:
        case wxFONTFAMILY_MODERN:
          ret.add( "SF Pro" );
          ret.add( "Arial" );
          ret.add( "Calibri" );
          ret.add( "Verdana" );
          ret.add( "Helvetica" );
          ret.add( "Noto Sans CJK" );
          break;

        case wxFONTFAMILY_TELETYPE:
          ret.add( "SF Mono" );
          ret.add( "Courier New" );
        default:
      }
    }
    else if (wxIsMSW())
    {
      switch (family) {
        case wxFONTFAMILY_ROMAN:
        case wxFONTFAMILY_SCRIPT:
          ret.add( "Times" );
          ret.add( "Palatino" );
          ret.add( "Times New Roman" );
          ret.add( "Liberation Serif" );
          break;

        case wxFONTFAMILY_SWISS:
        case wxFONTFAMILY_MODERN:
          ret.add( "Segoe UI" );
          ret.add( "Arial" );
          ret.add( "Calibri" );
          ret.add( "Verdana" );
          ret.add( "Helvetica" );
          ret.add( "Noto Sans CJK" );
          break;

        case wxFONTFAMILY_TELETYPE:
          ret.add( "Courier New" );
        default:
      }
    } else if (wxIsLinux())
    {
      switch (family) {
        case wxFONTFAMILY_ROMAN:
        case wxFONTFAMILY_SCRIPT:
          ret.add( "Liberation Serif" );
          ret.add( "Nimbus Roman No9 L" );
          ret.add( "Times" );
          ret.add( "Palatino" );
          ret.add( "Times New Roman" );
          break;

        case wxFONTFAMILY_SWISS:
        case wxFONTFAMILY_MODERN:
          ret.add( "Roboto" );
          ret.add( "Ubuntu Sans" );
          ret.add( "Arial" );
          ret.add( "Calibri" );
          ret.add( "Verdana" );
          ret.add( "Helvetica" );
          ret.add( "Noto Sans CJK" );
          break;

        case wxFONTFAMILY_TELETYPE:
          ret.add( "Ubuntu Mono" );
          ret.add( "Courier New" );
        default:
      }
    }

    return ret;
  }

  // Flutter uses fontFamilyFallback only for characters missing in the
  // primary font, and with fontFamily == null the primary font is the one
  // of the theme (the system's sans-serif font), which has all of them: a
  // serif or monospaced font must therefore be the fontFamily itself. For
  // the sans-serif families, the theme's font is the right one anyway.
  (String?, List<String>?) _convertFontFamilies( int family ) {
    final list = _convertFontFamily( family );
    if (list.isEmpty) return (null, null);
    if ((family == wxFONTFAMILY_SWISS) || (family == wxFONTFAMILY_MODERN)) {
      return (null, list);
    }
    return (list.first, list.sublist(1));
  }

/// The strut for text drawn or measured with [font]: as in wxWidgets, the
/// height of a line and the position of the baseline only depend on the
/// font, not on fallback fonts used for some characters (e.g. CJK, emoji),
/// which would otherwise move a line with such characters down.
StrutStyle? _convertStrutStyle( WxFont? font )
{
  final style = _convertTextStyle( null, font );
  if (style == null) return null;
  return StrutStyle.fromTextStyle( style, forceStrutHeight: true );
}

  TextStyle? _convertTextStyle( WxColour? colour, WxFont? font )
  {
    if ((font == null) && (colour == null)) {
      return null;
    }
    final Color? color = (colour == null) ? null : Color.fromARGB( colour.alpha, colour.red, colour.green, colour.blue );
    if (font == null) {
      return TextStyle( color: color );
    }
    var (fontFamily, fallback) = _convertFontFamilies( font.getFamily() );
    final faceName = font.getFaceName();
    if (faceName.isNotEmpty) {
      // the named font first, the family as fallback
      fallback = [ if (fontFamily != null) fontFamily, ...?fallback ];
      fontFamily = faceName;
    }
    return TextStyle( 
        color: color,
        fontSize: font.getPointSize(),
        fontStyle: (font.getStyle() == wxFONTSTYLE_ITALIC) ? FontStyle.italic : FontStyle.normal,
        fontWeight: _convertFontWeight(font.getWeight()),
        fontFamily: fontFamily,
        fontFamilyFallback: fallback
    );
  }
  
// ------------------------- _TextPainterCache ----------------------

// What the look of a text depends on. By value: a [WxFont] can be changed.
typedef _TextKey = ( String text, int colour, bool hasFont, double size, int family, int style, int weight, String faceName );

/// The texts drawn last, laid out. Laying out a text takes many times as long
/// as drawing it, and most texts are drawn again unchanged with every repaint
/// (e.g. the words of a page while it is scrolled).
class _TextPainterCache {

  _TextPainterCache() {
    // A text is laid out with the fonts known then: again when a font has
    // been loaded.
    PaintingBinding.instance.systemFonts.addListener( clear );
  }

  /// Enough for several full pages of text
  static const int _limit = 4096;

  // in the order of their last use
  final Map<_TextKey, TextPainter> _painters = {};

  /// Returns the laid out [text]. It belongs to the cache: do not change or
  /// dispose it, and do not keep it.
  TextPainter get( String text, WxFont? font, WxColour colour )
  {
    final _TextKey key = (
      text,
      // no bit operations: 53 bits in JavaScript
      ((colour.alpha * 256 + colour.red) * 256 + colour.green) * 256 + colour.blue,
      font != null,
      font?.getPointSize() ?? 0.0,
      font?.getFamily() ?? 0,
      font?.getStyle() ?? 0,
      font?.getWeight() ?? 0,
      font?.getFaceName() ?? "" );
    final known = _painters.remove( key );
    if (known != null) {
      return _painters[key] = known;
    }
    if (_painters.length >= _limit) {
      _painters.remove( _painters.keys.first )!.dispose();
    }
    return _painters[key] = TextPainter(
        text: TextSpan( text: text, style: _convertTextStyle( colour, font ) ),
        strutStyle: _convertStrutStyle( font ),
        textDirection: TextDirection.ltr )
      ..layout( minWidth: 0, maxWidth: double.infinity );
  }

  void clear()
  {
    for (final painter in _painters.values) {
      painter.dispose();
    }
    _painters.clear();
  }
}

final _TextPainterCache _textPainterCache = _TextPainterCache();

// ------------------------- wxFont ----------------------

const int wxFONTFAMILY_DEFAULT = 70;
const int wxFONTFAMILY_DECORATIVE = 71;
const int wxFONTFAMILY_ROMAN = 72;
const int wxFONTFAMILY_SCRIPT = 73;
const int wxFONTFAMILY_SWISS = 74;
const int wxFONTFAMILY_MODERN = 75;
const int wxFONTFAMILY_TELETYPE = 76;
const int wxFONTSTYLE_NORMAL = 90;
const int wxFONTSTYLE_ITALIC = 93;
const int wxFONTSTYLE_SLANT = 94;
const int wxFONTWEIGHT_INVALID = 0;
const int wxFONTWEIGHT_THIN = 100;
const int wxFONTWEIGHT_EXTRALIGHT = 200;
const int wxFONTWEIGHT_LIGHT = 300;
const int wxFONTWEIGHT_NORMAL = 400;
const int wxFONTWEIGHT_MEDIUM = 500;
const int wxFONTWEIGHT_SEMIBOLD = 600;
const int wxFONTWEIGHT_BOLD = 700;
const int wxFONTWEIGHT_EXTRABOLD = 800;
const int wxFONTWEIGHT_HEAVY = 900;
const int wxFONTWEIGHT_EXTRAHEAVY = 1000;


/// Represents a font style.
/// 
/// Creating a font can be an expensive operation on certain platforms.
/// Keep and reuse a font, once it is created, rather than destroying and
/// creating new ones. Also, you cannot create hundres of fonts.
/// 
/// The respective backend code on all platforms tries to find the
/// most suitable font for the given font style.
/// 
/// There is no standard font size across all platforms. Indeed, this can
/// depend on user settings. [wxNORMAL_FONT] represents the current standard
/// system font and should be identical to the font returned by 
/// ```dart
///   final font = wxGetSystemSettings.getFont( wxSYS_DEFAULT_GUI_FONT );
/// ```
/// 
/// If you want to create a font somewhat bigger than the system font, you
/// need to query its pointSize first:
/// 
/// ```dart
///    final pointSize = wxNORMAL_FONT.getPointSize();
///    final font = WxFont( pointSize*1.3 );
/// ```
/// If you want to query the height of text with the font a certain
/// window is currently using as its default font, you can do that
/// with [WxWindow.getTextExtent] without creating any device
/// context or any font:
/// 
/// ```dart
///  final height = getTextExtent("H").y;
/// ```
/// 
/// If you want to draw text with a given font, set the font in
/// the respective device context (DC) in an paint event handler:
/// 
/// Example:
///```dart
/// // Derive new class from WxWindow
/// class MyWindow extends WxWindow {
/// 
///   MyWindow( WxWindow parent, int id ) : super( parent, id, wxDefaultPosition, wxDefaultSize, 0 )
///   {
///     // Bind to paint event
///     bindPaintEvent(onPaint);
///   }
/// 
///   // define new paint event handler
///   void onPaint( WxPaintEvent event )
///   {
///     // create paint device context during paint event
///     final dc = WxPaintDC( this );
///     dc.setFont( wxSMALL_FONT );
///     dc.setTextForeground( wxYELLOW );
///     dc.drawText( "Hello", 10, 10 );
///   }
/// }
/// ```
/// 
/// Main interface:
/// * [WxFont.new]
/// * [WxFont.fromPixelSize]
/// * [heading]
/// * [isOk]
/// * [clone]
/// * [setPointSize]
/// * [getPointSize]
/// * [getFamily]
/// * [getStyle]
/// * [getWeight]
/// * [setWeight]
/// * [getUnderlined]
/// * [getStrikethrough]
/// 
/// # Global objects 
/// | Object | value |
/// | -------- | -------- |
/// | wxNORMAL_FONT | current standard system font |
/// | wxSMALL_FONT | font smaller than system font |
/// | wxIALTIC_FONT | standard size font in italics |
/// 
/// 
/// # Font family constants 
/// | constant | value |
/// | -------- | -------- |
/// | wxFONTFAMILY_DEFAULT | 70 |
/// | wxFONTFAMILY_DECORATIVE | 71 |
/// | wxFONTFAMILY_ROMAN | 72 |
/// | wxFONTFAMILY_SCRIPT | 73 |
/// | wxFONTFAMILY_SWISS | 74 |
/// | wxFONTFAMILY_MODERN | 75 |
/// | wxFONTFAMILY_TELETYPE | 76 |
/// 
/// # Font style constants
/// | constant | value |
/// | -------- | -------- |
/// | wxFONTSTYLE_NORMAL | 90 |
/// | wxFONTSTYLE_ITALIC | 93 |
/// | wxFONTSTYLE_SLANT | 94 |
/// 
/// # Font weight constants
/// | constant | value |
/// | -------- | -------- |
/// | wxFONTWEIGHT_INVALID | 0 |
/// | wxFONTWEIGHT_THIN | 100 |
/// | wxFONTWEIGHT_EXTRALIGHT | 200 |
/// | wxFONTWEIGHT_LIGHT | 300 |
/// | wxFONTWEIGHT_NORMAL | 400 |
/// | wxFONTWEIGHT_MEDIUM | 500 |
/// | wxFONTWEIGHT_SEMIBOLD | 600 |
/// | wxFONTWEIGHT_BOLD | 700 |
/// | wxFONTWEIGHT_EXTRABOLD | 800 |
/// | wxFONTWEIGHT_HEAVY | 900 |
/// | wxFONTWEIGHT_EXTRAHEAVY | 1000 |
///
/// # Private fonts
/// Fonts that come with the app are added with [addPrivateFont] and then
/// used by their face name. In wxDart Flutter the file is loaded in the
/// background; until it can be used, text is drawn with the fallback, and
/// all windows are refreshed when it can. [loadPrivateFont] waits for it:
///
/// ```dart
/// // lib/assets/fonts/LiberationSerif-Regular.ttf, listed as an asset
/// await WxFont.loadPrivateFont('fonts/LiberationSerif-Regular.ttf');
/// final font = WxFont(12, faceName: 'Liberation Serif');
/// ```

class WxFont extends WxObject {
  /// Creates a font with a given size in points. 
  /// 
  /// This constructor will look for the best matching standard font, or
  /// the font named [faceName] if it is not empty (see [setFaceName]).
  WxFont( double pointSize, { int family = wxFONTFAMILY_DEFAULT, int style = wxFONTSTYLE_NORMAL, int weight = wxFONTWEIGHT_NORMAL, bool underline = false, String faceName = '' } ) 
  {
    _pointSize = pointSize;
    _family = family;
    _style = style;
    _weight = weight;
    _underline = underline;
    _faceName = faceName;
  }

  /// Creates a font with a given size in pixels, not points
  WxFont.fromPixelSize( WxSize pixelSize, { int family = wxFONTFAMILY_DEFAULT, int style = wxFONTSTYLE_NORMAL, int weight = wxFONTWEIGHT_NORMAL, bool underline = false, String faceName = '' } ) 
  {
    _pointSize = pixelSize.y.toDouble();
    _family = family;
    _style = style;
    _weight = weight;
    _underline = underline;
    _faceName = faceName;
  }

  late double _pointSize;
  late int _family;
  late int _style;
  late int _weight;
  late bool _underline;
  late String _faceName;
  bool _strikethrough = false;

  /// Returns a bold font for a heading of the given [level] (1 to 6),
  /// relative to [wxNORMAL_FONT] with the scale of HTML headings: level 1
  /// is twice as large, level 4 as large as and levels 5 and 6 smaller
  /// than the normal font. Level 4 is also italic (unlike in browsers),
  /// to tell it from bold words in normal text. Use it together with
  /// [WxStaticText.setHeadingLevel], which marks the text as a heading.
  static WxFont heading(int level) {
    const scale = [2.0, 1.5, 1.17, 1.0, 0.83, 0.67];
    final l = level.clamp(1, 6);
    return WxFont(wxNORMAL_FONT.getPointSize() * scale[l - 1],
        weight: wxFONTWEIGHT_BOLD,
        style: (l == 4) ? wxFONTSTYLE_ITALIC : wxFONTSTYLE_NORMAL);
  }

  /// Returns true if the font is defined
  bool isOk( ) {
    return true;
  }

  /// Returns an independent copy of this font: changing one of them (e.g.
  /// with [setPointSize] or [makeLarger]) doesn't change the other. A
  /// [WxFont] is an object passed by reference in Dart, while in C++ a
  /// wxFont is copied by value.
  WxFont clone() {
    final font = WxFont(_pointSize,
        family: _family, style: _style, weight: _weight, underline: _underline, faceName: _faceName);
    font._strikethrough = _strikethrough;
    return font;
  }

  /// Returns size in points
  double getPointSize() {
    return _pointSize;
  }

  /// Sets the size in points
  void setPointSize( double size ) {
    _pointSize = size;
  }

  /// Returns font family
  int getFamily() {
    return _family;
  }
  /// Returns the face name, e.g. "Liberation Sans", or an empty string if
  /// the font was chosen by its family only.
  String getFaceName() {
    return _faceName;
  }

  /// Sets the face name, e.g. "Liberation Sans"; an empty string chooses
  /// the font by its family only. A face name that is not available falls
  /// back to the family. Returns true (Flutter cannot tell whether the
  /// font is available).
  bool setFaceName( String faceName ) {
    _faceName = faceName;
    return true;
  }

  // Private fonts by file name: the result of loading them.
  static final Map<String, Future<bool>> _privateFonts = <String, Future<bool>>{};

  /// Adds the font file [filename] (TrueType or OpenType) to the fonts of
  /// the app; it is then used by its face name (the family name in the
  /// file, e.g. "Liberation Sans"). Add each style (regular, bold, italic,
  /// bold italic) from its own file.
  ///
  /// A relative [filename] is taken relative to
  /// [WxStandardPaths.getResourcesDir] (the assets, as for
  /// [WxBitmap.fromAsset]); an absolute one is a file.
  ///
  /// Returns true if the font is being added. In wxDart Web and wxDart
  /// Flutter the file is loaded in the background: until then text is
  /// drawn with the fallback font, and all windows are refreshed when it
  /// can be used. Use [loadPrivateFont] to wait for it. Adding the same
  /// file again does nothing.
  static bool addPrivateFont( String filename ) {
    loadPrivateFont( filename );
    return true;
  }

  /// Like [addPrivateFont], but completes when the font can be used, with
  /// true, or with false if the file could not be loaded or is not a font
  /// file. Completes at once in wxDart Native.
  static Future<bool> loadPrivateFont( String filename ) {
    return _privateFonts.putIfAbsent( filename, () => _loadPrivateFont( filename ) );
  }

  static Future<bool> _loadPrivateFont( String filename ) async {
    final Uint8List bytes;
    try {
      if (!kIsWeb && File( filename ).isAbsolute) {
        bytes = await File( filename ).readAsBytes();
      } else {
        final ByteData data = await rootBundle.load( "${wxGetStandardPaths().getResourcesDir()}/$filename" );
        bytes = data.buffer.asUint8List( data.offsetInBytes, data.lengthInBytes );
      }
    } catch (_) {
      wxLogError( "Cannot load the font $filename" );
      return false;
    }
    final info = _wxReadFontFileInfo( bytes );
    if (info == null) {
      wxLogError( "$filename is not a font file" );
      return false;
    }
    // Flutter picks the style (weight, italic) from the file itself
    final FontLoader loader = FontLoader( info.family );
    loader.addFont( Future<ByteData>.value( ByteData.sublistView( bytes ) ) );
    try {
      await loader.load();
    } catch (_) {
      wxLogError( "Cannot use the font $filename" );
      return false;
    }
    // text drawn so far used the fallback; Flutter's own text widgets
    // update by themselves, windows that draw text must repaint
    void refreshAll( WxWindow window ) {
      window.refresh();
      for (final WxWindow child in window._getChildren()) {
        refreshAll( child );
      }
    }
    for (final tlw in _topLevelWindows) {
      refreshAll( tlw );
    }
    return true;
  }

  /// Returns font style
  int getStyle() {
    return _style;
  }
  /// Returns font weight
  int getWeight() {
    return _weight;
  }

  /// Sets the weight, e.g. wxFONTWEIGHT_SEMIBOLD (or a value from 1 to 1000).
  void setWeight( int weight ) {
    _weight = weight;
  }
  /// Returns true if font is underlined
  bool getUnderlined() {
    return _underline;
  }
  
  /// Returns true if font is underlined
  bool getStrikethrough() {
    return _strikethrough;
  }
  /// Make font a little larger
  void makeLarger( ) {
    _pointSize *= 1.2;
  }
  /// Make font a little smaller
  void makeSmaller( ) {
    _pointSize /= 1.2;
  }
  
  /// Returns a bold version of the current font
  WxFont bold( ) {
    final font = WxFont( _pointSize, family: _family, style: _style, weight: wxFONTWEIGHT_BOLD );
    font._underline = _underline;
    font._strikethrough = _strikethrough;
    font._faceName = _faceName;
    return font;
  }

  /// Returns an italic version of the current font
  WxFont italic( ) {
    final font = WxFont( _pointSize, family: _family, style: wxFONTSTYLE_ITALIC, weight: _weight );
    font._underline = _underline;
    font._strikethrough = _strikethrough;
    font._faceName = _faceName;
    return font;
  }

  /// Returns a scaled version of the current font
  WxFont scaled( double scale ) {
    final font = WxFont( _pointSize*scale, family: _family, style: _style, weight: _weight );
    font._underline = _underline;
    font._strikethrough = _strikethrough;
    font._faceName = _faceName;
    return font;
  }
}

