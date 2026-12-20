// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-11-15
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- standard fonts ----------------------

final wxNORMAL_FONT = WxFont(13);

/// Factor for the size of the text of controls, larger than 1 on devices
/// operated with fingers (see [WxApp.getTextScale]); fixed at start-up
final double _wxFontScale = _jsFontScale();
final wxSMALL_FONT = WxFont(12);
final wxITALIC_FONT = WxFont(13, style: wxFONTSTYLE_ITALIC);

// ------------------------- wxFont ----------------------

/// A font. As in wxDart Flutter, the point size is used as the font
/// size in logical (CSS) pixels so that both variants look alike.
///
/// A font is chosen by its [family] (a generic kind such as
/// wxFONTFAMILY_SWISS) or by a [faceName] such as "Liberation Sans"; a
/// face name that is not available falls back to the family:
///
/// ```dart
/// final font = WxFont(12, family: wxFONTFAMILY_ROMAN, faceName: 'Liberation Serif');
/// ```
///
/// Fonts that come with the app (private fonts) are added with
/// [addPrivateFont] and then used by their face name. In wxDart Web a font
/// file is downloaded when it is added; until it has arrived, text is drawn
/// with the fallback, and all windows are refreshed when it can be used.
/// [loadPrivateFont] waits for it:
///
/// ```dart
/// // lib/assets/fonts/LiberationSerif-Regular.ttf
/// await WxFont.loadPrivateFont('fonts/LiberationSerif-Regular.ttf');
/// final font = WxFont(12, faceName: 'Liberation Serif');
/// ```
class WxFont extends WxObject {
  /// Creates a font with a given size in points.
  ///
  /// This constructor will look for the best matching standard font, or
  /// the font named [faceName] if it is not empty.
  WxFont(double pointSize,
      {int family = wxFONTFAMILY_DEFAULT,
      int style = wxFONTSTYLE_NORMAL,
      int weight = wxFONTWEIGHT_NORMAL,
      bool underline = false,
      String faceName = ''}) {
    _pointSize = pointSize;
    _family = family;
    _style = style;
    _weight = weight;
    _underline = underline;
    _faceName = faceName;
  }

  /// Returns a bold font for a heading of the given [level] (1 to 6),
  /// relative to [wxNORMAL_FONT] with the scale of HTML headings: level 1
  /// is twice as large, level 4 as large as and levels 5 and 6 smaller
  /// than the normal font. Level 4 is also italic (unlike in browsers),
  /// to tell it from bold words in normal text. Use it together with
  /// [WxStaticText.setHeadingLevel], which marks the text as a heading.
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

  static WxFont heading(int level) {
    const scale = [2.0, 1.5, 1.17, 1.0, 0.83, 0.67];
    final l = level.clamp(1, 6);
    return WxFont(wxNORMAL_FONT.getPointSize() * scale[l - 1],
        weight: wxFONTWEIGHT_BOLD,
        style: (l == 4) ? wxFONTSTYLE_ITALIC : wxFONTSTYLE_NORMAL);
  }

