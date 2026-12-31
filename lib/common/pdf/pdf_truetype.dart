// -------------------------------------------------------------
// Purpose:     PDF output for wxDart - embedded TrueType fonts
// Author:      Robert Roebling
// Created:     23/12/2026
// Copyright:   (c) Robert Roebling
// Licence:     wxWindows licence 3.1
// -------------------------------------------------------------
//
// Reads TrueType fonts and embeds the glyphs a document uses as a new,
// small TrueType font (a subset) in a Type 0 font with a CIDFontType2.
//
// Every character that is used gets the next number (CID), which is also
// the number of its glyph in the subset. So pages can be written before it
// is known which characters follow, and the tables of the subset are as
// small as possible. The text can be searched and copied through the
// /ToUnicode map.
//
// Not yet implemented (TODO):
//  * OpenType fonts with PostScript outlines (CFF, mostly .otf)
//  * shaping: ligatures, Arabic and Indic scripts, right to left text
//    (combining accents are placed on their letter, see _WxPDFMarks)
//  * kerning

part of '../../wx_dart.dart';

/// Thrown if a font file cannot be read or must not be embedded.
class WxPDFFontException implements Exception {
  WxPDFFontException(this.message);

  final String message;

  @override
  String toString() => 'WxPDFFontException: $message';
}

/// A TrueType font that is embedded into the PDF. With it, text is not
/// limited to the Western European characters of the standard fonts and
/// looks the same everywhere.
///
/// Only the characters used in the document are embedded (typically 10 to
/// 40 KB instead of the whole file).
///
/// ```dart
/// wxLoadBytesFromResource( "LiberationSerif-Regular.ttf", subdir: "fonts", (bytes) {
///   final serif = WxPDFTrueTypeFont.parse( bytes );
///   ...
///   gc.setPDFFont( WxPDFFont.trueType( serif, 12 ), wxBLACK );
///   gc.drawText( "Žluťoučký kůň, Ελληνικά, Русский", 50, 50 );
/// } );
/// ```
///
/// To use it for a [WxFont], as in code that also draws on the screen, see
/// [WxPDFGraphicsContext.registerFont].
///
/// Read a font once and use the object for all sizes and documents: every
/// object is embedded separately.
///
/// Main interface
/// * [WxPDFTrueTypeFont.parse]
/// * [familyName]
/// * [postScriptName]
/// * [isBold]
/// * [isItalic]
///
/// Glyphs
/// * [hasGlyph]
/// * [glyphOf]
/// * [glyphCount]
///
/// Metrics (in font units)
/// * [unitsPerEm]
/// * [ascender]
/// * [descender]
/// * [advanceOf]
/// * [lineWidth]
class WxPDFTrueTypeFont {
  WxPDFTrueTypeFont._(this._pdfTables);

  /// Reads a `.ttf` file, or font number [index] of a `.ttc` collection.
  ///
  /// Throws a [WxPDFFontException] if the file is not a TrueType font or if
  /// its licence settings (fsType) forbid embedding. OpenType fonts with
  /// PostScript outlines (most `.otf` files) are not supported.
  factory WxPDFTrueTypeFont.parse(Uint8List bytes, {int index = 0}) {
    try {
      final data = ByteData.sublistView(bytes);
      int start = 0;
      if (data.getUint32(0) == 0x74746366) { // 'ttcf'
        if (index < 0 || index >= data.getUint32(8)) {
          throw WxPDFFontException('no font number $index in the collection');
        }
        start = data.getUint32(12 + 4 * index);
      } else if (index != 0) {
        throw WxPDFFontException('not a font collection');
      }
      final version = data.getUint32(start);
      if (version == 0x4F54544F) { // 'OTTO'
        throw WxPDFFontException('fonts with PostScript outlines are not supported');
      }
      if (version != 0x00010000 && version != 0x74727565) { // 'true'
        throw WxPDFFontException('not a TrueType font');
      }
      final tables = <String, ByteData>{};
      final count = data.getUint16(start + 4);
      for (int i = 0; i < count; i++) {
        final p = start + 12 + 16 * i;
        final tag = String.fromCharCodes(bytes, p, p + 4);
        final offset = data.getUint32(p + 8);
        tables[tag] = ByteData.sublistView(bytes, offset, offset + data.getUint32(p + 12));
      }
      for (final tag in const ['head', 'hhea', 'maxp', 'hmtx', 'loca', 'glyf', 'cmap']) {
        if (!tables.containsKey(tag)) throw WxPDFFontException('table $tag missing');
      }
      final font = WxPDFTrueTypeFont._(tables);
      font._pdfRead();
      return font;
    } on RangeError {
      throw WxPDFFontException('the font file is damaged');
    }
  }

