// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-20
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- system clipboard ----------------------

// The system clipboard of wxDart Web for WxClipboard: text and PNG images
// through the asynchronous Clipboard API of the browser (wxc.js).

void _wxWriteSystemClipboard(String? text, Uint8List? png) {
  // started synchronously, still in the user's gesture, as browsers want
  unawaited(_jsClipboardWrite(text, png?.toJS).toDart.then((JSBoolean ok) {
    if (!ok.toDart) wxLogError('WxClipboard: the browser refused to write the clipboard');
  }));
}

Future<({String? text, Uint8List? png})> _wxReadSystemClipboard() async {
  final _JsClipboardContent content = await _jsClipboardRead().toDart;
  return (text: content.text, png: content.png?.toDart);
}
