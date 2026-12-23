// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-03-01 (wxDart Web and Flutter: 2026-12-20)
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxGetClipboard ----------------------

WxClipboard? _theClipboard;

/// Returns the single global instance of [WxClipboard].
///
/// ```dart
/// final WxClipboard clipboard = wxGetClipboard();
/// if (clipboard.open()) {
///   clipboard.setData(WxTextDataObject('My text.'));
///   clipboard.close();
/// }
/// ```
WxClipboard wxGetClipboard() => _theClipboard ??= WxClipboard._();

// ------------------------- wxClipboard ----------------------

/// The clipboard of the system, for data exchange with other applications
/// and within the application (cut, copy and paste).
///
/// Data goes in and out as [WxDataObject]s, such as [WxTextDataObject],
/// [WxHTMLDataObject], [WxBitmapDataObject] and [WxCustomDataObject], or
/// several of them in a [WxDataObjectComposite]. The clipboard is opened before and closed after
/// use; [setData] copies the data, so the data object may change or go
/// afterwards.
///
/// ```dart
/// // copy
/// final WxClipboard clipboard = wxGetClipboard();
/// if (clipboard.open()) {
///   clipboard.setData(WxTextDataObject(selectedText));
///   clipboard.close();
/// }
///
/// // paste: getDataAsync works in all ports
/// final WxTextDataObject text = WxTextDataObject('');
/// if (clipboard.open()) {
///   final bool ok = await clipboard.getDataAsync(text);
///   clipboard.close();
///   if (ok) insert(text.getText());
/// }
/// ```
///
/// # Reading is asynchronous in browsers and Flutter
/// Browsers and Flutter read the system clipboard only asynchronously (and
/// a browser may ask the user for permission first). Use [getDataAsync],
/// which works in all ports; [getData] and [isSupported] know only the
/// data the application itself put there last.
///
/// For Ctrl+V (Cmd+V), call [getDataAsync] directly in the key event, not
/// after an `await` or in a timer: only then does wxDart Web get the data
/// from the paste event of the browser, with all formats and without a
/// question to the user. Later it has to use the Clipboard API, which knows
/// no custom formats written by [setData] without a bitmap.
///
/// # Formats
/// | Port | Formats on the system clipboard |
/// | --- | --- |
/// | wxDart Native | all of wxWidgets |
/// | wxDart Web | text, HTML, PNG bitmaps (where the browser supports `ClipboardItem`), custom formats between pages in the same browser |
/// | wxDart Flutter | text |
///
/// Other formats (everything but text in Flutter) are kept within the
/// application: [getDataAsync] returns them as long as the text on the system
/// clipboard is still the one put there with them.
///
/// Custom formats in browsers: together with a bitmap only browsers with "web
/// custom formats" (Chromium) take them. A browser does not pass them to
/// other programs. In the other direction, a page may get "text/rtf" from a
/// word processor, depending on the browser.
class WxClipboard extends WxObject {
  WxClipboard._();

  bool _opened = false;

  // The data the application put on the clipboard last: its bytes by
  // the id of the format, and its text (to see whether the system clipboard
  // still holds it).
  Map<String, Uint8List>? _own;
  String? _ownText;

  // What was read from the system clipboard since it was opened, and the ids
  // of the formats asked for
  Map<String, Uint8List>? _read;
  final Set<String> _asked = <String>{};

  // ---- Opening and closing ----

  /// Opens the clipboard before reading or writing. Returns true on
  /// success.
  bool open() {
    _opened = true;
    _forgetRead();
    return true;
  }

  /// Closes the clipboard.
  void close() {
    _opened = false;
    _forgetRead();
  }

  void _forgetRead() {
    _read = null;
    _asked.clear();
  }

  /// Makes the data stay on the clipboard after the application ends.
  /// wxDart Web and Flutter: the data always stays; returns true.
  bool flush() => true;

  // ---- Writing ----