  final Map<String, ByteData> _pdfTables;
  late final Map<int, int> _pdfCmap; // code point -> glyph
  bool _pdfSymbolic = false; // characters at 0xF000 + code
  bool _pdfLongLoca = false;
  int _pdfHMetrics = 0;
  int _pdfFixedPitch = 0;
  int _pdfWeightClass = 400;
  int _pdfCapHeight = 0;
  double _pdfItalicAngle = 0;

  /// The PostScript name, e.g. "LiberationSerif-Bold".
  String get postScriptName => _postScriptName;
  String _postScriptName = '';

  /// The family name, e.g. "Liberation Serif".
  String get familyName => _familyName;
  String _familyName = '';

  bool get isBold => _isBold;
  bool _isBold = false;

  bool get isItalic => _isItalic;
  bool _isItalic = false;

  int get glyphCount => _glyphCount;
  int _glyphCount = 0;

  /// Font units per em, usually 1000 or 2048. The values below are in this unit.
  int get unitsPerEm => _unitsPerEm;
  int _unitsPerEm = 1000;

  /// Height above the baseline (of the hhea table).
  int get ascender => _ascender;
  int _ascender = 0;

  /// Depth below the baseline (of the hhea table), a negative value.
  int get descender => _descender;
  int _descender = 0;

  /// True if the font can show the character, see [glyphOf]. For the others
  /// a [WxPDFFont] can have [WxPDFFont.fallbacks].
  bool hasGlyph(int codePoint) => glyphOf(codePoint) != 0;

  /// The glyph of a character, 0 if the font has none. Special spaces and
  /// hyphens (no-break, soft) that a font lacks get the glyph of the normal
  /// space or hyphen.
  int glyphOf(int codePoint) {
    final glyph = _pdfCmap[codePoint];
    if (glyph != null) return glyph;
    if (_pdfSymbolic && codePoint < 0x100) return _pdfCmap[0xF000 + codePoint] ?? 0;
    return switch (codePoint) {
      0xA0 => _pdfCmap[0x20] ?? 0,
      0x202F => _pdfCmap[0x2009] ?? _pdfCmap[0x20] ?? 0, // narrow: as thin space
      0xAD || 0x2010 || 0x2011 => _pdfCmap[0x2010] ?? _pdfCmap[0x2D] ?? 0,
      _ => 0,
    };
  }

  /// The advance width of a glyph. Glyphs at the end of the table share the last one.
  int advanceOf(int glyph) =>
      _pdfTables['hmtx']!.getUint16(4 * min(glyph, _pdfHMetrics - 1));

  /// The width of a line of text. Characters without a glyph count with the
  /// width of the replacement glyph (a box), control characters with 0.
  int lineWidth(String text) {
    int width = 0;
    for (final cp in text.runes) {
      if (!_pdfIsIgnored(cp)) width += advanceOf(glyphOf(cp));
    }
    return width;
  }

  /// Control characters, joiners, direction marks and the like: not drawn
  /// (and no box) unless the font has a glyph.
  bool _pdfIsIgnored(int cp) =>
      (cp < 0x20 ||
          (cp >= 0x7F && cp < 0xA0) ||
          (cp >= 0x200B && cp <= 0x200F) ||
          (cp >= 0x202A && cp <= 0x202E) ||
          (cp >= 0x2060 && cp <= 0x206F) ||
          (cp >= 0xFE00 && cp <= 0xFE0F) ||
          cp == 0xFEFF) &&
      glyphOf(cp) == 0;

  // ---------------------------- reading ------------------------------

