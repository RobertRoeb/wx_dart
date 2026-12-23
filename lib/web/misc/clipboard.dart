// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-20
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- system clipboard ----------------------

// The system clipboard of wxDart Web for WxClipboard: text, HTML, PNG images
// and custom formats through the copy and paste events or the asynchronous
// Clipboard API of the browser (wxc.js).

const Set<String> _wxBrowserFormats = <String>{'text/plain', 'text/html', 'image/png'};

// The data by format id
void _wxWriteSystemClipboard(Map<String, Uint8List> data) {
  String? string(String id) {
    final Uint8List? bytes = data[id];
    return bytes == null ? null : utf8.decode(bytes, allowMalformed: true);
  }

  final List<String> custom = <String>[
    for (final String id in data.keys)
      if (!_wxBrowserFormats.contains(id)) id
  ];
  // started synchronously, still in the user's gesture, as browsers want
  unawaited(_jsClipboardWrite(string('text/plain'), string('text/html'), data['image/png']?.toJS,
          <JSString>[for (final String id in custom) id.toJS].toJS,
          <JSUint8Array>[for (final String id in custom) data[id]!.toJS].toJS)
      .toDart
      .then((JSBoolean ok) {
    if (!ok.toDart) wxLogError('WxClipboard: the browser refused to write the clipboard');
  }));
}

// ids: the formats wanted
Future<Map<String, Uint8List>> _wxReadSystemClipboard(List<String> ids) async {
  final List<String> custom = <String>[
    for (final String id in ids)
      if (!_wxBrowserFormats.contains(id)) id
  ];
  final _JsClipboardContent content =
      await _jsClipboardRead(<JSString>[for (final String id in custom) id.toJS].toJS).toDart;
  final String? text = content.text;
  final String? html = content.html;
  final Uint8List? png = content.png?.toDart;
  final List<JSUint8Array?> data = content.data.toDart;
  return <String, Uint8List>{
    if (text != null && text.isNotEmpty) 'text/plain': utf8.encode(text),
    if (html != null && html.isNotEmpty) 'text/html': utf8.encode(html),
    'image/png': ?png,
    for (int i = 0; i < custom.length; i++)
      if (data[i] != null) custom[i]: data[i]!.toDart,
  };
}
