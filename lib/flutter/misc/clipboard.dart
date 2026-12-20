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

void _wxWriteSystemClipboard(String? text, Uint8List? png) {
  if (text == null) return;
  unawaited(Clipboard.setData(ClipboardData(text: text)).catchError((Object e) {
    wxLogError('WxClipboard: $e');
  }));
}

Future<({String? text, Uint8List? png})> _wxReadSystemClipboard() async {
  try {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    return (text: data?.text, png: null);
  } on Object catch (e) {
    wxLogError('WxClipboard: $e');
    return (text: null, png: null);
  }
}