  void _pdfRead() {
    final head = _pdfTables['head']!;
    _unitsPerEm = head.getUint16(18);
    if (_unitsPerEm == 0) throw WxPDFFontException('the font file is damaged');
    final macStyle = head.getUint16(44);
    _isBold = macStyle & 1 != 0;
    _isItalic = macStyle & 2 != 0;
    _pdfLongLoca = head.getInt16(50) != 0;
    _glyphCount = _pdfTables['maxp']!.getUint16(4);

    final hhea = _pdfTables['hhea']!;
    _ascender = hhea.getInt16(4);
    _descender = hhea.getInt16(6);
    _pdfHMetrics = hhea.getUint16(34);
    if (_pdfHMetrics == 0 || _pdfTables['hmtx']!.lengthInBytes < 4 * _pdfHMetrics) {
      throw WxPDFFontException('the font file is damaged');
    }

    final os2 = _pdfTables['OS/2'];
    if (os2 != null) {
      // 2 alone in the low bits: restricted licence; 0x100: no subsets;
      // 0x200: bitmaps only
      final fsType = os2.getUint16(8);
      if (fsType & 0xF == 2 || fsType & 0x300 != 0) {
        throw WxPDFFontException('the licence settings of the font do not allow embedding');
      }
      _pdfWeightClass = os2.getUint16(4);
      final selection = os2.getUint16(62);
      if (selection & 0x20 != 0) _isBold = true;
      if (selection & 0x01 != 0) _isItalic = true;
      if (os2.getUint16(0) >= 2 && os2.lengthInBytes >= 90) _pdfCapHeight = os2.getInt16(88);
      if (_ascender == 0 && _descender == 0) {
        _ascender = os2.getInt16(68);
        _descender = os2.getInt16(70);
      }
    }
    if (_pdfCapHeight == 0) _pdfCapHeight = _ascender;

    final post = _pdfTables['post'];
    if (post != null) {
      _pdfItalicAngle = post.getInt32(4) / 65536;
      _pdfFixedPitch = post.getUint32(12);
    }
    _pdfReadNames();
    _pdfReadCmap();
  }

  void _pdfReadNames() {
    final name = _pdfTables['name'];
    if (name != null) {
      final count = name.getUint16(2);
      final strings = name.getUint16(4);
      final found = <int, String>{};
      for (int i = 0; i < count; i++) {
        final p = 6 + 12 * i;
        final platform = name.getUint16(p);
        final id = name.getUint16(p + 6);
        if (id != 1 && id != 6 && id != 16) continue;
        final length = name.getUint16(p + 8);
        final offset = strings + name.getUint16(p + 10);
        if (offset + length > name.lengthInBytes) continue;
        if (platform == 3 || platform == 0) {
          final english = platform == 3 && name.getUint16(p + 4) == 0x409;
          if (english || !found.containsKey(id)) {
            found[id] = String.fromCharCodes(
                [for (int k = 0; k + 1 < length; k += 2) name.getUint16(offset + k)]);
          }
        } else if (platform == 1 && !found.containsKey(id)) {
          found[id] = String.fromCharCodes(
              [for (int k = 0; k < length; k++) name.getUint8(offset + k)]);
        }
      }
      _familyName = found[16] ?? found[1] ?? '';
      _postScriptName = found[6] ?? '';
    }
    // only characters that need no escape in a PDF name
    _postScriptName = (_postScriptName.isEmpty ? _familyName : _postScriptName)
        .replaceAll(RegExp(r'[^A-Za-z0-9_+.\-]'), '');
    if (_postScriptName.isEmpty) _postScriptName = 'Font';
  }