  /// Creates a font with a given size in pixels, not points
  WxFont.fromPixelSize(WxSize pixelSize,
      {int family = wxFONTFAMILY_DEFAULT,
      int style = wxFONTSTYLE_NORMAL,
      int weight = wxFONTWEIGHT_NORMAL,
      bool underline = false,
      String faceName = ''}) {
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
  String? _cssCache;
  String? _canvasCssCache;

  /// Returns true if the font is defined
  bool isOk() {
    return true;
  }

  /// Returns size in points
  double getPointSize() {
    return _pointSize;
  }

  void setPointSize(double size) {
    _pointSize = size;
    _cssCache = null;
    _canvasCssCache = null;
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
  /// back to the family. Returns true (wxDart Web cannot tell whether the
  /// browser has the font).
  bool setFaceName(String faceName) {
    _faceName = faceName;
    _cssCache = null;
    _canvasCssCache = null;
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
  /// [WxBitmap.fromAsset]); in wxDart Web an absolute one is a URL.
  ///
  /// Returns true if the font is being added. In wxDart Web and wxDart
  /// Flutter the file is loaded in the background: until then text is
  /// drawn with the fallback font, and all windows are refreshed when it
  /// can be used. Use [loadPrivateFont] to wait for it. Adding the same
  /// file again does nothing.
  static bool addPrivateFont(String filename) {
    loadPrivateFont(filename);
    return true;
  }

  /// Like [addPrivateFont], but completes when the font can be used, with
  /// true, or with false if the file could not be loaded or is not a font
  /// file. Completes at once in wxDart Native.
  static Future<bool> loadPrivateFont(String filename) {
    return _privateFonts.putIfAbsent(filename, () => _loadPrivateFont(filename));
  }

  static Future<bool> _loadPrivateFont(String filename) async {
    final bool absolute = filename.startsWith('/') || filename.contains('://');
    final String url = absolute ? filename : '${wxGetStandardPaths().getResourcesDir()}/$filename';
    try {
      final Uint8List bytes = (await _jsFetchBytes(url).toDart).toDart;
      final info = _wxReadFontFileInfo(bytes);
      if (info == null) {
        wxLogError('$filename is not a font file');
        return false;
      }
      final bool ok = (await _jsAddFont(info.family, bytes.toJS, info.weight, info.italic ? 'italic' : 'normal').toDart).toDart;
      if (!ok) {
        wxLogError('Cannot use the font $filename');
        return false;
      }
    } catch (_) {
      wxLogError('Cannot load the font $filename');
      return false;
    }
    // text drawn so far used the fallback
    for (final tlw in _topLevelWindows) {
      tlw._refreshRecursive();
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
  void setWeight(int weight) {
    _weight = weight;
    _cssCache = null;
    _canvasCssCache = null;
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
  void makeLarger() {
    _pointSize *= 1.2;
    _cssCache = null;
    _canvasCssCache = null;
  }

  /// Make font a little smaller
  void makeSmaller() {
    _pointSize /= 1.2;
    _cssCache = null;
    _canvasCssCache = null;
  }

  /// Returns a bold version of the current font
  WxFont bold() {
    final font = WxFont(_pointSize, family: _family, style: _style, weight: wxFONTWEIGHT_BOLD);
    font._underline = _underline;
    font._strikethrough = _strikethrough;
    font._faceName = _faceName;
    return font;
  }

  /// Returns an italic version of the current font
  WxFont italic() {
    final font = WxFont(_pointSize, family: _family, style: wxFONTSTYLE_ITALIC, weight: _weight);
    font._underline = _underline;
    font._strikethrough = _strikethrough;
    font._faceName = _faceName;
    return font;
  }

  /// Returns a scaled version of the current font
  WxFont scaled(double scale) {
    final font = WxFont(_pointSize * scale, family: _family, style: _style, weight: _weight);
    font._underline = _underline;
    font._strikethrough = _strikethrough;
    font._faceName = _faceName;
    return font;
  }

  /// CSS font shorthand for controls (DOM elements): enlarged by
  /// [WxApp.getTextScale] on devices operated with fingers.
  String _css() => _cssCache ??= _cssAt(_wxFontScale);

  /// CSS font shorthand for text drawn on the canvas ([WxDC],
  /// [WxGraphicsContext]): the size of the font, never enlarged.
  String _canvasCss() => _canvasCssCache ??= _cssAt(1);

  String _cssAt(double scale) {
    String families;
    switch (_family) {
      case wxFONTFAMILY_ROMAN:
      case wxFONTFAMILY_SCRIPT:
        families = '"Times New Roman", Times, "Liberation Serif", serif';
        break;
      case wxFONTFAMILY_TELETYPE:
        families = '"SF Mono", Consolas, "Ubuntu Mono", "Courier New", monospace';
        break;
      case wxFONTFAMILY_SWISS:
      case wxFONTFAMILY_MODERN:
        families = 'Arial, Helvetica, "Liberation Sans", sans-serif';
        break;
      default:
        families = 'system-ui, -apple-system, "Segoe UI", Roboto, Ubuntu, sans-serif';
    }
    if (_faceName.isNotEmpty) {
      families = '"${_faceName.replaceAll('"', '')}", $families';
    }
    final italic = (_style == wxFONTSTYLE_ITALIC || _style == wxFONTSTYLE_SLANT) ? "italic " : "";
    final weight = (_weight <= 0) ? 400 : min(_weight, 900);
    final size = (_pointSize * scale).toStringAsFixed(1);
    return "$italic$weight ${size}px $families";
  }
}
