part of '../../wx_dart.dart';

// Reads what wxDart Web and wxDart Flutter need to register a font file
// (WxFont.addPrivateFont): the family name and the style. wxDart Native
// leaves this to wxWidgets.

/// The family name, weight (100..900) and slant of a TrueType or OpenType
/// font file, or null if [bytes] is not such a file.
({String family, int weight, bool italic})? _wxReadFontFileInfo(Uint8List bytes) {
  final ByteData data = ByteData.sublistView(bytes);
  if (bytes.length < 12) return null;
  final int tableCount = data.getUint16(4);
  int nameOffset = -1;
  int os2Offset = -1;
  int os2Length = 0;
  for (int i = 0; i < tableCount; i++) {
    final int entry = 12 + 16 * i;
    if (entry + 16 > bytes.length) return null;
    final String tag = String.fromCharCodes(bytes, entry, entry + 4);
    final int offset = data.getUint32(entry + 8);
    final int length = data.getUint32(entry + 12);
    if (offset + length > bytes.length) return null;
    if (tag == 'name') nameOffset = offset;
    if (tag == 'OS/2') {
      os2Offset = offset;
      os2Length = length;
    }
  }
  if (nameOffset < 0) return null;

  // name table: the typographic family (id 16) if there is one, else the
  // family (id 1); Windows Unicode English preferred, any Windows Unicode
  // or Macintosh Roman entry otherwise
  final int count = data.getUint16(nameOffset + 2);
  final int strings = nameOffset + data.getUint16(nameOffset + 4);
  final Map<int, String> found = <int, String>{};
  final Map<int, int> quality = <int, int>{};
  for (int i = 0; i < count; i++) {
    final int record = nameOffset + 6 + 12 * i;
    if (record + 12 > bytes.length) break;
    final int platform = data.getUint16(record);
    final int encoding = data.getUint16(record + 2);
    final int language = data.getUint16(record + 4);
    final int id = data.getUint16(record + 6);
    final int length = data.getUint16(record + 8);
    final int start = strings + data.getUint16(record + 10);
    if (id != 1 && id != 16) continue;
    if (start + length > bytes.length) continue;
    int q;
    String text;
    if (platform == 3 && (encoding == 1 || encoding == 10)) {
      q = language == 0x409 ? 3 : 2;
      final StringBuffer buffer = StringBuffer();
      for (int k = 0; k + 1 < length; k += 2) {
        buffer.writeCharCode(data.getUint16(start + k));
      }
      text = buffer.toString();
    } else if (platform == 1 && encoding == 0) {
      q = 1;
      text = String.fromCharCodes(bytes, start, start + length);
    } else {
      continue;
    }
    if (q > (quality[id] ?? 0)) {
      quality[id] = q;
      found[id] = text;
    }
  }
  final String? family = found[16] ?? found[1];
  if (family == null || family.isEmpty) return null;

  // OS/2: usWeightClass and the italic bit of fsSelection
  int weight = 400;
  bool italic = false;
  if (os2Offset >= 0 && os2Length >= 64) {
    weight = data.getUint16(os2Offset + 4).clamp(100, 900);
    italic = (data.getUint16(os2Offset + 62) & 1) != 0;
  }
  return (family: family, weight: weight, italic: italic);
}