  void _pdfReadCmap() {
    final cmap = _pdfTables['cmap']!;
    int table = -1;
    int best = 0;
    final count = cmap.getUint16(2);
    for (int i = 0; i < count; i++) {
      final platform = cmap.getUint16(4 + 8 * i);
      final encoding = cmap.getUint16(6 + 8 * i);
      final offset = cmap.getUint32(8 + 8 * i);
      final format = cmap.getUint16(offset);
      // all of Unicode, the first 65536 characters, a symbol font
      final unicode = platform == 0 || (platform == 3 && (encoding == 1 || encoding == 10));
      final rank = unicode && format == 12
          ? 3
          : unicode && format == 4
              ? 2
              : platform == 3 && encoding == 0 && format == 4
                  ? 1
                  : 0;
      if (rank > best) {
        best = rank;
        table = offset;
      }
    }
    if (best == 0) throw WxPDFFontException('no Unicode character map');
    _pdfSymbolic = best == 1;
    final map = <int, int>{};
    void add(int c, int glyph) {
      if (glyph != 0 && glyph < _glyphCount) map[c] = glyph;
    }

    if (best == 3) {
      final groups = cmap.getUint32(table + 12);
      for (int g = 0; g < groups; g++) {
        final p = table + 16 + 12 * g;
        final first = cmap.getUint32(p);
        final last = min(cmap.getUint32(p + 4), 0x10FFFF);
        final glyph = cmap.getUint32(p + 8);
        for (int c = first; c <= last; c++) {
          add(c, glyph + c - first);
        }
      }
    } else {
      final segX2 = cmap.getUint16(table + 6);
      final starts = table + 16 + segX2;
      final deltas = starts + segX2;
      final offsets = deltas + segX2;
      for (int s = 0; s < segX2; s += 2) {
        final last = cmap.getUint16(table + 14 + s);
        final first = cmap.getUint16(starts + s);
        final delta = cmap.getUint16(deltas + s);
        final offset = cmap.getUint16(offsets + s);
        for (int c = first; c <= last && c != 0xFFFF; c++) {
          if (offset == 0) {
            add(c, (c + delta) & 0xFFFF);
          } else {
            final p = offsets + s + offset + 2 * (c - first);
            if (p + 2 > cmap.lengthInBytes) break;
            final glyph = cmap.getUint16(p);
            if (glyph != 0) add(c, (glyph + delta) & 0xFFFF);
          }
        }
      }
    }
    _pdfCmap = map;
  }

  /// The box around the outline of a glyph, null for a space.
  ({int left, int bottom, int right, int top})? _pdfBounds(int glyph) {
    final outline = _pdfOutline(glyph);
    if (outline.length < 10) return null;
    final d = ByteData.sublistView(outline);
    return (left: d.getInt16(2), bottom: d.getInt16(4), right: d.getInt16(6), top: d.getInt16(8));
  }

  /// Height of the x, for which fonts draw their combining accents.
  late final int _pdfXHeight = _pdfBounds(glyphOf(0x78))?.top ?? _unitsPerEm ~/ 2;

  // ---------------------------- subset ------------------------------

  /// The outline of a glyph as in the file, empty for a space.
  Uint8List _pdfOutline(int glyph) {
    if (glyph >= _glyphCount) return Uint8List(0);
    final loca = _pdfTables['loca']!;
    final glyf = _pdfTables['glyf']!;
    final start = _pdfLongLoca ? loca.getUint32(4 * glyph) : 2 * loca.getUint16(2 * glyph);
    final end = _pdfLongLoca ? loca.getUint32(4 * glyph + 4) : 2 * loca.getUint16(2 * glyph + 2);
    if (end <= start || end > glyf.lengthInBytes) return Uint8List(0);
    return Uint8List.sublistView(glyf, start, end);
  }

  /// Calls [visit] with the position of every glyph number in the outline of
  /// a composite glyph, such as "ä" made of "a" and the dots.
  static void _pdfVisitComponents(ByteData outline, void Function(int position) visit) {
    if (outline.lengthInBytes < 10 || outline.getInt16(0) >= 0) return;
    int p = 10;
    while (true) {
      final flags = outline.getUint16(p);
      visit(p + 2);
      p += 4 + (flags & 0x0001 != 0 ? 4 : 2);
      if (flags & 0x0008 != 0) {
        p += 2;
      } else if (flags & 0x0040 != 0) {
        p += 4;
      } else if (flags & 0x0080 != 0) {
        p += 8;
      }
      if (flags & 0x0020 == 0) break;
    }
  }

