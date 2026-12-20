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
/// Data goes in and out as [WxDataObject]s, such as [WxTextDataObject] and
/// [WxBitmapDataObject]. The clipboard is opened before and closed after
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
/// # Formats
/// | Port | Formats on the system clipboard |
/// | --- | --- |
/// | wxDart Native | all of wxWidgets |
/// | wxDart Web | text, PNG bitmaps (where the browser supports `ClipboardItem`) |
/// | wxDart Flutter | text |
///
/// Other formats (a bitmap in Flutter, private formats) are kept within
/// the application: [getDataAsync] returns them as long as the text on the
/// system clipboard is still the one put there with them.
class WxClipboard extends WxObject {
  WxClipboard._();

  bool _opened = false;

  // The data the application put on the clipboard last: its bytes by
  // format type, and its text (to see whether the system clipboard still
  // holds it).
  Map<int, Uint8List>? _own;
  String? _ownText;

  // ---- Opening and closing ----

  /// Opens the clipboard before reading or writing. Returns true on
  /// success.
  bool open() {
    _opened = true;
    return true;
  }

  /// Closes the clipboard.
  void close() {
    _opened = false;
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
    final Map<int, Uint8List> own = <int, Uint8List>{};
    for (final WxDataFormat format in data.getFormats(direction: wxDATAOBJECT_DIR_GET)) {
      final Uint8List? bytes = data.getData(format);
      if (bytes != null) own[format.getType()] = bytes;
    }
    final Uint8List? textBytes = own[wxDF_UNICODETEXT] ?? own[wxDF_TEXT];
    final String? text = textBytes == null ? null : utf8.decode(textBytes, allowMalformed: true);
    _own = own;
    _ownText = text;
    _wxWriteSystemClipboard(text, own[wxDF_BITMAP]);
    return true;
  }

  /// Empties the clipboard.
  void clear() {
    _own = null;
    _ownText = null;
    _wxWriteSystemClipboard('', null);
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
    final Map<int, Uint8List>? own = _own;
    if (own == null) return false;
    for (final WxDataFormat format in data.getFormats(direction: wxDATAOBJECT_DIR_SET)) {
      final Uint8List? bytes = own[format.getType()] ?? _textOf(own, format);
      if (bytes != null) {
        data.setData(format, bytes);
        return true;
      }
    }
    return false;
  }

  /// Fills [data] from the clipboard in a format it takes; completes with
  /// true on success. Available in all ports (wxDart Native: the same as
  /// [getData]). In a browser, call it in reaction to the user (a key or a
  /// click); the browser may ask for permission and completes with false
  /// if it is refused.
  Future<bool> getDataAsync(WxDataObject data) async {
    final ({String? text, Uint8List? png}) system = await _wxReadSystemClipboard();
    // the system clipboard still holds the application's own data (as
    // far as can be seen): its other formats are valid too
    final Map<int, Uint8List>? own = _own != null && system.text == _ownText ? _own : null;
    for (final WxDataFormat format in data.getFormats(direction: wxDATAOBJECT_DIR_SET)) {
      final int type = format.getType();
      Uint8List? bytes;
      if (type == wxDF_TEXT || type == wxDF_UNICODETEXT) {
        final String? text = system.text;
        if (text != null) bytes = utf8.encode(text);
      } else if (type == wxDF_BITMAP) {
        bytes = system.png;
      }
      bytes ??= own?[type];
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
    final Map<int, Uint8List>? own = _own;
    return own != null && (own.containsKey(format.getType()) || _textOf(own, format) != null);
  }

  // Text asked for as wxDF_TEXT or wxDF_UNICODETEXT: both are the same.
  static Uint8List? _textOf(Map<int, Uint8List> own, WxDataFormat format) {
    final int type = format.getType();
    if (type != wxDF_TEXT && type != wxDF_UNICODETEXT) return null;
    return own[wxDF_UNICODETEXT] ?? own[wxDF_TEXT];
  }
}
