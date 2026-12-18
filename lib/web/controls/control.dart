// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-11-15
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../../wx_dart.dart';

// ------------------------- wxControl ----------------------

/// Base class for controls. Controls are native HTML elements whose
/// best size is measured by the browser.
///
/// Controls receive a [WxUpdateUIEvent] during idle time which they
/// (or their parents, as it is a command event) can use to enable,
/// show or relabel them.
class WxControl extends WxWindow {
  WxControl(WxWindow parent, int id,
      {WxPoint pos = wxDefaultPosition, WxSize size = wxDefaultSize, int style = 0})
      : super(parent, id, pos, size, style);

  @override
  WxSize _doGetBestSize() {
    final s = _jsMeasure(_handle, -1);
    return WxSize(s.w, s.h);
  }

  @override
  void _sendUpdateUI() {
    final event = WxUpdateUIEvent(id: getId());
    event.setEventObject(this);
    if (!processEvent(event)) return;
    _applyUpdateUI(event);
  }

  /// Applies the result of a [WxUpdateUIEvent]; overridden by controls
  /// for which check or text mean something else.
  void _applyUpdateUI(WxUpdateUIEvent event) {
    if (event.getSetEnabled() && (event.getEnabled() != isThisEnabled())) {
      enable(enable: event.getEnabled());
    }
    if (event.getSetShown() && (event.getShown() != isShown())) {
      show(show: event.getShown());
    }
    if (event.getSetText() && (event.getText() != getLabel())) {
      setLabel(event.getText());
    }
  }

  /// Returns the label without mnemonics
  /// Returns the size the control needs to show a text of the size [xlen]
  /// (and [ylen], if given) in pixels, with its border, padding and buttons,
  /// e.g. a combo box for a value of known width:
  ///
  /// ```dart
  /// final combo = WxComboBox( parent, -1, choices: sizes );
  /// combo.setSize( combo.getSizeFromText( '100 %' ) );
  /// ```
  ///
  /// Text controls, combo boxes, choices, spin and search controls know
  /// their decoration, which is larger in touch mode; other controls return
  /// [wxDefaultSize], as in wxWidgets. -1 in the result means that the size
  /// in that direction is not known (use the best size).
  WxSize getSizeFromTextSize(int xlen, {int ylen = -1}) {
    return _doGetSizeFromTextSize(xlen, ylen);
  }

  /// Returns the size the control needs to show [text] in its font, see
  /// [getSizeFromTextSize]
  WxSize getSizeFromText(String text) {
    final extent = getTextExtent(text);
    return getSizeFromTextSize(extent.x, ylen: extent.y);
  }

  /// Overridden by controls with a text, see [getSizeFromTextSize]
  WxSize _doGetSizeFromTextSize(int xlen, int ylen) {
    return wxDefaultSize;
  }

  /// Size of a one-line control with a text field for a text of [xlen] x
  /// [ylen] pixels: [decoration] (border, padding and buttons, see wxc.css)
  /// and 2 pixels for the text cursor; the height of the field (28, 44 in
  /// touch mode), or more for a large text
  WxSize _textFieldSizeFor(int xlen, int ylen, int decoration) {
    final height = wxTheApp.isTouch() ? 44 : 28;
    // padding 3 and border 1 above and below the text, see .wxc-text
    return WxSize(xlen + decoration + 2, ylen < 0 ? height : max(height, ylen + 8));
  }

  String getLabelText() {
    return _wxStripMnemonic(getLabel());
  }
}