  /// A TrueType font in which glyph i is glyph [glyphs][i] of this one.
  /// Components of composite glyphs are appended.
  Uint8List _pdfSubset(List<int> glyphs) {
    final all = List<int>.of(glyphs);
    final numberOf = <int, int>{};
    for (int i = 0; i < all.length; i++) {
      numberOf.putIfAbsent(all[i], () => i);
    }
    final glyf = BytesBuilder(copy: false);
    final offsets = <int>[0];
    for (int i = 0; i < all.length; i++) { // all grows on the way
      final outline = Uint8List.fromList(_pdfOutline(all[i]));
      final data = ByteData.sublistView(outline);
      _pdfVisitComponents(data, (p) {
        final component = data.getUint16(p);
        data.setUint16(p, numberOf.putIfAbsent(component, () {
          all.add(component);
          return all.length - 1;
        }));
      });
      glyf.add(outline);
      if (outline.length % 4 != 0) glyf.add(Uint8List(4 - outline.length % 4));
      offsets.add(glyf.length);
    }

    final loca = ByteData(4 * offsets.length);
    for (int i = 0; i < offsets.length; i++) {
      loca.setUint32(4 * i, offsets[i]);
    }
    final oldHmtx = _pdfTables['hmtx']!;
    final hmtx = ByteData(4 * all.length);
    for (int i = 0; i < all.length; i++) {
      final glyph = all[i];
      final bearing = glyph < _pdfHMetrics
          ? 4 * glyph + 2
          : 4 * _pdfHMetrics + 2 * (glyph - _pdfHMetrics);
      hmtx.setUint16(4 * i, advanceOf(glyph));
      hmtx.setInt16(4 * i + 2, bearing + 2 <= oldHmtx.lengthInBytes ? oldHmtx.getInt16(bearing) : 0);
    }
    ByteData copy(String tag) =>
        ByteData.sublistView(Uint8List.fromList(Uint8List.sublistView(_pdfTables[tag]!)));
    final head = copy('head')
      ..setUint32(8, 0) // checksum, see below
      ..setInt16(50, 1); // long offsets
    final hhea = copy('hhea')..setUint16(34, all.length);
    final maxp = copy('maxp')..setUint16(4, all.length);

    // sorted by tag, as the format demands
    final tables = <String, ByteData>{
      if (_pdfTables.containsKey('cvt ')) 'cvt ': _pdfTables['cvt ']!,
      if (_pdfTables.containsKey('fpgm')) 'fpgm': _pdfTables['fpgm']!,
      'glyf': ByteData.sublistView(glyf.takeBytes()),
      'head': head,
      'hhea': hhea,
      'hmtx': hmtx,
      'loca': loca,
      'maxp': maxp,
      if (_pdfTables.containsKey('prep')) 'prep': _pdfTables['prep']!,
    };
    int power = 1;
    int log = 0;
    while (power * 2 <= tables.length) {
      power *= 2;
      log++;
    }
    int size = 12 + 16 * tables.length;
    for (final table in tables.values) {
      size += (table.lengthInBytes + 3) & ~3;
    }
    final result = Uint8List(size);
    final out = ByteData.sublistView(result)
      ..setUint32(0, 0x00010000)
      ..setUint16(4, tables.length)
      ..setUint16(6, power * 16)
      ..setUint16(8, log)
      ..setUint16(10, tables.length * 16 - power * 16);
    int record = 12;
    int offset = 12 + 16 * tables.length;
    int headOffset = 0;
    tables.forEach((tag, table) {
      final length = table.lengthInBytes;
      final end = offset + ((length + 3) & ~3);
      result.setRange(offset, offset + length, Uint8List.sublistView(table));
      if (tag == 'head') headOffset = offset;
      result.setRange(record, record + 4, tag.codeUnits);
      out.setUint32(record + 4, _pdfChecksum(out, offset, end));
      out.setUint32(record + 8, offset);
      out.setUint32(record + 12, length);
      record += 16;
      offset = end;
    });
    out.setUint32(headOffset + 8, (0xB1B0AFBA - _pdfChecksum(out, 0, size)) % 0x100000000);
    return result;
  }

  static int _pdfChecksum(ByteData data, int start, int end) {
    int sum = 0;
    for (int p = start; p < end; p += 4) {
      sum = (sum + data.getUint32(p)) % 0x100000000;
    }
    return sum;
  }
}

/// Places combining accents (U+0300 to U+036F) on the letter before them.
///
/// Fonts draw an accent left of its origin, for a letter of average width,
/// and mostly at the height of an x. Here it is centred on the outline of the
/// letter and moved up on high letters, down on those with a descender;
/// further accents are stacked. The tables of the font for this (GPOS) are
/// not used, not every font has them.
class _WxPDFMarks {
  _WxPDFMarks(this.font, int baseGlyph) : _base = font._pdfBounds(baseGlyph) {
    _top = _base?.top ?? 0;
    _bottom = _base?.bottom ?? 0;
  }

