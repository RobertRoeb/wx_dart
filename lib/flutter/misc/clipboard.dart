// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- system clipboard ----------------------

// The system clipboard of wxDart Flutter for WxClipboard: text only
// (Flutter's Clipboard has no other formats).

// The data by format id. Without text the text there is cleared: nothing
// of the old contents may be left.
void _wxWriteSystemClipboard(Map<String, Uint8List> data) {
  final Uint8List? text = data['text/plain'];
  final String string = text == null ? '' : utf8.decode(text, allowMalformed: true);
  unawaited(Clipboard.setData(ClipboardData(text: string)).catchError((Object e) {
    wxLogError('WxClipboard: $e');
  }));
}

Future<Map<String, Uint8List>> _wxReadSystemClipboard(List<String> ids) async {
  try {
    final String? text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    return <String, Uint8List>{if (text != null && text.isNotEmpty) 'text/plain': utf8.encode(text)};
  } on Object catch (e) {
    wxLogError('WxClipboard: $e');
    return <String, Uint8List>{};
  }
}
