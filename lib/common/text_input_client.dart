// ---------------------------------------------------------------------------
// Author:      Robert Roebling
// Created:     2026-12-02
// Copyright:   (c) 2026 Robert Roebling
// Licence:     wxWindows licence
// ---------------------------------------------------------------------------

part of '../wx_dart.dart';

// ------------------------- WxTextInputClient ----------------------

/// Lets a window that edits text itself take part in the text input of
/// the system: input methods (IME) for Chinese, Japanese or Korean, dead
/// keys and accent choosers for letters with accents, and the on-screen
/// keyboards of phones and tablets including their autocorrection.
///
/// Normal text controls ([WxTextCtrl], [WxComboBox], ...) do this
/// already. Implement this interface for a window that draws its text
/// itself, e.g. a code editor or a word processor, and register it with
/// [WxWindow.setTextInputClient] on the window that has the focus.
///
/// While the user composes text with an input method, the provisional
/// text (the *composition*) is passed to [setComposition] again and again.
/// The client shows it at the cursor, usually underlined, but does not
/// make it part of its text yet (and not part of the undo history). When
/// the user confirms it, [endComposition] is called and the result
/// arrives as [Char](/wxdart/wxGetCharEventType.html) events, just like
/// typed text, so that the application can filter it as usual. If the
/// input is cancelled, only [endComposition] is called.
///
/// All positions are indices into the text of the client in UTF-16 code
/// units, i.e. normal indices of a Dart [String].
///
/// After every change of the text, the selection or the position of the
/// cursor (also after scrolling), the client calls
/// [WxWindow.updateTextInputState], so that the window with the
/// candidates of the input method appears at the right place. After
/// replacing the whole text, it calls [WxWindow.resetTextInput].
///
/// Current support:
///
/// | Port | |
/// | ----- | ----- |
/// | wxDart Web | complete: compositions, accent choosers and on-screen keyboards |
/// | wxDart Flutter | complete, using the text input of Flutter |
/// | wxDart Native | not yet: typed text, also from input methods, arrives as char events |
///
/// ```dart
/// class MyEditor extends WxWindow implements WxTextInputClient {
///   MyEditor(WxWindow parent) : super(parent, -1, wxDefaultPosition, wxDefaultSize, 0) {
///     setTextInputClient(this);
///     bindCharEvent(_onChar);
///   }
///   String _text = '';
///   int _cursor = 0;
///   String _composition = '';
///
///   @override
///   void setComposition(String text, int cursor) { _composition = text; refresh(); }
///   @override
///   void endComposition() { _composition = ''; refresh(); }
///   // ... the other methods
/// }
/// ```
abstract interface class WxTextInputClient {
  // --- Calls from the input method ------------------------------------------

  /// The provisional text of the input method changed. Show [text] at the
  /// cursor (in place of the selection, which is replaced once the
  /// composition is confirmed), with the cursor at the position [cursor]
  /// within [text]. The first call starts a composition.
  void setComposition(String text, int cursor);

  /// Ends the composition: remove the provisional text. If the user
  /// confirmed it, the result follows as char events.
  void endComposition();

  /// Replaces [length] characters from [start] with [text] and places the
  /// cursor behind the new text. Used by accent choosers, autocorrection
  /// and on-screen keyboards that delete text around the cursor.
  void replaceText(int start, int length, String text);

  // --- Questions of the input method ----------------------------------------

  /// The length of the whole text
  int getTextLength();

  /// [length] characters of the text from [start]
  String getTextInRange(int start, int length);

  /// The selection as start and end; both are the cursor position if
  /// nothing is selected. The end is where the cursor is.
  (int start, int end) getTextSelection();

  /// The rectangle of the characters from [start] in window coordinates
  /// (for [length] 0 the rectangle of the cursor at [start]). The input
  /// method places its windows next to it.
  WxRect getTextRect(int start, int length);
}