  final WxPDFTrueTypeFont font;
  final ({int left, int bottom, int right, int top})? _base;
  int _top = 0; // of the letter and the accents so far
  int _bottom = 0;

  static bool isMark(int cp) => cp >= 0x300 && cp <= 0x36F && cp != 0x34F;

  static bool _isAttached(int cp) => cp == 0x321 || cp == 0x322 || cp == 0x327 || cp == 0x328;

  static bool _isOverlay(int cp) => cp >= 0x334 && cp <= 0x338;

  static bool _isBelow(int cp) =>
      (cp >= 0x316 && cp <= 0x319) ||
      (cp >= 0x31C && cp <= 0x320) ||
      (cp >= 0x323 && cp <= 0x326) ||
      (cp >= 0x329 && cp <= 0x333) ||
      (cp >= 0x339 && cp <= 0x33C) ||
      (cp >= 0x347 && cp <= 0x349) ||
      cp == 0x34D || cp == 0x34E ||
      (cp >= 0x353 && cp <= 0x356) ||
      cp == 0x359 || cp == 0x35A;

  // at the side of the letter, or over two letters: left as the font has them
  static bool _isElsewhere(int cp) =>
      cp == 0x315 || cp == 0x31A || cp == 0x31B || cp == 0x358 || (cp >= 0x35C && cp <= 0x362);

  static bool isAbove(int cp) =>
      isMark(cp) && !_isAttached(cp) && !_isOverlay(cp) && !_isBelow(cp) && !_isElsewhere(cp);

  /// Where the origin of the accent goes, from the origin of the letter in
  /// font units (y upwards), or null to draw it where the text is.
  (double, double)? place(int cp) {
    final base = _base;
    final mark = font._pdfBounds(font.glyphOf(cp));
    if (base == null || mark == null || !font.hasGlyph(cp) || _isElsewhere(cp)) return null;
    // smaller differences come from round letters
    final small = font.unitsPerEm * 0.03;
    double dy = 0;
    if (_isOverlay(cp)) {
      dy = (base.top + base.bottom - mark.top - mark.bottom) / 2;
    } else if (_isAttached(cp)) {
      if (base.bottom < -small) dy = base.bottom.toDouble();
    } else if (_isBelow(cp)) {
      if (_bottom < -small) dy = _bottom.toDouble();
      _bottom = (mark.bottom + dy).round();
    } else {
      final higher = _top - font._pdfXHeight;
      if (higher > small) dy = higher.toDouble();
      // some fonts (Liberation) have a few accents at the height of capitals
      final gap = mark.bottom - font._pdfXHeight;
      if (gap > font.unitsPerEm * 0.13) dy -= gap - font.unitsPerEm * 0.06;
      _top = (mark.top + dy).round();
    }
    double dx;
    if (cp == 0x328) {
      dx = (base.right - mark.right).toDouble(); // the ogonek is at the right foot
    } else {
      // in italics the middle moves to the right with the height
      final slant = tan(-font._pdfItalicAngle * pi / 180);
      final height = (mark.top + mark.bottom) / 2 + dy - (base.top + base.bottom) / 2;
      dx = (base.left + base.right - mark.left - mark.right) / 2 + slant * height;
    }
    return (dx, dy);
  }
}

/// A [WxPDFTrueTypeFont] in one document: the characters used so far.
class _WxPDFEmbeddedFont {
  _WxPDFEmbeddedFont(this.font, this.index);

  final WxPDFTrueTypeFont font;
  final int index; // makes the name of the subset unique in the document

  // CID -> code point and glyph; CID 0 is the replacement glyph
  final List<int> _codePoints = [0];
  final List<int> _glyphs = [0];
  final Map<int, int> _cids = {}; // code point (negative: without its dot) -> CID