  /// Puts [data] on the clipboard, in all formats it gives (see the table
  /// above); returns true on success. The data is copied. wxDart Web
  /// writes asynchronously; the browser allows it only in reaction to the
  /// user (a key or a click).
  bool setData(WxDataObject data) {
    if (!_opened) {
      wxLogError('WxClipboard.setData: the clipboard is not open');
      return false;
    }
    final Map<String, Uint8List> own = <String, Uint8List>{};
    for (final WxDataFormat format in data.getFormats(direction: wxDATAOBJECT_DIR_GET)) {
      final Uint8List? bytes = data.getData(format);
      if (bytes != null) {
        own.putIfAbsent(format.getId(), () => bytes);
      } else {
        // not ready yet (wxDart Flutter converts a bitmap asynchronously)
        unawaited(data._objectFor(format)._pendingData(format)?.then((Uint8List? bytes) {
          if (bytes != null) own.putIfAbsent(format.getId(), () => bytes);
        }));
      }
    }
    _own = own;
    _ownText = _textIn(own);
    _forgetRead();
    _wxWriteSystemClipboard(own);
    return true;
  }

  /// Empties the clipboard.
  void clear() {
    _own = null;
    _ownText = null;
    _forgetRead();
    _wxWriteSystemClipboard(const <String, Uint8List>{});
  }

  // ---- Reading ----

  /// Fills [data] from the clipboard in a format it takes; returns true on
  /// success.
  ///
  /// wxDart Web and Flutter cannot read the system clipboard
  /// synchronously: this only returns the data the application put there
  /// itself with [setData], whether or not another application has
  /// replaced it since. Use [getDataAsync].
  bool getData(WxDataObject data) {
    final Map<String, Uint8List>? own = _own;
    return own != null && _receive(data, own);
  }

  /// Fills [data] from the clipboard in a format it takes; completes with
  /// true on success. Available in all ports (wxDart Native: the same as
  /// [getData]). In a browser, call it in reaction to the user (a key or a
  /// click); the browser may ask for permission and completes with false
  /// if it is refused.
  ///
  /// While the clipboard is open, it may be called again to try other
  /// formats: wxDart Web then uses what it has read already and does not ask
  /// the user (custom formats only if the first call asked for them).
  Future<bool> getDataAsync(WxDataObject data) async {
    final List<String> ids = <String>[
      for (final WxDataFormat format in _wxFormatsToReceive(data)) format.getId()
    ];
    Map<String, Uint8List>? system = _read;
    if (system == null || !ids.every((String id) => _asked.contains(id) || _standardIds.contains(id))) {
      system = await _wxReadSystemClipboard(ids);
      if (_opened) {
        _read = system;
        _asked.addAll(ids);
      }
    }
    // the system clipboard still holds the application's own data (as
    // far as can be seen): its other formats are valid too
    final Map<String, Uint8List>? own = _own;
    final bool isOwn = own != null && _textIn(system) == _ownText && system.keys.every(own.containsKey);
    return _receive(data, <String, Uint8List>{if (isOwn) ...own, ...system});
  }

  // The formats that are always read
  static const Set<String> _standardIds = <String>{'text/plain', 'text/html', 'image/png'};

  // Passes the first format that data takes to it
  static bool _receive(WxDataObject data, Map<String, Uint8List> from) {
    for (final WxDataFormat format in _wxFormatsToReceive(data)) {
      final Uint8List? bytes = from[format.getId()];
      if (bytes != null) {
        data.setData(format, bytes);
        return true;
      }
    }
    return false;
  }

  /// Returns true if the clipboard offers data in [format].
  ///
  /// wxDart Web and Flutter: only whether the data the application put
  /// there itself with [setData] has [format] (see [getData]).
  bool isSupported(WxDataFormat format) {
    return _own?.containsKey(format.getId()) ?? false;
  }

  // The text in the data by format id, null if there is none or it is empty
  static String? _textIn(Map<String, Uint8List> data) {
    final Uint8List? bytes = data['text/plain'];
    return bytes == null || bytes.isEmpty ? null : utf8.decode(bytes, allowMalformed: true);
  }
}