  /// The text as hexadecimal string of 16 bit CIDs. Every character has a CID
  /// of its own, also if the font shows several with one glyph (e.g. space
  /// and no-break space, or characters it lacks), so that copied text is right.
  ///
  /// [dotless]: i and j are drawn without their dot, for an accent on them.
  String encode(String text, {bool dotless = false}) {
    final sb = StringBuffer('<');
    for (final cp in text.runes) {
      if (font._pdfIsIgnored(cp)) continue;
      final without = !dotless ? 0 : cp == 0x69 ? font.glyphOf(0x131) : cp == 0x6A ? font.glyphOf(0x237) : 0;
      final key = without == 0 ? cp : -cp;
      var cid = _cids[key];
      if (cid == null) {
        cid = _glyphs.length;
        if (cid > 0xFFFF) {
          cid = 0; // more than fit into one font
        } else {
          _codePoints.add(cp);
          _glyphs.add(without == 0 ? font.glyphOf(cp) : without);
        }
        _cids[key] = cid;
      }
      sb.write(_pdfHex4(cid));
    }
    sb.write('>');
    return sb.toString();
  }

  void write(_WxPDFWriter w, int fontObj) {
    final cidFontObj = w.allocate();
    final descriptorObj = w.allocate();
    final fileObj = w.allocate();
    final toUnicodeObj = w.allocate();

    // six letters before the name mark a subset
    var n = index;
    final tag = StringBuffer();
    for (int i = 0; i < 6; i++) {
      tag.writeCharCode(0x41 + n % 26);
      n ~/= 26;
    }
    final name = '$tag+${font.postScriptName}';
    String units(num v) => _pdfNum(v * 1000 / font.unitsPerEm);

    w.object(fontObj,
        '<< /Type /Font /Subtype /Type0 /BaseFont /$name /Encoding /Identity-H '
        '/DescendantFonts [$cidFontObj 0 R] /ToUnicode $toUnicodeObj 0 R >>');
    final widths = _glyphs.map((g) => units(font.advanceOf(g))).join(' ');
    w.object(cidFontObj,
        '<< /Type /Font /Subtype /CIDFontType2 /BaseFont /$name '
        '/CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >> '
        '/FontDescriptor $descriptorObj 0 R /CIDToGIDMap /Identity /DW 0 /W [0 [$widths]] >>');

    final head = font._pdfTables['head']!;
    final box = [for (int i = 0; i < 4; i++) units(head.getInt16(36 + 2 * i))].join(' ');
    final flags = 4 | (font._pdfFixedPitch != 0 ? 1 : 0) | (font.isItalic ? 64 : 0);
    // the stem width is not in the file, estimated from the weight as usual
    final stem = 50 + (font._pdfWeightClass / 65) * (font._pdfWeightClass / 65);
    w.object(descriptorObj,
        '<< /Type /FontDescriptor /FontName /$name /Flags $flags /FontBBox [$box] '
        '/ItalicAngle ${_pdfNum(font._pdfItalicAngle)} /Ascent ${units(font.ascender)} '
        '/Descent ${units(font.descender)} /CapHeight ${units(font._pdfCapHeight)} '
        '/StemV ${stem.round()} /FontFile2 $fileObj 0 R >>');

    final file = font._pdfSubset(_glyphs);
    w.streamObject(fileObj, '/Length1 ${file.length}', file);
    w.streamObject(toUnicodeObj, '', latin1.encode(_toUnicode()));
  }

  String _toUnicode() {
    final sb = StringBuffer('/CIDInit /ProcSet findresource begin\n'
        '12 dict begin\nbegincmap\n'
        '/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n'
        '/CMapName /Adobe-Identity-UCS def\n/CMapType 2 def\n'
        '1 begincodespacerange\n<0000> <FFFF>\nendcodespacerange\n');
    for (int start = 1; start < _codePoints.length; start += 100) {
      final end = min(start + 100, _codePoints.length);
      sb.write('${end - start} beginbfchar\n');
      for (int cid = start; cid < end; cid++) {
        final units = String.fromCharCode(_codePoints[cid]).codeUnits;
        sb.write('<${_pdfHex4(cid)}> <${units.map(_pdfHex4).join()}>\n');
      }
      sb.write('endbfchar\n');
    }
    sb.write('endcmap\nCMapName currentdict /CMap defineresource pop\nend\nend\n');
    return sb.toString();
  }
}

String _pdfHex4(int v) => v.toRadixString(16).padLeft(4, '0').toUpperCase();
